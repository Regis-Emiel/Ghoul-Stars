/obj/item/gun/projectile/heavysniper/boltaction/imperial/lever
	name = "Boscolet lever rifle"
	default_quality = QUALITY_AVERAGE
	desc = "A stub rifle with a loop lever under the wrist of the stock. Its tube holds six 12mmR cartridges."
	icon_state = "brushgun"
	item_state = "brushgun"
	wielded_item_state = "brushgun"
	max_shells = 6
	fire_delay = 3.5
	accuracy = 0

/obj/item/gun/projectile/heavysniper/boltaction/imperial/lever/on_update_icon()
	icon_state = getAmmo() ? "brushgun" : "brushgun-e"
	update_held_icon()

/obj/item/ammo_casing/kroot
	name = "Kroot rifle cartridge"
	desc = "A long, heavy cartridge for a Kroot hunting rifle."
	icon_state = "krootcasing"
	caliber = "Kroot"
	projectile_type = /obj/item/projectile/bullet/rifle/kroot

/obj/item/projectile/bullet/rifle/kroot
	name = "Kroot hunting slug"
	damage = 49
	armor_penetration = 24

/obj/item/ammo_magazine/kroot
	name = "Kroot rifle ammunition"
	desc = "A packet of heavy hunting cartridges."
	icon_state = "kroot"
	mag_type = SPEEDLOADER
	caliber = "Kroot"
	ammo_type = /obj/item/ammo_casing/kroot
	max_ammo = 5

/obj/item/gun/projectile/heavysniper/boltaction/imperial/kroot
	name = "Kroot rifle"
	default_quality = QUALITY_AVERAGE
	desc = "A long hunting rifle with a blade at each end. The stock is wrapped in strips of hide."
	icon_state = "krootrifle"
	item_state = "krootrifle"
	wielded_item_state = "krootrifle-wielded"
	caliber = "Kroot"
	ammo_type = /obj/item/ammo_casing/kroot
	max_shells = 5
	fire_delay = 6
	force = 30
	sharp = TRUE
	edge = TRUE
	armor_penetration = 4
	attack_verb = list("slashed", "stabbed")

/obj/item/gun/projectile/heavysniper/boltaction/imperial/kroot/on_update_icon()
	icon_state = initial(icon_state)
	update_held_icon()

/obj/item/gun/projectile/shotgun/pump/accatran
	name = "Accatran Mk XI shotgun"
	default_quality = QUALITY_AVERAGE
	desc = "A pump-action assault shotgun with a seven-shell tube beneath the barrel."
	max_shells = 7
	force = 20

/obj/item/gun/projectile/revolver/imperial/mervex
	name = "Mervex revolver"
	default_quality = QUALITY_AVERAGE
	desc = "A polished six-shot revolver with a dark wooden grip."
	icon_state = "mervex"
	max_shells = 6
	accuracy = 0.5

/obj/item/gun/projectile/revolver/imperial/messina
	name = "Messina stub revolver"
	default_quality = QUALITY_AVERAGE
	desc = "A six-shot stub revolver with a frame of folded sheet metal."
	max_shells = 6
	accuracy = -0.5
	w_class = ITEM_SIZE_SMALL

/obj/item/gun/projectile/revolver/imperial/heavy/penitent
	name = "Eight Thousander"
	default_quality = QUALITY_AVERAGE
	desc = "An unusually heavy slug revolver with an eight-shot cylinder."
	max_shells = 8
	force = 15
	fire_delay = 4

/obj/item/gun/projectile/revolver/imperial/gavel
	name = "Gavel of Authority"
	quality_profile = QUALITY_MELEE | QUALITY_RECOIL | QUALITY_SPREAD
	default_quality = QUALITY_AVERAGE
	desc = "A marshal's revolver with a cylinder bored for six shotgun shells."
	icon_state = "mrevolver"
	caliber = CALIBER_SHOTGUN
	ammo_type = /obj/item/ammo_casing/shotgun
	max_shells = 6
	force = 18
	fire_delay = 6
	accuracy = -1
	one_hand_penalty = 2

/obj/item/gun/projectile/revolver/imperial/villiers
	name = "Villiers auto-revolver"
	default_quality = QUALITY_AVERAGE
	desc = "A recoil-operated revolver with a low barrel and a six-shot cylinder."
	max_shells = 6
	fire_delay = 2.8
	accuracy = -0.5

