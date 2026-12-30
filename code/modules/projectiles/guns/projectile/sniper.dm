/obj/item/gun/projectile/heavysniper
	name = "anti-materiel rifle"
	default_quality = QUALITY_AVERAGE
	desc = "A scoped PTR-7 anti-materiel rifle with a heavy barrel and a reinforced stock."
	icon = 'icons/obj/guns/heavysniper.dmi'
	icon_state = "heavysniper"
	item_state = "heavysniper" //sort of placeholder
	w_class = ITEM_SIZE_HUGE
	force = 10
	slot_flags = SLOT_BACK
	origin_tech = list(TECH_COMBAT = 3, TECH_MATERIAL = 2, TECH_ESOTERIC = 4)
	caliber = CALIBER_SNIPER
	screen_shake = 2 //extra kickback
	handle_casings = HOLD_CASINGS
	load_method = SINGLE_CASING
	max_shells = 1
	ammo_type = /obj/item/ammo_casing/shell
	one_hand_penalty = 3
	accuracy = -2
	bulk = 2
	scoped_accuracy = 8 //increased accuracy over the LWAP because only one shot
	scope_zoom = 2
	var/bolt_open = 0
	wielded_item_state = "heavysniper-wielded" //sort of placeholder
	load_sound = 'sound/weapons/guns/interaction/rifle_load.ogg'
	fire_delay = 6
	slowdown_general = 0.05

/obj/item/gun/projectile/heavysniper/on_update_icon()
	..()
	if(bolt_open)
		icon_state = "[initial(icon_state)]-open"
	else
		icon_state = "[initial(icon_state)]"

/obj/item/gun/projectile/heavysniper/handle_post_fire(mob/user, atom/target, pointblank=0, reflex=0)
	..()
	if(user && user.skill_check(SKILL_GUNS, SKILL_EXPERIENCED))
		to_chat(user, SPAN_NOTICE("You work the bolt open with a reflexive motion, ejecting [chambered]!"))
		unload_shell()

/obj/item/gun/projectile/heavysniper/proc/unload_shell()
	if(chambered)
		if(!bolt_open)
			playsound(src.loc, 'sound/weapons/guns/interaction/rifle_boltback.ogg', 50, 1)
			bolt_open = 1
		chambered.dropInto(src.loc)
		loaded -= chambered
		chambered = null

/obj/item/gun/projectile/heavysniper/attack_self(mob/user as mob)
	bolt_open = !bolt_open
	if(bolt_open)
		if(chambered)
			to_chat(user, SPAN_NOTICE("You work the bolt open, ejecting [chambered]!"))
			unload_shell()
		else
			to_chat(user, SPAN_NOTICE("You work the bolt open."))
	else
		to_chat(user, SPAN_NOTICE("You work the bolt closed."))
		if (length(loaded))
			chambered = loaded[1]
		else
			chambered = null
		playsound(src.loc, 'sound/weapons/guns/interaction/rifle_boltforward.ogg', 50, 1)
		bolt_open = 0
	add_fingerprint(user)
	update_icon()

/obj/item/gun/projectile/heavysniper/special_check(mob/user)
	if(bolt_open)
		to_chat(user, SPAN_WARNING("You can't fire [src] while the bolt is open!"))
		return 0
	return ..()

/obj/item/gun/projectile/heavysniper/load_ammo(obj/item/A, mob/user)
	if(!bolt_open)
		return
	..()

/obj/item/gun/projectile/heavysniper/wait_for_reload(mob/user, obj/item/ammo, base_delay)
	return ..() && bolt_open

/obj/item/gun/projectile/heavysniper/unload_ammo(mob/user, allow_dump=1)
	if(!bolt_open)
		return
	..()

/obj/item/gun/projectile/heavysniper/DrawChamber()
	if (chambered)
		if (chambered.BB)
			return "◉"
		else
			return "◎"
	else
		return "🌣"

