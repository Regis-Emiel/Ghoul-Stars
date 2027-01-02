/obj/overmap/visitable/sector/exoplanet/mountain
	name = "mountain exoplanet"
	desc = "Acid pools lie between the ridges. The passes lead into a network of caves."
	planetary_area = /area/exoplanet/mountain_pass
	possible_themes = list(/datum/exoplanet_theme/mountains)
	map_generators = list(/datum/random_map/noise/exoplanet/mountain)
	surface_color = "#817881"
	water_color = "#9cb954"
	has_trees = FALSE
	flora_diversity = 4

/obj/overmap/visitable/sector/exoplanet/mountain/New(nloc, max_x, max_y, list/paired_sites)
	set_volcanic_fauna()
	..()

/datum/random_map/noise/exoplanet/mountain
	land_type = /turf/simulated/floor/exoplanet/pass
	water_type = /turf/simulated/floor/exoplanet/water/acid
	fauna_prob = 0.5
	flora_prob = 3
	large_flora_prob = 0

/obj/overmap/visitable/sector/exoplanet/mountain/plant_catalogue()
	return volcanic_plants()

/obj/overmap/visitable/sector/exoplanet/mountain/select_predators()
	volcanic_predators()

/mob/living/simple_animal
	var/acid_water_resistant = FALSE

/mob/living/simple_animal/acid_contact(zones, burn)
	if(!acid_water_resistant)
		return ..()

/obj/overmap/visitable/sector/exoplanet/mountain/adapt_animal(mob/living/simple_animal/A, setname = TRUE)
	..()
	if((A.type in fauna_types) || (A.type in megafauna_types))
		A.acid_water_resistant = TRUE
		// The lava shantak is heatproof even before planetary adaptation.
		var/mob/living/simple_animal/base = /mob/living/simple_animal
		A.heat_damage_per_tick = initial(base.heat_damage_per_tick)

/obj/overmap/visitable/sector/exoplanet/mountain/valid_animal_turf(turf/T)
	if(!mountain_pass_z)
		return ..()
	if(!istype(T, /turf/simulated/floor/exoplanet/pass) || istype(T, /turf/simulated/floor/exoplanet/pass/cave/mouth))
		return FALSE
	if(!(T.z in map_z) || T.x < 16 || T.x > maxx - 16 || T.y < 16 || T.y > maxy - 16)
		return FALSE
	return !(T.turf_flags & TURF_FLAG_NORUINS) && !T.contains_dense_objects() && !(locate(/obj/machinery/portable_atmospherics/hydroponics/soil) in T)

/obj/overmap/visitable/sector/exoplanet/mountain/replacement_turf()
	if(!mountain_pass_z)
		return ..()
	return locate(rand(16, maxx - 16), rand(16, maxy - 16), pick(map_z))

/datum/exoplanet_theme/mountains/after_map_generation(obj/overmap/visitable/sector/exoplanet/mountain/E)
	if(!istype(E) || !E.mountain_pass_z)
		return
	// The authored maps skip the noise generator's wildlife landmarks.
	for(var/level in E.map_z)
		for(var/i = 1 to 320)
			var/turf/T = locate(rand(16, E.maxx - 16), rand(16, E.maxy - 16), level)
			if(!E.valid_animal_turf(T))
				continue
			if(i > 45)
				new /obj/landmark/exoplanet_spawn/plant(T)
			else if(prob(0.35))
				new /obj/landmark/exoplanet_spawn/megafauna(T)
			else
				new /obj/landmark/exoplanet_spawn(T)

/datum/exoplanet_theme/mountains
	name = "Mountains"
	var/rock_color

/datum/exoplanet_theme/mountains/get_sensor_data()
	return "Extensive cave systems and mountain regions detected."

