/obj/item/spacecash
	name = "0 Scrip"
	desc = "It's worth 0 Scrip."
	gender = PLURAL
	icon = 'icons/obj/money.dmi'
	icon_state = "throne"
	opacity = 0
	density = FALSE
	anchored = FALSE
	force = 1.0
	throwforce = 1.0
	throw_speed = 1
	throw_range = 2
	w_class = ITEM_SIZE_TINY
	sales_price = 0
	var/access = list()
	access = access_crate_cash
	var/worth = 0
	var/is_throne = FALSE
	var/static/denominations = list(1000,500,200,100,50,20,10,1)

/obj/item/spacecash/proc/valid_payment()
	return !QDELETED(src) && !holographic && isfinite(worth) && worth > 0 && worth <= SCRIP_BUNDLE_LIMIT && (!is_throne || !(worth % SCRIP_PER_THRONE))

/obj/item/spacecash/proc/update_sales_price()
	sales_price = worth

/obj/item/spacecash/Initialize()
	. = ..()
	update_sales_price()

/obj/item/spacecash/use_tool(obj/item/W, mob/living/user, list/click_params)
	if(istype(W, /obj/item/spacecash))
		var/obj/item/spacecash/payment = W
		if(is_throne != payment.is_throne || payment == src || !valid_payment() || !payment.valid_payment() || scrip_sum(worth, payment.worth) > SCRIP_BUNDLE_LIMIT)
			return TRUE
		if (istype(W, /obj/item/spacecash/ewallet) || istype(src, /obj/item/spacecash/ewallet))
			return ..()

		var/obj/item/spacecash/bundle/bundle
		if(!istype(W, /obj/item/spacecash/bundle))
			var/obj/item/spacecash/cash = W
			bundle = new (loc)
			bundle.worth += cash.worth
			qdel(cash)
		else //is bundle
			bundle = W
		bundle.worth = scrip_sum(bundle.worth, worth)
		bundle.update_icon()
		if(istype(user, /mob/living/carbon/human))
			var/mob/living/carbon/human/h_user = user
			h_user.drop_from_inventory(bundle)
			h_user.put_in_hands(bundle)
		to_chat(user, SPAN_NOTICE("You combine the piles into [bundle.name]."))
		qdel(src)
		return TRUE

	if (istype(W, /obj/item/gun/launcher/money))
		var/obj/item/gun/launcher/money/L = W
		L.absorb_cash(src, user)
		return TRUE

	return ..()

/obj/item/spacecash/proc/getMoneyImages()
	if(icon_state)
		return list(icon_state)

/obj/item/spacecash/bundle
	name = "pile of Scrip"
	icon_state = "throne1"
	item_icons = list(
		slot_l_hand_str = 'icons/map_project/port/field_hand_left.dmi',
		slot_r_hand_str = 'icons/map_project/port/field_hand_right.dmi'
	)
	desc = "They are worth 0 Scrip."
	worth = 0

/obj/item/spacecash/bundle/Initialize()
	. = ..()
	update_icon()
	update_sales_price()

/obj/item/spacecash/bundle/getMoneyImages()
	if(icon_state)
		return list(icon_state)
	. = list()
	var/sum = src.worth
	var/num = 0
	for(var/i in denominations)
		while(sum >= i && num < 50)
			sum -= i
			num++
			. += "spacecash[i]"
	if(num == 0) // Less than one Scrip, let's just make it look like 1 for ease
		. += "spacecash1"

/obj/item/spacecash/bundle/on_update_icon()
	update_sales_price()
	ClearOverlays()
	var/list/images = src.getMoneyImages()

	for(var/A in images)
		var/image/banknote = image('icons/obj/money.dmi', A)
		banknote.SetTransform(
			rotation = pick(-45, -27.5, 0, 0, 0, 0, 0, 0, 0, 27.5, 45),
			offset_x = rand(-6, 6),
			offset_y = rand(-4, 8)
		)
		AddOverlays(banknote)

	var/label = scrip_text(floor(worth), scrip_fraction(worth))
	src.desc = "They are worth [label] [GLOB.using_map.local_currency_name]."
	if(worth in denominations)
		src.SetName("[worth] [GLOB.using_map.local_currency_name]")
	else
		src.SetName("pile of [label] [GLOB.using_map.local_currency_name]")

/obj/item/spacecash/bundle/attack_hand(mob/user as mob)
	if (user.get_inactive_hand() == src)
		if(!valid_payment())
			return
		var/original = worth
		var/amount
		if(is_throne)
			var/count = input(user, "How many Thrones to take from [worth / SCRIP_PER_THRONE]?", "Take coins", 1) as null|num
			if(!isfinite(count) || count != floor(count))
				return
			amount = count * SCRIP_PER_THRONE
		else
			amount = scrip_round(input(user, "How much to take from [scrip_text(floor(worth), scrip_fraction(worth))] Scrip?", "Take Money", 20) as null|num)
		if(QDELETED(src) || user.get_inactive_hand() != src || user.incapacitated() || !valid_payment() || worth != original || amount <= 0 || amount > worth)
			return
		worth = scrip_sum(worth, -amount)
		spawn_money(amount, user.loc, user, is_throne)
		if(worth)
			update_icon()
		if (!worth)
			qdel(src)
	else
		..()

