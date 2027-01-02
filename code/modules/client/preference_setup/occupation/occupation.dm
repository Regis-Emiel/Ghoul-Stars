//used for pref.alternate_option
#define JOB_LEVEL_NEVER  4
#define JOB_LEVEL_LOW    3
#define JOB_LEVEL_MEDIUM 2
#define JOB_LEVEL_HIGH   1

/datum/preferences
	//Since there can only be 1 high job.
	var/job_high = null
	var/list/job_medium        //List of all things selected for medium weight
	var/list/job_low           //List of all the things selected for low weight
	var/list/player_alt_titles // the default name of a job like "Medical Doctor"
	var/list/branches = list()
	var/list/ranks = list()
	var/list/hiding_maps = list()

	//Keeps track of preferrence for not getting any wanted jobs
	var/alternate_option = 2

/datum/category_item/player_setup_item/occupation
	name = "Occupation"
	sort_order = 1
	var/datum/browser/panel

/datum/category_item/player_setup_item/occupation/load_character(datum/pref_record_reader/R)
	pref.alternate_option = R.read("alternate_option")
	pref.job_high = R.read("job_high")
	pref.job_medium = R.read("job_medium")
	pref.job_low = R.read("job_low")
	pref.player_alt_titles = R.read("player_alt_titles")
	pref.skills_saved = R.read("skills_saved")
	pref.hiding_maps = R.read("hiding_maps")
	load_skills()

/datum/category_item/player_setup_item/occupation/save_character(datum/pref_record_writer/W)
	save_skills()
	W.write("alternate_option", pref.alternate_option)
	W.write("job_high", pref.job_high)
	W.write("job_medium", pref.job_medium)
	W.write("job_low", pref.job_low)
	W.write("player_alt_titles", pref.player_alt_titles)
	W.write("skills_saved", pref.skills_saved)
	W.write("hiding_maps", pref.hiding_maps)

/datum/category_item/player_setup_item/occupation/sanitize_character()
	if(!istype(pref.job_medium))		pref.job_medium = list()
	if(!istype(pref.job_low))			pref.job_low = list()
	if(!istype(pref.skills_saved))		pref.skills_saved = list()
	if(!islist(pref.hiding_maps))		pref.hiding_maps = list()

	pref.alternate_option	= sanitize_integer(pref.alternate_option, 0, 2, initial(pref.alternate_option))
	pref.job_high	        = sanitize(pref.job_high, null)
	if(pref.job_medium && length(pref.job_medium))
		for(var/i in 1 to length(pref.job_medium))
			pref.job_medium[i]  = sanitize(pref.job_medium[i])
	if(pref.job_low && length(pref.job_low))
		for(var/i in 1 to length(pref.job_low))
			pref.job_low[i]  = sanitize(pref.job_low[i])
	if(!pref.player_alt_titles) pref.player_alt_titles = new()

	prune_occupation_prefs()

	pref.skills_allocated = pref.sanitize_skills(pref.skills_allocated)		//this proc also automatically computes and updates points_by_job

	for(var/job_type in SSjobs.types_to_datums)
		var/datum/job/job = SSjobs.types_to_datums[job_type]
		var/alt_title = pref.player_alt_titles[job.title]
		if(alt_title && (!(job in SSjobs.primary_job_datums) || !(alt_title in job.alt_titles)))
			pref.player_alt_titles -= job.title

