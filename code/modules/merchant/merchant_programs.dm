/datum/computer_file/program/merchant
	filename = "mlist"
	filedesc = "Merchant's List"
	extended_desc = "Allows communication and trade between passing vessels, even while jumping."
	program_icon_state = "comm"
	program_menu_icon = "cart"
	nanomodule_path = /datum/nano_module/program/merchant
	size = 12
	usage_flags = PROGRAM_CONSOLE
	var/obj/machinery/merchant_pad/pad = null

/datum/nanoui/merchant
	var/mob/operator
	var/datum/mind/operator_mind
	var/weakref/selected
	var/hailed = FALSE
	var/show_trades = FALSE
	var/show_contracts = FALSE
	var/last_comms
	var/ordering = FALSE

/datum/nanoui/merchant/New(mob/user)
	..()
	operator = user
	operator_mind = user.mind

/datum/nanoui/merchant/proc/same_operator(mob/actor)
	return actor && actor == operator && actor == user && actor.mind == operator_mind

/datum/nanoui/merchant/proc/select_trader(datum/trader/T)
	selected = T ? weakref(T) : null
	show_contracts = FALSE
	hailed = FALSE
	show_trades = FALSE
	last_comms = null

/datum/nano_module/program/merchant
	name = "Merchant's List"

/datum/nano_module/program/merchant/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null, force_open = 1, datum/topic_state/state = GLOB.default_state)
	var/datum/nanoui/merchant/panel = ui || SSnano.get_open_ui(user, src, ui_key)
	if(panel && !panel.same_operator(user))
		panel.close()
		return
	var/datum/computer_file/program/merchant/P = program
	var/list/data = host.initial_data()
	var/datum/trader/T = panel?.selected?.resolve()
	if(P.linked())
		data["pad"] = TRUE
		data["bank"] = P.pad.till.thrones()
		data["coins"] = P.pad.thrones_due
		data["notes"] = scrip_text(P.pad.till.whole - P.pad.thrones_due * SCRIP_PER_THRONE, P.pad.till.cents)
	else
		data["bank"] = "Offline"
	data["mode"] = !!T
	data["last_comms"] = panel?.last_comms
	data["showContracts"] = panel?.show_contracts
	if(panel?.show_contracts)
		var/list/contracts = list()
		for(var/id in GLOB.merchant_contracts)
			var/datum/merchant_contract/C = GLOB.merchant_contracts[id]
			contracts += list(list("id" = id, "item" = C.label, "paid" = C.deposit, "balance" = C.balance))
		data["contracts"] = contracts
	else if(T)
		data["traderName"] = T.name
		data["origin"] = T.origin
		data["cashTrader"] = !!(T.trade_flags & TRADER_MONEY)
		data["canExtend"] = data["cashTrader"] && istype(T, /datum/trader/ship)
		data["traderFunds"] = T.funds.display()
		data["hailed"] = panel.hailed
		if(panel.show_trades && panel.hailed)
			T.prepare_prices()
			var/list/trades = list()
			var/skill = user.get_scaled_training(SKILL_FINANCE)
			for(var/i in 1 to length(T.trading_items))
				var/path = T.trading_items[i]
				var/price = isnull(T.visit_prices[path]) ? "Pricing..." : "[T.get_item_value(i, skill)] [GLOB.using_map.local_currency_name]"
				var/remaining = T.stock_remaining[path]
				price += " ([remaining] left)"
				trades += list(list("item" = T.print_trading_items(i), "path" = "[path]", "price" = price, "cash" = data["cashTrader"], "available" = remaining > 0))
			data["trades"] = trades
	ui = SSnano.try_update_ui(user, src, ui_key, panel, data, force_open)
	if(!ui)
		ui = new /datum/nanoui/merchant(user, src, ui_key, "merchant.tmpl", "Merchant List", 680, 700, state = state)
		ui.auto_update_layout = 1
		ui.set_initial_data(data)
		ui.open()

/datum/computer_file/program/merchant/proc/connect_pad()
	pad = null
	var/turf/site = get_turf(computer?.get_physical_host())
	if(!site)
		return
	for(var/obj/machinery/merchant_pad/P in orange(1, site))
		pad = P
		return TRUE

/datum/computer_file/program/merchant/proc/linked()
	var/turf/site = get_turf(computer?.get_physical_host())
	if(!site || QDELETED(pad) || !(pad in orange(1, site)))
		pad = null
		return FALSE
	return TRUE

/datum/computer_file/program/merchant/proc/console_valid(datum/nanoui/merchant/panel, mob/actor)
	if(QDELETED(panel) || !panel.same_operator(actor) || panel.status != STATUS_INTERACTIVE || SSnano.get_open_ui(actor, NM, "main") != panel)
		return FALSE
	if(QDELETED(NM) || computer?.active_program != src || !valid_operator(actor) || NM.CanUseTopic(actor, panel.state) != STATUS_INTERACTIVE)
		return FALSE
	return TRUE

