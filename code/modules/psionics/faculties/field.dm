// Tile patterns adapted from Monkestation/Vanderlin. See docs/psionics.md.
/singleton/psionic_power/focused/field
	abstract_type = /singleton/psionic_power/focused/field
	human_only = FALSE
	aim_hint = "a tile"
	windup = 2 SECONDS
	var/impact_sound
	var/preview = TRUE
	var/aim_at_tile = TRUE
	var/expand_without_damage = FALSE
	var/travelling_orb = FALSE

/proc/psi_step_clear(turf/origin, turf/destination)
	if(!origin || !destination || origin.z != destination.z || destination.density || LinkBlocked(origin, destination) || (locate(/obj/kine_barrier) in destination))
		return FALSE
	if(origin.x != destination.x && origin.y != destination.y)
		var/turf/A = locate(origin.x, destination.y, origin.z)
		var/turf/B = locate(destination.x, origin.y, origin.z)
		return (psi_step_clear(origin, A) && psi_step_clear(A, destination)) || (psi_step_clear(origin, B) && psi_step_clear(B, destination))
	return TRUE

/proc/warp_shield_at(turf/T)
	for(var/obj/shield/S in T)
		if(S.density && S.gen?.check_flag(MODEFLAG_HYPERKINETIC | MODEFLAG_PHOTONIC))
			return S
	for(var/obj/machinery/shieldwall/W in T)
		if(W.density && W.gen_primary?.active && W.gen_secondary?.active)
			return W

/proc/absorb_warp_hit(obj/barrier, damage)
	if(istype(barrier, /obj/shield))
		var/obj/shield/S = barrier
		S.absorb_warp(damage)
	else if(istype(barrier, /obj/machinery/shieldwall))
		var/obj/machinery/shieldwall/W = barrier
		W.absorb_warp(damage)

/proc/psi_path_clear(turf/origin, turf/destination, block_warp = FALSE, list/interceptions)
	if(!origin || !destination || origin.z != destination.z)
		return FALSE
	var/turf/last = origin
	for(var/turf/T in getline(origin, destination))
		if(T != last && !psi_step_clear(last, T))
			return FALSE
		if(block_warp && T != origin)
			var/obj/S = warp_shield_at(T)
			if(S)
				if(interceptions)
					if(istype(S, /obj/shield))
						var/obj/shield/segment = S
						interceptions[segment.gen] = S
					else
						var/obj/machinery/shieldwall/wall = S
						interceptions[wall.gen_primary] = S
				return FALSE
		last = T
	return TRUE

/proc/intercept_warp_attack(turf/origin, turf/mark, damage)
	var/list/interceptions = list()
	if(psi_path_clear(origin, mark, TRUE, interceptions))
		return FALSE
	for(var/gen in interceptions)
		absorb_warp_hit(interceptions[gen], damage)
	return TRUE

/singleton/psionic_power/focused/field/valid_target(mob/living/caster, atom/target)
	if(!reach)
		return caster == target
	if(!target || (!isturf(target) && !isturf(target.loc)))
		return FALSE
	var/turf/T = get_turf(target)
	var/turf/origin = caster.psi_origin()
	return T && T != origin && origin?.z == T.z && (T in view(reach, origin)) && psi_path_clear(origin, T)

/singleton/psionic_power/focused/field/proc/pattern(turf/origin, turf/mark, grade, area_radius)
	if(!area_radius)
		return list(mark)
	var/list/tiles = list()
	for(var/turf/T in range(area_radius, mark))
		if(psi_path_clear(mark, T))
			tiles += T
	return tiles

/singleton/psionic_power/focused/field/proc/line_tiles(turf/origin, turf/mark)
	var/list/tiles = list()
	var/distance = get_dist(origin, mark)
	if(!distance)
		return tiles
	var/turf/last = origin
	for(var/i = 1 to reach)
		var/turf/T = locate(origin.x + round((mark.x - origin.x) * i / distance, 1), origin.y + round((mark.y - origin.y) * i / distance, 1), origin.z)
		if(!psi_step_clear(last, T))
			break
		tiles += T
		last = T
	return tiles

