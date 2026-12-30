// Vanderlin's round colours are confined to glass, so other chemistry keeps its own palette.
/datum/reagent
	var/random_reagent_color = FALSE
	var/identify_difficulty

/datum/reagent/proc/bottle_colour()
	if(!is_medicine && !random_reagent_color)
		return color
	var/static/list/chemical_colors = list()
	if(!chemical_colors[type])
		chemical_colors[type] = get_random_colour()
	return chemical_colors[type]

/datum/reagent/water
	identify_difficulty = SKILL_BASIC

/datum/reagent/sugar
	identify_difficulty = SKILL_BASIC

/datum/reagent/toxin
	random_reagent_color = TRUE
	identify_difficulty = SKILL_MASTER

/datum/reagent/toxin/denatured
	identify_difficulty = SKILL_EXPERIENCED

/datum/reagent/toxin/plantbgone
	identify_difficulty = SKILL_EXPERIENCED

/datum/reagent/toxin/fertilizer
	random_reagent_color = FALSE
	identify_difficulty = SKILL_TRAINED

/datum/reagent/toxin/hair_remover
	random_reagent_color = FALSE
	identify_difficulty = SKILL_TRAINED

/datum/reagent/lexorin
	random_reagent_color = TRUE
	identify_difficulty = SKILL_MASTER

/datum/reagent/mutagen
	random_reagent_color = TRUE
	identify_difficulty = SKILL_EXPERIENCED

/datum/reagent/soporific
	random_reagent_color = TRUE
	identify_difficulty = SKILL_EXPERIENCED

/datum/reagent/chloralhydrate
	random_reagent_color = TRUE
	identify_difficulty = SKILL_EXPERIENCED

/datum/reagent/vecuronium_bromide
	random_reagent_color = TRUE
	identify_difficulty = SKILL_MASTER

/datum/reagent/impedrezene
	random_reagent_color = TRUE
	identify_difficulty = SKILL_MASTER

/datum/reagent/drugs/mindbreaker
	random_reagent_color = TRUE
	identify_difficulty = SKILL_MASTER

/datum/reagent/drugs/hextro
	random_reagent_color = TRUE
	identify_difficulty = SKILL_MASTER

/datum/reagent/plague_culture
	random_reagent_color = TRUE
	identify_difficulty = SKILL_MASTER

/datum/reagent/plague_culture/cold
	random_reagent_color = FALSE
	identify_difficulty = SKILL_EXPERIENCED

/mob/living/carbon/human
	var/list/recognised_plagues

/datum/reagent/proc/recognised_in_bottle(mob/living/carbon/human/H, skill)
	var/required = identify_difficulty || (is_medicine ? SKILL_EXPERIENCED : SKILL_TRAINED)
	if(required == SKILL_MASTER && holder?.total_volume)
		return skill >= SKILL_EXPERIENCED && volume >= (required - skill) * holder.total_volume
	return skill >= required

/datum/reagent/plague_culture/recognised_in_bottle(mob/living/carbon/human/H, skill)
	if(!istype(H) || skill < identify_difficulty || !..())
		return FALSE
	if(kind == /datum/plague/cold)
		return TRUE
	// Decanting the same culture or examining it again shouldn't give another roll.
	if(isnull(H.recognised_plagues?[type]))
		LAZYSET(H.recognised_plagues, type, prob(50))
	return H.recognised_plagues[type]

/obj/item/reagent_containers/proc/identify_by_sight(mob/user)
	var/skill = user.get_scaled_skill(SKILL_CHEMISTRY)
	if(lab_bottle)
		skill = max(skill, user.get_scaled_skill(SKILL_MEDICAL))
	var/precision = clamp(5 - round((RANK_SCORE(skill) - RANK_SCORE(SKILL_MASTER)) / 3), 1, 5)
	var/list/known = list()
	var/unknown = FALSE
	for(var/datum/reagent/R in reagents.reagent_list)
		// Glass can reveal a familiar reagent before the amount is clear.
		var/estimate = skill >= SKILL_EXPERIENCED && (R.scannable || R.volume >= (SKILL_MASTER - skill) * reagents.total_volume)
		if((!lab_bottle && !estimate) || !R.recognised_in_bottle(user, skill))
			unknown = TRUE
			continue
		var/amount = estimate ? round(R.volume, precision) : 0
		known += amount ? "[R.name] ([amount])" : R.name
	if(!length(known))
		return "You can't tell what it is."
	return "You recognise [english_list(known)].[unknown ? " There is something else in the mixture." : ""]"

/obj/item/reagent_containers/glass/Initialize()
	. = ..()
	if(lab_bottle)
		roll_spawn_icon()

/obj/item/reagent_containers/glass/roll_spawn_icon()
	if(icon != initial(icon) || icon_state != initial(icon_state))
		return
	if(icon != 'icons/obj/chemical_storage.dmi' && icon != 'icons/map_project/port/lab_glass.dmi')
		return
	icon = 'icons/map_project/port/lab_glass.dmi'
	icon_state = "clear_bottle[rand(1,4)]"
	update_icon()

/obj/item/reagent_containers/glass/proc/draw_lab_bottle()
	if(icon != 'icons/map_project/port/lab_glass.dmi')
		return FALSE
	ClearOverlays()
	underlays.Cut()
	if(reagents?.total_volume)
		var/percent = round(100 * reagents.total_volume / volume)
		var/level = 10
		switch(percent)
			if(25 to 49)
				level = 25
			if(50 to 74)
				level = 50
			if(75 to 99)
				level = 75
			if(100 to INFINITY)
				level = 100
		var/image/liquid = image(icon = icon, icon_state = "[icon_state][level]")
		liquid.color = reagents.get_color(TRUE)
		underlays += liquid
	if(!is_open_container())
		AddOverlays(image(icon = icon, icon_state = "[icon_state]cork"))
	return TRUE
