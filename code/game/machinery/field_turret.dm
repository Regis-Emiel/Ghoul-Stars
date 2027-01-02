#define SENTRY_IMPERIAL "Imperial"
#define SENTRY_ALL "All Targets"
#define SENTRY_SCENT "Pheromone Detection"
#define SENTRY_RANGE 7

/obj/machinery/sentry_frame
	name = "sentry frame"
	icon = 'icons/obj/machines/frames.dmi'
	icon_state = "box_0"
	density = TRUE
	anchored = FALSE
	use_power = POWER_USE_OFF
	init_flags = 0
	var/build_step = 0
	var/finish_name
	var/obj/item/gun/field_weapon
	var/obj/item/device/assembly/prox_sensor/sensor

/obj/machinery/sentry_frame/proc/set_stage(stage)
	build_step = stage
	anchored = !!stage
	icon_state = stage >= 4 ? "box_2" : stage >= 2 ? "box_1" : "box_0"

/obj/machinery/sentry_frame/use_tool(obj/item/tool, mob/living/user, list/click_params)
	if(istype(tool, /obj/item/pen))
		var/label = sanitizeSafe(input(user, "Sentry name", name, finish_name) as text|null, MAX_NAME_LEN)
		if(label && user.Adjacent(src))
			finish_name = label
		return TRUE
	if(isWrench(tool) && build_step <= 3)
		if(build_step < 2)
			set_stage(anchored ? 0 : 1)
		else
			set_stage(build_step == 2 ? 3 : 2)
		return TRUE
	if(isScrewdriver(tool) && (build_step == 5 || build_step == 6))
		set_stage(build_step == 5 ? 6 : 5)
		return TRUE
	if(isCrowbar(tool) && (build_step == 0 || build_step == 7))
		new /obj/item/stack/material/steel(loc, build_step ? 2 : 5)
		if(build_step)
			set_stage(6)
		else
			qdel(src)
		return TRUE
	if((build_step == 1 || build_step == 6) && istype(tool, /obj/item/stack/material/steel))
		var/obj/item/stack/material/steel/plates = tool
		if(plates.use(2))
			set_stage(build_step + 1)
		return TRUE
	if(build_step == 3 && istype(tool, /obj/item/gun))
		var/obj/item/gun/G = tool
		if(!G.sentry_pattern())
			to_chat(user, SPAN_WARNING("\The [G] won't fit the mount."))
		else if(!isrobot(user) && user.unEquip(G, src))
			field_weapon = G
			set_stage(4)
		return TRUE
	if(build_step == 4 && istype(tool, /obj/item/device/assembly/prox_sensor))
		if(user.unEquip(tool, src))
			sensor = tool
			set_stage(5)
		return TRUE
	if(isWelder(tool) && (build_step == 2 || build_step == 7))
		var/obj/item/weldingtool/torch = tool
		var/stage = build_step
		if(!torch.can_use(5, user) || !do_after(user, 3 SECONDS, src, DO_REPAIR_CONSTRUCT))
			return TRUE
		if(QDELETED(src) || stage != build_step || !anchored)
			return TRUE
		if(stage == 7 && (field_weapon?.loc != src || sensor?.loc != src))
			return TRUE
		if(torch.remove_fuel(5, user))
			if(stage == 2)
				new /obj/item/stack/material/steel(loc, 2)
				set_stage(1)
			else
				finish_field_turret()
		return TRUE
	return ..()

/obj/machinery/sentry_frame/attack_hand(mob/user)
	if(!CanPhysicallyInteract(user) || !user.Adjacent(src))
		return TRUE
	switch(build_step)
		if(4)
			field_weapon?.forceMove(get_turf(src))
			field_weapon = null
			set_stage(3)
		if(5)
			sensor?.forceMove(get_turf(src))
			sensor = null
			set_stage(4)
		else
			return ..()
	return TRUE

/obj/machinery/sentry_frame/examine(mob/user)
	. = ..()
	switch(build_step)
		if(0)
			to_chat(user, SPAN_NOTICE("Secure the frame with a wrench."))
		if(1, 6)
			to_chat(user, SPAN_NOTICE("Fit two sheets of steel."))
		if(2)
			to_chat(user, SPAN_NOTICE("Tighten the armour bolts with a wrench."))
		if(3)
			to_chat(user, SPAN_NOTICE("Fit a service lasgun, longlas, hellgun, autogun, heavy stubber, Aegis rifle or bolt weapon for a field sentry."))
		if(4)
			to_chat(user, SPAN_NOTICE("Fit a proximity sensor or remove the gun by hand."))
		if(5)
			to_chat(user, SPAN_NOTICE("Close the hatch with a screwdriver."))
		if(7)
			to_chat(user, SPAN_NOTICE("Weld the outer plates in place."))

