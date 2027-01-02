#define ROUND_PLAN_FILE "data/next_round_plan.sav"

/datum/controller/subsystem/ticker
	var/list/round_plan
	var/list/playable_submaps = list()
	var/list/preferred_site_templates
	var/round_sites_generated = FALSE
	var/loading_lobby_planet = FALSE
	var/loading_lobby_sites = FALSE
	var/lobby_sites_failed = FALSE
	var/lobby_estimate = 0
	var/lobby_mode_tag
	var/list/lobby_mode_choices
	var/round_population = 0
	var/round_playable_budget = 0
	var/round_budget_spent = 0

/datum/controller/subsystem/ticker/proc/can_prepare_lobby_sites()
	if(!round_progressing || round_test_population || lobby_estimate || loading_lobby_sites || round_sites_generated || lobby_sites_failed)
		return FALSE
	if(pregame_timeleft <= 0)
		return FALSE
	if(round_plan?["kind"] == "Fixed")
		// Check volunteers when terrain is ready. Even an unsuccessful roll sets round_population.
		return !loading_lobby_planet && !round_population && round_plan["population"] > 0
	if(round_plan && round_plan["kind"] != "Auto")
		return FALSE
	return pregame_timeleft <= min(2 MINUTES, config.pre_game_time SECONDS * 2 / 3)

/datum/controller/subsystem/ticker/proc/prepare_lobby_sites(terrain_only = FALSE)
	set waitfor = FALSE
	if(loading_lobby_sites || round_sites_generated || lobby_sites_failed)
		return
	if(terrain_only)
		if(loading_lobby_planet || round_plan?["kind"] == "Manual" || !GLOB.using_map.use_overmap || !GLOB.using_map.num_exoplanets || GLOB.using_map.prepared_planets)
			return
		loading_lobby_planet = TRUE
	else
		loading_lobby_sites = TRUE

	world.sleep_offline = FALSE
	var/exception/failure
	try
		if(terrain_only)
			sleep(world.tick_lag)
			GLOB.using_map.prepare_planet_surfaces()
		else
			choose_gamemode(TRUE)
	catch(var/exception/error)
		failure = error
		lobby_sites_failed = TRUE
		round_progressing = FALSE
		message_admins("Map preparation failed. Restart the server to regenerate the map.")
	if(terrain_only)
		loading_lobby_planet = FALSE
	else
		loading_lobby_sites = FALSE
	world.sleep_offline = !loading_lobby_planet && !loading_lobby_sites
	if(failure)
		throw failure

/datum/controller/subsystem/ticker/proc/auto_budget_for(population)
	return 3 + round((max(11, population) - 11) / 2)

/datum/controller/subsystem/ticker/proc/estimate_auto_turnout(connected)
	return max(11, connected + 2)

/datum/controller/subsystem/ticker/proc/load_round_plan()
	if(fexists(ROUND_PLAN_FILE))
		var/savefile/plan_file = new(ROUND_PLAN_FILE)
		plan_file["plan"] >> round_plan
		if(plan_file["auto_delay"])
			round_progressing = FALSE
			plan_file["auto_delay"] << null
		// Keep Manual for lobby retries in this world only.
		if(round_plan?["kind"] == "Manual")
			plan_file["plan"] << null

/datum/controller/subsystem/ticker/proc/pending_auto_delay()
	if(!fexists(ROUND_PLAN_FILE))
		return FALSE
	var/savefile/plan_file = new(ROUND_PLAN_FILE)
	return !!plan_file["auto_delay"]

/datum/controller/subsystem/ticker/proc/set_auto_delay(enabled)
	var/savefile/plan_file = new(ROUND_PLAN_FILE)
	plan_file["auto_delay"] << enabled

/datum/controller/subsystem/ticker/proc/pending_round_plan()
	if(!fexists(ROUND_PLAN_FILE))
		return
	var/savefile/plan_file = new(ROUND_PLAN_FILE)
	var/list/pending
	plan_file["plan"] >> pending
	return pending

/datum/controller/subsystem/ticker/proc/save_round_plan(list/plan, list/original)
	// A second admin may have saved or consumed the plan while the prompts were open.
	var/list/pending = pending_round_plan()
	if(isnull(pending) != isnull(original) || pending?["saved_at"] != original?["saved_at"])
		return FALSE
	var/savefile/plan_file = new(ROUND_PLAN_FILE)
	plan_file["plan"] << plan
	return TRUE

/datum/controller/subsystem/ticker/proc/consume_round_plan()
	if(!round_plan || round_plan["kind"] == "Manual")
		return
	var/savefile/plan_file = new(ROUND_PLAN_FILE)
	var/list/pending
	plan_file["plan"] >> pending
	if(pending?["saved_at"] == round_plan["saved_at"])
		plan_file["plan"] << null

