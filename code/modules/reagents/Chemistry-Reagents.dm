/datum/reagent
	var/name = "Reagent"
	var/description = "A non-descript chemical."
	var/taste_description = "old rotten bandaids"
	var/taste_mult = 1 //how this taste compares to others. Higher values means it is more noticable
	var/datum/reagents/holder = null
	var/reagent_state = SOLID
	var/list/data = null
	var/volume = 0
	var/metabolism = REM // This would be 0.2 normally
	var/ingest_met = 0
	var/touch_met = 0
	var/overdose = 0
	var/is_medicine = FALSE
	var/last_overdose_tick
	var/scannable = 0 // Shows up on health analyzers.
	var/color = "#000000"
	var/color_weight = 1
	var/color_foods = FALSE // If TRUE, this reagent affects the color of food items it's added to
	/// What *percentage* of this is made of *animal* protein (1 is 100%). Used to calculate how it affects skrell
	var/protein_amount = 0
	/// What *percentage* of this is made of sugar
	var/sugar_amount

	var/filter_mod = 1.0	// How effectively the chem can be filtered (i.e. through sleeper dialysis)
							// 1.0 is as fast as the filtration mechanism can handle, 0.0 is unfilterable

	// If TRUE, this reagent transfers changes to its 'color' var when moving to other containers
	// Of note: Mixing two reagents of the same type with this var that have different colors
	// will cause them both to take on the color of the form being added into the holder.
	// i.e. if you add red to blue, all of the reagent turns red and vice-versa.
	var/color_transfer = FALSE

	var/alpha = 255
	var/flags = 0
	var/hidden_from_codex

	var/glass_icon = DRINK_ICON_DEFAULT
	var/glass_name = "something"
	var/glass_desc = "It's a glass of... what, exactly?"
	var/list/glass_special = null // null equivalent to list()

	var/condiment_icon_state
	var/condiment_name
	var/condiment_desc

	// GAS DATA, generic values copied from base XGM datum type.
	var/gas_specific_heat = 20
	var/gas_molar_mass =    0.032
	var/gas_overlay_limit = 0.7
	var/gas_flags =         0
	var/gas_burn_product
	var/gas_overlay = "generic"
	// END GAS DATA

	// Matter state data.
	var/chilling_point
	var/chilling_message = "crackles and freezes!"
	var/chilling_sound = 'sound/effects/bubbles.ogg'
	var/list/chilling_products

	var/list/heating_products
	var/heating_point
	var/heating_message = "begins to boil!"
	var/heating_sound = 'sound/effects/bubbles.ogg'

	var/temperature_multiplier = 1
	var/value = 1

	var/scent //refer to _scent.dm
	var/scent_intensity = /singleton/scent_intensity/normal
	var/scent_descriptor = SCENT_DESC_SMELL
	var/scent_range = 1

	var/should_admin_log = FALSE

	//Fire, hellfire
	var/accelerant_quality = 0
	var/fire_colour = null //In case this reagent would burn a cool different colour

/datum/reagent/New(datum/reagents/holder)
	if(!istype(holder))
		CRASH("Invalid reagents holder: [log_info_line(holder)]")
	src.holder = holder
	..()

/datum/reagent/proc/remove_self(amount) // Shortcut
	if(QDELETED(src)) // In case we remove multiple times without being careful.
		return
	holder.remove_reagent(type, amount)

/datum/reagent/proc/on_leaving_metabolism(mob/parent, metabolism_class)
	return

// This doesn't apply to skin contact - this is for, e.g. extinguishers and sprays. The difference is that reagent is not directly on the mob's skin - it might just be on their clothing.
// Fraction is the portion splashed. Amount retains the full volume for existing contact effects.
/datum/reagent/proc/touch_mob(mob/M, amount, fraction = 1)
	return

/datum/reagent/proc/touch_obj(obj/O, amount) // Acid melting, cleaner cleaning, etc
	return

/datum/reagent/proc/touch_turf(turf/T, amount) // Cleaner cleaning, lube lubbing, etc, all go here
	return

/mob/living/carbon/proc/immune_to_poison()
	return IS_METABOLICALLY_INERT(src)