// Only listed patterns have a feed and firing cycle for this mount.
/datum/sentry_pattern
	var/label
	var/burst_size
	var/shot_interval
	var/recovery
	var/turn_delay // Time for 45 degrees.
	var/accuracy_bonus
	var/reach

/datum/sentry_pattern/New(model, shots, interval, cooldown, traverse, bonus = 0, tiles = SENTRY_RANGE)
	label = model
	burst_size = shots
	shot_interval = interval
	recovery = cooldown
	turn_delay = traverse
	accuracy_bonus = bonus
	reach = tiles

/obj/item/gun/proc/sentry_pattern()
	switch(type)
		if(/obj/item/gun/energy/longlas, /obj/item/gun/energy/longlas/suppressed, /obj/item/gun/energy/longlas/krieg, /obj/item/gun/energy/longlas/krieg/suppressed, /obj/item/gun/energy/longlas/custom)
			return new /datum/sentry_pattern("Longlas", 1, 0, 32, 8, 22, round(SENTRY_RANGE * 1.25, 1))
		if(/obj/item/gun/energy/lasgun/kantrael, /obj/item/gun/energy/lasgun/kantrael/bloodpact)
			return new /datum/sentry_pattern("Kantrael", 8, 3, 40, 4)
		if(/obj/item/gun/energy/lasgun/triplex)
			return new /datum/sentry_pattern("Triplex", 9, 3, 42, 4)
		if(/obj/item/gun/energy/lasgun/catachan)
			return new /datum/sentry_pattern("Catachan", 8, 3, 38, 3)
		if(/obj/item/gun/energy/lasgun/lucius)
			return new /datum/sentry_pattern("Lucius", 6, 4, 45, 5)
		if(/obj/item/gun/energy/lasgun/accatran)
			return new /datum/sentry_pattern("Accatran", 10, 2, 45, 3)
		if(/obj/item/gun/energy/lasgun/hotshot, /obj/item/gun/energy/lasgun/hotshot/bloodpact, /obj/item/gun/energy/lasgun/hotshot/masterwork)
			return new /datum/sentry_pattern("Hotshot", 5, 4, 50, 5)
		if(/obj/item/gun/energy/lasgun/hotshot/krieg)
			return new /datum/sentry_pattern("Krieg hellgun", 5, 4, 46, 5)
		if(/obj/item/gun/projectile/automatic/autogun)
			return new /datum/sentry_pattern("Autogun", 9, 3, 40, 4)
		if(/obj/item/gun/projectile/automatic/autogun/a80, /obj/item/gun/projectile/automatic/autogun/a80/bloodpact)
			return new /datum/sentry_pattern("A80 autogun", 10, 3, 40, 4)
		if(/obj/item/gun/projectile/automatic/autogun/valhalla)
			return new /datum/sentry_pattern("Valhallan autogun", 8, 3, 38, 4)
		if(/obj/item/gun/projectile/automatic/autogun/krieg)
			return new /datum/sentry_pattern("Krieg autogun", 6, 4, 45, 5)
		if(/obj/item/gun/projectile/automatic/autogun/stubber)
			return new /datum/sentry_pattern("Heavy stubber", 12, 3, 50, 7)
		if(/obj/item/gun/projectile/automatic/autogun/stubber/cognis)
			return new /datum/sentry_pattern("Cognis stubber", 12, 3, 45, 6)
		if(/obj/item/gun/projectile/automatic/slugrifle)
			return new /datum/sentry_pattern("Aegis", 4, 4, 40, 5)
		if(/obj/item/gun/projectile/automatic/boltrifle/belt)
			return new /datum/sentry_pattern("Heavy bolter", 5, 4, 60, 9)
		if(/obj/item/gun/projectile/automatic/boltrifle/belt/human)
			return new /datum/sentry_pattern("Crusade", 5, 4, 50, 8)
		if(/obj/item/gun/projectile/automatic/boltrifle, /obj/item/gun/projectile/automatic/boltrifle/raven, /obj/item/gun/projectile/automatic/boltrifle/sally, /obj/item/gun/projectile/automatic/boltrifle/bang)
			return new /datum/sentry_pattern("Godwyn", 5, 4, 52, 6)
		if(/obj/item/gun/projectile/automatic/boltrifle/lockebolter)
			return new /datum/sentry_pattern("Locke", 6, 3, 52, 5)
		if(/obj/item/gun/projectile/automatic/boltrifle/lockebolter/drusian)
			return new /datum/sentry_pattern("Drusian", 6, 3, 50, 5)
		if(/obj/item/gun/projectile/automatic/boltrifle/lockebolter/sister)
			return new /datum/sentry_pattern("Godwyn-De'az", 6, 3, 48, 5)
		if(/obj/item/gun/projectile/automatic/boltrifle/carbine)
			return new /datum/sentry_pattern("Godwyn carbine", 5, 3, 46, 4)
		if(/obj/item/gun/projectile/automatic/boltrifle/lockebolter/carbine)
			return new /datum/sentry_pattern("Locke carbine", 7, 3, 50, 4)