/datum/controller/subsystem/ticker/proc/away_budget_for(population)
	if(population <= 25)
		return max(0, population - 22)
	if(population <= 35)
		return 3 + round((population - 25) * 7 / 10)
	return 10 + round((population - 35) / 2)

/datum/controller/subsystem/ticker/proc/playable_templates()
	var/list/templates = list()
	for(var/template_name in SSmapping.map_templates)
		var/datum/map_template/ruin/template = SSmapping.map_templates[template_name]
		if(istype(template) && template.playable_archetype)
			templates[template.playable_archetype] = template
	return templates

/datum/controller/subsystem/ticker/proc/template_slot_count(datum/map_template/ruin/template)
	var/singleton/submap_archetype/archetype = GET_SINGLETON(template.playable_archetype)
	return archetype.roster_cost()

/datum/controller/subsystem/ticker/proc/mode_allows_extra_site(datum/game_mode/candidate, archetype)
	return candidate.config_tag == "extended" || archetype == /singleton/submap_archetype/playablecolony2 || (archetype in candidate.optional_playable_sites)

/datum/controller/subsystem/ticker/proc/available_round_sites()
	var/list/sites = list()
	for(var/datum/submap/site as anything in SSmapping.submaps)
		if(site.playable_slot_count())
			sites[site.archetype.type] = site
	return sites

/datum/controller/subsystem/ticker/proc/has_required_sites(datum/game_mode/candidate, list/sites)
	if(candidate.config_tag == MODE_TZEENTCH)
		var/datum/map_template/ruin/away_site/meatstation/lab = SSmapping.away_sites_templates["Relic Station"]
		if(!lab || (round_sites_generated && !lab.loaded))
			return FALSE
	for(var/archetype in candidate.required_playable_sites)
		if(!sites[archetype])
			return FALSE
	return TRUE

// Try each combination once. The shuffled order breaks ties between equally full rosters.
/datum/controller/subsystem/ticker/proc/fit_extra_sites(list/costs, budget, list/reserved, list/selection, first = 1)
	var/best = 0
	for(var/i = first, i <= length(costs), i++)
		var/datum/map_template/ruin/template = costs[i]
		var/spent = costs[template]
		if(spent > budget || template.conflicts_with_sites(reserved))
			continue
		var/list/rest = list()
		if(spent < budget)
			spent += fit_extra_sites(costs, budget - spent, reserved + template.type, rest, i + 1)
		if(spent <= best)
			continue
		selection.Cut()
		selection += template
		selection += rest
		best = spent
		if(best == budget)
			break
	return best

/datum/controller/subsystem/ticker/proc/choose_extra_sites(datum/game_mode/candidate, list/templates, list/reserved, list/available)
	var/list/costs = list()
	var/list/others = list()
	for(var/archetype in shuffle(templates))
		var/datum/map_template/ruin/template = templates[archetype]
		if((template.type in reserved) || !mode_allows_extra_site(candidate, archetype))
			continue
		var/datum/submap/site = available?[archetype]
		if(islist(available) && !site)
			continue
		var/slots = site ? site.playable_slot_count() : template_slot_count(template)
		if(!slots)
			continue
		if(!site || (template.type in preferred_site_templates))
			costs[template] = slots
		else
			others[template] = slots
	costs += others
	var/list/selection = list()
	fit_extra_sites(costs, round_playable_budget - round_budget_spent, reserved, selection)
	return selection

