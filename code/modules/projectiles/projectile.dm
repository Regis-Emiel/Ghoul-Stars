//Amount of time in deciseconds to wait before deleting all drawn segments of a projectile.
#define SEGMENT_DELETION_DELAY 5

/obj/item/projectile
	name = "projectile"
	icon = 'icons/obj/projectiles.dmi'
	icon_state = "bullet"
	density = TRUE
	unacidable = TRUE
	anchored = TRUE //There's a reason this is here, Mport. God fucking damn it -Agouri. Find&Fix by Pete. The reason this is here is to stop the curving of emitter shots.
	pass_flags = PASS_FLAG_TABLE
	mouse_opacity = 0
	armor_penetration = 15
	var/spell_projectile = FALSE
	var/large_spell = FALSE
	var/aegis_reflected = FALSE
	var/bumped = 0		//Prevents it from hitting more than one guy at once
	var/def_zone = ""	//Aiming at
	var/mob/firer = null//Who shot it
	var/silenced = FALSE	//Attack message
	var/yo = null
	var/xo = null
	var/current = null
	var/shot_from = "" // name of the object which shot us
	var/atom/original = null // the target clicked (not necessarily where the projectile is headed). Should probably be renamed to 'target' or something.
	var/turf/starting = null // the projectile's starting turf
	var/turf/previous_step
	var/is_fragment = FALSE
	var/list/permutated = list() // we've passed through these atoms, don't try to hit them again
	var/list/segments = list() //For hitscan projectiles with tracers.

	var/p_x = 16
	var/p_y = 16 // the pixel location of the tile that the player clicked. Default is the center

	var/hitchance_mod = 0
	var/gun_gunnery_skill
	var/gun_aim_zone
	var/aimed_at_eyes = FALSE
	var/dispersion = 0.0
	var/dual_wield_miss = 0
	var/distance_falloff = 2  //multiplier, higher value means accuracy drops faster with distance
	var/damage_falloff = FALSE
	var/list/damage_falloff_list
	var/long_range = FALSE
	var/distance_before_redirect = 0
	var/area_on_block = FALSE
	var/wall_damage_multiplier = 1

	var/damage = 10
	/// Knowledge trait path. Each round can carry only one ward.
	var/engraved_rune
	/// String (One of `DAMAGE_*`).
	var/damage_type = DAMAGE_BRUTE
	var/nodamage = FALSE //Determines if the projectile will skip any damage inflictions
	var/damage_flags = DAMAGE_FLAG_BULLET
	var/projectile_type = /obj/item/projectile
	var/penetrating = 0 //If greater than zero, the projectile will pass through dense objects as specified by on_penetrate()
	var/life_span = 50 //This will de-increment every process(). When 0, it will delete the projectile.

	//Effects
	var/stun = 0
	var/weaken = 0
	var/paralyze = 0
	var/irradiate = 0
	var/stutter = 0
	var/eyeblur = 0
	var/blur_effect = EFFECT_EYE_BLUR
	var/drowsy = 0
	var/agony = 0
	var/chemical_dc = 0
	var/embed = FALSE // whether or not the projectile can embed itself in the mob
	var/rupture_artery = 0.2 //How likely this projectile is to embed or rupture artery
	var/space_knockback = 0	//whether or not it will knock things back in space

	var/hitscan = FALSE		// whether the projectile should be hitscan
	var/step_delay = 0.7	// the delay between iterations if not a hitscan projectile

	// effect types to be used
	var/muzzle_type
	var/tracer_type
	var/impact_type

	var/fire_sound
	var/miss_sounds
	var/ricochet_sounds
	var/list/impact_sounds	//for different categories, IMPACT_MEAT etc
	var/shrapnel_type = /obj/item/material/shard/shrapnel/steel

	var/vacuum_traversal = 1 //Determines if the projectile can exist in vacuum, if false, the projectile will be deleted if it enters vacuum.

	var/datum/plot_vector/trajectory	// used to plot the path of the projectile
	var/datum/vector_loc/location		// current location of the projectile in pixel space
	var/matrix/effect_transform			// matrix to rotate and scale projectile effects - putting it here so it doesn't
										//  have to be recreated multiple times

