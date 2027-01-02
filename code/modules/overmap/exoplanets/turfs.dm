/turf/simulated/floor/exoplanet
	name = "space land"
	icon = 'icons/turf/desert.dmi'
	icon_state = "desert"
	has_resources = 1
	footstep_type = /singleton/footsteps/asteroid
	var/diggable = 1
	var/dirt_color = "#7c5e42"

/turf/simulated/floor/exoplanet/can_engrave()
	return FALSE

/obj/decal/cleanable/dirt/Initialize()
	. = ..()
	if(istype(loc, /turf/simulated/floor/exoplanet) && icon == initial(icon) && icon_state == initial(icon_state))
		icon = 'icons/map_project/port/planet_decor.dmi'
		icon_state = "earth[rand(0,4)]"

/turf/simulated/floor/exoplanet/New()
	if(GLOB.using_map.use_overmap)
		var/obj/overmap/visitable/sector/exoplanet/E = planet_for_level(z)
		if(istype(E))
			if(E.atmosphere)
				initial_gas = E.atmosphere.gas.Copy()
				temperature = E.atmosphere.temperature
			else
				initial_gas = list()
				temperature = T0C

			if(E.planetary_area && istype(loc, world.area))
				ChangeArea(src, E.planetary_area)
	..()

/turf/simulated/floor/exoplanet/use_tool(obj/item/C, mob/living/user, list/click_params)
	if((locate(/obj/machinery/portable_atmospherics/hydroponics/soil/tilled) in src) && (istype(C, /obj/item/shovel) || istype(C, /obj/item/stack/tile)))
		to_chat(user, SPAN_NOTICE("Level the tilled soil first."))
		return TRUE
	if(trench && (istype(C, /obj/item/shovel) || istype(C, /obj/item/stack/tile)))
		to_chat(user, SPAN_NOTICE("Ctrl-click with a shovel to fill the trench first."))
		return TRUE
	if(diggable && istype(C,/obj/item/shovel))
		var/surface = trench_surface()
		if(hard_trench_surface(surface))
			to_chat(user, SPAN_WARNING("You need a pickaxe or drill to break through [surface]."))
			return TRUE
		visible_message(SPAN_NOTICE("\The [user] starts digging \the [src]"))
		if(do_after(user, 5 SECONDS, src, DO_PUBLIC_UNIQUE))
			if(!diggable || trench || (locate(/obj/machinery/portable_atmospherics/hydroponics/soil/tilled) in src) || surface != trench_surface() || !user.use_sanity_check(src, C))
				return TRUE
			to_chat(user,SPAN_NOTICE("You dig a deep pit."))
			yield_trench_stone(surface)
			new /obj/structure/pit(src)
			diggable = 0
		else
			to_chat(user,SPAN_NOTICE("You stop shoveling."))
		return TRUE

	else if(istype(C, /obj/item/stack/tile))
		var/obj/item/stack/tile/T = C
		if(!T.can_use(1))
			USE_FEEDBACK_STACK_NOT_ENOUGH(T, 1, "to place a tile.")
			return TRUE
		T.use(1)
		if(istype(src, /turf/simulated/floor/exoplanet/water/acid) && !(locate(/obj/structure/catwalk) in src) && !flooring)
			user.acid_contact(HANDS|ARMS|FACE|EYES, 5)
		playsound(src, 'sound/items/Deconstruct.ogg', 80, 1)
		ChangeTurf(/turf/simulated/floor, FALSE, FALSE, TRUE)
		return TRUE

	else if (isCrowbar(C) || isWelder(C) || istype(C, /obj/item/gun/energy/plasmacutter))
		return
	else
		return ..()

/turf/simulated/floor/exoplanet/ex_act(severity)
	switch(severity)
		if(EX_ACT_DEVASTATING)
			ChangeTurf(get_base_turf_by_area(src))
		if(EX_ACT_HEAVY)
			if(prob(40))
				ChangeTurf(get_base_turf_by_area(src))

/turf/simulated/floor/exoplanet/Initialize()
	. = ..()
	update_icon(1)

