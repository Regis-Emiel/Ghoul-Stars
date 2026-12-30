/obj/overmap/visitable/sector/exoplanet/proc/generate_flora()
	for (var/i = 1 to flora_diversity)
		var/datum/seed/S = new()
		if (atmosphere?.gas)
			S.randomize(atmosphere.gas.Copy())
		else
			S.randomize()
		var/planticon = "alien[rand(1,4)]"
		S.set_trait(TRAIT_PRODUCT_ICON,planticon)
		S.set_trait(TRAIT_PLANT_ICON,planticon)
		var/color = pick(plant_colors)
		if (color == "RANDOM")
			color = get_random_colour(0,75,190)
		S.set_trait(TRAIT_PLANT_COLOUR,color)
		var/carnivore_prob = rand(100)
		if (carnivore_prob < 10)
			S.set_trait(TRAIT_CARNIVOROUS,2)
			S.set_trait(TRAIT_SPREAD,1)
		else if (carnivore_prob < 20)
			S.set_trait(TRAIT_CARNIVOROUS,1)
		small_flora_types += S
	if (has_trees)
		var/tree_diversity = max(1,flora_diversity/2)
		for (var/i = 1 to tree_diversity)
			var/datum/seed/S = new()
			S.randomize()
			S.set_trait(TRAIT_PRODUCT_ICON,"alien[rand(1,5)]")
			S.set_trait(TRAIT_PLANT_ICON,"tree")
			S.set_trait(TRAIT_SPREAD,0)
			S.set_trait(TRAIT_HARVEST_REPEAT,1)
			S.set_trait(TRAIT_LARGE,1)
			var/color = pick(plant_colors)
			if (color == "RANDOM")
				color = get_random_colour(0,75,190)
			S.set_trait(TRAIT_LEAVES_COLOUR,color)
			S.chems[/datum/reagent/woodpulp] = list(1)
			big_flora_types += S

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

/obj/landmark/exoplanet_spawn/plant
	name = "spawn exoplanet plant"

/obj/landmark/exoplanet_spawn/plant/do_spawn(obj/overmap/visitable/sector/exoplanet/planet)
	if (LAZYLEN(planet.small_flora_types))
		var/turf/T = get_turf(src)
		var/jungle = planet.type == /obj/overmap/visitable/sector/exoplanet/grass
		if(prob(jungle ? 5 : 2) && istype(T, /turf/simulated/floor/exoplanet) && !(T.turf_flags & TURF_FLAG_NORUINS) && !T.contains_dense_objects() && !(locate(/mob/living/simple_animal/xenoflora) in range(3, T)))
			var/plant_type
			if(jungle && prob(40))
				plant_type = pick(/mob/living/simple_animal/xenoflora/lance_reed, /mob/living/simple_animal/xenoflora/spore/sulphur)
			else
				plant_type = pick_predatory_plant(pick(/mob/living/simple_animal/xenoflora, /mob/living/simple_animal/xenoflora/vine, /mob/living/simple_animal/xenoflora/spore))
			new plant_type(T)
			return
		new /obj/machinery/portable_atmospherics/hydroponics/soil/invisible(T, pick(planet.small_flora_types), 1)

/obj/landmark/exoplanet_spawn/predatory
	name = "spawn carnivorous plant"
	var/plant_type = /mob/living/simple_animal/xenoflora

/obj/landmark/exoplanet_spawn/predatory/vine
	plant_type = /mob/living/simple_animal/xenoflora/vine

/obj/landmark/exoplanet_spawn/predatory/spore
	plant_type = /mob/living/simple_animal/xenoflora/spore

/obj/landmark/exoplanet_spawn/predatory/do_spawn(obj/overmap/visitable/sector/exoplanet/planet)
	if(LAZYLEN(planet.small_flora_types))
		var/variant = pick_predatory_plant(plant_type)
		new variant(get_turf(src))

/obj/landmark/exoplanet_spawn/large_plant
	name = "spawn exoplanet large plant"

/obj/landmark/exoplanet_spawn/large_plant/do_spawn(obj/overmap/visitable/sector/exoplanet/planet)
	if (LAZYLEN(planet.big_flora_types))
		new /obj/machinery/portable_atmospherics/hydroponics/soil/invisible(get_turf(src), pick(planet.big_flora_types), 1)

// Keep the seed's normal growth stages and harvest overlay on wild plants.
/obj/machinery/portable_atmospherics/hydroponics/soil/invisible
	var/image/wild_foliage

/obj/machinery/portable_atmospherics/hydroponics/soil/invisible/get_plant_overlay(stage)
	if(stage != seed.growth_stages || !istype(loc, /turf/simulated/floor/exoplanet))
		return ..()
	if(wild_foliage)
		return wild_foliage
	var/biome = planet_terrain_set(loc.type)
	if(!biome || biome == "barren")
		return ..()
	if(seed.get_trait(TRAIT_LARGE))
		if(biome == "desert" || biome == "volcanic")
			return ..()
		wild_foliage = image('icons/map_project/port/planet_trees.dmi', icon_state = "[biome]_tree[rand(1,4)]", pixel_x = -16)
	else
		wild_foliage = image_repository.overlay_image('icons/map_project/port/planet_decor.dmi', "[biome]_plant[rand(1,4)]")
	return wild_foliage

#include "../../mob/living/simple_animal/hostile/xenoflora.dm"
