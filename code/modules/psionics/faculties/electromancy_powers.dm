/singleton/psionic_power/focused/lightning_blast
	name = "Lightning Blast"
	bar_icon = "lightning_blast"
	faculty = PSI_ELECTROMANCY
	min_rank = PSI_RANK_THETA
	cost = 18
	recharge = 4 SECONDS
	hostile = TRUE
	human_only = FALSE
	reach = 5
	damage_die = 6
	damage_dice = list(2, 2, 3, 4, 5, 6, 8, 10)
	damage_bonus = list(10, 14, 15, 18, 23, 30, 38, 46)
	use_sound = 'sound/effects/psi/vanderlin/lightning.ogg'
	use_description = "Shock one creature in sight with a short arc of lightning."

/singleton/psionic_power/focused/lightning_blast/valid_target(mob/living/caster, mob/living/target)
	return ..() && psi_path_clear(caster.psi_origin(), target.loc)

/singleton/psionic_power/focused/lightning_blast/apply_effect(mob/living/caster, mob/living/target, grade, damage)
	psi_arc(caster.psi_origin(), target)
	target.psi_shock(caster, damage, grade)

/singleton/psionic_power/focused/lightning_blast/grasp
	name = "Shocking Grasp"
	bar_icon = "shocking_grasp"
	cost = 28
	recharge = 5 SECONDS
	reach = 1
	damage_dice = list(4, 5, 6, 8, 10, 12, 16, 20)
	damage_bonus = list(12, 26, 34, 44, 60, 80, 105, 130)
	use_description = "Discharge lightning into a creature within arm's reach. Stronger than Lightning Bolt from Zeta."

/singleton/psionic_power/focused/lightning_blast/bolt
	name = "Lightning Bolt"
	bar_icon = "lightning_bolt"
	min_rank = PSI_RANK_ZETA
	cost = 31
	recharge = 6 SECONDS
	reach = 8
	damage_dice = list(4, 4, 6, 8, 10, 12, 16)
	damage_bonus = list(18, 26, 29, 42, 55, 73, 90)
	use_description = "Hurl a bolt at one creature up to eight tiles away."

/singleton/psionic_power/focused/field/recharge_cell
	name = "Recharge"
	bar_icon = "recharge_cell"
	faculty = PSI_ELECTROMANCY
	min_rank = PSI_RANK_THETA
	cost = 20
	recharge = 12 SECONDS
	reach = 1
	windup = 0
	aim_hint = "a cell or battery-powered item"
	use_description = "Touch a cell or powered item in your hands or on the ground. Restore 5-60% of its charge, up to 100-3000 Wh."

/singleton/psionic_power/focused/field/recharge_cell/valid_target(mob/living/caster, obj/item/target)
	if(!istype(target) || (target != caster.get_active_hand() && target != caster.get_inactive_hand() && !(isturf(target.loc) && caster.Adjacent(target))))
		return FALSE
	var/obj/item/cell/C = target.get_cell()
	return C && C.charge < C.maxcharge

/singleton/psionic_power/focused/field/recharge_cell/begin_cast(mob/living/user, obj/item/target, grade)
	var/static/list/fractions = list(5, 10, 15, 20, 30, 40, 50, 60)
	var/static/list/limits = list(100, 200, 350, 500, 800, 1200, 2000, 3000)
	var/index = grade - min_rank + 1
	var/obj/item/cell/C = target.get_cell()
	C.give(min(limits[index], C.maxcharge * fractions[index] / 100))
	if(C != target)
		target.update_icon()
	pulse(get_turf(target), 7)
	to_chat(user, SPAN_NOTICE("\The [target] is now [round(C.percent(), 0.1)]% charged."))

/singleton/psionic_power/focused/lightning_shield
	name = "Lightning Shield"
	bar_icon = "lightning_shield"
	faculty = PSI_ELECTROMANCY
	min_rank = PSI_RANK_EPSILON
	cost = 14
	recharge = 25 SECONDS
	reach = 0
	use_description = "Soften bullet, laser and energy hits by 5-10% for 20 seconds."

/singleton/psionic_power/focused/lightning_shield/apply_effect(mob/living/caster, mob/living/carbon/human/target, grade)
	sustain_buff(caster, target, list("lightning_shield" = 0.95 - 0.01 * (grade - min_rank)), 20 SECONDS, "psi_lightning_shield")

