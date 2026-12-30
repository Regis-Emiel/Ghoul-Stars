
#define FLOOR_VALUE 0
#define WALL_VALUE 1
#define DOOR_VALUE 3
#define ROAD_VALUE 10
#define ARTIFACT_VALUE 11

#define TRANSLATE_COORD(X,Y) ((((Y) - 1) * limit_x) + (X))

/datum/exoplanet_theme/ruined_city
	name = "Ruined City"
	ruin_tags_whitelist = RUIN_ALIEN|RUIN_NATURAL|RUIN_WRECK|RUIN_HABITAT
	sub_themes = list(/datum/exoplanet_theme/robotic_guardians)
	var/spooky_ambience = list(
		'sound/ambience/ominous1.ogg',
		'sound/ambience/ominous2.ogg',
		'sound/ambience/ominous3.ogg'
		)

/datum/exoplanet_theme/ruined_city/before_map_generation(obj/overmap/visitable/sector/exoplanet/E)
	var/fixed_blocks = E.maxx >= 220 && E.maxy >= 220
	for (var/zlevel in E.map_z)
		var/datum/random_map/city/blocks = new(null,1,1,zlevel,E.maxx,E.maxy,1,1,1, E.planetary_area)
		blocks.apply_to_map(fixed_blocks && zlevel == E.map_z[2], fixed_blocks && zlevel == E.map_z[1])

	if (prob(50))
		var/datum/exoplanet_theme/robotic_guardians/T = new /datum/exoplanet_theme/robotic_guardians
		E.themes += T
		E.possible_themes -= /datum/exoplanet_theme/robotic_guardians

		T.before_map_generation(E)

/datum/exoplanet_theme/ruined_city/proc/place_districts(obj/overmap/visitable/sector/exoplanet/planet)
	// Centre the courts on road junctions. Leave the middle blocks free for larger ruins.
	var/west = planet.map_z[1]
	var/east = planet.map_z[2]
	place_block("court", 62, 62, west)
	place_block("court", 170, 170, east)
	place_block("pad", 170, 62, west)
	// The clinic opens west onto the junction at (62,89).
	place_block("clinic", 73, 89, east, /datum/map_template/groomlake/city_laboratory)
	place_block("hab", 130, 130, west, /datum/map_template/groomlake/city_hab)

/datum/exoplanet_theme/ruined_city/proc/place_block(block_name, x, y, level, stair_destination)
	var/datum/map_template/city_block/site = new(list("maps/random_ruins/exoplanet_ruins/city/[block_name].dmm"), block_name)
	site.stair_destination = stair_destination
	if(!site.load(locate(x, y, level), TRUE))
		CRASH("Failed to load city block [block_name] at [x],[y],[level]")

/datum/map_template/city_block
	template_flags = TEMPLATE_FLAG_CLEAR_CONTENTS | TEMPLATE_FLAG_NO_RUINS
	var/stair_destination

/datum/map_template/ruin/landing_court
	name = "Landing court"
	mappaths = list("maps/random_ruins/exoplanet_ruins/city/court.dmm")
	template_flags = TEMPLATE_FLAG_CLEAR_CONTENTS | TEMPLATE_FLAG_NO_RUINS | TEMPLATE_FLAG_ALLOW_DUPLICATES

/datum/map_template/city_block/init_atoms(list/atoms)
	..()
	if(!stair_destination)
		return
	var/obj/effect/map_effect/portal/cave_stairs/stairs = locate() in atoms
	stairs?.open_dungeon(stair_destination)
	var/obj/effect/map_effect/portal/cave_stairs/landing = stairs?.counterpart
	if(!landing || landing.counterpart != stairs || !landing.clear_landing())
		CRASH("Failed to link the [name] stairs.")

/datum/map_template/groomlake/city_laboratory
	name = "Medicae laboratory"
	mappaths = list("maps/random_ruins/exoplanet_ruins/city/laboratory.dmm")
	base_turf_for_zs = /turf/simulated/floor/warhammer/ceramic/surgery2

/area/city_laboratory
	name = "Medicae laboratory"
	always_unpowered = TRUE

/obj/shuttle_landmark/automatic/city
	name = "Landing court"

/obj/shuttle_landmark/automatic/city/small
	name = "Light shuttle pad"

