// Leave the original ground in place, including its atmosphere, deposits and footprints.
/turf/simulated/floor
	var/obj/structure/trench/trench

/turf/simulated/floor/Destroy()
	QDEL_NULL(trench)
	return ..()

/turf/simulated/floor/proc/trench_surface()
	if(icon == 'icons/turf/flooring/plating.dmi' || (flooring && flooring.type != initial_flooring))
		return
	if(istype(src, /turf/simulated/floor/exoplanet))
		var/turf/simulated/floor/exoplanet/planet = src
		if(!planet.diggable)
			return
	if(istype(src, /turf/simulated/floor/exoplanet/grass))
		return icon_state == "scorched" ? "scorched earth" : "grass"
	if(istype(src, /turf/simulated/floor/exoplanet/snow))
		return icon_state == "permafrost" ? "permafrost" : "snow"
	if(istype(src, /turf/simulated/floor/warhammer/basalt))
		return "basalt"
	if(istype(src, /turf/simulated/floor/beach/sand))
		return "beach sand"
	if(istype(src, /turf/simulated/floor/grass))
		return "grass"
	switch(type)
		if(/turf/simulated/floor/exoplanet, /turf/simulated/floor/warhammer/oldsmoothdirt)
			return "dirt"
		if(/turf/simulated/floor/exoplanet/desert)
			return "sand"
		if(/turf/simulated/floor/exoplanet/chlorine_sand)
			return "chlorinated sand"
		if(/turf/simulated/floor/exoplanet/shrouded)
			return "packed sand"
		if(/turf/simulated/floor/exoplanet/barren)
			return "barren rock"
		if(/turf/simulated/floor/exoplanet/volcanic)
			return "volcanic rock"
		if(/turf/simulated/floor/exoplanet/ice, /turf/simulated/floor/ice)
			return "ice"
		if(/turf/simulated/floor/snow)
			return "snow"
		if(/turf/simulated/floor/asteroid)
			return "asteroid sand"

/obj/item/shovel/examine(mob/user, distance)
	. = ..()
	to_chat(user, SPAN_NOTICE("Use in hand to switch between digging and tilling. Shovel empty tilled soil to level it."))
	to_chat(user, SPAN_NOTICE("Ctrl-click soft ground to dig a trench, or a trench to fill it."))
	to_chat(user, SPAN_NOTICE("Ctrl-Shift-click soft ground to raise a parapet. Use the shovel on cloth over loose earth to fill sandbags."))

/obj/item/pickaxe/examine(mob/user, distance)
	. = ..()
	if(trench_delay("barren rock"))
		to_chat(user, SPAN_NOTICE("Ctrl-click natural rock or ice to cut a trench."))
		to_chat(user, SPAN_NOTICE("Click exposed rock to quarry stone. Strike loose stone to crush it."))

/obj/item/proc/trench_delay(surface)
	return 0

/proc/hard_trench_surface(surface)
	switch(surface)
		if("barren rock", "volcanic rock", "basalt", "ice", "permafrost")
			return TRUE
	return FALSE

/obj/item/shovel/trench_delay(surface)
	if(hard_trench_surface(surface))
		return 0
	if(istype(src, /obj/item/shovel/krieg))
		return 4 SECONDS
	if(istype(src, /obj/item/shovel/spade))
		return 9 SECONDS
	return 6 SECONDS

/obj/item/pickaxe/trench_delay(surface)
	if(istype(src, /obj/item/pickaxe/xeno) && !istype(src, /obj/item/pickaxe/xeno/drill))
		return 0
	var/manual = istype(src, /obj/item/pickaxe/hand) || istype(src, /obj/item/pickaxe/hammer)
	if(hard_trench_surface(surface))
		return max(15 SECONDS, digspeed * (manual ? 15 : 10))
	if(manual || istype(src, /obj/item/pickaxe/jackhammer))
		return 0
	return max(3 SECONDS, digspeed * 2)

