/obj/item/projectile/bullet/pellet/fragment
	damage = 22
	armor_penetration = 31
	range_step = 2 //controls damage falloff with distance. projectiles lose a "pellet" each time they travel this distance. Can be a non-integer.

	base_spread = 0 //causes it to be treated as a shrapnel explosion instead of cone
	spread_step = 40

	silenced = TRUE
	fire_sound = null
	no_attack_log = TRUE
	muzzle_type = null
	embed = TRUE // Maybe test out removing embed later. Be kinda silly for people in power armor to have to do surgery after an explosion. Or modify the code to not embed unless full pen?

/obj/item/projectile/bullet/pellet/fragment/strong
	damage = 37
	armor_penetration = 33

/obj/item/grenade/frag
	name = "fragmentation grenade"
	desc = "A military fragmentation grenade, designed to explode in a deadly shower of fragments, while avoiding massive structural damage."
	icon_state = "frggrenade"

	var/list/fragment_types = list(/obj/item/projectile/bullet/pellet/fragment = 1)
	var/num_fragments = 45  //total number of fragments produced by the grenade
	var/explosion_size = 2   //size of the center explosion

	//The radius of the circle used to launch projectiles. Lower values mean less projectiles are used but if set too low gaps may appear in the spread pattern
	var/spread_range = 7 //leave as is, for some reason setting this higher makes the spread pattern have gaps close to the epicenter

	var/bundle_count = 1
	var/bundle_binding

// Webley Mk15 art from cmss13-devs/cmss13 (CM-SS13 Development Team, CC BY-SA 3.0).
/obj/item/grenade/frag/stick
	name = "Krieg stick grenade"
	desc = "A Death Korps field grenade with a stronger blast and a lighter fragmentation sleeve."
	icon = 'icons/map_project/port/krieg.dmi'
	icon_state = "grenade_stick"
	item_icons = list(slot_l_hand_str = 'icons/map_project/port/krieg.dmi', slot_r_hand_str = 'icons/map_project/port/krieg.dmi')
	item_state_slots = list(slot_l_hand_str = "stick_l", slot_r_hand_str = "stick_r")
	explosion_size = 3
	num_fragments = 30

/obj/item/grenade/frag/proc/bundle_limit()
	// Launcher shells, detpacks and other specialist charges inherit from frag too.
	switch(type)
		if(/obj/item/grenade/frag, /obj/item/grenade/frag/stick)
			return 3
		if(/obj/item/grenade/frag/high_yield/krak)
			return 2
	return 0

/obj/item/grenade/frag/examine(mob/user, distance)
	. = ..()
	if(active || !bundle_limit())
		return
	if(!bundle_binding)
		to_chat(user, SPAN_NOTICE("Duct tape or cable can bind matching grenades together."))
	else if(bundle_count < bundle_limit())
		to_chat(user, SPAN_NOTICE("The [bundle_binding] has room for another matching grenade."))

/obj/item/grenade/frag/use_tool(obj/item/W, mob/living/user, list/click_params)
	var/limit = bundle_limit()
	var/obj/item/stack/cable_coil/coil = W
	if(!limit || !(istype(W, /obj/item/tape_roll) || istype(coil) || istype(W, /obj/item/grenade)))
		return ..()
	if(active || W == src || user.get_active_hand() != W || (!isturf(loc) && !user.IsHolding(src)))
		to_chat(user, SPAN_WARNING("Use an unprimed grenade in your free hand or on the ground."))
		return TRUE
	if(!istype(W, /obj/item/grenade))
		if(bundle_binding)
			to_chat(user, SPAN_WARNING("This grenade is already bound."))
			return TRUE
		if(istype(coil))
			if(!coil.use(1))
				return TRUE
			bundle_binding = "cable"
		else
			var/obj/item/tape_roll/roll = W
			if(!roll.use_strip())
				return TRUE
			playsound(src, 'sound/effects/tape.ogg', 25)
			bundle_binding = "tape"
		update_icon()
		add_fingerprint(user)
		to_chat(user, SPAN_NOTICE("You wrap [src] in [bundle_binding]. Use a matching grenade on it to start a bundle."))
		return TRUE
	if(!bundle_binding)
		to_chat(user, SPAN_WARNING("Wrap the first grenade in duct tape or cable."))
		return TRUE
	if(bundle_count >= limit)
		to_chat(user, SPAN_WARNING("The bundle cannot hold another grenade."))
		return TRUE
	var/obj/item/grenade/frag/other = W
	if(W.type != type || other.active || other.bundle_count != 1)
		to_chat(user, SPAN_WARNING("You need a single unprimed grenade of the same type."))
		return TRUE
	if(!user.unEquip(other, src))
		return TRUE
	qdel(other)
	bundle_count++
	var/extra = bundle_count - 1
	var/factor = 1 + 0.5 * extra
	w_class = initial(w_class) + extra
	throw_range = round(initial(throw_range) * (extra == 1 ? 0.65 : 0.45), 1)
	explosion_size = initial(explosion_size) * factor
	num_fragments = round(initial(num_fragments) * factor, 1)
	SetName("bundle of [bundle_count] [initial(name)]s")
	add_fingerprint(user)
	update_icon()
	to_chat(user, SPAN_NOTICE("You secure another grenade with the [bundle_binding]."))
	return TRUE