/proc/mount_field_gun(turf/site, obj/item/gun/weapon, facing)
	var/obj/machinery/field_turret/sentry
	if(istype(weapon, /obj/item/gun/energy))
		sentry = new /obj/machinery/field_turret(site)
	else
		sentry = new /obj/machinery/field_turret/ballistic(site)
	sentry.set_dir(facing)
	sentry.install(weapon)
	return sentry

/obj/machinery/sentry_frame/proc/finish_field_turret()
	var/obj/machinery/field_turret/sentry = mount_field_gun(get_turf(src), field_weapon, dir)
	transfer_fingerprints_to(sentry)
	if(finish_name)
		sentry.SetName(finish_name)
	field_weapon = null
	QDEL_NULL(sensor)
	qdel(src)
	return sentry

/obj/machinery/field_turret
	name = "las sentry"
	desc = "A las weapon in a steel cradle. A brass dial on the casing marks the limits of its traverse."
	icon = 'icons/map_project/port/field_mounts.dmi'
	icon_state = "las"
	anchored = TRUE
	density = TRUE
	obj_flags = OBJ_FLAG_ANCHORABLE
	health_max = 260
	health_min_damage = 5
	init_flags = 0
	use_power = POWER_USE_OFF
	stat_immune = MACHINE_STAT_NOPOWER | MACHINE_STAT_NOSCREEN | MACHINE_STAT_NOINPUT
	var/obj/item/gun/weapon
	var/obj/item/cell/device/high/laspack/pack
	var/list/feed
	var/frame_resale
	var/feed_capacity
	var/charge_start
	var/recharging = FALSE
	var/ballistic = FALSE
	var/charge_cost = 20
	var/datum/sentry_pattern/pattern
	var/next_burst = 0
	var/next_motor_sound = 0
	var/next_start_sound = 0
	var/next_alert = 0
	var/firing = FALSE
	var/armed = FALSE
	var/setting = SENTRY_IMPERIAL
	var/spare_cultists = FALSE
	var/free_aim = FALSE
	var/arc_dir
	var/turning = FALSE
	var/list/friendly = list()
	var/config_revision = 0
	var/emp_until = 0

/obj/machinery/field_turret/ballistic
	name = "heavy bolter sentry"
	desc = "A gun in an armoured cradle. A small laspack drives the traverse motor."
	icon_state = "heavy_bolter"
	ballistic = TRUE
	charge_cost = 2

/obj/machinery/field_turret/proc/install(obj/item/gun/G)
	weapon = G
	pattern = G.sentry_pattern()
	if(istype(G, /obj/item/gun/energy/longlas))
		icon_state = "precision"
	else if(istype(G, /obj/item/gun/energy/lasgun/hotshot))
		icon_state = "hellgun"
	else if(istype(G, /obj/item/gun/energy/lasgun/kantrael/bloodpact))
		icon_state = "pact"
	else if(istype(G, /obj/item/gun/projectile/automatic/autogun/stubber))
		icon_state = "stubber"
	else if(istype(G, /obj/item/gun/projectile/automatic/boltrifle/belt))
		icon_state = "heavy_bolter"
	else if(istype(G, /obj/item/gun/projectile/automatic/boltrifle))
		icon_state = "bolter"
	else
		icon_state = ballistic ? "automatic" : "las"
	SetName("[lowertext(pattern.label)] sentry")
	G.forceMove(src)
	if(ballistic)
		var/obj/item/gun/projectile/rifle = G
		var/obj/item/ammo_magazine/issued = rifle.magazine_type
		feed_capacity = initial(issued.max_ammo) * 3
		feed = list()
		if(rifle.ammo_magazine)
			transfer_feed(rifle.ammo_magazine)
			rifle.ammo_magazine.update_icon()
	else
		// The sentry feeds from the pack directly. The rifle cannot recharge it.
		var/obj/item/gun/energy/las = G
		pack = las.power_supply
		las.power_supply = null
		pack?.forceMove(src)
		charge_cost = initial(las.charge_cost)
		charge_start = world.time
	G.update_icon()

