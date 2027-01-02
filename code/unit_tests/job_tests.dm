/datum/unit_test/jobs_shall_have_a_valid_outfit_type
	name = "JOBS: Shall have a valid outfit type"

/datum/unit_test/jobs_shall_have_a_valid_outfit_type/start_test()
	var/failed_jobs = 0

	for (var/occ in SSjobs.titles_to_datums)
		var/datum/job/occupation = SSjobs.titles_to_datums[occ]
		var/singleton/hierarchy/outfit/job/outfit = outfit_by_type(occupation.outfit_type)
		if(!istype(outfit))
			log_bad("[occupation.title] - [occupation.type]: Invalid outfit type [outfit ? outfit.type : "NULL"].")
			failed_jobs++

	if(failed_jobs)
		fail("[failed_jobs] job\s with invalid outfit type.")
	else
		pass("All jobs had outfit types.")
	return 1

/datum/unit_test/jobs_shall_have_a_HUD_icon
	name = "JOB: Shall have a HUD icon"

/datum/unit_test/jobs_shall_have_a_HUD_icon/start_test()
	var/failed_jobs = 0
	var/failed_sanity_checks = 0

	var/job_huds = icon_states(GLOB.using_map.id_hud_icons)

	if(!("" in job_huds))
		log_bad("Sanity Check - Missing default/unnamed HUD icon")
		failed_sanity_checks++

	if(!("hudunknown" in job_huds))
		log_bad("Sanity Check - Missing HUD icon: hudunknown")
		failed_sanity_checks++

	if(!("hudcentcom" in job_huds))
		log_bad("Sanity Check - Missing HUD icon: hudcentcom")
		failed_sanity_checks++

	for(var/job_name in SSjobs.titles_to_datums)
		var/datum/job/J = SSjobs.titles_to_datums[job_name]
		var/hud_icon_state = J.hud_icon
		if(!(hud_icon_state in job_huds))
			log_bad("[J.title] - Missing HUD icon: [hud_icon_state]")
			failed_jobs++

	if(failed_sanity_checks || failed_jobs)
		fail("[GLOB.using_map.id_hud_icons] - [failed_sanity_checks] failed sanity check\s, [failed_jobs] job\s with missing HUD icon.")
	else
		pass("All jobs have a HUD icon.")
	return 1

/datum/unit_test/jobs_shall_have_a_unique_title
	name = "JOBS: All Job Datums Shall Have A Unique Title"

/datum/unit_test/jobs_shall_have_a_unique_title/start_test()
	var/list/checked_titles = list()
	var/list/non_unique_titles = list()
	for(var/job_type in SSjobs.types_to_datums)
		var/datum/job/job = SSjobs.types_to_datums[job_type]
		var/list/titles_to_check = job.alt_titles ? job.alt_titles.Copy() : list()
		titles_to_check += job.title
		for(var/job_title in titles_to_check)
			if(checked_titles[job_title])
				non_unique_titles += "[job_title] ([job_type])"
				non_unique_titles |= "[job_title] ([checked_titles[job_title]])"
			else
				checked_titles[job_title] = job_type

	if(LAZYLEN(non_unique_titles))
		fail("Some jobs share a title:\n[jointext(non_unique_titles, "\n")]")
	else
		pass("All jobs have a unique title.")
	return 1

/datum/unit_test/dauntless_permits
	name = "JOBS: Dauntless permits"