/datum/category_item/player_setup_item/occupation/content(mob/user, limit = 16, list/splitJobs, splitLimit = 1)

	if(!SSmapping || !SSjobs.job_lists_by_map_name)
		return

	var/datum/species/S = preference_species()
	. = list()
	. += "<style>.Points,a.Points{background: #cc5555;}</style>"
	. += "<style>a.Points:hover{background: #55cc55;}</style>"
	. += "<tt><center>"
	. += FONT_LARGE("<b>Select and configure your occupation preferences. Unavailable occupations are crossed out.</b>")
	. += "<br>"

	// Display everything.
	for(var/job_map in SSjobs.job_lists_by_map_name)

		var/list/map_data = SSjobs.job_lists_by_map_name[job_map]
		if(map_data["jobs"] != SSjobs.primary_job_datums)
			continue
		if(isnull(pref.hiding_maps[job_map]))
			pref.hiding_maps[job_map] = map_data["default_to_hidden"]

		. += "<hr><table width = '100%' style='font-size: 16px'><tr>"
		. += "<td width = '50%' align = 'right'><b>[capitalize(job_map)]</b></td>"
		. += "<td width = '50%' align = 'left''><a href='byond://?src=\ref[src];toggle_map=[job_map]'>[pref.hiding_maps[job_map] ? "Show" : "Hide"]</a></td>"
		. += "</tr></table>"

		if(!pref.hiding_maps[job_map])

			. += "<hr/>"
			. += "<table width='100%' cellpadding='1' cellspacing='0'><tr><td width='20%'>" // Table within a table for alignment, also allows you to easily add more columns.
			. += "<table width='100%' cellpadding='1' cellspacing='0'>"

			//The job before the current job. I only use this to get the previous jobs color when I'm filling in blank rows.
			var/datum/job/lastJob
			var/list/map_job_list = map_data["jobs"]
			if(map_job_list == SSjobs.primary_job_datums)
				map_job_list = map_job_list.Copy()
				for(var/datum/job/crew_job in SSjobs.primary_job_datums)
					if(crew_job.type != /datum/job/assistant && crew_job.type != /datum/job/merchant)
						continue
					if(crew_job.total_positions == 0 && crew_job.spawn_positions == 0)
						map_job_list -= crew_job
			var/index = -1
			if(splitLimit) limit = round((LAZYLEN(map_job_list)+1)/2)

			for(var/datum/job/job in map_job_list)

				var/title = job.title
				var/title_link = length(job.alt_titles) && !job.species_titles ? "<a href='byond://?src=\ref[src];select_alt_title=\ref[job]'>[pref.GetPlayerAltTitle(job)]</a>" : pref.GetPlayerAltTitle(job)
				if(job.species_titles && !job.is_species_allowed(S))
					title_link = jointext(list(title) + job.alt_titles, " / ")
				if((title in SSjobs.titles_by_department(COM)) || (title == "Machine Spirit"))//Bold head jobs
					title_link = "<b>[title_link]</b>"

				var/help_link = "</td><td width = '10%' align = 'center'><a href='byond://?src=\ref[src];job_info=[title]'>?</a></td>"
				lastJob = job

				var/bodytype = S.get_bodytype()
				var/bad_message = ""
				if(job.total_positions == 0 && job.spawn_positions == 0)
					bad_message = "<b>\[UNAVAILABLE]</b>"
				else if(jobban_isbanned(user, title))
					bad_message = "<b>\[BANNED]</b>"
				else if (!job.is_species_whitelist_allowed(user.client))
					bad_message = "\[WHITELIST RESTRICTED ([job.use_species_whitelist])]"
				else if(!job.player_old_enough(user.client))
					var/available_in_days = job.available_in_days(user.client)
					bad_message = "\[IN [(available_in_days)] DAYS]"
				else if(LAZYACCESS(job.minimum_character_age, bodytype) && user.client && (user.client.prefs.age < job.minimum_character_age[bodytype]))
					bad_message = "\[MIN CHAR AGE: [job.minimum_character_age[bodytype]]]"
				else if(!job.is_gender_allowed(pref))
					bad_message = "<b>\[[uppertext(job.required_gender)] ONLY]</b>"
				else if(!job.is_species_allowed(S))
					bad_message = "<b>\[SPECIES RESTRICTED]</b>"
				else if(!S.check_background(job, user.client.prefs))
					bad_message = "<b>\[BACKGROUND RESTRICTED]</b>"

				var/current_level = JOB_LEVEL_NEVER
				if(pref.job_high == job.title)
					current_level = JOB_LEVEL_HIGH
				else if(job.title in pref.job_medium)
					current_level = JOB_LEVEL_MEDIUM
				else if(job.title in pref.job_low)
					current_level = JOB_LEVEL_LOW

				var/skill_link
				if(pref.has_training_points(job) && (!job.available_by_default || current_level != JOB_LEVEL_NEVER))
					skill_link = "<a class = 'Points' href='byond://?src=\ref[src];set_skills=[title]'>Set Skills</a>"
				else
					skill_link = "<a href='byond://?src=\ref[src];set_skills=[title]'>View Skills</a>"
				skill_link = "<td>[skill_link]</td>"

				// Begin assembling the actual HTML.
				index += 1
				if((index >= limit) || (job.title in splitJobs))
					if((index < limit) && (lastJob != null))
						//If the cells were broken up by a job in the splitJob list then it will fill in the rest of the cells with
						//the last job's selection color. Creating a rather nice effect.
						for(var/i = 0, i < (limit - index), i += 1)
							. += "<tr bgcolor='[lastJob.selection_color]'><td width='40%' align='right'><a>&nbsp</a></td><td><a>&nbsp</a></td></tr>"
					. += "</table></td><td width='20%'><table width='100%' cellpadding='1' cellspacing='0'>"
					index = 0

				. += "<tr bgcolor='[job.selection_color]'>"
				. += "<td width='50%' align='left'>"

				if(bad_message)
					. += "<del>[title_link]</del>[help_link][skill_link]<td>[bad_message]</td></tr>"
					continue
				else if((GLOB.using_map.default_assistant_title in pref.job_low) && (title != GLOB.using_map.default_assistant_title))
					. += "[SPAN_COLOR("grey", title_link)][help_link][skill_link]<td></td></tr>"
					continue
				else
					. += "[title_link][help_link][skill_link]"

				. += "<td>"
				if(title == GLOB.using_map.default_assistant_title)//Assistant is special
					var/yes_link = "Compliance"
					var/no_link = "No"
					if(title in pref.job_low)
						yes_link = SPAN_COLOR("#55cc55", yes_link)
						no_link = SPAN_COLOR("black", no_link)
					else
						yes_link = SPAN_COLOR("black", yes_link)
						no_link = SPAN_COLOR("#55cc55", no_link)
					. += "<a href='byond://?src=\ref[src];set_job=[title];set_level=[JOB_LEVEL_LOW]'>[yes_link]</a><a href='byond://?src=\ref[src];set_job=[title];set_level=[JOB_LEVEL_NEVER]'>[no_link]</a>"
				else if(!job.available_by_default)
					. += SPAN_COLOR("#cccccc", "Not available at roundstart.")
				else
					var/level_link
					switch(current_level)
						if(JOB_LEVEL_LOW)
							level_link = SPAN_COLOR("#cc5555", "Low")
						if(JOB_LEVEL_MEDIUM)
							level_link = SPAN_COLOR("#eecc22", "Medium")
						if(JOB_LEVEL_HIGH)
							level_link = SPAN_COLOR("#55cc55", "High")
						else
							level_link = SPAN_COLOR("black", "Never")
					. += "<a href='byond://?src=\ref[src];set_job=[title];inc_level=-1'>[level_link]</a>"
				. += "</td></tr>"
			. += "</td></tr></table>"
			. += "</center></table><center>"
	. += "<hr/>"
	switch(pref.alternate_option)
		if(GET_RANDOM_JOB)
			. += "<u><a href='byond://?src=\ref[src];job_alternative=1'>Get random job if preferences unavailable</a></u>"
		if(BE_ASSISTANT)
			. += "<u><a href='byond://?src=\ref[src];job_alternative=1'>Be assistant if preference unavailable</a></u>"
		if(RETURN_TO_LOBBY)
			. += "<u><a href='byond://?src=\ref[src];job_alternative=1'>Return to lobby if preference unavailable</a></u>"
	. += "<a href='byond://?src=\ref[src];reset_jobs=1'>\[Reset\]</a></center>"
	. += "<hr/>"
	. += "</tt><br>"
	. = jointext(.,null)

