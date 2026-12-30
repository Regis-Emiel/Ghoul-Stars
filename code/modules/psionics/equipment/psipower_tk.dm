/obj/item/psychic_power/telekinesis
	name = "telekinetic grip"
	maintain_cost = 4
	icon_state = "telekinesis"
	var/atom/movable/focus
	var/grip_grade

/proc/telekinetic_reach(grade)
	return min(7, 4 + round(psi_steps(grade)))

/proc/telekinetic_grip_grade(atom/movable/target)
	if(ismob(target))
		var/mob/M = target
		if(M.mob_size >= MOB_HUGE)
			return PSI_RANK_BETA
		if(M.mob_size >= MOB_LARGE)
			return PSI_RANK_GAMMA
	else if(isobj(target))
		var/obj/O = target
		if(istype(O, /obj/item) && O.w_class <= ITEM_SIZE_SMALL)
			return PSI_RANK_THETA
		if(O.w_class >= ITEM_SIZE_HUGE)
			return PSI_RANK_GAMMA
	return PSI_RANK_DELTA

/obj/item/psychic_power/telekinesis/Destroy()
	focus = null
	. = ..()

/obj/item/psychic_power/telekinesis/proc/grip_in_reach()
	if(!owner?.psi?.get_rank(PSI_TELEKINESIS) || owner.psi.unlock_grade(PSI_TELEKINESIS) < PSI_RANK_THETA || !isturf(focus?.loc) || focus.z != owner.psi_origin().z)
		return FALSE
	if(focus.anchored || focus.throwing || !isturf(owner.loc))
		return FALSE
	if(isliving(focus))
		var/mob/living/L = focus
		if(L.buckled)
			return FALSE
	var/grade = min(grip_grade, owner.psi.cast_grade(PSI_TELEKINESIS))
	return grade >= telekinetic_grip_grade(focus) && get_dist(focus, owner.psi_origin()) <= telekinetic_reach(grade) && psi_path_clear(owner.psi_origin(), focus.loc, TRUE)

/obj/item/psychic_power/telekinesis/Process()
	if(!grip_in_reach())
		if(owner)
			owner.drop_from_inventory(src)
		else
			qdel(src)
		return
	. = ..()

/obj/item/psychic_power/telekinesis/proc/set_focus(atom/movable/_focus, grade)
	grip_grade = grade
	focus = _focus
	ClearOverlays()
	var/image/I = image(icon = focus.icon, icon_state = focus.icon_state)
	I.color = focus.color
	I.CopyOverlays(focus)
	AddOverlays(I)
	return TRUE

/obj/item/psychic_power/telekinesis/attack_self(mob/user)
	if(!grip_in_reach() || user.blank_blocks_power(focus))
		return
	return interact_with_focus(user)

/obj/item/psychic_power/telekinesis/proc/interact_with_focus(mob/user)
	user.visible_message(SPAN_NOTICE("\The [user] makes a strange gesture."))
	return focus.do_simple_ranged_interaction(user)

/obj/item/psychic_power/telekinesis/afterattack(atom/target, mob/living/user, proximity)

	if(!target || user != owner || !grip_in_reach() || (!isturf(target) && !isturf(target.loc)) || target.z != user.psi_origin().z || !user.psi.can_use())
		return
	var/mob/living/carbon/human/H = user
	var/combat = istype(H) && H.combat_mode
	var/obj/item/item = focus
	var/launch = combat && istype(item) && item.w_class == ITEM_SIZE_SMALL && target != focus
	if(combat && istype(item) && item.w_class == ITEM_SIZE_TINY && target != focus)
		to_chat(user, SPAN_WARNING("That is too small to launch. Leave combat mode to manipulate it normally."))
		return
	if(launch && (get_turf(target) == focus.loc || !(target in view(user.psi_origin()))))
		return
	if(!user.psi.spend_power(8, target = target))
		return

	user.setClickCooldown(DEFAULT_ATTACK_COOLDOWN * 2)
	user.psi.set_cooldown(8)

	var/user_psi_leech = user.do_psionics_check(5, user)
	if(user_psi_leech)
		to_chat(user, SPAN_WARNING("You reach for \the [target] but your telekinetic power is leeched away by \the [user_psi_leech]..."))
		return

	if(target.do_psionics_check(5, user))
		to_chat(user, SPAN_WARNING("Your telekinetic power skates over \the [target] but cannot get a grip..."))
		return

	if(target == focus)
		interact_with_focus(user)
	else
		user.visible_message(SPAN_DANGER("\The [user] gestures sharply!"))
		var/grade = min(grip_grade, owner.psi.cast_grade(PSI_TELEKINESIS))
		if(launch)
			focus.throw_at(target, 4 + 2 * psi_steps(grade), 4 + round(psi_steps(grade)), owner, spin = FALSE, throw_type = /datum/thrownthing/telekinetic)
		else if(!istype(target, /turf) && istype(focus,/obj/item) && target.Adjacent(focus))
			var/obj/item/I = focus
			var/resolved = I.resolve_attackby(target, user)
			if(!resolved && target && I)
				I.afterattack(target,user,1) // for splashing with beakers
		else
			focus.throw_at(target, 4 + 2 * psi_steps(grade), THROWFORCE_SPEED_DIVISOR, owner, spin = FALSE)
		if(owner)
			owner.drop_from_inventory(src)

// Use the actual item and Bay's impact handling. Flight speed is independent of impact strength.
/datum/thrownthing/telekinetic
	var/list/path

/datum/thrownthing/telekinetic/New(atom/movable/item, atom/aim, distance, impact_speed, mob/caster, datum/callback/on_finish)
	..()
	path = getline(item, target_turf)

/datum/thrownthing/telekinetic/tick()
	if(paused)
		return
	var/atom/movable/item = thrownthing
	if(!isturf(item.loc) || item.throwing != src || item.loc != path[dist_travelled + 1])
		finalize()
		return
	for(var/i = 1 to 3)
		if(dist_travelled >= maxrange || dist_travelled + 1 >= length(path))
			break
		var/turf/next = path[dist_travelled + 2]
		if(hitcheck(next))
			break
		item.Move(next, get_dir(item, next))
		if(QDELETED(item) || item.throwing != src)
			break
		if(item.loc != next)
			finalize()
			break
		dist_travelled++
	if(!QDELETED(item) && item.throwing == src && (dist_travelled >= maxrange || item.loc == target_turf))
		finalize()
