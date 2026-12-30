/mob/living
	var/next_concussion = 0
	var/last_close_shot = -10
	var/close_shots = 0

/mob/living/proc/ballistic_concussion(distance)
	if(!client || client.eye != src || world.time < next_concussion)
		return
	next_concussion = world.time + 2

	var/kick = distance <= 1 ? 4 : (distance <= 3 ? 2 : 1)
	var/offset = pick(-1, 1) * kick
	var/base_x = client.pixel_x
	var/base_y = client.pixel_y
	animate(client, pixel_x = base_x + offset, pixel_y = base_y + pick(-1, 1), time = 0.5, flags = ANIMATION_PARALLEL)
	animate(pixel_x = base_x - offset, pixel_y = base_y, time = 0.5)
	animate(pixel_x = base_x, pixel_y = base_y, time = 1)

	if(distance > 1)
		return
	close_shots = world.time - last_close_shot < 10 ? close_shots + 1 : 1
	last_close_shot = world.time
	if(close_shots < 2)
		return

	// A separate overlay leaves medical blur alone.
	var/obj/screen/fullscreen/blur = overlay_fullscreen("concussion", /obj/screen/fullscreen/blurry)
	if(blur)
		blur.alpha = close_shots == 2 ? 35 : 60
		clear_fullscreen("concussion", 2)
	if(close_shots >= 3)
		next_concussion = world.time + 10

/*
adds a dizziness amount to a mob
use this rather than directly changing var/dizziness
since this ensures that the dizzy_process proc is started
currently only humans get dizzy

value of dizziness ranges from 0 to 1000
below 100 is not dizzy
*/

/mob/var/dizziness = 0//Carbon
/mob/var/is_dizzy = 0

/mob/proc/make_dizzy(amount)
	if(!istype(src, /mob/living/carbon/human)) // for the moment, only humans get dizzy
		return

	dizziness = min(1000, dizziness + amount)	// store what will be new value
													// clamped to max 1000
	if(dizziness > 100 && !is_dizzy)
		spawn(0)
			dizzy_process()


/*
dizzy process - wiggles the client's pixel offset over time
spawned from make_dizzy(), will terminate automatically when dizziness gets <100
note dizziness decrements automatically in the mob's Life() proc.
*/
/mob/proc/dizzy_process()
	is_dizzy = 1
	while(dizziness > 100)
		if(client)
			var/amplitude = dizziness*(sin(dizziness * 0.044 * world.time) + 1) / 70
			client.pixel_x = amplitude * sin(0.008 * dizziness * world.time)
			client.pixel_y = amplitude * cos(0.008 * dizziness * world.time)

		sleep(1)
	//endwhile - reset the pixel offsets to zero
	is_dizzy = 0
	if(client)
		client.pixel_x = 0
		client.pixel_y = 0

// jitteriness - copy+paste of dizziness
/mob/var/is_jittery = 0
/mob/var/jitteriness = 0//Carbon

/mob/proc/make_jittery(amount)
	return //Only for living/carbon/human

/mob/living/carbon/human/make_jittery(amount)
	if(!istype(src, /mob/living/carbon/human)) // for the moment, only humans get jittery
		return
	if(!jittery_damage())
		return //Robotic hearts don't get jittery.
	jitteriness = min(1000, jitteriness + amount)	// store what will be new value
													// clamped to max 1000
	if(jitteriness > 100 && !is_jittery)
		spawn(0)
			jittery_process()

// Typo from the original coder here, below lies the jitteriness process. So make of his code what you will, the previous comment here was just a copypaste of the above.
/mob/proc/jittery_process()
	is_jittery = 1
	while(jitteriness > 100)
		var/amplitude = min(4, jitteriness / 100)
		do_jitter(amplitude)
		sleep(1)
	//endwhile - reset the pixel offsets to zero
	is_jittery = 0
	do_jitter(0)

/mob/proc/do_jitter(amplitude)
	pixel_x = default_pixel_x + rand(-amplitude, amplitude)
	pixel_y = default_pixel_y + rand(-amplitude/3, amplitude/3)

//handles up-down floaty effect in space and zero-gravity
/mob/var/is_floating = 0
/mob/var/floatiness = 0

/mob/proc/update_floating()

	if(anchored || buckled || has_gravity())
		make_floating(0)
		return

	if(check_space_footing())
		make_floating(0)
		return

	make_floating(1)
	return

/mob/proc/make_floating(n)
	floatiness = n

	if(floatiness && !is_floating)
		start_floating()
	else if(!floatiness && is_floating)
		stop_floating()

