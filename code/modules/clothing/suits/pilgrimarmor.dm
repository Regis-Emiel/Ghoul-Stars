// CULTISTS
// CULTISTS
// CULTISTS

/obj/item/clothing/suit/armor/grim/cult
	armor_repair_type = /singleton/armor_repair/leather
	default_quality = QUALITY_AVERAGE
	name = "heavy overcoat" // name a lot of generic armors this so only experienced players recognise them as chaos.
	desc = "A rough leather overcoat."
	icon_state = "heretmil"
	item_state = "heretmil"
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	accessories = list(/obj/item/clothing/accessory/armor_plate/flak)
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE
	slowdown_general = 0.04
	armor = list(
		melee = ARMOR_MELEE_FLAK-1,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK-1,
		energy = ARMOR_ENERGY_TEN,
		bio = ARMOR_BIO_THIRTY-10,
		rad = ARMOR_RAD_THIRTY+5,
		bomb = ARMOR_BOMB_TEN+10
	)

/obj/item/clothing/suit/armor/grim/cult/lasduster
	armor_repair_type = /singleton/armor_repair/cloth
	default_quality = QUALITY_AVERAGE
	name = "heavy duster"
	desc = "A close-fitting duster padded with fireproof cloth of Mechanicus manufacture."
	icon_state = "chemsis"
	item_state = "chemsis"
	body_parts_covered = LEGS|ARMS|FULL_TORSO // Specialized anti-las armor cult armor.
	accessories = list(/obj/item/clothing/accessory/armor_plate/flakheavy)
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE
	slowdown_general = 0.03
	armor = list(
		melee = ARMOR_MELEE_FLAK-1,
		bullet = ARMOR_BALLISTIC_FLAK-1,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_TEN,
		bio = ARMOR_BIO_THIRTY-5,
		rad = ARMOR_RAD_THIRTY+10,
		bomb = ARMOR_BOMB_TEN+10
	)

/obj/item/clothing/suit/armor/grim/cult/militia
	armor_repair_type = /singleton/armor_repair/flak
	default_quality = QUALITY_AVERAGE
	name = "heavy overcoat"
	desc = "A durable and heavy overcoat designed to protect against indirect blast and small arms fire."
	icon_state = "bluecoat"
	item_state = "bluecoat"
	w_class = ITEM_SIZE_LARGE
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	accessories = list(/obj/item/clothing/accessory/armor_plate/flak)
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE
	slowdown_general = 0.035
	armor = list(
		melee = ARMOR_MELEE_FLAK-1,
		bullet = ARMOR_BALLISTIC_FLAK-1,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_TEN,
		bio = ARMOR_BIO_THIRTY+5,
		rad = ARMOR_RAD_THIRTY+15,
		bomb = ARMOR_BOMB_TEN+10
	)

/obj/item/clothing/suit/armor/grim/cult/cloak
	name = "mysterious cloak"
	default_quality = QUALITY_AVERAGE
	desc = "A tough black cloak made from animal leather."
	icon_state = "bluecoat_sniper"
	item_state = "bluecoat_sniper"
	w_class = ITEM_SIZE_LARGE
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	accessories = list(/obj/item/clothing/accessory/armor_plate/flaklamellar)
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE
	slowdown_general = 0.035
	armor = list(
		melee = ARMOR_MELEE_FLAK-1,
		bullet = ARMOR_BALLISTIC_FLAK-1,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_TEN,
		bio = ARMOR_BIO_THIRTY+5,
		rad = ARMOR_RAD_THIRTY+15,
		bomb = ARMOR_BOMB_TEN+10
	)

/obj/item/clothing/suit/armor/grim/cult/tzee
	armor_repair_type = /singleton/armor_repair/cloth
	default_quality = QUALITY_AVERAGE
	name = "heavy overcoat"
	desc = "A heavy overcoat with silver runes embroidered on the silk lining."
	worn_modifiers = list("warp_recovery" = 1.05)
	icon_state = "tzeecult"
	item_state = "tzeecult"
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	max_pressure_protection = SPACE_SUIT_MAX_PRESSURE
	accessories = list(/obj/item/clothing/accessory/armor_plate/tzeentch)
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+150
	slowdown_general = 0.055
	armor = list(
		melee = ARMOR_MELEE_BASIC,
		bullet = ARMOR_BALLISTIC_FLAK+1,
		laser = ARMOR_LASER_FLAK+1,
		energy = ARMOR_ENERGY_RESISTANT-5,
		bio = ARMOR_BIO_THIRTY+10,
		rad = ARMOR_RAD_THIRTY+25,
		bomb = ARMOR_BOMB_TEN+15
	)

/obj/item/clothing/suit/armor/grim/cult/tzee/masterwork
	name = "masterwork overcoat"
	quality = QUALITY_MASTERWORK
	desc = "A silk overcoat with nine rows of silver script around the collar."
	worn_modifiers = list("warp_recovery" = 1.08)
	armor = list(
		melee = ARMOR_MELEE_BASIC+1,
		bullet = ARMOR_BALLISTIC_FLAK+2,
		laser = ARMOR_LASER_FLAK+2,
		energy = ARMOR_ENERGY_RESISTANT,
		bio = ARMOR_BIO_SMALL,
		rad = ARMOR_RAD_FIFTY+10,
		bomb = ARMOR_BOMB_TEN+15
	)

/obj/item/clothing/suit/armor/grim/cult/nurgle
	armor_repair_type = /singleton/armor_repair/leather
	default_quality = QUALITY_AVERAGE
	name = "heavy overcoat"
	desc = "A rotting leather coat smeared with vomit and shit."
	icon_state = "nurgc"
	item_state = "nurgc"
	worn_modifiers = list("toxins" = 0.80, "radiation" = 0.80)
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	max_pressure_protection = SPACE_SUIT_MAX_PRESSURE
	accessories = list(/obj/item/clothing/accessory/armor_plate/nurgle)
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+100
	slowdown_general = 0.065
	armor = list(
		melee = ARMOR_MELEE_FLAK-1,
		bullet = ARMOR_BALLISTIC_FLAK-1,
		laser = ARMOR_LASER_FLAK-2,
		energy = ARMOR_ENERGY_TEN+10,
		bio = ARMOR_BIO_STRONG-10,
		rad = ARMOR_RAD_FIFTY+25,
		bomb = ARMOR_BOMB_TEN+20
	)

