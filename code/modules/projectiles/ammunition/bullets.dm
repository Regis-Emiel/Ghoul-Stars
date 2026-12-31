
// WARHAMMER 40k - STANDARD

/obj/item/ammo_casing/shotgun
	name = "16mm slug"
	desc = "A 16mm solid slug."
	icon_state = "slshell"
	spent_icon = "slshell-spent"
	caliber = CALIBER_SHOTGUN
	projectile_type = /obj/item/projectile/bullet/shotgun
	matter = list(MATERIAL_STEEL = 160)
	fall_sounds = list('sound/weapons/guns/shotgun_fall.ogg')

/obj/item/ammo_casing/shotgun/ap
	name = "16mm AP slug"
	desc = "A 16mm armour-piercing slug."
	projectile_type = /obj/item/projectile/bullet/shotgun/ap

/obj/item/ammo_casing/shotgun/kp
	name = "16mm KP slug"
	desc = "A 16mm KP slug."
	projectile_type = /obj/item/projectile/bullet/shotgun/kp

/obj/item/ammo_casing/shotgun/ms
	item_state = "slshell"
	item_icons = list(
		slot_l_hand_str = 'icons/map_project/port/field_hand_left.dmi',
		slot_r_hand_str = 'icons/map_project/port/field_hand_right.dmi',
		slot_belt_str = 'icons/map_project/port/field_stowed.dmi'
	)
	name = "16mm MS slug"
	desc = "A 16mm MS slug."
	projectile_type = /obj/item/projectile/bullet/shotgun/ms

/obj/item/ammo_casing/shotgun/pellet
	name = "16mm shell"
	desc = "A 16mm shot cartridge."
	icon_state = "gshell"
	spent_icon = "gshell-spent"
	projectile_type = /obj/item/projectile/bullet/pellet/shotgun

/obj/item/ammo_casing/shotgun/flechette
	name = "flechette shell"
	desc = "A shell packed with flechettes."
	projectile_type = /obj/item/projectile/bullet/pellet/shotgun/flechette

/obj/item/ammo_casing/shotgun/blank
	name = "16mm blank"
	desc = "A blank 16mm cartridge."
	icon_state = "blshell"
	spent_icon = "blshell-spent"
	projectile_type = /obj/item/projectile/bullet/blank
	matter = list(MATERIAL_STEEL = 60)

/obj/item/ammo_casing/shotgun/practice
	name = "16mm practice shell"
	desc = "A 16mm training cartridge."
	icon_state = "pshell"
	spent_icon = "pshell-spent"
	projectile_type = /obj/item/projectile/bullet/shotgun/practice
	matter = list(MATERIAL_STEEL = 60)

/obj/item/ammo_casing/shotgun/rubber
	name = "16mm rubber slug"
	desc = "A solid rubber slug in a 16mm cartridge. A close hit can break bones or kill."
	projectile_type = /obj/item/projectile/bullet/shotgun/rubber
	matter = list(MATERIAL_STEEL = 80, MATERIAL_PLASTIC = 60)

/obj/item/ammo_casing/shotgun/beanbag
	name = "beanbag shell"
	desc = "A shell containing a fabric bag of shot."
	icon_state = "bshell"
	spent_icon = "bshell-spent"
	projectile_type = /obj/item/projectile/bullet/shotgun/beanbag
	matter = list(MATERIAL_STEEL = 140)

// WARHAMMER 40k AUTOGUNS

/obj/item/ammo_casing/pistol
	name = "10mm round"
	desc = "A slug casing."
	caliber = CALIBER_SLUG
	projectile_type = /obj/item/projectile/bullet/pistol
	icon_state = "pistolcasing"
	spent_icon = "pistolcasing-spent"

/obj/item/ammo_casing/pistol/ap
	name = "10mm AP round"
	desc = "A slug AP casing."
	projectile_type = /obj/item/projectile/bullet/pistol/ap

/obj/item/ammo_casing/pistol/kp
	name = "10mm KP round"
	desc = "A slug KP casing."
	projectile_type = /obj/item/projectile/bullet/pistol/kp

