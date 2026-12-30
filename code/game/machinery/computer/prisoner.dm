//This file was auto-corrected by findeclaration.exe on 25.5.2012 20:42:31

/obj/machinery/computer/prisoner
	name = "prisoner management console"
	icon_keyboard = "security_key"
	icon_screen = "explosive"
	light_color = "#a91515"
	req_access = list(access_restricted_command)
	machine_name = "prison management console"
	machine_desc = "Prison management consoles display a readout of active tracking and chemical implants, and allows for remote activation of them."
	var/id = 0.0
	var/temp = null
	var/status = 0
	var/timeleft = 60
	var/stop = 0.0
	var/screen = 0 // 0 - No Access Denied, 1 - Access allowed


/obj/machinery/computer/prisoner/attack_ai(mob/user as mob)
	return src.attack_hand(user)

/obj/machinery/computer/prisoner/attack_hand(mob/user as mob)
	if(..())
		return
	user.set_machine(src)
	var/dat
	dat += "<B>Prisoner Implant Manager System</B><BR>"
	if(!screen || !allowed(user))
		dat += "<HR><A href='byond://?src=\ref[src];lock=1'>Unlock Console</A>"
	else if(screen == 1)
		dat += "<HR>Chemical Implants<BR>"
		for(var/obj/item/implant/chem/C in world)
			if(!eligible_implant(C) || !C.reagents || C.malfunction)
				continue
			dat += "[C.imp_in.name] | Remaining Units: [C.reagents.total_volume] | Inject: "
			dat += "<A href='byond://?src=\ref[src];inject1=\ref[C]'>([SPAN_COLOR("red", "(1)")])</A>"
			dat += "<A href='byond://?src=\ref[src];inject5=\ref[C]'>([SPAN_COLOR("red", "(5))")]</A>"
			dat += "<A href='byond://?src=\ref[src];inject10=\ref[C]'>([SPAN_COLOR("red", "(10)")])</A><BR>"
			dat += "********************************<BR>"
		dat += "<HR>Tracking Implants<BR>"
		for(var/obj/item/implant/tracking/T in world)
			if(!eligible_implant(T))
				continue
			var/loc_display = "Space"
			var/mob/living/carbon/M = T.imp_in
			if(!istype(M.loc, /turf/space))
				var/turf/mob_loc = get_turf(M)
				loc_display = mob_loc.loc
			if(T.malfunction)
				loc_display = pick(teleportlocs)
			dat += "ID: [T.id] | Location: [loc_display]<BR>"
			dat += "<A href='byond://?src=\ref[src];warn=\ref[T]'>([SPAN_COLOR("red", "<i>Message Holder</i>")])</A> |<BR>"
			dat += "********************************<BR>"
		dat += "<HR><A href='byond://?src=\ref[src];lock=1'>Lock Console</A>"

	show_browser(user, dat, "window=computer;size=400x500")
	onclose(user, "computer")
	return TRUE


/obj/machinery/computer/prisoner/Process()
	if(!..())
		src.updateDialog()
	return


/obj/machinery/computer/prisoner/proc/eligible_implant(obj/item/implant/I)
	if(!istype(I) || QDELETED(I) || !I.implanted || !iscarbon(I.imp_in) || QDELETED(I.imp_in) || I.loc != I.imp_in)
		return FALSE
	var/turf/site = get_turf(I)
	return site && AreConnectedZLevels(site.z, z)

/obj/machinery/computer/prisoner/proc/can_manage(mob/user)
	return screen && allowed(user) && CanUseTopic(user, DefaultTopicState()) == STATUS_INTERACTIVE

/obj/machinery/computer/prisoner/OnTopic(mob/user, list/href_list, datum/topic_state/state)
	if(!allowed(user))
		return TOPIC_HANDLED
	if(href_list["lock"])
		screen = !screen
		return TOPIC_REFRESH
	if(!can_manage(user))
		return TOPIC_HANDLED
	for(var/amount in list(1, 5, 10))
		if(href_list["inject[amount]"])
			var/obj/item/implant/chem/C = locate(href_list["inject[amount]"])
			if(istype(C) && eligible_implant(C) && !C.malfunction && C.reagents?.total_volume > 0)
				C.activate(amount)
			return TOPIC_REFRESH
	if(href_list["warn"])
		var/obj/item/implant/tracking/I = locate(href_list["warn"])
		if(!istype(I) || !eligible_implant(I))
			return TOPIC_HANDLED
		var/mob/living/carbon/R = I.imp_in
		var/datum/console_prompt/prompt = new(src, user, state)
		var/warning = sanitize(input(user, "Message:", "Enter your message here!", "") as text|null)
		if(warning && prompt.valid() && can_manage(user) && eligible_implant(I) && I.imp_in == R)
			to_chat(R, SPAN_NOTICE("You hear a voice in your head saying: '[warning]'"))
	return TOPIC_REFRESH
