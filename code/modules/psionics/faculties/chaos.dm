#include "nurgle.dm"
#include "tzeentch.dm"

/singleton/psionic_power/focused/field/decay
	name = "Decay"
	bar_icon = "decay"
	faculty = PSI_NURGLE
	min_rank = PSI_RANK_IOTA
	cost = 20
	recharge = 8 SECONDS
	reach = 7
	hostile = TRUE
	damage_die = 6
	damage_dice = list(2, 2, 3, 3, 4, 5, 6, 8, 10)
	damage_bonus = list(5, 9, 10, 14, 15, 20, 27, 34, 43)
	var/width = 2
	use_description = "Rot the flesh of everyone in a two by two square."

/singleton/psionic_power/focused/field/decay/mass
	name = "Decay, Mass"
	bar_icon = "decay_mass"
	min_rank = PSI_RANK_EPSILON
	cost = 45
	recharge = 15 SECONDS
	damage_dice = list(3, 4, 5, 6, 8, 10)
	damage_bonus = list(14, 15, 20, 27, 34, 43)
	width = 5
	use_description = "Rot the flesh of everyone in a five by five square."

/singleton/psionic_power/focused/field/decay/greater
	name = "Decay, Greater"
	bar_icon = "decay_greater"
	min_rank = PSI_RANK_GAMMA
	cost = 80
	recharge = 25 SECONDS
	damage_dice = list(5, 6, 8, 10)
	damage_bonus = list(20, 27, 34, 43)
	width = 8
	use_description = "Rot the flesh of everyone in an eight by eight square for 20% more damage."

/singleton/psionic_power/focused/field/decay/greater/roll_damage(grade, mob/living/caster)
	return ..() * 1.2

/singleton/psionic_power/focused/field/decay/greater/damage_formula(grade, mob/living/caster)
	return "([..()]) x 1.2"

/singleton/psionic_power/focused/field/decay/pattern(turf/origin, turf/mark, grade, area_radius)
	var/list/tiles = list()
	var/low = floor((width - 1) / 2)
	for(var/turf/T in range(ceil(width / 2), mark))
		var/dx = T.x - mark.x + low
		var/dy = T.y - mark.y + low
		if(dx >= 0 && dx < width && dy >= 0 && dy < width && psi_path_clear(mark, T))
			tiles += T
	return tiles

/singleton/psionic_power/focused/field/decay/release(mob/living/caster, atom/target, turf/mark, list/tiles, grade, area_radius, damage)
	for(var/turf/T in tiles)
		for(var/mob/living/L in T)
			if(L.stat == DEAD || L.isSynthetic() || L.deflect_psionic_attack(caster))
				continue
			to_chat(L, SPAN_DANGER("Your flesh blackens and sloughs away!"))
			L.apply_damage(damage, DAMAGE_BRUTE, BP_CHEST, pact_source = caster)

/singleton/psionic_power/focused/field/doombolt
	name = "Doombolt"
	bar_icon = "doombolt"
	faculty = PSI_TZEENTCH
	min_rank = PSI_RANK_ZETA
	cost = 40
	recharge = 8 SECONDS
	reach = 7
	hostile = TRUE
	windup = 0
	damage_die = 8
	damage_dice = list(2, 3, 4, 8, 10, 14, 18)
	damage_bonus = list(21, 24, 27, 40, 53, 65, 84)
	use_description = "Hurl a bolt of warp fire. It strikes against laser armour with 26/29/34/41/48/56/65 penetration and deals double damage to walls."

/singleton/psionic_power/focused/field/doombolt/valid_target(mob/living/caster, atom/target)
	var/turf/T = get_turf(target)
	var/turf/origin = caster.psi_origin()
	return T && T != origin && (isturf(target) || isturf(target.loc)) && T.z == origin?.z && (T in view(reach, origin))

