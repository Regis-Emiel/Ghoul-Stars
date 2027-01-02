/datum/game_mode/tzeentch
	name = "Tzeentch Cabal"
	config_tag = MODE_TZEENTCH
	round_description = "Four disciples elect a Sorcerer to lead them against the Dauntless."
	extended_round_description = "The cabal starts aboard Relic Station with the Augur."
	round_plan_enabled = TRUE
	round_plan_family = "chaos"
	required_players = 17
	playable_budget_cost = 6
	optional_playable_sites = list()
	addantag_allowed = FALSE
	end_on_antag_death = FALSE

/datum/game_mode/tzeentch/New()
	..()
	name = initial(name)

/datum/game_mode/tzeentch/shall_process_autoantag()
	return FALSE

/datum/game_mode/tzeentch/check_startable(list/lobby_players, expected_population, ignore_population = FALSE)
	. = ..()
	if(.)
		return
	var/ready = 0
	var/assigned = 0
	for(var/mob/new_player/player in lobby_players)
		if(!player.ready || !player.client || !player.mind || !player.client.wishes_to_be_role(MODE_TZEENTCH))
			continue
		if(istype(player.mind.assigned_job, /datum/job/submap/tzeentch))
			assigned++
		if(!player.mind.assigned_role || istype(player.mind.assigned_job, /datum/job/submap/tzeentch))
			ready++
	if(ready < 4 || (assigned && assigned < 4))
		return "Four ready Tzeentch volunteers are required."

/datum/game_mode/tzeentch/pre_setup()
	// Relic Station remains an ordinary dungeon outside this mode.
	for(var/datum/submap/site as anything in SSmapping.submaps)
		if(istype(site.archetype, /singleton/submap_archetype/tzeentch))
			SSticker.playable_submaps |= site
			return ..()
	return "Missing Relic Station cabal spawnpoints."

/obj/submap_landmark/joinable_submap/tzeentch
	name = "Relic Station"
	archetype = /singleton/submap_archetype/tzeentch

/obj/submap_landmark/spawnpoint/tzeentch_sorcerer
	name = "Tzeentch Disciple"

/obj/submap_landmark/spawnpoint/tzeentch_disciple
	name = "Tzeentch Disciple"

/singleton/submap_archetype/tzeentch
	descriptor = "cabal"
	whitelisted_species = list(SPECIES_HUMAN, SPECIES_SPACER)
	blacklisted_species = list()
	crew_jobs = list(/datum/job/submap/tzeentch)

/singleton/submap_archetype/tzeentch/draft_crew(datum/submap/site, list/lobby)
	var/datum/job/submap/tzeentch/disciple = site.jobs["Tzeentch Disciple"]
	if(!disciple || length(disciple.spawnpoints) < disciple.total_positions)
		return FALSE
	var/list/volunteers = list()
	for(var/mob/new_player/player in lobby)
		if(!player.ready || !player.client || !player.mind || player.mind.assigned_role || player.mind.special_role)
			continue
		if(!player.client.wishes_to_be_role(MODE_TZEENTCH) || jobban_isbanned(player, "Offstation Roles") || !GLOB.tzeentch_cult.can_become_antag(player.mind, TRUE))
			continue
		var/datum/species/species = all_species[player.client.prefs.species]
		if(!species || !player.check_species_allowed(species, FALSE) || !disciple.can_draft(player, species))
			continue
		volunteers += player.mind
	return assign_cabal(disciple, volunteers)

/singleton/submap_archetype/tzeentch/proc/assign_cabal(datum/job/submap/tzeentch/disciple, list/volunteers)
	if(length(volunteers) < disciple.total_positions)
		return FALSE
	disciple.school_pool = GLOB.imperial_disciplines.Copy()
	for(var/i = 1 to disciple.total_positions)
		var/datum/mind/student = pick_n_take(volunteers)
		student.assigned_job = disciple
		student.assigned_role = disciple.title
	return TRUE

/datum/job/submap/tzeentch
	title = "Tzeentch Disciple"
	supervisors = null
	info = "The cabal must elect a Sorcerer. Bring back relics for the circle. The Dauntless must fall."
	drafted_only = TRUE
	total_positions = 4
	whitelisted_species = null
	blacklisted_species = null
	outfit_type = /singleton/hierarchy/outfit/tzeentch
	attribute_points = 20
	combat_points = 12
	skill_points = 16
	min_skill = list(
		SKILL_WILLPOWER = SKILL_EXPERIENCED,
		SKILL_PILOT = SKILL_TRAINED,
		SKILL_GUNS = SKILL_TRAINED,
		SKILL_MEDICAL = SKILL_TRAINED
	)
	var/list/school_pool
	var/list/ballots
	var/list/prompting = list()
	var/elected = FALSE
	var/starting_grade = PSI_RANK_IOTA
	var/starting_disciplines = 1
	var/starting_favour = 15

