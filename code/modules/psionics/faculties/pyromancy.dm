/singleton/psionic_faculty/pyromancy
	id = PSI_PYROMANCY
	name = "pyromancy"
	associated_intent = I_HURT
	armour_types = list("bomb", "laser", "energy")

/singleton/psionic_power/pyromancy
	faculty = PSI_PYROMANCY
	abstract_type = /singleton/psionic_power/pyromancy

/singleton/psionic_power/pyromancy/spark
	name =            "Spark"
	bar_icon = "spark"
	cost =            3
	cooldown =        10
	recharge = 1 SECONDS
	use_melee =       TRUE
	use_ranged =      TRUE
	min_rank =        PSI_RANK_IOTA
	use_description = "Harm a nearby object to spark it. From Zeta light candles, torches and fuel-soaked rags. From Delta ignite exposed fuel 2-6 tiles away."

/singleton/psionic_power/pyromancy/spark/invoke(mob/living/user, mob/living/target)
	if(isnull(target) || istype(target) || !isturf(user.loc))
		return FALSE
	var/grade = user.psi.cast_grade(PSI_PYROMANCY)
	var/turf/T = get_turf(target)
	var/turf/origin = user.psi_origin()
	if(!T || origin.z != T.z)
		return FALSE
	if(get_dist(origin, T) > 1)
		if(grade < PSI_RANK_DELTA || get_dist(origin, T) > psi_steps(grade) || !(T in view(origin)) || !psi_path_clear(origin, T))
			return FALSE
		if(isobj(target) && user.psi.get_rank(PSI_ELECTROMANCY) && user.psi.unlock_grade(PSI_ELECTROMANCY) >= PSI_RANK_ZETA && user.psi.cast_grade(PSI_ELECTROMANCY) >= PSI_RANK_DELTA && get_dist(origin, T) <= psi_steps(user.psi.cast_grade(PSI_ELECTROMANCY)) && (user.zone_sel.selecting in list(BP_HEAD, BP_EYES, BP_MOUTH)))
			return FALSE
		var/datum/gas_mixture/air = T.return_air()
		var/obj/decal/cleanable/liquid_fuel/fuel = locate() in T
		if(!air || !air.check_combustability(fuel))
			return FALSE
		if(!..())
			return FALSE
		T.hotspot_expose(1000, 150)
		playsound(T, "sparks", 50, TRUE)
		return TRUE
	// Leave head impulses to Electromancy on shared harm clicks.
	if(isobj(target) && user.psi.get_rank(PSI_ELECTROMANCY) && user.psi.unlock_grade(PSI_ELECTROMANCY) >= PSI_RANK_ZETA)
		if(user.zone_sel.selecting in list(BP_HEAD, BP_EYES, BP_MOUTH))
			return FALSE
	. = ..()
	if(.)
		if(istype(target,/obj/item/clothing/mask/smokable/cigarette))
			var/obj/item/clothing/mask/smokable/cigarette/S = target
			var/datum/pronouns/pronouns = user.choose_from_pronouns()
			S.light("\The [user] snaps [pronouns.his] fingers and \the [S.name] lights up.")
			playsound(S.loc, "sparks", 50, 1)
		else
			if(grade >= PSI_RANK_ZETA)
				if(istype(target, /obj/item/flame/candle))
					var/obj/item/flame/candle/candle = target
					candle.light()
				else if(istype(target, /obj/item/torch))
					var/obj/item/torch/torch = target
					torch.light(user)
				else if(istype(target, /obj/item/reagent_containers/glass/rag))
					var/obj/item/reagent_containers/glass/rag/rag = target
					rag.ignite()
				T.hotspot_expose(1000, 150)
			var/datum/effect/spark_spread/sparks = new ()
			sparks.spark_type = /obj/sparks/psychic
			sparks.set_up(3, 0, get_turf(target))
			sparks.start()
		return TRUE

/obj/sparks/psychic
	icon = 'icons/map_project/port/warp_cast.dmi'