/obj/shuttle_landmark/automatic/city/small/is_valid(datum/shuttle/shuttle, turf/anchor)
	if(!..())
		return FALSE
	var/turf/origin = get_turf(shuttle.current_location)
	for(var/area/A in shuttle.shuttle_area)
		for(var/turf/T in A)
			if(abs(T.x - origin.x) > 10 || abs(T.y - origin.y) > 10)
				return FALSE
	return TRUE

/datum/exoplanet_theme/ruined_city/after_map_generation(obj/overmap/visitable/sector/exoplanet/E)
	var/area/A = E.planetary_area
	LAZYDISTINCTADD(A.ambience, spooky_ambience)

/datum/exoplanet_theme/ruined_city/get_sensor_data()
	return "Extensive artificial structures detected on the surface."

/datum/exoplanet_theme/ruined_city/get_planet_image_extra()
	return image('icons/skybox/planet.dmi', "ruins")

/datum/random_map/city
	descriptor = "ruined city"
	initial_wall_cell = 0
	initial_cell_char = -1
	var/max_building_size = 8	//Size of buildings in tiles. Must be odd number for building generation to work properly.
	var/buildings_number = 3	//Buildings per block
	var/list/blocks_x = list(TRANSITIONEDGE + 1)	//coordinates for start of blocs
	var/list/blocks_y = list(TRANSITIONEDGE + 1)
	var/list/building_types = list(
		/datum/random_map/maze/concrete = 90,
		/datum/random_map/maze/lab = 1
		)
	var/list/building_maps

/datum/random_map/city/generate_map()
	var/block_size = buildings_number * max_building_size + 3
	// Leave room for the final three-tile road on each axis.
	for(var/x = blocks_x[1] + block_size; x < limit_x - TRANSITIONEDGE - 1; x += block_size)
		blocks_x += x
	for(var/y = blocks_y[1] + block_size; y < limit_y - TRANSITIONEDGE - 1; y += block_size)
		blocks_y += y
	blocks_x += limit_x - TRANSITIONEDGE - 1
	blocks_y += limit_y - TRANSITIONEDGE - 1

	//Draw roads
	for (var/x in blocks_x)
		for (var/y = 1 to limit_y)
			map[TRANSLATE_COORD(x-1,y)] = ROAD_VALUE
			map[TRANSLATE_COORD(x,y)] = ROAD_VALUE
			map[TRANSLATE_COORD(x+1,y)] = ROAD_VALUE
	for (var/y in blocks_y)
		for (var/x = 1 to limit_x)
			map[TRANSLATE_COORD(x,y-1)] = ROAD_VALUE
			map[TRANSLATE_COORD(x,y)] = ROAD_VALUE
			map[TRANSLATE_COORD(x,y+1)] = ROAD_VALUE

	//Place buildings
	for (var/i = 1 to length(blocks_x) - 1)
		for (var/j = 1 to length(blocks_y) - 1)
			for (var/k = 0 to buildings_number - 1)
				for (var/l = 0 to buildings_number - 1)
					var/building_x = blocks_x[i] + 2 + max_building_size * k
					var/building_y = blocks_y[j] + 2 + max_building_size * l
					var/building_size_x = pick(7,9,9,11,11,11)
					var/building_size_y = pick(7,9,9,11,11,11)
					if (building_x + building_size_x >= limit_x - TRANSITIONEDGE)
						continue
					if (building_y + building_size_y >= limit_y - TRANSITIONEDGE)
						continue
					var/building_type = pickweight(building_types)
					var/datum/random_map/building = new building_type(null, building_x, building_y, origin_z, building_size_x, building_size_y, 1, 1, 1, use_area)
					LAZYADD(building_maps, building) // They're applied later to let buildings handle their own shit
	return 1

/datum/random_map/city/get_appropriate_path(value)
	if (value == ROAD_VALUE)
		return /turf/simulated/floor/exoplanet/concrete/reinforced/road

