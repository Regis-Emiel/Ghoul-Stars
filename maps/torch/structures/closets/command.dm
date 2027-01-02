/*
 * Torch Command
 */
/singleton/closet_appearance/secure_closet/torch/command
	extra_decals = list(
		"stripe_vertical_mid_full" = COLOR_CLOSET_GOLD
	)

/singleton/closet_appearance/secure_closet/torch/command/bo
	extra_decals = list(
		"stripe_vertical_left_full" = COLOR_CLOSET_GOLD,
		"stripe_vertical_right_full" = COLOR_CLOSET_GOLD
	)

/singleton/closet_appearance/secure_closet/torch/command/xo
	extra_decals = list(
		"stripe_vertical_left_full" = COLOR_CLOSET_GOLD,
		"stripe_vertical_right_full" = COLOR_CLOSET_GOLD,
		"command" = COLOR_CLOSET_GOLD
	)

/singleton/closet_appearance/secure_closet/torch/command/co
	extra_decals = list(
		"stripe_vertical_left_full" = COLOR_CLOSET_GOLD,
		"stripe_vertical_mid_full" = COLOR_OFF_WHITE,
		"stripe_vertical_right_full" = COLOR_CLOSET_GOLD,
		"command" = COLOR_OFF_WHITE
	)

/obj/structure/closet/secure_closet/CO
	name = "rogue trader's locker"
	req_access = list(access_roguetrader)
	closet_appearance = /singleton/closet_appearance/secure_closet/torch/command/co

/obj/structure/closet/secure_closet/CO/WillContain()
	return list(
		new /datum/atom_creator/permit_kit(/datum/job/rogue_trader),
		/obj/item/clothing/under/dress/dress_purple,
		/obj/item/clothing/under/voidofficer,
		/obj/item/clothing/suit/armor/grim/noble/tailcoat,
		/obj/item/device/radio/headset/heads/bridge,
		/obj/item/clothing/glasses/sunglasses,
		/obj/item/device/radio/headset/heads/bridge/alt,
		/obj/item/storage/belt/general,
		/obj/item/storage/box/ids,
		/obj/item/material/knife/folding/swiss/officer,
	)

/obj/structure/closet/secure_closet/XO
	name = "seneschal's locker"
	req_access = list(access_roguetrader)
	closet_appearance = /singleton/closet_appearance/secure_closet/torch/command/xo

/obj/structure/closet/secure_closet/XO/WillContain()
	return list(
		new /datum/atom_creator/permit_kit(/datum/job/seneschal),
		/obj/item/clothing/under/dress/dress_green,
		/obj/item/clothing/under/voidofficer,
		/obj/item/clothing/suit/armor/grim/noble/tailcoat/black,
		/obj/item/device/radio/headset/heads/bridge,
		/obj/item/storage/box/large/ids,
		/obj/item/device/holowarrant,
		/obj/item/storage/backpack/satchel/com
	)

/obj/structure/closet/secure_closet/sea
	name = "senior forbidden locker"
	closet_appearance = /singleton/closet_appearance/secure_closet/torch/command

/obj/structure/closet/secure_closet/sea/WillContain()
	return list(
		/obj/item/clothing/glasses/sunglasses,
		/obj/item/storage/belt/holster/general,
		/obj/item/device/radio/headset/sea,
		/obj/item/device/radio/headset/sea/alt,
		/obj/item/storage/belt/general,
		/obj/item/material/clipboard,
		/obj/item/device/holowarrant,
		/obj/item/folder/blue,
		/obj/item/material/knife/folding/swiss/officer,
		/obj/item/storage/backpack/dufflebag
	)

/obj/structure/closet/secure_closet/bridgeofficer
	name = "void officer's locker"
	req_access = list(access_bridge)
	closet_appearance = /singleton/closet_appearance/secure_closet/torch/command/bo

/obj/structure/closet/secure_closet/bridgeofficer/WillContain()
	return list(
		/obj/item/pen,
		/obj/item/device/megaphone,
		/obj/item/material/clipboard,
		/obj/item/modular_computer/tablet/lease/preset/command,
		/obj/item/device/radio/headset/bridgeofficer,
		/obj/item/storage/belt/general,
		/obj/item/material/knife/folding/swiss/officer,
		/obj/item/device/flashlight
	)

/obj/structure/closet/secure_closet/household
	name = "household wardrobe"
	closet_appearance = /singleton/closet_appearance/secure_closet/torch/command

/obj/structure/closet/secure_closet/household/WillContain()
	return list(
		/obj/item/clothing/under/dress/dress_fire,
		/obj/item/clothing/under/voidofficer,
		/obj/item/clothing/suit/armor/grim/noble/tailcoat/black,
		/obj/item/clothing/shoes/laceup
	)

/obj/random/loot/dynasty
	name = "dynasty valuables"
	icon_state = "randomsupply"

/obj/random/loot/dynasty/spawn_choices()
	return list(
		/obj/item/stack/material/silver/ten = 3,
		/obj/item/stack/material/gold/ten = 2,
		/obj/item/exploration_loot/shiny_gem = 3,
		/obj/item/exploration_loot/goldbar = 2,
		/obj/item/stack/material/diamond/ten = 1
	)

/obj/random/loot/dynasty/heirloom
	name = "dynasty heirloom"

/obj/random/loot/dynasty/heirloom/spawn_choices()
	return list(
		/obj/item/clothing/ring/lord = 1,
		/obj/item/clothing/ring/count = 1,
		/obj/item/clothing/ring/serpent = 1,
		/obj/item/exploration_loot/artiaxe = 1
	)

/obj/random/loot/dynasty/sidearm
	name = "dynasty sidearm"

/obj/random/loot/dynasty/sidearm/spawn_choices()
	return list(
		/obj/spawner/simple/boltpistol = 1,
		/obj/spawner/simple/drusianboltpistol = 1,
		/obj/spawner/simple/luciuslaspistol = 1,
		/obj/spawner/simple/accatranlaspistol = 1
	)

/obj/random/loot/dynasty/longarm
	name = "dynasty longarm"

/obj/random/loot/dynasty/longarm/spawn_choices()
	return list(
		/obj/spawner/simple/lucius = 3,
		/obj/spawner/simple/triplex = 2,
		/obj/spawner/simple/masterwork = 1
	)

/obj/random/loot/dynasty/armour
	name = "dynasty armour"
	icon_state = "randomarmor"

/obj/random/loot/dynasty/armour/spawn_choices()
	return list(
		/obj/spawner/simple/heavyflak = 1,
		/obj/spawner/simple/cadianheavy = 1,
		/obj/spawner/simple/maccabian = 1
	)
