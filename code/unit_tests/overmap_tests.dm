/datum/unit_test/overmap_test
	template = /datum/unit_test/overmap_test

/datum/unit_test/overmap_test/New()
	name = "OVERMAP: " + name

/datum/unit_test/overmap_test/docking_routes
	name = "Dauntless docks and wrapped approaches"

/datum/unit_test/overmap_test/docking_routes/start_test()
	var/obj/overmap/visitable/ship/torch/home = map_sectors["1"]
	if(!istype(home))
		skip("No Dauntless.")
		return TRUE
	for(var/tag in list("nav_tauscout_dock", "nav_tauscoutsh_altdock", "nav_hangar_charon", "nav_hangar_guppy"))
		var/obj/shuttle_landmark/point = SSshuttle.registered_shuttle_landmarks[tag]
		var/exterior = tag == "nav_tauscout_dock" || tag == "nav_tauscoutsh_altdock"
		if(!point || home.exterior_berth(point) != exterior)
			fail("Missing or misclassified dock [tag].")
			return TRUE
	var/span = GLOB.using_map.overmap_size - 2
	for(var/craft_name in list("Charon", "Guppy"))
		var/datum/shuttle/autodock/overmap/craft = SSshuttle.shuttles[craft_name]
		if(!istype(craft))
			fail("Missing [craft_name].")
			return TRUE
		for(var/start = 1 to span + 1)
			var/list/positions = craft.flight_coordinates(start)
			for(var/target = 1 to span + 1)
				var/delta = abs(target - start)
				if((target in positions) != (min(delta, span - delta) <= craft.range))
					fail("[craft_name] route from [start] to [target] at range [craft.range].")
					return TRUE
	pass("Docks and routes checked.")
	return TRUE

// 513 no longer allows no color or white as a filter color, hence this test
/datum/unit_test/overmap_test/shall_have_non_white_color
	name = "Shall have non-white color"

/datum/unit_test/overmap_test/shall_have_non_white_color/start_test()
	var/list/invalid_overmap_types = list()
	for(var/omt in subtypesof(/obj/overmap))
		var/obj/overmap = omt
		var/color = initial(overmap.color)
		if(!color || color == COLOR_WHITE)
			invalid_overmap_types += omt

	if(length(invalid_overmap_types))
		fail("Following /obj/overmap types types have invalid colors: [english_list(invalid_overmap_types)]")
	else
		pass("All /obj/overmap types have a valid color")

	return TRUE

/datum/unit_test/overmap_test/auto_population
	name = "Auto population budget"

/datum/unit_test/overmap_test/auto_population/start_test()
	var/list/expected = list("1" = 3, "11" = 3, "12" = 3, "14" = 4, "15" = 5, "17" = 6, "20" = 7)
	for(var/count in expected)
		var/points = SSticker.auto_budget_for(text2num(count))
		if(points != expected[count])
			fail("Auto gave [count] players [points] points, expected [expected[count]].")
			return TRUE
	for(var/count in list(12, 13, 14, 15, 20))
		var/estimate = SSticker.estimate_auto_turnout(count)
		if(estimate != count + 2 || SSticker.auto_budget_for(estimate) != SSticker.auto_budget_for(count + 2))
			fail("Auto projected [estimate] from [count] connected players.")
			return TRUE
	pass("Budgets matched.")
	return TRUE

/datum/unit_test/overmap_test/mode_weights
	name = "Infestation variants share one mode weight"

/datum/unit_test/overmap_test/mode_weights/start_test()
	var/list/both = SSticker.share_mode_weights(list("extended" = 1, "genestealer" = 2, "demeter_infestation" = 2))
	if(both["extended"] != 1 || both["genestealer"] != 1 || both["demeter_infestation"] != 1)
		fail("Infestation variants did not split their weight equally.")
		return TRUE
	for(var/tag in list("genestealer", "demeter_infestation"))
		var/list/eligible = list("extended" = 1)
		eligible[tag] = 2
		SSticker.share_mode_weights(eligible)
		if(length(eligible) != 2 || eligible["extended"] != 1 || eligible[tag] != 2)
			fail("[tag] lost weight when its sibling was unavailable.")
			return TRUE
	pass("Infestation retains weight 2 with either or both variants available.")
	return TRUE

/datum/unit_test/overmap_test/flock
	name = "Nurgle Flock and local job slots"

/datum/unit_test/overmap_test/flock/start_test()
	if(GLOB.using_map.path != "torch")
		skip("Dauntless only.")
		return TRUE
	var/list/errors = list()
	var/datum/game_mode/nurgle/F = SSticker.mode_cache[MODE_NURGLE]
	if(!F || F.name != "Nurgle Flock" || SSticker.mode_names[MODE_TZEENTCH] != "Tzeentch Cabal")
		fail("Missing cult modes or incorrect names.")
		return TRUE
	var/list/weights = SSticker.share_mode_weights(list(MODE_NURGLE = 2, MODE_TZEENTCH = 2))
	if(weights[MODE_NURGLE] != 1 || weights[MODE_TZEENTCH] != 1 || !F.check_startable(list(), 20))
		errors += "Chaos weights or empty lobby"
	var/list/counts = list(0, 0, 0, 0, 0)
	for(var/i = 1 to 100)
		counts[1 + F.starting_favour(i) / 5]++
	if(jointext(counts, ",") != "40,30,15,10,5")
		errors += "favour [jointext(counts, ",")]"

	var/datum/submap/site = new(999)
	// Exercise the ordinary redistribution rule on an uncapped site.
	site.archetype = GET_SINGLETON(/singleton/submap_archetype/derelict)
	var/datum/job/submap/colonist/C = new(site)
	C.total_positions = 3
	var/datum/job/submap/colonist_noble/S = new(site)
	var/datum/job/submap/colonistpathfinder/disabled = new(site)
	disabled.total_positions = 0
	site.jobs = list()
	for(var/datum/job/submap/J in list(C, S, disabled))
		site.jobs[J.title] = J
		J.spawnpoints = list(get_safe_turf())
	S.spawn_chance = 0
	var/slots = site.playable_slot_count()
	site.roll_job_slots()
	if(S.is_position_available() || C.total_positions != 4 || disabled.total_positions || site.playable_slot_count() != slots)
		errors += "local slots [S.total_positions], [C.total_positions], [disabled.total_positions]"
	S.total_positions = 1
	S.drafted_only = TRUE
	site.roll_job_slots()
	if(S.total_positions != 1 || C.total_positions != 4)
		errors += "drafted roster changed"

	site.archetype = GET_SINGLETON(/singleton/submap_archetype/playablecolony)
	SSticker.playable_submaps += site
	if(F.location_key(C, 999) != site || F.location_key(C, 998))
		errors += "colony level"
	site.archetype = GET_SINGLETON(/singleton/submap_archetype/derelict/voxship)
	if(F.location_key(C, 999))
		errors += "space site selected"
	SSticker.playable_submaps -= site
	var/datum/job/crew = SSjobs.get_by_path(/datum/job/guardsman)
	var/list/levels = GLOB.using_map.station_levels
	if(length(levels) >= 2)
		var/first = F.location_key(crew, levels[1])
		var/second = F.location_key(crew, levels[2])
		if(!first || !second || first == second)
			errors += "Dauntless deck selection"
	var/list/groups = list("deck 1" = list(1), "deck 2" = list(2))
	groups[site] = list(3, 4)
	if(F.choose_group(groups) != site)
		errors += "colony pair passed over for singletons"
	groups -= site
	if(!(F.choose_group(groups) in groups) || F.choose_group(list()))
		errors += "solo or empty selection"
	qdel(C)
	qdel(S)
	qdel(disabled)
	qdel(site)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Flock passed.")
	return TRUE

/datum/unit_test/overmap_test/colony_roster
	name = "Colony Tribal roster"

/datum/unit_test/overmap_test/colony_roster/start_test()
	var/list/errors = list()
	var/datum/submap/colony_tribal/site = new(999)
	site.archetype = GET_SINGLETON(/singleton/submap_archetype/playablecolony)
	site.jobs = list()
	var/list/slate_titles = list("Landed Paladin", "Colony Chirurgeon", "Colony Artificer", "Gang Boss")
	var/list/chances = list("Landed Tribal" = 100, "Landed Paladin" = 60, "Pathfinder" = 50, "Colony Chirurgeon" = 40, "Colony Artificer" = 40, "Gang Boss" = 30, "Colony Ganger" = 100)
	for(var/path in site.archetype.crew_jobs)
		var/datum/job/submap/J = new path(site)
		J.spawnpoints = list(get_safe_turf())
		site.jobs[J.title] = J
		var/expects_slate = (J.title in slate_titles)
		var/singleton/hierarchy/outfit/outfit = GET_SINGLETON(J.outfit_type)
		if(J.field_id_type != (expects_slate ? /obj/item/card/id/visitor : null) || J.imperial_issue != expects_slate || J.starting_money || outfit.pda_type)
			errors += "[J.title] ID [J.field_id_type], Imperial [J.imperial_issue], balance [J.starting_money], outfit slate [outfit.pda_type]"
		if(J.drafted_only || J.spawn_chance != chances[J.title])
			errors += "[J.title] draft [J.drafted_only], chance [J.spawn_chance]"
	var/datum/job/submap/tribal = site.jobs["Landed Tribal"]
	var/datum/job/submap/pathfinder = site.jobs["Pathfinder"]
	var/datum/job/submap/boss = site.jobs["Gang Boss"]
	var/datum/job/submap/ganger = site.jobs["Colony Ganger"]
	if(SSjobs.get_crew_job("Gang Boss") || !istype(SSjobs.get_crew_job("Ganger"), /datum/job/deck_scum))
		errors += "unexpected Dauntless gang titles"
	if(length(site.jobs) != 7 || boss?.total_positions != 1 || ganger?.total_positions != 0 || tribal?.total_positions != 2 || site.archetype.roster_cost() != 4 || site.playable_slot_count() != 4)
		errors += "jobs [length(site.jobs)], Tribals [tribal?.total_positions], budget [site.playable_slot_count()]"
	var/datum/game_mode/infestation = SSticker.mode_cache["genestealer"]
	if(site.archetype.roster_cost() + 1 != infestation?.playable_budget_cost)
		errors += "colony and Purestrain disagree with Infestation budget"
	if(!length(errors))
		for(var/i = 1 to 50)
			for(var/title in site.jobs)
				var/datum/job/submap/J = site.jobs[title]
				J.total_positions = initial(J.total_positions)
			boss.spawn_chance = i == 1 ? 100 : (i == 2 ? 0 : initial(boss.spawn_chance))
			site.roll_job_slots()
			var/specialists = 0
			for(var/title in site.jobs)
				var/datum/job/submap/J = site.jobs[title]
				if(J != tribal && J != ganger && J.is_position_available())
					specialists++
			if(tribal.total_positions != (boss.total_positions ? 0 : 2) || ganger.total_positions != (boss.total_positions ? 2 : 0) || specialists != 2 || site.playable_slot_count() != 4)
				errors += "roll [i], Boss [boss.total_positions], Gangers [ganger.total_positions], Tribals [tribal.total_positions], specialists [specialists]"
				break
		pathfinder.spawnpoints.Cut()
		pathfinder.total_positions = 1
		if(site.playable_slot_count())
			errors += "missing Pathfinder spawn accepted"
	for(var/title in site.jobs)
		qdel(site.jobs[title])
	qdel(site)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Roster matched.")
	return TRUE