// Warp fire checks las armour. Flames left on the victim still use ordinary heat protection.
/proc/psi_burn(mob/living/victim, amount, stacks = 0, grade, zone, mob/living/attacker, list/pending_wear, used_weapon, focused = FALSE)
	if(QDELETED(victim) || victim.stat == DEAD || (victim.status_flags & GODMODE) || amount <= 0)
		return FALSE
	// A spell can outlive its caster. With no source the ordinary damage check skips Quen.
	if(grade && !attacker && !used_weapon && victim.quen_intercepts(amount, DAMAGE_FLAG_LASER))
		return FALSE
	var/list/impact = list()
	var/flags = DAMAGE_FLAG_LASER
	if(!zone)
		flags |= DAMAGE_FLAG_DISPERSED
	var/static/list/penetration_by_grade = list(30, 40, 46, 54, 62)
	var/penetration = grade >= PSI_RANK_DELTA ? penetration_by_grade[grade - PSI_RANK_DELTA + 1] : 25
	if(focused && grade >= PSI_RANK_GAMMA)
		penetration += 14
	victim.apply_damage(amount, DAMAGE_BURN, zone, flags, used_weapon, armor_pen = penetration, silent = TRUE, pact_source = attacker, hit_result = impact, pending_wear = pending_wear)
	if(QDELETED(victim) || victim.stat == DEAD || impact["blocked"] >= 1)
		return FALSE
	if(stacks && !victim.resist_psi_effect(grade))
		victim.adjust_fire_stacks(stacks)
		victim.IgniteMob()
	return TRUE

/proc/psi_flame(turf/T)
	new /obj/temporary(T, 6, 'icons/map_project/port/psi_fire.dmi', "3")
	T.hotspot_expose(1000, 150)

/singleton/psionic_power/focused/field/fireball
	name = "Fireball"
	bar_icon = "fireball"
	travelling_orb = TRUE
	damage_die = 4
	damage_dice = list(4, 5, 6, 8, 10, 14, 18)
	damage_bonus = list(20, 25, 30, 50, 65, 80, 100)
	faculty = PSI_PYROMANCY
	reach = 7
	min_rank = PSI_RANK_ZETA
	cost = 32
	windup = 1.5 SECONDS
	recharge = 8 SECONDS
	use_sound = 'sound/effects/psi/vanderlin/charging_fire.ogg'
	impact_sound = 'sound/effects/psi/vanderlin/fireball.ogg'
	use_description = "A direct hit averages 30/37.5/45/70/90/115/145 burn damage. Anyone else within one tile takes half, including you."

/singleton/psionic_power/focused/field/fireball/radius(grade)
	return 1

/singleton/psionic_power/focused/field/fireball/release(mob/living/caster, atom/target, turf/mark, list/tiles, grade, area_radius, damage)
	var/list/hit = fly_orb(caster, mark, "fireball", COLOR_ORANGE, damage)
	if(hit)
		detonate(hit[1], hit[2], grade, area_radius, damage, hit[3])

/singleton/psionic_power/focused/field/proc/fly_orb(mob/living/caster, turf/mark, state, glow, damage)
	var/turf/impact = caster.psi_origin()
	var/list/path = getline(impact, mark)
	var/obj/temporary/bolt = new(impact, 3 SECONDS, 'icons/map_project/port/warp_cast.dmi', state)
	bolt.set_light(2, 0.6, glow)
	var/mob/living/direct
	// Retrace the actual flight. The caster can move out of the way.
	var/stride = 1
	for(var/i = 2, i >= 1 && i <= length(path), i += stride)
		var/turf/T = path[i]
		sleep(1)
		if(QDELETED(bolt))
			return
		if(!psi_step_clear(impact, T))
			break
		var/obj/S = warp_shield_at(T)
		if(S)
			absorb_warp_hit(S, damage)
			qdel(bolt)
			return
		impact = T
		bolt.forceMove(T)
		for(var/mob/living/L in T)
			if(L.stat != DEAD)
				direct = L
				break
		if(direct)
			var/mob/living/carbon/human/ward = direct
			if(!istype(ward) || !ward.has_warding_aegis())
				break
			if(stride < 0)
				qdel(bolt)
				return
			ward.flash_warding_aegis()
			stride = -1
			caster = ward
			direct = null
	qdel(bolt)
	return list(impact, direct, caster)

