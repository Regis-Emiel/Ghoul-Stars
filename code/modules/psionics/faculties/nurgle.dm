/singleton/psionic_power/focused/corpse_burst
	name = "Corpse Burst"
	bar_icon = "corpse_burst"
	faculty = PSI_NURGLE
	min_rank = PSI_RANK_IOTA
	cost = 15
	recharge = 12 SECONDS
	reach = 7
	hostile = TRUE
	human_only = FALSE
	aim_hint = "a corpse or a critically wounded person"
	use_description = "Burst a dead or critically wounded body into bone fragments. Animals cannot be used. Targeting your own wounded body kills you."

/mob/living
	var/burst_spent = FALSE

/singleton/psionic_power/focused/corpse_burst/valid_target(mob/living/caster, mob/living/target)
	if(!istype(target) || isanimal(target) || target.burst_spent || (target.status_flags & GODMODE) || !isturf(target.loc) || target.z != caster.psi_origin().z)
		return FALSE
	if(target == caster)
		return target.getBruteLoss() > 0 || target.getFireLoss() > 0
	if(!(target in view(reach, caster.psi_origin())) || !psi_path_clear(caster.psi_origin(), target.loc))
		return FALSE
	var/mob/living/carbon/human/H = target
	if(istype(H) && H.gibbing)
		return FALSE
	return target.stat == DEAD || target.health <= 0 || (istype(H) && H.crit_indicator())

/singleton/psionic_power/focused/corpse_burst/invoke(mob/living/user, atom/target, cast_message)
	if(user == target && valid_target(user, target))
		if(alert(user, "Burst your own body? This will kill you.", name, "Cancel", "Burst") != "Burst")
			return FALSE
	return ..()

/singleton/psionic_power/focused/corpse_burst/begin_cast(mob/living/user, mob/living/target, grade)
	if(!valid_target(user, target))
		return
	var/turf/site = target.loc
	if(user != target && (intercept_warp_attack(user.psi_origin(), site, 36) || (target.stat != DEAD && target.deflect_psionic_attack(user))))
		return
	target.burst_spent = TRUE
	target.visible_message(SPAN_DANGER("[target] bursts apart in a shower of splintered bone!"))
	var/obj/effect/bone_burst/burst = new(site)
	burst.fragmentate(site, 48 + 4 * psi_steps(grade, min_rank), 7, list(/obj/item/projectile/bullet/pellet/fragment/bone = 1), TRUE, target)
	QDEL_IN(burst, 10 SECONDS)
	target.gib()

/obj/effect/bone_burst
	name = "bursting corpse"
	mouse_opacity = 0
	anchored = TRUE

/obj/item/projectile/bullet/pellet/fragment/bone
	name = "bone splinter"
	icon = 'icons/map_project/port/warp_cast.dmi'
	icon_state = "bone"
	damage = 36
	armor_penetration = 8
	embed = FALSE

/obj/item/projectile/bullet/pellet/fragment/bone/get_structure_damage(atom/target)
	return 0

/singleton/psionic_power/focused/field/acid_breathe
	name = "Acid Breathe"
	bar_icon = "acid_breathe"
	faculty = PSI_NURGLE
	min_rank = PSI_RANK_ZETA
	cost = 45
	recharge = 14 SECONDS
	hostile = TRUE
	reach = 7
	windup = 1 SECOND
	damage_die = 6
	damage_dice = list(3, 3, 4, 5, 6, 8, 10)
	damage_bonus = list(40, 44, 44, 50, 57, 67, 80)
	use_description = "Vomit acid in a straight line. Carapace or heavier armour protects against the initial impact. Pools last a minute. Three overlapping casts eat through the deck."

/singleton/psionic_power/focused/field/acid_breathe/pattern(turf/origin, turf/mark, grade, area_radius)
	return line_tiles(origin, mark)

