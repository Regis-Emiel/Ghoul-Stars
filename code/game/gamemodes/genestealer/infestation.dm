/datum/game_mode/genestealer
	name = "Exoplanet Infestation"
	round_description = "Genestealers have infested an Imperial colony."
	extended_round_description = "A Purestrain lurks among the colonists. Some may already be Hybrids."
	config_tag = "genestealer"
	round_plan_enabled = TRUE
	round_plan_family = "infestation"
	addantag_allowed = 0
	required_players = 31
	required_enemies = 1
	playable_budget_cost = 5 // Four colonists and the Purestrain.
	optional_playable_sites = list()
	end_on_antag_death = FALSE
	antag_tags = list(MODE_GENESTEALER)
	var/datum/mind/purestrain
	var/mob/observer/infestation/reservation
	var/purestrain_spawned = FALSE
	var/replacement_open = FALSE
	var/list/expired_pickers = list()
	var/datum/purestrain_recruitment/recruitment
	var/turf/infestation_start
	var/datum/submap/infested_site
	var/spawn_area
	var/excluded_job
	var/site_hybrid_chance = 50

/datum/game_mode/genestealer/demeter
	name = "Demeter Infestation"
	round_description = "Genestealers have infested the Demeter."
	extended_round_description = "The Demeter carries a Purestrain and a crew of Hybrids."
	config_tag = "demeter_infestation"
	required_players = 15
	required_playable_sites = list(/singleton/submap_archetype/derelict/demeter)
	playable_budget_cost = 5
	spawn_area = /area/ship/scrap
	excluded_job = "Kasrkin"
	site_hybrid_chance = 100

/datum/game_mode/genestealer/New()
	..()
	name = initial(name)
	if(!length(required_playable_sites))
		// Keep the same colony through setup retries.
		var/list/colonies = list(/singleton/submap_archetype/playablecolony, /singleton/submap_archetype/colony_imperial)
		var/list/approved = colonies & SSticker.playable_templates()
		required_playable_sites = list(pick(length(approved) ? approved : colonies))
		spawn_area = /area/map_template/colony

/datum/game_mode/genestealer/shall_process_autoantag()
	return FALSE

/datum/game_mode/genestealer/pre_setup()
	var/list/volunteers = GLOB.genestealers.get_potential_candidates(src)
	if(!length(volunteers))
		return "A Purestrain candidate is required."
	for(var/datum/submap/site as anything in SSticker.playable_submaps)
		if(site.archetype.type in required_playable_sites)
			infested_site = site
			break
	if(!infested_site)
		return "Missing the infestation site."
	var/slots = infested_site.playable_slot_count()
	if(excluded_job)
		var/datum/job/submap/job = infested_site.jobs[excluded_job]
		if(!job)
			return "Missing the excluded infestation job."
		slots -= job.total_positions
	if(slots + 1 != playable_budget_cost)
		return "The infestation roster does not match its budget."
	for(var/obj/landmark/genestealer/marker in landmarks_list)
		if(marker.z == infested_site.associated_z && istype(get_area(marker), spawn_area))
			infestation_start = get_turf(marker)
			break
	if(!infestation_start)
		return "Missing a Purestrain spawn landmark."
	purestrain = pick(volunteers)
	log_admin("Genestealer: reserved [key_name(purestrain)] for spawn selection.")
	purestrain.assigned_role = SPECIES_PURESTRAIN
	purestrain.special_role = GLOB.genestealers.role_text
	// The mode handles its own draft. Discard any queued extra templates too.
	antag_templates = list()
	..()

/datum/game_mode/genestealer/check_startable(list/lobby_players, expected_population, ignore_population = FALSE)
	if(!purestrain)
		return ..()
	if(!ignore_population && !isnull(expected_population) && expected_population < required_players)
		return "Insufficient population."
	if(!(purestrain.current in lobby_players) || !purestrain.current?.client || !isnewplayer(purestrain.current))
		return "A Purestrain candidate disconnected."
	var/mob/new_player/candidate = purestrain.current
	if(!candidate.ready || !candidate.client.wishes_to_be_role(MODE_GENESTEALER) || !GLOB.genestealers.can_become_antag(purestrain))
		return "The reserved Purestrain is no longer eligible."
	return FALSE

/datum/game_mode/genestealer/fail_setup()
	purestrain = null
	infestation_start = null
	infested_site = null
	..()
	antag_templates = null

