/datum/unit_test/poise
	name = "Combat - Poise and blunt trauma"

/datum/unit_test/poise/start_test()
	var/list/errors = list()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	var/mob/living/carbon/human/A = new(null, SPECIES_ASTARTES)
	var/obj/item/projectile/bullet/bolt/B = new
	var/obj/item/projectile/bullet/rifle/R = new
	var/obj/item/clothing/suit/armor/grim/cadian/carapace/C = new(H)
	H.equip_to_slot_or_del(C, slot_wear_suit)
	A.equip_to_slot_or_del(new /obj/item/clothing/suit/armor/astartes(A), slot_wear_suit)
	H.get_blocked_ratio(BP_CHEST, DAMAGE_BRUTE, B.damage_flags(), B.armor_penetration, B.damage)
	if(H.poise != 100 || H.stamina != 100)
		errors += "preview applied an impact"
	H.apply_damage(B.damage, DAMAGE_BRUTE, BP_CHEST, B.damage_flags(), B, B.armor_penetration, TRUE, damage_scale = 1)
	if(H.poise < 10 || H.poise > 20 || H.stamina >= 100)
		errors += "carapace bolt left [H.poise] poise, [H.stamina] stamina"
	A.apply_damage(R.damage, DAMAGE_BRUTE, BP_CHEST, R.damage_flags(), R, R.armor_penetration, TRUE, damage_scale = 1)
	if(A.poise < 99.75)
		errors += "Astartes FMJ left [A.poise]"
	A.poise = 100
	A.apply_damage(B.damage, DAMAGE_BRUTE, BP_CHEST, B.damage_flags(), B, B.armor_penetration, TRUE, damage_scale = 1)
	if(A.poise < 90 || A.poise > 94)
		errors += "Astartes bolt left [A.poise]"
	var/mob/living/carbon/human/U = new(null, SPECIES_HUMAN)
	U.apply_damage(R.damage, DAMAGE_BRUTE, BP_CHEST, R.damage_flags(), R, R.armor_penetration, TRUE, damage_scale = 1)
	if(U.poise >= 100 || U.stamina != 100)
		errors += "unarmoured hit left [U.poise] and [U.stamina]"
	var/mob/living/carbon/human/P = new(null, SPECIES_HUMAN)
	P.equip_to_slot_or_del(new /obj/item/clothing/suit/armor/grim/cadian/carapace(P), slot_wear_suit)
	var/list/impact = list()
	P.apply_damage(B.damage, DAMAGE_BRUTE, BP_CHEST, B.damage_flags(), B, 200, TRUE, damage_scale = 1, hit_result = impact)
	if(impact["blocked"] || P.poise > 20 || P.stamina != 100)
		errors += "penetration blocked [impact["blocked"]] left [P.poise] and [P.stamina]"
	var/mob/living/carbon/human/F = new(null, SPECIES_HUMAN)
	F.equip_to_slot_or_del(new /obj/item/clothing/suit/armor/grim/cadian/carapace(F), slot_wear_suit)
	impact = list()
	F.apply_damage(30, DAMAGE_BRUTE, BP_CHEST, DAMAGE_FLAG_BULLET, armor_pen = 0, silent = TRUE, damage_scale = 1, hit_result = impact)
	var/obj/item/organ/external/chest = F.get_organ(BP_CHEST)
	var/datum/wound/bruise/W = locate() in chest.wounds
	if(!W || W.bleeding() || chest.brute_dam <= 0 || chest.brute_dam > 2 || impact["blocked"] != 1 || impact["dealt"])
		errors += "stopped shot [chest.brute_dam] brute, [impact["blocked"]] block"
	F.impact_stamina(10)
	F.impact_stamina(10)
	if(F.stamina != 95)
		errors += "stamina budget [F.stamina]"
	F.impact_stamina_costs = null
	F.stamina = 11
	F.impact_stamina(10)
	if(F.stamina != 10)
		errors += "stamina floor [F.stamina]"
	U.lose_poise(100)
	var/first_break = U.poise_break_until
	U.lose_poise(100)
	if(!U.poise_interrupted() || U.poise_break_serial != 1 || U.poise_break_until != first_break)
		errors += "break [U.poise_break_serial] until [U.poise_break_until]"
	U.poise_recovery_at = world.time - 2 SECONDS
	if(U.get_poise() != 30 || U.melee_recovery() != 1.1)
		errors += "recovery [U.poise]"
	U.poise_recovery_at = world.time - 5 SECONDS
	if(U.get_poise() != 100 || U.melee_recovery() != 1)
		errors += "full recovery [U.poise]"
	for(var/atom/movable/thing in list(H, A, U, P, F, B, R))
		qdel(thing)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Impact and recovery matched.")
	return TRUE

