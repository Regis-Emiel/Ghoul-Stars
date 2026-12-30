/singleton/psionic_faculty/electromancy
	id = PSI_ELECTROMANCY
	name = PSI_ELECTROMANCY

/singleton/psionic_power/electromancy
	faculty = PSI_ELECTROMANCY
	abstract_type = /singleton/psionic_power/electromancy

/singleton/psionic_power/electromancy/disrupt
	name =            "Disrupt"
	bar_icon = "disrupt"
	cost =            28
	cooldown =        20
	recharge = 12 SECONDS
	use_melee =       TRUE
	use_ranged =      TRUE
	min_rank =        PSI_RANK_ZETA
	use_description = "Use harm on the head, eyes or mouth for a local EMP. Touch at Zeta and Epsilon, 2-6 tiles from Delta."

/singleton/psionic_power/electromancy/disrupt/invoke(mob/living/user, mob/living/target)
	if(user.zone_sel.selecting != BP_HEAD && user.zone_sel.selecting != BP_EYES && user.zone_sel.selecting != BP_MOUTH)
		return FALSE
	var/turf/origin = user.psi_origin()
	if(!ismovable(target) || !isturf(user.loc) || !isturf(target.loc) || target.z != origin.z)
		return FALSE
	if(!origin.Adjacent(target) && (user.psi.cast_grade(PSI_ELECTROMANCY) < PSI_RANK_DELTA || get_dist(origin, target) > psi_steps(user.psi.cast_grade(PSI_ELECTROMANCY)) || !(target in view(origin)) || !psi_path_clear(origin, target.loc)))
		return FALSE
	. = ..()
	if(.)
		user.visible_message(SPAN_DANGER("\The [user] releases a gout of crackling static and arcing lightning over \the [target]!"))
		psi_arc(user, target)
		empulse(target, 0, 1)
		return TRUE

/singleton/psionic_power/electromancy/electrocute
	name =            "Electrocute"
	bar_icon = "electrocute"
	damage_die = 6
	damage_dice = list(2, 2, 3, 4, 4, 6, 8, 12, 16)
	damage_bonus = list(11, 16, 17, 20, 26, 37, 50, 58, 74)
	cost =            34
	cooldown =        20
	recharge = 5 SECONDS
	use_melee =       TRUE
	min_rank =        PSI_RANK_IOTA
	use_description = "Use harm on chest or groin at touch range for a shock averaging 18/23/27.5/34/40/58/78/100/130 strength. Vigor can prevent a stun or knockdown."

/singleton/psionic_power/electromancy/electrocute/invoke(mob/living/user, mob/living/target)
	if(user.zone_sel.selecting != BP_CHEST && user.zone_sel.selecting != BP_GROIN)
		return FALSE
	if(!isliving(target))
		return FALSE
	. = ..()
	if(.)
		user.visible_message(SPAN_DANGER("\The [user] sends a jolt of electricity arcing into \the [target]!"))
		var/grade = user.psi.cast_grade(PSI_ELECTROMANCY)
		psi_arc(user, target)
		target.psi_shock(user, roll_damage(grade, user), grade, user.zone_sel.selecting)
		return TRUE

/mob/living/proc/psi_shock(mob/living/caster, strength, grade, zone = BP_CHEST)
	electrocute_act(strength, caster, 1, zone, grade)

/proc/psi_arc(atom/source, atom/target)
	if(isliving(source))
		var/mob/living/L = source
		if(L.psi?.projection)
			source = L.psi_origin()
	source.Beam(target, "lightning7", 'icons/map_project/port/psi_lightning.dmi', time = 5)

/singleton/psionic_power/focused/field/chain
	name = "Chain Lightning"
	bar_icon = "chain"
	damage_die = 6
	damage_dice = list(4, 6, 8, 10, 14, 18)
	damage_bonus = list(12, 23, 42, 55, 66, 82)
	faculty = PSI_ELECTROMANCY
	min_rank = PSI_RANK_EPSILON
	cost = 70
	recharge = 18 SECONDS
	use_sound = 'sound/effects/psi/vanderlin/charging_lightning.ogg'
	impact_sound = 'sound/effects/psi/vanderlin/lightning.ogg'
	aim_hint = "a living carbon target"
	aim_at_tile = FALSE
	use_description = "Lightning arcs between up to 2/2/3/4/5/6 victims, including allies. The first shock averages 26/44/70/90/115/145 strength. Each jump loses 8. A failed Willpower check deals 5 burn damage to you."

