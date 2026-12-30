/* Two-handed War Gear
 * Contains:
 * 		Twohanded
 *		Fireaxe
 *		Double-Bladed Energy Swords
 */

/*##################################################################
##################### TWO HANDED WEAPONS BE HERE~ -Agouri :3 ########
####################################################################*/

//Rewrote TwoHanded weapons stuff and put it all here. Just copypasta fireaxe to make new ones ~Carn
//This rewrite means we don't have two variables for EVERY item which are used only by a few weapons.
//It also tidies stuff up elsewhere.

/*
 * Twohanded
 */
/obj/item/material/twohanded
	quality_profile = QUALITY_MELEE
	default_quality = QUALITY_AVERAGE
	w_class = ITEM_SIZE_HUGE
	slot_flags = SLOT_BACK
	var/wielded = 0
	var/force_wielded = 0
	var/force_unwielded
	var/wieldsound = null
	var/unwieldsound = null
	var/unwielded_force_divisor = 0.25
	var/wielded_parry_bonus = 20

/obj/item/material/twohanded/update_twohanding()
	var/mob/living/M = loc
	if(istype(M) && M.can_wield_item(src) && is_held_twohanded(M))
		wielded = 1
		force = force_wielded
	else
		wielded = 0
		force = force_unwielded
	update_icon()
	..()

/obj/item/material/twohanded/update_force()
	..()
	force_unwielded = round(force*unwielded_force_divisor)
	force_wielded = force
	force = force_unwielded


/obj/item/material/twohanded/New()
	..()
	update_icon()

/obj/item/material/twohanded/get_parry_chance(mob/user, mob/attacker)
	if(!user || user.a_intent == I_HELP)
		return 0
	. = ..()
	if(wielded)
		. = clamp(. + wielded_parry_bonus, 0, 75)

// Staff sprites adapted from Monkestation/Vanderlin, polearms.dmi (7d82473).
/obj/item/material/twohanded/ritual_staff
	name = "wooden staff"
	default_quality = QUALITY_AVERAGE
	desc = "A knotted wooden staff."
	var/list/staff_modifiers = list("mental_resistance" = 10)
	var/staff_hint = "While held, it adds 10 percentage points to mental resistance."
	icon = 'icons/map_project/port/vanderlin_staves.dmi'
	icon_state = "woodstaff"
	item_icons = list(
		slot_l_hand_str = 'icons/map_project/port/vanderlin_staves.dmi',
		slot_r_hand_str = 'icons/map_project/port/vanderlin_staves.dmi',
		slot_back_str = 'icons/map_project/port/vanderlin_staves.dmi'
	)
	default_material = MATERIAL_WOOD
	applies_material_colour = FALSE
	applies_material_name = FALSE
	hitsound = 'sound/weapons/genhit1.ogg'
	base_parry_chance = 20
	wielded_parry_bonus = 5
	armor_penetration = 1
	force_unwielded = 7
	force_wielded = 13

/obj/item/material/twohanded/ritual_staff/Initialize()
	. = ..()
	item_state_slots[slot_l_hand_str] = "[icon_state]_l"
	item_state_slots[slot_r_hand_str] = "[icon_state]_r"
	item_state_slots[slot_back_str] = icon_state

/obj/item/material/twohanded/ritual_staff/examine(mob/user)
	. = ..()
	if(.)
		to_chat(user, SPAN_NOTICE("[staff_hint] If you hold two staves, only the one in your active hand takes effect."))

/obj/item/material/twohanded/ritual_staff/on_active_hand(mob/living/carbon/human/user)
	..()
	if(istype(user) && istype(user.get_inactive_hand(), /obj/item/material/twohanded/ritual_staff))
		user.refresh_ritual_staff()

/mob/living/carbon/human/proc/refresh_ritual_staff()
	var/obj/item/material/twohanded/ritual_staff/staff = get_active_hand()
	if(!istype(staff))
		staff = get_inactive_hand()
	set_physiology_modifiers("ritual_staff", istype(staff) ? staff.staff_modifiers : null)
	update_power_capacity(psi?.rating)

/obj/item/material/twohanded/ritual_staff/update_force()
	..()
	force_unwielded = initial(force_unwielded)
	force_wielded = initial(force_wielded)
	force = wielded ? force_wielded : force_unwielded
	armor_penetration = initial(armor_penetration)

/obj/item/material/twohanded/ritual_staff/crescent
	name = "crescent staff"
	default_quality = QUALITY_AVERAGE
	desc = "A staff with a gilt crescent at its head."
	default_material = MATERIAL_STEEL
	icon_state = "naledistaff"
	staff_modifiers = list("rite_success" = 7, "daemon_melee" = 1.05, "beam_ward" = 0.95)
	staff_hint = "Its blows burn and can drive a target back one tile. While held, it reduces laser and energy damage by 5%, adds 7 percentage points to rite success and increases melee damage against daemons by 5%."
	armor_penetration = 3
	force_unwielded = 10
	force_wielded = 18

