// One pattern per role. Armour with factory-fitted plates includes their material cost.
/datum/design/item/imperial/AssembleDesignName()
	..()
	if(item_name)
		name = "[category] ([item_name])"
		sort_string = "TQ[category] [item_name]"

// New Mechanicus implants always need recovered biological research.
/datum/design/item/imperial/augment/AssembleDesignInfo()
	req_tech[TECH_BIO] = max(7, req_tech[TECH_BIO])
	..()

/datum/design/item/imperial/kit
	category = "Field kit"

/datum/design/item/imperial/kit/uniform
	id = "rt_kit_uniform"
	req_tech = list(TECH_MATERIAL = 1)
	materials = list(MATERIAL_PLASTIC = 2000)
	build_path = /obj/item/clothing/under/cadian_uniform

/datum/design/item/imperial/kit/gloves
	id = "rt_kit_gloves"
	req_tech = list(TECH_MATERIAL = 3, TECH_COMBAT = 2)
	materials = list(MATERIAL_PLASTIC = 2000, MATERIAL_STEEL = 1000)
	build_path = /obj/item/clothing/gloves/thick/swat/cadian

/datum/design/item/imperial/kit/boots
	id = "rt_kit_boots"
	req_tech = list(TECH_MATERIAL = 1)
	materials = list(MATERIAL_PLASTIC = 2000, MATERIAL_STEEL = 1000)
	build_path = /obj/item/clothing/shoes/jackboots/cadian

/datum/design/item/imperial/kit/rebreather
	id = "rt_kit_rebreather"
	req_tech = list(TECH_MATERIAL = 3, TECH_BIO = 2, TECH_ENGINEERING = 2)
	materials = list(MATERIAL_PLASTIC = 2000, MATERIAL_GLASS = 1000, MATERIAL_STEEL = 1000)
	build_path = /obj/item/clothing/mask/gas/half/cadianrespirator

/datum/design/item/imperial/kit/vox
	id = "rt_kit_vox"
	req_tech = list(TECH_DATA = 2, TECH_MAGNET = 2)
	materials = list(MATERIAL_PLASTIC = 1000, MATERIAL_STEEL = 1000, MATERIAL_GLASS = 500)
	build_path = /obj/item/device/radio/headset

/datum/design/item/imperial/kit/scrip
	id = "rt_kit_scrip"
	req_tech = list(TECH_DATA = 2, TECH_ENGINEERING = 2)
	materials = list(MATERIAL_PLASTIC = 1000, MATERIAL_GLASS = 1000, MATERIAL_GOLD = 500)
	build_path = /obj/item/device/eftpos

/datum/design/item/imperial/kit/lamp
	id = "rt_kit_lamp"
	req_tech = list(TECH_POWER = 1, TECH_ENGINEERING = 1)
	materials = list(MATERIAL_STEEL = 1000, MATERIAL_GLASS = 1000)
	build_path = /obj/item/device/flashlight/lamp

/datum/design/item/imperial/kit/medicae
	id = "rt_kit_medicae"
	req_tech = list(TECH_BIO = 2, TECH_MAGNET = 2)
	materials = list(MATERIAL_PLASTIC = 1000, MATERIAL_GLASS = 1000, MATERIAL_STEEL = 1000)
	build_path = /obj/item/device/scanner/health

/datum/design/item/imperial/kit/auspecs
	id = "rt_kit_auspecs"
	req_tech = list(TECH_DATA = 3, TECH_MAGNET = 4)
	finish_tier = 3
	materials = list(MATERIAL_STEEL = 1000, MATERIAL_GLASS = 1000, MATERIAL_PLASTIC = 1000)
	build_path = /obj/item/device/auspecs

/datum/design/item/imperial/kit/auspecs/tactical
	id = "rt_kit_auspecs_tactical"
	req_tech = list(TECH_DATA = 5, TECH_MAGNET = 7)
	finish_tier = 5
	materials = list(MATERIAL_STEEL = 2000, MATERIAL_GLASS = 1000, MATERIAL_SILVER = 1000)
	build_path = /obj/item/device/auspecs/tactical

/datum/design/item/imperial/kit/auspecs/artificer
	id = "rt_kit_auspecs_artificer"
	req_tech = list(TECH_DATA = 8, TECH_MAGNET = 11, TECH_POWER = 6)
	finish_tier = 7
	materials = list(MATERIAL_PLASTEEL = 2000, MATERIAL_GLASS = 2000, MATERIAL_GOLD = 2000, MATERIAL_DIAMOND = 1000)
	build_path = /obj/item/device/auspecs/artificer

/datum/design/item/imperial/kit/pouches
	id = "rt_kit_pouches"
	req_tech = list(TECH_MATERIAL = 1)
	materials = list(MATERIAL_PLASTIC = 2000)
	build_path = /obj/item/clothing/accessory/storage/pouches

