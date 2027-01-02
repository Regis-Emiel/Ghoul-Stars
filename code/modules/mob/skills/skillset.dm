//Holder for skill information for mobs.

/datum/skillset
	var/list/skill_list = list()
	var/list/fixed_scores // Innate scores on bodies with no transferable training.
	var/mob/owner
	var/default_value = SKILL_DEFAULT
	var/skills_transferable = TRUE
	var/admin_spawn = FALSE
	var/list/skill_buffs                                            // A list of /datum/skill_buff being applied to the skillset.
	var/list/body_buffs // These stay with this body when a mind transfers.
	var/list/skill_verbs                                            // A list of skill-related verb datums.
	var/nm_type = /datum/nano_module/skill_ui
	var/datum/nano_module/skill_ui/NM
	var/list/nm_viewing
	var/datum/category_item/player_setup_item/occupation/spawn_picker

/datum/skillset/New(mob/mob)
	owner = mob
	for(var/path in fixed_scores)
		skill_list[path] = attribute_rank(fixed_scores[path])
	for(var/datum/skill_verb/SV in GLOB.skill_verbs)
		if(SV.should_have_verb(src))
			SV.give_to_skillset(src)
	..()

/datum/skillset/Destroy()
	QDEL_NULL(spawn_picker)
	owner = null
	QDEL_NULL_LIST(skill_buffs)
	QDEL_NULL_LIST(body_buffs)
	QDEL_NULL_LIST(skill_verbs)
	QDEL_NULL_LIST(nm_viewing)
	QDEL_NULL(NM)
	. = ..()

// Templates use whole ranks. Each purchased point is exactly one quarter of a rank.
/datum/skillset/proc/base_score(skill_path, fallback_value)
	if(fixed_scores?[skill_path])
		return clamp(fixed_scores[skill_path], ATTRIBUTE_MIN, ATTRIBUTE_MAX)
	var/rank = skill_list[skill_path]
	if(!rank && skill_path == SKILL_STRENGTH)
		rank = skill_list[SKILL_COMBAT] // Fixed bodies and legacy profiles.
	if(!rank)
		rank = isnull(fallback_value) ? default_value : fallback_value
	return clamp(RANK_SCORE(rank), ATTRIBUTE_MIN, ATTRIBUTE_TRAINING_MAX)

/datum/skillset/proc/training_score(skill_path, fallback_value)
	. = base_score(skill_path, fallback_value)
	var/datum/skill_study/course = owner?.mind?.study
	if(course && course.subject == skill_path)
		. += course.earned_points(invested_score(skill_path))
	for(var/datum/skill_buff/SB in skill_buffs)
		. += ATTRIBUTE_PER_RANK * SB.buffs[skill_path]
	for(var/datum/skill_buff/SB in body_buffs)
		var/cap = RANK_SCORE(SB.body_buff_cap)
		if(. < cap && SB.buffs[skill_path])
			. = min(cap, . + ATTRIBUTE_PER_RANK * SB.buffs[skill_path])

/datum/skillset/proc/get_value(skill_path, fallback_value)
	return attribute_rank(training_score(skill_path, fallback_value))

/proc/scaled_rank(score)
	return max(SKILL_UNSKILLED, SKILL_UNSKILLED + (score - RANK_SCORE(SKILL_UNSKILLED)) / ATTRIBUTE_PER_RANK)

/proc/attribute_rank(score)
	return min(round(scaled_rank(score)), SKILL_MAX)

/proc/attribute_roll_modifier(score)
	return round((score - 10) / 2)

/proc/skill_curve(list/values, rank)
	rank = clamp(rank, 1, length(values))
	var/low = round(rank)
	if(low == rank)
		return values[low]
	return values[low] + (rank - low) * (values[low + 1] - values[low])

/mob
	var/list/attribute_modifiers
	var/list/sprint_only_attributes

/mob/proc/get_attribute(skill_path, walking_load = FALSE)
	. = skillset.training_score(skill_path)
	var/penalty = 0
	for(var/source in attribute_modifiers)
		if(walking_load && (source in sprint_only_attributes))
			continue
		var/points = attribute_modifiers[source][skill_path]
		if(points < 0)
			penalty += points
		else
			. += points
	// Excess bonuses cannot absorb a drain.
	return max(ATTRIBUTE_MIN, min(., ATTRIBUTE_MAX) + penalty)

/mob/proc/get_scaled_skill(skill_path, walking_load = FALSE)
	return scaled_rank(get_attribute(skill_path, walking_load))

// Training alone determines qualifications and financial terms.
/mob/proc/get_scaled_training(skill_path)
	return min(SKILL_MAX, scaled_rank(skillset.training_score(skill_path)))

