/datum/trader
	var/opening_funds = 1500
	var/datum/scrip_balance/funds = new
	var/specialist_rate
	var/unrelated_rate
	var/specialty = "goods from my catalogue"
	var/list/preferred_goods

/datum/trader/ship/armourer
	opening_funds = 2800
	specialty = "armour, helmets, guards and inserts"
	preferred_goods = list(/obj/item/clothing/suit/armor, /obj/item/clothing/head/helmet, /obj/item/clothing/accessory/armor_plate, /obj/item/clothing/accessory/arm_guards, /obj/item/clothing/accessory/leg_guards)

/datum/trader/ship/augment_broker
	opening_funds = 3800
	specialty = "augmetics and implants"
	preferred_goods = list(/obj/item/organ/internal/augment, /obj/item/implant)

/datum/trader/ship/medicae
	opening_funds = 2000
	specialty = "medical supplies, scanners and injectors"
	preferred_goods = list(/obj/item/stack/medical, /obj/item/storage/firstaid, /obj/item/device/scanner/health, /obj/item/reagent_containers/hypospray)

/datum/trader/ship/dark_wanderer
	opening_funds = 3000
	specialty = "relics and expedition finds"
	preferred_goods = list(/obj/item/exploration_loot, /obj/item/rnd)

/datum/trader/ship/rare_materials
	opening_funds = 3500
	specialty = "refined minerals and ore"
	preferred_goods = list(/obj/item/stack/material, /obj/item/ore)

/datum/trader/ship/relic_broker
	opening_funds = 4000
	specialty = "archeotech, recovered research parts and expedition finds"
	preferred_goods = list(/obj/item/rnd, /obj/item/exploration_loot, /obj/item/cell/archeotech, /obj/item/stack/material/blackstone)

/datum/trader/ship/fence
	opening_funds = 2500
	specialty = "disguises, contraband and illicit electronics"
	preferred_goods = list(/obj/item/card/emag, /obj/item/device/chameleon, /obj/item/clothing/mask/chameleon, /obj/item/device/uplink)

/datum/trader/mining
	opening_funds = 3000
	specialty = "raw ore, survey disks and refined minerals"
	preferred_goods = list(/obj/item/ore, /obj/item/disk/survey, /obj/item/stack/material)

/datum/trader/trading_beacon/mine
	opening_funds = 2200
	specialty = "ore and refined minerals"
	preferred_goods = list(/obj/item/ore, /obj/item/stack/material)

/datum/trader/trading_beacon/manufacturing
	opening_funds = 2000
	specialty = "machine parts, circuit boards and advanced materials"
	preferred_goods = list(/obj/item/stock_parts, /obj/item/circuitboard, /obj/item/stack/material)

/datum/trader/ship/electronics
	specialty = "electronic devices, components and circuit boards"
	preferred_goods = list(/obj/item/device, /obj/item/stock_parts, /obj/item/circuitboard)

/datum/trader/ship/robots
	opening_funds = 2200
	specialty = "robot parts, cells and machine components"
	preferred_goods = list(/obj/item/robot_parts, /obj/item/cell, /obj/item/stock_parts)

/datum/trader/ship/clothingshop
	opening_funds = 900
	specialty = "uniforms, shoes, hats and accessories"
	preferred_goods = list(/obj/item/clothing/under, /obj/item/clothing/shoes, /obj/item/clothing/head, /obj/item/clothing/accessory)

/datum/trader/ship/clothingshop/outfitter
	specialty = "court dress, vestments and military outfitting"
	preferred_goods = list(/obj/item/clothing/mask, /obj/item/clothing/suit, /obj/item/clothing/accessory/war_cloak,
		/obj/item/clothing/head/inspector, /obj/item/clothing/under/inspector, /obj/item/clothing/gloves/inspector, /obj/item/clothing/shoes/inspector)

/datum/trader/ship/pet_shop
	opening_funds = 750
	specialty = "pet supplies and requested animals"

/datum/trader/xeno_shop
	opening_funds = 2400
	specialty = "requested specimens and expedition finds"
	preferred_goods = list(/obj/item/exploration_loot)

