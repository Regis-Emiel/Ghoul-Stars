#define PRINT_MULTIPLIER_DIVISOR 5

/obj/machinery/fabricator/ui_interact(mob/user, ui_key = "rcon", datum/nanoui/ui=null, force_open=1)

	var/list/data = list()

	data["category"] =   show_category
	data["functional"] = is_functioning()

	if(is_functioning())

		var/current_storage =  list()
		data["material_storage"] =  current_storage
		for(var/material in stored_material)
			var/list/material_data = list()
			var/mat_name = capitalize(stored_substances_to_names[material])
			material_data["name"] =        mat_name
			material_data["stored"] =      stored_material[material]
			material_data["max"] =         storage_capacity[material]
			material_data["eject_key"] = stored_substances_to_names[material]
			material_data["eject_label"] =   ispath(material, /material) ? "Eject" : "Flush"
			data["material_storage"] += list(material_data)

		var/datum/research/research = linked_research()
		if(protolathe_link)
			data["forge"] = research ? "Protolathe linked. Select a Forge category for research patterns." : "Protolathe offline. Restore the link or cancel paused work."
		var/list/current_build = list()
		data["current_build"] = current_build
		if(currently_building)
			current_build["name"] =       currently_building.target_recipe.name
			if(currently_building.target_recipe.pattern && !has_pattern(currently_building.target_recipe))
				data["paused_order"] = "\ref[currently_building]"
			current_build["multiplier"] = currently_building.multiplier
			current_build["progress"] =   "[100-round((currently_building.remaining_time/build_duration(currently_building.target_recipe))*100)]%"
		else
			current_build["name"] =       "Nothing."
			current_build["multiplier"] = "-"
			current_build["progress"] =   "-"

		data["build_queue"] = list()
		if(length(queued_orders))
			for(var/datum/fabricator_build_order/order in queued_orders)
				var/list/order_data = list()
				order_data["name"] = order.target_recipe.name
				order_data["multiplier"] = order.multiplier
				order_data["reference"] = "\ref[order]"
				data["build_queue"] += list(order_data)
		else
			var/list/order_data = list()
			order_data["name"] = "Nothing."
			order_data["multiplier"] = "-"
			data["build_queue"] += list(order_data)

		data["build_options"] = list()
		var/list/options = SSfabrication.get_recipes(fabricator_class)
		if(findtext(show_category, "Forge - ") == 1)
			options = list()
			if(research)
				for(var/datum/design/D in research.known_designs)
					if(D.protolathe_pattern() && D.forge_category() == show_category)
						var/datum/fabricator_recipe/linked = D.autolathe_recipe()
						if(linked)
							options += linked
		for(var/datum/fabricator_recipe/R in options)
			if(!R.pattern && ((R.hidden && !(fab_status_flags & FAB_HACKED)) || (show_category != "All" && show_category != R.category)))
				continue
			var/list/build_option = list()
			var/max_sheets = 0
			build_option["name"] =      R.name
			build_option["reference"] = "\ref[R]"
			build_option["illegal"] =   R.hidden
			if(!length(R.resources))
				build_option["cost"] = "No resources required."
				max_sheets = 100
			else
				//Make sure it's buildable and list required resources.
				var/list/material_components = list()
				for(var/material in R.resources)
					var/cost = R.resource_cost(material, mat_efficiency)
					if(!cost)
						continue
					var/sheets = floor(stored_material[material] / cost)
					if(max_sheets > sheets)
						max_sheets = sheets
					if(stored_material[material] < cost)
						build_option["unavailable"] = 1
					material_components += "[cost] [stored_substances_to_names[material]]"
				build_option["cost"] = "[capitalize(jointext(material_components, ", "))]."
			if(R.pattern)
				build_option["cost"] += " [ceil(build_duration(R) / (10 * build_time_multiplier))]s."
				if(R.pattern.finish_difficulty)
					build_option["cost"] += " Unfinished. [R.pattern.finishing_info()]."
			else if(ispath(R.path, /obj/item/stack) && max_sheets >= PRINT_MULTIPLIER_DIVISOR)
				var/obj/item/stack/R_stack = R.path
				build_option["multipliers"] = list()
				for(var/i = 1 to floor(min(initial(R_stack.max_amount), max_sheets)/PRINT_MULTIPLIER_DIVISOR))
					var/mult = i * PRINT_MULTIPLIER_DIVISOR
					build_option["multipliers"] += list(list("label" = "x[mult]", "multiplier" = mult))
			data["build_options"] += list(build_option)

	ui = SSnano.try_update_ui(user, src, ui_key, ui, data, force_open)
	if (!ui)
		ui = new(user, src, ui_key, "fabricator.tmpl", "[capitalize(name)]", 780, 580, state = GLOB.physical_state)
		ui.set_initial_data(data)
		ui.open()
		ui.set_auto_update(1)

/obj/machinery/fabricator/interface_interact(mob/user)
	ui_interact(user)
	return TRUE

#undef PRINT_MULTIPLIER_DIVISOR
