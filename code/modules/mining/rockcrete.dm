/obj/item/stack/building_stone
	name = "rough stone"
	desc = "Strike the stack with a pickaxe, sledgehammer or mining drill to crush it."
	icon = 'icons/obj/materials/ore.dmi'
	icon_state = "lump"
	singular_name = "stone"
	plural_name = "stones"
	max_amount = 20
	w_class = ITEM_SIZE_LARGE

/obj/item/stack/building_stone/crushed
	name = "crushed stone"
	desc = "Use steel rods on this aggregate. Three measures and one rod make a rockcrete block."
	icon_state = "dust"
	singular_name = "measure of crushed stone"
	plural_name = "measures of crushed stone"

/obj/item/stack/building_stone/use_tool(obj/item/tool, mob/living/user, list/click_params)
	if(!istype(tool, /obj/item/pickaxe))
		return ..()
	var/obj/item/pickaxe/pick = tool
	if(!pick.trench_delay("barren rock"))
		return TRUE
	var/count = amount
	var/atom/start = loc
	if(!isturf(start) && start != user)
		return TRUE
	playsound(src, pick.drill_sound, 50, TRUE)
	to_chat(user, SPAN_NOTICE("You start crushing \the [src]."))
	if(!do_after(user, 1 SECOND + count * 2, src, DO_PUBLIC_UNIQUE))
		return TRUE
	if(!user.use_sanity_check(src, tool) || loc != start || amount != count)
		return TRUE
	var/obj/item/stack/building_stone/crushed/result = new(get_turf(src), count)
	transfer_fingerprints_to(result)
	qdel(src)
	if(start == user)
		user.put_in_hands(result)
	return TRUE

/obj/item/stack/building_stone/crushed/use_tool(obj/item/tool, mob/living/user, list/click_params)
	if(istype(tool, /obj/item/pickaxe))
		to_chat(user, SPAN_NOTICE("The stone is already crushed."))
		return TRUE
	if(!istype(tool, /obj/item/stack/material/rods))
		return ..()
	var/obj/item/stack/material/rods/rods = tool
	if(rods.material.name != MATERIAL_STEEL || rods.reinf_material)
		to_chat(user, SPAN_WARNING("You need steel rods."))
		return TRUE
	var/blocks = min(round(amount / 3), rods.get_amount())
	if(blocks < 1)
		to_chat(user, SPAN_WARNING("Each block needs three measures of crushed stone and one steel rod."))
		return TRUE
	var/atom/start = loc
	if(!isturf(start) && start != user)
		return TRUE
	to_chat(user, SPAN_NOTICE("You start making [blocks] rockcrete block\s."))
	if(!do_after(user, blocks * 2 SECONDS, src, DO_PUBLIC_UNIQUE))
		return TRUE
	if(!user.use_sanity_check(src, rods) || loc != start || !can_use(3 * blocks) || !rods.can_use(blocks))
		return TRUE
	var/turf/site = get_turf(src)
	rods.use(blocks)
	use(3 * blocks)
	var/obj/item/stack/material/rockcrete/result = new(site, blocks)
	if(start == user)
		user.put_in_hands(result)
	return TRUE

/turf/proc/drop_building_stone(count)
	for(var/obj/item/stack/building_stone/stack in src)
		if(stack.type != /obj/item/stack/building_stone)
			continue
		var/fit = min(count, stack.max_amount - stack.amount)
		if(fit > 0)
			stack.add(fit)
			count -= fit
		if(!count)
			return
	new /obj/item/stack/building_stone(src, count)

/turf/simulated/floor
	var/stone_searched = FALSE

/turf/simulated/floor/proc/yield_trench_stone(surface)
	if(stone_searched)
		return
	stone_searched = TRUE
	switch(surface)
		if("barren rock", "volcanic rock", "basalt")
			drop_building_stone(rand(4, 6))
		if("dirt", "grass", "scorched earth", "packed sand")
			if(prob(20))
				drop_building_stone(1)

/turf/simulated/floor/proc/quarry_stone(obj/item/pickaxe/pick, mob/living/user)
	var/surface = trench_surface()
	if(!(surface in list("barren rock", "volcanic rock", "basalt")))
		return FALSE
	if(!pick.trench_delay(surface) || trench || !can_entrench(user))
		return TRUE
	playsound(src, pick.drill_sound, 50, TRUE)
	to_chat(user, SPAN_NOTICE("You begin breaking loose some stone."))
	if(do_after(user, max(3 SECONDS, pick.digspeed * 2), src, DO_PUBLIC_UNIQUE))
		if(user.use_sanity_check(src, pick) && !trench && trench_surface() == surface && can_entrench(user))
			drop_building_stone(rand(1, 2))
	return TRUE
