// A chip records one round against this console. Only the payload goes planetside.
/obj/item/pod_chip
	name = "las turret pod chip"
	desc = "A gunnery chip bearing the serial number of a Kantrael sentry pod."
	icon = 'icons/obj/stock_parts.dmi'
	icon_state = "rom2"
	w_class = ITEM_SIZE_TINY
	var/pod_name = "Las Gun Turret Pod"
	var/gun_type = /obj/item/gun/energy/lasgun/kantrael

/obj/item/pod_chip/longlas
	name = "longlas turret pod chip"
	desc = "A gunnery chip for a single-shot longlas sentry."
	pod_name = "Longlas Gun Turret Pod"
	gun_type = /obj/item/gun/energy/longlas

/obj/item/pod_chip/stubber
	name = "heavy stubber turret pod chip"
	desc = "A gunnery chip for a heavy stubber sentry with an 8mm ammunition box."
	pod_name = "Heavy Stubber Gun Turret Pod"
	gun_type = /obj/item/gun/projectile/automatic/autogun/stubber

/obj/item/pod_chip/bolter
	name = "heavy bolter turret pod chip"
	desc = "A gunnery chip bearing the armoury seal of a heavy bolter sentry pod."
	pod_name = "Heavy Bolter Gun Turret Pod"
	gun_type = /obj/item/gun/projectile/automatic/boltrifle/belt

/obj/item/pod_chip/munitions
	name = "munitions pod chip"
	desc = "A gunnery chip for a sealed pod of ammunition, rations and field medical supplies."
	pod_name = "Munitions Pod"
	gun_type = null

/obj/item/pod_chip/examine(mob/user, distance)
	. = ..()
	to_chat(user, SPAN_NOTICE("Insert it into a gunnery console to load one [pod_name]."))

/obj/item/storage/box/autoinjectors/field
	name = "field injector kit"
	desc = "Seven single-use injectors in a waxed cardboard case."
	startswith = list(
		/obj/item/reagent_containers/hypospray/autoinjector/inaprovaline = 2,
		/obj/item/reagent_containers/hypospray/autoinjector/coagulant = 2,
		/obj/item/reagent_containers/hypospray/autoinjector/pain = 1,
		/obj/item/reagent_containers/hypospray/autoinjector/dexalin_plus = 1,
		/obj/item/reagent_containers/hypospray/autoinjector/detox = 1
	)

/proc/munitions_pod_manifest()
	return list(
		/obj/item/reagent_containers/food/snacks/pluto = 8,
		/obj/item/reagent_containers/food/drinks/cans/waterbottle = 8,
		/obj/item/cell/device/high/laspack = 8,
		/obj/item/ammo_magazine/autogun = 2,
		/obj/item/ammo_magazine/autogun/militarum = 2,
		/obj/item/ammo_magazine/autogunheavy = 2,
		/obj/item/storage/box/autoinjectors/field = 1,
		/obj/item/bodybag/cryobag = 1,
		/obj/item/grenade/frag/high_yield/krak/detpack = 1,
		/obj/item/grenade/frag = 4
	)

/proc/munitions_unit_cost(path)
	switch(path)
		if(/obj/item/bodybag/cryobag)
			return 900
		if(/obj/item/grenade/frag/high_yield/krak/detpack)
			return 300
		if(/obj/item/grenade/frag)
			return 120
	var/retail = merchant_retail_price(path)
	return isnull(retail) ? get_value(path) : scrip_round(retail / 1.5)

/obj/item/pod_chip/munitions/Value()
	var/list/manifest = munitions_pod_manifest()
	. = 0
	for(var/path in manifest)
		. += manifest[path] * munitions_unit_cost(path)

/obj/structure/closet/crate/warhammer/munitions_pod
	name = "munitions pod"
	desc = "An orbital supply canister. The heat shield has burnt away around the hatch."
	icon = 'icons/map_project/port/droppod_32x64.dmi'
	icon_state = "techpod_closed"
	icon_closed = "techpod_closed"
	icon_opened = "techpod_open"

