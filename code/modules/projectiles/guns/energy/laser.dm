/obj/item/gun/energy/laser
	name = "laser carbine"
	quality_profile = QUALITY_MELEE | QUALITY_ACCURACY | QUALITY_DAMAGE
	default_quality = QUALITY_AVERAGE
	desc = "A Vostroyan G40E laser carbine. The short barrel and close-set sights suit the cramped passageways of a voidship."
	icon = 'icons/obj/guns/laser_carbine.dmi'
	icon_state = "laser"
	item_state = "laser"
	slot_flags = SLOT_BELT|SLOT_HOLSTER|SLOT_BACK
	w_class = ITEM_SIZE_HUGE
	safety_state = 1 // Lasguns are on safe by default.
	force = 10
	fire_delay = 4
	one_hand_penalty = 2
	bulk = GUN_BULK_RIFLE
	origin_tech = list(TECH_COMBAT = 3, TECH_MAGNET = 2)
	matter = list(MATERIAL_STEEL = 2000)
	projectile_type = /obj/item/projectile/beam/midlaser
	wielded_item_state = "laser-wielded"

/obj/item/gun/energy/laser/mounted
	self_recharge = 1
	use_external_power = 1
	one_hand_penalty = 0 //just in case
	has_safety = FALSE

/obj/item/gun/energy/laser/practice
	name = "practice laser carbine"
	default_quality = QUALITY_AVERAGE
	desc = "A G40E with a low-output emitter fitted for range practice."
	icon_state = "laserp"
	projectile_type = /obj/item/projectile/beam/practice
	charge_cost = 10 //How much energy is needed to fire.

/obj/item/gun/energy/laser/practice/proc/hacked()
	return projectile_type != /obj/item/projectile/beam/practice

/obj/item/gun/energy/laser/practice/emag_act(remaining_charges, mob/user, emag_source)
	if(hacked())
		return NO_EMAG_ACT
	to_chat(user, SPAN_WARNING("You disable the safeties on [src] and crank the output to the lethal levels."))
	desc += " Its safeties are disabled and output is set to dangerous levels."
	projectile_type = /obj/item/projectile/beam/midlaser
	charge_cost = 20
	max_shots = rand(3,6) //will melt down after those
	return 1

/obj/item/gun/energy/laser/practice/handle_post_fire(mob/user, atom/target, pointblank=0, reflex=0)
	..()
	if(hacked())
		max_shots--
		if(!max_shots) //uh hoh gig is up
			to_chat(user, SPAN_DANGER("\The [src] sizzles in your hands, acrid smoke rising from the firing end!"))
			desc += " The optical pathway is melted and useless."
			projectile_type = null

/obj/item/gun/energy/retro
	name = "retro laser"
	default_quality = QUALITY_AVERAGE
	icon = 'icons/obj/guns/retro_laser.dmi'
	icon_state = "retro"
	item_state = "retro"
	desc = "An early pattern of laser gun still in favour with raiders. The workings come apart with a handful of ordinary tools."
	slot_flags = SLOT_BELT|SLOT_HOLSTER|SLOT_HOLSTER
	w_class = ITEM_SIZE_LARGE
	projectile_type = /obj/item/projectile/beam
	fire_delay = 4 //old technology, and a pistol

/obj/item/gun/energy/captain
	name = "antique laser gun"
	default_quality = QUALITY_AVERAGE
	icon = 'icons/obj/guns/caplaser.dmi'
	icon_state = "caplaser"
	item_state = "caplaser"
	desc = "A hand-fitted laser pistol from a defunct Terran workshop. The maker's mark is almost worn away."
	force = 5
	slot_flags = SLOT_BELT|SLOT_HOLSTER //too unusually shaped to fit in a holster
	w_class = ITEM_SIZE_NORMAL
	projectile_type = /obj/item/projectile/beam
	origin_tech = null
	max_shots = 5 //to compensate a bit for self-recharging
	one_hand_penalty = 1 //a little bulky
	self_recharge = 1

/obj/item/gun/energy/lasercannon
	name = "laser cannon"
	quality_profile = QUALITY_MELEE | QUALITY_ACCURACY | QUALITY_DAMAGE
	default_quality = QUALITY_AVERAGE
	desc = "A heavy laser cannon. A trefoil on the casing warns of the uranium lining inside the emitter tube."
	icon_state = "lasercannon"
	icon = 'icons/obj/guns/laser_cannon.dmi'
	item_state = null
	origin_tech = list(TECH_COMBAT = 3, TECH_MATERIAL = 3, TECH_POWER = 3)
	slot_flags = SLOT_BELT|SLOT_HOLSTER|SLOT_BACK
	one_hand_penalty = 2 //large and heavy
	w_class = ITEM_SIZE_HUGE
	projectile_type = /obj/item/projectile/beam/heavylaser
	charge_cost = 40
	max_shots = 6
	accuracy = 2
	fire_delay = 4.5
	wielded_item_state = "gun_wielded"

/obj/item/gun/energy/lasercannon/mounted
	name = "mounted laser cannon"
	default_quality = QUALITY_AVERAGE
	self_recharge = 1
	use_external_power = 1
	recharge_time = 10
	accuracy = 0 //mounted laser cannons don't need any help, thanks
	one_hand_penalty = 0
	has_safety = FALSE

/obj/item/gun/energy/xray
	name = "x-ray laser carbine"
	default_quality = QUALITY_AVERAGE
	desc = "A carbine with a hard X-ray emitter. Its beam can penetrate armour proof against ordinary las fire."
	icon = 'icons/obj/guns/xray.dmi'
	icon_state = "xray"
	item_state = "xray"
	slot_flags = SLOT_BELT|SLOT_HOLSTER|SLOT_BACK
	origin_tech = list(TECH_COMBAT = 5, TECH_MATERIAL = 3, TECH_MAGNET = 2, TECH_ESOTERIC = 2)
	projectile_type = /obj/item/projectile/beam/xray/midlaser
	one_hand_penalty = 2
	w_class = ITEM_SIZE_HUGE
	charge_cost = 15
	max_shots = 10
	wielded_item_state = "gun_wielded"
	combustion = 0
	fire_delay = 4

/obj/item/gun/energy/xray/pistol
	name = "x-ray laser gun"
	default_quality = QUALITY_AVERAGE
	icon = 'icons/obj/guns/xray_pistol.dmi'
	icon_state = "oldxray"
	item_state = "oldxray"
	slot_flags = SLOT_BELT|SLOT_HOLSTER|SLOT_HOLSTER
	origin_tech = list(TECH_COMBAT = 3, TECH_MATERIAL = 3, TECH_MAGNET = 2, TECH_ESOTERIC = 2)
	projectile_type = /obj/item/projectile/beam/xray
	one_hand_penalty = 1
	w_class = ITEM_SIZE_HUGE
	fire_delay = 4

