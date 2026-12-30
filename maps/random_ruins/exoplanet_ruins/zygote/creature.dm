/mob/living/simple_animal/zygote
	strike_style = "claw"
	attack_sound = 'sound/voice/zygote/shriek.ogg'
	deathsound = 'sound/voice/zygote/death.ogg'
	name = "zygote"
	desc = "Human arms and legs twist together beneath sheets of torn skin."
	icon = 'icons/map_project/port/zygote_creature.dmi'
	icon_state = "alive"
	icon_living = "alive"
	icon_dead = "dead"
	icon_width = 64
	icon_height = 64
	pixel_x = -16
	default_pixel_x = -16
	mob_size = MOB_HUGE
	maxhealth = 2000
	health = 2000
	a_intent = I_HURT
	skillset = /datum/skillset/creature
	ai_holder = null
	move_intents = list(/singleton/move_intent/walk, /singleton/move_intent/run)
	movement_cooldown = 0
	meat_amount = 0
	can_bleed = FALSE
	minbodytemp = 0
	min_gas = null
	max_gas = null

	var/burn_wounds = 0
	var/toxin_wounds = 0
	var/reserve = 4000
	var/next_heal = 0
	var/next_shed = 0
	var/shed_left = 3
	var/next_spray = 0
	var/next_call = 0
	var/voice_channel
	var/last_call
	var/next_sweep = 0
	var/next_strike = 0
	var/next_rush = 0
	var/exhausted_at
	var/feeding = FALSE
	var/collapsed = FALSE
	var/list/holds = list()
	var/list/retries = list()

/mob/living/simple_animal/zygote/Stat()
	..()
	if(statpanel("Status"))
		stat(null, "Flesh: [round(reserve / 40)]%")
		stat(null, "Held: [length(holds)] / 2")

/mob/living/simple_animal/zygote/getBruteLoss()
	return max(0, maxhealth - health - burn_wounds - toxin_wounds)

/mob/living/simple_animal/zygote/getFireLoss()
	return burn_wounds

/mob/living/simple_animal/zygote/getToxLoss()
	return toxin_wounds

/mob/living/simple_animal/zygote/apply_radiation(damage)
	return FALSE

/mob/living/simple_animal/zygote/adjustToxLoss(amount, medicine_overdose)
	if(amount < 0)
		change_tissue(amount, DAMAGE_TOXIN)

/mob/living/simple_animal/zygote/adjustFireLoss(amount)
	change_tissue(amount, DAMAGE_BURN)

/mob/living/simple_animal/zygote/adjustBruteLoss(amount)
	change_tissue(amount, DAMAGE_BRUTE)

/mob/living/simple_animal/zygote/proc/change_tissue(amount, kind)
	if(collapsed || stat == DEAD || !amount || (status_flags & GODMODE))
		return
	var/loss = kind == DAMAGE_BRUTE ? getBruteLoss() : (kind == DAMAGE_BURN ? burn_wounds : toxin_wounds)
	amount = clamp(amount, -loss, health)
	if(kind == DAMAGE_BURN)
		burn_wounds += amount
	else if(kind == DAMAGE_TOXIN)
		toxin_wounds += amount
	health -= amount
	if(health <= 0)
		death()
		return
	if(health < 700 && isnull(exhausted_at))
		exhausted_at = world.time
		icon_state = "spent"
		release_all()
	else if(health >= 700 && !isnull(exhausted_at))
		exhausted_at = null
		icon_state = icon_living
	if(amount >= 100 && shed_left && world.time >= next_shed && prob(12))
		next_shed = world.time + 45 SECONDS
		shed_left--
		shed(prob(50))

/mob/living/simple_animal/zygote/receive_creature_shot(amount, damage_type, obj/item/projectile/shot, flags, agony)
	apply_damage(amount, damage_type, null, flags, shot, shot.armor_penetration)

