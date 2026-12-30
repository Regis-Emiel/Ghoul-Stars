#define POISE_UNSUPPORTED 0
#define POISE_FLAK 1
#define POISE_CARAPACE 2
#define POISE_POWER 3
#define POISE_ASTARTES 4

// Projectiles and melee weapons can override the impact of their listed force.
/obj/item
	var/concussion_multiplier

/obj/item/projectile
	concussion_multiplier = 1

/obj/item/projectile/bullet/bpistol
	concussion_multiplier = 1.5

/obj/item/projectile/bullet/bolt
	concussion_multiplier = 1.5

/obj/item/material/knife
	concussion_multiplier = 0.55

/obj/item/material/twohanded/ravenor/knife
	concussion_multiplier = 0.55

/obj/item/material/twohanded/spear
	concussion_multiplier = 0.55

/obj/item/material/twohanded/ravenor/axe/spear
	concussion_multiplier = 0.55

/obj/item/material/twohanded/ravenor/ogryn_club
	concussion_multiplier = 1.2

/obj/item/material/twohanded/ravenor/orkmace
	concussion_multiplier = 1.2

/obj/item/material/twohanded/ravenor/powermaul
	concussion_multiplier = 1.35

/obj/item/material/twohanded/ravenor/axe/thunderhammer
	concussion_multiplier = 1.6

/mob/living
	var/poise = 100
	var/poise_recovery_at = 0
	var/poise_break_until = 0
	var/poise_break_serial = 0
	var/poise_resistance = 1

/mob/living/carbon/human
	var/list/impact_stamina_costs

/datum/species
	var/poise_resistance = 1

/datum/species/human/astartes
	poise_resistance = 3

/datum/species/ork
	poise_resistance = 1.75

/datum/species/human/ogryn
	poise_resistance = 2

/datum/species/genestealer
	poise_resistance = 1.75

/mob/living/simple_animal/hostile/daemon
	poise_resistance = 1.75

/mob/living/simple_animal/hostile/daemon/large
	poise_resistance = 3

/mob/living/simple_animal/hostile/daemon/hulk
	poise_resistance = 3

/mob/living/simple_animal/hostile/daemon/headcrab
	poise_resistance = 0.75

/mob/living/simple_animal/hostile/retaliate/giant_crab
	poise_resistance = 2

/mob/living/simple_animal/hostile/retaliate/royalcrab
	poise_resistance = 1.75

/mob/living/simple_animal/hostile/retaliate/beast/shantak
	poise_resistance = 1.5

/mob/living/proc/impact_resistance()
	if(mob_size >= MOB_HUGE)
		return max(3, poise_resistance)
	if(mob_size >= MOB_LARGE)
		return max(1.5, poise_resistance)
	if(mob_size <= MOB_TINY)
		return poise_resistance * 0.5
	if(mob_size <= MOB_SMALL)
		return poise_resistance * 0.75
	return poise_resistance

/mob/living/carbon/human/impact_resistance()
	var/base = ..()
	if(species.poise_resistance != 1)
		base = max(base, species.poise_resistance)
	return base * physiology_multiplier("poise_resistance")

/mob/living/proc/impact_support(obj/item/organ/external/organ)
	return POISE_UNSUPPORTED

/mob/living/simple_animal/impact_support(obj/item/organ/external/organ)
	return length(natural_armor) ? POISE_FLAK : POISE_UNSUPPORTED

// Plate wear changes penetration. The frame still braces its wearer.
/mob/living/carbon/human/impact_support(obj/item/organ/external/organ)
	var/head_hit = organ?.organ_tag == BP_HEAD
	var/obj/item/clothing/gear = head_hit ? head : wear_suit
	var/coverage = organ ? organ.body_part : UPPER_TORSO
	if(istype(gear) && (gear.body_parts_covered & coverage))
		if(head_hit)
			var/obj/item/clothing/head/helm = gear
			if(istype(helm) && helm.powered_helmet_exposure)
				return istype(helm, /obj/item/clothing/head/helmet/astartes) ? POISE_ASTARTES : POISE_POWER
		else
			var/obj/item/clothing/suit/armor/suit = gear
			if(istype(suit) && suit.power_armour_grade)
				return ispath(suit.power_armour_grade, /singleton/power_armour/astartes) ? POISE_ASTARTES : POISE_POWER
		switch(gear.armor_repair_type)
			if(/singleton/armor_repair/carapace)
				return POISE_CARAPACE
			if(/singleton/armor_repair/flak, /singleton/armor_repair/flak_helmet, /singleton/armor_repair/metal, /singleton/armor_repair/plating)
				return POISE_FLAK
	return length(species.natural_armour_values) ? POISE_FLAK : POISE_UNSUPPORTED

/mob/living/proc/get_poise()
	if(poise < 100 && world.time > poise_recovery_at)
		poise = min(100, poise + (world.time - poise_recovery_at) * 1.5)
		poise_recovery_at = world.time
	return poise

/mob/living/proc/poise_interrupted()
	return world.time < poise_break_until

/mob/living/proc/melee_recovery()
	var/current = get_poise()
	return current > 50 ? 1 : (current > 25 ? 1.1 : 1.2)

