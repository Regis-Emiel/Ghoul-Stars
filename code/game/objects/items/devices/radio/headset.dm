/obj/item/device/radio/headset
	name = "vox headset"
	desc = "A modular vox set worn over the ears. A covered socket takes encryption keys."
	icon = 'icons/obj/headsets.dmi'
	var/radio_desc = ""
	icon_state = "headset"
	item_state = "headset"
	matter = list(MATERIAL_ALUMINIUM = 75)
	subspace_transmission = TRUE
	canhear_range = 0 // can't hear headsets from very far away
	on = TRUE
	slot_flags = SLOT_EARS
	cell = null
	power_usage = 0
	var/translate_binary = FALSE
	var/list/encryption_keys = list()
	var/max_keys = 2
	var/weakref/vox_issued_id
	var/vox_sharing_unlocked = FALSE
	var/list/delegated_vox_channels
	var/delegated_vox_syndie = FALSE
	var/const/max_delegated_vox_channels = 8

	//left for backward compatability
	var/ks1type = /obj/item/device/encryptionkey
	var/ks2type = null

/obj/item/device/radio/headset/Initialize()
	. = ..()
	internal_channels.Cut()
	for(var/i = 1 to length(encryption_keys))
		var/T = encryption_keys[i]
		if(ispath(T))
			encryption_keys[i] = new T(src)
	if(ks1type)
		encryption_keys += new ks1type(src)
	if(ks2type)
		encryption_keys += new ks2type(src)
	recalculateChannels(1)

/obj/item/device/radio/headset/Destroy()
	QDEL_NULL_LIST(encryption_keys)
	return ..()

/obj/item/device/radio/headset/list_channels(mob/user)
	return list_secure_channels()

/obj/item/device/radio/headset/examine(mob/user, distance)
	. = ..()
	if(distance > 1)
		return

	if(radio_desc)
		to_chat(user, "The following channels are available:")
		to_chat(user, radio_desc)
	if(vox_issued_id && !vox_sharing_unlocked)
		to_chat(user, "Tap this headset with its issued ID to unlock channel sharing.")
	else
		to_chat(user, "Tap another headset with this one to choose which channels to share.")

/obj/item/device/radio/headset/handle_message_mode(mob/living/M as mob, message, channel)
	if (channel == "special")
		if (translate_binary)
			var/datum/language/binary = all_languages[LANGUAGE_ROBOT_GLOBAL]
			binary.broadcast(M, message)
		return null

	return ..()

/obj/item/device/radio/headset/proc/wearer()
	var/mob/living/carbon/human/H = loc
	if(istype(H) && (H.l_ear == src || H.r_ear == src))
		return H

/obj/item/device/radio/headset/send_hear(freq, level)
	if(canhear_range)
		return ..()
	var/mob/H = wearer()
	return H && receive_range(freq, level) >= 0 ? list(H) : list()

/obj/item/device/radio/headset/supports_channel(channel)
	if(channel == "special")
		return translate_binary && on && wires && !wires.IsIndexCut(WIRE_TRANSMIT)
	return ..()

/obj/item/device/radio/headset/receive_range(freq, level, aiOverride = 0)
	if (aiOverride)
		return ..(freq, level)
	if(wearer())
		return ..(freq, level)
	return -1

/obj/item/device/radio/headset/map_preset
	var/preset_name
	var/encryption_key = /obj/item/device/encryptionkey
	var/use_common = FALSE

/obj/item/device/radio/headset/map_preset/Initialize()
	if (preset_name)
		var/name_lower = lowertext(preset_name)
		name = "[name_lower] vox headset"
		ks1type = encryption_key
		default_frequency = assign_away_freq(preset_name) || HAIL_FREQ
		if (use_common)
			frequency = PUB_FREQ
		else
			frequency = default_frequency
	. = ..()

/obj/item/device/radio/headset/syndicate
	origin_tech = list(TECH_ESOTERIC = 3)
	syndie = 1
	ks1type = /obj/item/device/encryptionkey/syndicate

/obj/item/device/radio/headset/syndicate/alt
	icon_state = "syndie_headset"
	item_state = "syndie_headset"

/obj/item/device/radio/headset/syndicate/Initialize()
	. = ..()
	set_frequency(SYND_FREQ)

/obj/item/device/radio/headset/raider
	origin_tech = list(TECH_ESOTERIC = 2)
	syndie = 1
	ks1type = /obj/item/device/encryptionkey/raider

