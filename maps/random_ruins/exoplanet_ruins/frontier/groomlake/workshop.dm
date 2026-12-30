/obj/item/seolite_plate
	name = "Seolite impact plating"
	desc = "Overlapping bronze scales slide against one another on a bed of black fibres."
	icon = SEOLITE_TECH
	icon_state = "impact"
	w_class = ITEM_SIZE_LARGE
	haul_weight = 3
	var/channel = "melee"

/obj/item/seolite_plate/ballistic
	name = "Seolite ballistic plating"
	desc = "A honeycomb of deep green ceramic sits between two sheets of bronze."
	icon_state = "ballistic"
	channel = "bullet"

/obj/item/seolite_plate/examine(mob/user)
	. = ..()
	to_chat(user, SPAN_NOTICE("Fit it to a grounded power suit. A wrench releases the clamps. It adds five points of [channel] protection and weighs down the suit."))

/obj/item/clothing/suit/armor
	var/list/defence_plates

/obj/item/clothing/suit/armor/proc/fit_defence(obj/item/seolite_plate/P, mob/living/user)
	if(!isturf(loc) || defence_plates?[P.channel])
		to_chat(user, SPAN_WARNING("Lay the suit down and clear the matching clamps first."))
		return
	if(user.unEquip(P, src) && P.loc == src)
		LAZYSET(defence_plates, P.channel, P)
		haul_weight += P.haul_weight
		to_chat(user, SPAN_NOTICE("You clamp \the [P] to \the [src]."))

/obj/item/clothing/suit/armor/Exited(atom/movable/gone, atom/new_loc)
	. = ..()
	var/obj/item/seolite_plate/P = gone
	if(istype(P) && defence_plates?[P.channel] == P)
		LAZYREMOVE(defence_plates, P.channel)
		haul_weight -= P.haul_weight

/obj/item/melee/energy/armour_drill/seolite
	name = "Seolite diamond auger"
	default_quality = QUALITY_AVERAGE
	desc = "A crown of black diamonds surrounds the tip of the spiral bit. The collar fits a power armour wrist mount."
	icon = 'icons/map_project/port/seolite_auger.dmi'
	icon_override = 'icons/map_project/port/seolite_auger.dmi'
	dig_multiplier = 0.7

/obj/item/organ/internal/augment/seolite
	name = "Seolite marrow regulator"
	desc = "Two hair-thin probes extend from a hollow disc of green stone."
	icon = SEOLITE_TECH
	icon_state = "marrow"
	parent_organ = BP_CHEST
	organ_tag = BP_CHEST + "_aug"
	augment_slots = AUGMENT_CHEST
	install_time = 60 SECONDS
	var/regulating = FALSE

/obj/item/organ/internal/augment/seolite/onInstall()
	sync_regulator()

/obj/item/organ/internal/augment/seolite/Process()
	. = ..()
	sync_regulator()

/obj/item/organ/internal/augment/seolite/proc/sync_regulator()
	var/working = owner && is_usable()
	if(owner && regulating != working)
		regulating = working
		owner.set_physiology_modifiers("seolite_regulator", regulating ? list("natural_healing" = 1.2, "blood_production" = 1.2) : null)

/obj/item/organ/internal/augment/seolite/onRemove()
	if(regulating)
		owner?.set_physiology_modifiers("seolite_regulator", null)
		regulating = FALSE

/obj/item/organ/internal/augment/seolite/Destroy()
	onRemove()
	return ..()

/obj/item/gun/energy/lasgun/laspistol/hellpistol/seolite
	name = "Seolite sun pistol"
	default_quality = QUALITY_MASTERWORK
	desc = "A green lens sits deep in the muzzle. Gold wire runs down the tapered barrel to a pair of contacts in the grip."
	icon = SEOLITE_TECH
	icon_state = "sun"
	item_state = "sun"
	wielded_item_state = "sun"
	item_icons = list(slot_l_hand_str = SEOLITE_TECH, slot_r_hand_str = SEOLITE_TECH, slot_belt_str = SEOLITE_TECH)
	item_state_slots = list(slot_l_hand_str = "sun_l", slot_r_hand_str = "sun_r", slot_belt_str = "sun_belt")
	accuracy = 0.5
	charge_cost = 45
	fire_delay = 3.4
	firemodes = list()
	cell_type = /obj/item/cell/device/high/laspack/hotshot