/datum/random_map/city/get_additional_spawns(value, turf/T)
	if(value != ROAD_VALUE || (T.x in blocks_x) || (T.y in blocks_y))
		return
	// Leave the full width of the cobbles across junctions.
	var/side_x = ((T.x - 1) in blocks_x) ? EAST : (((T.x + 1) in blocks_x) ? WEST : 0)
	var/side_y = ((T.y - 1) in blocks_y) ? NORTH : (((T.y + 1) in blocks_y) ? SOUTH : 0)
	if(side_x && side_y)
		return
	if(side_x || side_y)
		T.set_dir(side_x ? side_x : side_y)
		T.icon_state = "kerb[pick(1, 1, 2, 2, 3, 4, 5, 6)]"

/datum/random_map/city/apply_to_map(has_clinic = FALSE, has_hab = FALSE)
	..()
	for (var/datum/random_map/building in building_maps)
		// The largest maze can spill three tiles into the street outside the clinic.
		if(has_clinic && building.origin_x < 64 && building.origin_x + building.limit_x > 61 && building.origin_y <= 90 && building.origin_y + building.limit_y > 88)
			continue
		// Reserve the block between roads 116 and 143, including the west entrance.
		if(has_hab && building.origin_x < 142 && building.origin_x + building.limit_x > 115 && building.origin_y >= 118 && building.origin_y < 142)
			continue
		building.apply_to_map()

	// Oversized buildings sometimes swallow the pavement.
	for(var/x in blocks_x)
		for(var/y in blocks_y)
			for(var/offset in list(-1, 1))
				var/turf/T = locate(x + offset, y + 2 * offset, origin_z)
				if(istype(T, /turf/simulated/floor/exoplanet/concrete/reinforced/road) && prob(65))
					var/obj/structure/delta_ruin/lamp/lamp = new(T)
					lamp.icon_state = pick("stolb-broken", "stolb-empty")

// Buildings

//Generic ruin
/datum/random_map/maze/concrete
	var/salvage_placed = FALSE
	wall_type = /turf/simulated/wall/concrete/city
	floor_type = /turf/simulated/floor/exoplanet/concrete/reinforced
	preserve_map = 0

/datum/random_map/maze/concrete/New()
	if(prob(35))
		wall_type = /turf/simulated/wall/concrete/city/stone
	..()

/datum/random_map/maze/concrete/get_appropriate_path(value)
	if (value == WALL_VALUE)
		if (prob(80))
			return wall_type
		else
			return /turf/simulated/floor/exoplanet/concrete/reinforced/damaged
	return ..()

/datum/random_map/maze/concrete/get_additional_spawns(value, turf/simulated/floor/T)
	if (!istype(T))
		return
	if(value == FLOOR_VALUE && !salvage_placed && prob(1))
		salvage_placed = TRUE
		new /obj/random/loot/city_salvage(T)
		return
	if (prob(4))
		new/obj/item/remains/xeno/charred(T)
	else if (prob(T.broken ? 45 : 6))
		new/obj/structure/rubble/house(T)

/obj/random/loot/city_salvage
	name = "ruined city salvage"

/obj/random/loot/city_salvage/spawn_choices()
	return list(
		/obj/item/stack/medical/bruise_pack = 6,
		/obj/item/stack/medical/ointment = 4,
		/obj/item/device/flashlight = 4,
		/obj/item/cell/standard = 4,
		/obj/item/crowbar = 3,
		/obj/item/reagent_containers/hypospray/autoinjector/coagulant = 3,
		/obj/item/storage/pill_bottle/dylovene = 3,
		/obj/item/spacecash/bundle/c20 = 3,
		/obj/item/rnd/eng3 = 2,
		/obj/item/rnd/power3 = 2,
		/obj/item/exploration_loot/sealed_enve = 1,
		/obj/item/exploration_loot/guard_diary = 1
	)

//Artifact containment lab
/turf/simulated/wall/containment
	paint_color = COLOR_GRAY20

/turf/simulated/wall/containment/New(newloc)
	..(newloc,MATERIAL_CONCRETE, MATERIAL_ALIENALLOY)

/datum/random_map/maze/lab
	wall_type =  /turf/simulated/wall/containment
	floor_type = /turf/simulated/floor/fixed/alium
	preserve_map = 0
	var/artifacts_to_spawn = 1

/datum/random_map/maze/lab/New(seed, tx, ty, tz, tlx, tly, do_not_apply, do_not_announce, never_be_priority = 0)
	if (prob(10))
		artifacts_to_spawn = rand(2,3)
	..()

