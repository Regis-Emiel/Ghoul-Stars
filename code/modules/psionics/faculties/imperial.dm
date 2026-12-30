/singleton/psionic_power/focused/invigorate
	name = "Invigorate"
	bar_icon = "invigorate"
	faculty = PSI_BIOMANCY
	min_rank = PSI_RANK_IOTA
	cost = 12
	recharge = 12 SECONDS
	reach = 3
	use_description = "Restore 25-85 stamina and relieve 5-35 oxygen loss."

/singleton/psionic_power/focused/invigorate/apply_effect(mob/living/caster, mob/living/carbon/human/target, grade)
	target.adjust_stamina(25 + 10 * psi_steps(grade))
	target.adjustOxyLoss(-5 * (psi_steps(grade) + 1))

/singleton/psionic_power/focused/warp_speed
	name = "Warp Speed"
	bar_icon = "warp_speed"
	faculty = PSI_BIOMANCY
	min_rank = PSI_RANK_ZETA
	cost = 28
	recharge = 30 SECONDS
	reach = 4
	use_description = "Reduce movement delay by 15-40% for 10-25 seconds."

/singleton/psionic_power/focused/warp_speed/apply_effect(mob/living/caster, mob/living/carbon/human/target, grade)
	var/steps = psi_steps(grade, PSI_RANK_ZETA)
	sustain_buff(caster, target, list("movement" = 0.85 - 0.05 * steps), (10 + 3 * steps) SECONDS)

/singleton/psionic_power/focused/unnatural_strength
	name = "Unnatural Strength"
	bar_icon = "strength"
	faculty = PSI_BIOMANCY
	min_rank = PSI_RANK_EPSILON
	cost = 50
	recharge = 40 SECONDS
	reach = 0
	use_description = "Gain 1/2/3/4/6/8 Strength for 10/15/20/25/30/35 seconds. Take 20/30/40/50/60/65% less brute damage, hit 8/14/20/26/35/45% harder and gain 10/20/30/40/55/70% stronger grabs."

/singleton/psionic_power/focused/unnatural_strength/apply_effect(mob/living/caster, mob/living/carbon/human/target, grade)
	var/steps = grade - PSI_RANK_DELTA
	var/static/list/strength = list(1, 2, 3, 4, 6, 8)
	var/static/list/melee = list(1.08, 1.14, 1.20, 1.26, 1.35, 1.45)
	var/static/list/grip = list(1.10, 1.20, 1.30, 1.40, 1.55, 1.70)
	sustain_buff(caster, target, list("attributes" = list(SKILL_STRENGTH = strength[steps + 2]), "brute" = max(0.35, 0.7 - 0.1 * steps), "melee_damage" = melee[steps + 2], "strength" = grip[steps + 2]), (15 + 5 * steps) SECONDS)

/singleton/psionic_power/focused/drain
	abstract_type = /singleton/psionic_power/focused/drain
	faculty = PSI_BIOMANCY
	min_rank = PSI_RANK_EPSILON
	cost = 60
	recharge = 60 SECONDS
	reach = 4
	hostile = TRUE
	human_only = FALSE
	aim_hint = "a living organic target"
	var/drained_stat

/singleton/psionic_power/focused/drain/life
	name = "Life Drain"
	bar_icon = "life_drain"
	drained_stat = SKILL_VIGOR
	use_description = "Drain 2-4 Vigor for 4-8 minutes, up to 5 points at Alpha or 6 at Alpha Plus. A Vigor save (DC 12/13/14/15/17/19, increased by Warp control) reduces this to 1 point for 20-60 seconds. Saving by 5 prevents it. Both drains are blocked until a minute after recovery."

/singleton/psionic_power/focused/drain/strength
	name = "Strength Drain"
	bar_icon = "strength_drain"
	drained_stat = SKILL_STRENGTH
	use_description = "Drain 2-4 Strength for 4-8 minutes, up to 5 points at Alpha or 6 at Alpha Plus. A Vigor save (DC 12/13/14/15/17/19, increased by Warp control) reduces this to 1 point for 20-60 seconds. Saving by 5 prevents it. Both drains are blocked until a minute after recovery."

/mob/living/var/next_biomancy_drain = 0

/singleton/psionic_power/focused/drain/valid_target(mob/living/caster, mob/living/target)
	if(!..() || (target.status_flags & GODMODE) || target.isSynthetic() || (!ishuman(target) && !istype(target.skillset, /datum/skillset/creature)))
		return FALSE
	return world.time >= target.next_biomancy_drain && !target.attribute_modifiers?["biomancy_drain"] && target.get_attribute(drained_stat) > ATTRIBUTE_MIN && psi_path_clear(caster.psi_origin(), target.loc, TRUE)

