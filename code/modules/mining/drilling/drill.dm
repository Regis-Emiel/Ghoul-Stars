/obj/machinery/mining
	icon = 'icons/obj/machines/mining/mining_drill.dmi'
	anchored = FALSE
	use_power = POWER_USE_OFF
	density = TRUE
	layer = ABOVE_HUMAN_LAYER
	construct_state = /singleton/machine_construction/default/panel_closed
	uncreated_component_parts = null

/obj/machinery/mining/drill
	name = "portable mining drill"
	desc = "A heavy auger with folding steel feet and a phoron burner."
	icon_state = "mining_drill"
	init_flags = 0
	interact_offline = TRUE
	base_type = /obj/machinery/mining/drill
	machine_name = "portable mining drill"
	machine_desc = "A planetary drill with integral supports. Two sheets of phoron fuel six minutes of drilling."
	var/const/cuts_per_sheet = 12
	var/const/cuts_per_run = 24
	var/const/cut_time = 15 SECONDS
	var/const/cooling_time = 4 MINUTES
	var/fuel = 0
	var/cuts = 0
	var/cool_until = 0
	var/next_cut = 0
	var/turf/drill_site
	var/static/list/ore_weights = list(
		/obj/item/ore/iron = 410,
		/obj/item/ore/coal = 200,
		/obj/item/ore/uranium = 180,
		/obj/item/ore/phoron = 120,
		/obj/item/ore/aluminium = 60,
		/obj/item/ore/glass = 20,
		/obj/item/ore/silver = 5,
		/obj/item/ore/gold = 4,
		/obj/item/ore/diamond = 1
	)

/obj/machinery/mining/drill/proc/site_error()
	var/dwarf_surface = istype(loc, /turf/simulated/floor/asteroid) && istype(map_sectors["[z]"], /obj/overmap/visitable/sector/away)
	if(!istype(loc, /turf/simulated/floor) || (!planet_for_level(z) && !dwarf_surface))
		return "Move the drill onto a planet's surface."
	for(var/turf/T in range(5, src))
		if(istype(T, /turf/simulated/wall) || istype(T, /turf/unsimulated/wall))
			return "Move the drill more than five tiles from the nearest wall."

/obj/machinery/mining/drill/proc/next_step()
	if(world.time < cool_until)
		return "The drill has overheated and needs [ceil((cool_until - world.time) / 10)] more seconds to cool."
	if(drill_site)
		return "Click to stop the drill ([cuts]/[cuts_per_run] cuts, fuel for [fuel] more)."
	if(panel_open || reason_broken)
		return "Check the drill's components and close the service panel."
	if(!anchored)
		return "Use a wrench to unfold the supports on a planet."
	var/problem = site_error()
	if(problem)
		return problem
	if(!fuel)
		return "The drill is braced and needs phoron (plasma sheets) for fuel."
	return "Click to start the braced drill ([cuts]/[cuts_per_run] cuts, fuel for [fuel] more)."

/obj/machinery/mining/drill/examine(mob/user)
	. = ..()
	to_chat(user, SPAN_NOTICE(next_step()))

