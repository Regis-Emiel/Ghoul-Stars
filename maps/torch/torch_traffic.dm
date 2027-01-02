/obj/overmap/visitable/ship
	var/turf/pending_step
	var/separation_deadline
	var/separating = FALSE
	var/datum/separation_owner

/obj/overmap/visitable/ship/proc/exterior_berth(obj/shuttle_landmark/point)
	return point && map_sectors["[point.z]"] == src && (istype(point, /obj/shuttle_landmark/space_berth/vessel) || istype(point, /obj/shuttle_landmark/demeter/start/berth))

/obj/overmap/visitable/ship/torch/proc/accepts_arrival(datum/shuttle/craft, obj/shuttle_landmark/point)
	if(!grounded)
		return TRUE
	// Lifts and escape pods also use shuttle landmarks.
	if(istype(craft, /datum/shuttle/autodock/ferry/escape_pod))
		return TRUE
	if(istype(craft, /datum/shuttle/autodock/ferry) && istype(point, /obj/shuttle_landmark/lift))
		return TRUE
	if(craft == SSshuttle.shuttles["Charon"])
		return point.landmark_tag == "nav_hangar_charon"
	if(craft == SSshuttle.shuttles["Guppy"])
		return point.landmark_tag == "nav_hangar_guppy"
	return FALSE

/obj/overmap/visitable/ship/torch/exterior_berth(obj/shuttle_landmark/point)
	if(!point || map_sectors["[point.z]"] != src)
		return FALSE
	if(istype(point, /obj/shuttle_landmark/dauntless_exterior) || istype(point, /obj/shuttle_landmark/dauntless_berth) || istype(point, /obj/shuttle_landmark/demeter/start/berth))
		return TRUE
	// The aft airlock is the one public physical dock.
	return (point in generic_waypoints) && point.landmark_tag != "nav_vox_raider_dock" && !point.docking_controller

/obj/overmap/visitable/ship/Move(atom/destination)
	if(separating || (pending_step && destination != pending_step))
		return FALSE
	if(isturf(loc) && isturf(destination) && destination != loc && visitor_lift_busy() && (!pending_step || world.time < separation_deadline))
		if(!pending_step)
			pending_step = destination
			separation_deadline = world.time + 30 SECONDS
			bridge_warning("Holding for a vessel alongside to finish moving its cargo lift.")
		return FALSE
	if(isturf(loc) && isturf(destination) && destination != loc && length(contents))
		pending_step = destination
		if(!clear_step(destination))
			return FALSE
	pending_step = null
	return ..()

// If clearance yields, Process retries the held step after the last release.
/obj/overmap/visitable/ship/proc/clear_step(turf/destination)
	set waitfor = FALSE
	if(!can_leave_sector(destination))
		pending_step = null
		return FALSE
	return TRUE

/obj/overmap/visitable/ship/proc/retry_separation()
	if(halted || interdicted_until || !isturf(loc))
		pending_step = null
		return
	if(visitor_lift_busy() && world.time < separation_deadline)
		return
	if(Move(pending_step))
		handle_wraparound()

/obj/overmap/visitable/ship/proc/visitor_lift_busy()
	var/datum/shuttle/autodock/overmap/demeter/ship = SSshuttle.shuttles["The Demeter"]
	return ship?.vessel?.loc == src && ship.berth && ship.lift && (ship.lift.moving_status != SHUTTLE_IDLE || ship.lift.process_state != IDLE_STATE)

/obj/overmap/visitable/ship/forceMove(atom/destination)
	if(separating || !can_leave_sector(destination))
		return FALSE
	pending_step = null
	return ..()

/obj/overmap/visitable/ship/proc/can_leave_sector(atom/destination)
	if(isturf(loc) && isturf(destination) && destination != loc && !release_escorts())
		adjust_speed(-speed[1], -speed[2])
		for(var/obj/machinery/computer/ship/helm/H in consoles)
			if(H.linked == src)
				H.autopilot = FALSE
		bridge_warning("Movement stopped. A vessel alongside cannot clear the hull safely.")
		return FALSE
	return TRUE

/obj/overmap/visitable/ship/proc/release_escorts(check_only = FALSE, datum/operation)
	if(separating)
		return FALSE
	if(!length(contents))
		return TRUE
	separation_owner = operation
	separating = TRUE
	. = clear_visitors(check_only, operation)
	separation_owner = null
	separating = FALSE

