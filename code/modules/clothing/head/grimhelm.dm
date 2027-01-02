/obj/item/clothing/head/ogryn
	armor_repair_type = /singleton/armor_repair/metal
	name = "Ogryn cranial plate"
	desc = "A curved steel plate fitted over one side of an Ogryn's skull."
	icon = 'icons/mob/32x40/hats.dmi'
	item_icons = list(slot_head_str = 'icons/mob/32x40/hats.dmi')
	icon_state = "ogryn_bonehead"
	item_state = "ogryn_bonehead"
	species_restricted = list(SPECIES_OGRYN)
	body_parts_covered = HEAD
	armor = list(melee = 6, bullet = 12, laser = 6, energy = 5, bomb = 10, bio = 0, rad = 0)

/obj/item/clothing/head/ogryn/hood
	name = "Ogryn hood"
	desc = "A thick hood sized for an Ogryn."
	icon_state = "ogryn_hood"
	item_state = "ogryn_hood"
	armor = list(melee = 2, bullet = 5, laser = 5)

// ENFORCERS
/obj/item/clothing/head/helmet/enforcer
	armor_repair_type = /singleton/armor_repair/flak_helmet
	default_quality = QUALITY_AVERAGE
	name = "enforcer flak helmet"
	desc = "A heavy blue flak helmet issued to the deck enforcers of the Dauntless. The brow follows the cut of an Arbites helm."
	icon_state = "PalaniteHelmet"
	item_state = "PalaniteHelmet"
	body_parts_covered = FACE|EYES|HEAD
	slowdown_general = 0.01
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+400
	max_pressure_protection = VOIDSUIT_MAX_PRESSURE
	disorientation = 1
	armor = list(
		melee = ARMOR_MELEE_FLAK-1,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_TEN,
		bio = ARMOR_BIO_THIRTY+28,
		rad = ARMOR_RAD_THIRTY+35,
		bomb = ARMOR_BOMB_TEN+8
		)

/obj/item/clothing/head/helmet/enforcer/sergeant
	armor_repair_type = /singleton/armor_repair/carapace
	default_quality = QUALITY_GOOD
	name = "enforcer carapace helmet"
	desc = "A dark blue enforcer's helmet with a rigid carapace shell in place of the usual flak lining."
	icon_state = "MarshalHelm"
	item_state = "MarshalHelm"
	slowdown_general = 0.01
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+500
	max_pressure_protection = LIGHT_RIG_MAX_PRESSURE
	disorientation = 0.8
	armor = list(
		melee = ARMOR_MELEE_CARAPACE-1,
		bullet = ARMOR_BALLISTIC_CARAPACE,
		laser = ARMOR_LASER_CARAPACE,
		energy = ARMOR_ENERGY_TEN+10,
		rad = ARMOR_RAD_THIRTY+45,
		bio = ARMOR_BIO_THIRTY+35,
		bomb = ARMOR_BOMB_THIRTY
		)

/obj/item/clothing/head/helmet/enforcer/arbitrator
	armor_repair_type = /singleton/armor_repair/carapace
	default_quality = QUALITY_GOOD
	name = "arbites carapace helmet"
	desc = "A deep blue carapace helm of the pattern carried by Arbitrators of the Adeptus Arbites."
	icon_state = "Jhelm2"
	item_state = "Jhelm2"
	slowdown_general = 0.01
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+500
	max_pressure_protection = VOIDSUIT_MAX_PRESSURE
	disorientation = 0.75
	armor = list(
		melee = ARMOR_MELEE_CARAPACE,
		bullet = ARMOR_BALLISTIC_CARAPACE+1,
		laser = ARMOR_LASER_CARAPACE+1,
		energy = ARMOR_ENERGY_TEN+8,
		rad = ARMOR_RAD_THIRTY+35,
		bio = ARMOR_BIO_THIRTY+25,
		bomb = ARMOR_BOMB_THIRTY+5
		)

/obj/item/clothing/head/helmet/enforcer/cap
	armor_repair_type = /singleton/armor_repair/cloth
	default_quality = QUALITY_AVERAGE
	name = "enforcer patrol cap"
	desc = "A soft patrol cap in the blue of the Dauntless deck enforcers."
	icon_state = "enforcerhat"
	item_state = "enforcerhat"
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE-200
	min_cold_protection_temperature = HELMET_MIN_COLD_PROTECTION_TEMPERATURE+10
	body_parts_covered = HEAD
	max_pressure_protection = null
	slowdown_general = 0
	disorientation = 0 // Patrol caps are too shit to be considered helmets.
	armor = list(
		melee = ARMOR_MELEE_FLAK-2,
		bullet = ARMOR_BALLISTIC_FLAK-1,
		laser = ARMOR_LASER_FLAK-1,
		energy = ARMOR_ENERGY_TEN-10,
		bio = ARMOR_BIO_THIRTY-20,
		rad = ARMOR_RAD_THIRTY-5,
		bomb = ARMOR_BOMB_TEN-8
	)
	valid_accessory_slots = null
	restricted_accessory_slots = null
	item_flags = ITEM_FLAG_THICKMATERIAL
	flags_inv = null
	w_class = ITEM_SIZE_SMALL

/obj/item/clothing/head/helmet/enforcer/cap/ordinate
	name = "ordinate hat"
	default_quality = QUALITY_AVERAGE
	desc = "A clerk's cap of the pattern issued to ordinates of the Adeptus Administratum."
	icon_state = "ordinate"
	item_state = "ordinate"

// MILITARUM

