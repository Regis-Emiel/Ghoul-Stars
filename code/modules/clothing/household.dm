/singleton/power_armour/civilian/knight/Initialize()
	. = ..()
	modifiers["melee_damage"] = 1

/obj/item/clothing/under/household
	name = "black household underdress"
	desc = "A close-fitting black suit with quilted sleeves and breeches. The cuffs end in soft rubber seals."
	icon = 'icons/map_project/port/household.dmi'
	icon_override = 'icons/map_project/port/household.dmi'
	icon_state = "lining"
	species_restricted = list(SPECIES_HUMAN)
	body_parts_covered = LOWER_TORSO|ARMS|LEGS
	cold_protection = LOWER_TORSO|ARMS|LEGS
	min_cold_protection_temperature = SPACE_SUIT_MIN_COLD_PROTECTION_TEMPERATURE
	min_pressure_protection = 0
	armor = list(melee = ARMOR_MELEE_BASIC)

/obj/item/clothing/accessory/armor_plate/flakheavy/household
	armor_repair_type = /singleton/armor_repair/carapace
	name = "heavy flak breastplate"
	desc = "A short plasteel breastplate backed with layers of flak cloth. It stops just above the waist."
	icon = 'icons/map_project/port/household.dmi'
	icon_override = 'icons/map_project/port/household.dmi'
	icon_state = "breast"
	body_parts_covered = UPPER_TORSO
	cold_protection = UPPER_TORSO
	heat_protection = UPPER_TORSO

/obj/item/clothing/suit/armor/knight
	min_pressure_protection = 0
	armor_repair_type = /singleton/armor_repair/power
	default_quality = QUALITY_MASTERWORK
	name = "household knight's power armour"
	desc = "A deep gorget of gilt steel rises from the breastplate. Short lengths of ribbed hose feed the servos beneath the pauldrons."
	icon = 'icons/map_project/port/household.dmi'
	icon_state = "knight_coat_icon"
	item_state = "knight_coat_icon"
	item_icons = list(slot_wear_suit_str = 'icons/map_project/port/household.dmi', slot_l_hand_str = 'icons/map_project/port/household.dmi', slot_r_hand_str = 'icons/map_project/port/household.dmi')
	item_state_slots = list(slot_wear_suit_str = "knight_coat", slot_l_hand_str = "knight_coat_icon_l", slot_r_hand_str = "knight_coat_icon_r")
	species_restricted = list(SPECIES_HUMAN)
	min_cold_protection_temperature = SPACE_SUIT_MIN_COLD_PROTECTION_TEMPERATURE
	power_armour_grade = /singleton/power_armour/civilian/knight
	w_class = ITEM_SIZE_GARGANTUAN
	body_parts_covered = FULL_TORSO|ARMS|LEGS
	cold_protection = FULL_TORSO|ARMS|LEGS
	slowdown_general = 0.14
	armor = list(melee = 15, bullet = 36, laser = 36, energy = 35, bomb = 35)

/obj/item/clothing/suit/armor/grim/retainer
	min_pressure_protection = 0
	name = "flak lamellar suit"
	default_quality = QUALITY_AVERAGE
	desc = "A long coat of heavy black cloth, split behind for riding. Overlapping leather guards protect the shoulders and wrists. A pocket inside the breast takes a flak plate."
	icon = 'icons/map_project/port/household.dmi'
	icon_state = "retainer_coat_icon"
	item_state = "retainer_coat_icon"
	item_icons = list(slot_wear_suit_str = 'icons/map_project/port/household.dmi', slot_l_hand_str = 'icons/map_project/port/household.dmi', slot_r_hand_str = 'icons/map_project/port/household.dmi')
	item_state_slots = list(slot_wear_suit_str = "retainer_coat", slot_l_hand_str = "retainer_coat_icon_l", slot_r_hand_str = "retainer_coat_icon_r")
	species_restricted = list(SPECIES_HUMAN)
	min_cold_protection_temperature = SPACE_SUIT_MIN_COLD_PROTECTION_TEMPERATURE
	body_parts_covered = UPPER_TORSO
	cold_protection = UPPER_TORSO
	valid_accessory_slots = list(ACCESSORY_SLOT_ARMOR_CHEST)
	restricted_accessory_slots = list(ACCESSORY_SLOT_ARMOR_CHEST)
	accessories = list(/obj/item/clothing/accessory/armor_plate/flakheavy/household)
	slowdown_general = 0.01
	armor = list(melee = 9, bullet = 28, laser = 28, energy = 10, bomb = 10)

