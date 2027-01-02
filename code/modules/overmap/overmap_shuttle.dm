#define waypoint_sector(waypoint) map_sectors["[waypoint.z]"]

/datum/shuttle/autodock/overmap
	warmup_time = 10
	requires_ion_drive = TRUE

	var/range = 0	//how many overmap tiles can shuttle go, for picking destinations and returning.

	category = /datum/shuttle/autodock/overmap
	var/skill_needed = SKILL_BASIC
	var/operator_skill = SKILL_MIN
	var/obj/shuttle_landmark/space_berth/return_berth
	var/obj/shuttle_landmark/transit_origin
	var/turf/departure_position
	var/return_to_flight = FALSE
	var/obj/overmap/visitable/ship/flight_ship

/datum/shuttle/autodock/overmap/ion_burn(preview = FALSE)
	// The Casino Cutter has no independent overmap vessel.
	return ..(preview, flight_ship ? flight_ship.engines : ship_engines)

/datum/shuttle/autodock/overmap/departure_check()
	if(!can_go() || !next_location.is_valid(src) || current_location.cannot_depart(src))
		return FALSE
	if(!ion_burn(TRUE))
		return FALSE
	if(length(flight_ship?.contents))
		var/sequence = jump_sequence
		var/status = moving_status
		if(!flight_ship.release_escorts(operation = src) || sequence != jump_sequence || status != moving_status)
			return FALSE
		if(!can_go() || !next_location.is_valid(src) || current_location.cannot_depart(src))
			return FALSE
	return ion_burn()

/datum/shuttle/autodock/overmap/proc/has_destination_contact(obj/shuttle_landmark/point)
	var/obj/overmap/visitable/ship/host = waypoint_sector(point)
	var/obj/overmap/visitable/ship/torch/home = host
	if(istype(home) && !home.accepts_arrival(src, point))
		return FALSE
	return !flight_ship || !istype(host) || host == flight_ship || flight_ship.loc == host || flight_ship.detects_ship(host)

/datum/shuttle/autodock/overmap/proc/flight_distance(obj/overmap/visitable/site, turf/origin)
	var/turf/target = get_turf(site)
	if(!origin || !target || origin.z != target.z)
		return INFINITY
	return GLOB.using_map.overmap_distance(target.x - origin.x, target.y - origin.y)

/datum/shuttle/autodock/overmap/proc/can_go()
	var/obj/overmap/visitable/ship/host = flight_ship?.loc
	if(flight_ship?.separating || flight_ship?.pending_step || (istype(host) && host.separating))
		return FALSE
	if(QDELETED(next_location) || !has_destination_contact(next_location))
		return FALSE
	if(moving_status == SHUTTLE_INTRANSIT)
		return FALSE //already going somewhere, current_location may be an intransit location instead of in a sector
	return flight_distance(waypoint_sector(next_location), get_turf(waypoint_sector(current_location))) <= range

/datum/shuttle/autodock/overmap/can_launch(user, list/checks)
	return ..() && can_go()

/datum/shuttle/autodock/overmap/can_force(user, list/checks)
	return ..() && can_go()

/datum/shuttle/autodock/overmap/get_travel_time()
	var/distance_mod = flight_distance(waypoint_sector(next_location), get_turf(waypoint_sector(current_location)))
	return move_time * shuttle_time_factor(distance_mod, operator_skill - skill_needed)

/proc/shuttle_time_factor(distance_mod, advantage)
	// Keep the original saving on short flights, tapering above two ranks.
	var/saving = 0.2 * min(2, advantage)
	if(advantage > 2)
		saving += 0.35 * (1 - 0.5 ** (advantage - 2))
	return max(0.25 * (1 + distance_mod), 1 + distance_mod - saving)

/datum/shuttle/autodock/overmap/proc/set_destination(obj/shuttle_landmark/A)
	if(A != current_location && A != next_location)
		if(istype(next_location, /obj/shuttle_landmark/space_berth) && next_location != current_location)
			qdel(next_location)
		next_location = A

/datum/shuttle/autodock/overmap/proc/can_pick_destination()
	var/obj/overmap/visitable/ship/host = flight_ship?.loc
	return !flight_ship?.separating && !flight_ship?.pending_step && !(istype(host) && host.separating) && moving_status == SHUTTLE_IDLE && process_state == IDLE_STATE && !in_use && !istype(src, /datum/shuttle/autodock/overmap/demeter)

/datum/shuttle/autodock/overmap/proc/can_approach_dauntless(obj/overmap/visitable/ship/torch/home)
	var/turf/origin = get_turf(waypoint_sector(current_location))
	return origin && flight_ship && home?.berths_open() && flight_distance(home, origin) <= range && (waypoint_sector(current_location) == home || flight_ship.detects_ship(home))

