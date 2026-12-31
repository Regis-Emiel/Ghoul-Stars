// WARHAMMER 40k //


/obj/item/ammo_magazine/shotholder
	name = "16mm slug holder"
	desc = "A convenient pouch that holds 16mm slugs."
	icon_state = "shotholder"
	caliber = CALIBER_SHOTGUN
	ammo_type = /obj/item/ammo_casing/shotgun
	matter = list(MATERIAL_STEEL = 1440)
	max_ammo = 8
	multiple_sprites = 1
	sales_price = 224
	var/marking_color

/obj/item/ammo_magazine/shotholder/on_update_icon()
	..()
	ClearOverlays()
	if(marking_color)
		var/image/I = image(icon, "shotholder-marking")
		I.color = marking_color
		AddOverlays(I)

/obj/item/ammo_magazine/shotholder/attack_hand(mob/user)
	if((user.a_intent == I_HURT) && (length(stored_ammo)))
		var/obj/item/ammo_casing/C = stored_ammo[length(stored_ammo)]
		stored_ammo-=C
		user.put_in_hands(C)
		user.visible_message("\The [user] removes \a [C] from [src].", SPAN_NOTICE("You remove \a [C] from [src]."))
		update_icon()
	else
		..()

/obj/item/ammo_magazine/shotholder/ap
	name = "16mm AP slug holder"
	ammo_type = /obj/item/ammo_casing/shotgun/ap
	sales_price = 324

/obj/item/ammo_magazine/shotholder/kp
	name = "16mm KP slug holder"
	ammo_type = /obj/item/ammo_casing/shotgun/kp
	sales_price = 524

/obj/item/ammo_magazine/shotholder/ms
	name = "16mm MS slug holder"
	ammo_type = /obj/item/ammo_casing/shotgun/ms
	sales_price = 344

/obj/item/ammo_magazine/shotholder/shell
	name = "16mm shell holder"
	ammo_type = /obj/item/ammo_casing/shotgun/pellet
	marking_color = COLOR_RED_GRAY
	sales_price = 200

/obj/item/ammo_magazine/shotholder/flechette
	name = "flechette shell holder"
	ammo_type = /obj/item/ammo_casing/shotgun/flechette
	marking_color = COLOR_BLUE
	sales_price = 300

/obj/item/ammo_magazine/shotholder/rubber
	name = "16mm rubber slug holder"
	desc = "A violet-striped pouch for eight 16mm rubber slugs."
	ammo_type = /obj/item/ammo_casing/shotgun/rubber
	marking_color = COLOR_VIOLET
	matter = list(MATERIAL_STEEL = 720)
	sales_price = 180

/obj/item/ammo_magazine/shotholder/beanbag
	name = "beanbag shell holder"
	ammo_type = /obj/item/ammo_casing/shotgun/beanbag
	matter = list(MATERIAL_STEEL = 720)
	marking_color = COLOR_PAKISTAN_GREEN
	sales_price = 150

/obj/item/ammo_magazine/shotholder/flash
	name = "illumination shell holder"
	ammo_type = /obj/item/ammo_casing/shotgun/flash
	matter = list(MATERIAL_STEEL = 360, MATERIAL_GLASS = 360)
	marking_color = COLOR_PALE_YELLOW
	sales_price = 150

/obj/item/ammo_magazine/shotholder/stun
	name = "stun shell holder"
	ammo_type = /obj/item/ammo_casing/shotgun/stunshell
	matter = list(MATERIAL_STEEL = 1440, MATERIAL_GLASS = 2880)
	marking_color = COLOR_MUZZLE_FLASH
	sales_price = 300

/obj/item/ammo_magazine/shotholder/empty
	name = "16mm ammunition holder"
	matter = list(MATERIAL_STEEL = 250)
	initial_ammo = 0
	sales_price = 50

/obj/item/ammo_magazine/shotgunmag
	name = "16mm shotgun magazine"
	desc = "A detachable magazine for eight 16mm shells. It fits the Maccabian slug pistol."
	icon_state = "drum"
	caliber = CALIBER_SHOTGUN
	mag_type = MAGAZINE
	ammo_type = /obj/item/ammo_casing/shotgun
	matter = list(MATERIAL_STEEL = 2400)
	max_ammo = 8
	multiple_sprites = TRUE
	sales_price = 300

/obj/item/ammo_magazine/shotgunmag/ap
	desc = "An eight-round magazine for 16mm armour-piercing slugs."
	ammo_type = /obj/item/ammo_casing/shotgun/ap
	sales_price = 400

/obj/item/ammo_magazine/shotgunmag/kp
	desc = "An eight-round magazine for 16mm KP slugs."
	ammo_type = /obj/item/ammo_casing/shotgun/kp
	sales_price = 700

/obj/item/ammo_magazine/shotgunmag/ms
	desc = "An eight-round magazine for 16mm MS slugs."
	ammo_type = /obj/item/ammo_casing/shotgun/ms
	sales_price = 500

/obj/item/ammo_magazine/shotgunmag/shot
	labels = list("shot")
	ammo_type = /obj/item/ammo_casing/shotgun/pellet
	sales_price = 250

/obj/item/ammo_magazine/shotgunmag/flechette
	labels = list("flechette")
	ammo_type = /obj/item/ammo_casing/shotgun/flechette
	sales_price = 400

