/obj/item/organ/internal/augment/active/item/weapon
	abstract_type = /obj/item/organ/internal/augment/active/item/weapon
	desc = "A retractable weapon assembly for a forearm."
	icon_state = "popout_shotgun"
	augment_slots = AUGMENT_ARM
	augment_flags = AUGMENT_MECHANICAL | AUGMENT_BIOLOGICAL | AUGMENT_SCANNABLE | AUGMENT_INSPECTABLE

/obj/item/organ/internal/augment/active/item/weapon/deploy(as_owner = TRUE)
	var/obj/item/gun/G = item
	if(istype(G) && !G.has_armour_support(owner))
		return FALSE
	return ..()

/obj/item/organ/internal/augment/active/item/weapon/striker
	name = "augmetic las-striker implant"
	action_button_name = "Deploy augmetic las-striker"
	item = /obj/item/gun/energy/lasgun/laspistol/striker

/obj/item/organ/internal/augment/active/item/weapon/heavy
	name = "heavy augmetic las-striker implant"
	action_button_name = "Deploy heavy augmetic las-striker"
	item = /obj/item/gun/energy/lasgun/laspistol/striker/heavy

/obj/item/organ/internal/augment/active/item/weapon/blade
	name = "mounted power blade implant"
	action_button_name = "Deploy mounted power blade"
	item = /obj/item/melee/energy/powersword/mounted

/obj/item/organ/internal/augment/active/item/weapon/plasma_pistol
	name = "augmetic plasma pistol implant"
	action_button_name = "Deploy augmetic plasma pistol"
	item = /obj/item/gun/energy/plasma/pistol/augmetic

/obj/item/organ/internal/augment/active/item/weapon/toxin
	name = "Seolite toxin beamer implant"
	action_button_name = "Deploy Seolite toxin beamer"
	item = /obj/item/gun/energy/augmetic_toxin

/obj/item/organ/internal/augment/active/item/weapon/plasma
	name = "augmetic plasma rifle implant"
	augment_flags = AUGMENT_MECHANICAL | AUGMENT_SCANNABLE | AUGMENT_INSPECTABLE
	action_button_name = "Deploy augmetic plasma rifle"
	item = /obj/item/gun/energy/plasma/augmetic

/obj/item/organ/internal/augment/active/item/weapon/cannon
	name = "augmetic lascannon implant"
	augment_flags = AUGMENT_MECHANICAL | AUGMENT_SCANNABLE | AUGMENT_INSPECTABLE
	action_button_name = "Deploy augmetic lascannon"
	item = /obj/item/gun/energy/lasercannon/augmetic

/obj/item/organ/internal/augment/active/item/weapon/flamer
	name = "mounted heavy flamer implant"
	augment_flags = AUGMENT_MECHANICAL | AUGMENT_SCANNABLE | AUGMENT_INSPECTABLE
	action_button_name = "Deploy mounted heavy flamer"
	item = /obj/item/gun/flamer/astartes/mounted

/obj/item/organ/internal/augment/active/item/weapon/bolter
	name = "mounted heavy bolter implant"
	augment_flags = AUGMENT_MECHANICAL | AUGMENT_SCANNABLE | AUGMENT_INSPECTABLE
	action_button_name = "Deploy mounted heavy bolter"
	item = /obj/item/gun/projectile/automatic/boltrifle/belt/mounted

/obj/item/organ/internal/augment/active/item/popout_shotgun
	name = "pop-out slug cannon"
	desc = "A galvanized steel mechanism that replaces most of the flesh below the elbow. Using the arm's natural range of motion as a hinge, it can be flicked open to reveal a 12-gauge shotgun with room for a single shell."
	action_button_name = "Deploy shotgun"
	icon_state = "popout_shotgun"
	augment_slots = AUGMENT_ARM
	item = /obj/item/gun/projectile/shotgun/popout
	origin_tech = list(TECH_MATERIAL = 3, TECH_COMBAT = 3, TECH_ESOTERIC = 4)
	deploy_sound = 'sound/weapons/guns/interaction/rifle_boltback.ogg'
	retract_sound = 'sound/weapons/guns/interaction/rifle_boltforward.ogg'
	augment_flags = AUGMENT_MECHANICAL | AUGMENT_BIOLOGICAL | AUGMENT_SCANNABLE | AUGMENT_INSPECTABLE


/obj/item/gun/projectile/shotgun/popout
	name = "pop-out slug cannon"
	default_quality = QUALITY_AVERAGE
	desc = "A specialized 12-gauge shotgun concealed in the forearm. A deadly surprise."
	icon = 'icons/obj/augment.dmi'
	icon_state = "popout_shotgun"
	item_state = "coilgun"
	max_shells = 1
	w_class = ITEM_SIZE_HUGE
	force = 5
	obj_flags =  OBJ_FLAG_CONDUCTIBLE
	caliber = CALIBER_SHOTGUN
	load_method = SINGLE_CASING
	ammo_type = /obj/item/ammo_casing/shotgun/kp
	handle_casings = EJECT_CASINGS
	load_sound = 'sound/weapons/guns/interaction/shotgun_instert.ogg'
	has_safety = FALSE // No brakes on this train baby
	unacidable = TRUE


/obj/item/gun/projectile/shotgun/popout/check_accidents(mob/living/user, message, skill_path, fail_chance, no_more_fail, factor)
	return FALSE // Ignore the effects of weapons training for this, since it's special

/obj/item/organ/internal/augment/active/item/weapon/rotary
	name = "rotary stubber implant"
	augment_flags = AUGMENT_MECHANICAL | AUGMENT_SCANNABLE | AUGMENT_INSPECTABLE
	action_button_name = "Deploy rotary stubber"
	item = /obj/item/gun/projectile/automatic/autogun/rotary

/obj/item/organ/internal/augment/active/item/weapon/forearm
	name = "forearm lascannon implant"
	augment_flags = AUGMENT_MECHANICAL | AUGMENT_SCANNABLE | AUGMENT_INSPECTABLE
	action_button_name = "Deploy forearm lascannon"
	item = /obj/item/gun/energy/lasercannon/forearm
