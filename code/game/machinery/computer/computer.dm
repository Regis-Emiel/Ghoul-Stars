/obj/machinery/computer
	name = "cogitator"
	icon = 'icons/map_project/port/is12_cogitators.dmi'
	icon_state = "computer"
	density = TRUE
	anchored = TRUE
	idle_power_usage = 50
	active_power_usage = 100
	construct_state = /singleton/machine_construction/default/panel_closed/computer
	uncreated_component_parts = null
	stat_immune = 0
	frame_type = /obj/machinery/constructable_frame/computerframe/deconstruct
	var/processing = 0

	health_max = 400
	damage_hitsound = 'sound/weapons/smash.ogg'

	var/icon_keyboard = "generic_key"
	var/icon_screen = "generic"
	var/light_power_on = 1
	var/light_range_on = 2
	var/overlay_layer
	var/broken = "broken" // Used for warhammer terminal icons only. DW if messing with default ss13 terminals, this is ignored.
	atom_flags = ATOM_FLAG_NO_TEMP_CHANGE | ATOM_FLAG_CLIMBABLE
	clicksound = "keyboard"

// Standalone housings for mapped cogitators with integral keyboards.
/obj/machinery/computer/compact_cogitator
	name = "compact cogitator"
	icon = 'icons/map_project/port/is12_terminals.dmi'
	icon_state = "console"
	icon_screen = null
	icon_keyboard = null
	broken = "console"

/obj/machinery/computer/compact_cogitator/archival
	name = "archival cogitator"
	icon_state = "oldcomp"
	broken = "oldcomp_broken"

/obj/machinery/computer/New()
	overlay_layer = layer
	..()

/obj/machinery/computer/Initialize()
	. = ..()
	update_icon()

/obj/machinery/computer/can_damage_health(damage, damage_type)
	if (!can_use_tools)
		return FALSE
	. = ..()

/obj/machinery/computer/on_death()
	..()
	visible_message(SPAN_WARNING("\The [src] breaks!"))

/obj/machinery/computer/on_update_icon()
	var/glowing = update_glow()
	ClearOverlays()
	icon = initial(icon)
	icon_state = initial(icon_state)

	if(initial(icon_state) == "computer")
		var/integral_keys = icon == 'icons/map_project/port/is12_cogitators.dmi' || icon == 'icons/map_project/port/tau_console.dmi'
		if(reason_broken & MACHINE_BROKEN_NO_PARTS)
			icon_state = "wired"
			var/screen = get_component_of_type(/obj/item/stock_parts/console_screen)
			var/keyboard = get_component_of_type(/obj/item/stock_parts/keyboard)
			if(screen)
				AddOverlays("comp_screen")
			if(keyboard)
				AddOverlays(integral_keys || !icon_keyboard ? "keyboard" : "[icon_keyboard]_off")
			return

		// The keyboard is part of the housing. Only the screen lights up.
		if(integral_keys)
			if(MACHINE_IS_BROKEN(src))
				AddOverlays(image(icon, "computer_broken", overlay_layer))
			else if(is_powered() && icon_screen)
				AddOverlays(get_screen_overlay())
				if(glowing)
					AddOverlays(emissive_appearance(icon, icon_screen))
			return

		// Modular monitors join adjacent housings of the same kind.
		var/append_string = ""
		var/left = turn(dir, 90)
		var/right = turn(dir, -90)
		var/turf/L = get_step(src, left)
		var/turf/R = get_step(src, right)
		var/obj/machinery/computer/LC = locate() in L
		var/obj/machinery/computer/RC = locate() in R
		if(LC && LC.dir == dir && initial(LC.icon) == icon && initial(LC.icon_state) == "computer")
			append_string += "_L"
		if(RC && RC.dir == dir && initial(RC.icon) == icon && initial(RC.icon_state) == "computer")
			append_string += "_R"
		icon_state = "computer[append_string]"
		if(!is_powered())
			if(icon_keyboard)
				AddOverlays(image(icon,"[icon_keyboard]_off", overlay_layer))
			return

		if(MACHINE_IS_BROKEN(src))
			AddOverlays(image(icon,"[icon_state]_broken", overlay_layer))
		else
			AddOverlays(get_screen_overlay())

		AddOverlays(get_keyboard_overlay())
		return

	if(MACHINE_IS_BROKEN(src))
		icon_state = broken

/obj/machinery/computer/proc/get_screen_overlay()
	return overlay_image(icon,icon_screen)

/obj/machinery/computer/proc/get_keyboard_overlay()
	if(icon_keyboard)
		return overlay_image(icon, icon_keyboard, overlay_layer)

/obj/machinery/computer/proc/decode(text)
	// Adds line breaks
	text = replacetext(text, "\n", "<BR>")
	return text

/**
 * Makes the cogitator emit light if the screen is on.
 * Returns TRUE if the screen is on, otherwise FALSE.
 */
/obj/machinery/computer/proc/update_glow()
	if (operable())
		set_light(light_range_on, light_power_on, light_color)
		return TRUE
	else
		set_light(0)
		return FALSE

/obj/machinery/computer/dismantle(mob/user)
	if(MACHINE_IS_BROKEN(src))
		to_chat(user, SPAN_NOTICE("The broken glass falls out."))
		for(var/obj/item/stock_parts/console_screen/screen in component_parts)
			qdel(screen)
			new /obj/item/material/shard(loc)
	else
		to_chat(user, SPAN_NOTICE("You disconnect the monitor."))
	return ..()
