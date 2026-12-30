LEGACY_RECORD_STRUCTURE(all_waypoints, waypoint)

GLOBAL_LIST_EMPTY(overmap_helm_computers)

/obj/machinery/computer/ship/helm
	name = "helm control console"
	icon_keyboard = "teleport_key"
	icon_screen = "helm"
	light_color = "#7faaff"
	core_skill = SKILL_PILOT
	silicon_restriction = STATUS_UPDATE
	machine_name = "helm control console"
	machine_desc = "A navigation system used to control spacecraft big and small, allowing for configuration of heading and autopilot as well as providing navigational data."
	var/autopilot = FALSE
	var/list/known_sectors = list()
	var/dx		//desitnation
	var/dy		//coordinates
	var/speedlimit = 1/(20 SECONDS) //top speed for autopilot, 5
	var/accellimit = 0.001 //manual limiter for acceleration
	var/controls_locked_until = 0
	/// Enables external vox isolation on the designated Dauntless bridge helm.
	var/has_vox_control = FALSE
	/// The mob currently operating the helm - The last one to click one of the movement buttons and be on the overmap screen. Set to `null` for autopilot or when the mob isn't in range.
	var/mob/current_operator


/obj/machinery/computer/ship/helm/Initialize()
	. = ..()
	LAZYADD(GLOB.overmap_helm_computers, src)
	for(var/obj/overmap/visitable/sector as anything in GLOB.known_overmap_sectors)
		add_known_sector(sector)

/obj/machinery/computer/ship/helm/Destroy()
	. = ..()
	LAZYREMOVE(GLOB.overmap_helm_computers, src)

/obj/machinery/computer/ship/helm/proc/add_known_sector(obj/overmap/visitable/sector/S, notify = FALSE)
	var/datum/computer_file/data/waypoint/R = new()
	R.fields["name"] = S.name
	R.fields["x"] = S.x
	R.fields["y"] = S.y
	known_sectors[S.name] = R

	if (notify)
		audible_message(SPAN_NOTICE("\The [src] pings with a new known sector: [S] at coordinates [S.x] by [S.y]."))

/obj/machinery/computer/ship/helm/Process()
	..()

	if (current_operator)
		if (!linked)
			to_chat(current_operator, SPAN_DANGER("\The [src]'s controls lock up with an error flashing across the screen: Connection to vessel lost!"))
			set_operator(null, TRUE)
		else if(!can_steer(current_operator, TRUE))
			set_operator(null)

	if (!autopilot)
		return

	var/turf/destination = get_autopilot_destination()
	if (!linked || !destination || !isturf(linked.loc) || linked.z != destination.z)
		autopilot = FALSE
		return

	if (current_operator)
		to_chat(current_operator, SPAN_DANGER("\The [src]'s autopilot is active and wrests control from you!"))
		set_operator(null, TRUE, TRUE)

	if (linked.loc == destination)
		if (linked.is_still())
			autopilot = FALSE
		else
			linked.decelerate(accellimit)
		return

	var/heading = linked.get_heading()
	var/direction = get_dir(linked.loc, destination)
	var/horizontal = direction & (EAST | WEST)
	var/vertical = direction & (NORTH | SOUTH)
	// Keep one axis at a time. A diagonal burn splits its thrust between both axes.
	if (horizontal && vertical)
		if (heading == horizontal || heading == vertical)
			direction = heading
		else
			direction = abs(linked.x - destination.x) >= abs(linked.y - destination.y) ? horizontal : vertical

	var/speed = linked.get_speed()
	if (linked.is_still())
		// A smaller first burn would be rounded back to zero by the ship.
		if (speedlimit >= linked.min_speed)
			linked.accelerate(direction, min(max(accellimit, linked.min_speed), speedlimit))
		return

	var/brake_path = linked.get_brake_path() / HALF_UNIT_DIAGONAL // get_dist counts tiles.
	if (heading != direction || speed > speedlimit || get_dist(linked.loc, destination) <= brake_path)
		linked.decelerate(accellimit)
	else if (accellimit > 0 && speed < speedlimit)
		linked.accelerate(direction, min(accellimit, speedlimit - speed))