/singleton/psionic_power/focused/field/doombolt/begin_cast(mob/living/user, atom/target, grade)
	var/static/list/penetration = list(26, 29, 34, 41, 48, 56, 65)
	var/obj/item/projectile/doombolt/bolt = new(user.psi_origin())
	bolt.damage = roll_damage(grade, user)
	bolt.armor_penetration = penetration[grade - min_rank + 1]
	bolt.life_span = reach
	bolt.launch_from_mob(target, user, BP_CHEST)

/obj/item/projectile/doombolt
	name = "doombolt"
	icon = 'icons/map_project/port/warp_cast.dmi'
	icon_state = "magicm"
	spell_projectile = TRUE
	damage_type = DAMAGE_BURN
	damage_flags = DAMAGE_FLAG_LASER
	wall_damage_multiplier = 2

/singleton/psionic_power/focused/field/sudden_jaunt
	name = "Sudden Jaunt"
	bar_icon = "jaunt"
	faculty = PSI_TZEENTCH
	min_rank = PSI_RANK_DELTA
	cost = 70
	recharge = 25 SECONDS
	windup = 0
	use_description = "Step through the warp to an unoccupied tile in sight. A failed Willpower check burns you and adds 5 Perils."

/singleton/psionic_power/focused/field/sudden_jaunt/cast_reach(datum/psi_complexus/psi)
	var/static/list/distances = list(4, 5, 8, 12, 15)
	return distances[clamp(psi.cast_grade() - min_rank + 1, 1, length(distances))]

/singleton/psionic_power/focused/field/sudden_jaunt/valid_target(mob/living/caster, atom/target)
	if(caster.anchored || caster.buckled || caster.controlled_by_grab() || !target || (!isturf(target) && !isturf(target.loc)))
		return FALSE
	var/turf/T = get_turf(target)
	if(caster.psi?.projection && !caster.psi.projection.clear_route(T))
		return FALSE
	var/turf/origin = caster.psi_origin()
	if(!T || T == origin || origin?.z != T.z || !(T in view(cast_reach(caster.psi), origin)) || is_blocked_turf(T) || (locate(/mob/living) in T))
		return FALSE
	var/singleton/teleport/tele = GET_SINGLETON(/singleton/teleport)
	return tele.can_transport(caster)

/singleton/psionic_power/focused/field/sudden_jaunt/begin_cast(mob/living/user, atom/target, grade)
	var/turf/mark = get_turf(target)
	if(user.psi.projection)
		user.psi.projection.move_form(mark)
		return
	pulse(user.loc, 8)
	user.release_puller()
	user.stop_pulling()
	user.forceMove(mark)
	pulse(mark, 8)
	if(prob(user.warp_mishap_chance(grade)))
		user.adjustFireLoss(5)
		if(ishuman(user))
			var/mob/living/carbon/human/H = user
			H.add_perils(5)
		to_chat(user, SPAN_WARNING("Your skin burns as you step out of the warp."))

/singleton/psionic_power/focused/bolt_change
	name = "Bolt of Change"
	bar_icon = "bolt_change"
	damage_die = 8
	damage_dice = list(2, 2, 3, 4, 5, 8, 10, 14, 18)
	damage_bonus = list(11, 17, 19, 22, 24, 36, 49, 57, 74)
	faculty = PSI_TZEENTCH
	min_rank = PSI_RANK_IOTA
	cost = 32
	recharge = 22 SECONDS
	reach = 6
	hostile = TRUE
	warning_time = 1.5 SECONDS
	use_description = "Fire a bolt averaging 20/26/32.5/40/46.5/72/94/120/155 burn damage. Willpower can prevent 1-4 ticks of psychic disruption."

/singleton/psionic_power/focused/bolt_change/cast_cost(mob/living/user, atom/target)
	var/static/list/prices = list(32, 38, 44, 52, 60, 84, 108, 108, 120)
	return prices[user.psi.rating - PSI_RANK_IOTA + 1]

