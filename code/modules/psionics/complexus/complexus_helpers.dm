/datum/psi_complexus/proc/cancel()
	clear_concentration()
	stop_listening()
	end_lightning()
	owner.RemoveClickHandler(/datum/click_handler/psi_target)
	sound_to(owner, sound('sound/effects/psi/power_fail.ogg'))
	if(LAZYLEN(manifested_items))
		for(var/obj/item/thing in manifested_items)
			owner.drop_from_inventory(thing)
			if(!QDELETED(thing))
				qdel(thing)
		manifested_items = null

/datum/psi_complexus/proc/stunned(amount)
	var/old_stun = stun
	stun = max(stun, amount)
	if(amount && !old_stun)
		to_chat(owner, SPAN_DANGER("Your concentration has been shattered! You cannot focus your psi power!"))
		ui?.update_icon()
	cancel()

/datum/psi_complexus/proc/get_armour(armourtype)
	if(use_psi_armour && can_use_passive())
		if(!get_rank(SSpsi.armour_faculty_by_type[armourtype]))
			return 0
		var/static/list/protection = list(16, 25, 36, 49, 64, 100, 100, 120, 120)
		return round(protection[rating - PSI_RANK_IOTA + 1] * owner.warp_power_fraction())
	else
		return 0

/datum/psi_complexus/proc/get_rank(faculty)
	return (faculty in active_disciplines) ? rating : PSI_RANK_RHO

/datum/psi_complexus/proc/set_grade(grade)
	base_grade = clamp(round(grade), PSI_RANK_RHO, PSI_RANK_MAX)
	update()

/datum/psi_complexus/proc/set_cooldown(value)
	next_power_use = max(next_power_use, world.time + value)
	ui?.update_icon()

/datum/psi_complexus/proc/can_use_passive()
	return (rating >= PSI_RANK_IOTA && owner.stat == CONSCIOUS && !suppressed && !stun)

/datum/psi_complexus/proc/can_use(incapacitation_flags)
	return (rating >= PSI_RANK_IOTA && owner.stat == CONSCIOUS && (!incapacitation_flags || !owner.incapacitated(incapacitation_flags)) && !suppressed && !stun && !owner.poise_interrupted() && world.time >= next_power_use)

/datum/psi_complexus/proc/grade_discount(grade)
	var/static/list/prices = list(100, 98, 95, 93, 90, 85, 80, 75, 70)
	return prices[grade - PSI_RANK_IOTA + 1] / 100

/datum/psi_complexus/proc/power_cost(value, singleton/psionic_power/spell)
	if(!value)
		return 0
	// Keep upkeep and bespoke price tables separate from scaling spell costs.
	if(spell && spell.min_rank >= PSI_RANK_IOTA && spell.min_rank <= PSI_RANK_DELTA && !istype(spell, /singleton/psionic_power/focused/bolt_change))
		var/steps = max(0, spell.casting_grade(src) - spell.min_rank)
		return max(1, ceil(value * grade_discount(spell.min_rank) * (1 + 0.04 * steps)))
	return max(1, ceil(value * cost_modifier))

/datum/psi_complexus/proc/spend_power(value = 0, check_incapacitated, atom/target, singleton/psionic_power/spell)
	. = FALSE
	if(isnull(check_incapacitated))
		check_incapacitated = (INCAPACITATION_STUNNED|INCAPACITATION_KNOCKOUT)
	if(can_use(check_incapacitated))
		if(owner.blank_blocks_power(target))
			return FALSE
		value = power_cost(value, spell)
		if(value <= owner.warp_power)
			owner.adjust_warp_power(-value)
			ui?.update_icon()
			. = TRUE
		else
			backblast(abs(owner.warp_power - value))
			owner.adjust_warp_power(-value)
			. = FALSE
		ui?.update_icon()

/datum/psi_complexus/proc/spend_power_armor(value = 0)
	armor_cost += value

/mob/living/carbon/human/var/list/aura_read_times

/mob/living/carbon/human/proc/can_read_aura(mob/living/carbon/human/subject)
	if(!psi?.can_use_passive() || QDELETED(subject) || subject == src || subject.stat == DEAD || !length(subject.psi?.active_disciplines))
		return FALSE
	if(!subject.psi.aura_opacity() || (client && client.eye != src) || !can_see_person(subject) || in_blank_field(src, subject))
		return FALSE
	return TRUE

/mob/living/carbon/human/proc/read_aura(mob/living/carbon/human/subject, dice, second_roll)
	if(!can_read_aura(subject))
		return
	var/subject_ref = "\ref[subject]"
	if(world.time < aura_read_times?[subject_ref])
		to_chat(src, SPAN_NOTICE("You need to wait before reading this aura again."))
		return
	LAZYSET(aura_read_times, subject_ref, world.time + 5 MINUTES)
	if(isnull(dice))
		dice = contest_roll()

	// A borrowed colour can conceal a Chaos discipline behind an Imperial one.
	var/list/schools = subject.psi.active_disciplines
	var/school = schools[1]
	if(PSI_TZEENTCH in schools)
		school = PSI_TZEENTCH
	else if(PSI_NURGLE in schools)
		school = PSI_NURGLE
	if(subject.mind?.chaos_oath || school == PSI_TZEENTCH || school == PSI_NURGLE)
		dice = min(dice, isnull(second_roll) ? contest_roll() : second_roll)
	var/dc = 11 + min(8, attribute_roll_modifier(subject.get_attribute(SKILL_WILLPOWER)))
	if(!psi_will_save(dc, dice))
		to_chat(src, SPAN_NOTICE("You can't make out the discipline."))
		return
	to_chat(src, SPAN_NOTICE("You recognise the mark of [capitalize(school)] in the aura."))
	return school

