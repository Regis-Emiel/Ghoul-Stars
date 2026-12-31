/obj/item/clothing/accessory/stethoscope
	name = "stethoscope"
	desc = "A medical instrument for listening to the heart and lungs."
	icon_state = "stethoscope"
	accessory_flags = ACCESSORY_REMOVABLE | ACCESSORY_HIGH_VISIBILITY

/obj/item/clothing/accessory/stethoscope/use_after(mob/living/target, mob/living/user)
	if (!ishuman(target) || !istype(user))
		return FALSE
	var/mob/living/carbon/human/H = target
	var/obj/item/organ/organ = H.get_organ(user.zone_sel.selecting)
	if (!organ)
		return TRUE
	user.visible_message(
		SPAN_ITALIC("\The [user] places \the [src] against \the [target]'s [organ.name]."),
		SPAN_NOTICE("You place \the [src] against \the [target]'s [organ.name]. You hear [english_list(organ.listen())].")
	)
	return TRUE