/mob/living/simple_animal/zygote/apply_melee_damage(mob/living/user, amount, damage_type, zone, flags, obj/item/weapon, list/impact, list/wear)
	if(weapon)
		amount /= EXPERIENCED_MELEE_FORCE
	var/before = health
	apply_damage(amount, damage_type, zone, flags | DAMAGE_FLAG_MELEE, weapon, weapon?.armor_penetration, hit_result = impact)
	if(health < before)
		if(impact)
			impact["dealt"] = TRUE
		return TRUE
	return FALSE

/mob/living/simple_animal/zygote/apply_damage(damage, damagetype = DAMAGE_BRUTE, def_zone, damage_flags = EMPTY_BITFIELD, used_weapon, armor_pen, silent, obj/item/organ/external/given_organ, mob/living/pact_source, damage_scale = roll_damage_scale(), list/hit_result, list/pending_wear)
	if(collapsed || (status_flags & GODMODE) || damagetype == DAMAGE_TOXIN || damagetype == DAMAGE_BIO || damagetype == DAMAGE_RADIATION)
		return FALSE
	if(damage > 0)
		if((damage_flags & DAMAGE_FLAG_EXPLODE) || damagetype == DAMAGE_EXPLODE)
			damage *= 0.85
		else if(damage_flags & DAMAGE_FLAG_LASER)
			damage *= 1.75
		else if(damage_flags & DAMAGE_FLAG_BULLET)
			damage *= 0.70
		else if(damage_flags & DAMAGE_FLAG_MELEE)
			damage *= 1.5
	var/before = health
	. = ..()
	if(before - health >= 25 && damagetype == DAMAGE_BRUTE && world.time >= next_spray && isturf(loc))
		next_spray = world.time + 2 SECONDS
		spray()

/mob/living/simple_animal/zygote/proc/spray()
	var/datum/reagents/mix = new(4, src)
	mix.add_reagent(/datum/reagent/blood, 2)
	mix.add_reagent(/datum/reagent/x27, 2)
	var/datum/reagent/x27/acid = mix.get_reagent(/datum/reagent/x27)
	for(var/mob/living/carbon/human/H in range(1, src))
		if(H.stat != DEAD && Adjacent(H))
			acid.expose(H, acid.volume, ran_zone())
	qdel(mix)

/mob/living/simple_animal/zygote/proc/shed(limb)
	if(!isturf(loc))
		return
	var/path = limb ? pick(/obj/item/organ/external/arm, /obj/item/organ/external/leg, /obj/item/organ/external/arm/right) : pick(/obj/item/organ/internal/heart, /obj/item/organ/internal/liver, /obj/item/organ/internal/kidneys)
	var/obj/item/organ/piece = new path(loc)
	piece.pixel_x = limb ? -12 : 11
	piece.pixel_y = rand(-9, 3)
	piece.layer = ABOVE_HUMAN_LAYER
	return piece

/mob/living/simple_animal/zygote/death(gibbed, deathmessage = "falls apart!", show_dead_message)
	if(collapsed || stat == DEAD)
		return
	collapsed = TRUE
	stop_voice()
	release_all()
	health = 0
	if(!gibbed)
		shed(TRUE)
		shed(FALSE)
	. = ..()
	icon_state = icon_dead
	if(!gibbed && !QDELETED(src))
		flick(isnull(exhausted_at) ? "fall" : "fall_spent", src)

/mob/living/simple_animal/zygote/Destroy()
	stop_voice()
	release_all()
	retries.Cut()
	return ..()

/mob/living/simple_animal/zygote/proc/stitch()
	if(reserve <= 0 || health >= maxhealth || collapsed || on_fire || world.time < next_heal)
		return
	next_heal = world.time + 2 SECONDS
	var/before = health
	adjustBruteLoss(-min(12, reserve))
	adjustFireLoss(-clamp(reserve - (health - before), 0, 3))
	adjustToxLoss(-clamp(reserve - (health - before), 0, 6))
	reserve = max(0, reserve - (health - before))

/mob/living/simple_animal/zygote/proc/stop_voice()
	if(!voice_channel)
		return
	for(var/mob/M in GLOB.player_list)
		if(M.client)
			sound_to(M, sound(null, channel = voice_channel))
	GLOB.sound_channels.ReleaseChannel(voice_channel)
	voice_channel = null

