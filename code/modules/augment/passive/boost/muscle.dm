/obj/item/organ/internal/augment/boost/muscle
	buffs = list(SKILL_VIGOR = 2, SKILL_STRENGTH = 1)
	name = "mechanical muscles"
	augment_slots = AUGMENT_LEG
	icon_state = "muscule"
	desc = "Nanofiber tendons powered by an array of actuators increase the speed and agility of the user. The actuators work in pairs, one in each leg."
	augment_flags = AUGMENT_MECHANICAL | AUGMENT_BIOLOGICAL | AUGMENT_SCANNABLE | AUGMENT_INSPECTABLE
	var/obj/item/organ/internal/augment/boost/muscle/other //we need two for these


/obj/item/organ/internal/augment/boost/muscle/proc/get_acrobatics_modifier()
	return other && other.owner == owner && other.is_usable() && is_usable() ? 1 : 0

/obj/item/organ/internal/augment/boost/muscle/onInstall()
	if(!owner || other)
		return
	var/opposite = parent_organ == BP_L_LEG ? BP_R_LEG : BP_L_LEG
	var/obj/item/organ/internal/augment/boost/muscle/pair = owner.internal_organs_by_name["[opposite]_aug"]
	if(!istype(pair) || pair.owner != owner || pair == src)
		return
	other = pair
	pair.other = src
	sync_boost()

/obj/item/organ/internal/augment/boost/muscle/sync_boost()
	var/working = get_acrobatics_modifier()
	if(!owner || working == active)
		return
	active = working
	if(other)
		other.active = working
	owner.set_attribute_modifier("augment_[type]", working ? buffs : null)

/obj/item/organ/internal/augment/boost/muscle/onRemove()
	if(other)
		other.active = FALSE
		other.other = null
		other = null
	..()