// Accuracy only. Handling, damage and qualification still use the original skills.
/mob/proc/attack_skill(weapon_skill)
	if(!skillset)
		return SKILL_UNSKILLED
	return (3 * get_scaled_skill(weapon_skill) + get_scaled_skill(SKILL_DEXTERITY)) / 4

/mob/proc/melee_attempt(needed, dice = skill_roll())
	if(!skill_check(SKILL_COMBAT, needed))
		return FALSE
	return dice + attribute_roll_modifier(RANK_SCORE(attack_skill(SKILL_COMBAT))) >= 5 + attribute_roll_modifier(RANK_SCORE(needed))

/mob/proc/physical_skill(walking_load = FALSE)
	return (get_scaled_skill(SKILL_STRENGTH, walking_load) + get_scaled_skill(SKILL_VIGOR, walking_load)) / 2

/proc/skill_roll()
	return rand(1, 10) + rand(1, 10)

// Break ties by the first die when an existing pattern needs exact percentage odds.
/proc/skill_percentile(first = rand(1, 10), second = rand(1, 10))
	var/total = first + second
	if(total <= 11)
		return (total - 2) * (total - 1) / 2 + first
	return 100 - (21 - total) * (22 - total) / 2 + first - (total - 11)

/proc/skill_roll_chance(target)
	var/static/list/chances = list(100, 100, 99, 97, 94, 90, 85, 79, 72, 64, 55, 45, 36, 28, 21, 15, 10, 6, 3, 1, 0)
	return skill_curve(chances, target)

// Split the ten ways to roll 11 evenly. Cache this result, including the tie break.
/proc/contest_roll(first = rand(1, 10), second = rand(1, 10))
	if(first + second == 11 && first < second)
		return 10.5
	return first + second

// Match the original five-percentage-point steps to the closest 2d10 totals.
// A tied contest needs 11. A one-point advantage wins both halves of 11.
/proc/contest_dc(required)
	var/static/list/targets = list(2, 5, 6, 7, 8, 9, 9, 10, 10, 10.5, 11, 12, 13, 13, 14, 14, 15, 16, 17, 18, 21)
	return targets[clamp(round(required, 1), 1, length(targets))]

/mob/proc/attribute_check(skill_path, dc, dice = skill_roll())
	return dice + attribute_roll_modifier(get_attribute(skill_path)) >= dc

// The attacker has advantage on first contact. Escaping a hold uses the grab's own rules.
/mob/living/proc/evade_grapple(mob/attacker, first = skill_roll(), second = skill_roll())
	return evade_hazard(attacker, 15, min(first, second))

/mob/living/proc/evade_hazard(atom/hazard, dc = 15, dice = null)
	if(!skillset || stat || lying || buckled || incapacitated(INCAPACITATION_ALL) || controlled_by_grab())
		return FALSE
	if(!attribute_check(SKILL_DEXTERITY, dc, isnull(dice) ? skill_roll() : dice))
		return FALSE
	if(!hazard)
		to_chat(src, SPAN_NOTICE("You keep your footing."))
	else if(ismob(hazard))
		visible_message(SPAN_NOTICE("\The [src] slips clear of \the [hazard]!"), SPAN_NOTICE("You slip clear of \the [hazard]!"))
	else
		to_chat(src, SPAN_NOTICE("You step clear of \the [hazard]."))
	return TRUE

// Check the qualification separately. Only roll once when the action commits.
/mob/proc/skill_attempt(skill_path, needed, dice = skill_roll())
	return skill_check(skill_path, needed) && attribute_check(skill_path, 5 + attribute_roll_modifier(RANK_SCORE(needed)), dice)

/mob/proc/technical_check(skill, needed, dc, dice = skill_roll())
	if(!skill_check(skill, needed))
		var/singleton/hierarchy/skill/S = GET_SINGLETON(skill)
		to_chat(src, SPAN_WARNING("You need [attribute_rank_name(RANK_SCORE(needed))] [S.name] for this work."))
		return FALSE
	if(!attribute_check(skill, dc, dice))
		to_chat(src, SPAN_WARNING("The adjustment didn't take. You'll have to try again."))
		return FALSE
	return TRUE

