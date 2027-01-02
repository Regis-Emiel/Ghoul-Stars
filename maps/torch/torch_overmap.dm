/obj/overmap/visitable/ship/torch
	name = "Dauntless"
	desc = "A frankensteined imperial corvette-class explorer vessel, broadcasting Imperial codes and the designation \"Dauntless, HSC-4-13-X\"."
	fore_dir = WEST
	vessel_mass = 10000
	burn_delay = 1 SECONDS
	gunnery_decks = list("Bridge" = 6, "First" = 5, "Second" = 4, "Third" = 3, "Fourth" = 2, "Fifth" = 1)
	sector_flags = OVERMAP_SECTOR_KNOWN|OVERMAP_SECTOR_IN_SPACE|OVERMAP_SECTOR_BASE
	known_ships = list(
		/obj/overmap/visitable/ship/landable/exploration_shuttle,
		/obj/overmap/visitable/ship/landable/aquila,
		/obj/overmap/visitable/ship/landable/guppy
	)

	initial_restricted_waypoints = list(
		"Charon" = list("nav_hangar_charon"), 	//can't have random shuttles popping inside the ship
		"Guppy" = list("nav_hangar_guppy"),
		"Aquila" = list("nav_hangar_aquila"),
		"Tau Scout" = list("nav_tauscout_dock"), //restricts Skrell Scoutship specific docking waypoint on deck 4 portside
		"Dawnray" = list("nav_tauscoutsh_altdock"),
		"Rescue" = list("nav_ert_dock"), //restricts ERT Shuttle specific docking waypoint on deck 4 portside
		"ITV The Reclaimer" = list("nav_hangar_gantry_torch"), //gantry shuttles
		"ITV Vulcan" = list("nav_hangar_gantry_torch_two"),
		"ITV Spiritus" = list("nav_hangar_gantry_torch_three"),
		"SRV Venerable Catfish" = list("nav_verne_5"), //docking location for verne shuttle
		"Cyclopes" = list("nav_merc_dock"),
		"Tau Hound" = list("nav_hound_dock"),
		"SFV Arbiter" = list("nav_sfv_arbiter_dock")
	)

	initial_generic_waypoints = list(
		//start Bridge Deck
		"nav_merc_deck5",
		"nav_ninja_deck5",
		"nav_skipjack_deck5",
		"nav_ert_deck5",
		"nav_bridge_charon",
		"nav_bridge_guppy",
		"nav_bridge_aquila",

		//start First Deck
		"nav_merc_deck1",
		"nav_ninja_deck1",
		"nav_skipjack_deck1",
		"nav_ert_deck4",
		"nav_deck4_charon",
		"nav_deck4_guppy",
		"nav_deck4_aquila",

		//start Second Deck
		"nav_merc_deck2",
		"nav_ninja_deck2",
		"nav_skipjack_deck2",
		"nav_ert_deck3",
		"nav_deck3_charon",
		"nav_deck3_guppy",
		"nav_deck3_aquila",

		//start Third Deck
		"nav_merc_deck3",
		"nav_ninja_deck3",
		"nav_skipjack_deck3",
		"nav_ert_deck2",
		"nav_deck2_charon",
		"nav_deck2_guppy",
		"nav_deck2_aquila",

		//start Forth Deck
		"nav_merc_deck4",
		"nav_ninja_deck4",
		"nav_skipjack_deck4",
		"nav_ert_deck1",
		"nav_deck1_charon",
		"nav_deck1_guppy",
		"nav_deck1_aquila",
		"nav_vox_raider_dock",

		//start Hanger Deck
		"nav_merc_hanger",
		"nav_ninja_hanger",
		"nav_skipjack_hanger",
		"nav_ert_hanger",
	)

/obj/overmap/visitable/ship/torch/proc/volkite_secondary_blasts()
	set waitfor = FALSE

	// The core is deleted on detonation. Keep the delayed blasts on the ship.
	var/list/rooms = gunnery_areas()
	for(var/i = 1 to 8)
		sleep(rand(2, 4) SECONDS)
		while(length(rooms))
			var/area/room = pick_n_take(rooms)
			if(isspace(room) || istype(room, /area/exoplanet) || istype(room, /area/torchexterior) || istype(room, /area/shuttle))
				continue
			var/list/floors = list()
			for(var/turf/simulated/floor/T in room)
				if(map_sectors["[T.z]"] == src)
					floors += T
			if(!length(floors))
				continue
			var/turf/site = pick(floors)
			if(!blast_clear_of_shuttles(site))
				continue
			testing("Volkite secondary blast [i] at [site.x],[site.y],[site.z] in [room] at [world.time].")
			explosion(site, 3, EX_ACT_HEAVY, z_transfer = 0, severity_cap = EX_ACT_HEAVY)
			break

/obj/overmap/visitable/ship/torch/proc/blast_clear_of_shuttles(turf/site)
	for(var/turf/T in range(3, site))
		if(T.loc in SSshuttle.shuttle_areas)
			return FALSE
	return TRUE

/obj/overmap/visitable/ship/torch/proc/berths_open()
	return !landing && !pending_step && !separating && !grounded && in_open_space()

// The mapped bow faces west.
/obj/overmap/visitable/ship/torch/proc/approach_side(dx, dy)
	if(abs(dx) > abs(dy))
		return dx < 0 ? "Bow" : "Stern"
	return dy < 0 ? "Port" : "Starboard"