/datum/unit_test/overmap_test/colony_population
	name = "Colony population bonus"

/datum/unit_test/overmap_test/colony_population/start_test()
	var/list/errors = list()
	var/list/imperial_chances = list("Imperial Colonist" = 100, "Colonial Militiaman" = 70, "Colonial Governor" = 45, "Colonial Medicae" = 45, "Colonial Enginseer" = 40, "Imperial Preacher" = 30, "Frontier Merchant" = 25, "PDF Deserter" = 20)
	for(var/path in list(/singleton/submap_archetype/colony_imperial, /singleton/submap_archetype/playablecolony, /singleton/submap_archetype/playablecolony2, /singleton/submap_archetype/chaoscolony))
		var/singleton/submap_archetype/A = GET_SINGLETON(path)
		var/imperial = path == /singleton/submap_archetype/colony_imperial
		var/chaos = path == /singleton/submap_archetype/chaoscolony
		var/tribal = path == /singleton/submap_archetype/playablecolony
		var/wreck = path == /singleton/submap_archetype/playablecolony2
		var/base = chaos ? 5 : (wreck ? 2 : 4)
		if(A.roster_cost() != base || (imperial && length(A.crew_jobs) != 8))
			errors += "[A.descriptor] base [A.roster_cost()], [length(A.crew_jobs)] jobs"
		for(var/population in list(42, 43, 60))
			var/datum/submap/site = tribal ? new /datum/submap/colony_tribal(999) : new /datum/submap(999)
			site.archetype = A
			site.jobs = list()
			for(var/jobtype in A.crew_jobs)
				var/datum/job/submap/J = new jobtype(site)
				J.spawnpoints = list(get_safe_turf())
				site.jobs[J.title] = J
				if(imperial && (J.spawn_chance != imperial_chances[J.title] || J.total_positions != 1 || !J.imperial_issue || !J.field_id_type))
					errors += "[J.title] chance [J.spawn_chance], slots [J.total_positions], ID [J.field_id_type]"
			var/bonus = population >= 43 && !chaos && !wreck
			site.roll_job_slots(population)
			if(bonus)
				site.roll_job_slots(population)
			var/count = 0
			var/distinct = 0
			for(var/title in site.jobs)
				var/datum/job/submap/J = site.jobs[title]
				count += J.total_positions
				if(J.total_positions)
					distinct++
			var/expected_roles = (imperial || chaos) ? 4 : (wreck ? 2 : 3)
			if(count != base + bonus + chaos || site.playable_slot_count() != base + bonus || distinct != expected_roles)
				errors += "[A.descriptor] at [population]: [count] slots, [site.playable_slot_count()] reported, [distinct] roles"
			if(imperial)
				var/datum/job/submap/C = site.jobs["Imperial Colonist"]
				if(!C?.total_positions || (!bonus && C.total_positions != 1))
					errors += "Colonists at [population]: [C?.total_positions]"
			for(var/title in site.jobs)
				qdel(site.jobs[title])
			qdel(site)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Slots matched.")
	return TRUE

/datum/unit_test/overmap_test/colony_exclusion
	name = "Only one Imperial colony may spawn per round"

/datum/unit_test/overmap_test/colony_exclusion/start_test()
	var/list/templates = SSticker.playable_templates()
	var/list/colonies = list(templates[/singleton/submap_archetype/playablecolony], templates[/singleton/submap_archetype/colony_imperial])
	if(null in colonies)
		fail("Missing an Imperial colony template.")
		return TRUE
	for(var/datum/map_template/ruin/first in colonies)
		var/list/banned = list()
		first.record_ruin_bans(banned)
		for(var/datum/map_template/ruin/other in colonies)
			if(first == other)
				continue
			if(!(other.id in banned) || !(first.id in banned) || !other.conflicts_with_sites(list(first.type)) || first.conflicts_with_sites(list()))
				fail("Selecting [first.name] did not exclude [other.name] in both planning and generation.")
				return TRUE
	pass("Each Imperial colony excludes the other.")
	return TRUE

/datum/unit_test/overmap_test/pact_gear
	name = "Blood Pact weapons and supplies"

/datum/unit_test/overmap_test/pact_gear/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	for(var/role in list("A80", "Kantrael", "Commando", "Magir"))
		var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
		var/path = /singleton/hierarchy/outfit/job/ccolony/bloodpact
		if(role == "Magir")
			path = /singleton/hierarchy/outfit/job/ccolony/bloodpact/magir
		if(role == "Commando")
			path = /singleton/hierarchy/outfit/job/ccolony/bloodpact/commando
		var/singleton/hierarchy/outfit/job/ccolony/bloodpact/kit = GET_SINGLETON(path)
		kit.equip(H, role, null, OUTFIT_ADJUSTMENT_SKIP_ID_PDA | OUTFIT_ADJUSTMENT_SKIP_POST_EQUIP)
		kit.post_equip(H, role == "Kantrael")
		var/list/stowed = H.back.contents + H.belt.contents
		var/list/counts = list()
		for(var/obj/item/I in stowed)
			counts[I.type]++
		var/obj/item/stack/medical/bruise_pack/gauze = locate() in stowed
		if(gauze?.amount != kit.gauze_lengths || !(locate(/obj/item/reagent_containers/food/snacks/pluto) in stowed) || !counts[kit.cash_type])
			errors += "[role] missing provisions, gauze [gauze?.amount]"
		for(var/supply in kit.field_supplies)
			if(counts[supply] != kit.field_supplies[supply])
				errors += "[role] [counts[supply]] [supply]"
		if(!istype(H.l_hand, kit.l_hand) || !istype(H.belt, kit.belt) || H.r_hand || (kit.knife_type && !counts[kit.knife_type]))
			errors += "[role] hands [H.l_hand], [H.r_hand], belt [H.belt], knife [kit.knife_type]"
		var/expected = kit.suit_store
		if(role == "A80")
			expected = /obj/item/gun/projectile/automatic/autogun/a80/bloodpact
			var/mags = counts[/obj/item/ammo_magazine/autogun]
			if(mags < 3 || mags > 4 || counts[/obj/item/cell/device/high/laspack])
				errors += "A80 spares [mags]"
		if(role == "Kantrael")
			expected = /obj/item/gun/energy/lasgun/kantrael/bloodpact
			if(counts[/obj/item/cell/device/high/laspack] != 2 || counts[/obj/item/ammo_magazine/autogun])
				errors += "Kantrael spares"
		if(H.s_store?.type != expected)
			errors += "[role] primary [H.s_store]"
		else
			var/image/slung = H.s_store.get_mob_overlay(H, slot_s_store_str)
			if(!(slung.icon_state in icon_states(slung.icon)))
				errors += "[role] missing sling [slung.icon_state]"
		if(role == "Commando")
			var/obj/item/clothing/vest = H.wear_suit
			if(!(locate(/obj/item/clothing/accessory/arm_guards/flak) in vest.accessories) || !(locate(/obj/item/clothing/accessory/leg_guards/flak) in vest.accessories))
				errors += "missing limb guards"
		for(var/obj/item/gun/G in list(H.s_store, H.l_hand))
			var/start = G.sel_mode
			if(istype(G, /obj/item/gun/projectile))
				var/obj/item/gun/projectile/P = G
				if(!P.getAmmo())
					errors += "empty [P]"
			if(istype(G, /obj/item/gun/energy))
				var/obj/item/gun/energy/E = G
				if(!istype(E.power_supply, E.cell_type) || E.power_supply.charge < E.charge_cost)
					errors += "empty or incompatible pack on [E]"
			for(var/i in 1 to length(G.firemodes))
				G.switch_firemodes()
			if(G.sel_mode != start)
				errors += "[G] selector [G.sel_mode] expected [start]"
		qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Equipped.")
	return TRUE

/datum/unit_test/overmap_test/cabal_election
	name = "Cabal election"

/datum/unit_test/overmap_test/cabal_election/start_test()
	var/list/errors = list()
	var/singleton/submap_archetype/tzeentch/site = GET_SINGLETON(/singleton/submap_archetype/tzeentch)
	var/datum/job/submap/tzeentch/J = new
	var/obj/submap_landmark/spawnpoint/point = /obj/submap_landmark/spawnpoint/tzeentch_sorcerer
	if(length(site.crew_jobs) != 1 || !(J.type in site.crew_jobs) || J.total_positions != 4 || initial(point.name) != J.title)
		fail("Expected four Disciple slots including the lab.")
		return TRUE
	var/list/members = list()
	for(var/i = 1 to 4)
		members += new /datum/mind
	if(site.assign_cabal(J, members.Copy(1, 4)) || !site.assign_cabal(J, members.Copy()))
		fail("Expected the draft to require four volunteers.")
		return TRUE
	J.current_positions = 4
	for(var/datum/mind/M in members)
		var/mob/living/carbon/human/H = new(get_safe_turf(), SPECIES_HUMAN)
		H.mind = M
		M.current = H
		H.zone_sel = new /obj/screen/zone_sel(null)
		J.equip(H, J.title)
		J.post_equip_rank(H, J.title)
		if(M.assigned_job != J || M.tzeentch_sorcerer || M.chaos_oath?.favour != 15 || H.psi?.base_grade != PSI_RANK_IOTA)
			errors += "Disciple [M.assigned_role], favour [M.chaos_oath?.favour], grade [H.psi?.base_grade]"
	if(length(J.school_pool) != length(GLOB.imperial_disciplines) - 4)
		errors += "Disciple schools left [length(J.school_pool)]"
	var/datum/mind/A = members[1]
	var/datum/mind/B = members[2]
	var/datum/mind/C = members[3]
	var/datum/mind/D = members[4]
	J.ballots = list()
	J.ballots[A] = B
	J.ballots[B] = B
	J.ballots[C] = A
	J.ballots[D] = A
	if(!(J.ballot_winner(members) in list(A, B)))
		errors += "Tie included a non-leader."
	if(J.ballot_winner(list(C, D)))
		errors += "Counted votes for absent candidates."
	J.ballots[D] = B
	var/mob/living/carbon/human/winner = B.current
	var/datum/chaos_oath/oath = B.chaos_oath
	var/first = length(winner.psi?.disciplines) ? winner.psi.disciplines[1] : null
	if(round_duration_in_ticks < 9 MINUTES)
		winner.apply_cult_name(oath, "Iren Mal")
		if(B.name != "Iren Mal" || winner.real_name != B.name || winner.dna.real_name != B.name)
			errors += "Rename did not follow the mind and DNA."
	if(J.ballot_winner(members) != B || !J.promote(B) || J.promote(A))
		errors += "Expected one Sorcerer."
	if(!B.tzeentch_sorcerer || !istype(B.assigned_job, /datum/job/submap/tzeentch/sorcerer) || B.special_role != B.assigned_role || B.chaos_oath != oath || oath?.favour != 40)
		errors += "Promotion [B.assigned_role], favour [oath?.favour]"
	if(!first || winner.psi?.base_grade != PSI_RANK_DELTA || winner.psi.learning_grades[first] != PSI_RANK_DELTA || length(J.school_pool))
		errors += "Sorcerer grade [winner.psi?.base_grade], schools left [length(J.school_pool)]"
	if(!istype(winner.r_hand, /obj/item/material/twohanded/ritual_staff/seer) || !istype(winner.belt, /obj/item/gun/energy/lasgun/laspistol/accatran))
		errors += "Sorcerer equipped [winner.r_hand] and [winner.belt]."
	if(B.assigned_job != J)
		qdel(B.assigned_job)
	for(var/datum/mind/M in members)
		var/mob/H = M.current
		if(M.chaos_oath)
			GLOB.tzeentch_cult.remove_antagonist(M)
		qdel(M)
		qdel(H)
	qdel(J)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Elected.")
	return TRUE

