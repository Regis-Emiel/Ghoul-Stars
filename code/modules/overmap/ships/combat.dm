/obj/overmap/visitable/ship
	var/list/incoming_fire
	var/list/gunnery_lanes
	var/next_interdiction = 0
	var/list/gunnery_decks

/obj/overmap/visitable/ship/proc/in_open_space()
	return !QDELETED(src) && !halted && isturf(loc) && z == GLOB.using_map.overmap_z && length(map_z)

/obj/overmap/visitable/ship/landable/in_open_space()
	if(status != SHIP_STATUS_OVERMAP || !landmark || !..())
		return FALSE
	var/datum/shuttle/craft = SSshuttle.shuttles[shuttle]
	return craft && craft.current_location == landmark && craft.moving_status != SHUTTLE_INTRANSIT

/obj/overmap/visitable/ship/proc/separate_vessel(obj/overmap/visitable/ship/target)
	if(!istype(target) || target == src || !in_open_space() || !target.in_open_space())
		return FALSE
	for(var/level in target.map_z)
		if(level in map_z)
			return FALSE
	return TRUE

/obj/overmap/visitable/ship/proc/in_combat_range(obj/overmap/visitable/ship/target)
	return separate_vessel(target) && GLOB.using_map.overmap_distance(x - target.x, y - target.y) <= 1 && detects_ship(target)

/obj/overmap/visitable/ship/proc/combat_contact_name(obj/overmap/visitable/ship/target)
	if(!target.requires_contact || target.instant_contact || (target.type in known_ships))
		return target.name
	for(var/obj/machinery/shipsensors/sensor in sensors)
		if(target in sensor.contact_datums)
			return target.name
	return target.unknown_id || "Unknown ship"

/obj/overmap/visitable/ship/proc/restart_seconds()
	return max(0, ceil((interdicted_until - world.time) / (1 SECOND)))

/obj/overmap/visitable/ship/proc/interdiction_cooldown()
	return max(0, ceil((next_interdiction - world.time) / (1 SECOND)))

/obj/overmap/visitable/ship/proc/cut_engines()
	var/list/running = list()
	for(var/datum/ship_engine/engine in engines)
		if(engine.enabled())
			running += engine
			engine.toggle()
	engines_state = FALSE
	return running

/obj/overmap/visitable/ship/proc/interdict()
	if(interdicted_until)
		return FALSE
	adjust_speed(-speed[1], -speed[2])
	var/list/running = cut_engines()
	interdicted_until = world.time + 1 MINUTE
	addtimer(new Callback(src, PROC_REF(restart_engines), running), 1 MINUTE)
	for(var/obj/machinery/computer/ship/helm/helm in consoles)
		helm.audible_message(SPAN_DANGER("An alarm sounds at \the [helm]. Engines interdicted for one minute!"))
	return TRUE

/obj/overmap/visitable/ship/landable/interdict()
	. = ..()
	if(!. || !landmark)
		return
	landmark.docking_locked_until = world.time + 2 MINUTES
	var/datum/shuttle/autodock/craft = SSshuttle.shuttles[shuttle]
	if(craft?.current_location == landmark && craft.is_launching())
		craft.cancel_launch()

/obj/overmap/visitable/ship/proc/restart_engines(list/running)
	interdicted_until = 0
	for(var/datum/ship_engine/engine in running)
		if(!QDELETED(engine) && (engine in engines))
			if(!engine.enabled())
				engine.toggle(TRUE)
			if(engine.enabled())
				engines_state = TRUE

/obj/overmap/visitable/ship/proc/beats_interdiction_defence(obj/overmap/visitable/ship/target, roll)
	return roll >= contest_dc(11 + target.last_pilot_skill + target.last_computer_skill - last_pilot_skill - last_computer_skill)

/obj/overmap/visitable/ship/proc/begin_interdiction(mob/user)
	if(interdicted_until || interdiction_cooldown())
		return FALSE
	if(!get_total_thrust())
		to_chat(user, SPAN_WARNING("Interdiction requires working engines."))
		return FALSE
	next_interdiction = world.time + 15 SECONDS
	record_helmsman(user)
	return TRUE

