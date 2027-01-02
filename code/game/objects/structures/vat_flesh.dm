// A corpse may be dragged between patches. Only time in the tissue counts.
/mob/living/var/flesh_feeding = 0

/obj/structure/living_flesh
	name = "living tissue"
	desc = "Pale roots run through the flesh beneath a thin film of oily fluid."
	icon = 'icons/map_project/port/vat_growth.dmi'
	icon_state = "bed1"
	layer = TURF_DETAIL_LAYER
	anchored = TRUE
	density = FALSE
	health_max = 60
	damage_hitsound = 'sound/effects/squishy.ogg'
	var/digesting = FALSE
	var/pattern
	var/next_rustle = 0

/obj/structure/living_flesh/Initialize()
	. = ..()
	pattern = rand(1, 5)
	icon_state = "bed[pattern]"
	set_damage_resistance(DAMAGE_BURN, 2)
	set_damage_resistance(DAMAGE_FIRE, 3)
	set_damage_resistance(DAMAGE_BRUTE, 0.7)
	for(var/mob/living/M in loc)
		contact(M)

/obj/structure/living_flesh/post_health_change(health_mod, prior_health, damage_type)
	. = ..()
	icon_state = "[get_current_health() <= 20 ? "torn" : (get_current_health() <= 40 ? "cut" : "bed")][pattern]"
	if(health_mod < 0)
		flick("flinch[pattern]", src)

/obj/structure/living_flesh/fire_act(datum/gas_mixture/air, exposed_temperature, exposed_volume)
	if(exposed_temperature >= 100 CELSIUS)
		damage_health(25, DAMAGE_FIRE)

/obj/structure/living_flesh/on_death()
	qdel(src)

/obj/structure/living_flesh/Destroy()
	for(var/mob/living/carbon/human/H in loc)
		H.remove_movement_modifier("living flesh")
	return ..()

/obj/structure/living_flesh/Uncrossed(atom/movable/AM)
	. = ..()
	if(ishuman(AM))
		var/mob/living/carbon/human/H = AM
		H.remove_movement_modifier("living flesh")

/obj/structure/living_flesh/Crossed(atom/movable/AM)
	. = ..()
	if(isliving(AM))
		contact(AM)

/obj/structure/living_flesh/proc/contact(mob/living/M)
	if(QDELETED(src) || istype(M, /mob/living/simple_animal/vat_child) || M.is_floating)
		return
	if(ishuman(M))
		var/mob/living/carbon/human/H = M
		H.add_movement_modifier("living flesh", 1.12)
	if(world.time >= next_rustle)
		playsound(src, 'sound/effects/squishy.ogg', 25, TRUE, -2)
		next_rustle = world.time + 5
	if(!digesting)
		digesting = TRUE
		addtimer(new Callback(src, PROC_REF(digest)), 5 SECONDS)

/obj/structure/living_flesh/proc/digest()
	digesting = FALSE
	for(var/mob/living/M in loc)
		if(QDELETED(M) || M.is_floating || (M.status_flags & GODMODE) || istype(M, /mob/living/simple_animal/vat_child))
			continue
		if(M.stat == DEAD)
			M.flesh_feeding += 5 SECONDS
			if(M.flesh_feeding >= 3 MINUTES)
				consume_body(M)
				continue
		else if(M.lying)
			var/zone = pick(BP_CHEST, BP_L_ARM, BP_R_ARM)
			var/burn = 3
			if(ishuman(M))
				var/mob/living/carbon/human/H = M
				if(corrode(H.get_clothing_coverage(zone)))
					burn = 1
			M.apply_damage(burn, DAMAGE_BURN, zone, used_weapon = src)
		else if(ishuman(M))
			var/mob/living/carbon/human/H = M
			var/obj/item/clothing/shoes/boots = H.shoes
			if(istype(boots) && corrode(boots))
				if(boots.armor_wear == 1)
					to_chat(H, SPAN_WARNING("The soles of \the [boots] hiss against the flesh."))
				if(boots.armor_wear >= boots.armor_durability())
					to_chat(H, SPAN_WARNING("The acid has eaten through your soles!"))
			else
				H.apply_damage(2, DAMAGE_BURN, pick(BP_L_FOOT, BP_R_FOOT), used_weapon = src)
		digesting = TRUE
	if(digesting)
		addtimer(new Callback(src, PROC_REF(digest)), 5 SECONDS)

