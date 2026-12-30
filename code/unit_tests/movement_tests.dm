/datum/unit_test/movement
	name = "MOVEMENT template"
	template = /datum/unit_test/movement
	async = 0

/datum/unit_test/movement/delay_lookup
	name = "MOVEMENT - Delay lookup follows handler changes"

/datum/unit_test/movement/delay_lookup/start_test()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	var/path = /datum/movement_handler/mob/delay
	var/datum/movement_handler/mob/delay/initial_delay = H.GetMovementHandler(path)
	var/stable = initial_delay && H.GetMovementHandler(path) == initial_delay
	var/datum/movement_handler/mob/delay/override_delay = H.AddMovementHandler(path)
	var/inserted = H.GetMovementHandler(path) == override_delay
	H.RemoveMovementHandler(override_delay)
	var/restored = H.GetMovementHandler(path) == initial_delay
	H.RemoveMovementHandler(path)
	var/removed = !H.GetMovementHandler(path)
	H.AddMovementHandler(path)
	var/datum/movement_handler/mob/delay/before = H.GetMovementHandler(path)
	H.ReplaceMovementHandler(path)
	var/replaced = H.GetMovementHandler(path) && H.GetMovementHandler(path) != before
	qdel(H)
	if(stable && inserted && restored && removed && replaced)
		pass("Handler cache refreshed.")
	else
		fail("Stable [stable], insert [inserted], restore [restored], remove [removed], replace [replaced].")
	return TRUE

/datum/unit_test/movement/escort
	name = "MOVEMENT - Only a nearby active escort protects a restrained target"

/datum/unit_test/movement/escort/start_test()
	var/turf/start = get_safe_turf()
	var/mob/living/carbon/human/A = new(start, SPECIES_HUMAN)
	var/mob/living/carbon/human/B = new(get_step(start, NORTH), SPECIES_HUMAN)
	A.pulling = B
	B.pulledby = A
	var/free = !A.escorting_restrained(B)
	B.handcuffed = new /obj/item/handcuffs(B)
	var/escorted = A.escorting_restrained(B)
	A.forceMove(get_step(start, SOUTH))
	var/distant = !A.escorting_restrained(B)
	A.forceMove(start)
	B.release_puller()
	var/released = !A.pulling && !B.pulledby && !A.escorting_restrained(B)
	qdel(B)
	qdel(A)
	if(free && escorted && distant && released)
		pass("Only nearby escorts blocked swaps.")
	else
		fail("Free [free], escorted [escorted], distant [distant], released [released].")
	return TRUE

/datum/unit_test/movement/astartes
	name = "MOVEMENT - Astartes reflexes and plate"

/datum/unit_test/movement/astartes/start_test()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_ASTARTES)
	var/list/errors = list()
	var/dex = H.get_attribute(SKILL_DEXTERITY)
	if(dex != RANK_SCORE(SKILL_LEGEND) || abs(H.movement_delay_multiplier - 0.92) > 0.001)
		errors += "bare Dexterity [dex], delay [H.movement_delay_multiplier]"
	if(H.species.get_brute_mod(H) != 0.63 || H.species.get_burn_mod(H) != 0.68)
		errors += "brute [H.species.get_brute_mod(H)], burn [H.species.get_burn_mod(H)]"
	H.equip_to_slot(new /obj/item/clothing/suit/armor/astartes/ultramarine(H), slot_wear_suit)
	H.equip_to_slot(new /obj/item/clothing/head/helmet/astartes/ultramarine(H), slot_head)
	H.update_power_armour()
	if(!H.power_armour || H.get_attribute(SKILL_DEXTERITY) != dex - 3 || abs(H.movement_delay_multiplier * H.sprint_delay_multiplier - 0.92 * 0.88) > 0.001)
		errors += "plate [H.power_armour], Dexterity [H.get_attribute(SKILL_DEXTERITY)], delay [H.movement_delay_multiplier] x [H.sprint_delay_multiplier]"
	qdel(H)
	var/mob/living/carbon/human/other = new(site, SPECIES_HUMAN)
	other.set_species(SPECIES_ASTARTES)
	other.set_species(SPECIES_HUMAN)
	if(other.movement_delay_multiplier != 1)
		errors += "retained delay [other.movement_delay_multiplier]"
	qdel(other)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Reflexes checked.")
	return TRUE

/datum/unit_test/movement/delay_modifiers
	name = "MOVEMENT - Delay modifiers stack by source"

/datum/unit_test/movement/delay_modifiers/start_test()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	var/base_delay = H.movement_delay()
	H.add_movement_modifier("first", 0.9)
	H.add_movement_modifier("second", 0.8)
	var/stacked = abs(H.movement_delay() - base_delay * 0.72) < 0.0001
	H.add_movement_modifier("first", 1.25)
	var/replaced = abs(H.movement_delay() - base_delay) < 0.0001
	H.remove_movement_modifier("second")
	H.remove_movement_modifier("second")
	var/remaining = H.movement_delay_multiplier
	H.remove_movement_modifier("first")
	var/restored = H.movement_delay_multiplier == 1 && !length(H.movement_modifiers)
	qdel(H)

	if(stacked && replaced && remaining == 1.25 && restored)
		pass("Modifiers cleared.")
	else
		fail("Unexpected movement delay after changing modifier sources.")
	return TRUE

#ifdef SMOOTH_MOVEMENT
/datum/unit_test/movement/held_keys
	name = "MOVEMENT - Held directions and buffered taps"

/datum/unit_test/movement/held_keys/start_test()
	var/datum/movement_input/keys = new
	keys.press("W", 0)
	keys.pending = null
	keys.press("North", 0.25)
	keys.press("D", 0.5)
	keys.release("North")
	keys.press("W", 0.75)
	var/priority = keys.next_key(0.75) == "D"
	keys.release("D")
	var/buffered = movement_key_direction(keys.next_key(1)) == EAST
	keys.pending = null
	var/resumed = keys.next_key(1) == "W"
	var/expired = !keys.next_key(3.75)
	keys.press("West", 4)
	keys.release("West")
	var/no_late_step = !keys.next_key(5.25)
	qdel(keys)
	if(priority && buffered && resumed && expired && no_late_step)
		pass("Old taps expired.")
	else
		fail("Unexpected direction from a held, buffered or expired movement key.")
	return TRUE