/obj/item/device/radio/headset/raider/Initialize()
	. = ..()
	set_frequency(RAID_FREQ)

/obj/item/device/radio/headset/vox_raider
	ks1type = /obj/item/device/encryptionkey/vox_raider

/obj/item/device/radio/headset/vox_raider/Initialize()
	. = ..()
	set_frequency(V_RAID_FREQ)

/obj/item/device/radio/headset/binary
	origin_tech = list(TECH_ESOTERIC = 3)
	ks1type = /obj/item/device/encryptionkey/binary

/obj/item/device/radio/headset/headset_sec
	name = "Militarum vox headset"
	desc = "A field vox set built to fit under a Guard helmet."
	icon_state = "sec_headset"
	item_state = "headset"
	ks1type = /obj/item/device/encryptionkey/headset_sec

/obj/item/device/radio/headset/headset_sec/alt
	name = "Militarum bowman headset"
	icon_state = "sec_headset_alt"
	item_state = "sec_headset_alt"

/obj/item/device/radio/headset/headset_mechanicus
	name = "engineering vox headset"
	desc = "A vox set with thick ear cushions for use in the engine rooms."
	icon_state = "eng_headset"
	item_state = "headset"
	ks1type = /obj/item/device/encryptionkey/headset_eng

/obj/item/device/radio/headset/headset_mechanicus/alt
	name = "engineering bowman headset"
	icon_state = "eng_headset_alt"
	item_state = "eng_headset_alt"

/obj/item/device/radio/headset/headset_mechanicus/bondsman
	name = "Bondsman's bowman headset"
	icon_state = "eng_headset_alt"
	item_state = "eng_headset_alt"
	ks1type = /obj/item/device/encryptionkey/headset_eng_bond

/obj/item/device/radio/headset/headset_mechanicus/smith
	name = "Data Smith's bowman headset"
	icon_state = "eng_headset_alt"
	item_state = "eng_headset_alt"
	ks1type = /obj/item/device/encryptionkey/headset_eng_smith


/obj/item/device/radio/headset/headset_rob
	name = "robotics vox headset"
	desc = "A workshop vox set with a short microphone that sits close to the cheek."
	icon_state = "rob_headset"
	item_state = "headset"
	ks1type = /obj/item/device/encryptionkey/headset_rob

/obj/item/device/radio/headset/headset_med
	name = "medical vox headset"
	desc = "A lightweight vox headset issued to the infirmary."
	icon_state = "med_headset"
	item_state = "headset"
	ks1type = /obj/item/device/encryptionkey/headset_med

/obj/item/device/radio/headset/headset_med/alt
	name = "medical bowman headset"
	icon_state = "med_headset_alt"
	item_state = "med_headset_alt"

/obj/item/device/radio/headset/headset_sci
	name = "science vox headset"
	desc = "A laboratory vox set with a washable cover over the microphone."
	icon_state = "com_headset"
	item_state = "headset"
	ks1type = /obj/item/device/encryptionkey/headset_sci

/obj/item/device/radio/headset/headset_medsci
	name = "Biologis research headset"
	desc = "A laboratory headset fitted for the work of the Magos Biologis."
	icon_state = "med_headset"
	item_state = "headset"
	ks1type = /obj/item/device/encryptionkey/headset_medsci

/obj/item/device/radio/headset/headset_com
	name = "command vox headset"
	desc = "A shipboard vox headset fitted with a command key."
	icon_state = "com_headset"
	item_state = "headset"
	ks1type = /obj/item/device/encryptionkey/headset_com

/obj/item/device/radio/headset/headset_com/alt
	name = "command bowman headset"
	desc = "A close-fitting command vox set with a narrow headband."
	icon_state = "com_headset_alt"
	item_state = "com_headset_alt"
	ks1type = /obj/item/device/encryptionkey/headset_com
	max_keys = 3

/obj/item/device/radio/headset/merchant
	name = "merchant headset"
	desc = "A merchant's vox set tuned for hailing passing ships."
	frequency = HAIL_FREQ
	ks1type = /obj/item/device/encryptionkey/merchant

/obj/item/device/radio/headset/heads/captain
	name = "Rogue Trader's vox headset"
	desc = "A command vox set bearing the personal seal of the Rogue Trader."
	icon_state = "com_headset"
	item_state = "headset"
	ks1type = /obj/item/device/encryptionkey/heads/captain

