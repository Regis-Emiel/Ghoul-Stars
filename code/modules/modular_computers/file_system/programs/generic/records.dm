/datum/computer_file/program/records
	ship_service = TRUE
	interceptable = TRUE
	filename = "crewrecords"
	filedesc = "Ship's Register"
	extended_desc = "Consult the ship's crew records."
	program_icon_state = "generic"
	program_key_state = "generic_key"
	size = 14
	requires_ntnet = TRUE
	available_on_ntnet = TRUE
	nanomodule_path = /datum/nano_module/records
	usage_flags = PROGRAM_ALL
	category = PROG_OFFICE

/datum/nano_module/records
	name = "Ship's Register"

/datum/nanoui/slate/records
	var/datum/computer_file/report/crew_record/active_record
	var/message = null

/datum/nano_module/records/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null, force_open = 1, state = GLOB.default_state)
	if(!ship_session(user, ui))
		return
	var/datum/nanoui/slate/records/panel = ui || SSnano.get_open_ui(user, src, ui_key)
	if(!panel)
		panel = new(user, src, ui_key, "crew_records.tmpl", name, 700, 540, state = state)
	else if(!panel.same_operator(user))
		panel.close()
		return
	var/list/data = host.initial_data()
	var/list/user_access = get_record_access(user)

	data["message"] = panel.message
	if(panel.active_record)
		send_rsc(user, panel.active_record.photo_front, "front_[panel.active_record.uid].png")
		send_rsc(user, panel.active_record.photo_side, "side_[panel.active_record.uid].png")
		data["pic_edit"] = (access_bridge in user_access) || (access_restricted in user_access)
		var/list/record_data = panel.active_record.generate_nano_data(user_access)
		for(var/list/field in record_data["fields"])
			if(!field["access"])
				field["value"] = null
		data += record_data
		if(history_access(user, panel.active_record))
			data["service_name"] = html_encode(panel.active_record.service_name)
			data["service_history"] = replacetext(html_encode(panel.active_record.read_history() || "No entries."), "\n", "<br>")
			data["service_edit"] = history_access(user, panel.active_record, TRUE)
	else
		var/list/all_records = list()

		for(var/datum/computer_file/report/crew_record/R in GLOB.all_crew_records)
			all_records.Add(list(list(
				"name" = R.get_name(),
				"rank" = R.get_job(),
				"id" = R.uid
			)))
		data["all_records"] = all_records
		data["creation"] = (access_bridge in user_access)
		data["dnasearch"] = (access_medical in user_access) || (access_forensics_lockers in user_access)
		data["fingersearch"] = (access_restricted in user_access)

	ui = SSnano.try_update_ui(user, src, ui_key, ui, data, force_open)
	if (!ui)
		ui = panel
		ui.auto_update_layout = 1
		ui.set_initial_data(data)
		ui.open()


/datum/nano_module/records/proc/get_record_access(mob/user)
	// A slate may have changed hands since the program started.
	if(can_intercept_ship(user))
		return list()
	var/obj/PC = nano_host()
	var/list/user_access
	if(GLOB.using_map.vox_group && !issilicon(user))
		var/obj/item/card/id/badge = slate_identity(user, PC)
		user_access = badge?.ship_credential ? badge.access : list()
	else
		user_access = user.GetAccess()
	var/datum/extension/interactive/ntos/os = get_extension(PC, /datum/extension/interactive/ntos)
	if(os && os.emagged())
		user_access = user_access.Copy()
		user_access |= access_syndicate

	return user_access

/datum/nano_module/records/proc/edit_field(mob/user, field_ID)
	var/datum/nanoui/slate/records/panel = SSnano.get_open_ui(user, src, "main")
	var/datum/computer_file/report/crew_record/R = panel?.active_record
	if(!R)
		return
	var/datum/report_field/F = R.field_from_ID(field_ID)
	if(!F)
		return
	if(can_intercept_ship(user) || !F.verify_access_edit(get_record_access(user)))
		to_chat(user, SPAN_NOTICE("\The [nano_host()] flashes an \"Access Denied\" warning."))
		return
	// Keep the edit local until the prompt returns and the card is checked again.
	var/datum/report_field/draft = new F.type(R)
	draft.name = F.name
	draft.copy_value(F)
	var/datum/console_prompt/prompt = new(src, user)
	draft.ask_value(user)
	if(prompt.valid() && panel.same_operator(user) && !QDELETED(F) && R == panel.active_record && ship_session(user) && !can_intercept_ship(user) && F.verify_access_edit(get_record_access(user)))
		F.value = draft.value
	qdel(draft)

/datum/nano_module/records/proc/history_access(mob/living/carbon/human/user, datum/computer_file/report/crew_record/R, edit = FALSE)
	var/datum/nanoui/slate/records/panel = SSnano.get_open_ui(user, src, "main")
	if(!panel?.same_operator(user) || !istype(user) || !user.client || QDELETED(R) || R != panel.active_record || !(R in GLOB.all_crew_records))
		return FALSE
	var/obj/item/modular_computer/slate = nano_host()
	if(!istype(slate, /obj/item/modular_computer/pda) && !istype(slate, /obj/item/modular_computer/tablet))
		return FALSE
	if(!ship_session(user) || can_intercept_ship(user) || slate.loc != user || !R.permits_history(user.mind?.assigned_job, user.service_name, edit))
		return FALSE
	var/datum/extension/interactive/ntos/os = get_extension(slate, /datum/extension/interactive/ntos)
	if(os?.active_program?.NM != src || CanUseTopic(user) != STATUS_INTERACTIVE)
		return FALSE
	return !edit || !jobban_isbanned(user, "Records")