/obj/overmap/visitable/ship/torch/proc/choose_approach(mob/user, datum/shuttle/autodock/overmap/craft, deck, datum/console_prompt/prompt)
	RETURN_TYPE(/turf)
	var/list/sides = list()
	var/turf/nearest = craft.find_space_berth(src, deck, sides)
	if(!nearest)
		to_chat(user, SPAN_WARNING("No clear berth here. Try another deck."))
		return
	if(!prompt.valid() || !berths_open())
		return
	var/list/options = list("Nearest clear berth" = nearest)
	for(var/side in list("Port", "Starboard", "Bow", "Stern"))
		if(sides[side])
			options[side] = sides[side]
	var/choice = input(user, "Choose a clear approach to [deck] Deck.", "Dauntless") as null|anything in options
	if(choice && prompt.valid() && berths_open())
		return options[choice]

/obj/overmap/visitable/ship/torch/proc/berth_decks(datum/shuttle/shuttle)
	. = list()
	if(!berths_open())
		return
	for(var/deck in gunnery_decks)
		var/level = gunnery_decks[deck]
		if(map_sectors["[level]"] != src)
			continue
		if(!shuttle.multiz)
			.["[deck] Deck"] = deck
		else if(shuttle.multiz == 1 && HasAbove(level) && map_sectors["[level + 1]"] == src)
			for(var/upper in gunnery_decks)
				if(gunnery_decks[upper] == level + 1)
					.["Lower hull at [deck] Deck, upper hull at [upper] Deck"] = deck
					break

/obj/shuttle_landmark/dauntless_exterior/clear_tile(turf/T)
	if(!T || T.type != /turf/space || T.loc != base_area || !isspace(T.loc))
		return FALSE
	// Several ships share the same airlock. Their fixed markers stay in place.
	return !space_berth_obstructed(T, src, TRUE)

/obj/shuttle_landmark/dauntless_berth
	parent_type = /obj/shuttle_landmark/space_berth

/obj/shuttle_landmark/dauntless_berth/Initialize(mapload, datum/shuttle/autodock/overmap/shuttle, deck)
	name = "Open space near [deck] Deck"
	return ..()

/obj/shuttle_landmark/dauntless_berth/is_valid(datum/shuttle/shuttle)
	var/obj/overmap/visitable/ship/torch/home = map_sectors["[z]"]
	return istype(home) && home.berths_open() && ..()

/obj/overmap/visitable/ship/torch/get_landed_info()
	if(grounded)
		return "Permanently grounded on [loc]."
	if(landing)
		return landing.deadline ? "Awaiting descent to [landing.planet]." : "Descending to [landing.planet]."
	return "To land, stop over a planet and present the Rogue Trader's ID at the bridge. The Dauntless cannot lift off again."

/obj/overmap/visitable/ship/landable/exploration_shuttle
	name = "Charon"
	desc = "An SSE-U11 long range shuttle, broadcasting ImperialEC codes and the callsign \"Dauntless-2 Charon\"."
	shuttle = "Charon"
	max_speed = 1/(1 SECONDS)
	burn_delay = 0.5 SECONDS
	vessel_mass = 2000
	fore_dir = NORTH
	skill_needed = SKILL_TRAINED
	vessel_size = SHIP_SIZE_SMALL
	known_ships = list(
		/obj/overmap/visitable/ship/torch,
		/obj/overmap/visitable/ship/landable/aquila,
		/obj/overmap/visitable/ship/landable/guppy
	)

/obj/overmap/visitable/ship/landable/aquila
	name = "Aquila"
	desc = "A PM-24 modular transport, broadcasting ImperialEC codes and the callsign \"Dauntless-1 Aquila\"."
	shuttle = "Aquila"
	vessel_mass = 3000
	max_speed = 1/(1 SECONDS)
	burn_delay = 0.5 SECONDS //spammable, but expensive
	fore_dir = NORTH
	vessel_size = SHIP_SIZE_SMALL
	known_ships = list(
		/obj/overmap/visitable/ship/torch,
		/obj/overmap/visitable/ship/landable/exploration_shuttle,
		/obj/overmap/visitable/ship/landable/guppy
	)

/obj/overmap/visitable/ship/landable/guppy
	name = "Guppy"
	desc = "An SSE-U3 utility pod, broadcasting ImperialEC codes and the callsign \"Dauntless-3 Guppy\"."
	shuttle = "Guppy"
	max_speed = 1/(3 SECONDS)
	burn_delay = 0.2 SECONDS
	vessel_mass = 900
	fore_dir = SOUTH
	skill_needed = SKILL_BASIC
	vessel_size = SHIP_SIZE_TINY
	known_ships = list(
		/obj/overmap/visitable/ship/torch,
		/obj/overmap/visitable/ship/landable/exploration_shuttle,
		/obj/overmap/visitable/ship/landable/aquila
	)

/obj/machinery/computer/shuttle_control/explore/aquila
	name = "aquila control console"
	shuttle_tag = "Aquila"
	req_access = list(access_aquila_helm)

/obj/machinery/computer/shuttle_control/explore/exploration_shuttle
	name = "shuttle control console"
	shuttle_tag = "Charon"
	req_access = list(access_dauntless)

/obj/machinery/computer/shuttle_control/explore/guppy
	name = "guppy control console"
	shuttle_tag = "Guppy"
	req_access = list(access_guppy_helm)
