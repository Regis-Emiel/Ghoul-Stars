/obj/machinery/door/airlock/warhammer/command/xenopathology
	name = "Xenopathology"
	req_access = list(list(access_medical_command, access_mechanicus_command))

/datum/plague/lab
	priority = 1
	required = 2
	var/symptom

/datum/plague/lab/ague
	label = "Cinder ague"
	symptom = "shiver"

/datum/plague/lab/laugh
	label = "Fool's flux"
	symptom = "giggle"

/datum/plague/lab/pulse(mob/living/carbon/human/H, now)
	if(now - started >= 10 MINUTES)
		H.clear_plague()
		return
	..()
	if(!silent_carrier && prob(40))
		H.emote(symptom)

/obj/machinery/disposal/cell_feed
	desc = "A pneumatic chute leading into a containment cell."
	var/cell_number

/obj/machinery/disposal/cell_feed/on_update_icon()
	..()
	if(cell_number)
		var/image/label = image('icons/effects/numbers.dmi', "[cell_number]")
		label.pixel_x = 9
		label.pixel_y = 6
		AddOverlays(label)

/obj/structure/closet/xenopathology
	parent_type = /obj/structure/closet/shipping_wall
	name = "specimen supplies"
	desc = "A wall cabinet for specimen supplies and laboratory glassware."

/obj/structure/closet/xenopathology/WillContain()
	return list(
		/obj/item/storage/box/monkeycubes,
		/obj/item/storage/box/beakers,
		/obj/item/storage/box/syringes,
		/obj/item/extinguisher,
		/obj/item/stack/material/phoron = 5
	)

/obj/item/storage/box/pathology
	name = "box of pathology injectors"
	desc = "Six slots cut into grey packing foam."
	icon_state = "syringe"
	startswith = list(/obj/item/pathology_injector = 6)

/obj/item/pathology_injector
	name = "empty pathology injector"
	desc = "A refillable injector with a brass setting ring."
	icon = 'icons/obj/tools/syringe.dmi'
	icon_state = "injector0"
	w_class = ITEM_SIZE_SMALL
	item_flags = ITEM_FLAG_NO_BLUDGEON
	var/datum/plague/lab/strain
	var/remedy = FALSE
	var/ready = FALSE

/obj/item/pathology_injector/proc/set_charge(datum/plague/lab/kind, cure = FALSE, active = FALSE)
	strain = kind
	remedy = cure
	ready = active
	icon_state = strain ? "injector1" : "injector0"
	name = strain ? "[initial(strain.label)] [remedy ? "serum" : "culture"] ([ready ? "ready" : "unfinished"])" : initial(name)

/obj/item/pathology_injector/examine(mob/user, distance)
	. = ..()
	if(!strain)
		to_chat(user, SPAN_NOTICE("Use it on an isolator for a culture or a calibrated analyser for serum."))
	else if(!ready)
		to_chat(user, SPAN_NOTICE("Finish it in the [remedy ? "centrifuge" : "incubator"]."))

/obj/item/pathology_injector/proc/administer(mob/living/carbon/human/H)
	if(!ready || !ispath(strain, /datum/plague/lab) || H.stat == DEAD)
		return FALSE
	if(remedy)
		if(H.plague?.type != strain)
			return FALSE
		H.clear_plague()
		to_chat(H, SPAN_NOTICE("The fever breaks."))
	else
		H.try_plague(strain)
	set_charge(null)
	return TRUE

/obj/item/pathology_injector/use_before(atom/target, mob/user, click_params)
	if(!ishuman(target))
		return ..()
	var/mob/living/carbon/human/H = target
	if(!ready)
		to_chat(user, SPAN_WARNING("The injector isn't ready."))
		return TRUE
	var/zone = check_zone(user.zone_sel.selecting)
	var/allow = H.can_inject(user, zone)
	if(!allow)
		return TRUE
	user.visible_message(SPAN_WARNING("\The [user] prepares to inject \the [H] with \the [src]."))
	if(!user.do_skilled(allow == INJECTION_PORT ? INJECTION_PORT_DELAY : 2 SECONDS, SKILL_MEDICAL, H, do_flags = DO_MEDICAL))
		return TRUE
	if(user.get_active_hand() != src || !user.Adjacent(H) || !H.can_inject(user, zone))
		return TRUE
	var/dose = name
	if(!administer(H))
		to_chat(user, SPAN_WARNING("The injector rejects the dose."))
		return TRUE
	admin_attack_log(user, H, "Injected [dose]", "Injected with [dose]", "used [dose] on")
	user.visible_message(SPAN_WARNING("\The [user] injects \the [H] with [dose]."))
	playsound(src, 'sound/effects/hypospray.ogg', 25)
	return TRUE

/obj/machinery/xenopathology
	icon = 'icons/obj/machines/research/virology.dmi'
	anchored = TRUE
	density = TRUE
	init_flags = 0
	idle_power_usage = 20
	active_power_usage = 150
	var/working_state
	var/instructions
	var/busy = FALSE

