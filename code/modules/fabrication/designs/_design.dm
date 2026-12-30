/datum/fabricator_recipe
	var/name
	var/path
	var/hidden
	var/category = "General"
	var/list/resources
	var/list/fabricator_types = list(
		FABRICATOR_CLASS_GENERAL
	)
	var/build_time = 5 SECONDS
	var/datum/design/pattern
	var/ignore_materials = list(
		/material/waste = TRUE
	)

// Populate name and resources from the product type.
/datum/fabricator_recipe/New()
	..()
	if(!path)
		return
	if(!name)
		var/obj/O = path
		name = initial(O.name)
	if(!resources)
		resources = list()
	var/obj/item/I = new path
	if(length(I.matter))
		for(var/material in I.matter)
			var/material/M = SSmaterials.get_material_by_name(material)
			if(istype(M) && !ignore_materials[M.type])
				resources[M.type] = I.matter[material] * FABRICATOR_EXTRA_COST_FACTOR
	if(I.reagents && length(I.reagents.reagent_list))
		for(var/datum/reagent/R in I.reagents.reagent_list)
			resources[R.type] = R.volume * FABRICATOR_EXTRA_COST_FACTOR
	qdel(I)

/datum/design/var/datum/fabricator_recipe/linked_recipe

// The design owns the print rules. Only translate the stock keys for the autolathe.
/datum/design/proc/autolathe_recipe()
	if(!protolathe_pattern())
		return
	if(linked_recipe)
		return linked_recipe
	var/list/cost = chemicals.Copy()
	for(var/key in materials)
		var/material/M = SSmaterials.get_material_by_name(key)
		if(!M)
			return
		cost[M.type] = materials[key]
	linked_recipe = new
	linked_recipe.pattern = src
	linked_recipe.path = build_path
	linked_recipe.name = name
	linked_recipe.resources = cost
	linked_recipe.build_time = print_time() * SSmachines.wait
	return linked_recipe

/datum/fabricator_recipe/proc/resource_cost(key, efficiency)
	if(pattern)
		if(ispath(key, /material))
			var/material/M = key
			return pattern.material_cost(initial(M.name), efficiency)
		return resources[key] * efficiency
	return round(resources[key] * efficiency)
