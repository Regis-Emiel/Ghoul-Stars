/datum/unit_test/vox_links
	name = "Vox - wrapped distance and isolation"

/datum/unit_test/vox_links/start_test()
	var/list/states = icon_states('icons/map_project/port/bridge_vox.dmi')
	if(!("bridge_vox0" in states) || !("bridge_vox1" in states))
		fail("Missing floor caster artwork.")
		return TRUE
	var/datum/map/map = new
	map.overmap_size = 35
	map.vox_group = "Bridge"
	var/span = map.overmap_size - 2
	for(var/dx = -span to span)
		for(var/dy = -span to span)
			var/distance = max(min(abs(dx), span - abs(dx)), min(abs(dy), span - abs(dy)))
			if(map.overmap_distance(dx, dy) != distance || map.vox_distance_allowed(dx, dy, FALSE, FALSE) != (distance <= 4) || map.vox_distance_allowed(dx, dy, TRUE, FALSE) != (distance <= 1) || map.vox_distance_allowed(dx, dy, FALSE, TRUE) != (distance <= 1) || map.vox_distance_allowed(dx, dy, TRUE, TRUE))
				fail("Unexpected route at [dx], [dy] for distance [distance].")
				return TRUE
	map.station_levels = list(101, 102)
	map.register_vox_group("Bridge", map.station_levels)
	map.register_vox_group("Escort", list(103, 104))
	map.register_vox_group("Escort", list(105))
	var/list/local = map.local_vox_levels(103)
	if(!(104 in local) || (105 in local))
		fail("Separate template loads shared their local channels.")
		return TRUE
	var/datum/map_vox_group/bridge = map.vox_groups_by_z["101"]
	bridge.external_vox_restricted = TRUE
	if(map.caster_link(101, 103) || map.caster_link(103, 102) || !map.caster_link(102, 101) || !map.ship_in_vox_range(102) || map.ship_in_vox_range(103))
		fail("Bridge silence must work in both directions and preserve local service.")
		return TRUE
	var/datum/map/live = GLOB.using_map
	if(live.vox_group && length(live.station_levels))
		var/home = live.station_levels[1]
		var/list/reachable = live.vox_broadcast_levels(home, HAIL_FREQ)
		for(var/key in map_sectors)
			var/level = text2num(key)
			if(live.ship_in_vox_range(level) != (level in reachable))
				fail("Voice and slate destinations disagree at [level].")
				return TRUE
		for(var/obj/overmap/visitable/ship/landable/shuttle in SSshuttle.ships)
			if(!length(shuttle.map_z))
				continue
			var/deck = shuttle.map_z[1]
			if(deck in live.station_levels)
				continue
			var/old_status = shuttle.status
			shuttle.status = SHIP_STATUS_TRANSIT
			var/connected = live.ship_in_vox_range(deck) || live.caster_link(home, deck) || live.caster_link(deck, home) || (home in live.vox_broadcast_levels(deck, HAIL_FREQ))
			shuttle.status = old_status
			if(connected)
				fail("A shuttle in transit kept an external link.")
				return TRUE
	pass("Checked 4,489 offsets.")
	return TRUE

/datum/unit_test/vox_radios
	name = "Vox - private headsets, uploads and equipment"

