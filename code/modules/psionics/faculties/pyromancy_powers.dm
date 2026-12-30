/singleton/psionic_power/focused/firebolt
	name = "Firebolt"
	bar_icon = "firebolt"
	faculty = PSI_PYROMANCY
	min_rank = PSI_RANK_THETA
	cost = 12
	recharge = 3 SECONDS
	reach = 7
	hostile = TRUE
	human_only = FALSE
	damage_die = 4
	damage_dice = list(2, 3, 4, 4, 6, 7, 8, 10)
	damage_bonus = list(10, 12, 15, 20, 25, 30, 40, 50)
	use_description = "Fling a small bolt of fire at one creature. It can be dodged and strikes only the first thing it hits."

/singleton/psionic_power/focused/firebolt/resolve(mob/living/caster, mob/living/target, grade)
	var/obj/item/projectile/warp_firebolt/B = new(caster.psi_origin())
	B.strength = roll_damage(grade, caster)
	B.cast_grade = grade
	B.life_span = reach
	B.launch_from_mob(target, caster, BP_CHEST)

/obj/item/projectile/warp_firebolt
	name = "firebolt"
	icon = 'icons/map_project/port/pyromancy.dmi'
	icon_state = "bolt"
	spell_projectile = TRUE
	damage = 0
	nodamage = TRUE
	damage_type = DAMAGE_BURN
	damage_flags = DAMAGE_FLAG_LASER
	var/strength
	var/cast_grade

/obj/item/projectile/warp_firebolt/resolve_mob_hit(mob/living/target, zone, distance)
	if(target.stat == DEAD)
		return PROJECTILE_FORCE_MISS
	if(!target.deflect_psionic_attack(firer))
		psi_burn(target, strength, grade = cast_grade, zone = zone, attacker = firer)
		new /obj/temporary(get_turf(target), 5, 'icons/map_project/port/pyromancy.dmi', "burst")
	return TRUE

/singleton/psionic_power/focused/field/fire_leap
	name = "Fire Leap"
	bar_icon = "fire_leap"
	faculty = PSI_PYROMANCY
	min_rank = PSI_RANK_EPSILON
	cost = 38
	recharge = 15 SECONDS
	reach = 9
	windup = 0.5 SECONDS
	preview = FALSE
	aim_hint = "a visible, unoccupied fire"
	use_description = "Leap into a visible floor fire, inferno or wall of flame. The fire remains dangerous when you arrive."

/singleton/psionic_power/focused/field/fire_leap/cast_reach(datum/psi_complexus/psi)
	return min(reach, 5 + psi.cast_grade(faculty) - min_rank)

/singleton/psionic_power/focused/field/fire_leap/valid_target(mob/living/caster, atom/target)
	if(!..() || caster.buckled || caster.anchored || caster.controlled_by_grab())
		return FALSE
	var/turf/T = get_turf(target)
	if(caster.psi?.projection && !caster.psi.projection.clear_route(T))
		return FALSE
	if(get_dist(caster.psi_origin(), T) > cast_reach(caster.psi) || is_blocked_turf(T) || (locate(/mob/living) in T) || !psi_path_clear(caster.psi_origin(), T, TRUE))
		return FALSE
	if(!T.hotspot && !T.turf_fire && !(locate(/obj/psi_flame_wall) in T) && !(locate(/obj/effect/warp_fire/inferno) in T))
		return FALSE
	var/singleton/teleport/tele = GET_SINGLETON(/singleton/teleport)
	return tele.can_transport(caster)

/singleton/psionic_power/focused/field/fire_leap/release(mob/living/caster, atom/target, turf/mark)
	if(!valid_target(caster, mark))
		return
	if(caster.psi.projection)
		caster.psi.projection.move_form(mark)
		return
	new /obj/temporary(caster.loc, 7, 'icons/map_project/port/pyromancy.dmi', "burst")
	caster.release_puller()
	caster.stop_pulling()
	caster.forceMove(mark)
	new /obj/temporary(mark, 7, 'icons/map_project/port/pyromancy.dmi', "burst")