/mob/living/proc/acid_protected()
	var/list/layers = get_armors_by_zone(BP_CHEST, DAMAGE_BRUTE, DAMAGE_FLAG_BULLET)
	for(var/datum/extension/armor/layer in layers)
		// Wear and inserts affect the carapace threshold, workmanship does not.
		if(istype(layer.holder, /obj/item/clothing) && layer.get_value("bullet", FALSE) + layers[layer] >= ARMOR_BALLISTIC_CARAPACE)
			return TRUE
	return FALSE

/singleton/psionic_power/focused/field/acid_breathe/release(mob/living/caster, atom/target, turf/mark, list/tiles, grade, area_radius, damage)
	caster.visible_message(SPAN_DANGER("[caster] vomits a stream of steaming acid!"))
	for(var/turf/T in tiles)
		for(var/mob/living/L in T)
			if(L.stat == DEAD || (L.status_flags & GODMODE) || L.deflect_psionic_attack(caster))
				continue
			var/protected = L.acid_protected()
			if(!protected)
				L.Weaken(3)
			L.apply_damage(protected ? damage * 0.2 : damage, DAMAGE_BURN, BP_CHEST, DAMAGE_FLAG_ENERGY, armor_pen = 100, pact_source = caster)
			L.adjustToxLoss(4)
		if(!istype(T, /turf/simulated/floor))
			continue
		var/obj/effect/nurgle_acid/pool = locate() in T
		if(pool)
			pool.refresh()
		else
			new /obj/effect/nurgle_acid(T)

/obj/effect/nurgle_acid
	name = "pool of acid"
	desc = "Bubbles rise through the reeking green bile."
	icon = 'icons/map_project/port/warp_cast.dmi'
	icon_state = "acid"
	layer = LATTICE_LAYER
	anchored = TRUE
	mouse_opacity = 0
	var/coats = 1
	var/expires

/obj/effect/nurgle_acid/Initialize()
	. = ..()
	expires = world.time + 1 MINUTE
	addtimer(new Callback(src, PROC_REF(corrode)), 2 SECONDS)

/obj/effect/nurgle_acid/proc/refresh()
	var/turf/simulated/floor/F = loc
	if(!istype(F))
		return
	if(world.time >= expires)
		coats = 0
	expires = world.time + 1 MINUTE
	if(++coats >= 3)
		visible_message(SPAN_DANGER("The deck gives way beneath the acid!"))
		qdel(src)
		F.breach_floor()
	else if(coats == 2)
		visible_message(SPAN_WARNING("The deck buckles as the acid eats into it."))

/obj/effect/nurgle_acid/proc/corrode()
	if(world.time >= expires || !istype(loc, /turf/simulated/floor))
		qdel(src)
		return
	for(var/mob/living/L in loc)
		if(L.stat == DEAD || (L.status_flags & GODMODE))
			continue
		L.apply_damage(7 * coats, DAMAGE_BURN, L.lying ? BP_CHEST : pick(BP_L_FOOT, BP_R_FOOT), DAMAGE_FLAG_ENERGY, armor_pen = 100)
	addtimer(new Callback(src, PROC_REF(corrode)), 2 SECONDS)

/obj/decal/cleanable/dead_flies
	name = "dead flies"
	desc = "Little black bodies and torn wings litter the ground."
	icon = 'icons/map_project/port/dead_flies.dmi'
	icon_state = "dead1"
	var/density_stage = 1

/proc/shed_flies(atom/source)
	var/turf/T = get_turf(source)
	if(!T || isspaceturf(T) || isopenspace(T))
		return
	var/obj/decal/cleanable/dead_flies/pile = locate() in T
	if(!pile)
		new /obj/decal/cleanable/dead_flies(T)
	else if(pile.density_stage < 3)
		pile.density_stage++
		pile.icon_state = "dead[pile.density_stage]"

/singleton/psionic_power/focused/insect_armour
	name = "Insect Armour"
	bar_icon = "insect_armour"
	faculty = PSI_NURGLE
	min_rank = PSI_RANK_ZETA
	cost = 30
	recharge = 12 SECONDS
	reach = 0
	use_description = "Flies hide your face until half the swarm is lost. They intercept shots and soften melee blows. Fire and las cut through them quickly. Replenishing a surviving swarm costs half Power."