/obj/item/ammo_casing/pistol/ms
	name = "10mm MS round"
	desc = "A slug MS casing."
	projectile_type = /obj/item/projectile/bullet/pistol/ms

/obj/item/ammo_casing/pistol/rubber
	name = "10mm rubber round"
	desc = "A rubber slug casing."
	projectile_type = /obj/item/projectile/bullet/pistol/rubber
	icon_state = "pistolcasing_r"

/obj/item/ammo_casing/pistol/practice
	name = "10mm practice round"
	desc = "A practice slug casing."
	projectile_type = /obj/item/projectile/bullet/pistol/practice
	icon_state = "pistolcasing_p"

/obj/item/ammo_casing/pistol/tech
	name = "7mm round"
	desc = "A tech slug casing."
	caliber = CALIBER_SLUG_SMALL
	projectile_type = /obj/item/projectile/bullet/pistol/holdout
	icon_state = "smallcasing"
	spent_icon = "smallcasing-spent"

/obj/item/ammo_casing/pistol/tech/ap
	name = "7mm AP round"
	desc = "A tech slug AP casing."
	projectile_type = /obj/item/projectile/bullet/pistol/holdout/ap

/obj/item/ammo_casing/pistol/tech/kp
	name = "7mm KP round"
	desc = "A tech slug KP casing."
	projectile_type = /obj/item/projectile/bullet/pistol/holdout/kp

/obj/item/ammo_casing/pistol/tech/ms
	name = "7mm MS round"
	desc = "A tech slug MS casing."
	projectile_type = /obj/item/projectile/bullet/pistol/holdout/ms

/obj/item/ammo_casing/pistol/tech/rubber
	name = "7mm rubber round"
	desc = "A 7mm casing for a rubber slug."
	projectile_type = /obj/item/projectile/bullet/pistol/rubber/holdout
	icon_state = "smallcasing_r"

/obj/item/ammo_casing/pistol/tech/practice
	name = "7mm practice round"
	desc = "A 7mm practice cartridge case."
	projectile_type = /obj/item/projectile/bullet/pistol/practice
	icon_state = "smallcasing_p"

/obj/item/ammo_casing/magnum
	name = "15mm round"
	desc = "A heavy slug casing."
	caliber = CALIBER_SLUG_MAGNUM
	projectile_type = /obj/item/projectile/bullet/magnum
	icon_state = "magnumcasing"
	spent_icon = "magnumcasing-spent"

/obj/item/ammo_casing/magnum/ap
	name = "15mm AP round"
	desc = "A heavy slug AP casing."
	projectile_type = /obj/item/projectile/bullet/magnum/ap

/obj/item/ammo_casing/magnum/kp
	name = "15mm KP round"
	desc = "A heavy slug KP casing."
	projectile_type = /obj/item/projectile/bullet/magnum/kp

/obj/item/ammo_casing/magnum/ms
	item_state = "magnumcasing"
	item_icons = list(
		slot_l_hand_str = 'icons/map_project/port/field_hand_left.dmi',
		slot_r_hand_str = 'icons/map_project/port/field_hand_right.dmi',
		slot_belt_str = 'icons/map_project/port/field_stowed.dmi'
	)
	name = "15mm MS round"
	desc = "A heavy slug MS casing."
	projectile_type = /obj/item/projectile/bullet/magnum/ms


/obj/item/ammo_casing/autogun
	loose_limit = 15
	name = "8mm AR round"
	desc = "An 8mm slug casing."
	caliber = CALIBER_AUTOGUN
	projectile_type = /obj/item/projectile/bullet/rifle
	icon_state = "rifle-casing"
	spent_icon = "rifle-casing-spent"

/obj/item/ammo_casing/autogun/ap
	name = "8mm AR AP round"
	desc = "An AP 8mm slug casing."
	projectile_type = /obj/item/projectile/bullet/rifle/ap

/obj/item/ammo_casing/autogun/ms
	name = "8mm AR MS round"
	desc = "An MS 8mm slug casing."
	projectile_type = /obj/item/projectile/bullet/rifle/ms

/obj/item/ammo_casing/autogun/kp
	name = "8mm AR KP round"
	desc = "An 8mm AR casing marked KP."
	projectile_type = /obj/item/projectile/bullet/rifle/kp

