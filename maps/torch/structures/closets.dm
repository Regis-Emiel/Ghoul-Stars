/*
 * Torch Excavation
 */

/obj/structure/closet/toolcloset/excavation
	name = "excavation equipment closet"
	desc = "It's a storage unit for excavation equipment."
	closet_appearance = /singleton/closet_appearance/secure_closet/engineering/tools

/obj/structure/closet/toolcloset/excavation/WillContain()
	return list(
		/obj/item/storage/belt/archaeology,
		/obj/item/storage/excavation,
		/obj/item/device/flashlight/lantern,
		/obj/item/device/ano_scanner,
		/obj/item/device/depth_scanner,
		/obj/item/device/core_sampler,
		/obj/item/device/gps,
		/obj/item/pinpointer/radio,
		/obj/item/clothing/glasses/meson,
		/obj/item/clothing/glasses/science,
		/obj/item/pickaxe,
		/obj/item/device/measuring_tape,
		/obj/item/pickaxe/xeno/hand,
		/obj/item/storage/bag/fossils,
		/obj/item/hand_labeler,
		/obj/item/taperoll/research,
		/obj/item/shuttle_beacon
	)

/obj/structure/closet/toolcloset/excavation/dauntless
	random_tools = FALSE

/obj/structure/closet/toolcloset/excavation/dauntless/WillContain()
	. = ..()
	. -= list(/obj/item/device/flashlight/lantern, /obj/item/clothing/glasses/meson)

/obj/structure/closet/wardrobe/ptgear
	name = "pt gear wardrobe"
	closet_appearance = /singleton/closet_appearance/wardrobe/white

/obj/structure/closet/wardrobe/ptgear/WillContain()
	return list(
		/obj/item/clothing/under/solgov/pt/expeditionary = 4,
		/obj/item/clothing/shoes/white = 2,
		/obj/item/clothing/shoes/black = 2)

/obj/random/torchcloset //Random closets taking into account torch-specific ones
	name = "random closet"
	desc = "This is a random closet."

/obj/random/torchcloset/spawn_choices()
	return list(
		/obj/structure/closet,
		/obj/structure/closet/toolcloset,
		/obj/structure/closet/jcloset_torch,
		/obj/structure/closet/spare_wire,
		/obj/structure/closet/warhammer/emcloset/air
	)

/obj/structure/closet/spare_wire/WillContain()
	return list(/obj/random/single/color/cable_coil, /obj/item/wirecutters)

/obj/structure/closet/warhammer/emcloset/air/WillContain()
	return list(
		/obj/item/tank/oxygen_emergency = 2,
		/obj/item/clothing/mask/breath = 2
	)

/obj/structure/closet/warhammer/emcloset/air/department/WillContain()
	. = ..()
	. += list(
		/obj/item/device/oxycandle,
		/obj/item/crowbar,
		pick(/obj/item/device/flashlight, /obj/item/device/flashlight/flare, /obj/item/device/flashlight/flare/glowstick/red)
	)

/obj/structure/closet/warhammer/fire
	name = "fire cabinet"
	desc = "A steel cabinet with a red enamel door."
	icon = 'icons/map_project/port/dauntless_fire.dmi'
	icon_state = "fire"
	icon_closed = "fire"
	icon_opened = "fire_open"
	var/protective_gear = FALSE

/obj/structure/closet/warhammer/fire/equipped
	protective_gear = TRUE

/obj/structure/closet/warhammer/fire/wall
	icon_state = "wall"
	icon_closed = "wall"
	icon_opened = "wall_open"
	anchored = TRUE
	density = FALSE
	wall_mounted = TRUE
	storage_types = CLOSET_STORAGE_ITEMS
	setup = 0

/obj/structure/closet/warhammer/fire/wall/equipped
	protective_gear = TRUE

/obj/structure/closet/warhammer/fire/WillContain()
	. = list(/obj/item/extinguisher)
	if(protective_gear)
		. += list(
			/obj/item/clothing/accessory/armor_plate/bodyglovemech,
			/obj/item/clothing/mask/gas,
			/obj/item/clothing/head/hardhat/firefighter
		)

/obj/structure/closet/medical_wall/dressing/WillContain()
	return list(/obj/item/stack/medical/bruise_pack)

/obj/structure/closet/medical_wall/dressing/burn/WillContain()
	return list(/obj/item/stack/medical/bruise_pack, /obj/item/storage/med_pouch/burn)

