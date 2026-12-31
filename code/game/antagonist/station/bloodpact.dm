GLOBAL_DATUM_INIT(bloodpact, /datum/antagonist/bloodpact, new)

/datum/antagonist/bloodpact
	id = MODE_BLOODPACT
	role_text = "Bloodpact"
	role_text_plural = "Bloodpact"
	feedback_tag = "bloodpact"
	flags = ANTAG_RANDOM_EXCEPTED
	antaghud_indicator = null
	skill_setter = null
	faction = "Chaos"
	welcome_text = "The Blood Pact holds a captured Imperial colony. Its garrison answers to the Magir."

/mob/living/carbon/human/proc/can_take_chaos_oath()
	return mind && mind.current == src && !isSynthetic() && !mind.chaos_oath && !mind.has_conversion_conflict()

/datum/antagonist/bloodpact/proc/induct(mob/living/carbon/human/H, message)
	if(!istype(H) || !H.can_take_chaos_oath())
		return FALSE
	if(!add_antagonist_mind(H.mind, FALSE, role_text, message, TRUE))
		return FALSE
	H.last_faction = H.faction
	H.faction = faction
	return TRUE

/datum/antagonist/bloodpact/add_antagonist_mind(datum/mind/player, ignore_role, nonstandard_role_type, nonstandard_role_msg, converted = FALSE)
	var/magir = istype(player?.assigned_job, /datum/job/submap/bloodpactmagir)
	if(player?.chaos_oath)
		return FALSE
	if(!converted && !magir && !istype(player?.assigned_job, /datum/job/submap/bloodpactsoldier))
		return FALSE
	. = ..(player, ignore_role, nonstandard_role_type, nonstandard_role_msg)
	if(.)
		var/datum/blood_oath/oath = new
		player.chaos_oath = oath
		oath.patron = src
		oath.starting_cultist = !converted
		oath.favour = converted ? 0 : (magir ? 40 : 15)
		if(!converted && istype(player.assigned_job, /datum/job/submap/bloodpactsoldier/heretek))
			oath.favour = 5
		if(isliving(player.current))
			oath.apply_favour(player.current)

/singleton/trait/bloodpact
	name = "Bloodpact"
	description = "Bloodpact conditioning reduces injuries, pain, incapacitation and hunger, and improves movement and grappling."
	levels = list(TRAIT_LEVEL_MINOR, TRAIT_LEVEL_MODERATE, TRAIT_LEVEL_MAJOR)

/singleton/trait/bloodpact/New()
	..()
	modifiers_by_level = list(
		"[TRAIT_LEVEL_MINOR]" = list("brute" = 0.95, "burn" = 0.95, "pain" = 0.90, "stun" = 0.85, "weaken" = 0.85,
			"movement" = 0.95, "hunger" = 0.75, "strength" = 1.03, "resistance" = 1.05),
		"[TRAIT_LEVEL_MODERATE]" = list("brute" = 0.93, "burn" = 0.93, "pain" = 0.85, "stun" = 0.80, "weaken" = 0.80,
			"movement" = 0.93, "hunger" = 0.75, "strength" = 1.04, "resistance" = 1.07),
		"[TRAIT_LEVEL_MAJOR]" = list("brute" = 0.95, "burn" = 0.95, "pain" = 0.90, "stun" = 0.75, "weaken" = 0.75,
			"movement" = 0.90, "hunger" = 0.75, "strength" = 1.06, "resistance" = 1.10)
	)

// Membership requires an explicit induction.
GLOBAL_DATUM_INIT(tzeentch_cult, /datum/antagonist/chaos_follower/tzeentch, new)
GLOBAL_DATUM_INIT(nurgle_cult, /datum/antagonist/chaos_follower/nurgle, new)
GLOBAL_DATUM_INIT(slaanesh_cult, /datum/antagonist/chaos_follower/slaanesh, new)

/datum/antagonist/chaos_follower
	flags = ANTAG_RANDOM_EXCEPTED
	antaghud_indicator = null
	skill_setter = null
	faction_verb = /mob/living/carbon/human/proc/chaos_rites
	var/oath_type

/datum/antagonist/chaos_follower/tzeentch
	id = MODE_TZEENTCH
	role_text = "Follower of Tzeentch"
	role_text_plural = "Followers of Tzeentch"
	faction = "Tzeentch"
	oath_type = /datum/chaos_oath/tzeentch

/datum/antagonist/chaos_follower/nurgle
	id = MODE_NURGLE
	role_text = "Follower of Nurgle"
	role_text_plural = "Followers of Nurgle"
	faction = "Nurgle"
	oath_type = /datum/chaos_oath/nurgle

/datum/antagonist/chaos_follower/slaanesh
	id = "slaanesh"
	role_text = "Follower of Slaanesh"
	role_text_plural = "Followers of Slaanesh"
	faction = "Slaanesh"
	oath_type = /datum/chaos_oath/slaanesh

/datum/antagonist/chaos_follower/add_antagonist_mind(datum/mind/player, ignore_role, nonstandard_role_type, nonstandard_role_msg, converted = FALSE)
	if(!converted || !oath_type || !player || player.chaos_oath)
		return FALSE
	return ..(player, ignore_role, nonstandard_role_type, nonstandard_role_msg)

/datum/antagonist/chaos_follower/proc/induct(mob/living/carbon/human/H, starting_favour = 0, message = "You have sworn the Oath of Blood.", starting_cultist = FALSE)
	if(!istype(H) || !H.can_take_chaos_oath())
		return FALSE
	if(!add_antagonist_mind(H.mind, FALSE, role_text, message, TRUE))
		return FALSE
	return grant_oath(H, starting_favour, starting_cultist)

/datum/antagonist/chaos_follower/proc/grant_oath(mob/living/carbon/human/H, starting_favour = 0, starting_cultist = FALSE)
	if(!oath_type || !istype(H) || !H.mind || H.mind.current != H || H.mind.chaos_oath || H.isSynthetic())
		return FALSE
	H.mind.chaos_oath = new oath_type
	H.mind.chaos_oath.patron = src
	H.mind.chaos_oath.favour = starting_favour
	H.mind.chaos_oath.starting_cultist = starting_cultist
	H.mind.chaos_oath.apply_favour(H)
	H.last_faction = H.faction
	H.faction = faction
	return TRUE

/datum/antagonist/chaos_follower/remove_antagonist(datum/mind/player, show_message, implanted)
	if(istype(player) && istype(player.chaos_oath, oath_type))
		player.leave_chaos_body()
		player.chaos_oath = null
	return ..()
