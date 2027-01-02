/datum/ship_engine/ion
	name = "ion thruster"
	var/obj/machinery/ion_engine/thruster

/datum/ship_engine/ion/New(obj/machinery/_holder)
	..()
	thruster = _holder

/datum/ship_engine/ion/Destroy()
	thruster = null
	. = ..()

/datum/ship_engine/ion/get_status()
	return thruster.get_status()

/datum/ship_engine/ion/get_thrust()
	return thruster.get_thrust()

/datum/ship_engine/ion/burn()
	return thruster.burn()

/datum/ship_engine/ion/set_thrust_limit(new_limit)
	thruster.thrust_limit = new_limit

/datum/ship_engine/ion/get_thrust_limit()
	return thruster.thrust_limit

/datum/ship_engine/ion/is_on()
	return thruster.is_on()

/datum/ship_engine/ion/enabled()
	return thruster.on

/datum/ship_engine/ion/toggle(restarting = FALSE)
	thruster.on = !thruster.on

/datum/ship_engine/ion/can_burn()
	return thruster.is_on()

/obj/machinery/ion_engine
	name = "ion propulsion device"
	desc = "An electric ion drive."
	icon = 'icons/obj/machines/ship_engine.dmi'
	icon_state = "nozzle"
	power_channel = ENVIRON
	idle_power_usage = 100
	anchored = TRUE
	construct_state = /singleton/machine_construction/default/panel_closed
	var/datum/ship_engine/ion/controller
	var/thrust_limit = 1.5
	var/on = 1
	var/burn_cost = 750
	var/generated_thrust = 3.5

/obj/machinery/ion_engine/Initialize(mapload)
	. = ..()
	controller = new(src)
	if(!mapload)
		for(var/obj/overmap/visitable/ship/ship in SSshuttle.ships)
			if(ship.check_ownership(src))
				ship.engines |= controller
				break

/obj/machinery/ion_engine/Destroy()
	QDEL_NULL(controller)
	. = ..()

/obj/machinery/ion_engine/proc/get_status()
	. = list()
	.+= "Location: [get_area(src)]."
	if(!is_powered())
		.+= "Insufficient power to operate."

	. = jointext(.,"<br>")

/obj/machinery/ion_engine/proc/is_on()
	return on && operable() && (power_channel == LOCAL || powered()) && can_use_power_oneoff(burn_cost) <= 0

/obj/machinery/ion_engine/proc/burn(load = 1, quiet = FALSE)
	var/thrust = get_thrust()
	if(thrust <= 0 || load < 1 || use_power_oneoff(burn_cost * load) > 0)
		return 0
	return thrust

/obj/machinery/ion_engine/proc/get_thrust()
	return is_on() ? thrust_limit * generated_thrust : 0

// Fixed-route shuttles and escape pods carry their own cells.
/obj/machinery/ion_engine/pod
	icon = 'icons/turf/shuttle.dmi'
	icon_state = "propulsion"
	density = TRUE
	opacity = TRUE
	idle_power_usage = 0
	power_channel = LOCAL
	uncreated_component_parts = list(
		/obj/item/stock_parts/power/battery = 1,
		/obj/item/cell/standard = 1
	)

/obj/item/stock_parts/circuitboard/engine/ion
	name = "circuit board (ion propulsion device)"
	board_type = "machine"
	icon_state = "mcontroller"
	build_path = /obj/machinery/ion_engine
	origin_tech = list(TECH_POWER = 1, TECH_ENGINEERING = 2)
	req_components = list(
							/obj/item/stack/cable_coil = 2,
							/obj/item/stock_parts/matter_bin = 1,
							/obj/item/stock_parts/capacitor = 2)