/datum/unit_test/movement/repeat_gap
	name = "MOVEMENT - Repeat gaps preserve held key priority"

/datum/unit_test/movement/repeat_gap/start_test()
	for(var/gap in list(1, 1.25, 2, 2.75))
		var/datum/movement_input/keys = new
		keys.press("W", 0)
		keys.press("D", 0.25)
		keys.pending = null
		keys.press("W", 0.5)
		keys.press("D", 0.5)
		// The older key repeats first when both arrive after a stall.
		keys.press("W", 0.5 + gap)
		var/priority = keys.next_key(0.5 + gap) == "D"
		keys.press("D", 0.5 + gap)
		var/no_tap = !keys.pending
		keys.release("D")
		var/resumed = keys.next_key(0.5 + gap) == "W"
		qdel(keys)
		if(!priority || !no_tap || !resumed)
			fail("Held key priority changed after a [gap * 100] ms repeat gap.")
			return TRUE
	pass("No extra tap.")
	return TRUE

/datum/unit_test/movement/stalled_keys
	name = "MOVEMENT - Competing repeats after a stall"

/datum/unit_test/movement/stalled_keys/start_test()
	for(var/gap in list(3, 3.25, 4, 10))
		for(var/first in list("W", "D"))
			var/datum/movement_input/keys = new
			keys.press("W", 0)
			keys.press("D", 0)
			keys.clear_tap()
			keys.press(first, gap)
			var/early = keys.next_key(gap)
			keys.press(first == "W" ? "D" : "W", gap + world.tick_lag)
			var/priority = keys.next_key(gap + world.tick_lag) == "D"
			var/no_tap = !keys.pending
			keys.release("D")
			var/resumed = keys.next_key(gap + world.tick_lag) == "W"
			qdel(keys)
			if(early == "W" || !priority || !no_tap || !resumed)
				fail("Held key order changed after [gap * 100] ms with [first] repeating first.")
				return TRUE

	var/datum/movement_input/keys = new
	keys.press("W", 0)
	keys.press("D", 0)
	keys.clear_tap()
	keys.press("W", 4)
	var/waiting = !keys.next_key(4)
	keys.press("W", 4 + 2 * world.tick_lag)
	var/recovered = keys.next_key(4 + 2 * world.tick_lag) == "W"
	qdel(keys)
	if(waiting && recovered)
		pass("Stale direction expired.")
	else
		fail("A missing release interfered with movement after a stall.")
	return TRUE

/datum/unit_test/movement/key_recovery
	name = "MOVEMENT - Repress after a missed release and staggered repeats"

/datum/unit_test/movement/key_recovery/start_test()
	var/datum/movement_input/keys = new
	keys.press("W", 0)
	keys.press("D", 0.5)
	keys.clear_tap()
	for(var/time in list(2.5, 4.5, 6.5))
		keys.press("D", time)
	keys.press("W", 7)
	var/repressed = keys.next_key(7) == "W"
	keys.release("W")
	var/deadline = keys.next_key(8) == "W" && keys.next_key(8 + world.tick_lag) == "D"
	qdel(keys)

	keys = new
	keys.press("W", 0)
	keys.press("D", 0.25)
	keys.clear_tap()
	keys.press("W", 0.5)
	keys.press("W", 3.25)
	var/waiting = !keys.next_key(3.25)
	keys.press("D", 3.5)
	var/newest = keys.next_key(3.5) == "D" && !keys.pending
	qdel(keys)

	keys = new
	keys.press("W", 0)
	keys.press("A", 0.25)
	keys.press("D", 0.5)
	keys.clear_tap()
	keys.press("W", 4)
	keys.press("A", 4 + world.tick_lag)
	var/fixed_window = !keys.next_key(4 + world.tick_lag) && keys.next_key(4 + 2 * world.tick_lag) == "A"
	qdel(keys)
	if(repressed && deadline && waiting && newest && fixed_window)
		pass("Direction priority preserved.")
	else
		fail("Repress [repressed], tap [deadline], waiting [waiting], newest [newest], window [fixed_window].")
	return TRUE

/datum/unit_test/movement/cancel_tap
	name = "MOVEMENT - Cancelling a displaced tap preserves held keys"

/datum/unit_test/movement/cancel_tap/start_test()
	var/datum/movement_input/keys = new
	keys.press("W", 0)
	keys.press("D", 0.25)
	keys.release("D")
	var/queued = keys.next_key(0.5) == "D"
	keys.clear_tap()
	var/resumed = keys.next_key(0.5) == "W"
	keys.release("W")
	var/cancelled = !keys.next_key(0.75)
	keys.press("A", 0.75)
	keys.release("A")
	var/fresh = keys.next_key(1) == "A"
	qdel(keys)
	if(queued && resumed && cancelled && fresh)
		pass("Held keys preserved.")
	else
		fail("Unexpected input after cancelling a queued tap.")
	return TRUE

/datum/unit_test/movement/grab_states
	name = "MOVEMENT - Independent holds, targets, ownership and release"

