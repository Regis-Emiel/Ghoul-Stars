//Holders/managers for nano_ui for the skill panel.

/datum/nano_module/skill_ui
	var/datum/skillset/skillset
	var/template = "skill_ui.tmpl"
	var/hide_unskilled = FALSE

/datum/nano_module/skill_ui/New(datum/host, topic_manager, datum/skillset/override)
	skillset = override
	if(!skillset && ismob(host))
		var/mob/M = host
		skillset = M.skillset
	if(skillset)
		LAZYADD(skillset.nm_viewing, src)
	..()

/datum/nano_module/skill_ui/Destroy()
	if(skillset)
		LAZYREMOVE(skillset.nm_viewing, src)
	skillset = null
	. = ..()

/datum/nano_module/skill_ui/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null, force_open = 1, datum/topic_state/state = GLOB.self_state)
	if(!skillset)
		return
	var/list/extra = get_data()
	var/list/data = skillset.get_nano_data(hide_unskilled, extra["can_choose"] ? src : null, extra["balances"], istype(src, /datum/nano_module/skill_ui/admin))
	data += extra

	ui = SSnano.try_update_ui(user, src, ui_key, ui, data, force_open)
	if (!ui)
		ui = new(user, src, ui_key, template, "Character Sheet", 760, 760, src, state = state)
		ui.set_initial_data(data)
		ui.open()

/datum/nano_module/skill_ui/Topic(href, href_list)
	if(..())
		return 1
	if(!skillset || !skillset.owner)
		return 1 // This probably means that we are being deleted but fielding badly timed user input or similar.

	if(href_list["spend_skill_points"])
		skillset.spawn_picker?.reopen_skills(usr)
		return 1

	if(href_list["toggle_hide_unskilled"])
		hide_unskilled = !hide_unskilled
		return 1

/datum/nano_module/skill_ui/proc/get_data()
	return list()

/datum/skillset/proc/get_nano_data(hide_unskilled, datum/nano_module/skill_ui/antag/picker, list/balances, admin = FALSE)
	. = list()
	.["name"] = owner.real_name
	.["job"] = owner.mind?.assigned_role || ""
	.["hide_unskilled"] = hide_unskilled
	if(admin)
		.["rank_guide"] = attribute_rank_guide()
	var/mob/living/carbon/human/H = owner
	if(istype(H))
		if(H.meal_until > world.time && H.attribute_modifiers?["meal"])
			.["meal_until"] = duration2stationtime(H.meal_until - world.time)
		if(H.drink_until > world.time && H.attribute_modifiers?["alcohol"])
			.["drink_until"] = duration2stationtime(H.drink_until - world.time)
	.["can_spend"] = spawn_picker?.can_edit_skills(owner)

	var/list/skill_data = list()
	if(!admin)
		var/list/groups = sheet_groups()
		for(var/pool in groups)
			var/list/rows = list()
			var/left = balances?[pool]
			for(var/path in groups[pool])
				rows += list(get_nano_row(GET_SINGLETON(path), picker, left))
			skill_data += list(list("name" = pool, "skills" = rows))
	if(picker)
		var/list/rows = list()
		for(var/singleton/hierarchy/skill/S in alphabetical_training_skills())
			if(!S.prerequisites)
				rows += list(get_nano_row(S, picker, balances?["Skills"]))
		skill_data += list(list("name" = "Skills", "skills" = rows))
		.["skills_by_cat"] = skill_data
		return .
	var/singleton/hierarchy/skill/skill = GET_SINGLETON(/singleton/hierarchy/skill)
	for(var/singleton/hierarchy/skill/V in skill.children)
		var/list/skill_cat = list()
		skill_cat["name"] = V.name
		var/list/skills_in_cat = list()
		for(var/singleton/hierarchy/skill/S in V.children)
			if(!admin && S.training_pool() != "Skills")
				continue
			if(hide_unskilled && owner.get_attribute(S.type) <= RANK_SCORE(SKILL_MIN))
				continue
			skills_in_cat += list(get_nano_row(S, admin = admin))
			for(var/singleton/hierarchy/skill/perk in S.children)
				if(!hide_unskilled || get_value(perk.type) > SKILL_MIN)
					skills_in_cat += list(get_nano_row(perk, admin = admin))
		if(length(skills_in_cat))
			skill_cat["skills"] = skills_in_cat
			skill_data += list(skill_cat)
	.["skills_by_cat"] = skill_data

