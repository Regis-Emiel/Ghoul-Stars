/datum/preferences
	var/list/skills_saved	 	= list()	   //List of /datum/job paths, with values (lists of "/singleton/hierarchy/skill" , with values saved skill points spent). Should only include entries with nonzero spending.
	var/list/skills_allocated	= list()	   //Same as above, but using instances rather than path strings for both jobs and skills.
	var/list/points_by_job		= list()	   //List of jobs, with value the number of free skill points remaining

/datum/preferences/proc/get_max_skill(datum/job/job, singleton/hierarchy/skill/S)
	var/minimum = get_min_skill(job, S)
	if(!S.trainable)
		return minimum
	var/job_limit = starting_skill(job?.max_skill, S.type)
	return max(minimum, min(job_limit || SKILL_MAX, S.training_cap))

/datum/preferences/proc/get_total_skill_value(datum/job/job, singleton/hierarchy/skill/req_skill)
	return get_min_skill(job, req_skill) + LAZYACCESS(skills_allocated[job], req_skill)

/datum/preferences/proc/get_min_skill(datum/job/job, singleton/hierarchy/skill/S)
	return max(S.free_rank, profile_skill(job, S))

/datum/preferences/proc/profile_skill(datum/job/job, singleton/hierarchy/skill/S)
	if(job && job.min_skill)
		. = starting_skill(job.min_skill, S.type)
	if(!. && job)
		var/datum/mil_branch/branch = GLOB.mil_branches.get_branch(branches[job.title])
		if(branch && branch.min_skill)
			. = starting_skill(branch.min_skill, S.type)
	. = max(SKILL_MIN, .)

/datum/preferences/proc/get_spent_points(datum/job/job, singleton/hierarchy/skill/S)
	if(!(job in skills_allocated))
		return 0
	var/allocated = skills_allocated[job]
	if(!(S in allocated))
		return 0
	var/min = get_min_skill(job, S)
	return get_level_cost(job, S, min + allocated[S])

/datum/preferences/proc/get_level_cost(datum/job/job, singleton/hierarchy/skill/S, level)
	return S.training_cost(RANK_SCORE(get_min_skill(job, S)), RANK_SCORE(level))

/datum/preferences/proc/get_max_affordable(datum/job/job, singleton/hierarchy/skill/S)
	var/budget = points_by_job[job]
	var/limit = get_max_skill(job, S)
	. = get_total_skill_value(job, S)
	while(. < limit)
		var/cost = S.point_price(RANK_SCORE(.))
		if(cost <= 0 || cost > budget)
			break
		budget -= cost
		. += 1 / ATTRIBUTE_PER_RANK

//These procs convert to/from static save-data formats.
/datum/category_item/player_setup_item/occupation/proc/load_skills()
	if(!length(GLOB.skills))
		GET_SINGLETON(/singleton/hierarchy/skill)

	pref.skills_allocated = list()
	for(var/datum/job/job in SSjobs.primary_job_datums)
		if("[job.type]" in pref.skills_saved)
			var/S = pref.skills_saved["[job.type]"]
			var/L = list()
			if(!pref.skills_saved["split_strength"] && islist(S) && S["[SKILL_COMBAT]"])
				// A stronger starting body may cost more per step. Keep old saves within budget.
				var/singleton/hierarchy/skill/strength = GET_SINGLETON(SKILL_STRENGTH)
				var/singleton/hierarchy/skill/combat = GET_SINGLETON(SKILL_COMBAT)
				var/steps = sanitize_integer(S["[SKILL_COMBAT]"], 0, SKILL_MAX, 0)
				var/budget = pref.get_level_cost(job, combat, pref.get_min_skill(job, combat) + steps)
				while(steps && pref.get_level_cost(job, strength, pref.get_min_skill(job, strength) + steps) > budget)
					steps--
				if(steps)
					L[strength] = steps
			for(var/singleton/hierarchy/skill/skill in GLOB.skills)
				var/key = "[skill.type]"
				if(skill.type == SKILL_DEXTERITY && !(key in S))
					key = "/singleton/hierarchy/skill/general/evasion"
				if(key in S)
					var/saved = S[key]
					if(isnum(saved))
						var/steps = pref.skills_saved["score_points"] ? saved / ATTRIBUTE_PER_RANK : saved
						// Older saves paid for the first four Cooking points.
						if(skill.type == SKILL_COOKING && !pref.skills_saved["trained_cooking"])
							steps -= max(0, skill.free_rank - pref.profile_skill(job, skill))
						if(steps > 0 && skill.trainable)
							L[skill] = steps
			if(length(L))
				pref.skills_allocated[job] = L

