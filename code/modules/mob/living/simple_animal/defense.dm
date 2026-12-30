/mob/living/simple_animal/proc/projectile_dodge_chance(obj/item/projectile/shot)
	return 0

/mob/living/simple_animal/hostile/projectile_dodge_chance(obj/item/projectile/shot)
	if(!dodgey || shot.large_spell || stat || lying || buckled || incapacitated() || controlled_by_grab())
		return 0
	return dodgey

/mob/living/simple_animal/proc/creature_health_damage(amount, damage_type, agony = 0)
	switch(damage_type)
		if(DAMAGE_BRUTE)
			amount /= 2
		if(DAMAGE_BURN)
			amount /= 1.5
		if(DAMAGE_STUN)
			amount /= 6
	if(agony > 0)
		amount += agony / 6
		if(health < agony * 3)
			Paralyse(agony / 20)
			visible_message(SPAN_WARNING("[src] is stunned momentarily!"))
	return amount

/mob/living/simple_animal/hostile/creature_health_damage(amount, damage_type, agony = 0)
	return warded_hit(..())

/mob/living/simple_animal/bullet_act(obj/item/projectile/shot, def_zone)
	if(!shot || (status_flags & GODMODE))
		return PROJECTILE_FORCE_MISS
	// Hellfire deals its own damage in on_hit().
	if(shot.nodamage && !istype(shot, /obj/item/projectile/daemon_fireball) && !istype(shot, /obj/item/projectile/daemon_fragment))
		return FALSE
	if(ai_holder && shot.firer)
		ai_holder.react_to_attack(shot.firer)
	if(prob(projectile_dodge_chance(shot)))
		return PROJECTILE_FORCE_MISS
	if(shot.nodamage)
		shot.on_hit(src, 0, def_zone)
		return FALSE

	var/force = shot.get_damage_against(src)
	var/damage_type = shot.damage_type
	var/flags = shot.damage_flags()
	if(force > 0 && !can_damage_health(force, damage_type, flags))
		shot.on_blocked(src, def_zone)
		return FALSE
	var/damage = force
	var/blocked = 0
	if(force > 0 && (LAZYLEN(natural_armor) || psi))
		var/kinetic = damage_type == DAMAGE_BRUTE && istype(shot, /obj/item/projectile/bullet)
		var/list/result = modify_damage_by_armor(def_zone, force, damage_type, flags, src, shot.get_armor_penetration_against(src), TRUE, kinetic = kinetic, projectile = TRUE)
		damage = result[1]
		damage_type = result[2]
		blocked = clamp(1 - damage / force, 0, 1)
		force -= result["psychic_block"]

	if(damage_type == DAMAGE_BRUTE && istype(shot, /obj/item/projectile/bullet))
		physical_impact(force, shot)
	bullet_impact_visuals(shot, def_zone, damage)
	if(blocked >= 1)
		shot.on_blocked(src, def_zone)
		return FALSE

	receive_creature_shot(damage, damage_type, shot, flags, shot.agony * (1 - blocked))
	shot.on_hit(src, 100 * blocked, def_zone)
	return FALSE

/mob/living/simple_animal/proc/receive_creature_shot(amount, damage_type, obj/item/projectile/shot, flags, agony)
	var/loss = vary_damage(creature_health_damage(amount, damage_type, agony))
	if(loss > 0)
		if(length(GLOB.bloodpact.current_antagonists))
			record_pact_hit(shot.firer)
		adjustBruteLoss(loss)

/mob/living/simple_animal/hostile/proc/melee_defence_chance(obj/item/weapon, mob/living/user)
	if(user == src || a_intent == I_HELP || lying || buckled || incapacitated() || controlled_by_grab())
		return 0
	var/chance = round(dodgey / 4)
	if(blocky && default_parry_check(src, user, weapon))
		chance += blocky
	if(!chance)
		return 0
	return clamp(chance + melee_accuracy_penalty(user, weapon), 0, 85)

/mob/living/simple_animal/hostile/resolve_item_attack(obj/item/I, mob/living/user, target_zone)
	if(prob(melee_defence_chance(I, user)))
		visible_message(SPAN_WARNING("\The [src] avoids \the [user]'s attack!"))
		return
	return ..()

