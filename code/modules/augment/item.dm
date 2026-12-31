/**
* Toggleable physical equipment augment
* Specify a path on item to create on Initialize
* Specify a slot or leave null to discover on install
*/
/obj/item/organ/internal/augment/active/item
	dice_controlled = TRUE
	var/deploy_sound = 'sound/items/helmet_close.ogg'
	var/retract_sound = 'sound/items/helmet_open.ogg'
	var/obj/item/item
	var/slot
	var/tmp/spawn_empty = FALSE


/obj/item/organ/internal/augment/active/item/auspex
	name = "internal auspex"
	desc = "A retractable atmospheric sampler with a row of filters along the wrist."
	icon_state = "eye_science"
	augment_slots = AUGMENT_ARM
	action_button_name = "Deploy Auspex"
	item = /obj/item/device/scanner/gas

/obj/item/organ/internal/augment/active/item/diagnostic
	name = "integrated medical scanner"
	desc = "A folding diagnostic probe fitted to the forearm."
	icon_state = "iatric_monitor"
	augment_slots = AUGMENT_ARM
	action_button_name = "Deploy Medical Scanner"
	item = /obj/item/device/scanner/health

/obj/item/organ/internal/augment/active/item/injector
	name = "integrated injector"
	augment_flags = AUGMENT_MECHANICAL | AUGMENT_SCANNABLE | AUGMENT_INSPECTABLE
	desc = "A retractable hypospray with a socket for a standard medical vial."
	icon_state = "leukosuite"
	augment_slots = AUGMENT_ARM
	action_button_name = "Deploy Injector"
	item = /obj/item/reagent_containers/hypospray/vial


// Organ construction consumes the DNA argument before Initialize runs.
/obj/item/organ/internal/augment/active/item/New(holder, datum/dna/given_dna, empty_weapon = FALSE)
	spawn_empty = empty_weapon
	..(holder, given_dna)

/obj/item/organ/internal/augment/active/item/Initialize()
	. = ..()
	if (ispath(item))
		if(spawn_empty && ispath(item, /obj/item/gun/projectile))
			item = new item(src, TRUE)
		else
			item = new item(src)
		if(spawn_empty && istype(item, /obj/item/gun/flamer))
			var/obj/item/gun/flamer/burner = item
			burner.fuel = 0
		item.canremove = FALSE


/obj/item/organ/internal/augment/active/item/onInstall()
	. = ..()
	if (!slot)
		switch (parent_organ)
			if (BP_L_ARM, BP_L_HAND)
				slot = slot_l_hand
			if (BP_R_ARM, BP_R_HAND)
				slot = slot_r_hand
			if (BP_HEAD)
				slot = slot_glasses
			if (BP_CHEST)
				slot = slot_wear_suit
			if (BP_GROIN)
				slot = slot_belt


/obj/item/organ/internal/augment/active/item/onRemove()
	slot = initial(slot)
	..()


/obj/item/organ/internal/augment/active/item/disengage()
	if(item && item.loc == owner)
		retract(FALSE)

/obj/item/organ/internal/augment/active/item/Destroy()
	if(owner && !QDELETED(owner))
		disengage()
	if (item)
		GLOB.item_unequipped_event.unregister(item, src)
		if (item.loc == src)
			qdel(item)
		else
			item.canremove = TRUE
		item = null
	return ..()


/obj/item/organ/internal/augment/active/item/proc/item_dropped()
	GLOB.item_unequipped_event.unregister(item, src)
	if (item.loc != src) // It fell off!
		item.canremove = TRUE
		item = null


/obj/item/organ/internal/augment/active/item/proc/deploy(as_owner = TRUE)
	if (!slot)
		return
	if (!item)
		return
	if (!owner.equip_to_slot_if_possible(item, slot))
		return
	GLOB.item_unequipped_event.register(item, src, TYPE_PROC_REF(/obj/item/organ/internal/augment/active/item, item_dropped))
	if (deploy_sound)
		playsound(owner, deploy_sound, 30)
	if (as_owner)
		var/datum/pronouns/pronouns = owner.choose_from_pronouns()
		owner.visible_message(
			SPAN_WARNING("\The [owner] extends [pronouns.his] [item.name] from [pronouns.his] [limb.name]."),
			SPAN_NOTICE("You extend your [item.name] from your [limb.name].")
		)
	else
		visible_message(SPAN_WARNING("\The [item.name] extend\s."))
	return TRUE


/obj/item/organ/internal/augment/active/item/proc/retract(as_owner = TRUE)
	if (!item)
		return
	if (item.loc == src)
		return
	if (item.loc != owner)
		return
	var/mob/M = item.loc
	if (!M.drop_from_inventory(item, src))
		to_chat(owner, "\The [item.name] fails to retract.")
		return
	if (retract_sound)
		playsound(owner, retract_sound, 30)
	if (as_owner)
		var/datum/pronouns/pronouns = M.choose_from_pronouns()
		M.visible_message(
			SPAN_WARNING("\The [M] retracts [pronouns.his] [item.name] into [pronouns.his] [limb.name]."),
			SPAN_NOTICE("You retract your [item.name] into your [limb.name].")
		)
	else
		visible_message(SPAN_WARNING("\The [item.name] retract\s."))
	return TRUE


/obj/item/organ/internal/augment/active/item/activate()
	if (!can_activate())
		return
	if (item.loc == src)
		deploy()
	else
		retract()
	owner.update_action_buttons()


/obj/item/organ/internal/augment/active/item/can_activate()
	if (!..())
		return FALSE
	if (!item)
		to_chat(owner, SPAN_WARNING("The device is damaged and fails to deploy."))
		return FALSE
	return TRUE
