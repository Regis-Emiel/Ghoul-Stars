/mob/living/simple_animal/hostile/tree
	name = "pine tree"
	desc = "A pissed off tree-like alien. It seems annoyed with the festivities..."
	icon = 'icons/obj/flora/pinetrees.dmi'
	icon_state = "pine_1"
	icon_living = "pine_1"
	icon_dead = "pine_1"
	icon_gib = "pine_1"
	turns_per_move = 5
	meat_type = /obj/item/reagent_containers/food/snacks/fish/unknown
	response_help = "brushes"
	response_disarm = "pushes"
	response_harm = "hits"
	speed = -1
	maxhealth = 250
	health = 250

	pixel_x = -16

	natural_weapon = /obj/item/natural_weapon/bite

	ai_holder = /datum/ai_holder/simple_animal/melee/tree

	//Space carp aren't affected by atmos.
	min_gas = null
	max_gas = null
	minbodytemp = 0

	faction = "carp"

/mob/living/simple_animal/hostile/tree/rime
	name = "rime pine"
	desc = "A walking conifer with a ring of teeth beneath its boughs. Its frozen bark splits under an edged blow."
	natural_weapon = /obj/item/natural_weapon/bite/strong
	melee_attack_delay = 1 SECOND
	resistance = 8
	cold_damage_per_tick = 0

/mob/living/simple_animal/hostile/tree/rime/hit_with_weapon(obj/item/O, mob/living/user, effective_force, hit_zone, list/impact)
	if(O.edge)
		effective_force *= 2
	return ..(O, user, effective_force, hit_zone, impact)

/datum/ai_holder/simple_animal/melee/tree/find_target(list/possible_targets, has_targets_list)
	. = ..()

	if(.)
		holder.audible_emote("growls at [.]")

/datum/ai_holder/simple_animal/melee/tree/engage_target()
	. = ..()

	var/mob/living/L = .
	if(istype(L))
		if(prob(15))
			L.Weaken(3)
			L.visible_message(SPAN_DANGER("\the [src] knocks down \the [L]!"))

/mob/living/simple_animal/hostile/tree/death(gibbed, deathmessage, show_dead_message)
	..(null,"is hacked into pieces!", show_dead_message)
	new /obj/item/stack/material/wood(loc)
	new /obj/item/plant_cuttings(loc)
	qdel(src)
