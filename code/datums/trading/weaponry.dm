/datum/trader/ship/gunshop
	default_quantity = 2
	stock_quantities = list(
		/obj/item/gun/projectile/automatic/autocannon/assault/human = 1,
		/obj/item/gun/projectile/automatic/autogun = 4,
		/obj/item/gun/projectile/automatic/autogun/a80 = 3,
		/obj/item/gun/projectile/automatic/autogun/krieg = 3,
		/obj/item/gun/projectile/automatic/autogun/messina = 4,
		/obj/item/gun/projectile/automatic/autogun/stubber/cognis = 1,
		/obj/item/gun/projectile/automatic/autogun/valhalla = 3,
		/obj/item/gun/projectile/automatic/boltrifle/lockebolter/drusian = 1,
		/obj/item/gun/projectile/automatic/boltrifle/lockebolter/sister = 1,
		/obj/item/gun/projectile/automatic/machine_pistol/boscelot = 3,
		/obj/item/gun/projectile/automatic/merc_smg/villiers = 3,
		/obj/item/gun/projectile/heavysniper/boltaction/imperial = 4,
		/obj/item/gun/projectile/heavysniper/boltaction/imperial/lever = 3,
		/obj/item/gun/projectile/heavysniper/boltaction/imperial/thrower = 1,
		/obj/item/gun/projectile/heavysniper/boltaction/imperial/triangong = 3,
		/obj/item/gun/projectile/pistol/bolt_pistol/drusian = 1,
		/obj/item/gun/projectile/pistol/bolt_pistol/gold = 1,
		/obj/item/gun/projectile/pistol/bolt_pistol/sob = 1,
		/obj/item/gun/projectile/pistol/stub = 5,
		/obj/item/gun/projectile/pistol/stub/messina = 4,
		/obj/item/gun/projectile/pistol/stub/messina/broomhandle = 3,
		/obj/item/gun/projectile/pistol/stub/snub = 4,
		/obj/item/gun/projectile/pistol/stub/talon = 3,
		/obj/item/gun/projectile/pistol/stub/villiers = 3
	)
	name = "Tetsumoko"
	name_language = TRADER_DEFAULT_NAME
	origin = "Tetsumoko"
	possible_origins = list("Slug Hauler", "Emperor's Mercy", "The Valkyrie", "Tetsumoko")
	speech = list(TRADER_HAIL_GENERIC    = "Welcome to the armory. What kind of firepower do you need today?",
				TRADER_HAIL_DENY         = "You’re not authorized for this trade. Move along.",

				TRADER_TRADE_COMPLETE    = "Weapons acquired. Keep your safety on until it’s time.",
				TRADER_NO_BLACKLISTED    = "This item is restricted. I can't provide that to you.",
				TRADER_NO_GOODS          = "No items, no trade. You’ve got nothing for me.",
				TRADER_NOT_ENOUGH        = "Your offer doesn't meet the price. Increase it if you want a deal.",
				TRADER_HOW_MUCH          = "This will cost you... VALUE.",

				TRADER_COMPLEMENT_FAILURE = "Compliments won’t change the price. Focus on the deal.",
				TRADER_COMPLEMENT_SUCCESS = "Ha, you’ve got taste. Let’s wrap this up.",
				TRADER_INSULT_GOOD        = "I expected more from someone coming to me for weapons.",
				TRADER_INSULT_BAD         = "Watch your tongue, or you’ll end up needing more than just a gun."
				)


	possible_trading_items = list(
		/obj/item/gun/projectile/automatic/machine_pistol/boscelot = TRADER_THIS_TYPE,
		/obj/item/gun/projectile/automatic/merc_smg/villiers = TRADER_THIS_TYPE,
		/obj/item/gun/projectile/pistol/stub = TRADER_ALL,
		/obj/item/gun/projectile/pistol/bolt_pistol = TRADER_ALL,
		/obj/item/gun/projectile/heavysniper/boltaction/imperial = TRADER_ALL,
		/obj/item/gun/projectile/automatic/autogun = TRADER_ALL,
		/obj/item/gun/projectile/automatic/boltrifle/lockebolter = TRADER_ALL
	)