/obj/item/gun/projectile/pistol/stub/messina
	name = "Messina-pattern stub pistol"
	default_quality = QUALITY_AVERAGE
	desc = "A rough cast frame encloses the action of this 10mm hive pistol."
	icon_state = "handgun7"
	accuracy = -1

/obj/item/gun/projectile/pistol/stub/messina/on_update_icon()
	icon_state = initial(icon_state)
	update_held_icon()

/obj/item/gun/projectile/pistol/stub/messina/broomhandle
	name = "Messina broomhandle"
	default_quality = QUALITY_AVERAGE
	desc = "A narrow wooden grip and a long barrel give this stub pistol its distinctive profile."
	icon_state = "sheetp"
	accuracy = 0
	fire_delay = 3.5

/obj/item/gun/projectile/pistol/stub/messina/broomhandle/on_update_icon()
	icon_state = magazine_icon_state()

/obj/item/gun/projectile/pistol/stub/messina/broomhandle/genmessor
	name = "Genmessor stub pistol"
	default_quality = QUALITY_AVERAGE
	desc = "A compact copy of the broomhandle with a shorter barrel and a cut-down grip."
	w_class = ITEM_SIZE_SMALL
	accuracy = -1
	fire_delay = 3

/obj/item/gun/projectile/pistol/stub/talon/renegade
	name = "renegade autopistol"
	default_quality = QUALITY_AVERAGE
	desc = "A Talon stub pistol with a crude burst selector cut into the frame."
	burst = 2
	burst_delay = 1.6
	fire_delay = 3.8
	accuracy = -1.5

/obj/item/ammo_magazine/astartes_sidearm
	name = "Mark III bolt pistol magazine"
	desc = "A short magazine holding ten .95 Astartes bolts."
	icon_state = "boltyp"
	empty_icon_state = "boltyp-0"
	mag_type = MAGAZINE
	caliber = CALIBER_BOLT_ASTARTES
	ammo_type = /obj/item/ammo_casing/bolter/astartes
	max_ammo = 10

/obj/item/gun/projectile/pistol/bolt_pistol/astartes
	name = "Mark III Astartes bolt pistol"
	default_quality = QUALITY_AVERAGE
	desc = "The grip and trigger guard of this .95 bolt pistol are sized for an armoured gauntlet."
	icon_state = "ultrabpistol"
	caliber = CALIBER_BOLT_ASTARTES
	ammo_type = /obj/item/ammo_casing/bolter/astartes
	magazine_type = /obj/item/ammo_magazine/astartes_sidearm
	allowed_magazines = /obj/item/ammo_magazine/astartes_sidearm
	oversized_grip = TRUE
	w_class = ITEM_SIZE_LARGE
	fire_delay = 5
	one_hand_penalty = 2

/obj/item/gun/projectile/automatic/boltrifle/lockebolter/inferno
	name = "Inferno bolter"
	default_quality = QUALITY_AVERAGE
	desc = "A gilt boltgun with a horned muzzle and a magazine well cut for .75 bolts."
	icon_state = "1kbolter"
	item_state = "ksonsbolter"
	wielded_item_state = "ksonsbolter"
	accuracy = -1

/obj/item/gun/projectile/automatic/machine_pistol/boscelot
	name = "Boscelot stub submachine gun"
	default_quality = QUALITY_AVERAGE
	desc = "A short tubular receiver and a side magazine well give this stub gun a lopsided balance."
	icon_state = "sten"
	one_hand_penalty = 2

/obj/item/gun/projectile/automatic/machine_pistol/boscelot/on_update_icon()
	icon_state = initial(icon_state)
	update_held_icon()

/obj/item/gun/projectile/automatic/merc_smg/villiers
	name = "Villiers stub submachine gun"
	default_quality = QUALITY_AVERAGE
	icon = 'icons/obj/guns/40kproj.dmi'
	safety_icon = null
	desc = "A Valhallan submachine gun with a heavy wooden stock and a straight magazine."
	icon_state = "auto_grim"
	item_state = "auto_grim"
	wielded_item_state = "auto_grim-wielded"
	force = 15

/obj/item/gun/projectile/automatic/merc_smg/villiers/on_update_icon()
	icon_state = magazine_icon_state("", "")

/obj/item/gun/projectile/automatic/autogun/soulburn
	name = "Mk.23 Soulburn autogun"
	default_quality = QUALITY_AVERAGE
	desc = "A compact frontier autogun with a stamped receiver and folding stock."
	force = 13
	accuracy = -1.5
	one_hand_penalty = 0.8