/datum/unit_test/dauntless_permits/start_test()
	var/list/errors = list()
	var/list/lockers = list(
		/datum/job/rogue_trader = /obj/structure/closet/secure_closet/CO,
		/datum/job/seneschal = /obj/structure/closet/secure_closet/XO,
		/datum/job/guard_captain = /obj/structure/closet/secure_closet/cos,
		/datum/job/enforcer_sergeant = /obj/structure/closet/secure_closet/brigchief
	)
	for(var/job_type in lockers)
		var/datum/job/job = SSjobs.get_by_path(job_type)
		if(job.permit_issuer("Cassia", null) != "Cassia, [job.title]" || job.permit_issuer("Cassia", "Deck Scum") != "Cassia, [job.title]")
			errors += "[job.title] invalid default seal"
		for(var/alt_title in job.alt_titles)
			if(job.permit_issuer("Cassia", alt_title) != "Cassia, [alt_title]")
				errors += "[alt_title] incorrect seal"
		var/obj/structure/closet/locker = locate(lockers[job_type]) in world
		if(!locker || job.carry_permit_kit || !locker.check_access_list(job.access))
			errors += "[job.title] locker or access"
			continue
		var/obj/item/stamp/seal = locate(job.permit_stamp) in locker
		var/obj/item/folder/nt/file = locate() in locker
		if(!seal || !file)
			errors += "[job.title] missing stamp or forms"
			continue
		var/list/expected = job.permit_forms.Copy()
		for(var/obj/item/paper/administratum/form in file)
			if(!form.can_seal(job, seal))
				errors += "[job.title] cannot issue [form.type]"
			expected[form.type]--
		for(var/path in expected)
			if(expected[path])
				errors += "[job.title] short [expected[path]] of [path]"

	var/datum/job/ordinate = SSjobs.get_by_path(/datum/job/administratum_ordinate)
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	var/singleton/hierarchy/outfit/outfit = ordinate.get_outfit(H)
	H.equip_to_slot_or_del(new outfit.back(H), slot_back)
	ordinate.issue_papers(H)
	var/obj/item/stamp/sea/stamp = locate() in H.back
	var/obj/item/folder/nt/papers = locate() in H.back
	var/obj/item/paper/administratum/level1/blank = locate() in papers
	var/obj/item/paper/administratum/level2/personal = locate() in papers
	if(!stamp || !blank || !personal || !personal.issued_to || length(papers.contents) != 5)
		errors += "Ordinate backpack contents"
	else
		var/obj/item/stamp/co/wrong = new
		if(!blank.can_seal(ordinate, stamp) || blank.can_seal(ordinate, wrong) || blank.can_seal(SSjobs.get_by_path(/datum/job/guardsman), stamp) || personal.can_seal(ordinate, stamp))
			errors += "Ordinate seal authority"
		blank.issue("Test Bearer", ordinate.permit_issuer("Test Scribe", null))
		if(blank.can_seal(ordinate, stamp) || !findtext(blank.stamps, "Test Scribe, Administratum Ordinate"))
			errors += "Ordinate issuer or reissue"
		blank = new(papers)
		blank.is_copy = TRUE
		if(blank.can_seal(ordinate, stamp))
			errors += "copy accepted"
		qdel(wrong)
	qdel(H)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Permits issued correctly.")
	return TRUE

/datum/unit_test/job_species
	name = "JOBS: Species eligibility"