/obj/item/gun/launcher/syringe/rapid/seolite
	name = "Seolite inoculator"
	default_quality = QUALITY_AVERAGE
	desc = "Seven narrow channels spiral around a spring-loaded shaft."
	icon = SEOLITE_TECH
	icon_state = "inoculator"
	item_state = "inoculator"
	item_icons = list(slot_l_hand_str = SEOLITE_TECH, slot_r_hand_str = SEOLITE_TECH)
	item_state_slots = list(slot_l_hand_str = "inoculator_l", slot_r_hand_str = "inoculator_r")
	max_darts = 7
	accuracy = 1

/obj/item/clothing/head/helmet/flak/seolite
	name = "Seolite forgemaster's helm"
	default_quality = QUALITY_AVERAGE
	desc = "The faceplate is lined with dark glass. Layers of pale ceramic overlap at the nape."
	icon = SEOLITE_TECH
	icon_state = "forgehelm"
	item_state = "forgehelm_worn"
	item_icons = list(slot_head_str = SEOLITE_TECH)
	armor = list(melee = 12, bullet = 13, laser = 23, energy = 16, bomb = 12, bio = 0, rad = 0)
	heat_protection = HEAD
	max_heat_protection_temperature = FIRE_HELMET_MAX_HEAT_PROTECTION_TEMPERATURE

/obj/item/welder_tank/seolite
	name = "Seolite void canister"
	desc = "The mouth of this little canister opens into a dark cavity far deeper than the casing."
	icon = SEOLITE_TECH
	icon_state = "tank_normal"
	max_fuel = 120
	w_class = ITEM_SIZE_SMALL

/obj/item/tank/oxygen_emergency/seolite
	name = "Seolite oxygen regenerator"
	desc = "A stack of wafer-thin silver discs sits beneath the regulator."
	icon = SEOLITE_TECH
	icon_state = "oxygen"
	volume = 18
	var/rest_until = 0

/obj/item/tank/oxygen_emergency/seolite/remove_air_volume(volume_to_return)
	// A low tank limits this breath, not the regulator setting after it refills.
	var/setting = distribute_pressure
	. = ..()
	distribute_pressure = setting

/obj/item/tank/oxygen_emergency/seolite/remove_air(amount)
	. = ..()
	if(.)
		rest_until = world.time + 30 SECONDS

/obj/item/tank/oxygen_emergency/seolite/Process()
	. = ..()
	if(QDELETED(src) || !air_contents || world.time < rest_until || air_contents.temperature < T0C)
		return
	var/space = (10 * ONE_ATMOSPHERE - air_contents.return_pressure()) * volume / (R_IDEAL_GAS_EQUATION * air_contents.temperature)
	if(space > 0.001)
		air_contents.adjust_gas(GAS_OXYGEN, min(space, 0.01))
		if(round(air_contents.return_pressure() / 1015 * gauge_cap) != previous_gauge_pressure)
			queue_icon_update()

/obj/item/rnd/seolite_regulator
	name = "Seolite cryogenic regulator"
	desc = "A fine network of capillaries runs through a block of clear ceramic."
	icon = SEOLITE_TECH
	icon_state = "regulator"
	origin_tech = list(TECH_BIO = 5, TECH_MATERIAL = 5)
	knowledge_favour = 5

/obj/item/cell/high/seolite/examine(mob/user)
	. = ..()
	to_chat(user, SPAN_NOTICE("A weld along the outer seam would expose contacts suitable for a lasgun."))