/obj/item/storage/backpack/dufflebag/lounge
	startswith = list(
		/obj/item/gun/launcher/crossbow,
		/obj/item/storage/pill_bottle/happy,
		/obj/item/storage/pill_bottle/zoom,
		/obj/item/storage/pill_bottle/methylphenidate
	)

/obj/item/storage/briefcase/galley
	startswith = list(
		/obj/item/gun/energy/toxgun,
		/obj/item/gun/energy/confuseray,
		/obj/item/device/chameleon
	)

/obj/item/storage/box/laspacks
	w_class = ITEM_SIZE_LARGE
	max_w_class = ITEM_SIZE_NORMAL
	max_storage_space = 5 * BASE_STORAGE_COST(ITEM_SIZE_NORMAL)
	contents_allowed = list(/obj/item/cell/device/high/laspack)
	name = "laspack box"
	startswith = list(
		/obj/item/cell/device/high/laspack = 3,
		/obj/item/cell/device/high/laspack/hotshot = 2
	)

/obj/item/storage/box/power_cells
	max_w_class = ITEM_SIZE_NORMAL
	max_storage_space = 2 * BASE_STORAGE_COST(ITEM_SIZE_NORMAL)
	contents_allowed = list(/obj/item/cell/device/high/mechanicus, /obj/item/cell/device/high/melta)
	name = "specialist power cell box"
	startswith = list(/obj/item/cell/device/high/mechanicus, /obj/item/cell/device/high/melta)

/obj/item/storage/backpack/expedition_kit
	name = "survey pack"
	startswith = list(
		/obj/item/stack/flag/green,
		/obj/item/stack/flag/yellow,
		/obj/item/stack/flag/red,
		/obj/item/shuttle_beacon,
		/obj/item/device/binoculars
	)

/obj/item/storage/backpack/dufflebag/blue_team
	name = "blue team kit"
	startswith = list(
		/obj/item/gun/energy/lasertag/blue = 2,
		/obj/item/clothing/suit/bluetag = 2
	)

/obj/item/storage/backpack/dufflebag/red_team
	name = "red team kit"
	startswith = list(
		/obj/item/gun/energy/lasertag/red = 2,
		/obj/item/clothing/suit/redtag = 2
	)

/obj/structure/closet/secure_closet/brig/WillContain()
	return null

///Ninja equipment loadouts. Placed here because it relies on Torch evil.
/obj/structure/closet/crate/ninja/sol
	name = "sol equipment crate"
	desc = "A tactical equipment crate."

/obj/structure/closet/crate/ninja/sol/WillContain()
	return list(
		/obj/item/rig/light/ninja/sol,
		/obj/item/gun/projectile/revolver/imperial/heavy,
		/obj/item/ammo_magazine/pistol/double = 2,
		/obj/item/clothing/under/scga/utility/urban,
		/obj/item/clothing/shoes/swat,
		/obj/item/clothing/accessory/scga_rank/e6
	)

/obj/structure/closet/crate/ninja/gcc
	name = "gcc equipment crate"
	desc = "A heavy equipment crate."

/obj/structure/closet/crate/ninja/gcc/WillContain()
	return list(
		/obj/item/rig/light/ninja/gcc,
		/obj/item/gun/projectile/revolver/imperial/heavy/mateba,
		/obj/item/ammo_magazine/pistol/double = 2,
		/obj/item/ammo_magazine/box/minigun = 2,
		/obj/item/clothing/under/iccgn/utility,
		/obj/item/clothing/shoes/iccgn/utility,
		/obj/item/clothing/accessory/iccgn_rank/or6
	)

/obj/structure/closet/crate/ninja/corpo
	name = "corporate equipment crate"
	desc = "A patented equipment crate."

/obj/structure/closet/crate/ninja/corpo/WillContain()
	return list(
		/obj/item/rig/light/ninja/corpo,
		/obj/item/gun/energy/lasgun/laspistol/militarum,
		/obj/item/inducer,
		/obj/item/clothing/under/rank/security/corp,
		/obj/item/clothing/shoes/swat,
		/obj/item/clothing/accessory/badge/holo
	)

/obj/structure/closet/crate/ninja/merc
	name = "mercenary equipment crate"
	desc = "A traitorous equipment crate."

/obj/structure/closet/crate/ninja/merc/WillContain()
	return list(
		/obj/item/rig/merc/ninja,
		/obj/item/gun/projectile/revolver/imperial,
		/obj/item/ammo_magazine/speedloader = 2,
		/obj/item/clothing/under/syndicate/combat,
		/obj/item/clothing/shoes/swat,
		/obj/item/clothing/mask/gas/syndicate
	)