/obj/item/device/radio/headset/heads/captain/alt
	name = "Rogue Trader's bowman headset"
	icon_state = "com_headset_alt"
	item_state = "com_headset_alt"
	max_keys = 3

/obj/item/device/radio/headset/heads/ai_integrated //No need to care about icons, it should be hidden inside the AI anyway.
	name = "integrated machine vox"
	desc = "A vox transceiver fitted directly to a machine intelligence."
	icon = 'icons/obj/robot_component.dmi'
	icon_state = "radio"
	item_state = "headset"
	ks1type = /obj/item/device/encryptionkey/heads/ai_integrated
	var/myAi = null    // Atlantis: Reference back to the AI which has this radio.
	var/disabledAi = 0 // Atlantis: Used to manually disable AI's integrated radio via inteliCard menu.

/obj/item/device/radio/headset/heads/ai_integrated/Destroy()
	myAi = null
	. = ..()

/obj/item/device/radio/headset/heads/ai_integrated/receive_range(freq, level)
	if (disabledAi)
		return -1 //Transciever Disabled.
	return ..(freq, level, 1)

/obj/item/device/radio/headset/heads/rd
	name = "senior researcher's vox headset"
	desc = "A laboratory vox set with an officer's key fitted."
	icon_state = "com_headset"
	item_state = "headset"
	ks1type = /obj/item/device/encryptionkey/heads/rd

/obj/item/device/radio/headset/heads/hos
	name = "guard command vox headset"
	desc = "A command vox set for co-ordinating patrols and armed escorts."
	icon_state = "com_headset"
	item_state = "headset"
	ks1type = /obj/item/device/encryptionkey/heads/hos

/obj/item/device/radio/headset/heads/ce
	name = "Magos Explorator's vox headset"
	desc = "A vox set with couplings for the cranial augmetics of a Magos Explorator."
	icon_state = "com_headset"
	item_state = "headset"
	ks1type = /obj/item/device/encryptionkey/heads/ce

/obj/item/device/radio/headset/heads/ce/alt
	name = "Magos Explorator's bowman headset"
	icon_state = "com_headset_alt"
	item_state = "com_headset_alt"

/obj/item/device/radio/headset/heads/cmo
	name = "Magos Biologis' vox headset"
	desc = "A command vox set bearing the seal of the Magos Biologis."
	icon_state = "com_headset"
	item_state = "headset"
	ks1type = /obj/item/device/encryptionkey/heads/cmo

/obj/item/device/radio/headset/heads/cmo/alt
	name = "Magos Biologis' bowman headset"
	icon_state = "com_headset_alt"
	item_state = "com_headset_alt"

/obj/item/device/radio/headset/heads/hop
	name = "Seneschal's vox headset"
	desc = "A household command headset. The clasp bears the Seneschal's seal."
	icon_state = "com_headset"
	item_state = "headset"
	ks1type = /obj/item/device/encryptionkey/heads/hop

/obj/item/device/radio/headset/headset_service
	name = "service vox headset"
	desc = "A shipboard vox set issued to the service hands."
	icon_state = "srv_headset"
	item_state = "headset"
	ks1type = /obj/item/device/encryptionkey/headset_service

/obj/item/device/radio/headset/foundation
	name = "scholastic vox headset"
	desc = "A vox headset with a discreet earpiece and a collar microphone."
	icon_state = "com_headset"
	item_state = "headset"
	ks1type = /obj/item/device/encryptionkey/ert

/obj/item/device/radio/headset/ia
	name = "inspector's vox headset"
	desc = "A discreet vox set with a long lead that tucks inside the collar."
	icon_state = "com_headset"
	item_state = "headset"
	ks1type = /obj/item/device/encryptionkey/heads/hos

/obj/item/device/radio/headset/headset_mining
	name = "mining vox headset"
	desc = "A miner's vox headset. Fine rock dust is ground into the seams of the ear cups."
	icon_state = "mine_headset"
	item_state = "headset"
	ks1type = /obj/item/device/encryptionkey/headset_mining

/obj/item/device/radio/headset/headset_mining/alt
	name = "mining bowman vox headset"
	icon_state = "mine_headset_alt"
	item_state = "mine_headset_alt"
	max_keys = 3

/obj/item/device/radio/headset/headset_cargo
	name = "supply vox headset"
	desc = "A headset used by the box-pushers."
	icon_state = "cargo_headset"
	item_state = "headset"
	ks1type = /obj/item/device/encryptionkey/headset_cargo