/obj/item/clothing/suit/armor/grim/cult/nurgleheavy
	armor_repair_type = /singleton/armor_repair/leather
	default_quality = QUALITY_AVERAGE
	name = "heavy overcoat"
	desc = "A heavy leather coat. The filth has soaked right through to the lining."
	icon_state = "nurgc"
	item_state = "nurgc"
	worn_modifiers = list("toxins" = 0.70, "radiation" = 0.70)
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	max_pressure_protection = VOIDSUIT_MAX_PRESSURE
	accessories = list(/obj/item/clothing/accessory/armor_plate/nurgleheavy)
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+150
	slowdown_general = 0.07
	armor = list(
		melee = ARMOR_MELEE_FLAK,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK-1,
		energy = ARMOR_ENERGY_TEN+15,
		bio = ARMOR_BIO_STRONG,
		rad = ARMOR_RAD_FIFTY+35,
		bomb = ARMOR_BOMB_TEN+30
	)

/obj/item/clothing/suit/armor/grim/cult/renegade
	armor_repair_type = /singleton/armor_repair/flak
	default_quality = QUALITY_AVERAGE
	name = "renegade armour"
	desc = "A flak harness with strange marks cut into the breast."
	icon_state = "renegade_militia_armor"
	item_state = "renegade_militia_armor"
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	max_pressure_protection = SPACE_SUIT_MAX_PRESSURE
	accessories = list(/obj/item/clothing/accessory/armor_plate/flak)
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+35
	slowdown_general = 0.03
	armor = list(
		melee = ARMOR_MELEE_FLAK-1,
		bullet = ARMOR_BALLISTIC_FLAK-1,
		laser = ARMOR_LASER_FLAK-1,
		energy = ARMOR_ENERGY_TEN,
		bio = ARMOR_BIO_THIRTY,
		rad = ARMOR_RAD_THIRTY,
		bomb = ARMOR_BOMB_TEN
	)

/obj/item/clothing/suit/armor/grim/cult/bloodpact
	armor_repair_type = /singleton/armor_repair/flak
	default_quality = QUALITY_AVERAGE
	name = "Blood Pact flak armour"
	desc = "A red Blood Pact harness bearing the mark of Khorne."
	icon_state = "BP_Armor"
	item_state = "BP_Armor"
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	max_pressure_protection = SPACE_SUIT_MAX_PRESSURE
	accessories = list(/obj/item/clothing/accessory/armor_plate/flakheavy) // Bloodpact are heavily armoured shock troops.
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+35
	slowdown_general = 0.045
	worn_modifiers = list("movement" = 0.96)
	armor = list(
		melee = ARMOR_MELEE_FLAK-1,
		bullet = ARMOR_BALLISTIC_FLAK-1,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_SMALL,
		bio = ARMOR_BIO_THIRTY+5,
		rad = ARMOR_RAD_THIRTY+20,
		bomb = ARMOR_BOMB_TEN+10
	)

/obj/item/clothing/suit/armor/grim/cult/bloodpact/broken
	name = "damaged Blood Pact flak armour"
	default_quality = QUALITY_AVERAGE
	desc = "A torn Blood Pact harness. One of the cuts runs straight through the mark of Khorne."
	accessories = list(/obj/item/clothing/accessory/armor_plate/flak)
	slowdown_general = 0.04
	worn_modifiers = null
	armor = list(
		melee = ARMOR_MELEE_FLAK-2,
		bullet = ARMOR_BALLISTIC_FLAK-2,
		laser = ARMOR_LASER_FLAK-2,
		energy = ARMOR_ENERGY_TEN,
		bio = ARMOR_BIO_THIRTY+5,
		rad = ARMOR_RAD_THIRTY+10,
		bomb = ARMOR_BOMB_TEN
	)

/obj/item/clothing/suit/armor/grim/cult/bloodpact/masterwork
	name = "reinforced Blood Pact armour"
	default_quality = QUALITY_AVERAGE
	desc = "A close-fitting Blood Pact harness marked with angular runes."
	accessories = list(/obj/item/clothing/accessory/armor_plate/carapace)
	slowdown_general = 0.05
	armor = list(
		melee = ARMOR_MELEE_FLAK,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_SMALL+5,
		bio = ARMOR_BIO_THIRTY+15,
		rad = ARMOR_RAD_THIRTY+30,
		bomb = ARMOR_BOMB_TEN+17
	)

/obj/item/clothing/suit/armor/grim/cult/bloodpact/masterwork/commando
	armor_repair_type = /singleton/armor_repair/carapace
	default_quality = QUALITY_GOOD
	name = "heavy Blood Pact carapace armour"
	desc = "The red paint has worn through to bare metal beneath the mark of Khorne. A strip of coarse brown cloth hangs from the belt."
	valid_accessory_slots = list(ACCESSORY_SLOT_INSIGNIA, ACCESSORY_SLOT_ARMOR_ARMS, ACCESSORY_SLOT_ARMOR_LEGS, ACCESSORY_SLOT_ARMOR_STORAGE, ACCESSORY_SLOT_ARMOR_MISC, ACCESSORY_SLOT_CLOAK)
	accessories = list(/obj/item/clothing/accessory/arm_guards/flak/brigade, /obj/item/clothing/accessory/leg_guards/flak/brigade)
	slowdown_general = 0.15
	worn_modifiers = null
	armor = list(
		melee = ARMOR_MELEE_CARAPACE,
		bullet = ARMOR_BALLISTIC_CARAPACE,
		laser = ARMOR_LASER_CARAPACE,
		energy = ARMOR_ENERGY_SMALL+5,
		bio = ARMOR_BIO_THIRTY+15,
		rad = ARMOR_RAD_THIRTY+30,
		bomb = ARMOR_BOMB_TEN+17
	)
	icon = 'icons/map_project/port/vanderlin_outfits.dmi'
	icon_state = "brigade"
	item_icons = list(slot_wear_suit_str = 'icons/map_project/port/vanderlin_outfits.dmi')
	item_state_slots = list(slot_wear_suit_str = "brigade_mob")

