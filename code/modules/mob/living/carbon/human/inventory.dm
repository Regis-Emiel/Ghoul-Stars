/*
Add fingerprints to items when we put them in our hands.
This saves us from having to call add_fingerprint() any time something is put in a human's hands programmatically.
*/

/mob/living/carbon/human/verb/quick_equip()
	set name = "quick-equip"
	set hidden = 1

	if(ishuman(src))
		var/mob/living/carbon/human/H = src
		var/obj/item/I = H.get_active_hand()
		if(!I)
			to_chat(H, SPAN_NOTICE("You are not holding anything to equip."))
			return
		if(istype (I, /obj/item/underwear))
			var/obj/item/underwear/U = I
			U.EquipUnderwear(H, H)
		else if(H.equip_to_appropriate_slot(I))
			if(hand)
				update_inv_l_hand(0)
			else
				update_inv_r_hand(0)
		else
			to_chat(H, SPAN_WARNING("You are unable to equip that."))

/mob/living/carbon/human/proc/equip_in_one_of_slots(obj/item/W, list/slots, del_on_fail = 1)
	for (var/slot in slots)
		if (equip_to_slot_if_possible(W, slots[slot]))
			return slot
	if (del_on_fail)
		qdel(W)
	return null

//Puts the item into our active hand if possible. returns 1 on success.
/mob/living/carbon/human/put_in_active_hand(obj/item/W)
	if(mech_selected)
		return grip_with_mech_hand(W)
	return (hand ? put_in_l_hand(W) : put_in_r_hand(W))

//Puts the item into our inactive hand if possible. returns 1 on success.
/mob/living/carbon/human/put_in_inactive_hand(obj/item/W)
	if(mech_selected)
		return hand ? put_in_l_hand(W) : put_in_r_hand(W)
	return (hand ? put_in_r_hand(W) : put_in_l_hand(W))

/mob/living/carbon/human/put_in_hands(obj/item/W)
	if(!W)
		return 0
	if(put_in_active_hand(W) || put_in_inactive_hand(W) || (mech_selected && (hand ? put_in_r_hand(W) : put_in_l_hand(W))))
		W.update_held_icon()
		return 1
	return ..()

/mob/living/carbon/human/proc/can_grip_item(obj/item/I)
	if(istype(I, /obj/item/melee/tyranid) || istype(I, /obj/item/gun/energy/fleshborer))
		return is_purestrain()
	return !is_purestrain() || istype(I, /obj/item/grab)

/mob/living/carbon/human/proc/can_handle_equipment(obj/item/I, silent = FALSE)
	if(!can_grip_item(I))
		return FALSE
	if(chimera && !chimera.can_equip(I, slot_l_hand))
		return FALSE
	// Size and equipment fit govern use. Strength only changes handling and load.
	return TRUE

/mob/living/carbon/human/put_in_l_hand(obj/item/W)
	if(!..() || W == mech_hand || l_hand || !can_handle_equipment(W))
		return 0
	var/obj/item/organ/external/hand = organs_by_name["l_hand"]
	if(!hand || !hand.is_usable())
		return 0
	equip_to_slot(W,slot_l_hand)
	W.add_fingerprint(src)
	return 1

/mob/living/carbon/human/put_in_r_hand(obj/item/W)
	if(!..() || W == mech_hand || r_hand || !can_handle_equipment(W))
		return 0
	var/obj/item/organ/external/hand = organs_by_name["r_hand"]
	if(!hand || !hand.is_usable())
		return 0

	equip_to_slot(W,slot_r_hand)
	W.add_fingerprint(src)
	return 1

/mob/living/carbon/human/has_free_hand()
	if(mech_selected && !mech_hand)
		return TRUE
	if (!l_hand)
		var/obj/item/organ/external/hand = organs_by_name["l_hand"]
		if (!hand || !hand.is_usable())
			return FALSE
		return TRUE
	if (!r_hand)
		var/obj/item/organ/external/hand = organs_by_name["r_hand"]
		if (!hand || !hand.is_usable())
			return FALSE
		return TRUE
	return FALSE

/mob/living/carbon/human/proc/has_organ(name)
	var/obj/item/organ/external/O = organs_by_name[name]
	return (O && !O.is_stump())

