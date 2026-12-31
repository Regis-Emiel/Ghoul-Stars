/datum/unit_test/recognition
	name = "Recognition - independent faces, claims and voices"

/datum/unit_test/recognition/start_test()
	var/turf/site = get_safe_turf()
	if(!site)
		fail("No recognition test turf.")
		return TRUE
	var/mob/living/carbon/human/listener = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/A = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/B = new(site, SPECIES_HUMAN)
	var/datum/mind/M = new("recognitiontest")
	M.current = listener
	listener.mind = M
	A.real_name = "Marcus"
	B.real_name = A.real_name
	A.enable_recognition()
	B.enable_recognition()
	var/list/errors = list()
	A.real_name = "Marcus O'Brien"
	for(var/phrase in list("My name is Marcus O'Brien", "you can call me marcus o'brien!"))
		var/offered = A.spoken_introduction(A.format_say_message(phrase))
		if(offered != A.real_name)
			errors += "missed [phrase]"
	for(var/phrase in list("My Name is Citizen Fluffington", "You can call me Citizen Fluffington!"))
		if(A.spoken_introduction(A.format_say_message(phrase)) != "Citizen Fluffington")
			errors += "missed alias [phrase]"
	for(var/phrase in list("My name is jbrjeidjwksoofn", "My name is Jbrjeidjwksoofn", "My name is not for your concern", "My name is Fox and I know you.", "He said my name is Marcus O'Brien.", "You can call me Marcus O'Brien?", "My name is ****.", "I am Fox."))
		if(A.spoken_introduction(A.format_say_message(phrase)))
			errors += "accepted [phrase]"
	A.real_name = "Marcus"
	if(A.spoken_introduction("My name is Fox.", "Fox") != "Fox" || A.spoken_introduction("My name is ***.", "Fox"))
		errors += "explicit alias"
	listener.learn_introduction(A, A.spoken_introduction("My name is Marcus."))
	if(listener.recognised_face(A) != "Marcus")
		errors += "spoken introduction"
	if(A.spoken_introduction("You can call me Fox.", null, listener.recognised_face(A)))
		errors += "automatic alias after recognition"
	M.reset()
	listener.learn_introduction(A, A.spoken_introduction("You can call me Fox."))
	if(listener.recognised_face(A) != "Fox" || A.spoken_introduction("My name is Marcus.", null, listener.recognised_face(A)))
		errors += "first spoken alias"
	M.reset()
	listener.blinded = 1
	listener.learn_introduction(B, "Invisible")
	if(M.introduced_names)
		errors += "blind introduction"
	listener.blinded = 0
	listener.ear_deaf = 1
	listener.learn_introduction(B, "Silent")
	if(M.introduced_names || M.unfamiliar_voices)
		errors += "deaf introduction"
	listener.ear_deaf = 0
	B.alpha = 0
	if(listener.can_study_face(B, 3))
		errors += "invisible face"
	B.alpha = 255
	listener.learn_introduction(B, "First")
	listener.learn_introduction(B, "Second")
	if(listener.recognised_face(B) != "First" || !M.conflicting_claims?[B.face_key()])
		errors += "first introduction"
	M.reset()
	var/obj/item/card/id/card = new(A)
	card.registered_name = A.real_name
	card.photo_subject = weakref(B)
	A.wear_id = card
	listener.observe_worn_id(A, TRUE)
	if(listener.recognised_face(A))
		errors += "borrowed ID"
	card.photo_subject = weakref(A)
	listener.observe_worn_id(A, TRUE)
	if(listener.recognised_face(A) != "Marcus" || M.known_voices || M.unfamiliar_voices)
		errors += "silent ID"
	if(listener.recognised_voice(A) != "Voice 01" || listener.recognised_voice(B) != "Voice 02")
		errors += "duplicate names"
	if(listener.recognised_voice(A, A.voice_key(), listener.recognised_face(A)) != "Marcus")
		errors += "local speech"
	A.real_name = "Renamed"
	if(listener.recognised_voice(A) != "Marcus" || listener.recognised_voice(B) != "Voice 02")
		errors += "rename"
	var/obj/item/card/id/syndicate/agent = new(A)
	agent.register_user(A)
	agent.registered_name = "Lucius"
	A.wear_id = agent
	listener.observe_worn_id(A, TRUE)
	if(listener.recognised_face(A) != "Lucius" || listener.recognised_voice(A) != "Marcus")
		errors += "cover"
	var/face = A.face_key()
	M.remember_claim(face, "Lucius")
	LAZYSET(M.investigation_rolls, face, 30)
	if(A.suspicious_claim(M, SKILL_TRAINED))
		errors += "supported claim"
	M.remember_claim(face, "Other")
	if(!A.suspicious_claim(M, SKILL_TRAINED) || A.suspicious_claim(M, SKILL_BASIC) || M.introduced_names[face] != "Lucius" || M.investigation_rolls[face] != 30)
		errors += "contradiction or reroll"
	A.wear_id = null
	if(listener.recognised_face(A) != "Marcus")
		errors += "cover removal"
	agent.unset_registered_user(A)
	if(agent.register_user(B))
		errors += "ownership"
	agent.factory_reset()
	if(agent.front || agent.side || agent.photo_subject || agent.registered || agent.registered_user)
		errors += "factory reset"
	A.set_facial_disguise("Altered")
	if(listener.recognised_face(A) || A.name == "Altered" || listener.recognised_voice(A) != "Marcus")
		errors += "surgery"
	A.set_facial_disguise(null)
	var/obj/item/clothing/mask/chameleon/voice/mask = new(A)
	A.wear_mask = mask
	mask.changer.active = TRUE
	mask.changer.configure_voice("Fabricated")
	if(listener.recognised_voice(A) == "Marcus" || A.face_visible())
		errors += "mask"
	mask.changer.imitated_voice = weakref(B)
	if(listener.recognised_voice(A) != "Voice 02")
		errors += "imitation"
	A.wear_mask = null
	var/list/transcript = list()
	if(anonymous_speaker(transcript, B.voice_key()) != "Voice 01" || anonymous_speaker(transcript, A.voice_key()) != "Voice 02" || anonymous_speaker(transcript, B.voice_key()) != "Voice 01")
		errors += "transcript"
	var/mob/living/carbon/human/replacement = new(site, SPECIES_HUMAN)
	listener.rest = new /obj/screen()
	replacement.rest = new /obj/screen()
	M.transfer_to(replacement)
	if(replacement.recognised_face(A) != "Marcus" || replacement.recognised_voice(A) != "Marcus")
		errors += "mind transfer"
	M.transfer_to(listener)
	qdel(replacement)
	var/obj/item/organ/internal/lungs/L = listener.internal_organs_by_name[listener.species.breathing_organ]
	listener.failed_last_breath = TRUE
	L.breath_fail_ratio = 0.5
	listener.say("Testing a whispered introduction.", listener.get_default_language())
	if(!findtext(M.last_words, "whispered"))
		errors += "shortness of breath"
	L.breath_fail_ratio = 0.8
	listener.say("My name is Marcus.", listener.get_default_language(), introduced_as = "Marcus")
	if(!M.last_words || findtext(M.last_words, "Marcus"))
		errors += "garbled introduction"
	M.reset()
	if(M.known_mobs || M.remembered_covers || M.known_voices || M.unfamiliar_voices || M.introduced_names || M.conflicting_claims || M.investigation_rolls)
		errors += "memory reset"
	qdel(listener)
	qdel(A)
	qdel(B)
	qdel(M)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Identities and aliases verified.")
	return TRUE

