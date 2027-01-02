/obj/overmap/visitable/sector/exoplanet
	// Count generated flora across both surface levels. Ruin predators have their own landmarks.
	var/ambush_percent
	var/ambush_progress = 0
	var/next_ambush
	var/list/native_plants = list()
	var/list/common_plants = list()
	var/list/native_trees = list()
	var/list/common_trees = list()
	var/list/predatory_plants = list()
	var/list/predator_weights = list()
	var/list/predator_names = list()

/obj/overmap/visitable/sector/exoplanet/proc/generate_flora()
	ambush_percent = rand(2, 4)
	next_ambush = rand(1, 100)
	select_predators()
	draw_flora(native_plants, plant_catalogue(), rand(flora_diversity - 1, flora_diversity + 1))
	draw_flora(common_plants, list(
		new /datum/seed/grass,
		new /datum/seed/flower,
		wild_plant("chickweed", "grass", "grass", "#72aa51", list(/datum/reagent/nutriment = list(2))),
		wild_plant("silverweed", "grass", "ambrosia", "#c1c8a5", list(/datum/reagent/nutriment = list(1)), growth = "root"),
		wild_plant("sorrel", "bush", "ambrosia", "#a4ac60", list(/datum/reagent/nutriment = list(1), /datum/reagent/water = list(1))),
		wild_plant("clover", "flower3", "flower3", "#ca7e97", list(/datum/reagent/nutriment = list(1))),
		wild_plant("milfoil", "flower2", "flower2", "#f2e4c2", list(/datum/reagent/nutriment = list(1))),
		wild_plant("campion", "flower4", "flower4", "#d997b3", list(/datum/reagent/nutriment = list(1)))
	), 2)
	small_flora_types = native_plants + common_plants
	if(has_trees)
		draw_flora(native_trees, tree_catalogue(), rand(1, 2))
		draw_flora(common_trees, list(
			wild_tree("beech", "nuts", "#b79561", list(/datum/reagent/nutriment = list(1))),
			wild_tree("box", "resin", "#c39754", list(/datum/reagent/resinpulp = list(1))),
			wild_tree("elm", "stalk", "#ac8d65", list(/datum/reagent/woodpulp = list(2)))
		), 1)
		big_flora_types = native_trees + common_trees

	// Apply the local climate without randomising the named species' chemistry.
	var/pressure = atmosphere.return_pressure()
	for(var/datum/seed/S in small_flora_types + big_flora_types)
		S.name = "new line"
		S.set_trait(TRAIT_IDEAL_HEAT, atmosphere.temperature)
		S.set_trait(TRAIT_LOWKPA_TOLERANCE, max(0, pressure - 30))
		S.set_trait(TRAIT_HIGHKPA_TOLERANCE, pressure + 30)
		S.update_growth_stages()

/obj/overmap/visitable/sector/exoplanet/proc/draw_flora(list/selected, list/catalogue, count)
	// At most one source of morphia or sedative in the local flora.
	var/list/rare = list()
	for(var/datum/seed/S in catalogue)
		if(S.chems[/datum/reagent/tramadol] || S.chems[/datum/reagent/soporific])
			rare += S
	if(length(rare))
		catalogue -= rare
		if(prob(30))
			selected += pick(rare)
			count--
	count = min(count, length(catalogue))
	for(var/i = 1 to count)
		selected += pick_n_take(catalogue)

/obj/overmap/visitable/sector/exoplanet/proc/plant_catalogue()
	return list()

/obj/overmap/visitable/sector/exoplanet/proc/tree_catalogue()
	return list()