/datum/controller/subsystem/ticker/proc/prepare_round_sites(datum/game_mode/candidate, preload = FALSE, list/planned_sites)
	var/list/templates = playable_templates()
	var/list/manual_extras = list()
	var/list/required_sites = candidate.required_playable_sites || list()
	var/manual = round_plan?["kind"] == "Manual"
	var/required_slots = 0
	playable_submaps = list()
	round_budget_spent = candidate.playable_budget_cost
	preferred_site_templates = list()
	for(var/archetype in required_sites)
		var/datum/map_template/ruin/template = templates[archetype]
		if(!template || !template_slot_count(template) || template.conflicts_with_sites(preferred_site_templates))
			message_admins("Required playable site [archetype] is unavailable for [candidate.name].")
			return FALSE
		required_slots += template_slot_count(template)
		preferred_site_templates += template.type
	if(required_slots > candidate.playable_budget_cost)
		message_admins("[candidate.name]'s required sites exceed its declared budget.")
		return FALSE

	// Relic Station has no public job slots. Reserve the site separately from the draft.
	var/datum/map_template/ruin/away_site/meatstation/lab_site
	if(candidate.config_tag == MODE_TZEENTCH)
		lab_site = SSmapping.away_sites_templates["Relic Station"]
		if(!lab_site)
			return FALSE
		preferred_site_templates |= lab_site.type

	if(manual)
		for(var/archetype in round_plan["sites"])
			if(archetype in required_sites)
				continue
			var/datum/map_template/ruin/template = templates[archetype]
			if(template && template.conflicts_with_sites(preferred_site_templates))
				message_admins("Skipped [template.name] because it conflicts with an earlier site in the round plan.")
				continue
			manual_extras |= archetype
			if(template)
				preferred_site_templates |= template.type
	else if(!round_sites_generated)
		for(var/datum/map_template/ruin/template in choose_extra_sites(candidate, templates, preferred_site_templates))
			preferred_site_templates += template.type
	else if(planned_sites)
		preferred_site_templates |= planned_sites

	if(!round_sites_generated)
		// Auto can reserve the roster on time while terrain is still being laid.
		UNTIL(!loading_lobby_planet)
		if(lobby_sites_failed)
			return FALSE
		if(!preload)
			to_world(SPAN_INFO("Preparing the round."))
		var/started = Uptime()
		GLOB.using_map.build_away_sites(preferred_site_templates)
		var/phase = preload ? (manual ? "pre-lobby" : "lobby") : "post-countdown"
		log_world("Round setup: [phase] map loading took [(Uptime() - started) / 10]s.")
		round_sites_generated = TRUE
	if(preload)
		round_budget_spent = 0
		return TRUE
	if(lab_site && !lab_site.loaded)
		return FALSE
	if(GLOB.using_map.failed_paired_site)
		return FALSE

	var/list/available = available_round_sites()
	for(var/archetype in required_sites)
		var/datum/submap/site = available[archetype]
		if(!site)
			message_admins("Required playable site [archetype] failed to generate for [candidate.name].")
			return FALSE
		playable_submaps += site
	for(var/archetype in manual_extras)
		var/datum/submap/site = available[archetype]
		if(site)
			playable_submaps += site
			round_budget_spent += site.playable_slot_count()
		else
			message_admins("Selected playable site [archetype] is unavailable.")
	return TRUE

/datum/controller/subsystem/ticker/proc/draft_round_sites(datum/game_mode/candidate, list/lobby)
	// Required and manually selected sites must succeed.
	for(var/datum/submap/site as anything in playable_submaps)
		if(!site.archetype.draft_crew(site, lobby))
			return "Unable to draft crew for [site.name]."
	if(round_plan?["kind"] == "Manual" || round_budget_spent >= round_playable_budget)
		return

	var/list/templates = playable_templates()
	var/list/available = available_round_sites()
	var/list/reserved = list()
	for(var/archetype in candidate.required_playable_sites)
		var/datum/map_template/ruin/template = templates[archetype]
		reserved += template.type
	while(length(available))
		var/list/selection = choose_extra_sites(candidate, templates, reserved, available)
		if(!length(selection))
			break
		for(var/datum/map_template/ruin/template in selection)
			var/datum/submap/site = available[template.playable_archetype]
			available -= template.playable_archetype
			if(!site.archetype.draft_crew(site, lobby))
				message_admins("Skipped [site.name] because its crew could not be drafted.")
				// Refill from the remaining generated sites without redrafting anyone.
				break
			playable_submaps += site
			reserved += template.type
			round_budget_spent += site.playable_slot_count()

/datum/controller/subsystem/ticker/proc/handcrafted_dungeons()
	var/list/dungeons = list()
	if(GLOB.using_map.use_overmap && GLOB.using_map.num_exoplanets)
		for(var/template_name in SSmapping.map_templates)
			var/datum/map_template/ruin/entrance = SSmapping.map_templates[template_name]
			if(istype(entrance) && entrance.handcrafted_dungeon)
				dungeons["[entrance.handcrafted_dungeon] (planet dungeon)"] = entrance.name
	return dungeons