// Bay still checks these defaults for eligibility, skills and equipment.
/datum/category_item/player_setup_item/proc/set_job_defaults()
	pref.branches = list()
	pref.ranks = list()
	var/datum/species/S = preference_species()
	for(var/job_name in SSjobs.titles_to_datums)
		var/datum/job/job = SSjobs.get_by_title(job_name)
		var/list/options = job.allowed_branches ? job.get_branch_rank(S) : GLOB.mil_branches.spawn_branches(S)
		if(!LAZYLEN(options))
			continue
		var/branch = options[1]
		pref.branches[job.title] = branch
		var/list/ranks = options[branch] || GLOB.mil_branches.spawn_ranks(branch, S)
		if(LAZYLEN(ranks))
			pref.ranks[job.title] = ranks[1]

/datum/category_item/player_setup_item/occupation/OnTopic(href, href_list, user)
	if(href_list["reset_jobs"])
		ResetJobs()
		return TOPIC_REFRESH

	else if(href_list["toggle_map"])
		var/mapname = href_list["toggle_map"]
		pref.hiding_maps[mapname] = !pref.hiding_maps[mapname]
		return TOPIC_REFRESH

	else if(href_list["job_alternative"])
		if(pref.alternate_option == GET_RANDOM_JOB || pref.alternate_option == BE_ASSISTANT)
			pref.alternate_option += 1
		else if(pref.alternate_option == RETURN_TO_LOBBY)
			pref.alternate_option = 0
		return TOPIC_REFRESH

	else if(href_list["select_alt_title"])
		var/datum/job/job = locate(href_list["select_alt_title"])
		if ((job in SSjobs.primary_job_datums) && !job.species_titles)
			var/choices = list(job.title) + job.alt_titles
			var/choice = character_choice(user, choices, "Choose a title for [job.title].", "Choose Title", pref.GetPlayerAltTitle(job))
			if(choice && CanUseTopic(user))
				SetPlayerAltTitle(job, choice)
				return ((pref.preview_job || pref.preview_gear) ? TOPIC_REFRESH_UPDATE_PREVIEW : TOPIC_REFRESH)

	else if(href_list["set_job"])
		var/set_job = href_list["set_job"]
		var/set_to
		if(href_list["set_level"])
			set_to = text2num(href_list["set_level"])
		if(href_list["inc_level"])
			set_to = GetCurrentJobLevel(set_job) + text2num(href_list["inc_level"])
			if(set_to < JOB_LEVEL_HIGH)
				set_to = JOB_LEVEL_NEVER
			else if(set_to > JOB_LEVEL_NEVER)
				set_to = JOB_LEVEL_HIGH
		if(SetJob(user, set_job, set_to))
			return ((pref.preview_job || pref.preview_gear) ? TOPIC_REFRESH_UPDATE_PREVIEW : TOPIC_REFRESH)

	else if(href_list["set_skills"])
		var/rank = href_list["set_skills"]
		var/datum/job/job = SSjobs.get_crew_job(rank)
		if(job)
			open_skill_setup(user, job)

	//From the skills popup

	else if(href_list["hit_skill_button"])
		var/singleton/hierarchy/skill/S = locate(href_list["hit_skill_button"])
		var/datum/job/J = locate(href_list["at_job"])
		if(!istype(S) || !istype(J))
			return
		var/score = text2num(href_list["newvalue"])
		if(!isnum(score) || score != round(score) || !(S in GLOB.skills) || !(J in SSjobs.primary_job_datums))
			return
		update_skill_value(J, S, scaled_rank(score))
		panel.set_content(generate_skill_content(J))
		panel.open()
		return TOPIC_REFRESH

	else if(href_list["job_info"])

		var/rank = href_list["job_info"]
		var/datum/job/job = SSjobs.get_crew_job(rank)
		if(!job)
			return

		var/dat = list()

		dat += "<p style='background-color: [job.selection_color]'><br><br><p>"
		if(job.species_titles)
			dat += "<i>[english_list(list(job.title) + job.alt_titles)] share one slot. Your character's species determines the title.</i><br>"
		else if(job.alt_titles)
			dat += "<i><b>Alternative titles:</b> [english_list(job.alt_titles)].</i>"
		var/display_title = pref.GetPlayerAltTitle(job)
		send_rsc(user, job.get_job_icon(pref.species), "job[ckey(display_title)].png")
		dat += "<img src=job[ckey(display_title)].png width=96 style='float:left;'>"
		if(job.department)
			dat += "<b>Department:</b> [job.department]."
			if(job.head_position)
				dat += "You are in charge of this department."

		if(job.supervisors)
			dat += "You answer to <b>[job.supervisors]</b> normally."
		dat += "<hr style='clear:left;'>"
		if(config.wiki_url)
			dat += "<a href='byond://?src=\ref[src];job_wiki=[rank]'>Open wiki page in browser</a>"

		var/description = job.get_description_blurb(display_title)
		if(description)
			dat += html_encode(description)
		var/datum/browser/popup = new(user, "Job Info", "[capitalize(display_title)]", 430, 520, src)
		popup.set_content(jointext(dat,"<br>"))
		popup.open()

	else if(href_list["job_wiki"])
		if (!config.wiki_url)
			return
		var/rank = href_list["job_wiki"]
		var/datum/job/job = SSjobs.get_crew_job(rank)
		if (!job)
			return
		send_link(user, join_url(config.wiki_url, "roles", ckey(rank)))

	return ..()

