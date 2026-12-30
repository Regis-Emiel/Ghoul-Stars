/obj/item/device/auspecs
	name = "field auspecs"
	desc = "A hand-held motion detector with a green phosphor screen. It picks up movement through walls."
	icon = 'icons/obj/tools/atmos_analyzer.dmi'
	icon_state = "atmos"
	item_state = "analyzer"
	w_class = ITEM_SIZE_SMALL
	slot_flags = SLOT_BELT
	item_flags = ITEM_FLAG_NO_BLUDGEON
	obj_flags = OBJ_FLAG_CONDUCTIBLE
	matter = list(MATERIAL_STEEL = 500, MATERIAL_GLASS = 500)
	var/pulse_range = 8

/obj/item/device/auspecs/tactical
	name = "tactical auspecs"
	pulse_range = 11

/obj/item/device/auspecs/artificer
	name = "artificer auspecs"
	pulse_range = 14

/obj/item/device/auspecs/Initialize()
	. = ..()
	var/static/list/faces = list()
	var/key = "[pulse_range]"
	if(!faces[key])
		var/icon/face = icon(icon, icon_state, SOUTH)
		face.DrawBox(null, 1, 1, 32, 32)
		face.DrawBox("#242728", 19, 27, 20, 31)
		face.DrawBox("#879187", 19, 28, 19, 30)
		face.DrawBox("#ad8040", 18, 26, 20, 27)
		face.DrawBox("#171d19", 10, 13, 20, 23)
		face.DrawBox("#43604c", 11, 14, 19, 22)
		face.DrawBox("#0b271d", 12, 15, 18, 21)
		face.DrawBox("#235a41", 15, 15, 15, 21)
		face.DrawBox("#235a41", 12, 18, 18, 18)
		face.DrawBox("#7ce892", 15, 18)
		face.DrawBox("#7ce892", 16, 19)
		face.DrawBox("#bbffb8", 17, 20)
		face.DrawBox("#ffd76b", 13, 17)
		for(var/i = 0 to (pulse_range - 8) / 3)
			face.DrawBox("#ffc164", 12 + i * 2, 11)
		faces[key] = image(face)
	AddOverlays(faces[key])

/obj/item/device/auspecs/examine(mob/user, distance)
	. = ..()
	to_chat(user, SPAN_NOTICE("Use it in hand to scan [pulse_range] tiles for movement in the last two seconds. Click someone within reach to add them to your Auspecs Network or remove them."))

/obj/item/device/auspecs/attack_self(mob/living/carbon/human/user)
	if(istype(user))
		user.ping_auspecs(src)

/obj/item/device/auspecs/use_before(atom/target, mob/living/carbon/human/user, click_parameters)
	if(!istype(user) || !isliving(target))
		return FALSE
	user.configure_auspecs(src, target)
	return TRUE

/obj/item/organ/internal/augment/active/auspecs
	name = "Mechanicus auspecs"
	desc = "A motion detector fitted behind the breastbone. Its range is eleven tiles."
	icon_state = "adaptive_binoculars"
	organ_tag = BP_CHEST + "_aug"
	parent_organ = BP_CHEST
	augment_slots = AUGMENT_CHEST
	dice_controlled = TRUE
	action_button_name = null

/obj/item/organ/internal/augment/active/auspecs/examine(mob/user, distance)
	. = ..()
	to_chat(user, SPAN_NOTICE("Click the scope after a pulse to edit your Auspecs Network."))

/obj/item/organ/internal/augment/active/auspecs/onInstall()
	..()
	action_button_name = "Pulse Auspecs"
	owner.handle_actions()
	owner.update_action_buttons()

/obj/item/organ/internal/augment/active/auspecs/onRemove()
	action_button_name = null
	QDEL_NULL(action)
	..()

/obj/item/organ/internal/augment/active/auspecs/activate()
	var/mob/living/carbon/human/H = owner
	if(istype(H) && can_activate())
		H.ping_auspecs(src)

/datum/action/armour_auspecs
	name = "Pulse Armour Auspecs"
	action_type = AB_INNATE
	button_overlay_icon = 'icons/obj/augment.dmi'
	button_icon_state = "adaptive_binoculars"

/datum/action/armour_auspecs/Checks()
	var/mob/living/carbon/human/H = owner
	return istype(H) && H.auspecs_range(H.wear_suit)

/datum/action/armour_auspecs/Activate()
	var/mob/living/carbon/human/H = owner
	if(usr == H && istype(H))
		H.ping_auspecs(H.wear_suit)

/datum/mind/var/list/auspecs_network
/mob/living/carbon/human/var/next_auspecs_pulse = 0

