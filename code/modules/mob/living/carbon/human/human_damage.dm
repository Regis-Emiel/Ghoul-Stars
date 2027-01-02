//Updates the mob's health from organs and mob damage variables
/mob/living/carbon/human/updatehealth()

	if(status_flags & GODMODE)
		health = maxhealth
		set_stat(CONSCIOUS)
		return

	health = chimera_coma ? 1 : maxhealth - getBrainLoss() - (chimera?.emergence_damage || 0)

	if(stat == DEAD && !(MUTATION_HUSK in mutations) && maxhealth - getFireLoss() < config.health_threshold_dead)
		ChangeToHusk()
	return

/mob/living/carbon/human/adjustBrainLoss(amount)
	if(status_flags & GODMODE)	return 0	//godmode
	if(should_have_organ(BP_BRAIN))
		var/obj/item/organ/internal/brain/sponge = internal_organs_by_name[BP_BRAIN]
		if(sponge)
			sponge.take_internal_damage(amount)

/mob/living/carbon/human/setBrainLoss(amount)
	if(status_flags & GODMODE)	return 0	//godmode
	if(should_have_organ(BP_BRAIN))
		var/obj/item/organ/internal/brain/sponge = internal_organs_by_name[BP_BRAIN]
		if(sponge)
			sponge.damage = min(max(amount, 0), sponge.max_damage)
			updatehealth()

/mob/living/carbon/human/getBrainLoss()
	if(status_flags & GODMODE)	return 0	//godmode
	if(should_have_organ(BP_BRAIN))
		var/obj/item/organ/internal/brain/sponge = internal_organs_by_name[BP_BRAIN]
		if(sponge)
			if(sponge.status & ORGAN_DEAD)
				return maxhealth
			else
				return sponge.damage
		else
			return maxhealth
	return 0

//Straight pain values, not affected by painkillers etc
/mob/living/carbon/human/getHalLoss()
	var/amount = 0
	for(var/obj/item/organ/external/E in organs)
		amount += E.get_pain()
	return amount

/mob/living/carbon/human/setHalLoss(amount)
	adjustHalLoss(getHalLoss()-amount)

/mob/living/carbon/human/adjustHalLoss(amount)
	if(amount > 0)
		amount *= daemon_host_damage_multiplier()
	var/heal = (amount < 0)
	amount = abs(amount)
	var/list/pick_organs = organs.Copy()
	while(amount > 0 && length(pick_organs))
		var/obj/item/organ/external/E = pick(pick_organs)
		pick_organs -= E
		if(!istype(E))
			continue

		if(heal)
			amount -= E.remove_pain(amount)
		else
			amount -= E.add_pain(amount)
	SET_BIT(hud_updateflag, HEALTH_HUD)

//These procs fetch a cumulative total damage from all organs
/mob/living/carbon/human/getBruteLoss()
	var/amount = 0
	for(var/obj/item/organ/external/O in organs)
		if(BP_IS_ROBOTIC(O) && !O.vital)
			continue //robot limbs don't count towards shock and crit
		amount += O.brute_dam
	return amount

/mob/living/carbon/human/getFireLoss()
	var/amount = 0
	for(var/obj/item/organ/external/O in organs)
		if(BP_IS_ROBOTIC(O) && !O.vital)
			continue //robot limbs don't count towards shock and crit
		amount += O.burn_dam
	return amount

/mob/living/carbon/human/adjustBruteLoss(amount)
	if(amount > 0)
		take_overall_damage(amount, 0)
	else
		heal_overall_damage(-amount, 0)
	SET_BIT(hud_updateflag, HEALTH_HUD)

/mob/living/carbon/human/adjustFireLoss(amount)
	if(amount > 0)
		take_overall_damage(0, amount)
	else
		heal_overall_damage(0, -amount)
	SET_BIT(hud_updateflag, HEALTH_HUD)

/mob/living/carbon/human/Stun(amount)
	var/final_stun_mod = species.stun_mod
	var/skill_reduction = get_combat_skill_reduction(src)
	if(skill_reduction > 0)
		final_stun_mod *= (1 - skill_reduction)
	amount *= final_stun_mod * genestealer_pain_stun_multiplier() * physiology_multiplier("stun")
	if(amount <= 0)
		return
	..(amount)