/obj/machinery/xenopathology/examine(mob/user, distance)
	. = ..()
	to_chat(user, SPAN_NOTICE(instructions))

/obj/machinery/xenopathology/interface_interact(mob/user)
	to_chat(user, SPAN_NOTICE(instructions))
	return TRUE

/obj/machinery/xenopathology/on_update_icon()
	icon_state = busy && operable() ? working_state : initial(icon_state)

/obj/machinery/xenopathology/proc/run_cycle(obj/item/I, mob/living/user)
	if(busy || inoperable() || !user.Adjacent(src) || user.get_active_hand() != I || !user.IsAdvancedToolUser())
		to_chat(user, SPAN_WARNING("\The [src] is unavailable."))
		return FALSE
	busy = TRUE
	update_use_power(POWER_USE_ACTIVE)
	update_icon()
	var/finished = do_after(user, 3 SECONDS, src, DO_PUBLIC_UNIQUE)
	if(QDELETED(src))
		return FALSE
	busy = FALSE
	update_use_power(POWER_USE_IDLE)
	update_icon()
	return finished && operable() && !QDELETED(I) && user.get_active_hand() == I && user.Adjacent(src)

/obj/machinery/xenopathology/isolator
	name = "strain isolator"
	desc = "A bank of sealed culture cassettes sits behind thick glass."
	icon_state = "isolator"
	working_state = "isolator_processing"
	instructions = "Use an empty pathology injector to select a culture. Finish it in the incubator."

/obj/machinery/xenopathology/isolator/use_tool(obj/item/I, mob/living/user, list/click_params)
	if(!istype(I, /obj/item/pathology_injector))
		return ..()
	var/obj/item/pathology_injector/P = I
	if(P.strain || busy || inoperable())
		to_chat(user, SPAN_WARNING("The isolator must be idle and the injector empty."))
		return TRUE
	var/list/choices = list()
	for(var/datum/plague/lab/kind in subtypesof(/datum/plague/lab))
		choices[initial(kind.label)] = kind
	var/choice = input(user, "Choose a cassette.", name) as null|anything in choices
	if(choice && !QDELETED(P) && !P.strain && run_cycle(P, user))
		P.set_charge(choices[choice])
		to_chat(user, SPAN_NOTICE("Take \the [P] to the incubator."))
	return TRUE

/obj/machinery/xenopathology/analyser
	name = "pathology analyser"
	desc = "A diagnostic cogitator with a socket for a hand scanner."
	icon_state = "analyser"
	working_state = "analyser_processing"
	instructions = "Use a health analyser with a patient's scan, then an empty pathology injector. Finish the serum in the centrifuge."
	var/datum/plague/lab/profile

/obj/machinery/xenopathology/analyser/examine(mob/user, distance)
	. = ..()
	if(profile)
		to_chat(user, SPAN_NOTICE("Serum selected for [initial(profile.label)]."))

/obj/machinery/xenopathology/analyser/use_tool(obj/item/I, mob/living/user, list/click_params)
	if(istype(I, /obj/item/device/scanner/health))
		var/obj/item/device/scanner/health/S = I
		if(run_cycle(S, user))
			profile = S.scan_data ? S.lab_strain : null
			if(profile)
				to_chat(user, SPAN_NOTICE("[initial(profile.label)] detected. Insert an empty pathology injector."))
			else
				to_chat(user, SPAN_WARNING("No matching serum in the archive."))
		return TRUE
	if(!istype(I, /obj/item/pathology_injector))
		return ..()
	var/obj/item/pathology_injector/P = I
	if(!profile || P.strain)
		to_chat(user, SPAN_WARNING(instructions))
	else if(run_cycle(P, user) && !P.strain)
		P.set_charge(profile, TRUE)
		to_chat(user, SPAN_NOTICE("Take \the [P] to the centrifuge."))
	return TRUE

/obj/machinery/xenopathology/incubator
	name = "culture incubator"
	desc = "A small heated chamber with a recessed injector mount."
	icon_state = "incubator"
	working_state = "incubator_on"
	instructions = "Use an unfinished culture from the strain isolator."

/obj/machinery/xenopathology/centrifuge
	name = "serum centrifuge"
	desc = "A brass rotor under a heavy glass lid."
	icon_state = "centrifuge"
	working_state = "centrifuge_moving"
	instructions = "Use unfinished serum from the pathology analyser."

/obj/machinery/xenopathology/use_tool(obj/item/I, mob/living/user, list/click_params)
	if(!istype(I, /obj/item/pathology_injector))
		return ..()
	var/obj/item/pathology_injector/P = I
	if(!P.strain || P.ready || P.remedy != istype(src, /obj/machinery/xenopathology/centrifuge))
		to_chat(user, SPAN_WARNING(instructions))
	else if(run_cycle(P, user))
		P.set_charge(P.strain, P.remedy, TRUE)
		to_chat(user, SPAN_NOTICE("\The [P] is ready for use."))
	return TRUE