/obj/item/gun/energy/sniperrifle
	name = "marksman energy rifle"
	quality_profile = QUALITY_MELEE | QUALITY_ACCURACY | QUALITY_DAMAGE
	default_quality = QUALITY_AVERAGE
	desc = "A Vostroyan 9E marksman's rifle with a long sighting rail and a heavy beam projector."
	icon = 'icons/obj/guns/laser_sniper.dmi'
	icon_state = "sniper"
	item_state = "laser"
	origin_tech = list(TECH_COMBAT = 6, TECH_MATERIAL = 5, TECH_POWER = 3)
	projectile_type = /obj/item/projectile/beam/sniper
	one_hand_penalty = 3 // The weapon itself is heavy, and the long barrel makes it hard to hold steady with just one hand.
	slot_flags = SLOT_BACK
	charge_cost = 60
	max_shots = 8
	fire_delay = 6
	force = 10
	w_class = ITEM_SIZE_HUGE
	accuracy = -1 //shooting at the hip
	scoped_accuracy = 5
	scope_zoom = 2
	wielded_item_state = "gun_wielded"

/obj/item/gun/energy/sniperrifle/on_update_icon()
	..()
	item_state_slots[slot_back_str] = icon_state //so that the on-back overlay uses the different charged states

// WARHAMMER 40k


/obj/item/gun/energy/lasgun
	matching_pack = TRUE
	accepts_standard_laspack = TRUE
	name = "broken kantrael lasgun"
	quality_profile = QUALITY_MELEE | QUALITY_ACCURACY | QUALITY_DAMAGE
	default_quality = QUALITY_AVERAGE
	desc = "A damaged Kantrael service lasgun. The Cadian issue marks are still legible on the stock."
	icon = 'icons/obj/guns/40k.dmi'
	icon_state = "lasgun"
	item_state = "lasgun"
	slot_flags = SLOT_BACK|SLOT_BELT|SLOT_HOLSTER
	w_class = ITEM_SIZE_HUGE
	force = 14
	one_hand_penalty = 2
	fire_delay = 3.5
	accuracy = 0
	self_recharge = 1
	recharge_time = 9
	origin_tech = list(TECH_COMBAT = 2, TECH_MAGNET = 2)
	matter = list(DEFAULT_WALL_MATERIAL = 2000)
	projectile_type = /obj/item/projectile/beam/lasgun
	charge_cost = 20
	cell_type = /obj/item/cell/device/high/laspack
	wielded_item_state = "lasgun-wielded"
	sales_price = 30 // BIG FAT REMINDER -- FIREMODES ARE INHERITED FROM THE PARENT IF THERE ARE NONE

/obj/item/gun/energy/lasgun/kantrael
	name = "kantrael lasgun"
	default_quality = QUALITY_GOOD
	desc = "A Kantrael service lasgun of the pattern carried by the Cadian Shock Troops. The selector has settings for single shots, bursts and overcharge."
	icon = 'icons/obj/guns/40k.dmi'
	icon_state = "lasgun"
	item_state = "lasgun"
	slot_flags = SLOT_BACK|SLOT_BELT|SLOT_HOLSTER
	w_class = ITEM_SIZE_HUGE
	force = 14
	one_hand_penalty = 2
	fire_delay = 3.7
	accuracy = 0
	origin_tech = list(TECH_COMBAT = 2, TECH_MAGNET = 2)
	matter = list(DEFAULT_WALL_MATERIAL = 2000)
	projectile_type = /obj/item/projectile/beam/lasgun
	charge_cost = 20
	cell_type = /obj/item/cell/device/high/laspack
	wielded_item_state = "lasgun-wielded"
	sales_price = 30

	firemodes = list(
		list(mode_name="single", projectile_type=/obj/item/projectile/beam/lasgun, charge_cost=20, burst=1, burst_delay=2.7, fire_delay=null),
		list(mode_name="overcharge", projectile_type=/obj/item/projectile/beam/lasgun/overcharge, charge_cost=30, burst=1, burst_delay=2.7, fire_delay=5.4),
		list(mode_name="burst", projectile_type=/obj/item/projectile/beam/lasgun, charge_cost=20, burst=3, burst_delay=2.7, fire_delay=4.2)
		)

/obj/item/gun/energy/lasgun/kantrael/bloodpact
	name = "Blood Pact Kantrael lasgun"
	default_quality = QUALITY_GOOD
	icon = 'icons/map_project/port/bloodpact_las.dmi'
	item_icons = list(
		slot_l_hand_str = 'icons/map_project/port/bloodpact_left.dmi',
		slot_r_hand_str = 'icons/map_project/port/bloodpact_right.dmi',
		slot_s_store_str = 'icons/mob/onmob/onmob_back.dmi'
	)
	item_state_slots = list(slot_s_store_str = "lasgun")
	desc = "A Kantrael service lasgun. A band of dried blood marks the casing."

/obj/item/gun/energy/lasgun/laspistol // ALL LASPISTOLS MUST BE CHILDREN OF LASPISTOL OR THEY WILL HAVE BAD SLOWDOWN.
	name = "civitas-pattern laspistol"
	default_quality = QUALITY_AVERAGE
	desc = "A bulky civilian laspistol. The Civitas is cheap to make and easy to keep in service, though it gets rather little out of a charge pack."
	icon_state = "laspistolciv"
	item_state = "hrrevolver"
	slot_flags = SLOT_BELT|SLOT_HOLSTER|SLOT_HOLSTER
	w_class = ITEM_SIZE_LARGE
	force = 12
	accuracy = -1
	fire_delay = 3.9
	origin_tech = list(TECH_COMBAT = 1, TECH_MAGNET = 1)
	matter = list(DEFAULT_WALL_MATERIAL = 2000)
	projectile_type = /obj/item/projectile/beam/lasgun/weak
	charge_cost = 33
	cell_type = /obj/item/cell/device/standard
	sales_price = 15
	wielded_item_state = "hrrevolver"
	slowdown_general = 0

/obj/item/gun/energy/lasgun/laspistol/grim
	name = "grim laspistol"
	default_quality = QUALITY_AVERAGE
	desc = "An underhive laspistol put together from salvaged parts. The two halves of the casing bear different makers' marks."
	icon_state = "semip"
	w_class = ITEM_SIZE_NORMAL
	fire_delay = 4
	charge_cost = 36
	accuracy = -1
	sales_price = 6
	charge_meter = FALSE
	cell_type = /obj/item/cell/device // stolen from electrical machinery.
	sales_price = 8

/obj/item/gun/energy/lasgun/laspistol/militarum
	name = "kantrael laspistol"
	default_quality = QUALITY_AVERAGE
	desc = "A slow-firing Kantrael MG sidearm issued to Cadian non-commissioned officers. The selector has an overcharge setting."
	icon_state = "laspistol"
	accuracy = -0.75
	charge_cost = 31
	fire_delay = 3.6
	cell_type = /obj/item/cell/device/high
	sales_price = 20
	firemodes = list(
		list(mode_name="single", projectile_type=/obj/item/projectile/beam/lasgun/weak, charge_cost=31, burst=1, burst_delay=2.6, fire_delay=3.6),
		list(mode_name="overcharge", projectile_type=/obj/item/projectile/beam/lasgun, charge_cost=41, burst=1, burst_delay=2.6, fire_delay=4),
		)