/datum/trader/ship/gunshop/New()
	if(prob(25))
		possible_trading_items[/obj/item/gun/projectile/automatic/autocannon/assault/human] = TRADER_THIS_TYPE
	..()

/datum/trader/ship/gunshop2
	default_quantity = 2
	stock_quantities = list(
		/obj/item/gun/launcher/rocket/krak = 1,
		/obj/item/gun/launcher/grenade/mezoa = 1,
		/obj/item/gun/projectile/automatic/radcarbine = 1,
		/obj/item/gun/projectile/automatic/slugrifle = 4,
		/obj/item/gun/projectile/automatic/slugrifle/agri = 4,
		/obj/item/gun/projectile/automatic/slugrifle/scipio = 3,
		/obj/item/gun/projectile/pistol/slug = 4,
		/obj/item/gun/projectile/pistol/slug/old = 4,
		/obj/item/gun/projectile/revolver/imperial = 4,
		/obj/item/gun/projectile/revolver/imperial/captain = 1,
		/obj/item/gun/projectile/revolver/imperial/gavel = 1,
		/obj/item/gun/projectile/revolver/imperial/heavy/autogun = 1,
		/obj/item/gun/projectile/revolver/imperial/heavy/bounty = 1,
		/obj/item/gun/projectile/revolver/imperial/heavy/mateba = 1,
		/obj/item/gun/projectile/revolver/imperial/heavy/penitent = 1,
		/obj/item/gun/projectile/revolver/imperial/holdout = 3,
		/obj/item/gun/projectile/revolver/imperial/marooned = 3,
		/obj/item/gun/projectile/revolver/imperial/mervex = 4,
		/obj/item/gun/projectile/revolver/imperial/messina = 4,
		/obj/item/gun/projectile/shotgun/pump/accatran = 3,
		/obj/item/gun/projectile/shotgun/pump/voxlegis = 3
	)
	name = "The Guanshiyin"
	name_language = TRADER_DEFAULT_NAME
	origin = "Slug Seller"
	possible_origins = list("The Guanshiyin", "Emperor's Wrath", "The Camino", "Banderra", "Forge Wrath")
	speech = list(TRADER_HAIL_GENERIC    = "Looking for firearms? State your request, and I’ll see what I can offer.",
				TRADER_HAIL_DENY         = "No clearance for you. Move along.",

				TRADER_TRADE_COMPLETE    = "Transaction complete. Use your weapons wisely.",
				TRADER_NO_BLACKLISTED    = "This item is blacklisted. I cannot trade it.",
				TRADER_NO_GOODS          = "No firearms, no deal.",
				TRADER_NOT_ENOUGH        = "Your offer is insufficient. Come back with more.",
				TRADER_HOW_MUCH          = "It’ll cost you... VALUE.",

				TRADER_COMPLEMENT_FAILURE = "That’s enough talk. Let’s focus on the trade.",
				TRADER_COMPLEMENT_SUCCESS = "Not bad. Now, let’s finish this deal.",
				TRADER_INSULT_GOOD        = "I’d expect more from someone willing to pay for weapons.",
				TRADER_INSULT_BAD         = "I’d advise you keep your mouth shut if you want to leave here in one piece."
				)


	possible_trading_items = list(
		/obj/item/gun/projectile/shotgun/pump/accatran = TRADER_THIS_TYPE,
		/obj/item/gun/launcher/rocket/krak = TRADER_THIS_TYPE,
		/obj/item/gun/launcher/grenade/mezoa = TRADER_THIS_TYPE,
		/obj/item/gun/flamer/hand = TRADER_THIS_TYPE,
		/obj/item/gun/projectile/pistol/slug = TRADER_ALL,
		/obj/item/gun/projectile/revolver/imperial = TRADER_ALL,
		/obj/item/gun/projectile/shotgun/pump/voxlegis = TRADER_ALL,
		/obj/item/gun/projectile/automatic/slugrifle = TRADER_ALL,
		/obj/item/gun/projectile/automatic/radcarbine = TRADER_ALL
	)

