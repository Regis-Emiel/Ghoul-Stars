/obj/item/clothing/suit/armor/astartes //Partial import
	min_pressure_protection = 0
	var/list/integrated_qualities
	armor_repair_type = /singleton/armor_repair/astartes
	default_quality = QUALITY_MASTERWORK
	name = "Astartes Mark VII Power Armour"
	icon = 'icons/obj/clothing/obj_suit.dmi'
	item_icons = list(slot_wear_suit_str = 'icons/mob/32x40/suits.dmi')
	icon_state = "umpowerarmor"
	item_state = "ultrasuit"
	canremove = 1
	allowed = list(/obj/item/ammo_magazine,/obj/item/ammo_casing,/obj/item/cell,/obj/item/gun,/obj/item/clothing/suit/promethium_tank)
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS
	cold_protection = UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS
	min_cold_protection_temperature = SPACE_SUIT_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = SPACE_SUIT_MAX_HEAT_PROTECTION_TEMPERATURE
	flags_inv = HIDEJUMPSUIT|HIDEGLOVES
	siemens_coefficient = 0
	permeability_coefficient = 0.05
	germ_level = 0 //sterile...
	armor = list(
		melee = ARMOR_MELEE_ASTARTES,
		bullet = ARMOR_BALLISTIC_ASTARTES,
		laser = ARMOR_LASER_ASTARTES,
		energy = ARMOR_ENERGY_STRONG,
		rad = ARMOR_RAD_SHIELDED,
		bio = ARMOR_BIO_SHIELDED,
		bomb = ARMOR_BOMB_RESISTANT
		)


// SPESS MUUHREEN TACTICOOL



/obj/item/clothing/suit/armor/astartes/bloodangel
	name = "Astartes Mark VII Power Armour"
	default_quality = QUALITY_MASTERWORK
	desc = "Mark VII plate in the red of the Blood Angels. The pauldron bears the squad marking of a Tactical Marine."
	icon = 'icons/mob/32x40/suits.dmi'
	icon_state = "bangsuit"
	item_state = "bangsuit"

/obj/item/clothing/suit/armor/astartes/bloodangel/lamenter
	name = "Astartes Mark VII Power Armour"
	default_quality = QUALITY_MASTERWORK
	desc = "Yellow battleplate bearing the chequered heraldry of the Lamenters, successors of the Blood Angels."
	icon_state = "lamenterc"
	item_state = "lamenterc"

/obj/item/clothing/suit/armor/astartes/ravenguard
	name = "Astartes Mark VII Power Armour"
	default_quality = QUALITY_MASTERWORK
	desc = "Black battleplate marked with the white raven of the Raven Guard. The squad markings are those of a Tactical Marine."
	icon = 'icons/mob/32x40/suits.dmi'
	icon_state = "ravsuit"
	item_state = "ravsuit"

/obj/item/clothing/suit/armor/astartes/salamander
	name = "Astartes Mark VII Power Armour"
	default_quality = QUALITY_MASTERWORK
	desc = "A suit of green Mark VII plate bearing the drake's head of the Salamanders."
	icon = 'icons/mob/32x40/suits.dmi'
	icon_state = "salsuit"
	item_state = "salsuit"
	max_heat_protection_temperature = SPACE_SUIT_MAX_HEAT_PROTECTION_TEMPERATURE

/obj/item/clothing/suit/armor/astartes/ultramarine
	name = "Astartes Mark VII Power Armour"
	default_quality = QUALITY_MASTERWORK
	desc = "Blue battleplate bearing the white omega of the Ultramarines and the markings of a Tactical Squad."
	icon = 'icons/mob/32x40/suits.dmi'
	icon_state = "ultrasuit"
	item_state = "ultrasuit"

/obj/item/clothing/suit/armor/astartes/ultramarinenew
	name = "Astartes Mark VII Power Armour"
	default_quality = QUALITY_MASTERWORK
	desc = "The white badge of the Ultramarines stands out against the blue of the ceramite."
	icon = 'icons/mob/32x40/suits.dmi'
	icon_state = "ultrac"
	item_state = "ultrac"