/singleton/psionic_power/focused/field/lava
	name = "Lava"
	bar_icon = "lava"
	faculty = PSI_PYROMANCY
	min_rank = PSI_RANK_DELTA
	cost = 95
	recharge = 75 SECONDS
	windup = 5 SECONDS
	reach = 6
	hostile = TRUE
	damage_die = 4
	damage_dice = list(6, 8, 10, 12, 14)
	damage_bonus = list(40, 50, 60, 75, 90)
	impact_sound = 'sound/effects/psi/vanderlin/incendiary (1).ogg'
	use_description = "After five seconds the ground melts. Lava burns on contact and every second for one to two minutes. Extinguish cannot cool it."
	var/surface_type = /obj/effect/warp_fire/lava

/singleton/psionic_power/focused/field/lava/valid_target(mob/living/caster, atom/target)
	return ..() && (surface_type != /obj/effect/warp_fire/lava || istype(get_turf(target), /turf/simulated/floor))

/singleton/psionic_power/focused/field/lava/radius(grade)
	return grade >= PSI_RANK_BETA ? 2 : 1

/singleton/psionic_power/focused/field/lava/proc/lifetime(grade)
	return (60 + 15 * (grade - min_rank)) SECONDS

/singleton/psionic_power/focused/field/lava/inferno
	name = "Inferno"
	bar_icon = "inferno"
	cost = 80
	recharge = 35 SECONDS
	windup = 2 SECONDS
	damage_dice = list(2, 3, 4, 5, 6)
	damage_bonus = list(10, 13, 16, 21, 26)
	surface_type = /obj/effect/warp_fire/inferno
	use_description = "Fill an area with psychic fire for 10-18 seconds. It burns in vacuum and can be quenched by Extinguish."

/singleton/psionic_power/focused/field/lava/inferno/radius(grade)
	return grade >= PSI_RANK_ALPHA ? 3 : 2

/singleton/psionic_power/focused/field/lava/inferno/lifetime(grade)
	return (10 + 2 * (grade - min_rank)) SECONDS

/singleton/psionic_power/focused/field/lava/release(mob/living/caster, atom/target, turf/mark, list/tiles, grade, area_radius, damage)
	var/list/patches = list()
	for(var/turf/T in tiles)
		if(!psi_path_clear(mark, T, TRUE))
			continue
		if(surface_type == /obj/effect/warp_fire/lava && !istype(T, /turf/simulated/floor))
			continue
		var/obj/effect/warp_fire/old = locate(surface_type) in T
		if(old)
			if(old.burn_damage > damage)
				continue
			qdel(old)
		var/obj/effect/warp_fire/F = new surface_type(T)
		F.burn_damage = damage
		F.cast_grade = grade
		F.source = weakref(caster)
		patches += F
	if(length(patches))
		sustain(patches, world.time + lifetime(grade))

// One timer per cast. The original floor and its contents stay in place.
/singleton/psionic_power/focused/field/lava/proc/sustain(list/patches, deadline)
	for(var/obj/effect/warp_fire/F in patches)
		if(QDELETED(F))
			patches -= F
			continue
		if(world.time >= deadline || !isturf(F.loc))
			qdel(F)
			continue
		for(var/mob/living/L in F.loc)
			F.burn(L)
	if(length(patches) && world.time < deadline)
		addtimer(new Callback(src, PROC_REF(sustain), patches, deadline), min(1 SECOND, deadline - world.time))

/obj/effect/warp_fire
	anchored = TRUE
	mouse_opacity = 0
	var/burn_damage
	var/cast_grade
	var/weakref/source
	var/stacks = 1

