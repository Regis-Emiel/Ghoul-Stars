// GENERIC PRINTER - DO NOT USE THIS OBJECT.
// Flesh and robot printers are defined below this object.

/obj/machinery/organ_printer
	name = "organ printer"
	desc = "It's a machine that prints organs."
	icon = 'icons/obj/machines/fabricators/organprinters.dmi'
	icon_state = "bioprinter"

	anchored = TRUE
	density = TRUE
	idle_power_usage = 40
	active_power_usage = 300
	construct_state = /singleton/machine_construction/default/panel_closed
	uncreated_component_parts = null
	stat_immune = 0

	var/stored_matter = 0
	var/max_stored_matter = 0
	var/print_delay = 100
	var/required_skill = SKILL_TRAINED
	var/printing

	// These should be subtypes of /obj/item/organ
	var/list/products = list()

/obj/machinery/organ_printer/Initialize()
	. = ..()
	queue_icon_update()

/obj/machinery/organ_printer/state_transition(singleton/machine_construction/default/new_state)
	. = ..()
	if(istype(new_state))
		updateUsrDialog()

/obj/machinery/organ_printer/on_update_icon()
	ClearOverlays()
	if(panel_open)
		AddOverlays("[icon_state]_panel")
	if(printing)
		AddOverlays(emissive_appearance(icon, "[icon_state]_lights_working"))
		AddOverlays("[icon_state]_lights_working")
	else if(is_powered())
		AddOverlays(emissive_appearance(icon, "[icon_state]_lights"))
		AddOverlays("[icon_state]_lights")

/obj/machinery/organ_printer/examine(mob/user)
	. = ..()
	to_chat(user, SPAN_NOTICE("It is loaded with [stored_matter]/[max_stored_matter] matter units."))

/obj/machinery/organ_printer/RefreshParts()
	print_delay = initial(print_delay)
	print_delay -= 10 * total_component_rating_of_type(/obj/item/stock_parts/manipulator)
	print_delay += 10 * number_of_components(/obj/item/stock_parts/manipulator)
	print_delay = max(0, print_delay)

	max_stored_matter = 50 * clamp(total_component_rating_of_type(/obj/item/stock_parts/matter_bin), 0, 20)
	. = ..()

/obj/machinery/organ_printer/components_are_accessible(path)
	return !printing && ..()

/obj/machinery/organ_printer/cannot_transition_to(path)
	if(printing)
		return SPAN_NOTICE("You must wait for \the [src] to finish printing first!")
	return ..()

/obj/machinery/organ_printer/proc/print_time(choice)
	return print_delay + (ispath(products[choice][1], /obj/item/organ/internal) ? 6 MINUTES : 3 MINUTES)

/obj/machinery/organ_printer/physical_attack_hand(mob/user)
	if(printing || inoperable())
		return TRUE
	if(!user.skill_check(SKILL_MEDICAL, required_skill) && !user.skill_check(SKILL_DEVICES, required_skill))
		to_chat(user, SPAN_WARNING("Operating \the [src] requires [required_skill == SKILL_TRAINED ? "Trained" : "Experienced"] Medicae or Tech Devices."))
		return TRUE

	var/list/available = products
	var/list/options = list()
	for(var/tag in available)
		var/duration = print_time(tag)
		options["[tag] ([available[tag][2]] matter, [floor(duration / (1 MINUTE))]m [(duration % (1 MINUTE)) / 10]s)"] = tag
	var/selection = input(user, "What would you like to print? [stored_matter] matter available.") as null|anything in options
	var/choice = options[selection]
	// Loading another donor replaces the product list.
	if(!choice || QDELETED(src) || available != products || printing || inoperable() || !CanPhysicallyInteract(user) || !can_print(choice))
		return TRUE

	stored_matter -= products[choice][2]
	printing = TRUE
	update_use_power(POWER_USE_ACTIVE)
	update_icon()
	sleep(print_time(choice))
	if(QDELETED(src))
		return TRUE
	if(!inoperable())
		print_organ(choice)
	finish_print()
	return TRUE

