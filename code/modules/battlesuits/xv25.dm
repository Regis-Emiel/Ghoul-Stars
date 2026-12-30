// The XV25 uses the pilot's movement and click handlers, but has no mech hardpoints.
/obj/xv25
	name = "XV25 stealth battlesuit"
	desc = "Three red lenses peer out of a recess in the white carapace. A bank of field emitters runs down the spine."
	icon = 'icons/map_project/port/xv25.dmi'
	icon_state = "burst_fusion"
	pixel_x = -8
	density = TRUE
	layer = MOB_LAYER
	req_access = list(access_tauscoutship)
	health_max = 240
	health_min_damage = 5
	var/mob/living/carbon/human/pilot
	var/obj/item/xv25_weapon/weapon
	var/obj/item/xv25_weapon/secondary
	var/obj/item/storage/backpack/armour_battery/xv25/battery
	var/powered_until
	var/next_step = 0
	var/field_until = 0
	var/next_step_sound = 0
	var/last_step_sound
	var/field_ready = 0
	var/obj/item/storage/xv25/locker
	var/list/controls
	var/controls_hidden = FALSE
	var/pilot_hit_chance = 25

/obj/xv25/Initialize()
	. = ..()
	battery = new(src)
	locker = new(src)
	weapon = new /obj/item/xv25_weapon/burst(src)
	secondary = new /obj/item/xv25_weapon/fusion(src)

/obj/xv25/Destroy()
	eject()
	if(locker)
		locker.close_all()
		for(var/obj/item/I in locker)
			locker.remove_from_storage(I, get_turf(src), TRUE)
		QDEL_NULL(locker)
	QDEL_NULL(battery)
	QDEL_NULL(weapon)
	QDEL_NULL(secondary)
	return ..()

// Impacts need a penetration check. Heat and EMP still use normal object damage.
/obj/xv25/can_damage_health(damage, damage_type, damage_flags, penetration_factor = 0)
	if(!..())
		return FALSE
	switch(damage_type)
		if(DAMAGE_FIRE, DAMAGE_EMP)
			return TRUE
		if(DAMAGE_BRUTE, DAMAGE_BURN)
			return penetration_factor > 0
	return FALSE

/obj/xv25/proc/penetration_multiplier(flags, penetration)
	var/rating
	if(flags & DAMAGE_FLAG_BULLET)
		rating = ARMOR_BALLISTIC_CARAPACE
	else if(flags & (DAMAGE_FLAG_LASER | DAMAGE_FLAG_ENERGY))
		rating = ARMOR_LASER_CARAPACE
	else if(flags & DAMAGE_FLAG_MELEE)
		rating = ARMOR_MELEE_CARAPACE
	else
		return 0
	if(penetration < rating)
		return 0
	// Matching AP carries 30% through. Seven points over gives full penetration.
	return min(1, (3 + penetration - rating) / 10)

/obj/xv25/proc/take_penetrating_hit(damage, damage_type, flags, obj/item/source, penetration, zone, hull_factor = 1, pilot_damage = damage)
	// Resolve the pilot first. A fatal hull hit releases them.
	if(pilot && !(pilot.status_flags & GODMODE) && prob(pilot_hit_chance))
		to_chat(pilot, SPAN_DANGER("The impact punches through the carapace!"))
		pilot.apply_damage(pilot_damage, damage_type, zone, flags, source, penetration)
	damage_health(hull_factor < 1 ? floor(damage * hull_factor) : damage, damage_type, flags, skip_can_damage_check = TRUE)