/mob/living/carbon/human/proc/has_organ_for_slot(slot)
	switch(slot)
		if(slot_back)
			return has_organ(BP_CHEST)
		if(slot_wear_mask)
			return has_organ(BP_HEAD)
		if(slot_handcuffed)
			return has_organ(BP_L_HAND) && has_organ(BP_R_HAND)
		if(slot_legcuffed)
			return has_organ(BP_L_FOOT) && has_organ(BP_R_FOOT)
		if(slot_l_hand)
			return has_organ(BP_L_HAND)
		if(slot_r_hand)
			return has_organ(BP_R_HAND)
		if(slot_belt)
			return has_organ(BP_CHEST)
		if(slot_wear_id)
			// the only relevant check for this is the uniform check
			return 1
		if(slot_l_ear)
			return has_organ(BP_HEAD)
		if(slot_r_ear)
			return has_organ(BP_HEAD)
		if(slot_glasses)
			return has_organ(BP_HEAD)
		if(slot_gloves)
			return has_organ(BP_L_HAND) || has_organ(BP_R_HAND)
		if(slot_head)
			return has_organ(BP_HEAD)
		if(slot_shoes)
			return has_organ(BP_L_FOOT) || has_organ(BP_R_FOOT)
		if(slot_wear_suit)
			return has_organ(BP_CHEST)
		if(slot_w_uniform)
			return has_organ(BP_CHEST)
		if(slot_l_store)
			return has_organ(BP_CHEST)
		if(slot_r_store)
			return has_organ(BP_CHEST)
		if(slot_s_store)
			return has_organ(BP_CHEST)
		if(slot_in_backpack)
			return 1
		if(slot_tie)
			return 1

/mob/living/carbon/human/proc/update_armour_dexterity()
	var/penalty = 0
	// Some heavy helmets inherit directly from head and use cloth repairs.
	if(head && (head.body_parts_covered & HEAD))
		var/maximum = head.armor_durability()
		if(maximum >= 350)
			penalty += 2
		else if(maximum >= 230 && head.armor_repair_type != /singleton/armor_repair/cloth && head.armor_repair_type != /singleton/armor_repair/leather)
			penalty++
	if(wear_suit && (wear_suit.body_parts_covered & UPPER_TORSO) && wear_suit.armor_durability() >= 350)
		penalty++
	set_attribute_modifier("worn_armour", penalty ? list(SKILL_DEXTERITY = -penalty) : null)

