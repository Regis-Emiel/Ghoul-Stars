
/obj/item/grab
	name = "grab"
	canremove = 0

	var/mob/living/carbon/human/affecting = null
	var/mob/living/carbon/human/assailant = null

	var/datum/grab/current_grab
	var/type_name
	var/start_grab_name

	var/last_action
	var/last_upgrade


	var/attacking = 0
	var/target_zone
	var/revision = 0
	var/done_struggle = FALSE // Used by struggle grab datum to keep track of state.

	item_flags = ITEM_FLAG_NO_BLUDGEON
	w_class = ITEM_SIZE_NO_CONTAINER
/*
	This section is for overrides of existing procs.
*/
/obj/item/grab/Initialize(mapload, mob/living/carbon/human/victim, initial_zone)
	. = ..()
	current_grab = all_grabstates[start_grab_name]

	assailant = loc
	if(!istype(assailant))
		return INITIALIZE_HINT_QDEL
	affecting = victim
	if(!istype(affecting))
		return INITIALIZE_HINT_QDEL
	target_zone = initial_zone || assailant.zone_sel.selecting
	assailant.remove_cloaking_source(assailant.species)

	if(!can_grab())
		return INITIALIZE_HINT_QDEL
	if(!init())
		return INITIALIZE_HINT_QDEL

	var/obj/item/organ/O = get_targeted_organ()
	SetName("[initial(name)] ([O.name])")
	GLOB.dismembered_event.register(affecting, src, PROC_REF(on_organ_loss))
	GLOB.zone_selected_event.register(assailant.zone_sel, src, PROC_REF(on_target_change))

/obj/item/grab/examine(mob/user)
	. = ..()
	var/obj/item/O = get_targeted_organ()
	to_chat(user, "A grab on \the [affecting]'s [O.name].")

/obj/item/grab/Process()
	if(!use_sanity_check(affecting) || !affecting.has_organ(check_zone(target_zone)) || !current_grab.check_special_target(src, target_zone))
		current_grab.let_go(src)
		return
	current_grab.process(src)

/obj/item/grab/attack_self(mob/user)
	if (!assailant)
		return

	switch(assailant.a_intent)
		if(I_HELP)
			downgrade()
		else
			upgrade()


/obj/item/grab/resolve_attackby(atom/A, mob/user, click_params)
	if (ishuman(user) && affecting == A)
		var/mob/living/carbon/human/H = user
		if (H.check_psi_grab(src))
			return TRUE
	// End workaround
	if (QDELETED(src) || !assailant)
		return TRUE
	if (A.use_grab(src, user, click_params))
		user.setClickCooldown(DEFAULT_ATTACK_COOLDOWN)
		action_used()
		if (current_grab.downgrade_on_action)
			downgrade()
		return TRUE
	else return current_grab.hit_with_grab(src)

/obj/item/grab/dropped()
	..()
	if(!QDELETED(src))
		qdel(src)

/obj/item/grab/can_be_dropped_by_client(mob/M)
	if(M == assailant)
		return TRUE

/obj/item/grab/Destroy()
	if(affecting)
		GLOB.dismembered_event.unregister(affecting, src)
		if(src in affecting.grabbed_by)
			affecting.grabbed_by -= src
			if(!QDELETED(affecting))
				reset_position()
				affecting.UpdateLyingBuckledAndVerbStatus()
		affecting = null
	if(assailant)
		GLOB.zone_selected_event.unregister(assailant.zone_sel, src)
		assailant = null
	return ..()

/*
	This section is for newly defined useful procs.
*/

/obj/item/grab/on_active_hand()
	// Equipping a new grab happens before init registers it on the victim.
	if(src in affecting.grabbed_by)
		on_target_change(new_sel = assailant.zone_sel.selecting)