/datum/job/submap/tzeentch/sorcerer
	title = "Tzeentch Sorcerer"
	supervisors = null
	info = "Three disciples await your orders. Teach them, seek out relics and recruit allies. When you have the strength, destroy the Dauntless."
	total_positions = 1
	outfit_type = /singleton/hierarchy/outfit/tzeentch/sorcerer
	attribute_points = 20
	combat_points = 8
	skill_points = 16
	min_skill = list(
		SKILL_WILLPOWER = SKILL_MASTER,
		SKILL_COMPUTER = SKILL_EXPERIENCED,
		SKILL_FORENSICS = SKILL_EXPERIENCED,
		SKILL_PILOT = SKILL_TRAINED,
		SKILL_VIGOR = SKILL_TRAINED
	)
	starting_grade = PSI_RANK_DELTA
	starting_disciplines = 2
	starting_favour = 40

/datum/job/submap/tzeentch/post_equip_rank(mob/living/carbon/human/H, alt_title)
	..()
	if(!GLOB.tzeentch_cult.add_antagonist_mind(H.mind, TRUE, title, null, TRUE))
		message_admins("Failed to induct [key_name(H)] as [title].")
		return
	H.RevokeTrait(/singleton/trait/general/blank, "birth")
	H.grant_starting_disciplines(starting_grade, starting_disciplines, school_pool)
	if(!GLOB.tzeentch_cult.grant_oath(H, starting_favour, starting_cultist = TRUE) || elected)
		return
	if(ballots)
		H.verbs |= /mob/living/carbon/human/proc/vote_for_sorcerer
		prompt_vote(H.mind)
	else
		to_chat(H, SPAN_DANGER(FONT_HUGE("<b>You must vote for the Disciple who will lead your cabal. Voting begins in 30 seconds.</b>")))

/datum/game_mode/tzeentch/post_setup()
	for(var/datum/submap/site in SSticker.playable_submaps)
		var/datum/job/submap/tzeentch/J = site.jobs["Tzeentch Disciple"]
		if(istype(J))
			addtimer(new Callback(J, TYPE_PROC_REF(/datum/job/submap/tzeentch, open_ballot)), 30 SECONDS)
	return ..()

/datum/job/submap/tzeentch/proc/cabal_members()
	var/list/members = list()
	for(var/datum/mind/M in GLOB.tzeentch_cult.current_antagonists)
		if(M.assigned_job != src || !M.chaos_oath?.starting_cultist || M.chaos_oath.patron != GLOB.tzeentch_cult)
			continue
		if(ishuman(M.current) && M.current.mind == M && M.current.stat != DEAD && M.current.client)
			members += M
	return members

/datum/job/submap/tzeentch/proc/open_ballot()
	if(elected || ballots)
		return
	ballots = list()
	for(var/datum/mind/M in cabal_members())
		M.current.verbs |= /mob/living/carbon/human/proc/vote_for_sorcerer
		prompt_vote(M)

/mob/living/carbon/human/proc/vote_for_sorcerer()
	set name = "Vote for Sorcerer"
	set category = "Chaos"
	var/datum/job/submap/tzeentch/J = mind?.assigned_job
	if(istype(J) && mind.current == src)
		J.prompt_vote(mind)

/datum/job/submap/tzeentch/proc/prompt_vote(datum/mind/voter)
	set waitfor = FALSE
	if(!ballots || ballots[voter] || (voter in prompting))
		return
	var/list/members = cabal_members()
	if(!(voter in members))
		return
	var/list/choices = list()
	for(var/datum/mind/M in members)
		choices["[length(choices) + 1]. [M.current.real_name][M == voter ? " (you)" : ""]"] = M
	var/mob/living/carbon/human/H = voter.current
	prompting += voter
	var/choice = input(H, "Who shall lead the cabal? Voting ends 30 seconds after the first vote.", "Elect a Sorcerer") as null|anything in choices
	prompting -= voter
	if(!choice || !ballots || voter.current != H)
		return
	members = cabal_members()
	var/datum/mind/candidate = choices[choice]
	if(!(voter in members) || !(candidate in members))
		to_chat(H, SPAN_WARNING("That vote is no longer valid. Use Vote for Sorcerer to vote again."))
		return
	ballots[voter] = candidate
	H.verbs -= /mob/living/carbon/human/proc/vote_for_sorcerer
	if(length(ballots) == 1)
		addtimer(new Callback(src, PROC_REF(finish_ballot)), 30 SECONDS)
	for(var/datum/mind/M in members)
		if(!ballots[M])
			return
	finish_ballot()

/datum/job/submap/tzeentch/proc/ballot_winner(list/members)
	var/list/results = list()
	var/list/leaders = list()
	var/highest = 0
	for(var/datum/mind/voter in members)
		var/datum/mind/choice = ballots[voter]
		if(!(choice in members))
			continue
		results[choice]++
		if(results[choice] > highest)
			highest = results[choice]
			leaders = list(choice)
		else if(results[choice] == highest)
			leaders += choice
	if(length(leaders))
		return pick(leaders)

