/obj/structure/stone_burner
	name = "stone burner"
	desc = "A short cylinder of black glass sits above a block of the same material. A thick cable joins the two."
	icon = 'icons/map_project/port/stone_burner.dmi'
	icon_state = "idle"
	anchored = FALSE
	density = TRUE
	var/armed = FALSE

/obj/structure/stone_burner/examine(mob/user)
	. = ..()
	if(armed)
		to_chat(user, SPAN_DANGER("The cylinder is glowing. Get behind a wall!"))
	else
		to_chat(user, SPAN_NOTICE("Use an empty hand to arm it. The ten-second fuse cannot be stopped."))

/obj/structure/stone_burner/attack_hand(mob/living/user)
	if(armed || !istype(user) || !CanPhysicallyInteract(user) || user.incapacitated())
		return
	if(alert(user, "Arm the stone burner? You have ten seconds to get behind a wall.", "Stone Burner", "Arm", "Cancel") != "Arm")
		return
	if(QDELETED(src) || QDELETED(user) || armed || !isturf(loc) || user.incapacitated() || !CanPhysicallyInteract(user))
		return
	armed = TRUE
	anchored = TRUE
	icon_state = "armed"
	set_light(4, 1, COLOR_ORANGE)
	log_and_message_admins("armed a stone burner at [get_area(src)] ([x], [y], [z]).", user)
	visible_message(SPAN_DANGER("The stone burner begins to glow!"))
	addtimer(new Callback(src, PROC_REF(detonate)), 10 SECONDS)

/obj/structure/stone_burner/proc/detonate()
	var/turf/origin = get_turf(src)
	if(!origin)
		qdel(src)
		return
	playsound(origin, 'sound/effects/cannonade_fire.ogg', 100, FALSE, 55)
	set_light(12, 2, "#fff2db")
	visible_message(SPAN_DANGER("The stone burner flares white!"))

	// Only trace rays to living targets. Never enumerate the entire flash radius.
	for(var/mob/living/M in GLOB.alive_mobs)
		if(M.z != origin.z)
			continue
		CHECK_TICK
		if(QDELETED(M) || !isturf(M.loc) || M.stat == DEAD || (M.status_flags & GODMODE))
			continue
		var/distance_squared = (origin.x - M.x) ** 2 + (origin.y - M.y) ** 2
		if(distance_squared > 120 * 120)
			continue
		var/distance = sqrt(distance_squared)
		var/transmission = trace_pulse(origin, M.loc, distance <= 80)
		if(transmission)
			expose(M, distance, transmission)

	// Only the immediate surroundings can catch fire.
	for(var/turf/simulated/floor/F in range(3, origin))
		if(F.z != origin.z || trace_pulse(origin, F) < 1)
			continue
		var/datum/gas_mixture/air = F.return_air()
		air?.add_thermal_energy(15000)
		F.hotspot_expose(1200, CELL_VOLUME)
		for(var/obj/item/I in F)
			I.fire_act(air, 1200, CELL_VOLUME)
			CHECK_TICK
		CHECK_TICK
	QDEL_IN(src, 0.5 SECONDS)

// Walk tile boundaries in order. A ray through a corner cannot slip between two walls.
/obj/structure/stone_burner/proc/trace_pulse(turf/origin, turf/target, check_glass = TRUE)
	if(!target || origin.z != target.z || origin.is_opaque())
		return 0
	var/dx = abs(target.x - origin.x)
	var/dy = abs(target.y - origin.y)
	var/sx = sign(target.x - origin.x)
	var/sy = sign(target.y - origin.y)
	var/next_x = dy
	var/next_y = dx
	var/turf/current = origin
	var/transmission = 1
	while(current != target)
		var/move_x = next_x <= next_y
		var/move_y = next_y <= next_x
		if(move_x && move_y)
			var/turf/side = locate(current.x + sx, current.y, origin.z)
			if(side.is_opaque())
				side = locate(current.x, current.y + sy, origin.z)
				if(side.is_opaque())
					return 0
		var/turf/step_to = locate(current.x + move_x * sx, current.y + move_y * sy, origin.z)
		if(step_to.is_opaque())
			return 0
		if(check_glass && transmission > 0.25)
			for(var/obj/structure/window/W in step_to)
				if(W.density && (W.is_fulltile() || (W.dir & get_dir(step_to, current))))
					transmission = min(transmission, W.reinf_material ? 0.25 : 0.6)
			for(var/obj/structure/window/W in current)
				if(W.density && !W.is_fulltile() && (W.dir & get_dir(current, step_to)))
					transmission = min(transmission, W.reinf_material ? 0.25 : 0.6)
		current = step_to
		if(move_x)
			next_x += 2 * dy
		if(move_y)
			next_y += 2 * dx
	return transmission

/obj/structure/stone_burner/proc/expose(mob/living/M, distance, transmission)
	var/protection = M.eyecheck()
	if(protection < FLASH_PROTECTION_MAJOR && M.flash_eyes(FLASH_PROTECTION_MAJOR))
		var/exposure = 1 / (1 + max(0, protection) * 2)
		var/blind_ticks = max(2, 60 * (1 - distance / 120) ** 2)
		if(ishuman(M))
			var/mob/living/carbon/human/H = M
			blind_ticks *= H.getFlashMod()
			var/obj/item/organ/internal/eyes/eyes = H.internal_organs_by_name[H.species.vision_organ]
			if(istype(eyes))
				eyes.take_internal_damage(round(exposure * 55 / (1 + (distance / 12) ** 2), 0.1))
		M.eye_blind = max(M.eye_blind, round(blind_ticks * exposure))

	if(distance > 80)
		return
	var/heat = 420 / (1 + (distance / 6) ** 2)
	var/temperature = distance <= 12 ? 1200 : 600
	var/burn = heat * transmission * (1 - M.get_heat_protection(temperature))
	if(burn <= 0)
		return
	// Avoid applying a trivial burn to every limb at long range.
	if(distance > 25)
		M.apply_damage(burn, DAMAGE_BURN)
		return
	M.burn_skin(burn)
	if(!QDELETED(M) && distance <= 12 && burn >= 60)
		M.adjust_fire_stacks(4)
		M.IgniteMob()
