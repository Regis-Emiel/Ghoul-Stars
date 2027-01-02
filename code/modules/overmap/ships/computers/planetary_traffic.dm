/obj/item/stock_parts/circuitboard/planetary_traffic
	name = "circuit board (planetary traffic console)"
	build_path = /obj/machinery/computer/planetary_traffic

/obj/machinery/computer/planetary_traffic
	name = "planetary traffic console"
	desc = "A passive display of vessels approaching the planet."
	icon_keyboard = "generic_key"
	icon_screen = "helm"
	machine_name = "planetary traffic console"
	machine_desc = "Plots ships within seven overmap squares on a course through the planet's square."

/obj/machinery/computer/planetary_traffic/interface_interact(mob/user)
	var/obj/overmap/visitable/sector/exoplanet/planet = map_sectors["[z]"]
	if(istype(planet) && isliving(user) && Adjacent(user) && !user.incapacitated() && allowed(user) && CanUseTopic(user) == STATUS_INTERACTIVE)
		planet.sensor_operator_skill = user.get_scaled_skill(SKILL_COMPUTER)
	ui_interact(user)
	return TRUE

/obj/machinery/computer/planetary_traffic/proc/get_contacts(obj/overmap/visitable/sector/exoplanet/planet)
	var/list/contacts = list()
	for(var/obj/overmap/visitable/ship/ship in SSshuttle.ships)
		if(!isturf(ship.loc) || ship.z != planet.z || !ship.scannable || ship.halted || ship.is_still())
			continue
		var/dx = GLOB.using_map.overmap_delta(ship.x - planet.x)
		var/dy = GLOB.using_map.overmap_delta(ship.y - planet.y)
		if((!dx && !dy) || max(abs(dx), abs(dy)) > 7)
			continue

		// Ship position is measured in half tiles. Only plot forward paths
		// that intersect the planet's square, not ships passing alongside it.
		var/rx = 2 * dx + ship.position[1]
		var/ry = 2 * dy + ship.position[2]
		var/vx = ship.speed[1]
		var/vy = ship.speed[2]
		if(rx * vx + ry * vy >= 0)
			continue
		if(abs(rx * vy - ry * vx) >= abs(vx) + abs(vy) || !planet.detects_ship(ship))
			continue
		contacts += list(list("name" = ship.name, "dx" = dx, "dy" = dy))
	return contacts

/obj/machinery/computer/planetary_traffic/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null, force_open = TRUE)
	var/obj/overmap/visitable/sector/exoplanet/planet = map_sectors["[z]"]
	var/online = istype(planet) && isturf(planet.loc) && planet.z == GLOB.using_map.overmap_z
	var/list/data = list(
		"online" = online,
		"contacts" = online ? get_contacts(planet) : list()
	)
	ui = SSnano.try_update_ui(user, src, ui_key, ui, data, force_open)
	if(!ui)
		ui = new(user, src, ui_key, "planetary_traffic.tmpl", "Planetary Traffic", 390, 510)
		ui.set_initial_data(data)
		ui.open()
		ui.set_auto_update(TRUE)
