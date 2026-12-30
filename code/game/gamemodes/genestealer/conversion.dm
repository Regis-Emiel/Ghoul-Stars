/datum/genestealer/proc/commit_conversion(datum/mind/host)
	chem_charges -= 40
	next_conversion = world.time + 60 SECONDS
	if(host && !(host in infected_hosts))
		infected_hosts += host
		geneticpoints++
		return TRUE

/mob/proc/ready_for_conversion(datum/genestealer/G)
	if(!G || !client || incapacitated() || genestealer_power(40) != G)
		return FALSE
	if(world.time < G.next_conversion)
		to_chat(src, SPAN_WARNING("We must wait [ceil((G.next_conversion - world.time) / 10)] seconds."))
		return FALSE
	return TRUE

/mob/proc/holds_brood_target(obj/item/grab/grip, mob/living/carbon/human/target, datum/mind/host, version)
	return !QDELETED(target) && target.client && target.stat != DEAD && host && target.mind == host && host.current == target && !QDELETED(grip) && get_active_hand() == grip && grip.valid_action(version, src, target) && grip.can_absorb()

/mob/proc/genestealer_convert_host()
	set category = "Genestealer"
	set name = "Convert Host (40)"
	set desc = "Bind a restrained host to the Broodmind."

	if(!is_purestrain())
		return
	var/datum/genestealer/G = mind?.genestealer
	if(!ready_for_conversion(G))
		return
	var/obj/item/grab/grab = get_active_hand()
	if(!istype(grab) || !grab.can_absorb())
		to_chat(src, SPAN_WARNING("We need a firm grip on a host."))
		return
	var/mob/living/carbon/human/target = grab.affecting
	var/grip_version = grab.revision
	var/datum/mind/target_mind = target?.mind
	if(!GLOB.genestealers.susceptible(target))
		to_chat(src, SPAN_WARNING("We cannot bind this host to the Broodmind."))
		return
	G.reveal(10 SECONDS)
	visible_message(SPAN_WARNING("\The [src] restrains \the [target] and leans close."))
	if(!do_after(src, 10 SECONDS, target, DO_PUBLIC_UNIQUE))
		return
	if(!holds_brood_target(grab, target, target_mind, grip_version) || !ready_for_conversion(G) || !is_purestrain())
		return
	if(!GLOB.genestealers.susceptible(target) || !GLOB.genestealers.assign_hybrid(target_mind))
		return
	log_admin("Genestealer: [key_name(src)] converted [key_name(target)].")
	if(G.commit_conversion(target_mind))
		if(can_evolve_patriarch() && length(G.infected_hosts) == 3)
			verbs |= /mob/proc/genestealer_evolve_patriarch
			to_chat(src, SPAN_NOTICE("We can now evolve into a Patriarch."))
	to_chat(src, SPAN_NOTICE("[target] has joined the Broodmind."))
	to_chat(target, SPAN_NOTICE("You have been bound to the Broodmind."))
	return TRUE

/mob/living/carbon/human/SelfMove(direction)
	if(mind?.genestealer?.maturation_handle)
		return FALSE
	return ..()

/mob/living/carbon/human/canClick()
	if(mind?.genestealer?.maturation_handle)
		return FALSE
	return ..()

/datum/genestealer/proc/cancel_maturation()
	if(!maturation_handle)
		return
	// Leave the target lock and progress bar to do_after's normal cleanup.
	var/mob/initiator = active_body?.do_unique_target_user
	if(initiator?.do_unique_user_handle == maturation_handle)
		initiator.do_unique_user_handle = 0
	maturation_handle = 0

/datum/genestealer/proc/mature(mob/living/carbon/human/body, mob/initiator, duration)
	if(!body.client || active_body != body || maturation_handle || body.do_unique_target_user || body.InStasis())
		return FALSE
	reveal(duration)
	maturation_damage = 0
	var/handle = sequential_id("/proc/do_after")
	maturation_handle = handle
	body.visible_message(SPAN_DANGER("\The [body] convulses as chitin pushes through the skin!"))
	var/success = !do_after_detailed(initiator, duration, body, DO_PUBLIC_UNIQUE, user_handle = handle)
	if(QDELETED(body) || QDELETED(src) || maturation_handle != handle)
		return FALSE
	maturation_handle = 0
	if(!success || !body.client || body.stat == DEAD || body.InStasis() || body.mind?.genestealer != src || maturation_damage >= 5)
		body.visible_message(SPAN_WARNING("\The [body]'s transformation falters."))
		return FALSE
	return TRUE

