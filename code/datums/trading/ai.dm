/*

TRADING BEACON

Trading beacons are generic AI driven trading outposts.
They sell generic supplies and ask for generic supplies.
*/

/datum/trader/trading_beacon
	stock_quantities = list(
		/obj/item/clothing/glasses/augment = 1,
		/obj/item/clothing/glasses/augment_binoculars = 1,
		/obj/item/clothing/glasses/ballistic/engi = 2,
		/obj/item/clothing/glasses/ballistic/medic = 2,
		/obj/item/clothing/glasses/ballistic/security = 2,
		/obj/item/clothing/glasses/blacksun = 1,
		/obj/item/clothing/glasses/blacksun/skitarii = 1,
		/obj/item/clothing/glasses/cadiangoggles/elite = 1,
		/obj/item/clothing/glasses/eyepatch/hud = 2,
		/obj/item/clothing/glasses/eyepatch/hud/medical = 2,
		/obj/item/clothing/glasses/eyepatch/hud/meson = 2,
		/obj/item/clothing/glasses/eyepatch/hud/security = 2,
		/obj/item/clothing/glasses/night = 2,
		/obj/item/clothing/glasses/night/aviators = 2,
		/obj/item/clothing/glasses/night/aviators/catachan = 1,
		/obj/item/clothing/glasses/science/magos = 1,
		/obj/item/clothing/glasses/science/techpriest = 2,
		/obj/item/clothing/glasses/scion = 1,
		/obj/item/clothing/glasses/sniper = 1,
		/obj/item/clothing/glasses/tacgoggles = 2,
		/obj/item/clothing/glasses/thermal = 1,
		/obj/item/clothing/glasses/thermal/aviators = 1,
		/obj/item/clothing/glasses/thermal/plain = 1,
		/obj/item/clothing/glasses/thermal/plain/eyepatch = 1,
		/obj/item/clothing/glasses/thermal/plain/jensen = 1,
		/obj/item/clothing/glasses/thermal/plain/monocle = 1,
		/obj/item/clothing/glasses/thermal/syndi = 1,
		/obj/item/clothing/glasses/thermal/syndi/aviators = 1,
		/obj/item/clothing/glasses/vindicare = 1,
		/obj/item/clothing/glasses/welding/superior = 2,
		/obj/item/storage/backpack = 5,
		/obj/item/storage/backpack/armour_battery = 1,
		/obj/item/storage/backpack/armour_battery/militarum = 1,
		/obj/item/storage/backpack/armour_battery/militarum/field = 1,
		/obj/item/storage/backpack/dufflebag/com = 2,
		/obj/item/storage/backpack/dufflebag/contraband = 1,
		/obj/item/storage/backpack/dufflebag/syndie = 1,
		/obj/item/storage/backpack/santabag = 1,
		/obj/item/storage/backpack/satchel/warfare/heavy = 1,
		/obj/item/storage/backpack/satchel/warfare/kroot = 2,
		/obj/item/storage/backpack/satchel/warfare/ogryn = 2,
		/obj/item/storage/backpack/weldpack = 1,
		/obj/item/storage/bag/plasticbag = 5,
		/obj/item/storage/bag/trash = 5,
		/obj/item/storage/bag/trash/bluespace = 1,
		/obj/item/storage/belt/champion = 1,
		/obj/item/storage/briefcase = 2,
		/obj/item/storage/fancy/matches = 5,
		/obj/item/storage/fancy/matches/matchbook = 5,
		/obj/item/storage/fancy/matches/matchbox = 5,
		/obj/item/storage/fancy/matches/matchbox/seolite = 5,
		/obj/item/storage/fancy/smokable/antag/fire = 1,
		/obj/item/storage/fancy/smokable/antag/mindbreaker = 1,
		/obj/item/storage/fancy/smokable/antag/smoke = 1,
		/obj/item/storage/fancy/smokable/antag/tricordrazine = 1,
		/obj/item/storage/fancy/smokable/case/syndiecoins = 1,
		/obj/item/storage/fancy/smokable/cigar = 2,
		/obj/item/storage/fancy/smokable/cigar/seolite = 1,
		/obj/item/storage/fancy/vials = 5,
		/obj/item/storage/laundry_basket = 2,
		/obj/item/storage/ore = 5,
		/obj/item/storage/photo_album = 2,
		/obj/item/storage/plants = 4,
		/obj/item/storage/secure/briefcase = 1,
		/obj/item/storage/toolbox = 5,
		/obj/item/storage/toolbox/crystal = 1,
		/obj/item/storage/toolbox/electrical = 5,
		/obj/item/storage/toolbox/mechanical = 5,
		/obj/item/storage/toolbox/syndicate = 1,
		/obj/item/storage/wallet = 5
	)
	name = "Machine Spirit"
	origin = "Trading Beacon"
	name_language = LANGUAGE_MECHANICUS
	trade_flags = TRADER_MONEY|TRADER_GOODS
	speech = list(TRADER_HAIL_GENERIC    = "Greetings, I am MERCHANT, Artifical Intelligence onboard ORIGIN, tasked with trading goods in return for CURRENCY and supplies.",
				TRADER_HAIL_DENY         = "We are sorry, your connection has been blacklisted. Have a nice day.",

				TRADER_TRADE_COMPLETE    = "Thank you for your patronage.",
				TRADER_NOT_ENOUGH  = "I'm sorry, your offer is not worth what you are asking for.",
				TRADER_NO_BLACKLISTED = "You have offered a blacklisted item. My laws do not allow me to trade for that.",
				TRADER_HOW_MUCH          = "ITEM will cost you roughly VALUE CURRENCY, or something of equal worth.",
				TRADER_WHAT_WANT         = "I have logged need for",

				TRADER_COMPLEMENT_FAILURE   = "I'm sorry, I am not allowed to let compliments affect the trade.",
				TRADER_COMPLEMENT_SUCCESS = "Thank you, but that will not not change our business interactions.",
				TRADER_INSULT_GOOD       = "I do not understand, are we not on good terms?",
				TRADER_INSULT_BAD        = "I do not understand, are you insulting me?",

				TRADER_BRIBE_FAILURE     = "You have given me money to stay, however, I am a station. I do not leave.",
				)
	possible_wanted_items = list(/obj/item/device                       = TRADER_SUBTYPES_ONLY,
								/obj/item/device/assembly                = TRADER_BLACKLIST_ALL,
								/obj/item/device/assembly_holder         = TRADER_BLACKLIST_ALL,
								/obj/item/device/encryptionkey/syndicate = TRADER_BLACKLIST,
								/obj/item/tank/phoron/onetankbomb = TRADER_BLACKLIST,
								/obj/item/device/radio                   = TRADER_BLACKLIST_ALL,
								/obj/item/modular_computer/pda                     = TRADER_BLACKLIST_SUB,
								/obj/item/device/uplink                  = TRADER_BLACKLIST)
	possible_trading_items = list(/obj/item/storage/bag                       = TRADER_SUBTYPES_ONLY,
								/obj/item/storage/bag/cash/massivebundle           = TRADER_BLACKLIST,
								/obj/item/storage/backpack                    = TRADER_ALL,
								/obj/item/storage/backpack/cultpack           = TRADER_BLACKLIST,
								/obj/item/storage/backpack/holding            = TRADER_BLACKLIST,
								/obj/item/storage/backpack/satchel/grey/withwallet = TRADER_BLACKLIST,
								/obj/item/storage/backpack/satchel/contraband = TRADER_BLACKLIST_ALL,
								/obj/item/storage/backpack/chameleon          = TRADER_BLACKLIST,
								/obj/item/storage/backpack/tau                = TRADER_BLACKLIST_ALL,
								/obj/item/storage/backpack/dufflebag/syndie   = TRADER_BLACKLIST_SUB,
								/obj/item/storage/belt/champion               = TRADER_THIS_TYPE,
								/obj/item/storage/briefcase                   = TRADER_THIS_TYPE,
								/obj/item/storage/fancy                       = TRADER_SUBTYPES_ONLY,
								/obj/item/storage/laundry_basket              = TRADER_THIS_TYPE,
								/obj/item/storage/secure/briefcase            = TRADER_THIS_TYPE,
								/obj/item/storage/plants                      = TRADER_THIS_TYPE,
								/obj/item/storage/ore                         = TRADER_THIS_TYPE,
								/obj/item/storage/toolbox                     = TRADER_ALL,
								/obj/item/storage/wallet                      = TRADER_THIS_TYPE,
								/obj/item/storage/photo_album                 = TRADER_THIS_TYPE,
								/obj/item/clothing/glasses                           = TRADER_SUBTYPES_ONLY,
								/obj/item/clothing/glasses/hud                       = TRADER_BLACKLIST_ALL,
								/obj/item/clothing/glasses/blindfold/tape = TRADER_BLACKLIST,
								/obj/item/clothing/glasses/chameleon                 = TRADER_BLACKLIST
								)

	insult_drop = 0
	compliment_increase = 0

