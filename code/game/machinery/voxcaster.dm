#define DAUNTLESS_VOX_ADDRESS "DAUNTLESS"

GLOBAL_LIST_EMPTY(vox_casters)

/obj/machinery/hologram/holopad/longrange
	var/list/address_book = list()
	var/next_call = 0

/obj/machinery/hologram/holopad/longrange/dauntless
	vox_address = DAUNTLESS_VOX_ADDRESS

/obj/machinery/hologram/holopad/longrange/Initialize()
	. = ..()
	while(!vox_address || GLOB.vox_casters[vox_address])
		vox_address = "VX-[rand(100000, 999999)]"
	GLOB.vox_casters[vox_address] = src
	if(vox_address != DAUNTLESS_VOX_ADDRESS)
		address_book[DAUNTLESS_VOX_ADDRESS] = "Dauntless bridge"

/obj/machinery/hologram/holopad/longrange/Destroy()
	if(GLOB.vox_casters[vox_address] == src)
		GLOB.vox_casters -= vox_address
	return ..()

/proc/recheck_vox_calls()
	for(var/address in GLOB.vox_casters)
		var/obj/machinery/hologram/holopad/longrange/receiver = GLOB.vox_casters[address]
		if(receiver?.sourcepad && !receiver.valid_call())
			receiver.end_call()

/obj/machinery/hologram/holopad/longrange/interface_interact(mob/user)
	if(!CanInteract(user, DefaultTopicState()))
		return FALSE
	ui_interact(user)
	return TRUE

/obj/machinery/hologram/holopad/longrange/CanUseTopic(mob/user)
	if(!iscarbon(user) || !online() || !in_call_range(user))
		return STATUS_CLOSE
	return ..()

/obj/machinery/hologram/holopad/longrange/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null, force_open = TRUE)
	var/list/contacts = list()
	for(var/address in address_book)
		contacts += list(list("address" = address, "label" = address_book[address], "permanent" = address == DAUNTLESS_VOX_ADDRESS))

	var/status = "Ready"
	var/remote = ""
	if(incoming_connection)
		status = "Incoming call"
	else if(sourcepad || targetpad)
		status = targetpad?.incoming_connection ? "Calling" : "Connected"
		remote = sourcepad ? sourcepad.vox_address : targetpad.vox_address
	var/list/data = list(
		"address" = vox_address,
		"contacts" = contacts,
		"status" = status,
		"remote" = remote,
		"generation" = call_generation,
		"incoming" = incoming_connection,
		"busy" = !!(sourcepad || targetpad)
	)
	ui = SSnano.try_update_ui(user, src, ui_key, ui, data, force_open)
	if(!ui)
		ui = new(user, src, ui_key, "voxcaster.tmpl", "Long-range Vox", 500, 455)
		ui.set_initial_data(data)
		ui.open()
		ui.set_auto_update(TRUE)

/obj/machinery/hologram/holopad/longrange/OnTopic(mob/user, href_list)
	if(!online() || !in_call_range(user) || !user.client || user.stat != CONSCIOUS)
		return TOPIC_NOACTION
	if((href_list["hangup"] || href_list["answer"]) && href_list["generation"] != "[call_generation]")
		return TOPIC_REFRESH
	if(href_list["hangup"] && (sourcepad || targetpad))
		end_call()
		return TOPIC_REFRESH
	if(href_list["answer"] && incoming_connection)
		if(!valid_call())
			end_call()
			to_chat(user, SPAN_WARNING("The caller is no longer available."))
		else
			take_call(user)
			address_book[sourcepad.vox_address] ||= "Incoming contact"
		return TOPIC_REFRESH
	if(href_list["add"])
		var/datum/console_prompt/add_prompt = new(src, user)
		var/entry = input(user, "Enter a vox address (VX-123456).", "Address library") as null|text
		if(!entry || !add_prompt.valid())
			return TOPIC_NOACTION
		entry = uppertext(trimtext(entry))
		if(entry == vox_address)
			to_chat(user, SPAN_WARNING("That is this caster's own address."))
		else if(!GLOB.vox_casters[entry])
			to_chat(user, SPAN_WARNING("No caster is registered at that address."))
		else if(address_book[entry])
			to_chat(user, SPAN_NOTICE("That address is already saved."))
		else
			address_book[entry] = "New contact"
		return TOPIC_REFRESH

	var/address = href_list["address"]
	if(!istext(address) || !address_book[address])
		return TOPIC_NOACTION
	if(href_list["call"])
		var/obj/machinery/hologram/holopad/longrange/destination = GLOB.vox_casters[address]
		if(QDELETED(destination) || destination == src || !destination.online() || !GLOB.using_map.caster_link(get_z(src), get_z(destination)))
			to_chat(user, SPAN_WARNING("The remote caster is offline."))
		else if(sourcepad || targetpad || destination.sourcepad || destination.targetpad)
			to_chat(user, SPAN_WARNING("The line is busy."))
		else if(world.time < next_call)
			to_chat(user, SPAN_NOTICE("Wait a moment before calling again."))
		else
			next_call = world.time + 10 SECONDS
			targetpad = destination
			make_call(targetpad, user)
		return TOPIC_REFRESH
	if(address == DAUNTLESS_VOX_ADDRESS)
		return TOPIC_NOACTION
	if(href_list["label"])
		var/old_label = address_book[address]
		var/datum/console_prompt/rename_prompt = new(src, user)
		var/label = input(user, "Name this address in the local library.", address, address_book[address]) as null|text
		if(label && rename_prompt.valid() && address_book[address] == old_label)
			label = sanitizeSafe(label, 28)
			if(label)
				address_book[address] = label
	else if(href_list["forget"])
		address_book -= address
	return TOPIC_REFRESH