/datum/unit_test/poise_actions
	name = "Combat - Poise stages and confirmed hits"

/datum/unit_test/poise_actions/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/mob/living/simple_animal/hostile/daemon/D = new(site)
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/obj/item/projectile/bullet/rifle/R = new(site)
	D.dodgey = 100
	D.bullet_act(R)
	if(D.poise != 100)
		errors += "dodged hit left [D.poise]"
	D.dodgey = 0
	D.bullet_act(R)
	if(D.poise >= 100)
		errors += "daemon ignored direct hit"
	D.lose_poise(55)
	if(D.melee_recovery() != 1.1)
		errors += "daemon recovery [D.melee_recovery()]"
	var/obj/item/gun/projectile/pistol/stub/villiers/G = new(site)
	G.process_accuracy(R, H, D, 2, TRUE)
	var/steady = R.dispersion
	H.lose_poise(30)
	G.process_accuracy(R, H, D, 2, TRUE)
	if(R.dispersion <= steady)
		errors += "follow-up dispersion [steady] to [R.dispersion]"
	G.process_accuracy(R, H, D, 1, TRUE)
	var/first = R.hitchance_mod
	H.lose_poise(50)
	G.process_accuracy(R, H, D, 1, TRUE)
	if(R.hitchance_mod >= first || H.melee_recovery() != 1.2)
		errors += "unsteady accuracy [first] to [R.hitchance_mod], recovery [H.melee_recovery()]"
	H.poise = 100
	H.apply_damage(20, DAMAGE_BRUTE, null, DAMAGE_FLAG_DISPERSED | DAMAGE_FLAG_BULLET, silent = TRUE, damage_scale = 1)
	if(abs(H.poise - (100 - impact_poise_loss(20, 0, 1, BP_CHEST))) > 0.01)
		errors += "split hit left [H.poise]"
	var/before = H.poise
	H.apply_damage(10, DAMAGE_BURN, BP_CHEST, DAMAGE_FLAG_LASER, silent = TRUE)
	if(H.poise != before)
		errors += "laser changed poise [before] to [H.poise]"
	var/obj/screen/poise/meter = new
	meter.refresh(H)
	H.lose_poise(100)
	meter.refresh(H)
	if(meter.last_stage != 5 || meter.last_value || !meter.maptext)
		errors += "broken meter stage [meter.last_stage]"
	qdel(meter)
	qdel(G)
	qdel(R)
	qdel(H)
	qdel(D)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Stages matched.")
	return TRUE

/datum/unit_test/poise_support
	name = "Combat - Concussion, stability and armour wear"

