/*
Contains most of the procs that are called when a mob is attacked by something

bullet_act
ex_act
meteor_act

*/

/mob/living/carbon/human
	var/combat_mode = FALSE
	var/defence_until = 0
	var/defence_ready = 0
	var/timed_parry = 0
	var/timed_evasion = 0

/client/verb/timed_defence()
	set name = ".timed-defence"
	set hidden = TRUE
	var/mob/living/carbon/human/H = mob
	if(istype(H) && H.begin_timed_defence())
		sound_to(src, 'sound/effects/ui_toggle.ogg')

/mob/living/carbon/human/proc/begin_timed_defence()
	if(world.time < defence_ready || lying || buckled || incapacitated(INCAPACITATION_ALL) || controlled_by_grab())
		return FALSE
	defence_until = world.time + 0.8 SECONDS
	defence_ready = defence_until + 2 SECONDS
	timed_parry = rand(5, 8)
	timed_evasion = rand(3, 6)
	return TRUE


/mob/living/carbon/human/proc/timed_defence_active()
	return world.time < defence_until && !lying && !buckled && !controlled_by_grab() && !incapacitated(INCAPACITATION_ALL)

/client/verb/CombatModeToggle()
	set hidden = 1
	if(ishuman(mob))
		var/mob/living/carbon/human/H = mob
		if(H.set_combat_mode(!H.combat_mode))
			sound_to(src, H.combat_mode ? 'sound/effects/ui_toggle.ogg' : 'sound/effects/ui_toggleoff.ogg')

/mob/living/carbon/human/proc/set_combat_mode(enabled)
	if(combat_mode == enabled || (enabled && (stat || get_stamina() <= 0)))
		return FALSE
	combat_mode = enabled
	if(enabled)
		new /obj/temp_visual/combat_alert(src)
	else
		for(var/obj/temp_visual/combat_alert/alert in vis_contents)
			qdel(alert)
	var/client/C = client || my_client
	if(C)
		var/static/icon/crosshair = icon('icons/map_project/port/aim.dmi', "all")
		C.mouse_pointer_icon = enabled ? crosshair : initial(C.mouse_pointer_icon)
	return TRUE

/mob/living/carbon/human/proc/get_projectile_evasion()
	if(lying || incapacitated(INCAPACITATION_ALL))
		return 0
	if(controlled_by_grab())
		return 0
	var/dexterity_skill = skillset ? get_scaled_skill(SKILL_DEXTERITY) : SKILL_TRAINED
	var/training_bonus = clamp(dexterity_skill - SKILL_TRAINED, 0, SKILL_LEGEND - SKILL_TRAINED) * 0.6
	var/size_penalty = max(0, mob_size_difference(mob_size, MOB_MEDIUM)) * 0.5
	// A gun in either hand takes precedence. Two blades don't stack.
	var/left = l_hand?.held_evasion || 0
	var/right = r_hand?.held_evasion || 0
	var/held = (left < 0 || right < 0) ? min(left, right) : max(left, right)
	if(world.time < defence_until && !deflect_shots && !buckled)
		held += timed_evasion
	// A fresh sidestep applies five times this value.
	return max(0, species.projectile_evasion - size_penalty) + training_bonus + (held + physiology_bonus("evasion_points") + (combat_mode ? 3 : 0)) / 5

/mob/living/carbon/human/proc/shot_deflection_chance(obj/item/projectile/P)
	if(!deflect_shots || !power_armour || lying || incapacitated(INCAPACITATION_ALL) || controlled_by_grab())
		return 0
	if(P.large_spell || P.nodamage || P.firer == src || !P.starting || get_dist(P.starting, src) <= 1)
		return 0
	// A fresh sidestep gains ten points over a stationary target before evasion.
	return clamp(15 + 5 * get_projectile_evasion(), 5, 40)

/mob/living/carbon/human/proc/guard_shot(obj/item/projectile/P, damage, roll = rand(1, 100))
	if(damage <= 0 || roll > shot_deflection_chance(P))
		return damage
	to_chat(src, SPAN_NOTICE("You turn the hit into a glancing blow."))
	return damage * 0.5