/singleton/psionic_power/focused/field/lightning_jaunt
	name = "Lightning Jaunt"
	bar_icon = "lightning_jaunt"
	faculty = PSI_ELECTROMANCY
	min_rank = PSI_RANK_GAMMA
	cost = 75
	recharge = 22 SECONDS
	reach = 11
	windup = 0
	damage_die = 6
	damage_dice = list(6, 8, 10, 12)
	damage_bonus = list(20, 28, 40, 55)
	use_description = "Flash to an empty tile in sight, shocking everyone in your path. Range 5/7/9/11 tiles."

/singleton/psionic_power/focused/field/lightning_jaunt/cast_reach(datum/psi_complexus/psi)
	return 5 + 2 * (psi.cast_grade(faculty) - min_rank)

/singleton/psionic_power/focused/field/lightning_jaunt/valid_target(mob/living/caster, atom/target)
	if(!..() || caster.anchored || caster.buckled || caster.controlled_by_grab())
		return FALSE
	var/turf/T = get_turf(target)
	if(caster.psi?.projection && !caster.psi.projection.clear_route(T))
		return FALSE
	var/singleton/teleport/tele = GET_SINGLETON(/singleton/teleport)
	return get_dist(caster.psi_origin(), T) <= cast_reach(caster.psi) && !is_blocked_turf(T) && !(locate(/mob/living) in T) && psi_path_clear(caster.psi_origin(), T, TRUE) && tele.can_transport(caster)

/singleton/psionic_power/focused/field/lightning_jaunt/begin_cast(mob/living/user, atom/target, grade)
	var/turf/mark = get_turf(target)
	var/turf/origin = user.psi_origin()
	var/damage = roll_damage(grade, user)
	psi_arc(origin, mark)
	for(var/turf/T in getline(origin, mark))
		for(var/mob/living/L in T)
			if(L != user && L.stat != DEAD && !L.deflect_psionic_attack(user))
				L.psi_shock(user, damage, grade)
	if(user.psi.projection)
		user.psi.projection.move_form(mark)
		return
	user.release_puller()
	user.stop_pulling()
	user.forceMove(mark)
	pulse(mark, 7)

/singleton/psionic_power/focused/field/call_lightning
	name = "Call Lightning"
	bar_icon = "call_lightning"
	faculty = PSI_ELECTROMANCY
	min_rank = PSI_RANK_DELTA
	cost = 85
	recharge = 90 SECONDS
	reach = 0
	windup = 6 SECONDS
	damage_die = 6
	damage_dice = list(2, 2, 3, 4, 5)
	damage_bonus = list(5, 9, 10, 12, 15)
	use_sound = 'sound/effects/psi/vanderlin/charging_lightning.ogg'
	use_description = "On a planet, channel for six seconds. Middle-click a visible tile within eight tiles once a second for a minute. Changing levels ends the spell."

/singleton/psionic_power/focused/field/call_lightning/valid_target(mob/living/caster, atom/target)
	if(!planet_for_level(caster.z))
		to_chat(caster, SPAN_WARNING("You must be on a planet to call lightning."))
		return FALSE
	return ..()

/singleton/psionic_power/focused/field/call_lightning/release(mob/living/caster, atom/target, turf/mark, list/tiles, grade, area_radius, damage)
	if(planet_for_level(caster.z))
		caster.psi.start_lightning(grade, damage)
		caster.psi.sustain_spell(src, new Callback(caster.psi, TYPE_PROC_REF(/datum/psi_complexus, end_lightning)), 1 MINUTE)

/datum/psi_complexus
	var/lightning_until = 0
	var/lightning_next = 0
	var/lightning_z
	var/lightning_damage
	var/lightning_grade

/datum/psi_complexus/proc/start_lightning(grade, damage)
	end_lightning()
	lightning_until = world.time + 1 MINUTE
	lightning_next = world.time
	lightning_z = owner.psi_origin().z
	lightning_damage = damage
	lightning_grade = grade
	GLOB.moved_event.register(owner, src, PROC_REF(check_lightning_level))
	addtimer(new Callback(src, PROC_REF(end_lightning), lightning_until), 1 MINUTE)
	to_chat(owner, SPAN_NOTICE("Middle-click a tile to strike it with lightning. You have one minute."))

/datum/psi_complexus/proc/check_lightning_level()
	var/turf/T = owner.psi_origin()
	if(T?.z != lightning_z)
		end_lightning()