/obj/xv25/bullet_act(obj/item/projectile/P, def_zone)
	var/distance = P.starting ? get_dist(P.starting, src) + P.distance_before_redirect : 0
	var/profile = P.profile_multiplier(distance)
	var/penetration = P.armor_penetration * profile
	var/damage = P.damage * P.range_multiplier(distance, profile)
	var/flags = P.damage_flags()
	if(P.damage_type == DAMAGE_BRUTE)
		flags |= DAMAGE_FLAG_BULLET
	var/factor = penetration_multiplier(flags, penetration)
	if(P.nodamage || !can_damage_health(damage, P.damage_type, flags, factor))
		P.on_blocked(src, def_zone)
		playsound(src, damage_hitsound, 50, TRUE)
		return 0
	P.on_hit(src, 0, def_zone)
	playsound(src, use_weapon_hitsound ? P.hitsound : damage_hitsound, 75)
	take_penetrating_hit(damage, P.damage_type, flags, P, penetration, def_zone || BP_CHEST, factor)
	return 0

/obj/xv25/use_weapon(obj/item/weapon, mob/living/user, list/click_params)
	if(weapon.force <= 0 || (weapon.item_flags & ITEM_FLAG_NO_BLUDGEON))
		return ..()
	var/penetration = weapon.armor_penetration
	if(isanimal(user) && istype(weapon, /obj/item/natural_weapon))
		var/mob/living/simple_animal/animal = user
		penetration = max(penetration, animal.attack_armor_pen)
	var/flags = weapon.damage_flags() | DAMAGE_FLAG_MELEE
	var/damage = weapon.melee_force() * user.melee_force_multiplier(weapon)
	var/factor = penetration_multiplier(flags, penetration)
	if(!can_damage_health(damage, weapon.damtype, flags, factor))
		return ..()
	user.setClickCooldown(user.get_attack_speed(weapon))
	user.do_attack_animation(src)
	playsound(src, use_weapon_hitsound ? weapon.hitsound : damage_hitsound, 75, TRUE)
	user.visible_message(SPAN_DANGER("\The [user] strikes through \the [src]'s armour with \the [weapon]!"))
	take_penetrating_hit(damage, weapon.damtype, flags, weapon, penetration, user.zone_sel?.selecting || BP_CHEST, factor)
	return TRUE

/obj/xv25/ex_act(severity, turf_breaker)
	// Light blasts cannot breach the shell. Fragments make their own AP checks.
	var/damage
	switch(severity)
		if(EX_ACT_HEAVY)
			damage = 80
		if(EX_ACT_DEVASTATING)
			damage = 200
		else
			return
	take_penetrating_hit(damage, DAMAGE_BRUTE, DAMAGE_FLAG_EXPLODE | DAMAGE_FLAG_DISPERSED, null, 0, null, pilot_damage = min(35, damage * 0.3))

/obj/xv25/on_death()
	..()
	visible_message(SPAN_DANGER("\The [src]'s carapace splits open!"))
	qdel(src)

/obj/xv25/examine(mob/user, distance)
	. = ..()
	if(distance > 3)
		return
	to_chat(user, SPAN_NOTICE("Primary [weapon.name], secondary [secondary.name]. Hull integrity [integrity()]%. Battery [ceil(remaining() / 10)] seconds."))
	if(!pilot)
		to_chat(user, SPAN_NOTICE("Wear or hold a Tau ID to unlock the suit. Right-click and select Open Suit Storage to stow your armour and weapons. Remove all armour before dragging yourself onto the suit. Use a spare XV25 weapon on the empty suit to replace either gun."))
		to_chat(user, SPAN_NOTICE("Right-click and select Remove Charging Cable to use a heavy-duty cell charger. A cell applied directly drains completely. Excess charge is lost."))

/obj/xv25/proc/integrity()
	return round(100 * get_current_health() / get_max_health())

/obj/xv25/proc/remaining()
	return pilot ? max(0, powered_until - world.time) : battery.energy * 10

/obj/xv25/MouseDrop_T(atom/dropping, mob/user)
	if(dropping != user || !ishuman(user))
		return ..()
	enter(user)
	return TRUE

/obj/xv25/proc/has_tau_id(mob/living/carbon/human/H)
	if(!istype(H))
		return FALSE
	for(var/obj/item/I in list(H.wear_id, H.l_hand, H.r_hand))
		var/obj/item/card/id/card = I.GetIdCard()
		if(istype(card, /obj/item/card/id/tauscoutship) && check_access(card))
			return TRUE
	return FALSE

