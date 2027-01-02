/obj/screen/poise
	name = "Poise"
	screen_loc = "EAST,NORTH-14"
	icon = 'icons/map_project/port/poise.dmi'
	icon_state = "poise0"
	mouse_opacity = 0
	var/last_value = -1
	var/last_stage = 0

/obj/screen/poise/proc/refresh(mob/living/owner)
	var/value = ceil(owner.get_poise())
	if(value == last_value)
		return
	var/stage = value > 75 ? 1 : (value > 50 ? 2 : (value > 25 ? 3 : (value ? 4 : 5)))
	var/static/list/colours = list("#eee9da", "#ffeb94", "#ffbd42", "#ff823d", "#ff4141")
	icon_state = "poise[10 - ceil(value / 10)]"
	color = colours[stage]
	if(last_stage && stage > last_stage)
		animate(src, alpha = 100, time = 1)
		animate(alpha = 255, time = 2)
	last_stage = stage
	last_value = value

/obj/screen/warp_power
	name = "Power"
	screen_loc = ui_power
	color = list(0,0,1, 0,1,0, 1,0,0)

/obj/screen/warp_power/proc/refresh(mob/living/owner)
	if(!owner.max_warp_power)
		screen_loc = null
		return
	screen_loc = initial(screen_loc)
	icon_state = "stamina[10 - ceil(10 * owner.warp_power_fraction())]"
	SetName("Power ([owner.warp_power]/[owner.max_warp_power])")

/mob/living/carbon/human/hud_type = /datum/hud/human

/datum/hud/proc/add_hud_background(ui_style)
	var/static/list/bars = list(
		"EAST+1,SOUTH to EAST+1,NORTH" = SOUTH,
		"WEST,SOUTH-1 to EAST,SOUTH-1" = WEST,
		"WEST,SOUTH-2 to EAST,SOUTH-2" = WEST,
		"EAST+1,NORTH-16" = SOUTH,
		"EAST+1,NORTH-15" = SOUTH
	)
	for(var/position in bars)
		var/obj/screen/bar = new
		bar.dir = bars[position]
		bar.icon = ui_style
		bar.icon_state = "bg"
		bar.screen_loc = position
		bar.layer = UNDER_HUD_LAYER
		adding += bar

/datum/hud/human
	var/list/xenos_vision

/datum/hud/human/proc/refresh_xenos_hud(brood)
	var/mob/living/carbon/human/H = mymob
	if(!H?.client || istype(H.species.hud, /datum/hud_data/chimera))
		return
	var/tint
	if(H.is_purestrain())
		tint = "#8536cb"
	else if(istype(H.species, /datum/species/ork))
		tint = "#69942b"
	else if(brood && !istype(H.species, /datum/species/kroot))
		tint = "#a65789"
	if(!tint && !xenos_vision)
		return

	var/style = tint ? 'icons/map_project/port/xenos_hud.dmi' : 'icons/mob/screen/screen_neo.dmi'
	// Include hidden gear and aiming controls even when they aren't on screen.
	var/list/controls = adding + other + hotkeybuttons + list(
		H.healths, H.oxygen, H.toxin, H.fire, H.pressure, H.bodytemp, H.internals,
		H.nutrition_icon, H.hydration_icon, H.rest, H.gun_setting_icon,
		H.item_use_icon, H.gun_move_icon, H.radio_use_icon
	)
	for(var/obj/screen/control in controls)
		if(control.icon == 'icons/mob/screen/screen_neo.dmi' || control.icon == 'icons/map_project/port/xenos_hud.dmi')
			control.icon = style
	poise_bar.icon = tint ? 'icons/map_project/port/xenos_poise.dmi' : 'icons/map_project/port/poise.dmi'
	H.zone_sel.icon = tint ? 'icons/map_project/port/xenos_target.dmi' : 'icons/mob/puppet_new.dmi'
	add_inventory_overlay()

	if(xenos_vision)
		H.client.screen -= xenos_vision
		xenos_vision = null
	else
		H.client.screen -= H.noise2
	if(tint)
		xenos_vision = monster_vision(tint)
		H.client.screen |= xenos_vision
	else
		H.noise2 = new /obj/screen/fullscreen/noise2()
		H.noise2.icon_state = "[rand(1,9)]j"
		H.client.screen |= H.noise2

