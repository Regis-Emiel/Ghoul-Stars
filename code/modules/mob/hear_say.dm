/datum/preferences/proc/speech_level(base_volume)
	return base_volume * speech_volume / 100

/mob/proc/play_private_speech(sound/voice)
	if(!client?.prefs?.speech_volume)
		return
	var/sound/personal = sound(voice.file, volume = client.prefs.speech_level(voice.volume))
	personal.frequency = voice.frequency
	sound_to(src, personal)

// Vox reaches headset listeners before the same line is heard locally.
/mob/var/tmp/last_vox_speech

/mob/proc/hear_say(message, verb = "says", datum/language/language, alt_name, italics, mob/speaker, speech_sound, sound_vol, introduced_as, identity)
	if (!client)
		return

	var/is_ghost = isghost(src)
	var/mob/listener = istype(eyeobj, /mob/observer/eye/astral) ? eyeobj : src
	var/in_view = (speaker in view(listener))

	if (is_ghost)
		if (!in_view && !speaker?.client)
			return

	var/pressure = 0
	var/turf/turf = get_turf(listener)
	if(!is_ghost && turf?.psi_silence_until > world.time && !(language?.flags & (SIGNLANG|NONVERBAL|HIVEMIND)))
		return

	if (turf)
		var/datum/gas_mixture/air = turf.return_air()
		if (air)
			pressure = air.return_pressure()

	var/distance = get_dist(speaker, turf)

	if (pressure < ONE_ATMOSPHERE * 0.5)
		if (pressure < SOUND_MINIMUM_PRESSURE)
			if (distance > 1 && !is_ghost)
				return
			speech_sound = null
		else
			sound_vol *= 0.5
		italics = TRUE

	var/non_verbal = language?.flags & (NONVERBAL | SIGNLANG)
	var/do_stars

	var/inaudible = !non_verbal && (is_deaf() || get_sound_volume_multiplier() < 0.2)
	var/display_name = speaker?.name || "Unknown"
	var/mob/living/carbon/human/human = speaker
	var/visible = in_view && !is_blind() && stat == CONSCIOUS && !sleeping && speaker && !speaker.is_invisible_to(src)
	if(istype(human) && visible)
		if(isturf(loc) && isturf(human.loc))
			observe_worn_id(human, TRUE)
		if(non_verbal || inaudible)
			display_name = recognised_face(human) || human.name

	if (non_verbal)
		if (!visible && !is_ghost)
			do_stars = TRUE
		speech_sound = null
	else if (inaudible)
		if (!(language?.flags & INNATE))
			if (speaker == src)
				to_chat(src, SPAN_WARNING("You cannot hear yourself speak!"))
			else if (visible)
				to_chat(src, {"[SPAN_CLASS("name", display_name)][alt_name] says something you cannot hear."})
			return
		speech_sound = null

	if (speech_sound && in_view && last_vox_speech != "\ref[speaker]-[world.time]")
		var/turf/sound_turf = speaker ? get_turf(speaker) : turf
		if(istype(human) && !(human.species.speech_sounds && identity == weakref(human)))
			sound_vol = client.prefs.speech_level(sound_vol)
		if (sound_turf && sound_vol > 0)
			playsound_local(sound_turf, speech_sound, sound_vol, frequency = istype(human) ? human.character_speech_frequency(identity) : null)

	var/display_message = message

	var/understood = (language?.flags & INNATE) || say_understands(speaker, language)
	if (!understood)
		if (!istype(speaker, /mob/living/simple_animal))
			if (language)
				display_message = language.scramble(display_message, languages)
			else
				do_stars = TRUE

	if (do_stars)
		display_message = stars(display_message)

	display_message = hear_ogryn_words(display_message, speaker, language)
	if ((sleeping || stat == UNCONSCIOUS) && !non_verbal)
		hear_sleep(display_message)
		return

	if(istype(human) && !non_verbal && !(language?.flags & INNATE))
		identity = identity || human.voice_key()
		var/label = visible ? recognised_face(human) : null
		if(visible && distance <= 3 && understood && !do_stars && human.uses_recognition && !(language?.flags & HIVEMIND))
			var/offered_name = human.spoken_introduction(display_message, introduced_as, label)
			if(offered_name)
				learn_introduction(human, offered_name)
				label = recognised_face(human)
		display_name = recognised_voice(human, identity, label)
		if(visible && human.uses_recognition && mind?.unfamiliar_voices?[identity] == display_name && !label)
			display_name = "[human.name] ([display_name])"

	if(visible || is_ghost)
		. = display_message
	if (italics)
		display_message = "<i>[display_message]</i>"

	var/display_controls
	if (is_ghost)
		if (display_name != speaker.real_name && speaker.real_name)
			display_name = "[speaker.real_name] ([display_name])"
		if (in_view && get_preference_value(/datum/client_preference/ghost_ears) == GLOB.PREF_ALL_SPEECH)
			display_message = "<b>[display_message]</b>"
		var/control_preference = get_preference_value(/datum/client_preference/ghost_follow_link_length)
		switch (control_preference)
			if (GLOB.PREF_SHORT)
				display_controls = "([ghost_follow_link(speaker, src)])"
			if (GLOB.PREF_LONG)
				display_controls = "([ghost_follow_link(speaker, src, short_links = FALSE)])"

	var/display_verb = verb
	if (!language)
		display_message = {"[display_verb], [SPAN_CLASS("message", "[SPAN_CLASS("body", display_message)]")]"}
	else
		var/hint_preference = get_preference_value(/datum/client_preference/language_display)
		if (is_ghost)
			if (hint_preference != GLOB.PREF_OFF)
				if (get_preference_value(/datum/client_preference/ghost_language_hide) == GLOB.PREF_YES)
					hint_preference = GLOB.PREF_OFF
		else if (understood && isliving(src))
			var/mob/living/living = src
			if (living.default_language == language)
				hint_preference = GLOB.PREF_OFF
		switch (hint_preference)
			if (GLOB.PREF_FULL)
				display_verb = "[verb] in [language.name]"
			if (GLOB.PREF_SHORTHAND)
				display_verb = "[verb] ([language.shorthand])"
		display_message = language.format_message(display_message, display_verb)

	on_hear_say({"[SPAN_CLASS("game say", "[display_controls][SPAN_CLASS("name", display_name)][alt_name] [display_message]")]"})


