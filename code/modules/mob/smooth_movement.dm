// Keep key order through short gaps in +REP without extending a released tap.
#define MOVEMENT_HELD_TIMEOUT 3
#define MOVEMENT_TAP_BUFFER 1

/datum/movement_input
	var/list/held = list()
	var/pending
	var/pending_until
	var/resume_until

/datum/movement_input/proc/press(binding, now)
	var/count = length(held)
	var/newest = count ? held[count] : null
	var/grace = 2 * world.tick_lag
	// A live, newer key kept repeating after this binding went silent.
	if(count > 1 && binding != newest && now >= resume_until && held[binding] && held[newest] - MOVEMENT_HELD_TIMEOUT >= held[binding] + grace)
		held -= binding
	if(isnull(held[binding]) || (count == 1 && held[binding] <= now))
		pending = binding
		pending_until = now + MOVEMENT_TAP_BUFFER
		resume_until = null
	else if(held[newest] <= now && (!resume_until || held[newest] > resume_until))
		// Give the preferred key one window, even if several older keys repeat.
		resume_until = now + grace
	held[binding] = now + MOVEMENT_HELD_TIMEOUT

/datum/movement_input/proc/release(binding)
	if(length(held) && held[length(held)] == binding)
		resume_until = null
	held -= binding

/datum/movement_input/proc/clear_tap()
	pending = null
	pending_until = null

/datum/movement_input/proc/next_key(now)
	if(pending && now <= pending_until)
		return pending
	while(length(held))
		var/key_name = held[length(held)]
		if(held[key_name] > now)
			return key_name
		if(now < resume_until)
			return
		resume_until = null
		held -= key_name

/client
	var/datum/movement_input/movement_input

/client/proc/install_movement_releases()
	var/list/keys = list("North", "South", "East", "West", "CTRL+W", "CTRL+S", "CTRL+D", "CTRL+A")
	var/list/hotkeys = keys + list("W", "S", "D", "A")
	for(var/layout in list("macro", "borgmacro", "hotkeymode", "borghotkeymode"))
		var/list/bindings = (layout == "hotkeymode" || layout == "borghotkeymode") ? hotkeys : keys
		for(var/i = 1 to length(bindings))
			var/key_name = bindings[i]
			var/binding = replacetext(key_name, "CTRL+", "")
			winset(src, "move-release-[layout]-[i]", "parent=[layout];name=[key_name]+UP;command=\".release-move [binding]\"")

/client/verb/release_movement_key(binding as text)
	set name = ".release-move"
	set instant = TRUE
	if(!user_acted(src) || !movement_input || !movement_input.held[binding])
		return
	movement_input.release(binding)
	if(movement_input.pending == binding && world.time <= movement_input.pending_until)
		finish_movement_tap(movement_input, binding)

/client/proc/can_buffer_movement()
	return isliving(mob) && mob.stat == CONSCIOUS && isturf(mob.loc) && !mob.buckled && !mob.eyeobj && !mob.control_object && !istype(mob.pulledby, /obj/structure/bed/chair/wheelchair)

/client/proc/press_movement_key(binding)
	if(!movement_input)
		movement_input = new
	movement_input.press(binding, world.time)
	// Only a fresh repeat can advance a held key if focus is lost.
	if(movement_input.next_key(world.time) != binding)
		return
	var/datum/movement_handler/mob/delay/delay = mob.GetMovementHandler(/datum/movement_handler/mob/delay)
	if(delay && delay.remaining() > 0)
		return
	movement_input.clear_tap()
	move_from_input(turn(movement_key_direction(binding), -dir2angle(dir)))

/client/proc/finish_movement_tap(datum/movement_input/input_state, binding)
	set waitfor = FALSE
	if(!can_buffer_movement())
		return
	var/mob/actor = mob
	var/deadline = input_state.pending_until
	var/datum/movement_handler/mob/delay/delay = mob.GetMovementHandler(/datum/movement_handler/mob/delay)
	if(delay && delay.remaining() > 0)
		if(world.time + delay.remaining() > deadline)
			return
		sleep(ceil(delay.remaining() / world.tick_lag) * world.tick_lag)
	if(mob != actor || movement_input != input_state || !can_buffer_movement() || world.time > deadline)
		return
	if(input_state.pending != binding || input_state.pending_until != deadline || input_state.held[binding])
		return
	input_state.clear_tap()
	move_from_input(turn(movement_key_direction(binding), -dir2angle(dir)))

#undef MOVEMENT_HELD_TIMEOUT
#undef MOVEMENT_TAP_BUFFER

/datum/movement_handler/mob/delay/proc/remaining()
	return next_move - world.time

/datum/movement_handler/delay/proc/remaining()
	return next_move - world.time

/atom/movable
	var/tmp/previous_glide

/atom/movable/proc/reset_step_state()
	if(!isnull(previous_glide))
		glide_size = previous_glide
		previous_glide = null

/mob/reset_step_state()
	..()
	// A push or swap can move us while finish_movement_tap() sleeps.
	if(client?.movement_input?.pending)
		client.movement_input.clear_tap()

/atom/movable/proc/apply_step_glide(turf/origin, duration)
	if(!origin || !isturf(loc) || z != origin.z || get_dist(origin, src) != 1)
		return
	if(isnull(previous_glide))
		previous_glide = glide_size
	var/distance = (origin.x != x && origin.y != y) ? sqrt(2) : 1
	glide_size = world.icon_size * distance / max(1, ceil(duration / world.tick_lag))
	if(isobj(src))
		var/obj/O = src
		O.buckled_mob?.apply_step_glide(origin, duration)

/mob
	var/tmp/list/step_followers

/mob/proc/step_follower(atom/movable/follower, direction)
	var/turf/origin = follower.loc
	step(follower, direction)
	if(follower && follower.loc != origin)
		LAZYSET(step_followers, follower, origin)

/mob/proc/finish_step_glide(turf/origin)
	var/datum/movement_handler/mob/delay/delay = GetMovementHandler(/datum/movement_handler/mob/delay)
	if(delay)
		var/duration = delay.remaining()
		apply_step_glide(origin, duration)
		for(var/atom/movable/follower in step_followers)
			follower.apply_step_glide(step_followers[follower], duration)
	step_followers = null
