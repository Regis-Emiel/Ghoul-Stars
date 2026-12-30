
/mob/living/carbon/hit_with_weapon(obj/item/I, mob/living/user, effective_force, hit_zone, list/hit_result)
	if (!effective_force)
		return 0

	effective_force *= user.melee_force_multiplier(I)

	apply_melee_hit(user, effective_force, I.damtype, hit_zone, I.damage_flags(), I, hit_result)
	return TRUE

/mob/proc/melee_training()
	return (get_scaled_skill(SKILL_STRENGTH) + get_scaled_skill(SKILL_COMBAT)) / 2

/mob/proc/melee_force_multiplier(obj/item/weapon)
	var/static/list/combat_force = list(1.36, 1.47, 1.56, EXPERIENCED_MELEE_FORCE, 1.74, 1.90, 2.10, 2.30, 2.45, 2.60, 2.75)
	var/blade_weight = istype(weapon, /obj/item/psychic_power/psiblade) ? 7 : 4
	var/training = (get_scaled_skill(SKILL_STRENGTH) * (10 - blade_weight) + get_scaled_skill(SKILL_COMBAT) * blade_weight) / 10
	return skill_curve(combat_force, training)