/datum/skillset/proc/get_nano_row(singleton/hierarchy/skill/S, datum/nano_module/skill_ui/antag/picker, remaining, admin = FALSE)
	var/list/skill_item = list()
	skill_item["name"] = S.name
	var/value = get_value(S.type)
	skill_item["val"] = value
	var/score = owner.get_attribute(S.type)
	var/base = base_score(S.type)
	if(!admin)
		var/added = picker ? (picker.purchases[S] || 0) : 0
		var/trained = training_score(S.type)
		var/target = base + added
		var/shown = picker ? target : score
		var/modifier = attribute_roll_modifier(shown)
		skill_item["number"] = shown
		skill_item["modifier"] = "[modifier >= 0 ? "+" : ""][modifier]"
		skill_item["rank"] = attribute_rank_name(shown)
		skill_item["training_rank"] = attribute_rank_name(trained)
		skill_item["training"] = trained
		skill_item["changed"] = score != trained
		skill_item["live"] = score
		if(picker)
			var/price = picker.next_price(S, target)
			skill_item["stat_ref"] = "\ref[S]"
			skill_item["start"] = base
			skill_item["added"] = added
			skill_item["cost"] = price
			skill_item["pool"] = S.training_pool()
			skill_item["spent"] = picker.purchase_cost(S, base, added)
			skill_item["can_add"] = price && price <= remaining
		return skill_item
	var/bonus = attribute_roll_modifier(score)
	skill_item["score"] = "[attribute_rank_name(score)] [score] ([bonus >= 0 ? "+" : ""][bonus])"
	skill_item["base"] = base
	skill_item["changed"] = base != score
	skill_item["ref"] = "\ref[S.type]"
	skill_item["available"] = check_prerequisites(S.type)
	var/list/levels = list()
	for(var/i = SKILL_MIN, i <= S.training_cap, i++)
		var/list/level = list()
		level["blank"] = 0
		level["val"] = i
		level["name"] = attribute_rank_name(RANK_SCORE(i))
		level["selected"] = (i == value)
		levels += list(level)
	while(length(levels) < SKILL_MAX - SKILL_MIN + 1)
		levels += list(list("blank" = 1))
	skill_item["levels"] = levels
	return skill_item

/datum/skillset/proc/check_prerequisites(skill_type)
	var/singleton/hierarchy/skill/S = GET_SINGLETON(skill_type)
	if(!S.prerequisites)
		return TRUE
	for(var/prereq_type in S.prerequisites)
		if(!(get_value(prereq_type) >= S.prerequisites[prereq_type]))
			return FALSE
	return TRUE

/*
The generic antag version.
*/
/datum/nano_module/skill_ui/antag
	template = "skill_ui_antag.tmpl"
	var/attribute_budget = 2
	var/combat_budget = 2
	var/budget = 2
	var/list/purchases = list()
	var/review = FALSE
	var/revision = 1

/datum/nano_module/skill_ui/antag/station
	attribute_budget = 1
	combat_budget = 1

/datum/nano_module/skill_ui/antag/rene
	attribute_budget = 1
	combat_budget = 1

/datum/nano_module/skill_ui/antag/station/offstation
	attribute_budget = 2
	combat_budget = 2

/datum/skill_buff/antag
	limit = 1

/datum/nano_module/skill_ui/antag/proc/can_choose()
	var/mob/M = skillset?.owner
	return M && M.skillset == skillset && skillset.NM == src && skillset.skills_transferable && M.mind?.current == M && !M.too_many_buffs(/datum/skill_buff/antag)

/datum/nano_module/skill_ui/antag/proc/pool_budget(pool)
	switch(pool)
		if("Attributes")
			return attribute_budget
		if("Combat")
			return combat_budget
	return budget

// Only one pool can discount a step that would otherwise exceed its entire allowance.
/datum/nano_module/skill_ui/antag/proc/can_discount(singleton/hierarchy/skill/S)
	for(var/singleton/hierarchy/skill/other in purchases)
		if(other == S)
			continue
		if(other.training_pool() == S.training_pool() || other.point_price(skillset.base_score(other.type)) > pool_budget(other.training_pool()))
			return FALSE
	return TRUE

/datum/nano_module/skill_ui/antag/proc/next_price(singleton/hierarchy/skill/S, score)
	if(!S.trainable || score >= RANK_SCORE(S.training_cap))
		return 0
	var/price = S.point_price(score)
	return !purchases[S] && can_discount(S) ? min(price, pool_budget(S.training_pool())) : price

