/obj/item/clothing/accessory/armor_plate
	armor_repair_type = /singleton/armor_repair/metal
	name = "light flak plates"
	desc = "Thin layers of flak cloth stitched over a light steel backing."
	icon = 'icons/obj/clothing/obj_suit.dmi'
	icon_state = "armor_light"
	item_flags = ITEM_FLAG_THICKMATERIAL | ITEM_FLAG_AIRTIGHT
	body_parts_covered = UPPER_TORSO|LOWER_TORSO
	cold_protection = UPPER_TORSO|LOWER_TORSO
	heat_protection = UPPER_TORSO|LOWER_TORSO
	max_pressure_protection = VOIDSUIT_MAX_PRESSURE
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+200
	min_pressure_protection = 0
	slowdown = 0.03
	armor = list(
		melee = 1,
		bullet = 1,
		laser = 0,
		energy = 1,
		bio = 4,
		rad = 5,
		bomb = 1
		)
	slot = ACCESSORY_SLOT_ARMOR_CHEST
	flags_inv = null

/obj/item/clothing/accessory/armor_plate/flak
	armor_repair_type = /singleton/armor_repair/plating
	name = "medium flak plates"
	desc = "A plasteel backing stiffens these layers of tightly woven flak cloth."
	icon_state = "armor_medium"
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+300
	armor = list(
		melee = 1,
		bullet = 1,
		laser = 1,
		energy = 2,
		bio = 6,
		rad = 7,
		bomb = 2
		)
	slowdown = 0.04

/obj/item/clothing/accessory/armor_plate/nurgle
	name = "Nurgle plates"
	desc = "Pitted plates packed with layers of foul, spongy matter. The metal buckles under heat."
	icon_state = "armor_medium"
	max_pressure_protection = LIGHT_RIG_MAX_PRESSURE
	color = COLOR_PAKISTAN_GREEN
	item_flags = ITEM_FLAG_THICKMATERIAL | ITEM_FLAG_AIRTIGHT
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+400
	cold_protection = FULL_BODY // CHAOS PROTECTION
	armor = list(
		melee = 1,
		bullet = 3,
		laser = 1,
		energy = 2,
		bio = 26,
		rad = 27,
		bomb = 4
		)
	slowdown = 0.05

/obj/item/clothing/accessory/armor_plate/nurgleheavy
	name = "heavy Nurgle plates"
	desc = "Thick slabs of pitted metal. A foul, spongy growth fills the gaps and shrivels at the slightest heat."
	icon_state = "armor_medium"
	color = COLOR_PAKISTAN_GREEN
	item_flags = ITEM_FLAG_THICKMATERIAL | ITEM_FLAG_AIRTIGHT
	max_pressure_protection = LIGHT_RIG_MAX_PRESSURE
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+400
	cold_protection = FULL_BODY // CHAOS PROTECTION
	armor = list(
		melee = 1,
		bullet = 3,
		laser = 1,
		energy = 4,
		bio = 26,
		rad = 27,
		bomb = 6
		)
	slowdown = 0.055

/obj/item/clothing/accessory/armor_plate/tzeentch
	name = "exotic plates"
	desc = "Thin plates of alien manufacture. The colours in the surface change as the plates turn in the light."
	icon_state = "armor_medium"
	color = COLOR_PALE_PURPLE_GRAY
	item_flags = ITEM_FLAG_THICKMATERIAL | ITEM_FLAG_AIRTIGHT
	max_pressure_protection = LIGHT_RIG_MAX_PRESSURE
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+400
	cold_protection = FULL_BODY // CHAOS PROTECTION
	armor = list(
		melee = 0,
		bullet = 2,
		laser = 4,
		energy = 8,
		bio = 16,
		rad = 17,
		bomb = 6
		)
	slowdown = 0.05

/obj/item/clothing/accessory/armor_plate/flakheavy
	armor_repair_type = /singleton/armor_repair/plating
	name = "heavy flak plates"
	desc = "Heavy plasteel plates backed with several thicknesses of flak cloth."
	icon_state = "armor_medium"
	item_flags = ITEM_FLAG_THICKMATERIAL | ITEM_FLAG_AIRTIGHT
	max_pressure_protection = LIGHT_RIG_MAX_PRESSURE
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+400
	armor = list(
		melee = 2,
		bullet = 2,
		laser = 2,
		energy = 4,
		bio = 10,
		rad = 11,
		bomb = 4
		)
	slowdown = 0.045

