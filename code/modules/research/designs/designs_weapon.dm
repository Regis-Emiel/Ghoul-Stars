/datum/design/item/weapon/AssembleDesignName()
	..()
	name = "War Gear: ([item_name])"

/datum/design/item/weapon/AssembleDesignDesc()
	if(!desc)
		if(build_path)
			var/obj/item/I = build_path
			desc = initial(I.desc)
		..()

/datum/design/item/weapon/chemsprayer
	desc = "An advanced chem spraying device."
	id = "chemsprayer"
	req_tech = list(TECH_MATERIAL = 3, TECH_ENGINEERING = 4, TECH_BIO = 3)
	finish_tier = 3
	materials = list(MATERIAL_STEEL = 3000, MATERIAL_GLASS = 2000)
	build_path = /obj/item/reagent_containers/spray/chemsprayer
	sort_string = "TAAAA"

/datum/design/item/weapon/rapidsyringe
	id = "rapidsyringe"
	req_tech = list(TECH_COMBAT = 5, TECH_MATERIAL = 3, TECH_ENGINEERING = 4, TECH_BIO = 4)
	finish_tier = 3
	materials = list(MATERIAL_STEEL = 5000, MATERIAL_GLASS = 1000)
	build_path = /obj/item/gun/launcher/syringe/rapid
	sort_string = "TAAAB"

/datum/design/item/weapon/large_grenade
	id = "large_Grenade"
	req_tech = list(TECH_COMBAT = 4, TECH_MATERIAL = 3)
	finish_tier = 3
	materials = list(MATERIAL_STEEL = 1500)
	build_path = /obj/item/grenade/chem_grenade/large
	sort_string = "TABAA"

/datum/design/item/weapon/anti_photon
	id = "anti_photon"
	req_tech = list(TECH_BLUESPACE = 6, TECH_MATERIAL = 4, TECH_MAGNET = 5)
	finish_tier = 4
	materials = list(MATERIAL_STEEL = 3000, MATERIAL_GLASS = 1000, MATERIAL_DIAMOND = 1000)
	build_path = /obj/item/grenade/anti_photon
	sort_string = "TABAB"

/datum/design/item/weapon/flora_gun
	id = "flora_gun"
	req_tech = list(TECH_MATERIAL = 3, TECH_BIO = 5, TECH_POWER = 3)
	finish_tier = 3
	materials = list(MATERIAL_STEEL = 1000, MATERIAL_GLASS = 500, MATERIAL_URANIUM = 500)
	build_path = /obj/item/gun/energy/floragun
	sort_string = "TACAA"

/datum/design/item/weapon/advancedflash
	id = "advancedflash"
	req_tech = list(TECH_COMBAT = 4, TECH_MAGNET = 4)
	finish_tier = 2
	materials = list(MATERIAL_STEEL = 1000, MATERIAL_GLASS = 2000, MATERIAL_SILVER = 500)
	build_path = /obj/item/device/flash/advanced
	sort_string = "TADAA"

/datum/design/item/weapon/stunrevolver
	id = "stunrevolver"
	req_tech = list(TECH_COMBAT = 6, TECH_MATERIAL = 4, TECH_POWER = 5)
	finish_tier = 5
	materials = list(MATERIAL_STEEL = 1000, MATERIAL_GLASS = 1000, MATERIAL_SILVER = 500)
	build_path = /obj/item/gun/energy/stunrevolver
	sort_string = "TADAB"

/datum/design/item/weapon/stunrifle
	id = "stun_rifle"
	req_tech = list(TECH_COMBAT = 7, TECH_MATERIAL = 5, TECH_POWER = 6)
	finish_tier = 5
	materials = list(MATERIAL_STEEL = 2000, MATERIAL_GLASS = 1000, MATERIAL_SILVER = 500)
	build_path = /obj/item/gun/energy/stunrevolver/rifle
	sort_string = "TADAC"

/datum/design/item/weapon/lasercannon
	desc = "The lasing medium of this prototype is enclosed in a tube lined with uranium-235 and subjected to high neutron flux in a nuclear reactor core."
	id = "lasercannon"
	req_tech = list(TECH_COMBAT = 9, TECH_MATERIAL = 7, TECH_POWER = 10)
	finish_tier = 4
	materials = list(MATERIAL_STEEL = 5000, MATERIAL_GLASS = 2000, MATERIAL_DIAMOND = 2000)
	build_path = /obj/item/gun/energy/lasercannon
	sort_string = "TAEAB"

/datum/design/item/weapon/xraypistol
	id = "xraypistol"
	req_tech = list(TECH_COMBAT = 8, TECH_MATERIAL = 5, TECH_MAGNET = 8, TECH_ESOTERIC = 9)
	finish_tier = 4
	materials = list(MATERIAL_STEEL = 2000, MATERIAL_GLASS = 500, MATERIAL_URANIUM = 1500)
	build_path = /obj/item/gun/energy/xray/pistol
	sort_string = "TAFAA"

/datum/design/item/weapon/xrayrifle
	id = "xrayrifle"
	req_tech = list(TECH_COMBAT = 9, TECH_MATERIAL = 6, TECH_MAGNET = 10, TECH_ESOTERIC = 11)
	finish_tier = 4
	materials = list(MATERIAL_STEEL = 3000, MATERIAL_GLASS = 1000, MATERIAL_URANIUM = 2000)
	build_path = /obj/item/gun/energy/xray
	sort_string = "TAFAB"

/datum/design/item/weapon/grenadelauncher
	id = "grenadelauncher"
	req_tech = list(TECH_COMBAT = 6, TECH_MATERIAL = 4, TECH_ENGINEERING = 4)
	finish_tier = 3
	materials = list(MATERIAL_STEEL = 5000, MATERIAL_GLASS = 1000)
	build_path = /obj/item/gun/launcher/grenade
	sort_string = "TAGAA"

/datum/design/item/weapon/flechette
	id = "flechette"
	req_tech = list(TECH_COMBAT = 7, TECH_MATERIAL = 4, TECH_MAGNET = 6)
	finish_tier = 3
	materials = list(MATERIAL_STEEL = 8000, MATERIAL_GOLD = 4000, MATERIAL_SILVER = 4000, MATERIAL_DIAMOND = 2000)
	build_path = /obj/item/gun/magnetic/railgun/flechette
	sort_string = "TAHAA"

/datum/design/item/weapon/phoronpistol
	id = "ppistol"
	req_tech = list(TECH_COMBAT = 7, TECH_PHORON = 8)
	finish_tier = 4
	materials = list(MATERIAL_STEEL = 5000, MATERIAL_GLASS = 1000, MATERIAL_PHORON = 3000)
	build_path = /obj/item/gun/energy/toxgun
	sort_string = "TAJAA"

/datum/design/item/weapon/decloner
	id = "decloner"
	req_tech = list(TECH_BIO = 14, TECH_COMBAT = 10, TECH_MATERIAL = 7, TECH_POWER = 9, TECH_ESOTERIC = 8)
	finish_tier = 6
	materials = list(MATERIAL_GOLD = 5000,MATERIAL_URANIUM = 5000)
	chemicals = list(/datum/reagent/mutagen = 40)
	build_path = /obj/item/gun/energy/decloner
	sort_string = "TAJAB"

/datum/design/item/weapon/wt550
	id = "wt550"
	req_tech = list(TECH_COMBAT = 5, TECH_MATERIAL = 4, TECH_ENGINEERING = 3)
	materials = list(MATERIAL_STEEL = 2000, MATERIAL_SILVER = 3000, MATERIAL_DIAMOND = 1500)
	build_path = /obj/item/gun/projectile/automatic/sec_smg
	sort_string = "TAPAA"

