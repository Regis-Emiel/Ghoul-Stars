/obj/structure/zygote_trolley
	var/drawer_open = FALSE
	var/list/tray = list()
	var/list/drawer = list()

/obj/structure/zygote_trolley/examine(mob/user)
	. = ..()
	to_chat(user, "The wheels are [anchored ? "locked" : "free"]. Use a wrench to change the brakes. Alt-click to [drawer_open ? "close" : "open"] the drawer.")
	if(length(tray))
		to_chat(user, "On the tray you see [english_list(tray)].")
	if(drawer_open)
		to_chat(user, length(drawer) ? "Inside you see [english_list(drawer)]." : "The drawer is empty.")

/obj/structure/zygote_trolley/AltClick(mob/user)
	if(!user.use_sanity_check(src))
		return
	drawer_open = !drawer_open
	update_icon()

/obj/structure/zygote_trolley/use_tool(obj/item/tool, mob/user, list/click_params)
	if(isWrench(tool))
		anchored = !anchored
		to_chat(user, "You [anchored ? "lock" : "release"] the wheels.")
		return TRUE
	if(user.a_intent == I_HURT || tool.w_class > ITEM_SIZE_NORMAL || istype(tool, /obj/item/storage))
		return ..()
	var/list/slot = drawer_open ? drawer : tray
	if(length(slot) >= (drawer_open ? 6 : 3))
		to_chat(user, "There is no more room.")
		return TRUE
	if(user.unEquip(tool, src) && !QDELETED(tool) && tool.loc == src)
		slot += tool
		update_icon()
	return TRUE

/obj/structure/zygote_trolley/attack_hand(mob/user)
	var/list/slot = drawer_open ? drawer : tray
	if(!length(slot))
		return ..()
	var/obj/item/tool = slot[length(slot)]
	user.put_in_hands(tool)

/obj/structure/zygote_trolley/Exited(atom/movable/gone, atom/new_loc)
	. = ..()
	tray -= gone
	drawer -= gone
	update_icon()

/obj/structure/zygote_trolley/Destroy()
	for(var/obj/item/tool in contents)
		tool.dropInto(loc)
	return ..()

/obj/structure/zygote_trolley/on_update_icon()
	ClearOverlays()
	if(drawer_open)
		AddOverlays("drawer")
	var/i = 0
	for(var/obj/item/tool in tray)
		var/image/part = image(tool.icon, icon_state = tool.icon_state, pixel_x = 8 * (i - 1), pixel_y = 6)
		i++
		part.transform = matrix().Scale(0.45)
		AddOverlays(part)

/obj/item/storage/box/freezer/specimen
	name = "specimen jar"
	desc = "A double-walled glass jar with a handwritten label."
	icon = 'icons/map_project/port/zygote.dmi'
	icon_state = "jar"
	w_class = ITEM_SIZE_NORMAL
	storage_slots = 1
	allow_quick_gather = FALSE
	contents_allowed = list(/obj/item/organ/internal)
	matter = list(MATERIAL_GLASS = 200)

/obj/item/storage/box/freezer/specimen/appendix
	name = "specimen jar (appendix)"
	startswith = list(/obj/item/organ/internal/appendix)

/obj/item/storage/box/freezer/specimen/liver
	name = "specimen jar (liver)"
	startswith = list(/obj/item/organ/internal/liver)

/obj/structure/zygote_fixture/specimens
	name = "specimen cabinet"
	desc = "A narrow glass-fronted cabinet."
	icon_state = "samples"
	pixel_y = 32
	health_max = 20
	health_min_damage = 3
	damage_hitsound = 'sound/effects/Glasshit.ogg'
	var/sample_type = /obj/item/storage/box/freezer/specimen/appendix

/obj/structure/zygote_fixture/specimens/liver
	sample_type = /obj/item/storage/box/freezer/specimen/liver

/obj/structure/zygote_fixture/specimens/Initialize()
	. = ..()
	new sample_type(src)
	update_icon()

/obj/structure/zygote_fixture/specimens/examine(mob/user)
	. = ..()
	if(length(contents))
		to_chat(user, "Behind the glass you see [english_list(contents)].")

/obj/structure/zygote_fixture/specimens/use_tool(obj/item/tool, mob/user, list/click_params)
	if(!istype(tool, /obj/item/storage/box/freezer/specimen) || user.a_intent == I_HURT)
		return ..()
	if(!health_dead() && length(contents) < 3 && user.unEquip(tool, src))
		update_icon()
	return TRUE

/obj/structure/zygote_fixture/specimens/attack_hand(mob/user)
	if(length(contents))
		user.put_in_hands(contents[length(contents)])
		update_icon()
		return
	return ..()

/obj/structure/zygote_fixture/specimens/on_death()
	playsound(src, 'sound/effects/Glassbr3.ogg', 50, TRUE)
	new /obj/item/material/shard(loc)
	for(var/obj/item/jar in contents)
		jar.dropInto(loc)
	update_icon()

/obj/structure/zygote_fixture/specimens/on_update_icon()
	ClearOverlays()
	if(health_dead())
		AddOverlays("cracked")
		return
	for(var/i = 1 to length(contents))
		AddOverlays(image(icon, icon_state = "stored", pixel_x = (i - 1) * 8))

/obj/structure/hivedecor/zygote_mixer
	var/cartridge_present = TRUE
	var/board_present = TRUE

/obj/structure/hivedecor/zygote_mixer/examine(mob/user)
	. = ..()
	if(cartridge_present)
		to_chat(user, "A cartridge marked 'distilled water' is jammed in the bent housing. A crowbar could free it.")
	if(board_present)
		to_chat(user, "Two screws hold the scorched control board in place.")

