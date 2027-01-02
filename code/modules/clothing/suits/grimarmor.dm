//Modular plate carriers
// Base ratings exclude plates, limb guards and the uniform's bodyglove.
/obj/item/clothing/suit/armor/grim
	name = "flak jacket"
	default_quality = QUALITY_AVERAGE
	desc = "A lightweight flak vest with a pocket for a replaceable torso plate."
	icon_state = "pcarrier"
	valid_accessory_slots = list(ACCESSORY_SLOT_INSIGNIA, ACCESSORY_SLOT_ARMOR_CHEST, ACCESSORY_SLOT_ARMOR_ARMS, ACCESSORY_SLOT_ARMOR_LEGS, ACCESSORY_SLOT_ARMOR_STORAGE, ACCESSORY_SLOT_ARMOR_MISC, ACCESSORY_SLOT_CLOAK)
	restricted_accessory_slots = list(ACCESSORY_SLOT_ARMOR_CHEST, ACCESSORY_SLOT_ARMOR_ARMS, ACCESSORY_SLOT_ARMOR_LEGS, ACCESSORY_SLOT_ARMOR_STORAGE, ACCESSORY_SLOT_CLOAK)
	blood_overlay_type = "armor"
	accessories = list(/obj/item/clothing/accessory/armor_plate/paddingheavy)
	flags_inv = CLOTHING_BULKY // DO NOT USE THIS IF YOU DONT KNOW HOW PLATE CARRIER CODE WORKS
	item_flags = ITEM_FLAG_THICKMATERIAL | ITEM_FLAG_INVALID_FOR_CHAMELEON | ITEM_FLAG_AIRTIGHT
	body_parts_covered = FULL_TORSO
	cold_protection = UPPER_TORSO|LOWER_TORSO
	heat_protection = UPPER_TORSO|LOWER_TORSO
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE-200
	slowdown_general = 0.04
	armor = list(
		melee = ARMOR_MELEE_FLAK-1,
		bullet = ARMOR_BALLISTIC_FLAK-2,
		laser = ARMOR_LASER_FLAK-2,
		energy = ARMOR_ENERGY_TEN-6,
		bio = ARMOR_BIO_THIRTY-6,
		rad = ARMOR_RAD_THIRTY-10,
		bomb = ARMOR_BOMB_TEN-8
		)

/obj/item/clothing/suit/armor/grim/toggle
	armor_repair_type = /singleton/armor_repair/cloth
	quality_profile = 0

/obj/item/clothing/suit/armor/grim/light
	accessories = list(/obj/item/clothing/accessory/armor_plate)
	item_flags = ITEM_FLAG_THICKMATERIAL | ITEM_FLAG_INVALID_FOR_CHAMELEON

/obj/item/clothing/suit/armor/grim/medium
	accessories = list(/obj/item/clothing/accessory/armor_plate/flak, /obj/item/clothing/accessory/storage/pouches)
	item_flags = ITEM_FLAG_THICKMATERIAL | ITEM_FLAG_INVALID_FOR_CHAMELEON

// MILITARUM

/obj/item/clothing/suit/armor/grim/cadian
	armor_repair_type = /singleton/armor_repair/flak
	default_quality = QUALITY_AVERAGE
	name = "Cadian pattern flak armour"
	desc = "A Cadian flak vest of the pattern also issued to planetary defence forces."
	icon_state = "farmor"
	item_state = "farmor"
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	max_pressure_protection = SPACE_SUIT_MAX_PRESSURE
	accessories = list(/obj/item/clothing/accessory/armor_plate/flakheavy)
	cold_protection = FULL_TORSO
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE
	slowdown_general = 0.04
	armor = list(
		melee = ARMOR_MELEE_FLAK,
		bullet = ARMOR_BALLISTIC_FLAK-1,
		laser = ARMOR_LASER_FLAK-1,
		energy = ARMOR_ENERGY_TEN,
		bio = ARMOR_BIO_THIRTY,
		rad = ARMOR_RAD_THIRTY+15,
		bomb = ARMOR_BOMB_TEN
	)

/obj/item/clothing/suit/armor/grim/cadian/conscript
	name = "Cadian light flak armour"
	default_quality = QUALITY_AVERAGE
	desc = "A light Cadian flak vest."
	icon_state = "fvest"
	item_state = "fvest"
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	accessories = list(/obj/item/clothing/accessory/armor_plate/flak)
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE-100
	slowdown_general = 0.02
	armor = list(
		melee = ARMOR_MELEE_FLAK-1,
		bullet = ARMOR_BALLISTIC_FLAK-2,
		laser = ARMOR_LASER_FLAK-2,
		energy = ARMOR_ENERGY_TEN-1,
		bio = ARMOR_BIO_THIRTY,
		rad = ARMOR_RAD_THIRTY+10,
		bomb = ARMOR_BOMB_TEN
	)

/obj/item/clothing/suit/armor/grim/cadian/conscript/pdf
	name = "PDF flak armour"
	default_quality = QUALITY_AVERAGE
	desc = "A locally made flak vest bearing the issue stamp of a planetary defence force."
	icon_state = "PDF-T"
	item_state = "PDF-T"

/obj/item/clothing/suit/armor/grim/cadian/conscript/medic
	name = "PDF medicae armour"
	default_quality = QUALITY_AVERAGE
	icon_state = "PDF-MedicT"
	item_state = "PDF-MedicT"

/obj/item/clothing/suit/armor/grim/cadian/conscript/heavy
	name = "PDF heavy armour"
	default_quality = QUALITY_AVERAGE
	icon_state = "PDF-SpecialT"
	item_state = "PDF-SpecialT"
	accessories = list(/obj/item/clothing/accessory/armor_plate/flakheavy)
	slowdown_general = 0.05
	armor = list(
		melee = ARMOR_MELEE_FLAK,
		bullet = ARMOR_BALLISTIC_FLAK-1,
		laser = ARMOR_LASER_FLAK-1,
		energy = ARMOR_ENERGY_TEN,
		bio = ARMOR_BIO_THIRTY,
		rad = ARMOR_RAD_THIRTY+15,
		bomb = ARMOR_BOMB_TEN
	)

/obj/item/clothing/suit/armor/grim/cadian/conscript/captain
	armor_repair_type = /singleton/armor_repair/carapace
	default_quality = QUALITY_GOOD
	name = "PDF captain's armour"
	desc = "A captain's vest bearing the insignia of the planetary defence force."
	icon_state = "PDF-CaptainT"
	item_state = "PDF-CaptainT"
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	w_class = ITEM_SIZE_GARGANTUAN
	accessories = list(/obj/item/clothing/accessory/armor_plate/carapaceheavy)
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE-100
	slowdown_general = 0.05
	armor = list(
		melee = ARMOR_MELEE_CARAPACE-1,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_TEN+10,
		bio = ARMOR_BIO_THIRTY+10,
		rad = ARMOR_RAD_THIRTY+30,
		bomb = ARMOR_BOMB_TEN+15
	)

