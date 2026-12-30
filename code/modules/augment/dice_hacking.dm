var/const/DICE_ROUTINE = 1
var/const/DICE_DEPARTMENT = 2
var/const/DICE_RESTRICTED = 3
var/const/DICE_COMMAND = 4
var/const/DICE_MAXIMUM = 5
var/const/DICE_INQUISITION = 6

/datum/map/proc/dice_access_level(id)
	switch(id)
		if(access_dauntless, access_medical, access_medical_equip, access_maint_tunnels, access_chapel_office, access_janitor, access_crematorium, access_kitchen, access_cargo, access_cargo_bot, access_hydroponics, access_lawyer, access_mining, access_mailsorting, access_psychiatrist, access_merchant)
			return DICE_ROUTINE
		if(access_tavern, access_tavern1, access_tavern2, access_tavern3, access_tavern4, access_tavern5, access_tavernback)
			return DICE_ROUTINE
		if(access_mechanicus, access_tox, access_tech_storage, access_atmospherics, access_robotics, access_construction, access_chemistry, access_manufacturing, access_surgery, access_research, access_mining_office, access_mining_station, access_xenoarch, access_research_storage, access_network, access_groomlake_entry)
			return DICE_DEPARTMENT
		if(access_restricted, access_brig, access_forensics_lockers, access_tox_storage, access_external_airlocks, access_teleporter, access_eva, access_virology, access_xenobiology, access_sec_doors, access_pilot, access_synth, access_necron1, access_groomlake_lab)
			return DICE_RESTRICTED
		if(access_restricted_command, access_medical_command, access_mechanicus_command, access_magos, access_bridge, access_all_personal_lockers, access_rd, access_cmo, access_qm, access_ce, access_hop, access_hos, access_RC_announce, access_tcomsat, access_gateway, access_heads, access_necron2, access_groomlake_security)
			return DICE_COMMAND
		if(access_cent_general, access_cent_thunder, access_cent_medical, access_cent_living, access_cent_storage, access_cent_teleporter, access_cent_creed)
			return DICE_COMMAND
		if(access_inquisition)
			return DICE_INQUISITION
		if(access_roguetrader, access_change_ids, access_ai_upload, access_network_admin, access_heads_vault, access_keycard_auth, access_cent_specops, access_cent_captain, access_syndicate, access_crate_cash, access_necron3, access_groomlake_vault, access_groomlake_armoury)
			return DICE_MAXIMUM
	return DICE_MAXIMUM

// Match has_access(): meet every requirement, but only one entry in each nested list.
/proc/dice_security_level(list/requirements)
	. = DICE_ROUTINE
	for(var/requirement in requirements)
		if(islist(requirement))
			var/easiest = DICE_INQUISITION
			for(var/option in requirement)
				easiest = min(easiest, GLOB.using_map.dice_access_level(option))
			. = max(., easiest)
		else
			. = max(., GLOB.using_map.dice_access_level(requirement))

/obj/proc/dice_difficulty()
	return dice_security_level(get_req_access())

/obj/machinery/door/airlock/dice_difficulty()
	. = ..()
	if(servo_guarded)
		return max(., DICE_MAXIMUM)
	if(secured_wires || command_wiring)
		. = max(., DICE_COMMAND)

/obj/machinery/computer/account_database/dice_difficulty()
	return max(..(), dice_security_level(needed_access))

/obj/machinery/computer/modular/dice_difficulty()
	. = ..()
	var/datum/extension/interactive/ntos/os = get_extension(src, /datum/extension/interactive/ntos)
	for(var/datum/computer_file/program/P in os?.get_all_files(TRUE))
		if(!P.ship_service && P.requires_access_to_run && P.required_access)
			. = max(., GLOB.using_map.dice_access_level(P.required_access))

/proc/dice_hack_time(level)
	var/static/list/durations = list(4 SECONDS, 6 SECONDS, 8 SECONDS, 12 SECONDS, 16 SECONDS, 24 SECONDS)
	return durations[level]

