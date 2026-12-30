/datum/computer_file/program/chatclient
	ship_service = TRUE
	interceptable = TRUE
	filename = "ntnrc_client"
	filedesc = "Sinesias Network Relay Chat Client"
	program_icon_state = "command"
	program_key_state = "med_key"
	program_menu_icon = "comment"
	extended_desc = "This program allows communication over the Sinesias Network."
	size = 2
	processing_size = 0
	requires_ntnet = TRUE
	requires_ntnet_feature = NTNET_COMMUNICATION
	network_destination = "ship relay server"
	ui_header = "ntnrc_idle.gif"
	available_on_ntnet = TRUE
	nanomodule_path = /datum/nano_module/program/computer_chatclient
	var/datum/console_prompt/relay_operator
	var/weakref/relay_badge
	var/username
	var/datum/ntnet_conversation/channel = null
	/// Channel operator mode
	var/operator_mode = FALSE
	/// Administrator mode (invisible to other users + bypasses passwords)
	var/netadmin_mode = FALSE
	/// Mutes notifications
	var/muted = FALSE
	usage_flags = PROGRAM_ALL

/datum/computer_file/program/chatclient/New()
	username = "DefaultUser[rand(100, 999)]"

/datum/computer_file/program/chatclient/Topic(href, href_list)
	if(..())
		return TOPIC_HANDLED
	if(!owns_relay(usr))
		return TOPIC_HANDLED
	if(can_intercept_ship(usr))
		var/datum/nano_module/program/computer_chatclient/viewer = NM
		if(viewer && href_list["PRG_intercept"])
			viewer.intercept_channel = text2num(href_list["PRG_intercept"])
		return TOPIC_HANDLED
	check_admin(usr)
	var/datum/console_prompt/prompt = new(NM, usr)
	var/datum/ntnet_conversation/original = channel

	if(href_list["PRG_speak"])
		. = TOPIC_HANDLED
		if(!channel)
			return TOPIC_HANDLED
		var/mob/living/user = usr
		var/message = sanitize(input(user, "Enter message or leave blank to cancel: "), 512)
		if(!can_resume(user, prompt, original))
			return TOPIC_HANDLED
		if(!message || !channel)
			return
		channel.add_message(message, username)
		ntnrc_alert("[username] sent a ship relay message.")

	if(href_list["PRG_joinchannel"])
		. = TOPIC_HANDLED
		var/datum/ntnet_conversation/C
		for(var/datum/ntnet_conversation/chan in ntnet_global.chat_channels)
			if(chan.id == text2num(href_list["PRG_joinchannel"]))
				C = chan
				break

		if(!C || !(C.source_z in relay_levels()))
			return TOPIC_HANDLED

		if(netadmin_mode)
			channel?.remove_client(src)
			channel = C		// Bypasses normal leave/join and passwords. Technically makes the user invisible to others.
			return TOPIC_HANDLED

		if(C.password)
			var/mob/living/user = usr
			var/password = sanitize(input(user,"Access Denied. Enter password:"))
			if(!can_resume(user, prompt, original))
				return TOPIC_HANDLED
			if(!QDELETED(C) && (C in ntnet_global.chat_channels) && (C.source_z in relay_levels()) && password && password == C.password)
				C.add_client(src)
				channel = C
				ntnrc_alert("A user has joined your channel.")
			return TOPIC_HANDLED
		C.add_client(src)
		channel = C
		ntnrc_alert("A user has joined your channel.")
	if(href_list["PRG_leavechannel"])
		. = TOPIC_HANDLED
		if(channel)
			channel.remove_client(src)
			ntnrc_alert("A user has left your channel.")
		channel = null
	if(href_list["PRG_newchannel"])
		. = TOPIC_HANDLED
		var/mob/living/user = usr
		var/channel_title = sanitizeSafe(input(user,"Enter channel name or leave blank to cancel:"), 64)
		if(!can_resume(user, prompt, original))
			return TOPIC_HANDLED
		if(!channel_title)
			return
		var/turf/turf = get_turf(computer.get_physical_host())
		var/datum/ntnet_conversation/conversation = new/datum/ntnet_conversation(GLOB.using_map.vox_group ? GLOB.using_map.station_levels[1] : turf.z)
		conversation.add_client(src)
		conversation.operator = src
		channel = conversation
		conversation.title = channel_title
	if(href_list["PRG_toggleadmin"])
		. = TOPIC_HANDLED
		if(netadmin_mode)
			netadmin_mode = FALSE
			if(channel)
				channel.remove_client(src) // We shouldn't be in channel's user list, but just in case...
				channel = null
			return TOPIC_HANDLED
		var/mob/living/user = usr
		if(can_run(usr, TRUE, access_network_admin))
			if(channel)
				var/response = alert(user, "Really engage admin-mode? You will be disconnected from your current channel!", "Ship relay administration", "Compliance", "No")
				if(!can_resume(user, prompt, original))
					return TOPIC_HANDLED
				if(response == "Compliance")
					if(channel)
						channel.remove_client(src)
						ntnrc_alert("A user has left your channel.")
						channel = null
				else
					return
			netadmin_mode = can_run(user, FALSE, access_network_admin)
	if(href_list["PRG_changename"])
		. = TOPIC_HANDLED
		var/mob/living/user = usr
		var/newname = sanitize(input(user,"Enter new nickname or leave blank to cancel:"), 20)
		if(!can_resume(user, prompt, original))
			return TOPIC_HANDLED
		if(!newname)
			return
		if(channel)
			channel.add_status_message("[username] is now known as [newname].")
		username = newname

	if (href_list["PRG_mutenotif"])
		. = TOPIC_HANDLED
		muted = !muted
		if (muted)
			computer.visible_notification(SPAN_NOTICE("Channel notifications have been disabled."))
			return
		computer.visible_notification(SPAN_NOTICE("Channel notifications have been enabled."))

	if(href_list["PRG_savelog"])
		. = TOPIC_HANDLED
		if(!channel)
			return
		var/mob/living/user = usr
		var/filename = input(user,"Enter desired logfile name (.LOG) or leave blank to cancel:")
		if(!can_resume(user, prompt, original))
			return TOPIC_HANDLED
		if(!filename || !channel)
			return

		var/content = "\[b\]Logfile dump from ship relay channel [channel.title]\[/b\]\[BR\]"
		for(var/logstring in channel.messages)
			content += "[logstring]\[BR\]"
		content += "\[b\]Logfile dump completed.\[/b\]"

		if(!computer.create_data_file(filename, content, /datum/computer_file/data/logfile))
			computer.show_error(user, "I/O Error - Check hard drive and free space.")
	if(href_list["PRG_renamechannel"])
		. = TOPIC_HANDLED
		if(!channel || (channel.operator != src && !netadmin_mode))
			return
		var/mob/living/user = usr
		var/newname = sanitize(input(user, "Enter new channel name or leave blank to cancel:"), 64)
		if(!can_resume(user, prompt, original))
			return TOPIC_HANDLED
		if(!newname || !channel || (channel.operator != src && !netadmin_mode))
			return
		channel.add_status_message("Channel renamed from [channel.title] to [newname] by operator.")
		channel.title = newname
	if(href_list["PRG_deletechannel"])
		. = TOPIC_HANDLED
		if(channel && ((channel.operator == src) || netadmin_mode))
			if(ntnet_global)
				ntnet_global.chat_channels.Remove(channel)
			qdel(channel)
			channel = null
	if(href_list["PRG_setpassword"])
		. = TOPIC_HANDLED
		if(!channel || ((channel.operator != src) && !netadmin_mode))
			return

		var/mob/living/user = usr
		var/newpassword = sanitize(input(user, "Enter new password for this channel. Leave blank to cancel, enter 'nopassword' to remove password completely:"))
		if(!can_resume(user, prompt, original))
			return TOPIC_HANDLED
		if(!channel || !newpassword || ((channel.operator != src) && !netadmin_mode))
			return

		if(newpassword == "nopassword")
			channel.password = ""
		else
			channel.password = newpassword