/obj/item/clothing/suit/armor/astartes/ultramarine/terminator
	name = "Indomitus Pattern Terminator Armour"
	default_quality = QUALITY_MASTERWORK
	desc = "Tactical Dreadnought armour of the Ultramarines. The great pauldrons rise above the rim of the helm."
	// Only the front of ultraterm is complete.
	icon_state = "ultracap"
	item_state = "ultracap"

/obj/item/clothing/suit/armor/astartes/nightlord
	name = "Astartes Mark VII Power Armour"
	default_quality = QUALITY_MASTERWORK
	desc = "Midnight-blue plate bearing the winged skull of the Night Lords. The old numeral VIII is still visible beneath the paint."
	icon = 'icons/mob/32x40/suits.dmi'
	icon_state = "nightlordc"
	item_state = "nightlordc"

/obj/item/clothing/suit/armor/astartes/alphalegion
	name = "Astartes Mark VII Power Armour"
	default_quality = QUALITY_MASTERWORK
	desc = "The many-headed hydra of the Alpha Legion spreads across the plate. Below it is the numeral XX."
	icon = 'icons/mob/32x40/suits.dmi'
	icon_state = "alphalegc"
	item_state = "alphalegc"

/obj/item/clothing/suit/armor/astartes/worldbearer
	name = "Astartes Mark VII Power Armour"
	default_quality = QUALITY_MASTERWORK
	desc = "Colchisian script covers the crimson plate of the Word Bearers. The old Legion mark reads XVII."
	icon = 'icons/mob/32x40/suits.dmi'
	icon_state = "worldbc"
	item_state = "worldbc"

/obj/item/clothing/suit/armor/astartes/plaguemarine
	name = "Astartes Mark VII Power Armour"
	default_quality = QUALITY_MASTERWORK
	desc = "A Plague Marine's suit of power armour. The seals have swollen in their housings and something seeps from the joints."
	icon = 'icons/mob/32x40/suits.dmi'
	icon_state = "plaguemc"
	item_state = "plaguemc"

// SPESS MUUHREEN SIRGENT

/obj/item/clothing/suit/armor/astartes/sergeant/ravenguard
	name = "Astartes Mark VII Power Armour"
	default_quality = QUALITY_MASTERWORK
	desc = "Gold trim surrounds the rank markings of a Raven Guard sergeant."
	icon = 'icons/mob/32x40/suits.dmi'
	icon_state = "ravcap"
	item_state = "ravcap"

/obj/item/clothing/suit/armor/astartes/sergeant/salamander
	name = "Astartes Mark VII Power Armour"
	default_quality = QUALITY_MASTERWORK
	desc = "A Salamanders sergeant's battleplate. Gold edging follows the curve of the green pauldrons."
	icon = 'icons/mob/32x40/suits.dmi'
	icon_state = "salcap"
	item_state = "salcap"
	max_heat_protection_temperature = SPACE_SUIT_MAX_HEAT_PROTECTION_TEMPERATURE

/obj/item/clothing/suit/armor/astartes/ultramarine/sergeant
	name = "Astartes Mark VII Power Armour"
	default_quality = QUALITY_MASTERWORK
	desc = "Gold-trimmed Mark VII plate bearing the insignia of an Ultramarines sergeant."
	icon_state = "ultracap"
	item_state = "ultracap"

// SPESS MUHREEN SPERM MAN

/obj/item/clothing/suit/armor/astartes/apothecary
	name = "Apothecary's Mark VII Power Armour"
	default_quality = QUALITY_MASTERWORK
	desc = "An Apothecary's suit of power armour with a surgical suite built into the gauntlet."
	var/can_toggle = 1

/obj/item/clothing/suit/armor/astartes/apothecary/bloodangel
	name = "Astartes Mark VII Power Armour"
	default_quality = QUALITY_MASTERWORK
	desc = "The chalice of a Sanguinary Priest of the Blood Angels adorns this suit. A surgical suite folds into the gauntlet."
	icon = 'icons/mob/32x40/suits.dmi'
	icon_state = "bangapoth"
	item_state = "bangapoth"