/obj/item/device/radio/headset/headset_cargo/alt
	name = "supply bowman headset"
	icon_state = "cargo_headset_alt"
	item_state = "cargo_headset_alt"
	max_keys = 3

/obj/item/device/radio/headset/entertainment
	name = "actor's vox headset"
	desc = "specially made to make you sound less cheesy."
	icon_state = "com_headset"
	item_state = "headset"
	ks1type = /obj/item/device/encryptionkey/entertainment

/obj/item/device/radio/headset/specops
	name = "special operations vox headset"
	desc = "The headset of the spooks."
	icon_state = "cent_headset"
	item_state = "headset"
	ks1type = /obj/item/device/encryptionkey/specops


/obj/item/device/radio/headset/use_tool(obj/item/tool, mob/user, list/click_params)
	if(istype(tool, /obj/item/device/radio/headset))
		var/obj/item/device/radio/headset/donor = tool
		select_vox_upload(donor, user)
		return TRUE
	if(vox_issued_id && !vox_sharing_unlocked)
		var/obj/item/card/id/id = tool.GetIdCard()
		if(id)
			if(unlock_vox_sharing(id))
				to_chat(user, SPAN_NOTICE("You unlock channel sharing on [src]."))
			else
				USE_FEEDBACK_FAILURE("This headset requires the ID it was issued with.")
			return TRUE

	// Encryption Key - Install key
	if (istype(tool, /obj/item/device/encryptionkey))
		if (length(encryption_keys) >= max_keys)
			USE_FEEDBACK_FAILURE("\The [src] can't hold any more encryption keys.")
			return TRUE
		if (!user.unEquip(tool, src))
			FEEDBACK_UNEQUIP_FAILURE(user, tool)
			return TRUE
		encryption_keys += tool
		recalculateChannels(TRUE)
		user.visible_message(
			SPAN_NOTICE("\The [user] inserts \a [tool] into \a [src]."),
			SPAN_NOTICE("You insert \the [tool] into \the [src]."),
			range = 2
		)
		return TRUE

	// Screwdriver - Remove encryption keys
	if (isScrewdriver(tool))
		if (!length(encryption_keys))
			USE_FEEDBACK_FAILURE("\The [src] has no encryption keys to remove.")
			return TRUE
		for (var/obj/key as anything in encryption_keys)
			key.dropInto(get_turf(user))
		encryption_keys.Cut()
		recalculateChannels(TRUE)
		user.visible_message(
			SPAN_NOTICE("\The [user] pops \a [src]'s encryption keys out with \a [tool]."),
			SPAN_NOTICE("You pop \the [src]'s encryption keys out with \the [tool]."),
			range = 2
		)
		return TRUE

	return ..()

/obj/item/device/radio/headset/proc/unlock_vox_sharing(obj/item/card/id/id)
	if(!id || !vox_issued_id || vox_issued_id.resolve() != id)
		return FALSE
	vox_sharing_unlocked = TRUE
	return TRUE

/obj/item/device/radio/headset/proc/shareable_vox_channels(obj/item/device/radio/headset/recipient)
	var/list/available = list()
	if(recipient == src || (vox_issued_id && !vox_sharing_unlocked))
		return available

	var/list/keyed_channels = list()
	var/has_antagonist_key = FALSE
	for(var/obj/item/device/encryptionkey/key in encryption_keys)
		keyed_channels |= key.channels
		if(key.syndie)
			has_antagonist_key = TRUE
	for(var/channel in keyed_channels)
		var/channel_frequency = radiochannels[channel]
		if(!isnum(channel_frequency) || channel_frequency < RADIO_LOW_FREQ || channel_frequency > RADIO_HIGH_FREQ || (channel in recipient.channels))
			continue
		if((channel_frequency in ANTAG_FREQS) && !has_antagonist_key)
			continue
		available += channel
	return available

