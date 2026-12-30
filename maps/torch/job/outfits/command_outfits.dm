/singleton/hierarchy/outfit/job/torch/crew/command
	name = OUTFIT_JOB_NAME("Torch Command Outfit")
	hierarchy_type = /singleton/hierarchy/outfit/job/torch/crew/command
	l_ear = /obj/item/device/radio/headset/headset_com
	l_pocket = /obj/item/device/flashlight/lantern

/singleton/hierarchy/outfit/job/torch/crew/command/roguetrader
	flags = OUTFIT_USES_ACCOUNT | OUTFIT_USES_EMAIL
	name = OUTFIT_JOB_NAME("Rogue Trader")
	suit = /obj/item/clothing/suit/armor/grim/noble/rtcloak
	glasses = /obj/item/clothing/glasses/night/aviators
	uniform = /obj/item/clothing/under/rt
	mask = /obj/item/clothing/mask/gas/half/cadianrespirator/rt
	gloves = /obj/item/clothing/gloves/thick/swat/combat/warfare/rt
	l_ear = /obj/item/device/radio/headset/headset_com
	shoes = /obj/item/clothing/shoes/jackboots/noble/rt
	head = /obj/item/clothing/head/helmet/pilgrimcap/roguetrader
	id_types = list(/obj/item/card/id/torch/gold)
	pda_type = /obj/item/modular_computer/pda/captain
	back = /obj/item/storage/backpack/satchel/warfare/heavy
	backpack_contents = list(/obj/item/pen/fancy/quill = 1, /obj/item/material/twohanded/ravenor/knife/trench = 1, /obj/item/gun/energy/lasgun/laspistol/lord = 1, /obj/item/implant/translator = 1)

/singleton/hierarchy/outfit/job/torch/crew/command/seneschal
	flags = OUTFIT_USES_ACCOUNT | OUTFIT_USES_EMAIL
	name = OUTFIT_JOB_NAME("Seneschal")
	suit = /obj/item/clothing/suit/armor/grim/noble/seneschal
	glasses = /obj/item/clothing/glasses/night/aviators
	uniform = /obj/item/clothing/under/rank/victorian/grey
	gloves = /obj/item/clothing/gloves/thick/swat/combat/warfare
	l_ear = /obj/item/device/radio/headset/headset_com
	head = /obj/item/clothing/head/helmet/pilgrimcap/roguetrader/seneschal
	shoes = /obj/item/clothing/shoes/jackboots/noble
	id_types = list(/obj/item/card/id/torch/silver/seneschal)
	pda_type = /obj/item/modular_computer/pda/heads/hop
	back = /obj/item/storage/backpack/satchel/warfare/heavy
	backpack_contents = list(/obj/item/pen/fancy/quill = 1, /obj/item/gun/projectile/pistol/bolt_pistol/drusian = 1, /obj/item/ammo_magazine/bolt_pistol_magazine/ms = 1)

/singleton/hierarchy/outfit/job/torch/crew/command/bridgeofficer
	name = OUTFIT_JOB_NAME("Void Officer")
	suit = /obj/item/clothing/suit/armor/grim/noble/officer
	glasses = /obj/item/clothing/glasses/eyepatch/hud/medical
	uniform = /obj/item/clothing/under/voidofficer
	gloves = /obj/item/clothing/gloves/thick/duty
	l_ear = /obj/item/device/radio/headset/headset_com
	head = /obj/item/clothing/head/helmet/pilgrimcap/officer
	shoes = /obj/item/clothing/shoes/jackboots/noble
	id_types = list(/obj/item/card/id/torch/silver/bridge)
	pda_type = /obj/item/modular_computer/pda/heads
	back = /obj/item/storage/backpack/satchel/warfare/heavy
	backpack_contents = list(/obj/item/pen/fancy/quill = 1, /obj/item/material/twohanded/ravenor/knife/trench = 1, /obj/item/gun/energy/lasgun/laspistol/militarum = 1, /obj/item/cell/device/high/mechanicus = 1)

