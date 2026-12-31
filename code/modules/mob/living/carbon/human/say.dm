/mob/living/carbon/human/say(message, datum/language/speaking = null, verb = "says", alt_name = "", whispering, introduced_as)
	var/mob/living/simple_animal/borer/daemon = get_daemon()
	if(daemon?.contest_active)
		return daemon.contest_say(src, message)
	if(!uses_recognition && name != GetVoice())
		if(get_id_name("Unknown") == GetVoice())
			SetName(get_id_name("Unknown"))

	//parse the language code and consume it
	if(!speaking)
		speaking = parse_language(message)
		if (speaking)
			message = copytext_char(message,2+length_char(speaking.key))
		else
			speaking = get_any_good_language(set_default=TRUE)
			if (!speaking)
				to_chat(src, SPAN_WARNING("You don't know a language and cannot speak."))
				emote("custom", AUDIBLE_MESSAGE, "[pick("grunts", "babbles", "gibbers", "jabbers", "burbles")] aimlessly.")
				return

	if(has_chem_effect(CE_VOICELOSS, 1))
		whispering = TRUE

	message = sanitize(message)
	var/obj/item/organ/internal/voicebox/vox = locate() in internal_organs
	var/snowflake_speak = (speaking && (speaking.flags & (NONVERBAL|SIGNLANG))) || (vox && vox.is_usable() && vox.assists_languages[speaking])
	if(!isSynthetic() && need_breathe() && failed_last_breath && !snowflake_speak)
		var/obj/item/organ/internal/lungs/L = internal_organs_by_name[species.breathing_organ]
		if(!L || L.breath_fail_ratio > 0.9)
			if(L && world.time < L.last_successful_breath + 2 MINUTES) //if we're in grace suffocation period, give it up for last words
				to_chat(src, SPAN_WARNING("You use your remaining air to say something!"))
				L.last_successful_breath = world.time - 2 MINUTES
				return ..(message, speaking = speaking, whispering = whispering, introduced_as = introduced_as)

			to_chat(src, SPAN_WARNING("You don't have enough air[L ? " in [L]" : ""] to make a sound!"))
			return
		else if(L.breath_fail_ratio > 0.7)
			whispering = TRUE
			if(length(message) > 5)
				message = stars(message)
				introduced_as = null
		else if(L.breath_fail_ratio > 0.4 && length(message) > 10)
			whispering = TRUE
	if(locate(/obj/temporary/zone_of_truth) in get_turf(src))
		to_chat(src, SPAN_WARNING("You feel compelled to tell the truth."))
	return ..(message, speaking = speaking, whispering = whispering, introduced_as = introduced_as)


/mob/living/carbon/human/proc/forcesay(list/append)
	if(stat == CONSCIOUS)
		if(client)
			var/virgin = 1	//has the text been modified yet?
			var/temp = winget(client, "input", "text")
			if(findtextEx(temp, "Say \"", 1, 7) && length(temp) > 5)	//case sensitive means
				var/main_key = get_prefix_key(/singleton/prefix/radio_main_channel)
				temp = replacetext(temp, main_key, "")	//general radio

				var/channel_key = get_prefix_key(/singleton/prefix/radio_channel_selection)
				if(findtext(trim_left(temp), channel_key, 6, 7))	//dept radio
					temp = copytext(trim_left(temp), 8)
					virgin = 0

				if(virgin)
					temp = copytext(trim_left(temp), 6)	//normal speech
					virgin = 0

				while(findtext(trim_left(temp), channel_key, 1, 2))	//dept radio again (necessary)
					temp = copytext(trim_left(temp), 3)

				var/custom_emote_key = get_prefix_key(/singleton/prefix/custom_emote)
				if(findtext(temp, custom_emote_key, 1, 2))	//emotes
					return
				temp = copytext(trim_left(temp), 1, rand(5,8))

				var/trimmed = trim_left(temp)
				if(length(trimmed))
					if(append)
						temp += pick(append)

					say(temp)
				winset(client, "input", "text=[null]")