/datum/design/item/weapon/smg
	id = "smg"
	req_tech = list(TECH_COMBAT = 7, TECH_MATERIAL = 4, TECH_ENGINEERING = 4)
	finish_tier = 6
	materials = list(MATERIAL_STEEL = 3000, MATERIAL_SILVER = 2000, MATERIAL_DIAMOND = 2000)
	build_path = /obj/item/gun/projectile/automatic
	sort_string = "TAPAB"

/datum/design/item/weapon/bullpup
	id = "bullpup"
	req_tech = list(TECH_COMBAT = 6, TECH_MATERIAL = 4, TECH_ENGINEERING = 4)
	finish_tier = 8
	materials = list(MATERIAL_STEEL = 4000, MATERIAL_SILVER = 3000, MATERIAL_DIAMOND = 3000)
	build_path = /obj/item/gun/projectile/automatic/bullpup_rifle
	sort_string = "TAPAC"

// Warhammer 40k
// Warhammer 40k

/datum/design/item/weapon/thrower
	name = "xenos thrower"
	id = "thrower"
	req_tech = list(TECH_MATERIAL = 6, TECH_ENGINEERING = 7, TECH_COMBAT = 7, TECH_ESOTERIC = 10)
	finish_tier = 7
	materials = list(MATERIAL_STEEL = 2000, MATERIAL_URANIUM = 7000, MATERIAL_DIAMOND = 5000)
	build_path = /obj/item/gun/projectile/heavysniper/boltaction/imperial/thrower
	sort_string = "TAPAD"

/datum/design/item/weapon/shotgunmagrave
	name = "belle magrave"
	id = "shotgunmagrave"
	req_tech = list(TECH_MATERIAL = 3, TECH_ENGINEERING = 3, TECH_COMBAT = 4)
	materials = list(MATERIAL_STEEL = 4500, MATERIAL_URANIUM = 2000, MATERIAL_DIAMOND = 2000)
	build_path = /obj/item/gun/projectile/shotgun/pump/voxlegis/magrave
	sort_string = "TAPAE"

/datum/design/item/weapon/autogun_val
	name = "valhallan autogun"
	id = "autogun_val"
	req_tech = list(TECH_MATERIAL = 4, TECH_ENGINEERING = 4, TECH_COMBAT = 5)
	finish_tier = 4
	materials = list(MATERIAL_STEEL = 4500, MATERIAL_URANIUM = 2000, MATERIAL_DIAMOND = 2000)
	build_path = /obj/item/gun/projectile/automatic/autogun/valhalla
	sort_string = "TAPAF"

/datum/design/item/weapon/autogun_krieg
	name = "krieg autogun"
	id = "autogun_krieg"
	req_tech = list(TECH_MATERIAL = 4, TECH_ENGINEERING = 4, TECH_COMBAT = 5)
	finish_tier = 4
	materials = list(MATERIAL_STEEL = 4500, MATERIAL_URANIUM = 2000, MATERIAL_DIAMOND = 2000)
	build_path = /obj/item/gun/projectile/automatic/autogun/krieg
	sort_string = "TAPAG"

/datum/design/item/weapon/stubber
	name = "heavy stubber"
	id = "stubber"
	req_tech = list(TECH_MATERIAL = 5, TECH_ENGINEERING = 5, TECH_COMBAT = 6)
	finish_tier = 4
	materials = list(MATERIAL_STEEL = 5500, MATERIAL_URANIUM = 4000, MATERIAL_DIAMOND = 4000)
	build_path = /obj/item/gun/projectile/automatic/autogun/stubber
	sort_string = "TAPAH"

/datum/design/item/weapon/stubbercog
	name = "heavy cognis stubber"
	id = "stubbercog"
	req_tech = list(TECH_MATERIAL = 6, TECH_ENGINEERING = 8, TECH_COMBAT = 7, TECH_DATA = 6)
	finish_tier = 5
	materials = list(MATERIAL_STEEL = 6500, MATERIAL_URANIUM = 5000, MATERIAL_DIAMOND = 5000)
	build_path = /obj/item/gun/projectile/automatic/autogun/stubber/cognis
	sort_string = "TAPAI"

/datum/design/item/weapon/boltrifle_astartes
	name = "godwyn boltgun (.95)"
	id = "boltrifleastartes"
	req_tech = list(TECH_MATERIAL = 8, TECH_ENGINEERING = 7, TECH_COMBAT = 10)
	finish_tier = 6
	materials = list(MATERIAL_STEEL = 15500, MATERIAL_URANIUM = 16000, MATERIAL_DIAMOND = 16000)
	build_path = /obj/item/gun/projectile/automatic/boltrifle
	sort_string = "TAPAJ"

/datum/design/item/weapon/boltrifle
	name = "locke boltgun (.75)"
	id = "boltrifle"
	req_tech = list(TECH_MATERIAL = 6, TECH_ENGINEERING = 5, TECH_COMBAT = 7)
	finish_tier = 5
	materials = list(MATERIAL_STEEL = 6500, MATERIAL_URANIUM = 6000, MATERIAL_DIAMOND = 6000)
	build_path = /obj/item/gun/projectile/automatic/boltrifle/lockebolter
	sort_string = "TAPAK"

/datum/design/item/weapon/assault_cannon
	name = "Astartes assault cannon (10mm)"
	id = "assault_cannon"
	req_tech = list(TECH_MATERIAL = 8, TECH_ENGINEERING = 8, TECH_COMBAT = 10)
	finish_tier = 7
	materials = list(MATERIAL_STEEL = 19000, MATERIAL_URANIUM = 18000, MATERIAL_DIAMOND = 18000)
	build_path = /obj/item/gun/projectile/automatic/autocannon/assault
	sort_string = "TAPAJD"

/datum/design/item/weapon/rotor_cannon
	name = "rotor cannon (8mm)"
	id = "rotor_cannon"
	req_tech = list(TECH_MATERIAL = 6, TECH_ENGINEERING = 7, TECH_COMBAT = 7)
	finish_tier = 5
	materials = list(MATERIAL_STEEL = 9000, MATERIAL_URANIUM = 6000, MATERIAL_DIAMOND = 6000)
	build_path = /obj/item/gun/projectile/automatic/autocannon/assault/human
	sort_string = "TAPAKD"

/datum/design/item/weapon/legion_rifle
	name = "legion bolt rifle (34 mm)"
	id = "legion_rifle"
	req_tech = list(TECH_MATERIAL = 10, TECH_ENGINEERING = 9, TECH_COMBAT = 12)
	finish_tier = 7
	materials = list(MATERIAL_STEEL = 19000, MATERIAL_URANIUM = 18000, MATERIAL_DIAMOND = 18000)
	build_path = /obj/item/gun/projectile/automatic/boltrifle/belt
	sort_string = "TAPAJB"

/datum/design/item/weapon/crusade_rifle
	name = "crusade bolt rifle (.95)"
	id = "crusade_rifle"
	req_tech = list(TECH_MATERIAL = 8, TECH_ENGINEERING = 7, TECH_COMBAT = 9)
	finish_tier = 6
	materials = list(MATERIAL_STEEL = 12000, MATERIAL_URANIUM = 12000, MATERIAL_DIAMOND = 12000)
	build_path = /obj/item/gun/projectile/automatic/boltrifle/belt/human
	sort_string = "TAPAKB"