/obj/machinery/organ_printer/proc/finish_print()
	printing = FALSE
	update_use_power(POWER_USE_IDLE)
	update_icon()

/obj/machinery/organ_printer/proc/can_print(choice)
	if(stored_matter < products[choice][2])
		visible_message(SPAN_NOTICE("\The [src] displays a warning: 'Not enough matter. [stored_matter] stored and [products[choice][2]] needed.'"))
		return 0
	return 1

/obj/machinery/organ_printer/proc/print_organ(choice)
	var/new_organ = products[choice][1]
	var/obj/item/organ/O = new new_organ(get_turf(src))
	O.status |= ORGAN_CUT_AWAY
	return O
// END GENERIC PRINTER

// ROBOT ORGAN PRINTER
/obj/machinery/organ_printer/robot
	name = "prosthetic organ fabricator"
	desc = "It's a machine that prints prosthetic organs."
	icon_state = "roboprinter"
	base_type = /obj/machinery/organ_printer/robot

	products = list(
		BP_HEART    = list(/obj/item/organ/internal/heart,      100),
		BP_LUNGS    = list(/obj/item/organ/internal/lungs,      100),
		BP_KIDNEYS  = list(/obj/item/organ/internal/kidneys,    80),
		BP_EYES     = list(/obj/item/organ/internal/eyes,       80),
		BP_LIVER    = list(/obj/item/organ/internal/liver,      100),
		BP_STOMACH  = list(/obj/item/organ/internal/stomach,    100),
		BP_L_ARM    = list(/obj/item/organ/external/arm,        80),
		BP_R_ARM    = list(/obj/item/organ/external/arm/right,  80),
		BP_L_LEG    = list(/obj/item/organ/external/leg,        80),
		BP_R_LEG    = list(/obj/item/organ/external/leg/right,  80),
		BP_L_FOOT   = list(/obj/item/organ/external/foot,       50),
		BP_R_FOOT   = list(/obj/item/organ/external/foot/right, 50),
		BP_L_HAND   = list(/obj/item/organ/external/hand,       50),
		BP_R_HAND   = list(/obj/item/organ/external/hand/right, 50),
		BP_GROIN    = list(/obj/item/organ/external/groin,      90),
		BP_CELL		= list(/obj/item/organ/internal/cell, 100)
		)

	machine_name = "prosthetic organ fabricator"
	machine_desc = "Creates prosthetic limbs and organs by using steel sheets."
	var/matter_amount_per_sheet = 10
	var/matter_type = MATERIAL_STEEL

/obj/machinery/organ_printer/robot/mapped

/obj/machinery/organ_printer/robot/dismantle()
	if(stored_matter >= matter_amount_per_sheet)
		new /obj/item/stack/material/steel(get_turf(src), floor(stored_matter/matter_amount_per_sheet))
	return ..()

/obj/machinery/organ_printer/robot/print_organ(choice)
	var/obj/item/organ/O = ..()
	O.robotize()
	O.status |= ORGAN_CUT_AWAY  // robotize() resets status to 0
	visible_message(SPAN_INFO("\The [src] churns for a moment, then spits out \a [O]."))
	playsound(src.loc, 'sound/machines/ding.ogg', 50, 1)
	return O

