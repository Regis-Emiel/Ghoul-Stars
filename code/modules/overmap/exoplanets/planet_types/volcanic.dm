/obj/overmap/visitable/sector/exoplanet/volcanic
	name = "volcanic exoplanet"
	desc = "A tectonically unstable planet, extremely rich in minerals."
	color = "#9c2020"
	planetary_area = /area/exoplanet/volcanic
	rock_colors = list(COLOR_DARK_GRAY)
	plant_colors = list("#a23c05","#3f1f0d","#662929","#ba6222","#7a5b3a","#120309")
	surface_layouts = list(
		/datum/surface_layout/template/volcanic/summit_pits,
		/datum/surface_layout/template/volcanic/shield,
		/datum/surface_layout/template/volcanic/fumaroles,
		/datum/surface_layout/template/volcanic/crater_floor,
		/datum/surface_layout/template/volcanic/radial_fissures,
		/datum/surface_layout/template/volcanic/lava_beds,
		/datum/surface_layout/template/volcanic/cinder_cones,
		/datum/surface_layout/template/volcanic/broken_rim
	)
	map_generators = list(/datum/random_map/noise/exoplanet/volcanic, /datum/random_map/noise/ore/filthy_rich)
	surface_color = "#261e19"
	water_color = "#c74d00"
	has_trees = FALSE
	flora_diversity = 4

/obj/overmap/visitable/sector/exoplanet/volcanic/New(nloc, max_x, max_y, list/paired_sites)
	set_volcanic_fauna()
	..()

/obj/overmap/visitable/sector/exoplanet/proc/set_volcanic_fauna()
	megafauna_types = list(/mob/living/simple_animal/planetary/pit_mauler)
	fauna_types = list(
		/mob/living/simple_animal/planetary/cinder,
		/mob/living/simple_animal/planetary/basalt,
		/mob/living/simple_animal/planetary/ash,
		/mob/living/simple_animal/planetary/furnace,
		/mob/living/simple_animal/planetary/hound,
		/mob/living/simple_animal/hostile/retaliate/beast/shantak/lava
	)

/obj/overmap/visitable/sector/exoplanet/volcanic/get_atmosphere_color()
	var/air_color = ..()
	return MixColors(COLOR_GRAY20, air_color)

/obj/overmap/visitable/sector/exoplanet/volcanic/generate_atmosphere()
	..()
	atmosphere.temperature = T0C + rand(42, 45)
	atmosphere.update_values()

/obj/overmap/visitable/sector/exoplanet/volcanic/adapt_seed(datum/seed/S)
	..()
	S.set_trait(TRAIT_REQUIRES_WATER,0)
	S.set_trait(TRAIT_HEAT_TOLERANCE, 1000 + S.get_trait(TRAIT_HEAT_TOLERANCE))

/obj/overmap/visitable/sector/exoplanet/volcanic/adapt_animal(mob/living/simple_animal/A)
	..()
	A.heat_damage_per_tick = 0 //animals not hot, no burning in lava

/obj/overmap/visitable/sector/exoplanet/volcanic/plant_catalogue()
	return volcanic_plants()

