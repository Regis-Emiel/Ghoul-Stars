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