/singleton/psionic_power/focused/field/proc/channel_time(grade)
	return windup

/singleton/psionic_power/focused/field/begin_cast(mob/living/user, atom/target, grade)
	set waitfor = FALSE
	var/datum/mind/caster_mind = user.mind
	var/datum/psi_complexus/source = user.psi
	var/break_serial = user.poise_break_serial
	var/delay = channel_time(grade)
	var/mob/observer/eye/astral/eye = source.projection
	var/turf/origin = user.psi_origin()
	var/turf/mark = reach ? get_turf(target) : origin
	if(aim_at_tile && reach)
		target = mark
	var/obj/item/metamagic_rod/rod = (damage_die || expand_without_damage) ? user.ready_metamagic_rod() : null
	var/area_radius = cast_radius(grade, rod)
	var/expanded = area_radius > radius(grade)
	var/list/area_tiles = pattern(origin, mark, grade, area_radius)
	user.visible_message(SPAN_WARNING("\The [user] begins channelling [name]!"))
	if(preview)
		for(var/turf/T in area_tiles)
			if(!psi_path_clear(origin, T))
				continue
			var/obj/temporary/rune = new(T, delay, 'icons/map_project/port/psi_effects.dmi', "trap")
			rune.color = faculty == PSI_PYROMANCY ? "#ff7326" : "#82d6ff"
			rune.alpha = 60
			animate(rune, alpha = 220, time = delay)
	if(!do_after(user, delay, user.loc, DO_DEFAULT | DO_USER_UNIQUE_ACT))
		return
	if(QDELETED(user) || QDELETED(target) || !user.psi_channel_intact(caster_mind, source, break_serial) || source.projection != eye || user.psi_origin() != origin || !available_to(source) || effect_grade(user) < grade)
		return
	if(!psi_path_clear(origin, mark) || !(mark in view(max(1, reach), origin)))
		return
	if(!aim_at_tile && (target.loc != mark || !valid_target(user, target)))
		return
	if(expanded && (QDELETED(rod) || !rod.discharge(user)))
		return
	if(impact_sound)
		playsound(origin, impact_sound, 60)
	var/damage = damage_die ? roll_damage(grade, expanded ? null : user) : 0
	var/check_shields = damage > 0 && !travelling_orb
	if(check_shields && origin != mark && intercept_warp_attack(origin, mark, damage))
		return
	var/list/clear_tiles = list()
	var/list/interceptions = check_shields ? list() : null
	for(var/turf/T in area_tiles)
		if(psi_path_clear(origin, T, check_shields, interceptions))
			clear_tiles += T
	// A single cast can cover several tiles of the same shield.
	for(var/gen in interceptions)
		absorb_warp_hit(interceptions[gen], damage)
	release(user, target, mark, clear_tiles, grade, area_radius, damage)

/singleton/psionic_power/focused/field/proc/release(mob/living/caster, atom/target, turf/mark, list/tiles, grade, area_radius, damage)
	return

/singleton/psionic_power/focused/field/proc/check_aura_location(mob/living/caster)
	if(!isturf(caster.loc))
		caster.psi?.release_focus(type)

/singleton/psionic_power/focused/field/proc/cast_radius(grade, obj/item/metamagic_rod/rod)
	. = radius(grade)
	if(. && (damage_die || expand_without_damage) && rod?.expands_area)
		.++

/singleton/psionic_power/focused/field/proc/radius(grade)
	return 0

/singleton/psionic_power/focused/field/radial
	abstract_type = /singleton/psionic_power/focused/field/radial
	reach = 0

/singleton/psionic_power/focused/field/radial/pattern(turf/origin, turf/mark, grade, area_radius)
	var/list/tiles = list()
	for(var/turf/T in range(area_radius, origin))
		if(T != origin)
			tiles += T
	return tiles

/singleton/psionic_power/focused/field/wall
	abstract_type = /singleton/psionic_power/focused/field/wall

/singleton/psionic_power/focused/field/wall/radius(grade)
	return grade >= PSI_RANK_ALPHA ? 3 : (grade >= PSI_RANK_GAMMA ? 2 : 1)