/datum/unit_test/job_species/start_test()
	var/list/errors = list()
	if(!(SPECIES_ASTARTES in playable_species))
		errors += "Astartes missing from character creation."
	for(var/species_name in list(SPECIES_HUMAN, SPECIES_KROOT, SPECIES_OGRYN, SPECIES_TAU, SPECIES_VOX, SPECIES_SPACER))
		if(!(species_name in playable_species))
			errors += "[species_name] missing from character creation."
	if(GLOB.using_map.path == "torch")
		for(var/species_name in playable_species)
			var/list/branches = GLOB.mil_branches.spawn_branches(all_species[species_name])
			if(("Alien" in branches) != (species_name == SPECIES_VOX) || ("Tau Empire" in branches) != (species_name == SPECIES_TAU))
				errors += "Unexpected away branches for [species_name] [jointext(branches, ", ")]."
	for(var/species_name in list(SPECIES_IPC, SPECIES_DIONA))
		var/datum/species/S = all_species[species_name]
		if((species_name in playable_species) || !(S.spawn_flags & SPECIES_IS_RESTRICTED))
			errors += "[species_name] should be restricted."
		if(!!(S.species_flags & SPECIES_FLAG_IS_PLANT) != (species_name == SPECIES_DIONA))
			errors += "Incorrect plant flag for [species_name]."
	for(var/datum/job/J in SSjobs.primary_job_datums)
		for(var/species_name in playable_species)
			var/datum/species/S = all_species[species_name]
			var/expected = (J.type in GLOB.using_map.allowed_jobs) && J.type != /datum/job/merchant && species_name == SPECIES_HUMAN
			if(J.type == /datum/job/mercenary)
				expected = species_name == SPECIES_KROOT || species_name == SPECIES_OGRYN
			if(!!J.is_species_allowed(S) != expected)
				errors += "[J.title] expected [species_name] eligibility [expected]."

	var/datum/submap/site = new
	var/list/archetypes = GET_SINGLETON_SUBTYPE_LIST(/singleton/submap_archetype)
	for(var/singleton/submap_archetype/arch in archetypes)
		site.archetype = arch
		if(istype(arch, /singleton/submap_archetype/derelict/voxship))
			var/datum/job/submap/scavenger = SSjobs.get_by_path(/datum/job/submap/voxship_vox)
			if(length(arch.crew_jobs) != 1 || !(/datum/job/submap/voxship_vox in arch.crew_jobs) || scavenger?.total_positions != 2)
				errors += "Expected two Vox Scavengers, got [scavenger?.total_positions] slots across [length(arch.crew_jobs)] jobs."
		for(var/path in arch.crew_jobs)
			var/datum/job/submap/J = new path(site)
			if(!J.whitelisted_species)
				J.whitelisted_species = arch.whitelisted_species
			if(!J.blacklisted_species)
				J.blacklisted_species = arch.blacklisted_species
			for(var/species_name in playable_species)
				var/expected = species_name == SPECIES_HUMAN
				if(istype(arch, /singleton/submap_archetype/tauscoutship))
					expected = species_name == SPECIES_TAU
				else if(istype(arch, /singleton/submap_archetype/derelict/voxship))
					expected = species_name == SPECIES_VOX
				else if(istype(arch, /singleton/submap_archetype/chaoscolony) || istype(arch, /singleton/submap_archetype/tzeentch))
					expected = species_name == SPECIES_HUMAN || species_name == SPECIES_SPACER
				if(!!J.is_species_allowed(all_species[species_name]) != expected)
					errors += "[arch.descriptor] [J.title] expected [species_name] eligibility [expected]."
			qdel(J)
	qdel(site)
	if(length(errors))
		fail(jointext(errors, "; "))
	else
		pass("Species matched.")
	return TRUE

/datum/unit_test/away_job_setup
	name = "JOBS: Away-site preferences and opening times"

