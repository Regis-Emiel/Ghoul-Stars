GLOBAL_LIST_EMPTY(soul_urns)

/obj/item/soul_urn
	name = "sealed soul urn"
	desc = "Fine lines of warding script run around the lip of the urn and down the inside of its neck."
	icon = 'icons/obj/urn.dmi'
	icon_state = "urn"
	color = "#d9b779"
	w_class = ITEM_SIZE_SMALL
	var/mob/living/captive_brain/bound/voice

/obj/item/soul_urn/examine(mob/user, distance)
	. = ..()
	to_chat(user, SPAN_NOTICE("Set the urn within three paces of the afflicted before banishment. Use Speak into Urn to question a bound daemon."))

/obj/item/soul_urn/Initialize()
	. = ..()
	GLOB.soul_urns |= src

/obj/item/soul_urn/Destroy()
	GLOB.soul_urns -= src
	if(!QDELETED(voice))
		var/turf/T = get_turf(src)
		if(T)
			new /obj/effect/daemon_banishment(T)
		to_chat(voice, SPAN_DANGER("The seal breaks. Hellfire consumes your soul."))
		voice.ghostize(FALSE)
		QDEL_NULL(voice)
	return ..()

/proc/nearest_soul_urn(turf/site)
	if(!site)
		return
	var/obj/item/soul_urn/nearest
	var/best = 4
	for(var/obj/item/soul_urn/U as anything in GLOB.soul_urns)
		if(U.voice)
			continue
		var/turf/T = get_turf(U)
		if(!T || site.z != T.z)
			continue
		var/distance = get_dist(site, T)
		if(distance < best)
			best = distance
			nearest = U
	return nearest

/obj/item/soul_urn/proc/bind_daemon(mob/living/simple_animal/borer/D)
	if(voice || QDELETED(D) || !D.valid_pair())
		return FALSE
	D.ending = TRUE
	D.cancel_interaction()
	D.stop_contest()
	D.release_host_control()
	D.detach_from_host()
	voice = new(src)
	D.move_participant(D.daemon_mind, voice)
	qdel(D)
	to_chat(voice, SPAN_DANGER("The seal closes around your soul. Speak to whisper from the urn. The prayers of Chaos echo through the wards."))
	return TRUE

/obj/item/soul_urn/attack_self(mob/living/user)
	speak_into_urn()

/obj/item/soul_urn/verb/speak_into_urn()
	set name = "Speak into Urn"
	set src in view(1)
	var/mob/living/user = usr
	if(!istype(user) || !user.client || user.incapacitated() || !user.Adjacent(src) || (user.client.prefs.muted & MUTE_IC))
		return
	if(QDELETED(voice))
		to_chat(user, SPAN_NOTICE("Only silence answers you."))
		return
	var/message = sanitize(input(user, "Speak to the captive soul.", name) as null|text)
	if(!message || QDELETED(src) || QDELETED(voice) || !user.client || user.incapacitated() || !user.Adjacent(src) || (user.client.prefs.muted & MUTE_IC))
		return
	log_say("[key_name(user)] (to soul urn): [message]")
	to_chat(user, SPAN_NOTICE("You whisper into the urn, \"[message]\""))
	to_chat(voice, SPAN_NOTICE("A voice at the seal whispers, \"[message]\""))

/mob/living/captive_brain/bound
	name = "bound daemon"
	real_name = "bound daemon"
	var/next_whisper = 0

/mob/living/captive_brain/bound/say(message)
	var/obj/item/soul_urn/U = loc
	var/turf/T = get_turf(src)
	if(!T || !istype(U) || U.voice != src || !client || (client.prefs.muted & MUTE_IC) || world.time < next_whisper)
		return
	message = sanitize(message)
	if(!message)
		return
	next_whisper = world.time + 1 SECOND
	log_say("[key_name(src)] (from soul urn): [message]")
	to_chat(src, SPAN_DANGER("You whisper, \"[message]\""))
	for(var/mob/living/listener in hearers(2, T))
		if(listener != src && !listener.is_deaf() && listener.stat == CONSCIOUS)
			to_chat(listener, SPAN_DANGER("The sealed urn whispers, \"[message]\""))
