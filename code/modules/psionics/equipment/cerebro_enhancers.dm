/obj/item/clothing/head/helmet/space/psi_amp
	name = "Tzeentchian-Vashtorr Psy-Helm"
	default_quality = QUALITY_AVERAGE
	desc = "A matte black helm with a sealed faceplate."
	knowledge_favour = 20
	icon_state = "cerebro"

	item_state_slots = list(
		slot_l_hand_str = "helmet",
		slot_r_hand_str = "helmet"
		)

	var/amplification_limit
	var/list/psy_focus = list("warp_capacity" = 10, "warp_control" = 5)

/obj/item/clothing/head/helmet/space/psi_amp/examine(mob/user)
	. = ..()
	if(. && amplification_limit)
		to_chat(user, SPAN_NOTICE("Raises spell strength by one grade up to [psyker_grade_name(amplification_limit)]. It grants no new powers."))
	if(. && psy_focus && isliving(user))
		var/mob/living/L = user
		if(!isnull(L.personal_psi_grade()) || istype(L.mind?.chaos_oath, /datum/chaos_oath/tzeentch))
			to_chat(user, SPAN_NOTICE("The helm increases a psyker's Power reserve and steadies their control over the Warp."))

/obj/item/clothing/head/helmet/space/psi_amp/advanced
	name = "advanced psychic amplifier"
	default_quality = QUALITY_AVERAGE
	psy_focus = null
	amplification_limit = PSI_RANK_GAMMA

/obj/item/clothing/head/helmet/space/psi_amp/advanced/exceptional
	name = "exceptional psychic amplifier"
	default_quality = QUALITY_AVERAGE
	amplification_limit = PSI_RANK_BETA

/obj/item/clothing/head/helmet/space/psi_amp/advanced/relic
	name = "relic psychic amplifier"
	default_quality = QUALITY_AVERAGE
	amplification_limit = PSI_RANK_ALPHA

/obj/item/clothing/head/helmet/space/psi_amp/lesser
	min_pressure_protection = null
	name = "psionic amplifier"
	default_quality = QUALITY_AVERAGE
	desc = "A crown constructed from highly Psy-reactive materials, this is used by low-ranking Psykers to boost their abilities, at minor cost to their sanity."
	knowledge_favour = 0
	psy_focus = null
	action_button_name = "Install Boosters"
	icon_state = "amp"
	flags_inv = 0
	body_parts_covered = 0

	var/operating = FALSE
	var/list/boosted_faculties
	var/max_boosted_faculties = 1
	var/boosted_rank = PSI_RANK_ZETA
	var/boosted_psipower = 50

/obj/item/clothing/head/helmet/space/psi_amp/lesser/Initialize()
	. = ..()
	verbs += /obj/item/clothing/head/helmet/space/psi_amp/lesser/proc/integrate

/obj/item/clothing/head/helmet/space/psi_amp/lesser/attack_self(mob/user)

	if(operating)
		return

	if(!canremove)
		deintegrate()
		return

	var/mob/living/carbon/human/H = loc
	if(istype(H) && H.head == src)
		integrate()
		return

	var/choice = input("Select a brainboard to install or remove.","Psionic Amplifier") as null|anything in GLOB.imperial_disciplines
	if(!choice)
		return

	var/removed
	var/slots_left = max_boosted_faculties - LAZYLEN(boosted_faculties)
	var/singleton/psionic_faculty/faculty = SSpsi.get_faculty(choice)
	if(faculty.id in boosted_faculties)
		LAZYREMOVE(boosted_faculties, faculty.id)
		removed = TRUE
	else
		if(slots_left <= 0)
			to_chat(user, SPAN_WARNING("There are no slots left to install brainboards into."))
			return
		LAZYADD(boosted_faculties, faculty.id)
	UNSETEMPTY(boosted_faculties)

	slots_left = max_boosted_faculties - LAZYLEN(boosted_faculties)
	to_chat(user, SPAN_NOTICE("You [removed ? "remove" : "install"] the [choice] brainboard [removed ? "from" : "in"] \the [src]. There [slots_left!=1 ? "are" : "is"] [slots_left] slot\s left."))