/datum/unit_test/away_job_setup/start_test()
	var/list/errors = list()
	var/list/archetypes = GET_SINGLETON_SUBTYPE_LIST(/singleton/submap_archetype)
	for(var/singleton/submap_archetype/site in archetypes)
		if(!length(site.crew_jobs))
			continue
		if(site.roles_open(25 SECONDS - 1))
			errors += "[site.type] opened before 25 seconds"
		if(!site.roles_open(25 SECONDS))
			errors += "[site.type] still closed at 25 seconds"

	var/singleton/submap_archetype/demeter = GET_SINGLETON(/singleton/submap_archetype/derelict/demeter)
	var/list/crew = list("Merchant", "Witch Hunter", "Demeter Deserter", "Crewman")
	if(demeter.roster_cost() != length(crew))
		errors += "Demeter has [demeter.roster_cost()] crew slots"
	for(var/path in demeter.crew_jobs)
		var/datum/job/submap/J = SSjobs.get_by_path(path)
		if(J?.title in crew)
			if(J.total_positions != 1 || J.drafted_only || J.spawn_chance != 100)
				errors += "Demeter [J.title] has [J.total_positions] slots at [J.spawn_chance]%"
			crew -= J.title
	if(length(crew))
		errors += "Missing Demeter jobs [english_list(crew)]"
	var/list/party = adventurer_choices()
	if(party["Kasrkin"] != /datum/job/submap/adventurer_role/kasrkin)
		errors += "Missing party Kasrkin"

	var/singleton/submap_archetype/tau = GET_SINGLETON(/singleton/submap_archetype/tauscoutship)
	var/datum/job/submap/tauscoutship_leader/base_leader = SSjobs.get_by_path(/datum/job/submap/tauscoutship_leader)
	if(!base_leader || base_leader.min_skill[SKILL_PILOT] != SKILL_MASTER)
		errors += "Shas'ui registration"
	var/datum/job/submap/tauscoutship_leader/leader = new
	var/obj/submap_landmark/spawnpoint/tauscoutship/leader/point = /obj/submap_landmark/spawnpoint/tauscoutship/leader
	if(!(leader.type in tau.crew_jobs) || tau.roster_cost() != 4 || leader.total_positions != 1 || leader.title != "Shas'ui" || initial(point.name) != leader.title)
		errors += "Tau command slot or spawn point"
	if(length(leader.alt_titles) != 1 || !istype(leader.get_outfit(null, "Water Caste Merchant"), /singleton/hierarchy/outfit/job/watercaste))
		errors += "Water Caste outfit"
	leader.handle_variant_join(null, "Water Caste Merchant")
	if(leader.attribute_points != 20 || leader.min_skill[SKILL_VIGOR] != SKILL_TRAINED || leader.combat_points != 8 || leader.skill_points != 20 || leader.min_skill[SKILL_FINANCE] != SKILL_MASTER || leader.max_skill[SKILL_GUNS] != SKILL_EXPERIENCED)
		errors += "Water Caste training"
	leader.handle_variant_join(null, leader.title)
	if(leader.attribute_points != 20 || leader.min_skill[SKILL_VIGOR] != SKILL_EXPERIENCED || leader.combat_points != 20 || leader.max_skill[SKILL_GUNS] != SKILL_LEGEND || leader.skill_points != 16 || leader.min_skill[SKILL_GUNS] != SKILL_MASTER || leader.min_skill[SKILL_FINANCE] || !istype(leader.get_outfit(null, leader.title), /singleton/hierarchy/outfit/job/firewarriorleader))
		errors += "Shas'ui defaults after merchant"
	qdel(leader)

	var/datum/preferences/P = new
	P.player_setup = new(P)
	var/datum/category_item/player_setup_item/occupation/picker = new(P.player_setup.categories_by_name["Occupation"])
	var/datum/job/J = SSjobs.get_by_path(/datum/job/submap/colonist)
	P.species = SPECIES_HUMAN
	P.job_high = J.title
	P.job_medium = list(J.title)
	P.job_low = list(J.title)
	picker.prune_job_prefs()
	if(P.job_high || length(P.job_medium) || length(P.job_low) || picker.SetJob(null, J.title, 1))
		errors += "[J.title] accepted as a round-start preference"
	qdel(picker)
	QDEL_NULL(P.player_setup)
	qdel(P)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Preferences and delays matched.")
	return TRUE

/datum/unit_test/away_training
	name = "Jobs - away training and specialisation"