/obj/machinery/computer/ship/helm/proc/attempt_interdiction(mob/user, obj/overmap/visitable/ship/target)
	if(!can_steer(user) || !linked.separate_vessel(target) || !linked.detects_ship(target) || target.interdicted_until)
		return
	if(!linked.begin_interdiction(user))
		return
	if(!linked.in_combat_range(target))
		linked.cut_engines()
		to_chat(user, SPAN_WARNING("You missed the intercept. Your engines cut out and the ship coasts."))
		return
	if(!linked.beats_interdiction_defence(target, contest_roll()))
		linked.cut_engines()
		to_chat(user, SPAN_WARNING("Interdiction failed. Your engines cut out and the ship coasts."))
		return
	target.interdict()
	to_chat(user, SPAN_NOTICE("[linked.combat_contact_name(target)] has stopped. Its engines will restart in one minute."))

// A breach must leave the rest of the burst on course.
/datum/ship_fire_lanes
	var/level
	var/list/columns = list()
	var/list/rows = list()
	var/min_x = INFINITY
	var/min_y = INFINITY
	var/max_x = 0
	var/max_y = 0

/datum/ship_fire_lanes/proc/burst_lines(side, aimed, spread = (rand(1, 3) == 1))
	var/vertical = side == NORTH || side == SOUTH
	var/list/lanes = vertical ? columns : rows
	var/low = vertical ? min_x : min_y
	var/high = vertical ? max_x : max_y
	var/edge = TRANSITIONEDGE + 1
	var/limit = (vertical ? world.maxx : world.maxy) - edge
	var/lane
	if(aimed)
		lane = length(lanes) ? pick(lanes) : rand(low, high)
	else
		// A near miss can still catch an outlying fitting or a spacewalker.
		if(low > edge && (high >= limit || prob(50)))
			lane = rand(max(edge, low - 8), low - 1)
		else if(high < limit)
			lane = rand(high + 1, min(limit, high + 8))
		else
			return
	var/far_edge = (vertical ? world.maxy : world.maxx) - edge
	var/near = (side == NORTH || side == EAST) ? far_edge : edge
	var/far = near == edge ? far_edge : edge
	var/radius = spread ? 2 : 0
	var/list/lines = list()
	for(var/offset = -radius to radius)
		var/track = lane + offset
		if(track < edge || track > limit || (!aimed && (track in low to high)))
			continue
		var/turf/start = vertical ? locate(track, near, level) : locate(near, track, level)
		var/turf/aim = vertical ? locate(track, far, level) : locate(far, track, level)
		if(isspaceturf(start) && aim)
			lines += list(list(start, aim))
	return spread ? shuffle(lines, TRUE) : lines

/obj/overmap/visitable/ship/proc/gunnery_areas()
	return get_areas() - SSshuttle.shuttle_areas

/obj/overmap/visitable/ship/landable/gunnery_areas()
	return get_areas()

/obj/overmap/visitable/ship/proc/cache_gunnery_lanes()
	gunnery_lanes = list()
	for(var/area/deck in gunnery_areas())
		if(isspace(deck))
			continue
		for(var/turf/T in deck)
			if(isspaceturf(T) || isopenspace(T) || !(T.z in map_z))
				continue
			var/key = "[T.z]"
			var/datum/ship_fire_lanes/profile = gunnery_lanes[key]
			if(!profile)
				profile = new
				profile.level = T.z
				gunnery_lanes[key] = profile
			profile.min_x = min(profile.min_x, T.x)
			profile.min_y = min(profile.min_y, T.y)
			profile.max_x = max(profile.max_x, T.x)
			profile.max_y = max(profile.max_y, T.y)
			if(istype(T, /turf/simulated/wall))
				profile.columns |= T.x
				profile.rows |= T.y

