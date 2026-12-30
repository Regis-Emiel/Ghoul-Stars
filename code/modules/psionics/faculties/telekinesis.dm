/singleton/psionic_faculty/telekinesis
	id = PSI_TELEKINESIS
	name = "telekinesis"
	associated_intent = I_GRAB
	armour_types = list("melee", "bullet")

/singleton/psionic_power/telekinesis
	faculty = PSI_TELEKINESIS
	use_manifest = TRUE
	use_sound = null
	abstract_type = /singleton/psionic_power/telekinesis

/singleton/psionic_power/telekinesis/psiblade
	name =            "Psiblade"
	bar_icon = "psiblade"
	cost =            16
	cooldown =        20
	recharge = 5 SECONDS
	min_rank =        PSI_RANK_IOTA
	use_description = "Activate an empty hand on harm to form a blade. Force 16/20/25/30/36/50/62/78/94, penetration 6/8/10/12/14/16/18/20/24, upkeep 1-7. You need Delta to cut through power armour."
	admin_log = FALSE

/singleton/psionic_power/telekinesis/psiblade/invoke(mob/living/user, mob/living/target)
	if((target && user != target) || user.a_intent != I_HURT)
		return FALSE
	. = ..()
	if(.)
		switch(user.psi.cast_grade(PSI_TELEKINESIS))
			if(PSI_RANK_ALPHA_PLUS)
				return new /obj/item/psychic_power/psiblade/alpha/plus(user, user)
			if(PSI_RANK_ALPHA)
				return new /obj/item/psychic_power/psiblade/alpha(user, user)
			if(PSI_RANK_BETA)
				return new /obj/item/psychic_power/psiblade/beta(user, user)
			if(PSI_RANK_GAMMA)
				return new /obj/item/psychic_power/psiblade/gamma(user, user)
			if(PSI_RANK_EPSILON)
				return new /obj/item/psychic_power/psiblade/epsilon(user, user)
			if(PSI_RANK_DELTA)
				return new /obj/item/psychic_power/psiblade/delta(user, user)
			if(PSI_RANK_THETA)
				return new /obj/item/psychic_power/psiblade/theta(user, user)
			if(PSI_RANK_ZETA)
				return new /obj/item/psychic_power/psiblade/zeta(user, user)
			else
				return new /obj/item/psychic_power/psiblade(user, user)

/singleton/psionic_power/telekinesis/telekinesis
	name =            "Telekinesis"
	bar_icon = "telekinesis"
	cost =            12
	cooldown =        10
	recharge = 2 SECONDS
	use_ranged =      TRUE
	use_manifest =    FALSE
	min_rank =        PSI_RANK_THETA
	use_description = "Use grab from 4-7 tiles away, then click to throw. Theta can lift Small items. Delta lifts Medium creatures, Gamma lifts Large and Beta lifts Huge. In combat mode, Small items fly straight. Tiny items cannot be launched."
	admin_log = FALSE
	use_sound = 'sound/effects/psi/power_used.ogg'

/singleton/psionic_power/telekinesis/telekinesis/invoke(mob/living/user, atom/movable/target)
	if(user.a_intent != I_GRAB || !istype(target) || target == user || !target.simulated || !isturf(target.loc) || target.throwing)
		return FALSE
	var/grade = user.psi.cast_grade(PSI_TELEKINESIS)
	var/turf/origin = user.psi_origin()
	if(!isturf(user.loc) || origin.z != target.z || get_dist(origin, target) > telekinetic_reach(grade) || !(target in view(telekinetic_reach(grade), origin)) || !psi_path_clear(origin, target.loc, TRUE))
		to_chat(user, SPAN_WARNING("Your telekinetic power won't reach that far."))
		return FALSE
	if(isliving(target))
		var/mob/living/victim = target
		if(victim.buckled || victim.anchored || grade < telekinetic_grip_grade(victim))
			to_chat(user, SPAN_WARNING("You cannot lift [victim]."))
			return FALSE
	if(!..())
		return FALSE
	if(isliving(target))
		var/mob/living/resisting = target
		if(resisting.deflect_psionic_attack(user) || resisting.resist_psi_effect(grade, TRUE))
			return TRUE
	if(target.anchored || grade < telekinetic_grip_grade(target))
		if(!target.do_simple_ranged_interaction(user))
			to_chat(user, SPAN_WARNING("You cannot move [target]."))
		return TRUE
	var/obj/item/psychic_power/telekinesis/tk = new(user)
	tk.set_focus(target, grade)
	user.visible_message(SPAN_NOTICE("\The [user] reaches out."))
	return tk

