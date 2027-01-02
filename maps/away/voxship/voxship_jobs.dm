/datum/job/submap/voxship_vox
	attribute_floor = SKILL_TRAINED
	title = "Vox Scavenger"
	required_language = LANGUAGE_VOX
	total_positions = 2
	outfit_type = /singleton/hierarchy/outfit/job/voxship/crew
	supervisors = "your shoal"
	info = "An accident tore the south end of your station apart. Flesh has grown over the decks beyond the welded airlocks. Get out aboard the Amun-Ra, docked to the north."
	whitelisted_species = list(SPECIES_VOX)
	attribute_points = 20
	combat_points = 12
	skill_points = 18
	min_skill = list(
		SKILL_VIGOR = SKILL_TRAINED,
		SKILL_DEXTERITY = SKILL_EXPERIENCED,
		SKILL_EVA = SKILL_EXPERIENCED,
		SKILL_PILOT = SKILL_TRAINED,
		SKILL_GUNS = SKILL_TRAINED,
		SKILL_CONSTRUCTION = SKILL_TRAINED
	)

/datum/job/submap/voxship_vox/doc
	title = "Shoal Biotechnician"
	total_positions = 1
	info = "You are the sawbones of your scavenger crew. You are in charge of removing stacks, replacing limbs, and generally keeping \
	your kin alive at all costs."
	whitelisted_species = list(SPECIES_VOX)
	min_skill = list( // 45 points
		SKILL_VIGOR = SKILL_BASIC, // 1 point
		SKILL_EVA = SKILL_EXPERIENCED, // 4 points
		SKILL_MEDICAL = SKILL_EXPERIENCED, // 16 points
		SKILL_ANATOMY = SKILL_EXPERIENCED, // 16 points
		SKILL_CHEMISTRY = SKILL_BASIC, // 4 points
		SKILL_DEVICES = SKILL_TRAINED // 4 points
	)

	max_skill = list(
		SKILL_BUREAUCRACY = SKILL_MAX,
		SKILL_FINANCE = SKILL_MAX,
		SKILL_EVA = SKILL_MAX,
		SKILL_PILOT = SKILL_MAX,
		SKILL_VIGOR = SKILL_MAX,
		SKILL_COMPUTER = SKILL_MAX,
		SKILL_BOTANY = SKILL_MAX,
		SKILL_COOKING = SKILL_MAX,
		SKILL_COMBAT = SKILL_MAX,
		SKILL_GUNS = SKILL_MAX,
		SKILL_FORENSICS = SKILL_MAX,
		SKILL_CONSTRUCTION = SKILL_TRAINED,
		SKILL_ELECTRICAL = SKILL_TRAINED,
		SKILL_ENGINES = SKILL_TRAINED,
		SKILL_DEVICES = SKILL_MAX,
		SKILL_MEDICAL = SKILL_MAX,
		SKILL_ANATOMY = SKILL_MAX,
		SKILL_CHEMISTRY = SKILL_MAX
	)
	attribute_points = 20
	combat_points = 12
	skill_points = 48

/datum/job/submap/voxship_vox/engineer
	title = "Shoal Technician"
	total_positions = 1
	info = "You are the mechanic of your scavenger crew. Keep all your salvaged technology running, fix robotics, and disassemble some of \
	the more complex devices your crew comes across."
	min_skill = list( // 16 points
		SKILL_VIGOR = SKILL_BASIC, // 1 point
		SKILL_COMPUTER = SKILL_BASIC, // 1 point
		SKILL_EVA = SKILL_EXPERIENCED, // 4 points
		SKILL_CONSTRUCTION = SKILL_TRAINED, // 2 points
		SKILL_ELECTRICAL = SKILL_BASIC, // 2 points
		SKILL_ENGINES = SKILL_BASIC // 4 points
	)

	max_skill = list(
		SKILL_BUREAUCRACY = SKILL_MAX,
		SKILL_FINANCE = SKILL_MAX,
		SKILL_EVA = SKILL_MAX,
		SKILL_PILOT = SKILL_MAX,
		SKILL_VIGOR = SKILL_MAX,
		SKILL_COMPUTER = SKILL_MAX,
		SKILL_BOTANY = SKILL_MAX,
		SKILL_COOKING = SKILL_MAX,
		SKILL_COMBAT = SKILL_MAX,
		SKILL_GUNS = SKILL_MAX,
		SKILL_FORENSICS = SKILL_MAX,
		SKILL_CONSTRUCTION = SKILL_MAX,
		SKILL_ELECTRICAL = SKILL_MAX,
		SKILL_ENGINES = SKILL_MAX,
		SKILL_DEVICES = SKILL_MAX,
		SKILL_MEDICAL = SKILL_TRAINED,
		SKILL_ANATOMY = SKILL_TRAINED,
		SKILL_CHEMISTRY = SKILL_TRAINED
	)
	attribute_points = 20
	combat_points = 12
	skill_points = 48