/singleton/hierarchy/outfit/job/torch/crew/krootmerc
	flags = OUTFIT_USES_ACCOUNT | OUTFIT_USES_EMAIL
	name = OUTFIT_JOB_NAME("Kroot Tracker")
	suit = /obj/item/clothing/suit/armor/grim/kroot
	uniform = /obj/item/clothing/under/rank/kroot
	l_ear = /obj/item/device/radio/headset/headset_com
	l_hand = /obj/item/gun/projectile/heavysniper/boltaction/imperial/kroot
	r_hand = /obj/item/material/twohanded/ravenor/axe/spear/adamantine
	head = null
	shoes = null
	id_types = list(/obj/item/card/id/torch/silver/kroot)
	pda_type = /obj/item/modular_computer/pda/heads
	back = /obj/item/storage/backpack/satchel/warfare/kroot
	l_pocket = /obj/item/device/flashlight/lantern
	backpack_contents = list(/obj/item/pen/fancy/quill = 1, /obj/item/material/twohanded/ravenor/knife/trench = 1, /obj/item/gun/projectile/pistol/slug/old = 1, /obj/item/ammo_magazine/kroot = 4)

/singleton/hierarchy/outfit/job/torch/crew/ogryn
	name = OUTFIT_JOB_NAME("Ogryn Bodyguard")
	flags = OUTFIT_FLAGS_JOB_DEFAULT & ~OUTFIT_HAS_BACKPACK
	uniform = /obj/item/clothing/under/ogryn/jumpsuit
	suit = /obj/item/clothing/suit/armor/ogryn/bouncer
	head = /obj/item/clothing/head/ogryn
	shoes = /obj/item/clothing/shoes/jackboots/ogryn
	gloves = null
	l_ear = /obj/item/device/radio/headset/headset_com
	id_types = list(/obj/item/card/id/torch/silver/kroot)
	pda_type = /obj/item/modular_computer/pda/heads
	back = /obj/item/storage/backpack/satchel/warfare/ogryn
	l_pocket = /obj/item/device/flashlight/lantern
	belt = /obj/item/material/twohanded/ravenor/ogryn_club
	r_hand = /obj/item/gun/projectile/ripper
	backpack_contents = list(/obj/item/ammo_magazine/ripper = 1, /obj/item/ammo_magazine/ripper/slug = 1)

/singleton/hierarchy/outfit/job/torch/crew/command/biologis
	flags = OUTFIT_USES_ACCOUNT | OUTFIT_USES_EMAIL
	name = OUTFIT_JOB_NAME("Magos Biologis")
	head = /obj/item/clothing/head/hardhat/techpriest/biologis
	mask = /obj/item/clothing/mask/gas/techpriest/magos
	glasses = /obj/item/clothing/glasses/science/magos
	belt = /obj/item/storage/belt/medical
	suit = /obj/item/clothing/suit/armor/grim/mechanicus/biologis
	shoes = /obj/item/clothing/shoes/techpriest
	uniform = /obj/item/clothing/under/rank/engineer
	r_pocket = null
	l_ear = /obj/item/device/radio/headset/heads/cmo
	l_hand = null
	gloves = null
	id_types = list(/obj/item/card/id/torch/silver/medical)
	pda_type = /obj/item/modular_computer/pda/heads/cmo
	back = /obj/item/storage/backpack/satchel/warfare/techpriest
	backpack_contents = list(/obj/item/pen/fancy/quill = 1, /obj/item/material/twohanded/ravenor/knife = 1, /obj/item/implant/translator = 1)

/singleton/hierarchy/outfit/job/torch/crew/command/chief_engineer
	flags = OUTFIT_USES_ACCOUNT | OUTFIT_USES_EMAIL
	name = OUTFIT_JOB_NAME("Magos Explorator")
	head = /obj/item/clothing/head/hardhat/techpriest/magos
	mask = /obj/item/clothing/mask/gas/techpriest/magos
	glasses = /obj/item/clothing/glasses/science/magos
	belt = /obj/item/storage/belt/utility/full
	suit = /obj/item/clothing/suit/armor/grim/mechanicus/magos
	shoes = /obj/item/clothing/shoes/techpriest
	uniform = /obj/item/clothing/under/rank/chief_engineer
	r_pocket = null
	l_ear = /obj/item/device/radio/headset/heads/ce
	l_hand = null
	gloves = null
	id_types = list(/obj/item/card/id/torch/silver/engineering)
	pda_type = /obj/item/modular_computer/pda/heads/ce
	back = /obj/item/storage/backpack/satchel/warfare/techpriest
	backpack_contents = list(/obj/item/pen/fancy/quill = 1, /obj/item/material/twohanded/ravenor/knife = 1)

