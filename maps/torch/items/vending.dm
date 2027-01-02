/obj/machinery/vending/mredispenser/dauntless
	name = "ration dispenser"
	desc = "A dispenser for sealed field rations."
	product_slogans = null
	product_ads = null
	initial_stock_limit = 3
	contraband = list(
		/obj/item/reagent_containers/food/snacks/liquidfood
	)

/obj/machinery/vending/coffee/dauntless
	name = "recaf dispenser"
	desc = "A hot drink dispenser with a recessed cup tray."
	product_ads = null
	antag_slogans = null
	products = list(
		/obj/item/reagent_containers/food/drinks/coffee,
		/obj/item/reagent_containers/food/drinks/tea/black,
		/obj/item/reagent_containers/food/drinks/h_chocolate
	)

/obj/machinery/vending/cola/dauntless
	name = "refreshment dispenser"
	desc = "A refrigerated drinks dispenser."
	product_slogans = null
	product_ads = null
	antag_slogans = null
	products = list(
		/obj/item/reagent_containers/food/drinks/cans/waterbottle,
		/obj/item/reagent_containers/food/drinks/cans/cola,
		/obj/item/reagent_containers/food/drinks/cans/iced_tea
	)

/obj/machinery/vending/cigarette/dauntless
	name = "tobacco dispenser"
	desc = "A dispenser for tobacco and smoking supplies."
	product_slogans = null
	product_ads = null
	antag_slogans = null
	products = list(
		/obj/item/storage/cigpaper/filters,
		/obj/item/storage/cigpaper,
		/obj/item/storage/cigpaper/fancy,
		/obj/item/storage/chewables/rollable/bad,
		/obj/item/storage/chewables/rollable/generic,
		/obj/item/storage/chewables/rollable/fine,
		/obj/item/storage/chewables/rollable/rollingkit,
		/obj/item/storage/fancy/smokable/transstellar,
		/obj/item/storage/fancy/smokable/luckystars,
		/obj/item/storage/fancy/smokable/jerichos,
		/obj/item/storage/fancy/smokable/menthols,
		/obj/item/storage/fancy/smokable/carcinomas,
		/obj/item/storage/fancy/smokable/professionals,
		/obj/item/storage/fancy/smokable/trident,
		/obj/item/storage/fancy/smokable/trident_mint,
		/obj/item/storage/fancy/smokable/trident_fruit,
		/obj/item/storage/fancy/matches/matchbox,
		/obj/item/storage/fancy/matches/matchbook,
		/obj/item/flame/lighter/random,
		/obj/item/storage/chewables/tobacco,
		/obj/item/storage/chewables/tobacco2,
		/obj/item/storage/chewables/tobacco3
	)
	contraband = list(
		/obj/item/flame/lighter/zippo
	)

/obj/machinery/vending/dinnerware/dauntless
	name = "galley stores"
	desc = "A cabinet for crockery and kitchen utensils."
	product_ads = null
	antag_slogans = null
	products = list(
		/obj/item/tray,
		/obj/item/serving_bowl,
		/obj/item/reagent_containers/food/drinks/glass2/coffeecup,
		/obj/item/reagent_containers/food/drinks/pitcher,
		/obj/item/material/kitchen/rollingpin
	)

/obj/machinery/vending/boozeomat/dauntless
	name = "spirit cabinet"
	desc = "A refrigerated cabinet for bottled spirits and glassware."
	product_slogans = null
	product_ads = null
	antag_slogans = null

/obj/machinery/vending/fitness/dauntless
	name = "exercise supplies"
	desc = "A dispenser for drinks, food and towels."
	product_slogans = null
	product_ads = null
	antag_slogans = null
	products = list(
		/obj/item/reagent_containers/food/drinks/cans/waterbottle,
		/obj/item/reagent_containers/food/drinks/small_milk,
		/obj/item/reagent_containers/food/snacks/proteinbar,
		/obj/item/reagent_containers/food/drinks/glass2/fitnessflask,
		/obj/item/towel/random
	)

/obj/machinery/vending/lavatory/dauntless
	name = "washroom supplies"
	desc = "A dispenser for soap and toiletries."
	product_slogans = null
	antag_slogans = null
	contraband = list()

/obj/machinery/vending/fashionvend/dauntless
	name = "personal effects"
	desc = "A cabinet for combs, cosmetics and personal effects."
	product_slogans = null
	product_ads = null
	antag_slogans = null
	vend_reply = null
	contraband = list(
		/obj/item/clothing/glasses/eyepatch
	)
	antag = list(
		/obj/item/clothing/shoes/laceup/sneakies = 0,
		/obj/item/storage/backpack/chameleon/sydie_kit = 0,
		/obj/item/device/chameleon = 0
	)