/obj/item/clothing/head/helmet/flak
	armor_repair_type = /singleton/armor_repair/flak_helmet
	default_quality = QUALITY_AVERAGE
	name = "Cadian flak helmet"
	desc = "A Cadian flak helmet. Copies of this pattern turn up wherever the Guard has had occasion to leave stores behind."
	icon_state = "newguard"
	item_state = "newguard"
	max_pressure_protection = SPACE_SUIT_MAX_PRESSURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE
	slowdown_general = 0.008 // Try to set slowdowns to be 10-20 percent of the armours roughly.
	body_parts_covered = HEAD|EYES
	flags_inv = BLOCKHEADHAIR
	disorientation = 0.5
	armor = list(
		melee = ARMOR_MELEE_FLAK-1,
		bullet = ARMOR_BALLISTIC_FLAK-1,
		laser = ARMOR_LASER_FLAK-1,
		energy = ARMOR_ENERGY_TEN,
		bio = ARMOR_BIO_THIRTY,
		rad = ARMOR_RAD_THIRTY+25,
		bomb = ARMOR_BOMB_TEN+5
	)

/obj/item/clothing/head/helmet/flak/heavy
	name = "reinforced Cadian flak helmet"
	default_quality = QUALITY_AVERAGE
	desc = "A Cadian flak helmet with a thicker rim and reinforced ear guards."
	icon = 'icons/map_project/port/cadian.dmi'
	icon_state = "heavyguard_obj"
	item_state = "newguard"
	item_state_slots = list(slot_head_str = "heavyguard")
	item_icons = list(slot_head_str = 'icons/map_project/port/cadian.dmi')
	slowdown_general = 0.012
	armor = list(
		melee = ARMOR_MELEE_FLAK,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_TEN,
		bio = ARMOR_BIO_THIRTY,
		rad = ARMOR_RAD_THIRTY+25,
		bomb = ARMOR_BOMB_TEN+5
	)

/obj/item/clothing/head/helmet/flak/carapace
	armor_repair_type = /singleton/armor_repair/carapace
	default_quality = QUALITY_GOOD
	name = "Cadian carapace helmet"
	desc = "A rigid carapace shell cut to the familiar profile of a Cadian flak helmet."
	max_pressure_protection = VOIDSUIT_MAX_PRESSURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+100
	slowdown_general = 0.01
	disorientation = 0.75
	armor = list(
		melee = ARMOR_MELEE_CARAPACE-2,
		bullet = ARMOR_BALLISTIC_CARAPACE-1,
		laser = ARMOR_LASER_CARAPACE-1,
		energy = ARMOR_ENERGY_TEN+5,
		bio = ARMOR_BIO_THIRTY+5,
		rad = ARMOR_RAD_THIRTY+35,
		bomb = ARMOR_BOMB_TEN+10
	)

/obj/item/clothing/head/helmet/flak/medicae
	name = "Cadian medicae flak helmet"
	default_quality = QUALITY_AVERAGE
	desc = "A Cadian flak helmet bearing the field markings of a combat medicae."
	icon_state = "medicae"
	item_state = "medicae"

/obj/item/clothing/head/helmet/flak/conscript
	name = "Cadian Whiteshield helmet"
	default_quality = QUALITY_AVERAGE
	desc = "A single white stripe across the flak shell marks the wearer as a Cadian Whiteshield."
	icon_state = "wshield"
	item_state = "wshield"
	slowdown_general = 0.006 // Try to set slowdowns to be 10-20 percent of the armours roughly.
	disorientation = 0.35
	armor = list(
		melee = ARMOR_MELEE_FLAK-2,
		bullet = ARMOR_BALLISTIC_FLAK-1,
		laser = ARMOR_LASER_FLAK-2,
		energy = ARMOR_ENERGY_TEN-3,
		bio = ARMOR_BIO_THIRTY-5,
		rad = ARMOR_RAD_THIRTY+20,
		bomb = ARMOR_BOMB_TEN
	)
/obj/item/clothing/head/helmet/flak/conscript/pdf
	name = "PDF flak helmet"
	default_quality = QUALITY_AVERAGE
	desc = "A Messian defence force helmet. The polished ablative facing is expensive and rather brittle."
	icon_state = "PDF-H"
	item_state = "PDF-H"

/obj/item/clothing/head/helmet/flak/conscript/pdf/medic
	name = "PDF medicae flak helmet"
	default_quality = QUALITY_AVERAGE
	icon_state = "PDF-MedicH"
	item_state = "PDF-MedicH"

/obj/item/clothing/head/helmet/flak/conscript/pdf/heavy
	name = "PDF heavy flak helmet"
	default_quality = QUALITY_AVERAGE
	icon_state = "PDF-SpecialH"
	item_state = "PDF-SpecialH"
	slowdown_general = 0.009
	disorientation = 0.65
	armor = list(
		melee = ARMOR_MELEE_FLAK-1,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK-1,
		energy = ARMOR_ENERGY_TEN,
		bio = ARMOR_BIO_THIRTY,
		rad = ARMOR_RAD_THIRTY+25,
		bomb = ARMOR_BOMB_TEN+5
	)

/obj/item/clothing/head/helmet/flak/conscript/pdf/capt
	armor_repair_type = /singleton/armor_repair/carapace
	default_quality = QUALITY_GOOD
	name = "PDF captain's helmet"
	desc = "A gilded helmet bearing the rank insignia of a planetary defence force captain."
	icon_state = "PDF-CaptainH"
	item_state = "PDF-CaptainH"
	slowdown_general = 0.009
	disorientation = 0.75
	armor = list(
		melee = ARMOR_MELEE_FLAK+1,
		bullet = ARMOR_BALLISTIC_FLAK+2,
		laser = ARMOR_LASER_FLAK+1,
		energy = ARMOR_ENERGY_TEN+10,
		bio = ARMOR_BIO_THIRTY+15,
		rad = ARMOR_RAD_THIRTY+35,
		bomb = ARMOR_BOMB_TEN+10
	)

/obj/item/clothing/head/helmet/flak/conscript/pdf/capt/beret
	armor_repair_type = /singleton/armor_repair/cloth
	default_quality = QUALITY_AVERAGE
	name = "Messian Beret"
	desc = "A black mesh beret of the pattern worn by Messian captains."
	icon_state = "royalgh"
	item_state = "royalgh"
	body_parts_covered = HEAD
	slowdown_general = 0
	disorientation = 0
	armor = list(
		melee = ARMOR_MELEE_FLAK-1,
		bullet = ARMOR_BALLISTIC_FLAK-1,
		laser = ARMOR_LASER_FLAK-1,
		energy = ARMOR_ENERGY_TEN,
		bio = ARMOR_BIO_THIRTY-15,
		rad = ARMOR_RAD_THIRTY+15,
		bomb = ARMOR_BOMB_TEN
	)