/datum/unit_test/vox_radios/start_test()
	var/turf/site = get_safe_turf()
	if(!site)
		fail("No test turf.")
		return TRUE
	var/list/errors = list()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/nearby = new(site, SPECIES_HUMAN)
	var/obj/item/device/radio/headset/left = new(H)
	var/obj/item/device/radio/headset/headset_sec/right = new(H)
	H.l_ear = left
	H.r_ear = right
	var/list/listeners = right.send_hear(HAIL_FREQ, list(site.z))
	if(!(H in listeners) || (nearby in listeners) || H.radio_for_channel("Militarum") != right || H.radio_for_channel("Mechanicus"))
		errors += "private reception or ear selection"
	var/obj/item/card/id/card = new(H)
	right.vox_issued_id = weakref(card)
	if(left.upload_vox_access_from(right, list("Militarum")) || !right.unlock_vox_sharing(card) || !left.upload_vox_access_from(right, list("Militarum")))
		errors += "issued ID"
	var/obj/item/device/radio/headset/third = new(site)
	if(third.upload_vox_access_from(left, list("Militarum")))
		errors += "forwarded upload"
	left.default_frequency = radiochannels["Militarum"]
	left.reset_frequency()
	left.set_frequency(PUB_FREQ)
	var/datum/radio_frequency/keyed = left.secure_radio_connections["Militarum"]
	if(!keyed || !(left in keyed.devices[RADIO_CHAT]))
		errors += "retuned away from a key"
	left.reset_frequency()
	if(left.radio_connection != keyed)
		errors += "reset frequency"
	QDEL_NULL_LIST(left.encryption_keys)
	left.encryption_keys = list()
	left.recalculateChannels()
	if(!left.supports_channel("Militarum") || !left.supports_channel("Hailing"))
		errors += "lost uploaded channel"
	third.delegated_vox_channels = list("a", "b", "c", "d", "e", "f", "g", "h")
	if(third.upload_vox_access_from(right, list("Medicae")))
		errors += "upload limit"
	left.set_broadcasting(TRUE)
	if(!(left in GLOB.listening_objects))
		errors += "microphone did not wake"
	left.set_broadcasting(FALSE)
	if(left in GLOB.listening_objects)
		errors += "idle microphone"
	var/obj/item/device/voxcaster/pack = new(H)
	H.back = pack
	if(!pack.terminal.online())
		errors += "worn pack"
	var/obj/machinery/hologram/holopad/longrange/outgoing = new(site)
	var/obj/machinery/hologram/holopad/longrange/voxcaster/receiver = new(site)
	outgoing.targetpad = receiver
	outgoing.make_call(receiver, H)
	if(!receiver.incoming_connection || receiver.ring_until != world.time + 20 SECONDS || !(receiver.processing_flags & MACHINERY_PROCESS_SELF))
		errors += "ringing"
	if(receiver.valid_call())
		errors += "disconnected caller"
	receiver.Process()
	if(receiver.sourcepad || outgoing.targetpad || receiver.caller_id || receiver.incoming_connection || receiver.Process() != PROCESS_KILL)
		errors += "call cleanup"
	outgoing.targetpad = receiver
	outgoing.make_call(receiver, H)
	receiver.take_call(nearby)
	if(receiver.recipient != nearby || receiver.caller_id != H || receiver.incoming_connection || length(receiver.masters) || length(outgoing.masters))
		errors += "voice-only call"
	if(outgoing.icon_state != "bridge_vox1" || receiver.icon_state != "voxcaster1")
		errors += "connected indicators"
	outgoing.end_call()
	if(receiver.recipient || receiver.sourcepad || outgoing.targetpad || outgoing.icon_state != "bridge_vox0" || receiver.icon_state != "voxcaster0" || receiver.Process() != PROCESS_KILL)
		errors += "voice call cleanup"

	var/obj/machinery/hologram/holopad/longrange/voxcaster/pack/terminal = pack.terminal
	if(!H.put_in_active_hand(pack.phone) || !terminal.in_call_range(H))
		errors += "handset pickup"
	terminal.targetpad = receiver
	terminal.make_call(receiver, H)
	receiver.take_call(nearby)
	var/list/microphones = list()
	get_mobs_and_objs_in_view_fast(site, world.view, list(), microphones)
	if(!(terminal in microphones) || length(terminal.masters) || length(receiver.masters))
		errors += "outgoing pack microphone"
	receiver.end_call()
	if((terminal in GLOB.listening_objects) || terminal.targetpad)
		errors += "outgoing pack cleanup"
	outgoing.targetpad = terminal
	outgoing.make_call(terminal, nearby)
	if(terminal in GLOB.listening_objects)
		errors += "ringing pack microphone"
	terminal.take_call(H)
	if(!(terminal in GLOB.listening_objects) || length(terminal.masters) || length(outgoing.masters))
		errors += "incoming pack microphone"
	qdel(pack.phone)
	if(pack.phone || terminal.online() || (terminal in GLOB.listening_objects) || outgoing.targetpad || terminal.sourcepad || terminal.Process() != PROCESS_KILL)
		errors += "missing handset cleanup"
	H.back = null
	qdel(outgoing)
	qdel(receiver)
	H.l_ear = null
	H.r_ear = null
	qdel(pack)
	qdel(third)
	qdel(left)
	qdel(right)
	qdel(card)
	qdel(nearby)
	qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Voice calls connected.")
	return TRUE

/datum/unit_test/vox_mail
	name = "Vox - mail ownership, hardware and relay history"