/turf/simulated/floor/proc/can_entrench(mob/user)
	var/area/site = loc
	if(!istype(site, /area/exoplanet/landing) && istype(map_sectors["[z]"], /obj/overmap/visitable/ship))
		return FALSE
	if(!site.can_modify_area() || !user.Adjacent(src) || !CanPhysicallyInteract(user) || user.restrained() || user.incapacitated())
		return FALSE
	for(var/obj/O in src)
		if(O != trench && (O.density || istype(O, /obj/structure) || istype(O, /obj/machinery)))
			return FALSE
	return TRUE

/turf/simulated/floor/CtrlClick(mob/user)
	if(!isliving(user))
		return ..()
	var/obj/item/tool = user.get_active_hand()
	if(!istype(tool, /obj/item/shovel) && !istype(tool, /obj/item/pickaxe))
		return ..()
	if(!user.canClick())
		return TRUE
	var/surface = trench_surface()
	if(!surface || !can_entrench(user))
		to_chat(user, SPAN_WARNING("You can't work a trench here. You need clear, adjacent natural ground."))
		return TRUE
	var/filling = !!trench
	var/delay = tool.trench_delay(filling ? "fill" : surface)
	if(!delay)
		to_chat(user, SPAN_WARNING(istype(tool, /obj/item/shovel) ? "You need a pickaxe or mining drill to cut through [surface]." : "Use a shovel or suitable drill here."))
		return TRUE
	var/obj/item/pickaxe/drill = tool
	playsound(src, istype(drill) ? drill.drill_sound : 'sound/effects/dig_shovel.ogg', 50, TRUE)
	visible_message(SPAN_NOTICE("\The [user] starts [filling ? "filling" : "digging"] a trench in the [surface]."))
	if(!do_after(user, delay, src, DO_PUBLIC_UNIQUE))
		return TRUE
	if(QDELETED(tool) || user.get_active_hand() != tool || filling != !!trench || surface != trench_surface() || !can_entrench(user))
		return TRUE
	if(filling)
		qdel(trench)
	else
		new /obj/structure/trench(src)
		if(trench)
			yield_trench_stone(surface)
	playsound(src, 'sound/effects/empty_shovel.ogg', 50, TRUE)
	return TRUE

/obj/structure/trench
	name = "trench"
	icon = 'icons/map_project/port/trenches.dmi'
	icon_state = "trench"
	layer = ABOVE_TILE_LAYER
	mouse_opacity = 0
	anchored = TRUE
	density = FALSE
	mob_offset = -6

/obj/structure/trench/Initialize(mapload)
	. = ..()
	var/turf/simulated/floor/ground = loc
	if(!istype(ground) || ground.trench || !ground.trench_surface())
		return INITIALIZE_HINT_QDEL
	ground.trench = src
	set_dir(pick(GLOB.alldirs))
	refresh_surface()
	ground.update_trench_banks()
	for(var/mob/living/M in ground)
		M.on_structure_offset(mob_offset)

/obj/structure/trench/Destroy()
	var/turf/simulated/floor/ground = loc
	if(istype(ground) && ground.trench == src)
		ground.trench = null
		ground.update_trench_banks()
	mob_offset = 0
	return ..()

/turf/proc/update_trench_banks()
	for(var/direction in GLOB.cardinal)
		var/turf/simulated/floor/neighbor = get_step(src, direction)
		if(istype(neighbor))
			neighbor.trench?.update_icon()

