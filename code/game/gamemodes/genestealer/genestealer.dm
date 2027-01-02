var/global/list/possible_genestealer_IDs = list("Alpha","Beta","Gamma","Delta","Epsilon","Zeta","Eta","Theta","Iota","Kappa","Lambda","Mu","Nu","Xi","Omicron","Pi","Rho","Sigma","Tau","Upsilon","Phi","Chi","Psi","Omega")

/datum/genestealer
	var/chem_charges = 20
	var/chem_recharge_rate = 0.5
	var/chem_storage = 45
	var/has_named_self = FALSE
	var/geneticpoints = 0
	var/purestrain_initialized = FALSE
	var/adaptation
	var/pending_adaptation
	var/purestrain_eligible = FALSE
	var/scan_positive = FALSE
	var/list/infected_hosts = list()
	var/next_conversion = 0
	var/next_announcement = 0
	var/purchasedpowers = list()
	var/next_hypnotic_gaze = 0
	var/mob/stealth_body
	var/stealth_hidden = FALSE
	var/stealth_ready_at = 0
	var/mob/active_body
	var/adapting_until
	var/regeneration_id = 0
	var/regeneration_ticks = 0
	var/next_message = 0
	var/maturation_handle = 0
	var/maturation_damage = 0

/datum/genestealer/New()
	..()
	purestrain_eligible = prob(50)
	scan_positive = prob(20)

/datum/genestealer/Destroy()
	stop_body_effects()
	purchasedpowers = null
	infected_hosts.Cut()
	return ..()

/datum/genestealer/proc/stop_body_effects()
	cancel_maturation()
	if(active_body)
		GLOB.death_event.unregister(active_body, src, PROC_REF(stop_body_effects))
		GLOB.destroyed_event.unregister(active_body, src, PROC_REF(stop_body_effects))
		active_body = null
	stop_stealth()
	regeneration_id++
	regeneration_ticks = 0

/datum/genestealer/proc/regenerate(purestrain)
	if(stealth_body)
		update_stealth()
	chem_charges = clamp(chem_charges + (purestrain ? chem_recharge_rate : 0.25), 0, chem_storage)

/mob/proc/make_genestealer(assign_faction = TRUE)
	if(!mind?.genestealer || !ishuman(src) || mind.current != src)
		return FALSE
	var/datum/genestealer/G = mind.genestealer
	if(!has_genestealer_powers())
		remove_genestealer_powers()
		return FALSE
	if(G.active_body != src)
		if(G.active_body)
			G.stop_body_effects()
		if(assign_faction && faction != GLOB.genestealers.faction)
			last_faction = faction
			faction = GLOB.genestealers.faction
		G.active_body = src
		var/datum/hud/human/display = hud_used
		if(istype(display))
			display.refresh_xenos_hud(TRUE)
		GLOB.death_event.register(src, G, TYPE_PROC_REF(/datum/genestealer, stop_body_effects))
		GLOB.destroyed_event.register(src, G, TYPE_PROC_REF(/datum/genestealer, stop_body_effects))
	refresh_brood_verbs()
	if(!is_purestrain())
		return TRUE
	if(!G.purestrain_initialized)
		G.purestrain_initialized = TRUE
		G.geneticpoints += 2
		G.chem_charges = G.chem_storage
	languages = list()
	species_language = LANGUAGE_GENESTEALER
	add_language(LANGUAGE_GENESTEALER)
	var/mob/living/carbon/human/H = src
	H.set_default_language(all_languages[LANGUAGE_GENESTEALER])
	genestealer_update_speed()
	genestealer_update_carapace()
	return TRUE

/mob/proc/refresh_brood_verbs()
	var/datum/genestealer/G = mind.genestealer
	clear_brood_verbs()
	if(can_evolve_hybrid())
		verbs |= /mob/proc/genestealer_evolve_hybrid
	if(!length(powerinstances))
		for(var/P in powers)
			powerinstances += new P()
	if(is_purestrain())
		verbs += /datum/genestealer/proc/EvolutionMenu
		if(can_evolve_patriarch())
			verbs |= /mob/proc/genestealer_evolve_patriarch
		if(is_patriarch() && !GLOB.genestealers.patriarch_dead)
			verbs |= /mob/proc/genestealer_announce
		if(!G.has_named_self)
			verbs += /mob/proc/genestealer_name_self
	for(var/datum/power/genestealer/P in powerinstances)
		if(!P.isVerb)
			continue
		if(is_purestrain())
			if(P.purestrain_base || (P.purestrain_upgrade && (P in G.purchasedpowers)))
				verbs |= P.verbpath
		else if(P.hybrid_power)
			verbs |= P.verbpath

/mob/proc/leave_brood_body()
	remove_genestealer_powers()
	if(faction == GLOB.genestealers.faction && !is_purestrain())
		faction = last_faction || MOB_FACTION_NEUTRAL

/mob/proc/remove_genestealer_powers()
	if(!mind?.genestealer)
		return
	genestealer_update_speed(FALSE)
	genestealer_update_carapace(FALSE)
	mind.genestealer.stop_body_effects()
	var/datum/hud/human/display = hud_used
	if(istype(display))
		display.refresh_xenos_hud(FALSE)
	clear_brood_verbs()

/mob/proc/clear_brood_verbs()
	verbs -= /datum/genestealer/proc/EvolutionMenu
	verbs -= /mob/proc/genestealer_name_self
	verbs -= /mob/proc/genestealer_evolve_patriarch
	verbs -= /mob/proc/genestealer_evolve_hybrid
	verbs -= /mob/proc/genestealer_announce
	for(var/datum/power/genestealer/P in powerinstances)
		if(P.isVerb)
			verbs -= P.verbpath

/mob/proc/genestealer_power(required_chems = 0, max_stat = CONSCIOUS)
	if(!has_genestealer_powers())
		return
	var/datum/genestealer/G = mind.genestealer
	if(stat > max_stat || G.maturation_handle)
		to_chat(src, SPAN_WARNING("We are incapacitated."))
		return
	if(G.chem_charges < required_chems)
		to_chat(src, SPAN_WARNING("We require at least [required_chems] units of chemicals."))
		return
	return G

/datum/genestealer/proc/show_reserves(mob/living/carbon/human/H)
	if(H.has_genestealer_powers())
		var/rate = H.is_purestrain() ? chem_recharge_rate : 0.25
		stat("Brood reserves:", "[round(chem_charges, 0.01)]/[chem_storage] (+[round(rate * (1 MINUTE) / SSmobs.wait, 0.1)]/min)")
	else
		stat("Genestealer gland:", H.internal_organs_by_name[BP_GENESTEALER_GLAND] ? "Nonfunctional" : "Absent")
	if(next_conversion > world.time)
		stat("Conversion cooldown:", "[ceil((next_conversion - world.time) / 10)]s")
	if(regeneration_ticks)
		stat("Regeneration:", "[regeneration_ticks * 10]s[H.InStasis() ? " (paused)" : ""]")
	if(H.is_purestrain())
		stat("Hosts converted:", length(infected_hosts))
		stat("Evolution points:", geneticpoints)
		stat("Adaptation:", adaptation || "None")
		if(pending_adaptation)
			stat("Adapting:", "[pending_adaptation] ([max(0, ceil((adapting_until - world.time) / 10))]s)")
	else
		stat("Purestrain potential:", purestrain_eligible ? "Eligible" : "Ineligible")