/datum/computer_file/program/merchant/proc/session_valid(datum/nanoui/merchant/panel, mob/actor, datum/trader/T)
	return console_valid(panel, actor) && !QDELETED(T) && panel.selected?.resolve() == T && GLOB.traders[T.type] == T && panel.hailed

/datum/computer_file/program/merchant/proc/deposit(datum/nanoui/merchant/panel, mob/actor, datum/trader/T, product)
	if(!linked() || pad.pending || !(T.trade_flags & TRADER_MONEY) || !product)
		return "A linked, idle pad and a cash merchant are required."
	var/obj/machinery/merchant_pad/original = pad
	var/index = T.trading_items.Find(product)
	if(!T.valid_order(1, index))
		return "Unavailable."
	var/skill = actor.get_scaled_training(SKILL_FINANCE)
	var/price = scrip_round(T.get_item_value(index, skill))
	var/amount = max(0.01, scrip_round(price * 0.15))
	if(!original.till.can_add(-amount))
		return "The deposit requires [amount] [GLOB.using_map.local_currency_name] on the pad."
	var/password = input(actor, "Choose a password for this contract. Anyone with it can collect the item. Use a new in-game password.", "Contracts") as null|text
	if(!length(trimtext(password)) || !session_valid(panel, actor, T))
		return "Cancelled."
	if(alert(actor, "Reserve one [merchant_product_name(product)] for [price] [GLOB.using_map.local_currency_name]? Pay [amount] now (15%) and [scrip_sum(price, -amount)] at any merchant console this round. Deposits are final.", "Contracts", "Reserve", "Cancel") != "Reserve")
		return "Cancelled."
	var/datum/merchant_contract/C = new
	if(!session_valid(panel, actor, T) || !linked() || pad != original || skill != actor.get_scaled_training(SKILL_FINANCE) || !C.reserve(T, original, product, skill, price, password))
		return "Reservation failed. Check the connection, stock and price."
	return "Contract [C.id] reserved. [C.balance] [GLOB.using_map.local_currency_name] due."

/datum/computer_file/program/merchant/proc/redeem(datum/nanoui/merchant/panel, mob/actor, id)
	var/datum/merchant_contract/C = GLOB.merchant_contracts[id]
	if(!C || !linked() || pad.pending || !panel.show_contracts)
		return "Contract or pad unavailable."
	var/obj/machinery/merchant_pad/original = pad
	var/password = input(actor, "Enter the password for [id] to pay [C.balance] [GLOB.using_map.local_currency_name] and take delivery here.", "Contracts") as null|text
	if(!console_valid(panel, actor) || !linked() || pad != original || pad.pending || !C.authorize(password))
		return "Check the password and connection. Wait a few seconds before trying again."
	if(!pad.till.can_add(-C.balance))
		return "Insufficient pad credit."
	var/datum/merchant_order/O = new(null, original, 0, C.product)
	O.price = C.price
	O.cash_due = C.price
	original.pending = O
	var/success = FALSE
	try
		if(O.prepare() && console_valid(panel, actor) && linked() && pad == original && panel.show_contracts)
			success = C.complete(O, password)
	catch(var/exception/E)
		log_error("Contract delivery failed [E]")
	if(!QDELETED(original))
		original.pending = null
	if(!success)
		O.discard()
		return "Delivery failed. Check the contract and pad."
	return "Contract [id] delivered."

/datum/computer_file/program/merchant/proc/order(datum/nanoui/merchant/panel, mob/actor, datum/trader/T, list/params)
	if(!linked() || pad.pending)
		return "Pad disconnected or busy."
	var/obj/machinery/merchant_pad/original = pad
	var/skill = actor.get_scaled_training(SKILL_FINANCE)
	var/item_type
	var/quantity = 1
	var/barter = FALSE
	if(!params["PRG_sell_items"] && !params["PRG_appraise"])
		item_type = text2path(params["PRG_order"])
		if(!item_type || !(item_type in T.trading_items))
			return "Stock changed. Select the item again."
		barter = !!params["goods"]
		if(params["bulk"])
			var/remaining = T.stock_remaining[item_type]
			var/limit = min(30, remaining)
			if(!limit)
				return "Sold out."
			quantity = input(actor, "How many do you wish to buy? (1-[limit])") as null|num
			if(!session_valid(panel, actor, T) || !linked() || original != pad || !quantity)
				return "Order cancelled."
	var/datum/merchant_order/O = new(T, pad, skill, item_type, quantity, barter, computer.emagged())
	var/reason = O.quote()
	if(reason)
		return reason
	if(params["PRG_appraise"])
		return "Pad offer [O.offer_total] [GLOB.using_map.local_currency_name]<br>[jointext(O.details, "<br>")]"
	var/expected = O.signature()
	if(alert(actor, O.summary_text(), "Merchant agreement", "Confirm", "Cancel") != "Confirm")
		return "Cancelled."
	if(!session_valid(panel, actor, T) || !linked() || pad != original || pad.pending || actor.get_scaled_training(SKILL_FINANCE) != skill || O.quote() || O.signature() != expected)
		return "Order changed or connection lost. Check the offer again."
	original.pending = O
	var/success = FALSE
	try
		if(O.prepare() && session_valid(panel, actor, T) && linked() && pad == original && actor.get_scaled_training(SKILL_FINANCE) == skill && computer.emagged() == O.allow_remains)
			success = O.commit(expected)
	catch(var/exception/E)
		log_error("Merchant order failed [E]")
	if(!QDELETED(original))
		original.pending = null
	if(!success)
		O.discard()
		if(O.completed)
			return "Delivery error. Contact the crew before retrying."
		return "Delivery cancelled. Check the pad and price again."
	return O.selling ? "Paid [O.offer_total] [GLOB.using_map.local_currency_name] to the pad." : "Delivery complete."

