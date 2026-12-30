/obj/item/organ/internal/augment/active/polytool
	dice_controlled = TRUE
	var/obj/item/deployed_tool
	name = "polytool embedded module"
	action_button_name = "Deploy Tool"
	icon_state = "multitool"
	augment_slots = AUGMENT_HAND
	var/list/items = list()
	var/list/paths = list() //We may lose them
	augment_flags = AUGMENT_MECHANICAL | AUGMENT_SCANNABLE


/obj/item/organ/internal/augment/active/polytool/Initialize()
	. = ..()
	for (var/path in paths)
		var/obj/item/I = new path (src)
		I.canremove = FALSE
		items += I


/obj/item/organ/internal/augment/active/polytool/disengage()
	var/obj/item/tool = deployed_tool
	if(tool && tool.loc == owner && owner.drop_from_inventory(tool, src))
		items |= tool

/obj/item/organ/internal/augment/active/polytool/Destroy()
	if(owner && !QDELETED(owner))
		disengage()
	if(deployed_tool)
		holding_dropped(deployed_tool)
	QDEL_NULL_LIST(items)
	. = ..()


/obj/item/organ/internal/augment/active/polytool/proc/holding_dropped(obj/item/I)
	deployed_tool = null
	GLOB.item_unequipped_event.unregister(I, src)
	if (I.loc != src)
		I.canremove = TRUE


/obj/item/organ/internal/augment/active/polytool/proc/deploy_tool(obj/item/tool, slot)
	if(deployed_tool || !tool || !(tool in items) || tool.loc != src || !owner.equip_to_slot_if_possible(tool, slot))
		return FALSE
	deployed_tool = tool
	items -= tool
	GLOB.item_unequipped_event.register(tool, src, PROC_REF(holding_dropped))
	return TRUE

/obj/item/organ/internal/augment/active/polytool/activate()
	if (!can_activate())
		return
	var/slot = null
	if (limb.organ_tag in list(BP_L_ARM, BP_L_HAND))
		slot = slot_l_hand
	else if (limb.organ_tag in list(BP_R_ARM, BP_R_HAND))
		slot = slot_r_hand
	var/obj/I = slot == slot_l_hand ? owner.l_hand : owner.r_hand
	if (I)
		if (I == deployed_tool)
			if (!owner.drop_from_inventory(I, src))
				to_chat(owner, "\the [I] fails to retract.")
				return
			items |= I
			var/datum/pronouns/pronouns = owner.choose_from_pronouns()
			owner.visible_message(
				SPAN_WARNING("[owner] retracts [pronouns.his] [I] into [pronouns.his] [limb]."),
				SPAN_NOTICE("You retract your [I] into your [limb].")
			)
		else
			to_chat(owner, SPAN_WARNING("Free your hand before extending a tool."))
	else
		var/mob/living/carbon/human/user = owner
		var/obj/item/organ/internal/augment/active/dice/controller = user.get_dice()
		var/obj/item/item = input(user, "Select a tool to extend.") as null|anything in items
		if(!item || !owner || owner != user || !(src in owner.internal_organs) || owner.get_dice() != controller || !can_activate())
			return
		if(deploy_tool(item, slot))
			var/datum/pronouns/pronouns = owner.choose_from_pronouns()
			owner.visible_message(
				SPAN_WARNING("[owner] extends [pronouns.his] [item.name] from [pronouns.his] [limb]."),
				SPAN_NOTICE("You extend your [item.name] from your [limb].")
			)
