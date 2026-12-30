GLOBAL_DATUM_INIT(genestealers, /datum/antagonist/genestealer, new)

/datum/antagonist/genestealer
	id = MODE_GENESTEALER
	role_text = "Genestealer"
	role_text_plural = "Genestealers"
	feedback_tag = "genestealer_objective"
	blacklisted_jobs = list(/datum/job/ai, /datum/job/cyborg)
	restricted_jobs = list(/datum/job/enforcer, /datum/job/enforcer_sergeant, /datum/job/guardsman, /datum/job/rogue_trader, /datum/job/guard_captain)
	welcome_text = "The Communicate ability carries speech through the Broodmind."
	antag_text = "The Genestealer tab lists your abilities."
	flags = ANTAG_SUSPICIOUS | ANTAG_RANDOM_EXCEPTED
	antaghud_indicator = "hudchangeling"
	skill_setter = null

	faction = "tyranids"
	var/list/converting_hosts = list()
	var/patriarch_created = FALSE
	var/patriarch_key
	var/patriarch_dead = FALSE

/datum/antagonist/genestealer/proc/can_ascend(mob/body)
	return !patriarch_created && body?.is_purestrain() && !body.is_patriarch() && body.stat != DEAD && body.mind?.current == body && length(body.mind.genestealer?.infected_hosts) >= 3

/datum/antagonist/genestealer/proc/claim_patriarch(mob/body)
	if(!can_ascend(body))
		return FALSE
	patriarch_created = TRUE
	patriarch_key = body.mind.key
	log_admin("Genestealer: [key_name(body)] claimed the Patriarch slot.")
	return TRUE

/datum/antagonist/genestealer/get_welcome_text(mob/recipient)
	var/intro = recipient?.is_purestrain() ? "You are a Purestrain Genestealer." : "You are linked to the Broodmind."
	return "[intro] [welcome_text]"

/datum/antagonist/genestealer/get_special_objective_text(datum/mind/player)
	var/datum/genestealer/G = player.genestealer
	if(!G)
		return
	if(player.current?.is_purestrain())
		return "<br><b>[player.current.is_patriarch() ? "Patriarch" : "Purestrain"]:</b> [html_encode(player.current?.real_name || player.name)]<br><b>Hosts converted:</b> [length(G.infected_hosts)]"
	return "<br><b>Hybrid / Brood Brother:</b> [html_encode(player.current?.real_name || player.name)]<br><b>Purestrain potential:</b> [G.purestrain_eligible ? "Eligible" : "Ineligible"]"

/datum/antagonist/genestealer/update_antag_mob(datum/mind/player)
	..()
	if(!player.genestealer)
		player.genestealer = new
	if(player in converting_hosts)
		var/mob/living/carbon/human/H = player.current
		H.initialize_hybrid()
	// add_antagonist saves the previous faction after this hook.
	player.current.make_genestealer(assign_faction = FALSE)

/datum/antagonist/genestealer/remove_antagonist(datum/mind/player, show_message, implanted)
	if(!QDELETED(player) && player.current?.is_purestrain())
		return FALSE
	. = ..()
	if(!. || !player)
		return
	log_admin("Genestealer: removed [key_name(player)] from the brood.")
	var/mob/living/carbon/human/H = player.current
	if(istype(H) && H.mind == player)
		H.remove_genestealer_powers()
		if(!H.is_purestrain() && !isnull(H.hybrid_scan_positive))
			H.hybrid_scan_positive = null
			var/obj/item/organ/internal/gland = H.internal_organs_by_name[BP_GENESTEALER_GLAND]
			if(gland)
				qdel(gland)
			H.refresh_hybrid_blood()
	QDEL_NULL(player.genestealer)

// The planner checks candidates before the ticker commits a mode.
/datum/antagonist/genestealer/get_potential_candidates(datum/game_mode/mode, ghosts_only)
	if(!istype(mode, /datum/game_mode/genestealer))
		return list()
	return ..()

/datum/antagonist/genestealer/add_antagonist_mind(datum/mind/player, ignore_role, nonstandard_role_type, nonstandard_role_msg)
	if(!istype(SSticker.mode, /datum/game_mode/genestealer))
		return FALSE
	if(!player?.current?.client || player.current.stat == DEAD || player.current.mind != player)
		return FALSE
	if(!(player in converting_hosts) && !player?.current?.is_purestrain())
		return FALSE
	return ..()

/datum/antagonist/genestealer/can_become_antag(datum/mind/player, ignore_role, converting = FALSE)
	if(!player || (istype(player.assigned_job, /datum/job/submap) && !converting && !(player in converting_hosts)) || !..())
		return FALSE
	if(player in converting_hosts)
		return ishuman(player.current)
	if(ishuman(player.current))
		var/mob/living/carbon/human/H = player.current
		if(H.is_purestrain())
			return TRUE
		if(!istype(H.species, /datum/species/human) || H.isSynthetic() || H.isFBP() || (H.species.species_flags & SPECIES_FLAG_NO_SCAN))
			return FALSE
		return TRUE
	if(isnewplayer(player.current) && player.current.client?.prefs)
		return TRUE
	return FALSE

/datum/antagonist/genestealer/proc/susceptible(mob/living/carbon/human/H)
	if(!istype(H) || !H.client || H.stat == DEAD || !H.mind || H.mind.current != H || H.mind.genestealer || H.mind.has_conversion_conflict() || (H.status_flags & NO_ANTAG))
		return FALSE
	return !H.is_purestrain() && can_become_antag(H.mind, TRUE, TRUE)

// Starting Hybrids keep their job species. Only in-round conversions require a susceptible host.
/datum/antagonist/genestealer/proc/assign_hybrid(datum/mind/player)
	var/mob/living/carbon/human/H = player?.current
	if(!istype(H) || !H.client || H.mind != player || H.stat == DEAD || H.is_purestrain() || player.genestealer || player.has_conversion_conflict() || !H.get_organ(BP_GROIN))
		return FALSE
	// An excised gland must be surgically reattached, even after a mind transfer.
	if((!isnull(H.hybrid_scan_positive) || H.internal_organs_by_name[BP_GENESTEALER_GLAND]) && !H.working_brood_gland())
		return FALSE
	converting_hosts |= player
	. = add_antagonist(player, ignore_role = TRUE, do_not_equip = TRUE, do_not_announce = TRUE, preserve_appearance = TRUE)
	converting_hosts -= player
	if(!.)
		return FALSE
	if(player.current != H || H.mind != player || !H.has_genestealer_powers())
		remove_antagonist(player)
		return FALSE
	log_admin("Genestealer: [key_name(H)] joined the brood as a Hybrid ([player.assigned_role]).")
	return TRUE
