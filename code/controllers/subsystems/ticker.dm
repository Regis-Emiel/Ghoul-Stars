SUBSYSTEM_DEF(ticker)
	name = "Ticker"
	wait = 10
	priority = SS_PRIORITY_TICKER
	init_order = SS_INIT_TICKER
	flags = SS_NO_TICK_CHECK | SS_KEEP_TIMING
	runlevels = RUNLEVELS_PREGAME | RUNLEVELS_GAME

	var/last_playtime_tick
	var/pregame_timeleft
	var/start_ASAP = FALSE          //the game will start as soon as possible, bypassing all pre-game nonsense
	var/list/gamemode_vote_results  //Will be a list, in order of preference, of form list(config_tag = number of votes).
	var/bypass_gamemode_vote = 0    //Intended for use with admin tools. Will avoid voting and ignore any results.

	var/master_mode = "extended"    //The underlying game mode (so "secret" or the voted mode). Saved to default back to previous round's mode in case the vote failed. This is a config_tag.
	var/datum/game_mode/mode        //The actual gamemode, if selected.
	var/round_progressing = 1       //Whether the lobby clock is ticking down.
	var/tides_of_the_warp = 0

	var/list/bad_modes = list()     //Holds modes we tried to start and failed to.
	var/revotes_allowed = 0         //How many times a game mode revote might be attempted before giving up.

	var/end_game_state = END_GAME_NOT_OVER
	var/delay_end = 0               //Can be set true to postpone restart.
	var/delay_notified = 0          //Spam prevention.
	var/restart_timeout = 1 MINUTE

	var/list/minds = list()         //Minds of everyone in the game.
	var/list/antag_pool = list()
	var/looking_for_antags = 0

	var/secret_force_mode = "secret"

	///Set to TRUE when an admin forcefully ends the round.
	var/forced_end = FALSE

	var/skip_requirement_checks = FALSE

	var/round_test_population = 0

	var/static/list/mode_tags = list()

	var/static/list/mode_names = list()

	var/static/list/mode_cache = list()

	var/static/list/mode_probabilities = list()

	var/static/list/votable_modes = list()

	/// True when the game is over.
	var/static/game_over = FALSE


/datum/controller/subsystem/ticker/Initialize(start_uptime)
	pregame_timeleft = config.pre_game_time SECONDS
	build_mode_cache()
	// Character setup runs before the enabled modes are known.
	for(var/key in SScharacter_setup.preferences_datums)
		var/datum/preferences/prefs = SScharacter_setup.preferences_datums[key]
		var/datum/category_group/roles = prefs.player_setup?.categories_by_name["Roles"]
		var/datum/category_item/player_setup_item/antagonism/candidacy/item = roles?.items_by_name["Candidacy"]
		item?.sanitize_character()
#ifndef UNIT_TEST
	load_round_plan()
	if(!round_sites_generated && !Master.current_runlevel && round_plan?["kind"] == "Manual")
		var/datum/game_mode/planned = pick_mode(round_plan["mode"])
		if(planned?.round_plan_enabled && !(planned.config_tag in config.disallowed_modes))
			prepare_round_sites(planned, TRUE)
		else
			GLOB.using_map.prepare_planet_surfaces()
#endif
	to_world(SPAN_INFO("<B>Welcome aboard the Dauntless.</B>"))
	if(round_progressing)
		to_world("Prepare your character and select Ready. The round begins in [round(pregame_timeleft/10)] seconds.")
	else
		to_world("Prepare your character and select Ready. The lobby countdown is paused.")


/datum/controller/subsystem/ticker/fire(resumed, no_mc_tick)
	switch(GAME_STATE)
		if(RUNLEVEL_LOBBY)
			pregame_tick()
		if(RUNLEVEL_SETUP)
			setup_tick()
		if(RUNLEVEL_GAME)
			playing_tick()
		if(RUNLEVEL_POSTGAME)
			post_game_tick()