/datum/trader/ship/ammoshop
	stock_quantities = list(
		/obj/item/ammo_magazine/bolt_pistol_magazine = 6,
		/obj/item/ammo_magazine/bolt_pistol_magazine/kp = 2,
		/obj/item/ammo_magazine/bolt_pistol_magazine/warded = 2,
		/obj/item/ammo_magazine/bolt_rifle_magazine = 5,
		/obj/item/ammo_magazine/bolt_rifle_magazine/kp = 2,
		/obj/item/ammo_magazine/radcarbine = 5,
		/obj/item/ammo_magazine/radcarbine/radpistol = 5,
		/obj/item/ammo_magazine/shotholder = 8,
		/obj/item/ammo_magazine/shotholder/ap = 5,
		/obj/item/ammo_magazine/shotholder/beanbag = 6,
		/obj/item/ammo_magazine/shotholder/rubber = 6,
		/obj/item/ammo_magazine/shotholder/empty = 4,
		/obj/item/ammo_magazine/shotholder/flash = 4,
		/obj/item/ammo_magazine/shotholder/flechette = 5,
		/obj/item/ammo_magazine/shotholder/ms = 4,
		/obj/item/ammo_magazine/shotholder/shell = 8,
		/obj/item/ammo_magazine/speedloader = 8,
		/obj/item/ammo_magazine/speedloader/clip = 8,
		/obj/item/ammo_magazine/speedloader/clip/sniper = 7,
		/obj/item/ammo_magazine/speedloader/clip/sniper/apds = 4,
		/obj/item/ammo_magazine/speedloader/clip/sniper/knockout = 2,
		/obj/item/ammo_magazine/speedloader/clip/sniper/shred = 4,
		/obj/item/ammo_magazine/speedloader/clip/stub = 10,
		/obj/item/ammo_magazine/speedloader/clip/stub/ap = 6,
		/obj/item/ammo_magazine/speedloader/clip/stub/ms = 4,
		/obj/item/ammo_magazine/speedloader/hpclip = 5,
		/obj/item/ammo_magazine/speedloader/militarum = 8,
		/obj/item/ammo_magazine/speedloader/militarum/ap = 5,
		/obj/item/ammo_magazine/speedloader/militarum/ms = 4,
		/obj/item/ammo_magazine/speedloader/pclip = 7,
		/obj/item/ammo_magazine/speedloader/revolver = 8,
		/obj/item/ammo_magazine/speedloader/revolver/ap = 5,
		/obj/item/ammo_magazine/speedloader/revolver/ap/seolite = 2,
		/obj/item/ammo_magazine/speedloader/revolver/ms = 4,
		/obj/item/ammo_magazine/speedloader/revolver/nullglass = 2,
		/obj/item/ammo_magazine/speedloader/rubber = 6,
		/obj/item/ammo_magazine/speedloader/small = 8,
		/obj/item/ammo_casing/rocket/krak = 8,
		/obj/item/grenade/flashbang/triplex = 4
	)
	name = "Munitorum Smuggler"
	name_language = TRADER_DEFAULT_NAME
	origin = "Munitorum Smuggler"
	possible_origins = list("Munitorum Smuggler", "Ghoul Smuggler")
	speech = list(TRADER_HAIL_GENERIC    = "Looking for ammo or just trouble?",
				TRADER_HAIL_DENY         = "You’re wasting my time. Move along before you regret it.",

				TRADER_TRADE_COMPLETE    = "Done. Don’t waste it; you’ll need every shot.",
				TRADER_NO_BLACKLISTED    = "I’m no heretic’s quartermaster. Take that filth elsewhere.",
				TRADER_NO_GOODS          = "No goods, no trade. I don’t deal in charity.",
				TRADER_NOT_ENOUGH        = "That won’t cover the cost. Come back when you’re serious.",
				TRADER_HOW_MUCH          = "It’s going to cost you… VALUE.",

				TRADER_COMPLEMENT_FAILURE   = "You’d do well to shut your mouth before I shut it for you.",
				TRADER_COMPLEMENT_SUCCESS   = "Heh, not bad. I’ve heard worse.",
				TRADER_INSULT_GOOD          = "I expected better. Clearly, I was wrong.",
				TRADER_INSULT_BAD           = "Say that again, and you’ll eat a charge pack."
				)


	possible_trading_items = list(
		/obj/item/ammo_casing/rocket/krak = TRADER_THIS_TYPE,
		/obj/item/grenade/flashbang/triplex = TRADER_THIS_TYPE,
		/obj/item/ammo_magazine/shotholder = TRADER_ALL,
		/obj/item/ammo_magazine/radcarbine = TRADER_ALL,
		/obj/item/ammo_magazine/speedloader = TRADER_ALL,
		/obj/item/ammo_magazine/bolt_rifle_magazine = TRADER_ALL,
		/obj/item/ammo_magazine/bolt_pistol_magazine = TRADER_ALL
	)