/obj/item/clothing/head/helmet/flak/krieg
	name = "Krieg IX flak helmet"
	default_quality = QUALITY_AVERAGE
	desc = "A heavy Mark IX plasteel helmet. The brim turns down over the collar of a Krieg greatcoat."
	icon_state = "krieghelm"
	item_state = "krieghelm"
	flags_inv = HIDEEARS|BLOCKHAIR
	max_pressure_protection = VOIDSUIT_MAX_PRESSURE
	body_parts_covered = FACE|EYES|HEAD
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+100
	slowdown_general = 0.012
	disorientation = 0.85
	armor = list(
		melee = ARMOR_MELEE_FLAK-1,
		bullet = ARMOR_BALLISTIC_FLAK-1,
		laser = ARMOR_LASER_FLAK-1,
		energy = ARMOR_ENERGY_TEN,
		rad = ARMOR_RAD_THIRTY+40,
		bio = ARMOR_BIO_THIRTY+20,
		bomb = ARMOR_BOMB_TEN
	)

/obj/item/clothing/head/helmet/flak/krieg/medicae
	name = "Krieg Mark IX/M Helmet"
	default_quality = QUALITY_AVERAGE
	desc = "A plasteel Mark IX with the red markings of a Krieg combat medicae."
	icon_state = "krieghelm"
	item_state = "krieghelm"

/obj/item/clothing/head/helmet/flak/krieg/officer
	armor_repair_type = /singleton/armor_repair/carapace
	default_quality = QUALITY_GOOD
	name = "Krieg IX carapace helmet"
	desc = "A Krieg Mark IX fitted with a rigid carapace shell. The extra weight is most apparent at the brow."
	icon_state = "WatchHelm"
	item_state = "WatchHelm"
	max_pressure_protection = VOIDSUIT_MAX_PRESSURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+200
	armor = list(
		melee = ARMOR_MELEE_CARAPACE-1,
		bullet = ARMOR_BALLISTIC_CARAPACE-1,
		laser = ARMOR_LASER_CARAPACE-1,
		energy = ARMOR_ENERGY_TEN+5,
		rad = ARMOR_RAD_THIRTY+45,
		bio = ARMOR_BIO_THIRTY+25,
		bomb = ARMOR_BOMB_TEN+5
	)

/obj/item/clothing/head/helmet/flak/krieg/grenadier
	armor_repair_type = /singleton/armor_repair/carapace
	default_quality = QUALITY_GOOD
	name = "Krieg IX/G carapace helmet"
	desc = "A Krieg Grenadier's Mark IX. A decorated ceramite plate covers the front of the helm."
	icon_state = "krieghelm"
	item_state = "krieghelm"
	max_pressure_protection = VOIDSUIT_MAX_PRESSURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+200
	disorientation = 1
	armor = list(
		melee = ARMOR_MELEE_CARAPACE-1,
		bullet = ARMOR_BALLISTIC_CARAPACE,
		laser = ARMOR_LASER_CARAPACE,
		energy = ARMOR_ENERGY_TEN+10,
		rad = ARMOR_RAD_THIRTY+55,
		bio = ARMOR_BIO_THIRTY+35,
		bomb = ARMOR_BOMB_TEN+10
	)

/obj/item/clothing/head/helmet/flak/maccabian
	armor_repair_type = /singleton/armor_repair/carapace
	default_quality = QUALITY_GOOD
	name = "Maccabian carapace helmet"
	desc = "A heavy plasteel helm of the Maccabian Janissaries, cut to take the regiment's metal face mask."
	icon_state = "M_Helmet-Icon"
	item_state = "M_Helmet-Icon"
	flags_inv = HIDEEARS|BLOCKHAIR
	body_parts_covered = FACE|EYES|HEAD
	max_pressure_protection = VOIDSUIT_MAX_PRESSURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+200
	slowdown_general = 0.013
	disorientation = 1
	armor = list(
		melee = ARMOR_MELEE_CARAPACE-1,
		bullet = ARMOR_BALLISTIC_CARAPACE-1,
		laser = ARMOR_LASER_CARAPACE-1,
		energy = ARMOR_ENERGY_TEN+5,
		rad = ARMOR_RAD_THIRTY+35,
		bio = ARMOR_BIO_THIRTY+15,
		bomb = ARMOR_BOMB_TEN
	)

/obj/item/clothing/head/helmet/flak/maccabian/sergeant
	name = "Maccabian sergeant's carapace helmet"
	default_quality = QUALITY_GOOD
	desc = "A Janissary's helm bearing a sergeant's insignia above the mask fittings."
	icon_state = "M_SHelmet-Icon"
	item_state = "M_SHelmet-Icon"
	max_pressure_protection = VOIDSUIT_MAX_PRESSURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+300
	slowdown_general = 0.013
	disorientation = 1
	armor = list(
		melee = ARMOR_MELEE_CARAPACE,
		bullet = ARMOR_BALLISTIC_CARAPACE,
		laser = ARMOR_LASER_CARAPACE,
		energy = ARMOR_ENERGY_TEN+10,
		rad = ARMOR_RAD_THIRTY+45,
		bio = ARMOR_BIO_THIRTY+25,
		bomb = ARMOR_BOMB_TEN+5
	)

