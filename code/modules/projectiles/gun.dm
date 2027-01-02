/*
	Defines a firing mode for a gun.

	A firemode is created from a list of fire mode settings. Each setting modifies the value of the gun var with the same name.
	If the fire mode value for a setting is null, it will be replaced with the initial value of that gun's variable when the firemode is created.
	Obviously not compatible with variables that take a null value. If a setting is not present, then the corresponding var will not be modified.
*/
/datum/firemode
	var/name = "default"
	var/list/settings = list()
	var/list/original_settings

/datum/firemode/New(obj/item/gun/gun, list/properties = null)
	..()
	if(!properties) return

	for(var/propname in properties)
		var/propvalue = properties[propname]

		if(propname == "mode_name")
			name = propvalue
		else if(isnull(propvalue))
			settings[propname] = gun.vars[propname] //better than initial() as it handles list vars like burst_accuracy
		else
			settings[propname] = propvalue

/datum/firemode/proc/apply_to(obj/item/gun/gun)
	LAZYINITLIST(original_settings)

	for(var/propname in settings)
		original_settings[propname] = gun.vars[propname]
		gun.vars[propname] = settings[propname]

/datum/firemode/proc/restore_original_settings(obj/item/gun/gun)
	if (LAZYLEN(original_settings))
		for (var/propname in original_settings)
			gun.vars[propname] = original_settings[propname]

		LAZYCLEARLIST(original_settings)

//Parent gun type. Guns are weapons that can be aimed at mobs and act over a distance
/obj/item/gun
	name = "gun"
	quality_profile = QUALITY_MELEE
	default_quality = QUALITY_AVERAGE
	desc = "Its a gun. It's pretty terrible, though."
	icon = 'icons/obj/guns/gui.dmi'
	item_icons = list(
		slot_l_hand_str = 'icons/mob/onmob/items/lefthand_guns.dmi',
		slot_r_hand_str = 'icons/mob/onmob/items/righthand_guns.dmi',
		)
	item_state = "gun"
	obj_flags =  OBJ_FLAG_CONDUCTIBLE
	slot_flags = SLOT_BELT|SLOT_HOLSTER
	matter = list(MATERIAL_STEEL = 2000)
	w_class = ITEM_SIZE_LARGE
	throwforce = 5
	throw_speed = 4
	throw_range = 5
	force = 5
	origin_tech = list(TECH_COMBAT = 1)
	attack_verb = list("struck", "hit", "bashed")
	zoomdevicename = "scope"
	waterproof = FALSE

	var/burst = 1
	/// Checks if the gun will continue firing if the mouse button is held down.
	var/can_autofire = FALSE
	/// Delay after shooting before the gun can be used again. Cannot be less than [burst_delay+1].
	var/fire_delay = 5
	/// Delay between shots, if firing in bursts.
	var/burst_delay = 2
	var/move_delay = 1
	/// Sound this gun makes when firing. Overridden by projectiles with their own sounds.
	var/fire_sound = 'sound/weapons/gunshot/gunshot.ogg'
	var/fire_sound_text = "gunshot"
	var/fire_sound_vary = TRUE
	var/fire_anim = null
	/// The amount your screen shakes when firing. Shouldn't be greater than 2 unless zoomed.
	var/screen_shake = 0
	// Unsettled aim after an unresisted shot. Kept separate from the draw timer.
	var/recoil_recovery = 0
	var/recoil_until = 0
	/// Whether or not this weapon moves the shooter backwards when fired in space.
	var/space_recoil = 0
	var/silenced = FALSE
	/// Accuracy is measured in tiles. +1 accuracy means that everything is effectively one tile closer for the purpose of miss chance, -1 means the opposite. launchers are not supported, at the moment.
	var/accuracy = 0
	/// Increase of to-hit chance per 1 point of accuracy.
	var/accuracy_power = 6
	/// How unwieldy this weapon for its size, affects accuracy when fired without aiming.
	var/bulk = 0
	/// Time when hand gun's in became active, for purposes of aiming bonuses.
	var/last_handled
	/// Accuracy used when zoomed in a scope. Not additive.
	var/scoped_accuracy = null
	/// How far this weapon's scope can see.
	var/scope_zoom = 0
	/// Allows for different accuracies for each shot in a burst. Applied on top of accuracy.
	var/list/burst_accuracy = list(0)
	var/list/dispersion = list(0)
	var/human_pistol_grip = FALSE
	var/dual_wield_pistol = FALSE
	var/oversized_grip = FALSE
	var/requires_power_armour = FALSE
	var/one_hand_penalty
	var/wielded_item_state
	var/obj/item/device/flashlight/weapon_light
	/// Whether it creates hotspot when fired.
	var/combustion
	var/next_fire_time = 0
	var/firing_burst = FALSE

	/// Index of the currently selected mode.
	var/sel_mode = 1
	var/list/firemodes = list()
	var/selector_sound = 'sound/weapons/guns/selector.ogg'

	//Aiming system stuff
	/// 1 for "keep shooting until aim is lowered", 0 for "one bullet after target moves and aim is lowered".
	var/keep_aim = 1
	/// Used to determine if you can target multiple people.
	var/multi_aim = 0
	/// Used to fire faster at more than one person.
	var/mob/living/last_moved_mob
	/// So that it doesn't spam them with the fact they cannot hit them.
	var/told_cant_shoot = 0
	var/lock_time = -100
	var/last_safety_check = -INFINITY
	var/safety_state = 0
	var/calibrated = 0
	var/calibration_penalty = 1
	var/has_safety = TRUE
	/// Overlay to apply to gun based on safety state, if any.
	var/safety_icon

	/// What skill governs safe handling of this gun. Basic skill level and higher will also show the safety overlay to the player.
	var/gun_skill = SKILL_GUNS
	/// What skill level is needed in the gun's skill to completely negate the chance of an accident.
	var/safety_skill = SKILL_TRAINED

