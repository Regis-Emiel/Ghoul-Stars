// ==============================================================================

/datum/unit_test/organ_printing
	name = "ORGAN: Printer costs and donor samples"

/datum/unit_test/organ_printing/start_test()
	var/turf/T = get_safe_turf()
	var/list/errors = list()
	var/mob/living/carbon/human/H = new(T, SPECIES_HUMAN)
	var/obj/machinery/organ_printer/robot/mapped/R = new(T)
	var/obj/machinery/organ_printer/flesh/mapped/F = new(T)
	if(R.stored_matter || F.stored_matter || R.max_stored_matter < 100 || F.max_stored_matter < 100)
		errors += "initial stores [R.stored_matter]/[R.max_stored_matter], [F.stored_matter]/[F.max_stored_matter]"
	var/obj/item/stack/material/steel/S = new(T, 10)
	R.use_tool(S, H)
	if(R.stored_matter != 100 || !R.can_print(BP_HEART) || R.products[BP_HEART][2] != 100 || R.print_time(BP_HEART) < 6 MINUTES || R.print_time(BP_L_HAND) < 3 MINUTES)
		errors += "prosthetic costs or delays with [R.stored_matter] matter"
	var/obj/item/reagent_containers/syringe/B = new(T)
	H.take_blood(B, 5)
	F.use_tool(B, H)
	if(F.valid_sample() || B.reagents.total_volume != 5)
		errors += "accepted or consumed a short sample"
	B.reagents.clear_reagents()
	H.take_blood(B, 10)
	F.use_tool(B, H)
	if(!F.valid_sample() || B.reagents.total_volume || !length(F.products))
		errors += "donor sample left [B.reagents.total_volume] units, [length(F.products)] recipes"
	else
		var/choice = F.products[1]
		F.stored_matter = 99
		if(F.can_print(choice) || F.print_time(choice) < 12 MINUTES)
			errors += "cheap or fast [choice]"
		F.stored_matter = 100
		if(!F.can_print(choice))
			errors += "[choice] needs [F.products[choice][2]] matter"
		var/obj/item/organ/O = F.print_organ(choice)
		F.finish_print()
		if(!O?.bioprinted || F.valid_sample() || length(F.products))
			errors += "[choice] output or donor reset"
		qdel(O)
	qdel(B)
	qdel(H)
	qdel(R)
	qdel(F)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Costs and samples checked.")
	return TRUE

/datum/unit_test/mechanicus_interface
	name = "ORGAN: Central Interfacing Dice"

/datum/unit_test/mechanicus_interface/start_test()
	var/list/errors = list()
	if(dice_security_level(list(access_medical, access_roguetrader)) != DICE_MAXIMUM)
		errors += "combined access"
	if(dice_security_level(list(list(access_roguetrader, access_medical))) != DICE_ROUTINE)
		errors += "alternative access"
	if(dice_security_level(list(access_restricted, list(access_roguetrader, access_medical))) != DICE_RESTRICTED)
		errors += "mixed access"
	if(dice_security_level(list("unregistered")) != DICE_MAXIMUM || dice_security_level(list()) != DICE_ROUTINE)
		errors += "unknown or public access"
	if(dice_security_level(list(list(access_inquisition))) != DICE_INQUISITION || dice_security_level(list(access_inquisition, access_bridge)) != DICE_INQUISITION)
		errors += "Inquisitorial requirements"
	if(dice_security_level(list(list(access_inquisition, access_bridge))) != DICE_COMMAND)
		errors += "alternative bridge access"
	var/list/durations = list(4 SECONDS, 6 SECONDS, 8 SECONDS, 12 SECONDS, 16 SECONDS, 24 SECONDS)
	var/list/minimum = list(SKILL_UNSKILLED, SKILL_BASIC, SKILL_TRAINED, SKILL_EXPERIENCED, SKILL_MASTER, SKILL_MASTER)
	if(dice_feedback_burn(null, FALSE) || dice_feedback_burn(null, TRUE) != 15)
		errors += "opposed CID feedback"
	for(var/level = DICE_ROUTINE to DICE_INQUISITION)
		if(dice_feedback_burn(level, FALSE) >= dice_feedback_burn(level, FALSE, TRUE) || dice_feedback_burn(level, TRUE) >= dice_feedback_burn(level, TRUE, TRUE))
			errors += "CID feedback reaches slate damage at level [level]"
		for(var/handheld in list(FALSE, TRUE))
			var/burn = dice_feedback_burn(level, FALSE, handheld)
			var/severe = dice_feedback_burn(level, TRUE, handheld)
			if(isnull(burn) || severe <= burn || ((handheld || level >= DICE_COMMAND) && !burn))
				errors += "feedback at level [level], handheld [handheld]"
			if(level > DICE_ROUTINE && (severe <= dice_feedback_burn(level - 1, TRUE, handheld) || (burn && burn <= dice_feedback_burn(level - 1, FALSE, handheld))))
				errors += "feedback scaling at level [level], handheld [handheld]"
		if(dice_hack_time(level) != durations[level])
			errors += "override time at level [level]"
		for(var/handheld in list(FALSE, TRUE))
			var/previous = 0
			for(var/rank = SKILL_UNSKILLED to SKILL_MAX)
				var/required = max(minimum[level], handheld ? SKILL_EXPERIENCED : SKILL_UNSKILLED)
				var/target = dice_hack_target(level, rank, handheld)
				var/chance = skill_roll_chance(target)
				if(rank < required && dice_hack_target(level, rank, handheld, ATTRIBUTE_MAX) <= 20)
					errors += "temporary points unlocked tier [level] at [rank]"
				if(chance < previous || (rank < required ? chance != 0 : !chance))
					errors += "tier [level], rank [rank], slate [handheld], chance [chance]"
				if(handheld && chance && chance >= skill_roll_chance(dice_hack_target(level, rank)))
					errors += "slate too strong at tier [level], rank [rank]"
				previous = chance
	if(skill_roll_chance(dice_hack_target(DICE_MAXIMUM, SKILL_MASTER)) != 45 || skill_roll_chance(dice_hack_target(DICE_INQUISITION, SKILL_MASTER)) != 21)
		errors += "Master override chances"
	var/datum/computer_file/program/access_decrypter/program = new
	if(program.can_copy_access(access_roguetrader, SKILL_MASTER) || program.can_copy_access(access_inquisition, SKILL_MASTER) || program.can_copy_access(access_heads_vault, SKILL_EXPERIENCED) || !program.can_copy_access(access_medical, SKILL_BASIC))
		errors += "card access restrictions"
	qdel(program)
	if(dice_contest_margin(SKILL_MASTER, SKILL_MASTER, 18, 10, 10) != 0 || dice_contest_margin(SKILL_MASTER, SKILL_EXPERIENCED, 10, 18, 11) <= 0)
		errors += "opposed rolls"
	for(var/race in list(SPECIES_HUMAN, SPECIES_TECHPRIEST, SPECIES_DATASMITH, SPECIES_MAGOS_EXPLORATOR, SPECIES_MAGOS_BIOLOGIS))
		var/mob/living/carbon/human/H = new(null, race)
		if(race == SPECIES_HUMAN)
			if(H.get_dice())
				errors += "unaugmented human"
			var/obj/item/modular_computer/pda/S = new(H)
			H.put_in_hands(S)
			H.skillset.skill_list[SKILL_COMPUTER] = SKILL_TRAINED
			if(H.held_hack_slate())
				errors += "slate skill requirement"
			H.skillset.skill_list[SKILL_COMPUTER] = SKILL_EXPERIENCED
			if(H.held_hack_slate() != S)
				errors += "working slate"
			S.network_card.enabled = FALSE
			if(H.held_hack_slate())
				errors += "offline network card"
			S.network_card.enabled = TRUE
			S.network_card.malfunction_probability = 100
			S.network_card.set_damage_malfunction()
			if(!S.usable_hack_slate(H) || S.usable_hack_slate(H, TRUE) || !S.usable_hack_slate(H))
				errors += "slate malfunction timing"
			S.network_card.set_damage_failure()
			if(S.usable_hack_slate(H))
				errors += "failed network card"
			H.dice_link = new(H, null, null, S)
			H.drop_from_inventory(S)
			if(H.dice_link || H.held_hack_slate())
				errors += "dropped slate"
			qdel(S)
			H.install_priest_augments(/obj/item/organ/internal/augment/armor/skin/heretek, /obj/item/organ/internal/augment/spine/heretek)
			if(!H.get_iron_flesh() || !H.get_vitae_spine())
				errors += "Heretek grafts"
		var/obj/item/organ/internal/augment/active/dice/D = H.get_dice()
		var/obj/item/organ/internal/augment/active/las_emitter/E = locate() in H.internal_organs
		var/obj/item/organ/internal/augment/mechadendrites/M = locate() in H.internal_organs
		if(!D || D.offline() || !D.action || H.dice_link || istype(H.GetClickHandler(), /datum/click_handler/dice))
			errors += "[race] startup"
		else
			H.install_dice()
			if(H.get_dice() != D || (E && (!(E in D.panel_items()) || E.action?.owner)) || (M && !(M in D.panel_items())))
				errors += "[race] module registration"
			if(istype(H.species, /datum/species/human/techpriest/senior) && !E)
				errors += "[race] missing emitter"
			var/obj/item/organ/internal/augment/active/polytool/engineer/P
			var/obj/item/tool
			if(race == SPECIES_TECHPRIEST)
				P = new(H)
				P.parent_organ = BP_L_HAND
				P.organ_tag = BP_L_HAND + "_aug"
				tool = P.items[1]
				if(!P.replaced(H, H.get_organ(BP_L_HAND), TRUE) || !P.deploy_tool(tool, slot_l_hand))
					errors += "engineering tool deployment"
			D.disrupt()
			if(P && (P.deployed_tool || tool.loc != P || !(tool in P.items) || H.IsHolding(tool)))
				errors += "engineering tool retraction"
			if(!D.offline() || M?.assisting)
				errors += "[race] shutdown"
			D.disabled_until = 0
			D.sync_modules()
			if(D.offline() || (M && !M.assisting))
				errors += "[race] recovery"
			D.status |= ORGAN_CUT_AWAY
			D.sync_modules()
			if(!D.modules_offline || M?.assisting)
				errors += "[race] damaged interface"
			D.status &= ~ORGAN_CUT_AWAY
			D.sync_modules()
			if(D.modules_offline || (M && !M.assisting))
				errors += "[race] repaired interface"
			if(E)
				D.removed(H, FALSE)
				if(H.get_dice() || D.action || E.action?.owner != H)
					errors += "[race] standalone emitter"
				qdel(D)
		qdel(H)
	if(length(errors))
		fail("Unexpected interface behaviour for [english_list(errors)].")
	else
		pass("Augments shut down.")
	return TRUE

/datum/unit_test/augmetic_limbs
	name = "Augmetic limb grades and coordination"

/datum/unit_test/augmetic_limbs/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/initial_dex = H.get_attribute(SKILL_DEXTERITY)
	var/initial_strength = H.get_attribute(SKILL_STRENGTH)
	var/base_delay = H.movement_delay()
	var/melee = H.attack_skill(SKILL_COMBAT)
	var/aim = H.gun_attack_skill()
	var/obj/item/organ/external/arm = H.get_organ(BP_L_ARM)
	arm.robotize("Sinesias Industrial")
	var/obj/item/organ/external/hand = H.get_organ(BP_L_HAND)
	if(arm.prosthesis?.type != /singleton/prosthesis || hand.prosthesis?.type != /singleton/prosthesis || H.has_mechanicus_limb(BP_L_HAND) || H.internal_organs_by_name[BP_L_ARM + "_aug"])
		errors += "civilian arm or hand"
	if(H.get_attribute(SKILL_DEXTERITY) != initial_dex - 0.5 || H.attack_skill(SKILL_COMBAT) >= melee || H.gun_attack_skill() >= aim)
		errors += "single arm [H.get_attribute(SKILL_DEXTERITY)] from [initial_dex]"
	if(H.movement_delay() <= base_delay)
		errors += "step delay [base_delay] to [H.movement_delay()]"
	arm.removed(H)
	if(H.get_attribute(SKILL_DEXTERITY) != initial_dex)
		errors += "removed penalty"
	arm.replaced(H)
	if(H.get_attribute(SKILL_DEXTERITY) != initial_dex - 0.5)
		errors += "reattached penalty"
	H.set_attribute_modifier("limb_test", list(SKILL_COMBAT = 4, SKILL_GUNS = 4))
	var/weapon_gain = H.gun_attack_skill() - aim
	H.set_attribute_modifier("limb_test", list(SKILL_DEXTERITY = 4))
	if(weapon_gain <= H.gun_attack_skill() - aim || H.attack_skill(SKILL_COMBAT) <= melee)
		errors += "accuracy weighting"
	H.remove_attribute_modifier("limb_test")
	for(var/tag in list(BP_R_HAND, BP_L_LEG, BP_R_FOOT))
		var/obj/item/organ/external/segment = H.get_organ(tag)
		segment.robotize()
	if(H.get_attribute(SKILL_DEXTERITY) != initial_dex - 2)
		errors += "four limb penalty"
	arm.fit_prosthesis(/singleton/prosthesis/mechanicus)
	hand.fit_prosthesis(/singleton/prosthesis/forge)
	if(H.get_attribute(SKILL_DEXTERITY) != initial_dex - 2.5 || H.get_attribute(SKILL_STRENGTH) != initial_strength + 2)
		errors += "mixed arm and hand"
	var/list/ratings = list(
		/singleton/prosthesis/forge = list(14, 17, 1, 2, 6),
		/singleton/prosthesis/medicae = list(10, 12, 0, 0, 0),
		/singleton/prosthesis/assassin = list(17, 15, 0, 1, 0),
		/singleton/prosthesis/bastion = list(24, 22, 0.5, 2, 8)
	)
	qdel(H)
	var/datum/trader/ship/augment_broker/broker = new
	var/datum/trader/ship/vox/salvager = new
	var/singleton/surgery_step/limb/mechanize/step = GET_SINGLETON(/singleton/surgery_step/limb/mechanize)
	var/datum/research/R = new
	for(var/datum/tech/T in R.known_tech)
		T.level = RESEARCH_MAX_LEVEL
	R.RefreshResearch()
	var/checked = 0
	for(var/datum/design/item/mechfab/augmetic/D in R.known_designs)
		if(!D.build_path)
			continue
		checked++
		if(D.build_path in salvager.possible_trading_items)
			errors += "[D.id] in salvage stock"
		var/obj/item/robot_parts/augmetic/kit = D.Fabricate(site, null)
		if(!istype(kit) || !(D.build_path in broker.possible_trading_items) || !merchant_retail_price(D.build_path))
			errors += "[D.id] fabrication or stock"
			continue
		H = new(site, SPECIES_HUMAN)
		var/tag = kit.bp_tag
		var/distal = kit.part[2]
		var/grade = kit.pattern
		var/module = kit.module_type
		if(kit.fits_patient(H, H, tag))
			errors += "[D.id] occupied"
		var/obj/item/organ/external/old = H.get_organ(tag)
		old.removed(H)
		qdel(old)
		if(!kit.fits_patient(H, H, tag) || kit.fits_patient(H, H, distal))
			errors += "[D.id] fit"
		step.end_step(H, H, tag, kit)
		var/obj/item/organ/external/E = H.get_organ(tag)
		var/obj/item/organ/external/F = H.get_organ(distal)
		if(!istype(E?.prosthesis, grade) || !istype(F?.prosthesis, grade))
			errors += "[D.id] missing limb"
			qdel(H)
			continue
		var/datum/extension/armor/layer = get_extension(E, /datum/extension/armor)
		if(!layer || !(layer in H.get_armors_by_zone(E, DAMAGE_BRUTE, DAMAGE_FLAG_BULLET)) || E.get_brute_mod(0) >= 1 || E.get_burn_mod(0) >= 1)
			errors += "[D.id] armour"
		var/list/expected = ratings[grade]
		var/is_arm = tag == BP_L_ARM || tag == BP_R_ARM
		if(layer?.get_value("bullet") != expected[1] || layer?.get_value("laser") != expected[2])
			errors += "[D.id] plating"
		if(H.get_attribute(SKILL_DEXTERITY) != initial_dex - expected[3] || H.get_attribute(SKILL_STRENGTH) != initial_strength + (is_arm ? expected[4] : 0))
			errors += "[D.id] attributes"
		if(abs(H.load_multiplier - (is_arm ? 1 : 1 - expected[5] / 100)) > 0.001)
			errors += "[D.id] load [H.load_multiplier]"
		if(module && !(locate(module) in H.internal_organs))
			errors += "[D.id] missing module"
		if(grade == /singleton/prosthesis/assassin)
			var/obj/item/organ/internal/augment/active/item/weapon/blade/B = H.internal_organs_by_name["[tag]_aug"]
			if(!B?.deploy() || !H.IsHolding(B.item) || !B.retract())
				errors += "[D.id] blade"
			if(can_fit_augment(H, H, module))
				errors += "[D.id] allowed duplicate blade"
		E.removed(H)
		if(H.get_attribute(SKILL_DEXTERITY) != initial_dex || H.get_attribute(SKILL_STRENGTH) != initial_strength || H.load_multiplier != 1)
			errors += "[D.id] retained modifiers"
		qdel(E)
		qdel(H)
	if(checked != 12)
		errors += "[checked] patterns"
	qdel(R)
	qdel(broker)
	qdel(salvager)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Limb fittings verified.")
	return TRUE

