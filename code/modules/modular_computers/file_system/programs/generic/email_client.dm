/datum/computer_file/program/email_client
	ship_service = TRUE
	filename = "emailc"
	filedesc = "Correspondence"
	extended_desc = "Send and receive shipboard missives."
	program_icon_state = "generic"
	program_key_state = "generic_key"
	program_menu_icon = "mail-closed"
	size = 1
	processing_size = 0 //It's the only way to ensure people actually have it on.
	requires_ntnet = TRUE
	requires_ntnet_feature = NTNET_COMMUNICATION
	available_on_ntnet = TRUE
	var/stored_login = ""
	var/stored_password = ""
	usage_flags = PROGRAM_ALL|PROGRAM_NO_KILL
	category = PROG_OFFICE

	nanomodule_path = /datum/nano_module/email_client

/datum/computer_file/program/email_client/on_shutdown()
	// Persistency. Unless you log out, or unless your password changes, this will pre-fill the login data when restarting the program
	if(NM)
		var/datum/nano_module/email_client/NME = NM
		if(NME.current_account && !GLOB.using_map.vox_group)
			stored_login = NME.stored_login
			stored_password = NME.stored_password
			NME.log_out()
		else
			stored_login = ""
			stored_password = ""
	. = ..()

/datum/computer_file/program/email_client/on_startup()
	. = ..()
	if(NM)
		var/datum/nano_module/email_client/NME = NM
		NME.stored_login = stored_login
		NME.stored_password = stored_password
		NME.log_in()
		NME.error = ""
		NME.check_for_new_messages()

/datum/computer_file/program/email_client/proc/new_mail_notify(notification_sound)
	computer.visible_notification(notification_sound)
	computer.audible_notification("sound/machines/ping.ogg")

/datum/computer_file/program/email_client/event_networkfailure(background)
	// Leave the draft and any partial transfer in memory while the same owner is out of range.
	var/datum/nano_module/email_client/mail = NM
	mail?.check_owner()
	ui_header = "ntnrc_idle.gif"

/datum/computer_file/program/email_client/process_tick(signal_strength)
	..()
	var/datum/nano_module/email_client/NME = NM
	if(!istype(NME))
		return
	NME.check_owner()
	if(NME.downloading)
		NME.relayed_process(computer.get_ntnet_speed(signal_strength))

	var/check_count = NME.check_for_new_messages()
	if(check_count)
		if(check_count == 2 && !NME.current_account.notification_mute)
			new_mail_notify(NME.current_account.notification_sound)
		ui_header = "ntnrc_new.gif"
	else
		ui_header = "ntnrc_idle.gif"

/datum/nano_module/email_client
	name = "Correspondence"
	var/stored_login = ""
	var/stored_password = ""
	var/error = ""

	var/msg_title = ""
	var/msg_body = ""
	var/msg_recipient = ""
	var/datum/computer_file/msg_attachment = null
	var/folder = "Inbox"
	var/addressbook = FALSE
	var/new_message = FALSE

	var/last_delivery = 0
	var/weakref/mail_owner
	var/weakref/mail_badge
	var/weakref/mail_mind
	var/weakref/entered_for

	var/datum/computer_file/downloading = null
	var/download_progress = 0
	var/download_speed = 0

	var/datum/computer_file/data/email_account/current_account = null
	var/datum/computer_file/data/email_message/current_message = null

/datum/nano_module/email_client/proc/get_ntos()
	var/datum/extension/interactive/ntos/os = get_extension(nano_host(), /datum/extension/interactive/ntos)
	if(!istype(os))
		error = "Error accessing system. Are you using a functional and compatible cogitator?"
		return
	return os

/datum/nano_module/email_client/proc/mail_received(datum/computer_file/data/email_message/received_message)
	var/mob/living/L = get_holder_of_type(host, /mob/living)
	if(L && valid_mail_session(L) && (!GLOB.using_map.vox_group || issilicon(L) || get_ntos()?.ship_signal(NTNET_COMMUNICATION)))
		var/msg = "[SPAN_NOTICE("New mail received from [received_message.source]:")] <b>Subject:</b> [received_message.title]"
		to_chat(L, msg)