/mob/living/carbon/human/AdjustStunned(amount)
	if(amount > 0)
		amount *= genestealer_pain_stun_multiplier() * physiology_multiplier("stun")
	return ..(amount)

/mob/living/carbon/human/SetStunned(amount)
	return ..(amount * genestealer_pain_stun_multiplier() * physiology_multiplier("stun"))

/mob/living/carbon/human/Weaken(amount)
	var/final_weaken_mod = species.weaken_mod
	var/skill_reduction = get_combat_skill_reduction(src)
	if(skill_reduction > 0)
		final_weaken_mod *= (1 - skill_reduction)
	// Stun effects also apply Weaken for the same duration.
	amount *= final_weaken_mod * genestealer_pain_stun_multiplier() * physiology_multiplier("weaken")
	if(amount <= 0)
		return
	if(!lying && species?.bodyfall_sound)
		playsound(loc, species.bodyfall_sound, 50, TRUE, -1)
	..(amount)

/mob/living/carbon/human/AdjustWeakened(amount)
	if(amount > 0)
		amount *= genestealer_pain_stun_multiplier() * physiology_multiplier("weaken")
	return ..(amount)

/mob/living/carbon/human/SetWeakened(amount)
	return ..(amount * (amount > 0 ? genestealer_pain_stun_multiplier() : 1) * physiology_multiplier("weaken"))

/mob/living/carbon/human/Paralyse(amount)
	var/final_paralysis_mod = species.paralysis_mod
	var/skill_reduction = get_combat_skill_reduction(src)
	if(skill_reduction > 0)
		final_paralysis_mod *= (1 - skill_reduction)
	amount *= final_paralysis_mod
	if(amount <= 0)
		return
	if(wearing_rig && !stat && paralysis < amount)
		wearing_rig.notify_ai(SPAN_DANGER("Warning: user consciousness failure. Mobility control passed to integrated intelligence system."))
	..(amount)


/mob/living/carbon/human/getCloneLoss()
	var/amount = 0
	for(var/obj/item/organ/external/E in organs)
		amount += E.get_genetic_damage()
	return amount

/mob/living/carbon/human/setCloneLoss(amount)
	adjustCloneLoss(getCloneLoss()-amount)

/mob/living/carbon/human/proc/incoming_damage_multiplier()
	return daemon_host_damage_multiplier() * physiology_multiplier("incoming_damage")

/mob/living/carbon/human/adjustCloneLoss(amount)
	if(amount > 0)
		amount *= incoming_damage_multiplier()
	var/heal = amount < 0
	amount = abs(amount)

	var/list/pick_organs = organs.Copy()
	while(amount > 0 && length(pick_organs))
		var/obj/item/organ/external/E = pick(pick_organs)
		pick_organs -= E
		if(heal)
			amount -= E.remove_genetic_damage(amount)
		else
			amount -= E.add_genetic_damage(amount)
	SET_BIT(hud_updateflag, HEALTH_HUD)

// Defined here solely to take species flags into account without having to recast at mob/living level.
/mob/living/carbon/human/getOxyLoss()
	if (!need_breathe())
		return 0
	var/obj/item/organ/internal/lungs/lungs = internal_organs_by_name[species.breathing_organ]
	if (!lungs)
		return 100
	return lungs.get_oxygen_deprivation()

/mob/living/carbon/human/setOxyLoss(amount)
	if (!need_breathe())
		return
	amount = (clamp(amount, 0, 100) - getOxyLoss()) / 100
	adjustOxyLoss(amount * species.total_health)

/mob/living/carbon/human/adjustOxyLoss(amount)
	if(!need_breathe())
		return
	var/heal = (amount < 0)
	var/obj/item/organ/internal/lungs/breathe_organ = internal_organs_by_name[species.breathing_organ]
	if(breathe_organ)
		if(heal)
			breathe_organ.remove_oxygen_deprivation(abs(amount))
		else
			var/final_oxy_mod = species.oxy_mod * (physiology_modifiers?["slow_metabolism"]?["respiration"] || 1)
			var/skill_reduction = get_combat_skill_reduction(src)
			skill_reduction += 0.15
			if(skill_reduction > 1)
				skill_reduction = 1
			final_oxy_mod *= (1 - skill_reduction)
			breathe_organ.add_oxygen_deprivation(abs(amount * final_oxy_mod) * incoming_damage_multiplier())
	SET_BIT(hud_updateflag, HEALTH_HUD)