/datum/controller/subsystem/ticker/proc/build_mode_cache()
	mode_tags = list()
	mode_names = list()
	mode_cache = list()
	mode_probabilities = list()
	for (var/datum/game_mode/mode as anything in subtypesof(/datum/game_mode))
		var/tag = initial(mode.config_tag)
		if (!tag)
			continue
		mode_cache[tag] = (mode = new mode)
		if (tag in mode_tags)
			continue
		mode_tags += tag
		mode_names[tag] = mode.name
		mode_probabilities[tag] = mode.round_plan_enabled ? (tag == "extended" ? 1 : 2) : 0
		if (mode.votable)
			votable_modes += tag
	votable_modes -= config.disallowed_modes
	for (var/key in config.probabilities)
		mode_probabilities[key] = config.probabilities[key]


// Split only after eligibility checks, including on a setup retry.
/datum/controller/subsystem/ticker/proc/share_mode_weights(list/weights)
	var/list/counts = list()
	for(var/tag in weights)
		var/datum/game_mode/option = mode_cache[tag]
		if(option.round_plan_family)
			counts[option.round_plan_family]++
	for(var/tag in weights)
		var/datum/game_mode/option = mode_cache[tag]
		if(option.round_plan_family)
			weights[tag] /= counts[option.round_plan_family]
	return weights


/datum/controller/subsystem/ticker/proc/get_runnable_modes()
	var/list/lobby_players = lobby_players()
	var/list/result = list()
	for (var/tag in mode_cache)
		var/datum/game_mode/mode = mode_cache[tag]
		if (mode_probabilities[tag] > 0 && !mode.check_startable(lobby_players))
			result[tag] = mode_probabilities[tag]
	return share_mode_weights(result)


/datum/controller/subsystem/ticker/proc/pick_mode(mode_name)
	if (!mode_name)
		return
	for (var/tag in SSticker.mode_cache)
		var/datum/game_mode/M = SSticker.mode_cache[tag]
		if (M.config_tag == mode_name)
			return M


/datum/controller/subsystem/ticker/proc/lobby_time_remaining()
	if(round_progressing && last_fire)
		return pregame_timeleft - (world.time - last_fire)
	return pregame_timeleft


/datum/controller/subsystem/ticker/proc/pregame_tick()
	if(start_ASAP)
		start_now()
		return
	// Generating an empty server's map must not spend its lobby countdown.
	if((loading_lobby_planet || loading_lobby_sites) && !length(GLOB.clients))
		return
	pregame_timeleft = lobby_time_remaining()
	if(round_progressing && pregame_timeleft <= 0)
		begin_setup()
		return
#ifndef UNIT_TEST
	if(can_prepare_lobby_sites() && length(lobby_players()))
		prepare_lobby_sites()
#endif


/datum/controller/subsystem/ticker/proc/begin_setup()
	Master.SetRunLevel(RUNLEVEL_SETUP)
	for(var/mob/new_player/player in GLOB.player_list)
		player.new_player_panel()


/datum/controller/subsystem/ticker/proc/return_to_lobby(delay)
	start_ASAP = FALSE
	pregame_timeleft = delay
	Master.SetRunLevel(RUNLEVEL_LOBBY)
	for(var/mob/new_player/player in GLOB.player_list)
		player.new_player_panel()


/datum/controller/subsystem/ticker/proc/setup_tick()
	if(lobby_sites_failed)
		round_progressing = FALSE
		return_to_lobby(30 SECONDS)
		return
	if(loading_lobby_planet || loading_lobby_sites)
		return
#ifndef UNIT_TEST
	if (!start_ASAP)
		if(!length(lobby_players()))
			gamemode_vote_results = null
			return_to_lobby(config.vote_period + 30 SECONDS)
			to_world("<b>No connected lobby players.</b> Returning to pre-game lobby.")
			return
