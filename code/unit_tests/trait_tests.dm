/datum/unit_test/trait
	name = "TRAIT - Template"
	template = /datum/unit_test/trait

/datum/unit_test/trait/New()
	name = "TRAIT: " + name


/datum/unit_test/trait/bloodpact
	name = "Bloodpact grants use the strongest level and preserve unrelated effects"

/datum/unit_test/trait/bloodpact/start_test()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	H.rest = new /obj/screen()
	var/baseline = H.physiology_multiplier("brute")
	var/datum/species/original = H.species
	var/trait_type = /singleton/trait/bloodpact
	var/base_strength = H.grapple_multiplier("strength")
	var/base_resistance = H.grapple_multiplier("resistance")
	H.add_movement_modifier("test", 0.8)
	H.add_grapple_modifier(source = "test", strength = 1.2)
	H.GrantTrait(trait_type, TRAIT_LEVEL_MINOR, "job")
	H.GrantTrait(trait_type, TRAIT_LEVEL_MINOR, "job")
	var/soldier = H.physiology_multiplier("brute") == 0.95 * baseline && H.physiology_multiplier("burn") == 0.95 * baseline && H.felt_pain_multiplier() == 0.90 && H.physiology_multiplier("hunger") == 0.75
	soldier = soldier && abs(H.movement_delay_multiplier - 0.76) < 0.0001 && abs(H.grapple_multiplier("strength") - base_strength * 1.2 * 1.03) < 0.0001
	var/datum/blood_oath/oath = new
	oath.favour = 15
	H.apply_chaos_boon(oath)
	soldier = soldier && abs(H.felt_pain_multiplier() - 0.792) < 0.0001
	soldier = soldier && abs(H.physiology_multiplier("brute") - 0.893 * baseline) < 0.0001 && abs(H.physiology_multiplier("burn") - 0.893 * baseline) < 0.0001
	soldier = soldier && abs(H.grapple_multiplier("strength") - base_strength * 1.2 * 1.03 * 1.03) < 0.0001
	H.end_chaos_boon()
	H.GrantTrait(trait_type, TRAIT_LEVEL_MAJOR, "other")
	var/magir = H.physiology_multiplier("brute") == 0.95 * baseline && H.physiology_multiplier("burn") == 0.95 * baseline && H.felt_pain_multiplier() == 0.90 && H.physiology_multiplier("hunger") == 0.75
	magir = magir && abs(H.movement_delay_multiplier - 0.72) < 0.0001 && abs(H.grapple_multiplier("resistance") - base_resistance * 1.1) < 0.0001
	oath.favour = 40
	H.apply_chaos_boon(oath)
	magir = magir && abs(H.felt_pain_multiplier() - 0.756) < 0.0001
	magir = magir && abs(H.physiology_multiplier("brute") - 0.874 * baseline) < 0.0001 && abs(H.physiology_multiplier("burn") - 0.874 * baseline) < 0.0001
	magir = magir && abs(H.grapple_multiplier("strength") - base_strength * 1.2 * 1.06 * 1.04) < 0.0001
	H.chaos_boon_expires -= 30 MINUTES
	oath.favour = 125
	H.apply_chaos_boon(oath)
	magir = magir && abs(H.chaos_boon_expires - REALTIMEOFDAY - 1 HOUR) <= 1 SECOND
	magir = magir && abs(H.felt_pain_multiplier() - 0.585) < 0.0001
	magir = magir && abs(H.physiology_multiplier("brute") - 0.76 * baseline) < 0.0001 && abs(H.physiology_multiplier("burn") - 0.76 * baseline) < 0.0001
	magir = magir && abs(H.grapple_multiplier("strength") - base_strength * 1.2 * 1.06 * 1.10) < 0.0001
	H.end_chaos_boon()
	magir = magir && !H.chaos_boon_expires && H.felt_pain_multiplier() == 0.90
	qdel(oath)
	H.SetStunned(8)
	H.SetWeakened(8)
	H.AdjustStunned(-1)
	H.AdjustWeakened(-1)
	magir = magir && H.stunned == 5 && H.weakened == 5
	H.RevokeTrait(trait_type, "other")
	var/fallback = H.physiology_multiplier("stun") == 0.85 && H.physiology_multiplier("weaken") == 0.85 && abs(H.movement_delay_multiplier - 0.76) < 0.0001
	H.RevokeTrait(trait_type, "job")
	var/restored = H.species == original && H.physiology_multiplier("brute") == baseline && H.felt_pain_multiplier() == 1 && H.movement_delay_multiplier == 0.8
	restored = restored && abs(H.grapple_multiplier("strength") - base_strength * 1.2) < 0.0001 && H.grapple_multiplier("resistance") == base_resistance
	QDEL_NULL(H.rest)
	qdel(H)
	if(soldier && magir && fallback && restored)
		pass("Strongest grant applied once.")
	else
		fail("Unexpected Bloodpact effects. Soldier [soldier], Magir [magir], fallback [fallback], restored [restored].")
	return TRUE

/datum/unit_test/trait/bloodpact_favour
	name = "Bloodpact Power and grade rewards apply once per stage"

/datum/unit_test/trait/bloodpact_favour/start_test()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	var/datum/blood_oath/oath = new
	var/datum/mind/M = new
	M.current = H
	H.mind = M
	M.chaos_oath = oath
	oath.apply_favour(H)
	var/ordinary = H.max_warp_power == 5 && isnull(H.personal_psi_grade())
	H.adjust_warp_power(-3)
	oath.reward(15, "Test.", H)
	ordinary = ordinary && H.max_warp_power == 10 && H.warp_power == 2 && isnull(H.personal_psi_grade())
	H.set_warp_power_grant("test", 100)
	oath.reward(25, "Test.", H)
	oath.apply_favour(H)
	ordinary = ordinary && H.max_warp_power == 124 && H.warp_power == 2
	H.set_warp_power_grant("test", 0)
	ordinary = ordinary && H.max_warp_power == 15
	oath.reward(35, "Test.", H)
	ordinary = ordinary && H.max_warp_power == 20 && !isnull(H.personal_psi_grade()) && H.personal_psi_grade() == PSI_RANK_RHO
	oath.reward(50, "Test.", H)
	ordinary = ordinary && H.max_warp_power == 35 && H.personal_psi_grade() == PSI_RANK_NU && !H.psi
	H.set_warp_favour(0)
	ordinary = ordinary && !H.max_warp_power && isnull(H.personal_psi_grade())
	qdel(oath)

	oath = new
	M.chaos_oath = oath
	H.psi = new(H)
	H.psi.disciplines |= PSI_TELEKINESIS
	H.psi.set_grade(PSI_RANK_GAMMA)
	oath.reward(75, "Test.", H)
	var/psyker = H.psi.rating == PSI_RANK_BETA && H.max_warp_power == 434
	oath.reward(50, "Test.", H)
	oath.apply_favour(H)
	psyker = psyker && H.psi.rating == PSI_RANK_ALPHA && H.max_warp_power == 635
	H.set_warp_favour(0)
	psyker = psyker && H.psi.rating == PSI_RANK_GAMMA && H.max_warp_power == 280
	H.mind = null
	M.current = null
	qdel(M)
	qdel(oath)
	qdel(H)
	if(ordinary && psyker)
		pass("Grade rewards cleared.")
	else
		fail("Bloodpact favour failed. Ordinary [ordinary], psyker [psyker].")
	return TRUE

/datum/unit_test/trait/tzeentch_progression
	name = "Tzeentch induction, mastery and rejoining"

/datum/unit_test/trait/tzeentch_progression/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/obj/decal/cleanable/chaos_circle/tzeentch/C = new(site)
	for(var/start = -1 to PSI_RANK_MAX)
		var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
		var/datum/mind/M = new
		M.current = H
		H.mind = M
		H.zone_sel = new /obj/screen/zone_sel(null)
		if(start >= PSI_RANK_RHO)
			H.set_psi_rank(PSI_TELEPATHY, start)
		H.set_psi_rank(PSI_PYROMANCY, PSI_RANK_ALPHA, temporary = TRUE)
		var/datum/chaos_oath/tzeentch/T = new
		M.chaos_oath = T
		T.apply_favour(H)
		if(M.tzeentch_original_grade != start || !isnull(H.warp_favour_grade) || (PSI_TZEENTCH in H.psi.active_disciplines) || !(PSI_PYROMANCY in H.psi.active_disciplines))
			errors += "induction [start] recorded [M.tzeentch_original_grade]"
		H.psi.reset()
		T.reward(14, "Test.", H)
		H.refresh_chaos_benefits()
		if((PSI_TZEENTCH in H.psi?.active_disciplines) || ("Learn Discipline" in C.rite_actions(M)))
			errors += "early powers or study [start]"
		if(start >= PSI_RANK_RHO && (H.personal_psi_grade() != start || ((PSI_TELEPATHY in H.psi.active_disciplines) != (start >= PSI_RANK_IOTA))))
			errors += "changed existing powers [start]"
		T.reward(1, "Test.", H)
		if(H.personal_psi_grade() != max(start, PSI_RANK_IOTA) || !(PSI_TZEENTCH in H.psi?.active_disciplines) || length(M.learned_disciplines))
			errors += "Blooded [start] got [H.personal_psi_grade()]"
		if(!("Learn Discipline" in C.rite_actions(M)) || (PSI_TZEENTCH in T.study_options(M)))
			errors += "study options [start]"
		if((/mob/living/carbon/human/proc/make_step_rune in H.verbs) || (/mob/living/carbon/human/proc/far_step in H.verbs))
			errors += "Far Step unlocked at [T.favour] favour for grade [start]"
		if(start == -1)
			for(var/id in GLOB.imperial_disciplines)
				if(!(id in T.study_options(M)) || !H.learn_discipline(id) || H.learn_discipline(id))
					errors += "study [id]"
			if(length(T.study_options(M)) || H.learn_discipline(PSI_NURGLE))
				errors += "invalid study option"
		T.reward(25, "Test.", H)
		if(!(/mob/living/carbon/human/proc/make_step_rune in H.verbs) || !(/mob/living/carbon/human/proc/far_step in H.verbs))
			errors += "Missing rune verbs at [T.favour] favour for grade [start]"
		if(H.personal_psi_grade() != max(start, min(PSI_RANK_DELTA, max(PSI_RANK_IOTA, start) + 1)) || T.can_master(M))
			errors += "Favored [start]"
		T.reward(35, "Test.", H)
		if(start != PSI_RANK_GAMMA && T.grant_mastery(M) != (start < PSI_RANK_ALPHA))
			errors += "Chosen [start]"
		T.reward(50, "Test.", H)
		if(start == PSI_RANK_GAMMA && (H.personal_psi_grade() != PSI_RANK_BETA || !T.grant_mastery(M)))
			errors += "late mastery"
		if(start == PSI_RANK_ALPHA && !T.grant_mastery(M))
			errors += "Alpha could not ascend at Champion"
		var/expected
		switch(start)
			if(-1 to PSI_RANK_IOTA)
				expected = PSI_RANK_DELTA
			if(PSI_RANK_THETA, PSI_RANK_ZETA)
				expected = PSI_RANK_GAMMA
			if(PSI_RANK_EPSILON, PSI_RANK_DELTA)
				expected = PSI_RANK_BETA
			else
				expected = PSI_RANK_ALPHA_PLUS
		if(start == PSI_RANK_DELTA)
			M.tzeentch_sorcerer = TRUE
			T.apply_favour(H)
			H.psi.select_mode(PSI_PUSH)
			if(T.oath_grade(M, FALSE) != PSI_RANK_GAMMA || H.personal_psi_grade() != PSI_RANK_ALPHA || H.psi.cast_grade() != PSI_RANK_ALPHA)
				errors += "Sorcerer grade or Push"
			M.tzeentch_sorcerer = FALSE
			T.apply_favour(H)
		if(start == PSI_RANK_BETA && T.oath_grade(M, FALSE) != PSI_RANK_BETA)
			errors += "Beta bypassed Mastery"
		if(H.personal_psi_grade() != expected || T.grant_mastery(M))
			errors += "Champion [start] got [H.personal_psi_grade()]"
		M.leave_chaos_body()
		if((/mob/living/carbon/human/proc/make_step_rune in H.verbs) || (/mob/living/carbon/human/proc/far_step in H.verbs))
			errors += "Rune verbs remained after leaving grade [start]"
		if(PSI_TZEENTCH in H.psi?.active_disciplines)
			errors += "discipline remained"
		qdel(T)
		T = new
		M.chaos_oath = T
		H.set_psi_rank(PSI_PYROMANCY, PSI_RANK_ALPHA, temporary = TRUE)
		T.apply_favour(H)
		if(!isnull(H.warp_favour_grade) || (PSI_TZEENTCH in H.psi.active_disciplines))
			errors += "early powers on rejoining [start]"
		T.reward(125, "Test.", H)
		if(M.tzeentch_original_grade != start || H.personal_psi_grade() != expected || T.grant_mastery(M))
			errors += "rejoined [start]"
		QDEL_NULL(H.zone_sel)
		H.mind = null
		M.current = null
		qdel(T)
		qdel(M)
		qdel(H)
	qdel(C)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Grades verified.")
	return TRUE

/datum/unit_test/trait/ritual_staves
	name = "Held ritual staves and casting modes"

