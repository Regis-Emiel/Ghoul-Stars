#define DEMETER_REGION_WIDTH 64

// The Dauntless keeps its own sector for the helm, ship systems and Vox.
GLOBAL_LIST_EMPTY(landing_planets)

/proc/planet_for_level(level)
	RETURN_TYPE(/obj/overmap/visitable/sector/exoplanet)
	var/obj/overmap/visitable/sector/exoplanet/planet = map_sectors["[level]"]
	if(istype(planet))
		return planet
	return GLOB.landing_planets["[level]"]

/obj/overmap/visitable/sector/exoplanet
	var/demeter_surface
	var/dauntless_surface
	// Keep the six ship decks at their mapped size during descent.
	var/const/dauntless_size = 200
	var/obj/shuttle_landmark/demeter_pad/demeter_pad
	var/building_pad = FALSE

/obj/overmap/visitable/sector/exoplanet/proc/surface_label(level)
	if(level == demeter_surface)
		return "Demeter landing site"
	if(level == dauntless_surface)
		return "Dauntless landing site"
	return level == map_z[1] ? "western surface" : "eastern surface"

/obj/overmap/visitable/sector/exoplanet/proc/surface_width(level)
	if(level && level == demeter_surface)
		return min(maxx, DEMETER_REGION_WIDTH)
	return GLOB.landing_planets["[level]"] == src ? dauntless_size : maxx

/obj/overmap/visitable/sector/exoplanet/proc/surface_height(level)
	return GLOB.landing_planets["[level]"] == src ? dauntless_size : maxy

// The outer edges wrap until a ship connects. The middle crossing stays open.
/obj/overmap/visitable/sector/exoplanet/proc/edge_level(level, side, row)
	if(side != EAST && side != WEST)
		return level
	if(level == demeter_surface)
		return side == WEST ? map_z[2] : null
	if(level == dauntless_surface)
		return side == EAST ? map_z[1] : null
	if(level == map_z[1])
		if(side == EAST || (!demeter_surface && !dauntless_surface))
			return map_z[2]
		if(row >= dauntless_size - TRANSITIONEDGE)
			return null
		return dauntless_surface
	if(level == map_z[2])
		if(side == WEST || (!demeter_surface && !dauntless_surface))
			return map_z[1]
		return demeter_surface
	return level

/obj/overmap/visitable/sector/exoplanet/proc/connect_surface(level, side)
	if(side == EAST)
		demeter_surface = level
	else
		dauntless_surface = level
	for(var/ground in map_z + list(level))
		var/width = surface_width(ground)
		var/height = surface_height(ground)
		for(var/i = 1 to width)
			if(i > TRANSITIONEDGE && i < width - TRANSITIONEDGE)
				continue
			for(var/j = 1 to height)
				var/turf/simulated/planet_edge/edge = locate(i, j, ground)
				if(istype(edge))
					edge.refresh_view(src)
			CHECK_TICK

/area/exoplanet/landing
	// The base turf is set per level so departure restores both soil and open air.
	base_turf = null

/turf/simulated/open/planetary/New()
	var/obj/overmap/visitable/sector/exoplanet/planet = planet_for_level(z)
	if(planet)
		initial_gas = planet.atmosphere ? planet.atmosphere.gas.Copy() : list()
		temperature = planet.atmosphere ? planet.atmosphere.temperature : T0C
	..()

/turf/simulated/planet_edge/sky

/obj/overmap/visitable/sector/exoplanet/proc/allows_ship_landing()
	return planetary_area?.base_turf && length(map_z) && !(locate(/datum/exoplanet_theme/mountains) in themes)

/obj/overmap/visitable/sector/exoplanet/proc/allows_demeter_landing()
	return allows_ship_landing() && !(locate(/datum/exoplanet_theme/ruined_city) in themes)

/obj/overmap/visitable/sector/exoplanet/proc/prepare_demeter_region()
	if(!allows_demeter_landing())
		return
	if(demeter_pad)
		return demeter_pad
	if(building_pad || maxx < 34 + 2*TRANSITIONEDGE || maxy < 60 + 2*TRANSITIONEDGE)
		return
	building_pad = TRUE
	INCREMENT_WORLD_Z_SIZE
	var/ground = world.maxz
	INCREMENT_WORLD_Z_SIZE
	var/sky = world.maxz
	new /obj/landmark/map_data(locate(1, 1, sky), 2)
	SSzcopy.calculate_zstack_limits()
	for(var/level in list(ground, sky))
		map_sectors["[level]"] = src
	// Keep every approach row, but limit the air zone rebuilt on each shuttle move.
	var/cx = round(min(maxx, DEMETER_REGION_WIDTH) / 2)
	var/cy = round(maxy / 2)
	var/area/exoplanet/landing/pad = new
	pad.name = planetary_area.name
	build_landing_level(ground, TRUE, pad, cx, cy)
	build_landing_level(sky, FALSE, pad, cx, cy)
	GLOB.using_map.sealed_levels |= list(ground, sky)
	// The Demeter's flight landmark is at the bow of the upper deck.
	demeter_pad = new(locate(cx, cy + 25, sky), pad)
	add_landmark(demeter_pad, "The Demeter")
	building_pad = FALSE
	return demeter_pad