/datum/unit_test/priest_prostheses
	name = "Mechanicus prostheses and Iron Flesh"

/datum/unit_test/priest_prostheses/start_test()
	var/list/errors = list()
	for(var/race in list(SPECIES_TECHPRIEST, SPECIES_DATASMITH, SPECIES_MAGOS_EXPLORATOR, SPECIES_MAGOS_BIOLOGIS))
		var/mob/living/carbon/human/H = new(get_safe_turf(), race)
		H.species.handle_limbs_setup(H)
		var/magos = (race == SPECIES_MAGOS_EXPLORATOR || race == SPECIES_MAGOS_BIOLOGIS)
		for(var/tag in list(BP_L_ARM, BP_R_ARM, BP_L_LEG, BP_R_LEG))
			var/obj/item/organ/external/limb = H.get_organ(tag)
			if(!limb || !!BP_IS_ROBOTIC(limb) != magos)
				errors += "[race] [tag] prosthetic mismatch"
		for(var/tag in list(BP_L_HAND, BP_R_HAND, BP_L_FOOT, BP_R_FOOT))
			var/obj/item/organ/external/limb = H.get_organ(tag)
			var/datum/extension/armor/layer = get_extension(limb, /datum/extension/armor)
			if(!H.has_mechanicus_limb(tag) || !layer || !(layer in H.get_armors_by_zone(limb, DAMAGE_BRUTE, DAMAGE_FLAG_BULLET)))
				errors += "[race] missing [tag] plating"
			if(layer?.get_value("bullet") != 21 || layer?.get_value("laser") != 21)
				errors += "[race] [tag] ratings"
		var/list/limb_stats = H.physiology_modifiers?["prostheses"]?["attributes"]
		if(limb_stats?[SKILL_DEXTERITY] || (limb_stats?[SKILL_STRENGTH] || 0) != (magos ? 4 : 0))
			errors += "[race] limb modifiers [json_encode(limb_stats)]"
		if(!H.Check_Shoegrip() || H.get_siemens_coefficient_organ(H.get_organ(BP_L_HAND)))
			errors += "[race] bare traction or insulation"
		var/obj/item/clothing/gloves/thick/G = new(H)
		var/obj/item/clothing/shoes/techpriest/B = new(H)
		var/obj/item/clothing/mask/gas/techpriest/V = new(H)
		H.equip_to_slot_if_possible(G, slot_gloves)
		H.equip_to_slot_if_possible(B, slot_shoes)
		H.equip_to_slot_if_possible(V, slot_wear_mask)
		if(H.gloves != G || H.shoes != B || H.wear_mask != V || !B.canremove || !V.canremove)
			errors += "[race] gloves, boots or respirator"
		H.drop_from_inventory(V)
		H.drop_from_inventory(B)
		if(H.shoes || H.wear_mask || !H.Check_Shoegrip() || !H.get_iron_flesh())
			errors += "[race] removed equipment"
		qdel(V)
		qdel(B)
		qdel(H)
	var/datum/trader/ship/augment_broker/broker = new
	var/obj/item/organ/internal/augment/armor/skin/artificer/A = new
	if((A.type in broker.possible_trading_items) || A.graft_damage() <= 35 || A.install_time <= 90 SECONDS)
		errors += "artificer availability or trauma"
	for(var/sheet in list(A.plating_icon, 'icons/map_project/port/iron_flesh_reinforced.dmi'))
		for(var/tag in BP_ALL_LIMBS)
			if(!(tag in icon_states(sheet)))
				errors += "[sheet] missing [tag]"
	qdel(A)
	qdel(broker)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Prostheses checked.")
	return TRUE

/datum/unit_test/mechanicus_optics
	name = "Mechanicus optics and Skitarii implants"

/datum/unit_test/mechanicus_optics/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	for(var/race in list(SPECIES_TECHPRIEST, SPECIES_DATASMITH, SPECIES_MAGOS_EXPLORATOR, SPECIES_MAGOS_BIOLOGIS))
		var/mob/living/carbon/human/priest = new(site, race)
		var/obj/item/organ/internal/eyes/robot/mechanicus/eyes = priest.active_optics()
		var/magos = (race == SPECIES_MAGOS_EXPLORATOR || race == SPECIES_MAGOS_BIOLOGIS)
		if(!eyes || !priest.get_dice() || (race != SPECIES_TECHPRIEST && !istype(priest.internal_organs_by_name["head_aug"], /obj/item/organ/internal/augment/active/las_emitter)))
			errors += "[race] missing optics, CID or emitter"
			qdel(priest)
			continue
		var/break_point = eyes.min_broken_damage
		eyes.robotize()
		if(eyes.min_broken_damage != break_point)
			errors += "[race] repeated mechanical preference"
		priest.handle_actions()
		if(eyes.action?.owner != priest)
			errors += "[race] missing toggle"
		eyes.mechassist()
		priest.update_equipment_vision()
		if(!BP_IS_ROBOTIC(eyes) || priest.equipment_vision_flags != (magos ? SEE_TURFS|SEE_MOBS : SEE_TURFS) || priest.equipment_night_sight != (magos ? 13 : 2))
			errors += "[race] sight [priest.equipment_vision_flags], night [priest.equipment_night_sight]"
		if(!hasHUD(priest, HUD_SCIENCE) || !hasHUD(priest, HUD_MEDICAL) || hasHUD(priest, HUD_SECURITY))
			errors += "[race] HUD modes"
		var/obj/item/clothing/glasses/night/G = new(priest)
		priest.equip_to_slot_if_possible(G, slot_glasses)
		priest.update_equipment_vision()
		if(priest.glasses != G || priest.equipment_night_sight != (magos ? 13 : 2))
			errors += "[race] stacked eyewear"
		eyes.attack_self(priest)
		priest.update_equipment_vision()
		if(priest.active_optics() || hasHUD(priest, HUD_MEDICAL) || hasHUD(priest, HUD_SCIENCE) || priest.equipment_vision_flags || priest.equipment_night_sight != 2)
			errors += "[race] optics offline"
		eyes.attack_self(priest)
		eyes.damage = eyes.min_broken_damage
		if(priest.active_optics())
			errors += "[race] broken optics"
		eyes.damage = 0
		eyes.removed(priest)
		if(priest.active_optics() || hasHUD(priest, HUD_SCIENCE) || !priest.get_dice())
			errors += "[race] detached optics"
		qdel(eyes)
		qdel(priest)

	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/datum/job/submap/imperial/enginseer/colonial = new
	var/mob/living/carbon/human/colonist = new(site, SPECIES_HUMAN)
	colonial.equip(colonist)
	if(!colonist.active_optics() || colonist.glasses || !colonist.has_mechanicus_grip() || colonist.get_dice())
		errors += "colonial equipment"
	qdel(colonist)
	qdel(colonial)
	var/obj/item/organ/internal/eyes/old_eyes = H.internal_organs_by_name[BP_EYES]
	var/obj/item/organ/internal/eyes/robot/mechanicus/skitarii/S = new(site)
	var/obj/item/organ/external/head = H.get_organ(BP_HEAD)
	if(H.active_optics() || S.can_attach_to(H, head))
		errors += "occupied eye socket"
	old_eyes.removed(H)
	qdel(old_eyes)
	S.replaced(H, head)
	H.update_equipment_vision()
	if(H.active_optics() != S || H.equipment_night_sight != 13 || H.eyecheck() != FLASH_PROTECTION_MAJOR || H.equipment_vision_flags || hasHUD(H, HUD_MEDICAL) || hasHUD(H, HUD_SCIENCE))
		errors += "Skitarii vision [H.equipment_night_sight], flash [H.eyecheck()]"
	var/obj/item/organ/internal/augment/armor/skin/skitarii/skin = new(site)
	if(!skin.replaced(H, H.get_organ(BP_CHEST), TRUE) || H.get_iron_flesh() != skin || H.w_uniform)
		errors += "Skitarii plating"
	skin.removed(H)
	qdel(skin)
	var/obj/item/clothing/suit/test_suit = new(H)
	test_suit.body_parts_covered = FULL_BODY & ~FEET
	test_suit.min_pressure_protection = 0
	H.equip_to_slot_if_possible(test_suit, slot_wear_suit)
	var/singleton/surgery_step/limb/mechanize/step = GET_SINGLETON(/singleton/surgery_step/limb/mechanize)
	for(var/path in list(/obj/item/robot_parts/augmetic/skitarii_foot/left, /obj/item/robot_parts/augmetic/skitarii_foot/right))
		var/obj/item/robot_parts/augmetic/kit = new path(site)
		var/tag = kit.bp_tag
		if(kit.fits_patient(H, H, tag))
			errors += "occupied [tag]"
		var/obj/item/organ/external/foot = H.get_organ(tag)
		foot.removed(H)
		qdel(foot)
		if(!kit.fits_patient(H, H, tag) || kit.fits_patient(H, H, tag == BP_L_FOOT ? BP_R_FOOT : BP_L_FOOT))
			errors += "fit [tag]"
		step.end_step(H, H, tag, kit)
		foot = H.get_organ(tag)
		if(!istype(foot?.prosthesis, /singleton/prosthesis/mechanicus/skitarii))
			errors += "prosthesis [tag]"
	if((H.get_heat_protection_flags(1500) & FEET) != FEET || (H.get_cold_protection_flags(5) & FEET) != FEET || (H.get_heat_protection_flags(1700) & FEET))
		errors += "Skitarii foot temperature limits"
	if(!H.Check_Shoegrip() || H.shoes)
		errors += "Skitarii traction"
	if(H.get_pressure_weakness(0))
		errors += "unsealed feet"
	var/obj/item/organ/external/left = H.get_organ(BP_L_FOOT)
	left.removed(H)
	if((H.get_heat_protection_flags(1500) & FEET) != FOOT_RIGHT || H.Check_Shoegrip() || !H.get_pressure_weakness(0))
		errors += "detached foot still protects"
	qdel(left)
	qdel(H)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Checked.")
	return TRUE

/datum/unit_test/magos_equipment
	name = "EQUIPMENT - Magos implants"

/datum/unit_test/magos_equipment/start_test()
	var/list/errors = list()
	var/datum/trader/ship/augment_broker/broker = new
	for(var/race in list(SPECIES_MAGOS_EXPLORATOR, SPECIES_MAGOS_BIOLOGIS))
		var/mob/living/carbon/human/H = new(get_safe_turf(), race)
		var/explorator = race == SPECIES_MAGOS_EXPLORATOR
		var/obj/item/organ/internal/augment/active/dice/D = H.get_dice()
		var/obj/item/organ/internal/augment/active/polytool/P = H.internal_organs_by_name[BP_L_HAND + "_aug"]
		var/obj/item/organ/internal/augment/active/item/L = H.internal_organs_by_name[BP_L_ARM + "_aug"]
		var/obj/item/organ/internal/augment/active/item/R = H.internal_organs_by_name[BP_R_ARM + "_aug"]
		if(!D || !P || !L || !R)
			errors += "[race] missing modules [D], [P], [L], [R]"
			qdel(H)
			continue
		var/obj/item/organ/external/hand = H.get_organ(BP_R_HAND)
		hand.status &= ~ORGAN_ROBOTIC
		H.species.handle_limbs_setup(H)
		for(var/tag in list(BP_L_HAND, BP_R_HAND, BP_L_ARM, BP_R_ARM))
			var/obj/item/organ/external/limb = H.get_organ(tag)
			if(!BP_IS_ROBOTIC(limb))
				errors += "[race] organic [tag]"
		for(var/obj/item/module in list(P, L, R))
			if(!(module in D.panel_items()) || !(module.type in broker.possible_trading_items) || !merchant_retail_price(module.type))
				errors += "[race] missing CID or broker entry [module.type]"
		if(explorator)
			if(!istype(L.item, /obj/item/melee/energy/powersword/mounted) || !istype(R.item, /obj/item/device/scanner/gas) || length(P.items) != 6 || (locate(/obj/item/device/multitool/hacktool) in P.items))
				errors += "Explorator tools [P.items.len], [L.item], [R.item]"
		else
			if(!istype(L.item, /obj/item/reagent_containers/hypospray/vial) || L.item.reagents.total_volume || !istype(R.item, /obj/item/device/scanner/health) || length(P.items) != 7)
				errors += "Biologis tools [P.items.len], [L.item], [R.item]"
			var/obj/item/organ/internal/augment/active/polytool/engineer/standard/kit = H.internal_organs_by_name[BP_R_HAND + "_aug"]
			if(!istype(kit) || !(kit in D.panel_items()) || length(kit.items) != 6 || (locate(/obj/item/device/multitool/hacktool) in kit.items))
				errors += "Biologis right-hand maintenance kit [kit]"
			else
				var/obj/item/driver = kit.items[1]
				if(!kit.deploy_tool(driver, slot_r_hand) || !P.deploy_tool(P.items[1], slot_l_hand) || R.deploy())
					errors += "Biologis dual tool deployment"
				kit.activate()
				if(H.r_hand || driver.loc != kit || !H.l_hand || H.l_hand != P.deployed_tool)
					errors += "Biologis independent retraction"
				P.disengage()
		var/obj/item/tool = P.items[1]
		var/obj/item/other = new tool.type(get_safe_turf())
		H.put_in_l_hand(other)
		P.activate()
		if(H.l_hand != other || (other in P.items))
			errors += "[race] accepted a loose [other]"
		H.drop_from_inventory(other)
		qdel(other)
		if(!P.deploy_tool(tool, slot_l_hand) || !R.deploy() || L.deploy())
			errors += "[race] hand allocation"
		D.disrupt()
		if(P.deployed_tool || tool.loc != P || R.item?.loc != R || H.l_hand || H.r_hand)
			errors += "[race] shutdown"
		D.disabled_until = 0
		D.sync_modules()
		if(!L.deploy() || H.l_hand != L.item)
			errors += "[race] failed to deploy [L]"
		D.disrupt()
		if(L.item?.loc != L || H.l_hand)
			errors += "[race] failed to retract [L]"
		qdel(H)
	qdel(broker)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Tools matched.")
	return TRUE

/datum/unit_test/ballistic_head_damage
	name = "ORGAN: Ballistic head hits increase wound damage with normal pain"

/datum/unit_test/ballistic_head_damage/start_test()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	var/obj/item/organ/external/head = H.get_organ(BP_HEAD)
	var/obj/item/organ/external/chest = H.get_organ(BP_CHEST)
	var/obj/item/projectile/bullet/rifle/round_hit = new(null)
	// Equal wound inputs must still use the same pain calculation.
	head.take_external_damage(4, 0, DAMAGE_FLAG_BULLET, round_hit, 1)
	chest.take_external_damage(4, 0, DAMAGE_FLAG_BULLET, round_hit, 1)
	var/valid = head.brute_dam == chest.brute_dam && head.pain == chest.pain
	var/before = head.brute_dam
	H.apply_damage(4, DAMAGE_BRUTE, BP_HEAD, DAMAGE_FLAG_BULLET, round_hit, 200, damage_scale = 1)
	valid = valid && abs(head.brute_dam - before - chest.brute_dam * 1.25) < 0.11
	qdel(round_hit)
	qdel(H)
	if(valid)
		pass("Headshots increased damage with normal pain per wound.")
	else
		fail("Unexpected headshot damage or pain per wound.")
	return TRUE


/datum/unit_test/armor_layers
	name = "ORGAN: Carrier, fittings and dispersed protection"

