GLOBAL_VAR(planet_repopulation_disabled)

/obj/overmap/visitable/sector/exoplanet
	name = "exoplanet"
	icon_state = "globe"
	sector_flags = OVERMAP_SECTOR_KNOWN
	sensor_visibility = 50
	var/area/planetary_area
	var/list/seeds = list()
	var/list/fauna_types = list()		// possible types of mobs to spawn
	var/list/megafauna_types = list() 	// possibble types of megafauna to spawn
	var/list/animals = list()
	var/max_animal_count = 0
	var/datum/gas_mixture/atmosphere
	var/list/breathgas = list()	//list of gases animals/plants require to survive
	var/badgas					//id of gas that is toxic to life here


	//DAY/NIGHT CYCLE
	var/daycycle_range = list(30 MINUTES, 40 MINUTES)
	var/daycycle = 0
	var/sun_process_interval = 1 MINUTE
	var/cloud_cover = 0
	var/sun_last_process = null // world.time

	/// 0 means midnight, 1 means noon.
	var/sun_position = 0
	/// This a multiplier used to apply to the brightness of ambient lighting.  0.3 means 30% of the brightness of the sun.
	var/sun_brightness_modifier = 0.5

	/// Sun control
	var/ambient_group_index = -1

	var/maxx
	var/maxy
	var/landmark_type = /obj/shuttle_landmark/automatic

	var/list/rock_colors = list(COLOR_ASTEROID_ROCK)
	var/list/plant_colors = list("RANDOM")
	var/grass_color
	var/surface_color = COLOR_ASTEROID_ROCK
	var/water_color = "#436499"
	var/image/skybox_image

	var/list/actors = list() //things that appear in engravings on xenoarch finds.
	var/list/species = list() //list of names to use for simple animals

	var/flora_diversity = 6				// max number of different seeds growing here
	var/has_trees = TRUE				// if large flora should be generated
	var/list/small_flora_types = list()	// seeds of 'small' flora
	var/list/big_flora_types = list()	// seeds of tree-tier flora

	var/repopulating = FALSE
	var/list/repopulate_types = list() // Species history for xenobio scanners.
	var/list/missing_animals = list()

	var/list/possible_themes = list(
		/datum/exoplanet_theme = 45,
		/datum/exoplanet_theme/radiation_bombing = 5
		)
	var/list/themes = list()
	var/mountain_pass_z
	var/list/cave_entrances

	var/list/map_generators = list()
	var/list/surface_layouts
	var/surface_layout_type

	//Flags deciding what features to pick
	var/ruin_tags_whitelist
	var/ruin_tags_blacklist
	var/features_budget = 25
	var/list/possible_features = list()
	var/list/spawned_features

	//Either a type or a list of types and weights. You must include all types if it's a list
	var/habitability_weight = HABITABILITY_LOCKED

/obj/overmap/visitable/sector/exoplanet/New(nloc, max_x, max_y, list/paired_sites)
	if (!GLOB.using_map.use_overmap)
		return

	maxx = max_x ? max_x : world.maxx
	maxy = max_y ? max_y : world.maxy

	var/planet_name = generate_planet_name()
	name = "[planet_name], \a [name]"

	planetary_area = new planetary_area()
	GLOB.using_map.area_purity_test_exempt_areas += planetary_area.type
	planetary_area.name = "Surface of [planet_name]"

	INCREMENT_WORLD_Z_SIZE
	forceMove(locate(1,1,world.maxz))

	if (LAZYLEN(possible_themes))
		var/datum/exoplanet_theme/T = pick(possible_themes)
		themes += new T
		possible_themes -= T

	for (var/datum/exoplanet_theme/T in themes)
		if (T.ruin_tags_whitelist)
			ruin_tags_whitelist |= T.ruin_tags_whitelist
		if (T.ruin_tags_blacklist)
			ruin_tags_blacklist |= T.ruin_tags_blacklist

	select_features(paired_sites)
	..()