/datum/design/item/weapon/legion_carbine
	name = "godwyn bolt carbine (.95)"
	id = "legion_carbine"
	req_tech = list(TECH_MATERIAL = 8, TECH_ENGINEERING = 7, TECH_COMBAT = 10)
	finish_tier = 6
	materials = list(MATERIAL_STEEL = 14000, MATERIAL_URANIUM = 16000, MATERIAL_DIAMOND = 16000)
	build_path = /obj/item/gun/projectile/automatic/boltrifle/carbine
	sort_string = "TAPAJC"

/datum/design/item/weapon/locke_carbine
	name = "locke bolt carbine (.75)"
	id = "locke_carbine"
	req_tech = list(TECH_MATERIAL = 6, TECH_ENGINEERING = 5, TECH_COMBAT = 7)
	finish_tier = 5
	materials = list(MATERIAL_STEEL = 6000, MATERIAL_URANIUM = 6000, MATERIAL_DIAMOND = 6000)
	build_path = /obj/item/gun/projectile/automatic/boltrifle/lockebolter/carbine
	sort_string = "TAPAKC"

/datum/design/item/weapon/lasgun
	name = "kantrael lasgun"
	id = "lasgun"
	req_tech = list(TECH_MATERIAL = 4, TECH_ENGINEERING = 4, TECH_MAGNET = 4, TECH_COMBAT = 4, TECH_POWER = 3)
	materials = list(MATERIAL_STEEL = 4500, MATERIAL_URANIUM = 4000, MATERIAL_DIAMOND = 6000)
	build_path = /obj/item/gun/energy/lasgun/kantrael
	sort_string = "TAPAL"

/datum/design/item/weapon/lasgun_lucius
	name = "lucius lasgun"
	id = "lasgun_lucius"
	req_tech = list(TECH_MATERIAL = 4, TECH_ENGINEERING = 4, TECH_MAGNET = 5, TECH_COMBAT = 4, TECH_POWER = 4)
	materials = list(MATERIAL_STEEL = 4700, MATERIAL_URANIUM = 4300, MATERIAL_DIAMOND = 6400)
	build_path = /obj/item/gun/energy/lasgun/lucius
	sort_string = "TAPAM"

/datum/design/item/weapon/lasgun_hotshot
	name = "hotshot lasgun"
	id = "lasgun_hotshot"
	req_tech = list(TECH_MATERIAL = 6, TECH_ENGINEERING = 6, TECH_MAGNET = 8, TECH_COMBAT = 6, TECH_POWER = 6)
	finish_tier = 6
	materials = list(MATERIAL_STEEL = 4000, MATERIAL_URANIUM = 6300, MATERIAL_DIAMOND = 8400)
	build_path = /obj/item/gun/energy/lasgun/hotshot
	sort_string = "TAPAN"

/datum/design/item/weapon/volkite
	name = "volkite carver"
	id = "volkite"
	req_tech = list(TECH_MATERIAL = 10, TECH_ENGINEERING = 9, TECH_MAGNET = 14, TECH_COMBAT = 9, TECH_POWER = 10)
	finish_tier = 7
	materials = list(MATERIAL_STEEL = 4000, MATERIAL_URANIUM = 7300, MATERIAL_DIAMOND = 9400)
	build_path = /obj/item/gun/energy/lasgun/hotshot/volkite
	sort_string = "TAPAO"

/datum/design/item/weapon/meltagun
	name = "melta gun"
	id = "meltagun"
	req_tech = list(TECH_MATERIAL = 7, TECH_ENGINEERING = 7, TECH_MAGNET = 7, TECH_COMBAT = 8, TECH_POWER = 9)
	finish_tier = 6
	materials = list(MATERIAL_STEEL = 8000, MATERIAL_URANIUM = 8900, MATERIAL_DIAMOND = 6400)
	build_path = /obj/item/gun/energy/meltagun
	sort_string = "TAPAP"

/datum/design/item/weapon/plasmarifle
	name = "plasma rifle"
	id = "plasmarifle"
	req_tech = list(TECH_MATERIAL = 8, TECH_ENGINEERING = 8, TECH_MAGNET = 8, TECH_COMBAT = 9, TECH_POWER = 10)
	finish_tier = 6
	materials = list(MATERIAL_STEEL = 4400, MATERIAL_URANIUM = 6900, MATERIAL_DIAMOND = 8400)
	build_path = /obj/item/gun/energy/plasma
	sort_string = "TAPAQ"

/datum/design/item/weapon/plasmapistol
	name = "plasma pistol"
	id = "plasmapistol"
	req_tech = list(TECH_MATERIAL = 8, TECH_ENGINEERING = 9, TECH_MAGNET = 8, TECH_COMBAT = 9, TECH_POWER = 11)
	finish_tier = 7
	materials = list(MATERIAL_STEEL = 2400, MATERIAL_URANIUM = 6300, MATERIAL_DIAMOND = 8100)
	build_path = /obj/item/gun/energy/plasma/pistol
	sort_string = "TAPAR"

/datum/design/item/weapon/plasmapistol_mech
	name = "mechanicus plasma pistol"
	id = "mplasmapistol"
	req_tech = list(TECH_MATERIAL = 10, TECH_ENGINEERING = 10, TECH_MAGNET = 10, TECH_COMBAT = 10, TECH_POWER = 13)
	materials = list(MATERIAL_STEEL = 2000, MATERIAL_URANIUM = 7600, MATERIAL_DIAMOND = 9300)
	build_path = /obj/item/gun/energy/plasma/pistol/mechanicus
	sort_string = "TAPAR"

/datum/design/item/weapon/radiumcarb
	name = "radium carbine"
	id = "radiumcarb"
	req_tech = list(TECH_MATERIAL = 7, TECH_ENGINEERING = 8, TECH_MAGNET = 7, TECH_COMBAT = 9)
	finish_tier = 7
	materials = list(MATERIAL_STEEL = 3000, MATERIAL_URANIUM = 4600, MATERIAL_DIAMOND = 6300)
	build_path = /obj/item/gun/projectile/automatic/radcarbine
	sort_string = "TAPAS"

/datum/design/item/weapon/radiumpistol
	name = "radium pistol"
	id = "radiumpist"
	req_tech = list(TECH_MATERIAL = 8, TECH_ENGINEERING = 9, TECH_MAGNET = 7, TECH_COMBAT = 9)
	finish_tier = 7
	materials = list(MATERIAL_STEEL = 2000, MATERIAL_URANIUM = 4100, MATERIAL_DIAMOND = 5300)
	build_path = /obj/item/gun/projectile/automatic/radcarbine/radpistol
	sort_string = "TAPAT"

/datum/design/item/weapon/slugpistol
	name = "slug pistol"
	id = "slugpist"
	req_tech = list(TECH_MATERIAL = 3, TECH_ENGINEERING = 2, TECH_COMBAT = 3)
	materials = list(MATERIAL_STEEL = 700, MATERIAL_URANIUM = 900)
	build_path = /obj/item/gun/projectile/pistol/slug
	sort_string = "TAPAU"

/datum/design/item/weapon/stubpistol
	name = "stub pistol"
	id = "stubpist"
	req_tech = list(TECH_MATERIAL = 2, TECH_ENGINEERING = 2, TECH_COMBAT = 2)
	materials = list(MATERIAL_STEEL = 600, MATERIAL_URANIUM = 800)
	build_path = /obj/item/gun/projectile/pistol/stub
	sort_string = "TAPAW"

/datum/design/item/weapon/tstubpistol
	name = "talon stub pistol"
	id = "tstubpist"
	req_tech = list(TECH_MATERIAL = 4, TECH_ENGINEERING = 4, TECH_COMBAT = 4)
	materials = list(MATERIAL_STEEL = 500, MATERIAL_URANIUM = 1100)
	build_path = /obj/item/gun/projectile/pistol/stub/talon
	sort_string = "TAPAX"

