/obj/item/flamethrower
	name = "Promethium Flamer"
	desc = "A flamer that projects a stream of burning promethium."
	icon = 'icons/obj/weapons/flamethrower.dmi'
	icon_state = "flamethrowerbase"
	item_state = "flamethrower_0"
	obj_flags = OBJ_FLAG_CONDUCTIBLE
	force = 23.0
	throwforce = 10.0
	throw_speed = 1
	throw_range = 5
	w_class = ITEM_SIZE_LARGE
	origin_tech = list(TECH_COMBAT = 1)
	matter = list(MATERIAL_STEEL = 500)
	var/complete = FALSE
	var/status = 0
	var/lit = 0	//on or off
	var/operating = 0//cooldown
	var/turf/previousturf = null
	var/obj/item/weldingtool/weldtool = null
	var/obj/item/device/assembly/igniter/igniter = null
	var/obj/item/reagent_containers/beaker = null
	var/range = 4
	var/max_beaker = ITEM_SIZE_SMALL


/obj/item/flamethrower/examine(mob/user)
	. = ..()
	if (beaker)
		if (beaker.reagents)
			to_chat(user, SPAN_NOTICE("The loaded [beaker.name] has about [beaker.reagents.total_volume] unit\s left."))
		else
			to_chat(user, SPAN_NOTICE("The loaded [beaker.name] is empty."))
	else
		to_chat(user, SPAN_NOTICE("\The [src] has no fuel container loaded!."))

	if (lit)
		to_chat(user, SPAN_WARNING("\The [src] is lit!"))


/obj/item/flamethrower/Destroy()
	QDEL_NULL(weldtool)
	QDEL_NULL(igniter)
	QDEL_NULL(beaker)
	. = ..()

/obj/item/flamethrower/Process()
	if(!lit)
		STOP_PROCESSING(SSobj, src)
		return null
	else if (!beaker || beaker.reagents.total_volume == 0)
		visible_message(SPAN_WARNING("\The [src] sputters and goes out!"))
		playsound(loc, 'sound/items/welderdeactivate.ogg', 50, TRUE)
		STOP_PROCESSING(SSobj,src)
		set_light(0)
		lit = FALSE
		update_icon()
	var/turf/location = loc
	if(ismob(location))
		var/mob/M = location
		if (M.IsHolding(src))
			location = M.loc
	if(isturf(location)) //start a fire if possible
		location.hotspot_expose(700, 2)
	return


/obj/item/flamethrower/on_update_icon()
	ClearOverlays()
	if(igniter)
		AddOverlays("+igniter[status]")
	if(beaker)
		AddOverlays("+ptank")
	if(lit)
		AddOverlays("+lit")
		item_state = "flamethrower_1"
	else
		item_state = "flamethrower_0"
	return

/obj/item/flamethrower/afterattack(atom/target, mob/user, proximity)
	// Make sure our user is still holding us
	if(user.a_intent == I_HELP) //don't shoot if we're on help intent
		to_chat(user, SPAN_WARNING("You refrain from firing \the [src] as your intent is set to help."))
		return
	var/turf/target_turf = get_turf(target)
	if(target_turf)
		var/turflist = getline(user, target_turf)
		flame_turf(turflist)

/obj/item/flamethrower/attack_hand(mob/user)
	if(user.get_inactive_hand() == src)
		if(beaker && CanPhysicallyInteract(user))
			user.put_in_hands(beaker)
			beaker = null
			to_chat(user, SPAN_NOTICE("You remove the fuel container from [src]!"))
			update_icon()
	else
		return ..()

/obj/item/flamethrower/use_tool(obj/item/W, mob/living/user, list/click_params)
	if (isWrench(W) && !status && !complete)
		if(weldtool)
			weldtool.dropInto(loc)
			weldtool = null
		if(igniter)
			igniter.dropInto(loc)
			igniter = null
		if(beaker)
			beaker.dropInto(loc)
			beaker = null
		new /obj/item/stack/material/rods(get_turf(src))
		qdel(src)
		return TRUE

	if(isScrewdriver(W) && igniter && !lit && !complete)
		status = !status
		to_chat(user, SPAN_NOTICE("\The [igniter] is now [status ? "secured" : "unsecured"]!"))
		update_icon()
		return TRUE

	if(isigniter(W))
		var/obj/item/device/assembly/igniter/I = W
		if (I.secured)
			USE_FEEDBACK_FAILURE("The igniter is secured!")
			return TRUE
		if (igniter)
			USE_FEEDBACK_FAILURE("\The [src] already has an igniter.")
			return TRUE
		if(!user.unEquip(I, src))
			FEEDBACK_UNEQUIP_FAILURE(user, I)
			return TRUE
		igniter = I
		update_icon()
		return TRUE

	if (istype(W, /obj/item/reagent_containers) && W.is_open_container() && (W.w_class <= max_beaker))
		if(user.unEquip(W, src))
			if(beaker)
				beaker.forceMove(get_turf(src))
				to_chat(user, SPAN_NOTICE("You swap the fuel container in \the [src]!"))
			beaker = W
			update_icon()
		return TRUE

	return ..()


