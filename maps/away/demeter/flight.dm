#define DEMETER_REQUIRED_ENGINES 4
#define DEMETER_FLIGHT_BURNS 10

/obj/overmap/visitable/ship/demeter
	var/datum/shuttle/autodock/overmap/demeter/hull

/obj/overmap/visitable/ship/demeter/populate_sector_objects()
	hull = SSshuttle.shuttles[name]
	if(hull)
		hull.vessel = src
		hull.flight_ship = src
	..()

/obj/overmap/visitable/ship/demeter/check_ownership(obj/object)
	if(hull)
		return (get_area(object) in hull.shuttle_area)
	return ..()

/obj/overmap/visitable/ship/demeter/gunnery_areas()
	if(!hull)
		return ..()
	return hull.current_location == hull.orbit ? hull.shuttle_area : list()

/obj/overmap/visitable/ship/demeter/get_waypoints(shuttle_name)
	if(hull && (hull.moving_status != SHUTTLE_IDLE || hull.current_location != hull.orbit))
		return list()
	return ..()

/obj/overmap/visitable/ship/demeter/visitor_level(two_decks)
	if(hull && hull.moving_status == SHUTTLE_IDLE && hull.current_location == hull.orbit && ..())
		return hull.orbit.z - 1

/obj/overmap/visitable/ship/demeter/can_burn()
	if(hull && (hull.moving_status != SHUTTLE_IDLE || hull.current_location != hull.orbit))
		return FALSE
	return ..()

/obj/overmap/visitable/ship/demeter/unhalt()
	if(!hull || hull.current_location == hull.orbit)
		return ..()

/obj/overmap/visitable/ship/demeter/get_landed_info()
	if(hull && hull.current_location != hull.orbit)
		if(hull.berth)
			return "Alongside [loc]. Stop the cargo lift before departure."
		return "Landed on [loc]. Stop the cargo lift before takeoff."
	return "Disengage autopilot and stop at a planet, an away site or the Dauntless."

/datum/shuttle/autodock/overmap/demeter
	var/obj/overmap/visitable/ship/demeter/vessel
	var/obj/shuttle_landmark/demeter/start/orbit
	var/obj/shuttle_landmark/demeter/start/berth/berth
	var/datum/shuttle/autodock/ferry/lift/lift
	var/flight_number = 0
	var/deadline

/datum/shuttle/autodock/overmap/demeter/New()
	..()
	orbit = current_location
	lift = SSshuttle.shuttles["Cargo Lift"]

// Only the bridge helm may move both decks.
/datum/shuttle/autodock/overmap/demeter/can_go()
	return FALSE

/datum/shuttle/autodock/overmap/demeter/get_possible_destinations(search_space = TRUE, list/deferred_docks, obj/shuttle_landmark/selected, docks_only = FALSE)
	return list()

/datum/shuttle/autodock/overmap/demeter/proc/navigation_ready()
	var/obj/overmap/visitable/ship/host = vessel?.loc
	if((istype(host) && host.separating) || !vessel || vessel.separating || vessel.pending_step || SSshuttle.overmap_halted || vessel.interdicted_until || !vessel.is_still())
		return FALSE
	if(current_location != orbit)
		return TRUE
	if(!vessel.in_open_space())
		return FALSE
	for(var/obj/machinery/computer/ship/helm/H in vessel.consoles)
		if(H.linked == vessel && H.autopilot)
			return FALSE
	return TRUE

/datum/shuttle/autodock/overmap/demeter/proc/flight_planet()
	RETURN_TYPE(/obj/overmap/visitable/sector/exoplanet)
	if(!navigation_ready())
		return
	if(current_location != orbit)
		var/obj/overmap/visitable/sector/exoplanet/landed = vessel.loc
		if(istype(landed) && landed.demeter_pad == current_location)
			return landed
		return
	var/obj/overmap/visitable/sector/exoplanet/planet = locate() in vessel.loc
	if(planet?.planetary_area?.base_turf && length(planet.map_z))
		return planet