/mob/proc/start_floating()

	is_floating = 1

	var/amplitude = 2 //maximum displacement from original position
	var/period = 36 //time taken for the mob to go up -> down -> original position, in deciseconds. Should be multiple of 4

	var/top = default_pixel_z + amplitude
	var/bottom = default_pixel_z - amplitude
	var/half_period = period / 2
	var/quarter_period = period / 4

	animate(src, pixel_z = top, time = quarter_period, easing = SINE_EASING | EASE_OUT, loop = -1)		//up
	animate(pixel_z = bottom, time = half_period, easing = SINE_EASING, loop = -1)						//down
	animate(pixel_z = default_pixel_z, time = quarter_period, easing = SINE_EASING | EASE_IN, loop = -1)			//back

/mob/proc/stop_floating()
	animate(src, pixel_z = default_pixel_z, time = 5, easing = SINE_EASING | EASE_IN) //halt animation
	//reset the pixel offsets to zero
	is_floating = 0

/atom/movable/proc/do_windup_animation(atom/A, windup_time)
	var/pixel_x_diff = 0
	var/pixel_y_diff = 0
	var/direction = get_dir(src, A)
	if(direction & NORTH)
		pixel_y_diff = -8
	else if(direction & SOUTH)
		pixel_y_diff = 8

	if(direction & EAST)
		pixel_x_diff = -8
	else if(direction & WEST)
		pixel_x_diff = 8

	var/default_pixel_x = initial(pixel_x)
	var/default_pixel_y = initial(pixel_y)
	var/mob/mob = src
	if(istype(mob))
		default_pixel_x = mob.default_pixel_x
		default_pixel_y = mob.default_pixel_y

	animate(src, pixel_x = pixel_x + pixel_x_diff, pixel_y = pixel_y + pixel_y_diff, time = windup_time - 2)
	animate(pixel_x = default_pixel_x, pixel_y = default_pixel_y, time = 2)

/atom/movable/proc/do_attack_animation(atom/A)

	var/pixel_x_diff = 0
	var/pixel_y_diff = 0
	var/direction = get_dir(src, A)
	switch(direction)
		if(NORTH)
			pixel_y_diff = 8
		if(SOUTH)
			pixel_y_diff = -8
		if(EAST)
			pixel_x_diff = 8
		if(WEST)
			pixel_x_diff = -8
		if(NORTHEAST)
			pixel_x_diff = 8
			pixel_y_diff = 8
		if(NORTHWEST)
			pixel_x_diff = -8
			pixel_y_diff = 8
		if(SOUTHEAST)
			pixel_x_diff = 8
			pixel_y_diff = -8
		if(SOUTHWEST)
			pixel_x_diff = -8
			pixel_y_diff = -8

	var/default_pixel_x = initial(pixel_x)
	var/default_pixel_y = initial(pixel_y)
	var/mob/mob = src
	if(istype(mob))
		default_pixel_x = mob.default_pixel_x
		default_pixel_y = mob.default_pixel_y

	animate(src, pixel_x = pixel_x + pixel_x_diff, pixel_y = pixel_y + pixel_y_diff, time = 2)
	animate(pixel_x = default_pixel_x, pixel_y = default_pixel_y, time = 2)

/atom/movable/proc/do_attack_effect(atom/A, effect) //Simple effects for telegraphing or marking attack locations
	if (effect)
		var/image/I = image('icons/effects/effects.dmi', A, effect, ABOVE_PROJECTILE_LAYER)

		if (!I)
			return

		flick_overlay(I, GLOB.clients, 10)

		// And animate the attack!
		animate(
			I,
			alpha = 175,
			transform = matrix().Update(scale_x = 0.75, scale_y = 0.75),
			pixel_x = 0,
			pixel_y = 0,
			pixel_z = 0,
			time = 3
		)
		animate(time = 1)
		animate(alpha = 0, time = 3, easing = CIRCULAR_EASING|EASE_OUT)