/obj/overmap/visitable/ship/proc/gunnery_profile(deck_name)
	if(deck_name != "Any" && !gunnery_decks?[deck_name])
		return
	if(!gunnery_lanes)
		cache_gunnery_lanes()
	if(!length(gunnery_lanes))
		return
	var/key = deck_name == "Any" ? pick(gunnery_lanes) : "[gunnery_decks[deck_name]]"
	var/datum/ship_fire_lanes/profile = gunnery_lanes[key]
	if(profile && (profile.level in map_z) && map_sectors[key] == src)
		return profile

// All guns firing at the same ship share an approach for 30 seconds.
/obj/overmap/visitable/ship/proc/incoming_side(obj/overmap/visitable/ship/attacker)
	var/weakref/source = weakref(attacker)
	var/list/approach = incoming_fire?[source]
	if(!approach)
		approach = list("side" = pick(GLOB.cardinal), "until" = world.time + 30 SECONDS)
		LAZYSET(incoming_fire, source, approach)
	else if(world.time >= approach["until"])
		approach["side"] = pick(GLOB.cardinal - approach["side"])
		approach["until"] = world.time + 30 SECONDS
	return approach["side"]

/obj/overmap/visitable/ship/proc/gunnery_chance(gunnery, accuracy = 1)
	var/base_chance = clamp(65 + 7 * (gunnery - last_pilot_skill), 10, 95)
	return min(95, base_chance * accuracy)

GLOBAL_LIST_EMPTY(ship_guns)

/obj/structure/ship_gun
	name = "heavy bolter turret"
	desc = "A pair of belt-fed heavy bolters in a low armoured mount."
	icon = 'icons/map_project/port/naval_mounts.dmi'
	pixel_x = -16
	pixel_y = -16
	icon_state = "boltgun"
	anchored = TRUE
	density = TRUE
	health_max = 300
	var/id_tag
	var/capacity = 90
	var/rounds = 90
	var/next_shot = 0
	var/accuracy_multiplier = 1
	var/burst_size = 5
	var/burst_delay = 3
	var/burst_cooldown = 6 SECONDS
	var/firing = FALSE
	var/wall_damage_multiplier = 3.69
	var/muzzle_state = "muzzle_bullet"
	var/fire_sound = "bolt_heavy"
	var/list/reloads

/obj/structure/ship_gun/Initialize()
	. = ..()
	GLOB.ship_guns += src

/obj/structure/ship_gun/Destroy()
	GLOB.ship_guns -= src
	QDEL_NULL_LIST(reloads)
	return ..()

/obj/structure/ship_gun/on_death()
	qdel(src)

/obj/structure/ship_gun/examine(mob/user)
	. = ..()
	if(Adjacent(user))
		to_chat(user, SPAN_NOTICE("The counter reads [ammunition()]/[capacity]."))
		to_chat(user, SPAN_NOTICE(reload_hint()))

/obj/structure/ship_gun/proc/reload_hint()
	return "Feed loose 34 mm heavy bolts or a 34 mm belt box into the turret."

/obj/structure/ship_gun/proc/ammunition()
	return rounds

/obj/structure/ship_gun/proc/accepts_round(obj/item/ammo_casing/round)
	return istype(round, /obj/item/ammo_casing/bolter/astartes/heavy) && round.caliber == CALIBER_BOLT_HEAVY && !QDELETED(round.BB) && rounds < capacity

/obj/structure/ship_gun/use_tool(obj/item/tool, mob/living/user, list/click_params)
	var/loaded = 0
	if(istype(tool, /obj/item/ammo_casing))
		var/obj/item/ammo_casing/round = tool
		if(accepts_round(round) && user.unEquip(round, src))
			LAZYADD(reloads, round)
			rounds++
			loaded++
	else if(istype(tool, /obj/item/ammo_magazine))
		var/obj/item/ammo_magazine/mag = tool
		for(var/obj/item/ammo_casing/round in mag.stored_ammo.Copy())
			if(!accepts_round(round))
				continue
			mag.stored_ammo -= round
			round.forceMove(src)
			LAZYADD(reloads, round)
			rounds++
			loaded++
		if(loaded)
			if(istype(mag, /obj/item/ammo_magazine/handful))
				var/obj/item/ammo_magazine/handful/stack = mag
				stack.update_or_discard()
			else
				mag.update_icon()
	else
		return ..()
	if(loaded)
		to_chat(user, SPAN_NOTICE("You load [loaded] round\s into \the [src]. [rounds]/[capacity]."))
	else
		to_chat(user, SPAN_WARNING(rounds >= capacity ? "The turret is full." : "The feed takes live 34 mm heavy bolts."))
	return TRUE