/obj/item/spacecash/bundle/thrones
	name = "golden Throne"
	desc = "A gold coin worth ten Scrip."
	icon = 'icons/obj/thrones.dmi'
	icon_state = "throne1"
	is_throne = TRUE
	worth = SCRIP_PER_THRONE

/obj/item/spacecash/bundle/thrones/hundred
	worth = 100 * SCRIP_PER_THRONE
	icon_state = "throne20"

/obj/item/spacecash/bundle/thrones/on_update_icon()
	update_sales_price()
	var/count = floor(worth / SCRIP_PER_THRONE)
	icon_state = "throne[clamp(count, 1, 20)]"
	SetName(count == 1 ? "golden Throne" : "pile of [count] Thrones")
	desc = "Each gold coin is worth ten Scrip."

// Break only the last coin. The rest stay in the buyer's hand or on the pad.
/obj/item/spacecash/bundle/proc/take_payment(price, atom/change_location)
	worth = scrip_sum(worth, -price)
	if(is_throne && worth > 0)
		var/coins = floor(worth / SCRIP_PER_THRONE) * SCRIP_PER_THRONE
		var/change = scrip_sum(worth, -coins)
		if(change > 0)
			spawn_money(change, change_location)
		worth = coins
	if(worth <= 0)
		qdel(src)
	else
		update_icon()

/obj/item/spacecash/bundle/c1
	name = "1 Scrip"
	icon_state = "throne1"
	desc = "It's worth 1 Scrip."
	worth = 1

/obj/item/spacecash/bundle/c10
	name = "10 Scrip"
	icon_state = "throne10"
	desc = "It's worth 10 Scrip."
	worth = 10

/obj/item/spacecash/bundle/c20
	name = "20 Scrip"
	icon_state = "throne20"
	desc = "It's worth 20 Scrip."
	worth = 20

/obj/item/spacecash/bundle/c50
	name = "50 Scrip"
	icon_state = "throne20"
	desc = "It's worth 50 Scrip."
	worth = 50

/obj/item/spacecash/bundle/c100
	name = "100 Scrip"
	icon_state = "throne20"
	desc = "It's worth 100 Scrip."
	worth = 100

/obj/item/spacecash/bundle/c200
	name = "200 Scrip"
	icon_state = "throne20"
	desc = "It's worth 200 Scrip."
	worth = 200

/obj/item/spacecash/bundle/c500
	name = "500 Scrip"
	icon_state = "throne20"
	desc = "It's worth 500 Scrip."
	worth = 500

/obj/item/spacecash/bundle/c1000
	name = "1000 Scrip"
	icon_state = "throne20"
	desc = "It's worth 1000 Scrip."
	worth = 1000

/proc/spawn_money(sum, spawnloc, mob/living/carbon/human/human_user as mob, as_thrones = FALSE)
	if(as_thrones)
		if(!isfinite(sum) || sum <= 0 || sum > SCRIP_BUNDLE_LIMIT || (sum % SCRIP_PER_THRONE))
			return
		var/obj/item/spacecash/bundle/thrones/coins = new(spawnloc)
		coins.worth = sum
		coins.update_icon()
		if(ishuman(human_user) && !human_user.get_active_hand())
			human_user.put_in_hands(coins)
	else if(sum in list(1000,500,200,100,50,20,10,1))
		var/cash_type = text2path("/obj/item/spacecash/bundle/c[sum]")
		var/obj/cash = new cash_type (spawnloc)
		if(ishuman(human_user) && !human_user.get_active_hand())
			human_user.put_in_hands(cash)
	else
		var/obj/item/spacecash/bundle/bundle = new (spawnloc)
		bundle.worth = sum
		bundle.update_icon()
		if (ishuman(human_user) && !human_user.get_active_hand())
			human_user.put_in_hands(bundle)
	return

/obj/item/spacecash/ewallet
	name = "mercantile dataslate"
	icon_state = "munitorium_efundcard"
	desc = "A dataslate that holds an amount of money."
	var/owner_name = "" // Account holder recorded by the Creditorium.

/obj/item/spacecash/ewallet/examine(mob/user, distance)
	. = ..(user)
	if (distance > 2 && user != loc) return
	to_chat(user, SPAN_NOTICE("Data Slate's owner: [src.owner_name]. Thrones remaining: [throne_text(floor(worth), scrip_fraction(worth))]."))