/obj/overmap/visitable/sector/exoplanet/proc/wild_plant(plant_name, plant_icon, product_icon, product_colour, list/reagents, amount = 2, kitchen_tag, growth)
	var/datum/seed/S = new
	S.seed_name = plant_name
	S.display_name = plant_name
	S.chems = reagents
	S.set_trait(TRAIT_PLANT_ICON, plant_icon)
	S.set_trait(TRAIT_PRODUCT_ICON, product_icon)
	S.set_trait(TRAIT_PRODUCT_COLOUR, product_colour)
	S.kitchen_tag = kitchen_tag
	S.set_trait(TRAIT_PRODUCTION, 5)
	var/water = 2
	var/maturity = 7
	switch(growth)
		if("fungus")
			S.seed_noun = SEED_NOUN_SPORES
			S.display_name = "[plant_name] cluster"
			water = 6
			maturity = 6
		if("root")
			water = 3
			maturity = 10
		if("grain")
			maturity = 9
			amount = 3
		if("shrub")
			maturity = 10
			water = 3
		if("tree")
			maturity = 12
			water = 4
			S.set_trait(TRAIT_LARGE, 1)
			S.set_trait(TRAIT_HARVEST_REPEAT, 1)
			S.set_trait(TRAIT_PRODUCTION, 8)
	if(reagents[/datum/reagent/woodpulp] || reagents[/datum/reagent/resinpulp])
		amount = 1
		S.set_trait(TRAIT_PRODUCTION, 10)
	for(var/datum/reagent/R as anything in reagents)
		if(initial(R.is_medicine))
			amount = 1
			maturity = max(maturity, 10)
			S.set_trait(TRAIT_HARVEST_REPEAT, 0)
		if(ispath(R, /datum/reagent/toxin))
			S.set_trait(TRAIT_HARVEST_REPEAT, 0)
	S.set_trait(TRAIT_WATER_CONSUMPTION, water)
	S.set_trait(TRAIT_MATURATION, maturity)
	S.set_trait(TRAIT_YIELD, amount)
	return S

/obj/overmap/visitable/sector/exoplanet/proc/wild_tree(plant_name, product_icon, product_colour, list/reagents, kitchen_tag)
	var/datum/seed/S = wild_plant(plant_name, "tree", product_icon, product_colour, reagents, kitchen_tag = kitchen_tag, growth = "tree")
	var/leaf_colour = pick(plant_colors)
	S.set_trait(TRAIT_LEAVES_COLOUR, leaf_colour == "RANDOM" ? get_random_colour(0,75,190) : leaf_colour)
	return S

/obj/overmap/visitable/sector/exoplanet/proc/adapt_seed(datum/seed/S)
	S.set_trait(TRAIT_IDEAL_HEAT,          atmosphere.temperature + rand(-5,5),800,70)
	S.set_trait(TRAIT_HEAT_TOLERANCE,      S.get_trait(TRAIT_HEAT_TOLERANCE) + rand(-5,5),800,70)
	S.set_trait(TRAIT_LOWKPA_TOLERANCE,    atmosphere.return_pressure() + rand(-5,-50),80,0)
	S.set_trait(TRAIT_HIGHKPA_TOLERANCE,   atmosphere.return_pressure() + rand(5,50),500,110)
	if (atmosphere)
		for (var/g in atmosphere.gas)
			if (gas_data.flags[g] & XGM_GAS_CONTAMINANT)
				S.set_trait(TRAIT_TOXINS_TOLERANCE, rand(10,15))
	if (prob(50))
		var/chem_type = SSchemistry.get_random_chem(TRUE, atmosphere ? atmosphere.temperature : T0C)
		if (chem_type)
			var/nutriment = S.chems[/datum/reagent/nutriment]
			S.chems.Cut()
			S.chems[/datum/reagent/nutriment] = nutriment
			S.chems[chem_type] = list(rand(1,10),rand(10,20))

/obj/landmark/needlewort
	name = "needlewort site"
	var/obj/effect/map_effect/portal/cave_stairs/entrance

/obj/landmark/needlewort/proc/clear_floor(turf/T)
	if(!istype(T, /turf/simulated/floor) && !istype(T, /turf/unsimulated/floor/groomlake))
		return FALSE
	if(istype(T, /turf/simulated/floor/exoplanet/water) || istype(T, /turf/simulated/floor/exoplanet/lava))
		return FALSE
	if(T.density)
		return FALSE
	for(var/atom/movable/A in T)
		if(A.density || A.opacity || isliving(A))
			return FALSE
	return TRUE