/obj/item/ammo_casing/autogun/militarum
	name = "8mm AR Militarum round"
	desc = "An 8mm AR casing bearing the Munitorum stamp."
	caliber = CALIBER_AUTOGUN
	projectile_type = /obj/item/projectile/bullet/rifle/militarum
	icon_state = "rifle-casing"
	spent_icon = "rifle-casing-spent"

/obj/item/ammo_casing/autogun/militarum/ap
	name = "8mm AR Militarum AP round"
	desc = "An 8mm AR casing stamped AP beside the Munitorum seal."
	projectile_type = /obj/item/projectile/bullet/rifle/militarum/ap

/obj/item/ammo_casing/autogun/militarum/ms
	name = "8mm AR Militarum MS round"
	desc = "An 8mm AR casing stamped MS beside the Munitorum seal."
	projectile_type = /obj/item/projectile/bullet/rifle/militarum/ms

/obj/item/ammo_casing/autogun/militarum/kp
	name = "8mm AR Militarum KP round"
	desc = "An 8mm AR casing stamped KP beside the Munitorum seal."
	projectile_type = /obj/item/projectile/bullet/rifle/militarum/kp


/obj/item/ammo_casing/heavy
	loose_limit = 15
	name = "10mm AR round"
	desc = "A 10mm AR cartridge case."
	caliber = CALIBER_AUTOHEAVY
	projectile_type = /obj/item/projectile/bullet/rifle/heavy
	icon_state = "rifle-casing"
	spent_icon = "rifle-casing-spent"

/obj/item/ammo_casing/heavy/ap
	name = "10mm AR AP round"
	desc = "A 10mm AR casing marked AP."
	projectile_type = /obj/item/projectile/bullet/rifle/heavy/ap

/obj/item/ammo_casing/heavy/ms
	name = "10mm AR MS round"
	desc = "A 10mm AR casing marked MS."
	projectile_type = /obj/item/projectile/bullet/rifle/heavy/ms

/obj/item/ammo_casing/heavy/kp
	name = "10mm AR KP round"
	desc = "A 10mm AR casing marked KP."
	projectile_type = /obj/item/projectile/bullet/rifle/heavy/kp

/obj/item/ammo_casing/sniper
	name = "stub casing"
	desc = "A rimmed 12mmR stub rifle casing."
	icon_state = "lcasing"
	spent_icon = "lcasing-spent"
	caliber = CALIBER_STUB
	projectile_type = /obj/item/projectile/bullet/rifle/sniper
	matter = list(MATERIAL_STEEL = 1250)

/obj/item/ammo_casing/sniper/ap
	name = "\improper AP stub casing"
	desc = "An AP stub casing."
	projectile_type = /obj/item/projectile/bullet/rifle/sniper/ap

/obj/item/ammo_casing/sniper/kp
	name = "\improper KP stub casing"
	desc = "A 12mmR stub rifle casing marked KP."
	projectile_type = /obj/item/projectile/bullet/rifle/sniper/kp

/obj/item/ammo_casing/sniper/ms
	name = "\improper MS stub casing"
	desc = "An MS stub casing."
	projectile_type = /obj/item/projectile/bullet/rifle/sniper/ms

/obj/item/ammo_casing/galvanic
	name = "Arkhan galvanic casing"
	desc = "An Arkhan galvanic rifle round."
	icon_state = "rifle-casing"
	spent_icon = "rifle-casing-spent"
	caliber = CALIBER_GALVANIC
	projectile_type = /obj/item/projectile/bullet/rifle/galvanic

/obj/item/ammo_casing/galvanic/fire
	name = "Arkhan galvanic incendiary casing"
	projectile_type = /obj/item/projectile/bullet/rifle/galvanic/fire

/obj/item/ammo_casing/galvanic/emp
	name = "Arkhan galvanic EMP casing"
	projectile_type = /obj/item/projectile/bullet/rifle/galvanic/emp

/obj/item/ammo_casing/railrifle
	name = "Tau rail casing"
	desc = "A Tau rail rifle round."
	icon_state = "rifle-casing"
	spent_icon = "rifle-casing-spent"
	caliber = CALIBER_RAILRIFLE
	projectile_type = /obj/item/projectile/bullet/rifle/sniper/railrifle