/datum/nano_module/records/proc/edit_history(mob/user, id)
	var/datum/nanoui/slate/records/panel = SSnano.get_open_ui(user, src, "main")
	var/datum/computer_file/report/crew_record/R = panel?.active_record
	if(!history_access(user, R, TRUE) || R.uid != id)
		return
	var/previous = R.read_history()
	var/entry = input(user, "Record service, commendations and discipline. This history follows the name across voyages. Leave blank to clear.", "Service History - [R.service_name]", previous) as message|null
	if(isnull(entry))
		return
	if(length(entry) > MAX_PAPER_MESSAGE_LEN)
		to_chat(user, SPAN_WARNING("History exceeds [MAX_PAPER_MESSAGE_LEN] characters. No changes saved."))
		return
	entry = trimtext(entry)
	if(entry == previous)
		return
	if(!entry && alert(user, "Clear the service history of [R.service_name]?", "Service History", "Cancel", "Clear") != "Clear")
		return
	if(!history_access(user, R, TRUE))
		return
	if(!R.save_history(previous, entry))
		to_chat(user, SPAN_WARNING("The history changed during editing. Reopen it to review the latest entry."))
		return
	log_admin("[key_name(user)] updated the service history of [R.service_name].")

/datum/nano_module/records/Topic(href, href_list)
	if(..())
		return 1
	var/datum/nanoui/slate/records/panel = SSnano.get_open_ui(usr, src, "main")
	if(!istype(panel) || !panel.same_operator(usr))
		return TOPIC_HANDLED
	if(can_intercept_ship(usr) && !href_list["set_active"] && !href_list["clear_active"] && !href_list["clear_message"])
		return 1
	if(href_list["edit_history"] && !can_intercept_ship(usr))
		edit_history(usr, text2num(href_list["edit_history"]))
		return 1
	if(href_list["clear_active"])
		panel.active_record = null
		return 1
	if(href_list["clear_message"])
		panel.message = null
		return 1
	if(href_list["set_active"])
		var/ID = text2num(href_list["set_active"])
		for(var/datum/computer_file/report/crew_record/R in GLOB.all_crew_records)
			if(R.uid == ID)
				panel.active_record = R
				break
		return 1
	if(href_list["new_record"])
		if(!(access_bridge in get_record_access(usr)))
			to_chat(usr, "Access Denied.")
			return
		panel.active_record = new/datum/computer_file/report/crew_record()
		GLOB.all_crew_records.Add(panel.active_record)
		return 1
	if(href_list["print_active"])
		if(!panel.active_record)
			return
		print_text(record_to_html(panel.active_record, get_record_access(usr)), usr)
		return 1
	if(href_list["search"])
		var/field_name = href_list["search"]
		var/datum/console_prompt/prompt = new(src, usr)
		var/search = sanitize(input("Enter the value for search for.") as null|text)
		if(!search || !prompt.valid() || !panel.same_operator(usr) || !ship_session(usr) || can_intercept_ship(usr))
			return
		var/list/search_access = get_record_access(usr)
		for(var/datum/computer_file/report/crew_record/R in GLOB.all_crew_records)
			var/datum/report_field/field = R.field_from_name(field_name)
			if(!field || !field.verify_access(search_access))
				continue
			if(findtext(lowertext(field.get_value()), lowertext(search)))
				panel.active_record = R
				return 1
		panel.message = "Unable to find record containing '[search]'"
		return 1

	var/datum/computer_file/report/crew_record/R = panel.active_record
	if(!istype(R))
		return 1
	if(href_list["edit_photo_front"] || href_list["edit_photo_side"])
		var/list/access = get_record_access(usr)
		if(!(access_bridge in access) && !(access_restricted in access))
			return 1
	if(href_list["edit_photo_front"])
		var/photo = get_photo(usr)
		if(photo && R == panel.active_record && panel.same_operator(usr) && valid_program_session(usr) && ((access_bridge in get_record_access(usr)) || (access_restricted in get_record_access(usr))))
			panel.active_record.photo_front = photo
		return 1
	if(href_list["edit_photo_side"])
		var/photo = get_photo(usr)
		if(photo && R == panel.active_record && panel.same_operator(usr) && valid_program_session(usr) && ((access_bridge in get_record_access(usr)) || (access_restricted in get_record_access(usr))))
			panel.active_record.photo_side = photo
		return 1
	if(href_list["edit_field"])
		edit_field(usr, text2num(href_list["edit_field"]))
		return 1

/datum/nano_module/records/proc/get_photo(mob/user)
	if(istype(user.get_active_hand(), /obj/item/photo))
		var/obj/item/photo/photo = user.get_active_hand()
		return photo.img
	if(istype(user, /mob/living/silicon))
		var/mob/living/silicon/tempAI = usr
		var/obj/item/photo/selection = tempAI.GetPicture()
		if (selection)
			return selection.img
