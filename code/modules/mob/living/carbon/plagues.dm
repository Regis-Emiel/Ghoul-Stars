#include "plague_delivery.dm"
#include "virus_bomb.dm"

GLOBAL_VAR(tear_epoch)
GLOBAL_LIST_EMPTY(tear_sanctuaries)
GLOBAL_LIST_EMPTY(tear_turns)

/proc/tear_stage(now = REALTIMEOFDAY)
	if(isnull(GLOB.tear_epoch))
		return 0
	if(now >= GLOB.tear_epoch + 60 MINUTES)
		return 4
	if(now >= GLOB.tear_epoch + 40 MINUTES)
		return 3
	if(now >= GLOB.tear_epoch + 20 MINUTES)
		return 2
	return 1

/proc/recede_tears(amount)
	if(tear_stage() in list(1, 2, 3))
		GLOB.tear_epoch = min(REALTIMEOFDAY, GLOB.tear_epoch + amount)

/proc/sanctify_against_tears(area/site)
	if(!site || !tear_stage() || tear_stage() == 4 || (site in GLOB.tear_sanctuaries))
		return FALSE
	GLOB.tear_sanctuaries += site
	recede_tears(4 MINUTES)
	return TRUE

/datum/mind/var/recovered_from_tears = FALSE

/mob/living/carbon/human
	var/datum/plague/plague
	var/white_tears = FALSE
	var/plague_protection_until = 0
	var/plague_carrier
	var/list/swallowed_cultures

/mob/living/carbon/human/proc/can_contract_plague(kind)
	if(stat == DEAD || !species || isSynthetic() || is_zombie() || (status_flags & GODMODE) || HasTrait(/singleton/trait/daemon_host))
		return FALSE
	if(REALTIMEOFDAY < plague_protection_until)
		return FALSE
	if(istype(species, /datum/species/human/astartes) || is_purestrain())
		return FALSE
	if(istype(species, /datum/species/kroot))
		return species.name == SPECIES_KROOT && (kind == /datum/plague/rot || kind == /datum/plague/blight || kind == /datum/plague/tears)
	if(kind == /datum/plague/tears)
		return species.name == SPECIES_TAU || species.name == SPECIES_OGRYN || (species.name in HUMAN_SPECIES)
	return TRUE

/mob/living/carbon/human/proc/try_plague(datum/plague/kind, roll = rand(1, 100))
	if(!can_contract_plague(kind) || istype(plague, kind))
		return FALSE
	var/training = max(0, get_scaled_skill(SKILL_VIGOR) - SKILL_UNSKILLED)
	if(roll == 100 || roll + training >= initial(kind.save_dc))
		return FALSE
	return contract_plague(kind)

// Direct assignment skips the exposure roll.
/mob/living/carbon/human/proc/contract_plague(kind)
	if(!ispath(kind, /datum/plague) || kind == /datum/plague || !can_contract_plague(kind))
		return FALSE
	var/datum/plague/candidate = kind
	if(plague && plague.priority >= initial(candidate.priority))
		return FALSE
	clear_plague()
	plague = new kind
	if(isnull(plague_carrier))
		plague_carrier = prob(2)
	plague.slow = plague_carrier && (kind == /datum/plague/tears || kind == /datum/plague/blight)
	plague.silent_carrier = plague_carrier && !plague.slow
	plague.onset()
	if(plague.infection_favour)
		share_infection_favour(plague.type, plague.infection_favour)
	return TRUE

/mob/living/carbon/human/proc/clear_plague()
	if(plague)
		remove_movement_modifier("plague")
		QDEL_NULL(plague)
		set_white_tears(FALSE)

/mob/living/carbon/human/proc/set_white_tears(visible)
	if(white_tears == visible)
		return
	white_tears = visible
	update_body()

/mob/living/carbon/human/proc/plague_air_supply()
	if(!internal || !internal.air_contents?.total_moles)
		return FALSE
	var/obj/item/rig/R = back
	if(istype(R) && !R.offline && R.air_supply == internal)
		return TRUE
	return internal.loc == src && ((wear_mask?.item_flags & ITEM_FLAG_AIRTIGHT) || (head?.item_flags & ITEM_FLAG_AIRTIGHT))