/datum/category_item/player_setup_item/occupation/proc/save_skills()
	pref.skills_saved = list("split_strength" = TRUE, "score_points" = TRUE, "trained_cooking" = TRUE)
	for(var/datum/job/job in pref.skills_allocated)
		var/S = pref.skills_allocated[job]
		var/L = list()
		for(var/singleton/hierarchy/skill/skill in S)
			L["[skill.type]"] = S[skill] * ATTRIBUTE_PER_RANK
		if(length(L))
			pref.skills_saved["[job.type]"] = L

//Sets up skills_allocated
/datum/preferences/proc/sanitize_skills(list/input)
	// Prerequisite checks must see the new allocations while they are being built.
	skills_allocated = list()
	. = skills_allocated
	for(var/datum/job/job in SSjobs.primary_job_datums)
		var/input_skills = list()
		if((job in input) && istype(input[job], /list))
			input_skills = input[job]

		var/list/L = list()
		var/sum = 0
		for(var/singleton/hierarchy/skill/skill in GLOB.skills)
			var/steps = input_skills[skill]
			if(!isnum(steps) || steps <= 0)
				continue
			var/minimum = get_min_skill(job, skill)
			var/maximum = get_max_skill(job, skill)
			steps = min(maximum - minimum, round(steps * ATTRIBUTE_PER_RANK) / ATTRIBUTE_PER_RANK)
			if(steps > 0)
				L[skill] = steps
				sum += get_level_cost(job, skill, minimum + steps)

		// When prices change, refund the most expensive points instead of losing the entire build.
		var/budget = job.training_budget()
		while(sum > budget && length(L))
			var/singleton/hierarchy/skill/refund
			var/price = 0
			for(var/singleton/hierarchy/skill/S in L)
				var/last = S.point_price(RANK_SCORE(get_min_skill(job, S) + L[S]) - 1)
				if(last > price)
					refund = S
					price = last
			if(!refund)
				break
			L[refund] -= 1 / ATTRIBUTE_PER_RANK
			if(!L[refund])
				L -= refund
			sum -= price
		points_by_job[job] = budget
		if(length(L) && sum <= budget)
			.[job] = L
			points_by_job[job] -= sum
		purge_skills_missing_prerequisites(job)

/datum/preferences/proc/check_skill_prerequisites(datum/job/job, singleton/hierarchy/skill/S)
	if(!S.prerequisites)
		return TRUE
	for(var/skill_type in S.prerequisites)
		var/singleton/hierarchy/skill/prereq = GET_SINGLETON(skill_type)
		var/value = get_total_skill_value(job, prereq)
		if(value < S.prerequisites[skill_type])
			return FALSE
	return TRUE

/datum/preferences/proc/purge_skills_missing_prerequisites(datum/job/job)
	var/allocation = skills_allocated[job]
	if(!allocation)
		return
	for(var/singleton/hierarchy/skill/S in allocation)
		if(!check_skill_prerequisites(job, S))
			clear_skill(job, S)
			.() // restart checking from the beginning, as after doing this we don't know whether what we've already checked is still fine.
			return

/datum/preferences/proc/clear_skill(datum/job/job, singleton/hierarchy/skill/S)
	if(job in skills_allocated)
		var/min = get_min_skill(job,S)
		var/T = skills_allocated[job]
		var/freed_points = get_level_cost(job, S, min+T[S])
		points_by_job[job] += freed_points
		T -= S								  //And we no longer need this entry
		if(!length(T))
			skills_allocated -= job		  //Don't keep track of a job with no allocation

// Use the ranks already paid for as the floor of the temporary picker.
/datum/preferences/spawn_skills
	var/list/starting_levels
	var/list/extra_training

/datum/preferences/spawn_skills/get_min_skill(datum/job/job, singleton/hierarchy/skill/S)
	return starting_levels[S.type]

/datum/category_item/player_setup_item/occupation
	var/datum/job/spawn_job
	var/datum/skillset/spawn_skills
	var/datum/mind/spawn_mind
	var/spawn_ckey
	var/spawn_budget
	var/spawn_deadline
	var/spawn_revision
	var/next_skill_click = 0
	var/confirming_skills = FALSE

