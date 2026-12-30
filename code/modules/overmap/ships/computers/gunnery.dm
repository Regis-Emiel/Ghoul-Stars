/obj/item/stock_parts/circuitboard/gunnery
	name = "circuit board (gunnery console)"
	build_path = /obj/machinery/computer/ship/gunnery

/datum/nanoui/gunnery
	var/weakref/gun_ref
	var/weakref/target_ref
	var/deck_name = "Any"

/datum/nanoui/gunnery/proc/select_target(obj/overmap/visitable/ship/target)
	if(target_ref?.resolve() != target)
		target_ref = weakref(target)
		deck_name = "Any"

/obj/machinery/computer/ship/gunnery
	name = "gunnery console"
	desc = "A range plot and a bank of firing keys beneath a red screen."
	icon_screen = "shuttle_error"
	light_color = "#ff4138"
	core_skill = SKILL_GUNS
	silicon_restriction = STATUS_UPDATE
	machine_name = "gunnery console"
	machine_desc = "Controls the ship's turrets and Heavy Cannons on this deck."
	init_flags = 0

/obj/machinery/computer/ship/gunnery/proc/connected(obj/structure/ship_gun/gun)
	if(istype(gun, /obj/structure/ship_gun/heavy_cannon/cannonade))
		return FALSE
	return id_tag && istype(gun) && !QDELETED(gun) && gun.anchored && gun.z == z && gun.id_tag == id_tag && linked && linked.check_ownership(gun)

/obj/machinery/computer/ship/gunnery/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null, force_open = TRUE)
	if(!linked)
		display_reconnect_dialog(user, "gunnery")
		return

	var/datum/nanoui/gunnery/panel = ui || SSnano.get_open_ui(user, src, ui_key)
	var/obj/structure/ship_gun/selected = panel?.gun_ref?.resolve()
	var/obj/overmap/visitable/ship/target = panel?.target_ref?.resolve()
	var/list/guns = list()
	var/list/targets = list()
	var/online = linked.in_open_space() && linked.check_ownership(src)
	var/ready = FALSE
	for(var/obj/structure/ship_gun/gun in GLOB.ship_guns)
		if(!connected(gun))
			continue
		var/area/mount_area = get_area(gun)
		var/count = gun.ammunition()
		var/wait = max(0, ceil((gun.next_shot - world.time) / (1 SECOND)))
		guns += list(list("name" = gun.name, "area" = mount_area?.name, "reference" = "\ref[gun]", "selected" = gun == selected, "ammo" = count, "capacity" = gun.capacity, "burst" = gun.burst_size, "firing" = gun.firing, "wait" = wait))
		if(gun == selected && count && !wait && !gun.firing)
			ready = TRUE

	var/in_range = FALSE
	if(online)
		for(var/obj/overmap/visitable/ship/contact in SSshuttle.ships)
			if(!linked.in_combat_range(contact))
				continue
			targets += list(list("name" = linked.combat_contact_name(contact), "x" = contact.x, "y" = contact.y, "reference" = "\ref[contact]", "selected" = target == contact))
			if(contact == target)
				in_range = TRUE

	var/list/decks = list()
	if(in_range && length(target.gunnery_decks))
		decks += "Any"
		for(var/deck_name in target.gunnery_decks)
			if(target.gunnery_decks[deck_name] in target.map_z)
				decks += deck_name

	var/list/approach = in_range ? target.incoming_fire?[weakref(linked)] : null
	var/list/data = list(
		"direction" = (approach && world.time < approach["until"]) ? dir2text(approach["side"]) : null,
		"decks" = decks,
		"deck" = panel?.deck_name || "Any",
		"online" = online,
		"guns" = guns,
		"pods" = pod_readout(),
		"ping" = ping_readout(),
		"last_drop" = last_drop,
		"targets" = targets,
		"lost" = target && !in_range,
		"ready" = ready && in_range,
		"gun" = selected ? "\ref[selected]" : null,
		"target" = target ? "\ref[target]" : null
	)
	ui = SSnano.try_update_ui(user, src, ui_key, ui, data, force_open)
	if(!ui)
		ui = new /datum/nanoui/gunnery(user, src, ui_key, "gunnery.tmpl", "Gunnery", 540, 570)
		ui.set_initial_data(data)
		ui.open()
		ui.set_auto_update(TRUE)

/obj/machinery/computer/ship/gunnery/OnTopic(mob/user, list/href_list, state)
	if(..())
		return TOPIC_HANDLED
	var/datum/nanoui/gunnery/panel = SSnano.get_open_ui(user, src, "main")
	if(!panel || !linked || !CanInteract(user, state) || !linked.check_ownership(src))
		return TOPIC_NOACTION
	if(href_list["drop_pod"])
		if(!user.Adjacent(src) || !CanPhysicallyInteract(user) || !allowed(user))
			return TOPIC_NOACTION
		if(!release_pod(text2num(href_list["ping"]), text2num(href_list["drop_pod"])))
			to_chat(user, SPAN_WARNING("Drop cancelled. Check the ping, landing site and pod inventory."))
	else if(href_list["select_gun"])
		var/obj/structure/ship_gun/gun = locate(href_list["select_gun"])
		if(connected(gun))
			panel.gun_ref = weakref(gun)
	else if(href_list["select_target"])
		var/obj/overmap/visitable/ship/target = locate(href_list["select_target"])
		if(istype(target) && (target in SSshuttle.ships) && linked.in_combat_range(target))
			panel.select_target(target)
	else if(href_list["deck"])
		var/obj/overmap/visitable/ship/target = panel.target_ref?.resolve()
		if(!target || href_list["target"] != "\ref[target]" || !length(target.gunnery_decks) || !linked.in_combat_range(target))
			return TOPIC_REFRESH
		var/deck_name = href_list["deck"]
		if(deck_name == "Any" || (deck_name in target.gunnery_decks))
			panel.deck_name = deck_name
	else if(href_list["fire"])
		var/obj/structure/ship_gun/gun = panel.gun_ref?.resolve()
		var/obj/overmap/visitable/ship/target = panel.target_ref?.resolve()
		// A stale Fire link must never fire a different gun or at a different ship.
		if(!connected(gun) || !target || href_list["gun"] != "\ref[gun]" || href_list["target"] != "\ref[target]" || !(target in SSshuttle.ships) || !linked.in_combat_range(target))
			to_chat(user, SPAN_WARNING("Firing solution lost."))
		else if(href_list["aim_deck"] != panel.deck_name)
			to_chat(user, SPAN_WARNING("Aim changed. Check the firing solution."))
		else if(gun.fire(user, src, target, panel.deck_name))
			to_chat(user, SPAN_NOTICE("You fire \the [gun] at [linked.combat_contact_name(target)]."))
		else
			to_chat(user, SPAN_WARNING("Unable to fire \the [gun]."))
	return TOPIC_REFRESH

#include "orbital_pods.dm"
#include "cannonade.dm"
