/obj/item/card/id
	// Issued at muster. Copying door permissions does not enrol another card.
	var/ship_credential = FALSE

/obj/item/card/id/visitor
	name = "civilian identity card"
	desc = "An identity card bearing a personal cogitator address and banking details."

/datum/job/submap/var/imperial_issue = FALSE

/datum/job/submap/proc/issue_field_slate(mob/living/carbon/human/H)
	if(!H.mind || !field_id_type)
		return
	if(!H.mind.initial_account)
		var/datum/money_account/account = create_account("[H.real_name]'s account", H.real_name, starting_money)
		if(account)
			account.owner_only = TRUE
			H.mind.initial_account = account
			H.StoreMemory("Account #[account.account_number] | PIN [account.remote_access_pin]", /singleton/memory_options/system)
	ntnet_global.create_email(H, H.real_name, "voidmail.net", title)
	equip_field_slate(H, H.mind.role_alt_title || title)

/datum/job/submap/proc/equip_field_slate(mob/living/carbon/human/H, assignment)
	var/obj/item/card/id/badge = new field_id_type(H)
	badge.assignment = assignment
	badge.rank = title
	if(H.mind?.initial_account)
		badge.associated_account_number = H.mind.initial_account.account_number
	if(H.mind?.initial_email_login)
		badge.associated_email_login = H.mind.initial_email_login.Copy()
	H.set_id_info(badge)
	H.equip_to_slot_or_store_or_drop(badge, slot_wear_id)
	var/obj/item/modular_computer/pda/slate = new(H)
	if(imperial_issue)
		slate.mark_imperial_issue()
	if(intercepts_ship_data)
		slate.hard_drive.create_file(new /datum/computer_file/program/power_monitor())
	var/slot = !H.l_store ? slot_l_store : (!H.r_store ? slot_r_store : slot_in_backpack)
	H.equip_to_slot_or_store_or_drop(slate, slot)

/datum/computer_file/program
	var/ship_service = FALSE
	var/interceptable = FALSE

/datum/extension/interactive/ntos/proc/ship_signal(specific_action = 0)
	if(!on)
		return 0
	if(!GLOB.using_map.vox_group)
		return get_ntnet_status(specific_action)
	var/obj/item/stock_parts/computer/network_card/card = get_component(PART_NETWORK)
	return card?.get_signal(specific_action, TRUE) || 0

/datum/extension/interactive/ntos/proc/ship_link_error(feature)
	var/obj/item/stock_parts/computer/network_card/card = get_component(PART_NETWORK)
	if(!card || !card.check_functionality(FALSE))
		return "Network card missing, disabled or damaged."
	if(feature && ship_signal())
		return "The requested network service is unavailable."
	return "No ship link. Check vox range and network availability."

/datum/extension/interactive/ntos/proc/check_slate_action(mob/user)
	var/obj/item/modular_computer/pda/slate = holder
	if(!istype(slate))
		return TRUE
	var/obj/item/stock_parts/computer/network_card/card = get_component(PART_NETWORK)
	if(!card?.check_functionality())
		to_chat(user, SPAN_WARNING("The network card failed to respond."))
		return FALSE
	if(slate.card_slot?.stored_card && slate.card_slot.can_broadcast && !slate.card_slot.check_functionality())
		to_chat(user, SPAN_WARNING("The ID reader failed to respond."))
		return FALSE
	return TRUE

// Card readers used for programming contain the target, not the operator's ID.
/proc/slate_identity(mob/user, atom/movable/device)
	var/obj/item/modular_computer/pda/slate = device
	if(istype(slate))
		if(slate.card_slot?.stored_card && slate.card_slot.can_broadcast)
			return slate.GetIdCard()
	var/mob/living/carbon/human/H = user
	if(istype(H) && H.wear_id)
		var/obj/item/card/id/worn = H.wear_id.GetIdCard()
		if(worn)
			return worn
	return user?.GetIdCard()

/proc/can_intercept_ship(mob/user)
	return user?.mind?.assigned_job?.intercepts_ship_data

/datum/computer_file/program/proc/uses_ship_link(datum/extension/interactive/ntos/os)
	return ship_service || (GLOB.using_map.vox_group && requires_ntnet && !available_on_syndinet && istype(os?.holder, /obj/item/modular_computer/pda))

/datum/computer_file/program/proc/ship_access(mob/user, datum/extension/interactive/ntos/os, loud = FALSE)
	if(!GLOB.using_map.vox_group || (isghost(user) && check_rights(R_ADMIN, 0, user)))
		return TRUE
	if(!uses_ship_link(os))
		return TRUE
	if(!os?.ship_signal(requires_ntnet_feature))
		if(loud)
			to_chat(user, SPAN_WARNING(os?.ship_link_error(requires_ntnet_feature)))
		return FALSE
	if(issilicon(user))
		return TRUE
	var/obj/item/card/id/badge = slate_identity(user, os.get_physical_host())
	if(!badge && loud)
		to_chat(user, SPAN_WARNING("No readable ID. Check your badge and card reader."))
		return FALSE
	if(badge)
		if(istype(src, /datum/computer_file/program/email_client))
			if(badge.associated_email_login?["login"])
				return TRUE
		else if(interceptable && can_intercept_ship(user))
			return TRUE
		else if(badge.ship_credential && (!requires_access_to_run || !required_access || (required_access in badge.access)))
			return TRUE
	if(loud)
		to_chat(user, SPAN_WARNING("The ship's cogitator does not recognise your credentials."))
	return FALSE

// Selection and draft state belongs to one open window.
/datum/nanoui/slate
	var/datum/mind/operator_mind
	var/weakref/operator_badge

/datum/nanoui/slate/New()
	..()
	operator_mind = user.mind
	var/obj/item/card/id/badge = slate_identity(user, src_object.nano_host())
	if(badge)
		operator_badge = weakref(badge)

/datum/nanoui/slate/proc/same_operator(mob/operator)
	if(!operator || operator != user || operator.mind != operator_mind)
		return FALSE
	var/obj/item/card/id/badge = slate_identity(operator, src_object.nano_host())
	return operator_badge ? (badge && operator_badge.resolve() == badge) : !badge

/datum/nano_module/proc/ship_session(mob/user, datum/nanoui/ui)
	var/datum/topic_manager/program/manager = topic_manager
	if(!istype(manager))
		return TRUE
	var/datum/computer_file/program/P = manager.program
	if(P && P.computer?.active_program == P && P.ship_access(user, P.computer))
		return TRUE
	if(ui)
		ui.close()
	return FALSE
