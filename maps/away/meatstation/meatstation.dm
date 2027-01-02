#include "meatstation_areas.dm"
#include "tzeentch.dm"

/obj/overmap/visitable/sector/meatstation
	name = "Relic Station"
	desc = "An unpowered research station. A large quantity of nearby debris blocks more detail."
	icon_state = "object"

	initial_generic_waypoints = list(
		"nav_meatstation_1",
		"nav_meatstation_2",
		"nav_meatstation_3"
	)

/datum/map_template/ruin/away_site/meatstation
	name = "Relic Station"
	id = "awaysite_meatstation"
	description = "An abandoned research station with a sealed archive and specimen pens."
	suffixes = list("meatstation/meatstation.dmm")
	spawn_cost = 1
	apc_test_exempt_areas = list(/area/meatstation/study = NO_SCRUBBER|NO_VENT, /area/meatstation/augur = NO_SCRUBBER|NO_VENT)
	area_usage_test_exempted_root_areas = list(/area/meatstation)

/obj/shuttle_landmark/nav_meatstation/nav1
	name = "Navpoint #1"
	warpspace = TRUE
	landmark_tag = "nav_meatstation_1"

/obj/shuttle_landmark/nav_meatstation/nav2
	name = "Navpoint #2"
	warpspace = TRUE
	landmark_tag = "nav_meatstation_2"

/obj/shuttle_landmark/nav_meatstation/nav3
	name = "Navpoint #3"
	warpspace = TRUE
	landmark_tag = "nav_meatstation_3"

/obj/shuttle_landmark/nav_meatstation/nav4
	name = "Navpoint #4"
	warpspace = TRUE
	landmark_tag = "nav_meatstation_4"

/obj/shuttle_landmark/nav_meatstation/nav5
	name = "Navpoint #5"
	warpspace = TRUE
	landmark_tag = "nav_meatstation_antag"

/obj/landmark/meatstation_berth
	name = "Research station berth"

/datum/map_template/augur
	name = "Augur"
	mappaths = list("maps/away/meatstation/augur.dmm")
	shuttles_to_initialise = list(/datum/shuttle/autodock/overmap/augur)

// Site generation is shared across retries. Only the committed mode can occupy the berth.
/hook/roundstart/proc/occupy_meatstation()
	return fit_meatstation(SSticker.mode)

/proc/fit_meatstation(datum/game_mode/chosen)
	if(chosen?.config_tag != MODE_TZEENTCH || SSshuttle.shuttles["Augur"])
		return TRUE
	var/obj/landmark/meatstation_berth/berth = locate() in landmarks_list
	if(!berth)
		log_world("Relic Station is missing its Augur berth.")
		return FALSE
	var/datum/map_template/augur/craft = new
	if(!craft.load(get_turf(berth)))
		log_world("Failed to load the Augur at Relic Station.")
		return FALSE
	new /obj/overmap/visitable/ship/landable/augur(get_turf(SSshuttle.get_landmark("nav_meatstation_augur")))
	for(var/obj/landmark/meatstation_fitting/mark in landmarks_list)
		if(mark.z == berth.z)
			mark.install()
	qdel(berth)
	return TRUE

/obj/landmark/meatstation_fitting
	var/fitting

/obj/landmark/meatstation_fitting/proc/install()
	if(fitting)
		new fitting(get_turf(src))

/obj/landmark/meatstation_fitting/altar
	fitting = /obj/structure/bed/chair/warhammer/altar

/obj/landmark/meatstation_fitting/candle/install()
	var/obj/item/flame/candle/taper = new(get_turf(src))
	taper.light()
	taper.update_icon()

/obj/landmark/meatstation_fitting/slip
	fitting = /obj/item/paper/meatstation/slip

/obj/landmark/meatstation_fitting/power/install()
	var/area/study = get_area(src)
	if(study.apc && !study.apc.operating)
		study.apc.toggle_breaker()

/area/meatstation/study
	name = "Reading Room"
	icon_state = "mslab"

/obj/overmap/visitable/sector/meatstation/get_waypoints(shuttle_name)
	. = ..()
	// A restricted sector would close the public approaches to visiting ships.
	if(shuttle_name == "Augur")
		var/obj/shuttle_landmark/dock = SSshuttle.get_landmark("nav_meatstation_augur")
		if(dock && dock.z == away_level)
			.[dock] = name

/obj/shuttle_landmark/augur
	name = "Laboratory berth"
	landmark_tag = "nav_meatstation_augur"
	base_area = /area/space
	base_turf = /turf/space