/datum/unit_test/away_training/start_test()
	var/list/errors = list()
	var/datum/job/submap/bloodpactsoldier/soldier = new
	var/datum/job/submap/bloodpactsoldier/commando/commando = new
	var/datum/job/submap/bloodpactmagir/magir = new
	var/datum/job/submap/imperial/colonist/settler = new
	var/datum/job/submap/imperial/enginseer/engineer = new
	var/datum/job/crew = SSjobs.get_by_path(/datum/job/deck_scum)
	var/datum/job/priest = SSjobs.get_by_path(/datum/job/tech_priest)
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	H.skillset.obtain_from_job(soldier)
	for(var/path in list(SKILL_GUNS, SKILL_COMBAT, SKILL_VIGOR))
		var/singleton/hierarchy/skill/S = GET_SINGLETON(path)
		if(H.get_skill_value(path) <= crew.get_min_skill(S))
			errors += "[S.name] [H.get_attribute(path)] did not exceed Deck Scum"
	for(var/datum/job/J in list(soldier, commando))
		if(J.attribute_points != 24 || J.combat_points != 12 || J.skill_points != 16)
			errors += "[J.title] points [J.attribute_points]/[J.combat_points]/[J.skill_points]"
	if(commando.min_skill[SKILL_COMBAT] <= soldier.min_skill[SKILL_COMBAT] || magir.min_skill[SKILL_PILOT] <= soldier.min_skill[SKILL_PILOT])
		errors += "Death Brigade melee or Magir piloting"
	var/list/attributes = list(SKILL_STRENGTH, SKILL_VIGOR, SKILL_GUNS, SKILL_COMBAT, SKILL_DEXTERITY, SKILL_WILLPOWER)
	var/list/profiles = list()
	profiles[soldier] = list(14, 14, 18, 14, 14, 10)
	profiles[commando] = list(18, 18, 22, 18, 14, 14)
	profiles[magir] = list(14, 14, 14, 18, 14, 18)
	for(var/datum/job/J in profiles)
		H.skillset.obtain_from_job(J)
		var/list/expected = profiles[J]
		for(var/i = 1 to length(attributes))
			var/score = H.get_attribute(attributes[i])
			if(score != expected[i])
				errors += "[J.title] [attributes[i]] started at [score], expected [expected[i]]"
	if(magir.training_budget() != 52)
		errors += "Magir budget [magir.training_budget()], expected 52"
	if(settler.training_budget() != crew.training_budget() || settler.min_skill[SKILL_ELECTRICAL] != SKILL_TRAINED || settler.training_budget() <= soldier.training_budget())
		errors += "Colonist budget [settler.training_budget()], electrical [settler.min_skill[SKILL_ELECTRICAL]]"
	for(var/path in list(SKILL_DEVICES, SKILL_ENGINES, SKILL_COMPUTER, SKILL_ELECTRICAL, SKILL_CONSTRUCTION))
		if(engineer.min_skill[path] < priest.min_skill[path])
			errors += "Enginseer [path] [engineer.min_skill[path]] below [priest.min_skill[path]]"
	if(engineer.training_budget() != priest.training_budget())
		errors += "Enginseer budgets [engineer.training_budget()]/[priest.training_budget()]"
	for(var/datum/D in list(H, soldier, commando, magir, settler, engineer))
		qdel(D)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Training matched.")
	return TRUE

/datum/unit_test/mercenary_titles
	name = "JOBS: Kroot and Ogryn shared slot"

/datum/unit_test/mercenary_titles/start_test()
	var/datum/job/job = SSjobs.get_crew_job("Kroot Tracker")
	if(!job || SSjobs.get_crew_job("Ogryn Guard") != job || job.total_positions != 1 || job.spawn_positions != 1)
		fail("Kroot and Ogryn must share one slot.")
		return TRUE
	var/datum/preferences/prefs = new
	prefs.species = SPECIES_OGRYN
	var/ogryn = prefs.GetPlayerAltTitle(job)
	var/singleton/hierarchy/skill/power = GET_SINGLETON(SKILL_STRENGTH)
	var/singleton/hierarchy/skill/agility = GET_SINGLETON(SKILL_DEXTERITY)
	var/ogryn_training = prefs.get_min_skill(job, power) == SKILL_LEGEND && RANK_SCORE(prefs.get_min_skill(job, agility)) == 12
	prefs.species = SPECIES_KROOT
	var/kroot = prefs.GetPlayerAltTitle(job)
	var/kroot_training = RANK_SCORE(prefs.get_min_skill(job, power)) == 16 && prefs.get_min_skill(job, agility) == SKILL_MASTER
	qdel(prefs)
	if(!job.is_species_allowed(all_species[SPECIES_OGRYN]) || !job.is_species_allowed(all_species[SPECIES_KROOT]) || job.is_species_allowed(all_species[SPECIES_HUMAN]))
		fail("Unexpected species eligibility for [job.title].")
	else if(!ogryn_training || !kroot_training || !(SPECIES_OGRYN in playable_species))
		fail("Ogryn training [ogryn_training], Kroot training [kroot_training], playable Ogryn [SPECIES_OGRYN in playable_species].")
	else if(ogryn != "Ogryn Guard" || kroot != "Kroot Tracker" || !istype(job.get_outfit(null, ogryn), /singleton/hierarchy/outfit/job/torch/crew/ogryn) || !istype(job.get_outfit(null, kroot), /singleton/hierarchy/outfit/job/torch/crew/krootmerc))
		fail("Unexpected titles or outfits for [ogryn] and [kroot].")
	else
		pass("Both titles resolved.")
	return TRUE

