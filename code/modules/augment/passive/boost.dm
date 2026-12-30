/obj/item/organ/internal/augment/boost
	icon_state = "booster"
	augment_slots = AUGMENT_HEAD
	var/list/buffs
	var/list/injury_debuffs
	var/active = FALSE
	var/debuffing = FALSE

/obj/item/organ/internal/augment/boost/onRoundstart()
	onInstall()

/obj/item/organ/internal/augment/boost/onInstall()
	if(owner && !active && length(buffs))
		active = TRUE
		debuffing = !is_usable()
		owner.set_attribute_modifier("augment_[type]", debuffing ? injury_debuffs : buffs)

/obj/item/organ/internal/augment/boost/onRemove()
	if(active)
		owner?.remove_attribute_modifier("augment_[type]")
		active = FALSE
		debuffing = FALSE

/obj/item/organ/internal/augment/boost/Destroy()
	onRemove()
	return ..()

/obj/item/organ/internal/augment/boost/proc/debuff()
	debuffing = TRUE
	return owner.set_attribute_modifier("augment_[type]", injury_debuffs)

/obj/item/organ/internal/augment/boost/proc/buff()
	debuffing = FALSE
	return owner.set_attribute_modifier("augment_[type]", buffs)

/obj/item/organ/internal/augment/boost/Process()
	. = ..()
	if(owner)
		sync_boost()

/obj/item/organ/internal/augment/boost/proc/sync_boost()
	if(!active)
		return
	if(!debuffing && !is_usable())
		debuff()
	else if(debuffing && is_usable())
		buff()
