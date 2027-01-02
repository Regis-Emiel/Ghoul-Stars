#include "playablecolony2_radio.dm"

/datum/map_template/ruin/exoplanet/playablecolony2
	name = "Wreck of the Halifax Proffer"
	id = "playablecolony2"
	playable_archetype = /singleton/submap_archetype/playablecolony2
	description = "the grounded forward hull of a colony ship"
	suffixes = list("playablecolony2/colony2.dmm")
	spawn_cost = 3
	template_flags = TEMPLATE_FLAG_CLEAR_CONTENTS | TEMPLATE_FLAG_NO_RUINS | TEMPLATE_FLAG_NO_RADS
	ruin_tags = RUIN_HUMAN|RUIN_HABITAT
	apc_test_exempt_areas = list(
		/area/map_template/colony2/external = NO_SCRUBBER|NO_VENT
	)
	spawn_weight = 2

/singleton/submap_archetype/playablecolony2
	descriptor = "Wreck of the Halifax Proffer"
	slot_budget = 2
	crew_jobs = list(
		/datum/job/submap/halifax/cadian,
		/datum/job/submap/halifax/pilot,
		/datum/job/submap/halifax/rigger
	)

/obj/submap_landmark/joinable_submap/colony2
	name = "Wreck of the Halifax Proffer"
	archetype = /singleton/submap_archetype/playablecolony2

/obj/submap_landmark/spawnpoint/halifax_cadian
	name = "Cadian Survivor"

/obj/submap_landmark/spawnpoint/halifax_pilot
	name = "Stranded Navy Pilot"

/obj/submap_landmark/spawnpoint/halifax_rigger
	name = "Void Rigger"

/datum/job/submap/halifax
	supervisors = "the other survivors"
	replace_on_disconnect = TRUE
	field_id_type = /obj/item/card/id/visitor
	imperial_issue = TRUE
	spawn_chance = 50
	attribute_points = 20
	combat_points = 12
	skill_points = 16

/datum/job/submap/halifax/cadian
	title = "Cadian Survivor"
	starting_money = 750
	info = "You were guarding the colonists aboard the Halifax Proffer when she came down. The stern tore away on impact."
	total_positions = 1
	outfit_type = /singleton/hierarchy/outfit/job/halifax/cadian
	attribute_points = 24
	combat_points = 12
	skill_points = 20
	min_skill = list(
		SKILL_DEXTERITY = SKILL_EXPERIENCED,
		SKILL_STRENGTH = SKILL_EXPERIENCED,
		SKILL_VIGOR = SKILL_EXPERIENCED,
		SKILL_GUNS = SKILL_MASTER,
		SKILL_COMBAT = SKILL_EXPERIENCED,
		SKILL_WILLPOWER = SKILL_TRAINED
	)

/datum/job/submap/halifax/cadian/equip(mob/living/carbon/human/H)
	..()
	H.GrantTrait(/singleton/trait/general/steady, TRAIT_LEVEL_MINOR, type)

/datum/job/submap/halifax/pilot
	title = "Stranded Navy Pilot"
	starting_money = 1250
	info = "You were travelling aboard the Halifax Proffer when she crashed. The bridge vox survived the loss of the engines."
	total_positions = 1
	outfit_type = /singleton/hierarchy/outfit/job/halifax/pilot
	min_skill = list(
		SKILL_DEXTERITY = SKILL_EXPERIENCED,
		SKILL_PILOT = SKILL_MASTER,
		SKILL_EVA = SKILL_EXPERIENCED,
		SKILL_GUNS = SKILL_TRAINED,
		SKILL_DEVICES = SKILL_TRAINED
	)

/datum/job/submap/halifax/rigger
	title = "Void Rigger"
	starting_money = 750
	info = "You worked on the outer hull of the Halifax Proffer. The forward compartments still hold air, though the whole stern is gone."
	total_positions = 1
	outfit_type = /singleton/hierarchy/outfit/job/halifax/rigger
	combat_points = 12
	min_skill = list(
		SKILL_DEXTERITY = SKILL_EXPERIENCED,
		SKILL_STRENGTH = SKILL_TRAINED,
		SKILL_EVA = SKILL_MASTER,
		SKILL_CONSTRUCTION = SKILL_EXPERIENCED,
		SKILL_ELECTRICAL = SKILL_EXPERIENCED,
		SKILL_ENGINES = SKILL_EXPERIENCED
	)

