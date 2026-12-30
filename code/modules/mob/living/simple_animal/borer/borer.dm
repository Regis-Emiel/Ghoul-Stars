/mob/living/simple_animal/borer
	name = "daemon"
	real_name = "daemon"
	desc = "A presence bound to a living host."
	icon = null
	invisibility = INVISIBILITY_ABSTRACT
	anchored = TRUE
	status_flags = GODMODE
	density = FALSE
	universal_understand = TRUE

	skillset = /datum/skillset/daemon_voice
	var/datum/mind/host_mind
	var/datum/mind/daemon_mind
	var/host_ckey
	var/daemon_ckey
	var/transferring = FALSE
	var/ending = FALSE
	var/reconnect_until
	var/scan_detectable
	var/next_sense_check
	var/observer_name
	var/controlling
	var/mob/living/carbon/human/host
	var/mob/living/captive_brain/host_brain

/datum/skillset/daemon_voice
	skills_transferable = FALSE

/mob/living/carbon/human/var/mob/living/simple_animal/borer/inhabiting_daemon

/mob/living/carbon/human/get_daemon()
	if(!QDELETED(inhabiting_daemon) && inhabiting_daemon.host == src && inhabiting_daemon.loc == src)
		return inhabiting_daemon

/mob/living/simple_animal/borer/Login()
	var/role = mind?.assigned_role
	. = ..()
	if(!host || !mind || ending)
		return
	if(!daemon_mind)
		daemon_mind = mind
		daemon_ckey = ckey
		if(!GLOB.borers.is_antagonist(mind))
			GLOB.borers.add_antagonist(mind, do_not_equip = TRUE, do_not_announce = TRUE)
	else if(role)
		mind.assigned_role = role

/mob/living/simple_animal/borer/Logout()
	. = ..()
	participant_left()

/mob/living/simple_animal/borer/Initialize(mapload)
	if(!ishuman(loc))
		return INITIALIZE_HINT_QDEL
	host = loc
	if(host.inhabiting_daemon || host.HasTrait(/singleton/trait/daemon_host))
		host = null
		return INITIALIZE_HINT_QDEL
	host.inhabiting_daemon = src
	host_mind = host.mind
	host_ckey = host.ckey
	scan_detectable = prob(10)
	takeover_ready = world.time + 38 MINUTES
	addtimer(new Callback(src, PROC_REF(unlock_takeover)), 38 MINUTES)
	host.status_flags |= PASSEMOTES
	. = ..()
	verbs |= /mob/living/proc/daemon_telepathy

/mob/living/simple_animal/borer/Move()
	return FALSE

/mob/living/simple_animal/borer/Destroy()
	ending = TRUE
	cancel_interaction()
	stop_contest()
	release_host_control()
	QDEL_NULL(host_brain)
	detach_from_host()
	. = ..()

/mob/living/simple_animal/borer/Life()
	if(!check_participants())
		return FALSE

	blinded = host.blinded
	eye_blind = host.eye_blind
	eye_blurry = host.eye_blurry
	sdisabilities = host.sdisabilities & (BLINDED | DEAFENED)

	. = ..()
	if(. && !stat && host)
		check_daemon_sense()
		update_daemon_control()

/mob/living/carbon/human/var/next_daemon_warning

/mob/living/carbon/human/proc/can_sense_daemon()
	if(!psi?.can_use_passive() || !(PSI_TELEPATHY in psi.active_disciplines))
		return FALSE
	var/grade = psi.unlock_grade()
	return grade == PSI_RANK_DELTA || grade == PSI_RANK_GAMMA

/mob/living/simple_animal/borer/proc/check_daemon_sense()
	if(world.time < next_sense_check)
		return
	next_sense_check = world.time + 30 SECONDS
	for(var/mob/living/carbon/human/psyker in range(7, host))
		if(psyker == host || !psyker.client || world.time < psyker.next_daemon_warning || !psyker.can_sense_daemon())
			continue
		if(prob(warp_interference(psyker, host)))
			continue
		psyker.next_daemon_warning = world.time + 2 MINUTES
		to_chat(psyker, SPAN_WARNING("You sense a daemonic presence nearby."))

/mob/living/simple_animal/borer/Stat()
	. = ..()
	statpanel("Status")

	if(evacuation_controller)
		var/eta_status = evacuation_controller.get_status_panel_eta()
		if(eta_status)
			stat(null, eta_status)

	if (client.statpanel == "Status")
		stat("Control", "[control]/100")

/mob/living/simple_animal/borer/proc/valid_pair()
	if(ending || transferring || QDELETED(host) || host.get_daemon() != src || host.stat == DEAD || !host_mind || !daemon_mind || host_mind == daemon_mind)
		return FALSE
	if((host_ckey && host_ckey != ckey(host_mind.key)) || (daemon_ckey && daemon_ckey != ckey(daemon_mind.key)))
		return FALSE
	if(controlling)
		return host.mind == daemon_mind && daemon_mind.current == host && !QDELETED(host_brain) && host_brain.loc == src && host_brain.mind == host_mind && host_mind.current == host_brain
	return mind == daemon_mind && daemon_mind.current == src && host.mind == host_mind && host_mind.current == host