/datum/trader/ship/ammoshop2
	stock_quantities = list(
		/obj/item/ammo_magazine/machine_pistol = 7,
		/obj/item/ammo_magazine/magnum = 7,
		/obj/item/ammo_magazine/magnum/ap = 5,
		/obj/item/ammo_magazine/magnum/empty = 4,
		/obj/item/ammo_magazine/magnum/ms = 4,
		/obj/item/ammo_magazine/pistol = 10,
		/obj/item/ammo_magazine/pistol/ap = 6,
		/obj/item/ammo_magazine/pistol/double = 7,
		/obj/item/ammo_magazine/pistol/double/practice = 8,
		/obj/item/ammo_magazine/pistol/double/rubber = 6,
		/obj/item/ammo_magazine/pistol/empty = 4,
		/obj/item/ammo_magazine/pistol/ms = 4,
		/obj/item/ammo_magazine/pistol/rubber = 8,
		/obj/item/ammo_magazine/pistol/small = 10,
		/obj/item/ammo_magazine/pistol/small/ap = 6,
		/obj/item/ammo_magazine/pistol/small/empty = 4,
		/obj/item/ammo_magazine/pistol/small/ms = 4,
		/obj/item/ammo_magazine/pistol/small/oneway = 5,
		/obj/item/ammo_magazine/pistol/throwback = 6,
		/obj/item/ammo_magazine/shotgunmag = 8,
		/obj/item/ammo_magazine/shotgunmag/ap = 5,
		/obj/item/ammo_magazine/shotgunmag/beanbag = 6,
		/obj/item/ammo_magazine/shotgunmag/flechette = 5,
		/obj/item/ammo_magazine/shotgunmag/ms = 4,
		/obj/item/ammo_magazine/shotgunmag/shot = 8,
		/obj/item/ammo_magazine/smg = 7
	)
	name = "Munition Bulk Trader"
	name_language = TRADER_DEFAULT_NAME
	origin = "Munition Bulk Trader"
	possible_origins = list("Munition Bulk Trader", "The Supplier")
	speech = list(TRADER_HAIL_GENERIC    = "Looking for ammo or just trouble?",
				TRADER_HAIL_DENY         = "You’re wasting my time. Move along before you regret it.",

				TRADER_TRADE_COMPLETE    = "Done. Don’t waste it; you’ll need every shot.",
				TRADER_NO_BLACKLISTED    = "I’m no heretic’s quartermaster. Take that filth elsewhere.",
				TRADER_NO_GOODS          = "No goods, no trade. I don’t deal in charity.",
				TRADER_NOT_ENOUGH        = "That won’t cover the cost. Come back when you’re serious.",
				TRADER_HOW_MUCH          = "It’s going to cost you… VALUE.",

				TRADER_COMPLEMENT_FAILURE   = "You’d do well to shut your mouth before I shut it for you.",
				TRADER_COMPLEMENT_SUCCESS   = "Heh, not bad. I’ve heard worse.",
				TRADER_INSULT_GOOD          = "I expected better. Clearly, I was wrong.",
				TRADER_INSULT_BAD           = "Say that again, and you’ll eat a charge pack."
				)


	possible_trading_items = list(
		/obj/item/ammo_magazine/machine_pistol = TRADER_THIS_TYPE,
		/obj/item/ammo_magazine/smg = TRADER_THIS_TYPE,
		/obj/item/ammo_magazine/magnum = TRADER_ALL,
		/obj/item/ammo_magazine/pistol = TRADER_ALL,
		/obj/item/ammo_magazine/shotgunmag = TRADER_ALL,
	)

