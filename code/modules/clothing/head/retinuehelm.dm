
// The Governor Stuff


/obj/item/clothing/head/helmet/pilgrimcap/inquisitor
	name = "cappello romano"
	default_quality = QUALITY_AVERAGE
	desc = "A round, broad-brimmed hat favoured by the more traditional clergy of the Ministorum."
	icon_state = "brim-hat"
	item_state = "brim-hat"
	flags_inv = BLOCKHEADHAIR
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE-100
	min_cold_protection_temperature = HELMET_MIN_COLD_PROTECTION_TEMPERATURE
	slowdown_general = 0
	disorientation = 0
	armor = list(
		melee = ARMOR_MELEE_FLAK,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_TEN,
		bio = ARMOR_BIO_THIRTY-10,
		rad = ARMOR_RAD_THIRTY+5,
		bomb = ARMOR_BOMB_TEN+5
	)

/obj/item/clothing/head/helmet/pilgrimcap/hospitallerhelm
	name = "blessed head garments"
	default_quality = QUALITY_AVERAGE
	desc = "A consecrated head covering of the Adepta Sororitas."
	icon_state = "surgcap"
	item_state = "surgcap"
	flags_inv = BLOCKHEADHAIR
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE-100
	min_cold_protection_temperature = HELMET_MIN_COLD_PROTECTION_TEMPERATURE
	slowdown_general = 0
	disorientation = 0
	armor = list(
		melee = ARMOR_MELEE_FLAK,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_TEN,
		bio = ARMOR_BIO_THIRTY-10,
		rad = ARMOR_RAD_THIRTY+5,
		bomb = ARMOR_BOMB_TEN+5
	)

/obj/item/clothing/head/helmet/pilgrimcap/chaossack
	name = "cultist sack"
	default_quality = QUALITY_AVERAGE
	desc = "A rough sack hood. The cloth over the mouth is stiff with dried spittle."
	icon_state = "cult_chanter_item"
	item_state = "cult_chanter"
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE-100
	min_cold_protection_temperature = HELMET_MIN_COLD_PROTECTION_TEMPERATURE
	slowdown_general = 0
	disorientation = 0

/obj/item/clothing/head/helmet/pilgrimcap/roguetrader
	name = "Rogue Trader's cap"
	default_quality = QUALITY_AVERAGE
	desc = "An expensive voidfarer's cap bearing the badge of a Rogue Trader."
	icon_state = "fancyhat"
	item_state = "fancyhat"
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE-100
	min_cold_protection_temperature = HELMET_MIN_COLD_PROTECTION_TEMPERATURE
	slowdown_general = 0
	disorientation = 0
	armor = list(
		melee = ARMOR_MELEE_FLAK,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_TEN,
		bio = ARMOR_BIO_THIRTY-10,
		rad = ARMOR_RAD_THIRTY+5,
		bomb = ARMOR_BOMB_TEN+5
	)

/obj/item/clothing/head/helmet/pilgrimcap/roguetrader/big
	name = "Rogue Trader's big hat"
	default_quality = QUALITY_AVERAGE
	desc = "A Rogue Trader's hat with a brim broad enough to shade both shoulders."
	icon_state = "bighat"
	item_state = "rtdriphat"

/obj/item/clothing/head/helmet/pilgrimcap/roguetrader/formal
	name = "parade hat"
	default_quality = QUALITY_AVERAGE
	desc = "A white parade hat. Its stiff crown has kept its shape through years in a hatbox."
	icon_state = "officercap"
	item_state = "officercap"

/obj/item/clothing/head/helmet/pilgrimcap/roguetrader/alt
	name = "Rogue Trader's hat"
	default_quality = QUALITY_AVERAGE
	desc = "A richly trimmed hat in the colours of the Trader's household."
	icon_state = "capcap"
	item_state = "capcap"

/obj/item/clothing/head/helmet/pilgrimcap/roguetrader/tricorn
	name = "fanciful tricorn"
	default_quality = QUALITY_AVERAGE
	desc = "A lightly armoured tricorn bought in an alley on Ithaka. The xenos who sold it swore the Chapter Master of the Iron Snakes had lost it fighting a great sea wyrm."
	icon_state = "tradertricorn"
	item_state = "tradertricorn"

