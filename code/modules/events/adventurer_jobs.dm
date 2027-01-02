// Party slots own recruitment. These jobs only supply eligibility, training and equipment.
/datum/job/submap/adventurer_role
	drafted_only = TRUE
	field_id_type = /obj/item/card/id/visitor
	imperial_issue = TRUE
	whitelisted_species = list(SPECIES_HUMAN)
	var/name_prefix

/datum/job/submap/adventurer_role/get_outfit(mob/living/carbon/human/H, alt_title)
	var/path = alt_titles?[alt_title] || outfit_type
	return GET_SINGLETON(path)

/datum/job/submap/adventurer_role/equip(mob/living/carbon/human/H, alt_title)
	if(!issue_equipment(H, alt_title))
		return FALSE
	finish_training(H, alt_title)
	return TRUE

/datum/job/submap/adventurer_role/proc/issue_equipment(mob/living/carbon/human/H, alt_title)
	if(!is_species_allowed(H.species) || (required_gender && H.gender != required_gender))
		return FALSE
	if(alt_title && alt_title != title && !(alt_title in alt_titles))
		return FALSE
	var/singleton/hierarchy/outfit/gear = get_outfit(H, alt_title)
	if(!gear)
		return FALSE
	if(name_prefix)
		H.fully_replace_character_name("[name_prefix] [H.real_name]")
	var/datum/event_loadout/kit = new(gear, src, alt_title || title)
	if(!kit.equip(H))
		return FALSE
	if((gear.head && !istype(H.head, gear.head)) || (gear.shoes && !istype(H.shoes, gear.shoes)))
		return FALSE
	if(!istype(H.w_uniform, gear.uniform) || !istype(H.wear_suit, gear.suit) || !istype(H.back, gear.back))
		return FALSE
	if((gear.l_hand && !istype(H.l_hand, gear.l_hand)) || (gear.r_hand && !istype(H.r_hand, gear.r_hand)))
		return FALSE
	if((gear.belt && !istype(H.belt, gear.belt)) || (gear.suit_store && !istype(H.s_store, gear.suit_store)))
		return FALSE
	return TRUE

/datum/job/submap/adventurer_role/proc/finish_training(mob/living/carbon/human/H, alt_title)
	H.skillset.obtain_from_job(src, alt_title)
	apply_training(H, alt_title)

/datum/job/submap/adventurer_role/proc/apply_training(mob/living/carbon/human/H, alt_title)
	return

/datum/job/submap/adventurer_role/crusader
	title = "Imperial Crusader"
	outfit_type = /singleton/hierarchy/outfit/event/crusader
	min_skill = list(
		SKILL_STRENGTH = SKILL_MASTER,
		SKILL_DEXTERITY = SKILL_TRAINED,
		SKILL_WILLPOWER = SKILL_MASTER,
		SKILL_COMBAT = SKILL_MASTER,
		SKILL_GUNS = SKILL_TRAINED,
		SKILL_VIGOR = SKILL_MASTER
	)

/datum/job/submap/adventurer_role/crusader/apply_training(mob/living/carbon/human/H)
	H.GrantTrait(/singleton/trait/general/close_combat, TRAIT_LEVEL_EXISTS, type)
	H.GrantTrait(/singleton/trait/general/pain_tolerance, TRAIT_LEVEL_MODERATE, type)
	H.GrantTrait(/singleton/trait/general/toughness, TRAIT_LEVEL_MODERATE, type)
	H.GrantTrait(/singleton/trait/general/steady, TRAIT_LEVEL_MODERATE, type)

/datum/job/submap/adventurer_role/arbites
	title = "Arbites"
	outfit_type = /singleton/hierarchy/outfit/event/arbites
	min_skill = list(
		SKILL_STRENGTH = SKILL_EXPERIENCED,
		SKILL_DEXTERITY = SKILL_TRAINED,
		SKILL_FORENSICS = SKILL_EXPERIENCED,
		SKILL_BUREAUCRACY = SKILL_TRAINED,
		SKILL_WILLPOWER = SKILL_EXPERIENCED,
		SKILL_COMBAT = SKILL_MASTER,
		SKILL_GUNS = SKILL_EXPERIENCED,
		SKILL_VIGOR = SKILL_MASTER,
		SKILL_DEVICES = SKILL_TRAINED
	)

/datum/job/submap/adventurer_role/arbites/apply_training(mob/living/carbon/human/H)
	H.GrantTrait(/singleton/trait/general/arbites_suppression, TRAIT_LEVEL_EXISTS, type)
	H.GrantTrait(/singleton/trait/general/restraint_training, TRAIT_LEVEL_EXISTS, type)
	H.GrantTrait(/singleton/trait/general/steady, TRAIT_LEVEL_MODERATE, type)
	H.GrantTrait(/singleton/trait/general/toughness, TRAIT_LEVEL_MINOR, type)

