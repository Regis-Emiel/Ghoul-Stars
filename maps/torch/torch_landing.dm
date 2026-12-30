#define DAUNTLESS_BURNS 30
#define DAUNTLESS_BURN_LOAD 3
#define DAUNTLESS_NOZZLE_THRUST 0.2
#define DAUNTLESS_BRAKING_THRUST 18
#define DAUNTLESS_PLASMA_LIMIT 96

/obj/overmap/visitable/ship/torch
	var/datum/dauntless_landing/landing
	var/landing_sequence = 0
	var/grounded = FALSE
	var/next_landing_alarm = 0

/datum/dauntless_landing
	var/obj/overmap/visitable/sector/exoplanet/planet
	var/obj/machinery/computer/ship/helm/helm
	var/mob/living/carbon/human/pilot
	var/obj/item/card/id/torch/gold/badge
	var/crash
	var/deadline
	var/list/exposed_areas = list()
	var/list/hull_areas
	var/burns_left = DAUNTLESS_BURNS
	var/next_burn = 0
	var/total_thrust = 0
	var/list/plant_sites = list()
	var/list/distant_plants = list()

/obj/overmap/visitable/ship/torch/can_burn()
	return !landing && !grounded && ..()

/obj/overmap/visitable/ship/torch/unhalt()
	if(!grounded && !landing)
		return ..()

/obj/machinery/computer/ship/helm/proc/bridge_ship()
	RETURN_TYPE(/obj/overmap/visitable/ship/torch)
	if(istype(linked, /obj/overmap/visitable/ship/torch) && istype(get_area(src), /area/bridge) && linked.check_ownership(src))
		return linked

/obj/machinery/computer/ship/helm/proc/landing_badge(mob/living/carbon/human/user)
	if(!istype(user))
		return
	for(var/obj/item/holder in list(user.wear_id, user.get_active_hand(), user.get_inactive_hand()))
		var/obj/item/card/id/torch/gold/card = holder.GetIdCard()
		if(istype(card) && card.ship_credential)
			return card

/obj/overmap/visitable/ship/torch/proc/landing_target()
	if(!in_open_space() || !is_still() || interdicted_until || grounded || pending_step)
		return
	for(var/obj/machinery/computer/ship/helm/H in consoles)
		if(H.linked == src && H.autopilot)
			return
	var/obj/overmap/visitable/sector/exoplanet/planet = locate() in loc
	if(planet?.can_land_dauntless(src))
		return planet

// A heavily pressurised nozzle cannot substitute for the whole bank. Eighteen of the 24 at full output suffice.
/obj/overmap/visitable/ship/torch/proc/landing_thrust(fire = FALSE)
	. = 0
	var/sounded = FALSE
	for(var/datum/ship_engine/gas_thruster/E in engines)
		var/obj/machinery/atmospherics/unary/engine/N = E.nozzle
		if(!N || N.thrust_limit <= 0 || !N.is_on())
			continue
		var/thrust
		if(fire)
			var/load = DAUNTLESS_BURN_LOAD
			while(load > 1 && (!N.check_fuel(load) || N.can_use_power_oneoff(N.charge_per_burn * load) > 0))
				load--
			thrust = N.burn(sounded, load)
			if(thrust > 0)
				sounded = TRUE
			thrust = min(thrust, DAUNTLESS_NOZZLE_THRUST * load / DAUNTLESS_BURN_LOAD)
		else
			thrust = N.preview_burn(DAUNTLESS_BURN_LOAD)
		. += min(thrust / DAUNTLESS_NOZZLE_THRUST, N.thrust_limit)

/datum/dauntless_landing/proc/authorized(obj/overmap/visitable/ship/torch/ship)
	if(QDELETED(helm) || QDELETED(pilot) || QDELETED(badge) || QDELETED(planet) || QDELETED(ship))
		return FALSE
	if(helm.bridge_ship() != ship)
		return FALSE
	// Only issuing the order requires the pilot to be at the helm.
	if(ship.landing != src)
		if(!helm.Adjacent(pilot) || helm.CanUseTopic(pilot) != STATUS_INTERACTIVE)
			return FALSE
	else if(helm.inoperable(MACHINE_STAT_NOSCREEN | MACHINE_STAT_NOINPUT) || world.time < helm.controls_locked_until || !pilot.can_operate_machine(helm) || pilot.shared_nano_interaction() != STATUS_INTERACTIVE)
		return FALSE
	return helm.allowed(pilot) && helm.landing_badge(pilot) == badge && ship.landing_target() == planet

