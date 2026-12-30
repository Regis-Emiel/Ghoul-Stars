/obj/machinery/computer/ship/sensors/skrell
	construct_state = /singleton/machine_construction/default/panel_closed/computer/no_deconstruct
	base_type = /obj/machinery/computer/ship/sensors
	print_language = LANGUAGE_TAU

// This is an absolutely stupid machine. Basically the same as the debug one with some alterations.
// It is a placeholder for a proper reactor setup (probably a RUST descendant)
/obj/machinery/power/skrell_reactor
	name = "\improper Tau fusion stack"
	desc = "A tall, gleaming assemblage of advanced alien machinery. It hums and crackles with restrained power."
	icon = 'icons/obj/machines/power/fusion_core.dmi'
	icon_state = "core1"
	color = COLOR_PURPLE
	var/on = TRUE
	var/output_power = 15000 KILOWATTS
	var/image/field_image

/obj/machinery/power/skrell_reactor/attack_hand(mob/user)
	. = ..()

	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		if(H.species.name != SPECIES_TAU)
			to_chat(H, SPAN_WARNING("You have no idea how to use \the [src]."))
			return

	user.visible_message(SPAN_NOTICE("\The [user] switches \the [src] [on ? "off" : "on"]."))
	on = !on
	update_icon()

/obj/machinery/power/skrell_reactor/on_update_icon()
	if(!field_image)
		field_image = image(icon = 'icons/obj/machines/power/fusion_core.dmi', icon_state = "emfield_s1")
		field_image.color = COLOR_CYAN
		field_image.alpha = 50
		field_image.layer = SINGULARITY_LAYER
		field_image.appearance_flags |= RESET_COLOR
		field_image.SetTransform(scale = 3)

	if(on)
		AddOverlays(field_image)
		set_light(6, 0.8, l_color = COLOR_CYAN)
		icon_state = "core1"
	else
		CutOverlays(field_image)
		set_light(0)
		icon_state = "core0"

/obj/machinery/power/skrell_reactor/Initialize()
	. = ..()
	update_icon()

/obj/machinery/power/skrell_reactor/Process()
	if(on)
		add_avail(output_power)

/obj/machinery/light/tau/scout
	icon = 'icons/map_project/port/tau_scout.dmi'
	desc = "A segmented light strip set into a white ceramic housing."

/singleton/flooring/reinforced/shuttle/scout
	icon = 'icons/map_project/port/tau_scout.dmi'
	icon_base = "deck"

/turf/simulated/floor/shuttle/black/scout
	icon = 'icons/map_project/port/tau_scout.dmi'
	icon_state = "deck"
	initial_flooring = /singleton/flooring/reinforced/shuttle/scout

/singleton/flooring/reinforced/shuttle/scout/white
	icon_base = "white"

/turf/simulated/floor/tiled/tau/scout/white
	icon = 'icons/map_project/port/tau_scout.dmi'
	icon_state = "white"
	initial_flooring = /singleton/flooring/reinforced/shuttle/scout/white

/singleton/flooring/reinforced/shuttle/scout/red
	icon_base = "red"

/turf/simulated/floor/tiled/tau/scout/red
	icon = 'icons/map_project/port/tau_scout.dmi'
	icon_state = "red"
	initial_flooring = /singleton/flooring/reinforced/shuttle/scout/red

/singleton/flooring/reinforced/shuttle/scout/green
	icon_base = "green"

/turf/simulated/floor/tiled/tau/scout/green
	icon = 'icons/map_project/port/tau_scout.dmi'
	icon_state = "green"
	initial_flooring = /singleton/flooring/reinforced/shuttle/scout/green

/singleton/flooring/reinforced/shuttle/scout/orange
	icon_base = "orange"

/turf/simulated/floor/tiled/tau/scout/orange
	icon = 'icons/map_project/port/tau_scout.dmi'
	icon_state = "orange"
	initial_flooring = /singleton/flooring/reinforced/shuttle/scout/orange

/singleton/flooring/reinforced/shuttle/scout/blue
	icon_base = "blue"

/turf/simulated/floor/tiled/tau/scout/blue
	icon = 'icons/map_project/port/tau_scout.dmi'
	icon_state = "blue"
	initial_flooring = /singleton/flooring/reinforced/shuttle/scout/blue