/mob/living/carbon/human/proc/plague_exposure(kind, chance, contact = FALSE)
	if(istype(plague, kind) || !can_contract_plague(kind))
		return FALSE
	if(contact)
		if((get_covered_body_parts() & FULL_BODY) == FULL_BODY)
			chance = 6
	else
		if(plague_air_supply())
			return FALSE
		if(get_covering_equipped_item(FACE))
			chance *= 0.35
	return prob(chance) && try_plague(kind)

/mob/living/carbon/human/handle_viruses()
	..()
	if(!plague || (status_flags & GODMODE))
		return
	if(!can_contract_plague(plague.type))
		clear_plague()
		return
	if(physiology_modifiers?["slow_metabolism"])
		plague.suppress(medication = FALSE)
	var/now = plague.progress_time()
	if(plague.due_to_turn(now) && !sworn_to_nurgle())
		if(!plague.turning)
			plague.turning = TRUE
			if(!length(GLOB.tear_turns))
				addtimer(new Callback(GLOBAL_PROC, GLOBAL_PROC_REF(process_tear_turn)), 0.5 SECONDS)
			GLOB.tear_turns[weakref(plague)] = weakref(src)
		return
	if(now < plague.next_pulse)
		return
	plague.next_pulse = now + 30 SECONDS
	plague.pulse(src, now)

/datum/plague/proc/due_to_turn(now)
	return transform_at && now >= max(transform_at, GLOB.tear_epoch + 60 MINUTES)

// Early infections share a deadline. Release one patient per interval even after a stall.
/proc/process_tear_turn()
	var/weakref/infection = GLOB.tear_turns[1]
	var/weakref/patient = GLOB.tear_turns[infection]
	GLOB.tear_turns -= infection
	if(length(GLOB.tear_turns))
		addtimer(new Callback(GLOBAL_PROC, GLOBAL_PROC_REF(process_tear_turn)), 0.5 SECONDS)
	var/datum/plague/tears/source = infection.resolve()
	var/mob/living/carbon/human/H = patient.resolve()
	if(!source || !H || H.plague != source)
		return
	if(!H.can_contract_plague(source.type) || !source.due_to_turn(source.progress_time()))
		source.turning = FALSE
		return
	H.rise_from_blight(source)

/datum/plague
	var/infection_favour = 0
	var/save_dc = 99
	var/silent_carrier = FALSE
	var/slow = FALSE
	var/priority = 0
	var/label = "Common cold"
	var/doses = 0
	var/required = 1
	var/next_dose = 0
	var/supported_doses = 0
	var/suppressed_from = 0
	var/suppressed_until = 0
	var/medicated_until = 0
	var/past_suppression = 0
	var/next_pulse
	var/started
	var/transform_at
	var/turning = FALSE
	var/rises_on_death = FALSE
	var/reach = 1
	var/chance = 12

// Both routes refresh one interval. Only time already spent under treatment counts.
/datum/plague/proc/suppress(now = REALTIMEOFDAY, medication = TRUE)
	if(now >= suppressed_until)
		past_suppression += suppressed_until - suppressed_from
		suppressed_from = now
	suppressed_until = now + 5 SECONDS
	if(medication)
		medicated_until = suppressed_until

/datum/plague/proc/progress_time(now = REALTIMEOFDAY)
	var/treated = past_suppression + max(0, min(now, suppressed_until) - suppressed_from)
	var/elapsed = now - started - treated * 0.25
	return started + elapsed * (slow ? 0.5 : 1)

/datum/plague/proc/onset()
	started = REALTIMEOFDAY
	next_pulse = started + rand(10, 30) SECONDS

/datum/plague/proc/scan_result()
	. = diagnosis()
	if(REALTIMEOFDAY < suppressed_until)
		. += " Progression slowed by 25%."
		if(REALTIMEOFDAY < medicated_until && (!istype(src, /datum/plague/tears) || tear_stage(progress_time()) <= 2))
			. += " Combined treatment [supported_doses]/3."

/datum/plague/proc/diagnosis()
	return "[label]. Treatment progress [doses]/[required]."

/datum/plague/proc/treat(mob/living/carbon/human/H)
	if(REALTIMEOFDAY < next_dose || H.stat == DEAD)
		return FALSE
	next_dose = REALTIMEOFDAY + 60 SECONDS
	doses++
	if(REALTIMEOFDAY < medicated_until && ++supported_doses >= 3)
		supported_doses = 0
		doses++
	if(doses >= required)
		on_recovery(H)
		H.plague_protection_until = REALTIMEOFDAY + 5 MINUTES
		to_chat(H, SPAN_NOTICE("The fever breaks."))
		H.clear_plague()
	return TRUE