/mob/living/carbon/human/immune_to_poison()
	return (species.species_flags & SPECIES_FLAG_NO_POISON) || isSynthetic() || ..()

/mob/living/carbon/proc/chemical_tolerance()
	return skillset ? 1 + max(0, get_attribute(SKILL_VIGOR) - 10) / 20 : 1

/mob/living/carbon/human/chemical_tolerance()
	return ..() * (1 + oolitic_filtration())

/mob/living/carbon/proc/overdose_capacity()
	return chemical_tolerance() * mob_size / MOB_MEDIUM

// Combine stimulants before applying resistance so splitting a dose gives no advantage.
/mob/living/carbon/proc/chemical_pulse()
	var/pressure = chem_effects[CE_PULSE]
	if(pressure <= 2)
		return pressure
	return 2 + round((pressure - 2) / max(1, overdose_capacity()))

// Effective doses already account for size unless the therapeutic effect ignores it.
/datum/reagent/proc/toxic_dose(mob/living/carbon/M)
	var/size = (flags & IGNORE_MOB_SIZE) ? M.mob_size / MOB_MEDIUM : 1
	return M.chem_doses[type] / (size * M.chemical_tolerance())

/mob/living/carbon/proc/get_oral_medicine(reagent_type)
	var/datum/reagents/ingested = get_ingested_reagents()
	// Without a stomach this may return the skin or blood holder.
	if(ingested && ingested != touching && ingested != bloodstr)
		return ingested.get_reagent(reagent_type)

/datum/reagent/proc/on_mob_life(mob/living/carbon/M, location) // Currently, on_mob_life is called on carbons. Any interaction with non-carbon mobs (lube) will need to be done in touch_mob.
	if(QDELETED(src))
		return // Something else removed us.
	if(!istype(M))
		return
	if(!(flags & AFFECTS_DEAD) && M.stat == DEAD && (world.time - M.timeofdeath > 150))
		return
	if(overdose && location != CHEM_TOUCH && !M.immune_to_poison())
		var/capacity = M.overdose_capacity()
		var/total = volume
		var/datum/reagent/oral
		// Blood is processed first. Count the same drug in both holders once.
		if(is_medicine && location == CHEM_BLOOD)
			oral = M.get_oral_medicine(type)
			if(oral)
				total += oral.volume
		if(location == CHEM_INGEST && last_overdose_tick == world.time)
			last_overdose_tick = null
		else if(total > overdose * capacity)
			if(oral)
				oral.last_overdose_tick = world.time
			overdose(M, total / capacity)

	//determine the metabolism rate
	var/removed = metabolism
	if(ingest_met && (location == CHEM_INGEST))
		removed = ingest_met
	if(touch_met && (location == CHEM_TOUCH))
		removed = touch_met
	removed = M.get_adjusted_metabolism(removed)
	removed = min(removed, volume)

	//adjust effective amounts - removed, dose, and max_dose - for mob size
	var/effective = removed
	if(!(flags & IGNORE_MOB_SIZE) && location != CHEM_TOUCH)
		effective *= (MOB_MEDIUM/M.mob_size)

	if(location != CHEM_TOUCH && istype(src, /datum/reagent/toxin) && M.immune_to_poison())
		remove_self(removed)
		return
	M.chem_doses[type] = M.chem_doses[type] + effective
	if(effective >= (metabolism * 0.1) || effective >= 0.1) // If there's too little chemical, don't affect the mob, just remove it
		switch(location)
			if(CHEM_BLOOD)
				affect_blood(M, effective)
			if(CHEM_INGEST)
				affect_ingest(M, effective)
				if(ishuman(M) && (istype(src, /datum/reagent/drink/coffee) || istype(src, /datum/reagent/drink/decafcoffee) || istype(src, /datum/reagent/drink/tea) || (istype(src, /datum/reagent/ethanol) && type != /datum/reagent/ethanol)))
					var/mob/living/carbon/human/H = M
					H.adjust_sanity(effective * 0.75)
			if(CHEM_TOUCH)
				affect_touch(M, effective)

	if(volume)
		remove_self(removed)

