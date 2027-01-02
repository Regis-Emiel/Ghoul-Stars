// Keep the mapped finishes and decals when the planet updates its neighbours.
/turf/simulated/floor/warhammer/delta
	icon = 'icons/turf/flooring/plating.dmi'
	icon_state = "stonefloor4"
	layer = PLATING_LAYER
	dirty = 0

/obj/floor_decal/delta
	icon = 'icons/map_project/port/delta_city.dmi'

// Floor decals skip masonry. Fit the mapped bands to the wall instead.
/obj/effect/delta_trim
	icon = 'icons/map_project/port/delta_city.dmi'

/obj/effect/delta_trim/footing
	icon = 'icons/map_project/port/hab_footings.dmi'
	icon_state = "base"

/obj/effect/delta_trim/Initialize()
	..()
	var/turf/T = get_turf(src)
	if(istype(T, /turf/simulated/wall/warhammer/delta))
		T.AddOverlays(image(icon = src.icon, icon_state = src.icon_state, dir = src.dir, pixel_x = pixel_x, pixel_y = pixel_y))
	return INITIALIZE_HINT_QDEL

/turf/simulated/wall/warhammer/delta
	name = "concrete wall"
	icon = 'icons/turf/wall.dmi'
	icon_state = "concrete0"
	walltype = "concrete"

/turf/simulated/wall/warhammer/delta/techno
	name = "Mechanicus wall"
	icon_state = "techno0"
	walltype = "techno"

/turf/simulated/wall/warhammer/delta/rwall
	name = "reinforced wall"
	icon_state = "rwall0"
	walltype = "rwall"

// The thick masonry in Delta uses fixed faces between the joined walls.
/turf/simulated/wall/warhammer/delta/solid/on_update_icon()
	icon_state = initial(icon_state)

/turf/simulated/wall/warhammer/delta/techno/solid/on_update_icon()
	icon_state = initial(icon_state)

/obj/structure/bed/delta
	name = "bunk bed"
	icon = 'icons/map_project/furniture_and_decor.dmi'
	icon_state = "cerb0"

/obj/structure/bed/delta/blanket
	icon_state = "cerb1"

/obj/structure/bed/delta/on_update_icon()
	return

/obj/structure/bed/chair/warhammer/delta
	icon = 'icons/map_project/port/delta_city.dmi'
	icon_state = "cave_wooden_chair"

/obj/structure/table/rack/delta
	name = "table"
	icon = 'icons/map_project/port/delta_hab.dmi'
	icon_state = "reinf_table2"

// Stripped machinery and fittings have no power, contents or controls.
/obj/structure/delta_ruin
	name = "wreckage"
	anchored = TRUE
	density = TRUE

/obj/structure/delta_ruin/open
	density = FALSE

/obj/structure/delta_ruin/window
	name = "window"
	fragile = TRUE

/obj/structure/delta_ruin/boards
	density = FALSE
	layer = ABOVE_WINDOW_LAYER

/obj/structure/delta_ruin/lamp
	name = "street lamp"
	icon = 'icons/obj/lighting2.dmi'
	icon_state = "stolb1"
	density = FALSE

/obj/structure/delta_ruin/terminal
	name = "dead cogitator"
	icon = 'icons/obj/planetarytrade.dmi'
	icon_state = "active"

/obj/effect/delta_detail
	name = "debris"
	anchored = TRUE
	density = FALSE
	mouse_opacity = 0
	layer = ABOVE_TILE_LAYER

/obj/effect/delta_detail/masonry
	icon = 'icons/map_project/port/hab_footings.dmi'
	icon_state = "scatter"

/datum/map_template/groomlake/city_hab
	name = "Hab basement"
	mappaths = list("maps/random_ruins/exoplanet_ruins/city/hab_basement.dmm")
	base_turf_for_zs = /turf/simulated/floor/plating

/area/city_hab
	name = "Hab basement"
	always_unpowered = TRUE

/turf/unsimulated/mineral/hab_rubble
	name = "compacted rubble"
	desc = "Slabs of concrete and twisted rebar are wedged tight against one another."
	explosion_resistance = INFINITY

/turf/simulated/mineral/hab
	name = "loose masonry"
	desc = "The weight of the collapsed roof rests on a few loose stones."
	color = "#938476"
	has_resources = FALSE
	mined_turf = /turf/unsimulated/mineral/hab_rubble

/turf/simulated/mineral/hab/Initialize()
	. = ..()
	if(!geologic_data)
		geologic_data = new(src)

// The roof settles into the gap as soon as the facing gives way.
/turf/simulated/mineral/hab/GetDrilled(artifact_fail = FALSE, collect_stone = FALSE)
	visible_message(SPAN_DANGER("The masonry gives way! Rubble comes crashing down."))
	playsound(src, 'sound/effects/break_stone.ogg', 75, TRUE)
	for(var/turf/T in orange(1, src))
		if(T.density || !Adjacent(T))
			continue
		var/obj/machinery/door/door = locate() in T
		if(door?.density)
			continue
		new /obj/particle_emitter/burst/rocks(T, 1 SECOND, color)
		for(var/mob/living/victim in T)
			to_chat(victim, SPAN_DANGER("Falling masonry strikes you!"))
			victim.take_overall_damage(12, 0, "falling masonry")
	..(FALSE, FALSE)