/mob/living/carbon/human/proc/auspecs_range(obj/item/source)
	if(QDELETED(source) || source.loc != src || !isturf(loc) || incapacitated() || !mind || mind.current != src)
		return 0
	if(istype(source, /obj/item/device/auspecs) && (source == l_hand || source == r_hand))
		var/obj/item/device/auspecs/handheld = source
		return handheld.pulse_range
	if(source == wear_suit && power_armour)
		var/obj/item/clothing/suit/armor/suit = source
		return power_armour.auspecs_range + (suit.overclock == "Auspecs" && power_armour.auspecs_range ? 2 : 0)
	if(istype(source, /obj/item/organ/internal/augment/active/auspecs))
		var/obj/item/organ/internal/augment/active/auspecs/implant = source
		if(implant.owner == src && internal_organs_by_name[implant.organ_tag] == implant && implant.is_usable() && !get_dice()?.offline())
			return 11
	return 0

/mob/living/carbon/human/proc/can_tag_auspecs(obj/item/source, mob/living/subject)
	return auspecs_range(source) && !QDELETED(subject) && subject != src && subject.stat != DEAD && isturf(subject.loc) && Adjacent(subject) && (subject in view(1, src))

/mob/living/carbon/human/proc/configure_auspecs(obj/item/source, mob/living/subject)
	if(!can_tag_auspecs(source, subject))
		to_chat(src, SPAN_WARNING("Select a living contact within reach."))
		return
	var/datum/mind/operator = mind
	var/weakref/contact = weakref(subject)
	var/known = LAZYISIN(operator.auspecs_network, contact)
	var/choice = known ? "Remove" : "Add"
	if(alert(src, "[choice] [subject] [known ? "from" : "to"] your Auspecs Network?", "Auspecs Network", choice, "Cancel") != choice)
		return
	if(mind != operator || !can_tag_auspecs(source, subject))
		return
	if(known)
		LAZYREMOVE(operator.auspecs_network, contact)
		to_chat(src, SPAN_NOTICE("Your auspecs will detect movement from [subject] again."))
	else
		LAZYDISTINCTADD(operator.auspecs_network, contact)
		to_chat(src, SPAN_NOTICE("Your auspecs will ignore movement from [subject]."))

// Sample existing steps once. The display keeps offsets, never live targets.
/mob/living/carbon/human/proc/auspecs_contacts(radius)
	var/list/contacts = list()
	var/turf/origin = loc
	for(var/mob/living/M in range(radius, origin))
		if(M == src || !isturf(M.loc) || M.stat == DEAD || M.invisibility >= INVISIBILITY_OBSERVER)
			continue
		if(isnull(M.last_successful_step) || world.time - M.last_successful_step > 2 SECONDS)
			continue
		if(M.weakref && LAZYISIN(mind.auspecs_network, M.weakref))
			continue
		contacts[M.loc] = TRUE
	return contacts

#define AUSPECS_MAX_BLIPS 32

// Only crowded sweeps need distance buckets. Preserve all contacts for the count.
/mob/living/carbon/human/proc/auspecs_blips(list/contacts, radius)
	if(length(contacts) <= AUSPECS_MAX_BLIPS)
		return contacts
	var/list/by_distance = new/list(radius + 1)
	for(var/turf/T as anything in contacts)
		var/index = get_dist(src, T) + 1
		LAZYADD(by_distance[index], T)
	. = list()
	for(var/list/bucket in by_distance)
		for(var/turf/T as anything in bucket)
			. += T
			if(length(.) == AUSPECS_MAX_BLIPS)
				return

/mob/living/carbon/human/proc/ping_auspecs(obj/item/source)
	var/radius = auspecs_range(source)
	if(!radius)
		return FALSE
	if(world.time < next_auspecs_pulse)
		to_chat(src, SPAN_NOTICE("Auspecs recharging. [ceil((next_auspecs_pulse - world.time) / 10)]s remaining."))
		return FALSE
	next_auspecs_pulse = world.time + 5 SECONDS
	var/list/contacts = auspecs_contacts(radius)
	if(client)
		var/obj/screen/auspecs/scope = new
		scope.display(src, source, radius, contacts)
		client.screen += scope
		if(source == wear_suit && istype(power_armour, /singleton/power_armour/astartes))
			playsound_local(get_turf(src), 'sound/warhammer/pa/signal.ogg', 16, FALSE)
		else
			sound_to(src, sound('sound/effects/fastbeep.ogg', volume = 20))
	if(!length(contacts))
		to_chat(src, SPAN_NOTICE("Auspecs clear within [radius] tiles."))
	else
		var/turf/nearest
		for(var/turf/T as anything in contacts)
			if(!nearest || get_dist(src, T) < get_dist(src, nearest))
				nearest = T
		var/bearing = nearest == loc ? "here" : "[get_dist(src, nearest)] tiles [dir2text(get_dir(src, nearest))]"
		var/limit = length(contacts) > AUSPECS_MAX_BLIPS ? " Showing the nearest [AUSPECS_MAX_BLIPS]." : ""
		to_chat(src, SPAN_WARNING("Auspecs detects motion at [length(contacts)] position\s. Nearest [bearing].[limit]"))
	return TRUE

