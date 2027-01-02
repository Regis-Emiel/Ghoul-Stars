/turf/simulated/floor/exoplanet/barren
	name = "ground"
	icon = 'icons/turf/flooring/asteroid.dmi'
	icon_state = "asteroid"

/turf/simulated/floor/exoplanet/barren/on_update_icon()
	ClearOverlays()
	if(LAZYLEN(decals))
		AddOverlays(decals)