/obj/structure/living_flesh/proc/corrode(obj/item/clothing/C)
	if(!C || C.armor_wear >= C.armor_durability())
		return FALSE
	var/list/wear = list()
	wear[C] = 1
	commit_armor_wear(wear)
	return TRUE

/obj/structure/living_flesh/proc/consume_body(mob/living/M)
	if(QDELETED(M) || M.stat != DEAD || M.loc != loc || M.invisibility == INVISIBILITY_ABSTRACT)
		return
	visible_message(SPAN_DANGER("The tissue closes over \the [M]."))
	playsound(src, 'sound/effects/splat.ogg', 45, TRUE)
	M.buckled?.unbuckle_mob()
	M.release_puller()
	for(var/obj/item/I in M.get_equipped_items(TRUE))
		if(I.loc == M)
			M.drop_from_inventory(I)
	M.ghostize(FALSE)
	qdel(M)
	spread()

/obj/structure/living_flesh/proc/spread()
	var/list/front = list(loc)
	var/list/seen = list(loc)
	var/food = 3
	// Find the nearest open margin, even when a body fell in the middle.
	var/i = 1
	while(i <= length(front))
		var/turf/T = front[i++]
		for(var/d in shuffle(GLOB.cardinal.Copy()))
			var/turf/N = get_step(T, d)
			if(!N || (N in seen) || get_area(N) != get_area(src) || N.density || N.contains_dense_objects() || !T.Adjacent(N))
				continue
			if(!istype(N, /turf/unsimulated/floor) && !istype(N, /turf/simulated/floor))
				continue
			seen += N
			if(locate(/obj/structure/living_flesh) in N)
				front += N
			else if(!(locate(/obj/machinery/door) in N))
				new /obj/structure/living_flesh(N)
				food--
				if(!food)
					return

/datum/flesh_basin
	var/datum/callback/first_attack
	var/remaining = 120
	var/mob/living/simple_animal/vat_child/hunter
	var/ready_at = 0

/obj/structure/living_flesh/vat
	name = "vat growth"
	icon = 'icons/map_project/port/vat_basin.dmi'
	desc = "The membrane dips in places. Something moves through the fluid beneath it."
	can_buckle = TRUE
	var/datum/flesh_basin/basin
	var/next_struggle = 0
	var/mob/living/submerged

/obj/structure/living_flesh/vat/Initialize()
	..()
	return INITIALIZE_HINT_LATELOAD

/obj/structure/living_flesh/vat/LateInitialize()
	if(basin)
		return
	// Label connected beds once. Cutting a bed in half cannot duplicate the occupant.
	basin = new
	var/list/tiles = list(src)
	var/i = 1
	while(i <= length(tiles))
		var/obj/structure/living_flesh/vat/V = tiles[i++]
		for(var/d in GLOB.cardinal)
			var/obj/structure/living_flesh/vat/N = locate() in get_step(V, d)
			if(N && !N.basin)
				N.basin = basin
				tiles += N

/obj/structure/living_flesh/vat/Destroy()
	var/mob/living/simple_animal/vat_child/C = basin?.hunter
	if(C && (C.loc == loc || C.grip == src))
		C.dive()
	unbuckle_mob()
	if(submerged && submerged.loc == src)
		submerged.forceMove(loc)
	submerged = null
	basin = null
	return ..()

/obj/structure/living_flesh/vat/contact(mob/living/M)
	..()
	if(!basin || basin.hunter || basin.remaining <= 0 || world.time < basin.ready_at)
		return
	if(QDELETED(src) || M.stat == DEAD || M.is_floating || (M.status_flags & (GODMODE|NOTARGET)) || istype(M, /mob/living/simple_animal/vat_child) || !prob(14))
		return
	surface(M)

/obj/structure/living_flesh/vat/proc/surface(mob/living/M)
	if(!basin || basin.hunter || basin.remaining <= 0)
		return
	var/list/edges = list()
	for(var/d in GLOB.cardinal)
		var/obj/structure/living_flesh/vat/V = locate() in get_step(src, d)
		if(V?.basin == basin && loc.Adjacent(V.loc))
			edges += V.loc
	if(!length(edges))
		return
	var/turf/start = pick(edges)
	var/obj/structure/living_flesh/vat/far = locate() in get_step(start, get_dir(src, start))
	if(far?.basin == basin && start.Adjacent(far.loc))
		start = far.loc
	var/mob/living/simple_animal/vat_child/C = new(start)
	basin.hunter = C
	C.basin = basin
	C.prey = M
	C.adjustBruteLoss(C.maxhealth - basin.remaining)
	C.visible_message(SPAN_DANGER("A pale head breaks the surface. Two hands claw their way towards [M]!"))
	C.creature_call()
	flick("rise", C)
	addtimer(new Callback(C, TYPE_PROC_REF(/mob/living/simple_animal/vat_child, pursue)), 7)

