/datum/grab/normal/struggle
	state_name = NORM_STRUGGLE
	fancy_desc = "holding"

	upgrab_name = NORM_AGGRESSIVE
	downgrab_name = NORM_PASSIVE

	shift = 8

	stop_move = 1
	reverse_facing = 0
	can_absorb = 0
	point_blank_mult = 1
	same_tile = 0
	breakability = 4

	grab_slowdown = 6
	upgrade_cooldown = 20

	can_downgrade_on_resist = 0

	icon_state = "reinforce"

	break_chance_table = list(35, 40, 45, 50, 55, 60, 65)


/datum/grab/normal/struggle/process_effect(obj/item/grab/G)
	var/mob/living/carbon/human/affecting = G.affecting
	var/mob/living/carbon/human/assailant = G.assailant
	var/datum/pronouns/pronouns = assailant.choose_from_pronouns()

	if (assailant.incapacitated(INCAPACITATION_ALL))
		affecting.visible_message(SPAN_WARNING("\The [assailant] lets go of [pronouns.his] grab!"))
		qdel(G)
		return

	if(affecting.incapacitated(INCAPACITATION_UNRESISTING) || affecting.a_intent == I_HELP)
		affecting.visible_message(SPAN_WARNING("\The [affecting] isn't prepared to fight back as \the [assailant] tightens [pronouns.his] grip!"))
		G.done_struggle = TRUE
		G.upgrade(TRUE)

/datum/grab/normal/struggle/enter_as_up(obj/item/grab/G)
	var/mob/living/carbon/human/affecting = G.affecting
	var/mob/living/carbon/human/assailant = G.assailant
	var/datum/pronouns/pronouns = assailant.choose_from_pronouns()

	if(affecting.incapacitated(INCAPACITATION_UNRESISTING) || affecting.a_intent == I_HELP)
		affecting.visible_message(SPAN_WARNING("\The [affecting] isn't prepared to fight back as \the [assailant] tightens [pronouns.his] grip!"))
		G.done_struggle = TRUE
		G.upgrade(TRUE)
	else
		affecting.visible_message(SPAN_WARNING("\The [affecting] struggles against \the [assailant]!"))
		G.done_struggle = FALSE
		addtimer(new Callback(G, TYPE_PROC_REF(/obj/item/grab, resist_struggle), G.revision), 1 SECOND)
		resolve_struggle(G)

/datum/grab/normal/struggle/proc/contested_grab_time(mob/living/carbon/human/assailant, mob/living/carbon/human/affecting)
	var/size_advantage = clamp(size_difference(assailant, affecting), -2, 2)
	var/size_multiplier = 1 - size_advantage * (size_advantage > 0 ? 0.22 : 0.20)
	var/duration = round(upgrade_cooldown * size_multiplier * assailant.grapple_multiplier("duration"))
	// do_after checks once per decisecond. Roll the fractional saving after the usual rounding.
	var/saved = duration * assailant.vigor_control_bonus() / 100
	var/whole = round(saved)
	return max(1, duration - whole - prob(100 * (saved - whole)))

/datum/grab/normal/struggle/proc/resolve_struggle(obj/item/grab/G)
	set waitfor = FALSE
	var/version = G.revision
	var/mob/holder = G.assailant
	var/mob/victim = G.affecting
	var/completed = do_after(holder, contested_grab_time(holder, victim), G, DO_DEFAULT | DO_USER_CAN_MOVE)
	if(QDELETED(G) || G.current_grab != src || G.revision != version)
		return
	if(completed && G.valid_action(version, holder, victim) && !holder.incapacitated(INCAPACITATION_ALL))
		G.done_struggle = TRUE
		G.upgrade(TRUE)
	else
		G.downgrade()

/obj/item/grab/proc/resist_struggle(version)
	if(current_grab.state_name == NORM_STRUGGLE && valid_action(version, assailant, affecting))
		handle_resist()

/datum/grab/normal/struggle/can_upgrade(obj/item/grab/G)
	return G.done_struggle

/datum/grab/normal/struggle/on_hit_disarm(obj/item/grab/normal/G)
	to_chat(G.assailant, SPAN_WARNING("Your grip isn't strong enough to pin."))
	return FALSE

/datum/grab/normal/struggle/on_hit_grab(obj/item/grab/normal/G)
	to_chat(G.assailant, SPAN_WARNING("Your grip isn't strong enough to jointlock."))
	return FALSE

/datum/grab/normal/struggle/on_hit_harm(obj/item/grab/normal/G)
	to_chat(G.assailant, SPAN_WARNING("Your grip isn't strong enough to dislocate."))
	return FALSE

/datum/grab/normal/struggle/resolve_openhand_attack(obj/item/grab/G)
	return FALSE