/obj/xv25/proc/armoured_item(obj/item/I)
	if(istype(I, /obj/item/rig) || istype(I, /obj/item/clothing/suit/armor) || istype(I, /obj/item/clothing/accessory/armor_plate))
		return I
	if(!istype(I, /obj/item/clothing))
		return
	var/obj/item/clothing/C = I
	if(C.armor?["melee"] || C.armor?["bullet"] || C.armor?["laser"] || C.armor?["energy"] || C.armor?["bomb"])
		return C
	for(var/obj/item/clothing/accessory/A in C.accessories)
		var/obj/item/plate = armoured_item(A)
		if(plate)
			return plate

/mob/living/carbon/human/proc/xv25_blocks_equip(obj/item/I, slot)
	var/obj/xv25/S = loc
	if(!istype(S))
		return FALSE
	switch(slot)
		if(slot_l_hand, slot_r_hand, slot_l_store, slot_r_store, slot_s_store, slot_in_backpack)
			return FALSE
	return !!S.armoured_item(I)

/obj/xv25/proc/can_open_locker(mob/user)
	return !QDELETED(src) && !pilot && isturf(loc) && ishuman(user) && isturf(user.loc) && user.Adjacent(src) && !user.incapacitated() && !user.restrained() && has_tau_id(user)

/obj/xv25/verb/open_storage()
	set name = "Open Suit Storage"
	set category = "Equipment"
	set src in view(1)
	if(!can_open_locker(usr))
		to_chat(usr, SPAN_WARNING("The locker requires a Tau ID and an empty harness."))
		return
	locker.open(usr)

/obj/item/storage/xv25
	name = "XV25 equipment locker"
	anchored = TRUE
	storage_slots = 7
	max_w_class = ITEM_SIZE_GARGANTUAN
	contents_allowed = list(/obj/item/clothing, /obj/item/gun, /obj/item/ammo_magazine, /obj/item/cell)

/obj/item/storage/xv25/Adjacent(atom/neighbor)
	var/obj/xv25/S = loc
	return istype(S) && ismob(neighbor) && S.can_open_locker(neighbor)

/obj/item/storage/xv25/can_be_inserted(obj/item/W, mob/user, stop_messages)
	if(!Adjacent(user))
		return FALSE
	return ..()

/obj/item/storage/xv25/open(mob/user)
	if(Adjacent(user))
		return ..()

/obj/xv25/proc/can_enter(mob/living/carbon/human/H)
	if(QDELETED(src) || QDELETED(H) || !isturf(loc) || !isturf(H.loc) || !H.Adjacent(src) || H.buckled || H.incapacitated() || H.restrained())
		return FALSE
	if(H.get_species() != SPECIES_TAU)
		to_chat(H, SPAN_WARNING("You can't fit into the Tau harness."))
		return FALSE
	if(!has_tau_id(H))
		to_chat(H, SPAN_WARNING("The harness requires a Tau ID."))
		return FALSE
	for(var/obj/item/I in H.get_equipped_items())
		var/obj/item/armour = armoured_item(I)
		if(armour)
			to_chat(H, SPAN_WARNING("Remove \the [armour] before climbing into the harness."))
			return FALSE
	if(pilot || battery.plug || battery.energy <= 0)
		to_chat(H, SPAN_WARNING(pilot ? "The suit is occupied." : (battery.plug ? "Stow the charging cable first." : "The battery is flat.")))
		return FALSE
	return TRUE