/datum/trader/trading_beacon/New()
	..()
	origin = "[origin] #[rand(100,999)]"

/datum/trader/trading_beacon/mine
	default_quantity = 2
	stock_quantities = list(
		/obj/item/ore/aluminium = 30,
		/obj/item/ore/coal = 30,
		/obj/item/ore/diamond = 6,
		/obj/item/ore/glass = 30,
		/obj/item/ore/gold = 14,
		/obj/item/ore/hydrogen = 8,
		/obj/item/ore/iron = 40,
		/obj/item/ore/osmium = 10,
		/obj/item/ore/phoron = 16,
		/obj/item/ore/rutile = 24,
		/obj/item/ore/silver = 18,
		/obj/item/ore/uranium = 14,
		/obj/item/stack/material/diamond = 4,
		/obj/item/stack/material/glass = 25,
		/obj/item/stack/material/glass/boron = 8,
		/obj/item/stack/material/glass/boron_reinforced = 6,
		/obj/item/stack/material/glass/reinforced = 15,
		/obj/item/stack/material/glass/reinforced/fifty = 1,
		/obj/item/stack/material/glass/reinforced/ten = 4,
		/obj/item/stack/material/glass/ten = 5,
		/obj/item/stack/material/gold = 10,
		/obj/item/stack/material/iron = 30,
		/obj/item/stack/material/marble = 8,
		/obj/item/stack/material/mhydrogen = 5,
		/obj/item/stack/material/osmium = 6,
		/obj/item/stack/material/phoron = 10,
		/obj/item/stack/material/plasteel = 20,
		/obj/item/stack/material/plastic = 15,
		/obj/item/stack/material/platinum = 8,
		/obj/item/stack/material/sandstone = 12,
		/obj/item/stack/material/silver = 12,
		/obj/item/stack/material/steel = 40,
		/obj/item/stack/material/tritium = 5,
		/obj/item/stack/material/uranium = 8,
		/obj/machinery/mining/drill = 1
	)
	origin = "Mining Beacon"

	possible_trading_items = list(/obj/item/ore                    = TRADER_SUBTYPES_ONLY,
								/obj/item/stack/material/glass            = TRADER_ALL,
								/obj/item/stack/material/glass/fifty      = TRADER_BLACKLIST,
								/obj/item/stack/material/iron             = TRADER_THIS_TYPE,
								/obj/item/stack/material/sandstone        = TRADER_THIS_TYPE,
								/obj/item/stack/material/marble           = TRADER_THIS_TYPE,
								/obj/item/stack/material/diamond          = TRADER_THIS_TYPE,
								/obj/item/stack/material/uranium          = TRADER_THIS_TYPE,
								/obj/item/stack/material/phoron           = TRADER_THIS_TYPE,
								/obj/item/stack/material/plastic          = TRADER_THIS_TYPE,
								/obj/item/stack/material/gold             = TRADER_THIS_TYPE,
								/obj/item/stack/material/silver           = TRADER_THIS_TYPE,
								/obj/item/stack/material/platinum         = TRADER_THIS_TYPE,
								/obj/item/stack/material/mhydrogen        = TRADER_THIS_TYPE,
								/obj/item/stack/material/tritium          = TRADER_THIS_TYPE,
								/obj/item/stack/material/osmium           = TRADER_THIS_TYPE,
								/obj/item/stack/material/steel            = TRADER_THIS_TYPE,
								/obj/item/stack/material/plasteel         = TRADER_THIS_TYPE,
								/obj/machinery/mining                     = TRADER_SUBTYPES_ONLY
								)