/singleton/psionic_power/focused/field/wall/pattern(turf/origin, turf/mark, grade, area_radius)
	var/list/tiles = list(mark)
	var/horizontal = abs(mark.y - origin.y) >= abs(mark.x - origin.x)
	for(var/side in list(-1, 1))
		var/turf/last = mark
		for(var/i = 1 to area_radius)
			var/turf/T = get_step(last, horizontal ? (side > 0 ? EAST : WEST) : (side > 0 ? NORTH : SOUTH))
			if(!psi_step_clear(last, T))
				break
			tiles += T
			last = T
	return tiles

/singleton/psionic_power/focused/field/wall/barrier
	name = "Kine Barrier"
	bar_icon = "barrier"
	windup = 1.5 SECONDS
	faculty = PSI_TELEKINESIS
	min_rank = PSI_RANK_DELTA
	cost = 55
	recharge = 60 SECONDS
	use_description = "Raise a wall of force in 1.5 seconds. It lasts 45/60/75/90/105 seconds and spans 3/5/5/7/7 tiles. Each section has 150/225/325/450/600 integrity. Air passes through."

/singleton/psionic_power/focused/field/wall/barrier/release(mob/living/caster, atom/target, turf/mark, list/tiles, grade)
	for(var/turf/T in tiles)
		if((locate(/mob/living) in T) || turf_contains_dense_objects(T))
			continue
		var/obj/kine_barrier/wall = new(T)
		var/static/list/strengths = list(150, 225, 325, 450, 600)
		var/static/list/lifetimes = list(45, 60, 75, 90, 105)
		wall.set_max_health(strengths[grade - PSI_RANK_DELTA + 1])
		QDEL_IN(wall, lifetimes[grade - PSI_RANK_DELTA + 1] SECONDS)

/obj/kine_barrier
	name = "kine barrier"
	desc = "Air stirs through a shimmering plane of force."
	icon = 'icons/map_project/port/psi_effects.dmi'
	icon_state = "arcynewall"
	anchored = TRUE
	density = TRUE
	health_max = 100
	damage_hitsound = 'sound/effects/EMPulse.ogg'

/obj/kine_barrier/CanPass(atom/movable/mover, turf/target, height = 1.5, air_group = 0)
	if(!mover || !height || air_group)
		return TRUE
	var/obj/item/projectile/P = mover
	return istype(P) && (P.damage_flags() & DAMAGE_FLAG_BYPASS_PSI)

/obj/kine_barrier/bullet_act(obj/item/projectile/P, def_zone)
	if(P.damage_flags() & DAMAGE_FLAG_BYPASS_PSI)
		return PROJECTILE_CONTINUE
	return ..()

/obj/kine_barrier/on_death()
	qdel(src)

/singleton/psionic_power/focused/field/radial/repulse
	name = "Repulsion"
	bar_icon = "repulse"
	windup = 0.75 SECONDS
	faculty = PSI_TELEKINESIS
	min_rank = PSI_RANK_ZETA
	cost = 30
	recharge = 16 SECONDS
	use_sound = 'sound/effects/psi/vanderlin/tail_swing.ogg'
	use_description = "Scatter nearby people and loose items 2-7 tiles within a 2-4 tile radius. Strength, Vigor and size help resist displacement."
	var/shockwave = FALSE

/singleton/psionic_power/focused/field/radial/repulse/shockwave
	name = "Psychic Shockwave"
	bar_icon = "shockwave"
	damage_die = 6
	damage_dice = list(4, 6, 8, 10, 14)
	damage_bonus = list(26, 39, 52, 65, 76)
	windup = 2 SECONDS
	min_rank = PSI_RANK_DELTA
	cost = 60
	recharge = 25 SECONDS
	shockwave = TRUE
	use_sound = 'sound/effects/psi/vanderlin/repulse.ogg'
	impact_sound = 'sound/effects/psi/vanderlin/gravity.ogg'
	use_description = "After two seconds, deal an average of 40/60/80/100/125 brute damage within 2/3/3/4/4 tiles. The blast throws victims 3-7 tiles unless they resist."

