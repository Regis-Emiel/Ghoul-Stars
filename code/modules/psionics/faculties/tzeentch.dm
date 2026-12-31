/singleton/psionic_power/focused/glimpse
	name = "Glimpse of Tomorrow"
	bar_icon = "glimpse"
	faculty = PSI_TZEENTCH
	min_rank = PSI_RANK_THETA
	cost = 20
	recharge = 30 SECONDS
	reach = 0
	use_description = "Gain 1 point of evasion at Theta and another per grade for 20 seconds."

/singleton/psionic_power/focused/glimpse/apply_effect(mob/living/caster, mob/living/carbon/human/target, grade)
	sustain_buff(caster, target, list("evasion_points" = 1 + grade - min_rank), 20 SECONDS)
	new /obj/temporary(target.loc, 12, 'icons/map_project/port/warp_cast.dmi', "eye")

/singleton/psionic_power/focused/deception
	name = "Master of Deception"
	bar_icon = "deception"
	faculty = PSI_TZEENTCH
	min_rank = PSI_RANK_EPSILON
	cost = 12
	recharge = 2 SECONDS
	reach = 5
	use_description = "Copy a visible face and build, clothing or voice for two minutes per cast. Keep one aspect at Epsilon, two at Delta and all three from Gamma. The oldest fades first. Target yourself to dispel the illusion."

/mob/living/carbon/human/var/list/warp_disguise

/singleton/psionic_power/focused/deception/invoke(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!istype(user) || !istype(target) || !ready(user) || !valid_target(user, target))
		return FALSE
	if(user == target)
		user.clear_warp_disguise()
		return FALSE
	var/datum/mind/original = user.mind
	var/list/choices = list("Clothing", "Voice")
	if(target.face_visible())
		choices += "Appearance"
	var/choice = input(user, "What do you wish to imitate?", name) as null|anything in choices
	if(!choice || QDELETED(user) || user.mind != original || QDELETED(target) || (choice == "Appearance" && !target.face_visible()))
		return FALSE
	return ..(user, target, choice)

/singleton/psionic_power/focused/deception/valid_target(mob/living/carbon/human/caster, mob/living/carbon/human/target)
	return ..() && !caster.chimera && !target.chimera && !target.is_cloaked() && !target.is_invisible_to(caster) && !target.HasTrait(/singleton/trait/daemon_host) && caster.can_see_person(target, reach)

/singleton/psionic_power/focused/deception/begin_cast(mob/living/carbon/human/user, mob/living/carbon/human/target, grade, cast_message)
	if(cast_message == "Appearance" && !target.face_visible())
		return
	if(!user.psi.concentration?[type])
		user.psi.sustain_spell(src, new Callback(user, TYPE_PROC_REF(/mob/living/carbon/human, clear_warp_disguise)))
	user.copy_warp_aspect(target, cast_message, grade)
	new /obj/temporary(user.loc, 10, 'icons/map_project/port/warp_cast.dmi', "veil")

/mob/living/carbon/human/proc/copy_warp_aspect(mob/living/carbon/human/model, aspect, grade)
	var/list/grant = list()
	switch(aspect)
		if("Voice")
			grant["name"] = model.GetVoice()
			grant["identity"] = model.voice_key()
			grant["style"] = model.speech_style
			grant["pitch"] = model.speech_pitch
			grant["gender"] = model.gender
		if("Appearance", "Clothing")
			grant["layers"] = model.copy_warp_layers(aspect == "Appearance")
			if(aspect == "Appearance")
				grant["body"] = model.stand_icon
				grant["face"] = weakref(model)
				grant["key"] = "illusion-[sequential_id("facial_disguise")]"
				grant["name"] = model.real_name
				grant["description"] = model.public_description()
				var/obj/item/organ/external/head/head_organ = model.get_organ(BP_HEAD)
				grant["eyes"] = head_organ?.get_eye_overlay()
		else
			return
	LAZYREMOVE(warp_disguise, aspect)
	LAZYSET(warp_disguise, aspect, grant)
	while(length(warp_disguise) > grade - PSI_RANK_EPSILON + 1)
		warp_disguise.Cut(1, 2)
	addtimer(new Callback(src, PROC_REF(clear_warp_disguise), aspect, grant), 2 MINUTES)
	SetName(get_visible_name())
	queue_icon_update()