/obj/item/clothing/head/helmet/flak/tempestus
	min_pressure_protection = 0
	armor_repair_type = /singleton/armor_repair/carapace
	default_quality = QUALITY_GOOD
	name = "Tempestus carapace helmet"
	desc = "A reinforced carapace helm with a close-fitting faceplate, issued to Tempestus Scions."
	icon_state = "ScionHelmet"
	item_state = "ScionHelmet"
	flags_inv = HIDEMASK|HIDEEARS|BLOCKHAIR
	body_parts_covered = HEAD|FACE|EYES
	max_pressure_protection = LIGHT_RIG_MAX_PRESSURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+450
	slowdown_general = 0.012
	disorientation = 0.5 // Advanced targeting systems negate helmet penalties somewhat.
	armor = list(
		melee = ARMOR_MELEE_CARAPACE,
		bullet = ARMOR_BALLISTIC_CARAPACE,
		laser = ARMOR_LASER_CARAPACE,
		energy = ARMOR_ENERGY_TEN+20,
		rad = ARMOR_RAD_THIRTY+65, // Tempestus helmets are more well rounded, protecting against all threats equally compared to Kasrkin.
		bio = ARMOR_BIO_THIRTY+45,
		bomb = ARMOR_BOMB_TEN+10
	)

/obj/item/clothing/head/helmet/flak/kasrkin
	min_pressure_protection = 0
	armor_repair_type = /singleton/armor_repair/carapace
	default_quality = QUALITY_GOOD
	name = "Kasrkin carapace helmet"
	desc = "A Kasrkin carapace helm. The armourer's stamp is Cadian."
	icon_state = "kasrkinhelmet"
	item_state_slots = list(slot_head_str = "kasrkinhelmet")
	body_parts_covered = HEAD|FACE|EYES
	flags_inv = HIDEEARS|BLOCKHAIR
	max_pressure_protection = LIGHT_RIG_MAX_PRESSURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+550
	slowdown_general = 0.012
	disorientation = 0.25
	armor = list(
		melee = ARMOR_MELEE_CARAPACE-1,
		bullet = ARMOR_BALLISTIC_CARAPACE+1, // Kasrkin helmets aren't designed to stop melee.
		laser = ARMOR_LASER_CARAPACE+1,
		energy = ARMOR_ENERGY_TEN+20,
		rad = ARMOR_RAD_THIRTY+55,
		bio = ARMOR_BIO_THIRTY+35,
		bomb = ARMOR_BOMB_TEN+15
	)

// Servitor Stuff

/obj/item/clothing/head/helmet/flak/maccabian/servitorhead
	name = "servitor skull"
	default_quality = QUALITY_GOOD
	desc = "A bone-white skull threaded with wires and augmetic fittings."
	icon_state = "servitor_helmet"
	item_state = "servitor_helmet"
	canremove = 0

/obj/item/clothing/head/helmet/flak/maccabian/servitorhead/janitor
	icon_state = "servitor_helmet2"
	item_state = "servitor_helmet2"


/// PATROL CAPS

/obj/item/clothing/head/helmet/guardcap
	armor_repair_type = /singleton/armor_repair/cloth
	default_quality = QUALITY_AVERAGE
	name = "Cadian patrol cap"
	desc = "A soft service cap issued to the Cadian ranks."
	icon_state = "guard_cap"
	item_state = "guard_cap"
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE-200
	min_cold_protection_temperature = HELMET_MIN_COLD_PROTECTION_TEMPERATURE+10
	max_pressure_protection = null
	slowdown_general = 0
	disorientation = 0 // Patrol caps are too shit to be considered helmets.
	armor = list(
		melee = ARMOR_MELEE_FLAK-2,
		bullet = ARMOR_BALLISTIC_FLAK-1,
		laser = ARMOR_LASER_FLAK-1,
		energy = ARMOR_ENERGY_TEN-10,
		bio = ARMOR_BIO_THIRTY-20,
		rad = ARMOR_RAD_THIRTY-5,
		bomb = ARMOR_BOMB_TEN-8
	)
	valid_accessory_slots = null
	restricted_accessory_slots = null
	item_flags = ITEM_FLAG_WASHER_ALLOWED
	flags_inv = null
	w_class = ITEM_SIZE_SMALL

/obj/item/clothing/head/helmet/guardcap/sergeant
	name = "Cadian armoured patrol cap"
	default_quality = QUALITY_AVERAGE
	desc = "A hinged face guard folds under the peak of this Cadian cap. A vox earpiece hangs from one side."
	icon_state = "sarge_cap"
	item_state = "sarge_cap"

/obj/item/clothing/head/helmet/guardcap/sergeant/alt
 	name = "Cadian Sergeant's Service Cap"
 	default_quality = QUALITY_AVERAGE
 	desc = "A Cadian issue sergeant's service cap."
 	icon_state = "sgt_cap"
 	item_state = "sgt_cap"

/obj/item/clothing/head/helmet/enforcer/cap/mordian
	name = "Mordian patrol cap"
	default_quality = QUALITY_AVERAGE
	desc = "A stiff patrol cap of the Mordian Iron Guard. The peak has been polished to a mirror finish."
	icon_state = "enforcerhat"
	item_state = "enforcerhat"

/obj/item/clothing/head/helmet/guardcap/valushanka
	name = "Valhallan ushanka"
	default_quality = QUALITY_AVERAGE
	desc = "A Valhallan ushanka. Smells of piss, amasec and sweat. Best leave it alone if you're not Valhallan."
	icon_state = "valshanka2"
	var/icon_state_up = "valshanka"
	flags_inv = HIDEEARS|BLOCKHEADHAIR

/obj/item/clothing/head/helmet/guardcap/valushanka/attack_self(mob/user)
	if(icon_state == initial(icon_state))
		icon_state = icon_state_up
		to_chat(user, "You raise the ear flaps on the ushanka.")
	else
		icon_state = initial(icon_state)
		to_chat(user, "You lower the ear flaps on the ushanka.")

/obj/item/clothing/head/helmet/guardcap/valushanka/medicae
	desc = "A Valhallan ushanka with the red markings of a Combat Medicae. Smells much the same as the others."
	icon_state = "mvalshanka2"
	icon_state_up = "mvalshanka"

/obj/item/clothing/head/helmet/guardcap/valushanka/medicae/attack_self(mob/user)
	if(icon_state == initial(icon_state))
		icon_state = icon_state_up
		to_chat(user, "You raise the ear flaps on the ushanka.")
	else
		icon_state = initial(icon_state)
		to_chat(user, "You lower the ear flaps on the ushanka.")