/datum/design/item/weapon/bpistol
	name = "bolt pistol"
	id = "boltpistol"
	req_tech = list(TECH_MATERIAL = 5, TECH_ENGINEERING = 4, TECH_COMBAT = 6)
	finish_tier = 5
	materials = list(MATERIAL_STEEL = 700, MATERIAL_URANIUM = 2500, MATERIAL_DIAMOND = 2500)
	build_path = /obj/item/gun/projectile/pistol/bolt_pistol
	sort_string = "TAPAY"

/datum/design/item/weapon/bpistold
	name = "drusian bolt pistol"
	id = "boltpistold"
	req_tech = list(TECH_MATERIAL = 6, TECH_ENGINEERING = 5, TECH_COMBAT = 7)
	finish_tier = 5
	materials = list(MATERIAL_STEEL = 500, MATERIAL_URANIUM = 3100, MATERIAL_DIAMOND = 3100)
	build_path = /obj/item/gun/projectile/pistol/bolt_pistol/drusian
	sort_string = "TAPAZ"

/datum/design/item/weapon/bpistols
	name = "sister bolt pistol"
	id = "boltpistols"
	req_tech = list(TECH_MATERIAL = 6, TECH_ENGINEERING = 6, TECH_COMBAT = 8)
	finish_tier = 5
	materials = list(MATERIAL_STEEL = 600, MATERIAL_URANIUM = 3300, MATERIAL_DIAMOND = 3300)
	build_path = /obj/item/gun/projectile/pistol/bolt_pistol/sob
	sort_string = "TAPBA"

/datum/design/item/weapon/revolver
	name = "slug revolver"
	id = "srevolver"
	req_tech = list(TECH_MATERIAL = 3, TECH_ENGINEERING = 2, TECH_COMBAT = 3)
	materials = list(MATERIAL_STEEL = 800, MATERIAL_URANIUM = 1000)
	build_path = /obj/item/gun/projectile/revolver/imperial
	sort_string = "TAPBB"

/datum/design/item/weapon/revolver2
	name = "small slug revolver"
	id = "ssrevolver"
	req_tech = list(TECH_MATERIAL = 3, TECH_ENGINEERING = 3, TECH_COMBAT = 3)
	materials = list(MATERIAL_STEEL = 600, MATERIAL_URANIUM = 900)
	build_path = /obj/item/gun/projectile/revolver/imperial/holdout
	sort_string = "TAPBC"

/datum/design/item/weapon/revolver3
	name = "heavy slug revolver"
	id = "hsrevolver"
	req_tech = list(TECH_MATERIAL = 4, TECH_ENGINEERING = 3, TECH_COMBAT = 4)
	finish_tier = 3
	materials = list(MATERIAL_STEEL = 900, MATERIAL_URANIUM = 1350)
	build_path = /obj/item/gun/projectile/revolver/imperial/heavy
	sort_string = "TAPBD"

/datum/design/item/weapon/revolver4
	name = "mateba slug revolver"
	id = "msrevolver"
	req_tech = list(TECH_MATERIAL = 5, TECH_ENGINEERING = 4, TECH_COMBAT = 5)
	finish_tier = 4
	materials = list(MATERIAL_STEEL = 1000, MATERIAL_URANIUM = 1750)
	build_path = /obj/item/gun/projectile/revolver/imperial/heavy/mateba
	sort_string = "TAPBE"

/datum/design/item/weapon/ammunition/AssembleDesignName()
	..()
	name = "Munition: ([item_name])"

/datum/design/item/weapon/ammunition/magazine/AssembleDesignName()
	item_name = "empty [name]"
	..()

/datum/design/item/weapon/ammunition/magazine/small
	name = "7mm pistol magazine"
	id = "mag_small"
	req_tech = list(TECH_MATERIAL = 2, TECH_ENGINEERING = 2, TECH_COMBAT = 2)
	materials = list(MATERIAL_STEEL = 400)
	build_path = /obj/item/ammo_magazine/pistol/small
	sort_string = "TATA001"

/datum/design/item/weapon/ammunition/magazine/top
	name = "7mm Goliath magazine"
	id = "mag_top"
	req_tech = list(TECH_MATERIAL = 3, TECH_ENGINEERING = 3, TECH_COMBAT = 3)
	finish_tier = 4
	materials = list(MATERIAL_STEEL = 500)
	build_path = /obj/item/ammo_magazine/smg_top
	sort_string = "TATA002"

/datum/design/item/weapon/ammunition/magazine/stub
	name = "10mm stub magazine"
	id = "mag_stub"
	req_tech = list(TECH_MATERIAL = 2, TECH_ENGINEERING = 2, TECH_COMBAT = 2)
	materials = list(MATERIAL_STEEL = 450)
	build_path = /obj/item/ammo_magazine/pistol
	sort_string = "TATA003"

/datum/design/item/weapon/ammunition/magazine/slug
	name = "15mm slug magazine"
	id = "mag_slug"
	req_tech = list(TECH_MATERIAL = 2, TECH_ENGINEERING = 2, TECH_COMBAT = 2)
	materials = list(MATERIAL_STEEL = 500)
	build_path = /obj/item/ammo_magazine/magnum
	sort_string = "TATA004"

/datum/design/item/weapon/ammunition/magazine/ar
	name = "8mm AR Militarum magazine"
	id = "mag_ar"
	req_tech = list(TECH_MATERIAL = 3, TECH_ENGINEERING = 2, TECH_COMBAT = 3)
	materials = list(MATERIAL_STEEL = 900)
	build_path = /obj/item/ammo_magazine/autogun/militarum
	sort_string = "TATA005"

/datum/design/item/weapon/ammunition/magazine/heavy
	name = "10mm AR magazine"
	id = "mag_heavy"
	req_tech = list(TECH_MATERIAL = 4, TECH_ENGINEERING = 3, TECH_COMBAT = 4)
	finish_tier = 3
	materials = list(MATERIAL_STEEL = 1000)
	build_path = /obj/item/ammo_magazine/heavy
	sort_string = "TATA006"

/datum/design/item/weapon/ammunition/magazine/assault_cannon
	name = "10mm assault cannon belt box"
	id = "mag_assault_cannon"
	req_tech = list(TECH_MATERIAL = 6, TECH_ENGINEERING = 5, TECH_COMBAT = 6)
	finish_tier = 4
	materials = list(MATERIAL_STEEL = 3000)
	build_path = /obj/item/ammo_magazine/assault_cannon
	sort_string = "TATA006B"

/datum/design/item/weapon/ammunition/magazine/stubber
	name = "8mm AR stubber box"
	id = "mag_stubber"
	req_tech = list(TECH_MATERIAL = 4, TECH_ENGINEERING = 3, TECH_COMBAT = 4)
	finish_tier = 3
	materials = list(MATERIAL_STEEL = 1500)
	build_path = /obj/item/ammo_magazine/autogunheavy
	sort_string = "TATA007"

/datum/design/item/weapon/ammunition/magazine/shot
	name = "16mm slug holder"
	id = "mag_shot"
	req_tech = list(TECH_MATERIAL = 2, TECH_ENGINEERING = 2, TECH_COMBAT = 2)
	materials = list(MATERIAL_STEEL = 500)
	build_path = /obj/item/ammo_magazine/shotholder
	sort_string = "TATA008"

/datum/design/item/weapon/ammunition/magazine/shot_rubber
	name = "16mm rubber slug holder"
	id = "mag_shot_rubber"
	req_tech = list(TECH_MATERIAL = 2, TECH_ENGINEERING = 2, TECH_COMBAT = 2)
	materials = list(MATERIAL_STEEL = 500)
	build_path = /obj/item/ammo_magazine/shotholder/rubber
	sort_string = "TATA008R"