/obj/shuttle_landmark/augur/is_valid(datum/shuttle/shuttle, turf/anchor)
	return istype(shuttle, /datum/shuttle/autodock/overmap/augur) && ..()

/obj/shuttle_landmark/augur/cannot_depart(datum/shuttle/shuttle)
	var/obj/machinery/door/unpowered/shuttle/hatch/augur/hatch = locate() in range(5, src)
	if(hatch && (hatch.operating || !hatch.density))
		return "The laboratory berth hatch is open."
	return ..()

/obj/machinery/door/unpowered/shuttle/hatch/augur
	name = "berth hatch"

/obj/machinery/door/unpowered/shuttle/hatch/augur/can_open(forced = FALSE)
	return (forced || istype(get_area(get_step(src, NORTH)), /area/meatstation/augur)) && ..()

/area/meatstation/augur
	name = "Augur"
	icon_state = "mslab"
	has_gravity = TRUE
	var/obj/machinery/power/void_crystal/generator

/datum/shuttle/autodock/overmap/augur
	name = "Augur"
	shuttle_area = list(/area/meatstation/augur)
	current_location = "nav_meatstation_augur"
	defer_initialisation = TRUE
	range = 1
	flags = SHUTTLE_FLAGS_PROCESS
	ceiling_type = /turf/simulated/floor/shuttle_ceiling

/datum/shuttle/autodock/overmap/augur/can_go()
	if(!..())
		return FALSE
	for(var/datum/ship_engine/engine in flight_ship?.engines)
		if(engine.is_on())
			return TRUE
	return FALSE

/obj/machinery/computer/shuttle_control/explore/augur
	name = "landing control console"
	shuttle_tag = "Augur"

/obj/overmap/visitable/ship/landable/augur
	name = "Augur"
	desc = "A small, square vessel with no visible exhaust."
	shuttle = "Augur"
	fore_dir = NORTH
	vessel_size = SHIP_SIZE_SMALL
	vessel_mass = 1800
	max_speed = 1 / (1 SECONDS)
	burn_delay = 1 SECOND

/obj/machinery/power/shield_generator/ship/augur
	input_cap = 40 KILOWATTS
	field_radius = 9
	target_radius = 9
	reserve_multiplier = 1

/obj/item/void_crystal
	name = "void crystal"
	desc = "A faceted blue crystal with a narrow brass foot."
	icon = 'icons/map_project/port/void_crystal.dmi'
	icon_state = "crystal"
	w_class = ITEM_SIZE_NORMAL

/obj/machinery/power/void_crystal
	name = "void crystal generator"
	desc = "A pair of brass claws surrounds a crystal socket."
	icon = 'icons/map_project/port/void_crystal.dmi'
	icon_state = "generator"
	density = TRUE
	var/obj/item/void_crystal/crystal

/obj/machinery/power/void_crystal/Initialize()
	. = ..()
	var/area/meatstation/augur/cabin = get_area(src)
	if(istype(cabin))
		cabin.generator = src
	crystal = new(src)
	update_icon()

/obj/machinery/power/void_crystal/Destroy()
	var/area/meatstation/augur/cabin = get_area(src)
	if(istype(cabin) && cabin.generator == src)
		cabin.generator = null
	QDEL_NULL(crystal)
	return ..()

/obj/machinery/power/void_crystal/proc/generating()
	return crystal && crystal.loc == src && anchored && powernet && operable()

/obj/machinery/power/void_crystal/Process()
	if(!crystal)
		return PROCESS_KILL
	if(generating())
		add_avail(60 KILOWATTS)

/obj/machinery/power/void_crystal/on_update_icon()
	icon_state = crystal ? "generator" : "empty"

/obj/machinery/power/void_crystal/examine(mob/user, distance)
	. = ..()
	if(distance <= 2)
		to_chat(user, SPAN_NOTICE(crystal ? "A crowbar would free the void crystal." : "The socket takes a void crystal."))
		if(generating())
			to_chat(user, SPAN_NOTICE("The meter reads 60 kW."))

/obj/machinery/power/void_crystal/use_tool(obj/item/tool, mob/living/user, list/click_params)
	if(istype(tool, /obj/item/void_crystal))
		if(crystal)
			to_chat(user, SPAN_WARNING("The socket is occupied."))
		else if(user.unEquip(tool, src))
			crystal = tool
			START_PROCESSING_MACHINE(src, MACHINERY_PROCESS_SELF)
			update_icon()
		return TRUE
	if(crystal && isCrowbar(tool))
		var/obj/item/void_crystal/installed = crystal
		if(do_after(user, 2 SECONDS, src) && !QDELETED(installed) && crystal == installed)
			installed.forceMove(get_turf(src))
		return TRUE
	return ..()

