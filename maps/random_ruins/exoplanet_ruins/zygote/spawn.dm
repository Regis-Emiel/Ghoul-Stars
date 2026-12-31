/datum/game_mode
	var/datum/zygote_slot/zygote_slot

/area/map_template/zygote_lab/Entered(atom/movable/arrival, atom/oldloc)
	. = ..()
	if(isliving(arrival))
		awaken_zygote(arrival, arrival.z)

/proc/awaken_zygote(mob/living/visitor, planet_z)
	if(!istype(visitor) || !visitor.client || visitor.stat == DEAD || !planet_z)
		return
	var/datum/game_mode/mode = SSticker.mode
	if(GAME_STATE != RUNLEVEL_GAME || !mode || mode.zygote_slot)
		return
	mode.zygote_slot = new
	mode.zygote_slot.planet_z = planet_z
	mode.zygote_slot.recruit()

/datum/purestrain_recruitment/zygote
	role_name = "Zygote"
	window_id = "zygote_reserve"

/datum/zygote_slot
	var/planet_z
	var/claimed = FALSE
	var/datum/purestrain_recruitment/zygote/poll
	var/mob/observer/infestation/zygote/picker
	var/list/expired_keys = list()

/datum/zygote_slot/Destroy()
	QDEL_NULL(poll)
	QDEL_NULL(picker)
	return ..()

/datum/zygote_slot/proc/active()
	return !claimed && GAME_STATE == RUNLEVEL_GAME && SSticker.mode?.zygote_slot == src && !SSticker.mode.explosion_in_progress

/datum/zygote_slot/proc/eligible(mob/candidate)
	if(QDELETED(candidate) || !candidate.client || candidate.client.mob != candidate || (candidate.ckey in expired_keys))
		return FALSE
	if(jobban_isbanned(candidate, "Animal") || jobban_isbanned(candidate, "Syndicate"))
		return FALSE
	var/mob/new_player/lobby = candidate
	if(istype(lobby))
		return lobby.can_join_special()
	var/mob/observer/ghost/ghost = candidate
	return istype(ghost) && !ghost.admin_ghosted && ghost.MayRespawn(FALSE, config.respawn_delay) && (!ghost.mind?.current || ghost.mind.current.stat == DEAD)

/datum/zygote_slot/proc/available(mob/candidate)
	return active() && !poll && !picker && eligible(candidate)

/datum/zygote_slot/proc/recruit()
	set waitfor = FALSE
	if(!active() || poll || picker)
		return
	poll = new
	for(var/mob/observer/ghost/G in GLOB.player_list)
		if(eligible(G))
			poll.invite(G)
	sleep(poll.time_left())
	if(QDELETED(src) || !poll)
		return
	var/list/volunteers = poll.volunteers.Copy()
	QDEL_NULL(poll)
	while(length(volunteers) && active() && !picker)
		var/mob/observer/ghost/G = pick(volunteers)
		var/client/C = volunteers[G]
		volunteers -= G
		if(C && G?.client == C && available(G))
			open_picker(G)
			return

/mob/observer/ghost/verb/join_as_zygote()
	set name = "Join as Zygote"
	set category = "Ghost"
	var/datum/zygote_slot/slot = SSticker.mode?.zygote_slot
	if(!slot?.available(src))
		to_chat(src, SPAN_WARNING("No Zygote slot is available."))
		return
	if(alert(src, "Play as the Zygote?", "Zygote", "Join", "Cancel") == "Join" && !QDELETED(slot))
		slot.open_picker(src)

/datum/zygote_slot/proc/random_start()
	for(var/i in 1 to 256)
		var/turf/T = locate(rand(TRANSITIONEDGE + 1, world.maxx - TRANSITIONEDGE), rand(TRANSITIONEDGE + 1, world.maxy - TRANSITIONEDGE), planet_z)
		if(zygote_snow_tile(T) && safe_infestation_tile(T))
			return T

/datum/zygote_slot/proc/open_picker(mob/candidate)
	if(!available(candidate))
		return
	var/turf/start = random_start()
	if(!start)
		to_chat(candidate, SPAN_WARNING("No safe landing found. Try again shortly."))
		return
	picker = new(start, /area/exoplanet/snow)
	picker.slot = src
	picker.begin_selection(candidate, src, PROC_REF(check_picker))

/datum/zygote_slot/proc/check_picker(reserved_key)
	if(!active())
		return
	if(QDELETED(picker))
		picker = null
		recruit()
	else if(picker.reserved_key == reserved_key && !picker.extend_selection(src, PROC_REF(check_picker)))
		expire_picker()

/datum/zygote_slot/proc/expire_picker()
	var/mob/observer/infestation/zygote/old = picker
	picker = null
	expired_keys |= old.reserved_key
	old.return_to_ghost()
	recruit()

/proc/zygote_snow_tile(turf/T)
	return istype(T, /turf/simulated/floor/exoplanet/snow) && istype(get_area(T), /area/exoplanet/snow) && T.x > TRANSITIONEDGE && T.y > TRANSITIONEDGE && T.x <= world.maxx - TRANSITIONEDGE && T.y <= world.maxy - TRANSITIONEDGE

/mob/observer/infestation/zygote
	name = "Zygote spawn selection"
	role_name = "Zygote"
	var/datum/zygote_slot/slot

/mob/observer/infestation/zygote/reserved()
	return client && slot?.picker == src && slot.active() && ckey == reserved_key && world.time < deadline

/mob/observer/infestation/zygote/allowed_floor(turf/T)
	return zygote_snow_tile(T)

/mob/observer/infestation/zygote/commit_spawn(turf/T)
	if(jobban_isbanned(src, "Animal") || jobban_isbanned(src, "Syndicate"))
		slot.expire_picker()
		return
	var/mob/living/simple_animal/zygote/body = new(T)
	body.key = key
	if(!body.client)
		qdel(body)
		slot.expire_picker()
		return
	slot.claimed = TRUE
	slot.picker = null
	log_admin("Zygote: [key_name(body)] spawned at [T.x], [T.y], [T.z].")
	qdel(src)

/mob/observer/infestation/zygote/Destroy()
	slot = null
	return ..()