/singleton/psionic_power/focused/insect_armour/cast_cost(mob/living/carbon/human/user, atom/target)
	return istype(user) && user.fly_armour ? cost / 2 : cost

/singleton/psionic_power/focused/insect_armour/apply_effect(mob/living/caster, mob/living/carbon/human/target, grade)
	var/capacity = 45 + round(5 * psi_steps(grade, min_rank))
	caster.psi?.sustain_spell(src, new Callback(target, TYPE_PROC_REF(/mob/living/carbon/human, set_fly_armour), 0))
	target.set_fly_armour(capacity, capacity)

/mob/living/carbon/human
	var/fly_capacity = 0
	var/fly_armour = 0
	var/mob/living/simple_animal/insect_swarm/commanded_flies

/mob/living/carbon/human/proc/flies_hide_face()
	return fly_armour > fly_capacity / 2

/mob/living/carbon/human/proc/set_fly_armour(amount, capacity = fly_capacity)
	var/was_thick = flies_hide_face()
	var/was_active = !!fly_armour
	fly_capacity = capacity
	fly_armour = clamp(amount, 0, fly_capacity)
	if(!fly_armour && psi)
		LAZYREMOVE(psi.concentration, /singleton/psionic_power/focused/insect_armour)
	if(was_active != !!fly_armour && psi?.ui)
		var/obj/screen/psi/button/B = psi.ui.buttons[/singleton/psionic_power/focused/insect_armour]
		if(B)
			B.price = psi.power_cost(B.spell.cast_cost(src, src), B.spell)
			B.last_count = null
			psi.ui.refresh(TRUE)
	if(was_thick != flies_hide_face() || was_active != !!fly_armour)
		SetName(get_visible_name())
		queue_icon_update()
		if(!fly_armour)
			visible_message(SPAN_NOTICE("The last flies scatter from [src]."))
		else if(!flies_hide_face())
			visible_message(SPAN_NOTICE("The flies thin out around [src]'s face."))
		else
			visible_message(SPAN_WARNING("A cloud of flies settles over [src]'s face."))

/mob/living/carbon/human/proc/lose_flies(amount)
	if(fly_armour && amount > 0)
		shed_flies(src)
		set_fly_armour(fly_armour - amount)

/mob/living/carbon/human/proc/fly_screen(damage, damage_type, flags, obj/weapon)
	var/ranged = (flags & (DAMAGE_FLAG_BULLET | DAMAGE_FLAG_LASER | DAMAGE_FLAG_ENERGY)) || istype(weapon, /obj/item/projectile)
	var/hot = damage_type == DAMAGE_BURN || (flags & DAMAGE_FLAG_LASER)
	if(!ranged && !hot && !(flags & (DAMAGE_FLAG_MELEE | DAMAGE_FLAG_EXPLODE)))
		return damage
	var/loss = hot ? 3 : 1
	var/stopped = min(damage * (ranged ? 0.60 : 0.08), fly_armour / loss)
	lose_flies(damage * loss)
	return damage - stopped

/mob/living/carbon/human/proc/clear_insects()
	rot_generation++
	if(fly_armour)
		set_fly_armour(0)
	QDEL_NULL(commanded_flies)

/singleton/psionic_power/focused/insect_swarm
	name = "Insect Swarm"
	bar_icon = "swarm"
	faculty = PSI_NURGLE
	min_rank = PSI_RANK_DELTA
	cost = 60
	recharge = 45 SECONDS
	reach = 0
	use_description = "Call a swarm of biting flies. Point at a victim to attack, a floor to move and stop, or yourself to follow. A new swarm replaces the old one."