/obj/item/gun/Initialize()
	. = ..()
	var/model = initial(icon_state)
	if(use_field_hands("sidearm_[model]"))
		wielded_item_state = null
		set_field_storage("sidearm_[model]")
	else
		switch(model)
			if("hotshotgun", "hellgun_plugalt", "hotshot_krieg")
				model = "hellgun"
			if("accatran")
				model = "elysian"
			if("prifle")
				model = "plasmagun"
		set_field_storage(model)
	for(var/i in 1 to length(firemodes))
		firemodes[i] = new /datum/firemode(src, firemodes[i])
	if(length(firemodes))
		var/datum/firemode/selected = firemodes[sel_mode]
		selected.apply_to(src)

	if(isnull(scoped_accuracy))
		scoped_accuracy = accuracy

	if(scope_zoom)
		verbs += /obj/item/gun/proc/scope

/obj/item/gun/update_twohanding()
	if(one_hand_penalty)
		update_icon() // In case item_state is set somewhere else.
	..()

// Magazine updates can change both states after the parent icon update.
/obj/item/gun/get_icon_state(mob/user_mob, slot)
	if(wielded_item_state && (slot == slot_l_hand_str || slot == slot_r_hand_str) && isliving(user_mob))
		var/mob/living/holder = user_mob
		if(is_held_twohanded(holder) && holder.can_wield_item(src))
			return wielded_item_state
	return ..()

/obj/item/gun/on_update_icon()
	var/mob/living/M = loc
	ClearOverlays()
	if(istype(M))
		if(istype(M.skillset) && M.skill_check(gun_skill, SKILL_BASIC))
			AddOverlays(image('icons/obj/guns/gui.dmi',"safety[safety()]"))
	if(safety_icon)
		AddOverlays(image(icon,"[safety_icon][safety()]"))

// Some pistols have a two-hand accuracy bonus but still have a human-sized grip.
/obj/item/gun/projectile/pistol/human_pistol_grip = TRUE
/obj/item/gun/projectile/pistol/bolt_pistol/human_pistol_grip = FALSE
/obj/item/gun/projectile/revolver/human_pistol_grip = TRUE
/obj/item/gun/projectile/automatic/radcarbine/radpistol/human_pistol_grip = TRUE
/obj/item/gun/energy/lasgun/laspistol/human_pistol_grip = TRUE
/obj/item/gun/energy/plasma/pistol/human_pistol_grip = TRUE
/obj/item/gun/energy/plasma/pistol/xenos/human_pistol_grip = FALSE
/obj/item/gun/energy/pulse_rifle/pistol/human_pistol_grip = TRUE
/obj/item/gun/energy/xray/pistol/human_pistol_grip = TRUE
/obj/item/gun/energy/revolver/human_pistol_grip = TRUE
/obj/item/gun/energy/stunrevolver/human_pistol_grip = TRUE
/obj/item/gun/energy/stunrevolver/rifle/human_pistol_grip = FALSE

/obj/item/gun/projectile/pistol/dual_wield_pistol = TRUE
/obj/item/gun/projectile/revolver/dual_wield_pistol = TRUE
/obj/item/gun/projectile/revolver/capgun/dual_wield_pistol = FALSE
/obj/item/gun/projectile/slugga/dual_wield_pistol = TRUE
/obj/item/gun/projectile/automatic/machine_pistol/dual_wield_pistol = TRUE
/obj/item/gun/projectile/automatic/machine_pistol/boscelot/dual_wield_pistol = FALSE
/obj/item/gun/projectile/automatic/shuriken/pistol/dual_wield_pistol = TRUE
/obj/item/gun/projectile/automatic/radcarbine/radpistol/dual_wield_pistol = TRUE
/obj/item/gun/energy/lasgun/laspistol/dual_wield_pistol = TRUE
/obj/item/gun/energy/lasgun/laspistol/digital/dual_wield_pistol = FALSE
/obj/item/gun/energy/lasgun/laspistol/striker/dual_wield_pistol = FALSE
/obj/item/gun/energy/plasma/pistol/dual_wield_pistol = TRUE
/obj/item/gun/energy/pulse_rifle/pistol/dual_wield_pistol = TRUE
/obj/item/gun/energy/xray/pistol/dual_wield_pistol = TRUE
/obj/item/gun/energy/revolver/dual_wield_pistol = TRUE
/obj/item/gun/energy/stunrevolver/dual_wield_pistol = TRUE
/obj/item/gun/energy/stunrevolver/rifle/dual_wield_pistol = FALSE
/obj/item/gun/energy/tau/pulsepistol/dual_wield_pistol = TRUE
/obj/item/gun/energy/ionrifle/small/dual_wield_pistol = TRUE
/obj/item/gun/energy/toxgun/dual_wield_pistol = TRUE
/obj/item/gun/energy/phosphor/dual_wield_pistol = TRUE

/obj/item/gun/proc/has_armour_support(mob/living/carbon/human/user)
	if(!requires_power_armour || (istype(user) && user.power_armour))
		return TRUE
	to_chat(user, SPAN_WARNING("You need active power armour to use \the [src]."))
	return FALSE

//Checks whether a given mob can use the gun
//Any checks that shouldn't result in handle_click_empty() being called if they fail should go here.
//Otherwise, if you want handle_click_empty() to be called, check in consume_next_projectile() and return null there.
/obj/item/gun/proc/special_check(mob/user)
	if(requires_power_armour && !has_armour_support(user))
		return FALSE

	if(!istype(user, /mob/living))
		return 0
	var/mob/living/shooter = user
	if(str_requirement && ishuman(user))
		var/mob/living/carbon/human/H = user
		if(!H.can_handle_equipment(src))
			return FALSE
	if(human_pistol_grip && is_ogryn(shooter))
		to_chat(user, SPAN_WARNING("Your hands are too large for this pistol's grip."))
		return FALSE
	if(shooter.daemon_restricts_weapons())
		return FALSE
	if(!user.IsAdvancedToolUser())
		return 0

	var/mob/living/M = user
	if(!safety() && world.time > last_safety_check + 5 MINUTES && !user.skill_check(SKILL_GUNS, SKILL_BASIC))
		if(prob(5))
			toggle_safety()
			return 1
	if((MUTATION_CLUMSY in M.mutations) && prob(10)) //Clumsy handling
		var/obj/P = consume_next_projectile()
		if(P)
			if(process_projectile(P, user, user, pick(BP_L_FOOT, BP_R_FOOT)))
				handle_post_fire(user, user)
				var/datum/pronouns/pronouns = user.choose_from_pronouns()
				user.visible_message(
					SPAN_DANGER("\The [user] shoots [pronouns.self] in the foot with \the [src]!"),
					SPAN_DANGER("You shoot yourself in the foot with \the [src]!")
					)
				M.unequip_item()
		else
			handle_click_empty(user)
		return 0
	return 1

