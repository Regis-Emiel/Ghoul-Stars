
/obj/item/device/encryptionkey
	name = "standard encryption key"
	desc = "An encryption key for a radio headset. Contains cypherkeys."
	icon = 'icons/obj/cypherkeys.dmi'
	icon_state = "cypherkey"
	item_state = ""
	w_class = ITEM_SIZE_TINY
	slot_flags = SLOT_EARS
	var/translate_binary = 0
	var/translate_hive = 0
	var/syndie = 0
	var/list/channels = list()

/obj/item/device/encryptionkey/examine(mob/user, distance)
	. = ..()
	var/mob/living/examiner = user
	if(istype(examiner) && examiner.HasTrait(/singleton/trait/general/vox_key_duplication))
		to_chat(examiner, SPAN_NOTICE("Use a sheet of steel on this key to make a copy."))

/obj/item/device/encryptionkey/use_tool(obj/item/tool, mob/user, list/click_params)
	var/obj/item/stack/material/steel/sheets = tool
	var/mob/living/operator = user
	if(!istype(sheets) || !istype(operator) || !operator.HasTrait(/singleton/trait/general/vox_key_duplication))
		return ..()
	if(!sheets.use(1))
		return TRUE

	var/obj/item/device/encryptionkey/duplicate = new type(get_turf(operator))
	duplicate.name = name
	duplicate.channels = channels.Copy()
	duplicate.translate_binary = translate_binary
	duplicate.translate_hive = translate_hive
	duplicate.syndie = syndie
	operator.put_in_hands(duplicate)
	to_chat(operator, SPAN_NOTICE("You use a sheet of steel to duplicate the key."))
	return TRUE

/obj/item/device/encryptionkey/map_preset
	var/preset_name
	var/use_common = FALSE

/obj/item/device/encryptionkey/map_preset/Initialize()
	if (preset_name)
		if(assign_away_freq(preset_name))
			channels[preset_name] = 1
		var/name_lower = lowertext(preset_name)
		name = "[name_lower] encryption key"
		channels["Hailing"] = 1
		if (use_common)
			channels += list("Vox" = 1)
	. = ..()

/obj/item/device/encryptionkey/syndicate
	icon_state = "cypherkey"
	channels = list("Mercenary" = 1, "Hailing" = 1)
	origin_tech = list(TECH_ESOTERIC = 3)
	syndie = 1//Signifies that it de-crypts Heretic transmissions

/obj/item/device/encryptionkey/raider
	icon_state = "cypherkey"
	channels = list("Raider" = 1, "Hailing" = 1)
	origin_tech = list(TECH_ESOTERIC = 2)
	syndie = 1

/obj/item/device/encryptionkey/vox_raider
	icon_state = "cypherkey"
	channels = list("Xenos Raider" = TRUE, "Hailing" = TRUE)
	origin_tech = list(TECH_ESOTERIC = 2)
	syndie = TRUE

/obj/item/device/encryptionkey/binary
	icon_state = "cypherkey"
	translate_binary = 1
	origin_tech = list(TECH_ESOTERIC = 3)

/obj/item/device/encryptionkey/bootleg
	name = "standard encryption key"
	icon_state = "sec_cypherkey"
	channels = list("Vermillion" = 1, "Hailing" = 1)

/obj/item/device/encryptionkey/headset_sec
	name = "Militarum vox key"
	icon_state = "sec_cypherkey"
	channels = list("Militarum" = 1, "Medicae" = 1, "Hailing" = 1)

/obj/item/device/encryptionkey/headset_eng
	name = "engineering vox key"
	icon_state = "eng_cypherkey"
	channels = list("Medicae" = 1, "Mechanicus" =1, "Machinarum" = 1, "Hailing" = 1)

/obj/item/device/encryptionkey/headset_eng_smith
	name = "Data Smith's vox key"
	icon_state = "eng_cypherkey"
	channels = list("Biologis" = 1, "Medicae" = 1, "Mechanicus" =1, "Machinarum" = 1, "Hailing" = 1)

/obj/item/device/encryptionkey/headset_eng_bond
	name = "Bondsman's vox key"
	icon_state = "eng_cypherkey"
	channels = list("Mechanicus" = 1, "Machinarum" = 1, "Hailing" = 1)

/obj/item/device/encryptionkey/headset_rob
	name = "automata workshop vox key"
	icon_state = "rob_cypherkey"
	channels = list("Mechanicus" = 1)