/datum/exoplanet_theme/mountains/before_map_generation(obj/overmap/visitable/sector/exoplanet/E)
	rock_color = pick(E.rock_colors)
	// The foothills fill the playable interior between transition edges.
	if(length(E.map_z) == 2 && E.maxx == 250 && E.maxy == 250)
		E.mountain_pass_z = E.map_z[1]
		return
	for(var/zlevel in E.map_z)
		new /datum/random_map/automata/cave_system/mountains(null,TRANSITIONEDGE,TRANSITIONEDGE,zlevel,E.maxx-TRANSITIONEDGE,E.maxy-TRANSITIONEDGE,0,1,1, E.planetary_area, rock_color)

/datum/exoplanet_theme/mountains/get_planet_image_extra()
	var/image/res = image('icons/skybox/planet.dmi', "mountains")
	res.color = rock_color
	return res

/datum/random_map/automata/cave_system/mountains
	iterations = 1
	descriptor = "space mountains"
	wall_type =  /turf/simulated/mineral
	cell_threshold = 6
	target_turf_type = null
	floor_type = null
	var/rock_color

/datum/random_map/automata/cave_system/mountains/New(seed, tx, ty, tz, tlx, tly, do_not_apply, do_not_announce, never_be_priority = 0, used_area, _rock_color)
	if (_rock_color)
		rock_color = _rock_color
	if (isnull(target_turf_type))
		target_turf_type = world.turf
	if (isnull(floor_type))
		floor_type = world.turf
	..()

/datum/random_map/automata/cave_system/mountains/get_additional_spawns(value, turf/simulated/mineral/T)
	if (istype(T))
		T.icon = 'icons/map_project/port/planet_ground.dmi'
		if(T.color == COLOR_DARK_GRAY)
			T.color = "#c7babc"
		T.queue_icon_update()

/area/exoplanet/mountain_pass
	base_turf = /turf/simulated/floor/exoplanet/pass

/area/exoplanet/mountain_caves
	base_turf = /turf/simulated/floor/exoplanet/pass/cave

/obj/overmap/visitable/sector/exoplanet/proc/load_mountain_caves(layout = pick("faults", "sinkholes", "switchbacks", "burrows"))
	var/datum/map_template/caves = new(list("maps/random_ruins/exoplanet_ruins/mountain_caves_[layout].dmm"), "Mountain caves")
	if(!caves.load(locate(TRANSITIONEDGE + 1, TRANSITIONEDGE + 1, map_z[2])))
		return FALSE
	cave_entrances = mountain_entrances(layout, map_z[2])
	return TRUE

/obj/overmap/visitable/sector/exoplanet/proc/mountain_entrances(layout, level)
	switch(layout)
		if("faults")
			return list(\
				locate(40, 58, level), locate(52, 156, level), locate(60, 118, level), locate(64, 92, level), \
				locate(66, 44, level), locate(78, 208, level), locate(80, 152, level), locate(100, 84, level), \
				locate(100, 116, level), locate(110, 48, level), locate(116, 176, level), locate(120, 202, level), \
				locate(130, 90, level), locate(130, 128, level), locate(146, 186, level), locate(148, 154, level), \
				locate(154, 48, level), locate(158, 108, level), locate(162, 82, level), locate(174, 202, level), \
				locate(188, 124, level), locate(190, 158, level), locate(196, 72, level), locate(202, 202, level))
		if("sinkholes")
			return list(\
				locate(36, 72, level), locate(48, 190, level), locate(54, 132, level), locate(58, 162, level), \
				locate(78, 60, level), locate(80, 122, level), locate(84, 92, level), locate(86, 154, level), \
				locate(98, 190, level), locate(110, 102, level), locate(116, 56, level), locate(124, 180, level), \
				locate(124, 212, level), locate(140, 140, level), locate(156, 212, level), locate(160, 62, level), \
				locate(164, 104, level), locate(168, 146, level), locate(174, 174, level), locate(190, 38, level), \
				locate(194, 76, level), locate(202, 208, level), locate(204, 162, level), locate(206, 114, level))
		if("switchbacks")
			return list(\
				locate(48, 46, level), locate(50, 80, level), locate(54, 124, level), locate(54, 164, level), \
				locate(58, 196, level), locate(80, 46, level), locate(80, 112, level), locate(86, 144, level), \
				locate(98, 186, level), locate(110, 102, level), locate(112, 60, level), locate(130, 204, level), \
				locate(136, 86, level), locate(146, 114, level), locate(156, 40, level), locate(162, 210, level), \
				locate(166, 142, level), locate(182, 62, level), locate(188, 96, level), locate(202, 128, level), \
				locate(202, 166, level), locate(214, 44, level), locate(214, 74, level), locate(214, 206, level))
		if("burrows")
			return list(\
				locate(48, 36, level), locate(50, 72, level), locate(60, 180, level), locate(76, 48, level), \
				locate(76, 88, level), locate(80, 128, level), locate(84, 210, level), locate(104, 72, level), \
				locate(106, 106, level), locate(106, 166, level), locate(110, 200, level), locate(126, 36, level), \
				locate(132, 166, level), locate(134, 92, level), locate(152, 48, level), locate(152, 132, level), \
				locate(164, 200, level), locate(168, 98, level), locate(178, 68, level), locate(180, 142, level), \
				locate(188, 170, level), locate(202, 208, level), locate(206, 78, level), locate(208, 130, level))
	return list()