/obj/item/clothing/suit/armor/astartes/apothecary/ravenguard
	name = "Astartes Mark VII Power Armour"
	default_quality = QUALITY_MASTERWORK
	desc = "A Raven Guard Apothecary's plate with an integrated surgical suite."
	icon = 'icons/mob/32x40/suits.dmi'
	icon_state = "ravapoth"
	item_state = "ravapoth"

/obj/item/clothing/suit/armor/astartes/apothecary/salamander
	name = "Astartes Mark VII Power Armour"
	default_quality = QUALITY_MASTERWORK
	desc = "The drake's head of the Salamanders marks this Apothecary's armour. Surgical tools fold into the gauntlet."
	icon = 'icons/mob/32x40/suits.dmi'
	icon_state = "salapoth"
	item_state = "salapoth"
	max_heat_protection_temperature = SPACE_SUIT_MAX_HEAT_PROTECTION_TEMPERATURE

/obj/item/clothing/suit/armor/astartes/apothecary/ultramarine
	name = "Astartes Mark VII Power Armour"
	default_quality = QUALITY_MASTERWORK
	desc = "An Ultramarines Apothecary's battleplate with a surgical suite built into the arm."
	icon = 'icons/mob/32x40/suits.dmi'
	icon_state = "ultrapoth"
	item_state = "ultrapoth"

// Retracting a weapon deletes the hand item. Its workmanship belongs to the suit.
/obj/item/clothing/suit/armor/astartes/proc/integrated_weapon(path, mob/user)
	var/obj/item/weapon = new path(user)
	if(integrated_qualities?[path])
		weapon.quality = integrated_qualities[path]
	else
		LAZYSET(integrated_qualities, path, weapon.quality)
	return weapon

//SPESS MARINE SUIT
//Integrating the tools to their suit instead of the Narthecium. Since it is buggy, also does not have a proper sprite.

/obj/item/clothing/suit/armor/astartes/apothecary/verb/togglenarthecium()
	set name = "Activate Narthecium"
	set category = "Narthecium"
	set src in usr
	if(usr.stat || usr.restrained())
		return
	if(!can_toggle)
		to_chat(usr,"This tool cannot be toggled!")
		return
	if (!usr.has_free_hand())
		to_chat(usr, "You have no hands free to do that!")
	to_chat(usr,"You activate the chainsaw on your narthecium, getting ready to cut through armor and bone.")
	usr.put_in_hands(integrated_weapon(/obj/item/melee/chain/pcsword/narthecium/apot, usr))

/obj/item/melee/chain/pcsword/narthecium/apot
	name = "Apothecary's Narthecium"
	default_quality = QUALITY_AVERAGE
	desc = "An Apothecary's surgical unit with its own promethium generator. The assembly must be switched on before use."
	icon = 'icons/obj/guardpower_gear_32xOBJ.dmi'
	icon_state = "hypogauntlet_on" // Does not spin. I have no clue why.
	item_state = "hypogauntlet_on"
	item_icons = list(
		slot_l_hand_str = 'icons/map_project/port/field_hand_left.dmi',
		slot_r_hand_str = 'icons/map_project/port/field_hand_right.dmi',
		slot_back_str = 'icons/map_project/port/field_stowed.dmi',
		slot_belt_str = 'icons/map_project/port/field_stowed.dmi',
		slot_s_store_str = 'icons/map_project/port/field_stowed.dmi'
	)
	slot_flags = SLOT_BELT|SLOT_BACK|SLOT_OCLOTHING
	force = 47
	armor_penetration = 10
	base_parry_chance = 45 //apothecary nartheciums can be used for blocking better, due to being essentially a extension of the apothecaries body and being insanely armored.
	attack_cooldown = SLOW_WEAPON_COOLDOWN
	edge = 1
	sharp = 1
	w_class = ITEM_SIZE_HUGE
	slot_flags = SLOT_BELT|SLOT_BACK|SLOT_OCLOTHING
	atom_flags = 0
	obj_flags = OBJ_FLAG_CONDUCTIBLE
	origin_tech = list(TECH_MAGNET = 6, TECH_COMBAT = 6)
	attack_verb = list("attacked", "chopped", "cleaved", "torn", "cut", "slashed", "sliced")
	hitsound = 'sound/weapons/chainsword.ogg'
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS|HEAD

