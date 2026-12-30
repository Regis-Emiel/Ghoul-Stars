/mob/living/carbon/human
	move_intents = list(/singleton/move_intent/walk)
	var/list/movement_modifiers
	var/movement_delay_multiplier = 1
	var/sprint_delay_multiplier = 1
	var/sprint_cost_multiplier = 1
	var/load_multiplier = 1
	var/walk_load_multiplier = 1
	var/minimum_step_delay = 0

/mob/living/carbon/human/proc/add_movement_modifier(source, multiplier)
	if(!istext(source) || !length(source) || !isnum(multiplier) || multiplier <= 0)
		return
	LAZYSET(movement_modifiers, source, multiplier)
	update_movement_delay_multiplier()

/mob/living/carbon/human/proc/remove_movement_modifier(source)
	if(!istext(source) || !movement_modifiers?[source])
		return
	LAZYREMOVE(movement_modifiers, source)
	update_movement_delay_multiplier()

/mob/living/carbon/human/proc/update_movement_delay_multiplier()
	movement_delay_multiplier = 1
	sprint_delay_multiplier = 1
	minimum_step_delay = 0
	for(var/key in physiology_modifiers)
		minimum_step_delay = max(minimum_step_delay, physiology_modifiers[key]["minimum_step_delay"])
	for(var/source in movement_modifiers)
		if(physiology_modifiers?[source]?["sprint_only"])
			sprint_delay_multiplier *= movement_modifiers[source]
		else
			movement_delay_multiplier *= movement_modifiers[source]

/mob/living/carbon/human/movement_delay(singleton/move_intent/using_intent = move_intent)
	if(ispath(using_intent))
		using_intent = GET_SINGLETON(using_intent)
	var/running = (using_intent.flags & MOVE_INTENT_QUICK) && !lying && !buckled
	var/tally = ..(using_intent)

	var/obj/item/organ/external/H = get_organ(BP_GROIN) // gets species slowdown, which can be reset by robotize()
	if(istype(H))
		tally += H.slowdown

	tally += species.handle_movement_delay_special(src)

	if(!has_gravity())
		tally -= 1 + clamp(get_scaled_skill(SKILL_EVA) - SKILL_TRAINED, 0, 2)

	if(CE_SPEEDBOOST in chem_effects)
		tally -= chem_effects[CE_SPEEDBOOST]

	if(CE_SLOWDOWN in chem_effects)
		tally += chem_effects[CE_SLOWDOWN]

	var/health_deficiency = (maxhealth - health)
	if(health_deficiency >= 40) tally += (health_deficiency / 25)

	if(can_feel_pain())
		if(get_shock() >= 10) tally += (get_shock() / 10) //pain shouldn't slow you down if you can't even feel it

	if(istype(buckled, /obj/structure/bed/chair/wheelchair))
		for(var/organ_name in list(BP_L_HAND, BP_R_HAND, BP_L_ARM, BP_R_ARM))
			var/obj/item/organ/external/E = get_organ(organ_name)
			tally += E ? E.movement_delay(4) : 4
	else
		var/total_item_slowdown = 0
		var/cargo = 0
		var/size_mod = size_strength_mod()
		var/heavy_penalty
		for(var/slot = slot_first to slot_last)
			var/obj/item/I = get_equipped_item(slot)
			if(istype(I))
				cargo += I.haul_weight
				if(slot == slot_wear_suit && power_armour && !running)
					total_item_slowdown += power_armour.walk_slowdown
					continue
				var/item_slowdown = 0
				item_slowdown += I.slowdown_general
				item_slowdown += I.slowdown_per_slot[slot]
				item_slowdown += I.slowdown_accessory

				if(item_slowdown >= 0)
					if(size_mod + 1 > 0)
						item_slowdown = item_slowdown / (size_mod + 1)
					else
						item_slowdown = item_slowdown - size_mod
				if(I.str_requirement)
					if(isnull(heavy_penalty))
						heavy_penalty = heavy_equipment_delay(!running)
					item_slowdown += heavy_penalty

				if(item_slowdown > 0)
					total_item_slowdown += item_slowdown * I.handling_weight_multiplier()
		if(cargo > 0)
			// A full pack is heavy. Keep a hundred-piece ore satchel usable.
			var/pack_load = DEFAULT_BACKPACK_STORAGE / BASE_STORAGE_COST(ITEM_SIZE_SMALL)
			var/cargo_delay = min(cargo, pack_load) * 0.09 + max(0, cargo - pack_load) * 0.01
			cargo_delay *= hauling_delay(!running)
			total_item_slowdown += cargo_delay * (0.8 ** size_mod)
		if(total_item_slowdown > 0)
			total_item_slowdown *= (running ? load_multiplier : walk_load_multiplier)
			if(imperial_origin)
				total_item_slowdown *= imperial_origin.equipment_delay
		// The flat -1 applies even when naked.
		tally += total_item_slowdown - 1

		for(var/organ_name in list(BP_L_LEG, BP_R_LEG, BP_L_FOOT, BP_R_FOOT))
			var/obj/item/organ/external/E = get_organ(organ_name)
			tally += E ? E.movement_delay(4) : 4

	if(shock_stage >= 10 || get_stamina() <= 0)
		tally += 3

	if(is_asystole()) tally += 10  //heart attacks are kinda distracting

	if(aiming && aiming.aiming_at) tally += 5 // Iron sights make you slower, it's a well-known fact.

	if(MUTATION_FAT in src.mutations)
		tally += 1.5
	if (bodytemperature < species.cold_discomfort_level)
		tally += (species.cold_discomfort_level - bodytemperature) / 10 * 1.75

	tally += max(2 * stance_damage, 0) //damaged/missing feet or legs is slow

	// A flat step adjustment so Dexterity cannot multiply injury or load penalties.
	if(skillset && !buckled && !lying && has_gravity())
		tally += clamp((10 - get_attribute(SKILL_DEXTERITY)) * 0.02, -0.24, 0.18)
	tally *= movement_delay_multiplier
	if(running)
		tally *= sprint_delay_multiplier

	if(mRun in mutations)
		tally = 0

	return minimum_step_delay ? max(tally, minimum_step_delay) : tally

