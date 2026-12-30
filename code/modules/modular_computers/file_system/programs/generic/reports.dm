#define REPORTS_VIEW      1
#define REPORTS_DOWNLOAD  2

/datum/computer_file/program/reports
	ship_service = TRUE
	filename = "repview"
	filedesc = "Report Editor"
	nanomodule_path = /datum/nano_module/program/reports
	extended_desc = "A general paperwork viewing and editing utility."
	program_icon_state = "word"
	program_key_state = "atmos_key"
	size = 2
	available_on_ntnet = TRUE
	requires_ntnet = FALSE
	usage_flags = PROGRAM_ALL
	category = PROG_OFFICE

/datum/nano_module/program/reports
	name = "Report Editor"

/datum/nanoui/slate/reports
	var/can_view_only = FALSE
	var/datum/computer_file/report/selected_report
	var/datum/computer_file/report/saved_report
	var/prog_state = REPORTS_VIEW

/datum/nanoui/slate/reports/Destroy()
	QDEL_NULL(selected_report)
	saved_report = null
	return ..()

/datum/nano_module/program/reports/get_access(mob/user)
	if(!GLOB.using_map.vox_group || issilicon(user))
		return ..()
	var/obj/item/card/id/badge = slate_identity(user, nano_host())
	if(!badge?.ship_credential)
		return list()
	// Offices share door clearance. Keep signing authority local to the editor.
	var/list/credentials = badge.access.Copy()
	if(user.mind?.assigned_job)
		credentials += user.mind.assigned_job.type
	return credentials

/datum/nano_module/program/reports/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null, force_open = 1, state = GLOB.default_state)
	if(!ship_session(user, ui))
		return
	var/datum/nanoui/slate/reports/panel = ui || SSnano.get_open_ui(user, src, ui_key)
	if(!panel)
		panel = new(user, src, ui_key, "reports.tmpl", name, 700, 800, state = state)
	else if(!panel.same_operator(user))
		panel.close()
		return
	var/list/data = host.initial_data()
	if(panel.prog_state == REPORTS_DOWNLOAD && !program.computer.ship_signal(NTNET_SOFTWAREDOWNLOAD))
		panel.prog_state = REPORTS_VIEW
	data["prog_state"] = panel.prog_state
	switch(panel.prog_state)
		if(REPORTS_VIEW)
			if(panel.selected_report && panel.selected_report.verify_access(get_access(user)))
				var/list/report_data = panel.selected_report.generate_nano_data(get_access(user))
				for(var/list/field in report_data["fields"])
					if(!field["access"])
						field["value"] = null
				data["report_data"] = report_data
			data["view_only"] = panel.can_view_only
			data["printer"] = program.computer.has_component(PART_PRINTER)
		if(REPORTS_DOWNLOAD)
			var/list/L = list()
			for(var/datum/computer_file/report/report in ntnet_global.fetch_reports(get_access(user)))
				var/M = list()
				M["name"] = report.display_name()
				M["uid"] = report.uid
				L += list(M)
			data["reports"] = L

	ui = SSnano.try_update_ui(user, src, ui_key, ui, data, force_open)
	if (!ui)
		ui = panel
		ui.auto_update_layout = 1
		ui.set_initial_data(data)
		ui.open()

/datum/nano_module/program/reports/proc/switch_state(datum/nanoui/slate/reports/panel, new_state)
	if(panel.prog_state == new_state)
		return
	switch(new_state)
		if(REPORTS_VIEW)
			panel.prog_state = REPORTS_VIEW
		if(REPORTS_DOWNLOAD)
			close_report(panel)
			panel.prog_state = REPORTS_DOWNLOAD

/datum/nano_module/program/reports/proc/close_report(datum/nanoui/slate/reports/panel)
	QDEL_NULL(panel.selected_report)
	panel.saved_report = null

/datum/nano_module/program/reports/proc/save_report(mob/user, datum/nanoui/slate/reports/panel, save_as)
	if(!program.computer || !program.computer.has_component(PART_HDD))
		to_chat(user, "Unable to find hard drive.")
		return
	panel.selected_report.rename_file()
	if(!program.computer.create_file(panel.selected_report))
		to_chat(user, "Error storing file. Please check your hard drive.")
		return
	panel.saved_report = panel.selected_report
	panel.selected_report = panel.saved_report.clone()
	to_chat(user, "The report has been saved as [panel.saved_report.filename].[panel.saved_report.filetype]")

/datum/nano_module/program/reports/proc/load_report(mob/user, datum/nanoui/slate/reports/panel)
	if(!program.computer || !program.computer.has_component(PART_HDD))
		to_chat(user, "Unable to find hard drive.")
		return
	var/choices = list()
	for(var/datum/computer_file/report/R in program.computer.get_all_files())
		choices["[R.filename].[R.filetype]"] = R
	var/datum/console_prompt/prompt = new(src, user)
	var/choice = input(user, "Which report would you like to load?", "Loading Report") as null|anything in choices
	if((choice in choices) && prompt.valid())
		var/datum/computer_file/report/chosen_report = choices[choice]
		var/editing = alert(user, "Would you like to view or edit the report", "Loading Report", "View", "Edit")
		if(!(editing in list("View", "Edit")) || !prompt.valid() || !panel.same_operator(user) || QDELETED(chosen_report) || !(chosen_report in program.computer.get_all_files()))
			return
		if(editing == "View")
			if(!chosen_report.verify_access(get_access(user)))
				to_chat(user, SPAN_WARNING("You lack access to view this report."))
				return
			panel.can_view_only = TRUE
		else
			if(!chosen_report.verify_access_edit(get_access(user)))
				to_chat(user, SPAN_WARNING("You lack access to edit this report."))
				return
			panel.can_view_only = FALSE
		panel.saved_report = chosen_report
		panel.selected_report = chosen_report.clone()
		return