/datum/unit_test/overmap_test/pact_heretek
	name = "Bloodpact Heretek"

/datum/unit_test/overmap_test/pact_heretek/start_test()
	if(GLOB.using_map.path != "torch")
		skip("Dauntless only.")
		return TRUE
	var/list/errors = list()
	var/datum/job/submap/bloodpactsoldier/heretek/J = new
	var/datum/job/reference = SSjobs.get_by_path(/datum/job/magos_explorator)
	var/obj/submap_landmark/spawnpoint/point = /obj/submap_landmark/spawnpoint/bloodpact_heretek
	if(!J.drafted_only || J.total_positions != 1 || initial(point.name) != J.title)
		errors += "draft [J.title], [J.total_positions] positions"
	if(J.attribute_points != reference.attribute_points || J.combat_points != reference.combat_points || J.skill_points != reference.skill_points || J.min_skill == reference.min_skill || J.max_skill == reference.max_skill)
		errors += "training budget [J.training_budget()] or shared profile"
	for(var/path in (reference.min_skill | reference.max_skill))
		if(J.min_skill[path] != reference.min_skill[path] || J.max_skill[path] != reference.max_skill[path])
			errors += "skill mismatch [path]"
	var/mob/living/carbon/human/H = new(get_safe_turf(), SPECIES_HUMAN)
	H.mind = new
	H.mind.current = H
	H.mind.assigned_job = J
	H.mind.assigned_role = J.title
	J.equip(H, J.title)
	J.post_equip_rank(H, J.title)
	if(H.mind.chaos_oath?.patron != GLOB.bloodpact || H.mind.chaos_oath?.favour != 5)
		errors += "oath [H.mind.chaos_oath], favour [H.mind.chaos_oath?.favour]"
	var/datum/species/human/techpriest/senior/explorator/pattern = all_species[SPECIES_MAGOS_EXPLORATOR]
	if(!istype(H.internal_organs_by_name[BP_EYES], pattern.has_organ[BP_EYES]))
		errors += "missing Explorator optics"
	if(pattern.limb_augments[BP_R_ARM] != /obj/item/organ/internal/augment/active/item/auspex)
		errors += "Explorator arm changed"
	var/obj/item/organ/internal/augment/active/item/weapon/rotary/R = H.internal_organs_by_name["[BP_R_ARM]_aug"]
	var/obj/item/gun/projectile/automatic/autogun/rotary/G = R?.item
	if(!istype(G) || !length(G.ammo_magazine?.stored_ammo) || !R.deploy(FALSE) || !R.retract(FALSE))
		errors += "Right arm stubber missing, empty or unusable"
	for(var/tag in pattern.limb_augments)
		if(tag != BP_R_ARM && !istype(H.internal_organs_by_name["[tag]_aug"], pattern.limb_augments[tag]))
			errors += "missing [tag] implant"
	for(var/obj/item/organ/internal/augment/path as anything in list(pattern.skin_type, pattern.spine_type, /obj/item/organ/internal/augment/mechadendrites, /obj/item/organ/internal/augment/active/las_emitter))
		if(!istype(H.internal_organs_by_name[initial(path.organ_tag)], path))
			errors += "missing [path]"
	var/obj/item/organ/internal/augment/active/dice/controller = H.get_dice()
	if(!controller || controller.offline() || !(H.internal_organs_by_name["head_aug"] in controller.panel_items()) || !(H.internal_organs_by_name[BP_CHEST + "_aug_mechadendrites"] in controller.panel_items()))
		errors += "missing DICE controls"
	if(can_fit_augment(H, H, /obj/item/organ/internal/augment/boost/muscle))
		errors += "starting kit bypassed the surgery limit"
	if(H.mind.chaos_oath)
		GLOB.bloodpact.remove_antagonist(H.mind)
	qdel(H.mind)
	qdel(H)
	qdel(J)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Heretek equipped.")
	return TRUE

/datum/unit_test/overmap_test/death_brigade
	name = "Death Brigade roster, equipment and merchant stock"

/datum/unit_test/overmap_test/death_brigade/start_test()
	if(GLOB.using_map.path != "torch")
		skip("Dauntless only.")
		return TRUE
	var/list/errors = list()
	var/singleton/submap_archetype/chaoscolony/colony = GET_SINGLETON(/singleton/submap_archetype/chaoscolony)
	var/datum/job/submap/bloodpactsoldier/commando/job = new
	var/obj/submap_landmark/spawnpoint/point = /obj/submap_landmark/spawnpoint/death_brigade
	if(!(job.type in colony.crew_jobs) || !job.drafted_only || job.total_positions != 1 || initial(point.name) != job.title)
		errors += "draft [job.title] ([job.total_positions] positions)"
	var/mob/living/carbon/human/H = new(get_safe_turf(), SPECIES_HUMAN)
	var/singleton/hierarchy/outfit/kit = job.get_outfit(H)
	kit.equip(H, job.title, null, OUTFIT_ADJUSTMENT_SKIP_ID_PDA)
	var/obj/item/clothing/suit/armor/grim/cult/bloodpact/masterwork/commando/vest = H.wear_suit
	if(!istype(vest) || (locate(/obj/item/clothing/accessory/war_cloak) in vest.accessories) || (locate(/obj/item/clothing/accessory/armor_plate) in vest.accessories))
		errors += "commando missing fixed carapace or wearing a plate or cloak"
	if(!istype(H.wear_mask, /obj/item/clothing/mask/gas/security/bloodpact/commando) || !istype(H.head, /obj/item/clothing/head/helmet/flak/chaos/bloodpact/masterwork/commando))
		errors += "mask [H.wear_mask] or helmet [H.head]"
	if(istype(vest) && H.wear_mask)
		vest.quality = QUALITY_AVERAGE
		var/list/chest = H.get_armors_by_zone(H.get_organ(BP_CHEST), DAMAGE_BRUTE, DAMAGE_FLAG_BULLET)
		var/list/head = H.get_armors_by_zone(H.get_organ(BP_HEAD), DAMAGE_BRUTE, DAMAGE_FLAG_BULLET)
		var/datum/extension/armor/carrier = get_extension(vest, /datum/extension/armor)
		if(!(carrier in chest) || chest[carrier] || carrier.get_value("bullet") != ARMOR_BALLISTIC_CARAPACE || carrier.get_value("laser") != ARMOR_LASER_CARAPACE)
			errors += "commando carapace [vest.armor["bullet"]]/[vest.armor["laser"]], bonus [chest[carrier]]"
		if(!H.head || H.head.armor_durability() != 320 || vest.armor_durability() != 360 || H.head.armor["bullet"] != ARMOR_BALLISTIC_CARAPACE-1)
			errors += "commando helmet [H.head] does not match the carapace"
		var/singleton/hierarchy/outfit/regular_kit = GET_SINGLETON(/singleton/hierarchy/outfit/job/ccolony/bloodpact)
		var/obj/item/clothing/suit/armor/regular = new regular_kit.suit(H.loc)
		var/obj/item/clothing/accessory/armor_plate/plate = locate() in regular.accessories
		if(!plate || !(plate.accessory_flags & ACCESSORY_REMOVABLE) || regular.armor["bullet"] != ARMOR_BALLISTIC_FLAK)
			errors += "regular Pact flak [regular] missing removable insert"
		else
			regular.remove_accessory(null, plate)
			if(vest.can_attach_accessory(plate) || !regular.can_attach_accessory(plate))
				errors += "Pact plate should fit regular flak only"
			regular.attach_accessory(null, plate)
		qdel(regular)
		if(!(get_extension(H.wear_mask, /datum/extension/armor) in head))
			errors += "missing mask layer"
	H.GrantTrait(/singleton/trait/bloodpact, job.pact_conditioning, "bloodpact job")
	if(abs(H.felt_pain_multiplier() - 0.85) > 0.001 || job.min_skill[SKILL_COMBAT] != SKILL_MASTER)
		errors += "pain [H.felt_pain_multiplier()], combat [job.min_skill[SKILL_COMBAT]]"
	var/datum/job/submap/bloodpactmagir/leader = new
	var/mob/living/carbon/human/magir = new(H.loc, SPECIES_HUMAN)
	var/singleton/hierarchy/outfit/leader_kit = leader.get_outfit(magir)
	leader_kit.equip(magir, leader.title, null, OUTFIT_ADJUSTMENT_SKIP_ID_PDA)
	var/obj/item/clothing/suit/armor/grim/cult/bloodpact/leader_vest = magir.wear_suit
	var/obj/item/clothing/accessory/war_cloak/cloak = locate() in leader_vest?.accessories
	var/list/layers = magir.get_armors_by_zone(magir.get_organ(BP_CHEST), DAMAGE_BRUTE, DAMAGE_FLAG_BULLET)
	if(cloak?.type != /obj/item/clothing/accessory/war_cloak || !(get_extension(cloak, /datum/extension/armor) in layers))
		errors += "Magir missing crimson cloak or its armour layer"
	qdel(magir)
	qdel(leader)
	var/datum/trader/ship/clothingshop/outfitter/shop = new
	var/list/stock = typesof(/obj/item/clothing/accessory/war_cloak) + typesof(/obj/item/clothing/suit/fur_coat) + typesof(/obj/item/clothing/mask/hound)
	stock += /obj/item/clothing/mask/gas/security/bloodpact/commando
	stock += typesof(/obj/item/clothing/head/inspector) + typesof(/obj/item/clothing/suit/inspector)
	stock += typesof(/obj/item/clothing/under/inspector) + typesof(/obj/item/clothing/gloves/inspector) + typesof(/obj/item/clothing/shoes/inspector)
	if(length(stock) != 42)
		errors += "expected 42 field items, found [length(stock)]"
	for(var/path in stock)
		var/obj/item/clothing/C = new path(H.loc)
		var/durability = 50
		if(path == /obj/item/clothing/suit/inspector/armoured)
			durability = 385
		else if(path == /obj/item/clothing/suit/inspector)
			durability = 280
		else if(path == /obj/item/clothing/suit/inspector/ordinator)
			durability = 135
		else if(path == /obj/item/clothing/head/inspector/ordinator)
			durability = 125
		else if(path == /obj/item/clothing/head/inspector)
			durability = 230
		else if(path in list(/obj/item/clothing/suit/inspector/confessor, /obj/item/clothing/head/inspector/absolver, /obj/item/clothing/gloves/inspector/mail))
			durability = 100
		if(!(path in shop.possible_trading_items) || get_value(path) <= 15 || C.armor_durability() != durability || !get_extension(C, /datum/extension/armor))
			errors += "[path] stock, price [get_value(path)] or durability [C.armor_durability()]"
		qdel(C)
	var/mob/living/carbon/human/inspector = new(H.loc, SPECIES_HUMAN)
	var/obj/item/clothing/suit/inspector/armoured/duster = new(H.loc)
	inspector.equip_to_slot_if_possible(new /obj/item/clothing/under/inspector(H.loc), slot_w_uniform)
	inspector.equip_to_slot_if_possible(duster, slot_wear_suit)
	inspector.equip_to_slot_if_possible(new /obj/item/clothing/head/inspector(H.loc), slot_head)
	inspector.equip_to_slot_if_possible(new /obj/item/clothing/gloves/inspector(H.loc), slot_gloves)
	inspector.equip_to_slot_if_possible(new /obj/item/clothing/shoes/inspector(H.loc), slot_shoes)
	if(inspector.wear_suit != duster || !inspector.w_uniform || !inspector.head || !inspector.gloves || !inspector.shoes)
		errors += "incomplete inspector outfit"
	var/obj/item/clothing/accessory/war_cloak/order/gold = new(H.loc)
	var/obj/item/clothing/accessory/war_cloak/order_silver/silver = new(H.loc)
	if(!duster.can_attach_accessory(gold))
		errors += "duster rejected its cloak"
	else
		duster.attach_accessory(null, gold)
		if(duster.can_attach_accessory(silver))
			errors += "duster accepted two cloaks"
		duster.remove_accessory(null, gold)
		if(!duster.can_attach_accessory(silver))
			errors += "cloak slot still occupied"
	qdel(gold)
	qdel(silver)
	qdel(inspector)
	qdel(shop)
	qdel(H)
	qdel(job)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Matched.")
	return TRUE