/obj/machinery/computer/ship/helm/proc/request_landing(mob/user, state, crash)
	var/obj/overmap/visitable/ship/torch/ship = bridge_ship()
	if(!ship || ship.landing || ship.grounded || !can_steer(user) || !allowed(user))
		return
	var/obj/item/card/id/torch/gold/badge = landing_badge(user)
	if(!badge)
		to_chat(user, SPAN_WARNING("Landing requires the Rogue Trader's authorisation. Wear or hold their original ID."))
		return
	var/obj/overmap/visitable/sector/exoplanet/planet = ship.landing_target()
	if(!planet)
		to_chat(user, SPAN_WARNING("Stop over a planet, disengage autopilot and wait for any interdiction to clear."))
		return

	var/mode = crash ? "Crash landing" : "Controlled landing"
	var/cost = crash ? "The engines will burn what they can. Expect internal explosions. The less thrust we have, the worse the impact." : "Each of the [DAUNTLESS_BURNS] braking burns will draw [DAUNTLESS_BURN_LOAD] times the usual fuel and power. Maintain the equivalent of [DAUNTLESS_BRAKING_THRUST] full nozzles. Insufficient thrust will cause a crash and internal explosions."
	if(world.time >= ship.next_landing_alarm)
		ship.next_landing_alarm = world.time + 5 SECONDS
		visible_message(SPAN_DANGER("\The [src] sounds an alarm. [mode] selected on [planet]. [cost] The Dauntless will be grounded permanently. Anyone outside will be incinerated. Plasma will flood breached compartments."))
		playsound(src, crash ? 'sound/machines/warning-buzzer.ogg' : 'sound/machines/twobeep.ogg', 75, FALSE)
	if(!crash && ship.landing_thrust() < DAUNTLESS_BRAKING_THRUST)
		to_chat(user, SPAN_WARNING("Insufficient braking thrust. Maintain the equivalent of [DAUNTLESS_BRAKING_THRUST] full nozzles. Check power, propellant and throttle."))
		return

	var/datum/dauntless_landing/order = new
	order.helm = src
	order.pilot = user
	order.badge = badge
	order.planet = planet
	order.crash = crash
	var/sequence = ship.landing_sequence
	var/datum/console_prompt/prompt = new(src, user, state)
	var/list/questions = list(
		"[mode] on [planet]. Proceed under the Rogue Trader's authority?",
		"[cost] Anyone outside will be incinerated. Plasma will flood breached compartments. Accept these consequences?",
		"The Dauntless will never lift off again. You may leave the helm. Keep the same ID worn or in hand. Anyone can abort at either bridge helm for 90 seconds. Start the countdown?"
	)
	for(var/i = 1 to 3)
		var/confirm = i == 3 ? "Start countdown" : "Continue"
		if(alert(user, questions[i], "[mode] ([i]/3)", "Cancel", confirm) != confirm)
			return
		if(!prompt.valid() || ship.landing_sequence != sequence || !can_steer(user) || !order.authorized(ship))
			to_chat(user, SPAN_WARNING("Landing order cancelled. Check the helm, position and authorisation."))
			return
	ship.start_landing(order)
	add_fingerprint(user)