/obj/item/clothing/head/helmet/guardcap/catachan
	name = "Catachan headband"
	default_quality = QUALITY_AVERAGE
	cold_protection = 0
	heat_protection = 0
	desc = "A strip of cloth tied tight to keep the sweat out of a Catachan's eyes."
	icon_state = "Catachan_Headband"
	item_state = "headband"
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE-250
	disorientation = -0.5 // orientates your MINDDD
	armor = list()

/obj/item/clothing/head/helmet/guardcap/catachan/medicae
	name = "Catachan medicae headband"
	default_quality = QUALITY_AVERAGE
	desc = "A Catachan headband with the field markings of a combat medicae."
	icon_state = "mCatachan_Headband"

/obj/item/clothing/head/helmet/guardcap/commissar
	name = "commissar's peaked cap"
	default_quality = QUALITY_AVERAGE
	desc = "A high-crowned cap bearing the badge of the Officio Prefectus. The peak shades the wearer's eyes."
	icon_state = "Commissar4Hat"
	item_state = "Commissar4Hat"

/obj/item/clothing/head/helmet/guardcap/commissar/krieg
	name = "Krieg commissar's peaked cap"
	default_quality = QUALITY_AVERAGE
	desc = "A commissar's cap cut to sit above the straps of a Krieg respirator."
	icon_state = "KriegissarHat"
	item_state = "KriegissarHat"

/obj/item/clothing/head/helmet/guardcap/mordian
	name = "Mordian commissar's peaked cap"
	default_quality = QUALITY_AVERAGE
	desc = "A commissar's cap in the formal Mordian cut. There's scarcely a crease in the crown."
	icon_state = "MordianHat"
	item_state = "MordianHat"

/obj/item/clothing/head/helmet/guardcap/catachan/commi
	name = "Catachan commissar's peaked cap"
	default_quality = QUALITY_AVERAGE
	desc = "A commissar's cap issued for service with the Catachan regiments. The lining is stiff with dried sweat."
	icon_state = "CataCommissarHat"
	item_state = "CataCommissarHat"
	armor = list(bio = ARMOR_BIO_THIRTY-20, rad = ARMOR_RAD_THIRTY-10)

// TAU


/obj/item/clothing/head/helmet/tau
	min_pressure_protection = 0
	armor_repair_type = /singleton/armor_repair/carapace
	default_quality = QUALITY_GOOD
	name = "Fire Warrior helmet"
	desc = "A Fire Caste helmet with a narrow optical assembly set into the faceplate."
	icon_state = "fwhelm"
	item_state = "fwhelm"
	flags_inv = HIDEMASK|HIDEEARS|BLOCKHAIR
	body_parts_covered = HEAD|FACE|EYES
	max_pressure_protection = LIGHT_RIG_MAX_PRESSURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+600
	slowdown_general = 0.010
	disorientation = 1 // Tau no melee.
	armor = list(
		melee = ARMOR_MELEE_POWER_ARM-3,
		bullet = ARMOR_BALLISTIC_POWER_ARMOUR-3,
		laser = ARMOR_LASER_POWER_ARMOUR-3,
		energy = ARMOR_ENERGY_TEN+16,
		rad = ARMOR_RAD_THIRTY+55,
		bio = ARMOR_BIO_THIRTY+35,
		bomb = ARMOR_BOMB_THIRTY-5
		)


/obj/item/clothing/head/helmet/tau/breacher
	name = "Tau Breacher helmet"
	default_quality = QUALITY_GOOD
	desc = "A white helmet of the pattern worn by Tau Breacher teams."
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+800
	icon_state = "tbrea"
	item_state = "tbrea"
	slowdown_general = 0.012
	disorientation = 1.25
	armor = list(
		melee = ARMOR_MELEE_POWER_ARM-2,
		bullet = ARMOR_BALLISTIC_POWER_ARMOUR-2,
		laser = ARMOR_LASER_POWER_ARMOUR-2,
		energy = ARMOR_ENERGY_TEN+20,
		rad = ARMOR_RAD_THIRTY+65,
		bio = ARMOR_BIO_THIRTY+45,
		bomb = ARMOR_BOMB_THIRTY+5
		)

/obj/item/clothing/head/helmet/tau/scout
	min_pressure_protection = null
	name = "Tau scout helmet"
	default_quality = QUALITY_GOOD
	desc = "A light Fire Caste helm with a projecting lens assembly for scouting ahead of the cadre."
	icon_state = "scout"
	item_state = "scout"
	disorientation = 0.5

// Ork

/obj/item/clothing/head/helmet/orkhelmet
	species_restricted = list(SPECIES_ORK)
	name = "metal Ork helm"
	default_quality = QUALITY_AVERAGE
	desc = "A genioos mekboy 'ad da bright idea of gluin' spikey bits on sum scrap and 'ammering it a tad. Now ya can 'ear it as a helm! Lookz gud against em boolets."
	icon_state = "ork_helm"
	item_state = "ork_helm"
	body_parts_covered = FACE|EYES|HEAD
	slowdown_general = 0.04
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+400
	max_pressure_protection = VOIDSUIT_MAX_PRESSURE
	disorientation = 1
	armor = list(
		melee = ARMOR_MELEE_FLAK+1,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_TEN+5,
		bio = ARMOR_BIO_THIRTY+20,
		rad = 5,
		bomb = 10
	)

/obj/item/clothing/head/helmet/orkhelmet/captain
	name = "kaptin's hat"
	default_quality = QUALITY_AVERAGE
	body_parts_covered = HEAD
	desc = "A genioos mekboy 'ad da bright idea of gluin' spikey bits on sum scrap and 'ammering it a tad. Now ya can 'ear it as a helm! Lookz gud against em boolets."
	icon_state = "freeboota"
	item_state = "freeboota"
	disorientation = 0.5
	armor = list(
		melee = ARMOR_MELEE_FLAK+2,
		bullet = ARMOR_BALLISTIC_FLAK+3,
		laser = ARMOR_LASER_FLAK+3,
		energy = ARMOR_ENERGY_TEN+20,
		bio = ARMOR_BIO_THIRTY+30,
		rad = 0,
		bomb = 5
	)