/datum/trader/ship/gunshop
	opening_funds = 2600
	specialty = "ballistic firearms"
	preferred_goods = list(/obj/item/gun/projectile)

/datum/trader/ship/gunshop2
	opening_funds = 2600
	specialty = "ballistic firearms"
	preferred_goods = list(/obj/item/gun/projectile)

/datum/trader/dogan
	opening_funds = 3000
	specialty = "firearms"
	preferred_goods = list(/obj/item/gun)

/datum/trader/ship/egunshop
	opening_funds = 2600
	specialty = "energy weapons and power cells"
	preferred_goods = list(/obj/item/gun/energy, /obj/item/cell)

/datum/trader/ship/ammoshop
	specialty = "ammunition and magazines"
	preferred_goods = list(/obj/item/ammo_magazine, /obj/item/ammo_casing)

/datum/trader/ship/ammoshop2
	specialty = "ammunition and magazines"
	preferred_goods = list(/obj/item/ammo_magazine, /obj/item/ammo_casing)

/datum/trader/ship/ammoshop3
	specialty = "ammunition and magazines"
	preferred_goods = list(/obj/item/ammo_magazine, /obj/item/ammo_casing)

/datum/trader/ship/laspacks
	specialty = "power cells"
	preferred_goods = list(/obj/item/cell)

/datum/trader/proc/adjust_price(price, buying)
	if(!opening_funds || !(trade_flags & TRADER_MONEY) || funds.whole >= opening_funds)
		return round(price, 0.01)
	// Cap the rounded adjustment in whole cents, even for scrap.
	var/cents = round(price * 100, 1)
	var/change = min(round(cents / 10), round(cents * 0.1 * (1 - funds.total() / opening_funds), 1))
	return round((buying ? cents - change : cents + change) / 100, 0.01)

/datum/trader/proc/receive_payment(amount)
	return funds.change(amount)

// Check the whole container before valuing or deleting anything on the pad.
/datum/trader/proc/protected_cargo(atom/movable/cargo)
	if(QDELETED(cargo) || !cargo.simulated || is_type_in_list(cargo, blacklisted_trade_items))
		return TRUE
	if(ismob(cargo))
		var/mob/M = cargo
		if(M.client || M.mind)
			return TRUE
	if(isobj(cargo))
		var/obj/O = cargo
		if(O.holographic || istype(O, /obj/item/spacecash) || istype(O, /obj/item/grab) || istype(O, /obj/item/stack/material/cyborg))
			return TRUE
	for(var/atom/movable/inside in cargo)
		if(ismob(inside) || protected_cargo(inside))
			return TRUE
	return FALSE

