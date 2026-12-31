//=======================================================================================

/datum/unit_test/cargo_crates_containment_test
	name = "CARGO: Supply crates containment"

/datum/unit_test/cargo_crates_containment_test/start_test()
	var/bad_tests = 0

	for(var/singleton/hierarchy/supply_pack/supply_pack in SSsupply.master_supply_list)
		if(!ispath(supply_pack.containertype, /obj/structure/closet))
			continue

		var/obj/structure/closet/C = new supply_pack.containertype(get_safe_turf())
		supply_pack.spawn_contents(C)

		var/contents_pre_open = C.contents.Copy()
		C.dump_contents()
		C.store_contents()
		var/list/no_longer_contained_atoms = contents_pre_open - C.contents
		var/list/previously_not_contained_atoms = C.contents - contents_pre_open

		if(length(no_longer_contained_atoms))
			bad_tests++
			log_bad("[supply_pack] - [log_info_line(C)] no longer contains the following atoms: [log_info_line(no_longer_contained_atoms)]")
		if(length(previously_not_contained_atoms))
			log_debug("[supply_pack] - [log_info_line(C)] now contains the following atoms: [log_info_line(previously_not_contained_atoms)]")
		qdel(C)
		QDEL_NULL_LIST(no_longer_contained_atoms)

	if(bad_tests)
		fail("[bad_tests] cargo supply pack\s with inconsistent pre/post-open contents found.")
	else
		pass("No  cargo supply packs with inconsistent pre/post-open contents found.")

	return 1

/datum/unit_test/cargo_sufficient_cost_test
	name = "CARGO: Supply packs shall have sufficient cost"

/datum/unit_test/cargo_sufficient_cost_test/start_test()
	var/fail = FALSE
	for(var/singleton/hierarchy/supply_pack/supply_pack in SSsupply.master_supply_list)
		var/sell_price = 0
		if(ispath(supply_pack.containertype, /obj/structure/closet/crate))
			var/obj/structure/closet/crate/crate = supply_pack.containertype
			sell_price += initial(crate.points_per_crate)
		sell_price += SSsupply.points_per_slip
		if(supply_pack.cost <= sell_price)
			log_bad("[supply_pack.name] ([supply_pack.type]) costs [supply_pack.cost], but can be sold for [sell_price].")
			fail = TRUE
	if(fail)
		fail("A supply pack did not have sufficient cost.")
	else
		pass("All supply packs cost sufficiently.")
	return 1

/datum/preferences/test_bequest
	var/record = 1
	var/write_failed = FALSE

/datum/preferences/test_bequest/load_pref_record(record_key)
	return new /datum/pref_record_reader/json_list(list("__VERSION" = 3, "multiplier" = record))

/datum/preferences/test_bequest/save_inheritance(multiplier)
	if(write_failed)
		return FALSE
	record = multiplier
	return TRUE

/datum/unit_test/merchant_accounts
	name = "ECONOMY: Accounts, bequests and merchant orders"

/datum/unit_test/merchant_accounts/start_test()
	var/list/errors = list()
	check_balances(errors)
	check_thrones(errors, get_safe_turf())
	check_orders(errors, get_safe_turf())
	check_stock(errors)
	check_contracts(errors, get_safe_turf())
	check_resale(errors, get_safe_turf())
	check_trade_goods(errors, get_safe_turf())
	check_firearms(errors, get_safe_turf())
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Payments and delivery verified.")
	return TRUE