/obj/item/ammo_casing/lp338
	name = ".338 Lapua Magnum casing"
	desc = "A .338 Lapua Magnum rifle round."
	icon_state = "rifle-casing"
	spent_icon = "rifle-casing-spent"
	caliber = CALIBER_LP338
	projectile_type = /obj/item/projectile/bullet/rifle/sniper/lp338

/obj/item/ammo_casing/lp338/jhp
	name = ".338 Lapua Magnum JHP casing"
	projectile_type = /obj/item/projectile/bullet/rifle/sniper/lp338/jhp

/obj/item/ammo_casing/needler
	name = ".338 needler casing"
	desc = "A .338 needler rifle round."
	icon_state = "rifle-casing"
	spent_icon = "rifle-casing-spent"
	caliber = CALIBER_NEEDLER
	projectile_type = /obj/item/projectile/bullet/rifle/sniper/needler

/obj/item/ammo_casing/exitus
	name = "Exitus casing"
	desc = "A Exitus rifle round."
	icon_state = "rifle-casing"
	spent_icon = "rifle-casing-spent"
	caliber = CALIBER_EXITUS
	projectile_type = /obj/item/projectile/bullet/rifle/sniper/exitus

/obj/item/ammo_casing/exitus/explosive
	name = "Exitus explosive casing"
	projectile_type = /obj/item/projectile/bullet/rifle/sniper/exitus/explosive

/obj/item/ammo_casing/exitus/fire
	name = "Exitus incendiary casing"
	projectile_type = /obj/item/projectile/bullet/rifle/sniper/exitus/fire

/obj/item/ammo_casing/exitus/toxin
	name = "Exitus toxin casing"
	projectile_type = /obj/item/projectile/bullet/rifle/sniper/exitus/toxin

/obj/item/ammo_casing/shell
	name = "shell casing"
	desc = "An antimaterial shell casing."
	icon_state = "lcasing"
	spent_icon = "lcasing-spent"
	caliber = CALIBER_SNIPER
	projectile_type = /obj/item/projectile/bullet/rifle/shell
	matter = list(MATERIAL_STEEL = 1250)

/obj/item/ammo_casing/shell/apds
	name = "\improper APDS shell casing"
	desc = "An Armour Piercing Discarding Sabot shell."
	projectile_type = /obj/item/projectile/bullet/rifle/shell/apds

/obj/item/ammo_casing/shell/shred
	name = "\improper Shredder shell casing"
	desc = "A flesh destroying Discarding Sabot shell."
	projectile_type = /obj/item/projectile/bullet/rifle/shell/rend

/obj/item/ammo_casing/shell/knockout
	name = "\improper Neurotox shell casing"
	desc = "An neurotoxin Discarding Sabot shell."
	projectile_type = /obj/item/projectile/bullet/rifle/shell/knockout

/obj/item/ammo_casing/xenos/bos
	name = "boscelot munitions piece"
	desc = "A xenos tech fragment."
	icon_state = "lcasing"
	spent_icon = "lcasing-spent"
	caliber = CALIBER_SNIPER
	projectile_type = /obj/item/projectile/bullet/rifle/shell/apds/rail

// MECHANICUS

/obj/item/ammo_casing/radcarbine
	name = "radium carbine round"
	desc = "A radcarbine casing"
	icon_state = "fshell"
	spent_icon = "fshell-spent"
	caliber = "rad"
	projectile_type = /obj/item/projectile/bullet/rifle/radcarbine

/obj/item/ammo_casing/radcarbine/radpistol
	name = "radium pistol round"
	desc = "A radcarbine pistol casing"
	icon_state = "fshell"
	spent_icon = "fshell-spent"
	caliber = "rad"
	projectile_type = /obj/item/projectile/bullet/rifle/radcarbine/radpistol

/obj/item/ammo_casing/pmag
	name = "pulse casing"
	desc = "pulse casing"
	icon_state = "fshell"
	spent_icon = "fshell-spent"
	caliber = "pmag"
	projectile_type = /obj/item/projectile/bullet/rifle/pmag

// WARHMAMER 40k - BOLTER