/obj/xv25/proc/enter(mob/living/carbon/human/H, instant = FALSE)
	if(!can_enter(H))
		return FALSE
	if(!instant && (!do_after(H, 2 SECONDS, src, DO_PUBLIC_UNIQUE) || !can_enter(H)))
		return FALSE
	locker.close_all()
	H.release_puller()
	H.stop_pulling()
	if(pulledby)
		pulledby.stop_pulling()
	H.forceMove(src)
	if(H.loc != src)
		return FALSE
	powered_until = world.time + remaining()
	pilot = H
	playsound(src, 'sound/warhammer/tau/engage.ogg', 36, FALSE)
	anchored = TRUE
	H.PushClickHandler(/datum/click_handler/default/xv25)
	H.reset_view(src)
	to_chat(H, SPAN_NOTICE("Arm each weapon on the display. Left-click fires the [weapon.label]. Middle-click fires the [secondary.label]. Firing breaks the stealth field. Click the battery display to fold the panel or its icon to reopen it."))
	GLOB.destroyed_event.register(H, src, PROC_REF(eject))
	open_controls()
	START_PROCESSING(SSobj, src)
	return TRUE

/obj/xv25/Exited(atom/movable/leaving, atom/new_loc)
	. = ..()
	if(leaving == pilot)
		eject()

/obj/xv25/proc/eject()
	if(!pilot)
		return
	STOP_PROCESSING(SSobj, src)
	var/mob/living/carbon/human/H = pilot
	battery.energy = remaining() / 10
	pilot = null
	playsound(src, 'sound/warhammer/tau/release.ogg', 26, FALSE)
	anchored = FALSE
	weapon.armed = FALSE
	secondary.armed = FALSE
	drop_field()
	GLOB.destroyed_event.unregister(H, src, PROC_REF(eject))
	H.RemoveClickHandler(/datum/click_handler/default/xv25)
	if(H.client)
		H.client.screen -= controls
	QDEL_NULL_LIST(controls)
	if(!QDELETED(H))
		if(H.loc == src)
			H.forceMove(get_turf(src))
		H.reset_view()

/obj/xv25/Process()
	if(!pilot || pilot.loc != src || pilot.stat == DEAD || !remaining() || !has_tau_id(pilot))
		if(pilot && !remaining())
			to_chat(pilot, SPAN_WARNING("The battery is flat. The harness releases."))
		eject()
		return PROCESS_KILL
	if(field_until && (world.time >= field_until || pilot.incapacitated()))
		drop_field()
	refresh_controls()

/obj/xv25/proc/operational(mob/user)
	return !QDELETED(pilot) && user == pilot && pilot.loc == src && isturf(loc) && !pilot.incapacitated() && !pilot.restrained() && remaining() > 0 && has_tau_id(pilot)

/obj/xv25/relaymove(mob/user, direction)
	if(!operational(user) || world.time < next_step)
		return
	var/turf/origin = loc
	var/delay = 1.25
	if((direction & (NORTH|SOUTH)) && (direction & (EAST|WEST)))
		delay *= sqrt(2)
	next_step = world.time + delay
	pilot.SetMoveCooldown(delay)
	step(src, direction)
	if(loc != origin)
		apply_step_glide(origin, delay)
		if(!field_until && world.time >= next_step_sound)
			var/static/list/steps = list('sound/warhammer/tau/xv_step1.ogg', 'sound/warhammer/tau/xv_step2.ogg', 'sound/warhammer/tau/xv_step3.ogg', 'sound/warhammer/tau/xv_step4.ogg')
			last_step_sound = pick(steps - last_step_sound)
			next_step_sound = world.time + 0.35 SECONDS
			playsound(src, last_step_sound, 32, FALSE, 4 - world.view)

/obj/xv25/Bump(atom/A)
	if(istype(A, /obj/machinery/door) && operational(pilot))
		A.Bumped(pilot)
		return
	return ..()

/obj/xv25/proc/toggle_field()
	if(!operational(pilot))
		return
	if(field_until)
		drop_field()
	else if(world.time >= field_ready && world.time >= max(weapon.next_shot, secondary.next_shot))
		var/duration = 15 SECONDS
		field_until = world.time + duration
		set_invisibility(INVISIBILITY_LEVEL_TWO)
		addtimer(new Callback(src, PROC_REF(expire_field)), duration)
	refresh_controls()

