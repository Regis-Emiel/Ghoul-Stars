/obj/item/organ/internal/augment/active/dice
	name = "Central Interfacing Dice"
	desc = "A cortical implant linking the wearer's augmetics to a single Mechanicus Interface."
	icon_state = "cranial_aug"
	parent_organ = BP_HEAD
	organ_tag = BP_HEAD + "_aug_dice"
	augment_slots = AUGMENT_DICE
	action_button_name = null
	var/list/buttons
	var/disabled_until = 0
	var/modules_offline = FALSE

/mob/living/carbon/human/proc/get_dice()
	RETURN_TYPE(/obj/item/organ/internal/augment/active/dice)
	var/obj/item/organ/internal/augment/active/dice/D = internal_organs_by_name?[BP_HEAD + "_aug_dice"]
	if(istype(D) && D.owner == src && !QDELETED(D))
		return D

/mob/living/carbon/human/proc/install_dice()
	var/obj/item/organ/external/head = get_organ(BP_HEAD)
	if(!head || get_dice())
		return
	var/obj/item/organ/internal/augment/active/dice/D = new(src)
	if(!D.replaced(src, head, TRUE))
		qdel(D)

/obj/item/organ/internal/augment/active/dice/proc/offline()
	return !owner || !is_usable() || !owner.internal_organs_by_name[BP_BRAIN] || world.time < disabled_until

/obj/item/organ/internal/augment/active/dice/onInstall()
	..()
	action_button_name = "Mechanicus Interface"
	GLOB.logged_out_event.register(owner, src, TYPE_PROC_REF(/obj/item/organ/internal/augment/active/dice, close_panel))
	sync_modules()
	owner.handle_actions()

/obj/item/organ/internal/augment/active/dice/onRemove()
	if(owner)
		GLOB.logged_out_event.unregister(owner, src)
		sync_modules(TRUE)
	close_panel()
	action_button_name = null
	QDEL_NULL(action)
	..()

/obj/item/organ/internal/augment/active/dice/removed(mob/living/user, drop_organ = TRUE)
	var/mob/living/carbon/human/previous = owner
	. = ..()
	if(!QDELETED(previous))
		for(var/obj/item/organ/internal/augment/mechadendrites/M in previous.internal_organs)
			M.update_assistance()
		previous.handle_actions()

/obj/item/organ/internal/augment/active/dice/Destroy()
	if(owner)
		onRemove()
	return ..()

/obj/item/organ/internal/augment/active/dice/activate()
	if(!owner || owner.get_dice() != src)
		return
	if(buttons)
		close_panel()
		return
	if(offline() || !can_activate())
		to_chat(owner, SPAN_WARNING("The Mechanicus Interface is offline."))
		return
	buttons = list()
	refresh_panel()

/obj/item/organ/internal/augment/active/dice/proc/close_panel()
	if(owner && buttons)
		owner.RemoveClickHandler(/datum/click_handler/dice)
		owner.RemoveClickHandler(/datum/click_handler/las_emitter)
		disconnect()
		if(owner.client)
			owner.client.screen -= buttons
	QDEL_NULL_LIST(buttons)

/obj/item/organ/internal/augment/active/dice/Process()
	..()
	if(!owner)
		return
	sync_modules()
	if(!buttons)
		return
	if(!owner.client || owner.incapacitated() || owner.get_dice() != src || owner.hud_used?.hud_shown != 1)
		close_panel()
		return
	refresh_panel()

/obj/item/organ/internal/augment/active/dice/proc/disconnect()
	if(owner?.dice_link?.implant == src)
		qdel(owner.dice_link)

/obj/item/organ/internal/augment/active/dice/proc/sync_modules(removing = FALSE)
	var/unavailable = removing || offline()
	if(!owner || (!removing && modules_offline == unavailable))
		return
	modules_offline = unavailable
	if(unavailable)
		if(owner.dice_link?.implant == src)
			owner.dice_link.invalidate("Your Mechanicus Interface went offline.")
		close_panel()
		disconnect()
		for(var/obj/item/organ/internal/augment/active/A in owner.internal_organs)
			if(A.dice_controlled && A.owner == owner)
				A.disengage()
	if(!removing)
		for(var/obj/item/organ/internal/augment/mechadendrites/M in owner.internal_organs)
			M.update_assistance()

/obj/item/organ/internal/augment/active/dice/proc/disrupt()
	disabled_until = world.time + 20 SECONDS
	sync_modules()
	to_chat(owner, SPAN_DANGER("Foreign instructions flood your Central Interfacing Dice! Your interface goes offline for 20 seconds."))

/obj/item/organ/internal/augment/active/dice/proc/panel_items()
	. = list(src)
	for(var/obj/item/organ/internal/augment/A in owner.internal_organs)
		if(A.dice_controlled && A.owner == owner)
			. += A
	if(istype(owner.back, /obj/item/storage/backpack/satchel/warfare/techpriest))
		for(var/path in list(/obj/item/device/autochisel, /obj/item/device/holyoils))
			var/obj/item/tool = locate(path) in list(owner.l_hand, owner.r_hand)
			if(!tool)
				tool = locate(path) in owner.back
			if(tool)
				. += tool

