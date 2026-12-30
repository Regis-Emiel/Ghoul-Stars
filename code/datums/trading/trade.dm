#include "retail.dm"

/datum/trader
	var/name = "unsuspicious trader"                            //The name of the trader in question
	var/origin = "some place"                                   //The place that they are trading from
	var/list/possible_origins                                   //Possible names of the trader origin
	var/disposition = 0                                         //The current disposition of them to us.
	var/trade_flags = TRADER_MONEY                              //Flags
	var/name_language                                                //If this is set to a language name this will generate a name from the language
	var/icon/portrait                                           //The icon that shows up in the menu @TODO

	var/list/wanted_items = list()                              //What items they enjoy trading for. Structure is (type = known/unknown)
	var/list/possible_wanted_items                              //List of all possible wanted items. Structure is (type = mode)
	var/list/possible_trading_items                             //List of all possible trading items. Structure is (type = mode)
	var/fixed_catalogue = FALSE
	var/list/standing_stock // Carried in addition to rotating stock.
	var/list/stock_quantities // Product path to typical units per visit.
	var/default_quantity = 3
	var/list/stock_remaining = list()
	var/list/reserve_stock = list()
	var/stock_slots = 16
	var/list/trading_items = list()                             //What items they are currently trading away.
	var/list/blacklisted_trade_items = list(/mob/living/carbon/human)
	                                                            //Things they will automatically refuse

	var/list/speech = list()                                    //The list of all their replies and messages. Structure is (id = talk)
	/*SPEECH IDS:
	hail_generic		When merchants hail a person
	hail_[race]			Race specific hails
	hail_deny			When merchant denies a hail

	insult_good			When the player insults a merchant while they are on good disposition
	insult_bad			When a player insults a merchatn when they are not on good disposition
	complement_accept	When the merchant accepts a complement
	complement_deny		When the merchant refuses a complement

	how_much			When a merchant tells the player how much something is.
	trade_complete		When a trade is made

	what_want			What the person says when they are asked if they want something

	*/
	var/want_multiplier = 1.1                                     //How much wanted items are multiplied by when traded for
	var/margin = 1.5											//Multiplier to price when selling to player
	var/list/visit_prices = list()
	var/pricing = FALSE
	var/price_rng = 5                                          //Percentage max variance in sell prices.
	var/insult_drop = 5                                         //How far disposition drops on insult
	var/compliment_increase = 5                                 //How far compliments increase disposition
	var/refuse_comms = 0                                        //Whether they refuse further communication

	var/mob_transfer_message = "You are transported to ORIGIN." //What message gets sent to mobs that get sold.

/datum/trader/New()
	..()
	if(trade_flags & TRADER_MONEY)
		funds.change(opening_funds)
	specialist_rate = rand(50, 60) / 100
	unrelated_rate = rand(10, 20) / 100
	if(name_language)
		if(name_language == TRADER_DEFAULT_NAME)
			name = capitalize(pick(GLOB.first_names_female + GLOB.first_names_male)) + " " + capitalize(pick(GLOB.last_names))
		else
			var/datum/language/L = all_languages[name_language]
			if(L)
				name = L.get_random_name(pick(MALE,FEMALE))
	if(possible_origins && length(possible_origins))
		origin = pick(possible_origins)

	//Generate the
	if(possible_wanted_items)
		possible_wanted_items = generate_pool(possible_wanted_items)
	if(possible_trading_items)
		possible_trading_items = generate_pool(possible_trading_items)
		possible_trading_items -= merchant_exclusions()

	if(fixed_catalogue)
		trading_items = possible_trading_items.Copy()
	else
		for(var/product in possible_trading_items)
			if(valid_product(product) && !(product in standing_stock))
				reserve_stock |= product
		while(length(reserve_stock) && length(trading_items) < stock_slots)
			trading_items += pick_n_take(reserve_stock)
	if(possible_trading_items)
		stock_remaining |= possible_trading_items
	if(standing_stock)
		stock_remaining |= standing_stock
	for(var/product in stock_remaining)
		var/average = stock_quantities?[product]
		if(isnull(average))
			average = default_quantity
		stock_remaining[product] = average > 1 && prob(20) ? average + pick(-1, 1) : average
	for(var/i in 1 to 4)
		add_to_pool(wanted_items, possible_wanted_items, force = 1)
	if(standing_stock)
		trading_items |= standing_stock