/datum/unit_test/blurble
	name = "Speech - instrumental voices"

/datum/unit_test/blurble/start_test()
	var/list/errors = list()
	var/datum/preferences/P = new
	P.player_setup = new(P)
	var/datum/category_item/player_setup_item/physical/body/body = new(P.player_setup.categories_by_name["Physical"])
	var/mob/living/carbon/human/H = new(get_safe_turf(), SPECIES_HUMAN)
	var/datum/category_item/player_setup_item/player_global/ui/ui = new(P.player_setup.categories_by_name["Global"])
	if(P.speech_level(20) != 10 || P.speech_level(15) != 7.5)
		errors += "default volume [P.speech_volume]"
	for(var/level in list(0, 1, 50, 100, -1, 101))
		P.speech_volume = level
		var/datum/pref_record_writer/json_list/settings = new(3)
		ui.save_preferences(settings)
		P.speech_volume = 42
		var/datum/pref_record_reader/json_list/saved = new(settings.data)
		ui.load_preferences(saved)
		var/expected_level = (level < 0 || level > 100) ? 50 : level
		if(P.speech_volume != expected_level || P.speech_level(20) != 20 * expected_level / 100 || P.speech_level(15) != 15 * expected_level / 100)
			errors += "volume [level] loaded as [P.speech_volume]"
		qdel(settings)
		qdel(saved)
	qdel(ui)
	var/line = "a"
	while(length(line) < 200)
		line += line
	body.OnTopic(null, list("speech_pitch" = "6"), H)
	body.OnTopic(null, list("speech_pitch" = "99"), H)
	if(P.speech_pitch != 6 || speech_frequency(null) != 1 || speech_frequency(-99) != 1)
		errors += "pitch bounds [P.speech_pitch]"
	if(length(character_speech_choices) != 7 || character_speech_choices["Off"] != "Off")
		errors += "speech menu [english_list(character_speech_choices)]"
	for(var/old_style in list("Automatic", "Male", "Female", "Male blip"))
		P.speech_style = old_style
		body.sanitize_character()
		if(P.speech_label() != "Trumpet")
			errors += "legacy choice [old_style] became [P.speech_label()]"
	for(var/instrument in list("Trumpet", "Bassoon", "Mandolin", "Flute", "Accordion", "Celesta"))
		var/style = "Blurble - [instrument]"
		P.speech_style = character_speech_choices[instrument]
		var/datum/pref_record_writer/json_list/W = new(3)
		body.save_character(W)
		P.speech_style = "Off"
		P.speech_pitch = 0
		var/datum/pref_record_reader/json_list/R = new(W.data)
		body.load_character(R)
		body.sanitize_character()
		var/form = body.content(H)
		if(!findtextEx(form, "Speech Sound") || findtext(form, "Blurble") || !findtextEx(form, ">[instrument]</a>"))
			errors += "speech label [instrument]"
		if(P.speech_style != style || P.speech_pitch != 6)
			errors += "[style] loaded as [P.speech_style] at [P.speech_pitch]"
		H.set_character_speech(P.speech_style, P.speech_pitch)
		for(var/size in list(1, 19, 20, 39, 40, 59, 60, 79, 80, 200))
			var/tier = 1 + (size >= 20) + (size >= 40) + (size >= 60) + (size >= 80)
			var/expected = "sound/voice/speech/blurble/[lowertext(instrument)][tier].ogg"
			var/list/local_clip = H.handle_speech_sound(copytext(line, 1, size + 1), H.voice_key())
			if("[local_clip[1]]" != expected || local_clip[1] != H.character_speech_clip(size) || local_clip[1] != speech_clip(style, H.gender, size))
				errors += "[style], [size] characters gave [local_clip[1]]"
		qdel(R)
		qdel(W)
	if(speech_clip("Off", MALE, 40) || speech_clip("Automatic", MALE, 40) != speech_clip("Male", MALE, 40))
		errors += "Off or Automatic changed"
	for(var/kind in list(SPECIES_HUMAN, SPECIES_TAU, SPECIES_KROOT, SPECIES_ASTARTES, SPECIES_ORK, SPECIES_OGRYN))
		P.species = kind
		P.speech_pitch = 0
		body.OnTopic(null, list("speech_pitch" = "-6"), H)
		var/page = body.content(H)
		var/allowed = kind == SPECIES_HUMAN || kind == SPECIES_TAU
		if(!!findtext(page, "speech_style=") != allowed || !!findtext(page, "speech-pitch") != allowed || P.speech_pitch != (allowed ? -6 : 0))
			errors += "[kind] controls or pitch [P.speech_pitch]"
	var/mob/living/carbon/human/tau = new(H.loc, SPECIES_TAU)
	tau.set_character_speech("Blurble - Flute", -6)
	var/sound/preview = speech_sound_at_pitch(tau.character_speech_clip(40), -6)
	if(tau.character_speech_clip(40) != speech_clip("Blurble - Flute", MALE, 40) || abs(tau.character_speech_frequency() - 0.94) > 0.001 || preview.frequency != tau.character_speech_frequency())
		errors += "Tau voice or preview [preview.frequency]"
	if(abs(H.character_speech_frequency() - 1.06) > 0.001 || H.character_speech_frequency("synthetic") != 1)
		errors += "Human or synthetic pitch"
	var/sound/host_voice = H.possession_speech(tau, "Test", FALSE)
	var/sound/daemon_voice = H.possession_speech(tau, "Test", TRUE)
	if(host_voice?.frequency != H.character_speech_frequency() || daemon_voice?.frequency != 1 || daemon_voice?.file != speech_clip("Plural", H.gender, 4))
		errors += "possession pitch or daemon voice"
	H.copy_warp_aspect(tau, "Voice", PSI_RANK_EPSILON)
	if(H.character_speech_frequency() != tau.character_speech_frequency() || H.character_speech_clip(40) != tau.character_speech_clip(40))
		errors += "disguised voice"
	var/list/fixed = list(SPECIES_KROOT = "kroot", SPECIES_ASTARTES = "astartes", SPECIES_ORK = "ork", SPECIES_OGRYN = "ogryn")
	for(var/kind in fixed)
		tau.set_species(kind)
		if(tau.speech_style != kind || tau.speech_pitch)
			errors += "[kind] transition gave [tau.speech_style], [tau.speech_pitch]"
		var/mob/living/carbon/human/speaker = new(H.loc, kind)
		if(speaker.speech_style != kind)
			errors += "[kind] spawned with [speaker.speech_style]"
		speaker.set_character_speech("Blurble - Flute", 6)
		for(var/tier in 1 to 5)
			var/size = 1 + (tier - 1) * 20
			var/list/local_clip = speaker.handle_speech_sound(copytext(line, 1, size + 1), speaker.voice_key())
			if("[local_clip[1]]" != "sound/voice/speech/blurble/[fixed[kind]][tier].ogg" || local_clip[1] != speaker.character_speech_clip(size) || speaker.character_speech_frequency() != 1)
				errors += "[kind] tier [tier] gave [local_clip[1]], pitch [speaker.speech_pitch]"
		qdel(speaker)
	tau.set_species(SPECIES_TAU)
	if(tau.character_speech_clip(40))
		errors += "Tau retained [tau.speech_style]"
	qdel(tau)
	qdel(body)
	qdel(P.player_setup)
	qdel(P)
	qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Voices verified.")
	return TRUE