/datum/design/item/weapon/ammunition/magazine/clip
	name = "xenos rod clip"
	id = "mag_clip"
	req_tech = list(TECH_MATERIAL = 5, TECH_ENGINEERING = 5, TECH_COMBAT = 4)
	finish_tier = 6
	materials = list(MATERIAL_STEEL = 600)
	build_path = /obj/item/ammo_magazine/speedloader/clip/sniper/xenos
	sort_string = "TATA009"

/datum/design/item/weapon/ammunition/magazine/speed
	name = "15mm speed loader"
	id = "mag_speed"
	req_tech = list(TECH_MATERIAL = 2, TECH_ENGINEERING = 2, TECH_COMBAT = 2)
	materials = list(MATERIAL_STEEL = 350)
	build_path = /obj/item/ammo_magazine/speedloader/revolver
	sort_string = "TATA010"

/datum/design/item/weapon/ammunition/magazine/speed_ar
	name = "8mm AR speed loader"
	id = "mag_speed_ar"
	req_tech = list(TECH_MATERIAL = 3, TECH_ENGINEERING = 2, TECH_COMBAT = 3)
	materials = list(MATERIAL_STEEL = 350)
	build_path = /obj/item/ammo_magazine/speedloader/militarum
	sort_string = "TATA011"

/datum/design/item/weapon/ammunition/magazine/bolt_pistol
	name = ".50 bolt pistol magazine"
	id = "mag_bolt_pistol"
	req_tech = list(TECH_MATERIAL = 3, TECH_ENGINEERING = 3, TECH_COMBAT = 3)
	materials = list(MATERIAL_STEEL = 800)
	build_path = /obj/item/ammo_magazine/bolt_pistol_magazine
	sort_string = "TATA012"

/datum/design/item/weapon/ammunition/magazine/bolt_rifle
	name = ".75 boltgun magazine"
	id = "mag_bolt_rifle"
	req_tech = list(TECH_MATERIAL = 4, TECH_ENGINEERING = 3, TECH_COMBAT = 4)
	materials = list(MATERIAL_STEEL = 1200)
	build_path = /obj/item/ammo_magazine/bolt_rifle_magazine
	sort_string = "TATA013"

/datum/design/item/weapon/ammunition/magazine/astartes
	name = ".95 boltgun magazine"
	id = "mag_astartes"
	req_tech = list(TECH_MATERIAL = 5, TECH_ENGINEERING = 4, TECH_COMBAT = 5)
	finish_tier = 4
	materials = list(MATERIAL_STEEL = 2000)
	build_path = /obj/item/ammo_magazine/bolt_rifle_magazine_astartes
	sort_string = "TATA014"

/datum/design/item/weapon/ammunition/magazine/smg
	name = "4mm flechette magazine"
	id = "mag_smg"
	req_tech = list(TECH_MATERIAL = 3, TECH_ENGINEERING = 3, TECH_COMBAT = 4)
	finish_tier = 5
	materials = list(MATERIAL_STEEL = 750)
	build_path = /obj/item/ammo_magazine/proto_smg
	sort_string = "TATA015"

/datum/design/item/weapon/ammunition/magazine/radpistol
	name = "radium pistol magazine"
	id = "mag_radpistol"
	req_tech = list(TECH_MATERIAL = 5, TECH_ENGINEERING = 5, TECH_COMBAT = 5)
	finish_tier = 7
	materials = list(MATERIAL_STEEL = 600)
	build_path = /obj/item/ammo_magazine/radcarbine/radpistol
	sort_string = "TATA016"

/datum/design/item/weapon/ammunition/magazine/radcarbine
	name = "radium carbine magazine"
	id = "mag_radcarbine"
	req_tech = list(TECH_MATERIAL = 5, TECH_ENGINEERING = 5, TECH_COMBAT = 5)
	finish_tier = 7
	materials = list(MATERIAL_STEEL = 900)
	build_path = /obj/item/ammo_magazine/radcarbine
	sort_string = "TATA017"

/datum/design/item/weapon/ammunition/magazine/legion
	name = "34 mm legion belt box"
	id = "mag_legion"
	req_tech = list(TECH_MATERIAL = 7, TECH_ENGINEERING = 6, TECH_COMBAT = 7)
	finish_tier = 5
	materials = list(MATERIAL_STEEL = 3000)
	build_path = /obj/item/ammo_magazine/bolt_belt
	sort_string = "TATA018"

/datum/design/item/weapon/ammunition/magazine/crusade
	name = ".95 crusade belt box"
	id = "mag_crusade"
	req_tech = list(TECH_MATERIAL = 5, TECH_ENGINEERING = 5, TECH_COMBAT = 5)
	finish_tier = 4
	materials = list(MATERIAL_STEEL = 2000)
	build_path = /obj/item/ammo_magazine/bolt_belt/human
	sort_string = "TATA019"

/datum/design/item/weapon/ammunition/magazine/stub_rifle
	name = "12mmR stripper clip"
	id = "mag_stub_rifle"
	req_tech = list(TECH_MATERIAL = 3, TECH_ENGINEERING = 2, TECH_COMBAT = 3)
	materials = list(MATERIAL_STEEL = 400)
	build_path = /obj/item/ammo_magazine/speedloader/clip/stub
	sort_string = "TATA020"

/datum/design/item/weapon/ammunition/rounds
	finish_skill = SKILL_DEVICES

/datum/design/item/weapon/ammunition/rounds/AssembleDesignName()
	var/obj/item/ammo_casing/round_type = build_path
	if(round_type)
		item_name = "[initial(round_type.loose_limit)] [name]"
	..()

/datum/design/item/weapon/ammunition/rounds/Fabricate(newloc, fabricator)
	var/obj/item/ammo_casing/round_type = build_path
	return new /obj/item/ammo_magazine/handful(newloc, round_type, initial(round_type.loose_limit))

/datum/design/item/weapon/ammunition/rounds/small
	name = "7mm rounds"
	id = "rounds_small"
	req_tech = list(TECH_MATERIAL = 2, TECH_ENGINEERING = 2, TECH_COMBAT = 2)
	materials = list(MATERIAL_STEEL = 800)
	build_path = /obj/item/ammo_casing/pistol/tech
	sort_string = "TATB018"

/datum/design/item/weapon/ammunition/rounds/small_ap
	name = "7mm AP rounds"
	id = "rounds_small_ap"
	req_tech = list(TECH_MATERIAL = 3, TECH_ENGINEERING = 2, TECH_COMBAT = 4)
	finish_tier = 3
	materials = list(MATERIAL_STEEL = 900, MATERIAL_URANIUM = 800)
	build_path = /obj/item/ammo_casing/pistol/tech/ap
	sort_string = "TATB019"

/datum/design/item/weapon/ammunition/rounds/small_kp
	name = "7mm KP rounds"
	id = "rounds_small_kp"
	req_tech = list(TECH_MATERIAL = 5, TECH_ENGINEERING = 2, TECH_COMBAT = 6)
	materials = list(MATERIAL_STEEL = 900, MATERIAL_URANIUM = 450, MATERIAL_DIAMOND = 450)
	build_path = /obj/item/ammo_casing/pistol/tech/kp
	finish_difficulty = 30
	sort_string = "TATB020"

/datum/design/item/weapon/ammunition/rounds/small_ms
	name = "7mm MS rounds"
	id = "rounds_small_ms"
	req_tech = list(TECH_MATERIAL = 4, TECH_ENGINEERING = 3, TECH_COMBAT = 5)
	materials = list(MATERIAL_STEEL = 900, MATERIAL_URANIUM = 350, MATERIAL_DIAMOND = 350)
	build_path = /obj/item/ammo_casing/pistol/tech/ms
	finish_difficulty = 30
	sort_string = "TATB021"

