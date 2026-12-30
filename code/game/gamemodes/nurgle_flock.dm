/datum/game_mode/nurgle
	name = "Nurgle Flock"
	config_tag = MODE_NURGLE
	round_description = "A group of cultists serves Nurgle in secret."
	extended_round_description = "The faithful must find one another and spread Grandfather's blessings."
	round_plan_enabled = TRUE
	round_plan_family = "chaos"
	required_players = 11
	playable_budget_cost = 2
	optional_playable_sites = list(/singleton/submap_archetype/playablecolony, /singleton/submap_archetype/colony_imperial)
	addantag_allowed = FALSE
	end_on_antag_death = FALSE
	var/waiting_for_flock = FALSE
	var/datum/submap/flock_colony
	var/flock_z

/datum/game_mode/nurgle/New()
	..()
	name = initial(name)

/datum/game_mode/nurgle/shall_process_autoantag()
	return FALSE

/datum/game_mode/nurgle/check_startable(list/lobby_players, expected_population, ignore_population = FALSE)
	. = ..()
	if(.)
		return
	for(var/mob/new_player/player in lobby_players)
		if(!player.ready || !player.client?.wishes_to_be_role(MODE_NURGLE) || !player.mind || player.mind.has_conversion_conflict())
			continue
		if(player.mind.assigned_job?.drafted_only || player.mind.assigned_role == "Machine Spirit")
			continue
		if(!jobban_isbanned(player, MODE_NURGLE) && GLOB.nurgle_cult.can_become_antag(player.mind))
			return FALSE
	return "No eligible Nurgle volunteers are ready."

/datum/game_mode/nurgle/proc/starting_favour(roll = rand(1, 100))
	switch(roll)
		if(1 to 40)
			return 0
		if(41 to 70)
			return 5
		if(71 to 85)
			return 10
		if(86 to 95)
			return 15
	return 20

/datum/game_mode/nurgle/post_setup()
	..()
	// Colonists choose their jobs after the round starts.
	for(var/datum/submap/site as anything in SSticker.playable_submaps)
		if(site.archetype.type in optional_playable_sites)
			addtimer(new Callback(src, PROC_REF(choose_flock)), 2 MINUTES)
			return
	choose_flock()

/datum/game_mode/nurgle/proc/eligible(mob/living/carbon/human/H)
	if(!istype(H) || !H.client?.wishes_to_be_role(MODE_NURGLE) || H.stat == DEAD || H.isSynthetic())
		return FALSE
	var/datum/mind/M = H.mind
	return M?.current == H && !M.chaos_oath && !M.has_conversion_conflict() && GLOB.nurgle_cult.can_become_antag(M)

/datum/game_mode/nurgle/proc/location_key(datum/job/job, level)
	if(!level || !job)
		return
	var/datum/job/submap/J = job
	if(istype(J))
		var/datum/submap/site = J.owner
		if(site?.associated_z == level && (site.archetype.type in optional_playable_sites) && (site in SSticker.playable_submaps))
			return site
	else if(isStationLevel(level) && (job.type in GLOB.using_map.allowed_jobs))
		return "deck [level]"

/datum/game_mode/nurgle/proc/choose_group(list/groups)
	var/list/decks = list()
	var/list/colonies = list()
	var/list/singles = list()
	for(var/key in groups)
		if(length(groups[key]) < 2)
			singles += key
		else if(istype(key, /datum/submap))
			colonies += key
		else
			decks += key
	if(length(decks) && length(colonies))
		return prob(50) ? pick(decks) : pick(colonies)
	if(length(colonies))
		return pick(colonies)
	if(length(decks))
		return pick(decks)
	if(length(singles))
		return pick(singles)

/datum/game_mode/nurgle/proc/choose_flock()
	if(SSticker.mode != src || flock_z)
		return
	var/list/groups = list()
	for(var/mob/living/carbon/human/H in GLOB.player_list)
		if(!eligible(H))
			continue
		var/turf/T = get_turf(H)
		var/key = location_key(H.mind.assigned_job, T?.z)
		if(key)
			LAZYADD(groups[key], H)
	var/location = choose_group(groups)
	if(location)
		for(var/mob/living/carbon/human/H in groups[location])
			enrol(H, location)
	waiting_for_flock = !flock_z
	if(!flock_z)
		message_admins("No eligible Nurgle volunteers have spawned. Waiting for an eligible arrival.")

/datum/game_mode/nurgle/proc/enrol(mob/living/carbon/human/H, location)
	if(!location || !eligible(H))
		return FALSE
	var/turf/T = get_turf(H)
	if(location_key(H.mind.assigned_job, T?.z) != location || (flock_z && T.z != flock_z))
		return FALSE
	var/favour = starting_favour()
	if(!GLOB.nurgle_cult.induct(H, favour, "You serve Grandfather Nurgle. Your favour is [favour].", starting_cultist = TRUE))
		return FALSE
	flock_z = T.z
	if(istype(location, /datum/submap))
		flock_colony = location
	return TRUE

/datum/game_mode/nurgle/handle_latejoin(mob/living/carbon/human/character)
	if(waiting_for_flock && eligible(character))
		choose_flock()

/datum/game_mode/nurgle/handle_offsite_latejoin(mob/living/carbon/human/character)
	if(flock_colony)
		enrol(character, flock_colony)
	else if(waiting_for_flock && eligible(character))
		choose_flock()