/obj/item/clothing/suit/armor/grim/cadian/medicae
	name = "Cadian medicae flak armour"
	default_quality = QUALITY_AVERAGE
	desc = "A Cadian flak vest with combat medicae markings on the chest."
	icon_state = "medicae"
	item_state = "medicae"
	max_pressure_protection = SPACE_SUIT_MAX_PRESSURE
	accessories = list(/obj/item/clothing/accessory/armor_plate/flak)

/obj/item/clothing/suit/armor/grim/cadian/heavy
	name = "Cadian heavy flak armour"
	default_quality = QUALITY_AVERAGE
	desc = "A heavy Cadian flak vest."
	icon_state = "fharmor"
	item_state = "fharmor"
	w_class = ITEM_SIZE_GARGANTUAN
	max_pressure_protection = VOIDSUIT_MAX_PRESSURE
	body_parts_covered = LEGS|ARMS|FULL_TORSO // Same as regular Cadian but provides better leg/arm protection.
	accessories = list(/obj/item/clothing/accessory/armor_plate/flakheavy)
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+50
	slowdown_general = 0.055
	armor = list(
		melee = ARMOR_MELEE_FLAK+1,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_TEN+1,
		bio = ARMOR_BIO_THIRTY+5,
		rad = ARMOR_RAD_THIRTY+25,
		bomb = ARMOR_BOMB_TEN+4
	)

// Adapted from scout_cloak by the CM-SS13 Development Team (github.com/cmss13-devs/cmss13, CC BY-SA 3.0).
/obj/item/clothing/accessory/camo_cloak
	name = "olive camo cloak"
	desc = "A mottled field cloak that fastens to the shoulders of a flak vest."
	icon = 'icons/map_project/port/cadian.dmi'
	icon_override = 'icons/map_project/port/cadian.dmi'
	icon_state = "camo_olive"
	slot = ACCESSORY_SLOT_CLOAK

/obj/item/clothing/accessory/camo_cloak/sand
	name = "sand camo cloak"
	icon_state = "camo_sand"

/obj/item/clothing/accessory/camo_cloak/ash
	name = "ash grey camo cloak"
	icon_state = "camo_ash"

/obj/item/clothing/accessory/camo_cloak/snow
	name = "snow camo cloak"
	icon_state = "camo_snow"

/obj/item/clothing/suit/armor/grim/cadian/heavy/support
	name = "reinforced Cadian flak armour"
	default_quality = QUALITY_AVERAGE
	desc = "A heavy Cadian support vest."
	icon = 'icons/map_project/port/cadian.dmi'
	icon_state = "cadian_heavy_obj"
	item_state = "farmor"
	item_state_slots = list(slot_wear_suit_str = "cadian_heavy")
	item_icons = list(slot_wear_suit_str = 'icons/map_project/port/cadian.dmi')

/obj/item/clothing/suit/armor/grim/cadian/officer
	armor_repair_type = /singleton/armor_repair/carapace
	default_quality = QUALITY_GOOD
	name = "Cadian officer's carapace armour"
	desc = "A Cadian officer's coat."
	icon_state = "fharmor"
	item_state = "fharmor"
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	max_pressure_protection = VOIDSUIT_MAX_PRESSURE
	accessories = list(/obj/item/clothing/accessory/armor_plate/carapace)
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+100
	slowdown_general = 0.06
	armor = list(
		melee = ARMOR_MELEE_CARAPACE-1,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_TEN+15,
		bio = ARMOR_BIO_THIRTY+5,
		rad = ARMOR_RAD_THIRTY+25,
		bomb = ARMOR_BOMB_TEN+15
	)

/obj/item/clothing/suit/armor/grim/cadian/carapace
	armor_repair_type = /singleton/armor_repair/carapace
	default_quality = QUALITY_GOOD
	name = "Cadian carapace armour"
	desc = "A Cadian harness for carapace armour."
	icon_state = "fharmor"
	item_state = "fharmor"
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	max_pressure_protection = VOIDSUIT_MAX_PRESSURE
	accessories = list(/obj/item/clothing/accessory/armor_plate/carapaceheavy)
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+100
	slowdown_general = 0.06
	armor = list(
		melee = ARMOR_MELEE_CARAPACE-1,
		bullet = ARMOR_BALLISTIC_FLAK+1,
		laser = ARMOR_LASER_FLAK+1,
		energy = ARMOR_ENERGY_TEN+10,
		bio = ARMOR_BIO_THIRTY+5,
		rad = ARMOR_RAD_THIRTY+25,
		bomb = ARMOR_BOMB_TEN+15
	)

/obj/item/clothing/suit/armor/grim/krieger
	name = "Krieg flak overcoat"
	default_quality = QUALITY_AVERAGE
	cold_protection = FULL_TORSO | LEGS | ARMS
	desc = "A heavy Krieg overcoat made of treated cloth."
	icon_state = "kriegcoat"
	item_state = "kriegcoat"
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	max_pressure_protection = SPACE_SUIT_MAX_PRESSURE
	accessories = list(/obj/item/clothing/accessory/armor_plate/flak)
	min_cold_protection_temperature = T0C - 40
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+80
	slowdown_general = 0.055
	armor = list(
		melee = ARMOR_MELEE_FLAK,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_TEN+2,
		rad = ARMOR_RAD_THIRTY+40,
		bio = ARMOR_BIO_THIRTY+20,
		bomb = ARMOR_BOMB_TEN+10
	)

/obj/item/clothing/suit/armor/grim/krieger/officer
	armor_repair_type = /singleton/armor_repair/carapace
	default_quality = QUALITY_GOOD
	name = "Krieg officer's overcoat"
	desc = "A Krieg officer's wide-cut greatcoat."
	icon_state = "kriegcoat"
	item_state = "kriegcoat"
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	max_pressure_protection = SPACE_SUIT_MAX_PRESSURE
	accessories = list(/obj/item/clothing/accessory/armor_plate/carapace)
	min_cold_protection_temperature = T0C - 40
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+120
	slowdown_general = 0.065 // Light carapace.
	armor = list(
		melee = ARMOR_MELEE_CARAPACE,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_TEN+15,
		rad = ARMOR_RAD_THIRTY+45,
		bio = ARMOR_BIO_THIRTY+25,
		bomb = ARMOR_BOMB_TEN+15
	)


/obj/item/clothing/suit/armor/grim/krieger/grenadier
	armor_repair_type = /singleton/armor_repair/carapace
	default_quality = QUALITY_GOOD
	name = "Krieg grenadier overcoat"
	desc = "A Krieg grenadier's overcoat with a reinforced harness."
	icon_state = "grencoat"
	item_state = "grencoat"
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	max_pressure_protection = VOIDSUIT_MAX_PRESSURE
	w_class = ITEM_SIZE_GARGANTUAN
	accessories = list(/obj/item/clothing/accessory/armor_plate/carapaceheavy)
	min_cold_protection_temperature = T0C - 40
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+120
	slowdown_general = 0.04 // With the heavy plate, matches the line infantry coat.
	armor = list(
		melee = ARMOR_MELEE_CARAPACE,
		bullet = ARMOR_BALLISTIC_FLAK+1,
		laser = ARMOR_LASER_FLAK+1,
		energy = ARMOR_ENERGY_TEN+20,
		rad = ARMOR_RAD_THIRTY+55,
		bio = ARMOR_BIO_THIRTY+35,
		bomb = ARMOR_BOMB_TEN+20
	)

