//This file was auto-corrected by findeclaration.exe on 25.5.2012 20:42:32

/obj/item/tank/jetpack
	name = "jetpack (empty)"
	desc = "The O'Neill Manufacturing VMU-12-U is a tank-based maneuvering pack that uses compressed gas for propulsion in zero-gravity areas. Use with caution."
	icon = 'icons/obj/jetpacks.dmi'
	icon_state = "jetpack"
	gauge_icon = null
	w_class = ITEM_SIZE_HUGE
	tank_size = TANK_SIZE_HUGE
	item_state = "jetpack"
	distribute_pressure = ONE_ATMOSPHERE*O2STANDARD
	var/on = 0.0
	var/stabilization_on = 0
	var/volume_rate = 500              //Needed for borg jetpack transfer
	action_button_name = "Toggle Jetpack"

/obj/item/tank/jetpack/examine(mob/living/user)
	. = ..()
	if(air_contents.total_moles < 5)
		to_chat(user, SPAN_DANGER("The meter on \the [src] indicates you are almost out of gas!"))
		playsound(src.loc, 'sound/effects/caution.ogg', 50, 1, -6)

/obj/item/tank/jetpack/verb/toggle_rockets()
	set name = "Toggle Jetpack Stabilization"
	set category = "Actions"
	src.stabilization_on = !( src.stabilization_on )
	to_chat(usr, "You toggle the stabilization [stabilization_on? "on":"off"].")

/obj/item/tank/jetpack/verb/toggle()
	set name = "Toggle Jetpack"
	set category = "Actions"

	on = !on
	if(on)
		icon_state = "[icon_state]-on"
	else
		icon_state = initial(icon_state)

	if (ismob(usr))
		var/mob/M = usr
		M.update_inv_back()
		M.update_action_buttons()

	to_chat(usr, "You toggle the thrusters [on? "on":"off"].")
	playsound(src.loc, 'sound/effects/turret/open.wav', 50, 1, -6)

/obj/item/tank/jetpack/proc/allow_thrust(num, mob/living/user)
	if(!(src.on))
		return 0
	if((num < 0.005 || src.air_contents.total_moles < num))
		return 0

	var/datum/gas_mixture/G = remove_air(num)

	if(G?.total_moles >= 0.005)
		qdel(G)
		user?.jet_exhaust()
		return 1

	qdel(G)

/obj/item/tank/jetpack/ui_action_click(mob/living/user)
	toggle()


/obj/item/tank/jetpack/void
	name = "void maneuvering unit"
	desc = "An ancient model of a zero-gravity propulsion unit, used by the first pioneers of human space travel. Surprisingly reliable."
	icon_state = "jetpack-void"
	item_state =  "jetpack-void"
	starting_pressure = list(GAS_OXYGEN = 7*ONE_ATMOSPHERE)

/obj/item/tank/jetpack/oxygen
	name = "jetpack (oxygen)"
	desc = "The O'Neill Manufacturing VMU-15-O is a tank-based propulsion unit that uses compressed oxygen for moving in zero-gravity areas. Use with caution."
	icon_state = "jetpack"
	item_state = "jetpack"
	starting_pressure = list(GAS_OXYGEN = 7*ONE_ATMOSPHERE)

/obj/item/tank/jetpack/carbondioxide
	name = "jetpack (carbon dioxide)"
	desc = "The O'Neill Manufacturing VMU-11-C is a tank-based propulsion unit that utilizes compressed carbon dioxide for moving in zero-gravity areas. <span class='danger'>The label on the side indicates it should not be used as a source for internals.</span>"
	distribute_pressure = 0
	icon_state = "jetpack-black"
	item_state =  "jetpack-black"
	starting_pressure = list(GAS_CO2 = 7*ONE_ATMOSPHERE)

/obj/item/tank/jetpack/rig
	name = "jetpack"
	var/obj/item/rig/holder

/obj/item/tank/jetpack/rig/allow_thrust(num, mob/living/user as mob)

	if(!(src.on))
		return 0

	if(!istype(holder) || !holder.air_supply)
		return 0

	var/obj/item/tank/pressure_vessel = holder.air_supply

	if((num < 0.005 || pressure_vessel.air_contents.total_moles < num))
		return 0

	var/datum/gas_mixture/G = pressure_vessel.remove_air(num)

	if(G?.total_moles >= 0.005)
		qdel(G)
		user?.jet_exhaust()
		return 1
	qdel(G)

// Compressed air for propulsion only. One hundred impulses per mole.
#define SUIT_JET_CAPACITY 1000

/obj/item/clothing/suit
	var/jet_charge = SUIT_JET_CAPACITY

/obj/item/clothing/suit/proc/has_suit_jets()
	return FALSE

/obj/item/clothing/suit/space/has_suit_jets()
	return TRUE

/obj/item/clothing/suit/armor/has_suit_jets()
	return !!power_armour_grade

/obj/item/clothing/suit/examine(mob/user, distance)
	. = ..()
	if(has_suit_jets() && distance <= 2)
		to_chat(user, SPAN_NOTICE("Thruster air at [round(100 * jet_charge / SUIT_JET_CAPACITY, 0.1)]%. Use a spare air or oxygen tank on the suit to refill it. The thrusters have a separate supply from your breathing gear."))

/obj/item/clothing/suit/use_tool(obj/item/tool, mob/living/user, list/click_params)
	if(istype(tool, /obj/item/tank) && has_suit_jets())
		return refill_jets(tool, user)
	return ..()