/mob/proc/genestealer_evolve_patriarch()
	set category = "Genestealer"
	set name = "Evolve into Patriarch"

	if(!can_evolve_patriarch() || incapacitated())
		return
	if(alert(src, "Evolve into the Patriarch?", "Evolution", "Yes", "No") != "Yes")
		return
	if(!can_evolve_patriarch() || incapacitated())
		return

	var/mob/living/carbon/human/H = src
	var/datum/genestealer/G = mind.genestealer
	if(!G.mature(H, src, 15 SECONDS) || !can_evolve_patriarch() || incapacitated())
		return
	if(!H.set_species(SPECIES_PATRIARCH))
		return
	H.mind.assigned_role = SPECIES_PATRIARCH
	if(!H.mind.genestealer.has_named_self && H.real_name == SPECIES_PURESTRAIN)
		H.fully_replace_character_name(SPECIES_PATRIARCH, FALSE)
	H.make_genestealer()
	for(var/datum/mind/M in GLOB.genestealers.current_antagonists)
		if(M.current)
			M.current.verbs -= /mob/proc/genestealer_evolve_patriarch
	visible_message(SPAN_WARNING("\The [src] mutates into a Patriarch."))
	to_chat(src, SPAN_NOTICE("We are the Patriarch."))

/mob/proc/can_evolve_hybrid()
	if(!has_genestealer_powers() || mind.current != src || mind.created_purestrain_as_hybrid)
		return FALSE
	if(is_patriarch())
		return !GLOB.genestealers.patriarch_dead
	return !is_purestrain()

/mob/proc/genestealer_evolve_hybrid()
	set category = "Genestealer"
	set name = "Evolve Hybrid (40)"
	set desc = "Evolve another restrained, eligible Hybrid into a Purestrain. A Hybrid can do this once."

	var/datum/genestealer/G = mind?.genestealer
	if(mind?.created_purestrain_as_hybrid)
		to_chat(src, SPAN_WARNING("We have already evolved a Hybrid."))
		return
	if(!can_evolve_hybrid() || !ready_for_conversion(G))
		return
	var/obj/item/grab/grab = get_active_hand()
	if(!istype(grab) || !grab.can_absorb())
		to_chat(src, SPAN_WARNING("We need a firm grip on a hybrid."))
		return
	var/mob/living/carbon/human/target = grab.affecting
	var/grip_version = grab.revision
	var/datum/mind/target_mind = target?.mind
	var/datum/genestealer/T = target_mind?.genestealer
	if(!istype(target) || target == src || !target.client || target.is_purestrain() || !T || target.stat == DEAD || target_mind.current != target || !Adjacent(target))
		to_chat(src, SPAN_WARNING("We can only evolve another living Hybrid."))
		return
	if(!target.has_genestealer_powers())
		to_chat(src, SPAN_WARNING("This Hybrid lacks a functioning gland."))
		return
	if(!T.purestrain_eligible)
		to_chat(src, SPAN_WARNING("This Hybrid's DNA is too damaged for evolution."))
		return

	G.reveal(20 SECONDS)
	if(!do_after(src, 10 SECONDS, target, DO_PUBLIC_UNIQUE))
		return
	if(!holds_brood_target(grab, target, target_mind, grip_version) || !target.can_receive_evolution(T) || !can_evolve_hybrid() || !ready_for_conversion(G))
		return
	if(!T.mature(target, src, 10 SECONDS))
		return
	if(!holds_brood_target(grab, target, target_mind, grip_version) || !target.can_receive_evolution(T) || !can_evolve_hybrid() || !ready_for_conversion(G))
		return
	if(!target.evolve_into_purestrain())
		return
	if(!is_patriarch())
		mind.created_purestrain_as_hybrid = TRUE
		verbs -= /mob/proc/genestealer_evolve_hybrid
	G.commit_conversion()
	log_admin("Genestealer: [key_name(src)] evolved [key_name(target)] into a Purestrain.")
	visible_message(SPAN_WARNING("\The [target] transforms into a Purestrain Genestealer."))

/mob/living/carbon/human/proc/can_receive_evolution(datum/genestealer/G)
	return G?.purestrain_eligible && mind?.genestealer == G && !is_purestrain() && has_genestealer_powers() && stat != DEAD

/mob/living/carbon/human/proc/evolve_into_purestrain()
	if(!can_receive_evolution(mind?.genestealer))
		return FALSE
	var/datum/job/former_job = mind.assigned_job
	if(!set_species(SPECIES_PURESTRAIN))
		return FALSE
	if(former_job && length(trait_sources))
		for(var/trait_type in trait_sources.Copy())
			if(former_job.type in trait_sources[trait_type])
				RevokeTrait(trait_type, former_job.type)
	set_cultural_value(TAG_HOMEWORLD, ORIGIN_OTHER, TRUE)
	hybrid_scan_positive = null
	mind.genestealer.regeneration_id++
	mind.genestealer.regeneration_ticks = 0
	job = SPECIES_PURESTRAIN
	faction = "tyranids"
	mind.assigned_job = null
	mind.assigned_role = SPECIES_PURESTRAIN
	mind.role_alt_title = null
	make_genestealer()
	to_chat(src, SPAN_NOTICE("We have evolved into a Purestrain."))
	return TRUE