// Only create the factory load as it fires. Reloads retain their actual projectiles.
/obj/structure/ship_gun/proc/take_shot(turf/start)
	rounds--
	if(LAZYLEN(reloads))
		var/obj/item/ammo_casing/round = pop(reloads)
		var/obj/item/projectile/shot = round.expend()
		shot.forceMove(start)
		qdel(round)
		return shot
	return new /obj/item/projectile/bullet/bolt/astartes/heavy(start)

/obj/item/heavy_cannon_shell
	name = "Heavy Cannon round"
	desc = "A brass-cased explosive shell for the Heavy Cannon."
	icon = 'icons/obj/munitions.dmi'
	icon_state = "ap"
	dir = EAST
	w_class = ITEM_SIZE_LARGE

/obj/item/heavy_cannon_shell/Initialize()
	. = ..()
	SetTransform(scale = 0.875)

/obj/structure/ship_gun/heavy_cannon
	name = "Heavy Cannon"
	desc = "A heavy artillery piece with a five-round autoloader fitted to the breech."
	icon = 'icons/map_project/port/heavy_cannon.dmi'
	icon_state = "heavy_cannon"
	pixel_x = -32
	pixel_y = -32
	capacity = 5
	rounds = 5
	burst_size = 1
	burst_cooldown = 5 MINUTES
	accuracy_multiplier = 1.2
	wall_damage_multiplier = 1
	muzzle_state = null
	fire_sound = 'sound/effects/heavy_cannon_blast.ogg'

/obj/structure/ship_gun/heavy_cannon/reload_hint()
	return "Load Heavy Cannon rounds into the autoloader. The gun needs five minutes between shots."

/obj/structure/ship_gun/heavy_cannon/accepts_round(obj/item/ammo_casing/round)
	return FALSE

/obj/structure/ship_gun/heavy_cannon/use_tool(obj/item/tool, mob/living/user, list/click_params)
	if(istype(tool, /obj/item/fluff_items/artyshell) || istype(tool, /obj/item/ammo_casing) || istype(tool, /obj/item/ammo_magazine))
		to_chat(user, SPAN_WARNING("The autoloader takes Heavy Cannon rounds."))
		return TRUE
	if(!istype(tool, /obj/item/heavy_cannon_shell))
		return ..()
	if(rounds >= capacity)
		to_chat(user, SPAN_WARNING("The autoloader is full."))
	else if(user.unEquip(tool, src))
		qdel(tool)
		rounds++
		to_chat(user, SPAN_NOTICE("You load a shell into \the [src]. [rounds]/[capacity]."))
	return TRUE

/obj/structure/ship_gun/heavy_cannon/take_shot(turf/start)
	rounds--
	return new /obj/item/projectile/heavy_cannon(start)

/obj/item/projectile/heavy_cannon
	name = "Heavy Cannon shell"
	icon = 'icons/obj/munitions.dmi'
	icon_state = "ap"
	damage = 0
	penetrating = 1

/obj/item/projectile/heavy_cannon/shield_damage(obj/field)
	return 1000

/obj/item/projectile/heavy_cannon/check_penetrate(atom/A)
	if(!istype(A, /turf/simulated/wall))
		return FALSE
	// Process calls on_impact after one more step, even in an empty compartment.
	life_span = 1
	return TRUE

