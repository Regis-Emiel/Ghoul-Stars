/obj/item/gun/projectile/heavysniper/boltaction/imperial
	name = "boscelot pattern stub rifle" // Slowdown is already in heavysniper
	default_quality = QUALITY_AVERAGE
	desc = "An old Boscelot bolt-action rifle. The magazine holds eight 12mmR stub rounds."
	icon = 'icons/obj/guns/40kproj.dmi'
	icon_state = "boltaction"
	item_state = "boltaction"
	w_class = ITEM_SIZE_HUGE
	caliber = CALIBER_STUB
	ammo_type = /obj/item/ammo_casing/sniper
	load_method = SINGLE_CASING|SPEEDLOADER
	max_shells = 8
	accuracy = 1
	scope_zoom = 1
	scoped_accuracy = 2
	fire_delay = 4
	wielded_item_state = "boltaction-wielded"
	fire_sound = 'sound/warhammer/gunshot/auto5.ogg'
	slowdown_general = 0.03

/obj/item/gun/projectile/heavysniper/boltaction/imperial/on_update_icon()
	..()
	if(ammo_magazine)
		icon_state = "boltaction"
		item_state = "boltaction"
		wielded_item_state = "boltaction-wielded"
	else
		icon_state = "boltaction-e"
		item_state = "boltaction"
		wielded_item_state = "boltaction-wielded"

/obj/item/gun/projectile/heavysniper/boltaction/imperial/triangong
	name = "triangong 4-46"
	default_quality = QUALITY_AVERAGE
	desc = "A gunsmith has fitted this six-shot 12mmR stub rifle with a telescopic sight. The stock has been cut to fit a particular shoulder."
	icon_state = "boltactionsharp"
	item_state = "boltaction"
	w_class = ITEM_SIZE_HUGE
	caliber = CALIBER_STUB
	ammo_type = /obj/item/ammo_casing/sniper
	max_shells = 6
	accuracy = 0.5
	scope_zoom = 2
	scoped_accuracy = 1
	fire_delay = 3.8
	wielded_item_state = "boltaction-wielded"
	fire_sound = 'sound/warhammer/gunshot/loudbolt2.ogg'

/obj/item/gun/projectile/heavysniper/boltaction/imperial/triangong/on_update_icon()
	..()
	if(ammo_magazine)
		icon_state = "boltactionsharp"
		item_state = "boltaction"
		wielded_item_state = "boltaction-wielded"
	else
		icon_state = "boltactionsharp-e"
		item_state = "boltaction"
		wielded_item_state = "boltaction-wielded"

/obj/item/gun/projectile/heavysniper/boltaction/imperial/crucible
	name = "crucible stub rifle"
	default_quality = QUALITY_AVERAGE
	desc = "A seven-shot 12mmR bolt-action rifle. The regimental armourer has stamped the rack number deep into the butt."
	icon_state = "boltactionsharp"
	item_state = "boltaction"
	w_class = ITEM_SIZE_HUGE
	caliber = CALIBER_STUB
	ammo_type = /obj/item/ammo_casing/sniper
	max_shells = 7
	accuracy = 1
	scope_zoom = 1
	scoped_accuracy = 2
	fire_delay = 3.6
	wielded_item_state = "boltaction-wielded"
	fire_sound = 'sound/warhammer/gunshot/loudbolt2.ogg'

/obj/item/gun/projectile/heavysniper/boltaction/imperial/crucible/on_update_icon()
	..()
	if(ammo_magazine)
		icon_state = "oldglory"
		item_state = "boltaction"
		wielded_item_state = "boltaction-wielded"
	else
		icon_state = "oldglory"
		item_state = "boltaction"
		wielded_item_state = "boltaction-wielded"

/obj/item/gun/projectile/heavysniper/boltaction/imperial/thrower
	name = "xenos thrower"
	default_quality = QUALITY_AVERAGE
	desc = "A hunting weapon of xenos manufacture. A pair of magnetic rails runs the length of the stock. The feed takes two rounds."
	icon_state = "musket"
	item_state = "musket"
	w_class = ITEM_SIZE_HUGE
	force = 10
	slot_flags = SLOT_BACK|SLOT_BELT|SLOT_HOLSTER
	caliber = CALIBER_SNIPER
	screen_shake = 1
	max_shells = 2
	ammo_type = /obj/item/ammo_casing/xenos/bos
	one_hand_penalty = 1.5
	accuracy = 1.5
	fire_delay = 4.1
	wielded_item_state = "musket-wielded"
	fire_sound = 'sound/warhammer/ds/divet_fire.ogg'
	sales_price = 30

/obj/item/gun/projectile/heavysniper/boltaction/imperial/thrower/on_update_icon()
	..()
	if(ammo_magazine)
		icon_state = "musket"
		item_state = "musket"
		wielded_item_state = "musket-wielded"
	else
		icon_state = "musket-e"
		item_state = "musket"
		wielded_item_state = "musket-wielded"

/obj/item/gun/projectile/shotgun/pump/voxlegis
	name = "voxlegis"
	default_quality = QUALITY_AVERAGE
	icon = 'icons/obj/guns/40kproj.dmi'
	desc = "A six-shot 16mm shotgun favoured by the Magistratum for work in the hab blocks."
	icon_state = "voxlegisnew"
	item_state = "shotgun"
	ammo_type = /obj/item/ammo_casing/shotgun
	one_hand_penalty = 1.4
	accuracy = -0.5
	fire_delay = 3.7
	sales_price = 10
	max_shells = 6
	slowdown_general = 0.04

