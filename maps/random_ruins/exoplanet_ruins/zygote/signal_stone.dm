GLOBAL_LIST_EMPTY(signal_stones)

#define SIGNAL_BARE 0
#define SIGNAL_FRAMED 1
#define SIGNAL_SEALED 2

/obj/item/signal_stone
	name = "black stone"
	desc = "A shaft of black stone. Its faces are smooth, down to the narrow edge where they meet."
	icon = 'icons/map_project/port/signal_stone.dmi'
	icon_state = "stone"
	item_state = "briefcase"
	w_class = ITEM_SIZE_GARGANTUAN
	throw_range = 1
	randpixel = 0
	var/casket = SIGNAL_BARE
	var/list/understood = list()
	var/next_pulse = 0
	var/camp_z

/obj/item/signal_stone/Initialize()
	. = ..()
	if(istype(get_area(src), /area/map_template/zygote_lab))
		camp_z = z
	GLOB.signal_stones += src
	START_PROCESSING(SSobj, src)

/obj/item/signal_stone/Destroy()
	GLOB.signal_stones -= src
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/item/signal_stone/get_storage_cost()
	return ITEM_SIZE_NO_CONTAINER

/obj/item/signal_stone/add_blood(mob/living/carbon/human/M)
	return FALSE

/obj/item/signal_stone/attack_hand(mob/user)
	if(camp_z && casket == SIGNAL_BARE && user.Adjacent(src))
		awaken_zygote(user, camp_z)
	if(casket != SIGNAL_SEALED)
		to_chat(user, SPAN_WARNING("You can drag it, but you can't get a grip to lift it."))
		return TRUE
	return ..()

/obj/item/signal_stone/mob_can_equip(mob/M, slot, disable_warning = FALSE, force = FALSE)
	return casket == SIGNAL_SEALED && ..()

/obj/item/signal_stone/proc/shielded()
	if(casket == SIGNAL_SEALED)
		return TRUE
	var/atom/container = loc
	while(container && !isturf(container))
		if(istype(container, /obj/structure/closet/crate))
			var/obj/structure/closet/crate/crate = container
			if(!crate.opened)
				return TRUE
		container = container.loc
	return FALSE

/obj/item/signal_stone/proc/in_closed_locker()
	var/obj/structure/closet/locker = loc
	return istype(locker) && !locker.opened && !istype(locker, /obj/structure/closet/crate) && !istype(locker, /obj/structure/closet/coffin)

/obj/item/signal_stone/Process()
	if(world.time < next_pulse || shielded())
		return
	next_pulse = world.time + 2 SECONDS
	var/turf/origin = get_turf(src)
	if(!origin)
		return
	for(var/mob/living/carbon/human/H in range(7, origin))
		if(!H.signal_infected && H.signal_sighted() && (origin in view(7, H)))
			H.see_signal_stone(2, src)

/obj/item/signal_stone/examine(mob/user, distance, is_adjacent)
	. = ..()
	if(casket == SIGNAL_SEALED)
		to_chat(user, "The weld can be cut with a lit welder once the casket is on the ground.")
		return
	var/mob/living/carbon/human/H = user
	if(!istype(H) || !H.signal_sighted() || shielded() || !(src in view(7, H)))
		return
	H.see_signal_stone(3, src)
	H.shake_animation(4)
	shake_camera(H, 4, 1)
	H.visible_message(SPAN_NOTICE("[H] shudders."), SPAN_DANGER("A shudder runs through you."))
	if(!(weakref(H) in understood))
		if(!H.attribute_check(SKILL_SCIENCE, 12))
			return
		understood += weakref(H)
	to_chat(H, SPAN_NOTICE("The pressure eases when you break sight of the stone. A shut locker makes the voice easier to resist. A closed crate blocks it entirely. Fit five metal sheets around it and weld the seams to carry it safely."))

/obj/item/signal_stone/use_tool(obj/item/tool, mob/living/user, list/click_params)
	if(!isturf(loc) || !user.Adjacent(src))
		return ..()
	if(casket == SIGNAL_BARE && istype(tool, /obj/item/stack/material))
		if(!(weakref(user) in understood))
			to_chat(user, SPAN_WARNING("Study the stone first. You don't know how to enclose it."))
			return TRUE
		var/obj/item/stack/material/sheets = tool
		if(!(sheets.material?.name in list(MATERIAL_STEEL, MATERIAL_IRON, MATERIAL_PLASTEEL, MATERIAL_ALUMINIUM, MATERIAL_TITANIUM, MATERIAL_COPPER, MATERIAL_GOLD, MATERIAL_SILVER, MATERIAL_PLATINUM, MATERIAL_ELECTRUM, MATERIAL_VOX)))
			to_chat(user, SPAN_WARNING("You need metal sheets."))
			return TRUE
		if(!sheets.use(5))
			to_chat(user, SPAN_WARNING("You need five sheets."))
			return TRUE
		casket = SIGNAL_FRAMED
		icon_state = "frame"
		name = "unfinished metal casket"
		desc = "Unwelded metal plates surround a wedge of black stone. A gap runs the length of the lid."
		to_chat(user, SPAN_WARNING("You fit the plates together. You can still see the stone through the seam."))
		return TRUE
	if(casket != SIGNAL_BARE && isWelder(tool))
		if(casket == SIGNAL_FRAMED && !(weakref(user) in understood))
			to_chat(user, SPAN_WARNING("Study the exposed stone before you seal the casket."))
			return TRUE
		var/obj/item/weldingtool/welder = tool
		if(!welder.remove_fuel(1, user))
			return TRUE
		if(casket == SIGNAL_FRAMED)
			casket = SIGNAL_SEALED
			icon_state = "sealed"
			name = "welded metal casket"
			desc = "A massive metal casket with recessed grips. A continuous weld runs around the lid."
			STOP_PROCESSING(SSobj, src)
			to_chat(user, SPAN_NOTICE("You weld the casket shut. The pressure lifts."))
		else
			casket = SIGNAL_BARE
			icon_state = initial(icon_state)
			name = initial(name)
			desc = initial(desc)
			START_PROCESSING(SSobj, src)
			to_chat(user, SPAN_DANGER("You cut through the welds and strip the plates away."))
		return TRUE
	return ..()

#undef SIGNAL_BARE
#undef SIGNAL_FRAMED
#undef SIGNAL_SEALED