/datum/unit_test/armor_layers/start_test()
	var/list/errors = list()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	var/obj/item/clothing/suit/armor/grim/cult/bloodpact/masterwork/commando/carapace = new(H)
	H.equip_to_slot_or_del(carapace, slot_wear_suit)
	carapace.quality = QUALITY_POOR
	if(!H.acid_protected())
		errors += "Poor carapace lost acid protection"
	var/wear_threshold = carapace.armor_durability() * 65 / 100
	carapace.armor_wear = wear_threshold - 1
	if(!H.acid_protected())
		errors += "carapace lost acid protection before [wear_threshold] wear"
	carapace.armor_wear = wear_threshold
	if(H.acid_protected())
		errors += "carapace retained acid protection at [wear_threshold] wear, effectiveness [carapace.armor_effectiveness()]"
	carapace.armor_wear = 0
	carapace.quality = QUALITY_RELIC
	var/datum/extension/armor/shell = get_extension(carapace, /datum/extension/armor)
	shell.set_value("bullet", ARMOR_BALLISTIC_CARAPACE - 1)
	if(H.acid_protected())
		errors += "Relic workmanship granted acid protection below carapace"
	qdel(carapace)

	var/obj/item/clothing/under/cadian_uniform/uniform = new(H)
	var/obj/item/clothing/accessory/armor_plate/bodyglove2/glove = new(uniform)
	var/obj/item/clothing/accessory/storage/webbing/webbing = new(uniform)
	var/obj/item/clothing/suit/armor/grim/carrier = new(H)
	for(var/path in typesof(/obj/item/clothing/accessory/armor_plate/bodyglove))
		var/obj/item/clothing/accessory/armor_plate/bodyglove/liner = new path(uniform)
		if(!uniform.can_attach_accessory(liner) || carrier.can_attach_accessory(liner) || liner.mob_can_equip(H, slot_wear_suit, TRUE))
			errors += "invalid attachment slots for [path]"
		uniform.attach_accessory(null, liner)
		if(uniform.can_attach_accessory(webbing) || uniform.can_attach_accessory(glove))
			errors += "[path] allowed a second utility attachment"
		var/image/worn = liner.get_mob_overlay(H, slot_w_uniform_str)
		if(!worn || !(worn.icon_state in icon_states(worn.icon)))
			errors += "missing uniform overlay for [path]"
		uniform.remove_accessory(null, liner)
		qdel(liner)
	qdel(carrier)
	uniform.attach_accessory(null, webbing)
	if(uniform.can_attach_accessory(glove))
		errors += "bodyglove allowed over webbing"
	uniform.remove_accessory(null, webbing)
	qdel(webbing)
	uniform.attach_accessory(null, glove)
	H.equip_to_slot_or_del(uniform, slot_w_uniform)
	var/standalone = H.get_blocked_ratio(BP_CHEST, DAMAGE_BRUTE, DAMAGE_FLAG_BULLET, 25, 38)
	if(abs(standalone - 3/38) > 0.001)
		errors += "unsupported bodyglove [standalone]"

	var/obj/item/clothing/suit/armor/grim/cadian/suit = new(H)
	suit.quality = QUALITY_AVERAGE
	H.equip_to_slot_or_del(suit, slot_wear_suit)
	var/obj/item/clothing/accessory/armor_plate/plate = locate() in suit.accessories
	if(!H.acid_protected())
		errors += "fitted flak lost acid protection"
	for(var/grade = QUALITY_POOR to QUALITY_RELIC)
		suit.quality = grade
		var/blocked = H.get_blocked_ratio(BP_CHEST, DAMAGE_BRUTE, DAMAGE_FLAG_BULLET, 25, 38)
		if(abs(blocked * 38 - (15 + 0.1 * (grade - QUALITY_AVERAGE))) > 0.001)
			errors += "grade [grade] blocked [blocked * 38] through fitted carrier"
	suit.quality = QUALITY_AVERAGE
	var/chest = H.get_blocked_ratio(BP_CHEST, DAMAGE_BRUTE, DAMAGE_FLAG_BULLET, 25, 38)
	var/arm = H.get_blocked_ratio(BP_L_ARM, DAMAGE_BRUTE, DAMAGE_FLAG_BULLET, 25, 38)
	if(abs(chest - 15/38) > 0.001 || abs(arm - 13/38) > 0.001)
		errors += "torso [chest] or arm [arm]"
	var/dispersed = H.get_blocked_ratio(null, DAMAGE_BRUTE, DAMAGE_FLAG_BULLET | DAMAGE_FLAG_DISPERSED, 25, 22)
	if(abs(dispersed - (80 * 15 + 100 * 13) / (220 * 32)) > 0.001)
		errors += "dispersed share [dispersed]"
	if(suit.armor_wear || glove.armor_wear || plate?.armor_wear || uniform.armor_durability())
		errors += "preview wear or unarmoured uniform"

	var/list/impact = list()
	H.apply_damage(38, DAMAGE_BRUTE, BP_CHEST, DAMAGE_FLAG_BULLET, armor_pen = 25, damage_scale = 1, hit_result = impact)
	if(!impact["dealt"] || abs(impact["blocked"] - chest) > 0.001)
		errors += "resolved hit"
	if(!plate || abs(suit.armor_wear - 25.25) > 0.01 || suit.armor_wear != plate.armor_wear || suit.armor_wear != glove.armor_wear)
		errors += "wear [suit.armor_wear], [plate?.armor_wear], [glove.armor_wear]"
	impact = list()
	H.apply_damage(22, DAMAGE_BRUTE, null, DAMAGE_FLAG_BULLET | DAMAGE_FLAG_DISPERSED, armor_pen = 25, damage_scale = 1, hit_result = impact)
	if(abs(impact["blocked"] - dispersed) > 0.001 || !impact["dealt"])
		errors += "dispersed hit"
	var/obj/item/clothing/accessory/arm_guards/flak/guard = new(suit)
	suit.attach_accessory(null, guard)
	var/plate_wear = plate?.armor_wear
	if(abs(H.get_blocked_ratio(BP_L_ARM, DAMAGE_BRUTE, DAMAGE_FLAG_BULLET, 25, 38) - 14/38) > 0.001)
		errors += "arm guard rating"
	H.apply_damage(8, DAMAGE_BRUTE, BP_L_ARM, DAMAGE_FLAG_BULLET, armor_pen = 25, damage_scale = 1)
	if(!guard.armor_wear || plate?.armor_wear != plate_wear)
		errors += "arm guard wear"
	suit.armor_wear = suit.armor_durability() * 65 / 100
	if(abs(H.get_blocked_ratio(BP_CHEST, DAMAGE_BRUTE, DAMAGE_FLAG_BULLET, 25, 38) - 9.6/38) > 0.001)
		errors += "damaged carrier with intact fittings"
	if(plate)
		plate.armor_wear = plate.armor_durability() * 65 / 100
		if(abs(H.get_blocked_ratio(BP_CHEST, DAMAGE_BRUTE, DAMAGE_FLAG_BULLET, 25, 38) - 9.2/38) > 0.001)
			errors += "damaged carrier and plate"
		suit.armor_wear = suit.armor_durability()
		plate.armor_wear = plate.armor_durability()
		glove.armor_wear = glove.armor_durability()
		if(abs(H.get_blocked_ratio(BP_CHEST, DAMAGE_BRUTE, DAMAGE_FLAG_BULLET, 25, 38) - 2.51/38) > 0.001)
			errors += "destroyed carrier, plate and bodyglove"
	qdel(H)

	if(length(errors))
		fail("Unexpected [english_list(errors)].")
	else
		pass("Layer wear verified.")
	return TRUE


/datum/unit_test/dispersed_updates
	name = "ORGAN: Split damage and queued wound overlays"

/datum/unit_test/dispersed_updates/start_test()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	H.skillset.skill_list[SKILL_VIGOR] = SKILL_UNSKILLED
	H.regenerate_icons()
	H.update_icon()
	var/initial_appearance = H.previous_damage_appearance
	var/obj/item/organ/internal/brain/brain = H.internal_organs_by_name[BP_BRAIN]
	brain.damage = 3
	var/obj/item/organ/external/foot = H.organs_by_name[BP_L_FOOT]
	H.organs_by_name -= BP_L_FOOT
	H.apply_damage(22, DAMAGE_BURN, null, DAMAGE_FLAG_EXPLODE | DAMAGE_FLAG_DISPERSED, damage_scale = 1)
	H.organs_by_name[BP_L_FOOT] = foot
	var/list/errors = list()
	if(foot.burn_dam || H.health != H.maxhealth - brain.damage)
		errors += "missing limb or health"
	var/weight = 0
	for(var/zone in organ_rel_size)
		if(zone != BP_L_FOOT)
			weight += organ_rel_size[zone]
	for(var/zone in organ_rel_size)
		if(zone == BP_L_FOOT)
			continue
		var/obj/item/organ/external/part = H.get_organ(zone)
		var/share = 22 * organ_rel_size[zone] / weight
		if(abs(part.burn_dam - share * part.get_burn_mod(DAMAGE_FLAG_EXPLODE) * H.physiology_multiplier("burn")) > 0.051)
			errors += "burn share on [zone]"
	H.take_overall_damage(11, 0)
	if(!H.damage_overlay_dirty || H.previous_damage_appearance != initial_appearance)
		errors += "early overlay rebuild"
	var/expected = ""
	for(var/obj/item/organ/external/part in H.organs)
		if(part.damage_state != part.damage_state_text())
			errors += "stale injury on [part.organ_tag]"
		expected += part.damage_state
	H.update_icon()
	if(H.damage_overlay_dirty || H.previous_damage_appearance != expected || expected == initial_appearance)
		errors += "final overlay"
	qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("One wound overlay update.")
	return TRUE


/datum/unit_test/armor_thresholds
	name = "ORGAN: Laser dispersion, direct energy and split wear"

/datum/unit_test/armor_thresholds/start_test()
	var/list/errors = list()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	var/obj/item/clothing/suit/armor/sister/sacredrosepower/suit = new(H)
	suit.quality = QUALITY_AVERAGE
	H.equip_to_slot_or_del(suit, slot_wear_suit)
	var/datum/extension/armor/layer = get_extension(suit, /datum/extension/armor)
	// At 45 damage and 25 AP the laser disperses between ratings 38 and 39.
	layer.set_value("laser", 38)
	var/list/result = H.modify_damage_by_armor(BP_CHEST, 45, DAMAGE_BURN, DAMAGE_FLAG_LASER, H, 25, TRUE, preview = TRUE)
	if(!(result[3] & DAMAGE_FLAG_LASER) || abs(result[1] - 23) > 0.01)
		errors += "concentrated beam"
	layer.set_value("laser", 39)
	result = H.modify_damage_by_armor(BP_CHEST, 45, DAMAGE_BURN, DAMAGE_FLAG_LASER, H, 25, TRUE, preview = TRUE)
	if((result[3] & DAMAGE_FLAG_LASER) || abs(result[1] - 22 * FLUIDLOSS_CONC_BURN / FLUIDLOSS_WIDE_BURN) > 0.01)
		errors += "dispersed beam"

	var/obj/item/projectile/bullet/heavyplasma/P = new(null)
	var/list/wear = list()
	var/list/impact = list()
	H.apply_damage(P.damage, P.damage_type, BP_CHEST, P.damage_flags(), P, P.armor_penetration, damage_scale = 1, hit_result = impact, pending_wear = wear)
	if(abs(impact["blocked"] - 40/98) > 0.001 || abs(wear[suit] - 64) > 0.01 || suit.armor_wear)
		errors += "plasma mitigation [impact["blocked"]] or wear [wear[suit]]"
	H.modify_damage_by_armor(BP_L_LEG, 150, DAMAGE_BRUTE, DAMAGE_FLAG_EXPLODE, H, 200, TRUE, wear)
	commit_armor_wear(wear)
	if(abs(suit.armor_wear - suit.armor_durability() * 0.3) > 0.01)
		errors += "combined wear cap"
	qdel(P)
	qdel(H)

	H = new(null, SPECIES_HUMAN)
	H.install_priest_augments(/obj/item/organ/internal/augment/armor/skin, /obj/item/organ/internal/augment/spine)
	suit = new(H)
	suit.quality = QUALITY_AVERAGE
	H.equip_to_slot_or_del(suit, slot_wear_suit)
	var/obj/item/organ/internal/augment/armor/skin/skin = H.get_iron_flesh()
	var/obj/item/organ/internal/augment/spine/spine = H.get_vitae_spine()
	wear = list()
	result = H.modify_damage_by_armor(BP_CHEST, 45, DAMAGE_BURN, DAMAGE_FLAG_LASER, H, 20, TRUE, wear)
	// The suit disperses the laser. Iron flesh must still use its laser rating, with the spine bonus.
	var/through = 21 * FLUIDLOSS_CONC_BURN / FLUIDLOSS_WIDE_BURN
	if(abs(result[1] - through * (1 - 21/32)) > 0.01 || !skin || !spine || wear[skin] != wear[spine] || !wear[skin] || wear[skin] >= wear[suit])
		errors += "inner layer [result[1]] or implant wear"
	qdel(H)
	if(length(errors))
		fail("Unexpected [english_list(errors)].")
	else
		pass("Split hits used the correct ratings.")
	return TRUE


/datum/unit_test/psyker_resistance
	name = "ORGAN: Psychic saves and Willpower sanity limit"

/datum/unit_test/psyker_resistance/start_test()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	var/list/errors = list()
	H.skillset.skill_list[SKILL_VIGOR] = SKILL_UNSKILLED
	for(var/rank = SKILL_UNSKILLED to SKILL_LEGEND)
		H.skillset.skill_list[SKILL_WILLPOWER] = rank
		H.skillset.on_levels_change()
		var/bonus = rank - SKILL_UNSKILLED
		if(H.max_sanity != 100 + 3 * bonus || H.sanity != H.max_sanity)
			errors += "Willpower [rank] sanity [H.sanity]/[H.max_sanity]"
		if(H.psi_resistance_chance(PSI_RANK_DELTA, mental = TRUE) != 12 + 6 * bonus || H.psi_resistance_chance(PSI_RANK_DELTA) != 12)
			errors += "Willpower [rank] saves"
	H.sanity = 61
	H.perils = 25
	H.skillset.skill_list[SKILL_VIGOR] = SKILL_MASTER
	H.skillset.on_levels_change()
	if(H.max_sanity != 105 || H.sanity != 61 || H.psi_resistance_chance(PSI_RANK_DELTA) != 36 || H.psi_resistance_chance(PSI_RANK_DELTA, mental = TRUE) != 42)
		errors += "Perils or Vigor [H.sanity]/[H.max_sanity]"
	H.adjust_sanity(100)
	H.skillset.skill_list[SKILL_WILLPOWER] = SKILL_UNSKILLED
	H.skillset.on_levels_change()
	if(H.sanity != 90 || H.max_sanity != 90 || H.psi_resistance_chance(PSI_RANK_ALPHA, mental = TRUE) != 5)
		errors += "rank loss [H.sanity]/[H.max_sanity] or Alpha save"
	qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Limits and saves matched.")
	return TRUE


/datum/unit_test/armor_psionic
	name = "ORGAN: Psychic armour cost and bypass"

/datum/unit_test/armor_psionic/start_test()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	H.psi = new(H)
	H.psi.rating = PSI_RANK_GAMMA
	H.psi.suppressed = FALSE
	H.psi.active_disciplines = list(PSI_TELEKINESIS)
	H.max_warp_power = 100
	H.warp_power = 100
	var/preview = H.get_blocked_ratio(BP_CHEST, DAMAGE_BRUTE, DAMAGE_FLAG_MELEE, 0, 12)
	var/valid = preview > 0 && preview < 1 && !H.psi.armor_cost
	var/list/impact = list()
	H.apply_damage(12, DAMAGE_BRUTE, BP_CHEST, DAMAGE_FLAG_MELEE, damage_scale = 1, hit_result = impact)
	valid = valid && abs(impact["blocked"] - preview) < 0.001 && abs(H.psi.armor_cost - 12 * preview) < 0.001
	var/cost = H.psi.armor_cost
	H.apply_damage(12, DAMAGE_BRUTE, BP_CHEST, DAMAGE_FLAG_MELEE | DAMAGE_FLAG_BYPASS_PSI, damage_scale = 1, hit_result = impact)
	valid = valid && !impact["blocked"] && H.psi.armor_cost == cost
	qdel(H)
	if(valid)
		pass("Only a resolved, protected hit spent psychic Power.")
	else
		fail("Preview [preview], cost [cost] or psychic bypass was incorrect.")
	return TRUE


/datum/unit_test/projectile_effects
	name = "ORGAN: Projectile range and hit effects"