/mob/do_attack_animation(atom/A, swipe)
	..(A)
	if(swipe)
		melee_swipe(get_turf(A), swipe)
	is_floating = 0 // If we were without gravity, the bouncing animation got stopped, so we make sure we restart the bouncing after the next movement.

	// What icon do we use for the attack?
	var/image/I
	var/obj/item/active_hand = get_active_hand()
	if (active_hand)
		I = image(active_hand.icon, swipe ? get_turf(A) : A, active_hand.icon_state, A.layer + 1)
	else // Attacked with a fist?
		return

	// Who can see the attack?
	var/list/viewing = list()
	for (var/mob/M in viewers(A))
		if (M.client)
			viewing |= M.client
	flick_overlay(I, viewing, 5) // 5 ticks/half a second

	// Scale the icon.
	I.SetTransform(scale = 0.75)
	// Set the direction of the icon animation.
	var/direction = get_dir(src, A)
	if(direction & NORTH)
		I.pixel_y = -16
	else if(direction & SOUTH)
		I.pixel_y = 16

	if(direction & EAST)
		I.pixel_x = -16
	else if(direction & WEST)
		I.pixel_x = 16

	if(!direction) // Attacked self?!
		I.pixel_z = 16

	// And animate the attack!
	if(swipe && swipe != "thrust" && direction)
		var/angle = dir2angle(direction) - 90
		I.transform = matrix().Scale(0.75).Turn(angle - 45)
		animate(I, transform = matrix().Scale(0.75).Turn(angle + 45), alpha = 175, pixel_x = 0, pixel_y = 0, time = 3)
	else
		animate(I, alpha = 175, pixel_x = 0, pixel_y = 0, pixel_z = 0, time = 3)

/mob/proc/spin(spintime, speed)
	set waitfor = FALSE
	if (!spintime || !speed)
		return
	spintime = clamp(spintime, 1, 10 SECONDS)
	speed = clamp(speed, 1, 2 SECONDS)
	var/D = dir
	while(spintime >= speed)
		sleep(speed)
		switch(D)
			if(NORTH)
				D = EAST
			if(SOUTH)
				D = WEST
			if(EAST)
				D = SOUTH
			if(WEST)
				D = NORTH
		set_dir(D)
		spintime -= speed

/mob/proc/phase_in(turf/T)
	if(!T)
		return

	playsound(T, 'sound/effects/phasein.ogg', 25, 1)
	playsound(T, 'sound/effects/sparks2.ogg', 50, 1)
	anim(src,'icons/mob/mob.dmi',,"phasein",,dir)

/mob/proc/phase_out(turf/T)
	if(!T)
		return
	playsound(T, "sparks", 50, 1)
	anim(src,'icons/mob/mob.dmi',,"phaseout",,dir)

/mob/living/proc/on_structure_offset(offset = 0)
	if(offset)
		var/check = default_pixel_z + offset
		if(pixel_z != check)
			animate(src, pixel_z = check, time = 2, easing = SINE_EASING)
	else if(pixel_z != default_pixel_z)
		var/turf/T = get_turf(src)
		for(var/obj/structure/S in T.contents)
			if(S && S.mob_offset)
				return
		animate(src, pixel_z = default_pixel_z, time = 2, easing = SINE_EASING)

/mob/living/Move()
	. = ..()
	on_structure_offset(0)

/mob/var/waddling = FALSE

/mob/proc/waddle()
	var/mob/living/L = src

	if (!istype(L) || L.incapacitated() || L.lying)
		return

	animate(L, pixel_z = 4, time = 0)
	animate(
		pixel_z = 0,
		transform = matrix().Update(rotation = pick(-12, 0, 12)),
		time = 2
	)
	animate(pixel_z = 0, transform = matrix(), time = 0)

/mob/proc/make_waddle()
	waddling = TRUE
	GLOB.moved_event.register(src, src, PROC_REF(waddle))

/mob/proc/stop_waddle()
	waddling = FALSE
	GLOB.moved_event.unregister(src, src, PROC_REF(waddle))

/proc/remove_images_from_clients(image/I, list/show_to)
	for(var/client/C in show_to)
		C.images -= I
		qdel(I)

// Anchor the strike to the tile, even when the victim sidesteps.
/mob/proc/melee_swipe(turf/site, style)
	if(!site)
		return
	var/obj/temporary/melee_swipe/swipe = new(site, 4, 'icons/map_project/port/melee_swipes.dmi', style)
	var/direction = get_dir(src, site)
	if(direction && style != "bite")
		swipe.transform = matrix().Turn(dir2angle(direction) - 90)
	flick(style, swipe)
	return swipe

/obj/item/proc/melee_swipe_style()
	if(istype(src, /obj/item/material/twohanded/spear) || istype(src, /obj/item/material/twohanded/ravenor/axe/spear))
		return "thrust"
	if(edge)
		return "cut"
	return sharp ? "thrust" : "blunt"

/datum/unarmed_attack/proc/melee_swipe_style()
	if(istype(src, /datum/unarmed_attack/claws))
		return "claw"
	if(istype(src, /datum/unarmed_attack/bite))
		return "bite"
	return "blunt"

/obj/temporary/melee_swipe
	layer = ABOVE_PROJECTILE_LAYER