/datum/unit_test/movement/grab_states/start_test()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/A = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/B = new(get_step(site, SOUTH), SPECIES_HUMAN)
	var/mob/living/carbon/human/C = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/D = new(get_step(site, NORTH), SPECIES_HUMAN)
	for(var/mob/living/carbon/human/H in list(A, B, C, D))
		H.zone_sel = new /obj/screen/zone_sel(null)
		H.zone_sel.selecting = BP_CHEST
		H.a_intent = I_HELP
		H.skillset.skill_list[SKILL_COMBAT] = SKILL_TRAINED
		H.skillset.skill_list[SKILL_VIGOR] = SKILL_TRAINED
	var/obj/item/grab/normal/first = new(A, B)
	var/obj/item/grab/normal/second = new(C, D)
	var/passive = !B.controlled_by_grab() && first.current_grab.get_break_chance(B, A, first) == 60
	first.upgrade(TRUE)
	second.upgrade(TRUE)
	var/firm = B.controlled_by_grab(A) && !B.controlled_by_grab(C) && first.current_grab.get_break_chance(B, A, first) == 40
	first.upgrade(TRUE)
	second.upgrade(TRUE)
	D.stat = UNCONSCIOUS
	second.current_grab.process_effect(second)
	var/isolated = A.shield_grab() == first && first.force_stand() && !C.shield_grab() && !second.force_stand()
	first.current_grab.process_effect(first)
	isolated = isolated && !second.shield_assailant() && !second.force_stand() && !first.rescue_chance(C)
	var/resistance = first.current_grab.get_break_chance(B, A, first) == 3 && second.current_grab.get_break_chance(D, C, second) == 0
	A.skillset.skill_list[SKILL_COMBAT] = SKILL_EXPERIENCED
	resistance = resistance && first.current_grab.get_break_chance(B, A, first) == 1
	var/obj/item/gun/gun = new(site)
	var/obj/item/projectile/shot = new(site)
	shot.damage = 10
	gun.process_point_blank(shot, C, B)
	var/ownership = shot.damage == 10 && B.has_danger_grab(A) && !B.has_danger_grab(C)
	gun.process_point_blank(shot, A, B)
	ownership = ownership && shot.damage == 20
	qdel(gun)
	qdel(shot)
	first.on_target_change(null, BP_CHEST, "missing")
	var/valid = first.target_zone == BP_CHEST && first.can_absorb()
	first.on_target_change(null, BP_CHEST, BP_L_FOOT)
	valid = valid && first.current_grab.state_name == NORM_AGGRESSIVE && !first.can_absorb() && !first.shield_assailant() && !B.restrained()
	first.downgrade()
	first.downgrade()
	var/released = QDELETED(first) && !length(B.grabbed_by)
	var/obj/item/grab/normal/self = new(A, A)
	if(!QDELETED(self))
		self.upgrade(TRUE)
		self.upgrade(TRUE)
	var/self_safe = !QDELETED(self) && self.current_grab.state_name == NORM_PASSIVE && !A.shield_grab()
	qdel(self)
	qdel(second)
	qdel(A)
	qdel(B)
	qdel(C)
	qdel(D)
	if(passive && firm && isolated && resistance && ownership && valid && released && self_safe)
		pass("Grips remained independent.")
	else
		fail("Passive [passive], firm [firm], isolation [isolated], resistance [resistance], owner [ownership], targets [valid], release [released], self [self_safe].")
	return TRUE

/datum/unit_test/movement/grab_interruption
	name = "MOVEMENT - Delayed actions are bound to their original hold"

/datum/unit_test/movement/grab_interruption/start_test()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/A = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/B = new(get_step(site, SOUTH), SPECIES_HUMAN)
	A.zone_sel = new /obj/screen/zone_sel(null)
	A.zone_sel.selecting = BP_CHEST
	B.a_intent = I_HURT
	var/obj/item/grab/normal/G = new(A, B)
	var/contested = G.current_grab.state_name == NORM_STRUGGLE && !B.controlled_by_grab()
	B.a_intent = I_HELP
	var/original = G.revision
	G.Process()
	var/version = G.revision
	var/early = G.current_grab.state_name
	G.resist_struggle(original)
	sleep(25)
	var/stable = !QDELETED(G) && G.current_grab.state_name == NORM_AGGRESSIVE && G.revision == version
	var/interrupted = FALSE
	if(stable)
		spawn(2)
			if(!QDELETED(G))
				G.on_target_change(null, BP_CHEST, BP_L_ARM)
		interrupted = !G.timed_action(6) && !G.attacking && G.target_zone == BP_L_ARM
	qdel(A)
	qdel(B)
	if(contested && early == NORM_AGGRESSIVE && stable && interrupted)
		pass("New hold unaffected.")
	else
		fail("Contested [contested], early [early] at [version], stable [stable], interrupted [interrupted].")
	return TRUE

/datum/unit_test/movement/grab_attacks
	name = "MOVEMENT - Grab attacks require the correct attacker, grip and weapon"

/datum/unit_test/movement/grab_attacks/start_test()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/A = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/B = new(get_step(site, SOUTH), SPECIES_HUMAN)
	var/mob/living/carbon/human/C = new(site, SPECIES_HUMAN)
	for(var/mob/living/carbon/human/H in list(A, C))
		H.zone_sel = new /obj/screen/zone_sel(null)
		H.zone_sel.selecting = BP_HEAD
		H.a_intent = I_HURT
	B.a_intent = I_HELP
	var/obj/item/grab/normal/G = new(A, B)
	var/datum/unarmed_attack/stomp/stomp = new
	B.lying = TRUE
	var/stomps = !stomp.is_usable(A, B, BP_HEAD) && stomp.is_usable(C, B, BP_HEAD)
	B.lying = FALSE
	qdel(stomp)
	var/obj/item/knife = new(site)
	knife.force = 4
	knife.edge = TRUE
	knife.damtype = DAMAGE_BRUTE
	A.hand = !A.hand
	A.put_in_active_hand(knife)
	var/passive = !G.resolve_item_attack(A, knife, BP_HEAD)
	G.upgrade(TRUE)
	var/obj/item/other = new(site)
	other.force = 4
	other.edge = TRUE
	other.damtype = DAMAGE_BRUTE
	C.put_in_active_hand(other)
	var/obj/item/organ/external/head/head = B.get_organ(BP_HEAD)
	var/outsider = !G.resolve_item_attack(C, other, BP_HEAD) && !head.brute_dam
	spawn(2)
		A.drop_from_inventory(knife)
	var/cancelled = G.resolve_item_attack(A, knife, BP_HEAD) && !G.attacking && !head.brute_dam
	A.put_in_active_hand(knife)
	var/owner = G.resolve_item_attack(A, knife, BP_HEAD) && !G.attacking && head.brute_dam > 0
	qdel(knife)
	qdel(other)
	qdel(A)
	qdel(B)
	qdel(C)
	if(stomps && passive && outsider && cancelled && owner)
		pass("Grip and weapon required.")
	else
		fail("Stomps [stomps], passive [passive], outsider [outsider], cancelled [cancelled], owner [owner].")
	return TRUE

/datum/unit_test/movement/grab_hands
	name = "MOVEMENT - Shields and throws check both hands"