/obj/item/clothing/accessory/armor_plate/flaklamellar
	name = "lamellar flak plates"
	desc = "Narrow strips of flak armour laced together in overlapping rows."
	icon_state = "armor_medium"
	item_flags = ITEM_FLAG_THICKMATERIAL | ITEM_FLAG_AIRTIGHT
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+450
	armor = list(
		melee = 1,
		bullet = 1,
		laser = 1,
		energy = 2,
		bio = 6,
		rad = 7,
		bomb = 2
		)
	slowdown = 0.025 // Lighter weight, allows for better mobility

/obj/item/clothing/accessory/armor_plate/flaktribal
	name = "tribal flak lamellar"
	desc = "Pieces of salvaged flak plate sewn to a backing of cured xenos hide."
	icon_state = "armor_medium"
	color = COLOR_BEASTY_BROWN
	item_flags = ITEM_FLAG_THICKMATERIAL | ITEM_FLAG_AIRTIGHT
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+450
	slowdown = 0.02
	armor = list(
		melee = 1,
		bullet = 1,
		laser = 0,
		energy = 1,
		bio = 8,
		rad = 9,
		bomb = 2
		)

/obj/item/clothing/accessory/armor_plate/carapace
	armor_repair_type = /singleton/armor_repair/carapace
	name = "carapace plates"
	desc = "Rigid carapace plates with an ablative outer coating."
	icon_state = "armor_tactical"
	item_flags = ITEM_FLAG_THICKMATERIAL | ITEM_FLAG_AIRTIGHT
	max_pressure_protection = LIGHT_RIG_MAX_PRESSURE
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+500
	armor = list(
		melee = 2,
		bullet = 3,
		laser = 2,
		energy = 4,
		bio = 10,
		rad = 11,
		bomb = 6
		)

	slowdown = 0.05

/obj/item/clothing/accessory/armor_plate/carapacemaster
	armor_repair_type = /singleton/armor_repair/carapace
	name = "masterwork carapace plates"
	desc = "Finely fitted carapace plates. Even at the edges the ablative coating is quite uniform."
	icon_state = "armor_tactical"
	item_flags = ITEM_FLAG_THICKMATERIAL | ITEM_FLAG_AIRTIGHT
	max_pressure_protection = LIGHT_RIG_MAX_PRESSURE
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+600
	armor = list(
		melee = 3,
		bullet = 3,
		laser = 3,
		energy = 6,
		bio = 11,
		rad = 12,
		bomb = 7
		)

	slowdown = 0.05

/obj/item/clothing/accessory/armor_plate/carapaceheavy
	armor_repair_type = /singleton/armor_repair/carapace
	name = "heavy carapace plates"
	desc = "Thick carapace plates built up from layers of ceramic composite. A heavy backing holds the fractured pieces together after a hit."
	icon_state = "armor_merc"
	item_flags = ITEM_FLAG_THICKMATERIAL | ITEM_FLAG_AIRTIGHT
	max_pressure_protection = LIGHT_RIG_MAX_PRESSURE
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+650
	armor = list(
		melee = 3,
		bullet = 3,
		laser = 3,
		energy = 6,
		bio = 11,
		rad = 12,
		bomb = 7
		)
	slowdown = 0.055

/obj/item/clothing/accessory/armor_plate/padding
	armor_repair_type = /singleton/armor_repair/cloth
	name = "light padding"
	desc = "A thin garment lining with the stitches cut away at the seams."
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+200
	icon = 'icons/obj/clothing/obj_suit.dmi'
	icon_state = "helmcover_green"
	max_pressure_protection = null
	color = COLOR_BEASTY_BROWN
	body_parts_covered = UPPER_TORSO|LOWER_TORSO
	slowdown = 0
	armor = list(
		melee = 0,
		bullet = 0,
		laser = 0,
		energy = 0,
		bio = 4,
		rad = 5,
		bomb = 1
		)

