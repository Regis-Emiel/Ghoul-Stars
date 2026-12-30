/datum/unit_test/genestealer_hybrid
	name = "Genestealer - Hybrid gland, transfer and evolution"

/datum/unit_test/genestealer_hybrid/start_test()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	H.rest = new /obj/screen()
	var/datum/mind/M = new("broodtest")
	M.current = H
	H.mind = M
	var/disconnected = !GLOB.genestealers.assign_hybrid(M) && !M.genestealer && !H.working_brood_gland()
	GLOB.genestealers.converting_hosts |= M
	GLOB.genestealers.update_antag_mob(M, TRUE)
	GLOB.genestealers.converting_hosts -= M
	var/datum/genestealer/G = M.genestealer
	var/scan = H.hybrid_scan_positive
	var/eligible = G.purestrain_eligible
	var/initialized = H.has_genestealer_powers() && H.genestealer_scan_result(TRUE) && !isnull(scan) && scan == G.scan_positive
	var/obj/item/organ/internal/gland = H.internal_organs_by_name[BP_GENESTEALER_GLAND]
	gland.removed(null, FALSE)
	H.make_genestealer()
	var/excised = !H.has_genestealer_powers() && !H.internal_organs_by_name[BP_GENESTEALER_GLAND] && !G.active_body
	gland.status &= ~ORGAN_CUT_AWAY
	gland.replaced(H, H.get_organ(BP_GROIN))
	var/restored = H.has_genestealer_powers() && G.active_body == H && H.hybrid_scan_positive == scan && G.purestrain_eligible == eligible

	var/mob/living/carbon/human/other = new(null, SPECIES_HUMAN)
	other.rest = new /obj/screen()
	H.faction = GLOB.genestealers.faction
	H.last_faction = "home"
	other.faction = "visitor"
	other.last_faction = "prior"
	M.transfer_to(other)
	var/transfer = !H.has_genestealer_powers() && !other.has_genestealer_powers() && !other.working_brood_gland() && !G.active_body
	transfer = transfer && H.faction == "home" && other.faction == "visitor" && other.last_faction == "prior"
	M.transfer_to(H)
	transfer = transfer && H.faction == GLOB.genestealers.faction && H.last_faction == "home" && other.faction == "visitor"
	transfer = transfer && H.has_genestealer_powers() && G.active_body == H && H.hybrid_scan_positive == scan

	G.purestrain_eligible = FALSE
	var/rejected = !H.evolve_into_purestrain() && H.can_evolve_hybrid()
	G.purestrain_eligible = TRUE
	M.created_purestrain_as_hybrid = TRUE
	M.assigned_job = SSjobs.get_by_path(/datum/job/guard_captain)
	var/trait_type = /singleton/trait/general/pain_tolerance
	H.GrantTrait(trait_type, TRAIT_LEVEL_MINOR, M.assigned_job.type)
	H.GrantTrait(trait_type, TRAIT_LEVEL_MINOR, "independent")
	var/evolved = !H.can_evolve_hybrid() && H.evolve_into_purestrain() && H.is_purestrain() && H.mind == M && !M.assigned_job && M.created_purestrain_as_hybrid
	H.make_genestealer()
	evolved = evolved && length(H.trait_sources[trait_type]) == 1 && H.trait_sources[trait_type]["independent"]
	evolved = evolved && G.geneticpoints == 2 && G.chem_charges == 45 && istype(H.skillset, /datum/skillset/genestealer)
	var/power = "[/datum/power/genestealer/EngorgedGlands]"
	var/purchase = !G.purchasePower(M, "invalid") && G.purchasePower(M, power) && !G.purchasePower(M, power) && G.geneticpoints == 1 && G.chem_storage == 55
	G.maturation_handle = sequential_id("/proc/do_after")
	var/obj/item/organ/internal/heart = H.internal_organs_by_name[BP_HEART]
	heart.take_internal_damage(4, TRUE, TRUE)
	var/interrupted = !!G.maturation_handle
	heart.take_internal_damage(1, TRUE, TRUE)
	interrupted = interrupted && !G.maturation_handle && G.chem_charges == 45 && !G.next_conversion
	var/regen = H.next_genestealer_regen > world.time
	H.handle_purestrain_regeneration()
	regen = regen && heart.damage == 5
	H.next_genestealer_regen = 0
	H.handle_purestrain_regeneration()
	regen = regen && heart.damage == 4.5
	G.regeneration_ticks = 1
	var/old_id = G.regeneration_id
	H.genestealer_stealth()
	GLOB.death_event.raise_event(H)
	G.heal_tick(H, old_id, 0.75, 4)
	regen = regen && !G.active_body && !G.stealth_body && !G.regeneration_ticks && heart.damage == 4.5
	H.remove_genestealer_powers()
	QDEL_NULL(M.genestealer)
	qdel(other)
	qdel(H)
	qdel(M)
	if(disconnected && initialized && excised && restored && transfer && rejected && evolved && purchase && interrupted && regen)
		pass("Hybrid and Purestrain powers verified.")
	else
		fail("Disconnected [disconnected], initialized [initialized], excised [excised], restored [restored], transfer [transfer], rejected [rejected], evolved [evolved], purchase [purchase], interruption [interrupted], regeneration [regen].")

