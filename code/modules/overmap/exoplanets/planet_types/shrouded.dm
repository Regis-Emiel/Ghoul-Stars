/obj/overmap/visitable/sector/exoplanet/shrouded
	name = "shrouded exoplanet"
	desc = "An exoplanet shrouded in a perpetual storm of bizzare, light absorbing particles."
	color = "#783ca4"
	planetary_area = /area/exoplanet/shrouded
	rock_colors = list(COLOR_INDIGO, COLOR_DARK_BLUE_GRAY, COLOR_NAVY_BLUE)
	plant_colors = list("#3c5434", "#2f6655", "#0e703f", "#495139", "#394c66", "#1a3b77", "#3e3166", "#52457c", "#402d56", "#580d6d")
	surface_layouts = list(
		/datum/surface_layout/template/shrouded/narrows,
		/datum/surface_layout/template/shrouded/lava_fields,
		/datum/surface_layout/template/shrouded/peat_bogs,
		/datum/surface_layout/template/shrouded/twin_basins,
		/datum/surface_layout/template/shrouded/hollows,
		/datum/surface_layout/template/shrouded/blackwater,
		/datum/surface_layout/template/shrouded/breach,
		/datum/surface_layout/template/shrouded/sinkholes
	)
	map_generators = list(/datum/random_map/noise/exoplanet/shrouded, /datum/random_map/noise/ore/poor)
	sun_brightness_modifier = 0.18
	habitability_weight = HABITABILITY_LOCKED
	surface_color = "#3e3960"
	water_color = "#2b2840"
	fauna_types = list(
		/mob/living/simple_animal/planetary/blind,
		/mob/living/simple_animal/planetary/floater,
		/mob/living/simple_animal/planetary/pallid,
		/mob/living/simple_animal/planetary/tar,
		/mob/living/simple_animal/planetary/eyeless
	)
	megafauna_types = list(/mob/living/simple_animal/planetary/colossus)


/obj/overmap/visitable/sector/exoplanet/shrouded/generate_atmosphere()
	..()
	atmosphere.temperature = T0C + rand(5, 25)
	atmosphere.update_values()


/obj/overmap/visitable/sector/exoplanet/shrouded/get_atmosphere_color()
	var/air_color = ..()
	return MixColors(COLOR_BLACK, air_color)

/obj/overmap/visitable/sector/exoplanet/shrouded/plant_catalogue()
	return list(
		wild_plant("maidenhair", "grass", "ambrosia", "#71ae92", list(/datum/reagent/water = list(2), /datum/reagent/nutriment = list(1))),
		wild_plant("birthwort", "vine2", "vine2", "#805688", list(/datum/reagent/toxin = list(4))),
		wild_plant("scopolia", "flower2", "flower2", "#634469", list(/datum/reagent/soporific = list(2), /datum/reagent/toxin = list(1))),
		wild_plant("belladonna", "bush4", "berry", "#432745", list(/datum/reagent/drugs/psilocybin = list(3), /datum/reagent/toxin = list(4)), growth = "shrub"),
		wild_plant("stramonium", "flower4", "flower4", "#e0d2ed", list(/datum/reagent/drugs/psilocybin = list(3), /datum/reagent/toxin/irritanttoxin = list(2))),
		wild_plant("bittersweet", "vine", "berry", "#cb3851", list(/datum/reagent/toxin = list(3))),
		wild_plant("mugwort", "bush7", "ambrosia", "#91938c", list(/datum/reagent/nutriment/tea = list(1))),
		wild_plant("cowslip", "flower3", "flower3", "#edca61", list(/datum/reagent/nutriment/tea = list(1))),
		wild_plant("cup moss", "mushroom5", "mushroom5", "#8aa889", list(/datum/reagent/nutriment = list(2))),
		wild_plant("club moss", "algae", "algae", "#698361", list(/datum/reagent/nutriment = list(1))),
		wild_plant("morel", "mushroom", "mushroom", "#c59865", list(/datum/reagent/nutriment = list(3)), kitchen_tag = "mushroom", growth = "fungus"),
		wild_plant("blewit", "mushroom7", "mushroom7", "#b096d2", list(/datum/reagent/nutriment = list(2)), kitchen_tag = "mushroom", growth = "fungus"),
		wild_plant("inkcap", "mushroom2", "mushroom2", "#82809c", list(/datum/reagent/nutriment = list(1)), kitchen_tag = "mushroom", growth = "fungus"),
		wild_plant("amanita", "mushroom4", "mushroom4", "#d35151", list(/datum/reagent/nutriment = list(1), /datum/reagent/toxin/amatoxin = list(3), /datum/reagent/drugs/psilocybin = list(1)), 1, growth = "fungus"),
		wild_plant("ergot", "stalk", "rice", "#75586f", list(/datum/reagent/drugs/psilocybin = list(2), /datum/reagent/toxin = list(2)), growth = "fungus")
	)