/datum/computer_file/program/chatclient/proc/owns_relay(mob/user)
	if(!relay_operator || !user?.client || relay_operator.user != user || user.client != relay_operator.operator_client || user.mind != relay_operator.operator_mind)
		return FALSE
	if(relay_badge && (!relay_badge.resolve() || relay_badge.resolve() != slate_identity(user, computer.get_physical_host())))
		return FALSE
	if(istype(computer.holder, /obj/item/modular_computer/pda))
		return get_holder_of_type(computer.get_physical_host(), /mob/living) == user
	return relay_operator.valid()

/datum/computer_file/program/chatclient/proc/leave_relay()
	channel?.remove_client(src)
	channel = null
	relay_operator = null
	relay_badge = null
	netadmin_mode = FALSE
	operator_mode = FALSE
	muted = FALSE
	username = "DefaultUser[rand(100, 999)]"
	ui_header = "ntnrc_idle.gif"
	var/datum/nano_module/program/computer_chatclient/viewer = NM
	if(viewer)
		viewer.intercept_channel = null

/datum/computer_file/program/chatclient/proc/can_resume(mob/user, datum/console_prompt/prompt, datum/ntnet_conversation/original)
	if(!prompt.valid() || !owns_relay(user) || channel != original || (original && QDELETED(original)) || can_intercept_ship(user))
		return FALSE
	check_admin(user)
	return TRUE