/datum/unit_test/guard_origins
	name = "JOBS: Guard homeworlds"

/datum/unit_test/guard_origins/start_test()
	var/list/errors = list()
	var/datum/job/guard = SSjobs.get_by_path(/datum/job/guardsman)
	var/datum/job/leader = SSjobs.get_by_path(/datum/job/guard_captain)
	var/list/regiments = list("Cadian" = "Cadia", "Krieg" = "Krieg", "Valhallan" = "Valhalla", "Catachan" = "Catachan", "Maccabian" = "Maccabeus Quintus")
	for(var/regiment in regiments)
		var/rank = (regiment in list("Catachan", "Maccabian")) ? "Sergeant" : "Captain"
		if(guard.get_spawn_origin("[regiment] Guardsman") != regiments[regiment] || leader.get_spawn_origin("[regiment] [rank]") != regiments[regiment])
			errors += "[regiment] title mismatch"
	if(guard.get_spawn_origin("Catachan Sergeant") != "Cadia" || SSjobs.get_by_path(/datum/job/administratum_ordinate).get_spawn_origin("Catachan Guardsman"))
		errors += "accepted another job's title"
	var/list/loadouts = GLOB.using_map.event_loadouts()
	var/datum/event_loadout/devil = loadouts["Catachan Devil"]
	var/datum/event_loadout/kasrkin = loadouts["Kasrkin"]
	if(kasrkin?.job?.spawn_origin != "Cadia" || devil?.job?.spawn_origin != "Catachan")
		errors += "away regiment mismatch"

	var/datum/preferences/prefs = new
	prefs.species = SPECIES_HUMAN
	prefs.setup()
	prefs.cultural_info[TAG_HOMEWORLD] = "Gudrun"
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	prefs.copy_to(H, spawn_origin = guard.get_spawn_origin())
	if(H.imperial_origin?.name != "Cadia" || !istype(H.internal_organs_by_name[BP_HEART], /obj/item/organ/internal/heart/cadian) || istype(H.internal_organs_by_name[BP_LIVER], /obj/item/organ/internal/liver/gudrun))
		errors += "Cadian spawn from Gudrun gave [H.imperial_origin?.name] with [H.internal_organs_by_name[BP_HEART]?.type] and [H.internal_organs_by_name[BP_LIVER]?.type]"
	if(prefs.cultural_info[TAG_HOMEWORLD] != "Gudrun")
		errors += "overwrote saved origin"
	qdel(H)

	prefs.cultural_info[TAG_HOMEWORLD] = ORIGIN_OTHER
	prefs.alternate_languages = list(LANGUAGE_HIGH_GOTHIC, LANGUAGE_UNDERHIVE)
	H = new(null, SPECIES_HUMAN)
	prefs.copy_to(H, spawn_origin = guard.get_spawn_origin("Catachan Guardsman"))
	guard.apply_guard_training(H, "Catachan Guardsman")
	if(H.imperial_origin?.name != "Catachan" || abs(H.physiology_multiplier("toxins") - 0.80 * 0.95) > 0.0001)
		errors += "trained Catachan has [H.imperial_origin?.name] and [H.physiology_multiplier("toxins")] toxin multiplier"
	if(!(all_languages[LANGUAGE_HIGH_GOTHIC] in H.languages) || (all_languages[LANGUAGE_UNDERHIVE] in H.languages) || length(prefs.alternate_languages) != 2)
		errors += "Catachan languages [english_list(H.languages)], saved [english_list(prefs.alternate_languages)]"
	H.set_cultural_value(TAG_HOMEWORLD, ORIGIN_OTHER)
	var/list/bonuses = list("Catachan" = "toxins", "Krieg" = "radiation", "Maccabeus Quintus" = "disturbance")
	for(var/origin in bonuses)
		prefs.cultural_info[TAG_HOMEWORLD] = origin
		prefs.player_setup.sanitize_setup()
		if(prefs.cultural_info[TAG_HOMEWORLD] == origin || (origin in SSculture.get_all_entries_tagged_with(TAG_HOMEWORLD)))
			errors += "[origin] selectable"
		var/effect = bonuses[origin]
		var/baseline = H.physiology_multiplier(effect)
		H.set_cultural_value(TAG_HOMEWORLD, origin)
		H.set_cultural_value(TAG_HOMEWORLD, origin)
		if(abs(H.physiology_multiplier(effect) - baseline * 0.95) > 0.0001)
			errors += "[origin] [effect] multiplier [H.physiology_multiplier(effect)] from [baseline]"
		H.set_cultural_value(TAG_HOMEWORLD, ORIGIN_OTHER)
		if(H.physiology_multiplier(effect) != baseline)
			errors += "[origin] bonus persisted"
	qdel(prefs)
	qdel(H)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Origins assigned.")
	return TRUE

