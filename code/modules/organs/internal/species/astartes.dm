/obj/item/organ/internal/black_carapace
	name = "black carapace"
	desc = "Subdermal neural connections link the wearer to Astartes power armour."
	icon_state = "liver"
	organ_tag = BP_BLACK_CARAPACE
	parent_organ = BP_CHEST
	relative_size = 5
	max_damage = 75
	can_be_printed = FALSE
	install_time = 60 SECONDS

/obj/item/organ/internal/liver/astartes
	max_damage = 140
	can_be_printed = FALSE
	install_time = 60 SECONDS

/obj/item/organ/internal/liver/astartes/natural_blood_production()
	. = ..()
	if(. && native_implant(/obj/item/organ/internal/liver/astartes))
		. *= 2.5

/obj/item/organ/internal/larraman
	name = "Larraman's organ"
	desc = "Produces cells that rapidly seal bleeding wounds."
	icon_state = "liver"
	organ_tag = BP_LARRAMAN
	parent_organ = BP_CHEST
	relative_size = 5
	max_damage = 60
	can_be_printed = FALSE
	install_time = 60 SECONDS
	var/next_clot = 0

/obj/item/organ/internal/larraman/Process()
	..()
	if(!owner || owner.stat == DEAD || owner.InStasis() || !is_usable() || world.time < next_clot || owner.is_asystole() || !native_implant(/obj/item/organ/internal/larraman))
		return
	next_clot = world.time + (is_bruised() ? 8 SECONDS : 4 SECONDS)
	for(var/obj/item/organ/external/E in owner.organs)
		if(!(E.status & ORGAN_BLEEDING) || BP_IS_ROBOTIC(E) || E.is_stump() || (E.status & (ORGAN_DEAD | ORGAN_CUT_AWAY)))
			continue
		for(var/datum/wound/W in E.wounds)
			if(!W.bleeding() || W.is_surgical() || W.created + 4 SECONDS > world.time || LAZYLEN(W.embedded_objects))
				continue
			// Deep wounds and torn arteries still need treatment.
			if(W.wound_damage() > 20 || !(W.damage_type in list(INJURY_TYPE_CUT, INJURY_TYPE_PIERCE)))
				continue
			W.bleed_threshold = max(W.bleed_threshold, W.wound_damage())
			W.bleed_timer = 0
			E.update_damages()
			return

/obj/item/organ/internal/kidneys/astartes
	name = "oolitic kidneys"
	max_damage = 140
	can_be_printed = FALSE
	install_time = 60 SECONDS

/obj/item/organ/internal/kidneys/astartes/proc/filtration()
	if(!is_usable() || !native_implant(/obj/item/organ/internal/kidneys/astartes) || owner.stat == DEAD || owner.InStasis())
		return 0
	return is_bruised() ? 0.5 : 1

/mob/living/carbon/human/proc/oolitic_filtration()
	var/obj/item/organ/internal/kidneys/astartes/K = internal_organs_by_name[BP_KIDNEYS]
	return istype(K) ? K.filtration() : 0

/obj/item/organ/internal/eyes/astartes
	name = "eyes with Occulobe implants"
	relative_size = 5
	phoron_guard = 1
	innate_flash_protection = FLASH_PROTECTION_MAJOR
	max_damage = 90
	can_be_printed = FALSE
	install_time = 60 SECONDS

/obj/item/organ/internal/lungs/astartes
	name = "lungs and multi-lung"
	max_damage = 140
	can_be_printed = FALSE
	install_time = 60 SECONDS
	safe_toxins_max = 1

/obj/item/organ/internal/brain/astartes
	name = "brain with Sus-an membrane"
	desc = "A thin membrane covers the brain, allowing voluntary suspended animation."
	relative_size = 85
	damage_reduction = 0.5
	oxygen_reserve = 60
	var/trance_until = 0
	var/trance_ready = 0

/obj/item/organ/internal/brain/astartes/proc/end_trance()
	if(trance_until)
		trance_until = 0
		owner?.SetStasis(0, STASIS_INNATE)

/obj/item/organ/internal/brain/astartes/removed()
	end_trance()
	return ..()

/obj/item/organ/internal/brain/astartes/Destroy()
	end_trance()
	return ..()

/obj/item/organ/internal/brain/astartes/take_internal_damage(amount, silent, damage_already_resisted = FALSE)
	. = ..()
	if(trance_until && !is_usable())
		end_trance()

/obj/item/organ/internal/heart/astartes
	name = "primary heart"
	damage_reduction = 0.5
	max_damage = 85
	can_be_printed = FALSE
	bleed_multiplier = 0.8

/obj/item/organ/internal/heart/astartes/secondary
	name = "secondary heart"
	organ_tag = BP_SECONDARY_HEART
	pump_efficiency = 0.9

/obj/item/organ/internal/heart/astartes/open
	open = 1

/obj/item/organ/internal/progenoid
	name = "thoracic progenoid gland"
	desc = "A gland containing gene-seed used to create new Astartes."
	icon_state = "appendix"
	w_class = ITEM_SIZE_SMALL
	organ_tag = BP_PROGENOID_LOWER
	parent_organ = BP_CHEST
	max_damage = 70
	can_be_printed = FALSE
	install_time = 60 SECONDS
	relative_size = 15

/obj/item/organ/internal/progenoid/upper
	name = "cervical progenoid gland"
	organ_tag = BP_PROGENOID_UPPER
	parent_organ = BP_HEAD