/obj/item/material/twohanded/ritual_staff/crescent/proc/repel(mob/living/user, mob/living/target)
	if(QDELETED(target) || target.stat == DEAD || target.anchored || target.buckled || (target.status_flags & GODMODE))
		return
	if(!isturf(target.loc) || !isturf(user.loc) || user.z != target.z || get_dist(user, target) != 1)
		return
	var/direction = get_dir(user, target)
	var/turf/destination = get_step(target, direction)
	if(!psi_step_clear(target.loc, destination) || is_blocked_turf(destination) || (locate(/mob/living) in destination))
		return
	if(!target.resist_psi_effect(PSI_RANK_IOTA, physical = TRUE))
		step(target, direction)

/obj/item/material/twohanded/ritual_staff/lunar
	name = "lunar staff"
	default_quality = QUALITY_AVERAGE
	desc = "A black staff capped with silver."
	icon_state = "lunar_staff"
	staff_modifiers = list("warp_control" = 5, "unfettered_perils" = 0.85)
	staff_hint = "While held, it reduces Perils from Unfettered casting by 15% and the chance of a casting mishap by 5 percentage points."
	armor_penetration = 2
	force_unwielded = 9
	force_wielded = 16

/obj/item/material/twohanded/ritual_staff/seer
	name = "sorcerer's force staff"
	default_quality = QUALITY_AVERAGE
	desc = "A green stone sits in a brass cage at the head of the staff."
	icon_state = "seerstaff"
	staff_modifiers = list("warp_capacity" = 10, "psyker_recovery" = 1.1)
	staff_hint = "While held by a psyker, it grants 10 maximum Power and 10% faster Power recovery."
	default_material = MATERIAL_STEEL
	knowledge_favour = 20
	base_parry_chance = 30
	wielded_parry_bonus = 0
	armor_penetration = 5
	force_unwielded = 14
	force_wielded = 22

/obj/item/material/twohanded/ritual_staff/seer/examine(mob/user)
	. = ..()
	if(istype(user.mind?.chaos_oath, /datum/chaos_oath/tzeentch))
		to_chat(user, SPAN_NOTICE("The staff strengthens a psyker's hold on the Warp. Offering it in Sacrifice Knowledge would earn considerable favour."))

/*
 * Fireaxe
 */
/obj/item/material/twohanded/fireaxe  // DEM AXES MAN, marker -Agouri
	swing_sound = "bladed_med_swing"
	icon = 'icons/obj/weapons/melee_physical.dmi'
	icon_state = "fireaxe0"
	name = "fire axe"
	default_quality = QUALITY_AVERAGE
	desc = "Truly, the weapon of a madman. Who would think to fight fire with an axe?"

	max_force = 85	//for wielded
	force_multiplier = 0.38
	unwielded_force_divisor = 0.32
	attack_cooldown_modifier = 1
	sharp = TRUE
	edge = TRUE
	attack_verb = list("attacked", "chopped", "cleaved", "torn", "cut")
	applies_material_colour = 0
	worth_multiplier = 31
	base_parry_chance = 15

/obj/item/material/twohanded/fireaxe/use_before(atom/A, mob/living/user, click_parameters)
	if(!wielded || user.a_intent == I_HELP || !isobj(A))
		return FALSE

	if(istype(A,/obj/structure/window))
		var/obj/structure/window/W = A
		W.shatter()
		return TRUE

	if(istype(A,/obj/structure/grille))
		qdel(A)
		return TRUE

	if(istype(A,/obj/vine))
		var/obj/vine/P = A
		P.kill_health()
		return TRUE

/obj/item/material/twohanded/fireaxe/IsHatchet()
	return TRUE

//spears, bay edition
/obj/item/material/twohanded/spear
	swing_sound = "bladed_med_swing"
	icon = 'icons/obj/weapons/melee_physical.dmi'
	icon_state = "spearglass0"
	name = "spear"
	default_quality = QUALITY_AVERAGE
	desc = "A haphazardly-constructed yet still deadly weapon of ancient design."
	max_force = 50	//for wielded
	applies_material_colour = 0
	force_multiplier = 0.43
	unwielded_force_divisor = 0.30
	thrown_force_multiplier = 1.8
	throw_speed = 6
	sharp = TRUE
	hitsound = 'sound/weapons/bladeslice.ogg'
	attack_verb = list("attacked", "poked", "jabbed", "torn", "gored")
	default_material = MATERIAL_GLASS
	does_spin = FALSE
	worth_multiplier = 7
	base_parry_chance = 20

/obj/item/material/twohanded/spear/shatter(consumed)
	if(!consumed)
		new /obj/item/stack/material/rods(get_turf(src), 1)
		new /obj/item/stack/cable_coil(get_turf(src), 3)
	..()

