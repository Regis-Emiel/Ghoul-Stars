#define NURGLE_KIT 'icons/map_project/port/nurgle_kit.dmi'

/obj/item/melee/plague_cleaver
	name = "plague cleaver"
	desc = "A broad iron blade with a split wooden grip."
	icon = NURGLE_KIT
	icon_state = "cleaver"
	item_icons = list(slot_l_hand_str = NURGLE_KIT, slot_r_hand_str = NURGLE_KIT)
	item_state_slots = list(slot_l_hand_str = "cleaver_left", slot_r_hand_str = "cleaver_right")
	force = 24
	armor_penetration = 1
	attack_cooldown = 11
	w_class = ITEM_SIZE_LARGE
	edge = TRUE
	sharp = TRUE
	hitsound = 'sound/weapons/bladeslice.ogg'

/obj/item/melee/rot
	icon = NURGLE_KIT
	w_class = ITEM_SIZE_LARGE
	var/doses = 0

/obj/item/melee/rot/examine(mob/user, distance)
	. = ..()
	if(distance <= 2)
		to_chat(user, SPAN_NOTICE("The reservoir holds [doses] of 2 doses. Fill it from an open bottle of Nurgle's Rot. Each dose takes five units."))

/obj/item/melee/rot/use_tool(obj/item/tool, mob/living/user, list/click_params)
	if(!istype(tool, /obj/item/reagent_containers/glass))
		return ..()
	var/amount = min(2 - doses, round(tool.reagents.get_reagent_amount(/datum/reagent/plague_culture/rot) / 5))
	if(!tool.is_open_container() || !amount)
		to_chat(user, SPAN_WARNING("You cannot fill the reservoir any further from this bottle."))
		return TRUE
	tool.reagents.remove_reagent(/datum/reagent/plague_culture/rot, amount * 5)
	doses += amount
	to_chat(user, SPAN_NOTICE("You fill the reservoir to [doses] of 2 doses."))
	return TRUE

/obj/item/melee/rot/proc/expose(mob/living/carbon/human/victim)
	if(!doses || victim.stat == DEAD || (victim.status_flags & GODMODE) || victim.isSynthetic())
		return
	doses--
	victim.try_plague(/datum/plague/rot)

/obj/item/melee/rot/apply_hit_effect(mob/living/target, mob/living/user, hit_zone, list/impact)
	LAZYINITLIST(impact)
	. = ..(target, user, hit_zone, impact)
	if(!doses || !impact["dealt"] || QDELETED(target) || !ishuman(target))
		return
	var/mob/living/carbon/human/H = target
	var/obj/item/organ/external/limb = H.get_organ(hit_zone)
	if(limb && !BP_IS_ROBOTIC(limb))
		expose(H)

/obj/item/melee/rot/blade
	name = "rot blade"
	desc = "A pitted sword with a hollow fuller and a stoppered glass pommel."
	icon_state = "blade"
	item_icons = list(slot_l_hand_str = NURGLE_KIT, slot_r_hand_str = NURGLE_KIT)
	item_state_slots = list(slot_l_hand_str = "blade_left", slot_r_hand_str = "blade_right")
	force = 18
	armor_penetration = 5
	attack_cooldown = 7
	edge = TRUE
	sharp = TRUE
	hitsound = 'sound/weapons/bladeslice.ogg'

/obj/item/melee/rot/flail
	name = "plague flail"
	desc = "A short chain joins a studded iron ball to the haft. Three holes pierce the hollow head."
	icon_state = "flail"
	item_icons = list(slot_l_hand_str = NURGLE_KIT, slot_r_hand_str = NURGLE_KIT)
	item_state_slots = list(slot_l_hand_str = "flail_left", slot_r_hand_str = "flail_right")
	force = 22
	armor_penetration = 3
	attack_cooldown = 10

/mob/living/carbon/human/proc/grenade_offering(obj/item/vessel)
	var/obj/item/reagent_containers/glass/B = get_active_hand() == vessel ? get_inactive_hand() : get_active_hand()
	if(istype(B) && !QDELETED(B) && B.is_open_container() && B.reagents?.total_volume)
		return B
	to_chat(src, SPAN_WARNING("Hold an open glass bottle with liquid in your other hand."))

/obj/item/plague_grenade
	name = "miasma grenade"
	icon = NURGLE_KIT
	desc = "A thin glass vessel bound in strips of rusted iron."
	icon_state = "grenade"
	item_icons = list(slot_l_hand_str = NURGLE_KIT, slot_r_hand_str = NURGLE_KIT)
	item_state_slots = list(slot_l_hand_str = "grenade_left", slot_r_hand_str = "grenade_right")
	w_class = ITEM_SIZE_SMALL
	force = 0
	throwforce = 0

/obj/item/plague_grenade/proc/fill_from(obj/item/reagent_containers/glass/B)
	create_reagents(B.reagents.total_volume)
	B.reagents.trans_to_holder(reagents, B.reagents.total_volume, safety = TRUE)