/datum/unit_test/poise_support/start_test()
	var/list/errors = list()
	var/mob/living/carbon/human/A = new(null, SPECIES_ASTARTES)
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	var/obj/item/projectile/bullet/bolt/B = new
	var/obj/item/projectile/bullet/rifle/R = new
	var/obj/item/clothing/suit/armor/astartes/S = new(A)
	var/obj/item/organ/external/chest = A.get_organ(BP_CHEST)
	H.equip_to_slot_or_del(new /obj/item/clothing/suit/armor/grim/cadian/carapace(H), slot_wear_suit)
	A.physical_impact(B.damage, B, chest)
	H.physical_impact(B.damage, B, H.get_organ(BP_CHEST))
	if(A.poise <= H.poise || H.poise != 15)
		errors += "unarmoured Marine [A.poise], carapace [H.poise]"
	A.equip_to_slot_or_del(S, slot_wear_suit)
	var/fresh = A.get_blocked_ratio(BP_CHEST, DAMAGE_BRUTE, B.damage_flags(), B.armor_penetration, B.damage)
	for(var/wear in list(0, 0.65, 1))
		S.armor_wear = wear * S.armor_durability()
		A.poise = 100
		A.physical_impact(B.damage, B, chest)
		A.physical_impact(R.damage, R, chest)
		if(abs(A.poise - 91.8) > 0.01)
			errors += "wear [wear] left [A.poise]"
	if(A.get_blocked_ratio(BP_CHEST, DAMAGE_BRUTE, B.damage_flags(), B.armor_penetration, B.damage) >= fresh)
		errors += "worn plate still blocked [fresh]"
	A.poise = 100
	H.poise = 100
	A.ex_act(EX_ACT_LIGHT, FALSE)
	H.ex_act(EX_ACT_LIGHT, FALSE)
	if(A.poise != 100 || H.poise >= A.poise || H.poise < 95)
		errors += "blast left [A.poise] and [H.poise]"
	var/obj/item/material/twohanded/ravenor/knife/K = new
	var/obj/item/material/twohanded/ravenor/sword/blade = new
	var/obj/item/material/twohanded/ravenor/ogryn_club/club = new
	var/obj/item/material/twohanded/ravenor/axe/thunderhammer/hammer = new
	var/previous = 0
	for(var/obj/item/weapon in list(K, blade, R, club, B, hammer))
		var/loss = impact_poise_loss(40, H.impact_support(), 1, BP_CHEST, weapon)
		if(loss <= previous)
			errors += "[weapon.type] impact [loss] after [previous]"
		previous = loss
	var/obj/item/projectile/bullet/bolt/astartes/heavy/heavy = new
	var/obj/item/projectile/bullet/bpistol/pistol = new
	var/obj/item/projectile/bullet/pistol/auto = new
	var/mob/living/carbon/human/F = new(null, SPECIES_HUMAN)
	F.equip_to_slot_or_del(new /obj/item/clothing/suit/armor/grim/cadian(F), slot_wear_suit)
	var/flak = F.impact_support()
	if(impact_poise_loss(auto.damage, flak, 1, BP_CHEST, auto) != 8 || impact_poise_loss(B.damage, flak, 1, BP_CHEST, B) != 100)
		errors += "flak support [flak]"
	var/marine = A.impact_support()
	if(impact_poise_loss(heavy.damage, marine, A.impact_resistance(), BP_CHEST, heavy) != 25 || impact_poise_loss(pistol.damage, marine, A.impact_resistance(), BP_CHEST, pistol) != 4)
		errors += "heavy bolt or pistol against worn plate"
	var/mob/living/simple_animal/small = new
	small.mob_size = MOB_SMALL
	small.physical_impact(30)
	var/light = small.poise
	small.poise = 100
	small.mob_size = MOB_MEDIUM
	small.physical_impact(30)
	if(light >= small.poise)
		errors += "small [light], medium [small.poise]"
	for(var/atom/movable/thing in list(A, H, B, R, K, blade, club, hammer, small, F, heavy, pistol, auto))
		qdel(thing)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Stability matched.")
	return TRUE

/datum/unit_test/poise_blade
	name = "Combat - Turned blade"

/datum/unit_test/poise_blade/start_test()
	var/mob/living/carbon/human/A = new(null, SPECIES_HUMAN)
	A.equip_to_slot_or_del(new /obj/item/clothing/suit/armor/grim/cadian/carapace(A), slot_wear_suit)
	var/obj/item/material/twohanded/ravenor/knife/K = new
	var/obj/item/organ/external/chest = A.get_organ(BP_CHEST)
	var/list/hit = list()
	var/flags = DAMAGE_FLAG_MELEE | DAMAGE_FLAG_EDGE | DAMAGE_FLAG_SHARP
	A.apply_damage(3, DAMAGE_BRUTE, BP_CHEST, flags, K, 4, TRUE, damage_scale = 1, hit_result = hit)
	var/datum/wound/bruise/W = locate() in chest.wounds
	var/single = W && W.amount == 1 && length(chest.wounds) == 1 && !W.bleeding() && chest.brute_dam > 0 && chest.brute_dam <= 1
	var/resisted = hit["blocked"] >= 0.75 && hit["blocked"] < 1
	var/datum/wound/cut/C = A.apply_damage(3, DAMAGE_BRUTE, BP_L_ARM, flags, K, 200, TRUE, damage_scale = 1)
	if(single && resisted && istype(C))
		pass("One bruise.")
	else
		fail("Block [hit["blocked"]], wounds [length(chest.wounds)], brute [chest.brute_dam], cut [C?.type].")
	qdel(K)
	qdel(A)
	return TRUE