/datum/unit_test/projectile_effects/start_test()
	var/list/errors = list()
	var/obj/item/projectile/bullet/rifle/slug = new(null)
	var/obj/item/projectile/bullet/rifle/sniper/sniper = new(null)
	var/obj/item/projectile/beam/lasgun/longlas/longlas = new(null)
	var/obj/item/projectile/bullet/meltagun/melta = new(null)
	var/obj/item/projectile/energy/electrode/electrode = new(null)
	if(slug.range_multiplier(3) != 1 || slug.range_multiplier(4) != 0.92 || slug.range_multiplier(8) != 0.82 || slug.range_multiplier(13) != 0.70 || slug.range_multiplier(20) != 0.60)
		errors += "ordinary round"
	if(sniper.range_multiplier(4) != 0.92 || sniper.range_multiplier(8) != 0.90 || sniper.range_multiplier(24) != 0.80 || longlas.range_multiplier(16) != 0.85)
		errors += "sniper or longlas"
	if(melta.range_multiplier(7) != 0.1 || electrode.range_multiplier(9) != 0.82 || electrode.profile_multiplier(9) != 0.88)
		errors += "short-range profiles"
	var/mob/living/carbon/human/victim = new(null, SPECIES_HUMAN)
	slug.agony = 10
	slug.on_hit(victim, 50, BP_L_ARM)
	var/obj/item/organ/external/arm = victim.get_organ(BP_L_ARM)
	var/obj/item/organ/external/chest = victim.get_organ(BP_CHEST)
	if(arm.pain <= 0 || arm.pain > 6.6 || chest.pain)
		errors += "agony or hit zone"
	qdel(victim)
	qdel(slug)
	qdel(sniper)
	qdel(longlas)
	qdel(melta)
	qdel(electrode)

	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	var/obj/item/projectile/beam/lasgun/las = new(null)
	if(las.range_multiplier(4) != 0.92 || las.range_multiplier(30) != 0.60)
		errors += "lasgun falloff"
	las.penetrating = 1
	las.on_blocked(H, BP_CHEST)
	if(las.penetrating || H.eye_blurry)
		errors += "shield block"
	las.on_hit(H, 50, BP_CHEST)
	if(H.eye_blurry != las.eyeblur / 2)
		errors += "partial block"
	H.eye_blurry = 0
	las.damage = 8
	las.agony = 0
	las.resolve_mob_hit(H, BP_CHEST, 20)
	if(las.damage != 8 || las.armor_penetration != initial(las.armor_penetration) || H.eye_blurry != las.eyeblur)
		errors += "burn callback or retained falloff"
	if(!H.apply_damage(8, DAMAGE_BURN, BP_L_ARM, DAMAGE_FLAG_LASER, armor_pen = 200, damage_scale = 1))
		errors += "missing burn wound"
	qdel(las)
	qdel(H)
	if(length(errors))
		fail("Unexpected [english_list(errors)].")
	else
		pass("Falloff stayed local to the hit.")
	return TRUE


/datum/unit_test/projectile_armor
	name = "ORGAN: Projectile protection and injury warnings"

/datum/unit_test/projectile_armor/start_test()
	var/mob/living/carbon/human/H = new(null, SPECIES_ORK)
	var/obj/item/clothing/suit/armor/orkarmor/snazzy/suit = new(H)
	H.equip_to_slot_or_del(suit, slot_wear_suit)
	var/obj/item/projectile/bullet/rifle/P = new(null)
	var/flags = P.damage_flags()
	var/rating = suit.armor["bullet"]
	var/equal = H.get_blocked_ratio(BP_CHEST, DAMAGE_BRUTE, flags, rating, P.damage)
	var/stronger = H.get_blocked_ratio(BP_CHEST, DAMAGE_BRUTE, flags, rating - 1, P.damage)
	var/weaker = H.get_blocked_ratio(BP_CHEST, DAMAGE_BRUTE, flags, rating + 1, P.damage)
	var/valid = stronger > equal && equal > weaker && weaker > 0 && stronger < 1
	valid = valid && !H.get_blocked_ratio(BP_HEAD, DAMAGE_BRUTE, flags, 25, 38)
	valid = valid && !H.get_blocked_ratio(BP_CHEST, DAMAGE_BRUTE, flags, 200, 38)
	valid = valid && H.get_blocked_ratio(BP_CHEST, DAMAGE_BURN, DAMAGE_FLAG_LASER, 25, 45) > 0 && !suit.armor_wear
	P.armor_penetration = rating
	H.bullet_act(P, BP_CHEST)
	var/expected_wear = min(P.damage * (1 - 0.85 * equal), suit.armor_durability() * 0.3)
	valid = valid && abs(suit.armor_wear - expected_wear) < 0.01
	suit.armor_wear = suit.armor_durability()
	valid = valid && H.get_blocked_ratio(BP_CHEST, DAMAGE_BRUTE, flags, rating, P.damage) < equal
	qdel(P)
	qdel(H)

	H = new(null, SPECIES_ORK)
	var/obj/item/organ/internal/brain/brain = H.internal_organs_by_name[BP_BRAIN]
	brain.damage = brain.max_damage / 2
	valid = valid && !H.crit_indicator()
	brain.damage++
	valid = valid && H.crit_indicator() == "softcrit"
	brain.damage = brain.min_broken_damage
	valid = valid && H.crit_indicator() == "hardcrit"
	brain.damage = 0
	valid = valid && !H.crit_indicator()
	qdel(H)
	if(valid)
		pass("Penetration and warnings verified.")
	else
		fail("Projectile mitigation, wear or brain injury warning was incorrect.")
	return TRUE


/datum/unit_test/lasgun_brain_damage
	name = "ORGAN: Penetrating lasgun head hits respect anatomy and armour"

/datum/unit_test/lasgun_brain_damage/start_test()
	var/obj/item/projectile/beam/lasgun/las = new(null)
	var/obj/item/projectile/beam/other = new(null)
	var/list/errors = list()
	var/list/multipliers = list(SPECIES_HUMAN = 2, SPECIES_SPACER = 2, SPECIES_TAU = 2, SPECIES_KROOT = 2, SPECIES_ORK = 1.65, SPECIES_OGRYN = 1.65, SPECIES_PURESTRAIN = 1.25)
	for(var/race in multipliers)
		var/mob/living/carbon/human/H = new(null, race)
		var/obj/item/organ/external/head/head = H.get_organ(BP_HEAD)
		var/obj/item/organ/internal/brain/brain = H.internal_organs_by_name[BP_BRAIN]
		if(race == SPECIES_PURESTRAIN && (head.max_damage != 100 || brain.max_damage != H.species.total_health))
			errors += "[race] cranium"
		// Force a brain hit to isolate the damage calculation from placement rolls.
		var/list/organs = head.internal_organs
		head.internal_organs = list(brain)
		brain.relative_size = 200
		head.damage_internal_organs(0, 25, 0, las)
		if(brain.damage)
			errors += "[race] dispersed burn"
		var/share = head.damage_internal_organs(0, 25, DAMAGE_FLAG_LASER, other)
		if(brain.damage != 25 || share != 0.5)
			errors += "[race] unrelated beam"
		brain.damage = 0
		share = head.damage_internal_organs(0, 25, DAMAGE_FLAG_LASER, las)
		if(abs(brain.damage - 25 * multipliers[race]) > 0.01 || share != 1)
			errors += "[race] lasgun"
		head.internal_organs = organs
		qdel(H)
	qdel(las)
	qdel(other)
	if(length(errors))
		fail("Unexpected damage for [english_list(errors)].")
	else
		pass("Only concentrated las hits qualified.")
	return TRUE

/datum/unit_test/two_shot_survival
	name = "ORGAN: Two-shot survival by species"

/datum/unit_test/two_shot_survival/start_test()
	var/list/errors = list()
	var/obj/item/projectile/beam/lasgun/las = new(null)
	var/obj/item/projectile/bullet/bolt/bolt = new(null)
	var/list/races = list(
		SPECIES_HUMAN, SPECIES_TAU, SPECIES_SPACER, SPECIES_PSYKER, SPECIES_VOX, SPECIES_KROOT,
		SPECIES_ORK, SPECIES_OGRYN, SPECIES_ASTARTES, SPECIES_PURESTRAIN, SPECIES_CHIMERA,
		SPECIES_TECHPRIEST, SPECIES_DATASMITH, SPECIES_MAGOS_EXPLORATOR, SPECIES_MAGOS_BIOLOGIS
	)
	for(var/race in races)
		var/vulnerable = race == SPECIES_TAU || race == SPECIES_SPACER
		check_pair(errors, race, bolt, BP_CHEST, 1.3, FALSE)
		check_pair(errors, race, las, BP_HEAD, 1.3, vulnerable)
		if(vulnerable)
			check_pair(errors, race, las, BP_HEAD, 1, FALSE)
	check_pair(errors, SPECIES_TAU, bolt, BP_HEAD, 1, TRUE)
	qdel(las)
	qdel(bolt)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Survival thresholds verified.")
	return TRUE

/datum/unit_test/two_shot_survival/proc/check_pair(list/errors, race, obj/item/projectile/P, zone, scale, terminal)
	var/mob/living/carbon/human/H = new(null, race)
	var/obj/item/organ/external/E = H.get_organ(zone)
	var/obj/item/organ/internal/brain/B = H.internal_organs_by_name[BP_BRAIN]
	if(H.species.name != race || !E || !B)
		errors += "[race] spawned as [H.species.name] with [E] and [B]"
		qdel(H)
		return

	// Keep the full wound on the chest or force both head hits into the brain.
	var/list/organs = E.internal_organs
	if(zone == BP_HEAD)
		E.internal_organs = list(B)
		B.relative_size = 200
	else
		E.internal_organs = list()
	for(var/shot = 1 to 2)
		H.apply_damage(P.get_damage_against(H), P.damage_type, zone, P.damage_flags(), P, P.get_armor_penetration_against(H), damage_scale = scale)
		H.physical_trauma = H.assess_trauma()
		H.process_critical_injury()
		var/expect_terminal = terminal && shot == 2
		var/lethal = H.stat == DEAD || H.handle_death_check() || B.damage >= B.max_damage
		if(lethal || !H.physical_trauma || B.irreversible_injury() != expect_terminal || (expect_terminal && !H.critical_injury))
			errors += "[race] [P.type] x[scale] to [zone] on hit [shot], trauma [H.physical_trauma], brain [B.damage]/[B.min_broken_damage], progress [H.critical_progress]"
			break
	E.internal_organs = organs
	if(zone == BP_CHEST && (race == SPECIES_HUMAN || race == SPECIES_KROOT))
		if(H.critical_injury != (race == SPECIES_HUMAN))
			errors += "[race] chest trauma [H.physical_trauma], critical [H.critical_injury]"
	qdel(H)

/datum/unit_test/astartes_organs
	name = "ORGAN: Astartes circulation, clotting and suspended animation"

/datum/unit_test/astartes_organs/start_test()
	var/mob/living/carbon/human/H = new(null, SPECIES_ASTARTES)
	H.rest = new /obj/screen()
	var/obj/item/organ/internal/heart/P = H.internal_organs_by_name[BP_HEART]
	var/obj/item/organ/internal/heart/S = H.internal_organs_by_name[BP_SECONDARY_HEART]
	var/obj/item/organ/internal/larraman/L = H.internal_organs_by_name[BP_LARRAMAN]
	var/obj/item/organ/internal/brain/astartes/B = H.internal_organs_by_name[BP_BRAIN]
	var/obj/item/organ/external/chest = H.get_organ(BP_CHEST)
	var/body = istype(chest, /obj/item/organ/external/chest/astartes) && P != S && S.parent_organ == BP_CHEST
	var/singleton/power_armour/grade = GET_SINGLETON(/singleton/power_armour/astartes)
	var/obj/item/organ/internal/black_carapace/C = H.internal_organs_by_name[BP_BLACK_CARAPACE]
	var/link = !grade.get_aim_penalty(H)
	C.damage = C.min_broken_damage
	link = link && grade.get_aim_penalty(H) == grade.aim_penalty
	C.damage = 0
	body = body && H.get_skill_value(SKILL_GUNS) == SKILL_LEGEND && !!H.internal_organs_by_name[BP_PROGENOID_UPPER] && !!H.internal_organs_by_name[BP_PROGENOID_LOWER]
	var/pump = H.get_circulating_heart() == P
	P.pulse = PULSE_NONE
	pump = pump && !H.is_asystole() && H.get_circulating_heart() == S
	S.pulse = PULSE_NONE
	pump = pump && H.is_asystole()
	H.restart_paired_hearts()
	pump = pump && P.is_working() && S.is_working()
	var/datum/wound/W = chest.createwound(INJURY_TYPE_CUT, 15)
	chest.update_damages()
	chest.status |= ORGAN_ARTERY_CUT
	W.created -= 5 SECONDS
	L.damage = L.min_broken_damage
	L.Process()
	var/clot = W.bleeding()
	L.damage = 0
	L.next_clot = 0
	L.Process()
	clot = clot && !W.bleeding() && !W.clamped && (chest.status & ORGAN_ARTERY_CUT)
	chest.status &= ~ORGAN_ARTERY_CUT
	var/obj/aura/regenerating/human/astartes/A = locate() in H.auras
	H.sus_an_trance()
	var/trance = H.stat == UNCONSCIOUS && H.incapacitated() && H.InStasis()
	H.SetStasis(5, STASIS_COLD)
	A.aura_check_life()
	H.UpdateStasis()
	trance = trance && H.stasis_value == 10 && B.trance_ready > B.trance_until
	B.damage = B.min_broken_damage
	A.aura_check_life()
	B.damage = 0
	trance = trance && !B.trance_until && !H.innate_stasis && B.trance_ready > world.time
	H.nutrition = 300
	H.UpdateStasis()
	P.damage = 5
	A.aura_check_life()
	var/recovery = P.damage < 5 && !H.stasis_value
	var/mob/living/carbon/human/donor = new(null, SPECIES_HUMAN)
	donor.skillset.skill_list[SKILL_PILOT] = SKILL_MASTER
	var/pilot = H.get_skill_value(SKILL_PILOT)
	var/memory = H.recall_practical_skill(donor) && H.get_skill_value(SKILL_PILOT) == pilot + 1
	memory = memory && !H.recall_practical_skill(donor)
	qdel(donor)
	H.set_species(SPECIES_HUMAN)
	var/reset = !H.should_have_organ(BP_SECONDARY_HEART) && !H.internal_organs_by_name[BP_LARRAMAN] && H.skillset.skills_transferable
	reset = reset && !(locate(/obj/aura/regenerating/human/astartes) in H.auras)
	reset = reset && grade.get_aim_penalty(H) == grade.aim_penalty && !length(H.skillset.body_buffs)
	QDEL_NULL(H.rest)
	qdel(H)
	if(body && link && pump && clot && trance && recovery && memory && reset)
		pass("Astartes physiology followed the body.")
	else
		fail("Body [body], link [link], pump [pump], clot [clot], trance [trance], recovery [recovery], memory [memory], reset [reset].")
	return TRUE

/datum/unit_test/astartes_transplants
	name = "ORGAN: Transplant anatomy, circulation and gene-seed"

/datum/unit_test/astartes_transplants/start_test()
	var/mob/living/carbon/human/H = new(null, SPECIES_ASTARTES)
	var/mob/living/carbon/human/N = new(null, SPECIES_HUMAN)
	var/obj/item/organ/external/chest = H.get_organ(BP_CHEST)
	var/obj/item/organ/external/groin = H.get_organ(BP_GROIN)
	var/obj/item/organ/internal/heart/P = H.internal_organs_by_name[BP_HEART]
	var/obj/item/organ/internal/heart/S = H.internal_organs_by_name[BP_SECONDARY_HEART]
	var/obj/item/organ/internal/heart/ork/digestive/D = new
	var/anatomy = !D.can_transplant(N, H, groin) && !D.replaced(H, groin) && H.internal_organs_by_name[BP_SECONDARY_HEART] == S
	P.pulse = PULSE_NONE
	var/pulse = chest.shockable_heart() == S && !groin.shockable_heart()
	S.pulse = PULSE_NONE
	pulse = pulse && H.get_pulse(GETPULSE_HAND) == "0" && H.get_pulse(1) == "0" && H.restart_paired_hearts()
	S.cut_away()
	anatomy = anatomy && !D.can_attach_to(H, groin) && !D.can_attach_to(N, N.get_organ(BP_GROIN))
	var/obj/item/organ/internal/heart/astartes/secondary/other = new
	var/race = other.replaced(H, chest) && !S.finish_transplant(N, H, chest) && (S in chest.implants) && (S.status & ORGAN_CUT_AWAY)
	other.removed(null, FALSE)
	race = race && S.finish_transplant(N, H, chest) && H.internal_organs_by_name[BP_SECONDARY_HEART] == S && !(S in chest.implants)
	var/compatible = TRUE
	for(var/tag in list(BP_BLACK_CARAPACE, BP_LARRAMAN, BP_PROGENOID_LOWER, BP_PROGENOID_UPPER))
		var/obj/item/organ/internal/I = H.internal_organs_by_name[tag]
		if(I.can_be_printed || I.fits_anatomy(N, N.get_organ(I.parent_organ)))
			compatible = FALSE
	var/obj/item/organ/internal/progenoid/G = H.internal_organs_by_name[BP_PROGENOID_UPPER]
	G.damage = 12
	G.cut_away()
	compatible = compatible && G.damage == 12 && G.min_broken_damage == 35 && G.finish_transplant(N, H, H.get_organ(BP_HEAD)) && G.damage == 12
	var/limbs = N.get_organ(BP_L_HAND).can_sample_limb() && N.get_organ(BP_R_LEG).can_sample_limb() && !N.get_organ(BP_HEAD).can_sample_limb() && !N.get_organ(BP_GROIN).can_sample_limb()
	qdel(D)
	qdel(other)
	qdel(H)
	qdel(N)
	if(anatomy && pulse && race && compatible && limbs)
		pass("Interrupted graft recoverable.")
	else
		fail("Anatomy [anatomy], pulse [pulse], competing graft [race], implants [compatible], limbs [limbs].")
	return TRUE

/datum/unit_test/astartes_handoff
	name = "ORGAN: Astartes handoff and body replacement"