#endif

	var/started = Uptime()
	switch(choose_gamemode())
		if(CHOOSE_GAMEMODE_SILENT_REDO)
			log_debug("Silently re-rolling game mode...")
			return
		if(CHOOSE_GAMEMODE_RETRY)
			if(round_test_population || round_plan?["kind"] == "Manual")
				round_progressing = FALSE
			return_to_lobby(30 SECONDS)
			to_world(round_progressing ? "Round setup failed. Returning to the lobby to try again." : "Round setup failed. The lobby countdown is paused.")
			return
		if(CHOOSE_GAMEMODE_REVOTE)
			revotes_allowed--
			gamemode_vote_results = null
			return_to_lobby(config.vote_period + 30 SECONDS)
			to_world("<B>Unable to choose playable game mode.</B> Reverting to pre-game lobby for a revote.")
			return
		if(CHOOSE_GAMEMODE_RESTART)
			to_world("<B>Unable to choose playable game mode.</B> Restarting world.")
			world.Reboot("Failure to select gamemode. Tried [english_list(bad_modes)].")
			return
	// This means we succeeded in picking a game mode.
	var/assigned = Uptime()
	GLOB.using_map.setup_economy()
	last_playtime_tick = world.time
	load_ship_research()
	Master.SetRunLevel(RUNLEVEL_GAME)

	create_characters() //Create player characters and transfer them
	adventurers?.schedule()
	collect_minds()
	equip_characters()
	for(var/mob/living/carbon/human/H in GLOB.player_list)
		if(H.mind && !H.mind.assigned_job?.drafted_only && !player_is_antag(H.mind, only_offstation_roles = 1))
			var/datum/job/job = SSjobs.get_crew_job(H.mind.assigned_role)
			if(job && job.create_record)
				CreateModularRecord(H, job)

	callHook("roundstart")
	consume_round_plan()
	log_world("Round setup: mode, sites and draft took [(assigned - started) / 10]s. Economy, characters and roundstart hooks took [(Uptime() - assigned) / 10]s.")

	spawn(0)//Forking here so we dont have to wait for this to finish
		mode.post_setup() // Drafts antags who don't override jobs.
		to_world(SPAN_INFO("<B>The Emperor protects.</B>"))

		for (var/mob/new_player/player in GLOB.player_list)
			player.new_player_panel()

	if(!length(GLOB.admins))
		send_to_admin_discord(EXCOM_MSG_AHELP, "Round has started with no admins online.")

/datum/controller/subsystem/ticker/proc/playing_tick()
	var/elapsed = world.time - last_playtime_tick
	last_playtime_tick = world.time
	for(var/mob/living/player in GLOB.player_list)
		var/datum/preferences/prefs = player.client?.prefs
		if(!prefs || player.stat == DEAD || prefs.is_guest)
			continue
		prefs.living_playtime += elapsed
		prefs.unsaved_playtime += elapsed
		if(prefs.unsaved_playtime >= 5 MINUTES)
			prefs.save_playtime()
	mode.process()
	var/mode_finished = mode_finished()

	if(mode_finished && game_finished())
		pay_vending_income()
		var/list/retry_inheritance = list()
		// Disconnected players still have a personal account at round end.
		for(var/key in SScharacter_setup.preferences_datums)
			var/datum/preferences/owner = SScharacter_setup.preferences_datums[key]
			if(owner && !owner.settle_inheritance())
				retry_inheritance += owner
		if(length(retry_inheritance))
			for(var/attempt in 1 to 3)
				for(var/datum/preferences/owner in retry_inheritance.Copy())
					if(owner.settle_inheritance())
						retry_inheritance -= owner
				if(!length(retry_inheritance))
					break
				sleep(1 SECOND)
			if(length(retry_inheritance))
				message_admins("Failed to save [length(retry_inheritance)] inheritance record(s). Check the server log.")
		for(var/client/C in GLOB.clients)
			C.prefs?.save_playtime()
		save_ship_research()
		Master.SetRunLevel(RUNLEVEL_POSTGAME)
		end_game_state = END_GAME_READY_TO_END
		invoke_async(src, PROC_REF(declare_completion))
		if(config.allow_map_switching && config.auto_map_vote && length(GLOB.all_maps) > 1)
			SSvote.initiate_vote(/datum/vote/map/end_game, automatic = 1)

	else if(mode_finished && (end_game_state <= END_GAME_NOT_OVER))
		end_game_state = END_GAME_MODE_FINISH_DONE
		mode.cleanup()
		log_and_message_admins("All antagonists are deceased or the gamemode has ended.", null) //Outputs as "EVENT All antagonists are deceased or the gamemode has ended."
		SSvote.initiate_vote(/datum/vote/transfer, automatic = 1)