/mob/living/proc/lose_poise(amount)
	if(amount <= 0 || stat == DEAD)
		return
	var/before = get_poise()
	poise = max(0, before - amount)
	if(amount >= 1)
		poise_recovery_at = world.time + 2 SECONDS
	else if(before == 100)
		poise_recovery_at = world.time
	// A break requires a fresh crossing. Hits at zero cannot prolong the interruption.
	if(before && !poise && world.time >= poise_break_until)
		poise_break_until = world.time + 0.75 SECONDS
		poise_break_serial++
		if(psi)
			psi.stop_listening()
			RemoveClickHandler(/datum/click_handler/psi_target)
		drop_kine_shield()
	hud_used?.poise_bar?.refresh(src)

/proc/poise_zone_multiplier(zone, heavy)
	switch(zone)
		if(BP_HEAD)
			return heavy ? 1.25 : 1.5
		if(BP_GROIN)
			return 1.15
		if(BP_L_ARM, BP_R_ARM)
			return 0.6
		if(BP_L_HAND, BP_R_HAND)
			return 0.3
		if(BP_L_LEG, BP_R_LEG)
			return 0.8
		if(BP_L_FOOT, BP_R_FOOT)
			return 0.45
	return 1

// The last four anchors are pistol, standard, Astartes and heavy bolts at full force.
/proc/impact_poise_loss(force, support, resistance, zone, obj/item/weapon)
	var/static/list/forces = list(0, 10, 35, 38, 43, 61, 85, 103.125, 127.5, 147, 166.5)
	var/static/list/profiles = list(
		list(0, 2, 8, 10, 15, 30, 60, 85, 100, 120, 150),
		list(0, 1, 4, 6, 10, 22, 45, 65, 85, 100, 130),
		list(0, 0.5, 2, 3, 6, 15, 23, 30, 52, 75, 100),
		list(0, 0, 0, 0.2, 0.5, 3, 3.5, 4, 8, 12, 25)
	)
	if(istype(weapon))
		var/multiplier = weapon.concussion_multiplier
		if(isnull(multiplier))
			multiplier = weapon.edge ? 0.8 : (weapon.sharp ? 0.55 : 1.2)
		force *= multiplier
	if(support == POISE_ASTARTES)
		// This row is calibrated for a Marine.
		resistance /= 3
	var/list/profile = profiles[max(POISE_FLAK, support)]
	var/i = 2
	while(i < length(forces) && force > forces[i])
		i++
	var/fraction = (force - forces[i-1]) / (forces[i] - forces[i-1])
	var/loss = profile[i-1] + fraction * (profile[i] - profile[i-1])
	if(support == POISE_UNSUPPORTED)
		loss *= 1.2
	return clamp(loss * poise_zone_multiplier(zone, support >= POISE_POWER) / max(0.1, resistance), 0, 100)

/mob/living/proc/physical_impact(force, obj/weapon, obj/item/organ/external/organ)
	if(force <= 0 || stat == DEAD || (status_flags & GODMODE))
		return
	lose_poise(impact_poise_loss(force, impact_support(organ), impact_resistance(), organ?.organ_tag, weapon))

/mob/living/carbon/human/proc/impact_stamina(amount)
	if(stamina <= 10 || stat == DEAD)
		return
	// One entry per tick, only for impacts in the last second.
	LAZYINITLIST(impact_stamina_costs)
	var/budget = 5
	var/first = 1
	var/count = length(impact_stamina_costs)
	for(var/i = 1, i <= count, i += 2)
		if(impact_stamina_costs[i] <= world.time - 1 SECOND)
			first = i + 2
		else
			budget -= impact_stamina_costs[i+1]
	if(first > 1)
		impact_stamina_costs.Cut(1, first)
	amount = min(amount, budget, stamina - 10)
	if(amount <= 0)
		return
	count = length(impact_stamina_costs)
	if(count && impact_stamina_costs[count-1] == world.time)
		impact_stamina_costs[count] += amount
	else
		impact_stamina_costs.Add(world.time, amount)
	adjust_stamina(-amount)
	if(hud_used?.stamina_bar && amount >= 0.5)
		animate(hud_used.stamina_bar, alpha = 150, time = 1)
		animate(alpha = 255, time = 2)

/mob/living/carbon/human/proc/armour_impact(force, absorbed, obj/weapon, obj/item/organ/external/organ, full_block = FALSE)
	if(force <= 0 || stat == DEAD || (status_flags & GODMODE))
		return
	var/support = impact_support(organ)
	var/resistance = impact_resistance()
	lose_poise(impact_poise_loss(force, support, resistance, organ?.organ_tag, weapon))
	if(absorbed <= 0)
		return
	var/transfer = absorbed / max(0.1, resistance)
	if(support >= POISE_POWER)
		transfer *= 0.2
	else if(support == POISE_CARAPACE)
		transfer *= 0.55
	impact_stamina(transfer / 10)
	if(!full_block || !organ || BP_IS_ROBOTIC(organ) || BP_IS_CRYSTAL(organ))
		return
	var/bruise = min(6, transfer * 0.045)
	if(bruise < 0.2)
		return
	// Keep the projectile fully blocked. No penetrating wound or second armour pass.
	organ.createwound(INJURY_TYPE_BRUISE, bruise)
	organ.update_damages()
	if(organ.update_damstate())
		queue_damage_overlay()
	updatehealth()
	SET_BIT(hud_updateflag, HEALTH_HUD)

#undef POISE_UNSUPPORTED
#undef POISE_FLAK
#undef POISE_CARAPACE
#undef POISE_POWER
#undef POISE_ASTARTES