/obj/item/plague_grenade/throw_impact(atom/hit_atom)
	if(QDELETED(src))
		return
	visible_message(SPAN_WARNING("[src] shatters against [hit_atom]!"))
	var/turf/T = get_turf(src)
	if(T && reagents?.total_volume)
		var/icon/I = icon('icons/effects/chemsmoke.dmi')
		I += reagents.get_color()
		var/obj/effect/smoke/chem/finite/cloud = new(T, 10 SECONDS, null, I)
		cloud.reagents.maximum_volume = reagents.total_volume
		reagents.trans_to_holder(cloud.reagents, reagents.total_volume, safety = TRUE)
	qdel(src)

/obj/item/shield/riot/metal/rusted
	name = "rusted bulwark"
	desc = "A slab of corroded steel braced with plasteel ribs and a wooden grip."
	icon = NURGLE_KIT
	icon_state = "shield"
	item_icons = list(slot_l_hand_str = NURGLE_KIT, slot_r_hand_str = NURGLE_KIT, slot_back_str = NURGLE_KIT)
	item_state_slots = list(slot_l_hand_str = "shield_left", slot_r_hand_str = "shield_right", slot_back_str = "shield_back")
	force = 16
	throwforce = 10
	max_block = 24
	matter = null

/obj/item/nurgle_icon
	name = "icon of Nurgle"
	desc = "Three brass rings sewn into a ragged green standard."
	icon = NURGLE_KIT
	icon_state = "banner"
	item_icons = list(slot_l_hand_str = NURGLE_KIT, slot_r_hand_str = NURGLE_KIT)
	item_state_slots = list(slot_l_hand_str = "banner_left", slot_r_hand_str = "banner_right")
	w_class = ITEM_SIZE_LARGE
	force = 5

/obj/item/clothing/suit/plague_robes
	name = "plague doctor's robes"
	desc = "A long, stained coat with small glass phials sewn into the lining."
	icon = NURGLE_KIT
	icon_state = "robes"
	item_icons = list(slot_l_hand_str = NURGLE_KIT, slot_r_hand_str = NURGLE_KIT, slot_wear_suit_str = NURGLE_KIT)
	item_state_slots = list(slot_l_hand_str = "robes_left", slot_r_hand_str = "robes_right", slot_wear_suit_str = "robes_worn")
	body_parts_covered = FULL_TORSO|ARMS|LEGS

/obj/item/clothing/suit/armor/pestilent_mail
	name = "pestilent mail"
	desc = "Overlapping scales of green iron stitched onto a padded coat."
	icon = NURGLE_KIT
	icon_state = "mail"
	item_icons = list(slot_l_hand_str = NURGLE_KIT, slot_r_hand_str = NURGLE_KIT, slot_wear_suit_str = NURGLE_KIT)
	item_state_slots = list(slot_l_hand_str = "mail_left", slot_r_hand_str = "mail_right", slot_wear_suit_str = "mail_worn")
	body_parts_covered = FULL_TORSO|ARMS
	slowdown_general = 0.07
	armor = list(
		melee = ARMOR_MELEE_FLAK,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_SMALL,
		bomb = ARMOR_BOMB_THIRTY
	)

/obj/item/clothing/head/helmet/plague
	name = "plague helm"
	desc = "A horned iron helm with amber lenses and a rubber seal around the neck."
	icon = NURGLE_KIT
	icon_state = "helm"
	item_icons = list(slot_l_hand_str = NURGLE_KIT, slot_r_hand_str = NURGLE_KIT, slot_head_str = NURGLE_KIT)
	item_state_slots = list(slot_l_hand_str = "helm_left", slot_r_hand_str = "helm_right", slot_head_str = "helm_worn")
	armor_repair_type = /singleton/armor_repair/carapace
	body_parts_covered = HEAD|FACE|EYES
	flags_inv = HIDEEARS|HIDEEYES|HIDEFACE|BLOCKHAIR
	item_flags = ITEM_FLAG_THICKMATERIAL|ITEM_FLAG_AIRTIGHT
	armor = list(
		melee = ARMOR_MELEE_CARAPACE,
		bullet = ARMOR_BALLISTIC_CARAPACE,
		laser = ARMOR_LASER_CARAPACE,
		energy = ARMOR_ENERGY_RESISTANT,
		bomb = ARMOR_BOMB_THIRTY,
		bio = ARMOR_BIO_SMALL
	)

/obj/item/clothing/suit/armor/blighted_plate
	name = "blighted plate"
	desc = "Thick plates of corroded metal. Swollen folds of flesh bulge through the joints."
	icon = NURGLE_KIT
	icon_state = "plate"
	item_icons = list(slot_l_hand_str = NURGLE_KIT, slot_r_hand_str = NURGLE_KIT, slot_wear_suit_str = NURGLE_KIT)
	item_state_slots = list(slot_l_hand_str = "plate_left", slot_r_hand_str = "plate_right", slot_wear_suit_str = "plate_worn")
	armor_repair_type = /singleton/armor_repair/carapace
	body_parts_covered = FULL_TORSO|ARMS|LEGS
	w_class = ITEM_SIZE_HUGE
	slowdown_general = 0.14
	armor = list(
		melee = ARMOR_MELEE_CARAPACE,
		bullet = ARMOR_BALLISTIC_CARAPACE,
		laser = ARMOR_LASER_CARAPACE,
		energy = ARMOR_ENERGY_RESISTANT,
		bomb = ARMOR_BOMB_THIRTY,
		bio = ARMOR_BIO_SMALL
	)

#undef NURGLE_KIT
