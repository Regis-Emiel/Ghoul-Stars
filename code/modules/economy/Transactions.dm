/*
	Regular transactions between accounts
*/

/datum/transaction
	var/purpose = ""
	var/amount = 0
	var/extra_cents = 0
	var/completed = FALSE
	var/date = ""
	var/time = ""

	var/datum/money_account/target = null
	var/datum/money_account/source = null

/datum/transaction/New(_source, _target, _amount, _purpose)
	..()

	date = stationdate2text()
	time = stationtime2text()

	purpose = html_encode(copytext_char("[_purpose]", 1, 257))
	amount = isfinite(_amount) ? scrip_round(_amount) : null

	source = _source
	target = _target

/datum/transaction/proc/valid()
	if(!isfinite(amount) || scrip_round(amount) <= 0 || extra_cents < 0 || QDELETED(source) || QDELETED(target) || source == target)
		return FALSE
	if(!target.balance.can_add(amount, extra_cents))
		return FALSE
	if(target.suspended || source.suspended)
		return FALSE

	// The payer must be able to afford the transaction
	if(!source_can_afford())
		return FALSE

	return TRUE

// Whether or not the source account can afford the transaction
/datum/transaction/proc/source_can_afford()
	return source.balance.can_add(-amount, -extra_cents)

/datum/transaction/proc/get_target_name()
	return target.account_name

/datum/transaction/proc/get_source_name()
	return source.account_name

// Performs the transaction on both the source and target accounts
/datum/transaction/proc/perform()
	if(completed || !valid())
		return FALSE
	completed = TRUE

	target.add_transaction(src)
	source.add_transaction(src, TRUE)

	return TRUE

/*
	Transactions that only involve one account
	Transactions like this would be cash deposits/withdrawals, lottery winnings, filling your account at gamestart, etc.
	Note that this ALWAYS uses "source" as the account, even if it's actually the target. This is to ensure a consistent argument order (account, terminal/whatever name, amount, purpose)
*/

/datum/transaction/singular/proc/is_deposit()
	return (amount > 0)

/datum/transaction/singular/valid()
	return !QDELETED(source) && isfinite(amount) && !source.suspended && source_can_afford()

/datum/transaction/singular/source_can_afford()
	return source.balance.can_add(amount)

// For deposits: returns the name of the account the money was deposited to. For withdrawals: returns the machine ID of the machine the withdrawal was made at
/datum/transaction/singular/get_target_name()
	return (is_deposit() ? source.account_name : target)

// For deposits: returns the machine ID of the machine the deposit was made to. For withdrawals: returns the name of the account the money was withdrawn from
/datum/transaction/singular/get_source_name()
	return (is_deposit() ? target : source.account_name)

/datum/transaction/singular/perform()
	if(completed || !valid())
		return FALSE
	completed = TRUE

	source.add_transaction(src)

	return TRUE

/*
	Log messages
	These should only be made through the logmsg proc of the account you want to create a log on!
*/

/datum/transaction/log
	var/machine_id = "ERRID#?"

/datum/transaction/log/New(account, message, _machine_id)
	machine_id = _machine_id

	..(null, account, 0, "LOG: [message]")

/datum/transaction/log/valid()
	return TRUE

/datum/transaction/log/get_source_name()
	return machine_id

/datum/transaction/log/perform()
	if(completed || !valid())
		return FALSE
	completed = TRUE

	target.add_transaction(src)
	return TRUE

/datum/transaction/proc/display_amount(datum/money_account/account)
	var/debit = istype(src, /datum/transaction/singular) ? amount < 0 : source == account
	var/value = abs(amount)
	return "[amount ? (debit ? "-" : "+") : ""][throne_text(floor(value), scrip_fraction(value) + extra_cents)] Thrones"