/obj/item/projectile/Initialize()
	damtype = damage_type //TODO unify these vars properly
	if(!hitscan)
		animate_movement = SLIDE_STEPS
	else animate_movement = NO_STEPS
	. = ..()

/obj/item/projectile/proc/get_damage_against(mob/living/target)
	return engraved_rune == /singleton/trait/general/pentagrammatic_knowledge && target.is_pentagrammatic_target() ? damage * 1.5 : damage

/obj/item/projectile/proc/get_armor_penetration_against(mob/living/target)
	return engraved_rune == /singleton/trait/general/pentagrammatic_knowledge && target.is_pentagrammatic_target() ? armor_penetration * 1.15 : armor_penetration

/obj/item/projectile/damage_flags()
	. = damage_flags
	if(engraved_rune == /singleton/trait/general/hexagrammatic_knowledge)
		. |= DAMAGE_FLAG_BYPASS_PSI
	if(damage_type == DAMAGE_BURN && !(damage_flags & (DAMAGE_FLAG_LASER | DAMAGE_FLAG_EXPLODE)))
		. = (. & ~DAMAGE_FLAG_BULLET) | DAMAGE_FLAG_ENERGY

/obj/item/projectile/proc/on_blocked(atom/target, def_zone)
	penetrating = 0
	if(area_on_block)
		on_hit(target, 100, def_zone)

// The effects API uses percentages. Armour resolution uses a fraction.
/obj/item/projectile/proc/on_hit(atom/target, blocked = 0, def_zone = null)
	if(blocked >= 100)		return 0
	if(!isliving(target))	return 0
	if(isanimal(target))	return 0

	var/mob/living/L = target

	blocked = clamp(blocked, 0, 100)
	if(chemical_dc)
		if(!iscarbon(L))
			return TRUE
		var/mob/living/carbon/C = L
		if(C.immune_to_poison())
			return TRUE
		var/dose = blocked_mult(blocked)
		if(ishuman(C))
			var/mob/living/carbon/human/H = C
			dose /= 1 + 0.25 * H.oolitic_filtration()
		var/margin = C.security_impact(round(chemical_dc * dose, 1), chemical_dc * 2 * dose)
		if(agony && C.can_feel_pain())
			C.apply_damage(agony * dose * (margin > 0 ? 1 : 0.25), DAMAGE_PAIN, def_zone, used_weapon = src)
		if(margin > 0)
			C.apply_effects(0, 0, 0, min(3, stutter), eyeblur, min(drowsy, margin * 3), 0, blocked)
		return TRUE
	L.apply_effects(0, weaken, paralyze, stutter, eyeblur, drowsy, 0, blocked, blur_effect)
	var/through = blocked_mult(blocked)
	if(stun || agony)
		L.stun_effect_act(stun * through, max(0, agony * through), def_zone, src)
	if(irradiate)
		L.apply_damage(irradiate, DAMAGE_RADIATION, damage_flags = DAMAGE_FLAG_DISPERSED)

	return 1

//called when the projectile stops flying because it collided with something
/obj/item/projectile/proc/on_impact(atom/A)
	impact_effect()		// generate impact effect
	if (damage && damage_type == DAMAGE_BURN)
		var/turf/T = get_turf(A)
		if(T)
			T.hotspot_expose(700, 5)

	if(space_knockback && ismovable(A))
		var/atom/movable/AM = A
		if(!AM.anchored && !AM.has_gravity())
			if(ismob(AM))
				var/mob/M = AM
				if(M.check_space_footing())
					return
			var/old_dir = AM.dir
			step(AM,get_dir(firer,AM))
			AM.set_dir(old_dir)

//Checks if the projectile is eligible for embedding. Not that it necessarily will.
/obj/item/projectile/can_embed()
	//embed must be enabled and damage type must be brute
	if(!embed || damage_type != DAMAGE_BRUTE)
		return 0
	return 1

