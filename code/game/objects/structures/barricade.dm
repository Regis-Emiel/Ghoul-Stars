//Barricades!
/obj/structure/barricade
	name = "barricade"
	icon = 'icons/map_project/port/field_barricades.dmi'
	icon_state = "timber"
	anchored = TRUE
	density = TRUE
	atom_flags = ATOM_FLAG_NO_TEMP_CHANGE | ATOM_FLAG_CLIMBABLE
	layer = ABOVE_WINDOW_LAYER

	var/spiky = FALSE
	var/cover_bonus = 15
	var/edge_cover = FALSE
	var/material/bracing
	var/brace_shape = "full"
	var/datum/stack_recipe/build_recipe = /datum/stack_recipe/furniture/barricade
	var/image/brace_overlay

/obj/structure/barricade/Initialize(mapload, material_name)
	. = ..(mapload)
	if(!material_name)
		material_name = istext(material) ? material : MATERIAL_WOOD
	material = SSmaterials.get_material_by_name("[material_name]")
	if(!material)
		return INITIALIZE_HINT_QDEL
	desc = "A heavy, solid barrier made of [material.display_name]."
	if(type == /obj/structure/barricade)
		if(material.name == MATERIAL_STEEL)
			icon_state = "steel"
		else if(material.name != MATERIAL_WOOD)
			color = material.icon_colour
	else
		color = material.icon_colour
	set_max_health(round(material.integrity * 1.33)) // Equivalent to a global resistance value of 0.75
	if(!mapload)
		var/turf/simulated/floor/site = loc
		if(istype(site) && site.trench && !edge_cover && cover_bonus)
			qdel(site.trench)
		refresh_banks()

/turf/proc/barricade_cover(direction)
	for(var/obj/structure/barricade/B in src)
		if(!QDELETED(B) && B.anchored && B.density && B.cover_bonus && (!B.edge_cover || (B.dir & direction)))
			return B.cover_bonus
	return 0

/turf/simulated/floor/proc/can_place_barricade()
	var/area/site = loc
	if(!site.can_modify_area() || density || istype(src, /turf/simulated/floor/exoplanet/lava) || istype(src, /turf/simulated/floor/exoplanet/water))
		return FALSE
	for(var/obj/O in src)
		if(O != trench && (O.density || istype(O, /obj/structure) || istype(O, /obj/machinery)))
			return FALSE
	return TRUE

/obj/structure/barricade/proc/refresh_banks()
	var/turf/simulated/floor/site = loc
	if(istype(site) && cover_bonus)
		site.trench?.update_icon()
		site.update_trench_banks()

/obj/structure/barricade/Destroy()
	refresh_banks()
	return ..()

/obj/structure/barricade/set_dir(new_dir)
	. = ..()
	if(edge_cover || bracing)
		update_icon()
	if(edge_cover)
		refresh_banks()

/obj/structure/barricade/get_material()
	return material

/obj/structure/barricade/proc/brace_style(material/M)
	if(istype(M, /material/wood))
		return "timber"
	if(M?.name == MATERIAL_STEEL)
		return "steel"
	if(M?.name == MATERIAL_CONCRETE)
		return "rockcrete"

/obj/structure/barricade/proc/fit_bracing(material/M)
	if(bracing || !brace_shape || get_damage_value())
		return FALSE
	var/bonus
	switch(brace_style(M))
		if("timber")
			bonus = 0.20
		if("steel")
			bonus = 0.35
		if("rockcrete")
			bonus = 0.45
		else
			return FALSE
	bracing = M
	set_max_health(round(get_max_health() * (1 + bonus)))
	update_icon()
	return TRUE

/obj/structure/barricade/on_update_icon()
	. = ..()
	if(bracing)
		if(brace_overlay)
			CutOverlays(brace_overlay)
		brace_overlay = image('icons/map_project/port/field_barricades.dmi', icon_state = "[brace_shape]_[brace_style(bracing)]", dir = dir)
		brace_overlay.appearance_flags |= RESET_COLOR
		AddOverlays(brace_overlay)