/singleton/hierarchy/outfit/job/torch/crew/command/cadian_captain
	name = OUTFIT_JOB_NAME("Cadian Captain")
	flags = OUTFIT_USES_ACCOUNT | OUTFIT_USES_EMAIL
	head = /obj/item/clothing/head/helmet/flak/carapace
	mask = /obj/item/clothing/mask/gas/half/cadianrespirator
	glasses = /obj/item/clothing/glasses/cadiangoggles/elite
	belt = /obj/item/storage/belt/holster/security
	suit = /obj/item/clothing/suit/armor/grim/cadian/officer
	shoes = /obj/item/clothing/shoes/jackboots/cadian
	uniform = /obj/item/clothing/under/cadian_uniform
	r_pocket = null
	l_ear = /obj/item/device/radio/headset/heads/cos
	l_hand = /obj/item/gun/energy/plasma/pistol
	r_hand = /obj/item/material/twohanded/ravenor/chainsword
	gloves = /obj/item/clothing/gloves/thick/swat/cadian
	id_types = list(/obj/item/card/id/torch/silver/security)
	pda_type = /obj/item/modular_computer/pda/heads/hos
	back = /obj/item/storage/backpack/satchel/warfare
	backpack_contents = list(/obj/item/pen/fancy/quill = 1, /obj/item/material/twohanded/ravenor/knife/trench = 1, /obj/item/cell/device/high/mechanicus = 2, /obj/item/grenade/flashbang/triplex = 1, /obj/item/device/flashlight/flare = 1)

/singleton/hierarchy/outfit/job/torch/crew/command/valhallan_captain
	name = OUTFIT_JOB_NAME("Valhallan Captain")
	flags = OUTFIT_USES_ACCOUNT | OUTFIT_USES_EMAIL
	head = /obj/item/clothing/head/helmet/guardcap/valushanka
	mask = /obj/item/clothing/mask/gas/explorer
	glasses = /obj/item/clothing/glasses/cadiangoggles/elite
	belt = /obj/item/storage/belt/holster/security
	suit = /obj/item/clothing/suit/armor/grim/valhallan/officer
	shoes = /obj/item/clothing/shoes/jackboots/cadian
	uniform = /obj/item/clothing/under/rank/valhallan_uniform
	r_pocket = null
	l_ear = /obj/item/device/radio/headset/heads/cos
	l_hand = /obj/item/gun/projectile/automatic/boltrifle/lockebolter/drusian
	r_hand = /obj/item/gun/projectile/revolver/imperial/heavy/mateba
	gloves = /obj/item/clothing/gloves/thick/swat/cadian
	id_types = list(/obj/item/card/id/torch/silver/security)
	pda_type = /obj/item/modular_computer/pda/heads/hos
	back = /obj/item/storage/backpack/satchel/warfare/heavy
	backpack_contents = list(/obj/item/pen/fancy/quill = 1, /obj/item/material/twohanded/ravenor/knife/trench = 1, /obj/item/ammo_magazine/bolt_rifle_magazine = 2, /obj/item/ammo_magazine/speedloader/revolver = 2, /obj/item/device/flashlight/flare = 1)

/singleton/hierarchy/outfit/job/torch/crew/command/krieg_captain
	name = OUTFIT_JOB_NAME("Krieg Captain")
	flags = OUTFIT_USES_ACCOUNT | OUTFIT_USES_EMAIL
	head = /obj/item/clothing/head/helmet/flak/krieg/officer
	mask = /obj/item/clothing/mask/gas/krieg
	glasses = /obj/item/clothing/glasses/night
	belt = /obj/item/storage/belt/holster/security
	suit = /obj/item/clothing/suit/armor/grim/krieger/officer
	shoes = /obj/item/clothing/shoes/jackboots/cadian
	uniform = /obj/item/clothing/under/rank/krieg_uniform
	r_pocket = null
	l_ear = /obj/item/device/radio/headset/heads/cos
	l_hand = /obj/item/gun/energy/lasgun/hotshot/krieg
	r_hand = /obj/item/gun/energy/lasgun/laspistol/lucius
	gloves = /obj/item/clothing/gloves/thick/swat/cadian
	id_types = list(/obj/item/card/id/torch/silver/security)
	pda_type = /obj/item/modular_computer/pda/heads/hos
	back = /obj/item/storage/backpack/satchel/krieger
	backpack_contents = list(/obj/item/shovel/krieg = 1, /obj/item/material/twohanded/ravenor/knife/trench = 1, /obj/item/cell/device/high/laspack/hotshot = 3)


