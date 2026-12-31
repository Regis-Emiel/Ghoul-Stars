/datum/psi_complexus/proc/update(force)

	set waitfor = FALSE

	var/old_grade = rating
	var/personal_grade = owner.personal_psi_grade()
	if(ishuman(owner))
		var/mob/living/carbon/human/H = owner
		var/static/list/resilience = list(
			list("max_health" = 1.04, "incoming_damage" = 0.97),
			list("max_health" = 1.07, "incoming_damage" = 0.95),
			list("max_health" = 1.10, "incoming_damage" = 0.92),
			list("max_health" = 1.15, "incoming_damage" = 0.88)
		)
		var/list/bonus = base_grade >= PSI_RANK_GAMMA && !H.isSynthetic() ? resilience[base_grade - PSI_RANK_GAMMA + 1] : null
		if(H.physiology_modifiers?["psyker_grade"] != bonus)
			H.set_physiology_modifiers("psyker_grade", bonus)
	rating = max(personal_grade, boost_grade)
	if(base_grade < PSI_RANK_DELTA)
		selected_mode = PSI_UNFETTERED
	owner.update_power_capacity(rating)
	// Borrowed power cannot unlock a dormant personal discipline.
	active_disciplines = personal_grade >= PSI_RANK_IOTA ? disciplines.Copy() : list()
	if(length(boost_disciplines))
		active_disciplines |= boost_disciplines
	// A borrowed body must not carry another patron's powers into the oath.
	if(owner.mind?.chaos_oath)
		active_disciplines -= PSI_TZEENTCH
		active_disciplines -= PSI_NURGLE
	if(owner.warp_favour_grade >= PSI_RANK_IOTA && istype(owner.mind?.chaos_oath, /datum/chaos_oath/tzeentch))
		active_disciplines |= PSI_TZEENTCH
	if(owner.warp_favour_grade >= PSI_RANK_IOTA && istype(owner.mind?.chaos_oath, /datum/chaos_oath/nurgle))
		active_disciplines |= PSI_NURGLE
	rebuild_power_cache = TRUE
	refresh_rune_mark()
	trim_concentration()
	if(base_grade >= PSI_RANK_DELTA && length(disciplines & GLOB.imperial_disciplines))
		owner.verbs |= /mob/living/proc/teach_discipline
	else
		owner.verbs -= /mob/living/proc/teach_discipline
	if(rating < PSI_RANK_IOTA || !length(active_disciplines))
		if(ui)
			suppressed = TRUE
			cancel()
			hide_auras()
			if(owner.client)
				owner.client.screen -= ui.components
				owner.client.screen -= ui
			QDEL_NULL(ui)
			if(_aura_image)
				destroy_aura_image(_aura_image)
				_aura_image = null
			announced = FALSE
		if(!base_grade && !length(disciplines))
			qdel(src)
		return

	var/aura_faculty = active_disciplines[1]
	var/datum/chaos_oath/oath = owner.mind?.chaos_oath
	if(oath && owner.warp_favour_stage)
		if(!oath.aura_discipline)
			oath.aura_discipline = pick(GLOB.imperial_disciplines)
		aura_faculty = oath.aura_discipline
	cost_modifier = grade_discount(rating)
	if(rating > old_grade)
		sound_to(owner, 'sound/effects/psi/power_unlock.ogg')
	if(!ui)
		ui = new(owner)
	ui.rebuild()
	if(owner.client)
		owner.client.screen |= ui
		if(!suppressed)
			show_auras()
	var/image/aura_image = get_aura_image()
	// Subtract the complementary tint to keep the same hue at Gamma and above.
	var/dark = rating >= PSI_RANK_GAMMA
	aura_image.blend_mode = dark ? BLEND_SUBTRACT : BLEND_ADD
	switch(aura_faculty)
		if(PSI_TELEPATHY) aura_color = dark ? "#66d6a2" : "#ed508f"
		if(PSI_TELEKINESIS) aura_color = dark ? "#aad866" : "#9b76f5"
		if(PSI_BIOMANCY) aura_color = dark ? "#e26692" : "#4adba6"
		if(PSI_ELECTROMANCY) aura_color = dark ? "#d38c66" : "#67ceff"
		if(PSI_PYROMANCY) aura_color = dark ? "#66b6ed" : "#ff9245"
		else aura_color = dark ? "#aaffaa" : "#ab77cc"
	aura_image.pixel_x = -owner.default_pixel_x
	aura_image.pixel_y = -owner.default_pixel_y

	if(!announced && owner && owner.client && !QDELETED(src))
		announced = TRUE
		to_chat(owner, "<hr>")
		to_chat(owner, SPAN_NOTICE(FONT_LARGE("You are a <b>Psyker</b>, with a direct portal to hell within your head. Try not to lose control.")))
		to_chat(owner, "<hr>")