/obj/item/flamethrower/attack_self(mob/user as mob)
	toggle_igniter(user)

/obj/item/flamethrower/proc/toggle_igniter(mob/user)
	if(!beaker || beaker.reagents.total_volume == 0)
		to_chat(user, SPAN_NOTICE("There isn't enough fuel!"))
		return
	if(!status)
		to_chat(user,SPAN_NOTICE("Secure the igniter first!"))
		return
	to_chat(user, SPAN_NOTICE("You [lit ? "extinguish" : "ignite"] [src]!"))
	lit = !lit
	if(lit)
		playsound(loc, 'sound/items/welderactivate.ogg', 50, TRUE)
		START_PROCESSING(SSobj, src)
	else
		playsound(loc, 'sound/items/welderdeactivate.ogg', 50, TRUE)
		STOP_PROCESSING(SSobj,src)
	if(lit)
		set_light(2.5, 0.7, l_color = COLOR_ORANGE)
	else
		set_light(0)

	update_icon()

#define REQUIRED_POWER_TO_FIRE_FLAMETHROWER 10
#define FLAMETHROWER_POWER_MULTIPLIER 1.5
#define FLAMETHROWER_RELEASE_AMOUNT 5

/obj/item/flamethrower/proc/flame_turf(list/turflist)
	if(!beaker)
		return
	if(!lit || operating)	return

	var/size = length(turflist)
	if (!size)
		return
	LIST_RESIZE(turflist, min(size, range))

	var/power = 0
	var/datum/reagents/beaker_reagents = beaker.reagents
	var/datum/reagents/my_fraction = new(beaker_reagents.maximum_volume, src)
	beaker_reagents.trans_to_holder(my_fraction, FLAMETHROWER_RELEASE_AMOUNT * length(turflist), safety = TRUE)
	var/fire_colour = null
	var/highest_amount = 0
	for(var/datum/reagent/R in beaker_reagents.reagent_list)
		power += R.accelerant_quality * FLAMETHROWER_POWER_MULTIPLIER //Flamethrowers inflate flammability compared to a pool of fuel
		if(R.volume > highest_amount && R.accelerant_quality > 0)
			highest_amount = R.volume
			fire_colour = R.fire_colour

	if(power < REQUIRED_POWER_TO_FIRE_FLAMETHROWER)
		audible_message(SPAN_DANGER("\The [src] sputters."))
		playsound(src, 'sound/weapons/guns/flamethrower_empty.ogg', 50, TRUE, -3)
		return
	playsound(src, pick('sound/weapons/guns/flamethrower1.ogg','sound/weapons/guns/flamethrower2.ogg','sound/weapons/guns/flamethrower3.ogg' ), 50, TRUE, -3)

	operating = TRUE //anti-spam tool, is unset when the flame projectile goes away
	for(var/turf/T in turflist)
		if(T.density || istype(T, /turf/space))
			break
		if(!previousturf && length(turflist)>1)
			previousturf = get_turf(src)
			continue	//so we don't burn the tile we be standin on
		if(previousturf && (!T.CanPass(null, previousturf, 0,0) || !previousturf.CanPass(null, T, 0,0)))
			break
		previousturf = T

		//Consume part of our fuel to create a fire spot
		T.IgniteTurf(power / length(turflist), fire_colour)
		T.hotspot_expose((power*3) + 380,500)
		my_fraction.remove_any(FLAMETHROWER_RELEASE_AMOUNT)
		sleep(1)
	previousturf = null
	operating = FALSE
	if(beaker) //In the event we earlied out that means some fuel goes back into tank
		if(my_fraction.total_volume > 0)
			my_fraction.trans_to_holder(beaker_reagents, my_fraction.total_volume, safety = TRUE)
	QDEL_NULL(my_fraction)

#undef REQUIRED_POWER_TO_FIRE_FLAMETHROWER
#undef FLAMETHROWER_POWER_MULTIPLIER