// One hundredth of a Scrip is one thousandth of a Throne.
/proc/throne_text(whole, cents)
	whole += floor(cents / 100)
	var/fraction = pad_left(num2text((whole % SCRIP_PER_THRONE) * 100 + (cents % 100)), 3, "0")
	if(!(cents % 10))
		fraction = copytext(fraction, 1, 3)
	return "[num2text(floor(whole / SCRIP_PER_THRONE), 8)].[fraction]"

/datum/scrip_balance/proc/thrones()
	return throne_text(whole, cents)

/proc/throne_input(raw)
	if(!istext(raw) || !length(raw) || length(raw) > 11)
		return
	var/list/parts = splittext(raw, ".")
	if(length(parts) > 2 || length(parts[1]) > 7 || (length(parts) == 2 && length(parts[2]) > 3))
		return
	var/fraction = length(parts) == 2 ? parts[2] : ""
	fraction += "000"
	return scrip_input("[parts[1]][copytext(fraction, 1, 2)].[copytext(fraction, 2, 4)]")

/proc/scrip_fraction(value)
	return round((value - floor(value)) * 100, 1)

/proc/scrip_text(whole, cents)
	return "[num2text(whole + floor(cents / 100), 8)].[pad_left(num2text(cents % 100), 2, "0")]"

/proc/scrip_round(value)
	if(!isfinite(value))
		return
	return floor(value) + scrip_fraction(value) / 100

/proc/scrip_sum(a, b)
	return (floor(a) + floor(b)) + (scrip_fraction(a) + scrip_fraction(b)) / 100

// Keep the two parts separate even when a float can't represent the next cent.
/datum/scrip_balance
	var/whole = 0
	var/cents = 0

// Parse each side of the decimal separately before BYOND rounds a large input.
/proc/scrip_input(raw)
	if(!istext(raw) || !length(raw) || length(raw) > 11)
		return
	var/list/parts = splittext(raw, ".")
	if(length(parts) > 2 || length(parts[1]) > 8 || (length(parts) == 2 && length(parts[2]) > 2))
		return
	for(var/i in 1 to length(raw))
		var/ch = text2ascii(raw, i)
		if(ch != 46 && (ch < 48 || ch > 57))
			return
	var/datum/scrip_balance/amount = new
	amount.whole = text2num(parts[1]) || 0
	if(amount.whole > SCRIP_MAX_WHOLE)
		return
	if(length(parts) == 2 && length(parts[2]))
		amount.cents = text2num(parts[2]) * (length(parts[2]) == 1 ? 10 : 1)
	return amount

/datum/scrip_balance/proc/can_add(value, extra = 0)
	if(!isfinite(value) || abs(value) > SCRIP_MAX_WHOLE || !isfinite(extra) || abs(extra) >= 100 || round(extra) != extra)
		return FALSE
	var/units = whole + floor(value) + floor((cents + extra + scrip_fraction(value)) / 100)
	return units >= 0 && units <= SCRIP_MAX_WHOLE

/datum/scrip_balance/proc/change(value, extra = 0)
	if(!can_add(value, extra))
		return FALSE
	var/remainder = cents + extra + scrip_fraction(value)
	whole += floor(value) + floor(remainder / 100)
	cents = remainder - floor(remainder / 100) * 100
	return TRUE

/datum/scrip_balance/proc/total()
	return whole + cents / 100

/datum/scrip_balance/proc/display()
	return scrip_text(whole, cents)

/proc/payment_still_valid(mob/payer, atom/device, obj/item/holder, obj/item/card/id/card, datum/money_account/account)
	if(QDELETED(device) || QDELETED(payer) || payer.incapacitated() || !payer.Adjacent(device))
		return FALSE
	if(QDELETED(holder) || (payer.get_active_hand() != holder && payer.get_inactive_hand() != holder) || QDELETED(card) || holder.GetIdCard() != card)
		return FALSE
	return !QDELETED(account) && account.can_operate(payer) && !account.suspended && get_account(card.associated_account_number) == account
