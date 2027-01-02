GLOBAL_LIST_EMPTY(banned_ruin_ids)

/datum/map_template/ruin/proc/record_ruin_bans(list/banned_ids)
	if(!(template_flags & TEMPLATE_FLAG_ALLOW_DUPLICATES))
		banned_ids |= id
	for(var/datum/map_template/ruin/banned_type as anything in ban_ruins)
		if(initial(banned_type.id))
			banned_ids |= initial(banned_type.id)

/datum/map_template/ruin/proc/can_place_at(turf/center, allowed_area, prefer_open = FALSE)
	if(!center || (center.turf_flags & TURF_FLAG_NORUINS) || !istype(get_area(center), allowed_area))
		return FALSE
	if(istype(get_area(center), /area/exoplanet/mountain_pass))
		return foothill_site_open(center)
	var/obj/overmap/visitable/sector/exoplanet/P = planet_for_level(center.z)
	if(ispath(P?.surface_layout_type, /datum/surface_layout/template) && (center.z in P.map_z))
		return open_surface_site(center, allowed_area, prefer_open)
	for(var/turf/check in get_affected_turfs(center, TRUE))
		if((check.turf_flags & TURF_FLAG_NORUINS) || !istype(get_area(check), allowed_area))
			return FALSE
	return TRUE

/proc/seedRuins(list/zlevels, budget, list/potentialRuins, allowed_area = /area/space, maxx = world.maxx, maxy = world.maxy, ensure_placement = FALSE, list/cave_entrances)
	if (!length(zlevels))
		UNLINT(WARNING("No Z levels provided - Not generating ruins"))
		return

	for (var/z in zlevels)
		var/turf/check = locate(1, 1, z)
		if (!check)
			UNLINT(WARNING("Z level [z] does not exist - Not generating ruins"))
			return

	var/list/available = list()
	var/list/preferred = list()
	var/list/selected = list()
	var/ruin_budget = budget
	for(var/datum/map_template/ruin/ruin in potentialRuins)
		if (ruin.id in GLOB.banned_ruin_ids)
			continue
		if(ruin.type in SSticker.preferred_site_templates)
			preferred[ruin.type] = ruin
		else if(ruin.conflicts_with_sites(SSticker.preferred_site_templates))
			// Reserve the planned site even on planets where it cannot fit.
			continue
		available[ruin] = ruin.spawn_weight

	if (!length(available))
		UNLINT(WARNING("No ruins available - Not generating ruins"))

	var/list/placement_order = list()
	for(var/ruin_type in SSticker.preferred_site_templates)
		if(preferred[ruin_type])
			placement_order += preferred[ruin_type]
	while (ruin_budget > 0 && length(available))
		var/datum/map_template/ruin/ruin
		if(length(placement_order))
			ruin = placement_order[1]
			placement_order.Cut(1, 2)
		else
			ruin = pickweight(available)
		if(!ruin)
			break
		// A previous placement can invalidate a queued or weighted choice.
		if ((ruin.id in GLOB.banned_ruin_ids) || ruin.spawn_cost > ruin_budget)
			available -= ruin
			continue

		var/width = TRANSITIONEDGE + RUIN_MAP_EDGE_PAD + round(ruin.width / 2)
		var/height = TRANSITIONEDGE + RUIN_MAP_EDGE_PAD + round(ruin.height / 2)
		if (width > maxx - width || height > maxy - height)
			available -= ruin
			continue

		var/turf/choice
		var/cave_dungeon = cave_entrances && (ruin.handcrafted_dungeon || istype(ruin, /datum/map_template/ruin/exoplanet/monasterium))
		if(cave_dungeon)
			for(var/turf/center in shuffle(cave_entrances))
				if(ruin.foothill_site_open(center, /area/exoplanet/mountain_caves))
					choice = center
					break
			if(!choice)
				available -= ruin
				continue
		for(var/attempts = 20, !choice && attempts > 0, --attempts)
			var/z = pick(zlevels)
			var/turf/spot = locate(rand(width, maxx - width), rand(height, maxy - height), z)
			if(attempts > 10 && (ruin.handcrafted_dungeon || ruin.spawn_cost >= 3) && istype(get_area(spot), /area/exoplanet/mountain_pass))
				spot = locate(round((spot.x + maxx / 2) / 2), round((spot.y + maxy / 2) / 2), z)
			if(ruin.can_place_at(spot, allowed_area, attempts > 10))
				choice = spot
				break

		// A planned event should only miss out if there really is no room.
		if(!choice && ensure_placement)
			for(var/z in zlevels)
				for(var/turf/spot in block(locate(width, height, z), locate(maxx - width, maxy - height, z)))
					CHECK_TICK
					if(ruin.can_place_at(spot, allowed_area))
						choice = spot
						break
				if(choice)
					break
		if(!choice)
			available -= ruin
			continue

		log_world("Ruin \"[ruin.name]\" placed at ([choice.x], [choice.y], [choice.z])")

		if(!load_ruin(choice, ruin))
			available -= ruin
			continue
		if(cave_dungeon)
			ruin.clear_foothill_site(choice, /turf/simulated/floor/exoplanet/pass/cave)
		selected += ruin
		if (ruin.spawn_cost > 0)
			ruin_budget -= ruin.spawn_cost
		ruin.record_ruin_bans(GLOB.banned_ruin_ids)
		if (ruin.id in GLOB.banned_ruin_ids)
			available -= ruin

	if (ruin_budget)
		log_world("Planet ruins used [budget - ruin_budget] of [budget] points. [ruin_budget] unspent.")

	if (length(selected))
		report_progress("Finished selecting planet ruins ([english_list(selected)]) for [budget - ruin_budget] cost of [budget] budget.")

	return selected

/proc/load_ruin(turf/central_turf, datum/map_template/template)
	if(!template)
		return FALSE
	var/foothills = istype(get_area(central_turf), /area/exoplanet/mountain_pass)
	for(var/i in template.get_affected_turfs(central_turf, 1))
		var/turf/T = i
		for(var/mob/living/simple_animal/monster in T)
			qdel(monster)
	if(!template.load(central_turf, centered = TRUE))
		return FALSE
	if(foothills)
		template.clear_foothill_site(central_turf)
	else
		var/obj/overmap/visitable/sector/exoplanet/P = planet_for_level(central_turf.z)
		if(ispath(P?.surface_layout_type, /datum/surface_layout/template) && (central_turf.z in P.map_z))
			template.clear_surface_perimeter(central_turf, P.planetary_area)
	var/datum/map_template/ruin = template
	if(istype(ruin))
		new /obj/landmark/ruin(central_turf, ruin)
	return TRUE