/datum/unit_test/merchant_accounts/proc/check_thrones(list/errors, turf/site)
	var/datum/scrip_balance/value = throne_input("175.32")
	if(value?.whole != 1753 || value.cents != 20 || value.thrones() != "175.32" || throne_text(0, 1) != "0.001" || throne_input("1.0001") || throne_input("-1"))
		errors += "Throne conversion or precision"
	var/list/before = site.contents.Copy()
	var/datum/money_account/account = new
	var/obj/machinery/creditorium/atm = new(site)
	var/obj/machinery/creditorium/mechanicus/other = new(site)
	var/mob/living/carbon/human/customer = new(site, SPECIES_HUMAN)
	atm.start_session(customer, account)
	if(atm.dispense(10, TRUE, customer) || atm.throne_stock != 500)
		errors += "failed debit consumed a coin"
	account.deposit(12000, "Test", "Test")
	if(atm.dispense(1, TRUE, customer) || atm.dispense(6001, FALSE, customer) || atm.dispense(5010, TRUE, customer))
		errors += "fractional coin or excess stock"
	if(!atm.dispense(6000, FALSE, customer) || atm.dispense(1, FALSE, customer) || !atm.dispense(5000, TRUE, customer) || atm.dispense(10, TRUE, customer))
		errors += "cash limits"
	if(account.money != 1000 || atm.scrip_stock || atm.throne_stock || other.scrip_stock != 6000 || other.throne_stock != 500)
		errors += "independent reserves or balance [account.money]"
	var/paid_notes = 0
	var/paid_coins = 0
	for(var/obj/item/spacecash/bundle/B in ((site.contents - before) + customer.contents))
		if(B.is_throne)
			paid_coins += B.worth
		else
			paid_notes += B.worth
		qdel(B)
	if(paid_notes != 6000 || paid_coins != 5000)
		errors += "dispensed [paid_notes] Scrip and [paid_coins] Scrip in coins"
	qdel(atm)
	qdel(other)
	qdel(customer)
	qdel(account)
	var/obj/machinery/merchant_pad/pad = new(site)
	var/list/original = pad.get_targets()
	pad.change_credit(1000)
	if(pad.thrones_due || !pad.change_credit(-1000))
		errors += "Scrip deposit minted coins"
	pad.change_credit(50, 5)
	if(pad.thrones_due != 5 || !pad.change_credit(-41) || pad.thrones_due)
		errors += "coin deposit or payment"
	pad.change_credit(-9)
	pad.credit_sale(123.45)
	pad.cash_out()
	var/obj/item/spacecash/bundle/thrones/coins
	var/notes = 0
	for(var/obj/item/spacecash/bundle/B in (pad.get_targets() - original))
		if(B.is_throne)
			coins = B
		else
			notes += B.worth
	if(coins?.worth != 20 || notes != 103.45 || pad.till.total())
		errors += "merchant payout [coins?.worth] coins in Scrip and [notes] notes"
	if(coins)
		coins.take_payment(7.25, site)
		if(coins.worth != 10 || !coins.valid_payment())
			errors += "whole coins after purchase"
	var/datum/scrip_balance/remainder = new
	for(var/obj/item/spacecash/bundle/B in (pad.get_targets() - original))
		remainder.change(B.worth)
		qdel(B)
	if(remainder.display() != "116.20")
		errors += "change after purchase [remainder.display()]"
	qdel(pad)

/datum/unit_test/merchant_accounts/proc/check_balances(list/errors)
	var/datum/money_account/A = new
	var/datum/money_account/B = new
	A.deposit(1500000, "Opening", "Test")
	if(get_account(0) || A.transfer(B, -20) || A.transfer(A, 1) || A.transfer(B, 0) || B.withdraw(-1))
		errors += "invalid transfer accepted"
	for(var/i in 1 to 100)
		A.transfer(B, 0.01, "Cent")
	if(A.money != 1499999 || B.money != 1 || length(A.history_page(0)) != 20 || length(A.history_page(5)) != 1)
		errors += "cent precision or account history"
	B.suspended = TRUE
	if(A.transfer(B, 5) || B.transfer(A, 1))
		errors += "suspended account"
	B.suspended = FALSE
	var/datum/transaction/payment = new(A, B, 0.25, "Test")
	if(!payment.perform() || payment.perform() || A.balance.cents != 75 || !B.transfer_all(A, "Sweep") || A.money != 1500000 || B.money)
		errors += "duplicate or incomplete transfer"
	if(!A.transfer_amount(B, scrip_input("1499999.99"), "Large transfer") || A.balance.cents != 1 || B.balance.cents != 99 || A.balance.display() != "0.01" || B.balance.display() != "1499999.99" || !B.transfer_all(A, "Return") || A.money != 1500000)
		errors += "large decimal transfer"
	if(scrip_input("-5") || scrip_input("1.234") || scrip_input("1e9"))
		errors += "invalid amount"
	for(var/rank in 1 to 3)
		var/datum/preferences/test_bequest/P = new
		P.client_ckey = "economytest"
		P.record = rank
		if(P.claim_inheritance(FALSE) != rank || P.claim_inheritance(FALSE) || P.record != 1)
			errors += "inheritance claim [rank]"
		P.inheritance_account = A
		P.inheritance_target = A.money
		P.write_failed = TRUE
		P.settle_inheritance()
		P.write_failed = FALSE
		A.withdraw(1, "After settlement", "Test")
		if(!P.settle_inheritance() || P.record != (rank == 3 ? 1 : rank + 1))
			errors += "inheritance recovery [rank]"
		qdel(P)
	var/datum/preferences/test_bequest/excluded = new
	excluded.client_ckey = "economytest"
	excluded.record = 2
	if(excluded.claim_inheritance(TRUE) || excluded.record != 1)
		errors += "excluded inheritance"
	qdel(excluded)
	qdel(A)
	qdel(B)

