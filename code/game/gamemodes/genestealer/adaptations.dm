/mob/proc/genestealer_adapt()
	set category = "Genestealer"
	set name = "Adapt"
	set desc = "Choose one active adaptation."
	var/datum/genestealer/G = genestealer_power()
	if(!G || !is_purestrain())
		return
	if(G.pending_adaptation)
		to_chat(src, SPAN_NOTICE("Your tissues are still shifting."))
		return
	var/static/list/choices = list("Fire", "Ballistic", "Melee", "Chemicals", "Speed", "Strength")
	var/static/list/details = list(
		"Fire" = "20% less fire and laser damage. Other supported damage increases by 10%.",
		"Ballistic" = "10% less ballistic damage. Other supported damage increases by 5%.",
		"Melee" = "8% less melee damage. Other supported damage increases by 4%.",
		"Chemicals" = "80% less acid and toxin damage.",
		"Speed" = "10% shorter movement delay. Natural armour falls by 4%.",
		"Strength" = "+2 Strength and 10% more melee damage. Natural armour falls by 4%."
	)
	var/list/options = list()
	for(var/category in choices)
		options["[category] — [details[category]]"] = category
	var/selection = input(src, "Active adaptation: [G.adaptation || "None"]. Changes take five minutes. Your current adaptation stays active until then.", "Adapt") as null|anything in options
	if(!selection)
		return
	var/choice = options[selection]
	if(!choice || !(choice in choices) || QDELETED(src) || !is_purestrain() || mind?.genestealer != G || mind.current != src || genestealer_power() != G || G.pending_adaptation)
		return
	if(choice == G.adaptation)
		return
	G.pending_adaptation = choice
	G.adapting_until = world.time + 5 MINUTES
	to_chat(src, SPAN_NOTICE("A slow ripple passes beneath your carapace. The change will take time."))
	addtimer(new Callback(G, TYPE_PROC_REF(/datum/genestealer, finish_adaptation), mind), 5 MINUTES)

/datum/genestealer/proc/finish_adaptation(datum/mind/host)
	var/mob/body = host?.current
	if(!body?.is_purestrain() || body.mind != host || host.genestealer != src || body.stat == DEAD)
		pending_adaptation = null
		return
	adaptation = pending_adaptation
	body.genestealer_update_speed()
	body.genestealer_update_carapace()
	pending_adaptation = null
	log_admin("Genestealer: [key_name(body)] completed [adaptation] adaptation.")
	to_chat(body, SPAN_NOTICE("Your tissues settle. [adaptation] adaptation active."))

/mob/proc/genestealer_update_speed(enabled = TRUE)
	var/mob/living/carbon/human/H = src
	if(!istype(H))
		return
	if(enabled && is_purestrain() && mind?.genestealer?.adaptation == "Strength")
		H.set_attribute_modifier("genestealer_adaptation", list(SKILL_STRENGTH = 2))
	else
		H.remove_attribute_modifier("genestealer_adaptation")
	if(enabled && is_purestrain() && mind?.genestealer?.adaptation == "Speed")
		H.add_movement_modifier("genestealer_adaptation", 0.9)
	else
		H.remove_movement_modifier("genestealer_adaptation")

/mob/proc/adaptation_multiplier(category)
	if(!mind?.genestealer?.adaptation || !is_purestrain())
		return 1
	switch(mind.genestealer.adaptation)
		if("Fire")
			return category == "Fire" ? 0.8 : 1.1
		if("Ballistic")
			return category == "Ballistic" ? 0.9 : 1.05
		if("Melee")
			return category == "Melee" ? 0.92 : 1.04
		if("Chemicals")
			return category == "Chemicals" ? 0.2 : 1
	return 1

/mob/proc/genestealer_update_carapace(enabled = TRUE)
	if(!is_purestrain() || !mind?.genestealer)
		return
	var/mob/living/carbon/human/H = src
	var/datum/extension/armor/carapace = get_extension(H, /datum/extension/armor)
	if(!carapace)
		return
	// Rebuild from base ratings so changing adaptations never compounds the penalty.
	var/list/ratings = H.species.natural_armour_values.Copy()
	var/datum/genestealer/G = mind.genestealer
	if(enabled && (locate(/datum/power/genestealer/reinforced_carapace) in G.purchasedpowers))
		var/patriarch = is_patriarch()
		ratings["melee"] = patriarch ? ARMOR_MELEE_POWER_ARM : ARMOR_MELEE_CARAPACE
		ratings["bullet"] = patriarch ? ARMOR_BALLISTIC_CARAPACE : ARMOR_BALLISTIC_FLAK
		ratings["laser"] = patriarch ? ARMOR_LASER_CARAPACE : ARMOR_LASER_FLAK
	var/multiplier = enabled && (G.adaptation == "Speed" || G.adaptation == "Strength") ? 0.96 : 1
	for(var/key in ratings)
		carapace.set_value(key, ratings[key] * multiplier)