#undef DAUNTLESS_VOX_ADDRESS

/obj/item/device/voxcaster
	name = "vox caster backpack"
	desc = "A long-range vox set on a pack frame. The handset clips to the shoulder strap."
	icon = 'icons/obj/radio.dmi'
	icon_state = "voxcaster"
	item_state = "voxcaster"
	slot_flags = SLOT_BACK
	w_class = ITEM_SIZE_LARGE
	var/obj/machinery/hologram/holopad/longrange/voxcaster/pack/terminal
	var/obj/item/device/vox_phone/phone

/obj/item/device/voxcaster/Initialize()
	. = ..()
	terminal = new(src)
	phone = new(src)
	phone.pack = src

/obj/item/device/voxcaster/Destroy()
	QDEL_NULL(phone)
	QDEL_NULL(terminal)
	return ..()

/obj/item/device/voxcaster/examine(mob/user)
	. = ..()
	if(terminal)
		to_chat(user, SPAN_NOTICE("Vox address: [terminal.vox_address]"))
		to_chat(user, SPAN_NOTICE("With the pack on your back, right-click it and select Remove Phone. Stand still during the call."))

/obj/item/device/voxcaster/verb/remove_phone()
	set name = "Remove Phone"
	set category = "Actions"
	set src in usr
	var/mob/living/carbon/user = usr
	if(!istype(user) || user.incapacitated() || user.restrained())
		return
	if(user.back != src)
		to_chat(user, SPAN_WARNING("Wear the vox caster on your back first."))
		return
	if(!phone || phone.loc != src)
		to_chat(user, SPAN_NOTICE("The phone is already out."))
		return
	if(!user.put_in_active_hand(phone) && !user.put_in_inactive_hand(phone))
		to_chat(user, SPAN_WARNING("You need a free hand for the phone."))

/obj/item/device/voxcaster/dropped(mob/user)
	. = ..()
	if(!terminal)
		return
	if(phone && user.IsHolding(phone))
		user.drop_from_inventory(phone, src)
	if(terminal.sourcepad || terminal.targetpad)
		terminal.end_call()

/obj/item/device/vox_phone
	name = "vox phone"
	desc = "A red handset on a retractable lead."
	icon = 'icons/obj/machines/radio.dmi'
	icon_state = "red_phone"
	item_state = "radio"
	anchored = TRUE
	w_class = ITEM_SIZE_NORMAL
	var/obj/item/device/voxcaster/pack

/obj/item/device/vox_phone/examine(mob/user, distance)
	. = ..()
	to_chat(user, SPAN_NOTICE("Press Z or click the handset in your active hand to open the address library. Drop it to return it to the pack."))

/obj/item/device/vox_phone/attack_self(mob/living/user)
	if(pack?.terminal)
		pack.terminal.interface_interact(user)

/obj/item/device/vox_phone/attack_hand(mob/user)
	if(user.IsHolding(src))
		attack_self(user)
		return TRUE
	return ..()

/obj/item/device/vox_phone/use_tool(obj/item/tool, mob/user, list/click_params)
	if(user.IsHolding(src))
		attack_self(user)
		return TRUE
	return ..()

/obj/item/device/vox_phone/dropped(mob/user)
	. = ..()
	if(pack?.terminal)
		if(pack.terminal.sourcepad || pack.terminal.targetpad)
			pack.terminal.end_call()
		if(loc != pack)
			forceMove(pack)

/obj/item/device/vox_phone/Destroy()
	if(pack && pack.phone == src)
		pack.phone = null
		if(pack.terminal?.sourcepad || pack.terminal?.targetpad)
			pack.terminal.end_call()
	pack = null
	return ..()

/obj/machinery/hologram/holopad/longrange/voxcaster/pack
	name = "vox caster backpack"
	anchored = TRUE

/obj/machinery/hologram/holopad/longrange/voxcaster/pack/online()
	var/obj/item/device/voxcaster/pack = loc
	if(!istype(pack) || pack.terminal != src || QDELETED(pack.phone) || pack.phone.pack != pack)
		return FALSE
	var/mob/living/carbon/wearer = pack.loc
	return istype(wearer) && wearer.back == pack && isturf(wearer.loc) && operable() && (pack.phone.loc == pack || wearer.IsHolding(pack.phone))

/obj/machinery/hologram/holopad/longrange/voxcaster/pack/in_call_range(mob/living/user, answering = FALSE)
	var/obj/item/device/voxcaster/pack = loc
	return !QDELETED(user) && istype(pack) && user.back == pack && isturf(user.loc) && pack.phone && user.IsHolding(pack.phone)

/obj/machinery/hologram/holopad/longrange/voxcaster/pack/CanUseTopic(mob/user)
	if(!online() || !in_call_range(user) || user.restrained())
		return STATUS_CLOSE
	return user.shared_nano_interaction()

/obj/machinery/hologram/holopad/proc/set_vox_connected(connected)
	icon_state = "[base_icon][connected ? 1 : 0]"

// Worn terminals are inside the pack, outside the ordinary speech search.
/obj/machinery/hologram/holopad/longrange/voxcaster/pack/set_vox_connected(connected)
	..()
	if(connected)
		GLOB.listening_objects |= src
	else
		GLOB.listening_objects -= src