/obj/xv25/proc/expire_field()
	if(field_until && world.time >= field_until)
		drop_field()
		refresh_controls()

/obj/xv25/proc/drop_field()
	if(!field_until)
		return
	field_ready = min(world.time, field_until) + 30 SECONDS
	field_until = 0
	set_invisibility(0)

/datum/click_handler/default/xv25/OnClick(atom/A, params)
	var/obj/xv25/suit = user.loc
	if(!istype(suit) || suit.pilot != user)
		user.RemoveClickHandler(src)
		return
	var/list/modifiers = params2list(params)
	if(modifiers["shift"])
		examinate(user, A)
	else if(!modifiers["ctrl"] && !modifiers["alt"] && !modifiers["right"])
		suit.fire(user, A, modifiers["middle"] ? suit.secondary : suit.weapon)

/datum/click_handler/default/xv25/OnDblClick(atom/A, params)
	OnClick(A, params)

/obj/xv25/proc/fire(mob/user, atom/target, obj/item/xv25_weapon/gun)
	set waitfor = FALSE
	if(!gun?.armed || gun.loc != src || (gun != weapon && gun != secondary) || (!isnull(gun.ammo) && !gun.ammo) || world.time < gun.next_shot)
		return
	if(!operational(user) || !user.canClick() || !target || (!isturf(target) && !isturf(target.loc)))
		return
	var/turf/mark = get_turf(target)
	if(mark == loc || mark.z != z || !(mark in view(loc)) || target.invisibility > user.see_invisible)
		return
	drop_field()
	gun.next_shot = world.time + gun.recovery
	if(!isnull(gun.ammo))
		gun.ammo--
	var/zone = gun.precision ? (user.zone_sel?.selecting || BP_CHEST) : BP_CHEST
	set_dir(get_dir(src, mark))
	refresh_controls()
	for(var/i = 1 to gun.rounds)
		if(i > 1)
			sleep(1)
		if(QDELETED(src) || !gun?.armed || gun.loc != src || !operational(user) || mark == loc || mark.z != z)
			break
		var/obj/item/projectile/shot = new gun.projectile_type(loc)
		shot.shot_from = gun.name
		shot.gun_gunnery_skill = user.gun_attack_skill()
		shot.gun_aim_zone = check_zone(zone)
		shot.hitchance_mod = (gun.precision ? 32 : 24) - (i - 1) + 2 * (shot.gun_gunnery_skill - SKILL_TRAINED)
		playsound(src, islist(shot.fire_sound) ? pick(shot.fire_sound) : shot.fire_sound, 50, TRUE)
		// Keep the burst on the original tile even if the target sidesteps.
		shot.launch_from_mob(!QDELETED(target) && target.loc == mark ? target : mark, user, zone)

/obj/item/projectile/energy/pulserifle/xv25
	fire_sound = 'sound/warhammer/tau/burst.ogg'

/obj/item/projectile/bullet/meltagun/xv25
	name = "fusion blast"
	fire_sound = 'sound/warhammer/tau/fusion.ogg'

/obj/item/xv25_weapon
	icon = 'icons/map_project/port/xv25_parts.dmi'
	w_class = ITEM_SIZE_HUGE
	slot_flags = SLOT_DENYPOCKET
	var/label
	var/armed = FALSE
	var/next_shot = 0
	var/ammo
	var/precision = FALSE
	var/housing
	var/projectile_type
	var/rounds = 1
	var/recovery

/obj/item/xv25_weapon/burst
	name = "XV25 burst cannon"
	desc = "Four pulse barrels sit in a circular housing. The breech has a recessed coupling for an XV25 forearm."
	icon_state = "burst_part"
	label = "Burst cannon"
	housing = "burst"
	projectile_type = /obj/item/projectile/energy/pulserifle/xv25
	rounds = 4
	recovery = 10