/datum/unit_test/overmap_test/metamagic
	name = "Tzeentch rods, stock and spell modifiers"

/datum/unit_test/overmap_test/metamagic/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/datum/trader/ship/dark_wanderer/dealer = new
	var/datum/trader/ship/rare_materials/factor = new
	var/obj/decal/cleanable/chaos_circle/tzeentch/C = new(site)
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/datum/mind/M = new
	H.mind = M
	M.current = H
	var/datum/chaos_oath/tzeentch/O = new
	M.chaos_oath = O
	for(var/rank in list(39, 40, 75))
		O.favour = rank
		if((("Craft Rod" in C.rite_actions(M)) != (rank >= 40)) || ("Craft Rod" in O.personal_rites()))
			errors += "Craft Rod at [rank] favour"
	for(var/i = 1 to 12)
		dealer.tick()
		factor.tick()
	if(length(dealer.trading_items) != 2 || length(factor.trading_items) != 11 || chaos_rite_power("Craft Rod") != 15)
		errors += "stock or rite cost"
	var/last_price = 0
	for(var/path in list("Arcane Binding", /obj/item/metamagic_rod/empower, /obj/item/metamagic_rod/maximize))
		var/binding = path == "Arcane Binding"
		var/list/recipe = binding ? arcane_binding_materials() : rod_materials(path)
		if(length(recipe) != 3 || (!binding && !(path in dealer.trading_items)) || length(recipe - factor.trading_items) || C.ritual_sheets(recipe))
			errors += "[path] catalogue or incomplete offering"
		var/price = 0
		var/list/stock = list()
		for(var/sheet in recipe)
			var/index = factor.trading_items.Find(sheet)
			if(index)
				price += factor.get_item_value(index, SKILL_UNSKILLED) * recipe[sheet]
			var/obj/item/stack/material/S = new sheet(site, recipe[sheet] + 1)
			stock += S
		var/list/offerings = C.ritual_sheets(recipe)
		if(length(offerings) != length(recipe) || price <= last_price || (!binding && price >= get_value(path) * dealer.margin))
			errors += "[path] recipe [price]"
		last_price = price
		for(var/obj/item/stack/material/S in stock)
			if(offerings?[S] != recipe[S.type] || !S.use(offerings[S]) || S.get_amount() != 1)
				errors += "[path] amount for [S.type]"
		if(C.ritual_sheets(recipe))
			errors += "[path] accepted too few materials"
		QDEL_NULL_LIST(stock)
	var/obj/item/stack/material/silver/first = new(site, 1)
	var/obj/item/stack/material/silver/second = new(site, 1)
	var/list/split = C.ritual_sheets(list(/obj/item/stack/material/silver = 2))
	if(split?[first] != 1 || split?[second] != 1)
		errors += "split offering"
	qdel(first)
	qdel(second)
	H.set_warp_favour(5)
	for(var/action in list("Speech", "Far Speech", "Aspect", "Hellfire", "Elemental Weapon", "Warding Aegis", "Rite of Warding", "Rite of Endurance"))
		H.adjust_warp_power(25)
		var/before = H.warp_power
		if(!H.pay_rite_blood(null, 0, null, action) || H.warp_power != before - chaos_rite_power(action))
			errors += "[action] Power payment"
	H.adjust_warp_power(25)
	for(var/action in list("Rite of Strength", "Craft Rod", "Arcane Binding", "Oath of Blood", "Draw circle"))
		if(H.pay_rite_blood(null, 0, null, action))
			errors += "[action] accepted without blood"
	H.set_warp_favour(0)
	var/obj/item/metamagic_rod/empower/E = new(site)
	var/obj/item/metamagic_rod/maximize/R = new(site)
	var/singleton/psionic_power/focused/field/fireball/F = GET_SINGLETON(/singleton/psionic_power/focused/field/fireball)
	var/singleton/psionic_power/focused/field/storm/S = GET_SINGLETON(/singleton/psionic_power/focused/field/storm)
	var/singleton/psionic_power/focused/field/chain/L = GET_SINGLETON(/singleton/psionic_power/focused/field/chain)
	H.put_in_active_hand(E)
	E.primed = TRUE
	if(F.damage_formula(PSI_RANK_GAMMA, H) != "10d4 + 50" || E.remaining(H) || F.cast_radius(PSI_RANK_GAMMA, E) != 1)
		errors += "Empower preview"
	F.roll_damage(PSI_RANK_GAMMA, H)
	if(E.primed || !E.remaining(H) || R.remaining(H) || F.dice_count(PSI_RANK_GAMMA, H) != 8)
		errors += "Empower cooldown"
	H.put_in_inactive_hand(R)
	R.primed = TRUE
	if(F.cast_radius(PSI_RANK_GAMMA, R) != 2 || S.cast_radius(PSI_RANK_ALPHA, R) != 5 || L.cast_radius(PSI_RANK_ALPHA, R) || F.dice_count(PSI_RANK_GAMMA, H) != 8 || !R.discharge(H) || R.discharge(H))
		errors += "Maximize radius, damage or cooldown"
	H.mind = null
	M.current = null
	for(var/datum/D in list(E, R, C, H, M, O, dealer, factor))
		qdel(D)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Rod checks passed.")
	return TRUE

/datum/unit_test/overmap_test/witch_hunter
	name = "Witch Hunter arms and ammunition"

/datum/unit_test/overmap_test/witch_hunter/start_test()
	if(GLOB.using_map.path != "torch")
		skip("Dauntless only.")
		return TRUE
	var/list/errors = list()
	var/datum/job/submap/noble/job = new
	for(var/choice in list("Sword", "Shotgun"))
		var/mob/living/carbon/human/H = new(get_safe_turf(), SPECIES_HUMAN)
		H.mind = new("hunter_test")
		H.mind.current = H
		H.mind.assigned_job = job
		H.mind.assigned_role = job.title
		var/singleton/hierarchy/outfit/kit = job.get_outfit(H)
		kit.equip(H, job.title, null, OUTFIT_ADJUSTMENT_SKIP_ID_PDA)
		H.mind.witch_hunter_muster = weakref(H)
		if(job.issue_hunter_kit(H, "Axe") || !job.issue_hunter_kit(H, choice) || job.issue_hunter_kit(H, choice))
			errors += "[choice] invalid choice or repeat issue"
		var/obj/item/gun/projectile/gun = H.r_hand
		var/sword = choice == "Sword"
		var/gun_path = sword ? /obj/item/gun/projectile/pistol/slug/old : /obj/item/gun/projectile/shotgun/pump/combat
		var/blade_path = sword ? /obj/item/material/twohanded/ravenor/sword/broadsword : /obj/item/material/twohanded/ravenor/knife/bowie
		var/spare_path = sword ? /obj/item/ammo_magazine/magnum/ms : /obj/item/ammo_magazine/shotholder/ms
		var/casing = sword ? /obj/item/ammo_casing/magnum/ms : /obj/item/ammo_casing/shotgun/ms
		var/obj/item/ammo_magazine/spare = locate(spare_path) in H.back
		if(H.wear_suit?.type != /obj/item/clothing/suit/inspector || H.head?.type != /obj/item/clothing/head/inspector || !(H.get_heat_protection_flags(1200) & UPPER_TORSO))
			errors += "[choice] coat [H.wear_suit], hat [H.head] or heat coverage"
		if(!istype(gun, gun_path) || !istype(H.belt, blade_path) || !spare || length(spare.stored_ammo) != spare.max_ammo)
			errors += "[choice] gun [gun], blade [H.belt], reload [spare]"
		else
			var/list/rounds = sword ? gun.ammo_magazine.stored_ammo : gun.loaded
			if(length(rounds) != (sword ? 12 : 7))
				errors += "[choice] loaded [length(rounds)] rounds"
			for(var/i = 1 to length(rounds))
				var/obj/item/ammo_casing/C = rounds[sword ? length(rounds) - i + 1 : i]
				if(C.type != casing || !C.BB || C.BB.engraved_rune != (i <= 3 ? /singleton/trait/general/pentagrammatic_knowledge : null))
					errors += "[choice] round [i] [C.type], rune [C.BB?.engraved_rune]"
			for(var/obj/item/ammo_casing/C in spare.stored_ammo)
				if(C.type != casing || !C.BB || C.BB.engraved_rune)
					errors += "[choice] reload [C.type], rune [C.BB?.engraved_rune]"
		qdel(H)
	qdel(job)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Matched.")
	return TRUE

