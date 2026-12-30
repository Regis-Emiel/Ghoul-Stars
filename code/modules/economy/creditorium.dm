#define NO_SCREEN 0
#define CHANGE_SECURITY_LEVEL 1
#define TRANSFER_FUNDS 2
#define VIEW_TRANSACTION_LOGS 3

/obj/item/card/id/var/money = 2000

/obj/machinery/creditorium
	name = "creditorium terminal"
	desc = "A shipboard cogitator terminal for accessing personal accounts and withdrawing or depositing currency."
	icon = 'icons/map_project/port/creditorium.dmi'
	icon_state = "atm"
	anchored = TRUE
	idle_power_usage = 10
	var/datum/money_account/authenticated_account
	var/datum/console_prompt/session
	var/weakref/session_card
	var/number_incorrect_tries = 0
	var/previous_account_number = 0
	var/max_pin_attempts = 3
	var/ticks_left_locked_down = 0
	var/ticks_left_timeout = 0
	var/machine_id = ""
	var/obj/item/card/id/held_card
	var/editing_security_level = 0
	var/view_screen = NO_SCREEN
	var/history_page = 0
	var/datum/effect/spark_spread/spark_system
	var/account_security_level = 0
	var/scrip_stock = 6000
	var/throne_stock = 500

/obj/machinery/creditorium/mechanicus
	name = "Mechanicus creditorium"
	icon_state = "mechanicus"

/obj/machinery/creditorium/dynasty
	name = "dynastic creditorium"
	icon_state = "dynasty"

/obj/machinery/creditorium/proc/dispense(amount, coins, mob/user)
	if(!user || session?.user != user || !isfinite(amount) || amount <= 0 || amount > SCRIP_BUNDLE_LIMIT || !get_turf(src))
		return FALSE
	if(coins && ((amount % SCRIP_PER_THRONE) || amount / SCRIP_PER_THRONE > throne_stock))
		return FALSE
	if(!coins && amount > scrip_stock)
		return FALSE
	if(!authenticated_account?.can_operate(user) || !authenticated_account.withdraw(amount, coins ? "Throne withdrawal" : "Scrip withdrawal", machine_id))
		return FALSE
	if(coins)
		throne_stock -= amount / SCRIP_PER_THRONE
	else
		scrip_stock = scrip_sum(scrip_stock, -amount)
	spawn_money(amount, get_turf(src), Adjacent(user) ? user : null, coins)
	return TRUE

/obj/machinery/creditorium/New()
	..()
	machine_id = "[station_name()] Creditorium #[num_financial_terminals++]"
	spark_system = new /datum/effect/spark_spread
	spark_system.set_up(5, 0, src)
	spark_system.attach(src)

/obj/machinery/creditorium/proc/end_session()
	if(session?.user)
		GLOB.logged_out_event.unregister(session.user, src)
		if(session.user.client)
			close_browser(session.user, "window=Creditorium")
	QDEL_NULL(session)
	session_card = null
	authenticated_account = null
	account_security_level = 0
	ticks_left_timeout = 0
	view_screen = NO_SCREEN

/obj/machinery/creditorium/proc/start_session(mob/user, datum/money_account/account)
	if(!account?.can_operate(user))
		return
	session = new(src, user)
	authenticated_account = account
	session_card = held_card ? weakref(held_card) : null
	GLOB.logged_out_event.register(user, src, PROC_REF(end_session))
	ticks_left_timeout = 120
	view_screen = NO_SCREEN

/obj/machinery/creditorium/proc/session_available(mob/user)
	if(session && (emagged || !session.valid() || !ticks_left_timeout || QDELETED(authenticated_account) || !authenticated_account.can_operate(session.user) || (session_card && (!held_card || session_card.resolve() != held_card || held_card.loc != src))))
		end_session()
	return !session || session.user == user

/obj/machinery/creditorium/Destroy()
	end_session()
	return ..()