/datum/unit_test/astartes_handoff/start_test()
	var/list/errors = list()
	var/mob/living/carbon/human/A = admin_spawn_atom(/mob/living/carbon/human/astartes, null)
	var/mob/living/carbon/human/C = new(null, SPECIES_HUMAN)
	var/datum/mind/player = new
	C.mind = player
	player.current = C
	C.skillset.skill_list[SKILL_PILOT] = SKILL_MASTER
	player.transfer_to(A)
	var/list/abilities = list(/mob/living/carbon/human/proc/omophagea, /mob/living/carbon/human/proc/sus_an_trance)
	if(A.species.name != SPECIES_ASTARTES || !(A.status_flags & NO_ANTAG) || length(abilities - A.verbs))
		errors += "Spawned [A.species.name] missing protection or abilities"
	A.verbs -= abilities
	A.species.handle_login_special(A)
	A.species.handle_login_special(A)
	if(length(abilities - A.verbs) || player.current != A || A.get_skill_value(SKILL_PILOT) != SKILL_BASIC)
		errors += "Astartes handoff lost abilities or fixed training"

	var/mob/living/carbon/human/H = A.change_mob_type(/mob/living/carbon/human)
	var/obj/item/organ/internal/brain/B = H.internal_organs_by_name[BP_BRAIN]
	if(H.species.name != SPECIES_HUMAN || H.dna.species != SPECIES_HUMAN || B.dna.species != SPECIES_HUMAN || A.dna.species != SPECIES_ASTARTES)
		errors += "Human replacement DNA [H.dna.species], brain [B.dna.species], original [A.dna.species]"
	if(player.current != H || H.mind != player || H.get_skill_value(SKILL_PILOT) != SKILL_MASTER || length(abilities & H.verbs) || !(/mob/living/carbon/human/proc/tie_hair in H.verbs))
		errors += "Human replacement lost personal training or inherited the wrong abilities"
	for(var/datum/reagent/blood/blood in H.vessel.reagent_list)
		if(blood.data["blood_DNA"] != A.dna.unique_enzymes || blood.data["species"] != SPECIES_HUMAN)
			errors += "Human replacement blood mismatch"
	var/mob/living/carbon/human/K = H.change_mob_type(/mob/living/carbon/human, subspecies = SPECIES_KROOT)
	if(K.species.name != SPECIES_KROOT || K.dna.species != SPECIES_KROOT || player.current != K || !(/mob/living/carbon/human/proc/kroot_eat in K.verbs))
		errors += "Kroot replacement [K.species.name], DNA [K.dna.species]"
	qdel(K)
	qdel(H)
	qdel(A)
	qdel(C)
	qdel(player)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Body handoff verified.")
	return TRUE

/datum/unit_test/astartes_recovery
	name = "ORGAN: Organ failure and reversible body changes"

/datum/unit_test/astartes_recovery/start_test()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	H.rest = new /obj/screen()
	var/datum/mind/M = new
	M.current = H
	H.mind = M
	H.skillset.skill_list[SKILL_PILOT] = SKILL_MASTER
	H.vessel.remove_reagent(/datum/reagent/blood, H.species.blood_volume * 0.25)
	H.set_species(SPECIES_ASTARTES)
	var/blood = H.get_blood_volume() == 75 && H.vessel.maximum_volume == H.species.blood_volume
	var/training = !(H.status_flags & NO_ANTAG) && H.get_skill_value(SKILL_PILOT) == SKILL_BASIC
	var/obj/item/organ/internal/liver/L = H.internal_organs_by_name[BP_LIVER]
	var/obj/item/organ/internal/kidneys/K = H.internal_organs_by_name[BP_KIDNEYS]
	H.handle_chemicals_in_body()
	var/chem = H.chem_effects[CE_ANTITOX] == 1 && H.chem_effects[CE_ANTIBIOTIC] == 1 && H.chem_effects[CE_ANTIVIRAL] == VIRUS_ENGINEERED
	H.immunity = 50
	H.handle_viruses()
	chem = chem && H.immunity == 50.5
	K.damage = K.min_bruised_damage
	H.handle_chemicals_in_body()
	chem = chem && H.chem_effects[CE_ANTITOX] == 0.5 && !H.chem_effects[CE_ANTIBIOTIC]
	K.damage = K.min_broken_damage
	H.handle_chemicals_in_body()
	chem = chem && !H.chem_effects[CE_ANTITOX]
	var/liver = L.natural_blood_production() == 0.25
	L.damage = L.min_bruised_damage
	liver = liver && L.natural_blood_production() == 0.125
	L.damage = L.min_broken_damage
	liver = liver && !L.natural_blood_production()
	L.status |= ORGAN_DEAD
	var/volume = H.vessel.total_volume
	L.Process()
	liver = liver && H.vessel.total_volume == volume
	sleep(world.tick_lag)
	blood = blood && H.get_blood_volume() == 75
	H.set_species(SPECIES_HUMAN)
	blood = blood && H.get_blood_volume() == 75 && H.vessel.maximum_volume == H.species.blood_volume
	training = training && H.mind == M && M.current == H && H.get_skill_value(SKILL_PILOT) == SKILL_MASTER && !M.personal_training
	var/mob/living/carbon/human/fixed_body = new(null, SPECIES_ASTARTES)
	var/mob/living/carbon/human/other = new(null, SPECIES_HUMAN)
	M.transfer_to(fixed_body)
	M.transfer_to(other)
	training = training && other.get_skill_value(SKILL_PILOT) == SKILL_MASTER && fixed_body.get_skill_value(SKILL_PILOT) == SKILL_BASIC && !M.personal_training
	qdel(fixed_body)
	qdel(other)
	QDEL_NULL(H.rest)
	qdel(H)
	qdel(M)
	if(blood && training && chem && liver)
		pass("Blood and training preserved.")
	else
		fail("Blood [blood], training [training], chemistry [chem], liver [liver].")
	return TRUE

/datum/unit_test/implant_recovery
	name = "SURGERY: Implant skills, complications and recovery"

/datum/unit_test/implant_recovery/start_test()
	var/list/errors = list()
	var/mob/living/carbon/human/surgeon = new(get_safe_turf(), SPECIES_HUMAN)
	var/obj/item/FixOVein/tool = new(surgeon)
	surgeon.put_in_active_hand(tool)
	var/singleton/surgery_step/internal/attach_organ/step = GET_SINGLETON(/singleton/surgery_step/internal/attach_organ)
	var/obj/item/organ/internal/brain/brain = surgeon.internal_organs_by_name[BP_BRAIN]
	surgeon.surgeries_in_progress = list(BP_HEAD = brain)
	surgeon.skillset.skill_list[SKILL_ANATOMY] = SKILL_EXPERIENCED
	surgeon.skillset.skill_list[SKILL_MEDICAL] = SKILL_MASTER
	surgeon.set_attribute_modifier("test", list(SKILL_ANATOMY = 20))
	if(step.success_chance(surgeon, surgeon, tool, BP_HEAD) || step.operation_dc(surgeon, BP_HEAD) != 12)
		errors += "Brain qualification or DC"
	surgeon.remove_attribute_modifier("test")
	surgeon.surgeries_in_progress = null
	for(var/race in list(SPECIES_HUMAN, SPECIES_ASTARTES, SPECIES_ORK))
		var/mob/living/carbon/human/H = new(get_safe_turf(), race)
		var/obj/item/organ/external/chest = H.get_organ(BP_CHEST)
		var/obj/item/organ/external/groin = H.get_organ(BP_GROIN)
		var/obj/item/organ/internal/heart/P = H.internal_organs_by_name[BP_HEART]
		P.cut_away()
		H.surgeries_in_progress = list(BP_CHEST = P)
		surgeon.skillset.skill_list[SKILL_ANATOMY] = SKILL_BASIC
		surgeon.skillset.skill_list[SKILL_MEDICAL] = SKILL_BASIC
		var/poor = step.success_chance(surgeon, H, tool, BP_CHEST)
		surgeon.skillset.skill_list[SKILL_ANATOMY] = SKILL_MASTER
		surgeon.skillset.skill_list[SKILL_MEDICAL] = SKILL_MASTER
		if(poor >= step.success_chance(surgeon, H, tool, BP_CHEST) || P.install_time != 60 SECONDS)
			errors += "[race] training"
		// Exercise the commit after a timed operation without waiting a full minute per test.
		H.lying = TRUE
		var/datum/wound/cut/gaping_big/incision = new(60, chest)
		incision.autoheal_cutoff = 0
		LAZYADD(chest.wounds, incision)
		chest.status |= ORGAN_BROKEN
		P.install_time = 0
		if(!step.perform_implant(surgeon, H, BP_CHEST, tool, P, 2, 15))
			errors += "[race] attachment"
		P.install_time = initial(P.install_time)
		var/datum/wound/puncture/graft/G = locate() in chest.wounds
		if(!G || G.damage != 15 || P.graft_damage() != 30)
			errors += "[race] implant severity"
		var/volume = H.vessel.total_volume
		var/before = H.shock_stage
		var/datum/wound/puncture/graft/first = groin.apply_graft_trauma(20)
		first.created -= 10 MINUTES
		groin.apply_graft_trauma(20)
		if(groin.brute_dam != 40)
			errors += "[race] cumulative injury"
		groin.heal_damage(30, 0)
		if(groin.brute_dam != 10)
			errors += "[race] ordinary healing"
		groin.failed_graft(surgeon, 20, FALSE)
		if(groin.brute_dam != 45)
			errors += "[race] failed graft"
		groin.failed_graft(surgeon, 30, TRUE)
		if(groin.brute_dam != 105 || H.shock_stage != before || H.vessel.total_volume != volume)
			errors += "[race] critical injury"
		qdel(H)
	var/mob/living/carbon/human/priest = new(get_safe_turf(), SPECIES_TECHPRIEST)
	if(!priest.get_iron_flesh() || !priest.get_vitae_spine() || (locate(/datum/wound/puncture/graft) in priest.get_organ(BP_CHEST).wounds))
		errors += "roundstart implants"
	qdel(priest)
	qdel(surgeon)
	qdel(tool)
	if(length(errors))
		fail("Implant checks failed for [english_list(errors)].")
	else
		pass("Graft damage accumulated.")
	return TRUE

/datum/unit_test/torso_projectile
	name = "ORGAN: Heavy builds protect the torso from projectiles"

/datum/unit_test/torso_projectile/start_test()
	var/list/errors = list()
	var/obj/item/projectile/beam/lasgun/las = new(null)
	var/obj/item/projectile/bullet/slug = new(null)
	var/list/scales = list(SPECIES_HUMAN = 1, SPECIES_OGRYN = 0.75 * 0.94, SPECIES_ORK = 0.8, SPECIES_ASTARTES = 0.74)
	for(var/race in scales)
		var/mob/living/carbon/human/H = new(null, race)
		H.skillset.skill_list[SKILL_VIGOR] = SKILL_UNSKILLED
		// Stay below the internal organ threshold.
		for(var/zone in list(BP_CHEST, BP_GROIN, BP_HEAD, BP_L_ARM))
			var/obj/item/organ/external/E = H.get_organ(zone)
			var/scale = (zone == BP_CHEST || zone == BP_GROIN) ? scales[race] : 1
			var/brute = 5 * E.get_brute_mod(DAMAGE_FLAG_BULLET) * H.physiology_multiplier("brute")
			H.apply_damage(5, DAMAGE_BRUTE, zone, DAMAGE_FLAG_BULLET, slug, 200, damage_scale = 1)
			if(zone == BP_HEAD)
				if(race == SPECIES_OGRYN)
					scale = 1.06
				else if(race == SPECIES_ASTARTES)
					scale = 0.84
			var/bullet_scale = zone == BP_HEAD ? 1.25 * scale : scale
			if(abs(E.brute_dam - brute * bullet_scale) > 0.051)
				errors += "[race] bullet to [zone]"
			var/burn = 12 * E.get_burn_mod(DAMAGE_FLAG_LASER) * H.physiology_multiplier("burn")
			H.apply_damage(12, DAMAGE_BURN, zone, DAMAGE_FLAG_LASER, las, las.armor_penetration, damage_scale = 1)
			if(abs(E.burn_dam - burn * scale) > 0.051)
				errors += "[race] [zone] las"
			var/before = E.burn_dam
			H.apply_damage(12, DAMAGE_BURN, zone, damage_scale = 1)
			if(abs(E.burn_dam - before - burn) > 0.051)
				errors += "[race] [zone] heat"
		H.set_species(SPECIES_HUMAN)
		if(H.physiology_multiplier("torso_projectile") != 1)
			errors += "[race] reset"
		qdel(H)
	qdel(las)
	qdel(slug)
	if(length(errors))
		fail("Unexpected damage for [english_list(errors)].")
	else
		pass("Heavy Build only reduced projectile hits to the torso.")
	return TRUE

/datum/unit_test/max_damage_setup
	name = "ORGAN: Max Damage Is Setup"

/datum/unit_test/max_damage_setup/start_test()
	var/list/skipped_organ_types = list(/obj/item/organ/external, /obj/item/organ/internal)

	var/list/failed_organ_types = list()
	for(var/organ_type in (subtypesof(/obj/item/organ) - skipped_organ_types))
		var/obj/item/organ/O = organ_type
		if(!initial(O.max_damage))
			failed_organ_types += O

	if(length(failed_organ_types))
		fail("The following organs have incorrectly setup max damage: [english_list(failed_organ_types)]")
	else
		pass("All organs have a correctly setup max damage")

	return 1

/datum/unit_test/species_organ_creation
	name = "ORGAN: Species Organs are Created Correctly"

/datum/unit_test/species_organ_creation/proc/check_internal_organs(mob/living/carbon/human/H, datum/species/species)
	. = 1
	for(var/organ_tag in species.has_organ)
		var/obj/item/organ/internal/I = H.internal_organs_by_name[organ_tag]
		if(!istype(I))
			fail("[species.name] failed to register internal organ for tag \"[organ_tag]\" to internal_organs_by_name.")
			. = 0
			continue
		if(!(I in H.internal_organs))
			fail("[species.name] failed to register internal organ for tag \"[organ_tag]\" to internal_organs.")
			. = 0
			continue
		var/req_type = species.has_organ[organ_tag]
		if(!istype(I, req_type))
			fail("[species.name] incorrect type of internal organ created for tag \"[organ_tag]\". Expected [req_type], found [I.type].")
			. = 0
			continue
		if(I.organ_tag != organ_tag)
			fail("[species.name] internal organ tag mismatch. Registered as \"[organ_tag]\", actual tag was \"[I.organ_tag]\".")
			. = 0

/datum/unit_test/species_organ_creation/proc/check_external_organs(mob/living/carbon/human/H, datum/species/species)
	. = 1
	for(var/organ_tag in species.has_limbs)
		var/obj/item/organ/external/E = H.organs_by_name[organ_tag]
		if(!istype(E))
			fail("[species.name] failed to register external organ for tag \"[organ_tag]\" to organs_by_name.")
			. = 0
			continue
		if(!(E in H.organs))
			fail("[species.name] failed to register external organ for tag \"[organ_tag]\" to organs.")
			. = 0
			continue
		var/list/organ_data = species.has_limbs[organ_tag]
		var/req_type = organ_data["path"]
		if(!istype(E, req_type))
			fail("[species.name] incorrect type of external organ created for tag \"[organ_tag]\". Expected [req_type], found [E.type].")
			. = 0
			continue
		if(E.organ_tag != organ_tag)
			fail("[species.name] internal organ tag mismatch. Registered as \"[organ_tag]\", actual tag was \"[E.organ_tag]\".")
			. = 0

/datum/unit_test/species_organ_creation/proc/check_organ_parents(mob/living/carbon/human/H, datum/species/species)
	. = 1
	for(var/obj/item/organ/external/E in H.organs)
		if(!E.parent_organ)
			continue
		var/obj/item/organ/external/parent = H.organs_by_name[E.parent_organ]
		if(!istype(parent))
			fail("[species.name] external organ [E] could not find its parent in organs_by_name. Parent tag was \"[E.parent_organ]\".")
			. = 0
			continue
		if(!(parent in H.organs))
			fail("[species.name] external organ [E] could not find its parent in organs. Parent was [parent](parent.type). Parent tag was \"[E.parent_organ]\".")
			. = 0
			continue
		if(E.parent != parent)
			fail("[species.name] external organ [E] parent mismatch. Parent reference was [E.parent] with tag \"[E.parent? E.parent.organ_tag : "N/A"]\". Parent was [parent](parent.type). Parent tag was \"[E.parent_organ]\".")
			. = 0
			continue
		if(!(E in parent.children))
			fail("[species.name] external organ [E] was not found in parent's children. Parent was [parent]. Parent tag was \"[E.parent_organ]\".")
			. = 0
			continue

	for(var/obj/item/organ/internal/I in H.organs)
		if(!I.parent_organ)
			fail("[species.name] internal organ [I] did not have a parent_organ tag.")
			. = 0
			continue
		var/obj/item/organ/external/parent = H.organs_by_name[I.parent_organ]
		if(!istype(parent))
			fail("[species.name] internal organ [I] could not find its parent in organs_by_name. Parent tag was \"[I.parent_organ]\".")
			. = 0
			continue
		if(!(parent in H.organs))
			fail("[species.name] internal organ [I] could not find its parent in organs. Parent was [parent]. Parent tag was \"[I.parent_organ]\".")
			. = 0
			continue
		if(!(I in parent.internal_organs))
			fail("[species.name] internal organ [I] was not found in parent's internal_organs. Parent was [parent]. Parent tag was \"[I.parent_organ]\".")
			. = 0
			continue

