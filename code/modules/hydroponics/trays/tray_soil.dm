/obj/machinery/portable_atmospherics/hydroponics/soil
	name = "soil"
	desc = "A mound of earth. You could plant some seeds here."
	icon_state = "soil"
	density = FALSE
	use_power = POWER_USE_OFF
	stat_immune = MACHINE_STAT_NOINPUT | MACHINE_STAT_NOSCREEN | MACHINE_STAT_NOPOWER
	mechanical = 0
	tray_light = 0

/obj/machinery/portable_atmospherics/hydroponics/soil/use_tool(obj/item/O, mob/living/user, list/click_params)
	if(istype(O,/obj/item/tank))
		return FALSE
	else
		return ..()

/obj/machinery/portable_atmospherics/hydroponics/soil/New()
	..()
	verbs -= /obj/machinery/portable_atmospherics/hydroponics/verb/close_lid_verb
	verbs -= /obj/machinery/portable_atmospherics/hydroponics/verb/setlight

/obj/machinery/portable_atmospherics/hydroponics/soil/Initialize()
	. = ..()
	return INITIALIZE_HINT_LATELOAD

/obj/item/material/minihoe/examine(mob/user, distance)
	. = ..()
	to_chat(user, SPAN_NOTICE("Use on dirt or grass to till a plot, or on a planted bed to remove weeds."))

/obj/item/material/minihoe/use_before(atom/target, mob/living/user, click_parameters)
	if(istype(target, /turf/simulated/floor))
		var/turf/simulated/floor/ground = target
		return ground.till_soil(src, user)
	return ..()

/obj/item/shovel
	var/tilling = FALSE

/obj/item/shovel/attack_self(mob/living/user)
	tilling = !tilling
	to_chat(user, SPAN_NOTICE("You ready \the [src] for [tilling ? "tilling" : "digging"]."))
	return TRUE

/obj/item/shovel/use_before(atom/target, mob/living/user, click_parameters)
	if(tilling && istype(target, /turf/simulated/floor))
		var/turf/simulated/floor/ground = target
		return ground.till_soil(src, user)
	return ..()

/turf/simulated/floor/proc/can_till(mob/user)
	var/surface = trench_surface()
	return (surface == "grass" || surface == "dirt") && !trench && can_entrench(user)

/turf/simulated/floor/proc/till_soil(obj/item/tool, mob/living/user)
	if(!can_till(user))
		to_chat(user, SPAN_WARNING("You need a clear patch of dirt or grass."))
		return TRUE
	user.visible_message(SPAN_NOTICE("\The [user] starts tilling the ground."))
	if(do_after(user, 2 SECONDS, src, DO_PUBLIC_UNIQUE) && user.use_sanity_check(src, tool) && user.get_active_hand() == tool && can_till(user))
		new /obj/machinery/portable_atmospherics/hydroponics/soil/tilled(src)
	return TRUE

/obj/machinery/portable_atmospherics/hydroponics/soil/tilled
	name = "tilled soil"
	waterlevel = 20
	nutrilevel = 3

/obj/machinery/portable_atmospherics/hydroponics/soil/tilled/use_tool(obj/item/O, mob/living/user, list/click_params)
	if(!istype(O, /obj/item/shovel))
		return ..()
	if(seed)
		to_chat(user, SPAN_WARNING("There is still a plant growing here."))
		return TRUE
	if(do_after(user, 2 SECONDS, src, DO_PUBLIC_UNIQUE) && user.use_sanity_check(src, O) && !seed)
		qdel(src)
	return TRUE

// Holder for vine plants.
// Icons for plants are generated as overlays, so setting it to invisible wouldn't work.
// Hence using a blank icon.
/obj/machinery/portable_atmospherics/hydroponics/soil/invisible
	name = "plant"
	desc = null
	icon = 'icons/obj/flora/seeds.dmi'
	icon_state = "blank"
	machine_desc = null
	var/list/connected_zlevels //cached for checking if we someone is obseving us so we should process

/obj/machinery/portable_atmospherics/hydroponics/soil/is_burnable()
	return seed && ..() && seed.get_trait(TRAIT_HEAT_TOLERANCE) < 1000

/obj/machinery/portable_atmospherics/hydroponics/soil/invisible/New(newloc,datum/seed/newseed, start_mature)
	..()
	seed = newseed
	dead = 0
	age = start_mature ? seed.get_trait(TRAIT_MATURATION) : 1
	health = seed.get_trait(TRAIT_ENDURANCE)
	lastcycle = world.time
	pixel_y = rand(-12,12)
	pixel_x = rand(-12,12)
	if(seed)
		name = seed.display_name
	check_health()

/obj/machinery/portable_atmospherics/hydroponics/soil/invisible/use_tool(obj/item/O, mob/living/user, list/click_params)
	if(!seed || !O.edge || user.a_intent != I_HURT)
		return ..()
	var/datum/seed/plant = seed
	if(do_after(user, 2 SECONDS, src, DO_PUBLIC_UNIQUE) && !QDELETED(src) && seed == plant && user.use_sanity_check(src, O))
		var/obj/item/plant_cuttings/P = new(get_turf(src))
		P.SetName("[plant.display_name] cuttings")
		qdel(src)
	return TRUE

/obj/machinery/portable_atmospherics/hydroponics/soil/invisible/Initialize()
	. = ..()
	connected_zlevels = GetConnectedZlevels(z)

/obj/machinery/portable_atmospherics/hydroponics/soil/invisible/Process()
	if(z in GLOB.using_map.station_levels) //plants on station always tick
		return ..()
	if(living_observers_present(connected_zlevels))
		return ..()

/obj/machinery/portable_atmospherics/hydroponics/soil/invisible/remove_dead(mob/user, silent)
	..()
	qdel(src)

/obj/machinery/portable_atmospherics/hydroponics/soil/invisible/harvest()
	..()
	if(!seed) // Repeat harvests are a thing.
		qdel(src)

/obj/machinery/portable_atmospherics/hydroponics/soil/invisible/die()
	qdel(src)

/obj/machinery/portable_atmospherics/hydroponics/soil/invisible/Process()
	if(!seed)
		qdel(src)
		return
	..()

/obj/machinery/portable_atmospherics/hydroponics/soil/invisible/Destroy()
	// Check if we're masking a decal that needs to be visible again.
	for(var/obj/vine/plant in get_turf(src))
		if(plant.invisibility == INVISIBILITY_MAXIMUM)
			plant.set_invisibility(initial(plant.invisibility))
	. = ..()