/obj/item/grenade/frag/on_update_icon()
	..()
	if(!bundle_binding)
		return
	ClearOverlays()
	for(var/i in 2 to bundle_count)
		var/image/copy = image(icon = icon, icon_state = icon_state)
		var/side = i == 2 ? 1 : -1
		if(type == /obj/item/grenade/frag/stick)
			copy.pixel_x = 3 * side
			copy.pixel_y = -2 * side
		else
			copy.pixel_x = 6 * side
		AddOverlays(copy)
	AddOverlays(image(icon = 'icons/map_project/port/krieg.dmi', icon_state = "wrap_[initial(icon_state)]_[bundle_count]"))

/obj/item/grenade/frag/activate(mob/living/user)
	if(active)
		return
	var/previous_state = icon_state
	..()
	// Most specialist grenades have no armed state.
	if(!bundle_limit())
		icon_state = previous_state
	if(bundle_binding)
		update_icon()

/obj/item/grenade/frag/detonate(mob/living/user)
	..()

	var/turf/O = get_turf(src)
	if(!O) return

	// A knockdown from the blast doesn't mean they dived onto the grenade.
	var/list/covering = list()
	if(loc == O)
		for(var/mob/living/M in O)
			if(M.lying)
				covering += M
	if(explosion_size)
		on_explosion(O)

	fragmentate(O, num_fragments, spread_range, fragment_types, exact_count = !!bundle_limit(), covering = covering)

	qdel(src)


/obj/proc/fragmentate(turf/T=get_turf(src), fragment_number = 30, spreading_range = 5, list/fragtypes=list(/obj/item/projectile/bullet/pellet/fragment), exact_count = FALSE, mob/living/exclude, list/covering)
	set waitfor = 0
	var/list/target_turfs = getcircle(T, spreading_range)
	var/directions = length(target_turfs)
	if(!directions)
		return
	var/fragments_per_projectile = round(fragment_number / directions)
	var/remainder = exact_count ? rand(0, directions - 1) : 0
	var/atom/container = loc
	var/source_name = name
	var/mob/living/carrier
	var/atom/current = container
	for(var/depth in 1 to 3)
		if(!current || isturf(current))
			break
		if(isliving(current))
			carrier = current
			break
		current = current.loc
	var/ray = covering ? rand(0, 3) : 0

	for(var/turf/O in target_turfs)
		// Spread the remainder over the same rays. Rounding every ray hides small changes in yield.
		if(exact_count)
			remainder += fragment_number
			fragments_per_projectile = round(remainder / directions)
			remainder %= directions
			if(!fragments_per_projectile)
				continue
		sleep(0)
		var/fragment_type = pickweight(fragtypes)
		var/obj/item/projectile/P = new fragment_type(T)
		P.is_fragment = TRUE
		if(istype(P, /obj/item/projectile/bullet/pellet))
			var/obj/item/projectile/bullet/pellet/cluster = P
			cluster.pellets = fragments_per_projectile
		P.shot_from = source_name
		P.hitchance_mod = 50

		P.launch(O)

		if(carrier && carrier != exclude && get_turf(carrier) == T)
			P.attack_mob(carrier, 0, 25)

		// A standing body on the source tile intercepts about a quarter of a grenade's rays.
		ray++
		for(var/mob/living/M in T)
			if(M == exclude || M == carrier)
				continue
			if(covering ? (M in covering) : (M.lying && isturf(container)))
				P.attack_mob(M, 0, 5)
			else if(!covering || !(ray % 4))
				P.attack_mob(M, 0, 50)

/obj/item/grenade/frag/proc/on_explosion(turf/O)
	if(explosion_size)
		explosion(O, explosion_size, EX_ACT_LIGHT, 0)

/obj/item/grenade/frag/shell
	name = "fragmentation grenade"
	desc = "A light fragmentation grenade, designed to be fired from a launcher. It can still be activated and thrown by hand if necessary."
	icon_state = "fragshell"

	num_fragments = 40 //less powerful than a regular frag grenade

/obj/item/grenade/frag/high_yield
	name = "fragmentation bomb"
	desc = "Larger and heavier than a standard fragmentation grenade, this device is extremely dangerous. It cannot be thrown as far because of its weight."
	icon_state = "frag"

	w_class = ITEM_SIZE_NORMAL
	throw_speed = 3
	throw_range = 7

	fragment_types = list(/obj/item/projectile/bullet/pellet/fragment=1,/obj/item/projectile/bullet/pellet/fragment/strong=4)
	num_fragments = 50  //total number of fragments produced by the grenade
	explosion_size = 2

/obj/item/grenade/frag/high_yield/on_explosion(turf/O)
	if(explosion_size)
		explosion(O, round(explosion_size * 1.5), EX_ACT_HEAVY, 0) //has a chance to blow a hole in the floor