/mob/living/carbon/human/u_equip(obj/W as obj)
	if(W && W == mech_hand)
		return FALSE
	if(!W)	return 0

	if (W == wear_suit)
		var/obj/item/clothing/suit/armor/plate = W
		if(istype(plate) && plate.power_armour_grade)
			plate.play_plate_sound(src, 'sound/warhammer/pa/release.ogg', 'sound/warhammer/pa/click.ogg', 39)
		if(s_store)
			drop_from_inventory(s_store)
		wear_suit = null
		update_armour_dexterity()
		update_power_armour()
		update_inv_wear_suit()
	else if (W == w_uniform)
		if (r_store)
			drop_from_inventory(r_store)
		if (l_store)
			drop_from_inventory(l_store)
		if (wear_id)
			drop_from_inventory(wear_id)
		if (belt)
			drop_from_inventory(belt)
		w_uniform = null
		update_inv_w_uniform()
	else if (W == gloves)
		gloves = null
		update_inv_gloves()
	else if (W == glasses)
		glasses = null
		update_inv_glasses()
	else if (W == head)
		if(armour_panel)
			play_helmet_latch(FALSE)
		head = null
		update_armour_dexterity()
		if(istype(W, /obj/item/clothing/head/helmet/space/psi_amp))
			set_physiology_modifiers("psy_helm", null)
			update_power_capacity(psi?.rating)
		if(istype(W, /obj/item))
			var/obj/item/I = W
			if(I.flags_inv & (HIDEMASK|BLOCKHAIR|BLOCKHEADHAIR))
				update_hair(0)	//rebuild hair
				update_inv_ears(0)
				update_inv_wear_mask(0)
		if(src)
			var/obj/item/clothing/mask/wear_mask = src.get_equipped_item(slot_wear_mask)
			if(!(wear_mask && (wear_mask.item_flags & ITEM_FLAG_AIRTIGHT)))
				set_internals(null)
		update_inv_head()
	else if (W == l_ear)
		l_ear = null
		if(r_ear == W) //check for items that get equipped to both ear slots
			r_ear = null
		update_inv_ears()
	else if (W == r_ear)
		r_ear = null
		if(l_ear == W)
			l_ear = null
		update_inv_ears()
	else if (W == shoes)
		shoes = null
		update_inv_shoes()
	else if (W == belt)
		belt = null
		update_inv_belt()
	else if (W == wear_mask)
		wear_mask = null
		if(istype(W, /obj/item))
			var/obj/item/I = W
			if(I.flags_inv & (BLOCKHAIR|BLOCKHEADHAIR))
				update_hair(0)	//rebuild hair
				update_inv_ears(0)
		var/obj/item/clothing/mask/head = src.get_equipped_item(slot_head)
		if(!(head && (head.item_flags & ITEM_FLAG_AIRTIGHT)))
			set_internals(null)
		update_inv_wear_mask()
	else if (W == wear_id)
		wear_id = null
		update_inv_wear_id()
	else if (W == r_store)
		r_store = null
		update_inv_pockets()
	else if (W == l_store)
		l_store = null
		update_inv_pockets()
	else if (W == s_store)
		s_store = null
		update_inv_s_store()
	else if (W == back)
		back = null
		if(armour_panel)
			update_power_armour()
		update_inv_back()
	else if (W == handcuffed)
		handcuffed = null
		if(buckled && buckled.buckle_require_restraints)
			buckled.unbuckle_mob()
		update_inv_handcuffed()
	else if (W == r_hand)
		r_hand = null
		if(l_hand)
			l_hand.update_twohanding()
			update_inv_l_hand()
		update_inv_r_hand()
	else if (W == l_hand)
		l_hand = null
		if(r_hand)
			r_hand.update_twohanding()
			update_inv_l_hand()
		update_inv_l_hand()
	else
		return 0

	if(istype(W, /obj/item/material/twohanded/ritual_staff))
		refresh_ritual_staff()
	var/obj/item/removed = W
	if(istype(removed) && (removed.weapon_inlay == MATERIAL_BLACKSTONE || istype(removed, /obj/item/imperial_relic)))
		refresh_warp_interference()
	update_action_buttons()
	return 1