/obj/item/melee/chain/pcsword/narthecium/apot/dropped() //since nodrop is fucked this will deal with it for now.
	..()
	spawn(1) if(src) qdel(src)

/obj/item/clothing/suit/armor/astartes/apothecary/verb/toggledefib()
	set name = "Pull out Electro-Paddles"
	set category = "Narthecium"
	set src in usr
	if(usr.stat || usr.restrained())
		return
	if(!can_toggle)
		to_chat(usr,"This tool cannot be toggled!")
		return
	if (!usr.has_free_hand())
		to_chat(usr, "You have no hands free to do that!")
		return
	to_chat(usr,"You pull out your electro paddles and get ready to shock!")
	usr.put_in_hands(new /obj/item/shockpaddles/narthecium(usr))

/obj/item/shockpaddles/narthecium
	name = "narthecium electro-paddles"
	desc = "Paired shock paddles fed by the narthecium's generator. The contacts are broad enough for an Astartes chest."
	chargecost = 0
	combat = 1
	safety = 0 //if you can zap people with the paddles on harm mode
	chargetime = (0 SECONDS)
	icon_state = "defibpaddles0"
	item_state = "defibpaddles0"
	cooldowntime = (4 SECONDS)

/obj/item/shockpaddles/narthecium/dropped() //since nodrop is fucked this will deal with it for now.
	..()
	spawn(1) if(src) qdel(src)


/obj/item/clothing/suit/armor/astartes/apothecary/verb/togglesaw()
	set name = "Pull out integrated saw"
	set category = "Narthecium"
	set src in usr
	if(usr.stat || usr.restrained())
		return
	if(!can_toggle)
		to_chat(usr,"This tool cannot be toggled!")
		return
	if (!usr.has_free_hand())
		to_chat(usr, "You have no hands free to do that!")
		return
	to_chat(usr,"You grab a small perfurating device from your gloves.")
	usr.put_in_hands(new /obj/item/circular_saw/narthecium(usr))

/obj/item/circular_saw/narthecium
	name = "integrated bone saw"
	desc = "A fine-toothed circular saw on a short arm, built to cut through heavy bone."
/obj/item/circular_saw/narthecium/dropped() //since nodrop is fucked this will deal with it for now.
	..()
	spawn(1) if(src) qdel(src)

/obj/item/clothing/suit/armor/astartes/apothecary/verb/togglemusclefixer()
	set name = "Activate FixOvein"
	set category = "Narthecium"
	set src in usr
	if(usr.stat || usr.restrained())
		return
	if(!can_toggle)
		to_chat(usr,"This tool cannot be toggled!")
		return
	if (!usr.has_free_hand())
		to_chat(usr, "You have no hands free to do that!")
		return
	to_chat(usr,"You call upon the machine spirit of the narthecium to give you it's integrated fixovein supply.")
	usr.put_in_hands(new /obj/item/FixOVein/narthecium(usr))



/obj/item/FixOVein/narthecium
	name = "integrated FixOVein"
	desc = "A fine instrument for repairing damaged vessels. The tissue knits more slowly than a surgeon can place a suture."
/obj/item/FixOVein/narthecium/dropped() //since nodrop is fucked this will deal with it for now.
	..()
	spawn(1) if(src) qdel(src)

/obj/item/clothing/suit/armor/astartes/apothecary/verb/togglebonefixer()
	set name = "Activate Bone Gel"
	set category = "Narthecium"
	set src in usr
	if(usr.stat || usr.restrained())
		return
	if(!can_toggle)
		to_chat(usr,"This tool cannot be toggled!")
		return
	if (!usr.has_free_hand())
		to_chat(usr, "You have no hands free to do that!")
		return
	to_chat(usr,"You pressing the bonegel dispenser button on your narthecium, before noticing it doesn't work, instead, it opens a small hole with a bone gel thingy.")
	usr.put_in_hands(new /obj/item/bonegel/narthecium(usr))


