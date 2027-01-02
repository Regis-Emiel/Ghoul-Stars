/datum/species/ork
	name = SPECIES_ORK
	name_plural = "Orks"
	description = "Massive, muscular greenskins with a powerful grip and a heavy, uneven gait. Their wounds rarely fester, and their lungs can sustain them in vacuum. Cold and decompression can still injure them. When well fed, their second heart helps close even deep flesh wounds."
	mob_size = MOB_LARGE
	strength = STR_HIGH
	grapple_rank = 1
	grapple_modifiers = list("strength" = 1.15, "resistance" = 1.12)
	total_health = 284
	trauma_survival = 120 SECONDS
	arrest_survival = 75 SECONDS
	exsanguination_survival = 45 SECONDS
	las_brain_multiplier = 1.65
	toxins_mod = 0.35
	organ_stability = 85
	max_pressure_diff = 160
	override_limb_types = list(
		BP_HEAD = /obj/item/organ/external/head/ork,
		BP_CHEST = /obj/item/organ/external/chest/ork,
		BP_GROIN = /obj/item/organ/external/groin/ork
	)
	has_organ = list(
		BP_HEART = /obj/item/organ/internal/heart/ork,
		BP_SECONDARY_HEART = /obj/item/organ/internal/heart/ork/digestive,
		BP_LUNGS = /obj/item/organ/internal/lungs/ork,
		BP_LIVER = /obj/item/organ/internal/liver/ork,
		BP_KIDNEYS = /obj/item/organ/internal/kidneys/ork,
		BP_STOMACH = /obj/item/organ/internal/stomach/ork,
		BP_BRAIN = /obj/item/organ/internal/brain,
		BP_EYES = /obj/item/organ/internal/eyes
	)
	blood_volume = 720
	stun_mod = 0.8
	weaken_mod = 0.75
	hunger_factor = DEFAULT_HUNGER_FACTOR * 2
	fixed_skillset = /datum/skillset/ork
	icobase = 'icons/mob/human_races/species/ork/r_ork.dmi'
	deform = 'icons/mob/human_races/species/ork/r_ork.dmi'
	preview_icon = null
	unarmed_types = list(/datum/unarmed_attack/stomp/strong, /datum/unarmed_attack/kick/strong, /datum/unarmed_attack/punch/strong, /datum/unarmed_attack/bite/sharp)
	species_flags = SPECIES_FLAG_NO_SCAN
	appearance_flags = 0
	spawn_flags = SPECIES_IS_RESTRICTED | SPECIES_NO_FBP_CHARGEN | SPECIES_NO_FBP_CONSTRUCTION
	min_age = 1
	max_age = 500
	blood_color = "#ff3b22"
	flesh_color = "#3e9700"

	genders = list(NEUTER) //Orks are fungi, and reproduce asexually.
	pronouns = list(PRONOUNS_IT_ITS)

	force_cultural_info = list(
		TAG_CULTURE =   CULTURE_ORK,
		TAG_HOMEWORLD = HOME_SYSTEM_STATELESS,
		TAG_FACTION =   FACTION_OTHER
	)

	traits = list(
		/singleton/trait/general/fast_healing = TRAIT_LEVEL_EXISTS,
		/singleton/trait/general/heavy_build = TRAIT_LEVEL_MODERATE,
		/singleton/trait/general/toughness = TRAIT_LEVEL_MODERATE,
		/singleton/trait/general/pain_tolerance = TRAIT_LEVEL_MAJOR,
		/singleton/trait/boon/clear_mind = TRAIT_LEVEL_MAJOR
	)

/obj/item/organ/external/head/ork
	max_damage = 120 // Also caps local pain before Pain Tolerance.

/obj/item/organ/external/chest/ork
	max_damage = 125

/obj/item/organ/external/groin/ork
	max_damage = 120

/datum/species/ork/handle_post_spawn(mob/living/carbon/human/H)
	if(H.mind)
		H.mind.reset()
		H.mind.assigned_role = "Ork"
		H.mind.special_role = "Ork"
	H.fully_replace_character_name(random_ork_name())
	H.status_flags |= NO_ANTAG
	..()

/singleton/cultural_info/culture/hidden/ork
	name = CULTURE_ORK
	language = LANGUAGE_ORKISH
	additional_langs = list(LANGUAGE_LOW_GOTHIC)
	secondary_langs = null

/datum/language/orkish
	name = LANGUAGE_ORKISH
	desc = "The guttural language of the Ork clans."
	speech_verb = "grunts"
	ask_verb = "growls"
	exclaim_verb = "bellows"
	colour = "yeosa"
	key = "o"
	shorthand = "ORK"
	flags = RESTRICTED
	space_chance = 45
	syllables = list("gob", "zog", "dakka", "krump", "git", "skrag", "gork", "mork", "gruk", "snag", "uz", "ga", "boz", "waaagh")

/datum/skillset/ork
	skills_transferable = FALSE
	default_value = SKILL_BASIC
	skill_list = list(
		SKILL_STRENGTH = SKILL_LEGEND,
		SKILL_COMBAT = SKILL_MASTER,
		SKILL_VIGOR = SKILL_MASTER,
		SKILL_GUNS = SKILL_TRAINED,
		SKILL_WILLPOWER = SKILL_TRAINED
	)

/mob/living/carbon/human/ork/shoota/Initialize(mapload)
	. = ..()
	var/singleton/hierarchy/outfit/kit = outfit_by_type(/singleton/hierarchy/outfit/ork)
	kit.equip(src)

/mob/living/carbon/human/ork/slugga/Initialize(mapload)
	. = ..()
	var/singleton/hierarchy/outfit/kit = outfit_by_type(/singleton/hierarchy/outfit/ork/slugga)
	kit.equip(src)

/singleton/hierarchy/outfit/ork
	name = "Ork Shoota Boy"
	uniform = /obj/item/clothing/under/rank/ork
	suit = /obj/item/clothing/suit/armor/orkarmor/snazzy
	head = /obj/item/clothing/head/helmet/orkhelmet/leather
	shoes = /obj/item/clothing/shoes/orkboots
	belt = /obj/item/material/twohanded/ravenor/orkmace/choppa
	r_hand = /obj/item/gun/projectile/shoota
	l_pocket = /obj/item/ammo_magazine/ork/shoota

/singleton/hierarchy/outfit/ork/slugga
	name = "Ork Slugga Boy"
	suit = /obj/item/clothing/suit/armor/orkarmor/skullza
	head = /obj/item/clothing/head/helmet/orkhelmet/leatherheavy
	belt = /obj/item/gun/projectile/slugga
	r_hand = /obj/item/material/twohanded/ravenor/orkmace/choppa
	l_pocket = /obj/item/ammo_magazine/ork/slugga