/datum/unit_test/trait/ritual_staves/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	H.zone_sel = new /obj/screen/zone_sel(null)
	var/obj/item/material/twohanded/ritual_staff/wood = new(site)
	var/obj/item/material/twohanded/ritual_staff/crescent/crescent = new(site)
	var/obj/item/material/twohanded/ritual_staff/lunar/lunar = new(site)
	var/obj/item/material/twohanded/ritual_staff/seer/seer = new(site)
	var/obj/item/clothing/head/helmet/space/psi_amp/helm = new(site)
	var/datum/chaos_oath/oath = new
	var/mob/living/simple_animal/hostile/daemon/minion/daemon = new(site)
	var/singleton/psionic_power/power = GET_SINGLETON(/singleton/psionic_power/focused/bolt_change)
	var/mental = H.psi_resistance_chance(PSI_RANK_IOTA, mental = TRUE)
	var/physical = H.psi_resistance_chance(PSI_RANK_IOTA, physical = TRUE)
	H.put_in_l_hand(wood)
	if(H.psi_resistance_chance(PSI_RANK_IOTA, mental = TRUE) != mental + 10 || H.psi_resistance_chance(PSI_RANK_IOTA, physical = TRUE) != physical || H.max_warp_power)
		errors += "Wooden staff resistance [H.physiology_bonus("mental_resistance")]"
	H.drop_l_hand()
	H.put_in_r_hand(crescent)
	var/chance = oath.rite_chance(SKILL_BASIC, FALSE, FALSE, H.physiology_bonus("rite_success"))
	if(chance != 62 || H.physiology_bonus("mental_resistance") || abs(daemon.daemon_melee_multiplier(H) - 1.05) > 0.001 || H.daemon_melee_multiplier(H) != 1)
		errors += "Crescent success [chance], daemon multiplier [daemon.daemon_melee_multiplier(H)]"
	if(daemon.melee_burn_amount(H, crescent) != 4 || daemon.melee_burn_amount(H, wood) || daemon.melee_burn_amount(H, null))
		errors += "Crescent burn applied to the wrong weapon"
	for(var/flags in list(DAMAGE_FLAG_LASER, DAMAGE_FLAG_ENERGY, DAMAGE_FLAG_BULLET, DAMAGE_FLAG_EXPLODE, 0))
		var/expected = (flags & (DAMAGE_FLAG_LASER | DAMAGE_FLAG_ENERGY)) ? 0.95 : 1
		if(abs(H.ward_damage_multiplier(DAMAGE_BURN, flags) - expected) > 0.001)
			errors += "Crescent ward [flags] expected [expected]"
	oath.favour = 125
	if(oath.rite_chance(SKILL_LEGEND, TRUE, TRUE, H.physiology_bonus("rite_success")) != 95)
		errors += "Rite cap exceeded"
	H.drop_r_hand()
	if(daemon.melee_burn_amount(H, crescent) || H.ward_damage_multiplier(DAMAGE_BURN, DAMAGE_FLAG_LASER) != 1)
		errors += "Dropped crescent retained effects"
	H.set_psi_rank(PSI_TELEPATHY, PSI_RANK_DELTA)
	var/base = H.max_warp_power
	var/risk = H.warp_mishap_chance(PSI_RANK_IOTA)
	H.put_in_l_hand(lunar)
	H.activate_hand("left")
	var/gain = power.perils_gain(H.psi, 10)
	if(abs(gain - 0.85) > 0.001 || H.warp_mishap_chance(PSI_RANK_IOTA) != risk - 5 || H.physiology_bonus("rite_success"))
		errors += "Lunar gain [gain], mishap [H.warp_mishap_chance(PSI_RANK_IOTA)]"
	H.psi.selected_mode = PSI_PUSH
	if(power.perils_gain(H.psi, 30) != 6)
		errors += "Push changed"
	H.psi.selected_mode = PSI_FETTERED
	if(power.perils_gain(H.psi, 30))
		errors += "Fettered gained Perils"
	H.psi.selected_mode = PSI_UNFETTERED
	H.equip_to_slot(helm, slot_head)
	H.put_in_r_hand(seer)
	if(H.max_warp_power != base + 10 || H.warp_mishap_chance(PSI_RANK_IOTA) != risk - 10 || H.psyker_recovery_rate(10) != 10)
		errors += "Lunar with helm [H.max_warp_power], mishap [H.warp_mishap_chance(PSI_RANK_IOTA)]"
	H.swap_hand()
	if(H.max_warp_power != base + 20 || H.psyker_recovery_rate(10) != 11 || power.perils_gain(H.psi, 10) != 1)
		errors += "Seer with helm [H.max_warp_power], recovery [H.psyker_recovery_rate(10)]"
	H.drop_r_hand()
	if(abs(power.perils_gain(H.psi, 30) - 2.55) > 0.001)
		errors += "Lunar inactive after dropping seer"
	H.remove_from_mob(helm)
	H.equip_to_slot(lunar, slot_back)
	if(H.max_warp_power != base || H.warp_mishap_chance(PSI_RANK_IOTA) != risk || power.perils_gain(H.psi, 10) != 1)
		errors += "Stowed staff retained bonuses"
	QDEL_NULL(H.zone_sel)
	for(var/datum/D in list(wood, crescent, lunar, seer, helm, daemon, oath, H))
		qdel(D)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Staff effects verified.")
	return TRUE

/datum/unit_test/trait/cult_radio
	name = "Cult Radio range and Create Item unlocks"

/datum/unit_test/trait/cult_radio/start_test()
	var/list/errors = list()
	var/list/patrons = list(/datum/blood_oath = GLOB.bloodpact, /datum/chaos_oath/tzeentch = GLOB.tzeentch_cult, /datum/chaos_oath/nurgle = GLOB.nurgle_cult, /datum/chaos_oath/slaanesh = GLOB.slaanesh_cult)
	for(var/path in patrons)
		var/datum/chaos_oath/A = new path
		var/datum/chaos_oath/B = new path
		A.patron = patrons[path]
		B.patron = A.patron
		var/datum/mind/M = new
		M.chaos_oath = A
		var/obj/decal/cleanable/chaos_circle/C = new A.circle_type(get_safe_turf())
		if(M.is_bloodpact())
			var/obj/item/book/manual/khorne/book = new(get_safe_turf())
			if(!length(book.dat) || !(book.icon_state in icon_states(book.icon)))
				errors += "missing oath text or cover"
			qdel(book)
			for(var/rank in list(0, 14, 15))
				A.favour = rank
				var/list/catalogue = A.item_recipes()
				var/list/cost = catalogue[/obj/item/book/manual/khorne]
				if(!("Create Item" in C.rite_actions(M)) || length(cost) != 1 || cost[/obj/item/stack/material/cloth] != 1 || (rank < 15 && length(catalogue) != 1))
					errors += "oath book at [rank] favour"
		else if(/obj/item/book/manual/khorne in A.item_recipes())
			errors += "[path] can make the oath book"
		var/early = istype(A, /datum/chaos_oath/tzeentch)
		var/local_limit = early ? 10 : 15
		var/unlimited = early ? 40 : 75
		A.favour = local_limit - 1
		B.favour = unlimited
		if(!A.radio_reaches(B, 1, 1) || A.radio_reaches(B, 1, 2, list(2)) || B.radio_reaches(A, 2, 1, list(1)) || (("Create Item" in C.rite_actions(M)) != (M.is_bloodpact() || istype(A, /datum/chaos_oath/nurgle))))
			errors += "[path] at [A.favour]"
		A.favour++
		if(!A.radio_reaches(B, 1, 2, list(2)) || B.radio_reaches(A, 2, 1, list(3)) || !("Create Item" in C.rite_actions(M)))
			errors += "[path] at [A.favour]"
		var/list/recipes = A.item_recipes()
		if(!recipes[/obj/item/reagent_containers/glass/bottle/sacrificial] || recipes[/obj/item/material/twohanded/ritual_staff/seer])
			errors += "[path] recipes"
		A.favour = unlimited - 1
		if(A.radio_reaches(B, 1, 3, list(2)))
			errors += "[path] unlimited early"
		A.favour++
		if(!A.radio_reaches(B, 1, 3))
			errors += "[path] unlimited"
		B.patron = early ? GLOB.bloodpact : GLOB.tzeentch_cult
		if(A.radio_reaches(B, 1, 1))
			errors += "[path] cross-cult delivery"
		M.chaos_oath = null
		qdel(C)
		qdel(M)
		qdel(A)
		qdel(B)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Ranges and recipes verified.")
	return TRUE

/datum/unit_test/trait/far_speech
	name = "Far Speech unlocks and costs by patron"

/datum/unit_test/trait/far_speech/start_test()
	var/list/errors = list()
	for(var/path in list(/datum/chaos_oath/tzeentch, /datum/blood_oath, /datum/chaos_oath/nurgle))
		var/datum/chaos_oath/O = new path
		var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
		var/datum/mind/M = new
		H.mind = M
		M.current = H
		M.chaos_oath = O
		var/early = istype(O, /datum/chaos_oath/tzeentch)
		var/unlock = early ? 20 : 40
		var/cost = early ? 6 : 12
		O.favour = 10
		if(O.speech_rite() != "Speech" || chaos_rite_power("Speech", O) != 2)
			errors += "[path] local speech"
		O.favour = unlock - 1
		if(O.speech_rite() != "Speech")
			errors += "[path] early unlock"
		O.favour = unlock
		O.apply_favour(H)
		if(O.speech_rite() != "Far Speech" || chaos_rite_power("Far Speech", O) != cost || H.max_warp_power < cost)
			errors += "[path] unlock at [unlock], capacity [H.max_warp_power]"
		H.warp_power = cost - 1
		if(H.pay_rite_blood(null, 0, null, "Far Speech") || H.warp_power != cost - 1)
			errors += "[path] insufficient Power"
		H.warp_power = cost
		if(!H.pay_rite_blood(null, 0, null, "Far Speech") || H.warp_power)
			errors += "[path] payment left [H.warp_power]"
		H.mind = null
		M.current = null
		qdel(O)
		qdel(M)
		qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Speech verified.")
	return TRUE

/datum/unit_test/trait/rite_power
	name = "Chaos rites fit their unlock rank and Tzeentch scales only favour"

/datum/unit_test/trait/rite_power/start_test()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	var/datum/chaos_oath/tzeentch/T = new
	var/datum/mind/M = new
	M.current = H
	H.mind = M
	M.chaos_oath = T
	T.apply_favour(H)
	var/ok = !H.psi && isnull(H.personal_psi_grade()) && H.max_warp_power == 6 && ("Rite of Warding" in T.personal_rites())
	T.reward(15, "Test.", H)
	ok = ok && H.max_warp_power == 89 && H.warp_power == 6 && H.personal_psi_grade() == PSI_RANK_IOTA
	T.reward(25, "Test.", H)
	ok = ok && H.max_warp_power == 128 && H.personal_psi_grade() == PSI_RANK_THETA
	H.set_warp_power_grant("test", 200)
	T.apply_favour(H)
	ok = ok && H.max_warp_power == 235
	H.set_warp_power_grant("test", 0)
	T.reward(35, "Test.", H)
	ok = ok && H.max_warp_power == 137 && H.personal_psi_grade() == PSI_RANK_THETA
	T.reward(50, "Test.", H)
	ok = ok && H.max_warp_power == 185 && H.personal_psi_grade() == PSI_RANK_ZETA
	var/datum/chaos_oath/nurgle/N = new
	N.apply_favour(H)
	N.reward(125, "Test.", H)
	ok = ok && !N.favour && H.personal_psi_grade() == PSI_RANK_ZETA && !GLOB.nurgle_cult.grant_oath(H, 125) && M.chaos_oath == T
	M.leave_chaos_body()
	M.chaos_oath = null
	ok = ok && GLOB.nurgle_cult.grant_oath(H, 125)
	H.psi.disciplines |= PSI_TZEENTCH
	H.psi.update()
	T.apply_favour(H)
	ok = ok && H.personal_psi_grade() == PSI_RANK_DELTA && (PSI_NURGLE in H.psi.active_disciplines) && !(PSI_TZEENTCH in H.psi.active_disciplines)
	M.leave_chaos_body()
	qdel(M.chaos_oath)
	H.mind = null
	M.current = null
	qdel(M)
	var/datum/blood_oath/K = new
	ok = ok && ("Aspect" in K.personal_rites()) && !("Hellfire" in K.personal_rites())
	K.favour = 75
	ok = ok && ("Hellfire" in K.personal_rites()) && !("Elemental Weapon" in K.personal_rites())
	K.favour = 100
	ok = ok && ("Elemental Weapon" in K.personal_rites())
	for(var/action in list("Speech", "Build shrine", "Offer skull", "Sacrifice", "Lead favour rite", "Aspect", "Oath of Blood", "Consecrate armour", K.boon_rite, T.boon_rite, N.boon_rite, "Far Speech", "Share Favour", "Hellfire", "Elemental Weapon"))
		var/limit = 5
		if(action == "Far Speech")
			limit = 10
		if(action in list("Share Favour", "Hellfire", "Elemental Weapon"))
			limit = 20
		var/cost = chaos_rite_power(action)
		if(cost <= 0 || cost > limit)
			ok = FALSE
	qdel(K)
	qdel(N)
	qdel(T)
	qdel(H)
	if(ok)
		pass("Costs scaled with rank.")
	else
		fail("Incorrect favour progression or rite cost.")
	return TRUE

/datum/unit_test/trait/tzeentch_summons
	name = "Tzeentch summons obey their summoner and guard their posts"