/singleton/hierarchy/outfit/job/torch/crew/command/catachan_sergeant
	name = OUTFIT_JOB_NAME("Catachan Sergeant")
	flags = OUTFIT_USES_ACCOUNT | OUTFIT_USES_EMAIL
	head = /obj/item/clothing/head/helmet/guardcap/catachan
	mask = /obj/item/clothing/mask/gas/explorer
	glasses = /obj/item/clothing/glasses/night/aviators/catachan // They can see mobs through walls...
	belt = /obj/item/material/twohanded/ravenor/knife/catachan
	suit = /obj/item/clothing/suit/armor/grim/catachan/sergeant
	shoes = /obj/item/clothing/shoes/jackboots/cadian
	uniform = /obj/item/clothing/under/rank/catachan
	r_pocket = null
	l_ear = /obj/item/device/radio/headset/heads/cos
	l_hand = /obj/item/gun/projectile/pistol/bolt_pistol/drusian
	r_hand = /obj/item/gun/energy/lasgun/catachan
	gloves = /obj/item/clothing/gloves/thick/swat/cadian
	id_types = list(/obj/item/card/id/torch/silver/security)
	pda_type = /obj/item/modular_computer/pda/heads/hos
	back = /obj/item/storage/backpack/satchel/warfare
	backpack_contents = list(/obj/item/clothing/accessory/armor_plate/bodyglovecatachan = 1, /obj/item/pen/fancy/quill = 1, /obj/item/ammo_magazine/bolt_pistol_magazine/ms = 2, /obj/item/cell/device/high/laspack/hotshot = 2, /obj/item/device/flashlight/flare = 2)


/singleton/hierarchy/outfit/job/torch/crew/command/maccabian_captain
	name = OUTFIT_JOB_NAME("Maccabian Sergeant")
	flags = OUTFIT_USES_ACCOUNT | OUTFIT_USES_EMAIL
	head = /obj/item/clothing/head/helmet/flak/maccabian/sergeant
	mask = /obj/item/clothing/mask/gas/maccabian/sergeant
	glasses = /obj/item/clothing/glasses/scion // Can see mobs through walls.
	belt = /obj/item/material/twohanded/ravenor/sword/cutro/adamantine
	suit = /obj/item/clothing/suit/armor/grim/maccabian/sergeant
	shoes = /obj/item/clothing/shoes/jackboots/maccabian
	uniform = /obj/item/clothing/under/rank/maccabian/sergeant
	r_pocket = null
	l_ear = /obj/item/device/radio/headset/heads/cos
	l_hand = /obj/item/gun/projectile/pistol/slug/shotgun // shotgun pistol
	r_hand = /obj/item/gun/projectile/automatic/slugrifle
	gloves = /obj/item/clothing/gloves/thick/swat/cadian
	id_types = list(/obj/item/card/id/torch/silver/security)
	pda_type = /obj/item/modular_computer/pda/heads/hos
	back = /obj/item/storage/backpack/satchel/maccabian
	backpack_contents = list(/obj/item/pen/fancy/quill = 1, /obj/item/material/twohanded/ravenor/knife/glaive = 1, /obj/item/ammo_magazine/shotgunmag/flechette = 1, /obj/item/ammo_magazine/heavy/ap = 3)

// DONT USE
/singleton/hierarchy/outfit/job/torch/crew/command/chief_engineer/fleet
	name = OUTFIT_JOB_NAME("Chief Engineer - Fleet")
	uniform = /obj/item/clothing/under/solgov/utility/fleet/engineering
	shoes = /obj/item/clothing/shoes/dutyboots

/singleton/hierarchy/outfit/job/torch/crew/command/seneschal/fleet
	name = OUTFIT_JOB_NAME("Executive Officer - Fleet")
	uniform = /obj/item/clothing/under/solgov/utility/fleet/command
	shoes = /obj/item/clothing/shoes/dutyboots

