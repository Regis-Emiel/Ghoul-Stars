/obj/machinery/computer/ship/sensors/skrell
	construct_state = /singleton/machine_construction/default/panel_closed/computer/no_deconstruct
	base_type = /obj/machinery/computer/ship/sensors
	print_language = LANGUAGE_TAU

// This is an absolutely stupid machine. Basically the same as the debug one with some alterations.
// It is a placeholder for a proper reactor setup (probably a RUST descendant)
/obj/machinery/power/skrell_reactor
	name = "\improper Tau fusion stack"
	desc = "A tall, gleaming assemblage of advanced alien machinery. It hums and crackles with restrained power."
	icon = 'icons/obj/machines/power/fusion_core.dmi'
	icon_state = "core1"
	color = COLOR_PURPLE
	var/on = TRUE
	var/output_power = 15000 KILOWATTS
	var/image/field_image

/obj/machinery/power/skrell_reactor/attack_hand(mob/user)
	. = ..()

	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		if(H.species.name != SPECIES_TAU)
			to_chat(H, SPAN_WARNING("You have no idea how to use \the [src]."))
			return

	user.visible_message(SPAN_NOTICE("\The [user] switches \the [src] [on ? "off" : "on"]."))
	on = !on
	update_icon()

/obj/machinery/power/skrell_reactor/on_update_icon()
	if(!field_image)
		field_image = image(icon = 'icons/obj/machines/power/fusion_core.dmi', icon_state = "emfield_s1")
		field_image.color = COLOR_CYAN
		field_image.alpha = 50
		field_image.layer = SINGULARITY_LAYER
		field_image.appearance_flags |= RESET_COLOR
		field_image.SetTransform(scale = 3)

	if(on)
		AddOverlays(field_image)
		set_light(6, 0.8, l_color = COLOR_CYAN)
		icon_state = "core1"
	else
		CutOverlays(field_image)
		set_light(0)
		icon_state = "core0"

/obj/machinery/power/skrell_reactor/Initialize()
	. = ..()
	update_icon()

/obj/machinery/power/skrell_reactor/Process()
	if(on)
		add_avail(output_power)

/obj/machinery/light/tau/scout
	icon = 'icons/map_project/port/tau_scout.dmi'
	desc = "A segmented light strip set into a white ceramic housing."

/singleton/flooring/reinforced/shuttle/scout
	icon = 'icons/map_project/port/tau_scout.dmi'
	icon_base = "deck"

/turf/simulated/floor/shuttle/black/scout
	icon = 'icons/map_project/port/tau_scout.dmi'
	icon_state = "deck"
	initial_flooring = /singleton/flooring/reinforced/shuttle/scout

/singleton/flooring/reinforced/shuttle/scout/white
	icon_base = "white"

/turf/simulated/floor/tiled/tau/scout/white
	icon = 'icons/map_project/port/tau_scout.dmi'
	icon_state = "white"
	initial_flooring = /singleton/flooring/reinforced/shuttle/scout/white

/singleton/flooring/reinforced/shuttle/scout/red
	icon_base = "red"

/turf/simulated/floor/tiled/tau/scout/red
	icon = 'icons/map_project/port/tau_scout.dmi'
	icon_state = "red"
	initial_flooring = /singleton/flooring/reinforced/shuttle/scout/red

/singleton/flooring/reinforced/shuttle/scout/green
	icon_base = "green"

/turf/simulated/floor/tiled/tau/scout/green
	icon = 'icons/map_project/port/tau_scout.dmi'
	icon_state = "green"
	initial_flooring = /singleton/flooring/reinforced/shuttle/scout/green

/singleton/flooring/reinforced/shuttle/scout/orange
	icon_base = "orange"

/turf/simulated/floor/tiled/tau/scout/orange
	icon = 'icons/map_project/port/tau_scout.dmi'
	icon_state = "orange"
	initial_flooring = /singleton/flooring/reinforced/shuttle/scout/orange

/singleton/flooring/reinforced/shuttle/scout/blue
	icon_base = "blue"

/turf/simulated/floor/tiled/tau/scout/blue
	icon = 'icons/map_project/port/tau_scout.dmi'
	icon_state = "blue"
	initial_flooring = /singleton/flooring/reinforced/shuttle/scout/blue