/obj/machinery/computer/ship/helm/proc/get_autopilot_destination()
	var/high_edge = GLOB.using_map.overmap_size - OVERMAP_EDGE
	if (dx < OVERMAP_EDGE || dx > high_edge || dy < OVERMAP_EDGE || dy > high_edge)
		return null
	return locate(dx, dy, GLOB.using_map.overmap_z)

/obj/machinery/computer/ship/helm/CanUseTopic(mob/user)
	. = ..()
	if(world.time < controls_locked_until)
		return min(., STATUS_UPDATE)

/obj/machinery/computer/ship/helm/physical_attack_hand(mob/user)
	if(abort_landing(user) || abort_demeter_flight(user))
		return TRUE
	return ..()

/obj/machinery/computer/ship/helm/proc/flight_locked()
	var/obj/overmap/visitable/ship/torch/ship = linked
	if(istype(ship))
		return !!ship.landing || ship.grounded
	var/obj/overmap/visitable/ship/demeter/freighter = linked
	return istype(freighter) && freighter.hull && (freighter.hull.moving_status != SHUTTLE_IDLE || freighter.hull.current_location != freighter.hull.orbit)

/obj/machinery/computer/ship/helm/proc/can_steer(mob/user, require_manual = FALSE)
	if(!linked || flight_locked() || autopilot || !user?.client || isobserver(user) || user.blinded || !Adjacent(user) || CanUseTopic(user) != STATUS_INTERACTIVE)
		return FALSE
	if(!current_operator)
		return !require_manual
	return current_operator == user && user.machine == src && viewing_overmap(user) && user.client.eye == linked

/obj/machinery/computer/ship/helm/proc/manual_burn(mob/user, direction)
	// Held keys repeat during engine cooldown. Roll only when a burn is possible.
	if(!(direction in GLOB.alldirs) || !can_steer(user) || !linked.can_burn())
		return FALSE
	var/dc = 4 + attribute_roll_modifier(RANK_SCORE(linked.skill_needed))
	if(!user.attribute_check(SKILL_PILOT, dc))
		if(prob(50))
			direction = turn(direction, pick(90, -90))
			to_chat(user, SPAN_WARNING("You key in the wrong heading!"))
		else
			var/duration = rand(1, 30)
			controls_locked_until = world.time + duration SECONDS
			to_chat(user, SPAN_WARNING("The helm rejects your command and locks the controls for [duration] second\s."))
			return FALSE
	linked.relaymove(user, direction, accellimit)
	return TRUE

/obj/machinery/computer/ship/helm/relaymove(mob/user, direction)
	if(user != current_operator || !viewing_overmap(user))
		return FALSE
	if(!can_steer(user, TRUE))
		unlook(user)
		return TRUE
	manual_burn(user, direction)
	return TRUE

/obj/machinery/computer/ship/helm/proc/get_vox_control_group()
	if(!has_vox_control || !istype(linked, /obj/overmap/visitable/ship/torch) || !istype(get_area(src), /area/bridge) || !linked.check_ownership(src))
		return null
	return GLOB.using_map.vox_groups_by_z["[z]"]