/obj/overmap/visitable/sector/exoplanet/shrouded/tree_catalogue()
	return list(
		wild_tree("camellia", "flower3", "#e99eb1", list(/datum/reagent/nutriment/tea = list(2))),
		wild_tree("magnolia", "flower2", "#eadac9", list(/datum/reagent/nutriment = list(1))),
		wild_tree("cherry laurel", "berry", "#483858", list(/datum/reagent/toxin = list(5))),
		wild_tree("sassafras", "resin", "#b67438", list(/datum/reagent/resinpulp = list(3)))
	)

/obj/overmap/visitable/sector/exoplanet/shrouded/select_predators()
	add_predators(/mob/living/simple_animal/xenoflora/spore, 55, rand(2, 3), list(
		/mob/living/simple_animal/xenoflora/spore/still = list("coprinus", 20),
		/mob/living/simple_animal/xenoflora/spore/rush = list("clavaria", 15),
		/mob/living/simple_animal/xenoflora/spore/contact = list("helvella", 12),
		/mob/living/simple_animal/xenoflora/spore = list("armillaria", 8)
	))
	add_predators(/mob/living/simple_animal/xenoflora, 35, 2, list(
		/mob/living/simple_animal/xenoflora/dusk = list("arisaema", 20),
		/mob/living/simple_animal/xenoflora/still = list("arum", 10),
		/mob/living/simple_animal/xenoflora/blood = list("sanguinaria", 5)
	))
	add_predators(/mob/living/simple_animal/xenoflora/vine, 10, 1, list(
		/mob/living/simple_animal/xenoflora/vine/tired = list("menispermum", 6),
		/mob/living/simple_animal/xenoflora/vine/pressure = list("periploca", 4)
	))

/datum/random_map/noise/exoplanet/shrouded
	descriptor = "shrouded exoplanet"
	flora_prob = 5
	large_flora_prob = 20
	megafauna_spawn_prob = 0.5
	water_level_max = 3
	water_level_min = 2
	land_type = /turf/simulated/floor/exoplanet/shrouded
	water_type = /turf/simulated/floor/exoplanet/water/shallow/tar

/datum/random_map/noise/exoplanet/shrouded/get_additional_spawns(value, turf/T)
	if(..())
		return

	if (prob(0.1))
		new/obj/structure/leech_spawner(T)

/area/exoplanet/shrouded
	forced_ambience = list("sound/ambience/spookyspace1.ogg", "sound/ambience/spookyspace2.ogg")
	base_turf = /turf/simulated/floor/exoplanet/shrouded

/turf/simulated/floor/exoplanet/water/shallow/tar
	name = "tar"
	icon = 'icons/turf/shrouded.dmi'
	icon_state = "shrouded_tar"
	desc = "A pool of viscous and sticky tar."
	movement_delay = 12
	reagent_type = /datum/reagent/toxin/tar
	dirt_color = "#3e3960"

/turf/simulated/floor/exoplanet/water/shallow/tar/get_footstep_sound(mob/caller)
	return get_footstep(/singleton/footsteps/water, caller)


/turf/simulated/floor/exoplanet/shrouded
	name = "packed sand"
	icon = 'icons/turf/shrouded.dmi'
	icon_state = "shrouded"
	desc = "Sand that has been packed in to solid earth."
	dirt_color = "#3e3960"

/turf/simulated/floor/exoplanet/shrouded/New()
	icon_state = "shrouded[rand(0,8)]"
	..()

/datum/surface_layout/template/shrouded/narrows
	terrain_file = 'maps/planets/shrouded/narrows.txt'

/datum/surface_layout/template/shrouded/lava_fields
	terrain_file = 'maps/planets/shrouded/lava_fields.txt'

/datum/surface_layout/template/shrouded/peat_bogs
	terrain_file = 'maps/planets/shrouded/peat_bogs.txt'

/datum/surface_layout/template/shrouded/twin_basins
	terrain_file = 'maps/planets/shrouded/twin_basins.txt'

/datum/surface_layout/template/shrouded/hollows
	terrain_file = 'maps/planets/shrouded/hollows.txt'

/datum/surface_layout/template/shrouded/blackwater
	terrain_file = 'maps/planets/shrouded/blackwater.txt'

/datum/surface_layout/template/shrouded/breach
	terrain_file = 'maps/planets/shrouded/breach.txt'

/datum/surface_layout/template/shrouded/sinkholes
	terrain_file = 'maps/planets/shrouded/sinkholes.txt'
