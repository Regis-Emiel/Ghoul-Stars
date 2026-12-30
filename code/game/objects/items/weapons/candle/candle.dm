/obj/item/flame/candle
	name = "candle"
	desc = "A small pillar candle. Its specially-formulated fuel-oxidizer wax mixture allows continued combustion in airless environments."
	icon = 'icons/map_project/port/temperance.dmi'
	icon_state = "candle1"
	item_state = "candle1"
	w_class = ITEM_SIZE_TINY
	light_color = "#e09d37"

	var/available_colours = list(COLOR_ORANGE, COLOR_YELLOW)
	var/wax
	var/burn_time
	var/last_burn
	var/stage = 1
	var/icon_set = "candle"
	var/candle_range = CANDLE_LUM
	var/candle_power

/obj/item/flame/candle/Initialize()
	if(!burn_time)
		burn_time = rand(12 HOURS, 18 HOURS)
	wax = burn_time
	if(available_colours)
		color = pick(available_colours)
	. = ..()

/obj/item/flame/candle/on_update_icon()
	icon_state = "[icon_set][stage]"
	ClearOverlays()
	if(lit)
		AddOverlays(overlay_image(icon, "[icon_state]_lit", flags=RESET_COLOR))

/obj/item/flame/candle/use_tool(obj/item/tool, mob/living/user, list/click_params)
	// Light the candle
	if (isFlameOrHeatSource(tool))
		if (lit)
			USE_FEEDBACK_FAILURE("\The [src] is already lit.")
			return TRUE
		light()
		user.visible_message(
			SPAN_NOTICE("\The [user] lights \a [src] with \a [tool]."),
			SPAN_NOTICE("You light \the [src] with \the [tool].")
		)
		return TRUE

	return ..()

/obj/item/flame/candle/proc/light()
	if (!lit)
		lit = TRUE
		last_burn = world.time
		update_icon()
		set_light(candle_range, candle_power)
		START_PROCESSING(SSobj, src)

/obj/item/flame/candle/Process()
	if(!lit || !consume_wax())
		return
	if(istype(loc, /turf)) //start a fire if possible
		var/turf/T = loc
		T.hotspot_expose(700, 5)

/obj/item/flame/candle/proc/consume_wax()
	wax -= world.time - last_burn
	last_burn = world.time
	if(wax <= 0)
		var/obj/item/trash/candle/C = new(istype(loc, /obj/item/melee/whip/censer) ? get_turf(src) : loc)
		C.color = color
		C.icon = icon
		C.icon_state = "[icon_set]4"
		qdel(src)
		return FALSE
	var/next_stage = wax > burn_time * 2 / 3 ? 1 : (wax > burn_time / 3 ? 2 : 3)
	if(next_stage != stage)
		stage = next_stage
		update_icon()
	return TRUE

/obj/item/flame/candle/attack_self(mob/user as mob)
	if(lit)
		extinguish(user)

/obj/item/flame/candle/extinguish(mob/user, no_message)
	if(lit && !consume_wax())
		return
	. = ..()
	set_light(0)
	update_icon()

/obj/item/storage/candle_box
	name = "candle pack"
	desc = "A pack of unscented candles in a variety of colours."
	icon = 'icons/obj/candle.dmi'
	icon_state = "candlebox"
	throwforce = 2
	w_class = ITEM_SIZE_SMALL
	max_w_class = ITEM_SIZE_TINY
	max_storage_space = 7
	slot_flags = SLOT_BELT

	startswith = list(/obj/item/flame/candle = 15)
