/datum/unit_test/airlock_wiring
	name = "MACHINE: Airlock wiring and tamper protection"

/datum/unit_test/airlock_wiring/start_test()
	var/list/layouts = list()
	for(var/obj/machinery/door/airlock/A in SSmachines.machinery)
		var/datum/wires/airlock/W = A.wires
		if(!istype(W))
			continue
		var/layout = "\ref[W.wires]"
		if(layouts[layout] || length(W.wires) != W.wire_count)
			fail("Shared or incomplete wiring on [log_info_line(A)].")
			return TRUE
		layouts[layout] = TRUE
		var/level = dice_security_level(A.get_req_access())
		if(A.servo_guarded)
			level = max(level, DICE_MAXIMUM)
			var/list/muzzles = list()
			for(var/obj/machinery/servo_turret/gun in range(1, A))
				if(gun.guarded_door() != A)
					continue
				var/turf/muzzle = get_step(gun, gun.dir)
				if(muzzle && !muzzle.density && muzzle != A.loc)
					muzzles |= muzzle
			if(length(muzzles) != 2 || A.check_access_list(list()))
				fail("Invalid sentry positions or missing access on [log_info_line(A)].")
				return TRUE
		else if(A.command_wiring || A.secured_wires)
			level = max(level, DICE_COMMAND)
		if(A.dice_difficulty() != level)
			fail("Incorrect tamper protection on [log_info_line(A)].")
			return TRUE
	if(!length(layouts))
		skip("No airlocks found.")
	else
		pass("Airlocks have individual wiring and the expected security levels.")
	return TRUE

/datum/unit_test/console_operators
	name = "MACHINE: Shared cogitators check the current operator"

// Supply a disk and signal without relying on a powered ship network.
/datum/extension/interactive/ntos/operator_test
	var/datum/computer_file/program/app

/datum/extension/interactive/ntos/operator_test/get_file(filename)
	if(filename == app.filename)
		return app

/datum/extension/interactive/ntos/operator_test/get_hardware_flag()
	return PROGRAM_CONSOLE

/datum/extension/interactive/ntos/operator_test/get_ntnet_status()
	return TRUE

/datum/extension/interactive/ntos/operator_test/get_program_capacity()
	return 10

/datum/unit_test/console_operators/start_test()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/first = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/second = new(site, SPECIES_HUMAN)
	var/obj/item/card/id/badge = new(first)
	badge.access = list(access_restricted_command)
	first.put_in_hands(badge)
	var/obj/device = new(site)
	var/datum/extension/interactive/ntos/operator_test/os = new(device)
	var/datum/computer_file/program/docking/app = new
	os.app = app
	var/list/errors = list()
	if(os.run_program_remote(app.filename, second))
		errors += "unqualified launch"
	if(os.run_program_remote(app.filename, first) != app)
		errors += "qualified launch"
	else
		if(os.run_program_remote(app.filename, second) || os.activate_program(app, second))
			errors += "unqualified resume"
		if(os.activate_program(app, first) != app || !app.NM.valid_program_session(first))
			errors += "qualified activation"
		if(!app.NM.check_access(first, access_restricted_command) || app.NM.check_access(second, access_restricted_command) || app.NM.valid_program_session(second))
			errors += "shared clearance"
		first.drop_from_inventory(badge)
		if(app.NM.valid_program_session(first) || app.NM.check_access(first, access_restricted_command) || os.run_program_remote(app.filename, first))
			errors += "removed badge"
		second.put_in_hands(badge)
		if(os.run_program_remote(app.filename, second) != app || !app.NM.valid_program_session(second))
			errors += "new qualified operator"
		os.minimize_program()
		if(app.NM.valid_program_session(second))
			errors += "inactive window"
		os.kill_program_remote(app, TRUE)
	qdel(app)
	var/datum/computer_file/program/camera_monitor/monitor = new
	os.app = monitor
	badge.access = list(access_restricted)
	if(os.run_program_remote(monitor.filename, second) != monitor || os.activate_program(monitor, second) != monitor)
		errors += "camera launch"
	else
		var/datum/nano_module/camera_monitor/panel = monitor.NM
		var/obj/machinery/camera/feed = new(site)
		feed.network = list(NETWORK_BRIDGE)
		var/datum/nanoui/camera_feed/view_a = new(first, panel, "main", "sec_camera.tmpl")
		var/datum/nanoui/camera_feed/view_b = new(second, panel, "main", "sec_camera.tmpl")
		SSnano.ui_opened(view_a)
		SSnano.ui_opened(view_b)
		view_b.current_network = NETWORK_BRIDGE
		view_b.set_current(feed)
		if(!panel.valid_program_session(first) || panel.selected_network(first) || panel.can_view_feed(first) || os.check_eye(first) != -1)
			errors += "inherited camera clearance"
		if(!panel.can_view_feed(second))
			errors += "qualified viewer"
		badge.access.Cut()
		if(panel.selected_network(second) || panel.can_view_feed(second) || os.check_eye(second) != -1)
			errors += "revoked clearance on held badge"
		badge.access += get_camera_access(NETWORK_BRIDGE)
		if(view_b.current_camera)
			errors += "revoked feed still selected"
		view_b.set_current(feed)
		if(!panel.can_view_feed(second))
			errors += "restored network clearance"
		feed.status = FALSE
		if(panel.can_view_feed(second))
			errors += "offline camera"
		feed.status = TRUE
		feed.network = list(NETWORK_MEDICAL)
		if(panel.can_view_feed(second))
			errors += "camera changed networks"
		view_a.close()
		if(view_b.current_camera != feed)
			errors += "closing another viewer"
		view_b.close()
		if(panel.display_for(second) || view_b.current_camera)
			errors += "camera close"
		qdel(feed)
	os.kill_program_remote(monitor, TRUE)
	qdel(monitor)
	qdel(os)
	check_terminals(first, second, errors)
	qdel(device)
	qdel(badge)
	qdel(first)
	qdel(second)
	if(length(errors))
		fail("Unexpected program access for [english_list(errors)].")
	else
		pass("Launch, resume, badge changes and active windows follow the current operator.")
	return TRUE