/obj/machinery/field_turret/examine(mob/user)
	. = ..()
	to_chat(user, SPAN_NOTICE("The sentry is [armed ? "armed" : "safe"]. It takes a laspack."))
	if(ballistic)
		to_chat(user, SPAN_NOTICE("The hopper holds [length(feed)] of [feed_capacity] rounds. Feed it loose handfuls or sacrifice a magazine for extra rounds. Stripping the mount discards the hopper."))
	else
		to_chat(user, SPAN_NOTICE("The pack recharges slowly. Once drained, the sentry waits for a full burst before firing again."))
	to_chat(user, SPAN_NOTICE("Use a wrench to move it or a crowbar to strip it once safe."))

/obj/machinery/field_turret/proc/recharge()
	if(ballistic || pack?.loc != src || MACHINE_IS_BROKEN(src))
		return
	if(pack.charge >= pack.maxcharge)
		charge_start = world.time
		return
	if(emp_until && charge_start < emp_until)
		charge_start = emp_until
	var/elapsed = floor((world.time - charge_start) / (1 SECOND))
	if(elapsed > 0)
		pack.give(elapsed * 5)
		charge_start += elapsed * (1 SECOND)

/obj/machinery/field_turret/proc/remaining()
	if(!pack || pack.loc != src)
		return 0
	if(ballistic)
		return min(round(pack.charge / charge_cost), length(feed))
	recharge()
	return round(pack.charge / charge_cost)

/obj/machinery/field_turret/proc/mount_online()
	return anchored && isturf(loc) && !MACHINE_IS_BROKEN(src) && world.time >= emp_until && weapon?.loc == src && pack?.loc == src

/obj/machinery/field_turret/proc/ready()
	return mount_online() && remaining() > 0

/obj/machinery/field_turret/proc/disarm()
	armed = FALSE
	recharging = FALSE
	config_revision++
	STOP_PROCESSING_MACHINE(src, MACHINERY_PROCESS_SELF)

/obj/machinery/field_turret/proc/arm()
	if(turning || !ready() || (free_aim && setting != SENTRY_IMPERIAL) || (setting == SENTRY_SCENT && !length(friendly)))
		return FALSE
	if(!free_aim && !arc_dir)
		arc_dir = dir
	armed = TRUE
	START_PROCESSING_MACHINE(src, MACHINERY_PROCESS_SELF)
	return TRUE

/obj/machinery/field_turret/emp_act(severity)
	disarm()
	emp_until = max(emp_until, world.time + (severity == EMP_ACT_HEAVY ? 30 SECONDS : 10 SECONDS))
	..()

/obj/machinery/field_turret/on_death()
	disarm()
	..()

/obj/machinery/field_turret/on_revive()
	charge_start = world.time
	..()

/obj/machinery/field_turret/forceMove(atom/destination)
	if(armed && destination != loc)
		disarm()
	return ..()

/obj/machinery/field_turret/can_anchor(obj/item/tool, mob/user, silent)
	if(armed)
		if(!silent)
			to_chat(user, SPAN_WARNING("Safe the sentry first."))
		return FALSE
	return ..()

/obj/machinery/field_turret/proc/transfer_feed(obj/item/ammo_magazine/box)
	for(var/obj/item/ammo_casing/casing in box.stored_ammo)
		casing.forceMove(src)
		feed += casing
	box.stored_ammo.Cut()