/obj/machinery/power/void_crystal/Exited(atom/movable/leaving, atom/new_loc)
	. = ..()
	if(leaving == crystal)
		crystal = null
		update_icon()

/obj/machinery/ion_engine/arcane
	name = "arcane engine"
	desc = "An engraved brass ring encloses a blue flame."
	icon = 'icons/map_project/port/void_crystal.dmi'
	icon_state = "engine"
	construct_state = null
	thrust_limit = 1
	generated_thrust = 4
	burn_cost = 1500

/obj/machinery/ion_engine/arcane/Initialize()
	. = ..()
	controller.name = name

/obj/machinery/ion_engine/arcane/is_on()
	var/area/meatstation/augur/cabin = get_area(src)
	if(!istype(cabin) || !cabin.generator?.generating())
		return FALSE
	var/obj/machinery/power/terminal/feed = cabin.apc?.terminal()
	return feed?.powernet == cabin.generator.powernet && ..()

//structural

/obj/paint/meatstation
	color = "#56535a"

/obj/paint/meatstation/lab
	color = "#61503e"

/obj/machinery/power/apc/meatstation
	cell_type = /obj/item/cell/crap
	operating = 0
	locked = 0
	coverlocked = 0

//mobs

/mob/living/simple_animal/hostile/meatstation
	skillset = /datum/skillset/combat_animal/shambler
	attack_sound = 'sound/voice/creatures/rousabomination.ogg'
	name = "Relic Station creature"
	desc = "it's meaty!"
	icon = 'maps/away/meatstation/meatstation_sprites.dmi'
	response_help = "pats"
	response_disarm = "shoves"
	response_harm = "stomps"
	flash_vulnerability = 0 //eyeless
	turns_per_move = 5
	natural_weapon = /obj/item/natural_weapon/bite/weak
	faction = "Demon"
	min_gas = null
	minbodytemp = 0
	meat_type = /obj/item/reagent_containers/food/snacks/meat/meatstationmeat
	meat_amount = 1
	can_escape = TRUE

	ai_holder = /datum/ai_holder/simple_animal/melee/meatstation

/mob/living/simple_animal/hostile/meatstation/meatworm
	name = "flesh worm"
	desc = "A toothy little thing. It won't stop gnashing and thrashing!"
	icon_state = "meatworm"
	icon_living = "meatworm"
	icon_dead = "meatworm_dead"
	turns_per_move = 3
	speed = -2
	maxhealth = 20
	health = 20
	natural_weapon = /obj/item/natural_weapon/bite/weak
	mob_size = MOB_SMALL
	meat_amount = 2
	can_escape = FALSE

	say_list_type = /datum/say_list/meatstation/meatworm

/mob/living/simple_animal/hostile/meatstation/meatball
	name = "animated meat"
	desc = "A crude creature of meat and teeth."
	icon_state = "meatball"
	icon_living = "meatball"
	icon_dead = "meatball_dead"
	speed = 2
	maxhealth = 50
	health = 50
	natural_weapon = /obj/item/natural_weapon/meatball
	meat_amount = 2
	can_escape = FALSE

	say_list_type = /datum/say_list/meatstation/meatball

/obj/item/natural_weapon/meatball
	force = 12
	attack_verb = list("thwacked")

/mob/living/simple_animal/hostile/meatstation/wormscientist
	name = "infested scientist"
	desc = "A researcher infested with some sort of parasitic worms."
	icon_state = "wormscientist"
	icon_living = "wormscientist"
	icon_dead = "wormscientist_dead"
	speed = 7
	maxhealth = 90
	health = 90
	natural_weapon = /obj/item/natural_weapon/wormscience
	meat_amount = 3

	say_list_type = /datum/say_list/meatstation/meat_human

/obj/item/natural_weapon/wormscience
	force = 15
	attack_verb = list("whacked")

/mob/living/simple_animal/hostile/meatstation/wormguard
	skillset = /datum/skillset/combat_animal/undead
	name = "infested guard"
	desc = "An armed guard infested with some sort of parasitic worms. It looks like their hands have melded with their weapon."
	icon_state = "wormguard"
	icon_living = "wormguard"
	icon_dead = "wormguard_dead"
	speed = 7
	maxhealth = 60
	health = 60
	natural_weapon = /obj/item/natural_weapon/wormguard
	meat_amount = 3
	projectilesound = 'sound/weapons/Laser.ogg'
	ranged = 1
	projectiletype = /obj/item/projectile/beam/smalllaser

	say_list_type = /datum/say_list/meatstation/meat_human