/obj/overmap/visitable/ship/proc/cancel_separation(datum/operation)
	if(operation && separation_owner == operation)
		separation_owner = null

/obj/overmap/visitable/ship/proc/clear_visitors(check_only, datum/operation)
	var/atom/origin = loc
	var/list/departures = list()
	var/list/spots = list()
	var/list/starts = list()
	for(var/obj/overmap/visitable/ship/visitor in src)
		var/datum/shuttle/autodock/overmap/craft
		var/obj/shuttle_landmark/flight
		if(istype(visitor, /obj/overmap/visitable/ship/landable))
			var/obj/overmap/visitable/ship/landable/ship = visitor
			craft = SSshuttle.shuttles[ship.shuttle]
			flight = ship.landmark
		else if(istype(visitor, /obj/overmap/visitable/ship/demeter))
			var/obj/overmap/visitable/ship/demeter/ship = visitor
			craft = ship.hull
			flight = ship.hull?.orbit
		if(!istype(craft) || !exterior_berth(craft.current_location))
			continue
		var/obj/shuttle_landmark/start = craft.current_location
		var/turf/spot = craft.separation_spot(flight)
		if(!spot)
			return FALSE
		departures[craft] = flight
		spots[craft] = spot
		starts[craft] = start

	// A search may have yielded. Check the full group before moving anyone.
	for(var/datum/shuttle/autodock/overmap/craft in departures)
		if(!craft.ready_to_separate(src, starts[craft], departures[craft], spots[craft]))
			return FALSE
	if(check_only)
		return TRUE
	var/moved = FALSE
	for(var/datum/shuttle/autodock/overmap/craft in departures)
		if(moved)
			sleep(world.tick_lag)
		if(QDELETED(src) || separation_owner != operation || loc != origin || (pending_step && (halted || interdicted_until)))
			return FALSE
		var/obj/shuttle_landmark/flight = departures[craft]
		var/turf/spot = spots[craft]
		if(moved && !craft.ready_to_separate(src, starts[craft], flight, spot))
			return FALSE
		var/turf/previous = get_turf(flight)
		if(previous != spot)
			flight.forceMove(spot)
		if(get_turf(flight) != spot || !craft.separate_from_host(flight))
			if(previous != spot)
				flight.forceMove(previous)
			return FALSE
		if(previous != spot)
			flight.finish_relocation()
		moved = TRUE
	if(moved && istype(operation, /datum/shuttle))
		sleep(world.tick_lag)
	return separation_owner == operation && loc == origin

/datum/shuttle/autodock/overmap/proc/ready_to_separate(obj/overmap/visitable/ship/host, obj/shuttle_landmark/start, obj/shuttle_landmark/flight, turf/spot)
	if(QDELETED(start) || current_location != start || flight_ship?.loc != host || !host.exterior_berth(start) || start.cannot_depart(src))
		return FALSE
	return !QDELETED(flight) && spot && map_sectors["[spot.z]"] == flight_ship && flight.is_valid(src, spot)

/datum/shuttle/autodock/overmap/demeter/ready_to_separate()
	return lift && lift.moving_status == SHUTTLE_IDLE && lift.process_state == IDLE_STATE && ..()

/datum/shuttle/autodock/overmap/proc/separation_spot(obj/shuttle_landmark/flight)
	if(QDELETED(flight) || flight == current_location || current_location.cannot_depart(src))
		return
	if(flight.is_valid(src))
		return get_turf(flight)
	var/turf/spot = find_space_berth(flight_ship, flight = flight, prefer_center = istype(flight, /obj/shuttle_landmark/ship))
	if(spot && !QDELETED(flight) && flight.is_valid(src, spot))
		return spot

/datum/shuttle/autodock/overmap/proc/separate_from_host(obj/shuttle_landmark/flight)
	if(can_cancel())
		cancel_launch(null)
	set_destination(null)
	if(!attempt_move(flight))
		return FALSE
	active_docking_controller = flight.docking_controller
	update_docking_target(flight)
	process_state = IDLE_STATE
	in_use = null
	return TRUE

/datum/shuttle/autodock/overmap/demeter/separate_from_host(obj/shuttle_landmark/flight)
	if(moving_status == SHUTTLE_WARMUP)
		abort_flight("The other vessel is moving away.")
	if(!attempt_move(flight))
		return FALSE
	QDEL_NULL(berth)
	return TRUE