/obj/overmap/visitable/ship/torch/proc/start_landing(datum/dauntless_landing/order)
	if(landing || !order.authorized(src))
		return
	if(!order.crash && landing_thrust() < DAUNTLESS_BRAKING_THRUST)
		to_chat(order.pilot, SPAN_WARNING("Insufficient braking thrust. Landing cancelled."))
		return
	landing = order
	landing_sequence++
	// Only cache area references while the order can still be cancelled.
	order.hull_areas = get_areas() - SSshuttle.shuttle_areas
	order.deadline = world.time + 90 SECONDS
	for(var/obj/machinery/computer/ship/helm/H in consoles)
		if(H.linked == src && H.current_operator)
			H.set_operator(null, TRUE)
	var/mode = order.crash ? "crash landing" : "controlled landing"
	var/warning = order.crash ? "Expect internal explosions." : "Loss of braking thrust will cause a crash."
	priority_announcement.Announce("[order.pilot] has ordered a [mode] on [order.planet]. [warning] The Dauntless will be grounded permanently. Get inside and seal all hull breaches. Anyone outside during descent will be incinerated. Plasma will flood breached compartments. Anyone can abort within 90 seconds by using either helm on the bridge.", "Dauntless landing order", 'sound/misc/redalert1.ogg', zlevels = map_z)
	log_and_message_admins("ordered a [mode] on [order.planet].", order.pilot)
	for(var/seconds in list(60, 30, 10, 0))
		addtimer(new Callback(src, PROC_REF(landing_countdown), order, seconds), (90 - seconds) SECONDS)

/obj/machinery/computer/ship/helm/proc/abort_landing(mob/user)
	var/obj/overmap/visitable/ship/torch/ship = bridge_ship()
	if(!ship?.landing?.deadline || world.time >= ship.landing.deadline || !isliving(user) || !Adjacent(user) || user.incapacitated())
		return FALSE
	add_fingerprint(user)
	log_and_message_admins("aborted the Dauntless landing at [src].", user)
	ship.cancel_landing("[user] countermanded the order at the bridge.")
	return TRUE

/obj/overmap/visitable/ship/torch/proc/cancel_landing(reason)
	if(!landing?.deadline)
		return
	cancel_separation(landing)
	landing = null
	if(halted)
		unhalt()
	priority_announcement.Announce(reason, "Dauntless landing aborted", 'sound/machines/twobeep.ogg', zlevels = map_z)

/obj/overmap/visitable/ship/torch/proc/landing_countdown(datum/dauntless_landing/order, seconds)
	if(!order || order != landing || !order.deadline)
		return
	if(!order.authorized(src) || (!order.crash && landing_thrust() < DAUNTLESS_BRAKING_THRUST))
		cancel_landing("Helm, authorisation, position or braking checks failed.")
		return
	if(!seconds && world.time < order.deadline)
		addtimer(new Callback(src, PROC_REF(landing_countdown), order, 0), order.deadline - world.time)
		return
	if(seconds)
		var/remaining = ceil((order.deadline - world.time) / (1 SECOND))
		if(remaining > 0)
			priority_announcement.Announce("[remaining] seconds to [order.crash ? "crash landing" : "controlled descent"]. Get inside and clear breached compartments. Use either bridge helm to abort.", "Dauntless landing order", zlevels = map_z)
		return
	if(visitor_lift_busy() && world.time < order.deadline + 30 SECONDS)
		addtimer(new Callback(src, PROC_REF(landing_countdown), order, 0), 1 SECOND)
		return
	var/cleared = release_escorts(operation = order)
	if(landing != order || !order.deadline)
		return
	if(!order.authorized(src) || (!order.crash && landing_thrust() < DAUNTLESS_BRAKING_THRUST))
		cancel_landing("Helm, authorisation, position or braking checks failed.")
		return
	if(!cleared)
		cancel_landing("A vessel alongside cannot clear the hull safely. Check its flight path and cargo lift.")
		return
	order.deadline = null
	halt()
	priority_announcement.Announce("Descent has begun. The order can no longer be countermanded. [order.crash ? "Brace for impact!" : "Firing braking thrusters."]", "Dauntless", zlevels = map_z)
	order.begin_entry(src)
	if(!order.planet.convert_dauntless_exterior(src))
		order.end_entry()
		landing = null
		unhalt()
		priority_announcement.Announce("Surface approach failed. The ship remains in orbit.", "Dauntless", zlevels = map_z)
		message_admins("Dauntless exterior conversion failed on [order.planet].")
		return
	grounded = TRUE
	forceMove(order.planet)
	cut_engines()
	landing = null
	priority_announcement.Announce("The Dauntless has [order.crash ? "crash landed" : "landed"] on [order.planet]. Lift-off is impossible.", "Dauntless", zlevels = map_z)
	order.planet.plant_landing_sites(order.plant_sites)
	var/fraction = order.braking_fraction()
	var/impacts = 0
	if(order.crash)
		order.injure_occupants(src, fraction)
		impacts = landing_damage(fraction)
	log_and_message_admins("The Dauntless [order.crash ? "crashed" : "landed"] on [order.planet] with [round(fraction * 100)]% braking and [impacts] internal explosions.", null)
	return impacts