/obj/item/gun/emp_act(severity)
	for(var/obj/O in contents)
		O.emp_act(severity)
	..()

/obj/item/gun/afterattack(atom/A, mob/living/user, adjacent, params)
	if(adjacent) return //A is adjacent, is the user, or is on the user's person

	if(!user.aiming)
		user.aiming = new(user)

	if(user && user.client && user.aiming && user.aiming.active && user.aiming.aiming_at != A)
		PreFire(A,user,params) //They're using the new gun system, locate what they're aiming at.
		return

	fire_on_click(A, user, params)


/obj/item/gun/use_before(atom/target, mob/living/user, click_parameters)
	// Suicide check
	var/suicide = FALSE
	if (user == target)
		suicide = TRUE
		if (user.zone_sel.selecting == BP_MOUTH && (!user.aiming?.active))
			user.toggle_gun_mode()

	// Aim mode override
	if (user.aiming?.active)
		if (user.aiming.aiming_at != target)
			var/checkperm
			if (suicide)
				if (!GET_FLAGS(user.aiming.target_permissions, TARGET_CAN_CLICK))
					user.aiming.toggle_permission(TARGET_CAN_CLICK, TRUE)
					checkperm = TRUE
			PreFire(target, user)
			if (checkperm)
				addtimer(new Callback(user.aiming, TYPE_PROC_REF(/obj/aiming_overlay, toggle_permission), TARGET_CAN_CLICK, TRUE), 1)
		else
			if (suicide && user.zone_sel.selecting == BP_MOUTH && istype(user, /mob/living/carbon/human))
				handle_suicide(user)
			else
				fire_on_click(target, user, pointblank = TRUE)
		return TRUE

	// Point blank shooting
	if (user.a_intent == I_HURT && !user.isEquipped(target))
		if (safety()) // Pistol whip instead of unsafety+fire
			return ..()
		fire_on_click(target, user, pointblank = TRUE)
		return TRUE

	return ..()


/mob/living/carbon/human/var/dual_wielding = FALSE

/mob/living/carbon/human/verb/toggle_dual_wielding()
	set name = "Toggle Dual Wielding"
	set category = "Equipment"
	set desc = "Fire both pistols at once. Accuracy suffers heavily below Master Gun Lore and beyond seven tiles."
	dual_wielding = !dual_wielding
	to_chat(src, SPAN_NOTICE("Dual wielding [dual_wielding ? "enabled" : "disabled"]."))

/mob/living/carbon/human/proc/dual_wield_miss_chance()
	return gun_accuracy_skill() >= SKILL_MASTER ? 30 : 65

/obj/item/gun/proc/fire_on_click(atom/target, mob/living/user, params, pointblank = FALSE)
	var/mob/living/carbon/human/H = user
	if(dual_wield_pistol && istype(H) && H.dual_wielding && H.get_active_hand() == src && target != H && !H.isEquipped(target))
		var/obj/item/gun/other = H.get_inactive_hand()
		if(istype(other) && other.dual_wield_pistol && other != src)
			var/miss = H.dual_wield_miss_chance()
			other.fire_offhand(target, H, params, pointblank, miss)
			if(QDELETED(H) || QDELETED(src) || QDELETED(target) || H.get_active_hand() != src)
				return
			return Fire(target, H, params, pointblank, dual_miss = miss)
	return Fire(target, user, params, pointblank)

// Start both bursts on the same tick.
/obj/item/gun/proc/fire_offhand(atom/target, mob/living/user, params, pointblank, miss)
	set waitfor = FALSE
	Fire(target, user, params, pointblank, dual_miss = miss)
	var/obj/item/gun/projectile/ballistic = src
	if(!pointblank && istype(ballistic) && !QDELETED(src) && !QDELETED(user))
		ballistic.check_auto_eject(user)

/obj/item/gun/dropped(mob/living/user)
	if(weapon_light && light_range)
		switch_weapon_light(FALSE)
	check_accidents(user)
	update_icon()
	return ..()