/obj/item/clothing/suit/armor/grim/cult/sekite
	armor_repair_type = /singleton/armor_repair/flak
	default_quality = QUALITY_AVERAGE
	name = "Sekite armour"
	desc = "A bloodstained field harness of the Sons of Sek."
	icon_state = "Sek_Armor"
	item_state = "Sek_Armor"
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	max_pressure_protection = SPACE_SUIT_MAX_PRESSURE
	accessories = list(/obj/item/clothing/accessory/armor_plate/flaklamellar)
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+35
	slowdown_general = 0.042
	armor = list(
		melee = ARMOR_MELEE_FLAK-1,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_TEN+10,
		bio = ARMOR_BIO_THIRTY+5,
		rad = ARMOR_RAD_THIRTY+20,
		bomb = ARMOR_BOMB_TEN+10
	)

/obj/item/clothing/suit/armor/grim/cult/sekite/broken
	name = "damaged Sekite armour"
	default_quality = QUALITY_AVERAGE
	desc = "The shoulder of this Sekite harness is split and much of the padding has come away."
	icon_state = "Sek_Armor"
	item_state = "Sek_Armor"
	accessories = list(/obj/item/clothing/accessory/armor_plate/flak)
	slowdown_general = 0.045
	armor = list(
		melee = ARMOR_MELEE_FLAK-1,
		bullet = ARMOR_BALLISTIC_FLAK-2,
		laser = ARMOR_LASER_FLAK-2,
		energy = ARMOR_ENERGY_TEN-2,
		bio = ARMOR_BIO_THIRTY+5,
		rad = ARMOR_RAD_THIRTY+1,
		bomb = ARMOR_BOMB_TEN
	)

/obj/item/clothing/suit/armor/grim/cult/sekite/masterwork
	name = "masterwork Sekite armour"
	quality = QUALITY_MASTERWORK
	desc = "A finely made flak harness of the Sons of Sek."
	icon_state = "Sek_Armor2"
	item_state = "Sek_Armor2"
	accessories = list(/obj/item/clothing/accessory/armor_plate/flaklamellar)
	slowdown_general = 0.036
	armor = list(
		melee = ARMOR_MELEE_FLAK-1,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_TEN+10,
		bio = ARMOR_BIO_THIRTY+5,
		rad = ARMOR_RAD_THIRTY+20,
		bomb = ARMOR_BOMB_TEN+10
	)
// ECCLESIARCHY
// ECCLESIARCHY
// ECCLESIARCHY

/obj/item/clothing/suit/armor/sister/sacredrosepower
	min_pressure_protection = 0
	cold_protection = FULL_TORSO | FULL_ARMS | FULL_LEGS
	armor_repair_type = /singleton/armor_repair/power
	default_quality = QUALITY_MASTERWORK
	name = "Sacred Rose power armour"
	desc = "White power armour of the Order of the Sacred Rose. The Litany of Battle is inscribed inside the collar."
	icon_state = "ooml_old"
	item_state = "sister"
	w_class = ITEM_SIZE_GARGANTUAN
	flags_inv = HIDEJUMPSUIT
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS
	max_pressure_protection = RIG_MAX_PRESSURE
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE +1500
	slowdown_general = 0.1 // Slightly faster then inqisitorial, these relics are icons to the sisters and treated as extensions of the emperor.
	armor = list(
		melee = ARMOR_MELEE_POWER_ARM,
		bullet = ARMOR_BALLISTIC_POWER_ARMOUR,
		laser = ARMOR_LASER_POWER_ARMOUR,
		energy = ARMOR_ENERGY_TEN+55,
		bio = ARMOR_BIO_THIRTY+84,
		rad = ARMOR_RAD_THIRTY+86,
		bomb = ARMOR_BOMB_THIRTY+20
	)

/obj/item/clothing/suit/armor/sister/martyredpower
	min_pressure_protection = 0
	cold_protection = FULL_TORSO | FULL_ARMS | FULL_LEGS
	armor_repair_type = /singleton/armor_repair/power
	default_quality = QUALITY_MASTERWORK
	name = "Martyred Lady power armour"
	desc = "Black battleplate of the Order of Our Martyred Lady. A small image of Saint Katherine hangs beside the gorget."
	icon_state = "mlsister"
	item_state = "mlsister"
	w_class = ITEM_SIZE_GARGANTUAN
	flags_inv = HIDEJUMPSUIT
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS
	max_pressure_protection = RIG_MAX_PRESSURE
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE +1500
	slowdown_general = 0.1
	armor = list(
		melee = ARMOR_MELEE_POWER_ARM,
		bullet = ARMOR_BALLISTIC_POWER_ARMOUR,
		laser = ARMOR_LASER_POWER_ARMOUR,
		energy = ARMOR_ENERGY_TEN+55,
		bio = ARMOR_BIO_THIRTY+84,
		rad = ARMOR_RAD_THIRTY+86,
		bomb = ARMOR_BOMB_THIRTY+20
	)