/datum/plague/proc/on_recovery(mob/living/carbon/human/H)
	return

/datum/plague/proc/pulse(mob/living/carbon/human/H, now)
	if(!silent_carrier && prob(45))
		H.emote("cough")
	if(!isturf(H.loc) || H.plague_air_supply())
		return
	var/risk = H.get_covering_equipped_item(FACE) ? chance * 0.35 : chance
	for(var/mob/living/carbon/human/other in oview(reach, H))
		if(isturf(other.loc) && !istype(other.plague, type) && psi_path_clear(H.loc, other.loc))
			other.plague_exposure(type, risk)

/datum/plague/cold
	priority = 1

/datum/plague/cold/pulse(mob/living/carbon/human/H, now)
	if(now - started >= 10 MINUTES)
		H.clear_plague()
		return
	..()

/datum/plague/rot
	save_dc = 101
	infection_favour = 2
	priority = 2
	label = "Nurgle's Rot"
	required = 6
	reach = 2
	chance = 24
	var/next_accident = 0

/datum/plague/rot/pulse(mob/living/carbon/human/H, now)
	..()
	if(silent_carrier || H.sworn_to_nurgle())
		return
	H.nutrition = max(0, H.nutrition - 2)
	H.adjust_stamina(-10)
	if(H.getHalLoss() < 12)
		H.adjustHalLoss(3)
	if(now < next_accident)
		return
	next_accident = now + rand(3, 6) MINUTES
	if(prob(50))
		H.visible_message(SPAN_WARNING("[H] loses control of their bowels."))
		if(isturf(H.loc) && !H.w_uniform)
			new /obj/decal/cleanable/poo(H.loc)
	else
		H.visible_message(SPAN_WARNING("[H] wets themselves."))
		if(isturf(H.loc) && !H.w_uniform)
			new /obj/decal/cleanable/urine(H.loc)

/datum/plague/blight
	save_dc = 104
	infection_favour = 2
	priority = 3
	label = "Death Blight"
	required = 4
	reach = 4
	chance = 36
	rises_on_death = TRUE

/datum/plague/blight/pulse(mob/living/carbon/human/H, now)
	..()
	if(H.sworn_to_nurgle())
		return
	H.nutrition = max(0, H.nutrition - 3)
	H.adjust_stamina(-18)
	H.adjustToxLoss(now - started < 4 MINUTES ? 2 : 5)

/datum/plague/tears
	save_dc = 104
	infection_favour = 2
	priority = 4
	required = 8
	reach = 2
	chance = 18
	var/next_worm = 0
	var/weeping_delay
	var/last_stage = 0

/datum/plague/tears/onset()
	..()
	weeping_delay = rand(120, 240) SECONDS
	if(isnull(GLOB.tear_epoch))
		GLOB.tear_epoch = started
	if(tear_stage() == 4)
		transform_at = started + rand(120, 295) SECONDS
	else
		transform_at = GLOB.tear_epoch + 60 MINUTES

/datum/plague/tears/diagnosis()
	switch(tear_stage(progress_time()))
		if(1)
			return "Respiratory infection. Persistent cough and fatigue.[doses ? " Treatment progress [doses]." : ""]"
		if(2)
			return "White filaments in the tear ducts. Treatment progress [doses]/12. Patient must be stable."
		else
			return "Extensive filament growth in the eyes and brain."

/datum/plague/tears/treat(mob/living/carbon/human/H)
	var/stage = tear_stage(progress_time())
	if(stage > 2 || H.stat == DEAD || REALTIMEOFDAY < next_dose)
		return FALSE
	if(stage == 2 && (H.stat || H.health < H.maxhealth * 0.85 || H.getBruteLoss() + H.getFireLoss() + H.getToxLoss() + H.getOxyLoss() > 20))
		to_chat(H, SPAN_WARNING("The worms are still moving beneath your eyelids."))
		return FALSE
	required = stage == 2 ? 12 : 8
	if(stage == 2)
		recede_tears(15 SECONDS)
	return ..()

/datum/plague/tears/on_recovery(mob/living/carbon/human/H)
	if(H.mind && !H.mind.recovered_from_tears)
		H.mind.recovered_from_tears = TRUE
		recede_tears(3 MINUTES)

