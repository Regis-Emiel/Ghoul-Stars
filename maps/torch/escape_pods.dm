/obj/shuttle_landmark/escape_pod/wreck
	name = "Wreck"
	flags = SLANDMARK_FLAG_AUTOSET

/obj/shuttle_landmark/escape_pod/wreck/Initialize(mapload, pod_tag)
	landmark_tag = "[pod_tag]_wreck"
	return ..()

/datum/shuttle/autodock/ferry/escape_pod/torchpod
	var/obj/overmap/visitable/sector/exoplanet/destination_planet
	var/static/next_departure = 0
	var/static/next_impact = 0

/datum/shuttle/autodock/ferry/escape_pod/torchpod/proc/nearest_planet()
	var/turf/origin = get_turf(map_sectors["[current_location.z]"])
	var/best_distance = INFINITY
	for(var/key in map_sectors)
		var/obj/overmap/visitable/sector/exoplanet/planet = map_sectors[key]
		if(!istype(planet) || !length(planet.map_z) || planet.z != GLOB.using_map.overmap_z)
			continue
		var/distance = origin ? GLOB.using_map.overmap_distance(planet.x - origin.x, planet.y - origin.y) : 0
		if(distance < best_distance)
			best_distance = distance
			. = planet

/datum/shuttle/autodock/ferry/escape_pod/torchpod/process_launch()
	// SSshuttle retries the next ready berth on its next pass.
	if(world.time < next_departure)
		return
	next_departure = world.time + 2 SECONDS
	var/obj/overmap/visitable/sector/exoplanet/planet = nearest_planet()
	playsound(current_location, sound_takeoff, 100, TRUE)
	if(!departure_check() || !attempt_move(waypoint_offsite))
		process_state = IDLE_STATE
		in_use = null
		return
	destination_planet = planet
	process_state = IDLE_STATE
	moving_status = SHUTTLE_INTRANSIT
	arrive_time = world.time + 45 SECONDS
	addtimer(new Callback(src, PROC_REF(impact)), arrive_time - world.time)

/datum/shuttle/autodock/ferry/escape_pod/torchpod/proc/clear_impact(turf/anchor)
	// A normal shuttle move deletes everything under the hull. Check every tile first.
	var/turf/start = get_turf(current_location)
	for(var/area/compartment in shuttle_area)
		for(var/turf/tile in compartment)
			var/turf/ground = locate(anchor.x + tile.x - start.x, anchor.y + tile.y - start.y, anchor.z)
			if(!ground || ground.loc != anchor.loc || !ground.pod_landing_site() || (locate(/obj/shuttle_landmark) in ground))
				return FALSE
			if(locate(/obj/machinery/door/airlock) in tile)
				for(var/side in GLOB.cardinal)
					if(get_area(get_step(tile, side)) == compartment)
						continue
					var/turf/exit_tile = get_step(ground, side)
					if(!exit_tile?.pod_landing_site())
						return FALSE
	return TRUE

/datum/shuttle/autodock/ferry/escape_pod/torchpod/proc/find_impact()
	var/obj/overmap/visitable/sector/exoplanet/planet = destination_planet
	var/margin = TRANSITIONEDGE + 11
	if(QDELETED(planet) || !length(planet.map_z) || min(planet.maxx, planet.maxy) <= 2 * margin)
		return
	var/turf/fallback
	var/turf/exposed
	for(var/attempt = 1 to 100)
		if(!(attempt % 8))
			CHECK_TICK
		var/turf/site = locate(rand(margin, planet.maxx - margin), rand(margin, planet.maxy - margin), pick(planet.map_z))
		if(!site?.orbital_target() || (locate(/obj/shuttle_landmark) in site))
			continue
		if(!site.pod_landing_site())
			if(!exposed && !(locate(/mob/living) in site) && !(locate(/obj/machinery) in site))
				exposed = site
			continue
		if(!fallback)
			fallback = site
		if(clear_impact(site))
			return site
	if(fallback?.pod_landing_site())
		return fallback
	if(exposed?.orbital_target() && !(locate(/mob/living) in exposed) && !(locate(/obj/machinery) in exposed))
		return exposed

/datum/shuttle/autodock/ferry/escape_pod/torchpod/proc/impact()
	if(moving_status != SHUTTLE_INTRANSIT || current_location != waypoint_offsite)
		return
	// Timers can come due together after a stall.
	if(world.time < next_impact)
		addtimer(new Callback(src, PROC_REF(impact)), next_impact - world.time)
		return
	var/reservation = world.time + 2 SECONDS
	next_impact = reservation
	var/turf/site = find_impact()
	// A search can yield to the master controller on a crowded surface.
	if(next_impact != reservation)
		addtimer(new Callback(src, PROC_REF(impact)), max(1, next_impact - world.time))
		return
	next_impact = world.time + 2 SECONDS
	resolve_impact(site, rand(1, 100))

/datum/shuttle/autodock/ferry/escape_pod/torchpod/proc/resolve_impact(turf/site, roll)
	moving_status = SHUTTLE_IDLE
	arrive_time = 0
	in_use = null
	next_location = null
	var/landed = FALSE
	if(site && clear_impact(site))
		var/obj/shuttle_landmark/escape_pod/wreck/point = new(site, dock_target)
		landed = attempt_move(point)
		if(landed)
			site = get_turf(point)

	var/area/cabin = shuttle_area[1]
	var/list/passengers = list()
	for(var/turf/tile in cabin)
		for(var/mob/living/passenger in tile.GetAllContents())
			passengers |= passenger
	if(landed)
		site = get_turf(locate(/obj/structure/bed/chair/shuttle) in cabin) || site
	if(!landed || roll <= 10)
		for(var/mob/living/passenger in passengers)
			if(passenger.stat != DEAD)
				passenger.death()
			if(!landed && site && !QDELETED(passenger))
				passenger.buckled?.unbuckle_mob()
				passenger.forceMove(site)
		explosion(site || get_turf(current_location), 4, EX_ACT_HEAVY, z_transfer = 0)
		return

	playsound(site, 'sound/effects/explosion1.ogg', 90, TRUE)
	for(var/mob/living/passenger in passengers)
		if(passenger.stat != DEAD)
			injure_passenger(passenger, roll)
	for(var/obj/machinery/door/airlock/hatch in cabin)
		hatch.autoclose = FALSE
		hatch.unlock(TRUE)
		hatch.open(TRUE)

/datum/shuttle/autodock/ferry/escape_pod/torchpod/proc/injure_passenger(mob/living/passenger, roll)
	var/damage
	switch(roll)
		if(11 to 30)
			damage = rand(125, 145)
		if(31 to 65)
			damage = rand(50, 75)
		else
			damage = rand(6, 16)
	if(ishuman(passenger))
		damage *= 1 - 0.05 * clamp(passenger.get_scaled_skill(SKILL_VIGOR) - SKILL_UNSKILLED, 0, 7)
	shake_camera(passenger, 8, 2)
	passenger.apply_damage(damage, DAMAGE_BRUTE, damage_flags = DAMAGE_FLAG_DISPERSED|DAMAGE_FLAG_EXPLODE, damage_scale = 1)