/obj/overmap/visitable/sector/exoplanet/proc/load_foothills(layout = pick("pass", "caldera", "basin", "narrows"))
	var/datum/map_template/pass = new(list("maps/random_ruins/exoplanet_ruins/mountain_[layout].dmm"), "Mountain foothills")
	if(!pass.load(locate(TRANSITIONEDGE + 1, TRANSITIONEDGE + 1, mountain_pass_z)))
		return FALSE
	var/datum/map_template/ruin/landing_court/court = new
	var/datum/map_template/city_block/pad = new(list("maps/random_ruins/exoplanet_ruins/city/pad.dmm"), "Light shuttle pad")
	switch(layout)
		if("pass")
			court.place_foothill_pad(locate(39, 58, mountain_pass_z))
			court.place_foothill_pad(locate(209, 198, mountain_pass_z))
			pad.place_foothill_pad(locate(203, 42, mountain_pass_z))
		if("caldera")
			court.place_foothill_pad(locate(38, 130, mountain_pass_z))
			court.place_foothill_pad(locate(211, 174, mountain_pass_z))
			pad.place_foothill_pad(locate(138, 38, mountain_pass_z))
		if("basin")
			court.place_foothill_pad(locate(50, 203, mountain_pass_z))
			court.place_foothill_pad(locate(192, 57, mountain_pass_z))
			pad.place_foothill_pad(locate(39, 94, mountain_pass_z))
		if("narrows")
			court.place_foothill_pad(locate(39, 58, mountain_pass_z))
			court.place_foothill_pad(locate(209, 198, mountain_pass_z))
			pad.place_foothill_pad(locate(126, 210, mountain_pass_z))
	return TRUE

/datum/map_template/proc/place_foothill_pad(turf/center)
	if(!load(center, TRUE))
		CRASH("Failed to load [name] at [center.x],[center.y],[center.z]")
	clear_foothill_site(center)

/datum/map_template/proc/foothill_bounds(turf/center)
	var/left = center.x - round(width / 2)
	var/bottom = center.y - round(height / 2)
	return block(locate(left - 1, bottom - 1, center.z), locate(left + width, bottom + height, center.z))