/obj/item/gun/energy/lasgun/laspistol/militarum/bloodpact
	name = "Blood Pact laspistol"
	default_quality = QUALITY_AVERAGE
	desc = "An old Kantrael laspistol painted in the dark red of the Blood Pact."
	icon_state = "bloodlaspistol"
	accuracy = -0.5
	charge_cost = 33
	firemodes = list(
		list(mode_name="single", projectile_type=/obj/item/projectile/beam/lasgun/weak, charge_cost=33, burst=1, burst_delay=2.6, fire_delay=3.6),
		list(mode_name="overcharge", projectile_type=/obj/item/projectile/beam/lasgun, charge_cost=43, burst=1, burst_delay=2.6, fire_delay=4),
		)

/obj/item/gun/energy/lasgun/laspistol/lucius
	name = "lucius-pattern laspistol"
	default_quality = QUALITY_AVERAGE
	desc = "A service pistol of the Death Korps of Krieg. A second detent on the selector brings the weapon to overcharge."
	icon_state = "luciuspistol"
	accuracy = -0.5
	charge_cost = 38
	fire_delay = 3.9
	cell_type = /obj/item/cell/device/high
	sales_price = 25

	firemodes = list(
		list(mode_name="single", projectile_type=/obj/item/projectile/beam/lasgun, charge_cost=38, burst=1, burst_delay=2.9, fire_delay=3.9),
		list(mode_name="overcharge", projectile_type=/obj/item/projectile/beam/lasgun/overcharge, charge_cost=48, burst=1, burst_delay=2.9, fire_delay=3.9),
		)

/obj/item/gun/energy/lasgun/laspistol/accatran
	name = "accatran-pattern laspistol"
	default_quality = QUALITY_AVERAGE
	desc = "An early Accatran automatic laspistol. A burst goes through a fair portion of the pack and tends to climb off target."
	icon_state = "accatranp"
	slot_flags = SLOT_BELT|SLOT_HOLSTER|SLOT_HOLSTER
	w_class = ITEM_SIZE_LARGE
	charge_meter = TRUE // accatran has icons for charge
	force = 10
	accuracy = 0
	fire_delay = 3.4
	charge_cost = 31
	cell_type = /obj/item/cell/device/high/laspack
	sales_price = 25
	firemodes = list(
		list(mode_name="single", projectile_type=/obj/item/projectile/beam/lasgun/weak, charge_cost=31, burst=1, burst_delay=2.4, fire_delay=3.4),
		list(mode_name="burst", projectile_type=/obj/item/projectile/beam/lasgun/weak, charge_cost=31, burst=3, burst_delay=2.4, fire_delay=3.4),
		)

/obj/item/gun/energy/lasgun/laspistol/lord
	knowledge_favour = 15
	name = "archeotech laspistol" // Overall superior version of the Hellpistol.
	default_quality = QUALITY_AVERAGE
	desc = "A centuries-old xenos pistol fitted with Imperial charge contacts. A seal of the Mechanicus covers the join."
	icon_state = "lordlaspistol"
	item_state = "hrrevolver"
	charge_meter = FALSE // no charge icon
	accuracy = 0.5
	fire_delay = 3.3
	self_recharge = 1
	recharge_time = 7
	charge_cost = 33
	cell_type = /obj/item/cell/device/high/xenos
	projectile_type = /obj/item/projectile/beam/lasgun
	firemodes = list(
		list(mode_name="single", projectile_type=/obj/item/projectile/beam/lasgun, charge_cost=30, burst=1, burst_delay=2.3, fire_delay=3.3),
		list(mode_name="overcharge", projectile_type=/obj/item/projectile/beam/lasgun/overcharge, charge_cost=40, burst=1, burst_delay=2.3, fire_delay=3.7),
		list(mode_name="execute", projectile_type=/obj/item/projectile/beam/lasgun/hotshot, charge_cost=48, burst=1, burst_delay=2.3, fire_delay=4.1),
		list(mode_name="burst", projectile_type=/obj/item/projectile/beam/lasgun, charge_cost=30, burst=3, burst_delay=2.3, fire_delay=3.3),
		)

/obj/item/gun/energy/lasgun/laspistol/hellpistol
	name = "hellpistol"
	default_quality = QUALITY_MASTERWORK
	desc = "A high-output laspistol carried by Tempestus Scions, agents of the Inquisition and senior officers of the Astra Militarum."
	icon_state = "hellpistol"
	item_state = "hrrevolver" // hrrevolver is for cool looking pistols/laspistols
	charge_meter = FALSE // hellpistol has no charge icons
	force = 12
	one_hand_penalty = 0.5
	fire_delay = 3.9
	accuracy = -0.5
	self_recharge = 0
	origin_tech = list(TECH_COMBAT = 3, TECH_MAGNET = 3)
	matter = list(DEFAULT_WALL_MATERIAL = 2000)
	projectile_type = /obj/item/projectile/beam/lasgun/hotshot
	charge_cost = 55
	cell_type = /obj/item/cell/device/high/laspack/hotshot
	wielded_item_state = "hrrevolver"
	sales_price = 100

/obj/item/gun/energy/lasgun/grim
	name = "grim lasrifle"
	default_quality = QUALITY_AVERAGE
	desc = "Underhive gunsmiths call almost any lasrifle of doubtful parentage a Grim. On this one the focusing assembly has been shimmed into place with scrap brass."
	icon_state = "semir"
	item_state = "semir"
	slot_flags = SLOT_BACK|SLOT_BELT|SLOT_HOLSTER
	w_class = ITEM_SIZE_LARGE
	force = 13
	one_hand_penalty = 1.5
	fire_delay = 3.9
	accuracy = 0
	recharge_time = 20
	charge_cost = 22
	wielded_item_state = "semir"
	charge_meter = FALSE
	cell_type = /obj/item/cell/device/standard
	projectile_type = /obj/item/projectile/beam/lasgun/weak
	sales_price = 7

/obj/item/gun/energy/longlas
	name = "m35 'm-galaxy' longlas"
	quality_profile = QUALITY_MELEE | QUALITY_ACCURACY | QUALITY_DAMAGE
	default_quality = QUALITY_AVERAGE
	desc = "A marksman's lasgun with a long, replaceable barrel and a telescopic sight. Issued with a hotshot pack."
	icon_state = "longlas"
	item_state = "longlas"
	wielded_item_state = "longlas-wielded"
	slot_flags = SLOT_BACK
	w_class = ITEM_SIZE_HUGE
	bulk = GUN_BULK_RIFLE
	force = 15
	one_hand_penalty = 2.1
	accuracy = 1
	scope_zoom = 2
	scoped_accuracy = 5
	fire_delay = 8.5
	fire_sound = 'sound/warhammer/gunshot/lasgun3.ogg'
	projectile_type = /obj/item/projectile/beam/lasgun/longlas
	matching_pack = TRUE
	cell_type = /obj/item/cell/device/high/laspack/hotshot
	ammotype = /obj/item/cell/device/high/laspack
	charge_cost = 50
	firemodes = list(
		list(mode_name="single", projectile_type=/obj/item/projectile/beam/lasgun/longlas, charge_cost=50, fire_delay=8.5),
		list(mode_name="overcharge", projectile_type=/obj/item/projectile/beam/lasgun/longlas/overcharge, charge_cost=81, fire_delay=9.5)
	)
	var/obj/item/longlas_suppressor/suppressor
	var/starts_suppressed = FALSE

