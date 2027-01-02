// Hey! Listen! Update \config\away_site_blacklist.txt with your new ruins!

/datum/map_template/ruin/away_site
	var/needs_two_deck_berths = FALSE
	var/list/generate_mining_by_z
	/// Only load this site when the matching planet ruin has been placed.
	var/paired_planet_ruin
	prefix = "maps/away/"
	skip_main_unit_tests = "Is an away site."

// Fixed encounters. Unmarked guards and ambushers wait for contact.
/datum/map_template/ruin/away_site/proc/setup_patrols(list/atoms)
	var/datum/ai_hordes/patrols = new
	for(var/mob/living/simple_animal/hostile/M in atoms)
		var/datum/ai_holder/brain = M.ai_holder
		if(!brain)
			continue
		brain.run_hearing = 0
		var/obj/landmark/away_patrol/mark = locate() in M.loc
		if(mark)
			patrols.join(brain, mark.type)
		else
			brain.shot_hearing = 0
	for(var/obj/landmark/away_patrol/mark in atoms)
		qdel(mark)

/obj/landmark/away_patrol
	icon = 'icons/effects/crayondecal.dmi'

/obj/landmark/away_patrol/altar
	name = "Altar guards"
	icon_state = "a"

/obj/landmark/away_patrol/relay
	name = "Relay beasts"
	icon_state = "r"

/obj/landmark/away_patrol/voidsuits
	name = "Voidsuit storage brood"
	icon_state = "v"

/datum/map_template/ruin/away_site/after_load(z)
	var/obj/overmap/visitable/sector/site = map_sectors["[z]"]
	if(istype(site) && !istype(site, /obj/overmap/visitable/sector/exoplanet))
		site.away_level = z
	// Runtime template loads can add an entire stack after Z-Copy starts.
	if(SSzcopy.initialized && length(SSzcopy.zlev_maximums) < world.maxz)
		SSzcopy.calculate_zstack_limits()
	if(islist(generate_mining_by_z))
		for(var/i in generate_mining_by_z)
			var/current_z = z + i - 1
			new /datum/random_map/automata/cave_system(null, 1, 1, current_z, world.maxx, world.maxy)
			new /datum/random_map/noise/ore(null, 1, 1, current_z, world.maxx, world.maxy)
			GLOB.using_map.refresh_mining_turfs(current_z)
	else if (isnum(generate_mining_by_z))
		new /datum/random_map/automata/cave_system(null, 1, 1, z + generate_mining_by_z - 1, world.maxx, world.maxy)
		new /datum/random_map/noise/ore(null, 1, 1, z + generate_mining_by_z - 1, world.maxx, world.maxy)
		GLOB.using_map.refresh_mining_turfs(z + generate_mining_by_z - 1)

/obj/overmap/visitable/sector
	var/away_level
	var/berth_level

/obj/overmap/visitable/sector/proc/public_space_point(obj/shuttle_landmark/point)
	return isspace(point.base_area) && !point.docking_controller && !point.special_dock_targets && !point.shuttle_restricted && (point in generic_waypoints)

/obj/overmap/visitable/sector/proc/allows_space_berths()
	if(hide_from_reports || !(sector_flags & OVERMAP_SECTOR_IN_SPACE) || (sector_flags & OVERMAP_SECTOR_BASE) || length(restricted_waypoints))
		return FALSE
	var/approaches = 0
	for(var/obj/shuttle_landmark/L in generic_waypoints)
		if(public_space_point(L) && ++approaches >= 2)
			return TRUE
	return FALSE