/obj/item/clothing/suit/armor/sister/bloodyrosepower
	min_pressure_protection = 0
	cold_protection = FULL_TORSO | FULL_ARMS | FULL_LEGS
	armor_repair_type = /singleton/armor_repair/power
	default_quality = QUALITY_MASTERWORK
	name = "Bloody Rose power armour"
	desc = "Blood-red power armour bearing the seal of the Order of the Bloody Rose."
	icon_state = "brsister"
	item_state = "brsister"
	w_class = ITEM_SIZE_GARGANTUAN
	flags_inv = HIDEJUMPSUIT
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS
	max_pressure_protection = RIG_MAX_PRESSURE
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE +1500
	slowdown_general = 0.1
	armor = list(
		melee = ARMOR_MELEE_POWER_ARM,
		bullet = ARMOR_BALLISTIC_POWER_ARMOUR,
		laser = ARMOR_LASER_POWER_ARMOUR,
		energy = ARMOR_ENERGY_TEN+55,
		bio = ARMOR_BIO_THIRTY+84,
		rad = ARMOR_RAD_THIRTY+86,
		bomb = ARMOR_BOMB_THIRTY+20
	)

/obj/item/clothing/suit/armor/sister/novitae
	armor_repair_type = /singleton/armor_repair/power
	default_quality = QUALITY_MASTERWORK
	name = "novitiate's ceramite armour"
	desc = "The names of saints and the manner of their martyrdom are written in a minute hand across the ceramite."
	icon_state = "ooml"
	item_state = "ooml"
	w_class = ITEM_SIZE_GARGANTUAN
	flags_inv = HIDEJUMPSUIT
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS
	max_pressure_protection = VOIDSUIT_MAX_PRESSURE
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE +1100
	slowdown_general = 0.1 // Same speed as sister but trash stats compared.
	armor = list(
		melee = ARMOR_MELEE_POWER_ARM-1,
		bullet = ARMOR_BALLISTIC_POWER_ARMOUR-2, // 1 point above carapace
		laser = ARMOR_LASER_POWER_ARMOUR-2,
		energy = ARMOR_ENERGY_TEN+35,
		bio = ARMOR_BIO_THIRTY+64,
		rad = ARMOR_RAD_THIRTY+66,
		bomb = ARMOR_BOMB_THIRTY+10
	)

/obj/item/clothing/suit/armor/sister/repentia
	armor_repair_type = /singleton/armor_repair/flak
	default_quality = QUALITY_AVERAGE
	name = "Repentia flak armour"
	desc = "A penitent's flak. A petition for absolution is fixed to the breast with red wax."
	icon_state = "repentia_chest"
	item_state = "repentia_chest"
	flags_inv = HIDEJUMPSUIT
	body_parts_covered = FULL_TORSO
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE
	slowdown_general = 0.065
	armor = list(
		melee = ARMOR_MELEE_FLAK,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_TEN,
		bio = ARMOR_BIO_THIRTY,
		rad = ARMOR_RAD_THIRTY,
		bomb = ARMOR_BOMB_TEN
	)

/obj/item/clothing/suit/armor/sister/hospitaller
	armor_repair_type = /singleton/armor_repair/cloth
	default_quality = QUALITY_AVERAGE
	name = "Sister Hospitaller's habit"
	desc = "A Hospitaller's habit with cuffs that fasten well above the wrists."
	icon_state = "hospitaller"
	item_state = "hospitaller"
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE-300
	slowdown_general = 0.05
	armor = list(
		melee = ARMOR_MELEE_FLAK,
		bullet = ARMOR_BALLISTIC_FLAK+1,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_TEN+10,
		bio = ARMOR_BIO_THIRTY+50,
		rad = ARMOR_RAD_THIRTY+60,
		bomb = ARMOR_BOMB_TEN+20
		)

/obj/item/clothing/suit/armor/sister/disciplus
	armor_repair_type = /singleton/armor_repair/cloth
	default_quality = QUALITY_AVERAGE
	name = "Hospitaller novice's habit"
	desc = "A plain habit worn by a Sister under instruction in the Orders Hospitaller."
	icon_state = "hospitallerold"
	item_state = "hospitallerold"
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	accessories = list(/obj/item/clothing/accessory/armor_plate/paddingmech)
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE-300
	slowdown_general = 0.045
	armor = list(
		melee = ARMOR_MELEE_FLAK,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_TEN+10,
		bio = ARMOR_BIO_THIRTY+40,
		rad = ARMOR_RAD_THIRTY+50,
		bomb = ARMOR_BOMB_TEN+10
		)

/obj/item/clothing/suit/armor/grim/medicae
	armor_repair_type = /singleton/armor_repair/cloth
	default_quality = QUALITY_AVERAGE
	name = "surgeon's robes"
	desc = "A surgeon's robes with ties at the back and a washable apron."
	icon_state = "prac_robes"
	item_state = "prac_robes"
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	accessories = list(/obj/item/clothing/accessory/armor_plate/paddingmech)
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE-300
	slowdown_general = 0.04
	armor = list(
		melee = ARMOR_MELEE_FLAK-1,
		bullet = ARMOR_BALLISTIC_FLAK-1,
		laser = ARMOR_LASER_FLAK-2,
		energy = ARMOR_ENERGY_TEN+10,
		bio = ARMOR_BIO_THIRTY+30,
		rad = ARMOR_RAD_THIRTY+40,
		bomb = ARMOR_BOMB_TEN+5
		)

/obj/item/clothing/suit/armor/grim/ministorumrobes
	armor_repair_type = /singleton/armor_repair/cloth
	default_quality = QUALITY_AVERAGE
	name = "Ministorum robes"
	desc = "Incense-scented robes hung with seals and petitions."
	icon_state = "ministorum_priest"
	item_state = "ministorum_priest"
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	accessories = list(/obj/item/clothing/accessory/armor_plate/flak)
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE-150
	slowdown_general = 0.055
	armor = list(
		melee = ARMOR_MELEE_FLAK-1,
		bullet = ARMOR_BALLISTIC_FLAK-1,
		laser = ARMOR_LASER_FLAK-2,
		energy = ARMOR_ENERGY_TEN-1,
		bio = ARMOR_BIO_THIRTY+15,
		rad = ARMOR_RAD_THIRTY+15,
		bomb = ARMOR_BOMB_TEN+10
	)