/mob/living/simple_animal/attack_hand(mob/living/carbon/human/M as mob)
	..()
	switch (M.a_intent)
		if (I_HELP)
			if (health > 0)
				M.visible_message(SPAN_NOTICE("\The [M] [response_help] \the [src]."))

		if (I_DISARM)
			M.visible_message(SPAN_NOTICE("\The [M] [response_disarm] \the [src]."))
			M.do_attack_animation(src)

		if (I_HURT)
			if(M.poise_interrupted())
				return
			M.setClickCooldown(DEFAULT_ATTACK_COOLDOWN * M.melee_recovery())
			var/force = harm_intent_damage
			var/harm_verb = response_harm
			var/datum/unarmed_attack/attack
			var/hit_zone = M.zone_sel?.selecting || BP_CHEST
			if(ishuman(M) && M.species)
				attack = M.get_unarmed_attack(src, hit_zone)
				if(!attack || M.incapacitated() || world.time < M.last_attack + attack.delay)
					return
				M.last_attack = world.time + attack.delay * (M.melee_recovery() - 1)
				force = attack.strike_force(M, rand(1, 5))
				harm_verb = pick(attack.attack_verb)
			M.do_attack_animation(src, attack ? attack.melee_swipe_style() : "blunt")
			if(ai_holder)
				ai_holder.react_to_attack(M)
			var/damage_type = attack ? attack.get_damage_type() : DAMAGE_BRUTE
			var/flags = attack ? attack.damage_flags() : EMPTY_BITFIELD
			if(!can_damage_health(force, damage_type, flags) || !resolve_item_attack(null, M, hit_zone))
				return
			if(attack)
				playsound(loc, attack.attack_sound, 25, 1, -1)
			M.visible_message(SPAN_WARNING("\The [M] [harm_verb] \the [src]!"))
			if(damage_type != DAMAGE_PAIN)
				apply_melee_hit(M, force, damage_type, hit_zone, flags)

	return

/mob/living/simple_animal/use_tool(obj/item/tool, mob/user, list/click_params)
	var/field_dressing = stat == DEAD && tool.edge && meat_amount > 0 && ispath(meat_type, /obj/item/reagent_containers/food/snacks) && !isSynthetic()
	if (field_dressing || istype(tool, /obj/item/material/knife/kitchen/cleaver))
		if (stat != DEAD)
			USE_FEEDBACK_FAILURE("\The [src] must be dead before you can butcher \him.")
			return TRUE
		if (!meat_type || !meat_amount)
			USE_FEEDBACK_FAILURE("\The [src] can't be butchered.")
			return TRUE
		var/turf/turf = get_turf(src)
		if (!field_dressing && !locate(/obj/structure/table, turf))
			USE_FEEDBACK_FAILURE("You need to place \the [src] on a table to butcher \him.")
			return TRUE
		var/time_to_butcher = mob_size
		user.visible_message(
			SPAN_WARNING("\The [user] begins butchering \the [src]'s corpse with \a [tool]."),
			SPAN_WARNING("You begin \the [src]'s corpse with \the [tool].")
		)
		var/completed = user.do_skilled(time_to_butcher, SKILL_COOKING, src)
		if(QDELETED(src) || stat != DEAD || meat_amount <= 0)
			return TRUE
		if (!completed || !user.use_sanity_check(src, tool))
			USE_FEEDBACK_FAILURE("Some of \the [src]'s meat is ruined.")
			subtract_meat(user)
			return TRUE
		if (user.skill_fail_prob(SKILL_COOKING, 60, SKILL_TRAINED))
			subtract_meat(user)
			user.visible_message(
				SPAN_WARNING("\The [user] botches harvesting \the [src], and ruins some of the meat in the process."),
				SPAN_WARNING("You botch harvesting \the [src], and ruins some of the meat in the process.")
			)
			return TRUE
		harvest(user, user.get_skill_value(SKILL_COOKING))
		user.visible_message(
			SPAN_WARNING("\The [user] harvests some meat from \the [src] with \a [tool]."),
			SPAN_WARNING("You harvest some meat from \the [src] with \the [tool].")
		)
		return TRUE

	// Medical - Attempt healing
	if (istype(tool, /obj/item/stack/medical))
		if (stat == DEAD)
			USE_FEEDBACK_FAILURE("\The [src] is dead, medical items won't bring \him back to life.")
			return TRUE
		if (health >= maxhealth)
			USE_FEEDBACK_FAILURE("\The [src] doesn't need any healing.")
			return TRUE
		var/obj/item/stack/medical/medical = tool
		if (!medical.animal_heal)
			USE_FEEDBACK_FAILURE("\The [medical] won't help \the [src].")
			return TRUE
		if (!medical.use(1))
			USE_FEEDBACK_STACK_NOT_ENOUGH(medical, 1, "to heal \the [src].")
			return TRUE
		adjustBruteLoss(-medical.animal_heal)
		user.visible_message(
			SPAN_NOTICE("\The [user] applies [medical.get_vague_name(FALSE)] to \the [src]'s injuries."),
			SPAN_NOTICE("You apply [medical.get_exact_name(1)] to \the [src]'s injuries."),
			exclude_mobs = list(src)
		)
		to_chat(src, SPAN_NOTICE("\The [user] applies [medical.get_vague_name(FALSE)] to your injuries."),)
		return TRUE

	return ..()

