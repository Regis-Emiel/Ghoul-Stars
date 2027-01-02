/singleton/psionic_power/focused/enhanced_vision
	name = "Enhanced Vision"
	bar_icon = "enhanced_vision"
	faculty = PSI_BIOMANCY
	min_rank = PSI_RANK_THETA
	cost = 18
	recharge = 20 SECONDS
	reach = 0
	use_description = "See further in the dark. At Gamma you can see heat through walls."

/singleton/psionic_power/focused/enhanced_vision/mind_sight
	name = "Mind Sight"
	bar_icon = "mind_sight"
	faculty = PSI_TELEPATHY
	min_rank = PSI_RANK_ZETA
	cost = 35
	use_description = "Sense figures through walls as with thermal vision."

/singleton/psionic_power/focused/enhanced_vision/apply_effect(mob/living/caster, mob/living/carbon/human/target, grade)
	var/thermal = faculty == PSI_TELEPATHY || grade >= PSI_RANK_GAMMA
	sustain_buff(caster, target, list("darkness" = min(6, 2 + grade - PSI_RANK_THETA), "thermal_sight" = thermal), (60 + 15 * (grade - min_rank)) SECONDS, bar_icon)
	target.handle_vision()

/singleton/psionic_power/focused/slow_metabolism
	name = "Slow Metabolism"
	bar_icon = "slow_metabolism"
	faculty = PSI_BIOMANCY
	min_rank = PSI_RANK_ZETA
	cost = 22
	recharge = 30 SECONDS
	reach = 2
	use_description = "Slow breathing, hunger, bleeding, poisoning and plague progression for ten to twenty-two minutes."

/singleton/psionic_power/focused/slow_metabolism/apply_effect(mob/living/caster, mob/living/carbon/human/target, grade)
	var/steps = grade - min_rank
	var/rate = 0.6 - 0.05 * steps
	sustain_buff(caster, target, list("respiration" = rate, "hunger" = rate, "toxins" = rate, "bleeding" = rate), (10 + 2 * steps) MINUTES, bar_icon)

/singleton/psionic_power/focused/haemorrhage
	name = "Haemorrhage"
	bar_icon = "haemorrhage"
	faculty = PSI_BIOMANCY
	min_rank = PSI_RANK_DELTA
	cost = 65
	recharge = 30 SECONDS
	hostile = TRUE
	damage_die = 6
	damage_dice = list(2, 3, 4, 5, 6)
	damage_bonus = list(10, 14, 20, 27, 35)
	use_description = "Rupture blood vessels in the targeted body part. Vigor halves blood loss and spares the artery."

/singleton/psionic_power/focused/haemorrhage/valid_target(mob/living/caster, mob/living/carbon/human/target)
	if(!..() || target.isSynthetic() || !target.vessel || (target.status_flags & GODMODE))
		return FALSE
	var/obj/item/organ/external/E = target.get_organ(caster.zone_sel?.selecting || BP_CHEST)
	return E && !E.is_stump() && !BP_IS_ROBOTIC(E)

/singleton/psionic_power/focused/haemorrhage/apply_effect(mob/living/caster, mob/living/carbon/human/target, grade, damage)
	var/obj/item/organ/external/E = target.get_organ(caster.zone_sel?.selecting || BP_CHEST)
	if(target.iron_shell)
		return
	var/saved = target.resist_psi_effect(grade)
	target.vessel?.remove_reagent(/datum/reagent/blood, damage * (saved ? 1 : 2))
	if(!saved)
		E?.sever_artery()
	target.apply_damage(saved ? damage / 2 : damage, DAMAGE_BRUTE, E, armor_pen = 100, pact_source = caster)
	new /obj/temporary(get_turf(target), 8, 'icons/map_project/port/biomancy.dmi', "rupture")

/singleton/psionic_power/focused/regeneration
	name = "Regeneration"
	bar_icon = "regeneration"
	faculty = PSI_BIOMANCY
	min_rank = PSI_RANK_DELTA
	cost = 95
	recharge = 60 SECONDS
	reach = 1
	use_description = "Spend the patient's nutrition to heal wounds, fractures and organs over thirty seconds. Alpha restores lost limbs. Alpha Plus can replace missing organs."

