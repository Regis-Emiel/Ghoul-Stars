/datum/map/torch
	// Unit test exemptions
	apc_test_exempt_areas = list(
		/area/space = NO_SCRUBBER|NO_VENT|NO_APC,
		/area/exoplanet = NO_SCRUBBER|NO_VENT|NO_APC,
		/area/engineering/atmos/storage = NO_SCRUBBER|NO_VENT,
		/area/engineering/auxpower = NO_SCRUBBER|NO_VENT,
		/area/engineering/engine_smes = NO_SCRUBBER|NO_VENT,
		/area/engineering/fuelbay = NO_SCRUBBER|NO_VENT,
		/area/engineering/wastetank = NO_SCRUBBER|NO_VENT,
		/area/hallway/primary/seconddeck/center = NO_SCRUBBER|NO_VENT,
		/area/holodeck = NO_SCRUBBER|NO_VENT|NO_APC,
		/area/maintenance = NO_SCRUBBER|NO_VENT,
		/area/maintenance/auxsolarbridge = NO_SCRUBBER|NO_VENT,
		/area/maintenance/auxsolarport = NO_SCRUBBER|NO_VENT,
		/area/maintenance/auxsolarstarboard = NO_SCRUBBER|NO_VENT,
		/area/torchexterior = NO_SCRUBBER|NO_VENT|NO_APC,
		/area/maintenance/firstdeck/foreport = NO_SCRUBBER|NO_VENT,
		/area/maintenance/firstdeck/forestarboard = NO_SCRUBBER|NO_VENT,
		/area/maintenance/incinerator = NO_SCRUBBER,
		/area/maintenance/disposal = NO_SCRUBBER,
		/area/maintenance/seconddeck/aftport = NO_SCRUBBER|NO_VENT,
		/area/maintenance/seconddeck/forestarboard = NO_SCRUBBER|NO_VENT,
		/area/maintenance/thirddeck/aftstarboard = NO_SCRUBBER|NO_VENT,
		/area/maintenance/fifthdeck/aftstarboard = NO_SCRUBBER|NO_VENT,
		/area/maintenance/waterstore = 0,
		/area/shield = NO_SCRUBBER|NO_VENT,
		/area/shuttle = NO_SCRUBBER|NO_VENT|NO_APC,
		/area/shuttle/escape_pod6/station = NO_SCRUBBER|NO_APC|NO_VENT,
		/area/shuttle/escape_pod7/station = NO_SCRUBBER|NO_APC|NO_VENT,
		/area/shuttle/escape_pod8/station = NO_SCRUBBER|NO_APC|NO_VENT,
		/area/shuttle/escape_pod9/station = NO_SCRUBBER|NO_APC|NO_VENT,
		/area/shuttle/escape_pod10/station = NO_SCRUBBER|NO_APC|NO_VENT,
		/area/shuttle/escape_pod11/station = NO_SCRUBBER|NO_APC|NO_VENT,
		/area/solar = NO_SCRUBBER|NO_VENT|NO_APC,
		/area/storage = NO_SCRUBBER|NO_VENT,
		/area/storage/auxillary/port = 0,
		/area/storage/auxillary/starboard = 0,
		/area/storage/primary = 0,
		/area/storage/tech = 0,
		/area/storage/tools = 0,
		/area/supply = NO_SCRUBBER|NO_VENT|NO_APC,
		/area/thruster = NO_SCRUBBER,
		/area/turbolift = NO_SCRUBBER|NO_VENT|NO_APC,
		/area/vacant/bar = NO_SCRUBBER|NO_VENT|NO_APC,
		/area/vacant = NO_SCRUBBER|NO_VENT|NO_APC,
		/area/vacant/brig = NO_SCRUBBER|NO_VENT,
		/area/vacant/cargo = NO_SCRUBBER|NO_VENT,
		/area/vacant/infirmary = NO_SCRUBBER|NO_VENT,
		/area/vacant/monitoring = NO_SCRUBBER|NO_VENT,
		/area/vacant/mess = NO_SCRUBBER|NO_VENT|NO_APC,
	)

	area_coherency_test_exempt_areas = list(
		/area/aquila/airlock,
		/area/centcom/control,
		/area/torchexterior,
		/area/space
	)

	area_usage_test_exempted_areas = list(
		/area/overmap,
		/area/shuttle/escape/centcom,
		/area/shuttle/escape,
		/area/security/prison,
		/area/shuttle/syndicate_elite/station,
		/area/shuttle/escape/centcom,
		/area/rnd/xenobiology/xenoflora_storage,
		/area/turbolift,
		/area/turbolift/start,
		/area/turbolift/bridge,
		/area/turbolift/firstdeck,
		/area/turbolift/seconddeck,
		/area/turbolift/thirddeck,
		/area/turbolift/fourthdeck,
		/area/template_noop,
		/area/bluespace_interlude,
		/area/bluespace_interlude/platform,
		/area/bluespace_interlude/surroundings
	)

