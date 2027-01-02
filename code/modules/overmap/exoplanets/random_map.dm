#include "surface_layout.dm"
#include "surface_templates.dm"

/proc/planet_terrain_set(turf_type)
	switch(turf_type)
		if(/turf/simulated/floor/exoplanet/desert)
			return "desert"
		if(/turf/simulated/floor/exoplanet/barren)
			return "barren"
		if(/turf/simulated/floor/exoplanet/grass)
			return "grass"
		if(/turf/simulated/floor/exoplanet/snow)
			return "snow"
		if(/turf/simulated/floor/exoplanet/chlorine_sand)
			return "chlorine"
		if(/turf/simulated/floor/exoplanet/shrouded)
			return "shrouded"
		if(/turf/simulated/floor/exoplanet/volcanic)
			return "volcanic"

#define  COAST_VALUE  cell_range + 1
/datum/random_map/noise/exoplanet
	descriptor = "exoplanet"
	smooth_single_tiles = 1

	var/water_level
	var/water_level_min = 0
	var/water_level_max = 5
	var/land_type = /turf/simulated/floor
	var/water_type
	var/coast_type

	//intended x*y size, used to adjust spawn probs
	var/intended_x = 150
	var/intended_y = 150
	var/large_flora_prob = 30
	var/flora_prob = 10
	var/fauna_prob = 1
	var/list/fauna_sites = list()
	var/grass_prob
	var/ground_detail_prob = 17
	var/terrain_set
	var/datum/surface_layout/layout
	var/megafauna_spawn_prob = 0.35 //chance that a given fauna mob will instead be a megafauna

	var/list/plantcolors = list("RANDOM")
	var/list/grass_cache

/datum/random_map/noise/exoplanet/New(seed, tx, ty, tz, tlx, tly, do_not_apply, do_not_announce, never_be_priority = 0, used_area, list/_plant_colors)
	if (isnull(target_turf_type))
		target_turf_type = world.turf
	terrain_set = planet_terrain_set(land_type)
	water_level = rand(water_level_min,water_level_max)
	//automagically adjust probs for bigger maps to help with lag
	if (isnull(grass_prob)) grass_prob = flora_prob * 2
	var/size_mod = intended_x / tlx * intended_y / tly
	flora_prob *= size_mod
	large_flora_prob *= size_mod
	fauna_prob *= size_mod
	if (_plant_colors)
		plantcolors = _plant_colors
	..()

	GLOB.using_map.base_turf_by_z[num2text(tz)] = land_type

// Fixed surfaces provide every cell, including the ground beneath future sites.
/datum/random_map/noise/exoplanet/generate()
	var/obj/overmap/visitable/sector/exoplanet/P = planet_for_level(origin_z)
	if(!P || !ispath(P.surface_layout_type, /datum/surface_layout/template) || !(origin_z in P.map_z) || use_area != P.planetary_area)
		return ..()
	layout = new P.surface_layout_type()
	layout.build(src, P.maxx, P.maxy)
	if(auto_apply)
		apply_to_map()
	return TRUE

/datum/random_map/noise/exoplanet/apply_to_map()
	var/obj/overmap/visitable/sector/exoplanet/planet = planet_for_level(origin_z)
	var/main_surface = planet && (origin_z in planet.map_z) && use_area == planet.planetary_area
	if(main_surface && planet.surface_layout_type && !layout)
		layout = new planet.surface_layout_type()
		layout.build(src, planet.maxx, planet.maxy)
	if(!main_surface || target_turf_type != /turf/space)
		. = ..()
		place_fauna(planet)
		return

	var/list/batch = list()
	var/list/neighbors = list()
	for(var/x = 1 to limit_x)
		for(var/y = 1 to limit_y)
			if(length(batch) >= 48 || (!priority_process && TICK_CHECK))
				planet.finish_landing_batch(batch)
			if(!priority_process)
				CHECK_TICK
			apply_to_turf(x, y, batch, neighbors)
	planet.finish_landing_batch(batch)
	place_fauna(planet)

	// Wait for the coastline to settle before drawing its edges.
	for(var/turf/T in neighbors)
		if(!priority_process)
			CHECK_TICK
		if(config.starlight && isspaceturf(T))
			var/turf/space/S = T
			S.update_starlight()
		T.update_icon()

/datum/random_map/noise/exoplanet/get_map_char(value)
	if (water_type && noise2value(value) < water_level)
		return "~"
	return "[noise2value(value)]"

/datum/random_map/noise/exoplanet/get_appropriate_path(value, cell)
	if(layout && cell)
		var/datum/surface_brush/B = layout.patches[cell]
		if(B)
			if(B.ore_chance && prob(B.ore_chance))
				return /turf/simulated/mineral/random
			return B.ground ? B.ground : land_type
	if (water_type && noise2value(value) < water_level)
		return water_type
	else
		if (coast_type && value == COAST_VALUE)
			return coast_type
		return land_type