/obj/item/material/twohanded/baseballbat
	name = "bat"
	default_quality = QUALITY_AVERAGE
	desc = "HOME RUN!"
	icon = 'icons/obj/weapons/melee_physical.dmi'
	icon_state = "metalbat0"
	item_state = "metalbat"
	w_class = ITEM_SIZE_LARGE
	throwforce = 7
	attack_verb = list("smashed", "beaten", "slammed", "smacked", "struck", "battered", "bonked")
	hitsound = 'sound/weapons/genhit3.ogg'
	default_material = MATERIAL_MAPLE
	max_force = 55	//for wielded
	force_multiplier = 1.1           // 22 when wielded with weight 20 (steel)
	unwielded_force_divisor = 0.7 // 15 when unwielded based on above.
	attack_cooldown_modifier = 1
	melee_accuracy_bonus = -10
	base_parry_chance = 20

/obj/item/material/twohanded/baseballbat/proc/deflect(mob/user, atom/target, atom/movable/item, range, speed)
	item.throw_at(target, range, speed, user, TRUE)

/obj/item/material/twohanded/baseballbat/handle_shield(mob/user, damage, atom/damage_source, mob/attacker, def_zone, attack_text)
	var/atom/movable/AM = damage_source
	var/datum/thrownthing/TT = SSthrowing.processing[damage_source]

	if(istype(AM) && TT && (!attacker || (attacker && get_dist(user, attacker) > 1)) && !user.incapacitated() && is_held_twohanded(user))

		var/bad_arc = reverse_direction(user.dir) //arc of directions from which we cannot block
		if(check_shield_arc(user, bad_arc, damage_source, attacker))
			if(!user.skill_fail_prob(SKILL_VIGOR, 50, SKILL_EXPERIENCED))
				. = TRUE
				//You hit it!
				playsound(src, pick('sound/items/baseball/baseball_hit_01.wav', 'sound/items/baseball/baseball_hit_02.wav'), 75, 1)
				var/home_run = prob(25)
				if(home_run)
					playsound(src, 'sound/items/baseball/play_ball.wav', 75)
					visible_message(SPAN_NOTICE("\The [user] strikes the incoming [AM] with full force! It's a home run!"))
				else
					visible_message(SPAN_NOTICE("\The [user] hits the incoming [AM], sending it flying back!"))

				user.do_windup_animation(attacker, attack_cooldown)

				addtimer(new Callback(src, PROC_REF(deflect), user, attacker, AM, home_run ? TT.maxrange * 2 : TT.maxrange, home_run ? TT.speed * 2 : TT.speed), 0)

			else
				playsound(src, 'sound/items/baseball/swing_woosh.wav', 75, 1)
				visible_message(SPAN_NOTICE("\The [user] tries to hit the icoming [AM] but misses!"))
				user.do_windup_animation(attacker, attack_cooldown)
				return FALSE //Strike!
		else
			return FALSE

	else
		return ..()

/obj/item/material/twohanded/baseballbat/use_before(obj/O, mob/living/user, click_parameters)
	if(!istype(O))
		return FALSE

	if(is_held_twohanded(user) && !O.anchored && isturf(O.loc) && O.w_class <= ITEM_SIZE_SMALL)
		if(!user.skill_fail_prob(SKILL_VIGOR, 20, SKILL_EXPERIENCED))
			var/skill = 0.25 + (user.get_scaled_skill(SKILL_STRENGTH) - SKILL_MIN)/(SKILL_MAX - SKILL_MIN)
			var/dist = O.throw_range * skill
			O.throw_at(get_ranged_target_turf(user, user.dir, dist), dist, O.throw_speed * skill, user, TRUE)
			visible_message(SPAN_NOTICE("\The [user] hits \the [O], sending it flying!"))
			playsound(src, pick('sound/items/baseball/baseball_hit_01.wav', 'sound/items/baseball/baseball_hit_02.wav'), 75, 1)
		else
			playsound(src, 'sound/items/baseball/swing_woosh.wav', 75, 1)
			visible_message(SPAN_NOTICE("\The [user] tries to bat \the [O] but misses!"))
		user.do_attack_animation(O)
		return TRUE

//Predefined materials go here.
/obj/item/material/twohanded/baseballbat/metal/New(newloc)
	..(newloc,MATERIAL_ALUMINIUM)

/obj/item/material/twohanded/baseballbat/uranium/New(newloc)
	..(newloc,MATERIAL_URANIUM)

/obj/item/material/twohanded/baseballbat/gold/New(newloc)
	..(newloc,MATERIAL_GOLD)

/obj/item/material/twohanded/baseballbat/platinum/New(newloc)
	..(newloc,MATERIAL_PLATINUM)

/obj/item/material/twohanded/baseballbat/diamond/New(newloc)
	..(newloc,MATERIAL_DIAMOND)
