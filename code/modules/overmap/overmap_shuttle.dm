#define waypoint_sector(waypoint) map_sectors["[waypoint.z]"]

/datum/shuttle/autodock/overmap
	warmup_time = 10

	var/range = 0	//how many overmap tiles can shuttle go, for picking destinations and returning.
	var/fuel_consumption = 0 //Amount of moles of gas consumed per trip; If zero, then shuttle is magic and does not need fuel
	var/list/obj/structure/fuel_port/fuel_ports //the fuel ports of the shuttle (but usually just one)

	category = /datum/shuttle/autodock/overmap
	var/skill_needed = SKILL_BASIC
	var/operator_skill = SKILL_MIN
	var/obj/shuttle_landmark/space_berth/return_berth
	var/obj/shuttle_landmark/transit_origin
	var/turf/departure_position
	var/return_to_flight = FALSE
	var/obj/overmap/visitable/ship/flight_ship

/datum/shuttle/autodock/overmap/New(_name, obj/shuttle_landmark/start_waypoint)
	..(_name, start_waypoint)
	refresh_fuel_ports_list()

/datum/shuttle/autodock/overmap/proc/refresh_fuel_ports_list() //loop through all
	fuel_ports = list()
	for(var/area/A in shuttle_area)
		for(var/obj/structure/fuel_port/fuel_port_in_area in A)
			fuel_port_in_area.parent_shuttle = src
			fuel_ports += fuel_port_in_area

/datum/shuttle/autodock/overmap/fuel_check()
	if(!can_go() || !next_location.is_valid(src) || current_location.cannot_depart(src))
		return FALSE
	if(length(flight_ship?.contents) && try_consume_fuel(TRUE))
		var/sequence = jump_sequence
		var/status = moving_status
		if(!flight_ship.release_escorts(operation = src) || sequence != jump_sequence || status != moving_status)
			return FALSE
		if(!can_go() || !next_location.is_valid(src) || current_location.cannot_depart(src))
			return FALSE
	if(!src.try_consume_fuel()) //insufficient fuel
		for(var/area/A in shuttle_area)
			for(var/mob/living/M in A)
				M.show_message("<spawn class='warning'>You hear the shuttle engines sputter... perhaps it doesn't have enough fuel?", AUDIBLE_MESSAGE,
				"<spawn class='warning'>The shuttle shakes but fails to take off.", VISIBLE_MESSAGE)
		return FALSE
	return TRUE

/datum/shuttle/autodock/overmap/proc/has_destination_contact(obj/shuttle_landmark/point)
	var/obj/overmap/visitable/ship/host = waypoint_sector(point)
	return !flight_ship || !istype(host) || host == flight_ship || flight_ship.loc == host || flight_ship.detects_ship(host)

/datum/shuttle/autodock/overmap/proc/can_go()
	var/obj/overmap/visitable/ship/host = flight_ship?.loc
	if(flight_ship?.separating || flight_ship?.pending_step || (istype(host) && host.separating))
		return FALSE
	if(QDELETED(next_location) || !has_destination_contact(next_location))
		return FALSE
	if(moving_status == SHUTTLE_INTRANSIT)
		return FALSE //already going somewhere, current_location may be an intransit location instead of in a sector
	return get_dist(waypoint_sector(current_location), waypoint_sector(next_location)) <= range

/datum/shuttle/autodock/overmap/can_launch(user, list/checks)
	return ..() && can_go()

/datum/shuttle/autodock/overmap/can_force(user, list/checks)
	return ..() && can_go()

/datum/shuttle/autodock/overmap/get_travel_time()
	var/distance_mod = get_dist(waypoint_sector(current_location),waypoint_sector(next_location))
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
	return origin && flight_ship && home?.berths_open() && get_dist(origin, home) <= range && (waypoint_sector(current_location) == home || flight_ship.detects_ship(home))

/datum/shuttle/autodock/overmap/proc/approach_in_range(obj/overmap/visitable/site)
	var/turf/target = get_turf(site)
	if(!target || !departure_position || target.z != departure_position.z)
		return FALSE
	return GLOB.using_map.overmap_distance(target.x - departure_position.x, target.y - departure_position.y) <= range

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
	return origin && origin.z == site.z && get_dist(origin, site) <= range && map_sectors["[site.away_level]"] == site

/datum/shuttle/autodock/overmap/proc/can_approach_ship(obj/overmap/visitable/ship/host)
	if(!flight_ship || !istype(host) || host == flight_ship || istype(host, /obj/overmap/visitable/ship/torch) || !host.visitor_level(multiz))
		return FALSE
	var/turf/origin = get_turf(waypoint_sector(current_location))
	return origin && origin.z == host.z && get_dist(origin, host) <= range && (flight_ship.loc == host || flight_ship.detects_ship(host))