/datum/random_map/noise/exoplanet/get_additional_spawns(value, turf/T)
	var/datum/surface_brush/B
	if(layout)
		B = layout.patches[get_map_cell(T.x - origin_x + 1, T.y - origin_y + 1)]
		if(B && istype(T, /turf/simulated/mineral))
			var/turf/simulated/mineral/rock = T
			rock.mined_turf = land_type
			return TRUE
	if (T.is_wall())
		return
	var/parsed_value = noise2value(value)
	if(terrain_set)
		if(T.type == land_type)
			T.icon = 'icons/map_project/port/planet_ground.dmi'
			T.icon_state = "[terrain_set][terrain_variant(T)]"
			T.color = null
		else if(T.type == water_type)
			T.icon = 'icons/map_project/port/planet_ground.dmi'
	if(B)
		if(istype(T, /turf/simulated/floor/exoplanet))
			populate_patch(T, B)
		return TRUE
	switch(parsed_value)
		if (2 to 3)
			if (prob(fauna_prob))
				fauna_sites += T
		if (5 to 6)
			if (grass_prob > 10 && prob(grass_prob))
				spawn_grass(T)
			if (prob(flora_prob/3))
				spawn_flora(T)
		if (7 to 9)
			if (grass_prob > 1 && prob(grass_prob * 3))
				spawn_grass(T)
			if (prob(flora_prob))
				spawn_flora(T)
			else if (prob(large_flora_prob))
				spawn_flora(T, 1)

	// Keep bare stretches varied without adding obstacles to landing sites.
	if(terrain_set && T.type == land_type && !LAZYLEN(T.decals) && prob(ground_detail_prob))
		var/image/detail = ground_detail()
		LAZYADD(T.decals, detail)
		T.AddOverlays(detail)

// Neighbours share two corners. The four bits select the matching transition tile.
/datum/random_map/noise/exoplanet/proc/terrain_variant(turf/T)
	var/x = T.x - origin_x + 1
	var/y = T.y - origin_y + 1
	var/sw = get_map_cell(x, y)
	var/se = x < limit_x ? sw + 1 : sw
	var/north = y < limit_y ? limit_x : 0
	var/cutoff = cell_range * 0.6
	var/mask = 0
	if(map[sw] >= cutoff)
		mask |= 1
	if(map[se] >= cutoff)
		mask |= 2
	if(map[sw + north] >= cutoff)
		mask |= 4
	if(map[se + north] >= cutoff)
		mask |= 8
	if(!mask)
		return pick(0, 16, 17)
	if(mask == 15)
		return pick(15, 18, 19)
	return mask

/datum/random_map/noise/exoplanet/proc/ground_detail()
	if(terrain_set != "barren")
		if(prob(45))
			return get_grass_overlay()
		if(terrain_set != "volcanic" && prob(12))
			return image_repository.overlay_image('icons/map_project/port/planet_decor.dmi', "snag[rand(1,4)]")
	return image_repository.overlay_image('icons/map_project/port/planet_decor.dmi', "scree[rand(1,12)]")

/datum/random_map/noise/exoplanet/proc/place_fauna(obj/overmap/visitable/sector/exoplanet/planet)
	// Area assignment follows get_additional_spawns(). Keep the original rolls, even on flooded maps.
	for (var/turf/site in fauna_sites)
		var/turf/T = site
		if (planet && !planet.valid_animal_turf(T))
			T = null
			for (var/attempt = 1 to 40)
				var/turf/candidate = locate(origin_x + rand(0, limit_x - 1), origin_y + rand(0, limit_y - 1), origin_z)
				if (candidate?.type == land_type && planet.valid_animal_turf(candidate))
					T = candidate
					break
		if (T)
			spawn_fauna(T)
	fauna_sites.Cut()

/datum/random_map/noise/exoplanet/proc/spawn_fauna(turf/T)
	if (prob(megafauna_spawn_prob))
		new /obj/landmark/exoplanet_spawn/megafauna(T)
	else
		new /obj/landmark/exoplanet_spawn(T)

/datum/random_map/noise/exoplanet/proc/get_grass_overlay()
	if(terrain_set)
		return image_repository.overlay_image('icons/map_project/port/planet_decor.dmi', "[terrain_set]_grass[rand(1,6)]", appearance_flags = RESET_COLOR)
	var/grass_num = "[rand(1,6)]"
	if (!LAZYACCESS(grass_cache, grass_num))
		var/color = pick(plantcolors)
		if (color == "RANDOM")
			color = get_random_colour(0,75,190)
		var/image/grass = overlay_image('icons/obj/flora/greygrass.dmi', "grass_[grass_num]", color, RESET_COLOR)
		grass.underlays += overlay_image('icons/obj/flora/greygrass.dmi', "grass_[grass_num]_shadow", null, RESET_COLOR)
		LAZYSET(grass_cache, grass_num, grass)
	return grass_cache[grass_num]

/datum/random_map/noise/exoplanet/proc/spawn_flora(turf/T, big)
	if (big)
		new /obj/landmark/exoplanet_spawn/large_plant(T)
		for(var/turf/neighbor in RANGE_TURFS(T, 1))
			spawn_grass(neighbor)
	else
		new /obj/landmark/exoplanet_spawn/plant(T)
		spawn_grass(T)

/datum/random_map/noise/exoplanet/proc/spawn_grass(turf/T)
	if (T.type != land_type || LAZYLEN(T.decals))
		return
	if(layout && T.z == origin_z && T.x >= origin_x && T.y >= origin_y && T.x < origin_x + limit_x && T.y < origin_y + limit_y)
		var/datum/surface_brush/B = layout.patches[get_map_cell(T.x - origin_x + 1, T.y - origin_y + 1)]
		if(B && !B.grass_chance)
			return
	if (locate(/obj/floor_decal) in T)
		return
	new /obj/floor_decal(T, null, null, get_grass_overlay())

/datum/random_map/noise/exoplanet/cleanup()
	..()
	if (!water_type || !water_level || !coast_type)
		return
	for(var/x in 1 to limit_x - 1)
		for(var/y in 1 to limit_y - 1)
			var/mapcell = get_map_cell(x,y)
			if (noise2value(map[mapcell]) < water_level)
				var/neighbors = get_neighbors(x, y, TRUE)
				for(var/cell in neighbors)
					if (noise2value(map[cell]) >= water_level)
						map[cell] = COAST_VALUE