/obj/machinery/computer/ship/helm/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null, force_open = 1)
	var/data[0]

	if(!linked)
		display_reconnect_dialog(user, "helm")
	else
		var/turf/T = get_turf(linked)
		var/obj/overmap/visitable/sector/current_sector = locate() in T

		var/mob/living/silicon/silicon = user
		data["viewing_silicon"] = ismachinerestricted(silicon)

		data["sector"] = current_sector ? current_sector.name : "Deep Space"
		data["sector_info"] = current_sector ? current_sector.desc : "Not Available"
		data["landed"] = linked.get_landed_info()
		data["flight_locked"] = flight_locked()
		data["running_dark"] = linked.running_dark
		data["can_set_dark"] = can_steer(user) && allowed(user)
		var/datum/shuttle/autodock/overmap/demeter/hull = demeter_hull()
		if(hull)
			data["demeter"] = TRUE
			data["on_ground"] = hull.current_location != hull.orbit
			data["space_berth"] = !!hull.berth
			if(hull.current_location == hull.orbit && hull.navigation_ready())
				var/obj/overmap/visitable/ship/torch/nearby = locate() in linked.loc
				if(nearby?.berths_open() && linked.detects_ship(nearby))
					data["can_scan_berths"] = TRUE
				for(var/obj/overmap/visitable/ship/host in linked.loc)
					if(hull.can_approach_ship(host))
						data["can_scan_berths"] = TRUE
						break
				for(var/obj/overmap/visitable/sector/site in linked.loc)
					if(site.berth_level && site.allows_space_berths())
						data["can_scan_berths"] = TRUE
						break
			data["manoeuvring"] = hull.moving_status == SHUTTLE_WARMUP
			data["flight_seconds"] = max(0, ceil((hull.deadline - world.time) / (1 SECOND)))
			var/obj/overmap/visitable/sector/exoplanet/target_planet = hull.flight_planet()
			data["flight_target"] = target_planet?.name
		var/obj/overmap/visitable/ship/torch/ship = bridge_ship()
		if(ship && !ship.grounded)
			data["landing_controls"] = TRUE
			if(ship.landing)
				data["landing_mode"] = ship.landing.crash ? "Crash landing" : "Controlled landing"
				data["landing_seconds"] = max(0, ceil((ship.landing.deadline - world.time) / (1 SECOND)))
			else
				var/obj/overmap/visitable/sector/exoplanet/planet = ship.landing_target()
				data["landing_target"] = planet?.name
		data["s_x"] = T?.x
		data["s_y"] = T?.y
		data["dest"] = !!get_autopilot_destination()
		data["d_x"] = dx
		data["d_y"] = dy
		data["speedlimit"] = speedlimit ? speedlimit*1000 : "Halted"
		var/acceleration = linked.get_acceleration()
		data["accel"] = round((accellimit ? min(acceleration, accellimit) : acceleration) * 1000, 0.01)
		data["lock_seconds"] = max(0, ceil((controls_locked_until - world.time) / (1 SECOND)))
		data["heading"] = linked.get_heading_angle() ? linked.get_heading_angle() : 0
		data["restart_seconds"] = linked.restart_seconds()
		var/obj/overmap/visitable/ship/landable/craft = linked
		if(istype(craft) && craft.landmark)
			data["dock_seconds"] = craft.landmark.docking_seconds()
		var/list/contacts = list()
		if(linked.in_open_space())
			for(var/obj/overmap/visitable/ship/target in SSshuttle.ships)
				var/distance = GLOB.using_map.overmap_distance(linked.x - target.x, linked.y - target.y)
				if(distance <= 2 && linked.separate_vessel(target) && linked.detects_ship(target))
					contacts += list(list("name" = linked.combat_contact_name(target), "distance" = distance, "reference" = "\ref[target]", "disabled" = !!target.interdicted_until))
		data["contacts"] = contacts
		data["interdict_wait"] = linked.interdiction_cooldown()
		data["can_interdict"] = can_steer(user) && !linked.interdicted_until && !data["interdict_wait"] && acceleration > 0
		data["autopilot"] = autopilot
		data["manual_control"] = viewing_overmap(user)
		data["canburn"] = can_steer(user) && linked.can_burn()
		data["accellimit"] = accellimit*1000
		var/datum/map_vox_group/vox = get_vox_control_group()
		data["vox_control_available"] = !!vox
		if(vox)
			data["vox_restricted"] = vox.external_vox_restricted
			data["can_control_vox"] = allowed(user)

		var/speed = round(linked.get_speed()*1000, 0.01)
		if(linked.get_speed() < SHIP_SPEED_SLOW)
			speed = SPAN_GOOD("[speed]")
		if(linked.get_speed() > SHIP_SPEED_FAST)
			speed = SPAN_CLASS("average", "[speed]")
		data["speed"] = speed

		if(linked.get_speed())
			data["ETAnext"] = "[round(linked.ETA()/10)] seconds"
		else
			data["ETAnext"] = "N/A"

		var/list/locations[0]
		for (var/key in known_sectors)
			var/datum/computer_file/data/waypoint/R = known_sectors[key]
			var/list/rdata[0]
			rdata["name"] = R.fields["name"]
			rdata["x"] = R.fields["x"]
			rdata["y"] = R.fields["y"]
			rdata["reference"] = "\ref[R]"
			locations.Add(list(rdata))

		data["locations"] = locations

		ui = SSnano.try_update_ui(user, src, ui_key, ui, data, force_open)
		if (!ui)
			ui = new /datum/nanoui/ship_control(user, src, ui_key, "helm.tmpl", "[linked.name] Helm Control", 565, 545)
			ui.set_initial_data(data)
			ui.open()
			ui.set_auto_update(1)