/obj/item/clothing/head/helmet/knight
	min_pressure_protection = 0
	armor_repair_type = /singleton/armor_repair/power
	default_quality = QUALITY_MASTERWORK
	name = "household knight's helm"
	desc = "A single dark lens sits in the brass brow of this ridged helm. Narrow vents run down the faceplate."
	icon = 'icons/map_project/port/household.dmi'
	icon_state = "knight_helm_icon"
	item_state = "knight_helm_icon"
	icon_override = 'icons/map_project/port/household.dmi'
	item_state_slots = list(slot_head_str = "knight_helm")
	species_restricted = list(SPECIES_HUMAN)
	min_cold_protection_temperature = SPACE_HELMET_MIN_COLD_PROTECTION_TEMPERATURE
	body_parts_covered = HEAD|FACE|EYES
	flags_inv = HIDEMASK|HIDEEARS|HIDEEYES|HIDEFACE|BLOCKHAIR
	item_flags = ITEM_FLAG_THICKMATERIAL|ITEM_FLAG_AIRTIGHT
	armor = list(melee = 14, bullet = 35, laser = 35, energy = 30, bomb = 30)

/obj/item/clothing/head/helmet/retainer
	min_pressure_protection = 0
	name = "flak lamellar helm"
	default_quality = QUALITY_AVERAGE
	desc = "A black glass visor curves down to meet a small round respirator. A steel pipe runs beneath each cheek."
	icon = 'icons/map_project/port/household.dmi'
	icon_state = "retainer_helm_icon"
	item_state = "retainer_helm_icon"
	icon_override = 'icons/map_project/port/household.dmi'
	item_state_slots = list(slot_head_str = "retainer_helm")
	species_restricted = list(SPECIES_HUMAN)
	min_cold_protection_temperature = SPACE_HELMET_MIN_COLD_PROTECTION_TEMPERATURE
	body_parts_covered = HEAD|FACE|EYES
	flags_inv = HIDEMASK|HIDEEARS|HIDEEYES|HIDEFACE|BLOCKHAIR
	item_flags = ITEM_FLAG_THICKMATERIAL|ITEM_FLAG_AIRTIGHT
	armor = list(melee = 10, bullet = 28, laser = 28, energy = 10, bomb = 12)

/obj/item/clothing/gloves/knight
	min_pressure_protection = 0
	armor_repair_type = /singleton/armor_repair/power
	name = "gilt gauntlets"
	desc = "Small steel plates overlap across each knuckle. A narrow gilt rim runs round the cuff."
	icon = 'icons/map_project/port/household.dmi'
	icon_state = "knight_gloves_icon"
	item_state = "knight_gloves_icon"
	icon_override = 'icons/map_project/port/household.dmi'
	item_state_slots = list(slot_gloves_str = "knight_gloves")
	species_restricted = list(SPECIES_HUMAN)
	min_cold_protection_temperature = SPACE_SUIT_MIN_COLD_PROTECTION_TEMPERATURE
	armor = list(melee = 13, bullet = 32, laser = 32, energy = 20, bomb = 20)

/obj/item/clothing/gloves/retainer
	min_pressure_protection = 0
	armor_repair_type = /singleton/armor_repair/leather
	name = "household leather gloves"
	desc = "Soft black leather gloves with a second skin of rubber inside."
	icon = 'icons/map_project/port/household.dmi'
	icon_state = "retainer_gloves_icon"
	item_state = "retainer_gloves_icon"
	icon_override = 'icons/map_project/port/household.dmi'
	item_state_slots = list(slot_gloves_str = "retainer_gloves")
	species_restricted = list(SPECIES_HUMAN)
	min_cold_protection_temperature = SPACE_SUIT_MIN_COLD_PROTECTION_TEMPERATURE
	armor = list(melee = 6)

/obj/item/clothing/shoes/knight
	min_pressure_protection = 0
	armor_repair_type = /singleton/armor_repair/power
	name = "gilt sabatons"
	desc = "Articulated steel shoes with brass edging and thick, grooved soles."
	icon = 'icons/map_project/port/household.dmi'
	icon_state = "knight_boots_icon"
	item_state = "knight_boots_icon"
	icon_override = 'icons/map_project/port/household.dmi'
	item_state_slots = list(slot_shoes_str = "knight_boots")
	species_restricted = list(SPECIES_HUMAN)
	min_cold_protection_temperature = SPACE_SUIT_MIN_COLD_PROTECTION_TEMPERATURE
	armor = list(melee = 14, bullet = 34, laser = 34, energy = 24, bomb = 24)

