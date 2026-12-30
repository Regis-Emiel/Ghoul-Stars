// WARHAMMER 40k PISTOLS/REVOLVERS

/obj/item/gun/projectile/revolver/imperial
	name = "slug revolver"
	default_quality = QUALITY_AVERAGE
	desc = "A cheap copy of a Boscelot Mercantile revolver. The cylinder holds nine 10mm rounds."
	icon = 'icons/obj/guns/40kproj.dmi'
	icon_state = "snubby"
	item_state = "crevolver"
	caliber = CALIBER_SLUG
	slot_flags = SLOT_BELT|SLOT_HOLSTER
	ammo_type = /obj/item/ammo_casing/pistol
	fire_sound = 'sound/warhammer/guns/fire/revolver_fire.ogg'
	accuracy = 0.3
	fire_delay = 3
	max_shells = 9
	one_hand_penalty = 0
	mag_remove_sound 	= 'sound/warhammer/guns/interact/rev_magout.ogg'
	mag_insert_sound 	= 'sound/warhammer/guns/interact/rev_magin.ogg'
	load_sound = 'sound/warhammer/guns/interact/rev_magin.ogg'

/obj/item/gun/projectile/revolver/imperial/holdout
	name = "holdout revolver"
	default_quality = QUALITY_AVERAGE
	desc = "A nine-shot 7mm revolver with a shortened grip for concealment. It kicks hard for its size."
	icon_state = "mervex"
	item_state = "crevolver"
	caliber = CALIBER_SLUG_SMALL
	ammo_type = /obj/item/ammo_casing/pistol/tech
	fire_sound = 'sound/warhammer/gunshot/auto5.ogg'
	w_class = ITEM_SIZE_NORMAL
	slot_flags = SLOT_BELT|SLOT_HOLSTER|SLOT_POCKET
	accuracy = 0
	fire_delay = 2.9
	max_shells = 9

/obj/item/gun/projectile/revolver/imperial/heavy
	name = "heavy slug revolver"
	default_quality = QUALITY_AVERAGE
	desc = "A seven-shot 15mm revolver carried by Guard officers and officers of the Magistratum."
	icon_state = "slug_revolver"
	item_state = "crevolver"
	caliber = CALIBER_SLUG_MAGNUM
	ammo_type = /obj/item/ammo_casing/magnum
	fire_sound = 'sound/warhammer/guns/fire/revolver_fire.ogg'
	accuracy = 0
	fire_delay = 3.2
	max_shells = 7

/obj/item/gun/projectile/revolver/imperial/heavy/mateba
	name = "mateba heavy slug revolver"
	default_quality = QUALITY_AVERAGE
	desc = "A gunsmith has fitted an eight-chamber cylinder to this heavy 15mm Mateba."
	icon_state = "goldmateba"
	sales_price = 10
	accuracy = 0.3
	fire_delay = 3
	max_shells = 8

/obj/item/gun/projectile/revolver/imperial/heavy/bounty
	name = "sinesias heavy slug revolver"
	default_quality = QUALITY_AVERAGE
	desc = "A finely sighted 15mm Sinesias revolver favoured by bounty hunters."
	icon_state = "necros"
	accuracy = 0.6
	fire_delay = 3.2
	max_shells = 7

/obj/item/gun/projectile/revolver/imperial/heavy/autogun
	name = "custom 8mm ar revolver"
	default_quality = QUALITY_AVERAGE
	desc = "A seven-shot revolver chambered for 8mm AR autogun ammunition. The recoil is punishing."
	icon_state = "hunting_revolver"
	accuracy = 0.3
	fire_delay= 3.4
	max_shells = 7
	ammo_type = /obj/item/ammo_casing/autogun/militarum
	caliber = CALIBER_AUTOGUN

/obj/item/gun/projectile/pistol/slug // Do not get the calibers mixed up. Slug pistols use caliber_slug_magnum.
	name = "slug pistol"
	default_quality = QUALITY_AVERAGE
	desc = "A locally made 15mm slug pistol with a well-fitted slide."
	icon = 'icons/obj/guns/40kproj.dmi'
	icon_state = "crusader_pistol"
	item_state = "pistol"
	fire_sound = 'sound/warhammer/guns/fire/revolver_fire.ogg'
	ammo_type = /obj/item/ammo_casing/magnum
	magazine_type = /obj/item/ammo_magazine/magnum
	allowed_magazines = /obj/item/ammo_magazine/magnum
	slot_flags = SLOT_BELT|SLOT_HOLSTER
	one_hand_penalty = 0
	fire_delay = 3.4
	caliber = CALIBER_SLUG_MAGNUM
	accuracy = -0.5
	origin_tech = list(TECH_COMBAT = 2, TECH_MATERIAL = 2)
	sales_price = 11