/obj/item/gun/projectile/heavysniper/boltaction
	name = "bolt action rifle"
	default_quality = QUALITY_AVERAGE
	desc = "An old bolt action rifle from some forgotten war, still commonplace among farmers and colonists as an anti-varmint rifle."
	icon = 'icons/obj/guns/boltaction.dmi'
	icon_state = "boltaction"
	item_state = "boltaction"
	w_class = ITEM_SIZE_LARGE
	origin_tech = list(TECH_COMBAT = 2)
	caliber = CALIBER_SNIPER
	ammo_type = /obj/item/ammo_casing/sniper
	load_method = SINGLE_CASING|SPEEDLOADER
	max_shells = 5
	accuracy = 4
	scope_zoom = 0
	scoped_accuracy = 0
	wielded_item_state = "boltaction-wielded"
	fire_sound = 'sound/weapons/gunshot/gunshot3.ogg'

// These barrels share ammunition with shorter-ranged weapons.
/obj/item/gun/projectile/heavysniper/agripinaa/consume_next_projectile()
	var/obj/item/projectile/shot = ..()
	if(shot)
		shot.long_range = TRUE
	return shot

/obj/item/gun/projectile/heavysniper/agripinaa
	name = "agripinaa pattern heavy sniper rifle"
	default_quality = QUALITY_AVERAGE
	desc = "A three-shot anti-materiel rifle from the forges of Agripinaa."
	icon = 'icons/obj/guns/40kproj.dmi'
	max_shells = 3
	one_hand_penalty = 2
	accuracy = 0
	fire_sound = 'sound/warhammer/gunshot/loudbolt.ogg'

/obj/item/gun/projectile/heavysniper/messian
	name = "messian thrower"
	default_quality = QUALITY_AVERAGE
	desc = "A single-shot magrail hunting rifle of Greater Messina. The nomads built the first throwers after generations spent studying Seolite relics."
	icon = 'icons/obj/guns/40kproj.dmi'
	icon_state = "musket"
	item_state = "musket"
	wielded_item_state = "musket-wielded"
	ammo_type = /obj/item/ammo_casing/xenos/bos
	one_hand_penalty = 1.5
	accuracy = 1.5
	scope_zoom = 0
	scoped_accuracy = 0
	fire_sound = 'sound/weapons/railgun.ogg'

/obj/item/gun/projectile/heavysniper/messian/consume_next_projectile()
	var/obj/item/projectile/shot = ..()
	if(shot)
		shot.long_range = TRUE
	return shot

/obj/item/gun/projectile/heavysniper/messian/on_update_icon()
	..()
	icon_state = bolt_open ? "musket-e" : "musket"

/obj/item/gun/projectile/sniper/galvanic
	name = "mark iv arkhan pattern galvanic rifle"
	default_quality = QUALITY_AVERAGE
	desc = "A semi-automatic Mechanicus rifle patterned after a Martian flintlock. Its revolving magazine feeds seven servo-electric rounds."
	icon = 'icons/obj/guns/40kproj.dmi'
	icon_state = "galvrifle"
	item_state = "musket"
	wielded_item_state = "las_musket"
	slot_flags = SLOT_BACK
	w_class = ITEM_SIZE_HUGE
	bulk = GUN_BULK_RIFLE
	caliber = CALIBER_GALVANIC
	load_method = MAGAZINE
	magazine_type = /obj/item/ammo_magazine/galvanic
	allowed_magazines = /obj/item/ammo_magazine/galvanic
	one_hand_penalty = 2.2
	accuracy = 1
	scope_zoom = 2
	scoped_accuracy = 5
	fire_delay = 4.9
	fire_sound = 'sound/warhammer/guns/misc/laser_searwall.ogg'

/obj/item/gun/projectile/sniper/galvanic/on_update_icon()
	..()
	icon_state = magazine_icon_state("", "-e")

/obj/item/gun/projectile/sniper/railrifle
	name = "tau rail rifle"
	default_quality = QUALITY_AVERAGE
	desc = "A Pathfinder support weapon. Its magnetic rails require a long recharge between shots, but drive a solid slug through heavy plate."
	icon = 'icons/obj/guns/40k.dmi'
	icon_state = "railgun"
	item_state = "railgun"
	wielded_item_state = "railgun-wielded"
	slot_flags = SLOT_BACK
	w_class = ITEM_SIZE_HUGE
	bulk = GUN_BULK_RIFLE
	caliber = CALIBER_RAILRIFLE
	load_method = MAGAZINE
	magazine_type = /obj/item/ammo_magazine/railrifle
	allowed_magazines = /obj/item/ammo_magazine/railrifle
	one_hand_penalty = 2.5
	accuracy = 1
	scope_zoom = 2
	scoped_accuracy = 6
	fire_delay = 18
	fire_sound = 'sound/weapons/railgun.ogg'