/datum/category_item/player_setup_item/occupation/proc/begin_spawn_skills(datum/skillset/skills, datum/job/job, remaining)
	var/mob/user = skills.owner
	spawn_job = job
	spawn_skills = skills
	spawn_mind = user.mind
	spawn_ckey = user.ckey
	spawn_budget = remaining
	spawn_deadline = world.time + 10 MINUTES
	var/datum/preferences/spawn_skills/draft = new
	draft.points_by_job[job] = remaining
	pref = draft
	refresh_training_costs(FALSE)
	user.verbs |= /mob/living/proc/spend_skill_points
	addtimer(new Callback(src, PROC_REF(expire_spawn_skills)), spawn_deadline - world.time)
	reopen_skills(user)

// The two budgets buy consecutive points, even when both sheets are open.
/datum/category_item/player_setup_item/occupation/proc/refresh_training_costs(redraw = TRUE)
	var/datum/preferences/spawn_skills/draft = pref
	var/list/extra
	for(var/datum/skill_buff/antag/B in spawn_skills.skill_buffs)
		extra = B.buffs
	if(redraw && draft.extra_training == extra)
		return
	for(var/singleton/hierarchy/skill/S in draft.skills_allocated[spawn_job])
		if(draft.extra_training?[S.type] != extra?[S.type])
			draft.clear_skill(spawn_job, S)
	draft.extra_training = extra
	draft.starting_levels = spawn_skills.skill_list.Copy()
	for(var/path in extra)
		draft.starting_levels[path] += extra[path]
	draft.purge_skills_missing_prerequisites(spawn_job)
	confirming_skills = FALSE
	spawn_revision = null
	if(redraw && can_edit_skills(spawn_skills.owner))
		open_skill_setup(spawn_skills.owner, spawn_job)

/datum/category_item/player_setup_item/occupation/proc/can_edit_skills(mob/user)
	if(QDELETED(src) || !spawn_skills || spawn_skills.spawn_picker != src || world.time >= spawn_deadline)
		return FALSE
	if(!user?.client || user != spawn_skills.owner || user.skillset != spawn_skills || user.ckey != spawn_ckey || user.stat == DEAD)
		return FALSE
	return spawn_mind && user.mind == spawn_mind && spawn_mind.current == user && spawn_mind.assigned_job == spawn_job && spawn_skills.skills_transferable

/datum/category_item/player_setup_item/occupation/proc/reopen_skills(mob/user)
	if(!can_edit_skills(user) || world.time < next_skill_click)
		return
	next_skill_click = world.time + 2
	confirming_skills = FALSE
	open_skill_setup(user, spawn_job)

/datum/category_item/player_setup_item/occupation/proc/expire_spawn_skills()
	if(spawn_skills?.spawn_picker != src)
		return
	var/datum/skillset/skills = spawn_skills
	var/mob/user = skills.owner
	if(user?.mind == spawn_mind && user?.ckey == spawn_ckey)
		to_chat(user, SPAN_NOTICE("Time to assign skills has expired. Unconfirmed changes were discarded."))
	qdel(src)
	skills.refresh_uis()

/datum/category_item/player_setup_item/occupation/Destroy()
	if(spawn_job)
		if(spawn_skills?.spawn_picker == src)
			var/mob/user = spawn_skills.owner
			spawn_skills.spawn_picker = null
			if(user)
				user.verbs -= /mob/living/proc/spend_skill_points
				if(user.client && user.ckey == spawn_ckey)
					panel?.close()
		if(panel)
			// Expiring a skill draft must not disconnect an unrelated machine.
			panel.user = null
			QDEL_NULL(panel)
		QDEL_NULL(pref)
		spawn_job = null
		spawn_skills = null
		spawn_mind = null
	return ..()