/datum/shuttle/autodock/overmap/proc/approach_in_range(obj/overmap/visitable/site)
	return flight_distance(site, departure_position) <= range

/datum/shuttle/autodock/overmap/cancel_launch(user)
	if(can_cancel())
		flight_ship?.cancel_separation(src)
		if(istype(next_location, /obj/shuttle_landmark/space_berth))
			set_destination(null)
	return ..()

/datum/shuttle/autodock/overmap/process_launch()
	if(!can_go())
		cancel_launch(null)
		return
	. = ..()
	if(moving_status == SHUTTLE_WARMUP)
		report_traffic(next_location, FALSE)
	if(process_state == IDLE_STATE && istype(next_location, /obj/shuttle_landmark/space_berth))
		set_destination(null)

/datum/shuttle/autodock/overmap/proc/report_traffic(obj/shuttle_landmark/point, arrived)
	var/obj/overmap/visitable/ship/host = waypoint_sector(point)
	if(!istype(host) || host == flight_ship || !host.detects_ship(flight_ship))
		return
	var/contact = flight_ship ? host.combat_contact_name(flight_ship) : name
	var/location = point.name
	var/obj/overmap/visitable/ship/torch/home = host
	if(istype(home) && home.exterior_berth(point))
		for(var/deck in home.gunnery_decks)
			if(home.gunnery_decks[deck] != point.z - multiz)
				continue
			var/datum/ship_fire_lanes/profile = home.gunnery_profile(deck)
			var/list/bounds = berth_bounds()
			if(profile && bounds)
				var/dx = point.x + (bounds["left"] + bounds["right"] - profile.min_x - profile.max_x) / 2
				var/dy = point.y + (bounds["bottom"] + bounds["top"] - profile.min_y - profile.max_y) / 2
				var/side = home.approach_side(dx, dy)
				location = "[deck] Deck, [side] ([point.x], [point.y])"
			break
	host.bridge_warning(arrived ? "[contact] has arrived at [location]." : "[contact] approaching [location].")

/datum/shuttle/autodock/overmap/recover_from_transit(obj/shuttle_landmark/start_location)
	// Keep the launch locked while both the departure point and our flight level are blocked.
	while(!QDELETED(src) && current_location == landmark_transition && moving_status == SHUTTLE_INTRANSIT)
		if(attempt_move(start_location))
			return TRUE
		sleep(5 SECONDS)

/datum/shuttle/autodock/overmap/attempt_move(obj/shuttle_landmark/destination)
	var/obj/shuttle_landmark/old = current_location
	var/returning = old == landmark_transition && destination == transit_origin
	var/obj/overmap/visitable/ship/torch/home = destination ? waypoint_sector(destination) : null
	var/turf/fallback
	var/turf/previous_flight
	var/obj/overmap/visitable/ship/landable/ship = flight_ship
	if(!returning && old == landmark_transition && istype(home, /obj/overmap/visitable/ship) && home != flight_ship && !approach_in_range(home))
		return_to_flight = TRUE
		return FALSE
	if(returning && istype(ship) && (return_to_flight || QDELETED(destination) || destination == ship.landmark || get_turf(home) != departure_position || !destination.is_valid(src)))
		var/turf/spot = separation_spot(ship.landmark)
		if(!spot || !departure_position || current_location != old || QDELETED(ship.landmark))
			return FALSE
		fallback = departure_position
		destination = ship.landmark
		previous_flight = get_turf(destination)
		if(previous_flight != spot)
			destination.forceMove(spot)
			if(get_turf(destination) != spot)
				return FALSE
	else if(QDELETED(destination) || (!returning && destination != landmark_transition && !has_destination_contact(destination)))
		return FALSE
	else if(istype(home) && home.landing && home.exterior_berth(destination))
		return FALSE
	if(flight_ship && old != landmark_transition && isturf(flight_ship.loc) && length(flight_ship.contents))
		if(!destination.is_valid(src) || old.cannot_depart(src) || !flight_ship.release_escorts())
			return FALSE
		if(old != current_location || QDELETED(destination) || !has_destination_contact(destination))
			return FALSE
	. = ..(destination)
	if(previous_flight && previous_flight != get_turf(destination))
		if(!.)
			destination.forceMove(previous_flight)
		else
			destination.finish_relocation()
	if(!.)
		return
	if(destination == landmark_transition)
		transit_origin = old
		departure_position = get_turf(waypoint_sector(old))
	else
		if(fallback)
			flight_ship.forceMove(fallback)
		if(!returning)
			report_traffic(destination, TRUE)
		transit_origin = null
		departure_position = null
		return_to_flight = FALSE
	// A failed long jump needs its departure point until the final move succeeds.
	if(istype(old, /obj/shuttle_landmark/space_berth))
		return_berth = old
	if(return_berth && destination != landmark_transition)
		if(destination != return_berth)
			qdel(return_berth)
		return_berth = null