/obj/item/device/radio/headset/proc/select_vox_upload(obj/item/device/radio/headset/donor, mob/user)
	if(!user.client || donor == src || user.get_active_hand() != donor)
		return
	if(donor.vox_issued_id && !donor.vox_sharing_unlocked)
		to_chat(user, SPAN_WARNING("Tap [donor] with its issued ID to unlock channel sharing first."))
		return
	var/free_slots = max_delegated_vox_channels - length(delegated_vox_channels)
	if(free_slots <= 0)
		to_chat(user, SPAN_WARNING("[src] already has the maximum of [max_delegated_vox_channels] uploaded channels."))
		return
	var/list/available = donor.shareable_vox_channels(src)
	if(!length(available))
		to_chat(user, SPAN_NOTICE("There are no new channels to upload."))
		return

	var/list/selected = list()
	var/client/operator = user.client
	var/datum/mind/operator_mind = user.mind
	var/atom/recipient_location = loc
	while(TRUE)
		var/list/options = length(selected) < free_slots ? available - selected : list()
		if(length(selected))
			options.Insert(1, "Upload selected channels")
		var/selection = input(user, "Choose up to [free_slots] channels to upload to [src]. Selected: [length(selected) ? english_list(selected) : "None"].", "Share Vox Channels") as null|anything in options
		if(!(selection in options) || QDELETED(src) || QDELETED(donor) || QDELETED(user) || !operator || user.client != operator || user.mind != operator_mind || user.incapacitated() || user.restrained() || user.get_active_hand() != donor || loc != recipient_location || !Adjacent(user))
			return
		if(selection == "Upload selected channels")
			break
		selected += selection

	if(upload_vox_access_from(donor, selected))
		to_chat(user, SPAN_NOTICE("You upload [english_list(selected)] from [donor] to [src]."))
	else
		to_chat(user, SPAN_WARNING("The upload no longer fits or the selected channels are no longer available."))

/obj/item/device/radio/headset/proc/upload_vox_access_from(obj/item/device/radio/headset/donor, list/selected)
	if(QDELETED(src) || QDELETED(donor) || !length(selected) || length(delegated_vox_channels) + length(selected) > max_delegated_vox_channels)
		return FALSE
	var/list/available = donor.shareable_vox_channels(src)
	var/list/requested = list()
	for(var/channel in selected)
		if(!(channel in available) || (channel in requested))
			return FALSE
		requested += channel

	if(!delegated_vox_channels)
		delegated_vox_channels = list()
	for(var/channel in requested)
		delegated_vox_channels[channel] = FREQ_LISTENING
		if(radiochannels[channel] in ANTAG_FREQS)
			delegated_vox_syndie = TRUE
	recalculateChannels(TRUE)
	return TRUE

/mob/living/carbon/human/proc/bind_issued_vox_headsets()
	var/obj/item/card/id/id = wear_id?.GetIdCard()
	if(!id)
		return
	for(var/obj/item/device/radio/headset/headset in list(l_ear, r_ear))
		if(!headset.vox_issued_id)
			headset.vox_issued_id = weakref(id)

/obj/item/device/radio/headset/MouseDrop(obj/over_object)
	var/mob/M = usr
	if((!istype(over_object, /obj/screen)) && (src in M) && CanUseTopic(M))
		return attack_self(M)
	return

/obj/item/device/radio/headset/recalculateChannels(setDescription = 0)
	var/list/previous_channels = channels
	src.channels = list()
	src.translate_binary = 0
	src.syndie = 0
	for(var/obj/ekey in encryption_keys)
		import_key_data(ekey)
	for(var/channel in delegated_vox_channels)
		if(!(channel in channels))
			channels[channel] = delegated_vox_channels[channel]
	if(delegated_vox_syndie)
		syndie = TRUE
	if(!("Hailing" in channels))
		channels["Hailing"] = FREQ_LISTENING
	for(var/ch_name in channels)
		if(ch_name in previous_channels)
			channels[ch_name] = (channels[ch_name] & ~FREQ_LISTENING) | (previous_channels[ch_name] & FREQ_LISTENING)
	sync_radio_channels()

	if(setDescription)
		setupRadioDescription()

/obj/item/device/radio/headset/proc/import_key_data(obj/item/device/encryptionkey/key)
	if(!key)
		return
	for(var/ch_name in key.channels)
		if(ch_name in src.channels)
			continue
		src.channels[ch_name] = key.channels[ch_name]
	if(key.translate_binary)
		src.translate_binary = 1
	if(key.syndie)
		src.syndie = 1

/obj/item/device/radio/headset/proc/setupRadioDescription()
	var/radio_text = ""
	for(var/i = 1 to length(channels))
		var/channel = channels[i]
		var/key = get_radio_key_from_channel(channel)
		radio_text += "[key] - [channel]"
		if(i != length(channels))
			radio_text += ", "

	radio_desc = radio_text
