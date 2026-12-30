/obj/machinery/door/airlock
	var/servo_guarded = FALSE
	var/next_skull_sound = 0

// The two skulls on a guarded door share a cue.
/obj/machinery/door/airlock/proc/whir_sentry()
	if(!servo_guarded || world.time < next_skull_sound)
		return FALSE
	for(var/obj/machinery/servo_turret/gun in range(1, src))
		if(gun.guarded_door() == src && gun.play_skull_sound(src))
			return TRUE
	return FALSE

/obj/machinery/servo_turret
	name = "servo-skull sentry"
	desc = "A servo-skull wired into a recessed heavy autogun. Its targeting circuit runs to the adjacent airlock."
	icon = 'icons/map_project/port/objects.dmi'
	icon_state = "uac_sentry2"
	layer = ABOVE_OBJ_LAYER
	anchored = TRUE
	density = FALSE
	init_flags = 0
	health_max = 300
	health_min_damage = 5
	idle_power_usage = 25
	var/door_dir
	var/rounds = 100
	var/firing = FALSE

/obj/machinery/servo_turret/Initialize()
	. = ..()
	var/image/skull = image('icons/map_project/creatures.dmi', icon_state = "servoskull", dir = dir)
	skull.pixel_y = -2
	AddOverlays(skull)

/obj/machinery/servo_turret/power_change()
	var/was_off = !is_powered()
	. = ..()
	if(was_off && operable() && GAME_STATE == RUNLEVEL_GAME)
		play_skull_sound(guarded_door(), TRUE)

/obj/machinery/servo_turret/proc/play_skull_sound(obj/machinery/door/airlock/door, starting = FALSE)
	if(!door?.servo_guarded || world.time < door.next_skull_sound || inoperable())
		return FALSE
	// The wall itself has no atmosphere for sound propagation.
	var/turf/muzzle = get_step(src, dir)
	if(!muzzle || muzzle.density)
		return FALSE
	door.next_skull_sound = world.time + 8 SECONDS
	if(starting)
		playsound(muzzle, 'sound/warhammer/machinery/sentry_start.ogg', 29, FALSE, 3 - world.view)
	else
		playsound(muzzle, 'sound/warhammer/machinery/servoskull_whir.ogg', 23, FALSE, 3 - world.view)
	return TRUE

/obj/machinery/servo_turret/examine(mob/user)
	. = ..()
	if(Adjacent(user))
		to_chat(user, SPAN_NOTICE("The ammunition counter reads [rounds]/100."))

/obj/machinery/servo_turret/proc/guarded_door()
	if(!door_dir || !istype(loc, /turf/simulated/wall))
		return
	return locate(/obj/machinery/door/airlock) in get_step(src, door_dir)

/obj/machinery/servo_turret/proc/clear_shot(turf/muzzle, mob/living/target)
	if(!muzzle || muzzle.density || !isturf(target.loc) || get_area(muzzle) != get_area(target) || !(target in view(8, muzzle)))
		return FALSE
	for(var/turf/T in getline(muzzle, target))
		if(T.density || T.opacity)
			return FALSE
		for(var/obj/O in T)
			if(O.density && !istype(O, /obj/structure/table) && !istype(O, /obj/item/projectile))
				return FALSE
		for(var/mob/living/M in T)
			if(M != target)
				return FALSE
	return TRUE

/obj/machinery/servo_turret/proc/engage(obj/machinery/door/airlock/door, mob/living/target)
	set waitfor = FALSE
	if(firing || !rounds)
		return
	firing = TRUE
	var/acquiring = TRUE
	sleep(1)
	while(!QDELETED(src) && rounds && !inoperable())
		if(QDELETED(door) || !door.servo_guarded || guarded_door() != door || QDELETED(target) || target.stat == DEAD || door.check_access_list(target.GetAccess()))
			break
		// The barrel projects through the wall onto the first open tile.
		var/turf/muzzle = get_step(src, dir)
		if(!clear_shot(muzzle, target))
			break
		var/obj/item/projectile/bullet/rifle/heavy/servo/slug = new(muzzle)
		slug.door = door
		slug.life_span = max(1, get_dist(muzzle, target))
		slug.shot_from = name
		if(acquiring)
			acquiring = FALSE
			play_skull_sound(door)
		rounds--
		playsound(muzzle, 'sound/warhammer/gunshot/auto3.ogg', 75, TRUE)
		slug.launch(target, get_exposed_defense_zone(target))
		sleep(1)
	firing = FALSE

/obj/item/projectile/bullet/rifle/heavy/servo
	ballistic_concussion = TRUE
	var/obj/machinery/door/airlock/door

// A bystander, closing door or changed ID can invalidate a shot already in flight.
/obj/item/projectile/bullet/rifle/heavy/servo/Bump(atom/A, forced)
	var/mob/living/M = A
	if(M != original || !istype(M) || QDELETED(door) || door.check_access_list(M.GetAccess()))
		qdel(src)
		return TRUE
	return ..()