/datum/shuttle/autodock/overmap/demeter/proc/flight_problem(check_visitors = TRUE)
	if(!lift || lift.moving_status != SHUTTLE_IDLE || lift.process_state != IDLE_STATE)
		return "Wait for the cargo lift to stop."
	if(check_visitors && !vessel.release_escorts(TRUE))
		return "A vessel alongside cannot clear the hull safely."
	for(var/key in SSshuttle.shuttles)
		var/datum/shuttle/other = SSshuttle.shuttles[key]
		if(other == src || other == lift)
			continue
		if(other.current_location?.z in vessel.map_z)
			if(vessel.exterior_berth(other.current_location))
				continue
			return "A visiting craft is still alongside."
		var/datum/shuttle/autodock/incoming = other
		if(istype(incoming) && incoming.process_state != IDLE_STATE && (incoming.next_location?.z in vessel.map_z))
			return "A visiting craft is approaching."
	if(!engines_ready())
		return "Bring at least [DEMETER_REQUIRED_ENGINES] ion engines to full power."

/datum/shuttle/autodock/overmap/demeter/proc/engines_ready(fire = FALSE)
	var/powered = 0
	for(var/datum/ship_engine/ion/engine in vessel.engines)
		var/obj/machinery/ion_engine/nozzle = engine.thruster
		if(QDELETED(nozzle) || !vessel.check_ownership(nozzle) || engine.get_thrust() < nozzle.generated_thrust)
			continue
		if(nozzle.can_use_power_oneoff(nozzle.burn_cost * DEMETER_FLIGHT_BURNS) > 0)
			continue
		if(fire)
			var/thrust = 0
			for(var/i = 1 to DEMETER_FLIGHT_BURNS)
				thrust += engine.burn()
			if(thrust < nozzle.generated_thrust * DEMETER_FLIGHT_BURNS)
				continue
		powered++
	return powered >= DEMETER_REQUIRED_ENGINES

/datum/shuttle/autodock/overmap/demeter/proc/announce(message, cue)
	priority_announcement.Announce(message, "Demeter flight control", cue, zlevels = GetConnectedZlevels(current_location.z), recipient_areas = shuttle_area)

/datum/shuttle/autodock/overmap/demeter/proc/abort_flight(reason)
	if(moving_status != SHUTTLE_WARMUP)
		return
	vessel.cancel_separation(src)
	moving_status = SHUTTLE_IDLE
	deadline = null
	if(berth && berth != current_location)
		QDEL_NULL(berth)
	announce("Manoeuvre cancelled. [reason]", 'sound/machines/twobeep.ogg')

/datum/shuttle/autodock/overmap/demeter/proc/flight_authorized(obj/machinery/computer/ship/helm/H, mob/pilot, obj/overmap/visitable/site)
	if(QDELETED(H) || QDELETED(pilot) || !H.demeter_access(pilot, src) || QDELETED(site))
		return FALSE
	if(istype(site, /obj/overmap/visitable/sector/exoplanet))
		return flight_planet() == site
	if(!navigation_ready())
		return FALSE
	if(current_location != orbit)
		return berth == current_location && site == vessel.loc && map_sectors["[berth.z]"] == site
	if(site.loc != vessel.loc)
		return FALSE
	var/obj/overmap/visitable/ship/torch/home = site
	if(istype(home))
		return home.berths_open() && vessel.detects_ship(home)
	if(istype(site, /obj/overmap/visitable/ship))
		return can_approach_ship(site)
	var/obj/overmap/visitable/sector/away = site
	return istype(away) && away.berth_level && away.allows_space_berths()