/datum/unit_test/trait/tzeentch_summons/start_test()
	var/turf/site = get_safe_turf()
	var/obj/decal/cleanable/chaos_circle/tzeentch/C = new(site)
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/ally = new(site, SPECIES_HUMAN)
	var/datum/mind/M = new
	var/datum/mind/N = new
	var/datum/chaos_oath/tzeentch/O = new
	M.current = H
	H.mind = M
	M.chaos_oath = O
	N.current = ally
	ally.mind = N
	var/list/errors = list()
	var/datum/chaos_invocation/chant = new
	chant.leader = H
	if(!chant.check_summoning() || !chant.check_summoning())
		errors += "uninterrupted chant"
	var/previous_move = H.next_move
	H.setClickCooldown(1 SECOND)
	if(chant.check_summoning())
		errors += "attack during chant"
	H.next_move = previous_move
	var/obj/item/organ/external/arm = H.get_organ(BP_L_ARM)
	arm.brute_dam++
	if(chant.check_summoning())
		errors += "wound during chant"
	arm.brute_dam--
	qdel(chant)
	var/single = "Summon Monster VII"
	var/group = "Summon Monsters IX"
	for(var/value in list(39, 40, 74, 75, 125))
		O.favour = value
		var/list/actions = C.rite_actions(M)
		if(((single in actions) != (value >= 40)) || ((group in actions) != (value >= 75)) || (single in O.personal_rites()) || (group in O.personal_rites()))
			errors += "rank [value]"
	if(chaos_rite_power(single) != 15 || chaos_rite_power(group) != 20 || summon_blood(single) != 20 || summon_blood(group) != 30)
		errors += "costs"
	var/obj/item/stack/material/rods/rods = new(site, 22, MATERIAL_DIAMOND)
	if(C.valid_diamonds(rods, 10) || C.valid_diamonds(rods, 22) || C.ritual_sheets(list(/obj/item/stack/material/diamond = 10)))
		errors += "accepted rods as diamond sheets"
	qdel(rods)
	var/obj/item/stack/material/diamond/ten/sheets = new(site)
	var/obj/item/stack/material/steel/metal = new(site, 10)
	if(summon_diamonds(single) != 10 || summon_diamonds(group) != 22 || !C.valid_diamonds(sheets, 10) || C.valid_diamonds(metal, 10) || !sheets.use(1) || C.valid_diamonds(sheets, 10))
		errors += "diamond requirement"
	sheets.add(13)
	if(!C.valid_diamonds(sheets, 22) || !sheets.use(1) || C.valid_diamonds(sheets, 22))
		errors += "greater diamond requirement"
	O.favour = 40
	O.call_warriors(H, list(site), single)
	var/mob/living/simple_animal/hostile/daemon/warp_beak/D = O.warriors[1]
	var/obj/item/natural_weapon/blade = D.get_natural_weapon()
	if(length(O.warriors) != 1 || D.ai_holder.leader != H || D.maxhealth != 95 || blade.force != 27 || !(D.icon_state in icon_states(D.icon)))
		errors += "single warrior"
	for(var/path in list(/datum/blood_oath, /datum/chaos_oath/tzeentch, /datum/chaos_oath/nurgle, /datum/chaos_oath/slaanesh))
		N.chaos_oath = new path
		if(!D.IIsAlly(ally) || D.ai_holder.can_pursue(ally))
			errors += "ally [path]"
		QDEL_NULL(N.chaos_oath)
	if(!D.ai_holder.can_pursue(ally))
		errors += "outsider"
	N.chaos_oath = new /datum/blood_oath
	D.hear_say("Stay!", speaker = ally)
	if(!D.ai_holder.leader)
		errors += "foreign order"
	D.hear_say("Stay!", speaker = H)
	if(D.ai_holder.leader || !D.ai_holder.returns_home || D.ai_holder.home_turf != site)
		errors += "guard"
	D.hear_say("Kill!", speaker = H)
	D.receive_point(H, ally)
	if(D.ai_holder.target != ally || D.IIsAlly(ally) || !D.IIsAlly(H))
		errors += "pointed attack"
	D.ai_holder.lose_target()
	if(!D.IIsAlly(ally) || D.ai_holder.home_turf != site || !D.ai_holder.returns_home)
		errors += "guard restored"
	D.receive_point(H, ally)
	D.hear_say("Attack.", speaker = H)
	if(D.ai_holder.target != ally)
		errors += "point first"
	D.hear_say("Follow me!", speaker = H)
	if(D.ai_holder.leader != H || D.ai_holder.target || !D.IIsAlly(ally))
		errors += "recall"
	O.favour = 75
	var/list/tiles = list(get_step(site, WEST), get_step(site, NORTH), get_step(site, EAST))
	O.call_warriors(H, tiles.Copy(), group)
	if(QDELETED(D) || length(O.warriors) != 4)
		errors += "combined summons"
	var/mob/living/simple_animal/hostile/daemon/warp_beak/first = O.warriors[2]
	O.call_warriors(H, list(site), single)
	if(!QDELETED(D) || QDELETED(first) || length(O.warriors) != 4)
		errors += "single replacement"
	O.call_warriors(H, tiles.Copy(), group)
	if(!QDELETED(first) || length(O.warriors) != 4)
		errors += "group replacement"
	M.leave_chaos_body()
	if(length(O.warriors))
		errors += "oath cleanup"
	H.mind = null
	ally.mind = null
	M.current = null
	N.current = null
	for(var/datum/item in list(C, sheets, metal, H, ally, N.chaos_oath, O, M, N))
		qdel(item)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Summons obeyed their orders.")
	return TRUE

/datum/unit_test/trait/group_favour
	name = "Group favour rewards new partners only and restores sanity"

/datum/unit_test/trait/group_favour/start_test()
	var/obj/decal/cleanable/chaos_circle/khorne/C = new
	var/list/group = list()
	for(var/i = 1 to 3)
		var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
		var/datum/mind/M = new
		M.chaos_oath = new /datum/blood_oath
		M.current = H
		H.mind = M
		H.sanity = 80
		H.max_sanity = 90
		group += M
	var/list/pair = group.Copy(1, 3)
	for(var/datum/mind/M in pair)
		C.complete_favour_rite(M, pair)
	var/ok = TRUE
	for(var/datum/mind/M in group)
		var/expected = (M in pair) ? 3 : 0
		ok = ok && M.chaos_oath.favour == expected
		C.complete_favour_rite(M, group)
		ok = ok && M.chaos_oath.favour == 6
	for(var/datum/mind/M in group)
		C.complete_favour_rite(M, group)
		var/mob/living/carbon/human/H = M.current
		ok = ok && M.chaos_oath.favour == 6 && length(M.favour_companions) == 2 && H.sanity == 90
		ok = ok && abs(H.sanity_healing_multiplier() - 1.12) < 0.0001
		H.sanity = 0
		ok = ok && abs(H.sanity_healing_multiplier() - 0.8) < 0.0001
		H.sanity = 10
		ok = ok && abs(H.sanity_healing_multiplier() - 0.88) < 0.0001
		H.sanity = 25
		ok = ok && H.sanity_healing_multiplier() == 1
		H.sanity = 75
		ok = ok && H.sanity_healing_multiplier() == 1
		H.sanity = 100
		ok = ok && abs(H.sanity_healing_multiplier() - 1.2) < 0.0001
		ok = ok && C.is_follower(M)
		qdel(M.chaos_oath)
		M.chaos_oath = new /datum/chaos_oath/nurgle
		ok = ok && !C.is_follower(M)
		qdel(M.chaos_oath)
		H.mind = null
		M.current = null
		qdel(H)
	QDEL_NULL_LIST(group)
	qdel(C)
	if(ok)
		pass("No repeat rewards.")
	else
		fail("Unexpected group favour, patron access or sanity regeneration.")
	return TRUE

/datum/unit_test/trait/share_favour
	name = "Share Favour grants each follower ten and charges the leader once"

/datum/unit_test/trait/share_favour/start_test()
	var/obj/decal/cleanable/chaos_circle/nurgle/C = new
	var/list/group = list()
	for(var/i = 1 to 3)
		var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
		var/datum/mind/M = new
		M.chaos_oath = new /datum/chaos_oath/nurgle
		M.current = H
		H.mind = M
		M.favour_circle = weakref(C)
		group += M
	var/datum/mind/leader = group[1]
	var/mob/living/carbon/human/user = leader.current
	user.set_nutrition(400)
	leader.chaos_oath.favour = 74
	var/ok = !leader.can_share_favour() && !("Share Favour" in C.rite_actions(leader))
	leader.chaos_oath.favour = 75
	ok = ok && leader.can_share_favour() && ("Share Favour" in C.rite_actions(leader))
	C.complete_shared_favour(user, group)
	ok = ok && user.nutrition == 150 && !leader.can_share_favour() && abs(leader.share_favour_ready - REALTIMEOFDAY - 1 HOUR) <= 1 SECOND
	leader.share_favour_ready = REALTIMEOFDAY
	ok = ok && leader.can_share_favour()
	for(var/datum/mind/M in group)
		ok = ok && M.chaos_oath.favour == (M == leader ? 75 : 10) && !M.favour_circle && !length(M.favour_companions)
		qdel(M.chaos_oath)
		M.current.mind = null
		qdel(M.current)
	QDEL_NULL_LIST(group)
	qdel(C)
	if(ok)
		pass("Ten favour per follower.")
	else
		fail("Unexpected shared favour, nutrition or cooldown.")
	return TRUE

/datum/unit_test/trait/chaos_rites
	name = "Chaos rites check patron, armour value and support"

/datum/unit_test/trait/chaos_rites/start_test()
	var/obj/decal/cleanable/chaos_circle/khorne/K = new
	var/obj/decal/cleanable/chaos_circle/nurgle/N = new
	var/obj/decal/cleanable/chaos_circle/tzeentch/T = new
	var/obj/decal/cleanable/chaos_circle/slaanesh/S = new
	var/datum/mind/M = new
	M.chaos_oath = new /datum/chaos_oath/nurgle
	var/access = ("Oath of Blood" in N.rite_actions(M)) && ("Consecrate armour" in N.rite_actions(M)) && !length(K.rite_actions(M)) && !length(T.rite_actions(M))
	var/datum/mind/recruiter = new
	for(var/path in list(/datum/blood_oath, /datum/chaos_oath/tzeentch, /datum/chaos_oath/nurgle))
		recruiter.chaos_oath = new path
		var/obj/decal/cleanable/chaos_circle/circle = new recruiter.chaos_oath.circle_type()
		for(var/score in list(0, 10))
			recruiter.chaos_oath.favour = score
			access = access && ("Oath of Blood" in circle.rite_actions(recruiter))
		qdel(circle)
		qdel(recruiter.chaos_oath)
	qdel(recruiter)
	access = access && ("Rite of Endurance" in N.rite_actions(M)) && !("Rite of Warding" in N.rite_actions(M))
	access = access && !("Aspect" in N.rite_actions(M)) && !("Hellfire" in N.rite_actions(M)) && !("Sacrifice" in N.rite_actions(M))
	var/rolls = M.chaos_oath.rite_chance(SKILL_BASIC, FALSE, FALSE) == 55 && M.chaos_oath.rite_chance(SKILL_BASIC, TRUE, FALSE) == 65
	M.chaos_oath.favour = 40
	rolls = rolls && M.chaos_oath.rite_chance(SKILL_TRAINED, FALSE, TRUE) == 66
	M.chaos_oath.favour = 125
	rolls = rolls && M.chaos_oath.rite_chance(SKILL_LEGEND, TRUE, TRUE) == 95
	var/obj/item/clothing/suit/armor/grim/cadian/suit = new
	var/obj/item/clothing/suit/armor/grim/cadian/carapace/heavy = new
	var/obj/item/clothing/head/helmet/flak/helm = new
	var/obj/item/clothing/head/helmet/flak/carapace/hard = new
	var/obj/item/clothing/suit/armor/grim/bio_suit/cheap = new
	var/obj/item/clothing/suit/armor/grim/cult/tzee/converted = new
	var/standard = K.armour_result(suit) == K.suit_reward && N.armour_result(suit) == N.suit_reward && T.armour_result(suit) == T.suit_reward
	standard = standard && K.armour_result(helm) == K.helmet_reward && N.armour_result(helm) == N.helmet_reward && T.armour_result(helm) == T.helmet_reward
	var/premium = K.armour_result(heavy) == /obj/item/clothing/suit/armor/grim/cult/bloodpact/masterwork && N.armour_result(heavy) == /obj/item/clothing/suit/armor/grim/cult/nurgleheavy
	premium = premium && K.armour_result(hard) == /obj/item/clothing/head/helmet/flak/chaos/bloodpact/masterwork
	premium = premium && T.armour_result(heavy) == /obj/item/clothing/suit/armor/grim/cult/tzee/masterwork && T.armour_result(hard) == /obj/item/clothing/head/helmet/flak/chaos/tzeentch/masterwork
	cheap.armor = list("bullet" = ARMOR_BALLISTIC_FLAK)
	helm.armor_wear = helm.armor_durability()
	var/rejected = !K.armour_result(cheap) && !K.armour_result(helm) && !K.armour_result(converted) && !S.armour_result(suit)
	rejected = rejected && !T.armour_result(cheap) && !T.armour_result(helm) && !T.armour_result(converted)
	for(var/datum/D in list(K, N, T, S, M.chaos_oath, M, suit, heavy, helm, hard, cheap, converted))
		qdel(D)
	if(access && rolls && standard && premium && rejected)
		pass("Invalid offerings rejected.")
	else
		fail("Chaos rites. Access [access], rolls [rolls], standard [standard], premium [premium], rejects [rejected].")
	return TRUE

/datum/unit_test/trait/pact_remains
	name = "Bloodpact kills and skulls require player remains"