/obj/structure/living_flesh/vat/proc/finish_meal()
	var/mob/living/M = submerged
	submerged = null
	if(!QDELETED(M) && M.loc == src)
		M.forceMove(loc)
		consume_body(M)

/obj/structure/living_flesh/vat/user_buckle_mob(mob/living/target, mob/user, silent)
	return FALSE

/obj/structure/living_flesh/vat/user_unbuckle_mob(mob/user, silent)
	if(user != buckled_mob || world.time < next_struggle || !can_unbuckle(user))
		return FALSE
	if(basin?.hunter?.submerge_at)
		to_chat(user, SPAN_DANGER("Its arms have closed around you. You can't pull free!"))
		return FALSE
	next_struggle = world.time + 2 SECONDS
	var/dc = 15
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		dc = round(dc / max(0.1, H.grapple_multiplier("resistance"))) + H.grapple_penalty()
	if(!user.attribute_check(SKILL_STRENGTH, dc))
		to_chat(user, SPAN_WARNING("The fingers tighten around you!"))
		return FALSE
	user.visible_message(SPAN_NOTICE("[user] tears free of the grip!"))
	basin?.hunter?.dive()
	return TRUE

/mob/living/simple_animal/vat_child
	name = "vat wretch"
	desc = "A bald man's face on a swollen, unfinished body. The legs end in soft stumps. Its long fingers are tipped with black nails."
	icon = 'icons/map_project/port/vat_growth.dmi'
	icon_state = "crawl"
	icon_dead = "sink"
	health = 120
	maxhealth = 120
	mob_size = MOB_MEDIUM
	ai_holder = null
	anchored = TRUE
	density = FALSE
	mob_swap_flags = 0
	can_be_buckled = FALSE
	min_gas = null
	max_gas = null
	minbodytemp = 0
	maxbodytemp = INFINITY
	meat_type = null
	meat_amount = 0
	attack_sound = 'sound/voice/creatures/zombie.ogg'
	strike_style = "claw"
	strike_sound = "bladed_med_swing"
	natural_weapon = /obj/item/natural_weapon/claws
	var/datum/flesh_basin/basin
	var/mob/living/prey
	var/obj/structure/living_flesh/vat/grip
	var/diving = FALSE
	var/steps_left = 5
	var/submerge_at

/mob/living/simple_animal/vat_child/proc/bed_at(turf/T)
	if(!T || !basin)
		return
	var/obj/structure/living_flesh/vat/V = locate() in T
	if(V && V.basin == basin)
		return V

/mob/living/simple_animal/vat_child/Move(turf/destination)
	if(bed_at(destination))
		return ..()
	return FALSE

/mob/living/simple_animal/vat_child/forceMove(atom/destination)
	if(basin && destination && !QDELETED(src) && (!isturf(destination) || !bed_at(destination)))
		return FALSE
	return ..()

/mob/living/simple_animal/vat_child/proc/can_hunt()
	return !diving && !stat && !incapacitated() && health > 0 && basin && basin.remaining - health < 40 && bed_at(loc) && !QDELETED(prey) && prey.stat != DEAD && !prey.is_floating && !(prey.status_flags & GODMODE) && isturf(prey.loc) && bed_at(prey.loc)

/mob/living/simple_animal/vat_child/proc/pursue()
	if(!can_hunt() || get_dist(src, prey) > 5)
		dive()
		return
	if(loc != prey.loc)
		set_dir(get_dir(src, prey))
	if(Adjacent(prey))
		visible_message(SPAN_DANGER("\The [src] reaches for [prey]'s legs!"))
		do_windup_animation(prey, 8)
		addtimer(new Callback(src, PROC_REF(seize), prey.loc), 8)
		return
	if(steps_left-- <= 0)
		dive()
		return
	var/turf/best
	var/distance = get_dist(src, prey)
	for(var/d in GLOB.alldirs)
		var/turf/N = get_step(src, d)
		if(bed_at(N) && get_dist(N, prey) < distance && loc.Adjacent(N) && !N.contains_dense_objects())
			best = N
			distance = get_dist(N, prey)
	if(!best)
		dive()
		return
	forceMove(best)
	playsound(src, 'sound/effects/squishy.ogg', 40, TRUE)
	addtimer(new Callback(src, PROC_REF(pursue)), 4)