/obj/item/ammo_magazine/shotgunmag/beanbag
	labels = list("beanbag")
	ammo_type = /obj/item/ammo_casing/shotgun/beanbag
	sales_price = 250

/obj/item/ammo_magazine/machine_pistol
	name = "10mm machine pistol magazine"
	icon_state = "machine_pistol"
	mag_type = MAGAZINE
	ammo_type = /obj/item/ammo_casing/pistol
	matter = list(MATERIAL_STEEL = 1200)
	caliber = CALIBER_SLUG
	max_ammo = 31
	multiple_sprites = 1
	sales_price = 300

/obj/item/ammo_magazine/machine_pistol/empty
	initial_ammo = 0

/obj/item/ammo_magazine/smg
	name = "10mm Raptor magazine"
	icon_state = "smg"
	origin_tech = list(TECH_COMBAT = 2)
	mag_type = MAGAZINE
	caliber = CALIBER_SLUG
	matter = list(MATERIAL_STEEL = 1500)
	ammo_type = /obj/item/ammo_casing/pistol
	max_ammo = 37
	multiple_sprites = 1
	sales_price = 300

/obj/item/ammo_magazine/smg/empty
	initial_ammo = 0
	sales_price = 100

/obj/item/ammo_magazine/smg/ap
	name = "10mm AP Raptor magazine"
	ammo_type = /obj/item/ammo_casing/pistol/ap
	sales_price = 400

/obj/item/ammo_magazine/smg/kp
	name = "10mm KP Raptor magazine"
	ammo_type = /obj/item/ammo_casing/pistol/kp
	sales_price = 700

/obj/item/ammo_magazine/smg/ms
	name = "10mm MS Raptor magazine"
	ammo_type = /obj/item/ammo_casing/pistol/ms
	sales_price = 600

/obj/item/ammo_magazine/speedloader/clip
	name = "8mm AR stripper clip"
	desc = "A stripper clip for 8mm AR cartridges."
	icon_state = "clip"
	caliber = CALIBER_AUTOGUN
	ammo_type = /obj/item/ammo_casing/rifle
	matter = list(MATERIAL_STEEL = 1800)
	max_ammo = 10
	multiple_sprites = 1
	sales_price = 150

/obj/item/ammo_magazine/speedloader/clip/stub
	name = "12mmR stripper clip"
	desc = "A clip for loading 12mmR stub rifles."
	caliber = CALIBER_STUB
	ammo_type = /obj/item/ammo_casing/sniper
	max_ammo = 9
	multiple_sprites = 1
	sales_price = 200

/obj/item/ammo_magazine/speedloader/clip/stub/ap
	name = "12mmR AP stripper clip"
	ammo_type = /obj/item/ammo_casing/sniper/ap
	sales_price = 300

/obj/item/ammo_magazine/speedloader/clip/stub/kp
	name = "12mmR KP stripper clip"
	ammo_type = /obj/item/ammo_casing/sniper/kp
	sales_price = 600

/obj/item/ammo_magazine/speedloader/clip/stub/ms
	name = "12mmR MS stripper clip"
	ammo_type = /obj/item/ammo_casing/sniper/ms
	sales_price = 500

/obj/item/ammo_magazine/speedloader/clip/sniper
	name = "15mmR stripper clip"
	desc = "A stripper clip for 15mmR sniper ammunition."
	caliber = CALIBER_SNIPER
	ammo_type = /obj/item/ammo_casing/shell
	max_ammo = 7
	multiple_sprites = 1
	sales_price = 350

/obj/item/ammo_magazine/speedloader/clip/sniper/apds
	name = "15mmR APDS stripper clip"
	desc = "A clip of 15mmR discarding sabot rounds."
	ammo_type = /obj/item/ammo_casing/shell/apds
	max_ammo = 7
	sales_price = 650

/obj/item/ammo_magazine/speedloader/clip/sniper/shred
	name = "15mmR shredder stripper clip"
	desc = "A clip of 15mmR shredder rounds."
	ammo_type = /obj/item/ammo_casing/shell/shred
	max_ammo = 7
	sales_price = 850

/obj/item/ammo_magazine/speedloader/clip/sniper/knockout
	name = "15mmR neurotoxin stripper clip"
	desc = "A clip of 15mmR rounds carrying a neurotoxin."
	ammo_type = /obj/item/ammo_casing/shell/knockout
	max_ammo = 5
	sales_price = 950

/obj/item/ammo_magazine/speedloader/clip/sniper/xenos
	name = "xenos munitions rod"
	desc = "A metal munitions rod for xenos weapons."
	ammo_type = /obj/item/ammo_casing/xenos/bos
	max_ammo = 3
	sales_price = 600 // It's just a special metal rod for xenos railguns.

// STANDARD PATTERN
/obj/item/ammo_magazine/speedloader
	name = "10mm speed loader"
	desc = "A speed loader for 10mm revolvers."
	icon_state = "spdloader"
	caliber = CALIBER_SLUG
	ammo_type = /obj/item/ammo_casing/pistol
	matter = list(MATERIAL_STEEL = 1260)
	max_ammo = 9
	multiple_sprites = 1
	sales_price = 150

/obj/item/ammo_magazine/speedloader/rubber
	labels = list("rubber")
	ammo_type = /obj/item/ammo_casing/pistol/rubber
	sales_price = 100

