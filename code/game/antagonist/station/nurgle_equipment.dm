/obj/item/stack/flesh_tiles
	name = "flesh tiles"
	singular_name = "flesh tile"
	desc = "Thin squares of veined skin backed with cloth."
	icon = 'icons/map_project/eldritch/Flesh_Ground.dmi'
	icon_state = "flesh_floor-1"
	amount = 12
	max_amount = 60

/obj/item/stack/flesh_tiles/use_before(atom/target, mob/living/user, click_parameters)
	if(!istype(target, /turf/simulated/floor) || !user.Adjacent(target))
		return ..()
	var/area/A = get_area(target)
	if(!A.can_modify_area() || (locate(/obj/decal/cleanable/flesh_tile) in target))
		return TRUE
	if(use(1))
		new /obj/decal/cleanable/flesh_tile(target)
	return TRUE

/obj/decal/cleanable/flesh_tile
	name = "flesh carpet"
	icon = 'icons/map_project/eldritch/Flesh_Ground.dmi'
	icon_state = "flesh_floor-1"
	random_icon_states = list("flesh_floor-1", "flesh_floor-2", "flesh_floor-3")
	layer = TURF_LAYER + 0.01
	mouse_opacity = 0

/datum/mind/var/next_plague_forging = 0

#include "nurgle_armoury.dm"

/proc/plague_forging_recipes()
	var/static/list/recipes = list(
		/obj/item/material/knife/ritual/plague = list("favour" = 15, "power" = 15, "blood" = 15, "duration" = 15 SECONDS,
			"sheets" = list(/obj/item/stack/material/steel = 3, /obj/item/stack/material/glass = 1)),
		/obj/item/melee/whip/blight = list("favour" = 15, "power" = 15, "blood" = 15, "duration" = 15 SECONDS,
			"sheets" = list(/obj/item/stack/material/steel = 4, /obj/item/stack/material/glass = 2, /obj/item/stack/material/plasteel = 1)),
		/obj/machinery/chemical_dispenser/plague = list("favour" = 15, "power" = 15, "blood" = 15, "duration" = 15 SECONDS,
			"sheets" = list(/obj/item/stack/material/steel = 10, /obj/item/stack/material/glass = 3)),
		/obj/item/material/twohanded/ritual_staff/plague = list("favour" = 40, "power" = 15, "blood" = 15, "duration" = 15 SECONDS,
			"sheets" = list(/obj/item/stack/material/steel = 6, /obj/item/stack/material/glass = 2, /obj/item/stack/material/plasteel = 3)),
		/obj/item/melee/plague_cleaver = list("favour" = 15, "power" = 12, "blood" = 15, "duration" = 12 SECONDS,
			"sheets" = list(/obj/item/stack/material/steel = 5, /obj/item/stack/material/wood = 1)),
		/obj/item/melee/rot/blade = list("favour" = 25, "power" = 18, "blood" = 25, "duration" = 18 SECONDS,
			"sheets" = list(/obj/item/stack/material/steel = 5, /obj/item/stack/material/plasteel = 1, /obj/item/stack/material/glass = 1)),
		/obj/item/melee/rot/flail = list("favour" = 25, "power" = 20, "blood" = 25, "duration" = 20 SECONDS,
			"sheets" = list(/obj/item/stack/material/steel = 6, /obj/item/stack/material/plasteel = 2, /obj/item/stack/material/glass = 1)),
		/obj/item/plague_grenade = list("favour" = 15, "power" = 8, "blood" = 10, "duration" = 8 SECONDS,
			"sheets" = list(/obj/item/stack/material/steel = 1, /obj/item/stack/material/glass = 2)),
		/obj/item/clothing/suit/armor/pestilent_mail = list("favour" = 25, "power" = 18, "blood" = 20, "duration" = 18 SECONDS,
			"sheets" = list(/obj/item/stack/material/steel = 7, /obj/item/stack/material/cloth = 2)),
		/obj/item/shield/riot/metal/rusted = list("favour" = 30, "power" = 25, "blood" = 30, "duration" = 22 SECONDS,
			"sheets" = list(/obj/item/stack/material/steel = 8, /obj/item/stack/material/plasteel = 2, /obj/item/stack/material/wood = 1)),
		/obj/item/clothing/head/helmet/plague = list("favour" = 30, "power" = 25, "blood" = 30, "duration" = 25 SECONDS,
			"sheets" = list(/obj/item/stack/material/steel = 5, /obj/item/stack/material/plasteel = 2, /obj/item/stack/material/glass = 1)),
		/obj/item/clothing/suit/armor/blighted_plate = list("favour" = 40, "power" = 40, "blood" = 50, "duration" = 35 SECONDS,
			"sheets" = list(/obj/item/stack/material/steel = 12, /obj/item/stack/material/plasteel = 4, /obj/item/stack/material/cloth = 2))
	)
	return recipes

