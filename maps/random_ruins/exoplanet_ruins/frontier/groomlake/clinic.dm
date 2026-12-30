#define CLINIC_CRYO_TEMP 120

// The ward uses unsimulated floors. Keep the cold local to this template load.
/turf/unsimulated/floor/groomlake/surgery
	icon = 'icons/turf/flooring/decals.dmi'
	icon_state = "surgery2"

/turf/unsimulated/floor/groomlake/surgery/Entered(atom/movable/arrival, atom/old_loc)
	. = ..()
	if(temperature <= CLINIC_CRYO_TEMP && ishuman(arrival))
		START_PROCESSING(SSobj, src)

/turf/unsimulated/floor/groomlake/surgery/Process()
	if(temperature > CLINIC_CRYO_TEMP)
		return PROCESS_KILL
	. = PROCESS_KILL
	for(var/mob/living/carbon/human/H in src)
		if(H.stat == DEAD || H.isSynthetic())
			continue
		. = 0
		// Ordinary frostbite alone can leave a patient in cryostasis indefinitely.
		if(H.bodytemperature < H.getSpeciesOrSynthTemp(COLD_LEVEL_2) && !H.chem_effects[CE_CRYO] && H.get_cold_protection(temperature) < 1)
			H.adjustBrainLoss(3)

/obj/structure/hivedecor/groomlake/cracked_cell
	name = "cracked cryogenic cell"
	desc = "Frost rims a split in the coolant jacket. The casing bulges under pressure."
	icon = 'icons/obj/cryogenics.dmi'
	icon_state = "pod_preview"
	color = "#9acfee"
	health_max = 10

/obj/structure/hivedecor/groomlake/cracked_cell/on_death()
	playsound(src, "shatter", 90, TRUE)
	visible_message(SPAN_DANGER("The cryogenic cell bursts! Freezing vapour floods the room!"))
	for(var/turf/unsimulated/floor/groomlake/surgery/T in range(6, src))
		// The escaping gas keeps the room pressurised as it cools.
		var/ratio = T.temperature / CLINIC_CRYO_TEMP
		T.initial_gas = list(GAS_OXYGEN = MOLES_O2STANDARD * ratio, GAS_NITROGEN = MOLES_N2STANDARD * ratio)
		T.temperature = CLINIC_CRYO_TEMP
		T.color = "#91c9ef"
		if(locate(/mob/living/carbon/human) in T)
			START_PROCESSING(SSobj, T)
	qdel(src)

#undef CLINIC_CRYO_TEMP

/obj/machinery/door/unpowered/physician
	name = "runic wall"
	desc = "A narrow seam runs through the inscription."
	icon = 'icons/obj/doors/gates1.dmi'
	use_power = POWER_USE_OFF
	locked = TRUE
	autoclose = FALSE

/obj/machinery/door/unpowered/physician/can_open()
	return !locked && ..()

/obj/structure/hivedecor/groomlake/study_lever
	name = "dulled lever"
	desc = "The rust has worn away around the pivot."
	icon = 'icons/obj/stationobjs.dmi'
	icon_state = "lever"
	color = "#b7b2ab"
	density = FALSE
	pixel_x = -32

/obj/structure/hivedecor/groomlake/study_lever/attack_hand(mob/user)
	if(!CanPhysicallyInteract(user))
		return
	for(var/obj/machinery/door/unpowered/physician/panel in range(4, src))
		if(!panel.locked)
			break
		panel.locked = FALSE
		panel.open()
		icon_state = "lever1"
		visible_message(SPAN_NOTICE("The lever drops into place. Stone grinds against stone."))
		return TRUE
	to_chat(user, SPAN_NOTICE("The lever will not move any further."))
	return TRUE

/obj/structure/hivedecor/groomlake/dispenser
	name = "damaged medical dispenser"
	desc = "The display is dark. A packet is caught in the delivery chute."
	icon = 'icons/obj/vending.dmi'
	icon_state = "med"
	var/salvaged = FALSE

/obj/structure/hivedecor/groomlake/dispenser/attack_hand(mob/user)
	if(!CanPhysicallyInteract(user))
		return
	if(salvaged)
		to_chat(user, SPAN_NOTICE("The delivery chute is empty."))
		return TRUE
	salvaged = TRUE
	desc = "The display is dark. The delivery chute is empty."
	var/obj/item/packet = new /obj/item/stack/medical/advanced/bruise_pack(get_turf(src))
	user.put_in_hands(packet)
	return TRUE

/obj/structure/table/warhammer/seolite
	icon = 'icons/obj/furniture.dmi'
	icon_state = "table8"
	material = MATERIAL_MARBLE
	desc = "A slab of dark stone on a heavy frame."

/obj/structure/bed/warhammer/seolite
	name = "Seolite operating couch"
	desc = "A shallow metal couch with slots for restraints."
	icon_state = "bed3"

/obj/structure/bed/warhammer/royal/seolite
	name = "patient bed"
	desc = "A wide bed with a thin, discoloured mattress."
	icon_state = "bedl"

/obj/structure/closet/crate/warhammer/freezer/seolite/WillContain()
	return list(
		/obj/item/organ/internal/eyes/robot,
		/obj/item/organ/internal/heart/vox,
		/obj/item/organ/internal/lungs/vox
	)

/obj/item/storage/backpack/dufflebag/med/seolite
	name = "Seolite medical bag"
	desc = "Hooked characters mark the pockets of this faded green bag."
	color = "#aed6be"
	startswith = list(
		/obj/item/stack/medical/advanced/bruise_pack,
		/obj/item/stack/medical/advanced/ointment,
		/obj/item/stack/medical/splint,
		/obj/item/reagent_containers/hypospray/autoinjector/inaprovaline
	)

/obj/item/scalpel/laser/seolite
	name = "Seolite laser scalpel"
	icon = 'icons/map_project/port/seolite_southern.dmi'
	desc = "A narrow cutting beam projects from a forked emitter."
	icon_state = "scalpel_laser2_on"
	force = 27

/obj/item/reagent_containers/hypospray/autoinjector/seolite
	name = "Seolite tissue injector"
	icon = 'icons/map_project/port/seolite_security.dmi'
	desc = "A band of green enamel encircles the injector. Paired hooks are etched into the barrel."
	band_color = "#53d8b4"
	volume = 15
	amount_per_transfer_from_this = 15
	starts_with = list(
		/datum/reagent/bicaridine = 5,
		/datum/reagent/dermaline = 5,
		/datum/reagent/inaprovaline = 4,
		/datum/reagent/coagulant = 1
	)

/obj/item/exploration_loot/shiny_gem/seolite
	name = "Seolite focusing crystal"
	desc = "Two flat faces have been ground into the ends of this pale crystal."
	color = "#9ae2d0"
