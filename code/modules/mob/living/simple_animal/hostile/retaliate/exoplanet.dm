
/mob/living/simple_animal/hostile/retaliate/beast
	var/hunger = 0
	var/list/prey = list()
	var/hunt_range = 0
	var/next_hunt = 0
	var/next_maul = 0
	ai_holder = /datum/ai_holder/simple_animal/beast

// Hunger and retaliation still work even if the prey avoids these cues.
/mob/living/simple_animal/hostile/retaliate/beast/handle_special()
	if(!hunt_range || client || !isturf(loc) || world.time < next_hunt || !ai_holder || ai_holder.target || incapacitated())
		return
	next_hunt = world.time + 4 SECONDS
	for(var/mob/living/carbon/human/H in view(hunt_range, src))
		if(isturf(H.loc) && ai_holder.can_attack(H) && detects_prey(H))
			ai_holder.give_target(H)
			return

/mob/living/simple_animal/hostile/retaliate/beast/proc/detects_prey(mob/living/carbon/human/H)
	return FALSE

/mob/living/simple_animal/hostile/retaliate/beast/apply_melee_effects(atom/A)
	if(ishuman(A) && world.time >= next_maul && detects_prey(A))
		next_maul = world.time + 8 SECONDS
		var/mob/living/carbon/human/H = A
		if(istype(get_natural_weapon(), /obj/item/natural_weapon/bite) || !H.evade_hazard(src))
			maul(H)

/mob/living/simple_animal/hostile/retaliate/beast/proc/maul(mob/living/carbon/human/H)
	return

/mob/living/simple_animal/hostile/retaliate/beast/Life()
	. = ..()
	if(!.)
		return FALSE
	hunger++
	if(hunger < 100) //stop hunting when satiated
		ai_holder.hostile = FALSE
	else
		for(var/mob/living/simple_animal/S in range(src,1))
			if(S.stat == DEAD && S != src)
				visible_message("[src] consumes \the body of [S]!")
				var/turf/T = get_turf(S)
				var/obj/item/remains/xeno/X = new(T)
				X.desc += "These look like they belong to \a [S.name]."
				hunger = max(0, hunger - 5*S.maxhealth)
				if(prob(5))
					S.gib()
				else
					qdel(S)

	if (hunger > 500)
		ai_holder.hostile = TRUE

/mob/living/simple_animal/proc/name_species(newname as text)
	set name = "Name Alien Species"
	set category = "Character"
	set src in view()

	if(!GLOB.using_map.use_overmap)
		return
	if(!CanInteract(usr, GLOB.conscious_state))
		return
	if (isghost(usr))
		return

	for(var/obj/overmap/visitable/sector/exoplanet/E)
		if(src in E.animals)
			newname = sanitizeName(newname, allow_numbers = TRUE, force_first_letter_uppercase = FALSE)
			if(newname && CanInteract(usr, GLOB.conscious_state))
				if(E.rename_species(type, newname))
					to_chat(usr,SPAN_NOTICE("This species will be known from now on as '[newname]'."))
				else
					to_chat(usr,SPAN_WARNING("This species has already been named!"))
			return

/mob/living/simple_animal/hostile/retaliate/beast/samak
	name = "samak"
	desc = "A plated ambush predator. Its pupils contract to pinpricks in bright light. It pounces on prey in the dark."
	hunt_range = 5
	see_in_dark = 6
	faction = "samak"
	icon_state = "samak"
	icon_living = "samak"
	icon_dead = "samak_dead"
	move_to_delay = 2
	maxhealth = 125
	health = 125
	speed = 2
	natural_weapon = /obj/item/natural_weapon/claws/strong
	cold_damage_per_tick = 0
	natural_armor = list(
		melee = ARMOR_MELEE_FLAK
		)

	ai_holder = /datum/ai_holder/simple_animal/samak
	say_list_type = /datum/say_list/samak

/mob/living/simple_animal/hostile/retaliate/beast/samak/detects_prey(mob/living/carbon/human/H)
	var/turf/T = get_turf(H)
	return T && T.get_lumcount() <= 0.1

/mob/living/simple_animal/hostile/retaliate/beast/samak/maul(mob/living/carbon/human/H)
	visible_message(SPAN_DANGER("\The [src] bears [H] down in the dark!"))
	H.Weaken(2)

/mob/living/simple_animal/hostile/retaliate/beast/samak/alt
	icon_state = "samak-alt"
	icon_living = "samak-alt"
	icon_dead = "samak-alt_dead"

/mob/living/simple_animal/hostile/retaliate/beast/diyaab
	name = "diyaab"
	desc = "A lean pack hunter. Pairs circle bleeding prey, taking turns to wear it down."
	hunt_range = 6
	faction = "diyaab"
	icon_state = "diyaab"
	icon_living = "diyaab"
	icon_dead = "diyaab_dead"
	move_to_delay = 1
	maxhealth = 45
	health = 45
	speed = 1
	natural_weapon = /obj/item/natural_weapon/claws
	cold_damage_per_tick = 0
	mob_size = MOB_SMALL

	ai_holder = /datum/ai_holder/simple_animal/diyaab
	say_list_type = /datum/say_list/diyaab