/mob/living/simple_animal/hit_with_weapon(obj/item/O, mob/living/user, effective_force, hit_zone, list/impact)
	if(effective_force <= resistance || O.damtype == DAMAGE_PAIN)
		to_chat(user, SPAN_WARNING("Your blow has no effect."))
		return FALSE
	if(supernatural && istype(O, /obj/item/nullrod))
		effective_force *= 2
		purge = 3
	return apply_melee_hit(user, effective_force * user.melee_force_multiplier(O), O.damtype, hit_zone, O.damage_flags(), O, impact)

/mob/living/simple_animal/proc/melee_health_damage(amount, damage_type)
	return damage_type == DAMAGE_STUN ? amount / 8 : amount

/mob/living/simple_animal/apply_melee_damage(mob/living/user, amount, damage_type, zone, flags, obj/item/weapon, list/impact, list/wear)
	if(amount <= 0 || (status_flags & GODMODE))
		return FALSE
	var/force = amount
	if(LAZYLEN(natural_armor) || psi)
		var/list/result = modify_damage_by_armor(zone, amount, damage_type, flags, src, weapon?.armor_penetration, TRUE, kinetic = !!psi)
		force -= result["psychic_block"]
		if(impact)
			impact["blocked"] = clamp(1 - result[1] / amount, 0, 1)
		amount = result[1]
		damage_type = result[2]
		flags = result[3]
	if(damage_type == DAMAGE_BRUTE)
		physical_impact(force, weapon)
	// Creature health was tuned against the weapon's listed force.
	if(weapon)
		amount /= EXPERIENCED_MELEE_FORCE
	var/damage = vary_damage(melee_health_damage(amount, damage_type))
	if(damage <= 0)
		return FALSE
	if(length(GLOB.bloodpact.current_antagonists))
		record_pact_hit(user)
	var/before = health
	adjustBruteLoss(damage)
	if(health >= before)
		return FALSE
	if(impact)
		impact["dealt"] = TRUE
	// Hostile weapon damage already accounts for the full wound.
	if((flags & (DAMAGE_FLAG_EDGE | DAMAGE_FLAG_SHARP)) && (!weapon || !istype(src, /mob/living/simple_animal/hostile)))
		adjustBleedTicks(damage)
	return TRUE

/mob/living/simple_animal/proc/reflect_unarmed_damage(mob/living/carbon/human/attacker, damage_type, description)
	if(attacker.a_intent == I_HURT)
		var/hand_hurtie
		if(attacker.hand)
			hand_hurtie = BP_L_HAND
		else
			hand_hurtie = BP_R_HAND
		attacker.apply_damage(rand(return_damage_min, return_damage_max), damage_type, hand_hurtie, used_weapon = description)
		if(rand(25))
			to_chat(attacker, SPAN_WARNING("Your attack has no obvious effect on \the [src]'s [description]!"))