/obj/item/projectile/proc/get_structure_damage(atom/target)
	if (damage_type == DAMAGE_BRUTE || damage_type == DAMAGE_BURN)
		if(wall_damage_multiplier != 1 && istype(target, /turf/simulated/wall))
			return damage * wall_damage_multiplier
		return damage
	return 0

//return 1 if the projectile should be allowed to pass through after all, 0 if not.
/obj/item/projectile/proc/check_penetrate(atom/A)
	return 1

/obj/item/projectile/proc/check_fire(atom/target as mob, mob/living/user as mob)  //Checks if you can hit them or not.
	check_trajectory(target, user, pass_flags, item_flags, obj_flags)

//sets the click point of the projectile using mouse input params
/obj/item/projectile/proc/set_clickpoint(params)
	var/list/mouse_control = params2list(params)
	if(mouse_control["icon-x"])
		p_x = text2num(mouse_control["icon-x"])
	if(mouse_control["icon-y"])
		p_y = text2num(mouse_control["icon-y"])

	//randomize clickpoint a bit based on dispersion
	if(dispersion)
		var/radius = round((dispersion*0.443)*world.icon_size*0.8) //0.443 = sqrt(pi)/4 = 2a, where a is the side length of a square that shares the same area as a circle with diameter = dispersion
		p_x = clamp(p_x + rand(-radius, radius), 0, world.icon_size)
		p_y = clamp(p_y + rand(-radius, radius), 0, world.icon_size)

//called to launch a projectile
/obj/item/projectile/proc/launch(atom/target, target_zone, x_offset=0, y_offset=0, angle_offset=0)
	var/turf/curloc = get_turf(src)
	var/turf/targloc = get_turf(target)
	if (!istype(targloc) || !istype(curloc))
		return 1

	if(targloc == curloc) //Shooting something in the same turf
		if(spell_projectile && isliving(target))
			def_zone = target_zone
			if(reflect_from_aegis(target))
				return 0
			if(!istype(src, /obj/item/projectile/spell_projectile))
				attack_mob(target, 0)
		else
			target.bullet_act(src, target_zone)
		on_impact(target)
		qdel(src)
		return 0

	original = target
	def_zone = target_zone

	addtimer(new Callback(src, PROC_REF(finalize_launch), curloc, targloc, x_offset, y_offset, angle_offset),0)
	return 0

/obj/item/projectile/proc/launch_from_mob(atom/target, mob/user, target_zone, x_offset = 0, y_offset = 0, angle_offset = 0)
	if(user == target) //Shooting yourself
		user.bullet_act(src, target_zone)
		qdel(src)
		return 0

	firer = user

	return launch(target, target_zone, x_offset, y_offset, angle_offset)

/obj/item/projectile/proc/finalize_launch(turf/curloc, turf/targloc, x_offset, y_offset, angle_offset)
	setup_trajectory(curloc, targloc, x_offset, y_offset, angle_offset) //plot the initial trajectory
	Process()
	spawn(SEGMENT_DELETION_DELAY) //running this from a proc wasn't working.
		QDEL_NULL_LIST(segments)

//called to launch a projectile from a gun
/obj/item/projectile/proc/launch_from_gun(atom/target, mob/user, obj/item/gun/launcher, target_zone, x_offset=0, y_offset=0)
	if(user == target) //Shooting yourself
		user.bullet_act(src, target_zone)
		qdel(src)
		return 0

	dropInto(user.loc) //move the projectile out into the world

	firer = user
	shot_from = launcher.name
	silenced = launcher.silenced
	gun_gunnery_skill = user.gun_attack_skill()
	aimed_at_eyes = target_zone == BP_EYES
	gun_aim_zone = check_zone(target_zone)

	return launch(target, target_zone, x_offset, y_offset)

