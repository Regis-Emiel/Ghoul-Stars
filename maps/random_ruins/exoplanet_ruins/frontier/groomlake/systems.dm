/datum/language/seolite
	name = "Seolite"
	desc = "The language of the Crossroads."
	key = "z"
	shorthand = "SE"
	colour = "Tau"
	flags = WHITELISTED
	syllables = list("se", "ol", "ro", "zhen", "sa", "fre", "kai", "th", "va", "el")

/mob/living/simple_animal/seolite_porter
	attack_sound = 'sound/warhammer/machinery/servoskull_whir.ogg'
	name = "Seolite supply drone"
	desc = "A pair of folding legs flank a brass strongbox. A row of characters runs around the recessed handle."
	icon = SEOLITE_TECH
	icon_state = "porter_off"
	icon_living = "porter_off"
	icon_dead = "porter_off"
	health = 65
	maxhealth = 65
	min_gas = null
	max_gas = null
	minbodytemp = 0
	maxbodytemp = 1000
	bleed_colour = SYNTH_BLOOD_COLOUR
	ai_holder = null
	natural_weapon = null
	meat_type = null
	meat_amount = 0
	bone_material = null
	skin_material = null
	faction = MOB_FACTION_NEUTRAL
	var/datum/mind/controller
	var/command_word
	var/locked = TRUE
	var/following = FALSE
	var/turf/destination
	var/order_until = 0
	var/order_serial = 0
	var/list/cargo = list()
	var/revision = 0

/mob/living/simple_animal/seolite_porter/isSynthetic()
	return TRUE

/mob/living/simple_animal/seolite_porter/proc/accessible(mob/user)
	return !QDELETED(src) && !stat && ishuman(user) && user.mind && user.can_read_seolite() && CanPhysicallyInteract(user) && user.Adjacent(src) && isturf(loc)

/mob/living/simple_animal/seolite_porter/proc/halt()
	order_serial++
	following = FALSE
	destination = null

/mob/living/simple_animal/seolite_porter/proc/set_lock(value)
	revision++
	locked = value
	halt()
	icon_living = locked ? "porter_off" : "porter"
	icon_state = icon_living

/mob/living/simple_animal/seolite_porter/examine(mob/user)
	. = ..()
	if(user.can_read_seolite())
		to_chat(user, SPAN_NOTICE("Use an empty hand on help intent to [controller ? "open the controls" : "set a command word"]. The master can say 'follow' or 'stay' in Seolite ([user.get_language_prefix()]z), or point to a destination. The contents will be lost if the drone is destroyed."))

/mob/living/simple_animal/seolite_porter/attack_hand(mob/living/carbon/human/user)
	if(user.a_intent != I_HELP)
		return ..()
	if(!accessible(user))
		to_chat(user, SPAN_NOTICE("You cannot decipher the controls."))
		return TRUE
	var/session = revision
	var/datum/mind/operator = user.mind
	if(controller && locked && controller != user.mind)
		to_chat(user, SPAN_WARNING("The cargo lid is locked. Only the master can unlock it."))
		return TRUE
	if(!controller || controller != user.mind)
		var/word = input(user, controller ? "Enter the command word." : "Set a command word (1 to 32 characters).", name) as null|text
		if(operator != user.mind || !authenticate(user, word, session))
			return TRUE
		session = revision
	while(accessible(user) && user.mind == operator && revision == session)
		var/master_user = controller == user.mind
		var/list/options = list()
		if(!locked)
			options += "Access storage"
		if(master_user)
			options += list(locked ? "Unlock" : "Lock", "Unlink")
		var/action = input(user, "[locked ? "Locked" : (following ? "Following" : "Standing by")] | Cargo [length(cargo)]/8", name) as null|anything in options
		if(!action || !accessible(user) || user.mind != operator || revision != session)
			return TRUE
		if(action == "Access storage")
			storage_menu(user, session)
			continue
		if(controller != user.mind)
			return TRUE
		if(action == "Unlink")
			if(alert(user, "Release control and erase the command word? The next Seolite speaker can claim the cargo.", name, "Cancel", "Unlink") != "Unlink")
				continue
			if(!accessible(user) || revision != session || controller != user.mind)
				return TRUE
			controller = null
			command_word = null
			set_lock(TRUE)
			return TRUE
		set_lock(!locked)
		return TRUE
	return TRUE

