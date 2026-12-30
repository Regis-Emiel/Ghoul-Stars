// These come with shuttle functionality. Need to be assigned a (unique) shuttle datum name.
// Mapping location doesn't matter, so long as on a map loaded at the same time as the shuttle areas.
// Multiz shuttles currently not supported. Non-autodock shuttles currently not supported.

/obj/overmap/visitable/ship/landable
	var/shuttle                                         // Name of associated shuttle. Must be autodock.
	var/obj/shuttle_landmark/ship/landmark       // Record our open space landmark for easy reference.
	var/multiz = 0										// Index of multi-z levels, starts at 0
	var/status = SHIP_STATUS_LANDED
	icon_state = "shuttle"
	moving_state = "shuttle_moving"

/obj/overmap/visitable/ship/landable/Destroy()
	GLOB.shuttle_moved_event.unregister(SSshuttle.shuttles[shuttle], src)
	return ..()

/obj/overmap/visitable/ship/landable/can_burn()
	if(status != SHIP_STATUS_OVERMAP)
		return 0
	return ..()

/obj/overmap/visitable/ship/landable/burn()
	if(status != SHIP_STATUS_OVERMAP)
		return 0
	return ..()

/obj/overmap/visitable/ship/landable/check_ownership(obj/object)
	var/datum/shuttle/shuttle_datum = SSshuttle.shuttles[shuttle]
	if(!shuttle_datum)
		return
	var/list/areas = shuttle_datum.find_childfree_areas()
	if(get_area(object) in areas)
		return 1

// We autobuild our z levels.
/obj/overmap/visitable/ship/landable/find_z_levels()
	for(var/i = 0 to multiz)
		INCREMENT_WORLD_Z_SIZE
		map_z += world.maxz

	var/turf/center_loc = locate(round(world.maxx/2), round(world.maxy/2), world.maxz)
	landmark = new (center_loc, shuttle)
	add_landmark(landmark, shuttle)

	var/visitor_dir = fore_dir
	for(var/landmark_name in list("FORE", "PORT", "AFT", "STARBOARD"))
		var/turf/visitor_turf = get_ranged_target_turf(center_loc, visitor_dir, round(min(world.maxx/4, world.maxy/4)))
		var/obj/shuttle_landmark/visiting_shuttle/visitor_landmark = new (visitor_turf, landmark, landmark_name)
		add_landmark(visitor_landmark)
		visitor_dir = turn(visitor_dir, 90)

	if(multiz)
		new /obj/landmark/map_data(center_loc, (multiz + 1))

/obj/overmap/visitable/ship/landable/get_areas()
	var/datum/shuttle/shuttle_datum = SSshuttle.shuttles[shuttle]
	if(!shuttle_datum)
		return list()
	return shuttle_datum.find_childfree_areas()

/obj/overmap/visitable/ship/landable/populate_sector_objects()
	..()
	var/datum/shuttle/shuttle_datum = SSshuttle.shuttles[shuttle]
	var/datum/shuttle/autodock/overmap/craft = shuttle_datum
	if(istype(craft))
		craft.flight_ship = src
	GLOB.shuttle_moved_event.register(shuttle_datum, src, PROC_REF(on_shuttle_jump))
	on_landing(landmark, shuttle_datum.current_location) // We "land" at round start to properly place ourselves on the overmap.

// Visitors use the host's actual flight levels. Never borrow an adjacent map.
/obj/overmap/visitable/ship/proc/visitor_level(two_decks)
	if(!in_open_space() || pending_step || separating || hide_from_reports || (sector_flags & OVERMAP_SECTOR_BASE))
		return
	for(var/level in map_z)
		if(map_sectors["[level]"] != src)
			continue
		if(!two_decks || (HasAbove(level) && map_sectors["[level + 1]"] == src))
			return level

/obj/overmap/visitable/ship/landable/visitor_level(two_decks)
	var/datum/shuttle/autodock/overmap/craft = SSshuttle.shuttles[shuttle]
	if(!istype(craft) || !craft.can_pick_destination() || !..())
		return
	var/level = landmark.z - two_decks
	if(map_sectors["[level]"] == src && (!two_decks || HasAbove(level)))
		return level

/obj/shuttle_landmark/space_berth/vessel
	flags = SLANDMARK_FLAG_AUTOSET | SLANDMARK_FLAG_ZERO_G

