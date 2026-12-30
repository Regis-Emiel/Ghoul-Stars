/mob/living/simple_animal/hostile/retaliate/beast/antlion
	name = "antlion"
	desc = "A burrowing ambush predator. Its shell knits together underground. Move clear of the trembling ground before it surfaces."
	icon = 'icons/mob/simple_animal/antlion.dmi'
	icon_state = "antlion" // these are placeholders, as otherwise the mob is complete
	icon_living = "antlion"
	icon_dead = "antlion_dead"
	mob_size = MOB_MEDIUM
	speak_emote = list("clicks")
	response_harm   = "strikes"
	faction = "antlions"
	bleed_colour = COLOR_SKY_BLUE

	health = 95
	maxhealth = 95
	natural_weapon = /obj/item/natural_weapon/bite/strong
	natural_armor = list(
		melee = ARMOR_MELEE_FLAK
		)

	special_attack_delay = 0 // Warn at the breach before emerging.
	special_attack_min_range = 2
	special_attack_max_range = 6
	special_attack_cooldown = 30 SECONDS

	meat_type =     /obj/item/reagent_containers/food/snacks/xenomeat
	meat_amount =   5
	skin_material = MATERIAL_SKIN_CHITIN
	skin_amount =   15
	bone_material = MATERIAL_BONE_CARTILAGE
	bone_amount =   10

	var/healing = FALSE
	var/heal_amount = 6

	ai_holder = /datum/ai_holder/simple_animal/retaliate
	say_list = /datum/say_list/antlion

/mob/living/simple_animal/hostile/retaliate/beast/antlion/Life()
	. = ..()

	process_healing() //this needs to occur before if(!.) because of stop_automation

	if(!.)
		return

/mob/living/simple_animal/hostile/retaliate/beast/antlion/do_special_attack(atom/A)
	vanish()
	return TRUE

/mob/living/simple_animal/hostile/retaliate/beast/antlion/proc/vanish()
	visible_message(SPAN_NOTICE("\The [src] burrows into \the [get_turf(src)]!"))
	set_invisibility(INVISIBILITY_OBSERVER)
	set_density(FALSE)
	prep_burrow(TRUE)
	addtimer(new Callback(src, PROC_REF(diggy)), 5 SECONDS)

/mob/living/simple_animal/hostile/retaliate/beast/antlion/proc/diggy()
	var/list/turf_targets = list()
	if (ai_holder.target)
		for (var/turf/T in range(2, get_turf(ai_holder.target)))
			if (!T.is_floor())
				continue
			if (T.z != src.z)
				continue
			turf_targets += T
	else
		for (var/turf/T in orange(5, src))
			if (!T.is_floor())
				continue
			if (T.z != src.z)
				continue
			turf_targets += T
	if(length(turf_targets) && !incapacitated())
		forceMove(pick(turf_targets))
	var/turf/breach = get_turf(src)
	if(breach)
		breach.visible_message(SPAN_WARNING("The ground heaves and cracks here!"))
		for(var/mob/living/carbon/human/H in range(1, breach))
			to_chat(H, SPAN_DANGER("Something is tunnelling underfoot! Move!"))
	addtimer(new Callback(src, PROC_REF(emerge)), 2 SECONDS)

/mob/living/simple_animal/hostile/retaliate/beast/antlion/proc/emerge()
	var/turf/T = get_turf(src)
	if (!T)
		return
	set_invisibility(initial(invisibility))
	prep_burrow(FALSE)
	if(stat == DEAD)
		return
	set_density(TRUE)
	if(incapacitated())
		return
	visible_message(SPAN_WARNING("\The [src] erupts from \the [T]!"))
	for(var/mob/living/carbon/human/H in range(1, T))
		if(!isturf(H.loc) || H.stat == DEAD || (H.loc != T && !H.Adjacent(src)))
			continue
		var/obj/item/weapon = get_natural_weapon()
		if(!weapon.resolve_attackby(H, src))
			continue
		visible_message(SPAN_DANGER("\The [src] tears into \the [H] from below!"))
		H.Weaken(1)

/mob/living/simple_animal/hostile/retaliate/beast/antlion/proc/process_healing()
	if(!incapacitated() && healing)
		var/old_health = health
		if(old_health < maxhealth)
			health = old_health + heal_amount

/mob/living/simple_animal/hostile/retaliate/beast/antlion/proc/prep_burrow(new_bool)
	set_AI_busy(new_bool)
	healing = new_bool

/mob/living/simple_animal/hostile/retaliate/beast/antlion/mega
	name = "antlion queen"
	desc = "An immense burrower. It heals underground and strikes everything within reach when the ground splits."
	icon_state = "queen"
	icon_living = "queen"
	icon_dead = "queen_dead"
	mob_size = MOB_LARGE
	health = 275
	maxhealth = 275
	natural_weapon = /obj/item/natural_weapon/bite/megalion
	natural_armor = list(
		melee = ARMOR_MELEE_PRIMAL
		)
	heal_amount = 9
	special_attack_cooldown = 25 SECONDS
	can_escape = TRUE
	break_stuff_probability = 25

	meat_amount =   10
	skin_material = MATERIAL_SKIN_CHITIN
	skin_amount =   25
	bone_amount =   15

/obj/item/natural_weapon/bite/megalion
	name = "mandibles"
	force = 25

/mob/living/simple_animal/hostile/retaliate/beast/antlion/mega/Initialize()
	. = ..()
	SetTransform(scale = 1.5)
	update_icon()

/datum/say_list/antlion
	emote_hear = list("clicks its mandibles")
	emote_see = list("shakes the sand off itself")