/datum/unit_test/species_organ_creation/start_test()
	var/failcount = 0
	for(var/datum/species/species in all_species)
		var/mob/living/carbon/human/test_subject = new(null, species.name)

		var/fail = 0
		fail |= !check_internal_organs(test_subject, species)
		fail |= !check_external_organs(test_subject, species)
		fail |= !check_organ_parents(test_subject, species)

		if(fail) failcount++

	if(failcount)
		fail("[failcount] species mobs were created with invalid organ configuration.")
	else
		pass("All species mobs were created with valid organ configuration.")

	return 1

/datum/unit_test/species_organ_lists_update
	name = "ORGAN: Species Mob Organ Lists Update when Organs are Removed and Replaced."

/datum/unit_test/species_organ_lists_update/proc/check_internal_organ_present(mob/living/carbon/human/H, obj/item/organ/internal/I)
	if(!(I in H.internal_organs))
		fail("[H.species.name] internal organ [I] not in internal_organs.")
		return 0
	var/found = H.internal_organs_by_name[I.organ_tag]
	if(I != found)
		fail("[H.species.name] internal organ [I] not in internal_organs_by_name. Organ tag was \"[I.organ_tag]\", found [found? found : "nothing"] instead.")
		return 0
	var/obj/item/organ/external/parent = H.organs_by_name[I.parent_organ]
	if(!istype(parent))
		fail("[H.species.name] internal organ [I] could not find its parent in organs_by_name. Parent tag was \"[I.parent_organ]\".")
		return 0
	if(!(I in parent.internal_organs))
		fail("[H.species.name] internal organ [I] was not in parent's internal_organs. Parent was [parent]. Parent tag was \"[I.parent_organ]\".")
		return 0
	return 1

/datum/unit_test/species_organ_lists_update/proc/check_internal_organ_removed(mob/living/carbon/human/H, obj/item/organ/internal/I, obj/item/organ/external/old_parent)
	if(I in H.internal_organs)
		fail("[H.species.name] internal organ [I] was not removed from internal_organs.")
		return 0
	var/found = H.internal_organs_by_name[I.organ_tag]
	if(found)
		fail("[H.species.name] internal organ [I] was not removed from internal_organs_by_name. Organ tag was \"[I.organ_tag]\".")
		return 0
	if(I in old_parent.internal_organs)
		fail("[H.species.name] internal organ [I] was not removed from parent's internal_organs. Parent was [old_parent].")
		return 0
	return 1

/datum/unit_test/species_organ_lists_update/proc/check_external_organ_present(mob/living/carbon/human/H, obj/item/organ/external/E)
	if(!(E in H.organs))
		fail("[H.species.name] external organ [E] not in organs.")
		return 0
	var/found = H.organs_by_name[E.organ_tag]
	if(E != found)
		fail("[H.species.name] external organ [E] not in organs_by_name. Organ tag was \"[E.organ_tag]\", found [found? found : "nothing"] instead.")
		return 0
	if(E.parent_organ)
		var/obj/item/organ/external/parent = E.parent
		if(!istype(parent))
			fail("[H.species.name] external organ [E] had no parent. Parent tag was \"[E.parent_organ]\".")
			return 0
		if(parent.organ_tag != E.parent_organ)
			fail("[H.species.name] external organ [E] parent tag mismatch. Parent tag was \"[E.parent_organ]\", actual tag was \"[parent.organ_tag]\".")
			return 0
		if(!(E in parent.children))
			fail("[H.species.name] external organ [E] was not in parent's children. Parent was [parent]. Parent tag was \"[E.parent_organ]\".")
			return 0
	return 1

/datum/unit_test/species_organ_lists_update/proc/check_external_organ_removed(mob/living/carbon/human/H, obj/item/organ/external/E, obj/item/organ/external/old_parent = null)
	if(E in H.organs)
		fail("[H.species.name] external organ [E] was not removed from organs.")
		return 0
	var/found = H.organs_by_name[E.organ_tag]
	if(found)
		fail("[H.species.name] external organ [E] was not removed from organs_by_name. Organ tag was \"[E.organ_tag]\".")
		return 0
	if(old_parent)
		if(!(E in old_parent.children))
			fail("[H.species.name] external organ [E] was not removed from parent's children. Parent was [old_parent].")
			return 0
	return 1

/datum/unit_test/species_organ_lists_update/proc/test_internal_organ(mob/living/carbon/human/H, obj/item/organ/internal/I)
	if(!check_internal_organ_present(H, I))
		fail("[H.species.name] internal organ [I] failed initial presence check.")
		return 0

	var/obj/item/organ/external/parent = H.organs_by_name[I.parent_organ]

	I.removed()
	if(!check_internal_organ_removed(H, I, parent))
		fail("[H.species.name] internal organ [I] was not removed correctly.")
		return 0

	I.replaced(H, parent)
	if(!check_internal_organ_present(H, I))
		fail("[H.species.name] internal organ [I] was not replaced correctly.")
		return 0

	return 1

/datum/unit_test/species_organ_lists_update/proc/test_external_organ(mob/living/carbon/human/H, obj/item/organ/external/E)
	if(!check_external_organ_removed(H, E))
		fail("[H.species.name] internal organ [E] failed initial presence check.")
		return 0

	var/obj/item/organ/external/parent = E.parent

	E.removed()
	if(!check_internal_organ_removed(H, E, parent))
		fail("[H.species.name] internal organ [E] was not removed correctly.")
		return 0

	E.replaced(H)
	if(!check_internal_organ_present(H, E))
		fail("[H.species.name] internal organ [E] was not replaced correctly.")
		return 0

	return 1

/datum/unit_test/species_organ_lists_update/start_test()
	var/failcount = 0
	for(var/datum/species/species in all_species)
		var/mob/living/carbon/human/test_subject = new(null, species.name)

		for(var/O in test_subject.internal_organs)
			if(!test_internal_organ(test_subject, O))
				failcount++

		for(var/O in test_subject.organs)
			if(!test_external_organ(test_subject, O))
				failcount++

	if(failcount)
		fail("[failcount] organs failed to be removed and replaced correctly.")
	else
		pass("All organs were removed and replaced correctly.")

	return 1

/datum/unit_test/species_survival
	name = "ORGAN: Species survival and passive healing"

/datum/unit_test/species_survival/start_test()
	var/list/errors = list()
	for(var/race in all_species)
		var/datum/species/S = all_species[race]
		if(S.trauma_survival <= 0 || S.arrest_survival <= 0 || S.exsanguination_survival <= 0)
			errors += "[race] invalid survival window"

	var/list/windows = list(
		SPECIES_HUMAN = list(90, 60, 30),
		SPECIES_TAU = list(90, 60, 30),
		SPECIES_VOX = list(90, 60, 30),
		SPECIES_KROOT = list(100, 65, 35),
		SPECIES_OGRYN = list(105, 65, 35),
		SPECIES_ORK = list(120, 75, 45),
		SPECIES_ASTARTES = list(120, 75, 45),
		SPECIES_PURESTRAIN = list(105, 65, 35),
		SPECIES_PATRIARCH = list(120, 75, 40),
		SPECIES_CHIMERA = list(120, 75, 45)
	)
	for(var/race in windows)
		var/datum/species/S = all_species[race]
		var/list/expected = windows[race]
		if(S.trauma_survival != expected[1] SECONDS || S.arrest_survival != expected[2] SECONDS || S.exsanguination_survival != expected[3] SECONDS)
			errors += "[race] windows [S.trauma_survival]/[S.arrest_survival]/[S.exsanguination_survival]"
		if(race == SPECIES_PATRIARCH)
			continue // A new body must first mature from a Purestrain.
		var/mob/living/carbon/human/H = new(null, race)
		var/obj/item/organ/internal/lungs/L = H.internal_organs_by_name[H.species.breathing_organ]
		if(H.need_breathe())
			L.add_oxygen_deprivation(H.species.total_health)
			var/oxygen = H.get_blood_oxygenation()
			H.add_chemical_effect(CE_DEXALIN, 0.25)
			H.process_critical_injury()
			if(oxygen || abs(H.get_blood_oxygenation() - 25) > 0.001 || !H.critical_injury)
				errors += "[race] respiratory failure [oxygen], Dexalin Plus [H.get_blood_oxygenation()]"
			L.remove_oxygen_deprivation(H.species.total_health)
			H.chem_effects.Cut()
		else if(H.get_blood_oxygenation() != H.get_blood_circulation())
			errors += "[race] oxygen without lungs [H.get_blood_oxygenation()]"

		H.critical_progress = 0
		H.physical_trauma = TRAUMA_CRITICAL
		H.process_critical_injury()
		if(abs(H.critical_progress * S.trauma_survival - SSmobs.wait) > 0.001)
			errors += "[race] trauma [H.critical_progress]"
		H.physical_trauma = 0
		H.critical_progress = 0
		var/obj/item/organ/internal/heart/P = H.internal_organs_by_name[BP_HEART]
		var/obj/item/organ/internal/heart/second = H.internal_organs_by_name[BP_SECONDARY_HEART]
		P.pulse = PULSE_NONE
		if(second)
			H.process_critical_injury()
			if(H.critical_injury)
				errors += "[race] working second heart"
			second.pulse = PULSE_NONE
		H.process_critical_injury()
		if(abs(H.critical_progress * S.arrest_survival - SSmobs.wait) > 0.001)
			errors += "[race] arrest [H.critical_progress]"
		H.critical_progress = 0
		H.vessel.remove_reagent(/datum/reagent/blood, S.blood_volume * 0.9)
		H.process_critical_injury()
		if(abs(H.critical_progress * S.exsanguination_survival - SSmobs.wait) > 0.001)
			errors += "[race] blood loss [H.critical_progress]"
		qdel(H)

	for(var/race in list(SPECIES_ORK, SPECIES_PURESTRAIN, SPECIES_CHIMERA))
		var/mob/living/carbon/human/H = new(null, race)
		H.nutrition = 300
		var/obj/item/organ/external/E = H.get_organ(BP_L_ARM)
		var/datum/wound/W = E.createwound(INJURY_TYPE_BRUISE, 12)
		W.created -= 6 SECONDS
		E.update_damages()
		for(var/critical in list(TRUE, FALSE))
			H.physical_trauma = critical ? TRAUMA_CRITICAL : 0
			var/before = E.brute_dam
			if(H.chimera)
				H.chimera.next_regen = 0
				H.chimera.regenerate()
			else if(H.is_purestrain())
				H.next_genestealer_regen = 0
				H.handle_purestrain_regeneration()
			else
				var/obj/item/organ/internal/heart/ork/digestive/D = H.internal_organs_by_name[BP_SECONDARY_HEART]
				D.repair_wound()
			var/expected = H.chimera ? (critical ? 2 : 8) : (critical ? 0 : 2)
			if(before - E.brute_dam != expected)
				errors += "[race] critical [critical] healed [before - E.brute_dam], expected [expected]"
		qdel(H)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Survival verified.")
	return TRUE

/datum/unit_test/critical_injury
	name = "ORGAN: Fatal trauma and resuscitation"

/datum/unit_test/critical_injury/start_test()
	var/list/errors = list()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	var/obj/item/organ/external/chest = H.get_organ(BP_CHEST)
	var/obj/item/organ/external/arm = H.get_organ(BP_L_ARM)
	chest.brute_dam = 100
	arm.burn_dam = 50
	H.add_chemical_effect(CE_PAINKILLER, 110)
	H.add_chemical_effect(CE_PAINKILLER, 65)
	H.physical_trauma = H.assess_trauma()
	if(H.chem_effects[CE_PAINKILLER] != MAX_ANALGESIA || H.physical_trauma != TRAUMA_CRITICAL || H.can_autoheal(DAMAGE_BURN))
		errors += "analgesia [H.chem_effects[CE_PAINKILLER]], trauma [H.physical_trauma]"
	var/obj/item/organ/internal/heart/P = H.get_circulating_heart()
	P.pulse = PULSE_NONE
	if(H.resuscitate())
		errors += "restart during severe trauma"
	P.pulse = PULSE_NORM
	for(var/i = 1 to 44)
		H.process_critical_injury()
	if(H.handle_death_check() || !H.paralysis)
		errors += "trauma after 88s [H.critical_progress]"
	H.process_critical_injury()
	if(!H.handle_death_check())
		errors += "survived 90s [H.critical_progress]"
	chest.brute_dam = 200
	if(H.assess_trauma() < TRAUMA_FATAL)
		errors += "chest [H.assess_trauma()]"
	qdel(H)

	H = new(null, SPECIES_HUMAN)
	P = H.get_circulating_heart()
	P.pulse = PULSE_NONE
	H.add_chemical_effect(CE_STABLE)
	for(var/i = 1 to 15)
		H.process_critical_injury()
	P.external_pump = list(world.time, 0.6)
	H.process_critical_injury()
	if(abs(H.critical_progress - 31/60) > 0.001 || !H.resuscitate())
		errors += "CPR [H.critical_progress], pulse [P.pulse]"
	H.process_critical_injury()
	if(H.critical_injury || !H.critical_progress)
		errors += "post-restart [H.critical_progress]"
	H.remove_blood(H.species.blood_volume * 0.8)
	P.pulse = PULSE_NONE
	if(H.resuscitate())
		errors += "restart at [H.get_blood_volume()]% blood"
	H.restore_blood()
	P.damage = P.max_damage
	if(H.resuscitate())
		errors += "restart with destroyed heart"
	qdel(H)

	H = new(null, SPECIES_HUMAN)
	var/obj/item/organ/internal/brain/B = H.internal_organs_by_name[BP_BRAIN]
	B.damage = B.damage_threshold_value
	H.add_chemical_effect(CE_BRAIN_REGEN)
	B.Process()
	if(B.damage >= B.damage_threshold_value)
		errors += "minor brain damage [B.damage]"
	B.damage = B.min_broken_damage
	B.Process()
	B.heal_damage(10)
	B.surgical_fix()
	H.adjustBrainLoss(-10)
	H.adjustToxLoss(-10)
	if(B.damage != B.min_broken_damage)
		errors += "irreversible injury healed to [B.damage]"
	for(var/i = 1 to 10)
		H.process_critical_injury()
	if(!H.handle_death_check())
		errors += "brain injury after 20s [H.critical_progress]"
	qdel(H)

	H = new(null, SPECIES_HUMAN)
	var/obj/item/organ/internal/lungs/L = H.internal_organs_by_name[BP_LUNGS]
	L.add_oxygen_deprivation(H.species.total_health)
	H.bloodstr.add_reagent(/datum/reagent/dexalinp, 2)
	H.handle_chemicals_in_body()
	H.process_critical_injury()
	if(!H.critical_injury || abs(H.get_blood_oxygenation() - 25) > 0.01)
		errors += "Dexalin Plus [H.get_blood_oxygenation()]%"
	qdel(H)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Trauma and arrest verified.")
	return TRUE

/datum/unit_test/defibrillation
	name = "ORGAN: Assisted heart restart"

/datum/unit_test/defibrillation/start_test()
	var/list/errors = list()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	var/obj/item/shockpaddles/D = new(null)
	var/obj/item/organ/internal/heart/P = H.get_circulating_heart()
	var/obj/item/organ/external/chest = H.get_organ(BP_CHEST)
	if(!D.can_revive(H))
		errors += "beating heart"
	P.pulse = PULSE_NONE
	chest.brute_dam = 140
	H.critical_progress = 0.5
	if(H.resuscitate() || D.can_revive(H) || !H.resuscitate(defibrillating = TRUE) || !P.pulse || H.critical_progress != 0.5)
		errors += "trauma [H.assess_trauma()], pulse [P.pulse], deterioration [H.critical_progress]"
	P.pulse = PULSE_NONE
	chest.brute_dam = 200
	if(!D.can_revive(H) || H.resuscitate(defibrillating = TRUE))
		errors += "fatal trauma"
	chest.brute_dam = 0
	H.remove_blood(H.species.blood_volume * 0.7)
	if(H.resuscitate() || D.can_revive(H) || !H.resuscitate(defibrillating = TRUE))
		errors += "restart at [H.get_blood_volume()]% blood"
	P.pulse = PULSE_NONE
	H.remove_blood(H.species.blood_volume * 0.01)
	if(!D.can_revive(H) || H.resuscitate(defibrillating = TRUE))
		errors += "accepted [H.get_blood_volume()]% blood"
	H.restore_blood()
	P.damage = P.max_damage
	if(!D.can_revive(H) || H.resuscitate(defibrillating = TRUE))
		errors += "destroyed heart"
	P.damage = 0
	var/obj/item/organ/internal/brain/B = H.internal_organs_by_name[BP_BRAIN]
	B.damage = B.min_broken_damage
	if(!D.can_revive(H) || H.resuscitate(defibrillating = TRUE))
		errors += "irreversible brain damage"
	qdel(H)
	qdel(D)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Heart restart verified.")
	return TRUE