/datum/shuttle/autodock/overmap/process_arrived()
	if(next_location != current_location)
		set_destination(null)
		next_location = current_location
	return ..()

/datum/shuttle/autodock/overmap/Destroy()
	if(istype(next_location, /obj/shuttle_landmark/space_berth) && next_location != current_location)
		qdel(next_location)
	if(istype(current_location, /obj/shuttle_landmark/space_berth))
		qdel(current_location)
	QDEL_NULL(return_berth)
	return ..()

/datum/shuttle/autodock/overmap/proc/can_approach_away(obj/overmap/visitable/sector/site)
	if(!flight_ship || multiz || !istype(site) || !site.away_level || !isturf(site.loc) || !site.allows_space_berths())
		return FALSE
	var/turf/origin = get_turf(waypoint_sector(current_location))
	return origin && origin.z == site.z && flight_distance(site, origin) <= range && map_sectors["[site.away_level]"] == site

/datum/shuttle/autodock/overmap/proc/can_approach_ship(obj/overmap/visitable/ship/host)
	if(!flight_ship || !istype(host) || host == flight_ship || istype(host, /obj/overmap/visitable/ship/torch) || !host.visitor_level(multiz))
		return FALSE
	var/turf/origin = get_turf(waypoint_sector(current_location))
	return origin && origin.z == host.z && flight_distance(host, origin) <= range && (flight_ship.loc == host || flight_ship.detects_ship(host))

// Both edge coordinates represent the same position when a ship wraps around.
/datum/shuttle/autodock/overmap/proc/flight_coordinates(center)
	var/list/positions = list()
	for(var/coord = 1 to GLOB.using_map.overmap_size - 1)
		if(abs(GLOB.using_map.overmap_delta(coord - center)) <= range)
			positions += coord
	return positions

/datum/shuttle/autodock/overmap/proc/nearby_sites(turf/origin)
	var/list/sites = list()
	if(!origin)
		return sites
	var/list/rows = flight_coordinates(origin.y)
	for(var/column in flight_coordinates(origin.x))
		for(var/row in rows)
			var/turf/T = locate(column, row, origin.z)
			for(var/obj/overmap/visitable/site in T)
				sites += site
	return sites

/datum/shuttle/autodock/overmap/proc/get_possible_destinations(search_space = TRUE, list/deferred_docks, obj/shuttle_landmark/selected, docks_only = FALSE)
	var/list/res = list()
	for(var/obj/overmap/visitable/S in nearby_sites(get_turf(waypoint_sector(current_location))))
		if(flight_ship && S != waypoint_sector(current_location) && !flight_ship.detects_ship(S))
			continue
		var/obj/overmap/visitable/sector/away = S
		var/dynamic_approach = can_approach_away(away)
		if(dynamic_approach && search_space && find_space_berth(away))
			res["[away.name] ([away.x], [away.y]) - Open space"] = away
		var/obj/overmap/visitable/ship/host = S
		if(search_space && can_approach_ship(host) && find_space_berth(host))
			res["[flight_ship.combat_contact_name(host)] ([host.x], [host.y]) - Open space alongside"] = host
		var/list/waypoints = S.get_waypoints(name)
		if(selected && !(selected in waypoints))
			continue
		var/list/candidates = selected ? list(selected) : waypoints
		for(var/obj/shuttle_landmark/LZ in candidates)
			if(dynamic_approach && away.public_space_point(LZ))
				continue
			var/obj/overmap/visitable/ship/torch/home = waypoint_sector(LZ)
			if(istype(home) && !home.accepts_arrival(src, LZ))
				continue
			if(istype(home) && home.exterior_berth(LZ) && (home.landing || !flight_ship))
				continue
			if(docks_only && !istype(home))
				continue
			if(istype(home) && deferred_docks)
				deferred_docks[LZ] = TRUE
				continue
			if(has_destination_contact(LZ) && LZ.is_valid(src))
				if(istype(LZ, /obj/shuttle_landmark/visiting_shuttle))
					res["[waypoints[LZ]] - Grapple [LZ.name]"] = LZ
				else
					res["[waypoints[LZ]] - [LZ.name]"] = LZ
				if(selected)
					return res
	return res

/datum/shuttle/autodock/overmap/get_location_name()
	if(moving_status == SHUTTLE_INTRANSIT)
		return "In transit"
	return "[waypoint_sector(current_location)] - [current_location]"

/datum/shuttle/autodock/overmap/get_destination_name()
	if(!next_location || !has_destination_contact(next_location))
		return "None"
	return "[waypoint_sector(next_location)] - [next_location]"