/obj/overmap/visitable/sector/exoplanet/proc/select_features(list/paired_sites)
	possible_features.Cut()
	for(var/template_name in SSmapping.exoplanet_ruins_templates)
		var/datum/map_template/ruin/exoplanet/ruin = SSmapping.exoplanet_ruins_templates[template_name]
		if((ruin.template_flags & TEMPLATE_FLAG_RUIN_STARTS_DISALLOWED) && !paired_sites?[ruin.type])
			continue
		if(ruin_tags_whitelist && !(ruin_tags_whitelist & ruin.ruin_tags))
			continue
		if(ruin_tags_blacklist & ruin.ruin_tags)
			continue
		possible_features += ruin

/obj/overmap/visitable/sector/exoplanet/find_z_levels()
	// Two neighbouring stretches of ground. Do not register a vertical stack.
	map_z = list(z)
	INCREMENT_WORLD_Z_SIZE
	map_z += world.maxz

/obj/overmap/visitable/sector/exoplanet/proc/build_level(datum/map_template/ruin/forced_dungeon)
	prepare_surface()
	finish_surface(forced_dungeon)

/obj/overmap/visitable/sector/exoplanet/proc/prepare_surface()
	var/started = Uptime()
	generate_atmosphere()
	for (var/datum/exoplanet_theme/T in themes)
		T.adjust_atmosphere(src)
	if (atmosphere)
		//Set up gases for living things
		if (!length(breathgas))
			var/list/goodgases = atmosphere.gas.Copy()
			goodgases -= GAS_CHLORINE
			var/gasnum = min(rand(1,3), length(goodgases))
			for (var/i = 1 to gasnum)
				var/gas = pick(goodgases)
				breathgas[gas] = round(0.4*goodgases[gas], 0.1)
				goodgases -= gas
		if (!badgas)
			var/list/badgases = gas_data.gases.Copy()
			badgases -= atmosphere.gas
			badgas = pick(badgases)
	generate_flora()
	generate_map()
	var/datum/exoplanet_theme/ruined_city/city = locate() in themes
	if(city && maxx >= 220 && maxy >= 220)
		city.place_districts(src)
	if(SSticker.loading_lobby_planet)
		generate_planet_image()
	log_world("Round setup: [type] terrain and districts took [(Uptime() - started) / 10]s.")

/obj/overmap/visitable/sector/exoplanet/proc/finish_surface(datum/map_template/ruin/forced_dungeon)
	var/started = Uptime()
	var/datum/exoplanet_theme/ruined_city/city = locate() in themes
	var/fixed_landings = mountain_pass_z || (city && maxx >= 220 && maxy >= 220)
	generate_features(forced_dungeon)
	for (var/datum/exoplanet_theme/T in themes)
		T.after_map_generation(src)
	if(!fixed_landings)
		var/landings = 0
		for(var/level in site_levels())
			landings += generate_landing(2, landing_z = level)
		if(!landings)
			var/list/placed = seedRuins(site_levels(), 1, list(new /datum/map_template/ruin/landing_court), /area/exoplanet, maxx, maxy, ensure_placement = TRUE)
			if(!length(placed))
				message_admins("No room for a landing court on [name].")
	if(city && !(locate(/datum/exoplanet_theme/radiation_bombing) in themes))
		place_radiation_pockets()
	roll_weather(rand(5, 10) MINUTES)
	update_biome()
	if(daycycle)
		update_sun()
	else
		generate_daycycle()
	if(!skybox_image)
		generate_planet_image()
	START_PROCESSING(SSobj, src)
	log_world("Round setup: [type] sites, landings and environment took [(Uptime() - started) / 10]s.")

//attempt at more consistent history generation for xenoarch finds.
/obj/overmap/visitable/sector/exoplanet/proc/get_engravings()
	if (!length(actors))
		actors += pick("alien humanoid","an amorphic blob","a short, hairy being","a rodent-like creature","a robot","a primate","a reptilian alien","an unidentifiable object","a statue","a starship","unusual devices","a structure")
		actors += pick("alien humanoids","amorphic blobs","short, hairy beings","rodent-like creatures","robots","primates","reptilian aliens")

	var/engravings = "[actors[1]] \
	[pick("surrounded by","being held aloft by","being struck by","being examined by","communicating with")] \
	[actors[2]]"
	if (prob(50))
		engravings += ", [pick("they seem to be enjoying themselves","they seem extremely angry","they look pensive","they are making gestures of supplication","the scene is one of subtle horror","the scene conveys a sense of desperation","the scene is completely bizarre")]"
	engravings += "."
	return engravings

