/obj/overmap/visitable/sector/exoplanet/chlorine
	name = "chlorine exoplanet"
	desc = "Acid marshes cover the low ground. The air contains traces of chlorine."
	color = "#c9df9f"
	planetary_area = /area/exoplanet/chlorine
	rock_colors = list(COLOR_GRAY80, COLOR_PALE_GREEN_GRAY, COLOR_PALE_BTL_GREEN)
	plant_colors = list("#eba487", "#ceeb87", "#eb879c", "#ebd687", "#f6d6c9", "#f2b3e0")
	surface_layouts = list(
		/datum/surface_layout/template/chlorine/salt_lagoon,
		/datum/surface_layout/template/chlorine/tidal_channels,
		/datum/surface_layout/template/chlorine/tufa_shore,
		/datum/surface_layout/template/chlorine/sawgrass,
		/datum/surface_layout/template/chlorine/barrier_spits,
		/datum/surface_layout/template/chlorine/soda_lakes,
		/datum/surface_layout/template/chlorine/delta_woods,
		/datum/surface_layout/template/chlorine/river_bends
	)
	map_generators = list(/datum/random_map/noise/exoplanet/chlorine, /datum/random_map/noise/ore/poor)
	surface_color = "#a3b879"
	water_color = COLOR_BOTTLE_GREEN
	has_trees = TRUE
	flora_diversity = 5
	fauna_types = list(
		/mob/living/simple_animal/planetary/bladder,
		/mob/living/simple_animal/planetary/filter,
		/mob/living/simple_animal/planetary/sulphur,
		/mob/living/simple_animal/planetary/caustic,
		/mob/living/simple_animal/planetary/veil,
		/mob/living/simple_animal/hostile/retaliate/beast/samak/alt,
		/mob/living/simple_animal/hostile/retaliate/jelly
	)
	megafauna_types = list(
		/mob/living/simple_animal/planetary/gastropod,
		/mob/living/simple_animal/hostile/retaliate/jelly/mega
	)
	sun_brightness_modifier = 0.5 //The dense atmosphere makes it all dark

/obj/overmap/visitable/sector/exoplanet/chlorine/get_atmosphere_color()
	var/air_color = ..()
	return MixColors("#e5f2bd", air_color)

/obj/overmap/visitable/sector/exoplanet/chlorine/generate_atmosphere()
	..()
	atmosphere.temperature = T0C + rand(15, 30)
	// Below the lungs' normal reagent threshold even at maximum pulse.
	atmosphere.adjust_gas(GAS_CHLORINE, 0.15)

/mob/living/carbon/human/var/tmp/next_chlorine_irritation = 0

/mob/living/carbon/human/proc/breathe_marsh_air(datum/gas_mixture/breath)
	if(world.time < next_chlorine_irritation || !istype(planet_for_level(z), /obj/overmap/visitable/sector/exoplanet/chlorine))
		return
	if(breath.gas[GAS_CHLORINE] < breath.volume * 0.05 / CELL_VOLUME || immune_to_poison())
		return
	if(!next_chlorine_irritation || world.time > next_chlorine_irritation + 1 MINUTE)
		to_chat(src, SPAN_WARNING("The chlorine stings your throat. You need a respirator."))
	next_chlorine_irritation = world.time + 1 MINUTE
	adjustToxLoss(1)

/obj/overmap/visitable/sector/exoplanet/chlorine/plant_catalogue()
	return list(
		wild_plant("bladderwrack", "algae", "algae", "#90803a", list(/datum/reagent/nutriment = list(1), /datum/reagent/sodiumchloride = list(2))),
		wild_plant("brooklime", "grass", "ambrosia", "#648772", list(/datum/reagent/water = list(2), /datum/reagent/nutriment = list(1))),
		wild_plant("sea blite", "stalk", "stalk", "#8f5549", list(/datum/reagent/sodiumchloride = list(2), /datum/reagent/nutriment = list(2))),
		wild_plant("sea fennel", "grass", "grass", "#a1b55d", list(/datum/reagent/sodiumchloride = list(1), /datum/reagent/nutriment = list(1))),
		wild_plant("sea lavender", "flower3", "flower3", "#967cb2", list(/datum/reagent/nutriment = list(1), /datum/reagent/sodiumchloride = list(1))),
		wild_plant("marshmallow", "flower2", "flower2", "#e1bcc2", list(/datum/reagent/nutriment = list(2))),
		wild_plant("water milfoil", "algae", "algae", "#629665", list(/datum/reagent/toxin/irritanttoxin = list(2))),
		wild_plant("marigold", "flower3", "flower3", "#f1ae46", list(/datum/reagent/kelotane = list(1))),
		wild_plant("blue flag", "flower4", "flower4", "#6e60a3", list(/datum/reagent/toxin/irritanttoxin = list(3), /datum/reagent/toxin = list(3))),
		wild_plant("smartweed", "bush2", "ambrosia", "#b0786e", list(/datum/reagent/capsaicin = list(2), /datum/reagent/toxin/irritanttoxin = list(2))),
		wild_plant("sedge", "grass", "grass", "#bbcb65", list(/datum/reagent/nutriment = list(1))),
		wild_plant("mare's tail", "stalk3", "stalk", "#8abc78", list(/datum/reagent/toxin = list(2)))
	)