/obj/item/device/encryptionkey/headset_med
	name = "infirmary vox key"
	icon_state = "med_cypherkey"
	channels = list("Medicae" = 1, "Machinarum" = 1, "Hailing" = 1)

/obj/item/device/encryptionkey/headset_sci
	name = "laboratory vox key"
	icon_state = "sci_cypherkey"
	channels = list("Biologis" = 1, "Hailing" = 1)

/obj/item/device/encryptionkey/headset_medsci
	name = "Biologis laboratory vox key"
	icon_state = "medsci_cypherkey"
	channels = list("Medicae" = 1, "Hailing" = 1)

/obj/item/device/encryptionkey/headset_com
	name = "command vox key"
	icon_state = "com_cypherkey"
	channels = list("Medicae" = 1, "Militarum" = 1, "Command" = 1, "Hailing" = 1)

/obj/item/device/encryptionkey/merchant
	name = "merchant's vox key"
	channels = list("Service" = 1, "Machinarum" = 1, "Hailing" = 1)

/obj/item/device/encryptionkey/heads/captain
	name = "Rogue Trader's vox key"
	icon_state = "cap_cypherkey"
	channels = list("Command" = 1, "Militarum" = 1, "Biologis" = 0, "Medicae" = 0, "Machinarum" = 0, "Service" = 0, "Hailing" = 1)

/obj/item/device/encryptionkey/heads/ai_integrated
	name = "ai integrated encryption key"
	desc = "Integrated encryption key."
	icon_state = "cap_cypherkey"
	channels = list("Command" = 1, "Militarum" = 1, "Mechanicus" = 1, "Biologis" = 1, "Medicae" = 1, "Machinarum" = 1, "Service" = 1, "AI Private" = 1, "Hailing" = 1)

/obj/item/device/encryptionkey/heads/rd
	name = "senior researcher's vox key"
	icon_state = "rd_cypherkey"
	channels = list("Biologis" = 1, "Command" = 1, "Hailing" = 1)

/obj/item/device/encryptionkey/heads/hos
	name = "guard command vox key"
	icon_state = "hos_cypherkey"
	channels = list("Medicae" = 1, "Militarum" = 1, "Command" = 1, "Hailing" = 1)

/obj/item/device/encryptionkey/heads/ce
	name = "Magos Explorator's vox key"
	icon_state = "ce_cypherkey"
	channels = list("Biologis" = 1, "Medicae" = 1, "Militarum" = 1, "Machinarum" = 1, "Mechanicus" = 1, "Command" = 1, "Hailing" = 1)

/obj/item/device/encryptionkey/heads/cmo
	name = "Magos Biologis' vox key"
	icon_state = "cmo_cypherkey"
	channels = list("Biologis" = 1, "Mechanicus" = 1, "Machinarum" = 1, "Medicae" = 1, "Command" = 1, "Hailing" = 1)

/obj/item/device/encryptionkey/heads/hop
	name = "Seneschal's vox key"
	icon_state = "hop_cypherkey"
	channels = list("Machinarum" = 1, "Service" = 1, "Command" = 1, "Militarum" = 0, "Hailing" = 1)

/obj/item/device/encryptionkey/headset_cargo
	name = "stores vox key"
	icon_state = "cargo_cypherkey"
	channels = list("Machinarum" = 1, "Hailing" = 1)

/obj/item/device/encryptionkey/headset_service
	name = "service vox key"
	icon_state = "srv_cypherkey"
	channels = list("Machinarum" = 1, "Service" = 1, "Hailing" = 1)

/obj/item/device/encryptionkey/ert
	name = "boarding party vox key"
	channels = list("Ordos" = 1, "Biologis" = 1, "Command" = 1, "Medicae" = 1, "Mechanicus" = 1, "Militarum" = 1, "Machinarum" = 1, "Service" = 1, "Hailing" = 1)

/obj/item/device/encryptionkey/specops //for events
	name = "special operations vox key"
	icon_state = "bin_cypherkey"
	channels = list("Vermillion"= 1, "Hailing" = 1)
	origin_tech = list(TECH_ESOTERIC = 2)

/obj/item/device/encryptionkey/entertainment
	name = "entertainment vox key"
	channels = list("Entertainment" = 1, "Hailing" = 1)

/obj/item/device/encryptionkey/headset_mining
	name = "prospector's vox key"
	icon_state = "srv_cypherkey"
	channels = list("Machinarum" = 1, "Hailing" = 1)