/obj/item/gun/energy/longlas/Initialize()
	. = ..()
	if(starts_suppressed)
		suppressor = new(src)

/obj/item/gun/energy/longlas/suppressed
	starts_suppressed = TRUE

/obj/item/gun/energy/longlas/krieg
	name = "krieg pattern longlas"
	default_quality = QUALITY_AVERAGE
	desc = "A Lucius-pattern marksman's rifle with a heavy barrel and fine adjustment sights."
	icon_state = "kriegsniper"
	item_state = "snipeluscius"
	wielded_item_state = "snipeluscius-wielded"
	accuracy = 1.3

/obj/item/gun/energy/longlas/krieg/suppressed
	starts_suppressed = TRUE

/obj/item/gun/energy/longlas/custom
	name = "modified m35 longlas"
	default_quality = QUALITY_AVERAGE
	desc = "A finely balanced M35 with a polished narlwood stock and a tuned capacitor."
	color = "#725831"
	force = 17
	one_hand_penalty = 1.9
	accuracy = 1.2
	fire_delay = 8
	firemodes = list(
		list(mode_name="single", projectile_type=/obj/item/projectile/beam/lasgun/longlas, charge_cost=50, fire_delay=8),
		list(mode_name="overcharge", projectile_type=/obj/item/projectile/beam/lasgun/longlas/overcharge, charge_cost=81, fire_delay=9)
	)

/obj/item/gun/energy/longlas/eldar
	name = "ranger long rifle"
	default_quality = QUALITY_AVERAGE
	desc = "An Aeldari long rifle with a curved wraithbone stock and a narrow focusing lens."
	icon = 'icons/map_project/port/aeldari_longrifle.dmi'
	icon_state = "aeldari"
	item_icons = list(
		slot_l_hand_str = 'icons/map_project/port/aeldari_longrifle.dmi',
		slot_r_hand_str = 'icons/map_project/port/aeldari_longrifle.dmi',
		slot_back_str = 'icons/map_project/port/aeldari_longrifle.dmi',
		slot_s_store_str = 'icons/map_project/port/aeldari_longrifle.dmi'
	)
	item_state = "aeldari_r"
	item_state_slots = list(slot_l_hand_str = "aeldari_l", slot_back_str = "aeldari_back", slot_s_store_str = "aeldari_back")
	wielded_item_state = "aeldari_r_wielded"
	knowledge_favour = 15
	one_hand_penalty = 1.8
	accuracy = 2
	scoped_accuracy = 7
	fire_delay = 10
	projectile_type = /obj/item/projectile/beam/lasgun/longlas/ranger
	cell_type = /obj/item/cell/device/ranger
	ammotype = /obj/item/cell/device/ranger
	self_recharge = TRUE
	recharge_time = 15
	charge_cost = 70
	firemodes = null

/obj/item/gun/energy/longlas/eldar/get_icon_state(mob/user_mob, slot)
	. = ..()
	if(slot == slot_l_hand_str && . == wielded_item_state)
		return "aeldari_l_wielded"

/obj/item/longlas_suppressor
	name = "longlas beam suppressor"
	desc = "A muzzle filter that makes a longlas beam difficult to trace. The report is unchanged."
	icon = 'icons/obj/guns/40kproj.dmi'
	icon_state = "silencer"
	w_class = ITEM_SIZE_SMALL

/obj/item/gun/energy/longlas/examine(mob/user)
	. = ..()
	if(suppressor?.loc == src)
		to_chat(user, SPAN_NOTICE("A beam suppressor is fitted to the muzzle."))

/obj/item/gun/energy/longlas/use_tool(obj/item/I, mob/living/user, list/click_params)
	if(!istype(I, /obj/item/longlas_suppressor) || istype(src, /obj/item/gun/energy/longlas/eldar))
		return ..()
	if(suppressor?.loc == src)
		to_chat(user, SPAN_WARNING("A beam suppressor is already fitted."))
	else if(user.unEquip(I, src))
		suppressor = I
		to_chat(user, SPAN_NOTICE("You fit the beam suppressor to [src]."))
	return TRUE

/obj/item/gun/energy/longlas/verb/remove_beam_suppressor()
	set name = "Remove Beam Suppressor"
	set category = "Actions"
	set src in usr
	if(usr.incapacitated() || usr.get_active_hand() != src || suppressor?.loc != src)
		return
	var/obj/item/filter = suppressor
	suppressor = null
	filter.dropInto(get_turf(usr))
	usr.put_in_hands(filter)
	to_chat(usr, SPAN_NOTICE("You remove the beam suppressor from [src]."))

/obj/item/gun/energy/longlas/consume_next_projectile()
	var/obj/item/projectile/shot = ..()
	if(shot && suppressor?.loc == src)
		shot.tracer_type = /obj/projectile/laser/tracer/suppressed
	return shot

/obj/item/gun/energy/lasgun/triplex
	name = "triplex-pattern lasgun"
	default_quality = QUALITY_AVERAGE
	desc = "A finely finished service lasgun of the pattern favoured by the Mordian Iron Guard."
	icon = 'icons/obj/guns/40k.dmi'
	color = COLOR_GUNMETAL
	icon_state = "lasgun"
	item_state = "lasgun"
	slot_flags = SLOT_BACK|SLOT_BELT|SLOT_HOLSTER
	w_class = ITEM_SIZE_HUGE
	force = 12
	one_hand_penalty = 3
	fire_delay = 3.7
	accuracy = 0
	origin_tech = list(TECH_COMBAT = 2, TECH_MAGNET = 2)
	matter = list(DEFAULT_WALL_MATERIAL = 2000)
	projectile_type = /obj/item/projectile/beam/lasgun
	charge_cost = 18
	cell_type = /obj/item/cell/device/high/laspack
	wielded_item_state = "lasgun-wielded"
	sales_price = 35

	firemodes = list(
		list(mode_name="single", projectile_type=/obj/item/projectile/beam/lasgun, charge_cost=18, burst=1, burst_delay=2.7, fire_delay=3.7),
		list(mode_name="undercharge", projectile_type=/obj/item/projectile/beam/lasgun/weak, charge_cost=13, burst=1, burst_delay=2.7, fire_delay=3.7),
		list(mode_name="overcharge", projectile_type=/obj/item/projectile/beam/lasgun/overcharge, charge_cost=27, burst=1, burst_delay=2.7, fire_delay=4.1),
		list(mode_name="underburst", projectile_type=/obj/item/projectile/beam/lasgun/weak, charge_cost=16, burst=3, burst_delay=2.2, fire_delay=3.7),
		list(mode_name="burst", projectile_type=/obj/item/projectile/beam/lasgun, charge_cost=18, burst=3, burst_delay=2.7, fire_delay=3.7)
		)