//Used to change the direction of the projectile in flight.
/obj/item/projectile/proc/redirect(new_x, new_y, atom/starting_loc, mob/new_firer=null)
	var/turf/new_target = locate(clamp(new_x, 1, world.maxx), clamp(new_y, 1, world.maxy), src.z)
	if(!starting_loc || !new_target)
		return FALSE
	if(new_target == starting_loc)
		new_target = starting
		if(!new_target || new_target == starting_loc)
			return FALSE
	if(starting)
		distance_before_redirect += get_dist(starting, starting_loc)
	original = new_target
	if(new_firer)
		firer = new_firer
	setup_trajectory(starting_loc, new_target)
	return TRUE

// Roll silhouette accuracy separately from the location of a successful gunshot.
/obj/item/projectile/proc/get_aimed_gun_hit_zone(mob/living/carbon/human/target, distance, miss_modifier)
	var/chest_difficulty = base_miss_chance[BP_CHEST]
	var/aim_difficulty = base_miss_chance[gun_aim_zone] || chest_difficulty
	var/aim_penalty = max(0, aim_difficulty - chest_difficulty) * 0.2
	if(prob(clamp(chest_difficulty + miss_modifier + aim_penalty, 0, 100)))
		return null

	// Pellets retain the individual aim zones assigned by their spread roll.
	var/zone = istype(src, /obj/item/projectile/bullet/pellet) ? check_zone(def_zone) : gun_aim_zone
	var/zone_difficulty = base_miss_chance[zone] || chest_difficulty
	var/skill_bonus = (gun_gunnery_skill - SKILL_TRAINED) * 7
	var/range_penalty = max(0, distance - 1) * 6
	var/placement_chance = clamp(88 - zone_difficulty + skill_bonus - range_penalty, 5, 95)
	if(target.has_organ(zone) && prob(placement_chance))
		return zone

	var/alternate_zone = ran_zone(zone, 0)
	if(target.has_organ(alternate_zone))
		return alternate_zone
	return zone == BP_CHEST ? BP_GROIN : BP_CHEST

/obj/item/projectile/proc/profile_multiplier(distance)
	. = 1
	if(long_range || !damage_falloff || !length(damage_falloff_list))
		return
	for(var/list/entry as anything in damage_falloff_list)
		if(entry[1] > distance)
			break
		. = entry[2]

/obj/item/projectile/proc/range_multiplier(distance, profile = profile_multiplier(distance))
	if(long_range)
		return distance >= 24 ? 0.80 : distance >= 16 ? 0.85 : distance >= 8 ? 0.90 : distance >= 4 ? 0.92 : 1
	if(!damage_falloff && !shot_from)
		return 1
	var/multiplier = distance >= 20 ? 0.60 : distance >= 13 ? 0.70 : distance >= 8 ? 0.82 : distance >= 4 ? 0.92 : 1
	return min(multiplier, profile)

// Only penetration losses carry over to the next target.
/obj/item/projectile/proc/resolve_mob_hit(mob/living/target_mob, zone, distance)
	distance += distance_before_redirect
	var/profile = profile_multiplier(distance)
	var/multiplier = range_multiplier(distance, profile)
	if(multiplier == 1)
		return target_mob.bullet_act(src, zone)
	var/base_damage = damage
	var/base_penetration = armor_penetration
	var/base_agony = agony
	damage *= multiplier
	agony *= multiplier
	// Only a weapon's own range table reduces penetration.
	armor_penetration *= profile
	. = target_mob.bullet_act(src, zone)
	damage = base_damage
	armor_penetration = base_penetration
	agony = base_agony

/obj/item/projectile/proc/movement_miss_modifier(mob/living/target, ranged_attack)
	if(isnull(target.last_successful_step))
		return -5
	var/mob/living/carbon/human/H = target
	if(ranged_attack && target.voluntary_step && istype(H) && H.deflect_shots)
		return -5
	var/recent = max(-5, 5 - (world.time - target.last_successful_step))
	if(recent <= 0 || !target.last_move)
		return recent

	// Compare travel along the current shot with travel across it, including after redirects.
	var/dx = trajectory?.offset_x
	var/dy = trajectory?.offset_y
	if(!dx && !dy)
		if(!starting)
			return recent
		dx = target.x - starting.x
		dy = target.y - starting.y
	var/mx = !!(target.last_move & EAST) - !!(target.last_move & WEST)
	var/my = !!(target.last_move & NORTH) - !!(target.last_move & SOUTH)
	var/along = dx * mx + dy * my
	if(abs(along) >= abs(dx * my - dy * mx))
		return along > 0 ? recent * 0.25 : recent * 0.5
	if(ranged_attack && target.voluntary_step && istype(H))
		return max(0, recent * (1 + H.get_projectile_evasion()))
	return recent