/obj/item/clothing/head/helmet/orkhelmet/leather
	armor_repair_type = /singleton/armor_repair/leather
	default_quality = QUALITY_AVERAGE
	name = "leatha' helm"
	body_parts_covered = HEAD
	max_pressure_protection = 0
	desc = "Da most cam-. Comma-. Cahm-. A LOT OF BOYS HAVE DIS HERE LEATHA 'ELMET IN DA WAAAAGH!"
	icon_state = "orkhelmet"
	item_state = "orkhelmet"
	disorientation = 0.5
	slowdown_general = 0
	cold_protection = HEAD
	armor = list(melee = 6, bullet = 10, laser = 7, bomb = 4)

/obj/item/clothing/head/helmet/orkhelmet/leather/knot
	name = "Orky knot-top"
	default_quality = QUALITY_AVERAGE
	body_parts_covered = 0
	cold_protection = 0
	heat_protection = 0
	armor = list()
	desc = "ZOGGING GORK AND MORK. 'ET SOMETIN BETTA ON YA 'EAD, YA CHEAPSKATE!"
	icon_state = "orkknot"
	item_state = "orkknot"

/obj/item/clothing/head/helmet/orkhelmet/leather/freebota
	name = "piratin' hat"
	default_quality = QUALITY_AVERAGE
	body_parts_covered = HEAD
	desc = "OI MATES GET ON DA WATA' LETS KRUMP SOME UMIES"
	icon_state = "freeboota"
	item_state = "freeboota"

/obj/item/clothing/head/helmet/orkhelmet/leatherheavy
	armor_repair_type = /singleton/armor_repair/leather
	default_quality = QUALITY_AVERAGE
	parent_type = /obj/item/clothing/head/helmet/orkhelmet/leather
	armor = list(melee = 10, bullet = 13, laser = 9, bomb = 5)
	name = "heavy leatha' helm"
	desc = "Da normal leather 'elmet, but a git's gon' and glue'd some spikey horns on it! What a mad lad innit? More melee protektion, it just makez sense!"
	icon_state = "orkhelmethorns"
	item_state = "orkhelmethorns"

/obj/item/clothing/head/helmet/orkhelmet/las
	name = "shiny metul' helm"
	default_quality = QUALITY_AVERAGE
	desc = "Da sights of a Flashgitz, or even a Loota. Ya reckon dat bit of glass will deflect dem lasers, givin' added protektion."
	icon_state = "orkhelmetsight"
	item_state = "orkhelmetsight"
	armor = list(
		melee = ARMOR_MELEE_FLAK,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK+1,
		energy = ARMOR_ENERGY_TEN+5,
		bio = ARMOR_BIO_THIRTY+20,
		rad = 5,
		bomb = 10
	)

/obj/item/clothing/head/helmet/orkhelmet/grenadier
	name = "boomin' fur hat"
	default_quality = QUALITY_AVERAGE
	body_parts_covered = HEAD
	desc = "Keeps da bombas away from ya noggin. 'Elps against bombs en boohlies, mate."
	icon_state = "orkhelmetfur"
	item_state = "orkhelmetfur"
	armor = list(
		melee = ARMOR_MELEE_FLAK,
		bullet = ARMOR_BALLISTIC_FLAK+1,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_TEN+5,
		bio = ARMOR_BIO_THIRTY+20,
		rad = 0,
		bomb = 20
	)