//This is an UNSAFE proc. Use mob_can_equip() before calling this one! Or rather use equip_to_slot_if_possible() or advanced_equip_to_slot_if_possible()
//set redraw_mob to 0 if you don't wish the hud to be updated - if you're doing it manually in your own proc.
/mob/living/carbon/human/equip_to_slot(obj/item/W as obj, slot, redraw_mob = 1)

	if(!slot) return
	if(!istype(W) || W == mech_hand) return
	if(xv25_blocks_equip(W, slot) || !daemon_can_equip(W, slot) || (chimera && !chimera.can_equip(W, slot))) return
	if(!has_organ_for_slot(slot)) return
	if(!species || !species.hud || !(slot in species.hud.equip_slots)) return
	W.forceMove(src)

	var/obj/item/old_item = get_equipped_item(slot)

	switch(slot)
		if(slot_back)
			src.back = W
			W.equipped(src, slot)
			if(armour_panel)
				update_power_armour()
			update_inv_back(redraw_mob)
		if(slot_wear_mask)
			src.wear_mask = W
			if((W == l_hand || W == r_hand) && istype(W, /obj/item/clothing/mask/gas))
				playsound(src, 'sound/items/equip/mask_equip.ogg', 25, TRUE, -4)
			if(wear_mask.flags_inv & (BLOCKHAIR|BLOCKHEADHAIR))
				update_hair(redraw_mob)	//rebuild hair
				update_inv_ears(0)
			W.equipped(src, slot)
			update_inv_wear_mask(redraw_mob)
		if(slot_handcuffed)
			src.handcuffed = W
			drop_r_hand()
			drop_l_hand()
			stop_pulling()
			update_inv_handcuffed(redraw_mob)
		if(slot_l_hand)
			src.l_hand = W
			W.equipped(src, slot)
			W.screen_loc = species.hud.left_hand_loc
			update_inv_l_hand(redraw_mob)
			if(hand)
				W.on_active_hand(src)
		if(slot_r_hand)
			src.r_hand = W
			W.equipped(src, slot)
			W.screen_loc = species.hud.right_hand_loc
			update_inv_r_hand(redraw_mob)
			if(!hand)
				W.on_active_hand(src)
		if(slot_belt)
			src.belt = W
			if((W == l_hand || W == r_hand) && istype(W, /obj/item/storage/belt/utility))
				playsound(src, 'sound/items/equip/toolbelt_equip.ogg', 25, TRUE, -4)
			W.equipped(src, slot)
			update_inv_belt(redraw_mob)
		if(slot_wear_id)
			src.wear_id = W
			W.equipped(src, slot)
			update_inv_wear_id(redraw_mob)
		if(slot_l_ear)
			src.l_ear = W
			if(l_ear.slot_flags & SLOT_TWOEARS)
				src.r_ear = W
			W.equipped(src, slot)
			update_inv_ears(redraw_mob)
		if(slot_r_ear)
			src.r_ear = W
			if(r_ear.slot_flags & SLOT_TWOEARS)
				src.l_ear = W
			W.equipped(src, slot)
			update_inv_ears(redraw_mob)
		if(slot_glasses)
			src.glasses = W
			W.equipped(src, slot)
			update_inv_glasses(redraw_mob)
		if(slot_gloves)
			src.gloves = W
			W.equipped(src, slot)
			update_inv_gloves(redraw_mob)
		if(slot_head)
			src.head = W
			update_armour_dexterity()
			if(istype(W, /obj/item/clothing/head/helmet/space/psi_amp))
				var/obj/item/clothing/head/helmet/space/psi_amp/helm = W
				set_physiology_modifiers("psy_helm", helm.psy_focus)
				update_power_capacity(psi?.rating)
			if(head.flags_inv & (BLOCKHAIR|BLOCKHEADHAIR|HIDEMASK))
				update_hair(redraw_mob)	//rebuild hair
				update_inv_ears(0)
				update_inv_wear_mask(0)
			if(istype(W,/obj/item/clothing/head/kitty))
				W.update_icon(src)
			W.equipped(src, slot)
			update_inv_head(redraw_mob)
		if(slot_shoes)
			src.shoes = W
			W.equipped(src, slot)
			update_inv_shoes(redraw_mob)
		if(slot_wear_suit)
			src.wear_suit = W
			update_armour_dexterity()
			update_power_armour()
			if(wear_suit.flags_inv & HIDESHOES)
				update_inv_shoes(0)
			if(wear_suit.flags_inv & HIDEGLOVES)
				update_inv_gloves(0)
			if(wear_suit.flags_inv & HIDEJUMPSUIT)
				update_inv_w_uniform(0)
			W.equipped(src, slot)
			update_inv_wear_suit(redraw_mob)
		if(slot_w_uniform)
			src.w_uniform = W
			if((W == l_hand || W == r_hand) && istype(W, /obj/item/clothing/under))
				playsound(src, 'sound/items/equip/jumpsuit_equip.ogg', 25, TRUE, -4)
			if(w_uniform.flags_inv & HIDESHOES)
				update_inv_shoes(0)
			W.equipped(src, slot)
			update_inv_w_uniform(redraw_mob)
		if(slot_l_store)
			src.l_store = W
			W.equipped(src, slot)
			update_inv_pockets(redraw_mob)
		if(slot_r_store)
			src.r_store = W
			W.equipped(src, slot)
			update_inv_pockets(redraw_mob)
		if(slot_s_store)
			src.s_store = W
			W.equipped(src, slot)
			update_inv_s_store(redraw_mob)
		if(slot_in_backpack)
			if(src.get_active_hand() == W)
				src.remove_from_mob(W)
			W.forceMove(src.back)
		if(slot_tie)
			var/obj/item/clothing/under/uniform = w_uniform
			if (uniform)
				uniform.attempt_attach_accessory(W, src)
		else
			to_chat(src, SPAN_DANGER("You are trying to eqip this item to an unsupported inventory slot. If possible, please write a ticket with steps to reproduce. Slot was: [slot]"))
			return

	if((W == src.l_hand) && (slot != slot_l_hand))
		src.l_hand = null
		update_inv_l_hand() //So items actually disappear from hands.
		if(r_hand)
			r_hand.update_twohanding()
	else if((W == src.r_hand) && (slot != slot_r_hand))
		src.r_hand = null
		update_inv_r_hand()
		if(l_hand)
			l_hand.update_twohanding()

	if(istype(W, /obj/item/material/twohanded/ritual_staff))
		refresh_ritual_staff()
	if(W.weapon_inlay == MATERIAL_BLACKSTONE || istype(W, /obj/item/imperial_relic))
		refresh_warp_interference()
	W.hud_layerise()
	for(var/s in species.hud.gear)
		var/list/gear = species.hud.gear[s]
		if(gear["slot"] == slot)
			W.screen_loc = hud_used ? hud_used.gear_screen_loc(gear) : gear["loc"]
	if(W.action_button_name)
		update_action_buttons()

	// if we replaced an item, delete the old item. do this at the end to make the replacement seamless
	if(old_item)
		qdel(old_item)
	if(hud_used)
		hud_used.add_inventory_overlay()
	if((slot == slot_l_hand || slot == slot_r_hand) && HasTrait(/singleton/trait/daemon_host))
		addtimer(new Callback(src, PROC_REF(ignite_daemon_pickup), W), 0)
	return 1

