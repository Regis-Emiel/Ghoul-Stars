// Returns which access is relevant to passed network. Used by the program.
// A return value of 0 indicates no access reqirement
/proc/get_camera_access(network)
	if(!network)
		return 0
	. = GLOB.using_map.get_network_access(network)
	if(.)
		return

	switch(network)
		if(NETWORK_ENGINEERING, NETWORK_ALARM_ATMOS, NETWORK_ALARM_CAMERA, NETWORK_ALARM_FIRE, NETWORK_ALARM_POWER)
			return access_mechanicus
		if(NETWORK_CRESCENT, NETWORK_ERT)
			return access_cent_specops
		if(NETWORK_MEDICAL)
			return access_medical
		if(NETWORK_MINE)
			return access_mailsorting // Cargo office - all cargo staff should have access here.
		if(NETWORK_RESEARCH)
			return access_research
		if(NETWORK_THUNDER)
			return 0
		if(NETWORK_HELMETS)
			return access_eva

	return access_restricted // Default for all other networks

/datum/computer_file/program/camera_monitor
	filename = "cammon"
	filedesc = "Camera Monitoring"
	nanomodule_path = /datum/nano_module/camera_monitor
	program_icon_state = "cameras"
	program_key_state = "generic_key"
	program_menu_icon = "search"
	extended_desc = "This program allows remote access to the camera system. Some camera networks may have additional access requirements."
	size = 12
	available_on_ntnet = TRUE
	requires_ntnet = FALSE
	category = PROG_MONITOR

/datum/nano_module/camera_monitor
	name = "Camera Monitoring program"

/datum/nanoui/camera_feed
	var/mob/viewer
	var/obj/machinery/camera/current_camera
	var/current_network

/datum/nanoui/camera_feed/New(mob/operator)
	..()
	viewer = operator
	use_on_close_logic(FALSE)

/datum/nanoui/camera_feed/close()
	reset_current()
	if(viewer && viewer.machine == src_object?.nano_host())
		viewer.unset_machine()
	viewer = null
	return ..()

/datum/nanoui/camera_feed/Process()
	if(!user || user != viewer || !src_object)
		close()
		return
	if(current_camera && viewer.machine != src_object.nano_host())
		reset_current()
	return ..()

/datum/nano_module/camera_monitor/proc/display_for(mob/user)
	var/datum/nanoui/camera_feed/display = SSnano.get_open_ui(user, src, "main")
	if(istype(display) && display.viewer == user)
		return display

/datum/nano_module/camera_monitor/Destroy()
	SSnano.close_uis(src)
	return ..()


/datum/nano_module/camera_monitor/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null, force_open = 1, state = GLOB.default_state)
	var/list/data = host.initial_data()

	var/datum/nanoui/camera_feed/display = display_for(user)
	var/network_selection = selected_network(user)
	if(display?.current_camera && !can_view_feed(user))
		display.reset_current()
	var/obj/machinery/camera/visible_camera = display?.current_camera
	data["current_camera"] = visible_camera?.nano_structure()
	data["current_network"] = network_selection

	var/list/all_networks[0]
	for(var/network in GLOB.using_map.station_networks)
		all_networks.Add(list(list(
							"tag" = network,
							"has_access" = can_access_network(user, get_camera_access(network))
							)))

	all_networks = modify_networks_list(all_networks)

	data["networks"] = all_networks

	data["cameras"] = network_selection ? camera_repository.cameras_in_network(network_selection) : list()

	ui = SSnano.try_update_ui(user, src, ui_key, ui, data, force_open)
	if (!ui)
		ui = new /datum/nanoui/camera_feed(user, src, ui_key, "sec_camera.tmpl", "Camera Monitoring", 900, 800, state = state)
		// ui.auto_update_layout = 1 // Disabled as with suit sensors monitor - breaks the UI map. Re-enable once it's fixed somehow.

		ui.add_template("mapContent", "sec_camera_map_content.tmpl")
		ui.add_template("mapHeader", "sec_camera_map_header.tmpl")
		ui.set_initial_data(data)
		ui.open()


// Intended to be overriden by subtypes to manually add non-station networks to the list.
/datum/nano_module/camera_monitor/proc/modify_networks_list(list/networks)
	return networks

/datum/nano_module/camera_monitor/proc/can_access_network(mob/user, network_access)
	// No access passed, or 0 which is considered no access requirement. Allow it.
	if(!network_access)
		return 1

	return check_access(user, access_restricted) || check_access(user, network_access)

/datum/nano_module/camera_monitor/proc/selected_network(mob/user)
	var/datum/nanoui/camera_feed/display = display_for(user)
	if(display?.current_network && valid_program_session(user) && can_access_network(user, get_camera_access(display.current_network)))
		return display.current_network

/datum/nano_module/camera_monitor/proc/can_view_feed(mob/user, obj/machinery/camera/C)
	var/datum/nanoui/camera_feed/display = display_for(user)
	if(!display || display.status != STATUS_INTERACTIVE)
		return FALSE
	if(!C)
		C = display.current_camera
	if(QDELETED(C) || !(selected_network(user) in C.network))
		return FALSE
	if(!C.can_use() || (!AreConnectedZLevels(get_z(C), get_z(host)) && !(get_z(C) in GLOB.using_map.admin_levels)))
		return FALSE
	var/datum/topic_manager/program/manager = topic_manager
	var/datum/computer_file/program/app = istype(manager) ? manager.program : null
	var/datum/extension/interactive/ntos/os = app ? app.computer : get_extension(nano_host(), /datum/extension/interactive/ntos)
	return C.is_helmet_cam || os?.get_ntnet_status()