/datum/unit_test/merchant_accounts/proc/check_contracts(list/errors, turf/site)
	var/datum/trader/ship/armourer/T = new
	var/obj/machinery/merchant_pad/first = new(site)
	var/obj/machinery/merchant_pad/second = new(site)
	var/path = /obj/item/clothing/accessory/armor_plate/flak
	T.price_rng = 0
	T.stock_remaining[path] = 1
	var/datum/merchant_contract/C = new
	var/datum/merchant_contract/other = new
	if(C.reserve(T, first, path, SKILL_UNSKILLED, 150, "test") || T.stock_remaining[path] != 1)
		errors += "Unfunded deposit"
	first.till.change(100)
	if(!C.reserve(T, first, path, SKILL_UNSKILLED, 150, "test") || first.till.total() != 77.5 || T.stock_remaining[path] || C.balance != 127.5)
		errors += "Deposit [C.deposit], balance [C.balance], remaining [T.stock_remaining[path]]"
	if(other.reserve(T, first, path, SKILL_UNSKILLED, 150, "test") || T.valid_order(1, T.trading_items.Find(path)))
		errors += "Reserved item still available"
	qdel(T)
	if(C.authorize("wrong"))
		errors += "Incorrect password accepted"
	C.next_attempt = 0
	var/datum/merchant_order/O = new(null, second, 0, path)
	O.price = C.price
	O.cash_due = C.price
	second.pending = O
	if(!O.prepare() || C.complete(O, "test"))
		errors += "Unfunded collection"
	else
		var/obj/item/delivery = O.staged[1]
		second.till.change(150)
		if(!C.complete(O, "test") || second.till.total() != 22.5 || delivery.loc != site || delivery.vendor_value != 90 || C.authorize("test"))
			errors += "Cross-pad collection after departure"
		qdel(delivery)
	second.pending = null
	O.discard()
	if(C.id)
		GLOB.merchant_contracts -= C.id
	first.till.change(-first.till.total())
	second.till.change(-second.till.total())
	qdel(first)
	qdel(second)