/obj/item/gun/projectile/automatic/autogun/messina
	name = "Messina-pattern autogun"
	default_quality = QUALITY_AVERAGE
	desc = "An inexpensive service rifle with a plain wooden stock and a sheet-metal receiver."
	icon_state = "autogun_agrip"
	item_state = "autorifle"
	wielded_item_state = "autorifle-wielded"
	accuracy = -1.5
	one_hand_penalty = 2

/obj/item/gun/projectile/automatic/autogun/messina/on_update_icon()
	icon_state = initial(icon_state)
	update_held_icon()

/obj/item/gun/projectile/automatic/autogun/stubber/valhallan
	name = "Valhallan heavy stubber"
	default_quality = QUALITY_AVERAGE
	desc = "A belt-fed heavy stubber with a broad winter trigger guard."
	accuracy = 0.5
	one_hand_penalty = 4

/obj/item/gun/projectile/automatic/autogun/stubber/villiers
	name = "Villiers heavy stubber"
	default_quality = QUALITY_AVERAGE
	desc = "A short-barrelled heavy stubber with a lightened receiver."
	accuracy = -1
	one_hand_penalty = 2.5

/obj/item/gun/launcher/grenade/mezoa
	name = "Mezoa-pattern grenade launcher"
	default_quality = QUALITY_AVERAGE
	desc = "A drum-fed grenade launcher with a short foregrip and a heavy barrel shroud."
	icon = 'icons/obj/guns/40kOther.dmi'
	icon_state = "boomer"
	force = 15

/obj/item/gun/flamer/hand
	name = "hand scorcher"
	default_quality = QUALITY_AVERAGE
	desc = "A pistol-sized flamer with a short nozzle and a three-shot promethium flask."
	icon = 'icons/obj/guns/40kOther.dmi'
	icon_state = "handflamer_on"
	w_class = ITEM_SIZE_NORMAL
	slot_flags = SLOT_BELT|SLOT_HOLSTER
	one_hand_penalty = 0
	can_autofire = FALSE
	fire_delay = 9
	fuel = 3
	jet_type = /obj/item/projectile/promethium/hand

/obj/item/projectile/promethium/hand
	damage = 18
	jet_length = 3

/obj/item/ammo_casing/shuriken
	name = "shuriken wafer"
	leaves_residue = FALSE
	desc = "A thin wafer of bonded crystal."
	caliber = "shuriken"
	projectile_type = /obj/item/projectile/bullet/rifle/shuriken/catapult

/obj/item/ammo_casing/shuriken/pistol
	name = "pistol shuriken wafer"
	caliber = "pistol shuriken"
	projectile_type = /obj/item/projectile/bullet/rifle/shuriken/pistol

/obj/item/ammo_magazine/shuriken
	name = "shuriken catapult core"
	desc = "A long core of compressed crystal in a curved housing."
	icon_state = "ersatz"
	mag_type = MAGAZINE
	caliber = "shuriken"
	ammo_type = /obj/item/ammo_casing/shuriken
	max_ammo = 60

/obj/item/ammo_magazine/shuriken_pistol
	name = "shuriken pistol core"
	desc = "A short crystal core for an Aeldari sidearm."
	icon_state = "ersatz"
	mag_type = MAGAZINE
	caliber = "pistol shuriken"
	ammo_type = /obj/item/ammo_casing/shuriken/pistol
	max_ammo = 24

/obj/item/gun/projectile/automatic/shuriken
	name = "shuriken catapult"
	default_quality = QUALITY_AVERAGE
	desc = "An Aeldari rifle that shaves razor-thin discs from a solid crystal core."
	icon_state = "scatapult"
	item_state = "laer"
	wielded_item_state = "laer"
	w_class = ITEM_SIZE_LARGE
	slot_flags = SLOT_BACK
	caliber = "shuriken"
	ammo_type = /obj/item/ammo_casing/shuriken
	magazine_type = /obj/item/ammo_magazine/shuriken
	handle_casings = CLEAR_CASINGS
	allowed_magazines = /obj/item/ammo_magazine/shuriken
	fire_sound = 'sound/warhammer/gunshot/needler.ogg'
	fire_delay = 4
	burst_delay = 1
	one_hand_penalty = 2
	firemodes = list(
		list(mode_name = "single", burst = 1),
		list(mode_name = "four-round burst", burst = 4, burst_accuracy = list(0, -1, -2))
	)