//Checks if a given slot can be accessed at this time, either to equip or unequip I
/mob/living/carbon/human/slot_is_accessible(slot, obj/item/I, mob/user=null)
	var/obj/item/covering = null
	var/check_flags = 0

	switch(slot)
		if(slot_wear_mask)
			covering = src.head
			check_flags = FACE
		if(slot_glasses)
			covering = src.head
			check_flags = EYES
		if(slot_gloves, slot_w_uniform)
			covering = src.wear_suit

	if(covering && (covering.body_parts_covered & (I.body_parts_covered|check_flags)))
		to_chat(user, SPAN_WARNING("\The [covering] is in the way."))
		return 0
	return 1

/mob/living/carbon/human/get_equipped_item(slot)
	switch(slot)
		if(slot_back)       return back
		if(slot_handcuffed) return handcuffed
		if(slot_l_store)    return l_store
		if(slot_r_store)    return r_store
		if(slot_wear_mask)  return wear_mask
		if(slot_mech_hand)  return mech_hand
		if(slot_l_hand)     return l_hand
		if(slot_r_hand)     return r_hand
		if(slot_wear_id)    return wear_id
		if(slot_glasses)    return glasses
		if(slot_gloves)     return gloves
		if(slot_head)       return head
		if(slot_shoes)      return shoes
		if(slot_belt)       return belt
		if(slot_wear_suit)  return wear_suit
		if(slot_w_uniform)  return w_uniform
		if(slot_s_store)    return s_store
		if(slot_l_ear)      return l_ear
		if(slot_r_ear)      return r_ear
	return ..()

/mob/living/carbon/human/get_equipped_items(include_carried = 0)
	. = ..()
	if(belt)      . += belt
	if(l_ear)     . += l_ear
	if(r_ear)     . += r_ear
	if(glasses)   . += glasses
	if(gloves)    . += gloves
	if(head)      . += head
	if(shoes)     . += shoes
	if(wear_id)   . += wear_id
	if(wear_suit) . += wear_suit
	if(w_uniform) . += w_uniform

	if(include_carried)
		if(mech_hand)  . += mech_hand
		if(l_store)    . += l_store
		if(r_store)    . += r_store
		if(handcuffed) . += handcuffed
		if(s_store)    . += s_store

//Same as get_covering_equipped_items, but using target zone instead of bodyparts flags
/mob/living/carbon/human/proc/get_covering_equipped_item_by_zone(zone)
	var/obj/item/organ/external/O = get_organ(zone)
	if(O)
		return get_covering_equipped_item(O.body_part)

/mob/living/carbon/human
	var/obj/item/mech_hand
	var/mech_selected = FALSE

/mob/living/carbon/human/proc/mech_array()
	RETURN_TYPE(/obj/item/organ/internal/augment/mechadendrites)
	return internal_organs_by_name["[BP_CHEST]_aug_mechadendrites"]

/mob/living/carbon/human/proc/can_use_mech_hand()
	var/obj/item/organ/internal/augment/mechadendrites/M = mech_array()
	if(incapacitated() || restrained() || lying || !M?.servos_online())
		return FALSE
	for(var/tag in list(BP_L_ARM, BP_R_ARM))
		var/obj/item/organ/external/arm = get_organ(tag)
		if((arm?.status & ORGAN_ROBOTIC) && !arm.is_stump())
			return TRUE
	return FALSE