/obj/item/gun/projectile/sniper/railrifle/on_update_icon()
	..()
	icon_state = magazine_icon_state("", "-0", "-0")

/obj/item/gun/projectile/sniper/lp338
	name = "mark iv .338 stub rifle"
	default_quality = QUALITY_AVERAGE
	desc = "A long-range bolt-action rifle with a ten-round detachable magazine. Work the bolt by hand after each shot."
	icon = 'icons/obj/guns/40kproj.dmi'
	icon_state = "needler"
	item_state = "sniper_rifle"
	wielded_item_state = "heavysniper-wielded"
	slot_flags = SLOT_BACK
	w_class = ITEM_SIZE_HUGE
	bulk = GUN_BULK_RIFLE
	force = 10
	screen_shake = 1.2
	caliber = CALIBER_LP338
	load_method = MAGAZINE
	magazine_type = /obj/item/ammo_magazine/lp338
	allowed_magazines = /obj/item/ammo_magazine/lp338
	one_hand_penalty = 2.3
	accuracy = 1.4
	scope_zoom = 2.5
	scoped_accuracy = 6
	fire_delay = 6
	fire_sound = 'sound/warhammer/gunshot/loudbolt.ogg'
	var/needs_cycle = FALSE

/obj/item/gun/projectile/sniper/lp338/needler
	name = "mark ivb needler sniper rifle"
	default_quality = QUALITY_AVERAGE
	desc = "An Astartes assassination rifle adapted for five toxin-coated needles. Work the bolt by hand after each shot."
	caliber = CALIBER_NEEDLER
	magazine_type = /obj/item/ammo_magazine/needler
	allowed_magazines = /obj/item/ammo_magazine/needler
	fire_sound = 'sound/warhammer/gunshot/needler.ogg'

/obj/item/gun/projectile/sniper/lp338/on_update_icon()
	..()
	icon_state = magazine_icon_state(length(ammo_magazine?.stored_ammo) > 5 ? "10" : "5", "0")

/obj/item/gun/projectile/sniper/lp338/handle_post_fire()
	needs_cycle = TRUE
	return ..()

/obj/item/gun/projectile/sniper/lp338/special_check(mob/user)
	if(needs_cycle)
		to_chat(user, SPAN_WARNING("Work the bolt before firing again."))
		return FALSE
	return ..()

/obj/item/gun/projectile/sniper/lp338/attack_self(mob/user)
	if(!needs_cycle)
		return ..()
	needs_cycle = FALSE
	playsound(src, 'sound/weapons/guns/interaction/rifle_boltforward.ogg', 50, 1)
	to_chat(user, SPAN_NOTICE("You work the bolt on [src]."))
	add_fingerprint(user)

// Vindicare equipment. Keep out of ordinary stock and loadouts.
/obj/item/gun/projectile/sniper/exitus
	name = "exitus sniper rifle"
	default_quality = QUALITY_AVERAGE
	desc = "A suppressed precision rifle, individually fitted to an assassin of the Vindicare Temple."
	icon = 'icons/obj/guns/40kproj.dmi'
	icon_state = "slayersniper"
	item_state = "heavysniper"
	wielded_item_state = "heavysniper-wielded"
	slot_flags = SLOT_BACK
	w_class = ITEM_SIZE_HUGE
	bulk = GUN_BULK_RIFLE
	force = 10
	caliber = CALIBER_EXITUS
	load_method = MAGAZINE
	magazine_type = /obj/item/ammo_magazine/exitus
	allowed_magazines = /obj/item/ammo_magazine/exitus
	one_hand_penalty = 2.5
	accuracy = 1
	scope_zoom = 4
	scoped_accuracy = 9
	silenced = TRUE
	fire_delay = 8
	fire_sound = 'sound/warhammer/gunshot/loudbolt.ogg'

/obj/item/gun/projectile/sniper/exitus/on_update_icon()
	..()
	icon_state = magazine_icon_state()