/obj/item/gun/projectile/shotgun/pump/voxlegis/on_update_icon()
	..()
	if(ammo_magazine)
		icon_state = "voxlegisnew"
		item_state = "shotgun"
		wielded_item_state = "shotgun-wielded"
	else
		icon_state = "voxlegisnew-e"
		item_state = "shotgun"
		wielded_item_state = "shotgun-wielded"

/obj/item/gun/projectile/shotgun/pump/voxlegis/magrave
	name = "\improper wtx belle magrave"
	default_quality = QUALITY_AVERAGE
	desc = "The last of the Belle Magraves left the works years ago. Someone has kept the action oiled and the old chequering clean."
	color = COLOR_DARK_GUNMETAL
	accuracy = 0
	fire_delay = 3.6
	sales_price = 15

/obj/item/gun/projectile/shotgun/pump/voxlegis/sawn
	name = "\improper sawn-off voxlegis"
	default_quality = QUALITY_AVERAGE
	desc = "A trench shotgun cut down to four shells. The saw has taken the foresight off with the end of the barrel."
	icon_state = "hunting-sawn"
	item_state = "sawnchester"
	slot_flags = SLOT_BELT|SLOT_HOLSTER|SLOT_BACK
	w_class = ITEM_SIZE_LARGE
	max_shells = 4
	one_hand_penalty = 0.4
	fire_delay = 3.6
	accuracy = -1
	sales_price = 8
	slowdown_general = 0.03

/obj/item/gun/projectile/shotgun/pump/voxlegis/sawn/on_update_icon()
	..()
	if(ammo_magazine)
		icon_state = "hunting-sawn"
		item_state = "sawnchester"
		wielded_item_state = "sawnchester-wielded"
	else
		icon_state = "hunting-sawn"
		item_state = "sawnchester"
		wielded_item_state = "sawnchester-wielded"

/obj/item/gun/projectile/automatic/autogun
	name = "rugged autogun"
	default_quality = QUALITY_POOR
	desc = "An underhive copy of a Guard autogun. The folding stock is bent from a single length of rod and the hinge has a good deal of play in it."
	icon_state = "machinepistol"
	item_state = "machinepistol"
	wielded_item_state = "machinepistol-wielded"
	slot_flags = SLOT_BACK|SLOT_BELT|SLOT_HOLSTER
	w_class = ITEM_SIZE_LARGE
	one_hand_penalty = 1
	accuracy = -1
	fire_delay = 3.2
	sales_price = 8
	slowdown_general = 0.03
	caliber = CALIBER_AUTOGUN
	fire_sound = 'sound/warhammer/gunshot/auto3.ogg'
	ammo_type = /obj/item/ammo_casing/autogun
	magazine_type = /obj/item/ammo_magazine/autogun
	allowed_magazines = /obj/item/ammo_magazine/autogun
	firemodes = list(
		list(mode_name="semi-automatic", burst=1, fire_delay=3.2, burst_delay=2.2, burst_accuracy=null, dispersion=null),
		list(mode_name="3-round bursts", burst=3, fire_delay=3.2, burst_delay=2.2, burst_accuracy=list(-1,-1,-2), dispersion=null)
		)

/obj/item/gun/projectile/automatic/autogun/on_update_icon()
	..()
	if(ammo_magazine)
		icon_state = "machinepistol"
		item_state = "machinepistol"
		wielded_item_state = "machinepistol-wielded"
	else
		icon_state = "machinepistol-e"
		item_state = "machinepistol-e"
		wielded_item_state = "machinepistol-wielded-e"

/obj/item/gun/projectile/automatic/autogun/a80
	name = "nachtwey a80 autogun"
	default_quality = QUALITY_AVERAGE
	desc = "Frontier gunsmiths built the Nachtwey around the action of the Mk.22. A broader stock steadies the gun in a burst."
	icon_state = "autorifle"
	item_state = "autorifle"
	wielded_item_state = "autorifle-wielded"
	slot_flags = SLOT_BACK|SLOT_BELT|SLOT_HOLSTER
	w_class = ITEM_SIZE_LARGE
	one_hand_penalty = 1
	accuracy = -0.5
	fire_delay = 3.1
	sales_price = 8
	firemodes = list(
		list(mode_name="semi-automatic", burst=1, fire_delay=3.1, burst_delay=2.1, burst_accuracy=null, dispersion=null),
		list(mode_name="3-round bursts", burst=3, fire_delay=3.1, burst_delay=2.1, burst_accuracy=list(0,-1,-1), dispersion=null)
		)

/obj/item/gun/projectile/automatic/autogun/a80/on_update_icon()
	..()
	if(ammo_magazine)
		icon_state = "autorifle"
		item_state = "autorifle"
		wielded_item_state = "autorifle-wielded"
	else
		icon_state = "autorifle-e"
		item_state = "autorifle-e"
		wielded_item_state = "autorifle-wielded-e"

/obj/item/gun/projectile/automatic/autogun/a80/bloodpact
	name = "Blood Pact A80 autogun"
	default_quality = QUALITY_AVERAGE
	icon = 'icons/map_project/port/bloodpact_a80.dmi'
	item_icons = list(
		slot_l_hand_str = 'icons/map_project/port/bloodpact_left.dmi',
		slot_r_hand_str = 'icons/map_project/port/bloodpact_right.dmi'
	)
	desc = "A Nachtwey A80 with a narrow band of dark red paint around the receiver."