/mob/living/carbon/human/getToxLoss()
	if((species.species_flags & SPECIES_FLAG_NO_POISON) || isSynthetic())
		return 0
	var/amount = 0
	for(var/obj/item/organ/internal/I in internal_organs)
		amount += I.getToxLoss()
	return amount

/mob/living/carbon/human/setToxLoss(amount)
	if(!(species.species_flags & SPECIES_FLAG_NO_POISON) && !isSynthetic())
		adjustToxLoss(getToxLoss()-amount)

// TODO: better internal organ damage procs.
/mob/living/carbon/human/adjustToxLoss(amount, medicine_overdose = FALSE)

	if((species.species_flags & SPECIES_FLAG_NO_POISON) || isSynthetic())
		return

	var/heal = amount < 0
	amount = abs(amount)

	if (!heal)
		amount *= species.get_toxins_mod(src) * incoming_damage_multiplier() * adaptation_multiplier("Chemicals")
		// Toxic reagents can act before metabolism has finished.
		var/antitoxin = oolitic_filtration()
		if(!medicine_overdose)
			antitoxin = max(chem_effects[CE_ANTITOX], antitoxin)
		amount *= max(0, 1 - antitoxin * 0.25)
	var/toxin_dose = amount

	var/list/pick_organs = shuffle(internal_organs.Copy())

	// Prioritize damaging our filtration organs first.
	var/obj/item/organ/internal/kidneys/kidneys = internal_organs_by_name[BP_KIDNEYS]
	if(kidneys)
		pick_organs -= kidneys
		pick_organs.Insert(1, kidneys)
	var/obj/item/organ/internal/liver/liver = internal_organs_by_name[BP_LIVER]
	if(liver)
		if(!heal && istype(liver) && !BP_IS_ROBOTIC(liver) && liver.is_usable())
			amount *= liver.toxin_damage_multiplier
		pick_organs -= liver
		pick_organs.Insert(1, liver)

	// Move the brain to the very end since damage to it is vastly more dangerous
	// (and isn't technically counted as toxloss) than general organ damage.
	var/obj/item/organ/internal/brain/brain = internal_organs_by_name[BP_BRAIN]
	if(brain)
		pick_organs -= brain
		pick_organs += brain

	var/check_spillover = !heal && (liver || kidneys)
	for(var/obj/item/organ/internal/I in pick_organs)
		if(amount <= 0)
			break
		if(check_spillover && I != liver && I != kidneys)
			check_spillover = FALSE
			if(resists_organ_cascade())
				break
		if(heal)
			if(I == brain)
				break
			if(I.damage < amount)
				amount -= I.damage
				I.damage = 0
			else
				I.damage -= amount
				amount = 0
		else
			var/cap_dam = I.max_damage - I.damage
			if(amount >= cap_dam)
				I.take_internal_damage(cap_dam, silent=TRUE, damage_already_resisted = TRUE)
				amount -= cap_dam
			else
				I.take_internal_damage(amount, silent=TRUE, damage_already_resisted = TRUE)
				amount = 0
	if(!heal && chimera_coma)
		chimera_coma.damage += toxin_dose - amount

/mob/living/carbon/human/proc/can_autoheal(dam_type)
	if(!species || !dam_type || physical_trauma >= TRAUMA_CRITICAL) return FALSE

	if (dam_type == DAMAGE_BRUTE)
		return(getBruteLoss() < species.total_health / 2)
	else if (dam_type == DAMAGE_BURN)
		return(getFireLoss() < species.total_health / 2)
	return FALSE

////////////////////////////////////////////

//Returns a list of damaged organs
/mob/living/carbon/human/proc/get_damaged_organs(brute, burn)
	var/list/obj/item/organ/external/parts = list()
	for(var/obj/item/organ/external/O in organs)
		if((brute && O.brute_dam) || (burn && O.burn_dam))
			parts += O
	return parts