/obj/item/ammo_magazine/speedloader/revolver
	name = "15mm speed loader"
	desc = "A speed loader for revolvers."
	icon_state = "spdloader_magnum"
	caliber = CALIBER_SLUG_MAGNUM
	ammo_type = /obj/item/ammo_casing/magnum
	matter = list(MATERIAL_STEEL = 1440)
	max_ammo = 7
	multiple_sprites = 1
	sales_price = 200

/obj/item/ammo_magazine/speedloader/revolver/ap
	name = "15mm AP speed loader"
	ammo_type = /obj/item/ammo_casing/magnum/ap
	sales_price = 250

/obj/item/ammo_magazine/speedloader/revolver/kp
	name = "15mm KP speed loader"
	ammo_type = /obj/item/ammo_casing/magnum/kp
	sales_price = 500

/obj/item/ammo_magazine/speedloader/revolver/ms
	name = "15mm MS speed loader"
	ammo_type = /obj/item/ammo_casing/magnum/ms
	sales_price = 350

/obj/item/ammo_magazine/speedloader/militarum
	name = "8mm AR speed loader"
	desc = "A seven-round loader for a revolver chambered in 8mm AR."
	icon_state = "spdloader_magnum"
	caliber = CALIBER_AUTOGUN
	ammo_type = /obj/item/ammo_casing/autogun/militarum
	matter = list(MATERIAL_STEEL = 1440)
	max_ammo = 7
	multiple_sprites = 1
	sales_price = 250

/obj/item/ammo_magazine/speedloader/militarum/ap
	name = "8mm AR AP speed loader"
	ammo_type = /obj/item/ammo_casing/autogun/militarum/ap
	sales_price = 300

/obj/item/ammo_magazine/speedloader/militarum/kp
	name = "8mm AR KP speed loader"
	ammo_type = /obj/item/ammo_casing/autogun/militarum/kp
	sales_price = 550

/obj/item/ammo_magazine/speedloader/militarum/ms
	name = "8mm AR MS speed loader"
	ammo_type = /obj/item/ammo_casing/autogun/militarum/ms
	sales_price = 400

/obj/item/ammo_magazine/speedloader/small
	name = "7mm speed loader"
	icon_state = "spdloader_small"
	caliber = CALIBER_SLUG_SMALL
	ammo_type = /obj/item/ammo_casing/pistol/tech
	matter = list(MATERIAL_STEEL = 1060)
	max_ammo = 9
	multiple_sprites = 1
	sales_price = 150

/obj/item/ammo_magazine/pistol
	name = "10mm slug magazine"
	desc = "A detachable magazine for 10mm stub pistols."
	icon_state = "pistol_mag"
	origin_tech = list(TECH_COMBAT = 2)
	mag_type = MAGAZINE
	caliber = CALIBER_SLUG
	matter = list(MATERIAL_STEEL = 750)
	ammo_type = /obj/item/ammo_casing/pistol
	max_ammo = 15
	multiple_sprites = 1
	sales_price = 250

/obj/item/ammo_magazine/pistol/ap
	name = "10mm AP stub magazine"
	desc = "A 10mm stub pistol magazine marked AP."
	ammo_type = /obj/item/ammo_casing/pistol/ap
	sales_price = 300

/obj/item/ammo_magazine/pistol/kp
	name = "10mm KP stub magazine"
	desc = "A 10mm stub pistol magazine marked KP."
	ammo_type = /obj/item/ammo_casing/pistol/kp
	sales_price = 450

/obj/item/ammo_magazine/pistol/ms
	name = "10mm MS stub magazine"
	desc = "A 10mm stub pistol magazine marked MS."
	ammo_type = /obj/item/ammo_casing/pistol/ms
	sales_price = 375

/obj/item/ammo_magazine/pistol/empty
	initial_ammo = 0
	sales_price = 100

/obj/item/ammo_magazine/pistol/rubber
	labels = list("rubber")
	ammo_type = /obj/item/ammo_casing/pistol/rubber
	sales_price = 150

/obj/item/ammo_magazine/pistol/double
	name = "doublestack pistol magazine"
	icon_state = "pistol_mag"
	matter = list(MATERIAL_STEEL = 1050)
	max_ammo = 19
	sales_price = 300

/obj/item/ammo_magazine/pistol/double/rubber
	labels = list("rubber")
	ammo_type = /obj/item/ammo_casing/pistol/rubber
	sales_price = 250

/obj/item/ammo_magazine/pistol/double/practice
	labels = list("practice")
	ammo_type = /obj/item/ammo_casing/pistol/practice
	sales_price = 220

/obj/item/ammo_magazine/pistol/small
	name = "7mm slug magazine"
	desc = "A slim 7mm magazine for small pistols and Scipio rifles."
	icon_state = "holdout"
	matter = list(MATERIAL_STEEL = 480)
	caliber = CALIBER_SLUG_SMALL
	ammo_type = /obj/item/ammo_casing/pistol/tech
	max_ammo = 17
	sales_price = 250

/obj/item/ammo_magazine/pistol/small/ap
	name = "7mm AP slug magazine"
	desc = "A 7mm pistol magazine marked AP."
	ammo_type = /obj/item/ammo_casing/pistol/tech/ap
	sales_price = 300

/obj/item/ammo_magazine/pistol/small/kp
	name = "7mm KP slug magazine"
	desc = "A 7mm pistol magazine marked KP."
	ammo_type = /obj/item/ammo_casing/pistol/tech/kp
	sales_price = 450