/singleton/psionic_power/focused/drain/apply_effect(mob/living/caster, mob/living/target, grade, damage, dice = skill_roll())
	var/steps = grade - PSI_RANK_DELTA
	var/extra = max(0, grade - PSI_RANK_BETA)
	var/dc = 13 + steps + extra
	if(ishuman(caster))
		var/mob/living/carbon/human/H = caster
		dc += round(H.physiology_bonus("warp_control") / 5)
	var/margin = dice + attribute_roll_modifier(target.get_attribute(SKILL_VIGOR)) - dc
	// Only a clear save negates the spell. A narrow save shortens it.
	if(target.resist_psi_effect(grade, save_margin = margin - 5))
		to_chat(caster, SPAN_NOTICE("[target] resists [name]."))
		return

	var/loss = margin >= 0 ? 1 : min(4 + extra, 1 + ceil(-margin / 2))
	loss = min(loss, target.get_attribute(drained_stat) - ATTRIBUTE_MIN)
	steps = min(3, steps)
	var/duration = margin >= 0 ? (30 + 10 * steps) SECONDS : (5 + steps) MINUTES
	var/time_left = margin >= 0 ? "[30 + 10 * steps] seconds" : "[5 + steps] minutes"
	var/list/points = list()
	points[drained_stat] = -loss
	target.set_attribute_modifier("biomancy_drain", points)
	var/singleton/hierarchy/skill/skill = GET_SINGLETON(drained_stat)
	addtimer(new Callback(target, TYPE_PROC_REF(/mob/living, recover_biomancy_drain), target.attribute_modifiers["biomancy_drain"], skill.name), duration)
	to_chat(target, SPAN_WARNING("Your [skill.name] falls by [loss] for [time_left]."))
	to_chat(caster, SPAN_NOTICE("[target] loses [loss] [skill.name] for [time_left]."))

/mob/living/proc/recover_biomancy_drain(list/grant, stat_name)
	if(remove_attribute_modifier("biomancy_drain", grant))
		next_biomancy_drain = world.time + 1 MINUTE
		to_chat(src, SPAN_NOTICE("Your [stat_name] returns."))

/singleton/psionic_power/focused/life_leech
	name = "Life Leech"
	bar_icon = "leech"
	damage_die = 6
	damage_dice = list(2, 2, 4, 6, 10, 12)
	damage_bonus = list(13, 23, 41, 54, 65, 83)
	faculty = PSI_BIOMANCY
	min_rank = PSI_RANK_EPSILON
	cost = 68
	recharge = 18 SECONDS
	reach = 3
	hostile = TRUE
	use_description = "Deal an average of 20/30/55/75/100/125 brute damage and heal your own wounds for half the damage dealt. Vigor can halve the damage."

/singleton/psionic_power/focused/life_leech/valid_target(mob/living/caster, mob/living/target)
	return ..() && !target.isSynthetic()

/singleton/psionic_power/focused/life_leech/apply_effect(mob/living/caster, mob/living/carbon/human/target, grade, damage)
	var/before = target.getBruteLoss()
	if(target.resist_psi_effect(grade))
		damage *= 0.5
	target.apply_damage(damage, DAMAGE_BRUTE, damage_flags = DAMAGE_FLAG_DISPERSED, armor_pen = psi_force_penetration(grade), silent = TRUE, pact_source = caster)
	caster.adjustBruteLoss(-clamp(target.getBruteLoss() - before, 0, damage) / 2)

/singleton/psionic_power/focused/endurance
	name = "Endurance"
	bar_icon = "endurance"
	faculty = PSI_BIOMANCY
	min_rank = PSI_RANK_EPSILON
	cost = 105
	recharge = 55 SECONDS
	reach = 4
	use_description = "Restore 15/25/50/75/100/125 stamina and grant 1/1/2/3/4/5 Vigor. Reduce pain, stun and knockdown duration by 15/30/45/60/75/80% for 5/10/15/20/30/30 seconds."

/singleton/psionic_power/focused/endurance/apply_effect(mob/living/caster, mob/living/carbon/human/target, grade)
	var/steps = grade - PSI_RANK_DELTA
	var/multiplier = max(0.2, 0.7 - 0.15 * steps)
	target.adjust_stamina(max(15, 25 * (steps + 1)))
	sustain_buff(caster, target, list("attributes" = list(SKILL_VIGOR = max(1, 1 + steps)), "pain" = multiplier, "stun" = multiplier, "weaken" = multiplier), (grade >= PSI_RANK_ALPHA ? 30 : 10 + 5 * steps) SECONDS)