/obj/item/projectile/proc/spell_dodge_chance(mob/living/carbon/human/H)
	if(!spell_projectile || large_spell || !istype(H) || H.deflect_shots || H.lying || H.incapacitated(INCAPACITATION_ALL) || H.controlled_by_grab())
		return 0
	var/skill = H.skillset ? H.get_scaled_skill(SKILL_DEXTERITY) : SKILL_TRAINED
	var/chance = min(skill, SKILL_TRAINED) * 2 + 5 * H.get_projectile_evasion()
	if(H.voluntary_step)
		chance += max(0, movement_miss_modifier(H, FALSE))
	return clamp(round(chance), 1, 20)

/obj/item/projectile/proc/dual_wield_penalty(distance)
	if(distance > 7)
		return 95
	return dual_wield_miss + max(0, distance - 2) * 5

/obj/item/projectile/proc/projectile_hit_zone(mob/living/target_mob, distance, special_miss_modifier)
	if(dual_wield_miss && prob(dual_wield_penalty(distance + distance_before_redirect)))
		return null
	if(spell_projectile)
		return prob(spell_dodge_chance(target_mob)) ? null : (def_zone || BP_CHEST)
	var/miss_modifier = max(distance_falloff*(distance)*(distance) - hitchance_mod + special_miss_modifier, -30)
	var/ranged_attack = distance > 1 || original != target_mob
	miss_modifier += movement_miss_modifier(target_mob, ranged_attack)
	var/turf/simulated/floor/ground = target_mob.loc
	if(starting && istype(ground))
		var/cover = ground.field_cover(previous_step || get_step_towards(ground, starting), get_dist(starting, ground))
		if(is_fragment)
			// Roll separately so cover can't push a fragment's miss chance to 100%.
			if(cover && prob(cover))
				return 0
		else
			miss_modifier += cover
	if(ranged_attack && !isnull(gun_gunnery_skill) && target_mob == original && ishuman(target_mob))
		return get_aimed_gun_hit_zone(target_mob, distance, miss_modifier)
	return get_zone_with_miss_chance(def_zone, target_mob, miss_modifier, ranged_attack = ranged_attack)

// Returns 1 on a hit and 0 if the projectile should keep flying.
/obj/item/projectile/proc/attack_mob(mob/living/target_mob, distance, special_miss_modifier=0)
	if(!istype(target_mob))
		return

	var/hit_zone = projectile_hit_zone(target_mob, distance, special_miss_modifier)
	var/result = PROJECTILE_FORCE_MISS
	if(hit_zone)
		def_zone = hit_zone //set def_zone, so if the projectile ends up hitting someone else later (to be implemented), it is more likely to hit the same part
		if(!target_mob.aura_check(AURA_TYPE_BULLET, src, def_zone))
			if(!QDELETED(src))
				on_blocked(target_mob, def_zone)
			return 1
		result = resolve_mob_hit(target_mob, def_zone, starting ? get_dist(starting, target_mob) : distance)

	if(result == PROJECTILE_FORCE_MISS)
		if(!silenced)
			target_mob.visible_message(SPAN_NOTICE("\The [src] misses [target_mob] narrowly!"))
			if(LAZYLEN(miss_sounds))
				playsound(target_mob.loc, pick(miss_sounds), 60, 1)
		return 0

	//hit messages
	if(silenced)
		to_chat(target_mob, SPAN_DANGER("You've been hit in the [parse_zone(def_zone)] by \the [src]!"))
	else
		target_mob.visible_message(SPAN_DANGER("\The [target_mob] is hit by \the [src] in the [parse_zone(def_zone)]!"))//X has fired Y is now given by the guns so you cant tell who shot you if you could not see the shooter

	//admin logs
	if(!no_attack_log)
		if(istype(firer, /mob))

			var/attacker_message = "shot with \a [src.type]"
			var/victim_message = "shot with \a [src.type]"
			var/admin_message = "shot (\a [src.type])"

			admin_attack_log(firer, target_mob, attacker_message, victim_message, admin_message)
		else
			admin_victim_log(target_mob, "was shot by an <b>UNKNOWN SUBJECT (No longer exists)</b> using \a [src]")

	//sometimes bullet_act() will want the projectile to continue flying
	if (result == PROJECTILE_CONTINUE)
		return 0

	return 1