/datum/job/submap/voxship_vox/quill
	title = "Quill"
	total_positions = 1
	outfit_type = /singleton/hierarchy/outfit/job/voxship/crew
	supervisors = "apex and the arkship"
	info = "You're in charge. You fly the ship, and dictate what the crew does. Do not disappoint the Apex."
	min_skill = list( // 25 points
		SKILL_VIGOR = SKILL_BASIC, // 1 point
		SKILL_EVA = SKILL_EXPERIENCED, // 4 points
		SKILL_DEVICES = SKILL_TRAINED, // 4 points
		SKILL_PILOT = SKILL_TRAINED, // 4 points
		SKILL_COMBAT = SKILL_TRAINED, // 6 points
		SKILL_GUNS = SKILL_TRAINED // 6 points
	)

	max_skill = list(
		SKILL_BUREAUCRACY = SKILL_MAX,
		SKILL_FINANCE = SKILL_MAX,
		SKILL_EVA = SKILL_MAX,
		SKILL_PILOT = SKILL_MAX,
		SKILL_VIGOR = SKILL_MAX,
		SKILL_COMPUTER = SKILL_MAX,
		SKILL_BOTANY = SKILL_MAX,
		SKILL_COOKING = SKILL_MAX,
		SKILL_COMBAT = SKILL_MAX,
		SKILL_GUNS = SKILL_MAX,
		SKILL_FORENSICS = SKILL_MAX,
		SKILL_CONSTRUCTION = SKILL_MAX,
		SKILL_ELECTRICAL = SKILL_EXPERIENCED,
		SKILL_ENGINES = SKILL_EXPERIENCED,
		SKILL_DEVICES = SKILL_MAX,
		SKILL_MEDICAL = SKILL_EXPERIENCED,
		SKILL_ANATOMY = SKILL_EXPERIENCED,
		SKILL_CHEMISTRY = SKILL_EXPERIENCED
	)
	attribute_points = 32
	combat_points = 16
	skill_points = 32

var/global/const/access_voxship = "ACCESS_VOXSHIP"
/datum/access/vox
	id = access_voxship
	access_type = ACCESS_TYPE_NONE
	desc = "Xenos Ship"
	region = ACCESS_REGION_NONE

/obj/item/card/id/voxship
	access = list(access_voxship)

/obj/machinery/door/airlock/hatch/voxship

/singleton/hierarchy/outfit/job/voxship
	hierarchy_type = /singleton/hierarchy/outfit/job/voxship
	l_ear = null
	r_ear = null

/singleton/hierarchy/outfit/job/voxship/crew
	id_types = list(/obj/item/card/id/voxship)
	name = "Xenos - Job - Vox Scavenger"
	flags = OUTFIT_HAS_BACKPACK
	pda_type = null
	uniform = /obj/item/clothing/under/vox/vox_robes
	gloves = /obj/item/clothing/gloves/vox
	shoes = /obj/item/clothing/shoes/magboots/vox
	belt = /obj/item/storage/belt/utility/full
	r_pocket = /obj/item/tank/oxygen_emergency_extended
	l_pocket = /obj/item/device/flashlight
	l_ear = /obj/item/device/radio/headset/map_preset/voxship

/obj/submap_landmark/spawnpoint/voxship_crew
	name = "Vox Scavenger"
	movable_flags = MOVABLE_FLAG_EFFECTMOVE

/obj/submap_landmark/spawnpoint/voxship_crew/doc
	name = "Shoal Biotechnician"

/obj/submap_landmark/spawnpoint/voxship_crew/engineer
	name = "Shoal Technician"

/obj/submap_landmark/spawnpoint/voxship_crew/quill
	name = "Quill"
