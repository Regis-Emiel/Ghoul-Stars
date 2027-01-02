/turf/simulated/wall/ocp_wall/scout
	icon = 'icons/map_project/port/tau_interior.dmi'
	icon_state = "wall12"

// Expose the original plating when the cladding is stripped or repainted.
/turf/simulated/wall/ocp_wall/scout/on_update_icon()
	if(!material || !density || construction_stage != 6 || paint_color != COLOR_SUN || stripe_color)
		icon = 'icons/turf/wall_masks.dmi'
		icon_state = "blank"
		return ..()
	if(refresh_connections)
		refresh_connections = FALSE
		update_connections()
	var/junction = 0
	var/exterior = FALSE
	for(var/direction in GLOB.cardinal)
		var/turf/T = get_step(src, direction)
		if(istype(T, /turf/simulated/wall))
			junction |= direction
		else if(istype(T, /turf/space))
			exterior = TRUE
	ClearOverlays()
	icon = 'icons/map_project/port/tau_interior.dmi'
	icon_state = exterior ? "hull[junction]" : "wall[junction]"
	if(get_damage_value())
		if(!damage_overlays[1])
			generate_overlays()
		var/stage = round(get_damage_percentage() / 100 * length(damage_overlays)) + 1
		AddOverlays(damage_overlays[clamp(stage, 1, length(damage_overlays))])

/obj/wallframe_spawn/reinforced/scout
	win_path = /obj/structure/window/reinforced/full/scout

/obj/wallframe_spawn/reinforced_phoron/hull/scout
	win_path = /obj/structure/window/boron_reinforced/full/scout

/obj/structure/window/reinforced/full/scout
	icon = 'icons/map_project/port/tau_glass.dmi'

/obj/structure/window/boron_reinforced/full/scout
	icon = 'icons/map_project/port/tau_glass.dmi'

/obj/structure/bed/padded/scout
	icon = 'icons/map_project/port/tau_interior.dmi'
	icon_state = "bunk"

/obj/structure/bed/padded/scout/on_update_icon()
	ClearOverlays()

/obj/structure/bed/chair/proc/update_scout_seat()
	ClearOverlays()
	if(buckled_mob)
		var/image/restraint = image(icon, "harness")
		restraint.layer = ABOVE_HUMAN_LAYER
		AddOverlays(restraint)

/obj/structure/bed/chair/shuttle/blue/scout
	icon = 'icons/map_project/port/tau_interior.dmi'
	icon_state = "seat"

/obj/structure/bed/chair/shuttle/blue/scout/on_update_icon()
	update_scout_seat()

/obj/structure/bed/chair/office/comfy/black/scout
	icon = 'icons/map_project/port/tau_interior.dmi'
	icon_state = "seat"

/obj/structure/bed/chair/office/comfy/black/scout/on_update_icon()
	update_scout_seat()

/obj/structure/bed/chair/comfy/red/scout
	icon = 'icons/map_project/port/tau_interior.dmi'
	icon_state = "seat"

/obj/structure/bed/chair/comfy/red/scout/on_update_icon()
	update_scout_seat()

/obj/structure/bed/chair/comfy/yellow/scout
	icon = 'icons/map_project/port/tau_interior.dmi'
	icon_state = "seat"

/obj/structure/bed/chair/comfy/yellow/scout/on_update_icon()
	update_scout_seat()

/obj/structure/bed/chair/warhammer/stoolw/scout
	icon = 'icons/map_project/port/tau_interior.dmi'
	icon_state = "stool"
	base_icon = "stool"

/obj/structure/table/warhammer/shrine/scout
	icon = 'icons/map_project/port/tau_interior.dmi'
	icon_state = "bench"

/obj/structure/table/rack/dark/scout
	icon = 'icons/map_project/port/tau_interior.dmi'
	color = null

/obj/structure/table/steel/scout/on_update_icon()
	..()
	if(!flipped && material && !reinforced && !carpeted)
		ClearOverlays()
		AddOverlays(image('icons/map_project/port/tau_interior.dmi', "bench"))