/singleton/psionic_power/focused/quen
	name = "Quen"
	bar_icon = "quen"
	faculty = PSI_TELEKINESIS
	min_rank = PSI_RANK_THETA
	reach = 0
	cost = 10
	recharge = 20 SECONDS
	use_description = "Ward yourself for ten minutes against one hit. A bolter breaks through below Delta."

/singleton/psionic_power/focused/quen/shield
	name = "Quen Shield"
	bar_icon = "quen_shield"
	min_rank = PSI_RANK_ZETA
	cost = 34
	recharge = 35 SECONDS
	use_description = "Protect your tile and the eight around you for a minute. Share 1/2/3/4/5/6/7 hits. Recover one every five seconds until broken. Below Delta, another spell ends the shield."

GLOBAL_LIST_EMPTY(quen_fields)

/datum/psi_complexus
	var/quen_grade
	var/field_grade
	var/field_hits
	var/field_recovery

/singleton/psionic_power/focused/quen/apply_effect(mob/living/caster, mob/living/target, grade)
	var/datum/psi_complexus/P = caster.psi
	P.sustain_spell(src, new Callback(P, TYPE_PROC_REF(/datum/psi_complexus, end_quen)), 10 MINUTES)
	P.quen_grade = grade

/datum/psi_complexus/proc/end_quen()
	quen_grade = 0

/singleton/psionic_power/focused/quen/shield/apply_effect(mob/living/caster, mob/living/target, grade)
	var/datum/psi_complexus/P = caster.psi
	var/datum/callback/cleanup = new Callback(P, TYPE_PROC_REF(/datum/psi_complexus, end_quen_field))
	P.sustain_spell(src, cleanup, 1 MINUTE)
	P.field_grade = grade
	P.field_hits = 1 + grade - min_rank
	P.field_recovery = world.time
	GLOB.quen_fields |= P
	P.show_quen_field(cleanup)

/datum/psi_complexus/proc/show_quen_field(datum/callback/grant)
	if(concentration?[/singleton/psionic_power/focused/quen/shield] != grant)
		return
	if(!can_use_passive() || !isturf(owner.loc))
		release_focus(/singleton/psionic_power/focused/quen/shield)
		return
	var/obj/temporary/ring = new(owner.loc, 10, 'icons/map_project/port/warp_cast.dmi', "aura")
	ring.color = "#88ceff"
	ring.alpha = 90
	ring.transform = matrix().Scale(3)
	animate(ring, alpha = 0, time = 10)
	addtimer(new Callback(src, PROC_REF(show_quen_field), grant), 1 SECOND)

/datum/psi_complexus/proc/end_quen_field()
	GLOB.quen_fields -= src
	field_hits = 0
	field_grade = 0

/datum/psi_complexus/proc/refresh_quen_hits()
	var/gained = round((world.time - field_recovery) / (5 SECONDS))
	if(gained)
		field_hits = min(1 + field_grade - PSI_RANK_ZETA, field_hits + gained)
		field_recovery += gained * (5 SECONDS)

/mob/living/proc/covering_quen_field()
	for(var/datum/psi_complexus/P in GLOB.quen_fields)
		if(!P.can_use_passive() || P.owner.z != z || !isturf(loc) || !isturf(P.owner.loc) || get_dist(src, P.owner) > 1 || !psi_path_clear(P.owner.loc, loc))
			continue
		return P