/datum/unit_test/gothic_speech
	name = "Speech - Gothic vocabulary"

/datum/unit_test/gothic_speech/start_test()
	var/list/errors = list()
	var/datum/language/gothic = all_languages[LANGUAGE_LOW_GOTHIC]
	var/list/cases = list(
		"Jesus, coffee!" = "Emperor, recaf!",
		"Jesus  Christ! COFFEE!" = "God-Emperor! RECAF!",
		"Christ's radio, two PDAs and photos." = "God-Emperor's vox, two data-slates and picts.",
		"Coffee, brandy, cognac, cigarettes." = "Recaf, amasec, amasec, lho-sticks.",
		"two coffees and radios" = "two recafs and vox sets",
		"https://example.org/coffee coffee" = "https://example.org/coffee recaf"
	)
	for(var/input_text in cases)
		var/result = gothic.gothic_speech(input_text)
		if(result != cases[input_text])
			errors += "[input_text] became [result]"
	var/unchanged = "Christmas Christina coffeehouse coffee2 brandywine beer wine whiskey rum vodka God"
	if(gothic.gothic_speech(unchanged) != unchanged)
		errors += "changed unrelated words"
	for(var/id in list(LANGUAGE_HIGH_GOTHIC, LANGUAGE_PROTO_GOTHIC, LANGUAGE_UNDERHIVE, LANGUAGE_ORKISH))
		var/datum/language/L = all_languages[id]
		if(L.gothic_speech("coffee") != (id == LANGUAGE_ORKISH ? "coffee" : "recaf"))
			errors += "wrong vocabulary for [id]"
	var/mob/living/carbon/human/H = new(get_safe_turf(), SPECIES_HUMAN)
	var/datum/mind/M = new("gothictest")
	M.current = H
	H.mind = M
	H.say("Jesus, coffee!", gothic, whispering = TRUE)
	if(M.last_words != "Emperor, recaf!")
		errors += "whisper became [M.last_words]"
	H.say("My name is Brandy.", gothic, introduced_as = "Brandy")
	if(M.last_words != "My name is Brandy.")
		errors += "introduction became [M.last_words]"
	qdel(H)
	qdel(M)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Vocabulary verified.")
	return TRUE