/mob/living/carbon/human/var/regeneration_serial = 0

/singleton/psionic_power/focused/regeneration/apply_effect(mob/living/caster, mob/living/carbon/human/target, grade)
	caster.psi?.sustain_spell(src, new Callback(src, PROC_REF(stop_regeneration), target, target.regeneration_serial + 1), 28 SECONDS)
	regenerate(target, grade, ++target.regeneration_serial, 10)

/singleton/psionic_power/focused/regeneration/proc/regenerate(mob/living/carbon/human/H, grade, serial, remaining)
	if(QDELETED(H) || H.stat == DEAD || H.regeneration_serial != serial || H.isSynthetic() || H.InStasis() || H.nutrition < 10)
		return
	var/healing = 4 + 2 * (grade - min_rank)
	H.adjust_nutrition(-10)
	H.adjustBruteLoss(-healing)
	H.adjustFireLoss(-healing)
	mend_tissue(H, healing)
	if(grade >= PSI_RANK_ALPHA && H.nutrition >= 60 && !(remaining % 3))
		if(regrow(H, grade))
			H.adjust_nutrition(-50)
	pulse(get_turf(H), 8)
	if(remaining > 1)
		addtimer(new Callback(src, PROC_REF(regenerate), H, grade, serial, remaining - 1), 3 SECONDS)

/singleton/psionic_power/focused/proc/mend_tissue(mob/living/carbon/human/H, healing)
	for(var/obj/item/organ/external/E in H.organs)
		if(BP_IS_ROBOTIC(E) || E.is_stump())
			continue
		if(E.status & (ORGAN_ARTERY_CUT | ORGAN_TENDON_CUT | ORGAN_BROKEN))
			E.status &= ~(ORGAN_ARTERY_CUT | ORGAN_TENDON_CUT | ORGAN_BROKEN)
			E.stage = 0
			break
	for(var/obj/item/organ/internal/I in H.internal_organs)
		if(I.damage && !BP_IS_ROBOTIC(I) && !BP_IS_CRYSTAL(I) && !(I.status & ORGAN_DEAD) && I.can_recover())
			I.damage = max(0, I.damage - healing)
			break

/singleton/psionic_power/focused/regeneration/proc/regrow(mob/living/carbon/human/H, grade)
	for(var/tag in H.species.has_limbs)
		if(!(tag in list(BP_L_ARM, BP_R_ARM, BP_L_HAND, BP_R_HAND, BP_L_LEG, BP_R_LEG, BP_L_FOOT, BP_R_FOOT)))
			continue
		var/obj/item/organ/external/E = H.organs_by_name[tag]
		if(E && !E.is_stump())
			continue
		var/path = H.species.has_limbs[tag]["path"]
		var/obj/item/organ/external/template = path
		var/parent_tag = initial(template.parent_organ)
		if(parent_tag && !H.has_organ(parent_tag))
			continue
		if(E)
			E.removed()
			qdel(E)
		var/obj/item/organ/external/replacement = new path(H)
		H.species.post_organ_rejuvenate(replacement, H)
		H.update_body()
		return TRUE
	if(grade < PSI_RANK_ALPHA_PLUS)
		return FALSE
	for(var/tag in H.species.has_organ)
		if(tag == BP_BRAIN || H.internal_organs_by_name[tag] || !H.should_have_organ(tag))
			continue
		var/obj/item/organ/internal/path = H.species.has_organ[tag]
		var/obj/item/organ/external/parent = H.organs_by_name[initial(path.parent_organ)]
		if(!parent || parent.is_stump() || BP_IS_ROBOTIC(parent))
			continue
		var/obj/item/organ/internal/O = new path(H)
		H.internal_organs_by_name[tag] = O
		H.species.post_organ_rejuvenate(O, H)
		return TRUE
	return FALSE

/singleton/psionic_power/focused/field/blood_boil
	name = "Mass Blood Boil"
	bar_icon = "blood_boil"
	faculty = PSI_BIOMANCY
	min_rank = PSI_RANK_BETA
	cost = 145
	recharge = 50 SECONDS
	reach = 6
	hostile = TRUE
	damage_die = 6
	damage_dice = list(6, 8, 10)
	damage_bonus = list(54, 77, 100)
	use_description = "Boil the blood of everyone within two tiles of the mark, including allies. Three waves of heat strike a second apart. Vigor halves each wave."

