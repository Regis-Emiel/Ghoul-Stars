/datum/species/proc/attempt_grab(mob/living/carbon/human/grabber, atom/movable/target, grab_type)
	if(grabber != target)
		grabber.visible_message(SPAN_DANGER("[grabber] attempted to grab \the [target]!"))
		var/mob/living/victim = target
		if(istype(victim) && grabber.Adjacent(victim) && !grabber.get_active_hand() && victim.evade_grapple(grabber))
			return FALSE
	return grabber.make_grab(grabber, target, grab_type)
