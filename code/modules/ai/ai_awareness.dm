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
	var/run_hearing = 9
	var/shot_hearing = 14
	var/search_until = 0
	var/idle_reactions = TRUE

/datum/controller/subsystem/ai
	var/list/pending_noise = list()
	var/list/heard_noise = list()
	var/list/observers = list()
	var/idle_phase = 0
	var/next_phase = 0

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

/datum/controller/subsystem/ai/proc/process_idle(datum/ai_holder/ai)
	var/mob/living/L = ai.holder
	if(!ai.idle_reactions || ai.target || ai.leader || ai.destination || ai.lose_target_time || L.key || !isturf(L.loc) || ai.should_go_home())
		return TRUE
	var/level = "[L.z]"
	var/list/reports = heard_noise[level]
	if(length(reports) && ai.hostile && !ai.stand_ground && (!ai.returns_home || ai.investigate_from_home) && !L.anchored)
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