/datum/chaos_oath/nurgle/item_recipes()
	. = ..()
	.[/obj/item/reagent_containers/glass/beaker] = list(/obj/item/stack/material/glass = 1)
	.[/obj/item/book/manual/nurgle] = list(/obj/item/stack/material/cloth = 1)
	.[/obj/item/stack/flesh_tiles] = list(/obj/item/stack/material/cloth = 1)
	if(favour >= 15)
		.[/obj/item/nurgle_icon] = list(/obj/item/stack/material/wood = 2, /obj/item/stack/material/cloth = 2)
		.[/obj/item/clothing/suit/plague_robes] = list(/obj/item/stack/material/cloth = 3, /obj/item/stack/material/glass = 1)
	var/list/forge = plague_forging_recipes()
	for(var/product in forge)
		var/list/recipe = forge[product]
		if(favour >= recipe["favour"])
			.[product] = recipe["sheets"]

/obj/decal/cleanable/chaos_circle/proc/clear_brewing_site(turf/T)
	return istype(T, /turf/simulated/floor) && Adjacent(T) && !is_blocked_turf(T) && !(locate(/obj/structure/nurgle) in T) && !(locate(/obj/machinery) in T)

/obj/decal/cleanable/chaos_circle/proc/can_forge_plague_item(mob/living/carbon/human/user, product, turf/site)
	var/datum/chaos_oath/nurgle/oath = user.mind?.chaos_oath
	if(!istype(oath) || !(product in oath.item_recipes()))
		return FALSE
	var/remaining = user.mind.next_plague_forging - world.time
	if(remaining > 0)
		to_chat(user, SPAN_WARNING("You must wait [ceil(remaining / 10)] seconds before forging another plague item."))
		return FALSE
	if(product == /obj/machinery/chemical_dispenser/plague && !clear_brewing_site(site))
		to_chat(user, SPAN_WARNING("The cauldron needs a clear tile beside the circle."))
		return FALSE
	return TRUE

/obj/item/material/knife/ritual/plague
	name = "plague knife"
	default_quality = QUALITY_AVERAGE
	desc = "A glass vial fits inside the hollow grip. A narrow channel runs down the blade."
	applies_material_name = FALSE

/obj/item/material/knife/ritual/plague/Initialize()
	. = ..()
	create_reagents(15)
	atom_flags |= ATOM_FLAG_OPEN_CONTAINER

/obj/item/material/knife/ritual/plague/examine(mob/user, distance)
	. = ..()
	if(distance <= 2)
		to_chat(user, SPAN_NOTICE("The grip holds [reagents.total_volume]/15 units. Pour liquid into it. Each wound delivers five units."))

/obj/item/material/knife/ritual/plague/proc/deliver(mob/living/user, mob/living/carbon/human/victim)
	if(!user || (user.l_hand != src && user.r_hand != src) || victim.stat == DEAD || victim.isSynthetic() || reagents.total_volume < 5)
		return
	var/path
	for(var/datum/reagent/plague_culture/R in reagents.reagent_list)
		if(R.volume == reagents.total_volume)
			path = R.kind
	var/amount = reagents.trans_to_mob(victim, 5)
	if(path && amount >= 5)
		victim.try_plague(path)

/obj/item/material/twohanded/ritual_staff/plague
	name = "plague staff"
	default_quality = QUALITY_AVERAGE
	desc = "A hollow iron staff with a glass reservoir beneath the head."
	default_material = MATERIAL_STEEL
	staff_modifiers = list()
	staff_hint = "Nurgle's spells strike one grade higher. The reservoir holds up to 30 units."