/*


/obj/item/clothing/head/helmet/sentryhelm
	name = "Sentry Helmet"
	desc = "Used for taking blows to the noggin without getting hurt."
	armor = list(melee = 2, bullet = 38, laser = 38, energy = 30, bomb = 50, bio = 5, rad = 5)//proteck ya neck
	str_requirement = 18


// Eldar

/obj/item/clothing/head/helmet/eldar
  name = "Guardian Mesh Helmet"
  desc = "A ancient helmet. It looks like it's made from Thermoplas in a scale like pattern."
  icon_state = "eldhelmet"
  item_state = "eldhelmet"
  body_parts_covered = FACE|EYES|HEAD
  armor = list(melee = 25, bullet = 40, laser = 43, bomb = 15, bio = 50, rad = 0) //thermoplas and etc
  body_parts_covered = HEAD
  cold_protection = HEAD
  min_cold_protection_temperature = SPACE_SUIT_MIN_COLD_PROTECTION_TEMPERATURE

/obj/item/clothing/head/helmet/corsair
  name = "Eldar Corsair Helmet"
  desc = "The dark and shadowy helmet of a voidscarred Corsair."
  icon_state = "aeldar_mask"
  item_state = "aeldar_mask"
  armor = list(melee = 25, bullet = 40, laser = 40, energy = 35, bomb = 15, bio = 50, rad = 0) //thermoplas and etc
  body_parts_covered = HEAD
  cold_protection = HEAD
  min_cold_protection_temperature = SPACE_SUIT_MIN_COLD_PROTECTION_TEMPERATURE

/obj/item/clothing/head/helmet/eldar/ranger
  name = "Ranger's Helmet"
  desc = "An Eldar Ranger's Helmet, comprised of layers of cameoline treated material with an underlying thermoplas layer.."
  icon_state = "reconhood"
  item_state = "reconhood"
  armor = list(melee = 25, bullet = 40, laser = 40, energy = 35, bomb = 15, bio = 50, rad = 0) //thermoplas and etc
  body_parts_covered = HEAD
  cold_protection = HEAD
  min_cold_protection_temperature = SPACE_SUIT_MIN_COLD_PROTECTION_TEMPERATURE

 // Dark Eldar

/obj/item/clothing/head/helmet/darkeldar
  name = "Ghostplate Helmet"
  desc = "A ancient helmet. It looks like it's made from hardened resin in a thin-scale like pattern."
  icon_state = "deldhelmet"
  item_state = "deldhelmet"
  body_parts_covered = FACE|EYES|HEAD
  min_cold_protection_temperature = SPACE_SUIT_MIN_COLD_PROTECTION_TEMPERATURE


/obj/item/clothing/head/helmet/vindicare
	name = "Vindicare helmet"
	desc = "The menacing helm of a Vindicare."
	icon_state = "s-ninja"
	armor = list(melee = 5, bullet = 40, laser = 40, energy = 44, bomb = 30, bio = 100, rad = 10)//Bulletproof, because, well, sniper.
	siemens_coefficient = 0
	canremove = 0
	flags_inv = HIDEEARS|BLOCKHAIR
	body_parts_covered = HEAD|FACE|EYES

/obj/item/clothing/head/helmet/thallax
	name = "Vindicare helmet"
	desc = "The armoured helmet of a Thallax Warrior."
	icon_state = "vox-stealth"
	armor = list(melee = 8, bullet = 40, laser = 40, energy = 35, bomb = 70, bio = 100, rad = 100)
	siemens_coefficient = 0
	canremove = 0
	flags_inv = HIDEEARS|BLOCKHAIR
	body_parts_covered = HEAD|FACE|EYES

/obj/item/clothing/head/helmet/colonel
	name = "Colonel's Cap"
	desc = "A protective cap worn by an Imperial Guard Colonel."
	icon_state = "hoscap"
	armor = list(melee = 10, bullet = 30, laser = 30, energy = 30, bomb = 40, bio = 100, rad = 100) //Event only.
	siemens_coefficient = 0
	flags_inv = BLOCKHAIR
	body_parts_covered = HEAD|FACE|EYES //For reasons.


/obj/item/clothing/head/helmet/grot
	name = "Tiny hat"
	desc = "A comically small leather hat."
	icon_state = "Grotcap"
	item_state = "Grotcap"
	armor = list(melee = 5, bullet = 8, laser = 5, energy = 35, bomb = 0, bio = 0, rad = 0)

/obj/item/clothing/head/helmet/grot/grccap
	name = "Tiny Commissar's hat"
	desc = "A comically small hat with the GRCs symbol."
	icon_state = "GRCcap"
	item_state = "GRCcap"
	armor = list(melee = 6, bullet = 31, laser = 30, energy = 35, bomb = 50, bio = 70, rad = 50)

/obj/item/clothing/head/helmet/grot/helmet
	name = "Tiny metal helm"
	desc = "A repurposed cooking pot"
	icon_state = "Grothelm"
	item_state = "Grothelm"
	armor = list(melee = 6, bullet = 31, laser = 30, energy = 35, bomb = 50, bio = 70, rad = 50)

/obj/item/clothing/head/helmet/grot/beret
	name = "GRC beret"
	desc = "A beret of a GRC operative."
	icon_state = "Grotcap"
	item_state = "Grotcap"
	armor = list(melee = 5, bullet = 8, laser = 5, energy = 35, bomb = 0, bio = 0, rad = 0)

/obj/item/clothing/head/helmet/necron
	name = "Necron Head"
	desc = "The eerie necrodermis skull of a Necron Warrior."
	icon_state = null
	armor = list(melee = 12, bullet = 40, laser = 40, energy = 44, bomb = 30, bio = 100, rad = 10)
	siemens_coefficient = 0
	canremove = 0
	siemens_coefficient = 0
	unacidable = 1
	canremove = 0
	body_parts_covered = HEAD|FACE|EYES
	species_restricted = list(SPECIES_NECRON)



/obj/item/clothing/head/helmet/deathmark
	name = "Deathmark Head"
	desc = "The eerie necrodermis skull of a Deathmark Assasain."
	icon_state = null
	item_state = "Deathmark"
	armor = list(melee = 12, bullet = 40, laser = 40, energy = 44, bomb = 30, bio = 100, rad = 10)
	siemens_coefficient = 0
	canremove = 0
	siemens_coefficient = 0
	unacidable = 1
	canremove = 0
	body_parts_covered = HEAD|FACE|EYES
	species_restricted = list(SPECIES_NECRON)
*/

/obj/item/clothing/head/helmet/astartes
	min_pressure_protection = 0
	armor_repair_type = /singleton/armor_repair/astartes
	default_quality = QUALITY_MASTERWORK
	name = "Astartes Mark VII Helmet"
	desc = "A Mark VII helm. Its lenses sit deep beneath a heavy ceramite brow."
	icon = 'icons/mob/32x40/hats.dmi'
	item_icons = list(slot_head_str = 'icons/mob/32x40/hats.dmi')
	icon_state = "ultrahelm"
	item_state = "ultrahelm"
	armor = list(
		melee = ARMOR_MELEE_ASTARTES - 1,
		bullet = ARMOR_BALLISTIC_ASTARTES - 1,
		laser = ARMOR_LASER_ASTARTES - 1,
		energy = ARMOR_ENERGY_STRONG - 1,
		bomb = ARMOR_BOMB_RESISTANT - 1,
		bio = ARMOR_BIO_SHIELDED - 1,
		rad = ARMOR_RAD_SHIELDED - 1
	)
	str_requirement = 25
	unacidable = 1
	body_parts_covered = HEAD|FACE|EYES
	flags_inv = HIDEMASK|HIDEEYES|HIDEFACE|HIDEEARS
	cold_protection = HEAD
	min_cold_protection_temperature = SPACE_SUIT_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = SPACE_SUIT_MAX_HEAT_PROTECTION_TEMPERATURE
	species_restricted = list(SPECIES_ASTARTES)
	sales_price = 50

/obj/item/clothing/head/helmet/astartes/bloodangel
	name = "Astartes Mark VII Helmet"
	default_quality = QUALITY_MASTERWORK
	desc = "A red Mark VII helm of the Blood Angels."
	icon_state = "banghelm"
	item_state = "banghelm"
	flags_inv = HIDEMASK|HIDEEYES|HIDEFACE|HIDEEARS