/obj/machinery/vending/hydroseeds/dauntless
	name = "seed rack"
	desc = "A rack of labelled seed packets."
	product_slogans = null
	product_ads = null
	products = list(
		/obj/item/seeds/potatoseed,
		/obj/item/seeds/tomatoseed,
		/obj/item/seeds/wheatseed,
		/obj/item/seeds/soyaseed,
		/obj/item/seeds/carrotseed
	)

/obj/machinery/vending/hydronutrients/dauntless
	name = "horticultural supplies"
	desc = "A dispenser for fertiliser and horticultural supplies."
	product_slogans = null
	product_ads = null
	antag_slogans = null

/obj/machinery/vending/tool/dauntless
	name = "tool dispenser"
	desc = "A dispenser for hand tools and repair supplies."
	antag_slogans = null

/obj/machinery/vending/generic/dauntless
	name = "component stores"
	desc = "A cabinet for small electrical components."
	product_ads = null
	antag_slogans = null

/obj/machinery/vending/engineering/dauntless
	name = "Mechanicus tool dispensary"
	desc = "A steel cabinet for tools and protective equipment."
	antag_slogans = null
	products = list(
		/obj/item/storage/belt/utility,
		/obj/item/clothing/gloves/insulated,
		/obj/item/screwdriver,
		/obj/item/crowbar,
		/obj/item/wirecutters,
		/obj/item/wrench,
		/obj/item/weldingtool,
		/obj/item/clothing/head/welding
	)

/obj/machinery/vending/engivend/dauntless
	name = "electrical stores"
	desc = "A dispenser for wiring components and control boards."
	antag_slogans = null
	products = list(
		/obj/item/device/multitool,
		/obj/item/device/geiger,
		/obj/item/airlock_electronics,
		/obj/item/intercom_electronics,
		/obj/item/module/power_control,
		/obj/item/airalarm_electronics,
		/obj/item/cell/standard
	)

/obj/machinery/vending/robotics/dauntless
	name = "servitor maintenance supplies"
	desc = "A dispenser for diagnostic tools and servitor parts."
	antag_slogans = null
	products = list(
		/obj/item/reagent_containers/food/drinks/bottle/oiljug,
		/obj/item/stack/cable_coil,
		/obj/item/device/flash/synthetic,
		/obj/item/cell/standard,
		/obj/item/device/robotanalyzer
	)

/obj/machinery/vending/security/dauntless
	name = "Enforcer supplies"
	desc = "A cabinet for restraints and Enforcer equipment."
	product_ads = null
	antag_slogans = null
	products = list(
		/obj/item/handcuffs,
		/obj/item/device/flash,
		/obj/item/reagent_containers/spray/pepper,
		/obj/item/device/holowarrant,
		/obj/item/storage/box/evidence
	)
	contraband = list(
		/obj/item/clothing/glasses/sunglasses
	)

/obj/machinery/vending/phoronresearch/dauntless
	name = "research components"
	desc = "A dispenser for laboratory components."
	antag_slogans = null
	req_access = list(access_mechanicus_command)
	products = list(
		/obj/item/device/transfer_valve,
		/obj/item/device/assembly/timer,
		/obj/item/device/assembly/signaler,
		/obj/item/device/assembly/prox_sensor,
		/obj/item/device/assembly/igniter
	)

/obj/machinery/vending/wallmed1/dauntless
	name = "Medicae dispensary"
	desc = "A wall cabinet for first aid supplies."
	product_ads = null
	antag_slogans = null

/obj/machinery/vending/wallmed1/dauntless/basic
	products = list(
		/obj/item/stack/medical/bruise_pack,
		/obj/item/stack/medical/ointment,
		/obj/item/reagent_containers/pill/paracetamol
	)

/obj/machinery/vending/wallmed2/dauntless
	name = "Medicae dispensary"
	desc = "A wall cabinet for laboratory first aid supplies."
	product_ads = null
	antag_slogans = null

/obj/machinery/vending/medical/torch/dauntless
	name = "Medicae stores"
	desc = "A dispensary for medicines and clinical supplies."
	product_ads = null
	antag_slogans = null

/obj/machinery/vending/medical/torch/dauntless/build_inventory(populate_parts)
	..()
	for(var/datum/stored_items/vending_products/product in product_records)
		switch(product.item_path)
			if(/obj/item/reagent_containers/glass/bottle/antitoxin)
				product.item_name = "Nexros (60u)"
			if(/obj/item/reagent_containers/glass/bottle/inaprovaline)
				product.item_name = "Vitae Stim (60u)"
			if(/obj/item/reagent_containers/glass/bottle/stoxin)
				product.item_name = "Soporific (60u)"

/obj/structure/closet/shipping_wall/research_protection
	name = "biohazard cabinet"
	desc = "A wall cabinet for protective clothing."

/obj/structure/closet/shipping_wall/research_protection/WillContain()
	return list(
		/obj/item/clothing/suit/armor/grim/bio_suit,
		/obj/item/clothing/head/bio_hood
	)
