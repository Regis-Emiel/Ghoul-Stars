/datum/map_template/ruin/exoplanet/colony_imperial
	name = "Colony Imperial"
	id = "colony_imperial"
	playable_archetype = /singleton/submap_archetype/colony_imperial
	description = "an established Imperial settlement on the fringe of the Ghoul Stars"
	suffixes = list("playablecolony/colony_established.dmm")
	spawn_cost = 5
	spawn_weight = 3
	template_flags = TEMPLATE_FLAG_CLEAR_CONTENTS | TEMPLATE_FLAG_NO_RUINS | TEMPLATE_FLAG_NO_RADS
	ruin_tags = RUIN_HUMAN|RUIN_HABITAT
	ban_ruins = list(/datum/map_template/ruin/exoplanet/playablecolony)
	apc_test_exempt_areas = list(
		/area/map_template/colony/mineralprocessing = NO_SCRUBBER|NO_VENT
	)

/singleton/submap_archetype/colony_imperial
	descriptor = "Colony Imperial"
	colony_population_bonus = TRUE
	slot_budget = 4
	crew_jobs = list(
		/datum/job/submap/imperial/colonist,
		/datum/job/submap/imperial/militia,
		/datum/job/submap/imperial/governor,
		/datum/job/submap/imperial/medicae,
		/datum/job/submap/imperial/enginseer,
		/datum/job/submap/imperial/preacher,
		/datum/job/submap/imperial/merchant,
		/datum/job/submap/imperial/deserter
	)

/obj/submap_landmark/joinable_submap/colony_imperial
	name = "Colony Imperial"
	archetype = /singleton/submap_archetype/colony_imperial

/obj/submap_landmark/spawnpoint/imperial_colonist
	name = "Imperial Colonist"

/obj/submap_landmark/spawnpoint/imperial_militia
	name = "Colonial Militiaman"

/obj/submap_landmark/spawnpoint/imperial_governor
	name = "Colonial Governor"

/obj/submap_landmark/spawnpoint/imperial_medicae
	name = "Colonial Medicae"

/obj/submap_landmark/spawnpoint/imperial_enginseer
	name = "Colonial Enginseer"

/obj/submap_landmark/spawnpoint/imperial_preacher
	name = "Imperial Preacher"

/obj/submap_landmark/spawnpoint/imperial_merchant
	name = "Frontier Merchant"

/obj/submap_landmark/spawnpoint/imperial_deserter
	name = "PDF Deserter"

/datum/job/submap/imperial
	supervisors = "the colony"
	field_id_type = /obj/item/card/id/visitor
	imperial_issue = TRUE
	attribute_points = 20
	combat_points = 12
	skill_points = 16

/datum/job/submap/imperial/colonist
	title = "Imperial Colonist"
	info = "You live in an Imperial settlement on the fringe of the Ghoul Stars. The settlement grows its own food and trades with passing ships."
	total_positions = 1
	replace_on_disconnect = TRUE
	starting_money = 750
	outfit_type = /singleton/hierarchy/outfit/job/colonist/imperial/colonist
	combat_points = 20
	skill_points = 28
	min_skill = list(
		SKILL_CONSTRUCTION = SKILL_TRAINED,
		SKILL_ELECTRICAL = SKILL_TRAINED,
		SKILL_VIGOR = SKILL_TRAINED,
		SKILL_BOTANY = SKILL_TRAINED
	)

/datum/job/submap/imperial/colonist/equip(mob/living/carbon/human/H)
	..()
	H.GrantTrait(/singleton/trait/general/rationing, TRAIT_LEVEL_EXISTS, type)
	H.GrantTrait(/singleton/trait/general/pain_tolerance, TRAIT_LEVEL_MINOR, type)
	if(prob(50))
		H.equip_to_slot_or_store_or_drop(new /obj/item/gun/projectile/pistol/stub/talon, slot_belt)
		H.equip_to_slot_or_store_or_drop(new /obj/item/ammo_magazine/pistol/small/ap, slot_in_backpack)
	else
		H.equip_to_slot_or_store_or_drop(new /obj/item/gun/energy/lasgun/laspistol, slot_belt)
		H.equip_to_slot_or_store_or_drop(new /obj/item/cell/device/standard, slot_in_backpack)