/obj/item/projectile/heavy_cannon/on_impact(atom/A)
	if(istype(A, /obj/shield) || istype(A, /obj/machinery/shieldwall))
		return
	if(!bumped && penetrating)
		return
	var/turf/center = get_turf(A)
	if(!center)
		return
	playsound(center, get_sfx("explosion"), 100, TRUE)
	// Keep the blast on nine tiles regardless of atmospheric pressure.
	for(var/turf/T in range(1, center))
		var/severity = T == center ? EX_ACT_HEAVY : EX_ACT_LIGHT
		T.ex_act(severity)
		for(var/atom/movable/affected in T)
			if(affected.simulated && !T.protects_atom(affected))
				affected.ex_act(severity)
	new /obj/explosion(center)
	fragmentate(center, 16, 7, list(/obj/item/projectile/bullet/pellet/fragment/heavy_cannon = 1), exact_count = TRUE)

/obj/item/projectile/bullet/pellet/fragment/heavy_cannon
	damage = 300
	damage_type = DAMAGE_BURN

/obj/item/projectile/bullet/pellet/fragment/heavy_cannon/range_multiplier(distance, profile)
	return 1

/obj/structure/ship_gun/las
	name = "las turret"
	desc = "An armoured las emitter with a bank of capacitors built into the mounting."
	icon_state = "longlas"
	capacity = 80
	rounds = 80
	wall_damage_multiplier = 2.6
	burst_size = 10
	burst_delay = 4
	burst_cooldown = 12 SECONDS
	var/projectile_type = /obj/item/projectile/beam/lasgun/longlas/ship
	muzzle_state = "muzzle_laser"
	fire_sound = 'sound/weapons/lasercannonfire.ogg'
	var/charge_interval = 45 SECONDS
	var/charge_start

/obj/structure/ship_gun/las/reload_hint()
	return "The capacitors recover one shot every [charge_interval / (1 SECOND)] seconds."

/obj/structure/ship_gun/las/accepts_round(obj/item/ammo_casing/round)
	return FALSE

/obj/structure/ship_gun/las/use_tool(obj/item/tool, mob/living/user, list/click_params)
	if(istype(tool, /obj/item/ammo_casing) || istype(tool, /obj/item/ammo_magazine))
		to_chat(user, SPAN_WARNING("The capacitors recharge on their own."))
		return TRUE
	return ..()

/obj/structure/ship_gun/las/ammunition()
	if(rounds < capacity)
		var/recovered = floor((world.time - charge_start) / charge_interval)
		rounds = min(capacity, rounds + recovered)
		charge_start += recovered * charge_interval
	return rounds

/obj/structure/ship_gun/las/take_shot(turf/start)
	if(rounds == capacity)
		charge_start = world.time
	rounds--
	return new projectile_type(start)

/obj/structure/ship_gun/las/tau
	name = "Tau plasma turret"
	desc = "A heavy plasma emitter in a blue armoured housing. Two cooling vanes flank the muzzle."
	icon_state = "tau_plasma"
	projectile_type = /obj/item/projectile/bullet/heavyplasma
	muzzle_state = "muzzle_blue"
	fire_sound = 'sound/warhammer/gunshot/lasgun3.ogg'
	wall_damage_multiplier = 5.98
	burst_size = 5
	burst_delay = 6
	burst_cooldown = 10 SECONDS

/obj/item/projectile/beam/lasgun/longlas/ship/tracer_effect()
	if(!isspaceturf(loc))
		return ..()

/obj/structure/ship_gun/proc/fire(mob/user, obj/machinery/computer/ship/gunnery/console, obj/overmap/visitable/ship/target, deck_name = "Any")
	if(firing || world.time < next_shot || !ammunition() || QDELETED(console))
		return FALSE
	var/obj/overmap/visitable/ship/source = console.linked
	if(!can_fire_round(user, console, source, target))
		return FALSE
	var/datum/ship_fire_lanes/profile = target.gunnery_profile(deck_name)
	if(!profile)
		return FALSE
	var/side = target.incoming_side(source)
	var/aimed = prob(target.gunnery_chance(user.get_scaled_skill(SKILL_GUNS), accuracy_multiplier))
	var/list/lines = profile.burst_lines(side, aimed)
	if(!length(lines))
		return FALSE
	var/count = min(burst_size, rounds)
	fire_round(user, lines[1][1], lines[1][2])
	if(count > 1)
		continue_burst(user, console, source, target, lines, count)
	return TRUE