/datum/design/item/imperial/plate
	category = "Armour fittings"

/datum/design/item/imperial/plate/padding
	id = "rt_plate_padding"
	req_tech = list(TECH_MATERIAL = 1)
	materials = list(MATERIAL_PLASTIC = 1000)
	build_path = /obj/item/clothing/accessory/armor_plate/padding

/datum/design/item/imperial/plate/paddingbio
	id = "rt_plate_paddingbio"
	req_tech = list(TECH_MATERIAL = 3, TECH_BIO = 4)
	finish_tier = 3
	materials = list(MATERIAL_PLASTIC = 2000, MATERIAL_SILVER = 500)
	build_path = /obj/item/clothing/accessory/armor_plate/paddingbio

/datum/design/item/imperial/plate/flak
	id = "rt_plate_flak"
	req_tech = list(TECH_MATERIAL = 3, TECH_COMBAT = 3)
	materials = list(MATERIAL_STEEL = 2000, MATERIAL_PLASTIC = 1000)
	build_path = /obj/item/clothing/accessory/armor_plate/flak

/datum/design/item/imperial/plate/heavyflak
	id = "rt_plate_heavyflak"
	req_tech = list(TECH_MATERIAL = 5, TECH_COMBAT = 4)
	finish_tier = 3
	materials = list(MATERIAL_STEEL = 3000, MATERIAL_PLASTIC = 2000)
	build_path = /obj/item/clothing/accessory/armor_plate/flakheavy

/datum/design/item/imperial/plate/carapace
	id = "rt_plate_carapace"
	req_tech = list(TECH_MATERIAL = 6, TECH_COMBAT = 5, TECH_ENGINEERING = 4)
	finish_tier = 4
	materials = list(MATERIAL_ARMOURPLAS = 2000, MATERIAL_PLASTEEL = 1000)
	build_path = /obj/item/clothing/accessory/armor_plate/carapace

/datum/design/item/imperial/plate/heavy
	id = "rt_plate_heavy"
	req_tech = list(TECH_MATERIAL = 8, TECH_COMBAT = 6, TECH_ENGINEERING = 5)
	finish_tier = 5
	materials = list(MATERIAL_ARMOURPLAS = 3000, MATERIAL_PLASTEEL = 2000)
	build_path = /obj/item/clothing/accessory/armor_plate/carapaceheavy

/datum/design/item/imperial/plate/hazardplate
	id = "rt_plate_hazardplate"
	req_tech = list(TECH_MATERIAL = 7, TECH_BIO = 7, TECH_ENGINEERING = 4)
	finish_tier = 5
	materials = list(MATERIAL_ARMOURPLAS = 2000, MATERIAL_CERAMITE = 2000, MATERIAL_SILVER = 1000)
	build_path = /obj/item/clothing/accessory/armor_plate/mechplate

/datum/design/item/imperial/plate/arms
	id = "rt_plate_arms"
	req_tech = list(TECH_MATERIAL = 4, TECH_COMBAT = 3)
	finish_tier = 3
	materials = list(MATERIAL_STEEL = 2000, MATERIAL_PLASTIC = 1000)
	build_path = /obj/item/clothing/accessory/arm_guards/flak

/datum/design/item/imperial/plate/legs
	id = "rt_plate_legs"
	req_tech = list(TECH_MATERIAL = 4, TECH_COMBAT = 3)
	finish_tier = 3
	materials = list(MATERIAL_STEEL = 2000, MATERIAL_PLASTIC = 1000)
	build_path = /obj/item/clothing/accessory/leg_guards/flak

/datum/design/item/imperial/plate/armslug
	id = "rt_plate_armslug"
	req_tech = list(TECH_MATERIAL = 7, TECH_COMBAT = 5, TECH_ENGINEERING = 4)
	finish_tier = 4
	materials = list(MATERIAL_ARMOURPLAS = 1500, MATERIAL_PLASTEEL = 1000)
	build_path = /obj/item/clothing/accessory/arm_guards/reactiveslug

/datum/design/item/imperial/plate/armlas
	id = "rt_plate_armlas"
	req_tech = list(TECH_MATERIAL = 7, TECH_COMBAT = 5, TECH_MAGNET = 5)
	finish_tier = 4
	materials = list(MATERIAL_ARMOURPLAS = 1500, MATERIAL_CERAMITE = 1000)
	build_path = /obj/item/clothing/accessory/arm_guards/reactivelas