/mob/living/carbon/human/bullet_act(obj/item/projectile/P, def_zone)
	if (status_flags & GODMODE)
		return PROJECTILE_FORCE_MISS

	def_zone = check_zone(def_zone)
	if(!has_organ(def_zone))
		return PROJECTILE_FORCE_MISS //if they don't have the organ in question then the projectile just passes by.

	if(divine_miss())
		return PROJECTILE_FORCE_MISS

	//Shields
	var/shield_check = check_shields(P.get_damage_against(src), P, null, def_zone, "the [P.name]")
	if(shield_check)
		if(shield_check < 0)
			return shield_check
		else
			P.on_blocked(src, def_zone)
			return 100

	var/blocked = ..(P, def_zone)

	radio_interrupt_cooldown = world.time + (RADIO_INTERRUPT_DEFAULT * 0.8)

	return blocked

/mob/living/carbon/human/stun_effect_act(stun_amount, agony_amount, def_zone, used_weapon)
	var/obj/item/organ/external/affected = get_organ(check_zone(def_zone))
	if(!affected)
		return

	var/siemens_coeff = get_siemens_coefficient_organ(affected)
	stun_amount *= siemens_coeff
	agony_amount *= siemens_coeff
	agony_amount *= affected.get_agony_multiplier()
	// Security weapons resolve their own save instead of rolling a second limb disable.
	var/obj/item/device = used_weapon
	var/dc = 0
	var/strength = 0
	if(istype(device, /obj/item/melee/baton))
		var/obj/item/melee/baton/B = device
		dc = B.shock_dc
		strength = B.agonyforce
	else if(istype(device, /obj/item/projectile))
		var/obj/item/projectile/P = device
		strength = initial(P.agony)
		switch(P.type)
			if(/obj/item/projectile/energy/electrode, /obj/item/projectile/energy/electrode/green)
				dc = 11
			if(/obj/item/projectile/energy/electrode/stunshot)
				dc = 14
			if(/obj/item/projectile/beam/stun, /obj/item/projectile/beam/stun/smalllaser)
				dc = 10
			if(/obj/item/projectile/beam/stun/heavy)
				dc = 13
	if(dc)
		if(!affected.can_feel_pain() || agony_amount <= 0)
			return
		var/contact = CLAMP01((agony_amount - chem_effects[CE_PAINKILLER] / 4) * felt_pain_multiplier() / max(1, strength))
		if(contact <= 0)
			return
		var/margin = security_impact(round(dc * contact, 1), min(50, strength * 0.75) * contact, TRUE)
		agony_amount *= margin <= -5 ? 0.25 : (margin <= 0 ? 0.6 : 1)
	else
		affected.stun_act(stun_amount, agony_amount)

	radio_interrupt_cooldown = world.time + RADIO_INTERRUPT_DEFAULT

	if(!affected.can_feel_pain() || (chem_effects[CE_PAINKILLER]/3 > agony_amount))//stops blurry eyes and stutter if you can't feel pain
		agony_amount = 0

	..(stun_amount, agony_amount, def_zone, used_weapon)

/mob/living/carbon/human/get_blocked_ratio(def_zone, damage_type, damage_flags, armor_pen, damage)
	if(!def_zone && (damage_flags & DAMAGE_FLAG_DISPERSED))
		var/tally = 0
		for(var/zone in organ_rel_size)
			if(has_organ(zone))
				tally += organ_rel_size[zone]
		if(!tally)
			return 0
		var/blocked = 0
		for(var/zone in organ_rel_size)
			if(has_organ(zone))
				var/share = organ_rel_size[zone] / tally
				blocked += get_blocked_ratio(zone, damage_type, damage_flags, armor_pen, damage * share) * share
		return clamp(blocked, 0, 1)
	if(damage > 0 && (damage_type == DAMAGE_BRUTE || damage_type == DAMAGE_BURN))
		var/list/result = modify_damage_by_armor(def_zone, damage, damage_type, damage_flags, src, armor_pen, silent = TRUE, preview = TRUE)
		return clamp(1 - result[1] / damage, 0, 1)
	return ..()