/datum/map_template/proc/foothill_site_open(turf/center, site_area = /area/exoplanet/mountain_pass)
	var/list/site = foothill_bounds(center)
	var/turf/low = site[1]
	var/turf/high = site[length(site)]
	var/approach = FALSE
	for(var/turf/T in site)
		if((T.turf_flags & TURF_FLAG_NORUINS) || !istype(get_area(T), site_area))
			return FALSE
		if(approach || !istype(T, /turf/simulated/floor/exoplanet/pass))
			continue
		var/outward
		if(T.x == low.x)
			outward = WEST
		else if(T.x == high.x)
			outward = EAST
		else if(T.y == low.y)
			outward = SOUTH
		else if(T.y == high.y)
			outward = NORTH
		if(!outward)
			continue
		var/turf/next = get_step(T, outward)
		var/turf/beyond = get_step(next, outward)
		if(istype(next, /turf/simulated/floor/exoplanet/pass) && istype(beyond, /turf/simulated/floor/exoplanet/pass) && !((next.turf_flags | beyond.turf_flags) & TURF_FLAG_NORUINS))
			approach = TRUE
	return approach

/datum/map_template/proc/clear_foothill_site(turf/center, floor_type = /turf/simulated/floor/exoplanet/pass)
	// Clear untouched template tiles and leave a dry path around the building.
	for(var/turf/T in foothill_bounds(center))
		if(istype(T, /turf/simulated/mineral/pass) || istype(T, /turf/simulated/mineral/random/high_chance/pass) || istype(T, /turf/simulated/floor/exoplanet/water/acid))
			T = T.ChangeTurf(floor_type)
		T.turf_flags |= TURF_FLAG_NORUINS

/turf/simulated/mineral/pass
	icon = 'icons/map_project/port/planet_ground.dmi'
	color = "#555878"
	mined_turf = /turf/simulated/floor/exoplanet/pass/cave

/turf/simulated/mineral/pass/rim
	color = "#bcafbf"

/turf/simulated/mineral/random/high_chance/pass
	icon = 'icons/map_project/port/planet_ground.dmi'
	color = "#555878"
	mined_turf = /turf/simulated/floor/exoplanet/pass/cave

/turf/simulated/floor/exoplanet/pass
	name = "mountain trail"
	icon = 'icons/map_project/port/planet_ground.dmi'
	icon_state = "barren0"
	color = "#e2d8d3"
	var/terrain_set = "barren"

/turf/simulated/floor/exoplanet/pass/Initialize()
	. = ..()
	icon_state = "[terrain_set][rand(0,19)]"

/turf/simulated/floor/exoplanet/pass/on_update_icon()
	ClearOverlays()
	if(LAZYLEN(decals))
		AddOverlays(decals)

/turf/simulated/floor/exoplanet/pass/frost
	icon_state = "snow0"
	terrain_set = "snow"
	color = "#c7c4bd"
	footstep_type = /singleton/footsteps/snow

/turf/simulated/floor/exoplanet/pass/cave
	name = "cave floor"
	color = "#978c9b"

/turf/simulated/floor/exoplanet/pass/cave/is_outside()
	return FALSE

/turf/simulated/floor/exoplanet/pass/cave/mouth
	name = "cave mouth"

/turf/simulated/floor/exoplanet/pass/cave/mouth/Initialize()
	. = ..()
	var/side = x < world.maxx / 2 ? "west" : "east"
	var/depth = min(x - TRANSITIONEDGE - 1, world.maxx - TRANSITIONEDGE - 1 - x)
	if(istype(get_area(src), /area/exoplanet/mountain_caves))
		desc = "The passage opens onto the foothills to the [side]."
		color = depth < 2 ? "#b4a1a0" : "#a3939c"
	else
		desc = "The trail leads into the mountain caves to the [side]."
		color = depth < 2 ? "#c4afa4" : (depth < 4 ? "#dfc5a7" : "#ffe0ad")

/turf/simulated/floor/exoplanet/pass/cave/mouth/Entered(atom/movable/AM, atom/old_loc)
	. = ..()
	if(isliving(AM) && istype(old_loc, /turf/simulated/floor/exoplanet/pass) && !istype(old_loc, /turf/simulated/floor/exoplanet/pass/cave/mouth))
		to_chat(AM, SPAN_NOTICE("[desc]"))
