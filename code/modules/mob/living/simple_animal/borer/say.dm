/mob/living/simple_animal/borer/say(message)
	if(contest_active)
		return contest_say(src, message)

	message = sanitize(message)
	message = capitalize(message)

	if(!message)
		return

	if (stat == 2)
		return say_dead(message)

	if (stat)
		return

	if (src.client)
		if(client.prefs.muted & MUTE_IC)
			to_chat(src, SPAN_WARNING("You cannot speak in IC (muted)."))
			return

	if(!host)
		to_chat(src, "You have no host to speak to.")
		return //No host, no audible speech.

	to_chat(src, "You whisper to [host]: \"[message]\"")
	host.possession_speech(src, message, TRUE)
	to_chat(host, "A voice whispers in your head: \"[message]\"")

/mob/living/carbon/human/var/next_daemon_thought = 0

// Check who controls the body again after the message prompt.
/mob/living/proc/daemon_voice_body()
	return null

/mob/living/simple_animal/borer/daemon_voice_body()
	if(!controlling && !contest_active && valid_pair())
		return host

/mob/living/carbon/human/daemon_voice_body()
	if(HasTrait(/singleton/trait/daemon_host))
		return src
	var/mob/living/simple_animal/borer/D = get_daemon()
	if(D?.controlling && D.valid_pair())
		return src

/mob/living/proc/daemon_telepathy()
	set name = "Daemonic Telepathy"
	set category = "Psyker"
	set desc = "Speak to every cult of Chaos at any distance. Alt-click a visible person to whisper to that mind alone."
	send_daemon_thought()

/mob/living/carbon/human/AltClick(mob/user)
	var/mob/living/speaker = user
	if(istype(speaker) && speaker != src && (/mob/living/proc/daemon_telepathy in speaker.verbs))
		speaker.send_daemon_thought(src)
		return TRUE
	return ..()

/mob/living/proc/can_send_daemon_thought(mob/living/carbon/human/body, mob/living/carbon/human/target)
	if(QDELETED(body) || body != daemon_voice_body() || stat != CONSCIOUS || body.stat != CONSCIOUS || !mind || mind.current != src || world.time < body.next_daemon_thought)
		return FALSE
	if(target)
		return !QDELETED(target) && target != body && target.stat == CONSCIOUS && target.mind?.current == target && body.can_see_person(target)
	return TRUE

/mob/living/proc/send_daemon_thought(mob/living/carbon/human/target)
	var/mob/living/carbon/human/body = daemon_voice_body()
	if(!client || !can_send_daemon_thought(body, target))
		to_chat(src, SPAN_WARNING(target ? "You cannot reach that mind just now." : "You cannot reach the faithful just now."))
		return
	if(client.prefs.muted & MUTE_IC)
		to_chat(src, SPAN_WARNING("You cannot speak in IC (muted)."))
		return
	var/client/sender = client
	var/datum/mind/author = mind
	var/datum/mind/recipient = target?.mind
	var/private_thought = !!target
	var/message = sanitize(input(src, private_thought ? "Whisper to this mind alone." : "Speak to all cultists of Chaos at any distance.", "Daemonic Telepathy") as null|text)
	if(!message || QDELETED(src) || !client || client != sender || mind != author || (client.prefs.muted & MUTE_IC))
		return
	if(!can_send_daemon_thought(body, target) || (private_thought && (!target?.client || target.mind != recipient)))
		to_chat(src, SPAN_WARNING("The connection has slipped away."))
		return
	body.next_daemon_thought = world.time + 1 SECOND
	if(blank_blocks_power(target, TRUE))
		return
	if(private_thought)
		log_say("[key_name(src)] (daemonic whisper to [key_name(target)]): [message]")
		to_chat(src, SPAN_DANGER("You whisper to one mind, \"[message]\""))
		to_chat(target, SPAN_DANGER("<b>A voice coils through your thoughts alone.</b> \"[message]\""))
		return
	log_say("[key_name(src)] (daemonic telepathy to all cults): [message]")
	to_chat(src, SPAN_DANGER("You speak to the sworn of every god, \"[message]\""))
	var/whisper = SPAN_DANGER("<b>A daemon speaks to the faithful.</b> \"[message]\"")
	for(var/mob/living/carbon/human/listener in daemon_cult_listeners())
		if(listener.client && listener != body)
			to_chat(listener, whisper)

/proc/daemon_cult_listeners()
	. = list()
	for(var/datum/antagonist/patron in list(GLOB.bloodpact, GLOB.tzeentch_cult, GLOB.nurgle_cult, GLOB.slaanesh_cult))
		for(var/datum/mind/M in patron.current_antagonists)
			var/mob/living/carbon/human/listener = M.current
			if(istype(listener) && listener.stat != DEAD && listener.mind == M && M.chaos_oath?.patron == patron)
				. += listener