/datum/unit_test/movement/grab_hands/start_test()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/A = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/B = new(get_step(site, SOUTH), SPECIES_HUMAN)
	var/mob/living/carbon/human/C = new(get_step(site, NORTH), SPECIES_HUMAN)
	A.zone_sel = new /obj/screen/zone_sel(null)
	A.zone_sel.selecting = BP_CHEST
	A.hand = TRUE
	B.a_intent = I_HELP
	C.a_intent = I_HELP
	var/obj/item/grab/normal/first = new(A, B)
	var/loose = first.rescue_chance(C)
	first.upgrade(TRUE)
	var/firm = first.rescue_chance(C)
	A.hand = FALSE
	var/obj/item/grab/normal/second = new(A, C)
	second.upgrade(TRUE)
	second.upgrade(TRUE)
	var/blocked = A.shield_grab() == second && !B.dislodge_grabs(A, TRUE) && first.held_by(A) && second.held_by(A)
	var/thrown = second.throw_held() == C
	var/retained = QDELETED(second) && !QDELETED(first) && first.held_by(A) && B.controlled_by_grab(A)
	qdel(A)
	qdel(B)
	qdel(C)
	if(loose > firm && blocked && thrown && retained)
		pass("Unrelated grip preserved.")
	else
		fail("Loose [loose], firm [firm], blocked [blocked], threw [thrown], retained [retained].")
	return TRUE

/datum/unit_test/movement/dexterity_hazards
	name = "MOVEMENT - Dexterity against traps, bites and grabs"

/datum/unit_test/movement/dexterity_hazards/start_test()
	var/turf/T = get_safe_turf()
	var/list/errors = list()
	var/mob/living/carbon/human/H = new(T, SPECIES_HUMAN)
	H.move_intent = GET_SINGLETON(/singleton/move_intent/run)
	H.skillset.skill_list[SKILL_DEXTERITY] = SKILL_TRAINED
	var/obj/item/beartrap/trap = new(T)
	trap.deployed = TRUE
	if(H.evade_hazard(trap, 14, 13) || !H.evade_hazard(trap, 14, 14) || H.evade_hazard(trap, 15, 14))
		errors += "thresholds at [H.get_attribute(SKILL_DEXTERITY)] Dexterity"
	if(H.evade_grapple(null, 14, 20) || H.evade_grapple(null, 20, 14) || !H.evade_grapple(null, 15, 15))
		errors += "grapple needs both Dexterity rolls"
	var/obj/item/clothing/head/helmet/pilgrimhelm/poweredhelm/helm = new(T)
	H.equip_to_slot(helm, slot_head)
	if(H.evade_hazard(trap, 14, 14) || !H.evade_hazard(trap, 14, 15))
		errors += "helmet at [H.get_attribute(SKILL_DEXTERITY)] Dexterity"
	H.unEquip(helm)
	qdel(helm)
	H.set_attribute_modifier("test", list(SKILL_DEXTERITY = 30))
	trap.Crossed(H)
	if(!trap.deployed || trap.buckled_mob)
		errors += "avoided trap fired"
	var/obj/structure/nurgle/maw/maw = new(T)
	maw.Crossed(H)
	if(maw.buckled_mob || H.getBruteLoss())
		errors += "avoided maw bit"
	var/mob/living/simple_animal/xenoflora/vine/vine = new(get_step(T, NORTH))
	vine.strike(H)
	if(vine.grip)
		errors += "avoided vine held"
	var/obj/item/natural_weapon/bite/jaws = new(vine)
	if(jaws.resolve_attackby(H, vine) || H.getBruteLoss())
		errors += "avoided bite hit"
	var/mob/living/carbon/human/A = new(get_step(T, EAST), SPECIES_HUMAN)
	A.zone_sel = new /obj/screen/zone_sel(null)
	A.zone_sel.selecting = BP_CHEST
	if(A.species.attempt_grab(A, H) || length(H.grabbed_by))
		errors += "avoided grab held"
	var/mob/living/simple_animal/hostile/retaliate/giant_crab/crab = new(get_step(T, WEST))
	crab.ai_holder.target = H
	crab.last_special_attack = world.time - crab.special_attack_cooldown
	crab.ai_holder.engage_target()
	if(crab.victim || crab.can_special_attack(H))
		errors += "avoided pincer held or lacked cooldown"
	H.stunned = 2
	crab.last_special_attack = world.time - crab.special_attack_cooldown
	crab.ai_holder.engage_target()
	if(crab.victim != H)
		errors += "pincer missed stunned victim"
	crab.release_grab()
	qdel(crab)
	if(H.evade_hazard(trap, 14, 20) || H.evade_grapple(null, 20, 20))
		errors += "stunned dodge"
	trap.Crossed(H)
	if(trap.deployed)
		errors += "trap failed to fire"
	qdel(trap)
	qdel(maw)
	qdel(jaws)
	qdel(vine)
	qdel(A)
	qdel(H)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Dexterity checked.")
	return TRUE

/datum/unit_test/movement/armour_dexterity
	name = "MOVEMENT - Armour affects Dexterity once per worn piece"