/mob/living/carbon/human/proc/clear_warp_disguise(aspect, list/grant)
	if(!warp_disguise)
		return
	if(aspect)
		if(warp_disguise[aspect] != grant)
			return
		LAZYREMOVE(warp_disguise, aspect)
	else
		warp_disguise = null
	if(!length(warp_disguise) && psi)
		LAZYREMOVE(psi.concentration, /singleton/psionic_power/focused/deception)
	SetName(get_visible_name())
	queue_icon_update()

/singleton/psionic_power/focused/gateway
	name = "Gateway"
	bar_icon = "gateway"
	faculty = PSI_TZEENTCH
	min_rank = PSI_RANK_BETA
	cost = 150
	recharge = 60 SECONDS
	reach = 0
	use_description = "Open a two-way gate to a floor or armour marked with Psyker > Make Rune, or another follower of Tzeentch with at least 40 favour. Step through or touch either gate. It lasts 10 seconds at Beta, 17.5 at Alpha and about 31 at Alpha Plus."

/singleton/psionic_power/focused/gateway/valid_target(mob/living/caster, atom/target)
	var/obj/decal/cleanable/step_rune/R = target
	var/turf/T = istype(R) ? R.site() : target?.loc
	if(!isturf(T) || !isturf(caster.loc) || isAdminLevel(caster.z) || isAdminLevel(T.z) || caster.loc == T)
		return FALSE
	if((locate(/obj/portal/warp_gate) in caster.loc) || (locate(/obj/portal/warp_gate) in T))
		return FALSE
	if(istype(R))
		return GLOB.tzeentch_cult.step_runes[R.rune_name] == R && R.landing()
	var/mob/living/member = target
	if(!istype(member) || member.stat == DEAD || member.mind?.current != member)
		return FALSE
	var/datum/chaos_oath/tzeentch/oath = member.mind.chaos_oath
	return istype(oath) && oath.favour >= 40

/singleton/psionic_power/focused/gateway/invoke(mob/living/user, atom/target)
	if(!ready(user))
		return FALSE
	var/list/options = list()
	for(var/label in GLOB.tzeentch_cult.step_runes)
		var/obj/decal/cleanable/step_rune/R = GLOB.tzeentch_cult.step_runes[label]
		if(valid_target(user, R))
			options["[R.on_armour ? "Armour" : "Rune"] - [label]"] = R
	for(var/datum/mind/M in GLOB.tzeentch_cult.current_antagonists)
		if(valid_target(user, M.current))
			options["[length(options) + 1]. [M.current.real_name]"] = M.current
	if(!length(options))
		to_chat(user, SPAN_WARNING("There is no destination within your reach."))
		return FALSE
	var/datum/mind/original = user.mind
	var/choice = input(user, "Choose the far end of the gate.", name) as null|anything in options
	if(!choice || QDELETED(user) || original != user.mind || QDELETED(options[choice]))
		return FALSE
	return ..(user, options[choice])

/singleton/psionic_power/focused/gateway/proc/gate_duration(grade)
	return round((10 SECONDS) * (1.75 ** (grade - min_rank)), 1)

/singleton/psionic_power/focused/gateway/begin_cast(mob/living/user, atom/target, grade)
	var/duration = gate_duration(grade)
	var/obj/portal/warp_gate/A = new(user.loc, null, duration)
	var/obj/portal/warp_gate/B = new(get_turf(target), null, duration)
	A.target = B
	B.target = A

/obj/portal/warp_gate
	name = "warp gate"
	desc = "Blue fire curls around a narrow opening in the air."
	icon = 'icons/map_project/port/warp_cast.dmi'
	icon_state = "gate"
	density = FALSE
	var/receiving = FALSE

/obj/portal/warp_gate/teleport(mob/living/traveller)
	var/obj/portal/warp_gate/exit_gate = target
	if(QDELETED(src) || !istype(traveller) || QDELETED(traveller) || QDELETED(exit_gate) || receiving || !isturf(traveller.loc) || !Adjacent(traveller))
		return
	var/singleton/teleport/tele = GET_SINGLETON(/singleton/teleport)
	if(traveller.anchored || traveller.buckled || traveller.controlled_by_grab() || traveller.incapacitated() || !tele.can_transport(traveller) || traveller.blank_blocks_power(exit_gate))
		return
	var/turf/landing = exit_gate.loc
	if(!isturf(landing) || isAdminLevel(landing.z) || landing.density)
		return
	if(is_blocked_turf(landing) || (locate(/mob/living) in landing))
		landing = null
		for(var/turf/simulated/floor/T in orange(1, exit_gate))
			if(!is_blocked_turf(T) && !(locate(/mob/living) in T) && !(locate(/obj/portal) in T) && psi_step_clear(exit_gate.loc, T))
				landing = T
				break
	if(!landing)
		return
	traveller.release_puller()
	traveller.stop_pulling()
	exit_gate.receiving = TRUE
	traveller.forceMove(landing)
	exit_gate.receiving = FALSE

