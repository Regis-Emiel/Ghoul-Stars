/datum/grab

	var/type_name
	var/state_name
	var/fancy_desc

	var/datum/grab/upgrab						// The grab that this will upgrade to if it upgrades, null means no upgrade
	var/datum/grab/downgrab						// The grab that this will downgrade to if it downgrades, null means break grab on downgrade

	var/datum/time_counter						// For things that need to be timed

	var/stop_move = 0							// Whether or not the grabbed person can move out of the grab
	var/force_stand = 0							// Whether or not the grabbed person is forced to be standing
	var/reverse_facing = 0						// Whether the person being grabbed is facing forwards or backwards.
	var/can_absorb = 0							// Whether this grab state is strong enough to, as a genestealer, absorb the person you're grabbing.
	var/shield_assailant = 0					// Whether the person you're grabbing will shield you from bullets.,,
	var/point_blank_mult = 1					// How much the grab increases point blank damage.
	var/damage_stage = 1						// Affects how much damage is being dealt using certain actions.
	var/same_tile = 0							// If the grabbed person and the grabbing person are on the same tile.
	var/ladder_carry = 0						// If the grabber can carry the grabbed person up or down ladders.
	var/can_throw = 0							// If the grabber can throw the person grabbed.
	var/downgrade_on_action = 0					// If the grab needs to be downgraded when the grabber does stuff.
	var/downgrade_on_move = 0					// If the grab needs to be downgraded when the grabber moves.
	var/force_danger = 0						// If the grab is strong enough to be able to force someone to do something harmful to them.
	var/restrains = 0							// If the grab acts like cuffs and prevents action from the victim.

	var/grab_slowdown = 5

	var/shift = 0

	var/success_up = "You upgrade the grab."
	var/success_down = "You downgrade the grab."

	var/fail_up = "You fail to upgrade the grab."
	var/fail_down = "You fail to downgrade the grab."

	var/upgrab_name
	var/downgrab_name

	var/icon
	var/icon_state

	var/upgrade_cooldown = 40
	var/action_cooldown = 40

	var/can_downgrade_on_resist = 1
	var/list/break_chance_table = list(100)
	var/breakability = 2

	var/can_grab_self = 1

	// The names of different intents for use in attack logs
	var/help_action = "help intent"
	var/disarm_action = "disarm intent"
	var/grab_action = "grab intent"
	var/harm_action = "harm intent"

/*
	These procs shouldn't be overriden in the children unless you know what you're doing with them; they handle important core functions.
	Even if you do override them, you should likely be using ..() if you want the behaviour to function properly. That is, of course,
	unless you're writing your own custom handling of things.
*/

/datum/grab/proc/refresh_updown()
	if(upgrab_name)
		upgrab = all_grabstates[upgrab_name]

	if(downgrab_name)
		downgrab = all_grabstates[downgrab_name]

// This is for the strings defined as datum variables. It takes them and swaps out keywords for relevent ones from the grab
// object involved.
/datum/grab/proc/string_process(obj/item/grab/G, to_write, obj/item/used_item)
	to_write = replacetext(to_write, "rep_affecting", G.affecting)
	to_write = replacetext(to_write, "rep_assailant", G.assailant)
	if(used_item)
		to_write = replacetext(to_write, "rep_item", used_item)
	return to_write

/datum/grab/proc/upgrade(obj/item/grab/G)
	if(!upgrab)
		return

	if (can_upgrade(G))
		upgrade_effect(G)
		admin_attack_log(G.assailant, G.affecting, "tightens their grip on their victim to [upgrab.state_name]", "was grabbed more tightly to [upgrab.state_name]", "tightens grip to [upgrab.state_name] on")
		return upgrab
	else
		to_chat(G.assailant, SPAN_WARNING("[string_process(G, fail_up)]"))
		return

/datum/grab/proc/downgrade(obj/item/grab/G)
	// Starts the process of letting go if there's no downgrade grab
	if(can_downgrade(G))
		if(!downgrab)
			let_go(G)
			return
		downgrade_effect(G)
		return downgrab
	else
		to_chat(G.assailant, SPAN_WARNING("[string_process(G, fail_down)]"))
		return