/datum/nano_module/program/reports/Topic(href, href_list)
	if(..())
		return TOPIC_HANDLED
	var/datum/nanoui/slate/reports/panel = SSnano.get_open_ui(usr, src, "main")
	if(!istype(panel) || !panel.same_operator(usr))
		return TOPIC_HANDLED
	var/mob/user = usr

	if(text2num(href_list["warning"])) //Gives the user a chance to avoid losing unsaved reports.
		var/datum/console_prompt/prompt = new(src, user)
		var/datum/computer_file/report/original = panel.selected_report
		if(alert(user, "Are you sure you want to leave this page? Unsubmitted data will be lost.",, "Yes.", "No.") != "Yes." || !prompt.valid() || !panel.same_operator(user) || panel.selected_report != original)
			return TOPIC_HANDLED //If yes, proceed to the actual action instead.

	if(href_list["load"])
		if(panel.selected_report || panel.saved_report)
			close_report(panel)
		load_report(user, panel)
		return TOPIC_HANDLED
	if(href_list["save"])
		. = TOPIC_HANDLED
		if(!panel.selected_report)
			return
		if(!panel.selected_report.verify_access(get_access(user)))
			return
		var/save_as = text2num(href_list["save_as"])
		save_report(user, panel, save_as)
		return
	if(href_list["submit"])
		. = TOPIC_HANDLED
		if(!panel.selected_report)
			return
		if(panel.can_view_only || !panel.selected_report.verify_access_edit(get_access(user)))
			return
		if(panel.selected_report.submit(user, src))
			to_chat(user, "The [src] has been submitted.")
			var/datum/console_prompt/prompt = new(src, user)
			var/datum/computer_file/report/original = panel.selected_report
			if(alert(user, "Would you like to save a copy?","Save Report", "Yes.", "No.") == "Yes." && prompt.valid() && panel.same_operator(user) && !QDELETED(original) && panel.selected_report == original && panel.selected_report.verify_access(get_access(user)))
				save_report(user, panel)
		return
	if(href_list["discard"])
		. = TOPIC_HANDLED
		if(!panel.selected_report)
			return
		close_report(panel)
		return
	if(href_list["edit"])
		. = TOPIC_HANDLED
		if(!panel.selected_report)
			return
		var/field_ID = text2num(href_list["ID"])
		var/datum/report_field/field = panel.selected_report.field_from_ID(field_ID)
		if(panel.can_view_only || !field || !field.verify_access_edit(get_access(user)) || !panel.selected_report.verify_access_edit(get_access(user)))
			return
		var/datum/console_prompt/prompt = new(src, user)
		var/datum/computer_file/report/original = panel.selected_report
		var/datum/computer_file/report/draft = original.clone()
		var/datum/report_field/edited = draft.field_from_ID(field_ID)
		if(edited)
			if(islist(edited.value))
				var/list/values = edited.value
				edited.value = values.Copy()
			edited.ask_value(user)
			if(prompt.valid() && panel.same_operator(user) && !panel.can_view_only && !QDELETED(original) && panel.selected_report == original && field == original.field_from_ID(field_ID) && original.verify_access_edit(get_access(user)) && field.verify_access_edit(get_access(user)))
				field.value = edited.value
		qdel(draft)
		return
	if(href_list["print"])
		. = TOPIC_HANDLED
		if(!panel.selected_report || !panel.selected_report.verify_access(get_access(user)))
			return
		var/with_fields = text2num(href_list["print_mode"])
		var/text = panel.selected_report.generate_pencode(get_access(user), with_fields)
		if(!program.computer.print_paper(text, panel.selected_report.display_name()))
			to_chat(user, "Hardware error: Printer was unable to print the file. It may be out of paper.")
		return
	if(href_list["export"])
		. = TOPIC_HANDLED
		if(!panel.selected_report || !panel.selected_report.verify_access(get_access(user)))
			return
		panel.selected_report.rename_file()
		var/datum/computer_file/data/text/file = new
		file.filename = panel.selected_report.filename
		file.stored_data = panel.selected_report.generate_pencode(get_access(user), no_html = TRUE) //TXT files can't have html; they use pencode only.
		if(!program.computer.create_file(file))
			to_chat(user, "Error storing file. Please check your hard drive.")
		else
			to_chat(user, "The report has been exported as [file.filename].[file.filetype]")
		return

	if((href_list["download"] || href_list["get_report"]) && !program.computer.ship_signal(NTNET_SOFTWAREDOWNLOAD))
		to_chat(user, SPAN_WARNING("Report downloads are unavailable."))
		return TOPIC_HANDLED
	if(href_list["download"])
		switch_state(panel, REPORTS_DOWNLOAD)
		return TOPIC_HANDLED
	if(href_list["get_report"] && panel.prog_state == REPORTS_DOWNLOAD)
		. = TOPIC_HANDLED
		var/uid = text2num(href_list["report"])
		for(var/datum/computer_file/report/report in ntnet_global.fetch_reports(get_access(user)))
			if(report.uid == uid)
				panel.selected_report = report.clone()
				panel.can_view_only = FALSE
				switch_state(panel, REPORTS_VIEW)
				return
		to_chat(user, "Network error: Selected report could not be downloaded. Check network functionality and credentials.")
		return
	if(href_list["home"])
		switch_state(panel, REPORTS_VIEW)
		return TOPIC_HANDLED

#undef REPORTS_VIEW
#undef REPORTS_DOWNLOAD