/mob/living/proc/quen_intercepts(damage, flags, obj/weapon)
	if(damage <= 0 || (flags & DAMAGE_FLAG_BYPASS_PSI) || (!psi?.quen_grade && !length(GLOB.quen_fields)))
		return FALSE
	var/grade
	var/datum/psi_complexus/P = covering_quen_field()
	if(P)
		grade = P.field_grade
		P.refresh_quen_hits()
		if(P.field_hits == 1 + grade - PSI_RANK_ZETA)
			P.field_recovery = world.time
		if(--P.field_hits <= 0)
			P.release_focus(/singleton/psionic_power/focused/quen/shield)
	if(!grade && psi?.quen_grade && psi.can_use_passive())
		grade = psi.quen_grade
		psi.release_focus(/singleton/psionic_power/focused/quen)
	if(!grade)
		return FALSE
	var/obj/temporary/flare = new(get_turf(src), 5, 'icons/map_project/port/warp_cast.dmi', "burst")
	flare.color = "#88ceff"
	if(grade < PSI_RANK_DELTA && (istype(weapon, /obj/item/projectile/bullet/bolt) || damage > 35 + 15 * (grade - PSI_RANK_THETA)))
		return FALSE
	return TRUE

/singleton/psionic_power/focused/feather_fall
	name = "Feather Fall"
	bar_icon = "feather_fall"
	faculty = PSI_TELEKINESIS
	min_rank = PSI_RANK_EPSILON
	cost = 20
	recharge = 20 SECONDS
	reach = 0
	use_description = "Land safely for two minutes. You still descend through open decks."

/singleton/psionic_power/focused/feather_fall/mass
	name = "Mass Feather Fall"
	bar_icon = "mass_feather"
	min_rank = PSI_RANK_DELTA
	cost = 52
	recharge = 35 SECONDS
	use_description = "Grant yourself and everyone within three tiles safe landings for two minutes."

/mob/living/carbon/human/var/list/feather_fall

/singleton/psionic_power/focused/feather_fall/apply_effect(mob/living/caster, mob/living/target, grade)
	var/list/recipients = list()
	var/list/targets = istype(src, /singleton/psionic_power/focused/feather_fall/mass) ? view(3, caster.psi_origin()) : list(caster)
	caster.psi.sustain_spell(src, new Callback(src, PROC_REF(end_fall), recipients), 2 MINUTES)
	for(var/mob/living/carbon/human/H in targets)
		if(H.stat == DEAD || !isturf(H.loc) || !psi_path_clear(caster.psi_origin(), H.loc))
			continue
		recipients += weakref(H)
		LAZYINITLIST(H.feather_fall)
		H.feather_fall += list(recipients)
		pulse(H.loc, 7)

/singleton/psionic_power/focused/feather_fall/proc/end_fall(list/recipients)
	for(var/weakref/W in recipients)
		var/mob/living/carbon/human/H = W.resolve()
		if(H)
			H.feather_fall -= list(recipients)
			UNSETEMPTY(H.feather_fall)

/singleton/psionic_power/focused/disarm
	name = "Disarm"
	bar_icon = "tk_disarm"
	faculty = PSI_TELEKINESIS
	min_rank = PSI_RANK_ZETA
	cost = 24
	recharge = 8 SECONDS
	reach = 6
	hostile = TRUE
	use_description = "Tear one held item free and throw it away. Strength and size help the victim resist."

/singleton/psionic_power/focused/disarm/proc/held_item(mob/living/target)
	for(var/obj/item/I in list(target.get_active_hand(), target.get_inactive_hand()))
		if(I.canremove && !I.anchored && target.canUnEquip(I))
			return I

/singleton/psionic_power/focused/disarm/valid_target(mob/living/caster, mob/living/target)
	return ..() && held_item(target) && psi_path_clear(caster.psi_origin(), target.loc, TRUE)