/mob/living/carbon/human/proc/heavy_equipment_delay(walking_load = FALSE)
	// A bonus can expire while the item is still equipped.
	var/static/list/delays = list(0.5, 0.5, 0.5, 0.25, 0.1, 0.05, 0, 0)
	return skill_curve(delays, get_scaled_skill(SKILL_STRENGTH, walking_load))

/mob/living/carbon/human/encumbrance(singleton/move_intent/using_intent = move_intent)
	. = ..()
	if(.)
		. *= ((using_intent?.flags & MOVE_INTENT_QUICK) && !lying && !buckled) ? load_multiplier : walk_load_multiplier

/mob/living/carbon/human/size_strength_mod()
	. = ..()
	. += species.strength

/mob/living/carbon/human/Process_Spacemove(allow_movement)
	if(!allow_movement && has_gravity())
		return TRUE
	var/obj/item/tank/jetpack/thrust = get_jetpack()
	if(thrust && thrust.on && (allow_movement || thrust.stabilization_on) && thrust.allow_thrust(0.01, src))
		return 1

	if(suit_jets?.thrust(src, allow_movement))
		return TRUE
	return ..()

/mob/living/carbon/human/proc/jets_stabilized()
	if(suit_jets?.on && suit_jets.stabilization_on)
		return TRUE
	var/obj/item/tank/jetpack/pack = get_jetpack()
	return pack?.on && pack.stabilization_on

/mob/living/carbon/human/proc/get_jetpack()
	if(back)
		if(istype(back,/obj/item/tank/jetpack))
			return back
		else if(istype(back,/obj/item/rig))
			var/obj/item/rig/rig = back
			for(var/obj/item/rig_module/maneuvering_jets/module in rig.installed_modules)
				return module.jets


/mob/living/carbon/human/slip_chance(prob_slip = 5)
	if(!..())
		return 0

	//Check hands and mod slip
	if(!l_hand)	prob_slip -= 2
	else if(l_hand.w_class <= ITEM_SIZE_SMALL)	prob_slip -= 1
	if (!r_hand)	prob_slip -= 2
	else if(r_hand.w_class <= ITEM_SIZE_SMALL)	prob_slip -= 1

	return prob_slip

/mob/living/carbon/human/Check_Shoegrip()
	if(has_mechanicus_grip() || species.check_no_slip(src))
		return 1
	if(shoes && (shoes.item_flags & ITEM_FLAG_NOSLIP) && istype(shoes, /obj/item/clothing/shoes/magboots))  //magboots + dense_object = no floating
		return 1
	if(shoes && (shoes.item_flags & ITEM_FLAG_NOSLIP) && istype(shoes, /obj/item/clothing/shoes/jackboots))  //magboots + dense_object = no floating
		return 1
	return 0

/mob/living/carbon/human/Move()
	. = ..()
	if(.) //We moved
		species.handle_exertion(src)
		handle_leg_damage()

/mob/living/carbon/human/proc/handle_leg_damage()
	if(!can_feel_pain())
		return
	var/crutches = 0
	for (var/obj/item/cane/C as anything in GetAllHeld(/obj/item/cane))
		if(istype(C) && C.can_support)
			crutches++
	for(var/organ_name in list(BP_L_LEG, BP_R_LEG, BP_L_FOOT, BP_R_FOOT))
		var/obj/item/organ/external/E = get_organ(organ_name)
		if(E && (E.is_dislocated() || E.is_broken()))
			if(crutches)
				crutches--
			else
				E.add_pain(10)

/mob/living/carbon/human/can_sprint()
	return (stamina > 0)
