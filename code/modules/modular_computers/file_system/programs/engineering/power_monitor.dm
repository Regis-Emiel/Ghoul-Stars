/datum/computer_file/program/power_monitor
	ship_service = TRUE
	interceptable = TRUE
	usage_flags = PROGRAM_ALL
	filename = "powermonitor"
	filedesc = "Power Monitoring"
	nanomodule_path = /datum/nano_module/power_monitor
	program_icon_state = "power_monitor"
	program_key_state = "power_key"
	program_menu_icon = "battery-3"
	extended_desc = "This program connects to sensors to provide information about electrical systems"
	ui_header = "power_norm.gif"
	required_access = access_mechanicus
	requires_ntnet = TRUE
	network_destination = "power monitoring system"
	size = 9
	category = PROG_ENG
	var/has_alert = 0

/datum/computer_file/program/power_monitor/process_tick()
	..()
	var/datum/nano_module/power_monitor/NMA = NM
	if(istype(NMA) && NMA.has_alarm())
		if(!has_alert)
			program_icon_state = "power_monitor_warn"
			ui_header = "power_warn.gif"
			update_computer_icon()
			has_alert = 1
	else
		if(has_alert)
			program_icon_state = "power_monitor"
			ui_header = "power_norm.gif"
			update_computer_icon()
			has_alert = 0

/datum/nano_module/power_monitor
	name = "Power monitor"
	var/list/grid_sensors

/datum/nanoui/slate/power
	var/weakref/active_sensor

/datum/nano_module/power_monitor/New()
	..()
	refresh_sensors()

/datum/nano_module/power_monitor/Destroy()
	for(var/grid_sensor in grid_sensors)
		remove_sensor(grid_sensor, FALSE)
	grid_sensors = null
	. = ..()

// Checks whether there is an active alarm, if yes, returns 1, otherwise returns 0.
/datum/nano_module/power_monitor/proc/has_alarm()
	for(var/obj/machinery/power/sensor/S in grid_sensors)
		if(S.check_grid_warning())
			return 1
	return 0

// If PC is not null header template is loaded. Use PC.get_header_data() to get relevant nanoui data from it. All data entries begin with "PC_...."
// In future it may be expanded to other modular cogitator devices.
/datum/nano_module/power_monitor/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null, force_open = 1, datum/topic_state/state = GLOB.default_state)
	if(!ship_session(user, ui))
		return
	var/datum/nanoui/slate/power/panel = ui || SSnano.get_open_ui(user, src, ui_key)
	if(!panel)
		panel = new(user, src, ui_key, "power_monitor.tmpl", "Power Monitoring Console", 800, 500, state = state)
	else if(!panel.same_operator(user))
		panel.close()
		return
	var/list/data = host.initial_data()

	var/list/sensors = list()
	// Focus: If it remains null if no sensor is selected and UI will display sensor list, otherwise it will display sensor reading.
	var/obj/machinery/power/sensor/focus = panel.active_sensor?.resolve()

	// Build list of data from sensor readings.
	for(var/obj/machinery/power/sensor/S in grid_sensors)
		sensors.Add(list(list(
		"id" = "\ref[S]",
		"name" = S.name_tag,
		"alarm" = S.check_grid_warning()
		)))


	data["all_sensors"] = sensors
	if(focus && (focus in grid_sensors))
		data["focus"] = focus.return_reading_data()

	ui = SSnano.try_update_ui(user, src, ui_key, ui, data, force_open)
	if (!ui)
		ui = panel
		if(host && host.update_layout()) // This is necessary to ensure the status bar remains updated along with rest of the UI.
			ui.auto_update_layout = 1
		ui.set_initial_data(data)
		ui.open()
		ui.set_auto_update(1)

// Refreshes list of active sensors kept on this computer.
/datum/nano_module/power_monitor/proc/refresh_sensors()
	for(var/grid_sensor in grid_sensors)
		remove_sensor(grid_sensor, FALSE)
	grid_sensors = list()
	var/connected_z_levels = GLOB.using_map.vox_group ? GLOB.using_map.station_levels : GetConnectedZlevels(get_host_z())
	for(var/obj/machinery/power/sensor/S in GLOB.powernet_sensors)
		if((S.long_range) || (S.loc.z in connected_z_levels)) // Consoles have range on their Z-Level. Sensors with long_range var will work between Z levels.
			if(S.name_tag == "#UNKN#") // Default name. Shouldn't happen!
				warning("Powernet sensor with unset ID Tag! [S.x]X [S.y]Y [S.z]Z")
			else
				grid_sensors += S
				GLOB.destroyed_event.register(S, src, TYPE_PROC_REF(/datum/nano_module/power_monitor, remove_sensor))

/datum/nano_module/power_monitor/proc/remove_sensor(removed_sensor, update_ui = TRUE)
	grid_sensors -= removed_sensor
	if(update_ui)
		SSnano.update_uis(src)
	GLOB.destroyed_event.unregister(removed_sensor, src, TYPE_PROC_REF(/datum/nano_module/power_monitor, remove_sensor))

// Allows us to process UI clicks, which are relayed in form of hrefs.
/datum/nano_module/power_monitor/Topic(href, href_list)
	if(..())
		return 1
	var/datum/nanoui/slate/power/panel = SSnano.get_open_ui(usr, src, "main")
	if(!istype(panel) || !panel.same_operator(usr))
		return TOPIC_HANDLED
	if( href_list["clear"] )
		panel.active_sensor = null
		. = 1
	if( href_list["refresh"] )
		refresh_sensors()
		. = 1
	else if( href_list["setsensor"] )
		var/obj/machinery/power/sensor/selected = locate(href_list["setsensor"]) in grid_sensors
		panel.active_sensor = selected ? weakref(selected) : null
		. = 1