/datum/controller/subsystem/ticker/proc/post_game_tick()
	switch(end_game_state)
		if(END_GAME_AWAITING_MAP)
			return
		if(END_GAME_READY_TO_END)
			end_game_state = END_GAME_ENDING
			callHook("roundend")
			if (game_over)
				if(!delay_end)
					to_world(SPAN_NOTICE("<b>Rebooting due to destruction of [station_name()] in [restart_timeout/10] seconds</b>"))

			else
				if(!delay_end)
					to_world(SPAN_NOTICE("<b>Restarting in [restart_timeout/10] seconds</b>"))
			handle_tickets()
		if(END_GAME_ENDING)
			restart_timeout -= (world.time - last_fire)
			if(restart_timeout <= 0)
				world.Reboot()
			if(delay_end)
				notify_delay()
				end_game_state = END_GAME_DELAYED
		if(END_GAME_AWAITING_TICKETS)
			handle_tickets()
		if(END_GAME_DELAYED)
			if(!delay_end)
				end_game_state = END_GAME_ENDING
		else
			end_game_state = END_GAME_READY_TO_END
			log_error("Ticker arrived at round end in an unexpected endgame state.")


/datum/controller/subsystem/ticker/UpdateStat(time)
	if (PreventUpdateStat(time))
		return ..()
	switch (GAME_STATE)
		if (RUNLEVEL_LOBBY)
			..("[round_progressing ? "START: [ceil(pregame_timeleft / 10)]s" : "(PAUSED)"]")
		if (RUNLEVEL_SETUP)
			..("SETUP")
		if (RUNLEVEL_GAME)
			..("GAME")
		if (RUNLEVEL_POSTGAME)
			switch (end_game_state)
				if (END_GAME_NOT_OVER)
					..("ENDGAME ERROR")
				if (END_GAME_AWAITING_MAP)
					..("MAP VOTE")
				if (END_GAME_MODE_FINISH_DONE)
					..("MODE OVER, WAITING")
				if (END_GAME_READY_TO_END)
					..("ENDGAME PROCESSING")
				if (END_GAME_DELAYED)
					..("PAUSED")
				if (END_GAME_AWAITING_TICKETS)
					..("AWAITING TICKETS")
				if (END_GAME_ENDING)
					..("END IN [round(restart_timeout / 10)]s")
				else
					..()
		else
			..()


/datum/controller/subsystem/ticker/Recover()
	pregame_timeleft = SSticker.pregame_timeleft
	gamemode_vote_results = SSticker.gamemode_vote_results
	bypass_gamemode_vote = SSticker.bypass_gamemode_vote

	master_mode = SSticker.master_mode
	mode = SSticker.mode
	round_progressing = SSticker.round_progressing

	end_game_state = SSticker.end_game_state
	delay_end = SSticker.delay_end
	delay_notified = SSticker.delay_notified

	minds = SSticker.minds
	round_plan = SSticker.round_plan
	playable_submaps = SSticker.playable_submaps
	adventurers = SSticker.adventurers
	adventurer_sites = SSticker.adventurer_sites
	preferred_site_templates = SSticker.preferred_site_templates
	round_sites_generated = SSticker.round_sites_generated
	loading_lobby_planet = SSticker.loading_lobby_planet
	loading_lobby_sites = SSticker.loading_lobby_sites
	lobby_sites_failed = SSticker.lobby_sites_failed
	lobby_estimate = SSticker.lobby_estimate
	lobby_mode_tag = SSticker.lobby_mode_tag
	lobby_mode_choices = SSticker.lobby_mode_choices
	round_population = SSticker.round_population
	round_playable_budget = SSticker.round_playable_budget
	round_budget_spent = SSticker.round_budget_spent