/obj/item/grab/proc/on_target_change(obj/screen/zone_sel/zone, old_sel, new_sel)
	if(src != assailant.get_active_hand())
		return // Note that because of this condition, there's no guarantee that target_zone = old_sel
	if(target_zone == new_sel)
		return
	if(!valid_target(new_sel))
		to_chat(assailant, SPAN_WARNING("You cannot get a grip there."))
		return
	var/old_zone = target_zone
	target_zone = new_sel
	revision++
	if(current_grab.state_name == NORM_STRUGGLE)
		downgrade()
	else if(current_grab.restrains && !neck_target())
		change_stage(all_grabstates[NORM_AGGRESSIVE])
	if(QDELETED(src))
		return
	var/obj/item/organ/O = get_targeted_organ()
	SetName("[initial(name)] ([O.name])")
	to_chat(assailant, SPAN_NOTICE("You are now holding \the [affecting] by \the [O]."))
	current_grab.on_target_change(src, old_zone, target_zone)

/obj/item/grab/proc/neck_target()
	return target_zone == BP_CHEST || check_zone(target_zone) == BP_HEAD

/obj/item/grab/proc/valid_target(zone)
	var/obj/item/organ/external/O = affecting?.get_organ(zone)
	if(!zone || QDELETED(O) || O.is_stump())
		return FALSE
	if(assailant == affecting)
		if(!current_grab.can_grab_self)
			return FALSE
		var/left = assailant.l_hand == src || (assailant.r_hand != src && assailant.hand)
		if(left ? (zone == BP_L_ARM || zone == BP_L_HAND) : (zone == BP_R_ARM || zone == BP_R_HAND))
			return FALSE
	for(var/obj/item/grab/G in affecting.grabbed_by)
		if(G != src && G.assailant == assailant && G.target_zone == zone)
			return FALSE
	return current_grab.check_special_target(src, zone)

/obj/item/grab/proc/held_by(mob/user)
	return !QDELETED(src) && !QDELETED(user) && assailant == user && (assailant.l_hand == src || assailant.r_hand == src)

/obj/item/grab/proc/valid_action(version, mob/user, mob/victim)
	return revision == version && held_by(user) && !QDELETED(victim) && affecting == victim && assailant.Adjacent(affecting) && valid_target(target_zone)

/obj/item/grab/proc/controls_victim()
	return current_grab.force_danger && assailant != affecting && held_by(assailant)

/mob/proc/shield_grab()
	var/obj/item/grab/G = l_hand
	if(istype(G) && G.shield_assailant())
		return G
	G = r_hand
	if(istype(G) && G.shield_assailant())
		return G

/obj/item/grab/proc/rescue_chance(mob/rescuer)
	if(shield_assailant())
		return 0
	var/chance = restrains() ? 25 : (controls_victim() ? 50 : 75)
	chance += 10 * clamp(mob_size_difference(rescuer.mob_size, assailant.mob_size), -2, 2)
	chance += 2 * rescuer.get_skill_difference(SKILL_STRENGTH, assailant)
	if(ishuman(rescuer))
		var/mob/living/carbon/human/H = rescuer
		chance *= H.grapple_multiplier("strength")
	return clamp(chance / assailant.grapple_multiplier("strength"), 5, 95)

// Roll once against the hardest grip to break.
/mob/proc/dislodge_grabs(mob/target, pulling_holder)
	var/list/grips = pulling_holder ? list(target.l_hand, target.r_hand) : target.grabbed_by
	var/chance = 100
	for(var/obj/item/grab/G in grips)
		if(!QDELETED(G) && G.assailant != G.affecting)
			chance = min(chance, G.rescue_chance(src))
	if(chance == 100)
		return TRUE
	if(!prob(chance))
		to_chat(src, SPAN_WARNING("You cannot pull \the [target] free!"))
		return FALSE
	for(var/obj/item/grab/G in grips.Copy())
		if(!QDELETED(G) && G.assailant != G.affecting)
			G.current_grab.let_go(G)
	visible_message(SPAN_WARNING("\The [src] pulls \the [target] free!"))
	return TRUE

/mob/proc/controlled_by_grab(mob/holder)
	for(var/obj/item/grab/G in grabbed_by)
		if((!holder || G.assailant == holder) && G.controls_victim())
			return TRUE
	return FALSE