/obj/structure/ship_gun/proc/can_fire_round(mob/user, obj/machinery/computer/ship/gunnery/console, obj/overmap/visitable/ship/source, obj/overmap/visitable/ship/target)
	if(QDELETED(user) || QDELETED(console) || console.inoperable() || QDELETED(source) || source != console.linked)
		return FALSE
	return source.in_combat_range(target) && console.connected(src) && source.check_ownership(console) && ammunition()

/obj/structure/ship_gun/proc/continue_burst(mob/user, obj/machinery/computer/ship/gunnery/console, obj/overmap/visitable/ship/source, obj/overmap/visitable/ship/target, list/lines, count)
	set waitfor = FALSE
	firing = TRUE
	for(var/i = 2 to count)
		sleep(burst_delay)
		if(QDELETED(src))
			return
		var/list/line = lines[1 + ((i - 1) % length(lines))]
		var/turf/start = line[1]
		var/turf/aim = line[2]
		if(!can_fire_round(user, console, source, target) || !isspaceturf(start) || !aim || map_sectors["[start.z]"] != target)
			break
		fire_round(user, start, aim)
	firing = FALSE

/obj/temp_visual/ship_fire
	icon = 'icons/effects/projectiles.dmi'
	plane = EFFECTS_ABOVE_LIGHTING_PLANE
	layer = BEAM_PROJECTILE_LAYER
	duration = 3

/obj/structure/ship_gun/proc/local_fire_end()
	var/turf/end = get_turf(src)
	for(var/i = 1 to 3)
		var/turf/next = get_step(end, dir)
		if(!next || next.is_dense())
			break
		end = next
	return end

// Both visuals stay on the mount's turf. Only the target deck gets a projectile.
/obj/structure/ship_gun/proc/show_local_fire(obj/item/projectile/shot)
	var/turf/start = get_turf(src)
	var/turf/end = local_fire_end()
	var/angle = dir2angle(dir)
	var/muzzle_offset = 30
	var/obj/temp_visual/ship_fire/flash = new(start)
	flash.icon_state = muzzle_state
	flash.transform = matrix().Update(rotation = angle - 90)
	flash.pixel_x = round(sin(angle) * muzzle_offset, 1)
	flash.pixel_y = round(cos(angle) * muzzle_offset, 1)
	animate(flash, alpha = 0, time = 2)
	if(end == start)
		return
	var/dx = (end.x - start.x) * world.icon_size
	var/dy = (end.y - start.y) * world.icon_size
	var/obj/temp_visual/ship_fire/trace = new(start)
	if(shot.hitscan)
		trace.icon_state = "beam"
		var/length_tiles = sqrt(dx * dx + dy * dy) / world.icon_size
		trace.transform = matrix().Update(scale_x = length_tiles - muzzle_offset / world.icon_size, rotation = angle - 90)
		trace.pixel_x = round((dx + flash.pixel_x) / 2)
		trace.pixel_y = round((dy + flash.pixel_y) / 2)
		animate(trace, alpha = 0, time = trace.duration)
	else
		trace.pixel_x = flash.pixel_x
		trace.pixel_y = flash.pixel_y
		trace.icon = shot.icon
		trace.icon_state = shot.icon_state
		trace.transform = matrix().Update(rotation = angle)
		animate(trace, pixel_x = dx, pixel_y = dy, time = 2)
		animate(alpha = 0, time = 1)

/obj/item/projectile/var/naval_shot = FALSE

/obj/structure/ship_gun/proc/fire_round(mob/user, turf/start, turf/aim)
	next_shot = world.time + burst_cooldown
	var/obj/item/projectile/shot = take_shot(start)
	shot.naval_shot = TRUE
	shot.wall_damage_multiplier = wall_damage_multiplier
	shot.firer = user
	shot.shot_from = name
	shot.life_span = max(world.maxx, world.maxy)
	shot.distance_falloff = 0
	if(muzzle_state)
		show_local_fire(shot)
	shot.launch(aim, BP_CHEST)
	playsound(src, fire_sound, 80, TRUE)
	return TRUE