/obj/item/xv25_weapon/fusion
	name = "XV25 fusion blaster"
	desc = "A short, broad emitter with a pair of cooling fins and a recessed coupling for an XV25 forearm."
	icon_state = "fusion_part"
	label = "Fusion blaster"
	housing = "fusion"
	projectile_type = /obj/item/projectile/bullet/meltagun/xv25
	recovery = 2 SECONDS

/obj/item/xv25_weapon/pod
	name = "XV25 missile pod"
	desc = "Six short launch tubes sit in a low housing shaped to fit the shoulder of an XV25."
	icon_state = "pod_part"
	label = "Missile pod"
	housing = "pod"
	projectile_type = /obj/item/projectile/bullet/xv25_missile
	ammo = 6
	precision = TRUE
	recovery = 3 SECONDS

/obj/item/xv25_weapon/pod/examine(mob/user, distance)
	. = ..()
	if(distance <= 3)
		to_chat(user, SPAN_NOTICE("[ammo] of [initial(ammo)] missiles remain."))

/obj/item/projectile/bullet/xv25_missile
	name = "Tau breaching missile"
	icon_state = "bolter"
	fire_sound = 'sound/warhammer/tau/missile.ogg'
	damage = 120
	armor_penetration = 38
	wall_damage_multiplier = 6
	long_range = TRUE
	embed = FALSE
	ricochet_sounds = null

/obj/item/projectile/bullet/xv25_missile/Bump(atom/obstacle, forced)
	// Airlocks use breakable health and skip get_structure_damage().
	if(istype(obstacle, /obj/machinery/door))
		damage *= wall_damage_multiplier
	return ..()

/obj/item/projectile/bullet/xv25_missile/Move()
	. = ..()
	if(. && !bumped && loc == original && isturf(original))
		Bump(original)

/obj/item/projectile/bullet/xv25_missile/on_impact(atom/A)
	if(istype(A, /obj/shield) || istype(A, /obj/machinery/shieldwall))
		return
	var/turf/center = get_turf(A) || location?.return_turf()
	if(!center)
		return
	playsound(center, get_sfx("explosion"), 60, TRUE)
	new /obj/explosion(center)
	var/list/exposed = list()
	var/turf/source = center
	if(center.density || (istype(A, /obj/machinery/door) && A.density))
		source = previous_step || get_turf(src)
	for(var/turf/T in range(1, center))
		if(T.density || !source?.Adjacent(T) || (SSair.air_blocked(source, T) & AIR_BLOCKED))
			continue
		exposed += T
		for(var/mob/living/L in T)
			if(L != A && !(L.status_flags & GODMODE))
				L.apply_damage(8, DAMAGE_BRUTE, damage_flags = DAMAGE_FLAG_DISPERSED | DAMAGE_FLAG_EXPLODE, used_weapon = src)
	exposed -= center
	if(length(exposed))
		var/turf/edge = pick(exposed)
		var/obj/item/projectile/bullet/pellet/fragment/xv25/splinter = new(center)
		splinter.is_fragment = TRUE
		splinter.shot_from = name
		splinter.launch_from_mob(edge, firer, BP_CHEST)

/obj/item/projectile/bullet/pellet/fragment/xv25
	damage = 3
	armor_penetration = 0
	pellets = 1
	life_span = 1
	space_knockback = 0
	embed = FALSE

/obj/xv25/proc/can_service(mob/living/user)
	return can_open_locker(user) && !battery.plug