/proc/dice_min_rank(level, handheld = FALSE)
	var/static/list/minimum = list(SKILL_UNSKILLED, SKILL_BASIC, SKILL_TRAINED, SKILL_EXPERIENCED, SKILL_MASTER, SKILL_MASTER)
	return max(minimum[level], handheld ? SKILL_EXPERIENCED : SKILL_UNSKILLED)

// Training opens the attempt. Temporary modifiers affect only the roll.
/proc/dice_hack_target(level, training, handheld = FALSE, score = null)
	if(training < dice_min_rank(level, handheld))
		return 21
	var/bonus = min(6, attribute_roll_modifier(isnull(score) ? RANK_SCORE(training) : score))
	if(level >= DICE_MAXIMUM)
		return (level == DICE_INQUISITION ? 19 : 16) + (handheld ? 2 : 0) - bonus
	if(handheld)
		var/static/list/slate_dc = list(11, 12, 13, 14)
		return slate_dc[level] - bonus
	// Keep the CID's advantage over a slate, especially at lower security.
	var/static/list/cid_dc = list(7, 7, 8, 9)
	if(training >= SKILL_EXPERIENCED)
		return cid_dc[level] - bonus
	var/static/list/novice_dc = list(
		list(13),
		list(10, 11),
		list(8, 9, 10)
	)
	return novice_dc[training][level] - bonus

/mob/proc/override_target(level, handheld = FALSE)
	return dice_hack_target(level, get_skill_value(SKILL_COMPUTER), handheld, get_attribute(SKILL_COMPUTER))

/proc/dice_feedback_burn(level, severe, handheld = FALSE)
	// Opposed CID links have no machine security tier.
	if(isnull(level))
		return severe ? 15 : 0
	var/static/list/cid_burn = list(0, 0, 0, 3, 6, 10)
	var/static/list/cid_severe = list(8, 11, 15, 20, 25, 32)
	var/static/list/slate_burn = list(5, 7, 10, 13, 16, 20)
	var/static/list/slate_severe = list(14, 19, 25, 30, 36, 45)
	if(handheld)
		return severe ? slate_severe[level] : slate_burn[level]
	return severe ? cid_severe[level] : cid_burn[level]

/proc/dice_tamper_alarm(atom/target, mob/living/intruder)
	playsound(target, 'sound/machines/buzz-two.ogg', 100, FALSE)
	target.audible_message(SPAN_DANGER("An alarm sounds from [target]! Interface tampering detected!"))
	var/obj/machinery/door/airlock/door = target
	if(istype(door) && door.servo_guarded && intruder && !door.check_access_list(intruder.GetAccess()))
		for(var/obj/machinery/servo_turret/gun in range(1, door))
			if(gun.guarded_door() == door)
				gun.engage(door, intruder)

/proc/dice_contest_margin(attack_skill, defence_skill, first, second, defence)
	return min(first, second) - defence + 2 * (attack_skill - defence_skill)

/datum/click_handler/dice
	flags = CLICK_HANDLER_REMOVE_ON_MOB_LOGOUT | CLICK_HANDLER_REMOVE_IF_NOT_TOP

/datum/click_handler/dice/Exit()
	var/mob/living/carbon/human/H = user
	if(istype(H) && H.dice_link?.attempt_handle && H.dice_link.implant)
		qdel(H.dice_link)
	return ..()

/datum/click_handler/dice/OnClick(atom/target, params)
	var/list/modifiers = params2list(params)
	if(target == user || modifiers["right"] || modifiers["middle"] || modifiers["shift"] || modifiers["ctrl"] || modifiers["alt"])
		user.ClickOn(target, params)
		return
	var/mob/living/carbon/human/H = user
	var/obj/item/organ/internal/augment/active/dice/D = H.get_dice()
	if(!D || !D.buttons || D.offline())
		H.RemoveClickHandler(src)
		return
	H.begin_dice_hack(target, src)