/mob/living/carbon/human/say_understands(mob/other,datum/language/speaking = null)

	if(speaking && !(speaking.flags & (HIVEMIND|NONVERBAL|SIGNLANG)) && physiology_bonus("comprehend_language"))
		return TRUE

	if("Warp Tongues" in daemon_boons)
		return 1

	if(species.can_understand(other))
		return 1

	//These only pertain to common. Languages are handled by mob/say_understands()
	if (!speaking)
		if (istype(other, /mob/living/carbon/alien/diona))
			if(length(other.languages) >= 2) //They've sucked down some blood and can speak common now.
				return 1
		if (istype(other, /mob/living/silicon))
			return 1
		if (istype(other, /mob/living/carbon/brain))
			return 1

	//This is already covered by mob/say_understands()
	//if (istype(other, /mob/living/simple_animal))
	//	if((other.universal_speak && !speaking) || src.universal_speak || src.universal_understand)
	//		return 1
	//	return 0

	return ..()

/mob/living/carbon/human/GetVoice()
	if(warp_disguise?["Voice"])
		return warp_disguise["Voice"]["name"]
	if(chimera?.voice)
		return chimera.voice
	var/obj/item/voice_changer/changer = active_voice_changer()
	return changer?.voice || real_name

/mob/living/carbon/human/proc/active_voice_changer()

	var/voice_sub
	if(istype(back,/obj/item/rig))
		var/obj/item/rig/rig = back
		// todo: fix this shit
		if(rig.speech && rig.speech.voice_holder && rig.speech.voice_holder.active && rig.speech.voice_holder.voice)
			voice_sub = rig.speech.voice_holder

	if(!voice_sub)

		var/list/check_gear = list(wear_mask, head)
		if(wearing_rig)
			var/datum/extension/armor/rig/armor_datum = get_extension(wearing_rig, /datum/extension/armor)
			if(istype(armor_datum) && armor_datum.sealed && wearing_rig.helmet == head)
				check_gear |= wearing_rig

		for(var/obj/item/gear in check_gear)
			if(!gear)
				continue
			var/obj/item/voice_changer/changer = locate() in gear
			if(changer && changer.active && changer.voice)
				voice_sub = changer
	return voice_sub

/mob/living/carbon/human/say_quote(message, datum/language/speaking = null)
	var/verb = "says"
	var/ending = copytext(message, -1)

	if(speaking)
		verb = speaking.get_spoken_verb(ending)
	else
		if(ending == "!")
			verb=pick("exclaims","shouts","yells")
		else if(ending == "?")
			verb="asks"

	return verb

/mob/living/carbon/human/handle_speech_problems(list/message_data)
	if (silent || (sdisabilities & MUTED))
		message_data[1] = ""
		return TRUE

	if (istype(wear_mask, /obj/item/clothing/mask))
		var/obj/item/clothing/mask/M = wear_mask
		if(M.voicechange)
			message_data[1] = pick(M.say_messages)
			message_data[2] = pick(M.say_verbs)
			return TRUE

	return ..(message_data)

/mob/living/carbon/human/handle_message_mode(message_mode, message, verb, speaking, used_radios, alt_name)
	switch(message_mode)
		if("intercom")
			if(!src.restrained())
				for(var/obj/item/device/radio/I in view(1))
					if(I.intercom_handling)
						I.talk_into(src, message, null, verb, speaking)
						I.add_fingerprint(src)
						used_radios += I
		if("right ear", "left ear")
			var/right = message_mode == "right ear"
			var/obj/item/device/radio/R = right ? r_ear : l_ear
			if(!istype(R))
				R = right ? r_hand : l_hand
			if(!istype(R) || !R.talk_into(src, message, null, verb, speaking))
				to_chat(src, SPAN_WARNING("Your vox transmission failed."))
				return TRUE
			used_radios += R
		if("whisper") //It's going to get sanitized again immediately, so decode.
			whisper_say(html_decode(message), speaking, alt_name)
			return 1
		else
			if(message_mode)
				var/obj/item/device/radio/R = radio_for_channel(message_mode)
				if(!R)
					to_chat(src, SPAN_WARNING("Neither earpiece can transmit on that channel."))
					return TRUE
				if(!R.talk_into(src, message, message_mode, verb, speaking) && message_mode != "special")
					to_chat(src, SPAN_WARNING("Your vox transmission failed."))
					return TRUE
				used_radios += R

/mob/living/carbon/human/proc/radio_for_channel(channel)
	var/obj/item/device/radio/R = l_ear
	if(istype(R) && R.supports_channel(channel))
		return R
	R = r_ear
	if(istype(R) && R.supports_channel(channel))
		return R

