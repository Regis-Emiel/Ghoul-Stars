/datum/reagent/biofuel
	name = "Biofuel"
	description = "Dark oil reclaimed from organic matter."
	color = "#876123"
	reagent_state = LIQUID

/datum/reagent/imperial_soylent
	name = "Imperial Soylent"
	description = "A grey suspension of rendered human tissue."
	color = "#ADA795"
	reagent_state = LIQUID

/obj/item/reagent_containers/food/snacks/corpse_starch
	name = "corpse starch ration"
	desc = "A pressed block of grey starch."
	icon_state = "soylent_green"
	color = "#C2B499"
	nutriment_amt = 10
	nutriment_desc = list("chalk" = 2, "stale fat" = 1)
	bitesize = 2

/obj/machinery/chemical_dispenser/proc/fuel_cost(reagent)
	if(spawn_cartridges)
		return 4
	switch(reagent)
		if(/datum/reagent/sugar)
			return 12
		if(/datum/reagent/ethanol, /datum/reagent/radium, /datum/reagent/tungsten, /datum/reagent/mercury)
			return 4
		if(/datum/reagent/acid, /datum/reagent/acid/hydrochloric, /datum/reagent/hydrazine, /datum/reagent/acetone, /datum/reagent/lithium)
			return 2
	return 1

/obj/machinery/chemical_dispenser/proc/has_feed_vessel()
	return formulae && anchored && operable() && !QDELETED(container) && container.loc == src && container.is_open_container() && container.reagents

/obj/machinery/chemical_dispenser/proc/synthesise(label, units)
	if(!has_feed_vessel() || !istext(label) || !formulae[label] || !isnum(units))
		return 0
	var/reagent = formulae[label]
	var/cost = fuel_cost(reagent)
	units = min(units, 120, container.reagents.get_free_space(), floor(biofuel / cost))
	if(units <= 0)
		return 0
	biofuel -= units * cost
	if(!container.reagents.add_reagent(reagent, units))
		biofuel += units * cost
		return 0
	if(synthesis_power)
		use_power_oneoff(synthesis_power * units)
	return units

/obj/machinery/chemical_dispenser/proc/refill_reserves()
	if(!has_feed_vessel())
		return FALSE
	var/datum/reagents/R = container.reagents
	var/loaded = FALSE
	for(var/datum/reagent/A in R.reagent_list.Copy())
		if(QDELETED(A))
			continue
		var/soy = A.type == /datum/reagent/imperial_soylent
		if(soy && !accepts_soylent)
			continue
		var/rate = 1
		if(A.type == /datum/reagent/fuel)
			rate = 3
		else if(istype(A, /datum/reagent/nutriment))
			rate = 0.1
		else if(!soy && A.type != /datum/reagent/biofuel)
			continue
		var/take = min(A.volume, (reserve_limit - (soy ? soylent : biofuel)) / rate)
		if(take <= 0 || !R.remove_reagent(A.type, take))
			continue
		if(soy)
			soylent += take
		else
			biofuel += take * rate
		loaded = TRUE
	return loaded

/obj/machinery/chemical_dispenser/proc/print_starch()
	if(!accepts_soylent || !formulae || !anchored || !operable() || soylent < 18 || biofuel < 2)
		return FALSE
	soylent -= 18
	biofuel -= 2
	use_power_oneoff(250)
	return new /obj/item/reagent_containers/food/snacks/corpse_starch(get_turf(src))

/obj/item/plant_cuttings
	name = "plant cuttings"
	desc = "A handful of cut stalks and leaves."
	icon = 'icons/obj/flora/hydroponics_products.dmi'
	icon_state = "ambrosia-product"
	color = "#729653"
	w_class = ITEM_SIZE_SMALL
	var/fuel_yield = 8

/obj/item/plant_cuttings/maw
	name = "toothed petals"
	desc = "Thick, fleshy petals lined with small teeth."
	fuel_yield = 16

/obj/item/plant_cuttings/vine
	name = "severed tendrils"
	desc = "A knot of muscular tendrils."
	icon_state = "nettles-product"
	fuel_yield = 14

/obj/item/plant_cuttings/spores
	name = "spore sacs"
	desc = "Clusters of thin-walled sacs full of spores."
	icon_state = "mushroom4-product"
	fuel_yield = 12