/obj/machinery/proc/supports_dice_override()
	return istype(src, /obj/machinery/door/airlock) || istype(src, /obj/machinery/body_scanconsole) || istype(src, /obj/machinery/requests_console) || istype(src, /obj/machinery/creditorium)

/obj/machinery/computer/supports_dice_override()
	// Tool-only consoles have no controls to open.
	var/static/list/interfaces = typecacheof(list(
		/obj/machinery/computer/account_database,
		/obj/machinery/computer/air_control,
		/obj/machinery/computer/arcade,
		/obj/machinery/computer/area_atmos,
		/obj/machinery/computer/atmos_alert,
		/obj/machinery/computer/atmoscontrol,
		/obj/machinery/computer/crew,
		/obj/machinery/computer/cryopod,
		/obj/machinery/computer/drone_control,
		/obj/machinery/computer/fusion,
		/obj/machinery/computer/gravity_control_computer,
		/obj/machinery/computer/guestpass,
		/obj/machinery/computer/HolodeckControl,
		/obj/machinery/computer/message_monitor,
		/obj/machinery/computer/mining,
		/obj/machinery/computer/modular,
		/obj/machinery/computer/operating,
		/obj/machinery/computer/planetary_traffic,
		/obj/machinery/computer/power_monitor,
		/obj/machinery/computer/prisoner,
		/obj/machinery/computer/rcon,
		/obj/machinery/computer/rdconsole,
		/obj/machinery/computer/rdservercontrol,
		/obj/machinery/computer/robotics,
		/obj/machinery/computer/ship/disperser,
		/obj/machinery/computer/ship/engines,
		/obj/machinery/computer/ship/helm,
		/obj/machinery/computer/ship/navigation,
		/obj/machinery/computer/ship/sensors,
		/obj/machinery/computer/shuttle_control,
		/obj/machinery/computer/station_alert,
		/obj/machinery/computer/telecomms/monitor,
		/obj/machinery/computer/telecomms/server,
		/obj/machinery/computer/turbine_computer,
		/obj/machinery/computer/upload/ai,
		/obj/machinery/computer/upload/robot
	))
	return !!interfaces[type]

/obj/proc/hack_device()
	set name = "Hack"
	set category = "Actions"
	set src in view(1)

	var/mob/living/carbon/human/H = usr
	if(!istype(H) || !Adjacent(H))
		return
	if(H.dice_link?.target == src)
		qdel(H.dice_link)
		to_chat(H, SPAN_NOTICE("Override cancelled."))
		return
	H.begin_dice_hack(src)

/obj/item/modular_computer/proc/usable_hack_slate(mob/living/carbon/human/user, roll_malfunction = FALSE)
	if(!istype(src, /obj/item/modular_computer/pda) && !istype(src, /obj/item/modular_computer/tablet))
		return FALSE
	if(!user.IsHolding(src) || !enabled || !screen_on || bsod || get_damage_value() > broken_damage)
		return FALSE
	if(!network_card?.check_functionality(roll_malfunction) || !processor_unit?.check_functionality(roll_malfunction))
		return FALSE
	if(battery_module?.battery?.charge > 0 && battery_module.check_functionality(roll_malfunction))
		return TRUE
	var/area/A = get_area(src)
	return tesla_link?.check_functionality(roll_malfunction) && A?.powered(EQUIP)

/mob/living/carbon/human
	var/datum/dice_link/dice_link
	var/next_dice_hack = 0

/mob/living/carbon/human/proc/held_hack_slate()
	if(!skill_check(SKILL_COMPUTER, SKILL_EXPERIENCED))
		return
	for(var/obj/item/modular_computer/S in list(get_active_hand(), get_inactive_hand()))
		if(S.usable_hack_slate(src))
			return S