/datum/design/item/imperial/plate/legslug
	id = "rt_plate_legslug"
	req_tech = list(TECH_MATERIAL = 7, TECH_COMBAT = 5, TECH_ENGINEERING = 4)
	finish_tier = 4
	materials = list(MATERIAL_ARMOURPLAS = 1500, MATERIAL_PLASTEEL = 1000)
	build_path = /obj/item/clothing/accessory/leg_guards/reactiveslug

/datum/design/item/imperial/plate/leglas
	id = "rt_plate_leglas"
	req_tech = list(TECH_MATERIAL = 7, TECH_COMBAT = 5, TECH_MAGNET = 5)
	finish_tier = 4
	materials = list(MATERIAL_ARMOURPLAS = 1500, MATERIAL_CERAMITE = 1000)
	build_path = /obj/item/clothing/accessory/leg_guards/reactivelas

/datum/design/item/imperial/plate/lining
	id = "rt_plate_lining"
	req_tech = list(TECH_MATERIAL = 3, TECH_BIO = 2)
	materials = list(MATERIAL_PLASTIC = 3000, MATERIAL_SILVER = 500)
	build_path = /obj/item/clothing/accessory/armor_plate/bodyglove

/datum/design/item/imperial/plate/bodyglove
	id = "rt_plate_bodyglove"
	req_tech = list(TECH_MATERIAL = 7, TECH_BIO = 4, TECH_COMBAT = 5)
	finish_tier = 5
	materials = list(MATERIAL_ARMOURPLAS = 2000, MATERIAL_PLASTIC = 3000, MATERIAL_SILVER = 1000)
	build_path = /obj/item/clothing/accessory/armor_plate/bodyglove2

/datum/design/item/imperial/plate/hazard
	id = "rt_plate_hazard"
	req_tech = list(TECH_MATERIAL = 5, TECH_BIO = 6)
	finish_tier = 4
	materials = list(MATERIAL_PLASTIC = 3000, MATERIAL_SILVER = 1500, MATERIAL_GLASS = 500)
	build_path = /obj/item/clothing/accessory/armor_plate/bodyglovebio

/datum/design/item/imperial/plate/mechanicus
	id = "rt_plate_mechanicus"
	req_tech = list(TECH_MATERIAL = 8, TECH_BIO = 5, TECH_ENGINEERING = 6)
	finish_tier = 5
	materials = list(MATERIAL_ARMOURPLAS = 2000, MATERIAL_PLASTIC = 2000, MATERIAL_GOLD = 1000)
	build_path = /obj/item/clothing/accessory/armor_plate/bodyglovemech

/datum/design/item/imperial/armour
	category = "Armour"

/datum/design/item/imperial/armour/carrier
	id = "rt_armour_carrier"
	req_tech = list(TECH_MATERIAL = 2, TECH_ENGINEERING = 2, TECH_COMBAT = 2)
	materials = list(MATERIAL_STEEL = 3000, MATERIAL_PLASTIC = 3000)
	build_path = /obj/item/clothing/suit/armor/grim

/datum/design/item/imperial/armour/flak
	id = "rt_armour_flak"
	req_tech = list(TECH_MATERIAL = 4, TECH_ENGINEERING = 3, TECH_COMBAT = 3)
	finish_tier = 3
	materials = list(MATERIAL_STEEL = 7000, MATERIAL_PLASTIC = 4000)
	build_path = /obj/item/clothing/suit/armor/grim/cadian

/datum/design/item/imperial/armour/helm
	id = "rt_armour_helm"
	req_tech = list(TECH_MATERIAL = 3, TECH_COMBAT = 3)
	materials = list(MATERIAL_STEEL = 3000, MATERIAL_PLASTIC = 1000)
	build_path = /obj/item/clothing/head/helmet/flak

/datum/design/item/imperial/armour/carapace
	id = "rt_armour_carapace"
	req_tech = list(TECH_MATERIAL = 7, TECH_COMBAT = 6, TECH_ENGINEERING = 4)
	finish_tier = 5
	materials = list(MATERIAL_ARMOURPLAS = 5000, MATERIAL_PLASTEEL = 3000, MATERIAL_PLASTIC = 4000)
	build_path = /obj/item/clothing/suit/armor/grim/cadian/carapace

/datum/design/item/imperial/armour/carapacehelm
	id = "rt_armour_carapacehelm"
	req_tech = list(TECH_MATERIAL = 6, TECH_COMBAT = 5)
	finish_tier = 4
	materials = list(MATERIAL_ARMOURPLAS = 2000, MATERIAL_GLASS = 1000, MATERIAL_PLASTEEL = 1000)
	build_path = /obj/item/clothing/head/helmet/flak/carapace