/datum/random_map/maze/lab/generate_map()
	..()
	for (var/x in 1 to limit_x - 1)
		for (var/y in 1 to limit_y - 1)
			var/value = map[get_map_cell(x,y)]
			if (value != FLOOR_VALUE)
				continue
			var/list/neighbors = list()
			for (var/offset in list(list(0,1), list(0,-1), list(1,0), list(-1,0)))
				var/char = map[get_map_cell(x + offset[1], y + offset[2])]
				if (char == FLOOR_VALUE || char == DOOR_VALUE)
					neighbors.Add(get_map_cell(x + offset[1], y + offset[2]))
			if (length(neighbors) != 1)
				continue

			map[neighbors[1]] = DOOR_VALUE
			if (artifacts_to_spawn)
				map[get_map_cell(x,y)] = ARTIFACT_VALUE
				artifacts_to_spawn--
	// Even coordinates always lead into the maze.
	var/entrance_x = pick(1, limit_x)
	var/entrance_y = pick(1, limit_y)
	if(prob(50))
		entrance_x = rand(1, (limit_x - 1) / 2) * 2
	else
		entrance_y = rand(1, (limit_y - 1) / 2) * 2
	map[get_map_cell(entrance_x,entrance_y)] = DOOR_VALUE

/datum/random_map/maze/lab/get_appropriate_path(value)
	if (value == ARTIFACT_VALUE)
		return floor_type
	if (value == DOOR_VALUE)
		return floor_type
	. = ..()

/datum/random_map/maze/lab/get_additional_spawns(value, turf/simulated/floor/T)
	if (!istype(T))
		return

	if (value == DOOR_VALUE)
		new/obj/machinery/door/airlock/alien(T)
		return

	if (value == ARTIFACT_VALUE)
		var/datum/artifact_find/A = new()
		new A.artifact_find_type(T)
		qdel(A)
		return

	if (value == FLOOR_VALUE)
		if (prob(20))
			new/obj/structure/rubble/lab(T)
		if (prob(20))
			new/obj/item/remains/xeno/charred(T)


#undef TRANSLATE_COORD

/turf/simulated/wall/concrete/city
	var/finish = "masonry"

/turf/simulated/wall/concrete/city/stone
	finish = "stone"

/turf/simulated/wall/concrete/city/on_update_icon()
	if(!density || paint_color || stripe_color || reinf_material || material?.name != MATERIAL_CONCRETE)
		icon = initial(icon)
		icon_state = "blank"
		return ..()
	ClearOverlays()
	var/junction = 0
	for(var/direction in GLOB.cardinal)
		if(istype(get_step(src, direction), /turf/simulated/wall))
			junction |= direction
	icon = 'icons/map_project/port/planet_city.dmi'
	icon_state = "[finish][junction]"
	if(get_damage_value())
		if(!damage_overlays[1])
			generate_overlays()
		var/index = round(get_damage_percentage() * length(damage_overlays) / 100) + 1
		AddOverlays(damage_overlays[clamp(index, 1, length(damage_overlays))])

/turf/simulated/floor/exoplanet/concrete/reinforced
	name = "reinforced concrete"
	desc = "Stone-like artificial material. It has been reinforced with an unknown compound."
	icon = 'icons/map_project/port/planet_city.dmi'
	icon_state = "floor1"

/turf/simulated/floor/exoplanet/concrete/reinforced/Initialize()
	. = ..()
	if(icon_state == initial(icon_state))
		icon_state = "[copytext(icon_state, 1, -1)][pick(1, 1, 1, 2, 2, 3, 4, 5, 6)]"

/turf/simulated/floor/exoplanet/concrete/reinforced/road
	icon_state = "road1"

/turf/simulated/floor/exoplanet/concrete/reinforced/damaged
	icon_state = "breach1"
	broken = TRUE

/obj/structure/rubble/house/on_update_icon()
	ClearOverlays()
	if(icon != 'icons/map_project/port/planet_city.dmi')
		icon = 'icons/map_project/port/planet_city.dmi'
		icon_state = "rubble[rand(1,6)]"
	if(lootleft)
		AddOverlays(image('icons/obj/structures/rubble.dmi', "twinkle[rand(1,3)]"))

/obj/item/remains/xeno/charred
	color = COLOR_DARK_GRAY