/datum/unit_test/merchant_accounts/proc/check_stock(list/errors)
	var/datum/trader/trading_beacon/manufacturing/factory = new
	var/girders = factory.stock_remaining[/obj/structure/girder]
	if(!length(factory.trading_items) || girders < 9 || girders > 11)
		errors += "Manufacturing Beacon stock [length(factory.trading_items)], girders [girders]"
	for(var/product in factory.possible_trading_items)
		if(ispath(product, /obj/structure/sign/memorial))
			errors += "Manufacturing Beacon listed [product]"
	qdel(factory)
	var/datum/trader/trading_beacon/mine/mine = new
	var/iron = mine.stock_remaining[/obj/item/ore/iron]
	var/diamond = mine.stock_remaining[/obj/item/ore/diamond]
	if(iron < 39 || iron > 41 || diamond < 5 || diamond > 7)
		errors += "Mining Beacon iron [iron], diamond [diamond]"
	if(mine.stock_remaining[/obj/machinery/field_refiner] != 1 || mine.stock_remaining[/obj/machinery/mining/drill] != 1)
		errors += "Mining Beacon drill or refiner stock"
	qdel(mine)
	var/datum/trader/mining/bulk = new
	var/refiner_price = merchant_retail_price(/obj/machinery/field_refiner)
	if(bulk.stock_remaining[/obj/machinery/field_refiner] != 1 || !refiner_price || refiner_price >= merchant_retail_price(/obj/machinery/mining/drill))
		errors += "Mining trader refiner stock or price [refiner_price]"
	var/steel = bulk.stock_remaining[/obj/item/stack/material/steel/fifty]
	if(steel < 5 || steel > 7 || bulk.stock_remaining[/obj/machinery/mining/drill] != 1)
		errors += "Mining trader steel bundles [steel] or drill stock"
	qdel(bulk)
	var/datum/trader/ship/ammoshop3/supply = new
	var/mags = supply.stock_remaining[/obj/item/ammo_magazine/autogun]
	var/special = supply.stock_remaining[/obj/item/ammo_magazine/autogun/kp]
	if(mags < 9 || mags > 11 || special < 2 || special > 4 || supply.stock_remaining[/obj/item/mortar_launcher] != 1)
		errors += "Militarum magazines [mags], special [special] or mortar stock"
	var/list/before = supply.stock_remaining.Copy()
	for(var/i in 1 to 40)
		supply.tick()
	for(var/product in before)
		if(before[product] != supply.stock_remaining[product])
			errors += "Rerolled stock for [product]"
	qdel(supply)
	var/datum/trader/ship/fence/F = new
	if(F.stock_remaining[/obj/item/clothing/suit/armor/renegadepowerarmour] != 1)
		errors += "Contraband power armour stock"
	qdel(F)
	var/datum/trader/ship/electronics/E = new
	for(var/product in list(/obj/item/cell/standard, /obj/item/cell/high, /obj/item/cell/crap))
		var/count = E.stock_remaining[product]
		if(count < 2 || count > 4 || !(product in E.possible_trading_items))
			errors += "Battery stock [product] [count]"
	qdel(E)
	var/datum/trader/ship/augment_broker/B = new
	for(var/i in 1 to 40)
		var/list/unique = list()
		unique |= B.trading_items
		unique |= B.reserve_stock
		if(length(B.trading_items) != 16 || length(unique) != length(B.possible_trading_items))
			errors += "Broker stock [length(B.trading_items)] of [length(unique)]"
			break
		B.tick()
	qdel(B)