/datum/unit_test/trait/pact_remains/start_test()
	var/mob/living/carbon/human/killer = new(null, SPECIES_HUMAN)
	var/mob/living/carbon/human/victim = new(null, SPECIES_HUMAN)
	var/datum/mind/M = new
	M.chaos_oath = new /datum/blood_oath
	M.current = killer
	killer.mind = M
	victim.record_pact_hit(killer)
	victim.award_pact_kill()
	var/datum/pact_remains/R = victim.pact_record()
	var/valid = !M.chaos_oath.favour && !R.kill_claimed && !R.available(FALSE) && !R.available(TRUE)
	R.player = TRUE
	victim.record_pact_hit(killer)
	victim.award_pact_kill()
	valid = valid && M.chaos_oath.favour > 0 && R.kill_claimed && R.available(FALSE)
	R.claimed = TRUE
	valid = valid && !R.available(FALSE)
	killer.mind = null
	M.current = null
	qdel(M.chaos_oath)
	qdel(M)
	qdel(killer)
	qdel(victim)
	if(valid)
		pass("Only player remains counted.")
	else
		fail("Unexpected Bloodpact kill or skull eligibility.")
	return TRUE

/datum/unit_test/trait/tzeentch_offerings
	name = "Tzeentch offerings and discoveries"

/datum/unit_test/trait/tzeentch_offerings/start_test()
	var/turf/site = get_safe_turf()
	var/list/errors = list()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/datum/mind/M = new
	var/datum/chaos_oath/tzeentch/T = new
	M.current = H
	H.mind = M
	M.chaos_oath = T
	H.zone_sel = new /obj/screen/zone_sel(null)
	T.apply_favour(H)
	var/obj/decal/cleanable/chaos_circle/tzeentch/C = new(site)
	var/list/actions = C.rite_actions(M)
	if(!("Sacrifice" in actions) || !("Sacrifice Knowledge" in actions) || ("Offer skull" in actions) || chaos_rite_power("Sacrifice Knowledge", T) > H.max_warp_power)
		errors += "Unproven offerings"
	var/obj/item/pen/P = new(site)
	var/obj/item/imperial_relic/R = new(H)
	if(C.knowledge_offering())
		errors += "accepted a pen or held relic"
	R.forceMove(site)
	if(C.knowledge_offering() != R || R.knowledge_favour != 20)
		errors += "missed the reliquary"
	var/obj/item/fluff_items/necron/X = new(site)
	if(C.knowledge_offering())
		errors += "accepted multiple offerings"
	R.forceMove(H)
	if(C.knowledge_offering() != X)
		errors += "missed the Necron artefact"
	T.reward(15, "Test.", H)
	var/before = T.favour
	if(!H.learn_discipline(PSI_BIOMANCY) || T.favour != before + 5)
		errors += "discipline reward [T.favour]"
	M.tzeentch_discovery(H, discipline = PSI_BIOMANCY)
	var/singleton/psionic_power/power = GET_SINGLETON(/singleton/psionic_power/focused/bolt_change)
	power.handle_post_power(H, H)
	power.handle_post_power(H, H)
	if(T.favour != before + 6)
		errors += "first cast [T.favour]"
	T.reward(40 - T.favour, "Test.", H)
	H.refresh_chaos_benefits()
	if(T.favour != 45)
		errors += "grade reward [T.favour]"
	var/mob/living/carbon/human/V = new(site, SPECIES_ASTARTES)
	V.equip_to_slot(new /obj/item/clothing/suit/armor/astartes/ultramarine(V), slot_wear_suit)
	V.equip_to_slot(new /obj/item/clothing/head/helmet/astartes/ultramarine(V), slot_head)
	V.scorch_offering(FALSE)
	if(!V.wear_suit || !V.head || !V.getFireLoss())
		errors += "armoured burns [V.getFireLoss()]"
	V.scorch_offering(TRUE)
	if(V.stat != DEAD || V.eligible_pact_sacrifice() || C.only_sacrifice(V))
		errors += "dead offering"
	qdel(V)
	qdel(P)
	qdel(X)
	qdel(R)
	qdel(C)
	QDEL_NULL(H.zone_sel)
	H.mind = null
	M.current = null
	qdel(T)
	qdel(M)
	qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Offerings verified.")
	return TRUE

/datum/unit_test/trait/pact_sacrifice
	name = "Bloodpact sacrifice rewards time alive up to one minute"

/datum/unit_test/trait/pact_sacrifice/start_test()
	var/datum/mind/M = new
	M.chaos_oath = new /datum/blood_oath
	var/obj/decal/cleanable/chaos_circle/khorne/K = new
	var/valid = ("Sacrifice" in K.rite_actions(M))
	valid = valid && pact_sacrifice_favour(0) == 6 && pact_sacrifice_favour(99) == 6
	valid = valid && pact_sacrifice_favour(10 SECONDS) == 7 && pact_sacrifice_favour(59 SECONDS) == 11
	valid = valid && pact_sacrifice_favour(1 MINUTE) == 12 && pact_sacrifice_favour(5 MINUTES) == 12
	qdel(K)
	qdel(M)
	if(valid)
		pass("Sacrifice grants six to twelve favour.")
	else
		fail("Unexpected sacrifice access or reward.")
	return TRUE

/datum/unit_test/trait/pact_hellfire
	name = "Hellfire follows the caster on cardinal tiles"

/datum/unit_test/trait/pact_hellfire/start_test()
	var/turf/T = get_safe_turf()
	var/mob/living/carbon/human/H = new(T, SPECIES_HUMAN)
	var/list/tiles = pact_hellfire_tiles(T)
	if(!length(tiles))
		qdel(H)
		fail("No open floor beside the test landmark.")
		return TRUE
	var/turf/destination = tiles[1]
	var/datum/pact_hellfire/ring = new(H, PSI_RANK_DELTA, tiles)
	var/list/old_flames = ring.flames.Copy()
	H.forceMove(destination)
	var/ok = !H.next_psi_flame_burn && length(ring.flames) <= 4 && (locate(/obj/psi_flame_wall/pact) in T)
	for(var/obj/psi_flame_wall/pact/F in ring.flames)
		ok = ok && F.loc == get_step(destination, get_dir(destination, F)) && (get_dir(destination, F) in GLOB.cardinal)
	old_flames |= ring.flames
	qdel(ring)
	for(var/obj/psi_flame_wall/pact/F in old_flames)
		ok = ok && QDELETED(F)
	qdel(H)
	if(ok)
		pass("Caster unharmed.")
	else
		fail("Hellfire struck the caster, left stray flames or missed the previous tile.")
	return TRUE

/datum/unit_test/trait/elemental_weapon
	name = "Elemental Weapon checks favour and resolves las armour separately"

/datum/unit_test/trait/elemental_weapon/start_test()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	var/mob/living/carbon/human/target = new(null, SPECIES_HUMAN)
	var/datum/mind/M = new
	var/datum/blood_oath/O = new
	H.mind = M
	M.current = H
	M.chaos_oath = O
	var/obj/decal/cleanable/chaos_circle/khorne/K = new
	var/list/errors = list()
	for(var/value in list(99, 100, 104, 105, 115, 124, 125))
		O.favour = value
		if(("Elemental Weapon" in K.rite_actions(M)) != (value >= 100))
			errors += "access at [value]"
		if(value >= 100)
			H.apply_elemental_weapon(O)
			if(H.melee_fire_bonus() != round(value / 5) - 10)
				errors += "bonus at [value]"
	var/obj/item/clothing/suit/armor/sister/sacredrosepower/suit = new(target)
	target.equip_to_slot_or_del(suit, slot_wear_suit)
	var/datum/extension/armor/layer = get_extension(suit, /datum/extension/armor)
	layer.set_value("laser", 100)
	layer.set_value("melee", 0)
	var/list/impact = list()
	target.apply_melee_hit(H, 10, DAMAGE_BRUTE, BP_CHEST, 0, impact = impact)
	if(target.getFireLoss() || target.getBruteLoss() <= 0 || impact["blocked"] >= 1)
		errors += "las protection"
	layer.set_value("laser", 0)
	layer.set_value("energy", 100)
	layer.set_value("melee", 100)
	target.apply_melee_hit(H, 10, DAMAGE_BRUTE, BP_CHEST, 0, impact = impact)
	var/burns = target.getFireLoss()
	if(burns <= 0 || impact["blocked"] < 0.9)
		errors += "independent fire hit"
	H.elemental_weapon_expires = REALTIMEOFDAY
	target.apply_melee_hit(H, 10, DAMAGE_BRUTE, BP_CHEST, 0)
	if(target.getFireLoss() != burns || H.melee_fire_bonus())
		errors += "expiry"
	H.apply_elemental_weapon(O)
	M.leave_chaos_body()
	if(H.melee_fire_bonus() || H.elemental_weapon_expires)
		errors += "body transfer"
	H.mind = null
	M.current = null
	for(var/datum/D in list(H, target, K, O, M))
		qdel(D)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Las armour checked separately.")
	return TRUE

/datum/unit_test/trait/pact_aspect
	name = "Bloodpact aspects refresh separately from Strength"

/datum/unit_test/trait/pact_aspect/start_test()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	var/datum/mind/M = new
	var/datum/blood_oath/O = new
	M.chaos_oath = O
	var/obj/decal/cleanable/chaos_circle/khorne/K = new
	var/valid = ("Aspect" in K.rite_actions(M)) && !("Hellfire" in K.rite_actions(M))
	for(var/favour in list(40, 74, 75, 125))
		O.favour = favour
		valid = valid && (("Hellfire" in K.rite_actions(M)) == (favour >= 75))
	O.favour = 0
	H.apply_chaos_boon(O)
	var/expiry = H.chaos_boon_expires
	var/accuracy = H.melee_accuracy_mods()
	var/evasion = H.get_projectile_evasion()
	H.apply_pact_aspect(O, "Overlord")
	valid = valid && H.melee_accuracy_mods() == accuracy - 2 && abs(H.get_projectile_evasion() - evasion - 0.4) < 0.001
	H.pact_aspect_expires -= 30 MINUTES
	O.favour = 125
	H.apply_pact_aspect(O, "Overlord")
	valid = valid && H.melee_accuracy_mods() == accuracy - 9 && abs(H.pact_aspect_expires - REALTIMEOFDAY - 1 HOUR) <= 1 SECOND
	H.apply_pact_aspect(O, "Berserk")
	valid = valid && H.melee_accuracy_mods() == accuracy && H.movement_delay_multiplier == 0.90
	valid = valid && abs(H.physiology_multiplier("melee_damage") - 1.18) < 0.001
	H.apply_pact_aspect(O, "Wrath")
	valid = valid && H.movement_delay_multiplier == 1 && H.incoming_damage_multiplier() == 0.90
	valid = valid && abs(H.physiology_multiplier("pain") - 0.92 * 0.75) < 0.001
	H.apply_pact_aspect(O, "Invalid")
	valid = valid && H.pact_aspect == "Wrath" && H.chaos_boon_expires == expiry
	H.end_pact_aspect()
	valid = valid && !H.pact_aspect_expires && H.incoming_damage_multiplier() == 1 && H.physiology_multiplier("pain") == 0.92
	for(var/datum/D in list(H, K, O, M))
		qdel(D)
	if(valid)
		pass("Strength preserved.")
	else
		fail("Incorrect aspect access, scaling, duration or cleanup.")
	return TRUE

/datum/unit_test/trait/chaos_boons
	name = "Chaos boons scale by patron and replace the previous blessing"

/datum/unit_test/trait/chaos_boons/start_test()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	var/datum/chaos_oath/tzeentch/T = new
	var/datum/chaos_oath/nurgle/N = new
	var/valid = TRUE
	var/list/stability = list(20, 35, 50, 75, 100)
	for(var/rank in list(0, 15, 40, 75, 125))
		T.favour = rank
		N.favour = rank
		H.apply_chaos_boon(T)
		var/energy = H.ward_damage_multiplier(DAMAGE_BURN, DAMAGE_FLAG_LASER)
		var/bullet = H.ward_damage_multiplier(DAMAGE_BRUTE, DAMAGE_FLAG_BULLET)
		var/melee = H.ward_damage_multiplier(DAMAGE_BRUTE, DAMAGE_FLAG_MELEE)
		valid = valid && energy < bullet && bullet < melee && melee < 1 && !H.resists_wound_infection()
		valid = valid && H.ward_damage_multiplier(DAMAGE_BURN, DAMAGE_FLAG_EXPLODE) == 1
		valid = valid && H.ward_damage_multiplier(DAMAGE_BRUTE, DAMAGE_FLAG_ENERGY) == energy && H.ward_damage_multiplier(DAMAGE_BURN, DAMAGE_FLAG_ENERGY | DAMAGE_FLAG_EXPLODE) == 1
		H.apply_chaos_boon(N)
		valid = valid && H.physiology_modifiers["chaos_boon"]["organ_stability"] == stability[N.favour_stage()] && H.physiology_multiplier("energy_ward") == 1
		valid = valid && H.physiology_multiplier("brute") == H.physiology_multiplier("burn")
	valid = valid && H.resists_wound_infection() && H.resists_organ_cascade() && H.physiology_multiplier("pain") == 0.40
	H.end_chaos_boon()
	valid = valid && !H.resists_organ_cascade() && !H.resists_wound_infection() && H.physiology_multiplier("pain") == 1
	qdel(T)
	qdel(N)
	qdel(H)
	if(valid)
		pass("Boons cleared independently.")
	else
		fail("Incorrect patron defence or boon cleanup.")
	return TRUE

/datum/unit_test/trait/rite_blood
	name = "Human blood stays proportional in mixed and poured samples"