/obj/item/clothing/suit/armor/grim/mordian
	name = "Mordian patrol jacket"
	default_quality = QUALITY_AVERAGE
	desc = "A blue patrol jacket of the Mordian Iron Guard."
	icon_state = "MordianC"
	item_state = "MordianC"
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	accessories = list(/obj/item/clothing/accessory/armor_plate/flaklamellar) // Flak Padding. lighter and weaker.
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE
	slowdown_general = 0.025
	armor = list(
		melee = ARMOR_MELEE_FLAK-1,
		bullet = ARMOR_BALLISTIC_FLAK-1,
		laser = ARMOR_LASER_FLAK-1,
		energy = ARMOR_ENERGY_TEN-1,
		bio = ARMOR_BIO_THIRTY,
		rad = ARMOR_RAD_THIRTY+10,
		bomb = ARMOR_BOMB_TEN
		)

/obj/item/clothing/suit/armor/grim/mordian/sergeant
	armor_repair_type = /singleton/armor_repair/carapace
	default_quality = QUALITY_GOOD
	name = "Mordian carapace jacket"
	desc = "A Mordian sergeant's dress jacket."
	icon_state = "MordianC"
	item_state = "MordianCsergeant"
	accessories = list(/obj/item/clothing/accessory/armor_plate/carapace)
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+50
	slowdown_general = 0.035
	armor = list(
		melee = ARMOR_MELEE_FLAK,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_TEN+5,
		bio = ARMOR_BIO_THIRTY+5,
		rad = ARMOR_RAD_THIRTY+20,
		bomb = ARMOR_BOMB_TEN+5
		)

/obj/item/clothing/suit/armor/grim/valhallan
	name = "Valhallan flak overcoat"
	default_quality = QUALITY_AVERAGE
	cold_protection = FULL_TORSO | LEGS | ARMS
	desc = "A Valhallan Ice Warrior's greatcoat made of thick wool."
	icon_state = "valarmor"
	item_state = "valarmor"
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	max_pressure_protection = SPACE_SUIT_MAX_PRESSURE
	accessories = list(/obj/item/clothing/accessory/armor_plate/flaklamellar)
	min_cold_protection_temperature = T0C - 80
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE-200 // No good at heat.
	slowdown_general = 0.04
	armor = list(
		melee = ARMOR_MELEE_FLAK,
		bullet = ARMOR_BALLISTIC_FLAK-1,
		laser = ARMOR_LASER_FLAK+1,
		energy = ARMOR_ENERGY_TEN,
		rad = ARMOR_RAD_THIRTY+15,
		bio = ARMOR_BIO_THIRTY,
		bomb = ARMOR_BOMB_TEN-5
	)


/obj/item/clothing/suit/armor/grim/valhallan/medicae
	name = "Valhallan medicae overcoat"
	default_quality = QUALITY_AVERAGE
	desc = "A light insulated overcoat with the markings of a Valhallan combat medicae."
	icon_state = "mvalarmor"
	item_state = "mvalarmor"

/obj/item/clothing/suit/armor/grim/valhallan/officer
	armor_repair_type = /singleton/armor_repair/carapace
	default_quality = QUALITY_GOOD
	name = "Valhallan carapace overcoat"
	desc = "A Valhallan officer's winter coat."
	accessories = list(/obj/item/clothing/accessory/armor_plate/carapace)
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	slowdown_general = 0.06
	armor = list(
		melee = ARMOR_MELEE_CARAPACE,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK+1,
		energy = ARMOR_ENERGY_TEN+10,
		bio = ARMOR_BIO_THIRTY+25,
		rad = ARMOR_RAD_THIRTY+5,
		bomb = ARMOR_BOMB_TEN+5
	)

/obj/item/clothing/suit/armor/grim/maccabian
	armor_repair_type = /singleton/armor_repair/carapace
	default_quality = QUALITY_GOOD
	name = "Maccabian carapace armour"
	desc = "A Janissary's carapace harness. The smell of anointing oil has worked deep into the straps."
	icon_state = "M_Armor-Icon"
	item_state = "M_Armor-Icon"
	w_class = ITEM_SIZE_GARGANTUAN
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	max_pressure_protection = LIGHT_RIG_MAX_PRESSURE
	accessories = list(/obj/item/clothing/accessory/armor_plate/carapace)
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+120 // Maccabian carapace is like a space suit.
	slowdown_general = 0.065
	armor = list(
		melee = ARMOR_MELEE_CARAPACE,
		bullet = ARMOR_BALLISTIC_CARAPACE,
		laser = ARMOR_LASER_CARAPACE,
		energy = ARMOR_ENERGY_TEN+10,
		rad = ARMOR_RAD_THIRTY+35,
		bio = ARMOR_BIO_THIRTY+15,
		bomb = ARMOR_BOMB_TEN+5
	)

/obj/item/clothing/suit/armor/grim/maccabian/shock
	accessories = list(/obj/item/clothing/accessory/armor_plate/carapaceheavy)

/obj/item/clothing/suit/armor/grim/maccabian/sergeant
	name = "Maccabian sergeant's carapace armour"
	default_quality = QUALITY_GOOD
	desc = "A carapace harness bearing the rank of a Maccabian sergeant."
	icon_state = "M_SArmor-Icon"
	item_state = "M_SArmor-Icon"
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	max_pressure_protection = LIGHT_RIG_MAX_PRESSURE
	accessories = list(/obj/item/clothing/accessory/armor_plate/carapacemaster)
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+120
	slowdown_general = 0.075
	armor = list(
		melee = ARMOR_MELEE_CARAPACE+1,
		bullet = ARMOR_BALLISTIC_CARAPACE+1,
		laser = ARMOR_LASER_CARAPACE+1,
		energy = ARMOR_ENERGY_TEN+15,
		rad = ARMOR_RAD_THIRTY+45,
		bio = ARMOR_BIO_THIRTY+25,
		bomb = ARMOR_BOMB_TEN+15
	)

/obj/item/clothing/suit/armor/grim/catachan
	name = "Catachan flak vest"
	default_quality = QUALITY_AVERAGE
	desc = "A Catachan flak vest cut well clear of the shoulders."
	icon_state = "Catachan_Vest"
	item_state = "Catachan_Vest"
	body_parts_covered = FULL_TORSO
	accessories = list(/obj/item/clothing/accessory/armor_plate/carapace)
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE
	slowdown_general = 0
	armor = list(
		melee = ARMOR_MELEE_FLAK-1,
		bullet = ARMOR_BALLISTIC_FLAK-1,
		laser = ARMOR_LASER_FLAK-1,
		energy = ARMOR_ENERGY_TEN-2,
		rad = ARMOR_RAD_THIRTY,
		bio = ARMOR_BIO_THIRTY,
		bomb = ARMOR_BOMB_TEN
	)

/obj/item/clothing/suit/armor/grim/catachan/sergeant
	name = "Catachan sergeant's flak vest"
	default_quality = QUALITY_AVERAGE
	desc = "A reinforced jungle vest with a sergeant's stripes sewn to the breast."
	body_parts_covered = FULL_TORSO
	accessories = list(/obj/item/clothing/accessory/armor_plate/carapacemaster)