/datum/nano_module/email_client/Destroy()
	log_out()
	. = ..()

/datum/nano_module/email_client/proc/check_owner()
	if(!current_account)
		return
	var/mob/living/owner = get_holder_of_type(nano_host(), /mob/living)
	if(owner && !valid_mail_session(owner))
		log_out()
	else if(!owner && GLOB.using_map.vox_group && istype(nano_host(), /obj/item/modular_computer/pda))
		log_out()

/datum/nano_module/email_client/proc/valid_mail_session(mob/user)
	if(!current_account || current_account.suspended)
		return FALSE
	if(mail_owner && (!user || mail_owner.resolve() != user || mail_mind?.resolve() != user.mind))
		return FALSE
	if(!GLOB.using_map.vox_group || issilicon(user))
		return TRUE
	if(istype(nano_host(), /obj/item/modular_computer/pda) && get_holder_of_type(nano_host(), /mob/living) != user)
		return FALSE
	var/obj/item/card/id/badge = slate_identity(user, nano_host())
	return badge && mail_badge?.resolve() == badge && (badge.ship_credential || !current_account.crew_account) && badge.associated_email_login?["login"] == current_account.login && badge.associated_email_login?["password"] == current_account.password && stored_password == current_account.password

/datum/nano_module/email_client/proc/directory_access(mob/user)
	return !GLOB.using_map.vox_group || issilicon(user) || (current_account?.crew_account && valid_mail_session(user)) || can_intercept_ship(user)

/datum/nano_module/email_client/proc/log_in(mob/user)
	var/atom/movable/A = nano_host()
	if(!user)
		user = get_holder_of_type(A, /mob/living)
	var/obj/item/card/id/id = slate_identity(user, A)
	var/list/id_login = id?.associated_email_login
	var/needs_card = GLOB.using_map.vox_group && !issilicon(user)
	if(needs_card && istype(A, /obj/item/modular_computer/pda) && get_holder_of_type(A, /mob/living) != user)
		error = "Hold the data-slate to open your correspondence."
		return FALSE
	var/login = id_login?["login"]
	if(!needs_card && !login)
		login = stored_login
	var/datum/computer_file/data/email_account/target
	if(login)
		target = ntnet_global.find_email_by_name(login)
	if(!target?.can_login || (needs_card && target.crew_account && !id?.ship_credential))
		target = null
	if(!target)
		error = "Invalid Login"
		return FALSE

	if(target.suspended)
		error = "This account has been suspended. Please contact the local mechanicum for assistance."
		return FALSE

	var/use_pass = id_login?["password"]
	if(stored_login == login && stored_password && (!needs_card || (entered_for?.resolve() == id && use_pass != target.password)))
		use_pass = stored_password
	if(use_pass == target.password)
		if(current_account && current_account != target)
			log_out()
		if(needs_card)
			id.associated_email_login["password"] = use_pass
			mail_badge = weakref(id)
		mail_owner = user ? weakref(user) : null
		mail_mind = user?.mind ? weakref(user.mind) : null
		entered_for = null
		last_delivery = target.inbox_deliveries
		current_account = target
		stored_login = target.login
		stored_password = target.password
		current_account.connected_clients |= src
		return TRUE
	else
		error = "Invalid access cipher."
		return FALSE

/// Returns 0 if no new messages were received, 1 if there is an unread message but notification has already been sent, and 2 if there is a new message that appeared in this tick (and therefore notification should be sent by the program).
/datum/nano_module/email_client/proc/check_for_new_messages()
	if(!current_account)
		return 0
	var/arrived = current_account.inbox_deliveries > last_delivery
	last_delivery = current_account.inbox_deliveries
	if(!length(current_account.unread))
		return 0
	return arrived ? 2 : 1

/datum/nano_module/email_client/proc/log_out()
	if(current_account)
		current_account.connected_clients -= src
	current_account = null
	addressbook = FALSE
	clear_message()
	stored_login = ""
	stored_password = ""
	downloading = null
	download_progress = 0
	last_delivery = 0
	mail_owner = null
	mail_mind = null
	mail_badge = null
	entered_for = null
	folder = "Inbox"
	error = ""

