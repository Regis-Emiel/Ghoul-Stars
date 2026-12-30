//Shuttle controller cogitator for shuttles going between sectors
/obj/machinery/computer/shuttle_control/explore
	name = "general shuttle control console"
	ui_template = "shuttle_control_console_exploration.tmpl"
	base_type = /obj/machinery/computer/shuttle_control/explore
	machine_name = "long range shuttle console"
	machine_desc = "Used to control spacecraft that are desisgned to move between local sectors in open space."


/obj/machinery/computer/shuttle_control/explore/is_valid_shuttle(datum/shuttle/shuttle)
	return istype(shuttle, /datum/shuttle/autodock/overmap)


/obj/machinery/computer/shuttle_control/explore/get_ui_data(datum/shuttle/autodock/overmap/shuttle)
	. = ..()
	if(istype(shuttle))
		var/fuel = shuttle.available_fuel()
		var/cost = shuttle.fuel_consumption
		. += list(
			"has_signature" = !!shuttle.flight_ship,
			"running_dark" = shuttle.flight_ship?.running_dark,
			"destination_name" = shuttle.get_destination_name(),
			"can_pick" = shuttle.can_pick_destination(),
			"fuel_usage" = cost,
			"remaining_fuel" = round(fuel, 0.01),
			"maneuvers" = cost ? floor(fuel / cost) : 0,
			"fuel_span" = fuel < cost * 2 ? "bad" : "good"
		)

/obj/machinery/computer/shuttle_control/explore/handle_topic_href(datum/shuttle/autodock/overmap/shuttle, list/href_list, mob/user)
	if (!shuttle)
		crash_with("Shuttle controller tried to handle topic with no shuttle provided.")
		to_chat(usr, SPAN_DEBUG("Shuttle controller tried to handle topic with no shuttle provided. This is a bug and should be reported immediately, something's probably horribly broken."))
		return TOPIC_HANDLED

	if(href_list["signature"])
		if(shuttle.can_pick_destination() && shuttle.flight_ship && Adjacent(user) && allowed(user) && CanUseTopic(user) == STATUS_INTERACTIVE)
			shuttle.flight_ship.set_dark(user, href_list["signature"])
		return TOPIC_REFRESH

	if(href_list["move"] || href_list["force"])
		var/list/checks = list()
		if(!can_move(shuttle, user, checks))
			return TOPIC_HANDLED
		var/accepted = href_list["move"] ? shuttle.launch(src, checks) : shuttle.force_launch(src, checks)
		if(accepted)
			shuttle.operator_skill = isliving(user) ? user.get_scaled_skill(SKILL_PILOT) : SKILL_MIN
			if(isliving(user))
				shuttle.flight_ship?.record_helmsman(user)
		return TOPIC_REFRESH

	if((. = ..()) != null)
		return

	if(href_list["pick"])
		if(shuttle.can_pick_destination())
			pick_destination(shuttle, user)
		return TOPIC_REFRESH

/obj/machinery/computer/shuttle_control/explore/proc/pick_destination(datum/shuttle/autodock/overmap/shuttle, mob/user)
	var/datum/console_prompt/prompt = new(src, user)
	var/obj/shuttle_landmark/start = shuttle.current_location
	var/obj/shuttle_landmark/previous = shuttle.next_location
	var/obj/overmap/visitable/ship/torch/home = SSshuttle.ship_by_type(/obj/overmap/visitable/ship/torch)
	var/list/fixed = list()
	var/list/options = shuttle.get_possible_destinations(deferred_docks = fixed)
	var/docks = "Dauntless - Docks and approach points"
	var/space = "Dauntless - Find open space by deck"
	if(home)
		if(length(fixed))
			options += docks
		if(shuttle.can_approach_dauntless(home))
			options += space
	if(!length(options))
		to_chat(user, SPAN_WARNING("No valid landing sites in range."))
		return
	var/choice = input(user, "Choose shuttle destination", "Shuttle Destination") as null|anything in options
	if(!choice || !prompt.valid())
		return
	var/obj/shuttle_landmark/target = options[choice]
	var/obj/overmap/visitable/sector/away = options[choice]
	var/obj/overmap/visitable/ship/host = options[choice]
	var/deck
	var/turf/spot
	if(istype(away) || istype(host))
		target = null
		if(shuttle.can_pick_destination() && start == shuttle.current_location && (shuttle.can_approach_away(away) || shuttle.can_approach_ship(host)))
			spot = shuttle.find_space_berth(options[choice], prefer_center = TRUE)
	else if(choice == docks)
		fixed = shuttle.get_possible_destinations(FALSE, docks_only = TRUE)
		if(!length(fixed))
			to_chat(user, SPAN_WARNING("No clear berth at that destination. Choose another approach."))
			return
		choice = input(user, "Choose a dock or approach point.", "Dauntless") as null|anything in fixed
		target = fixed[choice]
	else if(choice == space && shuttle.can_approach_dauntless(home))
		var/list/decks = home.berth_decks(shuttle)
		var/selection = input(user, "Find open space alongside which deck?", "Dauntless") as null|anything in decks
		if(!selection || !prompt.valid() || !shuttle.can_pick_destination() || start != shuttle.current_location)
			return
		deck = decks[selection]
		spot = home.choose_approach(user, shuttle, deck, prompt)
		if(!spot)
			return
	if(!choice || !prompt.valid() || QDELETED(shuttle) || SSshuttle.shuttles[shuttle_tag] != shuttle || !shuttle.can_pick_destination() || start != shuttle.current_location || previous != shuttle.next_location)
		return
	if(spot)
		if(istype(away) && shuttle.can_approach_away(away) && spot.z == away.away_level)
			target = new /obj/shuttle_landmark/space_berth/away(spot, shuttle)
		else if(istype(host) && shuttle.can_approach_ship(host) && spot.z == host.visitor_level(FALSE))
			target = new /obj/shuttle_landmark/space_berth/vessel(spot, shuttle)
		else if(deck && shuttle.can_approach_dauntless(home))
			target = new /obj/shuttle_landmark/dauntless_berth(spot, shuttle, deck)
		if(target && !target.is_valid(shuttle))
			QDEL_NULL(target)
	else if(target)
		var/list/current = shuttle.get_possible_destinations(FALSE, selected = target)
		if(current[choice] != target)
			target = null
	if(target)
		shuttle.set_destination(target)
	else
		to_chat(user, SPAN_WARNING("No clear berth at that destination. Choose another approach."))