/obj/item/clothing/suit/armor/grim/commissar
	armor_repair_type = /singleton/armor_repair/carapace
	default_quality = QUALITY_GOOD
	name = "commissar's greatcoat"
	desc = "A commissar's greatcoat."
	icon_state = "commissar4"
	item_state = "commissar4"
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	accessories = list(/obj/item/clothing/accessory/armor_plate/carapacemaster) // There's only a handful of commissar's to a regiment. They get the good stuff.
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+60
	slowdown_general = 0.075 // Commissar's aren't fast.
	armor = list(
		melee = ARMOR_MELEE_CARAPACE+1,
		bullet = ARMOR_BALLISTIC_FLAK+1,
		laser = ARMOR_LASER_FLAK+1,
		energy = ARMOR_ENERGY_TEN+20,
		bio = ARMOR_BIO_THIRTY+25,
		rad = ARMOR_RAD_THIRTY+35,
		bomb = ARMOR_BOMB_TEN+15
	)

/obj/item/clothing/suit/armor/grim/commissar/krieg
	name = "commissar's breastplate"
	default_quality = QUALITY_GOOD
	desc = "A commissar's coat cut in the style of a Krieg officer's greatcoat."
	icon_state = "Kriegissarplate"
	item_state = "Kriegissarplate"
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+120
	slowdown_general = 0.065
	armor = list(
		melee = ARMOR_MELEE_CARAPACE,
		bullet = ARMOR_BALLISTIC_FLAK+1,
		laser = ARMOR_LASER_FLAK+1,
		energy = ARMOR_ENERGY_TEN+15,
		rad = ARMOR_RAD_THIRTY+25,
		bio = ARMOR_BIO_THIRTY+15,
		bomb = ARMOR_BOMB_TEN+15
	)

/obj/item/clothing/suit/armor/grim/commissar/catachan
	name = "commissar's trench jacket"
	default_quality = QUALITY_GOOD
	desc = "A commissar's coat cut short for jungle service."
	icon_state = "catacommissar"
	item_state = "catacommissar"

/obj/item/clothing/suit/armor/grim/commissar/mordian
	armor_repair_type = /singleton/armor_repair/cloth
	default_quality = QUALITY_AVERAGE
	name = "commissar's dress formals"
	desc = "A Mordian commissar's dress uniform. Even the spacing of the buttons is laid down in regulations."
	icon_state = "MordianC"
	item_state = "MordianCsergeant"

/obj/item/clothing/suit/armor/stormtrooper
	min_pressure_protection = 0
	cold_protection = FULL_TORSO | FULL_ARMS | FULL_LEGS
	armor_repair_type = /singleton/armor_repair/carapace
	default_quality = QUALITY_GOOD
	name = "stormtrooper's carapace armour"
	desc = "Heavy carapace plate issued to the storm troopers of the Inquisition."
	icon_state = "i-Stormtrooper Armor"
	item_state = "i-Stormtrooper Armor"
	w_class = ITEM_SIZE_GARGANTUAN
	max_pressure_protection = LIGHT_RIG_MAX_PRESSURE
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS
	slowdown_general = 0.14
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+120
	armor = list(
		melee = ARMOR_MELEE_CARAPACE,
		bullet = ARMOR_BALLISTIC_CARAPACE+2,
		laser = ARMOR_LASER_CARAPACE+2,
		energy = ARMOR_ENERGY_TEN+16,
		rad = ARMOR_RAD_THIRTY+45,
		bio = ARMOR_BIO_THIRTY+25,
		bomb = ARMOR_BOMB_THIRTY+5
		)

/obj/item/clothing/suit/armor/stormtrooper/scion
	name = "Tempestus scion's carapace armour"
	default_quality = QUALITY_GOOD
	desc = "A fitted suit of carapace armour bearing the insignia of the Militarum Tempestus."
	icon_state = "ScionArmour"
	item_state = "ScionArmour"
	armor = list(
		melee = ARMOR_MELEE_CARAPACE-1,
		bullet = ARMOR_BALLISTIC_CARAPACE+1,
		laser = ARMOR_LASER_CARAPACE+1,
		energy = ARMOR_ENERGY_TEN+15,
		rad = ARMOR_RAD_THIRTY+45,
		bio = ARMOR_BIO_THIRTY+25,
		bomb = ARMOR_BOMB_THIRTY+5
		)

/obj/item/clothing/suit/armor/grim/cadian/officer_formal
	name = "Militarum officer's coat"
	default_quality = QUALITY_AVERAGE
	desc = "A Guard officer's formal coat."
	icon_state = "officertanjacket"
	item_state = "officertanjacket"
	accessories = list(/obj/item/clothing/accessory/armor_plate/carapace)
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	armor = list(
		melee = ARMOR_MELEE_CARAPACE-1,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_TEN+10,
		bomb = ARMOR_BOMB_TEN+15,
		rad = ARMOR_RAD_THIRTY+10,
		bio = ARMOR_BIO_THIRTY+10
	)
	slowdown_general = 0.045

/obj/item/clothing/suit/armor/kasrkin
	min_pressure_protection = 0
	cold_protection = FULL_TORSO | FULL_ARMS | FULL_LEGS
	armor_repair_type = /singleton/armor_repair/carapace
	default_quality = QUALITY_GOOD
	name = "Kasrkin carapace"
	desc = "A suit of carapace plate fitted to a Cadian Kasrkin."
	icon_state = "kasrkinarmor"
	item_state = "kasrkinarmor"
	w_class = ITEM_SIZE_GARGANTUAN
	max_pressure_protection = LIGHT_RIG_MAX_PRESSURE
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS
	slowdown_general = 0.14
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+120
	armor = list(
		melee = ARMOR_MELEE_CARAPACE-1, // No wasted weight on melee protection for Stormtroopers.
		bullet = ARMOR_BALLISTIC_CARAPACE+1,
		laser = ARMOR_LASER_CARAPACE+1,
		energy = ARMOR_ENERGY_TEN+15,
		rad = ARMOR_RAD_THIRTY+45,
		bio = ARMOR_BIO_THIRTY+25,
		bomb = ARMOR_BOMB_THIRTY+5
		)

//// MAGISTRATUM
//// MAGISTRATUM
//// MAGISTRATUM
/obj/item/clothing/suit/armor/grim/bountyhunter
	name = "bounty hunter's armour"
	default_quality = QUALITY_AVERAGE
	desc = "A bounty hunter's harness. The straps have been let out and taken in again several times."
	icon_state = "valhalla"
	item_state = "valhalla"
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	accessories = list(/obj/item/clothing/accessory/armor_plate/flak)
	slowdown_general = 0.025
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+200
	armor = list(
		melee = ARMOR_MELEE_FLAK-1,
		bullet = ARMOR_BALLISTIC_FLAK-1,
		laser = ARMOR_LASER_FLAK-2,
		energy = ARMOR_ENERGY_TEN-2,
		rad = ARMOR_RAD_THIRTY+15, // patrols sewers and underhives
		bio = ARMOR_BIO_THIRTY+5,
		bomb = ARMOR_BOMB_TEN-2
		)