/singleton/psionic_power/focused/field/fireball/proc/detonate(turf/impact, mob/living/direct, grade, area_radius, damage, mob/living/caster)
	playsound(impact, 'sound/effects/psi/vanderlin/incendiary (1).ogg', 55)
	for(var/turf/T in range(area_radius, impact))
		if(istype(T, /turf/simulated/wall))
			var/turf/nearby = get_step(T, get_dir(T, impact))
			if(grade >= PSI_RANK_BETA && psi_path_clear(impact, nearby, TRUE) && !LinkBlocked(nearby, T))
				T.damage_health(grade >= PSI_RANK_ALPHA ? 40 : 20, DAMAGE_BURN)
			continue
		if(!psi_path_clear(impact, T, TRUE))
			continue
		psi_flame(T)
		for(var/mob/living/L in T)
			psi_burn(L, L == direct ? damage : damage / 2, L == direct ? 2 : 1, grade, attacker = caster)

/singleton/psionic_power/focused/field/fireball/flare
	name = "Sunburst"
	bar_icon = "sunburst"
	damage_die = 4
	damage_dice = list(2, 2, 4, 6, 8, 10)
	damage_bonus = list(11, 19, 26, 33, 40, 50)
	min_rank = PSI_RANK_EPSILON
	cost = 44
	windup = 2 SECONDS
	recharge = 18 SECONDS
	impact_sound = 'sound/effects/psi/vanderlin/whiteflame.ogg'
	use_description = "The first creature hit takes an average of 16/24/36/48/60/75 burn damage. The flash can blind anyone with exposed eyes within two tiles, or three from Beta."

/singleton/psionic_power/focused/field/fireball/flare/radius(grade)
	return 0

/singleton/psionic_power/focused/field/fireball/flare/detonate(turf/impact, mob/living/direct, grade, area_radius, damage, mob/living/caster)
	var/flash_range = grade >= PSI_RANK_BETA ? 3 : 2
	var/obj/temporary/flash = new(impact, 5, 'icons/map_project/port/psi_fire.dmi', "3")
	flash.set_light(flash_range + 2, 1, COLOR_WHITE)
	if(direct)
		psi_burn(direct, damage, 0, grade, attacker = caster)
	for(var/mob/living/L in view(flash_range, impact))
		if(isturf(L.loc) && psi_path_clear(impact, L.loc, TRUE) && !L.resist_psi_effect(grade))
			L.flash_eyes()

/singleton/psionic_power/focused/field/wall/flame
	name = "Wall of Fire"
	bar_icon = "fire_wall"
	damage_die = 4
	damage_dice = list(2, 2, 4, 4, 6)
	damage_bonus = list(7, 11, 10, 16, 17)
	faculty = PSI_PYROMANCY
	min_rank = PSI_RANK_DELTA
	cost = 60
	recharge = 30 SECONDS
	use_sound = 'sound/effects/psi/vanderlin/charging_fire.ogg'
	impact_sound = 'sound/effects/psi/vanderlin/incendiary (1).ogg'
	use_description = "Set 3/5/5/7/7 tiles ablaze for 8/10/12/15/16 seconds. Anyone standing in the flames takes an average of 12/16/20/26/32 burn damage up to once a second."

/singleton/psionic_power/focused/field/wall/flame/release(mob/living/caster, atom/target, turf/mark, list/tiles, grade, area_radius, damage)
	for(var/turf/T in tiles)
		if(!(locate(/obj/psi_flame_wall) in T))
			new /obj/psi_flame_wall(T, grade, damage, caster)

/mob/living/var/next_psi_flame_burn = 0

/obj/psi_flame_wall
	name = "wall of fire"
	icon = 'icons/map_project/port/psi_fire.dmi'
	icon_state = "3"
	anchored = TRUE
	mouse_opacity = 0
	var/burn_damage
	var/cast_grade
	var/weakref/source

/obj/psi_flame_wall/Initialize(mapload, grade, spell_damage, mob/living/caster)
	. = ..()
	// Ritual flames use their own fixed strength.
	if(!isnull(spell_damage))
		cast_grade = grade
		source = weakref(caster)
	burn_damage = isnull(spell_damage) ? 12 + 4 * (grade - PSI_RANK_DELTA) : spell_damage
	set_light(2, 0.6, COLOR_ORANGE)
	var/turf/T = loc
	T.hotspot_expose(1000, 150)
	START_PROCESSING(SSprocessing, src)
	QDEL_IN(src, (grade == PSI_RANK_ALPHA ? 15 : 8 + 2 * (grade - PSI_RANK_DELTA)) SECONDS)
	Process()

/obj/psi_flame_wall/Destroy()
	STOP_PROCESSING(SSprocessing, src)
	return ..()

