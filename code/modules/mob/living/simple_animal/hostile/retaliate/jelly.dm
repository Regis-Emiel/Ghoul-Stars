/mob/living/simple_animal/hostile/retaliate/jelly
	name = "zeq"
	desc = "A floating bell trailing charged filaments. A sting can arc from the victim to anyone standing beside them."
	faction = "zeq"
	icon_state = "jelly"
	icon_living = "jelly"
	icon_dead = "jelly_dead"
	move_to_delay = 1
	maxhealth = 75
	health = 75
	speed = 1
	natural_weapon = /obj/item/natural_weapon/tentacles
	var/gets_random_color = TRUE
	var/next_discharge = 0

	ai_holder = /datum/ai_holder/simple_animal/retaliate/jelly
	say_list = /datum/say_list/jelly

/mob/living/simple_animal/hostile/retaliate/jelly/apply_melee_effects(atom/A)
	if(!ishuman(A) || world.time < next_discharge || maxhealth < 75)
		return
	next_discharge = world.time + 8 SECONDS
	var/list/warned = list()
	for(var/mob/living/carbon/human/H in oview(1, A))
		if(isturf(H.loc) && H.stat != DEAD && H.Adjacent(A))
			warned[H] = H.loc
			to_chat(H, SPAN_DANGER("Blue sparks crawl over your skin. Move away from \the [A]!"))
	if(length(warned))
		new /obj/temp_visual/combat_alert(A)
		A.visible_message(SPAN_WARNING("Blue sparks crackle around \the [A]!"))
		addtimer(new Callback(src, PROC_REF(discharge), A, A.loc, loc, poise_break_serial, warned), 2 SECONDS)

/mob/living/simple_animal/hostile/retaliate/jelly/proc/discharge(mob/living/carbon/human/victim, turf/aim, turf/start, serial, list/warned)
	if(QDELETED(victim) || victim.stat == DEAD || victim.loc != aim || loc != start || !Adjacent(victim))
		return
	if(incapacitated() || poise_interrupted() || serial != poise_break_serial)
		return
	for(var/mob/living/carbon/human/H in warned)
		if(!QDELETED(H) && H.stat != DEAD && H.loc == warned[H] && H.Adjacent(victim))
			victim.visible_message(SPAN_DANGER("A blue arc leaps from [victim] to [H]!"))
			H.electrocute_act(10, src)

/obj/item/natural_weapon/tentacles
	name = "tentacles"
	attack_verb = list("stung","slapped")
	force = 10
	damtype = DAMAGE_BURN

/mob/living/simple_animal/hostile/retaliate/jelly/Initialize()
	. = ..()
	if(gets_random_color)
		color = color_rotation(round(rand(0,360),20))

/mob/living/simple_animal/hostile/retaliate/jelly/alt
	icon_state = "jelly-alt"
	icon_living = "jelly-alt"
	icon_dead = "jelly-alt_dead"

/datum/zeq_brood
	var/weakref/planet
	var/founder_type
	var/living = 0

//megajellyfish
/mob/living/simple_animal/hostile/retaliate/jelly/mega
	name = "zeq queen"
	desc = "Forks of lightning leap between the tentacles. Two smaller bells pulse beneath the skin, straining to break free."
	maxhealth = 300
	health = 300
	gets_random_color = FALSE
	can_escape = TRUE

	var/datum/zeq_brood/brood
	var/jelly_scale = 3
	var/split_type = /mob/living/simple_animal/hostile/retaliate/jelly/mega/half
	var/static/megajelly_color

/mob/living/simple_animal/hostile/retaliate/jelly/mega/Initialize()
	. = ..()
	SetTransform(scale = jelly_scale)
	var/obj/item/W = get_natural_weapon()
	if(W)
		W.force *= jelly_scale
	if(!megajelly_color)
		megajelly_color = color_rotation(round(rand(0,360),20))
	color = megajelly_color

/mob/living/simple_animal/hostile/retaliate/jelly/mega/death()
	if(split_type)
		jelly_split()
	else
		..()

/mob/living/simple_animal/hostile/retaliate/jelly/mega/proc/jelly_split()
	visible_message(SPAN_MFAUNA("\The [src] rumbles briefly before splitting into two!"))
	var/obj/overmap/visitable/sector/exoplanet/home = brood?.planet?.resolve()
	var/kidnum = 2
	for(var/i = 1 to kidnum)
		var/mob/living/simple_animal/hostile/retaliate/jelly/mega/child = new split_type(get_turf(src))
		child.min_gas = min_gas?.Copy()
		child.max_gas = max_gas?.Copy()
		if(ai_holder.planet_wildlife)
			child.ai_holder.planet_wildlife = TRUE
			child.ai_holder.threaten_delay = 2 SECONDS
		child.bodytemperature = bodytemperature
		child.minbodytemp = minbodytemp
		child.maxbodytemp = maxbodytemp
		if (home)
			child.brood = brood
			home.track_animal(child)
	QDEL_NULL(src)

/mob/living/simple_animal/hostile/retaliate/jelly/mega/half
	name = "zeq duchess"
	desc = "A huge jellyfish-like creature."
	maxhealth = 150
	health = 150
	can_escape = TRUE
	jelly_scale = 1.5
	split_type = /mob/living/simple_animal/hostile/retaliate/jelly/mega/quarter

/mob/living/simple_animal/hostile/retaliate/jelly/mega/quarter
	name = "zeqling"
	desc = "A jellyfish-like creature."
	health = 75
	maxhealth = 75
	jelly_scale = 0.75
	can_escape = FALSE
	split_type = /mob/living/simple_animal/hostile/retaliate/jelly/mega/fourth

/mob/living/simple_animal/hostile/retaliate/jelly/mega/fourth
	name = "zeqetta"
	desc = "A tiny jellyfish-like creature."
	health = 40
	maxhealth = 40
	jelly_scale = 0.375
	split_type = /mob/living/simple_animal/hostile/retaliate/jelly/mega/eighth

/mob/living/simple_animal/hostile/retaliate/jelly/mega/eighth
	name = "zeqttina"
	desc = "An absolutely tiny jellyfish-like creature."
	health = 20
	maxhealth = 20
	jelly_scale = 0.1875
	split_type = null

/datum/ai_holder/simple_animal/retaliate/jelly
	speak_chance = 1

/datum/say_list/jelly
	emote_see = list("wobbles slightly","oozes something out of tentacles' ends")
