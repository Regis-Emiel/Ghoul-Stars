// Triangular distribution. Share the roll when a hit is split across body parts.
/proc/roll_damage_scale()
	return (100 + rand(0, 30) - rand(0, 30)) / 100

/proc/vary_damage(amount)
	return amount > 0 ? amount * roll_damage_scale() : amount

/*
	apply_damage() args
	damage - How much damage to take
	damage_type - What type of damage to take, brute, burn
	def_zone - Where to take the damage if its brute or burn

	Returns
	standard 0 if fail
*/
/mob/living/proc/apply_damage(damage = 0, damagetype = DAMAGE_BRUTE, def_zone = null, damage_flags = EMPTY_BITFIELD, used_weapon, armor_pen, silent = FALSE, obj/item/organ/external/given_organ, mob/living/pact_source, damage_scale = roll_damage_scale(), list/hit_result, list/pending_wear)
	if(!damage)
		return FALSE

	if(!istype(used_weapon, /obj/item/projectile) && (used_weapon || pact_source || (damage_flags & DAMAGE_FLAG_MELEE)) && (damagetype == DAMAGE_BRUTE || damagetype == DAMAGE_BURN) && quen_intercepts(damage, damage_flags, used_weapon))
		if(hit_result)
			hit_result["blocked"] = 1
		return FALSE
	var/list/after_armor = modify_damage_by_armor(def_zone, damage, damagetype, damage_flags, src, armor_pen, silent)
	if(hit_result && damage > 0)
		hit_result["blocked"] = clamp(1 - after_armor[1] / damage, 0, 1)
	damage = after_armor[1]
	damagetype = after_armor[2]
	damage_flags = after_armor[3] // args modifications in case of parent calls
	if(!damage)
		return FALSE

	switch (damagetype)
		if (DAMAGE_EMP, DAMAGE_FIRE)
			return FALSE // These damages are handled separately by existing legacy code
		if (DAMAGE_BIO)
			damagetype = DAMAGE_TOXIN
		if (DAMAGE_EXPLODE, DAMAGE_PSIONIC)
			damagetype = DAMAGE_BRUTE
			// Human adjustBruteLoss distributes the damage through take_overall_damage.
			if(ishuman(src))
				damage_scale = 1
		if (DAMAGE_SHOCK)
			if(iscarbon(src))
				damage_scale = 1 // apply_shock rolls once for the whole path.

	if(damage > 0)
		damage *= damage_scale

	switch(damagetype)
		if (DAMAGE_BRUTE)
			adjustBruteLoss(damage)
		if (DAMAGE_BURN)
			if(MUTATION_COLD_RESISTANCE in mutations)
				damage = 0
			adjustFireLoss(damage)
		if (DAMAGE_TOXIN)
			adjustToxLoss(damage)
		if (DAMAGE_OXY)
			adjustOxyLoss(damage)
		if (DAMAGE_GENETIC)
			adjustCloneLoss(damage)
		if (DAMAGE_STUN, DAMAGE_PAIN)
			adjustHalLoss(damage)
		if (DAMAGE_SHOCK)
			electrocute_act(damage, used_weapon, 1, def_zone)
		if (DAMAGE_RADIATION)
			apply_radiation(damage)
		if (DAMAGE_BRAIN)
			adjustBrainLoss(damage)

	updatehealth()
	return TRUE


/mob/living/proc/apply_radiation(damage = 0)
	if(!damage)
		return FALSE

	radiation += damage
	return TRUE


/mob/living/proc/apply_damages(brute = 0, burn = 0, tox = 0, oxy = 0, clone = 0, halloss = 0, def_zone = null, damage_flags = 0)
	var/damage_scale = roll_damage_scale()
	var/list/pending_wear = ishuman(src) && (brute || burn) ? list() : null
	if(brute && burn && !def_zone && !(damage_flags & DAMAGE_FLAG_DISPERSED))
		def_zone = ran_zone()
	if (brute)
		apply_damage(brute, DAMAGE_BRUTE, def_zone, damage_flags, damage_scale = damage_scale, pending_wear = pending_wear)
	if(burn)
		apply_damage(burn, DAMAGE_BURN, def_zone, damage_flags, damage_scale = damage_scale, pending_wear = pending_wear)
	if(tox)
		apply_damage(tox, DAMAGE_TOXIN, def_zone, damage_scale = damage_scale)
	if (oxy)
		apply_damage(oxy, DAMAGE_OXY, def_zone, damage_scale = damage_scale)
	if (clone)
		apply_damage(clone, DAMAGE_GENETIC, def_zone, damage_scale = damage_scale)
	if (halloss)
		apply_damage(halloss, DAMAGE_PAIN, def_zone, damage_scale = damage_scale)
	if(pending_wear)
		commit_armor_wear(pending_wear)
	return TRUE


// Each size tier above Medium reduces the chance of a physical melee knockdown.
/mob/living/proc/get_melee_knockdown_chance_multiplier()
	if(mob_size >= MOB_HUGE)
		return 0.3
	if(mob_size >= MOB_LARGE)
		return 0.5
	return 1

/mob/living/proc/apply_effect(effect = 0, effecttype = EFFECT_STUN, blocked = 0)
	if(!effect || (blocked >= 100))	return FALSE

	switch(effecttype)
		if (EFFECT_STUN)
			Stun(effect * blocked_mult(blocked))
		if (EFFECT_WEAKEN)
			Weaken(effect * blocked_mult(blocked))
		if (EFFECT_PARALYZE)
			Paralyse(effect * blocked_mult(blocked))
		if (EFFECT_PAIN)
			adjustHalLoss(effect * blocked_mult(blocked))
		if (EFFECT_STUTTER)
			if(status_flags & CANSTUN) // stun is usually associated with stutter - TODO CANSTUTTER flag?
				stuttering = max(stuttering, effect * blocked_mult(blocked))
		if (EFFECT_EYE_BLUR)
			eye_blurry = max(eye_blurry, effect * blocked_mult(blocked))
		if (EFFECT_SHOCK_BLUR)
			shock_blur = max(shock_blur, effect * blocked_mult(blocked))
		if (EFFECT_DROWSY)
			drowsyness = max(drowsyness, effect * blocked_mult(blocked))
	updatehealth()
	return TRUE

/mob/living/proc/apply_effects(stun = 0, weaken = 0, paralyze = 0, stutter = 0, eyeblur = 0, drowsy = 0, agony = 0, blocked = 0, blur_effect = EFFECT_EYE_BLUR)
	if (stun)
		apply_effect(stun, EFFECT_STUN, blocked)
	if (weaken)
		apply_effect(weaken, EFFECT_WEAKEN, blocked)
	if (paralyze)
		apply_effect(paralyze, EFFECT_PARALYZE, blocked)
	if (stutter)
		apply_effect(stutter, EFFECT_STUTTER, blocked)
	if (eyeblur)
		apply_effect(eyeblur, blur_effect, blocked)
	if (drowsy)
		apply_effect(drowsy, EFFECT_DROWSY, blocked)
	if (agony)
		apply_effect(agony, EFFECT_PAIN, blocked)
	return TRUE