/obj/shuttle_landmark/space_berth/vessel/is_valid(datum/shuttle/shuttle)
	var/obj/overmap/visitable/ship/host = site
	return istype(host) && host != owner.flight_ship && host.visitor_level(FALSE) == z && ..()

/obj/shuttle_landmark/ship
	name = "Open Space"
	landmark_tag = "ship"
	flags = SLANDMARK_FLAG_AUTOSET | SLANDMARK_FLAG_ZERO_G
	var/shuttle_name
	var/docking_locked_until = 0
	var/list/visitors // landmark -> visiting shuttle stationed there

/obj/shuttle_landmark/ship/Initialize(mapload, shuttle_name)
	landmark_tag += "_[shuttle_name]"
	src.shuttle_name = shuttle_name
	. = ..()

/obj/shuttle_landmark/ship/Destroy()
	var/obj/overmap/visitable/ship/landable/ship = map_sectors["[z]"]
	if(istype(ship) && ship.landmark == src)
		ship.landmark = null
	. = ..()

/obj/shuttle_landmark/ship/proc/docking_seconds()
	return max(0, ceil((docking_locked_until - world.time) / (1 SECOND)))

/obj/shuttle_landmark/ship/is_valid(datum/shuttle/shuttle, turf/anchor)
	if(shuttle.name != shuttle_name || !..())
		return FALSE
	if(!anchor)
		anchor = get_turf(src)
	var/turf/start = get_turf(shuttle.current_location)
	for(var/area/A in shuttle.shuttle_area)
		for(var/turf/T in A)
			var/turf/target = locate(anchor.x + T.x - start.x, anchor.y + T.y - start.y, anchor.z + T.z - start.z)
			if(!target || (!isspaceturf(target) && !isopenspace(target)))
				return FALSE
			for(var/atom/movable/obstacle in target)
				if(obstacle.simulated && !isobserver(obstacle))
					return FALSE
	return TRUE

/obj/shuttle_landmark/ship/cannot_depart(datum/shuttle/shuttle)
	if(docking_seconds())
		return "Interdicted. Docking available in [docking_seconds()] seconds."
	if(LAZYLEN(visitors))
		return "Grappled by other shuttle; cannot manouver."

// Commit marker changes only after the hull has moved successfully.
/obj/shuttle_landmark/proc/finish_relocation()
	SetName("[initial(name)] ([x],[y])")

/obj/shuttle_landmark/ship/finish_relocation()
	..()
	var/obj/overmap/visitable/ship/landable/host = map_sectors["[z]"]
	if(!istype(host) || host.landmark != src)
		return
	for(var/obj/shuttle_landmark/visiting_shuttle/point in host.generic_waypoints)
		if(point.core_landmark == src)
			point.reposition()

/obj/shuttle_landmark/visiting_shuttle
	flags = SLANDMARK_FLAG_AUTOSET | SLANDMARK_FLAG_ZERO_G
	var/obj/shuttle_landmark/ship/core_landmark
	var/grapple_side
	var/grapple_direction

/obj/shuttle_landmark/visiting_shuttle/Initialize(mapload, obj/shuttle_landmark/ship/master, _name)
	core_landmark = master
	grapple_side = _name
	grapple_direction = get_dir(master, src)
	SetName(_name)
	landmark_tag = master.shuttle_name + _name
	GLOB.destroyed_event.register(master, src, TYPE_PROC_REF(/datum, qdel_self))
	. = ..()

/obj/shuttle_landmark/visiting_shuttle/proc/reposition()
	var/distance = round(min(world.maxx/4, world.maxy/4))
	var/turf/spot = get_ranged_target_turf(core_landmark, grapple_direction, distance)
	var/turf/approach
	while(spot && get_dist(spot, core_landmark) > LANDING_ZONE_RADIUS)
		if(clear_tile(spot))
			// Prefer room for a large visitor. Each arrival still checks its own footprint.
			if(min(spot.x - 1, spot.y - 1, world.maxx - spot.x, world.maxy - spot.y) >= TRANSITIONEDGE + LANDING_ZONE_RADIUS)
				approach = spot
				break
			if(!approach)
				approach = spot
		spot = get_step(spot, get_dir(spot, core_landmark))
	// Park unavailable points at the core so the old approaches cannot be used.
	forceMove(approach ? approach : get_turf(core_landmark))
	SetName("[grapple_side] ([x],[y])")