/*
Helpers
*/

/datum/controller/subsystem/ticker/proc/choose_gamemode(preload = FALSE)
	var/list/lobby = lobby_players()
	var/population = length(lobby)
	var/plan_kind = round_plan?["kind"]
	var/list/blocked_modes = config.disallowed_modes
	if(round_test_population)
		population = round_test_population
		blocked_modes = blocked_modes | list("extended")
	else if(plan_kind == "Fixed")
		population = round_plan["population"]
	var/auto_plan = !plan_kind || plan_kind == "Auto"
	if(auto_plan)
		if(preload)
			lobby_estimate = estimate_auto_turnout(population)
			log_world("Round setup: Auto counted [population] connections and planned for [lobby_estimate].")
		population = max(11, population)
		round_playable_budget = auto_budget_for(max(population, lobby_estimate))
	else
		round_playable_budget = away_budget_for(population)
	round_population = population

	var/datum/game_mode/candidate
	var/list/planned_sites
	if(plan_kind == "Manual")
		candidate = pick_mode(round_plan["mode"])
		if(!candidate?.round_plan_enabled || (candidate.config_tag in blocked_modes))
			message_admins("The manually selected game mode is unavailable or disabled.")
			return CHOOSE_GAMEMODE_RETRY
	else
		var/list/eligible = list()
		var/list/sites = round_sites_generated ? available_round_sites() : playable_templates()
		var/map_supported = FALSE
		var/datum/game_mode/fallback
		for(var/tag in mode_tags)
			var/datum/game_mode/option = mode_cache[tag]
			if(!option.round_plan_enabled || (tag in blocked_modes) || !has_required_sites(option, sites))
				continue
			if(tag == "extended" && !(tag in bad_modes))
				fallback = option
			if(mode_probabilities[tag] <= 0 && tag != "extended")
				continue
			map_supported = TRUE
			if(tag in bad_modes)
				continue
			if(!auto_plan && (population < option.required_players || (option.maximum_round_population && population > option.maximum_round_population)))
				continue
			if(option.playable_budget_cost > round_playable_budget)
				continue
			if(!skip_requirement_checks && option.check_startable(lobby, population, auto_plan))
				continue
			if(mode_probabilities[tag] > 0)
				eligible[tag] = mode_probabilities[tag]
		if(length(eligible))
			if(lobby_mode_tag && eligible[lobby_mode_tag] && !length(eligible - lobby_mode_choices))
				candidate = pick_mode(lobby_mode_tag)
			else
				candidate = pick_mode(pickweight(share_mode_weights(eligible)))
		else if(fallback)
			candidate = fallback
		else if(!map_supported && !preload)
			round_progressing = FALSE
			message_admins("No enabled mode has its required sites. Check the plan and map configuration, then restart to regenerate the map.")
			bad_modes.Cut()
			return CHOOSE_GAMEMODE_RETRY
		if(preload)
			if(candidate && prepare_round_sites(candidate, TRUE))
				lobby_mode_tag = candidate.config_tag
				lobby_mode_choices = eligible
			return
		if(lobby_mode_tag)
			if(candidate?.config_tag == lobby_mode_tag)
				planned_sites = preferred_site_templates
			log_world("Round setup: [auto_plan ? "Auto" : plan_kind] closed with [length(lobby)] connections and [round_playable_budget] playable points.")
			lobby_mode_choices = null
			lobby_mode_tag = null
	if(!candidate)
		if(round_test_population)
			message_admins("No eligible mode for [population] simulated players. Exploration Gamemode is disabled. Check ready volunteers and mode requirements.")
		bad_modes.Cut()
		return CHOOSE_GAMEMODE_RETRY

	var/failure
	if(prepare_round_sites(candidate, FALSE, planned_sites))
		SSjobs.reset_occupations()
		candidate.create_antagonists()
		failure = candidate.pre_setup()
		if(!failure)
			failure = draft_round_sites(candidate, lobby)
		if(!failure)
			if(!adventurers)
				adventurers = new
				adventurers.automatic(length(ready_players(lobby)))
			adventurers.draft(lobby, candidate)
			SSjobs.divide_occupations(candidate)
		if(!failure && !skip_requirement_checks)
			var/ignore_population = auto_plan || (round_test_population && plan_kind == "Manual")
			failure = candidate.check_startable(lobby, population, ignore_population)
		if(failure)
			candidate.fail_setup()
			SSjobs.reset_occupations()
	else
		if(GLOB.using_map.failed_paired_site)
			round_progressing = FALSE
			message_admins("The colony's companion site [GLOB.using_map.failed_paired_site] failed to load. Restart the server to regenerate the map.")
			return CHOOSE_GAMEMODE_RETRY
		failure = "Required playable sites could not be prepared."
	if(failure)
		playable_submaps.Cut()
		round_budget_spent = 0
		log_debug("Could not start [candidate.name]: [failure]")
		if(plan_kind == "Manual")
			message_admins("Could not start the selected mode [candidate.name]: [failure]")
			return CHOOSE_GAMEMODE_RETRY
		if(round_test_population)
			message_admins("Test setup failed for [candidate.name]: [failure]")
		bad_modes |= candidate.config_tag
		return CHOOSE_GAMEMODE_SILENT_REDO

	mode = candidate
	master_mode = candidate.config_tag
	SSjobs.commit_occupations()
	mode.announce()
	var/allowance = plan_kind == "Manual" ? "Manual" : "[round_playable_budget]"
	message_admins("Playable points spent: [round_budget_spent]. Allowance: [allowance]. Open sites: [english_list(playable_submaps)].")
	return CHOOSE_GAMEMODE_SUCCESS