/datum/design/item/weapon/ammunition/rounds/stub
	name = "10mm rounds"
	id = "rounds_stub"
	req_tech = list(TECH_MATERIAL = 2, TECH_ENGINEERING = 2, TECH_COMBAT = 2)
	materials = list(MATERIAL_STEEL = 900)
	build_path = /obj/item/ammo_casing/pistol
	sort_string = "TATB022"

/datum/design/item/weapon/ammunition/rounds/stub_ap
	name = "10mm AP rounds"
	id = "rounds_stub_ap"
	req_tech = list(TECH_MATERIAL = 3, TECH_ENGINEERING = 2, TECH_COMBAT = 4)
	finish_tier = 3
	materials = list(MATERIAL_STEEL = 1000, MATERIAL_URANIUM = 1000)
	build_path = /obj/item/ammo_casing/pistol/ap
	sort_string = "TATB023"

/datum/design/item/weapon/ammunition/rounds/stub_kp
	name = "10mm KP rounds"
	id = "rounds_stub_kp"
	req_tech = list(TECH_MATERIAL = 5, TECH_ENGINEERING = 2, TECH_COMBAT = 6)
	materials = list(MATERIAL_STEEL = 1000, MATERIAL_URANIUM = 550, MATERIAL_DIAMOND = 550)
	build_path = /obj/item/ammo_casing/pistol/kp
	finish_difficulty = 30
	sort_string = "TATB024"

/datum/design/item/weapon/ammunition/rounds/stub_ms
	name = "10mm MS rounds"
	id = "rounds_stub_ms"
	req_tech = list(TECH_MATERIAL = 4, TECH_ENGINEERING = 3, TECH_COMBAT = 5)
	materials = list(MATERIAL_STEEL = 1000, MATERIAL_URANIUM = 450, MATERIAL_DIAMOND = 450)
	build_path = /obj/item/ammo_casing/pistol/ms
	finish_difficulty = 30
	sort_string = "TATB025"

/datum/design/item/weapon/ammunition/rounds/slug
	name = "15mm rounds"
	id = "rounds_slug"
	req_tech = list(TECH_MATERIAL = 2, TECH_ENGINEERING = 2, TECH_COMBAT = 3)
	materials = list(MATERIAL_STEEL = 1300)
	build_path = /obj/item/ammo_casing/magnum
	sort_string = "TATB026"

/datum/design/item/weapon/ammunition/rounds/slug_ap
	name = "15mm AP rounds"
	id = "rounds_slug_ap"
	req_tech = list(TECH_MATERIAL = 4, TECH_ENGINEERING = 2, TECH_COMBAT = 5)
	finish_tier = 3
	materials = list(MATERIAL_STEEL = 1600, MATERIAL_URANIUM = 1600)
	build_path = /obj/item/ammo_casing/magnum/ap
	sort_string = "TATB027"

/datum/design/item/weapon/ammunition/rounds/slug_kp
	name = "15mm KP rounds"
	id = "rounds_slug_kp"
	req_tech = list(TECH_MATERIAL = 6, TECH_ENGINEERING = 2, TECH_COMBAT = 7)
	materials = list(MATERIAL_STEEL = 1600, MATERIAL_URANIUM = 900, MATERIAL_DIAMOND = 900)
	build_path = /obj/item/ammo_casing/magnum/kp
	finish_difficulty = 30
	sort_string = "TATB028"

/datum/design/item/weapon/ammunition/rounds/slug_ms
	name = "15mm MS rounds"
	id = "rounds_slug_ms"
	req_tech = list(TECH_MATERIAL = 4, TECH_ENGINEERING = 3, TECH_COMBAT = 6)
	materials = list(MATERIAL_STEEL = 1600, MATERIAL_URANIUM = 700, MATERIAL_DIAMOND = 700)
	build_path = /obj/item/ammo_casing/magnum/ms
	finish_difficulty = 30
	sort_string = "TATB029"

/datum/design/item/weapon/ammunition/rounds/ar
	name = "8mm AR rounds"
	id = "rounds_ar"
	req_tech = list(TECH_MATERIAL = 3, TECH_ENGINEERING = 2, TECH_COMBAT = 3)
	materials = list(MATERIAL_STEEL = 850)
	build_path = /obj/item/ammo_casing/autogun/militarum
	sort_string = "TATB030"

/datum/design/item/weapon/ammunition/rounds/ar_ap
	name = "8mm AR AP rounds"
	id = "rounds_ar_ap"
	req_tech = list(TECH_MATERIAL = 4, TECH_ENGINEERING = 2, TECH_COMBAT = 5)
	finish_tier = 3
	materials = list(MATERIAL_STEEL = 1100, MATERIAL_URANIUM = 500)
	build_path = /obj/item/ammo_casing/autogun/militarum/ap
	sort_string = "TATB031"

/datum/design/item/weapon/ammunition/rounds/ar_kp
	name = "8mm AR KP rounds"
	id = "rounds_ar_kp"
	req_tech = list(TECH_MATERIAL = 6, TECH_ENGINEERING = 3, TECH_COMBAT = 7)
	materials = list(MATERIAL_STEEL = 1100, MATERIAL_URANIUM = 400, MATERIAL_DIAMOND = 350)
	build_path = /obj/item/ammo_casing/autogun/militarum/kp
	finish_difficulty = 30
	sort_string = "TATB032"

/datum/design/item/weapon/ammunition/rounds/ar_ms
	name = "8mm AR MS rounds"
	id = "rounds_ar_ms"
	req_tech = list(TECH_MATERIAL = 4, TECH_ENGINEERING = 3, TECH_COMBAT = 6)
	materials = list(MATERIAL_STEEL = 1100, MATERIAL_URANIUM = 300, MATERIAL_DIAMOND = 250)
	build_path = /obj/item/ammo_casing/autogun/militarum/ms
	finish_difficulty = 30
	sort_string = "TATB033"

/datum/design/item/weapon/ammunition/rounds/heavy
	name = "10mm AR rounds"
	id = "rounds_heavy"
	req_tech = list(TECH_MATERIAL = 4, TECH_ENGINEERING = 3, TECH_COMBAT = 4)
	finish_tier = 3
	materials = list(MATERIAL_STEEL = 1200)
	build_path = /obj/item/ammo_casing/heavy
	sort_string = "TATB034"

/datum/design/item/weapon/ammunition/rounds/heavy_ap
	name = "10mm AR AP rounds"
	id = "rounds_heavy_ap"
	req_tech = list(TECH_MATERIAL = 5, TECH_ENGINEERING = 3, TECH_COMBAT = 6)
	finish_tier = 3
	materials = list(MATERIAL_STEEL = 1500, MATERIAL_URANIUM = 600)
	build_path = /obj/item/ammo_casing/heavy/ap
	sort_string = "TATB035"

/datum/design/item/weapon/ammunition/rounds/heavy_kp
	name = "10mm AR KP rounds"
	id = "rounds_heavy_kp"
	req_tech = list(TECH_MATERIAL = 7, TECH_ENGINEERING = 4, TECH_COMBAT = 8)
	materials = list(MATERIAL_STEEL = 1500, MATERIAL_URANIUM = 500, MATERIAL_DIAMOND = 450)
	build_path = /obj/item/ammo_casing/heavy/kp
	finish_difficulty = 30
	sort_string = "TATB036"

