#define PLAGUE_DOSE 5

/datum/reagent/plague_culture
	name = "plague culture"
	description = "A cloudy liquid with a sour smell."
	taste_description = "sour milk"
	reagent_state = LIQUID
	hidden_from_codex = TRUE
	var/kind

/datum/reagent/plague_culture/rot
	name = "Nurgle's Rot"
	color = "#a5bb38"
	kind = /datum/plague/rot

/datum/reagent/plague_culture/blight
	name = "Death Blight"
	color = "#bb5627"
	kind = /datum/plague/blight

/datum/reagent/plague_culture/tears
	name = "Tears"
	color = "#c2edfa"
	kind = /datum/plague/tears

/datum/reagent/plague_culture/cold
	name = "cold culture"
	color = "#b4caba"
	kind = /datum/plague/cold

// Count actual units across bites, independently of body size and metabolism.
/datum/reagent/plague_culture/on_mob_life(mob/living/carbon/human/H, location)
	if(kind && istype(H) && location == CHEM_INGEST)
		H.swallow_culture(kind, volume)
	remove_self(volume)

/mob/living/carbon/human/proc/swallow_culture(kind, amount)
	var/list/portion = swallowed_cultures?[kind]
	if(!portion || world.time >= portion[2])
		portion = list(0, world.time + 1 MINUTE)
		LAZYSET(swallowed_cultures, kind, portion)
	portion[1] += amount
	if(portion[1] + 0.0001 < PLAGUE_DOSE)
		return FALSE
	LAZYREMOVE(swallowed_cultures, kind)
	return try_plague(kind)

/obj/item/reagent_containers/glass/plague_vessel
	name = "glass bottle"
	lab_bottle = TRUE
	desc = "A thick glass bottle with a narrow neck."
	icon = 'icons/map_project/port/lab_glass.dmi'
	icon_state = "clear_bottle1"
	item_state = "beaker"
	volume = 10
	amount_per_transfer_from_this = PLAGUE_DOSE
	possible_transfer_amounts = "5;10"
	matter = list(MATERIAL_GLASS = 500)

/obj/item/reagent_containers/glass/plague_vessel/Initialize(mapload, kind)
	. = ..()
	if(kind)
		for(var/datum/reagent/plague_culture/R as anything in subtypesof(/datum/reagent/plague_culture))
			if(initial(R.kind) == kind)
				reagents.add_reagent(R, volume)
				break

/obj/item/reagent_containers/glass/plague_vessel/on_reagent_change()
	update_icon()

/obj/item/reagent_containers/glass/plague_vessel/on_update_icon()
	draw_lab_bottle()

/obj/item/reagent_containers/glass/plague_vessel/examine(mob/user, distance)
	. = ..()
	if(distance <= 2 && reagents.total_volume && ishuman(user))
		var/datum/reagent/plague_culture/R = locate() in reagents.reagent_list
		if(!R || !R.recognised_in_bottle(user, max(user.get_scaled_skill(SKILL_MEDICAL), user.get_scaled_skill(SKILL_CHEMISTRY))))
			return
		to_chat(user, SPAN_NOTICE("A full dose is five units. You can pour it into food, feed it to someone or throw the bottle at them."))

// Sliceable food otherwise tries to hide small items inside it.
/obj/item/reagent_containers/glass/plague_vessel/use_before(atom/target, mob/user, click_params)
	if(istype(target, /obj/item/reagent_containers/food))
		if(!is_open_container())
			to_chat(user, SPAN_NOTICE("Open the bottle first."))
			return TRUE
		return standard_pour_into(user, target)
	return ..()

/obj/item/reagent_containers/glass/plague_vessel/throw_impact(atom/hit_atom)
	if(QDELETED(src))
		return
	var/mob/living/carbon/human/H = hit_atom
	if(istype(H))
		for(var/datum/reagent/plague_culture/R in reagents.reagent_list)
			if(R.kind && R.volume >= PLAGUE_DOSE)
				H.try_plague(R.kind)
	playsound(loc, pick(GLOB.shatter_sound), 70)
	visible_message(SPAN_WARNING("[src] shatters against [hit_atom]!"))
	reagents.splash(hit_atom, reagents.total_volume)
	new /obj/item/material/shard(get_turf(src))
	qdel(src)

/obj/item/reagent_containers/proc/bomb_culture()
	for(var/datum/reagent/plague_culture/R in reagents?.reagent_list)
		if(R.kind && R.volume >= PLAGUE_DOSE)
			return R
	return null

#undef PLAGUE_DOSE