/obj/item/ammo_magazine/pistol/small/ms
	name = "7mm MS slug magazine"
	desc = "A 7mm pistol magazine marked MS."
	ammo_type = /obj/item/ammo_casing/pistol/tech/ms
	sales_price = 375

/obj/item/ammo_magazine/pistol/small/empty
	initial_ammo = 0
	sales_price = 100

/obj/item/ammo_magazine/magnum
	name = "15mm slug magazine"
	icon_state = "magnum"
	origin_tech = list(TECH_COMBAT = 2)
	mag_type = MAGAZINE
	caliber = CALIBER_SLUG_MAGNUM
	matter = list(MATERIAL_STEEL = 1680)
	ammo_type = /obj/item/ammo_casing/magnum
	max_ammo = 12
	multiple_sprites = 1
	sales_price = 300

/obj/item/ammo_magazine/magnum/ap
	name = "15mm AP slug magazine"
	desc = "A 15mm slug magazine marked AP."
	ammo_type = /obj/item/ammo_casing/magnum/ap
	sales_price = 400

/obj/item/ammo_magazine/magnum/kp
	name = "15mm KP slug magazine"
	desc = "A 15mm slug magazine marked KP."
	ammo_type = /obj/item/ammo_casing/magnum/kp
	sales_price = 600

/obj/item/ammo_magazine/magnum/ms
	name = "15mm MS slug magazine"
	desc = "A 15mm slug magazine marked MS."
	ammo_type = /obj/item/ammo_casing/magnum/ms
	sales_price = 500

/obj/item/ammo_magazine/magnum/empty
	initial_ammo = 0
	sales_price = 150


/obj/item/ammo_magazine/autogun
	name = "8mm AR magazine"
	icon_state = "5556"
	mag_type = MAGAZINE
	caliber = CALIBER_AUTOGUN
	matter = list(DEFAULT_WALL_MATERIAL = 1800)
	ammo_type = /obj/item/ammo_casing/autogun
	max_ammo = 33
	multiple_sprites = 1
	sales_price = 500

/obj/item/ammo_magazine/autogun/ap
	name = "8mm AR AP magazine"
	ammo_type = /obj/item/ammo_casing/autogun/ap
	sales_price = 700

/obj/item/ammo_magazine/autogun/kp
	name = "8mm AR KP magazine"
	ammo_type = /obj/item/ammo_casing/autogun/kp
	sales_price = 1000

/obj/item/ammo_magazine/autogun/ms
	name = "8mm AR MS magazine"
	ammo_type = /obj/item/ammo_casing/autogun/ms
	sales_price = 850

/obj/item/ammo_magazine/autogun/militarum
	name = "8mm AR Militarum magazine"
	icon_state = "5556"
	color = COLOR_DARK_GUNMETAL
	mag_type = MAGAZINE
	caliber = CALIBER_AUTOGUN
	matter = list(DEFAULT_WALL_MATERIAL = 1800)
	ammo_type = /obj/item/ammo_casing/autogun/militarum
	max_ammo = 37
	multiple_sprites = 1
	sales_price = 550

/obj/item/ammo_magazine/autogun/militarum/ap
	name = "8mm AR AP Militarum magazine"
	ammo_type = /obj/item/ammo_casing/autogun/militarum/ap
	sales_price = 750

/obj/item/ammo_magazine/autogun/militarum/kp
	name = "8mm AR KP Militarum magazine"
	ammo_type = /obj/item/ammo_casing/autogun/militarum/kp
	sales_price = 1100

/obj/item/ammo_magazine/autogun/militarum/ms
	name = "8mm AR MS Militarum magazine"
	ammo_type = /obj/item/ammo_casing/autogun/militarum/ms
	sales_price = 1000

/obj/item/ammo_magazine/galvanic
	name = "Arkhan galvanic magazine"
	icon_state = "T38"
	mag_type = MAGAZINE
	caliber = CALIBER_GALVANIC
	max_ammo = 7
	multiple_sprites = 1
	ammo_type = /obj/item/ammo_casing/galvanic

/obj/item/ammo_magazine/galvanic/fire
	name = "Arkhan galvanic incendiary magazine"
	ammo_type = /obj/item/ammo_casing/galvanic/fire

/obj/item/ammo_magazine/galvanic/emp
	name = "Arkhan galvanic EMP magazine"
	ammo_type = /obj/item/ammo_casing/galvanic/emp

/obj/item/ammo_magazine/railrifle
	name = "Tau rail magazine"
	icon_state = "rcd"
	mag_type = MAGAZINE
	caliber = CALIBER_RAILRIFLE
	max_ammo = 5
	ammo_type = /obj/item/ammo_casing/railrifle

/obj/item/ammo_magazine/lp338
	name = "Lapua Magnum magazine"
	icon_state = "needler"
	mag_type = MAGAZINE
	caliber = CALIBER_LP338
	max_ammo = 10
	multiple_sprites = 1
	ammo_type = /obj/item/ammo_casing/lp338

/obj/item/ammo_magazine/lp338/jhp
	name = "Lapua Magnum JHP magazine"
	ammo_type = /obj/item/ammo_casing/lp338/jhp

/obj/item/ammo_magazine/needler
	name = "needler magazine"
	icon_state = "needler"
	mag_type = MAGAZINE
	caliber = CALIBER_NEEDLER
	max_ammo = 5
	multiple_sprites = 1
	ammo_type = /obj/item/ammo_casing/needler

