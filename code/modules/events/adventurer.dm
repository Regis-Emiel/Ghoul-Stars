/datum/controller/subsystem/ticker
	var/datum/adventuring_party/adventurers
	var/list/adventurer_sites = list()

/datum/purestrain_recruitment/adventurer
	role_name = "Adventurer"
	window_id = "adventurer_offer"

/datum/job/submap/adventurer
	title = "Adventurer"
	drafted_only = TRUE
	total_positions = 1
	required_gender = FEMALE
	whitelisted_species = list(SPECIES_HUMAN)
	var/datum/job/submap/adventurer_role/source_job
	var/order

/datum/job/submap/adventurer/New(datum/submap/_owner, abstract_job = FALSE, role = /datum/job/submap/adventurer_role/sister, variant)
	..(_owner, abstract_job)
	if(!ispath(role, /datum/job/submap/adventurer_role) || role == /datum/job/submap/adventurer_role)
		CRASH("Invalid adventurer role [role]")
	source_job = new role(_owner, abstract_job)
	required_gender = source_job.required_gender
	spawn_origin = source_job.spawn_origin
	order = variant || source_job.title

// Keep the player in the lobby or ghost until the body has its kit.
/datum/job/submap/adventurer/proc/prepare_member(mob/living/carbon/human/H)
	if(source_job.issue_equipment(H, order))
		return TRUE
	message_admins("Failed to equip adventurer [order]. The slot remains open.")
	H.delete_inventory(TRUE)
	qdel(H)
	return FALSE

// A party place is spent even if the adventurer later enters cryo.
/datum/job/submap/adventurer/clear_slot()
	return FALSE

/datum/adventuring_party
	var/list/positions = list()
	var/destination
	var/list/spawn_area
	var/latejoin = FALSE
	var/datum/purestrain_recruitment/adventurer/poll
	var/revision = 0

/datum/adventuring_party/proc/party_size(population, roll = rand(1,100))
	if(population <= 0)
		return 0
	var/guaranteed = round(population / 25)
	var/remainder = population % 25
	if(remainder && roll <= 30 + 70 * (remainder - 1) / 24)
		guaranteed++
	return min(5, guaranteed)

/proc/adventurer_roles()
	var/static/list/roles = list(
		/datum/job/submap/adventurer_role/crusader,
		/datum/job/submap/adventurer_role/arbites,
		/datum/job/submap/adventurer_role/interrogator,
		/datum/job/submap/adventurer_role/commissar,
		/datum/job/submap/adventurer_role/kasrkin,
		/datum/job/submap/adventurer_role/sister,
		/datum/job/submap/adventurer_role/devil,
		/datum/job/submap/adventurer_role/scion
	)
	return roles

/proc/adventurer_choices()
	var/static/list/choices
	if(!choices)
		choices = list("Random")
		for(var/path in adventurer_roles())
			var/datum/job/submap/adventurer_role/J = new path
			choices[J.title] = path
			for(var/title in J.alt_titles)
				choices[title] = path
	return choices

/datum/adventuring_party/proc/set_roster(list/choices, dungeon)
	var/list/options = adventurer_choices()
	for(var/choice in choices)
		if(!(choice in options))
			return FALSE
	revision++
	QDEL_NULL(poll)
	if(destination != dungeon)
		spawn_area = null
	destination = dungeon
	for(var/datum/job/submap/adventurer/J in positions.Copy())
		if(!J.current_positions)
			positions -= J
	for(var/choice in choices)
		// Roll the job before its uniform so orders and regiments don't skew the odds.
		var/path = choice == "Random" ? pick(adventurer_roles()) : options[choice]
		var/datum/job/submap/adventurer/J = new(null, FALSE, path, choice == "Random" ? null : choice)
		if(J.order == J.source_job.title && length(J.source_job.alt_titles))
			J.order = pick(J.source_job.alt_titles)
		positions += J
	return TRUE

/datum/adventuring_party/proc/automatic(population)
	var/count = party_size(population)
	if(!count || !length(SSticker.adventurer_sites))
		return
	var/list/choices = list()
	for(var/i = 1 to count)
		choices += "Random"
	set_roster(choices, pick(SSticker.adventurer_sites))