/datum/unit_test/movement/armour_dexterity/start_test()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	H.skillset.skill_list[SKILL_DEXTERITY] = SKILL_TRAINED
	var/obj/item/clothing/suit/armor/ancientpowerarmor/paladin/S = new(site)
	var/obj/item/clothing/head/helmet/pilgrimhelm/poweredhelm/paladin/helm = new(site)
	var/obj/item/clothing/suit/armor/grim/light/light = new(site)
	var/obj/item/clothing/head/helmet/flak/flak = new(site)
	var/list/errors = list()
	H.equip_to_slot(light, slot_wear_suit)
	H.equip_to_slot(flak, slot_head)
	if(H.get_attribute(SKILL_DEXTERITY) != 10 || H.get_projectile_evasion())
		errors += "light kit gave [H.get_attribute(SKILL_DEXTERITY)] Dexterity"
	H.unEquip(light)
	H.unEquip(flak)
	var/obj/item/clothing/head/helmet/flak/heavy/reinforced = new(site)
	H.equip_to_slot(reinforced, slot_head)
	if(H.get_attribute(SKILL_DEXTERITY) != 9)
		errors += "reinforced flak at [reinforced.armor_durability()] durability gave [H.get_attribute(SKILL_DEXTERITY)] Dexterity"
	H.unEquip(reinforced)
	qdel(reinforced)
	var/obj/item/clothing/head/vanhelm/vanguard = new(site)
	H.equip_to_slot(vanguard, slot_head)
	if(H.get_attribute(SKILL_DEXTERITY) != 8)
		errors += "Vanguard at [vanguard.armor_durability()] durability gave [H.get_attribute(SKILL_DEXTERITY)] Dexterity"
	H.unEquip(vanguard)
	qdel(vanguard)
	H.equip_to_slot(S, slot_wear_suit)
	if(H.get_attribute(SKILL_DEXTERITY) != 9)
		errors += "chest gave [H.get_attribute(SKILL_DEXTERITY)] Dexterity"
	H.equip_to_slot(helm, slot_head)
	if(H.get_attribute(SKILL_DEXTERITY) != 7 || H.get_projectile_evasion())
		errors += "full kit gave [H.get_attribute(SKILL_DEXTERITY)] Dexterity and [H.get_projectile_evasion()] evasion"
	for(var/hit = 1 to 4)
		var/list/wear = list()
		H.modify_damage_by_armor(BP_CHEST, 200, DAMAGE_BRUTE, DAMAGE_FLAG_BULLET, H, 200, TRUE, wear)
		H.modify_damage_by_armor(BP_HEAD, 200, DAMAGE_BRUTE, DAMAGE_FLAG_BULLET, H, 200, TRUE, wear)
		commit_armor_wear(wear)
		var/expected = hit < 3 ? 1 : (hit == 3 ? 0.8 : 0.65)
		if(S.armor_effectiveness() != expected || helm.armor_effectiveness() != expected || H.get_attribute(SKILL_DEXTERITY) != 7)
			errors += "hit [hit] gave [S.armor_effectiveness()]/[helm.armor_effectiveness()] protection and [H.get_attribute(SKILL_DEXTERITY)] Dexterity"
	H.set_attribute_modifier("test", list(SKILL_DEXTERITY = 4))
	H.unEquip(S)
	if(H.get_attribute(SKILL_DEXTERITY) != 12 || abs(H.get_projectile_evasion() - 0.3) > 0.001)
		errors += "helmet gave [H.get_attribute(SKILL_DEXTERITY)] Dexterity and [H.get_projectile_evasion()] evasion"
	H.unEquip(helm)
	if(H.get_attribute(SKILL_DEXTERITY) != 14)
		errors += "removing kit left [H.get_attribute(SKILL_DEXTERITY)] Dexterity"
	qdel(light)
	qdel(flak)
	qdel(S)
	qdel(helm)
	qdel(H)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Armour checked.")
	return TRUE

/datum/unit_test/movement/shot_deflection
	name = "MOVEMENT - Powered armour shot deflection"

/datum/unit_test/movement/shot_deflection/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/obj/item/projectile/P = new(site)
	P.starting = get_step(get_step(site, WEST), WEST)
	P.original = H
	P.damage = 40
	H.toggle_shot_deflection()
	if(H.deflect_shots || H.shot_deflection_chance(P))
		errors += "unarmoured guard"
	var/obj/item/clothing/suit/armor/tau/S = new(site)
	H.equip_to_slot(S, slot_wear_suit)
	H.toggle_shot_deflection()
	var/chance = H.shot_deflection_chance(P)
	if(!chance || H.guard_shot(P, 40, 1) != 20 || H.guard_shot(P, 40, 100) != 40 || P.damage != 40)
		errors += "stationary guard [chance] or damage"
	H.combat_mode = TRUE
	if(abs(H.shot_deflection_chance(P) - chance - 3) > 0.001)
		errors += "combat evasion [H.shot_deflection_chance(P)] from [chance]"
	H.last_successful_step = world.time
	H.last_move = NORTH
	H.voluntary_step = TRUE
	if(P.movement_miss_modifier(H, TRUE) != -5)
		errors += "sidestep stacked with guard"
	P.spell_projectile = TRUE
	if(P.spell_dodge_chance(H) || !H.shot_deflection_chance(P))
		errors += "small spell"
	P.large_spell = TRUE
	if(H.shot_deflection_chance(P))
		errors += "large spell"
	P.large_spell = FALSE
	P.spell_projectile = FALSE
	H.lying = TRUE
	if(H.shot_deflection_chance(P))
		errors += "prone guard"
	H.lying = FALSE
	P.starting = site
	if(H.shot_deflection_chance(P))
		errors += "contact shot"
	H.toggle_shot_deflection()
	if(H.deflect_shots || P.movement_miss_modifier(H, TRUE) <= 0)
		errors += "failed to resume dodging"
	H.toggle_shot_deflection()
	H.drop_from_inventory(S)
	if(H.deflect_shots || (/mob/living/carbon/human/proc/toggle_shot_deflection in H.verbs))
		errors += "guard after removal"
	qdel(S)
	qdel(P)
	qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Guard checked.")
	return TRUE

/datum/unit_test/movement/shot_direction
	name = "MOVEMENT - Evasion follows the shot and requires a voluntary sidestep"

/datum/unit_test/movement/shot_direction/start_test()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/obj/item/projectile/P = new(site)
	P.trajectory = new
	P.trajectory.offset_x = 1
	P.trajectory.offset_y = 0.1
	H.skillset.skill_list[SKILL_DEXTERITY] = SKILL_EXPERIENCED
	H.last_successful_step = world.time
	H.voluntary_step = TRUE
	H.last_move = EAST
	var/along = P.movement_miss_modifier(H, TRUE) == 1.25
	H.last_move = WEST
	along = along && P.movement_miss_modifier(H, TRUE) == 2.5
	H.last_move = NORTH
	var/lateral = P.movement_miss_modifier(H, TRUE) == 8 && P.movement_miss_modifier(H, FALSE) == 5
	H.voluntary_step = FALSE
	var/forced = P.movement_miss_modifier(H, TRUE) == 5
	H.voluntary_step = TRUE
	var/obj/item/heavy = new(site)
	heavy.held_evasion = -8
	H.put_in_active_hand(heavy)
	var/penalty = P.movement_miss_modifier(H, TRUE) == 0
	H.last_successful_step = world.time - 5
	var/expired = P.movement_miss_modifier(H, TRUE) == 0
	qdel(heavy)
	qdel(H)
	qdel(P)
	if(along && lateral && forced && penalty && expired)
		pass("Only voluntary sidesteps counted.")
	else
		fail("Along [along], lateral [lateral], forced [forced], penalty [penalty], expired [expired].")
	return TRUE