/obj/item/grab/proc/on_organ_loss(mob/victim, obj/item/organ/lost)
	if(affecting != victim)
		crash_with("A grab switched affecting targets without properly re-registering for dismemberment updates.")
		return
	var/obj/item/organ/O = get_targeted_organ()
	if(!istype(O))
		current_grab.let_go(src)
		return // Sanity check in case the lost organ was improperly removed elsewhere in the code.
	if(lost != O)
		return
	current_grab.let_go(src)

/obj/item/grab/proc/force_drop()
	assailant.drop_from_inventory(src)

/obj/item/grab/proc/can_grab()
	if(!assailant.Adjacent(affecting))
		return 0
	if(assailant.anchored || affecting.anchored)
		return 0
	if(assailant.species.grapple_rank < affecting.species.grapple_rank)
		to_chat(assailant, SPAN_WARNING("\The [affecting] is too strong for you to grapple."))
		return FALSE
	if(assailant.get_active_hand())
		to_chat(assailant, SPAN_NOTICE("You can't grab someone if your hand is full."))
		return 0
	if(length(assailant.grabbed_by))
		to_chat(assailant, SPAN_NOTICE("You can't grab someone if you're being grabbed."))
		return 0
	if(!valid_target(target_zone))
		to_chat(assailant, SPAN_NOTICE("You cannot get a grip there."))
		return FALSE
	return TRUE

// This will run from Initialize, after can_grab and other checks have succeeded. Must call parent; returning FALSE means failure and qdels the grab.
/obj/item/grab/proc/init()
	if(!assailant.put_in_active_hand(src))
		return FALSE // This should succeed as we checked the hand, but if not we abort here.
	affecting.grabbed_by += src
	affecting.UpdateLyingBuckledAndVerbStatus()
	adjust_position()
	action_used()
	if(affecting.w_uniform)
		affecting.w_uniform.add_fingerprint(assailant)
	assailant.do_attack_animation(affecting)
	playsound(affecting.loc, 'sound/weapons/thudswoosh.ogg', 50, 1, -1)
	update_icon()
	return TRUE

// Returns the organ of the grabbed person that the grabber is targeting
/obj/item/grab/proc/get_targeted_organ()
	return (affecting?.get_organ(target_zone))

/obj/item/grab/proc/resolve_item_attack(mob/living/M, obj/item/I, target_zone)
	if(assailant == M && I && controls_victim())
		return current_grab.resolve_item_attack(src, M, I, target_zone)
	else
		return 0

/obj/item/grab/proc/action_used()
	if (assailant)
		assailant.remove_cloaking_source(assailant.species)
	last_action = world.time
	leave_forensic_traces()

/obj/item/grab/proc/check_action_cooldown()
	return (world.time >= last_action + current_grab.action_cooldown)

/obj/item/grab/proc/check_upgrade_cooldown()
	return (world.time >= last_upgrade + current_grab.upgrade_cooldown)

/obj/item/grab/proc/leave_forensic_traces()
	if (!affecting)
		return

	var/obj/item/clothing/C = affecting.get_covering_equipped_item_by_zone(target_zone)
	if(istype(C))
		C.leave_evidence(assailant)
		if(prob(50))
			C.ironed_state = WRINKLES_WRINKLY
	else
		affecting.add_fingerprint(assailant) //If no clothing; add fingerprint to mob proper.

/obj/item/grab/proc/upgrade(bypass_cooldown = FALSE)
	if(assailant == affecting || !valid_target(target_zone))
		return
	if(!check_upgrade_cooldown() && !bypass_cooldown)
		to_chat(assailant, SPAN_DANGER("It's too soon to upgrade."))
		return

	var/datum/grab/upgrab = current_grab.upgrade(src)
	if(upgrab)
		last_upgrade = world.time
		change_stage(upgrab)
		if(QDELETED(src))
			return
		leave_forensic_traces()
		current_grab.enter_as_up(src)

/obj/item/grab/proc/downgrade()
	var/datum/grab/downgrab = current_grab.downgrade(src)
	if(downgrab)
		change_stage(downgrab)