/obj/item/gun/projectile/automatic/autogun/valhalla
	name = "valhallan autogun"
	default_quality = QUALITY_AVERAGE
	desc = "A Valhallan service autogun chambered in 8mm AR. There's room inside the trigger guard for a thick winter glove."
	icon_state = "auto_grim"
	item_state = "auto_grim"
	wielded_item_state = "auto_grim-wielded"
	magazine_type = /obj/item/ammo_magazine/autogun/militarum
	slot_flags = SLOT_BACK|SLOT_BELT|SLOT_HOLSTER
	w_class = ITEM_SIZE_LARGE
	one_hand_penalty = 1
	accuracy = 0
	fire_delay = 3.1
	sales_price = 8
	firemodes = list(
		list(mode_name="semi-automatic", burst=1, fire_delay=3.1, burst_delay=2.1, burst_accuracy=null, dispersion=null),
		list(mode_name="3-round bursts", burst=3, fire_delay=3.1, burst_delay=2.1, burst_accuracy=list(0,-1,-1), dispersion=null)
		)

/obj/item/gun/projectile/automatic/autogun/valhalla/on_update_icon()
	..()
	icon_state = magazine_icon_state(empty_suffix = "")
	item_state = initial(item_state)
	wielded_item_state = initial(wielded_item_state)

/obj/item/gun/projectile/automatic/autogun/krieg
	name = "krieg autogun"
	default_quality = QUALITY_AVERAGE
	desc = "A slow-firing Krieg autogun with a heavy breech to take the 10mm AR cartridge."
	icon_state = "kriegstubber"
	item_state = "auto_grim"
	wielded_item_state = "auto_grim-wielded"
	ammo_type = /obj/item/ammo_casing/heavy
	magazine_type = /obj/item/ammo_magazine/heavy/ap
	allowed_magazines = /obj/item/ammo_magazine/heavy
	caliber = CALIBER_AUTOHEAVY
	slot_flags = SLOT_BACK|SLOT_BELT|SLOT_HOLSTER
	w_class = ITEM_SIZE_HUGE
	one_hand_penalty = 1
	accuracy = 0
	fire_delay = 3.5
	sales_price = 8
	slowdown_general = 0.045
	firemodes = list(
		list(mode_name="semi-automatic", burst=1, fire_delay=3.5, burst_delay=2.1, burst_accuracy=null, dispersion=null), // Lower burst time since 2 shot.
		list(mode_name="2-round bursts", burst=2, fire_delay=3.5, burst_delay=2.1, burst_accuracy=list(0,-1), dispersion=null)
		)

/obj/item/gun/projectile/automatic/autogun/krieg/on_update_icon()
	..()
	icon_state = magazine_icon_state(empty_suffix = "")
	item_state = initial(item_state)
	wielded_item_state = initial(wielded_item_state)

/obj/item/gun/projectile/automatic/slugrifle
	name = "aegis pattern rifle"
	default_quality = QUALITY_AVERAGE
	desc = "A semi-automatic rifle built around the heavy 10mm AR round. It takes the same magazines as the Krieg autogun."
	icon_state = "R84"
	item_state = "R84"
	wielded_item_state = "R84"
	slot_flags = SLOT_BACK
	w_class = ITEM_SIZE_HUGE
	fire_sound = 'sound/warhammer/guns/fire/ltrifle_fire.ogg'
	mag_remove_sound = 'sound/warhammer/guns/interact/arm_magout.ogg'
	mag_insert_sound = 'sound/warhammer/guns/interact/arm_magin.ogg'
	fire_delay = 3.5
	burst = 1
	one_hand_penalty = 2
	accuracy = 1
	sales_price = 16
	slowdown_general = 0.045
	caliber = CALIBER_AUTOHEAVY
	ammo_type = /obj/item/ammo_casing/heavy
	magazine_type = /obj/item/ammo_magazine/heavy/ap
	allowed_magazines = /obj/item/ammo_magazine/heavy

/obj/item/gun/projectile/automatic/slugrifle/on_update_icon()
	..()
	icon_state = magazine_icon_state(empty_suffix = "")

/obj/item/gun/projectile/automatic/slugrifle/scipio
	name = "scipio pattern rifle"
	default_quality = QUALITY_AVERAGE
	desc = "A small-bore farm rifle with a telescopic sight. The Scipio takes cheap 7mm pistol ammunition, a considerable virtue on an agri-world."
	icon_state = "scopecommando"
	item_state = "battlerifle"
	wielded_item_state = "battlerifle-wielded"
	slot_flags = SLOT_BACK|SLOT_BELT|SLOT_HOLSTER
	w_class = ITEM_SIZE_LARGE
	fire_sound = 'sound/warhammer/guns/fire/combatrifle_fire.ogg'
	mag_remove_sound = 'sound/warhammer/guns/interact/combatrifle_magout.ogg'
	mag_insert_sound = 'sound/warhammer/guns/interact/combatrifle_magin.ogg'
	fire_delay = 3.1
	burst = 1
	one_hand_penalty = 1.6
	accuracy = 1.5
	sales_price = 16
	scope_zoom = 2
	scoped_accuracy = 2
	caliber = CALIBER_SLUG_SMALL
	ammo_type = /obj/item/ammo_casing/pistol/tech
	magazine_type = /obj/item/ammo_magazine/pistol/small/ap
	allowed_magazines = /obj/item/ammo_magazine/pistol/small
	slowdown_general = 0.03