// Only count recognised merchandise. General item worth is also used for rituals.
/datum/trader/proc/accepts_salvage(obj/item/I, retail)
	// The standard fabricator patterns include cheap electronics and even a flare gun.
	var/static/list/basic_products
	if(!basic_products && SSfabrication.initialized)
		basic_products = list()
		var/obj/machinery/fabricator/general = /obj/machinery/fabricator
		for(var/datum/fabricator_recipe/R in SSfabrication.get_recipes(initial(general.fabricator_class)))
			if(R.path)
				basic_products[R.path] = TRUE
	var/static/list/refused = list(
		/obj/item/ore/slag, /obj/item/stock_parts/building_material, /obj/item/stock_parts/circuitboard/broken,
		/obj/item/cell/potato, /obj/item/stack/medical/splint/ghetto, /obj/item/stack/medical/resin,
		/obj/item/clothing/suit/armor/makeshift, /obj/item/gun/projectile/pirate, /obj/item/gun/projectile/revolver/capgun,
		/obj/item/gun/energy/lasertag, /obj/item/gun/energy/laser/xenofauna/broken
	)
	if(basic_products?[I.type] || is_type_in_list(I, refused))
		return FALSE
	if(istype(I, /obj/item/ammo_casing))
		var/obj/item/ammo_casing/C = I
		return C.BB && C.caliber != CALIBER_CAPS
	if(istype(I, /obj/item/ammo_magazine))
		var/obj/item/ammo_magazine/M = I
		return M.caliber != CALIBER_CAPS
	if(!(trade_flags & TRADER_MONEY))
		return wants_goods(I)
	if(istype(I, /obj/item/reagent_containers))
		if(!I.reagents?.total_volume)
			return FALSE
		return istype(I, /obj/item/reagent_containers/hypospray) || istype(I, /obj/item/reagent_containers/pill/antidexafen) || istype(I, /obj/item/reagent_containers/pill/paracetamol)
	if(retail)
		return TRUE
	var/static/list/salvage = list(
		/obj/item/exploration_loot, /obj/item/rnd, /obj/item/disk/survey, /obj/item/pod_chip,
		/obj/item/ore, /obj/item/cell, /obj/item/stock_parts, /obj/item/circuitboard,
		/obj/item/organ/internal/augment, /obj/item/implant, /obj/item/stack/medical, /obj/item/device/scanner/health,
		/obj/item/device/autochisel, /obj/item/device/holyoils, /obj/item/modular_computer, /obj/item/robot_parts,
		/obj/item/clothing/suit/armor, /obj/item/clothing/head/helmet, /obj/item/clothing/accessory/war_cloak,
		/obj/item/gun/projectile, /obj/item/gun/energy, /obj/item/pickaxe/drill, /obj/item/pickaxe/diamonddrill
	)
	return is_type_in_list(I, salvage) || (I.type in wanted_items)

/datum/trader/proc/material_offer(obj/item/stack/material/S, bonus)
	if(!S.material || S.uses_charge)
		return 0
	var/units = S.get_amount() * S.matter_multiplier
	switch(S.material.name)
		if(MATERIAL_WASTE, MATERIAL_CARDBOARD)
			return 0
		if(MATERIAL_STEEL, MATERIAL_IRON)
			return S.limit_resale(0.04 * units * bonus)
		if(MATERIAL_ALUMINIUM, MATERIAL_GLASS, MATERIAL_PLASTIC, MATERIAL_WOOD, MATERIAL_CLOTH)
			return S.limit_resale(0.2 * units * bonus)
	return S.limit_resale(S.material.value * units * bonus * offer_rate(S))

/datum/trader/proc/magazine_offer(obj/item/ammo_magazine/mag, price)
	var/total = mag.limit_resale(price * 0.2)
	var/per_round = price * 0.8 / max(mag.max_ammo, 1)
	for(var/obj/item/ammo_casing/round_item in mag.stored_ammo)
		if(round_item.BB)
			total += round_item.limit_resale(per_round)
	return min(price, total)

/datum/trader/proc/cell_offer(obj/item/cell/pack, price)
	return pack.limit_resale(price * (0.5 + clamp(pack.percent(), 0, 100) / 200))

// Reserve a quarter of the offer for the fitted pack or ammunition.
/datum/trader/proc/firearm_offer(obj/item/gun/G, price)
	var/body = G.limit_resale(price * 0.75)
	var/load_price = price * 0.25
	if(istype(G, /obj/item/gun/energy))
		var/obj/item/gun/energy/E = G
		var/obj/item/cell/pack = E.power_supply
		if(!pack || pack.loc != G)
			return body
		return body + cell_offer(pack, load_price)
	if(istype(G, /obj/item/gun/projectile))
		var/obj/item/gun/projectile/P = G
		if(P.load_method & MAGAZINE)
			if(!P.ammo_magazine || P.ammo_magazine.loc != G)
				return body
			return body + magazine_offer(P.ammo_magazine, load_price)
		if(P.max_shells > 0)
			var/loaded_value = 0
			for(var/obj/item/ammo_casing/C in P.loaded)
				if(C.BB)
					loaded_value += C.limit_resale(load_price / P.max_shells)
			return body + min(load_price, loaded_value)
	return G.limit_resale(price)

