/obj/overmap/visitable/sector/exoplanet/snow
	name = "snow exoplanet"
	desc = "Cold planet with limited plant life."
	color = "#dcdcdc"
	planetary_area = /area/exoplanet/snow
	rock_colors = list(COLOR_DARK_BLUE_GRAY, COLOR_GUNMETAL, COLOR_GRAY80, COLOR_DARK_GRAY)
	plant_colors = list("#d0fef5","#93e1d8","#93e1d8", "#b2abbf", "#3590f3", "#4b4e6d")
	surface_layouts = list(
		/datum/surface_layout/template/snow/lake_district,
		/datum/surface_layout/template/snow/ice_pass,
		/datum/surface_layout/template/snow/timberline,
		/datum/surface_layout/template/snow/kettle_lakes,
		/datum/surface_layout/template/snow/ice_delta,
		/datum/surface_layout/template/snow/nunataks,
		/datum/surface_layout/template/snow/moraine,
		/datum/surface_layout/template/snow/tundra_steps
	)
	map_generators = list(/datum/random_map/noise/exoplanet/snow, /datum/random_map/noise/ore/poor)
	surface_color = "#e8faff"
	water_color = "#b5dfeb"
	habitability_weight = HABITABILITY_LOCKED
	fauna_types = list(
		/mob/living/simple_animal/planetary/frostmite,
		/mob/living/simple_animal/planetary/borer,
		/mob/living/simple_animal/planetary/shaggy,
		/mob/living/simple_animal/planetary/tundra,
		/mob/living/simple_animal/planetary/whitefang,
		/mob/living/simple_animal/hostile/retaliate/beast/samak,
		/mob/living/simple_animal/hostile/retaliate/beast/diyaab
	)
	megafauna_types = list(/mob/living/simple_animal/planetary/leviathan)

/obj/overmap/visitable/sector/exoplanet/snow/New(nloc, max_x, max_y, list/paired_sites)
	set_snow_weather()
	..()

/obj/overmap/visitable/sector/exoplanet/snow/generate_atmosphere()
	..()
	set_snow_temperature()

/obj/overmap/visitable/sector/exoplanet/proc/set_snow_temperature()
	atmosphere.temperature = T0C - rand(18, 23)
	atmosphere.update_values()

/obj/overmap/visitable/sector/exoplanet/snow/plant_catalogue()
	var/list/plants = list(
		wild_plant("bilberry", "bush3", "berry", "#53558c", list(/datum/reagent/nutriment = list(2), /datum/reagent/sugar = list(1), /datum/reagent/water = list(2)), kitchen_tag = "berries", growth = "shrub"),
		wild_plant("bearberry", "bush", "berry", "#b83f3d", list(/datum/reagent/nutriment = list(1), /datum/reagent/dylovene = list(1)), growth = "shrub"),
		wild_plant("bistort", "carrot2", "carrot2", "#b69574", list(/datum/reagent/nutriment = list(3)), growth = "root"),
		wild_plant("mountain sorrel", "grass", "ambrosia", "#8ab36a", list(/datum/reagent/water = list(3), /datum/reagent/nutriment = list(1))),
		wild_plant("Iceland moss", "algae", "algae", "#b1bb8a", list(/datum/reagent/nutriment = list(2))),
		wild_plant("juniper", "bush6", "berry", "#495378", list(/datum/reagent/nutriment = list(2), /datum/reagent/sugar = list(1)), kitchen_tag = "berries", growth = "shrub"),
		wild_plant("arnica", "flower3", "flower3", "#f7bc3f", list(/datum/reagent/bicaridine = list(1), /datum/reagent/toxin = list(1))),
		wild_plant("gentian", "flower4", "flower4", "#6573ba", list(/datum/reagent/dylovene = list(1))),
		wild_plant("angelica", "stalk2", "stalk", "#cedaac", list(/datum/reagent/nutriment = list(1), /datum/reagent/nutriment/tea = list(1))),
		wild_plant("wintergreen", "bush5", "ambrosia", "#73ac75", list(/datum/reagent/tramadol = list(1), /datum/reagent/toxin = list(1))),
		wild_plant("bogbean", "flower2", "flower2", "#e6cce1", list(/datum/reagent/nutriment/tea = list(1))),
		wild_plant("mezereon", "bush4", "berry", "#e67195", list(/datum/reagent/toxin/irritanttoxin = list(2), /datum/reagent/toxin = list(3)), growth = "shrub"),
		wild_plant("baneberry", "bush7", "berry", "#e9dfdf", list(/datum/reagent/toxin = list(6)), growth = "shrub"),
		wild_plant("snowdrop", "flower2", "flower2", "#edf3ef", list(/datum/reagent/toxin = list(2)))
	)
	if(prob(25))
		plants += wild_plant("aconite", "flower4", "flower4", "#644188", list(/datum/reagent/toxin = list(9)), 1)
	return plants

/obj/overmap/visitable/sector/exoplanet/snow/tree_catalogue()
	return list(
		wild_tree("larch", "resin", "#dea968", list(/datum/reagent/resinpulp = list(2))),
		wild_tree("birch", "stalk", "#f1dbb2", list(/datum/reagent/woodpulp = list(3))),
		wild_tree("mountain ash", "berry", "#d9503e", list(/datum/reagent/nutriment = list(2)), kitchen_tag = "berries")
	)

/obj/overmap/visitable/sector/exoplanet/snow/select_predators()
	add_predators(/mob/living/simple_animal/xenoflora, 100, rand(2, 3), list(
		/mob/living/simple_animal/xenoflora/heel = list("sundew", 45),
		/mob/living/simple_animal/xenoflora/still = list("celandine", 20),
		/mob/living/simple_animal/xenoflora/blood = list("cinquefoil", 20),
		/mob/living/simple_animal/xenoflora/dusk = list("sanicle", 15)
	))

/datum/random_map/noise/exoplanet/snow
	descriptor = "snow exoplanet"
	flora_prob = 5
	large_flora_prob = 10
	water_level_max = 3
	land_type = /turf/simulated/floor/exoplanet/snow
	water_type = /turf/simulated/floor/exoplanet/ice

/area/exoplanet/snow
	ambience = list('sound/effects/wind/tundra0.ogg','sound/effects/wind/tundra1.ogg','sound/effects/wind/tundra2.ogg','sound/effects/wind/spooky0.ogg','sound/effects/wind/spooky1.ogg')
	base_turf = /turf/simulated/floor/exoplanet/snow

/datum/surface_layout/template/snow/lake_district
	terrain_file = 'maps/planets/snow/lake_district.txt'

/datum/surface_layout/template/snow/ice_pass
	terrain_file = 'maps/planets/snow/ice_pass.txt'

/datum/surface_layout/template/snow/timberline
	terrain_file = 'maps/planets/snow/timberline.txt'

/datum/surface_layout/template/snow/kettle_lakes
	terrain_file = 'maps/planets/snow/kettle_lakes.txt'

/datum/surface_layout/template/snow/ice_delta
	terrain_file = 'maps/planets/snow/ice_delta.txt'

/datum/surface_layout/template/snow/nunataks
	terrain_file = 'maps/planets/snow/nunataks.txt'

/datum/surface_layout/template/snow/moraine
	terrain_file = 'maps/planets/snow/moraine.txt'

/datum/surface_layout/template/snow/tundra_steps
	terrain_file = 'maps/planets/snow/tundra_steps.txt'