/obj/item/natural_weapon/wormguard
	force = 17
	attack_verb = list("slammed")

/mob/living/simple_animal/hostile/meatstation/meatmound
	skillset = /datum/skillset/combat_animal/brute
	name = "meat horror"
	desc = "A gnashing mound of flesh and teeth."
	icon_state = "meatmound"
	icon_living = "meatmound"
	icon_dead = "meatmound_dead"
	flash_vulnerability = 1
	speed = 10
	maxhealth = 160
	health = 160
	natural_weapon = /obj/item/natural_weapon/meatmound
	meat_amount = 4
	mob_size = MOB_LARGE

	say_list_type = /datum/say_list/meatstation/meatmound

/obj/item/natural_weapon/meatmound
	force = 25
	sharp = TRUE
	attack_verb = list("chomped")

//items

/obj/item/reagent_containers/food/snacks/meat/meatstationmeat
	name = "tainted meat"
	desc = "A disgusting slab of meat."
	icon = 'maps/away/meatstation/meatstation_sprites.dmi'
	icon_state = "meat"
	filling_color = "#f41d7e"
	slice_path = /obj/item/reagent_containers/food/snacks/rawcutlet/meatstation

/obj/item/reagent_containers/food/snacks/meat/meatstationmeat/New()
	..()
	reagents.add_reagent(/datum/reagent/nutriment/protein, 6)
	reagents.add_reagent(/datum/reagent/lexorin, 6)
	reagents.add_reagent(/datum/reagent/toxin/bromide, 3)
	bitesize = 3

/obj/item/reagent_containers/food/snacks/rawcutlet/meatstation
	name = "tainted meat chunk"
	desc = "A disgusting chunk of meat."
	icon = 'maps/away/meatstation/meatstation_sprites.dmi'
	icon_state = "meatchunk"

/obj/item/cell/meatstation
	name = "biological power cell"
	desc = "A throbbing, biological power cell."
	icon = 'maps/away/meatstation/meatstation_sprites.dmi'
	icon_state = "biocell"
	origin_tech =  list(TECH_ENGINEERING = 3, TECH_MATERIAL = 4, TECH_BIO = 7)
	maxcharge = 7000
	matter = null

/obj/item/paper/meatstation/receipt
	name = "cargo receipt"
	info = "Received under seal from the Ordo Xenos. Eleven cases of books, one iron coffer.<br>The coffer goes to the north-east vault. I want the bearer's name and the hour of delivery entered here.<br>Received by __________"

/obj/item/paper/meatstation/worksheet
	name = "translation worksheet"
	info = "The last line occurs on every plate. I took it for the name of the engraver until I found my own name on the sixth.<br>I have asked Venn to make a copy before I show him mine."

/obj/item/paper/meatstation/letter
	name = "letter found in the dormitory"
	info = "Mara,<br>I've put in for passage on the next lighter. They've had me down in the pens twice since I lost the fingers and this morning the servitor at the gate asked me for a print of my right hand.<br>Will you tell Father I'm coming home?<br>Venn"

/obj/item/paper/meatstation/slip
	name = "slip between the pages"
	info = "Leave the blue lamps burning. Our guest knows the way from the berth.<br>If he asks for the sixth plate, give him Venn's copy."

/obj/random/meatstation_weapon
	name = "Research station armoury"

/obj/random/meatstation_weapon/spawn_choices()
	return list(/obj/random/loot/raregunslug = 1, /obj/random/loot/raregunsenergy = 1)

/obj/random/meatstation_relic
	name = "Seized xenos artefact"

/obj/random/meatstation_relic/spawn_choices()
	return list(/obj/item/fluff_items/necron = 1, /obj/item/fluff_items/necron1 = 1, /obj/item/fluff_items/necron2 = 1, /obj/item/fluff_items/necron3 = 1, /obj/item/fluff_items/necron4 = 1)

/obj/random/meatstation_flak
	name = "Worn flak armour"

/obj/random/meatstation_flak/spawn_item()
	var/obj/item/clothing/suit/armor/grim/cadian/conscript/suit = new(loc)
	suit.armor_wear = round(suit.armor_durability() * 0.4)
	return suit

/mob/living/simple_animal/hostile/meatstation/servitor
	skillset = /datum/skillset/combat_animal/automaton
	attack_sound = 'sound/warhammer/machinery/servoskull_whir.ogg'
	name = "cargo servitor"
	desc = "A loading claw replaces its right hand."
	icon = 'icons/map_project/creatures.dmi'
	icon_state = "tombs3"
	icon_living = "tombs3"
	icon_dead = "tombs3"
	maxhealth = 95
	health = 95
	speed = 4
	natural_weapon = /obj/item/natural_weapon/wormguard
	meat_amount = 0
	can_escape = FALSE