var/global/list/speech_styles = list(
	"Automatic" = null,
	"Male" = list('sound/voice/speech/male1.ogg', 'sound/voice/speech/male2.ogg', 'sound/voice/speech/male3.ogg', 'sound/voice/speech/male4.ogg', 'sound/voice/speech/male5.ogg'),
	"Female" = list('sound/voice/speech/female1.ogg', 'sound/voice/speech/female2.ogg', 'sound/voice/speech/female3.ogg', 'sound/voice/speech/female4.ogg', 'sound/voice/speech/female5.ogg'),
	"Neutral" = list('sound/voice/speech/neuter1.ogg', 'sound/voice/speech/neuter2.ogg', 'sound/voice/speech/neuter3.ogg', 'sound/voice/speech/neuter4.ogg', 'sound/voice/speech/neuter5.ogg'),
	"Plural" = list('sound/voice/speech/plural1.ogg', 'sound/voice/speech/plural2.ogg', 'sound/voice/speech/plural3.ogg', 'sound/voice/speech/plural4.ogg', 'sound/voice/speech/plural5.ogg'),
	"Angry male" = list('sound/voice/speech/angerymale1.ogg', 'sound/voice/speech/angerymale2.ogg', 'sound/voice/speech/angerymale3.ogg', 'sound/voice/speech/angerymale4.ogg', 'sound/voice/speech/angerymale5.ogg'),
	"Angry female" = list('sound/voice/speech/angeryfemale1.ogg', 'sound/voice/speech/angeryfemale2.ogg', 'sound/voice/speech/angeryfemale3.ogg', 'sound/voice/speech/angeryfemale4.ogg', 'sound/voice/speech/angeryfemale5.ogg'),
	"Male blip" = list('sound/voice/speech/sfx-blipmale.wav'),
	"Female / plural blip" = list('sound/voice/speech/sfx-blipfemale.wav'),
	"Blurble - Trumpet" = list('sound/voice/speech/blurble/trumpet1.ogg', 'sound/voice/speech/blurble/trumpet2.ogg', 'sound/voice/speech/blurble/trumpet3.ogg', 'sound/voice/speech/blurble/trumpet4.ogg', 'sound/voice/speech/blurble/trumpet5.ogg'),
	"Blurble - Bassoon" = list('sound/voice/speech/blurble/bassoon1.ogg', 'sound/voice/speech/blurble/bassoon2.ogg', 'sound/voice/speech/blurble/bassoon3.ogg', 'sound/voice/speech/blurble/bassoon4.ogg', 'sound/voice/speech/blurble/bassoon5.ogg'),
	"Blurble - Mandolin" = list('sound/voice/speech/blurble/mandolin1.ogg', 'sound/voice/speech/blurble/mandolin2.ogg', 'sound/voice/speech/blurble/mandolin3.ogg', 'sound/voice/speech/blurble/mandolin4.ogg', 'sound/voice/speech/blurble/mandolin5.ogg'),
	"Blurble - Flute" = list('sound/voice/speech/blurble/flute1.ogg', 'sound/voice/speech/blurble/flute2.ogg', 'sound/voice/speech/blurble/flute3.ogg', 'sound/voice/speech/blurble/flute4.ogg', 'sound/voice/speech/blurble/flute5.ogg'),
	"Blurble - Accordion" = list('sound/voice/speech/blurble/accordion1.ogg', 'sound/voice/speech/blurble/accordion2.ogg', 'sound/voice/speech/blurble/accordion3.ogg', 'sound/voice/speech/blurble/accordion4.ogg', 'sound/voice/speech/blurble/accordion5.ogg'),
	"Blurble - Celesta" = list('sound/voice/speech/blurble/celesta1.ogg', 'sound/voice/speech/blurble/celesta2.ogg', 'sound/voice/speech/blurble/celesta3.ogg', 'sound/voice/speech/blurble/celesta4.ogg', 'sound/voice/speech/blurble/celesta5.ogg'),
	SPECIES_KROOT = list('sound/voice/speech/blurble/kroot1.ogg', 'sound/voice/speech/blurble/kroot2.ogg', 'sound/voice/speech/blurble/kroot3.ogg', 'sound/voice/speech/blurble/kroot4.ogg', 'sound/voice/speech/blurble/kroot5.ogg'),
	SPECIES_ASTARTES = list('sound/voice/speech/blurble/astartes1.ogg', 'sound/voice/speech/blurble/astartes2.ogg', 'sound/voice/speech/blurble/astartes3.ogg', 'sound/voice/speech/blurble/astartes4.ogg', 'sound/voice/speech/blurble/astartes5.ogg'),
	SPECIES_ORK = list('sound/voice/speech/blurble/ork1.ogg', 'sound/voice/speech/blurble/ork2.ogg', 'sound/voice/speech/blurble/ork3.ogg', 'sound/voice/speech/blurble/ork4.ogg', 'sound/voice/speech/blurble/ork5.ogg'),
	SPECIES_OGRYN = list('sound/voice/speech/blurble/ogryn1.ogg', 'sound/voice/speech/blurble/ogryn2.ogg', 'sound/voice/speech/blurble/ogryn3.ogg', 'sound/voice/speech/blurble/ogryn4.ogg', 'sound/voice/speech/blurble/ogryn5.ogg'),
	"Off" = null
)

