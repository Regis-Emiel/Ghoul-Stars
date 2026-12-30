/mob/living/carbon/human/monkey/punpun
	name = "Pun Pun"


/mob/living/carbon/human/monkey/punpun/Initialize(mapload)
	. = ..()
	real_name = name
	return INITIALIZE_HINT_LATELOAD


/mob/living/carbon/human/monkey/punpun/LateInitialize(mapload)
	var/obj/item/clothing/C
	if(prob(50))
		C = new /obj/item/clothing/under/punpun(src)
		equip_to_appropriate_slot(C)
	else
		C = new /obj/item/clothing/under/punpants(src)
		C.attach_accessory(null, new/obj/item/clothing/accessory/toggleable/hawaii/random(src))
		equip_to_appropriate_slot(C)
		if(prob(10))
			C = new/obj/item/clothing/head/collectable/petehat(src)
			equip_to_appropriate_slot(C)