/obj/structure/barricade/proc/repair_material()
	if(build_recipe == /datum/stack_recipe/furniture/barricade/sandbag || build_recipe == /datum/stack_recipe/furniture/barricade/sandbagwall)
		return "a filled sandbag"
	return material.display_name

/obj/structure/barricade/proc/can_patch(obj/item/stack/supply)
	if(build_recipe == /datum/stack_recipe/furniture/barricade/sandbag || build_recipe == /datum/stack_recipe/furniture/barricade/sandbagwall)
		return istype(supply, /obj/item/stack/sandbag)
	var/obj/item/stack/material/sheet = supply
	return istype(sheet) && sheet.material == material && sheet.matter_multiplier == 1 && !sheet.reinf_material

/obj/structure/barricade/proc/patch_amount()
	var/rebuild_cost = initial(build_recipe.req_amount) + (bracing ? 2 : 0)
	return ceil(get_max_health() * 1.15 / rebuild_cost)

/obj/structure/barricade/examine(mob/user)
	. = ..()
	if(!brace_shape)
		return
	if(bracing)
		to_chat(user, SPAN_NOTICE("It is reinforced with [bracing.display_name]."))
	else
		to_chat(user, SPAN_NOTICE("At full strength, fit two planks of wood, two sheets of steel or two blocks of rockcrete to reinforce it."))
	if(get_damage_value())
		to_chat(user, SPAN_NOTICE("Use [repair_material()] to repair it."))

/obj/structure/barricade/can_climb(mob/living/user, post_climb_check=FALSE, check_silicon=TRUE)
	. = ..()
	if (. && get_turf(user) == get_turf(src))
		var/turf/T = get_step(src, src.dir)
		if (T.density || T.turf_is_crowded(user))
			to_chat(user, SPAN_WARNING("You can't climb there, the way is blocked."))
			return 0

/obj/structure/barricade/do_climb(mob/living/user)
	. = ..()
	if (.)
		if (!anchored || material.is_brittle())
			kill_health() // Fatboy

		user.jump_layer_shift()
		addtimer(new Callback(user, TYPE_PROC_REF(/mob/living, jump_layer_shift_end)), 2)

/obj/structure/barricade/use_tool(obj/item/tool, mob/user, list/click_params)
	// Rods - Make barricade spiky
	if (istype(tool, /obj/item/stack/material/rods))
		if(!spiky && get_damage_value())
			USE_FEEDBACK_FAILURE("Repair \the [src] before fitting spikes.")
			return TRUE
		if (spiky)
			USE_FEEDBACK_FAILURE("\The [src] already has spikes on it.")
			return TRUE
		var/obj/item/stack/material/rods/rods = tool
		if (!rods.can_use(5))
			USE_FEEDBACK_STACK_NOT_ENOUGH(rods, 5, "to build a cheval de frise.")
			return TRUE
		user.visible_message(
			SPAN_NOTICE("\The [user] starts adding some [tool.name] to \the [src]."),
			SPAN_NOTICE("You start adding some [tool.name] to \the [src].")
		)
		if (!user.do_skilled(4 SECONDS, SKILL_CONSTRUCTION, src, do_flags = DO_REPAIR_CONSTRUCT) || !user.use_sanity_check(src, tool))
			return TRUE
		if (spiky || get_damage_value())
			return TRUE
		var/rod_name = rods.material.name
		if (!rods.use(5))
			USE_FEEDBACK_STACK_NOT_ENOUGH(rods, 5, "to build a cheval de frise.")
			return TRUE
		var/obj/structure/barricade/spike/CDF = new(loc, material.name, rod_name)
		CDF.set_dir(user.dir)
		if(bracing)
			CDF.fit_bracing(bracing)
		transfer_fingerprints_to(CDF)
		user.visible_message(
			SPAN_NOTICE("\The [user] adds some [tool.name] to \the [src]."),
			SPAN_NOTICE("You add some [tool.name] to \the [src].")
		)
		qdel_self()
		return TRUE

	if(istype(tool, /obj/item/stack/material) || istype(tool, /obj/item/stack/sandbag) || istype(tool, /obj/item/stack/barbwire))
		var/obj/item/stack/supply = tool
		var/repairing = get_damage_value() > 0
		var/material/brace
		if(repairing)
			if(!can_patch(supply))
				USE_FEEDBACK_FAILURE("Use [repair_material()] to repair \the [src].")
				return TRUE
		else
			if(!brace_shape || bracing)
				USE_FEEDBACK_FAILURE("\The [src] is already at full strength.")
				return TRUE
			var/obj/item/stack/material/sheet = supply
			if(!istype(sheet) || sheet.matter_multiplier != 1 || sheet.reinf_material || !brace_style(sheet.material))
				USE_FEEDBACK_FAILURE("Use wood, steel or rockcrete for reinforcement.")
				return TRUE
			brace = sheet.material
		var/cost = repairing ? 1 : 2
		if(!supply.can_use(cost))
			USE_FEEDBACK_STACK_NOT_ENOUGH(supply, cost, "to work on \the [src].")
			return TRUE
		var/action = repairing ? "repair" : "reinforce"
		user.visible_message(SPAN_NOTICE("\The [user] starts to [action] \the [src]."))
		if(!user.do_skilled(repairing ? 2 SECONDS : 5 SECONDS, SKILL_CONSTRUCTION, src, do_flags = DO_REPAIR_CONSTRUCT) || !user.use_sanity_check(src, supply))
			return TRUE
		if(repairing)
			if(get_damage_value() && can_patch(supply) && supply.use(cost))
				mod_health(patch_amount())
		else if(!bracing && !get_damage_value() && supply.get_material() == brace && supply.use(cost))
			fit_bracing(brace)
		return TRUE

	return ..()