/obj/item/clothing/head/helmet/astartes/bloodangel/lamenter
	name = "Astartes Mark VII Helmet"
	default_quality = QUALITY_MASTERWORK
	desc = "A yellow helm in the colours of the Lamenters."
	icon_state = "lamenterh"
	item_state = "lamenterh"
	flags_inv = HIDEMASK|HIDEEYES|HIDEFACE|HIDEEARS

/obj/item/clothing/head/helmet/astartes/ravenguard
	name = "Astartes Mark VII Helmet"
	default_quality = QUALITY_MASTERWORK
	desc = "A black helm bearing the white raven of the Raven Guard."
	icon_state = "ravhelm"
	item_state = "ravhelm"
	flags_inv = HIDEMASK|HIDEEYES|HIDEFACE|HIDEEARS

/obj/item/clothing/head/helmet/astartes/salamander
	name = "Astartes Mark VII Helmet"
	default_quality = QUALITY_MASTERWORK
	desc = "A green Mark VII helm of the Salamanders."
	icon_state = "salhelm"
	item_state = "salhelm"
	flags_inv = HIDEMASK|HIDEEYES|HIDEFACE|HIDEEARS

/obj/item/clothing/head/helmet/astartes/ultramarine
	name = "Astartes Mark VII Helmet"
	default_quality = QUALITY_MASTERWORK
	desc = "A blue Mark VII helm bearing the omega of the Ultramarines."
	icon_state = "ultrahelm"
	item_state = "ultrahelm"
	flags_inv = HIDEMASK|HIDEEYES|HIDEFACE|HIDEEARS

/obj/item/clothing/head/helmet/astartes/ultramarinenew
	name = "Astartes Mark VII Helmet"
	default_quality = QUALITY_MASTERWORK
	desc = "A blue helm in the livery of the Ultramarines."
	icon_state = "ultrah"
	item_state = "ultrah"
	flags_inv = HIDEMASK|HIDEEYES|HIDEFACE|HIDEEARS

/obj/item/clothing/head/helmet/astartes/nightlord
	name = "Astartes Mark VII Helmet"
	default_quality = QUALITY_MASTERWORK
	desc = "A Night Lords helm in midnight blue."
	icon_state = "nightlordh"
	item_state = "nightlordh"
	flags_inv = HIDEMASK|HIDEEYES|HIDEFACE|HIDEEARS

/obj/item/clothing/head/helmet/astartes/alphalegion
	name = "Astartes Mark VII Helmet"
	default_quality = QUALITY_MASTERWORK
	desc = "A Mark VII helm bearing the hydra of the Alpha Legion."
	icon_state = "alphalegh"
	item_state = "alphalegh"
	flags_inv = HIDEMASK|HIDEEYES|HIDEFACE|HIDEEARS

/obj/item/clothing/head/helmet/astartes/worldbearer
	name = "Astartes Mark VII Helmet"
	default_quality = QUALITY_MASTERWORK
	desc = "The old Legion mark XVII is still legible on this Word Bearers helm."
	icon_state = "worldbh"
	item_state = "worldbh"
	flags_inv = HIDEMASK|HIDEEYES|HIDEFACE|HIDEEARS

/obj/item/clothing/head/helmet/astartes/plaguemarine
	name = "Astartes Mark VII Helmet"
	default_quality = QUALITY_MASTERWORK
	desc = "A Plague Marine's helm. The seals have swollen in their grooves."
	icon_state = "plaguemh"
	item_state = "plaguemh"
	flags_inv = HIDEMASK|HIDEEYES|HIDEFACE|HIDEEARS

/obj/item/clothing/head/helmet/astartes/sergeant
	name = "Astartes Mark VII Helmet"
	default_quality = QUALITY_MASTERWORK
	desc = "A Mark VII helm bearing a sergeant's insignia."

/obj/item/clothing/head/helmet/astartes/sergeant/ravenguard
	name = "Astartes Mark VII Helmet"
	default_quality = QUALITY_MASTERWORK
	desc = "A Raven Guard sergeant's helm crowned with an iron halo."
	icon_state = "ravcap"
	item_state = "ravcap"
	flags_inv = HIDEMASK|HIDEEYES|HIDEFACE|HIDEEARS

/obj/item/clothing/head/helmet/astartes/sergeant/salamander
	name = "Astartes Mark VII Helmet"
	default_quality = QUALITY_MASTERWORK
	desc = "A Salamanders sergeant's helm crowned with an iron halo."
	icon_state = "salcap"
	item_state = "salcap"
	flags_inv = HIDEMASK|HIDEEYES|HIDEFACE|HIDEEARS

/obj/item/clothing/head/helmet/astartes/sergeant/ultramarine
	name = "Astartes Mark VII Helmet"
	default_quality = QUALITY_MASTERWORK
	desc = "An Ultramarines sergeant's helm crowned with an iron halo."
	icon_state = "ultracap"
	item_state = "ultracap"
	flags_inv = HIDEMASK|HIDEEYES|HIDEFACE|HIDEEARS

/obj/item/clothing/head/helmet/astartes/apothecary
	name = "Astartes Mark VII Helmet"
	default_quality = QUALITY_MASTERWORK
	desc = "A white Apothecary's helm with an array of lenses above the visor."
	icon_state = "apohelm"
	item_state = "apohelm"
	flags_inv = HIDEMASK|HIDEEYES|HIDEFACE|HIDEEARS

/obj/item/clothing/head/helmet/astartes/apothecary/ravenguard
	name = "Astartes Mark VII Helmet"
	default_quality = QUALITY_MASTERWORK
	desc = "A Raven Guard Apothecary's helm."
	icon_state = "ravapo"
	item_state = "ravapo"
	flags_inv = HIDEMASK|HIDEEYES|HIDEFACE|HIDEEARS

/obj/item/clothing/head/helmet/astartes/techmarine
	name = "Astartes Mark VII Helmet"
	default_quality = QUALITY_MASTERWORK
	desc = "A red Techmarine's helm with a cluster of optical instruments."
	icon_state = "techhelm"
	item_state = "techhelm"
	flags_inv = HIDEMASK|HIDEEYES|HIDEFACE|HIDEEARS
