/mob/proc/genestealer_stealth()
	set category = "Genestealer"
	set name = "Stealth"
	set desc = "Toggle concealment after standing still in darkness for a second."
	var/datum/genestealer/G = genestealer_power()
	if(!G || !is_purestrain())
		return
	if(G.stealth_body)
		G.stop_stealth()
		to_chat(src, SPAN_NOTICE("Stealth disabled."))
		return
	G.stealth_body = src
	G.stealth_ready_at = max(G.stealth_ready_at, world.time + 1 SECOND)
	GLOB.moved_event.register(src, G, TYPE_PROC_REF(/datum/genestealer, break_stealth))
	to_chat(src, SPAN_NOTICE("Stealth enabled."))

/datum/genestealer/proc/break_stealth()
	stealth_ready_at = max(stealth_ready_at, world.time + 1 SECOND)
	if(stealth_hidden && stealth_body?.invisibility == INVISIBILITY_LEVEL_TWO)
		stealth_body.set_invisibility(0)
	stealth_hidden = FALSE

/datum/genestealer/proc/stop_stealth()
	if(!stealth_body)
		return
	break_stealth()
	GLOB.moved_event.unregister(stealth_body, src, PROC_REF(break_stealth))
	stealth_body = null

/datum/genestealer/proc/update_stealth()
	if(!stealth_body.is_purestrain() || stealth_body.mind?.genestealer != src)
		stop_stealth()
		return
	var/turf/T = stealth_body.loc
	if(stealth_body.stat != CONSCIOUS || !istype(T) || T.get_lumcount() > 0.1)
		break_stealth()
	else if(world.time >= stealth_ready_at && !stealth_body.invisibility)
		stealth_body.set_invisibility(INVISIBILITY_LEVEL_TWO)
		stealth_hidden = TRUE

/datum/genestealer/proc/reveal(duration = 3 SECONDS)
	break_stealth()
	stealth_ready_at = max(stealth_ready_at, world.time + duration)

/mob/proc/genestealer_unstun()
	set category = "Genestealer"
	set name = "Epinephrine Sacs (40)"
	set desc = "Removes all stuns"

	var/datum/genestealer/genestealer = genestealer_power(40, UNCONSCIOUS)
	if(!genestealer)	return 0
	genestealer.chem_charges -= 40

	var/mob/living/carbon/human/C = src
	C.SetParalysis(0)
	C.SetStunned(0)
	C.SetWeakened(0)
	C.UpdateLyingBuckledAndVerbStatus()

	return 1

/mob/proc/genestealer_regeneration()
	set category = "Genestealer"
	set name = "Regeneration (40)"
	set desc = "Slowly heal injuries over five minutes."

	var/datum/genestealer/genestealer = genestealer_power(40, UNCONSCIOUS)
	if(!genestealer || !ishuman(src))
		return
	var/mob/living/carbon/human/H = src
	if(genestealer.regeneration_ticks || H.InStasis())
		to_chat(src, SPAN_NOTICE("We cannot begin regenerating now."))
		return
	genestealer.chem_charges -= 40
	genestealer.regeneration_ticks = 30
	genestealer.regeneration_id++
	to_chat(src, SPAN_NOTICE("Our wounds begin to close."))
	var/fraction = is_purestrain() ? 0.75 : 0.25
	addtimer(new Callback(genestealer, TYPE_PROC_REF(/datum/genestealer, heal_tick), H, genestealer.regeneration_id, fraction, H.maxhealth * fraction / 30), 10 SECONDS)

