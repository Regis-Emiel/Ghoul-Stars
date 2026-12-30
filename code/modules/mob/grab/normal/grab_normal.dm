/obj/item/grab/normal
	type_name = GRAB_NORMAL
	start_grab_name = NORM_PASSIVE

/obj/item/grab/normal/init()
	var/overpowers_target = assailant.species.grapple_rank > affecting.species.grapple_rank
	if(overpowers_target)
		current_grab = all_grabstates[NORM_AGGRESSIVE]
		last_upgrade = world.time
	if(!(. = ..()))
		return
	var/obj/O = get_targeted_organ()
	if(affecting != assailant)
		visible_message(SPAN_WARNING("\The [assailant] has grabbed \the [affecting]'s [O.name]!"))
	else
		var/datum/pronouns/P = assailant.choose_from_pronouns()
		visible_message(SPAN_NOTICE("\The [assailant] has grabbed [P.his] [O.name]!"))

	if(affecting != assailant && !overpowers_target && affecting.a_intent != I_HELP)
		upgrade(TRUE)

/datum/grab/normal
	type_name = GRAB_NORMAL

	var/drop_headbutt = 1

	icon = 'icons/mob/screen1.dmi'

	help_action = "inspect"
	disarm_action = "pin"
	grab_action = "jointlock"
	harm_action = "dislocate"

/datum/grab/normal/on_hit_help(obj/item/grab/normal/G)
	var/obj/item/organ/external/O = G.get_targeted_organ()
	if(O)
		O.inspect(G.assailant)
		return TRUE
	else return FALSE

/datum/grab/normal/on_hit_disarm(obj/item/grab/G)
	var/mob/living/carbon/human/affecting = G.affecting
	var/mob/living/carbon/human/assailant = G.assailant

	if(affecting.lying)
		return FALSE
	affecting.visible_message(SPAN_NOTICE("\The [assailant] is trying to pin \the [affecting] to the ground!"))
	if(!G.timed_action(action_cooldown - 1) || affecting.lying)
		return FALSE
	affecting.Weaken(2)
	affecting.visible_message(SPAN_NOTICE("\The [assailant] pins \the [affecting] to the ground!"))
	return TRUE

/datum/grab/normal/on_hit_grab(obj/item/grab/G)
	var/obj/item/organ/external/O = G.get_targeted_organ()
	var/mob/living/carbon/human/assailant = G.assailant
	var/mob/living/carbon/human/affecting = G.affecting

	if (!assailant.skill_check(SKILL_COMBAT, SKILL_TRAINED))
		to_chat(assailant, SPAN_NOTICE("You don't know how to do a jointlock!"))
		return FALSE

	if(!O)
		to_chat(assailant, SPAN_WARNING("\The [affecting] is missing that body part!"))
		return FALSE

	assailant.visible_message(SPAN_CLASS("danger", "\The [assailant] begins to [pick("bend", "twist")] \the [affecting]'s [O.name] into a jointlock!"))
	if(!G.timed_action(action_cooldown - 1))
		return FALSE
	if(!assailant.melee_attempt(SKILL_TRAINED))
		to_chat(assailant, SPAN_WARNING("You lose your grip on the joint."))
		return FALSE
	O.jointlock(assailant)
	assailant.visible_message(SPAN_DANGER("\The [affecting]'s [O.name] is twisted!"))
	playsound(assailant.loc, 'sound/weapons/thudswoosh.ogg', 50, 1, -1)
	return TRUE

/datum/grab/normal/on_hit_harm(obj/item/grab/G)
	var/obj/item/organ/external/O = G.get_targeted_organ()
	var/mob/living/carbon/human/assailant = G.assailant
	var/mob/living/carbon/human/affecting = G.affecting

	if (!assailant.skill_check(SKILL_COMBAT, SKILL_TRAINED))
		to_chat(assailant, SPAN_NOTICE("You don't know how to dislocate a joint!"))
		return FALSE

	if (!O)
		to_chat(assailant, SPAN_WARNING("\The [affecting] is missing that body part!"))
		return FALSE

	if(O.dislocated)
		to_chat(assailant, SPAN_WARNING("You cannot dislocate that joint."))
		return FALSE
	assailant.visible_message(SPAN_DANGER("\The [assailant] begins to dislocate \the [affecting]'s [O.joint]!"))
	if(!G.timed_action(action_cooldown - 1) || O.dislocated)
		return FALSE
	if(!assailant.melee_attempt(SKILL_TRAINED))
		to_chat(assailant, SPAN_WARNING("You lose your grip on the joint."))
		return FALSE
	O.dislocate(1)
	assailant.visible_message(SPAN_DANGER("\The [affecting]'s [O.joint] [pick("gives way","snaps","crumbles","gives in")]!"))
	playsound(assailant.loc, 'sound/weapons/thudswoosh.ogg', 50, 1, -1)
	return TRUE