/obj/structure/barricade/on_death()
	dismantle()

/obj/structure/barricade/proc/dismantle()
	visible_message(SPAN_DANGER("The barricade is smashed apart!"))
	material.place_dismantled_product(get_turf(src))
	qdel(src)

/obj/structure/barricade/CanPass(atom/movable/mover, turf/target, height=0, air_group=0)//So bullets will fly over and stuff.
	if(air_group || (height==0))
		return 1
	if(istype(mover) && mover.checkpass(PASS_FLAG_TABLE))
		return 1
	else
		return 0

//spikey barriers
/obj/structure/barricade/boards
	build_recipe = /datum/stack_recipe/furniture/barricade/boards
	name = "wooden boards"
	desc = "Heavy wooden boards. Made with haste."
	icon = 'icons/obj/warfare.dmi'
	icon_state = "wood"
	atom_flags = ATOM_FLAG_NO_TEMP_CHANGE
	spiky = TRUE // use for now so you cant put spikes on these warfare barricades.
	material = MATERIAL_WOOD

/obj/structure/barricade/boards/Initialize(mapload, material_name)
	. = ..(mapload, material_name)
	color = null
	set_max_health(140)

/obj/structure/barricade/barrels
	build_recipe = /datum/stack_recipe/furniture/barricade/barrels
	name = "metal barrel"
	desc = "An empty metal barrel"
	icon = 'icons/obj/warfare.dmi'
	icon_state = "one_b"
	atom_flags = ATOM_FLAG_NO_TEMP_CHANGE
	spiky = TRUE
	material = MATERIAL_STEEL

/obj/structure/barricade/barrels/Initialize(mapload, material_name)
	. = ..(mapload)
	color = null
	set_max_health(140)

/obj/structure/barricade/barrels/two
	name = "metal barrels"
	desc = "Empty metal barrels"
	icon = 'icons/obj/warfare.dmi'
	icon_state = "two_b"
	atom_flags = ATOM_FLAG_NO_TEMP_CHANGE
	spiky = TRUE
	material = MATERIAL_STEEL

/obj/structure/barricade/barrels/two/Initialize(mapload, material_name)
	. = ..(mapload)
	color = null
	set_max_health(190)