/datum/unit_test/console_operators/proc/check_terminals(mob/living/carbon/human/first, mob/living/carbon/human/second, list/errors)
	var/turf/site = get_turf(first)
	var/datum/topic_state/console_prompt_test/state = new
	var/obj/machinery/computer/guestpass/guest = new(site)
	var/obj/item/card/id/card = new(guest)
	guest.giver = card
	guest.accesses = list(access_medical, access_research)
	card.access = list(access_research)
	var/list/grants = guest.current_grants()
	if(length(grants) != 1 || !(access_research in grants))
		errors += "stale guest permissions"
	card.access.Cut()
	if(length(guest.current_grants()) || length(grants) != 1)
		errors += "guest pass snapshot"
	var/obj/item/card/id/inquisition/seal = new(guest)
	var/datum/computer_file/program/card_mod/editor = new
	editor.apply_access(card, list(access_inquisition, access_medical))
	if((access_inquisition in card.GetAccess()) || !(access_medical in card.GetAccess()) || (access_inquisition in get_access_ids()))
		errors += "Inquisition access issued by ID console"
	editor.remove_nt_access(seal)
	if(!(access_inquisition in seal.GetAccess()) || (access_inquisition in seal.access))
		errors += "Inquisition seal stored as writable access"
	guest.giver = seal
	guest.accesses = list(access_inquisition)
	if(length(guest.current_grants()))
		errors += "Inquisition access issued by guest terminal"
	guest.giver = null
	qdel(editor)
	qdel(seal)
	card.forceMove(site)
	qdel(guest)

	var/datum/money_account/a = new
	var/datum/money_account/b = new
	a.account_number = 100001
	b.account_number = -101
	all_money_accounts += list(a, b)
	var/obj/machinery/computer/account_database/db = new(site)
	db.interact_offline = TRUE
	card.forceMove(db)
	db.held_card = card
	card.access = list(access_hop)
	var/datum/nanoui/account_database/one = new(first, db, "main", "accounts_terminal.tmpl")
	var/datum/nanoui/account_database/two = new(second, db, "main", "accounts_terminal.tmpl")
	one.state = state
	two.state = state
	one.selected = a
	two.selected = b
	var/list/left = db.account_data(first, one)
	var/list/right = db.account_data(second, two)
	if(left["account_number"] != a.account_number || right["account_number"] != b.account_number || left["accounts"])
		errors += "independent account views"
	a.owner_only = TRUE
	card.access = list(access_roguetrader)
	left = db.account_data(first, one)
	if(!left["access_level"] || one.selected || ("money" in left))
		errors += "private account visible to command"
	for(var/list/entry in left["accounts"])
		if(entry["account_number"] == a.account_number)
			errors += "private account listed"
	one.selected = b
	state.result = STATUS_UPDATE
	right = db.account_data(second, two)
	if(two.selected || right["access_level"] || ("owner_name" in right) || ("money" in right))
		errors += "read-only accounts window"
	state.result = STATUS_INTERACTIVE
	card.access.Cut()
	left = db.account_data(first, one)
	if(one.selected || left["access_level"] || ("money" in left) || ("transactions" in left) || ("accounts" in left) || ("station_account_number" in left))
		errors += "account information after access loss"
	one.close()
	two.close()
	db.held_card = null
	card.forceMove(site)
	qdel(db)

	var/obj/machinery/creditorium/terminal = new(site)
	terminal.interact_offline = TRUE
	var/datum/mind/owner = new
	first.mind = owner
	owner.current = first
	owner.initial_account = a
	a.remote_access_pin = 1234
	if(attempt_account_access(a.account_number, 1234, 2, second) || attempt_account_access(a.account_number, 1234, 2) || attempt_account_access(a.account_number, 0, 0, first) != a)
		errors += "private account authentication"
	card.associated_account_number = a.account_number
	second.put_in_hands(card)
	if(payment_still_valid(second, terminal, card, card, a))
		errors += "stolen card payment"
	second.unEquip(card, site)
	first.put_in_hands(card)
	if(!payment_still_valid(first, terminal, card, card, a))
		errors += "owner card payment"
	first.unEquip(card, site)
	a.security_level = 2
	if(attempt_account_access(a.account_number, 0, 2, first) || attempt_account_access(a.account_number, 1234, 2, first) != a)
		errors += "private account PIN"
	terminal.start_session(second, a)
	if(terminal.session || terminal.authenticated_account)
		errors += "private account session opened by another user"
	terminal.start_session(first, a)
	terminal.session.state = state
	if(!terminal.session_available(first) || terminal.session_available(second) || terminal.authenticated_account != a)
		errors += "shared creditorium session"
	state.result = STATUS_UPDATE
	if(!terminal.session_available(second) || terminal.authenticated_account || terminal.session)
		errors += "expired creditorium session"
	state.result = STATUS_INTERACTIVE
	terminal.start_session(first, a)
	terminal.session.state = state
	owner.initial_account = null
	terminal.session_available(first)
	if(terminal.session || terminal.authenticated_account)
		errors += "private account retained after ownership loss"
	first.mind = null
	owner.current = null
	qdel(owner)
	qdel(terminal)
	all_money_accounts -= list(a, b)
	qdel(a)
	qdel(b)

	var/obj/machinery/computer/prisoner/prison = new(site)
	var/obj/item/implant/tracking/tracker = new(site)
	if(prison.eligible_implant(tracker))
		errors += "loose implant"
	tracker.implant_in_mob(first, BP_CHEST)
	if(!prison.eligible_implant(tracker))
		errors += "installed implant"
	tracker.removed()
	if(prison.eligible_implant(tracker))
		errors += "removed implant"
	qdel(tracker)
	qdel(prison)

	var/obj/machinery/computer/ship/helm/helm = new(site)
	helm.viewers = list(weakref(first))
	if(!helm.viewing_overmap(first) || helm.viewing_overmap(second) || helm.relaymove(second, NORTH) || helm.can_steer(first))
		errors += "helm viewer isolation"
	var/datum/nanoui/ship_control/window = new(first, helm, "main", "helm.tmpl")
	var/obj/next_console = new(site)
	first.set_machine(next_console)
	window.close()
	if(helm.viewing_overmap(first) || first.machine != next_console)
		errors += "helm view cleanup"
	first.unset_machine()
	qdel(next_console)
	qdel(helm)

	var/obj/machinery/requests_console/requests = new(site)
	requests.interact_offline = TRUE
	requests.announcementConsole = TRUE
	requests.screen = 8
	first.put_in_hands(card)
	card.access = list(access_RC_announce)
	requests.announcement_session = new(requests, first, state)
	requests.announcement_id = weakref(card)
	if(requests.announcement_card(first) != card || requests.announcement_card(second))
		errors += "announcement operator"
	card.access.Cut()
	if(requests.announcement_card(first))
		errors += "revoked announcement access"
	card.access = list(access_RC_announce)
	first.drop_from_inventory(card)
	if(requests.announcement_card(first))
		errors += "discarded announcement card"
	qdel(requests)
	qdel(card)
	qdel(state)