/obj/item/ammo_magazine/exitus
	name = "Exitus magazine"
	icon_state = "tinyersatz"
	mag_type = MAGAZINE
	caliber = CALIBER_EXITUS
	max_ammo = 5
	multiple_sprites = 1
	ammo_type = /obj/item/ammo_casing/exitus

/obj/item/ammo_magazine/exitus/explosive
	name = "Exitus explosive magazine"
	ammo_type = /obj/item/ammo_casing/exitus/explosive

/obj/item/ammo_magazine/exitus/fire
	name = "Exitus incendiary magazine"
	ammo_type = /obj/item/ammo_casing/exitus/fire

/obj/item/ammo_magazine/exitus/toxin
	name = "Exitus toxin magazine"
	ammo_type = /obj/item/ammo_casing/exitus/toxin

/obj/item/ammo_magazine/autogunheavy
	caliber = CALIBER_AUTOGUN
	mag_type = MAGAZINE
	name = "8mm AR stubber box"
	icon_state = "hmg"
	multiple_sprites = 1
	max_ammo = 58
	ammo_type = /obj/item/ammo_casing/autogun/militarum
	sales_price = 700

/obj/item/ammo_magazine/autogunheavy/ap
	name = "8mm AR AP stubber box"
	ammo_type = /obj/item/ammo_casing/autogun/militarum/ap
	sales_price = 950

/obj/item/ammo_magazine/autogunheavy/kp
	name = "8mm AR KP stubber box"
	ammo_type = /obj/item/ammo_casing/autogun/militarum/kp
	sales_price = 1500

/obj/item/ammo_magazine/autogunheavy/ms
	name = "8mm AR MS stubber box"
	ammo_type = /obj/item/ammo_casing/autogun/militarum/ms
	sales_price = 1300

/obj/item/ammo_magazine/heavy
	name = "10mm AR magazine"
	mag_type = MAGAZINE
	max_ammo = 25
	icon_state = "5556"
	multiple_sprites = 1
	caliber = CALIBER_AUTOHEAVY
	ammo_type = /obj/item/ammo_casing/heavy
	sales_price = 600

/obj/item/ammo_magazine/heavy/ap
	name = "10mm AR AP magazine"
	ammo_type = /obj/item/ammo_casing/heavy/ap
	sales_price = 800

/obj/item/ammo_magazine/heavy/kp
	name = "10mm AR KP magazine"
	ammo_type = /obj/item/ammo_casing/heavy/kp
	sales_price = 1200

/obj/item/ammo_magazine/heavy/ms
	name = "10mm AR MS magazine"
	ammo_type = /obj/item/ammo_casing/heavy/ms
	sales_price = 1100

/obj/item/ammo_magazine/radcarbine
	name = "radium carbine magazine"
	icon_state = "LMG-mag"
	empty_icon_state = "LMG-mag_empty"
	origin_tech = list(TECH_COMBAT = 2)
	mag_type = MAGAZINE
	caliber = "rad"
	matter = list(DEFAULT_WALL_MATERIAL = 1260)
	ammo_type = /obj/item/ammo_casing/radcarbine
	max_ammo = 20
	multiple_sprites = 1
	sales_price = 500

/obj/item/ammo_magazine/radcarbine/radpistol
	name = "radium pistol magazine"
	icon_state = "mg08"
	empty_icon_state = null
	origin_tech = list(TECH_COMBAT = 2)
	mag_type = MAGAZINE
	caliber = "rad"
	matter = list(DEFAULT_WALL_MATERIAL = 1260)
	ammo_type = /obj/item/ammo_casing/radcarbine/radpistol
	max_ammo = 10
	multiple_sprites = 1
	sales_price = 350

/obj/item/ammo_magazine/pulsemag
	name = "Pulse Matter Cartridge"
	icon_state = "tinyersatz"
	origin_tech = list(TECH_COMBAT = 3)
	mag_type = MAGAZINE
	caliber = "pmag"
	matter = list(DEFAULT_WALL_MATERIAL = 1260)
	ammo_type = /obj/item/ammo_casing/pmag
	max_ammo = 9
	multiple_sprites = 1
	sales_price = 1000

/* ork mags */

/obj/item/ammo_magazine/ripper
	name = "ripper scattershot drum"
	desc = "A spring-fed drum holding fifteen scatter shells."
	icon_state = "drum"
	mag_type = MAGAZINE
	caliber = CALIBER_RIPPER
	ammo_type = /obj/item/ammo_casing/ripper
	max_ammo = 15
	multiple_sprites = TRUE

/obj/item/ammo_magazine/ripper/slug
	name = "ripper slug drum"
	desc = "A drum of fifteen solid slugs for an Ogryn ripper gun."
	ammo_type = /obj/item/ammo_casing/ripper/slug

/obj/item/ammo_magazine/ripper/empty
	initial_ammo = 0

/obj/item/ammo_magazine/ork/slugga
	name = "slugga magazine"
	desc = "ALL DA LI'L PISTALS USE DIS ONE YA GIT!"
	icon_state = "slugga"
	mag_type = MAGAZINE
	caliber = CALIBER_SLUGGA
	matter = list(DEFAULT_WALL_MATERIAL = 1260)
	ammo_type = /obj/item/ammo_casing/ork
	max_ammo = 10
	multiple_sprites = 1
	sales_price = 100

/obj/item/ammo_magazine/ork/slugga/empty
	initial_ammo = 0
	sales_price = 10