/obj/item/organ/internal/augment/active/dice/proc/refresh_panel()
	if(!buttons || !owner?.client)
		return
	var/list/modules = panel_items()
	while(length(buttons) > length(modules))
		var/obj/screen/dice/old = buttons[length(buttons)]
		owner.client.screen -= old
		buttons -= old
		qdel(old)
	for(var/i = 1 to length(modules))
		var/obj/screen/dice/B
		if(i > length(buttons))
			B = new
			B.master = src
			B.screen_loc = "WEST:6,NORTH-[i+1]"
			buttons += B
		else
			B = buttons[i]
		B.display(modules[i], owner)
	owner.client.screen |= buttons

/obj/item/organ/internal/augment/active/dice/proc/toggle(obj/item/module)
	if(!buttons || offline() || owner != usr || owner.get_dice() != src || !owner.canClick() || owner.incapacitated() || owner.restrained() || owner.lying)
		return
	if(!(module in panel_items()))
		return
	if(module == src)
		if(owner.dice_link?.implant == src)
			owner.RemoveClickHandler(/datum/click_handler/dice)
			disconnect()
		else if(!owner.RemoveClickHandler(/datum/click_handler/dice))
			owner.PushClickHandler(/datum/click_handler/dice)
			to_chat(owner, SPAN_NOTICE("Select a visible console, airlock, secure locker or another bearer of the Dice. Select Hack Tool again to cancel."))
	else if(istype(module, /obj/item/organ/internal/augment/mechadendrites))
		var/obj/item/organ/internal/augment/mechadendrites/M = module
		M.standby = !M.standby
		M.update_assistance()
	else if(istype(module, /obj/item/organ/internal/augment/active))
		var/obj/item/organ/internal/augment/active/A = module
		if(istype(A, /obj/item/organ/internal/augment/active/las_emitter))
			disconnect()
		A.activate()
	else
		var/obj/item/storage/pack = owner.back
		if(module.loc == owner)
			if(pack.can_be_inserted(module, owner))
				pack.handle_item_insertion(module)
		else if(owner.get_active_hand())
			to_chat(owner, SPAN_WARNING("Free your active hand first."))
		else
			module.attack_hand(owner)
	refresh_panel()

/obj/screen/dice
	icon = 'icons/mecha/mech_hud.dmi'
	icon_state = "hardpoint"
	maptext_x = 34
	maptext_y = 3
	maptext_width = 132
	var/obj/item/module

/obj/screen/dice/Destroy()
	module = null
	return ..()

/obj/screen/dice/Click()
	var/obj/item/organ/internal/augment/active/dice/D = master
	if(D && D.buttons && (src in D.buttons))
		D.toggle(module)

/obj/screen/dice/proc/display(obj/item/I, mob/living/carbon/human/H)
	if(module != I)
		module = I
		SetOverlays(image(icon = I.icon, icon_state = I == master ? "multitool" : I.icon_state))
		SetName(I == master ? "Hack Tool" : I.name)
	var/selected = FALSE
	var/info
	if(I == master)
		var/obj/item/organ/internal/augment/active/dice/D = I
		var/datum/dice_link/link = H.dice_link
		selected = link?.implant == D || istype(H.GetClickHandler(), /datum/click_handler/dice)
		if(H.next_dice_hack > world.time)
			info = "Recovery [ceil((H.next_dice_hack - world.time) / 10)]s"
		else if(link?.implant == D && link.linked_machine)
			info = "Disconnect [max(0, ceil((link.link_expires - world.time) / 10))]s"
		else if(selected)
			info = link ? "Interfacing..." : "Select target"
	else if(istype(I, /obj/item/organ/internal/augment/active/las_emitter))
		var/obj/item/organ/internal/augment/active/las_emitter/E = I
		var/obj/aura/techpriest/A = locate() in H.auras
		selected = istype(H.GetClickHandler(), /datum/click_handler/las_emitter)
		info = "[selected ? "Armed" : "Off"]  [round(A?.techpriest_energy)]/100"
		if(E.next_shot > world.time)
			info += "  [ceil((E.next_shot - world.time) / 10)]s"
	else if(istype(I, /obj/item/organ/internal/augment/mechadendrites))
		var/obj/item/organ/internal/augment/mechadendrites/M = I
		selected = M.assisting
	else if(istype(I, /obj/item/organ/internal/augment/active/item))
		var/obj/item/organ/internal/augment/active/item/weapon = I
		selected = weapon.item?.loc == H
	else if(istype(I, /obj/item/organ/internal/augment/active/polytool))
		var/obj/item/organ/internal/augment/active/polytool/P = I
		selected = !!P.deployed_tool
	else
		selected = I.loc == H
		info = selected ? "Stow" : "Draw"
	var/obj/item/organ/internal/augment/A = I
	if(istype(A) && !A.is_usable())
		info = "Damaged"
	icon_state = selected ? "hardpoint_selected" : "hardpoint"
	maptext = SPAN_STYLE("font-family: 'Small Fonts'; -dm-text-outline: 1 black; font-size: 8px; color: [selected ? "#7effae" : "#eeeeee"];", "[html_encode(name)]<br>[info || (selected ? "On" : "Off")]")