/obj/item/gun/energy/lasgun/catachan
	name = "catachan lascarbine"
	default_quality = QUALITY_AVERAGE
	desc = "A light Mark IV carbine carried by the Catachan Jungle Fighters. The short barrel leaves little to snag on the undergrowth."
	icon_state = "lascarbine"
	item_state = "lascar"
	icon = 'icons/obj/guns/40k.dmi'
	slot_flags = SLOT_BACK|SLOT_BELT|SLOT_HOLSTER
	w_class = ITEM_SIZE_HUGE
	force = 17
	one_hand_penalty = 1.5
	fire_delay = 3.5
	accuracy = -0.5
	origin_tech = list(TECH_COMBAT = 2, TECH_MAGNET = 2)
	matter = list(DEFAULT_WALL_MATERIAL = 2000)
	projectile_type = /obj/item/projectile/beam/lasgun
	charge_cost = 20
	cell_type = /obj/item/cell/device/high/laspack/hotshot
	ammotype = /obj/item/cell/device/high/laspack
	wielded_item_state = "lascar-wielded"
	sales_price = 45

	firemodes = list(
		list(mode_name="single", projectile_type=/obj/item/projectile/beam/lasgun, charge_cost=20, burst=1, burst_delay=2.5, fire_delay=3.5),
		list(mode_name="overcharge", projectile_type=/obj/item/projectile/beam/lasgun/overcharge, charge_cost=30, burst=1, burst_delay=2.5, fire_delay=3.9),
		list(mode_name="burst", projectile_type=/obj/item/projectile/beam/lasgun, charge_cost=20, burst=3, burst_delay=2.5, fire_delay=3.5)
		)

/obj/item/gun/energy/lasgun/lucius
	name = "lucius-pattern lasgun"
	default_quality = QUALITY_GOOD
	desc = "The Lucius No. 98 draws a heavy charge from a standard laspack. Death Korps armourers mark the overcharge setting in red."
	icon_state = "lucius"
	item_state = "luscius"
	slot_flags = SLOT_BACK|SLOT_BELT|SLOT_HOLSTER
	w_class = ITEM_SIZE_HUGE
	force = 16
	one_hand_penalty = 1.2
	fire_delay = 4.2
	accuracy = 0
	origin_tech = list(TECH_COMBAT = 3, TECH_MAGNET = 2)
	matter = list(DEFAULT_WALL_MATERIAL = 2000)
	projectile_type = /obj/item/projectile/beam/lasgun/lucius
	charge_cost = 25
	cell_type = /obj/item/cell/device/high/laspack
	wielded_item_state = "luscius-wielded"
	sales_price = 40
	slowdown_general = 0.04

	firemodes = list(
		list(mode_name="single", projectile_type=/obj/item/projectile/beam/lasgun/lucius, charge_cost=25, burst=1, burst_delay=3.2, fire_delay=4.2),
		list(mode_name="overcharge", projectile_type=/obj/item/projectile/beam/lasgun/lucius/overcharge, charge_cost=35, burst=1, burst_delay=2.6, fire_delay=4.5), // Better overcharge due to it's design.
		list(mode_name="burst", projectile_type=/obj/item/projectile/beam/lasgun/lucius, charge_cost=25, burst=3, burst_delay=3.2, fire_delay=4.2)
		)

/obj/item/gun/energy/lasgun/accatran
	name = "accatran-pattern lasgun"
	default_quality = QUALITY_AVERAGE
	desc = "The Accatran carries its charge pack behind the trigger. The compact rifle fires a quick burst of relatively light shots."
	icon_state = "accatran"
	item_state = "lascar"
	slot_flags = SLOT_BACK|SLOT_BELT|SLOT_HOLSTER
	w_class = ITEM_SIZE_HUGE
	force = 13
	one_hand_penalty = 0.7
	fire_delay = 3
	accuracy = 0.1
	origin_tech = list(TECH_COMBAT = 3, TECH_MAGNET = 2)
	matter = list(DEFAULT_WALL_MATERIAL = 2000)
	projectile_type = /obj/item/projectile/beam/lasgun/weak
	charge_cost = 13
	cell_type = /obj/item/cell/device/high/laspack
	wielded_item_state = "lascar-wielded"
	sales_price = 35

	firemodes = list(
		list(mode_name="single", projectile_type=/obj/item/projectile/beam/lasgun/weak, charge_cost=13, burst=1, burst_delay=2.1, fire_delay=3.1),
		list(mode_name="overcharge", projectile_type=/obj/item/projectile/beam/lasgun, charge_cost=19, burst=1, burst_delay=2.1, fire_delay=3.6),
		list(mode_name="burst", projectile_type=/obj/item/projectile/beam/lasgun/weak, charge_cost=13, burst=3, burst_delay=2.1, fire_delay=3.1)
		)

/obj/item/gun/energy/lasgun/hotshot
	name = "ryza-pattern hotshot lasgun" // In future write some code for a Powerpack Backpack which effects self_recharge code. Enabling it? Make astartes packs work this way too for their E-Guns.
	default_quality = QUALITY_MASTERWORK
	desc = "A hotshot lasgun of the pattern issued to Tempestus Scions. A heavy focusing assembly concentrates the beam to pierce armour."
	icon_state = "hotshotgun"
	item_state = "lascar"
	charge_meter = TRUE
	slot_flags = SLOT_BACK
	w_class = ITEM_SIZE_GARGANTUAN
	force = 14
	one_hand_penalty = 1.7
	fire_delay = 4.2
	accuracy = 0
	self_recharge = 1
	recharge_time = 11
	origin_tech = list(TECH_COMBAT = 3, TECH_MAGNET = 3)
	matter = list(DEFAULT_WALL_MATERIAL = 2000)
	projectile_type = /obj/item/projectile/beam/lasgun/hotshot
	charge_cost = 33
	cell_type = /obj/item/cell/device/high/laspack/hotshot
	wielded_item_state = "lascar-wielded"
	sales_price = 100
	slowdown_general = 0.04

	firemodes = list(
		list(mode_name="single", projectile_type=/obj/item/projectile/beam/lasgun/hotshot, charge_cost=33, burst=1, burst_delay=2.6, fire_delay=4.2),
		list(mode_name="overcharge", projectile_type=/obj/item/projectile/beam/lasgun/hotshot/overcharge, charge_cost=43, burst=1, burst_delay=2.6, fire_delay=4.6),
		list(mode_name="burst", projectile_type=/obj/item/projectile/beam/lasgun/hotshot, charge_cost=33, burst=3, burst_delay=2.6, fire_delay=4.2)
		)

/obj/item/gun/energy/lasgun/hotshot/bloodpact
	name = "Blood Pact hotshot lasgun"
	default_quality = QUALITY_MASTERWORK
	icon = 'icons/map_project/port/bloodpact_las.dmi'
	item_icons = list(
		slot_l_hand_str = 'icons/map_project/port/bloodpact_left.dmi',
		slot_r_hand_str = 'icons/map_project/port/bloodpact_right.dmi',
		slot_s_store_str = 'icons/mob/onmob/onmob_back.dmi'
	)
	item_state_slots = list(slot_s_store_str = "hellgun")
	desc = "A Ryza hotshot lasgun with a dark red band painted around the stock."