/mob/living/carbon/human/proc/toggle_mech_hand()
	if(mech_selected)
		swap_hand()
		return
	if(!can_use_mech_hand())
		to_chat(src, SPAN_WARNING("You need a mechanical arm and working mechadendrites."))
		return
	mech_selected = TRUE
	hud_used?.show_mech_hand(TRUE)
	if(hud_used?.l_hand_hud_object && hud_used.r_hand_hud_object)
		hud_used.l_hand_hud_object.icon_state = "l_hand_inactive"
		hud_used.r_hand_hud_object.icon_state = "r_hand_inactive"
	var/obj/item/organ/internal/augment/mechadendrites/M = mech_array()
	M.refresh_action_button()
	if(mech_hand)
		mech_hand.on_active_hand(src)
	else
		to_chat(src, SPAN_NOTICE("The mechadendrite will lock around the next item you pick up until you lose consciousness."))

/mob/living/carbon/human/swap_hand()
	if(mech_selected)
		mech_selected = FALSE
		hand = !hand
		var/obj/item/organ/internal/augment/mechadendrites/M = mech_array()
		M?.refresh_action_button()
	. = ..()
	if(hud_used?.mech_hand_hud_object)
		hud_used.show_mech_hand(FALSE)

/mob/living/carbon/human/activate_hand(selhand)
	if(mech_selected)
		swap_hand()
	return ..()

/mob/living/carbon/human/get_active_hand()
	if(mech_selected)
		return mech_hand
	return ..()

/mob/living/carbon/human/get_inactive_hand()
	if(mech_selected)
		return hand ? l_hand : r_hand
	return ..()

/mob/living/carbon/human/proc/grip_with_mech_hand(obj/item/I)
	if(!mech_selected || mech_hand || !can_use_mech_hand() || !istype(I) || I.anchored || !I.canremove || istype(I, /obj/item/grab))
		return FALSE
	if(I.w_class >= ITEM_SIZE_HUGE)
		to_chat(src, SPAN_WARNING("\The [I] is too large for the mechadendrite."))
		return FALSE
	if(!can_handle_equipment(I) || !daemon_can_equip(I, slot_l_hand) || xv25_blocks_equip(I, slot_l_hand) || isEquipped(I))
		return FALSE
	I.forceMove(src)
	if(I.loc != src)
		return FALSE
	mech_hand = I
	I.canremove = FALSE
	I.equipped(src, slot_mech_hand)
	I.screen_loc = ui_mech_hand
	I.add_fingerprint(src)
	I.on_active_hand(src)
	var/obj/item/organ/internal/augment/mechadendrites/M = mech_array()
	M?.refresh_action_button()
	return TRUE

/mob/living/carbon/human/proc/release_mech_hand()
	if(mech_selected)
		swap_hand()
	var/obj/item/I = mech_hand
	mech_hand = null
	if(I)
		I.canremove = TRUE
		if(I.loc == src && !QDELING(I))
			drop_from_inventory(I)
	var/obj/item/organ/internal/augment/mechadendrites/M = mech_array()
	M?.refresh_action_button()

/mob/living/carbon/human/drop_item(atom/Target)
	if(mech_selected)
		return FALSE
	return ..()

/mob/living/carbon/human/drop_from_inventory(obj/item/W, atom/target)
	if(W && W == mech_hand)
		if(!QDELING(W))
			return FALSE
		release_mech_hand()
	return ..()

/mob/living/carbon/human/remove_from_mob(obj/O, atom/target)
	if(O && O == mech_hand)
		return FALSE
	return ..()

/mob/living/carbon/human/get_inventory_slot(obj/item/I)
	if(I && I == mech_hand)
		return slot_mech_hand
	return ..()

/mob/living/carbon/human/IsHolding(obj/item/item)
	if(mech_hand && (item == mech_hand || (ispath(item, /obj/item) && istype(mech_hand, item))))
		return mech_hand
	return ..()

/mob/living/carbon/human/GetAllHeld(item_path)
	. = ..()
	if(mech_hand && (!item_path || istype(mech_hand, item_path)))
		. += mech_hand

/mob/living/carbon/human/HandsEmpty()
	return !mech_hand && ..()

/mob/living/carbon/human/HasFreeHand()
	return (mech_selected && !mech_hand) || ..()
