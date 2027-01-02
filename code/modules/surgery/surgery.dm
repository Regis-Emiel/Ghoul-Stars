// A list of types that will not attempt to perform surgery if the user is on help intent.
GLOBAL_LIST_INIT(surgery_tool_exceptions, list(
	/obj/item/auto_cpr,
	/obj/item/device/scanner/health,
	/obj/item/shockpaddles,
	/obj/item/reagent_containers/hypospray,
	/obj/item/modular_computer,
	/obj/item/reagent_containers/syringe,
	/obj/item/reagent_containers/borghypo
))
GLOBAL_LIST_INIT(surgery_tool_exception_cache, new)

/* SURGERY STEPS */
/singleton/surgery_step
	var/name
	var/list/allowed_tools               // type path referencing tools that can be used for this step, and how well are they suited for it
	var/list/allowed_species             // type paths referencing races that this step applies to.
	var/list/disallowed_species          // type paths referencing races that this step applies to.
	var/min_duration = 0                 // duration of the step
	var/max_duration = 0                 // duration of the step
	var/can_infect = 0                   // evil infection stuff that will make everyone hate me
	var/blood_level = 0                  // How much blood this step can get on surgeon. 1 - hands, 2 - full body.
	var/shock_level = 0	                 // what shock level will this step put patient on
	var/implant_step = FALSE
	var/delicate = 0                     // if this step NEEDS stable optable or can be done on any valid surface with no penalty
	var/surgery_candidate_flags = 0      // Various bitflags for requirements of the surgery.
	var/strict_access_requirement = TRUE // Whether or not this surgery will be fuzzy on size requirements.

//returns how well tool is suited for this step
/singleton/surgery_step/proc/tool_quality(obj/item/tool)
	for (var/T in allowed_tools)
		if (istype(tool,T))
			return allowed_tools[T]
	return 0

/singleton/surgery_step/proc/pre_surgery_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	return TRUE

// Checks if this step applies to the user mob at all
/singleton/surgery_step/proc/is_valid_target(mob/living/carbon/human/target)
	if(!ishuman(target))
		return 0

	if(allowed_species)
		for(var/species in allowed_species)
			if(target.species.get_bodytype(target) == species)
				return 1

	if(disallowed_species)
		for(var/species in disallowed_species)
			if(target.species.get_bodytype(target) == species)
				return 0

	return 1

/singleton/surgery_step/proc/get_skill_reqs(mob/living/user, mob/living/carbon/human/target, obj/item/tool, target_zone)
	if(istype(src, /singleton/surgery_step/generic) && !istype(src, /singleton/surgery_step/generic/amputate))
		return list(SKILL_ANATOMY = SKILL_BASIC)
	if(istype(src, /singleton/surgery_step/fix_vein) || istype(src, /singleton/surgery_step/internal/fix_organ))
		return list(SKILL_ANATOMY = SKILL_TRAINED, SKILL_MEDICAL = SKILL_TRAINED)
	if(delicate)
		return SURGERY_SKILLS_DELICATE
	else
		return SURGERY_SKILLS_GENERIC