/mob/living/simple_animal/borer/proc/participant_left()
	if(ending || transferring || QDELETED(src))
		return
	cancel_interaction()
	stop_contest()
	// Logout runs inside a key change. Wait until BYOND has finished moving it.
	addtimer(new Callback(src, PROC_REF(check_participants)), 0)

/mob/living/simple_animal/borer/proc/check_participants()
	if(ending || transferring)
		return FALSE
	if(!valid_pair())
		end_possession()
		return FALSE
	if(controlling && (!host.client || !host_brain.client || world.time >= borrow_ends))
		release_host_control()
	if(host.client && (controlling ? host_brain.client : client))
		reconnect_until = null
		return TRUE
	cancel_interaction()
	stop_contest()
	if(!key || !host.key || (reconnect_until && world.time >= reconnect_until))
		end_possession()
	else if(!reconnect_until)
		reconnect_until = world.time + 2 MINUTES
	return FALSE

// Close the old UI and move the IP and computer ID with the player.
/mob/living/simple_animal/borer/proc/move_participant(datum/mind/participant, mob/living/destination)
	var/mob/living/previous = participant.current
	SSnano.close_user_uis(previous)
	previous.unset_machine()
	if(previous.client)
		show_browser(previous, null, "window=memory")
	var/old_id = previous.computer_id
	var/old_ip = previous.lastKnownIP
	previous.computer_id = null
	previous.lastKnownIP = null
	participant.transfer_to(destination, TRUE)
	if(!destination.client)
		destination.computer_id = old_id
		destination.lastKnownIP = old_ip

/mob/living/simple_animal/borer/proc/start_borrow()
	if(!valid_pair() || controlling || contest_active || host.stat != CONSCIOUS || control <= 0 || world.time < borrow_ready)
		return FALSE
	cancel_interaction()
	transferring = TRUE
	borrow_ready = world.time + 5 MINUTES
	borrow_ends = world.time + (20 + control) SECONDS
	host_brain = new(src)
	host_brain.SetName(host.name)
	host_brain.real_name = host.real_name
	move_participant(host_mind, host_brain)
	move_participant(daemon_mind, host)
	controlling = TRUE
	host.verbs |= list(/mob/living/carbon/proc/release_control, /mob/living/proc/daemon_telepathy)
	transferring = FALSE
	to_chat(host, SPAN_DANGER("Your host yields."))
	return TRUE

/mob/living/simple_animal/borer/proc/release_host_control()
	if(!controlling || transferring)
		return
	transferring = TRUE
	controlling = FALSE
	borrow_ends = null
	if(host)
		host.verbs -= list(/mob/living/carbon/proc/release_control, /mob/living/proc/daemon_telepathy)
		if(host.mind == daemon_mind && daemon_mind?.current == host)
			move_participant(daemon_mind, src)
		if(!QDELETED(host) && !host.mind && host_brain && host_brain.mind == host_mind && host_mind?.current == host_brain)
			move_participant(host_mind, host)
	QDEL_NULL(host_brain)
	transferring = FALSE

/mob/living/simple_animal/borer/proc/end_possession(message = "You lose your host and are dragged back into the Warp.")
	if(ending || QDELETED(src))
		return
	ending = TRUE
	cancel_interaction()
	stop_contest()
	release_host_control()
	detach_from_host()
	death(FALSE, "no message", message)
	var/mob/observer/ghost/ghost = ghostize(FALSE)
	if(ghost)
		ghost.set_appearance(null)
		if(observer_name)
			ghost.SetName(observer_name)
			ghost.real_name = observer_name
	qdel(src)

/mob/living/simple_animal/borer/proc/detach_from_host(manifesting = FALSE)
	if(!host || host.inhabiting_daemon != src)
		return
	var/mob/living/carbon/human/former_host = host
	host = null
	former_host.inhabiting_daemon = null
	if(!(locate(/obj/item/holder) in former_host))
		former_host.status_flags &= ~PASSEMOTES
	if(!manifesting && !QDELETED(former_host))
		former_host.revoke_daemon_boons()

// Possession swaps skip this check. Other mind transfers end the bargain.
/datum/mind/proc/prepare_possession_transfer(mob/living/destination)
	if(istype(destination, /mob/living/captive_brain) || istype(destination, /mob/living/simple_animal/borer))
		return FALSE
	var/mob/living/simple_animal/borer/daemon = current?.get_daemon()
	if(istype(current, /mob/living/simple_animal/borer))
		daemon = current
	else if(istype(current, /mob/living/captive_brain) && istype(current.loc, /mob/living/simple_animal/borer))
		daemon = current.loc
	if(daemon)
		var/is_daemon = daemon.daemon_mind == src
		daemon.end_possession()
		if(is_daemon || !current || current.mind != src)
			return FALSE
	if(ishuman(current))
		var/mob/living/carbon/human/old_body = current
		old_body.allow_daemon_possession = FALSE
		old_body.end_displaced_possession()
	if(ishuman(destination))
		var/mob/living/carbon/human/body = destination
		body.inhabiting_daemon?.end_possession()
		body.end_displaced_possession()
		if(body.mind || isliving(current))
			body.allow_daemon_possession = FALSE
	return TRUE

/mob/living/simple_animal/borer/flash_eyes(intensity, override_blindness_check, affect_silicon, visual, type)
	intensity *= 1.5
	. = ..()