// Reserve the adjacent level before the next template claims it.
/datum/map_template/ruin/away_site/proc/prepare_space_berths(level)
	var/obj/overmap/visitable/sector/site = map_sectors["[level]"]
	if(!istype(site) || !site.allows_space_berths())
		return
	if(!HasAbove(level))
		if(world.maxz != level || length(site.map_z) != 1)
			return
		INCREMENT_WORLD_Z_SIZE
		new /obj/landmark/map_data(locate(1, 1, world.maxz), 2)
		SSzcopy.calculate_zstack_limits()
		site.map_z |= world.maxz
		map_sectors["[world.maxz]"] = site
		GLOB.using_map.player_levels |= world.maxz
		var/datum/map_vox_group/group = GLOB.using_map.vox_groups_by_z["[level]"]
		if(group)
			group.levels |= world.maxz
			GLOB.using_map.vox_groups_by_z["[world.maxz]"] = group
	if(map_sectors["[level + 1]"] == site)
		site.berth_level = level

// Lighting overlays can remain in vacuum after a shuttle has left.
/proc/space_berth_obstructed(turf/T, obj/shuttle_landmark/marker, shared_dock = FALSE)
	for(var/atom/movable/obstacle in T)
		if(shared_dock && istype(obstacle, /obj/shuttle_landmark) && !istype(obstacle, /obj/shuttle_landmark/space_berth))
			continue
		if(obstacle != marker && !isobserver(obstacle) && !istype(obstacle, /atom/movable/lighting_overlay))
			return TRUE
	return FALSE

/datum/shuttle/autodock/overmap/proc/berth_bounds()
	var/turf/origin = get_turf(current_location)
	if(!origin || !length(shuttle_area))
		return
	var/left = origin.x
	var/right = origin.x
	var/bottom = origin.y
	var/top = origin.y
	for(var/area/A in shuttle_area)
		for(var/turf/T in A)
			if(T.z > origin.z || T.z < origin.z - multiz)
				return
			left = min(left, T.x)
			right = max(right, T.x)
			bottom = min(bottom, T.y)
			top = max(top, T.y)
	return list("left" = left - origin.x, "right" = right - origin.x, "bottom" = bottom - origin.y, "top" = top - origin.y)

// Two pilots can finish a search before either confirms. Claim the whole rectangle without yielding.
/obj/shuttle_landmark/proc/reserve_space(datum/shuttle/autodock/overmap/craft)
	var/list/bounds = craft.berth_bounds()
	if(!bounds)
		return
	bounds["left"] += x
	bounds["right"] += x
	bounds["bottom"] += y
	bounds["top"] += y
	bounds["lower"] = z - craft.multiz
	bounds["upper"] = z + (craft.ceiling_type && HasAbove(z) ? 1 : 0)
	for(var/tag in SSshuttle.registered_shuttle_landmarks)
		var/obj/shuttle_landmark/L = SSshuttle.registered_shuttle_landmarks[tag]
		var/list/other = L?.reserved_space
		if(!other || other["lower"] > bounds["upper"] || other["upper"] < bounds["lower"])
			continue
		if(other["left"] <= bounds["right"] && other["right"] >= bounds["left"] && other["bottom"] <= bounds["top"] && other["top"] >= bounds["bottom"])
			return
	reserved_space = bounds