/datum/hud/human/FinalizeInstantiation(ui_style='icons/mob/screen1_White.dmi', ui_color = "#ffffff", ui_alpha = 255)
	var/mob/living/carbon/human/target = mymob
	var/datum/hud_data/hud_data
	if(!istype(target))
		hud_data = new()
	else
		hud_data = target.species.hud

	var/monster = istype(hud_data, /datum/hud_data/chimera)
	ui_style = monster ? 'icons/map_project/port/monster_hud.dmi' : 'icons/mob/screen/screen_neo.dmi'

	adding = list()
	other = list()
	hotkeybuttons = list() //These can be disabled for hotkey users
	mymob.using_alt_hud = 1

	var/list/hud_elements = list()
	var/obj/screen/using
	var/obj/screen/inventory/inv_box

	stamina_bar = new
	stamina_bar.icon = ui_style
	// The Eipharius frames have ENERGY baked into them.
	stamina_bar.AddOverlays(image('icons/screen/stamina_label.png'))
	adding += stamina_bar

	poise_bar = new
	poise_bar.refresh(target)
	adding += poise_bar

	power_bar = new
	power_bar.icon = ui_style
	power_bar.AddOverlays(image('icons/screen/power_label.png'))
	power_bar.refresh(target)
	adding += power_bar

	if(!monster)
		add_hud_background(ui_style)

	// Draw the various inventory equipment slots.
	var/has_hidden_gear
	for(var/gear_slot in hud_data.gear)

		inv_box = new /obj/screen/inventory()
		inv_box.icon = ui_style
		inv_box.color = ui_color
		inv_box.alpha = ui_alpha

		var/list/slot_data =  hud_data.gear[gear_slot]
		inv_box.SetName(gear_slot)
		inv_box.screen_loc =  slot_data["loc"]
		inv_box.slot_id =     slot_data["slot"]
		inv_box.icon_state =  slot_data["state"]

		if(slot_data["dir"])
			inv_box.set_dir(slot_data["dir"])

		if(slot_data["toggle"])
			src.other += inv_box
			has_hidden_gear = 1
		else
			src.adding += inv_box
		src.all_inv += inv_box

	add_inventory_overlay()

	if(has_hidden_gear)
		using = new /obj/screen()
		using.SetName("toggle")
		using.icon = ui_style
		using.icon_state = "other"
		using.screen_loc = "SOUTH,4"
		using.color = ui_color
		using.alpha = ui_alpha
		//src.adding += using

	// Draw the attack intent dialogue.
	if(hud_data.has_a_intent)

		using = new /obj/screen/intent()
		using.icon = ui_style
		src.adding += using
		action_intent = using
		fixed_intent_loc = using.screen_loc

		hud_elements |= using

	if(hud_data.has_m_intent)
		using = new /obj/screen/movement()
		using.SetName("movement method")
		using.icon = ui_style
		using.icon_state = mymob.move_intent.hud_icon_state
		using.screen_loc = ui_movi
		using.color = ui_color
		using.alpha = ui_alpha
		src.adding += using
		move_intent = using

	if(hud_data.has_drop)
		using = new /obj/screen()
		using.SetName("drop")
		using.icon = ui_style
		using.icon_state = "act_drop"
		using.screen_loc = monster ? "WEST+3,SOUTH" : ui_dropbutton
		using.color = ui_color
		using.alpha = ui_alpha
		src.hotkeybuttons += using

	if(hud_data.has_hands)

		using = new /obj/screen()
		using.SetName("equip")
		using.icon = ui_style
		using.icon_state = "act_equip"
		using.screen_loc = monster ? null : ui_equip
		using.color = ui_color
		using.alpha = ui_alpha
		src.adding += using

		inv_box = new /obj/screen/inventory()
		inv_box.SetName("r_hand")
		inv_box.icon = ui_style
		inv_box.icon_state = "r_hand_inactive"
		if(mymob && !mymob.hand && !target.mech_selected)
			inv_box.icon_state = "r_hand_active"
		inv_box.screen_loc = hud_data.right_hand_loc
		inv_box.slot_id = slot_r_hand
		inv_box.color = ui_color
		inv_box.alpha = ui_alpha

		src.r_hand_hud_object = inv_box
		src.adding += inv_box

		inv_box = new /obj/screen/inventory()
		inv_box.SetName("l_hand")
		inv_box.icon = ui_style
		inv_box.icon_state = "l_hand_inactive"
		if(mymob && mymob.hand && !target.mech_selected)
			inv_box.icon_state = "l_hand_active"
		inv_box.screen_loc = hud_data.left_hand_loc
		inv_box.slot_id = slot_l_hand
		inv_box.color = ui_color
		inv_box.alpha = ui_alpha
		src.l_hand_hud_object = inv_box
		src.adding += inv_box
		if(mymob.is_purestrain())
			l_hand_hud_object.icon = 'icons/map_project/port/plague.dmi'
			r_hand_hud_object.icon = 'icons/map_project/port/plague.dmi'
			l_hand_hud_object.icon_state = "nid_[l_hand_hud_object.icon_state]"
			r_hand_hud_object.icon_state = "nid_[r_hand_hud_object.icon_state]"

		using = new /obj/screen/inventory()
		using.SetName("hand")
		using.dir = NORTH
		using.icon = ui_style
		using.icon_state = "hand"
		using.screen_loc = monster ? "WEST+1,SOUTH" : ui_swaphand1
		using.color = ui_color
		using.alpha = ui_alpha
		src.swaphands_hud_object = using
		src.adding += using

	if(hud_data.has_resist)
		using = new /obj/screen()
		using.SetName("resist")
		using.icon = ui_style
		using.icon_state = "act_resist"
		using.screen_loc = monster ? "EAST-3,SOUTH" : ui_resist
		using.color = ui_color
		using.alpha = ui_alpha
		src.hotkeybuttons += using

	if(hud_data.has_throw)
		mymob.throw_icon = new /obj/screen()
		mymob.throw_icon.icon = ui_style
		mymob.throw_icon.icon_state = "act_throw_off"
		mymob.throw_icon.SetName("throw")
		mymob.throw_icon.screen_loc = monster ? "WEST+3,SOUTH" : ui_dropbutton
		mymob.throw_icon.color = ui_color
		mymob.throw_icon.alpha = ui_alpha
		src.hotkeybuttons += mymob.throw_icon
		hud_elements |= mymob.throw_icon

		mymob.pullin = new /obj/screen()
		mymob.pullin.icon = ui_style
		mymob.pullin.icon_state = "pull0"
		mymob.pullin.SetName("pull")
		mymob.pullin.screen_loc = ui_pull
		src.hotkeybuttons += mymob.pullin
		hud_elements |= mymob.pullin

	if(hud_data.has_internals)
		mymob.internals = new /obj/screen()
		mymob.internals.icon = ui_style
		mymob.internals.icon_state = "internal0"
		mymob.internals.SetName("internal")
		mymob.internals.screen_loc = ui_internal
		hud_elements |= mymob.internals

	if(hud_data.has_warnings)
		mymob.healths = new /obj/screen()
		mymob.healths.icon = ui_style
		mymob.healths.icon_state = "health0"
		mymob.healths.SetName("health")
		mymob.healths.screen_loc = ui_health
		hud_elements |= mymob.healths

		mymob.oxygen = new /obj/screen/oxygen()
		mymob.oxygen.icon = ui_style
		mymob.oxygen.icon_state = "oxy0"
		mymob.oxygen.SetName("oxygen")
		mymob.oxygen.screen_loc = ui_oxygen
		hud_elements |= mymob.oxygen

		mymob.toxin = new /obj/screen/toxins()
		mymob.toxin.icon = ui_style
		mymob.toxin.icon_state = "tox0"
		mymob.toxin.SetName("toxin")
		mymob.toxin.screen_loc = ui_toxin
		hud_elements |= mymob.toxin

		mymob.fire = new /obj/screen()
		mymob.fire.icon = ui_style
		mymob.fire.icon_state = "fire0"
		mymob.fire.SetName("fire")
		mymob.fire.screen_loc = ui_fire
		hud_elements |= mymob.fire

	if(hud_data.has_pressure)
		mymob.pressure = new /obj/screen/pressure()
		mymob.pressure.icon = ui_style
		mymob.pressure.icon_state = "pressure0"
		mymob.pressure.SetName("pressure")
		mymob.pressure.screen_loc = ui_pressure
		hud_elements |= mymob.pressure

	if(hud_data.has_bodytemp)
		mymob.bodytemp = new /obj/screen/bodytemp()
		mymob.bodytemp.icon = ui_style
		mymob.bodytemp.icon_state = "temp1"
		mymob.bodytemp.SetName("body temperature")
		mymob.bodytemp.screen_loc = ui_temp
		hud_elements |= mymob.bodytemp

	if(target.isSynthetic())
		target.cells = new /obj/screen()
		target.cells.icon = 'icons/mob/screen1_robot.dmi'
		target.cells.icon_state = "charge-empty"
		target.cells.SetName("cell")
		target.cells.screen_loc = ui_nutrition
		hud_elements |= target.cells

	else if(hud_data.has_nutrition)
		mymob.nutrition_icon = new /obj/screen/food()
		mymob.nutrition_icon.icon = ui_style
		mymob.nutrition_icon.pixel_w = 8
		mymob.nutrition_icon.icon_state = "nutrition1"
		mymob.nutrition_icon.SetName("nutrition")
		mymob.nutrition_icon.screen_loc = ui_nutrition
		hud_elements |= mymob.nutrition_icon

		mymob.hydration_icon = new /obj/screen/drink()
		mymob.hydration_icon.icon = ui_style
		mymob.hydration_icon.icon_state = "hydration1"
		mymob.hydration_icon.SetName("hydration")
		mymob.hydration_icon.screen_loc = ui_nutrition
		hud_elements |= mymob.hydration_icon

	mymob.rest = new /obj/screen()
	mymob.rest.name = "rest"
	mymob.rest.icon = ui_style
	mymob.rest.icon_state = "rest[mymob.resting]"
	mymob.rest.screen_loc =  ui_rest
	hud_elements |= mymob.rest
	if (mymob.resting)
		mymob.rest.icon_state = "rest1"
	else
		mymob.rest.icon_state = "rest0"

	mymob.pain = new /obj/screen/fullscreen/pain( null )
	mymob.pain.icon = ui_style
	hud_elements |= mymob.pain

	if(monster)
		hud_elements |= monster_hud("#a25d25")
	else
		mymob.noise2 = new /obj/screen/fullscreen/noise2( null )
		mymob.noise2.icon_state = "[rand(1,9)]j"
		hud_elements |= mymob.noise2

	mymob.zone_sel = new /obj/screen/zone_sel( null )
	mymob.zone_sel.icon = monster ? 'icons/map_project/port/monster_target.dmi' : 'icons/mob/puppet_new.dmi'
	mymob.zone_sel.color = ui_color
	mymob.zone_sel.alpha = ui_alpha
	mymob.zone_sel.ClearOverlays()
	mymob.zone_sel.AddOverlays(image('icons/mob/zone_sel_newer.dmi', "[mymob.zone_sel.selecting]"))
	hud_elements |= mymob.zone_sel

	//Handle the gun settings buttons
	mymob.gun_setting_icon = new /obj/screen/gun/mode(null)
	mymob.gun_setting_icon.icon = ui_style
	mymob.gun_setting_icon.color = ui_color
	mymob.gun_setting_icon.alpha = ui_alpha
	if(monster)
		mymob.gun_setting_icon.screen_loc = null
		mymob.zone_sel.screen_loc = "EAST,NORTH-2"
		mymob.pullin.screen_loc = "WEST+4,SOUTH"
		mymob.rest.screen_loc = "EAST-4,SOUTH"
		mymob.oxygen.screen_loc = "EAST,NORTH-3"
		mymob.toxin.screen_loc = "EAST,NORTH-4"
		mymob.fire.screen_loc = "EAST,NORTH-5"
		mymob.pressure.screen_loc = "EAST,NORTH-6"
		mymob.bodytemp.screen_loc = "EAST,NORTH-7"
		mymob.nutrition_icon.screen_loc = "EAST,SOUTH+2"
		mymob.hydration_icon.screen_loc = "EAST,SOUTH+2"
		stamina_bar.screen_loc = "EAST,SOUTH+1"
		poise_bar.screen_loc = "EAST-1,SOUTH+1"
	else
		mymob.gun_setting_icon.screen_loc = "12,SOUTH-2"
		hud_elements |= mymob.gun_setting_icon

	mymob.item_use_icon = new /obj/screen/gun/item(null)
	mymob.item_use_icon.icon = ui_style
	mymob.item_use_icon.color = ui_color
	mymob.item_use_icon.alpha = ui_alpha

	mymob.gun_move_icon = new /obj/screen/gun/move(null)
	mymob.gun_move_icon.icon = ui_style
	mymob.gun_move_icon.color = ui_color
	mymob.gun_move_icon.alpha = ui_alpha

	mymob.radio_use_icon = new /obj/screen/gun/radio(null)
	mymob.radio_use_icon.icon = ui_style
	if(!monster)
		mymob.radio_use_icon.screen_loc = ui_gun3
	mymob.radio_use_icon.color = ui_color
	mymob.radio_use_icon.alpha = ui_alpha

	mymob.client.screen = list()

	mymob.client.screen += hud_elements
	mymob.client.screen += src.adding + src.hotkeybuttons + src.other
	if(!monster && target.aiming?.active)
		mymob.gun_setting_icon.icon_state = "gun1"
		target.client.add_gun_icons()
	if(target.mech_array())
		show_mech_hand(target.mech_selected)
	if(target.mech_hand)
		mymob.client.screen |= target.mech_hand
	inventory_shown = 1
	refresh_xenos_hud(target.has_genestealer_powers())

