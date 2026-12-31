/datum/psi_complexus
	var/selected_mode = PSI_UNFETTERED

/datum/psi_complexus/proc/casting_mode()
	return base_grade >= PSI_RANK_DELTA ? selected_mode : PSI_UNFETTERED

/datum/psi_complexus/proc/select_mode(mode)
	if(base_grade < PSI_RANK_DELTA || !(mode in list(PSI_FETTERED, PSI_UNFETTERED, PSI_PUSH)))
		return FALSE
	owner.RemoveClickHandler(/datum/click_handler/psi_target)
	if(mode != selected_mode)
		stop_listening()
	selected_mode = mode
	refresh_rune_mark()
	rebuild_power_cache = TRUE
	ui?.rebuild()
	return TRUE

/datum/psi_complexus/proc/unlock_grade(faculty)
	var/grade = unprojected_grade(faculty) - (projection ? 3 : 0)
	return min(grade, learning_grades[faculty] || grade)

/datum/psi_complexus/proc/discipline_strength(faculty)
	var/learned = learning_grades[faculty]
	if(learned && learned < rating)
		return floor((rating + learned) / 2)
	return rating

/datum/psi_complexus/proc/unprojected_grade(faculty)
	var/strength = discipline_strength(faculty)
	switch(casting_mode())
		if(PSI_FETTERED)
			return strength - 1
		if(PSI_UNFETTERED)
			return strength
	if(rating == PSI_RANK_ALPHA && base_grade < PSI_RANK_ALPHA && (boost_grade >= PSI_RANK_ALPHA || istype(owner.mind?.chaos_oath, /datum/chaos_oath/tzeentch)))
		return min(PSI_RANK_ALPHA, strength + 1)
	return min(PSI_RANK_MAX, strength + 1)

/datum/psi_complexus/proc/cast_grade(faculty, minimum = PSI_RANK_IOTA)
	. = amplified_grade(faculty)
	if(. > minimum && owner?.blank_pressure())
		. = max(minimum, . - 4)

/datum/psi_complexus/proc/amplified_grade(faculty)
	var/actual = unprojected_grade(faculty)
	. = actual - (projection ? 3 : 0)
	if(. < PSI_RANK_IOTA || actual >= PSI_RANK_ALPHA || !ishuman(owner))
		return
	var/mob/living/carbon/human/H = owner
	var/obj/item/clothing/head/helmet/space/psi_amp/helm = H.head
	var/limit = istype(helm) ? helm.amplification_limit : 0
	if(faculty == PSI_NURGLE)
		if(istype(H.get_active_hand(), /obj/item/material/twohanded/ritual_staff/plague) || istype(H.get_inactive_hand(), /obj/item/material/twohanded/ritual_staff/plague))
			limit = PSI_RANK_ALPHA
	// Equipment affects output only. Multiple sources cannot compound.
	if(actual < limit)
		.++

/datum/psi_complexus/proc/push_warning()
	return "Each spell above your usual grade costs 30 blood and 10 brute damage. You lose 2 Strength and movement takes 20% longer for 90 seconds. Casting another such spell resets the timer."

/datum/psi_complexus/proc/casting_controls()
	var/list/controls = list("<b>Casting</b> ")
	for(var/mode in list(PSI_FETTERED, PSI_UNFETTERED, PSI_PUSH))
		if(mode == casting_mode())
			controls += "<b>[mode]</b> "
		else if(base_grade >= PSI_RANK_DELTA)
			controls += "<a href='?src=\ref[ui];mode=[mode]'>[mode]</a> "
	controls += "<br>Learning Grade determines which spells you know. Cast them to gain one point per Power spent. Strength starts halfway between your grade and your Learning Grade, rounded down.<br>"
	if(base_grade >= PSI_RANK_DELTA)
		controls += "Fettered lowers access and strength by one grade and adds no Perils. Push raises strength by one grade up to Alpha Plus, shortens reuse by 25% and doubles Perils. Your Learning Grade still limits which spells you can cast. [push_warning()]<br>"
	else
		controls += "Permanent Delta unlocks casting control.<br>"
	if(ishuman(owner))
		var/mob/living/carbon/human/H = owner
		controls += "Perils [H.perils]/[PSI_PERILS_MAX] (stage [H.perils_stage()]). Stages begin at 6, 25, 55 and [PSI_PERILS_MAX].<br>"
	return jointext(controls, "")

/singleton/psionic_power/proc/reuse_delay(datum/psi_complexus/psi)
	return psi.casting_mode() == PSI_PUSH ? ceil(recharge * 0.75) : recharge

/singleton/psionic_power/proc/perils_gain(datum/psi_complexus/psi, price = cost)
	var/mode = psi.casting_mode()
	if(mode == PSI_FETTERED)
		return 0
	var/gain = price <= 15 ? 1 : 1 + ceil(price / 25)
	if(mode == PSI_PUSH)
		return gain * 2
	var/mob/living/carbon/human/H = psi.owner
	return istype(H) ? round(gain * H.physiology_multiplier("unfettered_perils"), 0.01) : gain

/mob/living/carbon/human/proc/perils_stage()
	if(perils >= PSI_PERILS_MAX)
		return 4
	if(perils >= 55)
		return 3
	if(perils >= 25)
		return 2
	return perils >= 6 ? 1 : 0

/mob/living/carbon/human/proc/add_perils(amount)
	if(amount <= 0 || perils >= PSI_PERILS_MAX)
		return
	var/previous = perils_stage()
	perils = min(PSI_PERILS_MAX, round(perils + amount, 0.01))
	var/current = perils_stage()
	for(var/stage = previous + 1 to current)
		to_chat(src, SPAN_WARNING("Perils of the Warp have reached stage [stage]."))
		switch(stage)
			if(1, 2)
				if(stage == 2)
					update_sanity_limit(get_scaled_skill(SKILL_WILLPOWER))
					to_chat(src, SPAN_WARNING("Your maximum sanity falls to [max_sanity]."))
					if(prob(30))
						warp_chill()
				if(prob(15))
					adjust_sanity(min(0, rand(55, 75) - sanity))
					to_chat(src, SPAN_WARNING(pick("For an instant, your shadow falls the wrong way.", "A whisper repeats your last thought.", "A second heartbeat sounds in your ears.")))
			if(3, 4)
				GLOB.borers.try_perils_possession(src, stage)

/mob/living/carbon/human/proc/warp_chill()
	var/turf/simulated/T = get_turf(src)
	if(!istype(T))
		return
	// ZAS shares a mixture across the zone. Limit the heat taken from open decks.
	var/datum/gas_mixture/air = T.return_air()
	if(!air?.total_moles || air.temperature <= T0C - 10)
		return
	var/drop = 35 * min(1, 50 / max(1, air.group_multiplier))
	air.add_thermal_energy(air.get_thermal_energy_change(max(T0C - 10, air.temperature - drop)))
	visible_message(SPAN_WARNING("The air suddenly turns bitterly cold."))
	return TRUE