/datum/unit_test/trait/rite_blood/start_test()
	var/mob/living/carbon/human/H = new(get_safe_turf(), SPECIES_HUMAN)
	var/obj/item/reagent_containers/glass/beaker/B = new(H)
	H.put_in_active_hand(B)
	var/datum/reagents/mix = new(60, GLOB.temp_reagents_holder)
	var/ok = TRUE
	for(var/human_first in list(TRUE, FALSE))
		B.reagents.clear_reagents()
		mix.clear_reagents()
		mix.add_reagent(/datum/reagent/blood, human_first ? 1 : 19, list("species" = human_first ? SPECIES_HUMAN : SPECIES_TAU))
		mix.add_reagent(/datum/reagent/blood, human_first ? 19 : 1, list("species" = human_first ? SPECIES_TAU : SPECIES_HUMAN))
		mix.trans_to_holder(B.reagents, 10)
		ok = ok && !H.holds_rite_blood(B, 1)
		mix.trans_to_holder(B.reagents, 10)
		ok = ok && H.holds_rite_blood(B, 1) && !H.holds_rite_blood(B, 5)
		B.reagents.add_reagent(/datum/reagent/blood, 9, list("blood_species" = SPECIES_HUMAN))
		H.set_warp_favour(1)
		H.adjust_warp_power(-1)
		ok = ok && !H.pay_rite_blood(B, 10, null, "Oath of Blood") && B.reagents.total_volume == 29 && H.warp_power == 4
		H.adjust_warp_power(1)
		ok = ok && H.pay_rite_blood(B, 10, null, "Oath of Blood") && !H.warp_power && !H.holds_rite_blood(B, 1) && B.reagents.total_volume == 19
		H.set_warp_favour(0)
	B.reagents.clear_reagents()
	B.reagents.add_reagent(/datum/reagent/blood, 20)
	ok = ok && !H.holds_rite_blood(B, 1)
	B.reagents.clear_reagents()
	H.take_blood(B, 10)
	B.reagents.add_reagent(/datum/reagent/blood, 10)
	ok = ok && H.holds_rite_blood(B, 10) && !H.holds_rite_blood(B, 11)
	qdel(mix)
	qdel(H)
	if(ok)
		pass("Both pour orders agreed.")
	else
		fail("Mixed blood changed the eligible volume.")
	return TRUE

/datum/unit_test/trait/chaos_transfer
	name = "Chaos allegiance, training and delayed kill credit"

/datum/unit_test/trait/chaos_transfer/start_test()
	var/mob/living/carbon/human/A = new(null, SPECIES_HUMAN)
	var/mob/living/carbon/human/B = new(null, SPECIES_HUMAN)
	var/mob/living/carbon/human/V = new(null, SPECIES_HUMAN)
	var/datum/mind/M = new
	var/datum/mind/N = new
	A.mind = M
	M.current = A
	var/datum/blood_oath/O = new
	M.chaos_oath = O
	O.favour = 125
	O.patron = GLOB.bloodpact
	GLOB.bloodpact.current_antagonists |= M
	A.last_faction = "home"
	A.faction = GLOB.bloodpact.faction
	B.faction = "visitor"
	var/base_brute = A.physiology_multiplier("brute")
	var/base_pain = A.felt_pain_multiplier()
	A.GrantTrait(/singleton/trait/bloodpact, TRAIT_LEVEL_MAJOR, "job")
	A.apply_chaos_boon(O)
	A.apply_pact_aspect(O, "Wrath")
	var/bonuses = abs(A.physiology_multiplier("brute") * A.incoming_damage_multiplier() - base_brute * 0.684) < 0.001 && abs(A.felt_pain_multiplier() - base_pain * 0.43875) < 0.001
	V.pact_record()
	V.pact_remains.player = TRUE
	V.apply_damage(0.001, DAMAGE_BRUTE, BP_CHEST, pact_source = A, damage_scale = 1)
	var/rounded = !V.pact_attacker
	V.apply_damage(3, DAMAGE_BRUTE, BP_CHEST, pact_source = A, damage_scale = 1)
	var/recorded = V.recent_pact_attacker() == A
	M.transfer_to(B)
	var/transferred = A.faction == "home" && B.faction == GLOB.bloodpact.faction && B.warp_favour_stage == 5 && !A.chaos_boon_expires && !A.pact_aspect
	N.current = A
	A.mind = N
	N.chaos_oath = new /datum/blood_oath
	V.award_pact_kill()
	var/credit = !N.chaos_oath.favour && !V.pact_remains.kill_claimed
	B.skillset.skill_list[SKILL_VIGOR] = SKILL_LEGEND
	var/datum/skillset/skills = B.skillset
	GLOB.bloodpact.remove_antagonist(M)
	var/removal = B.skillset == skills && B.get_skill_value(SKILL_VIGOR) == SKILL_LEGEND && B.faction == "visitor" && !B.warp_favour_stage
	for(var/datum/D in list(M,N,O,A,B,V))
		qdel(D)
	if(bonuses && rounded && recorded && transferred && credit && removal)
		pass("No credit after transfer.")
	else
		fail("Bonuses [bonuses], rounded hit [rounded], attacker [recorded], transfer [transferred], credit [credit], removal [removal].")
	return TRUE

/datum/unit_test/trait/chaos_thralls
	name = "Mindslave and Craft Flesh control"

/datum/unit_test/trait/chaos_thralls/start_test()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/A = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/B = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	A.real_name = "First"
	B.real_name = "Second"
	var/datum/mind/M = new
	H.mind = M
	M.current = H
	var/list/errors = list()
	var/datum/objective/personal = new
	M.objectives += personal
	H.skillset.skill_list[SKILL_VIGOR] = SKILL_LEGEND
	var/datum/skillset/skills = H.skillset
	for(var/mob/living/controller in list(A, B))
		if(!GLOB.thralls.add_antagonist(M, new_controller = controller))
			errors += "binding to [controller.real_name]"
			break
		var/datum/objective/thrall_obedience/O = locate() in M.objectives
		if(!O || !findtext(O.explanation_text, controller.real_name) || GLOB.thralls.add_antagonist(M, new_controller = H) || GLOB.thralls.thrall_controllers["\ref[M]"] != controller)
			errors += "controller or objective for [controller.real_name]"
		if(H.can_take_chaos_oath() || GLOB.bloodpact.induct(H, "Test"))
			errors += "recruited an existing thrall"
		GLOB.thralls.remove_antagonist(M)
		if(GLOB.thralls.thrall_controllers["\ref[M]"] || length(M.objectives) != 1 || !(personal in M.objectives))
			errors += "controller or objectives after release"
		if(H.skillset != skills || H.get_skill_value(SKILL_VIGOR) != SKILL_LEGEND)
			errors += "thrall training"
	M.objectives -= personal
	if(!GLOB.nurgle_cult.induct(H))
		errors += "Nurgle induction"
	else
		var/datum/chaos_oath/nurgle/oath = M.chaos_oath
		var/datum/ai_holder/human/thrall/ai = new(A)
		A.ai_holder = ai
		oath.bind_thrall(H, ai)
		var/command = /mob/living/carbon/human/proc/command_thrall
		if(ai.leader != H || !(command in H.verbs))
			errors += "initial command"
		M.transfer_to(B)
		if(ai.leader || (command in H.verbs) || !(command in B.verbs))
			errors += "command after transfer"
		ai.set_follow(B)
		ai.target = H
		GLOB.nurgle_cult.remove_antagonist(M)
		if(ai.leader || ai.target || (command in B.verbs))
			errors += "orders after oath removal"
	for(var/datum/D in list(personal, M, H, A, B))
		qdel(D)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Control and training preserved.")
	return TRUE

/datum/unit_test/trait/rite_interruptions
	name = "Chaos ceremonies and offerings expire when invalidated"

/datum/unit_test/trait/rite_interruptions/start_test()
	var/turf/T = get_safe_turf()
	var/mob/living/carbon/human/H = new(T, SPECIES_HUMAN)
	var/obj/decal/cleanable/chaos_circle/khorne/C = new(T)
	var/datum/chaos_invocation/rite = new
	rite.circle = C
	C.active_rite = rite
	rite.watch(H)
	H.forceMove(get_step(T, NORTH))
	H.forceMove(T)
	var/ok = !!rite.interruption
	qdel(rite)
	ok = ok && !C.active_rite
	var/obj/item/clothing/head/helmet/flak/helm = new(T)
	ok = ok && C.sole_armour() == helm
	var/obj/item/clothing/head/helmet/flak/extra = new(T)
	ok = ok && !C.sole_armour()
	var/mob/living/carbon/human/leader = new(T, SPECIES_HUMAN)
	var/datum/mind/M = new
	M.current = leader
	leader.mind = M
	M.chaos_oath = new /datum/blood_oath
	H.sacrifice_circle = weakref(C)
	H.sacrifice_oath = weakref(M.chaos_oath)
	H.sacrifice_leader = weakref(M)
	leader.led_sacrifice = weakref(H)
	M.leave_chaos_body()
	ok = ok && !H.sacrifice_circle && !H.sacrifice_oath && !leader.led_sacrifice
	var/obj/structure/bloodpact_shrine/S = new(T)
	H.stat = DEAD
	S.dedicate(H)
	ok = ok && H.pact_shrine == S && H.near_pact_shrine()
	H.set_stat(CONSCIOUS)
	ok = ok && QDELETED(S) && !H.pact_shrine
	for(var/datum/D in list(H, C, helm, extra, M, leader))
		qdel(D)
	if(ok)
		pass("Invalid offerings expired.")
	else
		fail("A ceremony or shrine retained invalid state.")
	return TRUE

/datum/unit_test/trait/chaos_armour
	name = "Chaos armour bonuses follow the suit slot"

/datum/unit_test/trait/chaos_armour/start_test()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	H.set_physiology_modifiers("test", list("toxins" = 0.9))
	H.add_movement_modifier("test_speed", 0.9)
	var/list/coats = list(
		/obj/item/clothing/suit/armor/grim/cult/bloodpact = list(3, 1, 0.96),
		/obj/item/clothing/suit/armor/grim/cult/bloodpact/masterwork = list(3, 1, 0.96),
		/obj/item/clothing/suit/armor/grim/cult/bloodpact/masterwork/commando = list(3, 1, 1),
		/obj/item/clothing/suit/armor/grim/cult/bloodpact/broken = list(3, 1, 1),
		/obj/item/clothing/suit/armor/grim/cult/tzee = list(3.15, 1, 1),
		/obj/item/clothing/suit/armor/grim/cult/tzee/masterwork = list(3.24, 1, 1),
		/obj/item/clothing/suit/armor/grim/cult/nurgle = list(3, 0.80, 1),
		/obj/item/clothing/suit/armor/grim/cult/nurgleheavy = list(3, 0.70, 1)
	)
	var/failed
	for(var/path in coats)
		var/list/expected = coats[path]
		var/obj/item/clothing/suit/armor/coat = new path
		H.equip_to_slot(coat, slot_wear_suit, FALSE)
		if(H.wear_suit != coat || abs(H.movement_delay_multiplier - 0.9 * expected[3]) > 0.0001)
			failed = path
		if(abs(H.psyker_recovery_rate(3) - expected[1]) > 0.0001 || abs(H.physiology_multiplier("toxins") - 0.9 * expected[2]) > 0.0001 || H.physiology_multiplier("radiation") != expected[2])
			failed = path
		H.u_equip(coat)
		if(abs(H.movement_delay_multiplier - 0.9) > 0.0001)
			failed = path
		if(H.psyker_recovery_rate(3) != 3 || H.physiology_multiplier("toxins") != 0.9 || H.physiology_multiplier("radiation") != 1)
			failed = path
		qdel(coat)
	qdel(H)
	if(failed)
		fail("Incorrect bonuses while wearing or removing [failed].")
	else
		pass("Coat bonuses cleared.")
	return TRUE

/datum/unit_test/trait/job_endurance
	name = "Job pain tolerance and load bonuses follow their sources"

/datum/unit_test/trait/job_endurance/start_test()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	var/pain = /singleton/trait/general/pain_tolerance
	var/job = /datum/job
	var/base_grip = H.grapple_multiplier("strength")
	H.GrantTrait(pain, TRAIT_LEVEL_MINOR, job)
	H.GrantTrait(/singleton/trait/general/hard_labour, TRAIT_LEVEL_EXISTS, job)
	var/labour = H.felt_pain_multiplier() == 0.90 && H.physiology_multiplier("load") == 0.85 && abs(H.grapple_multiplier("strength") - base_grip * 1.08) < 0.0001
	H.GrantTrait(pain, TRAIT_LEVEL_MAJOR, "second")
	var/stronger = H.felt_pain_multiplier() == 0.60 && !(H.species.species_flags & SPECIES_FLAG_NO_PAIN)
	H.RevokeTrait(pain, "second")
	H.RevokeTrait(/singleton/trait/general/hard_labour, job)
	var/restored = H.felt_pain_multiplier() == 0.90 && H.physiology_multiplier("load") == 1 && H.grapple_multiplier("strength") == base_grip
	H.RevokeTrait(pain, job)
	restored = restored && H.felt_pain_multiplier() == 1
	qdel(H)
	if(labour && stronger && restored)
		pass("Endurance bonuses cleared.")
	else
		fail("Unexpected job modifiers. Labour [labour], stronger [stronger], restored [restored].")
	return TRUE

/datum/unit_test/trait/evasion_training
	name = "Size reduces innate evasion independently of training"

/datum/unit_test/trait/evasion_training/start_test()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	H.skillset.skill_list.Remove(SKILL_DEXTERITY)
	H.skillset.default_value = SKILL_EXPERIENCED
	var/valid = H.get_skill_value(SKILL_DEXTERITY) == SKILL_EXPERIENCED && abs(H.get_projectile_evasion() - 0.6) < 0.001
	for(var/size in list(MOB_MEDIUM, MOB_LARGE, MOB_HUGE))
		H.mob_size = size
		H.skillset.skill_list[SKILL_DEXTERITY] = SKILL_TRAINED
		var/base = H.get_projectile_evasion()
		H.skillset.skill_list[SKILL_DEXTERITY] = SKILL_EXPERIENCED
		valid = valid && abs(H.get_projectile_evasion() - base - 0.6) < 0.001
	qdel(H)
	var/mob/living/carbon/human/P = new(null, SPECIES_PURESTRAIN)
	valid = valid && abs(P.get_projectile_evasion() - 2.1) < 0.001
	qdel(P)
	if(valid)
		pass("Training bonus preserved.")
	else
		fail("Evasion disagreed with training or innate size scaling.")
	return TRUE