/mob/living/carbon/human/get_armors_by_zone(obj/item/organ/external/def_zone, damage_type, damage_flags, list/hit_layers)
	if(!def_zone)
		def_zone = ran_zone()
	if(!istype(def_zone))
		def_zone = get_organ(check_zone(def_zone))
	if(!def_zone)
		return ..()

	. = list()
	var/key = get_armor_key(damage_type, damage_flags)
	var/reinforce = key == "bullet" || key == "laser"
	var/datum/extension/armor/suit_armor
	var/datum/extension/armor/limb_guard
	var/datum/extension/armor/plate
	var/datum/extension/armor/bodyglove
	var/list/protective_gear = list(head, wear_mask, wear_suit, w_uniform, gloves, shoes)
	for(var/obj/item/clothing/gear in protective_gear)
		for(var/obj/item/clothing/accessory/bling in gear.accessories)
			if(!(bling.body_parts_covered & def_zone.body_part))
				continue
			var/datum/extension/armor/insert = get_extension(bling, /datum/extension/armor)
			if(!insert)
				continue
			if(reinforce && istype(bling, /obj/item/clothing/accessory/armor_plate))
				if(bling.slot == ACCESSORY_SLOT_UTILITY)
					if(gear == w_uniform && insert.get_value(key) > (bodyglove?.get_value(key) || 0))
						bodyglove = insert
					continue
				if(gear == wear_suit)
					if(insert.get_value(key) > (plate?.get_value(key) || 0))
						plate = insert
					continue
			if(reinforce && gear == wear_suit && (istype(bling, /obj/item/clothing/accessory/arm_guards) || istype(bling, /obj/item/clothing/accessory/leg_guards)))
				limb_guard = insert
				continue
			. += insert
		if(gear.body_parts_covered & def_zone.body_part)
			var/datum/extension/armor/armor = get_extension(gear, /datum/extension/armor)
			if(!armor)
				continue
			. += armor
			if(reinforce && gear == wear_suit && armor.get_value(key))
				suit_armor = armor

	// Don't change the suit's rating for subsequent hits.
	if(limb_guard)
		if(suit_armor)
			plate = limb_guard
		else
			suit_armor = limb_guard
			. += limb_guard
			var/obj/item/guard = limb_guard.holder
			.[limb_guard] = (key == "bullet" ? ARMOR_BALLISTIC_BASIC : ARMOR_LASER_BASIC) * guard.armor_effectiveness()
	if(suit_armor && (plate || bodyglove))
		.[suit_armor] += (plate?.get_value(key) || 0) + (bodyglove?.get_value(key) || 0)
		if(hit_layers)
			hit_layers[suit_armor] = list(plate?.holder, bodyglove?.holder)
	else if(bodyglove)
		// An unsupported bodyglove is lighter than basic armour.
		var/obj/item/glove = bodyglove.holder
		var/basic = key == "bullet" ? ARMOR_BALLISTIC_BASIC : ARMOR_LASER_BASIC
		. += bodyglove
		.[bodyglove] = (basic - 5) * glove.armor_effectiveness()

	if(def_zone.prosthesis && BP_IS_ROBOTIC(def_zone))
		. += get_extension(def_zone, /datum/extension/armor)

	// Add inherent armor to the end of list so that protective equipment is checked first
	. += ..()
	var/obj/item/organ/internal/augment/armor/skin/skin = get_iron_flesh()
	if(skin)
		var/datum/extension/armor/iron_flesh = get_extension(skin, /datum/extension/armor)
		. += iron_flesh
		if(def_zone.body_part & FULL_TORSO)
			var/obj/item/organ/internal/augment/spine/spine = get_vitae_spine()
			if(spine)
				switch(key)
					if("bullet", "laser", "melee")
						.[iron_flesh] = spine.torso_bonus * spine.armor_effectiveness()
					if("energy")
						.[iron_flesh] = spine.energy_bonus * spine.armor_effectiveness()
				if(hit_layers && .[iron_flesh])
					hit_layers[iron_flesh] = list(spine)
	else if(hit_layers && damage_type == DAMAGE_BRUTE)
		var/obj/item/organ/internal/augment/armor/mesh = internal_organs_by_name?[BP_CHEST + "_aug_armor"]
		if(istype(mesh) && !istype(mesh, /obj/item/organ/internal/augment/armor/skin))
			hit_layers["mesh"] = mesh
	if(daemon_skin)
		. += daemon_skin