/datum/admins/proc/set_next_round()
	set name = "Set Next Round"
	set category = "Round Management"

	if(!check_rights(R_ADMIN))
		return

	var/client/admin = usr.client
	var/list/original = SSticker.pending_round_plan()
	var/current = "No plan queued."
	if(original)
		current = "Queued for restart: [original["kind"]]"
		if(original["mode"])
			current += " ([SSticker.mode_names[original["mode"]] || original["mode"]], [length(original["sites"])] extra sites)"
		if(original["dungeon"])
			current += ", [original["dungeon"]]"
		if(original["population"])
			current += " ([original["population"]] players)"
		current += ", [original["planet"] || "random planet"]."
	var/selection = input(admin, "[current]\nExit or cancel at any step to leave the plan unchanged.", "Set Next Round", "Exit") as null|anything in list("Exit", "Auto", "Fixed", "Manual")
	if(!selection || selection == "Exit")
		return
	var/list/plan = list("kind" = selection)
	var/list/extra_names = list()
	if(GLOB.using_map.use_overmap && GLOB.using_map.num_exoplanets)
		var/list/choices = GLOB.using_map.round_planet_types()
		var/previous = original?["planet"]
		var/planet = input(admin, "Choose the first planet for the next restart.", "Set Next Round", (previous && choices[previous]) ? previous : "Random") as null|anything in (list("Random", "Exit") + choices)
		if(!planet || planet == "Exit")
			return
		if(choices[planet])
			plan["planet"] = planet
	if(selection == "Fixed")
		var/expected = input(admin, "How many players do you expect to attend the next round?", "Set Next Round", 35) as null|num
		if(isnull(expected) || expected < 1)
			return
		plan["population"] = round(expected)
	if(selection == "Manual")
		var/list/modes = list()
		for(var/tag in SSticker.mode_tags)
			var/datum/game_mode/candidate = SSticker.mode_cache[tag]
			if(candidate.round_plan_enabled && !(tag in config.disallowed_modes))
				modes[candidate.name] = tag
		var/mode_name = input(admin, "Pick the game mode.", "Set Next Round") as null|anything in (list("Exit") + modes)
		if(!mode_name || mode_name == "Exit")
			return
		plan["mode"] = modes[mode_name]
		var/datum/game_mode/chosen = SSticker.mode_cache[plan["mode"]]
		var/list/templates = SSticker.playable_templates()
		var/list/dungeons = SSticker.handcrafted_dungeons()
		var/list/extras = list()
		var/list/planned_types = list()
		for(var/archetype in chosen.required_playable_sites)
			var/datum/map_template/ruin/template = templates[archetype]
			if(template)
				planned_types |= template.type
		while(TRUE)
			var/list/options = list()
			for(var/archetype in templates)
				var/datum/map_template/ruin/template = templates[archetype]
				if((template.type in planned_types) || template.conflicts_with_sites(planned_types))
					continue
				var/slots = SSticker.template_slot_count(template)
				if(slots)
					var/label = archetype == /singleton/submap_archetype/chaoscolony ? "6 slots, [slots] points" : "[slots] slots"
					options["[template.name] ([label])"] = archetype
			if(!length(options) && !length(dungeons))
				break
			var/site_name = input(admin, "Optional sites. A selected dungeon bypasses its spawn roll on the first planet with room. Select Done to continue or Exit to discard the plan.", "Set Next Round") as null|anything in (list("Done", "Exit") + options + dungeons)
			if(!site_name || site_name == "Exit")
				return
			if(site_name == "Done")
				break
			if(dungeons[site_name])
				plan["dungeon"] = dungeons[site_name]
				extra_names += site_name
				dungeons.Cut()
				continue
			var/datum/map_template/ruin/extra = templates[options[site_name]]
			extras += extra.playable_archetype
			extra_names += extra.playable_archetype == /singleton/submap_archetype/chaoscolony ? "[extra.name] (adds a Bloodpact draft)" : extra.name
			planned_types += extra.type
		plan["sites"] = extras
	if(!check_rights(R_ADMIN, TRUE, admin))
		return
	var/summary = selection
	if(selection == "Fixed")
		var/expected = plan["population"]
		var/away_slots = SSticker.away_budget_for(expected)
		summary += " ([expected] expected players, up to [away_slots] playable points including the mode cost)"
	else if(selection == "Manual")
		summary += " ([SSticker.mode_names[plan["mode"]]]). Extra sites: [length(extra_names) ? english_list(extra_names) : "none"]. Applies to one restart, even if setup fails."
	if(GLOB.using_map.use_overmap && GLOB.using_map.num_exoplanets)
		summary += " Planet: [plan["planet"] || "Random"]."
	if(SSticker.round_test_population)
		summary += " Test override is active ([SSticker.round_test_population] players, Exploration disabled)."
	var/confirmation = input(admin, "[current]\n\nSave this plan for the next restart?\n[summary]", "Set Next Round", "Cancel") as null|anything in list("Cancel", "Save")
	if(confirmation != "Save" || !check_rights(R_ADMIN, TRUE, admin))
		return
	plan["saved_at"] = "[world.realtime]-[world.time]-[rand(1, 1000000)]"
	if(!SSticker.save_round_plan(plan, original))
		to_chat(admin, SPAN_WARNING("The queued plan changed while you were editing it. Nothing was saved. Reopen Set Round to review the current plan."))
		return
	log_and_message_admins("set the next round to [summary].", admin.mob)

#undef ROUND_PLAN_FILE