/obj/machinery/field_turret/proc/load_feed(obj/item/ammo_magazine/box, mob/living/user)
	var/obj/item/gun/projectile/rifle = weapon
	var/loose = istype(box, /obj/item/ammo_magazine/handful)
	if(!ballistic || !istype(rifle) || box.caliber != rifle.caliber || (!loose && (box.mag_type != MAGAZINE || !istype(box, rifle.allowed_magazines))))
		to_chat(user, SPAN_WARNING("That ammunition won't fit the feed."))
		return
	var/count = length(box.stored_ammo)
	if(!count)
		to_chat(user, SPAN_WARNING("There's no ammunition in [box]."))
		return
	var/bonus = loose ? 0 : max(1, round(count / 10, 1))
	if(length(feed) + count + bonus > feed_capacity)
		to_chat(user, SPAN_WARNING("Only [feed_capacity - length(feed)] rounds will fit. This load needs room for [count + bonus]."))
		return
	for(var/obj/item/ammo_casing/casing as anything in box.stored_ammo)
		if(!istype(casing) || casing.loc != box || casing.caliber != rifle.caliber || QDELETED(casing.BB))
			to_chat(user, SPAN_WARNING("Check the load for spent or mismatched rounds."))
			return
	if(!user.unEquip(box, src))
		return
	// Extra shots are ordinary rounds, even with a magazine of special ammunition.
	if(bonus)
		var/obj/item/ammo_magazine/standard = rifle.allowed_magazines
		var/round_type = initial(standard.ammo_type)
		for(var/i in 1 to bonus)
			feed += new round_type(src)
	transfer_feed(box)
	qdel(box)
	playsound(src, 'sound/weapons/guns/interaction/lmg_magin.ogg', 22, FALSE, -3)
	to_chat(user, SPAN_NOTICE("You load [count + bonus] round\s into [src]. The hopper holds [length(feed)] of [feed_capacity]."))

/obj/machinery/field_turret/use_tool(obj/item/I, mob/living/user, list/click_params)
	if(isCrowbar(I))
		if(armed)
			to_chat(user, SPAN_WARNING("Safe the sentry first."))
			return TRUE
		if(do_after(user, 3 SECONDS, src, DO_REPAIR_CONSTRUCT) && !QDELETED(src) && !armed)
			strip_mount()
		return TRUE
	if(istype(I, /obj/item/cell/device/high/laspack) || istype(I, /obj/item/ammo_magazine))
		if(armed || MACHINE_IS_BROKEN(src))
			to_chat(user, SPAN_WARNING("The feed is locked."))
			return TRUE
		if(istype(I, /obj/item/cell/device/high/laspack))
			var/obj/item/gun/energy/las = weapon
			if(pack || (!ballistic && !las?.accepts_cell(I)))
				to_chat(user, SPAN_WARNING("The pack won't fit. Check the socket."))
			else if(user.unEquip(I, src))
				pack = I
				charge_start = world.time
				playsound(src, 'sound/weapons/guns/interaction/lmg_magin.ogg', 22, FALSE, -3)
		else
			load_feed(I, user)
		return TRUE
	return ..()

/obj/machinery/field_turret/proc/strip_mount()
	var/turf/site = get_turf(src)
	if(weapon)
		weapon.forceMove(site)
		weapon.update_icon()
	recharge()
	pack?.forceMove(site)
	if(!MACHINE_IS_BROKEN(src))
		var/obj/item/device/assembly/prox_sensor/sensor = new(site)
		var/obj/item/stack/material/steel/steel = new(site, 7)
		if(!isnull(frame_resale))
			sensor.allocate_resale(floor(frame_resale / 2))
			steel.allocate_resale(floor(frame_resale / 2))
	qdel(src)

// The issue mark travels with the slate, even inside a pack.
/obj/machinery/field_turret/proc/friendly_slate(atom/container)
	for(var/obj/item/I in container)
		if(istype(I, /obj/item/modular_computer/pda))
			var/obj/item/modular_computer/pda/slate = I
			if(slate.imperial_issue)
				return TRUE
		else if(length(I.contents) && (istype(I, /obj/item/storage) || istype(I, /obj/item/clothing)) && friendly_slate(I))
			return TRUE
	return FALSE

/obj/machinery/field_turret/proc/imprint()
	for(var/weakref/contact in friendly.Copy())
		if(!contact.resolve())
			friendly -= contact
	var/previous = length(friendly)
	for(var/mob/living/M in range(SENTRY_RANGE, src))
		if(M.stat != DEAD && !isbrain(M) && isturf(M.loc))
			friendly |= weakref(M)
	return length(friendly) - previous

/obj/machinery/field_turret/proc/in_arc(turf/site)
	if(!pattern || !site || site.z != z || site == loc || get_dist(src, site) > pattern.reach)
		return FALSE
	if(free_aim)
		return setting == SENTRY_IMPERIAL
	// 135 degree arc, including diagonal facings.
	var/dx = site.x - x
	var/dy = site.y - y
	var/heading = arc_dir || dir
	var/fx = !!(heading & EAST) - !!(heading & WEST)
	var/fy = !!(heading & NORTH) - !!(heading & SOUTH)
	var/forward = dx * fx + dy * fy
	return forward > 0 && abs(dx * fy - dy * fx) <= 2.414214 * forward