/mob/living/carbon/human/proc/begin_dice_hack(atom/target, datum/click_handler/dice/handler)
	if(dice_link || !client || !canClick() || incapacitated() || restrained() || is_blind())
		return
	if(world.time < next_dice_hack)
		to_chat(src, SPAN_WARNING("Feedback prevents another override for [ceil((next_dice_hack - world.time) / 10)] seconds."))
		return
	var/obj/item/organ/internal/augment/active/dice/D = get_dice()
	var/obj/item/modular_computer/slate
	if(D && !D.offline())
		if(!D.buttons)
			D.activate()
		if(!D.buttons)
			return
		if(!handler)
			RemoveClickHandler(/datum/click_handler/dice)
	else
		if(handler)
			return
		D = null
		slate = held_hack_slate()
		if(!slate)
			to_chat(src, SPAN_WARNING("You need an active Central Interfacing Dice or Experienced Machine Lore and a working data-slate in hand."))
			return
	var/datum/dice_link/link = new(src, target, D, slate)
	dice_link = link
	link.attempt(handler)
	if(!QDELETED(link) && !link.linked_machine)
		qdel(link)
	if(!QDELETED(D))
		D.refresh_panel()

/datum/dice_link
	var/mob/living/carbon/human/owner
	var/atom/target
	var/obj/item/organ/internal/augment/active/dice/implant
	var/obj/item/modular_computer/slate
	var/obj/machinery/linked_machine
	var/link_expires = 0
	var/link_level
	var/attempt_handle
	var/end_reason

/datum/dice_link/New(mob/living/carbon/human/user, atom/device, obj/item/organ/internal/augment/active/dice/D, obj/item/modular_computer/S)
	..()
	owner = user
	target = device
	implant = D
	slate = S
	GLOB.logged_out_event.register(owner, src, PROC_REF(qdel_self))
	if(slate)
		GLOB.item_unequipped_event.register(slate, src, PROC_REF(slate_dropped))

/datum/dice_link/proc/slate_dropped()
	invalidate("You let go of the data-slate.")
	qdel(src)

/datum/dice_link/proc/invalidate(reason)
	if(!end_reason)
		end_reason = reason
	return FALSE

/datum/dice_link/proc/target_visible(view_range)
	if(owner.is_blind() || !isturf(owner.loc) || !isturf(target.loc) || owner.z != target.z || target.invisibility > owner.see_invisible)
		return FALSE
	if(ishuman(target))
		var/mob/living/carbon/human/H = target
		if(H.is_invisible_to(owner))
			return FALSE
	return (target in view(view_range, owner))

/datum/dice_link/proc/valid_target()
	if(end_reason || QDELETED(owner) || owner.dice_link != src || !owner.client)
		return FALSE
	if(QDELETED(target) || target == owner)
		return invalidate("The target is no longer available.")
	if(owner.incapacitated() || owner.restrained())
		return invalidate("You can no longer operate the interface.")
	if(slate && !target.Adjacent(owner))
		return invalidate("You moved out of reach of the controls.")
	if(!target_visible(owner.client.view))
		return invalidate("You lost sight of the target.")
	if(implant)
		if(QDELETED(implant) || owner.get_dice() != implant || !implant.buttons || implant.offline())
			return invalidate("Your Mechanicus Interface went offline.")
	else if(QDELETED(slate) || !slate.usable_hack_slate(owner))
		return invalidate("Your data-slate stopped working.")
	else if(!owner.skill_check(SKILL_COMPUTER, SKILL_EXPERIENCED))
		return invalidate("You no longer have the required Machine Lore.")
	if(ishuman(target))
		var/mob/living/carbon/human/H = target
		var/obj/item/organ/internal/augment/active/dice/D = H.get_dice()
		return (implant && D && !D.offline()) || invalidate("The other interface is unavailable.")
	if(istype(target, /obj/structure/closet))
		var/obj/structure/closet/C = target
		return ((C.setup & CLOSET_HAS_LOCK) && !C.opened && !C.broken && C.locked && length(C.get_req_access())) || invalidate("The lock is no longer engaged.")
	if(istype(target, /obj/machinery/door/airlock))
		var/obj/machinery/door/airlock/door = target
		return (door.operating != DOOR_OPERATING_BROKEN && door.canAIControl() && door.arePowerSystemsOn()) || invalidate("The door controls stopped responding.")
	var/obj/machinery/M = target
	return (istype(M) && M.supports_dice_override() && !M.inoperable()) || invalidate("No compatible controls are responding.")