/obj/machinery/creditorium/Process()
	if(session)
		session_available(session.user)
	if(!is_powered())
		return

	if(ticks_left_timeout > 0)
		ticks_left_timeout--
		if(ticks_left_timeout <= 0)
			end_session()
	if(ticks_left_locked_down > 0)
		ticks_left_locked_down--
		if(ticks_left_locked_down <= 0)
			number_incorrect_tries = 0

	for(var/obj/item/spacecash/S in src)
		S.dropInto(loc)
		if(prob(50))
			playsound(loc, 'sound/items/metalboots_drop.ogg', 50, 1)
		else
			playsound(loc, 'sound/items/metalshield_drop.ogg', 50, 1)
		break

/obj/machinery/creditorium/emag_act(remaining_charges, mob/user)
	if(!emagged)
		//short out the machine, shoot sparks, spew money!
		emagged = TRUE
		spark_system.start()
		var/spill = min(scrip_stock, rand(100,500))
		if(spill > 0)
			scrip_stock = scrip_sum(scrip_stock, -spill)
			spawn_money(spill, src.loc)
		//we don't want to grief people by locking their id in an emagged Creditorium
		end_session()
		release_held_id(user)

		//display a message to the user
		var/response = pick("Initiating withdraw...", "CRITICAL ERROR: Activating cash chamber panic siphon.","PIN Code accepted! Emptying account balance.", "Jackpot!")
		to_chat(user, "[icon2html(src, user)] [SPAN_WARNING("[src] beeps: \"[response]\"")]")
		return 1

/obj/machinery/creditorium/use_tool(obj/item/I, mob/living/user, list/click_params)
	if((isid(I) || istype(I, /obj/item/spacecash)) && !session_available(user))
		to_chat(user, SPAN_WARNING("The terminal is in use."))
		return TRUE
	if(isid(I))
		if (emagged)
			to_chat(user, "[icon2html(src, user)] [SPAN_WARNING("CARD READER ERROR. This cogitator has been compromised!")]")
			return TRUE
		if(!is_powered())
			to_chat(user, "You try to insert your card into [src], but nothing happens.")
			return TRUE
		if (held_card)
			to_chat(user, "\The [src] already contains a card in the reader.")
			return TRUE

		var/obj/item/card/id/idcard = I
		if(!user.unEquip(idcard, src))
			return TRUE
		held_card = idcard
		end_session()
		attack_hand(user)
		return TRUE

	if(authenticated_account && !authenticated_account.suspended)
		if(istype(I,/obj/item/spacecash))
			var/obj/item/spacecash/dolla = I
			if(dolla.valid_payment() && authenticated_account.deposit(dolla.worth, "Credit deposit", machine_id))
				if(prob(50))
					playsound(loc, 'sound/items/metalboots_drop.ogg', 50, 1)
				else
					playsound(loc, 'sound/items/metalshield_drop.ogg', 50, 1)

				to_chat(user, SPAN_INFO("You insert \the [I] into \the [src]."))
				attack_hand(user)
				qdel(I)
				return TRUE
	return ..()