/datum/unit_test/oral_medicine
	name = "Medicine mixtures and oral healing"

/datum/unit_test/oral_medicine/start_test()
	var/list/errors = list()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	var/datum/reagents/oral = H.get_ingested_reagents()
	var/datum/reagent/bicaridine/A = new(oral)
	var/datum/reagent/kelotane/B = new(oral)
	var/datum/reagent/dermaline/C = new(oral)
	var/datum/reagent/martyrs_grace/X = new(oral)
	var/datum/reagent/bicaridine/injected = new(H.bloodstr)
	C.medicine_healing(H, 1, 0)
	var/first = A.medicine_healing(H, 2, 5)
	var/repeat_heal = A.medicine_healing(H, 2, 5)
	var/second = B.medicine_healing(H, 0.5, 5)
	var/rest = B.medicine_healing(H, 2, 5)
	var/third = C.medicine_healing(H, 2, 5)
	if(first != 1 || repeat_heal || second != 0.25 || rest != 0.25 || third)
		errors += "first [first]+[repeat_heal], second [second]+[rest], third [third]"
	if(X.medicine_healing(H, 2, 5) != 2 || injected.medicine_healing(H, 2, 5) != 2)
		errors += "archeotech or injection limited"

	H.last_oral_healing -= 2 SECONDS
	first = B.medicine_healing(H, 1, 5)
	second = C.medicine_healing(H, 1, 5)
	if(abs(first - 0.4) > 0.001 || abs(second - 0.2) > 0.001)
		errors += "refill [first], [second]"

	H.last_oral_healing -= 10 SECONDS
	first = A.medicine_healing(H, 0.1, 5)
	second = B.medicine_healing(H, 1, 5)
	third = C.medicine_healing(H, 1, 5)
	if(first != 0.1 || second != 0.5 || third)
		errors += "partial dose [first], [second], [third]"
	qdel(A)
	qdel(B)
	qdel(C)
	qdel(X)
	qdel(injected)
	qdel(H)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Mixtures verified.")
	return TRUE

/datum/unit_test/medicine_overdose
	name = "Medicine overdose and antitoxin"

/datum/unit_test/medicine_overdose/start_test()
	var/list/errors = list()
	for(var/datum/reagent/path as anything in subtypesof(/datum/reagent))
		if(initial(path.is_medicine) && initial(path.overdose) <= 0)
			errors += "no overdose limit on [path]"

	var/mob/living/carbon/human/H = new(get_safe_turf(), SPECIES_HUMAN)
	var/obj/item/organ/internal/liver/L = H.internal_organs_by_name[BP_LIVER]
	var/datum/reagents/oral = H.get_ingested_reagents()
	H.skillset.skill_list[SKILL_VIGOR] = SKILL_TRAINED
	var/drug = /datum/reagent/dylovene
	H.bloodstr.add_reagent(drug, 10)
	oral.add_reagent(drug, REAGENTS_OVERDOSE - 10)
	H.handle_chemicals_in_body()
	if(H.chem_effects[CE_TOXIN] || L.damage)
		errors += "overdose at the limit"
	oral.add_reagent(drug, 2)
	H.handle_chemicals_in_body()
	var/harm = L.damage
	if(harm <= 0 || H.chem_effects[CE_TOXIN] != 1 || !H.chem_effects[CE_ANTITOX])
		errors += "split dose [harm], toxin [H.chem_effects[CE_TOXIN]]"
	H.chem_effects[CE_ANTITOX] = 4
	H.adjustToxLoss(REM)
	if(L.damage != harm)
		errors += "ordinary antitoxin protection"
	H.bloodstr.get_reagent(drug).overdose(H, REAGENTS_OVERDOSE + 1)
	if(harm <= 0 || abs(L.damage - 2 * harm) > 0.001)
		errors += "protected overdose [L.damage] vs [2 * harm]"
	H.bloodstr.clear_reagents()
	oral.add_reagent(drug, 15)
	H.handle_chemicals_in_body()
	if(H.chem_effects[CE_TOXIN] != 1)
		errors += "oral overdose [H.chem_effects[CE_TOXIN]]"
	oral.clear_reagents()
	oral.add_reagent(/datum/reagent/adrenaline, 19)
	H.make_reagent(3, /datum/reagent/adrenaline)
	if(H.bloodstr.get_reagent_amount(/datum/reagent/adrenaline) != 1)
		errors += "adrenaline [H.bloodstr.get_reagent_amount(/datum/reagent/adrenaline)]"
	qdel(H)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Dose limits passed.")

/datum/unit_test/flock_resistance
	name = "Nurgle resistance and carriage"

/datum/unit_test/flock_resistance/start_test()
	var/list/errors = list()
	var/old_epoch = GLOB.tear_epoch
	var/old_count = GLOB.serious_infections
	var/mob/living/carbon/human/H = new(get_safe_turf(), SPECIES_HUMAN)
	H.mind = new("flock_carrier")
	H.mind.current = H
	H.plague_carrier = FALSE
	GLOB.nurgle_cult.grant_oath(H)
	var/datum/chaos_oath/nurgle/N = H.mind.chaos_oath
	for(var/score in list(0, 15, 40, 75, 125))
		N.favour = score
		N.apply_favour(H)
		var/expected = 1 - N.favour_stage() * 0.1
		if(abs(H.physiology_multiplier("toxins") - expected) > 0.001 || abs(H.physiology_multiplier("radiation") - expected) > 0.001)
			errors += "resistance at [score]"
	H.apply_chaos_boon(N)
	if(abs(H.physiology_multiplier("toxins") - 0.45) > 0.001 || abs(H.physiology_multiplier("radiation") - 0.45) > 0.001)
		errors += "Endurance stacking"
	var/datum/reagent/toxin/venom/V = new(H.reagents)
	var/obj/item/organ/internal/liver = H.internal_organs_by_name[BP_LIVER]
	var/before = liver.damage
	V.affect_blood(H, 1)
	if(abs(liver.damage - before - 2.25) > 0.001)
		errors += "venom dealt [liver.damage - before]"
	qdel(V)
	H.end_chaos_boon()
	var/food = H.nutrition
	var/stamina = H.stamina
	var/toxins = H.getToxLoss()
	var/now = REALTIMEOFDAY
	GLOB.tear_epoch = now - 61 MINUTES
	for(var/path in list(/datum/plague/rot, /datum/plague/blight, /datum/plague/tears))
		if(!H.contract_plague(path))
			errors += "rejected [path]"
			continue
		H.plague.chance = 0
		H.plague.pulse(H, now)
		if(H.nutrition != food || H.stamina != stamina || H.getToxLoss() != toxins || H.movement_modifiers?["plague"])
			errors += "carrier harmed by [path]"
	if(!H.white_tears || H.rise_from_blight(H.plague) || length(H.mind.infection_favour_ready))
		errors += "carrier signs, transformation or infection credit"
	H.mind.leave_chaos_body()
	H.mind.chaos_oath = null
	if(H.physiology_multiplier("toxins") != 1 || H.physiology_multiplier("radiation") != 1)
		errors += "retained resistance"
	H.clear_plague()
	qdel(H)
	GLOB.tear_epoch = old_epoch
	GLOB.serious_infections = old_count
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Carriage passed.")
	return TRUE

/datum/unit_test/plague_progression
	name = "Nurgle illness and reanimation"

/datum/unit_test/plague_progression/start_test()
	var/list/errors = list()
	var/turf/T = get_safe_turf()
	var/list/original = T.contents.Copy()
	var/old_epoch = GLOB.tear_epoch
	var/list/old_areas = GLOB.tear_sanctuaries
	GLOB.tear_sanctuaries = list()
	GLOB.tear_epoch = null
	var/mob/living/carbon/human/H = new(T, SPECIES_HUMAN)
	H.plague_carrier = FALSE
	for(var/race in list(SPECIES_HUMAN, SPECIES_TAU, SPECIES_OGRYN, SPECIES_KROOT, SPECIES_ASTARTES))
		var/mob/living/carbon/human/patient = new(T, race)
		patient.plague_carrier = FALSE
		if(patient.species.name != race)
			errors += "[race] spawned as [patient.species.name]"
		if(race == SPECIES_KROOT && patient.can_contract_plague(/datum/plague/cold))
			errors += "Kroot cold immunity"
		for(var/kind in list(/datum/plague/rot, /datum/plague/blight, /datum/plague/tears))
			if(patient.try_plague(kind, 100))
				errors += "[race] failed a guaranteed save against [kind]"
			var/infected = patient.try_plague(kind, 1)
			patient.handle_viruses()
			if(infected != (race != SPECIES_ASTARTES) || infected != istype(patient.plague, kind))
				errors += "[race] exposure to [kind] gave [infected], retained [patient.plague]"
			patient.clear_plague()
		qdel(patient)
	GLOB.tear_epoch = null
	if(!H.contract_plague(/datum/plague/cold))
		errors += "cold"
	var/datum/reagent/spaceacillin/R = new(H.reagents)
	R.volume = 5
	R.affect_blood(H, 0.1)
	if(H.plague)
		errors += "cold persisted"
	H.plague_protection_until = 0
	H.contract_plague(/datum/plague/rot)
	H.panimune_course -= 60 SECONDS
	R.affect_ingest(H, 0.1)
	H.plague.next_dose = 0
	R.affect_blood(H, 0.1)
	if(H.plague?.doses != 1)
		errors += "repeated treatment [H.plague?.doses]"
	for(var/i = 2 to 6)
		H.plague.next_dose = 0
		H.panimune_course -= 60 SECONDS
		R.volume -= 0.1
		R.affect_blood(H, 0.1)
	if(H.plague)
		errors += "Rot persisted"
	var/obj/item/organ/external/chest = H.get_organ(BP_CHEST)
	chest.germ_level = 40
	chest.handle_antibiotics()
	if(chest.germ_level <= 0 || chest.germ_level >= 40)
		errors += "antibiotics [chest.germ_level]"
	chest.germ_level = INFECTION_LEVEL_ONE
	for(var/i = 1 to 100)
		chest.handle_antibiotics()
	if(chest.germ_level != INFECTION_LEVEL_ONE / 2)
		errors += "first course [chest.germ_level]"
	H.panimune_course += 60 SECONDS
	for(var/i = 1 to 100)
		chest.handle_antibiotics()
	if(chest.germ_level)
		errors += "second course [chest.germ_level]"
	qdel(R)
	H.plague_protection_until = 0
	H.contract_plague(/datum/plague/tears)
	var/now = REALTIMEOFDAY
	var/deadline = GLOB.tear_epoch + 60 MINUTES
	if(H.plague.due_to_turn(deadline - 1) || !H.plague.due_to_turn(deadline))
		errors += "early Tears deadline [H.plague.transform_at], expected [deadline]"
	if(tear_stage() != 1 || tear_stage(GLOB.tear_epoch + 20 MINUTES) != 2 || tear_stage(GLOB.tear_epoch + 40 MINUTES) != 3 || tear_stage(GLOB.tear_epoch + 60 MINUTES) != 4)
		errors += "stage boundaries [tear_stage()] [tear_stage(GLOB.tear_epoch + 20 MINUTES)] [tear_stage(GLOB.tear_epoch + 40 MINUTES)] [tear_stage(GLOB.tear_epoch + 60 MINUTES)]"
	GLOB.tear_epoch = now - 21 MINUTES
	H.head_hair_style = "Short Hair"
	var/datum/plague/tears/infection = H.plague
	infection.pulse(H, now)
	if(H.white_tears || infection.weeping_delay < 2 MINUTES || infection.weeping_delay > 4 MINUTES)
		errors += "immediate weeping [infection.weeping_delay]"
	infection.started = now - 10 MINUTES
	infection.weeping_delay = 2 MINUTES
	GLOB.tear_epoch = now - 23 MINUTES
	infection.pulse(H, now)
	var/tear_overlay = FALSE
	for(var/mutable_appearance/part in GLOB.limb_overlays_cache[H.icon_render_keys[BP_HEAD]])
		if(part.icon_state == "white_tears")
			tear_overlay = TRUE
	if(!H.white_tears || !tear_overlay || H.head_hair_style != "Short Hair")
		errors += "stage two face [H.white_tears], overlay [tear_overlay], [H.head_hair_style]"
	var/obj/decal/cleanable/tear_worms/W = shed_tear_worm(T)
	if(!W || W.count != 2)
		errors += "worm pile [W?.count]"
	if(!sanctify_against_tears(get_area(T)) || tear_stage() != 1 || sanctify_against_tears(get_area(T)))
		errors += "holy ground"
	infection.pulse(H, now)
	if(H.white_tears)
		errors += "weeping after rollback"
	if(W)
		W.attack_hand(H)
		if(!QDELETED(W))
			errors += "worm pickup"
	GLOB.tear_epoch = now - 30 MINUTES
	H.health = H.maxhealth * 0.6
	if(H.plague.treat(H))
		errors += "treated unstable patient"
	H.health = H.maxhealth
	if(!H.plague.treat(H) || H.plague.required != 12 || GLOB.tear_epoch != now - 30 MINUTES + 15 SECONDS)
		errors += "stage two treatment"
	GLOB.tear_epoch = now - 42 MINUTES
	infection.pulse(H, now)
	if(!H.white_tears || H.head_hair_style != "Bald" || H.facial_hair_style != "Shaved")
		errors += "stage three face [H.white_tears], [H.head_hair_style], [H.facial_hair_style]"
	GLOB.tear_epoch = now - 65 MINUTES
	H.clear_plague()
	if(H.white_tears)
		errors += "weeping after cure"
	H.contract_plague(/datum/plague/tears)
	if(H.plague.transform_at - now > 5 MINUTES || H.plague.transform_at <= now)
		errors += "late infection"
	if(H.plague.due_to_turn(now) || !H.plague.due_to_turn(H.plague.transform_at))
		errors += "late Tears deadline [H.plague.transform_at], now [now]"
	H.plague.transform_at = now
	var/datum/mind/M = new
	M.current = H
	H.mind = M
	H.gender = FEMALE
	var/mob/living/simple_animal/hostile/plague_zombie/Z = H.rise_from_blight(H.plague)
	if(!istype(Z) || !Z.pale || Z.mind != M || !istype(Z.get_natural_weapon(), /obj/item/natural_weapon/dead_hands))
		errors += "Tears transformation"
	else
		W = locate() in T
		if(!W?.dry_at || W.count != 1 || Z.icon_state != "tears_f")
			errors += "Tears appearance [Z.icon_state], pile [W?.count]"
		Z.next_shed = 0
		Z.handle_special()
		if(W?.count != 2)
			errors += "standing pile [W?.count]"
		var/turf/step_tile
		for(var/direction in list(NORTH, SOUTH, EAST, WEST))
			var/turf/floor = get_step(T, direction)
			if(floor && !floor.density && !isspace(floor) && !(locate(/obj/decal/cleanable/tear_worms) in floor) && Z.Move(floor, direction))
				step_tile = floor
				break
		var/obj/decal/cleanable/tear_worms/trail = step_tile ? (locate(/obj/decal/cleanable/tear_worms) in step_tile) : null
		if(!trail?.dry_at || trail.count != 1)
			errors += "moving trail [trail?.count]"
		if(trail)
			var/mob/living/carbon/human/picker = new(T, SPECIES_KROOT)
			trail.attack_hand(picker)
			qdel(picker)
			if(QDELETED(trail) || trail.count || !trail.dry_at)
				errors += "missing puddle after pickup"
			else
				trail.dry_at = world.time
				trail.dry_floor()
				if(!QDELETED(trail))
					errors += "trail did not dry"
		Z.forceMove(T)
		Z.adjustBruteLoss(100)
		if(Z.can_operate_machine() || Z.health != Z.maxhealth - 45)
			errors += "resistance [Z.health]"
		Z.recovery_at = 0
		Z.next_shed = world.time + 1 MINUTE
		Z.handle_special()
		if(Z.health != Z.maxhealth - 40)
			errors += "regeneration [Z.health]"
		Z.spill_guts(BP_HEAD, 40)
		Z.spill_guts(BP_CHEST, 29)
		if(Z.torn_open)
			errors += "unexpected guts"
		var/obj/item/projectile/bolt = new(T)
		bolt.starting = get_step(T, WEST)
		bolt.damage = 60
		Z.dodgey = 0
		Z.bullet_act(bolt, BP_CHEST)
		qdel(bolt)
		if(!Z.torn_open || !(locate(/obj/decal/cleanable/blood/gibs/core) in T))
			errors += "missing guts"
		Z.death()
		if(Z.health || !W?.dry_at || W.count != 3 || (locate(/obj/decal/cleanable/plague_slime) in T))
			errors += "death effects"
		qdel(Z)
	var/mob/living/carbon/human/tau = new(T, SPECIES_TAU)
	tau.plague_carrier = FALSE
	if(!tau.contract_plague(/datum/plague/tears))
		errors += "Tau Tears"
	tau.clear_plague()
	if(!tau.contract_plague(/datum/plague/rot) || !tau.contract_plague(/datum/plague/blight))
		errors += "Tau eligibility"
	tau.death()
	Z = tau.rise_from_blight(tau.plague)
	if(!istype(Z) || Z.pale || !Z.ai_holder.autopilot || !istype(Z.get_natural_weapon(), /obj/item/natural_weapon/claws))
		errors += "blight reanimation"
	if(Z)
		qdel(Z)
	for(var/obj/decal/cleanable/D in T.contents - original)
		qdel(D)
	GLOB.tear_epoch = old_epoch
	GLOB.tear_sanctuaries = old_areas
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Plagues and zombies passed.")