/datum/computer_file/program/chatclient/proc/check_admin(mob/user)
	if(netadmin_mode && !can_run(user, FALSE, access_network_admin))
		netadmin_mode = FALSE
		channel = null

/datum/computer_file/program/chatclient/proc/relay_levels()
	return GLOB.using_map.vox_group ? GLOB.using_map.station_levels : GetConnectedZlevels(get_z(computer.get_physical_host()))

/datum/computer_file/program/chatclient/process_tick()
	..()
	if(relay_operator && (!owns_relay(relay_operator.user) || !ship_access(relay_operator.user, computer)))
		leave_relay()
		return
	if (channel && !(channel.source_z in relay_levels()))
		channel.remove_client(src)
		ntnrc_alert("A user has left your channel.")
		channel = null

/datum/computer_file/program/chatclient/on_shutdown(forced = FALSE)
	leave_relay()
	..(forced)

/datum/computer_file/program/chatclient/proc/ntnrc_alert(message)
	if(!channel)
		return
	for (var/datum/computer_file/program/chatclient/client in channel.clients)
		if(client == src || client.muted || !client.computer)
			continue
		if(GLOB.using_map.vox_group)
			var/mob/living/owner = get_holder_of_type(client.computer.get_physical_host(), /mob/living)
			if(!owner || !client.owns_relay(owner) || can_intercept_ship(owner) || !client.ship_access(owner, client.computer))
				continue
		client.ui_header = "ntnrc_new.gif"
		client.computer.visible_notification(SPAN_NOTICE(message))
		client.computer.audible_notification("sound/machines/ping.ogg")

/datum/nano_module/program/computer_chatclient
	var/intercept_channel
	name = "Sinesias Network Relay Chat Client"

/datum/nano_module/program/computer_chatclient/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null, force_open = 1, datum/topic_state/state = GLOB.default_state)
	if(!ship_session(user, ui))
		return
	if(!ntnet_global || !ntnet_global.chat_channels)
		return

	var/list/data = list()
	if(program)
		data = program.get_header_data()

	var/datum/computer_file/program/chatclient/C = program
	if(!istype(C))
		return

	if(C.relay_operator && !C.owns_relay(C.relay_operator.user))
		C.leave_relay()
	if(C.relay_operator && !C.owns_relay(user))
		if(ui)
			ui.close()
		else
			to_chat(user, SPAN_NOTICE("The relay is in use."))
		return
	if(!C.relay_operator)
		if(istype(C.computer.holder, /obj/item/modular_computer/pda) && get_holder_of_type(C.computer.get_physical_host(), /mob/living) != user)
			return
		C.relay_operator = new(src, user, state)
		var/obj/item/card/id/badge = slate_identity(user, nano_host())
		C.relay_badge = badge ? weakref(badge) : null
	C.ui_header = "ntnrc_idle.gif"
	C.check_admin(user)
	data["adminmode"] = C.netadmin_mode && !can_intercept_ship(user)
	if(can_intercept_ship(user))
		data["intercept"] = TRUE
		var/list/traffic = list()
		var/list/levels = C.relay_levels()
		for(var/datum/ntnet_conversation/conv in ntnet_global.chat_channels)
			if(conv.password || !(conv.source_z in levels))
				continue
			traffic.Add(list(list("title" = conv.title, "id" = conv.id)))
			if(conv.id == intercept_channel)
				data["traffic_log"] = jointext(conv.open_messages, "<br>")
		data["traffic"] = traffic
	else if(C.channel)
		data["title"] = C.channel.title
		var/list/messages[0]
		for(var/M in C.channel.messages)
			messages.Add(list(list(
				"msg" = M
			)))
		data["messages"] = messages
		var/list/clients[0]
		for(var/datum/computer_file/program/chatclient/cl in C.channel.clients)
			clients.Add(list(list(
				"name" = cl.username
			)))
		data["clients"] = clients
		C.operator_mode = (C.channel.operator == C) ? TRUE : FALSE
		data["is_operator"] = C.operator_mode || C.netadmin_mode

	else // Channel selection screen
		var/list/all_channels[0]
		var/list/connected_zs = C.relay_levels()
		for(var/datum/ntnet_conversation/conv in ntnet_global.chat_channels)
			if(conv && conv.title && (conv.source_z in connected_zs))
				all_channels.Add(list(list(
					"chan" = conv.title,
					"id" = conv.id
				)))
		data["all_channels"] = all_channels

	ui = SSnano.try_update_ui(user, src, ui_key, ui, data, force_open)
	if (!ui)
		ui = new(user, src, ui_key, "ntnet_chat.tmpl", "Sinesias Network Relay Chat Client", 575, 700, state = state)
		ui.auto_update_layout = 1
		ui.set_initial_data(data)
		ui.open()
		ui.set_auto_update(1)
		C.relay_operator.window = weakref(ui)