/datum/dice_link/proc/readout(message)
	to_chat(owner, "<tt>\[[slate ? "Data-slate" : "CID"]\] [message]</tt>")

/datum/dice_link/proc/override_diagnostics(level, chance)
	var/list/messages = list()
	if(level >= DICE_COMMAND)
		messages += slate ? "Reading access seal..." : "Access seal received. Comparing cypher patterns..."
	if(level >= DICE_INQUISITION)
		messages += slate ? "Inquisitorial seal confirmed." : "Seal bears the authority of the Holy Inquisition."
	if(chance >= 90)
		messages += slate ? "Cypher recognised." : "Cypher matches a known pattern."
	else if(chance >= 70)
		messages += slate ? "Pattern identified." : "Most of the cypher follows a familiar pattern."
	else if(chance >= 50)
		messages += slate ? "Partial match." : "Partial match. Resolving irregularities..."
	else if(chance >= 30)
		messages += SPAN_WARNING(slate ? "Poor match." : "Few matching sequences. Override doubtful.")
	else if(chance >= 10)
		messages += SPAN_WARNING(slate ? "Weak match." : "Only fragments of the cypher are recognisable.")
	else
		messages += SPAN_WARNING("No reliable match. Override unlikely.")
	if(level >= DICE_MAXIMUM)
		messages += slate ? "Awaiting reply..." : "Override submitted. Awaiting authentication..."
	return messages

/datum/dice_link/proc/continue_attempt(list/messages, finish, interval)
	if(!valid_target())
		return FALSE
	var/remaining = finish - world.time
	if(length(messages) && remaining > 0 && remaining <= length(messages) * interval)
		readout(messages[1])
		messages.Cut(1, 2)
	return TRUE

/datum/dice_link/proc/wait_for_attempt(duration, list/messages)
	// A busy target would reject do_after after replacing the user's current action.
	if(target?.do_unique_target_user)
		to_chat(owner, SPAN_WARNING("\The [target] is already in use."))
		return FALSE
	attempt_handle = sequential_id("/proc/do_after")
	var/datum/callback/check
	if(length(messages))
		check = new(src, PROC_REF(continue_attempt), messages, world.time + duration, duration / (length(messages) + 1))
	else
		check = new(src, PROC_REF(valid_target))
	var/interrupted = do_after_detailed(owner, duration, target, DO_DEFAULT | DO_TARGET_CAN_MOVE | DO_USER_UNIQUE_ACT, user_handle = attempt_handle, continue_check = check)
	attempt_handle = null
	return !interrupted && !QDELETED(src)