/singleton/psionic_power/focused/field/radial/repulse/radius(grade)
	return grade >= PSI_RANK_ALPHA ? 4 : (grade >= PSI_RANK_GAMMA ? 3 : 2)

/singleton/psionic_power/focused/field/radial/repulse/release(mob/living/caster, atom/target, turf/mark, list/tiles, grade, area_radius, damage)
	var/distance = 1 + round(psi_steps(grade))
	var/list/victims = list()
	for(var/turf/T in tiles)
		if(shockwave)
			pulse(T, 5)
		for(var/atom/movable/A in T)
			if(isliving(A) || (!shockwave && isitem(A) && A.simulated))
				victims += A
	for(var/atom/movable/A in victims)
		if(QDELETED(A) || A == caster || !isturf(A.loc))
			continue
		if(isliving(A))
			var/mob/living/L = A
			if(L.stat == DEAD || L.deflect_psionic_attack(caster))
				continue
			if(shockwave)
				L.apply_damage(damage, DAMAGE_BRUTE, damage_flags = DAMAGE_FLAG_DISPERSED, armor_pen = psi_force_penetration(grade) - 4, silent = TRUE, pact_source = caster)
			if(L.buckled || L.anchored || L.resist_psi_effect(grade, TRUE))
				continue
		if(!A.anchored && !A.throwing)
			A.throw_at(get_ranged_target_turf(A, get_dir(mark, A), distance), distance, 1, caster, FALSE)

/singleton/psionic_power/focused/field/pull
	name = "Telekinetic Pull"
	bar_icon = "pull"
	faculty = PSI_TELEKINESIS
	min_rank = PSI_RANK_THETA
	reach = 7
	aim_hint = "a loose item or creature"
	aim_at_tile = FALSE
	cost = 22
	recharge = 9 SECONDS
	windup = 1 SECOND
	use_sound = 'sound/effects/psi/vanderlin/magnet.ogg'
	use_description = "Pull a loose item or Small creature towards you from four tiles away at Theta, five at Zeta or six at Epsilon. Delta extends your reach to seven tiles and lets you pull Medium creatures. Gamma adds Large and Beta adds Huge. Larger, tougher victims can resist."

/singleton/psionic_power/focused/field/pull/cast_reach(datum/psi_complexus/psi)
	return min(7, 5 + psi.cast_grade(faculty) - PSI_RANK_ZETA)

/singleton/psionic_power/focused/field/pull/channel_time(grade)
	return max(2, 10 - 2 * psi_steps(grade, PSI_RANK_ZETA))

/singleton/psionic_power/focused/field/pull/valid_target(mob/living/caster, atom/movable/target)
	if(!istype(target) || (!isitem(target) && !isliving(target)) || target.anchored || target.throwing || !target.simulated || !..())
		return FALSE
	var/grade = caster.psi.cast_grade(faculty)
	if(get_dist(caster.psi_origin(), target) < 2 || get_dist(caster.psi_origin(), target) > cast_reach(caster.psi))
		return FALSE
	if(isliving(target))
		var/mob/living/L = target
		if(L.stat == DEAD || L.buckled)
			return FALSE
		if(L.mob_size > MOB_HUGE || (grade < PSI_RANK_DELTA ? L.mob_size > MOB_SMALL : grade < telekinetic_grip_grade(L)))
			return FALSE
	return TRUE

/singleton/psionic_power/focused/field/pull/release(mob/living/caster, atom/movable/target, turf/mark, list/tiles, grade)
	if(isliving(target))
		var/mob/living/L = target
		if(L.deflect_psionic_attack(caster) || L.resist_psi_effect(grade, TRUE))
			return
	var/turf/origin = caster.psi_origin()
	origin.Beam(target, "kinesis", 'icons/map_project/port/psi_lightning.dmi', time = 4)
	var/turf/destination = get_step(origin, get_dir(origin, target))
	if(destination != mark)
		target.throw_at(destination, get_dist(mark, destination), 1, caster, FALSE)