/datum/trader/ship/ammoshop3
	stock_quantities = list(
		/obj/item/ammo_magazine/autogun = 10,
		/obj/item/ammo_magazine/autogun/ap = 6,
		/obj/item/ammo_magazine/autogun/militarum = 10,
		/obj/item/ammo_magazine/autogun/militarum/ap = 6,
		/obj/item/ammo_magazine/autogun/militarum/ms = 4,
		/obj/item/ammo_magazine/autogun/ms = 4,
		/obj/item/ammo_magazine/autogunheavy = 5,
		/obj/item/ammo_magazine/autogunheavy/kp = 2,
		/obj/item/ammo_magazine/heavy = 6,
		/obj/item/ammo_magazine/heavy/ap = 4,
		/obj/item/ammo_magazine/heavy/kp = 2,
		/obj/item/clothing/head/helmet/flak = 5,
		/obj/item/clothing/head/helmet/flak/carapace = 2,
		/obj/item/clothing/head/helmet/flak/conscript/pdf = 6,
		/obj/item/clothing/suit/armor/grim/cadian = 4,
		/obj/item/clothing/suit/armor/grim/cadian/carapace = 2,
		/obj/item/clothing/suit/armor/grim/cadian/conscript/pdf = 5,
		/obj/item/device/targeting_device = 2,
		/obj/item/grenade/flashbang/triplex = 4,
		/obj/item/gun/energy/lasgun/kantrael = 4,
		/obj/item/gun/energy/lasgun/laspistol/militarum = 5,
		/obj/item/mortar_launcher = 1,
		/obj/item/pod_chip/bolter = 1,
		/obj/item/pod_chip/longlas = 2,
		/obj/item/pod_chip/munitions = 2,
		/obj/item/pod_chip/stubber = 2,
		/obj/item/storage/box/ammo/mortar = 4
	)
	standing_stock = list(
		/obj/item/mortar_launcher,
		/obj/item/storage/box/ammo/mortar,
		/obj/item/device/targeting_device,
		/obj/item/pod_chip,
		/obj/item/pod_chip/longlas,
		/obj/item/pod_chip/stubber,
		/obj/item/pod_chip/bolter,
		/obj/item/pod_chip/munitions,
		/obj/item/ammo_magazine/bolt_belt
	)
	name = "Militarum Trader"
	name_language = TRADER_DEFAULT_NAME
	origin = "Militarum Trader"
	possible_origins = list("Militarum Trader", "Naval Smuggler")
	speech = list(TRADER_HAIL_GENERIC    = "Looking for surplus kit or just trouble?",
				TRADER_HAIL_DENY         = "You’re wasting my time. Move along before you regret it.",

				TRADER_TRADE_COMPLETE    = "Done. Don’t waste it; you’ll need every shot.",
				TRADER_NO_BLACKLISTED    = "I’m no heretic’s quartermaster. Take that filth elsewhere.",
				TRADER_NO_GOODS          = "No goods, no trade. I don’t deal in charity.",
				TRADER_NOT_ENOUGH        = "That won’t cover the cost. Come back when you’re serious.",
				TRADER_HOW_MUCH          = "It’s going to cost you… VALUE.",

				TRADER_COMPLEMENT_FAILURE   = "You’d do well to shut your mouth before I shut it for you.",
				TRADER_COMPLEMENT_SUCCESS   = "Heh, not bad. I’ve heard worse.",
				TRADER_INSULT_GOOD          = "I expected better. Clearly, I was wrong.",
				TRADER_INSULT_BAD           = "Say that again, and you’ll eat a charge pack."
				)


	possible_trading_items = list(
		/obj/item/ammo_magazine/autogun = TRADER_ALL,
		/obj/item/ammo_magazine/heavy = TRADER_ALL,
		/obj/item/ammo_magazine/autogunheavy = TRADER_ALL,
		/obj/item/grenade/flashbang/triplex = TRADER_THIS_TYPE,
		/obj/item/gun/energy/lasgun/kantrael = TRADER_THIS_TYPE,
		/obj/item/gun/energy/lasgun/laspistol/militarum = TRADER_THIS_TYPE,
		/obj/item/clothing/suit/armor/grim/cadian = TRADER_THIS_TYPE,
		/obj/item/clothing/suit/armor/grim/cadian/conscript/pdf = TRADER_THIS_TYPE,
		/obj/item/clothing/suit/armor/grim/cadian/carapace = TRADER_THIS_TYPE,
		/obj/item/clothing/head/helmet/flak = TRADER_THIS_TYPE,
		/obj/item/clothing/head/helmet/flak/conscript/pdf = TRADER_THIS_TYPE,
		/obj/item/clothing/head/helmet/flak/carapace = TRADER_THIS_TYPE
	)