// checks whether this step can be applied with the given user and target
/singleton/surgery_step/proc/can_use(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	return assess_bodypart(user, target, target_zone, tool) && assess_surgery_candidate(user, target, target_zone, tool)

/singleton/surgery_step/proc/assess_bodypart(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	if(istype(target) && target_zone)
		var/obj/item/organ/external/affected = target.get_organ(target_zone)
		if(affected)
			// Check various conditional flags.
			if(((surgery_candidate_flags & SURGERY_NO_ROBOTIC) && BP_IS_ROBOTIC(affected)) || \
			 ((surgery_candidate_flags & SURGERY_NO_CRYSTAL) && BP_IS_CRYSTAL(affected))   || \
			 ((surgery_candidate_flags & SURGERY_NO_STUMP) && affected.is_stump())         || \
			 ((surgery_candidate_flags & SURGERY_NO_FLESH) && !(BP_IS_ROBOTIC(affected) || BP_IS_CRYSTAL(affected))))
				return FALSE
			// Check if the surgery target is accessible.
			if(BP_IS_ROBOTIC(affected))
				if(((surgery_candidate_flags & SURGERY_NEEDS_ENCASEMENT) || \
				 (surgery_candidate_flags & SURGERY_NEEDS_INCISION)      || \
				 (surgery_candidate_flags & SURGERY_NEEDS_RETRACTED))    && \
				 affected.hatch_state != HATCH_OPENED)
					return FALSE
			else
				var/open_threshold = 0
				if(surgery_candidate_flags & SURGERY_NEEDS_INCISION)
					open_threshold = SURGERY_OPEN
				else if(surgery_candidate_flags & SURGERY_NEEDS_RETRACTED)
					open_threshold = SURGERY_RETRACTED
				else if(surgery_candidate_flags & SURGERY_NEEDS_ENCASEMENT)
					open_threshold = (affected.encased ? SURGERY_ENCASED : SURGERY_RETRACTED)
				if(open_threshold && ((strict_access_requirement && affected.how_open() != open_threshold) || \
				 affected.how_open() < open_threshold))
					return FALSE
			// Check if clothing is blocking access
			var/obj/item/I = target.get_covering_equipped_item_by_zone(target_zone)
			if(I && (I.item_flags & ITEM_FLAG_THICKMATERIAL))
				to_chat(user,SPAN_NOTICE("The material covering this area is too thick for you to do surgery through!"))
				return FALSE
			return affected
	return FALSE

/singleton/surgery_step/proc/assess_surgery_candidate(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	return ishuman(target)

// does stuff to begin the step, usually just printing messages. Moved germs transfering and bloodying here too
/singleton/surgery_step/proc/begin_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	if (can_infect && affected)
		spread_germs_to_organ(affected, user)
	if(ishuman(user) && prob(60))
		var/mob/living/carbon/human/H = user
		if (blood_level)
			H.bloody_hands(target,0)
		if (blood_level > 1)
			H.bloody_body(target,0)
	if(shock_level)
		target.shock_stage = max(target.shock_stage, shock_level)
	if (target.stat == UNCONSCIOUS && prob(20))
		to_chat(target, SPAN_NOTICE(SPAN_BOLD("... [pick("bright light", "faraway pain", "something moving in you", "soft beeping")] ...")))
	return

// does stuff to end the step, which is normally print a message + do whatever this step changes
/singleton/surgery_step/proc/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	return

// stuff that happens when the step fails
/singleton/surgery_step/proc/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	return null

/singleton/surgery_step/proc/qualified(mob/living/user, list/requirements, warn = FALSE)
	for(var/skill in requirements)
		if(!user.skill_check(skill, requirements[skill]))
			if(warn)
				var/singleton/hierarchy/skill/S = GET_SINGLETON(skill)
				to_chat(user, SPAN_WARNING("[name] requires [attribute_rank_name(RANK_SCORE(requirements[skill]))] [S.name]."))
			return FALSE
	return TRUE

/singleton/surgery_step/proc/operation_dc(mob/living/carbon/human/target, target_zone)
	if(istype(src, /singleton/surgery_step/internal/replace_organ))
		return 3 // The transplant roll comes when connecting the graft.
	if(implant_step)
		var/obj/item/organ/internal/graft = LAZYACCESS(target.surgeries_in_progress, target_zone)
		if(istype(graft, /obj/item/organ/internal/brain))
			return 12
		if(istype(graft) && graft.install_time >= 1 MINUTE && (BP_IS_ROBOTIC(graft) || istype(graft, /obj/item/organ/internal/augment)))
			return 10
		return 9
	if(istype(src, /singleton/surgery_step/fix_vein))
		return 7
	if(istype(src, /singleton/surgery_step/generic/cut_open) || istype(src, /singleton/surgery_step/generic/cut_with_laser) || istype(src, /singleton/surgery_step/generic/managed))
		return 6
	if(istype(src, /singleton/surgery_step/generic/amputate))
		return 8
	if(istype(src, /singleton/surgery_step/generic) || istype(src, /singleton/surgery_step/hardsuit) || istype(src, /singleton/surgery_step/sterilize))
		return 2
	return delicate ? 8 : 6

/singleton/surgery_step/proc/operation_target(mob/living/user, mob/living/carbon/human/target, obj/item/tool, target_zone)
	var/list/requirements = get_skill_reqs(user, target, tool, target_zone)
	if(!qualified(user, requirements))
		return 21
	var/quality = tool_quality(tool)
	if(!quality)
		return 21
	var/penalty = max(0, round((100 - quality) / 10, 1))
	if(user == target)
		penalty++
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		penalty += round(H.shock_stage / 20)
		if(H.has_blurred_vision())
			penalty += 2
		if(H.eye_blind)
			penalty += 6
	if(delicate)
		if(user.slurring)
			penalty++
		if(!target.lying)
			penalty += 3
		var/turf/T = get_turf(target)
		if(!(locate(/obj/machinery/optable) in T) && !(locate(/obj/structure/bed) in T))
			penalty += (locate(/obj/structure/table) in T) ? 1 : 2
	var/score = user.get_attribute(requirements[1])
	var/modifier = attribute_roll_modifier(score)
	// Odd Devices scores split the next 2d10 result between success and failure.
	if(requirements[1] == SKILL_DEVICES && score % 2)
		modifier += 0.5
	return operation_dc(target, target_zone) + penalty - modifier

/singleton/surgery_step/proc/passes_roll(required, dice, win_tie = null)
	if(dice == required - 0.5)
		return isnull(win_tie) ? prob(50) : win_tie
	return dice >= required

/singleton/surgery_step/proc/success_chance(mob/living/user, mob/living/carbon/human/target, obj/item/tool, target_zone)
	return skill_roll_chance(operation_target(user, target, tool, target_zone))

// Resolve implant failures after the timed action, only while the same site is open.
/singleton/surgery_step/proc/perform_implant(mob/living/user, mob/living/carbon/human/patient, zone, obj/item/tool, operation_data, duration, dice = null)
	var/site_tag = zone
	if(istype(tool, /obj/item/organ/external))
		var/obj/item/organ/external/limb = tool
		site_tag = limb.parent_organ
	var/obj/item/organ/external/site = patient.get_organ(site_tag)
	var/obj/item/organ/internal/graft = operation_data
	var/attaching = istype(graft)
	if(!site)
		return FALSE
	if(attaching)
		duration += graft.install_time
		if(!BP_IS_ROBOTIC(site) && !BP_IS_CRYSTAL(site) && !patient.isSynthetic())
			to_chat(user, SPAN_WARNING("Fitting [graft] will injure the [site.name]. Untreated injuries accumulate with each operation."))
	if(!do_after(user, duration, patient, DO_SURGERY))
		return FALSE
	var/obj/item/gripper/hand = user.get_active_hand()
	if(QDELETED(tool) || (hand != tool && (!istype(hand) || hand.wrapped != tool)))
		return FALSE
	if(QDELETED(patient) || QDELETED(site) || site != patient.get_organ(site_tag) || LAZYACCESS(patient.surgeries_in_progress, zone) != operation_data || !can_use(user, patient, zone, tool))
		return FALSE
	if(attaching && (QDELETED(graft) || !(graft in site.implants) || graft.loc != patient || !(graft.status & ORGAN_CUT_AWAY) || !graft.can_transplant(user, patient, site)))
		return FALSE
	if(!qualified(user, get_skill_reqs(user, patient, tool, zone), TRUE))
		return FALSE
	if(isnull(dice))
		dice = skill_roll()
	if(!passes_roll(operation_target(user, patient, tool, zone), dice))
		var/obj/item/organ/internal/implant = attaching ? graft : tool
		if(istype(implant))
			if(!attaching)
				implant.take_internal_damage(rand(3, 5))
			site.failed_graft(user, implant.graft_damage(), prob(implant.install_time >= 1 MINUTE ? 35 : 20))
		else
			site.failed_graft(user, 20, prob(20))
		return FALSE
	return end_step(user, patient, zone, tool)

/obj/item/organ/external/proc/failed_graft(mob/living/user, base_damage, critical)
	if(!owner)
		return
	user.visible_message(SPAN_DANGER("[user] slips, damaging [owner]'s [name]!"), SPAN_DANGER("You slip while connecting the graft!"))
	var/damage_amount = base_damage + (critical ? 30 : 15)
	if(BP_IS_ROBOTIC(src) || BP_IS_CRYSTAL(src) || owner.isSynthetic())
		take_external_damage(damage_amount)
	else
		apply_graft_trauma(damage_amount)

/proc/spread_germs_to_organ(obj/item/organ/external/E, mob/living/carbon/human/user)
	if(!istype(user) || !istype(E)) return

	var/germ_level = user.germ_level
	if(user.gloves)
		germ_level = user.gloves.germ_level

	E.germ_level = max(germ_level,E.germ_level) //as funny as scrubbing microbes out with clean gloves is - no.

/obj/item/proc/do_surgery(mob/living/carbon/M, mob/living/user, fuckup_prob)

	// Check for the Hippocratic oath.
	if(!istype(M) || user.a_intent == I_HURT)
		return FALSE

	// Check for multi-surgery drifting.
	var/zone = user.zone_sel.selecting
	if(LAZYACCESS(M.surgeries_in_progress, zone))
		to_chat(user, SPAN_WARNING("You can't operate on this area while surgery is already in progress."))
		return TRUE

	// What surgeries does our tool/target enable?
	var/list/possible_surgeries
	var/list/all_surgeries = GET_SINGLETON_SUBTYPE_MAP(/singleton/surgery_step)
	for(var/singleton in all_surgeries)
		var/singleton/surgery_step/S = all_surgeries[singleton]
		if(S.name && S.tool_quality(src) && S.can_use(user, M, zone, src))
			var/image/radial_button = image(icon = icon, icon_state = icon_state)
			radial_button.name = S.name
			LAZYSET(possible_surgeries, S, radial_button)

	// Which surgery, if any, do we actually want to do?
	var/singleton/surgery_step/S
	if (user.client && length(possible_surgeries))
		if (length(possible_surgeries) == 1 && user.get_preference_value(/datum/client_preference/surgery_skip_radial))
			S = possible_surgeries[1]
		else
			S = show_radial_menu(user, M, possible_surgeries, radius = 42, use_labels = TRUE, require_near = TRUE, check_locs = list(src))
		if (!user.use_sanity_check(M))
			S = null

	var/obj/item/gripper/gripper = user.get_active_hand()
	// We didn't find a surgery, or decided not to perform one.
	if(!istype(S))
		// If we're on an optable, we are protected from some surgery fails. Bypass this for some items (like health analyzers).
		if((locate(/obj/machinery/optable) in get_turf(M)) && user.a_intent == I_HELP)
			// Keep track of which tools we know aren't appropriate for surgery on help intent.
			if(GLOB.surgery_tool_exception_cache[type])
				return FALSE
			for(var/tool in GLOB.surgery_tool_exceptions)
				if(istype(src, tool))
					GLOB.surgery_tool_exception_cache[type] = TRUE
					return FALSE
			to_chat(user, SPAN_WARNING("You aren't sure what you could do to \the [M] with \the [src]."))
			return TRUE

	// Otherwise we can make a start on surgery!
	else if(istype(M) && !QDELETED(M) && user.a_intent != I_HURT && (user.get_active_hand() == src || (istype(gripper) && gripper.wrapped == src)))
		// Double-check this in case it changed between initial check and now.
		if(zone in M.surgeries_in_progress)
			to_chat(user, SPAN_WARNING("You can't operate on this area while surgery is already in progress."))
		else if(S.can_use(user, M, zone, src) && S.is_valid_target(M))
			var/operation_data = S.pre_surgery_step(user, M, zone, src)
			// The organ selection menu can outlive a second surgeon starting this step.
			if(operation_data && !QDELETED(M) && !LAZYACCESS(M.surgeries_in_progress, zone))
				LAZYSET(M.surgeries_in_progress, zone, operation_data)
				var/list/skill_reqs = S.get_skill_reqs(user, M, src, zone)
				if(!S.qualified(user, skill_reqs, TRUE))
					LAZYREMOVE(M.surgeries_in_progress, zone)
					return TRUE
				S.begin_step(user, M, zone, src)
				var/duration = user.skill_delay_mult(skill_reqs[1]) * rand(S.min_duration, S.max_duration)
				if(S.implant_step)
					if(S.perform_implant(user, M, zone, src, operation_data, duration))
						handle_post_surgery()
				else if(do_after(user, duration, M, DO_SURGERY) && !QDELETED(M) && !QDELETED(src) && LAZYACCESS(M.surgeries_in_progress, zone) == operation_data)
					var/obj/item/gripper/held = user.get_active_hand()
					if(held != src && (!istype(held) || held.wrapped != src))
						to_chat(user, SPAN_WARNING("You no longer have the instrument in hand."))
					else if(!S.can_use(user, M, zone, src) || !S.qualified(user, S.get_skill_reqs(user, M, src, zone), TRUE))
						to_chat(user, SPAN_WARNING("You can no longer complete the operation."))
					else if(!S.passes_roll(S.operation_target(user, M, src, zone), skill_roll()))
						S.fail_step(user, M, zone, src)
					else
						S.end_step(user, M, zone, src)
						handle_post_surgery()
				if(!QDELETED(M) && LAZYACCESS(M.surgeries_in_progress, zone) == operation_data)
					LAZYREMOVE(M.surgeries_in_progress, zone) // Clear the in-progress flag.
					if(ishuman(M))
						var/mob/living/carbon/human/H = M
						H.update_surgery()
		return TRUE
	return FALSE

/obj/item/proc/handle_post_surgery()
	return

/obj/item/stack/handle_post_surgery()
	use(1)