/obj/item/clothing/head/helmet/pilgrimcap/roguetrader/seneschal
	name = "seneschal's cap"
	default_quality = QUALITY_AVERAGE
	desc = "The cap of a Seneschal. The badge on the band is a copy of the household seal."
	icon_state = "chaperon"
	item_state = "chaperon"

/obj/item/clothing/head/helmet/pilgrimcap/roguetrader/prince
	name = "prince's helm"
	default_quality = QUALITY_AVERAGE
	desc = "A finely worked helm of the Border Prince."
	icon_state = "prince"
	item_state = "prince"
	body_parts_covered = HEAD|FACE|EYES

// Inquisition Stuff
/obj/item/clothing/head/helmet/inquisition
	min_pressure_protection = 0
	armor_repair_type = /singleton/armor_repair/carapace
	default_quality = QUALITY_GOOD
	name = "carapace helm"
	desc = "A carapace helm of the pattern issued to Inquisitorial storm troopers."
	icon_state = "cerberus"
	item_state = "cerberus"
	slowdown_general = 0.01
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+200
	max_pressure_protection = VOIDSUIT_MAX_PRESSURE
	disorientation = 0.75
	flags_inv = BLOCKHEADHAIR
	body_parts_covered = FACE|EYES|HEAD
	armor = list(
		melee = ARMOR_MELEE_CARAPACE+1,
		bullet = ARMOR_BALLISTIC_CARAPACE+2,
		laser = ARMOR_LASER_CARAPACE+2,
		energy = ARMOR_ENERGY_TEN+21,
		bio = ARMOR_BIO_THIRTY+28,
		rad = ARMOR_RAD_THIRTY+35,
		bomb = ARMOR_BOMB_TEN+8
		)

/obj/item/clothing/head/helmet/inquisition/acolyte
	min_pressure_protection = null
	name = "carapace helm"
	default_quality = QUALITY_GOOD
	desc = "A plain carapace helmet issued to new hands in an Inquisitorial retinue."
	icon_state = "inq_helm"
	item_state = "inq_helm"
	slowdown_general = 0.01
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+200
	disorientation = 0.5 // Same as cerberus.
	body_parts_covered = FACE|EYES|HEAD
	armor = list(
		melee = ARMOR_MELEE_CARAPACE-1,
		bullet = ARMOR_BALLISTIC_CARAPACE,
		laser = ARMOR_LASER_CARAPACE,
		energy = ARMOR_ENERGY_TEN+6,
		bio = ARMOR_BIO_THIRTY+28,
		rad = ARMOR_RAD_THIRTY+35,
		bomb = ARMOR_BOMB_TEN+8
		)

/obj/item/clothing/head/helmet/inquisition/shrouded
	name = "shrouded carapace helm"
	default_quality = QUALITY_GOOD
	desc = "A shroud covers the carapace shell and conceals the insignia of a senior agent of the Inquisition."
	icon_state = "ihhelmet"
	item_state = "ihhelmet"
	slowdown_general = 0.012
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+300
	disorientation = 0.75
	flags_inv = HIDEEARS|BLOCKHEADHAIR
	body_parts_covered = FACE|EYES|HEAD
	armor = list(
		melee = ARMOR_MELEE_CARAPACE,
		bullet = ARMOR_BALLISTIC_CARAPACE+1,
		laser = ARMOR_LASER_CARAPACE+1,
		energy = ARMOR_ENERGY_TEN+10,
		bio = ARMOR_BIO_THIRTY+38,
		rad = ARMOR_RAD_THIRTY+45,
		bomb = ARMOR_BOMB_TEN+13
		)

/obj/item/clothing/head/helmet/inquisition/stealth
	min_pressure_protection = null
	name = "shrouded stealth helm"
	default_quality = QUALITY_GOOD
	desc = "A close-fitting helm of the Vindicare Temple. The hood leaves only a narrow opening for the sight."
	icon_state = "stealth_rig_sealed"
	item_state = "stealth_rig_sealed"
	slowdown_general = 0.008 // Tech helmet
	max_pressure_protection = LIGHT_RIG_MAX_PRESSURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+400
	disorientation = 0.75
	flags_inv = HIDEMASK|HIDEEARS|BLOCKHEADHAIR
	body_parts_covered = FACE|EYES|HEAD
	armor = list(
		melee = ARMOR_MELEE_CARAPACE,
		bullet = ARMOR_BALLISTIC_CARAPACE+1,
		laser = ARMOR_LASER_CARAPACE+1,
		energy = ARMOR_ENERGY_TEN+10,
		bio = ARMOR_BIO_THIRTY+38,
		rad = ARMOR_RAD_THIRTY+45,
		bomb = ARMOR_BOMB_TEN+13
		)