/proc/speech_clip(style, bodytype, message_length)
	if(style == "Automatic")
		switch(bodytype)
			if(MALE)
				style = "Male"
			if(FEMALE)
				style = "Female"
			if(PLURAL)
				style = "Plural"
			else
				style = "Neutral"
	var/list/clips = speech_styles[style]
	if(length(clips))
		return clips[clamp(1 + round(message_length / 20), 1, length(clips))]

/datum/species/var/fixed_speech_style
/datum/species/kroot/fixed_speech_style = SPECIES_KROOT
/datum/species/human/astartes/fixed_speech_style = SPECIES_ASTARTES
/datum/species/ork/fixed_speech_style = SPECIES_ORK
/datum/species/human/ogryn/fixed_speech_style = SPECIES_OGRYN

/proc/can_choose_speech(species_name)
	return species_name == SPECIES_HUMAN || species_name == SPECIES_TAU

/proc/speech_frequency(pitch)
	return 1 + sanitize_integer(pitch, -SPEECH_PITCH_LIMIT, SPEECH_PITCH_LIMIT) / 100

/proc/speech_sound_at_pitch(clip, pitch)
	var/sound/voice = sound(clip, volume = 20)
	voice.frequency = speech_frequency(pitch)
	return voice

/mob/living/carbon/human/var/speech_style = "Off"
/mob/living/carbon/human/var/speech_pitch = 0

/mob/living/carbon/human/proc/set_character_speech(style, pitch)
	if(can_choose_speech(species.name))
		speech_style = style
		speech_pitch = pitch
	else
		speech_style = species.fixed_speech_style || "Off"
		speech_pitch = 0

/mob/living/carbon/human/proc/copied_speech(identity)
	var/list/voice = warp_disguise?["Voice"]
	if(voice && (!identity || identity == voice["identity"]))
		return voice
	if(chimera?.voice)
		return chimera.voice_styles[identity || voice_key()]

/mob/living/carbon/human/proc/character_speech_frequency(identity)
	var/list/voice = copied_speech(identity)
	if(voice)
		return speech_frequency(voice["pitch"])
	return (identity || voice_key()) == weakref(src) ? speech_frequency(speech_pitch) : 1

/mob/living/carbon/human/proc/character_speech_clip(message_length, identity)
	var/list/voice = copied_speech(identity)
	if(voice)
		return speech_clip(voice["style"], voice["gender"], message_length)
	var/changed = (identity || voice_key()) != weakref(src)
	if(speech_style == "Off" || (species.speech_sounds && !changed))
		return
	return speech_clip(changed ? "Neutral" : speech_style, gender, message_length)

/mob/living/carbon/human/handle_speech_sound(message, identity)
	if(identity == weakref(src) && species.speech_sounds && prob(species.speech_chance))
		return list(sound(pick(species.speech_sounds)), 50)
	return list(character_speech_clip(length_char(message), identity), 20)

/mob/living/carbon/human/can_speak(datum/language/speaking)
	if(species && speaking && (speaking.name in species.assisted_langs))
		for(var/obj/item/organ/internal/voicebox/I in src.internal_organs)
			if(I.is_usable() && I.assists_languages[speaking])
				return TRUE
		return FALSE
	. = ..()

/mob/living/carbon/human/parse_language(message)
	var/prefix = copytext_char(message,1,2)
	if(length(message) >= 1 && prefix == get_prefix_key(/singleton/prefix/audible_emote))
		return all_languages["Noise"]

	if(length(message) >= 2 && is_language_prefix(prefix))
		var/language_prefix = lowertext(copytext_char(message, 2 ,3))
		var/datum/language/L = language_keys[language_prefix]
		if (can_speak(L))
			return L

	return null