/obj/item/material/twohanded/ritual_staff/plague/Initialize()
	. = ..()
	create_reagents(30)
	atom_flags |= ATOM_FLAG_OPEN_CONTAINER

/obj/item/material/twohanded/ritual_staff/plague/examine(mob/user, distance)
	. = ..()
	if(distance <= 2)
		to_chat(user, SPAN_NOTICE("The reservoir holds [reagents.total_volume]/30 units."))

/obj/item/melee/whip/blight
	name = "blight censer"
	default_quality = QUALITY_AVERAGE
	desc = "A small iron brazier on a chain. A glass cup sits beneath the grate."
	icon = 'icons/obj/weapons/melee/misc.dmi'
	icon_state = "censer"
	item_state = "censer"
	item_icons = list(slot_belt_str = 'icons/map_project/port/field_stowed.dmi', slot_s_store_str = 'icons/map_project/port/field_stowed.dmi')
	var/censer_lit = FALSE
	var/next_burn = 0

/obj/item/melee/whip/blight/Initialize()
	. = ..()
	create_reagents(30)
	atom_flags |= ATOM_FLAG_OPEN_CONTAINER

/obj/item/melee/whip/blight/examine(mob/user, distance)
	. = ..()
	if(distance <= 2)
		to_chat(user, SPAN_NOTICE("The cup holds [reagents.total_volume]/30 units. Light it in hand to bless cultists within three tiles. It burns five units of cauldron brew every ten seconds."))

/obj/item/melee/whip/blight/attack_self(mob/living/carbon/human/user)
	if(!istype(user) || !user.sworn_to_nurgle())
		return
	if(censer_lit)
		censer_lit = FALSE
		to_chat(user, SPAN_NOTICE("You smother the embers."))
		return
	if(world.time < next_burn)
		to_chat(user, SPAN_WARNING("The grate is still too hot."))
		return
	censer_lit = TRUE
	burn_brew(user)

/obj/item/melee/whip/blight/dropped(mob/user)
	censer_lit = FALSE
	return ..()

/obj/item/melee/whip/blight/proc/burn_brew(mob/living/carbon/human/user)
	if(!censer_lit || world.time < next_burn)
		return
	if(QDELETED(user) || user.stat == DEAD || !user.sworn_to_nurgle() || (user.l_hand != src && user.r_hand != src) || !isturf(user.loc))
		censer_lit = FALSE
		return
	var/list/gift = reagents.consume_brew(1)
	if(!gift)
		censer_lit = FALSE
		to_chat(user, SPAN_WARNING("The censer needs five units of cauldron brew."))
		return
	next_burn = world.time + 10 SECONDS
	user.visible_message(SPAN_NOTICE("A green haze curls from [src]."))
	for(var/mob/living/carbon/human/H in view(3, user))
		if(H.sworn_to_nurgle() && H.stat != DEAD && isturf(H.loc) && psi_path_clear(user.loc, H.loc))
			H.receive_brew("blight_censer", gift, 10 SECONDS)
	addtimer(new Callback(src, PROC_REF(burn_brew), user), 10 SECONDS)

// Use the synth's bottle and fuel accounting, with no cartridges or starting reserve.
/obj/machinery/chemical_dispenser/plague
	name = "plague cauldron"
	desc = "An iron pot on three legs. A short glass spout protrudes from the rim."
	icon = 'icons/obj/firepit.dmi'
	icon_state = "cauldron0"
	use_power = POWER_USE_OFF
	idle_power_usage = 0
	synthesis_power = 0
	stat_immune = MACHINE_STAT_NOSCREEN | MACHINE_STAT_NOINPUT | MACHINE_STAT_NOPOWER
	obj_flags = 0
	reserve_limit = 180
	var/next_draw = 0
	var/static/list/poison_recipes = list(
		/datum/reagent/toxin/irritanttoxin = list("favour" = 15, "fuel" = 4),
		/datum/reagent/toxin/venom = list("favour" = 25, "fuel" = 6),
		/datum/reagent/toxin/cryotoxin = list("favour" = 30, "fuel" = 8),
		/datum/reagent/toxin/pyrotoxin = list("favour" = 40, "fuel" = 10),
		/datum/reagent/toxin/carpotoxin = list("favour" = 50, "fuel" = 12),
		/datum/reagent/toxin/zombiepowder = list("favour" = 60, "fuel" = 16),
		/datum/reagent/lexorin = list("favour" = 75, "fuel" = 24)
	)