/datum/category_item/player_setup_item/occupation/proc/SetPlayerAltTitle(datum/job/job, new_title)
	// remove existing entry
	pref.player_alt_titles -= job.title
	// add one if it's not default
	if(job.title != new_title)
		pref.player_alt_titles[job.title] = new_title
	if(job.title_training)
		panel?.close()
		pref.sanitize_skills(pref.skills_allocated)

/datum/category_item/player_setup_item/occupation/proc/SetJob(mob/user, role, level)

	level = clamp(level, JOB_LEVEL_HIGH, JOB_LEVEL_NEVER)
	var/datum/job/job = SSjobs.get_crew_job(role)
	if(!job || (level != JOB_LEVEL_NEVER && !job.is_gender_allowed(pref, user)))
		return 0

	if(role == GLOB.using_map.default_assistant_title)
		if(level == JOB_LEVEL_NEVER)
			pref.job_low -= job.title
		else
			pref.job_low |= job.title
		return 1

	SetJobDepartment(job, level)

	return 1

/datum/category_item/player_setup_item/occupation/proc/GetCurrentJobLevel(job_title)
	if(pref.job_high == job_title)
		. = JOB_LEVEL_HIGH
	else if(job_title in pref.job_medium)
		. = JOB_LEVEL_MEDIUM
	else if(job_title in pref.job_low)
		. = JOB_LEVEL_LOW
	else
		. = JOB_LEVEL_NEVER