/datum/shuttle/autodock/overmap/demeter/proc/begin_flight(obj/machinery/computer/ship/helm/H, mob/pilot, obj/overmap/visitable/site, turf/approach)
	set waitfor = FALSE
	if(moving_status != SHUTTLE_IDLE || !flight_authorized(H, pilot, site))
		return
	var/obj/overmap/visitable/sector/exoplanet/planet = site
	var/planetary = istype(planet)
	var/landing = current_location == orbit
	if(landing && !planetary)
		if(!approach || !HasBelow(approach.z) || map_sectors["[approach.z]"] != site || map_sectors["[approach.z - 1]"] != site)
			return
		var/obj/overmap/visitable/sector/away = site
		if(istype(away) && approach.z != away.berth_level + 1)
			return
	var/problem = flight_problem()
	if(moving_status != SHUTTLE_IDLE || !flight_authorized(H, pilot, site))
		return
	if(problem)
		to_chat(pilot, SPAN_WARNING(problem))
		return
	var/sequence = ++flight_number
	moving_status = SHUTTLE_WARMUP
	if(H.current_operator)
		H.set_operator(null, TRUE)
	var/operation = landing ? "Landing on [site]" : "Taking off from [site]"
	if(!planetary)
		operation = landing ? "Docking alongside [site]" : "Departing [site]"
	log_and_message_admins("ordered a Demeter manoeuvre. [operation].", pilot)
	var/obj/shuttle_landmark/destination = orbit
	if(landing && !planetary)
		berth = new(approach)
		destination = berth
	else if(landing)
		if(!planet.demeter_pad)
			announce("Surveying the landing ground on [planet]. Anyone can use the helm to abort.", 'sound/machines/twobeep.ogg')
		destination = planet.prepare_demeter_region()
	if(sequence != flight_number || moving_status != SHUTTLE_WARMUP)
		return
	if(!flight_authorized(H, pilot, site))
		abort_flight("Helm or navigation checks failed.")
		return
	problem = destination_problem(destination)
	if(problem)
		abort_flight(problem)
		return
	deadline = world.time + warmup_time SECONDS
	vessel.record_helmsman(pilot)
	if(landing && !planetary)
		report_traffic(destination, FALSE)
	announce("[operation] in [warmup_time] seconds. Stand clear of the hull. Anyone can use the helm to abort.", 'sound/machines/twobeep.ogg')
	sleep(warmup_time SECONDS)
	if(sequence != flight_number || moving_status != SHUTTLE_WARMUP)
		return
	if(!flight_authorized(H, pilot, site))
		abort_flight("Helm or navigation checks failed.")
		return
	problem = flight_problem(FALSE)
	if(!problem)
		problem = destination_problem(destination)
	if(!problem && length(vessel.contents))
		var/cleared = vessel.release_escorts(operation = src)
		if(sequence != flight_number || moving_status != SHUTTLE_WARMUP)
			return
		if(!cleared || !flight_authorized(H, pilot, site))
			abort_flight("Helm or navigation checks failed.")
			return
		problem = flight_problem(FALSE)
		if(!problem)
			problem = destination_problem(destination)
	if(problem)
		abort_flight(problem)
		return
	moving_status = SHUTTLE_INTRANSIT
	deadline = null
	var/success = engines_ready(TRUE) && attempt_move(destination)
	moving_status = SHUTTLE_IDLE
	if(berth && berth != current_location)
		QDEL_NULL(berth)
	if(success)
		if(!planetary)
			announce(landing ? "The Demeter is alongside [site]." : "The Demeter has cleared [site].", 'sound/machines/twobeep.ogg')
		else
			announce(landing ? "The Demeter has landed on [planet]." : "The Demeter has cleared [planet].", landing ? sound_landing : sound_takeoff)
		if(planetary && landing && !planet.demeter_surface)
			GLOB.using_map.player_levels |= list(destination.z - 1, destination.z)
			planet.connect_surface(destination.z - 1, EAST)
	else
		announce("Manoeuvre failed. Check the engines and the destination.", 'sound/machines/warning-buzzer.ogg')

/obj/shuttle_landmark/demeter/start/berth
	name = "Demeter berth"
	flags = SLANDMARK_FLAG_AUTOSET | SLANDMARK_FLAG_ZERO_G
	var/list/views = list()

/obj/shuttle_landmark/demeter/start/berth/Initialize()
	landmark_tag = "demeter_berth_[z]"
	reserve_space(SSshuttle.shuttles["The Demeter"])
	return ..()

// Show activity below the windows without opening the lower deck's roof.
/obj/shuttle_landmark/demeter/start/berth/proc/open_views(list/areas)
	var/left = x
	var/right = x
	var/bottom = y
	var/top = y
	for(var/area/A in areas)
		for(var/turf/T in A)
			left = min(left, T.x)
			right = max(right, T.x)
			bottom = min(bottom, T.y)
			top = max(top, T.y)
	var/edge = TRANSITIONEDGE + 1
	var/turf/sw = locate(max(edge, left - 8), max(edge, bottom - 8), z)
	var/turf/ne = locate(min(world.maxx - edge, right + 8), min(world.maxy - edge, top + 8), z)
	for(var/turf/space/T in block(sw, ne))
		if(T.type != /turf/space || T.z_flags || !isspace(T.loc))
			continue
		var/turf/under = GetBelow(T)
		if(under?.type != /turf/space || !isspace(under.loc))
			continue
		views[T] = T.appearance
		T.enable_zmimic(ZM_MIMIC_OVERWRITE | ZM_MIMIC_NO_AO)

/obj/shuttle_landmark/demeter/start/berth/Destroy()
	for(var/turf/space/T in views)
		if(T.type == /turf/space && T.disable_zmimic())
			T.z_flags = initial(T.z_flags)
			T.appearance = views[T]
	views.Cut()
	if(SSshuttle.registered_shuttle_landmarks[landmark_tag] == src)
		SSshuttle.registered_shuttle_landmarks -= landmark_tag
	return ..()