/datum/trader/proc/generate_pool(list/pool)
	var/list/result = list()
	for (var/path in pool)
		var/status = pool[path]
		if (GET_FLAGS(status, TRADER_THIS_TYPE) && !is_abstract(path))
			result += path
		if (GET_FLAGS(status, TRADER_SUBTYPES_ONLY))
			result += subtypesof_real(path)
	for (var/path in result)
		var/status = pool[path]
		if (GET_FLAGS(status, TRADER_BLACKLIST))
			result -= path
		if (GET_FLAGS(status, TRADER_BLACKLIST_SUB))
			result -= subtypesof(path)
	return result


//If this hits 0 then they decide to up and leave.
/datum/trader/proc/tick()
	if(length(reserve_stock) && prob(25))
		var/index = rand(1, stock_slots)
		var/previous = trading_items[index]
		trading_items[index] = pick_n_take(reserve_stock)
		if(stock_remaining[previous] > 0)
			reserve_stock += previous
	add_to_pool(wanted_items, possible_wanted_items, 50)
	return 1

/datum/trader/proc/add_to_pool(list/pool, list/possible, base_chance = 100, force = 0)
	var/divisor = 1
	if(pool && length(pool))
		divisor = length(pool)
	if(force || prob(base_chance/divisor))
		var/new_item = get_possible_item(possible)
		if(new_item)
			pool |= new_item

/datum/trader/proc/get_possible_item(list/trading_pool)
	if(!trading_pool || !length(trading_pool))
		return
	var/picked = pick(trading_pool)
	return valid_product(picked) ? picked : null

/datum/trader/proc/valid_product(atom/A)
	return !(initial(A.name) in list("object", "item", "weapon", "structure", "machinery", "exosuit", "organ", "snack"))

/datum/trader/proc/get_response(key, default)
	if(speech && speech[key])
		. = speech[key]
	else
		. = default
	. = replacetext(., "MERCHANT", name)
	. = replacetext(., "ORIGIN", origin)
	. = replacetext(.,"CURRENCY_SINGULAR", GLOB.using_map.local_currency_name_singular)
	. = replacetext(.,"CURRENCY", GLOB.using_map.local_currency_name)

/proc/merchant_product_name(atom/movable/product)
	if(ispath(product, /obj/item/ammo_magazine))
		var/obj/item/ammo_magazine/mag = product
		if(!isnull(initial(mag.initial_ammo)) && initial(mag.initial_ammo) == 0)
			return "empty [initial(mag.name)]"
	return initial(product.name)

/datum/trader/proc/print_trading_items(num)
	num = clamp(num,1,length(trading_items))
	if(trading_items[num])
		var/atom/movable/M = trading_items[num]
		return "<b>[merchant_product_name(M)]</b>"

/datum/trader/proc/prepare_prices()
	if(pricing)
		return
	for(var/path in trading_items)
		if(isnull(visit_prices[path]))
			pricing = TRUE
			spawn(0)
				for(var/product in trading_items.Copy())
					if(QDELETED(src))
						return
					var/index = trading_items.Find(product)
					if(index && isnull(visit_prices[product]))
						get_item_value(index)
						sleep(world.tick_lag)
				pricing = FALSE
			break

/datum/trader/proc/skill_discount(skill)
	return 0.02 * (clamp(skill, SKILL_UNSKILLED, SKILL_MASTER) - SKILL_UNSKILLED)

/datum/trader/proc/get_item_value(trading_num, skill = SKILL_MAX)
	var/product = trading_items[trading_num]
	if(isnull(visit_prices[product]))
		var/retail = (trade_flags & TRADER_MONEY) ? merchant_retail_price(product) : null
		var/variation = rand(100 - price_rng, 100 + price_rng) / 100
		visit_prices[product] = isnull(retail) ? round(variation * get_value(product)) * margin : scrip_round(variation * retail)
	return adjust_price(visit_prices[product] * (1 - skill_discount(skill)), FALSE)

/datum/trader/proc/make_response(response_type, response_default, delta = 0, success = TRUE)
	. = new /datum/trade_response(get_response(response_type, response_default), delta, success)