//this proc returns the Siemens coefficient of electrical resistivity for a particular external organ.
/mob/living/carbon/human/proc/get_siemens_coefficient_organ(obj/item/organ/external/def_zone)
	if (!def_zone)
		return 1.0

	var/siemens_coefficient = max(species.siemens_coefficient,0)
	if(def_zone.prosthesis && BP_IS_ROBOTIC(def_zone))
		siemens_coefficient *= def_zone.siemens_coefficient

	var/list/clothing_items = list(head, wear_mask, wear_suit, w_uniform, gloves, shoes) // What all are we checking?
	for(var/obj/item/clothing/C in clothing_items)
		for(var/obj/item/clothing/accessories in C.accessories)
			if (accessories.body_parts_covered & def_zone.body_part)
				siemens_coefficient *= accessories.siemens_coefficient
		if(istype(C) && (C.body_parts_covered & def_zone.body_part)) // Is that body part being targeted covered?
			siemens_coefficient *= C.siemens_coefficient

	return siemens_coefficient

/mob/living/carbon/human/proc/check_head_coverage()

	for(var/obj/item/clothing/bp in list(head, wear_mask, wear_suit, w_uniform))
		if(bp.body_parts_covered & HEAD)
			return 1
	return 0

//Used to check if they can be fed food/drinks/pills
/mob/living/carbon/human/check_mouth_coverage()
	var/list/protective_gear = list(head, wear_mask, wear_suit, w_uniform)
	for(var/obj/item/gear in protective_gear)
		if(istype(gear) && (gear.body_parts_covered & FACE) && !(gear.item_flags & ITEM_FLAG_FLEXIBLEMATERIAL))
			return gear

///Returns null or the first equipped item covering the bodypart
/mob/living/carbon/human/proc/get_clothing_coverage(bodypart)
	switch(bodypart)
		if (BP_HEAD)
			bodypart = HEAD
		if (BP_EYES)
			bodypart = EYES
		if (BP_MOUTH)
			bodypart = FACE
		if (BP_CHEST)
			bodypart = UPPER_TORSO
		if (BP_GROIN)
			bodypart = LOWER_TORSO
		if (BP_L_ARM, BP_R_ARM)
			bodypart =  ARMS
		if (BP_L_HAND,  BP_R_HAND)
			bodypart =  HANDS
		if (BP_L_LEG, BP_R_LEG)
			bodypart = LEGS
		if (BP_L_FOOT, BP_R_FOOT)
			bodypart = FEET

	for(var/obj/item/clothing/C in list(head, wear_mask, wear_suit, w_uniform, gloves, shoes, glasses))
		if (C.body_parts_covered & bodypart)
			return C
	return null

/mob/living/carbon/human/proc/check_shields(damage = 0, atom/damage_source = null, mob/attacker = null, def_zone = null, attack_text = "the attack")

	var/obj/item/projectile/P = damage_source
	if(psi && istype(P) && P.starting && !(P.damage_flags() & DAMAGE_FLAG_BYPASS_PSI) && !P.disrupts_psionics() && prob(psi.get_armour(get_armor_key(P.damage_type, P.damage_flags())) * 0.5) && psi.spend_power(round(damage/10)))
		visible_message(SPAN_DANGER("\The [src] deflects [attack_text]!"))
		P.redirect(P.starting.x + rand(-2,2), P.starting.y + rand(-2,2), get_turf(src), src)
		return PROJECTILE_FORCE_MISS

	for(var/obj/item/shield in list(l_hand, r_hand, wear_suit))
		if(!shield) continue
		. = shield.handle_shield(src, damage, damage_source, attacker, def_zone, attack_text)
		if(.) return
	return 0

