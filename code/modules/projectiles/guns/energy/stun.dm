/obj/item/gun/energy/taser
	name = "electrolaser"
	default_quality = QUALITY_AVERAGE
	desc = "A compact Mark 30 electrolaser with high and low stun settings and a small charge reserve."
	icon = 'icons/obj/guns/taser.dmi'
	icon_state = "taser"
	item_state = null	//so the human update icon uses the icon_state instead.
	max_shots = 5
	projectile_type = /obj/item/projectile/beam/stun
	combustion = 0

	firemodes = list(
		list(mode_name="stun", projectile_type=/obj/item/projectile/beam/stun),
		list(mode_name="shock", projectile_type=/obj/item/projectile/beam/stun/shock),
		)

/obj/item/gun/energy/taser/disposable
	name = "disposable electrolaser"
	default_quality = QUALITY_AVERAGE
	desc = "A disposable Mark 30 electrolaser issued as a reserve weapon. The selector offers high and low stun settings."
	max_shots = 10
	disposable = TRUE

/obj/item/gun/energy/taser/carbine
	name = "electrolaser carbine"
	default_quality = QUALITY_AVERAGE
	desc = "A Mark 44 electrolaser carbine with an enlarged charge reserve and two stun settings."
	icon = 'icons/obj/guns/taser_carbine.dmi'
	icon_state = "tasercarbine"
	w_class = ITEM_SIZE_LARGE
	slot_flags = SLOT_BELT|SLOT_BACK
	one_hand_penalty = 2
	origin_tech = list(TECH_COMBAT = 3, TECH_MATERIAL = 3, TECH_POWER = 3)
	force = 8
	max_shots = 12
	accuracy = 1
	projectile_type = /obj/item/projectile/beam/stun/heavy
	wielded_item_state = "tasercarbine-wielded"

	firemodes = list(
		list(mode_name="stun", projectile_type=/obj/item/projectile/beam/stun/heavy),
		list(mode_name="shock", projectile_type=/obj/item/projectile/beam/stun/shock/heavy),
		)

/obj/item/gun/energy/taser/mounted
	name = "mounted electrolaser"
	default_quality = QUALITY_AVERAGE
	self_recharge = 1
	use_external_power = 1
	has_safety = FALSE

/obj/item/gun/energy/taser/mounted/cyborg
	name = "electrolaser"
	default_quality = QUALITY_AVERAGE
	max_shots = 6
	recharge_time = 10 //Time it takes for shots to recharge (in ticks)


/obj/item/gun/energy/stunrevolver
	name = "stun revolver"
	default_quality = QUALITY_AVERAGE
	desc = "A six-chambered stun revolver of the pattern carried by retainers of the Navigator Houses."
	icon = 'icons/obj/guns/stunrevolver.dmi'
	icon_state = "stunrevolver"
	item_state = "stunrevolver"
	origin_tech = list(TECH_COMBAT = 3, TECH_MATERIAL = 3, TECH_POWER = 2)
	projectile_type = /obj/item/projectile/energy/electrode
	max_shots = 6
	combustion = 0

/obj/item/gun/energy/stunrevolver/rifle
	name = "stun rifle"
	default_quality = QUALITY_AVERAGE
	desc = "An A&M X10 Thor. A vastly oversized variant of the A&M X6 Zeus. Fires overcharged electrodes to obliterate pain receptors without harming them too much."
	icon = 'icons/obj/guns/stunrifle.dmi'
	icon_state = "stunrifle"
	item_state = "stunrifle"
	w_class = ITEM_SIZE_HUGE
	slot_flags = SLOT_BACK
	one_hand_penalty = 3
	origin_tech = list(TECH_COMBAT = 3, TECH_MATERIAL = 3, TECH_POWER = 3)
	force = 10
	max_shots = 10
	accuracy = 1
	projectile_type = /obj/item/projectile/energy/electrode/stunshot
	wielded_item_state = "stunrifle-wielded"

/obj/item/gun/energy/crossbow
	name = "mini energy crossbow"
	default_quality = QUALITY_AVERAGE
	desc = "A weapon favored by many mercenary stealth specialists."
	icon = 'icons/obj/guns/energy_crossbow.dmi'
	icon_state = "crossbow"
	w_class = ITEM_SIZE_NORMAL
	item_state = "crossbow"
	origin_tech = list(TECH_COMBAT = 2, TECH_MAGNET = 2, TECH_ESOTERIC = 4)
	matter = list(MATERIAL_STEEL = 2000)
	slot_flags = SLOT_BELT
	silenced = TRUE
	fire_sound = 'sound/weapons/Genhit.ogg'
	projectile_type = /obj/item/projectile/energy/bolt
	max_shots = 8
	self_recharge = 1
	charge_meter = 0
	combustion = 0

/obj/item/gun/energy/crossbow/ninja
	name = "energy dart thrower"
	default_quality = QUALITY_AVERAGE
	projectile_type = /obj/item/projectile/energy/dart
	max_shots = 5

/obj/item/gun/energy/crossbow/ninja/mounted
	use_external_power = 1
	has_safety = FALSE

/obj/item/gun/energy/crossbow/largecrossbow
	name = "energy crossbow"
	default_quality = QUALITY_AVERAGE
	desc = "A weapon favored by mercenary infiltration teams."
	w_class = ITEM_SIZE_LARGE
	force = 10
	one_hand_penalty = 1
	matter = list(MATERIAL_STEEL = 200000)
	projectile_type = /obj/item/projectile/energy/bolt/large

/obj/item/gun/energy/plasmastun
	name = "plasma pulse projector"
	default_quality = QUALITY_AVERAGE
	desc = "The Sancor Militarum Industries MA21 Selkie is a weapon that uses a laser pulse to ionise the local atmosphere, creating a disorienting pulse of plasma and deafening shockwave as the wave expands."
	icon = 'icons/obj/guns/plasma_stun.dmi'
	icon_state = "plasma_stun"
	item_state = "plasma_stun"
	origin_tech = list(TECH_COMBAT = 2, TECH_MATERIAL = 2, TECH_POWER = 3)
	fire_delay = 12
	max_shots = 4
	projectile_type = /obj/item/projectile/energy/plasmastun
	combustion = 0

/obj/item/gun/energy/confuseray
	name = "disorientator"
	default_quality = QUALITY_AVERAGE
	desc = "A Mark IV projector with a short reach and a small charge reserve. Its discharge disorients the target."
	icon = 'icons/obj/guns/confuseray.dmi'
	icon_state = "confuseray"
	safety_icon = "safety"
	origin_tech = list(TECH_COMBAT = 2, TECH_MATERIAL = 2, TECH_POWER = 2)
	w_class = ITEM_SIZE_SMALL
	charge_cost = 100
	projectile_type = /obj/item/projectile/beam/confuseray
	combustion = 0