//Returns a list of damageable organs
/mob/living/carbon/human/proc/get_damageable_organs()
	var/list/obj/item/organ/external/parts = list()
	for(var/obj/item/organ/external/O in organs)
		if(O.is_damageable())
			parts += O
	return parts

//Heals ONE external organ, organ gets randomly selected from damaged ones.
//It automatically updates damage overlays if necesary
//It automatically updates health status
/mob/living/carbon/human/heal_organ_damage(brute, burn, affect_robo = 0)
	var/list/obj/item/organ/external/parts = get_damaged_organs(brute,burn)
	if(!length(parts))	return
	var/obj/item/organ/external/picked = pick(parts)
	if(picked.heal_damage(brute,burn,robo_repair = affect_robo))
		SET_BIT(hud_updateflag, HEALTH_HUD)
	updatehealth()


//TODO reorganize damage procs so that there is a clean API for damaging living mobs

/*
In most cases it makes more sense to use apply_damage() instead! And make sure to check armour if applicable.
*/
//Damages ONE external organ, organ gets randomly selected from damagable ones.
//It automatically updates damage overlays if necesary
//It automatically updates health status


/mob/living/carbon/human/take_organ_damage(brute = 0, burn = 0, flags = 0)
	if (!brute && !burn)
		return

	var/list/obj/item/organ/external/organs = get_damageable_organs()

	if (flags & ORGAN_DAMAGE_FLESH_ONLY)
		var/index = length(organs)
		while (index > 0)
			if (BP_IS_ROBOTIC(organs[index]))
				organs.Cut(index, index + 1)
			--index

	if (flags & ORGAN_DAMAGE_ROBOT_ONLY)
		var/index = length(organs)
		while (index > 0)
			if (!BP_IS_ROBOTIC(organs[index]))
				organs.Cut(index, index + 1)
			--index

	if (!length(organs))
		return

	var/damage_flags = 0
	if (flags & ORGAN_DAMAGE_SHARP)
		damage_flags |= DAMAGE_FLAG_SHARP
	if (flags & ORGAN_DAMAGE_EDGE)
		damage_flags |= DAMAGE_FLAG_EDGE

	var/obj/item/organ/external/organ = pick(organs)
	if (organ.take_external_damage(brute, burn, damage_flags))
		SET_BIT(hud_updateflag, HEALTH_HUD)
	updatehealth()


//Heal MANY external organs, in random order
/mob/living/carbon/human/heal_overall_damage(brute, burn)
	var/list/obj/item/organ/external/parts = get_damaged_organs(brute,burn)

	while(length(parts) && (brute>0 || burn>0) )
		var/obj/item/organ/external/picked = pick(parts)

		var/brute_was = picked.brute_dam
		var/burn_was = picked.burn_dam

		picked.heal_damage(brute,burn)

		brute -= (brute_was-picked.brute_dam)
		burn -= (burn_was-picked.burn_dam)

		parts -= picked
	updatehealth()
	SET_BIT(hud_updateflag, HEALTH_HUD)

// damage MANY external organs, in random order
/mob/living/carbon/human/take_overall_damage(brute, burn, sharp = FALSE, edge = FALSE, used_weapon = null)
	if(status_flags & GODMODE)	return	//godmode
	var/list/obj/item/organ/external/parts = get_damageable_organs()
	if(!length(parts)) return

	var/dam_flags = (sharp? DAMAGE_FLAG_SHARP : 0)|(edge? DAMAGE_FLAG_EDGE : 0)
	var/damage_scale = roll_damage_scale()
	var/list/pending_wear = list()
	var/brute_avg = brute / length(parts)
	var/burn_avg = burn / length(parts)
	for(var/obj/item/organ/external/E in parts)
		if(QDELETED(E))
			continue
		if(E.owner != src)
			continue // The code below may affect the children of an organ.

		if(brute_avg)
			apply_damage(damage = brute_avg, damagetype = DAMAGE_BRUTE, damage_flags = dam_flags, used_weapon = used_weapon, silent = TRUE, given_organ = E, damage_scale = damage_scale, pending_wear = pending_wear, defer_health = TRUE)
		if(burn_avg)
			apply_damage(damage = burn_avg, damagetype = DAMAGE_BURN, damage_flags = dam_flags, used_weapon = used_weapon, silent = TRUE, given_organ = E, damage_scale = damage_scale, pending_wear = pending_wear, defer_health = TRUE)
	commit_armor_wear(pending_wear)

	updatehealth()
	SET_BIT(hud_updateflag, HEALTH_HUD)