/obj/item/clothing/suit/armor/grim/witch
	armor_repair_type = /singleton/armor_repair/cloth
	default_quality = QUALITY_AVERAGE
	name = "witch hunter's gambeson"
	desc = "A thick quilted gambeson favoured by witch hunters."
	icon_state = "preacherarmor"
	item_state = "preacherarmor"
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	accessories = list(/obj/item/clothing/accessory/armor_plate/flakheavy)
	max_pressure_protection = SPACE_SUIT_MAX_PRESSURE
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE
	slowdown_general = 0.05 // Basically cadian heavy flak but worse stats and temp protection.
	armor = list(
		melee = ARMOR_MELEE_FLAK,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK-1,
		energy = ARMOR_ENERGY_TEN,
		bio = ARMOR_BIO_THIRTY,
		rad = ARMOR_RAD_THIRTY,
		bomb = ARMOR_BOMB_TEN
	)

/obj/item/clothing/suit/armor/grim/feudal
	armor_repair_type = /singleton/armor_repair/cloth
	default_quality = QUALITY_AVERAGE
	name = "heavy mantle"
	desc = "A mantle of the Imperial Cult covered in small seals of blessing."
	icon_state = "zealot"
	item_state = "zealot"
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	accessories = list(/obj/item/clothing/accessory/armor_plate/flakheavy)
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE-150
	slowdown_general = 0.035 // heavy crude armor.
	armor = list(
		melee = ARMOR_MELEE_FLAK-1,
		bullet = ARMOR_BALLISTIC_FLAK-1,
		laser = ARMOR_LASER_FLAK-2,
		energy = ARMOR_ENERGY_TEN-1,
		bio = ARMOR_BIO_THIRTY-5,
		rad = ARMOR_RAD_THIRTY+5,
		bomb = ARMOR_BOMB_TEN+10
	)

/obj/item/clothing/suit/armor/feudal/cuirass
	armor_repair_type = /singleton/armor_repair/plating
	default_quality = QUALITY_AVERAGE
	name = "plate cuirass"
	desc = "A breastplate of local plasteel. The hammer marks are still visible on the inside."
	icon_state = "trinet"
	item_state = "trinet"
	body_parts_covered = FULL_TORSO
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE // Not designed for cold.
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE-100
	slowdown_general = 0.06
	armor = list(
		melee = ARMOR_MELEE_FLAK+1,
		bullet = ARMOR_BALLISTIC_FLAK-2,
		laser = ARMOR_LASER_FLAK-1,
		energy = ARMOR_ENERGY_TEN,
		bio = ARMOR_BIO_THIRTY-10,
		rad = ARMOR_RAD_THIRTY-20,
		bomb = ARMOR_BOMB_TEN-7
	)

/obj/item/clothing/suit/armor/feudal/cuirass/shadowcurse
	armor_repair_type = /singleton/armor_repair/cloth
	default_quality = QUALITY_AVERAGE
	name = "cursed robes"
	desc = "DO YOU SEE ME."
	icon_state = "shadow"
	item_state = "shadow"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS|HEAD
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+1000
	armor = list(
		melee = ARMOR_MELEE_POWER_ARM,
		bullet = ARMOR_BALLISTIC_POWER_ARMOUR,
		laser = ARMOR_LASER_POWER_ARMOUR,
		energy = ARMOR_ENERGY_SHIELDED,
		bio = ARMOR_BIO_SHIELDED,
		rad = ARMOR_RAD_SHIELDED,
		bomb = ARMOR_BOMB_SHIELDED
	)

/obj/item/clothing/suit/armor/feudal/cuirass/shadowcurse/mob_can_equip(mob/living/carbon/human/user, slot)
	if(user.get_equipped_item(slot_head))
		to_chat(user, "You are already wearing headgear, you cannot wear the tech priest robes over it.")
		return FALSE
	if(slot == slot_head)
		to_chat(user, "Your mechanicus robes already cover your head, you cannot wear a helmet.")
		return FALSE
	return ..()

/obj/item/clothing/suit/armor/feudal/cuirass/shadowcurse/equipped(mob/living/M)
	M.adjustBruteLoss(100)
	if(needs_vision_update())
		update_vision()
	return ..()

/obj/item/clothing/suit/armor/feudal/breastplate
	armor_repair_type = /singleton/armor_repair/plating
	default_quality = QUALITY_AVERAGE
	name = "breastplate"
	desc = "A roughly beaten plasteel breastplate. The edges are uneven."
	icon_state = "bmerc2"
	item_state = "bmerc2"
	body_parts_covered = FULL_TORSO
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE-100
	slowdown_general = 0.06
	armor = list(
		melee = ARMOR_MELEE_FLAK+1,
		bullet = ARMOR_BALLISTIC_FLAK-2,
		laser = ARMOR_LASER_FLAK-1,
		energy = ARMOR_ENERGY_TEN,
		bio = ARMOR_BIO_THIRTY-10,
		rad = ARMOR_RAD_THIRTY-20,
		bomb = ARMOR_BOMB_TEN-7
	)

/obj/item/clothing/suit/armor/feudal/heavyplate
	armor_repair_type = /singleton/armor_repair/plating
	default_quality = QUALITY_AVERAGE
	name = "heavy breastplate"
	desc = "A heavy plasteel cuirass with a broad lip turned out at the neck."
	icon_state = "iplate"
	item_state = "iplate"
	body_parts_covered = FULL_TORSO
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE-100
	slowdown_general = 0.065
	armor = list(
		melee = ARMOR_MELEE_FLAK+1,
		bullet = ARMOR_BALLISTIC_FLAK-1,
		laser = ARMOR_LASER_FLAK-1,
		energy = ARMOR_ENERGY_TEN,
		bio = ARMOR_BIO_THIRTY-5,
		rad = ARMOR_RAD_THIRTY-10,
		bomb = ARMOR_BOMB_TEN-7
	)