/singleton/psionic_power/focused/bolt_change/resolve(mob/living/caster, mob/living/target, grade)
	var/obj/item/projectile/bolt_change/bolt = new(caster.psi_origin())
	bolt.strength = roll_damage(grade, caster)
	bolt.cast_grade = grade
	bolt.life_span = reach
	bolt.launch_from_mob(target, caster, BP_CHEST)

/obj/item/projectile/bolt_change
	name = "bolt of change"
	icon = 'icons/map_project/port/warp_cast.dmi'
	icon_state = "change"
	spell_projectile = TRUE
	damage = 0
	nodamage = TRUE
	damage_type = DAMAGE_BURN
	damage_flags = DAMAGE_FLAG_LASER
	var/strength
	var/cast_grade

/obj/item/projectile/bolt_change/resolve_mob_hit(mob/living/target, zone, distance)
	if(target.stat == DEAD)
		return PROJECTILE_FORCE_MISS
	if(!target.deflect_psionic_attack(firer) && psi_burn(target, strength, grade = cast_grade, attacker = firer) && target.psi && !target.resist_psi_effect(cast_grade, mental = TRUE))
		target.psi.stunned(1 + round(psi_steps(cast_grade) / 2))
	return TRUE

/singleton/psionic_power/focused/field/lightning_sphere
	name = "Lightning Sphere"
	bar_icon = "sphere"
	travelling_orb = TRUE
	damage_die = 6
	damage_dice = list(2, 2, 2, 2, 3)
	damage_bonus = list(3, 4, 5, 7, 6)
	faculty = PSI_TZEENTCH
	min_rank = PSI_RANK_DELTA
	cost = 180
	recharge = 60 SECONDS
	reach = 6
	hostile = TRUE
	windup = 1.5 SECONDS
	use_sound = 'sound/effects/psi/vanderlin/charging_lightning.ogg'
	use_description = "Hurl a sphere that shocks everyone within two tiles of impact every two seconds for 20 seconds. Vigor can resist the stun."

/singleton/psionic_power/focused/field/lightning_sphere/radius(grade)
	return 2

/singleton/psionic_power/focused/field/lightning_sphere/release(mob/living/caster, atom/target, turf/mark, list/tiles, grade, area_radius, damage)
	var/list/hit = fly_orb(caster, mark, "magicm", "#75dfff", damage)
	if(hit)
		discharge(hit[1], hit[3], grade, area_radius, damage)

/singleton/psionic_power/focused/field/lightning_sphere/proc/discharge(turf/centre, mob/living/caster, grade, area_radius, strength)
	set waitfor = FALSE
	var/started = REALTIMEOFDAY
	var/expires = started + 20 SECONDS
	var/obj/temporary/core = new(centre, 30 SECONDS, 'icons/map_project/port/warp_cast.dmi', "magicm")
	core.set_light(area_radius + 1, 0.7, "#75dfff")
	playsound(centre, 'sound/effects/psi/vanderlin/lightning.ogg', 60)
	var/next_shock = started
	while(!QDELETED(core) && REALTIMEOFDAY < expires)
		if(REALTIMEOFDAY >= next_shock)
			next_shock = started + (1 + floor((REALTIMEOFDAY - started) / (2 SECONDS))) * (2 SECONDS)
			for(var/turf/T in range(area_radius, centre))
				if(!psi_path_clear(centre, T, TRUE))
					continue
				var/obj/temporary/arc = new(T, max(1, next_shock - REALTIMEOFDAY), 'icons/map_project/port/psi_lightning.dmi', "lightning7")
				arc.alpha = 95
				for(var/mob/living/L in T)
					if(L.stat == DEAD)
						continue
					if(T != centre)
						psi_arc(core, L)
					L.psi_shock(caster, strength, grade)
		sleep(min(2 SECONDS, max(1, min(next_shock, expires) - REALTIMEOFDAY)))
	if(!QDELETED(core))
		qdel(core)