/obj/machinery/vending/security/scout
	name = "Tau security dispenser"
	desc = "Restraints, flash devices and protective equipment."
	req_access = list(access_tauscoutship)
	products = list(
		/obj/item/handcuffs = 14,
		/obj/item/grenade/flashbang = 4,
		/obj/item/grenade/chem_grenade/teargas = 4,
		/obj/item/device/flash = 7,
		/obj/item/reagent_containers/spray/pepper = 4,
		/obj/item/storage/box/evidence = 8,
		/obj/item/storage/belt/holster/tau = 2,
		/obj/item/clothing/glasses/sunglasses = 2
	)
	contraband = list()
	antag = list()
	rare_products = list()

/obj/machinery/vending/medical/skrell/scout
	name = "Tau medical dispenser"
	desc = "A refrigerated cabinet for medicines and dressings."

/obj/machinery/vending/medical/skrell/scout/Initialize()
	products = products.Copy()
	products[/obj/item/reagent_containers/pill/dermaline] = 4
	products[/obj/item/reagent_containers/pill/dexalin_plus] = 4
	return ..()

/obj/machinery/chemical_dispenser/full/scout
	name = "Tau pharmaceutical synthesiser"
	ui_title = "Pharmaceutical Synthesiser"
	accepts_soylent = FALSE

/obj/machinery/biomass_reclaimer/scout
	name = "Tau biofuel processor"
	desc = "A ceramic feed hopper above a sealed fuel reservoir."
	produces_soylent = FALSE

/obj/machinery/power/shield_generator/ship/tau
	name = "gravitic sheath projector"
	machine_name = "gravitic sheath projector"
	desc = "A bank of field coils that shapes the ship's gravitic sheath to deflect incoming fire."
	icon = 'icons/map_project/port/tau_systems.dmi'
	field_radius = 60
	target_radius = 60

/obj/machinery/power/shield_generator/ship/tau/shuttle
	name = "shuttle gravitic sheath projector"
	field_radius = 16
	target_radius = 16
	reserve_multiplier = 1
	input_cap = 300 KILOWATTS

/obj/machinery/power/shield_generator/ship/tau/Initialize()
	. = ..()
	if(max_energy)
		set_idle(TRUE)
		set_idle(FALSE)
		update_icon()

/obj/machinery/power/shield_generator/ship/tau/forceMove(atom/destination)
	var/resume = running == SHIELD_RUNNING || running == SHIELD_SPINNING_UP
	. = ..()
	if(. && resume && running == SHIELD_IDLE)
		set_idle(FALSE)

// Keep the two tech2 rolls for non-research finds alongside the guaranteed samples.
/obj/random/loot/tech2/scout/spawn_item()
	if(rand(1, 1000) <= 56)
		return ..()

/obj/random/loot/tech2/scout/spawn_choices()
	return list(
		/obj/item/storage/box/finishing_kit = 1,
		/obj/item/stack/material/blackstone = 5,
		/obj/random/loot/augmetic = 50
	)

/obj/item/reagent_containers/food/drinks/bottle/tadmorwine/vesper
	icon = 'icons/map_project/port/vanderlin_wines.dmi'
	icon_state = "vesper"
	name = "Vesper vineyard, last pressing"
	desc = "A Palmyran red. The vineyard seal is stamped into the wax beside a hand-written lot number."
	sales_price = 450

/obj/item/reagent_containers/food/drinks/bottle/prosecco/orison
	icon = 'icons/map_project/port/vanderlin_wines.dmi'
	icon_state = "orison"
	name = "Orison estate reserve"
	desc = "A pale sparkling wine. A thin silver chain holds the estate's enamelled crest against the neck."
	sales_price = 400

/obj/item/reagent_containers/food/drinks/bottle/sake/koi
	icon = 'icons/map_project/port/vanderlin_wines.dmi'
	icon_state = "koi"
	name = "Golden Koi ceremonial sake"
	desc = "Two carp painted in gold leaf circle the glazed bottle. The seal bears the mark of the Water Caste."
	sales_price = 375

/obj/item/reagent_containers/food/drinks/bottle/wine/tau_moss
	icon = 'icons/map_project/port/vanderlin_wines.dmi'
	icon_state = "moss"
	name = "Tau moss wine"
	desc = "A dark green wine with a little sediment in the neck. The sept mark is pressed into the glass."
	sales_price = 350

#include "tau_scout_ship_fittings.dm"
