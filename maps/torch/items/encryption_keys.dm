/obj/item/device/encryptionkey/heads/torchexec
	name = "household officer's vox key"
	icon_state = "cap_cypherkey"
	channels = list("Medicae" = 1, "Militarum" = 1, "Command" = 1, "Hailing" = 1)

/obj/item/device/encryptionkey/science
	name = "laboratory vox key"
	icon_state = "nt_cypherkey"
	channels = list("Biologis" = 1, "Machinarum" = 1, "Medicae" = 1, "Hailing" = 1)

/obj/item/device/encryptionkey/headset_torchrd
	name = "senior researcher's vox key"
	icon_state = "nt_cypherkey"
	channels = list("Biologis" = 1, "Machinarum" = 1, "Medicae" = 1, "Hailing" = 1)

/obj/item/device/encryptionkey/headset_torchcorp
	name = "guild vox key"
	icon_state = "nt_cypherkey"
	channels = list("Service" = 1)

/obj/item/device/encryptionkey/headset_torchcl
	name = "guild factor's vox key"
	icon_state = "nt_cypherkey"
	channels = list("Service" = 1, "Hailing" = 1)

/obj/item/device/encryptionkey/headset_deckofficer
	name = "deck boss's encryption key"
	icon_state = "qm_cypherkey"
	channels = list("Machinarum" = 1, "Militarum" = 1, "Hailing" = 1)

/obj/item/device/encryptionkey/headset_deck
	name = "deck technician's encryption key"
	icon_state = "qm_cypherkey"
	channels = list("Machinarum" = 1, "Hailing" = 1)

/obj/item/device/encryptionkey/headset_chief_steward
	name = "chief steward's vox key"
	icon_state = "srv_cypherkey"
	channels = list("Service" = 1, "Command" = 1, "Hailing" = 1)

/obj/item/device/encryptionkey/bridgeofficer
	name = "bridge officer's encryption key"
	icon_state = "com_cypherkey"
	channels = list("Medicae" = 1, "Militarum" = 1, "Command" = 1, "Mechanicus" = 1, "Explorator" = 1, "Hailing" = 1)

/obj/item/device/encryptionkey/heads/ai_integrated
	name = "integrated machine vox key"
	desc = "An encryption key seated in a machine's vox assembly."
	icon_state = "cap_cypherkey"
	channels = list("Command" = 1, "Militarum" = 1, "Mechanicus" = 1, "Biologis" = 1, "Medicae" = 1, "Machinarum" = 1, "Service" = 1, "Explorator" = 1, "AI Private" = 1, "Hailing" = 1)

/obj/item/device/encryptionkey/exploration
	name = "expedition vox key"
	icon_state = "srv_cypherkey"
	channels = list("Explorator" = 1, "Hailing" = 1)

/obj/item/device/encryptionkey/headset_pilot
	name = "pilot radio encryption key"
	icon_state = "srv_cypherkey"
	channels = list("Medicae" = 1, "Militarum" = 1, "Command" = 1, "Explorator" = 1, "Hailing" = 1)

/obj/item/device/encryptionkey/headset_mining
	name = "prospector's vox key"
	icon_state = "srv_cypherkey"
	channels = list("Machinarum" = 1)

/obj/item/storage/box/encryptionkey/exploration
	name = "box of spare expedition vox keys"
	desc = "A box of replacement vox keys for the landing party."
	startswith = list(/obj/item/screwdriver, /obj/item/device/encryptionkey/exploration = 5)

/obj/item/device/encryptionkey/pathfinder
	name = "pathfinder's encryption key"
	icon_state = "com_cypherkey"
	channels = list("Medicae" = 1, "Militarum" = 1, "Command" = 1, "Explorator" = 1, "Hailing" = 1)

/obj/item/storage/box/radiokeys
	name = "box of vox keys"
	desc = "A fitted case with slots for an assortment of vox keys."
	startswith = list(/obj/item/device/encryptionkey/headset_sec = 3,
					  /obj/item/device/encryptionkey/headset_med = 3,
					  /obj/item/device/encryptionkey/headset_cargo = 3,
					  /obj/item/device/encryptionkey/headset_sci = 3)

/obj/item/storage/box/radiokeys/Initialize()
	. = ..()
	make_exact_fit()

/obj/item/device/encryptionkey/heads/sea
	name = "senior rating's vox key"
	icon_state = "com_cypherkey"
	channels = list("Command" = 1, "Militarum" = 1, "Mechanicus" = 1, "Medicae" = 1, "Machinarum" = 1, "Service" = 1, "Explorator" = 1, "Hailing" = 1)
