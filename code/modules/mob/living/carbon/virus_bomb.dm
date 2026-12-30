/obj/item/ordo_culture
	name = "Exterminatus culture"
	desc = "A red glass ampoule bearing the seal of the Inquisition."
	icon = 'icons/map_project/port/plague_potions.dmi'
	icon_state = "ordo"
	w_class = ITEM_SIZE_SMALL

/obj/item/ordo_culture/xenos
	name = "Corporaptor hominis culture"
	desc = "A violet ampoule stamped with the seal of the Ordo Xenos."
	icon_state = "xenos"

/obj/item/ordo_culture/examine(mob/user)
	. = ..()
	if(istype(src, /obj/item/ordo_culture/xenos))
		to_chat(user, SPAN_NOTICE("For use in a virus bomb. Weakens Tyranid bioforms for one hour."))
	else
		to_chat(user, SPAN_DANGER("For use in a virus bomb. Lethal to exposed personnel. Full body coverage and a gas mask buy one minute."))

/obj/structure/virus_bomb
	name = "Inquisitorial virus bomb"
	desc = "The seal of the Inquisition is set into the casing above a timer and an ampoule socket."
	icon = 'icons/map_project/port/ordo_bomb.dmi'
	icon_state = "idle"
	density = TRUE
	anchored = FALSE
	var/obj/item/payload
	var/fires_at = 0

/obj/structure/virus_bomb/Initialize()
	. = ..()
	payload = new /obj/item/ordo_culture(src)

/obj/structure/virus_bomb/Destroy()
	QDEL_NULL(payload)
	return ..()

/obj/structure/virus_bomb/examine(mob/user)
	. = ..()
	to_chat(user, SPAN_NOTICE("Loaded with [payload]."))
	if(fires_at)
		to_chat(user, SPAN_DANGER("Armed. [ceil(max(0, fires_at - world.time) / 10)] seconds remaining."))
	else
		to_chat(user, SPAN_WARNING("Fit an ampoule or a bottle containing at least five units of one culture. Use an empty hand to set the timer. Once armed, the timer cannot be stopped."))

/obj/structure/virus_bomb/proc/culture_type(obj/item/I)
	if(istype(I, /obj/item/ordo_culture))
		return I.type
	var/obj/item/reagent_containers/C = I
	if(istype(C) && length(C.reagents?.reagent_list) == 1)
		var/datum/reagent/plague_culture/R = C.bomb_culture()
		return R?.kind

/obj/structure/virus_bomb/use_tool(obj/item/I, mob/living/user, list/click_params)
	if(!istype(I, /obj/item/ordo_culture) && !istype(I, /obj/item/reagent_containers))
		return ..()
	if(fires_at || !culture_type(I))
		to_chat(user, SPAN_WARNING(fires_at ? "The socket is locked." : "The bomb requires a single culture, at least five units."))
		return TRUE
	if(user.unEquip(I, src))
		payload.forceMove(get_turf(src))
		payload = I
		user.visible_message(SPAN_WARNING("[user] loads [I] into [src]."))
	return TRUE

/obj/structure/virus_bomb/attack_hand(mob/living/user)
	if(!istype(user) || !user.Adjacent(src) || user.incapacitated())
		return
	if(fires_at)
		examine(user)
		return
	var/obj/item/selected = payload
	var/delay = input(user, "Seconds until detonation (10 to 600)", name, 60) as null|num
	if(isnull(delay) || delay < 10 || delay > 600 || QDELETED(src) || fires_at || selected != payload || !user.Adjacent(src) || user.incapacitated())
		return
	delay = round(delay)
	if(alert(user, "Release [payload] in [delay] seconds? The cloud lasts two minutes. You cannot stop the timer.", name, "Cancel", "Arm") != "Arm")
		return
	if(QDELETED(src) || selected != payload || !user.Adjacent(src) || user.incapacitated() || !arm_bomb(delay))
		return
	log_and_message_admins("armed [src] with [payload] for [delay] seconds at [log_info_line(src)].", user)

/obj/structure/virus_bomb/proc/arm_bomb(delay)
	if(fires_at || delay < 10 || delay > 600 || !isturf(loc) || !culture_type(payload))
		return FALSE
	fires_at = world.time + delay SECONDS
	icon_state = "armed"
	visible_message(SPAN_DANGER("[src] begins counting down from [delay] seconds!"))
	addtimer(new Callback(src, PROC_REF(release_cloud)), delay SECONDS)
	return TRUE

/obj/structure/virus_bomb/proc/release_cloud()
	if(!fires_at || world.time < fires_at)
		return
	var/turf/T = get_turf(src)
	var/kind = culture_type(payload)
	if(T && kind)
		playsound(T, pick(GLOB.explosion_sound), 100, TRUE)
		visible_message(SPAN_DANGER("[src] bursts open in a billowing cloud!"))
		new /datum/virus_cloud(T, kind)
	qdel(src)

/obj/effect/virus_mist
	name = "acrid mist"
	icon = 'icons/effects/96x96.dmi'
	icon_state = "smoke"
	pixel_x = -32
	pixel_y = -32
	color = "#acbd79"
	alpha = 130
	mouse_opacity = 0
	anchored = TRUE