// The delivery charge replaces the usual merchant margin on this consignment.
/datum/trader/ship/ammoshop3/get_item_value(trading_num, skill = SKILL_MAX)
	var/product = trading_items[trading_num]
	if(product != /obj/item/pod_chip/munitions)
		return ..()
	if(isnull(visit_prices[product]))
		visit_prices[product] = scrip_round(get_value(product) * 1.1)
	return visit_prices[product]

/datum/trader/ship/laspacks
	stock_quantities = list(
		/obj/item/cell/device/high/laspack = 8,
		/obj/item/cell/device/high/laspack/hotshot = 5,
		/obj/item/cell/device/high/laspack/seolite = 2,
		/obj/item/cell/device/high/mechanicus = 4,
		/obj/item/cell/device/high/melta = 4,
		/obj/item/cell/device/high/xenos = 2
	)
	name = "Mordian Smuggler"
	name_language = TRADER_DEFAULT_NAME
	origin = "Mordian Smuggler"
	possible_origins = list("Mordian Smuggler", "Valhallan Supplies")
	speech = list(TRADER_HAIL_GENERIC    = "Looking for laspacks or just trouble?",
				TRADER_HAIL_DENY         = "You’re wasting my time. Move along before you regret it.",

				TRADER_TRADE_COMPLETE    = "Done. Don’t waste it; you’ll need every shot.",
				TRADER_NO_BLACKLISTED    = "I’m no heretic’s quartermaster. Take that filth elsewhere.",
				TRADER_NO_GOODS          = "No goods, no trade. I don’t deal in charity.",
				TRADER_NOT_ENOUGH        = "That won’t cover the cost. Come back when you’re serious.",
				TRADER_HOW_MUCH          = "It’s going to cost you… VALUE.",

				TRADER_COMPLEMENT_FAILURE   = "You’d do well to shut your mouth before I shut it for you.",
				TRADER_COMPLEMENT_SUCCESS   = "Heh, not bad. I’ve heard worse.",
				TRADER_INSULT_GOOD          = "I expected better. Clearly, I was wrong.",
				TRADER_INSULT_BAD           = "Say that again, and you’ll eat a charge pack."
				)

	possible_trading_items = list(
		/obj/item/cell/device/high/laspack = TRADER_ALL,
		/obj/item/cell/device/high/mechanicus = TRADER_THIS_TYPE,
		/obj/item/cell/device/high/melta = TRADER_THIS_TYPE,
		/obj/item/cell/device/high/xenos = TRADER_THIS_TYPE
	)