/datum/unit_test/overmap_test/playable_rosters
	name = "Round planner fills compatible rosters and separates crew from offsite jobs"

/datum/unit_test/overmap_test/playable_rosters/start_test()
	if(GLOB.using_map.path != "torch")
		skip("Dauntless rosters only.")
		return TRUE
	var/list/templates = SSticker.playable_templates()
	var/list/costs = list()
	for(var/archetype in list(/singleton/submap_archetype/derelict/voxship, /singleton/submap_archetype/colony_imperial, /singleton/submap_archetype/playablecolony, /singleton/submap_archetype/playablecolony2, /singleton/submap_archetype/chaoscolony))
		var/datum/map_template/ruin/template = templates[archetype]
		if(!template)
			fail("Missing playable template [archetype].")
			return TRUE
		costs[template] = SSticker.template_slot_count(template)
	var/datum/map_template/ruin/wreck = templates[/singleton/submap_archetype/playablecolony2]
	var/datum/game_mode/planet_mode = SSticker.mode_cache["genestealer"]
	if(!planet_mode || (wreck.playable_archetype in planet_mode.required_playable_sites) || !SSticker.mode_allows_extra_site(planet_mode, wreck.playable_archetype))
		fail("The Halifax must remain optional during Exoplanet Infestation.")
		return TRUE
	var/list/wreck_cost = list()
	wreck_cost[wreck] = costs[wreck]
	var/list/selected = list()
	if(SSticker.fit_extra_sites(wreck_cost, 1, list(), selected) || SSticker.fit_extra_sites(wreck_cost, 2, list(), selected) != 2 || !(wreck in selected))
		fail("The Halifax should require two spare points, got [costs[wreck]].")
		return TRUE
	var/list/expected_spend = list("3" = 2, "4" = 4, "5" = 5, "8" = 8, "10" = 9, "12" = 11, "18" = 13)
	for(var/budget in list(3, 4, 5, 8, 10, 12, 18))
		var/list/chosen = list()
		var/spent = SSticker.fit_extra_sites(costs, budget, list(), chosen)
		var/list/reserved = list()
		var/total = 0
		for(var/datum/map_template/ruin/template in chosen)
			if((template.type in reserved) || template.conflicts_with_sites(reserved))
				fail("Duplicate or conflicting sites at [budget] points.")
				return TRUE
			reserved += template.type
			total += costs[template]
		if(spent != expected_spend["[budget]"] || total != spent)
			fail("Spent [spent] points for [total] slots at a budget of [budget].")
			return TRUE
	var/datum/game_mode/infestation = SSticker.mode_cache["demeter_infestation"]
	if(!infestation || !SSticker.has_required_sites(infestation, templates) || SSticker.has_required_sites(infestation, list()))
		fail("Demeter eligibility did not follow the available sites.")
		return TRUE
	if(SSjobs.get_crew_job("Kasrkin") || SSjobs.get_crew_job("Merchant") != SSjobs.get_by_path(/datum/job/merchant) || SSjobs.get_crew_job("Helmsman") != SSjobs.get_by_path(/datum/job/void_officer))
		fail("Crew job lookup did not respect the primary roster and alternate titles.")
		return TRUE
	pass("Full rosters fit the budget and crew lookup excludes offsite jobs.")
	return TRUE

/datum/unit_test/overmap_test/ship_combat
	name = "Ship gunnery and interdiction"

/datum/unit_test/overmap_test/ship_combat/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/obj/structure/ship_gun/gun = new(site)
	var/obj/structure/ship_gun/las/laser = new(site)
	var/obj/structure/ship_gun/las/tau/plasma = new(site)
	var/obj/item/ammo_magazine/bolt_belt/mag = new(site)
	var/obj/item/ammo_casing/bolter/round = mag.stored_ammo[1]
	if(gun.ammunition() != 90 || gun.accepts_round(round) || laser.ammunition() != 80)
		errors += "initial loads [gun.rounds], [laser.rounds]"
	var/obj/item/projectile/shot = gun.take_shot(site)
	if(shot.type != /obj/item/projectile/bullet/bolt/astartes/heavy || !gun.accepts_round(round))
		errors += "factory round [shot] or feed"
	qdel(shot)
	var/mob/living/carbon/human/user = new(site, SPECIES_HUMAN)
	gun.use_tool(mag, user)
	if(length(mag.stored_ammo) != mag.max_ammo - 1 || gun.rounds != 90)
		errors += "partial load [length(mag.stored_ammo)] remaining, [gun.rounds] loaded"
	shot = gun.take_shot(site)
	if(shot.type != /obj/item/projectile/bullet/bolt/astartes/heavy)
		errors += "wrong belt round [shot]"
	qdel(shot)
	var/obj/item/ammo_casing/bolter/astartes/wrong = new(site)
	if(gun.accepts_round(wrong))
		errors += "accepted [wrong.caliber]"
	qdel(wrong)
	var/obj/item/ammo_casing/bolter/standard = new(site)
	if(gun.accepts_round(standard))
		errors += "accepted [standard.caliber]"
	qdel(standard)
	var/obj/item/ammo_casing/bolter/astartes/heavy/spent = new(site)
	shot = spent.expend()
	qdel(shot)
	if(gun.accepts_round(spent))
		errors += "accepted spent casing"
	qdel(spent)
	shot = laser.take_shot(site)
	if(!istype(shot, /obj/item/projectile/beam/lasgun/longlas) || laser.accepts_round(round))
		errors += "las shot [shot] or ballistic feed"
	qdel(shot)
	laser.charge_start -= laser.charge_interval - 1
	if(laser.ammunition() != 79)
		errors += "early charge [laser.rounds]"
	laser.charge_start--
	if(laser.ammunition() != 80)
		errors += "missing charge [laser.rounds]"
	shot = plasma.take_shot(site)
	if(shot.type != /obj/item/projectile/bullet/heavyplasma || plasma.rounds != 79 || plasma.burst_size != 5 || gun.burst_size != 5 || gun.burst_size >= laser.burst_size)
		errors += "projectile [shot.type] or bursts [plasma.burst_size]/[gun.burst_size]/[laser.burst_size]"
	qdel(shot)
	qdel(plasma)
	var/obj/overmap/visitable/ship/home = map_sectors["[site.z]"]
	if(istype(home))
		if(istype(home, /obj/overmap/visitable/ship/torch))
			if(length(home.gunnery_decks) != 6 || home.gunnery_profile("Invalid"))
				errors += "invalid Dauntless deck options"
			for(var/deck in home.gunnery_decks)
				var/datum/ship_fire_lanes/profile = home.gunnery_profile(deck)
				if(!profile || profile.level != home.gunnery_decks[deck] || !length(profile.rows) || !length(profile.columns))
					errors += "[deck] has no hull at [home.gunnery_decks[deck]]"
					continue
				for(var/side in GLOB.cardinal)
					for(var/aimed in list(TRUE, FALSE))
						var/list/line = profile.burst_lines(side, aimed, FALSE)[1]
						var/turf/start = line[1]
						var/turf/end = line[2]
						if(!isspaceturf(start) || start.z != profile.level || end.z != start.z || get_dir(end, start) != side)
							errors += "[deck] bad trajectory from [side]"
						var/vertical = side == NORTH || side == SOUTH
						var/inside = vertical ? (start.x in profile.columns) : (start.y in profile.rows)
						if(inside != aimed || (vertical ? start.x != end.x : start.y != end.y))
							errors += "[deck] [side] aimed [aimed] from [start.x],[start.y] to [end.x],[end.y]"
		var/obj/machinery/computer/ship/gunnery/console = new(site)
		console.linked = home
		if(console.processing_flags & MACHINERY_PROCESS_SELF)
			errors += "idle console processing"
		if(console.connected(gun) || home.in_combat_range(home))
			errors += "blank tag or self-target"
		console.id_tag = gun.id_tag = "test battery"
		if(!console.connected(gun) || console.connected(laser))
			errors += "gun tag mismatch"
		var/obj/structure/ship_gun/heavy_cannon/cannonade/macro = new(site)
		LAZYADD(home.consoles, console)
		if(macro.targeting_computer() || macro.rounds || macro.capacity != 1)
			errors += "unlinked cannonade with [macro.rounds]/[macro.capacity] rounds"
		macro.id_tag = console.id_tag
		if(console.connected(macro) || macro.targeting_computer() != console)
			errors += "cannonade bridge firing or relay mismatch"
		macro.anchored = FALSE
		if(macro.targeting_computer())
			errors += "loose cannonade connected"
		var/obj/effect/pod_marker/target/mark = new(site)
		mark.ship_ref = weakref(home)
		mark.serial = 42
		mark.expires = world.time + 1
		console.ping_ref = weakref(mark)
		if(console.current_ping() != mark)
			errors += "missing active mark"
		console.load_pod(/obj/item/pod_chip)
		if(console.release_pod(41, 1) || console.release_pod(42, 1) || console.current_ping() != mark || length(console.pod_loads[/obj/item/pod_chip]) != 1)
			errors += "invalid drop consumed stock or ping"
		mark.expires = world.time
		if(console.current_ping() || console.ping_readout())
			errors += "expired mark visible"
		qdel(mark)
		qdel(macro)
		for(var/obj/overmap/visitable/ship/landable/craft in SSshuttle.ships)
			if(craft.gunnery_decks || craft.gunnery_profile("Bridge"))
				errors += "[craft] accepted Dauntless targeting"
			if(craft.status != SHIP_STATUS_OVERMAP && (craft.in_open_space() || home.in_combat_range(craft)))
				errors += "docked or transiting [craft] available"
		var/list/prior_fire = home.incoming_fire
		home.incoming_fire = null
		for(var/obj/overmap/visitable/ship/attacker in SSshuttle.ships)
			if(attacker == home)
				continue
			var/side = home.incoming_side(attacker)
			var/list/approach = home.incoming_fire[weakref(attacker)]
			if(!(side in GLOB.cardinal) || approach["until"] != world.time + 30 SECONDS || home.incoming_side(attacker) != side)
				errors += "unstable approach from [attacker] on side [side]"
			approach["until"] = world.time
			var/new_side = home.incoming_side(attacker)
			if(!(new_side in GLOB.cardinal) || side == new_side || home.incoming_side(attacker) != new_side)
				errors += "approach from [attacker] changed from [side] to [new_side]"
		home.incoming_fire = prior_fire
		var/old_pilot = home.last_pilot_skill
		var/old_computer = home.last_computer_skill
		var/old_operator = home.operator_skill
		home.update_operator_skill(user)
		home.update_operator_skill(null)
		if(home.last_pilot_skill != user.get_skill_value(SKILL_PILOT) || home.last_computer_skill != user.get_skill_value(SKILL_COMPUTER))
			errors += "lost last helmsman"
		if(home.beats_interdiction_defence(home, 10) || !home.beats_interdiction_defence(home, 11))
			errors += "equal skill threshold"
		home.last_pilot_skill = SKILL_BASIC
		var/chance = home.gunnery_chance(SKILL_TRAINED)
		home.last_pilot_skill = SKILL_MASTER
		if(home.gunnery_chance(SKILL_TRAINED) >= chance || home.gunnery_chance(SKILL_MASTER) <= home.gunnery_chance(SKILL_TRAINED))
			errors += "gunnery modifiers"
		home.last_pilot_skill = old_pilot
		home.last_computer_skill = old_computer
		home.operator_skill = old_operator
		qdel(console)
	qdel(user)
	qdel(mag)
	qdel(gun)
	qdel(laser)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Checks passed.")
	return TRUE

