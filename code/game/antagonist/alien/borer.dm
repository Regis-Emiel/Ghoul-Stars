GLOBAL_DATUM_INIT(borers, /datum/antagonist/borer, new)

/datum/antagonist/borer
	id = MODE_DAEMON_HOST
	role_text = "Daemon Host"
	role_text_plural = "Daemon Hosts"
	flags = ANTAG_OVERRIDE_JOB

	mob_path = /mob/living/simple_animal/borer
	welcome_text = "You are bound to your host. If your host dies, you die. Use Daemonic Telepathy to address all cults, or Alt-click a visible person to whisper to them alone."
	antaghud_indicator = null
	skill_setter = null
	hard_cap = 1
	hard_cap_round = 1
	suspicion_chance = 0

	var/possessions_spawned = 0
	var/list/possession_participants = list()

/hook/roundstart/proc/schedule_daemon_possession()
	if(istype(SSticker.mode, /datum/game_mode/genestealer))
		return TRUE
	addtimer(new Callback(GLOB.borers, TYPE_PROC_REF(/datum/antagonist/borer, roll_midround_possession)), 30 MINUTES)
	return TRUE

/datum/antagonist/borer/proc/has_possession_slot(limit, population, spawned = possessions_spawned)
	return spawned < min(limit, population >= 40 ? 2 : 1)

/datum/antagonist/borer/proc/possession_available(limit)
	return GAME_STATE == RUNLEVEL_GAME && !istype(SSticker.mode, /datum/game_mode/genestealer) && has_possession_slot(limit, length(GLOB.clients))

/datum/antagonist/borer/proc/roll_midround_possession()
	if(GAME_STATE != RUNLEVEL_GAME || istype(SSticker.mode, /datum/game_mode/genestealer))
		return

	// An earlier Perils possession also fills the first slot.
	if(possessions_spawned || try_midround_possession())
		addtimer(new Callback(src, PROC_REF(try_second_daemon)), 10 MINUTES)
	else
		addtimer(new Callback(src, PROC_REF(try_midround_possession)), 15 MINUTES)

/datum/antagonist/borer/proc/try_second_daemon()
	if(possessions_spawned == 1 && possession_available(2))
		try_midround_possession(2)

/datum/antagonist/borer/proc/perils_chance(stage, sanity)
	if(stage == 3 && sanity < DAEMON_LOW_SANITY)
		return DAEMON_POSSESSION_CHANCE
	if(stage == 4)
		return DAEMON_POSSESSION_CHANCE + (sanity < DAEMON_LOW_SANITY ? 10 : 0)
	return 0

/datum/antagonist/borer/proc/try_perils_possession(mob/living/carbon/human/caster, stage)
	if(GAME_STATE != RUNLEVEL_GAME || istype(SSticker.mode, /datum/game_mode/genestealer))
		return FALSE
	var/chance = perils_chance(stage, caster.sanity)
	if(!chance || !eligible_host(caster, stage == 4))
		return FALSE
	if(!possession_available(2) || !prob(chance))
		return FALSE
	return possess_host(caster, 2, stage == 4)

/datum/antagonist/borer/proc/eligible_host(mob/living/carbon/human/H, ignore_sanity = FALSE)
	if(QDELETED(H) || !H.client || !H.mind || H.mind.current != H || H.stat == DEAD || !H.allow_daemon_possession || (H.status_flags & NO_ANTAG) || H.isSynthetic())
		return FALSE
	if((H.ckey in possession_participants) || H.HasTrait(/singleton/trait/daemon_host))
		return FALSE
	return (ignore_sanity || H.sanity < DAEMON_LOW_SANITY) && H.get_effective_warp_sensitivity() >= 5 && !H.inhabiting_daemon

/datum/antagonist/borer/proc/try_midround_possession(spawn_limit = 1)
	if(!possession_available(spawn_limit) || !prob(DAEMON_POSSESSION_CHANCE))
		return FALSE

	var/list/hosts = list()
	for(var/mob/living/carbon/human/H in GLOB.player_list)
		if(eligible_host(H))
			hosts += H
	if(!length(hosts))
		return FALSE
	return possess_host(pick(hosts), spawn_limit)

/datum/antagonist/borer/proc/eligible_volunteer(mob/observer/ghost/G)
	if(QDELETED(G) || !G.client || G.admin_ghosted || (G.ckey in possession_participants))
		return FALSE
	if(!G.MayRespawn(FALSE, config.respawn_delay) || (G.mind?.current && G.mind.current.stat != DEAD))
		return FALSE
	if(config.use_age_restriction_for_jobs && isnum(G.client.player_age) && isnum(min_player_age) && G.client.player_age < min_player_age)
		return FALSE
	return G.client.wishes_to_be_role(id) && !jobban_isbanned(G, id)

/datum/antagonist/borer/proc/possess_host(mob/living/carbon/human/host, limit, ignore_sanity = FALSE)
	var/list/volunteers = list()
	for(var/mob/observer/ghost/G in GLOB.player_list)
		if(eligible_volunteer(G))
			volunteers += G
	if(!length(volunteers))
		return FALSE

	var/mob/observer/ghost/volunteer = pick(volunteers)
	if(!possession_available(limit) || !eligible_host(host, ignore_sanity) || !eligible_volunteer(volunteer))
		return FALSE
	var/host_key = host.ckey
	var/volunteer_key = volunteer.ckey
	var/mob/living/simple_animal/borer/daemon = new(host)
	if(QDELETED(daemon))
		return FALSE
	daemon.observer_name = volunteer.real_name
	daemon.key = volunteer.key
	if(!daemon.client || daemon.ckey != volunteer_key || !host.client || host.ckey != host_key || !daemon.valid_pair() || !is_antagonist(daemon.mind) || !possession_available(limit))
		if(daemon.mind && is_antagonist(daemon.mind))
			remove_antagonist(daemon.mind)
		if(!QDELETED(volunteer) && daemon.key)
			volunteer.key = daemon.key
		daemon.end_possession()
		return FALSE
	possessions_spawned++
	possession_participants |= list(host_key, volunteer_key)
	to_chat(host, SPAN_WARNING("You feel something in your head."))
	log_admin("[key_name(daemon)] was selected as a Daemon Host inhabiting [key_name(host)].")
	return TRUE

/datum/antagonist/borer/can_become_antag_detailed(datum/mind/player, ignore_role)
	if(!istype(player?.current, /mob/living/simple_animal/borer) && !istype(player?.current, /mob/living/carbon/human/daemon_host))
		return "This character is not a daemon."
	return ..()

/datum/antagonist/borer/get_welcome_text(mob/recipient)
	if(istype(recipient, /mob/living/carbon/human/daemon_host))
		return "You are a Daemon Host. Anyone close to you burns in your hellfire.<br>Daemonic Telepathy reaches every cult. Alt-click someone in sight to whisper to them alone.<br>Warp Step takes you a short distance. Warp Return brings you back to your mark on this deck."
	return ..()