// Point modifiers stay on the body. A refreshed effect must survive the old timer.
/mob/proc/set_attribute_modifier(source, list/points, duration = 0)
	if(!istext(source) || !length(source))
		return FALSE
	if(!length(points))
		return remove_attribute_modifier(source)
	for(var/path in points)
		if(!ispath(path, /singleton/hierarchy/skill) || !isnum(points[path]) || round(points[path], path == SKILL_DEXTERITY ? 0.5 : 1) != points[path])
			return FALSE
	var/list/previous = attribute_modifiers?[source]
	var/list/grant = points.Copy()
	LAZYSET(attribute_modifiers, source, grant)
	if(duration > 0)
		addtimer(new Callback(src, PROC_REF(remove_attribute_modifier), source, grant), duration)
	refresh_attribute_effects(previous, grant)
	return TRUE

/mob/proc/remove_attribute_modifier(source, list/expected)
	var/list/grant = attribute_modifiers?[source]
	if(!grant || (expected && grant != expected))
		return FALSE
	LAZYREMOVE(attribute_modifiers, source)
	refresh_attribute_effects(grant)
	return TRUE

/mob/proc/refresh_attribute_effects(list/previous, list/current)
	if(!istype(skillset)) // Species conditioning can precede mob initialisation.
		return
	if(previous?[SKILL_WILLPOWER] != current?[SKILL_WILLPOWER])
		var/singleton/hierarchy/skill/will = GET_SINGLETON(SKILL_WILLPOWER)
		will.update_special_effects(src, get_skill_value(SKILL_WILLPOWER))
	skillset.refresh_uis()

// Fixed bodies supply their own training. Only retain the mind's ordinary, unbuffed ranks.
/datum/mind/proc/remember_training(datum/skillset/skills)
	if(!skills?.skills_transferable || (!length(skills.skill_list) && skills.default_value == SKILL_DEFAULT))
		return
	personal_training = list("ranks" = skills.skill_list.Copy(), "default" = skills.default_value, "admin" = skills.admin_spawn)

/datum/mind/proc/restore_training(datum/skillset/skills)
	if(!personal_training || !skills?.skills_transferable)
		return
	skills.skill_list = personal_training["ranks"]
	skills.default_value = personal_training["default"]
	skills.admin_spawn = personal_training["admin"]
	personal_training = null
	skills.on_levels_change()

/datum/skillset/proc/obtain_from_mob(mob/mob)
	QDEL_NULL(spawn_picker)
	if(istype(mob) && mob.skillset?.spawn_picker)
		QDEL_NULL(mob.skillset.spawn_picker)
	if(!istype(mob) || mob.skillset == src || !skills_transferable || !mob.skillset?.skills_transferable)
		return
	// An empty incoming mind has no training to replace the spawned body's ranks.
	if(!admin_spawn || length(mob.skillset.skill_list))
		admin_spawn = FALSE
		skill_list = mob.skillset.skill_list.Copy()
		default_value = mob.skillset.default_value
	// Timed buffs have one owner, including when the old body is deleted.
	QDEL_NULL_LIST(skill_buffs)
	skill_buffs = mob.skillset.skill_buffs
	mob.skillset.skill_buffs = null
	for(var/datum/skill_buff/buff in skill_buffs)
		buff.skillset = src
	if(length(skill_buffs))
		mob.skillset.on_levels_change()
	nm_type = mob.skillset.nm_type
	QDEL_NULL(NM) //Clean all nano_modules for simplicity.
	QDEL_NULL(mob.skillset.NM)
	QDEL_NULL_LIST(nm_viewing)
	QDEL_NULL_LIST(mob.skillset.nm_viewing)
	on_levels_change()

//Called when a player is added as an antag and the antag datum processes the skillset.
/datum/skillset/proc/on_antag_initialize()
	admin_spawn = FALSE
	on_levels_change()

/datum/skillset/proc/on_levels_change()
	spawn_picker?.refresh_training_costs()
	owner?.mind?.chaos_oath?.update_favour_attribute(owner)
	update_verbs()
	update_special_effects()
	refresh_uis()

/datum/skillset/proc/update_special_effects()
	if(!owner)
		return
	for(var/singleton/hierarchy/skill/skill in GLOB.skills)
		skill.update_special_effects(owner, get_value(skill.type))

/datum/skillset/proc/obtain_from_client(datum/job/job, client/given_client, override = 0)
	if(!skills_transferable)
		return
	// Antagonists also spend their ordinary job budget at spawn. Do not reimport it mid-round.
	if(!override && owner.mind?.offered_spawn_skills && player_is_antag(owner.mind))
		return
	if(!given_client)
		return

	var/alt_title = job ? given_client.prefs.GetPlayerAltTitle(job) : null
	// A forced assignment can differ from the saved title. Offer the assigned budget in full.
	if(job?.title_training && owner.mind?.assigned_job == job && (owner.mind.role_alt_title || job.title) != alt_title)
		obtain_from_job(job)
		return job.training_pools(owner.mind.role_alt_title)
	var/allocation = given_client.prefs.skills_allocated[job] || list()
	admin_spawn = FALSE
	skill_list = list()
	var/list/remaining = job?.training_pools(alt_title)

	for(var/singleton/hierarchy/skill/S in GLOB.skills)
		var/min = job ? given_client.prefs.get_min_skill(job, S) : S.free_rank
		skill_list[S.type] = min + (allocation[S] || 0)
		if(job && allocation[S])
			remaining[S.training_pool()] -= given_client.prefs.get_level_cost(job, S, skill_list[S.type])
	on_levels_change()
	return remaining