/datum/genestealer/proc/heal_tick(mob/living/carbon/human/H, generation, healing_fraction, healing_per_tick)
	if(generation != regeneration_id || !regeneration_ticks)
		return
	if(QDELETED(H) || H.stat == DEAD || H.mind?.genestealer != src || !H.has_genestealer_powers())
		regeneration_ticks = 0
		return
	if(!H.InStasis())
		regeneration_ticks--
		var/healing = healing_per_tick
		var/obj/item/organ/internal/lungs/L = H.internal_organs_by_name[H.species.breathing_organ]
		if(L && !(L.status & ORGAN_DEAD) && !BP_IS_ROBOTIC(L))
			healing = max(0, healing - L.remove_oxygen_deprivation(healing))

		for(var/obj/item/organ/internal/I in H.internal_organs)
			if(healing <= 0)
				break
			if((I.status & (ORGAN_DEAD|ORGAN_CUT_AWAY)) || BP_IS_ROBOTIC(I) || I.damage <= 0)
				continue
			var/old_damage = I.damage
			I.heal_damage(min(healing, I.damage))
			healing = max(0, healing - (old_damage - I.damage))

		for(var/obj/item/organ/external/E in H.organs)
			if((E.status & (ORGAN_DEAD|ORGAN_CUT_AWAY)) || BP_IS_ROBOTIC(E))
				continue
			healing = H.heal_brood_limb(E, healing)
			if(healing > 0 && E.get_genetic_damage() > 0)
				healing = max(0, healing - E.remove_genetic_damage(healing))
			if(!regeneration_ticks && (E.status & ORGAN_BROKEN))
				E.mend_fracture()

		H.radiation = max(0, H.radiation - 500 * healing_fraction / 30)
		if(H.vessel && H.should_have_organ(BP_HEART))
			H.regenerate_blood(SPECIES_BLOOD_DEFAULT * healing_fraction / 30)
		H.updatehealth()
		SET_BIT(H.hud_updateflag, HEALTH_HUD)
		if(!regeneration_ticks)
			to_chat(H, SPAN_NOTICE("Our regeneration has ended."))
	if(regeneration_ticks)
		addtimer(new Callback(src, PROC_REF(heal_tick), H, generation, healing_fraction, healing_per_tick), 10 SECONDS)

/mob/proc/brood_message_allowed(datum/genestealer/G)
	if(!client || (client.prefs.muted & MUTE_IC) || !user_acted(client) || world.time < G.next_message)
		return FALSE
	G.next_message = world.time + 1 SECOND
	return TRUE

/mob/proc/genestealer_communicate()
	set category = "Genestealer"
	set name = "Communicate"
	set desc = "Speak to the brood."

	var/datum/genestealer/G = genestealer_power()
	if(!G)
		return
	var/message = sanitize(input(src, "What will we tell the brood?", "Communicate") as null|text)
	if(!message || QDELETED(src) || genestealer_power() != G || mind?.current != src)
		return

	if(!brood_message_allowed(G))
		return
	var/speaker_name = html_encode(real_name)
	log_say("[key_name(src)] : (Broodmind) [message]")
	for(var/mob/M in GLOB.player_list)
		if(isghost(M) || (M.has_genestealer_powers() && M.mind.current == M && M.stat != DEAD))
			to_chat(M, "<span class='game say' style='color:#b980df'><b>\[Broodmind\] [speaker_name]</b>: \"[message]\"</span>")

/mob/proc/genestealer_announce()
	set category = "Genestealer"
	set name = "Announce"
	set desc = "Address the brood."

	var/datum/genestealer/G = genestealer_power()
	if(!G || !is_patriarch() || GLOB.genestealers.patriarch_dead || incapacitated())
		return
	if(world.time < G.next_announcement)
		to_chat(src, SPAN_NOTICE("We must wait before making another announcement."))
		return
	var/message = sanitize(input(src, "What will we tell the brood?", "Announce") as null|text)
	if(!message || QDELETED(src) || genestealer_power() != G || mind?.current != src || !is_patriarch() || GLOB.genestealers.patriarch_dead || incapacitated() || world.time < G.next_announcement)
		return

	if(!brood_message_allowed(G))
		return
	var/speaker_name = html_encode(real_name)
	G.next_announcement = world.time + 30 SECONDS
	log_say("[key_name(src)] : (Patriarch Announcement) [message]")
	for(var/mob/M in GLOB.player_list)
		if(isghost(M) || (M.has_genestealer_powers() && M.mind.current == M && M.stat != DEAD))
			to_chat(M, "<span class='game say' style='color:#b980df; font-size:120%'><b>\[Patriarch\] [speaker_name]: [message]</b></span>")
			if(!isghost(M))
				// CM-SS13 development team, CC BY-SA 3.0: https://github.com/cmss13-devs/cmss13/blob/master/sound/voice/alien_queen_screech.ogg
				M.playsound_local(null, 'sound/voice/alien_queen_screech.ogg', 60, is_global = TRUE)