/obj/item/flamethrower/full
	icon = 'icons/obj/weapons/flamethrower_new.dmi'
	item_state = "prebuilt_flamethrower_0"
	complete = TRUE

	item_icons = list(
		slot_l_hand_str = 'icons/obj/weapons/flamethrower_new.dmi',
		slot_r_hand_str = 'icons/obj/weapons/flamethrower_new.dmi',
		)

	item_state_slots = list(
		slot_l_hand_str = "humanoid body-slot_l_hand_0",
		slot_r_hand_str = "humanoid body-slot_r_hand_0",
		)

/obj/item/flamethrower/full/on_update_icon()
	..()
	item_state_slots[slot_l_hand_str] = "humanoid body-slot_l_hand_[lit]"
	item_state_slots[slot_r_hand_str] = "humanoid body-slot_r_hand_[lit]"

/obj/item/flamethrower/full/Initialize()
	. = ..()
	weldtool = new /obj/item/weldingtool(src)
	weldtool.status = 0
	igniter = new /obj/item/device/assembly/igniter(src)
	igniter.secured = 0
	status = 1
	update_icon()

/obj/item/flamethrower/full/loaded/Initialize()
	beaker = new /obj/item/reagent_containers/glass/beaker/insulated/large(src)
	beaker.reagents.add_reagent(/datum/reagent/napalm, 120)
	. = ..()

// Promethium is metered in short pulses. Only worn tanks feed the weapon.
/obj/item/clothing/suit/promethium_tank
	name = "promethium feed tank"
	desc = "A pressure flask and quick-release harness. Wear it on your belt, over your uniform or clipped to armour to feed a flamer."
	icon = 'icons/obj/guns/40k.dmi'
	icon_state = "flamer_tank"
	item_state = "flamethrower-tank_back"
	item_icons = list(
		slot_wear_suit_str = 'icons/mob/onmob/back.dmi',
		slot_belt_str = 'icons/mob/onmob/back.dmi',
		slot_s_store_str = 'icons/mob/onmob/back.dmi'
	)
	item_state_slots = list(slot_l_hand_str = "oxygen", slot_r_hand_str = "oxygen")
	slot_flags = SLOT_BELT | SLOT_OCLOTHING
	body_parts_covered = 0
	w_class = ITEM_SIZE_NORMAL
	var/fuel = 12
	var/requires_power_armour = FALSE

/obj/item/clothing/suit/promethium_tank/astartes
	name = "Astartes promethium feed tank"
	desc = "A high-capacity pressure flask with rigid mounting lugs for the suit storage hardpoint of power armour."
	slot_flags = 0
	w_class = ITEM_SIZE_LARGE
	fuel = 24
	requires_power_armour = TRUE

/obj/item/clothing/suit/promethium_tank/astartes/mob_can_equip(mob/living/carbon/human/H, slot, disable_warning = FALSE, force = FALSE)
	if(slot == slot_s_store && (!istype(H) || !H.power_armour))
		if(!disable_warning && H)
			to_chat(H, SPAN_WARNING("This tank requires a power armour mount."))
		return FALSE
	return ..()

/obj/item/clothing/suit/promethium_tank/examine(mob/user, distance)
	. = ..()
	if(distance <= 1)
		to_chat(user, SPAN_NOTICE("The gauge reads [fuel]/[initial(fuel)] measures of promethium."))

/obj/item/gun/flamer
	name = "militarum flamer"
	default_quality = QUALITY_AVERAGE
	desc = "An infantry flamer that washes a short stretch of ground in burning promethium. The jet spreads on impact. A worn feed tank supplies the burner before the internal flask."
	icon = 'icons/obj/guns/40k.dmi'
	icon_state = "flamer_mag"
	item_state = "flamer"
	item_icons = list(
		slot_l_hand_str = 'icons/mob/onmob/items/lefthand_guns.dmi',
		slot_r_hand_str = 'icons/mob/onmob/items/righthand_guns.dmi',
		slot_s_store_str = 'icons/mob/onmob/onmob_back.dmi'
	)
	wielded_item_state = "flamer-wielded"
	slot_flags = 0
	one_hand_penalty = 6
	fire_sound = 'sound/warhammer/flamer.ogg'
	fire_sound_text = "roaring flames"
	can_autofire = TRUE
	fire_delay = 5
	var/fuel = 6
	var/fuel_cost = 1
	var/jet_type = /obj/item/projectile/promethium

/obj/item/gun/flamer/kitchen
	name = "kitchen flamer"
	desc = "A cut-down Militarum flamer with a narrow burner and a fixed regulator."
	can_autofire = FALSE
	fire_delay = 10
	jet_type = /obj/item/projectile/promethium/kitchen