/datum/nano_module/email_client/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null, force_open = 1, datum/topic_state/state = GLOB.default_state)
	if(!ship_session(user, ui))
		return
	var/list/data = host.initial_data()

	if(current_account && !valid_mail_session(user))
		log_out()
		error = "Session ended. Check your ID and access cipher."
	data["directory"] = directory_access(user)
	if(!data["directory"])
		addressbook = FALSE

	if(error)
		data["error"] = error
	else if(downloading)
		data["downloading"] = TRUE
		data["down_filename"] = "[downloading.filename].[downloading.filetype]"
		data["down_progress"] = download_progress
		data["down_size"] = downloading.size
		data["down_speed"] = download_speed

	else if(istype(current_account))
		data["current_account"] = current_account.login
		data["notification_mute"] = current_account.notification_mute
		if(addressbook)
			var/list/all_accounts = list()
			for(var/datum/computer_file/data/email_account/account in ntnet_global.email_accounts)
				if(!account.can_login || (GLOB.using_map.vox_group && !account.crew_account))
					continue
				all_accounts.Add(list(list(
					"name" = account.fullname,
					"job" = account.assignment,
					"login" = account.login
				)))
			data["addressbook"] = TRUE
			data["accounts"] = all_accounts
		else if(new_message)
			data["new_message"] = TRUE
			data["msg_title"] = msg_title
			data["msg_body"] = digitalPencode2html(msg_body)
			data["msg_recipient"] = msg_recipient
			if(msg_attachment)
				data["msg_hasattachment"] = TRUE
				data["msg_attachment_filename"] = "[msg_attachment.filename].[msg_attachment.filetype]"
				data["msg_attachment_size"] = msg_attachment.size
		else if (current_message)
			data["cur_title"] = current_message.title
			data["cur_body"] = digitalPencode2html(current_message.stored_data)
			data["cur_timestamp"] = current_message.timestamp
			data["cur_source"] = current_message.source
			data["cur_uid"] = current_message.uid
			if(istype(current_message.attachment))
				data["cur_hasattachment"] = TRUE
				data["cur_attachment_filename"] = "[current_message.attachment.filename].[current_message.attachment.filetype]"
				data["cur_attachment_size"] = current_message.attachment.size
		else
			data["label_inbox"] = "Received ([length(current_account.inbox)], [length(current_account.unread)] unread)"
			data["label_outbox"] = "Dispatched ([length(current_account.outbox)])"
			data["label_spam"] = "Spam ([length(current_account.spam)])"
			data["label_deleted"] = "Deleted ([length(current_account.deleted)])"
			var/list/message_source = folder_messages()

			if(message_source)
				data["folder"] = folder
				var/list/all_messages = list()
				for(var/datum/computer_file/data/email_message/message in message_source)
					all_messages.Add(list(list(
						"title" = message.title,
						"source" = message.source,
						"timestamp" = message.timestamp,
						"unread" = (message in current_account.unread),
					"uid" = message.uid
					)))
				data["messages"] = all_messages
				data["messagecount"] = length(all_messages)
	else
		var/obj/item/card/id/badge = slate_identity(user, nano_host())
		data["card_login"] = GLOB.using_map.vox_group && !issilicon(user)
		data["stored_login"] = data["card_login"] ? badge?.associated_email_login?["login"] : stored_login
		data["stored_password"] = stars(stored_password, 0)

	ui = SSnano.try_update_ui(user, src, ui_key, ui, data, force_open)
	if (!ui)
		ui = new(user, src, ui_key, "email_client.tmpl", "Correspondence", 600, 450, state = state)
		if(host?.update_layout())
			ui.auto_update_layout = 1
		ui.set_auto_update(1)
		ui.set_initial_data(data)
		ui.open()

/datum/nano_module/email_client/proc/folder_messages()
	switch(folder)
		if("Inbox")
			return current_account.inbox
		if("Sent")
			return current_account.outbox
		if("Spam")
			return current_account.spam
		if("Deleted")
			return current_account.deleted