/datum/plague/tears/pulse(mob/living/carbon/human/H, now)
	..()
	var/stage = tear_stage(now)
	H.set_white_tears(stage >= 3 || (stage == 2 && now >= max(started, GLOB.tear_epoch + 20 MINUTES) + weeping_delay))
	if(H.sworn_to_nurgle())
		return
	if(stage >= 3 && (H.head_hair_style != "Bald" || H.facial_hair_style != "Shaved"))
		to_chat(H, SPAN_WARNING("Your hair falls out."))
		H.head_hair_style = "Bald"
		H.facial_hair_style = "Shaved"
		H.update_hair()
	if(stage != last_stage)
		last_stage = stage
		H.add_movement_modifier("plague", stage == 1 ? 1.08 : 1.25)
	H.adjust_stamina(stage == 1 ? -10 : -25)
	if(stage < 2)
		return
	if(H.getHalLoss() < 35)
		H.adjustHalLoss(8)
	if(now >= next_worm && isturf(H.loc))
		next_worm = now + rand(75, 120) SECONDS
		H.visible_message(SPAN_WARNING("A white worm slips from [H]'s eye."), SPAN_DANGER("Something wriggles out from under your eyelid."))
		shed_tear_worm(H.loc)
	if(stage >= 3)
		H.adjust_sanity(-3)
		to_chat(H, SPAN_DANGER(pick("They can see us. Shut their eyes.", "Let us out.", "Go to them. They need us.")))

/proc/shed_tear_worm(turf/T, milky = FALSE)
	if(!T || isspace(T))
		return
	var/obj/decal/cleanable/tear_worms/W = locate() in T
	if(!W)
		W = new(T)
	W.count = min(9, W.count + 1)
	if(milky)
		W.wet_floor()
	else
		W.lasting_worms = min(W.count, W.lasting_worms + 1)
	W.refresh_pile()
	return W

/obj/decal/cleanable/tear_worms
	name = "white worms"
	desc = "Tiny white worms writhe in a film of mucus."
	icon = 'icons/map_project/port/plague.dmi'
	icon_state = "worm"
	var/count = 0
	var/lasting_worms = 0
	var/dry_at = 0

/obj/decal/cleanable/tear_worms/proc/wet_floor()
	if(!dry_at)
		underlays = list(image('icons/map_project/port/tears.dmi', icon_state = "milk"))
		addtimer(new Callback(src, PROC_REF(dry_floor)), 2 MINUTES)
	dry_at = world.time + 2 MINUTES

/obj/decal/cleanable/tear_worms/proc/dry_floor()
	if(world.time < dry_at)
		addtimer(new Callback(src, PROC_REF(dry_floor)), dry_at - world.time)
		return
	// Worms shed by sick humans survive the trail drying out.
	dry_at = 0
	underlays = null
	count = lasting_worms
	refresh_pile()

/obj/decal/cleanable/tear_worms/proc/refresh_pile()
	if(!count && !dry_at)
		qdel(src)
		return
	icon = count ? initial(icon) : null
	icon_state = count >= 5 ? "heap" : (count > 1 ? "worms" : "worm")

/obj/decal/cleanable/tear_worms/Crossed(atom/movable/A)
	..()
	var/mob/living/carbon/human/H = A
	if(istype(H) && !H.throwing && !H.is_floating && count > 0 && !H.evade_hazard(src, 14))
		smear(H, FALSE)

/obj/decal/cleanable/tear_worms/attack_hand(mob/user)
	if(ishuman(user) && user.Adjacent(src))
		smear(user, TRUE)
		return TRUE

/obj/decal/cleanable/tear_worms/proc/smear(mob/living/carbon/human/H, pickup)
	if(count <= 0 || H.stat == DEAD)
		return
	H.visible_message(SPAN_WARNING("White pulp smears across [H]'s [pickup ? "hands" : "feet"]."))
	var/image/stain = image(icon, H, "heap", ABOVE_HUMAN_LAYER)
	stain.pixel_y = pickup ? -3 : -16
	var/list/witnesses = list()
	for(var/mob/M in viewers(H))
		if(M.client)
			witnesses += M.client
	flick_overlay(stain, witnesses, 15 SECONDS)
	H.plague_exposure(/datum/plague/tears, pickup ? 95 : 65, TRUE)
	count = pickup ? 0 : count - 1
	lasting_worms = min(lasting_worms, count)
	refresh_pile()