/mob/proc/on_hear_say(message)
	to_chat(src, message)

/mob/living/silicon/on_hear_say(message)
	var/time = say_timestamp()
	to_chat(src, "[time] [message]")

/mob/proc/hear_radio(message, verb="says", datum/language/language=null, part_a, part_b, part_c, mob/speaker = null, hard_to_hear = 0, vname ="", identity)

	if(!client)
		return
	if(!isghost(src) && in_psychic_silence())
		return

	if(sleeping || stat==1) //If unconscious or sleeping
		hear_sleep(message)
		return

	if(is_deaf() || get_sound_volume_multiplier() < 0.2)
		var/mob/living/carbon/human/deaf_listener = src
		if(istype(deaf_listener) && deaf_listener.has_headset_in_ears() && prob(20))
			to_chat(src, SPAN_WARNING("You feel your headset vibrate but can hear nothing from it!"))
		return

	var/track = null
	var/message_length = length_char(message)

	//non-verbal languages are garbled if you can't see the speaker. Yes, this includes if they are inside a closet.
	if (language && (language.flags & NONVERBAL))
		if (!speaker || (src.sdisabilities & BLINDED || src.blinded) || !(speaker in view(src)))
			message = stars(message)

	if(!(language && (language.flags & INNATE))) // skip understanding checks for INNATE languages
		if(!say_understands(speaker,language))
			if(istype(speaker,/mob/living/simple_animal))
				var/mob/living/M = speaker
				var/datum/say_list/S = M.say_list
				if(S && S.speak && length(S.speak))
					message = pick(S.speak)
				else
					return
			else
				if(language)
					message = language.scramble(message, languages)
				else
					message = stars(message)

		if(hard_to_hear)
			if(hard_to_hear <= 5)
				message = stars(message)
			else // Used for compression
				message = RadioChat(null, message, 80, 1+(hard_to_hear/10))

	message = hear_ogryn_words(message, speaker, language)
	var/speaker_name = vname || speaker?.name || "Unknown"

	if(istype(speaker, /mob/living/carbon/human))
		var/mob/living/carbon/human/H = speaker
		if(!hard_to_hear)
			identity = identity || H.voice_key()
			speaker_name = recognised_voice(H, identity)

	if(hard_to_hear)
		speaker_name = "unknown"

	var/changed_voice

	if(istype(src, /mob/living/silicon/ai) && !hard_to_hear)
		var/jobname // the mob's "job"
		var/mob/living/carbon/human/impersonating //The crew member being impersonated, if any.

		if (ishuman(speaker))
			var/mob/living/carbon/human/H = speaker

			if(identity != weakref(H))
				changed_voice = TRUE
				if(istype(identity, /weakref))
					var/weakref/mimic = identity
					impersonating = mimic.resolve()
				jobname = impersonating ? impersonating.get_assignment() : "Unknown"
			else
				jobname = H.get_assignment()

		else if (iscarbon(speaker)) // Nonhuman carbon mob
			jobname = "No id"
		else if (isAI(speaker))
			jobname = "Machine Spirit"
		else if (isrobot(speaker))
			jobname = "Robot"
		else
			jobname = "Unknown"

		if(changed_voice)
			if(impersonating)
				track = "<a href='byond://?src=\ref[src];trackname=[html_encode(speaker_name)];track=\ref[impersonating]'>[speaker_name] ([jobname])</a>"
			else
				track = "[speaker_name] ([jobname])"
		else
			track = "<a href='byond://?src=\ref[src];trackname=[html_encode(speaker_name)];track=\ref[speaker]'>[speaker_name] ([jobname])</a>"

	if(isghost(src))
		if(speaker) //speaker is null when the arrivals annoucement plays
			if(speaker_name != speaker.real_name && !isAI(speaker)) //Announce cogitator and various stuff that broadcasts doesn't use it's real name but AI's can't pretend to be other mobs.
				speaker_name = "[speaker.real_name] ([speaker_name])"
			track = "([ghost_follow_link(speaker, src)]) [speaker_name]"
		else
			track = "[speaker_name]"

	var/formatted
	if (language)
		var/nverb = verb
		if (say_understands(speaker, language))
			var/skip = FALSE
			if (isliving(src))
				var/mob/living/L = src
				skip = L.default_language == language
			if (!skip)
				switch(src.get_preference_value(/datum/client_preference/language_display))
					if (GLOB.PREF_FULL)
						nverb = "[verb] in [language.name]"
					if(GLOB.PREF_SHORTHAND)
						nverb = "[verb] ([language.shorthand])"
					if(GLOB.PREF_OFF)
						nverb = verb
		formatted = language.format_message_radio(message, nverb)
	else
		formatted = "[verb], [SPAN_CLASS("body", "\"[message]\"")]"
	if(ishuman(speaker) && !hard_to_hear && !(language?.flags & (NONVERBAL | SIGNLANG)))
		var/mob/living/carbon/human/talker = speaker
		var/clip = talker.character_speech_clip(message_length, identity)
		var/line = "\ref[speaker]-[world.time]"
		if(clip && last_vox_speech != line)
			last_vox_speech = line
			if(client?.prefs?.speech_volume)
				playsound_local(null, clip, client.prefs.speech_level(15), frequency = talker.character_speech_frequency(identity))
	on_hear_radio(part_a, speaker_name, track, part_b, part_c, formatted)