/obj/item/ammo_magazine/ork/shoota
	name = "shoota magazine"
	desc = "DIS ONE'S FOR DA BIG UN SHOOTAS WITH DA ROIFLE BOOLETS!"
	icon_state = "shoota"
	mag_type = MAGAZINE
	caliber = CALIBER_SHOOTA
	matter = list(DEFAULT_WALL_MATERIAL = 1260)
	ammo_type = /obj/item/ammo_casing/ork/shoota
	max_ammo = 75
	multiple_sprites = 1
	sales_price = 200

/obj/item/ammo_magazine/ork/big_shoota
	name = "big shoota magazine"
	desc = "A reinforced box of heavy cartridges for a big shoota."
	icon_state = "shoota"
	mag_type = MAGAZINE
	caliber = CALIBER_BIG_SHOOTA
	ammo_type = /obj/item/ammo_casing/ork/big_shoota
	max_ammo = 48
	multiple_sprites = TRUE
	sales_price = 250

/obj/item/ammo_magazine/ork/big_shoota/empty
	initial_ammo = 0
	sales_price = 20

/obj/item/ammo_magazine/ork/shoota/empty
	initial_ammo = 0
	sales_price = 20

/obj/item/ammo_magazine/assault_cannon
	name = "assault cannon belt box"
	desc = "A steel box for a hundred linked 10mm rounds."
	icon_state = "minigun"
	mag_type = MAGAZINE
	caliber = CALIBER_AUTOHEAVY
	ammo_type = /obj/item/ammo_casing/heavy
	max_ammo = 100
	multiple_sprites = TRUE
	w_class = ITEM_SIZE_LARGE
	matter = list(MATERIAL_STEEL = 3000)
	sales_price = 2400

/obj/item/ammo_magazine/bolt_belt
	name = "34 mm bolt rifle belt box"
	desc = "A ribbed steel feed box with a guide for a belt of fifty linked bolts."
	icon = 'icons/map_project/port/bolt_feeds.dmi'
	icon_state = "legionbelt"
	mag_type = MAGAZINE
	caliber = CALIBER_BOLT_HEAVY
	ammo_type = /obj/item/ammo_casing/bolter/astartes/heavy
	max_ammo = 50
	multiple_sprites = TRUE
	w_class = ITEM_SIZE_LARGE
	matter = list(MATERIAL_STEEL = 3000)
	sales_price = 4200

/obj/item/ammo_magazine/bolt_belt/human
	name = ".95 bolt rifle belt box"
	desc = "A forty-round feed box with a narrow throat for the Crusade pattern rifle."
	icon_state = "crusadebelt"
	caliber = CALIBER_BOLT_ASTARTES
	ammo_type = /obj/item/ammo_casing/bolter/astartes
	max_ammo = 40
	w_class = ITEM_SIZE_NORMAL
	matter = list(MATERIAL_STEEL = 2000)
	sales_price = 2700

//-----SPECIAL BOLTER MAGS-----
/obj/item/ammo_magazine/bolt_pistol_magazine
	name = ".50 bolt pistol magazine"
	icon_state = "boltyp"
	origin_tech = list(TECH_COMBAT = 2)
	mag_type = MAGAZINE
	caliber = CALIBER_BOLT_PISTOL
	matter = list(DEFAULT_WALL_MATERIAL = 1260)
	ammo_type = /obj/item/ammo_casing/boltpistol
	max_ammo = 8
	multiple_sprites = 1
	sales_price = 600

/obj/item/ammo_magazine/bolt_pistol_magazine/empty
	initial_ammo = 0
	sales_price = 200

/obj/item/ammo_magazine/bolt_rifle_magazine
	name = ".75 boltgun magazine"
	icon_state = "bolty"
	origin_tech = list(TECH_COMBAT = 2)
	mag_type = MAGAZINE
	caliber = CALIBER_BOLT
	matter = list(DEFAULT_WALL_MATERIAL = 1260)
	ammo_type = /obj/item/ammo_casing/bolter
	max_ammo = 25
	multiple_sprites = 1
	sales_price = 1400

/obj/item/ammo_magazine/bolt_rifle_magazine/empty
	initial_ammo = 0
	sales_price = 300

/obj/item/ammo_magazine/bolt_rifle_magazine/sister
	name = ".75 Godwyn-De'az boltgun magazine"
	ammo_type = /obj/item/ammo_casing/bolter

/obj/item/ammo_magazine/bolt_pistol_magazine/ms
	name = ".50 Metal Storm bolt pistol magazine"
	icon_state = "boltyp"
	origin_tech = list(TECH_COMBAT = 2)
	mag_type = MAGAZINE
	caliber = CALIBER_BOLT_PISTOL
	matter = list(DEFAULT_WALL_MATERIAL = 1260)
	ammo_type = /obj/item/ammo_casing/boltpistol/ms
	max_ammo = 8
	multiple_sprites = 1
	sales_price = 1000

/obj/item/ammo_magazine/bolt_pistol_magazine/ms/empty
	initial_ammo = 0

/obj/item/ammo_magazine/bolt_rifle_magazine/ms
	name = ".75 Metal Storm boltgun magazine"
	icon_state = "bolty"
	origin_tech = list(TECH_COMBAT = 2)
	mag_type = MAGAZINE
	caliber = CALIBER_BOLT
	matter = list(DEFAULT_WALL_MATERIAL = 1260)
	ammo_type = /obj/item/ammo_casing/bolter/ms
	max_ammo = 25
	multiple_sprites = 1
	sales_price = 2000