/datum/design/item/imperial/armour/rigid
	id = "rt_armour_rigid"
	req_tech = list(TECH_MATERIAL = 9, TECH_COMBAT = 7, TECH_ENGINEERING = 6)
	finish_tier = 6
	materials = list(MATERIAL_ARMOURPLAS = 8000, MATERIAL_CERAMITE = 4000, MATERIAL_PLASTEEL = 4000)
	build_path = /obj/item/clothing/suit/armor/kasrkin

/datum/design/item/imperial/armour/rigidhelm
	id = "rt_armour_rigidhelm"
	req_tech = list(TECH_MATERIAL = 8, TECH_COMBAT = 6, TECH_MAGNET = 5)
	finish_tier = 5
	materials = list(MATERIAL_ARMOURPLAS = 3000, MATERIAL_CERAMITE = 1000, MATERIAL_GLASS = 2000)
	build_path = /obj/item/clothing/head/helmet/flak/kasrkin

/datum/design/item/imperial/armour/powered
	finish_difficulty = 75
	id = "rt_armour_powered"
	req_tech = list(TECH_MATERIAL = 10, TECH_ENGINEERING = 11, TECH_POWER = 9, TECH_COMBAT = 6)
	materials = list(MATERIAL_CERAMITE = 8000, MATERIAL_PLASTEEL = 6000, MATERIAL_ADAMANTIUM = 2000, MATERIAL_GOLD = 2000)
	build_path = /obj/item/clothing/suit/armor/ancientpowerarmor

/datum/design/item/imperial/armour/civilian_battery
	finish_difficulty = 50
	id = "rt_armour_civilian_battery"
	req_tech = list(TECH_MATERIAL = 6, TECH_ENGINEERING = 6, TECH_POWER = 8)
	materials = list(MATERIAL_PLASTEEL = 3000, MATERIAL_STEEL = 3000, MATERIAL_GOLD = 1000, MATERIAL_GLASS = 2000)
	build_path = /obj/item/storage/backpack/armour_battery

/datum/design/item/imperial/armour/powerhelm
	finish_difficulty = 65
	id = "rt_armour_powerhelm"
	req_tech = list(TECH_MATERIAL = 9, TECH_ENGINEERING = 9, TECH_POWER = 7, TECH_MAGNET = 6)
	materials = list(MATERIAL_CERAMITE = 3000, MATERIAL_PLASTEEL = 2000, MATERIAL_GLASS = 2000, MATERIAL_GOLD = 1000)
	build_path = /obj/item/clothing/head/helmet/pilgrimhelm/poweredhelm

/datum/design/item/imperial/armour/relic
	finish_difficulty = 80
	id = "rt_armour_relic"
	req_tech = list(TECH_MATERIAL = 16, TECH_ENGINEERING = 12, TECH_POWER = 10, TECH_COMBAT = 8)
	materials = list(MATERIAL_CERAMITE_PLASTEEL = 6000, MATERIAL_ADAMANTIUM = 6000, MATERIAL_CERAMITE = 6000, MATERIAL_GOLD = 4000)
	build_path = /obj/item/clothing/suit/armor/greypa

/datum/design/item/imperial/melee
	finish_difficulty = 35
	category = "Melee"

/datum/design/item/imperial/melee/sabre
	finish_difficulty = 20
	id = "rt_melee_sabre"
	req_tech = list(TECH_MATERIAL = 3, TECH_COMBAT = 2)
	materials = list(MATERIAL_STEEL = 3000, MATERIAL_SILVER = 500)
	build_path = /obj/item/material/twohanded/ravenor/sword/commisword/sabre

/datum/design/item/imperial/melee/chain
	id = "rt_melee_chain"
	req_tech = list(TECH_MATERIAL = 5, TECH_COMBAT = 5, TECH_ENGINEERING = 5, TECH_POWER = 3)
	materials = list(MATERIAL_PLASTEEL = 3000, MATERIAL_STEEL = 4000, MATERIAL_SILVER = 1000)
	build_path = /obj/item/material/twohanded/ravenor/chainsword

/datum/design/item/imperial/melee/eviscerator
	finish_difficulty = 45
	id = "rt_melee_eviscerator"
	req_tech = list(TECH_MATERIAL = 7, TECH_COMBAT = 6, TECH_ENGINEERING = 6, TECH_POWER = 4)
	materials = list(MATERIAL_PLASTEEL = 6000, MATERIAL_STEEL = 6000, MATERIAL_SILVER = 2000)
	build_path = /obj/item/material/twohanded/ravenor/chainsword/eviscerator

/datum/design/item/imperial/melee/maul
	finish_difficulty = 50
	id = "rt_melee_maul"
	req_tech = list(TECH_MATERIAL = 6, TECH_COMBAT = 6, TECH_POWER = 6, TECH_MAGNET = 5)
	materials = list(MATERIAL_PLASTEEL = 4000, MATERIAL_CERAMITE = 2000, MATERIAL_GOLD = 2000)
	build_path = /obj/item/material/twohanded/ravenor/powermaul