/obj/overmap/visitable/sector/exoplanet/chlorine/tree_catalogue()
	return list(
		wild_tree("cajuput", "resin", "#e9e9c8", list(/datum/reagent/resinpulp = list(2))),
		wild_tree("soap tree", "resin", "#c8c076", list(/datum/reagent/resinpulp = list(2), /datum/reagent/toxin/irritanttoxin = list(1))),
		wild_tree("yellow cedar", "stalk", "#eec268", list(/datum/reagent/woodpulp = list(2)))
	)

/obj/overmap/visitable/sector/exoplanet/chlorine/select_predators()
	add_predators(/mob/living/simple_animal/xenoflora/spore, 55, rand(2, 3), list(
		/mob/living/simple_animal/xenoflora/spore/still = list("mycena", 18),
		/mob/living/simple_animal/xenoflora/spore/contact = list("pholiota", 16),
		/mob/living/simple_animal/xenoflora/spore/rush = list("amanitopsis", 12),
		/mob/living/simple_animal/xenoflora/spore/light = list("peziza", 9)
	))
	add_predators(/mob/living/simple_animal/xenoflora/vine, 30, rand(1, 2), list(
		/mob/living/simple_animal/xenoflora/vine/pressure = list("scirpus", 15),
		/mob/living/simple_animal/xenoflora/vine/blood = list("typha", 10),
		/mob/living/simple_animal/xenoflora/vine/tired = list("carex", 5)
	))
	add_predators(/mob/living/simple_animal/xenoflora, 15, 1, list(
		/mob/living/simple_animal/xenoflora/heel = list("sagittaria", 9),
		/mob/living/simple_animal/xenoflora/dusk = list("althaea", 6)
	))

/datum/random_map/noise/exoplanet/chlorine
	descriptor = "chlorine exoplanet"
	land_type = /turf/simulated/floor/exoplanet/chlorine_sand
	water_type = /turf/simulated/floor/exoplanet/water/acid/chlorine
	water_level_min = 2
	water_level_max = 3
	fauna_prob = 0.5
	flora_prob = 5
	large_flora_prob = 3

/area/exoplanet/chlorine
	ambience = list('sound/effects/wind/desert0.ogg','sound/effects/wind/desert1.ogg','sound/effects/wind/desert2.ogg','sound/effects/wind/desert3.ogg','sound/effects/wind/desert4.ogg','sound/effects/wind/desert5.ogg')
	base_turf = /turf/simulated/floor/exoplanet/chlorine_sand

/turf/simulated/floor/exoplanet/water/acid/chlorine
	name = "acid marsh"
	color = null
	icon = 'icons/turf/chlorine.dmi'
	icon_state = "chlorine_liquid"
	desc = "Green, acidic water. Silt and dead leaves cover the bottom."
	dirt_color = "#d2e0b7"
	reagent_type = /datum/reagent/toxin/chlorine

/turf/simulated/floor/exoplanet/chlorine_sand
	name = "chlorinated sand"
	icon = 'icons/turf/chlorine.dmi'
	icon_state = "chlorine_sand1"
	desc = "Sand that has been heavily contaminated by chlorine."
	dirt_color = "#d2e0b7"
	footstep_type = /singleton/footsteps/sand

/turf/simulated/floor/exoplanet/chlorine_sand/New()
	icon_state = "chlorine_sand[rand(0,11)]"
	..()

/datum/surface_layout/template/chlorine/salt_lagoon
	terrain_file = 'maps/planets/chlorine/salt_lagoon.txt'

/datum/surface_layout/template/chlorine/tidal_channels
	terrain_file = 'maps/planets/chlorine/tidal_channels.txt'

/datum/surface_layout/template/chlorine/tufa_shore
	terrain_file = 'maps/planets/chlorine/tufa_shore.txt'

/datum/surface_layout/template/chlorine/sawgrass
	terrain_file = 'maps/planets/chlorine/sawgrass.txt'

/datum/surface_layout/template/chlorine/barrier_spits
	terrain_file = 'maps/planets/chlorine/barrier_spits.txt'

/datum/surface_layout/template/chlorine/soda_lakes
	terrain_file = 'maps/planets/chlorine/soda_lakes.txt'

/datum/surface_layout/template/chlorine/delta_woods
	terrain_file = 'maps/planets/chlorine/delta_woods.txt'

/datum/surface_layout/template/chlorine/river_bends
	terrain_file = 'maps/planets/chlorine/river_bends.txt'