/datum/job/submap/imperial/militia
	title = "Colonial Militiaman"
	info = "You serve in the local militia and defend the settlement and its approaches."
	total_positions = 1
	spawn_chance = 70
	starting_money = 1000
	outfit_type = /singleton/hierarchy/outfit/job/colonist/imperial/militia
	combat_points = 16
	min_skill = list(
		SKILL_DEXTERITY = SKILL_EXPERIENCED,
		SKILL_STRENGTH = SKILL_TRAINED,
		SKILL_VIGOR = SKILL_TRAINED,
		SKILL_GUNS = SKILL_EXPERIENCED,
		SKILL_COMBAT = SKILL_TRAINED,
		SKILL_CONSTRUCTION = SKILL_TRAINED,
		SKILL_WILLPOWER = SKILL_TRAINED
	)

/datum/job/submap/imperial/militia/equip(mob/living/carbon/human/H)
	..()
	H.GrantTrait(/singleton/trait/general/steady, TRAIT_LEVEL_MINOR, type)
	H.equip_to_slot_or_store_or_drop(new /obj/item/cell/device/high/laspack, slot_in_backpack)

/datum/job/submap/imperial/governor
	title = "Colonial Governor"
	info = "You govern this settlement in the name of the Imperium. The militia answers to you and you represent the colony in dealings with visiting ships."
	total_positions = 1
	spawn_chance = 45
	starting_money = 3500
	outfit_type = /singleton/hierarchy/outfit/job/colonist/imperial/governor
	combat_points = 12
	min_skill = list(
		SKILL_BUREAUCRACY = SKILL_MASTER,
		SKILL_FINANCE = SKILL_EXPERIENCED,
		SKILL_WILLPOWER = SKILL_EXPERIENCED,
		SKILL_COMPUTER = SKILL_TRAINED
	)

/datum/job/submap/imperial/medicae
	title = "Colonial Medicae"
	info = "You practise medicine in the colony infirmary and perform surgery in the adjoining theatre."
	total_positions = 1
	spawn_chance = 45
	starting_money = 1500
	outfit_type = /singleton/hierarchy/outfit/job/colonist/imperial/medicae
	combat_points = 12
	training_specialties = list(SKILL_ANATOMY, SKILL_CHEMISTRY)
	min_skill = list(
		SKILL_DEXTERITY = SKILL_EXPERIENCED,
		SKILL_WILLPOWER = SKILL_EXPERIENCED,
		SKILL_MEDICAL = SKILL_MASTER,
		SKILL_ANATOMY = SKILL_EXPERIENCED,
		SKILL_CHEMISTRY = SKILL_EXPERIENCED
	)

/datum/job/submap/imperial/medicae/equip(mob/living/carbon/human/H)
	..()
	H.GrantTrait(/singleton/trait/general/triage, TRAIT_LEVEL_EXISTS, type)

/datum/job/submap/imperial/enginseer
	title = "Colonial Enginseer"
	info = "You are a junior Tech-Priest of the Adeptus Mechanicus, responsible for the machinery that supplies the colony with air and power."
	total_positions = 1
	spawn_chance = 40
	starting_money = 1500
	outfit_type = /singleton/hierarchy/outfit/job/colonist/imperial/enginseer
	bonus_languages = list(LANGUAGE_MECHANICUS)
	combat_points = 8
	skill_points = 28
	training_specialties = list(SKILL_COMPUTER, SKILL_CONSTRUCTION, SKILL_ENGINES, SKILL_DEVICES)
	min_skill = list(
		SKILL_DEXTERITY = SKILL_EXPERIENCED,
		SKILL_WILLPOWER = SKILL_EXPERIENCED,
		SKILL_COOKING = SKILL_BASIC,
		SKILL_STRENGTH = SKILL_TRAINED,
		SKILL_EVA = SKILL_TRAINED,
		SKILL_GUNS = SKILL_EXPERIENCED,
		SKILL_DEVICES = SKILL_EXPERIENCED,
		SKILL_COMPUTER = SKILL_EXPERIENCED,
		SKILL_CONSTRUCTION = SKILL_MASTER,
		SKILL_ELECTRICAL = SKILL_MASTER,
		SKILL_MEDICAL = SKILL_TRAINED,
		SKILL_CHEMISTRY = SKILL_TRAINED,
		SKILL_ANATOMY = SKILL_TRAINED,
		SKILL_ENGINES = SKILL_MASTER
	)
	max_skill = list(SKILL_GUNS = SKILL_MASTER, SKILL_COMBAT = SKILL_MASTER)