/obj/machinery/field_turret/proc/eligible(mob/living/M)
	if(spare_cultists && M?.mind?.chaos_oath)
		return FALSE
	if(QDELETED(M) || !isturf(M.loc) || M.stat == DEAD || M.invisibility || istype(M, /mob/living/astral_form) || isbrain(M) || !in_arc(M.loc))
		return FALSE
	switch(setting)
		if(SENTRY_IMPERIAL)
			return !friendly_slate(M)
		if(SENTRY_SCENT)
			return !M.weakref || !(M.weakref in friendly)
		if(SENTRY_ALL)
			return TRUE
	return FALSE

/obj/machinery/field_turret/proc/clear_lane(mob/living/mark)
	for(var/turf/T in getline(src, mark))
		if(T == loc)
			continue
		if(T.density || T.opacity)
			return FALSE
		for(var/obj/O in T)
			if(O.opacity || (O.density && !istype(O, /obj/structure/table) && !istype(O, /obj/structure/barricade) && !istype(O, /obj/item/projectile)))
				return FALSE
		for(var/mob/living/bystander in T)
			if(bystander != mark && bystander.stat != DEAD && !bystander.invisibility && !istype(bystander, /mob/living/astral_form))
				return FALSE
	return TRUE

/obj/machinery/field_turret/proc/acquire()
	var/list/awake = list()
	var/list/down = list()
	for(var/mob/living/M in range(pattern.reach, src))
		if(!eligible(M))
			continue
		if(M.stat == CONSCIOUS)
			awake += M
		else
			down += M
	for(var/list/candidates in list(awake, down))
		while(length(candidates))
			var/mob/living/M = pick_n_take(candidates)
			if(clear_lane(M))
				return M

/obj/machinery/field_turret/Process()
	if(!armed || !mount_online() || (ballistic && !remaining()))
		disarm()
		return
	if(firing || world.time < next_burst)
		return
	if(!ballistic)
		var/shots = remaining()
		if(!shots || (recharging && shots < pattern.burst_size))
			recharging = TRUE
			return
		recharging = FALSE
	var/mob/living/mark = acquire()
	if(mark)
		fire_burst(mark)

/obj/machinery/field_turret/proc/turn_step(heading)
	var/clockwise = (dir2angle(heading) - dir2angle(dir) + 360) % 360
	if(clockwise)
		set_dir(turn(dir, clockwise <= 180 ? -45 : 45))
		if(world.time >= next_motor_sound)
			next_motor_sound = world.time + 1 SECOND
			playsound(src, 'sound/warhammer/pa/servo.ogg', 15, FALSE, -3)

/obj/machinery/field_turret/proc/set_bearing(heading)
	set waitfor = FALSE
	free_aim = FALSE
	arc_dir = heading
	if(turning)
		return
	turning = TRUE
	while(dir != arc_dir)
		sleep(pattern.turn_delay)
		if(QDELETED(src) || !arc_dir || free_aim || MACHINE_IS_BROKEN(src) || world.time < emp_until)
			arc_dir = null
			break
		turn_step(arc_dir)
	turning = FALSE

/obj/machinery/field_turret/proc/track(mob/living/mark, revision, first_shot)
	// Keep the chosen sector fixed while the barrel follows the target.
	for(var/step in 1 to 6)
		if(QDELETED(src) || !armed || revision != config_revision || !ready() || !eligible(mark) || !clear_lane(mark))
			return FALSE
		if(first_shot && world.time >= next_alert)
			playsound(src, 'sound/warhammer/machinery/servoskull_whir.ogg', 25, FALSE, -1)
		if(dir == angle2dir(Get_Angle(src, mark)) && !first_shot)
			return TRUE
		sleep(pattern.turn_delay)
		if(QDELETED(src) || !armed || revision != config_revision || QDELETED(mark))
			return FALSE
		turn_step(angle2dir(Get_Angle(src, mark)))
		first_shot = FALSE
	return FALSE

/obj/machinery/field_turret/proc/fire_burst(mob/living/mark)
	set waitfor = FALSE
	if(firing || world.time < next_burst)
		return
	firing = TRUE
	var/revision = config_revision
	for(var/i in 1 to pattern.burst_size)
		if(i > 1)
			sleep(pattern.shot_interval)
		if(!track(mark, revision, i == 1))
			break
		if(!fire_one(mark))
			disarm()
			break
		next_burst = world.time + pattern.recovery
		if(!remaining())
			if(ballistic)
				playsound(src, 'sound/weapons/empty.ogg', 22, FALSE, -2)
				disarm()
			else
				recharging = TRUE
			break
	next_alert = world.time + 30 SECONDS
	firing = FALSE