/datum/topic_state/console_prompt_test
	var/result = STATUS_INTERACTIVE

/datum/topic_state/console_prompt_test/can_use_topic(src_object, mob/user)
	return result

/datum/dice_link/visibility_test/valid_target()
	return target_visible(3)

/datum/unit_test/console_prompts
	name = "MACHINE: Interrupted console prompts and CID attempts"
	var/finished
	var/completed

/datum/unit_test/console_prompts/proc/start_attempt(datum/dice_link/link)
	set waitfor = FALSE
	completed = link.wait_for_attempt(10 SECONDS)
	finished = TRUE

/datum/unit_test/console_prompts/start_test()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/user = new(site, SPECIES_HUMAN)
	var/obj/device = new(site)
	var/datum/topic_state/console_prompt_test/state = new
	var/datum/console_prompt/prompt = new(device, user, state)
	var/list/errors = list()
	if(!prompt.valid())
		errors += "interactive dialog"
	for(var/status in list(STATUS_CLOSE, STATUS_DISABLED, STATUS_UPDATE))
		state.result = status
		if(prompt.valid())
			errors += "invalid status [status]"
	state.result = STATUS_INTERACTIVE
	device.req_access = list(access_restricted_command)
	if(prompt.valid())
		errors += "changed clearance"
	device.req_access = list()
	var/datum/nano_module/module = new(device)
	var/datum/console_prompt/module_prompt = new(module, user, state)
	if(!module_prompt.valid())
		errors += "original console"
	module.host = user
	if(module_prompt.valid())
		errors += "replaced console"
	qdel(module_prompt)
	qdel(module)
	var/datum/nanoui/ui = new(user, device, "rcon", "rcon.tmpl", state = state)
	SSnano.ui_opened(ui)
	var/datum/console_prompt/window_prompt = new(device, user)
	if(!window_prompt.valid())
		errors += "open window"
	ui.status = STATUS_UPDATE
	if(window_prompt.valid())
		errors += "read-only window"
	ui.close()
	if(window_prompt.valid())
		errors += "closed window"
	qdel(window_prompt)
	var/datum/dice_link/link = new(user, device)
	user.dice_link = link
	start_attempt(link)
	if(!link.attempt_handle || user.do_unique_user_handle != link.attempt_handle)
		errors += "missing attempt"
	qdel(link)
	sleep(1 + world.tick_lag) // do_after_detailed polls once per decisecond.
	if(user.dice_link || user.do_unique_user_handle || !finished || completed)
		errors += "cancelled attempt"
	link = new(user, device)
	user.dice_link = link
	var/other_handle = sequential_id("/proc/do_after")
	user.do_unique_user_handle = other_handle
	device.do_unique_target_user = user
	if(link.wait_for_attempt(1) || user.do_unique_user_handle != other_handle)
		errors += "busy target interrupted another action"
	device.do_unique_target_user = null
	link.attempt_handle = sequential_id("/proc/do_after")
	qdel(link)
	if(user.do_unique_user_handle != other_handle)
		errors += "unrelated action cancelled"
	user.do_unique_user_handle = 0
	var/datum/dice_link/visibility_test/tracking = new(user, device)
	user.dice_link = tracking
	user.see_in_dark = 8
	finished = FALSE
	start_attempt(tracking)
	device.forceMove(get_step(site, NORTH))
	sleep(1 + world.tick_lag)
	if(finished || !tracking.valid_target())
		errors += "visible moving target"
	device.invisibility = user.see_invisible + 1
	sleep(1 + world.tick_lag)
	device.invisibility = 0
	if(!finished || completed || user.do_unique_user_handle)
		errors += "interrupted visibility"
	qdel(tracking)
	qdel(device)
	if(prompt.valid())
		errors += "deleted target"
	var/obj/machinery/computer/ship/base_console = new(site)
	if(base_console.supports_dice_override())
		errors += "ship console without controls"
	qdel(base_console)
	var/obj/machinery/computer/shuttle/physical = locate() in world
	var/obj/machinery/computer/modular/console = locate() in world
	if(physical && physical.supports_dice_override())
		errors += "physical console"
	if(console && !console.supports_dice_override())
		errors += "modular console"
	if(console)
		link = new(user, console)
		user.dice_link = link
		link.linked_machine = console
		link.link_expires = world.time
		var/datum/console_prompt/linked_prompt = new(console, user, state)
		if(linked_prompt.link?.resolve() != link || linked_prompt.valid() || !link.end_reason)
			errors += "expired link"
		qdel(link)
		if(linked_prompt.valid())
			errors += "disconnected link"
		qdel(linked_prompt)
	qdel(prompt)
	qdel(state)
	qdel(user)
	if(length(errors))
		fail("Unexpected interaction result for [english_list(errors)].")
	else
		pass("Only live prompts accept changes and cancellation ends the matching action.")
	return TRUE