/mob/living/simple_animal/hostile/meatstation/servitor/death()
	. = ..()
	new /obj/decal/cleanable/blood/gibs/robot(get_turf(src))
	qdel(src)

/mob/living/simple_animal/hostile/meatstation/shade
	attack_sound = 'sound/voice/creatures/ghost.ogg'
	name = "warp shadow"
	desc = "A dark shape with a single red eye."
	icon = 'icons/map_project/creatures.dmi'
	icon_state = "shadow"
	icon_living = "shadow"
	icon_dead = "shadow_dead"
	maxhealth = 65
	health = 65
	speed = 1
	natural_weapon = /obj/item/natural_weapon/wormscience
	meat_amount = 0
	can_escape = FALSE

/mob/living/simple_animal/hostile/meatstation/shade/IIsAlly(mob/living/L)
	return istype(L?.mind?.chaos_oath, /datum/chaos_oath/tzeentch) || ..()

/mob/living/simple_animal/hostile/meatstation/shade/guard
	name = "spectral sentry"
	desc = "A rifleman in a faded blue uniform."
	icon_state = "traitorguard_smart"
	icon_living = "traitorguard_smart"
	maxhealth = 85
	health = 85
	speed = 5
	ai_holder = /datum/ai_holder/simple_animal/territorial/spectral_sentry
	ranged = TRUE
	projectiletype = /obj/item/projectile/beam/smalllaser
	projectilesound = 'sound/weapons/Laser.ogg'

/datum/ai_holder/simple_animal/territorial/spectral_sentry
	aggression_range = 7
	can_breakthrough = FALSE
	violent_breakthrough = FALSE
	destructive = FALSE

/obj/random/single/meatstation/servitor
	spawn_object = /mob/living/simple_animal/hostile/meatstation/servitor

/obj/random/single/meatstation/shade
	spawn_object = /mob/living/simple_animal/hostile/meatstation/shade

//random spawns

/obj/random/single/meatstation
	icon = 'maps/away/meatstation/meatstation_sprites.dmi'
	icon_state = "50template"

/obj/random/single/meatstation/low
	icon_state = "10template"
	spawn_nothing_percentage = 90

/obj/random/single/meatstation/meatworm
	icon_state = "meatworm50"
	spawn_object = /mob/living/simple_animal/hostile/meatstation/meatworm

/obj/random/single/meatstation/meatball
	icon_state = "meatball50"
	spawn_object = /mob/living/simple_animal/hostile/meatstation/meatball

/obj/random/single/meatstation/wormscientist
	icon_state = "wormscientist50"
	spawn_object = /mob/living/simple_animal/hostile/meatstation/wormscientist

/obj/random/single/meatstation/wormguard
	icon_state = "wormguard50"
	spawn_object = /mob/living/simple_animal/hostile/meatstation/wormguard

/obj/random/single/meatstation/meatmound
	icon_state = "meatmound50"
	spawn_object = /mob/living/simple_animal/hostile/meatstation/meatmound

/obj/random/single/meatstation/cell
	icon_state = "biocell50"
	spawn_object = /obj/item/cell/meatstation

/obj/random/single/meatstation/laser
	icon_state = "laser50"
	spawn_object = /obj/item/gun/energy/laser/xenofauna/broken

/obj/random/single/meatstation/low/biocell
	icon_state = "biocell10"
	spawn_object = /obj/item/cell/meatstation

/obj/random/single/meatstation/low/wormguard
	icon_state = "wormguard10"
	spawn_object = /mob/living/simple_animal/hostile/meatstation/wormguard

/obj/random/single/meatstation/low/wormscientist
	icon_state = "wormscientist10"
	spawn_object = /mob/living/simple_animal/hostile/meatstation/wormscientist

/datum/ai_holder/simple_animal/melee/meatstation
	cooperative = FALSE

/datum/say_list/meatstation/meatworm
	emote_see = list("gnashes", "thrashes about", "chomps the air")

/datum/say_list/meatstation/meatball
	emote_hear = list("cackles","gibbers")
	emote_see = list("gnashes", "writhes", "gurgles","clicks its teeth")

/datum/say_list/meatstation/meat_human
	emote_hear = list("gurgles","moans")
	emote_see = list("wobbles", "writhes", "twitches","shudders", "trembles")

/datum/say_list/meatstation/meatmound
	emote_hear = list("roars","moans","growls")
	emote_see = list("gnashes", "undulates", "gurgles","chomps")