/datum/psi_complexus/proc/end_lightning(deadline)
	if(!lightning_until || (deadline && deadline != lightning_until))
		return
	lightning_until = 0
	LAZYREMOVE(concentration, /singleton/psionic_power/focused/field/call_lightning)
	GLOB.moved_event.unregister(owner, src, PROC_REF(check_lightning_level))
	to_chat(owner, SPAN_NOTICE("The charge leaves your hands."))

/datum/psi_complexus/proc/call_strike(atom/A)
	var/turf/origin = owner.psi_origin()
	if(!lightning_until || world.time >= lightning_until || !isturf(owner.loc) || origin?.z != lightning_z || !planet_for_level(origin.z) || !can_use_passive() || !get_rank(PSI_ELECTROMANCY))
		end_lightning()
		return FALSE
	if(!isturf(A) && !isturf(A?.loc))
		return FALSE
	var/turf/T = get_turf(A)
	if(!T || T.z != origin.z || !(T in view(8, origin)))
		return FALSE
	if(world.time < lightning_next || !can_use() || owner.incapacitated() || owner.iron_shell)
		return TRUE
	lightning_next = world.time + 1 SECOND
	if(owner.blank_blocks_power(T) || intercept_warp_attack(origin, T, lightning_damage))
		return TRUE
	var/obj/temporary/bolt = new(T, 5, 'icons/map_project/port/psi_lightning.dmi', "lightning7")
	bolt.pixel_y = 32
	animate(bolt, pixel_y = 0, time = 2)
	playsound(T, 'sound/effects/psi/vanderlin/lightning.ogg', 50)
	for(var/mob/living/L in T)
		if(L.stat != DEAD && !L.deflect_psionic_attack(owner))
			L.psi_shock(owner, lightning_damage, lightning_grade)
	return TRUE

/singleton/psionic_power/focused/field/tempest
	name = "Storm"
	bar_icon = "lightning_storm"
	faculty = PSI_ELECTROMANCY
	min_rank = PSI_RANK_ALPHA
	cost = 195
	recharge = 70 SECONDS
	reach = 0
	windup = 3 SECONDS
	preview = FALSE
	damage_die = 6
	damage_dice = list(18, 24)
	damage_bonus = list(87, 116)
	use_sound = 'sound/effects/psi/vanderlin/charging_lightning.ogg'
	impact_sound = 'sound/effects/psi/vanderlin/thunder_1.ogg'
	use_description = "Face your target. After three seconds, loose a fan of lightning 16/19 tiles ahead. Cover stops it. The storm spares only you."

/singleton/psionic_power/focused/field/tempest/radius(grade)
	return grade == PSI_RANK_ALPHA ? 16 : 19

/singleton/psionic_power/focused/field/tempest/pattern(turf/origin, turf/mark, grade, area_radius)
	// Facing is sampled at release.
	return list()

/singleton/psionic_power/focused/field/tempest/release(mob/living/caster, atom/target, turf/mark, list/tiles, grade, area_radius, damage)
	var/turf/origin = caster.loc
	var/turf/front = get_step(origin, caster.dir)
	if(!front)
		return
	var/dx = front.x - origin.x
	var/dy = front.y - origin.y
	var/list/hit = list(caster)
	var/list/interceptions = list()
	// Interleave the rays so each volley spans the whole cone.
	for(var/wave = 0 to 2)
		if(wave)
			sleep(2)
		if(QDELETED(caster))
			return
		for(var/ray = -area_radius + wave to area_radius step 3)
			var/turf/last = origin
			var/vx = dx * area_radius * 1.5 - dy * ray
			var/vy = dy * area_radius * 1.5 + dx * ray
			var/span = max(abs(vx), abs(vy))
			for(var/i = 1 to area_radius)
				var/turf/T = locate(origin.x + round(vx * i / span, 1), origin.y + round(vy * i / span, 1), origin.z)
				if(!psi_step_clear(last, T) || !psi_path_clear(last, T, TRUE, interceptions))
					break
				last = T
				for(var/mob/living/L in T)
					if(L.stat == DEAD || (L in hit))
						continue
					hit += L
					if(!L.deflect_psionic_attack(caster))
						L.psi_shock(caster, damage, grade)
			if(last != origin)
				psi_arc(origin, last)
	for(var/gen in interceptions)
		absorb_warp_hit(interceptions[gen], damage)

#include "rune_step.dm"
