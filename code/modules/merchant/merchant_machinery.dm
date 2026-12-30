/obj/machinery/merchant_pad
	name = "teleportation pad"
	desc = "Place things here to trade."
	icon = 'icons/obj/machines/teleporter.dmi'
	icon_state = "pad"
	anchored = TRUE
	density = FALSE

/obj/machinery/merchant_pad/proc/get_target()
	var/list/targets = get_targets()
	if(length(targets))
		return targets[1]

/obj/machinery/merchant_pad/proc/get_targets()
	. = list()
	var/turf/T = get_turf(src)
	for(var/atom/movable/a in T)
		if(a.anchored || (!istype(a, /obj/item) && !istype(a, /mob/living)))
			continue
		. += a

/obj/machinery/merchant_pad
	var/datum/scrip_balance/till = new
	var/datum/merchant_order/pending
	var/thrones_due = 0

// Returning deposited notes must not turn the pad into a mint.
/obj/machinery/merchant_pad/proc/change_credit(amount, coins = 0)
	if(!till.change(amount))
		return FALSE
	thrones_due = min(thrones_due + coins, floor(till.whole / SCRIP_PER_THRONE))
	return TRUE

/obj/machinery/merchant_pad/proc/credit_sale(amount)
	return change_credit(amount, floor(amount / (5 * SCRIP_PER_THRONE)))

/obj/machinery/merchant_pad/proc/cash_out()
	var/turf/site = get_turf(src)
	if(!site)
		return
	while(thrones_due)
		var/count = min(thrones_due, floor(SCRIP_BUNDLE_LIMIT / SCRIP_PER_THRONE))
		var/value = count * SCRIP_PER_THRONE
		if(!till.change(-value))
			return
		thrones_due -= count
		spawn_money(value, site, null, TRUE)
	while(till.whole || till.cents)
		var/amount = till.whole >= SCRIP_BUNDLE_LIMIT ? SCRIP_BUNDLE_LIMIT : till.total()
		if(!till.change(-amount))
			return
		spawn_money(amount, site)

/obj/machinery/merchant_pad/Destroy()
	pending?.discard()
	pending = null
	cash_out()
	return ..()

/obj/machinery/merchant_pad/proc/deposit_cash()
	for(var/obj/item/spacecash/bundle/cash in get_targets())
		if(cash.valid_payment() && change_credit(cash.worth, cash.is_throne ? cash.worth / SCRIP_PER_THRONE : 0))
			qdel(cash)