/obj/item/ammo_magazine/bolt_rifle_magazine/ms/empty
	initial_ammo = 0

/obj/item/ammo_magazine/bolt_pistol_magazine/kp
	name = ".50 Kraken Penetrator bolt pistol magazine"
	icon_state = "boltyp"
	origin_tech = list(TECH_COMBAT = 2)
	mag_type = MAGAZINE
	caliber = CALIBER_BOLT_PISTOL
	matter = list(DEFAULT_WALL_MATERIAL = 1260)
	ammo_type = /obj/item/ammo_casing/boltpistol/kp
	max_ammo = 8
	multiple_sprites = 1
	sales_price = 1100

/obj/item/ammo_magazine/bolt_pistol_magazine/kp/empty
	initial_ammo = 0

/obj/item/ammo_magazine/bolt_rifle_magazine/kp
	name = ".75 Kraken Penetrator boltgun magazine"
	icon_state = "bolty"
	origin_tech = list(TECH_COMBAT = 2)
	mag_type = MAGAZINE
	caliber = CALIBER_BOLT
	matter = list(DEFAULT_WALL_MATERIAL = 1260)
	ammo_type = /obj/item/ammo_casing/bolter/kp
	max_ammo = 25
	multiple_sprites = 1
	sales_price = 2200

/obj/item/ammo_magazine/bolt_rifle_magazine/kp/empty
	initial_ammo = 0

/obj/item/ammo_magazine/bolt_rifle_magazine_astartes
	name = ".95 Astartes boltgun magazine"
	icon_state = "bolty"
	origin_tech = list(TECH_COMBAT = 2)
	mag_type = MAGAZINE
	caliber = CALIBER_BOLT_ASTARTES
	w_class = ITEM_SIZE_NORMAL
	matter = list(DEFAULT_WALL_MATERIAL = 5260)
	ammo_type = /obj/item/ammo_casing/bolter/astartes
	max_ammo = 35
	multiple_sprites = 1
	sales_price = 2400

/obj/item/ammo_magazine/bolt_rifle_magazine_astartes/empty
	initial_ammo = 0

/obj/item/ammo_magazine/bolt_pistol_magazine/astartes
	name = ".95 Astartes bolt pistol magazine"
	icon_state = "boltyp"
	origin_tech = list(TECH_COMBAT = 2)
	mag_type = MAGAZINE
	caliber = CALIBER_BOLT_ASTARTES
	matter = list(DEFAULT_WALL_MATERIAL = 2260)
	ammo_type = /obj/item/ammo_casing/bolter/astartes
	max_ammo = 15
	multiple_sprites = 1

/obj/item/ammo_magazine/bolt_pistol_magazine/astartes/empty
	initial_ammo = 0



// SS13 Trash


/obj/item/ammo_magazine/speedloader/pclip
	name = "magnum pistol stripper clip"
	desc = "A stripper clip for pistol magnum caliber weapons."
	icon_state = "pclip"
	caliber = CALIBER_SLUG_MAGNUM
	ammo_type = /obj/item/ammo_casing/magnum
	matter = list(MATERIAL_STEEL = 1300)
	max_ammo = 5
	multiple_sprites = 1
	sales_price = 300

/obj/item/ammo_magazine/speedloader/hpclip
	name = "holdout pistol stripper clip"
	desc = "A stripper clip for pistol holdout caliber weapons."
	icon_state = "hpclip"
	caliber = CALIBER_SLUG_SMALL
	ammo_type = /obj/item/ammo_casing/pistol/tech
	matter = list(MATERIAL_STEEL = 1800)
	max_ammo = 10
	multiple_sprites = TRUE
	sales_price = 250

/obj/item/ammo_magazine/smg_top
	name = "top mounted magazine"
	icon_state = "smg_top"
	mag_type = MAGAZINE
	ammo_type = /obj/item/ammo_casing/pistol/tech
	matter = list(MATERIAL_STEEL = 1200)
	caliber = CALIBER_SLUG_SMALL
	max_ammo = 20
	multiple_sprites = 1
	sales_price = 350

/obj/item/ammo_magazine/smg_top/empty
	initial_ammo = 0
	sales_price = 100

/obj/item/ammo_magazine/smg_top/rubber
	labels = list("rubber")
	ammo_type = /obj/item/ammo_casing/pistol/tech/rubber
	sales_price = 200

/obj/item/ammo_magazine/smg_top/practice
	labels = list("practice")
	ammo_type = /obj/item/ammo_casing/pistol/tech/practice
	sales_price = 150




/obj/item/ammo_magazine/box/smallpistol
	name = "ammunition box"
	icon_state = "smallpistol"
	origin_tech = list(TECH_COMBAT = 2)
	matter = list(MATERIAL_STEEL = 1800)
	caliber = CALIBER_SLUG_SMALL
	ammo_type = /obj/item/ammo_casing/pistol/tech
	max_ammo = 30
	sales_price = 450

/obj/item/ammo_magazine/box/pistol
	name = "ammunition box"
	icon_state = "smallpistol"
	origin_tech = list(TECH_COMBAT = 2)
	caliber = CALIBER_SLUG
	matter = list(MATERIAL_STEEL = 2250)
	ammo_type = /obj/item/ammo_casing/pistol
	max_ammo = 30
	sales_price = 400