/obj/overmap/visitable/sector/exoplanet/proc/can_land_dauntless(obj/overmap/visitable/ship/torch/ship)
	if(!ship || dauntless_surface || !allows_ship_landing() || length(ship.map_z) != 6 || maxx != world.maxx || maxy != world.maxy)
		return FALSE
	var/ground = min(arglist(ship.map_z))
	var/datum/ship_fire_lanes/hull = ship.gunnery_profile("Fifth")
	if(!hull || hull.level != ground)
		return FALSE
	for(var/level in ship.map_z)
		if(map_sectors["[level]"] != ship || GLOB.landing_planets["[level]"])
			return FALSE
	return TRUE

/obj/overmap/visitable/sector/exoplanet/proc/convert_dauntless_exterior(obj/overmap/visitable/ship/torch/ship)
	if(!can_land_dauntless(ship))
		return FALSE
	var/ground = min(arglist(ship.map_z))
	var/datum/ship_fire_lanes/hull = ship.gunnery_profile("Fifth")
	var/datum/dauntless_landing/order = ship.landing
	var/first_drive = ground + 6
	if(order)
		for(var/datum/ship_engine/ion/E in ship.engines)
			if(E.thruster && (E.thruster.z in ship.map_z))
				first_drive = min(first_drive, E.thruster.z)
		ship.landing_burn(order)
	for(var/level in ship.map_z)
		GLOB.landing_planets["[level]"] = src
	GLOB.using_map.sealed_levels |= ship.map_z

	// Build from the ground up. Open air above an unfinished deck copies vacuum.
	var/first_level = ground
	while(order?.burns_left && first_level < first_drive)
		build_landing_level(first_level, first_level == ground, hull = hull, order = order)
		first_level++
	while(order?.burns_left)
		if(world.time < order.next_burn)
			sleep(order.next_burn - world.time)
		ship.landing_burn(order)

	// Finish each strip through the roof before moving on. Start alongside the hull.
	var/list/exteriors = list()
	var/strip_width = 8
	var/list/strips = list()
	var/list/outer_strips = list()
	for(var/left = 1, left <= dauntless_size, left += strip_width)
		if(left <= hull.max_x + 12 && left + strip_width > hull.min_x - 12)
			strips += left
		else
			outer_strips += left
	for(var/left in (strips + outer_strips))
		var/right = min(dauntless_size, left + strip_width - 1)
		for(var/level = first_level to ground + 5)
			exteriors["[level]"] = build_landing_level(level, level == ground, hull = hull, order = order,
				exterior = exteriors["[level]"], first_x = left, last_x = right)
	if(order)
		order.plant_sites += order.distant_plants
		order.distant_plants.Cut()
	order?.end_entry()
	for(var/mob/listener in GLOB.player_list)
		var/level = get_z(listener)
		if(level in ship.map_z)
			listener.playsound_local(null, 'sound/effects/dauntless_landing.ogg', 65)
		else if(planet_for_level(level) == src)
			listener.playsound_local(null, 'sound/effects/dauntless_landing.ogg', 45)
	connect_surface(ground, WEST)
	return TRUE