/obj/portal/warp_gate/Crossed(atom/movable/AM)
	if(!receiving && isliving(AM))
		spawn(0)
			if(!QDELETED(AM) && AM.loc == loc)
				teleport(AM)

/obj/portal/warp_gate/Destroy()
	var/obj/portal/warp_gate/other = target
	target = null
	if(!QDELETED(other))
		qdel(other)
	return ..()

/singleton/psionic_power/focused/eviscerate
	name = "Eviscerate"
	bar_icon = "eviscerate"
	faculty = PSI_TZEENTCH
	min_rank = PSI_RANK_BETA
	cost = 130
	recharge = 25 SECONDS
	reach = 8
	hostile = TRUE
	human_only = FALSE
	damage_die = 8
	damage_dice = list(12, 16, 20)
	damage_bonus = list(56, 73, 95)
	use_description = "Fire a piercing bolt of force at one victim. It penetrates 55/65/75 armour and hurls them back 5/6/7 tiles. It can be dodged."

/singleton/psionic_power/focused/eviscerate/resolve(mob/living/caster, mob/living/target, grade)
	var/obj/item/projectile/eviscerate/bolt = prepare_bolt(caster, grade)
	bolt.launch_from_mob(target, caster, BP_CHEST)

/singleton/psionic_power/focused/eviscerate/proc/prepare_bolt(mob/living/caster, grade)
	var/obj/item/projectile/eviscerate/bolt = new(caster.loc)
	bolt.damage = roll_damage(grade, caster)
	bolt.armor_penetration = 55 + 10 * (grade - min_rank)
	bolt.displacement = 5 + grade - min_rank
	bolt.life_span = reach
	bolt.set_light(2, 0.8, "#96eaff")
	return bolt

/obj/item/projectile/eviscerate
	name = "bolt of force"
	icon = 'icons/map_project/port/warp_cast.dmi'
	icon_state = "lance"
	spell_projectile = TRUE
	damage_type = DAMAGE_BRUTE
	damage_flags = DAMAGE_FLAG_BULLET
	var/displacement = 5

/obj/item/projectile/eviscerate/resolve_mob_hit(mob/living/target, zone, distance)
	if(target.deflect_psionic_attack(firer))
		return 100
	return ..()

/obj/item/projectile/eviscerate/on_hit(atom/target, blocked, def_zone)
	. = ..()
	var/mob/living/victim = target
	if(blocked >= 100 || !istype(victim) || victim.anchored || victim.buckled || !firer)
		return
	new /obj/temporary(get_turf(victim), 6, 'icons/map_project/port/warp_cast.dmi', "burst")
	var/direction = get_dir(starting, victim) || dir
	victim.throw_at(get_edge_target_turf(victim, direction), displacement, 3, firer, FALSE)

/singleton/psionic_power/focused/field/doom
	name = "Doom"
	bar_icon = "doom"
	faculty = PSI_TZEENTCH
	min_rank = PSI_RANK_ALPHA
	cost = 280
	recharge = 90 SECONDS
	windup = 3 SECONDS
	reach = 8
	impact_sound = 'sound/effects/psi/vanderlin/gravity.ogg'
	use_description = "Open a gravity well within eight tiles. Strength can resist the pull, especially near the edge. Anyone drawn to the centre is cast into space. The well reaches five tiles at Alpha and six at Alpha Plus. You are immune."

/singleton/psionic_power/focused/field/doom/radius(grade)
	return 5 + grade - min_rank

/singleton/psionic_power/focused/field/doom/proc/space_landing(origin_z)
	var/list/levels = list()
	for(var/key in map_sectors)
		var/obj/overmap/visitable/site = map_sectors[key]
		var/level = text2num(key)
		if(!level || !site || site.z != GLOB.using_map.overmap_z || isAdminLevel(level) || (level in GLOB.using_map.sealed_levels) || !HAS_FLAGS(site.sector_flags, OVERMAP_SECTOR_IN_SPACE))
			continue
		levels += level
	while(length(levels))
		var/level = length(levels) == 1 ? levels[1] : pick(levels)
		if(level == origin_z && length(levels) > 1)
			level = pick(levels - origin_z)
		levels -= level
		for(var/i = 1 to 40)
			var/turf/T = locate(rand(TRANSITIONEDGE + 2, world.maxx - TRANSITIONEDGE - 2), rand(TRANSITIONEDGE + 2, world.maxy - TRANSITIONEDGE - 2), level)
			if(T?.type == /turf/space && isspace(T.loc) && !T.below && !T.density && !length(T.contents))
				return T