/mob/living/simple_animal/vat_child/proc/seize(turf/site)
	if(diving || stat || incapacitated() || !bed_at(loc) || !bed_at(site))
		dive()
		return
	creature_strike(site, null, "claw")
	if(basin.first_attack)
		invoke(basin.first_attack)
		basin.first_attack = null
	var/obj/structure/living_flesh/vat/V = bed_at(site)
	if(!can_hunt() || V.submerged || prey.loc != site || !Adjacent(prey) || !V.can_buckle(prey, null, TRUE) || prey.evade_grapple(src) || !V.buckle_mob(prey))
		dive()
		return
	grip = V
	grip.next_struggle = 0
	visible_message(SPAN_DANGER("\The [src] hooks its nails into [prey] and pulls!"))
	to_chat(prey, SPAN_DANGER("Resist to pull free!"))
	claw()
	addtimer(new Callback(src, PROC_REF(tighten)), 2 SECONDS)

/mob/living/simple_animal/vat_child/proc/holding()
	return can_hunt() && grip && grip.buckled_mob == prey && prey.buckled == grip && prey.loc == grip.loc && Adjacent(prey)

/mob/living/simple_animal/vat_child/proc/claw()
	prey.apply_damage(12, DAMAGE_BRUTE, pick(BP_L_LEG, BP_R_LEG), DAMAGE_FLAG_SHARP, src)

/mob/living/simple_animal/vat_child/proc/tighten()
	if(!holding())
		dive()
		return
	creature_strike(prey.loc, null, "claw")
	claw()
	if(!holding() || prey.mob_size > MOB_MEDIUM)
		dive()
		return
	submerge_at = world.time + 5 SECONDS
	visible_message(SPAN_DANGER("The membrane splits beneath [prey]! \The [src] drags them under!"))
	addtimer(new Callback(src, PROC_REF(drag_under)), 1 SECOND)

/mob/living/simple_animal/vat_child/proc/drag_under()
	if(!holding() || prey.mob_size > MOB_MEDIUM)
		dive()
		return
	if(world.time >= submerge_at)
		var/obj/structure/living_flesh/vat/V = grip
		var/mob/living/M = prey
		admin_attack_log(src, M, "Dragged under.", "Dragged under.", "dragged under the vat")
		dive()
		M.death()
		if(!QDELETED(M) && M.stat == DEAD && !QDELETED(V) && M.loc == V.loc && !V.submerged)
			M.release_puller()
			V.submerged = M
			M.forceMove(V)
			addtimer(new Callback(V, TYPE_PROC_REF(/obj/structure/living_flesh/vat, finish_meal)), 3 MINUTES)
		return
	if(submerge_at - world.time <= 3 SECONDS && submerge_at - world.time > 2 SECONDS)
		creature_strike(prey.loc, null, "claw")
		claw()
	addtimer(new Callback(src, PROC_REF(drag_under)), min(1 SECOND, submerge_at - world.time))

/mob/living/simple_animal/vat_child/updatehealth()
	. = ..()
	if(basin && !diving && (health <= 0 || basin.remaining - health >= 40))
		dive()

/mob/living/simple_animal/vat_child/death()
	. = ..()
	dive()

/mob/living/simple_animal/vat_child/proc/dive()
	if(diving)
		return
	diving = TRUE
	if(grip)
		grip.unbuckle_mob()
		grip = null
	prey = null
	flick("sink", src)
	playsound(src, 'sound/effects/splat.ogg', 35, TRUE)
	QDEL_IN(src, 7)

/mob/living/simple_animal/vat_child/Destroy()
	if(grip)
		grip.unbuckle_mob()
	if(basin && basin.hunter == src)
		basin.remaining = stat == DEAD ? 0 : clamp(health, 0, basin.remaining)
		basin.ready_at = world.time + 12 SECONDS
		basin.hunter = null
	basin = null
	grip = null
	prey = null
	return ..()