/obj/shuttle_landmark/visiting_shuttle/clear_tile(turf/T)
	if(!T || T.x <= TRANSITIONEDGE || T.y <= TRANSITIONEDGE || T.x > world.maxx - TRANSITIONEDGE || T.y > world.maxy - TRANSITIONEDGE)
		return FALSE
	return ..()

/obj/shuttle_landmark/visiting_shuttle/Destroy()
	GLOB.destroyed_event.unregister(core_landmark, src)
	LAZYREMOVE(core_landmark.visitors, src)
	core_landmark = null
	. = ..()

/obj/shuttle_landmark/visiting_shuttle/is_valid(datum/shuttle/shuttle)
	var/datum/shuttle/boss_shuttle = SSshuttle.shuttles[core_landmark.shuttle_name]
	var/obj/overmap/visitable/ship/host = map_sectors["[z]"]
	if(loc == core_landmark.loc || !clear_tile(get_turf(src)))
		return FALSE
	if((istype(host) && (host.separating || host.pending_step)) || !boss_shuttle || shuttle == boss_shuttle || shuttle.current_location == src || boss_shuttle.current_location != core_landmark)
		return FALSE
	return clear_exterior(shuttle)

/obj/shuttle_landmark/visiting_shuttle/shuttle_arrived(datum/shuttle/shuttle)
	LAZYSET(core_landmark.visitors, src, shuttle)
	GLOB.shuttle_moved_event.register(shuttle, src, PROC_REF(shuttle_left))

/obj/shuttle_landmark/visiting_shuttle/proc/shuttle_left(datum/shuttle/shuttle, obj/shuttle_landmark/old_landmark, obj/shuttle_landmark/new_landmark)
	if(old_landmark == src)
		GLOB.shuttle_moved_event.unregister(shuttle, src)
		LAZYREMOVE(core_landmark.visitors, src)

/obj/overmap/visitable/ship/landable/proc/on_shuttle_jump(datum/shuttle/given_shuttle, obj/shuttle_landmark/from, obj/shuttle_landmark/into)
	if(given_shuttle != SSshuttle.shuttles[shuttle])
		return
	gunnery_lanes = null
	var/datum/shuttle/autodock/auto = given_shuttle
	if(into == auto.landmark_transition)
		status = SHIP_STATUS_TRANSIT
		recheck_vox_calls()
		on_transit(from, into)
		return
	if(into == landmark)
		status = SHIP_STATUS_OVERMAP
		on_takeoff(from, into)
		return
	status = SHIP_STATUS_LANDED
	on_landing(from, into)

/obj/overmap/visitable/ship/landable/proc/on_transit(obj/shuttle_landmark/from, obj/shuttle_landmark/into)
	halt()

/obj/overmap/visitable/ship/landable/proc/on_landing(obj/shuttle_landmark/from, obj/shuttle_landmark/into)
	var/obj/overmap/visitable/target = map_sectors["[into.z]"]
	var/datum/shuttle/shuttle_datum = SSshuttle.shuttles[shuttle]
	if(into.landmark_tag == shuttle_datum.motherdock) // If our motherdock is a landable ship, it won't be found properly here so we need to find it manually.
		for(var/obj/overmap/visitable/ship/landable/landable in SSshuttle.ships)
			if(landable.shuttle == shuttle_datum.mothershuttle)
				target = landable
				break
	if(!target || target == src)
		return
	forceMove(target)
	halt()

/obj/overmap/visitable/ship/landable/proc/on_takeoff(obj/shuttle_landmark/from, obj/shuttle_landmark/into)
	if(!isturf(loc))
		forceMove(get_turf(loc))
	unhalt()

/obj/overmap/visitable/ship/landable/get_landed_info()
	switch(status)
		if(SHIP_STATUS_LANDED)
			var/obj/overmap/visitable/location = loc
			if(istype(loc, /obj/overmap/visitable/sector))
				return "Landed on \the [location.name]. Use secondary thrust to get clear before activating primary engines."
			if(istype(loc, /obj/overmap/visitable/ship))
				return "Docked with \the [location.name]. Use secondary thrust to get clear before activating primary engines."
			return "Docked with an unknown object."
		if(SHIP_STATUS_TRANSIT)
			return "Maneuvering under secondary thrust."
		if(SHIP_STATUS_OVERMAP)
			return "In open space."