/datum/dauntless_landing/proc/braking_fraction()
	return clamp(total_thrust / (DAUNTLESS_BRAKING_THRUST * DAUNTLESS_BURNS), 0, 1)

// Run due burns between terrain batches. Never catch up by firing twice in a tick.
/obj/overmap/visitable/ship/torch/proc/landing_burn(datum/dauntless_landing/order)
	var/thrust = landing_thrust(TRUE)
	order.total_thrust += thrust
	order.next_burn = world.time + burn_delay
	order.burns_left--
	if(!thrust && order.crash)
		order.burns_left = 0
	if(!order.burns_left)
		order.crash = order.crash || order.braking_fraction() < 1
		if(order.crash)
			priority_announcement.Announce("Uncontrolled descent. Brace for impact and stand by for hull breaches!", "Dauntless", 'sound/effects/siren.ogg', zlevels = map_z)

/datum/dauntless_landing/proc/watch_exterior(area/A)
	if(A in exposed_areas)
		return
	exposed_areas += A
	GLOB.entered_event.register(A, src, PROC_REF(exterior_entered))

/datum/dauntless_landing/proc/exterior_entered(area/A, mob/living/M)
	if(!istype(M) || M.stat == DEAD || (M.status_flags & GODMODE))
		return
	var/obj/overmap/visitable/ship/torch/ship = map_sectors["[get_z(M)]"]
	if(istype(ship) && ship.landing == src && !deadline)
		M.dust()

/datum/dauntless_landing/proc/clear_exterior()
	// Include disconnected characters and occupants of containers on the hull.
	for(var/mob/living/M in GLOB.alive_mobs.Copy())
		var/area/A = get_area(M)
		if(A?.area_flags & AREA_FLAG_EXTERNAL)
			exterior_entered(A, M)

/datum/dauntless_landing/proc/begin_entry(obj/overmap/visitable/ship/torch/ship)
	var/list/breaches = list()
	for(var/area/A in hull_areas)
		if(A.area_flags & AREA_FLAG_EXTERNAL)
			watch_exterior(A)
			continue
		for(var/turf/space/T in A)
			if((T.z in ship.map_z) && length(breaches) < DAUNTLESS_PLASMA_LIMIT)
				breaches += T
	// Space can span several sectors and have its origin on another level.
	for(var/area/space/A)
		watch_exterior(A)
	clear_exterior()
	if(length(breaches))
		spread_plasma(breaches)

/datum/dauntless_landing/proc/end_entry()
	clear_exterior()
	for(var/area/A in exposed_areas)
		GLOB.entered_event.unregister(A, src, PROC_REF(exterior_entered))
	exposed_areas.Cut()

// Advance one front for the whole ship. A closed door stops the next wave.
/datum/dauntless_landing/proc/spread_plasma(list/front)
	set waitfor = FALSE
	var/list/visited = front.Copy()
	for(var/turf/T in front)
		if(!T.turf_fire)
			new /obj/turf_fire/landing_plasma(T)
	for(var/step = 1 to 8)
		sleep(0.5 SECONDS)
		var/list/next = list()
		for(var/turf/T in front)
			if(!istype(T.turf_fire, /obj/turf_fire/landing_plasma))
				continue
			for(var/direction in GLOB.cardinal)
				if(length(visited) >= DAUNTLESS_PLASMA_LIMIT)
					return
				var/turf/simulated/floor/F = get_step(T, direction)
				if(!istype(F) || F.density || F.turf_fire || (F in visited) || !(F.loc in hull_areas))
					continue
				var/area/A = F.loc
				if((A.area_flags & AREA_FLAG_EXTERNAL) || ((T.c_airblock(F) | F.c_airblock(T)) & AIR_BLOCKED))
					continue
				visited += F
				next += F
				new /obj/turf_fire/landing_plasma(F)
		if(!length(next))
			break
		front = next

