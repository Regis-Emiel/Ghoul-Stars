/mob
	var/next_running_noise = 0

/datum/ai_noise
	var/turf/site
	var/mob/living/source
	var/loud
	var/expires

/datum/ai_holder
	var/creature_ai = FALSE
	var/idle_phase = 0
	var/aggression_range
	var/pursue_warning = FALSE
	var/investigate_from_home = FALSE
	var/run_hearing = 5
	var/shot_hearing = 10
	var/datum/ai_hordes/hordes
	var/search_until = 0
	var/idle_reactions = TRUE

/datum/controller/subsystem/ai
	var/list/pending_noise = list()
	var/list/heard_noise = list()
	var/list/observers = list()
	var/idle_phase = 0
	var/next_phase = 0
	var/awareness_pass = 0

// One report per source and level. A footstep can't drown out a shot.
/datum/controller/subsystem/ai/proc/record_noise(turf/site, mob/living/source, loud = FALSE)
	if(!site || (source?.status_flags & NOTARGET))
		return
	var/level = "[site.z]"
	var/list/events = pending_noise[level]
	if(!events)
		events = list()
		pending_noise[level] = events
	var/atom/origin = source || site
	var/datum/ai_noise/N = events[origin]
	if(!N)
		if(length(events) >= 32)
			events.Cut(1, 2)
		N = new
		events[origin] = N
	else if(N.loud && !loud && N.expires > world.time)
		return
	N.site = site
	N.source = source
	N.loud = loud
	N.expires = world.time + 4 SECONDS

// Keep both snapshots intact across MC yields. Presence can lag the first step onto a level.
/datum/controller/subsystem/ai/proc/snapshot_awareness()
	awareness_pass++
	idle_phase = (idle_phase + 1) % 4
	observers.Cut()
	for(var/mob/living/L as anything in GLOB.living_players)
		if(QDELETED(L) || !L.client || L.stat == DEAD)
			continue
		var/turf/T = get_turf(L)
		if(!T)
			continue
		var/level = "[T.z]"
		var/list/sites = observers[level]
		if(!sites)
			sites = list()
			observers[level] = sites
		sites += T

	heard_noise.Cut()
	for(var/level in pending_noise)
		var/list/events = pending_noise[level]
		var/list/reports = list()
		for(var/origin in events)
			var/datum/ai_noise/N = events[origin]
			if(N?.site && N.expires > world.time)
				reports += N
		if(length(reports))
			if(!config.run_empty_levels && !SSpresence.population(text2num(level)))
				continue
			heard_noise[level] = reports
		pending_noise -= level

/datum/ai_holder/proc/free_to_investigate()
	return idle_reactions && !target && !leader && !destination && !lose_target_time && !holder.key && isturf(holder.loc) && !should_go_home()

/datum/ai_holder/proc/can_follow_noise()
	return hostile && !stand_ground && (!returns_home || investigate_from_home) && !holder.anchored

/datum/controller/subsystem/ai/proc/process_idle(datum/ai_holder/ai)
	var/mob/living/L = ai.holder
	if(!ai.free_to_investigate())
		return TRUE
	var/level = "[L.z]"
	var/list/reports = heard_noise[level]
	if(length(reports) && ai.hordes)
		ai.hordes.respond(reports, awareness_pass)
		if(ai.destination)
			return TRUE
	else if(length(reports) && ai.can_follow_noise())
		var/datum/ai_noise/report = ai.heard_noise(reports)
		if(report && !ai.is_disabled())
			ai.investigate(report.site, report)
			return TRUE

	// A staggered fallback preserves off-screen encounters between NPCs.
	if(ai.idle_phase == idle_phase)
		return TRUE
	var/list/sites = observers[level]
	var/nearby = max(12, ai.vision_range + 3)
	for(var/turf/T as anything in sites)
		if(get_dist(L, T) <= nearby)
			return TRUE
	return FALSE