/obj/machinery/chemical_dispenser/plague/New()
	..()
	biofuel = 0
	container = new /obj/item/reagent_containers/glass/beaker(src)
	formulae = list()
	for(var/datum/reagent/R as anything in list(/datum/reagent/water, /datum/reagent/sugar, /datum/reagent/carbon, /datum/reagent/iron, /datum/reagent/silicon, /datum/reagent/sulfur, /datum/reagent/oxygen, /datum/reagent/warp_brew/marrow, /datum/reagent/warp_brew/wax, /datum/reagent/warp_brew/amber))
		formulae[initial(R.name)] = R
	for(var/datum/reagent/R as anything in poison_recipes)
		formulae[initial(R.name)] = R
	update_icon()

/obj/machinery/chemical_dispenser/plague/on_update_icon()
	icon_state = biofuel ? "cauldron1" : "cauldron0"

/obj/machinery/chemical_dispenser/plague/fuel_cost(reagent)
	var/list/recipe = poison_recipes[reagent]
	if(recipe)
		return recipe["fuel"]
	if(ispath(reagent, /datum/reagent/warp_brew))
		return 4
	return ..()

/obj/machinery/chemical_dispenser/plague/proc/can_brew(mob/living/user)
	return istype(user) && user.sworn_to_nurgle() && !user.incapacitated() && user.Adjacent(src) && anchored && operable()

/obj/machinery/chemical_dispenser/plague/proc/cauldron_fuel(obj/item/I)
	if(istype(I, /obj/item/reagent_containers/food/snacks))
		var/obj/item/reagent_containers/food/snacks/F = I
		if(F.whole_rite_meat())
			return 60
		if(!F.bitecount && istype(F, /obj/item/reagent_containers/food/snacks/badrecipe))
			return 20
	if(istype(I, /obj/item/organ))
		var/obj/item/organ/O = I
		if(O.owner || O.bioprinted || BP_IS_ROBOTIC(O) || BP_IS_CRYSTAL(O))
			return 0
		if(istype(O, /obj/item/organ/external))
			if(O.organ_tag in list(BP_L_ARM, BP_R_ARM, BP_L_LEG, BP_R_LEG, BP_L_HAND, BP_R_HAND, BP_L_FOOT, BP_R_FOOT))
				return 80
			return 0
		if(istype(O, /obj/item/organ/internal) && !istype(O, /obj/item/organ/internal/brain) && !istype(O, /obj/item/organ/internal/augment))
			return (O.species?.name in HUMAN_SPECIES) ? 100 : 40
	return 0

/obj/machinery/chemical_dispenser/plague/use_tool(obj/item/W, mob/living/carbon/human/user, list/click_params)
	if(!istype(user) || !can_brew(user))
		return TRUE
	var/blood = user.holds_rite_blood(W, 10) && !istype(W, /obj/item/reagent_containers/food)
	if(!blood && istype(W, /obj/item/reagent_containers/glass))
		return ..()
	var/fuel = blood ? 60 : cauldron_fuel(W)
	if(!fuel)
		to_chat(user, SPAN_WARNING("Feed the pot 10 units of human blood, whole meat, fish, burned food, a severed limb or a natural organ."))
		return TRUE
	if(biofuel + fuel > reserve_limit)
		to_chat(user, SPAN_WARNING("The pot is too full."))
		return TRUE
	if(blood)
		if(!user.pay_rite_blood(W, 10, null, "Stoke cauldron"))
			return TRUE
	else
		if(!user.unEquip(W, src))
			return TRUE
		qdel(W)
	biofuel += fuel
	update_icon()
	to_chat(user, SPAN_NOTICE("The broth bubbles. The cauldron holds [biofuel]/[reserve_limit] fuel."))
	return TRUE

/obj/machinery/chemical_dispenser/plague/proc/brew_favour(datum/reagent/warp_brew/R)
	if(ispath(R, /datum/reagent/warp_brew))
		return initial(R.required_favour)
	var/list/recipe = poison_recipes[R]
	return recipe ? recipe["favour"] : 0

