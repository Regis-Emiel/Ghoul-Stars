/datum/game_mode/tzeentch
	name = "Tzeentch Cabal"
	config_tag = MODE_TZEENTCH
	round_description = "A sorcerer and three disciples seek the destruction of the Dauntless."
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
	name = "Tzeentch Sorcerer"

/obj/submap_landmark/spawnpoint/tzeentch_disciple
	name = "Tzeentch Disciple"

/singleton/submap_archetype/tzeentch
	descriptor = "cabal"
	whitelisted_species = list(SPECIES_HUMAN, SPECIES_SPACER)
	blacklisted_species = list()
	crew_jobs = list(/datum/job/submap/tzeentch/sorcerer, /datum/job/submap/tzeentch)

/singleton/submap_archetype/tzeentch/draft_crew(datum/submap/site, list/lobby)
	var/datum/job/submap/leader = site.jobs["Tzeentch Sorcerer"]
	var/datum/job/submap/disciple = site.jobs["Tzeentch Disciple"]
	if(!length(leader?.spawnpoints) || !disciple || length(disciple.spawnpoints) < disciple.total_positions)
		return FALSE
	var/list/volunteers = list()
	var/list/leaders = list()
	var/list/veterans = list()
	for(var/mob/new_player/player in lobby)
		if(!player.ready || !player.client || !player.mind || player.mind.assigned_role || player.mind.special_role)
			continue
		if(!player.client.wishes_to_be_role(MODE_TZEENTCH) || jobban_isbanned(player, "Offstation Roles") || !GLOB.tzeentch_cult.can_become_antag(player.mind, TRUE))
			continue
		var/datum/species/species = all_species[player.client.prefs.species]
		if(!species || !player.check_species_allowed(species, FALSE) || !disciple.can_draft(player, species))
			continue
		volunteers += player.mind
		if(leader.can_draft(player, species))
			leaders += player.mind
			if(player.client.prefs.living_playtime >= 5 HOURS)
				veterans += player.mind
	return assign_cabal(leader, disciple, volunteers, length(veterans) ? veterans : leaders)

/singleton/submap_archetype/tzeentch/proc/assign_cabal(datum/job/submap/tzeentch/leader, datum/job/submap/tzeentch/disciple, list/volunteers, list/leaders)
	if(!length(leaders) || length(volunteers) < disciple.total_positions + 1)
		return FALSE
	// Keep both of the Sorcerer's disciplines available for lessons.
	leader.school_pool = GLOB.imperial_disciplines.Copy()
	disciple.school_pool = leader.school_pool
	var/datum/mind/master = pick(leaders)
	volunteers -= master
	master.assigned_job = leader
	master.assigned_role = leader.title
	for(var/i = 1 to disciple.total_positions)
		var/datum/mind/student = pick_n_take(volunteers)
		student.assigned_job = disciple
		student.assigned_role = disciple.title
	return TRUE

/datum/job/submap/tzeentch
	title = "Tzeentch Disciple"
	supervisors = "the Sorcerer"
	info = "You serve the Sorcerer. Learn what you can from your master and bring back relics for the circle. The Dauntless must fall."
	drafted_only = TRUE
	total_positions = 3
	whitelisted_species = null
	blacklisted_species = null
	outfit_type = /singleton/hierarchy/outfit/tzeentch
	skill_points = 6
	min_skill = list(
		SKILL_WILLPOWER = SKILL_EXPERIENCED,
		SKILL_PILOT = SKILL_TRAINED,
		SKILL_GUNS = SKILL_TRAINED,
		SKILL_MEDICAL = SKILL_TRAINED
	)
	var/list/school_pool
	var/starting_grade = PSI_RANK_IOTA
	var/starting_disciplines = 1
	var/starting_favour = 15

/datum/job/submap/tzeentch/sorcerer
	title = "Tzeentch Sorcerer"
	supervisors = null
	info = "Three disciples await your orders. Teach them, seek out relics and recruit allies. When you have the strength, destroy the Dauntless."
	total_positions = 1
	outfit_type = /singleton/hierarchy/outfit/tzeentch/sorcerer
	skill_points = 5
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
	if(istype(src, /datum/job/submap/tzeentch/sorcerer))
		H.mind.tzeentch_sorcerer = TRUE
	H.RevokeTrait(/singleton/trait/general/blank, "birth")
	H.grant_starting_disciplines(starting_grade, starting_disciplines, school_pool)
	GLOB.tzeentch_cult.grant_oath(H, starting_favour, starting_cultist = TRUE)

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

/singleton/hierarchy/outfit/tzeentch/post_equip(mob/living/carbon/human/H)
	..()
	var/obj/item/reagent_containers/glass/bottle/sacrificial/flask = H.r_store
	if(istype(flask))
		flask.reagents.add_reagent(/datum/reagent/blood, 30, list("species" = SPECIES_HUMAN, "rite_fraction" = 1))