/datum/design/item/weapon/ammunition/rounds/heavy_ms
	name = "10mm AR MS rounds"
	id = "rounds_heavy_ms"
	req_tech = list(TECH_MATERIAL = 5, TECH_ENGINEERING = 4, TECH_COMBAT = 7)
	materials = list(MATERIAL_STEEL = 1500, MATERIAL_URANIUM = 350, MATERIAL_DIAMOND = 300)
	build_path = /obj/item/ammo_casing/heavy/ms
	finish_difficulty = 30
	sort_string = "TATB037"

/datum/design/item/weapon/ammunition/rounds/shot
	name = "16mm slugs"
	id = "rounds_shot"
	req_tech = list(TECH_MATERIAL = 2, TECH_ENGINEERING = 2, TECH_COMBAT = 3)
	materials = list(MATERIAL_STEEL = 3200)
	build_path = /obj/item/ammo_casing/shotgun
	sort_string = "TATB038"

/datum/design/item/weapon/ammunition/rounds/shot_rubber
	name = "16mm rubber slugs"
	id = "rounds_shot_rubber"
	req_tech = list(TECH_MATERIAL = 2, TECH_ENGINEERING = 2, TECH_COMBAT = 3)
	materials = list(MATERIAL_STEEL = 1600, MATERIAL_PLASTIC = 1200)
	build_path = /obj/item/ammo_casing/shotgun/rubber
	sort_string = "TATB038R"

/datum/design/item/weapon/ammunition/rounds/shot_ap
	name = "16mm AP slugs"
	id = "rounds_shot_ap"
	req_tech = list(TECH_MATERIAL = 4, TECH_ENGINEERING = 2, TECH_COMBAT = 5)
	finish_tier = 3
	materials = list(MATERIAL_STEEL = 3200, MATERIAL_DIAMOND = 1000)
	build_path = /obj/item/ammo_casing/shotgun/ap
	sort_string = "TATB039"

/datum/design/item/weapon/ammunition/rounds/shot_kp
	name = "16mm KP slugs"
	id = "rounds_shot_kp"
	req_tech = list(TECH_MATERIAL = 6, TECH_ENGINEERING = 3, TECH_COMBAT = 7)
	materials = list(MATERIAL_STEEL = 3200, MATERIAL_URANIUM = 600, MATERIAL_DIAMOND = 1000)
	build_path = /obj/item/ammo_casing/shotgun/kp
	finish_difficulty = 30
	sort_string = "TATB040"

/datum/design/item/weapon/ammunition/rounds/shot_ms
	name = "16mm MS slugs"
	id = "rounds_shot_ms"
	req_tech = list(TECH_MATERIAL = 4, TECH_ENGINEERING = 3, TECH_COMBAT = 6)
	materials = list(MATERIAL_STEEL = 3200, MATERIAL_URANIUM = 500, MATERIAL_DIAMOND = 600)
	build_path = /obj/item/ammo_casing/shotgun/ms
	finish_difficulty = 30
	sort_string = "TATB041"

/datum/design/item/weapon/ammunition/rounds/bolt_pistol
	name = ".50 pistol bolts"
	id = "rounds_bolt_pistol"
	req_tech = list(TECH_MATERIAL = 4, TECH_ENGINEERING = 3, TECH_COMBAT = 5)
	finish_tier = 3
	materials = list(MATERIAL_STEEL = 1250, MATERIAL_URANIUM = 1250, MATERIAL_DIAMOND = 375)
	build_path = /obj/item/ammo_casing/boltpistol
	sort_string = "TATB042"

/datum/design/item/weapon/ammunition/rounds/bolt_pistol_kp
	name = ".50 pistol KP bolts"
	id = "rounds_bolt_pistol_kp"
	req_tech = list(TECH_MATERIAL = 7, TECH_ENGINEERING = 4, TECH_COMBAT = 8)
	materials = list(MATERIAL_STEEL = 625, MATERIAL_URANIUM = 850, MATERIAL_DIAMOND = 350)
	build_path = /obj/item/ammo_casing/boltpistol/kp
	finish_difficulty = 30
	sort_string = "TATB043"

/datum/design/item/weapon/ammunition/rounds/bolt_pistol_ms
	name = ".50 pistol MS bolts"
	id = "rounds_bolt_pistol_ms"
	req_tech = list(TECH_MATERIAL = 5, TECH_ENGINEERING = 4, TECH_COMBAT = 7)
	materials = list(MATERIAL_STEEL = 625, MATERIAL_URANIUM = 800, MATERIAL_DIAMOND = 325)
	build_path = /obj/item/ammo_casing/boltpistol/ms
	finish_difficulty = 30
	sort_string = "TATB044"

/datum/design/item/weapon/ammunition/rounds/bolt_rifle
	name = ".75 boltgun rounds"
	id = "rounds_bolt_rifle"
	req_tech = list(TECH_MATERIAL = 5, TECH_ENGINEERING = 4, TECH_COMBAT = 6)
	finish_tier = 4
	materials = list(MATERIAL_STEEL = 1350, MATERIAL_URANIUM = 1400, MATERIAL_DIAMOND = 400)
	build_path = /obj/item/ammo_casing/bolter
	sort_string = "TATB045"

/datum/design/item/weapon/ammunition/rounds/bolt_rifle_kp
	name = ".75 boltgun KP rounds"
	id = "rounds_bolt_rifle_kp"
	req_tech = list(TECH_MATERIAL = 8, TECH_ENGINEERING = 5, TECH_COMBAT = 9)
	materials = list(MATERIAL_STEEL = 700, MATERIAL_URANIUM = 900, MATERIAL_DIAMOND = 400)
	build_path = /obj/item/ammo_casing/bolter/kp
	finish_difficulty = 40
	sort_string = "TATB046"

/datum/design/item/weapon/ammunition/rounds/bolt_rifle_ms
	name = ".75 boltgun MS rounds"
	id = "rounds_bolt_rifle_ms"
	req_tech = list(TECH_MATERIAL = 6, TECH_ENGINEERING = 5, TECH_COMBAT = 8)
	materials = list(MATERIAL_STEEL = 700, MATERIAL_URANIUM = 850, MATERIAL_DIAMOND = 375)
	build_path = /obj/item/ammo_casing/bolter/ms
	finish_difficulty = 40
	sort_string = "TATB047"

/datum/design/item/weapon/ammunition/rounds/astartes
	name = ".95 heavy bolts"
	id = "rounds_astartes"
	req_tech = list(TECH_MATERIAL = 6, TECH_ENGINEERING = 5, TECH_COMBAT = 7)
	finish_tier = 4
	materials = list(MATERIAL_STEEL = 1900, MATERIAL_URANIUM = 1800, MATERIAL_DIAMOND = 500)
	build_path = /obj/item/ammo_casing/bolter/astartes
	sort_string = "TATB048"

/datum/design/item/weapon/ammunition/rounds/stun
	name = "16mm stun shells"
	id = "rounds_stun"
	req_tech = list(TECH_MATERIAL = 3, TECH_COMBAT = 4)
	finish_tier = 3
	materials = list(MATERIAL_STEEL = 12000, MATERIAL_GLASS = 4000)
	build_path = /obj/item/ammo_casing/shotgun/stunshell
	sort_string = "TATB049"

/datum/design/item/weapon/ammunition/rounds/emp_shell
	name = "16mm haywire slugs"
	id = "rounds_emp_shell"
	req_tech = list(TECH_MATERIAL = 4, TECH_COMBAT = 6, TECH_MAGNET = 5)
	finish_tier = 4
	materials = list(MATERIAL_STEEL = 12000, MATERIAL_URANIUM = 6000)
	build_path = /obj/item/ammo_casing/shotgun/emp
	sort_string = "TATB050"