/obj/item/clothing/head/helmet/space/psi_amp/lesser/proc/deintegrate()

	set name = "Remove Psi-Amp"
	set desc = "Enhance your brainpower."
	set category = "Psyker"
	set src in usr

	if(operating)
		return

	if(canremove)
		return

	var/mob/living/carbon/human/H = loc
	if(!istype(H) || H.head != src)
		canremove = TRUE
		return

	to_chat(H, SPAN_WARNING("You feel a strange tugging sensation as \the [src] begins removing the device from your brain..."))
	playsound(H, 'sound/weapons/circsawhit.ogg', 50, 1, -1)
	operating = TRUE

	sleep(80)

	if(H.psi)
		H.psi.reset()

	to_chat(H, SPAN_NOTICE("\The [src] chimes quietly as it finishes removing the Daemon from your brain."))

	canremove = TRUE
	operating = FALSE

	verbs -= /obj/item/clothing/head/helmet/space/psi_amp/lesser/proc/deintegrate
	verbs |= /obj/item/clothing/head/helmet/space/psi_amp/lesser/proc/integrate

	action_button_name = "Integrate Psionic Amplifier"
	H.update_action_buttons()

	set_light(0)

/obj/item/clothing/head/helmet/space/psi_amp/lesser/Move()
	var/lastloc = loc
	. = ..()
	if(.)
		var/mob/living/carbon/human/H = lastloc
		if(istype(H) && H.psi)
			H.psi.reset()
		H = loc
		if(!istype(H) || H.head != src)
			canremove = TRUE

/obj/item/clothing/head/helmet/space/psi_amp/lesser/proc/integrate()

	set name = "Integrate Psionic Amplifier"
	set desc = "Enhance your brainpower."
	set category = "Psyker"
	set src in usr

	if(operating)
		return

	if(!canremove)
		return

	if(LAZYLEN(boosted_faculties) < max_boosted_faculties)
		to_chat(usr, SPAN_NOTICE("You still have [max_boosted_faculties - LAZYLEN(boosted_faculties)] facult[LAZYLEN(boosted_faculties) == 1 ? "y" : "ies"] to select. Use \the [src] in-hand to select them."))
		return

	var/mob/living/carbon/human/H = loc
	if(!istype(H) || H.head != src)
		to_chat(usr, SPAN_WARNING("\The [src] must be worn on your head in order to be activated."))
		return

	canremove = FALSE
	operating = TRUE
	to_chat(H, SPAN_WARNING("You feel a series of sharp pinpricks as \the [src] anaesthetises your scalp before drilling down into your brain. Was this a good idea?"))
	playsound(H, 'sound/weapons/circsawhit.ogg', 50, 1, -1)

	sleep(80)

	if(QDELETED(H) || H.head != src || H.HasTrait(/singleton/trait/general/blank))
		operating = FALSE
		canremove = TRUE
		return
	for(var/faculty in boosted_faculties)
		H.set_psi_rank(faculty, boosted_rank, defer_update = TRUE, temporary = TRUE)
	if(H.psi)
		H.psi.update(TRUE)
		H.adjust_warp_power(boosted_psipower)

	to_chat(H, SPAN_NOTICE("You experience a brief but powerful wave of deja vu as \the [src] finishes modifying your brain."))
	verbs |= /obj/item/clothing/head/helmet/space/psi_amp/lesser/proc/deintegrate
	verbs -= /obj/item/clothing/head/helmet/space/psi_amp/lesser/proc/integrate
	operating = FALSE
	action_button_name = "Remove Psionic Amplifier"
	H.update_action_buttons()

	set_light(3, 0.5, l_color = "#880000")