/datum/job/submap/imperial/enginseer/equip(mob/living/carbon/human/H)
	..()
	var/obj/item/organ/internal/eyes/eyes = H.internal_organs_by_name[BP_EYES]
	if(istype(eyes) && !istype(eyes, /obj/item/organ/internal/eyes/robot/mechanicus))
		qdel(eyes)
		H.internal_organs_by_name[BP_EYES] = new /obj/item/organ/internal/eyes/robot/mechanicus(H)
	H.fit_mechanicus_extremities()

/datum/job/submap/imperial/preacher
	title = "Imperial Preacher"
	info = "You are a preacher of the Ecclesiarchy, tending to the faithful in this remote Imperial settlement."
	total_positions = 1
	spawn_chance = 30
	starting_money = 1000
	outfit_type = /singleton/hierarchy/outfit/job/colonist/imperial/preacher
	min_skill = list(
		SKILL_STRENGTH = SKILL_TRAINED,
		SKILL_WILLPOWER = SKILL_MASTER,
		SKILL_COMBAT = SKILL_EXPERIENCED,
		SKILL_VIGOR = SKILL_TRAINED,
		SKILL_MEDICAL = SKILL_TRAINED
	)

/datum/job/submap/imperial/merchant
	title = "Frontier Merchant"
	info = "You trade with the colonists and the crews of passing vessels. The trade array is in the operations centre."
	total_positions = 1
	spawn_chance = 25
	starting_money = 2500
	outfit_type = /singleton/hierarchy/outfit/job/colonist/imperial/merchant
	min_skill = list(
		SKILL_FINANCE = SKILL_MASTER,
		SKILL_BUREAUCRACY = SKILL_EXPERIENCED,
		SKILL_COMPUTER = SKILL_TRAINED,
		SKILL_GUNS = SKILL_TRAINED
	)

/datum/job/submap/imperial/deserter
	title = "PDF Deserter"
	info = "You deserted the Planetary Defence Force and settled here on the fringe of the Ghoul Stars."
	total_positions = 1
	spawn_chance = 20
	starting_money = 750
	outfit_type = /singleton/hierarchy/outfit/job/colonist/imperial/deserter
	attribute_points = 24
	combat_points = 16
	skill_points = 18
	min_skill = list(
		SKILL_DEXTERITY = SKILL_EXPERIENCED,
		SKILL_STRENGTH = SKILL_TRAINED + 0.5,
		SKILL_VIGOR = SKILL_TRAINED + 0.5,
		SKILL_GUNS = SKILL_EXPERIENCED,
		SKILL_COMBAT = SKILL_EXPERIENCED,
		SKILL_WILLPOWER = SKILL_TRAINED
	)

/datum/job/submap/imperial/deserter/equip(mob/living/carbon/human/H)
	..()
	issue_pdf_kit(H)

/singleton/hierarchy/outfit/job/colonist/imperial
	name = OUTFIT_JOB_NAME("Imperial settlement")
	uniform = /obj/item/clothing/under/rank/victorian/black
	r_pocket = null
	backpack_contents = list(
		/obj/item/pen/fancy/quill = 1,
		/obj/item/spacecash/bundle/c200 = 1,
		/obj/item/spacecash/bundle/c50 = 1
	)

/singleton/hierarchy/outfit/job/colonist/imperial/colonist
	name = OUTFIT_JOB_NAME("Imperial Colonist")
	suit = /obj/item/clothing/suit/armor/grim/hiver/trenchcoat
	r_hand = /obj/item/crowbar/prybar

