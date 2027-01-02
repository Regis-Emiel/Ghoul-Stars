// Body, names and speech adapted from TheVanderlin/40K-Eipharius (9d1c122).
/datum/species/human/ogryn
	name = SPECIES_OGRYN
	name_plural = "Ogryns"
	bonus_languages = list(LANGUAGE_LOW_GOTHIC)
	description = "Ogryns are massive Imperial abhumans from high-gravity worlds. They move slowly and can withstand considerable pain. Their bulk protects their torso from gunfire but leaves their head exposed. They understand Low Gothic and speak in short, emphatic bursts."
	icon_template = 'icons/mob/human_races/species/template_tall.dmi'
	icon_height = 40
	icobase = 'icons/map_project/port/r_ogryn.dmi'
	deform = 'icons/map_project/port/r_ogryn.dmi'
	spawn_flags = SPECIES_CAN_JOIN | SPECIES_NO_FBP_CHARGEN | SPECIES_NO_FBP_CONSTRUCTION
	appearance_flags = 0
	override_limb_types = list(
		BP_HEAD = /obj/item/organ/external/head/ogryn,
		BP_CHEST = /obj/item/organ/external/chest/ogryn,
		BP_GROIN = /obj/item/organ/external/groin/ogryn
	)
	override_organ_types = list(
		BP_HEART = /obj/item/organ/internal/heart/ogryn,
		BP_LUNGS = /obj/item/organ/internal/lungs/ogryn,
		BP_LIVER = /obj/item/organ/internal/liver/ogryn,
		BP_KIDNEYS = /obj/item/organ/internal/kidneys/ogryn,
		BP_STOMACH = /obj/item/organ/internal/stomach/ogryn
	)
	inherent_verbs = list()
	genders = list(MALE, FEMALE)
	mob_size = MOB_LARGE
	strength = STR_VHIGH
	grapple_rank = 2
	grapple_modifiers = list("strength" = 1.25, "resistance" = 1.20)
	unarmed_types = list(/datum/unarmed_attack/stomp/strong, /datum/unarmed_attack/kick/strong, /datum/unarmed_attack/punch/strong, /datum/unarmed_attack/bite)
	total_health = 300
	trauma_survival = 105 SECONDS
	arrest_survival = 65 SECONDS
	exsanguination_survival = 35 SECONDS
	las_brain_multiplier = 1.65
	blood_volume = 800
	slowdown = 1
	hunger_factor = DEFAULT_HUNGER_FACTOR * 1.5
	stun_mod = 0.72
	weaken_mod = 0.64
	traits = list(
		/singleton/trait/general/toughness = TRAIT_LEVEL_MAJOR,
		/singleton/trait/general/pain_tolerance = TRAIT_LEVEL_MINOR,
		/singleton/trait/general/heavy_build = TRAIT_LEVEL_MAJOR
	)

/datum/species/human/ogryn/New()
	..()
	injury_modifiers["torso_projectile"] = 0.94
	injury_modifiers["head_projectile"] = 1.06
	preview_icon = icon(icobase, "preview", SOUTH)

/obj/item/organ/external/chest/ogryn
	max_damage = 145

/obj/item/organ/external/groin/ogryn
	max_damage = 135

/obj/item/organ/external/head/ogryn
	max_damage = 95
	draw_eyes = FALSE // Already on the Ogryn head sprite.

/obj/item/organ/internal/heart/ogryn
	name = "Ogryn heart"
	max_damage = 60

/obj/item/organ/internal/lungs/ogryn
	name = "Ogryn lungs"
	max_damage = 90

/obj/item/organ/internal/liver/ogryn
	name = "Ogryn liver"
	max_damage = 90

/obj/item/organ/internal/kidneys/ogryn
	name = "Ogryn kidneys"
	max_damage = 90

/obj/item/organ/internal/stomach/ogryn
	name = "Ogryn stomach"
	max_damage = 40

/datum/species/human/ogryn/get_bodytype(mob/living/carbon/human/H)
	return SPECIES_OGRYN

/datum/species/human/ogryn/get_hair_styles()
	return list("Bald" = GLOB.hair_styles_list["Bald"])

/datum/species/human/ogryn/get_facial_hair_styles(gender)
	return list("Shaved" = GLOB.facial_hair_styles_list["Shaved"])

/proc/is_ogryn(mob/M)
	var/mob/living/carbon/human/H = M
	return istype(H) && istype(H.species, /datum/species/human/ogryn)

// Leave markup, encoded characters and punctuation intact on both local speech and vox.
/proc/ogryn_words(message, listening = FALSE)
	var/regex/token = regex(@"<[^>]*>|&[a-zA-Z0-9#]+;|[a-zA-Z]+", "g")
	var/list/parts = list()
	var/start = 1
	while(token.Find(message))
		parts += copytext(message, start, token.index)
		var/word = token.match
		start = token.index + length(word)
		if(copytext(word, 1, 2) == "<" || copytext(word, 1, 2) == "&")
			parts += word
			continue
		var/sacred = (lowertext(word) in list("emperor", "omnissiah"))
		if(listening)
			if(!sacred && length(word) > 6)
				word = "<i>[jointext(shuffle(splittext(word, "")), "")]</i>"
		else
			word = uppertext(word)
			if(!sacred && length(word) > 5)
				if(length(word) > 8)
					word = "[copytext(word, 1, 7)]'[copytext(word, 7)]"
				word = "[copytext(word, 1, 4)]'[copytext(word, 4)]"
		parts += word
	parts += copytext(message, start)
	return jointext(parts, "")

/mob/proc/hear_ogryn_words(message, mob/speaker, datum/language/language)
	if(!speaker || (language?.flags & (NONVERBAL | SIGNLANG | INNATE | HIVEMIND)))
		return message
	if(is_ogryn(speaker))
		return "<b>[message]</b>"
	if(is_ogryn(src) && speaker != src && language?.name != LANGUAGE_LOW_GOTHIC && say_understands(speaker, language))
		return ogryn_words(message, TRUE)
	return message