/obj/item/gun/proc/Fire(atom/target, mob/living/user, clickparams, pointblank=0, reflex=0, dual_miss = 0)
	if(!user || !target || firing_burst || user.poise_interrupted()) return
	if(user.daemon_restricts_weapons())
		to_chat(user, SPAN_WARNING("You cannot fire guns in this form."))
		return
	if(target.z != user.z) return

	add_fingerprint(user)

	if((!waterproof && submerged()) || !special_check(user))
		return

	if(safety())
		if(user.a_intent == I_HURT && user.skill_check(SKILL_GUNS, SKILL_EXPERIENCED) && user.client?.get_preference_value(/datum/client_preference/safety_toggle_on_intent) == GLOB.PREF_YES)
			toggle_safety(user)
		else
			handle_click_safety(user)
			return

	if(world.time < next_fire_time)
		if (world.time % 3) //to prevent spam
			to_chat(user, SPAN_WARNING("[src] is not ready to fire again!"))
		return

	last_safety_check = world.time
	var/shoot_time = (burst - 1)* burst_delay
	user.setClickCooldown(shoot_time) //no clicking on things while shooting
	user.SetMoveCooldown(shoot_time) //no moving while shooting either
	next_fire_time = world.time + shoot_time

	var/held = user.IsHolding(src)
	var/active = user.get_active_hand() == src
	var/handling_start = last_handled
	firing_burst = burst > 1

	var/break_serial = user.poise_break_serial
	//actually attempt to shoot
	var/turf/targloc = get_turf(target) //cache this in case target gets deleted during shooting, e.g. if it was a securitron that got destroyed.
	for(var/i in 1 to burst)
		if(QDELETED(src) || QDELETED(user) || !target || user.poise_break_serial != break_serial || user.daemon_restricts_weapons())
			break
		if(i > 1)
			if(requires_power_armour && !has_armour_support(user))
				break
			if(target.z != user.z || safety() || user.is_physically_disabled() || (!waterproof && submerged()))
				break
			if(held && ((active ? user.get_active_hand() : user.get_inactive_hand()) != src || last_handled != handling_start))
				break
			if(!held && istype(loc, /obj/item/rig_module) && user.get_rig() != get_rig())
				break
			if(pointblank && !user.Adjacent(target))
				pointblank = FALSE
		var/obj/projectile = consume_next_projectile(user)
		if(!projectile)
			handle_click_empty(user)
			break

		process_accuracy(projectile, user, target, i, user.can_wield_item(src) && is_held_twohanded(user))
		if(dual_miss && istype(projectile, /obj/item/projectile))
			var/obj/item/projectile/shot = projectile
			shot.dual_wield_miss = dual_miss

		if(pointblank)
			process_point_blank(projectile, user, target)

		if(process_projectile(projectile, user, target, user.zone_sel?.selecting, clickparams))
			handle_post_fire(user, target, pointblank, reflex, projectile)
			update_icon()

		if(i < burst)
			sleep(burst_delay)

		if(!(target && target.loc))
			target = targloc
			pointblank = 0

	if(QDELETED(src))
		return
	firing_burst = FALSE
	if(QDELETED(user))
		return
	//update timing
	var/delay = max(burst_delay+1, fire_delay)
	user.setClickCooldown(min(delay, DEFAULT_QUICK_COOLDOWN))
	user.SetMoveCooldown(move_delay)
	next_fire_time = world.time + delay

//obtains the next projectile to fire
/obj/item/gun/proc/consume_next_projectile()
	return null

//used by aiming code
/obj/item/gun/proc/can_hit(atom/target as mob, mob/living/user as mob)
	if(!special_check(user))
		return 2
	//just assume we can shoot through glass and stuff. No big deal, the player can just choose to not target someone
	//on the other side of a window if it makes a difference. Or if they run behind a window, too bad.
	return check_trajectory(target, user) == target

//called if there was no projectile to shoot
/obj/item/gun/proc/handle_click_empty(mob/user)
	if (user)
		user.visible_message("*click click*", SPAN_DANGER("*click*"))
	else
		src.visible_message("*click click*")
	playsound(src.loc, 'sound/weapons/empty.ogg', 100, 1)

/obj/item/gun/proc/handle_click_safety(mob/user)
	user.visible_message(SPAN_WARNING("[user] squeezes the trigger of \the [src] but it doesn't move!"), SPAN_WARNING("You squeeze the trigger but it doesn't move!"), range = 3)

/mob/living/carbon/human/proc/resists_recoil()
	var/chance = (imperial_origin?.recoil_resistance || 0) + vigor_control_bonus()
	return (chance && rand(1, 10000) <= chance * 100) || (power_armour && prob(power_armour.recoil_resistance))

//called after successfully firing
/obj/item/gun/proc/handle_post_fire(mob/user, atom/target, pointblank = 0, reflex = 0, obj/projectile)
	if(fire_anim)
		flick(fire_anim, src)

	if (user)
		var/user_message = SPAN_WARNING("You fire \the [src][pointblank ? " point blank":""] at \the [target][reflex ? " by reflex" : ""]!")
		if (silenced)
			to_chat(user, user_message)
		else
			user.visible_message(
				SPAN_DANGER("\The [user] fires \the [src][pointblank ? " point blank":""] at \the [target][reflex ? " by reflex" : ""]!"),
				user_message,
				SPAN_DANGER("You hear a [fire_sound_text]!")
			)

		if (pointblank)
			admin_attack_log(user, target,
				"shot point blank with \a [type]",
				"shot point blank with \a [type]",
				"shot point blank (\a [type])"
			)

		if(one_hand_penalty >= 4 && isliving(user))
			if(!src.is_held_twohanded(user))
				switch(2 * grip_penalty(user, user.gun_accuracy_skill()))
					if(4 to 6)
						if(prob(50)) //don't need to tell them every single time
							to_chat(user, SPAN_WARNING("Your aim wavers slightly."))
					if(6 to 8)
						to_chat(user, SPAN_WARNING("You have trouble keeping \the [src] on target with just one hand."))
					if(8 to INFINITY)
						to_chat(user, SPAN_WARNING("You struggle to keep \the [src] on target with just one hand!"))
			else if(!user.can_wield_item(src))
				switch(2 * grip_penalty(user, user.gun_accuracy_skill()))
					if(4 to 6)
						if(prob(50)) //don't need to tell them every single time
							to_chat(user, SPAN_WARNING("Your aim wavers slightly."))
					if(6 to 8)
						to_chat(user, SPAN_WARNING("You have trouble holding \the [src] steady."))
					if(8 to INFINITY)
						to_chat(user, SPAN_WARNING("You struggle to hold \the [src] steady!"))

		if(screen_shake)
			var/mob/living/carbon/human/shooter = user
			if(!istype(shooter) || !shooter.resists_recoil())
				if(recoil_recovery)
					recoil_until = world.time + recoil_recovery
				var/kick = screen_shake
				if(screen_shake < 2 && user.mob_size <= MOB_MEDIUM && (istype(projectile, /obj/item/projectile/bullet/bpistol) || istype(projectile, /obj/item/projectile/bullet/bolt)))
					// Camera offsets use whole tiles.
					kick += prob(25) ? screen_shake : 0
				spawn()
					shake_camera(user, screen_shake+1, kick)

	if(combustion)
		var/turf/curloc = get_turf(src)
		if(curloc)
			curloc.hotspot_expose(700, 5)

	if(istype(user,/mob/living/carbon/human) && user.is_cloaked()) //shooting will disable a rig cloaking device
		var/mob/living/carbon/human/H = user
		if(istype(H.back,/obj/item/rig))
			var/obj/item/rig/R = H.back
			for(var/obj/item/rig_module/stealth_field/S in R.installed_modules)
				S.deactivate()

	if(space_recoil && !user.check_space_footing())
		var/old_dir = user.dir
		var/mob/living/carbon/human/H = user
		if(istype(H) && !H.jets_stabilized() && (H.get_jetpack() || H.suit_jets?.on))
			user.inertia_ignore = projectile
			step(user,get_dir(target,user))
			user.set_dir(old_dir)


	update_icon()


