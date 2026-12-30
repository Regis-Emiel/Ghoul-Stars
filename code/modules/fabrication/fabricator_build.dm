/obj/machinery/fabricator/proc/update_current_build(spend_time)

	if(!istype(currently_building) || !is_functioning())
		return

	var/datum/fabricator_recipe/recipe = currently_building.target_recipe
	if(recipe.pattern && !has_pattern(recipe))
		return

	// Decrement our current build timer.
	currently_building.remaining_time -= max(1, spend_time * build_time_multiplier)
	if(currently_building.remaining_time > 0)
		return

	// Print the item.
	if(recipe.pattern)
		recipe.pattern.print_pattern(get_turf(src), src, currently_building.efficiency)
	else if(ispath(recipe.path, /obj/item/gun/projectile))
		new recipe.path(get_turf(src), TRUE)
	else if(ispath(currently_building.target_recipe.path, /obj/item/stack))
		new currently_building.target_recipe.path(get_turf(src), amount = currently_building.multiplier)
	else
		new currently_building.target_recipe.path(get_turf(src))
	QDEL_NULL(currently_building)
	get_next_build()
	update_icon()

/obj/machinery/fabricator/proc/start_building()
	if(!(fab_status_flags & FAB_BUSY) && is_functioning())
		fab_status_flags |= FAB_BUSY
		playsound(src, pick('sound/machines/lathe1.ogg', 'sound/machines/lathe2.ogg', 'sound/machines/lathe3.ogg'), 35, TRUE, -2)
		update_use_power(POWER_USE_ACTIVE)
		update_icon()

/obj/machinery/fabricator/proc/stop_building()
	if(fab_status_flags & FAB_BUSY)
		fab_status_flags &= ~FAB_BUSY
		update_use_power(POWER_USE_IDLE)
		update_icon()

/obj/machinery/fabricator/proc/get_next_build()
	currently_building = null
	if(length(queued_orders))
		currently_building = queued_orders[1]
		queued_orders -= currently_building
		start_building()
	else
		stop_building()
	updateUsrDialog()

/obj/machinery/fabricator/proc/try_queue_build(datum/fabricator_recipe/recipe, multiplier)

	// Do some basic sanity checking.
	if(!is_functioning() || !istype(recipe))
		return
	if(recipe.pattern)
		if(!has_pattern(recipe))
			return
	else if(!(recipe in SSfabrication.get_recipes(fabricator_class)) || (recipe.hidden && !(fab_status_flags & FAB_HACKED)))
		return
	multiplier = sanitize_integer(multiplier, 1, 100, 1)
	if(multiplier > 1)
		multiplier = 1

	// Check if sufficient resources exist.
	for(var/material in recipe.resources)
		if(isnull(stored_material[material]) || stored_material[material] < recipe.resource_cost(material, mat_efficiency) * multiplier)
			return

	// Generate and track a new order.
	var/datum/fabricator_build_order/order = new
	order.efficiency = mat_efficiency
	order.remaining_time = build_duration(recipe)
	order.target_recipe =  recipe
	order.multiplier =     multiplier
	queued_orders +=       order

	// Remove/earmark resources.
	for(var/material in recipe.resources)
		var/removed_mat = recipe.resource_cost(material, mat_efficiency) * multiplier
		stored_material[material] = max(0, stored_material[material] - removed_mat)
		order.earmarked_materials[material] = removed_mat

	if(!currently_building)
		get_next_build()
	else
		start_building()

/obj/machinery/fabricator/proc/has_pattern(datum/fabricator_recipe/recipe)
	var/datum/research/files = linked_research()
	if(!files || recipe.pattern.linked_recipe != recipe)
		return FALSE
	return (recipe.pattern in files.known_designs)

/obj/machinery/fabricator/proc/build_duration(datum/fabricator_recipe/recipe)
	if(fabricator_class != FABRICATOR_CLASS_GENERAL)
		return recipe.build_time
	var/duration = recipe.build_time * 3
	if(!recipe.pattern && (ispath(recipe.path, /obj/item/gun) || ispath(recipe.path, /obj/item/clothing/suit/armor) || ispath(recipe.path, /obj/item/clothing/head/helmet)))
		duration *= 2
	return duration