/datum/hud/proc/show_mech_hand(selected)
	if(!r_hand_hud_object || !mymob.client)
		return
	if(!mech_hand_hud_object)
		mech_hand_hud_object = new
		mech_hand_hud_object.SetName("Mechadendrite")
		mech_hand_hud_object.icon = 'icons/obj/action_buttons/actions.dmi'
		mech_hand_hud_object.icon_state = "bg_default"
		mech_hand_hud_object.AddOverlays(image('icons/map_project/port/mechadendrites.dmi', icon_state = "array"))
		mech_hand_hud_object.alpha = r_hand_hud_object.alpha
		mech_hand_hud_object.screen_loc = ui_mech_hand
		mech_hand_hud_object.slot_id = slot_mech_hand
		adding += mech_hand_hud_object
		move_mech_gear(ui_mech_hand, ui_mech_gear)
		if(r_hand_hud_object in mymob.client.screen)
			mymob.client.screen |= mech_hand_hud_object
	var/highlight = filter(type = "outline", size = 1, color = "#ffcf62")
	mech_hand_hud_object.filters = selected ? highlight : null
	r_hand_hud_object.filters = !selected && !mymob.hand ? highlight : null
	l_hand_hud_object.filters = !selected && mymob.hand ? highlight : null

// Only move the gear between the hands on this character's HUD.
/datum/hud/proc/move_mech_gear(from_loc, to_loc)
	for(var/obj/screen/inventory/box in all_inv)
		if(box.screen_loc != from_loc)
			continue
		box.screen_loc = to_loc
		var/obj/item/I = mymob.get_equipped_item(box.slot_id)
		if(I?.screen_loc)
			I.screen_loc = to_loc
		break