/obj/item/clothing/suit/armor/feudal/fullplate
	armor_repair_type = /singleton/armor_repair/plating
	default_quality = QUALITY_AVERAGE
	name = "witch hunter's half-plate armour"
	desc = "A witch hunter's half-plate. The local smith has left the lower half of the coat free."
	icon_state = "templar"
	item_state = "templar"
	w_class = ITEM_SIZE_GARGANTUAN
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE-100
	slowdown_general = 0.07
	armor = list(
		melee = ARMOR_MELEE_FLAK+1,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_TEN,
		bio = ARMOR_BIO_THIRTY,
		rad = ARMOR_RAD_THIRTY,
		bomb = ARMOR_BOMB_TEN-7
	)

/obj/item/clothing/suit/armor/feudal/holyplate
	armor_repair_type = /singleton/armor_repair/plating
	default_quality = QUALITY_AVERAGE
	name = "frateris half-plate armour"
	desc = "A heavy half-cuirass beaten out of plasteel for the Frateris militia."
	icon_state = "knight_hospitaller"
	item_state = "knight_hospitaller"
	w_class = ITEM_SIZE_GARGANTUAN
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE-100
	slowdown_general = 0.07
	armor = list(
		melee = ARMOR_MELEE_FLAK+1,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_TEN,
		bio = ARMOR_BIO_THIRTY,
		rad = ARMOR_RAD_THIRTY,
		bomb = ARMOR_BOMB_TEN-7
	)

/obj/item/clothing/suit/armor/feudal/holyplate/crusader
	name = "crusader half-plate"
	desc = "Overlapping plasteel plates cover the chest and shoulders. A flak lining runs beneath the cuirass."
	armor = list(
		melee = ARMOR_MELEE_CARAPACE+1,
		bullet = ARMOR_BALLISTIC_CARAPACE-1,
		laser = ARMOR_LASER_CARAPACE-1,
		energy = ARMOR_ENERGY_TEN+5,
		bio = ARMOR_BIO_THIRTY,
		rad = ARMOR_RAD_THIRTY,
		bomb = ARMOR_BOMB_TEN-7
	)

/obj/item/clothing/suit/armor/feudal/holyplate/brigandine
	armor_repair_type = /singleton/armor_repair/flak
	default_quality = QUALITY_AVERAGE
	name = "frateris brigandine"
	desc = "Narrow flak plates riveted inside a heavy leather coat."
	icon_state = "brigandine"
	item_state = "brigandine"
	slowdown_general = 0.06
	armor = list(
		melee = ARMOR_MELEE_FLAK,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK-1,
		energy = ARMOR_ENERGY_TEN,
		bio = ARMOR_BIO_THIRTY,
		rad = ARMOR_RAD_THIRTY,
		bomb = ARMOR_BOMB_TEN-7
	)

/obj/item/clothing/suit/armor/feudal/hauberkheavy
	armor_repair_type = /singleton/armor_repair/metal
	default_quality = QUALITY_AVERAGE
	name = "heavy hauberk"
	desc = "A long shirt of linked rings worn over quilted cloth."
	icon_state = "hauberk"
	item_state = "hauberk"
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE-100
	slowdown_general = 0.045
	armor = list(
		melee = ARMOR_MELEE_FLAK,
		bullet = ARMOR_BALLISTIC_FLAK-2,
		laser = ARMOR_LASER_FLAK-2,
		energy = ARMOR_ENERGY_TEN,
		bio = ARMOR_BIO_THIRTY-10,
		rad = ARMOR_RAD_THIRTY-10,
		bomb = ARMOR_BOMB_TEN-7
	)

/obj/item/clothing/suit/armor/grim/tribal
	armor_repair_type = /singleton/armor_repair/leather
	default_quality = QUALITY_AVERAGE
	name = "tribal armour"
	desc = "Ritual armour of the nomad clans. The pattern is older than the colony."
	icon_state = "tribal_armor"
	item_state = "tribal_armor"
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	accessories = list(/obj/item/clothing/accessory/armor_plate/flaktribal)
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE-150
	slowdown_general = 0.032
	armor = list(
		melee = ARMOR_MELEE_FLAK-1,
		bullet = ARMOR_BALLISTIC_FLAK-1,
		laser = ARMOR_LASER_FLAK-2,
		energy = ARMOR_ENERGY_TEN-1,
		bio = ARMOR_BIO_THIRTY-5,
		rad = ARMOR_RAD_THIRTY+15,
		bomb = ARMOR_BOMB_TEN+10
	)

/obj/item/clothing/suit/armor/grim/tribal/carapace
	name = "tribal armour"
	default_quality = QUALITY_AVERAGE
	desc = "A clan warrior's ceremonial harness. Generations of repairs show in the stitching."
	icon_state = "exile"
	item_state = "exile"
	accessories = list(/obj/item/clothing/accessory/armor_plate/carapace)
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE-150
	slowdown_general = 0.045
	armor = list(
		melee = ARMOR_MELEE_FLAK+1,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_TEN+1,
		bio = ARMOR_BIO_THIRTY+5,
		rad = ARMOR_RAD_THIRTY+25,
		bomb = ARMOR_BOMB_TEN+20
	)

/obj/item/clothing/suit/armor/grim/tribal/plate
	name = "bone carapace"
	default_quality = QUALITY_AVERAGE
	desc = "A harness of the nomad clans, bound with sinew."
	icon_state = "bonearmor"
	item_state = "bonearmor"
	w_class = ITEM_SIZE_GARGANTUAN
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	accessories = list(/obj/item/clothing/accessory/armor_plate/flaktribal)
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE-150
	slowdown_general = 0.04
	armor = list(
		melee = ARMOR_MELEE_FLAK,
		bullet = ARMOR_BALLISTIC_FLAK-1,
		laser = ARMOR_LASER_FLAK-1,
		energy = ARMOR_ENERGY_TEN-1,
		bio = ARMOR_BIO_THIRTY,
		rad = ARMOR_RAD_THIRTY+25,
		bomb = ARMOR_BOMB_TEN+15
	)