/datum/grab/normal/resolve_openhand_attack(obj/item/grab/G)
	if(G.assailant.a_intent != I_HELP)
		if(G.assailant.zone_sel.selecting == BP_HEAD)
			if(headbutt(G))
				if(drop_headbutt)
					let_go(G)
				return TRUE
		else if(G.assailant.zone_sel.selecting == BP_EYES)
			if(attack_eye(G))
				return TRUE
	return 0

/datum/grab/normal/proc/attack_eye(obj/item/grab/G)
	var/mob/living/carbon/human/attacker = G.assailant
	var/mob/living/carbon/human/target = G.affecting

	var/datum/unarmed_attack/attack = attacker.get_unarmed_attack(target, BP_EYES)

	if(!attack)
		return
	for(var/obj/item/protection in list(target.head, target.wear_mask, target.glasses))
		if(protection && (protection.body_parts_covered & EYES))
			to_chat(attacker, SPAN_DANGER("You're going to need to remove the eye covering first."))
			return
	if(!target.has_eyes())
		to_chat(attacker, SPAN_DANGER("You cannot locate any eyes on \the [target]!"))
		return

	admin_attack_log(attacker, target, "Grab attacked the victim's eyes.", "Had their eyes grab attacked.", "attacked the eyes, using a grab action, of")

	attack.handle_eye_attack(attacker, target)
	return TRUE

/datum/grab/normal/proc/headbutt(obj/item/grab/G)
	var/mob/living/carbon/human/attacker = G.assailant
	var/mob/living/carbon/human/target = G.affecting
	var/datum/pronouns/pronouns = attacker.choose_from_pronouns()

	if(!attacker.skill_check(SKILL_COMBAT, SKILL_BASIC))
		return

	if(target.lying)
		return

	var/damage = 20
	var/obj/item/clothing/hat = attacker.head
	var/damage_flags = 0
	if(istype(hat))
		damage += hat.force * 3
		damage_flags = hat.damage_flags()

	if(damage_flags & DAMAGE_FLAG_SHARP)
		attacker.visible_message(SPAN_CLASS("danger", "\The [attacker] gores \the [target][istype(hat)? " with \the [hat]" : ""]!"))
	else
		attacker.visible_message(SPAN_DANGER("\The [attacker] thrusts [pronouns.his] head into \the [target]'s skull!"))

	var/list/impact = list()
	target.apply_damage(damage, DAMAGE_BRUTE, BP_HEAD, damage_flags | DAMAGE_FLAG_MELEE, pact_source = attacker, hit_result = impact)
	attacker.apply_damage(10, DAMAGE_BRUTE, BP_HEAD)

	if(impact["blocked"] < 0.5 && target.headcheck(BP_HEAD) && prob(damage))
		target.apply_effect(20, EFFECT_PARALYZE)
		target.visible_message(SPAN_DANGER("[target] [target.species.get_knockout_message(target)]"))

	playsound(attacker.loc, "swing_hit", 25, 1, -1)

	admin_attack_log(attacker, target, "Headbutted their victim.", "Was headbutted.", "headbutted")
	return TRUE

// Handles special targeting like eyes and mouth being covered.
/datum/grab/normal/special_target_effect(obj/item/grab/G)
	switch(G.target_zone)
		if(BP_MOUTH)
			G.affecting.silent = max(2, G.affecting.silent)
		if(BP_EYES)
			G.affecting.eye_blind = max(2, G.affecting.eye_blind)