/singleton/psionic_power/focused/insect_swarm/apply_effect(mob/living/caster, mob/living/carbon/human/target, grade)
	QDEL_NULL(target.commanded_flies)
	var/mob/living/simple_animal/insect_swarm/S = new(target.loc)
	target.commanded_flies = S
	S.master = target
	S.maxhealth += (grade - min_rank) * 15
	S.health = S.maxhealth
	S.order(target, target)
	to_chat(target, SPAN_NOTICE("Point at someone to send the flies after them. Point at the floor to make them wait there or at yourself to call them back."))

/mob/living/simple_animal/insect_swarm
	name = "swarm of flies"
	desc = "A dense black cloud of biting flies."
	icon = 'icons/map_project/port/nurgle_flies.dmi'
	icon_state = "cloud"
	icon_living = "cloud"
	icon_dead = "cloud"
	default_pixel_x = -4
	default_pixel_y = -4
	pixel_x = -4
	pixel_y = -4
	maxhealth = 90
	health = 90
	density = FALSE
	can_bleed = FALSE
	meat_amount = 0
	bone_amount = 0
	skin_amount = 0
	min_gas = null
	max_gas = null
	minbodytemp = 0
	maxbodytemp = 400
	heat_damage_per_tick = 12
	pass_flags = PASS_FLAG_TABLE | PASS_FLAG_GRILLE
	ai_holder = /datum/ai_holder/simple_animal/melee/insect_swarm
	natural_weapon = /obj/item/natural_weapon/fly_bites
	var/mob/living/carbon/human/master

/obj/item/natural_weapon/fly_bites
	name = "biting flies"
	attack_verb = list("bit", "stung")
	force = 13
	armor_penetration = 4
	attack_cooldown = 1 SECOND

/datum/ai_holder/simple_animal/melee/insect_swarm
	hostile = FALSE
	cooperative = FALSE
	wander = FALSE
	destructive = FALSE
	violent_breakthrough = FALSE
	returns_home = FALSE
	max_home_distance = 0
	follow_distance = 1
	speak_chance = 0

/datum/ai_holder/simple_animal/melee/insect_swarm/react_to_attack(atom/movable/attacker)
	return FALSE

/datum/ai_holder/simple_animal/melee/insect_swarm/find_target(list/possible_targets, has_targets_list = FALSE)
	return FALSE

/mob/living/simple_animal/insect_swarm/IIsAlly(mob/living/L)
	return L == master || L == src

/mob/living/simple_animal/insect_swarm/proc/order(mob/living/user, atom/A)
	if(!master || master != user || user.incapacitated() || stat || !A || z != user.z || !(A in view(7, user)))
		return FALSE
	if(isliving(A))
		if(A == src || (A != master && !ai_holder.can_pursue(A)))
			return FALSE
	else if(!istype(A, /turf/simulated/floor))
		return FALSE
	ai_holder.remove_target()
	ai_holder.lose_follow()
	ai_holder.destination = null
	ai_holder.forget_path()
	if(A == master)
		ai_holder.set_follow(master)
	else if(isturf(A))
		ai_holder.give_destination(A, 0)
	else
		ai_holder.give_target(A, TRUE)
	return TRUE

/mob/living/simple_animal/insect_swarm/can_fall(anchor_bypass, turf/location_override)
	return FALSE

/mob/living/simple_animal/insect_swarm/bullet_act(obj/item/projectile/P, def_zone)
	if(!P || P.nodamage)
		return ..()
	if(status_flags & GODMODE)
		return PROJECTILE_FORCE_MISS
	var/damage = P.get_damage_against(src)
	if(P.damage_type == DAMAGE_BURN || (P.damage_flags() & DAMAGE_FLAG_LASER))
		adjustFireLoss(damage)
	else
		adjustBruteLoss(damage * 0.15)
	P.on_hit(src)
	return FALSE

/mob/living/simple_animal/insect_swarm/adjustFireLoss(amount)
	adjustBruteLoss(on_fire ? amount : amount * 2.5)