/datum/game_mode/genestealer/spawn_special_characters()
	// Only change the loaded roster once the mode is committed.
	if(excluded_job)
		infested_site.jobs -= excluded_job
	var/mob/new_player/lobby = purestrain?.current
	if(!istype(lobby) || !lobby.client)
		if(istype(lobby))
			lobby.ready = FALSE
			lobby.mind.assigned_role = null
			lobby.mind.special_role = null
		purestrain = null
		addtimer(new Callback(src, PROC_REF(recruit_replacement)), 5 SECONDS)
		return
	open_picker(lobby)

/datum/game_mode/genestealer/proc/open_picker(mob/candidate)
	if(reservation || purestrain_spawned || !candidate?.client || SSticker.mode != src)
		return
	replacement_open = FALSE
	reservation = new(infestation_start, spawn_area)
	reservation.round_mode = src
	reservation.begin_selection(candidate, src, PROC_REF(check_picker))
	purestrain = null

/mob/observer/infestation/proc/begin_selection(mob/candidate, datum/owner, check_proc)
	var/mob/new_player/lobby = candidate
	if(istype(lobby))
		lobby.spawning = TRUE
		lobby.close_spawn_windows()
		sound_to(lobby, sound(null, channel = GLOB.lobby_sound_channel))
	reserved_key = candidate.ckey
	deadline = world.time + 3 MINUTES
	addtimer(new Callback(owner, check_proc, reserved_key), 150 SECONDS)
	key = candidate.key
	qdel(candidate)

/datum/game_mode/genestealer/proc/check_picker(reserved_key)
	var/mob/observer/infestation/picker = reservation
	if(purestrain_spawned || SSticker.mode != src || GAME_STATE != RUNLEVEL_GAME)
		return
	if(QDELETED(picker))
		reservation = null
		recruit_replacement()
		return
	if(picker.reserved_key != reserved_key)
		return
	if(!picker.extend_selection(src, PROC_REF(check_picker)))
		expire_picker(picker)

/mob/observer/infestation/proc/extend_selection(datum/owner, check_proc)
	var/remaining = deadline - world.time
	if(remaining > 0)
		to_chat(src, SPAN_WARNING("Select a spawn tile within [ceil(remaining / 10)] seconds or the slot will be reassigned."))
	else if(!client && !grace_used)
		grace_used = TRUE
		remaining = 30 SECONDS
		deadline = world.time + remaining
	else
		return FALSE
	addtimer(new Callback(owner, check_proc, reserved_key), remaining)
	return TRUE

/datum/game_mode/genestealer/proc/expire_picker(mob/observer/infestation/picker)
	if(!picker || reservation != picker || purestrain_spawned)
		return
	reservation = null
	expired_pickers |= picker.reserved_key
	log_admin("Genestealer: spawn reservation for [picker.reserved_key] expired or failed.")
	picker.return_to_ghost()
	recruit_replacement()

/mob/observer/infestation/proc/return_to_ghost()
	if(client)
		var/mob/observer/ghost/observer = new(get_turf(src))
		observer.key = key
		to_chat(observer, SPAN_WARNING("Your spawn reservation ended."))
	qdel(src)

/datum/game_mode/genestealer/proc/eligible_reserve(mob/M)
	if(!M?.client || (M.ckey in expired_pickers) || !M.client.wishes_to_be_role(MODE_GENESTEALER) || jobban_isbanned(M, MODE_GENESTEALER))
		return FALSE
	if(config.use_age_restriction_for_antags && M.client.player_age < GLOB.genestealers.minimum_player_age)
		return FALSE
	if(isnewplayer(M))
		var/mob/new_player/lobby = M
		return !lobby.spawning && lobby.mind && !lobby.mind.assigned_role && !lobby.mind.special_role && GLOB.genestealers.can_become_antag(lobby.mind)
	var/mob/observer/ghost/ghost = M
	return istype(ghost) && !ghost.admin_ghosted && ghost.MayRespawn(FALSE, config.respawn_delay) && (!ghost.mind?.current || ghost.mind.current.stat == DEAD)

/datum/game_mode/genestealer/proc/recruit_replacement()
	set waitfor = FALSE
	if(recruitment || reservation || purestrain_spawned || SSticker.mode != src || GAME_STATE != RUNLEVEL_GAME)
		return
	replacement_open = FALSE
	var/datum/purestrain_recruitment/poll = new
	recruitment = poll
	for(var/mob/observer/ghost/M in GLOB.player_list)
		if(eligible_reserve(M))
			poll.invite(M)
	sleep(poll.time_left())
	if(QDELETED(poll) || recruitment != poll)
		return
	var/list/volunteers = poll.volunteers.Copy()
	QDEL_NULL(recruitment)
	if(reservation || purestrain_spawned || GAME_STATE != RUNLEVEL_GAME || SSticker.mode != src)
		return
	while(length(volunteers))
		var/mob/M = pick(volunteers)
		var/client/C = volunteers[M]
		volunteers -= M
		if(C && M?.client == C && eligible_reserve(M))
			log_admin("Genestealer: replacement Purestrain [key_name(M)] selected.")
			open_picker(M)
			return
	replacement_open = TRUE
	message_admins("No replacement Purestrain volunteered. The spawn slot is vacant.")

