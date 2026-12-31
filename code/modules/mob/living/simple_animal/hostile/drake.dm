/mob/living/simple_animal/hostile/drake
	name = "drake"
	desc = "A large reptilian creature, with vicious looking claws."
	icon = 'icons/mob/simple_animal/drake.dmi'
	icon_state = "drake"
	icon_living = "drake"
	icon_dead = "drake_dead"
	mob_size = MOB_LARGE
	speak_emote = list("hisses")
	response_help  = "pats"
	response_disarm = "nudges"
	response_harm   = "strikes"
	break_stuff_probability = 15
	faction = "drakes"
	pry_time = 4 SECONDS
	skull_type = /obj/item/melee/whip/tail
	bleed_colour = COLOR_VIOLET

	health = 200
	maxhealth = 200
	natural_weapon = /obj/item/natural_weapon/claws/drake
	var/obj/item/melee/whip/tail/tailwhip
	natural_armor = list(
		melee = ARMOR_MELEE_PRIMAL,
		energy = ARMOR_ENERGY_SHIELDED,
		laser = ARMOR_LASER_ASTARTES,
		bomb = ARMOR_BOMB_SHIELDED
	)
	special_attack_cooldown = 80 SECONDS
	special_attack_min_range = 0
	special_attack_max_range = 5

	var/empowered_attack = FALSE
	var/gas_spent = FALSE

	ai_holder = /datum/ai_holder/simple_animal
	say_list_type = /datum/say_list/drake

/mob/living/simple_animal/hostile/drake/lava_act(datum/gas_mixture/air, temperature, pressure)
	return

/mob/living/simple_animal/hostile/drake/do_special_attack(atom/A)
	. = ..()
	if(empowered_attack)
		depower()
		return
	empower()

/mob/living/simple_animal/hostile/drake/get_natural_weapon()
	if(empowered_attack)
		if(!tailwhip)
			tailwhip = new(src)
		return tailwhip
	. = ..()

/mob/living/simple_animal/hostile/drake/proc/empower()
	visible_message(SPAN_MFAUNA("\The [src] thrashes its tail about!"))
	empowered_attack = TRUE
	if(prob(25) && !gas_spent)
		vent_gas()

/mob/living/simple_animal/hostile/drake/proc/vent_gas()
	visible_message(SPAN_MFAUNA("\The [src] raises its wings, vents a miasma of burning gas, and spreads it about with a flap!"))
	gas_spent = TRUE
	for(var/mob/living/L in oview(2, src))
		var/obj/item/projectile/P = new /obj/item/projectile/hotgas(get_turf(src))
		P.launch(L)

/mob/living/simple_animal/hostile/drake/proc/depower()
	empowered_attack = FALSE

/mob/living/simple_animal/hostile/drake/ash
	ai_holder = /datum/ai_holder/simple_animal/ash_drake
	name = "ash drake"
	desc = "A heat-scarred reptile. Its throat glows before it vents burning gas across the ground within two paces."
	special_attack_delay = 0 // The throat glow already gives two seconds of warning.
	special_attack_max_range = 2
	special_attack_cooldown = 25 SECONDS
	heat_damage_per_tick = 0

/mob/living/simple_animal/hostile/drake/ash/do_special_attack(atom/A)
	visible_message(SPAN_DANGER("\The [src]'s throat glows white as it draws breath!"))
	addtimer(new Callback(src, PROC_REF(vent_gas)), 2 SECONDS)
	return TRUE

/mob/living/simple_animal/hostile/drake/ash/vent_gas()
	if(incapacitated() || !isturf(loc))
		return
	..()
	empowered_attack = TRUE
	addtimer(new Callback(src, PROC_REF(depower)), 6 SECONDS)

/obj/item/natural_weapon/claws/drake
	force = 15
	sharp = FALSE

/datum/say_list/drake
	emote_hear = list("clicks")
	emote_see = list("flaps its wings idly")


/mob/living/simple_animal/hostile/drake/bluespace
	name = "Warp dragon"
	desc = "A large, reptilian interloper from another dimension."
	icon = 'icons/mob/simple_animal/bluespace_dragon.dmi'
	icon_state = "bluespace_dragon"
	icon_living = "bluespace_dragon"
	icon_dead = "bluespace_dragon_dead"
	faction = "bluespace"
	bleed_colour = "#71faff"

/datum/ai_holder/simple_animal/ash_drake
	aggression_range = 7
	threaten_delay = 2 SECONDS
	pursue_warning = TRUE
	run_hearing = 4
	shot_hearing = 20
	cooperative = FALSE