/obj/structure/hivedecor/zygote_mixer/use_tool(obj/item/tool, mob/user, list/click_params)
	if(isCrowbar(tool) && cartridge_present)
		cartridge_present = FALSE
		var/obj/item/reagent_containers/chem_disp_cartridge/small/C = new(get_turf(src))
		C.reagents.add_reagent(/datum/reagent/water, 5)
		C.setLabel("Distilled water")
		user.put_in_hands(C)
		return TRUE
	if(isScrewdriver(tool) && board_present)
		board_present = FALSE
		user.put_in_hands(new /obj/item/stock_parts/circuitboard/broken(get_turf(src)))
		return TRUE
	return ..()

/obj/machinery/vitals_monitor/field
	name = "field vitals monitor"
	desc = "A portable cardiac monitor with a socket for a power pack."
	stat_immune = MACHINE_STAT_NOINPUT | MACHINE_STAT_NOPOWER
	idle_power_usage = 0
	active_power_usage = 0
	beep = FALSE
	read_alerts = FALSE
	density = FALSE
	var/obj/item/cell/device/battery

/obj/machinery/vitals_monitor/field/Initialize()
	battery = new /obj/item/cell/device/standard(src)
	. = ..()
	set_dir(SOUTH)
	if(connected_optable)
		connected_optable.check_victim()
	update_victim(connected_optable?.victim)

/obj/machinery/vitals_monitor/field/is_powered(additional_flags = EMPTY_BITFIELD)
	return battery?.charge > 0 && !reason_broken && !(stat & additional_flags)

/obj/machinery/vitals_monitor/field/update_victim(new_victim)
	. = ..()
	if(victim && is_powered())
		START_PROCESSING_MACHINE(src, MACHINERY_PROCESS_SELF)
	else
		STOP_PROCESSING_MACHINE(src, MACHINERY_PROCESS_SELF)

/obj/machinery/vitals_monitor/field/Process()
	if(!victim || !is_powered())
		update_victim()
		return
	battery.use(0.1)
	. = ..()
	if(!is_powered())
		update_victim()

/obj/machinery/vitals_monitor/field/handle_pulse()
	if(victim && !victim.get_circulating_heart())
		AddOverlays("pulse_flatline")
		return
	return ..()

/obj/machinery/vitals_monitor/field/on_update_icon()
	. = ..()
	if(reason_broken)
		AddOverlays(image('icons/map_project/port/zygote.dmi', icon_state = "cracked"))

/obj/machinery/vitals_monitor/field/examine(mob/user)
	. = ..()
	to_chat(user, "Power pack [round(battery?.percent())]%. Drag the monitor onto a patient or operating table to attach the leads.")

/obj/machinery/vitals_monitor/field/use_tool(obj/item/tool, mob/user, list/click_params)
	if(!istype(tool, /obj/item/cell/device))
		return ..()
	if(user.unEquip(tool, src))
		var/obj/item/cell/device/old = battery
		battery = tool
		user.put_in_hands(old)
		update_victim(connected_optable?.victim || victim)
	return TRUE

/obj/machinery/vitals_monitor/field/Destroy()
	QDEL_NULL(battery)
	return ..()

/obj/structure/zygote_fixture/lamp/surgery
	health_max = 30
	var/setting = 2
	var/flickering = FALSE
	var/obj/item/cell/device/battery

/obj/structure/zygote_fixture/lamp/surgery/Initialize()
	. = ..()
	battery = new /obj/item/cell/device/standard(src)
	refresh_lamp()

/obj/structure/zygote_fixture/lamp/surgery/Destroy()
	STOP_PROCESSING(SSobj, src)
	QDEL_NULL(battery)
	return ..()

/obj/structure/zygote_fixture/lamp/surgery/examine(mob/user)
	. = ..()
	to_chat(user, "Power pack [round(battery.percent())]%. The switch cycles between full, dim and off.")

/obj/structure/zygote_fixture/lamp/surgery/attack_hand(mob/user)
	if(!health_dead())
		setting = setting ? setting - 1 : 2
		refresh_lamp()

/obj/structure/zygote_fixture/lamp/surgery/use_tool(obj/item/tool, mob/user, list/click_params)
	if(!istype(tool, /obj/item/cell/device))
		return ..()
	if(user.unEquip(tool, src))
		var/obj/item/cell/device/old = battery
		battery = tool
		user.put_in_hands(old)
		refresh_lamp()
	return TRUE

/obj/structure/zygote_fixture/lamp/surgery/on_death()
	refresh_lamp()

/obj/structure/zygote_fixture/lamp/surgery/on_revive()
	refresh_lamp()

/obj/structure/zygote_fixture/lamp/surgery/proc/refresh_lamp()
	if(!setting || !battery?.charge || health_dead())
		STOP_PROCESSING(SSobj, src)
		set_light(0, 0)
		color = "#676877"
	else
		START_PROCESSING(SSobj, src)
		flickering = FALSE
		set_light(setting + 2, setting / 2)
		color = setting == 2 ? null : "#9DAFB9"

/obj/structure/zygote_fixture/lamp/surgery/Process()
	battery.use(0.04 * setting)
	if(!battery.charge)
		refresh_lamp()
	else if(flickering)
		refresh_lamp()
	else if(get_damage_percentage() >= 50 && prob(20))
		flickering = TRUE
		set_light(0, 0)
		color = "#676877"