/datum/unit_test/genestealer_interruption
	name = "Genestealer - interrupt the correct timed action"
	async = TRUE
	var/mob/living/carbon/human/body
	var/mob/living/carbon/human/initiator
	var/result
	var/started
	var/handle_cleared

/datum/unit_test/genestealer_interruption/proc/start_hold(handle)
	set waitfor = FALSE
	result = do_after_detailed(initiator, 10 SECONDS, body, DO_BOTH_UNIQUE_ACT, user_handle = handle)

/datum/unit_test/genestealer_interruption/start_test()
	body = new(null, SPECIES_HUMAN)
	initiator = new(null, SPECIES_HUMAN)
	body.mind = new /datum/mind
	body.mind.current = body
	var/datum/genestealer/G = new
	body.mind.genestealer = G
	G.active_body = body
	G.maturation_handle = sequential_id("/proc/do_after")
	start_hold(G.maturation_handle)
	started = body.do_unique_target_user == initiator && initiator.do_unique_user_handle == G.maturation_handle
	body.brood_damage(5)
	handle_cleared = !initiator.do_unique_user_handle && !G.maturation_handle
	return TRUE

/datum/unit_test/genestealer_interruption/check_result()
	if(isnull(result))
		return FALSE
	var/released = result == DO_USER_UNIQUE_ACT && !body.do_unique_target_user
	var/datum/genestealer/G = body.mind.genestealer
	G.maturation_handle = sequential_id("/proc/do_after")
	body.do_unique_target_user = initiator
	var/new_handle = sequential_id("/proc/do_after")
	initiator.do_unique_user_handle = new_handle
	G.cancel_maturation()
	var/preserved = initiator.do_unique_user_handle == new_handle
	body.do_unique_target_user = null
	QDEL_NULL(body.mind.genestealer)
	QDEL_NULL(body.mind)
	qdel(initiator)
	qdel(body)
	if(started && handle_cleared && released && preserved)
		pass("Only the hold was interrupted.")
	else
		fail("Started [started], cancelled [handle_cleared], released [released], preserved [preserved].")
	return TRUE

/datum/unit_test/genestealer_recruitment
	name = "Genestealer - replacement volunteer deadline"

/datum/unit_test/genestealer_recruitment/start_test()
	var/datum/purestrain_recruitment/poll = new
	var/duration = poll.time_left() == 30 SECONDS
	poll.deadline = world.time
	var/expired = !poll.time_left()
	poll.deadline--
	expired = expired && !poll.time_left()
	qdel(poll)
	if(duration && expired)
		pass("Volunteer window closed at 30 seconds.")
	else
		fail("Duration [duration], expired [expired].")
	return TRUE

/datum/unit_test/genestealer_conversions
	name = "Genestealer - unique hosts and carapace"

/datum/unit_test/genestealer_conversions/start_test()
	var/datum/genestealer/G = new
	var/datum/mind/host = new
	G.chem_charges = 45
	var/first = G.commit_conversion(host) && G.geneticpoints == 1 && G.chem_charges == 5 && G.next_conversion == world.time + 60 SECONDS
	G.chem_charges = 45
	var/repeat_host = !G.commit_conversion(host) && G.geneticpoints == 1 && length(G.infected_hosts) == 1
	G.chem_charges = 45
	G.commit_conversion()
	var/no_host = G.geneticpoints == 1 && length(G.infected_hosts) == 1 && G.chem_charges == 5
	var/obj/item/projectile/bullet/bpistol/bolt = new
	var/obj/item/projectile/bullet/rifle/sniper/stub = new
	bolt.damage *= 0.5
	var/profiles = bolt.heavy_against_carapace() && !stub.heavy_against_carapace()
	var/mob/living/carbon/human/H = new(null, SPECIES_PURESTRAIN)
	H.rest = new /obj/screen()
	var/datum/mind/M = new("broodleader")
	M.current = H
	M.genestealer = G
	H.mind = M
	var/datum/mind/second = new
	var/datum/mind/third = new
	G.infected_hosts += second
	var/threshold = !H.can_evolve_patriarch()
	G.infected_hosts += third
	var/datum/antagonist/genestealer/brood = GLOB.genestealers
	var/previous_key = brood.patriarch_key
	var/previous_claim = brood.patriarch_created
	brood.patriarch_created = FALSE
	var/claimed = brood.claim_patriarch(H)
	var/unique = !brood.claim_patriarch(H)
	brood.patriarch_created = previous_claim
	brood.patriarch_key = previous_key
	M.genestealer = null
	qdel(H)
	qdel(M)
	qdel(second)
	qdel(third)
	qdel(bolt)
	qdel(stub)
	qdel(host)
	qdel(G)
	if(first && repeat_host && no_host && profiles && threshold && claimed && unique)
		pass("No duplicate conversions or Patriarchs.")
	else
		fail("First [first], repeat [repeat_host], no host [no_host], profiles [profiles], threshold [threshold], claimed [claimed], unique [unique].")