// Three cached grids. Four, five or seven pixels per tile keep the whole sweep visible.
/proc/auspecs_grid(radius)
	var/static/list/grids = list()
	var/key = "[radius]"
	if(grids[key])
		return grids[key]
	var/icon/grid = icon('icons/mob/human.dmi', "blank", SOUTH)
	grid.Crop(1, 1, 128, 144)
	grid.DrawBox("#121a19ed", 1, 1, 128, 144)
	grid.DrawBox("#778377", 2, 2, 127, 143)
	grid.DrawBox("#122921", 3, 3, 126, 142)
	grid.DrawBox("#071b15", 5, 21, 124, 140)
	var/scale = round(56 / radius)
	for(var/i = -radius to radius)
		var/delta = i * scale
		var/ink = i ? "#123026" : "#3b7252"
		grid.DrawBox(ink, 64 + delta, 23, 64 + delta, 137)
		grid.DrawBox(ink, 7, 80 + delta, 121, 80 + delta)
	grid.DrawBox("#80fac6", 63, 79, 65, 81)
	grid.DrawBox("#80fac6", 64, 82, 64, 83)
	grid.DrawBox("#80fac6", 62, 138, 66, 139)
	grid.DrawBox("#80fac6", 64, 140)
	grids[key] = grid
	return grid

/obj/screen/auspecs
	name = "Auspecs Network"
	screen_loc = "EAST-9:16,NORTH-5:10"
	maptext_width = 124
	maptext_height = 16
	maptext_x = 2
	maptext_y = 3
	var/client/reader

/obj/screen/auspecs/proc/display(mob/living/carbon/human/H, obj/item/source, radius, list/contacts)
	reader = H.client
	master = source
	icon = auspecs_grid(radius)
	maptext = "<div style='text-align:center;font-size:9px;color:#a4ffcc'>[radius] tiles &nbsp; + NETWORK</div>"
	var/static/icon/blip
	if(!blip)
		blip = icon('icons/mob/human.dmi', "blank", SOUTH)
		blip.Crop(1, 1, 3, 3)
		blip.DrawBox("#ff952f", 1, 1, 3, 3)
		blip.DrawBox("#fff6ac", 2, 2)
	var/scale = round(56 / radius)
	var/list/markers = list()
	for(var/turf/T as anything in H.auspecs_blips(contacts, radius))
		var/image/marker = image(blip)
		marker.pixel_x = 62 + (T.x - H.x) * scale
		marker.pixel_y = 78 + (T.y - H.y) * scale
		markers += marker
	AddOverlays(markers)
	QDEL_IN(src, 3 SECONDS)

#undef AUSPECS_MAX_BLIPS

/obj/screen/auspecs/Destroy()
	if(reader)
		reader.screen -= src
		reader = null
	return ..()

/obj/screen/auspecs/Click(location, control, params)
	var/mob/living/carbon/human/H = usr
	if(!istype(H) || !reader || reader.mob != H || !H.auspecs_range(master))
		return
	if(H.RemoveClickHandler(/datum/click_handler/auspecs))
		return
	if(H.PushClickHandler(/datum/click_handler/auspecs))
		var/datum/click_handler/auspecs/handler = H.GetClickHandler()
		handler.sensor = master
		to_chat(H, SPAN_NOTICE("Left-click someone within reach to add or remove them from your network. Click elsewhere to cancel."))

/datum/click_handler/auspecs
	flags = CLICK_HANDLER_REMOVE_ON_MOB_LOGOUT | CLICK_HANDLER_REMOVE_IF_NOT_TOP
	var/obj/item/sensor

/datum/click_handler/auspecs/Enter()
	addtimer(new Callback(src, PROC_REF(expire)), 10 SECONDS)

/datum/click_handler/auspecs/proc/expire()
	user?.RemoveClickHandler(src)

/datum/click_handler/auspecs/OnClick(atom/A, params)
	var/mob/living/carbon/human/H = user
	var/obj/item/source = sensor
	var/list/modifiers = params2list(params)
	H.RemoveClickHandler(src)
	if(istype(H) && isliving(A) && !modifiers["right"] && !modifiers["middle"])
		H.configure_auspecs(source, A)