/obj/machinery/biomass_reclaimer
	name = "biomass reclaimer"
	desc = "A toothed hopper feeds a pair of sealed rendering vats."
	icon = 'icons/obj/machines/biogenerator.dmi'
	icon_state = "biogen"
	density = TRUE
	anchored = TRUE
	idle_power_usage = 40
	obj_flags = OBJ_FLAG_ANCHORABLE | OBJ_FLAG_ROTATABLE | OBJ_FLAG_CAN_TABLE
	var/biofuel = 0
	var/soylent = 0
	var/produces_soylent = TRUE
	var/reserve_limit = 2000

/obj/machinery/biomass_reclaimer/on_update_icon()
	ClearOverlays()
	if(is_powered())
		AddOverlays("biogen_lights")
		AddOverlays(emissive_appearance(icon, "biogen_lights"))
	if(biofuel || soylent)
		AddOverlays("biogen_stand")

/obj/machinery/biomass_reclaimer/examine(mob/user)
	. = ..()
	if(!produces_soylent)
		to_chat(user, "The vat holds [biofuel] of [reserve_limit] units of biofuel. Use an open beaker to draw fuel. Feeding a corpse into the hopper destroys it permanently.")
		return
	to_chat(user, "The gauges read [biofuel] units of biofuel and [soylent] of Imperial Soylent. Each vat holds [reserve_limit].")
	to_chat(user, "Feed it meat, detached organic organs, cuttings or harvested crops. Insert a botanical satchel to process its produce. Drag nearby guts onto the hopper for biofuel.")
	to_chat(user, "Dragging a corpse onto the hopper and confirming will destroy it permanently. Only human corpses yield Imperial Soylent. Use an open beaker to draw from a vat.")

/obj/machinery/biomass_reclaimer/proc/fuel_value(obj/item/I)
	if(istype(I, /obj/item/reagent_containers/food/snacks/fish))
		return 12
	if(istype(I, /obj/item/plant_cuttings))
		var/obj/item/plant_cuttings/P = I
		return P.fuel_yield
	if(istype(I, /obj/item/organ))
		var/obj/item/organ/O = I
		if(O.owner || BP_IS_ROBOTIC(O) || BP_IS_CRYSTAL(O) || istype(O, /obj/item/organ/internal/brain))
			return 0
		return istype(O, /obj/item/organ/external) ? 40 : 25
	if(istype(I, /obj/item/reagent_containers/food/snacks/grown) || istype(I, /obj/item/reagent_containers/food/snacks/tomatomeat) || istype(I, /obj/item/reagent_containers/food/snacks/hugemushroomslice))
		return 8
	var/static/list/meats = list(
		/obj/item/reagent_containers/food/snacks/meat,
		/obj/item/reagent_containers/food/snacks/shellfish,
		/obj/item/reagent_containers/food/snacks/xenomeat,
		/obj/item/reagent_containers/food/snacks/bearmeat,
		/obj/item/reagent_containers/food/snacks/organ,
		/obj/item/reagent_containers/food/snacks/spider
	)
	if(is_type_in_list(I, meats))
		return 15
	return 0

/obj/machinery/biomass_reclaimer/proc/draw_product(obj/item/reagent_containers/glass/B, soy)
	if(!anchored || !operable() || QDELETED(B) || !B.is_open_container())
		return 0
	var/units = min(soy ? soylent : biofuel, B.reagents.get_free_space())
	if(units <= 0 || !B.reagents.add_reagent(soy ? /datum/reagent/imperial_soylent : /datum/reagent/biofuel, units))
		return 0
	if(soy)
		soylent -= units
	else
		biofuel -= units
	update_icon()
	return units

/obj/machinery/biomass_reclaimer/proc/reclaim(atom/movable/material, yield)
	biofuel += yield
	use_power_oneoff(100)
	qdel(material)