/mob/living/simple_animal/insect_swarm/adjustBruteLoss(amount)
	var/before = health
	. = ..(amount > 0 ? amount * (on_fire ? 1.625 : 0.65) : amount)
	if(health < before && stat != DEAD)
		shed_flies(src)

/mob/living/simple_animal/insect_swarm/death()
	. = ..()
	qdel(src)

/mob/living/simple_animal/insect_swarm/Destroy()
	if(master?.commanded_flies == src)
		master.commanded_flies = null
	master = null
	return ..()

/singleton/psionic_power/focused/rotting_touch
	name = "Rotting Touch"
	bar_icon = "rotting_touch"
	faculty = PSI_NURGLE
	min_rank = PSI_RANK_THETA
	cost = 20
	recharge = 8 SECONDS
	reach = 1
	hostile = TRUE
	damage_die = 6
	damage_dice = list(2, 3, 3, 4, 5, 6, 8, 10)
	damage_bonus = list(10, 13, 16, 20, 26, 32, 40, 50)
	use_description = "Rot the flesh of the limb you touch. A failed Vigor save saps Strength for twelve seconds."

/singleton/psionic_power/focused/rotting_touch/valid_target(mob/living/caster, mob/living/target)
	return ..() && caster.Adjacent(target)

/singleton/psionic_power/focused/rotting_touch/apply_effect(mob/living/caster, mob/living/carbon/human/target, grade, damage)
	target.apply_damage(damage, DAMAGE_BRUTE, caster.zone_sel?.selecting || BP_CHEST, pact_source = caster)
	if(!QDELETED(target) && !target.resist_psi_effect(grade))
		attune(target, list("attributes" = list(SKILL_STRENGTH = -2)), 12 SECONDS)

/singleton/psionic_power/focused/ray_sickness
	name = "Ray of Sickness"
	bar_icon = "ray_sickness"
	faculty = PSI_NURGLE
	min_rank = PSI_RANK_ZETA
	cost = 35
	recharge = 12 SECONDS
	reach = 7
	hostile = TRUE
	damage_die = 6
	damage_dice = list(3, 3, 4, 5, 6, 8, 10)
	damage_bonus = list(12, 16, 20, 24, 30, 36, 45)
	use_description = "Poison a single victim. A Vigor save halves the dose."

/singleton/psionic_power/focused/ray_sickness/apply_effect(mob/living/caster, mob/living/carbon/human/target, grade, damage)
	caster.psi_origin().Beam(target, "g_beam", 'icons/map_project/port/psi_lightning.dmi', time = 5)
	target.adjustToxLoss(target.resist_psi_effect(grade) ? damage * 0.5 : damage)

/mob/living/carbon/human
	var/list/rot_curses
	var/rot_generation = 0

/mob/living/carbon/human/proc/end_rot_curses()
	for(var/weakref/ref in rot_curses)
		var/mob/living/carbon/human/victim = ref.resolve()
		victim?.clear_rot_curse(rot_curses[ref])
	rot_curses = null

/mob/living/carbon/human/proc/clear_rot_curse(list/curse)
	if(physiology_modifiers?["rot_curse"] == curse)
		set_physiology_modifiers("rot_curse", null)
		remove_attribute_modifier("rot_curse")

/singleton/psionic_power/focused/curse
	name = "Curse"
	bar_icon = "rot_curse"
	faculty = PSI_NURGLE
	min_rank = PSI_RANK_EPSILON
	cost = 60
	recharge = 90 SECONDS
	reach = 7
	hostile = TRUE
	use_sound = null
	use_description = "Curse the victim's strength, footing or constitution. Vigor resists. A poor Dexterity roll betrays you. Your death breaks every curse you cast."

/singleton/psionic_power/focused/curse/valid_target(mob/living/caster, mob/living/carbon/human/target)
	return ..() && !(target.status_flags & GODMODE) && !target.isSynthetic() && !target.physiology_modifiers?["rot_curse"]

/singleton/psionic_power/focused/curse/pulse(turf/center, duration, warning)
	// Resolve the tell only after the Dexterity roll.
	return