/obj/item/ammo_casing/boltpistol
	loose_limit = 10
	name = ".50 pistol bolt"
	desc = "A .50 bolt pistol casing." // Bolt pistol
	caliber = CALIBER_BOLT_PISTOL
	projectile_type = /obj/item/projectile/bullet/bpistol

/obj/item/ammo_casing/bolter
	loose_limit = 10
	name = ".75 boltgun round"
	desc = "A .75 boltgun casing." // Bolter
	caliber = CALIBER_BOLT
	projectile_type = /obj/item/projectile/bullet/bolt

/obj/item/ammo_casing/bolter/astartes
	name = ".95 heavy bolt"
	desc = "A .95 casing for an Astartes boltgun or a Crusade pattern belt." // Astartes Bolter
	caliber = CALIBER_BOLT_ASTARTES
	projectile_type = /obj/item/projectile/bullet/bolt/astartes

/obj/item/ammo_casing/bolter/astartes/heavy
	name = "34 mm heavy bolt"
	desc = "A 34 mm bolt for a Legion rifle."
	caliber = CALIBER_BOLT_HEAVY
	projectile_type = /obj/item/projectile/bullet/bolt/astartes/heavy

/obj/item/ammo_casing/ripper
	name = "ripper scatter shell"
	desc = "A reinforced shell packed with heavy shot."
	icon_state = "slshell"
	spent_icon = "slshell-spent"
	caliber = CALIBER_RIPPER
	projectile_type = /obj/item/projectile/bullet/pellet/shotgun/ripper
	fall_sounds = list('sound/weapons/guns/shotgun_fall.ogg')

/obj/item/ammo_casing/ripper/slug
	name = "ripper slug shell"
	desc = "A reinforced shell holding a heavy solid slug."
	projectile_type = /obj/item/projectile/bullet/ripper

/obj/item/ammo_casing/ork
	name = "slugga round"
	desc = "A fat scrap slug crimped into a short, uneven casing."
	caliber = CALIBER_SLUGGA
	projectile_type = /obj/item/projectile/bullet/ork

/obj/item/ammo_casing/ork/shoota
	name = "shoota round"
	desc = "A long cartridge packed with coarse propellant."
	caliber = CALIBER_SHOOTA
	projectile_type = /obj/item/projectile/bullet/ork/shoota

/obj/item/ammo_casing/ork/big_shoota
	name = "big shoota round"
	desc = "An oversized cartridge with a thick brass case and a blunt iron projectile."
	caliber = CALIBER_BIG_SHOOTA
	projectile_type = /obj/item/projectile/bullet/ork/big_shoota


//-----SPECIAL BULLETS:-----
/obj/item/ammo_casing/boltpistol/kp
	loose_limit = 5
	name = ".50 pistol bolt KP"
	desc = "A kraken penetrator .50 bolt pistol casing."
	caliber = CALIBER_BOLT_PISTOL
	projectile_type = /obj/item/projectile/bullet/bpistol/kp

/obj/item/ammo_casing/bolter/kp
	loose_limit = 5
	name = ".75 boltgun round KP"
	desc = "A kraken penetrator .75 boltgun casing."
	caliber = CALIBER_BOLT
	projectile_type = /obj/item/projectile/bullet/bolt/kp

/obj/item/ammo_casing/boltpistol/ms
	loose_limit = 5
	name = ".50 pistol bolt MS"
	desc = "A metal storm .50 bolt pistol casing."
	caliber = CALIBER_BOLT_PISTOL
	projectile_type = /obj/item/projectile/bullet/bpistol/ms

/obj/item/ammo_casing/bolter/ms
	loose_limit = 5
	name = ".75 boltgun round MS"
	desc = "A metal storm .75 boltgun casing."
	caliber = CALIBER_BOLT
	projectile_type = /obj/item/projectile/bullet/bolt/ms

// SS13 BOOT CASINGS

/obj/item/ammo_casing/pistol/throwback
	desc = "An antique slug casing. Somewhere between 9 and 11 mm in caliber."
	caliber = CALIBER_SLUG_ANTIQUE