/datum/trader/trading_beacon/manufacturing
	default_quantity = 2
	stock_quantities = list(
		/obj/item/bee_pack = 3,
		/obj/item/glass_jar = 6,
		/obj/item/honey_frame = 6,
		/obj/item/stock_parts/capacitor/adv = 6,
		/obj/item/stock_parts/manipulator/nano = 6,
		/obj/item/stock_parts/matter_bin/adv = 5,
		/obj/item/stock_parts/micro_laser/high = 4,
		/obj/item/stock_parts/scanning_module/adv = 5,
		/obj/structure/girder = 10,
		/obj/structure/grille = 8,
		/obj/structure/mopbucket = 3,
		/obj/structure/ore_box = 3,
		/obj/structure/safe = 1
	)
	origin = "Manifacturing Beacon"

	possible_trading_items = list(/obj/item/stock_parts/scanning_module/adv = TRADER_THIS_TYPE,
								/obj/item/stock_parts/manipulator/nano = TRADER_THIS_TYPE,
								/obj/item/stock_parts/micro_laser/high = TRADER_THIS_TYPE,
								/obj/item/stock_parts/matter_bin/adv = TRADER_THIS_TYPE,
								/obj/item/stock_parts/capacitor/adv = TRADER_THIS_TYPE,
								/obj/structure/girder               = TRADER_THIS_TYPE,
								/obj/structure/grille               = TRADER_THIS_TYPE,
								/obj/structure/mopbucket            = TRADER_THIS_TYPE,
								/obj/structure/ore_box              = TRADER_THIS_TYPE,
								/obj/structure/coatrack             = TRADER_THIS_TYPE,
								/obj/structure/bookcase             = TRADER_THIS_TYPE,
								/obj/item/bee_pack                  = TRADER_THIS_TYPE,
								/obj/item/bee_smoker                = TRADER_THIS_TYPE,
								/obj/item/beehive_assembly          = TRADER_THIS_TYPE,
								/obj/item/glass_jar                 = TRADER_THIS_TYPE,
								/obj/item/honey_frame               = TRADER_THIS_TYPE,
								/obj/structure/dispenser            = TRADER_SUBTYPES_ONLY,
								/obj/structure/filingcabinet        = TRADER_THIS_TYPE,
								/obj/structure/safe                 = TRADER_THIS_TYPE,
								/obj/structure/plushie              = TRADER_SUBTYPES_ONLY,
								/obj/structure/sign                 = TRADER_SUBTYPES_ONLY,
								/obj/structure/sign/double          = TRADER_BLACKLIST_ALL,
								/obj/structure/sign/goldenplaque    = TRADER_BLACKLIST_ALL,
								/obj/structure/sign/poster          = TRADER_BLACKLIST
								)