/mob/living/simple_animal/seolite_porter/proc/authenticate(mob/user, word, session)
	if(!accessible(user) || revision != session || !word || !length(trimtext(word)) || length(word) > 32)
		return FALSE
	if(controller)
		if(locked || word != command_word)
			to_chat(user, SPAN_WARNING("The handle stays flush with the lid."))
			return FALSE
		return TRUE
	controller = user.mind
	command_word = word
	set_lock(FALSE)
	return TRUE

/mob/living/simple_animal/seolite_porter/proc/storage_menu(mob/living/user, session)
	var/datum/mind/operator = user.mind
	while(!locked && accessible(user) && session == revision)
		var/list/options = list()
		var/obj/item/left = user.l_hand
		var/obj/item/right = user.r_hand
		if(left)
			options += "Store left hand"
		if(right)
			options += "Store right hand"
		if(!left && !right && !length(cargo))
			to_chat(user, SPAN_NOTICE("The hold is empty. Hold an item in one hand and open the lid with the other."))
			return
		for(var/obj/item/I in cargo)
			options += I
		var/choice = input(user, "Eight loose items, up to normal size. Select cargo to retrieve it.", name) as null|anything in options
		if(!choice || locked || !accessible(user) || user.mind != operator || session != revision)
			return
		if(choice == "Store left hand" || choice == "Store right hand")
			var/obj/item/held = choice == "Store left hand" ? left : right
			if(held != (choice == "Store left hand" ? user.l_hand : user.r_hand) || !stow(user, held))
				to_chat(user, SPAN_WARNING("The cargo clamps cannot accept that item."))
		else if(istype(choice, /obj/item))
			var/obj/item/I = choice
			if(!QDELETED(I) && I.loc == src && (I in cargo))
				I.forceMove(get_turf(user))
				user.put_in_hands(I)

/mob/living/simple_animal/seolite_porter/proc/stow(mob/living/user, obj/item/I)
	if(locked || QDELETED(I) || (I != user.l_hand && I != user.r_hand) || length(cargo) >= 8 || I.w_class > ITEM_SIZE_NORMAL || I.anchored || !I.canremove || istype(I, /obj/item/storage) || istype(I, /obj/item/grab) || I.loc != user)
		return FALSE
	if(length(I.search_contents_for(/mob)))
		return FALSE
	if(!user.unEquip(I, src) || I.loc != src)
		return FALSE
	cargo += I
	return TRUE

/mob/living/simple_animal/seolite_porter/Exited(atom/movable/gone, atom/new_loc)
	. = ..()
	cargo -= gone

/mob/living/simple_animal/seolite_porter/proc/accepts_order(mob/user)
	return !stat && !locked && controller && user && user.mind == controller && user.can_read_seolite() && !user.incapacitated() && isturf(loc) && isturf(user.loc) && user.z == z && get_dist(user, src) <= 7

/mob/living/simple_animal/seolite_porter/hear_say(message, verb, datum/language/language, alt_name, italics, mob/speaker, speech_sound, sound_vol, introduced_as, identity)
	if(!istype(language, /datum/language/seolite) || !accepts_order(speaker))
		return
	var/order = lowertext(trimtext(message))
	if(copytext(order, -1) in list(".", "!"))
		order = copytext(order, 1, -1)
	if(order == "follow" || order == "stay")
		halt()
		following = order == "follow"
		if(following)
			advance(order_serial)
		to_chat(speaker, SPAN_NOTICE("The drone [following ? "falls in behind you" : "stops"]."))

/mob/living/simple_animal/seolite_porter/proc/order_point(mob/user, atom/target)
	if(!accepts_order(user) || !target || get_z(target) != z)
		return
	halt()
	destination = get_turf(target)
	order_until = world.time + 12 SECONDS
	advance(order_serial)