/datum/nano_module/camera_monitor/Topic(href, href_list)
	if(..())
		return 1
	var/datum/nanoui/camera_feed/display = display_for(usr)
	if(!display || !valid_program_session(usr))
		return 1

	if(href_list["switch_camera"])
		var/obj/machinery/camera/C = locate(href_list["switch_camera"]) in cameranet.cameras
		if(!C || !can_view_feed(usr, C))
			to_chat(usr, "Unable to establish a connection.")
			return

		switch_to_camera(usr, C)
		return 1

	else if(href_list["switch_network"])
		// Either security access, or access to the specific camera network's department is required in order to access the network.
		if(can_access_network(usr, get_camera_access(href_list["switch_network"])))
			if(display.current_network != href_list["switch_network"])
				display.reset_current()
			display.current_network = href_list["switch_network"]
		else
			to_chat(usr, "\The [nano_host()] shows an \"Network Access Denied\" error message.")
		return 1

	else if(href_list["reset"])
		display.reset_current()
		return 1

/datum/nano_module/camera_monitor/proc/switch_to_camera(mob/user, obj/machinery/camera/C)
	//don't need to check if the camera works for AI because the AI jumps to the camera location and doesn't actually look through cameras.
	if(isAI(user))
		var/mob/living/silicon/ai/A = user
		// Only allow non-carded AIs to view because the interaction with the eye gets all wonky otherwise.
		if(!A.is_in_chassis())
			return 0

		A.eyeobj.setLoc(get_turf(C))
		A.client.eye = A.eyeobj
		return 1

	var/datum/nanoui/camera_feed/display = display_for(user)
	if(!display)
		return FALSE
	display.set_current(C)
	user.set_machine(nano_host())
	user.reset_view(C)
	return TRUE

/datum/nanoui/camera_feed/proc/set_current(obj/machinery/camera/C)
	if(current_camera == C)
		return

	if(current_camera)
		reset_current()

	current_camera = C
	if(current_camera)
		GLOB.destroyed_event.register(current_camera, src, PROC_REF(reset_current))
		GLOB.moved_event.register(current_camera, src, PROC_REF(camera_moved))
		var/mob/living/L = current_camera.loc
		if(istype(L))
			L.tracking_initiated()

/datum/nanoui/camera_feed/proc/camera_moved(atom/movable/moved_atom, atom/old_loc, atom/new_loc)
	if (AreConnectedZLevels(get_z(old_loc), get_z(new_loc)))
		return
	reset_current()

/datum/nanoui/camera_feed/proc/reset_current()
	if(current_camera)
		GLOB.destroyed_event.unregister(current_camera, src, PROC_REF(reset_current))
		GLOB.moved_event.unregister(current_camera, src, PROC_REF(camera_moved))
		var/mob/living/L = current_camera.loc
		if(istype(L))
			L.tracking_cancelled()
		if(viewer?.client?.eye == current_camera)
			viewer.reset_view(null)
	current_camera = null

/datum/nano_module/camera_monitor/check_eye(mob/user)
	var/datum/nanoui/camera_feed/display = display_for(user)
	if(!display || !can_view_feed(user) || nano_host().CanUseTopic(user, display.state) != STATUS_INTERACTIVE)
		display?.reset_current()
		return -1
	return display.current_camera.check_eye(user)


// ERT Variant of the program
/datum/computer_file/program/camera_monitor/ert
	filename = "ntcammon"
	filedesc = "Advanced Camera Monitoring"
	extended_desc = "This program allows remote access to the camera system. Some camera networks may have additional access requirements. This version has an integrated database with additional encrypted keys."
	size = 14
	nanomodule_path = /datum/nano_module/camera_monitor/ert
	available_on_ntnet = FALSE

/datum/nano_module/camera_monitor/ert
	name = "Advanced Camera Monitoring Program"
	available_to_ai = FALSE

// The ERT variant has access to ERT and crescent cams, but still checks for accesses. ERT members should be able to use it.
/datum/nano_module/camera_monitor/ert/modify_networks_list(list/networks)
	..()
	networks.Add(list(list("tag" = NETWORK_ERT, "has_access" = 1)))
	networks.Add(list(list("tag" = NETWORK_CRESCENT, "has_access" = 1)))
	return networks

/datum/nano_module/camera_monitor/apply_visual(mob/M)
	var/datum/nanoui/camera_feed/display = display_for(M)
	if(display?.current_camera && M.client?.eye == display.current_camera && can_view_feed(M))
		display.current_camera.apply_visual(M)
	else
		remove_visual(M)

/datum/nano_module/camera_monitor/remove_visual(mob/M)
	var/datum/nanoui/camera_feed/display = display_for(M)
	if(display?.current_camera)
		display.current_camera.remove_visual(M)