/obj/psi_flame_wall/Crossed(atom/movable/AM)
	. = ..()
	if(isliving(AM))
		burn(AM)

/obj/psi_flame_wall/Process()
	for(var/mob/living/L in loc)
		burn(L)

/obj/psi_flame_wall/proc/burn(mob/living/L)
	if(world.time < L.next_psi_flame_burn)
		return
	L.next_psi_flame_burn = world.time + 1 SECOND
	psi_burn(L, burn_damage, 0, cast_grade, attacker = source?.resolve())

/singleton/psionic_power/focused/field/breath
	name = "Flame Breath"
	bar_icon = "breath"
	damage_die = 4
	damage_dice = list(4, 6, 8, 10, 12, 16)
	damage_bonus = list(15, 25, 50, 65, 85, 105)
	faculty = PSI_PYROMANCY
	min_rank = PSI_RANK_EPSILON
	cost = 80
	reach = 7
	recharge = 30 SECONDS
	use_sound = 'sound/effects/psi/vanderlin/charging_fire.ogg'
	impact_sound = 'sound/effects/psi/vanderlin/fireball.ogg'
	use_description = "Breathe fire in a cone 3/4/5/6/7/8 tiles long. Each victim takes an average of 25/40/70/90/115/145 burn damage and risks catching fire (1/2/3/4/5/6 stacks). Exposed fuel ignites. A failed Willpower check deals 5 burn damage to you."

/singleton/psionic_power/focused/field/breath/radius(grade)
	return grade - PSI_RANK_DELTA + 4

/singleton/psionic_power/focused/field/breath/pattern(turf/origin, turf/mark, grade, area_radius)
	var/list/tiles = list()
	var/turf/front = get_step(origin, get_dir(origin, mark))
	var/dx = front.x - origin.x
	var/dy = front.y - origin.y
	for(var/turf/T in range(area_radius, origin))
		var/x_offset = T.x - origin.x
		var/y_offset = T.y - origin.y
		var/depth = x_offset * dx + y_offset * dy
		var/side = x_offset * dy - y_offset * dx
		if(depth > 0 && 2 * abs(side) <= depth)
			tiles += T
	return tiles

/singleton/psionic_power/focused/field/breath/release(mob/living/caster, atom/target, turf/mark, list/tiles, grade, area_radius, damage)
	check_warp_burn(caster, grade, 5)
	var/turf/origin = caster.psi_origin()
	var/list/hit = list()
	for(var/d = 1 to area_radius)
		for(var/turf/T in tiles)
			if(get_dist(origin, T) != d || !psi_path_clear(origin, T))
				continue
			psi_flame(T)
			for(var/mob/living/L in T)
				if(!(L in hit))
					hit += L
					psi_burn(L, damage, floor(psi_steps(grade)), grade, attacker = caster)
		sleep(1)

/singleton/psionic_power/focused/field/radial/extinguish
	name = "Extinguish"
	bar_icon = "extinguish"
	faculty = PSI_PYROMANCY
	min_rank = PSI_RANK_ZETA
	cost = 40
	recharge = 20 SECONDS
	preview = FALSE
	use_sound = 'sound/effects/psi/vanderlin/soulsteal.ogg'
	use_description = "Quench burning people, floor fires, infernos and psychic flame walls within 2/2/3/4/5/7/7 tiles."

/singleton/psionic_power/focused/field/radial/extinguish/radius(grade)
	return grade >= PSI_RANK_ALPHA ? 7 : 1 + floor(psi_steps(grade))

/singleton/psionic_power/focused/field/radial/extinguish/release(mob/living/caster, atom/target, turf/mark, list/tiles, grade)
	tiles |= mark
	for(var/turf/T in tiles)
		var/obj/effect/warp_fire/inferno/FI = locate() in T
		if(FI || T.hotspot || T.turf_fire || (locate(/obj/psi_flame_wall) in T))
			if(FI)
				qdel(FI)
			T.apply_fire_protection()
			if(T.hotspot)
				qdel(T.hotspot)
			if(T.turf_fire)
				qdel(T.turf_fire)
			for(var/obj/psi_flame_wall/F in T)
				qdel(F)
			pulse(T, 6)
		for(var/mob/living/L in T)
			L.ExtinguishMob()

#include "pyromancy_powers.dm"