// A remedy can treat several wounds or organs in the same pass.
/mob/living/carbon
	var/oral_healing_remaining = 1
	var/secondary_oral_healing_remaining = 0.5
	var/last_oral_healing
	var/primary_oral_remedy
	var/secondary_oral_remedy

/datum/reagent
	var/bypass_oral_healing_cap = FALSE // Reserved for archeotech medicines.

/datum/reagent/proc/limited_oral_healing()
	var/datum/reagents/metabolism/pool = holder
	return !bypass_oral_healing_cap && istype(pool) && pool.metabolism_class == CHEM_INGEST

/datum/reagent/proc/medicine_healing(mob/living/carbon/M, amount, damage)
	if(!limited_oral_healing())
		return amount
	if(amount <= 0 || damage <= 0)
		return 0
	if(isnull(M.last_oral_healing) || M.last_oral_healing != world.time)
		var/refill = (world.time - M.last_oral_healing) / (5 SECONDS)
		M.oral_healing_remaining = min(1, M.oral_healing_remaining + refill)
		M.secondary_oral_healing_remaining = min(0.5, M.secondary_oral_healing_remaining + refill * 0.5)
		M.last_oral_healing = world.time
		M.primary_oral_remedy = type
		M.secondary_oral_remedy = null

	if(type == M.primary_oral_remedy)
		var/healing = min(M.oral_healing_remaining, amount, damage)
		M.oral_healing_remaining -= healing
		return healing

	if(!M.secondary_oral_remedy)
		M.secondary_oral_remedy = type
	if(type != M.secondary_oral_remedy)
		return 0
	var/secondary_healing = min(M.secondary_oral_healing_remaining, amount * 0.5, damage)
	M.secondary_oral_healing_remaining -= secondary_healing
	return secondary_healing

/datum/reagent/proc/heal_wounds(mob/living/carbon/M, brute, burn, affect_robo = FALSE)
	if(limited_oral_healing())
		if(!affect_robo)
			brute = min(brute, M.getBruteLoss())
			burn = min(burn, M.getFireLoss())
		var/total = brute + burn
		if(total <= 0)
			return
		var/share = medicine_healing(M, total, total) / total
		if(!share)
			return
		brute *= share
		burn *= share
	M.heal_organ_damage(brute, burn, affect_robo)

/datum/reagent/proc/affect_blood(mob/living/carbon/M, removed)
	return

/datum/reagent/proc/affect_ingest(mob/living/carbon/M, removed)
	if (IS_METABOLICALLY_INERT(M))
		return

	if (protein_amount)
		handle_protein(M, src)
	if (sugar_amount)
		handle_sugar(M, src)
	affect_blood(M, removed * 0.5)

/datum/reagent/proc/affect_touch(mob/living/carbon/M, removed)
	return

/datum/reagent/proc/overdose(mob/living/carbon/M, total) // Overdose effect. Doesn't happen instantly.
	M.add_chemical_effect(CE_TOXIN, 1)
	M.adjustToxLoss(REM, is_medicine)
	return

/datum/reagent/proc/initialize_data(newdata) // Called when the reagent is created.
	if(!isnull(newdata))
		data = newdata
	return

/datum/reagent/proc/mix_data(newdata, newamount) // You have a reagent with data, and new reagent with its own data get added, how do you deal with that?
	return

/datum/reagent/proc/get_data() // Just in case you have a reagent that handles data differently.
	if(data && istype(data, /list))
		return data.Copy()
	else if(data)
		return data
	return null

/datum/reagent/Destroy() // This should only be called by the holder, so it's already handled clearing its references
	holder = null
	. = ..()

/datum/reagent/proc/ex_act(obj/item/reagent_containers/holder, severity)
	return

/* DEPRECATED - TODO: REMOVE EVERYWHERE */

/datum/reagent/proc/reaction_turf(turf/target)
	touch_turf(target)

/datum/reagent/proc/reaction_obj(obj/target)
	touch_obj(target)

/datum/reagent/proc/reaction_mob(mob/target)
	touch_mob(target)

/datum/reagent/proc/custom_temperature_effects(temperature)