/singleton/hierarchy/outfit/job/torch/crew/command/biologis/fleet
	name = OUTFIT_JOB_NAME("Chief Medical Officer - Fleet")
	uniform = /obj/item/clothing/under/solgov/utility/fleet/medical
	shoes = /obj/item/clothing/shoes/dutyboots

/singleton/hierarchy/outfit/job/torch/crew/command/cadian_captain/fleet
	name = OUTFIT_JOB_NAME("Chief of Security - Fleet")
	uniform = /obj/item/clothing/under/solgov/utility/fleet/security
	shoes = /obj/item/clothing/shoes/dutyboots


/singleton/hierarchy/outfit/job/torch/crew/command/bridgeofficer/fleet
	name = OUTFIT_JOB_NAME(" - Fleet")
	uniform = /obj/item/clothing/under/solgov/utility/fleet/command
	shoes = /obj/item/clothing/shoes/dutyboots

/singleton/hierarchy/outfit/job/torch/passenger/workplace_liaison
	name = OUTFIT_JOB_NAME("Workplace Liaison")
	l_ear = /obj/item/device/radio/headset/heads/torchntcommand
	uniform = /obj/item/clothing/under/suit_jacket/corp
	shoes = /obj/item/clothing/shoes/laceup
	id_types = list(/obj/item/card/id/torch/passenger/corporate/liaison)
	pda_type = /obj/item/modular_computer/pda/heads/paperpusher
	backpack_contents = list(/obj/item/clothing/accessory/badge/nanotrasen = 1)



/singleton/hierarchy/outfit/job/torch/crew/command/sea/fleet
	name = OUTFIT_JOB_NAME("Senior Enlisted Advisor - Fleet")
	uniform = /obj/item/clothing/under/solgov/utility/fleet/command
	shoes = /obj/item/clothing/shoes/dutyboots
	l_ear = /obj/item/device/radio/headset/sea
	id_types = list(/obj/item/card/id/torch/crew/sea)
	pda_type = /obj/item/modular_computer/pda/heads

/singleton/hierarchy/outfit/job/torch/crew/command/roguetrader/suzerain
	name = OUTFIT_JOB_NAME("Suzerain")
	uniform = /obj/item/clothing/under/household
	suit = /obj/item/clothing/suit/armor/grim/noble/rtcloak/suzerain
	head = null
	gloves = /obj/item/clothing/gloves/retainer
	shoes = /obj/item/clothing/shoes/retainer
	mask = null
	glasses = null
	belt = /obj/item/melee/energy/powersword/heirloom
	backpack_contents = list(/obj/item/pen/fancy/quill = 1, /obj/item/material/knife/household = 1,
		/obj/item/gun/projectile/revolver/imperial/holdout = 1, /obj/item/implant/translator = 1,
		/obj/item/clothing/mask/gas/half/cadianrespirator/rt = 1, /obj/item/clothing/glasses/night/aviators = 1)

/singleton/hierarchy/outfit/job/torch/crew/command/knight
	flags = OUTFIT_USES_ACCOUNT | OUTFIT_USES_EMAIL
	name = OUTFIT_JOB_NAME("Household Knight")
	uniform = /obj/item/clothing/under/household
	suit = /obj/item/clothing/suit/armor/knight
	head = /obj/item/clothing/head/helmet/knight
	gloves = /obj/item/clothing/gloves/knight
	shoes = /obj/item/clothing/shoes/knight
	back = /obj/item/material/twohanded/ravenor/sword/broadsword/adamantine/household
	belt = /obj/item/material/sword/household
	l_pocket = /obj/item/material/knife/household
	id_types = list(/obj/item/card/id/torch/silver/household)
	pda_type = /obj/item/modular_computer/pda/heads

/singleton/hierarchy/outfit/job/torch/crew/command/knight/retainer
	name = OUTFIT_JOB_NAME("Household Retainer")
	suit = /obj/item/clothing/suit/armor/grim/retainer
	head = /obj/item/clothing/head/helmet/retainer
	gloves = /obj/item/clothing/gloves/retainer
	shoes = /obj/item/clothing/shoes/retainer
	id_types = list(/obj/item/card/id/torch/silver/household/retainer)