/datum/controller/subsystem/ticker/proc/create_characters()
	var/lobby_population = length(lobby_players())
	mode.spawn_special_characters()
	for(var/datum/submap/site as anything in playable_submaps)
		site.roll_job_slots(lobby_population)
	// Confirm the Trader spawned before creating dependent crew.
	var/list/spawn_order = lobby_players()
	for(var/mob/new_player/trader in spawn_order)
		if(trader.mind && trader.mind == SSjobs.trader_mind)
			spawn_order -= trader
			spawn_order.Insert(1, trader)
			break
	SSjobs.trader_mind = null
	for(var/mob/new_player/player in spawn_order)
		if(player && player.ready && player.mind)
			var/datum/job/submap/job = player.mind.assigned_job
			if(job && !job.trader_requirement_met())
				job.clear_slot()
				player.mind.assigned_job = null
				player.mind.assigned_role = null
				player.mind.role_alt_title = null
				continue
			if(istype(job, /datum/job/submap/adventurer))
				if(!adventurers.spawn_member(player, job))
					player.mind.assigned_job = null
					player.mind.assigned_role = null
				continue
			if(istype(job) && job.drafted_only)
				if(!length(job.spawnpoints) || !job.spawn_drafted_player(player, pick(job.spawnpoints)))
					message_admins("Failed to spawn [player] as [job.title].")
					player.mind.assigned_job = null
					player.mind.assigned_role = null
				continue
			if(player.mind.assigned_role=="Machine Spirit")
				player.close_spawn_windows()
				player.AIize()
			else if(!player.mind.assigned_role)
				continue
			else
				if(player.create_character())
					qdel(player)

/datum/controller/subsystem/ticker/proc/lobby_players(list/players)
	if (!players)
		players = GLOB.player_list
	var/list/lobby_players = list()
	for (var/mob/new_player/player in players)
		if (!player.client)
			continue
		lobby_players += player
	return lobby_players


/datum/controller/subsystem/ticker/proc/ready_players(list/players)
	if (!players)
		players = lobby_players()
	var/list/ready_players = list()
	for (var/mob/new_player/player as anything in players)
		if (!player.ready)
			continue
		ready_players += player
	return ready_players


/datum/controller/subsystem/ticker/proc/collect_minds()
	for(var/mob/living/player in GLOB.player_list)
		if(player.mind)
			minds += player.mind