/mob/living/carbon/human/proc/resolve_hand_attack(damage, mob/living/user, target_zone)
	if(user != src && divine_miss())
		return
	if (user == src || species.species_flags & SPECIES_FLAG_NO_BLOCK)
		return target_zone

	var/accuracy_penalty = melee_accuracy_penalty(user)
	var/hit_zone = get_zone_with_miss_chance(target_zone, src, accuracy_penalty)

	if (!hit_zone)
		return
	if (check_shields(damage, null, user, hit_zone, user.name))
		return

	var/obj/item/organ/external/affecting = get_organ(hit_zone)
	if (!affecting || affecting.is_stump())
		to_chat(user, SPAN_DANGER("They are missing that limb!"))
		return

	return hit_zone

/mob/living/carbon/human/resolve_item_attack(obj/item/I, mob/living/user, target_zone)

	for (var/obj/item/grab/G in grabbed_by)
		if (G.resolve_item_attack(user, I, target_zone))
			return

	if(user != src && divine_miss())
		return
	if (user == src || species.species_flags & SPECIES_FLAG_NO_BLOCK)
		return target_zone

	var/accuracy_penalty = melee_accuracy_penalty(user, I)

	var/hit_zone = get_zone_with_miss_chance(target_zone, src, accuracy_penalty)

	if (!hit_zone)
		visible_message(SPAN_DANGER("\The [user] misses [src] with \the [I]!"))
		return

	if (check_shields(I.melee_force() * user.get_melee_size_damage_multiplier(), I, user, hit_zone, "the [I.name]"))
		return

	var/obj/item/organ/external/affecting = get_organ(hit_zone)
	if (!affecting || affecting.is_stump())
		to_chat(user, SPAN_DANGER("They are missing that limb!"))
		return

	return hit_zone

/mob/living/carbon/human/hit_with_weapon(obj/item/I, mob/living/user, effective_force, hit_zone, list/impact)
	var/obj/item/organ/external/affecting = get_organ(hit_zone)
	if (!affecting)
		return FALSE

	if(power_armour && (wear_suit?.body_parts_covered & affecting.body_part) && istype(I, /obj/item/psychic_power/psiblade))
		var/obj/item/psychic_power/psiblade/blade = I
		if(!blade.pierces_power_armour)
			to_chat(user, SPAN_WARNING("The power armour turns your blade aside. A Delta manifestation is required."))
			return FALSE

	if (user.a_intent == I_DISARM)
		effective_force *= 0.80 //reduced effective force...

	LAZYINITLIST(impact)
	if(!..(I, user, effective_force, hit_zone, impact))
		return FALSE
	effective_force = (impact["force"] || effective_force) / EXPERIENCED_MELEE_FORCE
	var/blocked = impact["blocked"] || 0
	if(blocked >= 1)
		return TRUE
	if(user.a_intent == I_DISARM)
		attack_joint(affecting, I, effective_force, 0.5, blocked)

	// Heavy weapons keep their damage without guaranteeing a knockdown.
	var/unimpeded_force = (1 - blocked) * effective_force
	if(unimpeded_force > 30)
		unimpeded_force = 30 + 30 * (unimpeded_force - 30) / unimpeded_force
	if(istype(I, /obj/item/material/knife/ritual/plague) && !BP_IS_ROBOTIC(affecting))
		var/obj/item/material/knife/ritual/plague/blade = I
		blade.deliver(user, src)
	if (unimpeded_force > 10 || unimpeded_force >= 5 && prob(33))
		forcesay(GLOB.hit_appends)	//forcesay checks stat already
		radio_interrupt_cooldown = world.time + (RADIO_INTERRUPT_DEFAULT * 0.8) //getting beat on can briefly prevent radio use
	if ((I.damtype == DAMAGE_BRUTE || I.damtype == DAMAGE_PAIN) && prob(25 + (unimpeded_force * 2)))
		if (!stat)
			if (!headcheck(hit_zone))
				if (prob(min(100, unimpeded_force + 5) * get_melee_knockdown_chance_multiplier()))
					apply_effect(3, EFFECT_WEAKEN, 100 * blocked)
					visible_message(SPAN_DANGER("[src] has been knocked down!"))
		//Apply blood
		attack_bloody(I, user, unimpeded_force, hit_zone)
	return TRUE