/datum/game_mode/genestealer/cleanup()
	replacement_open = FALSE
	QDEL_NULL(recruitment)
	return ..()

/datum/game_mode/genestealer/Destroy()
	QDEL_NULL(recruitment)
	return ..()

/datum/purestrain_recruitment
	var/role_name = "Purestrain Genestealer"
	var/window_id = "purestrain_reserve"
	var/deadline
	var/list/pending = list()
	var/list/volunteers = list()

/datum/purestrain_recruitment/New()
	..()
	deadline = world.time + 30 SECONDS

/datum/purestrain_recruitment/proc/time_left()
	return max(0, deadline - world.time)

/datum/purestrain_recruitment/proc/invite(mob/M)
	pending[M.client] = M
	var/content = "<h3>[role_name]</h3><p>Volunteer for the vacant slot? Selection takes place in 30 seconds.</p>"
	content += "<a href='byond://?src=\ref[src];volunteer=yes'>Volunteer</a> &nbsp; <a href='byond://?src=\ref[src];volunteer=no'>Decline</a>"
	show_browser(M, content, "window=[window_id];size=370x175;focus=0")

/datum/purestrain_recruitment/Topic(href, href_list)
	var/client/C = usr?.client
	if(!C || pending[C] != usr)
		return
	pending -= C
	close_browser(C, "window=[window_id]")
	if(href_list["volunteer"] == "yes" && time_left())
		volunteers[usr] = C

/datum/purestrain_recruitment/Destroy()
	// Close the original client's window even if they have changed bodies.
	for(var/client/C in pending)
		close_browser(C, "window=[window_id]")
	pending.Cut()
	volunteers.Cut()
	return ..()

/datum/game_mode/genestealer/handle_offsite_latejoin(mob/living/carbon/human/character)
	var/datum/job/submap/job = character.mind?.assigned_job
	if(!istype(job) || !infested_site || job.owner != infested_site || !prob(site_hybrid_chance))
		return
	if(GLOB.genestealers.can_become_antag_detailed(character.mind, TRUE))
		return
	if(!GLOB.genestealers.assign_hybrid(character.mind))
		message_admins("Failed to assign [character] as a Hybrid on [infested_site.name].")

/obj/landmark/genestealer
	name = "Genestealer"

/mob/observer/infestation
	name = "Purestrain spawn selection"
	invisibility = INVISIBILITY_ABSTRACT
	see_invisible = 0
	sight = SEE_TURFS | SEE_OBJS | SEE_SELF
	ghost_image_flag = GHOST_IMAGE_NONE
	var/role_name = "Purestrain Genestealer"
	var/datum/game_mode/genestealer/round_mode
	var/reserved_key
	var/deadline
	var/grace_used = FALSE
	var/start_z
	var/spawn_area
	var/choosing = FALSE
	var/obj/screen/text/spawn_guide

/mob/observer/infestation/Initialize(mapload, area_type)
	. = ..()
	start_z = z
	if(area_type == /area/ship/scrap)
		verbs |= /mob/observer/infestation/proc/switch_deck
	spawn_area = area_type

/mob/observer/infestation/Login()
	. = ..()
	if(!spawn_guide)
		spawn_guide = new
		spawn_guide.screen_loc = "CENTER-7,NORTH-1"
		spawn_guide.maptext_height = 64
	client.screen |= spawn_guide
	show_spawn_guide()
	to_chat(src, SPAN_NOTICE("<b>You are the [role_name].</b> Use movement keys to pan. You have three minutes. Click an empty floor tile, then choose Spawn to enter the round or Cancel to keep looking."))

/mob/observer/infestation/Destroy()
	QDEL_NULL(spawn_guide)
	round_mode = null
	return ..()

/mob/observer/infestation/proc/show_spawn_guide(warning)
	var/heading = warning ? warning : "[uppertext(role_name)]  |  Choose a spawn tile"
	if(warning)
		to_chat(src, SPAN_WARNING(warning))
	var/heading_color = warning ? "#ffae89" : "#dbc1ff"
	spawn_guide.maptext = "<center><span style='font-family:Arial;font-size:12px;color:white;-dm-text-outline:1 black'><b style='color:[heading_color]'>[heading]</b><br>Movement keys pan the view.<br>Click an empty floor tile, then choose <b>Spawn</b>.</span></center>"