/mob/living/simple_animal/seolite_porter/proc/advance(serial)
	if(serial != order_serial || (!following && !destination))
		return
	var/mob/master_user = controller?.current
	if(!master_user || !master_user.can_read_seolite() || locked || stat || !isturf(master_user.loc) || !isturf(loc) || master_user.z != z || get_dist(master_user, src) > 14)
		halt()
		return
	if(following)
		if(get_dist(src, master_user) > 1)
			step_to(src, master_user, 1)
	else if(world.time >= order_until || loc == destination)
		halt()
	else
		step_to(src, destination)
	if(following || destination)
		addtimer(new Callback(src, PROC_REF(advance), serial), 3)

/mob/living/simple_animal/seolite_porter/proc/erase_cargo()
	halt()
	revision++
	for(var/obj/item/I in cargo.Copy())
		qdel(I)
	cargo.Cut()

/mob/living/simple_animal/seolite_porter/death(gibbed, deathmessage, show_dead_message)
	erase_cargo()
	. = ..()
	qdel(src)

/mob/living/simple_animal/seolite_porter/Destroy()
	erase_cargo()
	controller = null
	destination = null
	return ..()

/obj/item/seolite_pad
	name = "Seolite transfer pad"
	desc = "A spiral of gold runs from the rim to a small, round socket."
	icon = SEOLITE_TECH
	icon_state = "pad"
	anchored = TRUE
	w_class = ITEM_SIZE_HUGE
	var/keyed = FALSE
	var/last_transfer = 0

// These three controls belong to this pad alone, even if two planets load Groomlake.
/obj/item/seolite_pad/Initialize()
	. = ..()
	var/turf/T = get_turf(src)
	if(!T)
		return
	var/obj/item/seolite_remote/R = new(get_step(get_step(T, SOUTHWEST), WEST))
	R.pad = src
	for(var/i = 1 to 2)
		var/obj/item/seolite_receiver/B = new(get_step(T, i == 1 ? SOUTH : SOUTHWEST))
		B.SetName("Seolite beacon [i]")
		R.receivers += B

/obj/item/seolite_pad/examine(mob/user)
	. = ..()
	to_chat(user, SPAN_NOTICE("The floor clamps are [anchored ? "tight" : "loose"]. A wrench fits the bolts."))
	if(!keyed && user.skill_check(SKILL_DEVICES, SKILL_MASTER))
		to_chat(user, SPAN_NOTICE("The transfer circuit is missing its key. A faceted ruby with a brass pin would bridge the contacts."))

/obj/item/seolite_pad/attack_hand(mob/user)
	if(!anchored)
		return ..()
	to_chat(user, SPAN_NOTICE("The pad is bolted down."))
	return TRUE

/obj/item/seolite_pad/use_tool(obj/item/tool, mob/living/user, list/click_params)
	if(!isturf(loc))
		return ..()
	if(isWrench(tool))
		anchored = !anchored
		to_chat(user, SPAN_NOTICE("You [anchored ? "tighten" : "loosen"] the pad's clamps."))
		return TRUE
	if(!keyed && istype(tool, /obj/item/exploration_loot/shiny_gem/seolite/ruby))
		if(user.unEquip(tool, src))
			keyed = TRUE
			icon_state = "pad_live"
			qdel(tool)
			visible_message(SPAN_NOTICE("A line of light runs around the spiral."))
		return TRUE
	return ..()

/obj/item/seolite_receiver
	name = "Seolite beacon"
	desc = "A narrow band of green glass encircles the base of the spike."
	icon = SEOLITE_TECH
	icon_state = "receiver"
	w_class = ITEM_SIZE_NORMAL

/obj/item/seolite_receiver/examine(mob/user)
	. = ..()
	to_chat(user, SPAN_NOTICE("Place the beacon on a clear floor to receive a traveller. It will not work inside a container."))

/obj/item/seolite_remote
	name = "Seolite transfer control"
	desc = "Two keys on a slab of smoked glass bear the same numbers as the receiver spikes."
	icon = SEOLITE_TECH
	icon_state = "remote"
	w_class = ITEM_SIZE_SMALL
	var/obj/item/seolite_pad/pad
	var/list/receivers = list()
	var/obj/item/seolite_receiver/selected

/obj/item/seolite_remote/examine(mob/user)
	. = ..()
	to_chat(user, SPAN_NOTICE("Use the control off the pad to select a beacon, then use it on the pad to travel. Selected receiver: [selected || "none"]."))