/datum/job/submap/adventurer_role/interrogator
	title = "Interrogator"
	outfit_type = /singleton/hierarchy/outfit/event/acolyte/interrogator
	min_skill = list(
		SKILL_STRENGTH = SKILL_EXPERIENCED,
		SKILL_DEXTERITY = SKILL_EXPERIENCED,
		SKILL_WILLPOWER = SKILL_LEGEND,
		SKILL_FORENSICS = SKILL_MASTER,
		SKILL_BUREAUCRACY = SKILL_EXPERIENCED,
		SKILL_COMBAT = SKILL_EXPERIENCED,
		SKILL_GUNS = SKILL_EXPERIENCED,
		SKILL_VIGOR = SKILL_EXPERIENCED,
		SKILL_COMPUTER = SKILL_EXPERIENCED,
		SKILL_DEVICES = SKILL_EXPERIENCED,
		SKILL_ANATOMY = SKILL_EXPERIENCED
	)

/datum/job/submap/adventurer_role/interrogator/apply_training(mob/living/carbon/human/H)
	H.GrantTrait(/singleton/trait/general/ordo_training, TRAIT_LEVEL_EXISTS, type)
	H.GrantTrait(/singleton/trait/general/chaos_discernment, TRAIT_LEVEL_EXISTS, type)
	H.GrantTrait(/singleton/trait/general/restraint_training, TRAIT_LEVEL_EXISTS, type)
	H.GrantTrait(/singleton/trait/general/fast, TRAIT_LEVEL_MINOR, type)

/datum/job/submap/adventurer_role/commissar
	title = "Commissar"
	outfit_type = /singleton/hierarchy/outfit/job/survivor/commi/adventurer
	alt_titles = list(
		"Imperial Commissar" = /singleton/hierarchy/outfit/job/survivor/commi/adventurer,
		"Krieg Commissar" = /singleton/hierarchy/outfit/job/survivor/commi/adventurer/krieg,
		"Catachan Commissar" = /singleton/hierarchy/outfit/job/survivor/commi/adventurer/catachan,
		"Mordian Commissar" = /singleton/hierarchy/outfit/job/survivor/commi/adventurer/mordian
	)
	min_skill = list(
		SKILL_STRENGTH = SKILL_EXPERIENCED,
		SKILL_DEXTERITY = SKILL_TRAINED,
		SKILL_WILLPOWER = SKILL_LEGEND,
		SKILL_COMBAT = SKILL_MASTER,
		SKILL_GUNS = SKILL_MASTER,
		SKILL_VIGOR = SKILL_EXPERIENCED,
		SKILL_BUREAUCRACY = SKILL_EXPERIENCED
	)

/datum/job/submap/adventurer_role/commissar/apply_training(mob/living/carbon/human/H, alt_title)
	// Siege Veteran already shortens stuns and knockdowns.
	var/krieg = alt_title == "Krieg Commissar"
	H.GrantTrait(/singleton/trait/general/steady, krieg ? TRAIT_LEVEL_MINOR : TRAIT_LEVEL_MAJOR, type)
	H.GrantTrait(/singleton/trait/general/pain_tolerance, TRAIT_LEVEL_MODERATE, type)
	if(krieg)
		H.GrantTrait(/singleton/trait/general/siege_veteran, TRAIT_LEVEL_EXISTS, type)
	else if(alt_title == "Catachan Commissar")
		H.GrantTrait(/singleton/trait/general/fieldcraft, TRAIT_LEVEL_EXISTS, type)
		H.GrantTrait(/singleton/trait/general/bush_fighting, TRAIT_LEVEL_EXISTS, type)
	else if(alt_title == "Mordian Commissar")
		H.GrantTrait(/singleton/trait/general/mordian_drill, TRAIT_LEVEL_EXISTS, type)
	else
		H.GrantTrait(/singleton/trait/general/commissariat_drill, TRAIT_LEVEL_EXISTS, type)

/datum/job/submap/adventurer_role/kasrkin
	title = "Kasrkin"
	spawn_origin = "Cadia"
	min_skill = list(
		SKILL_STRENGTH = SKILL_EXPERIENCED,
		SKILL_DEXTERITY = SKILL_EXPERIENCED,
		SKILL_WILLPOWER = SKILL_EXPERIENCED,
		SKILL_COMBAT = SKILL_MASTER,
		SKILL_GUNS = SKILL_MASTER,
		SKILL_VIGOR = SKILL_MASTER,
		SKILL_EVA = SKILL_TRAINED
	)
	outfit_type = /singleton/hierarchy/outfit/job/survivor/kasrkin/adventurer