/datum/trader/proc/offer_value(atom/movable/offer, bonus = 1)
	if(offer.anchored)
		return 0
	if(ismob(offer))
		var/mob/M = offer
		if(M.client || M.mind || !istype(M, /mob/living/simple_animal) || !(is_type_in_list(offer, wanted_items) || (offer.type in possible_wanted_items)))
			return 0
	else if(!istype(offer, /obj/item))
		return 0

	if(istype(offer, /obj/item/stack/material))
		return material_offer(offer, bonus)
	if(istype(offer, /obj/item/storage))
		// Packaging adds nothing. Refuse the whole lot if anything inside is unsaleable.
		var/contents_value = 0
		for(var/obj/item/packed in offer)
			var/part = offer_value(packed, bonus)
			if(part <= 0)
				return 0
			contents_value += part
		return contents_value

	var/obj/item/item = offer
	var/retail = merchant_retail_price(offer.type)
	if(istype(item) && !accepts_salvage(item, retail))
		return 0

	var/packed_value = 0
	var/value
	if(istype(offer, /obj/item/modular_computer))
		value = abs(get_base_worth(item))
		for(var/obj/item/stock_parts/computer/component in offer)
			var/part = offer_value(component, bonus)
			if(part <= 0)
				return 0
			packed_value += part
	else if(istype(offer, /obj/item/clothing))
		var/obj/item/clothing/C = offer
		value = abs(get_base_worth(C)) * C.armor_effectiveness()
		for(var/obj/item/clothing/accessory/A in C.accessories)
			var/part = offer_value(A, bonus)
			if(part <= 0)
				return 0
			packed_value += part
	else if(istype(offer, /obj/item/gun))
		return firearm_offer(offer, (retail || get_value(offer)) * bonus * offer_rate(offer))
	else if(istype(offer, /obj/item/ammo_magazine))
		return magazine_offer(offer, (retail || get_value(offer)) * bonus * offer_rate(offer))
	else if(istype(offer, /obj/item/cell))
		return cell_offer(offer, (retail || get_value(offer)) * bonus * offer_rate(offer))
	else
		value = get_value(offer)
		if(istype(offer, /obj/item/reagent_containers/hypospray) && item.reagents?.maximum_volume)
			value = (retail || abs(get_base_worth(item))) * clamp(item.reagents.total_volume / item.reagents.maximum_volume, 0, 1)
	if(retail)
		value = min(value, retail)
	if(value <= 0)
		return 0
	var/payment = bonus * (value <= 5 ? 0.2 : value * offer_rate(offer))
	return packed_value + (istype(item) ? item.limit_resale(payment) : payment)

/datum/trader/proc/offer_rate(atom/movable/offer)
	if(!(trade_flags & TRADER_MONEY))
		return want_multiplier / margin
	if(is_type_in_list(offer, wanted_items) || (offer.type in possible_wanted_items) || (offer.type in trading_items) || (offer.type in possible_trading_items) || is_type_in_list(offer, preferred_goods))
		return specialist_rate
	return unrelated_rate

/datum/trader/proc/get_buy_price(atom/movable/offer, skill = SKILL_MAX)
	if(protected_cargo(offer))
		return 0
	return adjust_price(offer_value(offer, 1 + skill_discount(skill)), TRUE)

/obj/item
	var/vendor_value

// A purchase has one resale allowance, even after it is stripped for parts.
/obj/item/proc/mark_vendor_parts(price)
	allocate_resale(floor(price * 60))

/obj/item/proc/allocate_resale(cents)
	var/list/parts
	for(var/obj/item/part in src)
		LAZYADD(parts, part)
	var/count = length(parts)
	var/share = count ? floor(cents / (count + 1)) : cents
	if(count && istype(src, /obj/item/ammo_magazine))
		share = floor(cents * 0.8 / count)
	for(var/obj/item/part as anything in parts)
		part.allocate_resale(share)
	var/limit = (cents - count * share) / 100
	vendor_value = isnull(vendor_value) ? limit : min(vendor_value, limit)

/obj/item/proc/limit_resale(offer)
	return isnull(vendor_value) ? offer : min(offer, vendor_value)
