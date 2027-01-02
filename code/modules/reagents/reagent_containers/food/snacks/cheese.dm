/obj/item/reagent_containers/food/snacks/sliceable/cheesewheel
	abstract_type = /obj/item/reagent_containers/food/snacks/sliceable/cheesewheel
	name = "parent cheese wheel"
	desc = "A wheel of impossible dreams."
	icon_state = "cheesewheel"
	slice_path = /obj/item/reagent_containers/food/snacks/cheesewedge
	slices_num = 5
	filling_color = "#fff700"
	center_of_mass = "x=16;y=10"
	nutriment_amt = 10
	bitesize = 2


/obj/item/reagent_containers/food/snacks/sliceable/cheesewheel/Initialize()
	. = ..()
	reagents.add_reagent(/datum/reagent/nutriment/protein, 10)


/obj/item/reagent_containers/food/snacks/cheesewedge
	abstract_type = /obj/item/reagent_containers/food/snacks/cheesewedge
	name = "cheese wedge"
	desc = "A slice of impossible dreams."
	icon_state = "cheesewedge"
	filling_color = "#fff700"
	bitesize = 2
	center_of_mass = "x=16;y=10"


/obj/item/reagent_containers/food/snacks/cheesewedge/Initialize()
	. = ..()
	if (!reagents.has_reagent(/datum/reagent/nutriment))
		reagents.add_reagent(/datum/reagent/nutriment, 2, nutriment_desc)
	if (!reagents.has_reagent(/datum/reagent/nutriment/protein))
		reagents.add_reagent(/datum/reagent/nutriment/protein, 2)


/obj/item/reagent_containers/food/snacks/sliceable/cheesewheel/fresh
	name = "fresh cheese wheel"
	desc = "A wheel of soft, fresh cheese."
	icon_state = "cheesewheel-fresh"
	filling_color = "#fffddd"
	nutriment_desc = list("mild cheese" = 10)
	slice_path = /obj/item/reagent_containers/food/snacks/cheesewedge/fresh


/obj/item/reagent_containers/food/snacks/cheesewedge/fresh
	name = "fresh cheese wedge"
	desc = "A wedge of soft, fresh cheese."
	icon_state = "cheesewedge-fresh"
	filling_color = "#fffddd"
	nutriment_desc = list("mild cheese" = 10)


/obj/item/reagent_containers/food/snacks/cheesewedge/fresh/Initialize()
	. = ..()



/obj/item/reagent_containers/food/snacks/sliceable/cheesewheel/aged
	icon = 'icons/map_project/port/vanderlin_food.dmi'
	icon_state = "cheesewheel"
	name = "aged cheese wheel"
	desc = "A wheel of firm, sharp cheese."
	filling_color = "#fff700"
	nutriment_desc = list("sharp cheese" = 10)
	slice_path = /obj/item/reagent_containers/food/snacks/cheesewedge/aged
	scent_extension = /datum/extension/scent/cheese_aged


/obj/item/reagent_containers/food/snacks/cheesewedge/aged
	icon = 'icons/map_project/port/vanderlin_food.dmi'
	icon_state = "cheese_wedge"
	name = "aged cheese wedge"
	desc = "A wedge of firm, sharp cheese."
	filling_color = "#fff700"
	nutriment_desc = list("sharp cheese" = 10)
	scent_extension = /datum/extension/scent/cheese_aged


/datum/extension/scent/cheese_aged
	scent = "sharp cheese"
	intensity = /singleton/scent_intensity
	descriptor = SCENT_DESC_ODOR
	range = 2


/datum/microwave_recipe/cheesewheel_aged
	required_reagents = list(
		/datum/reagent/enzyme = 5,
		/datum/reagent/sodiumchloride = 10
	)
	required_items = list(
		/obj/item/reagent_containers/food/snacks/sliceable/cheesewheel
	)
	result_path = /obj/item/reagent_containers/food/snacks/sliceable/cheesewheel/aged


/datum/microwave_recipe/cheesewedge_aged
	required_reagents = list(
		/datum/reagent/enzyme = 1,
		/datum/reagent/sodiumchloride = 2
	)
	required_items = list(
		/obj/item/reagent_containers/food/snacks/cheesewedge
	)
	result_path = /obj/item/reagent_containers/food/snacks/cheesewedge/aged


/obj/item/reagent_containers/food/snacks/sliceable/cheesewheel/blue
	icon = 'icons/map_project/port/vanderlin_food.dmi'
	icon_state = "blue_cheese"
	name = "blue cheese wheel"
	desc = "A wheel of intense blue cheese."
	filling_color = "#9eee86"
	nutriment_desc = list("funky cheese" = 10)
	slice_path = /obj/item/reagent_containers/food/snacks/cheesewedge/blue
	scent_extension = /datum/extension/scent/cheese_blue


/obj/item/reagent_containers/food/snacks/cheesewedge/blue
	icon = 'icons/map_project/port/vanderlin_food.dmi'
	icon_state = "blue_cheese_wedge"
	name = "blue cheese wedge"
	desc = "A wedge of intense blue cheese."
	filling_color = "#9eee86"
	nutriment_desc = list("funky cheese" = 10)
	scent_extension = /datum/extension/scent/cheese_blue


/datum/extension/scent/cheese_blue
	scent = "funky cheese"
	intensity = /singleton/scent_intensity/strong
	descriptor = SCENT_DESC_ODOR
	range = 3


/datum/microwave_recipe/cheesewheel_blue
	required_reagents = list(
		/datum/reagent/enzyme = 5,
		/datum/reagent/sodiumchloride = 5,
		/datum/reagent/drink/kefir = 5
	)
	required_items = list(
		/obj/item/reagent_containers/food/snacks/sliceable/cheesewheel
	)
	result_path = /obj/item/reagent_containers/food/snacks/sliceable/cheesewheel/blue


/datum/microwave_recipe/cheesewedge_blue
	required_reagents = list(
		/datum/reagent/enzyme = 1,
		/datum/reagent/sodiumchloride = 1,
		/datum/reagent/drink/kefir = 1
	)
	required_items = list(
		/obj/item/reagent_containers/food/snacks/cheesewedge
	)
	result_path = /obj/item/reagent_containers/food/snacks/cheesewedge/blue