/obj/item/gun/projectile/automatic/shuriken/finish_casing()
	var/obj/item/ammo_casing/wafer = chambered
	..()
	if(wafer)
		qdel(wafer)

/obj/item/gun/projectile/automatic/shuriken/on_update_icon()
	icon_state = magazine_icon_state("", "")
	update_held_icon()

/obj/item/gun/projectile/automatic/shuriken/pistol
	name = "shuriken pistol"
	default_quality = QUALITY_AVERAGE
	desc = "A slender Aeldari pistol with a short crystal core seated in the grip."
	icon_state = "shuriken_pistol"
	item_state = "pulse_pistol"
	wielded_item_state = null
	w_class = ITEM_SIZE_NORMAL
	slot_flags = SLOT_BELT|SLOT_HOLSTER
	caliber = "pistol shuriken"
	ammo_type = /obj/item/ammo_casing/shuriken/pistol
	magazine_type = /obj/item/ammo_magazine/shuriken_pistol
	allowed_magazines = /obj/item/ammo_magazine/shuriken_pistol
	one_hand_penalty = 0
	burst = 2
	fire_delay = 3.5
	firemodes = list()

/obj/item/gun/energy/lasgun/kantrael/veteran
	name = "veteran's Kantrael M36"
	default_quality = QUALITY_GOOD
	desc = "A Kantrael service lasgun with a refitted crystal assembly and a finned heat sink."
	accuracy = 0.5

/obj/item/gun/energy/lasgun/kantrael/masterwork
	name = "masterwork Kantrael M36"
	desc = "A finely fitted M36 with a polished focusing crystal and a graduated rear sight."
	quality = QUALITY_MASTERWORK
	one_hand_penalty = 1.75

/obj/item/gun/energy/lasgun/lucius/veteran
	name = "veteran's Lucius No. 98"
	default_quality = QUALITY_GOOD
	desc = "A Lucius lasgun with a lighter polymer frame and a replacement heat sink."
	accuracy = 0.5
	one_hand_penalty = 1.75

/obj/item/gun/energy/lasgun/catachan/veteran
	name = "veteran's Catachan Mk IV"
	default_quality = QUALITY_AVERAGE
	desc = "A short lascarbine with a reinforced heat sink and a cut-down stock."
	one_hand_penalty = 0.75

/obj/item/gun/energy/lasgun/laspistol/lord/artificer
	name = "artificer laspistol"
	default_quality = QUALITY_AVERAGE
	desc = "A gilt laspistol with a fluted barrel and a finely stippled grip."
	accuracy = 0.75
	self_recharge = FALSE

/obj/item/gun/energy/plasma/pistol/astartes
	name = "Astartes plasma pistol"
	default_quality = QUALITY_AVERAGE
	desc = "A heavy plasma pistol with a broad grip for a gauntleted hand. Firing while overheated risks an explosion."
	w_class = ITEM_SIZE_LARGE
	oversized_grip = TRUE
	one_hand_penalty = 2
	force = 18

/obj/item/gun/energy/plasma/cannon
	name = "plasma cannon"
	default_quality = QUALITY_AVERAGE
	desc = "A heavy plasma weapon with a long bank of magnetic coils. Firing while overheated risks an explosion."
	oversized_grip = TRUE
	fire_delay = 24
	one_hand_penalty = 6
	firemodes = list()
	charge_cost = 120
	projectile_type = /obj/item/projectile/bullet/heavyplasma/cannon

/obj/item/projectile/bullet/heavyplasma/cannon
	name = "heavy plasma bolt"
	damage = 110
	armor_penetration = 42

/obj/item/gun/energy/lasgun/laspistol/digital
	name = "digital laser"
	default_quality = QUALITY_AVERAGE
	desc = "A miniature laser emitter built into a heavy signet ring."
	w_class = ITEM_SIZE_TINY
	force = 0
	charge_cost = 100
	fire_delay = 8
	slot_flags = 0

/obj/item/gun/energy/lasgun/laspistol/striker
	name = "augmetic las-striker"
	default_quality = QUALITY_AVERAGE
	desc = "A compact las emitter with a wrist mounting plate."
	slot_flags = 0
	projectile_type = /obj/item/projectile/beam/lasgun
	charge_cost = 30
	fire_delay = 5

/obj/item/gun/energy/lasgun/laspistol/striker/heavy
	name = "heavy augmetic las-striker"
	default_quality = QUALITY_AVERAGE
	desc = "A wrist-mounted las emitter with a second capacitor bank."
	projectile_type = /obj/item/projectile/beam/lasgun/overcharge
	charge_cost = 50
	fire_delay = 8

