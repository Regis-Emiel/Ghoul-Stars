// The reader owns the audit, so quitting the editor doesn't discard it.
/datum/id_audit
	var/list/changes = list()
	var/list/previous
	var/owner
	var/assignment
	var/rank
	var/account
	var/login
	var/cipher
	var/subject

/datum/id_audit/New(obj/item/card/id/card)
	snapshot(card)
	subject = "[owner] ([assignment])"

/datum/id_audit/proc/snapshot(obj/item/card/id/card)
	previous = card.access?.Copy() || list()
	owner = card.registered_name
	assignment = card.assignment
	rank = card.rank
	account = card.associated_account_number
	login = card.associated_email_login["login"]
	cipher = md5("[card.associated_email_login["password"]]")

/datum/id_audit/proc/capture(obj/item/card/id/card, mob/user, authority)
	var/list/delta = list()
	for(var/id in (card.access - previous))
		delta += "Granted [get_access_desc(id) || id]"
	for(var/id in (previous - card.access))
		delta += "Revoked [get_access_desc(id) || id]"
	if(owner != card.registered_name)
		delta += "Name [owner] to [card.registered_name]"
	if(assignment != card.assignment || rank != card.rank)
		delta += "Position [assignment] ([rank]) to [card.assignment] ([card.rank])"
	if(account != card.associated_account_number)
		delta += "Account link changed"
	if(login != card.associated_email_login["login"])
		delta += "Correspondence address changed"
	if(cipher != md5("[card.associated_email_login["password"]]"))
		delta += "Correspondence cipher changed"
	if(!length(delta))
		return
	var/entry = "[stationtime2text()] [user?.real_name || "Unknown operator"] via [authority] - [jointext(delta, ", ")]"
	changes += entry
	log_game("ID registry: [subject], [key_name(user)] - [entry]")
	snapshot(card)

/datum/id_audit/proc/dispatch(atom/device, mob/user)
	if(!length(changes))
		return
	var/title = "ID amendments ([stationtime2text()])"
	var/list/lines = list("Card: [subject]", "Terminal: [device] in [get_area(device)]") + changes
	for(var/i = 1 to length(lines))
		lines[i] = replacetext(html_encode(lines[i]), "\[", "&#91;")
	var/report = jointext(lines, "<br>")
	var/datum/extension/interactive/ntos/os = get_extension(device, /datum/extension/interactive/ntos)
	if(os?.has_component(PART_PRINTER))
		print_receipt(os, report, title, user)
	send_to_bridge(report, title)
	ntnet_global?.send_ship_notice(title, jointext(lines, "\[br\]"))

/datum/id_audit/proc/print_receipt(datum/extension/interactive/ntos/os, report, title, mob/user)
	set waitfor = FALSE
	if(os.print_paper(report, title))
		return
	sleep(1 SECOND)
	if(!QDELETED(os) && !os.print_paper(report, title))
		to_chat(user, SPAN_WARNING("Local audit printer unavailable. The amendment is still on record."))

/datum/id_audit/proc/send_to_bridge(report, title)
	set waitfor = FALSE
	for(var/attempt = 1 to 12)
		for(var/obj/machinery/photocopier/faxmachine/fax in GLOB.allfaxes)
			if(fax.id_audit_destination && fax.can_receive_fax())
				var/obj/item/paper/copy = new(null, report, title)
				fax.recievefax(copy, "ID Registry")
				QDEL_IN(copy, 5 SECONDS)
				return
		sleep(10 SECONDS)
	log_game("ID registry: Bridge fax unavailable for [title].")

/obj/item/stock_parts/computer/card_slot/proc/finish_audit(mob/user)
	if(!audit)
		return
	var/datum/id_audit/session = audit
	audit = null
	session.capture(stored_card, null, "card reader")
	session.dispatch(loc, user)

/obj/item/modular_computer/pda
	var/grant_phrase
	var/grant_issuer
	var/list/grant_access