/singleton/psionic_power/focused/curse/proc/curse_duration(failure)
	if(failure >= 12)
		return 0
	return (failure <= 5 ? 10 + 10 * failure : 60 + 20 * (failure - 5)) MINUTES

/singleton/psionic_power/focused/curse/resolve(mob/living/carbon/human/caster, mob/living/carbon/human/target, grade)
	if(skill_roll() + attribute_roll_modifier(caster.get_attribute(SKILL_DEXTERITY)) < 12)
		var/obj/temporary/flare = new(caster.loc, 6, 'icons/map_project/port/warp_cast.dmi', "aura")
		flare.color = "#92ff44"
		var/obj/temporary/fleck = new(target.loc, 4, 'icons/map_project/port/warp_cast.dmi', "sparks")
		fleck.color = flare.color
		fleck.alpha = 75
		fleck.transform = matrix().Scale(0.45)
	else if(caster.client)
		var/image/cue = image('icons/map_project/port/warp_cast.dmi', caster, "aura", ABOVE_HUMAN_LAYER)
		cue.color = "#92ff44"
		flick_overlay(cue, list(caster.client), 5)
	var/failure = 14 + grade - min_rank - skill_roll() - attribute_roll_modifier(target.get_attribute(SKILL_VIGOR))
	// The usual resistance notice would give the cast away.
	if(target.deflect_psionic_attack(null) || target.resist_psi_effect(grade, save_margin = -failure, silent = TRUE) || target.physiology_modifiers?["rot_curse"] || caster.stat == DEAD)
		to_chat(caster, SPAN_WARNING("Your curse fails to take hold."))
		return
	var/list/curse = pick(list(
		list("load" = 1.3),
		list("movement" = 1.35, "sprint_cost" = 1.5),
		list("attributes" = list(SKILL_VIGOR = -5), "pain" = 1.4)
	))
	bind_curse(caster, target, curse, curse_duration(failure))
	to_chat(caster, SPAN_NOTICE("Your curse takes hold."))

/singleton/psionic_power/focused/curse/proc/bind_curse(mob/living/carbon/human/caster, mob/living/carbon/human/target, list/curse, duration)
	var/weakref/victim = weakref(target)
	LAZYSET(caster.rot_curses, victim, curse)
	target.set_physiology_modifiers("rot_curse", curse)
	// Frailty can outlast the initial loss of Strength.
	if(curse["load"])
		target.set_attribute_modifier("rot_curse", list(SKILL_STRENGTH = -5), 90 SECONDS)
	if(duration)
		addtimer(new Callback(src, PROC_REF(expire_curse), weakref(caster), victim, curse), duration)

/singleton/psionic_power/focused/curse/proc/expire_curse(weakref/source, weakref/victim, list/curse)
	var/mob/living/carbon/human/caster = source.resolve()
	if(caster?.rot_curses?[victim] == curse)
		caster.rot_curses -= victim
		var/mob/living/carbon/human/target = victim.resolve()
		target?.clear_rot_curse(curse)


/singleton/psionic_power/focused/field/miasma
	name = "Miasma"
	bar_icon = "miasma"
	faculty = PSI_NURGLE
	min_rank = PSI_RANK_GAMMA
	cost = 90
	recharge = 45 SECONDS
	reach = 0
	preview = FALSE
	windup = 1 SECOND
	damage_die = 4
	damage_dice = list(1, 1, 2, 2)
	damage_bonus = list(3, 6, 9, 13)
	use_description = "For twenty seconds, poison people within three tiles every two seconds. At Alpha and above even the flock can die. Replaces Plague Wind."
	var/wind = FALSE

/singleton/psionic_power/focused/field/miasma/plague_wind
	name = "Plague Wind"
	bar_icon = "plague_wind"
	min_rank = PSI_RANK_ALPHA
	cost = 240
	recharge = 90 SECONDS
	damage_die = 6
	damage_dice = list(3, 4)
	damage_bonus = list(16, 22)
	wind = TRUE
	use_description = "For twenty seconds, rot flesh and armour within four tiles. Vigor slows the decay. Only you are safe. Replaces Miasma."

