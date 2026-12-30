/obj/machinery/r_n_d/server
	name = "\improper R&D server"
	icon = 'icons/obj/machines/research/server.dmi'
	icon_state = "server"
	base_type = /obj/machinery/r_n_d/server
	construct_state = /singleton/machine_construction/default/panel_closed
	machine_name = "\improper R&D server"
	machine_desc = "A powerful piece of hardware used as the hub of a research matrix, containing every byte of data gleaned from an experiment."
	var/datum/research/files
	var/health = 100
	var/list/id_with_upload = list()	//List of R&D consoles with upload to server access.
	var/list/id_with_download = list()	//List of R&D consoles with download from server access.
	var/id_with_upload_string = ""		//String versions for easy editing in map editor.
	var/id_with_download_string = ""
	var/server_id = 0
	var/produces_heat = 1
	idle_power_usage = 800
	var/delay = 10
	req_access = list(access_mechanicus) //Only the R&D can change server settings.


/obj/machinery/r_n_d/server/Destroy()
	QDEL_NULL(files)
	return ..()


/obj/machinery/r_n_d/server/Initialize()
	. = ..()
	if(!files)
		files = new /datum/research(src)
	var/list/temp_list
	if(!length(id_with_upload))
		temp_list = list()
		temp_list = splittext(id_with_upload_string, ";")
		for(var/N in temp_list)
			id_with_upload += text2num(N)
	if(!length(id_with_download))
		temp_list = list()
		temp_list = splittext(id_with_download_string, ";")
		for(var/N in temp_list)
			id_with_download += text2num(N)
	update_icon()


/obj/machinery/r_n_d/server/operable()
	return !inoperable(MACHINE_STAT_EMPED)


/obj/machinery/r_n_d/server/on_update_icon()
	ClearOverlays()
	if (operable())
		AddOverlays(list(
			"server_on",
			"server_lights_on",
			emissive_appearance(icon, "server_lights_on"),
		))
	else
		AddOverlays(list(
			"server_lights_off",
			emissive_appearance(icon, "server_lights_off")
		))
	if (panel_open)
		AddOverlays("server_panel")


/obj/machinery/r_n_d/server/RefreshParts()
	var/tot_rating = 0
	for(var/obj/item/stock_parts/SP in src)
		tot_rating += SP.rating
	change_power_consumption(initial(idle_power_usage)/max(1, tot_rating), POWER_USE_IDLE)


/obj/machinery/r_n_d/server/Process()
	..()
	var/datum/gas_mixture/environment = loc.return_air()
	switch(environment.temperature)
		if(0 to T0C)
			health = min(100, health + 1)
		if(T0C to (T20C + 20))
			health = clamp(health, 0, 100)
		if((T20C + 20) to (T0C + 70))
			health = max(0, health - 1)
	if(health <= 0)
		files.known_designs = list()
		for(var/datum/tech/T in files.known_tech)
			if(prob(1))
				T.level--
		files.RefreshResearch()
	if(delay)
		delay--
	else
		produce_heat()
		delay = initial(delay)
	update_icon()

/obj/machinery/r_n_d/server/proc/produce_heat()
	if(!produces_heat)
		return

	if(!use_power)
		return

	if(operable()) //Blatently stolen from telecoms
		var/turf/simulated/L = loc
		if(istype(L))
			var/datum/gas_mixture/env = L.return_air()

			var/transfer_moles = 0.25 * env.total_moles

			var/datum/gas_mixture/removed = env.remove(transfer_moles)

			if(removed)
				var/heat_produced = idle_power_usage	//obviously can't produce more heat than the machine draws from it's power source

				removed.add_thermal_energy(heat_produced)

			env.merge(removed)

/obj/machinery/r_n_d/server/centcom
	name = "central R&D database"
	server_id = -1

/obj/machinery/r_n_d/server/centcom/proc/update_connections()
	var/list/no_id_servers = list()
	var/list/server_ids = list()
	for(var/obj/machinery/r_n_d/server/S in SSmachines.machinery)
		switch(S.server_id)
			if(-1)
				continue
			if(0)
				no_id_servers += S
			else
				server_ids += S.server_id

	for(var/obj/machinery/r_n_d/server/S in no_id_servers)
		var/num = 1
		while(!S.server_id)
			if(num in server_ids)
				num++
			else
				S.server_id = num
				server_ids += num
		no_id_servers -= S

/obj/machinery/r_n_d/server/centcom/Process()
	return PROCESS_KILL //don't need process()

/obj/machinery/computer/rdservercontrol
	name = "\improper R&D server controller"
	icon_keyboard = "rd_key"
	icon_screen = "rdcomp"
	light_color = "#a97faa"
	machine_name = "\improper R&D server control console"
	machine_desc = "If an R&D server is the heart of a research setup, this is the brain. Any kind of data manipulation on the server happens from this console."
	var/screen = 0
	var/obj/machinery/r_n_d/server/temp_server
	var/badmin = 0