// A disposable flight deck keeps live rounds and docking tests off the crew's ships.
/obj/overmap/visitable/ship/landable/gunnery_test
	randomize_location = FALSE
	shuttle = "Gunnery test"
	status = SHIP_STATUS_OVERMAP
	var/solutions = 0

/obj/overmap/visitable/ship/landable/gunnery_test/find_z_levels()
	return

/obj/overmap/visitable/ship/landable/gunnery_test/populate_sector_objects()
	return

/obj/overmap/visitable/ship/landable/gunnery_test/gunnery_chance(gunnery, accuracy = 1)
	solutions++
	return 100

/datum/shuttle/autodock/gunnery_test
	defer_initialisation = TRUE
	shuttle_area = list()
	flags = 0

/obj/heavy_cannon_test_marker
	anchored = TRUE
	var/blast = 0

/obj/heavy_cannon_test_marker/ex_act(severity)
	blast = severity

/datum/ship_fire_lanes/gunnery_test/burst_lines(side, aimed, spread = FALSE)
	return ..(side, aimed, spread)

/datum/unit_test/overmap_test/ship_bursts
	name = "Ship bursts and docking"

/datum/unit_test/overmap_test/ship_bursts/start_test()
	var/turf/site = get_safe_turf()
	var/obj/overmap/visitable/ship/home = map_sectors["[site.z]"]
	var/level = GLOB.using_map.get_empty_zlevel()
	if(!istype(home) || !home.in_open_space() || map_sectors["[level]"])
		skip("No free flight level.")
		return TRUE
	var/turf/front = locate(22, 54, level)
	var/turf/back = locate(24, 54, level)
	for(var/turf/tile in list(front, back))
		if(!isspaceturf(tile))
			skip("No space at [tile.x],[tile.y],[level].")
			return TRUE
		for(var/atom/movable/occupant in tile)
			if(!istype(occupant, /atom/movable/lighting_overlay))
				skip("Firing range occupied by [occupant.type].")
				return TRUE
	var/list/errors = list()
	var/obj/overmap/visitable/ship/landable/gunnery_test/target = new(home.loc)
	target.map_z = list(level)
	map_sectors["[level]"] = target
	var/obj/shuttle_landmark/ship/mark = new(locate(50, 50, level), target.shuttle)
	target.landmark = mark
	var/datum/shuttle/autodock/gunnery_test/craft = new(target.shuttle, mark)
	var/datum/ship_fire_lanes/gunnery_test/profile = new
	profile.level = level
	profile.rows = list(front.y)
	profile.columns = list(60)
	profile.min_x = front.x
	profile.max_x = 60
	profile.min_y = front.y
	profile.max_y = 60
	for(var/side in GLOB.cardinal)
		var/vertical = side == NORTH || side == SOUTH
		var/center_lane = vertical ? 60 : front.y
		var/list/lanes = list()
		for(var/list/line in profile.burst_lines(side, TRUE, TRUE))
			var/turf/start = line[1]
			var/turf/end = line[2]
			var/lane = vertical ? start.x : start.y
			lanes |= lane
			if(abs(lane - center_lane) > 2 || get_dir(end, start) != side || start.z != level || end.z != level)
				errors += "spread off course on side [side], lane [lane]"
		if(length(lanes) != 5 || length(profile.burst_lines(side, TRUE, FALSE)) != 1)
			errors += "side [side] spread over [length(lanes)] lanes"
		for(var/list/line in profile.burst_lines(side, FALSE, TRUE))
			var/turf/start = line[1]
			if(vertical ? (start.x in profile.min_x to profile.max_x) : (start.y in profile.min_y to profile.max_y))
				errors += "miss crossed hull on side [side]"
	target.gunnery_lanes = list("[level]" = profile)
	target.incoming_fire = list()
	target.incoming_fire[weakref(home)] = list("side" = WEST, "until" = world.time + 1)
	var/obj/machinery/computer/ship/gunnery/console = new(site)
	console.linked = home
	var/obj/structure/ship_gun/bolts = new(site)
	var/obj/structure/ship_gun/las/laser = new(site)
	var/obj/structure/ship_gun/las/tau/plasma = new(site)
	console.id_tag = bolts.id_tag = laser.id_tag = plasma.id_tag = "test salvo"
	var/mob/living/carbon/human/first = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/second = new(site, SPECIES_HUMAN)
	front = front.ChangeTurf(/turf/simulated/wall/r_wall/hull)
	back = back.ChangeTurf(/turf/simulated/wall/r_wall/hull)
	var/obj/structure/ship_gun/probe = new(locate(18, 54, level))
	for(var/facing in GLOB.alldirs)
		probe.set_dir(facing)
		var/turf/end = probe.local_fire_end()
		if(get_dir(probe, end) != facing || get_dist(probe, end) != 3 || end.z != level)
			errors += "outgoing fire [facing] ended at [end.x],[end.y],[end.z]"
	probe.set_dir(EAST)
	probe.forceMove(locate(20, 54, level))
	if(probe.local_fire_end() != locate(21, 54, level))
		errors += "outgoing fire crossed the hull"
	qdel(probe)
	var/obj/item/projectile/bullet/rifle/heavy/round = new(site)
	front.bullet_act(round)
	var/loss = front.get_max_health() - front.get_current_health()
	if(loss < 15 || loss > 20)
		errors += "10mm damage [loss]"
	front.revive_health()
	qdel(round)
	var/obj/item/projectile/bullet/rifle/standard = new(site)
	front.bullet_act(standard)
	if(!front.health_damaged())
		errors += "8mm stopped by minimum [front.health_min_damage]"
	front.revive_health()
	qdel(standard)
	for(var/obj/structure/ship_gun/mount in list(bolts, laser, plasma))
		var/obj/item/projectile/sample = mount.take_shot(site)
		sample.wall_damage_multiplier = mount.wall_damage_multiplier
		front.bullet_act(sample)
		var/output = (front.get_max_health() - front.get_current_health()) * mount.burst_size
		if(output != (mount == bolts ? 780 : 520))
			errors += "[mount] hull damage per burst [output]"
		front.revive_health()
		mount.rounds++
		qdel(sample)
	// Leave exactly one longlas burst of hull for the breach test.
	front.mod_health(520 - front.get_max_health(), DAMAGE_BRUTE)
	if(!laser.fire(first, console, target) || laser.fire(second, console, target))
		errors += "first burst or duplicate trigger"
	profile.rows = list(60)
	if(!bolts.fire(first, console, target) || !plasma.fire(second, console, target))
		errors += "independent mounts blocked"
	if(!(locate(/obj/temp_visual/ship_fire) in site) || (locate(/obj/item/projectile) in site))
		errors += "expected only cosmetic fire at the mounts"
	sleep(45)
	if(locate(/obj/temp_visual/ship_fire) in site)
		errors += "outgoing fire persisted after the burst"
	if(laser.rounds != 70 || bolts.rounds != 85 || plasma.rounds != 75 || target.solutions != 3)
		errors += "loads [laser.rounds]/[bolts.rounds]/[plasma.rounds], [target.solutions] rolls"
	if(laser.firing || laser.fire(second, console, target))
		errors += "second operator bypassed cooldown"
	if(istype(front, /turf/simulated/wall))
		errors += "hull survived, [front.get_current_health()] HP"
	// Remove random girder cover before checking the next shot through the breach.
	for(var/obj/structure/girder/frame in front)
		qdel(frame)
	var/hp = back.get_current_health()
	laser.fire_round(first, locate(8, 54, level), locate(world.maxx - 8, 54, level))
	sleep(4)
	if(back.get_current_health() >= hp)
		errors += "no impact behind breach"
	var/obj/structure/ship_gun/heavy_cannon/cannon = new(site)
	cannon.id_tag = console.id_tag
	if(cannon.ammunition() != 5 || cannon.burst_size != 1 || round(home.gunnery_chance(home.last_pilot_skill, cannon.accuracy_multiplier), 1) != 78)
		errors += "Heavy Cannon load [cannon.rounds], burst [cannon.burst_size], multiplier [cannon.accuracy_multiplier]"
	for(var/deck in home.map_z)
		if(deck != site.z)
			cannon.forceMove(locate(site.x, site.y, deck))
			if(console.connected(cannon))
				errors += "connected to deck [deck] from [site.z]"
			cannon.forceMove(site)
			break
	profile.rows = list(54)
	target.incoming_fire[weakref(home)] = list("side" = WEST, "until" = world.time + 30 SECONDS)
	console.set_stat(MACHINE_STAT_NOPOWER, TRUE)
	if(cannon.fire(first, console, target))
		errors += "unpowered Heavy Cannon fired"
	console.set_stat(MACHINE_STAT_NOPOWER, FALSE)
	var/obj/heavy_cannon_test_marker/center = new(locate(25, 54, level))
	var/obj/heavy_cannon_test_marker/corner = new(locate(26, 55, level))
	var/obj/heavy_cannon_test_marker/outside = new(locate(27, 54, level))
	hp = back.get_current_health()
	if(!cannon.fire(first, console, target) || cannon.fire(second, console, target) || cannon.rounds != 4 || cannon.next_shot != world.time + 5 MINUTES)
		errors += "Heavy Cannon load [cannon.rounds], delay [cannon.next_shot - world.time]"
	if((locate(/obj/temp_visual/ship_fire) in site) || (locate(/obj/item/projectile) in site))
		errors += "local Heavy Cannon fire"
	sleep(25)
	if(istype(back, /turf/simulated/wall) && back.get_current_health() >= hp)
		errors += "no Heavy Cannon blast on target"
	if(center.blast != EX_ACT_HEAVY || corner.blast != EX_ACT_LIGHT || outside.blast)
		errors += "post-wall blast center [center.blast], corner [corner.blast], outside [outside.blast]"
	qdel(center)
	qdel(corner)
	qdel(outside)
	var/obj/item/fluff_items/artyshell/decor = new(site)
	first.put_in_active_hand(decor)
	cannon.use_tool(decor, first)
	if(QDELETED(decor) || decor.loc != first || cannon.rounds != 4)
		errors += "decorative shell consumed"
	qdel(decor)
	var/obj/item/heavy_cannon_shell/shell = new(site)
	if(!first.put_in_active_hand(shell) || shell.w_class != ITEM_SIZE_LARGE || shell.tf_scale_x != 0.875 || shell.tf_scale_y != 0.875)
		errors += "shell pickup or scale [shell.tf_scale_x],[shell.tf_scale_y]"
	cannon.use_tool(shell, first)
	if(!QDELETED(shell) || cannon.rounds != 5 || cannon.fire(first, console, target))
		errors += "Heavy Cannon reload [cannon.rounds] or cooldown bypass"
	qdel(cannon)
	target.incoming_fire[weakref(home)] = list("side" = NORTH, "until" = world.time + 30 SECONDS)
	bolts.next_shot = 0
	if(!bolts.fire(first, console, target))
		errors += "could not start range test"
	target.forceMove(locate(home.x + (home.x > 6 ? -3 : 3), home.y, home.z))
	sleep(5)
	target.forceMove(home.loc)
	sleep(5)
	if(bolts.rounds != 84 || bolts.firing)
		errors += "burst resumed at [bolts.rounds]"
	plasma.next_shot = 0
	if(!plasma.fire(first, console, target))
		errors += "could not start docking test"
	craft.moving_status = SHUTTLE_INTRANSIT
	sleep(8)
	if(plasma.rounds != 74 || plasma.firing || home.in_combat_range(target))
		errors += "transfer with [plasma.rounds] charges"
	craft.moving_status = SHUTTLE_WARMUP
	var/obj/machinery/ion_engine/engine = new(site)
	var/obj/machinery/ion_engine/spare = new(site)
	target.engines = list(engine.controller)
	var/obj/machinery/computer/ship/engines/control = new(site)
	control.linked = target
	engine.thrust_limit = spare.thrust_limit = 0.5
	control.OnTopic(first, list("engine" = "\ref[spare.controller]", "limit" = "0.1"))
	control.OnTopic(first, list("engine" = "\ref[engine.controller]", "limit" = "0.1"))
	if(spare.thrust_limit != 0.5 || abs(engine.thrust_limit - 0.6) > 0.001)
		errors += "engine limits [engine.thrust_limit] own, [spare.thrust_limit] foreign"
	qdel(control)
	target.engines += spare.controller
	engine.on = FALSE
	if(engine.burn() || engine.get_thrust())
		errors += "offline ion thrust"
	engine.on = TRUE
	engine.set_stat(MACHINE_STAT_NOPOWER, TRUE)
	if(engine.burn() || engine.get_thrust() || engine.controller.can_burn())
		errors += "unpowered ion thrust"
	engine.set_stat(MACHINE_STAT_NOPOWER, FALSE)
	if(engine.get_thrust() <= 0)
		errors += "no powered ion thrust"
	if(!target.begin_interdiction(first) || target.interdiction_cooldown() != 15 || target.begin_interdiction(second))
		errors += "shared retry [target.interdiction_cooldown()]"
	target.next_interdiction = world.time
	if(!target.begin_interdiction(second))
		errors += "expired retry blocked"
	target.speed = list(0.01, -0.01)
	target.interdict()
	if(!target.is_still() || engine.on || craft.is_launching() || target.restart_seconds() != 60 || !mark.cannot_depart(craft) || mark.docking_locked_until != world.time + 2 MINUTES)
		errors += "interdiction speed [target.get_speed()], launch [craft.is_launching()], restart [target.restart_seconds()]"
	var/list/running = target.engines.Copy()
	qdel(spare)
	target.restart_engines(running)
	if(!engine.on || !mark.cannot_depart(craft) || !home.in_combat_range(target))
		errors += "restart or docking after engine loss"
	mark.docking_locked_until = world.time
	if(mark.cannot_depart(craft))
		errors += "docking still locked"
	qdel(target)
	map_sectors -= "[level]"
	SSshuttle.registered_shuttle_landmarks -= mark.landmark_tag
	qdel(mark)
	qdel(craft)
	qdel(engine)
	qdel(console)
	qdel(first)
	qdel(second)
	qdel(bolts)
	qdel(laser)
	qdel(plasma)
	for(var/turf/T in list(front, back))
		for(var/obj/debris in T)
			if(isitem(debris) || istype(debris, /obj/structure/girder) || istype(debris, /obj/decal))
				qdel(debris)
		T.ChangeTurf(/turf/space)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Checks passed.")
	return TRUE