/obj/structure/closet/crate/warhammer/munitions_pod/WillContain()
	return munitions_pod_manifest()

/obj/machinery/computer/ship/gunnery
	var/list/pod_loads = list()
	var/starting_pod
	var/last_drop
	var/weakref/ping_ref

/obj/machinery/computer/ship/gunnery/Initialize(mapload)
	. = ..()
	if(mapload && starting_pod)
		load_pod(starting_pod)

// One allowance per round. Ship-issued and salvaged pods have no purchase cap.
/obj/machinery/computer/ship/gunnery/proc/load_pod(payload, allowance)
	var/list/rounds = pod_loads[payload]
	if(!rounds)
		rounds = list()
		pod_loads[payload] = rounds
	rounds += list(allowance)

/obj/machinery/computer/ship/gunnery/use_tool(obj/item/tool, mob/living/user, list/click_params)
	if(!istype(tool, /obj/item/pod_chip) && !istype(tool, /obj/item/device/targeting_device))
		return ..()
	if(inoperable() || !user.Adjacent(src) || !CanPhysicallyInteract(user) || !allowed(user))
		to_chat(user, SPAN_WARNING("Gunnery controls unavailable. Check power and access."))
		return TRUE
	if(istype(tool, /obj/item/pod_chip))
		var/obj/item/pod_chip/chip = tool
		if(!user.unEquip(chip, src))
			return TRUE
		load_pod(chip.type, chip.vendor_value)
		to_chat(user, SPAN_NOTICE("Loaded one [chip.pod_name]. [length(pod_loads[chip.type])] aboard."))
		qdel(chip)
	else
		var/obj/item/device/targeting_device/device = tool
		device.console_ref = weakref(src)
		to_chat(user, SPAN_NOTICE("You link \the [device] to \the [src]."))
	return TRUE

/obj/machinery/computer/ship/gunnery/proc/pod_readout()
	var/list/rows = list()
	for(var/obj/item/pod_chip/chip as anything in pod_loads)
		rows += list(list("name" = initial(chip.pod_name), "count" = length(pod_loads[chip])))
	return rows

/obj/machinery/computer/ship/gunnery/proc/pod_in_range(obj/overmap/visitable/sector/exoplanet/planet)
	return !inoperable() && linked?.in_open_space() && linked.check_ownership(src) && planet && planet.z == linked.z && GLOB.using_map.overmap_distance(planet.x - linked.x, planet.y - linked.y) <= 1

/turf/proc/orbital_target()
	if(!istype(src, /turf/simulated/floor) || !istype(loc, /area/exoplanet) || !is_outside() || density || (loc in SSshuttle.shuttle_areas))
		return FALSE
	var/turf/above = GetAbove(src)
	while(above && isopenspace(above))
		above = GetAbove(above)
	if(above && !isspaceturf(above))
		return FALSE
	var/obj/overmap/visitable/sector/exoplanet/planet = planet_for_level(z)
	return planet && ((z in planet.map_z) || z == planet.demeter_surface || z == planet.dauntless_surface)

/turf/proc/pod_landing_site()
	if(!orbital_target() || istype(src, /turf/simulated/floor/exoplanet/water) || istype(src, /turf/simulated/floor/exoplanet/lava))
		return FALSE
	for(var/obj/O in src)
		if(O.density || istype(O, /obj/machinery))
			return FALSE
	for(var/mob/living/M in src)
		return FALSE
	return TRUE

/obj/item/device/targeting_device
	name = "targeting device"
	desc = "A brass dial sits beside the sight of this olive-drab rangefinder. The lens glows a dull red."
	icon = 'icons/map_project/port/orbital_designators.dmi'
	icon_state = "designator"
	item_state = "binoculars"
	item_icons = list(
		slot_l_hand_str = 'icons/map_project/port/field_hand_left.dmi',
		slot_r_hand_str = 'icons/map_project/port/field_hand_right.dmi'
	)
	w_class = ITEM_SIZE_SMALL
	slot_flags = SLOT_BELT
	item_flags = ITEM_FLAG_NO_BLUDGEON
	var/weakref/console_ref
	var/laser_dot = "red"
	var/laser_beam = "r_beam"