/obj/machinery/biomass_reclaimer/use_tool(obj/item/W, mob/living/user, list/click_params)
	if(!anchored || !operable())
		return ..()
	if(istype(W, /obj/item/reagent_containers/glass))
		var/choice = "Biofuel"
		if(produces_soylent)
			choice = input(user, "Biofuel [biofuel], Imperial Soylent [soylent].", "Draw from vat") as null|anything in list("Biofuel", "Imperial Soylent")
		if(choice && !QDELETED(src) && user.use_sanity_check(src, W) && W.loc == user && !draw_product(W, choice == "Imperial Soylent"))
			to_chat(user, SPAN_WARNING("Check the power, vat level and beaker."))
		return TRUE
	if(istype(W, /obj/item/storage/plants) && W.loc == user)
		var/obj/item/storage/plants/bag = W
		var/total = 0
		for(var/obj/item/reagent_containers/food/snacks/grown/crop in bag.contents.Copy())
			var/units = fuel_value(crop)
			if(biofuel + units > reserve_limit)
				to_chat(user, SPAN_WARNING("Drain some biofuel first."))
				break
			if(units && bag.remove_from_storage(crop, src, TRUE))
				reclaim(crop, units)
				total += units
		if(total)
			bag.finish_bulk_removal()
			update_icon()
			to_chat(user, SPAN_NOTICE("The reclaimer yields [total] units of biofuel."))
		return TRUE
	var/yield = fuel_value(W)
	if(!yield)
		return ..()
	if(biofuel + yield > reserve_limit)
		to_chat(user, SPAN_WARNING("Drain some biofuel first."))
		return TRUE
	if(W.loc == user && user.unEquip(W, src))
		reclaim(W, yield)
		update_icon()
		to_chat(user, SPAN_NOTICE("The reclaimer yields [yield] units of biofuel."))
	return TRUE

/obj/machinery/biomass_reclaimer/proc/body_yield(mob/living/body)
	if(QDELETED(body) || body.stat != DEAD || !isturf(body.loc) || body.buckled || body.isSynthetic())
		return 0
	if(ishuman(body))
		return 200
	if(istype(body, /mob/living/simple_animal))
		var/mob/living/simple_animal/A = body
		if(ispath(A.meat_type, /obj/item/reagent_containers/food/snacks) && A.meat_amount > 0 && !A.anchored)
			return min(90, 10 * A.meat_amount)
	return 0

/obj/machinery/biomass_reclaimer/proc/render_body(mob/living/body, mob/living/user)
	if(QDELETED(body) || !anchored || !operable() || !user.Adjacent(src) || !user.Adjacent(body) || !body.Adjacent(src))
		return FALSE
	var/yield = body_yield(body)
	if(!yield)
		return FALSE
	var/soy = 0
	if(ishuman(body))
		var/mob/living/carbon/human/remains = body
		if(produces_soylent && (remains.species.name in HUMAN_SPECIES))
			soy = 180
	if(biofuel + yield > reserve_limit || soylent + soy > reserve_limit)
		to_chat(user, SPAN_WARNING("Drain the vats first."))
		return FALSE
	if(ishuman(body))
		var/mob/living/carbon/human/H = body
		for(var/obj/item/I in H.get_equipped_items(TRUE))
			if(I.loc == H)
				H.drop_from_inventory(I, get_turf(src))
	biofuel += yield
	soylent += soy
	use_power_oneoff(1000)
	user.visible_message(SPAN_DANGER("[user] feeds [body] into the reclaimer."))
	body.ghostize()
	qdel(body)
	update_icon()
	return TRUE

/obj/machinery/biomass_reclaimer/MouseDrop_T(atom/movable/dropped, mob/living/user)
	if(!istype(user) || QDELETED(dropped) || !CanMouseDrop(dropped, user) || !anchored || !operable())
		return
	if(istype(dropped, /obj/decal/cleanable/blood/gibs))
		if(istype(dropped, /obj/decal/cleanable/blood/gibs/robot) || !isturf(dropped.loc) || !dropped.Adjacent(src))
			return
		var/units = 15
		if(biofuel + units > reserve_limit)
			to_chat(user, SPAN_WARNING("Drain some biofuel first."))
			return
		reclaim(dropped, units)
		update_icon()
		to_chat(user, SPAN_NOTICE("The reclaimer yields [units] units of biofuel."))
		return TRUE
	var/mob/living/body = dropped
	if(!istype(body) || !body_yield(body))
		return
	if(!body.Adjacent(src))
		to_chat(user, SPAN_WARNING("Move the body beside the hopper first."))
		return
	if(alert(user, "Rendering [body] will destroy the body permanently.", "Biomass reclaimer", "Cancel", "Render") != "Render")
		return
	if(QDELETED(src) || QDELETED(body) || !CanMouseDrop(body, user) || !body_yield(body))
		return
	user.visible_message(SPAN_WARNING("[user] starts feeding [body] into the reclaimer."))
	if(do_after(user, 6 SECONDS, src, DO_PUBLIC_UNIQUE) && !QDELETED(src) && !QDELETED(body) && CanMouseDrop(body, user))
		render_body(body, user)