/obj/item/clothing/suit/armor/enforcer_sgt
	armor_repair_type = /singleton/armor_repair/carapace
	default_quality = QUALITY_GOOD
	name = "enforcer's carapace armour"
	desc = "A deck enforcer's heavy carapace vest with a reinforced breastplate."
	icon_state = "MarshalArmor"
	item_state = "MarshalArmor"
	w_class = ITEM_SIZE_GARGANTUAN
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS
	max_pressure_protection = LIGHT_RIG_MAX_PRESSURE
	slowdown_general = 0.14
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+400
	armor = list(
		melee = ARMOR_MELEE_CARAPACE,
		bullet = ARMOR_BALLISTIC_CARAPACE+1,
		laser = ARMOR_LASER_CARAPACE+1,
		energy = ARMOR_ENERGY_TEN+20,
		rad = ARMOR_RAD_THIRTY+45,
		bio = ARMOR_BIO_THIRTY+35,
		bomb = ARMOR_BOMB_THIRTY
		)

/obj/item/clothing/suit/armor/enforcer2
	armor_repair_type = /singleton/armor_repair/flak
	default_quality = QUALITY_AVERAGE
	name = "enforcer's flak armour"
	desc = "Heavy blue flak armour of the sort worn on patrol aboard voidships."
	icon_state = "PalaniteArmor"
	item_state = "PalaniteArmor"
	w_class = ITEM_SIZE_GARGANTUAN
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS
	max_pressure_protection = VOIDSUIT_MAX_PRESSURE
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+300
	slowdown_general = 0.08
	armor = list(
		melee = ARMOR_MELEE_FLAK,
		bullet = ARMOR_BALLISTIC_FLAK+1,
		laser = ARMOR_LASER_FLAK+1,
		energy = ARMOR_ENERGY_TEN+10,
		bio = ARMOR_BIO_THIRTY+28,
		rad = ARMOR_RAD_THIRTY+35,
		bomb = ARMOR_BOMB_TEN+8
		)

/obj/item/clothing/suit/armor/grim/enforcer
	name = "enforcer patrol jacket"
	default_quality = QUALITY_AVERAGE
	desc = "A black patrol jacket."
	icon_state = "enforcercoat"
	item_state = "enforcercoat"
	body_parts_covered = ARMS|FULL_TORSO
	accessories = list(/obj/item/clothing/accessory/armor_plate/flak)
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+300
	slowdown_general = 0.035
	armor = list(
		melee = ARMOR_MELEE_FLAK-1,
		bullet = ARMOR_BALLISTIC_FLAK-1,
		laser = ARMOR_LASER_FLAK-1,
		energy = ARMOR_ENERGY_TEN-1,
		rad = ARMOR_RAD_THIRTY+10,
		bio = ARMOR_BIO_THIRTY+5,
		bomb = ARMOR_BOMB_TEN
	)

/obj/item/clothing/suit/armor/grim/enforcer/sergeant
	armor_repair_type = /singleton/armor_repair/carapace
	default_quality = QUALITY_GOOD
	name = "enforcer's patrol jacket"
	desc = "An enforcer's black flak jacket, cut short at the waist to clear a duty belt."
	icon_state = "enforcercoat"
	item_state = "enforcercoat"
	body_parts_covered = ARMS|FULL_TORSO
	slowdown_general = 0.055
	accessories = list(/obj/item/clothing/accessory/armor_plate/carapaceheavy) // Heavy cheaper plates. Marshals can't have two sets of masterwork.
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+400
	armor = list(
		melee = ARMOR_MELEE_CARAPACE-1,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_TEN,
		rad = ARMOR_RAD_THIRTY+15,
		bio = ARMOR_BIO_THIRTY+10,
		bomb = ARMOR_BOMB_TEN+5,
	)

/obj/item/clothing/suit/armor/arbitrator
	armor_repair_type = /singleton/armor_repair/carapace
	default_quality = QUALITY_GOOD
	name = "arbitrator's carapace armour"
	desc = "An Arbitrator's heavy carapace armour. The rigid plates overlap at the sides of the chest."
	icon_state = "Judge"
	item_state = "Judge"
	w_class = ITEM_SIZE_GARGANTUAN
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS
	max_pressure_protection = LIGHT_RIG_MAX_PRESSURE
	slowdown_general = 0.15
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+500
	armor = list(
		melee = ARMOR_MELEE_CARAPACE+1,
		bullet = ARMOR_BALLISTIC_CARAPACE+2,
		laser = ARMOR_LASER_CARAPACE+2,
		energy = ARMOR_ENERGY_TEN+16,
		rad = ARMOR_RAD_THIRTY+35,
		bio = ARMOR_BIO_THIRTY+25,
		bomb = ARMOR_BOMB_THIRTY+5
		)


/obj/item/clothing/suit/armor/grim/storage/hooded/mechanicus
	quality_profile = QUALITY_ARMOUR
	default_quality = QUALITY_AVERAGE

/obj/item/clothing/suit/armor/grim/storage/hooded/mechanicus/on_update_icon()
	return

// MECHANICUS
/obj/item/clothing/suit/armor/grim/storage/hooded/mechanicus/bondsman
	armor_repair_type = /singleton/armor_repair/carapace
	default_quality = QUALITY_GOOD
	name = "Mechanicus hazard suit"
	desc = "A heavy Mechanicus suit of chemically treated cloth for work in toxic environments."
	icon_state = "MineWorkerS"
	item_state = "MineWorkerS"
	w_class = ITEM_SIZE_GARGANTUAN
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	accessories = list(/obj/item/clothing/accessory/armor_plate/mechplate)
	max_pressure_protection = VOIDSUIT_MAX_PRESSURE
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+100
	slowdown_general = 0.055
	action_button_name = "Toggle Hood"
	hoodtype = /obj/item/clothing/head/hardhat/bondsman
	armor = list(
		melee = ARMOR_MELEE_FLAK,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_TEN+10,
		bio = ARMOR_BIO_THIRTY+20,
		rad = ARMOR_RAD_THIRTY+30,
		bomb = ARMOR_BOMB_TEN+15
		)
/obj/item/clothing/head/hardhat/bondsman // hardhats have light toggle code
	armor_repair_type = /singleton/armor_repair/carapace
	name = "hazard helmet"
	desc = "A heavy hood and filtration mask with carapace panels to protect the face from burns."
	icon_state = "MineWorkerH"
	item_state = "MineWorkerH"
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+200
	max_pressure_protection = VOIDSUIT_MAX_PRESSURE
	slowdown_general = 0.005
	disorientation = 0.5
	armor = list(
		melee = ARMOR_MELEE_FLAK-1,
		bullet = ARMOR_BALLISTIC_FLAK-1,
		laser = ARMOR_LASER_FLAK-1,
		energy = ARMOR_ENERGY_TEN,
		bio = ARMOR_BIO_THIRTY+20,
		rad = ARMOR_RAD_THIRTY+30,
		bomb = ARMOR_BOMB_TEN+5
		)

