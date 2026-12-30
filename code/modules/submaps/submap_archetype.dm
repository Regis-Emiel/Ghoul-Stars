/singleton/submap_archetype
	/// Explicit delays override the optional away-site rule, including zero for colonies.
	var/latejoin_delay
	var/map
	var/descriptor = "generic ship archetype"
	var/list/whitelisted_species = UNRESTRICTED_SPECIES
	var/list/blacklisted_species = RESTRICTED_SPECIES
	var/call_webhook
	var/list/crew_jobs = list()
	/// Fixed roster size. Reserve guaranteed positions before rolling single-slot jobs.
	var/slot_budget
	var/colony_population_bonus = FALSE

/singleton/submap_archetype/proc/roster_cost(list/local_jobs)
	var/slots = 0
	var/guaranteed = 0
	var/list/roster = local_jobs || crew_jobs
	for(var/key in roster)
		var/datum/job/submap/J = local_jobs ? local_jobs[key] : key
		var/positions = local_jobs ? J.total_positions : initial(J.total_positions)
		if(positions < 0 || (local_jobs && positions && !length(J.spawnpoints)))
			return 0
		if(isnull(slot_budget))
			slots += positions
			continue
		var/chance = local_jobs ? J.spawn_chance : initial(J.spawn_chance)
		var/drafted = local_jobs ? J.drafted_only : initial(J.drafted_only)
		if(drafted || chance >= 100)
			guaranteed += positions
			slots += positions
		else if(positions && chance > 0)
			slots++
	if(isnull(slot_budget))
		return slots
	if(guaranteed > slot_budget || slots < slot_budget)
		return 0
	return slot_budget

/singleton/submap_archetype/proc/roles_open(datum/game_mode/mode, elapsed)
	if(elapsed < AWAY_JOB_OPENING_TIME)
		return FALSE
	if(!isnull(latejoin_delay))
		return elapsed >= latejoin_delay
	if(istype(mode, /datum/game_mode/extended) || (type in mode?.required_playable_sites))
		return TRUE
	return elapsed >= 5 MINUTES

// Generic ships to populate the list.
/singleton/submap_archetype/derelict
	descriptor = "the Demeter"

/singleton/submap_archetype/abandoned_ship
	descriptor = "abandoned ship"
