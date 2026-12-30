// Recipes alternate tools and sheets. Each sheet completes a usable repair.
/singleton/armor_repair
	var/list/steps
	var/tape = FALSE

/singleton/armor_repair/cloth
	steps = list("cutters", MATERIAL_CLOTH)
	tape = TRUE

/singleton/armor_repair/leather
	steps = list("cutters", MATERIAL_LEATHER_GENERIC)
	tape = TRUE

/singleton/armor_repair/flak
	steps = list("screwdriver", MATERIAL_CLOTH, "wrench", MATERIAL_STEEL)
	tape = TRUE

/singleton/armor_repair/flak_helmet
	steps = list("wrench", MATERIAL_STEEL)
	tape = TRUE

/singleton/armor_repair/metal
	steps = list("welder", MATERIAL_STEEL)

/singleton/armor_repair/plating
	steps = list("welder", MATERIAL_PLASTEEL, "wrench", MATERIAL_STEEL)

/singleton/armor_repair/carapace
	steps = list("wrench", MATERIAL_PLASTEEL, "welder", MATERIAL_STEEL)
	tape = TRUE

/singleton/armor_repair/power
	steps = list("wrench", MATERIAL_CERAMITE, "welder", MATERIAL_PLASTEEL)

/singleton/armor_repair/astartes
	steps = list("wrench", MATERIAL_CERAMITE_PLASTEEL, "welder", MATERIAL_CERAMITE)

/singleton/armor_repair/voidsuit
	steps = list("wrench", MATERIAL_PLASTEEL, "wrench", MATERIAL_CLOTH)
	tape = TRUE

/obj/item
	var/armor_repair_type
	var/armor_repair_index = 1

/obj/item/organ/internal/augment/use_tool(obj/item/tool, mob/living/user, list/click_params)
	if(armor_wear && try_armor_repair(tool, user))
		return TRUE
	return ..()

/obj/item/proc/ruined_insert()
	return FALSE

/obj/item/clothing/accessory/armor_plate/ruined_insert()
	return slot == ACCESSORY_SLOT_ARMOR_CHEST && (accessory_flags & ACCESSORY_REMOVABLE) && armor_wear >= armor_durability()

/obj/item/proc/armor_repair_step()
	if(!armor_repair_type || armor_wear <= 0 || ruined_insert())
		return
	var/singleton/armor_repair/recipe = GET_SINGLETON(armor_repair_type)
	return recipe.steps[armor_repair_index]

/obj/item/proc/armor_repair_hint()
	var/step = armor_repair_step()
	if(!step)
		return ruined_insert() ? "The insert is ruined. Replace it." : null
	switch(step)
		if("welder")
			return "It needs welding."
		if("wrench")
			return "Tighten the fittings with a wrench."
		if("screwdriver")
			return "Undo the fasteners with a screwdriver."
		if("cutters")
			return "Trim the torn edges with wirecutters."
		if(MATERIAL_PLASTEEL)
			if(armor_repair_type == /singleton/armor_repair/carapace)
				return "Reinforce it with a sheet of plasteel or armourplas."
	return "It needs a sheet of [step]."

/obj/item/proc/armor_condition()
	var/maximum = armor_durability()
	if(!maximum)
		return
	var/left = max(0, maximum - armor_wear)
	var/line = "Durability: [round(left, 0.1)]/[maximum] ([round(100 * left / maximum, 0.1)]%)."
	var/effectiveness = armor_effectiveness()
	if(effectiveness < 1)
		line += " Protection is reduced by [round(100 * (1 - effectiveness))]%."
	if(ruined_insert())
		line += " The insert is ruined. Replace it."
	return line

/obj/item/proc/can_tape_armor()
	if(!armor_repair_type || istype(src, /obj/item/clothing/accessory/armor_plate))
		return FALSE
	var/singleton/armor_repair/recipe = GET_SINGLETON(armor_repair_type)
	var/maximum = armor_durability()
	return recipe.tape && armor_wear > maximum * 0.25 && armor_wear <= maximum * 0.5