/datum/psi_complexus/proc/aura_opacity()
	return clamp((suppressed ? 0 : 64) + 22 * (rating - PSI_RANK_IOTA), 0, 255)

/datum/psi_complexus/var/next_blank_pain = 0

/datum/psi_complexus/proc/feel_blank_pressure()
	if(rating < PSI_RANK_IOTA || world.time < next_blank_pain || !ishuman(owner) || owner.stat != CONSCIOUS)
		return
	var/mob/living/carbon/human/H = owner
	var/pressure = H.blank_pressure()
	if(!pressure || H.InStasis())
		return
	next_blank_pain = world.time + 5 SECONDS
	H.custom_pain("My head aches.", pressure * 2)

/datum/psi_complexus/Process()
	feel_blank_pressure()
	if(projection)
		check_projection()
	if(!ui)
		if(owner.stat != DEAD)
			owner.recover_warp_power()
		return
	check_nearby_latents()
	remember_minds()
	if(listening_grade)
		maintain_interception()
	var/update_hud
	if(armor_cost)
		var/value = power_cost(armor_cost)
		if(value <= owner.warp_power)
			owner.adjust_warp_power(-value)
		else
			backblast(abs(owner.warp_power - value))
			owner.adjust_warp_power(-value)
		update_hud = TRUE
		armor_cost = 0

	if(stun)
		stun--
		if(stun)
			if(!suppressed)
				suppressed = TRUE
				update_hud = TRUE
		else
			to_chat(owner, SPAN_NOTICE("You have recovered your mental composure."))
			update_hud = TRUE
	else
		var/psi_leech = owner.do_psionics_check()
		if(psi_leech)
			if(owner.warp_power > 10)
				owner.adjust_warp_power(-rand(15,20))
				to_chat(owner, SPAN_DANGER("You feel your psi-power leeched away by \the [psi_leech]..."))
			else
				owner.adjust_warp_power(1)
		else
			owner.recover_warp_power()

		if(world.time >= next_mend && world.time >= recover_after && !owner.nervous_system_failure() && owner.stat == CONSCIOUS && owner.warp_power && !suppressed && get_rank(PSI_BIOMANCY) >= PSI_RANK_IOTA)
			next_mend = world.time + 5 SECONDS
			attempt_regeneration()

	var/next_aura_size = 1 + 0.25 * (rating - PSI_RANK_IOTA)
	var/next_aura_alpha = aura_opacity()

	if(next_aura_alpha != last_aura_alpha || next_aura_size != last_aura_size || aura_color != last_aura_color)
		last_aura_size =  next_aura_size
		last_aura_alpha = next_aura_alpha
		last_aura_color = aura_color
		animate(
			get_aura_image(),
			alpha = next_aura_alpha,
			transform = matrix().Update(scale_x = next_aura_size, scale_y = next_aura_size),
			color = aura_color,
			time = 3
		)

	if(update_hud)
		ui.update_icon()

