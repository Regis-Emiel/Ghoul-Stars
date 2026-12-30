/******************** Requests Console ********************/
/** Originally written by errorage, updated by: Carn, needs more work though. I just added some security fixes */

//Request Console Department Types
#define RC_ASSIST 1		//Request Assistance
#define RC_SUPPLY 2		//Request Supplies
#define RC_INFO   4		//Relay Info

//Request Console Screens
#define RCS_MAINMENU 0	// Main menu
#define RCS_RQASSIST 1	// Request supplies
#define RCS_RQSUPPLY 2	// Request assistance
#define RCS_SENDINFO 3	// Relay information
#define RCS_SENTPASS 4	// Message sent successfully
#define RCS_SENTFAIL 5	// Message sent unsuccessfully
#define RCS_VIEWMSGS 6	// View messages
#define RCS_MESSAUTH 7	// Authentication before sending
#define RCS_ANNOUNCE 8	// Send announcement

var/global/req_console_assistance = list()
var/global/req_console_supplies = list()
var/global/req_console_information = list()
var/global/list/obj/machinery/requests_console/allConsoles = list()

/obj/machinery/requests_console
	name = "requests console"
	desc = "A console intended to send requests to different departments."
	anchored = TRUE
	icon = 'icons/obj/machines/terminals.dmi'
	icon_state = "req_comp0"
	var/department = "Unknown" //The list of all departments on the station (Determined from this variable on each unit) Set this to the same thing if you want several consoles in one department
	var/list/message_log = list() //List of all messages
	var/departmentType = 0 		//Bitflag. Zero is reply-only. Map currently uses raw numbers instead of defines.
	var/newmessagepriority = 0
		// 0 = no new message
		// 1 = normal priority
		// 2 = high priority
	var/screen = RCS_MAINMENU
	var/silent = 0 // set to 1 for it not to beep all the time
//	var/hackState = 0
		// 0 = not hacked
		// 1 = hacked
	var/announcementConsole = 0
		// 0 = This console cannot be used to send department announcements
		// 1 = This console can send department announcementsf
	var/open = 0 // 1 if open
	var/datum/console_prompt/announcement_session
	var/weakref/announcement_id
	var/msgVerified = "" //Will contain the name of the person who varified it
	var/msgStamped = "" //If a message is stamped, this will contain the stamp name
	var/message = "";
	var/recipient = ""; //the department which will be receiving the message
	var/priority = -1 ; //Priority of the message being sent
	light_range = 0
	var/datum/announcement/announcement = new

/obj/machinery/requests_console/on_update_icon()
	if(!is_powered())
		if(icon_state != "req_comp_off")
			icon_state = "req_comp_off"
	else
		if(icon_state == "req_comp_off")
			icon_state = "req_comp[newmessagepriority]"

/obj/machinery/requests_console/New()
	..()

	announcement.title = "[department] announcement"
	announcement.newscast = 1

	name = "[department] requests console"
	allConsoles += src
	if (departmentType & RC_ASSIST)
		req_console_assistance |= department
	if (departmentType & RC_SUPPLY)
		req_console_supplies |= department
	if (departmentType & RC_INFO)
		req_console_information |= department

	set_light(1)

/obj/machinery/requests_console/Destroy()
	clear_announcement()
	allConsoles -= src
	var/lastDeptRC = 1
	for (var/obj/machinery/requests_console/Console in allConsoles)
		if (Console.department == department)
			lastDeptRC = 0
			break
	if(lastDeptRC)
		if (departmentType & RC_ASSIST)
			req_console_assistance -= department
		if (departmentType & RC_SUPPLY)
			req_console_supplies -= department
		if (departmentType & RC_INFO)
			req_console_information -= department
	. = ..()

/obj/machinery/requests_console/interface_interact(mob/user)
	ui_interact(user)
	return TRUE

/datum/nanoui/department_requests/close()
	var/obj/machinery/requests_console/console = src_object
	if(console?.announcement_session?.user == user && user)
		console.clear_announcement()
	return ..()

/obj/machinery/requests_console/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null, force_open = 1)
	var/data[0]

	data["department"] = department
	data["screen"] = screen
	data["message_log"] = message_log
	data["newmessagepriority"] = newmessagepriority
	data["silent"] = silent
	data["announcementConsole"] = announcementConsole

	data["assist_dept"] = req_console_assistance
	data["supply_dept"] = req_console_supplies
	data["info_dept"]   = req_console_information

	data["message"] = message
	data["recipient"] = recipient
	data["priortiy"] = priority
	data["msgStamped"] = msgStamped
	data["msgVerified"] = msgVerified
	data["announceAuth"] = !!announcement_card(user)

	ui = SSnano.try_update_ui(user, src, ui_key, ui, data, force_open)
	if (!ui)
		ui = new /datum/nanoui/department_requests(user, src, ui_key, "request_console.tmpl", "[department] Request Console", 520, 410)
		ui.set_initial_data(data)
		ui.open()