/obj/effect/warp_fire/lava
	name = "molten ground"
	icon = 'icons/map_project/port/pyromancy.dmi'
	icon_state = "lava"
	layer = LATTICE_LAYER
	stacks = 4

/obj/effect/warp_fire/inferno
	name = "inferno"
	icon = 'icons/map_project/port/psi_fire.dmi'
	icon_state = "3"
	layer = FIRE_LAYER

/obj/effect/warp_fire/Crossed(atom/movable/AM)
	. = ..()
	if(isliving(AM))
		burn(AM)

/mob/living
	var/next_lava_burn = 0
	var/next_inferno_burn = 0

/obj/effect/warp_fire/proc/burn(mob/living/L)
	if(istype(src, /obj/effect/warp_fire/lava))
		if(world.time < L.next_lava_burn)
			return
		L.next_lava_burn = world.time + 1 SECOND
	else
		if(world.time < L.next_inferno_burn)
			return
		L.next_inferno_burn = world.time + 1 SECOND
	psi_burn(L, burn_damage, stacks, cast_grade, attacker = source?.resolve())

/singleton/psionic_power/focused/field/firestorm
	name = "Firestorm"
	bar_icon = "firestorm"
	faculty = PSI_PYROMANCY
	min_rank = PSI_RANK_GAMMA
	cost = 120
	recharge = 40 SECONDS
	reach = 7
	hostile = TRUE
	travelling_orb = TRUE
	damage_die = 4
	damage_dice = list(4, 6, 8, 10)
	damage_bonus = list(15, 20, 25, 30)
	use_sound = 'sound/effects/psi/vanderlin/charging_fire.ogg'
	use_description = "Launch 4-7 small fireballs at different points around the mark. Each bursts on impact. Moving or losing concentration ends the volley."

/singleton/psionic_power/focused/field/firestorm/radius(grade)
	return 2

/singleton/psionic_power/focused/field/firestorm/release(mob/living/caster, atom/target, turf/mark, list/tiles, grade, area_radius, damage)
	var/singleton/psionic_power/focused/field/fireball/F = GET_SINGLETON(/singleton/psionic_power/focused/field/fireball)
	var/turf/origin = caster.psi_origin()
	var/datum/mind/mind = caster.mind
	var/datum/psi_complexus/psi = caster.psi
	var/serial = caster.poise_break_serial
	var/list/targets = tiles.Copy()
	targets -= origin
	for(var/i = 1 to 4 + grade - min_rank)
		if(!length(targets) || QDELETED(caster) || caster.psi_origin() != origin || caster.incapacitated() || !caster.psi_channel_intact(mind, psi, serial))
			break
		var/turf/aim = i == 1 && (mark in targets) ? mark : pick(targets)
		targets -= aim
		if(!psi_path_clear(origin, aim))
			continue
		var/list/hit = fly_orb(caster, aim, "fireball", COLOR_ORANGE, damage)
		if(hit)
			F.detonate(hit[1], hit[2], grade, 1, damage, hit[3])
		sleep(3)

/singleton/psionic_power/focused/field/fire_aura
	name = "Fire Aura"
	bar_icon = "fire_aura"
	faculty = PSI_PYROMANCY
	min_rank = PSI_RANK_GAMMA
	cost = 55
	recharge = 40 SECONDS
	reach = 0
	windup = 1 SECOND
	preview = FALSE
	damage_die = 4
	damage_dice = list(1, 1, 1, 1)
	damage_bonus = list(0, 1, 2, 3)
	use_description = "Radiate mild heat every two seconds for thirty seconds. Everyone else within two tiles feels it, including allies. It does not set them alight."

/mob/living/var/fire_aura_serial = 0

/singleton/psionic_power/focused/field/fire_aura/radius(grade)
	return 2

/singleton/psionic_power/focused/field/fire_aura/pattern(turf/origin, turf/mark, grade, area_radius)
	return list(origin)