/datum/unit_test/plague_treatment
	name = "Combined plague treatment"

/datum/unit_test/plague_treatment/start_test()
	var/list/errors = list()
	var/old_epoch = GLOB.tear_epoch
	var/mob/living/carbon/human/H = new(get_safe_turf(), SPECIES_HUMAN)
	H.plague_carrier = FALSE
	H.mind = new("plague_test")
	H.mind.current = H
	var/datum/reagent/antidexafen/A = new(H.reagents)
	var/datum/reagent/spaceacillin/P = new(H.reagents)
	A.volume = 5
	P.volume = 5
	H.contract_plague(/datum/plague/cold)
	A.affect_ingest(H, 0.1)
	if(H.plague)
		errors += "cold persisted"
	H.plague_protection_until = 0
	H.contract_plague(/datum/plague/blight)
	var/datum/plague/B = H.plague
	B.started = 1000
	B.suppress(1000)
	B.suppress(1000)
	B.suppress(1030)
	if(B.progress_time(1040) != 1030 || B.progress_time(1100) != 1080)
		errors += "overlap or expiry [B.progress_time(1040)], [B.progress_time(1100)]"
	B.suppress(1120)
	B.slow = TRUE
	if(B.progress_time(1160) != 1065)
		errors += "carrier timing [B.progress_time(1160)]"
	H.clear_plague()
	H.contract_plague(/datum/plague/blight)
	A.affect_ingest(H, 0.1)
	A.affect_blood(H, 0.1)
	if(H.plague.doses || !findtext(H.plague.scan_result(), "slowed"))
		errors += "support alone [H.plague.scan_result()]"
	for(var/i = 1 to 3)
		H.panimune_course = null
		H.plague.next_dose = 0
		P.affect_blood(H, 0.1)
		P.affect_ingest(H, 0.1)
		if(i < 3 && (H.plague?.doses != i || H.plague?.supported_doses != i))
			errors += "combined course [i]"
	if(H.plague || H.plague_protection_until <= REALTIMEOFDAY)
		errors += "combined Blight recovery"
	H.plague_protection_until = 0
	var/now = REALTIMEOFDAY
	GLOB.tear_epoch = now - 30 MINUTES
	H.contract_plague(/datum/plague/tears)
	H.health = H.maxhealth
	H.get_ingested_reagents().add_reagent(/datum/reagent/antidexafen, 5)
	H.panimune_course = null
	P.affect_blood(H, 0.1)
	if(H.plague.supported_doses != 1)
		errors += "oral support before metabolism [H.plague.doses] points, [H.plague.supported_doses] supported, health [H.health]/[H.maxhealth]"
	H.health = 1
	H.plague.next_dose = 0
	if(H.plague.treat(H) || H.plague.supported_doses != 1)
		errors += "unstable patient received credit"
	H.health = H.maxhealth
	for(var/i = 2 to 9)
		H.plague.next_dose = 0
		H.plague.treat(H)
	if(H.plague || !H.mind.recovered_from_tears || GLOB.tear_epoch != now - 30 MINUTES + 135 SECONDS + 3 MINUTES)
		errors += "combined Tears recovery [GLOB.tear_epoch - now]"
	H.clear_plague()
	H.plague_protection_until = 0
	GLOB.tear_epoch = now - 45 MINUTES
	H.contract_plague(/datum/plague/tears)
	A.affect_ingest(H, 0.1)
	if(H.plague.treat(H) || H.plague.doses || GLOB.tear_epoch != now - 45 MINUTES)
		errors += "late Tears treatment"
	GLOB.tear_epoch = old_epoch
	qdel(P)
	qdel(A)
	qdel(H)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Treatment passed.")

/datum/unit_test/xenopathology
	name = "Xenopathology serum"

/datum/unit_test/xenopathology/start_test()
	var/list/errors = list()
	var/turf/T = get_safe_turf()
	var/mob/living/carbon/human/H = new(T, SPECIES_HUMAN)
	var/obj/item/device/scanner/health/S = new(T)
	var/obj/item/pathology_injector/P = new(T)
	for(var/kind in list(/datum/plague/lab/ague, /datum/plague/lab/laugh))
		H.contract_plague(kind)
		S.scan(H, H)
		if(S.lab_strain != kind)
			errors += "scan for [kind] returned [S.lab_strain]"
		P.set_charge(kind, TRUE)
		if(P.administer(H) || H.plague?.type != kind)
			errors += "unfinished serum treated [kind]"
		P.set_charge(kind == /datum/plague/lab/ague ? /datum/plague/lab/laugh : /datum/plague/lab/ague, TRUE, TRUE)
		if(P.administer(H) || !P.ready || H.plague?.type != kind)
			errors += "mismatched serum accepted for [kind]"
		P.set_charge(kind, TRUE, TRUE)
		if(!P.administer(H) || P.ready || P.strain || H.plague)
			errors += "failed treatment or injector reset for [kind]"
	H.contract_plague(/datum/plague/rot)
	S.scan(H, H)
	P.set_charge(/datum/plague/lab/ague, TRUE, TRUE)
	if(S.lab_strain || P.administer(H) || !istype(H.plague, /datum/plague/rot))
		errors += "serum or scan matched Nurgle's Rot"
	qdel(P)
	qdel(S)
	qdel(H)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Serum matched.")

/datum/unit_test/chemical_defence
	name = "COMBAT - Chemical projectiles and overdose tolerance"

/datum/unit_test/chemical_defence/proc/fire_dart(obj/item/syringe_cartridge/dart, mob/living/target, datum/thrownthing/flight, miss_chance)
	var/previous = base_miss_chance[BP_CHEST]
	base_miss_chance[BP_CHEST] = miss_chance
	dart.throw_impact(target, flight)
	base_miss_chance[BP_CHEST] = previous

/datum/unit_test/chemical_defence/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/A = new(site, SPECIES_ASTARTES)
	H.skillset.skill_list[SKILL_VIGOR] = SKILL_TRAINED
	A.skillset.skill_list[SKILL_VIGOR] = SKILL_LEGEND
	if(H.chemical_tolerance() != 1 || A.chemical_tolerance() < 3)
		errors += "Human tolerance [H.chemical_tolerance()], Astartes [A.chemical_tolerance()]"
	H.skillset.skill_list[SKILL_VIGOR] = SKILL_MASTER
	if(H.chemical_tolerance() != 1.4)
		errors += "Master tolerance [H.chemical_tolerance()]"
	var/obj/item/syringe_cartridge/sleepy/missed = new(site)
	var/datum/thrownthing/miss = new(missed, H, 10, 10, null)
	miss.target_zone = BP_CHEST
	fire_dart(missed, H, miss, 100)
	if(H.bloodstr.has_reagent(/datum/reagent/chloralhydrate))
		errors += "Missed dart injected target"
	qdel(miss)
	qdel(missed)
	H.bloodstr.add_reagent(/datum/reagent/dylovene, 32)
	H.handle_chemicals_in_body()
	if(H.chem_effects[CE_TOXIN])
		errors += "Master overdosed below tolerance"
	H.bloodstr.add_reagent(/datum/reagent/dylovene, 12)
	H.handle_chemicals_in_body()
	if(!H.chem_effects[CE_TOXIN])
		errors += "Master ignored excessive dose"
	H.bloodstr.clear_reagents()
	H.skillset.skill_list[SKILL_VIGOR] = SKILL_TRAINED
	for(var/mob/living/carbon/human/target in list(H, A))
		target.chem_effects.Cut()
		target.add_chemical_effect(CE_PULSE, 3)
		target.add_chemical_effect(CE_PULSE, 3)
		if((target == H && target.chemical_pulse() != 6) || (target == A && target.chemical_pulse() >= 6))
			errors += "Mixed stimulants gave [target.species.name] pulse modifier [target.chemical_pulse()]"
		target.chem_effects.Cut()
		var/obj/item/syringe_cartridge/sleepy/dart = new(site)
		var/datum/thrownthing/flight = new(dart, target, 10, 10, null)
		flight.target_zone = BP_CHEST
		dart.inject_hit(target, flight, BP_CHEST, 0)
		if(target.bloodstr.has_reagent(/datum/reagent/chloralhydrate))
			errors += "Blocked dart injected [target.species.name]"
		fire_dart(dart, target, flight, 0)
		var/delivered = target.bloodstr.get_reagent_amount(/datum/reagent/chloralhydrate)
		if(delivered != 15)
			errors += "[target.species.name] received [delivered] from an exposed chest hit"
		qdel(flight)
		qdel(dart)
		var/datum/reagent/R = target.bloodstr.get_reagent(/datum/reagent/chloralhydrate)
		if(R)
			for(var/i = 1 to 160)
				if(QDELETED(R))
					break
				R.on_mob_life(target, CHEM_BLOOD)
			if((target == A && (target.sleeping || target.weakened || target.chem_effects[CE_SEDATE])) || (target == H && !target.sleeping))
				errors += "[target.species.name] sleep [target.sleeping], weakness [target.weakened]"
		target.bloodstr.clear_reagents()
		target.chem_effects.Cut()
		target.bloodstr.add_reagent(/datum/reagent/toxin/taxine, 15)
		R = target.bloodstr.get_reagent(/datum/reagent/toxin/taxine)
		R.on_mob_life(target, CHEM_BLOOD)
		if(target.chem_effects[CE_NOPULSE])
			errors += "[target.species.name] immediate cardiac arrest"
		for(var/i = 1 to 4)
			R.on_mob_life(target, CHEM_BLOOD)
		if(!!target.chem_effects[CE_NOPULSE] != (target == H))
			errors += "[target.species.name] taxine arrest [target.chem_effects[CE_NOPULSE]]"
	var/obj/item/organ/internal/heart/human_heart = H.internal_organs_by_name[BP_HEART]
	var/obj/item/organ/internal/heart/marine_heart = A.internal_organs_by_name[BP_HEART]
	if(!human_heart.damage || marine_heart.damage >= human_heart.damage / 3)
		errors += "Direct toxin damage [human_heart.damage] human, [marine_heart.damage] Astartes"
	A.bloodstr.clear_reagents()
	A.chem_effects.Cut()
	A.bloodstr.add_reagent(/datum/reagent/toxin/stimm, 15)
	A.bloodstr.add_reagent(/datum/reagent/hyperzine, 15)
	var/heart_before = marine_heart.damage
	for(var/tick = 1 to 30)
		A.handle_chemicals_in_body()
		if(A.chemical_pulse() >= 6 || A.chem_effects[CE_NOPULSE] || A.stat == DEAD)
			errors += "Stimulants disabled the marine at tick [tick]"
			break
	if(marine_heart.damage > heart_before)
		errors += "Stimm overdose bypassed filtration"
	var/obj/item/clothing/suit/armor/astartes/plate = new(site)
	A.equip_to_slot_if_possible(plate, slot_wear_suit)
	var/obj/item/syringe_cartridge/sleepy/armoured_dart = new(site)
	var/datum/thrownthing/shot = new(armoured_dart, A, 10, 10, null)
	shot.target_zone = BP_CHEST
	fire_dart(armoured_dart, A, shot, 0)
	if(A.wear_suit != plate || A.bloodstr.has_reagent(/datum/reagent/chloralhydrate))
		errors += "Syringe dart penetrated Astartes plate or plate failed to equip"
	qdel(shot)
	qdel(armoured_dart)
	var/obj/item/projectile/energy/dart/needle = new(site)
	var/poise_before = A.poise
	A.bullet_act(needle, BP_CHEST)
	if(A.poise != poise_before)
		errors += "Energy dart penetrated plate [A.poise]/[poise_before]"
	qdel(needle)
	qdel(plate)
	A.set_attribute_modifier("chemical_test", list(SKILL_VIGOR = 30))
	for(var/path in list(/obj/item/projectile/energy/dart, /obj/item/projectile/energy/neurotoxin, /obj/item/projectile/energy/bolt/large, /obj/item/projectile/bullet/pistol/rubber/neuro, /obj/item/projectile/bullet/rifle/shell/knockout))
		var/obj/item/projectile/P = new path(site)
		var/before = A.poise
		P.on_hit(A, 100, BP_CHEST)
		if(before != A.poise)
			errors += "Blocked [path] affected poise"
		P.on_hit(A, 0, BP_CHEST)
		if(A.poise >= before || A.stunned || A.weakened || A.paralysis || A.drowsyness > 5)
			errors += "Resisted [path] left [A.poise]/[before] poise and [A.drowsyness] drowsiness"
		qdel(P)
	qdel(A)
	qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Chemical defences matched.")
	return TRUE

/datum/unit_test/meal_time
	name = "FOOD - Meal and drink bonuses"

/datum/unit_test/meal_time/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/vigor = H.get_attribute(SKILL_VIGOR)
	var/will = H.get_attribute(SKILL_WILLPOWER)
	var/obj/item/reagent_containers/food/snacks/loadedsteak/steak = new(site)
	steak.reagents.trans_to_mob(H, 3, CHEM_INGEST)
	if(H.get_attribute(SKILL_VIGOR) != vigor)
		errors += "First bite granted Vigor"
	steak.reagents.trans_to_mob(H, 5, CHEM_INGEST)
	if(H.get_attribute(SKILL_VIGOR) != vigor + 1 || H.meal_until != world.time + 45 MINUTES)
		errors += "Steak left Vigor [H.get_attribute(SKILL_VIGOR)] until [H.meal_until]"
	var/list/first = H.attribute_modifiers?["meal"]
	qdel(steak)
	var/datum/reagents/glass = new(30, GLOB.temp_reagents_holder)
	glass.add_reagent(/datum/reagent/ethanol/martini, 15)
	glass.trans_to_mob(H, 5, CHEM_BLOOD)
	glass.trans_to_mob(H, 1, CHEM_INGEST)
	if(H.drink_until)
		errors += "Injection or trace granted Willpower"
	glass.trans_to_mob(H, 9, CHEM_INGEST)
	if(H.drink_until != world.time + 30 MINUTES)
		errors += "Martini expiry [H.drink_until]"
	var/list/old_drink = H.attribute_modifiers?["alcohol"]
	glass.add_reagent(/datum/reagent/ethanol/lunabrandy, 5)
	glass.trans_to_mob(H, 5, CHEM_INGEST)
	glass.add_reagent(/datum/reagent/ethanol/beer, 5)
	glass.trans_to_mob(H, 5, CHEM_INGEST)
	qdel(glass)
	var/obj/item/reagent_containers/food/snacks/stew/stew = new(site)
	var/obj/item/material/kitchen/utensil/fork/F = new(site)
	stew.reagents.trans_to_mob(H, stew.reagents.total_volume - 5, CHEM_INGEST)
	stew.use_tool(F, H)
	F.reagents.trans_to_mob(H, 5, CHEM_INGEST)
	qdel(F)
	var/obj/item/reagent_containers/food/snacks/friedegg/egg = new(site)
	egg.reagents.trans_to_mob(H, egg.reagents.total_volume, CHEM_INGEST)
	qdel(egg)
	H.remove_attribute_modifier("meal", first)
	H.remove_attribute_modifier("alcohol", old_drink)
	var/list/sheet = H.skillset.get_nano_data(FALSE)
	if(H.meal_until != world.time + 60 MINUTES || H.drink_until != world.time + 60 MINUTES || !sheet["meal_until"] || !sheet["drink_until"])
		errors += "Meal [H.meal_until] or drink [H.drink_until] failed to refresh"
	if(H.get_attribute(SKILL_VIGOR) != vigor + 1 || H.get_attribute(SKILL_WILLPOWER) != will + 1)
		errors += "Combined bonuses gave [H.get_attribute(SKILL_VIGOR)] Vigor and [H.get_attribute(SKILL_WILLPOWER)] Willpower"
	H.remove_attribute_modifier("meal")
	if(H.get_attribute(SKILL_VIGOR) != vigor || H.get_attribute(SKILL_WILLPOWER) != will + 1)
		errors += "Meal expiry affected drink"
	H.remove_attribute_modifier("alcohol")
	if(H.get_attribute(SKILL_WILLPOWER) != will)
		errors += "Willpower persisted"
	qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Servings matched.")
	return TRUE