/obj/item/gun/energy/lasercannon/augmetic
	requires_power_armour = TRUE
	name = "augmetic lascannon"
	default_quality = QUALITY_AVERAGE
	desc = "A heavy laser assembly with a reinforced shoulder mounting."
	slot_flags = 0
	fire_delay = 16
	charge_cost = 80

/obj/item/gun/energy/plasma/pistol/augmetic
	name = "augmetic plasma pistol"
	default_quality = QUALITY_AVERAGE
	desc = "An arm-mounted plasma pistol. Firing while overheated risks an explosion."
	slot_flags = 0

/obj/item/gun/energy/plasma/augmetic
	requires_power_armour = TRUE
	name = "augmetic plasma rifle"
	default_quality = QUALITY_AVERAGE
	desc = "A plasma rifle with a heavy shoulder bracket. Firing while overheated risks an explosion."
	slot_flags = 0

/obj/item/gun/energy/augmetic_toxin
	name = "Seolite toxin beamer"
	default_quality = QUALITY_AVERAGE
	desc = "A compact xenos projector with a recessed nozzle and a wrist bracket."
	icon_state = "xenoheavyr"
	item_state = "retro"
	wielded_item_state = null
	charge_meter = FALSE
	slot_flags = 0
	fire_delay = 12
	charge_cost = 50
	projectile_type = /obj/item/projectile/energy/neurotoxin

/obj/item/gun/energy/thallax
	name = "Thallax lightning gun"
	default_quality = QUALITY_AVERAGE
	desc = "A heavy induction gun with an insulated grip and a bayonet below the coils."
	icon_state = "teslar"
	item_state = "laer"
	wielded_item_state = "laer"
	w_class = ITEM_SIZE_HUGE
	slot_flags = SLOT_BACK
	oversized_grip = TRUE
	one_hand_penalty = 5
	force = 32
	sharp = TRUE
	edge = TRUE
	fire_delay = 13
	charge_cost = 80
	projectile_type = /obj/item/projectile/beam/stun/lightning/strong

/obj/item/gun/flamer/astartes/mounted
	requires_power_armour = TRUE
	name = "mounted heavy flamer"
	default_quality = QUALITY_AVERAGE
	desc = "A twin-feed flamer with a mounting collar in place of the stock."

/obj/item/gun/projectile/automatic/boltrifle/belt/mounted
	requires_power_armour = TRUE
	name = "mounted heavy bolter"
	default_quality = QUALITY_AVERAGE
	desc = "A belt-fed heavy bolter with a braced mounting plate beneath the receiver."
	slot_flags = 0

/obj/item/gun/energy/gaussflayer
	name = "gauss flayer"
	default_quality = QUALITY_AVERAGE
	desc = "A long Necron weapon with a green conductor running from the breech to the muzzle."
	icon_state = "gaussflayer"
	item_state = "gaussflayer"
	wielded_item_state = "gaussflayer"
	slot_flags = SLOT_BACK
	w_class = ITEM_SIZE_LARGE
	fire_sound = 'sound/warhammer/ds/pulse_shot.ogg'
	fire_delay = 5
	self_recharge = TRUE
	recharge_time = 12
	charge_cost = 40
	one_hand_penalty = 3
	projectile_type = /obj/item/projectile/beam/gauss

/obj/item/gun/energy/gaussflayer/attack_hand(mob/user)
	if(user.get_inactive_hand() == src)
		return TRUE
	return ..()

/obj/item/gun/energy/gaussflayer/blaster
	name = "gauss blaster"
	default_quality = QUALITY_AVERAGE
	desc = "A heavy Necron rifle with twin conductors and a thick, forked muzzle."
	icon_state = "gaussblaster"
	item_state = "gaussblaster"
	wielded_item_state = "gaussblaster"
	w_class = ITEM_SIZE_HUGE
	fire_delay = 15
	recharge_time = 20
	charge_cost = 80
	projectile_type = /obj/item/projectile/beam/gauss/blaster

/obj/item/gun/energy/gaussflayer/disintegrator
	name = "synaptic disintegrator"
	default_quality = QUALITY_AVERAGE
	desc = "A long-barrelled Necron marksman's rifle. A single green lens sits above the receiver."
	icon_state = "synapticdis"
	item_state = "synapticdis"
	wielded_item_state = "synapticdis"
	w_class = ITEM_SIZE_HUGE
	fire_delay = 50
	recharge_time = 40
	charge_cost = 200
	scope_zoom = 2
	scoped_accuracy = 3
	accuracy = -1
	projectile_type = /obj/item/projectile/beam/gauss/disintegrator

