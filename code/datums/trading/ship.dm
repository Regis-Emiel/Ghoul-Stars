//Ships are on a time limit as far as being around goes.
//They are ALSO the only ones that can appear after round start
/datum/trader/ship
	var/duration_of_stay = 0
	var/typical_duration = 20 // Normal visits count the existing 30-second updates.

/datum/trader/ship/New()
	..()
	duration_of_stay = rand(typical_duration,typical_duration * 2)

/datum/trader/ship/tick()
	..()
	if(prob(-disposition) || refuse_comms)
		duration_of_stay -= 5
	return --duration_of_stay > 0

/datum/trader/ship/bribe_to_stay_longer(amt)
	if(prob(-disposition))
		return ..()

	var/length = round(amt/100)
	if(!(amt in list(100, 500, 1000)) || !(trade_flags & TRADER_MONEY) || !funds.can_add(amt))
		return ..()
	duration_of_stay += length * (1 MINUTE) / SSmisc.wait
	if(trade_flags & TRADER_MONEY)
		receive_payment(amt)
	var/datum/trade_response/tr = make_response(TRADER_BRIBE_SUCCESS, "Sure, I'll stay for TIME more minutes.", -amt, TRUE)
	tr.text = replacetext(tr.text, "TIME", length)
	return tr
