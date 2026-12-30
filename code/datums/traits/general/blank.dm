/singleton/trait/general/blank
	name = "Blank"
	description = "Your presence interferes with psionics and weakens daemons."

/mob/living/carbon/human
	var/next_blank_melancholy

/mob/living/carbon/human/proc/roll_blank_trait()
	if(istype(src, /mob/living/carbon/human/dummy) || !istype(species, /datum/species/human) || isSynthetic() || stat == DEAD)
		return
	if(rand(1, 1000) == 1)
		GrantTrait(/singleton/trait/general/blank, TRAIT_LEVEL_EXISTS, "birth")

/mob/living/carbon/human/proc/handle_blank_melancholy()
	if(!client || stat != CONSCIOUS || world.time < next_blank_melancholy || !HasTrait(/singleton/trait/general/blank))
		return
	if(next_blank_melancholy)
		to_chat(src, SPAN_NOTICE(pick(
			"A quiet melancholy settles over you.",
			"You feel alone, even with other people nearby.",
			"You wish it were easier to feel close to someone.")))
	next_blank_melancholy = world.time + rand(2 MINUTES, 5 MINUTES)

GLOBAL_LIST_EMPTY(warp_interference_sources)

/mob/living/carbon/human/proc/refresh_warp_interference(reviving = FALSE)
	if(!QDELETED(src) && (stat != DEAD || reviving) && (HasTrait(/singleton/trait/general/blank) || l_hand?.weapon_inlay == MATERIAL_BLACKSTONE || r_hand?.weapon_inlay == MATERIAL_BLACKSTONE || holds_imperial_relic()))
		GLOB.warp_interference_sources |= src
	else
		GLOB.warp_interference_sources -= src

/mob/living/carbon/human/switch_from_dead_to_living_mob_list()
	. = ..()
	refresh_warp_interference(TRUE)

/// Use the strongest field at either end of a power. Never roll for each source.
/proc/warp_interference(atom/source, atom/target, against_daemon = FALSE)
	var/turf/source_turf = get_turf(source)
	var/turf/target_turf = get_turf(target)
	if(!source_turf && !target_turf)
		return FALSE

	var/strength = 0
	for(var/mob/living/carbon/human/blank as anything in GLOB.warp_interference_sources)
		if(blank.stat == DEAD)
			continue
		var/innate = blank.HasTrait(/singleton/trait/general/blank)
		if(!innate)
			if(strength)
				continue
			var/blackstone = blank.l_hand?.weapon_inlay == MATERIAL_BLACKSTONE || blank.r_hand?.weapon_inlay == MATERIAL_BLACKSTONE
			if(!blackstone && !(against_daemon && blank.holds_imperial_relic()))
				continue
		var/turf/blank_turf = get_turf(blank)
		if(!blank_turf)
			continue
		var/radius = innate ? 5 : 2
		if((source_turf && source_turf.z == blank_turf.z && get_dist(source_turf, blank_turf) <= radius) || (target_turf && target_turf.z == blank_turf.z && get_dist(target_turf, blank_turf) <= radius))
			if(innate)
				return 75
			strength = 50
	return max(strength, chapel_interference(source, against_daemon, FALSE), chapel_interference(target, against_daemon))

/proc/in_blank_field(atom/source, atom/target)
	return warp_interference(source, target) >= 50

// Lesser incense can interrupt a power without stripping a host's protection.
/mob/living/proc/daemon_suppressed()
	return warp_interference(src, null, TRUE) >= 45

/mob
	var/next_blank_power_warning

/mob/proc/blank_blocks_power(atom/target, against_daemon = FALSE)
	var/mob/living/L = src
	if(against_daemon && istype(L) && L.absolution_until > world.time)
		return TRUE
	var/strength = warp_interference(src, target, against_daemon)
	if(!prob(strength))
		return FALSE
	var/mob/living/carbon/human/H = target
	if(strength == 25 && istype(H))
		var/obj/item/ward = H.worn_ward(against_daemon)
		ward?.wear_seal()
	if(world.time >= next_blank_power_warning)
		next_blank_power_warning = world.time + 3 SECONDS
		to_chat(src, SPAN_WARNING("A nearby presence smothers your power."))
	return TRUE

/mob/proc/show_blank_shimmer()
	overlay_fullscreen("blank_shimmer", /obj/screen/fullscreen/blank_shimmer)
	addtimer(new Callback(src, PROC_REF(clear_fullscreen), "blank_shimmer"), 2 SECONDS, TIMER_UNIQUE | TIMER_OVERRIDE)