/obj/item/gun/proc/process_point_blank(obj/projectile, mob/user, atom/target)
	var/obj/item/projectile/P = projectile
	if(!istype(P))
		return //default behaviour only applies to true projectiles

	//default point blank multiplier
	var/max_mult = 1

	//determine multiplier due to the target being grabbed
	if(isliving(target))
		var/mob/living/L = target
		var/mob/living/carbon/human/H = L
		var/restrained = istype(H) ? H.restrained_without_grabs() : L.restrained()
		if(restrained || L.incapacitated(INCAPACITATION_DEFAULT & ~INCAPACITATION_RESTRAINED))
			max_mult = 1.2
		for(var/obj/item/grab/G in L.grabbed_by)
			if(G.assailant == user && G.controls_victim())
				max_mult = max(max_mult, G.point_blank_mult())
	P.damage *= max_mult

// Only cap shot placement and accuracy. Training still counts for handling and safeties.
/mob/proc/gun_accuracy_skill()
	return skillset ? get_scaled_skill(SKILL_GUNS) : SKILL_UNSKILLED

/mob/proc/gun_attack_skill()
	return attack_skill(SKILL_GUNS)

/mob/living/carbon/human/gun_attack_skill()
	return cap_gunnery(..())

/mob/living/carbon/human/gun_accuracy_skill()
	return cap_gunnery(..())

/mob/living/carbon/human/proc/cap_gunnery(rank)
	. = rank
	switch(GetTraitLevel(/singleton/trait/general/heavy_build))
		if(TRAIT_LEVEL_MODERATE, TRAIT_LEVEL_MAJOR)
			return min(., SKILL_TRAINED)

/obj/item/gun/proc/reload_delay(mob/user, base_delay)
	var/static/list/times = list(1.25, 1.15, 1, 0.9, 0.8, 0.75, 0.7, 0.65)
	var/skill = user.skillset ? user.get_scaled_skill(SKILL_GUNS) : SKILL_UNSKILLED
	return max(1, base_delay * skill_curve(times, skill))

/obj/item/gun/proc/wait_for_reload(mob/user, obj/item/ammo, base_delay)
	var/atom/start = loc
	var/held = user.IsHolding(src)
	if(firing_burst || user.get_active_hand() != ammo || !do_after(user, reload_delay(user, base_delay), src, DO_DEFAULT | DO_BOTH_UNIQUE_ACT))
		return FALSE
	if(QDELETED(src) || QDELETED(ammo) || firing_burst || loc != start || user.get_active_hand() != ammo)
		return FALSE
	return !held || user.IsHolding(src)

/mob/living/proc/grip_assistance()
	var/static/list/assistance = list(0, 0, 0, 0.05, 0.12, 0.25, 0.40, 0.55, 0.70, 0.85, 0.95)
	var/mob/living/carbon/human/H = src
	var/braced = mob_size >= MOB_LARGE || (istype(H) && H.power_armour)
	var/strength = skillset ? get_scaled_skill(SKILL_STRENGTH) : SKILL_UNSKILLED
	return max(braced ? 0.2 : 0, skill_curve(assistance, strength))

/obj/item/gun/proc/grip_penalty(mob/living/user, skill)
	. = min(one_hand_penalty * 0.5, 4)
	if(human_pistol_grip || istype(src, /obj/item/gun/energy/tau/pulsepistol) || istype(src, /obj/item/gun/energy/plasma/pistol))
		. *= 0.5
	. *= 1 - user.grip_assistance()
	. *= clamp(1 - (skill - SKILL_BASIC) * 0.15, 0.55, 1.15)