// PILGRIMS & SCUM
// PILGRIMS & SCUM
// PILGRIMS & SCUM

/obj/item/clothing/suit/armor/grim/pilgrim
	armor_repair_type = /singleton/armor_repair/cloth
	default_quality = QUALITY_AVERAGE
	name = "tattered robes"
	desc = "Filthy robes worn thin at the knees and elbows."
	icon_state = "slaverobe"
	item_state = "slaverobe"
	w_class = ITEM_SIZE_LARGE
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	accessories = list(/obj/item/clothing/accessory/armor_plate/paddingheavy)
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE-350
	slowdown_general = 0.024
	armor = list(
		melee = ARMOR_MELEE_PRIMAL,
		bullet = ARMOR_BALLISTIC_PRIMAL+1,
		laser = ARMOR_LASER_PRIMAL+1,
		energy = ARMOR_ENERGY_TEN-3,
		bio = ARMOR_BIO_THIRTY,
		rad = ARMOR_RAD_THIRTY+10,
		bomb = ARMOR_BOMB_TEN-4
		)

/obj/item/clothing/suit/armor/grim/pilgrim/musician
	name = "musician's garb"
	default_quality = QUALITY_AVERAGE
	desc = "A musician's bright livery. The braid has begun to unravel."
	icon_state = "xomrobe"
	item_state = "xomrobe"
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	accessories = list(/obj/item/clothing/accessory/armor_plate/paddingheavy)
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE-300
	slowdown_general = 0.02
	armor = list(
		melee = ARMOR_MELEE_PRIMAL,
		bullet = ARMOR_BALLISTIC_PRIMAL+1,
		laser = ARMOR_LASER_PRIMAL+1,
		energy = ARMOR_ENERGY_TEN-3,
		bio = ARMOR_BIO_THIRTY,
		rad = ARMOR_RAD_THIRTY+10,
		bomb = ARMOR_BOMB_TEN-4
		)

/obj/item/clothing/suit/armor/grim/pilgrim/magister
	name = "ornate robes"
	default_quality = QUALITY_AVERAGE
	desc = "Fine robes in the service colours of the Imperium."
	icon_state = "robes"
	item_state = "robes"
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	accessories = list(/obj/item/clothing/accessory/armor_plate/flaklamellar)
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE-150
	slowdown_general = 0.04
	armor = list(
		melee = ARMOR_MELEE_FLAK,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK-1,
		energy = ARMOR_ENERGY_TEN-3,
		bio = ARMOR_BIO_THIRTY,
		rad = ARMOR_RAD_THIRTY+20,
		bomb = ARMOR_BOMB_TEN+10
		)


/obj/item/clothing/suit/armor/grim/pilgrim/merchant
	name = "mercantile suit"
	default_quality = QUALITY_AVERAGE
	desc = "Elegant clothing for a wealthy trader."
	icon_state = "male2"
	item_state = "male2"
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	accessories = list(/obj/item/clothing/accessory/armor_plate/flaklamellar) // Trader's got monei
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE-300
	slowdown_general = 0.02
	armor = list(
		melee = ARMOR_MELEE_FLAK-1,
		bullet = ARMOR_BALLISTIC_FLAK-1,
		laser = ARMOR_LASER_FLAK-2,
		energy = ARMOR_ENERGY_TEN,
		bio = ARMOR_BIO_THIRTY-10,
		rad = ARMOR_RAD_THIRTY, // no rads for the money man
		bomb = ARMOR_BOMB_TEN
		)


/obj/item/clothing/suit/armor/grim/pilgrim/merchant/administratum
	name = "Administratum Robes"
	default_quality = QUALITY_AVERAGE
	icon = 'icons/map_project/port/administratum_scribe.dmi'
	icon_state = "scribe_robe_icon"
	item_state = "ordinate"
	item_icons = list(slot_wear_suit_str = 'icons/map_project/port/administratum_scribe.dmi')
	item_state_slots = list(slot_wear_suit_str = "scribe_robe_down")
	desc = "Heavy robes of the Adeptus Administratum. Deep folds conceal a surprising number of pockets."

/obj/item/clothing/head/helmet/guardcap/ordinate
	name = "Administratum hood"
	default_quality = QUALITY_AVERAGE
	desc = "A grey cloth hood worn by clerks of the Adeptus Administratum."
	icon = 'icons/map_project/port/administratum_scribe.dmi'
	icon_state = "scribe_hood_icon"
	item_state = "ordinate"
	item_icons = list(slot_head_str = 'icons/map_project/port/administratum_scribe.dmi')
	item_state_slots = list(slot_head_str = "scribe_hood")
	flags_inv = BLOCKHEADHAIR

/obj/item/clothing/suit/armor/grim/pilgrim/penitent
	name = "ragged robes"
	default_quality = QUALITY_AVERAGE
	desc = "Torn robes with a sour smell."
	icon_state = "grosthrobe"
	item_state = "grosthrobe"
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	accessories = list(/obj/item/clothing/accessory/armor_plate/paddingheavy)
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE-300
	slowdown_general = 0.01
	armor = list(
		melee = ARMOR_MELEE_PRIMAL,
		bullet = ARMOR_BALLISTIC_PRIMAL+1,
		laser = ARMOR_LASER_PRIMAL+1,
		energy = ARMOR_ENERGY_TEN-3,
		bio = ARMOR_BIO_THIRTY,
		rad = ARMOR_RAD_THIRTY+10,
		bomb = ARMOR_BOMB_TEN-4
		)

/obj/item/clothing/suit/armor/grim/pilgrim/innapron
	name = "heavy overcoat"
	default_quality = QUALITY_AVERAGE
	desc = "A heavy apron stained with amasec and recaf."
	icon_state = "mapron"
	item_state = "mapron"
	body_parts_covered = LEGS|FULL_TORSO
	accessories = list(/obj/item/clothing/accessory/armor_plate/paddingheavy)
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE-300
	slowdown_general = 0.02
	armor = list(
		melee = ARMOR_MELEE_FLAK-1,
		bullet = ARMOR_BALLISTIC_FLAK-1,
		laser = ARMOR_LASER_FLAK-2,
		energy = ARMOR_ENERGY_TEN,
		bio = ARMOR_BIO_THIRTY+5,
		rad = ARMOR_RAD_THIRTY+10, // no rads for the money man
		bomb = ARMOR_BOMB_TEN
		)