/datum/unit_test/trait/vigor_control
	name = "Vigor scales contested grips and stacks with origins"

/datum/unit_test/trait/vigor_control/start_test()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	var/mob/living/carbon/human/other = new(null, SPECIES_HUMAN)
	var/datum/grab/normal/struggle/grip = new
	H.set_cultural_value(TAG_HOMEWORLD, "Verghast", TRUE)
	H.skillset.skill_list[SKILL_VIGOR] = SKILL_TRAINED
	var/base_time = grip.contested_grab_time(H, other)
	var/base_break = grip.get_break_chance(H, other)
	var/valid = base_time == 18 && abs(H.grapple_multiplier("resistance") - 1.07) < 0.0001
	for(var/rank in SKILL_UNSKILLED to SKILL_DEMIGOD + 1)
		H.skillset.skill_list[SKILL_VIGOR] = rank
		var/bonus = clamp(0.75 * (rank - SKILL_TRAINED), 0, 3.75)
		var/duration = grip.contested_grab_time(H, other)
		valid = valid && H.vigor_control_bonus() == bonus && H.grapple_multiplier("strength") == 1
		valid = valid && duration <= base_time && duration >= base_time - (bonus ? 1 : 0)
		valid = valid && abs(grip.get_break_chance(H, other) - base_break * (1 + bonus / 100)) < 0.001
	qdel(grip)
	qdel(other)
	qdel(H)
	if(valid)
		pass("Vigor stayed within the cap.")
	else
		fail("Unexpected Vigor scaling or contested grab time.")
	return TRUE


/datum/unit_test/trait/regimental_training
	name = "Regimental training scales species resistance and preserves other sources"

/datum/unit_test/trait/regimental_training/start_test()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	var/base_toxins = H.species.get_toxins_mod(H)
	var/base_radiation = H.species.get_radiation_mod(H)
	var/base_cold = 1 - H.get_cold_protection(200)
	var/base_grip = H.grapple_multiplier("strength")
	var/base_duration = H.grapple_multiplier("duration")
	var/job = /datum/job
	var/siege = /singleton/trait/general/siege_veteran
	var/winter = /singleton/trait/general/winter_campaigner
	var/restraint = /singleton/trait/general/restraint_training
	H.GrantTrait(siege, TRAIT_LEVEL_EXISTS, job)
	H.GrantTrait(siege, TRAIT_LEVEL_EXISTS, job)
	var/krieg = abs(H.species.get_toxins_mod(H) - base_toxins * 0.85) < 0.0001 && abs(H.species.get_radiation_mod(H) - base_radiation * 0.80) < 0.0001
	H.RevokeTrait(siege, job)
	H.GrantTrait(winter, TRAIT_LEVEL_EXISTS, job)
	var/valhalla = abs(1 - H.get_cold_protection(200) - base_cold * 0.70) < 0.0001 && H.physiology_multiplier("heat_exposure") == 1.10
	valhalla = valhalla && H.load_multiplier == 0.75 && H.sprint_cost_multiplier == 0.90
	H.RevokeTrait(winter, job)
	var/jungle = /singleton/trait/general/jungle_fighter
	H.skillset.skill_list[SKILL_STRENGTH] = SKILL_MASTER
	H.skillset.skill_list[SKILL_DEXTERITY] = SKILL_BASIC
	H.move_intent = GET_SINGLETON(/singleton/move_intent/walk)
	H.GrantTrait(jungle, TRAIT_LEVEL_EXISTS, job)
	var/catachan = H.get_attribute(SKILL_STRENGTH) == 22 && H.get_skill_value(SKILL_STRENGTH) == SKILL_MASTER
	catachan = catachan && H.get_attribute(SKILL_DEXTERITY) == 10 && H.get_skill_value(SKILL_DEXTERITY) == SKILL_BASIC
	catachan = catachan && abs(H.footstep_volume_multiplier() - 0.80) < 0.0001 && H.physiology_multiplier("heat_exposure") == 0.75
	H.RevokeTrait(jungle, job)
	var/scars = /singleton/trait/general/krieg_grenadier
	var/base_delay = H.movement_delay_multiplier
	H.GrantTrait(scars, TRAIT_LEVEL_EXISTS, job)
	krieg = krieg && H.physiology_bonus("ranged_accuracy_points") == -3 && !H.physiology_bonus("accuracy_points") && abs(H.movement_delay_multiplier - base_delay * 1.04) < 0.0001
	H.RevokeTrait(scars, job)
	H.GrantTrait(restraint, TRAIT_LEVEL_EXISTS, job)
	var/holds = abs(H.grapple_multiplier("strength") - base_grip * 1.10) < 0.0001 && abs(H.grapple_multiplier("duration") - base_duration * 0.90) < 0.0001
	H.RevokeTrait(restraint, job)
	var/restored = H.species.get_toxins_mod(H) == base_toxins && H.species.get_radiation_mod(H) == base_radiation && H.grapple_multiplier("strength") == base_grip && H.physiology_multiplier("cold_exposure") == 1
	restored = restored && H.movement_delay_multiplier == base_delay && H.load_multiplier == 1 && H.sprint_cost_multiplier == 1 && H.footstep_volume_multiplier() == 1 && !H.physiology_bonus("ranged_accuracy_points")
	qdel(H)
	if(krieg && valhalla && catachan && holds && restored)
		pass("Training bonuses cleared.")
	else
		fail("Unexpected job training. Krieg [krieg], Valhalla [valhalla], Catachan [catachan], holds [holds], restored [restored].")
	return TRUE

/datum/unit_test/trait/walking_noise
	name = "Walking volume follows Dexterity"

/datum/unit_test/trait/walking_noise/start_test()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	H.move_intent = GET_SINGLETON(/singleton/move_intent/walk)
	H.skillset.skill_list[SKILL_DEXTERITY] = SKILL_BASIC
	var/list/errors = list()
	for(var/score in list(1, 6, 7, 10, 14, 18, 22, 30))
		H.set_attribute_modifier("test", list(SKILL_DEXTERITY = score - 6))
		var/expected = max(0.20, 1 - (score - 6) * 0.05)
		if(abs(H.footstep_volume_multiplier() - expected) > 0.0001)
			errors += "[score] Dexterity gave [H.footstep_volume_multiplier()], expected [expected]"
	H.power_armour = GET_SINGLETON(/singleton/power_armour/astartes)
	if(abs(H.footstep_volume_multiplier() - 0.60) > 0.0001)
		errors += "armoured volume [H.footstep_volume_multiplier()]"
	H.power_armour = null
	H.move_intent = GET_SINGLETON(/singleton/move_intent/run)
	if(H.footstep_volume_multiplier() != 1)
		errors += "running volume [H.footstep_volume_multiplier()]"
	qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Volumes matched.")
	return TRUE

/datum/unit_test/trait/fieldcraft
	name = "Fieldcraft reads the latest tracks without a blood sample"

/datum/unit_test/trait/fieldcraft/start_test()
	var/obj/decal/cleanable/blood/tracks/footprints/T = new(null)
	var/valid = !T.read_trail()
	T.AddTracks(list(), NORTH, NORTHEAST)
	valid = valid && findtext(T.read_trail(), "northeast")
	var/datum/fluidtrack/east = T.setdirs["64"]
	east.wet--
	valid = valid && findtext(T.read_trail(), "north.") && !findtext(T.read_trail(), "east")
	qdel(T)
	if(valid)
		pass("Tracks show the latest exit.")
	else
		fail("A trail gave an incorrect direction.")
	return TRUE


/datum/unit_test/trait/admin_spawn_skills
	name = "Admin spawns use species ranks until trained"

/datum/unit_test/trait/admin_spawn_skills/start_test()
	var/mob/living/carbon/human/H = admin_spawn_atom(/mob/living/carbon/human, null)
	var/mob/living/carbon/human/other = new(null, SPECIES_HUMAN)
	var/valid = !other.skillset.admin_spawn && !length(other.skillset.skill_list)
	H.skillset.obtain_from_mob(other)
	for(var/skill in list(SKILL_WILLPOWER, SKILL_DEXTERITY, SKILL_VIGOR, SKILL_GUNS, SKILL_COMBAT))
		valid = valid && H.skillset.skill_list[skill] == SKILL_TRAINED

	H.set_species(SPECIES_KROOT)
	H.reset_skillset()
	valid = valid && H.get_skill_value(SKILL_DEXTERITY) == SKILL_MASTER
	H.set_species(SPECIES_OGRYN)
	valid = valid && H.get_skill_value(SKILL_VIGOR) == SKILL_LEGEND && H.get_skill_value(SKILL_DEXTERITY) == SKILL_TRAINED
	H.set_species(SPECIES_ORK)
	valid = valid && !H.skillset.skills_transferable && H.get_skill_value(SKILL_DEXTERITY) == SKILL_TRAINED && H.get_skill_value(SKILL_VIGOR) == SKILL_MASTER
	H.set_species(SPECIES_PURESTRAIN)
	valid = valid && !H.skillset.skills_transferable && H.get_skill_value(SKILL_DEXTERITY) == SKILL_EXPERIENCED && H.get_skill_value(SKILL_COMBAT) == SKILL_MASTER
	H.set_species(SPECIES_HUMAN)
	valid = valid && H.skillset.skills_transferable && H.get_skill_value(SKILL_VIGOR) == SKILL_TRAINED

	other.skillset.skill_list[SKILL_WILLPOWER] = SKILL_LEGEND
	H.skillset.obtain_from_mob(other)
	H.set_species(SPECIES_PSYKER)
	valid = valid && !H.skillset.admin_spawn && H.get_skill_value(SKILL_WILLPOWER) == SKILL_LEGEND
	qdel(H)

	H = admin_spawn_atom(/mob/living/carbon/human, null)
	var/datum/job/job = new
	job.min_skill = list(SKILL_DEXTERITY = SKILL_EXPERIENCED)
	H.skillset.obtain_from_job(job)
	H.set_species(SPECIES_KROOT)
	valid = valid && !H.skillset.admin_spawn && H.get_skill_value(SKILL_DEXTERITY) == SKILL_EXPERIENCED
	qdel(job)
	qdel(H)
	qdel(other)
	if(valid)
		pass("Training took precedence.")
	else
		fail("Admin spawn ranks, fixed skills or transferred training were incorrect.")
	return TRUE


/datum/unit_test/trait/kroot_dna
	name = "Kroot gain each adaptation once and keep the stronger build"

/datum/unit_test/trait/kroot_dna/start_test()
	var/mob/living/carbon/human/H = new(null, SPECIES_KROOT)
	var/obj/item/organ/internal/brain/brain = H.internal_organs_by_name[BP_BRAIN]
	var/base_health = H.maxhealth
	var/base_brain = brain.max_damage
	var/base_strength = H.get_attribute(SKILL_STRENGTH)
	var/ogryn_bonus = round(H.species.total_health * 0.06, 1)
	var/astartes_bonus = round(H.species.total_health * 0.10, 1)
	var/base_grip = H.grapple_multiplier("strength")
	var/base_vigor = H.get_attribute(SKILL_VIGOR)
	H.skillset.skill_list[SKILL_WILLPOWER] = SKILL_LEGEND
	var/human = H.assimilate_kroot_dna(all_species[SPECIES_HUMAN])
	human = human && !H.assimilate_kroot_dna(all_species[SPECIES_SPACER]) && H.get_attribute(SKILL_WILLPOWER) == 24
	H.skillset.skill_list[SKILL_WILLPOWER] = SKILL_MASTER + 0.75
	human = human && H.get_attribute(SKILL_WILLPOWER) == 23 && H.get_skill_value(SKILL_WILLPOWER) == SKILL_MASTER
	var/mob/living/carbon/human/other = new(null, SPECIES_HUMAN)
	other.skillset.obtain_from_mob(H)
	human = human && other.get_attribute(SKILL_WILLPOWER) == 21
	H.skillset.obtain_from_mob(other)
	human = human && H.get_attribute(SKILL_WILLPOWER) == 23
	qdel(other)
	var/ogryn = H.assimilate_kroot_dna(all_species[SPECIES_OGRYN])
	ogryn = ogryn && !H.assimilate_kroot_dna(all_species[SPECIES_OGRYN]) && H.maxhealth == base_health + ogryn_bonus && brain.max_damage == base_brain + ogryn_bonus
	ogryn = ogryn && H.get_attribute(SKILL_STRENGTH) == base_strength + 2 && abs(H.grapple_multiplier("strength") - base_grip * 1.04) < 0.0001 && H.physiology_multiplier("melee_damage") == 1.04
	var/astartes = H.assimilate_kroot_dna(all_species[SPECIES_ASTARTES])
	astartes = astartes && !H.assimilate_kroot_dna(all_species[SPECIES_OGRYN]) && H.maxhealth == base_health + astartes_bonus && brain.max_damage == base_brain + astartes_bonus
	astartes = astartes && H.get_attribute(SKILL_STRENGTH) == base_strength + 3 && abs(H.grapple_multiplier("strength") - base_grip * 1.06) < 0.0001 && H.physiology_multiplier("melee_damage") == 1.06
	H.add_movement_modifier("test", 0.9)
	var/tau = H.assimilate_kroot_dna(all_species[SPECIES_TAU])
	tau = tau && !H.assimilate_kroot_dna(all_species[SPECIES_TAU]) && abs(H.movement_delay_multiplier - 0.864) < 0.0001
	var/ate_chimera = H.assimilate_kroot_dna(all_species[SPECIES_CHIMERA])
	ate_chimera = ate_chimera && !H.assimilate_kroot_dna(all_species[SPECIES_CHIMERA]) && H.get_attribute(SKILL_VIGOR) == base_vigor + 2
	H.set_species(SPECIES_HUMAN)
	var/cleared = !H.assimilate_kroot_dna(all_species[SPECIES_TAU]) && H.get_skill_value(SKILL_WILLPOWER) == SKILL_MASTER
	cleared = cleared && H.get_attribute(SKILL_WILLPOWER) == 21 && H.get_attribute(SKILL_VIGOR) == base_vigor
	cleared = cleared && H.get_attribute(SKILL_STRENGTH) == base_strength && !H.physiology_health_bonus && H.movement_delay_multiplier == 0.9 && H.physiology_multiplier("melee_damage") == 1
	qdel(H)
	if(human && ogryn && astartes && tau && ate_chimera && cleared)
		pass("No duplicate adaptations.")
	else
		fail("Human [human], Ogryn [ogryn], Astartes [astartes], Tau [tau], Chimera [ate_chimera], cleared [cleared].")
	return TRUE