/obj/machinery/requests_console/proc/announcement_card(mob/user)
	if(!announcementConsole || screen != RCS_ANNOUNCE || !announcement_session || announcement_session.user != user || !announcement_session.valid())
		return
	var/obj/item/card/id/ID = announcement_id?.resolve()
	if(ID && (user.IsHolding(ID) || user.GetIdCard() == ID) && (access_RC_announce in ID.GetAccess()))
		return ID

/obj/machinery/requests_console/proc/clear_announcement()
	QDEL_NULL(announcement_session)
	announcement_id = null
	announcement.announcer = ""

/obj/machinery/requests_console/OnTopic(mob/user, href_list, state)
	if(reject_bad_text(href_list["write"]))
		var/datum/console_prompt/prompt = new(src, user, state)
		var/previous_screen = screen

		var/new_message = sanitize(input("Write your message:", "Awaiting Input", ""))
		if(!prompt.valid() || screen != previous_screen)
			return TOPIC_HANDLED
		recipient = href_list["write"]
		if(new_message)
			clear_announcement()
			message = new_message
			screen = RCS_MESSAUTH
			switch(href_list["priority"])
				if("1") priority = 1
				if("2")	priority = 2
				else	priority = 0
		else
			reset_message(1)
		return TOPIC_REFRESH

	if(href_list["writeAnnouncement"])
		if(!announcementConsole || screen != RCS_ANNOUNCE)
			return TOPIC_HANDLED
		var/datum/console_prompt/prompt = new(src, user, state)
		var/new_message = sanitize(input("Write your message:", "Awaiting Input", ""))
		if(!prompt.valid() || screen != RCS_ANNOUNCE || !announcementConsole)
			return TOPIC_HANDLED
		if(new_message)
			if(announcement_session?.user != user)
				clear_announcement()
			message = new_message
		else
			reset_message(1)
		return TOPIC_REFRESH

	if(href_list["sendAnnouncement"])
		var/obj/item/card/id/ID = announcement_card(user)
		if(!ID || !length(message))
			to_chat(user, SPAN_WARNING("Enter an announcement and swipe an authorised ID before sending."))
			return TOPIC_REFRESH
		announcement.announcer = ID.assignment ? "[ID.assignment] [ID.registered_name]" : ID.registered_name
		announcement.Announce(message, msg_sanitized = 1)
		reset_message(1)
		return TOPIC_REFRESH

	if( href_list["department"] && message )
		var/log_msg = message
		screen = RCS_SENTFAIL
		var/obj/machinery/message_server/MS = get_message_server(get_z(src))
		if(MS)
			if(MS.send_rc_message(ckey(href_list["department"]),department,log_msg,msgStamped,msgVerified,priority))
				screen = RCS_SENTPASS
				message_log += "<B>Message sent to [recipient]</B><BR>[message]"
		else
			audible_message("[icon2html(src, viewers(get_turf(src)))] *The Requests Console beeps: 'NOTICE: No server detected!'",,4)
		return TOPIC_REFRESH

	//Handle screen switching
	if(href_list["setScreen"])
		var/tempScreen = text2num(href_list["setScreen"])
		if(tempScreen != screen)
			clear_announcement()
		if(tempScreen == RCS_ANNOUNCE && !announcementConsole)
			return
		if(tempScreen == RCS_VIEWMSGS)
			for (var/obj/machinery/requests_console/Console in allConsoles)
				if (Console.department == department)
					Console.newmessagepriority = 0
					Console.icon_state = "req_comp0"
					Console.set_light(1)
		if(tempScreen == RCS_MAINMENU)
			reset_message()
		screen = tempScreen
		return TOPIC_REFRESH

	//Handle silencing the console
	if(href_list["toggleSilent"])
		silent = !silent
		return TOPIC_REFRESH

/obj/machinery/requests_console/use_tool(obj/item/O, mob/living/user, list/click_params)
	if (isid(O))
		if(inoperable() || GET_FLAGS(stat, MACHINE_STAT_MAINT)) return FALSE
		if(screen == RCS_MESSAUTH)
			var/obj/item/card/id/T = O
			msgVerified = SPAN_COLOR("green", "<b>Verified by [T.registered_name] ([T.assignment])</b>")
			SSnano.update_uis(src)
		if(screen == RCS_ANNOUNCE && announcementConsole)
			var/obj/item/card/id/ID = O
			clear_announcement()
			if(access_RC_announce in ID.GetAccess())
				announcement_session = new(src, user)
				announcement_id = weakref(ID)
			else
				reset_message()
				to_chat(user, SPAN_WARNING("You are not authorized to send announcements."))
			SSnano.update_uis(src)
		return TRUE

	if (istype(O, /obj/item/stamp))
		if(inoperable() || GET_FLAGS(stat, MACHINE_STAT_MAINT)) return FALSE
		if(screen == RCS_MESSAUTH)
			var/obj/item/stamp/T = O
			msgStamped = SPAN_COLOR("blue", "<b>Stamped with the [T.name]</b>")
			SSnano.update_uis(src)
		return TRUE

	return ..()

/obj/machinery/requests_console/proc/reset_message(mainmenu = 0)
	message = ""
	recipient = ""
	priority = 0
	msgVerified = ""
	msgStamped = ""
	clear_announcement()
	if(mainmenu)
		screen = RCS_MAINMENU