////////////////////////////////////////////

/*
This function restores the subjects blood to max.
*/
/mob/living/carbon/human/proc/restore_blood()
	if(!should_have_organ(BP_HEART))
		return
	if(vessel.total_volume < species.blood_volume)
		vessel.add_reagent(/datum/reagent/blood, species.blood_volume - vessel.total_volume, get_blood_data())

/*
This function restores all organs.
*/
/mob/living/carbon/human/restore_all_organs(ignore_prosthetic_prefs)
	for(var/bodypart in BP_BY_DEPTH)
		var/obj/item/organ/external/current_organ = organs_by_name[bodypart]
		if(istype(current_organ))
			current_organ.rejuvenate(ignore_prosthetic_prefs)
	verbs -= /mob/living/carbon/human/proc/undislocate

/mob/living/carbon/human/proc/HealDamage(zone, brute, burn)
	var/obj/item/organ/external/E = get_organ(zone)
	if(istype(E, /obj/item/organ/external))
		if (E.heal_damage(brute, burn))
			SET_BIT(hud_updateflag, HEALTH_HUD)
	else
		return 0
	return


/mob/living/carbon/human/proc/get_organ(zone)
	return organs_by_name[check_zone(zone)]

/mob/living/carbon/human/proc/ward_damage_multiplier(damagetype, source_flags, obj/used_weapon)
	if(source_flags & DAMAGE_FLAG_EXPLODE)
		return 1
	if(source_flags & (DAMAGE_FLAG_LASER | DAMAGE_FLAG_ENERGY))
		return physiology_multiplier("energy_ward") * physiology_multiplier("beam_ward")
	if(source_flags & DAMAGE_FLAG_MELEE)
		return physiology_multiplier("melee_ward")
	if(damagetype == DAMAGE_BURN)
		return physiology_multiplier("energy_ward")
	if((source_flags & DAMAGE_FLAG_BULLET) || istype(used_weapon, /obj/item/projectile))
		return physiology_multiplier("ranged_ward")
	return 1