/datum/controller/subsystem/ticker/proc/equip_characters()
	for(var/mob/living/carbon/human/player in GLOB.player_list)
		if(player && player.mind && player.mind.assigned_role)
			if(!player.mind.assigned_job?.drafted_only && !player_is_antag(player.mind, only_offstation_roles = 1))
				SSjobs.equip_rank(player, player.mind.assigned_role, 0)
				SScustomitems.equip_custom_items(player)
				player.bind_issued_vox_headsets()

/datum/controller/subsystem/ticker/proc/attempt_late_antag_spawn(list/antag_choices)
	var/datum/antagonist/antag = antag_choices[1]
	while(length(antag_choices) && antag)
		var/needs_ghost = antag.flags & (ANTAG_OVERRIDE_JOB | ANTAG_OVERRIDE_MOB)
		if (needs_ghost)
			looking_for_antags = 1
			antag_pool.Cut()
			to_world("<b>A ghost is needed to spawn \a [antag.role_text].</b>\nSet your [antag.role_text] preference to Yes, then use Toggle Add-Antag Candidacy to enter the pool. You have 3 minutes.")

			sleep(3 MINUTES)
			looking_for_antags = 0
			antag.update_current_antag_max(mode)
			antag.build_candidate_list(mode, needs_ghost)
			for(var/datum/mind/candidate in antag.candidates)
				if(!(candidate in antag_pool))
					antag.candidates -= candidate
					log_debug("[candidate.key] was not in the antag pool and could not be selected.")
		else
			antag.update_current_antag_max(mode)
			antag.build_candidate_list(mode, needs_ghost)
			for(var/datum/mind/candidate in antag.candidates)
				if(isghostmind(candidate))
					antag.candidates -= candidate
					log_debug("[candidate.key] is a ghost and can not be selected.")
		if(length(antag.candidates) >= antag.initial_spawn_req)
			antag.attempt_spawn()
			antag.finalize_spawn()
			additional_antag_types.Add(antag.id)
			return 1
		else
			if(antag.initial_spawn_req > 1)
				to_world("Failed to find enough [antag.role_text_plural].")

			else
				to_world("Failed to find a [antag.role_text].")

			antag_choices -= antag
			if(length(antag_choices))
				antag = antag_choices[1]
				if(antag)
					to_world("Attempting to spawn [antag.role_text_plural].")
	return 0

/datum/controller/subsystem/ticker/proc/game_finished()
	if (forced_end)
		return TRUE

	if(mode.explosion_in_progress)
		return 0
	if(config.continous_rounds)
		return evacuation_controller.round_over() || mode.station_was_nuked
	else
		return mode.check_finished() || (evacuation_controller.round_over() && evacuation_controller.emergency_evacuation) || game_over

/datum/controller/subsystem/ticker/proc/mode_finished()
	if (forced_end)
		return TRUE

	if(config.continous_rounds)
		return mode.check_finished()
	else
		return game_finished()

/datum/controller/subsystem/ticker/proc/notify_delay()
	if(!delay_notified)
		to_world(SPAN_NOTICE("<b>An admin has delayed the round end</b>"))
	delay_notified = 1

/datum/controller/subsystem/ticker/proc/handle_tickets()
	for(var/datum/ticket/ticket in tickets)
		if(ticket.is_active())
			if(!delay_notified)
				message_staff(SPAN_WARNING("<b>Automatically delaying restart due to active tickets.</b>"))
			notify_delay()
			end_game_state = END_GAME_AWAITING_TICKETS
			return
	message_staff(SPAN_WARNING("<b>No active tickets remaining, restarting in [restart_timeout/10] seconds if an admin has not delayed the round end.</b>"))
	end_game_state = END_GAME_ENDING