/turf/simulated/floor/exoplanet/on_update_icon(update_neighbors)
	ClearOverlays()
	if(LAZYLEN(decals))
		AddOverlays(decals)
	for(var/direction in GLOB.cardinal)
		var/turf/turf_to_check = get_step(src,direction)
		if(!istype(turf_to_check, type))
			if(istype(turf_to_check, /turf/simulated/floor/exoplanet/concrete/reinforced/road) && istype(src, /turf/simulated/floor/exoplanet/desert) && icon_state != "sandglass")
				// Each drift spans the kerb and the sand. Adjacent frames share their ends.
				var/image/drift = image('icons/map_project/port/planet_drifts.dmi', icon_state = "drift[(x + y + direction) % 12]", dir = direction)
				drift.plating_decal_layerise()
				if(direction == WEST)
					drift.pixel_x = -world.icon_size
				if(direction == SOUTH)
					drift.pixel_y = -world.icon_size
				AddOverlays(drift)
				continue
			var/image/rock_side = image(icon, "edge[pick(0,1,2)]", dir = turn(direction, 180))
			rock_side.plating_decal_layerise()
			switch(direction)
				if(NORTH)
					rock_side.pixel_y += world.icon_size
				if(SOUTH)
					rock_side.pixel_y -= world.icon_size
				if(EAST)
					rock_side.pixel_x += world.icon_size
				if(WEST)
					rock_side.pixel_x -= world.icon_size
			AddOverlays(rock_side)
		else if(update_neighbors)
			turf_to_check.update_icon()

//WAter
/mob/living/var/tmp/next_acid_burn = 0

/turf/simulated/floor/exoplanet/water/acid
	name = "acidic water"
	icon = 'icons/misc/beach.dmi'
	icon_state = "seashallow"
	color = "#8dd982"
	movement_delay = 4
	footstep_type = /singleton/footsteps/water
	diggable = FALSE

/turf/simulated/floor/exoplanet/water/acid/use_tool(obj/item/C, mob/living/user, list/click_params)
	if(!istype(C, /obj/item/stack) || istype(C, /obj/item/stack/tile) || flooring || (locate(/obj/structure/catwalk) in src))
		return ..()
	. = ..()
	if(flooring || (locate(/obj/structure/catwalk) in src))
		movement_delay = 0
		user.acid_contact(HANDS|ARMS|FACE|EYES, 5)

/turf/simulated/floor/exoplanet/water/acid/get_fluid_depth()
	return (flooring || (locate(/obj/structure/catwalk) in src)) ? 0 : FLUID_DEEP

/turf/simulated/floor/exoplanet/water/acid/make_plating(place_product, defer_icon_update)
	. = ..()
	movement_delay = get_fluid_depth() ? initial(movement_delay) : 0

/turf/simulated/floor/exoplanet/water/acid/is_flooded(lying_mob, absolute)
	return !absolute && lying_mob && get_fluid_depth()

/turf/simulated/floor/exoplanet/water/acid/Entered(atom/movable/AM)
	. = ..()
	var/mob/living/L = AM
	if(istype(L) && L.loc == src && L.stat != DEAD)
		movement_delay = get_fluid_depth() ? initial(movement_delay) : 0
		START_PROCESSING(SSobj, src)
		acid_burn(L, TRUE)

/turf/simulated/floor/exoplanet/water/acid/Process()
	var/occupied = FALSE
	for(var/mob/living/L in src)
		if(L.stat == DEAD)
			continue
		occupied = TRUE
		acid_burn(L)
	if(!occupied)
		return PROCESS_KILL

/turf/simulated/floor/exoplanet/water/acid/proc/acid_burn(mob/living/L, entering = FALSE)
	if(world.time < L.next_acid_burn || L.can_overcome_gravity() || !get_fluid_depth())
		return
	// Keep the same burn interval when crossing several tiles.
	L.next_acid_burn = world.time + 1 SECOND
	if(entering && L.evade_hazard(src, 14))
		return
	L.acid_contact(FULL_TORSO|HANDS|LEGS|FEET|(L.lying ? (ARMS|FACE|EYES) : 0), 1)

/mob/living/proc/acid_contact(zones, burn)
	adjustFireLoss(5)

/mob/living/carbon/human/acid_contact(zones, burn)
	if(stat == DEAD)
		return
	var/covered = 0
	for(var/obj/item/clothing/C in get_equipped_items())
		covered |= C.body_parts_covered
	var/exposed = zones & ~covered
	var/hurt = FALSE
	for(var/obj/item/organ/external/part in organs)
		if(BP_IS_ROBOTIC(part) || part.is_stump())
			continue
		var/damage = 0
		if(part.body_part == HEAD)
			if(exposed & FACE)
				damage += 14
			if(exposed & EYES)
				damage += 6
		else if(part.body_part & exposed)
			damage = burn
		if(damage)
			part.take_external_damage(0, damage, damage_scale = 1, defer_health = TRUE)
			hurt = TRUE
	if(hurt)
		updatehealth()
		if(burn > 1)
			to_chat(src, SPAN_DANGER("Acid splashes across your exposed skin!"))

/turf/simulated/floor/exoplanet/water/acid/Destroy()
	STOP_PROCESSING(SSobj, src)
	return ..()

/turf/simulated/floor/exoplanet/water
	var/reagent_type

/turf/simulated/floor/exoplanet/water/on_update_icon()
	return