/obj/item/clothing/suit/armor/grim/storage/hooded/techpriest
	armor_repair_type = /singleton/armor_repair/cloth
	quality_profile = QUALITY_ARMOUR
	default_quality = QUALITY_AVERAGE
	name = "Tech-Priest robes"
	desc = "Red robes of Mars with embroidered cogwheels and slits for mechadendrites."
	icon_state = "Mars_Engineseer"
	item_state = "Mars_Engineseer"
	canremove = 1
	unacidable = 1
	item_flags = ITEM_FLAG_INVALID_FOR_CHAMELEON
	accessories = null
	min_pressure_protection = null
	cold_protection = 0
	heat_protection = 0
	w_class = ITEM_SIZE_GARGANTUAN
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	flags_inv = HIDEMASK|HIDEEARS|BLOCKHAIR|CLOTHING_BULKY
	slowdown_general = 0.08
	action_button_name = "Toggle Hood"
	hoodtype = /obj/item/clothing/head/techhood
	armor = list(melee = 1, bullet = 1, laser = 1)

/obj/item/clothing/suit/armor/grim/storage/hooded/techpriest/on_update_icon()
	return

/obj/item/clothing/head/techhood
	name = "Tech-Priest hood"
	desc = "A blood-red hood embroidered with the cog and skull of the Adeptus Mechanicus."
	icon_state = "Mars_Engineseer_Hood"
	item_state = "Mars_Engineseer_Hood"
	slowdown_general = 0.004
	body_parts_covered = HEAD|FACE|EYES
	flags_inv = HIDEEARS | BLOCKHAIR
	armor = list(melee = 1, bullet = 1, laser = 1)

/obj/item/clothing/suit/armor/grim/storage/hooded/techpriest/ryza
	name = "Tech-Priest robes"
	default_quality = QUALITY_AVERAGE
	desc = "Dark orange robes of Ryza, their hems stained with forge soot."
	icon_state = "Ryza_Engineseer"
	item_state = "Ryza_Engineseer"
	hoodtype = /obj/item/clothing/head/techhood/ryza
/obj/item/clothing/head/techhood/ryza
	icon_state = "Ryza_Engineseer_Hood"
	item_state = "Ryza_Engineseer_Hood"

/obj/item/clothing/suit/armor/grim/storage/hooded/techpriest/stygies
	name = "Tech-Priest robes"
	default_quality = QUALITY_AVERAGE
	desc = "Black robes of Stygies VIII with a high, folded collar."
	icon_state = "Stygies8_Engineseer"
	item_state = "Stygies8_Engineseer"
	hoodtype = /obj/item/clothing/head/techhood/stygies
/obj/item/clothing/head/techhood/stygies
	icon_state = "Stygies8_Engineseer_Hood"
	item_state = "Stygies8_Engineseer_Hood"

/obj/item/clothing/suit/armor/grim/storage/hooded/techpriest/metalica
	name = "Tech-Priest robes"
	default_quality = QUALITY_AVERAGE
	desc = "White robes of Metalica edged in polished metal."
	icon_state = "Metalica_Engineseer"
	item_state = "Metalica_Engineseer"
	hoodtype = /obj/item/clothing/head/techhood/metalica
/obj/item/clothing/head/techhood/metalica
	icon_state = "Metalica_Engineseer_Hood"
	item_state = "Metalica_Engineseer_Hood"

/obj/item/clothing/head/hardhat/techpriest
	armor_repair_type = /singleton/armor_repair/cloth
	abstract_type = /obj/item/clothing/head/hardhat/techpriest
	name = "Magos hood"
	desc = "A heavy cowl with a lamp set into the brow."
	heat_protection = 0
	max_pressure_protection = null
	slowdown_general = 0.004
	disorientation = 1 // Tech priests dont do melee.
	brightness_on = 6
	unacidable = 1
	canremove = 1
	armor = list(melee = 1, bullet = 1, laser = 1)
	flags_inv = BLOCKHAIR|HIDEEARS|HIDEEYES|CLOTHING_BULKY
	flash_protection = FLASH_PROTECTION_MAJOR

/obj/item/clothing/suit/armor/grim/mechanicus/biologis
	armor_repair_type = /singleton/armor_repair/cloth
	default_quality = QUALITY_AVERAGE
	name = "Biologis robes"
	desc = "Deep red robes of a Magos Biologis, with a split mantle and a pale, pleated hem."
	icon_state = "genetor"
	item_state = "genetor"
	canremove = 1
	unacidable = 1
	item_flags = ITEM_FLAG_INVALID_FOR_CHAMELEON
	accessories = null
	min_pressure_protection = null
	cold_protection = 0
	heat_protection = 0
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	slowdown_general = 0.08
	armor = list(melee = 1, bullet = 1, laser = 1)
/obj/item/clothing/head/hardhat/techpriest/biologis
	name = "Biologis hood"
	desc = "An ancient cowl covering a heavily augmented face."
	icon_state = "genetor"
	item_state = "genetor"
	disorientation = 0 // Magos ignores disorientation. They are one with the machine spirit.

/obj/item/clothing/suit/armor/grim/mechanicus/magos
	armor_repair_type = /singleton/armor_repair/cloth
	default_quality = QUALITY_AVERAGE
	name = "Magos robes"
	desc = "Heavy robes of a Magos Explorator. A split mantle falls over layers of dark crimson cloth."
	icon_state = "magos"
	item_state = "magos"
	canremove = 1
	unacidable = 1
	item_flags = ITEM_FLAG_INVALID_FOR_CHAMELEON
	accessories = null
	min_pressure_protection = null
	cold_protection = 0
	heat_protection = 0
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	slowdown_general = 0.08
	armor = list(melee = 1, bullet = 1, laser = 1)
/obj/item/clothing/head/hardhat/techpriest/magos
	name = "Explorator hood"
	icon_state = "magoshelm"
	item_state = "magoshelm"
	slowdown_general = 0.004
	disorientation = 0 // Magos ignores disorientation. They are one with the machine spirit.

/obj/item/clothing/suit/armor/grim/storage/hooded/skitarii
	armor_repair_type = /singleton/armor_repair/carapace
	quality_profile = QUALITY_ARMOUR
	default_quality = QUALITY_GOOD
	name = "Skitarii exoskeleton"
	desc = "An armoured Skitarii frame. The robes are split to clear the joints of the exoskeleton."
	icon_state = "skitsuit"
	item_state = "skitsuit"
	w_class = ITEM_SIZE_GARGANTUAN
	canremove = 1
	unacidable = 1
	body_parts_covered = LEGS|FEET|ARMS|HANDS|FULL_TORSO
	accessories = list(/obj/item/clothing/accessory/armor_plate/carapace)
	max_pressure_protection = LIGHT_RIG_MAX_PRESSURE
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE +550
	slowdown_general = 0.07 // Skitarii get superior armor stats to tech priests and slowdown since they're engineered to be combat units. Tech priests aren't designed for that.
	armor = list(
		melee = ARMOR_MELEE_CARAPACE,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_TEN+20,
		rad = ARMOR_RAD_FIFTY+48,
		bio = ARMOR_BIO_FIFTY+48,
		bomb = ARMOR_BOMB_TEN+10
		)
	action_button_name = "Toggle Hood"
	hoodtype = /obj/item/clothing/head/skithood