/obj/item/projectile/proc/reflect_from_aegis(mob/living/carbon/human/ward)
	if(!spell_projectile || !istype(ward) || ward == firer || !ward.has_warding_aegis())
		return FALSE
	var/turf/site = get_turf(ward)
	if(site && site == get_turf(firer) && (!starting || starting == site))
		qdel(src)
		return TRUE
	if(!site || !starting || starting == site || starting.z != site.z)
		return FALSE
	// Two wards extinguish the spell instead of bouncing it forever.
	if(aegis_reflected)
		qdel(src)
		return TRUE
	var/distance = get_dist(site, starting)
	if(!redirect(starting.x, starting.y, site, ward))
		return FALSE
	ward.flash_warding_aegis()
	aegis_reflected = TRUE
	life_span = max(life_span, distance + 1)
	permutated.Cut()
	bumped = FALSE
	forceMove(site)
	return TRUE

/obj/item/projectile/Bump(atom/atom, forced)
	if (atom == src)
		return FALSE
	if (atom == firer)
		forceMove(atom.loc)
		return FALSE
	if (bumped && !forced || (atom in permutated))
		return FALSE
	if(spell_projectile && reflect_from_aegis(atom))
		return QDELETED(src)
	bumped = TRUE
	var/passthrough
	var/distance = get_dist(starting, loc)
	if (ismob(atom))
		passthrough = TRUE
		if (istype(atom, /mob/living))
			var/mob/living/defender = atom
			if(!forced && (istype(defender.l_hand, /obj/item/grab) || istype(defender.r_hand, /obj/item/grab)))
				var/obj/item/grab/grab = defender.shield_grab()
				var/reverse = GLOB.reverse_dir[atom.dir & 0xF]
				if(grab && grab.affecting != defender && !(grab.affecting in permutated) && (dir == reverse || dir == GLOB.cw_dir_8[reverse] || dir == GLOB.ccw_dir_8[reverse]))
					grab.affecting.visible_message(SPAN_DANGER("\The [atom] uses \the [grab.affecting] as a shield!"))
					if(Bump(grab.affecting, TRUE))
						return TRUE
			passthrough = !attack_mob(atom, distance)
	else
		passthrough = atom.bullet_act(src, def_zone) == PROJECTILE_CONTINUE
		if(isturf(atom) && !QDELETED(src))
			hit_turf_contents(atom, distance)
	if(!passthrough && penetrating > 0 && check_penetrate(atom))
		passthrough = TRUE
		--penetrating
	if(passthrough)
		var/turf/destination = get_turf(atom)
		if(destination && destination != loc && (isturf(atom) || !destination.density))
			forceMove(destination)
		permutated |= atom
		bumped = FALSE
		return FALSE
	on_impact(atom)
	set_density(FALSE)
	set_invisibility(INVISIBILITY_ABSTRACT)
	qdel(src)
	return TRUE


// A direct hit on a turf can clip one occupant. Blasts handle their own spread.
/obj/item/projectile/proc/hit_turf_contents(turf/site, distance)
	var/list/candidates
	for(var/atom/movable/A in site)
		if(A == src || A == firer || (A in permutated) || QDELETED(A))
			continue
		if(!isliving(A) && !(isobj(A) && A.density && A.get_max_health()))
			continue
		if(A == original)
			candidates = list(A)
			break
		LAZYADD(candidates, A)
	if(!length(candidates))
		return
	var/atom/movable/target = pick(candidates)
	permutated |= target
	if(isliving(target))
		attack_mob(target, distance)
	else
		target.bullet_act(src, def_zone)