/datum/job/submap/tzeentch/proc/finish_ballot()
	if(!ballots || elected)
		return
	var/list/members = cabal_members()
	var/datum/mind/winner = ballot_winner(members)
	if(!winner)
		ballots.Cut()
		for(var/datum/mind/M in members)
			M.current.verbs |= /mob/living/carbon/human/proc/vote_for_sorcerer
			to_chat(M.current, SPAN_WARNING("No valid votes remain. Vote again under Chaos."))
		return
	ballots = null
	promote(winner)
	for(var/datum/mind/M in members)
		M.current.verbs -= /mob/living/carbon/human/proc/vote_for_sorcerer
		to_chat(M.current, SPAN_DANGER(FONT_HUGE("<b>[winner.current.real_name] has been elected Sorcerer of the cabal.</b>")))

/datum/job/submap/tzeentch/proc/promote(datum/mind/M)
	var/mob/living/carbon/human/H = M.current
	var/datum/chaos_oath/tzeentch/T = M.chaos_oath
	if(elected || M.assigned_job != src || !istype(H) || !istype(T) || !T.eligible(H) || H.stat == DEAD)
		return FALSE
	elected = TRUE
	var/datum/job/submap/tzeentch/sorcerer/leader = new(owner)
	leader.whitelisted_species = whitelisted_species
	leader.blacklisted_species = blacklisted_species
	current_positions--
	leader.current_positions = 1
	M.assigned_job = leader
	M.assigned_role = leader.title
	M.role_alt_title = leader.title
	M.special_role = leader.title
	H.job = leader.title
	M.tzeentch_sorcerer = TRUE
	// The first school now starts at Delta too, just as for a freshly equipped Sorcerer.
	for(var/id in H.psi.disciplines)
		if(id in GLOB.imperial_disciplines)
			H.psi.learning_grades[id] = max(H.psi.learning_grades[id], leader.starting_grade)
	H.grant_starting_disciplines(leader.starting_grade, leader.starting_disciplines - starting_disciplines, school_pool)
	M.tzeentch_original_grade = max(M.tzeentch_original_grade, leader.starting_grade)
	M.tzeentch_peak_grade = max(M.tzeentch_peak_grade, leader.starting_grade)
	T.favour = min(125, T.favour + leader.starting_favour - starting_favour)
	T.apply_favour(H)
	var/singleton/hierarchy/outfit/tzeentch/sorcerer/kit = GET_SINGLETON(leader.outfit_type)
	kit.equip_upgrades(H)
	// A Disciple's pending or spent points cannot carry over to the Sorcerer's profile.
	QDEL_NULL(H.skillset.spawn_picker)
	M.offered_spawn_skills = FALSE
	H.skillset.start_job_skill_selection(leader)
	to_chat(H, SPAN_NOTICE("[leader.info] Choose your skills again as Sorcerer."))
	return TRUE

/singleton/hierarchy/outfit/tzeentch
	name = "Tzeentch Disciple"
	uniform = /obj/item/clothing/under/rank/victorian/black
	shoes = /obj/item/clothing/shoes/jackboots
	back = /obj/item/storage/backpack/satchel/leather/black
	belt = /obj/item/gun/energy/lasgun/laspistol/militarum
	r_hand = /obj/item/material/twohanded/ritual_staff
	l_pocket = /obj/item/device/flashlight/lantern
	r_pocket = /obj/item/reagent_containers/glass/bottle/sacrificial
	backpack_contents = list(
		/obj/item/card/id/syndicate = 1,
		/obj/item/material/knife/ritual = 1,
		/obj/item/cell/device/high/laspack = 2,
		/obj/item/stack/medical/bruise_pack = 1
	)

/singleton/hierarchy/outfit/tzeentch/sorcerer
	name = "Tzeentch Sorcerer"
	shoes = /obj/item/clothing/shoes/jackboots/noble
	gloves = /obj/item/clothing/gloves/thick/leather
	belt = /obj/item/gun/energy/lasgun/laspistol/accatran
	r_hand = /obj/item/material/twohanded/ritual_staff/seer

/singleton/hierarchy/outfit/tzeentch/sorcerer/proc/equip_upgrades(mob/living/carbon/human/H)
	var/singleton/hierarchy/outfit/tzeentch/base = GET_SINGLETON(/singleton/hierarchy/outfit/tzeentch)
	// Keep anything the winner has picked up or put inside their old equipment.
	if(H.r_hand?.type == base.r_hand)
		H.drop_from_inventory(H.r_hand)
	if(H.belt?.type == base.belt)
		H.drop_from_inventory(H.belt)
	if(H.shoes?.type == base.shoes)
		H.drop_from_inventory(H.shoes)
	H.equip_to_slot_or_store_or_drop(new r_hand(H), slot_r_hand)
	H.equip_to_slot_or_store_or_drop(new belt(H), slot_belt)
	H.equip_to_slot_or_store_or_drop(new gloves(H), slot_gloves)
	H.equip_to_slot_or_store_or_drop(new shoes(H), slot_shoes)

/singleton/hierarchy/outfit/tzeentch/post_equip(mob/living/carbon/human/H)
	..()
	var/obj/item/reagent_containers/glass/bottle/sacrificial/flask = H.r_store
	if(istype(flask))
		flask.reagents.add_reagent(/datum/reagent/blood, 30, list("species" = SPECIES_HUMAN, "rite_fraction" = 1))
