/obj/overmap/visitable/sector/exoplanet/grass
	name = "lush exoplanet"
	desc = "Planet with abundant flora and fauna."
	color = "#407c40"
	planetary_area = /area/exoplanet/grass
	rock_colors = list(COLOR_ASTEROID_ROCK, COLOR_GRAY80, COLOR_BROWN)
	plant_colors = list("#0e1e14","#1a3e38","#5a7467","#9eab88","#6e7248", "RANDOM")
	surface_layouts = list(
		/datum/surface_layout/template/lush/headwaters,
		/datum/surface_layout/template/lush/river_gorge,
		/datum/surface_layout/template/lush/oxbows,
		/datum/surface_layout/template/lush/rainforest,
		/datum/surface_layout/template/lush/high_coves,
		/datum/surface_layout/template/lush/broadwater,
		/datum/surface_layout/template/lush/folded_ridges,
		/datum/surface_layout/template/lush/floodplain
	)
	map_generators = list(/datum/random_map/noise/exoplanet/grass)
	flora_diversity = 7
	fauna_types = list(
		/mob/living/simple_animal/planetary/canopy,
		/mob/living/simple_animal/planetary/plumebeak,
		/mob/living/simple_animal/planetary/moss,
		/mob/living/simple_animal/planetary/thorn,
		/mob/living/simple_animal/planetary/hookfoot,
		/mob/living/simple_animal/tindalos,
		/mob/living/simple_animal/hostile/retaliate/beast/diyaab,
		/mob/living/simple_animal/hostile/retaliate/beast/shantak
	)
	megafauna_types = list(
		/mob/living/simple_animal/planetary/behemoth,
		/mob/living/simple_animal/hostile/retaliate/parrot/space/megafauna
	)

/obj/overmap/visitable/sector/exoplanet/grass/generate_atmosphere()
	..()
	atmosphere.temperature = T0C + rand(22, 32)
	atmosphere.update_values()

/obj/overmap/visitable/sector/exoplanet/grass/get_surface_color()
	return grass_color

/obj/overmap/visitable/sector/exoplanet/grass/adapt_seed(datum/seed/S)
	..()
	var/carnivore_prob = rand(100)
	if(carnivore_prob < 30)
		S.set_trait(TRAIT_CARNIVOROUS,2)
		if(prob(75))
			S.get_trait(TRAIT_STINGS, 1)
	else if(carnivore_prob < 60)
		S.set_trait(TRAIT_CARNIVOROUS,1)
		if(prob(50))
			S.get_trait(TRAIT_STINGS)
	if(prob(15) || (S.get_trait(TRAIT_CARNIVOROUS) && prob(40)))
		S.set_trait(TRAIT_BIOLUM,1)
		S.set_trait(TRAIT_BIOLUM_COLOUR,get_random_colour(0,75,190))

	if(prob(30))
		S.set_trait(TRAIT_PARASITE,1)
	if(!S.get_trait(TRAIT_LARGE))
		var/vine_prob = rand(100)
		if(vine_prob < 15)
			S.set_trait(TRAIT_SPREAD,2)
		else if(vine_prob < 30)
			S.set_trait(TRAIT_SPREAD,1)

/area/exoplanet/grass
	base_turf = /turf/simulated/floor/exoplanet/grass
	ambience = list('sound/effects/wind/wind_2_1.ogg','sound/effects/wind/wind_2_2.ogg','sound/effects/wind/wind_3_1.ogg','sound/effects/wind/wind_4_1.ogg','sound/ambience/eeriejungle2.ogg','sound/ambience/eeriejungle1.ogg')
	forced_ambience = list(
		'sound/ambience/jungle.ogg'
	)


/obj/overmap/visitable/sector/exoplanet/grass/plant_catalogue()
	return list(
		wild_plant("cassava", "carrot2", "carrot2", "#ca9a66", list(/datum/reagent/nutriment = list(5), /datum/reagent/toxin = list(1)), growth = "root"),
		wild_plant("capsicum", "bush3", "chili", "#d43526", list(/datum/reagent/capsaicin = list(3), /datum/reagent/nutriment = list(1)), kitchen_tag = "chili"),
		wild_plant("cardamom", "stalk2", "nuts", "#aab966", list(/datum/reagent/cinnamon = list(1))),
		wild_plant("cubeb", "vine2", "berry", "#7e5036", list(/datum/reagent/blackpepper = list(3))),
		wild_plant("calumba", "carrot", "carrot", "#e1c44c", list(/datum/reagent/dylovene = list(1)), growth = "root"),
		wild_plant("sarsaparilla", "vine", "vine", "#a06656", list(/datum/reagent/bicaridine = list(1))),
		wild_plant("manaca", "flower4", "flower4", "#b196da", list(/datum/reagent/tramadol = list(1))),
		wild_plant("betel", "vine2", "ambrosia", "#659650", list(/datum/reagent/nutriment = list(1)), 1),
		wild_plant("sabadilla", "flower2", "flower2", "#e1cd79", list(/datum/reagent/toxin = list(6))),
		wild_plant("calabar bean", "vine", "bean", "#724237", list(/datum/reagent/toxin = list(8)), 1, growth = "shrub"),
		wild_plant("croton", "bush5", "ambrosia", "#c77146", list(/datum/reagent/toxin/irritanttoxin = list(3), /datum/reagent/toxin = list(3))),
		wild_plant("storax", "bush7", "resin", "#c19252", list(/datum/reagent/resinpulp = list(3)), growth = "shrub"),
		wild_plant("cedron", "bush2", "nuts", "#c88c48", list(/datum/reagent/nutriment = list(2))),
		wild_plant("simaruba", "bush4", "stalk", "#a9ae80", list(/datum/reagent/resinpulp = list(2)))
	)