/obj/item/clothing/accessory/armor_plate/paddingheavy
	armor_repair_type = /singleton/armor_repair/cloth
	name = "heavy padding"
	desc = "A heavy quilted lining cut out of a garment. Loose threads still cling to it."
	icon = 'icons/obj/clothing/obj_suit.dmi'
	icon_state = "helmcover_green"
	color = COLOR_BEASTY_BROWN
	item_flags = ITEM_FLAG_THICKMATERIAL | ITEM_FLAG_AIRTIGHT
	body_parts_covered = UPPER_TORSO|LOWER_TORSO
	max_pressure_protection = SPACE_SUIT_MAX_PRESSURE
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+350
	slowdown = 0.01
	armor = list(
		melee = 1,
		bullet = 0,
		laser = 0,
		energy = 1,
		bio = 8,
		rad = 9,
		bomb = 2
		)

/obj/item/clothing/accessory/armor_plate/paddingbio
	armor_repair_type = /singleton/armor_repair/cloth
	name = "medicae hazard lining"
	desc = "A treated lining cut from a medicae garment. It smells faintly of disinfectant."
	icon = 'icons/obj/clothing/obj_suit.dmi'
	icon_state = "helmcover_green"
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+400
	max_pressure_protection = SPACE_SUIT_MAX_PRESSURE
	item_flags = ITEM_FLAG_THICKMATERIAL | ITEM_FLAG_AIRTIGHT
	color = COLOR_BEASTY_BROWN
	body_parts_covered = UPPER_TORSO|LOWER_TORSO
	slowdown = 0.01
	armor = list(
		melee = 1,
		bullet = 0,
		laser = 0,
		energy = 1,
		bio = 18,
		rad = 19,
		bomb = 2
		)

/obj/item/clothing/accessory/armor_plate/paddingmech
	armor_repair_type = /singleton/armor_repair/cloth
	name = "hazard padding"
	desc = "A layer of treated cloth cut from a Mechanicus work suit."
	icon = 'icons/obj/clothing/obj_suit.dmi'
	icon_state = "helmcover_green"
	item_flags = ITEM_FLAG_THICKMATERIAL | ITEM_FLAG_AIRTIGHT
	max_pressure_protection = VOIDSUIT_MAX_PRESSURE
	color = COLOR_BEASTY_BROWN
	body_parts_covered = UPPER_TORSO|LOWER_TORSO
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+550
	slowdown = 0.035
	armor = list(
		melee = 1,
		bullet = 1,
		laser = 1,
		energy = 4,
		bio = 24,
		rad = 24,
		bomb = 4
		)

/obj/item/clothing/accessory/armor_plate/mechplate
	name = "hazard plating"
	desc = "A set of protective inserts taken from a Tech-Priest's hazard suit."
	icon = 'icons/obj/clothing/obj_suit.dmi'
	icon_state = "helmcover_green"
	item_flags = ITEM_FLAG_THICKMATERIAL | ITEM_FLAG_AIRTIGHT
	color = COLOR_BEASTY_BROWN
	body_parts_covered = UPPER_TORSO|LOWER_TORSO
	max_pressure_protection = LIGHT_RIG_MAX_PRESSURE
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+700
	slowdown = 0.065
	armor = list(
		melee = 2,
		bullet = 2,
		laser = 2,
		energy = 8,
		bio = 26,
		rad = 26,
		bomb = 8
		)

/obj/item/clothing/accessory/armor_plate/mechplatemagos
	name = "special hazard plating"
	desc = "A set of heavy hazard plates with the mark of the Mechanicus on the reverse."
	icon = 'icons/obj/clothing/obj_suit.dmi'
	icon_state = "helmcover_green"
	item_flags = ITEM_FLAG_THICKMATERIAL | ITEM_FLAG_AIRTIGHT
	color = COLOR_BEASTY_BROWN
	body_parts_covered = UPPER_TORSO|LOWER_TORSO
	max_pressure_protection = LIGHT_RIG_MAX_PRESSURE
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+700
	slowdown = 0.075
	armor = list(
		melee = 3,
		bullet = 3,
		laser = 3,
		energy = 10,
		bio = 28,
		rad = 28,
		bomb = 12
		)