/obj/item/grenade/frag/high_yield/krak
	name = "Krak Grenade"
	desc = "A potent anti armor grenade used by the Imperium of Man, mind the blast radius."
	icon_state = "krak_grenade"
	fragment_types = list(/obj/item/projectile/bullet/pellet/fragment/strong=1)
	explosion_size = 3
	throw_range = 5
	num_fragments = 40
	w_class = ITEM_SIZE_NORMAL

/obj/item/grenade/frag/high_yield/krak/detpack
	name = "Det Pack"
	desc = "A standard issue imperial detpack, while simple these explosives when combined with grenades or further detpacks are capable of destroying even baneblades. Stand well clear!"
	explosion_size = 4
	num_fragments = 45 // Same number as a krak grenade but larger explosion radius and can destroy floor tiles.
	throw_range = 3
	throw_speed = 2
	w_class = ITEM_SIZE_LARGE // So nobody carries 10 of them and blows up the entire ship in a minute.
	icon = 'icons/obj/assemblies.dmi'
	icon_state = "plastic-explosive0"
	item_state = "plasticx"

/obj/item/grenade/frag/high_yield/krak/detpack/on_explosion(turf/O)
	if(explosion_size)
		explosion(O, round(explosion_size * 1.5), EX_ACT_HEAVY, 0, turf_breaker = TRUE)

/obj/item/grenade/frag/high_yield/krak2
	name = "Mechanicus Krak Grenade"
	desc = "An incredibly dangerous and unstable plasma-enchanced Krak Grenade. Stand well clear!"
	icon_state = "krak_grenade"
	fragment_types = list(/obj/item/projectile/bullet/pellet/fragment/strong=1)
	explosion_size = 4
	num_fragments = 30 // Mechanicus make it more anti-armor but worse at fragmentation.
	w_class = ITEM_SIZE_SMALL

/obj/item/grenade/frag/homemade
	name = "Pipe Grenade"
	desc = "A low yield explosive used by miners to clear out caves and demolish stone."
	icon_state = "fire_grenade"
	explosion_size = 1
	num_fragments = 30
	throw_speed = 4.5
	throw_range = 8
	w_class = ITEM_SIZE_SMALL

/obj/item/grenade/frag/high_yield/plasma
	name = "Plasma Grenade"
	desc = "A highly lethal plasma grenade, which fires a burst of high-energy plasma when detonating."
	icon_state = "smoke1"
	fragment_types = list(/obj/item/projectile/energy/ion/plasma/pellet=1)
	explosion_size = 2
	num_fragments = 40
	throw_speed = 3
	throw_range = 6
	w_class = ITEM_SIZE_SMALL

/obj/item/grenade/frag/high_yield/plasma/on_explosion(turf/O)
	if(explosion_size)
		explosion(O, round(explosion_size * 1.5), EX_ACT_HEAVY, 0, turf_breaker = TRUE)

/obj/item/grenade/frag/makeshift
	name = "improvised explosive device"
	desc = "An aluminum can with a wire fuse leading inside of it. Partially guaranteed to blow your mind AND hands!"
	icon_state = "ghetto"
	arm_sound = 'sound/effects/flare.ogg'

	num_fragments = 20  // Its a /can/ , not nearly as strong as an industrially produced grenade.
	explosion_size = 1

	det_time = 3

	var/shrapnel_reinforced = 0 //But, with some patience, you can make it worth your time.

	var/possible_reinforcements = list(
		/obj/item/ammo_casing,
		/obj/item/material/coin,
		/obj/item/material/shard,
		/obj/item/reagent_containers/syringe,
		/obj/item/pen,
		/obj/item/material/knife/table,
		/obj/item/material/kitchen/utensil
		)

/obj/item/grenade/frag/makeshift/Initialize()
	det_time = rand(5,100) // Fuse is randomized.
	. = ..()

/obj/item/grenade/frag/makeshift/use_tool(obj/item/W, mob/living/user, list/click_params)
	if(isScrewdriver(W)) //overrides the act to screwdrive a grenade to set its fuse.
		to_chat(user, SPAN_WARNING("You can't adjust the timer on \the [src]!"))
		return TRUE

	if (is_type_in_list(W, possible_reinforcements))
		if(shrapnel_reinforced<10) //you can only add 10 items inside the can
			user.visible_message(
				SPAN_WARNING("\The [user] pries \the [src] open and drops \a [W] inside."),
				SPAN_DANGER("You open \the [src], carefully adding \a [W] before sealing the lid again."),
				SPAN_WARNING("You hear a metallic crack, followed by clinking.")
			)
			num_fragments += rand(1,2) // add 1 to 2 pellets. If you're /REALLY/ lucky, you'll end up with something similar to a standard grenade
			shrapnel_reinforced += 1
			qdel(W)
		else
			to_chat(user, SPAN_WARNING("You can't add any more items to \the [src]!"))
		return TRUE

	return ..()