/datum/design/item/imperial/melee/sword
	finish_difficulty = 60
	id = "rt_melee_sword"
	req_tech = list(TECH_MATERIAL = 8, TECH_COMBAT = 8, TECH_POWER = 8, TECH_MAGNET = 7)
	materials = list(MATERIAL_ADAMANTIUM = 2000, MATERIAL_PLASTEEL = 4000, MATERIAL_GOLD = 3000, MATERIAL_DIAMOND = 2000)
	build_path = /obj/item/melee/energy/powersword

/datum/design/item/imperial/melee/power_fist
	finish_difficulty = 70
	id = "rt_melee_power_fist"
	req_tech = list(TECH_MATERIAL = 9, TECH_COMBAT = 9, TECH_POWER = 10, TECH_MAGNET = 8)
	materials = list(MATERIAL_ADAMANTIUM = 4000, MATERIAL_CERAMITE = 4000, MATERIAL_GOLD = 3000, MATERIAL_DIAMOND = 2000)
	build_path = /obj/item/melee/energy/armour_fist

/datum/design/item/imperial/melee/null_sword
	id = "rt_melee_null_sword"
	finish_difficulty = 65
	req_tech = list(TECH_MATERIAL = 9, TECH_COMBAT = 8, TECH_POWER = 9, TECH_MAGNET = 8, TECH_ESOTERIC = 13)
	materials = list(MATERIAL_BLACKSTONE = SHEET_MATERIAL_AMOUNT, MATERIAL_PLASTEEL = 4000, MATERIAL_GOLD = 3000, MATERIAL_DIAMOND = 2000)
	build_path = /obj/item/melee/energy/powersword/blackstone

/datum/design/item/imperial/melee/hammer
	finish_difficulty = 70
	id = "rt_melee_hammer"
	req_tech = list(TECH_COMBAT = 14, TECH_MATERIAL = 10, TECH_POWER = 10, TECH_MAGNET = 8)
	materials = list(MATERIAL_ADAMANTIUM = 6000, MATERIAL_CERAMITE_PLASTEEL = 4000, MATERIAL_GOLD = 4000, MATERIAL_DIAMOND = 4000)
	build_path = /obj/item/material/twohanded/ravenor/axe/thunderhammer

/datum/design/item/imperial/ranged
	category = "War gear"

/datum/design/item/imperial/ranged/laspistol
	id = "rt_ranged_laspistol"
	req_tech = list(TECH_MATERIAL = 3, TECH_ENGINEERING = 3, TECH_COMBAT = 3, TECH_MAGNET = 3, TECH_POWER = 3)
	materials = list(MATERIAL_STEEL = 3000, MATERIAL_GLASS = 2000, MATERIAL_SILVER = 1000)
	build_path = /obj/item/gun/energy/lasgun/laspistol/militarum

/datum/design/item/imperial/ranged/hellpistol
	id = "rt_ranged_hellpistol"
	req_tech = list(TECH_MATERIAL = 6, TECH_ENGINEERING = 5, TECH_COMBAT = 6, TECH_MAGNET = 7, TECH_POWER = 6)
	finish_tier = 6
	materials = list(MATERIAL_PLASTEEL = 3000, MATERIAL_GLASS = 3000, MATERIAL_GOLD = 2000, MATERIAL_DIAMOND = 2000)
	build_path = /obj/item/gun/energy/lasgun/laspistol/hellpistol

/datum/design/item/imperial/augment
	finish_skill = SKILL_DEVICES
	finish_difficulty = 50
	category = "Augmetics"

/datum/design/item/imperial/augment/weapon
	difficult_print = TRUE

/datum/design/item/imperial/augment/weapon/Fabricate(newloc, fabricator)
	if(ispath(build_path, /obj/item/organ/internal/augment/active/item))
		return new build_path(newloc, null, TRUE)
	return ..()

/datum/design/item/imperial/augment/weapon/armblade
	id = "rt_augment_armblade"
	finish_difficulty = 40
	req_tech = list(TECH_BIO = 7, TECH_COMBAT = 4, TECH_MATERIAL = 4)
	materials = list(MATERIAL_PLASTEEL = 3000, MATERIAL_STEEL = 2000, MATERIAL_SILVER = 1000)
	build_path = /obj/item/organ/internal/augment/active/item/armblade

/datum/design/item/imperial/augment/weapon/wolverine
	id = "rt_augment_wolverine"
	finish_difficulty = 50
	req_tech = list(TECH_BIO = 8, TECH_COMBAT = 6, TECH_MATERIAL = 5)
	materials = list(MATERIAL_PLASTEEL = 4000, MATERIAL_SILVER = 2000, MATERIAL_DIAMOND = 1000)
	build_path = /obj/item/organ/internal/augment/active/item/wolverine