/datum/trader/proc/valid_order(quantity, num)
	if(!isnum(quantity) || quantity < 1 || quantity > 30 || round(quantity) != quantity || !is_valid_index(num, trading_items))
		return FALSE
	var/remaining = stock_remaining[trading_items[num]]
	return quantity <= remaining

/datum/trader/proc/hail(mob/user)
	if(!can_hail())
		return make_response(TRADER_HAIL_DENY, "No, go away.", 0, FALSE)
	var/specific
	if(istype(user, /mob/living/carbon/human))
		var/mob/living/carbon/human/H = user
		if(H.species)
			specific = H.species.name
	else if(istype(user, /mob/living/silicon))
		specific = "silicon"
	if(!speech[TRADER_HAIL_START + specific])
		specific = "generic"
	var/datum/trade_response/tr = make_response(TRADER_HAIL_START + specific, "Greetings, MOB!", 0, TRUE)
	tr.text = replacetext(tr.text, "MOB", user.name)
	return tr

/datum/trader/proc/can_hail()
	if(!refuse_comms && prob(-disposition))
		refuse_comms = 1
	return !refuse_comms

/datum/trader/proc/insult()
	disposition -= rand(insult_drop, insult_drop * 2)
	if(prob(-disposition/10))
		refuse_comms = 1
	if(disposition > 50)
		return make_response(TRADER_INSULT_GOOD,"What? I thought we were cool!", 0, TRUE)
	else
		return make_response(TRADER_INSULT_BAD, "Right back at you asshole!", 0, FALSE)

/datum/trader/proc/compliment()
	if(prob(-disposition))
		return make_response(TRADER_COMPLEMENT_FAILURE, "Fuck you!", 0, FALSE)
	if(prob(100-disposition))
		disposition += rand(compliment_increase, compliment_increase * 2)
	return make_response(TRADER_COMPLEMENT_SUCCESS, "Thank you!", 0, TRUE)

/datum/trader/proc/wants_goods(atom/movable/offer)
	return (offer.type in wanted_items)

/datum/trader/proc/what_do_you_want()
	var/list/want_english = list()
	for(var/type in wanted_items)
		var/atom/a = type
		want_english += initial(a.name)
	if(trade_flags & TRADER_MONEY)
		var/message = "I pay best for [specialty]. I don't buy junk. Take it out before you offer me the lot."
		if(length(want_english))
			message += " I'm looking for [english_list(want_english)]."
		return new /datum/trade_response(message, 0, TRUE)
	var/datum/trade_response/tr = make_response(TRADER_WHAT_WANT, "Hm, I want", 0, TRUE)
	tr.text += " [english_list(want_english)]"
	return tr

/datum/trader/proc/bribe_to_stay_longer(amt)
	return make_response(TRADER_BRIBE_FAILURE, "How about no?", 0, FALSE)

GLOBAL_LIST_EMPTY(merchant_contracts)

/datum/merchant_contract
	var/id
	var/product
	var/label
	var/price
	var/deposit
	var/balance
	var/weakref/vendor
	var/salt
	var/pass_hash
	var/next_attempt = 0

/datum/merchant_contract/proc/reserve(datum/trader/T, obj/machinery/merchant_pad/P, path, skill, expected, password)
	if(id || QDELETED(T) || !(T.trade_flags & TRADER_MONEY) || QDELETED(P) || P.pending || !get_turf(P) || !length(trimtext(password)))
		return FALSE
	var/index = T.trading_items.Find(path)
	if(!T.valid_order(1, index) || !isfinite(expected) || expected <= 0 || scrip_round(T.get_item_value(index, skill)) != expected)
		return FALSE
	price = expected
	deposit = max(0.01, scrip_round(price * 0.15))
	balance = scrip_sum(price, -deposit)
	if(!T.funds.can_add(deposit) || !P.change_credit(-deposit))
		return FALSE
	T.receive_payment(deposit)
	T.stock_remaining[path]--
	product = path
	label = T.print_trading_items(index)
	vendor = weakref(T)
	var/static/serial = 0
	id = "C-[++serial]"
	salt = "[id]-[rand(1, 1000000000)]-[world.time]"
	pass_hash = sha1("[salt][password]")
	GLOB.merchant_contracts[id] = src
	return TRUE

