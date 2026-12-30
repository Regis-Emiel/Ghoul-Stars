/obj/structure/ship_gun/heavy_cannon/cannonade
	name = "Super Heavy Cannonade"
	desc = "A single-shot macrocannon with a banded steel barrel. A small cogitator sits beside the breech."
	icon = 'icons/map_project/port/cannonade.dmi'
	icon_state = "cannonade"
	pixel_x = -64
	pixel_y = -64
	capacity = 1
	rounds = 0
	fire_sound = 'sound/effects/cannonade_fire.ogg'

/obj/structure/ship_gun/heavy_cannon/cannonade/reload_hint()
	return "Load one Heavy Cannon round. Tap a targeting device against the gun to link it. Open the breech controls with an empty hand. The gun needs five minutes between shots."

// The bridge relays pings between decks. It cannot fire this mount.
/obj/structure/ship_gun/heavy_cannon/cannonade/proc/targeting_computer()
	var/obj/overmap/visitable/ship/ship = map_sectors["[z]"]
	if(!id_tag || !anchored || !istype(ship) || !ship.check_ownership(src))
		return
	for(var/obj/machinery/computer/ship/gunnery/console in ship.consoles)
		if(console.id_tag == id_tag && console.linked == ship && ship.check_ownership(console))
			return console

/obj/structure/ship_gun/heavy_cannon/cannonade/proc/at_gun(mob/user)
	return isliving(user) && user.IsAdvancedToolUser(TRUE) && isturf(user.loc) && user.Adjacent(src) && CanPhysicallyInteract(user)

/obj/structure/ship_gun/heavy_cannon/cannonade/use_tool(obj/item/tool, mob/living/user, list/click_params)
	if(!at_gun(user))
		return TRUE
	if(istype(tool, /obj/item/device/targeting_device))
		var/obj/machinery/computer/ship/gunnery/console = targeting_computer()
		if(!console || console.inoperable())
			to_chat(user, SPAN_WARNING("No signal from gunnery."))
			return TRUE
		var/obj/item/device/targeting_device/device = tool
		device.console_ref = weakref(console)
		to_chat(user, SPAN_NOTICE("You link \the [device] to \the [src]."))
		return TRUE
	var/loaded = rounds
	. = ..()
	if(rounds > loaded)
		playsound(src, 'sound/effects/cannonade_load.ogg', 85, FALSE)

/obj/structure/ship_gun/heavy_cannon/cannonade/attack_hand(mob/user)
	if(at_gun(user))
		ui_interact(user)
	return TRUE

/obj/structure/ship_gun/heavy_cannon/cannonade/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null, force_open = TRUE)
	var/obj/machinery/computer/ship/gunnery/console = targeting_computer()
	var/online = console && !console.inoperable()
	var/list/data = list(
		"online" = online,
		"ping" = online ? console.ping_readout() : null,
		"loaded" = rounds,
		"wait" = max(0, ceil((next_shot - world.time) / (1 SECOND)))
	)
	ui = SSnano.try_update_ui(user, src, ui_key, ui, data, force_open)
	if(!ui)
		ui = new(user, src, ui_key, "cannonade.tmpl", name, 390, 310, state = GLOB.physical_state)
		ui.set_initial_data(data)
		ui.open()
		ui.set_auto_update(TRUE)

/obj/structure/ship_gun/heavy_cannon/cannonade/OnTopic(mob/user, list/href_list, state)
	if(!href_list["fire"] || !SSnano.get_open_ui(user, src, "main"))
		return TOPIC_NOACTION
	if(!fire_at_ping(user, text2num(href_list["fire"])))
		to_chat(user, SPAN_WARNING("Unable to fire. Check the gun and laser ping."))
	return TOPIC_REFRESH

/obj/structure/ship_gun/heavy_cannon/cannonade/proc/fire_at_ping(mob/user, serial)
	if(!at_gun(user) || !rounds || world.time < next_shot)
		return FALSE
	var/obj/machinery/computer/ship/gunnery/console = targeting_computer()
	var/obj/effect/pod_marker/target/ping = console?.current_ping()
	if(!ping || ping.serial != serial)
		return FALSE
	var/turf/site = get_turf(ping)
	if(!site?.orbital_target() || !console.pod_in_range(planet_for_level(site.z)))
		return FALSE
	rounds--
	next_shot = world.time + burst_cooldown
	qdel(ping)
	playsound(src, fire_sound, 100, FALSE)
	explosion(site, 10, z_transfer = 0)
	return TRUE