/datum/design/item/imperial/augment/weapon/wrist_blade
	id = "rt_augment_wrist_blade"
	finish_difficulty = 50
	req_tech = list(TECH_BIO = 7, TECH_COMBAT = 5, TECH_ESOTERIC = 4)
	materials = list(MATERIAL_PLASTEEL = 2000, MATERIAL_SILVER = 3000, MATERIAL_DIAMOND = 1000)
	build_path = /obj/item/organ/internal/augment/active/item/wrist_blade

/datum/design/item/imperial/augment/weapon/powerfist
	id = "rt_augment_powerfist"
	finish_difficulty = 55
	req_tech = list(TECH_BIO = 8, TECH_COMBAT = 6, TECH_ENGINEERING = 7)
	materials = list(MATERIAL_PLASTEEL = 5000, MATERIAL_CERAMITE = 2000, MATERIAL_SILVER = 2000)
	build_path = /obj/item/organ/internal/augment/active/item/powerfist

/datum/design/item/imperial/augment/weapon/popout_shotgun
	id = "rt_augment_popout_shotgun"
	finish_difficulty = 50
	req_tech = list(TECH_BIO = 8, TECH_COMBAT = 6, TECH_ENGINEERING = 5)
	materials = list(MATERIAL_PLASTEEL = 3000, MATERIAL_STEEL = 4000, MATERIAL_SILVER = 1000)
	build_path = /obj/item/organ/internal/augment/active/item/popout_shotgun

/datum/design/item/imperial/augment/weapon/striker
	id = "rt_augment_striker"
	finish_difficulty = 50
	req_tech = list(TECH_BIO = 7, TECH_COMBAT = 5, TECH_POWER = 5)
	materials = list(MATERIAL_PLASTEEL = 3000, MATERIAL_GLASS = 2000, MATERIAL_SILVER = 2000)
	build_path = /obj/item/organ/internal/augment/active/item/weapon/striker

/datum/design/item/imperial/augment/weapon/heavy
	id = "rt_augment_heavy"
	finish_difficulty = 55
	req_tech = list(TECH_BIO = 8, TECH_COMBAT = 7, TECH_POWER = 7)
	materials = list(MATERIAL_PLASTEEL = 4000, MATERIAL_GLASS = 3000, MATERIAL_SILVER = 2000, MATERIAL_GOLD = 1000)
	build_path = /obj/item/organ/internal/augment/active/item/weapon/heavy

/datum/design/item/imperial/augment/weapon/blade
	id = "rt_augment_blade"
	finish_difficulty = 60
	req_tech = list(TECH_BIO = 9, TECH_COMBAT = 8, TECH_POWER = 8, TECH_MATERIAL = 7)
	materials = list(MATERIAL_PLASTEEL = 4000, MATERIAL_CERAMITE = 2000, MATERIAL_GOLD = 3000, MATERIAL_DIAMOND = 1000)
	build_path = /obj/item/organ/internal/augment/active/item/weapon/blade

/datum/design/item/imperial/augment/weapon/plasma_pistol
	id = "rt_augment_plasma_pistol"
	finish_difficulty = 65
	req_tech = list(TECH_BIO = 10, TECH_COMBAT = 9, TECH_POWER = 10, TECH_MAGNET = 7)
	materials = list(MATERIAL_CERAMITE_PLASTEEL = 3000, MATERIAL_PHORON = 2000, MATERIAL_GOLD = 3000, MATERIAL_SILVER = 2000)
	build_path = /obj/item/organ/internal/augment/active/item/weapon/plasma_pistol

/datum/design/item/imperial/augment/weapon/toxin
	id = "rt_augment_toxin"
	finish_difficulty = 70
	req_tech = list(TECH_BIO = 10, TECH_COMBAT = 8, TECH_ESOTERIC = 12)
	materials = list(MATERIAL_PLASTEEL = 4000, MATERIAL_GLASS = 4000, MATERIAL_GOLD = 3000, MATERIAL_DIAMOND = 2000)
	build_path = /obj/item/organ/internal/augment/active/item/weapon/toxin

/datum/design/item/imperial/augment/weapon/plasma
	id = "rt_augment_plasma"
	finish_difficulty = 75
	req_tech = list(TECH_BIO = 12, TECH_COMBAT = 10, TECH_POWER = 12, TECH_MAGNET = 8)
	materials = list(MATERIAL_CERAMITE_PLASTEEL = 5000, MATERIAL_PHORON = 4000, MATERIAL_GOLD = 4000, MATERIAL_ADAMANTIUM = 2000)
	build_path = /obj/item/organ/internal/augment/active/item/weapon/plasma