/obj/item/seolite_remote/attack_self(mob/living/user)
	if(user.get_active_hand() != src || user.incapacitated())
		return
	if(QDELETED(pad))
		to_chat(user, SPAN_WARNING("The control is dark."))
		return
	if(user.loc != pad.loc || !selected)
		var/list/options = list()
		for(var/obj/item/seolite_receiver/B in receivers)
			if(!QDELETED(B))
				options += B
		if(!length(options))
			to_chat(user, SPAN_WARNING("Neither beacon responds."))
			return
		var/obj/item/seolite_receiver/B = input(user, "Select a receiver.", name) as null|anything in options
		if(!QDELETED(src) && !QDELETED(B) && (B in receivers) && user.get_active_hand() == src && !user.incapacitated())
			selected = B
			to_chat(user, SPAN_NOTICE("You select [B]."))
		return
	if(!transfer(user))
		to_chat(user, SPAN_WARNING("The transfer fails. Check the pad, its clamps and the landing site."))

/obj/item/seolite_remote/proc/transfer(mob/living/user)
	if(QDELETED(pad) || !pad.keyed || !pad.anchored || !isturf(pad.loc) || pad.loc != user.loc || world.time < pad.last_transfer)
		return FALSE
	if(user.get_active_hand() != src || user.incapacitated() || user.buckled || user.anchored || QDELETED(selected) || !(selected in receivers))
		return FALSE
	var/turf/T = selected.loc
	if(!isturf(T) || T == pad.loc || T.density || isspaceturf(T) || isopenspace(T))
		return FALSE
	for(var/atom/movable/A in T)
		if(A.density || isliving(A))
			return FALSE
	// The destination can be a dynamically loaded dungeon above the station levels.
	var/singleton/teleport/filter = GET_SINGLETON(/singleton/teleport)
	if(!filter.can_transport(user))
		return FALSE
	pad.last_transfer = world.time + 2 SECONDS
	user.stop_pulling()
	user.release_puller()
	user.visible_message(SPAN_NOTICE("Light closes over [user]."))
	user.forceMove(T)
	user.visible_message(SPAN_NOTICE("[user] appears in a flash of green light."))
	return TRUE

/obj/structure/hivedecor/groomlake/derelict
	name = "Seolite instrument"
	desc = "Columns of incomprehensible xenos script cover the cracked display."
	icon = SEOLITE_TECH
	icon_state = "terminal"
	var/salvageable = FALSE

/obj/structure/hivedecor/groomlake/derelict/use_tool(obj/item/tool, mob/living/user, list/click_params)
	if(!salvageable || !isCrowbar(tool))
		return ..()
	if(do_after(user, 4 SECONDS, src) && !QDELETED(src) && salvageable && user.use_sanity_check(src, tool))
		salvageable = FALSE
		new /obj/random/loot/seolite/circuitry(get_turf(src))
		qdel(src)
	return TRUE

/obj/structure/hivedecor/groomlake/derelict/bank
	name = "Seolite relay bank"
	desc = "The glass is dark. Thin silver strips protrude from the housing."
	icon_state = "bank"
	salvageable = TRUE

/obj/structure/hivedecor/groomlake/derelict/bank/examine(mob/user)
	. = ..()
	to_chat(user, SPAN_NOTICE("A crowbar would prise the housing apart."))

/obj/item/rnd/seolite_circuit
	name = "Seolite memory lattice"
	desc = "Silver wires pass through hundreds of minute holes in a wafer of green glass."
	icon = SEOLITE_TECH
	icon_state = "lattice"
	origin_tech = list(TECH_DATA = 4, TECH_MATERIAL = 3)
	knowledge_favour = 2

/obj/random/loot/seolite/circuitry
	name = "Seolite relay components"
	spawn_nothing_percentage = 45

/obj/random/loot/seolite/circuitry/spawn_choices()
	return list(
		/obj/item/rnd/seolite_circuit = 40,
		/obj/item/stock_parts/scanning_module/adv/seolite = 40,
		/obj/item/cell/high/seolite = 20
	)