/obj/item/gun/projectile/automatic/slugrifle/scipio/on_update_icon()
	..()
	icon_state = ammo_magazine ? "scopecommando" : "scopecommando-e"
	wielded_item_state = ammo_magazine ? "battlerifle-wielded" : "battlerifle-wielded-empty"

/obj/item/gun/projectile/automatic/slugrifle/agri
	name = "agripinaa slug rifle"
	default_quality = QUALITY_AVERAGE
	desc = "A frontier rifle from the forges of Agripinaa. The long barrel gives a good account of the heavy 15mm pistol round."
	icon_state = "agripinaa"
	item_state = "agripinaa"
	wielded_item_state = "agripinaa"
	slot_flags = SLOT_BACK|SLOT_BELT|SLOT_HOLSTER
	w_class = ITEM_SIZE_HUGE
	fire_sound = 'sound/warhammer/guns/fire/revolver_fire.ogg'
	fire_delay = 3.2
	burst = 1
	one_hand_penalty = 1.6
	accuracy = 1.5
	sales_price = 16
	scope_zoom = 2
	scoped_accuracy = 2
	caliber = CALIBER_SLUG_MAGNUM
	ammo_type = /obj/item/ammo_casing/magnum
	magazine_type = /obj/item/ammo_magazine/magnum
	allowed_magazines = /obj/item/ammo_magazine/magnum
	slowdown_general = 0.04

/obj/item/gun/projectile/automatic/slugrifle/agri/on_update_icon()
	..()
	icon_state = magazine_icon_state(removed_suffix = "_e")
	set_magazine_hands(ammo_magazine ? initial(item_state) : "agripinaa_e")

// These rifles use the same sprite in both grips.
/obj/item/gun/projectile/automatic/proc/set_magazine_hands(state)
	var/changed = item_state != state
	item_state = state
	wielded_item_state = state
	if(changed)
		update_held_icon()

/obj/item/gun/projectile/automatic/autogun/stubber
	name = "heavy stubber"
	default_quality = QUALITY_AVERAGE
	desc = "A belt-fed heavy stubber with a carrying handle and a perforated barrel jacket. It takes 58-round autogun boxes."
	icon_state = "hmg"
	slot_flags = SLOT_BACK
	item_state = "hmg"
	wielded_item_state = "hmg-wielded"
	w_class = ITEM_SIZE_GARGANTUAN
	one_hand_penalty = 2
	accuracy = 0
	fire_delay = 3.2
	sales_price = 20
	caliber = CALIBER_AUTOGUN
	fire_sound = 'sound/warhammer/gunshot/auto3.ogg'
	ammo_type = /obj/item/ammo_casing/autogun/militarum
	magazine_type = /obj/item/ammo_magazine/autogunheavy
	allowed_magazines = /obj/item/ammo_magazine/autogunheavy
	slowdown_general = 0.05
	firemodes = list(
		list(mode_name="semi-automatic", burst=1, fire_delay=3.2, burst_delay=2.2, burst_accuracy=null, dispersion=null),
		list(mode_name="4-round bursts", burst=4, fire_delay=3.2, burst_delay=2.2, burst_accuracy=list(0,-1,-2), dispersion=null)
		)

/obj/item/gun/projectile/automatic/autogun/stubber/on_update_icon()
	..()
	icon_state = magazine_icon_state("", "")
	item_state = ammo_magazine ? "hmg" : "hmg-e"
	wielded_item_state = ammo_magazine ? "hmg-wielded" : "hmg-wielded-e"

/obj/item/gun/projectile/automatic/autogun/stubber/cognis
	name = "cognis pattern heavy stubber"
	default_quality = QUALITY_AVERAGE
	desc = "A belt-fed stubber fitted with a Mechanicus sighting assembly. The mount is graduated in minute divisions."
	icon_state = "cognisLMG"
	slot_flags = SLOT_BACK
	w_class = ITEM_SIZE_GARGANTUAN
	one_hand_penalty = 2.2
	accuracy = 0.5
	fire_delay = 3.1
	sales_price = 25
	caliber = CALIBER_AUTOGUN
	fire_sound = 'sound/warhammer/gunshot/auto3.ogg'
	ammo_type = /obj/item/ammo_casing/autogun/militarum
	magazine_type = /obj/item/ammo_magazine/autogunheavy/ap
	allowed_magazines = /obj/item/ammo_magazine/autogunheavy
	firemodes = list(
		list(mode_name="semi-automatic", burst=1, fire_delay=3.1, burst_delay=2.1, burst_accuracy=null, dispersion=null),
		list(mode_name="2-round bursts", burst=2, fire_delay=3.1, burst_delay=2.1, burst_accuracy=list(0,0), dispersion=null),
		list(mode_name="4-round bursts", burst=4, fire_delay=3.1, burst_delay=2.1, burst_accuracy=list(0,0,-1,-2), dispersion=null)
		)

