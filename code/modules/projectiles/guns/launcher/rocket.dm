/obj/item/gun/launcher/rocket
	name = "rocket launcher"
	default_quality = QUALITY_AVERAGE
	desc = "MAGGOT."
	icon_state = "rocket"
	item_state = "rocket"
	w_class = ITEM_SIZE_HUGE
	throw_speed = 2
	throw_range = 10
	force = 5.0
	obj_flags =  OBJ_FLAG_CONDUCTIBLE
	slot_flags = 0
	origin_tech = list(TECH_COMBAT = 3, TECH_MATERIAL = 3)
	fire_sound = 'sound/effects/bang.ogg'
	combustion = 1

	release_force = 15
	throw_distance = 30
	var/max_rockets = 1
	var/obj/item/ammo_casing/rocket/round_type = /obj/item/ammo_casing/rocket
	var/list/rockets = list()

/obj/item/gun/launcher/rocket/examine(mob/user, distance)
	. = ..()
	if(distance <= 2)
		to_chat(user, SPAN_NOTICE("[length(rockets)] / [max_rockets] rockets."))


/obj/item/gun/launcher/rocket/use_tool(obj/item/tool, mob/user, list/click_params)
	// Rocket - Load ammo
	if (istype(tool, /obj/item/ammo_casing/rocket))
		var/obj/item/ammo_casing/rocket/round = tool
		if(round.type != round_type || !round.BB)
			USE_FEEDBACK_FAILURE("You need a live [initial(round_type.name)].")
			return TRUE
		if (length(rockets) >= max_rockets)
			USE_FEEDBACK_FAILURE("\The [src] is full.")
			return TRUE
		if (!user.unEquip(tool, src))
			FEEDBACK_UNEQUIP_FAILURE(user, tool)
			return TRUE
		rockets += tool
		update_icon()
		playsound(src, 'sound/effects/cannon_load.ogg', 50, 3)
		user.visible_message(
			SPAN_NOTICE("\The [user] loads \a [src] with \a [tool]."),
			SPAN_NOTICE("You load \the [src] with \the [tool].")
		)
		if (max_rockets > 1)
			to_chat(user, SPAN_INFO("\The [src] now has [length(rockets)]/[max_rockets] rocket\s loaded."))
		return TRUE

	return ..()


/obj/item/gun/launcher/rocket/consume_next_projectile()
	if(length(rockets))
		var/obj/item/ammo_casing/rocket/I = rockets[1]
		var/obj/item/missile/M = new (src)
		M.primed = 1
		rockets -= I
		return M
	return null

/obj/item/gun/launcher/rocket/handle_post_fire(mob/user, atom/target)
	log_and_message_admins("fired a rocket from a rocket launcher ([src.name]) at [target].", user)
	..()

/obj/item/gun/launcher/rocket/krak
	name = "krak missile launcher"
	default_quality = QUALITY_AVERAGE
	desc = "A shoulder-fired anti-tank launcher with a single loading tube and an optical sight."
	icon = 'icons/obj/weapons/gun/other.dmi'
	icon_state = "rcl_rifle"
	slot_flags = SLOT_BACK
	w_class = ITEM_SIZE_HUGE
	fire_sound = 'sound/warhammer/gunshot/krak_launch.ogg'
	fire_sound_text = "a missile launch"
	one_hand_penalty = 6
	round_type = /obj/item/ammo_casing/rocket/krak

/obj/item/gun/launcher/rocket/krak/on_update_icon()
	icon_state = length(rockets) ? "rcl_rifle" : "rcl_rifle-e"
	..()

/obj/item/gun/launcher/rocket/krak/consume_next_projectile()
	if(!length(rockets))
		return
	var/obj/item/ammo_casing/rocket/krak/round = rockets[1]
	rockets.Cut(1, 2)
	update_icon()
	if(QDELETED(round) || round.loc != src)
		return
	var/obj/item/projectile/krak/missile = round.expend()
	missile?.forceMove(src)
	qdel(round)
	return missile

/obj/item/gun/launcher/rocket/krak/handle_post_fire(mob/user, atom/target)
	. = ..()
	var/turf/site = get_turf(user)
	var/rear = get_dir(target, user)
	if(!site || !rear)
		return
	var/turf/exhaust = get_step(site, rear)
	if(!exhaust || exhaust.density || (SSair.air_blocked(site, exhaust) & AIR_BLOCKED))
		exhaust = site
	var/datum/effect/smoke_spread/smoke = new
	smoke.set_up(1, 0, exhaust, rear)
	smoke.start()

/obj/item/ammo_casing/rocket/krak
	name = "krak missile"
	desc = "An anti-armour missile with a shaped charge in the nose."
	icon = 'icons/map_project/port/krak.dmi'
	icon_state = "at_rocket"
	w_class = ITEM_SIZE_NORMAL
	slot_flags = null
	randpixel = 0
	leaves_residue = FALSE
	projectile_type = /obj/item/projectile/krak

/obj/item/projectile/krak
	name = "krak missile"
	icon = 'icons/map_project/port/krak.dmi'
	icon_state = "flight"
	damage = 160
	armor_penetration = 75
	life_span = 30
	step_delay = 1

/obj/item/projectile/krak/get_structure_damage(atom/target)
	return damage * 4

/obj/item/projectile/krak/on_impact(atom/A)
	..()
	// The shaped charge does its work on the direct hit.
	explosion(get_turf(A), 1, EX_ACT_LIGHT, z_transfer = 0)


/obj/item/gun/launcher/rocket/ork
	name = "ork rokit launcha"
	default_quality = QUALITY_AVERAGE
	desc = "De rockity bit iz to be pointed at da umies. Charge in wid ya choppa when ya shoot it, innit."
	icon = 'icons/obj/weapons/gun/other.dmi'
	icon_state = "rokkit_launcha"
	slot_flags = SLOT_BACK
	w_class = ITEM_SIZE_HUGE
	fire_sound = 'sound/warhammer/gunshot/tank.ogg'