/obj/shuttle_landmark/demeter/start/is_valid(datum/shuttle/shuttle, turf/anchor)
	var/datum/shuttle/autodock/overmap/demeter/ship = shuttle
	return istype(ship) && !ship.destination_problem(src, anchor)

// Check both decks against the same translation used for the move, including the lift.
/datum/shuttle/autodock/overmap/demeter/proc/destination_problem(obj/shuttle_landmark/destination, turf/anchor)
	if(QDELETED(destination) || destination == current_location || !HasBelow(destination.z) || !destination.base_area)
		return "The berth is unavailable."
	if(destination == berth && !destination.reserved_space)
		return "Another vessel has claimed this berth."
	var/turf/origin = get_turf(current_location)
	var/turf/arrival = anchor ? anchor : get_turf(destination)
	for(var/area/A in shuttle_area)
		var/list/targets = get_turf_translation(origin, arrival, A.contents)
		for(var/turf/source in targets)
			var/turf/T = targets[source]
			if(!T)
				return "The hull extends beyond the berth."
			var/clear = destination == orbit ? (isspaceturf(T) || isopenspace(T)) : T.type == get_base_turf(T.z)
			if(destination == berth)
				clear = T.type == /turf/space && isspace(T.loc) && T.x > TRANSITIONEDGE && T.y > TRANSITIONEDGE && T.x <= world.maxx - TRANSITIONEDGE && T.y <= world.maxy - TRANSITIONEDGE
			if(T.loc != destination.base_area || T.density || !clear)
				return "Obstruction on the [T.z == arrival.z ? "upper" : "lower"] deck at ([T.x], [T.y])."
			if(destination == berth)
				if(space_berth_obstructed(T, berth))
					return "The space berth is obstructed at ([T.x], [T.y])."
				continue
			for(var/atom/movable/obstacle in T)
				if(obstacle.simulated && !istype(obstacle, /obj/decal) && !isobserver(obstacle))
					return "Obstruction on the [T.z == arrival.z ? "upper" : "lower"] deck at ([T.x], [T.y])."

/datum/shuttle/autodock/overmap/demeter/shuttle_moved(obj/shuttle_landmark/destination, list/turf_translation)
	var/list/anchors = list()
	var/list/breaches = list()
	for(var/turf/T in turf_translation)
		if(isspaceturf(T) || istype(T, /turf/simulated/open/planetary) || istype(T, /turf/simulated/floor/exoplanet))
			breaches += turf_translation[T]
		for(var/mob/observer/infestation/selector in T)
			var/turf/new_deck = turf_translation[T]
			selector.start_z = new_deck.z
		for(var/obj/O in T)
			if(istype(O, /obj/submap_landmark/spawnpoint) || istype(O, /obj/landmark/genestealer) || istype(O, /obj/shuttle_landmark/lift))
				anchors[O] = turf_translation[T]
	..()
	vessel.gunnery_lanes = null
	var/obj/overmap/visitable/sector = map_sectors["[destination.z]"]
	for(var/obj/anchor in anchors)
		anchor.forceMove(anchors[anchor])
		// Lift stops belong to the ferry, never to the list of public docking sites.
		if(istype(anchor, /obj/shuttle_landmark/lift))
			sector.remove_landmark(anchor)
	for(var/datum/submap/demeter/site in SSmapping.submaps)
		site.associated_z = destination.z

	// ChangeTurf can turn vacuum above solid ground into ordinary open space.
	for(var/turf/target in breaches)
		if(destination == orbit)
			target.ChangeTurf(/turf/space, queue_icons = TRUE)
		else
			target.ChangeTurf(get_base_turf(target.z), queue_icons = TRUE)
	if(destination == orbit)
		vessel.forceMove(get_turf(vessel))
		vessel.unhalt()
	else
		vessel.halt()
		vessel.forceMove(sector)
		if(destination == berth)
			berth.open_views(shuttle_area)
	recheck_vox_calls()

/datum/shuttle/autodock/ferry/lift/can_launch()
	var/datum/shuttle/autodock/overmap/demeter/ship = SSshuttle.shuttles["The Demeter"]
	if(ship && ship.moving_status != SHUTTLE_IDLE)
		return FALSE
	var/obj/overmap/visitable/ship/host = ship?.vessel?.loc
	var/obj/overmap/visitable/ship/torch/home = host
	if(istype(host) && ship.lift == src && (host.pending_step || host.separating || (istype(home) && home.landing)))
		return FALSE
	return ..()