/obj/item/gun/proc/process_accuracy(obj/projectile, mob/living/user, atom/target, burst, held_twohanded)
	var/obj/item/projectile/P = projectile
	if(!istype(P))
		return //default behaviour only applies to true projectiles

	var/acc_mod = burst_accuracy[min(burst, length(burst_accuracy))]
	var/disp_mod = dispersion[min(burst, length(dispersion))]
	if(quality_profile & QUALITY_SPREAD)
		disp_mod *= quality_handling(QUALITY_SPREAD)
	if(burst > 1 || recoil_until > world.time)
		var/kick = quality_handling(QUALITY_RECOIL)
		if(burst > 1 && kick != 1)
			acc_mod += max(0, burst_accuracy[1] - acc_mod) * (1 - kick)
			if(!(quality_profile & QUALITY_SPREAD))
				disp_mod -= max(0, disp_mod - dispersion[1]) * (1 - kick)
		var/vigor = user.skillset ? user.get_scaled_skill(SKILL_VIGOR) : SKILL_UNSKILLED
		var/control = 0.02 * clamp(vigor - SKILL_TRAINED, 0, SKILL_DEMIGOD - SKILL_TRAINED)
		if(burst > 1)
			if(vigor < SKILL_TRAINED)
				acc_mod -= 1
				disp_mod += 0.5
			else if(control)
				// Only compensate for kick added after the first shot.
				acc_mod += max(0, burst_accuracy[1] - acc_mod) * control
				disp_mod -= max(0, disp_mod - dispersion[1]) * control
		if(recoil_until > world.time)
			acc_mod -= min(2, (recoil_until - world.time) / 3) * (1 - control) * kick

	var/steadiness = user.get_poise()
	if(steadiness <= 75 && (burst > 1 || recoil_until > world.time))
		disp_mod += steadiness > 50 ? 0.25 : 0.5
	if(steadiness <= 25)
		acc_mod -= 2

	var/aim_penalty = 0
	var/wield_delay = 1
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		aim_penalty = (H.power_armour?.get_aim_penalty(H) || 0) - H.physiology_bonus("accuracy_points") - H.physiology_bonus("ranged_accuracy_points")
		wield_delay = H.physiology_multiplier("wield_delay")
		disp_mod += H.physiology_multiplier("gun_scatter") - 1

	var/held_time = max(0, world.time - last_handled)
	var/stood_still = world.time - (user.last_successful_step || 0)
	var/max_bonus = max(3, accuracy)
	var/skill = user.gun_accuracy_skill()
	// Training shortens the draw. Movement still resets a settled aim.
	if(skill >= SKILL_TRAINED)
		held_time += 1 SECOND
	stood_still = min(stood_still, held_time / wield_delay)

	stood_still = max(0, round(stood_still / 10) - 1)
	if(stood_still)
		acc_mod += min(max_bonus, stood_still)
	else
		var/snap_penalty = w_class - ITEM_SIZE_NORMAL + bulk
		if(snap_penalty > 0)
			snap_penalty *= 0.5
		acc_mod -= snap_penalty

	if(oversized_grip && user.mob_size < MOB_LARGE)
		acc_mod -= 3
		disp_mod += 1

	if(one_hand_penalty > 0 && !held_twohanded)
		var/penalty = grip_penalty(user, skill)
		acc_mod -= penalty
		disp_mod += penalty * 0.5

	if(user.aiming?.locked && user.aiming.aiming_with == src && user.aiming.aiming_at == target)
		acc_mod += 2

	acc_mod += user.ranged_accuracy_mods()
	acc_mod += accuracy + quality_accuracy()
	P.hitchance_mod = accuracy_power * acc_mod - aim_penalty
	P.dispersion = disp_mod

//does the actual launching of the projectile
/obj/item/gun/proc/process_projectile(obj/projectile, mob/user, atom/target, target_zone, params=null)
	var/obj/item/projectile/P = projectile
	if(!istype(P))
		return 0 //default behaviour only applies to true projectiles

	if(params)
		P.set_clickpoint(params)

	//shooting while in shock
	var/x_offset = 0
	var/y_offset = 0
	if(istype(user, /mob/living/carbon/human))
		var/mob/living/carbon/human/mob = user
		if(mob.shock_stage > 120)
			y_offset = rand(-2,2)
			x_offset = rand(-2,2)
		else if(mob.shock_stage > 70)
			y_offset = rand(-1,1)
			x_offset = rand(-1,1)

	apply_shot_quality(P)
	var/launched = !P.launch_from_gun(target, user, src, target_zone, x_offset, y_offset)

	if(launched)
		play_fire_sound(user,P)

	return launched


/obj/item/gun/proc/play_fire_sound(mob/user, obj/item/projectile/projectile)
	var/sound = fire_sound
	if (istype(projectile) && projectile.fire_sound)
		sound = projectile.fire_sound
	if (islist(sound))
		sound = pick(sound)
	var/volume = 50
	if (silenced)
		volume = 10
	else if(sound)
		SSai.record_noise(get_turf(user || src), isliving(user) ? user : null, TRUE)
	playsound(src, sound, volume, fire_sound_vary)


//Suicide handling.
/obj/item/gun/proc/handle_suicide(mob/living/user)
	if(!ishuman(user) || !user.IsHolding(src) || firing_burst || user.daemon_restricts_weapons())
		return
	var/mob/living/carbon/human/M = user
	if ((!waterproof && submerged()) || !special_check(M))
		return
	if (world.time < next_fire_time)
		if (world.time % 3)
			to_chat(M, SPAN_WARNING("\The [src] is not ready to fire again!"))
		return
	M.setClickCooldown((burst - 1) * burst_delay)
	next_fire_time = world.time + max(burst_delay + 1, fire_delay)
	if (safety())
		handle_click_safety(M)
		return

	last_safety_check = world.time
	admin_attacker_log(M, "is trying to commit suicide with \a [src]")
	user.visible_message(SPAN_WARNING("\The [M] pulls the trigger."))
	to_chat(M, SPAN_NOTICE("You feel \the [src] go off..."))

	var/obj/item/organ/brain = M.internal_organs_by_name[BP_BRAIN] || M.internal_organs_by_name[BP_POSIBRAIN]
	if(!brain)
		return
	var/bodypart = brain.parent_organ
	if (brain.parent_organ == BP_HEAD)
		bodypart = BP_MOUTH
	var/obj/item/blocked = M.get_clothing_coverage(bodypart)

	firing_burst = burst > 1
	for (var/i = 1 to burst)
		if(QDELETED(src) || QDELETED(M) || QDELETED(brain) || !M.IsHolding(src) || safety() || M.is_physically_disabled() || M.daemon_restricts_weapons() || (!waterproof && submerged()))
			break
		var/obj/item/projectile/in_chamber = consume_next_projectile(M)
		if (!in_chamber)
			handle_click_empty(M)
			break
		play_fire_sound(M, in_chamber)

		if (in_chamber.damage_type != DAMAGE_PAIN)
			in_chamber.on_hit(M, 0, brain.parent_organ)
			if (istype(in_chamber, /obj/item/projectile/ion))
				in_chamber.on_impact(M)
			if (in_chamber.damage != 0)
				M.apply_damage(in_chamber.damage * 2, in_chamber.damage_type, brain.parent_organ, in_chamber.damage_flags(), used_weapon = "Point blank shot in the mouth with \a [in_chamber]")
				var/dmgmultiplier
				if (prob (95))
					dmgmultiplier = rand(30, 50) / 10
				else
					dmgmultiplier = 0.5
				if (blocked)
					to_chat(M, SPAN_WARNING("A clear shot to your [bodypart] is blocked by the [blocked], significantly reducing damage to \the [brain.name]!"))
					dmgmultiplier = dmgmultiplier/5
				if (istype(brain, /obj/item/organ/internal/brain))
					var/obj/item/organ/internal/brain/notposi = brain
					notposi.take_internal_damage(in_chamber.damage*dmgmultiplier, 0)
				else
					brain.damage = brain.damage + (in_chamber.damage*dmgmultiplier)
		else
			M.apply_effect(110, EFFECT_PAIN, 0)
		if(istype(src, /obj/item/gun/projectile))
			var/obj/item/gun/projectile/ballistic = src
			ballistic.finish_casing()
		qdel(in_chamber)
		update_icon()
		if (i < burst)
			sleep(burst_delay)

	if(QDELETED(src))
		return
	firing_burst = FALSE
	if(QDELETED(M))
		return
	var/delay = max(burst_delay+1, fire_delay)
	M.setClickCooldown(min(delay, DEFAULT_QUICK_COOLDOWN))
	next_fire_time = world.time + delay
	if (!QDELETED(brain) && brain.damage > brain.max_damage)
		brain.die()