/obj/item/clothing/suit/proc/refill_jets(obj/item/tank/tank, mob/living/user)
	if(!has_suit_jets() || QDELETED(tank) || tank != user.get_active_hand() || !user.use_sanity_check(src, tank))
		return TRUE
	var/mob/living/carbon/C = user
	if(istype(C) && C.internal == tank)
		to_chat(user, SPAN_WARNING("Disconnect your breathing supply first."))
		return TRUE
	if(jet_charge >= SUIT_JET_CAPACITY)
		to_chat(user, SPAN_NOTICE("The thruster reserve is full."))
		return TRUE
	var/datum/gas_mixture/air = tank.air_contents
	if(!air || air.total_moles < 0.01 || istype(tank, /obj/item/tank/scrubber))
		to_chat(user, SPAN_WARNING("There is no usable air in \the [tank]."))
		return TRUE
	for(var/gas in air.gas)
		if(gas != GAS_OXYGEN && gas != GAS_NITROGEN && air.gas[gas] > 0)
			to_chat(user, SPAN_WARNING("The coupling rejects the gas mixture."))
			return TRUE
	var/amount = min(SUIT_JET_CAPACITY - jet_charge, round(air.total_moles * 100))
	var/datum/gas_mixture/transfer = tank.remove_air_ratio(amount / (100 * air.total_moles))
	if(!transfer)
		return TRUE
	jet_charge += min(amount, round(transfer.total_moles * 100, 1))
	qdel(transfer)
	to_chat(user, SPAN_NOTICE("You fill the thruster reserve to [round(100 * jet_charge / SUIT_JET_CAPACITY, 0.1)]%."))
	return TRUE

/mob/living/carbon/human
	var/datum/action/suit_jets/suit_jets

/mob/living/carbon/human/proc/update_suit_jets()
	var/obj/item/clothing/suit/S = wear_suit
	if(suit_jets && suit_jets.target != S)
		QDEL_NULL(suit_jets)
	if(!suit_jets && istype(S) && S.has_suit_jets())
		suit_jets = new(S)
		suit_jets.Grant(src)

/datum/action/suit_jets
	name = "Toggle Suit Jetpack"
	action_type = AB_INNATE
	button_overlay_icon = 'icons/obj/jetpacks.dmi'
	button_icon_state = "jetpack"
	var/on = FALSE
	var/stabilization_on = TRUE
	var/last_burn = -1

/datum/action/suit_jets/Grant(mob/living/T)
	..()
	T.verbs |= /mob/living/carbon/human/proc/toggle_suit_jets
	T.verbs |= /mob/living/carbon/human/proc/toggle_suit_stabilization

/datum/action/suit_jets/Remove(mob/living/T)
	T.verbs -= /mob/living/carbon/human/proc/toggle_suit_jets
	T.verbs -= /mob/living/carbon/human/proc/toggle_suit_stabilization
	on = FALSE
	return ..()

/datum/action/suit_jets/Checks()
	var/mob/living/carbon/human/H = owner
	return istype(H) && !QDELETED(target) && H.wear_suit == target && target.loc == H && !H.incapacitated() && !H.restrained()

/datum/action/suit_jets/Activate()
	if(usr != owner || !Checks())
		return
	var/obj/item/clothing/suit/S = target
	if(!on && !S.jet_charge)
		to_chat(owner, SPAN_WARNING("The thruster reserve is empty."))
		return
	set_thrust(!on)
	to_chat(owner, SPAN_NOTICE("Suit thrusters [on ? "on" : "off"]. Air remaining [round(100 * S.jet_charge / SUIT_JET_CAPACITY, 0.1)]%."))

/datum/action/suit_jets/proc/set_thrust(enabled)
	on = enabled
	button_icon_state = on ? "jetpack-on" : "jetpack"
	background_icon_state = on ? "bg_spell" : "bg_default"
	button?.UpdateIcon()

/mob/living/carbon/human/proc/toggle_suit_jets()
	set name = "Toggle Suit Jetpack"
	set category = "Actions"
	suit_jets?.Activate()

/mob/living/carbon/human/proc/toggle_suit_stabilization()
	set name = "Toggle Suit Jetpack Stabilization"
	set category = "Actions"
	if(usr != src || !suit_jets?.Checks())
		return
	suit_jets.stabilization_on = !suit_jets.stabilization_on
	to_chat(src, SPAN_NOTICE("Suit jetpack stabilization [suit_jets.stabilization_on ? "on" : "off"]."))

/datum/action/suit_jets/proc/thrust(mob/living/carbon/human/H, moving)
	if(!on || (!moving && !stabilization_on) || owner != H || QDELETED(target) || target != H.wear_suit || target.loc != H)
		return FALSE
	var/obj/item/clothing/suit/S = target
	if(!S.jet_charge)
		set_thrust(FALSE)
		return FALSE
	// Movement and the drift check for the same step share a pulse.
	if(last_burn != world.time)
		last_burn = world.time
		S.jet_charge--
		H.jet_exhaust()
		if(!S.jet_charge)
			set_thrust(FALSE)
			to_chat(H, SPAN_WARNING("Your suit thrusters run out of air!"))
		else if(S.jet_charge == SUIT_JET_CAPACITY / 10)
			to_chat(H, SPAN_WARNING("Your suit thrusters have 10% air left."))
	return TRUE

#undef SUIT_JET_CAPACITY

/mob/living/var/next_jet_exhaust = 0

/mob/living/proc/jet_exhaust()
	if(world.time < next_jet_exhaust || !istype(loc, /turf/space))
		return
	next_jet_exhaust = world.time + 0.5 SECONDS
	var/obj/effect/steam/puff = new(loc)
	puff.mouse_opacity = 0
	puff.alpha = 45
	puff.transform = matrix().Scale(0.45)
	animate(puff, alpha = 0, time = 3)
	QDEL_IN(puff, 3)