/obj/structure/barricade/barrels/three
	name = "metal barrels"
	desc = "Empty metal barrels"
	icon = 'icons/obj/warfare.dmi'
	icon_state = "three_b"
	atom_flags = ATOM_FLAG_NO_TEMP_CHANGE
	spiky = TRUE
	material = MATERIAL_STEEL

/obj/structure/barricade/barrels/three/Initialize(mapload, material_name)
	. = ..(mapload)
	color = null
	set_max_health(260)

/obj/structure/barricade/barrels/four
	name = "metal barrels"
	desc = "Empty metal barrels"
	icon = 'icons/obj/warfare.dmi'
	icon_state = "four_b"
	atom_flags = ATOM_FLAG_NO_TEMP_CHANGE
	spiky = TRUE
	material = MATERIAL_STEEL

/obj/structure/barricade/barrels/four/Initialize(mapload, material_name)
	. = ..(mapload)
	color = null
	set_max_health(340)


/obj/structure/barricade/sandbag
	build_recipe = /datum/stack_recipe/furniture/barricade/sandbag
	brace_shape = "edge"
	name = "heavy duty sandbag"
	desc = "Effective at blocking bullets, but it gets in the way."
	icon = 'icons/map_project/sandbags.dmi'
	icon_state = "sandbag"
	atom_flags = ATOM_FLAG_NO_TEMP_CHANGE
	spiky = TRUE
	material = MATERIAL_CLOTH
	edge_cover = TRUE
	cover_bonus = 25

/obj/structure/barricade/sandbag/Initialize(mapload, material_name)
	. = ..(mapload)
	color = null
	set_max_health(240)

/obj/structure/barricade/sandbag/on_update_icon()
	layer = dir == SOUTH && density ? ABOVE_HUMAN_LAYER : initial(layer)
	return ..()

/obj/structure/barricade/sandbag/CanPass(atom/movable/mover, turf/target, height=0, air_group=0)
	if (!istype(mover) || mover.checkpass(PASS_FLAG_TABLE))
		return TRUE
	if (get_dir(loc, target) == dir)
		return !density
	return TRUE

/obj/structure/barricade/sandbag/CheckExit(atom/movable/O, turf/target)
	if (istype(O) && O.checkpass(PASS_FLAG_TABLE))
		return 1
	if (get_dir(O.loc, target) == dir)
		if (!density)
			return 1
		return 0
	return 1

/obj/structure/barricade/sandbag/rotate(mob/user)
	if(!CanPhysicallyInteract(user))
		to_chat(user, SPAN_NOTICE("You can't interact with \the [src] right now!"))
		return

	set_dir(turn(dir, 90))

/obj/structure/barricade/sandbag/earth
	name = "earthen parapet"
	icon = 'icons/obj/warfare.dmi'
	icon_state = "dirt_wall"
	material = MATERIAL_SANDSTONE
	cover_bonus = 15

/obj/structure/barricade/sandbag/earth/repair_material()
	return "a shovel on Help intent"

/obj/structure/barricade/sandbag/earth/can_patch(obj/item/stack/supply)
	return FALSE

/obj/structure/barricade/sandbag/earth/Initialize(mapload, material_name)
	. = ..(mapload)
	desc = "A low mound of packed earth."
	set_max_health(100)

/obj/structure/barricade/sandbag/earth/examine(mob/user)
	. = ..()
	to_chat(user, SPAN_NOTICE("Use a shovel on Help intent to pack the earth down, or another intent to level it."))

/obj/structure/barricade/sandbag/earth/use_tool(obj/item/tool, mob/user, list/click_params)
	if(istype(tool, /obj/item/shovel))
		var/repairing = user.a_intent == I_HELP
		if(repairing && !get_damage_value())
			USE_FEEDBACK_FAILURE("The earth is already packed tight.")
			return TRUE
		if(do_after(user, 3 SECONDS, src, DO_PUBLIC_UNIQUE) && user.use_sanity_check(src, tool))
			if(repairing)
				mod_health(ceil(get_max_health() / 2))
			else
				qdel(src)
		return TRUE
	return ..()

/obj/structure/barricade/sandbag/dismantle()
	qdel(src)