/obj/machinery/field_turret/proc/fire_one(mob/living/mark)
	var/obj/item/projectile/shot
	if(ballistic)
		var/obj/item/gun/projectile/rifle = weapon
		var/obj/item/ammo_casing/round = feed[length(feed)]
		if(!istype(round) || round.loc != src || round.caliber != rifle.caliber || !round.BB || !pack.checked_use(charge_cost))
			return FALSE
		feed.Cut(length(feed))
		shot = round.expend()
		shot.forceMove(loc)
		qdel(round)
	else
		var/obj/item/gun/energy/las = weapon
		if(!pack.checked_use(charge_cost))
			return FALSE
		var/beam_type = initial(las.projectile_type)
		shot = new beam_type(loc)
		if(istype(las, /obj/item/gun/energy/longlas))
			var/obj/item/gun/energy/longlas/longlas = las
			if(longlas.suppressor?.loc == longlas)
				shot.tracer_type = /obj/projectile/laser/tracer/suppressed
	weapon.play_fire_sound(null, shot)
	shot.shot_from = name
	shot.gun_gunnery_skill = SKILL_TRAINED
	shot.gun_aim_zone = BP_CHEST
	shot.hitchance_mod = (3 + weapon.accuracy) * weapon.accuracy_power + pattern.accuracy_bonus + rand(-3, 3)
	weapon.apply_shot_quality(shot, TRUE)
	shot.life_span = ceil(sqrt((mark.x - x) ** 2 + (mark.y - y) ** 2))
	shot.launch(mark, BP_CHEST)
	return TRUE

/obj/machinery/field_turret/interface_interact(mob/user)
	ui_interact(user)
	return TRUE

/obj/machinery/field_turret/CanUseTopic(mob/user)
	if(!user.Adjacent(src) || !isliving(user))
		return STATUS_CLOSE
	return ..()

/obj/machinery/field_turret/proc/control_data()
	var/list/data = list()
	data["model"] = pattern ? uppertext(pattern.label) : "EMPTY"
	data["range"] = pattern?.reach || 0
	data["armed"] = armed
	var/shots = remaining()
	data["ready"] = !turning && mount_online() && shots > 0 && (setting != SENTRY_SCENT || length(friendly))
	data["status"] = !anchored ? "Unsecured" : world.time < emp_until ? "Disrupted" : turning ? "Turning" : (recharging || (!ballistic && pack && !shots)) ? "Charging" : !shots ? "Check feed" : firing ? "Engaging" : armed ? (world.time < next_burst ? "Cooling" : "Watching") : "Safe"
	data["shots"] = shots
	data["burst"] = pattern?.burst_size || 0
	data["pack"] = !!pack
	data["charge"] = pack ? round(pack.percent()) : 0
	data["ballistic"] = ballistic
	data["capacity"] = feed_capacity
	data["rounds"] = length(feed)
	data["mode"] = setting
	data["friends"] = length(friendly)
	data["facing"] = free_aim ? 0 : (arc_dir || dir)
	data["traverse"] = pattern ? pattern.turn_delay / 10 : 0
	data["bearing"] = uppertext(dir2text(dir))
	data["free"] = free_aim
	return data

/obj/machinery/field_turret/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null, force_open = TRUE, datum/topic_state/state = GLOB.default_state)
	var/list/data = control_data()
	ui = SSnano.try_update_ui(user, src, ui_key, ui, data, force_open)
	if(!ui)
		ui = new(user, src, ui_key, "field_turret.tmpl", "Sentry control", 520, 500, state = state)
		ui.set_initial_data(data)
		ui.open()
		ui.set_auto_update(TRUE)

/obj/machinery/field_turret/OnTopic(mob/user, list/href_list, datum/topic_state/state)
	if(!CanPhysicallyInteract(user) || !user.Adjacent(src) || !isliving(user) || MACHINE_IS_BROKEN(src))
		return TOPIC_NOACTION
	if(href_list["safe"])
		if(armed)
			playsound(src, 'sound/machines/switch2.ogg', 20, FALSE, -5)
		disarm()
	else if(armed)
		return TOPIC_HANDLED
	else if(href_list["arm"])
		if(!arm())
			to_chat(user, SPAN_WARNING("Check the mount, ammunition and identification settings."))
		else if(world.time >= next_start_sound)
			next_start_sound = world.time + 3 SECONDS
			playsound(src, 'sound/warhammer/machinery/sentry_start.ogg', 24, FALSE, -5)
	else if(href_list["mode"])
		var/mode = href_list["mode"]
		if(!(mode in list(SENTRY_ALL, SENTRY_SCENT, SENTRY_IMPERIAL)))
			return TOPIC_HANDLED
		setting = mode
		if(setting != SENTRY_IMPERIAL)
			free_aim = FALSE
	else if(href_list["face"])
		var/facing = text2num(href_list["face"])
		if(!(facing in GLOB.alldirs))
			return TOPIC_HANDLED
		if(pattern && world.time >= emp_until)
			set_bearing(facing)
	else if(href_list["free"] && setting == SENTRY_IMPERIAL)
		free_aim = TRUE
		arc_dir = null
	else if(href_list["sample"] && setting == SENTRY_SCENT)
		var/added = imprint()
		to_chat(user, SPAN_NOTICE("The sentry added [added] to its register. It now recognises [length(friendly)]."))
	else if(href_list["eject_pack"] && pack)
		recharge()
		pack.forceMove(get_turf(src))
		pack = null
	return TOPIC_REFRESH