// Handles when they change targeted areas and something is supposed to happen.
/datum/grab/normal/special_target_change(obj/item/grab/G, old_zone, new_zone)
	if(old_zone != BP_HEAD && old_zone != BP_CHEST)
		return
	switch(new_zone)
		if(BP_MOUTH)
			G.assailant.visible_message(SPAN_WARNING("\The [G.assailant] covers \the [G.affecting]'s mouth!"))
		if(BP_EYES)
			G.assailant.visible_message(SPAN_WARNING("\The [G.assailant] covers \the [G.affecting]'s eyes!"))


/datum/grab/normal/check_special_target(obj/item/grab/G, zone)
	switch(zone)
		if(BP_MOUTH)
			return G.affecting.check_has_mouth()
		if(BP_EYES)
			return G.affecting.has_eyes()
	return TRUE

/datum/grab/normal/resolve_item_attack(obj/item/grab/G, mob/living/carbon/human/user, obj/item/I, target_zone)
	if(user.a_intent != I_HURT || user.get_active_hand() != I || !I.edge || !I.force || I.damtype != DAMAGE_BRUTE)
		return FALSE
	if(target_zone == BP_HEAD || target_zone == BP_MOUTH)
		if(G.neck_target())
			return attack_throat(G, I, user)
	else if(target_zone == G.target_zone)
		return attack_tendons(G, I, user, target_zone)
	return FALSE

/datum/grab/normal/proc/attack_throat(obj/item/grab/G, obj/item/W, mob/living/carbon/human/user)
	var/mob/living/carbon/human/affecting = G.affecting
	user.visible_message(SPAN_DANGER("\The [user] begins to slit \the [affecting]'s throat with \the [W]!"))
	user.next_move = world.time + 20
	if(!G.timed_action(2 SECONDS * user.skill_delay_mult(SKILL_COMBAT), W) || !W.edge || !W.force || W.damtype != DAMAGE_BRUTE)
		return TRUE

	G.action_used()
	var/list/wear = list()
	var/list/impact = list()
	var/damage = min(W.force * 2.5, 30)
	var/flags = W.damage_flags() | DAMAGE_FLAG_MELEE
	for(var/i in 1 to 3)
		affecting.apply_damage(damage, W.damtype, BP_HEAD, flags, used_weapon = W, armor_pen = W.armor_penetration, pact_source = user, hit_result = impact, pending_wear = wear)
		if(QDELETED(affecting) || affecting.stat == DEAD || !affecting.has_organ(BP_HEAD))
			break
	commit_armor_wear(wear)
	if(impact["dealt"])
		user.visible_message(SPAN_DANGER("\The [user] slit \the [affecting]'s throat open with \the [W]!"))
		if(W.hitsound)
			playsound(affecting.loc, W.hitsound, 50, 1, -1)
		admin_attack_log(user, affecting, "Knifed their victim", "Was knifed", "knifed")
	else
		user.visible_message(SPAN_WARNING("\The [user] fails to cut \the [affecting]'s throat."))
	return TRUE

/datum/grab/normal/proc/attack_tendons(obj/item/grab/G, obj/item/W, mob/living/carbon/human/user, target_zone)
	var/mob/living/carbon/human/affecting = G.affecting
	if(!user.skill_check(SKILL_COMBAT, SKILL_TRAINED))
		return FALSE
	var/obj/item/organ/external/O = affecting.get_organ(target_zone)
	if(!O || O.is_stump() || !(O.limb_flags & ORGAN_FLAG_HAS_TENDON) || (O.status & ORGAN_TENDON_CUT))
		return FALSE
	user.visible_message(SPAN_DANGER("\The [user] begins to cut \the [affecting]'s [O.tendon_name] with \the [W]!"))
	user.next_move = world.time + 20
	if(!G.timed_action(2 SECONDS, W) || !W.edge || !W.force || W.damtype != DAMAGE_BRUTE || !user.melee_attempt(SKILL_TRAINED) || !O.sever_tendon())
		return TRUE
	G.action_used()
	user.visible_message(SPAN_DANGER("\The [user] cut \the [affecting]'s [O.tendon_name] with \the [W]!"))
	if(W.hitsound)
		playsound(affecting.loc, W.hitsound, 50, 1, -1)
	admin_attack_log(user, affecting, "hamstrung their victim", "was hamstrung", "hamstrung")
	return TRUE