/singleton/psionic_power/focused/field/blood_boil/radius(grade)
	return 2

/singleton/psionic_power/focused/field/blood_boil/release(mob/living/caster, atom/target, turf/mark, list/tiles, grade, area_radius, damage)
	for(var/turf/T in tiles)
		new /obj/temporary(T, 10, 'icons/map_project/port/biomancy.dmi', "rupture")
		for(var/mob/living/carbon/human/H in T)
			if(H.stat != DEAD && !H.isSynthetic() && H.vessel && !(H.status_flags & GODMODE) && !H.deflect_psionic_attack(caster))
				scald(caster, H, grade, damage / 3, 3)

/singleton/psionic_power/focused/field/blood_boil/proc/scald(mob/living/caster, mob/living/carbon/human/H, grade, dose, remaining)
	if(QDELETED(H) || H.stat == DEAD || QDELETED(caster) || caster.incapacitated())
		return
	var/heat = H.resist_psi_effect(grade) ? dose * 0.5 : dose
	new /obj/temporary(get_turf(H), 8, 'icons/map_project/port/biomancy.dmi', "rupture")
	H.apply_damage(heat, DAMAGE_BURN, damage_flags = DAMAGE_FLAG_DISPERSED, armor_pen = 100, pact_source = caster)
	if(remaining > 1)
		addtimer(new Callback(src, PROC_REF(scald), caster, H, grade, dose, remaining - 1), 1 SECOND)

/singleton/psionic_power/focused/field/mass_mend
	name = "Mass Mend"
	bar_icon = "mass_mend"
	faculty = PSI_BIOMANCY
	min_rank = PSI_RANK_BETA
	cost = 140
	recharge = 45 SECONDS
	reach = 0
	use_description = "Mend everyone within three tiles, including enemies. Restore blood, close wounds and repair damaged tissue."

/singleton/psionic_power/focused/field/mass_mend/radius(grade)
	return 3

/singleton/psionic_power/focused/field/mass_mend/release(mob/living/caster, atom/target, turf/mark, list/tiles, grade)
	var/healing = 35 + 20 * (grade - min_rank)
	for(var/turf/T in tiles)
		for(var/mob/living/carbon/human/H in T)
			if(H.stat == DEAD || H.isSynthetic())
				continue
			pulse(T, 10)
			H.adjustBruteLoss(-healing)
			H.adjustFireLoss(-healing)
			if(H.vessel)
				H.regenerate_blood(healing)
			mend_tissue(H, healing / 2)

/singleton/psionic_power/focused/mutilate
	name = "Mutilate"
	bar_icon = "mutilate"
	faculty = PSI_BIOMANCY
	min_rank = PSI_RANK_ALPHA
	cost = 260
	recharge = 90 SECONDS
	reach = 7
	hostile = TRUE
	damage_die = 10
	damage_dice = list(10, 14)
	damage_bonus = list(345, 423)
	use_description = "Tear a single living body apart from within. Astartes can survive the trauma."

/singleton/psionic_power/focused/mutilate/valid_target(mob/living/caster, mob/living/carbon/human/target)
	return ..() && !target.isSynthetic() && !(target.status_flags & GODMODE) && psi_path_clear(caster.psi_origin(), target.loc)

/singleton/psionic_power/focused/mutilate/apply_effect(mob/living/caster, mob/living/carbon/human/target, grade, damage)
	var/obj/temporary/burst = new(target.loc, 10, 'icons/map_project/port/biomancy.dmi', "rupture")
	animate(burst, transform = matrix().Scale(2), alpha = 0, time = 10)
	var/marine = istype(target.species, /datum/species/human/astartes)
	var/list/result = list()
	target.apply_damage(marine ? damage * 0.25 : damage, DAMAGE_BRUTE, BP_CHEST, armor_pen = 100, pact_source = caster, hit_result = result)
	if(!marine && result["dealt"] && !QDELETED(target) && target.stat != DEAD && !(target.status_flags & GODMODE))
		target.death()