/obj/landmark/needlewort/proc/usable()
	var/level = z
	if(entrance)
		if(QDELETED(entrance) || entrance.counterpart?.z != z || entrance.counterpart.counterpart != entrance)
			return FALSE
		level = entrance.z
	var/obj/overmap/visitable/sector/exoplanet/P = planet_for_level(level)
	if(!istype(P) || !(level in P.map_z) || !isturf(loc) || !clear_floor(loc))
		return FALSE
	if((locate(/obj/item) in loc) || (locate(/obj/machinery/portable_atmospherics/hydroponics) in loc))
		return FALSE
	for(var/turf/T in RANGE_TURFS(src, 1))
		if((locate(/obj/machinery/door) in T) || (locate(/obj/effect/map_effect/portal) in T))
			return FALSE

	// Leave an approach and three clear tiles across it beyond the sting's reach.
	var/open_sides = 0
	var/detour = FALSE
	for(var/direction in GLOB.cardinal)
		var/turf/near = get_step(src, direction)
		if(!clear_floor(near))
			continue
		open_sides++
		var/turf/far = get_step(near, direction)
		if(clear_floor(far) && clear_floor(get_step(far, turn(direction, 90))) && clear_floor(get_step(far, turn(direction, -90))))
			detour = TRUE
	return open_sides >= 3 && detour

/datum/antagonist/chimera/proc/roll_needlewort(mode_type, roll = rand(1, 100))
	return mode_type == /datum/game_mode/extended || roll <= 36

/datum/antagonist/chimera/proc/place_needlewort()
	if(plant_rolled || !available())
		return
	plant_rolled = TRUE
	var/selected = roll_needlewort(SSticker.mode?.type)
	var/list/sites = list()
	for(var/obj/landmark/needlewort/site in landmarks_list)
		if(!QDELETED(site) && site.usable())
			sites |= site.loc
		qdel(site)
	if(selected && length(sites))
		var/turf/chosen = pick_n_take(sites)
		. = new /mob/living/simple_animal/xenoflora/needlewort(chosen)

	// Ordinary venomous buds can grow even when the Chimera roll failed.
	var/buds = min(length(sites), rand(2, 5))
	for(var/i = 1 to buds)
		var/turf/spot = pick_n_take(sites)
		new /mob/living/simple_animal/xenoflora/poison_bud(spot)

/proc/pick_predatory_plant(family)
	var/static/list/maws = list(
		/mob/living/simple_animal/xenoflora,
		/mob/living/simple_animal/xenoflora/blood,
		/mob/living/simple_animal/xenoflora/heel,
		/mob/living/simple_animal/xenoflora/dusk,
		/mob/living/simple_animal/xenoflora/still
	)
	var/static/list/vines = typesof(/mob/living/simple_animal/xenoflora/vine)
	var/static/list/caps = typesof(/mob/living/simple_animal/xenoflora/spore) - /mob/living/simple_animal/xenoflora/spore/sulphur
	switch(family)
		if(/mob/living/simple_animal/xenoflora/vine)
			return pick(vines)
		if(/mob/living/simple_animal/xenoflora/spore)
			return pick(caps)
	return pick(maws)

/obj/overmap/visitable/sector/exoplanet/proc/select_predators()
	return

/obj/overmap/visitable/sector/exoplanet/proc/add_predators(family, weight, count, list/options)
	var/list/selected = list()
	if(count == 1)
		var/list/weights = list()
		for(var/path in options)
			var/list/entry = options[path]
			weights[path] = entry[2]
		var/chosen = pickweight(weights)
		options = list((chosen) = options[chosen])
	else
		while(length(options) > count)
			options -= pick(options)
	for(var/path in options)
		var/list/entry = options[path]
		predator_names[path] = entry[1]
		selected[path] = entry[2]
	predatory_plants[family] = selected
	predator_weights[family] = weight

/obj/overmap/visitable/sector/exoplanet/proc/spawn_predatory_plant(turf/T, family)
	if(!family)
		family = pickweight(predator_weights)
	// An authored ruin can request a family absent from the local wildlife.
	if(!predatory_plants[family])
		var/mapped_type = pick_predatory_plant(family)
		return new mapped_type(T)
	var/variant = pickweight(predatory_plants[family])
	var/mob/living/simple_animal/xenoflora/plant = new variant(T)
	plant.SetName(predator_names[variant])
	return plant