/datum/nano_module/skill_ui/antag/proc/purchase_cost(singleton/hierarchy/skill/S, start, count)
	var/cost = S.training_cost(start, start + count)
	return count == 1 && can_discount(S) ? min(cost, pool_budget(S.training_pool())) : cost

/datum/nano_module/skill_ui/antag/proc/remaining_points(pool = "Skills")
	. = pool_budget(pool)
	for(var/entry in purchases)
		var/singleton/hierarchy/skill/S = entry
		var/count = purchases[entry]
		if(!(entry in GLOB.skills) || !S.trainable || S.prerequisites || !isnum(count) || count <= 0 || round(count) != count)
			return -1
		var/start = skillset.base_score(S.type)
		if(start + count > RANK_SCORE(S.training_cap))
			return -1
		if(S.training_pool() == pool)
			. -= purchase_cost(S, start, count)

// Prices always follow permanent training. Equipment and drains cannot discount a purchase.
/datum/nano_module/skill_ui/antag/proc/change_point(singleton/hierarchy/skill/S, delta)
	if(!can_choose() || review || !(S in GLOB.skills) || S.prerequisites || (delta != 1 && delta != -1))
		return FALSE
	var/count = purchases[S] || 0
	var/score = skillset.base_score(S.type) + count
	if(delta > 0)
		var/price = next_price(S, score)
		if(price <= 0 || price > remaining_points(S.training_pool()))
			return FALSE
	else if(!count)
		return FALSE
	if(count + delta)
		purchases[S] = count + delta
	else
		purchases -= S
	return TRUE

/datum/nano_module/skill_ui/antag/proc/valid_purchase(list/balances)
	if(!length(purchases))
		return FALSE
	for(var/pool in list("Attributes", "Combat", "Skills"))
		var/left = balances ? balances[pool] : remaining_points(pool)
		if(left < 0)
			return FALSE
	return TRUE

/datum/nano_module/skill_ui/antag/proc/commit()
	if(!review || !can_choose() || !valid_purchase())
		return FALSE
	var/list/buff = list()
	for(var/singleton/hierarchy/skill/S in purchases)
		buff[S.type] = purchases[S] / ATTRIBUTE_PER_RANK
	if(!skillset.owner.buff_skill(buff, buff_type = /datum/skill_buff/antag))
		return FALSE
	purchases.Cut()
	review = FALSE
	return TRUE

/datum/nano_module/skill_ui/antag/get_data()
	. = ..()
	.["can_choose"] = can_choose()
	var/list/balances = list("Attributes" = remaining_points("Attributes"), "Combat" = remaining_points("Combat"), "Skills" = remaining_points())
	.["balances"] = balances
	.["attribute_budget"] = attribute_budget
	.["combat_budget"] = combat_budget
	.["budget"] = budget
	.["review"] = review
	.["revision"] = revision
	.["pending"] = valid_purchase(balances)

/datum/nano_module/skill_ui/antag/Topic(href, href_list)
	if(..())
		return 1
	if(!skillset || skillset.owner != usr || skillset.NM != src || !usr.mind || !player_is_antag(usr.mind, include_pending = FALSE))
		return 1
	if(href_list["admin_reset"])
		if(usr.client && !can_choose())
			usr.client.adminhelp("I am requesting an antag skill selection reset.")
		return 1
	if(!can_choose() || href_list["revision"] != "[revision]")
		return 1
	if(href_list["adjust"] && !review)
		var/singleton/hierarchy/skill/S = locate(href_list["adjust"])
		if(!istype(S) || !(href_list["delta"] in list("1", "-1")) || !change_point(S, text2num(href_list["delta"])))
			return 1
	else if(href_list["review"] && valid_purchase())
		review = TRUE
	else if(href_list["edit"])
		review = FALSE
	else if(href_list["submit"])
		commit()
	revision++
	skillset.refresh_uis()
	return 1

/*
Admin version, with debugging options.
*/
/datum/nano_module/skill_ui/admin
	template = "skill_ui_admin.tmpl"

/datum/nano_module/skill_ui/admin/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null, force_open = 1, datum/topic_state/state = GLOB.admin_state)
	..() //Uses different default state.

/datum/nano_module/skill_ui/admin/get_data()
	. = ..()
	.["antag_buff"] = length(skillset.owner.fetch_buffs_of_type(/datum/skill_buff/antag))
	.["antag"] = skillset.owner && skillset.owner.mind && player_is_antag(skillset.owner.mind)