/datum/psi_complexus/proc/can_see_aura(image/I)
	return I.loc != owner && !suppressed && rating >= PSI_RANK_IOTA && length(active_disciplines)

/datum/psi_complexus/proc/hide_auras(client/viewer = owner.client)
	if(viewer)
		for(var/thing in SSpsi.all_aura_images)
			viewer.images -= thing

/datum/psi_complexus/proc/show_auras()
	if(owner.client)
		for(var/image/I in SSpsi.all_aura_images)
			if(can_see_aura(I))
				owner.client.images |= I
			else
				owner.client.images -= I

/datum/psi_complexus/proc/backblast(value)

	// Can't backblast if you're controlling your power.
	if(!owner || suppressed)
		return FALSE

	sound_to(owner, sound('sound/effects/psi/power_feedback.ogg'))
	to_chat(owner, SPAN_DANGER(FONT_LARGE("Wild energistic feedback blasts across your psyche!")))
	stunned(value * 2)
	set_cooldown(value * 100)

	if(prob(value*10)) owner.emote("scream")

	// Your head asplode.
	owner.adjustBrainLoss(value)
	if(ishuman(owner))
		var/mob/living/carbon/human/pop = owner
		if(pop.should_have_organ(BP_BRAIN))
			var/obj/item/organ/internal/brain/sponge = pop.internal_organs_by_name[BP_BRAIN]
			if(sponge && sponge.damage >= sponge.max_damage)
				var/obj/item/organ/external/affecting = pop.get_organ(sponge.parent_organ)
				if(affecting && !affecting.is_stump())
					affecting.droplimb(0, DROPLIMB_BLUNT)
					if(sponge) qdel(sponge)

/datum/psi_complexus/proc/reset()
	aura_color = initial(aura_color)
	boost_grade = PSI_RANK_RHO
	boost_disciplines = null
	cancel()
	update()

// Theta and Epsilon interpolate between the original grades on continuous curves.
/proc/psi_steps(grade, from = PSI_RANK_IOTA)
	var/static/list/steps = list(-2, -1, 0, 0.5, 1, 1.5, 2, 3, 4, 5, 6)
	return steps[grade + 1] - steps[from + 1]

// Bloodpact promotions retain their original milestones.
/proc/next_psi_milestone(grade)
	switch(grade)
		if(PSI_RANK_IOTA)
			return PSI_RANK_ZETA
		if(PSI_RANK_ZETA)
			return PSI_RANK_DELTA
	return min(grade + 1, PSI_RANK_MAX)

/datum/psi_complexus
	var/list/concentration

/datum/psi_complexus/proc/concentration_limit()
	return rating >= PSI_RANK_ALPHA ? 3 : (rating >= PSI_RANK_DELTA ? 2 : 1)

/datum/psi_complexus/proc/trim_concentration()
	// Drop lost disciplines before evicting an older, still valid spell.
	for(var/path in concentration)
		var/singleton/psionic_power/spell = GET_SINGLETON(path)
		if(path != /singleton/psionic_power/focused/astral_projection && !spell.has_discipline(src))
			release_focus(path)
	while(length(concentration) > concentration_limit())
		release_focus(oldest_releasable_spell())

/datum/psi_complexus/proc/oldest_releasable_spell()
	for(var/path in concentration)
		if(path != /singleton/psionic_power/focused/astral_projection)
			return path

/datum/psi_complexus/proc/clear_concentration()
	for(var/path in concentration?.Copy())
		if(path != /singleton/psionic_power/focused/astral_projection)
			release_focus(path)

/datum/psi_complexus/proc/sustain_spell(singleton/psionic_power/spell, datum/callback/end_effect, duration)
	release_focus(spell.type)
	LAZYINITLIST(concentration)
	concentration[spell.type] = end_effect
	if(duration)
		addtimer(new Callback(src, PROC_REF(release_focus), spell.type, end_effect), duration)
	if(length(concentration) > concentration_limit())
		var/singleton/psionic_power/old = oldest_releasable_spell()
		to_chat(owner, SPAN_NOTICE("You release [initial(old.name)] to concentrate on [spell.name]."))
		trim_concentration()

/datum/psi_complexus/proc/release_focus(path, datum/callback/expected)
	var/datum/callback/end_effect = concentration?[path]
	if(!end_effect || (expected && expected != end_effect))
		return
	LAZYREMOVE(concentration, path)
	invoke(end_effect)

/datum/psi_complexus/proc/break_quen_channel(singleton/psionic_power/spell)
	if(concentration_limit() == 1 && !istype(spell, /singleton/psionic_power/focused/quen/shield))
		release_focus(/singleton/psionic_power/focused/quen/shield)
