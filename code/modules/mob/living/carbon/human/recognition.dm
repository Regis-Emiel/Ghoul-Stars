// The native mouseover is shared by every viewer, including during SSD.
/mob/living/carbon/human/var/uses_recognition = FALSE

/mob/living/carbon/human/SetName(new_name)
	if(uses_recognition && new_name == real_name)
		new_name = public_description()
	return ..(new_name)

/mob/living/carbon/human/var/altered_face
/mob/living/carbon/human/var/weakref/resembles

/mob/living/carbon/human/proc/enable_recognition()
	if(uses_recognition || istype(src, /mob/living/carbon/human/genestealer))
		return
	uses_recognition = TRUE
	SetName(public_description())

// Aliases can differ between listeners. Match the real name here.
/proc/imitated_person(label)
	var/weakref/match
	for(var/mob/living/carbon/human/H in SSmobs.mob_list)
		if(!H.uses_recognition || !cmptext(label, H.real_name))
			continue
		if(match)
			return
		match = weakref(H)
	return match

/mob/living/carbon/human/proc/set_facial_disguise(label)
	fake_name = label
	altered_face = label ? "face-[sequential_id("facial_disguise")]" : null
	resembles = label ? imitated_person(label) : null
	SetName(get_visible_name())

/mob/living/carbon/human/proc/face_key()
	return warp_disguise?["Appearance"]?["key"] || altered_face || weakref(src)

/mob/living/carbon/human/proc/face_visible()
	if(flies_hide_face())
		return FALSE
	if((wear_mask && (wear_mask.flags_inv & HIDEFACE)) || (head && (head.flags_inv & HIDEFACE)))
		return FALSE
	var/obj/item/organ/external/H = get_organ(BP_HEAD)
	return real_name && H && !(H.status & ORGAN_DISFIGURED) && !H.is_stump() && !(MUTATION_HUSK in mutations)

/mob/living/carbon/human/proc/public_description()
	if(!face_visible())
		return "Unknown figure"
	if(warp_disguise?["Appearance"])
		return warp_disguise["Appearance"]["description"]
	if(chimera || species.name == SPECIES_OGRYN || species.name == SPECIES_KROOT || species.name == SPECIES_PURESTRAIN || species.name == SPECIES_PATRIARCH)
		return species.name
	var/person = gender == FEMALE ? "woman" : (gender == MALE ? "man" : "person")
	if(age < 30)
		return "Young [person]"
	if(age < 45)
		return capitalize(person)
	if(age < 60)
		return "Middle-aged [person]"
	return "Elderly [person]"

/mob/proc/shipmate(mob/other)
	var/datum/job/ours = mind?.assigned_job
	var/datum/job/theirs = other.mind?.assigned_job
	return ours && theirs && (ours.type in GLOB.using_map.allowed_jobs) && (theirs.type in GLOB.using_map.allowed_jobs)

/mob/living/carbon/human/proc/presented_id_name()
	var/obj/item/card/id/card = wear_id?.GetIdCard()
	if(!card?.registered_name || card.registered_name == "Unknown")
		return
	if(istype(card, /obj/item/card/id/syndicate))
		var/obj/item/card/id/syndicate/agent = card
		if(agent.registered_user == src)
			return agent.registered_name
	else if(!fake_name && !warp_disguise?["Appearance"] && card.photo_subject?.resolve() == src && card.registered_name == real_name)
		return card.registered_name

/mob/living/carbon/human/MouseEntered(location, control, params)
	. = ..()
	if(uses_recognition && wear_id && ismob(usr))
		usr.observe_worn_id(src)

/mob/proc/can_see_person(mob/living/carbon/human/H, distance = world.view)
	return H && stat == CONSCIOUS && !sleeping && !is_blind() && isturf(loc) && isturf(H.loc) && z == H.z && !H.is_invisible_to(src) && (H in view(distance, src))

/mob/proc/observe_worn_id(mob/living/carbon/human/H, visible = FALSE)
	if(!mind || src == H || !H.uses_recognition || !H.wear_id || !H.face_visible())
		return
	var/label = H.presented_id_name()
	if(!label)
		return
	var/cover = istype(H.wear_id.GetIdCard(), /obj/item/card/id/syndicate)
	var/face = H.face_key()
	if((cover ? mind.remembered_covers?[face] : mind.known_mobs?[face]) == label)
		return
	if(visible || can_see_person(H))
		mind.remember_face(H, label, cover)