/obj/xv25/use_tool(obj/item/tool, mob/living/user, list/click_params)
	if(!istype(tool, /obj/item/cell) && !istype(tool, /obj/item/xv25_weapon))
		return ..()
	if(!can_service(user))
		to_chat(user, SPAN_WARNING("You need a Tau ID, an empty suit and a stowed charging cable."))
		return TRUE
	if(istype(tool, /obj/item/cell))
		var/obj/item/cell/C = tool
		if(!C.charge || battery.energy >= battery.energy_capacity)
			to_chat(user, SPAN_WARNING("The cell is empty or the battery is full."))
			return TRUE
		to_chat(user, SPAN_NOTICE("You connect the cell. Any excess charge will be lost."))
		if(do_after(user, 3 SECONDS, src, DO_PUBLIC_UNIQUE) && can_service(user) && !QDELETED(C) && user.get_active_hand() == C)
			battery.drain_cell(C)
			to_chat(user, SPAN_NOTICE("Battery [round(battery.energy)]/[battery.energy_capacity] Wh."))
		return TRUE
	var/list/mounts = list("Primary (left click) - [weapon.label]" = weapon, "Secondary (middle click) - [secondary.label]" = secondary)
	var/slot = input(user, "Replace which weapon?", name) as null|anything in mounts
	if(!slot || !can_service(user) || user.get_active_hand() != tool)
		return TRUE
	var/obj/item/xv25_weapon/old = mounts[slot]
	to_chat(user, SPAN_NOTICE("You release the weapon catches."))
	if(do_after(user, 3 SECONDS, src, DO_PUBLIC_UNIQUE))
		swap_weapon(tool, user, old)
	return TRUE

/obj/xv25/proc/swap_weapon(obj/item/xv25_weapon/replacement, mob/living/user, obj/item/xv25_weapon/old)
	if(!old || (old != weapon && old != secondary))
		return FALSE
	if(!istype(replacement) || QDELETED(replacement) || !replacement.housing || !can_service(user) || user.get_active_hand() != replacement)
		return FALSE
	var/obj/item/xv25_weapon/other = old == weapon ? secondary : weapon
	if(istype(replacement, /obj/item/xv25_weapon/pod) && istype(other, /obj/item/xv25_weapon/pod))
		return FALSE
	if(!user.unEquip(replacement, src))
		return FALSE
	if(old == weapon)
		weapon = replacement
	else
		secondary = replacement
	icon_state = "[weapon.housing]_[secondary.housing]"
	old.forceMove(loc)
	user.put_in_hands(old)
	return TRUE

/obj/item/storage/backpack/armour_battery/xv25
	name = "XV25 internal battery"
	energy_capacity = 30 * 60

/obj/xv25/verb/remove_cable()
	set name = "Remove Charging Cable"
	set category = "Equipment"
	set src in view(1)
	if(!ishuman(usr))
		return
	var/mob/living/carbon/human/H = usr
	if(!can_service(H) || H.get_active_hand())
		to_chat(H, SPAN_WARNING("You need a Tau ID, an empty suit and a free hand."))
		return
	battery.pull_lead(H, /obj/item/armour_plug/xv25)

/obj/item/armour_plug/xv25
	name = "XV25 charging cable"
	desc = "A short coiled lead with a heavy-duty plug."

/obj/item/armour_plug/xv25/equipped(mob/user, slot)
	. = ..()
	GLOB.moved_event.register(user, src, PROC_REF(check_reach))

/obj/item/armour_plug/xv25/proc/check_reach()
	var/obj/xv25/suit = lead_anchor()
	if(!socket && (!suit || !operator || !isturf(operator.loc) || !operator.Adjacent(suit)))
		qdel(src)

/obj/item/armour_plug/xv25/dropped(mob/user)
	GLOB.moved_event.unregister(user, src, PROC_REF(check_reach))
	return ..()

/obj/item/armour_plug/xv25/lead_anchor()
	var/obj/xv25/suit = pack?.loc
	if(istype(suit) && !suit.pilot)
		return suit

/obj/item/armour_plug/xv25/use_before(atom/target, mob/living/user, click_parameters)
	var/obj/xv25/suit = lead_anchor()
	if(!suit || !suit.has_tau_id(user))
		return TRUE
	if(!user.Adjacent(suit) || get_dist(suit, target) >= 3 || suit.z != target.z)
		to_chat(user, SPAN_WARNING("The cable won't reach."))
		return TRUE
	return ..()