/obj/item/gun/projectile/automatic/boltrifle
	name = "godwyn boltgun"
	default_quality = QUALITY_AVERAGE
	desc = "A .95 calibre boltgun in the blue of the Ultramarines. The grip and trigger are spaced for a gauntlet of power armour."
	icon_state = "ultrabolter"
	item_state = "hbolter"
	wielded_item_state = "hbolter"
	w_class = ITEM_SIZE_GARGANTUAN
	force = 30
	slot_flags = SLOT_BACK
	caliber = CALIBER_BOLT_ASTARTES
	origin_tech = list(TECH_COMBAT = 3, TECH_MATERIAL = 2, TECH_ILLEGAL = 2)
	ammo_type = /obj/item/ammo_casing/bolter/astartes
	load_method = MAGAZINE
	magazine_type = /obj/item/ammo_magazine/bolt_rifle_magazine_astartes
	allowed_magazines = /obj/item/ammo_magazine/bolt_rifle_magazine_astartes
	fire_sound = "bolt_astartes"
	mag_remove_sound = 'sound/warhammer/guns/interact/ltrifle_magout.ogg'
	mag_insert_sound = 'sound/warhammer/guns/interact/ltrifle_magin.ogg'
	load_sound = 'sound/warhammer/guns/interact/ltrifle_cock.ogg'
	fire_delay = 3.7
	one_hand_penalty = 2
	accuracy = -1.5
	sales_price = 60
	slowdown_general = 0.075
	str_requirement = 1

	firemodes = list(
		list(mode_name="semi-automatic", burst=1, fire_delay=3.7, burst_delay=2.7, burst_accuracy=null, dispersion=null),
		list(mode_name="3-round bursts", burst=3, fire_delay=3.7, burst_delay=2.7, burst_accuracy=list(-1,-2,-2), dispersion=null)
		)

/obj/item/gun/projectile/automatic/boltrifle/on_update_icon()
	..()
	update_bolter_appearance()

/obj/item/gun/projectile/automatic/boltrifle/proc/update_bolter_appearance()
	icon_state = magazine_icon_state("-30", "-30-e")
	set_magazine_hands(ammo_magazine ? initial(item_state) : "hbolter-e")

/obj/item/gun/projectile/automatic/boltrifle/raven
	name = "godwyn mark vb pattern boltgun"
	default_quality = QUALITY_AVERAGE
	desc = "A .95 calibre Godwyn bolter in the black livery of the Raven Guard. Even the bright metal of the barrel has been dulled."
	icon_state = "ravenbolter"

/obj/item/gun/projectile/automatic/boltrifle/sally
	name = "godwyn mark vb pattern boltgun"
	default_quality = QUALITY_AVERAGE
	desc = "A .95 calibre Godwyn bolter in Salamanders green. Fine scale work runs along the casing."
	icon_state = "sallybolter"

/obj/item/gun/projectile/automatic/boltrifle/bang
	name = "baal mark vb pattern boltgun"
	default_quality = QUALITY_AVERAGE
	desc = "A .95 calibre bolter in the red of the Blood Angels. The armourer has picked out a winged drop of blood on the casing."
	icon_state = "bangbolter"

/obj/item/gun/projectile/automatic/boltrifle/lockebolter
	name = "locke pattern boltgun"
	default_quality = QUALITY_AVERAGE
	fire_sound = "bolt_rifle"
	desc = "A .75 calibre bolter made for the Adeptus Arbites. A few find their way into the hands of Guard officers and commissars."
	icon_state = "lockebolter"
	item_state = "bolter"
	wielded_item_state = "bolter"
	w_class = ITEM_SIZE_HUGE
	force = 15
	slot_flags = SLOT_BACK
	origin_tech = list(TECH_COMBAT = 3, TECH_MATERIAL = 1, TECH_ILLEGAL = 2)
	load_method = MAGAZINE
	one_hand_penalty = 1.7
	caliber = CALIBER_BOLT
	ammo_type = /obj/item/ammo_casing/bolter
	magazine_type = /obj/item/ammo_magazine/bolt_rifle_magazine
	allowed_magazines = /obj/item/ammo_magazine/bolt_rifle_magazine
	fire_delay = 3.6
	burst = 1
	accuracy = -1.25
	sales_price = 60
	slowdown_general = 0.05
	str_requirement = 0
	firemodes = list(
		list(mode_name="semi-automatic", burst=1, fire_delay=3.8, burst_delay=2.8, burst_accuracy=null, dispersion=null),
		list(mode_name="3-round bursts", burst=3, fire_delay=3.8, burst_delay=2.8, burst_accuracy=list(-1,-2,-2), dispersion=null)
		)

/obj/item/gun/projectile/automatic/boltrifle/lockebolter/update_bolter_appearance()
	icon_state = magazine_icon_state("-30", "-30-e")

/obj/item/gun/projectile/automatic/boltrifle/lockebolter/drusian
	name = "drusian pattern boltgun"
	default_quality = QUALITY_AVERAGE
	desc = "A finely fitted .75 calibre variant of the Locke. The inspection marks of the Martian priesthood cover the underside of the receiver."
	icon_state = "lockebolter"
	one_hand_penalty = 1.3
	fire_delay = 3.5
	accuracy = -1
	sales_price = 75
	firemodes = list(
		list(mode_name="semi-automatic", burst=1, fire_delay=3.5, burst_delay=2.5, burst_accuracy=null, dispersion=null),
		list(mode_name="3-round bursts", burst=3, fire_delay=3.5, burst_delay=2.5, burst_accuracy=list(-1,-1,-2), dispersion=null)
		)