/obj/item/clothing/suit/armor/grim/pilgrim/stalker
	name = "light overcoat"
	default_quality = QUALITY_AVERAGE
	desc = "A hunter's coat of red cloth."
	icon_state = "chokha"
	item_state = "chokha"
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	accessories = list(/obj/item/clothing/accessory/armor_plate/flaklamellar)
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE-300
	slowdown_general = 0.03
	armor = list(
		melee = ARMOR_MELEE_FLAK,
		bullet = ARMOR_BALLISTIC_FLAK-1, // Good overall defense but slow.
		laser = ARMOR_LASER_FLAK-1,
		energy = ARMOR_ENERGY_TEN,
		bio = ARMOR_BIO_THIRTY-10,
		rad = ARMOR_RAD_THIRTY+10,
		bomb = ARMOR_BOMB_TEN
		)

/obj/item/clothing/suit/armor/grim/pilgrim/pathfinder
	name = "light overcoat"
	default_quality = QUALITY_AVERAGE
	desc = "A pathfinder's light travelling coat."
	icon_state = "sherpa"
	item_state = "sherpa"
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	accessories = list(/obj/item/clothing/accessory/armor_plate/paddingheavy)
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE-300
	slowdown_general = 0.025
	armor = list(
		melee = ARMOR_MELEE_FLAK, // Good melee.
		bullet = ARMOR_BALLISTIC_FLAK-1,
		laser = ARMOR_LASER_FLAK-2,
		energy = ARMOR_ENERGY_TEN,
		bio = ARMOR_BIO_THIRTY-10,
		rad = ARMOR_RAD_THIRTY+10,
		bomb = ARMOR_BOMB_TEN
		)

/obj/item/clothing/suit/armor/grim/hiver
	armor_repair_type = /singleton/armor_repair/leather
	default_quality = QUALITY_AVERAGE
	name = "slum jacket"
	desc = "A heavy leather jacket."
	icon_state = "wornmfp"
	item_state = "wornmfp"
	body_parts_covered = ARMS|FULL_TORSO
	accessories = list(/obj/item/clothing/accessory/armor_plate/paddingheavy)
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE-300
	slowdown_general = 0.01
	armor = list(
		melee = ARMOR_MELEE_FLAK-1,
		bullet = ARMOR_BALLISTIC_FLAK-2,
		laser = ARMOR_LASER_FLAK-2,
		energy = ARMOR_ENERGY_TEN,
		bio = ARMOR_BIO_THIRTY+10,
		rad = ARMOR_RAD_THIRTY+20,
		bomb = ARMOR_BOMB_TEN
		)

/obj/item/clothing/suit/armor/grim/hiver/leatherjacket
	name = "leather jacket"
	default_quality = QUALITY_AVERAGE
	desc = "A light jacket worn by gangers."
	icon_state = "biker_jacket"
	item_state = "biker_jacket"

/obj/item/clothing/suit/armor/grim/hiver/slumcoat
	armor_repair_type = /singleton/armor_repair/cloth
	default_quality = QUALITY_AVERAGE
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	name = "slum coat"
	desc = "A thick coat of unfamiliar hide. The leather is stiff even at the elbows."
	icon_state = "ghostechoe"
	item_state = "ghostechoe"

/obj/item/clothing/suit/armor/grim/hiver/trenchcoat
	armor_repair_type = /singleton/armor_repair/cloth
	default_quality = QUALITY_AVERAGE
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	name = "trench coat"
	desc = "A fitted undercoat made to button into a heavier trench coat."
	icon_state = "towntrench_special"
	item_state = "towntrench_special"

/obj/item/clothing/suit/armor/grim/hiver/carapace
	armor_repair_type = /singleton/armor_repair/carapace
	default_quality = QUALITY_GOOD
	name = "carapace jacket"
	desc = "The carapace patrol jacket was once worn by some frontier marshal of an unnamed world... it looks centuries old."
	icon_state = "towntrench_heavy"
	item_state = "towntrench_heavy"
	w_class = ITEM_SIZE_HUGE
	body_parts_covered = ARMS|FULL_TORSO
	slowdown_general = 0.035 // Light due to missing parts of the armor.
	accessories = list(/obj/item/clothing/accessory/armor_plate/carapace)
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+300
	armor = list(
		melee = ARMOR_MELEE_CARAPACE-1,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_TEN-2,
		rad = ARMOR_RAD_THIRTY+10,
		bio = ARMOR_BIO_THIRTY,
		bomb = ARMOR_BOMB_TEN-5,
	)

/obj/item/clothing/suit/armor/grim/hiver/scum
	name = "Mysterious Garb"
	default_quality = QUALITY_AVERAGE
	desc = "These clothes belong to the most mystical of folk."
	icon_state = "gothcoat"
	item_state = "gothcoat"

/obj/item/clothing/suit/armor/grim/hiver/leather
	armor_repair_type = /singleton/armor_repair/leather
	default_quality = QUALITY_AVERAGE
	name = "Leather Armor"
	desc = "Shoddy armor sewn from shafra leather, it protects you more from the cold then anything else."
	icon_state = "leatherarmor"
	item_state = "leatherarmor"

/obj/item/clothing/suit/armor/grim/hiver/smuggler
	armor_repair_type = /singleton/armor_repair/flak
	default_quality = QUALITY_AVERAGE
	body_parts_covered = LEGS|ARMS|FULL_TORSO
	name = "light overcoat"
	desc = "A light overcoat with inside pockets."
	icon_state = "scum"
	item_state = "scum"
