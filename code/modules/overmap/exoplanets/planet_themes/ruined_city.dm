/obj/overmap/visitable/sector/exoplanet/ruined_city
	name = "ruined city"
	desc = "Streets run for miles between the shells of buildings."
	planetary_area = /area/exoplanet/ruined_city
	possible_themes = list(/datum/exoplanet_theme/ruined_city)
	habitability_weight = HABITABILITY_LOCKED
	has_trees = FALSE
	flora_diversity = 0
	fauna_types = list(/mob/living/simple_animal/planetary/vault_mauler)
	surface_layouts = list(
		/datum/surface_layout/template/city/snow/canal_wards,
		/datum/surface_layout/template/city/snow/radial_square,
		/datum/surface_layout/template/city/snow/escarpment,
		/datum/surface_layout/template/city/snow/outer_ring,
		/datum/surface_layout/template/city/barren/long_concourse,
		/datum/surface_layout/template/city/barren/impact_basin,
		/datum/surface_layout/template/city/barren/terraces,
		/datum/surface_layout/template/city/barren/old_citadel
	)
	map_generators = list(/datum/random_map/noise/exoplanet/city, /datum/random_map/noise/ore/poor)
	weather_types = list(/datum/surface_weather/clear = 70, /datum/surface_weather/dust = 30)
	var/list/dens = list()

/obj/overmap/visitable/sector/exoplanet/ruined_city/New(nloc, max_x, max_y, list/paired_sites)
	// Choose the climate before the surface area and atmosphere are created.
	surface_layout_type = pick(surface_layouts)
	if(ispath(surface_layout_type, /datum/surface_layout/template/city/snow))
		planetary_area = /area/exoplanet/snow
		map_generators = list(/datum/random_map/noise/exoplanet/city/snow, /datum/random_map/noise/ore/poor)
		color = "#dcdcdc"
		surface_color = "#e8faff"
		water_color = "#b5dfeb"
		set_snow_weather()
	..()

/obj/overmap/visitable/sector/exoplanet/ruined_city/generate_atmosphere()
	..()
	if(ispath(surface_layout_type, /datum/surface_layout/template/city/snow))
		set_snow_temperature()

/obj/overmap/visitable/sector/exoplanet/ruined_city/generate_flora()
	return

/area/exoplanet/ruined_city
	base_turf = /turf/simulated/floor/exoplanet/barren

/datum/random_map/noise/exoplanet/city
	descriptor = "ruined city"
	land_type = /turf/simulated/floor/exoplanet/barren
	flora_prob = 0
	large_flora_prob = 0
	fauna_prob = 0

/datum/random_map/noise/exoplanet/city/snow
	land_type = /turf/simulated/floor/exoplanet/snow
	water_type = /turf/simulated/floor/exoplanet/ice

/datum/surface_layout/template/city
	// Block centres on the two adjoining 235-tile sheets, measured from the north-west.
	var/list/districts

/datum/surface_layout/template/city/snow/canal_wards
	terrain_file = 'maps/planets/ruined_city/snow/canal_wards.txt'
	districts = list(
		list("court", 56, 68),
		list("court", 398, 165),
		list("pad", 132, 189),
		list("clinic", 284, 89),
		list("hab", 127, 52),
		list("hab_row", 192, 126),
		list("lodgings", 351, 47)
	)

/datum/surface_layout/template/city/snow/radial_square
	terrain_file = 'maps/planets/ruined_city/snow/radial_square.txt'
	districts = list(
		list("court", 124, 117),
		list("court", 345, 116),
		list("pad", 36, 40),
		list("clinic", 407, 62),
		list("hab", 60, 171),
		list("hab_row", 191, 50),
		list("lodgings", 272, 164)
	)

/datum/surface_layout/template/city/snow/escarpment
	terrain_file = 'maps/planets/ruined_city/snow/escarpment.txt'
	districts = list(
		list("court", 73, 178),
		list("court", 422, 62),
		list("pad", 353, 180),
		list("clinic", 178, 106),
		list("hab", 311, 60),
		list("hab_row", 110, 62),
		list("lodgings", 418, 150)
	)

/datum/surface_layout/template/city/snow/outer_ring
	terrain_file = 'maps/planets/ruined_city/snow/outer_ring.txt'
	districts = list(
		list("court", 48, 115),
		list("court", 416, 118),
		list("pad", 200, 44),
		list("clinic", 314, 174),
		list("hab", 156, 121),
		list("hab_row", 99, 191),
		list("lodgings", 376, 94)
	)

/datum/surface_layout/template/city/barren/long_concourse
	terrain_file = 'maps/planets/ruined_city/barren/long_concourse.txt'
	districts = list(
		list("court", 55, 167),
		list("court", 389, 68),
		list("pad", 209, 65),
		list("clinic", 301, 80),
		list("hab", 161, 166),
		list("hab_row", 88, 98),
		list("lodgings", 379, 146)
	)

/datum/surface_layout/template/city/barren/impact_basin
	terrain_file = 'maps/planets/ruined_city/barren/impact_basin.txt'
	districts = list(
		list("court", 94, 58),
		list("court", 392, 171),
		list("pad", 83, 185),
		list("clinic", 297, 54),
		list("hab", 155, 107),
		list("hab_row", 44, 88),
		list("lodgings", 365, 86)
	)

/datum/surface_layout/template/city/barren/terraces
	terrain_file = 'maps/planets/ruined_city/barren/terraces.txt'
	districts = list(
		list("court", 198, 179),
		list("court", 299, 46),
		list("pad", 48, 76),
		list("clinic", 373, 127),
		list("hab", 107, 127),
		list("hab_row", 180, 86),
		list("lodgings", 424, 76)
	)