/datum/unit_test/guard_id_titles
	name = "Guard command ID titles"

/datum/unit_test/guard_id_titles/start_test()
	var/datum/job/J = SSjobs.get_by_path(/datum/job/guard_captain)
	if(!J)
		skip("No Guard captain.")
		return TRUE
	var/list/errors = list()
	for(var/role in list(J.title) + J.alt_titles)
		var/mob/living/carbon/human/H = new(get_safe_turf(), SPECIES_HUMAN)
		H.mind = new
		H.mind.current = H
		H.mind.assigned_job = J
		H.mind.assigned_role = J.title
		H.mind.role_alt_title = role
		J.equip(H, role, H.char_branch, H.char_rank)
		J.post_equip_rank(H, role)
		if(H.mind.special_role || player_is_antag(H.mind) || H.mind.assigned_job != J || H.mind.role_alt_title != role)
			errors += "[role] became [H.mind.special_role] with title [H.mind.role_alt_title]"
		var/obj/item/card/id/card = H.wear_id
		if(!istype(card) || card.assignment != role || card.rank != J.title || !findtext(card.get_display_name(), role) || !findtext(card.dat(), role))
			errors += "[role] got [card?.assignment] with rank [card?.rank]"
		qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Command IDs matched.")
	return TRUE

/datum/unit_test/household
	name = "JOBS: Trader household"

