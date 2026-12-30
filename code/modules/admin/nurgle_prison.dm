GLOBAL_LIST_EMPTY(nurgle_prisoners)
GLOBAL_VAR_INIT(nurgle_radio_channel, GLOB.sound_channels.RequestChannel("NURGLE_PRISON"))

/area/centcom/nurgle_prison
	name = "Nurgle's oubliette"
	ambience = null

/turf/unsimulated/wall/nurgle_prison
	name = "suppurating wall"
	icon = 'icons/map_project/port/nurgle_prison.dmi'
	icon_state = "wall"

/turf/unsimulated/wall/nurgle_prison/relief
	icon_state = "relief"

/turf/unsimulated/wall/nurgle_prison/ChangeTurf()
	return src

/turf/unsimulated/floor/nurgle_prison
	name = "pitted iron"
	icon = 'icons/map_project/port/nurgle_prison.dmi'
	icon_state = "floor"

/turf/unsimulated/floor/nurgle_prison/mosaic
	icon_state = "mosaic"

/turf/unsimulated/floor/nurgle_prison/ChangeTurf()
	return src

/turf/unsimulated/floor/nurgle_prison/radio
	name = "brass radio"
	desc = "A corroded brass speaker riveted to the floor. The tuning knob has been snapped off."
	icon_state = "radio"
	density = TRUE

/turf/unsimulated/floor/nurgle_prison/radio/proc/play_for(mob/M)
	if(M?.client && get_area(M) == loc && M.get_preference_value(/datum/client_preference/play_ambiance) == GLOB.PREF_YES)
		sound_to(M, sound('sound/newmusic/nurgle_prison.ogg', repeat = TRUE, volume = 25, channel = GLOB.nurgle_radio_channel))

/area/centcom/nurgle_prison/Entered(atom/movable/visitor, atom/old_loc)
	. = ..()
	if(ismob(visitor) && get_area(old_loc) != src)
		var/turf/unsimulated/floor/nurgle_prison/radio/R = locate() in src
		R?.play_for(visitor)

/area/centcom/nurgle_prison/Exited(atom/movable/visitor, atom/new_loc)
	. = ..()
	if(ismob(visitor) && get_area(visitor) != src)
		sound_to(visitor, sound(null, channel = GLOB.nurgle_radio_channel))

/proc/nurgle_prison_radio()
	var/area/centcom/nurgle_prison/cell = locate()
	if(cell)
		return locate(/turf/unsimulated/floor/nurgle_prison/radio) in cell

/mob/proc/enter_nurgle_prison(turf/unsimulated/floor/nurgle_prison/radio/R)
	if(!R || QDELETED(src))
		return
	if(buckled)
		buckled.unbuckle_mob()
	stop_pulling()
	if(isliving(src))
		var/mob/living/L = src
		L.release_puller()
	if(!istype(loc, /turf/unsimulated/floor/nurgle_prison))
		forceMove(get_step(R, SOUTH))
	GLOB.moved_event.register(src, src, PROC_REF(check_nurgle_prison))

/mob/proc/check_nurgle_prison()
	if(!loc || QDELETED(src) || istype(get_turf(src), /turf/unsimulated/floor/nurgle_prison))
		return
	// Let the original move finish before returning a teleported prisoner.
	addtimer(new Callback(src, PROC_REF(return_to_nurgle_prison)), 0, TIMER_UNIQUE)

/mob/proc/return_to_nurgle_prison()
	if(!loc || QDELETED(src) || istype(get_turf(src), /turf/unsimulated/floor/nurgle_prison))
		return
	var/turf/R = nurgle_prison_radio()
	if(R)
		forceMove(get_step(R, SOUTH))

/datum/admins/proc/nurgle_imprison(mob/living/target)
	if(!check_rights(R_ADMIN) || !istype(target) || !target.client || isAI(target) || (target.ckey in GLOB.nurgle_prisoners))
		return
	var/client/player = target.client
	if(alert(usr, "Confine [player.key] to Nurgle's oubliette for the rest of this round?", "Nurgle Imprisonment", "Cancel", "Imprison") != "Imprison")
		return
	if(!usr?.client || usr.client != owner || !check_rights(R_ADMIN) || QDELETED(target) || !player || target.client != player || (target.ckey in GLOB.nurgle_prisoners))
		return
	var/turf/R = nurgle_prison_radio()
	if(!R)
		to_chat(usr, SPAN_WARNING("The prison is missing from this map."))
		return
	GLOB.nurgle_prisoners |= target.ckey
	target.enter_nurgle_prison(R)
	log_and_message_admins("sent [key_name_admin(target)] to Nurgle's oubliette for the round.")