/datum/trader/ship/egunshop
	default_quantity = 2
	stock_quantities = list(
		/obj/item/gun/energy/lasgun/accatran = 4,
		/obj/item/gun/energy/lasgun/catachan = 3,
		/obj/item/gun/energy/lasgun/grim = 4,
		/obj/item/gun/energy/lasgun/hotshot/bloodpact = 1,
		/obj/item/gun/energy/lasgun/hotshot/masterwork = 1,
		/obj/item/gun/energy/lasgun/hotshot/volkite = 1,
		/obj/item/gun/energy/lasgun/kantrael = 5,
		/obj/item/gun/energy/lasgun/laspistol = 5,
		/obj/item/gun/energy/lasgun/laspistol/accatran = 3,
		/obj/item/gun/energy/lasgun/laspistol/digital = 1,
		/obj/item/gun/energy/lasgun/laspistol/grim = 4,
		/obj/item/gun/energy/lasgun/laspistol/hellpistol/seolite = 1,
		/obj/item/gun/energy/lasgun/laspistol/lord = 1,
		/obj/item/gun/energy/lasgun/laspistol/lucius = 3,
		/obj/item/gun/energy/lasgun/laspistol/militarum = 5,
		/obj/item/gun/energy/lasgun/lucius = 4,
		/obj/item/gun/energy/lasgun/triplex = 3
	)
	name = "Lasman's Gantry"
	name_language = TRADER_DEFAULT_NAME
	origin = "Lasman's Gantry"
	possible_origins = list("Lasman's Gantry", "PDF Depot #517")
	speech = list(TRADER_HAIL_GENERIC    = "Welcome to the future of warfare! ORIGIN, your one-stop shop for energy weaponry!",
				TRADER_HAIL_DENY         = "I'm sorry, your communication channel has been blacklisted.",

				TRADER_TRADE_COMPLETE    = "Thank you, your purchase has been logged and you have automatically liked our Spacebook page.",
				TRADER_NO_BLACKLISTED   = "I'm sorry, is that a joke?",
				TRADER_NO_GOODS    = "We deal in cash.",
				TRADER_NOT_ENOUGH  = "State of the art weaponry costs more than that.",
				TRADER_HOW_MUCH          = "All our quality weapons are priceless, but I'd give that to you for VALUE.",

				TRADER_COMPLEMENT_FAILURE   = "If I was dumber I probably would have believed you.",
				TRADER_COMPLEMENT_SUCCESS = "Yes, I am very smart.",
				TRADER_INSULT_GOOD       = "Energy weapons are TWICE the gun kinetic guns are!",
				TRADER_INSULT_BAD        = "That's... very mean. I won't think twice about blacklisting your channel, so stop."
				)

	possible_trading_items = list(/obj/item/gun/energy/lasgun                     = TRADER_SUBTYPES_ONLY)

/datum/trader/dogan
	default_quantity = 1
	stock_quantities = list(
		/obj/item/device/targeting_device/tau = 2,
		/obj/item/gun/energy/meltagun = 2,
		/obj/item/gun/energy/plasma = 2,
		/obj/item/gun/energy/plasma/pistol = 2,
		/obj/item/gun/energy/tau/pulserifle = 2
	)
	standing_stock = list(/obj/item/device/targeting_device/tau)
	name = "Dogan"
	origin = "Dogan's Gun Beacon"
	speech = list(TRADER_HAIL_GENERIC    = "Hello! This is an automatic recording of me, Mr. Dogan! I hope you like the... GUNS... I've got in store for you today.",
				TRADER_HAIL_DENY         = "I formally welcome you to... NOT... visit our store!",

				TRADER_TRADE_COMPLETE    = "Thank you for... PURCHASING... that quality... ITEM... from me!",
				TRADER_NO_BLACKLISTED   = "Thank you for... that quality... ILLEGAL OFFER THAT I WILL REFUSE... from me!",
				TRADER_NO_GOODS    = "Thank you for... that quality... OFFER THAT ISN'T MONEY THAT I WILL REFUSE... from me!",
				TRADER_NOT_ENOUGH  = "Thank you for... that quality... OFFER THAT IS NOT ENOUGH... from me!",
				TRADER_HOW_MUCH          = "Thank you for... ASKING ME ABOUT MY PRICES... that quality... ITEM is worth VALUE... from me!",

				TRADER_COMPLEMENT_FAILURE   = "Thank you for... that quality... COMPLIMENT... from me!",
				TRADER_COMPLEMENT_SUCCESS = "Thank you for... that quality... COMPLIMENT... from me!",
				TRADER_INSULT_GOOD       = "Thank you for... that quality... INSULT... from me!",
				TRADER_INSULT_BAD        = "Thank you for... that quality... INSULT... from me!"
				)
	compliment_increase = 0
	insult_drop = 0

	possible_trading_items = list(/obj/item/gun/energy/plasma                 = TRADER_ALL,
								/obj/item/gun/energy/meltagun                 = TRADER_ALL,
								/obj/item/gun/energy/tau/railgun                 = TRADER_THIS_TYPE,
								/obj/item/gun/energy/tau/pulserifle                         = TRADER_THIS_TYPE)