/obj/item/projectile/beam/gauss
	name = "gauss beam"
	damage = 39
	armor_penetration = 34
	color = "#86FF83"

/obj/item/projectile/beam/gauss/blaster
	damage = 63
	armor_penetration = 44

/obj/item/projectile/beam/gauss/disintegrator
	name = "synaptic beam"
	damage = 85
	armor_penetration = 54

/obj/item/gun/energy/warp_lens
	name = "warp lens"
	default_quality = QUALITY_AVERAGE
	desc = "A polished lens held in a metal frame. A violet spark flickers deep inside the glass."
	icon_state = "warplens"
	item_state = "focus"
	item_icons = list(slot_l_hand_str = 'icons/mob/onmob/items/lefthand.dmi', slot_r_hand_str = 'icons/mob/onmob/items/righthand.dmi')
	wielded_item_state = null
	fire_sound = 'sound/weapons/emitter.ogg'
	w_class = ITEM_SIZE_SMALL
	slot_flags = SLOT_BELT
	fire_delay = 10
	charge_cost = 50
	projectile_type = /obj/item/projectile/beam/warp_lens

/obj/item/projectile/beam/warp_lens
	name = "warp bolt"
	damage = 32
	armor_penetration = 25
	color = "#CC73FF"
	spell_projectile = TRUE

/obj/item/gun/energy/fleshborer
	name = "fleshborer"
	default_quality = QUALITY_AVERAGE
	desc = "A living weapon with a brood of winged beetles writhing in its belly."
	icon_state = "xenoheavyr"
	item_state = "pulserifle"
	wielded_item_state = "pulserifle-wielded"
	w_class = ITEM_SIZE_LARGE
	slot_flags = 0
	charge_meter = FALSE
	self_recharge = TRUE
	recharge_time = 12
	charge_cost = 25
	fire_delay = 4
	projectile_type = /obj/item/projectile/bullet/fleshborer

/obj/item/gun/energy/fleshborer/attack_hand(mob/user)
	if(user.get_inactive_hand() == src)
		return TRUE
	return ..()

/obj/item/gun/energy/fleshborer/spike
	name = "spike rifle"
	default_quality = QUALITY_AVERAGE
	desc = "A ridged Tyranid weapon with a row of chitinous spines along its back."
	fire_delay = 6
	charge_cost = 40
	accuracy = 1
	projectile_type = /obj/item/projectile/bullet/fleshborer/spike

/obj/item/gun/energy/fleshborer/venom
	name = "venom cannon"
	default_quality = QUALITY_AVERAGE
	desc = "An immense Tyranid weapon with a swollen venom sac beneath the barrel."
	w_class = ITEM_SIZE_HUGE
	oversized_grip = TRUE
	one_hand_penalty = 5
	fire_delay = 14
	charge_cost = 100
	recharge_time = 22
	projectile_type = /obj/item/projectile/bullet/fleshborer/venom

/obj/item/projectile/bullet/fleshborer
	name = "borer beetle"
	damage = 26
	armor_penetration = 15

/obj/item/projectile/bullet/fleshborer/spike
	name = "chitin spike"
	damage = 33
	armor_penetration = 25

/obj/item/projectile/bullet/fleshborer/venom
	name = "venom shard"
	damage = 56
	armor_penetration = 35
	chemical_dc = 11
	agony = 20

/obj/item/gun/projectile/automatic/autogun/rotary
	name = "rotary stubber"
	desc = "A cluster of short rotating barrels set into a mechanical forearm. It takes standard autogun magazines."
	default_quality = QUALITY_AVERAGE
	slot_flags = 0
	one_hand_penalty = 0
	burst = 6
	burst_delay = 1
	fire_delay = 9
	burst_accuracy = list(0, -1, -1, -2, -2, -3)
	firemodes = null

/obj/item/gun/energy/lasercannon/forearm
	name = "forearm lascannon"
	desc = "A short lascannon with a capacitor bank built into the forearm."
	slot_flags = 0
	w_class = ITEM_SIZE_LARGE
	one_hand_penalty = 0
	accuracy = 0
	charge_cost = 80
	max_shots = 3
	fire_delay = 24