/obj/structure/barricade/sandbagwall/dismantle()
	qdel(src)

/turf/simulated/floor/proc/loose_earth()
	return trench_surface() in list("grass", "dirt", "scorched earth", "sand", "packed sand", "beach sand", "asteroid sand", "chlorinated sand")

/turf/simulated/floor/CtrlShiftClick(mob/user)
	if(!isliving(user))
		return ..()
	var/obj/item/shovel/shovel = user.get_active_hand()
	if(!istype(shovel))
		return ..()
	var/facing = user.loc == src ? user.dir : get_dir(user, src)
	if(!(facing in GLOB.cardinal) || !loose_earth() || !can_entrench(user))
		to_chat(user, SPAN_WARNING("Face a cardinal direction on clear, loose earth or stand directly beside it."))
		return TRUE
	playsound(src, 'sound/effects/dig_shovel.ogg', 50, TRUE)
	if(do_after(user, shovel.trench_delay("dirt"), src, DO_PUBLIC_UNIQUE) && user.use_sanity_check(src, shovel) && loose_earth() && can_entrench(user))
		var/obj/structure/barricade/sandbag/earth/bank = new(src)
		bank.set_dir(facing)
	return TRUE

/obj/item/stack/material/cloth/use_tool(obj/item/tool, mob/living/user, list/click_params)
	if(!istype(tool, /obj/item/shovel))
		return ..()
	var/turf/simulated/floor/site = get_turf(src)
	if((loc != user && loc != site) || !istype(site) || !site.loose_earth() || !site.can_entrench(user))
		to_chat(user, SPAN_WARNING("Fill sandbags on clear, loose earth."))
		return TRUE
	var/count = min(4, get_amount())
	to_chat(user, SPAN_NOTICE("You start filling [count] sandbag\s."))
	playsound(site, 'sound/effects/dig_shovel.ogg', 50, TRUE)
	if(!do_after(user, count * 2 SECONDS, src, DO_PUBLIC_UNIQUE))
		return TRUE
	if(!user.use_sanity_check(src, tool) || site != get_turf(src) || !site.loose_earth() || !site.can_entrench(user) || !use(count))
		return TRUE
	var/obj/item/stack/sandbag/bags = new(site, count)
	bags.add_to_stacks(user, TRUE)
	return TRUE

/obj/item/stack/sandbag
	name = "filled sandbags"
	desc = "Use these to build low cover or a sandbag wall."
	icon = 'icons/obj/warfare.dmi'
	icon_state = "sandbag"
	singular_name = "sandbag"
	max_amount = 8
	w_class = ITEM_SIZE_LARGE

/obj/item/stack/sandbag/Initialize()
	. = ..()
	recipes = list(new /datum/stack_recipe/furniture/barricade/sandbag, new /datum/stack_recipe/furniture/barricade/sandbagwall)

/obj/structure/barricade/sandbagwall
	build_recipe = /datum/stack_recipe/furniture/barricade/sandbagwall
	name = "sandbag wall"
	desc = "A big sandbag that serves as a barricade of sorts."
	icon = 'icons/map_project/sandbag_wall.dmi'
	icon_state = "solo"
	atom_flags = ATOM_FLAG_NO_TEMP_CHANGE
	spiky = TRUE
	material = MATERIAL_CLOTH
	cover_bonus = 35

/obj/structure/barricade/sandbagwall/Initialize(mapload, material_name)
	. = ..(mapload)
	color = null
	set_max_health(440)

/obj/structure/barricade/concrete
	build_recipe = /datum/stack_recipe/furniture/barricade/concrete
	brace_shape = "edge"
	name = "concrete barrier"
	desc = "Very effective at blocking bullets, but it gets in the way."
	icon = 'icons/obj/warfare.dmi'
	icon_state = "concrete_block"
	atom_flags = ATOM_FLAG_NO_TEMP_CHANGE
	spiky = TRUE
	material = MATERIAL_CONCRETE
	edge_cover = TRUE
	cover_bonus = 35

/obj/structure/barricade/concrete/Initialize(mapload, material_name)
	. = ..(mapload)
	color = null
	set_max_health(640)