/datum/skillset/proc/obtain_from_job(datum/job/job, alt_title)
	if(!job)
		return

	admin_spawn = FALSE
	skill_list = list()

	for(var/singleton/hierarchy/skill/S in GLOB.skills)
		skill_list[S.type] = job.get_min_skill(S, null, alt_title || owner?.mind?.role_alt_title)
	on_levels_change()

//Skill-related mob helper procs

/mob/proc/get_skill_value(skill_path)
	return skillset.get_value(skill_path)

// Percentage points for recoil and a relative percentage for contested grabs.
/mob/living/carbon/human/proc/vigor_control_bonus()
	return 0.75 * clamp(get_scaled_skill(SKILL_VIGOR) - SKILL_TRAINED, 0, SKILL_DEMIGOD - SKILL_TRAINED)

/mob/proc/can_read_seolite()
	if(isghost(src))
		return TRUE
	if(!mind || !skillset)
		return FALSE
	var/rank = get_scaled_training(SKILL_DEVICES)
	if(rank < SKILL_EXPERIENCED)
		return FALSE
	return mind.seolite_roll <= 20 + 15 * (rank - SKILL_EXPERIENCED)

/mob/proc/reset_skillset()
	qdel(skillset)
	var/new_type = initial(skillset)
	skillset = new new_type(src)
	var/datum/job/job = mind && SSjobs.get_by_title(mind.assigned_role)
	skillset.obtain_from_client(job, client)

// Use to perform skill checks
/mob/proc/skill_check(skill_path, needed)
	return get_skill_value(skill_path) >= needed

//Passing a list in format of 'skill = level_needed'
/mob/proc/skill_check_multiple(skill_reqs)
	for(var/skill in skill_reqs)
		. = skill_check(skill, skill_reqs[skill])
		if(!.)
			return

/mob/proc/get_skill_difference(skill_path, mob/opponent)
	return get_scaled_skill(skill_path) - opponent.get_scaled_skill(skill_path)

// A generic way of modifying times via skill values
/mob/proc/skill_delay_mult(skill_path, factor = 0.3)
	var/points = get_scaled_skill(skill_path)
	if(points <= SKILL_BASELINE || factor <= 0)
		return 1 + (SKILL_BASELINE - points) * factor
	var/static/list/times = list(1.6, 1.3, 1, 0.75, 0.55, 0.4, 0.3, 0.22, 0.17, 0.13, 0.07)
	return max(0.1, skill_curve(times, points) ** (factor / 0.3))

/mob/proc/atmos_service_time()
	var/static/list/times = list(5, 4, 4, 3, 3, 2, 2, 1)
	return skill_curve(times, get_scaled_skill(SKILL_ENGINES)) SECONDS

/mob/proc/skill_yield_mult(skill_path, full_yield_rank)
	return CLAMP01(1 - 0.05 * max(0, full_yield_rank - get_scaled_skill(skill_path)))


/**
 * Performs a do_after timer, with a modifier applied to the delay time based on the user's skill in the given skill path.
 *
 * **Parameters**
 * - `base_delay` Integer (Seconds) - Base delay for the timer. This is added to the final delay time.
 * - `skill_path` Path or list of paths (Subtypes of `/singleton/hierarchy/skill`; Any of `SKILL_*`) - The skill used to modify the delay time. If provided as a list, the skill that produces the smallest timer is used. Passed to `skill_delay_mult()`.
 * - `target` (Default `null`) - The atom being interacted with. Passed directly to `do_after()`.
 * - `factor` Float (Default `0.3`) - Modifier factor used to modify the delay applied to the action. Passed to `skill_delay_mult()`.
 * - `do_flags` Bitflag (Any of `DO_*`; Default `DO_PUBLIC_UNIQUE`) - Flags passed on to `do_after()`.
 *
 * Returns boolean. Whether or not the do after check passed.
 */