/obj/item/bonegel/narthecium
	name = "Bone Gel Dispenser"
	desc = "A narrow tube feeds bone gel from the reservoir in the gauntlet."
/obj/item/bonegel/narthecium/dropped() //since nodrop is fucked this will deal with it for now.
	..()
	spawn(1) if(src) qdel(src)


/obj/item/clothing/suit/armor/astartes/apothecary/verb/togglebonesetter()
	set name = "Activate Bone Setter"
	set category = "Narthecium"
	set src in usr
	if(usr.stat || usr.restrained())
		return
	if(!can_toggle)
		to_chat(usr,"This tool cannot be toggled!")
		return
	if (!usr.has_free_hand())
		to_chat(usr, "You have no hands free to do that!")
		return
	to_chat(usr,"You activate the integrated bone setting features of the narthecium, its painful and dizzying for a moment, but you feel more concentrated as a bone setter is seemingly materialized in your hands.")
	usr.put_in_hands(new /obj/item/bonesetter/narthecium(usr))


/obj/item/bonesetter/narthecium
	name = "integrated bone setter"
	desc = "Opposed servo-driven jaws hold the ends of a fractured bone in alignment."
/obj/item/bonesetter/narthecium/dropped() //since nodrop is fucked this will deal with it for now.
	..()
	spawn(1) if(src) qdel(src)

/obj/item/clothing/suit/armor/astartes/apothecary/verb/togglescalpelly()
	set name = "Activate Scalpel"
	set category = "Narthecium"
	set src in usr
	if(usr.stat || usr.restrained())
		return
	if(!can_toggle)
		to_chat(usr,"This tool cannot be toggled!")
		return
	if (!usr.has_free_hand())
		to_chat(usr, "You have no hands free to do that!")
		return
	to_chat(usr,"You grab the duct taped scalpel on the narthecium.")
	usr.put_in_hands(new /obj/item/scalpel/narthecium(usr))

/obj/item/scalpel/narthecium
	name = "narthecium scalpel"
	desc = "A fine scalpel mounted alongside the larger incision assembly for delicate work."
/obj/item/scalpel/narthecium/dropped() //since nodrop is fucked this will deal with it for now.
	..()
	spawn(1) if(src) qdel(src)


/obj/item/clothing/suit/armor/astartes/apothecary/verb/togglecauterey()
	set name = "Activate Cautery"
	set category = "Narthecium"
	set src in usr
	if(usr.stat || usr.restrained())
		return
	if(!can_toggle)
		to_chat(usr,"This tool cannot be toggled!")
		return
	if (!usr.has_free_hand())
		to_chat(usr, "You have no hands free to do that!")
		return
	to_chat(usr,"You activate and pull out a servo cautery from the holy narthecium.")
	usr.put_in_hands(new /obj/item/cautery/narthecium(usr))

/obj/item/cautery/narthecium
	name = "Servo-Cautery"
	desc = "A slim cautery with a heat-stained red tip."
/obj/item/cautery/narthecium/dropped() //since nodrop is fucked this will deal with it for now.
	..()
	spawn(1) if(src) qdel(src)

/obj/item/clothing/suit/armor/astartes/apothecary/verb/togglebloodstopper()
	set name = "Activate Servo Hemostat"
	set category = "Narthecium"
	set src in usr
	if(usr.stat || usr.restrained())
		return
	if(!can_toggle)
		to_chat(usr,"This tool cannot be toggled!")
		return
	if (!usr.has_free_hand())
		to_chat(usr, "You have no hands free to do that!")
		return
	to_chat(usr,"You pull out servo hemostats from your narthecium and prepare to activate them.")
	usr.put_in_hands(new /obj/item/hemostat/narthecium(usr))

/obj/item/hemostat/narthecium
	name = "servo-haemostat"
	desc = "A small clamp whose servos keep the jaws closed on a bleeding vessel."