/datum/unit_test/merchant_accounts/proc/check_orders(list/errors, turf/site)
	var/obj/machinery/merchant_pad/P = new(site)
	var/datum/trader/ship/armourer/T = new
	T.price_rng = 0
	T.specialist_rate = 0.5
	var/path = /obj/item/clothing/accessory/armor_plate/flak
	T.trading_items = list(path)
	T.stock_remaining[path] = 3
	if(!T.valid_order(3, 1) || T.valid_order(4, 1))
		errors += "Stock limits"
	var/obj/item/spacecash/bundle/cash = new(P)
	cash.worth = 500
	var/obj/item/clothing/accessory/armor_plate/flak/plate = new(P)
	var/obj/item/storage/toolbox/box = new(P)
	plate.forceMove(box)
	if(T.get_buy_price(box, SKILL_UNSKILLED) < T.get_buy_price(plate, SKILL_UNSKILLED))
		errors += "lost toolbox contents"
	plate.forceMove(P)
	var/offer = T.get_buy_price(plate, SKILL_UNSKILLED)
	plate.armor_wear = plate.armor_durability()
	if(T.get_buy_price(plate, SKILL_UNSKILLED) >= offer)
		errors += "armor wear"
	var/obj/item/ammo_magazine/pistol/M = new(P)
	offer = T.get_buy_price(M, SKILL_UNSKILLED)
	var/list/rounds = M.stored_ammo
	M.stored_ammo = list()
	if(T.get_buy_price(M, SKILL_UNSKILLED) >= offer)
		errors += "empty magazine"
	M.stored_ammo = rounds
	var/obj/item/cell/device/high/laspack/cell = new(P)
	cell.charge = cell.maxcharge
	offer = T.get_buy_price(cell, SKILL_UNSKILLED)
	cell.charge = 0
	if(T.get_buy_price(cell, SKILL_UNSKILLED) >= offer)
		errors += "empty cell"
	var/mob/living/carbon/human/actor = new(site, SPECIES_HUMAN)
	var/obj/machinery/computer/modular/preset/merchant/console = new(site)
	var/datum/nanoui/merchant/panel = new(actor, console, "main", "merchant.tmpl")
	if(!panel.same_operator(actor))
		errors += "initial operator"
	actor.mind = new("merchanttest")
	actor.mind.current = actor
	if(panel.same_operator(actor) || !T.protected_cargo(actor))
		errors += "changed operator"
	panel.close()
	qdel(actor)
	qdel(console)
	var/datum/merchant_order/O = new(T, P, SKILL_UNSKILLED, path, 1, TRUE)
	cash.forceMove(site)
	plate.forceMove(site)
	var/problem = O.quote()
	if(O.price != 150)
		errors += "flak price [O.price]"
	var/signature = O.signature()
	var/before = T.funds.total()
	if(problem || !O.prepare())
		errors += "cash quote [problem]"
	else
		cash.worth = 499
		if(O.commit(signature) || T.funds.total() != before)
			errors += "stale offer"
		cash.worth = 500
		var/obj/item/delivery = O.staged[1]
		if(delivery.vendor_value != 90)
			errors += "delivery limit [delivery.vendor_value]"
		if(!O.commit(signature) || O.commit(signature) || cash.worth != 500 - O.price || QDELETED(plate) || T.funds.total() != before + O.price)
			errors += "cash change or repeated delivery"
		qdel(delivery)
	O.discard()
	if(T.stock_remaining[path] != 2)
		errors += "Barter stock [T.stock_remaining[path]]"
	P.till.change(1000)
	var/datum/merchant_order/bulk = new(T, P, SKILL_UNSKILLED, path, 2)
	if(bulk.quote() || !bulk.prepare())
		errors += "bulk staging"
	else
		signature = bulk.signature()
		qdel(bulk.staged[1])
		if(bulk.commit(signature) || P.till.total() != 1000)
			errors += "partial delivery charge"
	bulk.discard()
	if(T.stock_remaining[path] != 2)
		errors += "Cancelled order changed stock"
	var/datum/merchant_order/last = new(T, P, SKILL_UNSKILLED, path, 2)
	if(last.quote() || !last.prepare())
		errors += "Last pair unavailable"
	else
		signature = last.signature()
		T.stock_remaining[path] = 1
		if(last.commit(signature) || T.stock_remaining[path] != 1 || P.till.total() != 1000)
			errors += "Oversold reserved goods"
	last.discard()
	P.till.change(-1000)
	cash.forceMove(P)
	var/datum/merchant_order/sale = new(T, P, SKILL_UNSKILLED)
	var/old_funds = T.funds.total()
	var/sale_issue = sale.quote()
	if(sale_issue || length(sale.lot) != 1 || sale.lot[1] != plate || !sale.offer_total || T.funds.total() != old_funds || QDELETED(plate))
		errors += "appraisal [sale_issue]"
	else
		var/quote = sale.offer_total
		if(!sale.commit(sale.signature()) || P.till.total() != quote || T.funds.total() != old_funds - quote || !QDELETED(plate))
			errors += "settling sale"
		P.change_credit(-quote)
	var/obj/item/storage/box/finishing_kit/kit = new(P)
	var/full = T.get_buy_price(kit, SKILL_UNSKILLED)
	for(var/obj/item/content in kit)
		content.forceMove(P)
	if(T.get_buy_price(kit, SKILL_UNSKILLED) >= full)
		errors += "kit contents"
	var/duration = T.duration_of_stay
	var/datum/trade_response/bribe = T.bribe_to_stay_longer(500)
	if(!bribe.success || (T.duration_of_stay - duration) * SSmisc.wait != 5 MINUTES)
		errors += "extension duration"
	var/obj/machinery/lapvend/vendor = new(site)
	for(var/device_type in 1 to 2)
		vendor.devtype = device_type
		var/cost = vendor.fabricate_and_recalc_price(TRUE)
		var/obj/item/modular_computer/device = vendor.fabricated_laptop || vendor.fabricated_tablet
		device.anchored = FALSE
		var/device_offer = T.get_buy_price(device, SKILL_MASTER)
		if(device_offer <= 0 || device_offer > cost * 0.6)
			errors += "computer resale [device_type] ([device_offer])"
		vendor.reset_order()
	qdel(vendor)
	var/catalogue = length(T.possible_trading_items)
	for(var/i in 1 to 40)
		T.tick()
	if(length(T.possible_trading_items) != catalogue || length(T.trading_items) > T.stock_slots)
		errors += "catalogue erosion"
	qdel(cash)
	if(!QDELETED(plate))
		qdel(plate)
	qdel(T)
	qdel(P)