/datum/adventuring_party/proc/eligible(mob/M, datum/job/submap/adventurer/slot)
	if(!(slot in positions) || slot.current_positions || QDELETED(M) || !M.client || M.client.mob != M)
		return FALSE
	var/datum/job/J = slot.source_job
	if(!J || !J.player_old_enough(M.client) || jobban_isbanned(M, "Offstation Roles") || jobban_isbanned(M, J.title) || jobban_isbanned(M, slot.title))
		return FALSE
	var/mob/new_player/P = M
	if(istype(P))
		var/datum/preferences/prefs = P.client.prefs
		if(!P.mind || P.mind.current != P || P.mind.has_conversion_conflict() || !prefs || (!latejoin && !prefs.be_adventurer))
			return FALSE
		var/datum/species/S = all_species[prefs.species]
		return S && P.check_species_allowed(S, FALSE) && slot.can_draft(P, S) && J.is_species_allowed(S) && J.is_gender_allowed(prefs) && !J.is_character_too_young(prefs)
	var/mob/observer/ghost/G = M
	return istype(G) && !G.admin_ghosted && G.MayRespawn(FALSE, config.respawn_delay) && (!G.mind?.current || G.mind.current.stat == DEAD)

/datum/adventuring_party/proc/draft(list/lobby, datum/game_mode/mode)
	if(!length(positions))
		return
	if(!destination && length(SSticker.adventurer_sites))
		destination = pick(SSticker.adventurer_sites)
	if(!length(SSticker.adventurer_sites[destination]))
		message_admins("The adventuring party has no mapped spawn in this round. No players were drafted.")
		return
	var/list/floors = safe_sites()
	for(var/datum/job/submap/adventurer/J in positions)
		if(!length(floors))
			break
		var/list/volunteers = list()
		for(var/mob/new_player/P in lobby)
			if(P.ready && !P.mind?.assigned_role && !P.mind?.assigned_job && eligible(P, J))
				volunteers += P
		while(length(volunteers))
			var/mob/new_player/chosen = pick_n_take(volunteers)
			chosen.mind.assigned_job = J
			chosen.mind.assigned_role = J.title
			// The flock needs a volunteer still available for a normal posting.
			if(istype(mode, /datum/game_mode/nurgle) && mode.check_startable(lobby, null, TRUE))
				chosen.mind.assigned_job = null
				chosen.mind.assigned_role = null
				continue
			floors.Cut(1,2)
			break

/datum/adventuring_party/proc/active()
	return GAME_STATE == RUNLEVEL_GAME && SSticker.adventurers == src && SSticker.mode && !SSticker.mode.explosion_in_progress

/datum/adventuring_party/proc/first_vacancy(mob/M)
	for(var/datum/job/submap/adventurer/J in positions)
		if(!J.current_positions && (!M || eligible(M, J)))
			return J

/datum/adventuring_party/proc/schedule(delay = 15 MINUTES)
	if(active() && first_vacancy() && length(SSticker.adventurer_sites[destination]))
		addtimer(new Callback(src, PROC_REF(recruit), revision), delay)

/datum/adventuring_party/proc/recruit(expected_revision)
	set waitfor = FALSE
	if(!active() || expected_revision != revision || poll || !first_vacancy())
		return
	var/next_poll = world.time + 15 MINUTES
	if(config.enter_allowed && length(safe_sites()))
		poll = new
		var/list/jobs = list()
		for(var/datum/job/submap/adventurer/slot in positions)
			if(!slot.current_positions)
				jobs |= slot.source_job.title
		if(length(jobs) == 1)
			poll.role_name = "Adventurer - [jobs[1]]"
		for(var/mob/observer/ghost/G in GLOB.player_list)
			if(first_vacancy(G))
				poll.invite(G)
		if(length(poll.pending))
			sleep(poll.time_left())
		if(QDELETED(src) || revision != expected_revision || !poll)
			return
		var/list/volunteers = poll.volunteers.Copy()
		QDEL_NULL(poll)
		while(length(volunteers) && active() && config.enter_allowed && first_vacancy() && revision == expected_revision)
			var/mob/observer/ghost/G = pick(volunteers)
			var/client/C = volunteers[G]
			volunteers -= G
			if(C && G?.client == C)
				var/datum/job/submap/adventurer/J = first_vacancy(G)
				if(J)
					spawn_member(G, J)
	if(revision == expected_revision)
		schedule(max(1, next_poll - world.time))