/datum/unit_test/household/start_test()
	var/datum/job/rogue_trader/T = SSjobs.get_crew_job("Suzerain")
	var/datum/job/K = SSjobs.get_crew_job("Household Knight")
	var/datum/job/R = SSjobs.get_crew_job("Household Retainer")
	var/datum/job/M = SSjobs.get_crew_job("Kroot Tracker")
	if(!istype(T) || T != SSjobs.get_crew_job("Rogue Trader") || !K || !R || !M)
		fail("Missing command jobs.")
		return TRUE
	var/list/errors = list()
	var/datum/mind/old = SSjobs.trader_mind
	var/positions = T.current_positions
	var/datum/mind/leader = new("household_test")
	leader.assigned_job = T
	SSjobs.trader_mind = null
	if(K.is_position_available() || R.is_position_available() || M.is_position_available())
		errors += "guards without a Trader"
	T.current_positions = 1
	SSjobs.trader_mind = leader
	leader.role_alt_title = T.title
	if(K.is_position_available() || R.is_position_available() || !M.is_position_available())
		errors += "ordinary Trader slots"
	var/datum/preferences/prefs = new
	prefs.player_alt_titles = list(T.title = "Suzerain")
	leader.role_alt_title = prefs.GetPlayerAltTitle(T)
	if(!K.is_position_available() || !R.is_position_available() || M.is_position_available())
		errors += "Suzerain slots"
	T.current_positions = 0
	if(K.is_position_available() || R.is_position_available() || M.is_position_available())
		errors += "vacated Trader slot"
	SSjobs.trader_mind = old
	T.current_positions = positions
	qdel(leader)
	qdel(prefs)
	var/normal = T.household_decree("Test", T.title)
	var/noble = T.household_decree("Test", "Suzerain")
	if(findtext(normal, "Scintilla") || findtext(normal, "Tarsus") || !findtext(normal, "Lord Trader Test") || !findtext(noble, "Grand Suzerain Test") || !findtext(noble, "Scintilla"))
		errors += "household proclamation"
	for(var/datum/job/J in list(K,R))
		var/obj/landmark/start/S = J.get_roundstart_spawnpoint()
		if(J.total_positions != 1 || J.spawn_positions != 1 || !J.latejoin_at_spawnpoints || !istype(S) || !istype(S.loc, /turf/simulated/floor))
			errors += "[J.title] slot or spawn"
	if(K.get_roundstart_spawnpoint() == R.get_roundstart_spawnpoint())
		errors += "shared guard spawn"
	var/turf/site = get_safe_turf()
	for(var/datum/job/J in list(K,R,T))
		var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
		var/role = J == T ? "Suzerain" : J.title
		var/singleton/hierarchy/outfit/O = J.get_outfit(H, role)
		O.equip(H, J.title, role, OUTFIT_ADJUSTMENT_SHIP_ID)
		var/obj/item/card/id/id = H.wear_id
		if(!istype(id) || !id.ship_credential || id.assignment != role || !(access_bridge in id.access) || !H.r_store)
			errors += "[role] ID [id] or slate [H.r_store]"
		if(!istype(H.wear_suit,O.suit) || (J == T ? !isnull(H.head) : !istype(H.head,O.head)) || !istype(H.gloves,O.gloves) || !istype(H.shoes,O.shoes) || !istype(H.w_uniform,O.uniform))
			errors += "[role] clothing"
		if(J == T)
			var/obj/item/clothing/suit/armor/grim/noble/rtcloak/suzerain/coat = H.wear_suit
			if(!istype(coat) || !(coat.icon_state in icon_states(coat.icon)) || !(coat.get_icon_state(H, slot_wear_suit_str) in icon_states(coat.icon_override)))
				errors += "Suzerain dress coat"
			var/obj/item/melee/energy/powersword/heirloom/sword = H.belt
			if(!istype(sword) || !(locate(/obj/item/gun/projectile/revolver/imperial/holdout) in H.back) || (locate(/obj/item/gun/energy/lasgun/laspistol/lord) in H.back))
				errors += "Suzerain weapons [H.belt] [H.back]"
			else
				sword.activate(H)
				if(sword.force != 28 || sword.icon_state != "powersword_on")
					errors += "energised heirloom [sword.force]"
				sword.deactivate(H)
				if(sword.force != 18)
					errors += "inactive heirloom [sword.force]"
		else if(!istype(H.back,O.back) || !istype(H.belt,O.belt) || !istype(H.l_store,O.l_pocket))
			errors += "[role] weapons [H.back] [H.belt] [H.l_store]"
		qdel(H)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Household checked.")
	return TRUE