/singleton/psionic_power/focused/field/chain/valid_target(mob/living/caster, mob/living/carbon/target)
	return istype(target) && target.stat != DEAD && ..()

/singleton/psionic_power/focused/field/chain/release(mob/living/caster, mob/living/carbon/target, turf/mark, list/tiles, grade, area_radius, strength)
	check_warp_burn(caster, grade, 5)
	var/list/hit = list(caster)
	var/mob/living/source = caster
	var/jump_range = grade == PSI_RANK_EPSILON ? 1 : (grade >= PSI_RANK_BETA ? 3 : 2)
	for(var/jump = 0 to max(1, grade - PSI_RANK_DELTA + 1))
		if(!target || (jump && intercept_warp_attack(source.loc, target.loc, strength - 8 * jump)) || target.deflect_psionic_attack(caster))
			break
		hit += target
		psi_arc(source, target)
		target.psi_shock(caster, strength - 8 * jump, grade)
		source = target
		target = null
		for(var/mob/living/carbon/C in oview(jump_range, source))
			if(C.stat == DEAD || (C in hit) || !isturf(C.loc) || !psi_path_clear(source.loc, C.loc))
				continue
			if(!target || get_dist(source, C) < get_dist(source, target))
				target = C

/singleton/psionic_power/focused/field/overload
	name = "Overload"
	bar_icon = "overload"
	faculty = PSI_ELECTROMANCY
	min_rank = PSI_RANK_BETA
	cost = 105
	recharge = 45 SECONDS
	windup = 3 SECONDS
	cooldown = 3 SECONDS
	use_description = "Project an EMP. Heavy at the centre, mixed at one tile, light out to two tiles at Beta, three at Alpha or four at Alpha Plus. Affects friendly equipment."

/singleton/psionic_power/focused/field/overload/release(mob/living/caster, atom/target, turf/mark, list/tiles, grade)
	psi_arc(caster, mark)
	empulse(mark, 1, grade - PSI_RANK_BETA + 2)

// Vanderlin's Sundering Lightning. Resolve each ring once, even if someone runs with the wave.
/singleton/psionic_power/focused/field/storm
	name = "Sundering Lightning"
	bar_icon = "sunder"
	damage_die = 6
	damage_dice = list(12, 16, 20)
	damage_bonus = list(63, 84, 110)
	faculty = PSI_ELECTROMANCY
	min_rank = PSI_RANK_BETA
	cost = 140
	recharge = 50 SECONDS
	reach = 4
	windup = 3.5 SECONDS
	cooldown = 3.5 SECONDS
	use_sound = 'sound/effects/psi/vanderlin/charging_lightning.ogg'
	impact_sound = 'sound/effects/psi/vanderlin/thunder_1.ogg'
	use_description = "Lightning spreads out from the mark, striking each victim once. Shock strength averages 105 within three tiles at Beta, 140 within four at Alpha and 180 within four at Alpha Plus. You can be hit too. A failed Willpower check deals 5 burn damage to you."

/singleton/psionic_power/focused/field/storm/radius(grade)
	return grade >= PSI_RANK_ALPHA ? 4 : 3

/singleton/psionic_power/focused/field/storm/release(mob/living/caster, atom/target, turf/mark, list/tiles, grade, area_radius, strength)
	check_warp_burn(caster, grade, 15)
	var/turf/origin = caster.loc
	var/list/hit = list()
	for(var/ring = 0 to area_radius)
		if(ring)
			sleep(max(1, 4 - ring))
		if(QDELETED(caster) || !psi_path_clear(origin, mark))
			return
		for(var/turf/T in tiles)
			if((T == mark ? 0 : get_dist(mark, T)) != ring || !psi_path_clear(mark, T) || !psi_path_clear(origin, T))
				continue
			var/obj/temporary/strike = new(T, 5, 'icons/map_project/port/psi_lightning.dmi', "lightning7")
			strike.pixel_y = 12
			for(var/mob/living/carbon/C in T)
				if(C.stat == DEAD || (C in hit))
					continue
				hit += C
				if(C != caster && C.deflect_psionic_attack(caster))
					continue
				C.psi_shock(caster, strength, grade)

#include "electromancy_powers.dm"