/obj/machinery/computer/rdservercontrol/CanUseTopic(user)
	if(!allowed(user) && !emagged)
		to_chat(user, SPAN_WARNING("You do not have the required access level"))
		return STATUS_CLOSE
	return ..()

/obj/machinery/computer/rdservercontrol/proc/local_server(obj/machinery/r_n_d/server/S)
	return !QDELETED(S) && z && S.z && AreConnectedZLevels(z, S.z) && (badmin || !istype(S, /obj/machinery/r_n_d/server/centcom))

/obj/machinery/computer/rdservercontrol/OnTopic(user, href_list, state)
	if(href_list["main"])
		screen = 0
		. = TOPIC_REFRESH

	else if(href_list["data"])
		temp_server = null
		screen = 0
		for(var/obj/machinery/r_n_d/server/S in SSmachines.machinery)
			if(S.server_id == text2num(href_list["data"]) && local_server(S))
				temp_server = S
				screen = 2
				break
		. = TOPIC_REFRESH

	else if(href_list["reset_tech"])
		var/datum/console_prompt/prompt = new(src, user, state)
		var/obj/machinery/r_n_d/server/selected = temp_server
		var/choice = alert(user, "Technology Data Reset", "Are you sure you want to reset this technology to its default data? Data lost cannot be recovered.", "Continue", "Cancel")
		if(choice == "Continue" && prompt.valid() && local_server(selected) && temp_server == selected && selected.files)
			for(var/datum/tech/T in temp_server.files.known_tech)
				if(T.level > 0 && T.id == href_list["reset_tech"])
					T.level = 1
					break
			selected.files.RefreshResearch()
		. = TOPIC_REFRESH

	else if(href_list["reset_design"])
		var/datum/console_prompt/prompt = new(src, user, state)
		var/obj/machinery/r_n_d/server/selected = temp_server
		var/choice = alert(user, "Design Data Deletion", "Are you sure you want to delete this design? If you still have the prerequisites for the design, it'll reset to its base reliability. Data lost cannot be recovered.", "Continue", "Cancel")
		if(choice == "Continue" && prompt.valid() && local_server(selected) && temp_server == selected && selected.files)
			for(var/datum/design/D in temp_server.files.known_designs)
				if(D.id == href_list["reset_design"])
					temp_server.files.known_designs -= D
					break
			selected.files.RefreshResearch()
		. = TOPIC_REFRESH

/obj/machinery/computer/rdservercontrol/interface_interact(mob/user)
	interact(user)
	return TRUE

/obj/machinery/computer/rdservercontrol/interact(mob/user)
	user.set_machine(src)
	var/dat = ""

	if(!local_server(temp_server))
		screen = 0
	switch(screen)
		if(0) //Main Menu
			dat += "Connected Servers:<BR><BR>"
			for(var/obj/machinery/r_n_d/server/S in SSmachines.machinery)
				if(local_server(S))
					dat += "[S.name] <A href='byond://?src=\ref[src];data=[S.server_id]'>Data Management</A><BR>"

		if(2) //Data Management menu
			dat += "[temp_server.name] Data Management<BR><BR>"
			dat += "Known Technologies<BR>"
			for(var/datum/tech/T in temp_server.files.known_tech)
				dat += "* [T.name] "
				dat += "<A href='byond://?src=\ref[src];reset_tech=[T.id]'>(Reset)</A><BR>" //FYI, these are all strings.
			dat += "Known Designs<BR>"
			for(var/datum/design/D in temp_server.files.known_designs)
				dat += "* [D.name] "
				dat += "<A href='byond://?src=\ref[src];reset_design=[D.id]'>(Delete)</A><BR>"
			dat += "<HR><A href='byond://?src=\ref[src];main=1'>Main Menu</A>"

	show_browser(user, "<TITLE>R&D Server Control</TITLE><HR>[dat]", "window=server_control;size=575x400")
	onclose(user, "server_control")
	return

/obj/machinery/computer/rdservercontrol/emag_act(remaining_charges, mob/user)
	if(!emagged)
		playsound(src.loc, 'sound/effects/sparks4.ogg', 75, 1)
		emagged = TRUE
		req_access.Cut()
		to_chat(user, SPAN_NOTICE("You disable the security protocols."))
		src.updateUsrDialog()
		return 1

/obj/machinery/r_n_d/server/robotics
	name = "robotics R&D server"
	id_with_upload_string = "1;2;3"
	id_with_download_string = "1;2;3"
	server_id = 2

/obj/machinery/r_n_d/server/core
	name = "core R&D server"
	id_with_upload_string = "1;3"
	id_with_download_string = "1;3"
	server_id = 1