/datum/job/submap/halifax/rigger/equip(mob/living/carbon/human/H)
	..()
	H.GrantTrait(/singleton/trait/general/void_hardened, TRAIT_LEVEL_EXISTS, type)

/singleton/hierarchy/outfit/job/halifax
	flags = OUTFIT_FLAGS_JOB_DEFAULT & ~OUTFIT_HAS_BACKPACK
	id_types = null
	pda_type = null
	l_ear = /obj/item/device/radio/headset/map_preset/playablecolony2
	shoes = /obj/item/clothing/shoes/jackboots/pilgrim_boots
	gloves = /obj/item/clothing/gloves/thick/leather
	back = /obj/item/storage/backpack/satchel/leather
	backpack_contents = list(/obj/item/storage/box/survival = 1)

/singleton/hierarchy/outfit/job/halifax/cadian
	name = OUTFIT_JOB_NAME("Cadian Survivor")
	uniform = /obj/item/clothing/under/cadian_uniform
	head = /obj/item/clothing/head/helmet/flak
	suit = /obj/item/clothing/suit/armor/grim/cadian
	gloves = /obj/item/clothing/gloves/thick/swat/cadian
	shoes = /obj/item/clothing/shoes/jackboots/cadian
	r_hand = /obj/item/gun/energy/lasgun/kantrael
	belt = /obj/item/material/twohanded/ravenor/knife/trench

/singleton/hierarchy/outfit/job/halifax/pilot
	name = OUTFIT_JOB_NAME("Stranded Navy Pilot")
	uniform = /obj/item/clothing/under/rank/victorian/grey
	head = /obj/item/clothing/head/helmet/solgov/pilot/fleet
	suit = /obj/item/clothing/suit/armor/grim/navy
	belt = /obj/item/gun/energy/lasgun/laspistol
	r_hand = /obj/item/device/binoculars

/singleton/hierarchy/outfit/job/halifax/rigger
	name = OUTFIT_JOB_NAME("Void Rigger")
	uniform = /obj/item/clothing/under/rank/engineer
	suit = /obj/item/clothing/suit/apron/overalls
	head = /obj/item/clothing/head/hardhat/white
	belt = /obj/item/storage/belt/utility/full
	r_hand = /obj/item/device/scanner/gas

/obj/random/halifax_suit
	name = "Halifax emergency suit"

/obj/random/halifax_suit/spawn_choices()
	return list(
		/obj/item/clothing/suit/space/void/engineering/salvage/prepared = 4,
		/obj/item/clothing/suit/space/void/engineering/prepared = 1
	)

// Areas //
/area/map_template/colony2
	icon = 'maps/random_ruins/exoplanet_ruins/playablecolony2/colony2.dmi'
	area_flags = AREA_FLAG_RAD_SHIELDED | AREA_FLAG_ION_SHIELDED

/area/map_template/colony2/Hallway
	name = "\improper Halifax Hallway"
	icon_state = "halls"

/area/map_template/colony2/engineering
	name = "\improper Halifax Engineering"
	icon_state = "processing"

/area/map_template/colony2/atmospherics
	name = "\improper Halifax Atmospherics"
	icon_state = "shipping"

/area/map_template/colony2/commons
	name = "\improper Halifax Common Area"
	icon_state = "A"

/area/map_template/colony2/storage
	name = "\improper Halifax Storage"
	icon_state = "B"

/area/map_template/colony2/external
	name = "\improper Halifax External Infrastructure"
	icon_state = "A"

/area/map_template/colony2/ship
	name = "\improper ICV Halifax Proffer"
	icon_state = "B"

/area/map_template/colony2/tcomms
	name = "\improper Halifax Telecommunications"
	icon_state = "B2"