/mob/living/simple_animal/hostile/retaliate/beast/diyaab/detects_prey(mob/living/carbon/human/H)
	for(var/obj/item/organ/external/O in H.organs)
		if(O.status & ORGAN_BLEEDING)
			for(var/mob/living/simple_animal/hostile/retaliate/beast/diyaab/D in oview(4, src))
				if(!D.incapacitated() && D.faction == faction)
					return TRUE
			break
	return FALSE

/mob/living/simple_animal/hostile/retaliate/beast/diyaab/maul(mob/living/carbon/human/H)
	visible_message(SPAN_DANGER("\The [src] worries [H]'s wounds!"))
	H.adjust_stamina(-35)

/mob/living/simple_animal/hostile/retaliate/beast/shantak
	name = "shantak"
	desc = "A heavy, tusked quadruped. Its mane bristles at the sound of running feet. It hooks fleeing prey off balance."
	hunt_range = 5
	faction = "shantak"
	icon_state = "shantak"
	icon_living = "shantak"
	icon_dead = "shantak_dead"
	move_to_delay = 1
	maxhealth = 75
	health = 75
	speed = 1
	natural_weapon = /obj/item/natural_weapon/claws
	cold_damage_per_tick = 0

	ai_holder = /datum/ai_holder/simple_animal/shantak
	say_list_type = /datum/say_list/shantak

/mob/living/simple_animal/hostile/retaliate/beast/shantak/detects_prey(mob/living/carbon/human/H)
	return MOVING_QUICKLY(H) && world.time - H.l_move_time <= 2 SECONDS

/mob/living/simple_animal/hostile/retaliate/beast/shantak/maul(mob/living/carbon/human/H)
	visible_message(SPAN_DANGER("\The [src] hooks [H] off balance!"))
	H.Weaken(2)
	H.adjust_stamina(-25)

/mob/living/simple_animal/hostile/retaliate/beast/shantak/alt
	icon_state = "shantak-alt"
	icon_living = "shantak-alt"
	icon_dead = "shantak-alt_dead"

/mob/living/simple_animal/yithian
	name = "yithian"
	desc = "A placid, shell-less mollusc. The blisters on its back spray venom when crushed under a running boot."
	var/next_spray = 0
	icon_state = "yithian"
	icon_living = "yithian"
	icon_dead = "yithian_dead"
	mob_size = MOB_TINY
	density = FALSE

	ai_holder = /datum/ai_holder/simple_animal/passive

/mob/living/simple_animal/yithian/Crossed(atom/movable/AM)
	. = ..()
	if(!ishuman(AM) || incapacitated() || world.time < next_spray)
		return
	var/mob/living/carbon/human/H = AM
	if(MOVING_QUICKLY(H))
		next_spray = world.time + 12 SECONDS
		if(H.evade_hazard(src, 14))
			return
		visible_message(SPAN_WARNING("\The [src] sprays venom over [H]!"))
		H.adjustToxLoss(6)

/mob/living/simple_animal/tindalos
	name = "tindalos"
	desc = "A flightless hopper. Its shrill distress call draws nearby predators to whatever stepped on it."
	var/next_alarm = 0
	icon_state = "tindalos"
	icon_living = "tindalos"
	icon_dead = "tindalos_dead"
	mob_size = MOB_TINY
	density = FALSE

	ai_holder = /datum/ai_holder/simple_animal/passive

/mob/living/simple_animal/tindalos/Crossed(atom/movable/AM)
	. = ..()
	if(!ishuman(AM) || incapacitated() || world.time < next_alarm)
		return
	var/mob/living/carbon/human/walker = AM
	if(walker.evade_hazard(src, 14))
		return
	next_alarm = world.time + 20 SECONDS
	creature_call()
	audible_emote("lets out a piercing alarm call!")
	for(var/mob/living/simple_animal/hostile/retaliate/beast/B in view(6, src))
		if(B.hunt_range && !B.client && !B.incapacitated() && B.ai_holder && !B.ai_holder.target && B.ai_holder.can_attack(AM))
			B.ai_holder.give_target(AM)

/mob/living/simple_animal/thinbug
	name = "taki"
	desc = "A knot of barbed legs. The spines numb bare feet, but even a thin sole keeps them out."
	var/next_sting = 0
	icon_state = "thinbug"
	icon_living = "thinbug"
	icon_dead = "thinbug_dead"
	mob_size = MOB_MINISCULE
	density = FALSE

	ai_holder = /datum/ai_holder/simple_animal/passive/thinbug
	say_list_type = /datum/say_list/thinbug

/mob/living/simple_animal/thinbug/Crossed(atom/movable/AM)
	. = ..()
	if(!ishuman(AM) || incapacitated() || world.time < next_sting)
		return
	var/mob/living/carbon/human/H = AM
	if(!H.shoes)
		next_sting = world.time + 8 SECONDS
		if(H.evade_hazard(src, 14))
			return
		to_chat(H, SPAN_WARNING("A sharp sting leaves your feet numb!"))
		H.adjust_stamina(-40)