/obj/item/gun/projectile/pistol/slug/on_update_icon()
	..()
	if(ammo_magazine)
		icon_state = "crusader_pistol"
		item_state = "pistol"
	else
		icon_state = "crusader_pistol-e"
		item_state = "pistol"

/obj/item/gun/projectile/pistol/slug/old
	name = "grim slug pistol"
	default_quality = QUALITY_AVERAGE
	desc = "An underhive 15mm slug pistol. The slide and frame came from different workshops."
	icon_state = "tacpistol"
	item_state = "pistol"
	fire_delay = 3.3
	accuracy = -2 // This pistol is only ideal for shooting at simple mobs or in CQB.
	sales_price = 15
	caliber = CALIBER_SLUG_MAGNUM
	origin_tech = list(TECH_COMBAT = 2, TECH_MATERIAL = 2)

/obj/item/gun/projectile/pistol/slug/old/on_update_icon()
	..()
	if(ammo_magazine)
		icon_state = "tacpistol"
		item_state = "pistol"
	else
		icon_state = "tacpistol-e"
		item_state = "pistol"

/obj/item/gun/projectile/pistol/slug/shotgun
	name = "maccabian slug pistol"
	quality_profile = QUALITY_MELEE | QUALITY_RECOIL | QUALITY_SPREAD
	default_quality = QUALITY_AVERAGE
	desc = "A Maccabian pistol with a magazine well large enough for an eight-round 16mm shotgun magazine. The recoil is severe."
	icon_state = "mrevolver"
	item_state = "crevolver"
	caliber = "shotgun"
	force = 15
	accuracy = -1
	fire_delay = 3.4
	allowed_magazines = /obj/item/ammo_magazine/shotgunmag
	magazine_type = /obj/item/ammo_magazine/shotgunmag/flechette
	ammo_type = /obj/item/ammo_casing/shotgun
	caliber = CALIBER_SHOTGUN
	fire_sound = 'sound/warhammer/guns/fire/revolver_fire.ogg'

/obj/item/gun/projectile/pistol/slug/shotgun/on_update_icon()
	..()
	if(ammo_magazine)
		icon_state = "mrevolver"
		item_state = "crevolver"
	else
		icon_state = "mrevolver-e"
		item_state = "crevolver"

/obj/item/gun/projectile/pistol/stub
	one_hand_penalty = 1
	name = "kieji stub pistol"
	default_quality = QUALITY_AVERAGE
	desc = "A 10mm stub pistol with the mark of the Kieji workshop still visible on the slide."
	icon = 'icons/obj/guns/40kproj.dmi'
	icon_state = "kieji"
	item_state = "pistol"
	w_class = ITEM_SIZE_NORMAL
	magazine_type = /obj/item/ammo_magazine/pistol
	allowed_magazines = /obj/item/ammo_magazine/pistol
	slot_flags = SLOT_BELT|SLOT_HOLSTER
	caliber = CALIBER_SLUG
	sales_price = 8
	accuracy = 0.3
	fire_delay = 2.8

/obj/item/gun/projectile/pistol/stub/on_update_icon()
	..()
	if(ammo_magazine)
		icon_state = "kieji"
		item_state = "pistol"
	else
		icon_state = "kieji-e"
		item_state = "pistol"

/obj/item/gun/projectile/pistol/stub/snub
	name = "snub-nosed kieji"
	default_quality = QUALITY_AVERAGE
	desc = "A shortened 10mm Kieji with a custom grip and a hair trigger."
	icon_state = "kiejistub"
	item_state = "pistol"
	w_class = ITEM_SIZE_NORMAL
	slot_flags = SLOT_BELT|SLOT_HOLSTER|SLOT_POCKET
	accuracy = 0
	sales_price = 8
	fire_delay = 2.7

/obj/item/gun/projectile/pistol/stub/snub/on_update_icon()
	..()
	if(ammo_magazine)
		icon_state = "kiejistub"
		item_state = "pistol"
	else
		icon_state = "kiejistub-e"
		item_state = "pistol"

/obj/item/gun/projectile/pistol/stub/villiers
	name = "villiers pattern autopistol"
	default_quality = QUALITY_AVERAGE
	desc = "A twin-barrelled 10mm stub pistol favoured by smugglers and hive gangs."
	icon_state = "stub2"
	item_state = "pistol"
	fire_delay = 2.8
	burst = 2
	burst_delay = 1.8
	accuracy = -1
	sales_price = 25