/datum/merchant_contract/proc/authorize(password)
	if(!id || GLOB.merchant_contracts[id] != src || world.time < next_attempt || !length(password))
		return FALSE
	if(sha1("[salt][password]") != pass_hash)
		next_attempt = world.time + 3 SECONDS
		return FALSE
	return TRUE

/datum/merchant_contract/proc/complete(datum/merchant_order/O, password)
	if(!authorize(password) || O.completed || O.product != product || length(O.staged) != 1)
		return FALSE
	var/obj/machinery/merchant_pad/P = O.pad
	var/atom/movable/A = O.staged[1]
	if(QDELETED(P) || P.pending != O || QDELETED(A) || A.loc != P || !get_turf(P) || !P.change_credit(-balance))
		return FALSE
	GLOB.merchant_contracts -= id
	O.completed = TRUE
	var/datum/trader/T = vendor.resolve()
	if(T)
		T.receive_payment(balance)
	A.forceMove(get_turf(P))
	O.staged.Cut()
	playsound(P, 'sound/effects/teleport.ogg', 50, 1)
	return TRUE

// The pad stays locked while the order is prepared. Nothing changes hands until delivery.
/datum/merchant_order
	var/datum/trader/trader
	var/obj/machinery/merchant_pad/pad
	var/product
	var/quantity
	var/skill
	var/barter
	var/selling
	var/allow_remains
	var/price = 0
	var/cash_due
	var/offer_total
	var/list/lot
	var/list/details
	var/list/fingerprint
	var/list/staged = list()
	var/completed = FALSE

/datum/merchant_order/New(datum/trader/T, obj/machinery/merchant_pad/P, rank, item_type, count = 1, use_goods = FALSE, remains = FALSE)
	trader = T
	pad = P
	skill = rank
	product = item_type
	quantity = count
	barter = use_goods
	selling = isnull(product)
	allow_remains = remains

/datum/merchant_order/proc/record_item(atom/movable/A)
	fingerprint += "\ref[A]:\ref[A.loc]"
	for(var/atom/movable/inside in A)
		record_item(inside)

// Return a reason on failure. Rebuild the same quote after every yield.
/datum/merchant_order/proc/quote()
	if(completed || QDELETED(trader) || QDELETED(pad) || !get_turf(pad))
		return "Connection lost."
	lot = list()
	details = list()
	fingerprint = list()
	cash_due = 0
	offer_total = 0
	price = 0
	var/accepts_cash = trader.trade_flags & TRADER_MONEY
	if(!selling)
		var/index = trader.trading_items.Find(product)
		if(!trader.valid_order(quantity, index))
			return "That stock is no longer available."
		price = scrip_round(trader.get_item_value(index, skill) * quantity)
		if(!isfinite(price) || price <= 0)
			return "No valid price for this item."
		if(!barter)
			if(!accepts_cash || !pad.till.can_add(-price))
				return "Insufficient credit on the pad."
			cash_due = price
			if(!trader.funds.can_add(price))
				return "Trader cannot receive this payment."
			return
	else if(!accepts_cash)
		return "Barter only."

	var/list/targets = pad.get_targets()
	if(!length(targets))
		return "The pad is empty."
	if(barter && accepts_cash)
		for(var/obj/item/spacecash/bundle/B in targets)
			if(!B.valid_payment())
				return "Remove invalid currency."
			cash_due = min(price, scrip_sum(cash_due, B.worth))
			lot += B
			record_item(B)
			fingerprint += scrip_text(floor(B.worth), scrip_fraction(B.worth))
			if(cash_due >= price)
				break
		if(!trader.funds.can_add(cash_due))
			return "Trader cannot receive this payment."
		if(cash_due >= price)
			return

	for(var/atom/movable/A in targets)
		if(barter && istype(A, /obj/item/spacecash/bundle))
			continue
		var/value
		if(accepts_cash)
			value = trader.get_buy_price(A, skill)
		else if((trader.trade_flags & TRADER_GOODS) && trader.wants_goods(A) && !trader.protected_cargo(A))
			if(ishuman(A))
				var/mob/living/carbon/human/H = A
				if(!allow_remains || H.stat != DEAD)
					return "Living or protected cargo."
			if(istype(A, /obj/item))
				value = scrip_round(trader.offer_value(A, 1 + trader.skill_discount(skill)))
			else
				value = scrip_round(get_value(A) * trader.want_multiplier / trader.margin * (1 + trader.skill_discount(skill)))
		if(!isfinite(value) || value <= 0)
			return "Remove [html_encode(A.name)]. I cannot buy the entire item and its contents."
		lot += A
		record_item(A)
		fingerprint += value
		details += "[html_encode(A.name)] ([length(A.contents)] inside) - [value]"
		if(istype(A, /obj/item/storage))
			describe_contents(A)
		offer_total = scrip_sum(offer_total, value)
	if(selling)
		if(!trader.funds.can_add(-offer_total))
			return "I can pay [trader.funds.display()]. This [length(lot) == 1 ? "item" : "lot"] is worth [offer_total]. Buy goods to replenish my funds or offer a smaller lot."
		if(!pad.till.can_add(offer_total))
			return "Withdraw credit from the pad first."
	else if(offer_total <= (price - cash_due) * max(0.9, 0.9 - trader.disposition / 100))
		return "Insufficient goods. Cash [cash_due], goods [offer_total], asking [price]."