/obj/overmap/visitable/sector/exoplanet/proc/pick_small_flora(turf/simulated/floor/exoplanet/site)
	if(istype(site) && site.habitat?.preferred_plants)
		var/list/local_plants = list()
		for(var/datum/seed/S in native_plants)
			if(S.seed_name in site.habitat.preferred_plants)
				local_plants += S
		if(length(local_plants))
			return pick_flora(local_plants, common_plants)
	return pick_flora(native_plants, common_plants)

/obj/overmap/visitable/sector/exoplanet/proc/pick_flora(list/indigenous, list/shared)
	if(!length(indigenous))
		return length(shared) ? pick(shared) : null
	if(!length(shared) || prob(80))
		return pick(indigenous)
	return pick(shared)

/obj/landmark/exoplanet_spawn/plant
	name = "spawn exoplanet plant"

/obj/landmark/exoplanet_spawn/plant/do_spawn(obj/overmap/visitable/sector/exoplanet/planet)
	if (LAZYLEN(planet.small_flora_types))
		var/turf/T = get_turf(src)
		planet.ambush_progress += planet.ambush_percent
		if(planet.ambush_progress >= planet.next_ambush && istype(T, /turf/simulated/floor/exoplanet) && !(T.turf_flags & TURF_FLAG_NORUINS) && !T.contains_dense_objects() && !(locate(/mob/living/simple_animal/xenoflora) in range(3, T)))
			planet.ambush_progress -= 100
			planet.next_ambush = rand(1, 100)
			planet.spawn_predatory_plant(T)
			return
		new /obj/machinery/portable_atmospherics/hydroponics/soil/invisible(T, planet.pick_small_flora(T), 1)

/obj/landmark/exoplanet_spawn/predatory
	name = "spawn carnivorous plant"
	var/plant_type = /mob/living/simple_animal/xenoflora

/obj/landmark/exoplanet_spawn/predatory/vine
	plant_type = /mob/living/simple_animal/xenoflora/vine

/obj/landmark/exoplanet_spawn/predatory/spore
	plant_type = /mob/living/simple_animal/xenoflora/spore

/obj/landmark/exoplanet_spawn/predatory/do_spawn(obj/overmap/visitable/sector/exoplanet/planet)
	if(LAZYLEN(planet.small_flora_types))
		planet.spawn_predatory_plant(get_turf(src), plant_type)

/obj/landmark/exoplanet_spawn/large_plant
	name = "spawn exoplanet large plant"

/obj/landmark/exoplanet_spawn/large_plant/do_spawn(obj/overmap/visitable/sector/exoplanet/planet)
	if (LAZYLEN(planet.big_flora_types))
		planet.ambush_progress += planet.ambush_percent
		var/datum/seed/tree = planet.pick_flora(planet.native_trees, planet.common_trees)
		new /obj/machinery/portable_atmospherics/hydroponics/soil/invisible(get_turf(src), tree, 1)

/datum/seed
	var/wild_foliage_variant

// Keep the seed's normal growth stages and harvest overlay on wild plants.
/obj/machinery/portable_atmospherics/hydroponics/soil/invisible
	var/image/wild_foliage

/obj/machinery/portable_atmospherics/hydroponics/soil/invisible/get_plant_overlay(stage)
	if(stage != seed.growth_stages || !istype(loc, /turf/simulated/floor/exoplanet))
		return ..()
	if(wild_foliage)
		return wild_foliage
	var/biome = istype(loc, /turf/simulated/floor/exoplanet/pass) ? "volcanic" : planet_terrain_set(loc.type)
	if(!biome || biome == "barren")
		return ..()
	// Use the same local silhouette for a species across rounds.
	var/variant = seed.wild_foliage_variant
	if(!variant)
		variant = 1 + (hex2num(copytext(md5(seed.seed_name), 1, 3)) % 4)
		seed.wild_foliage_variant = variant
	if(seed.get_trait(TRAIT_LARGE))
		if(biome == "desert" || biome == "volcanic")
			return ..()
		wild_foliage = image('icons/map_project/port/planet_trees.dmi', icon_state = "[biome]_tree[variant]", pixel_x = -16)
	else
		wild_foliage = image_repository.overlay_image('icons/map_project/port/planet_decor.dmi', "[biome]_plant[variant]")
	return wild_foliage

#include "../../mob/living/simple_animal/hostile/xenoflora.dm"