/obj/item/gun/flamer/astartes
	name = "astartes heavy flamer"
	default_quality = QUALITY_AVERAGE
	desc = "A massive twin-feed burner built for power-armoured hands. Its three-tile-wide jet consumes at least two measures of promethium per discharge."
	icon = 'icons/map_project/port/promethium.dmi'
	icon_state = "astartes"
	w_class = ITEM_SIZE_HUGE
	oversized_grip = TRUE
	str_requirement = 1
	one_hand_penalty = 10
	fuel = 8
	fuel_cost = 2
	jet_type = /obj/item/projectile/promethium/heavy

/obj/item/gun/flamer/proc/feed_tanks(mob/living/carbon/human/H)
	. = list()
	if(!istype(H) || !H.IsHolding(src))
		return
	for(var/obj/item/clothing/suit/promethium_tank/tank in list(H.s_store, H.belt, H.wear_suit))
		if(tank.requires_power_armour && (tank != H.s_store || !H.power_armour))
			continue
		if(tank.fuel > 0)
			. |= tank

/obj/item/gun/flamer/examine(mob/user, distance)
	. = ..()
	if(distance <= 1)
		var/available = 0
		for(var/obj/item/clothing/suit/promethium_tank/tank in feed_tanks(user))
			available += tank.fuel
		if(jet_type == /obj/item/projectile/promethium/kitchen)
			to_chat(user, SPAN_NOTICE("Internal reserve: [fuel]/[initial(fuel)]. External supply: [available]. The jet reaches two tiles and chars raw meat on contact."))
			return
		to_chat(user, SPAN_NOTICE("Internal reserve: [fuel]/[initial(fuel)]. External supply: [available]. It costs [fuel_cost] up close, plus one measure past two tiles and another past four."))

/obj/item/gun/flamer/proc/draw_fuel(mob/user, amount)
	var/list/tanks = feed_tanks(user)
	var/available = fuel
	for(var/obj/item/clothing/suit/promethium_tank/tank in tanks)
		available += tank.fuel
	if(amount <= 0 || available < amount)
		return FALSE
	for(var/obj/item/clothing/suit/promethium_tank/tank in tanks)
		var/drawn = min(tank.fuel, amount)
		tank.fuel -= drawn
		amount -= drawn
		if(!tank.fuel)
			to_chat(user, SPAN_WARNING("The [tank.name] runs dry."))
		if(!amount)
			return TRUE
	fuel -= amount
	return TRUE

/obj/item/gun/flamer/consume_next_projectile(mob/living/user)
	if(draw_fuel(user || loc, fuel_cost))
		return new jet_type(src)

/obj/item/gun/flamer/process_point_blank()
	// Restraints cannot increase the pressure in the burner.
	return

/obj/item/gun/flamer/handle_suicide(mob/living/user)
	Fire(user, user, pointblank = TRUE)

/obj/item/projectile/promethium
	name = "jet of burning promethium"
	damage = 34
	damage_type = DAMAGE_BURN
	damage_flags = DAMAGE_FLAG_LASER
	armor_penetration = 16
	var/wide_jet = FALSE
	var/splash = TRUE
	var/jet_length = 6
	var/ignition_stacks = 8

/obj/item/projectile/promethium/kitchen
	damage = 10
	armor_penetration = 10
	jet_length = 2
	ignition_stacks = 1
	splash = FALSE

/obj/item/projectile/promethium/kitchen/burn_tile(turf/T, list/struck)
	..()
	for(var/obj/item/reagent_containers/food/snacks/food in T)
		if(istype(food, /obj/item/reagent_containers/food/snacks/meat) || istype(food, /obj/item/reagent_containers/food/snacks/rawcutlet))
			food.char_meat()

/obj/item/projectile/promethium/heavy
	damage = 37
	armor_penetration = 15
	wide_jet = TRUE
	jet_length = 7
	ignition_stacks = 10

/obj/item/projectile/promethium/proc/shield_exposure(mob/living/carbon/human/H)
	// A shared jet cannot be reflected or deleted by one target.
	var/exposure = 1
	for(var/obj/item/shield/shield in list(H.l_hand, H.r_hand))
		if(shield.handle_shield(H, damage, src, firer, BP_CHEST, name))
			if(istype(shield, /obj/item/shield/energy))
				return 0
			exposure = 0.5
	var/obj/item/clothing/suit/armor/astartes/terminator/shielded/suit = H.wear_suit
	if(istype(suit) && suit.intercept_projectile(H, name))
		return 0
	return exposure