/datum/hud/proc/hide_mech_hand()
	if(!mech_hand_hud_object)
		return
	if(mymob.client)
		mymob.client.screen -= mech_hand_hud_object
	adding -= mech_hand_hud_object
	QDEL_NULL(mech_hand_hud_object)
	r_hand_hud_object.filters = null
	l_hand_hud_object.filters = null
	move_mech_gear(ui_mech_gear, ui_mech_hand)

/mob/living/carbon/human/verb/toggle_hotkey_verbs()
	set category = null
	set name = "Toggle hotkey buttons"
	set desc = "This disables or enables the user interface buttons which can be used with hotkeys."

	if(hud_used.hotkey_ui_hidden)
		client.screen += hud_used.hotkeybuttons
		hud_used.hotkey_ui_hidden = 0
	else
		client.screen -= hud_used.hotkeybuttons
		hud_used.hotkey_ui_hidden = 1

// Yes, these use icon state. Yes, these are terrible. The alternative is duplicating
// a bunch of fairly blobby logic for every click override on these objects.

/obj/screen/food/Click(location, control, params)
	if(istype(usr) && usr.nutrition_icon == src)
		switch(icon_state)
			if("nutrition0")
				to_chat(usr, SPAN_WARNING("You are completely stuffed."))
			if("nutrition1")
				to_chat(usr, SPAN_NOTICE("You are not hungry."))
			if("nutrition2")
				to_chat(usr, SPAN_NOTICE("You are a bit peckish."))
			if("nutrition3")
				to_chat(usr, SPAN_WARNING("You are quite hungry."))
			if("nutrition4")
				to_chat(usr, SPAN_DANGER("You are starving!"))