/obj/overmap/visitable/sector/exoplanet/proc/volcanic_plants()
	return list(
		wild_plant("stonecrop", "bush2", "alien4", "#c4c051", list(/datum/reagent/water = list(2), /datum/reagent/nutriment = list(1))),
		wild_plant("manna lichen", "algae", "algae", "#994069", list(/datum/reagent/nutriment = list(2), /datum/reagent/sugar = list(1))),
		wild_plant("southernwood", "bush4", "stalk", "#908469", list(/datum/reagent/toxin/irritanttoxin = list(2))),
		wild_plant("mullein", "stalk3", "flower3", "#edb14e", list(/datum/reagent/kelotane = list(1))),
		wild_plant("masterwort", "carrot", "carrot2", "#9b7d65", list(/datum/reagent/nutriment = list(2)), growth = "root"),
		wild_plant("calisaya", "bush6", "stalk", "#b46838", list(/datum/reagent/nutriment/tea = list(1))),
		wild_plant("cudweed", "grass", "ambrosia", "#aba58e", list(/datum/reagent/bicaridine = list(1))),
		wild_plant("spurge", "bush3", "resin", "#dccf78", list(/datum/reagent/toxin/irritanttoxin = list(3), /datum/reagent/toxin = list(2)), growth = "shrub"),
		wild_plant("cayenne", "bush5", "chili", "#e75125", list(/datum/reagent/capsaicin = list(5)), kitchen_tag = "chili"),
		wild_plant("madder", "carrot2", "carrot", "#b93831", list(/datum/reagent/toxin = list(2)), growth = "root"),
		wild_plant("chiretta", "carrot", "carrot2", "#963331", list(/datum/reagent/toxin/irritanttoxin = list(1)), growth = "root"),
		wild_plant("rock tripe", "mushroom3", "mushroom3", "#706055", list(/datum/reagent/nutriment = list(3))),
		wild_plant("puffball", "mushroom2", "mushroom2", "#d9c8ad", list(/datum/reagent/nutriment = list(2)), kitchen_tag = "mushroom", growth = "fungus"),
		wild_plant("sulphur tuft", "mushroom4", "mushroom4", "#f3c51d", list(/datum/reagent/toxin = list(5)), growth = "fungus"),
		wild_plant("earthstar", "mushroom6", "mushroom6", "#be9a62", list(/datum/reagent/toxin = list(2)), growth = "fungus"),
		wild_plant("fireweed", "flower4", "flower4", "#d48dcb", list(/datum/reagent/nutriment = list(2)))
	)

/obj/overmap/visitable/sector/exoplanet/volcanic/select_predators()
	volcanic_predators()

/obj/overmap/visitable/sector/exoplanet/proc/volcanic_predators()
	add_predators(/mob/living/simple_animal/xenoflora, 65, rand(2, 3), list(
		/mob/living/simple_animal/xenoflora/heel = list("agave", 30),
		/mob/living/simple_animal/xenoflora/still = list("caroba", 20),
		/mob/living/simple_animal/xenoflora/blood = list("senega", 15)
	))
	add_predators(/mob/living/simple_animal/xenoflora/spore, 35, rand(1, 2), list(
		/mob/living/simple_animal/xenoflora/spore/contact = list("boletus", 15),
		/mob/living/simple_animal/xenoflora/spore/still = list("pyronema", 12),
		/mob/living/simple_animal/xenoflora/spore/rush = list("calvatia", 8)
	))

/datum/random_map/noise/exoplanet/volcanic
	descriptor = "volcanic exoplanet"
	land_type = /turf/simulated/floor/exoplanet/volcanic
	water_type = /turf/simulated/floor/exoplanet/lava
	water_level_min = 5
	water_level_max = 6

	fauna_prob = 0.5
	flora_prob = 3
	large_flora_prob = 0

//Squashing most of 1 tile lava puddles
/datum/random_map/noise/exoplanet/volcanic/cleanup()
	for(var/x = 1, x <= limit_x, x++)
		for(var/y = 1, y <= limit_y, y++)
			var/current_cell = get_map_cell(x,y)
			if(noise2value(map[current_cell]) < water_level)
				continue
			var/frendos
			for(var/dx in list(-1,0,1))
				for(var/dy in list(-1,0,1))
					var/tmp_cell = get_map_cell(x+dx,y+dy)
					if(tmp_cell && tmp_cell != current_cell && noise2value(map[tmp_cell]) >= water_level)
						frendos = 1
						break
			if(!frendos)
				map[current_cell] = 1

/area/exoplanet/volcanic
	forced_ambience = list('sound/ambience/magma.ogg')
	base_turf = /turf/simulated/floor/exoplanet/volcanic

/turf/simulated/floor/exoplanet/volcanic
	name = "volcanic floor"
	icon = 'icons/turf/flooring/lava.dmi'
	icon_state = "cold"
	dirt_color = COLOR_GRAY20