/mob/living/carbon/human/apply_damage(damage = 0, damagetype = DAMAGE_BRUTE, def_zone, damage_flags = EMPTY_BITFIELD, obj/used_weapon, armor_pen, silent = FALSE, obj/item/organ/external/given_organ, mob/living/pact_source, damage_scale = roll_damage_scale(), list/hit_result, list/pending_wear, defer_health = FALSE, list/split_impact = null)

	if(!defer_health && !istype(used_weapon, /obj/item/projectile) && (used_weapon || pact_source || (damage_flags & DAMAGE_FLAG_MELEE)) && (damagetype == DAMAGE_BRUTE || damagetype == DAMAGE_BURN) && quen_intercepts(damage, damage_flags, used_weapon))
		if(hit_result)
			hit_result["blocked"] = 1
		return FALSE
	var/kinetic = damage > 0 && damagetype == DAMAGE_BRUTE && ((damage_flags & (DAMAGE_FLAG_BULLET | DAMAGE_FLAG_MELEE)) || istype(used_weapon, /obj/item/projectile/bullet))
	var/obj/item/organ/external/organ = given_organ
	if(!organ)
		if(isorgan(def_zone))
			organ = def_zone
		else
			if(!def_zone)
				if(damage_flags & DAMAGE_FLAG_DISPERSED)
					var/tally = 0
					for(var/zone in organ_rel_size)
						if(has_organ(zone))
							tally += organ_rel_size[zone]
					if(!tally)
						return 0
					var/list/shared_wear = pending_wear || list()
					if(kinetic)
						split_impact = list()
					var/list/part_result = hit_result ? list() : null
					var/physical = damagetype == DAMAGE_BRUTE || damagetype == DAMAGE_BURN
					for(var/zone in organ_rel_size)
						// Earlier hits can remove a limb and its children.
						var/obj/item/organ/external/part = organs_by_name[zone]
						if(!part || part.is_stump())
							continue
						var/share = damage * organ_rel_size[zone] / tally
						if(part_result)
							part_result.Cut()
						var/wound = apply_damage(share, damagetype, zone, damage_flags, used_weapon, armor_pen, TRUE, given_organ = part, pact_source = pact_source, damage_scale = damage_scale, hit_result = part_result, pending_wear = shared_wear, defer_health = physical, split_impact = split_impact)
						if(part_result)
							hit_result["blocked"] += part_result["blocked"] * organ_rel_size[zone] / tally
							if(part_result["dealt"])
								hit_result["dealt"] = TRUE
						. = wound || .
					if(split_impact && damage > 0)
						armour_impact(split_impact["force"], split_impact["absorbed"], used_weapon)
					if(!pending_wear)
						commit_armor_wear(shared_wear)
					if(physical && !defer_health)
						updatehealth()
					return
				def_zone = ran_zone(def_zone)
			organ = get_organ(check_zone(def_zone))

	//Handle other types of damage
	if (!(damagetype in list(DAMAGE_BRUTE, DAMAGE_BURN, DAMAGE_PAIN, DAMAGE_GENETIC)))
		return ..()
	if(!istype(organ))
		return 0 // This is reasonable and means the organ is missing.

	if(iron_shell && damage > 0 && !(damage_flags & DAMAGE_FLAG_EXPLODE))
		var/obj/item/melee/energy/powersword/power_weapon = used_weapon
		if(!istype(power_weapon) || !power_weapon.active)
			if(hit_result)
				hit_result["blocked"] = 1
			return 0
	handle_suit_punctures(damagetype, damage, def_zone)

	// Armour can strip the laser flag from a hit.
	if(fly_armour && damage > 0 && (damagetype == DAMAGE_BRUTE || damagetype == DAMAGE_BURN))
		damage = fly_screen(damage, damagetype, damage_flags, used_weapon)
	var/source_flags = damage_flags
	var/list/wear
	if(damage > 0 && (damagetype == DAMAGE_BRUTE || damagetype == DAMAGE_BURN))
		wear = pending_wear || list()
	var/opening
	var/obj/item/weak_layer
	if(wear && ((damage_flags & DAMAGE_FLAG_MELEE) || istype(used_weapon, /obj/item/projectile)))
		opening = armour_opening(organ, damage_flags, used_weapon, pact_source, def_zone)
		if(opening)
			weak_layer = opening == "joint" ? wear_suit : head
	var/list/after_armor = modify_damage_by_armor(organ, damage, damagetype, damage_flags, src, armor_pen, silent, wear, weak_layer = weak_layer, kinetic = kinetic)
	var/impact_force = 0
	var/absorbed = 0
	if(kinetic && damage > 0)
		impact_force = max(0, damage - after_armor["psychic_block"])
		absorbed = max(0, impact_force - after_armor[1])
		if(split_impact)
			split_impact["force"] += impact_force
			split_impact["absorbed"] += absorbed
		// A turned blade already transmits a small blunt wound. Don't roll a fresh cut.
		var/blade = DAMAGE_FLAG_SHARP | DAMAGE_FLAG_EDGE
		if((source_flags & DAMAGE_FLAG_MELEE) && (source_flags & blade) && !(after_armor[3] & blade) && absorbed >= damage * 0.75 && after_armor[1] <= 2)
			after_armor[3] |= DAMAGE_FLAG_ARMOUR_BRUISE
	if(hit_result && damage > 0)
		hit_result["blocked"] = clamp(1 - after_armor[1] / damage, 0, 1)
	damage = after_armor[1]
	damagetype = after_armor[2]
	damage_flags = after_armor[3]
	if(damage > 0)
		damage *= damage_scale
	if(damagetype == DAMAGE_BURN)
		if(imperial_origin)
			damage *= imperial_origin.burn_damage
		if(source_flags & DAMAGE_FLAG_LASER)
			damage *= physiology_multiplier("las_fire")
	if(!damage)
		if(impact_force && !split_impact)
			armour_impact(impact_force, absorbed, used_weapon, organ, !after_armor[1] && !after_armor["psychic_block"])
		if(wear && !pending_wear)
			commit_armor_wear(wear)
		return 0

	if(!BP_IS_ROBOTIC(organ) && istype(used_weapon, /obj/item/projectile))
		if(damagetype == DAMAGE_BRUTE || damagetype == DAMAGE_BURN)
			if(organ.organ_tag == BP_CHEST || organ.organ_tag == BP_GROIN)
				damage *= physiology_multiplier("torso_projectile")
			else if(organ.organ_tag == BP_HEAD)
				damage *= physiology_multiplier("head_projectile")

	if(damagetype == DAMAGE_BRUTE && (damage_flags & DAMAGE_FLAG_BULLET) && istype(used_weapon, /obj/item/projectile/bullet))
		if(organ.organ_tag == BP_HEAD)
			damage *= 1.25
		if(is_purestrain())
			var/datum/species/genestealer/strain = species
			damage *= strain.ballistic_multiplier(organ.organ_tag, used_weapon)

	if((physiology_modifiers?["chaos_boon"]?["energy_ward"] || physiology_modifiers?["ritual_staff"]?["beam_ward"]) && (damagetype == DAMAGE_BRUTE || damagetype == DAMAGE_BURN))
		damage *= ward_damage_multiplier(damagetype, source_flags, used_weapon)

	if(mind?.genestealer?.adaptation && is_purestrain())
		if(source_flags & DAMAGE_FLAG_LASER)
			damage *= adaptation_multiplier("Fire")
		else if(source_flags & DAMAGE_FLAG_BULLET)
			damage *= adaptation_multiplier("Ballistic")
		else if(source_flags & DAMAGE_FLAG_MELEE)
			damage *= adaptation_multiplier("Melee")
		else if(damagetype == DAMAGE_BURN && !(source_flags & DAMAGE_FLAG_EXPLODE))
			damage *= adaptation_multiplier("Fire")

	if(damage > 0 && (damagetype == DAMAGE_BRUTE || damagetype == DAMAGE_BURN) && length(GLOB.bloodpact.current_antagonists))
		if(istype(used_weapon, /obj/item/projectile))
			var/obj/item/projectile/shot = used_weapon
			pact_source = shot.firer
		else if(!pact_source && (source_flags & DAMAGE_FLAG_MELEE) && istype(used_weapon, /obj) && isliving(used_weapon.loc))
			pact_source = used_weapon.loc
	else
		pact_source = null

	if(opening && damage > 0)
		armour_fault(opening, organ, damage)
	if(damage > 15 && prob(damage*4) && organ.can_feel_pain())
		make_reagent(round(damage/10), /datum/reagent/adrenaline)
	var/datum/wound/created_wound
	damageoverlaytemp = 20
	switch(damagetype)
		if (DAMAGE_BRUTE)
			created_wound = organ.take_external_damage(damage, 0, damage_flags, used_weapon, damage_scale = 1, hit_result = hit_result, defer_health = defer_health, pact_source = pact_source)
		if (DAMAGE_BURN)
			created_wound = organ.take_external_damage(0, damage, damage_flags, used_weapon, damage_scale = 1, hit_result = hit_result, defer_health = defer_health, pact_source = pact_source)
		if (DAMAGE_PAIN)
			organ.add_pain(damage * daemon_host_damage_multiplier())
		if (DAMAGE_GENETIC)
			organ.add_genetic_damage(damage * incoming_damage_multiplier())

	// A self-cast shield protects against the blow that breaks concentration.
	if(impact_force && !split_impact)
		armour_impact(impact_force, absorbed, used_weapon, organ)
	if(wear && !pending_wear)
		commit_armor_wear(wear)

	// Will set our damageoverlay icon to the next level, which will then be set back to the normal level the next mob.Life().
	if(!defer_health)
		updatehealth()
	SET_BIT(hud_updateflag, HEALTH_HUD)
	return created_wound

// Find out in how much pain the mob is at the moment.
/mob/living/carbon/human/proc/get_shock()

	if (!can_feel_pain())
		return 0

	var/traumatic_shock = getHalLoss()                 // Pain.
	traumatic_shock -= chem_effects[CE_PAINKILLER] // TODO: check what is actually stored here.

	if(stat == UNCONSCIOUS)
		traumatic_shock *= 0.6
	if(traumatic_shock > 0 && incense_near(src, "Martyr"))
		traumatic_shock *= 0.8
	return max(0,traumatic_shock)
