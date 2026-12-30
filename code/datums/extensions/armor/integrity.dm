#include "repair.dm"

// Wear stays with the item when a plate is moved or its armour extension is rebuilt.
/obj/item
	var/armor_wear = 0
	var/datum/arcane_bindings/bindings

/datum/arcane_bindings
	var/list/counts = list()
	var/total = 0

/proc/binding_bonus(key, count)
	if(!count)
		return 0
	switch(key)
		if("melee")
			return count
		if("bullet", "laser")
			return min(2 * count, 5)
		if("energy", "bomb", "bio", "rad")
			return 5 * count
	return 0

/obj/item/proc/armor_durability()
	// Bindings never change the underlying durability tier.
	return base_armor_durability() + 25 * (bindings?.total || 0)

/obj/item/clothing/proc/can_bind_armour(key)
	if(QDELETED(src) || holographic || !body_parts_covered || !binding_bonus(key, 1))
		return FALSE
	if(!istype(src, /obj/item/clothing/suit/armor) && !istype(src, /obj/item/clothing/head/helmet))
		return FALSE
	if(armor_wear >= armor_durability() || bindings?.counts[key] >= 3)
		return FALSE
	var/datum/extension/armor/protection = get_extension(src, /datum/extension/armor)
	return protection && protection.armor_values?[key] + binding_bonus(key, bindings?.counts[key]) < 100

/obj/item/clothing/proc/bind_armour(key)
	if(!can_bind_armour(key))
		return FALSE
	if(!bindings)
		bindings = new
	bindings.counts[key]++
	bindings.total++
	return TRUE

/obj/item/proc/base_armor_durability()
	return 0

/obj/item/clothing/base_armor_durability()
	if(!body_parts_covered)
		return 0
	var/score = armor?["bullet"] + armor?["laser"] + armor?["melee"]
	if(!score && !armor?["energy"] && !armor?["bomb"])
		return 0
	// Matching powered helmets are one point lower on each of the three ratings.
	var/obj/item/clothing/head/helm = src
	if(istype(helm) && helm.powered_helmet_exposure)
		score += 3
	// Interpolate between basic, primal, flak, carapace, power and Astartes armour.
	if(score <= 53)
		return (score >= 46 || armor?["melee"] >= ARMOR_MELEE_BASIC) ? 100 : 50
	if(score <= 59)
		return round(100 + (score - 53) * 50 / 6, 5)
	if(score <= 64)
		return 150 + (score - 59) * 16
	if(score <= 74)
		return round(230 + (score - 64) * 13, 5)
	if(score <= 84)
		return round(360 + (score - 74) * 24, 5)
	if(score <= 93)
		return round(600 + (score - 84) * 200 / 9, 5)
	return min(900, 800 + (score - 93) * 5)

/obj/item/clothing/suit/armor/ancientpowerarmor/base_armor_durability()
	return 360

/obj/item/clothing/head/helmet/pilgrimhelm/poweredhelm/base_armor_durability()
	return 360

/obj/item/clothing/head/helmet/pilgrimhelm/poweredhelm/berserker/base_armor_durability()
	return 600

/obj/item/clothing/suit/armor/ancientpowerarmor/paladin/base_armor_durability()
	return 450

/obj/item/clothing/head/helmet/pilgrimhelm/poweredhelm/paladin/base_armor_durability()
	return 450

/obj/item/clothing/suit/armor/renegadepowerarmour/militarum/base_armor_durability()
	return 500

/obj/item/clothing/suit/armor/renegadepowerarmour/militarum/siege/base_armor_durability()
	return 550

/obj/item/clothing/head/helmet/pilgrimhelm/poweredhelm/militarum/base_armor_durability()
	return 500

/obj/item/clothing/head/helmet/pilgrimhelm/poweredhelm/militarum/siege/base_armor_durability()
	return 550

/obj/item/clothing/suit/armor/feudal/base_armor_durability()
	return 300

/obj/item/clothing/suit/armor/grim/hiver/base_armor_durability()
	return 100

/obj/item/clothing/suit/armor/grim/hiver/carapace/base_armor_durability()
	return 300

/obj/item/clothing/suit/armor/grim/storage/leather_jacket/base_armor_durability()
	return 100

/obj/item/clothing/suit/armor/grim/toggle/leather_hoodie/base_armor_durability()
	return 100

/obj/item/clothing/suit/leathercoat/base_armor_durability()
	return 100

/obj/item/clothing/accessory/armor_plate/base_armor_durability()
	if(slot == ACCESSORY_SLOT_UTILITY)
		return 130
	return 100 + 20 * (armor["bullet"] + armor["laser"] + armor["melee"])

/obj/item/clothing/accessory/arm_guards/base_armor_durability()
	return 160

/obj/item/clothing/accessory/leg_guards/base_armor_durability()
	return 160

/obj/item/organ/internal/augment/armor/base_armor_durability()
	return 200

/obj/item/organ/internal/augment/armor/skin/base_armor_durability()
	return 360

/obj/item/organ/internal/augment/spine/base_armor_durability()
	return 300

/obj/item/proc/destroyed_armor_effectiveness()
	return 0.65

/obj/item/clothing/accessory/armor_plate/destroyed_armor_effectiveness()
	if(slot == ACCESSORY_SLOT_ARMOR_CHEST && (accessory_flags & ACCESSORY_REMOVABLE))
		return 0.4
	return ..()

/obj/item/proc/armor_effectiveness()
	if(!armor_wear)
		return 1
	var/maximum = armor_durability()
	if(armor_wear >= maximum)
		return destroyed_armor_effectiveness()
	if(armor_wear * 100 >= maximum * 65)
		return 0.8
	return 1

// Split hits use the same armour ratings throughout. Apply the cap once per item.
/proc/commit_armor_wear(list/wear)
	for(var/obj/item/piece in wear)
		if(QDELETED(piece) || wear[piece] <= 0)
			continue
		var/maximum = piece.armor_durability()
		if(maximum)
			piece.armor_wear = min(maximum, piece.armor_wear + min(wear[piece], maximum * 0.3))