/singleton/hierarchy/outfit/job/colonist/imperial/militia
	name = OUTFIT_JOB_NAME("Colonial Militiaman")
	uniform = /obj/item/clothing/under/guard/uniform
	head = /obj/item/clothing/head/helmet/flak/conscript/pdf
	suit = /obj/item/clothing/suit/armor/grim/cadian/conscript/pdf
	gloves = /obj/item/clothing/gloves/guards
	r_hand = /obj/item/gun/energy/lasgun/kantrael
	l_hand = /obj/item/device/binoculars
	belt = /obj/item/material/twohanded/ravenor/knife/trench

/singleton/hierarchy/outfit/job/colonist/imperial/governor
	name = OUTFIT_JOB_NAME("Colonial Governor")
	uniform = /obj/item/clothing/under/rank/victorian/blred
	head = /obj/item/clothing/head/helmet/pilgrimcap/roguetrader/formal
	suit = /obj/item/clothing/suit/armor/grim/noble/governor
	shoes = /obj/item/clothing/shoes/jackboots/noble
	belt = /obj/item/material/twohanded/ravenor/sword/cutro
	r_hand = /obj/item/gun/energy/lasgun/laspistol/lucius

/singleton/hierarchy/outfit/job/colonist/imperial/medicae
	name = OUTFIT_JOB_NAME("Colonial Medicae")
	uniform = /obj/item/clothing/under/rank/medical/scrubs/black
	head = /obj/item/clothing/head/helmet/pilgrimcap/medicae
	mask = /obj/item/clothing/mask/gas/prac_mask
	glasses = /obj/item/clothing/glasses/eyepatch/hud/medical
	suit = /obj/item/clothing/suit/armor/grim/medicae
	gloves = /obj/item/clothing/gloves/prac_gloves
	shoes = /obj/item/clothing/shoes/jackboots/prac_boots
	belt = /obj/item/storage/belt/medical
	l_hand = /obj/item/storage/firstaid/regular
	r_hand = /obj/item/device/scanner/health

/singleton/hierarchy/outfit/job/colonist/imperial/enginseer
	name = OUTFIT_JOB_NAME("Colonial Enginseer")
	uniform = /obj/item/clothing/under/rank/engineer
	mask = /obj/item/clothing/mask/gas/techpriest
	suit = /obj/item/clothing/suit/armor/grim/storage/hooded/techpriest
	shoes = /obj/item/clothing/shoes/techpriest
	gloves = null
	back = /obj/item/storage/backpack/satchel/warfare/techpriest
	belt = /obj/item/storage/belt/utility/full

/singleton/hierarchy/outfit/job/colonist/imperial/preacher
	name = OUTFIT_JOB_NAME("Imperial Preacher")
	uniform = /obj/item/clothing/under/rank/chaplain
	head = /obj/item/clothing/head/helmet/pilgrimhelm/preacher
	suit = /obj/item/clothing/suit/armor/grim/ministorumrobes
	belt = /obj/item/gun/energy/lasgun/laspistol
	r_hand = /obj/item/staff/ministorumstaff
	l_hand = /obj/item/melee/whip/censer

/singleton/hierarchy/outfit/job/colonist/imperial/merchant
	name = OUTFIT_JOB_NAME("Frontier Merchant")
	uniform = /obj/item/clothing/under/rank/victorian/grey
	suit = /obj/item/clothing/suit/armor/grim/pilgrim/merchant
	shoes = /obj/item/clothing/shoes/jackboots/noble
	r_hand = /obj/item/device/scanner/price
	r_pocket = /obj/item/gun/projectile/revolver/imperial/holdout

/singleton/hierarchy/outfit/job/colonist/imperial/deserter
	name = OUTFIT_JOB_NAME("PDF Deserter")
	uniform = /obj/item/clothing/under/guard/uniform
	back = /obj/item/storage/backpack/satchel/warfare/heavy
	l_hand = /obj/item/storage/backpack/satchel/deserter
	r_pocket = /obj/item/device/radio/map_preset/playablecolony