// Re-entry plasma burns briefly even in vacuum. Don't seed atmospheric fires across the surface.
/obj/turf_fire/landing_plasma
	name = "plasma fire"
	color = COLOR_LIGHT_CYAN
	interact_with_atmos = FALSE
	fire_power = 30

/obj/turf_fire/landing_plasma/Process()
	var/turf/T = loc
	if(!istype(T) || T.density || fire_power <= 0)
		qdel(src)
		return
	for(var/mob/living/M in T)
		burn_occupant(M)
	fire_power -= 4
	if(fire_power <= 0)
		qdel(src)
	else
		UpdateFireState()

/obj/turf_fire/landing_plasma/Crossed(atom/movable/mover)
	if(isliving(mover))
		burn_occupant(mover)

/obj/turf_fire/landing_plasma/proc/burn_occupant(mob/living/M)
	if(M.stat != DEAD && !(M.status_flags & GODMODE))
		M.apply_damage(12, DAMAGE_BURN, null, DAMAGE_FLAG_LASER | DAMAGE_FLAG_DISPERSED, src, silent = TRUE)

/datum/dauntless_landing/proc/injure_occupants(obj/overmap/visitable/ship/torch/ship, fraction)
	// Snapshot before yielding so moving between decks cannot spare or hit someone twice.
	var/list/occupants = list()
	for(var/mob/living/M in GLOB.alive_mobs)
		if((get_z(M) in ship.map_z) && (get_area(M) in hull_areas))
			occupants[M] = M.buckled ? 0.5 : 1
	var/damage = 15 + round(20 * (1 - fraction))
	var/hits = 0
	for(var/mob/living/M in occupants)
		if(QDELETED(M) || M.stat == DEAD || (M.status_flags & GODMODE))
			continue
		M.take_overall_damage(damage * occupants[M], 0)
		if(++hits % 4 == 0)
			sleep(1)
		else
			CHECK_TICK

/obj/overmap/visitable/ship/torch/proc/landing_damage(fraction)
	// Spread the impacts across the lower decks, away from the bridge and drive.
	var/list/sites = list(
		locate(72, 102, 1), locate(99, 122, 2), locate(66, 86, 3), locate(89, 91, 4),
		locate(108, 104, 1), locate(52, 109, 2), locate(95, 104, 3), locate(79, 121, 4),
		locate(64, 118, 1), locate(75, 90, 2), locate(106, 84, 3), locate(66, 102, 4),
		locate(90, 88, 1), locate(106, 100, 2), locate(57, 112, 3), locate(105, 113, 4),
		locate(105, 117, 1), locate(66, 105, 2)
	)
	. = 0
	var/count = 6 + round(12 * (1 - clamp(fraction, 0, 1)) + 0.5)
	for(var/i = 1 to length(sites))
		if(. >= count)
			break
		var/turf/site = sites[i]
		if(!site || !(site.z in map_z))
			continue
		for(var/turf/simulated/floor/T in (list(site) + range(2, site)))
			if(istype(T, /turf/simulated/floor/exoplanet) || (!istype(T.loc, /area/maintenance) && !istype(T.loc, /area/hallway)))
				continue
			explosion(T, fraction >= 0.5 ? 2 : 3, EX_ACT_HEAVY, adminlog = FALSE, z_transfer = 0, severity_cap = EX_ACT_HEAVY)
			.++
			sleep(1 SECOND)
			break

#undef DAUNTLESS_PLASMA_LIMIT
#undef DAUNTLESS_BRAKING_THRUST
#undef DAUNTLESS_NOZZLE_THRUST
#undef DAUNTLESS_BURN_LOAD
#undef DAUNTLESS_BURNS