/obj/item/gun/proc/scope()
	set category = "Actions"
	set name = "Use Scope"
	set popup_menu = 1

	toggle_scope(usr, scope_zoom)

/obj/item/gun/proc/toggle_scope(mob/user, zoom_amount=2.0)
	//looking through a scope limits your periphereal vision
	//still, increase the view size by a tiny amount so that sniping isn't too restricted to NSEW
	var/zoom_offset = round(world.view * zoom_amount)
	var/view_size = round(world.view + zoom_amount)

	if(zoom)
		unzoom(user)
		return

	zoom(user, zoom_offset, view_size)
	if(zoom)
		accuracy = scoped_accuracy
		if(user.skill_check(SKILL_GUNS, SKILL_TRAINED))
			accuracy += 1
		if(screen_shake)
			screen_shake = round(screen_shake*zoom_amount+1) //screen shake is worse when looking through a scope

//make sure accuracy and screen_shake are reset regardless of how the item is unzoomed.
/obj/item/gun/unzoom()
	..()
	accuracy = initial(accuracy)
	screen_shake = initial(screen_shake)

/obj/item/gun/proc/has_light_mount()
	if(istype(src, /obj/item/gun/energy/lasgun))
		return !istype(src, /obj/item/gun/energy/lasgun/laspistol) && !istype(src, /obj/item/gun/energy/lasgun/hotshot/volkite)
	if(istype(src, /obj/item/gun/energy/laser))
		return !istype(src, /obj/item/gun/energy/laser/mounted)
	var/static/list/compatible = list(
		/obj/item/gun/energy/longlas,
		/obj/item/gun/projectile/automatic/autogun,
		/obj/item/gun/projectile/automatic/slugrifle,
		/obj/item/gun/projectile/automatic/assault_rifle,
		/obj/item/gun/projectile/automatic/battlerifle,
		/obj/item/gun/projectile/automatic/bullpup_rifle,
		/obj/item/gun/projectile/automatic/l6_saw,
		/obj/item/gun/projectile/automatic/machine_pistol/boscelot,
		/obj/item/gun/projectile/automatic/merc_smg,
		/obj/item/gun/projectile/automatic/sec_smg
	)
	return is_type_in_list(src, compatible)

/obj/item/gun/use_tool(obj/item/tool, mob/user, list/click_params)
	if(tool.type != /obj/item/device/flashlight && !istype(tool, /obj/item/device/flashlight/upgraded) && !istype(tool, /obj/item/device/flashlight/maglight))
		return ..()
	if(!has_light_mount())
		return ..()
	if(weapon_light)
		to_chat(user, SPAN_WARNING("A flashlight is already fitted."))
		return TRUE
	if(user.unEquip(tool, src))
		weapon_light = tool
		verbs += /obj/item/gun/proc/remove_weapon_light
		if(weapon_light.on)
			weapon_light.on = FALSE
			weapon_light.set_flashlight()
			weapon_light.update_icon()
			switch_weapon_light(TRUE)
		to_chat(user, SPAN_NOTICE("You fit \the [tool] to \the [src]. Alt-click the gun in hand to switch the light."))
	return TRUE

// The gun emits the beam so it follows the carrier's facing.
/obj/item/gun/proc/switch_weapon_light(enabled)
	if(enabled)
		set_light(weapon_light.flashlight_range, weapon_light.flashlight_power, weapon_light.light_color, weapon_light.light_wedge)
	else
		set_light(0)

/obj/item/gun/AltClick(mob/user)
	if(!weapon_light || (user.get_active_hand() != src && user.get_inactive_hand() != src))
		return ..()
	if(!user.incapacitated() && isturf(user.loc))
		switch_weapon_light(!light_range)
		playsound(src, weapon_light.activation_sound, 40, TRUE)
	return TRUE

/obj/item/gun/proc/remove_weapon_light()
	set name = "Remove Flashlight"
	set category = "Equipment"
	set src in usr
	if(usr.incapacitated() || usr.get_active_hand() != src || weapon_light?.loc != src)
		return
	var/obj/item/device/flashlight/lamp = weapon_light
	lamp.dropInto(get_turf(usr))
	usr.put_in_hands(lamp)

/obj/item/gun/Exited(atom/movable/AM, atom/newloc)
	if(AM == weapon_light)
		switch_weapon_light(FALSE)
		weapon_light = null
		verbs -= /obj/item/gun/proc/remove_weapon_light
	return ..()