/obj/machinery/computer/ship/helm/OnTopic(mob/user, list/href_list, state)
	if(..())
		return TOPIC_HANDLED

	if(!linked)
		return TOPIC_HANDLED

	if(href_list["signature"])
		if(can_steer(user) && allowed(user))
			linked.set_dark(user, href_list["signature"])
		return TOPIC_REFRESH

	if(href_list["demeter"])
		demeter_flight(user, state, href_list["demeter"])
		return TOPIC_REFRESH
	if(href_list["abort_landing"])
		abort_landing(user)
		return TOPIC_REFRESH
	if(href_list["land"] == "controlled" || href_list["land"] == "crash")
		request_landing(user, state, href_list["land"] == "crash")
		return TOPIC_REFRESH

	if(href_list["interdict"])
		var/obj/overmap/visitable/ship/target = locate(href_list["interdict"])
		if(istype(target) && (target in SSshuttle.ships))
			attempt_interdiction(user, target)
		return TOPIC_REFRESH

	if(href_list["vox_restriction"])
		var/datum/map_vox_group/vox = get_vox_control_group()
		var/setting = href_list["vox_restriction"]
		if(!vox || !CanInteract(user, state) || !allowed(user) || (setting != "restrict" && setting != "restore"))
			return TOPIC_NOACTION
		vox.external_vox_restricted = (setting == "restrict")
		if(vox.external_vox_restricted)
			recheck_vox_calls()
		return TOPIC_REFRESH

	if(flight_locked())
		return TOPIC_REFRESH

	var/max_coordinate = GLOB.using_map.overmap_size - OVERMAP_EDGE

	if (href_list["add"])
		var/datum/computer_file/data/waypoint/R = new()
		var/datum/console_prompt/prompt = new(src, user, state)
		var/vessel = linked
		var/sec_name = input("Input naviation entry name", "New navigation entry", "Sector #[length(known_sectors)]") as text
		if(!prompt.valid() || !linked || linked != vessel)
			return TOPIC_NOACTION
		if(!sec_name)
			sec_name = "Sector #[length(known_sectors)]"
		R.fields["name"] = sec_name
		if(sec_name in known_sectors)
			to_chat(user, SPAN_WARNING("Sector with that name already exists, please input a different name."))
			return TOPIC_REFRESH
		switch(href_list["add"])
			if("current")
				R.fields["x"] = linked.x
				R.fields["y"] = linked.y
			if("new")
				var/newx = input("Input new entry x coordinate", "Coordinate input", linked.x) as num
				if(!prompt.valid() || !linked || linked != vessel)
					return TOPIC_REFRESH
				var/newy = input("Input new entry y coordinate", "Coordinate input", linked.y) as num
				if(!prompt.valid() || !linked || linked != vessel || (sec_name in known_sectors))
					return TOPIC_NOACTION
				R.fields["x"] = clamp(round(newx), OVERMAP_EDGE, max_coordinate)
				R.fields["y"] = clamp(round(newy), OVERMAP_EDGE, max_coordinate)
		known_sectors[sec_name] = R

	if (href_list["remove"])
		var/datum/computer_file/data/waypoint/R = locate(href_list["remove"])
		if(R)
			known_sectors.Remove(R.fields["name"])
			qdel(R)

	if (href_list["setx"])
		var/datum/console_prompt/prompt = new(src, user, state)
		var/vessel = linked
		var/newx = input("Input new destination x coordinate", "Coordinate input", dx) as num|null
		if(!prompt.valid() || !linked || linked != vessel)
			return
		if (newx)
			dx = clamp(round(newx), OVERMAP_EDGE, max_coordinate)

	if (href_list["sety"])
		var/datum/console_prompt/prompt = new(src, user, state)
		var/vessel = linked
		var/newy = input("Input new destination y coordinate", "Coordinate input", dy) as num|null
		if(!prompt.valid() || !linked || linked != vessel)
			return
		if (newy)
			dy = clamp(round(newy), OVERMAP_EDGE, max_coordinate)

	if (href_list["x"] && href_list["y"])
		dx = round(text2num(href_list["x"]))
		dy = round(text2num(href_list["y"]))

	if (href_list["reset"])
		dx = 0
		dy = 0
		autopilot = FALSE

	if (href_list["speedlimit"])
		var/datum/console_prompt/prompt = new(src, user, state)
		var/vessel = linked
		var/newlimit = input("Autopilot Speed Limit (0 ~ [round(linked.max_autopilot * 1000, 0.1)])", "Autopilot speed limit", speedlimit * 1000) as num|null
		if(!isnull(newlimit) && prompt.valid() && linked && linked == vessel)
			speedlimit = newlimit > 0 ? clamp(round(newlimit, 0.1) * 0.001, linked.min_speed, linked.max_autopilot) : 0

	if (href_list["accellimit"])
		var/datum/console_prompt/prompt = new(src, user, state)
		var/vessel = linked
		var/newlimit = input("Input new acceleration limit (0 ~ 10)", "Acceleration limit", accellimit * 1000) as num|null
		if(!isnull(newlimit) && prompt.valid() && linked && linked == vessel)
			accellimit = round(clamp(newlimit, 0, 10)) * 0.001

	if (href_list["move"])
		if(!manual_burn(user, text2num(href_list["move"])))
			return TOPIC_REFRESH

	if(href_list["brake"] && can_steer(user))
		linked.record_helmsman(user)
		linked.decelerate(accellimit)

	if (href_list["apilot"] && !flight_locked())
		if(current_operator && current_operator != user)
			return TOPIC_NOACTION
		if (!autopilot && (!get_autopilot_destination() || !isturf(linked.loc) || linked.z != GLOB.using_map.overmap_z))
			to_chat(user, SPAN_WARNING("Autopilot requires a valid destination and a ship in flight."))
			return TOPIC_REFRESH
		linked.record_helmsman(user)
		autopilot = !autopilot
		if (autopilot)
			set_operator(null, autopilot = TRUE)
		else if (viewing_overmap(user))
			set_operator(user)

	if (href_list["manual"] && !flight_locked())
		viewing_overmap(user) ? unlook(user) : look(user)

	add_fingerprint(user)
	updateUsrDialog()