/mob/proc/recognised_face(mob/living/carbon/human/H)
	if(src == H || isghost(src))
		return H.real_name
	if(!H.uses_recognition)
		return H.name
	if(!H.face_visible())
		return
	var/face = H.face_key()
	var/cover = mind?.remembered_covers?[face]
	if(cover && cover == H.presented_id_name())
		return cover
	var/known = mind?.known_mobs?[face]
	if(known)
		return known
	if(H.fake_name || H.warp_disguise?["Appearance"])
		var/weakref/model = H.warp_disguise?["Appearance"]?["face"] || H.resembles
		var/mob/living/carbon/human/original = model?.resolve()
		if(original)
			if(original == src || shipmate(original))
				return original.real_name
			return mind?.known_mobs?[model] || cover
	else if(shipmate(H))
		return H.real_name
	return cover

/mob/proc/knows_target(mob/M)
	if(!ishuman(M))
		return TRUE
	return !!recognised_face(M)

/mob/living/carbon/human/proc/voice_key()
	if(warp_disguise?["Voice"])
		return warp_disguise["Voice"]["identity"]
	if(chimera?.voice)
		return chimera.voices[chimera.voice]
	var/obj/item/voice_changer/changer = active_voice_changer()
	return changer ? (changer.imitated_voice || "synthetic-[lowertext(changer.voice)]") : weakref(src)

/mob/proc/familiar_voice(identity)
	if(istype(identity, /weakref))
		var/weakref/ref = identity
		var/mob/living/carbon/human/original = ref.resolve()
		if(original && (original == src || shipmate(original)))
			return original.real_name
	return mind?.known_voices?[identity]

/mob/proc/perceived_voice(mob/living/speaker, remember = TRUE)
	if(ishuman(speaker))
		return recognised_voice(speaker, remember = remember)
	return speaker.GetVoice()

/mob/proc/recognised_voice(mob/living/carbon/human/H, identity, learn_as, remember = TRUE)
	if(!H.uses_recognition || isghost(src) || src == H)
		return H.GetVoice()
	identity = identity || H.voice_key()
	// A witnessed match can correct a voice first heard under an alias.
	if(learn_as && remember && mind && learn_as == H.real_name && identity == weakref(H) && !H.fake_name && !shipmate(H) && mind.known_voices?[identity] != learn_as)
		LAZYSET(mind.known_voices, identity, learn_as)
	return voice_label(identity, learn_as, remember)

/proc/anonymous_speaker(list/voices, identity)
	if(!voices[identity])
		var/number = length(voices) + 1
		voices[identity] = "Voice [number < 10 ? "0" : ""][number]"
	return voices[identity]

/mob/proc/voice_label(identity, learn_as, remember = TRUE)
	if(!mind || !identity)
		return "Unknown"
	var/label = familiar_voice(identity)
	if(label)
		return label
	if(learn_as && remember)
		LAZYSET(mind.known_voices, identity, learn_as)
		return learn_as
	label = mind.unfamiliar_voices?[identity]
	if(!label && remember)
		LAZYINITLIST(mind.unfamiliar_voices)
		return anonymous_speaker(mind.unfamiliar_voices, identity)
	return label || "Unknown"

/mob/proc/can_study_face(mob/living/carbon/human/H, distance = 1)
	return isliving(src) && mind && src != H && H?.uses_recognition && H.face_visible() && can_see_person(H, distance) && (distance != 1 || Adjacent(H))

/mob/living/carbon/human/verb/introduce()
	set category = "Character"
	set name = "Introduce Self"
	set desc = "Give a name to people within three tiles who can see your face and understand you."

	var/client/speaker = client
	var/datum/mind/original = mind
	var/face = face_key()
	var/chosen = input(src, "What name will you give? You may use an alias.", "Introduce Self") as null|text
	if(!chosen || !speaker || client != speaker || !original || mind != original || face != face_key() || stat != CONSCIOUS)
		return
	var/label = chosen == real_name ? real_name : sanitizeName(chosen)
	if(!label)
		to_chat(src, SPAN_WARNING("Enter a valid name."))
		return
	if(!uses_recognition || !face_visible())
		to_chat(src, SPAN_WARNING("Your face needs to be visible."))
		return
	var/datum/language/language = get_default_language()
	if(!language || (language.flags & (NONVERBAL | SIGNLANG | INNATE | HIVEMIND)) || !can_speak(language))
		to_chat(src, SPAN_WARNING("Choose a spoken language to introduce yourself."))
		return
	say("My name is [label].", language, introduced_as = label)