/datum/psi_complexus/proc/attempt_regeneration()

	var/use_rank = get_rank(PSI_BIOMANCY)
	if(use_rank < PSI_RANK_IOTA)
		return
	var/static/list/healing = list(1, 2, 3, 3, 4, 5, 6, 8, 10)
	var/static/list/chances = list(5, 8, 10, 15, 20, 50, 75, 95, 100)
	var/heal_rate = healing[use_rank - PSI_RANK_IOTA + 1]
	var/mend_prob = chances[use_rank - PSI_RANK_IOTA + 1]
	var/heal_internal = use_rank >= PSI_RANK_ZETA
	var/heal_general = use_rank >= PSI_RANK_GAMMA

	if(owner.warp_power < power_cost(heal_rate))
		return // Don't backblast from trying to heal ourselves thanks.

	if(ishuman(owner))

		var/mob/living/carbon/human/H = owner

		// Fix some pain.
		if(heal_rate > 0)
			H.shock_stage = max(0, H.shock_stage - max(1, round(heal_rate/2)))

		// Mend internal damage.
		if(prob(mend_prob))

			// Fix our heart if we're paramount.
			if(heal_general && H.is_asystole() && H.should_have_organ(BP_HEART) && spend_power(heal_rate))
				H.resuscitate()
				return

			// Heal organ damage.
			if(heal_internal)
				for(var/obj/item/organ/I in H.internal_organs)

					if(BP_IS_ROBOTIC(I) || BP_IS_CRYSTAL(I))
						continue

					if(I.damage > 0 && spend_power(heal_rate))
						I.damage = max(I.damage - heal_rate, 0)
						if(prob(50))
							to_chat(H, SPAN_NOTICE("Your innards itch as your biomantic abilities mend your [I.name]."))
						return

			if(use_rank >= PSI_RANK_DELTA)
				var/obj/item/organ/external/head/D = H.organs_by_name[BP_HEAD]
				if(D && (D.status & ORGAN_DISFIGURED) && spend_power(heal_rate))
					to_chat(H, SPAN_NOTICE("Your face itches as your biomantic abilities mend your disfigurement."))
					D.status &= ~ORGAN_DISFIGURED
					return

			// Heal broken bones.
			if(length(H.bad_external_organs))
				for(var/obj/item/organ/external/E in H.bad_external_organs)

					if(BP_IS_ROBOTIC(E))
						continue

					if(heal_internal && (E.status & ORGAN_BROKEN) && E.damage < (E.min_broken_damage * config.organ_health_multiplier)) // So we don't mend and autobreak.
						if(spend_power(heal_rate))
							if(E.mend_fracture())
								to_chat(H, SPAN_NOTICE("Your biomantic abilities coax together the shattered bones in your [E.name]."))
							return

					if((E.status & ORGAN_ARTERY_CUT) && spend_power(heal_rate))
						to_chat(H, SPAN_NOTICE("Your biomantic abilities mend the torn artery in your [E.name], stemming the worst of the bleeding."))
						E.status &= ~ORGAN_ARTERY_CUT
						return

					if((E.status & ORGAN_TENDON_CUT) && spend_power(heal_rate))
						to_chat(H, SPAN_NOTICE("Your biomantic abilities repair the severed tendon in your [E.name]."))
						E.status &= ~ORGAN_TENDON_CUT
						return TRUE

					for(var/datum/wound/W in E.wounds)

						if(W.bleeding() && spend_power(heal_rate))
							to_chat(H, SPAN_NOTICE("Your biomantic abilities knit together severed veins, stemming the bleeding from \a [W.desc] on your [E.name]."))
							W.bleed_timer = 0
							W.clamped = TRUE
							E.status &= ~ORGAN_BLEEDING
							return

	// Heal radiation, cloneloss and poisoning.
	if(use_rank >= PSI_RANK_DELTA)

		if(owner.radiation && spend_power(heal_rate))
			if(prob(50))
				to_chat(owner, SPAN_NOTICE("Your biomantic abilities repair some of the radiation damage to your body."))
			owner.radiation = max(0, owner.radiation - heal_rate)
			return

		if(owner.getCloneLoss() && spend_power(heal_rate))
			if(prob(50))
				to_chat(owner, SPAN_NOTICE("Your biomantic abilities stitch together some of your mangled DNA."))
			owner.adjustCloneLoss(-heal_rate)
			return

	// Heal everything left.
	if(heal_general && prob(mend_prob) && (owner.getBruteLoss() || owner.getFireLoss() || owner.getOxyLoss()) && spend_power(heal_rate))
		if(owner.getOxyLoss())
			owner.adjustOxyLoss(-heal_rate)
		else if(owner.getBruteLoss() >= owner.getFireLoss())
			owner.adjustBruteLoss(-heal_rate)
		else
			owner.adjustFireLoss(-heal_rate)
		if(prob(50))
			to_chat(owner, SPAN_NOTICE("Your skin crawls as your biomantic abilities heal your body."))