/obj/machinery/computer/ship/helm/unlook(mob/user)
	. = ..()
	if (current_operator == user)
		set_operator(null)


/obj/machinery/computer/ship/helm/look(mob/user)
	if(!Adjacent(user) || isobserver(user))
		return FALSE
	. = ..()
	if(. && !autopilot)
		set_operator(user)


/**
 * Updates `current_operator` to the new user, or `null` and ejects the old operator from the overmap view - Only one person on a helm at a time!
 * Will call `display_operator_change_message()` if `silent` is `FALSE`.
 * `autopilot` will prevent ejection from the overmap (You want to monitor your autopilot right?) and by passed on to `display_operator_change_message()`.
 * Skips ghosts and observers to prevent accidental external influencing of flight.
 */
/obj/machinery/computer/ship/helm/proc/set_operator(mob/user, silent, autopilot)
	if (isobserver(user) || user == current_operator)
		return

	var/mob/old_operator = current_operator
	current_operator = user
	linked?.update_operator_skill(current_operator)
	if (!autopilot && old_operator && viewing_overmap(old_operator))
		unlook(old_operator)

	if (!silent)
		display_operator_change_message(old_operator, current_operator, autopilot)


/**
 * Displays visible messages indicating a change in operator.
 * `autopilot` will affect the displayed message.
 */