/singleton/psionic_power/focused/reknit
	name = "Reknit Flesh"
	bar_icon = "reknit"
	faculty = PSI_BIOMANCY
	min_rank = PSI_RANK_EPSILON
	cost = 85
	recharge = 35 SECONDS
	reach = 1
	use_description = "Heal up to 12/20/35/50/75/100 brute and the same amount of burn damage. Relieve 5/10/20/30/40/50 oxygen loss."

/singleton/psionic_power/focused/reknit/apply_effect(mob/living/caster, mob/living/carbon/human/target, grade)
	var/static/list/healing = list(12, 20, 35, 50, 75, 100)
	var/index = grade - min_rank + 1
	target.adjustBruteLoss(-healing[index])
	target.adjustFireLoss(-healing[index])
	target.adjustOxyLoss(-max(5, 10 * (index - 1)))

/singleton/psionic_power/focused/precognition
	name = "Precognition"
	bar_icon = "precognition"
	faculty = PSI_TELEPATHY
	min_rank = PSI_RANK_ZETA
	cost = 24
	recharge = 24 SECONDS
	reach = 0
	use_description = "Reduce movement delay by 10-25% and shorten knockdowns by 20-75% for 10-27 seconds."

/singleton/psionic_power/focused/precognition/apply_effect(mob/living/caster, mob/living/carbon/human/target, grade)
	var/steps = psi_steps(grade, PSI_RANK_ZETA)
	sustain_buff(caster, target, list("movement" = max(0.75, 0.9 - 0.04 * steps), "weaken" = 0.75 - 0.1 * steps), (12 + 3 * steps) SECONDS)

/singleton/psionic_power/focused/scrier
	name = "Scrier's Gaze"
	bar_icon = "gaze"
	faculty = PSI_TELEPATHY
	min_rank = PSI_RANK_DELTA
	cost = 60
	recharge = 30 SECONDS
	reach = 0
	human_only = FALSE
	use_description = "Locate up to 1/1/2/3/4 nearby organic humans through walls within 6/9/12/15/18 tiles. You sense their direction and distance."

/singleton/psionic_power/focused/scrier/apply_effect(mob/living/caster, mob/living/target, grade)
	var/list/pulses = list()
	var/turf/origin = caster.psi_origin()
	for(var/mob/living/carbon/human/H in orange(9 + 3 * (grade - PSI_RANK_GAMMA), origin))
		if(H.stat == DEAD || !isturf(H.loc) || H.isSynthetic() || in_blank_field(H))
			continue
		pulses[H] = get_dist(origin, H)
	if(!length(pulses))
		to_chat(caster, SPAN_NOTICE("You sense no other minds nearby."))
		return
	for(var/i = 1 to min(max(1, grade - PSI_RANK_DELTA), length(pulses)))
		var/mob/living/carbon/human/nearest = pulses[1]
		for(var/mob/living/carbon/human/H in pulses)
			if(pulses[H] < pulses[nearest])
				nearest = H
		to_chat(caster, SPAN_NOTICE("You sense a mind [pulses[nearest]] tiles to the [dir2text(get_dir(origin, nearest))]."))
		pulses -= nearest

/singleton/psionic_power/focused/quench
	name = "Quench"
	bar_icon = "quench"
	faculty = PSI_PYROMANCY
	min_rank = PSI_RANK_IOTA
	cost = 10
	recharge = 5 SECONDS
	reach = 4
	human_only = FALSE
	aim_hint = "a burning creature"
	use_description = "Extinguish a burning creature and heal 4/5/6/7/8/10/12/15/18 burn damage."

/singleton/psionic_power/focused/quench/cast_reach(datum/psi_complexus/psi)
	return min(7, 2 + round(psi_steps(psi.cast_grade(faculty))))

/singleton/psionic_power/focused/quench/valid_target(mob/living/caster, mob/living/target)
	return ..() && target.on_fire

/singleton/psionic_power/focused/quench/apply_effect(mob/living/caster, mob/living/target, grade)
	target.ExtinguishMob()
	target.adjustFireLoss(-(grade >= PSI_RANK_ALPHA ? 15 + 3 * (grade - PSI_RANK_ALPHA) : 4 + 2 * psi_steps(grade)))