/datum/unit_test/poise_channel
	name = "Combat - Poise interrupts a psychic hold"

/datum/unit_test/poise_channel/proc/break_focus(mob/living/caster)
	caster.lose_poise(100)
	return FALSE

/datum/unit_test/poise_channel/start_test()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/T = new(get_step(site, SOUTH), SPECIES_HUMAN)
	H.psi = new(H)
	H.psi.rating = PSI_RANK_GAMMA
	H.psi.suppressed = FALSE
	H.zone_sel = new /obj/screen/zone_sel(null)
	H.zone_sel.selecting = BP_HEAD
	var/obj/item/grab/normal/grip = new(H, T)
	var/brain = H.getBrainLoss()
	var/ready = H.psi.next_power_use
	var/datum/callback/check = new(src, PROC_REF(break_focus), H)
	var/cast = H.channel_psi_grab(T, BP_HEAD, 1 SECOND, check)
	if(!cast && H.poise_interrupted() && !H.psi.stun && H.getBrainLoss() == brain && H.psi.next_power_use == ready && !grip.attacking)
		pass("No backlash.")
	else
		fail("Cast [cast], poise [H.poise], stun [H.psi.stun], brain [brain] to [H.getBrainLoss()], ready [ready] to [H.psi.next_power_use].")
	qdel(grip)
	qdel(H)
	qdel(T)
	return TRUE

/datum/unit_test/poise_shield
	name = "Combat - Kine Shield ownership"

/datum/unit_test/poise_shield/start_test()
	var/mob/living/carbon/human/A = new(null, SPECIES_HUMAN)
	var/mob/living/carbon/human/B = new(null, SPECIES_HUMAN)
	var/mob/living/carbon/human/T = new(null, SPECIES_HUMAN)
	var/singleton/psionic_power/focused/dome/D = GET_SINGLETON(/singleton/psionic_power/focused/dome)
	var/baseline = T.physiology_multiplier("brute")
	D.apply_effect(A, T, PSI_RANK_DELTA)
	T.lose_poise(100)
	var/protected = T.physiology_multiplier("brute") < baseline
	D.apply_effect(B, T, PSI_RANK_ALPHA)
	A.lose_poise(100)
	var/recast = T.physiology_multiplier("brute") < 0.5
	B.lose_poise(100)
	var/removed = T.physiology_multiplier("brute") == baseline && !T.physiology_modifiers?["psi_[D.type]"]
	T.poise = 1
	T.poise_break_until = 0
	D.apply_effect(T, T, PSI_RANK_ALPHA)
	var/obj/item/organ/external/hand = T.get_organ(BP_L_HAND)
	var/expected = round(20 * T.physiology_multiplier("brute") * hand.get_brute_mod(DAMAGE_FLAG_BULLET) * T.incoming_damage_multiplier(), 0.1)
	T.apply_damage(20, DAMAGE_BRUTE, BP_L_HAND, DAMAGE_FLAG_BULLET, silent = TRUE, damage_scale = 1)
	var/actual = hand.brute_dam
	var/self_break = !T.poise && T.physiology_multiplier("brute") == baseline && abs(actual - expected) < 0.01
	qdel(A)
	qdel(B)
	qdel(T)
	if(protected && recast && removed && self_break)
		pass("Caster break matched.")
	else
		fail("Protected [protected], recast [recast], removed [removed], self [self_break], damage [actual] expected [expected].")
	return TRUE