/singleton/psionic_power/focused/field/fire_aura/release(mob/living/caster, atom/target, turf/mark, list/tiles, grade, area_radius, damage)
	if(caster.psi)
		caster.psi.sustain_spell(src, new Callback(src, PROC_REF(stop_aura), caster), 30 SECONDS)
		GLOB.moved_event.register(caster, src, PROC_REF(check_aura_location))
	radiate(caster, ++caster.fire_aura_serial, grade, area_radius, damage, world.time + 30 SECONDS)

/singleton/psionic_power/focused/field/fire_aura/proc/radiate(mob/living/caster, serial, grade, area_radius, damage, deadline)
	if(QDELETED(caster) || caster.stat == DEAD || caster.fire_aura_serial != serial || world.time >= deadline || !isturf(caster.loc))
		return
	var/obj/temporary/halo = new(caster.loc, 12, 'icons/map_project/port/warp_cast.dmi', "aura")
	halo.color = "#ff821b"
	halo.alpha = 135
	animate(halo, transform = matrix().Scale(2 * area_radius + 1), alpha = 0, time = 12)
	for(var/mob/living/L in range(area_radius, caster))
		if(L != caster && L.stat != DEAD && isturf(L.loc) && psi_path_clear(caster.loc, L.loc, TRUE) && !L.deflect_psionic_attack(null))
			psi_burn(L, damage, grade = grade, zone = BP_CHEST, attacker = caster)
	if(world.time + 2 SECONDS < deadline)
		addtimer(new Callback(src, PROC_REF(radiate), caster, serial, grade, area_radius, damage, deadline), 2 SECONDS)

/singleton/psionic_power/focused/field/solar_flare
	name = "Solar Flare"
	bar_icon = "solar_flare"
	faculty = PSI_PYROMANCY
	min_rank = PSI_RANK_BETA
	cost = 85
	recharge = 35 SECONDS
	reach = 7
	hostile = TRUE
	preview = FALSE
	impact_sound = 'sound/effects/psi/vanderlin/whiteflame.ogg'
	use_description = "Blind exposed eyes within 4/5/6 tiles of the flare. Eye protection or solid cover can spare you. No burn damage."

/singleton/psionic_power/focused/field/solar_flare/radius(grade)
	return 4 + grade - min_rank

/singleton/psionic_power/focused/field/solar_flare/release(mob/living/caster, atom/target, turf/mark, list/tiles, grade, area_radius)
	var/obj/temporary/sun = new(mark, 9, 'icons/map_project/port/pyromancy.dmi', "sun")
	sun.set_light(area_radius + 1, 1, COLOR_WHITE)
	animate(sun, transform = matrix().Scale(3), alpha = 0, time = 9)
	for(var/turf/T in tiles)
		if(!psi_path_clear(mark, T, TRUE))
			continue
		for(var/mob/living/L in T)
			if(L.stat == DEAD || (L.status_flags & GODMODE) || !L.has_eyes() || L.eyecheck() >= FLASH_PROTECTION_MODERATE || L.deflect_psionic_attack(null))
				continue
			var/duration = 5 + 2 * (grade - min_rank)
			L.eye_blind = max(L.eye_blind, L.resist_psi_effect(grade) ? 2 : duration)

/singleton/psionic_power/focused/field/sunbeam
	name = "Sunbeam"
	bar_icon = "sunbeam"
	faculty = PSI_PYROMANCY
	min_rank = PSI_RANK_BETA
	cost = 115
	recharge = 25 SECONDS
	reach = 8
	hostile = TRUE
	damage_die = 4
	damage_dice = list(10, 14, 18)
	damage_bonus = list(85, 130, 180)
	impact_sound = 'sound/effects/psi/vanderlin/whiteflame.ogg'
	use_description = "Drive a beam of searing light through every creature in a straight line. Its intense heat penetrates heavy armour."

/singleton/psionic_power/focused/field/sunbeam/pattern(turf/origin, turf/mark, grade, area_radius)
	return line_tiles(origin, mark)