/mob/living/simple_animal/zygote/creature_call(combat = TRUE)
	if(collapsed || stat == DEAD || !isturf(loc))
		return
	var/list/calls
	if(combat)
		if(world.time < next_creature_call)
			return
		next_creature_call = world.time + 7 SECONDS
		calls = list(attack_sound, 'sound/voice/zygote/wail.ogg')
	else
		if(world.time < next_call)
			return
		calls = list('sound/voice/zygote/breath.ogg', 'sound/voice/zygote/rasp.ogg')
		if(isnull(exhausted_at))
			calls += list('sound/voice/zygote/growl.ogg', 'sound/voice/zygote/gurgle.ogg', 'sound/voice/zygote/moan.ogg')
	calls -= last_call
	last_call = pick(calls)
	next_call = world.time + 3 SECONDS
	if(!voice_channel)
		voice_channel = GLOB.sound_channels.RequestChannel(src)
	playsound(src, last_call, combat ? 50 : 35, FALSE, channel = voice_channel)

/mob/living/simple_animal/zygote/handle_special()
	stitch()
	creature_call(FALSE)
	sweep()

/mob/living/simple_animal/zygote/proc/can_devour_flesh(atom/movable/food)
	if(QDELETED(food) || !isturf(food.loc) || !Adjacent(food) || reserve >= 4000 || incapacitated() || collapsed)
		return FALSE
	if(ishuman(food))
		var/mob/living/carbon/human/H = food
		return H.stat == DEAD && !H.isSynthetic()
	var/obj/item/organ/external/E = food
	return istype(E) && !E.owner && !BP_IS_ROBOTIC(E) && (E.organ_tag in list(BP_L_ARM, BP_R_ARM, BP_L_LEG, BP_R_LEG, BP_L_HAND, BP_R_HAND, BP_L_FOOT, BP_R_FOOT))

/mob/living/simple_animal/zygote/proc/devour(atom/movable/food)
	if(feeding || !can_devour_flesh(food))
		return FALSE
	feeding = TRUE
	var/done = do_after(src, ishuman(food) ? 5 SECONDS : 2 SECONDS, food, DO_PUBLIC_UNIQUE)
	feeding = FALSE
	if(!done || !can_devour_flesh(food))
		return FALSE
	if(ishuman(food))
		var/mob/living/carbon/human/H = food
		for(var/obj/item/I in H.get_equipped_items(TRUE))
			if(!QDELETED(I) && I.loc == H)
				H.drop_from_inventory(I)
		admin_attack_log(src, H, "Devoured the body.", "Was devoured.", "devoured")
	reserve = min(4000, reserve + (ishuman(food) ? 1600 : 350))
	playsound(loc, "xeno_bite", 50, TRUE)
	qdel(food)
	return TRUE

/mob/living/simple_animal/zygote/proc/ready_to_hunt()
	return !collapsed && isnull(exhausted_at) && !feeding && isturf(loc) && !incapacitated() && !poise_interrupted()

/mob/living/simple_animal/zygote/proc/sweep()
	for(var/obj/stop/zygote_hold/G in holds.Copy())
		if(!G.intact())
			qdel(G)
	if(world.time < next_sweep || !ready_to_hunt())
		return
	next_sweep = world.time + 1 SECOND
	for(var/key in retries)
		if(retries[key] <= world.time)
			retries -= key
	if(length(holds) >= 2)
		return
	for(var/mob/living/carbon/human/H in range(1, src))
		if(length(holds) >= 2)
			break
		if(H.stat == DEAD || H.anchored || H.buckled || H.zygote_grip || retries["\ref[H]"] || !Adjacent(H))
			continue
		retries["\ref[H]"] = world.time + 4 SECONDS
		if(!H.evade_grapple(src))
			new /obj/stop/zygote_hold(H.loc, src, H)

/mob/living/simple_animal/zygote/proc/release_all()
	for(var/obj/stop/zygote_hold/G in holds.Copy())
		qdel(G)

/mob/living/carbon/human
	var/obj/stop/zygote_hold/zygote_grip