/obj/effect/virus_mist/Initialize()
	. = ..()
	animate(src, alpha = 0, time = 3 SECONDS)
	QDEL_IN(src, 3 SECONDS)

// The associative list doubles as a flood queue. Never put the effect into gas mixtures.
/datum/virus_cloud
	var/kind
	var/expires
	var/list/reached = list()
	var/list/blocked = list()
	var/list/exposed = list()
	var/cursor = 1
	var/retry = 1
	var/next_exposure = 0

/datum/virus_cloud/New(turf/origin, culture)
	..()
	kind = culture
	expires = world.time + 2 MINUTES
	reached[origin] = TRUE
	new /obj/effect/virus_mist(origin)
	advance()

/datum/virus_cloud/Destroy()
	reached = null
	blocked = null
	exposed = null
	return ..()

/datum/virus_cloud/proc/expand(turf/T)
	if(!T || T.density)
		return
	for(var/direction in GLOB.cardinal)
		var/turf/N = get_step(T, direction)
		if(!istype(N, /turf/simulated) || N.density || reached[N])
			continue
		if(SSair.air_blocked(T, N) & AIR_BLOCKED)
			blocked[T] = TRUE
			continue
		reached[N] = TRUE

/datum/virus_cloud/proc/advance()
	if(world.time >= expires)
		qdel(src)
		return
	// Recheck a bounded number of closed doors. Each turf enters the queue once.
	var/end = min(length(reached), cursor + 255)
	while(cursor <= end)
		var/turf/T = reached[cursor++]
		expand(T)
	if(world.time >= next_exposure)
		next_exposure = world.time + 1 SECOND
		for(var/i = 1 to min(32, length(blocked)))
			if(retry > length(blocked))
				retry = 1
			expand(blocked[retry++])
		for(var/mob/living/carbon/human/H in GLOB.human_mobs)
			if(H.stat == DEAD || exposed[H] || (H.status_flags & GODMODE))
				continue
			var/turf/site = get_turf(H)
			if(!site || !reached[site] || H.isSynthetic() || H.is_zombie())
				continue
			if(isnull(exposed[H]))
				to_chat(H, SPAN_DANGER("An acrid mist rolls over you!"))
				if(expires - world.time >= 3 SECONDS)
					new /obj/effect/virus_mist(site)
				exposed[H] = FALSE
			if(H.virus_mask_holds())
				continue
			exposed[H] = TRUE
			H.receive_bomb_culture(kind)
	addtimer(new Callback(src, PROC_REF(advance)), 2)

/obj/item/clothing/mask/gas
	var/corrodes_at = 0

/mob/living/carbon/human/proc/virus_mask_holds()
	var/obj/item/clothing/mask/gas/mask = wear_mask
	if(!istype(mask) || !(mask.item_flags & ITEM_FLAG_AIRTIGHT) || (get_covered_body_parts() & FULL_BODY) != FULL_BODY)
		return FALSE
	if(!mask.corrodes_at)
		mask.corrodes_at = world.time + 1 MINUTE
		to_chat(src, SPAN_DANGER("The rubber around your mask begins to blister! The seal will last about a minute."))
		addtimer(new Callback(mask, TYPE_PROC_REF(/obj/item/clothing/mask/gas, corrode_seal)), 1 MINUTE)
	return world.time < mask.corrodes_at

/obj/item/clothing/mask/gas/proc/corrode_seal()
	visible_message(SPAN_DANGER("The seals on [src] disintegrate!"))
	qdel(src)

/mob/living/carbon/human
	var/corporaptor_until = 0
	var/ordo_ticks = 0

/mob/living/carbon/human/proc/receive_bomb_culture(kind)
	if(stat == DEAD || isSynthetic() || is_zombie() || (status_flags & GODMODE))
		return
	if(kind == /obj/item/ordo_culture/xenos)
		if(!is_purestrain())
			return
		corporaptor_until = REALTIMEOFDAY + 1 HOUR
		set_physiology_modifiers("corporaptor", list("max_health" = 0.75, "pain" = 1.25))
		to_chat(src, SPAN_DANGER("Your limbs grow weak and every wound throbs."))
	else if(kind == /obj/item/ordo_culture)
		if(is_purestrain() || get_skill_value(SKILL_VIGOR) >= SKILL_DEMIGOD || ordo_ticks)
			return
		ordo_ticks = 12
		share_infection_favour(kind)
		to_chat(src, SPAN_DANGER("Your throat closes up. Blood fills your mouth!"))
		ordo_sickness()
	else if(ispath(kind, /datum/plague))
		try_plague(kind)

/mob/living/carbon/human/proc/ordo_sickness()
	if(stat == DEAD || (status_flags & GODMODE) || isSynthetic() || is_purestrain())
		ordo_ticks = 0
		return
	adjustToxLoss(12)
	adjustBrainLoss(maxhealth * 0.12)
	if(--ordo_ticks > 0)
		addtimer(new Callback(src, PROC_REF(ordo_sickness)), 2 SECONDS)