/singleton/psionic_power/focused/disarm/apply_effect(mob/living/caster, mob/living/target, grade)
	var/obj/item/I = held_item(target)
	if(!I || target.resist_psi_effect(grade, TRUE) || !target.unEquip(I, target.loc) || QDELETED(I) || I.loc != target.loc)
		return
	caster.psi_origin().Beam(I, "kinesis", 'icons/map_project/port/psi_lightning.dmi', time = 3)
	var/distance = min(5, 2 + grade - min_rank)
	I.throw_at(get_ranged_target_turf(target, get_dir(caster.psi_origin(), target), distance), distance, 1, caster, FALSE)

/singleton/psionic_power/focused/psychic_lance
	name = "Psychic Lance"
	bar_icon = "psychic_lance"
	faculty = PSI_TELEKINESIS
	min_rank = PSI_RANK_EPSILON
	cost = 38
	recharge = 6 SECONDS
	reach = 8
	hostile = TRUE
	human_only = FALSE
	damage_die = 6
	damage_dice = list(4, 5, 6, 8, 10, 12)
	damage_bonus = list(16, 23, 31, 40, 50, 62)
	use_description = "Fire a narrow lance of force. It pierces 20/25/30/35/40/45 armour and can be dodged."

/singleton/psionic_power/focused/psychic_lance/resolve(mob/living/caster, mob/living/target, grade)
	var/obj/item/projectile/psychic_lance/L = new(caster.psi_origin())
	L.damage = roll_damage(grade, caster)
	L.armor_penetration = 20 + 5 * (grade - min_rank)
	L.life_span = reach
	L.launch_from_mob(target, caster, BP_CHEST)

/obj/item/projectile/psychic_lance
	name = "psychic lance"
	icon = 'icons/map_project/port/warp_cast.dmi'
	icon_state = "lance"
	color = "#97dfff"
	spell_projectile = TRUE
	damage_type = DAMAGE_BRUTE
	damage_flags = DAMAGE_FLAG_BULLET

/obj/item/projectile/psychic_lance/resolve_mob_hit(mob/living/target, zone, distance)
	if(target.deflect_psionic_attack(firer))
		return 100
	return ..()

/datum/psi_complexus/var/list/kine_marks

/mob/living/proc/kine_item_allowed(obj/item/I)
	if(!istype(I) || I.anchored || !I.canremove || I.throwing || I.w_class > ITEM_SIZE_SMALL || istype(I, /obj/item/stack))
		return FALSE
	if(!I.sharp && !I.edge && !istype(I, /obj/item/material/knife/table))
		return FALSE
	if(I.loc == src)
		return (I in get_equipped_items()) && canUnEquip(I)
	return istype(back, /obj/item/storage/backpack) && I.loc == back && back.loc == src

/mob/living/proc/mark_kine_item()
	set name = "Mark Item"
	set category = "Psyker"
	set src = usr
	var/singleton/psionic_power/focused/field/kine_blade/S = GET_SINGLETON(/singleton/psionic_power/focused/field/kine_blade)
	if(!S.available_to(psi) || incapacitated() || !psi.can_use_passive())
		return
	var/datum/psi_complexus/source = psi
	var/list/items = get_equipped_items()
	if(istype(back, /obj/item/storage/backpack))
		items |= back.contents
	var/list/options = list()
	for(var/obj/item/I in items)
		if(kine_item_allowed(I))
			var/marked = (weakref(I) in psi.kine_marks)
			options["[length(options) + 1]. [I] ([I.loc == src ? "worn" : "pack"])[marked ? " - marked" : ""]"] = I
	if(!length(options))
		to_chat(src, SPAN_WARNING("Wear a small blade or put one directly in your backpack."))
		return
	var/all = "Mark all eligible items"
	options[all] = TRUE
	var/choice = input(src, "Select an item to mark or unmark it.", "Kine Blade") as null|anything in options
	if(!choice || !psi || psi != source || !S.available_to(psi) || incapacitated() || !psi.can_use_passive())
		return
	LAZYINITLIST(psi.kine_marks)
	for(var/label in options)
		var/obj/item/I = options[label]
		if(label == all || (choice != all && choice != label) || !kine_item_allowed(I))
			continue
		var/weakref/W = weakref(I)
		if(choice != all && (W in psi.kine_marks))
			psi.kine_marks -= W
		else
			psi.kine_marks |= W
	psi.next_kine_blade()
	to_chat(src, SPAN_NOTICE("You have [length(psi.kine_marks)] blades marked."))

