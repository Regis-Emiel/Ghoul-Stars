/datum/map_template/ruin/exoplanet/fieldworks
	spawn_cost = 1
	spawn_weight = 1
	template_flags = TEMPLATE_FLAG_CLEAR_CONTENTS | TEMPLATE_FLAG_NO_RUINS
	ruin_tags = RUIN_HUMAN

/datum/map_template/ruin/exoplanet/fieldworks/depot
	name = "PDF supply depot"
	id = "field_depot"
	suffixes = list("fieldworks/depot.dmm")
	spawn_cost = 3

/datum/map_template/ruin/exoplanet/fieldworks/fire_bays
	name = "traversed firing trench"
	id = "field_fire_bays"
	suffixes = list("fieldworks/fire_bays.dmm")

/datum/map_template/ruin/exoplanet/fieldworks/communication
	name = "communication trench"
	id = "field_communication"
	suffixes = list("fieldworks/communication.dmm")

/datum/map_template/ruin/exoplanet/fieldworks/dugout
	name = "stripped trench bunker"
	id = "field_dugout"
	suffixes = list("fieldworks/dugout.dmm")

/datum/map_template/ruin/exoplanet/fieldworks/sap
	name = "observation sap"
	id = "field_sap"
	suffixes = list("fieldworks/sap.dmm")

/datum/map_template/ruin/exoplanet/fieldworks/support
	name = "support trenches"
	id = "field_support"
	suffixes = list("fieldworks/support.dmm")

/datum/map_template/ruin/exoplanet/fieldworks/chimera
	name = "burnt-out Chimera"
	id = "field_chimera"
	suffixes = list("fieldworks/chimera.dmm")
	ruin_tags = RUIN_HUMAN | RUIN_WRECK

/datum/map_template/ruin/exoplanet/fieldworks/shrine
	name = "ruined wayside shrine"
	id = "field_shrine"
	suffixes = list("fieldworks/shrine.dmm")

/datum/map_template/ruin/exoplanet/fieldworks/pod
	name = "stranded mining pod"
	id = "field_pod"
	suffixes = list("fieldworks/pod.dmm")
	ruin_tags = RUIN_HUMAN | RUIN_WRECK

/obj/machinery/door/blast/regular/depot
	name = "hangar shutter"
	desc = "A heavy ribbed steel shutter. The power cables have been cut."
	icon = 'icons/map_project/port/pdf_shutter.dmi'
	uncreated_component_parts = list()
	stock_part_presets = list()
	public_methods = list()
	icon_state = "bay_down"
	icon_state_closed = "bay_down"
	icon_state_closed_broken = "bay_down"
	icon_state_open = "bay_up"
	icon_state_open_broken = "bay_up"
	icon_state_opening = "bay_open"
	icon_state_closing = "bay_close"

/obj/machinery/door/blast/regular/depot/wing
	icon = 'icons/map_project/port/temperance.dmi'
	icon_state = "wing_down"
	icon_state_closed = "wing_down"
	icon_state_closed_broken = "wing_down"
	icon_state_open = "wing_up"
	icon_state_open_broken = "wing_up"
	icon_state_opening = "wing_open"
	icon_state_closing = "wing_close"

/obj/machinery/door/blast/regular/depot/Initialize()
	init_flags &= ~INIT_MACHINERY_START_PROCESSING
	return ..()

/obj/machinery/door/blast/regular/depot/is_powered(additional_flags = EMPTY_BITFIELD)
	return FALSE

/obj/structure/closet/crate/warhammer/is12/field/pdf
	name = "PDF supply crate"
	desc = "A field crate stencilled with the letters PDF."

/obj/structure/closet/crate/warhammer/is12/field/pdf/WillContain()
	switch(rand(1, 100))
		if(1 to 8)
			return list(/obj/item/clothing/under/guard/uniform = 3, /obj/item/clothing/shoes/jackboots = 3)
		if(9 to 13)
			return list(/obj/item/clothing/suit/armor/grim/cadian/conscript/pdf = 2, /obj/item/clothing/head/helmet/flak/conscript/pdf = 2)
		if(14 to 18)
			return list(/obj/item/stack/material/cloth = 4, /obj/item/stack/material/steel = 3)
		if(19)
			return list(/obj/item/gun/energy/lasgun/kantrael = 2, /obj/item/cell/device/high/laspack = 2)
		if(20)
			return list(/obj/item/gun/projectile/automatic/autogun = 2, /obj/item/ammo_magazine/autogun = 2)

/singleton/hierarchy/outfit/pdf_casualty
	name = "PDF casualty"
	uniform = /obj/item/clothing/under/guard/uniform

/obj/landmark/corpse/pdf_casualty
	corpse_outfits = list(/singleton/hierarchy/outfit/pdf_casualty)

/obj/landmark/corpse/pdf_casualty/equip_outfit(mob/living/carbon/human/M)
	..()
	M.death(FALSE, null)