/obj/item/clothing/shoes/retainer
	min_pressure_protection = 0
	armor_repair_type = /singleton/armor_repair/leather
	name = "household riding boots"
	desc = "Stiff black riding boots with reinforced toes and a pressure seal inside each cuff."
	icon = 'icons/map_project/port/household.dmi'
	icon_state = "retainer_boots_icon"
	item_state = "retainer_boots_icon"
	icon_override = 'icons/map_project/port/household.dmi'
	item_state_slots = list(slot_shoes_str = "retainer_boots")
	species_restricted = list(SPECIES_HUMAN)
	min_cold_protection_temperature = SPACE_SUIT_MIN_COLD_PROTECTION_TEMPERATURE
	armor = list(melee = 9)

/obj/item/material/twohanded/ravenor/sword/broadsword/adamantine/household
	name = "adamantine greatsword"
	default_quality = QUALITY_AVERAGE
	desc = "A long, straight blade of dark adamantium. Only the last few inches sweep up towards the point. The leather grip has room for both hands."
	icon = 'icons/map_project/port/household.dmi'
	icon_override = 'icons/map_project/port/household.dmi'
	icon_state = "greatblade"
	item_state = "greatblade"
	default_material = MATERIAL_ADAMANTIUM
	force_multiplier = 0.55 // Match the adamantine broadsword with actual adamantium.
	color = null
	slot_flags = SLOT_BACK

/obj/item/material/twohanded/ravenor/sword/broadsword/adamantine/household/get_icon_state(mob/user_mob, slot)
	if(slot == slot_back_str)
		return "greatblade_back"
	return ..()

/obj/item/material/sword/household
	name = "household shortsword"
	default_quality = QUALITY_AVERAGE
	desc = "The steel blade has a straight back and a short, upswept point. A plain brass crossguard sits close against the hand."
	icon = 'icons/map_project/port/household.dmi'
	icon_override = 'icons/map_project/port/household.dmi'
	icon_state = "shortblade"
	item_state = "shortblade"
	item_state_slots = list(slot_belt_str = "shortblade_belt")
	slot_flags = SLOT_BELT
	applies_material_colour = FALSE
	applies_material_name = FALSE
	draw_sound = "draw_sword"
	swing_sound = "bladed_med_swing"
	force_multiplier = 0.33

/obj/item/material/knife/household
	name = "household stiletto"
	default_quality = QUALITY_AVERAGE
	desc = "A slender spike of blued steel with a three-sided point. A fleck of red enamel remains in the little brass guard."
	icon = 'icons/map_project/port/household.dmi'
	icon_override = 'icons/map_project/port/household.dmi'
	icon_state = "stiletto"
	item_state = "stiletto"
	item_state_slots = list(slot_belt_str = "stiletto_belt")
	slot_flags = SLOT_BELT
	applies_material_colour = FALSE
	applies_material_name = FALSE
	w_class = ITEM_SIZE_SMALL
	edge = FALSE
	attack_verb = list("stabbed", "pierced", "impaled")
	armor_penetration = 5

/obj/item/clothing/suit/armor/grim/noble/rtcloak/suzerain
	name = "Grand Suzerain's dress coat"
	desc = "A fitted black coat with a high collar. A fine gold chain runs from the shoulder to a clasp on the breast."
	icon = 'icons/map_project/port/suzerain.dmi'
	icon_override = 'icons/map_project/port/suzerain.dmi'
	icon_state = "dress_coat_icon"
	item_state = "dress_coat_icon"
	item_state_slots = list(slot_wear_suit_str = "dress_coat")

/obj/item/melee/energy/powersword/heirloom
	name = "ancestral power sword"
	desc = "A narrow adamantium blade with a small field generator in the gilt guard. Generations of the Suzerain's family have had their names engraved along the fuller."
	default_quality = QUALITY_AVERAGE
	icon = 'icons/map_project/port/suzerain.dmi'
	icon_override = 'icons/map_project/port/suzerain.dmi'
	active_icon = "powersword_on"
	force = 18
	active_force = 28
	armor_penetration = 6
	base_parry_chance = 20
	throwforce = 8
	active_throwforce = 10
	w_class = ITEM_SIZE_LARGE
	slot_flags = SLOT_BELT

/obj/item/melee/energy/powersword/heirloom/get_icon_state(mob/user_mob, slot)
	var/state = active ? active_icon : initial(icon_state)
	return slot == slot_belt_str ? "[state]_belt" : state