/obj/item/gun/projectile/automatic/boltrifle/lockebolter/sister
	name = "godwyn-de'az pattern boltgun"
	default_quality = QUALITY_AVERAGE
	desc = "The Orders Militant of the Adepta Sororitas have carried the Godwyn-De'az for millennia. This .75 calibre bolter bears the fleur-de-lys of the Sisterhood."
	icon_state = "sisterbolter"
	color = COLOR_DARK_GUNMETAL
	one_hand_penalty = 1
	slot_flags = SLOT_BACK|SLOT_BELT|SLOT_HOLSTER
	fire_delay = 3.4 // Faster firing compared to Drusian, but less accurate. Designed for one handed use while wielding a chainsword.
	accuracy = -1
	sales_price = 75
	firemodes = list(
		list(mode_name="semi-automatic", burst=1, fire_delay=3.4, burst_delay=2.4, burst_accuracy=null, dispersion=null),
		list(mode_name="3-round bursts", burst=3, fire_delay=3.4, burst_delay=2.4, burst_accuracy=list(-1,-1,-2), dispersion=null)
		)

/obj/item/gun/projectile/automatic/boltrifle/lockebolter/sister/update_bolter_appearance()
	icon_state = magazine_icon_state(empty_suffix = "")

/obj/item/gun/projectile/automatic/boltrifle/belt
	name = "legion bolt rifle"
	default_quality = QUALITY_AVERAGE
	fire_sound = "bolt_heavy"
	desc = "A 34 mm relic of the Legiones Astartes. The links run straight up from a steel box under the breech. A gauntlet could fit through the trigger guard."
	icon = 'icons/map_project/port/bolt_patterns.dmi'
	icon_state = "legion"
	caliber = CALIBER_BOLT_HEAVY
	ammo_type = /obj/item/ammo_casing/bolter/astartes/heavy
	magazine_type = /obj/item/ammo_magazine/bolt_belt
	allowed_magazines = /obj/item/ammo_magazine/bolt_belt
	can_special_reload = FALSE
	bulk = GUN_BULK_HEAVY_RIFLE
	oversized_grip = TRUE
	one_hand_penalty = 7
	accuracy = 0
	screen_shake = 2
	recoil_recovery = 13
	move_delay = 4
	slowdown_general = 0.13
	fire_delay = 8
	burst = 1
	can_autofire = FALSE
	firemodes = list(list(mode_name = "semi-automatic", burst = 1, fire_delay = null))

/obj/item/gun/projectile/automatic/boltrifle/belt/human
	name = "crusade pattern bolt rifle"
	default_quality = QUALITY_AVERAGE
	fire_sound = "bolt_astartes"
	desc = "A .95 calibre belt-fed rifle with a cut-down grip and a thick pad of vulcanised rubber at the shoulder. The armourer has stamped SINGLE on the old selector plate."
	icon_state = "crusade"
	caliber = CALIBER_BOLT_ASTARTES
	ammo_type = /obj/item/ammo_casing/bolter/astartes
	magazine_type = /obj/item/ammo_magazine/bolt_belt/human
	allowed_magazines = /obj/item/ammo_magazine/bolt_belt/human
	w_class = ITEM_SIZE_HUGE
	str_requirement = 0
	oversized_grip = FALSE
	force = 19
	one_hand_penalty = 6
	accuracy = -0.25
	recoil_recovery = 12
	slowdown_general = 0.10
	fire_delay = 7

/obj/item/gun/projectile/automatic/boltrifle/carbine
	name = "godwyn bolt carbine"
	default_quality = QUALITY_AVERAGE
	desc = "A short .95 calibre boltgun in Ultramarines blue. Two fingers' breadth of shroud separate the forward grip from the muzzle."
	icon = 'icons/map_project/port/bolt_patterns.dmi'
	icon_state = "legioncarbine"
	item_state = "stormbolter"
	wielded_item_state = "stormbolter"
	w_class = ITEM_SIZE_HUGE
	force = 21
	one_hand_penalty = 0.8
	accuracy = -1.9
	recoil_recovery = 6
	slowdown_general = 0.035
	firemodes = list(
		list(mode_name = "semi-automatic", burst = 1, fire_delay = null, burst_delay = 2.7),
		list(mode_name = "3-round bursts", burst = 3, fire_delay = null, burst_delay = 2.7, burst_accuracy = list(-1,-2,-3), dispersion = list(0,0.25,0.5))
	)

/obj/item/gun/projectile/automatic/boltrifle/carbine/update_bolter_appearance()
	icon_state = magazine_icon_state("-30", "-30-e")

/obj/item/gun/projectile/automatic/boltrifle/lockebolter/carbine
	name = "locke bolt carbine"
	default_quality = QUALITY_AVERAGE
	desc = "A .75 calibre boltgun cut short for boarding work. The magazine is the same one issued with the long Locke, much to the relief of the quartermaster."
	icon = 'icons/map_project/port/bolt_patterns.dmi'
	icon_state = "crusadecarbine"
	w_class = ITEM_SIZE_LARGE
	slot_flags = SLOT_BACK|SLOT_BELT
	force = 12
	one_hand_penalty = 0.6
	accuracy = -1.65
	recoil_recovery = 6
	slowdown_general = 0.02
	fire_delay = 3.8
	firemodes = list(
		list(mode_name = "semi-automatic", burst = 1, fire_delay = null, burst_delay = 2.8),
		list(mode_name = "3-round bursts", burst = 3, fire_delay = null, burst_delay = 2.8, burst_accuracy = list(-1,-2,-3), dispersion = list(0,0.25,0.5))
	)