/datum/grab/proc/let_go(obj/item/grab/G)
	if (G)
		let_go_effect(G)
		G.force_drop()

/datum/grab/proc/on_target_change(obj/item/grab/G, old_zone, new_zone)
	special_target_change(G, old_zone, new_zone)
	special_target_effect(G)

/datum/grab/proc/process(obj/item/grab/G)
	special_target_effect(G)
	process_effect(G)

/datum/grab/proc/throw_held(obj/item/grab/G)
	if(G.assailant == G.affecting)
		return

	var/mob/living/carbon/human/affecting = G.affecting

	if(can_throw)
		. = affecting
		var/obj/item/grab/other = G.assailant.get_inactive_hand()

		animate(affecting, pixel_x = 0, pixel_y = 0, 4, 1)
		qdel(G)

		if(istype(other) && other != G && other.affecting == affecting)
			qdel(other)

/obj/item/grab/proc/action_continues(version, mob/holder, mob/victim, obj/item/tool, intent, obj/item/organ/limb)
	return !QDELETED(tool) && held_by(holder) && revision == version && affecting == victim && holder.a_intent == intent && holder.get_active_hand() == tool && get_targeted_organ() == limb

/obj/item/grab/proc/timed_action(duration, obj/item/weapon)
	if(attacking)
		return FALSE
	var/version = revision
	var/mob/living/carbon/human/holder = assailant
	var/mob/living/carbon/human/victim = affecting
	var/obj/item/tool = weapon || src
	var/datum/callback/check = new(src, PROC_REF(action_continues), version, holder, victim, tool, holder.a_intent, get_targeted_organ())
	attacking = TRUE
	var/interrupted = do_after_detailed(holder, duration, victim, DO_DEFAULT | DO_USER_SAME_ZONE | DO_USER_UNIQUE_ACT | DO_PUBLIC_PROGRESS, continue_check = check)
	if(QDELETED(src))
		return FALSE
	attacking = FALSE
	return !interrupted && valid_action(version, holder, victim) && holder.use_sanity_check(victim, tool)

/datum/grab/proc/hit_with_grab(obj/item/grab/G)
	if(!G.check_action_cooldown() || G.attacking)
		to_chat(G.assailant, SPAN_WARNING("You must wait before you can do that."))
		return FALSE
	if(downgrade_on_action)
		G.downgrade()
		if(QDELETED(G))
			return TRUE
	var/datum/grab/stage = G.current_grab
	var/action
	switch(G.assailant.a_intent)
		if(I_HELP)
			if(stage.on_hit_help(G))
				action = stage.help_action
		if(I_DISARM)
			if(stage.on_hit_disarm(G))
				action = stage.disarm_action
		if(I_GRAB)
			if(stage.on_hit_grab(G))
				action = stage.grab_action
		if(I_HURT)
			if(stage.on_hit_harm(G))
				action = stage.harm_action
	if(!action || QDELETED(G))
		return FALSE
	G.action_used()
	make_log(G, action)
	return TRUE

/datum/grab/proc/make_log(obj/item/grab/G, action)
	admin_attack_log(G.assailant, G.affecting, "[action]s their victim", "was [action]ed", "used [action] on")