/obj/machinery/organ_printer/robot/use_tool(obj/item/W, mob/living/user, list/click_params)
	var/add_matter = 0
	var/object_name = "[W]"

	if(istype(W, /obj/item/stack/material) && W.get_material_name() == matter_type)
		if((max_stored_matter-stored_matter) >= matter_amount_per_sheet)
			var/obj/item/stack/material/S = W
			if(S.uses_charge || S.matter_multiplier != 1)
				to_chat(user, SPAN_WARNING("The fabricator takes whole steel sheets."))
				return TRUE
			var/space_left = max_stored_matter - stored_matter
			var/sheets_to_take = min(S.amount, floor(space_left/matter_amount_per_sheet))
			if(sheets_to_take > 0 && S.use(sheets_to_take))
				add_matter = sheets_to_take * matter_amount_per_sheet
		else
			to_chat(user, SPAN_WARNING("\The [src] is too full."))
			return TRUE

	if(istype(W,/obj/item/organ))
		var/obj/item/organ/O = W
		if((O.organ_tag in products) && istype(O, products[O.organ_tag][1]))
			if(!BP_IS_ROBOTIC(O))
				to_chat(user, SPAN_WARNING("\The [src] only accepts robotic organs."))
				return TRUE
			var/recycle_worth = floor(products[O.organ_tag][2] * 0.25)
			if(max_stored_matter - stored_matter < recycle_worth)
				to_chat(user, SPAN_WARNING("\The [src] is too full."))
				return TRUE
			if(!user.unEquip(O))
				return TRUE
			add_matter = recycle_worth
			qdel(O)
		else
			to_chat(user, SPAN_WARNING("\The [src] does not know how to recycle \the [O]."))
			return TRUE

	stored_matter += add_matter
	if(add_matter)
		to_chat(user, SPAN_INFO("\The [src] processes \the [object_name]. Levels of stored matter now: [stored_matter]"))
		return TRUE

	return ..()
// END ROBOT ORGAN PRINTER

// FLESH ORGAN PRINTER
/obj/machinery/organ_printer/flesh
	name = "bioprinter"
	desc = "It's a machine that prints replacement organs."
	icon_state = "bioprinter"
	base_type = /obj/machinery/organ_printer/flesh
	construct_state = /singleton/machine_construction/default/panel_closed/cannot_print
	machine_name = "bioprinter"
	machine_desc = "Bioprinters can create surrogate organs for many species by using a blood sample from the intended recipient. Uses meat for biological matter."
	required_skill = SKILL_EXPERIENCED
	var/sample_volume = 10
	var/list/amount_list = list(
		/obj/item/reagent_containers/food/snacks/meat = 20,
		/obj/item/reagent_containers/food/snacks/rawcutlet = 5,
		/obj/item/organ = 10
		)
	var/datum/dna/loaded_dna_datum
	var/datum/species/loaded_species //For quick refrencing

/obj/machinery/organ_printer/flesh/mapped

/obj/machinery/organ_printer/flesh/dismantle()
	var/turf/T = get_turf(src)
	if(T)
		while(stored_matter >= amount_list[/obj/item/reagent_containers/food/snacks/meat])
			stored_matter -= amount_list[/obj/item/reagent_containers/food/snacks/meat]
			new /obj/item/reagent_containers/food/snacks/meat(T)
	return ..()

/obj/machinery/organ_printer/flesh/proc/valid_sample()
	return loaded_species && !(loaded_species.species_flags & SPECIES_FLAG_NO_SCAN) && loaded_dna_datum?.species == loaded_species.name

/obj/machinery/organ_printer/flesh/can_print(choice)
	return valid_sample() && products[choice] && ..()

/obj/machinery/organ_printer/flesh/print_organ(choice)
	if(!valid_sample() || !products[choice])
		return
	var/obj/item/organ/O
	var/new_organ
	if(loaded_species.has_organ[choice])
		new_organ = loaded_species.has_organ[choice]
	else if(loaded_species.has_limbs[choice])
		new_organ = loaded_species.has_limbs[choice]["path"]
	if(!new_organ || new_organ != products[choice][1] || !check_printable(new_organ))
		return
	O = new new_organ(get_turf(src), loaded_dna_datum)
	O.bioprinted = TRUE
	O.status |= ORGAN_CUT_AWAY
	visible_message(SPAN_INFO("\The [src] churns for a moment, injects its stored DNA into the biomass, then spits out \a [O]."))
	playsound(src.loc, 'sound/machines/ding.ogg', 50, 1)
	return O

/obj/machinery/organ_printer/flesh/physical_attack_hand(mob/user)
	if(!valid_sample())
		visible_message(SPAN_INFO("\The [src] displays a warning: 'Insert [sample_volume] units of blood per organ.'"))
		return

	return ..()