/datum/design/item/imperial/augment/weapon/cannon
	id = "rt_augment_cannon"
	finish_difficulty = 75
	req_tech = list(TECH_BIO = 12, TECH_COMBAT = 11, TECH_POWER = 13, TECH_ENGINEERING = 9)
	materials = list(MATERIAL_CERAMITE_PLASTEEL = 6000, MATERIAL_GLASS = 5000, MATERIAL_GOLD = 4000, MATERIAL_DIAMOND = 3000)
	build_path = /obj/item/organ/internal/augment/active/item/weapon/cannon

/datum/design/item/imperial/augment/weapon/flamer
	id = "rt_augment_flamer"
	finish_difficulty = 70
	req_tech = list(TECH_BIO = 10, TECH_COMBAT = 9, TECH_ENGINEERING = 9, TECH_MATERIAL = 7)
	materials = list(MATERIAL_CERAMITE_PLASTEEL = 5000, MATERIAL_PLASTEEL = 4000, MATERIAL_SILVER = 3000, MATERIAL_GOLD = 2000)
	build_path = /obj/item/organ/internal/augment/active/item/weapon/flamer

/datum/design/item/imperial/augment/weapon/bolter
	id = "rt_augment_bolter"
	finish_difficulty = 75
	req_tech = list(TECH_BIO = 12, TECH_COMBAT = 13, TECH_ENGINEERING = 10, TECH_MATERIAL = 9)
	materials = list(MATERIAL_CERAMITE_PLASTEEL = 6000, MATERIAL_ADAMANTIUM = 4000, MATERIAL_PLASTEEL = 6000, MATERIAL_GOLD = 3000)
	build_path = /obj/item/organ/internal/augment/active/item/weapon/bolter

/datum/design/item/imperial/augment/weapon/las_emitter_light
	id = "rt_augment_las_emitter_light"
	finish_difficulty = 60
	req_tech = list(TECH_BIO = 9, TECH_COMBAT = 6, TECH_POWER = 7, TECH_DATA = 6)
	materials = list(MATERIAL_PLASTEEL = 2000, MATERIAL_GLASS = 3000, MATERIAL_SILVER = 3000, MATERIAL_GOLD = 2000)
	build_path = /obj/item/organ/internal/augment/active/las_emitter/datasmith

/datum/design/item/imperial/augment/weapon/las_emitter
	id = "rt_augment_las_emitter"
	finish_difficulty = 70
	req_tech = list(TECH_BIO = 12, TECH_COMBAT = 8, TECH_POWER = 10, TECH_DATA = 8)
	materials = list(MATERIAL_CERAMITE_PLASTEEL = 3000, MATERIAL_GLASS = 4000, MATERIAL_GOLD = 4000, MATERIAL_DIAMOND = 2000)
	build_path = /obj/item/organ/internal/augment/active/las_emitter

/datum/design/item/imperial/augment/auspecs
	id = "rt_augment_auspecs"
	req_tech = list(TECH_BIO = 7, TECH_DATA = 6, TECH_MAGNET = 6)
	materials = list(MATERIAL_PLASTEEL = 2000, MATERIAL_GLASS = 2000, MATERIAL_GOLD = 1000, MATERIAL_SILVER = 1000)
	build_path = /obj/item/organ/internal/augment/active/auspecs

/datum/design/item/imperial/augment/skin
	id = "rt_augment_skin"
	req_tech = list(TECH_BIO = 8, TECH_MATERIAL = 7, TECH_ENGINEERING = 5)
	materials = list(MATERIAL_ARMOURPLAS = 4000, MATERIAL_CERAMITE = 4000, MATERIAL_SILVER = 2000, MATERIAL_GOLD = 1000)
	build_path = /obj/item/organ/internal/augment/armor/skin

/datum/design/item/imperial/augment/spine
	id = "rt_augment_spine"
	req_tech = list(TECH_BIO = 8, TECH_ENGINEERING = 6, TECH_POWER = 5)
	materials = list(MATERIAL_PLASTEEL = 4000, MATERIAL_SILVER = 3000, MATERIAL_GOLD = 2000, MATERIAL_GLASS = 2000)
	build_path = /obj/item/organ/internal/augment/spine

/datum/design/item/imperial/augment/array
	id = "rt_augment_array"
	req_tech = list(TECH_BIO = 9, TECH_ENGINEERING = 8, TECH_DATA = 6, TECH_POWER = 6)
	materials = list(MATERIAL_PLASTEEL = 6000, MATERIAL_CERAMITE = 2000, MATERIAL_GOLD = 3000, MATERIAL_SILVER = 2000)
	build_path = /obj/item/organ/internal/augment/mechadendrites