/obj/item/ammo_casing/gyrojet
	desc = "A minirocket casing."
	caliber = CALIBER_GYROJET
	projectile_type = /obj/item/projectile/bullet/gyro
	icon_state = "lcasing"
	spent_icon = "lcasing-spent"

/obj/item/ammo_casing/flechette
	name = "4mm flechette"
	desc = "A flechette casing."
	caliber = CALIBER_SLUG_FLECHETTE
	projectile_type = /obj/item/projectile/bullet/flechette
	icon_state = "flechette-casing"
	spent_icon = "flechette-casing-spent"

//Can stun in one hit if aimed at the head, but
//is blocked by clothing that stops tasers and is vulnerable to EMP
/obj/item/ammo_casing/shotgun/stunshell
	name = "stun shell"
	desc = "An energy stun cartridge."
	icon_state = "stunshell"
	spent_icon = "stunshell-spent"
	projectile_type = /obj/item/projectile/energy/electrode/stunshot
	leaves_residue = FALSE
	matter = list(MATERIAL_STEEL = 160, MATERIAL_GLASS = 320)

/obj/item/ammo_casing/shotgun/stunshell/emp_act(severity)
	if(prob(100/severity)) BB = null
	update_icon()
	..()

//Does not stun, only blinds, but has area of effect.
/obj/item/ammo_casing/shotgun/flash
	name = "flash shell"
	desc = "A chemical shell used to signal distress or provide illumination."
	icon_state = "fshell"
	spent_icon = "fshell-spent"
	projectile_type = /obj/item/projectile/energy/flash/flare
	matter = list(MATERIAL_STEEL = 80, MATERIAL_GLASS = 80)

/obj/item/ammo_casing/rifle
	loose_limit = 15
	desc = "A rifle slug casing."
	caliber = CALIBER_AUTOGUN
	projectile_type = /obj/item/projectile/bullet/rifle
	icon_state = "riflecasing"
	spent_icon = "riflecasing-spent"

/obj/item/ammo_casing/rifle/practice
	desc = "A rifle practice slug casing."
	projectile_type = /obj/item/projectile/bullet/rifle/practice
	icon_state = "riflecasing_p"

/obj/item/ammo_casing/rifle/military
	desc = "A military rifle slug casing."
	caliber = CALIBER_AUTOGUN
	icon_state = "rifle_mil"
	spent_icon = "rifle_mil-spent"

/obj/item/ammo_casing/rifle/military/light
	desc = "A low-power military rifle slug casing."
	projectile_type = /obj/item/projectile/bullet/rifle/militarum

/obj/item/ammo_casing/rifle/military/practice
	desc = "A military rifle practice slug casing."
	projectile_type = /obj/item/projectile/bullet/rifle/militarum/practice
	icon_state = "rifle_mil_p"

/obj/item/ammo_casing/rocket
	name = "rocket shell"
	desc = "A high explosive designed to be fired from a launcher."
	icon_state = "rocketshell"
	projectile_type = /obj/item/missile
	caliber = "rocket"

/obj/item/ammo_casing/cap
	name = "cap"
	desc = "A cap for children toys."
	caliber = CALIBER_CAPS
	color = "#ff0000"
	projectile_type = /obj/item/projectile/bullet/pistol/cap

// EMP ammo.
/obj/item/ammo_casing/pistol/emp
	name = "haywire round"
	desc = "A slug casing fitted with a single-use ion pulse generator."
	projectile_type = /obj/item/projectile/ion/small
	icon_state = "pistolcasing_h"
	matter = list(MATERIAL_STEEL = 130, MATERIAL_URANIUM = 100)

/obj/item/ammo_casing/pistol/tech/emp
	name = "small haywire round"
	desc = "A small slug casing fitted with a single-use ion pulse generator."
	projectile_type = /obj/item/projectile/ion/tiny
	icon_state = "smallcasing_h"

/obj/item/ammo_casing/shotgun/emp
	name = "haywire slug"
	desc = "A 16mm shotgun slug fitted with a single-use ion pulse generator."
	icon_state = "empshell"
	spent_icon = "empshell-spent"
	projectile_type  = /obj/item/projectile/ion
	matter = list(MATERIAL_STEEL = 160, MATERIAL_URANIUM = 160)