/mob/living/carbon/human/resist_grab()
	..()
	if(zygote_grip && attribute_check(SKILL_STRENGTH, 12))
		visible_message(SPAN_NOTICE("\The [src] tears free of the tendrils!"))
		QDEL_NULL(zygote_grip)

/obj/stop/zygote_hold
	name = "coiled tendrils"
	icon = null
	anchored = TRUE
	mouse_opacity = 0
	var/mob/living/simple_animal/zygote/beast
	var/mob/living/carbon/human/prey
	var/obj/effect/zygote_stab/strike

/obj/stop/zygote_hold/Initialize(mapload, mob/living/simple_animal/zygote/Z, mob/living/carbon/human/H)
	. = ..()
	if(!Z || !H || H.stat == DEAD || H.zygote_grip || length(Z.holds) >= 2 || !Z.ready_to_hunt() || !Z.Adjacent(H))
		return INITIALIZE_HINT_QDEL
	beast = Z
	prey = H
	victim = H
	Z.holds += src
	H.zygote_grip = src
	GLOB.moved_event.register(H, src, PROC_REF(let_go))
	GLOB.moved_event.register(Z, src, PROC_REF(follow))
	GLOB.death_event.register(H, src, PROC_REF(let_go))
	GLOB.destroyed_event.register(H, src, PROC_REF(let_go))
	H.visible_message(SPAN_DANGER("Tendrils coil around \the [H]!"), SPAN_WARNING("Tendrils tighten around you. Resist to tear free!"))

/obj/stop/zygote_hold/proc/intact()
	return !QDELETED(beast) && !QDELETED(prey) && prey.zygote_grip == src && prey.loc == loc && prey.stat != DEAD && beast.ready_to_hunt() && beast.Adjacent(prey) && beast.z == prey.z

/obj/stop/zygote_hold/proc/follow()
	QDEL_NULL(strike)
	if(!intact())
		qdel(src)

/obj/stop/zygote_hold/proc/let_go()
	qdel(src)

/obj/stop/zygote_hold/Destroy()
	QDEL_NULL(strike)
	if(prey)
		GLOB.moved_event.unregister(prey, src)
		GLOB.death_event.unregister(prey, src)
		GLOB.destroyed_event.unregister(prey, src)
		if(prey.zygote_grip == src)
			prey.zygote_grip = null
	if(beast)
		GLOB.moved_event.unregister(beast, src)
		beast.holds -= src
		if(prey)
			beast.retries["\ref[prey]"] = world.time + 4 SECONDS
	prey = null
	beast = null
	victim = null
	return ..()

/obj/effect/zygote_stab
	name = "barbed tendrils"
	icon = 'icons/map_project/port/zygote_stab.dmi'
	layer = ABOVE_HUMAN_LAYER
	anchored = TRUE
	mouse_opacity = 0
	pixel_x = -32
	pixel_y = -32

/obj/stop/zygote_hold/proc/stab()
	set waitfor = FALSE
	if(strike || !intact())
		return
	var/obj/effect/zygote_stab/F = new(beast.loc)
	strike = F
	var/direction = get_dir(beast, prey)
	F.set_dir(direction ? direction : SOUTH)
	QDEL_IN(F, 2 SECONDS)
	for(var/i in 0 to 8)
		if(QDELETED(src) || QDELETED(F) || strike != F)
			break
		if(!intact())
			qdel(src)
			break
		F.icon_state = direction ? "stab[i]" : "close[i]"
		if(i == 3)
			impale()
		sleep(1)
	if(!QDELETED(F))
		qdel(F)
	if(!QDELETED(src) && strike == F)
		strike = null

