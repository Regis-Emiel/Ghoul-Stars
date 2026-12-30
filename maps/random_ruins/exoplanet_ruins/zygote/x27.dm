/datum/reagent/x27
	name = "X27"
	description = "A corrosive contaminant in a blood sample."
	color = "#721B20"
	reagent_state = LIQUID
	metabolism = 1
	touch_met = 50
	should_admin_log = TRUE

// Resolve splashes before clothing permeability. The same liquid then reaches CHEM_TOUCH.
/datum/reagent/x27/touch_mob(mob/M, amount, fraction = 1)
	if(isliving(M))
		expose(M, amount * fraction, BP_CHEST)

/datum/reagent/x27/affect_blood(mob/living/carbon/M, removed)
	expose(M, removed, BP_CHEST, TRUE)

/datum/reagent/x27/proc/expose(mob/living/target, dose, zone, internal = FALSE)
	if(dose <= 0 || (target.status_flags & GODMODE))
		return
	var/severity = min(40, dose * 10)
	if(!internal)
		var/list/layers = target.get_armors_by_zone(zone, DAMAGE_BRUTE, DAMAGE_FLAG_BULLET)
		for(var/datum/extension/armor/layer in layers)
			var/obj/item/clothing/gear = layer.holder
			if(!istype(gear) || gear.armor_wear >= gear.armor_durability() || layer.get_value("bullet", FALSE) + layers[layer] <= 0)
				continue
			var/list/wear = list()
			wear[gear] = severity
			commit_armor_wear(wear)
			to_chat(target, SPAN_WARNING("Acid hisses against \the [gear], pitting its surface."))
			return
	target.adjustToxLoss(severity * 0.3)
	severity *= target.adaptation_multiplier("Chemicals")
	if(severity <= 0)
		return
	if(ishuman(target))
		var/mob/living/carbon/human/H = target
		var/obj/item/organ/external/part = H.get_organ(zone) || H.get_organ(BP_CHEST)
		if(part)
			part.take_external_damage(0, severity)
			H.custom_pain(internal ? SPAN_DANGER("Your veins feel like they're on fire!") : SPAN_DANGER("Acid burns into your [part.name]!"), min(100, severity * 18), TRUE, part)
			H.updatehealth()
			return
	target.take_organ_damage(0, severity)