/obj/structure/barricade/concrete/firing_slit
	build_recipe = /datum/stack_recipe/furniture/barricade/firing_slit
	name = "rockcrete firing slit"
	cover_bonus = 45

/obj/structure/barricade/concrete/firing_slit/Initialize(mapload, material_name)
	. = ..(mapload)
	desc = "A narrow opening between two rockcrete slabs. Stand against the protected side to fire through it."
	update_icon()

/obj/structure/barricade/concrete/firing_slit/on_update_icon()
	ClearOverlays()
	. = ..()
	var/image/upper = image(icon, icon_state = icon_state, dir = dir)
	upper.pixel_y = 21
	AddOverlays(upper)


/obj/structure/barricade/concrete/rotate(mob/user)
	if(!CanPhysicallyInteract(user))
		to_chat(user, SPAN_NOTICE("You can't interact with \the [src] right now!"))
		return

	set_dir(turn(dir, 90))

/obj/structure/barricade/concrete/on_update_icon()
	layer = dir == SOUTH && density ? ABOVE_HUMAN_LAYER : initial(layer)
	return ..()

/obj/structure/barricade/concrete/CanPass(atom/movable/mover, turf/target, height=0, air_group=0)
	if (!istype(mover) || mover.checkpass(PASS_FLAG_TABLE))
		return TRUE
	if (get_dir(loc, target) == dir)
		return !density
	return TRUE

/obj/structure/barricade/concrete/CheckExit(atom/movable/O, turf/target)
	if (istype(O) && O.checkpass(PASS_FLAG_TABLE))
		return 1
	if (get_dir(O.loc, target) == dir)
		if (!density)
			return 1
		return 0
	return 1

/obj/item/stack/barbwire
	name = "barbed wire"
	desc = "Use this to place down barbwire in front of your position."
	icon = 'icons/obj/warfare.dmi'
	icon_state = "barbwire_item"
	amount = 5
	max_amount = 5
	w_class = ITEM_SIZE_LARGE //fuck off you're not putting 30 stacks in your satchel

/obj/item/stack/barbwire/attack_self(mob/user)
	if(!ishuman(user))
		return
	var/mob/living/carbon/human/H = user
	var/turf/simulated/floor/site = get_step(user, user.dir)
	if(!istype(site) || !site.can_place_barricade())
		to_chat(user, SPAN_WARNING("There's no room for barbed wire there."))
		return
	visible_message("[user] begins to place the [src]!")
	if(!do_after(user, 15 SECONDS, site, DO_PUBLIC_UNIQUE) || !user.use_sanity_check(site, src) || !site.can_place_barricade())
		return
	if(user.skill_fail_prob(SKILL_CONSTRUCTION, 80, SKILL_TRAINED))
		playsound(loc, 'sound/weapons/stab2.ogg', 50, TRUE)
		H.apply_damage(14, DAMAGE_BRUTE, pick(BP_L_HAND, BP_R_HAND), damage_flags = DAMAGE_FLAG_SHARP, used_weapon = src)
		to_chat(H, "You fail to assemble the [src], cutting your hand!")
	else if(use(1))
		var/obj/structure/barricade/barbed/wire = new(site)
		wire.from_roll = TRUE

/obj/structure/barricade/barbed
	var/from_roll = FALSE
	build_recipe = /datum/stack_recipe/furniture/barricade/barbed
	brace_shape = "wire"
	name = "barbed wire barricade"
	icon = 'icons/obj/warfare.dmi'
	icon_state = "barbwire"
	anchored = TRUE
	atom_flags = ATOM_FLAG_NO_TEMP_CHANGE
	spiky = TRUE
	material = MATERIAL_STEEL
	var/damage = 22
	cover_bonus = 0

/obj/structure/barricade/barbed/Initialize(mapload, material_name)
	. = ..(mapload)
	color = null
	set_max_health(240)

/obj/structure/barricade/barbed/repair_material()
	return from_roll ? "a length of barbed wire" : ..()