/datum/unit_test/movement/same_tile_grab
	name = "MOVEMENT - Same-tile grabs share the assailant's glide"

/datum/unit_test/movement/same_tile_grab/start_test()
	var/turf/start = get_safe_turf()
	var/mob/living/carbon/human/leader = new(start, SPECIES_HUMAN)
	var/mob/living/carbon/human/target = new(get_step(start, SOUTH), SPECIES_HUMAN)
	leader.zone_sel = new /obj/screen/zone_sel(null)
	var/obj/item/grab/normal/grab = new(leader, target)
	if(!QDELETED(grab))
		grab.current_grab = all_grabstates[NORM_NECK]
		grab.adjust_position()
		leader.add_movement_modifier("grab_test", 2)
		leader.SelfMove(NORTH)
	if(leader.loc == get_step(start, NORTH) && target.loc == leader.loc && leader.glide_size != initial(leader.glide_size) && target.glide_size == leader.glide_size)
		pass("Glide speeds matched.")
	else
		fail("Same-tile grab did not preserve the leader's glide.")
	qdel(leader)
	qdel(target)
	return TRUE

/datum/unit_test/movement/step_glide
	name = "MOVEMENT - Glide follows tick timing and clears on forced movement"

/datum/unit_test/movement/step_glide/start_test()
	var/turf/start = get_safe_turf()
	var/obj/test/mover = new(get_step(start, NORTH), 1)
	var/original = mover.glide_size
	mover.apply_step_glide(start, 5.2 * world.tick_lag)
	var/aligned = abs(mover.glide_size - world.icon_size / 6) < 0.001
	mover.forceMove(start)
	var/restored = mover.glide_size == original
	mover.apply_step_glide(start, 12 * world.tick_lag)
	var/stationary = mover.glide_size == original
	qdel(mover)
	if(aligned && restored && stationary)
		pass("Glide reset on forced movement.")
	else
		fail("Incorrect glide after a fractional, forced or blocked move.")
	return TRUE
#endif

/datum/unit_test/movement/grab_group
	name = "MOVEMENT - Grab groups move once and blocked steps preserve holds"

/datum/unit_test/movement/grab_group/start_test()
	var/turf/start = get_safe_turf()
	var/turf/front = get_step(start, NORTH)
	var/mob/living/carbon/human/leader = new(start, SPECIES_HUMAN)
	var/mob/living/carbon/human/left = new(get_step(start, WEST), SPECIES_HUMAN)
	var/mob/living/carbon/human/right = new(get_step(start, EAST), SPECIES_HUMAN)
	leader.zone_sel = new /obj/screen/zone_sel(null)
	var/obj/item/grab/normal/first = new(leader, left)
	leader.hand = !leader.hand
	var/obj/item/grab/normal/second = new(leader, right)
	var/formed = !QDELETED(first) && !QDELETED(second)
	if(formed)
		leader.SelfMove(NORTH)
	sleep(world.tick_lag)
	var/moved = leader.loc == front && left.loc == get_step(front, WEST) && right.loc == get_step(front, EAST)
	var/restored = !leader.other_mobs && !left.other_mobs && !right.other_mobs
	var/voluntary = leader.voluntary_step && !left.voluntary_step && !right.voluntary_step && !isnull(right.last_successful_step)
	qdel(left)
	qdel(right)
	qdel(leader)

	leader = new(start, SPECIES_HUMAN)
	left = new(get_step(start, SOUTH), SPECIES_HUMAN)
	leader.zone_sel = new /obj/screen/zone_sel(null)
	first = new(leader, left)
	var/obj/test/wall = new(front, 1)
	wall.density = TRUE
	wall.anchored = TRUE
	if(!QDELETED(first))
		first.current_grab = all_grabstates[NORM_KILL]
		first.adjust_position()
		leader.SelfMove(NORTH)
	var/blocked = leader.loc == start && !leader.voluntary_step && !QDELETED(first) && first.current_grab == all_grabstates[NORM_KILL]
	qdel(wall)
	var/advanced = FALSE
	if(blocked)
		var/datum/movement_handler/mob/movement/handler = leader.GetMovementHandler(/datum/movement_handler/mob/movement)
		handler.DoMove(NORTH, leader)
		advanced = leader.loc == front && left.loc == front && !QDELETED(first) && first.current_grab == all_grabstates[NORM_NECK]
	qdel(left)
	qdel(leader)
	if(formed && moved && restored && voluntary && blocked && advanced)
		pass("Collision flags restored.")
	else
		fail("Formed [formed], moved [moved], restored [restored], voluntary [voluntary], blocked [blocked], advance [advanced].")
	return TRUE

/datum/unit_test/movement/relays
	name = "MOVEMENT - Wheelchair grip and vent traversal"

/datum/unit_test/movement/relays/start_test()
	var/turf/start = get_safe_turf()
	var/turf/front = get_step(start, NORTH)
	var/mob/living/carbon/human/H = new(start, SPECIES_HUMAN)
	var/obj/structure/bed/chair/wheelchair/first = new(front)
	var/obj/structure/bed/chair/wheelchair/second = new(get_step(start, EAST))
	first.CtrlClick(H)
	second.CtrlClick(H)
	var/switched = !first.pulling && second.pulling == H && H.pulledby == second
	H.forceMove(get_step(start, WEST))
	second.relaymove(H, NORTH)
	var/released = !H.pulledby && !second.pulling && !second.driving && second.loc == get_step(start, EAST)
	qdel(first)
	qdel(second)

	var/obj/machinery/atmospherics/entry = new(start)
	var/obj/machinery/atmospherics/next = new(front)
	H.forceMove(entry)
	entry.ventcrawl_to(H, next, NORTH)
	var/travelled = H.loc == next
	next.ventcrawl_to(H, entry, DOWN)
	var/throttled = H.loc == next
	qdel(H)
	qdel(next)
	qdel(entry)
	if(switched && released && travelled && throttled)
		pass("Second vent step blocked.")
	else
		fail("Switch [switched], release [released], travel [travelled], cooldown [throttled].")
	return TRUE

/datum/unit_test/movement/grab_chain
	name = "MOVEMENT - Chained grabs follow once"

