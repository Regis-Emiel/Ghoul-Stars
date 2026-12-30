/datum/submap
	var/name
	var/pref_name
	var/singleton/submap_archetype/archetype
	var/list/jobs
	var/associated_z
	var/colony_bonus_applied = FALSE

/datum/submap/New(existing_z)
	SSmapping.submaps[src] = TRUE
	associated_z = existing_z

/datum/submap/Destroy()
	SSmapping.submaps -= src
	. = ..()

/datum/submap/proc/setup_submap(singleton/submap_archetype/_archetype, list/spawnpoints)

	if(!istype(_archetype))
		testing( "Submap error - [name] - null or invalid archetype supplied ([_archetype]).")
		qdel(src)
		return

	// Not much point doing this when it has presumably been done already.
	if(_archetype == archetype)
		testing( "Submap error - [name] - submap already set up.")
		return

	archetype = _archetype
	if(!pref_name)
		pref_name = archetype.descriptor

	testing("Starting submap setup - '[name]', [archetype], [associated_z]z.")

	// Instantiate our job list.
	jobs = list()
	for(var/crew_job in archetype.crew_jobs)
		var/datum/job/submap/job = new crew_job(src, archetype.crew_jobs[crew_job])
		if(!job.whitelisted_species)
			job.whitelisted_species = archetype.whitelisted_species
		if(!job.blacklisted_species)
			job.blacklisted_species = archetype.blacklisted_species
		jobs[job.title] = job

	if(!associated_z)
		testing( "Submap error - [name]/[archetype ? archetype.descriptor : "NO ARCHETYPE"] could not find an associated z-level for spawnpoint placement.")
		qdel(src)
		return

	var/obj/overmap/visitable/cell = map_sectors["[associated_z]"]
	if(istype(cell))
		sync_cell(cell)

	if(isnull(spawnpoints))
		spawnpoints = list()
		for(var/check_z in GetConnectedZlevels(associated_z))
			for(var/thing in block(locate(1, 1, check_z), locate(world.maxx, world.maxy, check_z)))
				for(var/obj/submap_landmark/spawnpoint/landmark in thing)
					spawnpoints += landmark

	var/added_spawnpoint
	for(var/obj/submap_landmark/spawnpoint/landmark in spawnpoints)
		var/datum/job/submap/job = jobs[landmark.name]
		if(istype(job))
			job.spawnpoints += landmark
			added_spawnpoint = TRUE

	if(!added_spawnpoint)
		testing( "Submap error - [name]/[archetype ? archetype.descriptor : "NO ARCHETYPE"] has no job spawn points.")
		qdel(src)
		return

	if(archetype && archetype.call_webhook)
		SSwebhooks.send(archetype.call_webhook, list("name" = name))

// Only the local job instances change. Latejoin reuses their mapped spawnpoints.
/datum/submap/proc/roll_job_slots(population = 0)
	if(colony_bonus_applied)
		return
	if(!isnull(archetype?.slot_budget))
		roll_budgeted_slots()
	else
		roll_public_slots()

	// Only expand a role that survived the roll and any colony substitutions.
	if(population < 43 || !archetype?.colony_population_bonus || !playable_slot_count())
		return
	var/list/open_jobs = list()
	for(var/title in jobs)
		var/datum/job/submap/J = jobs[title]
		if(!J.drafted_only && J.total_positions > 0 && length(J.spawnpoints))
			open_jobs += J
	if(length(open_jobs))
		var/datum/job/submap/extra = pick(open_jobs)
		extra.total_positions++
		colony_bonus_applied = TRUE

/datum/submap/proc/roll_public_slots()
	var/list/kept = list()
	var/list/skipped = list()
	for(var/title in jobs)
		var/datum/job/submap/J = jobs[title]
		if(J.drafted_only || J.total_positions <= 0 || !length(J.spawnpoints))
			continue
		if(J.spawn_chance >= 100 || prob(J.spawn_chance))
			kept += J
		else
			skipped += J
	if(!length(kept) && length(skipped))
		kept += pick_n_take(skipped)
	for(var/datum/job/submap/J in skipped)
		while(J.total_positions > 0)
			var/datum/job/submap/replacement = pick(kept)
			replacement.total_positions++
			J.total_positions--

/datum/submap/proc/roll_budgeted_slots()
	var/remaining = playable_slot_count()
	if(!remaining)
		return
	var/list/candidates = list()
	for(var/title in jobs)
		var/datum/job/submap/J = jobs[title]
		if(J.drafted_only || J.spawn_chance >= 100)
			remaining -= J.total_positions
			continue
		if(J.total_positions && J.spawn_chance > 0)
			candidates += J
		J.total_positions = 0

	// Bound retries even for sites with very low chances.
	for(var/pass = 1, remaining > 0 && length(candidates), pass++)
		for(var/datum/job/submap/J in shuffle(candidates))
			if(pass < 32 && !prob(J.spawn_chance))
				continue
			J.total_positions = 1
			candidates -= J
			remaining--
			if(!remaining)
				return

/datum/submap/proc/sync_cell(obj/overmap/visitable/cell)
	name = cell.name

/datum/submap/proc/available()
	if(!archetype?.roles_open(SSticker.mode, round_duration_in_ticks))
		return FALSE
	for(var/title in jobs)
		var/datum/job/submap/job = jobs[title]
		if(!job.drafted_only)
			return TRUE
	return FALSE

/datum/submap/proc/playable_slot_count()
	. = length(jobs) ? archetype.roster_cost(jobs) : 0
	if(. && colony_bonus_applied && !isnull(archetype.slot_budget))
		. += 1