/datum/job/proc/issue_voice_authority(mob/living/carbon/human/H, list/previous_gear)
	// Only the slate supplied by this outfit may carry the grant.
	var/obj/item/modular_computer/pda/slate = locate() in (H.GetAllContents() - previous_gear)
	if(!slate)
		slate = new(H)
		H.equip_to_slot_or_store_or_drop(slate, slot_in_backpack)
	if(!slate.nano_printer)
		slate.nano_printer = new(slate)
		slate.nano_printer.stored_paper = 1
	slate.grant_issuer = "[H.real_name], [title]"
	slate.grant_access = get_access() - access_inquisition
	slate.grant_phrase = "[pick("crown", "thorn", "iron", "ivory", "gilded", "silver")] [pick("aquila", "throne", "chalice", "reliquary", "lantern", "pilgrim")] [rand(100000, 999999)]"
	GLOB.listening_objects |= slate
	var/instructions = "Your data-slate's private passphrase is <b>[slate.grant_phrase]</b>. Hold the slate and the recipient's ID in opposite hands and speak the phrase to choose access rights. The slate can grant access once. Anyone who overhears you and obtains the slate can use it."
	H.StoreMemory(instructions, /singleton/memory_options/system)
	to_chat(H, SPAN_NOTICE(instructions))

/obj/item/modular_computer/pda/Destroy()
	GLOB.listening_objects -= src
	return ..()

/obj/item/modular_computer/pda/proc/grant_target(mob/living/speaker)
	if(!grant_phrase || QDELETED(speaker) || speaker.incapacitated() || loc != speaker)
		return
	var/obj/item/card/id/card
	if(speaker.get_active_hand() == src)
		card = speaker.get_inactive_hand()
	else if(speaker.get_inactive_hand() == src)
		card = speaker.get_active_hand()
	if(istype(card) && !istype(card, /obj/item/card/id/key) && card.loc == speaker && islist(card.access))
		return card

/obj/item/modular_computer/pda/hear_talk(mob/living/speaker, msg, verb, datum/language/speaking)
	. = ..()
	if(!grant_phrase || loc != speaker || !istype(speaker))
		return
	msg = lowertext(trimtext(msg))
	if(msg != grant_phrase && msg != "[grant_phrase].")
		return
	var/obj/item/card/id/card = grant_target(speaker)
	if(!card)
		to_chat(speaker, SPAN_WARNING("Hold the slate in one hand and an identification card in the other."))
		return
	var/list/options = list()
	for(var/id in (grant_access - card.access))
		options[get_access_desc(id) || id] = id
	if(!length(options))
		to_chat(speaker, SPAN_NOTICE("The card already carries all available access."))
		return
	var/list/selected = list()
	while(TRUE)
		var/list/menu = list()
		for(var/label in options)
			menu["[selected[label] ? "(+) " : ""][label]"] = label
		if(length(selected))
			menu += "Grant selected access"
		var/choice = input(speaker, "Recipient: [card.registered_name]. Toggle permissions, then confirm once.", "Authority of [grant_issuer]") as null|anything in menu
		if(!choice || QDELETED(src) || QDELETED(card) || grant_target(speaker) != card)
			return
		if(choice == "Grant selected access")
			break
		var/label = menu[choice]
		if(selected[label])
			selected -= label
		else if(options[label])
			selected[label] = options[label]
	var/list/rights = list()
	for(var/label in selected)
		rights |= selected[label]
	rights &= grant_access
	rights -= card.access
	if(!length(rights))
		return
	var/datum/id_audit/session = new(card)
	grant_phrase = null
	grant_access = null
	GLOB.listening_objects -= src
	card.access |= rights
	session.capture(card, speaker, "data-slate of [grant_issuer]")
	session.dispatch(src, speaker)
	to_chat(speaker, SPAN_NOTICE("Access granted to [card.registered_name]. The slate's authority is spent."))