/obj/overmap/visitable/sector/exoplanet/Process(wait, tick)
	if(weather?.update(world.time))
		roll_weather(weather.starts_at - world.time)
	handle_repopulation()
	for (var/zlevel in map_z)
		maintain_atmosphere(zlevel, TRANSITIONEDGE + 1)

	if(demeter_surface)
		maintain_atmosphere(demeter_surface, TRANSITIONEDGE + 1)
	if(dauntless_surface)
		maintain_atmosphere(dauntless_surface, TRANSITIONEDGE + 1)

	// Changing ambient light visits every exterior turf. Step cloud cover separately.
	var/cover = weather ? weather.shade * (weather.strength >= 1 ? 1 : (weather.strength >= 0.5 ? 0.5 : 0)) : 0
	if(cover != cloud_cover || sun_last_process <= world.time - sun_process_interval)
		cloud_cover = cover
		update_sun()

/obj/overmap/visitable/sector/exoplanet/proc/maintain_atmosphere(zlevel, row)
	if(!atmosphere)
		return
	var/zone/Z
	var/width = surface_width(zlevel)
	var/height = surface_height(zlevel)
	for (var/i = 1 to width)
		var/turf/simulated/T = locate(i, row, zlevel)
		if (istype(T) && T.zone && length(T.zone.contents) > (width*height*0.25)) //if it's a zone quarter of zlevel, good enough odds it's planetary main one
			Z = T.zone
			break
	if (Z && !length(Z.fire_tiles) && !atmosphere.compare(Z.air)) //let fire die out first if there is one
		var/datum/gas_mixture/daddy = new() //make a fake 'planet' zone gas
		daddy.copy_from(atmosphere)
		daddy.group_multiplier = Z.air.group_multiplier
		Z.air.equalize(daddy)

/obj/overmap/visitable/sector/exoplanet/proc/generate_daycycle()
	daycycle = rand(daycycle_range[1], daycycle_range[2])
	update_sun()

/obj/overmap/visitable/sector/exoplanet/proc/solar_position(now)
	var/distance = abs((now % daycycle) / daycycle - 0.5)
	if(distance <= daylight_share / 2)
		return 1 - distance / daylight_share
	return (0.5 - distance) / (1 - daylight_share)

/obj/overmap/visitable/sector/exoplanet/proc/update_sun()
	if(sun_last_process == world.time || !daycycle)
		return
	sun_last_process = world.time
	sun_position = solar_position(world.time)

	var/low_brightness = null
	var/high_brightness = null

	var/low_color = null
	var/high_color = null
	var/min = 0
	var/max = 0

	switch(sun_position)
		if(0 to 0.40) // Night
			low_brightness = 0.01
			low_color = "#000066"

			high_brightness = 0.2
			high_color = "#66004d"
			min = 0
			max = 0.4

		if(0.40 to 0.50) // Twilight
			low_brightness = 0.2
			low_color = "#66004d"

			high_brightness = 0.5
			high_color = "#cc3300"
			min = 0.40
			max = 0.50

		if(0.50 to 0.70) // Sunrise/set
			low_brightness = 0.5
			low_color = "#cc3300"

			high_brightness = 0.8
			high_color = "#ff9933"
			min = 0.50
			max = 0.70

		if(0.70 to 1.00) // Noon
			low_brightness = 0.8
			low_color = "#ff9933"

			high_brightness = 1.0
			high_color = noon_colour
			min = 0.70
			max = 1.0

	var/interpolate_weight = (sun_position - min) / (max - min)

	var/new_brightness = Interpolate(low_brightness, high_brightness, interpolate_weight) * sun_brightness_modifier * (1 - cloud_cover)

	//We do a gradient instead of linear interpolation because linear interpolations of colours are unintuitive
	var/new_color = UNLINT(gradient(low_color, high_color, space = COLORSPACE_HSV, index=interpolate_weight))

	if(ambient_group_index > 0)
		var/datum/ambient_group/A = SSambient_lighting.ambient_groups[ambient_group_index]
		A.set_color(new_color, new_brightness)
	else
		ambient_group_index = SSambient_lighting.create_ambient_group(new_color, new_brightness)