/obj/overmap/visitable/sector/exoplanet/proc/build_landing_level(level, ground, area/exoplanet/landing/pad, cx, cy, datum/ship_fire_lanes/hull, datum/dauntless_landing/order, area/exoplanet/landing/exterior, first_x = 1, last_x)
	var/replacement = ground ? planetary_area.base_turf : /turf/simulated/open/planetary
	if(!exterior)
		GLOB.using_map.area_purity_test_exempt_areas |= /area/exoplanet/landing
		exterior = new
		exterior.name = planetary_area.name
		order?.watch_exterior(exterior)
		GLOB.using_map.base_turf_by_z["[level]"] = replacement
		if(hull)
			// An exterior berth must restore the new surface when its shuttle leaves.
			for(var/tag in SSshuttle.registered_shuttle_landmarks)
				var/obj/shuttle_landmark/berth = SSshuttle.registered_shuttle_landmarks[tag]
				if(berth?.z == level && istype(berth.base_area, /area/space))
					berth.base_area = exterior
					berth.base_turf = null
	var/width = pad ? min(maxx, DEMETER_REGION_WIDTH) : dauntless_size
	var/height = pad ? maxy : dauntless_size
	var/obj/overmap/visitable/ship/torch/ship = map_sectors["[level]"]
	var/list/batch = hull ? list() : null
	if(!last_x)
		last_x = width
	for(var/i = first_x to last_x)
		for(var/j = 1 to height)
			if(batch && (length(batch) >= 48 || TICK_CHECK))
				finish_landing_batch(batch)
			CHECK_TICK
			if(order?.burns_left && world.time >= order.next_burn)
				ship.landing_burn(order)
			var/turf/T = locate(i, j, level)
			if(!isspaceturf(T))
				continue
			if(!isspace(T.loc))
				// A blown-out deck still belongs to its compartment.
				if(hull && !(T.loc in SSshuttle.shuttle_areas))
					T.ChangeTurf(replacement)
				continue
			var/border = i <= TRANSITIONEDGE || i >= width - TRANSITIONEDGE || j <= TRANSITIONEDGE || j >= height - TRANSITIONEDGE
			var/on_pad = pad && abs(i - cx) <= 15 && j >= cy - 27 && j <= cy + 28
			ChangeArea(T, on_pad ? pad : exterior)
			var/terrain = replacement
			if(border)
				terrain = ground && (!pad || i < width - TRANSITIONEDGE) ? /turf/simulated/planet_edge : /turf/simulated/planet_edge/sky
			if(batch && !length(T.contents) && !length(T.affecting_lights) && !T.connections && !T.flooded)
				T = T.ChangeTurf(terrain, queue_icons = TRUE, landing_batch = batch)
			else
				T = T.ChangeTurf(terrain, queue_icons = ground)
			if(border)
				continue
			if(!ground || on_pad || i <= TRANSITIONEDGE + 1 || i >= width - TRANSITIONEDGE - 1 || j <= TRANSITIONEDGE + 1 || j >= height - TRANSITIONEDGE - 1)
				continue
			var/distance = pad ? max(abs(i - cx) - 15, abs(j - cy) - 28) : max(hull.min_x - i, i - hull.max_x, hull.min_y - j, j - hull.max_y)
			if(distance <= 3 || (distance <= 7 && prob(50)))
				if(istype(T, /turf/simulated/floor/exoplanet/grass) || istype(T, /turf/simulated/floor/exoplanet/desert) || istype(T, /turf/simulated/floor/exoplanet/snow))
					T.melt()
				else
					T.color = COLOR_GRAY40
				continue
			if(distance > 7 && prob(3))
				if(!order)
					plant_landing_tile(T)
				else if(distance <= 15)
					order.plant_sites += T
				else
					order.distant_plants += T
	if(length(batch))
		finish_landing_batch(batch)
	return exterior

// Finish a short strip before yielding so adjacent turfs share lighting corners.
/obj/overmap/visitable/sector/exoplanet/proc/finish_landing_batch(list/batch)
	for(var/turf/T in batch)
		SSair.mark_for_update(T)
		if(SSlighting.initialized && TURF_IS_DYNAMICALLY_LIT_UNSAFE(T))
			T.lighting_build_overlay()
			if(T.z_flags & ZM_ALLOW_LIGHTING)
				T.rebuild_zbleed()
	batch.Cut()

/obj/overmap/visitable/sector/exoplanet/proc/plant_landing_sites(list/sites)
	set waitfor = FALSE
	sleep(1)
	for(var/turf/T in sites)
		CHECK_TICK
		if(T.z != dauntless_surface || T.type != planetary_area.base_turf || !istype(T.loc, /area/exoplanet/landing))
			continue
		if(locate(/mob/living) in T)
			continue
		plant_landing_tile(T)

/obj/overmap/visitable/sector/exoplanet/proc/plant_landing_tile(turf/T)
	if(T.contains_dense_objects())
		return
	if(length(big_flora_types) && prob(25))
		new /obj/landmark/exoplanet_spawn/large_plant(T)
	else if(length(small_flora_types))
		new /obj/landmark/exoplanet_spawn/plant(T)

#undef DEMETER_REGION_WIDTH

/obj/shuttle_landmark/demeter_pad
	name = "Landing ground"

/obj/shuttle_landmark/demeter_pad/Initialize(mapload, area/pad)
	landmark_tag = "demeter_pad_[z]"
	. = ..()
	base_area = pad

/obj/shuttle_landmark/demeter_pad/is_valid(datum/shuttle/shuttle)
	var/datum/shuttle/autodock/overmap/demeter/ship = shuttle
	return istype(ship) && !ship.destination_problem(src)