/obj/machinery/field_turret/emplacement
	name = "Kantrael sentry"
	health_max = 800
	free_aim = TRUE
	req_access = list(access_mechanicus_command)
	var/start_armed = TRUE

/obj/machinery/field_turret/emplacement/reserve
	req_access = list(access_cent_specops)
	start_armed = FALSE

/obj/machinery/field_turret/emplacement/Initialize()
	. = ..()
	if(istype(loc, /turf/simulated/wall))
		layer = ABOVE_WINDOW_LAYER
		atom_flags |= ATOM_FLAG_ADJACENT_EXCEPTION
	var/label = name
	install(new /obj/item/gun/energy/lasgun/kantrael(src))
	SetName(label)
	if(start_armed)
		arm()

/obj/machinery/field_turret/emplacement/friendly_slate(atom/container)
	if(access_syndicate in req_access)
		return FALSE
	return ..()

/obj/machinery/field_turret/emplacement/eligible(mob/living/M)
	if(!..())
		return FALSE
	return !issilicon(M) && !allowed(M)

/obj/machinery/field_turret/emplacement/CanUseTopic(mob/user)
	if(!allowed(user))
		return STATUS_CLOSE
	return ..()

/obj/machinery/field_turret/emplacement/OnTopic(mob/user, list/href_list, datum/topic_state/state)
	if(!allowed(user))
		return TOPIC_NOACTION
	return ..()

/obj/machinery/field_turret/emplacement/use_tool(obj/item/I, mob/living/user, list/click_params)
	if(!MACHINE_IS_BROKEN(src) && (isCrowbar(I) || isWrench(I)) && !allowed(user))
		return TRUE
	return ..()

/obj/machinery/button/sentry
	name = "sentry switch"
	desc = "A guarded switch for the local sentries."
	req_access = list(access_mechanicus_command)
	var/linked_area

/obj/machinery/button/sentry/activate(mob/living/user)
	if(!user || !allowed(user) || operating)
		return
	var/area/zone = linked_area ? locate(linked_area) : get_area(src)
	if(!zone)
		return
	var/list/mounts = list()
	var/safe = FALSE
	for(var/obj/machinery/field_turret/emplacement/S in zone)
		mounts += S
		if(S.armed)
			safe = TRUE
	if(!length(mounts))
		to_chat(user, SPAN_WARNING("No sentries are connected."))
		return
	var/count = 0
	for(var/obj/machinery/field_turret/emplacement/S in mounts)
		if(safe)
			S.disarm()
		else if(S.arm())
			count++
	to_chat(user, SPAN_NOTICE("[count] of [length(mounts)] sentries armed."))
	..()

/obj/landmark/chaos_bridge_sentry
	name = "Blood Pact sentry pod"
	icon = 'icons/map_project/port/field_pods.dmi'
	icon_state = "pact"

/obj/landmark/chaos_bridge_sentry/Initialize()
	. = ..()
	var/turf/site = get_turf(src)
	var/obj/machinery/field_turret/S = mount_field_gun(site, new /obj/item/gun/energy/lasgun/kantrael/bloodpact(site), dir)
	S.icon = icon
	S.layer = ABOVE_WINDOW_LAYER
	S.pixel_x = pixel_x
	S.pixel_y = pixel_y
	S.atom_flags |= ATOM_FLAG_ADJACENT_EXCEPTION
	S.setting = SENTRY_ALL
	S.spare_cultists = TRUE
	S.arm()
	return INITIALIZE_HINT_QDEL

#undef SENTRY_RANGE
#undef SENTRY_SCENT
#undef SENTRY_ALL
#undef SENTRY_IMPERIAL