/obj/screen/drink/Click(location, control, params)
	if(istype(usr) && usr.hydration_icon == src)
		switch(icon_state)
			if("hydration0")
				to_chat(usr, SPAN_WARNING("You are overhydrated."))
			if("hydration1")
				to_chat(usr, SPAN_NOTICE("You are not thirsty."))
			if("hydration2")
				to_chat(usr, SPAN_NOTICE("You are a bit thirsty."))
			if("hydration3")
				to_chat(usr, SPAN_WARNING("You are quite thirsty."))
			if("hydration4")
				to_chat(usr, SPAN_DANGER("You are dying of thirst!"))

/obj/screen/bodytemp/Click(location, control, params)
	if(istype(usr) && usr.bodytemp == src)
		switch(icon_state)
			if("temp4")
				to_chat(usr, SPAN_DANGER("You are being cooked alive!"))
			if("temp3")
				to_chat(usr, SPAN_DANGER("Your body is burning up!"))
			if("temp2")
				to_chat(usr, SPAN_DANGER("You are overheating."))
			if("temp1")
				to_chat(usr, SPAN_WARNING("You are uncomfortably hot."))
			if("temp-4")
				to_chat(usr, SPAN_DANGER("You are being frozen solid!"))
			if("temp-3")
				to_chat(usr, SPAN_DANGER("You are freezing cold!"))
			if("temp-2")
				to_chat(usr, SPAN_WARNING("You are dangerously chilled"))
			if("temp-1")
				to_chat(usr, SPAN_NOTICE("You are uncomfortably cold."))
			else
				to_chat(usr, SPAN_NOTICE("Your body is at a comfortable temperature."))

