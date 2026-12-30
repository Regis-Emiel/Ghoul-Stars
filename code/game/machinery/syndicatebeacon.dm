////////////////////////////////////////
//Singularity beacon
////////////////////////////////////////
/obj/machinery/power/singularity_beacon
	name = "ominous beacon"
	desc = "This looks suspicious..."
	icon = 'icons/map_project/furniture_and_decor.dmi'
	icon_state = "lifeweb-bath"

	anchored = FALSE
	density = TRUE
	layer = BASE_ABOVE_OBJ_LAYER //so people can't hide it and it's REALLY OBVIOUS

	var/active = 0

/obj/machinery/power/singularity_beacon/proc/Activate(mob/user = null)
	if(surplus() < 1500)
		if(user) to_chat(user, SPAN_NOTICE("The connected wire doesn't have enough current."))
		return
	for(var/obj/singularity/singulo in world)
		if(singulo.z == z)
			singulo.target = src
	active = 1

	START_PROCESSING_MACHINE(src, MACHINERY_PROCESS_SELF)
	if(user)
		to_chat(user, SPAN_NOTICE("You activate the beacon."))


/obj/machinery/power/singularity_beacon/proc/Deactivate(mob/user = null)
	for(var/obj/singularity/singulo in world)
		if(singulo.target == src)
			singulo.target = null
	active = 0
	if(user)
		to_chat(user, SPAN_NOTICE("You deactivate the beacon."))


/obj/machinery/power/singularity_beacon/physical_attack_hand(mob/user)
	. = TRUE
	if(anchored)
		if(active)
			Deactivate(user)
		else
			Activate(user)
	else
		to_chat(user, SPAN_DANGER("You need to screw the beacon to the floor first!"))

/obj/machinery/power/singularity_beacon/use_tool(obj/item/W, mob/living/user, list/click_params)
	if(isScrewdriver(W))
		if(active)
			to_chat(user, SPAN_DANGER("You need to deactivate the beacon first!"))
			return TRUE

		if(anchored)
			anchored = FALSE
			to_chat(user, SPAN_NOTICE("You unscrew the beacon from the floor."))
			disconnect_from_network()
			return TRUE
		else
			if(!connect_to_network())
				to_chat(user, "This device must be placed over an exposed cable.")
				return TRUE
			anchored = TRUE
			to_chat(user, SPAN_NOTICE("You screw the beacon to the floor and attach the cable."))
			return TRUE

	return ..()


/obj/machinery/power/singularity_beacon/Destroy()
	if(active)
		Deactivate()
	..()

//stealth direct power usage
/obj/machinery/power/singularity_beacon/Process()
	if(!active)
		return PROCESS_KILL
	if(draw_power(1500) < 1500)
		Deactivate()

/obj/machinery/power/singularity_beacon/syndicate
	icon_state = "lifeweb-bath"