/mob/proc/do_skilled(base_delay, skill_path, atom/target = null, factor = 0.3, do_flags = DO_PUBLIC_UNIQUE)
	var/final_delay
	if (islist(skill_path))
		for (var/path as anything in skill_path)
			var/check_delay = skill_delay_mult(path, factor)
			if (isnull(final_delay) || check_delay < final_delay)
				final_delay = check_delay
	else
		final_delay = skill_delay_mult(skill_path, factor)
	final_delay *= base_delay
	return do_after(src, final_delay, target, do_flags)


// Incidental effects such as slipping keep their old odds at ordinary crew competence.
/mob/proc/skill_scaled_value(skill_path, base_value, cutoff = SKILL_MAX)
	var/points = get_scaled_skill(skill_path)
	if(points >= cutoff)
		return 0
	return round(base_value / (2 ** max(0, points - SKILL_BASELINE)))

// Skill checks use SKILL_BASIC even if the picker starts higher.
/mob/proc/skill_fail_chance(skill_path, fail_chance, no_more_fail = SKILL_MAX, factor = 1)
	var/points = get_scaled_skill(skill_path)
	if(points >= no_more_fail)
		return 0
	var/basic_chance = fail_chance * SKILL_BASIC_FAILURE_MULTIPLIER
	return clamp(round(basic_chance * 2 ** (factor * (SKILL_BASIC - points)), 0.1), 0, 100)

// One-off tasks retain the old risk below proficiency, with at least a 10% slip
// chance. At the threshold, 2d10 needs 5, then 3 one rank higher.
/mob/proc/skill_fail_prob(skill_path, fail_chance, no_more_fail = SKILL_MAX, factor = 1, dice = skill_roll())
	if(!fail_chance || no_more_fail <= SKILL_UNSKILLED)
		return FALSE
	var/score = get_attribute(skill_path)
	if(score >= RANK_SCORE(no_more_fail))
		return dice + attribute_roll_modifier(score) < 5 + attribute_roll_modifier(RANK_SCORE(no_more_fail))
	var/shortfall = (RANK_SCORE(no_more_fail) - score) / ATTRIBUTE_PER_RANK
	var/risk = max(10, skill_fail_chance(skill_path, fail_chance, no_more_fail, factor))
	// A Basic novice attempting specialist work should feel the missing ranks.
	if(shortfall > 1 && skill_path != SKILL_COMBAT && skill_path != SKILL_GUNS && skill_path != SKILL_VIGOR)
		risk = min(100, risk + min(50, (shortfall - 1) * 15))
	// The lower tail of 2d10 has 1, 3, 6, 10 ... outcomes out of 100.
	var/tail = min(risk, 100 - risk)
	var/steps = round((sqrt(1 + 8 * tail) - 1) / 2, 1)
	return dice < (risk <= 50 ? 2 + steps : 21 - steps)

// Show skills verb

/mob/living/verb/show_skills()
	set category = "Character"
	set name = "Show Own Skills"

	skillset.open_ui()

/mob/living/proc/spend_skill_points()
	set category = "Character"
	set name = "Spend Job Points"

	skillset.spawn_picker?.reopen_skills(src)

/datum/mind/var/offered_spawn_skills = FALSE

/datum/skillset/proc/start_job_skill_selection(datum/job/job, list/remaining)
	if(!job || !skills_transferable || !owner?.client || !owner.mind || owner.mind.assigned_job != job || owner.mind.offered_spawn_skills || spawn_picker)
		return
	owner.mind.offered_spawn_skills = TRUE
	if(job.drafted_only)
		obtain_from_job(job)
		remaining = job.training_pools(owner.mind.role_alt_title)
	var/list/limits = job.training_pools(owner.mind.role_alt_title)
	for(var/pool in limits)
		if(!isnum(remaining?[pool]) || remaining[pool] < 0 || remaining[pool] > limits[pool])
			return
	if(!remaining["Attributes"] && !remaining["Combat"] && !remaining["Skills"])
		return
	// Spawn skills shouldn't overwrite character preferences.
	var/datum/job/submap/away = job
	var/legend = istype(away) && away.roll_legend(owner)
	spawn_picker = new(owner.client.prefs.player_setup.categories_by_name["Occupation"])
	spawn_picker.begin_spawn_skills(src, job, remaining, legend)

/datum/skillset/proc/open_ui()
	if(!owner)
		return
	if(spawn_picker?.spawn_job?.drafted_only)
		spawn_picker.reopen_skills(owner)
		return
	if(!NM)
		NM = new nm_type(owner)
	NM.ui_interact(owner)

/datum/skillset/proc/refresh_uis()
	for(var/nano_module in nm_viewing)
		SSnano.update_uis(nano_module)
