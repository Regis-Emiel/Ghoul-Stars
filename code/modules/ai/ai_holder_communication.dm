// Contains code for speaking and emoting.

/datum/ai_holder
	var/threaten = FALSE				// If hostile and sees a valid target, gives a 'warning' to the target before beginning the attack.
	var/threaten_delay = 3 SECONDS		// How long a 'threat' lasts, until actual fighting starts. If null, the mob never starts the fight but still does the threat.
	var/threaten_timeout = 1 MINUTE		// If the mob threatens someone, they leave, and then come back before this timeout period, the mob escalates to fighting immediately.
	var/last_conflict_time = null		// Last occurance of fighting being used, in world.time.
	var/last_warned
	var/warn_on_hunt = FALSE
	var/planet_wildlife = FALSE
	var/last_threaten_time = null		// Ditto but only for threats.
	var/last_target_time = null			// Ditto for when we last switched targets, used to stop retaliate from gimping mobs

	var/speak_chance = 0				// Probability that the mob talks (this is 'X in 200' chance since even 1/100 is pretty noisy)


// Confusion and blind swings can bypass normal target selection.
/datum/ai_holder/proc/wildlife_attack_ready(atom/A)
	return stance == STANCE_FIGHT && A == target && !isnull(last_threaten_time) && world.time >= last_threaten_time + threaten_delay

/datum/ai_holder/proc/should_threaten()
	if (!threaten || (!hostile && !warn_on_hunt))
		return FALSE // We don't negotiate.
	if (check_attacker(target))
		return FALSE // They (or someone like them) attacked us before, escalate immediately.
	if (!will_threaten(target))
		return FALSE // Pointless to threaten an animal, a mindless drone, or an object.
	if (stance in STANCES_COMBAT)
		return FALSE // We're probably already fighting or recently fought if not in these stances.
	if (!isnull(last_threaten_time) && last_warned == target.name && threaten_delay && last_threaten_time + threaten_timeout > world.time)
		return FALSE
	return TRUE

/datum/ai_holder/proc/warn_target()
	holder.face_atom(target)
	last_threaten_time = world.time
	last_warned = target.name
	if(creature_ai)
		new /obj/temp_visual/combat_alert(holder)
	if(length(holder.say_list?.say_threaten))
		holder.ISay(pick(holder.say_list.say_threaten))
		if(holder.say_list.threaten_sound)
			playsound(holder, holder.say_list.threaten_sound, 50, TRUE)
			return
	else if(creature_ai)
		warning_emote()
	if(creature_ai)
		var/mob/living/simple_animal/S = holder
		if(planet_wildlife)
			S.next_creature_call = 0
		S.creature_call()

/datum/ai_holder/proc/warning_emote()
	holder.visible_message(SPAN_WARNING("\The [holder] turns towards \the [target]!"))

/datum/ai_holder/proc/threaten_target()
	if(!target || !can_pursue(target))
		remove_target()
		return
	var/visible = can_see_target(target)
	var/out_of_range = !pursue_warning && aggression_range && get_dist(holder, target) > aggression_range
	if(!visible || (out_of_range && !(planet_wildlife && check_attacker(target))))
		var/turf/site = target_last_seen_turf
		remove_target()
		if(pursue_warning && site && site.z == holder.z && !stand_ground && !leader && !returns_home)
			investigate(site)
		else if(length(holder.say_list?.say_stand_down))
			holder.ISay(pick(holder.say_list.say_stand_down))
			if(holder.say_list.stand_down_sound)
				playsound(holder, holder.say_list.stand_down_sound, 50, TRUE)
		return
	track_target_position()
	holder.face_atom(target)
	if(threaten_delay && world.time >= last_threaten_time + threaten_delay)
		set_stance(STANCE_FIGHT)
		if(length(holder.say_list?.say_escalate))
			holder.ISay(pick(holder.say_list.say_escalate))

/datum/ai_holder/proc/will_threaten(mob/living/the_target)
	return isliving(the_target)

// Temp defines to make the below code a bit more readable.
#define COMM_SAY				"say"
#define COMM_PREDEF_EMOTE		"predef emote"
#define COMM_AUDIBLE_EMOTE		"audible emote"
#define COMM_VISUAL_EMOTE		"visual emote"

/datum/ai_holder/proc/check_listeners()
	// Check if anyone is around to 'appreciate' what we say.
	for(var/m in viewers(holder))
		var/mob/M = m
		if (M.client)
			return TRUE
	return FALSE // Forever alone. No point doing anything else.

/datum/ai_holder/proc/emote_random()
	var/list/comm_types = list() // What kinds of things can we do?
	if (!holder.say_list)
		return

	if (length(holder.say_list?.speak))
		comm_types += COMM_SAY
	if (length(holder.say_list?.emote_predef))
		comm_types += COMM_PREDEF_EMOTE
	if (length(holder.say_list?.emote_hear))
		comm_types += COMM_AUDIBLE_EMOTE
	if (length(holder.say_list?.emote_see))
		comm_types += COMM_VISUAL_EMOTE

	if (!length(comm_types))
		return // All the relevant lists are empty, so do nothing.

	switch(pick(comm_types))
		if (COMM_SAY)
			holder.ISay(pick(holder.say_list.speak))
		if (COMM_PREDEF_EMOTE)
			holder.emote(pick(holder.say_list.emote_predef))
		if (COMM_AUDIBLE_EMOTE)
			holder.audible_emote(pick(holder.say_list.emote_hear))
			playsound(holder, holder.say_list.emotehear_sound, 50, 1)
		if (COMM_VISUAL_EMOTE)
			holder.visible_emote(pick(holder.say_list.emote_see))
			playsound(holder, holder.say_list.emotesee_sound, 50, 1)

// Override this if you want non-standard idle emote behaviour. E.g., reactions to injury.
/datum/ai_holder/proc/handle_idle_speaking()
	if (!check_listeners())
		return
	emote_random()

#undef COMM_SAY
#undef COMM_PREDEF_EMOTE
#undef COMM_AUDIBLE_EMOTE
#undef COMM_VISUAL_EMOTE

// Handles the holder hearing a mob's say()
// Does nothing by default, override this proc for special behavior.
/datum/ai_holder/proc/on_hear_say(mob/living/speaker, message)
	return

// This is to make responses feel a bit more natural and not instant.
/datum/ai_holder/proc/delayed_say(message, mob/speak_to)
	addtimer(new Callback(src, PROC_REF(do_delayed_say), message, speak_to), rand(1 SECOND, 2 SECONDS))

/datum/ai_holder/proc/do_delayed_say(message, mob/speak_to)
	if (!src || !holder || !can_act())  // We might've died/got deleted/etc in the meantime.
		return

	if (speak_to)
		holder.face_atom(speak_to)
	holder.ISay(message)
