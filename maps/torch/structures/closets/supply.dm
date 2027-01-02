/*
 * Torch Supply
 */
/singleton/closet_appearance/secure_closet/torch/cargo
	extra_decals = list(
		"stripe_vertical_mid_full" = COLOR_BEASTY_BROWN,
		"cargo_upper" = COLOR_BEASTY_BROWN
	)

/singleton/closet_appearance/secure_closet/torch/cargo/worker
	extra_decals = list(
		"stripe_vertical_left_full" = COLOR_BEASTY_BROWN,
		"stripe_vertical_right_full" = COLOR_BEASTY_BROWN,
		"cargo_upper" = COLOR_BEASTY_BROWN
	)

/singleton/closet_appearance/secure_closet/torch/cargo/deck_officer
	extra_decals = list(
		"stripe_vertical_mid_full" = COLOR_CLOSET_GOLD,
		"stripe_vertical_left_full" = COLOR_BEASTY_BROWN,
		"stripe_vertical_right_full" = COLOR_BEASTY_BROWN,
		"cargo_upper" = COLOR_CLOSET_GOLD
	)

/obj/structure/closet/secure_closet/decktech
	name = "deck technician's locker"
	req_access = list(access_dauntless)
	closet_appearance = /singleton/closet_appearance/secure_closet/torch/cargo/worker

/obj/structure/closet/secure_closet/decktech/WillContain()
	return list(
		/obj/item/device/radio/headset/headset_cargo,
		/obj/item/clothing/gloves/thick,
		/obj/item/clothing/suit/armor/grim/storage/hazardvest,
		/obj/item/hand_labeler,
		/obj/item/stack/package_wrap/cargo_wrap,
		/obj/item/marshalling_wand,
		/obj/item/clothing/head/deckcrew
	)

/obj/structure/closet/secure_closet/deckofficer
	name = "deck boss's locker"
	req_access = list(access_dauntless)
	closet_appearance = /singleton/closet_appearance/secure_closet/torch/cargo/deck_officer

/obj/structure/closet/secure_closet/deckofficer/WillContain()
	return list(
		/obj/item/device/radio/headset/headset_deckofficer,
		/obj/item/clothing/gloves/thick,
		/obj/item/clothing/glasses/meson,
		/obj/item/clothing/suit/armor/grim/storage/hazardvest,
		/obj/item/material/clipboard,
		/obj/item/device/megaphone,
		/obj/item/device/binoculars,
		/obj/item/clothing/head/deckcrew/blue
	)

/obj/structure/closet/secure_closet/prospector
	name = "prospector's locker"
	req_access = list(access_dauntless)
	closet_appearance = /singleton/closet_appearance/secure_closet/torch/cargo

/obj/structure/closet/secure_closet/prospector/WillContain()
	return list(
		/obj/item/clothing/mask/gas/half,
		/obj/item/clothing/gloves/thick,
		/obj/item/clothing/shoes/workboots,
		/obj/item/device/radio/headset/headset_mining,
		/obj/item/device/flashlight/lantern,
		/obj/item/shovel,
		/obj/item/pickaxe,
		/obj/item/storage/ore,
		/obj/item/device/scanner/mining,
		/obj/item/clothing/glasses/meson
	)