/obj/machinery/chemical_dispenser/plague/synthesise(label, units, favour = 0)
	if(favour < brew_favour(formulae[label]))
		return 0
	return ..(label, units)

/obj/machinery/chemical_dispenser/plague/proc/brew_options(favour)
	var/list/options = list()
	for(var/label in formulae)
		var/datum/reagent/warp_brew/R = formulae[label]
		if(favour < brew_favour(R))
			continue
		options["[label] ([fuel_cost(R)] fuel per unit)"] = label
	return options

/obj/machinery/chemical_dispenser/plague/ui_interact(mob/living/user, ui_key, datum/nanoui/ui, force_open)
	if(!can_brew(user))
		return
	if(!container)
		to_chat(user, SPAN_NOTICE("Fit an open glass bottle beneath the spout."))
		return
	var/obj/item/reagent_containers/B = container
	var/list/options = brew_options(user.mind.chaos_oath.favour)
	options["Remove bottle"] = "eject"
	var/choice = input(user, "Fuel [biofuel]/[reserve_limit]. Bottle [B.reagents.total_volume]/[B.volume] units. Use 10 units of human blood or one whole cut of meat or fish for 60 fuel.", name) as null|anything in options
	if(!choice || QDELETED(src) || !can_brew(user) || QDELETED(B) || B != container)
		return
	if(options[choice] == "eject")
		eject_beaker(user)
		return
	var/units = input(user, "How many units?", name) as null|anything in list(5, 10, 15, 30)
	if(!units || QDELETED(src) || !can_brew(user) || QDELETED(B) || B != container || !(choice in brew_options(user.mind.chaos_oath.favour)))
		return
	if(world.time < next_draw)
		to_chat(user, SPAN_WARNING("The broth needs another [ceil((next_draw - world.time) / 10)] seconds."))
		return
	var/label = options[choice]
	if(biofuel < units * fuel_cost(formulae[label]) || B.reagents.get_free_space() < units || !synthesise(label, units, user.mind.chaos_oath.favour))
		to_chat(user, SPAN_WARNING("Check the fuel and the space left in the open bottle."))
		return
	next_draw = world.time + 5 SECONDS
	update_icon()
	to_chat(user, SPAN_NOTICE("You draw [units] units of [label]."))

// The ordinary synthesiser's refill and ration actions do not apply here.
/obj/machinery/chemical_dispenser/plague/OnTopic(mob/user, href_list)
	return TOPIC_HANDLED

/datum/reagent/warp_brew
	name = "cauldron brew"
	description = "A viscous residue from a plague cauldron."
	hidden_from_codex = TRUE
	identify_difficulty = SKILL_MASTER
	var/required_favour = 15
	var/list/gift

/datum/reagent/warp_brew/marrow
	name = "knotted marrow"
	color = "#a45247"
	gift = list("melee_damage" = 1.15)

/datum/reagent/warp_brew/wax
	name = "grave wax"
	color = "#d3bf72"
	gift = list("brute" = 0.85)

/datum/reagent/warp_brew/amber
	name = "fly amber"
	color = "#86ae38"
	required_favour = 40
	gift = list("warp_recovery" = 1.25)

/datum/reagents/proc/brew_portions(count)
	var/list/portions = list()
	for(var/datum/reagent/warp_brew/R in reagent_list)
		if(R.volume >= 5 && R.gift)
			portions += R
			if(length(portions) == count)
				return portions

/datum/reagents/proc/consume_brew(count)
	var/list/portions = brew_portions(count)
	if(!portions)
		return
	var/list/result = list()
	for(var/datum/reagent/warp_brew/R in portions)
		result += R.gift
		remove_reagent(R.type, 5)
	return result

/mob/living/carbon/human/proc/receive_brew(source, list/gift, duration)
	set_physiology_modifiers(source, gift)
	addtimer(new Callback(src, PROC_REF(expire_brew), source, gift), duration)

/mob/living/carbon/human/proc/expire_brew(source, list/gift)
	if(physiology_modifiers?[source] == gift)
		set_physiology_modifiers(source, null)