/obj/item/ammo_magazine/box/pistol/empty
	initial_ammo = 0

/obj/item/ammo_magazine/pistol/throwback
	name = "pistol magazine"
	caliber = CALIBER_SLUG_ANTIQUE
	ammo_type = /obj/item/ammo_casing/pistol/throwback

/obj/item/ammo_magazine/box/emp/pistol
	name = "ammunition box"
	desc = "A box containing loose rounds of standard EMP ammo."
	labels = list("haywire")
	ammo_type = /obj/item/ammo_casing/pistol/emp
	caliber = CALIBER_SLUG
	max_ammo = 15
	sales_price = 600

/obj/item/ammo_magazine/box/emp/smallpistol
	name = "ammunition box"
	desc = "A box containing loose rounds of small EMP ammo."
	labels = list("haywire")
	ammo_type = /obj/item/ammo_casing/pistol/tech/emp
	caliber = CALIBER_SLUG_SMALL
	max_ammo = 8

/obj/item/ammo_magazine/proto_smg
	name = "submachine gun magazine"
	icon_state = CALIBER_SLUG_FLECHETTE
	origin_tech = list(TECH_COMBAT = 2)
	mag_type = MAGAZINE
	caliber = CALIBER_SLUG_FLECHETTE
	matter = list(MATERIAL_STEEL = 2000)
	ammo_type = /obj/item/ammo_casing/flechette
	max_ammo = 40
	multiple_sprites = 1

/obj/item/ammo_magazine/gyrojet
	name = "microrocket magazine"
	icon_state = "gyrojet"
	mag_type = MAGAZINE
	caliber = CALIBER_GYROJET
	ammo_type = /obj/item/ammo_casing/gyrojet
	multiple_sprites = 1
	max_ammo = 4

/obj/item/ammo_magazine/gyrojet/empty
	initial_ammo = 0

/obj/item/ammo_magazine/box/machinegun
	name = "magazine box"
	icon_state = "machinegun"
	origin_tech = list(TECH_COMBAT = 2)
	mag_type = MAGAZINE
	caliber = CALIBER_AUTOGUN
	matter = list(MATERIAL_STEEL = 4500)
	ammo_type = /obj/item/ammo_casing/rifle
	max_ammo = 50
	multiple_sprites = 1

/obj/item/ammo_magazine/box/machinegun/empty
	initial_ammo = 0

/obj/item/ammo_magazine/rifle
	name = "assault rifle magazine"
	icon_state = "assault_rifle"
	mag_type = MAGAZINE
	caliber = CALIBER_AUTOGUN
	matter = list(MATERIAL_STEEL = 1800)
	ammo_type = /obj/item/ammo_casing/rifle
	max_ammo = 20
	multiple_sprites = 1

/obj/item/ammo_magazine/mil_rifle
	name = "assault rifle magazine"
	icon_state = "bullpup"
	origin_tech = list(TECH_COMBAT = 2)
	mag_type = MAGAZINE
	caliber = CALIBER_AUTOGUN
	matter = list(MATERIAL_STEEL = 1800)
	ammo_type = /obj/item/ammo_casing/rifle/military
	max_ammo = 18
	multiple_sprites = 1

/obj/item/ammo_magazine/mil_rifle/heavy
	labels = list("heavy")

/obj/item/ammo_magazine/mil_rifle/heavy/empty
	initial_ammo = 0

/obj/item/ammo_magazine/mil_rifle/heavy/practice
	labels = list("heavy, practice")
	ammo_type = /obj/item/ammo_casing/rifle/military/practice

/obj/item/ammo_magazine/mil_rifle/light
	icon_state = "bullpup_light"
	labels = list("light")
	ammo_type = /obj/item/ammo_casing/rifle/military/light
	max_ammo = 14

/obj/item/ammo_magazine/mil_rifle/light/empty
	initial_ammo = 0

/obj/item/ammo_magazine/mil_rifle/light/practice
	labels = list("light, practice")
	ammo_type = /obj/item/ammo_casing/rifle/military/practice

/obj/item/ammo_magazine/caps
	name = "speed loader"
	desc = "A cheap plastic speed loader for some kind of revolver."
	icon_state = "T38"
	caliber = CALIBER_CAPS
	ammo_type = /obj/item/ammo_casing/cap
	matter = list(MATERIAL_STEEL = 600)
	max_ammo = 7
	multiple_sprites = 1

/obj/item/ammo_magazine/iclipr
	name = "en-bloc clip"
	desc = "An en-bloc clip for the garand rifle."
	icon_state = "iclipr"
	caliber = CALIBER_AUTOGUN
	mag_type = MAGAZINE
	ammo_type = /obj/item/ammo_casing/rifle
	matter = list(MATERIAL_STEEL = 1500)
	max_ammo = 8
	multiple_sprites = TRUE

/obj/item/ammo_magazine/box/minigun
	name = "minigun box"
	icon_state = "minigun"
	origin_tech = list(TECH_COMBAT = 2)
	mag_type = MAGAZINE
	caliber = CALIBER_SLUG_SMALL
	matter = list(MATERIAL_STEEL = 10000)
	ammo_type = /obj/item/ammo_casing/pistol/tech
	max_ammo = 200
	multiple_sprites = TRUE

/obj/item/ammo_magazine/box/minigun/empty
	initial_ammo = 0
