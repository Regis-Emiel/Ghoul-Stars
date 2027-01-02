/area/ship/scrap/dock/cargo
	name = "Cargo Shuttle Bay"
	icon_state = "cargo"

/area/ship/demeter_lighter
	name = "Demeter Lighter"
	icon_state = "shuttle3"

/datum/shuttle/autodock/overmap/demeter_lighter
	name = "Demeter Lighter"
	move_time = 10
	shuttle_area = list(/area/ship/demeter_lighter)
	current_location = "nav_demeter_lighter"
	range = 1
	ceiling_type = /turf/simulated/floor/shuttle_ceiling
	defer_initialisation = TRUE
	flags = SHUTTLE_FLAGS_PROCESS

/obj/overmap/visitable/ship/landable/demeter_lighter
	name = "Demeter Lighter"
	shuttle = "Demeter Lighter"
	desc = "A small cargo shuttle."
	fore_dir = EAST
	vessel_size = SHIP_SIZE_SMALL
	max_speed = 1/(1 SECONDS)
	burn_delay = 1 SECONDS
	vessel_mass = 2000

/obj/machinery/computer/shuttle_control/explore/demeter_lighter
	name = "landing control console"
	shuttle_tag = "Demeter Lighter"
	req_access = list(access_demeter)

/obj/overmap/visitable/ship/demeter/exterior_berth(obj/shuttle_landmark/point)
	if(istype(point, /obj/shuttle_landmark/demeter_lighter))
		return map_sectors["[point.z]"] == src
	return ..()

/obj/shuttle_landmark/demeter_lighter
	name = "Demeter cargo bay"
	landmark_tag = "nav_demeter_lighter"
	base_turf = /turf/space
	base_area = /area/space

/obj/shuttle_landmark/demeter_lighter/is_valid(datum/shuttle/shuttle, turf/anchor)
	var/obj/overmap/visitable/ship/demeter/host = map_sectors["[z]"]
	if(!istype(host) || !host.hull || host.separating || host.hull.moving_status != SHUTTLE_IDLE || host.hull.current_location != host.hull.orbit)
		return FALSE
	return istype(shuttle, /datum/shuttle/autodock/overmap/demeter_lighter) && clear_exterior(shuttle)

/obj/shuttle_landmark/demeter_lighter/cannot_depart(datum/shuttle/shuttle)
	// The berth is centred three tiles inboard of the lighter's aft hatch.
	for(var/offset in 3 to 4)
		var/obj/machinery/door/airlock/hatch = locate() in locate(x - offset, y, z)
		if(hatch && (!hatch.density || hatch.operating))
			return "Close both cargo hatches before departure."
	return ..()

/obj/machinery/button/alternate/demeter_boarding
	name = "cargo shuttle boarding control"
	desc = "Opens or closes both docking hatches."
	stock_part_presets = null
	uncreated_component_parts = list(/obj/item/stock_parts/power/apc)

/obj/machinery/button/alternate/demeter_boarding/activate(mob/living/user)
	if(operating)
		return
	var/datum/shuttle/autodock/overmap/demeter_lighter/craft = SSshuttle.shuttles["Demeter Lighter"]
	var/obj/shuttle_landmark/demeter_lighter/port = craft?.current_location
	if(!istype(port) || port.z != z || craft.moving_status != SHUTTLE_IDLE)
		to_chat(user, SPAN_WARNING("The shuttle is not docked."))
		return

	var/obj/machinery/door/airlock/external/bay = locate() in locate(port.x - 4, port.y, z)
	var/obj/machinery/door/airlock/external/aft = locate() in locate(port.x - 3, port.y, z)
	if(!bay || !aft || (get_dist(src, bay) > 1 && get_dist(src, aft) > 1))
		return
	if(!bay.allowed(user) || !aft.allowed(user))
		to_chat(user, SPAN_WARNING("Access denied."))
		return
	if(bay.operating || aft.operating)
		return
	if(!bay.density && !aft.density)
		bay.close()
		aft.close()
	else
		if((bay.density && !bay.can_open()) || (aft.density && !aft.can_open()))
			to_chat(user, SPAN_WARNING("One of the docking hatches cannot open."))
			return
		bay.open()
		aft.open()
	..()