/datum/unit_test/merchant_accounts/proc/check_trade_goods(list/errors, turf/site)
	var/obj/machinery/merchant_pad/pad = new(site)
	var/datum/trader/ship/rare_materials/T = new
	var/obj/item/storage/box/outer = new(site)
	var/obj/item/storage/box/inner = new(outer)
	var/obj/item/stack/material/steel/steel = new(inner, 50)
	var/scrap = T.get_buy_price(steel, SKILL_UNSKILLED)
	if(scrap != 2 || T.get_buy_price(outer, SKILL_UNSKILLED) != scrap)
		errors += "packed steel [scrap]"
	var/datum/merchant_order/sale = new(T, pad, SKILL_UNSKILLED)
	if(sale.quote() || sale.offer_total != scrap)
		errors += "boxed sale [sale.offer_total]"
	var/signature = sale.signature()
	var/obj/item/paper/paper = new(inner)
	if(sale.commit(signature) || !sale.quote() || pad.till.total() || QDELETED(outer))
		errors += "mixed cargo accepted"
	paper.forceMove(pad)
	if(sale.quote() || sale.offer_total != scrap)
		errors += "cleaned cargo refused"
	sale.discard()
	steel.forceMove(pad)
	if(T.get_buy_price(outer))
		errors += "empty packaging"
	for(var/path in list(/obj/item/grenade/chem_grenade, /obj/item/frame/light, /obj/item/stack/tile/floor, /obj/item/wrench, /obj/item/pen, /obj/item/clothing/ring/material, /obj/item/gun/projectile/flare, /obj/item/stock_parts/circuitboard/broken))
		var/obj/item/junk = new path(pad)
		if(T.get_buy_price(junk))
			errors += "bought [path]"
	var/obj/item/ammo_casing/pistol/C = new(pad)
	if(!T.get_buy_price(C))
		errors += "live round refused"
	qdel(C.expend())
	if(T.get_buy_price(C))
		errors += "spent casing"
	var/datum/trader/ship/vox/V = new
	var/obj/item/stock_parts/keyboard/keyboard = new(pad)
	if(T.get_buy_price(keyboard) || V.get_buy_price(keyboard))
		errors += "fabricated keyboard"
	var/obj/item/stack/material/diamond/D = new(pad, 1)
	var/obj/item/stack/material/rods/R = new(pad, 2, MATERIAL_DIAMOND)
	if(!T.get_buy_price(D) || T.get_buy_price(D) != T.get_buy_price(R) || V.get_buy_price(D) != V.get_buy_price(R))
		errors += "rod value [T.get_buy_price(R)] for sheet [T.get_buy_price(D)]"
	qdel(V)
	qdel(T)
	qdel(outer)
	qdel(pad)

/datum/unit_test/merchant_accounts/proc/check_firearms(list/errors, turf/site)
	var/datum/trader/ship/egunshop/E = new
	E.specialist_rate = 0.5
	var/obj/item/gun/energy/lasgun/kantrael/L = new(site)
	var/obj/item/cell/pack = L.power_supply
	pack.charge = pack.maxcharge
	var/full = E.get_buy_price(L, SKILL_UNSKILLED)
	pack.charge = 0
	var/drained = E.get_buy_price(L, SKILL_UNSKILLED)
	pack.forceMove(site)
	L.power_supply = null
	var/stripped = E.get_buy_price(L, SKILL_UNSKILLED)
	if(full != 495 || drained >= full || stripped >= drained || stripped <= 0)
		errors += "lasgun [full], drained [drained], stripped [stripped]"
	qdel(pack)
	qdel(L)
	qdel(E)
	var/datum/trader/ship/gunshop/G = new
	G.specialist_rate = 0.5
	var/obj/item/gun/projectile/pistol/stub/gun = new(site)
	var/obj/item/ammo_magazine/mag = gun.ammo_magazine
	full = G.get_buy_price(gun, SKILL_UNSKILLED)
	mag.stored_ammo.Cut()
	drained = G.get_buy_price(gun, SKILL_UNSKILLED)
	mag.forceMove(site)
	gun.ammo_magazine = null
	stripped = G.get_buy_price(gun, SKILL_UNSKILLED)
	if(full != 175 || drained >= full || stripped >= drained || stripped <= 0)
		errors += "stub pistol [full], empty [drained], stripped [stripped]"
	qdel(mag)
	qdel(gun)
	qdel(G)