/mob/living/carbon/human/proc/spoken_introduction(message, introduced_as, known_name)
	if(introduced_as)
		return findtext(html_decode(message), "My name is [introduced_as].") ? introduced_as : null
	if(known_name)
		return
	var/label
	if(findtext(message, "My name is ") == 1)
		label = copytext(message, length("My name is ") + 1)
	else if(findtext(message, "You can call me ") == 1)
		label = copytext(message, length("You can call me ") + 1)
	else
		return
	if(copytext(label, -1) in list(".", "!"))
		label = copytext(label, 1, -1)
	label = trimtext(html_decode(label))
	if(real_name && cmptext(label, real_name))
		return real_name
	var/static/regex/name_words = regex(@"^[A-Z][A-Za-z]*(?:(?: [A-Z]|['-][A-Za-z])[A-Za-z]*)*$")
	var/static/regex/consonant_run = regex(@"[bcdfghjklmnpqrstvwxz]{5}", "i")
	if(label && label == sanitizeName(label) && name_words.Find(label) && !consonant_run.Find(label))
		return label

/mob/proc/learn_introduction(mob/living/carbon/human/H, label)
	if(is_deaf() || get_sound_volume_multiplier() < 0.2 || !can_study_face(H, 3))
		return
	mind.remember_claim(H.face_key(), label)
	var/face = H.face_key()
	if(!recognised_face(H) || (!mind.known_mobs?[face] && !shipmate(H) && !H.presented_id_name() && !H.resembles))
		mind.remember_face(H, mind.introduced_names[face])

/mob/living/carbon/human/proc/investigation_valid(mob/user, client/investigator, datum/mind/observer, face, claim, disputed, obj/item/card/id/card, support)
	if(QDELETED(user) || !investigator || user.client != investigator || !observer || user.mind != observer)
		return FALSE
	if(!user.can_study_face(src) || face != face_key() || observer.introduced_names?[face] != claim || observer.conflicting_claims?[face] != disputed)
		return FALSE
	return wear_id?.GetIdCard() == card && presented_id_name() == support

/mob/living/carbon/human/proc/investigate_face(mob/user)
	if(!user.can_study_face(src))
		return
	var/face = face_key()
	var/datum/mind/observer = user.mind
	var/claim = observer.introduced_names?[face]
	if(!claim)
		return
	var/disputed = observer.conflicting_claims?[face]
	var/support = presented_id_name()
	var/datum/callback/check = new(src, PROC_REF(investigation_valid), user, user.client, observer, face, claim, disputed, wear_id?.GetIdCard(), support)
	to_chat(user, SPAN_NOTICE("You consider how [src] introduced themselves as [claim]."))
	if(do_after_detailed(user, 5 SECONDS, src, DO_DEFAULT | DO_USER_UNIQUE_ACT | DO_PUBLIC_PROGRESS | DO_BAR_OVER_USER, continue_check = check) || !invoke(check))
		return
	if(suspicious_claim(observer, user.get_scaled_skill(SKILL_FORENSICS)))
		to_chat(user, SPAN_WARNING("Something about the name [claim] doesn't ring true."))
	else
		to_chat(user, SPAN_NOTICE("You find nothing conclusive about the name [claim]."))

/mob/living/carbon/human/proc/suspicious_claim(datum/mind/observer, skill)
	var/face = face_key()
	var/claim = observer.introduced_names?[face]
	if(!claim)
		return FALSE
	if(!observer.investigation_rolls?[face])
		LAZYSET(observer.investigation_rolls, face, rand(1, 100))
	return observer.investigation_rolls[face] <= mortis_identity_chance(skill) && (observer.conflicting_claims?[face] || (!cmptext(claim, real_name) && !cmptext(claim, presented_id_name())))

/proc/mortis_identity_chance(skill)
	var/static/list/chances = list(0, 10, 30, 60, 85)
	return skill_curve(chances, skill)
