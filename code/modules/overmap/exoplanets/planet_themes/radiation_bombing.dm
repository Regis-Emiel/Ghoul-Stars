/datum/exoplanet_theme/radiation_bombing
	name = "Radiation Bombardment"

/datum/exoplanet_theme/radiation_bombing/get_sensor_data()
	return "Hotspots of radiation detected."

/datum/exoplanet_theme/radiation_bombing/after_map_generation(obj/overmap/visitable/sector/exoplanet/E)
	// At the center of a hotspot, an unprotected human takes roughly an hour of continuous exposure to reach lethal damage.
	var/num_craters = round(min(0.04, rand()) * 0.02 * E.maxx * E.maxy)
	for (var/i = 1 to num_craters)
		var/turf/simulated/T = pick_area_turf(E.planetary_area, list(
			GLOBAL_PROC_REF(not_turf_contains_dense_objects)
		))
		if (!T) // ran out of space somehow
			return
		if (T.turf_flags & TURF_FLAG_NORUINS)
			continue
		T.add_radiation_pocket()
		for (var/turf/simulated/floor/exoplanet/crater in circlerangeturfs(T, 3))
			if (crater.turf_flags & TURF_FLAG_NORUINS)
				continue
			if (prob(10))
				new/obj/item/remains/xeno/charred(crater)
			crater.melt()
			crater.update_icon()

/turf/proc/add_radiation_pocket()
	new /obj/structure/rubble/war(src)
	var/datum/radiation_source/S = new(src, 5, FALSE)
	S.range = 4
	S.exposure_period = 15
	SSradiation.add_source(S)
	set_light(2, 0.4, l_color = PIPE_COLOR_GREEN)

/obj/overmap/visitable/sector/exoplanet/proc/place_radiation_pockets()
	// Bounded placement on open ground. Leave the bombardment theme's craters to its own pass.
	var/edge = TRANSITIONEDGE + 5
	if(min(maxx, maxy) <= edge * 2)
		return
	for(var/level in map_z)
		var/remaining = 6
		for(var/attempt = 1 to 120)
			var/turf/T = locate(rand(edge, maxx - edge), rand(edge, maxy - edge), level)
			if(!T?.weather_exposed() || (T.turf_flags & TURF_FLAG_NORUINS) || T.contains_dense_objects())
				continue
			if(istype(T, /turf/simulated/floor/exoplanet/water) || istype(T, /turf/simulated/floor/exoplanet/lava))
				continue
			if((locate(/obj/shuttle_landmark) in range(LANDING_ZONE_RADIUS + 4, T)) || (locate(/obj/structure/rubble/war) in range(8, T)))
				continue
			T.add_radiation_pocket()
			if(!--remaining)
				break