/obj/item/gun/energy/lasgun/hotshot/masterwork
	name = "masterwork ryza-pattern hotshot lasgun"
	desc = "A hotshot lasgun hand-finished by a Tech-Priest of Sancor. The priest's personal seal sits beside the forge mark of Ryza."
	icon_state = "hellgun_plugalt"
	charge_meter = FALSE
	quality = QUALITY_MASTERWORK
	one_hand_penalty = 1.5
	origin_tech = list(TECH_COMBAT = 6, TECH_MAGNET = 6)
	sales_price = 150

/obj/item/gun/energy/lasgun/hotshot/krieg // Krieg -- considered a Masterwork Hotshot
	name = "krieg xiv hellgun"
	default_quality = QUALITY_MASTERWORK
	desc = "A heavy hellgun issued to Grenadiers of the Death Korps of Krieg. The numeral XIV is stamped into the receiver."
	icon_state = "hotshot_krieg"
	item_state = "hevluscius"
	wielded_item_state = "hevluscius-wielded"
	charge_meter = TRUE
	force = 17
	one_hand_penalty = 1.7
	accuracy = 0.7
	origin_tech = list(TECH_COMBAT = 6, TECH_MAGNET = 6)
	sales_price = 160

/obj/item/gun/energy/lasgun/hotshot/volkite
	accepts_standard_laspack = FALSE
	name = "volkite caliver"
	default_quality = QUALITY_MASTERWORK
	desc = "A Sancor-Omega volkite caliver. Few armouries outside the Adeptus Astartes still hold examples of this ancient heat weapon."
	icon_state = "volkite"
	item_state = "hevluscius"
	charge_meter = TRUE
	slot_flags = SLOT_BACK|SLOT_BELT|SLOT_HOLSTER
	w_class = ITEM_SIZE_GARGANTUAN
	force = 13
	one_hand_penalty = 1.5
	fire_delay = 4
	accuracy = 0.2
	self_recharge = 1
	recharge_time = 14
	origin_tech = list(TECH_COMBAT = 3, TECH_MAGNET = 3)
	matter = list(DEFAULT_WALL_MATERIAL = 2000)
	projectile_type = /obj/item/projectile/beam/incendiary_laser
	charge_cost = 40
	cell_type = /obj/item/cell/device/high/mechanicus
	wielded_item_state = "hevluscius-wielded"
	sales_price = 300


	firemodes = list(
		list(mode_name="single", projectile_type=/obj/item/projectile/beam/incendiary_laser, charge_cost=40, burst=1, burst_delay=2.2, fire_delay=4)
		)

/obj/item/gun/energy/meltagun
	name = "melta gun"
	quality_profile = QUALITY_MELEE | QUALITY_DAMAGE
	default_quality = QUALITY_AVERAGE
	desc = "A short-ranged anti-armour weapon. The flared muzzle is badly discoloured by the heat of successive discharges."
	icon_state = "meltagun"
	item_state = "meltagun"
	wielded_item_state = "meltagun"
	item_icons = list(
		slot_l_hand_str = 'icons/cadia-sprites/migrated2/items_lefthand.dmi',
		slot_r_hand_str = 'icons/cadia-sprites/migrated2/items_righthand.dmi'
	)
	fire_sound = list('sound/warhammer/ds/flmthrowr_01.ogg')
	icon = 'icons/cadia-sprites/migrated2/gun_2.dmi'
	slot_flags = null // Must be held at all times or properly stored.
	force = 12 // Heavy and slow to hit.
	max_shots = 5
	w_class = ITEM_SIZE_GARGANTUAN
	fire_delay = 13
	charge_cost = 20
	ammotype = /obj/item/cell/device/high/melta
	cell_type = /obj/item/cell/device/high/melta
	projectile_type = /obj/item/projectile/bullet/meltagun
	slowdown_general = 0.06

/obj/item/gun/energy/meltagun/multi
	name = "multi-melta"
	default_quality = QUALITY_AVERAGE
	desc = "A heavy melta weapon with a pair of heat-scarred muzzles. At close range it can burn through armour plate."
	icon_state = "multimelta"
	item_icons = list(
		slot_l_hand_str = 'icons/mob/onmob/items/lefthand_guns.dmi',
		slot_r_hand_str = 'icons/mob/onmob/items/righthand_guns.dmi'
	)
	charge_meter = FALSE
	item_state = "multimelta"
	wielded_item_state = "multimelta"
	fire_sound = list('sound/warhammer/ds/flmthrowr_01.ogg')
	icon = 'icons/cadia-sprites/migrated2/gun_2.dmi'
	slot_flags = null
	force = 12 // Heavy and slow to hit.
	max_shots = 5
	burst = 2
	w_class = ITEM_SIZE_GARGANTUAN
	fire_delay = 17
	charge_cost = 20
	slowdown_general = 0.07

/obj/item/gun/energy/plasma
	matching_pack = TRUE
	name = "plasma rifle" // add alt-fire for CQB combat, low charge, low damage.
	quality_profile = QUALITY_MELEE | QUALITY_ACCURACY | QUALITY_DAMAGE
	default_quality = QUALITY_AVERAGE
	desc = "A plasma rifle with light and heavy discharge settings. Firing again while the coils are red hot can blow the weapon apart."
	icon_state = "prifle"
	item_state = "plasmarifle"
	slot_flags = SLOT_BACK
	w_class = ITEM_SIZE_GARGANTUAN
	force = 12
	one_hand_penalty = 3 //heavy af fam
	accuracy = 0.5
	self_recharge = 1
	recharge_time = 16
	fire_delay = 16
	safety_state = 1
	origin_tech = list(TECH_COMBAT = 3, TECH_MAGNET = 2)
	matter = list(DEFAULT_WALL_MATERIAL = 2000)
	projectile_type = /obj/item/projectile/energy/ion/plasma
	cell_type = /obj/item/cell/device/high/mechanicus
	charge_cost = 60
	wielded_item_state = "plasmarifle-wielded"
	sales_price = 75
	slowdown_general = 0.06
	var/plasma_heat = 0
	var/cool_color
	firemodes = list(
		list(mode_name="light", projectile_type=/obj/item/projectile/energy/ion/plasma, charge_cost=60, burst=1, burst_delay=2.4, fire_delay=null),
		list(mode_name="heavy", projectile_type=/obj/item/projectile/bullet/heavyplasma, charge_cost=100, burst=1, burst_delay=2.2, fire_delay=18)
		)