/datum/merchant_order/proc/describe_contents(obj/item/storage/box)
	for(var/obj/item/item in box)
		details += "  + [html_encode(item.name)]"
		if(istype(item, /obj/item/storage))
			describe_contents(item)

/datum/merchant_order/proc/signature()
	return json_encode(list(price, cash_due, offer_total, fingerprint))

/datum/merchant_order/proc/summary_text()
	var/currency = GLOB.using_map.local_currency_name
	if(selling)
		return "Sell this whole lot including contents for [offer_total] [currency]?\n[jointext(details, "\n")]"
	var/atom/movable/A = product
	var/terms = "Buy [quantity] x [merchant_product_name(A)] for [scrip_text(floor(price), scrip_fraction(price))] [currency]?"
	if(!barter)
		return terms
	if(!length(details))
		return "[terms] Change stays on the pad. Other goods stay untouched."
	return "[terms]\nCash [cash_due]. Goods [offer_total]. All listed goods and contents will be consumed without change for surplus goods.\n[jointext(details, "\n")]"

/datum/merchant_order/proc/prepare()
	if(selling)
		return TRUE
	var/start = world.tick_usage
	for(var/i in 1 to quantity)
		if(QDELETED(pad) || (trader && QDELETED(trader)))
			return FALSE
		var/atom/movable/A = new product(pad)
		if(QDELETED(A) || A.loc != pad)
			if(!QDELETED(A))
				qdel(A)
			return FALSE
		if(istype(A, /obj/item))
			var/obj/item/delivery = A
			delivery.mark_vendor_parts(min(price, cash_due + offer_total) / quantity)
		staged += A
		if(i < quantity && (world.tick_usage - start >= 20 || world.tick_usage >= 75 || !(i % 3)))
			sleep(world.tick_lag)
			start = world.tick_usage
	return TRUE

/datum/merchant_order/proc/discard()
	for(var/atom/movable/A in staged)
		if(!QDELETED(A))
			qdel(A)
	staged.Cut()

/datum/merchant_order/proc/commit(expected)
	if(quote() || signature() != expected || length(staged) != (selling ? 0 : quantity))
		return FALSE
	for(var/atom/movable/A in staged)
		if(QDELETED(A) || A.loc != pad)
			return FALSE
	completed = TRUE
	if(!selling)
		trader.stock_remaining[product] -= quantity
	var/turf/output = get_turf(pad)
	if(selling)
		trader.funds.change(-offer_total)
		pad.credit_sale(offer_total)
	else
		if(!barter)
			pad.change_credit(-price)
		trader.receive_payment(cash_due)
		trader.disposition += quantity * rand(trader.compliment_increase, trader.compliment_increase * 3)
	var/due = cash_due
	for(var/atom/movable/A in lot)
		if(istype(A, /obj/item/spacecash/bundle))
			var/obj/item/spacecash/bundle/B = A
			if(B.worth > due)
				B.take_payment(due, output)
				due = 0
				continue
			due = scrip_sum(due, -B.worth)
		qdel(A)
	for(var/atom/movable/A in staged)
		A.forceMove(output)
	staged.Cut()
	playsound(output, 'sound/effects/teleport.ogg', 50, 1)
	return TRUE