/datum/dice_link/proc/attempt(datum/click_handler/dice/handler)
	if(!valid_target())
		return
	if(slate && !slate.usable_hack_slate(owner, TRUE))
		invalidate("Your data-slate malfunctioned.")
		return
	var/mob/living/carbon/human/user = owner
	var/mob/living/carbon/human/victim
	var/obj/item/organ/internal/augment/active/dice/other
	var/obj/device
	var/level
	var/list/messages
	var/duration = 3 SECONDS
	if(ishuman(target))
		victim = target
		other = victim.get_dice()
		to_chat(user, SPAN_WARNING("Contesting another Dice. The defender has the advantage."))
	else
		device = target
		var/static/list/levels = list("Routine", "Department", "Restricted", "Command", "Maximum", "Inquisitorial")
		var/static/list/cyphers = list("MSEC-1", "MSEC-2", "MSEC-3", "MSEC-4", "Vermillion Mechanica", "Obscura Inquisitoria")
		level = device.dice_difficulty()
		duration = dice_hack_time(level)
		readout("\The [device] - <b>[cyphers[level]]</b> encryption. [levels[level]] security.")
		if(!user.skill_check(SKILL_COMPUTER, dice_min_rank(level, !!slate)))
			var/singleton/hierarchy/skill/lore = GET_SINGLETON(SKILL_COMPUTER)
			to_chat(user, SPAN_WARNING("[levels[level]] security requires [lore.levels[dice_min_rank(level, !!slate)]] Machine Lore."))
			return
		var/chance = skill_roll_chance(user.override_target(level, !!slate))
		readout(SPAN_NOTICE("Override takes [duration / (1 SECOND)] seconds. Estimated success [chance]%."))
		if(level >= DICE_DEPARTMENT)
			messages = override_diagnostics(level, chance)
		if(slate)
			to_chat(user, SPAN_WARNING("A failed override will shut down the slate and burn your hand."))
	implant?.refresh_panel()
	var/targeting = !!handler
	if(!wait_for_attempt(duration, messages))
		if(targeting && !QDELETED(handler) && user?.GetClickHandler() == handler)
			user.RemoveClickHandler(handler)
		return
	if(targeting)
		if(QDELETED(handler) || user.GetClickHandler() != handler)
			return
		user.RemoveClickHandler(handler)
	if(victim)
		if(other != victim.get_dice())
			return
		var/margin = dice_contest_margin(user.get_scaled_skill(SKILL_COMPUTER), victim.get_scaled_skill(SKILL_COMPUTER), skill_roll(), skill_roll(), skill_roll())
		if(margin > 0)
			other.disrupt()
			to_chat(user, SPAN_NOTICE("Override accepted. The opposing interface is disabled for 20 seconds."))
		else
			failure(target, margin <= -10)
	else
		if(device.dice_difficulty() != level || !user.skill_check(SKILL_COMPUTER, dice_min_rank(level, !!slate)))
			to_chat(user, SPAN_WARNING("Security level changed. Restart the override."))
			return
		var/roll = skill_roll()
		if(roll < user.override_target(level, !!slate))
			failure(device, roll <= 4, level)
		else if(istype(device, /obj/structure/closet))
			var/obj/structure/closet/C = device
			C.locked = FALSE
			if(istype(C, /obj/structure/closet/warhammer/secure_closet/personal))
				var/obj/structure/closet/warhammer/secure_closet/personal/P = C
				P.set_owner(null)
			C.update_icon()
			readout(SPAN_GOOD("Override accepted. Lock released on [C]."))
		else
			connect_machine(device, level)

/datum/dice_link/proc/failure(atom/alarm_target, severe, level = null)
	dice_tamper_alarm(alarm_target, owner)
	var/mob/living/carbon/human/user = owner
	var/recovery = slate ? 30 SECONDS : 10 SECONDS
	if(severe)
		recovery *= 2
	if(level == DICE_INQUISITION)
		recovery += 20 SECONDS
	user.next_dice_hack = world.time + recovery
	var/burn = dice_feedback_burn(level, severe, !!slate)
	if(slate)
		var/hand_zone = user.l_hand == slate ? BP_L_HAND : BP_R_HAND
		slate.shutdown_computer(FALSE)
		readout(SPAN_DANGER("Override rejected. Emergency shutdown."))
		to_chat(user, SPAN_DANGER("The data-slate burns your hand and shuts down!"))
		user.apply_damage(burn, DAMAGE_BURN, hand_zone)
		user.Stun(severe ? 5 : 2)
		return
	readout(SPAN_WARNING("Override rejected. The Hack Tool is recovering."))
	if(burn)
		to_chat(user, SPAN_DANGER(severe ? "Feedback sears your skull!" : "You feel a sharp burn at the implant."))
		user.apply_damage(burn, DAMAGE_BURN, BP_HEAD)
	if(severe)
		user.Stun(3)