/datum/category_item/player_setup_item/occupation/proc/SetJobDepartment(datum/job/job, level)
	if(!job || !level)	return 0

	var/current_level = GetCurrentJobLevel(job.title)

	switch(current_level)
		if(JOB_LEVEL_HIGH)
			pref.job_high = null
		if(JOB_LEVEL_MEDIUM)
			pref.job_medium -= job.title
		if(JOB_LEVEL_LOW)
			pref.job_low -= job.title

	switch(level)
		if(JOB_LEVEL_HIGH)
			if(pref.job_high)
				pref.job_medium |= pref.job_high
			pref.job_high = job.title
		if(JOB_LEVEL_MEDIUM)
			pref.job_medium |= job.title
		if(JOB_LEVEL_LOW)
			pref.job_low |= job.title

	return 1

/datum/preferences/proc/CorrectLevel(datum/job/job, level)
	if(!job || !level)	return 0
	switch(level)
		if(1)
			return job_high == job.title
		if(2)
			return !!(job.title in job_medium)
		if(3)
			return !!(job.title in job_low)
	return 0

/**
 *  Prune a player's job preferences based on current branch, rank and species
 *
 *  This proc goes through all the preferred jobs, and removes the ones incompatible with current rank or branch.
 */
/datum/category_item/player_setup_item/proc/prune_job_prefs()
	var/allowed_titles = list()

	for(var/datum/job/job in SSjobs.primary_job_datums)
		allowed_titles += job.title

		if(job.title == pref.job_high)
			if(job.is_restricted(pref))
				pref.job_high = null

		else if(job.title in pref.job_medium)
			if(job.is_restricted(pref))
				pref.job_medium.Remove(job.title)

		else if(job.title in pref.job_low)
			if(job.is_restricted(pref))
				pref.job_low.Remove(job.title)

	if(pref.job_high && !(pref.job_high in allowed_titles))
		pref.job_high = null

	for(var/job_title in pref.job_medium)
		if(!(job_title in allowed_titles))
			pref.job_medium -= job_title

	for(var/job_title in pref.job_low)
		if(!(job_title in allowed_titles))
			pref.job_low -= job_title

/datum/category_item/player_setup_item/proc/prune_occupation_prefs()
	set_job_defaults()
	prune_job_prefs()

/datum/category_item/player_setup_item/occupation/proc/ResetJobs()
	pref.job_high = null
	pref.job_medium = list()
	pref.job_low = list()
	pref.player_alt_titles.Cut()
	panel?.close()
	pref.sanitize_skills(pref.skills_allocated)
	set_job_defaults()

/datum/preferences/proc/preferred_job_title()
	if(!job_high)
		return
	var/datum/job/job = SSjobs.get_by_title(job_high)
	return job?.species_titles?[species] || job_high

/datum/preferences/proc/GetPlayerAltTitle(datum/job/job)
	if(job.species_titles)
		return job.species_titles[species] || job.title
	return player_alt_titles?[job.title] || job.title

#undef JOB_LEVEL_NEVER
#undef JOB_LEVEL_LOW
#undef JOB_LEVEL_MEDIUM
#undef JOB_LEVEL_HIGH