/obj/item/clothing/accessory/armor_plate/bodyglove
	armor_repair_type = /singleton/armor_repair/cloth
	name = "undersuit bodyglove"
	desc = "A thin, flexible bodyglove. There's little bulk to it, even at the seams."
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE
	cold_protection = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS
	heat_protection = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS
	max_pressure_protection = SPACE_SUIT_MAX_PRESSURE
	siemens_coefficient = 0.1
	item_flags = ITEM_FLAG_THICKMATERIAL | ITEM_FLAG_AIRTIGHT
	icon = 'icons/obj/clothing/uniforms.dmi'
	icon_state = "jensen_s"
	overlay_state = "ubacblue"
	slot_flags = SLOT_TIE
	slot = ACCESSORY_SLOT_UTILITY
	accessory_flags = ACCESSORY_REMOVABLE | ACCESSORY_HIGH_VISIBILITY
	w_class = ITEM_SIZE_NORMAL
	blood_overlay_type = "armor"
	slowdown = 0.02
	armor = list(
		melee = 0,
		bullet = 1,
		laser = 1,
		energy = 2,
		bio = 5,
		rad = 5,
		bomb = 2
		)

/obj/item/clothing/accessory/armor_plate/bodyglove/examine(mob/user, distance)
	. = ..()
	if(!parent && user.Adjacent(src))
		to_chat(user, SPAN_NOTICE("It fits over a uniform in place of webbing."))

/obj/item/clothing/accessory/armor_plate/bodyglovebio
	parent_type = /obj/item/clothing/accessory/armor_plate/bodyglove
	name = "biohazard bodyglove"
	desc = "A close-fitting polymer liner for a uniform. The sealed weave offers protection against chemical contamination."
	icon_state = "robotics"
	overlay_state = "ubactan"
	armor = list(
		melee = 0,
		bullet = 0,
		laser = 0,
		energy = 4,
		rad = 15,
		bio = 15,
		bomb = 5
		)

/obj/item/clothing/accessory/armor_plate/bodyglovemech
	parent_type = /obj/item/clothing/accessory/armor_plate/bodyglove
	name = "Mechanicus bodyglove"
	desc = "A Mechanicus uniform liner with a fine carapace mesh between the layers. The weave offers some protection against contamination and radiation."
	icon_state = "robotics"
	overlay_state = "ubactan"
	color = "#bc6660"
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+50
	slowdown = 0.03
	armor = list(
		melee = 0,
		bullet = 1,
		laser = 1,
		energy = 8,
		rad = 20,
		bio = 20,
		bomb = 5
		)

/obj/item/clothing/accessory/armor_plate/bodyglove2
	parent_type = /obj/item/clothing/accessory/armor_plate/bodyglove
	name = "armoured bodyglove"
	desc = "A reinforced uniform liner. Extra layers of protective mesh stiffen the fabric at the joints."
	icon_state = "robotics"
	overlay_state = "ubacblack"
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE+40
	siemens_coefficient = 1
	slowdown = 0.04
	armor = list(
		melee = 1,
		bullet = 2,
		laser = 2,
		energy = 4,
		bio = 5,
		rad = 5,
		bomb = 4
		)

/obj/item/clothing/accessory/armor_plate/bodyglove2/get_mob_overlay(mob/user_mob, slot)
	. = ..()
	if(. && slot == slot_w_uniform_str)
		var/image/liner = .
		liner.AddOverlays(overlay_image(accessory_icons[slot], "kneepads", null, RESET_COLOR))

/obj/item/clothing/accessory/armor_plate/bodyglovecatachan
	parent_type = /obj/item/clothing/accessory/armor_plate/bodyglovebio
	name = "Catachan field bodyglove"
	desc = "A Mechanicus work liner issued for contaminated terrain. The treated fabric offers no protection against weapons."
	overlay_state = "ubacgreen"
	color = "#cfdfbe"
	min_cold_protection_temperature = T0C - 15
	max_heat_protection_temperature = T0C + 90
	armor = list(bio = 15, rad = 15)
