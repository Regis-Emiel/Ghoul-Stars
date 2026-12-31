/singleton/psionic_power
	abstract_type = /singleton/psionic_power
	var/name             // Name. If null, psipower won't be generated on roundstart.
	var/faculty          // Associated psi faculty.
	var/bar_icon = "spark"
	var/list/alternate_disciplines
	var/min_rank         // Minimum psi rank to use this power.
	var/cost             // Base Power cost for using this power.
	var/cooldown         // Deciseconds cooldown after using this power.
	var/recharge = 0     // Individual lockout, shared across disciplines.
	// One entry per grade from min_rank through Alpha Plus. Never store a cast's result on the singleton.
	var/damage_die
	var/list/damage_dice
	var/list/damage_bonus
	var/admin_log = TRUE // Whether or not using this power prints an admin attack log.
	var/use_ranged       // This power functions from a distance.
	var/use_melee        // This power functions at melee range.
	var/use_grab         // This power has a variant invoked via grab.
	var/use_manifest     // This power manifests an item in the user's hands.
	var/use_description  // A short description of how to use this power, shown via assay.
	// A sound effect to play when the power is used.
	var/use_sound = 'sound/effects/psi/power_used.ogg'

/singleton/psionic_power/proc/dice_count(grade, mob/living/caster, spend = FALSE)
	var/count = damage_dice[grade - min_rank + 1]
	var/obj/item/metamagic_rod/rod = caster?.ready_metamagic_rod()
	if(rod && !rod.expands_area && (!spend || rod.discharge(caster)))
		count += ceil(count / 4)
	return count

/singleton/psionic_power/proc/roll_damage(grade, mob/living/caster)
	return roll(dice_count(grade, caster, TRUE), damage_die) + damage_bonus[grade - min_rank + 1]

/singleton/psionic_power/proc/damage_formula(grade, mob/living/caster)
	return "[dice_count(grade, caster)]d[damage_die] + [damage_bonus[grade - min_rank + 1]]"

/singleton/psionic_power/proc/available_to(datum/psi_complexus/psi)
	return psi && !isnull(casting_discipline(psi))

// Shared spells use their native discipline first, then an eligible alternate.
/singleton/psionic_power/proc/casting_discipline(datum/psi_complexus/psi)
	var/required = max(PSI_RANK_IOTA, min_rank)
	if((faculty in psi.active_disciplines) && psi.unlock_grade(faculty) >= required)
		return faculty
	for(var/id in alternate_disciplines)
		if((id in psi.active_disciplines) && psi.unlock_grade(id) >= required)
			return id

/singleton/psionic_power/proc/casting_grade(datum/psi_complexus/psi)
	return psi.cast_grade(alternate_disciplines ? casting_discipline(psi) : faculty, max(PSI_RANK_IOTA, min_rank))

/singleton/psionic_power/proc/has_discipline(datum/psi_complexus/psi)
	if(faculty in psi.active_disciplines)
		return TRUE
	for(var/discipline in alternate_disciplines)
		if(discipline in psi.active_disciplines)
			return TRUE
	return FALSE

/singleton/psionic_power/proc/requires_push(datum/psi_complexus/psi)
	if(psi.casting_mode() != PSI_PUSH || !available_to(psi))
		return FALSE
	return min_rank > psi.discipline_strength(casting_discipline(psi)) - (psi.projection ? 3 : 0)

/singleton/psionic_power/proc/cast_cost(mob/living/user, atom/target)
	return cost

/singleton/psionic_power/proc/invoke(mob/living/user, atom/target)
	return commit_cast(user, target)

/singleton/psionic_power/proc/commit_cast(mob/living/user, atom/target)
	if(user.poise_interrupted() || !available_to(user.psi) || world.time < user.psi.power_ready[type])
		return FALSE

	var/price = cast_cost(user, target)
	var/paid = user.psi.power_cost(price, src)
	var/school = casting_discipline(user.psi)
	if(price)
		// An automatic gesture should never cause a catastrophic overdraw.
		if((price >= 50 || istype(src, /singleton/psionic_power/focused)) && user.warp_power < paid)
			to_chat(user, SPAN_WARNING("[name] requires [paid] Power."))
			return FALSE
		if(!user.psi.spend_power(price, target = target, spell = src))
			return FALSE
	else if(user.blank_blocks_power(target))
		return FALSE

	user.psi.recover_after = world.time + 2 SECONDS
	if(recharge)
		user.psi.power_ready[type] = world.time + reuse_delay(user.psi)

	var/user_psi_leech = user.do_psionics_check(price, user)
	if(user_psi_leech)
		to_chat(user, SPAN_WARNING("Your power is leeched away by \the [user_psi_leech] as fast as you can focus it..."))
		return FALSE

	if(target != user && target.do_psionics_check(price, user))
		to_chat(user, SPAN_WARNING("Your power skates across \the [target], but cannot get a grip..."))
		return FALSE

	user.psi.projection?.delay_return()
	user.psi.break_quen_channel(src)
	if(istype(src, /singleton/psionic_power/focused/whisper) || istype(src, /singleton/psionic_power/focused/interception))
		if(user.client)
			var/image/cue = image('icons/map_project/port/warp_cast.dmi', user, "aura", ABOVE_HUMAN_LAYER)
			cue.color = "#ed95ff"
			flick_overlay(cue, list(user.client), 6)
	else if(get_turf(user))
		pulse(user.psi_origin(), 6)
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		if(requires_push(user.psi))
			H.vessel?.remove_reagent(/datum/reagent/blood, 30)
			H.adjustBruteLoss(10)
			attune(H, list("attributes" = list(SKILL_STRENGTH = -2), "movement" = 1.2), 90 SECONDS, "psi_push")
			to_chat(H, SPAN_DANGER("You feel blood in your mouth. Your limbs grow heavy."))
		H.add_perils(perils_gain(user.psi, price))
	if(school && paid)
		user.psi?.practise_discipline(school, paid)
	return TRUE

/singleton/psionic_power/proc/handle_post_power(mob/living/user, atom/target)
	if(user.mind?.chaos_oath)
		user.mind.tzeentch_discovery(user, spell = type)
	if(cooldown && user.psi)
		user.psi.set_cooldown(cooldown)
	if(admin_log && ismob(user) && ismob(target))
		admin_attack_log(user, target, "Used psipower ([name])", "Was subjected to a psipower ([name])", "used a psipower ([name]) on")
	if(use_sound)
		playsound(user.psi_origin(), use_sound, 75)
