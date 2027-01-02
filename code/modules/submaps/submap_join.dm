// A lot of this is boilerplate from the standard job controller, but it's different enough and
// requires enough shit skipped or removed that I think the boilerplate is justified. The offsite
// roles do not require rank or branch checks, they don't require latejoin vs. initial spawn checks
// and they handle their spawn points on a ship by ship, archetype by archetype, overmap-aware
// manner. This is mostly being written here so I don't feel like a fool when I open the PR.

/singleton/submap_archetype/proc/draft_crew(datum/submap/site, list/lobby)
	return TRUE

/datum/job/submap/proc/can_draft(mob/new_player/player, datum/species/species)
	return is_available(player.client) && is_gender_allowed(player.client.prefs) && is_species_allowed(species) && !is_character_too_young(player.client.prefs)

/datum/job/submap/proc/spawn_drafted_player(mob/new_player/player, obj/submap_landmark/spawnpoint/point)
	var/turf/spawn_turf = get_turf(point)
	if(!spawn_turf || !(point in spawnpoints))
		return FALSE
	spawnpoints -= point
	if(owner.spawn_crew_member(player, src, spawn_turf))
		return TRUE
	spawnpoints += point
	return FALSE

/datum/submap/Topic(href, href_list)
	. = ..()
	if(!.)
		var/join_as = href_list["join_as"]
		if(join_as && jobs[join_as])
			join_as(usr, jobs[join_as])
			return TRUE

/datum/submap/proc/check_general_join_blockers(mob/new_player/joining, datum/job/submap/job)

	if(!istype(joining) || !joining.client)
		return FALSE

	if(!istype(job)) // This proc uses a specific type that check_latejoin_blockers() does not.
		log_debug("Job assignment error for [name] - job does not exist or is of the incorrect type.")
		return FALSE

	if(job.drafted_only || !SSjobs.check_latejoin_blockers(joining, job))
		return FALSE

	if(!available() || !(src in SSticker.playable_submaps) || !job.is_available(joining.client))
		to_chat(joining, SPAN_WARNING("Unfortunately, that job is no longer available."))
		return FALSE

	if(jobban_isbanned(joining, "Offstation Roles"))
		to_chat(joining, SPAN_WARNING("You are banned from playing offstation roles."))
		return FALSE

	if(job.is_restricted(joining.client.prefs, joining))
		return FALSE

	return TRUE

/datum/job/submap/proc/choose_join_title(mob/new_player/joining)
	return get_alt_title_for(joining.client) || title

/datum/submap/proc/join_as(mob/new_player/joining, datum/job/submap/job)

	if(!check_general_join_blockers(joining, job))
		return

	if(!LAZYLEN(job.spawnpoints))
		to_chat(joining, SPAN_WARNING("There are no available spawn points for that job."))
		return

	var/join_title
	if(length(job.alt_titles))
		join_title = job.choose_join_title(joining)
		if(!join_title || !check_general_join_blockers(joining, job) || !length(job.spawnpoints))
			return
	var/obj/submap_landmark/spawnpoint/point = pick(job.spawnpoints)
	var/turf/spawn_turf
	// A ship can move while the atmosphere warning is open.
	do
		spawn_turf = get_turf(point)
		if(!spawn_turf || !SSjobs.check_unsafe_spawn(joining, spawn_turf))
			return
		if(!check_general_join_blockers(joining, job))
			return
	while(spawn_turf != get_turf(point))

	return spawn_crew_member(joining, job, spawn_turf, join_title)

/datum/submap/proc/spawn_crew_member(mob/new_player/joining, datum/job/submap/job, turf/spawn_turf, join_title)
	if(joining.mind)
		joining.mind.assigned_job = job
		joining.mind.assigned_role = job.title
		joining.mind.role_alt_title = join_title || job.get_alt_title_for(joining.client)
		if(!(joining.mind.role_alt_title in job.alt_titles))
			joining.mind.role_alt_title = job.title
	joining.faction = name
	job.current_positions++

	var/mob/living/character = joining.create_character(spawn_turf)
	if(istype(character))
		job.finish_latejoin()

		var/mob/living/other_mob = job.handle_variant_join(character, character.mind?.role_alt_title || job.title)
		if(istype(other_mob))
			character = other_mob

		var/mob/living/carbon/human/user_human
		var/list/unspent_points
		if(ishuman(character))
			user_human = character
			if(job.branch && GLOB.mil_branches)
				user_human.char_branch = GLOB.mil_branches.get_branch(job.branch)
				user_human.char_rank =   GLOB.mil_branches.get_rank(job.branch, job.rank)

			if(!job.drafted_only && character.skillset.skills_transferable)
				character.skillset.obtain_from_job(job)
				unspent_points = job.training_pools()
			job.equip(character, character.mind?.role_alt_title, user_human.char_branch, user_human.char_rank)
			if(job.field_id_type)
				job.issue_field_slate(user_human)
			job.apply_fingerprints(character)
			var/list/spawn_in_storage = SSjobs.equip_custom_loadout(character, job)
			if(spawn_in_storage)
				for(var/datum/gear/G in spawn_in_storage)
					G.spawn_in_storage_or_drop(user_human, user_human.client.prefs.Gear()[G.display_name])
			SScustomitems.equip_custom_items(user_human)

		character.job = job.title
		character.faction = name
		if(character.mind)
			character.mind.assigned_job = job
			character.mind.assigned_role = character.job

		var/display_title = character.mind?.role_alt_title || job.title
		to_chat(character, "<B>You are [job.total_positions == 1 ? "the" : "a"] [display_title] of the [name].</B>")

		if(job.supervisors)
			to_chat(character, "<b>As a [display_title] you answer directly to [job.supervisors].</b>")
		var/datum/job/submap/ojob = job
		if(istype(ojob) && ojob.info)
			to_chat(character, ojob.info)

		if (user_human?.disabilities & NEARSIGHTED) //Try to give glasses to the vision impaired
			user_human.equip_to_slot_or_del(new /obj/item/clothing/glasses/prescription(user_human), slot_glasses)

		SET_BIT(character.hud_updateflag, ID_HUD)
		SET_BIT(character.hud_updateflag, IMPLOYAL_HUD)
		SET_BIT(character.hud_updateflag, SPECIALROLE_HUD)

		if(!job.drafted_only)
			SSticker.mode.handle_offsite_latejoin(character)
			GLOB.universe.OnPlayerLatejoin(character)
		log_and_message_admins("has joined the round as offsite role [character.mind.assigned_role].", character)
		if(character.cannot_stand()) equip_wheelchair(character)
		job.post_equip_rank(character, character.mind?.role_alt_title || job.title)
		user_human?.bind_issued_vox_headsets()
		if(user_human && (job.drafted_only || unspent_points))
			user_human.skillset.start_job_skill_selection(job, unspent_points)
		qdel(joining)

	else
		job.current_positions--
	return character