/datum/unit_test/merchant_accounts/proc/check_resale(list/errors, turf/site)
	var/datum/trader/ship/ammoshop3/T = new
	T.price_rng = 0
	T.specialist_rate = 0.6
	var/list/shelf = list(
		/obj/item/gun/energy/lasgun/kantrael = 990,
		/obj/item/ammo_magazine/autogun = 225,
		/obj/item/ammo_magazine/bolt_belt = 1800,
		/obj/item/pod_chip/bolter = 8500
	)
	T.trading_items = shelf.Copy()
	for(var/path in shelf)
		var/index = shelf.Find(path)
		if(T.get_item_value(index, SKILL_UNSKILLED) != shelf[path] || T.get_item_value(index, SKILL_EXPERIENCED) != scrip_round(shelf[path] * 0.94))
			errors += "[path] quote [T.get_item_value(index, SKILL_UNSKILLED)]"
	var/obj/item/ammo_magazine/autogun/M = new(site)
	var/salvage = T.get_buy_price(M, SKILL_MASTER)
	M.mark_vendor_parts(100)
	var/loaded = T.get_buy_price(M, SKILL_MASTER)
	if(loaded > 60 || loaded <= 0 || salvage <= loaded)
		errors += "magazine [loaded], salvage [salvage]"
	var/unloaded = 0
	for(var/obj/item/ammo_casing/C in M.stored_ammo)
		C.forceMove(site)
		unloaded += T.get_buy_price(C, SKILL_MASTER)
		qdel(C)
	M.stored_ammo.Cut()
	unloaded += T.get_buy_price(M, SKILL_MASTER)
	if(unloaded > 60)
		errors += "stripped magazine [unloaded]"
	qdel(M)
	var/obj/item/storage/box/B = new(site)
	var/obj/item/clothing/glasses/meson/G = new(B)
	G.mark_vendor_parts(10)
	var/packed_offer = T.get_buy_price(B, SKILL_MASTER)
	G.forceMove(site)
	if(T.get_buy_price(G, SKILL_MASTER) > 6 || packed_offer > T.get_buy_price(B, SKILL_MASTER) + 6)
		errors += "vend limit in storage [packed_offer]"
	var/datum/trader/ship/vox/V = new
	var/obj/item/stack/material/gold/S = new(site, 10)
	if(!V.wants_goods(S) || V.wants_goods(G))
		errors += "Vox barter categories"
	S.mark_vendor_parts(50)
	var/obj/item/stack/material/gold/piece = S.split(4)
	if(!piece || piece.vendor_value != 12 || S.vendor_value != 18)
		errors += "split allowances [piece?.vendor_value], [S.vendor_value]"
	else
		piece.transfer_to(S)
		if(S.vendor_units != 10 || S.vendor_value != 30 || T.get_buy_price(S, SKILL_MASTER) > 30)
			errors += "merged allowance [S.vendor_value]"
		var/obj/item/stack/material/gold/salvage_stack = new(site, 2)
		var/unmarked = T.get_buy_price(salvage_stack, SKILL_MASTER)
		S.transfer_to(salvage_stack, 4)
		var/mixed = T.get_buy_price(salvage_stack, SKILL_MASTER)
		if(salvage_stack.vendor_units != 4 || round(mixed * 100, 1) > round(unmarked * 100, 1) + 1200)
			errors += "mixed stack resale [mixed] for [salvage_stack.vendor_units] bought units plus [unmarked] salvage"
		salvage_stack.use(4)
		if(salvage_stack.vendor_units || T.get_buy_price(salvage_stack, SKILL_MASTER) != unmarked)
			errors += "salvaged units lost their value"
		qdel(salvage_stack)
	if(!QDELETED(piece))
		qdel(piece)
	qdel(S)
	qdel(G)
	qdel(B)
	qdel(V)
	qdel(T)