/mob/proc/genestealer_name_self()
	set category = "Genestealer"
	set name = "Name Yourself"
	set desc = "Choose your name. This can only be done once."

	var/datum/genestealer/G = genestealer_power()
	if(!G || !is_purestrain() || G.has_named_self)
		return
	var/new_name = input(src, "Choose your name (up to [MAX_NAME_LEN] characters).", "Name Yourself") as null|text
	if(isnull(new_name) || QDELETED(src) || genestealer_power() != G || mind?.current != src || !is_purestrain() || G.has_named_self)
		return
	new_name = sanitizeName(new_name)
	if(!new_name)
		to_chat(src, SPAN_WARNING("Invalid name."))
		return

	fully_replace_character_name(new_name, FALSE)
	G.has_named_self = TRUE
	verbs -= /mob/proc/genestealer_name_self

/mob/living/carbon/human/proc/hypnotic_gaze_resistance()
	var/static/list/chances = list(0, 20, 40, 60, 80, 95, 100)
	var/will = get_scaled_skill(SKILL_WILLPOWER)
	if(will >= SKILL_PRIMARIS)
		return 100
	return clamp(skill_curve(chances, will) + physiology_bonus("mental_resistance"), 0, 95)

/mob/proc/genestealer_hypnotic_gaze()
	set category = "Genestealer"
	set name = "Hypnotic Gaze (15)"
	set desc = "Hypnotise a nearby human, briefly disorienting them."

	var/datum/genestealer/genestealer = genestealer_power(15)
	if (!genestealer || is_blind() || world.time < genestealer.next_hypnotic_gaze)
		return

	var/list/targets = list()
	for (var/mob/living/carbon/human/victim in oview(1, src))
		if (victim.stat == CONSCIOUS && !victim.is_blind() && !victim.isSynthetic() && !victim.mind?.genestealer && !victim.is_purestrain())
			targets += victim
	if (!length(targets))
		return
	var/mob/living/carbon/human/target = input(src, "Whose gaze will we meet?", "Hypnotic Gaze") as null|anything in targets
	if (QDELETED(target) || !(target in oview(1, src)) || target.stat != CONSCIOUS || target.is_blind() || target.isSynthetic() || target.mind?.genestealer || target.is_purestrain())
		return
	if (genestealer_power(15) != genestealer || is_blind() || world.time < genestealer.next_hypnotic_gaze)
		return

	genestealer.reveal()
	if(!(src in view(target)) || invisibility > target.see_invisible)
		to_chat(src, SPAN_WARNING("They cannot see us."))
		return
	genestealer.chem_charges -= 15
	genestealer.next_hypnotic_gaze = world.time + 15 SECONDS
	visible_message(SPAN_WARNING("\The [src] fixes \the [target] with an unsettling stare."))
	if(prob(target.hypnotic_gaze_resistance()))
		to_chat(src, SPAN_NOTICE("[target] resists the gaze."))
		return TRUE
	if(prob(100 * target.get_blocked_ratio(null, DAMAGE_PSIONIC)))
		to_chat(src, SPAN_NOTICE("Psychic protection shields [target] from our gaze."))
	else
		target.set_confused(max(4, target.confused))
	return TRUE