/obj/structure/trench/on_update_icon()
	ClearOverlays()
	var/turf/simulated/floor/ground = loc
	var/surface = ground.trench_surface()
	if(surface == "grass")
		// Only the exposed soil loses the grass tint.
		var/image/earth = image(icon, icon_state = "trench", dir = dir)
		earth.appearance_flags |= RESET_COLOR
		earth.color = soil_color(1.65, 1.2, 0.75)
		AddOverlays(earth)
	for(var/direction in GLOB.cardinal)
		var/turf/neighbor = get_step(src, direction)
		if(!neighbor || ground.barricade_cover(direction) || neighbor.barricade_cover(turn(direction, 180)))
			continue
		if(istype(neighbor, /turf/simulated/wall))
			continue
		var/obj/structure/wall_frame/frame = locate() in neighbor
		if(!QDELETED(frame) && frame.anchored)
			continue
		if(istype(neighbor, /turf/simulated/floor))
			var/turf/simulated/floor/floor = neighbor
			if(floor.trench)
				continue
		var/image/bank = image(icon, icon_state = "trench_side", dir = turn(direction, 180))
		switch(direction)
			if(NORTH)
				bank.pixel_y = 10
			if(SOUTH)
				// Turn the ragged edge outwards and keep the shadow close to the lip.
				bank.transform = matrix(1, 0, 0, 0, -0.5, 0)
				bank.pixel_y = -19
				bank.alpha = 192
			if(EAST)
				bank.pixel_x = 32
			if(WEST)
				bank.pixel_x = -32
		AddOverlays(bank)
		if(direction == SOUTH)
			var/image/rim
			var/edge = "edge[(x + y) % 3]"
			switch(surface)
				if("grass")
					rim = image('icons/turf/jungle.dmi', icon_state = edge, dir = SOUTH)
					rim.appearance_flags |= RESET_COLOR
					rim.color = ground.color || "#799c4b"
				if("barren rock", "volcanic rock", "basalt")
					rim = image('icons/turf/flooring/lava.dmi', icon_state = edge, dir = SOUTH)
			if(rim)
				rim.pixel_y = -5
				AddOverlays(rim)

// Trace open trench connections before the blast can destroy the ground.
/proc/blast_trench_tiles(turf/simulated/floor/origin, list/affected)
	if(!istype(origin) || !origin.trench)
		return
	var/list/connected = list(origin)
	for(var/i = 1, i <= length(connected), i++)
		for(var/side in GLOB.cardinal)
			var/turf/simulated/floor/next_tile = get_step(connected[i], side)
			if(istype(next_tile) && next_tile.trench && affected[next_tile])
				connected |= next_tile
	return connected

/turf/simulated/floor/proc/field_cover(turf/approach, shot_distance)
	if(shot_distance <= 1 || !approach || approach == src)
		return 0
	var/direction = get_dir(src, approach)
	var/cover = max(barricade_cover(direction), approach.barricade_cover(turn(direction, 180)))
	var/obj/structure/wall_frame/frame = locate() in approach
	if(!QDELETED(frame) && frame.anchored && frame.density && frame.field_material())
		cover = max(cover, 25)
	if(!trench)
		return cover
	// A diagonal neighbour alone does not open either bank.
	for(var/side in GLOB.cardinal)
		if(!(direction & side))
			continue
		var/turf/simulated/floor/neighbor = get_step(src, side)
		if(!istype(neighbor) || !neighbor.trench)
			return max(cover, shot_distance <= 3 ? 12.5 : 25)
	return cover

// Tint the Eipharius floor and its banks together, retaining the original highlights.
/obj/structure/trench/proc/refresh_surface()
	var/turf/simulated/floor/ground = loc
	var/surface = ground.trench_surface()
	name = "[surface] trench"
	switch(surface)
		if("grass")
			color = soil_color(1.2, 1.55, 0.8)
		if("sand")
			color = soil_color(2.7, 2.2, 1.3)
		if("beach sand")
			color = soil_color(3.1, 2.7, 1.9)
		if("chlorinated sand")
			color = soil_color(2.4, 2.8, 1.6)
		if("packed sand")
			color = soil_color(1.35, 1.15, 1.95)
		if("snow")
			color = soil_color(3.3, 3.7, 4)
		if("ice")
			color = soil_color(1.85, 2.9, 3.5)
		if("permafrost")
			color = soil_color(1.55, 1.85, 2.15)
		if("barren rock")
			color = soil_color(1.6, 1.55, 1.5)
		if("asteroid sand")
			color = soil_color(1.85, 1.65, 1.4)
		if("volcanic rock")
			color = soil_color(1.15, 0.86, 0.8)
		if("basalt")
			color = soil_color(0.95, 0.95, 1.1)
		if("scorched earth")
			color = soil_color(0.85, 0.75, 0.62)
		else
			color = null
	update_icon()

/obj/structure/trench/proc/soil_color(r, g, b)
	return list(0.4*r, 0.4*g, 0.4*b, 0, 0.4*r, 0.4*g, 0.4*b, 0, 0.2*r, 0.2*g, 0.2*b, 0, 0, 0, 0, 1)