/datum/nano_module/email_client/proc/find_message_by_fuid(fuid)
	if(!istype(current_account))
		return

	// href_list works with strings, so this makes it a bit easier for us
	if(istext(fuid))
		fuid = text2num(fuid)

	for(var/datum/computer_file/data/email_message/message in folder_messages())
		if(message.uid == fuid)
			return message

/datum/nano_module/email_client/proc/clear_message()
	new_message = FALSE
	msg_title = ""
	msg_body = ""
	msg_recipient = ""
	msg_attachment = null
	current_message = null

/datum/nano_module/email_client/proc/relayed_process(netspeed)
	download_speed = netspeed
	if(!downloading)
		return
	download_progress = min(download_progress + netspeed, downloading.size)
	if(download_progress >= downloading.size)
		var/datum/extension/interactive/ntos/os = get_ntos()
		if(!os)
			downloading = null
			download_progress = 0
			return

		if(!os.create_file(downloading))
			error = "Internal I/O error when writing file, the hard drive may be full."
		else
			error = "File successfully downloaded to local device."

		downloading = null
		download_progress = 0
	return

/datum/nano_module/email_client/Topic(href, href_list)
	if(..())
		return TOPIC_HANDLED
	var/mob/living/user = usr
	var/datum/computer_file/data/email_account/session = current_account

	if(current_account && !valid_mail_session(user))
		log_out()
		return TOPIC_HANDLED
	if(href_list["open"])
		ui_interact(user)

	var/datum/console_prompt/prompt = new(src, user)
	if(href_list["login"])
		log_in(user)
		return TOPIC_HANDLED

	if(href_list["logout"])
		log_out()
		return TOPIC_HANDLED

	if(href_list["reset"])
		error = ""
		return TOPIC_HANDLED

	if(!current_account && !href_list["edit_login"] && !href_list["edit_password"])
		return TOPIC_HANDLED

	if(href_list["new_message"])
		new_message = TRUE
		return TOPIC_HANDLED

	if(href_list["cancel"])
		if(addressbook)
			addressbook = FALSE
		else
			clear_message()
		return TOPIC_HANDLED

	if(href_list["addressbook"])
		addressbook = directory_access(user)
		return TOPIC_HANDLED

	if(href_list["set_recipient"])
		msg_recipient = sanitize(href_list["set_recipient"])
		addressbook = FALSE
		return TOPIC_HANDLED

	if(href_list["edit_title"])
		var/newtitle = sanitize(input(user,"Enter title for your message:", "Message title", msg_title), 100)
		if(!prompt.valid() || session != current_account || !ship_session(user) || !valid_mail_session(user))
			return TOPIC_HANDLED
		if(newtitle)
			msg_title = newtitle
		return TOPIC_HANDLED

	// This uses similar editing mechanism as the FileManager program, therefore it supports various paper tags and remembers formatting.
	if(href_list["edit_body"])
		var/oldtext = html_decode(msg_body)
		oldtext = replacetext(oldtext, "\[br\]", "\n")

		var/newtext = sanitize(replacetext(input(usr, "Enter your message. You may use most tags from paper formatting", "Message Editor", oldtext) as message|null, "\n", "\[br\]"), 20000)
		if(!prompt.valid() || session != current_account || !ship_session(user) || !valid_mail_session(user))
			return TOPIC_HANDLED
		if(newtext)
			msg_body = newtext
		return TOPIC_HANDLED

	if(href_list["edit_recipient"])
		var/newrecipient = sanitize(input(user,"Enter the recipient's cogitator address.", "Recipient", msg_recipient), 100)
		if(!prompt.valid() || session != current_account || !ship_session(user) || !valid_mail_session(user))
			return TOPIC_HANDLED
		if(newrecipient)
			msg_recipient = newrecipient
			addressbook = FALSE
		return TOPIC_HANDLED

	if(href_list["close_addressbook"])
		addressbook = FALSE
		return TOPIC_HANDLED

	if(href_list["edit_login"] && (!GLOB.using_map.vox_group || issilicon(user)))
		var/newlogin = sanitize(input(user,"Enter login", "Login", stored_login), 100)
		if(newlogin && !current_account && prompt.valid())
			stored_login = newlogin
		return TOPIC_HANDLED

	if(href_list["edit_password"])
		var/obj/item/card/id/original_id = slate_identity(user, nano_host())
		var/newpass = sanitize(input(user,"Enter your access cipher.", "Access Cipher"), 100)
		if(newpass && !current_account && prompt.valid() && original_id == slate_identity(user, nano_host()))
			if(GLOB.using_map.vox_group && !issilicon(user))
				var/obj/item/card/id/badge = slate_identity(user, nano_host())
				if(!badge)
					return TOPIC_HANDLED
				entered_for = weakref(badge)
				stored_login = badge.associated_email_login?["login"]
			stored_password = newpass
		return TOPIC_HANDLED

	if(href_list["delete"])
		if(!istype(current_account))
			return TOPIC_HANDLED
		var/datum/computer_file/data/email_message/M = find_message_by_fuid(href_list["delete"])
		if(!istype(M))
			return TOPIC_HANDLED
		current_account.unread -= M
		if(folder == "Deleted")
			current_account.deleted.Remove(M)
			qdel(M)
		else
			current_account.deleted.Add(M)
			current_account.inbox.Remove(M)
			current_account.outbox.Remove(M)
			current_account.spam.Remove(M)
		if(current_message == M)
			current_message = null
		return TOPIC_HANDLED

	if(href_list["send"])
		if(!current_account)
			return TOPIC_HANDLED
		if((msg_body == "") || (msg_recipient == ""))
			error = "Error sending mail: Message body is empty!"
			return TOPIC_HANDLED
		if(!length(msg_title))
			msg_title = "No subject"

		var/datum/computer_file/data/email_message/message = new()
		message.title = msg_title
		message.stored_data = msg_body
		message.source = current_account.login
		message.attachment = msg_attachment
		if(!valid_mail_session(user) || !current_account.send_mail(msg_recipient, message))
			error = "Unknown cogitator address."
			return TOPIC_HANDLED
		else
			error = "Missive dispatched."
			clear_message()
			return TOPIC_HANDLED

	if(href_list["set_folder"])
		if(href_list["set_folder"] in list("Inbox", "Sent", "Spam", "Deleted"))
			folder = href_list["set_folder"]
			current_message = null
		return TOPIC_HANDLED

	if(href_list["reply"])
		var/datum/computer_file/data/email_message/M = find_message_by_fuid(href_list["reply"])
		if(!istype(M))
			return TOPIC_HANDLED
		error = null
		current_account.unread -= M
		new_message = TRUE
		msg_recipient = M.source
		msg_title = "Re: [M.title]"
		var/atom/movable/AM = host
		if(istype(AM))
			if(ismob(AM.loc))
				ui_interact(AM.loc)
		return TOPIC_HANDLED

	if(href_list["view"])
		var/datum/computer_file/data/email_message/M = find_message_by_fuid(href_list["view"])
		if(istype(M))
			current_message = M
			current_account.unread -= M
		return TOPIC_HANDLED

	if(href_list["changepassword"])
		var/oldpassword = sanitize(input(user,"Enter your current cipher.", "Change Cipher"), 100)
		if(!oldpassword)
			return TOPIC_HANDLED
		var/newpassword1 = sanitize(input(user,"Enter your new cipher.", "Change Cipher"), 100)
		if(!newpassword1)
			return TOPIC_HANDLED
		var/newpassword2 = sanitize(input(user,"Repeat your new cipher.", "Change Cipher"), 100)
		if(!newpassword2)
			return TOPIC_HANDLED

		if(!istype(current_account))
			error = "Please log in before proceeding."
			return TOPIC_HANDLED

		if(current_account.password != oldpassword)
			error = "Incorrect access cipher."
			return TOPIC_HANDLED

		if(newpassword1 != newpassword2)
			error = "Ciphers do not match."
			return TOPIC_HANDLED

		if(!prompt.valid() || session != current_account || !valid_mail_session(user) || !ship_session(user))
			return TOPIC_HANDLED
		var/obj/item/card/id/badge = slate_identity(user, nano_host())
		if(badge && badge.associated_email_login["login"] == current_account.login)
			badge.associated_email_login["password"] = newpassword1
		current_account.password = newpassword1
		stored_password = newpassword1
		error = "Access cipher changed."
		return TOPIC_HANDLED

	if(href_list["set_notification"])
		var/new_notification = sanitize(input(user, "Enter your desired notification sound:", "Set Notification", current_account.notification_sound) as text|null)
		if(!prompt.valid() || session != current_account || !ship_session(user) || !valid_mail_session(user))
			return TOPIC_HANDLED
		if(new_notification && current_account)
			current_account.notification_sound = new_notification
		return TOPIC_HANDLED

	if(href_list["mute"])
		current_account.notification_mute = !current_account.notification_mute
		return TOPIC_HANDLED

	// The following entries are Modular Cogitator framework only, and therefore won't do anything in other cases (like AI View)

	if(href_list["save"])
		// Fully dependant on modular cogitators here.
		var/datum/extension/interactive/ntos/os = get_ntos()
		if(!os)
			return TOPIC_HANDLED

		var/filename = sanitize(input(user,"Please specify file name:", "Message export"), 100)
		if(!prompt.valid() || session != current_account || !ship_session(user) || !valid_mail_session(user))
			return TOPIC_HANDLED
		if(!filename)
			return TOPIC_HANDLED

		os = get_ntos()
		if(!os)
			return TOPIC_HANDLED

		var/datum/computer_file/data/email_message/M = find_message_by_fuid(href_list["save"])
		var/datum/computer_file/data/mail = istype(M) ? M.export() : null
		if(!istype(mail))
			return TOPIC_HANDLED
		mail.filename = filename

		if(!os.create_file(mail))
			error = "Internal I/O error when writing file, the hard drive may be full."
		else
			error = "Missive exported."
		return TOPIC_HANDLED

	if(href_list["addattachment"])
		var/datum/extension/interactive/ntos/os = get_ntos()
		if(!os)
			return TOPIC_HANDLED

		var/obj/item/stock_parts/computer/hard_drive/disk = os.get_component(PART_HDD)
		var/list/filenames = list()
		for(var/datum/computer_file/CF in os.get_all_files())
			if(!CF.unsendable)
				filenames["[CF.filename].[CF.filetype]"] = CF
		var/picked_file = input(user, "Please pick a file to send as attachment (max 32GQ)") as null|anything in filenames
		if(!picked_file || !prompt.valid() || !new_message || session != current_account || !valid_mail_session(user))
			return TOPIC_HANDLED
		var/datum/computer_file/chosen = filenames[picked_file]
		if(os != get_ntos() || !disk || disk != os.get_component(PART_HDD) || QDELETED(chosen) || chosen.unsendable || !(chosen in os.get_all_files()) || "[chosen.filename].[chosen.filetype]" != picked_file)
			error = "The selected file is no longer available."
			return TOPIC_HANDLED
		msg_attachment = chosen.clone()
		if(!istype(msg_attachment))
			msg_attachment = null
			error = "Unknown error when uploading attachment."
			return TOPIC_HANDLED

		if(msg_attachment.size > 32)
			error = "Error uploading attachment: File exceeds maximal permitted file size of 32GQ."
			msg_attachment = null
		else
			error = "File [msg_attachment.filename].[msg_attachment.filetype] has been successfully uploaded."
		return TOPIC_HANDLED

	if(href_list["downloadattachment"])
		var/datum/extension/interactive/ntos/os = get_ntos()
		if(!os)
			return TOPIC_HANDLED

		if(!current_account || !current_message || !current_message.attachment)
			return TOPIC_HANDLED

		downloading = current_message.attachment.clone()
		download_progress = 0
		return TOPIC_HANDLED

	if(href_list["canceldownload"])
		downloading = null
		download_progress = 0
		return TOPIC_HANDLED

	if(href_list["remove_attachment"])
		msg_attachment = null
		return TOPIC_HANDLED