/turf/simulated/floor/exoplanet/water/is_flooded(lying_mob, absolute)
	. = absolute ? ..() : lying_mob

/turf/simulated/floor/exoplanet/water/shallow
	name = "shallow water"
	icon = 'icons/misc/beach.dmi'
	icon_state = "seashallow"
	movement_delay = 2
	footstep_type = /singleton/footsteps/water
	reagent_type = /datum/reagent/water

/turf/simulated/floor/exoplanet/water/use_tool(obj/item/O, mob/living/user, list/click_params)
	var/obj/item/reagent_containers/RG = O
	if (reagent_type && istype(RG) && RG.is_open_container() && RG.reagents)
		RG.reagents.add_reagent(reagent_type, min(RG.volume - RG.reagents.total_volume, RG.amount_per_transfer_from_this))
		user.visible_message(SPAN_NOTICE("[user] fills \the [RG] from \the [src]."),SPAN_NOTICE("You fill \the [RG] from \the [src]."))
		return TRUE
	else
		return ..()

/turf/simulated/floor/exoplanet/water/update_dirt()
	return	// Water doesn't become dirty

//Ice
/turf/simulated/floor/exoplanet/ice
	name = "ice"
	icon = 'icons/turf/snow.dmi'
	icon_state = "ice"

/turf/simulated/floor/exoplanet/ice/on_update_icon()
	return

//Snow
/turf/simulated/floor/exoplanet/snow
	name = "snow"
	icon = 'icons/turf/snow.dmi'
	icon_state = "snow"
	dirt_color = "#e3e7e8"
	footstep_type = /singleton/footsteps/snow

/turf/simulated/floor/exoplanet/snow/Initialize()
	. = ..()
	icon_state = pick("snow[rand(1,12)]","snow0")

/turf/simulated/floor/exoplanet/snow/fire_act(datum/gas_mixture/air, exposed_temperature, exposed_volume)
	melt()

/turf/simulated/floor/exoplanet/snow/melt()
	SetName("permafrost")
	icon_state = "permafrost"
	trench?.refresh_surface()
	footstep_type = /singleton/footsteps/asteroid

//Grass
/turf/simulated/floor/exoplanet/grass
	name = "grass"
	icon = 'icons/turf/jungle.dmi'
	icon_state = "greygrass"
	color = "#799c4b"
	footstep_type = /singleton/footsteps/grass

/turf/simulated/floor/exoplanet/grass/Initialize()
	. = ..()
	if(GLOB.using_map.use_overmap)
		var/obj/overmap/visitable/sector/exoplanet/E = planet_for_level(z)
		if(istype(E) && E.grass_color)
			color = E.grass_color
	if(!resources)
		resources = list()
	if(prob(70))
		resources[MATERIAL_GRAPHITE] = rand(3,5)
	if(prob(5))
		resources[MATERIAL_URANIUM] = rand(1,3)
	if(prob(2))
		resources[MATERIAL_DIAMOND] = 1

/turf/simulated/floor/exoplanet/grass/fire_act(datum/gas_mixture/air, exposed_temperature, exposed_volume)
	if((temperature > T0C + 200 && prob(5)) || temperature > T0C + 1000)
		melt()

/turf/simulated/floor/exoplanet/grass/melt()
	SetName("scorched ground")
	icon_state = "scorched"
	trench?.refresh_surface()
	footstep_type = /singleton/footsteps/asteroid
	color = null

//Sand
/turf/simulated/floor/exoplanet/desert
	name = "sand"
	desc = "It's coarse and gets everywhere."
	dirt_color = "#ae9e66"
	footstep_type = /singleton/footsteps/sand

/turf/simulated/floor/exoplanet/desert/Initialize()
	. = ..()
	icon_state = "desert[rand(0,5)]"

/turf/simulated/floor/exoplanet/desert/fire_act(datum/gas_mixture/air, exposed_temperature, exposed_volume)
	if((temperature > T0C + 1700 && prob(5)) || temperature > T0C + 3000)
		melt()

/turf/simulated/floor/exoplanet/desert/melt()
	SetName("molten silica")
	desc = "A glassed patch of sand."
	icon_state = "sandglass"
	QDEL_NULL(trench)
	diggable = 0

/turf/simulated/floor/exoplanet/desert/use_tool(obj/item/C, mob/living/user, list/click_params)
	if(trench)
		return ..()
	to_chat(user, "You begin searching the desert sand for a worm carcass...")
	if(do_after(user, 10 SECONDS, src, DO_PUBLIC_UNIQUE))
		if(prob(10))
			if (istype(C, /obj/item/reagent_containers/syringe))
				var/trained = user.skill_check(SKILL_MEDICAL, SKILL_EXPERIENCED)
				if(trained ? user.skill_attempt(SKILL_MEDICAL, SKILL_EXPERIENCED) : prob(50))
					qdel(C)
					user.equip_to_slot_or_del(new /obj/item/reagent_containers/syringe/spice(get_turf(user)))
					to_chat(user, trained ? "You extract the spice melange with surgical precision..." : "You manage to extract the spice melange...")
					return TRUE
				else if(prob(40))
					to_chat(user, "You break the syringe trying to extract spice from the carcass...")
					qdel(C)
				else
					to_chat(user, "You fail to extract spice from the dead carcass.")
					return TRUE
		else
			to_chat(user, "You find nothing but sand...")
			return TRUE
	return ..()