/obj/item/projectile/ex_act()
	return //explosions probably shouldn't delete projectiles

/obj/item/projectile/CanPass(atom/movable/mover, turf/target, height=0, air_group=0)
	return 1

/obj/item/projectile/Process()
	var/first_step = 1

	spawn while(src && src.loc)
		if(life_span-- < 1)
			on_impact(src.loc) //for any final impact behaviours
			qdel(src)
			return
		if((!( current ) || loc == current))
			current = locate(min(max(x + xo, 1), world.maxx), min(max(y + yo, 1), world.maxy), z)
		if((x == 1 || x == world.maxx || y == 1 || y == world.maxy))
			qdel(src)
			return

		trajectory.increment()	// increment the current location
		location = trajectory.return_location(location)		// update the locally stored location data

		if(!location)
			qdel(src)	// if it's left the world... kill it
			return

		if (is_below_sound_pressure(get_turf(src)) && !vacuum_traversal) //Deletes projectiles that aren't supposed to bein vacuum if they leave pressurised areas
			qdel(src)
			return

		before_move()
		previous_step = loc
		Move(location.return_turf())

		if(!bumped && !isturf(original))
			if(loc == get_turf(original))
				if(!(original in permutated))
					if(Bump(original))
						return

		if(first_step)
			muzzle_effect()
			first_step = 0
		else if(!bumped && life_span > 0)
			tracer_effect()
		if(!hitscan)
			sleep(step_delay)	//add delay between movement iterations if it's not a hitscan weapon

/obj/item/projectile/proc/before_move()
	return 0

/obj/item/projectile/proc/setup_trajectory(turf/startloc, turf/targloc, x_offset = 0, y_offset = 0, angle_offset = 0)
	// setup projectile state
	starting = startloc
	previous_step = null
	current = startloc
	if(x_offset || y_offset)
		var/turf/offset_target = locate(targloc.x + x_offset, targloc.y + y_offset, targloc.z)
		if(offset_target && offset_target != startloc)
			targloc = offset_target
	yo = targloc.y - startloc.y
	xo = targloc.x - startloc.x

	if(dispersion)
		var/radius = round(dispersion*9, 1)
		angle_offset += rand(-radius, radius)

	// plot the initial trajectory
	trajectory = new
	trajectory.setup(starting, targloc, pixel_x, pixel_y, angle_offset)
	effect_transform = matrix().Update(
		scale_x = round(trajectory.return_hypotenuse() + 0.005, 0.001),
		rotation = round(-trajectory.angle, 0.1)
	)
	SetTransform(rotation = -(trajectory.angle + 90))

/obj/item/projectile/proc/muzzle_effect()
	if(silenced)
		return

	if(ispath(muzzle_type))
		var/obj/projectile/M = new muzzle_type(get_turf(src))

		if(istype(M))
			M.SetTransform(others = effect_transform)
			M.pixel_x = round(location.pixel_x, 1)
			M.pixel_y = round(location.pixel_y, 1)
			if(!hitscan) //Bullets don't hit their target instantly, so we can't link the deletion of the muzzle flash to the bullet's Destroy()
				QDEL_IN(M,1)
			else
				segments += M

/obj/item/projectile/proc/tracer_effect()
	if(ispath(tracer_type))
		var/obj/projectile/P = new tracer_type(location.loc)

		if(istype(P))
			P.SetTransform(others = effect_transform)
			P.pixel_x = round(location.pixel_x, 1)
			P.pixel_y = round(location.pixel_y, 1)
			if(hitscan)
				segments += P

/obj/item/projectile/proc/impact_effect()
	if(ispath(impact_type))
		var/obj/projectile/P = new impact_type(location ? location.loc : get_turf(src))

		if(istype(P) && location)
			P.SetTransform(others = effect_transform)
			P.pixel_x = round(location.pixel_x, 1)
			P.pixel_y = round(location.pixel_y, 1)
			segments += P