/datum/grab/proc/adjust_position(obj/item/grab/G)
	var/mob/living/carbon/human/affecting = G.affecting
	var/mob/living/carbon/human/assailant = G.assailant
	var/adir = get_dir(assailant, affecting)

	if(same_tile)
		var/turf/origin = affecting.loc
		if(affecting.forceMove(assailant.loc) && isturf(origin) && isturf(affecting.loc) && origin.z == affecting.z && get_dist(origin, affecting) == 1)
			affecting.record_step(origin)
		adir = assailant.dir
		affecting.set_dir(assailant.dir)

	switch(adir)
		if(NORTH)
			animate(affecting, pixel_x = 0, pixel_y =-shift, 5, 1, LINEAR_EASING)
			G.draw_affecting_under()
		if(SOUTH)
			animate(affecting, pixel_x = 0, pixel_y = shift, 5, 1, LINEAR_EASING)
			G.draw_affecting_over()
		if(WEST)
			animate(affecting, pixel_x = shift, pixel_y = 0, 5, 1, LINEAR_EASING)
			G.draw_affecting_under()
		if(EAST)
			animate(affecting, pixel_x =-shift, pixel_y = 0, 5, 1, LINEAR_EASING)
			G.draw_affecting_under()

	affecting.reset_plane_and_layer()

/datum/grab/proc/reset_position(obj/item/grab/G)
	var/mob/living/carbon/human/affecting = G.affecting

	if(!affecting.buckled)
		animate(affecting, pixel_x = 0, pixel_y = 0, 4, 1, LINEAR_EASING)
	affecting.reset_plane_and_layer()

// This is called whenever the assailant moves.
/datum/grab/proc/assailant_moved(obj/item/grab/G)
	moved_effect(G)
	if(downgrade_on_move)
		G.downgrade()

/*
	Override these procs to set how the grab state will work. Some of them are best
	overriden in the parent of the grab set (for example, the behaviour for on_hit_intent(var/obj/item/grab/G)
	procs is determined in /datum/grab/normal and then inherited by each intent).
*/

// What happens when you upgrade from one grab state to the next.
/datum/grab/proc/upgrade_effect(obj/item/grab/G)

// Conditions to see if upgrading is possible
/datum/grab/proc/can_upgrade(obj/item/grab/G)
	return 1

// What happens when you downgrade from one grab state to the next.
/datum/grab/proc/downgrade_effect(obj/item/grab/G)

// Conditions to see if downgrading is possible
/datum/grab/proc/can_downgrade(obj/item/grab/G)
	return 1

// What happens when you let go of someone by either dropping the grab
// or by downgrading from the lowest grab state.
/datum/grab/proc/let_go_effect(obj/item/grab/G)

// What happens each tic when process is called.
/datum/grab/proc/process_effect(obj/item/grab/G)

// Handles special targeting like eyes and mouth being covered.
/datum/grab/proc/special_target_effect(obj/item/grab/G)

// Handles when they change targeted areas and something is supposed to happen.
/datum/grab/proc/special_target_change(obj/item/grab/G, diff_zone)

// Checks if the special target works on the grabbed humanoid.
/datum/grab/proc/check_special_target(obj/item/grab/G, zone)
	return TRUE

// What happens when you hit the grabbed person with the grab on help intent.
/datum/grab/proc/on_hit_help(obj/item/grab/G)
	return FALSE

// What happens when you hit the grabbed person with the grab on disarm intent.
/datum/grab/proc/on_hit_disarm(obj/item/grab/G)
	return FALSE

// What happens when you hit the grabbed person with the grab on grab intent.
/datum/grab/proc/on_hit_grab(obj/item/grab/G)
	return FALSE

// What happens when you hit the grabbed person with the grab on harm intent.
/datum/grab/proc/on_hit_harm(obj/item/grab/G)
	return FALSE

// What happens when you hit the grabbed person with an open hand and you want it
// to do some special snowflake action based on some other factor such as
// intent.
/datum/grab/proc/resolve_openhand_attack(obj/item/grab/G)
	return FALSE

// Used when you want an effect to happen when the grab enters this state as an upgrade
/datum/grab/proc/enter_as_up(obj/item/grab/G)

/datum/grab/proc/item_attack(obj/item/grab/G, obj/item)

/datum/grab/proc/resolve_item_attack(obj/item/grab/G, mob/living/carbon/human/user, obj/item/I, target_zone)
	return FALSE

/mob/living/carbon/human
	var/list/grapple_effects