/datum/design/item/imperial/augment/skinheavy
	finish_difficulty = 65
	id = "rt_augment_skinheavy"
	req_tech = list(TECH_BIO = 11, TECH_MATERIAL = 10, TECH_ENGINEERING = 8)
	materials = list(MATERIAL_CERAMITE_PLASTEEL = 4000, MATERIAL_ADAMANTIUM = 2000, MATERIAL_GOLD = 3000, MATERIAL_SILVER = 2000)
	build_path = /obj/item/organ/internal/augment/armor/skin/explorator

/datum/design/item/imperial/augment/artificer
	id = "rt_augment_artificer"
	build_type = PROTOLATHE
	finish_difficulty = 75
	req_tech = list(TECH_BIO = 15, TECH_MATERIAL = 12, TECH_ENGINEERING = 10)
	materials = list(MATERIAL_CERAMITE_PLASTEEL = 6000, MATERIAL_ADAMANTIUM = 5000, MATERIAL_GOLD = 4000, MATERIAL_DIAMOND = 2000)
	build_path = /obj/item/organ/internal/augment/armor/skin/artificer

/datum/design/item/imperial/augment/spineheavy
	finish_difficulty = 65
	id = "rt_augment_spineheavy"
	req_tech = list(TECH_BIO = 11, TECH_ENGINEERING = 9, TECH_POWER = 8)
	materials = list(MATERIAL_ADAMANTIUM = 4000, MATERIAL_CERAMITE = 2000, MATERIAL_GOLD = 4000, MATERIAL_GLASS = 2000)
	build_path = /obj/item/organ/internal/augment/spine/explorator

/datum/design/item/imperial/augment/biologis
	finish_difficulty = 70
	id = "rt_augment_biologis"
	req_tech = list(TECH_BIO = 12, TECH_ENGINEERING = 8, TECH_POWER = 7)
	materials = list(MATERIAL_ADAMANTIUM = 2000, MATERIAL_SILVER = 4000, MATERIAL_GOLD = 4000, MATERIAL_GLASS = 4000)
	build_path = /obj/item/organ/internal/augment/spine/biologis

/datum/design/item/imperial/augment/heretek
	finish_difficulty = 70
	id = "rt_augment_heretek"
	req_tech = list(TECH_BIO = 10, TECH_ESOTERIC = 12, TECH_MATERIAL = 9, TECH_ENGINEERING = 7)
	materials = list(MATERIAL_CERAMITE = 4000, MATERIAL_ADAMANTIUM = 2000, MATERIAL_SILVER = 4000, MATERIAL_DIAMOND = 2000)
	build_path = /obj/item/organ/internal/augment/armor/skin/heretek

/datum/design/item/powercell/archeotech
	finish_skill = SKILL_DEVICES
	finish_difficulty = 60
	name = "archeotech power source"
	id = "rt_archeotech_cell"
	build_type = PROTOLATHE
	req_tech = list(TECH_POWER = 15, TECH_MATERIAL = 10, TECH_ENGINEERING = 9)
	materials = list(MATERIAL_ADAMANTIUM = 2000, MATERIAL_GOLD = 4000, MATERIAL_DIAMOND = 4000, MATERIAL_PHORON = 4000)
	build_path = /obj/item/cell/archeotech
	sort_string = "DAAAG"

/datum/design/item/imperial/augment/weapon/injector
	id = "rt_augment_injector"
	finish_difficulty = 45
	req_tech = list(TECH_BIO = 7, TECH_ENGINEERING = 5)
	materials = list(MATERIAL_CERAMITE_PLASTEEL = 2000, MATERIAL_GLASS = 2000)
	build_path = /obj/item/organ/internal/augment/active/item/injector

/datum/design/item/imperial/augment/weapon/rotary
	id = "rt_augment_rotary"
	finish_difficulty = 60
	req_tech = list(TECH_BIO = 9, TECH_COMBAT = 8, TECH_ENGINEERING = 8)
	materials = list(MATERIAL_CERAMITE_PLASTEEL = 5000, MATERIAL_GOLD = 2000)
	build_path = /obj/item/organ/internal/augment/active/item/weapon/rotary

/datum/design/item/imperial/augment/weapon/forearm
	id = "rt_augment_forearm"
	finish_difficulty = 70
	req_tech = list(TECH_BIO = 11, TECH_COMBAT = 10, TECH_POWER = 11, TECH_ENGINEERING = 9)
	materials = list(MATERIAL_CERAMITE_PLASTEEL = 4000, MATERIAL_GLASS = 4000, MATERIAL_GOLD = 3000, MATERIAL_DIAMOND = 2000)
	build_path = /obj/item/organ/internal/augment/active/item/weapon/forearm