/obj/machinery/organ_printer/flesh/print_time(choice)
	return 12 MINUTES + print_delay

/obj/machinery/organ_printer/flesh/finish_print()
	loaded_species = null
	loaded_dna_datum = null
	products = list()
	..()

/obj/machinery/organ_printer/flesh/use_tool(obj/item/W, mob/living/user, list/click_params)
	// Load with matter for printing.
	for(var/path in amount_list)
		if(istype(W, path))
			if(max_stored_matter == stored_matter)
				to_chat(user, SPAN_WARNING("\The [src] is too full."))
				return TRUE
			if(istype(W, /obj/item/organ))
				var/obj/item/organ/O = W
				if(BP_IS_ROBOTIC(O))
					to_chat(user, SPAN_WARNING("The bioprinter only accepts organic tissue."))
					return TRUE
			if(!user.unEquip(W))
				return TRUE
			var/add_matter = amount_list[path]
			stored_matter += min(add_matter, max_stored_matter - stored_matter)
			to_chat(user, SPAN_INFO("\The [src] processes \the [W]. Levels of stored biomass now: [stored_matter]"))
			qdel(W)
			return TRUE

	// DNA sample from syringe.
	if(istype(W,/obj/item/reagent_containers/syringe))
		if(printing)
			to_chat(user, SPAN_WARNING("Wait for the bioprinter to finish."))
			return TRUE
		var/obj/item/reagent_containers/syringe/S = W
		var/datum/reagent/blood/injected = locate() in S.reagents.reagent_list //Grab some blood
		if(injected && injected.volume >= sample_volume && LAZYLEN(injected.data))
			var/weakref/R = injected.data["donor"]
			var/mob/living/carbon/human/H = R?.resolve()
			if(!istype(H) || !H.species || !H.dna || (H.species.species_flags & SPECIES_FLAG_NO_SCAN) || injected.data["species"] != H.species.name || H.dna.species != H.species.name)
				to_chat(user, SPAN_WARNING("The bioprinter cannot read this genome."))
				return TRUE
			if(!S.reagents.remove_reagent(/datum/reagent/blood, sample_volume))
				return TRUE
			loaded_species = H.species
			loaded_dna_datum = H.dna.Clone()
			products = get_possible_products()
			to_chat(user, SPAN_INFO("You load [sample_volume] units of [loaded_species.name] blood for one organ."))
			return TRUE
		else
			to_chat(user, SPAN_NOTICE("\The [src] displays an error: no viable blood sample could be obtained from \the [W]."))
			return TRUE

	return ..()

/obj/machinery/organ_printer/flesh/proc/get_possible_products()
	. = list()
	if(!loaded_species || (loaded_species.species_flags & SPECIES_FLAG_NO_SCAN))
		return
	var/list/organs = list()
	for(var/organ in loaded_species.has_organ)
		organs += loaded_species.has_organ[organ]
	for(var/organ in loaded_species.has_limbs)
		if (organ == BP_GROIN)
			organs += loaded_species.has_limbs[organ]["path"]
	for(var/organ in organs)
		var/obj/item/organ/O = organ
		if(check_printable(organ))
			.[initial(O.organ_tag)] = list(O, max(100, get_organ_cost(O)))

/obj/machinery/organ_printer/flesh/proc/get_organ_cost(obj/item/organ/O)
	. = initial(O.print_cost)
	if(!.)
		. = round(0.75 * initial(O.max_damage))

/obj/machinery/organ_printer/flesh/proc/check_printable(organtype)
	var/obj/item/organ/O = organtype
	if(!initial(O.can_be_printed))
		return FALSE
	if(initial(O.vital))
		return FALSE
	if(initial(O.status) & ORGAN_ROBOTIC)
		return FALSE
	if(ispath(organtype, /obj/item/organ/external))
		var/obj/item/organ/external/E = organtype
		if(initial(E.limb_flags) & ORGAN_FLAG_HEALS_OVERKILL)
			return FALSE
	return TRUE

// END FLESH ORGAN PRINTER