/mob/living/carbon/human/proc/attack_bloody(obj/item/W, mob/living/attacker, effective_force, hit_zone)
	if (W.damtype != DAMAGE_BRUTE)
		return

	//make non-sharp low-force weapons less likely to be bloodied
	if(W.sharp || prob(effective_force*4))
		if(!(W.atom_flags & ATOM_FLAG_NO_BLOOD))
			W.add_blood(src)
	else
		return //if the weapon itself didn't get bloodied than it makes little sense for the target to be bloodied either

	//getting the weapon bloodied is easier than getting the target covered in blood, so run prob() again
	if(prob(33 + W.sharp ? 10 : 0))
		var/turf/location = loc
		if(istype(location, /turf/simulated))
			location.add_blood(src)
		if(ishuman(attacker))
			var/mob/living/carbon/human/H = attacker
			if(get_dist(H, src) <= 1) //people with TK won't get smeared with blood
				H.bloody_body(src)
				H.bloody_hands(src)

		switch(hit_zone)
			if(BP_HEAD)
				if(wear_mask)
					wear_mask.add_blood(src)
					update_inv_wear_mask(0)
				if(head)
					head.add_blood(src)
					update_inv_head(0)
				if(glasses && prob(33))
					glasses.add_blood(src)
					update_inv_glasses(0)
			if(BP_CHEST)
				bloody_body(src)

/mob/living/carbon/human/proc/projectile_hit_bloody(obj/item/projectile/P, effective_force, hit_zone, obj/item/organ/external/organ)
	if (P.damage_type != DAMAGE_BRUTE || P.nodamage)
		return
	if(!(P.sharp || prob(effective_force*4)))
		return
	if(prob(effective_force))
		var/turf/location = loc
		if(istype(location, /turf/simulated))
			location.add_blood(src)
		if(hit_zone)
			organ = get_organ(hit_zone)
		var/list/bloody = get_covering_equipped_items(organ.body_part)
		for(var/obj/item/clothing/C in bloody)
			C.add_blood(src)
			C.update_clothing_icon()

/mob/living/carbon/human/proc/attack_joint(obj/item/organ/external/organ, obj/item/W, effective_force, dislocate_mult, blocked)
	if(!organ || (organ.dislocated == 2) || (organ.dislocated == -1) || blocked >= 1)
		return 0
	if (W.damtype != DAMAGE_BRUTE)
		return 0

	//want the dislocation chance to be such that the limb is expected to dislocate after dealing a fraction of the damage needed to break the limb
	var/dislocate_chance = effective_force/(dislocate_mult * organ.min_broken_damage * config.organ_health_multiplier) * (organ.damage * 1.75)
	if(prob(dislocate_chance * (1 - blocked)))
		visible_message(SPAN_CLASS("danger", "[src]'s [organ.joint] [pick("gives way","caves in","crumbles","collapses")]!"))
		organ.dislocate(1)
		return 1
	return 0

/mob/living/carbon/human/emag_act(remaining_charges, mob/user, emag_source)
	var/obj/item/organ/external/affecting = get_organ(user.zone_sel.selecting)
	if(!affecting || !BP_IS_ROBOTIC(affecting))
		to_chat(user, SPAN_WARNING("That limb isn't robotic."))
		return -1
	if(affecting.status & ORGAN_SABOTAGED)
		to_chat(user, SPAN_WARNING("[src]'s [affecting.name] is already sabotaged!"))
		return -1
	to_chat(user, SPAN_NOTICE("You sneakily slide [emag_source] into the dataport on [src]'s [affecting.name] and short out the safeties."))
	affecting.status |= ORGAN_SABOTAGED
	return 1