/obj/item/gun/examine(mob/user)
	. = ..()
	if(weapon_light)
		to_chat(user, SPAN_NOTICE("\The [weapon_light] is fitted and switched [light_range ? "on" : "off"]. Alt-click the held gun to switch it. Use Remove Flashlight under Equipment to detach it."))
	else if(has_light_mount())
		to_chat(user, SPAN_NOTICE("You can fit a flashlight to the barrel."))
	if(user.skill_check(SKILL_GUNS, SKILL_BASIC))
		if(length(firemodes) > 1)
			var/datum/firemode/current_mode = firemodes[sel_mode]
			to_chat(user, "The fire selector is set to [current_mode.name].")
	if(has_safety)
		to_chat(user, "The safety is [safety() ? "on" : "off"].")
	last_safety_check = world.time

/obj/item/gun/proc/switch_firemodes()
	if(firing_burst)
		return null

	var/next_mode = get_next_firemode()
	if(!next_mode || next_mode == sel_mode)
		return null

	var/datum/firemode/old_mode = firemodes[sel_mode]
	old_mode.restore_original_settings(src)

	sel_mode = next_mode
	var/datum/firemode/new_mode = firemodes[sel_mode]
	new_mode.apply_to(src)
	playsound(loc, selector_sound, 50, 1)
	return new_mode

/obj/item/gun/proc/get_next_firemode()
	if(length(firemodes) <= 1)
		return null
	. = sel_mode + 1
	if(. > length(firemodes))
		. = 1

/obj/item/gun/attack_self(mob/user)
	var/datum/firemode/new_mode = switch_firemodes(user)
	if(prob(20) && !user.skill_check(SKILL_GUNS, SKILL_BASIC))
		new_mode = switch_firemodes(user)
	if(new_mode)
		to_chat(user, SPAN_NOTICE("\The [src] is now set to [new_mode.name]."))

/obj/item/gun/proc/toggle_safety(mob/user)
	if (user?.is_physically_disabled())
		to_chat(user, SPAN_WARNING("You can't do this right now!"))
		return

	safety_state = !safety_state
	update_icon()
	if(user)
		user.visible_message(SPAN_WARNING("[user] switches the safety of \the [src] [safety_state ? "on" : "off"]."), SPAN_NOTICE("You switch the safety of \the [src] [safety_state ? "on" : "off"]."), range = 3)
		last_safety_check = world.time
		playsound(src, 'sound/weapons/flipblade.ogg', 15, 1)


/obj/item/gun/verb/toggle_safety_verb()
	set name = "Toggle Gun Safety"
	set category = "Actions"
	set src in usr
	if (usr.incapacitated())
		to_chat(usr, SPAN_WARNING("You're in no condition to do that."))
		return
	var/obj/item/gun/gun = usr.get_active_hand()
	if (!istype(gun))
		gun = usr.get_inactive_hand()
		if (!istype(gun))
			to_chat(usr, SPAN_WARNING("You need a gun in your hands to do that."))
			return
	gun.toggle_safety(usr)


/obj/item/gun/proc/toggle_calib(mob/user)
	if (user?.is_physically_disabled())
		to_chat(user, SPAN_WARNING("You can't do this right now!"))
		return

	if(user && user.IsHolding(src))
		var/active = user.get_active_hand() == src
		if(!do_after(user, 10 SECONDS, src, DO_PUBLIC_UNIQUE) || QDELETED(src))
			return
		if((active ? user.get_active_hand() : user.get_inactive_hand()) != src)
			return
		user.visible_message(SPAN_WARNING("[user] finishes calibrating \the [src]."), SPAN_NOTICE("You calibrate \the [src]. It should be more reliable now."), range = 4)
		calibrated = TRUE
		calibration_penalty = initial(calibration_penalty)
		playsound(src, 'sound/weapons/guns/interaction/rifle_boltforward.ogg', 25, 1)


/obj/item/gun/verb/toggle_calib_verb()
	set name = "Calibrate Weapon"
	set category = "Actions"
	set src in usr
	if (usr.incapacitated())
		to_chat(usr, SPAN_WARNING("You're in no condition to do that."))
		return
	var/obj/item/gun/gun = usr.get_active_hand()
	if (!istype(gun))
		gun = usr.get_inactive_hand()
		if (!istype(gun))
			to_chat(usr, SPAN_WARNING("You need a gun in your hands to do that."))
			return
	playsound(src, 'sound/weapons/guns/interaction/rifle_load.ogg', 25, 1)
	gun.toggle_calib(usr)


/obj/item/gun/CtrlClick(mob/user)
	if(loc == user)
		toggle_safety(user)
		return TRUE
	return ..()

/obj/item/gun/proc/safety()
	return has_safety && safety_state

/obj/item/gun/equipped(mob/user, slot)
	..()
	if(weapon_light && light_range && slot != slot_l_hand && slot != slot_r_hand)
		switch_weapon_light(FALSE)
	update_icon()
	last_handled = world.time

/obj/item/gun/on_active_hand()
	last_handled = world.time

/obj/item/gun/on_disarm_attempt(mob/target, mob/attacker)
	var/list/turfs = list()
	for(var/turf/T in view())
		turfs += T
	if(length(turfs))
		var/turf/shoot_to = pick(turfs)
		target.visible_message(SPAN_DANGER("\The [src] goes off during the struggle!"))
		afterattack(shoot_to,target)
		return 1

/obj/item/gun/proc/check_accidents(mob/living/user, message = "[user] fumbles with \the [src] and it goes off!",skill_path = gun_skill, fail_chance = 20, no_more_fail = safety_skill, factor = 2)
	// Mob deletion drops inventory after disposing of the skillset.
	if(istype(user) && istype(user.skillset))
		if(!safety() && prob(user.skill_fail_chance(skill_path, fail_chance, no_more_fail, factor)) && special_check(user))
			user.visible_message(SPAN_WARNING(message))
			var/list/targets = list(user)
			targets += trange(2, get_turf(src))
			var/picked = pick(targets)
			afterattack(picked, user)
			return 1