/datum/job/submap/adventurer_role/kasrkin/apply_training(mob/living/carbon/human/H)
	apply_kasrkin_training(H)
	H.GrantTrait(/singleton/trait/general/kasrkin_endurance, TRAIT_LEVEL_EXISTS, type)

/datum/job/submap/adventurer_role/sister
	title = "Sister of Battle"
	required_gender = FEMALE
	name_prefix = "Sister"
	min_skill = list(
		SKILL_STRENGTH = SKILL_MASTER,
		SKILL_DEXTERITY = SKILL_TRAINED,
		SKILL_WILLPOWER = SKILL_LEGEND,
		SKILL_VIGOR = SKILL_MASTER,
		SKILL_COMBAT = SKILL_MASTER,
		SKILL_GUNS = SKILL_MASTER,
		SKILL_EVA = SKILL_TRAINED
	)
	title_training = list(
		"Sister Repentia" = list(SKILL_DEXTERITY = 18, SKILL_GUNS = 10)
	)

/datum/job/submap/adventurer_role/sister/New()
	..()
	var/datum/job/battle_sister/J = new
	outfit_type = J.outfit_type
	alt_titles = J.alt_titles.Copy()
	minimum_character_age = J.minimum_character_age
	ideal_character_age = J.ideal_character_age

/datum/job/submap/adventurer_role/sister/apply_training(mob/living/carbon/human/H, alt_title)
	H.GrantTrait(/singleton/trait/general/chaos_discernment, TRAIT_LEVEL_EXISTS, type)
	H.GrantTrait(/singleton/trait/general/steady, TRAIT_LEVEL_MODERATE, type)
	switch(alt_title)
		if("Sister Repentia")
			H.GrantTrait(/singleton/trait/general/pain_tolerance, TRAIT_LEVEL_MAJOR, type)
			H.GrantTrait(/singleton/trait/general/fast, TRAIT_LEVEL_MAJOR, type)
			H.GrantTrait(/singleton/trait/general/close_combat, TRAIT_LEVEL_EXISTS, type)
			H.GrantTrait(/singleton/trait/general/penitent_fury, TRAIT_LEVEL_EXISTS, type)
		if("Order of Our Martyred Lady")
			H.GrantTrait(/singleton/trait/general/pain_tolerance, TRAIT_LEVEL_MODERATE, type)
		if("Order of the Bloody Rose")
			H.GrantTrait(/singleton/trait/general/close_combat, TRAIT_LEVEL_EXISTS, type)
		else
			H.GrantTrait(/singleton/trait/general/sacred_rose_drill, TRAIT_LEVEL_EXISTS, type)

/datum/job/submap/adventurer_role/devil
	title = "Catachan Devil"
	spawn_origin = "Catachan"
	min_skill = list(
		SKILL_STRENGTH = SKILL_MASTER,
		SKILL_DEXTERITY = SKILL_EXPERIENCED,
		SKILL_WILLPOWER = SKILL_EXPERIENCED,
		SKILL_COMBAT = SKILL_MASTER,
		SKILL_GUNS = SKILL_MASTER,
		SKILL_VIGOR = SKILL_MASTER
	)
	outfit_type = /singleton/hierarchy/outfit/job/survivor/devil/adventurer

/datum/job/submap/adventurer_role/devil/apply_training(mob/living/carbon/human/H)
	apply_catachan_training(H)
	H.GrantTrait(/singleton/trait/general/devil, TRAIT_LEVEL_EXISTS, type)

/datum/job/submap/adventurer_role/scion
	title = "Tempestus Scion"
	outfit_type = /singleton/hierarchy/outfit/event/scion
	min_skill = list(
		SKILL_STRENGTH = SKILL_EXPERIENCED,
		SKILL_DEXTERITY = SKILL_MASTER,
		SKILL_WILLPOWER = SKILL_MASTER,
		SKILL_COMBAT = SKILL_EXPERIENCED,
		SKILL_GUNS = SKILL_LEGEND,
		SKILL_VIGOR = SKILL_MASTER,
		SKILL_EVA = SKILL_EXPERIENCED,
		SKILL_DEVICES = SKILL_TRAINED
	)

/datum/job/submap/adventurer_role/scion/apply_training(mob/living/carbon/human/H)
	H.GrantTrait(/singleton/trait/general/tempestus_drill, TRAIT_LEVEL_EXISTS, type)
	H.GrantTrait(/singleton/trait/general/shock_trooper, TRAIT_LEVEL_EXISTS, type)
	H.GrantTrait(/singleton/trait/general/assault_trooper, TRAIT_LEVEL_EXISTS, type)
	H.GrantTrait(/singleton/trait/general/steady, TRAIT_LEVEL_MODERATE, type)
	H.GrantTrait(/singleton/trait/general/fast, TRAIT_LEVEL_MODERATE, type)