/datum/nano_module/skill_ui/admin/Topic(href, href_list)
	if(..())
		return 1
	if(href_list["close"]) // This is called when the window is closed; we've signed up to get notified of it.
		qdel(src)
		return 1
	if(!isadmin(usr))
		return 1

	if(href_list["reset_antag"])
		for(var/datum/skill_buff/buff in skillset.owner.fetch_buffs_of_type(/datum/skill_buff/antag))
			buff.remove()
		log_and_message_admins("SKILLS: [key_name_admin(skillset.owner)] has been granted a reset of antag skills.")
		return 1
	if(href_list["reset_buffs"])
		for(var/source in skillset.owner.attribute_modifiers?.Copy())
			skillset.owner.remove_attribute_modifier(source)
		for(var/datum/skill_buff/buff in skillset.owner.fetch_buffs_of_type(/datum/skill_buff))
			buff.remove()
		log_and_message_admins("SKILLS: All skill buffs have been removed from [key_name_admin(skillset.owner)].")
		return 1
	if(href_list["reset_hard"])
		log_and_message_admins("SKILLS: The skillset of [key_name_admin(skillset.owner)] has been reset.")
		skillset.owner.reset_skillset() // This will delete the NM and wipe all references.
		return 1
	if(href_list["prefs"])
		var/my_client = skillset.owner.client
		if(!my_client)
			to_chat(usr, "Mob client not found.")
			return 1
		var/datum/job/job = skillset.owner.mind && SSjobs.get_by_title(skillset.owner.mind.assigned_role)
		if(!job)
			to_chat(usr, "Valid job not found.")
			return 1
		skillset.obtain_from_client(job, my_client)
		log_and_message_admins("SKILLS: The job skills for [key_name_admin(skillset.owner)] have been imported.")
		return 1
	if(href_list["antag"])
		var/datum/antagonist/antag = skillset.owner.mind && player_is_antag(skillset.owner.mind)
		if(!antag)
			to_chat(usr, "Mob lacks valid antag status.")
			return 1
		if(!istype(antag.skill_setter))
			to_chat(usr, "Antag has no skill setter assigned.")
			return 1
		antag.skill_setter.initialize_skills(skillset)
		log_and_message_admins("SKILLS: The antag skills for [key_name_admin(skillset.owner)] have been re-initialized.")
		return 1
	if(href_list["refresh"])
		skillset.refresh_uis()
		return 1

	if(href_list["adjust_score"])
		var/skill_type = locate(href_list["skill"])
		if(!ispath(skill_type, /singleton/hierarchy/skill))
			return 1
		var/mob/target = skillset.owner
		var/source = "admin_score_[skill_type]"
		var/list/old = target.attribute_modifiers?[source]
		var/delta = input(usr, "Score adjustment in points. Enter 0 to remove.", "Attribute adjustment", old?[skill_type] || 0) as null|num
		if(isnull(delta) || !isadmin(usr) || !skillset || skillset.owner != target || target.skillset != skillset)
			return 1
		delta = clamp(round(delta), -29, 29)
		target.set_attribute_modifier(source, delta ? list(skill_type = delta) : null)
		log_and_message_admins("SKILLS: [key_name_admin(target)] [skill_type] adjustment set to [delta].")
		return 1

	if(href_list["value_hit"])
		var/skill_type = locate(href_list["skill"])
		if(!ispath(skill_type, /singleton/hierarchy/skill))
			return 1
		var/singleton/hierarchy/skill/S = GET_SINGLETON(skill_type)
		if(!(S in GLOB.skills))
			return 1
		var/new_val = sanitize_integer(text2num(href_list["value_hit"]), SKILL_MIN, S.training_cap, SKILL_MIN)
		var/old_val = skillset.get_value(skill_type)
		if(new_val == old_val)
			return 1
		var/datum/skill_buff/admin/buff
		var/buffs = skillset.owner.fetch_buffs_of_type(/datum/skill_buff/admin, 0)
		if(length(buffs))
			buff = buffs[1]
		if(buff)
			buff.change_value(skill_type, new_val)
		else
			var/buff_list = list()
			buff_list[skill_type] = new_val - old_val
			skillset.owner.buff_skill(buff_list, buff_type = /datum/skill_buff/admin)
		log_and_message_admins("SKILLS: The skill values of [key_name_admin(skillset.owner)] have been altered.")
		return 1

/datum/skill_buff/admin
	limit = 1

/datum/skill_buff/admin/proc/change_value(skill_type, new_value)
	var/old_value = skillset.get_value(skill_type)
	buffs[skill_type] = new_value - old_value + buffs[skill_type]
	skillset.on_levels_change()