/obj/item/gun/projectile/pistol/stub/villiers/on_update_icon()
	..()
	if(ammo_magazine)
		icon_state = "stub2"
		item_state = "pistol"
	else
		icon_state = "stub2-e"
		item_state = "pistol"

/obj/item/gun/projectile/pistol/stub/talon
	name = "talon stub pistol"
	default_quality = QUALITY_AVERAGE
	desc = "A matt black Mechanicus pistol chambered for 7mm penetrator rounds."
	icon_state = "talon"
	fire_delay = 2.5
	caliber = CALIBER_SLUG_SMALL
	magazine_type = /obj/item/ammo_magazine/pistol/small/ap
	allowed_magazines = /obj/item/ammo_magazine/pistol/small
	auto_eject = 1
	accuracy = 0.5
	silenced = TRUE
	auto_eject_sound = 'sound/weapons/rcd_crossbow.ogg'

/obj/item/gun/projectile/pistol/stub/talon/on_update_icon()
	..()
	if(ammo_magazine)
		icon_state = "talon"
		item_state = "pistol"
	else
		icon_state = "talon-e"
		item_state = "pistol"

/obj/item/gun/projectile/pistol/bolt_pistol
	one_hand_penalty = 1
	name = "garm pattern service bolt pistol"
	default_quality = QUALITY_AVERAGE
	fire_sound = "bolt_pistol"
	desc = "A .50 calibre service bolt pistol built for a human hand. The Garm is popular with commissars of the Officio Prefectus."
	icon = 'icons/obj/guns/40kproj.dmi'
	icon_state = "bpistol"
	item_state = "bpistol"
	wielded_item_state = "bpistol"
	empty_icon = FALSE
	force = 12
	caliber = CALIBER_BOLT_PISTOL
	accuracy = -1.5
	fire_delay = 3.7
	load_method = MAGAZINE
	magazine_type = /obj/item/ammo_magazine/bolt_pistol_magazine
	allowed_magazines = /obj/item/ammo_magazine/bolt_pistol_magazine
	slot_flags = SLOT_BELT|SLOT_HOLSTER
	sales_price = 38

/obj/item/gun/projectile/pistol/bolt_pistol/on_update_icon()
	..()
	icon_state = bolt_pistol_icon()

/obj/item/gun/projectile/pistol/bolt_pistol/proc/bolt_pistol_icon()
	return magazine_icon_state("-10", "-10-e")

/obj/item/gun/projectile/pistol/bolt_pistol/gold
	name = "gold bolt pistol"
	default_quality = QUALITY_AVERAGE
	desc = "A gilded .50 calibre bolt pistol with a grip made to the measure of its owner."
	icon_state = "gpistol"
	force = 13
	caliber = CALIBER_BOLT_PISTOL
	accuracy = -1
	fire_delay = 3.5
	load_method = MAGAZINE
	magazine_type = /obj/item/ammo_magazine/bolt_pistol_magazine
	allowed_magazines = /obj/item/ammo_magazine/bolt_pistol_magazine
	slot_flags = SLOT_BELT|SLOT_BACK
	sales_price = 60

/obj/item/gun/projectile/pistol/bolt_pistol/gold/bolt_pistol_icon()
	return magazine_icon_state("-10", "-e", "0-e")

/obj/item/gun/projectile/pistol/bolt_pistol/drusian
	name = "drusian bolt pistol"
	default_quality = QUALITY_AVERAGE
	desc = "A Drusian .50 calibre sidearm carried by Arbitrators and agents of the Inquisition."
	icon_state = "bbpistol"
	force = 12
	caliber = CALIBER_BOLT_PISTOL
	accuracy = -0.5
	fire_delay = 3.4
	sales_price = 50
	magazine_type = /obj/item/ammo_magazine/bolt_pistol_magazine/ms

/obj/item/gun/projectile/pistol/bolt_pistol/drusian/bolt_pistol_icon()
	return magazine_icon_state(empty_suffix = "")

/obj/item/gun/projectile/pistol/bolt_pistol/sob
	name = "godwyn-de'az bolt pistol" // Ancient relic bolt pistols, high quality.
	default_quality = QUALITY_AVERAGE
	desc = "A .50 calibre bolt pistol of the Adepta Sororitas. A small fleur-de-lys is worked into each grip panel."
	icon_state = "sisterbpistol"
	force = 14
	accuracy = -1
	fire_delay = 3.3
	attack_verb = list ("smited", "struck")
	sales_price = 70

/obj/item/gun/projectile/pistol/bolt_pistol/sob/bolt_pistol_icon()
	return magazine_icon_state(empty_suffix = "")