// Mechanicus

/obj/item/gun/projectile/automatic/radcarbine
	name = "radium carbine"
	default_quality = QUALITY_AVERAGE
	desc = "A Skitarii carbine with a heavily shielded magazine well. Its ammunition is dangerously radioactive."
	icon = 'icons/obj/guns/40k.dmi'
	icon_state = "emitter_carbine"
	item_state = "laer"
	wielded_item_state = "laer"
	fire_sound = 'sound/warhammer/ds/jav_fire.ogg'
	caliber = "rad"
	one_hand_penalty = 1.5
	accuracy = 0
	fire_delay = 3.2
	slot_flags = SLOT_BACK|SLOT_BELT|SLOT_HOLSTER
	magazine_type = /obj/item/ammo_magazine/radcarbine
	allowed_magazines = /obj/item/ammo_magazine/radcarbine
	firemodes = list()
	w_class = ITEM_SIZE_HUGE

/obj/item/gun/projectile/automatic/radcarbine/update_icon()
	..()
	icon_state = ammo_magazine ? "emitter_carbine" : "emitter_carbine-e"

/obj/item/gun/projectile/automatic/radcarbine/radpistol
	name = "radium pistol"
	default_quality = QUALITY_AVERAGE
	desc = "A radium sidearm carried by Skitarii Alphas. A radiation warning is stamped into the magazine housing."
	icon = 'icons/obj/guns/40k.dmi'
	icon_state = "teslar"
	item_state = "pulse_pistol"
	wielded_item_state = null
	fire_sound = 'sound/warhammer/ds/jav_fire.ogg'
	caliber = "rad"
	one_hand_penalty = 1
	accuracy = -0.5
	fire_delay = 2.9
	slowdown_general = 0
	slot_flags = SLOT_BELT|SLOT_HOLSTER|SLOT_BACK
	magazine_type = /obj/item/ammo_magazine/radcarbine/radpistol
	allowed_magazines = /obj/item/ammo_magazine/radcarbine/radpistol
	firemodes = list()
	w_class = ITEM_SIZE_LARGE

/obj/item/gun/projectile/automatic/radcarbine/radpistol/update_icon()
	..()
	icon_state = ammo_magazine ? "teslar" : "teslar0"

// XENOS

/obj/item/gun/projectile/automatic/gaussrifle
	name = "Seolite ChemRail"
	default_quality = QUALITY_AVERAGE
	desc = "A heavy railgun with a hollow stock and three brass vents above the forward grip."
	icon = 'icons/map_project/port/seolite_chemrail.dmi'
	icon_state = "chemrail"
	item_state = "chemrail"
	item_icons = list(
		slot_l_hand_str = 'icons/map_project/port/seolite_chemrail.dmi',
		slot_r_hand_str = 'icons/map_project/port/seolite_chemrail.dmi',
		slot_back_str = 'icons/map_project/port/seolite_chemrail.dmi'
	)
	item_state_slots = list(slot_l_hand_str = "left", slot_r_hand_str = "right", slot_back_str = "back")
	wielded_item_state = "braced"
	fire_sound = 'sound/weapons/railgun.ogg'
	caliber = "pmag"
	one_hand_penalty = 3.5
	burst = 3
	burst_delay = 1
	burst_accuracy = list(0, 0, 0)
	dispersion = list(0, 0, 0)
	accuracy = 1
	firemodes = list()
	slot_flags = SLOT_BACK
	magazine_type = /obj/item/ammo_magazine/pulsemag
	allowed_magazines = /obj/item/ammo_magazine/pulsemag
	w_class = ITEM_SIZE_GARGANTUAN
	slowdown_general = 0.07
	var/cool_until = 0
	var/list/burst_impacts

/obj/item/gun/projectile/automatic/gaussrifle/process_accuracy(obj/projectile, mob/living/user, atom/target, burst, held_twohanded)
	. = ..()
	var/obj/item/projectile/bullet/rifle/pmag/round = projectile
	if(istype(round))
		if(burst == 1)
			burst_impacts = list()
		round.burst_impacts = burst_impacts

/obj/item/gun/projectile/automatic/gaussrifle/special_check(mob/user)
	if(world.time < cool_until)
		to_chat(user, SPAN_WARNING("\The [src] is still too hot to fire."))
		return FALSE
	return ..()

/obj/item/gun/projectile/automatic/gaussrifle/handle_post_fire()
	. = ..()
	// A short magazine or an interrupted burst still heats the rails.
	if(world.time >= cool_until)
		addtimer(new Callback(src, PROC_REF(overheat_alarm)), (burst - 1) * burst_delay + 1)
	cool_until = world.time + 15 SECONDS

/obj/item/gun/projectile/automatic/gaussrifle/proc/overheat_alarm()
	playsound(src, 'sound/machines/warning-buzzer.ogg', 65)
	visible_message(SPAN_WARNING("\The [src] sounds an overheat alarm."))