/datum/unit_test/vox_mail/start_test()
	var/list/errors = list()
	var/datum/computer_file/data/email_account/A = new("vox_a@unit.test")
	var/datum/computer_file/data/email_account/B = new("vox_b@unit.test")
	var/datum/computer_file/data/email_message/message = new
	message.attachment = new /datum/computer_file/data/text
	message.stored_data = "Independent copies"
	var/filter = ntnet_global.intrusion_detection_enabled
	ntnet_global.intrusion_detection_enabled = FALSE
	A.send_mail(B.login, message)
	A.send_mail(A.login, message.clone())
	ntnet_global.intrusion_detection_enabled = filter
	if(length(B.inbox) != 1 || length(A.inbox) != 1 || length(A.outbox) != 2 || length(A.unread) != 1 || length(B.unread) != 1)
		errors += "inbox counts"
	else
		var/datum/computer_file/data/email_message/copy = B.inbox[1]
		if(copy == message || copy.attachment == message.attachment || copy.uid == message.uid || copy.stored_data != message.stored_data || A.inbox[1] == A.outbox[2])
			errors += "shared mail"
		qdel(message)
		if(QDELETED(copy))
			errors += "remote deletion"
	var/datum/ntnet_conversation/relay = new(1)
	relay.password = "closed"
	relay.add_message("Private", "Test")
	relay.password = null
	relay.add_message("Open", "Test")
	if(length(relay.open_messages) != 1 || length(relay.messages) != 2 || relay.open_messages[1] != relay.messages[2])
		errors += "private history"
	for(var/i = 1 to 55)
		relay.add_status_message("Entry [i]")
	if(length(relay.open_messages) != 50)
		errors += "history length"
	var/datum/ntnet_conversation/second = new(1)
	var/datum/computer_file/program/chatclient/chat = new
	relay.add_client(chat)
	second.add_client(chat)
	second.add_client(chat)
	if((chat in relay.clients) || relay.operator || chat.channel != second || length(second.clients) != 1)
		errors += "relay handoff"
	chat.leave_relay()
	if(second.operator || length(second.clients) || chat.channel)
		errors += "relay logout"
	qdel(chat)
	ntnet_global.chat_channels -= second
	qdel(second)
	ntnet_global.chat_channels -= relay
	qdel(relay)
	var/turf/site = get_safe_turf()
	if(GLOB.using_map.vox_group)
		var/mob/living/carbon/human/owner = new(site, SPECIES_HUMAN)
		var/obj/item/modular_computer/pda/slate = new(owner)
		var/obj/item/card/id/badge = new(owner)
		owner.wear_id = badge
		badge.associated_email_login = list("login" = A.login, "password" = A.password)
		var/datum/nano_module/email_client/mail = new(slate)
		mail.stored_login = A.login
		mail.stored_password = "obsolete"
		if(!mail.log_in(owner) || !mail.valid_mail_session(owner))
			errors += "current ID"
		mail.msg_body = "Unsent"
		var/datum/computer_file/program/email_client/app = new
		app.NM = mail
		app.event_networkfailure(FALSE)
		app.process_tick(1)
		if(mail.msg_body != "Unsent" || mail.current_account != A || length(A.outbox) != 2)
			errors += "draft reconnect"
		var/obj/item/card/id/other = new(slate.card_slot)
		slate.card_slot.stored_card = other
		slate.card_slot.set_damage_malfunction()
		slate.card_slot.malfunction_probability = 100
		if(slate_identity(owner, slate) != other)
			errors += "reader malfunction on passive check"
		slate.card_slot.set_damage_failure()
		if(slate_identity(owner, slate))
			errors += "fallback after reader failure"
		mail.check_owner()
		if(mail.current_account || mail.msg_body)
			errors += "draft ownership"
		app.NM = null
		qdel(app)
		qdel(mail)
		owner.wear_id = null
		qdel(badge)
		qdel(slate)
		qdel(owner)
	qdel(A)
	qdel(B)
	var/obj/item/stock_parts/computer/network_card/wired/card = new(site)
	card.set_damage_malfunction()
	card.malfunction_probability = 100
	if(!card.check_functionality(FALSE) || card.check_functionality(TRUE))
		errors += "passive hardware check"
	if(site && (site.z in GLOB.using_map.station_levels))
		var/enabled = ntnet_global.setting_communication
		ntnet_global.setting_communication = FALSE
		var/wired_signal = card.get_signal(NTNET_COMMUNICATION, TRUE)
		card.ethernet = FALSE
		var/wireless_signal = card.get_signal(NTNET_COMMUNICATION, TRUE)
		card.ethernet = TRUE
		ntnet_global.setting_communication = enabled
		if(!wired_signal || wireless_signal)
			errors += "wired and wireless service checks"
	card.set_damage_failure()
	if(card.get_signal_direct(TRUE))
		errors += "broken card"
	qdel(card)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Inboxes stayed separate.")
	return TRUE