//"Tracing" projectile
/obj/item/projectile/test //Used to see if you can hit them.
	invisibility = INVISIBILITY_ABSTRACT //Nope!  Can't see me!
	yo = null
	xo = null
	var/result = 0 //To pass the message back to the gun.
	var/atom/hit_thing

/obj/item/projectile/test/Bump(atom/A as mob|obj|turf|area, forced=0)
	if(A == firer)
		forceMove(A.loc)
		return //cannot shoot yourself
	if(istype(A, /obj/item/projectile))
		return
	if(istype(A, /mob/living))
		result = 2 //We hit someone, return 1!
		hit_thing = A
		return
	result = 1
	return

/obj/item/projectile/test/launch(atom/target)
	var/turf/curloc = get_turf(src)
	var/turf/targloc = get_turf(target)
	if(!curloc || !targloc)
		return 0

	original = target

	//plot the initial trajectory
	setup_trajectory(curloc, targloc)
	return Process(targloc)

/obj/item/projectile/test/Process(turf/targloc)
	while(src) //Loop on through!
		if(result > 1)
			return hit_thing
		else if (result)
			return (result - 1)
		if((!( targloc ) || loc == targloc))
			targloc = locate(min(max(x + xo, 1), world.maxx), min(max(y + yo, 1), world.maxy), z) //Finding the target turf at map edge

		trajectory.increment()	// increment the current location
		location = trajectory.return_location(location)		// update the locally stored location data
		if (!location)
			return 0

		Move(location.return_turf())

		var/mob/living/M = locate() in get_turf(src)
		if(istype(M)) //If there is someting living...
			return 1 //Return 1
		else
			M = locate() in get_step(src,targloc)
			if(istype(M))
				return 1

//Helper proc to check if you can hit them or not.
/proc/check_trajectory(atom/target as mob|obj, atom/firer as mob|obj, pass_flags=PASS_FLAG_TABLE|PASS_FLAG_GLASS|PASS_FLAG_GRILLE, item_flags = null, obj_flags = null)
	if(!istype(target) || !istype(firer))
		return null

	var/obj/item/projectile/test/trace = new /obj/item/projectile/test(get_turf(firer)) //Making the test....

	//Set the flags and pass flags to that of the real projectile...
	if(!isnull(item_flags))
		trace.item_flags = item_flags
	if(!isnull(obj_flags))
		trace.obj_flags = obj_flags
	trace.pass_flags = pass_flags

	var/output = trace.launch(target) //Test it!
	var/hit_thing = trace.hit_thing
	qdel(trace) //No need for it anymore
	return output ? hit_thing : null //Send it back to the gun!

/obj/item/projectile/after_wounding(obj/item/organ/external/organ, datum/wound/wound)
	//Check if we even broke skin in first place
	if (!wound || !(wound.damage_type == INJURY_TYPE_CUT || wound.damage_type == INJURY_TYPE_PIERCE))
		return
	//Check if we can do nasty stuff inside
	if(!can_embed() || (organ.species.species_flags & SPECIES_FLAG_NO_EMBED) || organ.owner?.get_iron_flesh())
		return
	//Embed or sever artery
	var/damage_prob = 0.5 * wound.damage * rupture_artery
	if(prob(damage_prob))
		var/obj/item/shrapnel = get_shrapnel()
		if(shrapnel)
			shrapnel.forceMove(organ)
			organ.embed(shrapnel)
	else if(prob(2 * damage_prob))
		organ.sever_artery()

	organ.owner.projectile_hit_bloody(src, wound.damage*5, null, organ)

/obj/item/projectile/proc/get_shrapnel()
	if(shrapnel_type)
		var/obj/item/SP = new shrapnel_type()
		SP.SetName((name != "shrapnel")? "[name] shrapnel" : "shrapnel")
		SP.desc += " It looks like it was fired from [shot_from]."
		return SP

/obj/item/projectile/Process_Spacemove()
	return TRUE	//Bullets don't drift in space