/obj/item/device/targeting_device/tau
	name = "marker light"
	desc = "A Tau rangefinder with a single blue lens recessed beneath an ochre casing."
	icon_state = "markerlight"
	laser_dot = "blue"
	laser_beam = "b_beam"

/obj/item/device/targeting_device/examine(mob/user, distance)
	. = ..()
	var/obj/machinery/computer/ship/gunnery/console = console_ref?.resolve()
	if(!console)
		to_chat(user, SPAN_NOTICE("Tap it against a gunnery console or a Super Heavy Cannonade to link it."))
	else
		to_chat(user, SPAN_NOTICE("Linked to \the [console] in [get_area(console)]. Point it at open ground on a planet and hold the beam steady for ten seconds. The ship must be in the same or an adjoining square."))

/obj/item/device/targeting_device/proc/has_lock(mob/living/user, turf/site, obj/machinery/computer/ship/gunnery/console)
	if(QDELETED(src) || QDELETED(user) || QDELETED(console) || console_ref?.resolve() != console || user.get_active_hand() != src)
		return FALSE
	return isturf(user.loc) && !user.blinded && !user.incapacitated() && !user.restrained() && site?.z == user.z && (site in view(7, user))

/obj/item/device/targeting_device/afterattack(atom/target, mob/living/user, proximity_flag, click_parameters)
	if(istype(target, /obj/machinery/computer/ship/gunnery) || istype(target, /obj/structure/ship_gun/heavy_cannon/cannonade))
		return
	var/obj/machinery/computer/ship/gunnery/console = console_ref?.resolve()
	if(!console)
		to_chat(user, SPAN_WARNING("Link \the [src] to a gunnery console or a Super Heavy Cannonade first."))
		return
	var/turf/site = get_turf(target)
	if(!has_lock(user, site, console) || !site.orbital_target())
		to_chat(user, SPAN_WARNING("Mark open ground on a planet."))
		return
	var/obj/overmap/visitable/ship/ship = console.linked
	if(!console.pod_in_range(planet_for_level(site.z)))
		to_chat(user, SPAN_WARNING("No signal from gunnery. Check console power and orbital range."))
		return
	if(console.current_ping())
		to_chat(user, SPAN_WARNING("Gunnery already has a live ping."))
		return
	user.face_atom(site)
	var/acquisition_time = 10 SECONDS
	var/datum/beam/beam = user.Beam(site, laser_beam, time = acquisition_time + 1 SECOND, maxdistance = 7)
	beam.visuals.alpha = 48
	var/obj/effect/pod_marker/mark = new(site)
	QDEL_IN(mark, acquisition_time + 1 SECOND)
	mark.icon_state = laser_dot
	playsound(src, 'sound/effects/scanbeep.ogg', 30, FALSE)
	var/datum/callback/check = new Callback(src, PROC_REF(has_lock), user, site, console)
	var/interrupted = do_after_detailed(user, acquisition_time, site, DO_PUBLIC_UNIQUE, continue_check = check)
	QDEL_NULL(beam)
	QDEL_NULL(mark)
	if(interrupted || !has_lock(user, site, console))
		to_chat(user, SPAN_WARNING("Target lock lost."))
		return FALSE
	var/obj/effect/pod_marker/target/ping = console.send_ping(site, ship, laser_dot, get_dir(user, site))
	if(!ping)
		to_chat(user, SPAN_WARNING("Gunnery did not receive the ping."))
		return FALSE
	to_chat(user, SPAN_NOTICE("Coordinates sent to gunnery for 30 seconds. [ping.grid]. Clear the area!"))
	return TRUE

/obj/effect/pod_marker
	name = "targeting laser"
	icon = 'icons/map_project/port/orbital_designators.dmi'
	icon_state = "red"
	layer = ABOVE_HUMAN_LAYER
	anchored = TRUE
	mouse_opacity = 0