/datum/controller/subsystem/ticker/proc/declare_completion()
	to_world("<br><br><br><H1>The round has ended!</H1>")
	for(var/client/C)
		if(!C.credits)
			C.RollCredits()

	GLOB.using_map.roundend_player_status()

	to_world("<br>")

	for(var/mob/living/silicon/ai/aiPlayer in SSmobs.mob_list)
		var/show_ai_key = aiPlayer.get_preference_value(/datum/client_preference/show_ckey_credits) == GLOB.PREF_SHOW
		to_world("<b>[aiPlayer.name][show_ai_key ? " (played by [aiPlayer.key])" : ""]'s laws at the [aiPlayer.stat == 2 ? "time of their deactivation" : "end of round"] were:</b>")
		aiPlayer.show_laws(1)

		if (length(aiPlayer.connected_robots))
			var/minions = "<b>[aiPlayer.name]'s loyal minions were:</b>"
			for(var/mob/living/silicon/robot/robo in aiPlayer.connected_robots)
				var/show_robot_key = robo.get_preference_value(/datum/client_preference/show_ckey_credits) == GLOB.PREF_SHOW
				minions += " [robo.name][show_robot_key ? "(played by: [robo.key])" : ""][robo.stat ? " (deactivated)" : ""],"
			to_world(minions)

	var/dronecount = 0

	for (var/mob/living/silicon/robot/robo in SSmobs.mob_list)

		if(istype(robo,/mob/living/silicon/robot/drone))
			dronecount++
			continue

		if (!robo.connected_ai)
			var/show_robot_key = robo.get_preference_value(/datum/client_preference/show_ckey_credits) == GLOB.PREF_SHOW
			to_world("<b>[robo.name][show_robot_key ? " (played by [robo.key])" : ""]'s individual laws at the [robo.stat == 2 ? "time of their deactivation" : "end of round"] were:</b>")

			if(robo) //How the hell do we lose robo between here and the world messages directly above this?
				robo.laws.show_laws(world)

	if(dronecount)
		to_world("<b>There [dronecount>1 ? "were" : "was"] [dronecount] industrious maintenance [dronecount>1 ? "drones" : "drone"] at the end of this round.</b>")

	var/datum/money_account/best
	var/datum/money_account/worst
	for(var/datum/money_account/D in all_money_accounts)
		if(!D.opening_deposit)
			continue
		if(D.net_exceeds(best))
			best = D
		if(D.balance.whole < D.opening_deposit && (!worst || worst.net_exceeds(D)))
			worst = D
	if(best)
		to_world("<b>[best.owner_name]</b> earned the largest net profit of [best.net_change()] [GLOB.using_map.local_currency_name].")
	if(worst)
		to_world("<b>[worst.owner_name]</b> took the largest net loss of [worst.net_change()] [GLOB.using_map.local_currency_name].")

	mode.declare_completion()//To declare normal completion.

	//Ask the event manager to print round end information
	SSevent.RoundEnd()

	//Print a list of antagonists to the server log
	var/list/total_antagonists = list()
	//Look into all mobs in world, dead or alive
	for(var/datum/mind/Mind in minds)
		var/temprole = Mind.special_role
		if(temprole)							//if they are an antagonist of some sort.
			if(temprole in total_antagonists)	//If the role exists already, add the name to it
				total_antagonists[temprole] += ", [Mind.name]([Mind.key])"
			else
				total_antagonists.Add(temprole) //If the role doesnt exist in the list, create it and add the mob
				total_antagonists[temprole] += ": [Mind.name]([Mind.key])"

	//Now print them all into the log!
	log_game("Antagonists at round end were...")
	for(var/i in total_antagonists)
		log_game("[i]s[total_antagonists[i]].")

/datum/controller/subsystem/ticker/proc/start_now(mob/user)
	if(!(GAME_STATE == RUNLEVEL_LOBBY))
		return
	if(istype(SSvote.active_vote, /datum/vote/gamemode))
		SSvote.cancel_vote(user)
		bypass_gamemode_vote = 1
	begin_setup()
	return 1


/hook/roundstart/proc/PlayWelcomeSound()
	if (!GLOB.using_map.welcome_sound)
		return TRUE
	var/welcome_sound = GLOB.using_map.welcome_sound
	if (islist(welcome_sound))
		welcome_sound = pick(welcome_sound)
	sound_to(world, welcome_sound)
	return TRUE