/obj/machinery/computer/ship/helm/proc/display_operator_change_message(mob/old_operator, mob/new_operator, autopilot)
	if (!old_operator)
		new_operator.visible_message(
			SPAN_NOTICE("\The [new_operator] takes \the [src]'s controls."),
			SPAN_NOTICE("You take \the [src]'s controls.")
		)
	else if (!new_operator)
		if (autopilot)
			old_operator.visible_message(
				SPAN_NOTICE("\The [old_operator] engages \the [src]'s autopilot and releases the controls."),
				SPAN_NOTICE("You engage \the [src]'s autopilot and release the controls.")
			)
		else
			old_operator.visible_message(
				SPAN_WARNING("\The [old_operator] releases \the [src]'s controls."),
				SPAN_WARNING("You release \the [src]'s controls.")
			)
	else
		old_operator.visible_message(
			SPAN_WARNING("\The [new_operator] takes \the [src]'s controls from \the [old_operator]."),
			SPAN_DANGER("\The [new_operator] takes \the [src]'s controls from you!")
		)


/obj/machinery/computer/ship/helm/emag_act(remaining_charges, mob/user, emag_source)
	if (user)
		var/user_message = "You swipe \the [emag_source] against \the [src],"
		if (emagged)
			user_message = SPAN_WARNING("[user_message] achieving nothing new.")
		else
			user_message = SPAN_NOTICE("[user_message] frying the access locks.")
		user.visible_message(
			SPAN_ITALIC("\The [user] swipes \an [emag_source] against \the [src]."),
			user_message,
			range = 5
		)
	if (emagged)
		return
	emagged = TRUE
	if (req_access)
		req_access.Cut()
	return 1


/obj/machinery/computer/ship/navigation
	name = "navigation console"
	icon_keyboard = "generic_key"
	icon_screen = "helm"
	silicon_restriction = STATUS_UPDATE
	machine_name = "navigation console"
	machine_desc = "Used to view a sensor-assisted readout of the current sector and its surrounding areas."

/obj/machinery/computer/ship/navigation/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null, force_open = 1)
	if(!linked)
		display_reconnect_dialog(user, "Navigation")
		return

	var/data[0]


	var/turf/T = get_turf(linked)
	var/obj/overmap/visitable/sector/current_sector = locate() in T

	var/mob/living/silicon/silicon = user
	data["viewing_silicon"] = ismachinerestricted(silicon)

	data["sector"] = current_sector ? current_sector.name : "Deep Space"
	data["sector_info"] = current_sector ? current_sector.desc : "Not Available"
	data["s_x"] = T?.x
	data["s_y"] = T?.y
	data["speed"] = round(linked.get_speed()*1000, 0.01)
	data["accel"] = round(linked.get_acceleration()*1000, 0.01)
	data["heading"] = linked.get_heading_angle() ? linked.get_heading_angle() : 0
	data["viewing"] = viewing_overmap(user)

	if(linked.get_speed())
		data["ETAnext"] = "[round(linked.ETA()/10)] seconds"
	else
		data["ETAnext"] = "N/A"

	ui = SSnano.try_update_ui(user, src, ui_key, ui, data, force_open)
	if (!ui)
		ui = new /datum/nanoui/ship_control(user, src, ui_key, "nav.tmpl", "[linked.name] Navigation Screen", 380, 530)
		ui.set_initial_data(data)
		ui.open()
		ui.set_auto_update(1)

/obj/machinery/computer/ship/navigation/OnTopic(mob/user, list/href_list)
	if(..())
		return TOPIC_HANDLED

	if (!linked)
		return TOPIC_NOACTION

	if (href_list["viewing"])
		viewing_overmap(user) ? unlook(user) : look(user)
		return TOPIC_REFRESH

/obj/machinery/computer/ship/navigation/telescreen	//little hacky but it's only used on one ship so it should be okay
	icon = 'icons/obj/machines/computer.dmi'
	icon_state = "tele_nav"
	density = FALSE
	machine_name = "navigation telescreen"
	machine_desc = "A compact, slimmed-down version of the navigation console."

/obj/machinery/computer/ship/navigation/telescreen/on_update_icon()
	if(reason_broken & MACHINE_BROKEN_NO_PARTS || !is_powered() || MACHINE_IS_BROKEN(src))
		icon_state = "tele_off"
		set_light(0)
	else
		icon_state = "tele_nav"
		set_light(light_range_on, light_power_on, light_color)