/obj/effect/pod_marker/target
	var/weakref/ship_ref
	var/grid
	var/expires
	var/serial

/obj/machinery/computer/ship/gunnery/proc/current_ping()
	var/obj/effect/pod_marker/target/ping = ping_ref?.resolve()
	if(ping && world.time < ping.expires && ping.ship_ref.resolve() == linked)
		return ping

/obj/machinery/computer/ship/gunnery/proc/send_ping(turf/site, obj/overmap/visitable/ship/ship, dot, facing)
	if(!ship || ship != linked || current_ping() || !site?.orbital_target() || !pod_in_range(planet_for_level(site.z)))
		return
	var/static/next_serial = 0
	var/obj/overmap/visitable/sector/exoplanet/planet = planet_for_level(site.z)
	var/region = planet.surface_label(site.z)
	var/obj/effect/pod_marker/target/ping = new(site)
	ping.icon_state = dot
	ping.dir = facing
	ping.ship_ref = weakref(ship)
	ping.grid = "[planet] ([region]) - [site.x], [site.y]"
	ping.serial = ++next_serial
	ping.expires = world.time + 30 SECONDS
	ping_ref = weakref(ping)
	QDEL_IN(ping, 30 SECONDS)
	return ping

/obj/machinery/computer/ship/gunnery/proc/ping_readout()
	var/obj/effect/pod_marker/target/ping = current_ping()
	if(ping)
		return list("grid" = ping.grid, "seconds" = ceil((ping.expires - world.time) / (1 SECOND)), "serial" = ping.serial, "in_range" = pod_in_range(planet_for_level(ping.z)))

/obj/machinery/computer/ship/gunnery/proc/release_pod(serial, slot)
	var/obj/effect/pod_marker/target/ping = current_ping()
	if(!ping || ping.serial != serial || !isnum(slot) || slot != round(slot) || slot < 1 || slot > length(pod_loads))
		return FALSE
	var/obj/item/pod_chip/payload = pod_loads[slot]
	var/turf/site = get_turf(ping)
	if(!length(pod_loads[payload]) || !site?.pod_landing_site() || !pod_in_range(planet_for_level(site.z)))
		return FALSE
	// The cannon and the bridge share a single use of these coordinates.
	var/facing = ping.dir
	last_drop = "[initial(payload.pod_name)] at [ping.grid]"
	qdel(ping)
	var/list/rounds = pod_loads[payload]
	var/allowance = rounds[1]
	rounds.Cut(1, 2)
	var/gun_path = initial(payload.gun_type)
	if(gun_path)
		var/obj/item/gun/gun = new gun_path(site)
		if(!isnull(allowance))
			gun.allocate_resale(floor(allowance * (istype(gun, /obj/item/gun/projectile) ? 90 : 95)))
		var/obj/machinery/field_turret/sentry = mount_field_gun(site, gun, facing)
		if(!isnull(allowance))
			sentry.frame_resale = floor(allowance * 5)
		if(sentry.ballistic)
			sentry.pack = new(sentry)
			if(!isnull(allowance))
				sentry.pack.allocate_resale(floor(allowance * 5))
		sentry.icon = 'icons/map_project/port/turret_pods.dmi'
		sentry.desc = "A [sentry.name] mounted on the armoured hull of a drop pod."
		sentry.pixel_y = 192
		animate(sentry, pixel_y = 0, time = 6, easing = QUAD_EASING | EASE_IN)
	else
		var/obj/structure/closet/crate/warhammer/munitions_pod/supplies = new(site)
		if(!isnull(allowance))
			supplies.allocate_cargo(allowance)
		supplies.pixel_y = 192
		animate(supplies, pixel_y = 0, time = 6, easing = QUAD_EASING | EASE_IN)
	return TRUE

/obj/structure/closet/crate/warhammer/munitions_pod/proc/allocate_cargo(allowance)
	var/value = get_value(/obj/item/pod_chip/munitions)
	for(var/obj/item/supply in src)
		supply.allocate_resale(floor(allowance * 100 * munitions_unit_cost(supply.type) / value))