/obj/item/cell/high/seolite/use_tool(obj/item/tool, mob/living/user, list/click_params)
	if(!isWelder(tool))
		return ..()
	var/obj/item/weldingtool/W = tool
	if(!isturf(loc) || !W.isOn())
		to_chat(user, SPAN_NOTICE("Set the cell down and light the welder first."))
		return TRUE
	if(do_after(user, 3 SECONDS, src) && !QDELETED(src) && isturf(loc) && user.use_sanity_check(src, W) && W.isOn() && W.remove_fuel(1, user))
		var/obj/item/cell/device/high/laspack/seolite/P = new(loc)
		P.charge = min(charge, P.maxcharge)
		P.update_icon()
		qdel(src)
	return TRUE

/obj/item/cell/device/high/laspack/seolite
	name = "adapted Seolite laspack"
	desc = "A rough cut along the casing exposes two broad contacts."
	icon = SEOLITE_TECH
	icon_state = "laspack"
	maxcharge = 1500

/obj/item/exploration_loot/shiny_gem/seolite/ruby
	name = "faceted Seolite ruby"
	desc = "A brass pin passes through the centre of the red stone."
	icon = SEOLITE_TECH
	icon_state = "ruby"

/obj/random/loot/seolite/workshop
	name = "Seolite workshop stores"

/obj/random/loot/seolite/workshop/spawn_choices()
	return list(
		/obj/item/cell/high/seolite = 25,
		/obj/item/stock_parts/scanning_module/adv/seolite = 25,
		/obj/item/welder_tank/seolite = 20,
		/obj/item/wirecutters/crystal = 15,
		/obj/item/screwdriver/crystal = 15
	)

/obj/random/loot/seolite/machinery
	name = "Seolite atmospheric parts"

/obj/random/loot/seolite/machinery/spawn_choices()
	return list(
		/obj/item/rnd/seolite_regulator = 25,
		/obj/item/cell/high/seolite = 25,
		/obj/item/stock_parts/scanning_module/adv/seolite = 30,
		/obj/item/rnd/power5 = 20
	)

/obj/item
	var/seolite_tempered = FALSE

/obj/item/proc/temper_seolite()
	if(seolite_tempered || force <= 0)
		return FALSE
	seolite_tempered = TRUE
	force *= 1.1
	var/obj/item/material/twohanded/T = src
	if(istype(T))
		T.force_wielded *= 1.1
		T.force_unwielded *= 1.1
	var/obj/item/melee/energy/E = src
	if(istype(E))
		E.active_force *= 1.1
	return TRUE

/obj/item/seolite_hammer
	name = "Seolite forging hammer"
	desc = "The square face of the hammer is flecked with gold."
	icon = SEOLITE_TECH
	icon_state = "hammer"
	force = 12
	slot_flags = SLOT_BELT

/obj/structure/hivedecor/groomlake/forge
	name = "Seolite forge"
	desc = "The fire burns beneath a slab of black stone."
	icon = 'icons/map_project/port/seolite_crucible.dmi'
	icon_state = "forge"
	var/spent = FALSE
	var/obj/item/workpiece
	var/hammering = FALSE

/obj/structure/hivedecor/groomlake/forge/examine(mob/user)
	. = ..()
	if(spent)
		to_chat(user, SPAN_NOTICE("Only grey ash remains. The forge is inert."))
	else
		to_chat(user, SPAN_NOTICE("Strange arcane dust glitters in the grooves. There is enough to temper one weapon with a forging hammer. Tempering requires Trained or higher in Fabrication."))
	if(workpiece)
		to_chat(user, SPAN_NOTICE("\The [workpiece] lies on the stone."))

/obj/structure/hivedecor/groomlake/forge/attack_hand(mob/user)
	if(!CanPhysicallyInteract(user) || hammering || !workpiece)
		return
	user.put_in_hands(workpiece)
	return TRUE