/obj/item/gun/energy/plasma/consume_next_projectile(mob/user)
	var/obj/item/projectile/P = ..()
	if(!P)
		return

	if(plasma_heat >= 10 && prob(10))
		var/turf/blast_turf = get_turf(src)
		visible_message(SPAN_DANGER("\The [src] overloads and explodes!"))
		qdel(P)
		var/mob/living/carbon/human/holder = loc
		if(istype(holder) && !(holder.status_flags & GODMODE))
			var/hand_zone
			if(holder.l_hand == src)
				hand_zone = BP_L_HAND
			else if(holder.r_hand == src)
				hand_zone = BP_R_HAND
			if(hand_zone)
				holder.apply_damage(160, DAMAGE_BRUTE, hand_zone, DAMAGE_FLAG_EXPLODE, used_weapon = src)
		qdel(src)
		// Cap structural damage while keeping the heavy blast spread.
		explosion(blast_turf, 7, EX_ACT_HEAVY, z_transfer = 0, severity_cap = EX_ACT_LIGHT, living_burn_damage = 30)
		return

	var/heavy = istype(P, /obj/item/projectile/bullet/heavyplasma)
	if(!istype(src, /obj/item/gun/energy/plasma/pistol/xenos))
		P.fire_sound = heavy ? 'sound/warhammer/gunshot/imperial_overcharge.ogg' : 'sound/warhammer/gunshot/imperial_plasma.ogg'

	if(plasma_heat < 10)
		plasma_heat = min(10, plasma_heat + (heavy ? 2 : 1))
		if(plasma_heat == 10)
			cool_color = color
			color = "#ff5050"
			update_held_icon()
			if(!user && ismob(loc))
				user = loc
			to_chat(user, SPAN_WARNING("\The [src] is overheating!"))
			playsound(src, 'sound/machines/warning-buzzer.ogg', 25, extrarange = -5)

	addtimer(new Callback(src, PROC_REF(cool_plasma)), 5 SECONDS, TIMER_UNIQUE | TIMER_OVERRIDE)
	return P

/obj/item/gun/energy/plasma/handle_click_empty(mob/user)
	if(!QDELETED(src))
		return ..()

/obj/item/gun/energy/plasma/proc/cool_plasma()
	if(plasma_heat >= 10)
		color = cool_color
		cool_color = null
		update_held_icon()
	plasma_heat = 0

/obj/item/gun/energy/plasma/pistol // Better stats as plasma pistols are more often rare DAOT tech and not Forge-World manufactured.
	name = "plasma pistol" // Need archeotech, astartes and xenos variant. Including miniatirised.
	default_quality = QUALITY_AVERAGE
	desc = "A compact plasma weapon. A skull marks the upper end of the heat gauge. Firing while overheated risks an explosion."
	icon_state = "ppistol"
	item_state = "plasmapistol"
	slot_flags = SLOT_BACK|SLOT_BELT|SLOT_HOLSTER
	w_class = ITEM_SIZE_LARGE
	force = 10
	one_hand_penalty = 1
	fire_delay = 16
	recharge_time = 15
	accuracy = -0.5 //it a pistol, but giga cool plasma
	origin_tech = list(TECH_COMBAT = 3, TECH_MAGNET = 2)
	matter = list(DEFAULT_WALL_MATERIAL = 2000)
	projectile_type = /obj/item/projectile/energy/ion/plasma
	cell_type = /obj/item/cell/device/high/mechanicus
	charge_cost = 50
	wielded_item_state = "plasmapistol"
	sales_price = 85 // Plasma Pistols are basically DAOT tech.
	slowdown_general = 0.03
	firemodes = list(
		list(mode_name="light", projectile_type=/obj/item/projectile/energy/ion/plasma, charge_cost=50, burst=1, burst_delay=2.4, fire_delay=null),
		list(mode_name="heavy", projectile_type=/obj/item/projectile/bullet/heavyplasma, charge_cost=90, burst=1, burst_delay=2.2, fire_delay=18)
		)

/obj/item/gun/energy/plasma/pistol/chaos
	name = "heretic plasma pistol"
	default_quality = QUALITY_AVERAGE
	desc = "The coils throb against your palm even with the trigger at rest. Someone has scratched an eight-pointed star over the heat gauge. The pistol can explode if fired while overheated."
	icon_state = "chaosppistol"
	item_state = "chaosppistol"
	wielded_item_state = "chaosppistol"
	charge_cost = 35 // magek
	accuracy = 0.5
	firemodes = list(
		list(mode_name="light", projectile_type=/obj/item/projectile/energy/ion/plasma, charge_cost=35, burst=1, burst_delay=2.4, fire_delay=null),
		list(mode_name="heavy", projectile_type=/obj/item/projectile/bullet/heavyplasma, charge_cost=75, burst=1, burst_delay=2.2, fire_delay=18)
		)

/obj/item/gun/energy/plasma/pistol/mechanicus
	name = "ryza-pattern plasma pistol"
	default_quality = QUALITY_AVERAGE
	desc = "A targeting cogitator sits inside the adamantium housing. The marks of the Ryza Secundus manufactorum run along the heat gauge. Firing while overheated risks an explosion."
	icon_state = "toasterppistol" // Benefits over regular pistol is purely just firing speed and accuracy only.
	item_state = "pulse_pistol"
	wielded_item_state = "pulse_pistol"
	accuracy = 1 // targeting system
	fire_delay = 15
	firemodes = list(
		list(mode_name="light", projectile_type=/obj/item/projectile/energy/ion/plasma, charge_cost=50, burst=1, burst_delay=2.4, fire_delay=null),
		list(mode_name="heavy", projectile_type=/obj/item/projectile/bullet/heavyplasma, charge_cost=90, burst=1, burst_delay=2.2, fire_delay=17)
		)

/obj/item/gun/energy/plasma/pistol/xenos
	name = "xenos plasma pistol"
	default_quality = QUALITY_AVERAGE
	desc = "A remarkably small xenos plasma pistol, centuries old and quite free of corrosion. It fits a compact holster. Firing while overheated risks an explosion."
	icon_state = "xenolpistol" // Benefits are small size and low charge cost.
	item_state = "pulse_pistol"
	charge_meter = FALSE
	w_class = ITEM_SIZE_NORMAL
	slot_flags = SLOT_BACK|SLOT_BELT|SLOT_HOLSTER
	wielded_item_state = "pulse_pistol"
	accuracy = 0.5
	charge_cost = 30
	fire_delay = 16 // Tiny pistol. Shoots slower
	slowdown_general = 0
	firemodes = list(
		list(mode_name="light", projectile_type=/obj/item/projectile/energy/ion/plasma, charge_cost=30, burst=1, burst_delay=2.4, fire_delay=null),
		list(mode_name="heavy", projectile_type=/obj/item/projectile/bullet/heavyplasma, charge_cost=70, burst=1, burst_delay=2.2, fire_delay=19)
		)

/obj/item/gun/energy/plasma/pistol/archeotech
	knowledge_favour = 15
	name = "archeotech plasma pistol"
	default_quality = QUALITY_AVERAGE
	desc = "An ancient plasma pistol with a burst setting. The Mechanicus has struck out the proof marks on its casing. Firing while overheated risks an explosion."
	icon_state = "glockl100"
	modifystate = "glockl"
	item_state = "pulse_pistol"
	wielded_item_state = "pulse_pistol"
	accuracy = 0
	fire_delay = 15 // Burst delay is higher since a plasma pistol shouldnt be used to fire multiple bursts. It'll blow you up.
	firemodes = list(
		list(mode_name="light", projectile_type=/obj/item/projectile/energy/ion/plasma, charge_cost=50, burst=1, burst_delay=11, fire_delay=null),
		list(mode_name="burst", projectile_type=/obj/item/projectile/bullet/heavyplasma, charge_cost=100, burst=3, burst_delay=11, fire_delay=17),
		list(mode_name="heavy", projectile_type=/obj/item/projectile/bullet/heavyplasma, charge_cost=90, burst=1, burst_delay=11, fire_delay=17)
		)