/obj/item/grab/proc/change_stage(datum/grab/stage)
	revision++
	done_struggle = FALSE
	if(current_grab.same_tile && !stage.same_tile)
		reset_position()
	current_grab = stage
	affecting.UpdateLyingBuckledAndVerbStatus()
	adjust_position()
	if(!QDELETED(src))
		update_icon()

/obj/item/grab/on_update_icon()
	if(current_grab.icon)
		icon = current_grab.icon
	if(current_grab.icon_state)
		icon_state = current_grab.icon_state

/obj/item/grab/proc/draw_affecting_over()
	affecting.plane = assailant.plane
	affecting.layer = assailant.layer + 0.01

/obj/item/grab/proc/draw_affecting_under()
	affecting.plane = assailant.plane
	affecting.layer = assailant.layer - 0.01


/obj/item/grab/proc/throw_held()
	return current_grab.throw_held(src)

/obj/item/grab/proc/handle_resist()
	current_grab.handle_resist(src)

/obj/item/grab/proc/adjust_position(force = 0)
	if(force)	affecting.forceMove(assailant.loc)

	if(!assailant || !affecting || !assailant.Adjacent(affecting))
		qdel(src)
		return 0
	else
		current_grab.adjust_position(src)

/obj/item/grab/proc/reset_position()
	current_grab.reset_position(src)

/*
	This section is for the simple procs used to return things from current_grab.
*/
/obj/item/grab/proc/stop_move()
	return current_grab.stop_move

/obj/item/grab/proc/force_stand()
	return current_grab.force_stand && (current_grab.state_name != NORM_NECK || affecting.stat == CONSCIOUS)

/obj/item/grab/use_tool(obj/item/item, mob/living/user, list/click_params)
	if(user == assailant)
		current_grab.item_attack(src, item)
	return ..()

/obj/item/grab/proc/can_absorb()
	return current_grab.can_absorb && controls_victim() && (!current_grab.restrains || neck_target()) && valid_target(target_zone)

/obj/item/grab/proc/assailant_reverse_facing()
	return current_grab.reverse_facing

/obj/item/grab/proc/shield_assailant()
	return current_grab.shield_assailant && controls_victim() && !QDELETED(affecting) && (current_grab.state_name != NORM_NECK || affecting.stat == CONSCIOUS)

/obj/item/grab/proc/point_blank_mult()
	return current_grab.point_blank_mult

/obj/item/grab/proc/damage_stage()
	return current_grab.damage_stage

/obj/item/grab/proc/force_danger()
	return current_grab.force_danger

/obj/item/grab/proc/grab_slowdown()
	return current_grab.grab_slowdown * (affecting ? affecting.drag_weight_multiplier() : 1)

/obj/item/grab/proc/ladder_carry()
	return current_grab.ladder_carry

/obj/item/grab/proc/assailant_moved()
	current_grab.assailant_moved(src)

/obj/item/grab/proc/restrains()
	return current_grab.restrains

/obj/item/grab/proc/resolve_openhand_attack()
	return current_grab.resolve_openhand_attack(src)


/**
 * Validates that `assailant` can still perform an action with `affecting` and `target`. Performs some grab-specific
 *   checks, then passes through to `assailant.use_sanity_check()` with both `src` and `affecting`.
 *
 * **Parameters**:
 * - `target` - The atom being interacted with.
 * - `flags` (Bitflag, any of `SANITY_CHECK_*`, default `SANITY_CHECK_DEFAULT`) - Bitflags of additional settings. See `code\__defines\misc.dm`.
 *
 * Returns boolean.
 */
/obj/item/grab/proc/use_sanity_check(atom/target, flags = SANITY_CHECK_DEFAULT)
	if (QDELETED(src) || QDELETED(assailant))
		return FALSE
	// Sanity check the grab itself, allowing hand swapping
	if (!assailant.use_sanity_check(target, src, flags & ~SANITY_CHECK_TOOL_IN_HAND))
		return FALSE
	// Sanity check the victim
	if (!assailant.use_sanity_check(target, affecting, flags))
		return FALSE
	return TRUE