/singleton/psionic_power/focused/flame_shield
	name = "Flame Shield"
	bar_icon = "flame_shield"
	faculty = PSI_PYROMANCY
	min_rank = PSI_RANK_THETA
	cost = 30
	recharge = 25 SECONDS
	reach = 4
	use_description = "Quench flames and reduce burn damage by 20-75% for 10-27 seconds."

/singleton/psionic_power/focused/flame_shield/apply_effect(mob/living/caster, mob/living/carbon/human/target, grade)
	target.ExtinguishMob()
	var/duration = grade == PSI_RANK_ALPHA ? 25 : 12 + 3 * psi_steps(grade, PSI_RANK_ZETA)
	sustain_buff(caster, target, list("burn" = 0.75 - 0.1 * psi_steps(grade, PSI_RANK_ZETA)), duration SECONDS)

/singleton/psionic_power/focused/spontaneous_combustion
	name = "Spontaneous Combustion"
	bar_icon = "combustion"
	damage_die = 4
	damage_dice = list(4, 4, 6, 10, 14, 18)
	damage_bonus = list(12, 25, 60, 100, 215, 295)
	faculty = PSI_PYROMANCY
	min_rank = PSI_RANK_EPSILON
	cost = 65
	recharge = 18 SECONDS
	human_only = FALSE
	hostile = TRUE
	warning_time = 1.5 SECONDS
	use_description = "If the target stays on the mark for 1.5 seconds, they take an average of 22/35/75/125/250/340 burn damage. From Gamma, penetrating hits can injure the brain. Vigor can prevent ignition (1/1/3/5/7/9 fire stacks). A failed Willpower check deals 5 burn damage to you."

/singleton/psionic_power/focused/spontaneous_combustion/apply_effect(mob/living/caster, mob/living/target, grade, damage)
	check_warp_burn(caster, grade, 5)
	var/before = target.getFireLoss()
	psi_burn(target, damage, max(1, 3 + 2 * (grade - PSI_RANK_GAMMA)), grade, attacker = caster, focused = TRUE)
	if(!QDELETED(target))
		warp_trauma(target, grade, target.getFireLoss() - before, 0.65)

/singleton/psionic_power/focused/shove
	name = "Telekinetic Shove"
	bar_icon = "shove"
	faculty = PSI_TELEKINESIS
	min_rank = PSI_RANK_IOTA
	cost = 16
	recharge = 7 SECONDS
	reach = 4
	human_only = FALSE
	hostile = TRUE
	use_description = "Push a creature 1-7 tiles and drain 15-70 stamina at a range of 4-7. Strength, Vigor and size help resist both effects."

/singleton/psionic_power/focused/shove/cast_reach(datum/psi_complexus/psi)
	return telekinetic_reach(psi.cast_grade(faculty))

/singleton/psionic_power/focused/shove/valid_target(mob/living/caster, mob/living/target)
	return ..() && psi_path_clear(caster.psi_origin(), target.loc, TRUE)

/singleton/psionic_power/focused/shove/apply_effect(mob/living/caster, mob/living/target, grade)
	if(target.resist_psi_effect(grade, TRUE))
		return
	if(!target.anchored && !target.buckled)
		var/direction = get_dir(caster.psi_origin(), target)
		for(var/i = 1 to 1 + round(psi_steps(grade)))
			if(!step(target, direction))
				break
	target.adjust_stamina(-max(15, 10 * (1 + psi_steps(grade))))

/singleton/psionic_power/focused/crush
	name = "Psychic Crush"
	bar_icon = "crush"
	damage_die = 6
	damage_dice = list(6, 10, 14, 18, 22)
	damage_bonus = list(39, 85, 131, 237, 323)
	faculty = PSI_TELEKINESIS
	min_rank = PSI_RANK_DELTA
	cost = 65
	recharge = 22 SECONDS
	human_only = FALSE
	hostile = TRUE
	warning_time = 2 SECONDS
	use_sound = 'sound/effects/psi/vanderlin/gravity.ogg'
	use_description = "After two seconds, crush the target for an average of 60/120/180/300/400 brute damage and pin them for 1/2/3/4/5 seconds. From Gamma, penetrating hits can injure the brain. Moving off the mark avoids both. Strength, Vigor, size and grapple rank help resist the crush."