/datum/computer_file/program/merchant/Topic(href, href_list)
	if(..())
		return TOPIC_HANDLED
	var/mob/actor = usr
	var/datum/nanoui/merchant/panel = SSnano.get_open_ui(actor, NM, "main")
	if(!istype(panel) || !panel.same_operator(actor) || panel.ordering || panel.status != STATUS_INTERACTIVE)
		return TOPIC_HANDLED
	var/datum/trader/T = panel.selected?.resolve()
	if(href_list["PRG_main_menu"])
		panel.select_trader(null)
	else if(href_list["PRG_contracts"])
		panel.select_trader(null)
		panel.show_contracts = TRUE
	else if(href_list["PRG_redeem"] && panel.show_contracts && console_valid(panel, actor))
		panel.ordering = TRUE
		panel.last_comms = redeem(panel, actor, href_list["PRG_redeem"])
		panel.ordering = FALSE
	else if(href_list["PRG_connect_pad"])
		panel.last_comms = connect_pad() ? "Pad connected." : "No adjacent pad found."
	else if(href_list["PRG_merchant_list"] || href_list["PRG_scroll"])
		if(!length(GLOB.trader_types))
			panel.last_comms = "No traders in range."
		else
			var/index = 1
			if(T && href_list["PRG_scroll"])
				index = clamp(GLOB.trader_types.Find(T.type) + (href_list["PRG_scroll"] == "right" ? 1 : -1), 1, length(GLOB.trader_types))
			panel.select_trader(GLOB.traders[GLOB.trader_types[index]])
	else if(href_list["PRG_transfer_to_bank"] || href_list["PRG_get_money"] || href_list["PRG_test_fire"])
		if(!linked() || pad.pending)
			panel.last_comms = "Pad disconnected or busy."
		else if(href_list["PRG_get_money"])
			pad.cash_out()
			panel.last_comms = "Credit returned to the pad."
		else if(href_list["PRG_transfer_to_bank"])
			pad.deposit_cash()
			panel.last_comms = "Valid cash transferred."
		else
			panel.last_comms = pad.get_target() ? "Cargo detected." : "Pad empty."
	else if(T && GLOB.traders[T.type] == T)
		if(href_list["PRG_hail"] && !panel.hailed)
			var/datum/trade_response/reply = T.hail(actor)
			panel.hailed = reply.success
			panel.last_comms = reply.text
		else if(session_valid(panel, actor, T))
			var/datum/trade_response/reply
			if(href_list["PRG_show_trades"])
				panel.show_trades = !panel.show_trades
			else if(href_list["PRG_what_do_you_want"])
				reply = T.what_do_you_want()
			else if(href_list["PRG_insult"])
				reply = T.insult()
			else if(href_list["PRG_compliment"])
				reply = T.compliment()
			else if(href_list["PRG_bribe"])
				var/amt = text2num(href_list["PRG_bribe"])
				if(linked() && !pad.pending && (amt in list(100,500,1000)) && pad.till.can_add(-amt))
					reply = T.bribe_to_stay_longer(amt)
					if(reply.success)
						pad.change_credit(reply.money_delta)
				else
					panel.last_comms = "Check the pad connection and balance."
			else if(href_list["PRG_deposit"])
				panel.ordering = TRUE
				panel.last_comms = deposit(panel, actor, T, text2path(href_list["PRG_deposit"]))
				panel.ordering = FALSE
			else if(href_list["PRG_order"] || href_list["PRG_appraise"] || href_list["PRG_sell_items"])
				panel.ordering = TRUE
				panel.last_comms = order(panel, actor, T, href_list)
				panel.ordering = FALSE
			if(reply)
				panel.last_comms = reply.text
	return TOPIC_REFRESH