/datum/category_item/player_setup_item/occupation/Topic(href, list/href_list)
	if(QDELETED(src))
		return TRUE
	if(!spawn_job)
		if(href_list["draft"])
			return TRUE
		return ..()
	if(!can_edit_skills(usr) || world.time < next_skill_click || !spawn_revision || href_list["draft"] != spawn_revision)
		return TRUE
	next_skill_click = world.time + 1
	if(confirming_skills)
		if(href_list["commit_skills"])
			confirming_skills = FALSE
			apply_spawn_skills()
		else if(href_list["cancel_review"])
			confirming_skills = FALSE
			open_skill_setup(usr, spawn_job)
		return TRUE
	if(href_list["review_skills"])
		if(pref.points_by_job[spawn_job] < spawn_budget)
			confirming_skills = TRUE
			next_skill_click = world.time + 3
			open_skill_setup(usr, spawn_job)
		return TRUE

	var/ref_text = href_list["hit_skill_button"]
	var/singleton/hierarchy/skill/S
	for(var/singleton/hierarchy/skill/candidate in GLOB.skills)
		if(ref_text == "\ref[candidate]")
			S = candidate
			break
	if(!S)
		return TRUE
	if(href_list["at_job"] != "\ref[spawn_job]" || !istext(href_list["newvalue"]) || length(href_list["newvalue"]) > 2)
		return TRUE
	var/score = text2num(href_list["newvalue"])
	if(!isnum(score) || round(score) != score)
		return TRUE
	var/level = scaled_rank(score)
	if(!isnum(level) || level < pref.get_min_skill(spawn_job, S) || level > pref.get_max_affordable(spawn_job, S) || level == pref.get_total_skill_value(spawn_job, S))
		return TRUE
	if(!pref.check_skill_prerequisites(spawn_job, S))
		return TRUE
	update_skill_value(spawn_job, S, level)
	open_skill_setup(usr, spawn_job)
	return TRUE

/datum/category_item/player_setup_item/occupation/proc/apply_spawn_skills()
	var/datum/preferences/spawn_skills/draft = pref
	var/left = spawn_budget
	var/list/levels = list()
	// Check the whole purchase before changing any live rank.
	for(var/singleton/hierarchy/skill/S in GLOB.skills)
		var/base = draft.starting_levels[S.type]
		if(spawn_skills.skill_list[S.type] + draft.extra_training?[S.type] != base)
			to_chat(usr, SPAN_WARNING("Your starting skills have changed. This draft is no longer valid."))
			qdel(src)
			return
		var/level = draft.get_total_skill_value(spawn_job, S)
		if(level == base)
			continue
		if(!isnum(level) || round(RANK_SCORE(level)) != RANK_SCORE(level) || level < base || level > draft.get_max_skill(spawn_job, S) || !draft.check_skill_prerequisites(spawn_job, S))
			return
		left -= draft.get_level_cost(spawn_job, S, level)
		levels[S.type] = level - draft.extra_training?[S.type]
	if(left < 0 || left != draft.points_by_job[spawn_job] || !length(levels) || !can_edit_skills(usr))
		return
	var/datum/skillset/skills = spawn_skills
	spawn_revision = null
	for(var/path in levels)
		skills.skill_list[path] = levels[path]
	if(left)
		spawn_budget = left
		draft.skills_allocated -= spawn_job
		refresh_training_costs(FALSE)
		next_skill_click = world.time + 2
		open_skill_setup(usr, spawn_job)
	else
		qdel(src)
	if(istype(skills.NM, /datum/nano_module/skill_ui/antag))
		var/datum/nano_module/skill_ui/antag/picker = skills.NM
		picker.review = FALSE
		picker.revision++
	skills.on_levels_change()
	to_chat(usr, SPAN_NOTICE("Your skills are confirmed for this round."))

/datum/category_item/player_setup_item/occupation/proc/update_skill_value(datum/job/job, singleton/hierarchy/skill/S, new_level)
	if(!isnum(new_level) || abs(new_level - pref.get_total_skill_value(job, S)) != 1 / ATTRIBUTE_PER_RANK)
		return
	if(!pref.check_skill_prerequisites(job, S))
		return
	var/min = pref.get_min_skill(job,S)

	if(new_level == min)
		pref.clear_skill(job, S)
		pref.purge_skills_missing_prerequisites(job)
		return

	var/max = pref.get_max_skill(job,S)
	if(!(job in pref.skills_allocated))
		pref.skills_allocated[job] = list()
	var/list/T = pref.skills_allocated[job]
	if(new_level < min || new_level > max)
		return
	var/current_value = pref.get_level_cost(job, S, min+T[S])
	var/new_value = pref.get_level_cost(job, S, new_level)

	if(pref.points_by_job[job] + current_value - new_value < 0)
		return											//Checks if the new value is actually allowed.
														//None of this should happen normally, but this avoids client attacks.
	pref.points_by_job[job] += (current_value - new_value)
	T[S] = new_level - min								//skills_allocated stores the difference from job minimum
	pref.purge_skills_missing_prerequisites(job)