/datum/unit_test/movement/grab_chain/start_test()
	var/turf/start = get_safe_turf()
	var/mob/living/carbon/human/A = new(get_step(start, NORTH), SPECIES_HUMAN)
	var/mob/living/carbon/human/B = new(start, SPECIES_HUMAN)
	var/mob/living/carbon/human/C = new(get_step(start, SOUTH), SPECIES_HUMAN)
	A.zone_sel = new /obj/screen/zone_sel(null)
	B.zone_sel = new /obj/screen/zone_sel(null)
	var/obj/item/grab/normal/tail = new(B, C)
	var/obj/item/grab/normal/head = new(A, B)
	var/turf/front = get_step(A, NORTH)
	A.SelfMove(NORTH)
	sleep(world.tick_lag)
	if(A.loc == front && B.loc == get_step(start, NORTH) && C.loc == start && !QDELETED(tail) && !QDELETED(head))
		pass("One step each.")
	else
		fail("Chained grab moved incorrectly or broke.")
	qdel(C)
	qdel(B)
	qdel(A)
	return TRUE

/datum/unit_test/movement/swap
	name = "MOVEMENT - Reciprocal collisions and stale swaps"

/datum/unit_test/movement/swap/start_test()
	var/turf/start = get_safe_turf()
	var/turf/front = get_step(start, NORTH)
	var/mob/living/carbon/human/A = new(start, SPECIES_HUMAN)
	var/mob/living/carbon/human/B = new(front, SPECIES_HUMAN)
	A.a_intent = I_HELP
	B.a_intent = I_HELP
	B.mob_bump_flag = HEAVY
	B.mob_swap_flags = HEAVY
	var/rejected = !A.can_move_mob(B, TRUE)
	B.mob_swap_flags = HUMAN
	var/accepted = A.can_move_mob(B, TRUE)
	B.mob_bump_flag = HUMAN
	A.SelfMove(NORTH)
	B.SelfMove(SOUTH)
	sleep(world.tick_lag)
	var/swapped = A.loc == front && B.loc == start && A.voluntary_step != B.voluntary_step
#ifdef SMOOTH_MOVEMENT
	swapped = swapped && A.glide_size == B.glide_size
#endif
	A.Bump(B, TRUE)
	var/turf/exit = get_step(start, SOUTH)
	B.forceMove(exit)
	sleep(world.tick_lag)
	var/stale = A.loc == front && B.loc == exit && isnull(B.last_successful_step) && !B.voluntary_step
	qdel(A)
	qdel(B)
	if(rejected && accepted && swapped && stale)
		pass("One valid swap.")
	else
		fail("Rejected [rejected], accepted [accepted], swap [swapped], stale [stale].")
	return TRUE

/datum/unit_test/movement/hauling
	name = "MOVEMENT - Strength and Vigor reduce cargo and drag delay"

/datum/unit_test/movement/hauling/start_test()
	var/list/errors = list()
	var/turf/start = get_safe_turf()
	var/mob/living/carbon/human/H = new(start, SPECIES_HUMAN)
	var/mob/living/carbon/human/B = new(get_step(start, NORTH), SPECIES_HUMAN)
	var/obj/item/storage/backpack/pack = new(start)
	H.equip_to_slot(pack, slot_back)
	H.skillset.skill_list[SKILL_STRENGTH] = SKILL_TRAINED
	H.skillset.skill_list[SKILL_VIGOR] = SKILL_TRAINED
	var/walk = /singleton/move_intent/walk
	var/bare = H.movement_delay(walk)
	pack.adjust_haul_weight(10)
	var/cargo = H.movement_delay(walk) - bare
	H.pulling = B
	B.pulledby = H
	var/drag = H.movement_delay(walk) - bare - cargo
	if(cargo <= 0 || abs(drag - 1.75) > 0.001)
		errors += "Trained cargo [cargo], drag [drag]"
	var/previous = 2
	for(var/score = 2 to 40)
		H.set_attribute_modifier("haul_test", list(SKILL_STRENGTH = score - 10, SKILL_VIGOR = score - 10))
		var/ratio = H.hauling_delay(TRUE)
		if(ratio >= previous || ratio <= 0)
			errors += "Load at [score] changed from [previous] to [ratio]"
		previous = ratio
		if(score >= 10 && abs(H.movement_delay(walk) - bare - (cargo + drag) * ratio) > 0.001)
			errors += "Combined load at [score]"
		if(score == 22 && abs(ratio - 0.55) > 0.001)
			errors += "Legend multiplier [ratio]"
	if(abs(previous - 0.10) > 0.001)
		errors += "Maximum multiplier [previous]"
	H.set_attribute_modifier("haul_test", list(SKILL_VIGOR = 8))
	var/vigor = H.hauling_delay(TRUE)
	H.set_attribute_modifier("haul_test", list(SKILL_STRENGTH = 8))
	if(abs(vigor - 0.85) > 0.001 || H.hauling_delay(TRUE) != vigor)
		errors += "Uneven contributions at [vigor]"
	B.release_puller()
	pack.adjust_haul_weight(-10)
	if(abs(H.movement_delay(walk) - bare) > 0.001)
		errors += "Unloaded movement changed"
	qdel(B)
	qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Load scaling matched.")
	return TRUE

/datum/unit_test/movement/equipment
	name = "MOVEMENT - Weakness affects load without disarming either hand"

/datum/unit_test/movement/equipment/start_test()
	var/mob/living/carbon/human/H = new(get_safe_turf(), SPECIES_HUMAN)
	var/obj/item/light = new(H)
	var/obj/item/heavy = new(H)
	heavy.str_requirement = 1
	H.skillset.skill_list[SKILL_COMBAT] = SKILL_BASIC
	H.put_in_active_hand(light)
	var/accepted = H.put_in_inactive_hand(heavy)
	H.set_attribute_modifier("drain", list(SKILL_STRENGTH = -10))
	H.movement_delay()
	var/retained = H.get_active_hand() == light && H.get_inactive_hand() == heavy
	var/usable = H.can_handle_equipment(heavy) && H.heavy_equipment_delay() == 0.5
	qdel(H)
	if(accepted && retained && usable)
		pass("Both hands unchanged.")
	else
		fail("Accepted [accepted], retained [retained], usable [usable].")
	return TRUE

/datum/unit_test/movement/force_move_shall_trigger_crossed_when_entering_turf
	name = "MOVEMENT - Force Move Shall Trigger Crossed When Entering Turf"

