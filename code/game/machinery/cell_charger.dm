/obj/machinery/cell_charger
	name = "heavy-duty cell charger"
	desc = "A much more powerful version of the standard recharger that is specially designed for charging power cells."
	icon = 'icons/obj/machines/power/cell_charger.dmi'
	icon_state = "ccharger0"
	anchored = TRUE
	obj_flags = OBJ_FLAG_CAN_TABLE | OBJ_FLAG_ANCHORABLE
	idle_power_usage = 5
	active_power_usage = 60 KILOWATTS	//This is the power drawn when charging
	power_channel = EQUIP
	var/obj/item/cell/charging = null
	var/chargelevel = -1
	var/obj/item/armour_plug/lead

/obj/machinery/cell_charger/proc/connect_lead(obj/item/armour_plug/P, mob/living/user)
	if(lead || charging || !anchored || inoperable() || user.get_active_hand() != P)
		return
	P.socket = src
	if(!user.unEquip(P, src))
		P.socket = null
		return
	lead = P
	P.connection = P.lead_anchor()
	GLOB.moved_event.register(P.connection, P, TYPE_PROC_REF(/obj/item/armour_plug, check_lead))
	chargelevel = -1
	set_power()
	START_PROCESSING_MACHINE(src, MACHINERY_PROCESS_SELF)

/obj/machinery/cell_charger/proc/finish_lead()
	chargelevel = -1
	set_power()
	STOP_PROCESSING_MACHINE(src, MACHINERY_PROCESS_SELF)

/obj/machinery/cell_charger/Destroy()
	QDEL_NULL(lead)
	return ..()

/obj/machinery/cell_charger/on_update_icon()
	icon_state = "ccharger[(charging || lead) ? 1 : 0]"
	if((charging || lead) && operable())
		var/percent = lead ? 100 * lead.pack.energy / lead.pack.energy_capacity : charging.percent()
		var/newlevel = 	round(percent * 4.0 / 99)
		if(chargelevel != newlevel)
			ClearOverlays()
			AddOverlays(emissive_appearance(icon, "ccharger-o[newlevel]"))
			AddOverlays("ccharger-o[newlevel]")
			chargelevel = newlevel
	else
		ClearOverlays()

/obj/machinery/cell_charger/examine(mob/user, distance)
	. = ..()
	if(distance <= 5)
		if(lead)
			to_chat(user, "An armour battery is connected. Charge: [round(lead.pack.energy)] Wh.")
			return
		to_chat(user, "There's [charging ? "a" : "no"] cell in the charger.")
		if(charging)
			to_chat(user, "Current charge: [charging.charge]")

/obj/machinery/cell_charger/post_anchor_change()
	..()
	set_power()

/obj/machinery/cell_charger/use_tool(obj/item/W, mob/living/user, list/click_params)
	if(MACHINE_IS_BROKEN(src))
		return TRUE

	if(lead && (isWrench(W) || istype(W, /obj/item/cell)))
		to_chat(user, SPAN_WARNING("Unplug the armour battery first."))
		return TRUE
	if(istype(W, /obj/item/cell) && anchored)
		if(charging)
			to_chat(user, SPAN_WARNING("There is already a cell in the charger."))
			return TRUE

		var/area/a = get_area(loc)
		if(a.power_equip == 0) // There's no APC in this area, don't try to cheat power!
			to_chat(user, SPAN_WARNING("The [name] blinks red as you try to insert the cell!"))
			return TRUE
		if(!user.unEquip(W, src))
			return TRUE
		charging = W
		set_power()
		START_PROCESSING_MACHINE(src, MACHINERY_PROCESS_SELF)
		user.visible_message("[user] inserts a cell into the charger.", "You insert a cell into the charger.")
		chargelevel = -1
		queue_icon_update()
		return TRUE

	//Anchoring is handled by obj/use_tool() if OBJ_ANCHORABLE flag is set.
	if (isWrench(W))
		if(charging)
			to_chat(user, SPAN_WARNING("Remove the cell first!"))
			return TRUE

	return ..()

/obj/machinery/cell_charger/physical_attack_hand(mob/user)
	if(lead)
		var/obj/xv25/suit = lead.lead_anchor()
		if(istype(suit) && !suit.has_tau_id(user))
			to_chat(user, SPAN_WARNING("The charging plug requires a Tau ID."))
			return TRUE
		qdel(lead)
		return TRUE
	if(charging)
		user.put_in_hands(charging)
		charging.add_fingerprint(user)
		charging.update_icon()

		charging = null
		user.visible_message("[user] removes the cell from the charger.", "You remove the cell from the charger.")
		chargelevel = -1
		set_power()
		STOP_PROCESSING_MACHINE(src, MACHINERY_PROCESS_SELF)
		return TRUE

/obj/machinery/cell_charger/emp_act(severity)
	if(inoperable())
		return
	if(charging)
		charging.emp_act(severity)
	..(severity)

/obj/machinery/cell_charger/proc/set_power()
	queue_icon_update()
	if(inoperable() || !anchored)
		update_use_power(POWER_USE_OFF)
		return
	if (lead ? lead.pack.energy < lead.pack.energy_capacity : (charging && !charging.fully_charged()))
		update_use_power(POWER_USE_ACTIVE)
	else
		update_use_power(POWER_USE_IDLE)

/obj/machinery/cell_charger/Process()
	. = ..()
	if(lead)
		lead.check_lead()
		if(lead && anchored && operable())
			var/obj/item/storage/backpack/armour_battery/B = lead.pack
			B.energy = min(B.energy_capacity, B.energy + active_power_usage * CELLRATE)
			set_power()
		return 0
	if(!charging)
		return
	. = 0
	charging.give(active_power_usage*CELLRATE)
	set_power()