/datum/unit_test/trait/kroot_blood
	name = "Blood records species without identifying a Mechanicus rank"

/datum/unit_test/trait/kroot_blood/start_test()
	var/obj/decal/cleanable/blood/B = new(null)
	B.record_blood_species(all_species[SPECIES_MAGOS_EXPLORATOR])
	B.record_blood_species(all_species[SPECIES_PSYKER])
	B.record_blood_species(all_species[SPECIES_HUMAN])
	B.record_blood_species(all_species[SPECIES_TAU])
	var/valid = length(B.blood_species) == 2 && (SPECIES_HUMAN in B.blood_species) && (SPECIES_TAU in B.blood_species)
	B.clean_blood()
	valid = valid && !length(B.blood_species)
	B.basecolor = SYNTH_BLOOD_COLOUR
	B.record_blood_species(all_species[SPECIES_OGRYN])
	valid = valid && !length(B.blood_species)
	qdel(B)
	if(valid)
		pass("Blood traces cleared.")
	else
		fail("Blood species handling failed.")
	return TRUE


/datum/unit_test/trait/ork_organs
	name = "Ork circulation, toxin response and language"

/datum/unit_test/trait/ork_organs/start_test()
	var/mob/living/carbon/human/H = new(null, SPECIES_ORK)
	var/obj/item/organ/internal/heart/P = H.internal_organs_by_name[BP_HEART]
	var/obj/item/organ/internal/heart/S = H.internal_organs_by_name[BP_SECONDARY_HEART]
	var/normal = H.get_circulating_heart() == P && H.get_blood_circulation() == 100
	var/language = H.default_language == all_languages[LANGUAGE_ORKISH] && (all_languages[LANGUAGE_ORKISH] in H.languages) && (all_languages[LANGUAGE_LOW_GOTHIC] in H.languages) && !(all_languages[LANGUAGE_CULT] in H.languages)
	var/obj/item/organ/external/chest = H.get_organ(BP_CHEST)
	chest.status |= ORGAN_ARTERY_CUT
	H.nutrition = 100
	var/before = H.vessel.total_volume
	var/expected = floor(before / 400 * chest.arterial_bleed_severity) * 0.75
	H.handle_organs()
	var/bleeding = expected > 0 && abs(before - H.vessel.total_volume - expected) < 0.01
	chest.status &= ~ORGAN_ARTERY_CUT
	H.nutrition = 350
	before = H.vessel.total_volume
	S.Process()
	var/digestion = H.vessel.total_volume > before && H.nutrition < 350
	H.regenerate_blood(100)
	H.adjustToxLoss(10)
	var/toxins = H.getToxLoss() > 0 && H.getToxLoss() < 8
	P.pulse = PULSE_NONE
	var/backup = H.get_circulating_heart() == S && !H.is_asystole() && H.pulse() == PULSE_NORM && H.get_blood_circulation() == 85
	S.pulse = PULSE_NONE
	var/arrest = H.is_asystole() && H.pulse() == PULSE_NONE && H.get_blood_circulation() < BLOOD_VOLUME_SURVIVE
	P.pulse = PULSE_NORM
	S.pulse = PULSE_NORM
	P.damage = P.max_damage * 0.4
	backup = backup && H.get_circulating_heart() == S && H.get_blood_circulation() == 85
	S.damage = S.max_damage * 0.4
	backup = backup && H.get_circulating_heart() == P
	S.damage = 0
	P.damage = P.min_broken_damage
	backup = backup && H.get_circulating_heart() == S
	P.removed(null, FALSE)
	backup = backup && H.get_circulating_heart() == S && !H.is_asystole()
	S.damage = S.min_broken_damage
	arrest = arrest && H.is_asystole() && H.pulse() == PULSE_NONE
	S.damage = 0
	P.damage = 0
	P.status &= ~ORGAN_CUT_AWAY
	P.replaced(H, chest)
	backup = backup && H.get_circulating_heart() == P && !H.is_asystole()
	H.set_species(SPECIES_HUMAN)
	var/reset = !H.internal_organs_by_name[BP_SECONDARY_HEART] && !(all_languages[LANGUAGE_ORKISH] in H.languages)
	qdel(H)
	if(normal && language && toxins && bleeding && digestion && backup && arrest && reset)
		pass("One shared circulation.")
	else
		fail("Normal [normal], language [language], toxins [toxins], bleeding [bleeding], digestion [digestion], backup [backup], arrest [arrest], reset [reset].")
	return TRUE

/datum/unit_test/trait/ork_recovery
	name = "Ork heart restart and natural recovery"

/datum/unit_test/trait/ork_recovery/start_test()
	var/mob/living/carbon/human/H = new(null, SPECIES_ORK)
	var/obj/item/organ/internal/heart/P = H.internal_organs_by_name[BP_HEART]
	var/obj/item/organ/internal/heart/S = H.internal_organs_by_name[BP_SECONDARY_HEART]
	var/obj/item/shockpaddles/paddles = new(null)
	var/eligible = !paddles.can_defib(H)
	P.pulse = PULSE_NONE
	H.shock_stage = 10
	var/partial = H.resuscitate() && P.pulse && S.pulse && H.shock_stage == 10
	S.pulse = PULSE_NONE
	partial = partial && H.resuscitate() && S.pulse
	P.pulse = PULSE_NONE
	S.pulse = PULSE_NONE
	var/both = H.resuscitate() && P.pulse && S.pulse
	S.pulse = PULSE_NONE
	S.damage = S.min_broken_damage
	var/broken = !H.resuscitate() && !S.pulse
	S.damage = 0
	H.nutrition = 200
	var/obj/item/organ/internal/stomach/stomach = H.internal_organs_by_name[BP_STOMACH]
	stomach.ingested.add_reagent(/datum/reagent/nutriment, 5)
	stomach.metabolize()
	var/base_gain = H.nutrition - 200
	S.pulse = PULSE_NORM
	H.nutrition = 200
	stomach.metabolize()
	var/digestion = base_gain > 0 && abs(H.nutrition - 200 - 1.25 * base_gain) < 0.01
	var/healing = H.physiology_multiplier("natural_healing") == 2.5
	H.set_species(SPECIES_HUMAN)
	healing = healing && H.physiology_multiplier("natural_healing") == 1
	qdel(paddles)
	qdel(H)
	if(eligible && partial && both && broken && digestion && healing)
		pass("Heart restarted.")
	else
		fail("Paddles [eligible], partial [partial], both [both], broken [broken], digestion [digestion], healing [healing].")
	return TRUE

/datum/unit_test/trait/ork_resilience
	name = "Ork infection resistance and vacuum breathing"

/datum/unit_test/trait/ork_resilience/start_test()
	var/mob/living/carbon/human/H = new(null, SPECIES_ORK)
	var/obj/item/organ/internal/lungs/ork/L = H.internal_organs_by_name[BP_LUNGS]
	var/datum/gas_mixture/vacuum = new
	var/datum/chaos_oath/nurgle/N = new
	var/stable = H.organ_stability_chance() == 85
	H.apply_chaos_boon(N)
	stable = stable && H.organ_stability_chance() == 85
	N.favour = 125
	H.apply_chaos_boon(N)
	stable = stable && H.organ_stability_chance() == 100
	H.end_chaos_boon()
	stable = stable && H.organ_stability_chance() == 85
	H.oxygen_alert = 2
	var/breathes = istype(L) && L.max_pressure_diff == 160 && !L.handle_breath(vacuum) && !H.oxygen_alert && L.handle_breath(null)
	if(istype(L))
		L.damage = L.min_broken_damage
		breathes = breathes && L.handle_breath(vacuum)
	qdel(N)
	qdel(H)
	qdel(vacuum)
	if(stable && breathes)
		pass("Vacuum required working lungs.")
	else
		fail("Ork stability [stable], breathing [breathes].")
	return TRUE

/datum/unit_test/trait/ork_wounds
	name = "Ork digestive heart repairs flesh wounds while fed"

/datum/unit_test/trait/ork_wounds/start_test()
	var/mob/living/carbon/human/H = new(null, SPECIES_ORK)
	var/obj/item/organ/internal/heart/ork/digestive/S = H.internal_organs_by_name[BP_SECONDARY_HEART]
	var/obj/item/organ/external/chest = H.get_organ(BP_CHEST)
	var/datum/wound/hole = chest.createwound(INJURY_TYPE_PIERCE, 30)
	var/datum/wound/large = chest.createwound(INJURY_TYPE_PIERCE, 50)
	var/datum/wound/incision = chest.createwound(INJURY_TYPE_CUT, 35, TRUE)
	var/obj/item/organ/external/arm = H.get_organ(BP_L_ARM)
	var/datum/wound/burn = new /datum/wound/burn/large(20, arm)
	LAZYADD(arm.wounds, burn)
	chest.update_damages()
	arm.update_damages()
	H.nutrition = 300
	S.Process()
	var/fresh = hole.damage == 30 && burn.damage == 20
	for(var/datum/wound/W in list(hole, large, incision, burn))
		W.created -= 6 SECONDS
	S.next_wound_repair = 0
	H.nutrition = 150
	S.Process()
	var/hungry = hole.damage == 30 && burn.damage == 20
	H.nutrition = 300
	S.pulse = PULSE_NONE
	S.Process()
	var/stopped = hole.damage == 30 && burn.damage == 20
	S.pulse = PULSE_NORM
	var/before = H.nutrition
	S.Process()
	S.Process()
	var/fed = hole.damage == 28 && chest.brute_dam == 113 && burn.damage == 20 && H.nutrition == before - 2
	var/obj/item/fragment = new(chest)
	hole.embedded_objects = list(fragment)
	S.next_wound_repair = 0
	S.Process()
	var/protected = hole.damage == 28 && large.damage == 50 && incision.damage == 35 && burn.damage == 19
	hole.embedded_objects = null
	qdel(fragment)
	qdel(H)
	if(fresh && hungry && stopped && fed && protected)
		pass("Healing stayed within budget.")
	else
		fail("Fresh [fresh], hungry [hungry], stopped [stopped], fed [fed], protected [protected].")
	return TRUE

/datum/unit_test/trait/ogryn_organs
	name = "Ogryn organ durability follows species changes"

/datum/unit_test/trait/ogryn_organs/start_test()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	var/list/limits = list()
	for(var/tag in list(BP_HEART, BP_LUNGS, BP_LIVER, BP_KIDNEYS, BP_STOMACH, BP_BRAIN))
		var/obj/item/organ/internal/I = H.internal_organs_by_name[tag]
		limits[tag] = I.max_damage
	H.set_species(SPECIES_OGRYN)
	var/list/errors = list()
	for(var/tag in limits)
		var/obj/item/organ/internal/I = H.internal_organs_by_name[tag]
		if(!I || I.max_damage <= limits[tag])
			errors += "Ogryn [tag]"
	H.set_species(SPECIES_HUMAN)
	for(var/tag in limits)
		var/obj/item/organ/internal/I = H.internal_organs_by_name[tag]
		if(!I || I.max_damage != limits[tag])
			errors += "Human [tag]"
	qdel(H)
	if(length(errors))
		fail("Wrong durability for [english_list(errors)].")
	else
		pass("Larger organs limited to Ogryns.")
	return TRUE

/datum/unit_test/trait/ogryn_language
	name = "Ogryns understand Low Gothic innately"

/datum/unit_test/trait/ogryn_language/start_test()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	var/mob/living/carbon/human/O = new(null, SPECIES_OGRYN)
	var/datum/language/gothic = all_languages[LANGUAGE_LOW_GOTHIC]
	var/orders = "Reinforcements"
	O.update_languages()
	var/innate = (gothic in O.languages) && O.say_understands(H, gothic) && O.hear_ogryn_words(orders, H, gothic) == orders
	O.add_language(LANGUAGE_KROOT)
	var/other = O.hear_ogryn_words(orders, H, all_languages[LANGUAGE_KROOT]) != orders
	var/spoken = ogryn_words(orders) != orders
	qdel(H)
	qdel(O)
	if(innate && other && spoken)
		pass("Low Gothic understood.")
	else
		fail("Low Gothic [innate], other language [other], speech [spoken].")
	return TRUE

/datum/unit_test/trait/heavy_build
	name = "Heavy builds trade marksmanship for melee strength"