//Concrete
/turf/simulated/floor/exoplanet/concrete
	name = "concrete"
	desc = "Stone-like artificial material."
	icon = 'icons/turf/flooring/misc.dmi'
	icon_state = "concrete"

/turf/simulated/floor/exoplanet/concrete/on_update_icon()
	ClearOverlays()
	if(burnt)
		AddOverlays(get_damage_overlay("burned[(x + y) % 3]", BLEND_MULTIPLY))
	if(broken)
		AddOverlays(get_damage_overlay("broken[(x + y) % 5]", BLEND_MULTIPLY))

/turf/simulated/floor/exoplanet/concrete/melt()
	burnt = TRUE
	update_icon()

//Special world edge turf

/turf/simulated/planet_edge
	name = "world's edge"
	desc = "Government didn't want you to see this!"
	density = TRUE
	blocks_air = TRUE
	dynamic_lighting = FALSE
	icon = null
	icon_state = null
	permit_ao = FALSE

/turf/simulated/planet_edge/Initialize()
	. = ..()
	var/obj/overmap/visitable/sector/exoplanet/E = planet_for_level(z)
	if(!istype(E) || istype(src, /turf/simulated/planet_edge/sky))
		return
	refresh_view(E)

	// Keep clicks on this edge instead of the remote turf.
	var/obj/overlay/O = new(src)
	O.mouse_opacity = 2
	O.name = "distant terrain"
	O.desc = "You need to come over there to take a better look."

/turf/simulated/planet_edge/proc/destination_level(obj/overmap/visitable/sector/exoplanet/E)
	if(x <= TRANSITIONEDGE)
		return E.edge_level(z, WEST, y)
	if(x >= E.surface_width(z) - TRANSITIONEDGE)
		return E.edge_level(z, EAST, y)
	return z

/turf/simulated/planet_edge/proc/refresh_view(obj/overmap/visitable/sector/exoplanet/E)
	var/target = destination_level(E)
	var/width = E.surface_width(z)
	var/height = E.surface_height(z)
	var/nx = x
	if (x <= TRANSITIONEDGE)
		nx = x + (E.surface_width(target) - 2*TRANSITIONEDGE) - 1
	else if (x >= (width - TRANSITIONEDGE))
		nx = x - (width - 2*TRANSITIONEDGE) + 1

	var/ny = y
	if(y <= TRANSITIONEDGE)
		ny = y + (height - 2*TRANSITIONEDGE) - 1
	else if (y >= (height - TRANSITIONEDGE))
		ny = y - (height - 2*TRANSITIONEDGE) + 1

	var/turf/NT = target ? locate(nx, ny, target) : null
	vis_contents = NT ? list(NT) : list()

/turf/simulated/planet_edge/proc/crossing_destination(obj/overmap/visitable/sector/exoplanet/E, atom/movable/A)
	var/target = destination_level(E)
	if(!target)
		return
	var/new_x = A.x
	var/new_y = A.y
	if(x <= TRANSITIONEDGE)
		new_x = E.surface_width(target) - TRANSITIONEDGE - 1
	else if (x >= (E.surface_width(z) - TRANSITIONEDGE))
		new_x = TRANSITIONEDGE + 1
	else if (y <= TRANSITIONEDGE)
		new_y = E.surface_height(z) - TRANSITIONEDGE - 1
	else if (y >= (E.surface_height(z) - TRANSITIONEDGE))
		new_y = TRANSITIONEDGE + 1

	return locate(new_x, new_y, target)

/turf/simulated/planet_edge/Bumped(atom/movable/A)
	. = ..()
	var/obj/overmap/visitable/sector/exoplanet/E = planet_for_level(z)
	if(!istype(E) || istype(src, /turf/simulated/planet_edge/sky))
		return
	var/turf/T = crossing_destination(E, A)
	if(!T)
		return
	if(E.planetary_area && istype(loc, world.area))
		ChangeArea(src, E.planetary_area)
	if(!T.density && (T.z == z || !T.contains_dense_objects()))
		A.forceMove(T)
		if(isliving(A))
			var/mob/living/L = A
			if(L.pulling)
				var/atom/movable/AM = L.pulling
				AM.forceMove(T)