/datum/dice_link/proc/connect_machine(obj/machinery/M, level)
	if(!M.supports_dice_override())
		to_chat(owner, SPAN_WARNING("No compatible electronic controls."))
		return
	linked_machine = M
	link_level = level
	link_expires = world.time + 30 SECONDS
	if(M.CanUseTopic(owner, M.DefaultTopicState()) != STATUS_INTERACTIVE)
		linked_machine = null
		to_chat(owner, SPAN_WARNING("The controls are unresponsive."))
		return
	START_PROCESSING(SSobj, src)
	var/opened
	if(istype(M, /obj/machinery/door/airlock))
		SSnano.close_user_uis(owner, M)
		M.ui_interact(owner, state = GLOB.dice_state)
		opened = SSnano.get_open_ui(owner, M, "main")
	else if(istype(M, /obj/machinery/computer/telecomms/monitor) || istype(M, /obj/machinery/computer/prisoner) || istype(M, /obj/machinery/computer/area_atmos))
		opened = M.attack_hand(owner)
	else
		opened = M.interface_interact(owner)
	if(QDELETED(src))
		return
	if(!opened || !controls(M))
		invalidate("The controls did not respond.")
		qdel(src)
		return
	if(slate)
		readout(SPAN_GOOD("Override accepted. Stay beside [M] and hold the data-slate for up to 30 seconds. Choose Hack again to disconnect."))
	else
		readout(SPAN_GOOD("Override accepted. Keep [M] in sight to maintain the link for up to 30 seconds."))

/datum/dice_link/Process()
	if(!controls(linked_machine))
		qdel(src)

/datum/dice_link/Destroy()
	STOP_PROCESSING(SSobj, src)
	if(owner)
		if(end_reason && owner.client)
			to_chat(owner, SPAN_WARNING("Interface disconnected. [end_reason]"))
		if(attempt_handle && owner.do_unique_user_handle == attempt_handle)
			owner.do_unique_user_handle = 0
		GLOB.logged_out_event.unregister(owner, src)
		if(owner.dice_link == src)
			owner.dice_link = null
	if(slate)
		GLOB.item_unequipped_event.unregister(slate, src)
	var/obj/machinery/M = linked_machine
	linked_machine = null
	if(!QDELETED(M) && owner)
		// NTOS windows belong to the OS or its program, even on a fixed console.
		for(var/datum/nanoui/ui in owner.open_uis)
			if(ui.src_object?.nano_host() == M)
				ui.close()
		if(istype(M, /obj/machinery/computer/modular))
			var/datum/extension/interactive/ntos/os = get_extension(M, /datum/extension/interactive/ntos)
			for(var/datum/computer_file/program/P in os?.running_programs)
				if(P.dice_override == src)
					os.kill_program_remote(P, TRUE)
		if(owner.machine == M)
			owner.unset_machine()
	owner = null
	implant = null
	slate = null
	target = null
	return ..()

/datum/dice_link/proc/controls(obj/machinery/M)
	if(M != linked_machine || end_reason)
		return FALSE
	if(!M)
		return invalidate("The controls are no longer available.")
	if(world.time >= link_expires)
		return invalidate("The 30-second connection expired.")
	if(!valid_target())
		return FALSE
	if(!link_level || M.dice_difficulty() > link_level || !owner.skill_check(SKILL_COMPUTER, dice_min_rank(link_level, !!slate)))
		return invalidate("The security level changed.")
	return TRUE

/mob/living/carbon/human/proc/dice_controls(obj/machinery/M)
	return dice_link && dice_link.controls(M)

/obj/machinery/proc/has_dice_link(atom/movable/A)
	var/mob/living/carbon/human/H = A
	return istype(H) && H.dice_controls(src)

// The link grants this bearer the machine's controls without changing its access list or the bearer's ID.
/obj/machinery/check_access(atom/movable/A)
	return has_dice_link(A) || ..()

/obj/machinery/computer/allowed(mob/M)
	return has_dice_link(M) || ..()

GLOBAL_DATUM_INIT(dice_state, /datum/topic_state/dice, new)

/datum/topic_state/dice/can_use_topic(src_object, mob/user)
	var/mob/living/carbon/human/H = user
	return (istype(H) && H.dice_controls(src_object)) ? STATUS_INTERACTIVE : STATUS_CLOSE