/obj/stop/zygote_hold/proc/impale()
	var/mob/living/carbon/human/H = prey
	var/mob/living/simple_animal/zygote/Z = beast
	var/list/hit = list()
	H.visible_message(SPAN_DANGER("A barbed tendril punches into \the [H]'s chest!"))
	Z.creature_strike(get_turf(H), null, "thrust")
	playsound(H.loc, "xeno_bite", 55, TRUE)
	H.apply_melee_hit(Z, 85, DAMAGE_BRUTE, BP_CHEST, DAMAGE_FLAG_SHARP | DAMAGE_FLAG_RAKE, impact = hit)
	if(QDELETED(H) || QDELETED(src) || !intact() || hit["blocked"] >= 1)
		return
	var/obj/item/organ/external/chest = H.get_organ(BP_CHEST)
	if(length(chest?.internal_organs))
		var/obj/item/organ/internal/O = pick(chest.internal_organs)
		O.take_internal_damage(45 * (1 - hit["blocked"]))
		H.updatehealth()

/mob/living/simple_animal/zygote/UnarmedAttack(atom/A, proximity)
	if(GAME_STATE < RUNLEVEL_GAME || stat || !proximity)
		return
	if(!isliving(A) && !istype(A, /obj/item/organ/external))
		return ..()
	strike_target(A)

/mob/living/simple_animal/zygote/proc/strike_target(atom/movable/A)
	if(!Adjacent(A) || world.time < next_strike || poise_interrupted())
		return
	var/mob/living/carbon/human/body = A
	if(istype(A, /obj/item/organ/external) || (istype(body) && body.stat == DEAD))
		devour(A)
		return
	if(!isliving(A) || !ready_to_hunt())
		return
	var/mob/living/L = A
	next_strike = world.time + 1 SECOND
	setClickCooldown(1 SECOND)
	face_atom(L)
	admin_attack_log(src, L, "Attacked.", "Was attacked.")
	if(ishuman(L))
		var/mob/living/carbon/human/H = L
		if(H.zygote_grip?.beast == src)
			H.zygote_grip.stab()
			return
	do_attack_animation(L)
	creature_strike(get_turf(L))
	playsound(loc, "xeno_claw", 55, TRUE)
	L.apply_melee_hit(src, 75, DAMAGE_BRUTE, zone_sel?.selecting || BP_CHEST, DAMAGE_FLAG_RAKE | DAMAGE_FLAG_EDGE | DAMAGE_FLAG_SHARP)

/mob/living/simple_animal/zygote/movement_delay(singleton/move_intent/using_intent = move_intent)
	if(ispath(using_intent))
		using_intent = GET_SINGLETON(using_intent)
	var/turf/T = get_turf(src)
	var/tally = T && !is_floating ? T.movement_delay : 0
	if(pulling)
		tally += encumbrance(using_intent) * hauling_delay(!(using_intent.flags & MOVE_INTENT_QUICK), TRUE)
	// Unburdened human on level flooring at Dexterity 10.
	var/pace = max(1, config.walk_delay + 3) / 0.9
	if(using_intent.flags & MOVE_INTENT_QUICK)
		pace /= 1.08
	if(!isnull(exhausted_at))
		pace *= 2
	return max(1, tally + pace)

/mob/living/simple_animal/zygote/SelfMove(direction)
	if(collapsed || (!isnull(exhausted_at) && world.time >= exhausted_at + 2 SECONDS))
		return FALSE
	var/turf/start = loc
	var/turf/destination = get_step(src, direction)
	var/rushing = ready_to_hunt() && MOVING_QUICKLY(src) && world.time >= next_rush
	. = ..()
	if(!rushing || !destination || !ready_to_hunt() || !isturf(start) || (loc != start && loc != destination))
		return
	if(loc == start && (!Adjacent(destination) || !(locate(/mob/living/carbon/human) in destination)))
		return
	next_rush = world.time + 1 SECOND
	for(var/mob/living/carbon/human/H in range(1, src))
		var/direct = H.loc == destination
		if((!direct && loc == start) || H.stat == DEAD || !Adjacent(H))
			continue
		if(!H.incapacitated() && H.attribute_check(H.mob_size >= MOB_LARGE ? SKILL_STRENGTH : SKILL_DEXTERITY, direct ? 16 : 7))
			continue
		H.apply_damage(direct ? 50 : 22, DAMAGE_BRUTE, BP_CHEST, DAMAGE_FLAG_MELEE)
		H.Weaken(direct ? 3 : 1)