/obj/machinery/creditorium/proc/terminal_header()
	return {"
	<style>
	body, .uiWrapper, .uiContent { background:#07110e; color:#b1d8a7; }
	.uiWrapper { padding-top:0; }
	.uiContent { padding:12px; font-size:17px; line-height:1.35; }
	.ledger { text-align:center; padding:10px; border:3px double #98834e; background:#0c2019; }
	.ledger h1 { color:#e4c780; font-size:33px; line-height:1.1; margin:4px; }
	.ledger small { color:#89ad8c; letter-spacing:2px; }
	.reserve { width:100%; margin:10px 0; border-collapse:collapse; }
	.reserve td { width:50%; text-align:center; border:1px solid #44604b; padding:7px; background:#10261d; }
	.reserve strong, .balance { color:#d4ffb6; font-size:21px; }
	.uiContent .statusDisplay { background:#0b1914; border:1px solid #39513e; color:#b1d8a7; padding:10px; margin:6px 0; }
	.uiContent a, .uiContent input { color:#d0edbd; border:1px solid #587c5f; background:#112f23; padding:4px 8px; }
	.uiContent a { display:inline-block; text-decoration:none; margin:2px 0; }
	.uiContent a:hover, .uiContent input:focus { color:#ffedb4; border-color:#bc9d58; background:#1b402e; }
	.uiContent .highlight, .uiContent b { color:#cdb477; }
	.uiContent form { margin:10px 0; line-height:2; }
	.uiContent table { border-color:#42614a; }
	</style>
	<div class='ledger'><small>+ &nbsp; ADEPTUS MECHANICUS &nbsp; +</small>
	<h1>Creditorium Imperialis</h1>
	<small>[html_encode(machine_id)]</small></div>
	<table class='reserve'><tr>
	<td>Scrip remaining<br><strong>[scrip_text(floor(scrip_stock), scrip_fraction(scrip_stock))]</strong></td>
	<td>Thrones remaining<br><strong>[throne_stock]</strong></td>
	</tr></table>
	<center>1 Throne = [SCRIP_PER_THRONE] Scrip &nbsp; &middot; &nbsp; Deposits credited in Thrones</center><hr>
	"}

/obj/machinery/creditorium/interface_interact(mob/user)
	interact(user)
	return TRUE

/obj/machinery/creditorium/interact(mob/user)

	if(istype(user, /mob/living/silicon))
		to_chat(user, "[icon2html(src, user)] [SPAN_WARNING("Artificial unit recognized. Artificial units do not currently receive monetary compensation, as per system banking regulation #1005.")]")
		return

	if(!session_available(user))
		to_chat(user, SPAN_WARNING("The terminal is in use."))
		return
	if(Adjacent(user) || has_dice_link(user))
		//make the window the user interacts with, divided out into welcome message, card 'slot', then login/data screen
		var/list/t = list(terminal_header())

		if(authenticated_account)
			t += "[SPAN_CLASS("highlight", "Welcome <b>[authenticated_account.owner_name]</b>.")]<BR>"
		else
			t += "[SPAN_CLASS("highlight", "Welcome. Please login below.")]<BR>"

		t += "<div class='statusDisplay'>[SPAN_CLASS("highlight", "<b>Card: </b>")]"
		if(emagged > 0)
			t += "[SPAN_BAD("<b>LOCKED</b><br>Unauthorized terminal access detected!<br>This Creditorium has been locked down.")]</div><BR>"
		else
			t += "<a href='byond://?src=\ref[src];choice=insert_card'>[held_card ? held_card.name : "No card inserted"]</a></div><BR>"
			t += "<div class='statusDisplay'>"
			if(ticks_left_locked_down > 0)
				t += "[SPAN_BAD("Maximum number of pin attempts exceeded! Access to this Creditorium has been temporarily disabled.")]</div>"
			else if(authenticated_account)
				if(authenticated_account.suspended)
					t += "[SPAN_BAD("<b>Access to this account has been suspended, and the funds within frozen.</b>")]</div>"
				else
					switch(view_screen)
						if(CHANGE_SECURITY_LEVEL)
							t += "Select a new security level for this account:<br><hr>"
							if(authenticated_account.security_level != 0)
								t += "<A href='byond://?src=\ref[src];choice=change_security_level;new_security_level=0'>Select Minimum Security</a><BR>"
							else
								t += "[SPAN_GOOD("<b>Minimum security set: </b>")]<BR>"
							t += "Use your account number or ID card. No PIN is required.<hr>"
							if(authenticated_account.security_level != 1)
								t += "<A href='byond://?src=\ref[src];choice=change_security_level;new_security_level=1'>Select Moderate Security</a><BR>"
							else
								t += "[SPAN_CLASS("average", "<b>Moderate Security set: </b>")]<BR>"
							t += "An account number and pin must be manually entered to access this account and process transactions.<hr>"
							if(authenticated_account.security_level != 2)
								t += "<A href='byond://?src=\ref[src];choice=change_security_level;new_security_level=2'>Select Maximum Security</a><BR>"
							else
								t += "[SPAN_BAD("<b>Maximum security Set: </b>")]<BR>"
							t += "High - In addition to account number, a pin and a card is required to access this account and process transactions.<hr><br>"
						if(VIEW_TRANSACTION_LOGS)
							t += "<b>Transaction logs</b><br>"
							t += "<table border=1 style='width:100%'>"
							t += "<tr>"
							t += "<td><b>Date</b></td>"
							t += "<td><b>Time</b></td>"
							t += "<td><b>Target</b></td>"
							t += "<td><b>Purpose</b></td>"
							t += "<td><b>Value</b></td>"
							t += "<td><b>Source terminal ID</b></td>"
							t += "</tr>"
							for(var/datum/transaction/T in authenticated_account.history_page(history_page))
								t += "<tr>"
								t += "<td>[T.date]</td>"
								t += "<td>[T.time]</td>"
								t += "<td>[T.get_target_name()]</td>"
								t += "<td>[T.purpose]</td>"
								t += "<td>[T.display_amount(authenticated_account)]</td>"
								t += "<td>[T.get_source_name()]</td>"
								t += "</tr>"
							t += "</table>"
							if(history_page)
								t += "<a href='?src=\ref[src];choice=newer'>Newer</a> "
							if(length(authenticated_account.transaction_log) > (history_page + 1) * 20)
								t += "<a href='?src=\ref[src];choice=older'>Older</a> "
							t += "<a href='?src=\ref[src];choice=print_transaction'>Print page</a><br>"
						if(TRANSFER_FUNDS)
							t += "<b>Account balance:</b> <span class='balance'>[authenticated_account.balance.thrones()] Thrones</span><br>"
							t += "<form name='transfer' action='?src=\ref[src]' method='get'>"
							t += "<input type='hidden' name='src' value='\ref[src]'>"
							t += "<input type='hidden' name='choice' value='transfer'>"
							t += "Target account number: <input type='text' name='target_acc_number' value='' style='width:200px;'><br>"
							t += "Thrones to transfer: <input type='text' name='funds_amount' value='' style='width:200px;'><br>"
							t += "Transaction purpose: <input type='text' name='purpose' value='Funds transfer' style='width:200px;'><br>"
							t += "<input type='submit' value='Transfer funds'><br>"
							t += "</form>"
						else
							t += "<b>Account balance:</b> <span class='balance'>[authenticated_account.balance.thrones()] Thrones</span>"
							t += "<form name='withdrawal' action='?src=\ref[src]' method='get'>"
							t += "<input type='hidden' name='src' value='\ref[src]'>"
							t += "<input type='radio' name='choice' value='withdrawal' checked> Scrip &nbsp; <input type='radio' name='choice' value='coins'> Whole Thrones &nbsp; <input type='radio' name='choice' value='e_withdrawal'> Chargecard (Thrones)<br>"
							t += "Amount in selected currency &nbsp; <input type='text' name='funds_amount' value='' style='width:105px;'> <input type='submit' value='Withdraw'>"
							t += "</form>"
							t += "<A href='byond://?src=\ref[src];choice=view_screen;view_screen=1'>Change account security level</a><br>"
							t += "<A href='byond://?src=\ref[src];choice=view_screen;view_screen=2'>Make transfer</a><br>"
							t += "<A href='byond://?src=\ref[src];choice=view_screen;view_screen=3'>View transaction log</a><br>"
							t += "<A href='byond://?src=\ref[src];choice=balance_statement'>Print balance statement</a><br>"

					//Logout/back buttons, put here for some modularity and for less repeated code
					if(view_screen == NO_SCREEN)
						t += "<A href='byond://?src=\ref[src];choice=logout'>Logout</a><br></div>"
					else
						t += "<A href='byond://?src=\ref[src];choice=view_screen;view_screen=0'>Back</a></div>"

			else
				//change our display depending on account security levels
				if(!account_security_level)
					t += "Wear or insert your ID card, or enter your account number, then press 'submit'. Only the holder can use a personal data-slate account.<BR>"
				else if (account_security_level == 1)
					t += "This account requires a PIN to access. For security reasons the account # will need re-entered or ID bound to this account re-scanned."
				else
					t += "[SPAN_BAD("<b>Due to the security settings on this account, all information needs to be re-entered and the ID bound to this account placed in the slot above.</b>")]<BR>"
				t += "<form name='atm_auth' action='?src=\ref[src]' method='get'>"
				t += "<input type='hidden' name='src' value='\ref[src]'>"
				t += "<input type='hidden' name='choice' value='attempt_auth'>"
				t += "<b>Account:</b> <input type='text' id='account_num' name='account_num' style='width:250px;'><BR><BR>"
				//Leave the PIN field out of sight until needed
				if(account_security_level)
					t += "<b>PIN:</b> <input type='password' id='account_pin' name='account_pin' style='width:250px;'><BR><BR>"
				t += "<input type='submit' value='Submit'><br>"
				t += "</form></div>"


		var/datum/browser/popup = new(user, "Creditorium", null, 570, 650, src)
		popup.set_content(jointext(t,null))
		popup.open()
	else
		return

/obj/machinery/creditorium/Topic(href, href_list)
	if(href_list["close"])
		if(session?.user == usr)
			end_session()
		return TRUE
	if(..() || !session_available(usr) || emagged || issilicon(usr))
		return TRUE
	var/choice = href_list["choice"]
	if(choice)
		if(choice == "attempt_auth" && session)
			return TRUE
		if(!(choice in list("insert_card", "attempt_auth", "logout")) && (!session || authenticated_account.suspended))
			return TRUE
		switch(href_list["choice"])
			if("transfer")
				if(authenticated_account)
					var/datum/scrip_balance/transfer_amount = throne_input(href_list["funds_amount"])
					var/datum/money_account/target_account = get_account(text2num(href_list["target_acc_number"]))
					if(!transfer_amount || !transfer_amount.total())
						alert("Enter a positive amount in Thrones with at most three decimal places.")
					else if(target_account && authenticated_account.transfer_amount(target_account, transfer_amount, href_list["purpose"]))
						to_chat(usr, SPAN_INFO("Funds transfer successful."))
					else
						to_chat(usr, SPAN_WARNING("Transfer failed. Check both accounts and your available balance."))
			if("older", "newer")
				history_page = clamp(history_page + (choice == "older" ? 1 : -1), 0, max(0, floor((length(authenticated_account.transaction_log) - 1) / 20)))
			if("view_screen")
				history_page = 0
				view_screen = text2num(href_list["view_screen"])
			if("change_security_level")
				if(authenticated_account)
					var/new_sec_level = max( min(text2num(href_list["new_security_level"]), 2), 0)
					authenticated_account.security_level = new_sec_level
			if("attempt_auth")

				//Look to see if we're holding an ID, if so scan the data from that and use it, if not scan the user for the data
				var/obj/item/card/id/login_card
				if(held_card)
					login_card = held_card
				else
					login_card = scan_user(usr)

				if(!ticks_left_locked_down)
					var/tried_account_num = text2num(href_list["account_num"])
					//We WILL need an account number entered manually if security is high enough, do not automagic account number
					if(!tried_account_num && login_card && (account_security_level != 2))
						tried_account_num = login_card.associated_account_number
					var/tried_pin = text2num(href_list["account_pin"])

					//We'll need more information if an account's security is greater than zero so let's find out what the security setting is
					var/datum/money_account/D
					//Below is to avoid a runtime
					if(tried_account_num)
						D = get_account(tried_account_num)

						if(D?.can_operate(usr))
							account_security_level = D.security_level

					var/datum/money_account/account = attempt_account_access(tried_account_num, tried_pin, held_card && login_card.associated_account_number == tried_account_num ? 2 : 1, usr)

					if(!account)
						number_incorrect_tries++
						//let's not count an incorrect try on someone who just needs to put in more information
						if(previous_account_number == tried_account_num && tried_pin)
							if(number_incorrect_tries >= max_pin_attempts)
								//lock down the creditorium
								ticks_left_locked_down = 30
								playsound(src, 'sound/machines/buzz-two.ogg', 50, 1)

								//create an entry in the account transaction log
								var/datum/money_account/failed_account = get_account(tried_account_num)
								if(failed_account?.can_operate(usr))
									failed_account.log_msg("Unauthorized login attempt", machine_id)
							else
								to_chat(usr, "[icon2html(src, usr)] [SPAN_WARNING("Incorrect pin/account combination entered, [max_pin_attempts - number_incorrect_tries] attempts remaining.")]")
								previous_account_number = tried_account_num
								playsound(src, 'sound/machines/buzz-sigh.ogg', 50, 1)
						else
							to_chat(usr, "[icon2html(src, usr)] [SPAN_WARNING("Unable to log in to account, additional information may be required.")]")
							number_incorrect_tries = 0
					else
						playsound(src, 'sound/machines/twobeep.ogg', 50, 1)
						start_session(usr, account)

						//create a transaction log entry
						authenticated_account.log_msg("Remote terminal access", machine_id)

						to_chat(usr, "[icon2html(src, usr)] [SPAN_INFO("Access granted. Welcome user '[authenticated_account.owner_name].'")]")

					previous_account_number = tried_account_num
			if("e_withdrawal")
				var/datum/scrip_balance/requested = throne_input(href_list["funds_amount"])
				var/amount = requested?.total()
				if(amount <= 0 || amount > SCRIP_BUNDLE_LIMIT)
					alert("Choose a positive amount up to [SCRIP_BUNDLE_LIMIT / SCRIP_PER_THRONE] Thrones.")
				else if(authenticated_account && amount > 0)
					//create an entry in the account transaction log
					if(authenticated_account.withdraw(amount, "Credit withdrawal", machine_id))
						playsound(src, 'sound/machines/chime.ogg', 50, 1)
						spawn_ewallet(amount, src.loc, Adjacent(usr) ? usr : null)
					else
						to_chat(usr, "[icon2html(src, usr)][SPAN_WARNING("You don't have enough funds to do that!")]")
			if("withdrawal", "coins")
				var/coins = choice == "coins"
				var/datum/scrip_balance/requested = scrip_input(href_list["funds_amount"])
				if(!requested || (coins && requested.cents))
					to_chat(usr, SPAN_WARNING("Enter a Scrip amount or a whole number of Thrones."))
				else if(dispense(coins ? requested.whole * SCRIP_PER_THRONE : requested.total(), coins, usr))
					playsound(loc, 'sound/items/metalboots_drop.ogg', 50, 1)
				else
					to_chat(usr, SPAN_WARNING("Withdrawal refused. Check your balance and the cash remaining in this terminal."))
			if("balance_statement")
				if(authenticated_account)
					var/obj/item/paper/R = new(src.loc)
					R.SetName("Account balance: [authenticated_account.owner_name]")
					R.info = "<b>Creditorium Account Statement</b><br><br>"
					R.info += "<i>Account holder:</i> [authenticated_account.owner_name]<br>"
					R.info += "<i>Account number:</i> [authenticated_account.account_number]<br>"
					R.info += "<i>Balance:</i> <span class='balance'>[authenticated_account.balance.thrones()] Thrones</span><br>"
					R.info += "<i>Date and time:</i> [stationtime2text()], [stationdate2text()]<br><br>"
					R.info += "<i>Service terminal ID:</i> [machine_id]<br>"

					//stamp the paper
					var/image/stampoverlay = image('icons/obj/bureaucracy.dmi')
					stampoverlay.icon_state = "paper_stamp-boss"
					if(!R.stamped)
						R.stamped = new
					R.stamped += /obj/item/stamp
					R.AddOverlays(stampoverlay)
					R.stamps += "<HR><i>This paper has been stamped by the creditorium terminal.</i>"

				if(prob(50))
					playsound(loc, 'sound/items/polaroid1.ogg', 50, 1)
				else
					playsound(loc, 'sound/items/polaroid2.ogg', 50, 1)
			if ("print_transaction")
				if(authenticated_account)
					var/obj/item/paper/R = new(src.loc)
					R.SetName("Transaction logs: [authenticated_account.owner_name]")
					R.info = "<b>Transaction logs</b><br>"
					R.info += "<i>Account holder:</i> [authenticated_account.owner_name]<br>"
					R.info += "<i>Account number:</i> [authenticated_account.account_number]<br>"
					R.info += "<i>Date and time:</i> [stationtime2text()], [stationdate2text()]<br><br>"
					R.info += "<i>Service terminal ID:</i> [machine_id]<br>"
					R.info += "<table border=1 style='width:100%'>"
					R.info += "<tr>"
					R.info += "<td><b>Date</b></td>"
					R.info += "<td><b>Time</b></td>"
					R.info += "<td><b>Target</b></td>"
					R.info += "<td><b>Purpose</b></td>"
					R.info += "<td><b>Value</b></td>"
					R.info += "<td><b>Source terminal ID</b></td>"
					R.info += "</tr>"
					for(var/datum/transaction/T in authenticated_account.history_page(history_page))
						R.info += "<tr>"
						R.info += "<td>[T.date]</td>"
						R.info += "<td>[T.time]</td>"
						R.info += "<td>[T.get_target_name()]</td>"
						R.info += "<td>[T.purpose]</td>"
						R.info += "<td>[T.display_amount(authenticated_account)]</td>"
						R.info += "<td>[T.get_source_name()]</td>"
						R.info += "</tr>"
					R.info += "</table>"

					//stamp the paper
					var/image/stampoverlay = image('icons/obj/bureaucracy.dmi')
					stampoverlay.icon_state = "paper_stamp-boss"
					if(!R.stamped)
						R.stamped = new
					R.stamped += /obj/item/stamp
					R.AddOverlays(stampoverlay)
					R.stamps += "<HR><i>This paper has been stamped by the creditorium terminal.</i>"

				if(prob(50))
					playsound(loc, 'sound/items/polaroid1.ogg', 50, 1)
				else
					playsound(loc, 'sound/items/polaroid2.ogg', 50, 1)

			if("insert_card")
				if(!Adjacent(usr))
					return
				if(!held_card)
					//this might happen if the user had the browser window open when somebody emagged it
					if(emagged > 0)
						to_chat(usr, "[icon2html(src, usr)] [SPAN_WARNING("The Creditorium card reader rejected your ID because this machine has been sabotaged!")]")
					else
						var/obj/item/I = usr.get_active_hand()
						if (istype(I, /obj/item/card/id))
							if(!usr.unEquip(I, src))
								return
							end_session()
							held_card = I
				else
					release_held_id(usr)
			if("logout")
				end_session()

	interact(usr)

/obj/machinery/creditorium/proc/scan_user(mob/living/carbon/human/human_user as mob)
	if(!authenticated_account)
		var/obj/item/card/id/I = human_user.GetIdCard()
		if(istype(I))
			return I

// put the currently held id on the ground or in the hand of the user
/obj/machinery/creditorium/proc/release_held_id(mob/living/carbon/human/human_user as mob)
	if(!held_card)
		return

	held_card.dropInto(loc)
	end_session()

	if(ishuman(human_user) && !human_user.get_active_hand())
		human_user.put_in_hands(held_card)
	held_card = null


/obj/machinery/creditorium/proc/spawn_ewallet(sum, loc, mob/living/carbon/human/human_user as mob)
	var/obj/item/spacecash/ewallet/E = new /obj/item/spacecash/ewallet(loc)
	if(ishuman(human_user) && !human_user.get_active_hand())
		human_user.put_in_hands(E)
	E.worth = sum
	E.owner_name = authenticated_account.owner_name