/singleton/psionic_power/focused/field/miasma/radius(grade)
	return wind ? 4 : 3

/singleton/psionic_power/focused/field/miasma/pattern(turf/origin, turf/mark, grade, area_radius)
	// The field follows the caster. Check paths to occupants at each pulse.
	return list(origin)

/singleton/psionic_power/focused/field/miasma/release(mob/living/carbon/human/caster, atom/target, turf/mark, list/tiles, grade, area_radius, damage)
	if(istype(caster))
		if(caster.psi)
			caster.psi.release_focus(wind ? /singleton/psionic_power/focused/field/miasma : /singleton/psionic_power/focused/field/miasma/plague_wind)
			caster.psi.sustain_spell(src, new Callback(src, PROC_REF(stop_miasma), caster), 20 SECONDS)
			GLOB.moved_event.register(caster, src, PROC_REF(check_aura_location))
		breathe(caster, ++caster.rot_generation, grade, area_radius, damage, world.time + 20 SECONDS)

/singleton/psionic_power/focused/field/miasma/proc/breathe(mob/living/carbon/human/caster, generation, grade, area_radius, damage, deadline)
	if(QDELETED(caster) || caster.stat == DEAD || generation != caster.rot_generation || world.time >= deadline || !isturf(caster.loc))
		return
	var/obj/temporary/cloud = new(caster.loc, 14, 'icons/map_project/port/warp_cast.dmi', "aura")
	cloud.color = wind ? "#dae64b" : "#81c53d"
	cloud.alpha = 155
	animate(cloud, transform = matrix().Scale(2 * area_radius + 1), alpha = 0, time = 14)
	for(var/mob/living/carbon/human/H in range(area_radius, caster))
		if(H == caster || H.stat == DEAD || (H.status_flags & GODMODE) || !isturf(H.loc) || (grade < PSI_RANK_ALPHA && H.sworn_to_nurgle()))
			continue
		if(!psi_path_clear(caster.loc, H.loc, TRUE) || H.deflect_psionic_attack(null))
			continue
		expose(H, grade, damage)
	if(world.time + 2 SECONDS < deadline)
		addtimer(new Callback(src, PROC_REF(breathe), caster, generation, grade, area_radius, damage, deadline), 2 SECONDS)

/singleton/psionic_power/focused/field/miasma/proc/expose(mob/living/carbon/human/H, grade, damage)
	var/margin = skill_roll() + attribute_roll_modifier(H.get_attribute(SKILL_VIGOR)) - (14 + grade - min_rank)
	var/saved = H.resist_psi_effect(grade, save_margin = margin, silent = TRUE)
	new /obj/temporary(H.loc, 5, 'icons/map_project/port/warp_cast.dmi', "acid")
	if(!wind)
		H.adjustToxLoss(saved ? damage * 0.25 : damage)
		return
	var/list/wear = list()
	for(var/obj/item/piece in list(H.head, H.wear_suit))
		wear[piece] = piece.armor_durability() * (saved ? 0.05 : 0.15)
	commit_armor_wear(wear)
	attune(H, list("attributes" = list(SKILL_STRENGTH = saved ? -2 : -5), "movement" = saved ? 1.1 : 1.3), 5 SECONDS)
	var/decay = damage * (saved ? 0.4 : 1)
	H.adjustToxLoss(decay * 0.5)
	H.adjustBruteLoss(decay * 0.5)

/datum/mind
	var/list/summoned_plaguebearers

/mob/living/simple_animal/hostile/daemon/plaguebearer/cradle/lesser
	name = "lesser plaguebearer"
	maxhealth = 85
	health = 85
	skillset = /datum/skillset/creature/daemon/minion