/obj/item/gun/projectile/ripper
	name = "ogryn ripper gun"
	quality_profile = QUALITY_MELEE | QUALITY_RECOIL | QUALITY_SPREAD
	default_quality = QUALITY_AVERAGE
	desc = "A drum-fed automatic shotgun with a reinforced stock. A burst limiter cuts the feed after five shells."
	icon = 'icons/obj/guns/40kproj.dmi'
	icon_state = "autoshotty"
	item_state = "autoshotty"
	wielded_item_state = "autoshotty-wielded"
	w_class = ITEM_SIZE_GARGANTUAN
	slot_flags = SLOT_BACK
	force = 25
	oversized_grip = TRUE
	one_hand_penalty = 5
	load_method = MAGAZINE
	caliber = CALIBER_RIPPER
	ammo_type = /obj/item/ammo_casing/ripper
	magazine_type = /obj/item/ammo_magazine/ripper
	allowed_magazines = /obj/item/ammo_magazine/ripper
	fire_sound = 'sound/weapons/gunshot/shotgun.ogg'
	screen_shake = 2
	fire_delay = 6
	burst_delay = 1
	burst = 5
	accuracy = -2
	burst_accuracy = list(0, 0, -1, -1, -2)
	dispersion = list(0.45, 0.7, 1, 1.3, 1.6)

/obj/item/gun/projectile/ripper/on_update_icon()
	..()
	icon_state = initial(icon_state)
	if(!ammo_magazine)
		icon_state += "-e"
	else if(!length(ammo_magazine.stored_ammo))
		icon_state += "-0"

/obj/item/gun/projectile/shoota
	name = "shoota"
	default_quality = QUALITY_AVERAGE
	desc = "A slab-sided automatic rifle fed from a deep box magazine. The rear sight is a notch in a weld."
	icon = 'icons/obj/guns/40kproj.dmi'
	icon_state = "shoota"
	item_state = "autorifle"
	wielded_item_state = "autorifle-wielded"
	w_class = ITEM_SIZE_HUGE
	slot_flags = SLOT_BACK
	force = 17
	oversized_grip = TRUE
	one_hand_penalty = 4
	load_method = MAGAZINE
	caliber = CALIBER_SHOOTA
	ammo_type = /obj/item/ammo_casing/ork/shoota
	magazine_type = /obj/item/ammo_magazine/ork/shoota
	allowed_magazines = /obj/item/ammo_magazine/ork/shoota
	fire_delay = 4
	burst_delay = 1
	burst = 4
	accuracy = -2
	burst_accuracy = list(0, -1, -1, -2)
	dispersion = list(0.35, 0.6, 0.9, 1.2)

/obj/item/gun/projectile/shoota/on_update_icon()
	..()
	icon_state = magazine_icon_state()

/obj/item/gun/projectile/shoota/bladed
	name = "bladed shoota"
	default_quality = QUALITY_AVERAGE
	desc = "Someone's bolted a cleaver under the barrel. There's still a bit of the chopping block stuck to it."
	icon_state = "shootabayo"
	force = 32
	sharp = TRUE
	edge = TRUE
	armor_penetration = 8
	accuracy = -3

/obj/item/gun/projectile/shoota/kustom
	name = "kustom shoota"
	default_quality = QUALITY_AVERAGE
	desc = "The stock's been sawn short. A fistful of mismatched cogs in the feed makes it fire in bursts."
	icon_state = "shootakustom"
	burst = 3
	accuracy = -1
	dispersion = list(0.25, 0.4, 0.6)

/obj/item/gun/projectile/shoota/big
	name = "big shoota"
	default_quality = QUALITY_AVERAGE
	caliber = CALIBER_BIG_SHOOTA
	ammo_type = /obj/item/ammo_casing/ork/big_shoota
	magazine_type = /obj/item/ammo_magazine/ork/big_shoota
	allowed_magazines = /obj/item/ammo_magazine/ork/big_shoota
	desc = "Both grips are wrapped in oily rag. The barrel jacket is blue from end to end."
	icon_state = "shootabig"
	item_state = "hmg"
	wielded_item_state = "hmg-wielded"
	w_class = ITEM_SIZE_GARGANTUAN
	one_hand_penalty = 6
	burst = 8
	fire_delay = 6
	screen_shake = 2
	dispersion = list(0.5, 0.7, 1, 1.2, 1.4, 1.6)

/obj/item/gun/projectile/shoota/furtha
	name = "furtha shoota"
	default_quality = QUALITY_AVERAGE
	desc = "An unusually long shoota. Someone's hammered the front sight sideways to get it shooting straight."
	icon_state = "shootafurtha"
	burst = 2
	fire_delay = 5
	accuracy = 0
	dispersion = list(0.15, 0.35)

/obj/item/gun/projectile/slugga
	name = "slugga"
	default_quality = QUALITY_AVERAGE
	desc = "A squat Ork pistol. You could get three fingers through the trigger guard."
	icon = 'icons/obj/guns/40kproj.dmi'
	icon_state = "slugga"
	item_state = "slugga"
	item_icons = list(
		slot_l_hand_str = 'icons/cadia-sprites/migrated2/items_lefthand.dmi',
		slot_r_hand_str = 'icons/cadia-sprites/migrated2/items_righthand.dmi'
	)
	slot_flags = SLOT_BELT
	w_class = ITEM_SIZE_LARGE
	force = 15
	oversized_grip = TRUE
	load_method = MAGAZINE
	caliber = CALIBER_SLUGGA
	ammo_type = /obj/item/ammo_casing/ork
	magazine_type = /obj/item/ammo_magazine/ork/slugga
	allowed_magazines = /obj/item/ammo_magazine/ork/slugga
	fire_delay = 3
	accuracy = -2
	dispersion = list(0.6)

/obj/item/gun/projectile/slugga/on_update_icon()
	..()
	icon_state = ammo_magazine ? "slugga" : "slugga-e"