/datum/category_item/player_setup_item/occupation/proc/generate_skill_content(datum/job/job)
	var/list/dat = list()
	dat += "<main class='character-skills'><div class='character-section skill-budget'><strong>[pref.points_by_job[job]] pts left</strong>"
	if(spawn_job)
		var/remaining = max(0, spawn_deadline - world.time)
		dat += "<strong id='skill-countdown' data-ticks='[remaining]'>[time2text(remaining, "mm:ss")]</strong>"
		if(confirming_skills)
			dat += "</div><section class='character-section'><h2>Review</h2>"
			for(var/singleton/hierarchy/skill/S in pref.skills_allocated[job])
				var/base = pref.get_min_skill(job, S)
				var/target = pref.get_total_skill_value(job, S)
				dat += "<div class='skill-row'><strong>[S.name]</strong><span>[RANK_SCORE(base)] &rarr; [RANK_SCORE(target)] &nbsp; ([pref.get_spent_points(job, S)] pts)</span></div>"
			dat += "<div class='character-actions'><a href='byond://?src=\ref[src];draft=[spawn_revision];cancel_review=1'>Back</a>"
			dat += "<a class='character-primary' href='byond://?src=\ref[src];draft=[spawn_revision];commit_skills=1'>Lock in [spawn_budget - pref.points_by_job[job]] pts</a></div></section></main>"
			return JOINTEXT(dat)
		if(pref.points_by_job[job] < spawn_budget)
			dat += "<a class='character-primary' href='byond://?src=\ref[src];draft=[spawn_revision];review_skills=1'>Review</a>"
	dat += "</div>"
	var/singleton/hierarchy/skill/root = GET_SINGLETON(/singleton/hierarchy/skill)
	dat += "<section class='character-section'><h2>Attributes</h2><div class='training-grid'>"
	for(var/path in sheet_attributes())
		dat += get_skill_row(job, GET_SINGLETON(path))
	dat += "</div></section>"
	for(var/singleton/hierarchy/skill/cat in root.children)
		var/list/rows = list()
		for(var/singleton/hierarchy/skill/S in cat.children)
			if(S.trainable && !(S.type in sheet_attributes()))
				rows += get_skill_row(job, S)
			for(var/singleton/hierarchy/skill/perk in S.children)
				rows += get_skill_row(job, perk)
		if(length(rows))
			dat += "<section class='character-section'><h2>[cat.name]</h2><div class='training-grid'>[JOINTEXT(rows)]</div></section>"
	dat += "</main>"
	return JOINTEXT(dat)

/datum/category_item/player_setup_item/occupation/proc/get_skill_row(datum/job/job, singleton/hierarchy/skill/S)
	var/level = pref.get_total_skill_value(job, S)
	var/score = RANK_SCORE(level)
	var/bonus = attribute_roll_modifier(score)
	var/maximum = pref.get_max_skill(job, S)
	var/price = S.point_price(score)
	var/spent = pref.get_spent_points(job, S)
	var/unlocked = pref.check_skill_prerequisites(job, S)
	var/draft = spawn_job ? ";draft=[spawn_revision]" : ""
	var/link = "byond://?src=\ref[src][draft];hit_skill_button=\ref[S];at_job=\ref[job];newvalue="
	var/less = spent ? "<a href='[link][score - 1]'>&minus;</a>" : "<span>&minus;</span>"
	var/more = unlocked && level < maximum && price <= pref.points_by_job[job] ? "<a href='[link][score + 1]'>+</a>" : "<span>+</span>"
	var/cost = !unlocked ? "Locked" : (level >= maximum ? "Max" : "[price] pt\s")
	return {"<div class='training-card[spent ? " invested" : ""]'>
		<div class='training-number'>[score]<small>[bonus >= 0 ? "+" : ""][bonus]</small></div>
		<div class='training-name'>[S.name]</div>
		<div class='training-buttons'><small>[cost]</small>[less][more]</div></div>"}

/datum/category_item/player_setup_item/occupation/proc/open_skill_setup(mob/user, datum/job/job)
	if(!spawn_job || !panel)
		panel = new(user, spawn_job ? "draft-skills" : "skill-selection", "Character Sheet - [job.title]", 900, 760, src)
	if(spawn_job)
		var/static/next_revision = 0
		spawn_revision = "[++next_revision]"
	panel.use_character_window()
	panel.set_content(generate_skill_content(job))
	panel.open()