//this proc handles being hit by a thrown atom
/mob/living/carbon/human/hitby(atom/movable/AM as mob|obj, datum/thrownthing/TT)

	if(isobj(AM))
		var/obj/O = AM

		if(in_throw_mode && !get_active_hand() && TT.speed <= THROWFORCE_SPEED_DIVISOR)	//empty active hand and we're in throw mode
			if(!incapacitated())
				if(isturf(O.loc))
					put_in_active_hand(O)
					visible_message(SPAN_WARNING("[src] catches [O]!"))
					throw_mode_off()
					return

		var/dtype = O.damtype
		var/throw_damage = O.throwforce*(TT.speed/THROWFORCE_SPEED_DIVISOR)

		var/zone = BP_CHEST
		if (TT.target_zone)
			zone = check_zone(TT.target_zone)
		else
			zone = ran_zone()	//Hits a random part of the body, -was already geared towards the chest

		//check if we hit
		var/miss_chance = max(15*(TT.dist_travelled-2),0)
		if(TT.thrower?.skillset)
			miss_chance -= 3 * (TT.thrower.attack_skill(SKILL_COMBAT) - SKILL_TRAINED)
		zone = get_zone_with_miss_chance(zone, src, miss_chance, ranged_attack=1)

		if(zone && TT.thrower != src && throw_damage > 0 && divine_miss())
			return
		if(zone && TT.thrower && TT.thrower != src)
			var/shield_check = check_shields(throw_damage, O, TT.thrower, zone, "[O]")
			if(shield_check == PROJECTILE_FORCE_MISS)
				zone = null
			else if(shield_check)
				return

		if(!zone)
			visible_message(SPAN_NOTICE("\The [O] misses [src] narrowly!"))
			return

		var/obj/item/organ/external/affecting = get_organ(zone)
		if (!affecting)
			visible_message(SPAN_NOTICE("\The [O] misses [src] narrowly!"))
			return

		var/hit_area = affecting.name
		var/datum/wound/created_wound

		src.visible_message(SPAN_WARNING("\The [src] has been hit in the [hit_area] by \the [O]."))
		var/list/impact = list()
		created_wound = apply_damage(throw_damage, dtype, zone, O.damage_flags(), O, O.armor_penetration, pact_source = TT.thrower, hit_result = impact)
		if(istype(O, /obj/item/syringe_cartridge) && (created_wound || impact["dealt"]))
			var/obj/item/syringe_cartridge/dart = O
			dart.inject_hit(src, TT, zone, 1 - impact["blocked"])

		if(TT.thrower)
			var/client/assailant = TT.thrower.client
			if(assailant)
				admin_attack_log(TT.thrower, src, "Threw \an [O] at their victim.", "Had \an [O] thrown at them", "threw \an [O] at")

		//thrown weapon embedded object code.
		if (created_wound && dtype == DAMAGE_BRUTE && istype(O,/obj/item))
			var/obj/item/I = O
			if (!is_robot_module(I))
				var/sharp = I.can_embed()
				var/damage = throw_damage * (1 - impact["blocked"])

				//blunt objects should really not be embedding in things unless a huge amount of force is involved
				var/embed_chance = sharp? damage/I.w_class : damage/(I.w_class*3)
				var/embed_threshold = sharp? 5*I.w_class : 15*I.w_class

				//Sharp objects will always embed if they do enough damage.
				//Thrown sharp objects have some momentum already and have a small chance to embed even if the damage is below the threshold
				if((sharp && prob(damage/(10*I.w_class)*100)) || (damage > embed_threshold && prob(embed_chance)))
					affecting.embed(I, supplied_wound = created_wound)
					I.has_embedded()

		process_momentum(AM, TT)

	else
		..()

/mob/living/carbon/human/embed(obj/O, def_zone=null, datum/wound/supplied_wound)
	if(!def_zone) ..()

	var/obj/item/organ/external/affecting = get_organ(def_zone)
	if(affecting)
		affecting.embed(O, supplied_wound = supplied_wound)