/mob/living/carbon/human/proc/add_grapple_modifier(source, duration = 1, strength = 1, resistance = 1)
	if(!istext(source) || !length(source) || duration <= 0 || strength <= 0 || resistance <= 0)
		return
	LAZYSET(grapple_effects, source, list("duration" = duration, "strength" = strength, "resistance" = resistance))

/mob/living/carbon/human/proc/remove_grapple_modifier(source)
	LAZYREMOVE(grapple_effects, source)

// Read effective traits once per roll so multiple grants of the same trait count once.
/mob/living/carbon/human/proc/grapple_multiplier(stat)
	. = species.grapple_modifiers?[stat] || 1
	. *= (imperial_origin?.grapple_modifiers?[stat] || 1)
	if(stat == "resistance")
		. *= 1 + vigor_control_bonus() / 100
	for(var/trait_type in GetTraits())
		var/singleton/trait/trait = GET_SINGLETON(trait_type)
		. *= (trait.grapple_modifiers?[stat] || 1)
	for(var/source in grapple_effects)
		. *= grapple_effects[source][stat]

/mob/living/carbon/human/proc/grapple_penalty()
	var/shock = get_shock()
	return !!is_confused() + !!eye_blind + !!has_blurred_vision() + (shock >= 10) + (shock >= 30) + (shock >= 50)

/datum/grab/proc/get_break_chance(mob/living/carbon/human/affecting, mob/living/carbon/human/assailant, obj/item/grab/grip)
	if(affecting.incapacitated(INCAPACITATION_UNRESISTING))
		return 0
	var/minimum = restrains ? 1 : 0
	if(force_danger && assailant.chimera && assailant != affecting)
		minimum = assailant.chimera.escape_floor(affecting)
	var/skill_mod = clamp(affecting.melee_training() - assailant.melee_training(), -1, 1)
	var/break_strength = breakability + size_difference(affecting, assailant) + skill_mod
	break_strength += assailant.grapple_penalty() - affecting.grapple_penalty()
	// A hold's own restraint is already reflected in its breakability.
	if(affecting.incapacitated(INCAPACITATION_ALL & ~INCAPACITATION_RESTRAINED) || affecting.restrained(grip))
		break_strength--
	if(MUTATION_FERAL in affecting.mutations)
		break_strength++
	if(break_strength < 1)
		return minimum

	var/chance = skill_curve(break_chance_table, break_strength)
	chance *= affecting.grapple_multiplier("resistance")
	chance /= assailant.grapple_multiplier("strength")
	return clamp(chance, minimum, 100)

/datum/grab/proc/handle_resist(obj/item/grab/G, roll = rand(1, 10000))
	var/mob/living/carbon/human/affecting = G.affecting
	var/mob/living/carbon/human/assailant = G.assailant

	if(assailant.incapacitated(INCAPACITATION_ALL))
		let_go(G)
		return
	if(affecting.incapacitated(INCAPACITATION_KNOCKOUT | INCAPACITATION_STUNNED))
		to_chat(affecting, SPAN_WARNING("You can't resist in your current state!"))
		return
	var/break_chance = get_break_chance(affecting, assailant, G)
	if(!break_chance)
		to_chat(affecting, SPAN_WARNING("You try to break free but feel that unless something changes, you'll never escape!"))
		return

	if(roll <= break_chance * 100)
		// A roll inside the tentacle escape floor always frees the victim.
		var/escaped = force_danger && assailant.chimera && assailant != affecting && roll <= assailant.chimera.escape_floor(affecting) * 100
		if(!escaped && downgrab && can_downgrade_on_resist && ((restrains && break_chance <= 1) || !prob((break_chance + 100) / 2)))
			affecting.visible_message(SPAN_WARNING("[affecting] has loosened [assailant]'s grip!"))
			G.downgrade()
			return
		else
			affecting.visible_message(SPAN_WARNING("[affecting] has broken free of [assailant]'s grip!"))
			let_go(G)

/datum/grab/proc/size_difference(mob/A, mob/B)
	return mob_size_difference(A.mob_size, B.mob_size)

/datum/grab/proc/moved_effect(obj/item/grab/G)