/datum/unit_test/movement/force_move_shall_trigger_crossed_when_entering_turf/start_test()
	var/turf/start = get_safe_turf()
	var/turf/target = get_step(start, NORTH)

	var/obj/mover = new /obj/test(start, 1)
	var/obj/test/crossed_obj/crossed = new(target, 1)

	mover.forceMove(target)

	if(!crossed.crossers)
		fail("The target object was never crossed.")
	else if(length(crossed.crossers) != 1)
		fail("The target object was crossed [length(crossed.crossers)] times, expected 1.")
	else
		pass("The target was crossed 1 time.")

	qdel(mover)
	qdel(crossed)
	return TRUE

/datum/unit_test/movement/force_move_shall_trigger_entered
	name = "MOVEMENT - Force Move Shall Trigger Entered"

/datum/unit_test/movement/force_move_shall_trigger_entered/start_test()
	var/turf/start = get_safe_turf()
	var/obj/mover = new /obj/test(start, 1)
	var/obj/test/entered_obj/target = new(start, 1)

	mover.forceMove(target)

	if(!target.enterers)
		fail("The target object was never entered.")
	else if(length(target.enterers) != 1)
		fail("The target object was entered [length(target.enterers)] times, expected 1.")
	else
		pass("The target was entered 1 time.")

	qdel(mover)
	qdel(target)
	return TRUE

/obj/test/crossed_obj
	var/list/crossers

/obj/test/crossed_obj/Crossed(crosser)
	if(!crossers)
		crossers = list()
	crossers += crosser

/obj/test/entered_obj
	var/list/enterers

/obj/test/entered_obj/Entered(enterer)
	if(!enterers)
		enterers = list()
	enterers += enterer

/datum/unit_test/movement/auspecs
	name = "MOVEMENT - Auspecs motion, coverage, network and shared cooldown"

/datum/unit_test/movement/auspecs/start_test()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	H.mind = new("auspecs_test")
	H.mind.current = H
	var/mob/living/simple_animal/contact = new(get_step(site, EAST))
	var/obj/item/device/auspecs/basic = new(site)
	var/obj/item/device/auspecs/tactical/tactical = new(site)
	H.put_in_active_hand(basic)
	H.put_in_inactive_hand(tactical)
	var/held = H.auspecs_range(basic) == 8 && H.auspecs_range(tactical) == 11
	var/filters = !(contact.loc in H.auspecs_contacts(8)) && H.can_tag_auspecs(basic, contact)
	contact.record_step(site)
	filters = filters && (contact.loc in H.auspecs_contacts(8))
	H.mind.auspecs_network = list(weakref(contact))
	filters = filters && !(contact.loc in H.auspecs_contacts(11))
	H.mind.auspecs_network = null
	contact.last_successful_step = world.time - 3 SECONDS
	filters = filters && !(contact.loc in H.auspecs_contacts(8))
	var/coverage = TRUE
	for(var/distance in list(8, 9, 11, 12, 14, 15))
		contact.forceMove(locate(site.x + distance, site.y, site.z))
		contact.record_step(get_step(contact, WEST))
		for(var/radius in list(8, 11, 14))
			if((contact.loc in H.auspecs_contacts(radius)) != (distance <= radius))
				coverage = FALSE
	var/obj/screen/auspecs/scope = new
	scope.display(H, tactical, 11, list(site))
	scope.ImmediateOverlayUpdate()
	var/list/crowd = list()
	for(var/x = 2 to 7)
		for(var/y = 2 to 7)
			crowd += locate(site.x + x, site.y + y, site.z)
	crowd += site
	var/list/blips = H.auspecs_blips(crowd, 8)
	var/icon/grid = icon(scope.icon)
	var/displayed = grid.Width() == 128 && grid.Height() == 144 && length(scope.overlays) == 1 && length(blips) == 32 && (site in blips)
	qdel(scope)
	var/cooldown = H.ping_auspecs(basic) && !H.ping_auspecs(tactical)
	H.drop_from_inventory(basic)
	held = held && !H.auspecs_range(basic)
	qdel(basic)
	qdel(tactical)
	qdel(contact)
	qdel(H.mind)
	qdel(H)
	if(held && filters && coverage && cooldown && displayed)
		pass("Network members excluded.")
	else
		fail("Held [held], filters [filters], coverage [coverage], cooldown [cooldown], display [displayed].")
	return TRUE

/datum/unit_test/movement/auspecs_integrated
	name = "MOVEMENT - Auspecs armour and augmetic activation"

/datum/unit_test/movement/auspecs_integrated/start_test()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	H.mind = new("auspecs_armour_test")
	H.mind.current = H
	var/obj/item/clothing/suit/armor/renegadepowerarmour/militarum/A = new(site)
	H.equip_to_slot(A, slot_wear_suit)
	var/suit = H.armour_auspecs && (H.armour_auspecs in H.actions) && H.auspecs_range(A) == 8
	A.overclock = "Auspecs"
	suit = suit && H.auspecs_range(A) == 10 && H.ping_auspecs(A) && !H.ping_auspecs(A)
	H.next_auspecs_pulse = 0
	A.overclock = null
	A.power_armour_grade = /singleton/power_armour/astartes
	H.update_power_armour()
	suit = suit && H.auspecs_range(A) == 11
	H.drop_from_inventory(A)
	suit = suit && !H.armour_auspecs && !H.auspecs_range(A)
	qdel(A)
	var/obj/item/organ/internal/augment/active/auspecs/I = new(H)
	var/implant = I.replaced(H, H.get_organ(BP_CHEST), TRUE) && H.auspecs_range(I) == 11
	I.attack_self(H)
	implant = implant && I.action?.owner == H && H.next_auspecs_pulse > world.time
	H.install_dice()
	var/obj/item/organ/internal/augment/active/dice/D = H.get_dice()
	var/linked = D && (I in D.panel_items())
	if(D)
		D.disrupt()
		linked = linked && !H.auspecs_range(I)
		D.disabled_until = 0
		linked = linked && H.auspecs_range(I) == 11
	I.removed()
	implant = implant && !I.action && !H.auspecs_range(I)
	qdel(I)
	qdel(H.mind)
	qdel(H)
	if(suit && implant && linked)
		pass("Inactive sensors refused pulses.")
	else
		fail("Suit [suit], implant [implant], interface [linked].")
	return TRUE
