/mob/living/carbon/human/var/datum/disconnected_slot/disconnected_slot

/mob/living/carbon/human/Logout()
	chimera_coma?.release_client()
	inhabiting_daemon?.participant_left()
	set_combat_mode(FALSE)
	..()
	if(species) species.handle_logout_special(src)
	if(key && stat != DEAD && mind?.assigned_job?.replace_on_disconnect && !QDELETED(src))
		QDEL_NULL(disconnected_slot)
		disconnected_slot = new(src)
	return

/datum/disconnected_slot
	var/mob/living/carbon/human/body
	var/datum/mind/player
	var/datum/job/position
	var/player_key
	var/disconnected_at

/datum/disconnected_slot/New(mob/living/carbon/human/H)
	..()
	body = H
	player = H.mind
	position = player.assigned_job
	player_key = H.key
	disconnected_at = H.logout_time
	LAZYADD(position.disconnected_slots, src)
	addtimer(new Callback(src, PROC_REF(retire), "disconnected for 30 minutes"), 30 MINUTES)

/datum/disconnected_slot/Destroy()
	if(position)
		LAZYREMOVE(position.disconnected_slots, src)
	if(body?.disconnected_slot == src)
		body.disconnected_slot = null
	body = null
	position = null
	player = null
	return ..()

/datum/disconnected_slot/proc/available()
	if(QDELETED(src) || QDELETED(body) || body.client || !body.key || body.key != player_key)
		return FALSE
	if(body.disconnected_slot != src || body.logout_time != disconnected_at || world.time < disconnected_at + 15 MINUTES)
		return FALSE
	if(GAME_STATE != RUNLEVEL_GAME || body.stat == DEAD || body.teleop || istype(body.loc, /obj/machinery/cryopod))
		return FALSE
	if(QDELETED(player) || body.mind != player || player.current != body || player.assigned_job != position)
		return FALSE
	if(QDELETED(position) || !position.replace_on_disconnect || position.drafted_only || position.current_positions <= 0)
		return FALSE
	if(is_special_character(player) || player.chaos_oath || player.genestealer || body.inhabiting_daemon || body.exorcism || body.HasTrait(/singleton/trait/daemon_host))
		return FALSE
	return TRUE

/datum/disconnected_slot/proc/retire(reason)
	if(!available())
		qdel(src)
		return
	body.death()
	if(QDELETED(body) || body.stat != DEAD || body.client || body.mind != player || player.assigned_job != position)
		qdel(src)
		return

	// Retire the player as cryostorage does, but leave the corpse and equipment behind.
	player.active = FALSE
	player.assigned_job = null
	body.ckey = null
	position.clear_slot()
	log_and_message_admins("[player_key]'s [position.title] assignment ended ([reason]).", body)
	qdel(src)