/obj/item/hemostat/narthecium/dropped() //since nodrop is fucked this will deal with it for now.
	..()
	spawn(1) if(src) qdel(src)


/obj/item/clothing/suit/armor/astartes/apothecary/verb/togglefleshpeeler()
	set name = "Activate Duct Tape Retractor"
	set category = "Narthecium"
	set src in usr
	if(usr.stat || usr.restrained())
		return
	if(!can_toggle)
		to_chat(usr,"This tool cannot be toggled!")
		return
	if (!usr.has_free_hand())
		to_chat(usr, "You have no hands free to do that!")
		return
	to_chat(usr,"You SEIZE the retractor on your narthecium from it's duct tape restraints.")
	usr.put_in_hands(new /obj/item/retractor/narthecium(usr))

/obj/item/retractor/narthecium
	name = "narthecium retractor"
	desc = "A pair of blunt hooks on a jointed slide. The hooks hold an incision open while the Apothecary works."
/obj/item/retractor/narthecium/dropped() //since nodrop is fucked this will deal with it for now.
	..()
	spawn(1) if(src) qdel(src)

/obj/item/clothing/suit/armor/astartes/apothecary/verb/togglefleshdestroyer()
	set name = "Activate Blessed IMS"
	set category = "Narthecium"
	set src in usr
	if(usr.stat || usr.restrained())
		return
	if(!can_toggle)
		to_chat(usr,"This tool cannot be toggled!")
		return
	if (!usr.has_free_hand())
		to_chat(usr, "You have no hands free to do that!")
		return
	to_chat(usr,"You activate the integrated incision management systems from your gloves, preparing them to start a incision.")
	usr.put_in_hands(new /obj/item/scalpel/manager/narthecium(usr))

/obj/item/scalpel/manager/narthecium
	name = "Integrated Incision Management System"
	desc = "A compact bank of surgical instruments. The scent of consecrated oil lingers in the hinges."
/obj/item/scalpel/manager/narthecium/dropped() //since nodrop is fucked this will deal with it for now.
	..()
	spawn(1) if(src) qdel(src)

// SPESS MUHREEN TOASTER FUCKER

/obj/item/clothing/suit/armor/astartes/techmarine/bloodangel
	name = "Astartes Mark VII Power Armour"
	default_quality = QUALITY_MASTERWORK
	desc = "The cog of the Mechanicus and the winged blood drop of the Blood Angels mark this Techmarine's armour."
	icon = 'icons/mob/32x40/suits.dmi'
	icon_state = "bangtech"
	item_state = "bangtech"

/obj/item/clothing/suit/armor/astartes/techmarine/ultramarine
	name = "Astartes Mark VII Power Armour"
	default_quality = QUALITY_MASTERWORK
	desc = "A Techmarine's battleplate bearing the cog of Mars and the white omega of the Ultramarines."
	icon = 'icons/mob/32x40/suits.dmi'
	icon_state = "ultratech"
	item_state = "ultratech"

/obj/item/clothing/suit/armor/astartes/techmarine/ravenguard
	name = "Astartes Mark VII Power Armour"
	default_quality = QUALITY_MASTERWORK
	desc = "A white raven identifies the Chapter of the Techmarine who wore this plate."
	icon = 'icons/mob/32x40/suits.dmi'
	icon_state = "ravtech"
	item_state = "ravtech"

/obj/item/clothing/suit/armor/astartes/techmarine/salamander
	name = "Astartes Mark VII Power Armour"
	default_quality = QUALITY_MASTERWORK
	desc = "A Techmarine's suit bearing the drake's head of the Salamanders and the cog of Mars."
	icon = 'icons/mob/32x40/suits.dmi'
	icon_state = "saltech"
	item_state = "saltech"
	max_heat_protection_temperature = SPACE_SUIT_MAX_HEAT_PROTECTION_TEMPERATURE