/datum/unit_test/blast_door_processing
	name = "MACHINE: Idle blast doors retain remote control and evacuation processing"

/datum/unit_test/blast_door_processing/start_test()
	var/turf/site = get_safe_turf()
	for(var/path in list(/obj/machinery/door/blast/regular, /obj/machinery/door/blast/shutters, /obj/machinery/door/blast/regular/escape_pod))
		var/obj/machinery/door/blast/door = new path(site)
		var/should_process = istype(door, /obj/machinery/door/blast/regular/escape_pod)
		if(!!(door.processing_flags & MACHINERY_PROCESS_SELF) != should_process)
			fail("Incorrect processing state for [path].")
		if(!door.number_of_components(/obj/item/stock_parts/radio/receiver) || !(door in SSmachines.machinery))
			fail("Missing receiver or machinery registration on [path].")
		qdel(door)
	if(!reported)
		pass("Only the escape pod polls and all three doors retain their receivers.")
	return TRUE

/datum/unit_test/portable_connector_processing
	name = "MACHINE: Idle portable connectors wake on network loss and attachment"

/datum/unit_test/portable_connector_processing/start_test()
	var/turf/site = get_safe_turf()
	var/turf/middle = get_step(site, NORTH)
	var/turf/far_side = get_step(middle, NORTH)
	for(var/turf/tile in list(site, middle, far_side))
		if(locate(/obj/machinery/atmospherics) in tile)
			fail("Connector test needs three clear tiles.")
			return TRUE
	var/initial_networks = length(SSmachines.pipenets)
	var/obj/machinery/atmospherics/portables_connector/port = new(site)
	var/obj/machinery/atmospherics/portables_connector/other = new(far_side)
	port.set_dir(NORTH)
	var/obj/machinery/atmospherics/pipe/simple/link = new(middle)
	var/obj/item/pipe/builder = new(site)
	builder.build_binary(link)
	qdel(builder)
	if(!port.network || port.network != other.network || length(SSmachines.pipenets) != initial_networks + 1)
		fail("Construction did not create exactly one shared network.")
	if(port.Process() != PROCESS_KILL)
		fail("Empty port kept polling after construction.")
	STOP_PROCESSING_MACHINE(port, MACHINERY_PROCESS_SELF)
	qdel(port.network)
	if(!(port.processing_flags & MACHINERY_PROCESS_SELF) || port.Process() != PROCESS_KILL || !port.network)
		fail("Idle port did not wake, rebuild and return to sleep.")
	STOP_PROCESSING_MACHINE(port, MACHINERY_PROCESS_SELF)

	var/obj/machinery/portable_atmospherics/device = new(site)
	if(!device.connected_port)
		device.connect(port)
	var/datum/gas_mixture/air = device.air_contents
	var/datum/pipe_network/network = port.network
	if(network)
		network.update = FALSE
		if(!(port.processing_flags & MACHINERY_PROCESS_SELF) || port.Process() == PROCESS_KILL || !network.update || !(air in network.gases))
			fail("Attached port did not resume gas sharing.")
		device.disconnect()
		if((air in network.gases) || port.Process() != PROCESS_KILL)
			fail("Detached port retained gas or kept polling.")
		STOP_PROCESSING_MACHINE(port, MACHINERY_PROCESS_SELF)
		device.connect(port)
		qdel(device)
		if(port.connected_device || (air in network.gases) || port.Process() != PROCESS_KILL)
			fail("Deleting a portable left its connection active.")
	else
		fail("Missing network after attaching a portable.")
		qdel(device)
	qdel(link)
	if(port.node || port.network || length(SSmachines.pipenets) != initial_networks)
		fail("Removing the pipe left a stale connection or network.")
	qdel(port)
	qdel(other)
	if(!reported)
		pass("Portable connector rebuilt and slept correctly through attachment, removal and deletion.")
	return TRUE