/obj/item/gun/projectile/sniper/panther //semi-automatic only
	name = "marksman rifle"
	default_quality = QUALITY_AVERAGE
	desc = "An SD-Panther. It is a simple and durable rifle made of stamped steel manufactured by Valhalla for the Tau Navy. \
	While it lacks the burst fire of other military rifles, it's exceptionally accurate and has a powerful optic."
	icon = 'icons/obj/guns/terran_rifle.dmi'
	icon_state = "dmr"
	item_state = "dmr"
	fire_delay = 5
	origin_tech = list(TECH_COMBAT = 3, TECH_MATERIAL = 4, TECH_ESOTERIC = 3)
	w_class = ITEM_SIZE_HUGE
	force = 10
	caliber = CALIBER_AUTOGUN
	slot_flags = SLOT_BACK
	load_method = MAGAZINE
	magazine_type = /obj/item/ammo_magazine/rifle
	allowed_magazines = /obj/item/ammo_magazine/rifle
	one_hand_penalty = 4
	scoped_accuracy = 8
	scope_zoom = 1
	accuracy = 4
	bulk = GUN_BULK_RIFLE
	wielded_item_state = "dmr-wielded"
	mag_insert_sound = 'sound/weapons/guns/interaction/ltrifle_magin.ogg'
	mag_remove_sound = 'sound/weapons/guns/interaction/ltrifle_magout.ogg'
	fire_sound = 'sound/weapons/gunshot/gunshot3.ogg'

/obj/item/gun/projectile/sniper/panther/on_update_icon()
	if(ammo_magazine)
		icon_state = "dmr"
	else
		icon_state = "dmr-empty"
	..()

/obj/item/gun/projectile/sniper/garand
	name = "garand rifle"
	default_quality = QUALITY_AVERAGE
	desc = "An old semi-automatic rifle still common on the frontier. The clip rings against the action as it flies free."
	icon = 'icons/obj/guns/garand.dmi'
	icon_state = "garand"
	item_state = "garand"
	origin_tech = list(TECH_COMBAT = 2)
	w_class = ITEM_SIZE_HUGE
	force = 10
	caliber = CALIBER_AUTOGUN
	slot_flags = SLOT_BACK
	load_method = MAGAZINE
	magazine_type = /obj/item/ammo_magazine/iclipr
	allowed_magazines = /obj/item/ammo_magazine/iclipr
	auto_eject = TRUE
	auto_eject_sound = 'sound/weapons/guns/interaction/garand_magout.ogg'
	one_hand_penalty = 4
	accuracy = 2
	bulk = GUN_BULK_HEAVY_RIFLE
	wielded_item_state = "garand-wielded"
	mag_insert_sound = 'sound/weapons/guns/interaction/ltrifle_magin.ogg'
	mag_remove_sound = 'sound/weapons/guns/interaction/garand_magout.ogg'
	fire_sound = 'sound/weapons/gunshot/gunshot3.ogg'

/obj/item/gun/projectile/sniper/garand/on_update_icon()
	if(ammo_magazine && length(ammo_magazine.stored_ammo))
		icon_state = initial(icon_state)
		wielded_item_state = initial(wielded_item_state)
	else
		icon_state = "[initial(icon_state)]-empty"
		wielded_item_state = "[initial(wielded_item_state)]-empty"
	..()

/obj/item/gun/projectile/sniper/semistrip
	name = "carbine rifle"
	default_quality = QUALITY_AVERAGE
	desc = "An elderly semi-automatic carbine chambered for heavy pistol ammunition."
	icon = 'icons/obj/guns/semistrip.dmi'
	icon_state = "semistrip"
	item_state = "semistrip"
	w_class = ITEM_SIZE_HUGE
	force = 10
	origin_tech = list(TECH_COMBAT = 2)
	slot_flags = SLOT_BACK
	caliber = CALIBER_SLUG_MAGNUM
	ammo_type = /obj/item/ammo_casing/magnum
	load_method = SINGLE_CASING|SPEEDLOADER
	fire_delay = 3.3
	one_hand_penalty = 4
	max_shells = 10
	accuracy = 1
	wielded_item_state = "semistrip-wielded"
	fire_sound = 'sound/weapons/gunshot/gunshot_strong.ogg'

/obj/item/gun/projectile/sniper/semistrip/on_update_icon()
	if(ammo_magazine && length(ammo_magazine.stored_ammo))
		icon_state = initial(icon_state)
		wielded_item_state = initial(wielded_item_state)
	else
		icon_state = "[initial(icon_state)]-empty"
		wielded_item_state = "[initial(wielded_item_state)]-empty"
	..()