/obj/item/clothing/head/skithood
	armor_repair_type = /singleton/armor_repair/carapace
	name = "Skitarii hood"
	desc = "A red hood bearing the embroidered cog of Mars."
	icon_state = "skithood"
	item_state = "skithood"
	max_pressure_protection = LIGHT_RIG_MAX_PRESSURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+650
	slowdown_general = 0.004
	body_parts_covered = HEAD|FACE|EYES
	flags_inv = HIDEEARS | BLOCKHAIR
	armor = list(
		melee = ARMOR_MELEE_CARAPACE,
		bullet = ARMOR_BALLISTIC_CARAPACE,
		laser = ARMOR_LASER_CARAPACE,
		energy = ARMOR_ENERGY_TEN+20,
		rad = ARMOR_RAD_FIFTY+48,
		bio = ARMOR_BIO_FIFTY+48,
		bomb = ARMOR_BOMB_TEN+10
		)
/obj/item/clothing/suit/armor/grim/storage/hooded/stalker
	armor_repair_type = /singleton/armor_repair/carapace
	quality_profile = QUALITY_ARMOUR
	default_quality = QUALITY_GOOD
	name = "ruststalker exoskeleton"
	desc = "A Ruststalker's articulated armour with a faint metallic sheen."
	icon_state = "skitsuit"
	item_state = "skitsuit"
	canremove = 1
	unacidable = 1
	body_parts_covered = LEGS|FEET|ARMS|HANDS|FULL_TORSO
	accessories = list(/obj/item/clothing/accessory/armor_plate/carapace)
	max_pressure_protection = LIGHT_RIG_MAX_PRESSURE
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE +600
	slowdown_general = 0.055
	armor = list(
		melee = ARMOR_MELEE_CARAPACE-1,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_TEN+10,
		rad = ARMOR_RAD_FIFTY+48,
		bio = ARMOR_BIO_FIFTY+48,
		bomb = ARMOR_BOMB_TEN+5
		)
	action_button_name = "Toggle Hood"
	hoodtype = /obj/item/clothing/head/rusthood
/obj/item/clothing/head/rusthood
	armor_repair_type = /singleton/armor_repair/carapace
	name = "ruststalker hood"
	desc = "A metallic sheen runs through the weave of this Ruststalker's hood."
	icon_state = "skithood"
	item_state = "skithood"
	body_parts_covered = HEAD|FACE|EYES
	flags_inv = HIDEEARS | BLOCKHAIR
	max_pressure_protection = LIGHT_RIG_MAX_PRESSURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+700
	slowdown_general = 0.004
	armor = list(
		melee = ARMOR_MELEE_CARAPACE-1,
		bullet = ARMOR_BALLISTIC_CARAPACE-1,
		laser = ARMOR_LASER_CARAPACE-1,
		energy = ARMOR_ENERGY_TEN+10,
		rad = ARMOR_RAD_FIFTY+48,
		bio = ARMOR_BIO_FIFTY+48,
		bomb = ARMOR_BOMB_TEN+5
		)

/obj/item/clothing/suit/armor/grim/storage/hooded/vanguard
	armor_repair_type = /singleton/armor_repair/carapace
	quality_profile = QUALITY_ARMOUR
	default_quality = QUALITY_GOOD
	name = "vanguard exoskeleton"
	desc = "An armoured frame worn by the Skitarii Vanguard."
	icon_state = "rig-hazardhardsuit"
	item_state = "rig-hazardhardsuit"
	canremove = 1
	unacidable = 1
	body_parts_covered = LEGS|FEET|ARMS|HANDS|FULL_TORSO
	accessories = list(/obj/item/clothing/accessory/armor_plate/carapaceheavy)
	max_pressure_protection = LIGHT_RIG_MAX_PRESSURE
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE +700
	slowdown_general = 0.08
	armor = list(
		melee = ARMOR_MELEE_CARAPACE-1,
		bullet = ARMOR_BALLISTIC_FLAK+1,
		laser = ARMOR_LASER_FLAK+1,
		energy = ARMOR_ENERGY_TEN+20,
		rad = ARMOR_RAD_FIFTY+48,
		bio = ARMOR_BIO_FIFTY+48,
		bomb = ARMOR_BOMB_TEN+10
		)
	action_button_name = "Toggle Hood"
	hoodtype = /obj/item/clothing/head/vanhelm

/obj/item/clothing/suit/armor/grim/storage/hooded/vanguard/on_update_icon()
	return

/obj/item/clothing/head/vanhelm
	armor_repair_type = /singleton/armor_repair/carapace
	name = "vanguard helmet"
	desc = "A Vanguard helm etched with minute lines of Mechanicus script."
	icon_state = "rghelmet2"
	item_state = "rghelmet2"
	body_parts_covered = HEAD|FACE|EYES
	flags_inv = HIDEEARS | BLOCKHAIR
	max_pressure_protection = LIGHT_RIG_MAX_PRESSURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+800
	slowdown_general = 0.006
	disorientation = 0.5
	armor = list(
		melee = ARMOR_MELEE_CARAPACE,
		bullet = ARMOR_BALLISTIC_CARAPACE+1,
		laser = ARMOR_LASER_CARAPACE+1,
		energy = ARMOR_ENERGY_TEN+20,
		rad = ARMOR_RAD_FIFTY+48,
		bio = ARMOR_BIO_FIFTY+48,
		bomb = ARMOR_BOMB_TEN+10
		)


/obj/item/clothing/suit/armor/servitor
	armor_repair_type = /singleton/armor_repair/metal
	default_quality = QUALITY_AVERAGE
	name = "servitor's exoskeleton"
	desc = "An armoured servitor frame. A tangle of severed cables hangs from the spinal mount."
	icon_state = "servitor_robe"
	item_state = "servitor_robe" // to-do. make some servitor guns and a heavier combat version of this plating.
	canremove = 0
	w_class = ITEM_SIZE_GARGANTUAN
	unacidable = 1
	body_parts_covered = FULL_BODY
	max_pressure_protection = RIG_MAX_PRESSURE
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE +1600 // Really highlights why servitors are used by the mechanicus.
	slowdown_general = 0.21
	armor = list(
		melee = ARMOR_MELEE_CARAPACE,
		bullet = ARMOR_BALLISTIC_POWER_ARMOUR, // In the books killing a servitor is like trying to blow up a chimera.
		laser = ARMOR_LASER_POWER_ARMOUR,
		energy = ARMOR_ENERGY_TEN+20,
		rad = ARMOR_RAD_FIFTY+48,
		bio = ARMOR_BIO_FIFTY+48,
		bomb = ARMOR_BOMB_TEN+10
		)

/obj/item/clothing/suit/armor/servitor/janitor
	icon_state = "servitor_robe2"
	item_state = "servitor_robe2"

// SS13 PLATE SYSTEMS
// SS13 PLATE SYSTEMS

/obj/item/clothing/suit/armor/grim/blue
	name = "blue plate carrier"
	default_quality = QUALITY_AVERAGE
	desc = "A lightweight blue flak vest with a pocket for a replaceable torso plate."
	icon_state = "pcarrier_blue"