/datum/shuttle/autodock/overmap/proc/get_possible_destinations(search_space = TRUE, list/deferred_docks, obj/shuttle_landmark/selected, docks_only = FALSE)
	var/list/res = list()
	for (var/obj/overmap/visitable/S in range(get_turf(waypoint_sector(current_location)), range))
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

/datum/shuttle/autodock/overmap/proc/available_fuel(list/tanks)
	. = 0
	for(var/obj/structure/fuel_port/port in fuel_ports)
		var/obj/item/tank/tank = locate() in port
		if(!tank)
			continue
		. += tank.air_contents.get_by_flag(XGM_GAS_FUEL)
		if(tanks)
			tanks += tank

/datum/shuttle/autodock/overmap/proc/try_consume_fuel(preview = FALSE)
	if(!fuel_consumption)
		return TRUE
	var/list/fuel_tanks = list()
	if(available_fuel(fuel_tanks) < fuel_consumption)
		return FALSE
	if(preview)
		return TRUE
	var/fuel_to_consume = fuel_consumption
	for(var/obj/item/tank/FT in fuel_tanks) //loop through tanks, consume their fuel one by one
		var/fuel_available = FT.air_contents.get_by_flag(XGM_GAS_FUEL)
		if(!fuel_available) // Didn't even have fuel.
			continue
		if(fuel_available >= fuel_to_consume)
			FT.remove_air_by_flag(XGM_GAS_FUEL, fuel_to_consume)
			return 1 //ALL REQUIRED FUEL HAS BEEN CONSUMED, GO FOR LAUNCH!
		else //this tank doesn't have enough to launch shuttle by itself, so remove all its fuel, then continue loop
			fuel_to_consume -= fuel_available
			FT.remove_air_by_flag(XGM_GAS_FUEL, fuel_available)

/obj/structure/fuel_port
	name = "fuel port"
	desc = "The fuel input port of the shuttle. Holds one fuel tank. Use a crowbar to open and close it."
	icon = 'icons/turf/shuttle.dmi'
	icon_state = "fuel_port"
	density = FALSE
	anchored = TRUE
	var/icon_closed = "fuel_port"
	var/icon_empty = "fuel_port_empty"
	var/icon_full = "fuel_port_full"
	var/opened = 0
	var/parent_shuttle

/obj/structure/fuel_port/Initialize()
	. = ..()
	new /obj/item/tank/hydrogen(src)

/obj/structure/fuel_port/attack_hand(mob/user as mob)
	if(!opened)
		to_chat(user, "<spawn class='notice'>The door is secured tightly. You'll need a crowbar to open it.")
		return
	else if(length(contents) > 0)
		user.put_in_hands(contents[1])
	update_icon()

/obj/structure/fuel_port/on_update_icon()
	if(opened)
		if(length(contents) > 0)
			icon_state = icon_full
		else
			icon_state = icon_empty
	else
		icon_state = icon_closed


/obj/structure/fuel_port/use_tool(obj/item/tool, mob/user, list/click_params)
	// Crowbar - Toggle open
	if (isCrowbar(tool))
		opened = !opened
		playsound(src, opened ? 'sound/effects/locker_open.ogg' : 'sound/effects/locker_close.ogg', 50, TRUE)
		update_icon()
		user.visible_message(
			SPAN_NOTICE("\The [user] [opened ? "opens" : "closes"] \the [src] with \a [tool]."),
			SPAN_NOTICE("You [opened ? "open" : "close"] \the [src] with \the [tool].")
		)
		return TRUE

	// Tank - Insert tank
	if (istype(tool, /obj/item/tank))
		if (!opened)
			USE_FEEDBACK_FAILURE("\The [src] needs to be opened before you can insert \the [tool].")
			return TRUE
		var/obj/item/tank/tank = locate() in src
		if (tank)
			USE_FEEDBACK_FAILURE("\The [src] already has \a [tank] installed.")
			return TRUE
		if (!user.unEquip(tool, src))
			FEEDBACK_UNEQUIP_FAILURE(user, tool)
			return TRUE
		update_icon()
		user.visible_message(
			SPAN_NOTICE("\The [user] inserts \a [tool] in \the [src]."),
			SPAN_NOTICE("You insert \the [tool] in \the [src].")
		)
		return TRUE

	return ..()


/obj/structure/fuel_port/attack_robot(mob/user)
	if (Adjacent(user))
		attack_hand(user)

// Walls hide stuff inside them, but we want to be visible.
/obj/structure/fuel_port/hide()
	return