/obj/machinery/computer/ship/helm/proc/demeter_hull()
	RETURN_TYPE(/datum/shuttle/autodock/overmap/demeter)
	var/obj/overmap/visitable/ship/demeter/ship = linked
	if(istype(ship) && istype(get_area(src), /area/ship/scrap/command/bridge) && ship.check_ownership(src))
		return ship.hull

/obj/machinery/computer/ship/helm/proc/demeter_access(mob/user, datum/shuttle/autodock/overmap/demeter/ship)
	return isliving(user) && !user.blinded && demeter_hull() == ship && Adjacent(user) && allowed(user) && CanUseTopic(user) == STATUS_INTERACTIVE

/obj/machinery/computer/ship/helm/proc/abort_demeter_flight(mob/user)
	var/datum/shuttle/autodock/overmap/demeter/ship = demeter_hull()
	if(!ship || ship.moving_status != SHUTTLE_WARMUP || !isliving(user) || !Adjacent(user) || user.incapacitated())
		return FALSE
	add_fingerprint(user)
	log_and_message_admins("aborted the Demeter's manoeuvre.", user)
	ship.abort_flight("[user] countermanded the order.")
	return TRUE

/obj/machinery/computer/ship/helm/proc/demeter_flight(mob/user, state, command)
	var/datum/shuttle/autodock/overmap/demeter/ship = demeter_hull()
	if(!ship || !demeter_access(user, ship))
		return
	if(command == "abort")
		abort_demeter_flight(user)
		return
	var/landing = ship.current_location == ship.orbit
	if(ship.moving_status != SHUTTLE_IDLE || (current_operator && current_operator != user))
		return
	var/space = command == "dock" || command == "depart"
	if(command != (landing ? (space ? "dock" : "land") : (ship.berth ? "depart" : "takeoff")) || !ship.navigation_ready())
		return
	var/sequence = ship.flight_number
	var/datum/console_prompt/prompt = new(src, user, state)
	var/obj/overmap/visitable/site
	var/turf/approach
	var/deck_pair
	if(space && landing)
		var/list/options = list()
		var/obj/overmap/visitable/ship/torch/home = locate() in ship.vessel.loc
		if(home?.berths_open() && ship.vessel.detects_ship(home))
			options += home
		for(var/obj/overmap/visitable/ship/host in ship.vessel.loc)
			if(ship.can_approach_ship(host))
				var/turf/berth = ship.find_space_berth(host, prefer_center = TRUE)
				if(berth)
					options[host] = berth
		for(var/obj/overmap/visitable/sector/candidate in ship.vessel.loc)
			if(!candidate.berth_level)
				continue
			var/turf/T = ship.find_space_berth(candidate)
			if(T)
				options[candidate] = T
		if(!length(options))
			to_chat(user, SPAN_WARNING("No clear two-deck berth at this position."))
			return
		site = options[1]
		if(length(options) > 1)
			site = input(user, "Select a destination.", "Demeter flight control") as null|anything in options
			if(!site)
				return
		if(site == home)
			var/list/decks = home.berth_decks(ship)
			deck_pair = input(user, "Where should the Demeter draw alongside?", "Dauntless") as null|anything in decks
			if(!deck_pair || !prompt.valid() || sequence != ship.flight_number || !ship.flight_authorized(src, user, site))
				return
			approach = home.choose_approach(user, ship, decks[deck_pair], prompt)
			if(!approach)
				return
		else
			approach = options[site]
	else
		site = space ? ship.vessel.loc : ship.flight_planet()
	if(!site || !prompt.valid() || ship.flight_number != sequence || !ship.flight_authorized(src, user, site))
		return
	var/action = landing ? "Land on [site]" : "Take off from [site]"
	if(space)
		action = landing ? "Dock in open space alongside [site] at ([approach.x], [approach.y])" : "Depart [site]"
		if(deck_pair)
			action += " ([deck_pair])"
	if(alert(user, "[action]? Both decks will move. At least [DEMETER_REQUIRED_ENGINES] ion engines must be at full power for [DEMETER_FLIGHT_BURNS] burns. Stay at the helm until the manoeuvre is complete.", "Demeter flight control", "Cancel", "Proceed") != "Proceed")
		return
	if(prompt.valid() && ship.flight_number == sequence && (!current_operator || current_operator == user))
		ship.begin_flight(src, user, site, approach)

#undef DEMETER_REQUIRED_ENGINES
#undef DEMETER_FLIGHT_BURNS