/datum/unit_test/machines_shall_obey_part_maximum
	name = "MACHINE: All mapped machines shall respect their own maximum component limit."

/datum/unit_test/machines_shall_obey_part_maximum/start_test()
	var/failed = list()
	var/passed = list()
	for(var/thing in SSmachines.machinery)
		var/obj/machinery/machine = thing
		if(passed[machine.type] || failed[machine.type])
			continue
		for(var/path in machine.maximum_component_parts)
			if(machine.number_of_components(path) > machine.maximum_component_parts[path])
				failed[machine.type] = TRUE
				log_bad("[log_info_line(machine)] had too many components of type [path].")
		if(!failed[machine.type])
			passed[machine.type] = TRUE

	if(length(failed))
		fail("One or more machines had too many components.")
	else
		pass("All machines respected component limits.")
	return  1

/datum/unit_test/machines_with_circuits_shall_have_construct_states
	name = "MACHINE: All mapped machines with corresponding circuits shall use construct states."

/datum/unit_test/machines_with_circuits_shall_have_construct_states/start_test()
	var/failed = list()
	var/passed = list()
	for(var/thing in SSmachines.machinery)
		var/obj/machinery/machine = thing
		if(passed[machine.type] || failed[machine.type])
			continue
		var/path = machine.base_type || machine.type
		var/circuit_type = GLOB.machine_path_to_circuit_type[path]
		if(circuit_type && !machine.construct_state)
			failed[machine.type] = TRUE
			log_bad("[log_info_line(machine)] had an associated circuit of type [circuit_type] but no construction state.")
		else
			passed[machine.type] = TRUE

	if(length(failed))
		fail("One or more machines lacked a construction state despite having a circuit.")
	else
		pass("All machines with circuits had construction states.")
	return  1