//Tau weapons

/obj/item/gun/energy/tau
	matching_pack = TRUE

/obj/item/gun/energy/tau/ionrifle
	name = "tau ion cannon"
	default_quality = QUALITY_AVERAGE
	desc = "A Tau ion weapon with a broad emitter and a selector for light or heavy discharges."
	icon_state = "ionriflet"
	item_state = "ionriflet"
	safety_state = 1
	slot_flags = SLOT_BACK|SLOT_BELT|SLOT_HOLSTER
	w_class = ITEM_SIZE_GARGANTUAN
	charge_meter = FALSE
	force = 10
	one_hand_penalty = 3
	accuracy = 1
	origin_tech = list(TECH_COMBAT = 7, TECH_MAGNET = 7)
	matter = list(DEFAULT_WALL_MATERIAL = 2000)
	projectile_type = /obj/item/projectile/bullet/heavyplasma
	cell_type = /obj/item/cell/device/high/xenos // consider messing around with power_supply code later to set specific cell requirements.
	wielded_item_state = "ionriflet-wielded"
	sales_price = 100
	fire_delay = 15
	charge_cost = 90
	self_recharge = 1
	recharge_time = 16
	slowdown_general = 0.07
	sel_mode = 2
	firemodes = list(
		list(mode_name="light", projectile_type=/obj/item/projectile/energy/ion/plasma, charge_cost=50, burst=1, burst_delay=2.4, fire_delay=13),
		list(mode_name="heavy", projectile_type=/obj/item/projectile/bullet/heavyplasma, charge_cost=90, burst=1, burst_delay=2.2, fire_delay=null)
		)

/obj/item/gun/energy/tau/ionrifle/consume_next_projectile(mob/user)
	var/obj/item/projectile/shot = ..()
	if(shot)
		shot.fire_sound = istype(shot, /obj/item/projectile/bullet/heavyplasma) ? 'sound/warhammer/tau/ion_heavy.ogg' : 'sound/warhammer/tau/ion.ogg'
	return shot

/obj/item/gun/energy/tau/railgun
	name = "tau railgun"
	default_quality = QUALITY_AVERAGE
	desc = "A pair of magnetic rails accelerates a dense penetrator down the length of this Tau weapon."
	icon_state = "railgun"
	item_state = "railgun"
	safety_state = 1
	slot_flags = SLOT_BACK|SLOT_BELT|SLOT_HOLSTER
	w_class = ITEM_SIZE_GARGANTUAN
	charge_meter = FALSE
	force = 10
	one_hand_penalty = 3
	accuracy = -1
	origin_tech = list(TECH_COMBAT = 7, TECH_MAGNET = 7)
	matter = list(DEFAULT_WALL_MATERIAL = 2000)
	projectile_type = /obj/item/projectile/bullet/railgun
	cell_type = /obj/item/cell/device/high/xenos // consider messing around with power_supply code later to set specific cell requirements.
	wielded_item_state = "railgun-wielded"
	sales_price = 100
	fire_delay = 8
	charge_cost = 70
	self_recharge = 1
	recharge_time = 15
	slowdown_general = 0.06

/obj/item/gun/energy/tau/pulsepistol
	name = "tau pulse pistol" // Higher damage then hellpistol but slower firing and higher charge cost. Low accuracy as well.
	default_quality = QUALITY_AVERAGE
	desc = "A compact Fire Caste sidearm. The grip is shaped for a four-fingered hand."
	icon_state = "pulsep"
	item_state = "pulsep"
	safety_state = 1
	slot_flags = SLOT_BELT|SLOT_HOLSTER|SLOT_HOLSTER
	w_class = ITEM_SIZE_LARGE
	charge_meter = FALSE
	force = 12
	accuracy = -0.5
	origin_tech = list(TECH_COMBAT = 5, TECH_MAGNET = 5)
	matter = list(DEFAULT_WALL_MATERIAL = 2000)
	projectile_type = /obj/item/projectile/energy/pulsepistol
	cell_type = /obj/item/cell/device/high/xenos
	sales_price = 49
	charge_cost = 65
	fire_delay = 4.5
	wielded_item_state = "pulsep"
	self_recharge = 1
	recharge_time = 11
	one_hand_penalty = 2
	slowdown_general = 0

/obj/item/gun/energy/tau/pulserifle
	name = "tau pulse rifle" // Fires the same round as pulse pistol but better stats. 4-round burst with slightly better burst rate then lasguns.
	default_quality = QUALITY_AVERAGE
	desc = "The standard long arm of the Fire Caste. The pulse accelerator runs almost the full length of the rifle."
	icon_state = "pulseb"
	item_state = "pulseb"
	safety_state = 1
	slot_flags = SLOT_BELT|SLOT_HOLSTER|SLOT_BACK
	w_class = ITEM_SIZE_GARGANTUAN
	charge_meter = FALSE
	force = 14
	accuracy = 0
	one_hand_penalty = 2
	origin_tech = list(TECH_COMBAT = 5, TECH_MAGNET = 5)
	matter = list(DEFAULT_WALL_MATERIAL = 2000)
	projectile_type = /obj/item/projectile/energy/pulserifle
	cell_type = /obj/item/cell/device/high/xenos
	sales_price = 69
	charge_cost = 45
	fire_delay = 4
	wielded_item_state = "pulseb_wielded"
	self_recharge = 1
	recharge_time = 12
	slowdown_general = 0.05
	firemodes = list(
		list(mode_name="single", projectile_type=/obj/item/projectile/energy/pulserifle, charge_cost=45, burst=1, burst_delay=3, fire_delay=4),
		list(mode_name="burst", projectile_type=/obj/item/projectile/energy/pulserifle, charge_cost=45, burst=4, burst_delay=3, fire_delay=4)
		)

////////Laser Tag////////////////////

/obj/item/gun/energy/lasertag
	name = "low-power kantrael lasgun"
	default_quality = QUALITY_AVERAGE
	icon = 'icons/obj/guns/lasertag.dmi'
	icon_state = "lasgun"
	item_state = "lasgun"
	desc = "A drill weapon built to the dimensions of a Kantrael service lasgun. A low-power emitter registers hits on training armour."
	origin_tech = list(TECH_COMBAT = 1, TECH_MAGNET = 2)
	self_recharge = 1
	matter = list(MATERIAL_STEEL = 2000)
	projectile_type = /obj/item/projectile/beam/lastertag/blue

/obj/item/gun/energy/lasertag/blue
	icon = 'icons/obj/guns/40k.dmi'
	icon_state = "lasgun"
	item_state = "lasgun"
	wielded_item_state = "lasgun-wielded"
	projectile_type = /obj/item/projectile/beam/lastertag/blue

/obj/item/gun/energy/lasertag/red
	icon = 'icons/obj/guns/40k.dmi'
	icon_state = "lasgun"
	item_state = "lasgun"
	wielded_item_state = "lasgun-wielded"
	projectile_type = /obj/item/projectile/beam/lastertag/red
