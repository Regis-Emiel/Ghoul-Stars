/obj/overmap/visitable/sector/exoplanet/barren
	name = "barren exoplanet"
	desc = "A barren world rich in exposed mineral deposits."
	color = "#6c6c6c"
	planetary_area = /area/exoplanet/barren
	rock_colors = list(COLOR_BEIGE, COLOR_GRAY80, COLOR_BROWN)
	map_generators = list(/datum/random_map/noise/exoplanet/barren, /datum/random_map/noise/ore/rich)
	features_budget = 23
	surface_color = "#807d7a"
	water_color = null
	habitability_weight = HABITABILITY_LOCKED
	has_trees = FALSE

/obj/overmap/visitable/sector/exoplanet/barren/generate_flora()
	return

/datum/random_map/noise/exoplanet/barren
	descriptor = "barren exoplanet"
	smoothing_iterations = 4
	land_type = /turf/simulated/floor/exoplanet/barren
	flora_prob = 4
	large_flora_prob = 5
	fauna_prob = 0.5
	ground_detail_prob = 25

/datum/random_map/noise/exoplanet/barren/spawn_grass(turf/T)
	return

/turf/simulated/floor/exoplanet/barren
	name = "ground"
	icon = 'icons/turf/flooring/asteroid.dmi'
	icon_state = "asteroid"

/turf/simulated/floor/exoplanet/barren/on_update_icon()
	ClearOverlays()
	if(LAZYLEN(decals))
		AddOverlays(decals)

/area/exoplanet/barren
	name = "\improper Planetary surface"
	ambience = list('sound/effects/wind/wind_2_1.ogg','sound/effects/wind/wind_2_2.ogg','sound/effects/wind/wind_3_1.ogg','sound/effects/wind/wind_4_1.ogg','sound/effects/wind/wind_4_2.ogg','sound/effects/wind/wind_5_1.ogg')
	base_turf = /turf/simulated/floor/exoplanet/barren