/datum/unit_test/overmap_test/pdf_kit
	name = "Deserter kits and away contraband"

/datum/unit_test/overmap_test/pdf_kit/start_test()
	if(GLOB.using_map.path != "torch")
		skip("Dauntless only.")
		return TRUE
	var/list/errors = list()
	var/list/weapons = list("Rifleman" = /obj/item/gun/energy/lasgun/kantrael, "Medic" = /obj/item/gun/projectile/automatic/assault_rifle, "Heavy" = /obj/item/gun/projectile/automatic/autogun/stubber, "Captain" = /obj/item/gun/energy/lasgun/laspistol/hellpistol)
	for(var/path in list(/datum/job/submap/pdf, /datum/job/submap/imperial/deserter))
		var/datum/job/submap/job = new path
		for(var/kit in weapons)
			for(var/roll in list(50, 51))
				var/mob/living/carbon/human/H = new(get_safe_turf(), SPECIES_HUMAN)
				H.skillset.obtain_from_job(job)
				if(roll == 51)
					H.skillset.skill_list[SKILL_MEDICAL] = SKILL_MASTER
				var/singleton/hierarchy/outfit/gear = job.get_outfit(H)
				gear.equip(H, job.title, null, OUTFIT_ADJUSTMENT_SKIP_ID_PDA)
				job.issue_pdf_kit(H, kit, roll)
				var/context = "[path] [kit] [roll]"
				if(!istype(H.back, /obj/item/storage/backpack/satchel/warfare/heavy) || !istype(H.l_hand, /obj/item/storage/backpack/satchel/deserter) || !H.r_store || !H.l_store)
					errors += "[context] storage [H.back], [H.l_hand], [H.r_store], [H.l_store]"
				if(!istype(H.r_hand, weapons[kit]) && !istype(H.belt, weapons[kit]))
					errors += "[context] weapon [H.r_hand], [H.belt]"
				var/combat_kit = kit == "Heavy" || kit == "Rifleman"
				var/charges = 0
				for(var/obj/item/grenade/frag/high_yield/krak/detpack/D in H.GetAllContents())
					charges++
				if(charges != (combat_kit && roll <= 50))
					errors += "[context] [charges] detpacks"
				if(H.GetTraitLevel(/singleton/trait/general/steady) != (kit == "Heavy" ? TRAIT_LEVEL_MODERATE : TRAIT_LEVEL_MINOR))
					errors += "[context] steady"
				if(kit == "Medic" && (H.get_skill_value(SKILL_MEDICAL) < (roll == 51 ? SKILL_MASTER : SKILL_EXPERIENCED) || H.get_skill_value(SKILL_ANATOMY) < SKILL_TRAINED))
					errors += "[context] medical ranks"
				if(kit == "Captain" && (H.get_skill_value(SKILL_WILLPOWER) < SKILL_EXPERIENCED || H.get_skill_value(SKILL_PILOT) < SKILL_TRAINED))
					errors += "[context] captain ranks"
				qdel(H)
		for(var/chance in list(5, 10))
			for(var/roll in list(5, 6, 5 + chance, 6 + chance))
				var/mob/living/carbon/human/H = new(get_safe_turf(), SPECIES_HUMAN)
				H.equip_to_slot_or_del(new /obj/item/storage/backpack(H), slot_back)
				job.issue_away_contraband(H, chance, roll)
				var/obj/item/card/id/syndicate/card = locate() in H.back
				if(!!H.get_dice() != (roll <= 5) || !!card != (roll > 5 && roll <= 5 + chance))
					errors += "[path] agent chance [chance] roll [roll]"
				qdel(H)
		qdel(job)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Matched.")
	return TRUE

/datum/unit_test/overmap_test/orbital_pods
	name = "Gunnery pod inventory and manifest"

/datum/unit_test/overmap_test/orbital_pods/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/obj/machinery/computer/ship/gunnery/console = new(site)
	if(length(console.pod_loads) || site.pod_landing_site())
		errors += "New console loaded or ship deck accepted."
	console.load_pod(/obj/item/pod_chip)
	console.load_pod(/obj/item/pod_chip, 200)
	var/list/loads = console.pod_loads[/obj/item/pod_chip]
	if(length(loads) != 2 || !isnull(loads[1]) || loads[2] != 200)
		errors += "mixed pod inventory [json_encode(loads)]"
	var/datum/trader/ship/ammoshop3/vendor = new
	vendor.tick()
	var/index = vendor.trading_items.Find(/obj/item/pod_chip/munitions)
	var/obj/structure/closet/crate/warhammer/munitions_pod/pod = new(site)
	var/list/expected = munitions_pod_manifest()
	pod.allocate_cargo(1000)
	var/resale = 0
	var/value = 0
	for(var/obj/item/I in pod)
		expected[I.type]--
		value += munitions_unit_cost(I.type)
		resale += I.vendor_value
	if(resale <= 0 || resale > 1000)
		errors += "supply pod resale [resale]"
	for(var/path in expected)
		if(expected[path])
			errors += "[path] count off by [expected[path]]"
	var/obj/item/storage/box/autoinjectors/field/kit = locate() in pod
	if(!kit || length(kit.contents) != 7)
		errors += "Incomplete injector kit."
	else
		for(var/obj/item/reagent_containers/hypospray/autoinjector/injector in kit)
			for(var/chemical in injector.starts_with)
				if(injector.reagents.get_reagent_amount(chemical) != injector.starts_with[chemical])
					errors += "[injector.type] missing [chemical]"
	if(!index || value != 4599 || vendor.get_item_value(index, SKILL_UNSKILLED) != scrip_round(value * 1.1) || vendor.get_item_value(index, SKILL_MASTER) != scrip_round(value * 1.1))
		errors += "Munitions quote for [value] of cargo."
	for(var/obj/item/pod_chip/chip as anything in typesof(/obj/item/pod_chip))
		if(!(chip in vendor.trading_items))
			errors += "Missing stock [chip]"
		var/gun_type = initial(chip.gun_type)
		if(!gun_type)
			continue
		var/obj/item/gun/gun = new gun_type(site)
		var/datum/sentry_pattern/profile = gun.sentry_pattern()
		if(!profile || profile.turn_delay <= 0)
			errors += "No traverse profile for [gun_type]"
		qdel(gun)
	qdel(vendor)
	qdel(pod)
	qdel(console)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Manifest and prices matched.")
	return TRUE