/mob/living/carbon/human/proc/bloody_hands(mob/living/source, amount = 2)
	var/obj/item/clothing/gloves/gloves = get_equipped_item(slot_gloves)
	if(istype(gloves))
		gloves.add_blood(source)
		gloves.transfer_blood = amount
		gloves.bloody_hands_mob = source
	else
		add_blood(source)
		bloody_hands = amount
		bloody_hands_mob = source
	update_inv_gloves()		//updates on-mob overlays for bloody hands and/or bloody gloves

/mob/living/carbon/human/proc/bloody_body(mob/living/source)
	if(wear_suit)
		wear_suit.add_blood(source)
		update_inv_wear_suit(0)
	if(w_uniform)
		w_uniform.add_blood(source)
		update_inv_w_uniform(0)

/mob/living/carbon/human/proc/handle_suit_punctures(damtype, damage, def_zone)

	// Tox and oxy don't matter to suits.
	if (damtype != DAMAGE_BURN && damtype != DAMAGE_BRUTE)
		return

	// The rig might soak this hit, if we're wearing one.
	if(back && istype(back,/obj/item/rig))
		var/obj/item/rig/rig = back
		rig.take_hit(damage)

	// We may also be taking a suit breach.
	if(!wear_suit) return
	if(!istype(wear_suit,/obj/item/clothing/suit/space)) return
	var/obj/item/clothing/suit/space/SS = wear_suit
	SS.create_breaches(damtype, damage)

/mob/living/carbon/human/reagent_permeability()
	var/perm = 0

	var/list/perm_by_part = list(
		"head" = THERMAL_PROTECTION_HEAD,
		"upper_torso" = THERMAL_PROTECTION_UPPER_TORSO,
		"lower_torso" = THERMAL_PROTECTION_LOWER_TORSO,
		"legs" = THERMAL_PROTECTION_LEG_LEFT + THERMAL_PROTECTION_LEG_RIGHT,
		"feet" = THERMAL_PROTECTION_FOOT_LEFT + THERMAL_PROTECTION_FOOT_RIGHT,
		"arms" = THERMAL_PROTECTION_ARM_LEFT + THERMAL_PROTECTION_ARM_RIGHT,
		"hands" = THERMAL_PROTECTION_HAND_LEFT + THERMAL_PROTECTION_HAND_RIGHT
		)

	for(var/tag in list(BP_L_HAND, BP_R_HAND))
		if(organs_by_name[tag]?.prosthesis)
			var/obj/item/organ/external/palm = organs_by_name[tag]
			var/share = tag == BP_L_HAND ? THERMAL_PROTECTION_HAND_LEFT : THERMAL_PROTECTION_HAND_RIGHT
			perm_by_part["hands"] -= share * (1 - palm.permeability_coefficient)

	for(var/obj/item/clothing/C in src.get_equipped_items())
		if(C.permeability_coefficient == 1 || !C.body_parts_covered)
			continue
		if(C.body_parts_covered & HEAD)
			perm_by_part["head"] *= C.permeability_coefficient
		if(C.body_parts_covered & UPPER_TORSO)
			perm_by_part["upper_torso"] *= C.permeability_coefficient
		if(C.body_parts_covered & LOWER_TORSO)
			perm_by_part["lower_torso"] *= C.permeability_coefficient
		if(C.body_parts_covered & LEGS)
			perm_by_part["legs"] *= C.permeability_coefficient
		if(C.body_parts_covered & FEET)
			perm_by_part["feet"] *= C.permeability_coefficient
		if(C.body_parts_covered & ARMS)
			perm_by_part["arms"] *= C.permeability_coefficient
		if(C.body_parts_covered & HANDS)
			perm_by_part["hands"] *= C.permeability_coefficient

	for(var/part in perm_by_part)
		perm += perm_by_part[part]

	return perm

/mob/living/carbon/human/lava_act(datum/gas_mixture/air, temperature, pressure)
	if (status_flags & GODMODE)
		return
	var/was_burned = FireBurn(0.4 * vsc.fire_firelevel_multiplier, temperature, pressure)
	if (was_burned)
		fire_act(air, temperature)
	return FALSE