/obj/item/clothing/suit/armor/grim/green
	name = "green plate carrier"
	default_quality = QUALITY_AVERAGE
	desc = "A lightweight green flak vest with a pocket for a replaceable torso plate."
	icon_state = "pcarrier_green"

/obj/item/clothing/suit/armor/grim/navy
	name = "navy plate carrier"
	default_quality = QUALITY_AVERAGE
	desc = "A lightweight navy blue flak vest with a pocket for a replaceable torso plate."
	icon_state = "pcarrier_navy"

/obj/item/clothing/suit/armor/grim/tan
	name = "tan plate carrier"
	default_quality = QUALITY_AVERAGE
	desc = "A lightweight tan flak vest with a pocket for a replaceable torso plate."
	icon_state = "pcarrier_tan"

/obj/item/clothing/suit/armor/grim/tan/tactical
	name = "tactical plate carrier"
	default_quality = QUALITY_AVERAGE
	accessories = list(/obj/item/clothing/accessory/armor_plate/carapace, /obj/item/clothing/accessory/storage/pouches/large/tan)

/obj/item/clothing/suit/armor/grim/merc/carapace/heavy
	armor_repair_type = /singleton/armor_repair/carapace
	default_quality = QUALITY_GOOD
	name = "heavy mercenary carapace armour"
	accessories = list(/obj/item/clothing/accessory/armor_plate/carapaceheavy, /obj/item/clothing/accessory/arm_guards/merc, /obj/item/clothing/accessory/leg_guards/merc, /obj/item/clothing/accessory/storage/pouches/large)
	item_flags = ITEM_FLAG_THICKMATERIAL | ITEM_FLAG_INVALID_FOR_CHAMELEON

/obj/item/clothing/suit/armor/riot
	armor_repair_type = /singleton/armor_repair/flak
	default_quality = QUALITY_AVERAGE
	name = "heavy ganger armour"
	desc = "A ganger's flak suit with thick padding to soften blows."
	icon_state = "riotcarrier"
	valid_accessory_slots = list(ACCESSORY_SLOT_INSIGNIA, ACCESSORY_SLOT_ARMOR_ARMS, ACCESSORY_SLOT_ARMOR_LEGS)
	restricted_accessory_slots = list(ACCESSORY_SLOT_INSIGNIA, ACCESSORY_SLOT_ARMOR_ARMS, ACCESSORY_SLOT_ARMOR_LEGS)
	w_class = ITEM_SIZE_GARGANTUAN
	armor = list(
		melee = ARMOR_MELEE_FLAK+1,
		bullet = ARMOR_BALLISTIC_FLAK-3,
		laser = ARMOR_LASER_FLAK-3,
		energy = ARMOR_ENERGY_TEN-3,
		bio = ARMOR_BIO_THIRTY,
		rad = ARMOR_RAD_THIRTY-5,
		bomb = ARMOR_BOMB_TEN-6
		)
	flags_inv = CLOTHING_BULKY
	slowdown_general = 0.06
	siemens_coefficient = 0.5
	accessories = list(/obj/item/clothing/accessory/arm_guards/flak,/obj/item/clothing/accessory/leg_guards/flak)

/obj/item/clothing/suit/armor/bulletproof
	armor_repair_type = /singleton/armor_repair/metal
	default_quality = QUALITY_AVERAGE
	name = "ballistic reactive armour"
	desc = "A suit of heavy reactive plates intended to break up incoming slugs."
	icon_state = "ballisticcarrier"
	valid_accessory_slots = list(ACCESSORY_SLOT_INSIGNIA, ACCESSORY_SLOT_ARMOR_ARMS, ACCESSORY_SLOT_ARMOR_LEGS)
	restricted_accessory_slots = list(ACCESSORY_SLOT_INSIGNIA, ACCESSORY_SLOT_ARMOR_ARMS, ACCESSORY_SLOT_ARMOR_LEGS)
	w_class = ITEM_SIZE_GARGANTUAN
	body_parts_covered = UPPER_TORSO|LOWER_TORSO
	armor = list(
		melee = ARMOR_MELEE_FLAK,
		bullet = ARMOR_BALLISTIC_FLAK+2,
		laser = ARMOR_LASER_FLAK-1,
		energy = ARMOR_ENERGY_TEN,
		bio = ARMOR_BIO_THIRTY-8,
		rad = ARMOR_RAD_THIRTY,
		bomb = ARMOR_BOMB_THIRTY
		)
	flags_inv = CLOTHING_BULKY
	slowdown_general = 0.09
	siemens_coefficient = 0.7

/obj/item/clothing/suit/armor/bulletproof/vest //because apparently some map uses this somewhere and I'm too lazy to go looking for and replacing it.
	accessories = null
	item_flags = ITEM_FLAG_THICKMATERIAL | ITEM_FLAG_INVALID_FOR_CHAMELEON

/obj/item/clothing/suit/armor/laserproof
	armor_repair_type = /singleton/armor_repair/metal
	default_quality = QUALITY_AVERAGE
	name = "ablative reactive armour"
	desc = "A reactive suit with a layered facing intended to disperse the heat of las fire."
	icon_state = "ablativecarrier"
	valid_accessory_slots = list(ACCESSORY_SLOT_INSIGNIA, ACCESSORY_SLOT_ARMOR_ARMS, ACCESSORY_SLOT_ARMOR_LEGS)
	restricted_accessory_slots = list(ACCESSORY_SLOT_INSIGNIA, ACCESSORY_SLOT_ARMOR_ARMS, ACCESSORY_SLOT_ARMOR_LEGS)
	body_parts_covered = UPPER_TORSO|LOWER_TORSO
	armor = list(
		melee = ARMOR_MELEE_FLAK,
		bullet = ARMOR_BALLISTIC_FLAK+1,
		laser = ARMOR_LASER_FLAK+2,
		bio = ARMOR_BIO_THIRTY-8,
		rad = ARMOR_RAD_THIRTY,
		energy = ARMOR_ENERGY_RESISTANT
		)
	flags_inv = CLOTHING_BULKY
	slowdown_general = 0.09
	siemens_coefficient = 0

/obj/item/clothing/suit/armor/laserproof/handle_shield(mob/user, damage, atom/damage_source = null, mob/attacker = null, def_zone = null, attack_text = "the attack")
	if(istype(damage_source, /obj/item/projectile/energy) || istype(damage_source, /obj/item/projectile/beam))
		var/obj/item/projectile/P = damage_source

		var/reflectchance = 28 - round(damage/3)
		if(!(def_zone in list(BP_CHEST, BP_GROIN))) //not changing this so arm and leg shots reflect, gives some incentive to not aim center-mass
			reflectchance /= 2
		if(P.starting && prob(reflectchance))
			visible_message(SPAN_DANGER("\The [user]'s [src.name] reflects [attack_text]!"))

			// Find a turf near or on the original location to bounce to
			var/new_x = P.starting.x + pick(0, 0, 0, 0, 0, -1, 1, -2, 2)
			var/new_y = P.starting.y + pick(0, 0, 0, 0, 0, -1, 1, -2, 2)
			var/turf/curloc = get_turf(user)

			// redirect the projectile
			P.redirect(new_x, new_y, curloc, user)

			return PROJECTILE_CONTINUE // complete projectile permutation