/obj/item/projectile/promethium/proc/scorch(mob/living/victim, pressure = rand(armor_penetration - 10, armor_penetration))
	if(QDELETED(victim) || victim.stat == DEAD || (victim.status_flags & GODMODE))
		return
	if(firer)
		admin_attack_log(firer, victim, "Sprayed with promethium.", "Was sprayed with promethium.", "sprayed promethium at")
	var/exposure = ishuman(victim) ? shield_exposure(victim) : 1
	if(!exposure)
		return
	var/list/impact = list()
	// Intact Mk VII stops 48 points before AP. Only the highest pressure rolls leak through.
	victim.apply_damage(damage * exposure, damage_type, BP_CHEST, damage_flags, src, pressure, silent = TRUE, pact_source = firer, hit_result = impact)
	if(QDELETED(victim) || victim.stat == DEAD || impact["blocked"] >= 1)
		return
	victim.adjust_fire_stacks(ignition_stacks * exposure * (1 - impact["blocked"]))
	victim.IgniteMob()

/obj/item/projectile/promethium/proc/open_edge(turf/A, turf/B)
	return B && !B.density && !(SSair.air_blocked(A, B) & AIR_BLOCKED)

/obj/item/projectile/promethium/proc/can_spray(turf/A, turf/B)
	if(A.x == B.x || A.y == B.y)
		return open_edge(A, B)
	// A diagonal needs an open route around at least one side of the corner.
	var/turf/side = locate(A.x, B.y, A.z)
	if(open_edge(A, side) && open_edge(side, B))
		return TRUE
	side = locate(B.x, A.y, A.z)
	return open_edge(A, side) && open_edge(side, B)

/obj/item/projectile/promethium/launch_from_gun(atom/target, mob/user, obj/item/gun/flamer/launcher, target_zone, x_offset = 0, y_offset = 0)
	var/turf/start = get_turf(user)
	var/turf/aim = get_turf(target)
	if(!istype(launcher) || !start || !aim || start.z != aim.z)
		qdel(src)
		return 1
	firer = user
	shot_from = launcher.name
	return launch_jet(start, aim, launcher, x_offset, y_offset)

/obj/item/projectile/promethium/proc/launch_jet(turf/start, turf/aim, obj/item/gun/flamer/launcher = null, x_offset = 0, y_offset = 0)
	starting = start
	if(start == aim)
		burn_tile(start, list())
		qdel(src)
		return 0

	var/spread = get_dist(start, aim) > 2 ? clamp(round(dispersion, 1), 0, 1) : 0
	var/dx = aim.x - start.x + x_offset + rand(-spread, spread)
	var/dy = aim.y - start.y + y_offset + rand(-spread, spread)
	var/distance = max(abs(dx), abs(dy))
	var/list/path = list()
	var/turf/previous = start
	for(var/i in 1 to min(jet_length, distance))
		var/turf/next = locate(start.x + round(dx * i / distance, 1), start.y + round(dy * i / distance, 1), start.z)
		if(!next || !can_spray(previous, next))
			break
		if(launcher && (i == 3 || i == 5) && !launcher.draw_fuel(firer, 1))
			break
		path += next
		previous = next
	// Widen perpendicular to the dominant axis so diagonal streams have no gaps.
	var/side_dir = wide_jet ? (abs(dx) >= abs(dy) ? NORTH : EAST) : 0
	propagate(start, path, side_dir)
	return 0

/obj/item/projectile/promethium/proc/propagate(turf/start, list/path, side_dir)
	set waitfor = FALSE
	var/list/struck = list()
	var/turf/centre = start
	var/list/covered = list(start)
	var/list/flanks = side_dir ? list(side_dir, turn(side_dir, 180)) : null
	for(var/i in 1 to length(path))
		var/turf/next = path[i]
		if(i > 1 && i % 2)
			sleep(1)
		if(QDELETED(src))
			return
		if(i > 2 && !can_spray(centre, next))
			break
		centre = next
		covered += centre
		burn_tile(centre, struck)
		for(var/side in flanks)
			var/turf/flank = get_step(centre, side)
			if(flank && open_edge(centre, flank))
				covered += flank
				burn_tile(flank, struck)

	if(splash && centre != start)
		for(var/dir in GLOB.alldirs)
			var/turf/edge = get_step(centre, dir)
			if(edge && !(edge in covered) && can_spray(centre, edge))
				burn_tile(edge, struck)
	qdel(src)

/obj/item/projectile/promethium/proc/burn_tile(turf/T, list/struck)
	for(var/obj/structure/living_flesh/F in T)
		F.damage_health(damage, DAMAGE_FIRE)
	new /obj/temporary(T, 5, 'icons/effects/fire.dmi', "red_2")
	for(var/mob/living/victim in T)
		if(victim in struck)
			continue
		struck += victim
		scorch(victim)