/singleton/psionic_power/focused/field/sunbeam/release(mob/living/caster, atom/target, turf/mark, list/tiles, grade, area_radius, damage)
	var/turf/last = caster.loc
	for(var/turf/T in tiles)
		if(get_dist(last, T) > 1 || warp_shield_at(T))
			break
		last = T
		for(var/mob/living/L in T)
			if(L.stat != DEAD && !L.deflect_psionic_attack(caster))
				psi_burn(L, damage, 2, grade, attacker = caster, focused = TRUE)
	if(last != caster.loc)
		caster.Beam(last, "ray", 'icons/map_project/port/pyromancy.dmi', time = 7)
		new /obj/temporary(last, 7, 'icons/map_project/port/pyromancy.dmi', "sun")

/singleton/psionic_power/focused/field/fireball/delayed
	name = "Delayed Fireball"
	bar_icon = "delayed_fireball"
	min_rank = PSI_RANK_BETA
	cost = 185
	recharge = 90 SECONDS
	windup = 3 SECONDS
	preview = FALSE
	damage_dice = list(12, 20, 24)
	damage_bonus = list(90, 210, 290)
	use_description = "Launch a fireball that detonates five seconds after impact. Its heat reaches 3/6/7 tiles. At Alpha the blast can breach the deck. Move well clear."

/singleton/psionic_power/focused/field/fireball/delayed/radius(grade)
	return grade == PSI_RANK_BETA ? 3 : 6 + grade - PSI_RANK_ALPHA

/singleton/psionic_power/focused/field/fireball/delayed/detonate(turf/impact, mob/living/direct, grade, area_radius, damage, mob/living/caster)
	var/obj/effect/fireball_fuse/F = new(impact)
	F.visible_message(SPAN_DANGER("The fireball hangs in the air, swelling rapidly!"))
	F.set_light(4, 1, COLOR_ORANGE)
	animate(F, transform = matrix().Scale(2.5), time = 5 SECONDS)
	addtimer(new Callback(F, TYPE_PROC_REF(/obj/effect/fireball_fuse, erupt), grade, area_radius, damage, weakref(caster)), 5 SECONDS)

/obj/effect/fireball_fuse
	name = "swelling fireball"
	icon = 'icons/map_project/port/pyromancy.dmi'
	icon_state = "sun"
	layer = ABOVE_HUMAN_LAYER
	anchored = TRUE
	mouse_opacity = 0

/obj/effect/fireball_fuse/proc/erupt(grade, area_radius, damage, weakref/source)
	var/mob/living/caster = source?.resolve()
	var/turf/center = get_turf(src)
	if(!center)
		qdel(src)
		return
	var/obj/temporary/blast = new(center, 10, 'icons/map_project/port/pyromancy.dmi', "burst")
	animate(blast, transform = matrix().Scale(2 * area_radius + 1), alpha = 0, time = 10)
	playsound(center, 'sound/effects/psi/vanderlin/incendiary (1).ogg', 100)
	for(var/turf/T in range(area_radius, center))
		if(!psi_path_clear(center, T, TRUE))
			continue
		var/falloff = 1 - 0.75 * get_dist(center, T) / area_radius
		psi_flame(T)
		for(var/mob/living/L in T)
			psi_burn(L, damage * falloff, 4, grade, attacker = caster)
	// The pressure wave stays on this deck. The spell supplies the fire and blast art.
	explosion_rec(center, grade == PSI_RANK_BETA ? 4 : 8 + 2 * (grade - PSI_RANK_ALPHA))
	qdel(src)

/singleton/psionic_power/focused/field/fire_aura/proc/stop_aura(mob/living/caster)
	GLOB.moved_event.unregister(caster, src, PROC_REF(check_aura_location))
	if(!QDELETED(caster))
		caster.fire_aura_serial++