/datum/adventuring_party/proc/spawn_member(mob/M, datum/job/submap/adventurer/slot)
	if(!active() || !slot || !eligible(M, slot))
		return FALSE
	var/list/floors = safe_sites(TRUE)
	if(!length(floors))
		return FALSE
	var/turf/site = pick(floors)
	slot.current_positions++
	var/mob/living/carbon/human/H
	var/mob/new_player/P = M
	if(istype(P))
		var/datum/job/previous_job = P.mind.assigned_job
		P.mind.assigned_job = slot
		H = P.create_character(site)
		if(!H)
			P.mind.assigned_job = previous_job
			slot.current_positions--
			P.new_player_panel()
			return FALSE
		qdel(P)
	else
		H = new(site, SPECIES_HUMAN)
		H.change_gender(slot.required_gender || pick(MALE, FEMALE))
		H.change_pronouns(H.gender == FEMALE ? PRONOUNS_SHE_HER : PRONOUNS_HE_HIM)
		H.age = slot.source_job.ideal_character_age
		if(slot.spawn_origin)
			H.install_native_organ(slot.spawn_origin)
			H.set_cultural_value(TAG_HOMEWORLD, slot.spawn_origin)
		H.fully_replace_character_name(random_name(H.gender))
		if(!slot.prepare_member(H))
			slot.current_positions--
			return FALSE
		H.key = M.key
	H.mind.assigned_role = slot.title
	H.mind.assigned_job = slot
	H.mind.role_alt_title = slot.order
	H.job = slot.title
	H.mind.name = H.real_name
	H.set_id_info(H.wear_id.GetIdCard())
	slot.source_job.finish_training(H, slot.order)
	H.Paralyse(10)
	H.set_stat(UNCONSCIOUS)
	H.UpdateLyingBuckledAndVerbStatus()
	H.show_role_intro("How... did I get here?<br><br>How many days has it been since I saw a friendly face?", TRUE)
	log_admin("[key_name(H)] joined as an adventurer ([slot.order]) at [site.x],[site.y],[site.z].")
	if(!first_vacancy())
		QDEL_NULL(poll)
	return TRUE

/datum/adventuring_party/proc/walkable(turf/T)
	if(!istype(T, /turf/simulated/floor) && !istype(T, /turf/unsimulated/floor/groomlake))
		return FALSE
	if(T.density || is_open_space(T) || T.turf_fire || T.hotspot || LAZYLEN(T.dangerous_objects))
		return FALSE
	if(istype(T, /turf/simulated/floor/exoplanet/water) || istype(T, /turf/simulated/floor/exoplanet/lava))
		return FALSE
	for(var/obj/O in T)
		if(istype(O, /obj/machinery/door/unpowered))
			var/obj/machinery/door/unpowered/D = O
			if(D.locked || !D.allowed(null) || !D.operable())
				return FALSE
		else if(O.density || istype(O, /obj/effect/map_effect/portal) || istype(O, /obj/machinery/door))
			return FALSE
	return TRUE

/datum/adventuring_party/proc/clear_floor(turf/T)
	return walkable(T) && !(locate(/obj/machinery/door) in T) && !(locate(/mob/living) in T) && IsTurfAtmosSafe(T) && !SSradiation.get_rads_at_turf(T)

// Recheck the route on every arrival. A door may have been locked since the draft.
/datum/adventuring_party/proc/arrival_distances(obj/effect/map_effect/portal/cave_stairs/up/stairs)
	var/list/distances = list()
	if(!stairs?.counterpart)
		return distances
	var/turf/start = stairs.get_focused_turf()
	if(!walkable(start))
		return distances
	var/list/queue = list(start)
	distances[start] = 1
	for(var/i = 1, i <= length(queue), i++)
		var/turf/T = queue[i]
		if(distances[T] >= 16)
			break
		for(var/direction in GLOB.cardinal)
			var/turf/next = get_step(T, direction)
			if(next && !distances[next] && walkable(next))
				distances[next] = distances[T] + 1
				queue += next
	return distances

/datum/adventuring_party/proc/safe_sites(reserve = FALSE)
	var/list/groups = SSticker.adventurer_sites[destination]
	if(!length(groups))
		return list()
	var/list/first = groups[1]
	var/list/distances = arrival_distances(first[first[1]])
	// Later arrivals stay with the first member, even if the other area is clear.
	if(spawn_area)
		return clear_sites(spawn_area, distances)
	var/list/best = list()
	var/list/chosen
	for(var/list/group in shuffle(groups))
		var/list/available = clear_sites(group, distances)
		if(length(available) > length(best))
			best = available
			chosen = group
			if(length(best) >= length(positions))
				break
	if(reserve)
		spawn_area = chosen
	return best

