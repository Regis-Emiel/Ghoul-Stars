/datum/money_account
	var/account_name = ""
	var/owner_only = FALSE
	var/owner_name = ""
	var/account_number = 0
	var/remote_access_pin = 0
	var/money = 0 // Numeric view for legacy readers.
	var/datum/scrip_balance/balance = new
	var/opening_deposit
	var/list/transaction_log = list()
	var/suspended = 0
	var/security_level = 0	//0 - auto-identify from worn ID, require only account number
							//1 - require manual login / account number and pin
							//2 - require card and manual login
	var/account_type = ACCOUNT_TYPE_PERSONAL

/datum/money_account/New(account_type)
	src.account_type = account_type ? account_type : ACCOUNT_TYPE_PERSONAL

/datum/money_account/proc/can_operate(mob/user)
	return !owner_only || user?.mind?.initial_account == src

// is_source inverts the amount.
/datum/money_account/proc/add_transaction(datum/transaction/T, is_source = FALSE)
	balance.change(is_source ? -T.amount : T.amount, is_source ? -T.extra_cents : T.extra_cents)
	money = balance.total()
	transaction_log += T

/datum/money_account/proc/net_exceeds(datum/money_account/other)
	var/delta = balance.whole - opening_deposit
	var/comparison = other ? other.balance.whole - other.opening_deposit : 0
	return delta > comparison || (delta == comparison && balance.cents > (other ? other.balance.cents : 0))

/datum/money_account/proc/net_change()
	var/delta = balance.whole - opening_deposit
	if(delta < 0 && balance.cents)
		return scrip_text(-delta - 1, 100 - balance.cents)
	return scrip_text(abs(delta), balance.cents)

/datum/money_account/proc/get_balance()
	return money

/datum/money_account/proc/log_msg(msg, machine_id)
	var/datum/transaction/log/T = new(src, msg, machine_id)
	return T.perform()

/datum/money_account/proc/deposit(amount, purpose, machine_id)
	if(!isfinite(amount) || scrip_round(amount) <= 0)
		return FALSE
	var/datum/transaction/singular/T = new(src, machine_id, amount, purpose)
	return T.perform()

/datum/money_account/proc/withdraw(amount, purpose, machine_id)
	if(!isfinite(amount) || scrip_round(amount) <= 0)
		return FALSE
	var/datum/transaction/singular/T = new(src, machine_id, -amount, purpose)
	return T.perform()

/datum/money_account/proc/transfer(to_account, amount, purpose)
	var/datum/transaction/T = new(src, to_account, amount, purpose)
	return T.perform()


/datum/money_account/proc/transfer_all(datum/money_account/recipient, purpose)
	return transfer_amount(recipient, balance, purpose)

/datum/money_account/proc/transfer_amount(datum/money_account/recipient, datum/scrip_balance/value, purpose)
	if(!value)
		return FALSE
	var/datum/transaction/T = new(src, recipient, value.whole ? value.whole : value.cents / 100, purpose)
	if(value.whole)
		T.extra_cents = value.cents
	return T.perform()

/proc/pay_vending_income()
	if(vending_recipient && vendor_account?.money)
		return vendor_account.transfer_all(vending_recipient, "Accumulated vending sales")

/datum/money_account/proc/history_page(page)
	var/end = length(transaction_log) - 20 * max(0, round(page))
	var/list/rows = list()
	for(var/i = end, i >= max(1, end - 19), i--)
		rows += transaction_log[i]
	return rows

/proc/create_account(account_name = "Default account name", owner_name, starting_funds = 0, account_type = ACCOUNT_TYPE_PERSONAL, obj/machinery/computer/account_database/source_db)
	RETURN_TYPE(/datum/money_account)

	var/datum/scrip_balance/opening = istype(starting_funds, /datum/scrip_balance) ? starting_funds : null
	if(opening)
		if(!source_db)
			return
		starting_funds = opening.total()
	if(!isfinite(starting_funds) || starting_funds < 0)
		return
	//create a new account
	var/datum/money_account/M = new()
	M.account_name = account_name
	M.owner_name = (owner_name ? owner_name : account_name)
	M.account_type = account_type
	M.remote_access_pin = rand(1111, 111111)

	//create an entry in the account transaction log for when it was created
	//note that using the deposit proc on the account isn't really feasible because we need to change the transaction data before performing it
	var/datum/transaction/singular/T = new(M, (source_db ? source_db.machine_id : "NTGalaxyNet Terminal #[rand(111,1111)]"), starting_funds, "Account creation")
	M.account_number = random_id("station_account_number", 111111, 999999)
	if(!source_db)
		//set a random date, time and location some time over the past few decades
		T.date = "[num2text(rand(1, 31))] [pick("January","February","March","April","May","June","July","August","September","October","November","December")], [GLOB.using_map.game_year-rand(8, 18)]"
		T.time = "[rand(0,24)]:[rand(11,59)]"

		if(!T.perform())
			return
	else
		if(opening && starting_funds)
			if(!station_account?.transfer_amount(M, opening, "Account creation"))
				return
		else if(starting_funds ? !station_account?.transfer(M, starting_funds, "Account creation") : !T.perform())
			return
		var/obj/item/paper/R = new(source_db.loc)
		new /obj/item/smallDelivery(source_db.loc, R)
		R.SetName("Account information: [M.account_name]")
		R.info = "<b>Account details (confidential)</b><br><hr><br>"
		R.info += "<i>Account holder:</i> [M.owner_name]<br>"
		R.info += "<i>Account number:</i> [M.account_number]<br>"
		R.info += "<i>Account pin:</i> [M.remote_access_pin]<br>"
		R.info += "<i>Starting balance:</i> [M.balance.thrones()] Thrones<br>"
		R.info += "<i>Date and time:</i> [stationtime2text()], [stationdate2text()]<br><br>"
		R.info += "<i>Creation terminal ID:</i> [source_db.machine_id]<br>"
		R.info += "<i>Authorised officer overseeing creation:</i> [source_db.held_card?.registered_name || "Remote interface"]<br>"

		//stamp the paper
		var/image/stampoverlay = image('icons/obj/bureaucracy.dmi')
		stampoverlay.icon_state = "paper_stamp-boss"
		if(!R.stamped)
			R.stamped = new
		R.stamped += /obj/item/stamp
		R.AddOverlays(stampoverlay)
		R.stamps += "<HR><i>This paper has been stamped by the Accounts Database.</i>"

	//add the account
	all_money_accounts.Add(M)

	return M

//this returns the first account datum that matches the supplied accnum/pin combination, it returns null if the combination did not match any account
/proc/attempt_account_access(attempt_account_number, attempt_pin_number, security_level_passed = 0, mob/user)
	RETURN_TYPE(/datum/money_account)
	var/datum/money_account/D = get_account(attempt_account_number)
	if(D && D.can_operate(user) && D.security_level <= security_level_passed && (!D.security_level || D.remote_access_pin == attempt_pin_number) )
		return D

/proc/get_account(account_number)
	if(!isfinite(account_number) || account_number <= 0)
		return
	RETURN_TYPE(/datum/money_account)
	for(var/datum/money_account/D in all_money_accounts)
		if(D.account_number == account_number)
			return D