/datum/unit_test/overmap_test/landing_regions
	name = "Landing regions connect through both planetary surfaces"

/datum/unit_test/overmap_test/landing_regions/start_test()
	var/obj/overmap/visitable/sector/exoplanet/planet = locate() in world
	if(!planet || !length(planet.map_z) || planet.demeter_surface || planet.dauntless_surface)
		skip("No unoccupied planet.")
		return TRUE
	if(length(planet.map_z) != 2 || planet.maxx != 250 || planet.maxy != 250)
		fail("Expected two 250x250 surfaces, got [english_list(planet.map_z)] at [planet.maxx]x[planet.maxy].")
		return TRUE
	var/west = planet.map_z[1]
	var/east = planet.map_z[2]
	var/list/errors = list()
	if(west == east || HasAbove(west) || HasBelow(east) || planet_for_level(west) != planet || planet_for_level(east) != planet)
		errors += "Invalid surface levels [west] and [east]."
	if(planet.edge_level(west, WEST) != east || planet.edge_level(east, EAST) != west || planet.edge_level(west, NORTH) != west || planet.edge_level(east, SOUTH) != east)
		errors += "Unoccupied planet lost its wrap."
	if(!(east in GLOB.using_map.local_vox_levels(west)) || !(west in GLOB.using_map.local_vox_levels(east)))
		errors += "The two surfaces do not share Vox."
	// Test the routes without allocating any new levels.
	planet.demeter_surface = -1
	if(planet.edge_level(east, EAST) != -1 || planet.edge_level(-1, WEST) != east || planet.edge_level(-1, EAST) || planet.edge_level(west, WEST))
		errors += "Invalid Demeter connection to [east]."
	planet.dauntless_surface = -2
	var/last_row = planet.dauntless_size - TRANSITIONEDGE - 1
	if(planet.edge_level(west, WEST, last_row) != -2 || planet.edge_level(west, WEST, last_row + 1) || planet.edge_level(-2, EAST) != west || planet.edge_level(-2, WEST))
		errors += "Invalid Dauntless connection to [west]."
	if(planet.edge_level(west, EAST) != east || planet.edge_level(east, WEST) != west || planet.edge_level(east, EAST) != -1)
		errors += "Landing broke a surface crossing."
	planet.demeter_surface = null
	if(planet.edge_level(west, WEST) != -2 || planet.edge_level(east, EAST))
		errors += "Invalid routes with only the Dauntless."
	planet.dauntless_surface = null
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Connected.")
	return TRUE

/datum/unit_test/overmap_test/court_dresses
	name = "Court dress trade and command lockers"

/datum/unit_test/overmap_test/court_dresses/start_test()
	if(GLOB.using_map.path != "torch")
		skip("Dauntless only.")
		return TRUE
	var/list/errors = list()
	var/datum/trader/ship/clothingshop/outfitter/shop = new
	var/list/dresses = list(
		/obj/item/clothing/under/dress/dress_fire,
		/obj/item/clothing/under/dress/dress_green,
		/obj/item/clothing/under/dress/dress_orange,
		/obj/item/clothing/under/dress/dress_pink,
		/obj/item/clothing/under/dress/dress_purple,
		/obj/item/clothing/under/dress/dress_saloon,
		/obj/item/clothing/under/dress/dress_yellow,
		/obj/item/clothing/under/sundress,
		/obj/item/clothing/under/sundress_white,
		/obj/item/clothing/under/wedding/bride_blue,
		/obj/item/clothing/under/wedding/bride_orange,
		/obj/item/clothing/under/wedding/bride_red,
		/obj/item/clothing/under/wedding/bride_white
	)
	for(var/path in dresses)
		var/obj/item/clothing/under/dress = new path(get_safe_turf())
		var/price = merchant_retail_price(path)
		var/offer = shop.get_buy_price(dress)
		if(!(path in shop.possible_trading_items) || !price || offer <= 0 || offer >= price)
			errors += "[path] stock, retail [price] or offer [offer]"
		qdel(dress)
	var/list/rotating_rings = list(/obj/item/clothing/ring/lord, /obj/item/clothing/ring/heir, /obj/item/clothing/ring/count,
		/obj/item/clothing/ring/serpent, /obj/item/clothing/ring/green)
	var/list/regular_rings = list(/obj/item/clothing/ring/seal/signet, /obj/item/clothing/ring/engagement,
		/obj/item/clothing/ring/holy, /obj/item/clothing/ring/merchant)
	shop.tick()
	for(var/path in rotating_rings + regular_rings)
		var/obj/item/clothing/ring/R = new path(get_safe_turf())
		var/list/stock_list = (path in regular_rings) ? shop.standing_stock : shop.possible_trading_items
		if(!(path in stock_list) || !merchant_retail_price(path) || R.GetIdCard() || !(R.icon_state in icon_states(R.icon)))
			errors += "[path] stock, price, ID or sprite"
		qdel(R)
	if(length(regular_rings - shop.trading_items))
		errors += "missing rings after stock rotation"
	var/expected = 42 + length(dresses) + length(rotating_rings)
	if(length(shop.possible_trading_items) != expected)
		errors += "outfitter catalogue [length(shop.possible_trading_items)] of [expected]"
	var/list/issued = list()
	for(var/locker_type in list(/obj/structure/closet/secure_closet/CO, /obj/structure/closet/secure_closet/XO, /obj/structure/closet/secure_closet/liaison, /obj/structure/closet/secure_closet/household))
		var/obj/structure/closet/locker = new locker_type(get_safe_turf())
		var/list/contents = locker.WillContain()
		var/list/coats = contents & list(/obj/item/clothing/suit/armor/grim/noble/tailcoat, /obj/item/clothing/suit/armor/grim/noble/tailcoat/black)
		if(length(coats) != 1 || !(/obj/item/clothing/under/voidofficer in contents))
			errors += "[locker_type] formal outfit"
		var/list/stock = contents & dresses
		if(length(stock) != 1 || length(issued & stock))
			errors += "[locker_type] dress selection [english_list(stock)]"
		issued |= stock
		qdel(locker)
	qdel(shop)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Matched.")
	return TRUE

/datum/unit_test/overmap_test/surface_weather
	name = "Surface weather and thermal discomfort"

/datum/unit_test/overmap_test/surface_weather/start_test()
	var/list/errors = list()
	for(var/key in map_sectors)
		var/obj/overmap/visitable/sector/exoplanet/P = map_sectors[key]
		if(!istype(P) || key != "[P.map_z[1]]")
			continue
		var/datum/gas_mixture/air = P.atmosphere
		if(!air || air.return_pressure() < WARNING_LOW_PRESSURE || air.get_gas(GAS_OXYGEN) < MOLES_O2STANDARD * 0.99 || length(air.gas) != 2 || !air.get_gas(GAS_NITROGEN))
			errors += "[P.type] air [air?.return_pressure()] kPa, gases [json_encode(air?.gas)]."
	var/datum/surface_weather/heatwave/heat = new
	var/start = heat.starts_at
	heat.update(start - 1)
	if(heat.strength)
		errors += "Heat before onset."
	heat.update(start + 30 SECONDS)
	if(heat.strength != 0.5)
		errors += "Heat ramp [heat.strength] at 30s."
	heat.update(start + 90 SECONDS)
	if(heat.strength != 1)
		errors += "Peak heat [heat.strength]."
	heat.update(start + 135 SECONDS)
	if(heat.strength != 0.5)
		errors += "Heat recovery [heat.strength]."
	heat.update(start + 150 SECONDS)
	if(heat.strength || heat.starts_at <= start + 150 SECONDS)
		errors += "Heat did not clear or reschedule."

	var/mob/living/carbon/human/H = new(get_safe_turf(), SPECIES_HUMAN)
	var/datum/surface_weather/sandstorm/sand = new
	var/datum/surface_weather/blizzard/snow = new
	var/vigor = H.get_attribute(SKILL_VIGOR)
	var/dexterity = H.get_attribute(SKILL_DEXTERITY)
	var/guns = H.get_attribute(SKILL_GUNS)
	H.weather_offset = 0
	H.update_weather_comfort(sand, T0C + 44)
	if(H.get_attribute(SKILL_VIGOR) != vigor - 1 || H.get_attribute(SKILL_GUNS) != guns)
		errors += "Unexpected desert modifiers."
	var/obj/item/clothing/suit/armor/grim/vest = new(H.loc)
	H.equip_to_slot_if_possible(vest, slot_wear_suit)
	sand.update(sand.starts_at + 1 MINUTE)
	H.update_weather_comfort(sand, T0C + 44)
	if(H.get_attribute(SKILL_VIGOR) != vigor - 2 || H.get_attribute(SKILL_GUNS) != guns - 2)
		errors += "Armoured sandstorm Vigor [H.get_attribute(SKILL_VIGOR)] and Guns [H.get_attribute(SKILL_GUNS)]."
	H.unEquip(vest)
	qdel(vest)
	H.update_weather_comfort(snow, T0C - 20)
	if(H.get_attribute(SKILL_DEXTERITY) != dexterity - 1 || H.get_attribute(SKILL_VIGOR) != vigor || H.get_attribute(SKILL_GUNS) != guns)
		errors += "Cold did not replace heat and dust."
	H.update_surface_exposure()
	if(H.attribute_modifiers?["surface_weather"] || !isnull(H.weather_offset))
		errors += "Exposure persisted in shelter."
	var/datum/surface_weather/clear/clear = new
	clear.update(clear.starts_at + 90 SECONDS)
	if(clear.strength || clear.temperature_offset(T20C, 6, 0) != -6 || clear.temperature_offset(T20C, 6, 1))
		errors += "Unexpected clear weather or night cooling."
	var/datum/surface_weather/corrosive/acid = new
	var/start_burn = H.getFireLoss()
	for(var/sec = 0 to 149)
		var/now = acid.starts_at + sec SECONDS
		acid.update(now)
		H.apply_weather_effect(acid, now)
		if(sec == 59 && H.getFireLoss() != start_burn)
			errors += "Rain hurt before its peak."
	var/rain_burn = H.getFireLoss() - start_burn
	if(rain_burn <= 0 || rain_burn > 3)
		errors += "Full rain exposure caused [rain_burn] burns."
	var/datum/surface_weather/chemical_fog/fumes = new
	fumes.update(fumes.starts_at + 1 MINUTE)
	H.next_weather_effect = 0
	var/obj/item/clothing/mask/gas/filter = new(H.loc)
	H.equip_to_slot_if_possible(filter, slot_wear_mask, TRYEQUIP_INSTANT)
	H.apply_weather_effect(fumes, world.time)
	if(!H.wear_mask || H.next_weather_effect)
		errors += "Gas mask failed to filter fumes."
	H.unEquip(filter)
	qdel(filter)
	H.apply_weather_effect(fumes, world.time)
	if(!H.next_weather_effect)
		errors += "Unmasked human unaffected by fumes."
	qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Weather cleared.")
	return TRUE