/datum/adventuring_party/proc/clear_sites(list/marked, list/distances)
	var/list/sites = list()
	for(var/turf/T in marked)
		if(!distances[T] || !clear_floor(T))
			continue
		var/unsafe = FALSE
		for(var/mob/living/L in range(7, T))
			if(L.stat != DEAD && !(L.mind?.assigned_job in positions))
				unsafe = TRUE
				break
		if(unsafe)
			continue
		for(var/direction in GLOB.cardinal)
			if(clear_floor(get_step(T, direction)))
				sites += T
				break
	return sites

/client/proc/set_adventuring_party()
	set name = "Set Adventuring Party"
	set category = "Round Management"
	if(!check_rights(R_ADMIN))
		return
	if(!(GAME_STATE in list(RUNLEVEL_LOBBY, RUNLEVEL_GAME)))
		to_chat(src, "Set the party in the lobby or after round setup finishes.")
		return
	var/datum/adventuring_party/party = SSticker.adventurers
	var/version = party?.revision
	var/current = 0
	for(var/datum/job/submap/adventurer/J in party?.positions)
		if(J.current_positions)
			current++
	var/total = input(src, "Party size including [current] already spawned. Up to five. Set [current] to close all vacancies. Existing members stay where they are.", "Set Adventuring Party", length(party?.positions) || 1) as null|num
	if(isnull(total) || total < current || total > 5 || round(total) != total)
		return
	var/dungeon
	var/list/choices = list()
	if(total > current)
		var/list/dungeons = list("Random")
		for(var/name in SSticker.adventurer_sites)
			dungeons += name
		if(GAME_STATE == RUNLEVEL_LOBBY && !SSticker.round_sites_generated && !length(SSticker.adventurer_sites))
			dungeons += "Monasterium catacombs"
			dungeons += "Groomlake"
		else if(!length(SSticker.adventurer_sites))
			to_chat(src, "No supported dungeon is loaded.")
			return
		dungeon = input(src, "Choose a starting dungeon. Only loaded dungeons with safe party spawns can be used.", "Set Adventuring Party", party?.destination) as null|anything in dungeons
		if(!dungeon)
			return
		var/list/options = adventurer_choices()
		for(var/i = current + 1 to total)
			var/choice = input(src, "Member [i] of [total]. Commissar and Sister of Battle roll a random variant unless you choose a specific one.", "Set Adventuring Party") as null|anything in options
			if(!choice)
				return
			choices += choice
	if(alert(src, "Keep [current] existing members. New places: [english_list(choices)]. Dungeon: [dungeon || "None"]. Changes after round start open latejoin.", "Set Adventuring Party", "Cancel", "Apply") != "Apply")
		return
	if(!check_rights(R_ADMIN))
		return
	if(!(GAME_STATE in list(RUNLEVEL_LOBBY, RUNLEVEL_GAME)) || SSticker.adventurers != party || party?.revision != version)
		to_chat(src, "Round setup or the party changed. Reopen Set Adventuring Party.")
		return
	for(var/datum/job/submap/adventurer/J in party?.positions)
		if(J.current_positions)
			current--
	if(current)
		to_chat(src, "The roster changed. Reopen Set Adventuring Party.")
		return
	if(dungeon == "Random")
		dungeon = length(SSticker.adventurer_sites) ? pick(SSticker.adventurer_sites) : null
	if(length(choices) && (GAME_STATE == RUNLEVEL_GAME || SSticker.round_sites_generated) && !SSticker.adventurer_sites[dungeon])
		to_chat(src, "That dungeon is unavailable.")
		return
	if(!party)
		party = new
		SSticker.adventurers = party
	if(!party.set_roster(choices, dungeon))
		return
	party.latejoin = GAME_STATE == RUNLEVEL_GAME
	if(party.latejoin)
		party.schedule()
		for(var/mob/new_player/P in GLOB.player_list)
			P.new_player_panel()
	log_and_message_admins("set the adventuring party to [total] at [dungeon || "automatic placement"]. New places: [english_list(choices)].")