/datum/unit_test/zas_area_test/cargo_bay
	name = "ZAS: Cargo Bay"
	area_path = /area/quartermaster/storage

/datum/unit_test/zas_area_test/supply_centcomm
	name = "ZAS: Supply Shuttle (CentComm)"
	area_path = /area/supply/dock

/datum/unit_test/zas_area_test/xenobio
	name = "ZAS: Xenobiology"
	area_path = /area/rnd/xenobiology

/datum/disconnected_slot/test_replacement/available()
	return TRUE

/datum/unit_test/combat_slots
	name = "JOBS - Combat slot limits"

/datum/unit_test/combat_slots/start_test()
	var/list/errors = list()
	var/datum/job/guardsman/G = new
	var/datum/job/enforcer/E = new
	for(var/list/row in list(list(0,2,2,2), list(20,2,2,2), list(29,2,2,2), list(30,3,2,3), list(39,3,2,3), list(40,4,3,4), list(49,4,3,4), list(50,5,4,4), list(60,6,5,4)))
		for(var/alternate in list(FALSE, TRUE))
			G.total_positions = initial(G.total_positions)
			E.total_positions = initial(E.total_positions)
			apply_combat_slots(G, E, row[1], alternate)
			if(G.total_positions != (alternate ? row[3] : row[2]) || E.total_positions != (alternate ? row[4] : 2) || G.spawn_positions != 2 || E.spawn_positions != 2)
				errors += "population [row[1]], alternate [alternate] gave [G.total_positions]/[E.total_positions]"
	G.set_slot_limit(4)
	G.set_slot_limit(2)
	E.total_positions = 2
	E.set_slot_limit(1, TRUE, TRUE)
	apply_combat_slots(G, E, 40, TRUE)
	if(G.total_positions != 2 || E.total_positions != 4 || E.spawn_positions != 1)
		errors += "manual limits [G.total_positions]/[E.total_positions], spawn [E.spawn_positions]"
	E.total_positions = 2
	E.set_slot_limit(2)
	apply_combat_slots(G, E, 50, TRUE)
	if(E.total_positions != 2)
		errors += "explicit default overwritten at 50 players"
	G.current_positions = 2
	var/mob/living/carbon/human/H = new(get_safe_turf(), SPECIES_HUMAN)
	H.mind = new("slot_test")
	H.mind.current = H
	H.mind.assigned_job = G
	var/datum/disconnected_slot/test_replacement/slot = new(H)
	if(!G.is_position_available() || G.set_slot_limit(1) || !G.set_slot_limit(2))
		errors += "replacement changed reserved capacity"
	qdel(slot)
	if(G.is_position_available() || G.total_positions != G.current_positions)
		errors += "reconnected with [G.current_positions]/[G.total_positions]"
	qdel(H)
	qdel(G)
	qdel(E)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Matched.")
	return TRUE