/singleton/psionic_power/focused/field/doom/proc/resists(mob/living/victim, distance, dice = contest_roll())
	var/strength = victim.skillset ? attribute_roll_modifier(victim.get_attribute(SKILL_STRENGTH)) : 0
	return dice + strength + mob_size_difference(victim.mob_size, MOB_MEDIUM) >= 18 - 2 * distance

/singleton/psionic_power/focused/field/doom/release(mob/living/caster, atom/target, turf/mark, list/tiles, grade, area_radius)
	var/list/victims = list()
	var/singleton/teleport/tele = GET_SINGLETON(/singleton/teleport)
	new /obj/temporary(mark, (area_radius + 1) * 3, 'icons/map_project/port/warp_cast.dmi', "well")
	for(var/turf/T in tiles)
		for(var/mob/living/L in T)
			if(L == caster || L.stat == DEAD || L.anchored || L.buckled || (L.status_flags & GODMODE) || L.deflect_psionic_attack(caster))
				continue
			if(!resists(L, get_dist(T, mark)))
				victims += L
	for(var/i = 1 to area_radius)
		for(var/mob/living/L in victims.Copy())
			if(QDELETED(L) || !isturf(L.loc) || L.z != mark.z || L.anchored || L.buckled || get_dist(L, mark) > area_radius)
				victims -= L
				continue
			if(L.loc != mark)
				var/turf/next = get_step_towards(L, mark)
				if(!next || !psi_step_clear(L.loc, next) || warp_shield_at(next))
					continue
				step(L, get_dir(L, next))
			if(L.loc == mark)
				victims -= L
				if(!tele.can_transport(L))
					continue
				var/turf/space/arrival = space_landing(mark.z)
				if(!arrival)
					continue
				L.stop_pulling()
				L.release_puller()
				L.forceMove(arrival)
				L.space_return = arrival
				new /obj/temporary(arrival, 8, 'icons/map_project/port/warp_cast.dmi', "burst")
		if(!length(victims))
			break
		sleep(3)

/singleton/psionic_power/focused/time_stop
	name = "Time Stop"
	bar_icon = "time_stop"
	faculty = PSI_TZEENTCH
	min_rank = PSI_RANK_ALPHA_PLUS
	cost = 480
	recharge = 5 MINUTES
	reach = 0
	use_description = "Stop everyone within ten tiles for up to one minute, except yourself and other servants of Tzeentch. Victims can break free with exceptional Willpower or a roll of two tens every ten seconds."

/singleton/psionic_power/focused/time_stop/begin_cast(mob/living/user, mob/living/target, grade)
	var/obj/temporary/ring = new(user.loc, 12, 'icons/map_project/port/warp_cast.dmi', "clock")
	animate(ring, transform = matrix().Scale(21), alpha = 0, time = 12)
	for(var/mob/living/L in range(10, user))
		if(L != user)
			L.stop_warp_time(user)

/mob/var/warp_time_until

/mob/living/proc/stop_warp_time(mob/living/caster)
	if(src == caster || stat == DEAD || warp_time_until || (status_flags & GODMODE) || istype(mind?.chaos_oath, /datum/chaos_oath/tzeentch) || istype(src, /mob/living/simple_animal/hostile/daemon/warp_beak) || deflect_psionic_attack(caster))
		return
	warp_time_until = world.time + 1 MINUTE
	to_chat(src, SPAN_DANGER("Time stands still around you!"))
	check_warp_time(warp_time_until, TRUE)

/mob/living/proc/break_warp_time(dice = contest_roll())
	return dice == 20 || (skillset && dice + attribute_roll_modifier(get_attribute(SKILL_WILLPOWER)) >= 25)

/mob/living/proc/check_warp_time(deadline, initial_cast = FALSE)
	if(!deadline || deadline != warp_time_until)
		return
	if(stat == DEAD || world.time >= deadline || (!initial_cast && break_warp_time()))
		warp_time_until = null
		if(stat != DEAD)
			to_chat(src, SPAN_NOTICE("Time moves again."))
		return
	new /obj/temporary(get_turf(src), min(10 SECONDS, deadline - world.time), 'icons/map_project/port/warp_cast.dmi', "clock")
	addtimer(new Callback(src, PROC_REF(check_warp_time), deadline), min(10 SECONDS, deadline - world.time))