/mob/observer/infestation/proc/in_spawn_area(turf/T)
	return T && T.z == start_z && istype(get_area(T), spawn_area)

/mob/observer/infestation/SelfMove(direction)
	var/turf/T = get_step(src, direction)
	if(in_spawn_area(T) && !is_space_turf(T))
		forceMove(T)
		return TRUE

/mob/observer/infestation/proc/valid_spawn(turf/T)
	return in_spawn_area(T) && (T in view(src)) && safe_infestation_tile(T) && allowed_floor(T)

/proc/safe_infestation_tile(turf/T)
	if(!istype(T, /turf/simulated/floor) || T.density || is_open_space(T))
		return FALSE
	if(T.turf_fire || T.hotspot || SSradiation.get_rads_at_turf(T) > 0)
		return FALSE
	var/datum/gas_mixture/air = T.return_air()
	if(air && air.temperature >= /datum/species/genestealer::heat_level_1)
		return FALSE
	if(!not_turf_contains_dense_objects(T) || (locate(/mob/living) in T))
		return FALSE
	return secluded_spawn(T)

/proc/secluded_spawn(turf/T)
	for(var/mob/living/L in GLOB.living_players)
		if(L.stat == DEAD || !L.client)
			continue
		var/turf/other = get_turf(L)
		if(other && other.z == T.z && get_dist(T, other) <= 7)
			if(ishuman(L) && L.mind?.genestealer && L.mind.current == L && !L.is_purestrain())
				continue
			return FALSE
	return TRUE

/mob/observer/infestation/proc/allowed_floor(turf/T)
	for(var/title in round_mode.infested_site.jobs)
		var/datum/job/submap/job = round_mode.infested_site.jobs[title]
		if(job.total_positions > 0)
			for(var/obj/submap_landmark/spawnpoint/point in job.spawnpoints)
				if(get_turf(point) == T)
					return FALSE
	return TRUE

/mob/observer/infestation/proc/switch_deck()
	set name = "Switch Deck"
	set category = "Genestealer"
	if(choosing || !reserved() || spawn_area != /area/ship/scrap)
		return
	for(var/deck in GetConnectedZlevels(start_z))
		if(deck == start_z)
			continue
		var/turf/T = locate(x, y, deck)
		if(T && istype(get_area(T), spawn_area) && !is_space_turf(T))
			start_z = deck
			forceMove(T)
			return
	show_spawn_guide("Pan to a position shared by both decks.")

/mob/observer/infestation/proc/reserved()
	return client && round_mode && round_mode == SSticker.mode && round_mode.reservation == src && !round_mode.purestrain_spawned && ckey == reserved_key && world.time < deadline && GAME_STATE == RUNLEVEL_GAME

/mob/observer/infestation/ClickOn(atom/A, params)
	if(choosing || !reserved() || usr != src || istype(A, /obj/screen))
		return
	var/turf/T = get_turf(A)
	if(!valid_spawn(T))
		show_spawn_guide("Choose an empty tile more than seven tiles from other players. Hybrids are exempt.")
		return
	show_spawn_guide()
	choosing = TRUE
	var/choice = alert(src, "Spawn here in [get_area(T)]?", role_name, "Spawn", "Cancel")
	if(choice != "Spawn" || QDELETED(src) || !reserved())
		choosing = FALSE
		return
	if(!valid_spawn(T))
		show_spawn_guide("That tile is no longer available. Choose another.")
		choosing = FALSE
		return
	commit_spawn(T)

/mob/observer/infestation/proc/commit_spawn(turf/T)
	if(jobban_isbanned(src, MODE_GENESTEALER))
		round_mode.expire_picker(src)
		return
	var/mob/living/carbon/human/genestealer/body = new(T)
	body.key = key
	if(!body.client || !body.has_genestealer_powers() || !GLOB.genestealers.is_antagonist(body.mind))
		if(body.client)
			key = body.key
		qdel(body)
		round_mode.expire_picker(src)
		return
	round_mode.purestrain_spawned = TRUE
	round_mode.reservation = null
	round_mode.purestrain = null
	body.show_role_intro("You are a Purestrain Genestealer.<br><br>Far beyond these stars, the Great Devourer hungers.<br><br>Seek out suitable hosts and implant them with your genetic material. Through them, your brood will grow, spreading unseen throughout the ranks of mankind.<br><br>In time, you may ascend to become a Patriarch.", blackout = TRUE)
	log_admin("Genestealer: [key_name(body)] spawned as the reserved Purestrain at [get_area(body)].")
	qdel(src)