/mob/var/iron_shell = FALSE

/singleton/psionic_power/focused/iron_shell
	name = "Iron Shell"
	bar_icon = "iron_shell"
	faculty = PSI_BIOMANCY
	min_rank = PSI_RANK_ALPHA
	cost = 200
	recharge = 60 SECONDS
	reach = 0
	use_description = "Seal yourself in iron. You cannot move, speak or act. Power weapons and heavy blasts can breach the shell. Cast again or use Psyker > Dispel Iron Shell to emerge."

/singleton/psionic_power/focused/iron_shell/invoke(mob/living/carbon/human/user, atom/target, cast_message)
	if(user.iron_shell)
		user.dispel_iron_shell()
		return TRUE
	return ..()

/singleton/psionic_power/focused/iron_shell/apply_effect(mob/living/caster, mob/living/carbon/human/target, grade)
	caster.psi?.sustain_spell(src, new Callback(target, TYPE_PROC_REF(/mob/living/carbon/human, end_iron_shell)))
	target.iron_shell = TRUE
	target.psi?.ui?.refresh(TRUE)
	target.stop_pulling()
	target.RemoveClickHandler(/datum/click_handler/psi_target)
	target.verbs |= /mob/living/carbon/human/proc/dispel_iron_shell
	target.queue_icon_update()

/mob/living/carbon/human/proc/dispel_iron_shell()
	set name = "Dispel Iron Shell"
	set category = "Psyker"
	set src = usr
	if(!iron_shell || warp_time_until || stat != CONSCIOUS)
		return
	end_iron_shell()

/mob/living/carbon/human/proc/end_iron_shell()
	if(psi)
		LAZYREMOVE(psi.concentration, /singleton/psionic_power/focused/iron_shell)
	iron_shell = FALSE
	psi?.ui?.refresh(TRUE)
	verbs -= /mob/living/carbon/human/proc/dispel_iron_shell
	queue_icon_update()


/singleton/psionic_power/focused/iron_arm
	name = "Iron Arm"
	bar_icon = "iron_arm"
	faculty = PSI_BIOMANCY
	min_rank = PSI_RANK_BETA
	cost = 95
	recharge = 25 SECONDS
	reach = 0
	use_description = "Turn an empty hand into an iron fist. Strike with 65/80/95 force and 18/22/26 penetration. Activate the fist to dispel it."
	var/arm_type = /obj/item/biomantic_arm

/singleton/psionic_power/focused/iron_arm/tentacle
	name = "Tentacle Arm"
	bar_icon = "tentacle_arm"
	cost = 105
	arm_type = /obj/item/biomantic_arm/tentacle
	use_description = "Turn an empty hand into a tentacle. Harm lashes, Grab pulls and Disarm flings. Keep your other hand free to grip a victim you pull in. Activate the tentacle to dispel it."

/singleton/psionic_power/focused/iron_arm/valid_target(mob/living/caster, mob/living/carbon/human/target)
	if(!..() || target.lying || target.get_active_hand())
		return FALSE
	var/obj/item/organ/external/E = target.get_organ(target.hand ? BP_L_HAND : BP_R_HAND)
	return E && E.is_usable() && !BP_IS_ROBOTIC(E)

/singleton/psionic_power/focused/iron_arm/apply_effect(mob/living/caster, mob/living/carbon/human/target, grade)
	var/obj/item/biomantic_arm/A = new arm_type(target)
	A.grade = grade
	A.force += (grade - min_rank) * A.force_step
	A.armor_penetration += (grade - min_rank) * 4
	if(!target.put_in_active_hand(A))
		qdel(A)
	else
		caster.psi?.sustain_spell(src, new Callback(src, PROC_REF(release_arm), target, A))
		A.concentration_path = type

/obj/item/biomantic_arm
	name = "iron fist"
	desc = "A forearm of solid iron with knuckles like the head of a maul."
	icon = 'icons/map_project/port/biomancy.dmi'
	icon_override = 'icons/map_project/port/biomancy.dmi'
	icon_state = "iron"
	canremove = FALSE
	anchored = TRUE
	force = 65
	armor_penetration = 18
	attack_verb = list("pummels", "smashes")
	attack_cooldown = SLOW_WEAPON_COOLDOWN
	var/grade
	var/force_step = 15
	var/concentration_path