/obj/overmap/visitable/sector/exoplanet/proc/generate_map()
	var/list/grasscolors = plant_colors.Copy()
	grasscolors -= "RANDOM"
	if (length(grasscolors))
		grass_color = pick(grasscolors)

	// During the lobby, ambient lighting processes turfs as they are created.
	if(SSticker.loading_lobby_planet)
		generate_daycycle()
	if(length(surface_layouts) && !surface_layout_type)
		surface_layout_type = pick(surface_layouts)
	for (var/datum/exoplanet_theme/T in themes)
		T.before_map_generation(src)
	for (var/zlevel in map_z)
		var/list/edges
		edges += block(locate(1, 1, zlevel), locate(TRANSITIONEDGE, maxy, zlevel))
		edges |= block(locate(maxx-TRANSITIONEDGE, 1, zlevel),locate(maxx, maxy, zlevel))
		edges |= block(locate(1, 1, zlevel), locate(maxx, TRANSITIONEDGE, zlevel))
		edges |= block(locate(1, maxy-TRANSITIONEDGE, zlevel),locate(maxx, maxy, zlevel))
		for (var/turf/T in edges)
			CHECK_TICK
			T.ChangeTurf(/turf/simulated/planet_edge)
		if(zlevel == mountain_pass_z)
			if(load_foothills())
				continue
			mountain_pass_z = null
		else if(mountain_pass_z && zlevel == map_z[2])
			if(load_mountain_caves())
				continue
		var/padding = TRANSITIONEDGE
		for (var/map_type in map_generators)
			if (ispath(map_type, /datum/random_map/noise/exoplanet))
				new map_type(null,padding,padding,zlevel,maxx-padding,maxy-padding,0,1,1,planetary_area, plant_colors)
			else
				new map_type(null,1,1,zlevel,maxx,maxy,0,1,1,planetary_area)

/obj/overmap/visitable/sector/exoplanet/proc/site_levels()
	return mountain_pass_z ? list(mountain_pass_z) : map_z

/obj/overmap/visitable/sector/exoplanet/proc/generate_features(datum/map_template/ruin/forced_dungeon)
	spawned_features = seedRuins(site_levels(), features_budget, possible_features, /area/exoplanet, maxx, maxy, cave_entrances = cave_entrances)
	var/datum/map_template/ruin/entrance = forced_dungeon
	if(!entrance && prob(35))
		entrance = SSmapping.map_templates["Groomlake entrance"]
	if(entrance?.handcrafted_dungeon)
		var/list/placed = seedRuins(site_levels(), 1, list(entrance), /area/exoplanet, maxx, maxy, ensure_placement = !!forced_dungeon, cave_entrances = cave_entrances)
		if(length(placed))
			LAZYADD(spawned_features, entrance)
	if(cave_entrances)
		place_cave_sites()

/obj/overmap/visitable/sector/exoplanet/proc/update_biome()
	for (var/datum/seed/S in seeds)
		adapt_seed(S)

	for (var/mob/living/simple_animal/A in animals)
		adapt_animal(A)

/obj/landmark/exoplanet_spawn/Initialize()
	..()
	return INITIALIZE_HINT_LATELOAD

/obj/landmark/exoplanet_spawn/LateInitialize(mapload)
	var/obj/overmap/visitable/sector/exoplanet/E = planet_for_level(z)
	if (istype(E))
		do_spawn(E)