/obj/overmap/visitable/sector/exoplanet/grass/tree_catalogue()
	return list(
		wild_tree("bael", "treefruit", "#d4b05a", list(/datum/reagent/nutriment = list(3), /datum/reagent/sugar = list(2))),
		wild_tree("cashew", "nuts", "#dbb579", list(/datum/reagent/nutriment = list(4))),
		wild_tree("cacao", "treefruit", "#9d5837", list(/datum/reagent/nutriment/coco = list(3), /datum/reagent/nutriment = list(1))),
		wild_tree("camphor", "resin", "#f3e4cd", list(/datum/reagent/resinpulp = list(2), /datum/reagent/toxin = list(1))),
		wild_tree("manzanillo", "apple", "#abbe4d", list(/datum/reagent/toxin = list(7))),
		wild_tree("benzoin", "resin", "#b67844", list(/datum/reagent/resinpulp = list(4))),
		wild_tree("copaiba", "resin", "#e6a44c", list(/datum/reagent/resinpulp = list(3))),
		wild_tree("sandalwood", "stalk", "#b27151", list(/datum/reagent/woodpulp = list(3)))
	)

/obj/overmap/visitable/sector/exoplanet/grass/select_predators()
	add_predators(/mob/living/simple_animal/xenoflora, 41, rand(2, 3), list(
		/mob/living/simple_animal/xenoflora/lance_reed = list("calamus", 20),
		/mob/living/simple_animal/xenoflora/heel = list("mimosa", 8),
		/mob/living/simple_animal/xenoflora/blood = list("canella", 8),
		/mob/living/simple_animal/xenoflora/still = list("rhatany", 5)
	))
	add_predators(/mob/living/simple_animal/xenoflora/vine, 37, 2, list(
		/mob/living/simple_animal/xenoflora/vine/blood = list("strophanthus", 15),
		/mob/living/simple_animal/xenoflora/vine/pressure = list("clematis", 12),
		/mob/living/simple_animal/xenoflora/vine/tired = list("scammony", 10)
	))
	add_predators(/mob/living/simple_animal/xenoflora/spore, 22, rand(1, 2), list(
		/mob/living/simple_animal/xenoflora/spore/sulphur = list("bloodroot", 15),
		/mob/living/simple_animal/xenoflora/spore/rush = list("centaury", 4),
		/mob/living/simple_animal/xenoflora/spore/contact = list("balmony", 3)
	))

/datum/random_map/noise/exoplanet/grass
	descriptor = "grass exoplanet"
	land_type = /turf/simulated/floor/exoplanet/grass
	water_type = /turf/simulated/floor/exoplanet/water/shallow

	flora_prob = 10
	grass_prob = 50
	large_flora_prob = 30

/datum/surface_layout/template/lush/headwaters
	terrain_file = 'maps/planets/lush/headwaters.txt'

/datum/surface_layout/template/lush/river_gorge
	terrain_file = 'maps/planets/lush/river_gorge.txt'

/datum/surface_layout/template/lush/oxbows
	terrain_file = 'maps/planets/lush/oxbows.txt'

/datum/surface_layout/template/lush/rainforest
	terrain_file = 'maps/planets/lush/rainforest.txt'

/datum/surface_layout/template/lush/high_coves
	terrain_file = 'maps/planets/lush/high_coves.txt'

/datum/surface_layout/template/lush/broadwater
	terrain_file = 'maps/planets/lush/broadwater.txt'

/datum/surface_layout/template/lush/folded_ridges
	terrain_file = 'maps/planets/lush/folded_ridges.txt'

/datum/surface_layout/template/lush/floodplain
	terrain_file = 'maps/planets/lush/floodplain.txt'