/obj/item/clothing/head/helmet/inquisition/ordos
	min_pressure_protection = null
	name = "Inquisitorial armoured hat"
	default_quality = QUALITY_GOOD
	desc = "A broad-brimmed hat with a thin plate of armour sewn inside the crown."
	icon_state = "hereticushat"
	item_state = "hereticushat"
	slowdown_general = 0.012
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+300
	disorientation = 0.75
	body_parts_covered = HEAD
	slowdown_general = 0.065
	armor = list(
		melee = ARMOR_MELEE_CARAPACE,
		bullet = ARMOR_BALLISTIC_CARAPACE,
		laser = ARMOR_LASER_CARAPACE,
		energy = ARMOR_ENERGY_TEN+25,
		bio = ARMOR_BIO_THIRTY+40,
		rad = ARMOR_RAD_THIRTY+50,
		bomb = ARMOR_BOMB_THIRTY+5
	)

/obj/item/clothing/head/helmet/inquisition/ordos/hereticus
 	name = "Ordo Hereticus hat"
 	default_quality = QUALITY_GOOD
 	desc = "A stiff hat bearing the badge of the Ordo Hereticus."
 	icon_state = "brim-hat"
 	item_state = "brim-hat"

// SISTERS OF BATTLE

/obj/item/clothing/head/helmet/sisterofbattle
	min_pressure_protection = 0
	armor_repair_type = /singleton/armor_repair/power
	default_quality = QUALITY_MASTERWORK
	name = "Sacred Rose power helmet"
	desc = "A white helm bearing the rose of the Order of the Sacred Rose."
	icon_state = "sister"
	item_state = "sister"
	slowdown_general = 0.008
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+1600
	max_pressure_protection = RIG_MAX_PRESSURE
	disorientation = 0.75
	flags_inv = HIDEMASK|HIDEEARS|BLOCKHEADHAIR
	body_parts_covered = FACE|EYES|HEAD
	armor = list(
		melee = ARMOR_MELEE_POWER_ARM-1,
		bullet = ARMOR_BALLISTIC_POWER_ARMOUR-1,
		laser = ARMOR_LASER_POWER_ARMOUR-1,
		energy = ARMOR_ENERGY_TEN+35,
		bio = ARMOR_BIO_THIRTY+84,
		rad = ARMOR_RAD_THIRTY+86,
		bomb = ARMOR_BOMB_THIRTY+10
	)

/obj/item/clothing/head/helmet/sisterofbattle/repentia
	min_pressure_protection = null
	armor_repair_type = /singleton/armor_repair/flak_helmet
	default_quality = QUALITY_AVERAGE
	name = "Repentia flak hood"
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE
	max_pressure_protection = SPACE_SUIT_MAX_PRESSURE
	armor = list(
		melee = ARMOR_MELEE_FLAK,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_TEN,
		bio = ARMOR_BIO_THIRTY,
		rad = ARMOR_RAD_THIRTY,
		bomb = ARMOR_BOMB_TEN
	)
	desc = "A penitent's cowl. Old blood has darkened the embroidery round the face."
	icon_state = "repentia_hood"
	item_state = "repentia_hood"

/obj/item/clothing/head/helmet/sisterofbattle/mlsister
	name = "Martyred Lady power helmet"
	default_quality = QUALITY_MASTERWORK
	desc = "A black power helm bearing the insignia of the Order of Our Martyred Lady."
	icon_state = "mlsister"
	item_state = "mlsister"

/obj/item/clothing/head/helmet/sisterofbattle/brsister
	name = "Bloody Rose power helmet"
	default_quality = QUALITY_MASTERWORK
	desc = "A red and black helm of the Order of the Bloody Rose."
	icon_state = "brsister"
	item_state = "brsister"