/obj/structure/hivedecor/groomlake/forge/Exited(atom/movable/gone, atom/new_loc)
	. = ..()
	if(gone == workpiece)
		workpiece = null

/obj/structure/hivedecor/groomlake/forge/Destroy()
	workpiece?.forceMove(get_turf(src))
	return ..()

/obj/structure/hivedecor/groomlake/forge/use_tool(obj/item/tool, mob/living/user, list/click_params)
	if(spent || hammering)
		return TRUE
	if(!workpiece)
		if(!tool.force || tool.seolite_tempered || !(istype(tool, /obj/item/material) || istype(tool, /obj/item/melee) || istype(tool, /obj/item/gun) || istype(tool, /obj/item/pickaxe)))
			to_chat(user, SPAN_NOTICE("Place an untempered weapon on the forge first."))
			return TRUE
		if(user.unEquip(tool, src) && tool.loc == src)
			workpiece = tool
			to_chat(user, SPAN_NOTICE("You lay \the [tool] on the stone."))
		return TRUE
	if(!istype(tool, /obj/item/seolite_hammer))
		to_chat(user, SPAN_NOTICE("Use the forging hammer or lift the weapon off by hand."))
		return TRUE
	if(!user.skill_check(SKILL_CONSTRUCTION, SKILL_TRAINED))
		to_chat(user, SPAN_WARNING("You lack the skill to work the metal."))
		return TRUE
	var/obj/item/piece = workpiece
	hammering = TRUE
	for(var/i = 1 to 3)
		playsound(src, 'sound/items/blacksmith/vanderlin_anvil.ogg', 65, FALSE)
		if(!do_after(user, 1 SECOND, src) || QDELETED(piece) || workpiece != piece || !user.use_sanity_check(src, tool))
			hammering = FALSE
			return TRUE
	hammering = FALSE
	if(piece.temper_seolite())
		spent = TRUE
		visible_message(SPAN_NOTICE("The last of the dust sinks into \the [piece]. The fire dies."))
		icon_state = "heater"
		user.put_in_hands(piece)
	return TRUE

/obj/structure/hivedecor/groomlake/mender
	name = "Seolite repair cradle"
	desc = "Three concentric rings surround a narrow trough. A glass needle hangs from the innermost ring."
	icon = SEOLITE_TECH
	icon_state = "mender"
	health_max = 60
	var/misaligned = FALSE
	var/busy = FALSE

/obj/structure/hivedecor/groomlake/mender/post_health_change(health_mod, prior_health, damage_type)
	. = ..()
	if(health_mod < 0)
		misaligned = TRUE
		icon_state = "misaligned"

/obj/structure/hivedecor/groomlake/mender/examine(mob/user)
	. = ..()
	to_chat(user, SPAN_NOTICE("A wrench releases the floor bolts. The cradle accepts armour, plates and weapons."))
	if(misaligned)
		to_chat(user, SPAN_WARNING("The rings are out of true. It will take an expert welder to align them."))