/datum/unit_test/trait/heavy_build/start_test()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	var/mob/living/carbon/human/O = new(null, SPECIES_OGRYN)
	var/mob/living/carbon/human/B = new(null, SPECIES_ORK)
	var/obj/item/gun/energy/lasgun/kantrael/G = new(null)
	var/obj/item/projectile/beam/lasgun/L = new(null)
	G.last_handled = world.time - 100
	H.skillset.skill_list[SKILL_GUNS] = SKILL_MASTER
	O.skillset.skill_list[SKILL_GUNS] = SKILL_DEMIGOD
	var/ork = B.get_skill_value(SKILL_GUNS) == SKILL_TRAINED && B.gun_accuracy_skill() == SKILL_TRAINED
	B.skillset.skill_list[SKILL_GUNS] = SKILL_DEMIGOD
	G.process_accuracy(L, H, B, 1, TRUE)
	var/standard = L.hitchance_mod
	G.process_accuracy(L, B, H, 1, TRUE)
	ork = ork && B.gun_accuracy_skill() == SKILL_TRAINED && L.hitchance_mod < standard && L.dispersion > 0
	var/ork_spread = L.dispersion
	G.process_accuracy(L, O, H, 1, TRUE)
	var/ogryn = O.gun_accuracy_skill() == SKILL_TRAINED && L.hitchance_mod < standard && L.dispersion > ork_spread
	var/melee = O.get_melee_size_damage_multiplier() > B.get_melee_size_damage_multiplier() && B.get_melee_size_damage_multiplier() > H.get_melee_size_damage_multiplier()
	O.set_species(SPECIES_HUMAN)
	G.process_accuracy(L, O, H, 1, TRUE)
	var/reset = O.gun_accuracy_skill() == SKILL_DEMIGOD && !L.dispersion && O.physiology_multiplier("melee_damage") == 1
	qdel(G)
	qdel(L)
	qdel(H)
	qdel(O)
	qdel(B)
	if(ork && ogryn && melee && reset)
		pass("Bonuses followed the body.")
	else
		fail("Ork [ork], Ogryn [ogryn], melee [melee], reset [reset].")
	return TRUE


/datum/unit_test/trait/species_resilience
	name = "Physical resilience and footwork follow species changes"

/datum/unit_test/trait/species_resilience/start_test()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	H.skillset.skill_list[SKILL_DEXTERITY] = SKILL_TRAINED
	var/obj/item/organ/external/chest = H.get_organ(BP_CHEST)
	var/human_brute = chest.get_brute_mod(DAMAGE_FLAG_MELEE)
	var/human_burn = chest.get_burn_mod(DAMAGE_FLAG_LASER)
	var/human_health = H.maxhealth
	var/human_evasion = H.get_projectile_evasion()
	H.set_species(SPECIES_KROOT)
	chest = H.get_organ(BP_CHEST)
	var/kroot = H.maxhealth > human_health && chest.get_brute_mod(DAMAGE_FLAG_MELEE) < human_brute
	kroot = kroot && chest.get_burn_mod(DAMAGE_FLAG_LASER) == human_burn && H.get_projectile_evasion() > human_evasion
	H.set_species(SPECIES_SPACER)
	chest = H.get_organ(BP_CHEST)
	var/spacer = H.maxhealth < human_health && chest.get_brute_mod(DAMAGE_FLAG_MELEE) > human_brute && H.get_projectile_evasion() > human_evasion
	H.set_species(SPECIES_HUMAN)
	chest = H.get_organ(BP_CHEST)
	var/restored = H.maxhealth == human_health && chest.get_brute_mod(DAMAGE_FLAG_MELEE) == human_brute && H.get_projectile_evasion() == human_evasion
	qdel(H)
	if(kroot && spacer && restored)
		pass("Species bonuses stayed separate.")
	else
		fail("Kroot [kroot], Spacer [spacer], restored [restored].")
	return TRUE

/datum/unit_test/trait/species_conditioning
	name = "Species conditioning follows the body and preserves job grants"

/datum/unit_test/trait/species_conditioning/start_test()
	var/baseline = 0.92
	var/mob/living/carbon/human/H = new(null, SPECIES_OGRYN)
	var/toughness = /singleton/trait/general/toughness
	var/innate = H.physiology_multiplier("brute") == 0.80 * baseline && H.grapple_multiplier("strength") == 1.25
	H.GrantTrait(/singleton/trait/general/hard_labour, TRAIT_LEVEL_EXISTS, /datum/job)
	innate = innate && abs(H.grapple_multiplier("strength") - 1.35) < 0.0001
	H.SetTrait(/singleton/trait/general/fast, TRAIT_LEVEL_MINOR)
	H.GrantTrait(toughness, TRAIT_LEVEL_MINOR, /datum/job)
	var/strongest = H.physiology_multiplier("brute") == 0.80 * baseline
	H.set_species(SPECIES_HUMAN)
	var/human = H.physiology_multiplier("brute") == 0.95 * baseline && H.grapple_multiplier("strength") == 1.08
	H.RevokeTrait(toughness, /datum/job)
	var/cleared = H.physiology_multiplier("brute") == baseline && H.physiology_multiplier("burn") == baseline
	H.set_species(SPECIES_OGRYN)
	var/restored = H.physiology_multiplier("brute") == 0.80 * baseline && H.GetTraitLevel(/singleton/trait/general/fast) == TRAIT_LEVEL_MINOR
	qdel(H)
	if(innate && strongest && human && cleared && restored)
		pass("Job grants preserved.")
	else
		fail("Unexpected species conditioning. Innate [innate], strongest [strongest], human [human], cleared [cleared], restored [restored].")
	return TRUE

/datum/unit_test/trait/conditioning
	name = "Job conditioning preserves species and stacks by source"

/datum/unit_test/trait/conditioning/start_test()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	var/baseline = H.physiology_multiplier("brute")
	var/datum/species/original = H.species
	var/toughness = /singleton/trait/general/toughness
	var/resistance = /singleton/trait/general/burn_resistance
	var/speed = /singleton/trait/general/fast
	var/job = /datum/job
	H.GrantTrait(toughness, TRAIT_LEVEL_MODERATE, job)
	H.GrantTrait(toughness, TRAIT_LEVEL_MODERATE, job)
	H.GrantTrait(resistance, TRAIT_LEVEL_MINOR, job)
	H.GrantTrait(speed, TRAIT_LEVEL_MINOR, job)
	var/standard = abs(H.physiology_multiplier("brute") * 0.75 - 0.66 * baseline) < 0.0001 && abs(H.physiology_multiplier("burn") * 0.75 - 0.70 * baseline) < 0.0001
	H.GrantTrait(toughness, TRAIT_LEVEL_MAJOR, "second")
	H.GrantTrait(speed, TRAIT_LEVEL_MAJOR, "second")
	H.add_movement_modifier("other", 0.9)
	var/stronger = abs(H.physiology_multiplier("brute") * 0.75 - 0.60 * baseline) < 0.0001 && abs(H.movement_delay_multiplier - 0.92 * 0.9) < 0.0001
	H.RevokeTrait(toughness, "second")
	H.RevokeTrait(speed, "second")
	var/restored = abs(H.physiology_multiplier("brute") * 0.75 - 0.66 * baseline) < 0.0001 && abs(H.movement_delay_multiplier - 0.96 * 0.9) < 0.0001
	H.RevokeTrait(toughness, job)
	H.GrantTrait(/singleton/trait/general/weak, TRAIT_LEVEL_EXISTS, job)
	var/fragile = abs(H.physiology_multiplier("brute") * 0.75 - 0.80 * baseline) < 0.0001 && H.species == original
	H.RevokeTrait(/singleton/trait/general/weak, job)
	var/cleared = H.physiology_multiplier("brute") == baseline
	qdel(H)
	if(standard && stronger && restored && fragile && cleared)
		pass("Job modifiers cleared.")
	else
		fail("Unexpected conditioning. Standard [standard], stronger [stronger], restored [restored], fragile [fragile], cleared [cleared].")
	return TRUE

/datum/unit_test/trait/source_grants
	name = "Removing a grant preserves other sources and the base trait"

/datum/unit_test/trait/source_grants/start_test()
	var/mob/living/subject = new
	var/trait_type = /singleton/trait/malus/sugar
	subject.SetTrait(trait_type, TRAIT_LEVEL_MINOR)
	subject.GrantTrait(trait_type, TRAIT_LEVEL_MAJOR, "first")
	subject.GrantTrait(trait_type, TRAIT_LEVEL_MAJOR, "second")
	var/shared_level = subject.GetTraitLevel(trait_type)
	subject.RevokeTrait(trait_type, "first")
	var/remaining_level = subject.GetTraitLevel(trait_type)
	subject.RevokeTrait(trait_type, "second")
	var/base_level = subject.GetTraitLevel(trait_type)

	var/daemon_type = /singleton/trait/daemon_host
	subject.GrantTrait(daemon_type, TRAIT_LEVEL_EXISTS, "first")
	var/has_daemon = subject.HasTrait(daemon_type) && subject.daemon_host_damage_multiplier() == 0.30
	subject.RevokeTrait(daemon_type, "first")
	var/removed_daemon = !subject.HasTrait(daemon_type) && subject.daemon_host_damage_multiplier() == 1
	qdel(subject)

	if(shared_level != TRAIT_LEVEL_MAJOR || remaining_level != TRAIT_LEVEL_MAJOR || base_level != TRAIT_LEVEL_MINOR || !has_daemon || !removed_daemon)
		fail("Unexpected trait levels or damage multiplier after granting and revoking sources.")
	else
		pass("Remaining grants preserved.")
	return TRUE

/datum/unit_test/trait/all_traits_shall_have_valid_names
	name = "All traits shall have valid names"

/datum/unit_test/trait/all_traits_shall_have_valid_names/start_test()
	var/list/invalid_traits = list()
	for(var/trait in GET_SINGLETON_SUBTYPE_LIST(/singleton/trait))
		var/singleton/trait/T = trait
		if(!T.name || !istext(T.name)) // Empty strings are valid texts
			invalid_traits += T.type

	if(length(invalid_traits))
		fail("Following trait types have invalid names: " + english_list(invalid_traits))
	else
		pass("All traits have valid names")

	return TRUE


/datum/unit_test/trait/traits_with_incompabilities_shall_list_each_other
	name = "Traits with incompabilities shall list each other"

/datum/unit_test/trait/traits_with_incompabilities_shall_list_each_other/start_test()
	var/list/invalid_traits = list()

	var/traits_by_type = GET_SINGLETON_SUBTYPE_MAP(/singleton/trait)
	for (var/trait_type in traits_by_type)
		var/singleton/trait/trait = traits_by_type[trait_type]
		for (var/incompatible_trait_type in trait.incompatible_traits)
			var/singleton/trait/incompatible_trait = traits_by_type[incompatible_trait_type]
			if (!(trait_type in incompatible_trait.incompatible_traits))
				invalid_traits += trait_type

	if (length(invalid_traits))
		fail("Following trait types have invalid incompability setups: " + english_list(invalid_traits))
	else
		pass("All traits have valid incompatibility setups")

	return TRUE


/datum/unit_test/trait/all_traits_shall_have_unique_name
	name = "All traits shall have unique names"

/datum/unit_test/trait/all_traits_shall_have_unique_name/start_test()
	var/list/trait_names = list()

	for(var/trait in GET_SINGLETON_SUBTYPE_LIST(/singleton/trait))
		var/singleton/trait/T = trait
		group_by(trait_names, T.name, T.type)

	var/number_of_issues = number_of_issues(trait_names, "Names")
	if(number_of_issues)
		fail("[number_of_issues] duplicate trait name\s found")
	else
		pass("All traits have unique names")
	return 1


/datum/unit_test/trait/all_traits_shall_have_valid_levels
	name = "All traits shall have valid levels"

/datum/unit_test/trait/all_traits_shall_have_valid_levels/start_test()
	var/list/invalid_traits = list()
	for(var/trait in GET_SINGLETON_SUBTYPE_LIST(/singleton/trait))
		var/singleton/trait/T = trait
		if(!length(T.levels) || (length(T.levels) > 1 && (TRAIT_LEVEL_EXISTS in T.levels)))
			invalid_traits += T.type

	if(length(invalid_traits))
		fail("Following trait types have invalid ranges: " + english_list(invalid_traits))
	else
		pass("All traits have valid ranges")

	return TRUE


/datum/unit_test/trait/all_species_shall_have_valid_trait_levels
	name = "All species shall have valid trait levels"

/datum/unit_test/trait/all_species_shall_have_valid_trait_levels/start_test()
	var/list/invalid_species = list()
	for(var/species_name in all_species)
		var/datum/species/S = all_species[species_name]
		for(var/trait_type in S.traits)
			var/trait_level = S.traits[trait_type]
			var/singleton/trait/T = GET_SINGLETON(trait_type)
			if(!T.Validate(trait_level))
				invalid_species += S.type
				break

	if(length(invalid_species))
		fail("Following species have invalid ranges: " + english_list(invalid_species))
	else
		pass("All species have valid trait levels")

	return TRUE


/datum/unit_test/trait/all_species_shall_have_valid_trait_compatibilities
	name = "All species shall have valid trait compatibilities"

/datum/unit_test/trait/all_species_shall_have_valid_trait_compatibilities/start_test()
	var/list/invalid_species = list()

	for (var/species_name in all_species)
		var/datum/species/S = all_species[species_name]
		for (var/trait_type in S.traits)
			var/singleton/trait/T = GET_SINGLETON(trait_type)
			for (var/incompatible_trait_type in T.incompatible_traits)
				if (incompatible_trait_type in S.traits)
					invalid_species.Add(S.type)
					break

	if (length(invalid_species))
		fail("Following species have invalid trait compatibilities: " + english_list(invalid_species))
	else
		pass("All species have valid trait compatibilities")

	return TRUE