/obj/item/proc/armor_repair_matches(obj/item/tool)
	if(istype(tool, /obj/item/tape_roll))
		return can_tape_armor()
	var/step = armor_repair_step()
	switch(step)
		if(null)
			return FALSE
		if("welder")
			return isWelder(tool)
		if("wrench")
			return isWrench(tool)
		if("screwdriver")
			return isScrewdriver(tool)
		if("cutters")
			return isWirecutter(tool)
	var/obj/item/stack/material/sheets = tool
	if(!istype(sheets) || sheets.matter_multiplier < 1 || !sheets.can_use(1))
		return FALSE
	if(step == MATERIAL_LEATHER_GENERIC)
		return istype(sheets.material, /material/leather)
	if(step == MATERIAL_PLASTEEL && armor_repair_type == /singleton/armor_repair/carapace && sheets.material?.name == MATERIAL_ARMOURPLAS)
		return TRUE
	return sheets.material?.name == step

/obj/item/proc/armor_repair_access(mob/living/user)
	return isturf(loc) || (loc == user && user.get_inactive_hand() == src)

/obj/item/proc/armor_patch_value(material/M)
	if(istype(src, /obj/item/clothing/head))
		return 100
	if(istype(M, /material/leather))
		return 35
	switch(M.name)
		if(MATERIAL_CLOTH)
			return 30
		if(MATERIAL_PLASTEEL)
			return 50
		if(MATERIAL_ARMOURPLAS)
			return 60
		if(MATERIAL_CERAMITE)
			return 65
		if(MATERIAL_CERAMITE_PLASTEEL)
			return 80
	return 40

/obj/item/proc/finish_armor_repair(obj/item/tool, mob/living/user)
	if(!armor_repair_access(user) || !armor_repair_matches(tool))
		return FALSE
	if(istype(tool, /obj/item/tape_roll))
		var/obj/item/tape_roll/roll = tool
		if(!roll.use_strip())
			return FALSE
		var/maximum = armor_durability()
		armor_wear = max(maximum * 0.25, armor_wear - maximum * 0.04)
		return TRUE
	if(istype(tool, /obj/item/stack/material))
		var/obj/item/stack/material/sheets = tool
		var/restored = armor_patch_value(sheets.material)
		if(!sheets.use(1))
			return FALSE
		armor_wear = max(0, armor_wear - restored)
	else
		if(user.skill_fail_prob(SKILL_CONSTRUCTION, 60, SKILL_EXPERIENCED))
			to_chat(user, SPAN_WARNING("Your tool slips. [armor_repair_hint()]"))
			return FALSE
		if(isWelder(tool))
			var/obj/item/weldingtool/W = tool
			if(!W.remove_fuel(1, user))
				return FALSE
	var/singleton/armor_repair/recipe = GET_SINGLETON(armor_repair_type)
	var/step_count = istype(src, /obj/item/clothing/head) ? 2 : length(recipe.steps)
	armor_repair_index = armor_wear ? (armor_repair_index % step_count) + 1 : 1
	return TRUE

/obj/item/proc/try_armor_repair(obj/item/tool, mob/living/user)
	if(!armor_wear || !armor_repair_type || user.a_intent != I_HELP)
		return FALSE
	var/taping = istype(tool, /obj/item/tape_roll)
	if(!taping && !istype(tool, /obj/item/stack/material) && !isWelder(tool) && !isWrench(tool) && !isScrewdriver(tool) && !isWirecutter(tool))
		return FALSE
	if(!armor_repair_access(user))
		if(!taping)
			return FALSE
		to_chat(user, SPAN_WARNING("Remove \the [src] and lay it down or hold it in your free hand."))
		return TRUE
	if(!armor_repair_matches(tool))
		if(!taping && istype(src, /obj/item/clothing))
			var/obj/item/clothing/C = src
			if(C.attempt_store_item(tool, user, TRUE))
				return TRUE
		if(taping && !ruined_insert())
			to_chat(user, SPAN_WARNING("Duct tape can only patch flexible gear from 50% up to 75% durability."))
		to_chat(user, SPAN_NOTICE(armor_repair_hint()))
		return TRUE
	if(isWelder(tool))
		var/obj/item/weldingtool/W = tool
		if(!W.can_use(1, user))
			return TRUE
	var/step = armor_repair_index
	if(!do_after(user, 1.5 SECONDS, src, DO_PUBLIC_UNIQUE))
		return TRUE
	if(QDELETED(src) || QDELETED(tool) || user.get_active_hand() != tool || step != armor_repair_index || !user.use_sanity_check(src, tool))
		return TRUE
	if(finish_armor_repair(tool, user))
		var/hint = armor_repair_hint()
		to_chat(user, SPAN_NOTICE("[armor_condition()] [hint || "Repairs complete."]"))
	return TRUE