/obj/item/biomantic_arm/get_storage_cost()
	return ITEM_SIZE_NO_CONTAINER

/obj/item/biomantic_arm/attack_self(mob/living/user)
	if(user.get_active_hand() == src && !user.incapacitated())
		user.drop_from_inventory(src)

/obj/item/biomantic_arm/dropped(mob/living/user)
	if(istype(user) && user.psi && concentration_path)
		LAZYREMOVE(user.psi.concentration, concentration_path)
	..()
	if(!QDELETED(src))
		qdel(src)

/obj/item/biomantic_arm/tentacle
	name = "tentacle"
	desc = "A thick, tapering coil of muscle lined with suckers."
	icon_state = "tentacle"
	force = 42
	force_step = 10
	armor_penetration = 10
	attack_verb = list("lashes", "whips")

/obj/item/biomantic_arm/tentacle/resolve_attackby(atom/A, mob/living/user, click_params)
	if(isliving(A))
		lash(A, user)
		return TRUE
	return ..()

/obj/item/biomantic_arm/tentacle/afterattack(atom/target, mob/living/user, proximity)
	if(!proximity && isliving(target))
		lash(target, user)

/obj/item/biomantic_arm/tentacle/proc/lash(mob/living/target, mob/living/carbon/human/user)
	if(!istype(user) || target == user || user.get_active_hand() != src || user.incapacitated() || user.a_intent == I_HELP)
		return
	var/distance = 4 + grade - PSI_RANK_BETA
	if(!isturf(user.loc) || !isturf(target.loc) || !(target in view(distance, user)) || !psi_path_clear(user.loc, target.loc, TRUE))
		return
	user.Beam(target, "tentacle", 'icons/map_project/port/psi_lightning.dmi', time = 4)
	target.use_weapon(src, user)

/obj/item/biomantic_arm/tentacle/apply_hit_effect(mob/living/target, mob/living/carbon/human/user, hit_zone, list/hit_result)
	LAZYINITLIST(hit_result)
	. = ..(target, user, hit_zone, hit_result)
	if(!hit_result["dealt"] || QDELETED(target) || target.stat == DEAD || target.buckled || target.anchored || target.throwing || (target.status_flags & GODMODE))
		return
	if(!(user.a_intent in list(I_GRAB, I_DISARM)) || target.resist_psi_effect(grade, TRUE))
		return
	var/distance = 4 + grade - PSI_RANK_BETA
	if(user.a_intent == I_DISARM)
		target.throw_at(get_edge_target_turf(target, get_dir(user, target)), distance + 2, 3, user, FALSE)
		return
	if(target.evade_grapple(user))
		return
	while(distance-- > 0 && !user.Adjacent(target))
		var/turf/next = get_step_towards(target, user)
		if(!next || !psi_step_clear(target.loc, next) || warp_shield_at(next) || !step(target, get_dir(target, next)))
			break
	if(ishuman(target) && user.Adjacent(target) && !user.get_inactive_hand() && user.zone_sel && user.get_active_hand() == src)
		user.swap_hand()
		user.make_grab(user, target)
		user.swap_hand()

/obj/item/biomantic_arm/tentacle/equipped(mob/living/carbon/human/user, slot)
	. = ..()
	if(istype(user) && (slot in list(slot_l_hand, slot_r_hand)))
		user.set_physiology_modifiers("tentacle_\ref[src]", list("strength" = 1.6))

/obj/item/biomantic_arm/tentacle/dropped(mob/living/carbon/human/user)
	if(istype(user))
		user.set_physiology_modifiers("tentacle_\ref[src]", null)
	return ..()

/singleton/psionic_power/focused/regeneration/proc/stop_regeneration(mob/living/carbon/human/target, serial)
	if(!QDELETED(target) && target.regeneration_serial == serial)
		target.regeneration_serial++

/singleton/psionic_power/focused/iron_arm/proc/release_arm(mob/living/target, obj/item/biomantic_arm/arm)
	if(!QDELETED(target) && !QDELETED(arm) && arm.loc == target)
		target.drop_from_inventory(arm)