/obj/machinery/mining/drill/use_tool(obj/item/tool, mob/living/user, list/click_params)
	if(isWrench(tool) && !panel_open)
		if(drill_site)
			to_chat(user, SPAN_WARNING("Stop the drill before folding the supports."))
			return TRUE
		var/was_anchored = anchored
		var/turf/site = get_turf(src)
		var/problem = anchored ? null : site_error()
		if(problem)
			to_chat(user, SPAN_WARNING(problem))
			return TRUE
		playsound(src, 'sound/items/Ratchet.ogg', 50, TRUE)
		if(!do_after(user, 2 SECONDS, src, DO_PUBLIC_UNIQUE) || !user.use_sanity_check(src, tool))
			return TRUE
		if(drill_site || loc != site || panel_open || was_anchored != anchored)
			return TRUE
		problem = anchored ? null : site_error()
		if(problem)
			to_chat(user, SPAN_WARNING(problem))
			return TRUE
		anchored = !anchored
		update_icon()
		to_chat(user, SPAN_NOTICE(next_step()))
		return TRUE

	if(istype(tool, /obj/item/stack/material/phoron))
		if(!anchored || drill_site || panel_open || reason_broken || world.time < cool_until)
			to_chat(user, SPAN_NOTICE(next_step()))
			return TRUE
		var/obj/item/stack/material/phoron/stack = tool
		var/sheets = min(stack.get_amount(), floor((cuts_per_run - fuel) / cuts_per_sheet))
		if(sheets > 0 && stack.use(sheets))
			fuel += sheets * cuts_per_sheet
			update_icon()
		to_chat(user, SPAN_NOTICE(next_step()))
		return TRUE
	if(istype(tool, /obj/item/stack/material) || istype(tool, /obj/item/ore) || istype(tool, /obj/item/cell))
		to_chat(user, SPAN_WARNING("The burner only accepts phoron (plasma sheets)."))
		return TRUE
	return ..()

/obj/machinery/mining/drill/cannot_transition_to(state_path)
	if(drill_site || world.time < cool_until)
		return SPAN_WARNING("Wait until the drill has stopped and cooled.")
	return ..()

/obj/machinery/mining/drill/physical_attack_hand(mob/user)
	if(drill_site)
		stop_drilling()
	else if(anchored && fuel && world.time >= cool_until && !panel_open && !reason_broken && !site_error())
		drill_site = loc
		next_cut = world.time + cut_time
		START_PROCESSING_MACHINE(src, MACHINERY_PROCESS_SELF)
		update_icon()
		to_chat(user, SPAN_NOTICE("The auger bites into the ground. Put an ore box alongside to catch the ore."))
		return TRUE
	to_chat(user, SPAN_NOTICE(next_step()))
	return TRUE

/obj/machinery/mining/drill/proc/stop_drilling()
	drill_site = null
	next_cut = 0
	STOP_PROCESSING_MACHINE(src, MACHINERY_PROCESS_SELF)
	update_icon()

/obj/machinery/mining/drill/Process()
	if(!drill_site)
		stop_drilling()
		return
	if(world.time < next_cut)
		return
	if(!anchored || loc != drill_site || reason_broken || panel_open || !fuel || site_error())
		stop_drilling()
		visible_message(SPAN_WARNING("\The [src] stops drilling."))
		return

	next_cut = max(next_cut + cut_time, world.time + 1)
	fuel--
	cuts++
	var/ore = pickweight(ore_weights)
	var/obj/structure/ore_box/box
	for(var/obj/structure/ore_box/B in orange(1, src))
		if(Adjacent(B))
			box = B
			break
	if(box)
		new ore(box)
		box.update_ore_count()
	else
		new ore(drill_site)

	if(cuts >= cuts_per_run)
		cool_until = world.time + cooling_time
		cuts = 0
		stop_drilling()
		visible_message(SPAN_WARNING("\The [src] overheats and shuts down for four minutes."))
		addtimer(new Callback(src, PROC_REF(finish_cooling)), cooling_time)
	else if(!fuel)
		stop_drilling()
		visible_message(SPAN_NOTICE("\The [src] runs out of phoron."))
	else
		update_icon()

/obj/machinery/mining/drill/proc/finish_cooling()
	if(world.time >= cool_until)
		update_icon()

/obj/machinery/mining/drill/on_update_icon()
	ClearOverlays()
	icon_state = anchored ? "mining_drill_braced" : "mining_drill"
	if(panel_open)
		AddOverlays("mining_drill_panel")
	if(world.time < cool_until)
		AddOverlays(emissive_appearance(icon, "mining_drill_lights_error"))
		AddOverlays("mining_drill_lights_error")
	else if(drill_site)
		AddOverlays("mining_drill_active")
		var/status = clamp(floor(cuts * 4 / cuts_per_run), 0, 3)
		AddOverlays(emissive_appearance(icon, "mining_drill_lights_[status]"))
		AddOverlays("mining_drill_lights_[status]")