// Places shuttle navpoints without clearing ruins or built structures.
/obj/overmap/visitable/sector/exoplanet/proc/generate_landing(num = 1, override_density = TRUE, landing_z)
	. = 0
	var/edge = TRANSITIONEDGE + LANDING_ZONE_RADIUS
	if (!length(map_z) || maxx - edge < edge || maxy - edge < edge)
		return 0
	if(!landing_z)
		landing_z = map_z[length(map_z)]

	// Try the clearings across a fixed map before resorting to rock removal.
	var/list/centers
	var/fixed_surface = ispath(surface_layout_type, /datum/surface_layout/template)
	if(fixed_surface)
		centers = list()
		for(var/i = edge + 1 to maxx - edge - 1 step LANDING_ZONE_RADIUS)
			for(var/j = edge + 1 to maxy - edge - 1 step LANDING_ZONE_RADIUS)
				centers += locate(i, j, landing_z)

	for (var/attempts = length(centers) + 30 * num; attempts > 0 && num > 0; attempts--)
		var/turf/center = length(centers) ? pick_n_take(centers) : locate(rand(edge, maxx - edge), rand(edge, maxy - edge), landing_z)
		if (!center)
			continue

		var/area/exoplanet/landing_area = get_area(center)
		if (!istype(landing_area))
			continue
		var/list/footprint = block(locate(center.x - LANDING_ZONE_RADIUS, center.y - LANDING_ZONE_RADIUS, landing_z),
			locate(center.x + LANDING_ZONE_RADIUS, center.y + LANDING_ZONE_RADIUS, landing_z))
		var/allow_rock_clearing = override_density && attempts <= 10 * num
		var/list/rocks_to_clear = list()
		var/valid = TRUE
		for (var/turf/check in footprint)
			if (get_area(check) != landing_area || (check.turf_flags & TURF_FLAG_NORUINS) || (locate(/obj/shuttle_landmark) in check))
				valid = FALSE
				break
			if(fixed_surface && (is_surface_liquid(check) || (locate(/obj/quicksand) in check)))
				valid = FALSE
				break
			for (var/obj/obstacle in check)
				if (obstacle.density)
					valid = FALSE
					break
			if (!valid)
				break
			if (check.density)
				var/turf/base_type = get_base_turf_by_area(check)
				if (!allow_rock_clearing || !istype(check, /turf/simulated/mineral) || !base_type || initial(base_type.density))
					valid = FALSE
					break
				rocks_to_clear += check
		if (!valid)
			continue

		var/landing_x = center.x
		var/landing_y = center.y
		for (var/turf/rock in rocks_to_clear)
			rock.ChangeTurf(get_base_turf_by_area(rock))

		center = locate(landing_x, landing_y, landing_z)
		new landmark_type(center)
		.++
		num--


/obj/overmap/visitable/sector/exoplanet/get_scan_data(mob/user)
	. = ..()
	var/list/extra_data = list()
	if (atmosphere)
		if (user.skill_check(SKILL_DEVICES, SKILL_TRAINED))
			var/list/gases = list()
			for (var/g in atmosphere.gas)
				if (atmosphere.gas[g] > atmosphere.total_moles * 0.05)
					gases += gas_data.name[g]
				else if(g == GAS_CHLORINE)
					gases += "trace chlorine"
			extra_data += "Atmosphere composition: [english_list(gases)]"
			var/inaccuracy = rand(8,12)/10
			extra_data += "Atmosphere pressure [atmosphere.return_pressure()*inaccuracy] kPa, temperature [atmosphere.temperature*inaccuracy] K"
		else if (user.skill_check(SKILL_DEVICES, SKILL_BASIC))
			extra_data += "Atmosphere present"
		extra_data += ""

	if (length(seeds) && user.skill_check(SKILL_DEVICES, SKILL_BASIC))
		extra_data += "Xenoflora detected"

	if (length(animals) && user.skill_check(SKILL_DEVICES, SKILL_BASIC))
		extra_data += "Life traces detected"

	if (LAZYLEN(spawned_features) && user.skill_check(SKILL_DEVICES, SKILL_TRAINED))
		var/ruin_num = 0
		for (var/datum/map_template/ruin/exoplanet/R in spawned_features)
			if (!(R.ruin_tags & RUIN_NATURAL))
				ruin_num++
		if (ruin_num)
			extra_data += "<br>[ruin_num] possible artificial structure\s detected."

	for (var/datum/exoplanet_theme/T in themes)
		if (T.get_sensor_data())
			extra_data += T.get_sensor_data()
	. += jointext(extra_data, "<br>")

/obj/overmap/visitable/sector/exoplanet/proc/get_surface_color()
	return surface_color

/area/exoplanet
	name = "\improper Planetary surface"
	ambience = list(
		'sound/effects/wind/wind_2_1.ogg',
		'sound/effects/wind/wind_2_2.ogg',
		'sound/effects/wind/wind_3_1.ogg',
		'sound/effects/wind/wind_4_1.ogg',
		'sound/effects/wind/wind_4_2.ogg',
		'sound/effects/wind/wind_5_1.ogg'
	)
	always_unpowered = TRUE
	area_flags = AREA_FLAG_EXTERNAL
	planetary_surface = TRUE

#include "surface_weather.dm"