/datum/ai_holder/proc/heard_noise(list/reports)
	var/best = 0
	var/datum/ai_noise/goal
	for(var/datum/ai_noise/N as anything in reports)
		if(!N.site || N.site.z != holder.z || N.expires <= world.time)
			continue
		var/distance = get_dist(holder, N.site)
		var/reach = N.loud ? shot_hearing : run_hearing
		if(distance <= 1 || distance > reach || reach - distance + 1 <= best)
			continue
		if(N.source && (N.source == holder || holder.IIsAlly(N.source)))
			continue
		best = reach - distance + 1
		goal = N
	return goal

/datum/ai_holder/proc/investigate(turf/site, datum/ai_noise/report)
	give_destination(site)
	search_until = world.time + 15 SECONDS

/datum/ai_holder/proc/validate_level()
	var/level = holder.z || get_z(holder)
	if(creature_ai && (target || search_until || lose_target_time))
		if((target && (target.z || get_z(target)) != level) || (destination && destination.z != level) || (lose_target_time && target_last_seen_turf && target_last_seen_turf.z != level))
			remove_target()
			return FALSE
	return config.run_empty_levels || SSpresence.population(level)

// One set per dungeon load. Resolve the reports once, regardless of queue order.
/datum/ai_hordes
	var/list/members = list()
	var/list/firefights = list()
	var/last_pass

/datum/ai_hordes/proc/join(datum/ai_holder/A, group)
	if(A.hordes)
		A.hordes.members -= A
	A.hordes = src
	members[A] = group

/datum/ai_hordes/proc/respond(list/reports, pass_id)
	if(last_pass == pass_id)
		return
	last_pass = pass_id
	for(var/turf/T in firefights)
		if(firefights[T] <= world.time)
			firefights -= T

	var/list/idle = list()
	for(var/datum/ai_holder/A as anything in members)
		if(!A.holder || A.busy || A.stance != STANCE_IDLE || !A.free_to_investigate())
			continue
		if(A.can_follow_noise() && !A.is_disabled())
			idle += A
	if(!length(idle))
		return

	var/list/shots = list()
	var/list/steps = list()
	for(var/datum/ai_noise/N as anything in reports)
		if(!N.site || N.expires <= world.time)
			continue
		if(N.loud)
			shots += N
		else
			steps += N
	// Resolve gunfire first so nearby footfalls cannot pull a second group.
	while(length(shots) || length(steps))
		var/list/events = length(shots) ? shots : steps
		var/datum/ai_noise/first = events[1]
		var/list/nearby = list()
		var/radius = first.loud ? 14 : 5
		for(var/datum/ai_noise/N as anything in events)
			if(get_dist(first.site, N.site) <= radius)
				nearby += N
		events -= nearby
		var/turf/origin
		for(var/turf/T in firefights)
			if(T.z == first.site.z && get_dist(T, first.site) <= 14)
				origin = T
				break
		if(origin)
			if(first.loud)
				firefights[origin] = world.time + 15 SECONDS
			continue
		if(dispatch(nearby, idle) && first.loud)
			firefights[first.site] = world.time + 15 SECONDS

/datum/ai_hordes/proc/dispatch(list/reports, list/idle)
	var/datum/ai_noise/goal
	var/nearest = INFINITY
	var/group
	for(var/datum/ai_holder/A as anything in idle)
		var/datum/ai_noise/N = A.heard_noise(reports)
		if(!N)
			continue
		var/distance = get_dist(A.holder, N.site)
		if(distance < nearest)
			nearest = distance
			group = members[A]
			goal = N
	if(!goal)
		return FALSE
	for(var/datum/ai_holder/A as anything in idle)
		if(members[A] == group && A.holder.z == goal.site.z)
			A.investigate(goal.site, goal)
			idle -= A
	return TRUE

/proc/horde_spawn_count(base, population)
	if(isnull(population))
		population = 0
		for(var/mob/living/L as anything in GLOB.living_players)
			if(!QDELETED(L) && L.client && L.stat != DEAD)
				population++
	return base + round(clamp(population - 30, 0, 20) / 2)