/obj/structure/table/woodentable/ebony/scout/on_update_icon()
	..()
	if(!flipped && material && !reinforced && !carpeted)
		ClearOverlays()
		AddOverlays(image('icons/map_project/port/tau_interior.dmi', "desk"))

/obj/machinery/computer/ship/navigation/scout
	base_type = /obj/machinery/computer/ship/navigation
	icon = 'icons/map_project/port/tau_console.dmi'
	icon_screen = "navigation"

/obj/machinery/computer/ship/helm/scout
	base_type = /obj/machinery/computer/ship/helm
	icon = 'icons/map_project/port/tau_console.dmi'

/obj/machinery/computer/ship/engines/scout
	base_type = /obj/machinery/computer/ship/engines
	icon = 'icons/map_project/port/tau_console.dmi'

/obj/machinery/computer/ship/sensors/skrell/scout
	icon = 'icons/map_project/port/tau_console.dmi'

/obj/machinery/computer/operating/scout
	base_type = /obj/machinery/computer/operating
	icon = 'icons/map_project/port/tau_console.dmi'

/obj/machinery/computer/shuttle_control/explore/tauscoutship/scout
	icon = 'icons/map_project/port/tau_console.dmi'

/obj/machinery/computer/shuttle_control/explore/tauscoutshuttle/scout
	icon = 'icons/map_project/port/tau_console.dmi'

/obj/machinery/computer/shuttle_control/explore/tauscoutshuttle2/scout
	icon = 'icons/map_project/port/tau_console.dmi'

/obj/machinery/computer/cryopod/scout
	base_type = /obj/machinery/computer/cryopod
	icon = 'icons/map_project/port/tau_medical.dmi'

/obj/item/storage/firstaid/regular/scout
	name = "Tau first-aid kit"
	icon = 'icons/map_project/port/tau_infirmary.dmi'
	startswith = list(
		/obj/item/stack/medical/advanced/bruise_pack = 2,
		/obj/item/stack/medical/advanced/ointment = 2,
		/obj/item/storage/pill_bottle/antidexafen,
		/obj/item/storage/pill_bottle/paracetamol,
		/obj/item/stack/medical/splint
	)

/obj/item/storage/firstaid/adv/scout
	name = "Tau advanced first-aid kit"
	icon = 'icons/map_project/port/tau_infirmary.dmi'
	startswith = list(
		/obj/item/storage/pill_bottle/assorted/scout,
		/obj/item/stack/medical/advanced/bruise_pack = 3,
		/obj/item/stack/medical/advanced/ointment = 2,
		/obj/item/stack/medical/splint
	)

/obj/item/storage/pill_bottle/assorted/scout
	icon = 'icons/map_project/port/tau_infirmary.dmi'
	startswith = list(
		/obj/item/reagent_containers/pill/inaprovaline = 6,
		/obj/item/reagent_containers/pill/dylovene = 6,
		/obj/item/reagent_containers/pill/sugariron = 2,
		/obj/item/reagent_containers/pill/tramadol = 2,
		/obj/item/reagent_containers/pill/dexalin_plus = 2,
		/obj/item/reagent_containers/pill/dermaline = 2,
		/obj/item/reagent_containers/pill/hyronalin
	)

/obj/item/storage/firstaid/combat/scout
	name = "Tau combat medical kit"
	icon = 'icons/map_project/port/tau_infirmary.dmi'

/obj/item/storage/firstaid/o2/scout
	name = "Tau oxygen deprivation kit"
	icon = 'icons/map_project/port/tau_infirmary.dmi'

/obj/item/storage/firstaid/surgery/scout
	name = "Tau surgical kit"
	icon = 'icons/map_project/port/tau_infirmary.dmi'

/obj/item/storage/firstaid/proc/fit_scout_bottles()
	for(var/obj/item/storage/pill_bottle/bottle in contents)
		bottle.icon = 'icons/map_project/port/tau_infirmary.dmi'
		bottle.update_icon()

/obj/item/storage/firstaid/regular/scout/Initialize()
	. = ..()
	fit_scout_bottles()

/obj/item/storage/firstaid/combat/scout/Initialize()
	. = ..()
	fit_scout_bottles()