/datum/psi_complexus/proc/next_kine_blade()
	var/obj/item/next
	for(var/weakref/W in kine_marks)
		var/obj/item/I = W.resolve()
		if(!I || !owner.kine_item_allowed(I))
			kine_marks -= W
		else if(!next)
			next = I
	return next

/singleton/psionic_power/focused/field/kine_blade
	name = "Kine Blade"
	bar_icon = "kine_blade"
	faculty = PSI_TELEKINESIS
	min_rank = PSI_RANK_EPSILON
	cost = 5
	cooldown = 5
	recharge = 5
	reach = 8
	windup = 0
	hostile = TRUE
	use_description = "Use Psyker > Mark Item on small blades worn or in your backpack. Each cast fires one real blade at the chosen tile. You can fire twice a second."

/singleton/psionic_power/focused/field/kine_blade/valid_target(mob/living/caster, atom/target)
	if(caster.psi.projection)
		to_chat(caster, SPAN_WARNING("Your blades are back with your body."))
		return FALSE
	if(!caster.psi.next_kine_blade())
		to_chat(caster, SPAN_WARNING("Use Mark Item under Psyker to ready a blade."))
		return FALSE
	return ..()

/singleton/psionic_power/focused/field/kine_blade/begin_cast(mob/living/caster, atom/target, grade)
	var/obj/item/I = caster.psi.next_kine_blade()
	var/turf/mark = get_turf(target)
	if(!I || !mark)
		return
	if(I.loc == caster)
		if(!caster.unEquip(I, caster.loc))
			return
	else
		var/obj/item/storage/backpack/B = caster.back
		B.remove_from_storage(I, caster.loc)
	if(QDELETED(I) || I.loc != caster.loc)
		return
	caster.psi.kine_marks -= weakref(I)
	I.throw_at(mark, reach, 6 + grade - min_rank, caster, spin = FALSE, throw_type = /datum/thrownthing/telekinetic)

/singleton/psionic_power/focused/field/mass_crush
	name = "Mass Crush"
	bar_icon = "mass_crush"
	faculty = PSI_TELEKINESIS
	min_rank = PSI_RANK_GAMMA
	cost = 120
	recharge = 35 SECONDS
	reach = 7
	windup = 2 SECONDS
	damage_die = 6
	damage_dice = list(8, 12, 16, 20)
	damage_bonus = list(52, 78, 124, 180)
	impact_sound = 'sound/effects/psi/vanderlin/gravity.ogg'
	use_description = "Crush and pin everyone else within two tiles of your mark. The same defences apply as for Psychic Crush."

/singleton/psionic_power/focused/field/mass_crush/radius(grade)
	return 2

/singleton/psionic_power/focused/field/mass_crush/release(mob/living/caster, atom/target, turf/mark, list/tiles, grade, area_radius, damage)
	var/singleton/psionic_power/focused/crush/C = GET_SINGLETON(/singleton/psionic_power/focused/crush)
	for(var/turf/T in tiles)
		pulse(T, 5)
		for(var/mob/living/L in T)
			if(L != caster && L.stat != DEAD && !(L.status_flags & GODMODE) && !L.deflect_psionic_attack(caster))
				C.apply_effect(caster, L, grade, damage)