/obj/structure/hivedecor/groomlake/mender/use_tool(obj/item/tool, mob/living/user, list/click_params)
	if(user.a_intent == I_HURT)
		return ..()
	if(busy)
		return TRUE
	if(isWrench(tool))
		anchored = !anchored
		to_chat(user, SPAN_NOTICE("You [anchored ? "secure" : "release"] the floor bolts."))
		return TRUE
	if(!anchored)
		to_chat(user, SPAN_WARNING("Bolt the cradle down first."))
		return TRUE
	if(misaligned)
		var/obj/item/weldingtool/W = tool
		if(!istype(W) || !W.isOn())
			to_chat(user, SPAN_WARNING("The rings need realigning with a lit welder."))
			return TRUE
		busy = TRUE
		if(do_after(user, 6 SECONDS, src) && !QDELETED(src) && user.use_sanity_check(src, W) && W.isOn() && W.remove_fuel(1, user))
			if(user.skill_check(SKILL_CONSTRUCTION, SKILL_TRAINED) && contest_roll() >= contest_dc(29 - 3 * user.get_scaled_skill(SKILL_CONSTRUCTION)))
				misaligned = FALSE
				restore_health(get_max_health())
				icon_state = initial(icon_state)
				to_chat(user, SPAN_NOTICE("The rings settle into alignment."))
			else
				to_chat(user, SPAN_WARNING("The needle still catches on the rim."))
		busy = FALSE
		return TRUE
	var/static/list/accepted = list(
		/obj/item/clothing/suit/space, /obj/item/clothing/suit/armor, /obj/item/clothing/head/helmet,
		/obj/item/seolite_plate, /obj/item/shield, /obj/item/gun, /obj/item/melee,
		/obj/item/material/sword, /obj/item/material/knife, /obj/item/material/twohanded,
		/obj/item/material/hatchet, /obj/item/material/harpoon, /obj/item/material/scythe,
		/obj/item/material/star, /obj/item/material/armblade
	)
	if(!tool.armor_durability() && !is_type_in_list(tool, accepted))
		to_chat(user, SPAN_WARNING("The cradle only accepts weapons, armour and plates."))
		return TRUE
	if(!needs_repair(tool))
		to_chat(user, SPAN_NOTICE("The cradle finds no damage on \the [tool]."))
		return TRUE
	busy = TRUE
	if(do_after(user, 2 SECONDS, src) && !QDELETED(src) && !misaligned && user.use_sanity_check(src, tool) && needs_repair(tool) && user.unEquip(tool, src) && tool.loc == src)
		repair_item(tool)
		tool.forceMove(get_turf(user))
		user.put_in_hands(tool)
		if(prob(5))
			misaligned = TRUE
			icon_state = "misaligned"
			visible_message(SPAN_WARNING("The rings strike one another with a sharp crack."))
	busy = FALSE
	return TRUE

/obj/structure/hivedecor/groomlake/mender/proc/needs_repair(obj/item/I)
	if(I.armor_wear || I.health_damaged())
		return TRUE
	var/obj/item/clothing/suit/space/S = I
	if(istype(S) && length(S.breaches))
		return TRUE
	var/obj/item/melee/energy/E = I
	if(istype(E) && (E.damaged || E.disabled > world.time))
		return TRUE
	var/obj/item/gun/projectile/G = I
	if(istype(G) && G.is_jammed)
		return TRUE
	var/datum/extension/armor/ablative/A = get_extension(I, /datum/extension/armor)
	if(istype(A))
		for(var/key in A.max_armor_values)
			if(A.armor_values[key] < A.max_armor_values[key])
				return TRUE
	for(var/obj/item/seolite_plate/plate in I)
		if(needs_repair(plate))
			return TRUE
	for(var/obj/item/clothing/accessory/P in I)
		if(P.armor_durability() && needs_repair(P))
			return TRUE
	return FALSE

/obj/structure/hivedecor/groomlake/mender/proc/repair_item(obj/item/I)
	var/obj/item/clothing/suit/space/S = I
	if(istype(S) && length(S.breaches))
		for(var/datum/breach/B in S.breaches)
			qdel(B)
		S.breaches.Cut()
		S.calc_breach_damage()
	I.armor_wear = 0
	I.armor_repair_index = 1
	I.restore_health(I.get_max_health())
	var/datum/extension/armor/ablative/A = get_extension(I, /datum/extension/armor)
	if(istype(A))
		A.armor_values = A.max_armor_values.Copy()
		A.last_reported_damage = null
	var/obj/item/melee/energy/E = I
	if(istype(E))
		E.damaged = FALSE
		E.disabled = 0
	var/obj/item/gun/projectile/G = I
	if(istype(G))
		G.is_jammed = FALSE
	for(var/obj/item/seolite_plate/plate in I)
		repair_item(plate)
	for(var/obj/item/clothing/accessory/P in I)
		if(P.armor_durability())
			repair_item(P)
	I.update_icon()
