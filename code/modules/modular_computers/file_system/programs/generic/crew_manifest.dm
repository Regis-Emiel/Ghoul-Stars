/datum/computer_file/program/crew_manifest
	ship_service = TRUE
	interceptable = TRUE
	filename = "crewmanifest"
	filedesc = "Crew Manifest"
	extended_desc = "This program allows access to the manifest of active crew."
	program_icon_state = "generic"
	program_key_state = "generic_key"
	size = 4
	requires_ntnet = TRUE
	available_on_ntnet = TRUE
	nanomodule_path = /datum/nano_module/crew_manifest
	usage_flags = PROGRAM_ALL
	category = PROG_OFFICE

/datum/nano_module/crew_manifest
	name = "Crew Manifest"

/datum/nano_module/crew_manifest/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null, force_open = 1, state = GLOB.default_state)
	if(!ship_session(user, ui))
		return
	var/list/data = host.initial_data()

	// The muster roll is identical for all authorised viewers.
	var/static/muster_roll
	var/static/next_refresh = 0
	if(world.time >= next_refresh)
		muster_roll = html_crew_manifest(TRUE)
		next_refresh = world.time + 1 SECOND
	data["crew_manifest"] = muster_roll

	ui = SSnano.try_update_ui(user, src, ui_key, ui, data, force_open)
	if (!ui)
		ui = new(user, src, ui_key, "crew_manifest.tmpl", name, 450, 600, state = state)
		ui.auto_update_layout = 1
		ui.set_auto_update(1)
		ui.set_initial_data(data)
		ui.open()