// Menus only need the first fit. Away templates load around the map centre.
/datum/shuttle/autodock/overmap/proc/find_space_berth(obj/overmap/visitable/site, deck, list/by_side, obj/shuttle_landmark/flight, prefer_center = FALSE)
	RETURN_TYPE(/turf)
	var/obj/overmap/visitable/ship/torch/home = site
	var/obj/overmap/visitable/ship/host = site
	var/obj/overmap/visitable/sector/away = site
	var/datum/ship_fire_lanes/profile
	var/z
	if(flight && site == flight_ship)
		z = flight.z - multiz
	else if(istype(home))
		if(!home.berths_open() || !home.gunnery_decks[deck])
			return
		profile = home.gunnery_profile(deck)
		z = profile?.level
	else if(istype(away) && away.allows_space_berths())
		z = multiz ? away.berth_level : away.away_level
	else if(istype(host) && can_approach_ship(host))
		z = host.visitor_level(multiz)
	if(!z || map_sectors["[z]"] != site || multiz > 1)
		return
	var/upper_z = z
	if(multiz || (ceiling_type && HasAbove(z)))
		upper_z++
	if(upper_z != z && (!HasAbove(z) || map_sectors["[upper_z]"] != site))
		return
	var/list/bounds = berth_bounds()
	if(!bounds)
		return
	var/right = bounds["right"]
	var/top = bounds["top"]
	var/padding = 2
	var/width = right - bounds["left"] + 1 + 2 * padding
	var/height = top - bounds["bottom"] + 1 + 2 * padding
	var/list/columns = new(world.maxx)
	var/area/vacuum = flight ? flight.base_area : get_area(locate(1, 1, z))
	if(!isspace(vacuum))
		return
	var/list/approaches = list()
	for(var/tag in SSshuttle.registered_shuttle_landmarks)
		var/obj/shuttle_landmark/L = SSshuttle.registered_shuttle_landmarks[tag]
		if(L?.reserved_space)
			if(L.reserved_space["lower"] <= upper_z && L.reserved_space["upper"] >= z)
				approaches += L
		else if(L && (L.z == z || L.z == upper_z))
			approaches += L
	var/edge = TRANSITIONEDGE + 3
	var/turf/best
	var/best_distance = INFINITY
	var/list/distances = list()
	var/ideal_x
	var/ideal_y
	if(profile)
		ideal_x = (profile.min_x + profile.max_x + width - 1) / 2
		ideal_y = (profile.min_y + profile.max_y + height - 1) / 2
	else if(prefer_center)
		ideal_x = (world.maxx + width) / 2
		ideal_y = (world.maxy + height) / 2
		if(!flight && istype(host, /obj/overmap/visitable/ship/landable))
			var/obj/overmap/visitable/ship/landable/mobile = host
			ideal_x = mobile.landmark.x + (width - 1) / 2
			ideal_y = mobile.landmark.y + (height - 1) / 2
	for(var/y = edge to world.maxy - edge)
		if(prefer_center && best && y > ideal_y && (y - ideal_y)**2 >= best_distance)
			break
		CHECK_TICK
		for(var/obj/shuttle_landmark/L in approaches)
			var/list/reserved = L.reserved_space
			if(reserved)
				if(y >= reserved["bottom"] && y <= reserved["top"])
					for(var/i = max(1, reserved["left"]) to min(world.maxx, reserved["right"]))
						columns[i] = -1
			else if(abs(L.y - y) <= LANDING_ZONE_RADIUS)
				for(var/i = max(1, L.x - LANDING_ZONE_RADIUS) to min(world.maxx, L.x + LANDING_ZONE_RADIUS))
					columns[i] = -1
		var/run = 0
		for(var/x = edge to world.maxx - edge)
			var/turf/lower = locate(x, y, z)
			var/turf/upper = upper_z == z ? lower : locate(x, y, upper_z)
			if(columns[x] == -1 || lower.type != /turf/space || upper.type != /turf/space || lower.loc != vacuum || upper.loc != vacuum)
				columns[x] = 0
			else if((length(lower.contents) && space_berth_obstructed(lower)) || (upper != lower && length(upper.contents) && space_berth_obstructed(upper)))
				columns[x] = 0
			else
				columns[x]++
			if(columns[x] < height)
				run = 0
			else if(++run >= width)
				if(profile || prefer_center)
					var/dx = x - ideal_x
					var/dy = y - ideal_y
					var/distance = dx**2 + dy**2
					if(profile && by_side)
						var/side = home.approach_side(dx, dy)
						if(!by_side[side] || distance < distances[side])
							distances[side] = distance
							by_side[side] = locate(x - padding - right, y - padding - top, z + multiz)
					if(distance >= best_distance)
						continue
					best_distance = distance
				best = locate(x - padding - right, y - padding - top, z + multiz)
				if(!profile && !prefer_center)
					return best
	return best
