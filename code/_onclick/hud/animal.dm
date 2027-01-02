/mob/living/simple_animal
	hud_type = /datum/hud/animal
	var/blocky = 8
	var/dodgey = 8

/datum/hud/animal/FinalizeInstantiation(ui_style='icons/mob/screen/white.dmi', ui_color = "#ffffff", ui_alpha = 255)
	mymob.client.screen = list()
	action_intent = new /obj/screen/intent()
	mymob.client.screen |= action_intent

/obj/screen/fullscreen/monster_tint
	icon = 'icons/map_project/port/monster_hud.dmi'
	icon_state = "vision"
	screen_loc = ui_entire_screen
	alpha = 8

/datum/hud/proc/monster_hud(tint)
	fixed_intent_loc = "EAST-2,SOUTH"
	action_intent.screen_loc = fixed_intent_loc
	move_intent.screen_loc = "EAST-1,SOUTH"
	mymob.healths.screen_loc = "EAST,SOUTH"
	return monster_vision(tint)

/datum/hud/proc/monster_vision(tint)
	var/obj/screen/fullscreen/monster_tint/filter = new
	filter.color = tint
	mymob.noise2 = new /obj/screen/fullscreen/blank_shimmer()
	mymob.noise2.alpha = 7
	return list(filter, mymob.noise2)

/datum/hud/animal/monster/FinalizeInstantiation(ui_style, ui_color, ui_alpha)
	..()
	ui_style = 'icons/map_project/port/monster_hud.dmi'
	action_intent.icon = ui_style
	action_intent.icon_state = "intent_[mymob.a_intent]"
	move_intent = new /obj/screen/movement()
	move_intent.SetName("movement method")
	move_intent.icon = ui_style
	move_intent.icon_state = mymob.move_intent.hud_icon_state
	mymob.healths = new /obj/screen()
	mymob.healths.SetName("health")
	mymob.healths.icon = ui_style
	update_monster_health()
	adding = list(action_intent, move_intent, mymob.healths)
	mymob.client.screen |= adding
	mymob.client.screen |= monster_hud("#8d2633")

/datum/hud/animal/monster/proc/update_monster_health()
	var/mob/living/beast = mymob
	beast.healths.icon_state = "health[clamp(round(7 * (1 - beast.health / beast.maxhealth)), 0, 7)]"