/obj/item/clothing/suit/armor/astartes/terminator //FINALLY HERE!
	name = "Indomitus Pattern Tactical Dreadnought Armour"
	default_quality = QUALITY_MASTERWORK
	icon = 'icons/mob/32x40/suits.dmi'
	item_icons = list(slot_wear_suit_str = 'icons/mob/32x40/suits.dmi')
	icon_state = "ultracap"
	item_state = "ultracap"
	str_requirement = 25
	canremove = 0
	var/shield_count = 0
	allowed = list(/obj/item/ammo_magazine,/obj/item/ammo_casing,/obj/item/cell,/obj/item/gun,/obj/item/clothing/suit/promethium_tank)
	armor = list(melee = 20, bullet = 60, laser = 60, energy = 60, bomb = 90, bio = 100, rad = 100)
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS
	cold_protection = UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS
	min_cold_protection_temperature = SPACE_SUIT_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = SPACE_SUIT_MAX_HEAT_PROTECTION_TEMPERATURE
	flags_inv = HIDEJUMPSUIT|HIDEGLOVES

/obj/item/clothing/suit/armor/astartes/terminator/shielded //Shielded version
	name = "Indomitus Pattern Tactical Dreadnought Armour"
	default_quality = QUALITY_MASTERWORK
	shield_count = 5

/obj/item/clothing/suit/armor/astartes/terminator/shielded/Initialize()
	. = ..()


/obj/item/clothing/suit/armor/astartes/terminator/shielded/handle_shield(mob/user, damage, atom/damage_source = null, mob/attacker = null, def_zone = null, attack_text = "the attack")
	if(istype(damage_source, /obj/item/projectile) && intercept_projectile(user, attack_text))
		del(damage_source)
	return 0

/obj/item/clothing/suit/armor/astartes/terminator/shielded/proc/intercept_projectile(mob/user, attack_text)
	if(shield_count <= 0)
		user.visible_message("<span class='warning'>[user]'s shield overloads!</span>")
		user.update_inv_wear_suit()
		return FALSE
	shield_count--
	var/datum/effect/spark_spread/s = new
	s.set_up(5, 0, user.loc)
	s.start()
	playsound(user.loc, "sparks", 50, 1)
	user.visible_message("<span class='danger'>[user]'s shields deflect [attack_text] in a shower of sparks!</span>")
	START_PROCESSING(SSobj, src)
	return TRUE

/obj/item/clothing/suit/armor/astartes/terminator/shielded/Destroy()
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/item/clothing/suit/armor/astartes/terminator/shielded/Process()
	if(shield_count < 6) //Set this to whatever you want the max number of charges to be.
		sleep(60) //Timer in between recharge.
		shield_count += 1
		playsound(loc, 'sound/effects/compbeep1.ogg', 50, TRUE)
	if(shield_count  == 6) //Whatever the max charge is, this plays the sound.
		playsound(loc, 'sound/machines/ding.ogg', 50, TRUE)
		STOP_PROCESSING(SSobj, src)
		if(ishuman(loc))
			var/mob/living/carbon/human/C = loc
			C.update_inv_wear_suit()

/obj/item/clothing/suit/armor/astartes/terminator/verb/toggleclaw()
	set name = "Extend Lightning Claws"
	set category = "Equipment"
	set src in usr
	if(usr.stat || usr.restrained())
		return
	else
		to_chat(usr,"You extend your lightning claws.")
		usr.put_in_hands(integrated_weapon(/obj/item/melee/energy/powersword/claw/integrated/terminator, usr))

/obj/item/clothing/suit/armor/astartes/terminator/verb/activatestormbolter()
	set name = "Activate Storm Bolter"
	set category = "Equipment"
	set src in usr
	if(usr.stat || usr.restrained())
		return
	else
		to_chat(usr,"You activate your integrated Storm Bolter.")
		usr.put_in_hands(integrated_weapon(/obj/item/gun/energy/integrated/stormbolter, usr))

/obj/item/clothing/suit/armor/astartes/terminator/verb/togglefist()
	set name = "Activate Power Fist"
	set category = "Equipment"
	set src in usr
	if(usr.stat || usr.restrained())
		return
	else
		to_chat(usr,"You activate your power fist.")
		usr.put_in_hands(integrated_weapon(/obj/item/melee/energy/powersword/fist/integrated/terminator, usr))