/singleton/psionic_power/focused/crush/apply_effect(mob/living/caster, mob/living/target, grade, damage)
	var/resistance = target.mob_size >= MOB_HUGE ? 2 : (target.mob_size >= MOB_LARGE ? 1 : 0)
	if(ishuman(target))
		var/mob/living/carbon/human/H = target
		resistance = max(resistance, H.species.grapple_rank)
	if(ishuman(target) || istype(target.skillset, /datum/skillset/creature))
		resistance += clamp(target.physical_skill() - SKILL_EXPERIENCED, 0, 1)
	var/duration = max(grade >= PSI_RANK_ALPHA ? 2 : 1, grade - PSI_RANK_DELTA + 1 - resistance)
	var/resisted = target.resist_psi_effect(grade, TRUE)
	var/penetration = psi_force_penetration(grade)
	var/before = target.getBruteLoss()
	target.apply_damage(max(0, damage - 10 * min(resistance, 3)), DAMAGE_BRUTE, damage_flags = DAMAGE_FLAG_DISPERSED, armor_pen = penetration, silent = TRUE, pact_source = caster)
	if(QDELETED(target))
		return
	warp_trauma(target, grade, target.getBruteLoss() - before, 0.48)
	if(resisted)
		return
	new /obj/temporary(get_turf(target), duration SECONDS, 'icons/map_project/port/psi_effects.dmi', "hierophant_squares")
	var/datum/movement_handler/mob/delay/movement = target.GetMovementHandler(/datum/movement_handler/mob/delay)
	movement?.SetDelay(duration SECONDS)

/singleton/psionic_power/focused/dome
	name = "Kine Shield"
	bar_icon = "kine_shield"
	faculty = PSI_TELEKINESIS
	min_rank = PSI_RANK_DELTA
	cost = 85
	recharge = 35 SECONDS
	use_description = "Shield yourself or another person for 10/14/18/24/24 seconds. Reduce brute by 20/35/50/65/70% and burn by 10/20/30/40/50%."

/singleton/psionic_power/focused/dome/apply_effect(mob/living/caster, mob/living/carbon/human/target, grade)
	var/steps = grade - PSI_RANK_DELTA
	var/list/grant = list("brute" = max(0.3, 0.8 - 0.15 * steps), "burn" = 0.9 - 0.1 * steps)
	var/duration = (grade >= PSI_RANK_ALPHA ? 24 : 10 + 4 * steps) SECONDS
	var/weakref/recipient = weakref(target)
	caster.psi?.sustain_spell(src, new Callback(caster, TYPE_PROC_REF(/mob/living, drop_kine_shield)), duration)
	LAZYINITLIST(caster.kine_shields)
	caster.kine_shields[recipient] = grant
	target.set_physiology_modifiers("psi_[type]", grant)
	addtimer(new Callback(src, PROC_REF(end_shield), weakref(caster), recipient, grant), duration)

/mob/living
	var/list/kine_shields

/singleton/psionic_power/focused/dome/proc/end_shield(weakref/source, weakref/recipient, list/grant)
	var/mob/living/caster = source.resolve()
	if(caster?.kine_shields?[recipient] == grant)
		LAZYREMOVE(caster.kine_shields, recipient)
	expire_attunement(recipient.resolve(), "psi_[type]", grant)

/mob/living/proc/drop_kine_shield()
	if(psi)
		LAZYREMOVE(psi.concentration, /singleton/psionic_power/focused/dome)
	if(!length(kine_shields))
		return
	var/singleton/psionic_power/focused/dome/shield = GET_SINGLETON(/singleton/psionic_power/focused/dome)
	for(var/weakref/recipient in kine_shields)
		shield.expire_attunement(recipient.resolve(), "psi_[shield.type]", kine_shields[recipient])
	kine_shields = null

/singleton/psionic_power/focused/dominate
	name = "Psychic Overload"
	bar_icon = "psy_overload"
	faculty = PSI_TELEPATHY
	min_rank = PSI_RANK_BETA
	cost = 160
	recharge = 60 SECONDS
	reach = 6
	hostile = TRUE
	warning_time = 1.5 SECONDS
	use_description = "Break concentration for 4/5/6 ticks, drain 80/100/120 stamina and cause confusion and hallucinations."

/singleton/psionic_power/focused/dominate/apply_effect(mob/living/caster, mob/living/carbon/human/target, grade)
	if(target.resist_psi_effect(grade, mental = TRUE))
		return
	var/ticks = 4 + grade - PSI_RANK_BETA
	target.psi?.stunned(ticks)
	target.adjust_stamina(-20 * ticks)
	target.set_confused(6)
	target.adjust_hallucination(25, 40)
