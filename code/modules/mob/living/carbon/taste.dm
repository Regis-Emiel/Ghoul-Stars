
/mob/living/carbon/proc/ingest(datum/reagents/from, datum/reagents/target, amount = 1, multiplier = 1, copy = 0) //we kind of 'sneak' a proc in here for ingesting stuff so we can play with it.
	if(last_taste_time + 50 < world.time)
		var/datum/reagents/temp = new(amount, GLOB.temp_reagents_holder) //temporary holder used to analyse what gets transfered.
		from.trans_to_holder(temp, amount, multiplier, 1)

		var/text_output = temp.generate_taste_message(src)
		if(text_output != last_taste_text || last_taste_time + 100 < world.time) //We dont want to spam the same message over and over again at the person. Give it a bit of a buffer.
			to_chat(src, SPAN_NOTICE("You can taste [text_output]."))//no taste means there are too many tastes and not enough flavor.

			last_taste_time = world.time
			last_taste_text = text_output
	return from.trans_to_holder(target,amount,multiplier,copy) //complete transfer

/mob/living/carbon/human
	var/meal_until = 0
	var/drink_until = 0

/mob/living/carbon/human/ingest(datum/reagents/from, datum/reagents/target, amount = 1, multiplier = 1, copy = 0)
	if(copy || !target || target == touching || stat == DEAD || isSynthetic() || IS_METABOLICALLY_INERT(src))
		return ..()

	var/obj/item/reagent_containers/food/snacks/food = from.my_atom
	var/obj/item/material/kitchen/utensil/spoon = from.my_atom
	if(istype(food) || istype(spoon))
		. = ..()
		if(. && !from.total_volume)
			var/meal_time = istype(food) ? food.meal_duration : spoon.meal_duration
			if(istype(spoon))
				spoon.meal_duration = 0
			if(meal_time)
				meal_until = world.time + meal_time
				set_attribute_modifier("meal", list(SKILL_VIGOR = 1), meal_time)
		return

	// Measure the drink before transfer empties the glass.
	var/datum/reagent/ethanol/drink = from.get_master_reagent()
	if(!istype(drink))
		return ..()
	var/duration
	switch(drink.type)
		if(/datum/reagent/ethanol/martini, /datum/reagent/ethanol/coffee/irishcoffee, /datum/reagent/ethanol/ships_surgeon, /datum/reagent/ethanol/manhattan, /datum/reagent/ethanol/springpunch)
			duration = 30 MINUTES
		if(/datum/reagent/ethanol/specialwhiskey, /datum/reagent/ethanol/llanbrydewhiskey, /datum/reagent/ethanol/tadmorwine, /datum/reagent/ethanol/lunabrandy, /datum/reagent/ethanol/red_mead)
			duration = 60 MINUTES
	var/fraction = drink.volume / from.total_volume
	. = ..()
	if(duration && . * multiplier * fraction >= 5)
		drink_until = world.time + duration
		set_attribute_modifier("alcohol", list(SKILL_WILLPOWER = 1), duration)

/* what this does:
catalogue the 'taste strength' of each one
calculate text size per text.
*/
/datum/reagents/proc/generate_taste_message(mob/living/carbon/taster = null)
	var/minimum_percent = 15
	if(ishuman(taster))
		var/mob/living/carbon/human/H = taster
		minimum_percent = round(15/ (H.isSynthetic() ? TASTE_DULL : H.species.taste_sensitivity))

	var/list/out = list()
	var/list/tastes = list() //descriptor = strength
	if(minimum_percent <= 100)
		for(var/datum/reagent/R in reagent_list)
			if(!R.taste_mult)
				continue
			if(R.type == /datum/reagent/nutriment) //this is ugly but apparently only nutriment (not subtypes) has taste data TODO figure out why
				var/list/taste_data = R.get_data()
				for(var/taste in taste_data)
					if(taste in tastes)
						tastes[taste] += taste_data[taste]
					else
						tastes[taste] = taste_data[taste]
			else
				var/taste_desc = R.taste_description
				var/taste_amount = get_reagent_amount(R.type) * R.taste_mult
				if(R.taste_description in tastes)
					tastes[taste_desc] += taste_amount
				else
					tastes[taste_desc] = taste_amount

		//deal with percentages
		var/total_taste = 0
		for(var/taste_desc in tastes)
			total_taste += tastes[taste_desc]
		for(var/taste_desc in tastes)
			var/percent = tastes[taste_desc]/total_taste * 100
			if(percent < minimum_percent)
				continue
			var/intensity_desc = "a hint of"
			if(percent > minimum_percent * 2 || percent == 100)
				intensity_desc = ""
			else if(percent > minimum_percent * 3)
				intensity_desc = "the strong flavor of"
			if(intensity_desc == "")
				out += "[taste_desc]"
			else
				out += "[intensity_desc] [taste_desc]"

	return english_list(out, "something indescribable")

/mob/living/carbon/proc/get_fullness()
	return nutrition + (reagents.get_reagent_amount(/datum/reagent/nutriment) * 25)