/obj/structure/hivedecor/groomlake/disposal
	name = "feed lever"
	desc = "An arrow engraved beside the lever points into the furnace."
	icon = SEOLITE_TECH
	icon_state = "lever"
	density = FALSE
	var/running = FALSE

/obj/structure/hivedecor/groomlake/disposal/attack_hand(mob/user)
	if(!CanPhysicallyInteract(user) || running)
		return
	running = TRUE
	icon_state = "lever_on"
	visible_message(SPAN_WARNING("The conveyor rattles into motion."))
	feed(6)
	return TRUE

// Work from the chamber back to the loading end so nothing moves twice per stroke.
/obj/structure/hivedecor/groomlake/disposal/proc/feed(strokes)
	if(!strokes)
		running = FALSE
		icon_state = initial(icon_state)
		return
	for(var/turf/T in list(locate(x-2,y,z), locate(x-2,y-1,z), locate(x-1,y-1,z), locate(x,y-1,z), locate(x+1,y-1,z)))
		if(!(locate(/obj/effect/groomlake/belt) in T))
			continue
		for(var/atom/movable/A in T)
			if(!A.anchored && (isliving(A) || istype(A, /obj/item)))
				step(A, T.x == x-2 ? NORTH : WEST)
	addtimer(new Callback(src, PROC_REF(feed), strokes-1), 6)

/obj/effect/groomlake/belt
	name = "furnace conveyor"
	icon = SEOLITE_TECH
	icon_state = "belt"

/obj/effect/groomlake/burner
	name = "furnace grate"
	icon = SEOLITE_TECH
	icon_state = "grate"

/obj/structure/hivedecor/groomlake/disposal/ignition
	name = "incinerator button"
	desc = "A red button beneath a pictogram of a body in flames."
	icon_state = "button"

/obj/structure/hivedecor/groomlake/disposal/ignition/attack_hand(mob/user)
	if(running || !CanPhysicallyInteract(user))
		return
	running = TRUE
	icon_state = "button_on"
	log_and_message_admins("[key_name(user)] started the Groomlake incinerator.", user)
	visible_message(SPAN_DANGER("A horn sounds. The furnace grates glow red!"))
	playsound(src, 'sound/ambience/alarm4.ogg', 65, FALSE)
	for(var/obj/effect/groomlake/burner/B in range(6, src))
		B.icon_state = "warning"
	addtimer(new Callback(src, PROC_REF(burn), 5), 3 SECONDS)
	return TRUE

/obj/structure/hivedecor/groomlake/disposal/ignition/proc/burn(pulses)
	for(var/obj/effect/groomlake/burner/B in range(6, src))
		if(!pulses)
			B.icon_state = initial(B.icon_state)
			B.set_light(0)
			continue
		B.icon_state = "burn"
		B.set_light(3, 2, "#ff6922")
		for(var/mob/living/M in B.loc)
			if(M.stat == DEAD)
				M.dust()
			else
				M.adjustFireLoss(45)
		for(var/obj/item/I in B.loc)
			if(!I.anchored && !length(I.search_contents_for(/mob)))
				qdel(I)
	if(pulses)
		addtimer(new Callback(src, PROC_REF(burn), pulses-1), 1 SECOND)
	else
		icon_state = initial(icon_state)
		running = FALSE

/obj/structure/hivedecor/groomlake/disposal/ignition/Destroy()
	if(running && isturf(loc))
		burn(0)
	return ..()

/obj/structure/hivedecor/groomlake/stores
	name = "Seolite stores dispenser"
	desc = "One cartridge remains in the spiral feed."
	icon = SEOLITE_TECH
	icon_state = "stores"
	var/empty = FALSE
	var/stock = /obj/random/loot/seolite/workshop

/obj/structure/hivedecor/groomlake/stores/attack_hand(mob/user)
	if(!CanPhysicallyInteract(user))
		return
	if(empty)
		to_chat(user, SPAN_NOTICE("The feed is empty."))
		return TRUE
	empty = TRUE
	desc = "The spiral feed is empty."
	icon_state = "empty"
	new stock(get_turf(user))
	return TRUE

/obj/structure/hivedecor/groomlake/stores/atmos
	name = "Seolite heat exchanger"
	icon_state = "exchanger"
	stock = /obj/random/loot/seolite/machinery