/obj/structure/barricade/barbed/can_patch(obj/item/stack/supply)
	return from_roll ? istype(supply, /obj/item/stack/barbwire) : ..()

/obj/structure/barricade/barbed/patch_amount()
	if(from_roll)
		return bracing ? ceil(get_max_health() * 1.15 / 3) : get_max_health()
	return ..()

/obj/structure/barricade/barbed/dismantle()
	if(from_roll)
		qdel(src)
	else
		..()

/obj/structure/barricade/barbed/Crossed(mob/living/victim)
	. = ..()
	if(!isliving(victim))
		return
	if(victim.moving && !victim.is_floating && type == /obj/structure/barricade/barbed)
		victim.ExtraMoveCooldown(1 SECOND)
	if(world.time - victim.last_bumped <= 5) //spam guard
		return FALSE
	victim.last_bumped = world.time
	if(victim.evade_hazard(src, 14))
		return
	var/damage_holder = damage
	var/target_zone = pick(BP_CHEST, BP_GROIN, BP_L_LEG, BP_R_LEG)

	if(MOVING_DELIBERATELY(victim)) //creeping into this is less hurty than walking
		damage_holder = (damage / 4)

	if(isanimal(victim)) //simple animals have simple health, reduce our damage
		damage_holder = (damage / 3)

	victim.apply_damage(damage_holder, DAMAGE_BRUTE, target_zone, damage_flags = DAMAGE_FLAG_SHARP, used_weapon = src)
	visible_message(SPAN_DANGER("\The [victim] is gored by \the [src]!"))

/obj/structure/barricade/barbed/CanPass(atom/movable/mover, turf/target, height=0, air_group=0)
		return 1

/obj/structure/barricade/barbed/necro
	brace_shape = null
	name = "infestor mouth"
	icon = 'icons/turf/flooring/decals.dmi'
	icon_state = "necro2"
	material = MATERIAL_BONE_CARTILAGE
	damage = 40

/obj/structure/barricade/spike
	icon = 'icons/obj/structures/structures.dmi'
	brace_shape = "spike"
	name = "spiked barricade"
	cover_bonus = 0
	icon_state = "cheval"
	atom_flags = ATOM_FLAG_NO_TEMP_CHANGE
	spiky = TRUE

	var/spike_overlay = "cheval_spikes"
	var/material/rod_material
	var/damage //how badly it smarts when you run into this like a rube
	var/list/poke_description = list("gored", "spiked", "speared", "stuck", "stabbed")

/obj/structure/barricade/spike/Initialize(mapload, material_name, rod_material_name)
	. = ..(mapload, material_name)
	if(!rod_material_name)
		rod_material_name = MATERIAL_WOOD
	rod_material = SSmaterials.get_material_by_name("[rod_material_name]")
	SetName("spiked barricade")
	desc = "A rather simple [material.display_name] spiked barricade, also known as a cheval-de-frise. It menaces with spikes of [rod_material.display_name] which look like they would hurt to walk in to."
	damage = (rod_material.hardness * 0.85)
	AddOverlays(overlay_image(icon, spike_overlay, color = rod_material.icon_colour, flags = RESET_COLOR))

/obj/structure/barricade/spike/Bumped(mob/living/victim)
	. = ..()
	if(!isliving(victim))
		return
	if(world.time - victim.last_bumped <= 15) //spam guard
		return FALSE
	victim.last_bumped = world.time
	if(victim.evade_hazard(src, 14))
		return
	var/damage_holder = damage
	var/target_zone = pick(BP_CHEST, BP_GROIN, BP_L_LEG, BP_R_LEG)

	if(MOVING_DELIBERATELY(victim)) //creeping into this is less hurty than walking
		damage_holder = (damage / 4)

	if(isanimal(victim)) //simple animals have simple health, reduce our damage
		damage_holder = (damage / 4)

	victim.apply_damage(damage_holder, DAMAGE_BRUTE, target_zone, damage_flags = DAMAGE_FLAG_SHARP, used_weapon = src)
	visible_message(SPAN_DANGER("\The [victim] is [pick(poke_description)] by \the [src]!"))