/datum/random_map/noise/exoplanet/volcanic/get_additional_spawns(value, turf/T)
	. = ..()
	if(layout && istype(T, /turf/simulated/mineral))
		var/turf/simulated/mineral/rock = T
		rock.icon = 'icons/map_project/port/planet_ground.dmi'
		if(rock.color == COLOR_DARK_GRAY)
			rock.color = "#c7babc"
		rock.queue_icon_update()
		if(prob(10))
			rock.mined_turf = /turf/simulated/floor/exoplanet/lava

/turf/simulated/floor/exoplanet/lava
	name = "lava"
	icon = 'icons/turf/flooring/lava.dmi'
	icon_state = "lava"
	movement_delay = 4
	dirt_color = COLOR_GRAY20
	turf_flags = TURF_DISALLOW_BLOB
	var/list/victims

	ambient_light_multiplier = 1

/turf/simulated/floor/exoplanet/lava/setup_local_ambient()
	set_ambient_light(COLOR_ORANGE, 1)

/turf/simulated/floor/exoplanet/lava/on_update_icon()
	return

/turf/simulated/floor/exoplanet/lava/Destroy()
	STOP_PROCESSING(SSobj, src)
	. = ..()
	clear_ambient_light()

/turf/simulated/floor/exoplanet/lava/Entered(atom/movable/AM)
	..()
	if(locate(/obj/structure/catwalk) in src)
		return
	var/mob/living/L = AM
	if (istype(L) && L.can_overcome_gravity())
		return
	if(AM.is_burnable())
		LAZYADD(victims, weakref(AM))
		START_PROCESSING(SSobj, src)

/turf/simulated/floor/exoplanet/lava/Exited(atom/movable/AM)
	. = ..()
	LAZYREMOVE(victims, weakref(AM))

/turf/simulated/floor/exoplanet/lava/Process()
	if(locate(/obj/structure/catwalk) in src)
		victims = null
		return PROCESS_KILL
	for(var/weakref/W in victims)
		var/atom/movable/AM = W.resolve()
		if (isnull(AM) || get_turf(AM) != src || AM.is_burnable() == FALSE)
			victims -= W
			continue
		var/datum/gas_mixture/environment = return_air()
		var/pressure = environment.return_pressure()
		var/destroyed = AM.lava_act(environment, 5000 + environment.temperature, pressure)
		if(destroyed == TRUE)
			victims -= W
	if(!LAZYLEN(victims))
		return PROCESS_KILL

/turf/simulated/floor/exoplanet/lava/get_footstep_sound(mob/caller)
	return get_footstep(/singleton/footsteps/lava, caller)

/turf/simulated/mineral/volcanic
	name = "volcanic rock"
	color = COLOR_DARK_GRAY

/turf/simulated/mineral/random/volcanic
	name = "volcanic rock"
	color = COLOR_DARK_GRAY

/turf/simulated/mineral/random/high_chance/volcanic
	name = "volcanic rock"
	color = COLOR_DARK_GRAY

/datum/surface_layout/template/volcanic/summit_pits
	terrain_file = 'maps/planets/volcanic/summit_pits.txt'

/datum/surface_layout/template/volcanic/shield
	terrain_file = 'maps/planets/volcanic/shield.txt'

/datum/surface_layout/template/volcanic/fumaroles
	terrain_file = 'maps/planets/volcanic/fumaroles.txt'

/datum/surface_layout/template/volcanic/crater_floor
	terrain_file = 'maps/planets/volcanic/crater_floor.txt'

/datum/surface_layout/template/volcanic/radial_fissures
	terrain_file = 'maps/planets/volcanic/radial_fissures.txt'

/datum/surface_layout/template/volcanic/lava_beds
	terrain_file = 'maps/planets/volcanic/lava_beds.txt'

/datum/surface_layout/template/volcanic/cinder_cones
	terrain_file = 'maps/planets/volcanic/cinder_cones.txt'

/datum/surface_layout/template/volcanic/broken_rim
	terrain_file = 'maps/planets/volcanic/broken_rim.txt'