/obj/screen/pressure/Click(location, control, params)
	if(istype(usr) && usr.pressure == src)
		switch(icon_state)
			if("pressure2")
				to_chat(usr, SPAN_DANGER("The air pressure here is crushing!"))
			if("pressure1")
				to_chat(usr, SPAN_WARNING("The air pressure here is dangerously high."))
			if("pressure-1")
				to_chat(usr, SPAN_WARNING("The air pressure here is dangerously low."))
			if("pressure-2")
				to_chat(usr, SPAN_DANGER("There is nearly no air pressure here!"))
			else
				to_chat(usr, SPAN_NOTICE("The local air pressure is comfortable."))

/obj/screen/toxins/Click(location, control, params)
	if(istype(usr) && usr.toxin == src)
		if(icon_state == "tox0")
			to_chat(usr, SPAN_NOTICE("The air is clear of toxins."))
		else
			to_chat(usr, SPAN_DANGER("The air is eating away at your skin!"))

/obj/screen/oxygen/Click(location, control, params)
	if(istype(usr) && usr.oxygen == src)
		if(icon_state == "oxy0")
			to_chat(usr, SPAN_NOTICE("You are breathing easy."))
		else
			to_chat(usr, SPAN_DANGER("You cannot breathe!"))

/obj/screen/movement/Click(location, control, params)
	if(istype(usr))
		usr.set_next_usable_move_intent()