/datum/unit_test/machine_construct_states_shall_be_valid
	name = "MACHINE: All mapped machines with construct states shall meet state requirements."

/datum/unit_test/machine_construct_states_shall_be_valid/start_test()
	var/failed = list()
	for(var/thing in SSmachines.machinery)
		var/obj/machinery/machine = thing
		if(failed[machine.type])
			continue
		if(!machine.construct_state)
			continue
		var/fail = machine.construct_state.fail_unit_test(machine)
		if(fail)
			failed[machine.type] = TRUE
			log_bad(fail)

	if(length(failed))
		fail("One or more machines had an invalid construction state.")
	else
		pass("All machines had valid construction states.")
	return  1


/datum/unit_test/fabricator_recipes_shall_be_buildable
	name = "MACHINE: All fabricators will be able to produce all of their recipes"

/datum/unit_test/fabricator_recipes_shall_be_buildable/start_test()
	var/failed = list()
	for(var/thing in typesof(/obj/machinery/fabricator))
		var/obj/machinery/fabricator/fab = new thing
		for(var/datum/fabricator_recipe/recipe in SSfabrication.get_recipes(fab.fabricator_class))
			for(var/mat in recipe.resources)
				if(isnull(fab.storage_capacity[mat]))
					log_bad("[fab.name] ([fab.type]) could not print [recipe.name] due to lacking [mat].")
					failed += thing
					break
		qdel(fab)
	if(length(failed))
		fail("One or more fabricators could not produce an associated recipe.")
	else
		pass("All fabricators could produce their associated recipes.")
	return  1