/singleton/psionic_power/focused/summon_daemon
	name = "Summon Daemon"
	bar_icon = "summon_plaguebearer"
	faculty = PSI_NURGLE
	min_rank = PSI_RANK_BETA
	cost = 110
	recharge = 20 SECONDS
	reach = 0
	use_description = "Summon a lesser plaguebearer. Point or speak to command it. You can keep three alive at Beta, four at Alpha and five at Alpha Plus."

/singleton/psionic_power/focused/summon_daemon/proc/has_room(datum/mind/master, grade)
	if(!master)
		return FALSE
	for(var/weakref/ref in master.summoned_plaguebearers)
		var/mob/living/D = ref.resolve()
		if(!D || D.stat == DEAD)
			master.summoned_plaguebearers -= ref
	return length(master.summoned_plaguebearers) < 3 + grade - min_rank

/singleton/psionic_power/focused/summon_daemon/valid_target(mob/living/caster, mob/living/target)
	return ..() && has_room(caster.mind, effect_grade(caster))

/singleton/psionic_power/focused/summon_daemon/apply_effect(mob/living/caster, mob/living/target, grade)
	if(!has_room(caster.mind, grade))
		return
	var/mob/living/simple_animal/hostile/daemon/plaguebearer/cradle/lesser/D = new(caster.loc)
	D.faction = GLOB.nurgle_cult.faction
	var/datum/ai_holder/simple_animal/melee/daemon/flock/F = D.ai_holder
	F.builder = weakref(caster.mind)
	D.add_language(LANGUAGE_CULT)
	D.default_language = all_languages[LANGUAGE_CULT]
	LAZYADD(caster.mind.summoned_plaguebearers, weakref(D))
	F.order(caster, caster)

/singleton/psionic_power/focused/boon
	name = "Boon"
	bar_icon = "rot_boon"
	faculty = PSI_NURGLE
	min_rank = PSI_RANK_BETA
	cost = 150
	recharge = 2 MINUTES
	reach = 3
	hostile = TRUE
	use_description = "Bestow horns or tendrils on another. Outsiders who fail a Vigor save swear themselves to Nurgle. The flock accepts the gift freely."

/singleton/psionic_power/focused/boon/valid_target(mob/living/caster, mob/living/carbon/human/target)
	if(!..() || (target.status_flags & GODMODE) || !(target.species?.name in HUMAN_SPECIES) || target.isSynthetic())
		return FALSE
	var/datum/chaos_oath/nurgle/oath = target.mind?.chaos_oath
	if(istype(oath))
		return !oath.champion_mark
	return target.can_take_chaos_oath() && GLOB.nurgle_cult.can_become_antag(target.mind)

/singleton/psionic_power/focused/boon/apply_effect(mob/living/caster, mob/living/carbon/human/target, grade, damage, dice = skill_roll())
	if(!target.sworn_to_nurgle())
		var/dc = 13 + 4 * (grade - min_rank)
		var/margin = dice + attribute_roll_modifier(target.get_attribute(SKILL_VIGOR)) - dc
		if(target.resist_psi_effect(grade, save_margin = margin))
			to_chat(caster, SPAN_WARNING("[target] resists the gift."))
			return
		if(!GLOB.nurgle_cult.induct(target, 0, "You belong to Nurgle now. You are loyal to the Grandfather and his flock."))
			return
	var/datum/chaos_oath/nurgle/oath = target.mind.chaos_oath
	if(istype(oath) && !oath.champion_mark)
		oath.champion_mark = oath.champion_appearance(prob(50))
		target.queue_icon_update()
		target.visible_message(SPAN_DANGER("[target]'s flesh splits as [oath.champion_mark.icon_state == "bone_horns" ? "horns" : "tendrils"] force their way out!"))

/singleton/psionic_power/focused/field/miasma/proc/stop_miasma(mob/living/carbon/human/caster)
	GLOB.moved_event.unregister(caster, src, PROC_REF(check_aura_location))
	if(!QDELETED(caster))
		caster.rot_generation++