/obj/xv25/proc/open_controls()
	controls_hidden = FALSE
	controls = list()
	for(var/label in list("XV25", "Primary", "Secondary", "Stealth", "Eject"))
		var/obj/screen/xv25/C = new
		C.master = src
		C.SetName(label)
		C.screen_loc = "EAST-4:18,NORTH-[length(controls) + 2]"
		controls += C
	refresh_controls()

/obj/xv25/proc/toggle_controls()
	if(!pilot)
		return
	controls_hidden = !controls_hidden
	if(pilot.client)
		pilot.client.screen -= controls
	refresh_controls()

/obj/xv25/proc/refresh_controls()
	if(!pilot)
		return
	var/obj/screen/xv25/header = controls[1]
	if(controls_hidden)
		header.fold(remaining() < 2 MINUTES || integrity() < 30)
		if(pilot.client)
			pilot.client.screen |= header
		return
	for(var/obj/screen/xv25/C in controls)
		switch(C.name)
			if("XV25")
				var/seconds = ceil(remaining() / 10)
				C.display("power", "XV25  [floor(seconds / 60)]m [seconds % 60]s", "Hull [integrity()]%   Hide", seconds < 120 || integrity() < 30 ? "active" : "ready")
			if("Primary", "Secondary")
				var/obj/item/xv25_weapon/gun = C.name == "Primary" ? weapon : secondary
				var/trigger = gun == weapon ? "LMB" : "MMB"
				var/status = !gun.armed ? "Safe" : (world.time < gun.next_shot ? "Cycling" : "Armed")
				if(!isnull(gun.ammo))
					status = gun.ammo ? "[status] [gun.ammo]" : "Empty"
				C.display("weapon", gun.label, "[trigger]  [status]", gun.armed ? "active" : "idle")
			if("Stealth")
				var/cooldown = ceil((field_ready - world.time) / 10)
				C.display("field", "Stealth field", field_until ? "On  [ceil((field_until - world.time) / 10)]s" : (cooldown > 0 ? "Cooling  [cooldown]s" : "Ready"), field_until ? "active" : (cooldown > 0 ? "idle" : "ready"))
			if("Eject")
				C.display("exit", "Exit suit", "Eject", "ready")
	if(pilot.client)
		pilot.client.screen |= controls

/obj/screen/xv25
	icon = 'icons/map_project/port/xv25_panel.dmi'
	icon_state = "power_ready"
	maptext_x = 36
	maptext_y = 2
	maptext_width = 95
	maptext_height = 30
	layer = HUD_ABOVE_ITEM_LAYER

/obj/screen/xv25/proc/fold(warning)
	var/static/icon/normal
	var/static/icon/alert
	if(!normal)
		normal = icon(initial(icon), "power_ready")
		normal.Crop(1, 1, 31, 32)
		alert = icon(initial(icon), "power_active")
		alert.Crop(1, 1, 31, 32)
	icon = warning ? alert : normal
	icon_state = ""
	maptext = null
	screen_loc = "EAST-1:18,NORTH-2"

/obj/screen/xv25/proc/display(symbol, title, detail, state)
	if(name == "XV25")
		icon = initial(icon)
		screen_loc = "EAST-4:18,NORTH-2"
	icon_state = "[symbol]_[state]"
	var/accent = state == "active" ? "#ffc166" : "#72e7fa"
	maptext = SPAN_STYLE("font-family: 'Small Fonts'; font-size: 6px; color: [accent];", "[uppertext(title)]<br><span style='color: #bed6df;'>[uppertext(detail)]</span>")

/obj/screen/xv25/Click()
	var/obj/xv25/suit = master
	if(!istype(suit) || usr != suit.pilot || usr.loc != suit || usr.incapacitated() || (name != "Eject" && !suit.has_tau_id(usr)))
		return
	switch(name)
		if("XV25")
			suit.toggle_controls()
		if("Primary", "Secondary")
			var/obj/item/xv25_weapon/gun = name == "Primary" ? suit.weapon : suit.secondary
			gun.armed = !gun.armed
			suit.refresh_controls()
		if("Stealth")
			suit.toggle_field()
		if("Eject")
			suit.eject()
