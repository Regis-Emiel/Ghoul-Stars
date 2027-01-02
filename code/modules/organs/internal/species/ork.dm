/obj/item/organ/internal/heart/ork
	name = "Ork heart"
	max_damage = 70
	bleed_multiplier = 0.75

/obj/item/organ/internal/heart/ork/digestive
	name = "Ork digestive heart"
	desc = "A second, thick-walled heart. Its lining draws nutrients from the blood."
	organ_tag = BP_SECONDARY_HEART
	parent_organ = BP_GROIN
	pump_efficiency = 0.85
	relative_size = 10
	max_damage = 60
	var/next_wound_repair = 0

/obj/item/organ/internal/heart/ork/digestive/Process()
	..()
	if(!owner || owner.stat == DEAD || owner.InStasis() || !is_working() || owner.nutrition < 200 || !owner.should_have_organ(organ_tag))
		return
	// Supplement the liver's normal blood production while fed.
	var/restored = owner.regenerate_blood(0.15)
	if(restored)
		owner.adjust_nutrition(-restored)
	if(world.time >= next_wound_repair && owner.nutrition >= 200 && !owner.chem_effects[CE_TOXIN])
		next_wound_repair = world.time + 5 SECONDS
		repair_wound()

// A burst across several limbs still gets one repair every five seconds.
/obj/item/organ/internal/heart/ork/digestive/proc/repair_wound()
	if(owner.physical_trauma >= TRAUMA_CRITICAL)
		return
	var/datum/wound/target
	for(var/obj/item/organ/external/E in owner.organs)
		if(!length(E.wounds) || E.is_stump() || BP_IS_ROBOTIC(E) || BP_IS_CRYSTAL(E) || (E.status & (ORGAN_DEAD | ORGAN_CUT_AWAY)))
			continue
		if(!(E.limb_flags & ORGAN_FLAG_HEALS_OVERKILL) && (E.brute_ratio >= 100 || E.burn_ratio >= 100))
			continue
		for(var/datum/wound/W in E.wounds)
			if(W.parent_organ != E || W.damage <= 0 || W.created + 5 SECONDS > world.time || LAZYLEN(W.embedded_objects) || !W.autoheal_cutoff)
				continue
			if(istype(W, /datum/wound/lost_limb))
				continue
			var/limit = W.damage_type == INJURY_TYPE_BURN ? 25 : 40
			if(W.wound_damage() <= limit && (!target || W.wound_damage() > target.wound_damage()))
				target = W
	if(!target)
		return
	var/amount = target.damage_type == INJURY_TYPE_BURN ? 1 : 2
	var/healed = amount - target.heal_damage(amount)
	if(healed <= 0)
		return
	owner.adjust_nutrition(-healed)
	var/obj/item/organ/external/limb = target.parent_organ
	limb.update_damages()
	owner.updatehealth()
	if(limb.update_damstate())
		owner.UpdateDamageIcon(1)

/obj/item/organ/internal/stomach/ork/metabolize()
	if(!owner || !is_usable())
		return
	var/before = owner.nutrition
	..()
	if(!owner || owner.nutrition <= before)
		return
	var/obj/item/organ/internal/heart/ork/digestive/heart = owner.internal_organs_by_name[BP_SECONDARY_HEART]
	if(istype(heart) && heart.is_working() && owner.should_have_organ(BP_SECONDARY_HEART))
		owner.adjust_nutrition((owner.nutrition - before) * 0.25)

/obj/item/organ/internal/lungs/ork
	name = "Ork lungs"
	min_bruised_damage = 35
	max_damage = 100
	damage_reduction = 0.6

/obj/item/organ/internal/lungs/ork/handle_breath(datum/gas_mixture/breath, forced)
	// Vacuum supplies an empty mixture. A missed breath supplies null.
	if(owner && breath && !breath.total_moles && is_usable())
		last_int_pressure = null
		last_ext_pressure = null
		last_successful_breath = world.time
		breath_fail_ratio = 0
		owner.oxygen_alert = 0
		owner.adjustOxyLoss(-5)
		return FALSE
	return ..()

/obj/item/organ/internal/liver/ork
	name = "Ork liver"
	max_damage = 100
	damage_reduction = 0.6

/obj/item/organ/internal/kidneys/ork
	name = "Ork kidneys"
	max_damage = 90
	damage_reduction = 0.6

/obj/item/organ/internal/stomach/ork
	name = "Ork stomach"
	max_damage = 60
	damage_reduction = 0.6