/datum/design/item/weapon/ammunition/rounds/emp_small
	name = "7mm haywire rounds"
	id = "rounds_emp_small"
	req_tech = list(TECH_MATERIAL = 3, TECH_COMBAT = 5, TECH_MAGNET = 5)
	finish_tier = 3
	materials = list(MATERIAL_STEEL = 3500, MATERIAL_URANIUM = 1500)
	build_path = /obj/item/ammo_casing/pistol/tech/emp
	sort_string = "TATB051"

/datum/design/item/weapon/ammunition/rounds/emp_pistol
	name = "10mm haywire rounds"
	id = "rounds_emp_pistol"
	req_tech = list(TECH_MATERIAL = 3, TECH_COMBAT = 5, TECH_MAGNET = 5)
	finish_tier = 3
	materials = list(MATERIAL_STEEL = 3500, MATERIAL_URANIUM = 1500)
	build_path = /obj/item/ammo_casing/pistol/emp
	sort_string = "TATB052"

/datum/design/item/weapon/ammunition/rounds/flechette
	name = "4mm flechettes"
	id = "rounds_flechette"
	req_tech = list(TECH_MATERIAL = 4, TECH_COMBAT = 5)
	materials = list(MATERIAL_STEEL = 700, MATERIAL_DIAMOND = 100, MATERIAL_SILVER = 250)
	build_path = /obj/item/ammo_casing/flechette
	sort_string = "TATB053"

/datum/design/item/weapon/ammunition/rounds/thrower
	name = "xenos rods"
	id = "rounds_thrower"
	req_tech = list(TECH_MATERIAL = 5, TECH_ENGINEERING = 6, TECH_COMBAT = 5, TECH_ESOTERIC = 6)
	materials = list(MATERIAL_STEEL = 3000, MATERIAL_URANIUM = 4500, MATERIAL_DIAMOND = 3300)
	build_path = /obj/item/ammo_casing/xenos/bos
	sort_string = "TATB054"

/datum/design/item/weapon/ammunition/rounds/rad_pistol
	name = "radium pistol rounds"
	id = "rounds_rad_pistol"
	req_tech = list(TECH_MATERIAL = 6, TECH_ENGINEERING = 6, TECH_COMBAT = 7, TECH_MAGNET = 5)
	materials = list(MATERIAL_STEEL = 1600, MATERIAL_URANIUM = 3000, MATERIAL_DIAMOND = 600)
	build_path = /obj/item/ammo_casing/radcarbine/radpistol
	sort_string = "TATB055"

/datum/design/item/weapon/ammunition/rounds/rad_carbine
	name = "radium carbine rounds"
	id = "rounds_rad_carbine"
	req_tech = list(TECH_MATERIAL = 6, TECH_ENGINEERING = 6, TECH_COMBAT = 7, TECH_MAGNET = 5)
	materials = list(MATERIAL_STEEL = 2000, MATERIAL_URANIUM = 3800, MATERIAL_DIAMOND = 900)
	build_path = /obj/item/ammo_casing/radcarbine
	sort_string = "TATB056"

/datum/design/item/weapon/ammunition/rounds/legion
	name = "34 mm heavy bolts"
	id = "rounds_legion"
	req_tech = list(TECH_MATERIAL = 8, TECH_ENGINEERING = 6, TECH_COMBAT = 9)
	finish_tier = 5
	materials = list(MATERIAL_STEEL = 2600, MATERIAL_URANIUM = 2400, MATERIAL_DIAMOND = 800)
	build_path = /obj/item/ammo_casing/bolter/astartes/heavy
	sort_string = "TATB057"

/datum/design/item/weapon/ammunition/rounds/stub_rifle
	name = "12mmR stub rounds"
	id = "rounds_stub_rifle"
	req_tech = list(TECH_MATERIAL = 3, TECH_ENGINEERING = 3, TECH_COMBAT = 3)
	materials = list(MATERIAL_STEEL = 2400)
	build_path = /obj/item/ammo_casing/sniper
	sort_string = "TATB058"

/datum/design/item/weapon/ammunition/rounds/stub_rifle_ap
	name = "12mmR AP stub rounds"
	id = "rounds_stub_rifle_ap"
	req_tech = list(TECH_MATERIAL = 5, TECH_ENGINEERING = 3, TECH_COMBAT = 5)
	finish_tier = 3
	materials = list(MATERIAL_STEEL = 3000, MATERIAL_URANIUM = 1600)
	build_path = /obj/item/ammo_casing/sniper/ap
	sort_string = "TATB059"

/datum/design/item/weapon/ammunition/rounds/stub_rifle_kp
	name = "12mmR KP stub rounds"
	id = "rounds_stub_rifle_kp"
	req_tech = list(TECH_MATERIAL = 6, TECH_ENGINEERING = 4, TECH_COMBAT = 7)
	materials = list(MATERIAL_STEEL = 3000, MATERIAL_URANIUM = 1100, MATERIAL_DIAMOND = 1000)
	build_path = /obj/item/ammo_casing/sniper/kp
	finish_difficulty = 30
	sort_string = "TATB060"

/datum/design/item/weapon/ammunition/rounds/stub_rifle_ms
	name = "12mmR MS stub rounds"
	id = "rounds_stub_rifle_ms"
	req_tech = list(TECH_MATERIAL = 5, TECH_ENGINEERING = 4, TECH_COMBAT = 6)
	materials = list(MATERIAL_STEEL = 3000, MATERIAL_URANIUM = 900, MATERIAL_DIAMOND = 850)
	build_path = /obj/item/ammo_casing/sniper/ms
	finish_difficulty = 30
	sort_string = "TATB061"

/datum/design/item/weapon/ammunition/laspack
	name = "laspack"
	id = "laspack"
	desc = "A standard charge pack for las weapons."
	req_tech = list(TECH_MATERIAL = 2, TECH_ENGINEERING = 2, TECH_POWER = 3)
	materials = list(MATERIAL_STEEL = 2500, MATERIAL_URANIUM = 2200)
	build_path = /obj/item/cell/device/high/laspack
	sort_string = "TATAU"

/datum/design/item/weapon/ammunition/laspack_hot
	name = "hotshot laspack"
	id = "hlaspack"
	desc = "A high-output charge pack for hotshot weapons and longlas rifles."
	req_tech = list(TECH_MATERIAL = 4, TECH_ENGINEERING = 4, TECH_POWER = 5)
	finish_tier = 4
	materials = list(MATERIAL_STEEL = 1500, MATERIAL_URANIUM = 3200)
	build_path = /obj/item/cell/device/high/laspack/hotshot
	sort_string = "TATAV"

/datum/design/item/weapon/ammunition/laspack_mech
	name = "Mechanicus power pack"
	id = "mlaspack"
	desc = "A high-capacity pack for plasma weapons and volkite calivers."
	req_tech = list(TECH_MATERIAL = 5, TECH_ENGINEERING = 5, TECH_POWER = 7)
	finish_tier = 5
	materials = list(MATERIAL_STEEL = 1500, MATERIAL_URANIUM = 4200)
	build_path = /obj/item/cell/device/high/mechanicus
	sort_string = "TATAW"

/datum/design/item/weapon/ammunition/melta
	name = "melta pack"
	id = "meltapack"
	desc = "A promethium fuel pack for melta weapons."
	req_tech = list(TECH_MATERIAL = 5, TECH_ENGINEERING = 5, TECH_POWER = 7)
	finish_tier = 4
	materials = list(MATERIAL_STEEL = 1900, MATERIAL_URANIUM = 3000)
	build_path = /obj/item/cell/device/high/melta
	sort_string = "TATAX"