/mob/living/simple_animal/hostile/retaliate/royalcrab
	name = "cragenoy"
	desc = "It looks like a crustacean with an exceedingly hard carapace. Watch the pinchers!"
	faction = "crab"
	icon_state = "royalcrab"
	icon_living = "royalcrab"
	icon_dead = "royalcrab_dead"
	move_to_delay = 3
	maxhealth = 150
	health = 150
	speed = 1
	natural_weapon = /obj/item/natural_weapon/pincers
	natural_armor = list(
		melee = ARMOR_MELEE_PRIMAL
		)

	ai_holder = /datum/ai_holder/simple_animal/retaliate/royalcrab
	say_list = /datum/say_list/royalcrab
	meat_type = /obj/item/reagent_containers/food/snacks/shellfish/crab
	meat_amount = 3

/mob/living/simple_animal/hostile/retaliate/beast/charbaby
	name = "charbaby"
	desc = "A huge grubby creature."
	icon_state = "char"
	icon_living = "char"
	icon_dead = "char_dead"
	mob_size = MOB_LARGE
	health = 45
	maxhealth = 45
	natural_weapon = /obj/item/natural_weapon/charbaby
	speed = 2
	response_help =  "pats briefly"
	response_disarm = "gently pushes"
	response_harm = "strikes"
	return_damage_min = 2
	return_damage_max = 3
	harm_intent_damage = 1
	blood_color = COLOR_NT_RED
	natural_armor = list(
		laser = ARMOR_LASER_FLAK
		)
	ai_holder = /datum/ai_holder/simple_animal/melee/charbaby

/datum/ai_holder/simple_animal/melee/charbaby

/datum/ai_holder/simple_animal/melee/charbaby/engage_target()
	. = ..()
	if(isliving(target) && prob(25))
		var/mob/living/L = target
		if(prob(10))
			L.adjust_fire_stacks(1)
			L.IgniteMob()
/obj/item/natural_weapon/charbaby
	name = "scalding hide"
	damtype = DAMAGE_BURN
	force = 5
	attack_verb = list("singed")

/mob/living/simple_animal/hostile/retaliate/beast/charbaby/attack_hand(mob/living/carbon/human/H)
	. = ..()
	reflect_unarmed_damage(H, DAMAGE_BURN, "amorphous mass")

/mob/living/simple_animal/hostile/retaliate/beast/shantak/lava
	desc = "Embers tumble from its stone wool mane as it follows running feet. Its tusks glow with heat."
	natural_weapon = /obj/item/natural_weapon/bite/strong
	heat_damage_per_tick = 0
	icon_state = "lavadog"
	icon_living = "lavadog"
	icon_dead = "lavadog_dead"

	say_list_type = /datum/say_list/shantak/lava

/mob/living/simple_animal/hostile/retaliate/beast/shantak/lava/maul(mob/living/carbon/human/H)
	..()
	H.adjust_fire_stacks(2)
	H.IgniteMob()


/* AI */

/datum/ai_holder/simple_animal/beast
	aggression_range = 4
	threaten_delay = 2 SECONDS
	speak_chance = 5

/datum/ai_holder/simple_animal/samak
	hostile = FALSE
	warn_on_hunt = TRUE
	threaten_delay = 1.5 SECONDS
	run_hearing = 0
	speak_chance = 5

/datum/ai_holder/simple_animal/diyaab
	hostile = FALSE
	warn_on_hunt = TRUE
	threaten_delay = 1 SECOND
	run_hearing = 0
	speak_chance = 5
	returns_home = TRUE
	max_home_distance = 2

/datum/ai_holder/simple_animal/shantak
	hostile = FALSE
	warn_on_hunt = TRUE
	threaten_delay = 0.75 SECONDS
	run_hearing = 0
	speak_chance = 2

/datum/ai_holder/simple_animal/passive/thinbug
	speak_chance = 1

/datum/ai_holder/simple_animal/retaliate/royalcrab
	speak_chance = 1

/* Say Lists */

/datum/say_list/samak
	speak = list("Hruuugh!","Hrunnph")
	emote_see = list("paws the ground","shakes its mane","stomps")
	emote_hear = list("snuffles")

/datum/say_list/diyaab
	speak = list("Awrr?","Aowrl!","Worrl")
	emote_see = list("sniffs the air cautiously","looks around")
	emote_hear = list("snuffles")

/datum/say_list/shantak
	speak = list("Shuhn","Shrunnph?","Shunpf")
	emote_see = list("scratches the ground","shakes out its mane","tinkles gently")

/datum/say_list/thinbug
	emote_hear = list("scratches the ground","chitters")

/datum/say_list/royalcrab
	emote_see = list("skitters","oozes liquid from its mouth", "scratches at the ground", "clicks its claws")

/datum/say_list/shantak/lava
	speak = list("Karuph","Karump")