/proc/say_timestamp()
	return "[SPAN_CLASS("say_quote", "\[[stationtime2text()]\]")]>"

/mob/proc/on_hear_radio(part_a, speaker_name, track, part_b, part_c, formatted)
	to_chat(src, "[part_a][speaker_name][part_b][formatted][part_c]")

/mob/observer/ghost/on_hear_radio(part_a, speaker_name, track, part_b, part_c, formatted)
	to_chat(src, "[part_a][track][part_b][formatted][part_c]")

/mob/living/silicon/on_hear_radio(part_a, speaker_name, track, part_b, part_c, formatted)
	var/time = say_timestamp()
	to_chat(src, "[time][part_a][speaker_name][part_b][formatted][part_c]")

/mob/living/silicon/ai/on_hear_radio(part_a, speaker_name, track, part_b, part_c, formatted)
	var/time = say_timestamp()
	to_chat(src, "[time][part_a][track][part_b][formatted][part_c]")

/mob/proc/hear_signlang(message, verb = "gestures", datum/language/language, mob/speaker = null)
	if(!client)
		return

	if(sleeping || stat == UNCONSCIOUS)
		return 0

	if(say_understands(speaker, language))
		var/nverb = null
		switch(src.get_preference_value(/datum/client_preference/language_display))
			if(GLOB.PREF_FULL) // Full language name
				nverb = "[verb] in [language.name]"
			if(GLOB.PREF_SHORTHAND) //Shorthand codes
				nverb = "[verb] ([language.shorthand])"
			if(GLOB.PREF_OFF)//Regular output
				nverb = verb
		message = "<B>[speaker]</B> [nverb], \"[message]\""
	else
		var/adverb
		var/length = length(message) * pick(0.8, 0.9, 1.0, 1.1, 1.2)	//Inserts a little fuzziness.
		switch(length)
			if(0 to 12) 	adverb = " briefly"
			if(12 to 30)	adverb = " a short message"
			if(30 to 48)	adverb = " a message"
			if(48 to 90)	adverb = " a lengthy message"
			else        	adverb = " a very lengthy message"
		message = "<B>[speaker]</B> [verb][adverb]."

	if(src.status_flags & PASSEMOTES)
		for(var/obj/item/holder/H in src.contents)
			H.show_message(message)
		for(var/mob/living/M in src.contents)
			M.show_message(message)
	src.show_message(message)

/mob/proc/hear_sleep(message)
	if (is_deaf())
		return
	var/heard = ""
	if(prob(15))
		var/list/punctuation = list(",", "!", ".", ";", "?")
		var/list/messages = splittext(message, " ")
		var/R = rand(1, length(messages))
		var/heardword = messages[R]
		if(copytext(heardword,1, 1) in punctuation)
			heardword = copytext(heardword,2)
		if(copytext(heardword,-1) in punctuation)
			heardword = copytext(heardword,1,length(heardword))
		heard = SPAN_CLASS("game_say", "...You hear something about...[heardword]")

	else
		heard = SPAN_CLASS("game_say", "...<i>You almost hear someone talking</i>...")

	to_chat(src, heard)