/singleton/hierarchy/outfit/event/crusader
	name = "Imperial Crusader"
	uniform = /obj/item/clothing/under/rank/victorian/black
	suit = /obj/item/clothing/suit/armor/feudal/holyplate/crusader
	head = /obj/item/clothing/head/helmet/pilgrimhelm/hevhelm/zealot
	shoes = /obj/item/clothing/shoes/jackboots
	l_hand = /obj/item/shield/riot/metal
	r_hand = /obj/item/melee/energy/powersword

/singleton/hierarchy/outfit/event/arbites
	name = "Arbites"
	uniform = /obj/item/clothing/under/rank/victorian/black
	suit = /obj/item/clothing/suit/armor/arbitrator
	head = /obj/item/clothing/head/helmet/enforcer/arbitrator
	shoes = /obj/item/clothing/shoes/jackboots
	belt = /obj/item/melee/baton/shockmaul/loaded
	l_hand = /obj/item/gun/projectile/automatic/boltrifle/lockebolter
	backpack_contents = list(/obj/item/ammo_magazine/bolt_rifle_magazine = 2, /obj/item/handcuffs = 2)

/singleton/hierarchy/outfit/event/acolyte/interrogator
	name = "Interrogator"
	l_hand = /obj/item/gun/energy/lasgun/laspistol/hellpistol
	r_hand = /obj/item/material/twohanded/ravenor/sword/cutro/adamantine
	backpack_contents = list(/obj/item/cell/device/high/laspack/hotshot = 2, /obj/item/handcuffs = 1, /obj/item/pen/fancy/quill = 1)

/singleton/hierarchy/outfit/job/survivor/devil/adventurer/is_hidden_category()
	return TRUE

/singleton/hierarchy/outfit/job/survivor/devil/adventurer
	name = "Adventurer - Catachan Devil"
	l_ear = /obj/item/device/radio/headset
	r_pocket = null
	l_pocket = /obj/item/device/flashlight/lantern
	flags = OUTFIT_NONE

/singleton/hierarchy/outfit/job/survivor/kasrkin/adventurer/is_hidden_category()
	return TRUE

/singleton/hierarchy/outfit/job/survivor/kasrkin/adventurer
	name = "Adventurer - Kasrkin"
	l_ear = /obj/item/device/radio/headset
	r_pocket = null
	id_types = list(/obj/item/card/id/visitor)
	backpack_contents = list(/obj/item/material/twohanded/ravenor/knife/trench = 1, /obj/item/cell/device/high/laspack = 1, /obj/item/cell/device/high/laspack/hotshot = 2)

/singleton/hierarchy/outfit/job/survivor/commi/adventurer/is_hidden_category()
	return TRUE

/singleton/hierarchy/outfit/job/survivor/commi/adventurer
	name = "Adventurer - Imperial Commissar"
	l_ear = /obj/item/device/radio/headset
	r_pocket = null
	id_types = list(/obj/item/card/id/visitor)
	backpack_contents = list(/obj/item/pen/fancy/quill = 1, /obj/item/material/twohanded/ravenor/knife/trench = 1, /obj/item/cell/device/high/mechanicus = 1)

/singleton/hierarchy/outfit/job/survivor/commi/adventurer/krieg
	name = "Adventurer - Krieg Commissar"
	uniform = /obj/item/clothing/under/rank/krieg_uniform
	suit = /obj/item/clothing/suit/armor/grim/commissar/krieg
	head = /obj/item/clothing/head/helmet/guardcap/commissar/krieg
	mask = /obj/item/clothing/mask/gas/krieg
	shoes = /obj/item/clothing/shoes/jackboots/krieg
	gloves = /obj/item/clothing/gloves/thick/swat/krieg
	back = /obj/item/storage/backpack/satchel/krieger
	suit_store = /obj/item/material/twohanded/ravenor/chainsword/guard
	belt = /obj/item/gun/energy/lasgun/laspistol/hellpistol
	backpack_contents = list(/obj/item/cell/device/high/laspack/hotshot = 2, /obj/item/pen/fancy/quill = 1)

/singleton/hierarchy/outfit/job/survivor/commi/adventurer/catachan
	name = "Adventurer - Catachan Commissar"
	uniform = /obj/item/clothing/under/rank/catachan
	suit = /obj/item/clothing/suit/armor/grim/commissar/catachan
	head = /obj/item/clothing/head/helmet/guardcap/catachan/commi
	shoes = /obj/item/clothing/shoes/jackboots/cadian

/singleton/hierarchy/outfit/job/survivor/commi/adventurer/mordian
	name = "Adventurer - Mordian Commissar"
	suit = /obj/item/clothing/suit/armor/grim/commissar/mordian
	head = /obj/item/clothing/head/helmet/guardcap/mordian
	shoes = /obj/item/clothing/shoes/jackboots/mordian