/singleton/psionic_power/focused/field/vortex
	name = "Vortex"
	bar_icon = "vortex"
	faculty = PSI_TELEKINESIS
	min_rank = PSI_RANK_BETA
	cost = 155
	recharge = 45 SECONDS
	reach = 8
	windup = 15
	damage_die = 6
	damage_dice = list(10, 14, 18)
	damage_bonus = list(50, 61, 72)
	impact_sound = 'sound/effects/psi/vanderlin/gravity.ogg'
	use_description = "Draw nearby bodies into a gravity well. Strength helps resist the pull. Anyone caught at the centre takes heavy damage and falls prone. You are immune."

/singleton/psionic_power/focused/field/vortex/radius(grade)
	return 3 + grade - min_rank

/singleton/psionic_power/focused/field/vortex/release(mob/living/caster, atom/target, turf/mark, list/tiles, grade, area_radius, damage)
	var/list/victims = list()
	var/singleton/psionic_power/focused/field/doom/well = GET_SINGLETON(/singleton/psionic_power/focused/field/doom)
	var/obj/temporary/swirl = new(mark, 3 * (area_radius + 1), 'icons/map_project/port/warp_cast.dmi', "well")
	animate(swirl, transform = matrix().Scale(2), time = 3 * area_radius)
	for(var/turf/T in tiles)
		for(var/mob/living/L in T)
			if(L == caster || L.stat == DEAD || L.anchored || L.buckled || (L.status_flags & GODMODE) || L.deflect_psionic_attack(caster))
				continue
			if(T == mark || !well.resists(L, get_dist(T, mark)))
				victims += L
	for(var/i = 1 to area_radius)
		for(var/mob/living/L in victims.Copy())
			if(QDELETED(L) || L.stat == DEAD || L.anchored || L.buckled || !(L.loc in tiles))
				victims -= L
				continue
			if(L.loc != mark)
				var/turf/next = get_step_towards(L, mark)
				if(!(next in tiles) || !psi_step_clear(L.loc, next) || warp_shield_at(next))
					continue
				step(L, get_dir(L, next))
			if(L.loc == mark)
				victims -= L
				L.apply_damage(damage, DAMAGE_BRUTE, damage_flags = DAMAGE_FLAG_DISPERSED, armor_pen = psi_force_penetration(grade), pact_source = caster)
				if(!QDELETED(L))
					L.Weaken(3)
		if(!length(victims))
			break
		sleep(3)

/singleton/psionic_power/focused/field/annihilation
	name = "Annihilation"
	bar_icon = "annihilation"
	faculty = PSI_TELEKINESIS
	min_rank = PSI_RANK_ALPHA
	cost = 300
	recharge = 90 SECONDS
	reach = 7
	windup = 1 SECOND
	impact_sound = 'sound/effects/psi/vanderlin/gravity.ogg'
	use_description = "Tear apart everyone else in the marked four by four square after one second. Psychic defences can turn the force aside."

/singleton/psionic_power/focused/field/annihilation/pattern(turf/origin, turf/mark, grade, area_radius)
	var/list/tiles = list()
	for(var/x = -1 to 2)
		for(var/y = -1 to 2)
			var/turf/T = locate(mark.x + x, mark.y + y, mark.z)
			if(T && psi_path_clear(mark, T, TRUE))
				tiles += T
	return tiles

/singleton/psionic_power/focused/field/annihilation/release(mob/living/caster, atom/target, turf/mark, list/tiles, grade)
	if(intercept_warp_attack(caster.loc, mark, 400))
		return
	for(var/turf/T in tiles)
		if(!psi_path_clear(caster.loc, T, TRUE))
			continue
		new /obj/temporary(T, 7, 'icons/map_project/port/biomancy.dmi', "rupture")
		for(var/mob/living/L in T)
			if(L == caster || L.stat == DEAD || (L.status_flags & GODMODE) || L.deflect_psionic_attack(caster) || L.quen_intercepts(400, 0))
				continue
			admin_attack_log(caster, L, "Used Annihilation", "Torn apart by Annihilation", "cast Annihilation on")
			L.gib()