/obj/random/loot/field_supplies
	name = "Abandoned field supplies"
	icon_state = "randomsupply"
	spawn_nothing_percentage = 70

/obj/random/loot/field_supplies/spawn_choices()
	return list(
		/obj/item/stack/material/cloth = 4,
		/obj/item/stack/cable_coil = 3,
		/obj/item/crowbar = 2,
		/obj/item/stack/medical/bruise_pack = 1
	)

/obj/random/loot/pod_gear
	name = "Abandoned mining gear"
	icon_state = "randomsupply"
	spawn_nothing_percentage = 55

/obj/random/loot/pod_gear/spawn_choices()
	return list(/obj/item/storage/ore = 3, /obj/item/pickaxe = 2, /obj/item/clothing/head/hardhat/bondsman = 2)

/obj/random/loot/pod_ore
	name = "Spilled ore"
	icon_state = "randomsupply"
	spawn_nothing_percentage = 75

/obj/random/loot/pod_ore/spawn_choices()
	return list(/obj/item/ore/iron = 5, /obj/item/ore/gold = 1)

/obj/structure/hivedecor/chimera_wreck/burnt
	name = "burnt-out Chimera"
	desc = "The hull has split open along the track guards. The troop compartment is gutted."
	bound_width = 64
	bound_height = 64

/obj/structure/pod_wreck
	name = "smashed helm"
	desc = "The glass has shattered. Only a tangle of burnt wires remains inside the casing."
	icon = 'icons/obj/machines/medical/cryogenic_legacy.dmi'
	icon_state = "broken"
	anchored = TRUE
	density = TRUE

/obj/structure/pod_wreck/thruster
	name = "ruined thruster"
	desc = "The nozzle is split and the fuel lines have melted into the housing."
	icon = 'icons/obj/machines/ship_engine.dmi'
	icon_state = "nozzle"

/obj/landmark/wayside_shrine
	name = "wayside shrine"

/obj/landmark/wayside_shrine/Initialize()
	..()
	return INITIALIZE_HINT_LATELOAD

/obj/landmark/wayside_shrine/LateInitialize()
	if(prob(10))
		awaken()
	qdel(src)

/obj/landmark/wayside_shrine/proc/awaken()
	var/obj/structure/nurgle/altar/A = new(loc)
	A.take_root(null, null)
	var/obj/structure/nurgle/pool/P = new(get_step(src, WEST))
	P.take_root(null, A)
	var/obj/structure/nurgle/maw/M = new(get_step(get_step(src, SOUTH), SOUTH))
	M.take_root(null, A)

// Place wide objects after the loader has cleared the neighbouring turfs.
/obj/spawner/simple/field_chimera
	name = "burnt-out Chimera"
	to_spawn = /obj/structure/hivedecor/chimera_wreck/burnt

/obj/spawner/simple/field_statue
	name = "ruined wayside shrine"
	to_spawn = /obj/structure/statue/wayside

/obj/structure/statue/wayside
	name = "ruined Imperial shrine"
	desc = "A winged brass skull hangs above three votive candles. A crack runs through the stone ledge."
	icon = 'icons/map_project/port/wayside_shrine.dmi'
	icon_state = "wayside"
	bound_width = 64

/obj/structure/trench/boarded/on_update_icon()
	..()
	var/image/boards = image('icons/turf/flooring/plating.dmi', icon_state = "trench_flooring", dir = SOUTH)
	boards.appearance_flags |= RESET_COLOR
	boards.color = "#b6a991"
	AddOverlays(boards)

// Scenery on the floor has no salvage or collision.
/obj/floor_decal/field
	icon = 'icons/map_project/furniture_and_decor.dmi'
	icon_state = "rock1"

/obj/floor_decal/field/stone
	icon_state = "rock8"

/obj/floor_decal/field/scree
	icon_state = "rock4"

/obj/floor_decal/field/tuft
	icon_state = "grass1"
	color = "#ae9363"

/obj/floor_decal/field/scrap
	icon_state = "technical_pile2"
	color = "#ad9b88"

/obj/floor_decal/field/radio
	icon_state = "technical_pile1"
	color = "#ab927e"

/obj/floor_decal/field/crater
	icon = 'icons/turf/trenches_turfs.dmi'
	icon_state = "crater"
	alpha = 184

/obj/floor_decal/field/spoil
	icon = 'icons/effects/effects.dmi'
	icon_state = "dirt"
	color = "#69503c"

/obj/floor_decal/field/ruts
	icon = 'icons/effects/fluidtracks.dmi'
	icon_state = "wheels"
	color = "#453224"
	alpha = 169

/obj/floor_decal/field/timber
	icon = 'icons/obj/warfare.dmi'
	icon_state = "wood"
	color = "#917659"

/obj/floor_decal/field/rust
	icon = 'icons/turf/flooring/decals.dmi'
	icon_state = "steel_decals_rusted1"

/obj/floor_decal/field/rust/edge
	icon_state = "steel_decals_rusted2"