/datum/surface_layout/template/city/barren/old_citadel
	terrain_file = 'maps/planets/ruined_city/barren/old_citadel.txt'
	districts = list(
		list("court", 112, 119),
		list("court", 347, 109),
		list("pad", 405, 191),
		list("clinic", 54, 76),
		list("hab", 299, 162),
		list("hab_row", 168, 53),
		list("lodgings", 371, 43)
	)

/datum/exoplanet_theme/ruined_city
	name = "Ruined City"
	ruin_tags_whitelist = RUIN_ALIEN|RUIN_NATURAL|RUIN_WRECK|RUIN_HABITAT
	var/spooky_ambience = list(
		'sound/ambience/ominous1.ogg',
		'sound/ambience/ominous2.ogg',
		'sound/ambience/ominous3.ogg'
		)

/datum/exoplanet_theme/ruined_city/proc/place_districts(obj/overmap/visitable/sector/exoplanet/ruined_city/planet)
	var/datum/surface_layout/template/city/layout = new planet.surface_layout_type()
	var/width = planet.maxx - 2 * TRANSITIONEDGE - 1
	var/height = planet.maxy - 2 * TRANSITIONEDGE - 1
	for(var/list/block in layout.districts)
		var/level = planet.map_z[block[2] < 235 ? 1 : 2]
		var/x = TRANSITIONEDGE + 1 + round((block[2] % 235 + 0.5) * width / 235)
		var/y = planet.maxy - TRANSITIONEDGE - 1 - round((block[3] + 0.5) * height / 235)
		var/stairs = null
		switch(block[1])
			if("clinic")
				stairs = /datum/map_template/groomlake/city_laboratory
			if("hab")
				stairs = /datum/map_template/groomlake/city_hab
		place_block(block[1], x, y, level, stairs)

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

/datum/exoplanet_theme/ruined_city/after_map_generation(obj/overmap/visitable/sector/exoplanet/ruined_city/E)
	var/area/A = E.planetary_area
	LAZYDISTINCTADD(A.ambience, spooky_ambience)
	for(var/turf/den in E.dens)
		if(den.type == A.base_turf)
			E.spawn_animals(/mob/living/simple_animal/planetary/vault_mauler, den, TRUE)
	E.dens.Cut()

/datum/exoplanet_theme/ruined_city/get_sensor_data()
	return "Extensive ruins and localised radiation detected on the surface."

/datum/exoplanet_theme/ruined_city/get_planet_image_extra()
	return image('icons/skybox/planet.dmi', "ruins")

/datum/surface_brush/city
	var/symbol

/datum/surface_layout/template/city/terrain_key()
	var/list/key = ..()
	var/datum/surface_brush/plain/ground = key["."]
	ground.grass_chance = 0
	key["i"] = new /datum/surface_brush/ice
	var/list/tiles = list(
		"=:^v<>L" = /turf/simulated/floor/exoplanet/concrete/reinforced/road,
		"#" = /turf/simulated/wall/concrete/city,
		"%" = /turf/simulated/wall/concrete/city/stone,
		"fSo" = /turf/simulated/floor/exoplanet/concrete/reinforced,
		"dj" = /turf/simulated/floor/exoplanet/concrete/reinforced/damaged,
		"X" = /turf/simulated/wall/containment,
		"ab+t" = /turf/simulated/floor/fixed/alium,
		"n" = null
	)
	for(var/symbols in tiles)
		for(var/i = 1 to length(symbols))
			var/datum/surface_brush/city/B = new
			B.symbol = copytext(symbols, i, i + 1)
			B.ground = tiles[symbols]
			key[B.symbol] = B
	return key

/datum/random_map/noise/exoplanet/city/get_additional_spawns(value, turf/T)
	var/datum/surface_brush/city/B = layout?.patches[get_map_cell(T.x - origin_x + 1, T.y - origin_y + 1)]
	if(!istype(B))
		return ..()
	// Keep the small containment labs intact. The marked aisles never roll rubble.
	if(B.symbol in list("X", "a", "b", "+", "t"))
		T.turf_flags |= TURF_FLAG_NORUINS
	switch(B.symbol)
		if(":")
			// Preserve the centre of the through streets and the entrances to mapped blocks.
			T.turf_flags |= TURF_FLAG_NORUINS
		if("^", "v", "<", ">")
			var/static/list/facing = list("^" = NORTH, "v" = SOUTH, "<" = WEST, ">" = EAST)
			T.set_dir(facing[B.symbol])
			T.icon_state = "kerb[pick(1, 1, 2, 2, 3, 4, 5, 6)]"
		if("L")
			var/obj/structure/delta_ruin/lamp/lamp = new(T)
			lamp.icon_state = pick("stolb-broken", "stolb-empty")
		if("S")
			// One salvage roll per shell, independent of the site's feature budget.
			if(prob(35))
				new /obj/random/loot/city_salvage(T)
		if("f", "d")
			if(prob(4))
				new /obj/item/remains/xeno/charred(T)
			else if(prob(B.symbol == "d" ? 45 : 6))
				new /obj/structure/rubble/house(T)
		if("+")
			new /obj/machinery/door/airlock/alien(T)
		if("t")
			var/datum/artifact_find/A = new()
			new A.artifact_find_type(T)
		if("a")
			if(prob(20))
				new /obj/structure/rubble/lab(T)
			if(prob(20))
				new /obj/item/remains/xeno/charred(T)
		if("n")
			var/obj/overmap/visitable/sector/exoplanet/ruined_city/planet = planet_for_level(T.z)
			planet.dens += T
			return ..()
	return TRUE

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
