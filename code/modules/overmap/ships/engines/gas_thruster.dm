// Hull-mounted drives also seal the engine compartment.
/obj/machinery/ion_engine/hull
	name = "ion thruster"
	opacity = TRUE
	density = TRUE
	atmos_canpass = CANPASS_NEVER
	thrust_limit = 1
	power_channel = EQUIP

/obj/machinery/ion_engine/hull/Initialize()
	. = ..()
	update_nearby_tiles(need_rebuild = TRUE)

/obj/machinery/ion_engine/hull/Destroy()
	update_nearby_tiles()
	return ..()

/obj/machinery/ion_engine/hull/dauntless
	base_type = /obj/machinery/ion_engine/hull
	generated_thrust = 0.2
	burn_cost = 5000
	idle_power_usage = 5800

/obj/machinery/ion_engine/hull/burn(load = 1, quiet = FALSE)
	. = ..()
	if(!.)
		return
	if(!quiet)
		playsound(loc, 'sound/machines/thruster.ogg', 100 * thrust_limit, 0, world.view * 4, 0.1)
	var/turf/exhaust = get_step(src, reverse_direction(dir))
	if(exhaust)
		new /obj/engine_exhaust(exhaust, dir)

/obj/engine_exhaust
	name = "engine exhaust"
	icon = 'icons/obj/machines/ship_engine.dmi'
	icon_state = "nozzle_burn"
	light_color = "#00a2ff"
	anchored = TRUE

/obj/engine_exhaust/New(turf/nloc, ndir)
	..(nloc)
	nloc.hotspot_expose(1000,125)
	set_light(4, 0.5)
	set_dir(ndir)
	spawn(20)
		qdel(src)

/obj/item/stock_parts/circuitboard/engine/ion/hull
	name = "circuit board (hull ion thruster)"
	build_path = /obj/machinery/ion_engine/hull
