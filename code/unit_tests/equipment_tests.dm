#define SUCCESS 1
#define FAILURE 0

/datum/unit_test/dual_wielding
	name = "EQUIPMENT - Dual wielding"

/datum/unit_test/dual_wielding/start_test()
	var/turf/site = get_safe_turf()
	var/turf/target = get_step(get_step(site, EAST), EAST)
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/obj/item/gun/energy/lasgun/laspistol/A = new(site)
	var/obj/item/gun/energy/lasgun/laspistol/B = new(site)
	var/obj/item/gun/energy/lasgun/kantrael/rifle = new(site)
	var/obj/item/projectile/P = new(site)
	var/list/errors = list()
	H.zone_sel = new /obj/screen/zone_sel(null)
	H.zone_sel.selecting = BP_CHEST
	H.put_in_active_hand(A)
	H.put_in_inactive_hand(B)
	A.safety_state = FALSE
	B.safety_state = FALSE
	H.skillset.skill_list[SKILL_GUNS] = SKILL_EXPERIENCED
	P.dual_wield_miss = H.dual_wield_miss_chance()
	if(P.dual_wield_penalty(2) != 65)
		errors += "Experienced penalty [P.dual_wield_miss]"
	H.skillset.skill_list[SKILL_GUNS] = SKILL_MASTER
	P.dual_wield_miss = H.dual_wield_miss_chance()
	if(P.dual_wield_penalty(2) != 30 || P.dual_wield_penalty(7) != 55 || P.dual_wield_penalty(8) != 95)
		errors += "Master penalties [P.dual_wield_penalty(2)]/[P.dual_wield_penalty(7)]/[P.dual_wield_penalty(8)]"
	var/main = A.power_supply.charge
	var/off = B.power_supply.charge
	A.afterattack(target, H, FALSE)
	if(A.power_supply.charge >= main || B.power_supply.charge != off)
		errors += "disabled charges [A.power_supply.charge]/[B.power_supply.charge]"
	H.toggle_dual_wielding()
	A.next_fire_time = 0
	main = A.power_supply.charge
	A.afterattack(target, H, FALSE)
	if(A.power_supply.charge >= main || B.power_supply.charge >= off)
		errors += "paired charges [A.power_supply.charge]/[B.power_supply.charge]"
	off = B.power_supply.charge
	main = A.power_supply.charge
	A.afterattack(target, H, FALSE)
	if(A.power_supply.charge != main || B.power_supply.charge != off)
		errors += "fired during cooldown"
	B.has_safety = TRUE
	B.safety_state = TRUE
	A.next_fire_time = 0
	B.next_fire_time = 0
	A.afterattack(target, H, FALSE)
	if(A.power_supply.charge >= main || B.power_supply.charge != off)
		errors += "safety charges [A.power_supply.charge]/[B.power_supply.charge]"
	H.drop_from_inventory(B)
	H.put_in_inactive_hand(rifle)
	rifle.safety_state = FALSE
	off = rifle.power_supply.charge
	A.next_fire_time = 0
	main = A.power_supply.charge
	A.afterattack(target, H, FALSE)
	if(H.get_inactive_hand() != rifle || rifle.power_supply.charge != off || A.power_supply.charge >= main)
		errors += "mixed charges [A.power_supply.charge]/[rifle.power_supply.charge]"
	H.drop_from_inventory(rifle)
	var/obj/item/gun/projectile/pistol/stub/talon/talon = new(site)
	H.put_in_inactive_hand(talon)
	talon.safety_state = FALSE
	talon.jam_chance = 0
	talon.calibrated = TRUE
	var/obj/item/ammo_magazine/mag = talon.ammo_magazine
	mag.stored_ammo.Cut(2)
	A.next_fire_time = 0
	A.afterattack(target, H, FALSE)
	if(talon.ammo_magazine || mag.loc != site || length(mag.stored_ammo))
		errors += "offhand magazine at [mag.loc] with [length(mag.stored_ammo)] rounds"
	for(var/obj/item/gun/path as anything in list(/obj/item/gun/projectile/automatic/machine_pistol/boscelot, /obj/item/gun/energy/stunrevolver/rifle, /obj/item/gun/energy/lasgun/laspistol/striker, /obj/item/gun/energy/lasgun/laspistol/digital))
		if(initial(path.dual_wield_pistol))
			errors += "allowed [path]"
	qdel(mag)
	qdel(talon)
	qdel(P)
	qdel(A)
	qdel(B)
	qdel(rifle)
	qdel(H)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Pistols checked.")


/datum/unit_test/vacuum_rating
	name = "EQUIPMENT: Suit vacuum rating"

/datum/unit_test/vacuum_rating/start_test()
	var/turf/site = get_safe_turf()
	var/list/errors = list()
	for(var/path in list(/obj/item/clothing/suit/armor/grim/cadian, /obj/item/clothing/suit/armor/grim/storage/pullover, /obj/item/clothing/suit/armor/astartes/scout, /obj/item/clothing/suit/armor/ancientpowerarmor, /obj/item/clothing/head/helmet, /obj/item/clothing/gloves, /obj/item/clothing/shoes/jackboots, /obj/item/clothing/accessory/armor_plate))
		var/obj/item/clothing/C = new path(site)
		if(C.vacuum_rating() || !C.get_pressure_weakness(0, C.body_parts_covered))
			errors += "unsealed [path] rated"
		qdel(C)

	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	H.equip_to_slot(new /obj/item/clothing/suit/armor/knight(H), slot_wear_suit)
	H.equip_to_slot(new /obj/item/clothing/head/helmet/knight(H), slot_head)
	H.equip_to_slot(new /obj/item/clothing/gloves/knight(H), slot_gloves)
	if(!H.get_pressure_weakness(0))
		errors += "missing boots"
	H.equip_to_slot(new /obj/item/clothing/shoes/knight(H), slot_shoes)
	if(H.get_pressure_weakness(0) || H.get_cold_protection(TCMB) < 0.999)
		errors += "Knight exposure [H.get_pressure_weakness(0)], insulation [H.get_cold_protection(TCMB)]"
	for(var/obj/item/clothing/C in H.get_equipped_items())
		if(!findtext(C.vacuum_rating(), "space"))
			errors += "[C.type] missing space rating"
	qdel(H)

	var/obj/item/clothing/suit/armor/astartes/plate = new(site)
	if(plate.vacuum_rating() != "Rated for space use with a sealed helm.")
		errors += "Mark VII rating [plate.vacuum_rating()]"
	plate.min_cold_protection_temperature = 200
	if(plate.vacuum_rating())
		errors += "insufficient insulation"
	qdel(plate)

	var/obj/item/clothing/suit/space/suit = new(site)
	suit.can_breach = TRUE
	suit.damage = 1
	if(suit.vacuum_rating())
		errors += "breach"
	suit.damage = 0
	if(!suit.vacuum_rating())
		errors += "repair"
	qdel(suit)

	var/obj/item/rig/eva/rig = new(site)
	if(!rig.space_rated())
		errors += "EVA controller missing space rating"
	rig.canremove = FALSE
	rig.update_component_sealed()
	if(!rig.chest.vacuum_rating() || !rig.helmet.vacuum_rating() || !rig.gloves.vacuum_rating() || !rig.boots.vacuum_rating())
		errors += "sealed rig"
	rig.chest.damage = 1
	if(rig.space_rated())
		errors += "breached rig"
	rig.chest.damage = 0
	rig.canremove = TRUE
	rig.update_component_sealed()
	if(rig.chest.vacuum_rating() || rig.helmet.vacuum_rating() || rig.gloves.vacuum_rating() || rig.boots.vacuum_rating())
		errors += "open rig"
	qdel(rig)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Space ratings checked.")
	return TRUE


/datum/unit_test/vision_glasses
	name = "EQUIPMENT: Vision Template"
	template = /datum/unit_test/vision_glasses
	var/mob/living/carbon/human/H = null
	var/expectation = SEE_INVISIBLE_NOLIGHTING
	var/glasses_type = null
	async = 1

/datum/unit_test/vision_glasses/start_test()
	spawn(0)
		var/list/test = create_test_mob_with_mind(null, /mob/living/carbon/human)
		if(isnull(test))
			fail("Check Runtimed in Mob creation")

		if(test["result"] == FAILURE)
			fail(test["msg"])
			async = 0
			return

		H = locate(test["mobref"])

		var/obj/item/clothing/glasses/G = new glasses_type()
		H.glasses = G

	return 1


/datum/unit_test/vision_glasses/check_result()

	if(isnull(H) || H.life_tick < 2)
		return 0

	if(isnull(H.glasses))
		fail("Mob doesn't have glasses on")

	H.handle_vision()	// Because Life has a client check that bypasses updating vision

	if(H.see_invisible == expectation)
		pass("Mob See invisible is [H.see_invisible]")
	else
		fail("Mob See invisible is [H.see_invisible] / expected [expectation]")

	return 1

/datum/unit_test/vision_glasses/NVG
	name = "EQUIPMENT: NVG see_invis"
	expectation = SEE_INVISIBLE_LIVING
	glasses_type = /obj/item/clothing/glasses/night

/datum/unit_test/vision_glasses/mesons
	name = "EQUIPMENT: Mesons see_invis"
	glasses_type = /obj/item/clothing/glasses/meson

/datum/unit_test/vision_glasses/plain
	name = "EQUIPMENT: Plain glasses. see_invis"
	glasses_type = /obj/item/clothing/glasses/prescription
	expectation = SEE_INVISIBLE_LIVING

// ============================================================================

/datum/unit_test/storage_capacity_test
	name = "EQUIPMENT: Storage items should be able to actually hold their initial contents"

/datum/unit_test/storage_capacity_test/start_test()
	var/bad_tests = 0

	// obj/item/storage/internal cannot be tested sadly, as they expect their host object to create them
	for(var/storage_type in subtypesof(/obj/item/storage) - typesof(/obj/item/storage/internal))
		var/obj/item/storage/S = new storage_type(null) //should be fine to put it in nullspace...
		var/bad_msg = "[ascii_red]--------------- [S.name] \[[S.type]\]"
		bad_tests += test_storage_capacity(S, bad_msg)

	if(bad_tests)
		fail("\[[bad_tests]\] Some storage item types were not able to hold their default initial contents.")
	else
		pass("All storage item types were able to hold their default initial contents.")

	return 1

/proc/test_storage_capacity(obj/item/storage/S, bad_msg)
	var/bad_tests = 0

	if(!isnull(S.storage_slots) && length(S.contents) > S.storage_slots)
		log_unit_test("[bad_msg] Contains more items than it has slots for ([length(S.contents)] / [S.storage_slots]). [ascii_reset]")
		bad_tests++

	var/total_storage_space = 0
	for(var/obj/item/I in S.contents)
		if(I.w_class > S.max_w_class)
			log_unit_test("[bad_msg] Contains an item \[[I.type]\] that is too big to be held ([I.w_class] / [S.max_w_class]). [ascii_reset]")
			bad_tests++
		if(istype(I, /obj/item/storage) && I.w_class >= S.w_class)
			log_unit_test("[bad_msg] Contains a storage item \[[I.type]\] the same size or larger than its container ([I.w_class] / [S.w_class]). [ascii_reset]")
			bad_tests++
		total_storage_space += I.get_storage_cost()

	if(total_storage_space > S.max_storage_space)
		log_unit_test("[bad_msg] Contains more items than it has storage space for ([total_storage_space] / [S.max_storage_space]). [ascii_reset]")
		bad_tests++

	return bad_tests

#undef SUCCESS
#undef FAILURE

/datum/unit_test/research_analyzers
	name = "EQUIPMENT - Destructive analyser qualifications"

/datum/unit_test/research_analyzers/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/obj/item/portable_destructive_analyzer/A = new(site)
	H.put_in_active_hand(A)
	var/datum/tech/materials/M = locate() in A.files.known_tech
	var/obj/item/rnd/eng5/chip = new(A)
	A.loaded_item = chip
	H.skillset.skill_list[SKILL_DEVICES] = SKILL_BASIC
	if(A.analyze_loaded(H, chip, 20))
		errors += "Basic analysed a level 6 chip"
	H.skillset.skill_list[SKILL_DEVICES] = SKILL_TRAINED
	if(A.analyze_loaded(H, chip, 5) || M.level != 1 || A.loaded_item != chip)
		errors += "Failed chip roll gave Materials [M.level] or lost the chip"
	if(!A.analyze_loaded(H, chip, 6) || A.loaded_item || !QDELETED(chip))
		errors += "Trained could not consume the chip at DC 6"
	var/obj/item/rnd/archeotech/crucible/pattern = new(A)
	A.loaded_item = pattern
	var/before = M.level
	if(A.analyze_loaded(H, pattern, 20))
		errors += "Trained analysed a master pattern"
	H.skillset.skill_list[SKILL_DEVICES] = SKILL_EXPERIENCED
	if(A.analyze_loaded(H, pattern, 5) || M.level != before || A.loaded_item != pattern)
		errors += "Failed pattern roll gave Materials [M.level] or lost the pattern"
	pattern.forceMove(site)
	if(A.analyze_loaded(H, pattern, 20))
		errors += "Removed pattern still worked"
	pattern.forceMove(A)
	if(!A.analyze_loaded(H, pattern, 6) || M.level != 5 || A.loaded_item)
		errors += "Experienced pattern analysis gave Materials [M.level]"
	var/datum/research/lab = new
	var/obj/item/rnd/eng8/plans = new(site)
	H.skillset.skill_list[SKILL_DEVICES] = SKILL_TRAINED
	if(lab.analyze_sample(H, plans, 20))
		errors += "Trained analysed level 8 schematics"
	H.skillset.skill_list[SKILL_DEVICES] = SKILL_EXPERIENCED
	if(!lab.analyze_sample(H, plans, 6))
		errors += "Experienced failed level 8 schematics at DC 8"
	qdel(plans)
	qdel(A)
	qdel(H)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Analysis checked.")
	return TRUE

/datum/unit_test/archeotech_salvage
	name = "EQUIPMENT - Archeotech recovery"

/datum/unit_test/archeotech_salvage/start_test()
	var/list/errors = list()
	var/list/unlisted = subtypesof(/obj/item/rnd/archeotech)
	var/datum/trader/ship/relic_broker/broker = new
	var/list/states = icon_states('icons/obj/archeotech.dmi')
	var/turf/site = get_safe_turf()
	for(var/family in list("forge", "reactor", "medicae", "armoury", "archive"))
		var/list/parts = archeotech_parts(family)
		if(length(parts) != 9)
			errors += "[family] has [length(parts)] parts"
		for(var/i in 1 to length(parts))
			var/path = parts[i]
			var/obj/item/rnd/archeotech/part = new path(site)
			if(i == 2)
				if(!(path in broker.trading_items) || broker.stock_remaining[path] != 1 || !merchant_retail_price(path))
					errors += "Missing or mispriced broker stock [path]"
			else if(path in broker.stock_remaining)
				errors += "Unexpected broker stock [path]"
			if(!(path in unlisted) || !(part.icon_state in states) || part.analysis_limit != i + 7 || length(part.origin_tech) != 2)
				errors += "Invalid [family] part [path] at [i + 7]"
			unlisted -= path
			var/datum/research/techonly/lab = new
			for(var/datum/tech/T in lab.known_tech)
				if(T.id in part.origin_tech)
					var/rating = part.origin_tech[T.id]
					for(var/start in 0 to RESEARCH_MAX_LEVEL)
						T.level = start
						var/expected = max(start, min(start + 2, rating))
						if(T.analysis_result(rating, part) != expected)
							errors += "[path] [T.id] from [start] expected [expected]"
						if(T.analysis_result(rating, part, 1) != max(start, min(start + 2, rating + 1, part.analysis_limit)))
							errors += "[path] [T.id] event gain from [start]"
					T.level = 1
					lab.UpdateTech(T.id, rating, part)
					if(T.level != 3)
						errors += "[path] gave [T.id] [T.level] from 1"
				else if(T.level != initial(T.level))
					errors += "[path] changed [T.id]"
			qdel(part)
	qdel(broker)
	if(length(unlisted))
		errors += "Missing [jointext(unlisted, ", ")]"
#ifdef UNIT_TEST
	for(var/path in subtypesof(/obj/random/loot/archeotech))
		GLOB.unit_test_last_obj_random_creation = null
		new path(site)
		var/obj/item/rnd/archeotech/part = GLOB.unit_test_last_obj_random_creation
		if(!istype(part))
			errors += "[path] dropped no part"
			continue
		var/obj/random/loot/archeotech/cache = path
		var/family = initial(cache.family)
		if(family && !(part.type in archeotech_parts(family)))
			errors += "[path] dropped [part.type]"
		if(ispath(path, /obj/random/loot/archeotech/vault))
			if(part.analysis_limit < 12)
				errors += "[path] dropped tier [part.analysis_limit]"
		else if(part.analysis_limit > (ispath(path, /obj/random/loot/archeotech/specialist) ? 14 : 10))
			errors += "[path] dropped tier [part.analysis_limit]"
		qdel(part)
#endif
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Salvage checked.")
	return TRUE

/datum/unit_test/forge_research
	name = "EQUIPMENT - Forge research, archives and disks"

/datum/unit_test/forge_research/start_test()
	var/list/errors = list()
	var/datum/research/R = new
	var/datum/tech/materials/M = locate() in R.known_tech
	var/datum/tech/combat/C = locate() in R.known_tech
	var/datum/design/item/imperial/armour/relic/relic = locate() in R.possible_designs
	R.AddDesign2Known(relic)
	if(relic in R.known_designs)
		errors += "Relic blueprint bypassed research"
	for(var/level in list(7, 8, 11, 12, 15, 16))
		M.level = level
		var/list/levels = list()
		R.record_research(levels)
		var/expected = level < 8 ? null : (level < 12 ? 2 : (level < 16 ? 3 : 4))
		if(levels[TECH_MATERIAL] != expected || levels[TECH_COMBAT])
			errors += "Archive at [level] gave [json_encode(levels)]"
	var/list/archive = list()
	R.record_research(archive)
	M.level = 8
	R.record_research(archive)
	M.level = 1
	R.restore_research(archive)
	if(M.level != 4 || C.level != 1)
		errors += "Restored Materials [M.level], Combat [C.level]"
	archive.Cut()
	R.record_research(archive)
	if(length(archive))
		errors += "Inherited levels renewed themselves"
	var/obj/item/disk/tech_disk/disk = new(get_safe_turf())
	if(R.import_disk(disk))
		errors += "Imported a blank disk"
	disk.stored = M.disk_snapshot()
	M.level = 9
	R.import_disk(disk)
	if(disk.stored.level != 4 || M.level != 9 || C.level != 1)
		errors += "Disk changed or lowered local research"
	disk.stored.level = 30
	R.import_disk(disk)
	if(M.level != RESEARCH_MAX_LEVEL || C.level != 1)
		errors += "Import gave Materials [M.level], Combat [C.level]"
	qdel(disk)
	for(var/datum/tech/T in R.known_tech)
		T.level = 30
	M.level = RESEARCH_MAX_LEVEL - 1
	R.RefreshResearch()
	if(C.level != RESEARCH_MAX_LEVEL || (relic in R.known_designs))
		errors += "Level cap or relic threshold failed"
	M.level = RESEARCH_MAX_LEVEL
	R.RefreshResearch()
	for(var/datum/design/D in R.possible_designs)
		if(!D.protolathe_pattern())
			continue
		if(!(D in R.known_designs))
			errors += "[D.id] unavailable at maximum research"
		for(var/id in D.req_tech)
			var/datum/tech/branch
			for(var/datum/tech/T in R.known_tech)
				if(T.id == id)
					branch = T
					break
			if(!branch || D.req_tech[id] < 1)
				errors += "[D.id] invalid [id] requirement"
				continue
			branch.level = D.req_tech[id] - 1
			if(R.DesignHasReqs(D))
				errors += "[D.id] unlocked with [id] at [branch.level]"
			branch.level = RESEARCH_MAX_LEVEL
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Research checked.")
	return TRUE

/datum/unit_test/augmetic_patterns
	name = "Augmetic weapon fabrication and deployment"

/datum/unit_test/augmetic_patterns/start_test()
	var/list/errors = list()
	var/list/expected = subtypesof(/obj/item/organ/internal/augment/active/item/weapon)
	expected += list(
		/obj/item/organ/internal/augment/active/item/injector,
		/obj/item/organ/internal/augment/active/item/armblade,
		/obj/item/organ/internal/augment/active/item/wrist_blade,
		/obj/item/organ/internal/augment/active/item/wolverine,
		/obj/item/organ/internal/augment/active/item/powerfist,
		/obj/item/organ/internal/augment/active/item/popout_shotgun,
		/obj/item/organ/internal/augment/active/las_emitter,
		/obj/item/organ/internal/augment/active/las_emitter/datasmith
	)
	var/turf/site = get_safe_turf()
	var/list/stock = protolathe_materials()
	var/datum/research/R = new
	for(var/datum/tech/T in R.known_tech)
		T.level = T.id == TECH_BIO ? 6 : RESEARCH_MAX_LEVEL
	R.RefreshResearch()
	for(var/datum/design/item/imperial/augment/weapon/D in R.known_designs)
		if(D.build_path)
			errors += "[D.id] unlocked at Biology 6"
	for(var/datum/tech/T in R.known_tech)
		T.level = RESEARCH_MAX_LEVEL
	R.RefreshResearch()
	for(var/datum/design/item/imperial/augment/weapon/D in R.known_designs)
		if(!D.build_path)
			continue
		if(!(D.build_path in expected) || !D.difficult_print || !D.protolathe_pattern())
			errors += "[D.id] unexpected pattern"
		expected -= D.build_path
		for(var/material in D.materials)
			if(!(material in stock))
				errors += "[D.id] unsupported material [material]"
		var/obj/item/lathe_blank/B = D.print_pattern(site, null, 1)
		if(!istype(B) || B.pattern != D)
			errors += "[D.id] failed to print a blank"
			continue
		var/obj/item/organ/internal/augment/active/A = D.finish_product(site, null, B.efficiency, SKILL_MASTER)
		qdel(B)
		if(!istype(A, D.build_path))
			errors += "[D.id] incorrect product"
			continue
		var/mechanical = (A.type in list(/obj/item/organ/internal/augment/active/item/injector,
			/obj/item/organ/internal/augment/active/item/weapon/rotary, /obj/item/organ/internal/augment/active/item/weapon/forearm))
		var/mob/living/carbon/human/H = new(site, mechanical ? SPECIES_HUMAN : SPECIES_TECHPRIEST)
		var/obj/item/organ/external/arm = H.get_organ(BP_L_ARM)
		if(mechanical && (A.get_valid_parent_organ(H) || !A.surgery_configure(H, H, arm)))
			errors += "[D.id] accepted a flesh arm"
		arm.robotize(keep_organs = TRUE)
		var/obj/item/organ/external/parent = A.get_valid_parent_organ(H)
		if(!parent || A.surgery_configure(H, H, parent) || !A.replaced(H, parent, TRUE))
			errors += "[D.id] failed installation"
			qdel(A)
		else if(istype(A, /obj/item/organ/internal/augment/active/item))
			var/obj/item/organ/internal/augment/active/item/I = A
			var/obj/item/gun/projectile/G = I.item
			if(istype(G) && (G.chambered || length(G.loaded) || length(G.ammo_magazine?.stored_ammo)))
				errors += "[D.id] issued ammunition"
			var/obj/item/gun/flamer/F = I.item
			if(istype(F) && F.fuel)
				errors += "[D.id] issued fuel"
			var/obj/item/gun/mounted = I.item
			var/heavy = (I.type in list(/obj/item/organ/internal/augment/active/item/weapon/bolter,
				/obj/item/organ/internal/augment/active/item/weapon/flamer, /obj/item/organ/internal/augment/active/item/weapon/cannon,
				/obj/item/organ/internal/augment/active/item/weapon/plasma))
			if(heavy)
				if(I.deploy(FALSE) || mounted.special_check(H))
					errors += "[D.id] usable without power armour"
				H.equip_to_slot(new /obj/item/clothing/suit/armor/ancientpowerarmor(site), slot_wear_suit)
				H.update_power_armour()
				if(!mounted.has_armour_support(H))
					errors += "[D.id] refused active armour"
			if(!I.item || I.item.canremove || !I.deploy(FALSE) || !H.IsHolding(I.item))
				errors += "[D.id] deployment"
			if(heavy)
				H.drop_from_inventory(H.wear_suit)
				H.update_power_armour()
				if(mounted.special_check(H))
					errors += "[D.id] fired after armour removal"
			if(!I.retract(FALSE) || I.item?.loc != I)
				errors += "[D.id] deployment or retraction"
		qdel(H)
	qdel(R)
	var/obj/item/organ/internal/augment/active/item/popout_shotgun/issued = new(site)
	var/obj/item/gun/projectile/shotgun/popout/shotgun = issued.item
	if(length(shotgun.loaded) != 1)
		errors += "Ordinary shotgun implant lost its shell"
	qdel(issued)
	if(length(expected))
		errors += "Missing [jointext(expected, ", ")]"
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Weapons checked.")
	return TRUE

/datum/unit_test/imperial_arsenal
	name = "EQUIPMENT - Imperial and xenos weapons"

/datum/unit_test/imperial_arsenal/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/list/gear = list(
		/obj/item/melee/baton/shockmaul,
		/obj/item/gun/energy/lasgun/laspistol/digital,
		/obj/item/gun/energy/lasgun/laspistol/striker,
		/obj/item/gun/energy/lasgun/laspistol/striker/heavy,
		/obj/item/gun/energy/lasercannon/augmetic,
		/obj/item/gun/energy/plasma/pistol/augmetic,
		/obj/item/gun/energy/plasma/augmetic,
		/obj/item/gun/energy/augmetic_toxin,
		/obj/item/gun/energy/thallax,
		/obj/item/gun/flamer/astartes/mounted,
		/obj/item/gun/projectile/automatic/boltrifle/belt/mounted,
		/obj/item/melee/energy/powersword/mounted,
		/obj/item/melee/digital_blade,
		/obj/item/mortar_launcher,
		/obj/item/mortar_launcher/chaos,
		/obj/item/mortar_launcher/basilisk,
		/obj/item/mortar_shell,
		/obj/item/mortar_shell/flare,
		/obj/item/mortar_shell/flare/blue,
		/obj/item/mortar_shell/arty,
		/obj/item/mortar_shell/incendiary,
		/obj/item/mortar_shell/gas,
		/obj/item/mortar_shell/smoke,
		/obj/item/melee/baton/shockmaul/loaded,
		/obj/item/melee/classic_baton/trench_club,
		/obj/item/melee/baton/overseer,
		/obj/item/melee/crozius,
		/obj/item/material/twohanded/ravenor/axe/thunderhammer/daemonhammer,
		/obj/item/material/twohanded/ravenor/knife/catachan/giant,
		/obj/item/material/twohanded/ravenor/knife/glaive/ritual,
		/obj/item/material/twohanded/ravenor/axe/bardiche/beast,
		/obj/item/material/twohanded/ravenor/sword/chopper/skinless,
		/obj/item/material/twohanded/ravenor/sword/chopper/heavy/slayer,
		/obj/item/material/twohanded/ravenor/sword/longsword,
		/obj/item/material/twohanded/ravenor/chainsword/messina,
		/obj/item/melee/mindshatter,
		/obj/item/melee/tyranid,
		/obj/item/melee/tyranid/stinger,
		/obj/item/melee/tyranid/talons,
		/obj/item/melee/tyranid/crushing,
		/obj/item/melee/tyranid/venomous,
		/obj/item/material/twohanded/ravenor/chainsword/terra,
		/obj/item/material/twohanded/ravenor/sword/mysterious,
		/obj/item/gun/projectile/heavysniper/boltaction/imperial/lever,
		/obj/item/ammo_magazine/kroot,
		/obj/item/gun/projectile/heavysniper/boltaction/imperial/kroot,
		/obj/item/gun/projectile/shotgun/pump/accatran,
		/obj/item/gun/projectile/revolver/imperial/mervex,
		/obj/item/gun/projectile/revolver/imperial/messina,
		/obj/item/gun/projectile/revolver/imperial/heavy/penitent,
		/obj/item/gun/projectile/revolver/imperial/gavel,
		/obj/item/gun/projectile/revolver/imperial/villiers,
		/obj/item/gun/projectile/pistol/stub/messina,
		/obj/item/gun/projectile/pistol/stub/messina/broomhandle,
		/obj/item/gun/projectile/pistol/stub/messina/broomhandle/genmessor,
		/obj/item/gun/projectile/pistol/stub/talon/renegade,
		/obj/item/ammo_magazine/astartes_sidearm,
		/obj/item/gun/projectile/pistol/bolt_pistol/astartes,
		/obj/item/gun/projectile/automatic/boltrifle/lockebolter/inferno,
		/obj/item/gun/projectile/automatic/machine_pistol/boscelot,
		/obj/item/gun/projectile/automatic/merc_smg/villiers,
		/obj/item/gun/projectile/automatic/autogun/soulburn,
		/obj/item/gun/projectile/automatic/autogun/messina,
		/obj/item/gun/projectile/automatic/autogun/stubber/valhallan,
		/obj/item/gun/projectile/automatic/autogun/stubber/villiers,
		/obj/item/gun/launcher/grenade/mezoa,
		/obj/item/gun/flamer/hand,
		/obj/item/ammo_magazine/shuriken,
		/obj/item/ammo_magazine/shuriken_pistol,
		/obj/item/gun/projectile/automatic/shuriken,
		/obj/item/gun/projectile/automatic/shuriken/pistol,
		/obj/item/gun/energy/lasgun/kantrael/veteran,
		/obj/item/gun/energy/lasgun/kantrael/masterwork,
		/obj/item/gun/energy/lasgun/lucius/veteran,
		/obj/item/gun/energy/lasgun/catachan/veteran,
		/obj/item/gun/energy/lasgun/laspistol/lord/artificer,
		/obj/item/gun/energy/plasma/pistol/astartes,
		/obj/item/gun/energy/plasma/cannon,
		/obj/item/gun/energy/gaussflayer,
		/obj/item/gun/energy/gaussflayer/blaster,
		/obj/item/gun/energy/gaussflayer/disintegrator,
		/obj/item/gun/energy/warp_lens,
		/obj/item/gun/energy/fleshborer,
		/obj/item/gun/energy/fleshborer/spike,
		/obj/item/gun/energy/fleshborer/venom
	)
	for(var/path in gear)
		var/obj/item/I = new path(site)
		I.update_icon()
		if(!(I.icon_state in icon_states(I.icon)))
			errors += "[path] missing [I.icon_state] in [I.icon]"
		if(istype(I, /obj/item/ammo_magazine))
			var/obj/item/ammo_magazine/M = I
			if(length(M.stored_ammo) != M.max_ammo || !M.accepts_round(M.stored_ammo[1]))
				errors += "[path] magazine contents"
		else
			for(var/slot in list(slot_l_hand_str, slot_r_hand_str))
				var/image/held = I.get_mob_overlay(H, slot)
				if(!held || !(held.icon_state in icon_states(held.icon)))
					errors += "[path] missing [slot] [held?.icon_state] in [held?.icon]"
		if(istype(I, /obj/item/gun/projectile))
			var/obj/item/gun/projectile/G = I
			if(!G.getAmmo())
				errors += "[path] empty on creation"
			if(G.ammo_magazine)
				var/obj/item/ammo_magazine/M = G.ammo_magazine
				var/obj/item/ammo_casing/C = M.stored_ammo[1]
				if(!istype(M, G.allowed_magazines) || C.caliber != G.caliber || !M.accepts_round(C))
					errors += "[path] incompatible [M.type] or [C.type]"
				if(istype(G, /obj/item/gun/projectile/automatic/shuriken))
					G.calibrated = TRUE
					G.jam_chance = 0
					var/obj/item/projectile/shot = G.consume_next_projectile()
					var/obj/item/ammo_casing/wafer = G.chambered
					G.finish_casing()
					if(!istype(shot, /obj/item/projectile/bullet/rifle/shuriken) || !QDELETED(wafer) || G.getAmmo() != M.max_ammo - 1)
						errors += "[path] failed to consume one wafer"
					qdel(shot)
				G.ammo_magazine = null
				G.update_icon()
				if(!(G.icon_state in icon_states(G.icon)))
					errors += "[path] unloaded [G.icon_state]"
				G.ammo_magazine = M
		if(istype(I, /obj/item/gun/energy))
			var/obj/item/gun/energy/E = I
			E.calibrated = TRUE
			var/obj/item/projectile/P = E.consume_next_projectile(H)
			if(!P)
				errors += "[path] no projectile"
			else
				qdel(P)
			E.power_supply.charge = 0
			E.update_icon()
			if(!(E.icon_state in icon_states(E.icon)))
				errors += "[path] depleted [E.icon_state]"
		qdel(I)
	var/obj/item/melee/baton/shockmaul/loaded/B = new(site)
	var/obj/item/storage/box/ammo/mortar/crate = new(site)
	var/list/rounds = list()
	for(var/obj/item/mortar_shell/round in crate)
		rounds[round.type]++
	if(length(crate.contents) != 6 || rounds[/obj/item/mortar_shell] != 2 || rounds[/obj/item/mortar_shell/smoke] != 2 || rounds[/obj/item/mortar_shell/flare] != 1 || rounds[/obj/item/mortar_shell/flare/blue] != 1)
		errors += "Mortar case [json_encode(rounds)]"
	var/obj/item/mortar_shell/spare = locate() in crate
	if(spare)
		crate.remove_from_storage(spare, site)
		if(!crate.can_be_inserted(spare, H, TRUE))
			errors += "Mortar case rejected its own shell"
		qdel(spare)
	qdel(crate)
	var/datum/trader/ship/ammoshop3/supplier = new
	supplier.tick()
	for(var/path in list(/obj/item/mortar_launcher, /obj/item/storage/box/ammo/mortar))
		if(!(path in supplier.trading_items) || !merchant_retail_price(path))
			errors += "Missing mortar stock [path]"
	qdel(supplier)
	var/datum/trader/ship/augment_broker/broker = new
	for(var/path in subtypesof(/obj/item/organ/internal/augment/active/item/weapon))
		var/obj/item/organ/internal/augment/active/item/weapon/A = new path(site)
		if(!(path in broker.possible_trading_items) || !merchant_retail_price(path) || A.item?.loc != A || A.item.canremove)
			errors += "Invalid weapon implant [path]"
		qdel(A)
	qdel(broker)
	var/mob/living/carbon/human/nid = new(site, SPECIES_PURESTRAIN)
	if(nid.can_grip_item(B) || !H.can_grip_item(B))
		errors += "Ordinary weapon grip"
	for(var/path in list(/obj/item/melee/tyranid, /obj/item/gun/energy/fleshborer))
		var/obj/item/bio = new path(site)
		if(H.put_in_active_hand(bio) || bio.mob_can_equip(H, slot_l_hand, TRUE) || !nid.put_in_active_hand(bio))
			errors += "Biomorph grip [path]"
		nid.drop_from_inventory(bio)
		qdel(bio)
	qdel(nid)
	var/obj/item/mortar_launcher/tube = new(site)
	var/obj/item/mortar_launcher/basilisk/heavy = new(site)
	var/obj/item/mortar_shell/HE = new(site)
	var/obj/item/mortar_shell/arty/shell = new(site)
	if(!tube.accepts_shell(HE) || tube.accepts_shell(shell) || heavy.accepts_shell(HE) || !heavy.accepts_shell(shell))
		errors += "Mortar shell compatibility"
	H.put_in_active_hand(HE)
	tube.use_tool(HE, H)
	if(tube.loaded != HE || HE.loc != tube || tube.accepts_shell(HE))
		errors += "Mortar loading"
	qdel(tube)
	qdel(heavy)
	qdel(shell)
	if(B.status || B.icon_state != "shockmaul" || B.bcell.charge != 20 * B.hitcost)
		errors += "Maul initial state [B.icon_state], charge [B.bcell?.charge]"
	var/mob/living/carbon/human/T = new(site, SPECIES_HUMAN)
	H.a_intent = I_DISARM
	B.apply_hit_effect(T, H, BP_CHEST)
	if(B.bcell.charge != 20 * B.hitcost)
		errors += "Inactive maul drained its cell"
	B.attack_self(H)
	B.apply_hit_effect(T, H, BP_CHEST)
	if(B.bcell.charge != 19 * B.hitcost || T.getBruteLoss())
		errors += "Shock contact left [B.bcell.charge] charge and [T.getBruteLoss()] brute"
	if(T.eye_blurry || !T.shock_blur)
		errors += "Maul left [T.eye_blurry] eye blur and [T.shock_blur] shock blur"
	qdel(T)
	if(B.icon_state != "shockmaul_active" || B.item_state != "shockmaul_on" || !B.deductcharge(B.bcell.charge) || B.status || B.item_state != "shockmaul_off")
		errors += "Maul activation or depletion"
	qdel(B)
	qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Equipment matched.")
	return TRUE

/datum/unit_test/equipment_quality
	name = "EQUIPMENT: Workmanship"

/datum/unit_test/equipment_quality/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/list/weights = list(list(100,0,0,0,0), list(20,80,0,0,0), list(10,30,60,0,0), list(5,15,30,50,0), list(0,5,15,30,50))
	for(var/grade = QUALITY_POOR to QUALITY_RELIC)
		var/list/counts = list(0,0,0,0,0)
		for(var/roll = 1 to 100)
			counts[spawn_quality(grade, roll)]++
		if(jointext(counts, ",") != jointext(weights[grade], ","))
			errors += "grade [grade] rolled [jointext(counts, ",")]"
	var/obj/item/gun/energy/lasgun/kantrael/L = new(site)
	var/obj/item/gun/energy/lasgun/hotshot/krieg/K = new(site)
	var/obj/item/gun/energy/lasgun/kantrael/masterwork/M = new(site)
	var/original = L.quality
	L.roll_equipment_quality()
	if(L.quality != original || !original || original > QUALITY_GOOD || L.default_quality != QUALITY_GOOD || K.default_quality != QUALITY_MASTERWORK || M.quality != QUALITY_MASTERWORK)
		errors += "Kantrael [original]/[L.quality], Krieg ceiling [K.default_quality], fixed [M.quality]"
	var/obj/item/gun/projectile/automatic/autogun/A = new(site)
	var/obj/item/projectile/P = new(site)
	P.damage = 40
	A.quality = QUALITY_RELIC
	A.apply_shot_quality(P)
	if(P.damage != 40 || abs(A.quality_handling(QUALITY_RECOIL) - 0.94) > 0.001)
		errors += "autogun damage [P.damage], kick [A.quality_handling(QUALITY_RECOIL)]"
	var/mob/living/carbon/human/shooter = new(site, SPECIES_HUMAN)
	shooter.skillset.skill_list[SKILL_VIGOR] = SKILL_TRAINED
	A.burst_accuracy = list(0, -2)
	A.dispersion = list(0, 2)
	A.quality = QUALITY_AVERAGE
	A.process_accuracy(P, shooter, site, 2, TRUE)
	var/baseline = P.hitchance_mod
	A.quality = QUALITY_MASTERWORK
	A.process_accuracy(P, shooter, site, 2, TRUE)
	if(abs(P.hitchance_mod - baseline - 0.28 * A.accuracy_power) > 0.001 || abs(P.dispersion - 1.92) > 0.001)
		errors += "burst [baseline] to [P.hitchance_mod], spread [P.dispersion]"
	qdel(shooter)
	var/obj/item/gun/projectile/shotgun/pump/pump = new(site)
	var/obj/item/gun/projectile/shotgun/doublebarrel/double = new(site)
	var/obj/item/gun/projectile/shotgun/pump/sawn/short_pump = new(site)
	var/obj/item/gun/projectile/shotgun/doublebarrel/sawn/empty/short_double = new(site)
	pump.quality = QUALITY_RELIC
	double.quality = QUALITY_MASTERWORK
	pump.transfer_sawn_state(short_pump)
	double.transfer_sawn_state(short_double)
	if(short_pump.quality != QUALITY_RELIC || short_double.quality != QUALITY_MASTERWORK)
		errors += "sawn pump [short_pump.quality], double [short_double.quality]"
	qdel(short_pump)
	qdel(short_double)
	qdel(double)
	var/obj/item/gun/projectile/ripper/ripper = new(site)
	var/obj/item/gun/projectile/revolver/imperial/gavel/gavel = new(site)
	for(var/obj/item/gun/G in list(pump, ripper, gavel))
		var/obj/item/projectile/bullet/pellet/shotgun/pellets = new(site)
		G.quality = QUALITY_GOOD
		G.apply_shot_quality(pellets)
		if(abs(pellets.spread_step - initial(pellets.spread_step) * 0.98) > 0.001 || G.quality_steps(QUALITY_ACCURACY) || !G.quality_steps(QUALITY_RECOIL))
			errors += "[G.type] spread [pellets.spread_step], profile [G.quality_profile]"
		qdel(pellets)
		qdel(G)
	M.apply_shot_quality(P)
	if(abs(P.damage - 40.4) > 0.001 || abs(M.melee_force(10) - 10.2) > 0.001 || M.accuracy != 0)
		errors += "Masterwork damage [P.damage], force [M.melee_force(10)], accuracy [M.accuracy]"
	var/obj/item/clothing/suit/armor/grim/S = new(site)
	var/obj/item/clothing/head/helmet/flak/H = new(site)
	var/obj/item/clothing/accessory/armor_plate/flak/plate = new(site)
	var/obj/item/clothing/under/U = new(site)
	if(plate.quality || U.quality || plate.quality_profile || U.quality_profile)
		errors += "plate [plate.quality] or uniform [U.quality]"
	var/list/excluded = list(
		/obj/item/clothing/suit/armor/grim/toggle/suit/black,
		/obj/item/clothing/suit/armor/grim/toggle/highvis,
		/obj/item/clothing/suit/armor/grim/toggle/labcoat,
		/obj/item/clothing/suit/armor/grim/storage/hazardvest,
		/obj/item/clothing/suit/armor/grim/storage/hooded/wintercoat,
		/obj/item/clothing/suit/armor/grim/bio_suit/general
	)
	for(var/path in excluded)
		var/obj/item/clothing/ordinary = new path(site)
		if(ordinary.quality || ordinary.quality_profile)
			errors += "[path] rolled [ordinary.quality]"
		qdel(ordinary)
	var/list/ceilings = list(
		/obj/item/clothing/suit/armor/grim/cadian = QUALITY_AVERAGE,
		/obj/item/clothing/suit/armor/grim/cadian/officer = QUALITY_GOOD,
		/obj/item/clothing/suit/armor/ancientpowerarmor = QUALITY_AVERAGE,
		/obj/item/clothing/head/helmet/pilgrimhelm/poweredhelm = QUALITY_AVERAGE,
		/obj/item/clothing/suit/armor/ancientpowerarmor/paladin = QUALITY_GOOD,
		/obj/item/clothing/head/helmet/pilgrimhelm/poweredhelm/paladin = QUALITY_GOOD,
		/obj/item/clothing/suit/armor/grim/hiver/leatherjacket = QUALITY_AVERAGE,
		/obj/item/clothing/suit/armor/grim/storage/vest = QUALITY_AVERAGE,
		/obj/item/clothing/suit/armor/grim/storage/hooded/mechanicus/bondsman = QUALITY_GOOD,
		/obj/item/clothing/suit/armor/grim/storage/hooded/skitarii = QUALITY_GOOD,
		/obj/item/clothing/suit/armor/grim/storage/hooded/stalker = QUALITY_GOOD,
		/obj/item/clothing/suit/armor/grim/storage/hooded/vanguard = QUALITY_GOOD,
		/obj/item/clothing/suit/armor/grim/storage/hooded/inqparmor = QUALITY_MASTERWORK,
		/obj/item/clothing/suit/armor/astartes/scout = QUALITY_GOOD,
		/obj/item/clothing/head/helmet/sisterofbattle/repentia = QUALITY_AVERAGE
	)
	for(var/path in ceilings)
		var/obj/item/clothing/gear = new path(site)
		if(gear.quality_profile != QUALITY_ARMOUR || !gear.quality || gear.quality > ceilings[path] || gear.default_quality != ceilings[path])
			errors += "[path] grade [gear.quality], ceiling [gear.default_quality] expected [ceilings[path]]"
		qdel(gear)
	var/obj/item/clothing/suit/armor/grim/agent/inquisitor/coat = new(site)
	coat.roll_equipment_quality()
	if(coat.quality != QUALITY_MASTERWORK)
		errors += "fixed coat [coat.quality]"
	qdel(coat)
	S.quality = QUALITY_RELIC
	var/datum/extension/armor/ablative/layer = new(S, S.armor, 1)
	for(var/hit = 1 to 3)
		layer.on_blocking(10, DAMAGE_BRUTE, DAMAGE_FLAG_BULLET, 0, 0.1)
		if(layer.get_value("bullet") != S.armor["bullet"] - hit + 0.3)
			errors += "ablative hit [hit] rating [layer.get_value("bullet")]"
	qdel(layer)
	for(var/obj/item/clothing/C in list(S, H))
		var/datum/extension/armor/armour = get_extension(C, /datum/extension/armor)
		for(var/grade = QUALITY_POOR to QUALITY_RELIC)
			C.quality = grade
			for(var/key in C.armor)
				var/expected = C.armor[key]
				if(expected && (key in list("melee", "bullet", "laser", "energy")))
					expected += (grade - QUALITY_AVERAGE) * 0.1
				if(armour.get_value(key) != expected)
					errors += "[C.type] [grade] [key] [armour.get_value(key)] expected [expected]"
	var/datum/design/item/weapon/lasgun/pattern = new
	var/obj/item/gun/energy/lasgun/kantrael/crafted = pattern.finish_product(site, null, 1, SKILL_MASTER, 0, 76)
	if(!istype(crafted) || crafted.quality != QUALITY_MASTERWORK || crafted.default_quality != QUALITY_GOOD)
		errors += "finished Kantrael [crafted?.quality] ceiling [crafted?.default_quality]"
	qdel(crafted)
	var/list/finishing = list(
		list("10,55,35,0,0", "20,55,25,0,0", "30,55,15,0,0"),
		list("0,20,55,25,0", "0,30,55,15,0", "0,40,55,5,0"),
		list("0,10,40,45,5", "0,20,40,40,0", "0,30,40,30,0")
	)
	for(var/path in list(/datum/design/item/weapon/autogun_val, /datum/design/item/weapon/lasgun, /datum/design/item/weapon/lasgun_hotshot))
		var/datum/design/design = new path
		for(var/rank = SKILL_EXPERIENCED to SKILL_LEGEND)
			for(var/slips = 0 to 2)
				var/list/counts = list(0,0,0,0,0)
				for(var/roll = 1 to 100)
					counts[design.finished_quality(rank, slips, roll)]++
				if(jointext(counts, ",") != finishing[rank - SKILL_EXPERIENCED + 1][slips + 1])
					errors += "[path] rank [rank], slips [slips] rolled [jointext(counts, ",")]"
		qdel(design)
	for(var/obj/item/I in list(L, K, M, A, P, S, H, plate, U))
		qdel(I)
	qdel(pattern)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Grades verified.")

/datum/unit_test/skitarii_equipment
	name = "EQUIPMENT: Skitarii respirator and armour"

/datum/unit_test/skitarii_equipment/start_test()
	var/list/errors = list()
	var/mob/living/carbon/human/H = new(get_safe_turf(), SPECIES_HUMAN)
	var/obj/item/clothing/mask/gas/techpriest/skitarius/mask = new(H)
	H.equip_to_slot_if_possible(mask, slot_wear_mask)
	var/image/face = mask.get_mob_overlay(H, slot_wear_mask_str)
	if(H.wear_mask != mask || !mask.canremove || !(face.icon_state in icon_states(face.icon)))
		errors += "respirator [face.icon_state] on [face.icon]"
	for(var/path in list(/obj/item/clothing/suit/armor/grim/storage/hooded/skitarii, /obj/item/clothing/suit/armor/grim/storage/hooded/stalker, /obj/item/clothing/suit/armor/grim/storage/hooded/vanguard))
		var/obj/item/clothing/suit/armor/grim/storage/hooded/suit = new path(H)
		H.equip_to_slot_if_possible(suit, slot_wear_suit)
		suit.ToggleHood()
		if(!H.head || H.head != suit.hood || !(suit.icon_state in icon_states(suit.icon)))
			errors += "[path] raised [suit.icon_state], head [H.head]"
		suit.ToggleHood()
		if(H.head || suit.icon_state != initial(suit.icon_state) || !H.unEquip(suit))
			errors += "[path] lowered [suit.icon_state], head [H.head]"
		qdel(suit)
	qdel(H)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Checked.")
	return TRUE

/datum/unit_test/equipment_patterns
	name = "EQUIPMENT: Pattern and workmanship"

/datum/unit_test/equipment_patterns/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/list/pairs = list(
		list(/obj/item/clothing/suit/armor/grim/agent, /obj/item/clothing/suit/armor/grim/cadian/carapace),
		list(/obj/item/clothing/suit/armor/stormtrooper, /obj/item/clothing/suit/armor/kasrkin),
		list(/obj/item/clothing/suit/armor/stormtrooper, /obj/item/clothing/suit/armor/stormtrooper/scion),
		list(/obj/item/clothing/head/helmet/inquisition, /obj/item/clothing/head/helmet/flak/kasrkin),
		list(/obj/item/clothing/head/helmet/inquisition, /obj/item/clothing/head/helmet/flak/tempestus),
		list(/obj/item/clothing/head/helmet/inquisition/acolyte, /obj/item/clothing/head/helmet/flak/carapace),
		list(/obj/item/clothing/head/helmet/inquisition/shrouded, /obj/item/clothing/head/helmet/flak/carapace),
		list(/obj/item/clothing/head/helmet/inquisition/stealth, /obj/item/clothing/head/helmet/flak/carapace)
	)
	for(var/list/pair in pairs)
		var/upper = pair[1]
		var/lower = pair[2]
		var/obj/item/clothing/imperial = new upper(site)
		var/obj/item/clothing/guard = new lower(site)
		imperial.quality = QUALITY_POOR
		guard.quality = QUALITY_RELIC
		var/datum/extension/armor/first = get_extension(imperial, /datum/extension/armor)
		var/datum/extension/armor/second = get_extension(guard, /datum/extension/armor)
		for(var/key in list("bullet", "laser", "melee", "energy"))
			if(first.get_value(key) <= second.get_value(key))
				errors += "[upper] [key] [first.get_value(key)] vs [lower] [second.get_value(key)]"
		qdel(imperial)
		qdel(guard)
	var/obj/item/gun/energy/lasgun/hotshot/hotshot = new(site)
	var/obj/item/gun/energy/lasgun/lucius/lucius = new(site)
	hotshot.quality = QUALITY_POOR
	lucius.quality = QUALITY_RELIC
	var/obj/item/projectile/beam/lasgun/hotshot/overcharge/heavy = new(site)
	var/obj/item/projectile/beam/lasgun/lucius/overcharge/light = new(site)
	hotshot.apply_shot_quality(heavy)
	lucius.apply_shot_quality(light)
	if(abs(heavy.damage - 53.8) > 0.001 || abs(light.damage - 53.6) > 0.001 || hotshot.melee_force(21) <= lucius.melee_force(20))
		errors += "Poor hotshot [heavy.damage] vs Relic Lucius [light.damage]"
	qdel(heavy)
	qdel(light)
	qdel(hotshot)
	qdel(lucius)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Patterns preserved.")

/datum/unit_test/equipment_quality_paths
	name = "EQUIPMENT: Workmanship defaults and mounted weapons"

/datum/unit_test/equipment_quality_paths/start_test()
	var/list/errors = list()
	for(var/path in subtypesof(/obj/item))
		var/obj/item/I = path
		if(!initial(I.quality_profile))
			continue
		if(!valid_equipment_quality(initial(I.default_quality)) || (!isnull(initial(I.quality)) && !valid_equipment_quality(initial(I.quality))))
			errors += "[path] ceiling [initial(I.default_quality)], fixed [initial(I.quality)]"

	var/list/ceilings = list(
		/obj/item/gun/projectile/automatic/autogun = QUALITY_POOR,
		/obj/item/gun/projectile/automatic/autogun/a80 = QUALITY_AVERAGE,
		/obj/item/gun/projectile/automatic/autogun/stubber = QUALITY_AVERAGE,
		/obj/item/gun/energy/lasgun/kantrael = QUALITY_GOOD,
		/obj/item/gun/energy/lasgun/hotshot = QUALITY_MASTERWORK,
		/obj/item/material/twohanded/ravenor/chainsword/relic = QUALITY_RELIC,
		/obj/item/material/twohanded/ravenor/chainsword/eviscerator/consecrated = QUALITY_RELIC,
		/obj/item/material/twohanded/ravenor/sword/commisword/sabre = QUALITY_AVERAGE
	)
	for(var/path in ceilings)
		var/obj/item/I = path
		if(!initial(I.quality_profile) || !isnull(initial(I.quality)) || initial(I.default_quality) != ceilings[path])
			errors += "[path] expected ceiling [ceilings[path]], got [initial(I.default_quality)] with fixed [initial(I.quality)]"
	var/turf/site = get_safe_turf()
	for(var/path in list(/obj/item/gun/energy/lasgun/hotshot/masterwork, /obj/item/material/twohanded/ravenor/sword/commisword, /obj/item/material/twohanded/ravenor/sword/chopper/heavy/slayer))
		var/obj/item/I = new path(site)
		if(!I.quality_profile || initial(I.quality) != QUALITY_MASTERWORK || I.quality != QUALITY_MASTERWORK)
			errors += "[path] expected fixed Masterwork, got [I.quality]"
		qdel(I)

	var/obj/item/clothing/suit/armor/astartes/suit = new(site)
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	for(var/path in list(/obj/item/melee/chain/pcsword/narthecium/apot, /obj/item/melee/energy/powersword/claw/integrated/terminator, /obj/item/melee/energy/powersword/fist/integrated/terminator, /obj/item/gun/energy/integrated/stormbolter))
		var/obj/item/I = suit.integrated_weapon(path, H)
		if(!I.quality || suit.integrated_qualities?[path] != I.quality)
			errors += "[path] failed to store [I.quality]"
		qdel(I)
		// Relic cannot roll naturally on these weapons.
		LAZYSET(suit.integrated_qualities, path, QUALITY_RELIC)
		I = suit.integrated_weapon(path, H)
		if(I.quality != QUALITY_RELIC)
			errors += "[path] redeployed at [I.quality]"
		if(path == /obj/item/gun/energy/integrated/stormbolter && (I.quality_steps(QUALITY_RECOIL) != 3 || I.quality_steps(QUALITY_ACCURACY) != 3 || I.quality_steps(QUALITY_DAMAGE)))
			errors += "storm bolter profile [I.quality_profile]"
		qdel(I)
	qdel(suit)

	var/obj/item/gun/energy/lasgun/kantrael/G = new(site)
	for(var/invalid in list(0, 1.5, QUALITY_RELIC + 1, "Good"))
		G.quality = invalid
		if(G.quality_name() != "Unknown")
			errors += "accepted invalid grade [invalid]"
	G.quality = QUALITY_RELIC
	var/obj/item/cell/cell = G.power_supply
	cell.charge -= 10
	var/charge = cell.charge
	var/obj/machinery/sentry_frame/frame = new(site)
	frame.build_step = 3
	H.put_in_active_hand(G)
	frame.use_tool(G, H)
	frame.attack_hand(H)
	if(frame.build_step != 3 || G.loc != site || G.quality != QUALITY_RELIC)
		errors += "frame removal left [G] at [G.loc], grade [G.quality]"
	H.put_in_active_hand(G)
	frame.use_tool(G, H)
	if(frame.field_weapon != G || G.loc != frame)
		errors += "frame did not retain [G]"
		qdel(frame)
	else
		var/obj/machinery/field_turret/T = frame.finish_field_turret()
		if(T.weapon != G || G.loc != T || T.pack != cell)
			errors += "Sentry lost its weapon or pack."
		T.strip_mount()
		if(G.loc != site || G.quality != QUALITY_RELIC || cell.loc != site || cell.charge != charge)
			errors += "Sentry salvage returned [G.loc], grade [G.quality], charge [cell.charge] expected [charge]"
	qdel(H)
	qdel(G)

	var/obj/item/device/electronic_assembly/assembly = new(site)
	var/obj/item/integrated_circuit/manipulation/weapon_firing/circuit = new(assembly)
	circuit.assembly = assembly
	var/obj/item/gun/energy/incendiary_laser/laser = new(circuit)
	laser.quality = QUALITY_MASTERWORK
	circuit.installed_gun = laser
	var/obj/item/projectile/shot = circuit.shootAt(get_step(site, NORTH))
	if(!shot || !shot.damage || abs(shot.damage - initial(shot.damage) - 0.4) > 0.001 || abs(shot.hitchance_mod - initial(shot.hitchance_mod) - 0.2 * laser.accuracy_power) > 0.001)
		errors += "circuit shot damage [shot?.damage], accuracy [shot?.hitchance_mod]"
	qdel(shot)
	qdel(circuit)
	qdel(assembly)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Grades preserved.")

/datum/unit_test/weapon_handling
	name = "EQUIPMENT - Grip, movement and aiming"

/datum/unit_test/weapon_handling/start_test()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/target = new(get_step(site, EAST), SPECIES_HUMAN)
	var/obj/item/gun/energy/lasgun/kantrael/rifle = new(site)
	var/obj/item/gun/projectile/pistol/stub/pistol = new(site)
	var/obj/item/projectile/shot = new(site)
	H.zone_sel = new /obj/screen/zone_sel(null)
	H.zone_sel.selecting = BP_CHEST
	H.put_in_active_hand(rifle)
	var/basic = rifle.grip_penalty(H, SKILL_BASIC)
	var/pistol_penalty = pistol.grip_penalty(H, SKILL_BASIC)
	var/grip = pistol_penalty > 0 && pistol_penalty < basic && basic > rifle.grip_penalty(H, SKILL_MASTER)
	H.skillset.skill_list[SKILL_GUNS] = SKILL_TRAINED
	rifle.last_handled = world.time - 10 SECONDS
	H.last_successful_step = world.time - 10 SECONDS
	rifle.process_accuracy(shot, H, target, 1, TRUE)
	var/steady = shot.hitchance_mod
	H.last_successful_step = world.time
	rifle.process_accuracy(shot, H, target, 1, TRUE)
	var/moving = shot.hitchance_mod
	rifle.process_accuracy(shot, H, target, 1, FALSE)
	var/handling = steady > moving && moving > shot.hitchance_mod && shot.dispersion > 0
	H.aiming = new(H)
	H.aiming.aim_at(target, rifle)
	H.aiming.update_aiming()
	var/timed = !H.aiming.locked
	H.aiming.lock_time = world.time
	H.aiming.update_aiming()
	rifle.process_accuracy(shot, H, target, 1, TRUE)
	var/locked = H.aiming.locked && shot.hitchance_mod == moving + 2 * rifle.accuracy_power
	rifle.process_accuracy(shot, H, site, 1, TRUE)
	var/specific = shot.hitchance_mod == moving
	H.aiming.cancel_aiming(TRUE)
	rifle.burst_accuracy = list(-1, -3)
	rifle.dispersion = list(1, 2)
	var/recoil = TRUE
	for(var/guns in list(SKILL_BASIC, SKILL_MASTER))
		H.skillset.skill_list[SKILL_GUNS] = guns
		H.skillset.skill_list[SKILL_VIGOR] = SKILL_TRAINED
		rifle.recoil_until = 0
		rifle.process_accuracy(shot, H, target, 1, TRUE)
		var/first = shot.hitchance_mod
		for(var/rank in list(SKILL_BASIC, SKILL_TRAINED, SKILL_MASTER, SKILL_DEMIGOD))
			H.skillset.skill_list[SKILL_VIGOR] = rank
			rifle.recoil_until = 0
			rifle.process_accuracy(shot, H, target, 1, TRUE)
			if(shot.hitchance_mod != first || shot.dispersion != 1)
				recoil = FALSE
			rifle.recoil_until = world.time + 6
			rifle.process_accuracy(shot, H, target, 2, TRUE)
			var/scale = 1 - clamp((rank - SKILL_TRAINED) * 0.02, 0, 0.10)
			var/penalty = 4 * scale + (rank < SKILL_TRAINED ? 1 : 0)
			var/spread = 1 + scale + (rank < SKILL_TRAINED ? 0.5 : 0)
			if(abs(first - shot.hitchance_mod - penalty * rifle.accuracy_power) > 0.001 || abs(shot.dispersion - spread) > 0.001)
				recoil = FALSE
				fail("Guns [guns], Vigor [rank], first [first], follow-up [shot.hitchance_mod], spread [shot.dispersion]")
	qdel(shot)
	qdel(rifle)
	qdel(pistol)
	qdel(target)
	qdel(H)
	if(grip && handling && timed && locked && specific && recoil)
		pass("Aim bonus stayed on target.")
	else
		fail("Grip [grip], handling [handling], timed [timed], locked [locked], specific [specific], recoil [recoil].")
	return TRUE

/datum/unit_test/weapon_ammunition
	name = "EQUIPMENT - Ammunition and selectors"

/datum/unit_test/weapon_ammunition/start_test()
	var/turf/site = get_safe_turf()
	var/obj/item/gun/projectile/heavysniper/rifle = new(site)
	rifle.chambered = rifle.loaded[1]
	var/ammo = rifle.getAmmo() == 1
	var/obj/item/projectile/shot = rifle.chambered.expend()
	ammo = ammo && !rifle.getAmmo()
	qdel(shot)
	qdel(rifle)
	var/obj/item/gun/projectile/shotgun/magshot/shotgun = new(site)
	var/jam = shotgun.current_jam_chance() == shotgun.jam_chance + shotgun.calibration_penalty
	shotgun.calibrated = TRUE
	jam = jam && shotgun.current_jam_chance() == initial(shotgun.jam_chance)
	var/selector = islist(shotgun.dispersion) && shotgun.fire_delay == initial(shotgun.fire_delay)
	qdel(shotgun)
	var/obj/item/gun/energy/plasma/plasma = new(site)
	var/initial_cost = plasma.charge_cost
	plasma.switch_firemodes()
	plasma.power_supply.charge -= plasma.charge_cost
	var/before = plasma.power_supply.charge
	plasma.charge_tick = plasma.recharge_time - 1
	plasma.Process()
	var/recharge = plasma.power_supply.charge == before + initial_cost
	plasma.switch_firemodes()
	selector = selector && plasma.charge_cost == initial_cost && plasma.fire_delay == initial(plasma.fire_delay)
	qdel(plasma)
	if(ammo && jam && selector && recharge)
		pass("Recharge rate stayed fixed.")
	else
		fail("Rounds [ammo], jam [jam], selector [selector], recharge [recharge].")
	return TRUE

/datum/unit_test/rubber_slugs
	name = "EQUIPMENT - Rubber slugs"

/datum/unit_test/rubber_slugs/start_test()
	var/turf/site = get_safe_turf()
	var/list/errors = list()
	var/datum/design/item/weapon/ammunition/rounds/shot_rubber/rounds = new
	var/datum/design/item/weapon/ammunition/magazine/shot_rubber/pouch = new
	var/obj/item/ammo_magazine/handful/stack = rounds.finish_product(site, null, 1)
	var/obj/item/ammo_magazine/shotholder/rubber/holder = pouch.finish_product(site, null, 1)
	if(!(rounds.build_type & PROTOLATHE) || !(pouch.build_type & PROTOLATHE) || length(stack.stored_ammo) != 20 || length(holder.stored_ammo) || stack.transfer_rounds(holder) != 8)
		errors += "printed [length(stack.stored_ammo)] loose and [length(holder.stored_ammo)] held"
	var/datum/trader/ship/ammoshop/supplier = new
	if(!(holder.type in supplier.possible_trading_items) || !supplier.stock_remaining[holder.type] || !merchant_retail_price(holder.type))
		errors += "missing merchant supply"
	var/obj/item/ammo_casing/shotgun/rubber/C = stack.stored_ammo[1]
	var/obj/item/projectile/bullet/shotgun/rubber/P = C.BB
	if(!istype(P) || P.embed || P.rupture_artery || (P.damage_flags & DAMAGE_FLAG_SHARP) || !(P.damage_flags & DAMAGE_FLAG_BULLET) || P.armor_penetration > 10 || P.damage <= 30 || !P.agony)
		errors += "unexpected rubber slug impact"
	qdel(supplier)
	qdel(stack)
	qdel(holder)
	qdel(rounds)
	qdel(pouch)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Rubber slugs matched.")
	return TRUE

/datum/unit_test/forge_ammunition
	name = "EQUIPMENT - Lathe ammunition"

/datum/unit_test/forge_ammunition/start_test()
	var/turf/site = get_safe_turf()
	var/list/problems = list()
	for(var/path in subtypesof(/datum/design/item/weapon))
		var/datum/design/D = new path
		if(!D.build_path || !(D.build_type & PROTOLATHE))
			continue
		if(ispath(D.build_path, /obj/item/gun/projectile))
			var/obj/item/gun/projectile/G = D.finish_product(site, null, 1)
			if(G.getAmmo() || ((G.load_method & MAGAZINE) && (!G.ammo_magazine || G.caliber != G.ammo_magazine.caliber)))
				problems += "[D.id] printed with [G.getAmmo()] rounds or the wrong feed"
			qdel(G)
		else if(ispath(D.build_path, /obj/item/ammo_magazine))
			var/obj/item/ammo_magazine/M = D.finish_product(site, null, 1)
			if(length(M.stored_ammo) || !D.difficult_print)
				problems += "[D.id] has [length(M.stored_ammo)] rounds, difficult [D.difficult_print]"
			qdel(M)
		else if(ispath(D.build_path, /obj/item/ammo_casing))
			var/obj/item/ammo_magazine/handful/H = D.finish_product(site, null, 1)
			var/special = findtext(D.id, "_kp") || findtext(D.id, "_ms")
			var/expected = 20
			if(H.caliber == CALIBER_BOLT_PISTOL || H.caliber == CALIBER_BOLT || H.caliber == CALIBER_BOLT_ASTARTES || H.caliber == CALIBER_BOLT_HEAVY)
				expected = special ? 5 : 10
			else if(H.caliber == CALIBER_AUTOGUN || H.caliber == CALIBER_AUTOHEAVY)
				expected = 15
			if(H.max_ammo != expected || length(H.stored_ammo) != expected || H.ammo_type != D.build_path || D.print_time() != 2 * D.time)
				problems += "[D.id] expected [expected], got [length(H.stored_ammo)]/[H.max_ammo] [H.ammo_type]"
			var/obj/item/ammo_magazine/handful/top_up = new(site, H.ammo_type, 2)
			if(top_up.transfer_rounds(H) || H.transfer_rounds(top_up, 1) != 1 || top_up.transfer_rounds(H) != 1 || length(top_up.stored_ammo) != 2 || length(H.stored_ammo) != expected)
				problems += "[D.id] stack limit [expected], merged to [length(H.stored_ammo)] with [length(top_up.stored_ammo)] left"
			qdel(top_up)
			for(var/obj/item/ammo_casing/C in H.stored_ammo)
				if(!C.can_stack() || C.caliber != H.caliber || C.loc != H)
					problems += "[D.id] invalid casing [C.type]"
					break
				for(var/key in C.matter)
					if(C.matter[key] * expected > D.materials[key])
						problems += "[D.id] returns excess [key]"
			if(special)
				var/obj/item/lathe_blank/B = D.print_pattern(site, null, 1)
				if(!istype(B) || B.pattern != D || D.finish_skill != SKILL_DEVICES)
					problems += "[D.id] bypassed finishing"
				qdel(B)
			qdel(H)
	for(var/path in typesof(/obj/item/gun/projectile/automatic/boltrifle))
		var/obj/item/gun/projectile/automatic/boltrifle/G = new path(site)
		var/obj/item/ammo_magazine/M = G.ammo_magazine
		var/obj/item/ammo_casing/C = M.stored_ammo[1]
		if(!G.getAmmo() || !M.accepts_round(C) || C.caliber != G.caliber)
			problems += "[path] incompatible issued [C.type] in [M.type]"
		var/belt = istype(G, /obj/item/gun/projectile/automatic/boltrifle/belt)
		var/expected_caliber = ".95"
		var/expected_damage = 98
		if(istype(G, /obj/item/gun/projectile/automatic/boltrifle/lockebolter))
			expected_caliber = ".75"
			expected_damage = 85
		else if(belt && !istype(G, /obj/item/gun/projectile/automatic/boltrifle/belt/human))
			expected_caliber = "34mm"
			expected_damage = 111
		if(G.caliber != expected_caliber || C.BB?.damage != expected_damage)
			problems += "[path] issued [G.caliber] damage [C.BB?.damage], expected [expected_caliber] damage [expected_damage]"
		if(belt && (!istype(M, /obj/item/ammo_magazine/bolt_belt) || G.can_autofire || G.burst != 1 || length(G.firemodes) != 1 || G.fire_delay < 7))
			problems += "[path] belt [M.type], burst [G.burst], delay [G.fire_delay]"
		if(!belt)
			G.switch_firemodes()
			if(G.burst != 3)
				problems += "[path] lost burst"
			G.switch_firemodes()
			if(G.burst != 1)
				problems += "[path] lost semi-auto"
		qdel(G)
	var/obj/item/ammo_magazine/bolt_pistol_magazine/pistol = new(site, TRUE)
	var/obj/item/ammo_magazine/bolt_rifle_magazine/rifle = new(site, TRUE)
	var/obj/item/ammo_magazine/bolt_rifle_magazine_astartes/astartes = new(site)
	var/obj/item/ammo_magazine/handful/stack = new(site, /obj/item/ammo_casing/boltpistol, 10)
	var/obj/item/ammo_magazine/handful/part = new(site, stack.ammo_type)
	var/obj/item/ammo_magazine/handful/other = new(site, /obj/item/ammo_casing/boltpistol/ms, 5)
	var/obj/item/ammo_casing/marked = stack.stored_ammo[10]
	if(pistol.caliber != ".50" || rifle.caliber != ".75" || astartes.caliber != ".95" || length(astartes.stored_ammo) != 35 || rifle.accepts_round(astartes.stored_ammo[1]) || astartes.accepts_round(marked))
		problems += "Human and Astartes feeds [pistol.caliber], [astartes.caliber], [length(astartes.stored_ammo)] issued rounds"
	if(stack.transfer_rounds(rifle) || stack.transfer_rounds(other) || stack.transfer_rounds(part, 4) != 4 || part.transfer_rounds(stack) != 4)
		problems += "Feed or split mismatch"
	if(stack.transfer_rounds(pistol) != 8 || length(stack.stored_ammo) != 2 || marked.loc != pistol || !(marked in pistol.stored_ammo) || stack.transfer_rounds(pistol))
		problems += "Loaded [length(pistol.stored_ammo)], left [length(stack.stored_ammo)]"
	qdel(pistol)
	qdel(rifle)
	qdel(astartes)
	qdel(stack)
	qdel(other)
	if(!QDELETED(part))
		qdel(part)
	if(length(problems))
		fail(jointext(problems, ", "))
	else
		pass("Feeds and batches matched.")
	return TRUE

/datum/unit_test/spent_shrapnel
	name = "EQUIPMENT - Spent shrapnel"

/datum/unit_test/spent_shrapnel/start_test()
	var/obj/item/projectile/bullet/pellet/fragment/F = new(get_safe_turf())
	F.pellets = 1
	var/remaining = F.get_pellets(10)
	F.pellets = 0
	var/spent = F.get_pellets(0)
	qdel(F)
	if(remaining != 1 || spent)
		fail("Last fragment [remaining], spent cluster [spent].")
	else
		pass("Spent fragments stay spent.")
	return TRUE

/datum/unit_test/grenade_bundles
	name = "EQUIPMENT - Grenade bundles"

/datum/unit_test/grenade_bundles/start_test()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/obj/item/tape_roll/tape = new(site)
	var/list/errors = list()
	for(var/path in list(/obj/item/grenade/frag, /obj/item/grenade/frag/stick, /obj/item/grenade/frag/high_yield/krak))
		var/obj/item/grenade/frag/base = new path(site)
		var/limit = path == /obj/item/grenade/frag/high_yield/krak ? 2 : 3
		H.put_in_inactive_hand(base)
		H.put_in_active_hand(tape)
		var/before_wrap = tape.strips_left
		tape.resolve_attackby(base, H, list())
		tape.resolve_attackby(base, H, list())
		if(tape.strips_left != before_wrap - 1)
			errors += "[path] spent [before_wrap - tape.strips_left] strips"
		H.drop_item()
		var/dx = path == /obj/item/grenade/frag/stick ? 3 : 6
		var/list/wraps = icon_states('icons/map_project/port/krieg.dmi')
		base.ImmediateOverlayUpdate()
		var/first_wrap = "wrap_[initial(base.icon_state)]_1"
		var/image/binding = length(base.overlays) ? base.overlays[1] : null
		if(!(first_wrap in wraps) || binding?.icon_state != first_wrap)
			errors += "[path] missing initial wrap"
		for(var/count in 2 to limit + 1)
			var/obj/item/grenade/frag/extra = new path(site)
			H.put_in_active_hand(extra)
			extra.resolve_attackby(base, H, list())
			if(count > limit)
				if(QDELETED(extra) || base.bundle_count != limit)
					errors += "[path] exceeded its limit"
				qdel(extra)
			else
				base.ImmediateOverlayUpdate()
				var/list/offsets = list()
				var/wrapped = FALSE
				for(var/image/sprite as anything in base.overlays)
					if(sprite.icon_state == base.icon_state)
						offsets |= sprite.pixel_x
					if(sprite.icon_state == "wrap_[initial(base.icon_state)]_[count]" && (sprite.icon_state in wraps))
						wrapped = TRUE
				if(!wrapped || !(dx in offsets) || (count == 3 && !((-dx) in offsets)))
					errors += "[path] missing bundle sprites at [count]"
				var/factor = 1 + (count - 1) * 0.5
				if(!QDELETED(extra) || base.bundle_count != count || base.explosion_size != initial(base.explosion_size) * factor || base.num_fragments != round(initial(base.num_fragments) * factor, 1))
					errors += "[path] incorrect yield at [count]"
				if(base.throw_range >= initial(base.throw_range) || base.w_class <= initial(base.w_class))
					errors += "[path] missing handling penalty"
		qdel(base)
	qdel(tape)
	qdel(H)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Bundle limits enforced.")
	return TRUE

/datum/unit_test/timed_defence
	name = "EQUIPMENT - Timed defence"

/datum/unit_test/timed_defence/start_test()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/attacker = new(get_step(site, EAST), SPECIES_HUMAN)
	var/obj/item/blade = new(site)
	blade.base_parry_chance = 20
	H.a_intent = I_HURT
	var/base = blade.get_parry_chance(H, attacker)
	var/evasion = H.get_projectile_evasion()
	var/list/errors = list()
	if(!H.begin_timed_defence() || H.defence_until != world.time + 0.8 SECONDS || H.defence_ready != H.defence_until + 2 SECONDS)
		errors += "wrong defence window"
	var/parry = blade.get_parry_chance(H, attacker) - base
	var/dodge = round(5 * (H.get_projectile_evasion() - evasion))
	if(parry < 5 || parry > 8 || dodge < 3 || dodge > 6)
		errors += "parry [parry], evasion [dodge]"
	if(H.begin_timed_defence() || H.timed_parry != parry || H.timed_evasion != dodge)
		errors += "repeated activation rerolled defence"
	H.a_intent = I_HELP
	if(blade.get_parry_chance(H, attacker))
		errors += "parried on Help"
	H.a_intent = I_HURT
	blade.base_parry_chance = 0
	if(blade.get_parry_chance(H, attacker))
		errors += "parried without a weapon bonus"
	blade.base_parry_chance = 20
	H.deflect_shots = TRUE
	if(H.get_projectile_evasion() != evasion)
		errors += "deflection gained evasion"
	H.deflect_shots = FALSE
	H.defence_until = world.time
	if(blade.get_parry_chance(H, attacker) != base || H.get_projectile_evasion() != evasion)
		errors += "bonus persisted"
	if(H.begin_timed_defence())
		errors += "retry during cooldown"
	H.defence_ready = world.time + 1
	if(H.begin_timed_defence() || H.defence_ready != world.time + 1)
		errors += "press changed cooldown"
	H.defence_ready = world.time
	if(!H.begin_timed_defence() || H.defence_until != world.time + 0.8 SECONDS)
		errors += "failed to recover"
	qdel(blade)
	qdel(H)
	qdel(attacker)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Timing checked.")
	return TRUE

/datum/unit_test/weapon_defence
	name = "EQUIPMENT - Parrying and powerfist force"

/datum/unit_test/weapon_defence/start_test()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/attacker = new(get_step(site, EAST), SPECIES_HUMAN)
	var/obj/item/material/twohanded/ravenor/chainsword/sword = new(site)
	H.put_in_active_hand(sword)
	H.a_intent = I_HURT
	var/chance = sword.get_parry_chance(H, attacker)
	H.a_intent = I_DISARM
	var/parry = sword.wielded && chance > 0 && sword.get_parry_chance(H, attacker) == chance
	H.a_intent = I_GRAB
	parry = parry && sword.get_parry_chance(H, attacker) == chance
	H.a_intent = I_HELP
	parry = parry && !sword.get_parry_chance(H, attacker)
	var/obj/item/shield/energy/shield = new(site)
	H.set_dir(EAST)
	shield.base_block_chance = 100
	var/inactive = !shield.handle_shield(H, 5, null, attacker)
	var/obj/item/powerfist/prepared/fist = new(site)
	fist.pressure_setting = 50
	fist.update_force()
	var/peak = fist.force
	fist.pressure_setting = 30
	fist.update_force()
	var/full_force = fist.force
	fist.gas_loss()
	var/pressure = peak <= 48 && peak > full_force && fist.force < full_force && fist.force > 5
	qdel(fist)
	qdel(shield)
	qdel(sword)
	qdel(attacker)
	qdel(H)
	if(parry && inactive && pressure)
		pass("Parry chances agreed across combat intents.")
	else
		fail("Parry [parry], inactive [inactive], pressure [pressure] ([peak]/[full_force]).")
	return TRUE

/datum/unit_test/weapon_trajectory
	name = "EQUIPMENT - Angled projectiles"

/datum/unit_test/weapon_trajectory/start_test()
	var/turf/site = get_safe_turf()
	var/turf/aim = get_step(site, EAST)
	var/obj/item/projectile/shot = new(site)
	var/list/headings = list()
	for(var/angle = 0, angle < 360, angle += 15)
		shot.setup_trajectory(site, aim, 0, 0, angle)
		headings |= "[shot.trajectory.offset_x],[shot.trajectory.offset_y]"
	shot.setup_trajectory(site, aim, -1, 1)
	var/north = !shot.trajectory.offset_x && shot.trajectory.offset_y == world.icon_size
	qdel(shot)
	if(length(headings) == 24 && north)
		pass("Checked 24 burst directions.")
	else
		fail("Headings [length(headings)], shifted north [north].")
	return TRUE

/datum/unit_test/promethium
	name = "EQUIPMENT - Flamer feed and laser protection"

/datum/unit_test/promethium/start_test()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/obj/item/clothing/suit/promethium_tank/tank = new(site)
	H.equip_to_slot_if_possible(tank, slot_wear_suit)
	var/list/errors = list()
	for(var/path in typesof(/obj/item/gun/flamer))
		var/obj/item/gun/flamer/G = new path(site)
		H.put_in_active_hand(G)
		tank.fuel = G.fuel_cost
		G.fuel = G.fuel_cost
		var/obj/item/projectile/promethium/P = G.consume_next_projectile(H)
		if(!P || tank.fuel || G.fuel != G.fuel_cost)
			errors += "[path] failed to draw from the harness"
		qdel(P)
		P = G.consume_next_projectile(H)
		if(!P || G.fuel || G.consume_next_projectile(H))
			errors += "[path] reserve did not run dry"
		qdel(P)
		qdel(G)
	qdel(tank)
	var/obj/item/clothing/suit/promethium_tank/astartes/heavy = new(site)
	var/obj/item/clothing/suit/armor/grim/catachan/vest = new(site)
	H.equip_to_slot_if_possible(vest, slot_wear_suit)
	if(H.wear_suit != vest || heavy.mob_can_equip(H, slot_s_store, TRUE) || heavy.mob_can_equip(H, slot_belt, TRUE))
		errors += "heavy tank accepted an unpowered mount"
	qdel(vest)
	if(heavy.mob_can_equip(H, slot_wear_suit, TRUE))
		errors += "heavy tank accepted as outerwear"
	var/obj/item/clothing/suit/armor/astartes/plate = new(site)
	H.equip_to_slot_if_possible(plate, slot_wear_suit)
	H.equip_to_slot_if_possible(heavy, slot_s_store)
	var/obj/item/gun/flamer/astartes/burner = new(site)
	H.put_in_active_hand(burner)
	if(H.s_store != heavy || heavy.fuel != 24 || !(heavy in burner.feed_tanks(H)))
		errors += "heavy tank failed to connect to power armour"
	H.equip_to_slot_or_del(new /obj/item/clothing/under/cadian_uniform(site), slot_w_uniform)
	var/obj/item/clothing/suit/promethium_tank/belt = new(site)
	H.equip_to_slot_if_possible(belt, slot_belt)
	heavy.fuel = 1
	burner.fuel = 0
	var/obj/item/projectile/promethium/heavy/pulse = burner.consume_next_projectile(H)
	if(!pulse || heavy.fuel || belt.fuel != 11 || burner.fuel)
		errors += "failed to combine both tanks"
	qdel(pulse)
	belt.fuel = 1
	if(burner.draw_fuel(H, 2) || belt.fuel != 1 || burner.fuel)
		errors += "failed draw changed fuel"
	burner.fuel = 2
	if(!burner.draw_fuel(H, 2) || belt.fuel || burner.fuel != 1)
		errors += "reserve used before belt"
	qdel(burner)
	var/obj/item/projectile/promethium/jet = new(site)
	jet.scorch(H, 6)
	if(H.wear_suit != plate || H.on_fire || H.fire_stacks || H.getFireLoss())
		errors += "full block leaked heat"
	jet.scorch(H, 16)
	if(!H.on_fire || H.fire_stacks >= 1 || H.getFireLoss() <= 0)
		errors += "high pressure did not partially penetrate"
	qdel(H)

	var/mob/living/carbon/human/target = new(site, SPECIES_HUMAN)
	var/obj/item/shield/riot/riot = new(site)
	riot.base_block_chance = 100
	target.put_in_active_hand(riot)
	jet.starting = get_step(site, target.dir)
	jet.scorch(target, 16)
	if(target.fire_stacks != jet.ignition_stacks / 2)
		errors += "physical shield did not halve exposure"
	target.ExtinguishMob()
	qdel(riot)
	var/obj/item/shield/energy/field = new(site)
	field.active = TRUE
	field.base_block_chance = 100
	target.put_in_active_hand(field)
	var/before = target.getFireLoss()
	jet.scorch(target, 16)
	if(target.on_fire || target.getFireLoss() != before)
		errors += "energy shield leaked heat"
	field.active = FALSE
	jet.scorch(target, 16)
	if(target.fire_stacks != jet.ignition_stacks)
		errors += "inactive shield blocked heat"
	qdel(target)

	var/obj/item/reagent_containers/food/snacks/meat/slab = new(site)
	slab.reagents.add_reagent(/datum/reagent/water, 2)
	jet.burn_tile(site, list())
	if(QDELETED(slab))
		errors += "infantry jet cooked meat"
	var/obj/item/projectile/promethium/kitchen/cook = new(site)
	cook.burn_tile(site, list())
	var/obj/item/reagent_containers/food/snacks/plainsteak/charred/steak = locate() in site
	if(!QDELETED(slab) || !steak || steak.reagents.get_reagent_amount(/datum/reagent/nutriment/protein) != 1 || steak.reagents.get_reagent_amount(/datum/reagent/water) != 2)
		errors += "kitchen jet failed to char meat or lost additives"
	qdel(steak)
	qdel(cook)
	qdel(jet)

	var/mob/living/carbon/human/veteran = new(site, SPECIES_HUMAN)
	var/baseline = veteran.FireBurn(vsc.fire_firelevel_multiplier, 2500, ONE_ATMOSPHERE)
	veteran.GrantTrait(/singleton/trait/general/flame_veteran, TRAIT_LEVEL_EXISTS, /datum/job/guardsman)
	var/reduced = veteran.FireBurn(vsc.fire_firelevel_multiplier, 2500, ONE_ATMOSPHERE)
	if(!baseline || abs(reduced - baseline * 0.95) > 0.001)
		errors += "room fire resistance did not apply once"
	qdel(veteran)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Reserve used last.")
	return TRUE

/datum/unit_test/xv25
	name = "EQUIPMENT: XV25 stealth battlesuit"

/datum/unit_test/xv25/start_test()
	var/turf/site = get_safe_turf()
	var/list/errors = list()
	var/obj/xv25/S = new(site)
	var/mob/living/carbon/human/H = new(site, SPECIES_TAU)
	var/mob/living/carbon/human/other = new(site, SPECIES_HUMAN)
	H.equip_to_slot(new /obj/item/card/id/tauscoutship(site), slot_wear_id)
	other.equip_to_slot(new /obj/item/card/id/tauscoutship(site), slot_wear_id)
	var/base_strength = H.get_attribute(SKILL_STRENGTH)
	var/obj/item/xv25_weapon/burst/original = S.weapon
	var/obj/item/xv25_weapon/fusion/alternate = S.secondary
	var/obj/item/xv25_weapon/pod/F = new(site)
	var/obj/item/mech_equipment/light/L = new(site)
	if(istype(S, /mob/living/exosuit) || istype(F, /obj/item/mech_equipment) || istype(original, /obj/item/mech_equipment) || !istype(original) || !istype(alternate) || S.icon_state != "burst_fusion")
		errors += "invalid chassis or armament [S.type], [original?.type], [F.type]"
	if(S.can_enter(other) || !S.enter(H, TRUE))
		errors += "harness accepted a Human or refused a Tau"
	else
		if(S.remaining() != 30 MINUTES || H.loc != S || H.get_attribute(SKILL_STRENGTH) != base_strength || !istype(H.GetClickHandler(), /datum/click_handler/default/xv25))
			errors += "boarding, [S.remaining()] ticks, Strength [H.get_attribute(SKILL_STRENGTH)]"
		S.weapon.armed = TRUE
		S.toggle_controls()
		S.refresh_controls()
		var/obj/screen/xv25/header = S.controls[1]
		if(!S.controls_hidden || header.maptext || !S.weapon.armed)
			errors += "folded panel lost weapon state or retained text"
		S.toggle_controls()
		if(S.controls_hidden || !header.maptext || !S.weapon.armed)
			errors += "panel did not reopen armed"
		H.put_in_active_hand(F)
		if(S.swap_weapon(F, H, original) || S.can_service(other))
			errors += "occupied suit allowed servicing"
		S.toggle_field()
		if(S.invisibility != INVISIBILITY_LEVEL_TWO || S.field_until != world.time + 15 SECONDS)
			errors += "field failed [S.invisibility], [S.field_until - world.time] ticks"
		S.field_until = world.time
		S.Process()
		S.toggle_field()
		if(S.invisibility || S.field_ready != world.time + 30 SECONDS)
			errors += "field did not enter cooldown [S.field_ready - world.time]"
		S.powered_until -= 5 MINUTES
		S.eject()
		if(H.loc != site || S.battery.energy != 1500 || istype(H.GetClickHandler(), /datum/click_handler/default/xv25))
			errors += "ejection [H.loc], [S.battery.energy] Wh"
		if(!S.swap_weapon(F, H, original) || S.weapon != F || F.loc != S || original.loc != H || S.icon_state != "pod_fusion")
			errors += "primary pod exchange [S.weapon], [original.loc]"
		if(!S.swap_weapon(original, H, F) || S.weapon != original || S.icon_state != "burst_fusion")
			errors += "cannon exchange [S.weapon]"
		if(!S.swap_weapon(F, H, alternate) || S.secondary != F || S.weapon != original || S.icon_state != "burst_pod")
			errors += "secondary pod exchange [S.secondary]"
		F.ammo = 4
		if(!S.swap_weapon(alternate, H, F) || S.secondary != alternate || F.ammo != 4 || F.loc != H)
			errors += "secondary exchange [S.secondary], [F.ammo] missiles"
		H.drop_from_inventory(F)
		H.put_in_active_hand(L)
		if(S.swap_weapon(L, H, original))
			errors += "accepted mech equipment"
		H.drop_from_inventory(L)
		if(!S.enter(H, TRUE) || S.remaining() != 25 MINUTES)
			errors += "re-entry [S.remaining()] ticks"
		S.toggle_field()
		if(S.field_until)
			errors += "re-entry cleared cooldown"
		S.powered_until = world.time
		S.Process()
		if(S.pilot || S.battery.energy || S.can_enter(H))
			errors += "flat battery [S.battery.energy], [S.pilot]"
		var/obj/item/cell/device/high/xenos/C = new(site)
		S.battery.drain_cell(C)
		if(C.charge || S.battery.energy != C.maxcharge)
			errors += "cell transfer [C.charge], [S.battery.energy]"
		S.battery.energy = S.battery.energy_capacity - 1
		C.give(100)
		S.battery.drain_cell(C)
		if(C.charge || S.battery.energy != S.battery.energy_capacity)
			errors += "overfill [C.charge], [S.battery.energy]"
		qdel(C)
		S.battery.pull_lead(H, /obj/item/armour_plug/xv25)
		if(!S.battery.plug || S.battery.plug.lead_anchor() != S || S.can_enter(H))
			errors += "cable did not interlock"
		QDEL_NULL(S.battery.plug)
		S.enter(H, TRUE)
		S.field_ready = 0
		S.toggle_field()
		H.forceMove(site)
		if(S.pilot || S.invisibility || S.weapon.armed || S.secondary.armed || S.controls)
			errors += "forced exit left active controls or field"
		S.enter(H, TRUE)
		S.kill_health()
		if(H.loc != site || !QDELETED(S))
			errors += "hull destruction [H.loc]"
	qdel(H)
	qdel(other)
	qdel(L)
	qdel(F)
	qdel(S)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Systems checked.")

/datum/unit_test/xv25_locker
	name = "EQUIPMENT: XV25 locker"

/datum/unit_test/xv25_locker/start_test()
	var/turf/site = get_safe_turf()
	var/list/errors = list()
	var/obj/xv25/S = new(site)
	var/mob/living/carbon/human/H = new(site, SPECIES_TAU)
	var/obj/item/clothing/under/tau/uniform = new(site)
	H.equip_to_slot(uniform, slot_w_uniform)
	if(S.can_enter(H) || S.can_open_locker(H) || S.can_service(H))
		errors += "unlocked without ID"
	H.equip_to_slot(new /obj/item/card/id(site), slot_wear_id)
	if(S.can_enter(H) || S.can_open_locker(H) || S.can_service(H))
		errors += "ordinary ID accepted"
	var/obj/item/card/id/tauscoutship/card = new(site)
	H.equip_to_slot(card, slot_wear_id)
	var/obj/item/clothing/suit/armor/tau/plate = new(site)
	var/obj/item/gun/energy/tau/pulserifle/rifle = new(site)
	var/obj/item/clothing/accessory/armor_plate/bodyglove2/liner = new(site)
	H.equip_to_slot(plate, slot_wear_suit)
	if(H.wear_suit != plate || S.can_enter(H) || !S.can_open_locker(H))
		errors += "worn armour or locker check failed"
	H.drop_from_inventory(plate)
	uniform.attach_accessory(H, liner)
	if(S.can_enter(H))
		errors += "concealed armour accepted"
	uniform.remove_accessory(null, liner)
	var/list/kit = list(plate, rifle, new /obj/item/clothing/head/helmet/tau(site), new /obj/item/clothing/gloves/thick/swat/tau(site), new /obj/item/clothing/shoes/jackboots(site))
	for(var/obj/item/I in kit)
		if(istype(I, /obj/item/clothing) && !S.armoured_item(I))
			errors += "missed armour [I.type]"
		if(!S.locker.can_be_inserted(I, H, TRUE) || !S.locker.handle_item_insertion(I, TRUE))
			errors += "could not stow [I.type]"
	if(!S.enter(H, TRUE))
		errors += "unarmoured Tau denied"
	else
		if(S.can_open_locker(H) || S.locker.Adjacent(H) || S.locker.can_be_inserted(liner, H, TRUE))
			errors += "locker accessible from inside"
		if(plate.mob_can_equip(H, slot_wear_suit, TRUE) || uniform.can_attach_accessory(liner))
			errors += "armour allowed inside"
		H.equip_to_slot(plate, slot_wear_suit)
		if(H.wear_suit || plate.loc != S.locker)
			errors += "direct equip bypassed harness"
		H.drop_from_inventory(card)
		if(S.operational(H))
			errors += "controls remained active without ID"
		S.Process()
		if(S.pilot || S.can_open_locker(H) || S.locker.Adjacent(H))
			errors += "lock remained open after ID removal"
		H.put_in_active_hand(card)
		if(!S.can_open_locker(H) || !rifle.Adjacent(H))
			errors += "held Tau ID did not restore locker access"
	S.kill_health()
	for(var/obj/item/I in kit)
		if(I.loc != site || QDELETED(I))
			errors += "lost [I.type] with destroyed hull"
		qdel(I)
	qdel(liner)
	qdel(H)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Locker checked.")

/datum/unit_test/xv25_armour
	name = "EQUIPMENT: XV25 armour"

/datum/unit_test/xv25_armour/start_test()
	var/turf/site = get_safe_turf()
	var/list/errors = list()
	var/obj/xv25/S = new(site)
	var/mob/living/carbon/human/H = new(site, SPECIES_TAU)
	var/mob/living/simple_animal/passive/chicken/bird = new(site)
	var/obj/item/natural_weapon/beak/beak = new(bird)
	var/obj/item/projectile/bullet/bolt/bolt = new(site)
	var/obj/item/projectile/beam/lasgun/las = new(site)
	H.equip_to_slot(new /obj/item/card/id/tauscoutship(site), slot_wear_id)
	if(!S.enter(H, TRUE))
		errors += "could not board"
	else
		S.pilot_hit_chance = 100
		var/initial_damage = H.getBruteLoss() + H.getFireLoss()
		bird.a_intent = I_HURT
		beak.resolve_attackby(S, bird)
		S.attack_generic(bird, 50)
		S.damage_health(100, DAMAGE_BRUTE)
		S.ex_act(EX_ACT_LIGHT)
		S.bullet_act(las, BP_CHEST)
		bolt.armor_penetration = 0
		S.bullet_act(bolt, BP_CHEST)
		bolt.armor_penetration = ARMOR_BALLISTIC_CARAPACE - 1
		S.bullet_act(bolt, BP_CHEST)
		if(S.health_damaged() || H.getBruteLoss() + H.getFireLoss() != initial_damage)
			errors += "blocked hits caused [S.get_damage_value()] hull damage or wounded pilot"
		S.pilot_hit_chance = 0
		bolt.damage = 100
		var/list/expected = list(30, 40, 50, 60, 70, 80, 90, 100, 100)
		for(var/i = 1 to length(expected))
			bolt.armor_penetration = ARMOR_BALLISTIC_CARAPACE + i - 1
			S.bullet_act(bolt, BP_CHEST)
			if(S.get_damage_value() != expected[i] || H.getBruteLoss() != initial_damage)
				errors += "[bolt.armor_penetration] AP dealt [S.get_damage_value()] hull, [H.getBruteLoss()] brute"
			S.restore_health(S.get_damage_value())
		las.armor_penetration = ARMOR_LASER_CARAPACE + 2
		S.bullet_act(las, BP_CHEST)
		if(S.get_damage_value() != floor(las.damage * 0.5))
			errors += "laser dealt [S.get_damage_value()] hull"
		S.restore_health(S.get_damage_value())
		S.pilot_hit_chance = 100
		bolt.armor_penetration = ARMOR_BALLISTIC_CARAPACE
		bolt.damage = 40
		S.bullet_act(bolt, BP_CHEST)
		if(S.get_damage_value() != 12 || H.getBruteLoss() <= initial_damage)
			errors += "matching bolt dealt [S.get_damage_value()] hull, [H.getBruteLoss()] brute"
		S.restore_health(S.get_damage_value())
		S.pilot_hit_chance = 0
		bird.attack_armor_pen = ARMOR_MELEE_CARAPACE
		beak.resolve_attackby(S, bird)
		if(!S.health_damaged())
			errors += "piercing natural weapon blocked"
		S.restore_health(S.get_damage_value())
		S.ex_act(EX_ACT_HEAVY)
		if(S.get_current_health() != 160 || S.pilot != H)
			errors += "heavy blast left [S.get_current_health()] hull, pilot [S.pilot]"
		S.ex_act(EX_ACT_DEVASTATING)
		if(!QDELETED(S) || H.loc != site || H.stat == DEAD)
			errors += "blast destruction left [H] at [H.loc], stat [H.stat]"
	qdel(beak)
	qdel(bird)
	qdel(bolt)
	qdel(las)
	qdel(S)
	qdel(H)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Armour checked.")

/datum/unit_test/power_armour
	name = "EQUIPMENT - Powered armour"

/datum/unit_test/power_armour/start_test()
	var/turf/site = get_safe_turf()
	var/list/errors = list()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/base = H.grapple_multiplier("strength")
	var/base_load = H.load_multiplier
	var/base_strength = H.get_attribute(SKILL_STRENGTH)
	check_scrap_load(H, site, errors)
	var/list/reserve_minutes = list(
		/obj/item/clothing/suit/armor/tau = 60,
		/obj/item/clothing/suit/armor/tau/scout = 60,
		/obj/item/clothing/suit/armor/tau/breacher = 60,
		/obj/item/clothing/suit/armor/ancientpowerarmor = 10,
		/obj/item/clothing/suit/armor/ancientpowerarmor/paladin = 10,
		/obj/item/clothing/suit/armor/renegadepowerarmour = 20,
		/obj/item/clothing/suit/armor/renegadepowerarmour/militarum = 15,
		/obj/item/clothing/suit/armor/renegadepowerarmour/militarum/siege = 15,
		/obj/item/clothing/suit/armor/greypa = 40,
		/obj/item/clothing/suit/armor/astartes = 30
	)
	for(var/path in reserve_minutes)
		var/obj/item/clothing/suit/armor/test_suit = new path(site)
		var/resistance = H.grapple_multiplier("resistance")
		var/melee = H.physiology_multiplier("melee_damage")
		H.equip_to_slot(test_suit, slot_wear_suit)
		H.update_power_armour()
		if(!(/mob/living/carbon/human/proc/toggle_shot_deflection in H.verbs) || H.deflect_shots)
			errors += "[path] missing stance or guarding by default"
		H.toggle_shot_deflection()
		if(!H.deflect_shots)
			errors += "[path] failed to guard"
		if(!H.power_armour || H.get_attribute(SKILL_STRENGTH) != base_strength + H.power_armour.strength_points)
			errors += "[path] powered Strength [H.get_attribute(SKILL_STRENGTH)]"
		if(path == /obj/item/clothing/suit/armor/ancientpowerarmor/paladin)
			var/obj/item/clothing/head/helmet/pilgrimhelm/poweredhelm/paladin/helm = new(site)
			check_plate_pair(test_suit, helm, 14, 33, 30, 35, 450, errors)
			qdel(helm)
			if(length(test_suit.weapon_mounts) || H.armour_auspecs || H.power_armour?.recoil_resistance != 22)
				errors += "Paladin mounts [length(test_suit.weapon_mounts)], auspecs [H.armour_auspecs], recoil [H.power_armour?.recoil_resistance]"
			if(abs(H.grapple_multiplier("strength") - base * 1.18) > 0.001 || abs(H.grapple_multiplier("resistance") - resistance * 1.15) > 0.001 || abs(H.physiology_multiplier("melee_damage") - melee * 1.08) > 0.001 || abs(H.load_multiplier - base_load * 0.80) > 0.001)
				errors += "Paladin bonuses [json_encode(H.physiology_modifiers?["power_armour"])]"
		if(istype(test_suit, /obj/item/clothing/suit/armor/renegadepowerarmour/militarum))
			var/field = path == /obj/item/clothing/suit/armor/renegadepowerarmour/militarum
			var/helm_type = field ? /obj/item/clothing/head/helmet/pilgrimhelm/poweredhelm/militarum : /obj/item/clothing/head/helmet/pilgrimhelm/poweredhelm/militarum/siege
			var/obj/item/clothing/helmet = new helm_type(site)
			if(field)
				check_plate_pair(test_suit, helmet, 14, 34, 34, 45, 500, errors)
			else
				check_plate_pair(test_suit, helmet, 14, 36, 35, 55, 550, errors)
			qdel(helmet)
			if(field)
				if(length(test_suit.weapon_mounts) || !H.armour_auspecs || H.power_armour?.recoil_resistance != 25 || abs(H.sprint_delay_multiplier - 0.93) > 0.001 || abs(H.sprint_cost_multiplier - 0.85) > 0.001 || abs(H.load_multiplier - base_load * 0.85) > 0.001)
					errors += "Militarum sprint [H.sprint_delay_multiplier], cost [H.sprint_cost_multiplier], load [H.load_multiplier], recoil [H.power_armour?.recoil_resistance]"
				if(abs(H.grapple_multiplier("strength") - base * 1.20) > 0.001 || abs(H.grapple_multiplier("resistance") - resistance * 1.15) > 0.001 || abs(H.physiology_multiplier("melee_damage") - melee * 1.12) > 0.001)
					errors += "Militarum bonuses [json_encode(H.physiology_modifiers?["power_armour"])]"
			else
				if(length(test_suit.weapon_mounts) || !H.armour_auspecs || H.power_armour?.recoil_resistance != 30 || abs(H.sprint_delay_multiplier - 1.05) > 0.001 || abs(H.sprint_cost_multiplier - 0.95) > 0.001 || abs(H.load_multiplier - base_load * 0.90) > 0.001)
					errors += "Siege sprint [H.sprint_delay_multiplier], cost [H.sprint_cost_multiplier], load [H.load_multiplier], recoil [H.power_armour?.recoil_resistance]"
				if(abs(H.grapple_multiplier("strength") - base * 1.15) > 0.001 || abs(H.grapple_multiplier("resistance") - resistance * 1.15) > 0.001 || abs(H.physiology_multiplier("melee_damage") - melee * 1.10) > 0.001)
					errors += "Siege bonuses [json_encode(H.physiology_modifiers?["power_armour"])]"
			if(H.power_armour?.pack_type != /obj/item/storage/backpack/armour_battery/militarum/field)
				errors += "[path] requires [H.power_armour?.pack_type]"
			var/obj/item/storage/backpack/armour_battery/militarum/wrong = new(site)
			H.equip_to_slot(wrong, slot_back)
			if(H.armour_panel?.supply())
				errors += "[path] accepted [wrong.type]"
			H.drop_from_inventory(wrong)
			qdel(wrong)
		if(istype(test_suit, /obj/item/clothing/suit/armor/tau))
			if(H.power_armour?.recoil_resistance != 40 || H.armour_auspecs || H.get_attribute(SKILL_STRENGTH) != base_strength || H.physiology_multiplier("melee_damage") != melee)
				errors += "[path] unexpected servo bonuses [json_encode(H.physiology_modifiers?["power_armour"])]"
			var/obj/item/storage/backpack/tau/ordinary = new(site)
			H.equip_to_slot(ordinary, slot_back)
			if(H.armour_panel?.supply())
				errors += "[path] drew power from a field pack"
			H.drop_from_inventory(ordinary)
			qdel(ordinary)
		var/seconds = reserve_minutes[path] * 60
		if(H.armour_panel)
			var/pack_path = H.power_armour.pack_type
			var/obj/item/storage/backpack/pack = new pack_path(site)
			H.equip_to_slot(pack, slot_back)
			if(H.armour_panel.supply() != pack)
				errors += "[path] rejected [pack_path]"
			if(istype(pack, /obj/item/storage/backpack/armour_battery))
				var/obj/item/storage/backpack/armour_battery/battery = pack
				var/pack_seconds = (istype(test_suit, /obj/item/clothing/suit/armor/ancientpowerarmor) ? 32 : 45) * 60
				if(istype(test_suit, /obj/item/clothing/suit/armor/renegadepowerarmour/militarum))
					pack_seconds = 30 * 60
				if(battery.energy_capacity != pack_seconds)
					errors += "[battery.type] capacity [battery.energy_capacity], expected [pack_seconds]"
				H.armour_panel.last_draw = world.time - pack_seconds * 10
				H.armour_panel.Process()
				if(battery.energy || test_suit.reserve != seconds)
					errors += "[path] after [pack_seconds]s: battery [battery.energy], reserve [test_suit.reserve]"
			else
				var/obj/item/cell/standard/cell = new(pack)
				cell.charge = 0
				test_suit.reserve = 0
				test_suit.overclock = "Strength"
				H.update_power_armour()
				if(!H.power_armour || !pack.armour_reactor || pack.get_cell())
					errors += "[pack_path] failed to power an empty suit or exposed a cell"
				H.armour_panel.last_draw = world.time - 3 HOURS
				H.armour_panel.Process()
				if(!H.power_armour || test_suit.reserve != seconds || cell.charge)
					errors += "[path] reactor reserve [test_suit.reserve], stored cell [cell.charge]"
				test_suit.overclock = null
				qdel(cell)
			H.drop_from_inventory(pack)
			qdel(pack)
			H.armour_panel.last_draw = world.time - (seconds - 1) * 10
			H.armour_panel.Process()
			if(!H.power_armour || test_suit.reserve != 1)
				errors += "[path] reserve [test_suit.reserve] one second before cutoff"
			H.armour_panel.last_draw = world.time - 10
			H.armour_panel.Process()
			if(H.deflect_shots || (/mob/living/carbon/human/proc/toggle_shot_deflection in H.verbs))
				errors += "[path] guard remained after power loss"
			if(H.power_armour || test_suit.reserve || H.get_attribute(SKILL_STRENGTH) != base_strength)
				errors += "[path] still powered after [seconds] seconds"
		else
			errors += "[path] missing panel"
		H.drop_from_inventory(test_suit)
		if(H.get_attribute(SKILL_STRENGTH) != base_strength)
			errors += "[path] left Strength [H.get_attribute(SKILL_STRENGTH)]"
		qdel(test_suit)
	var/obj/item/clothing/suit/armor/ancientpowerarmor/S = new(site)
	var/obj/item/storage/backpack/armour_battery/B = new(site)
	H.equip_to_slot(S, slot_wear_suit)
	H.equip_to_slot(B, slot_back)
	if(!H.armour_panel || H.armour_auspecs || H.armour_panel.supply() != B || abs(H.grapple_multiplier("strength") - base*1.15) > 0.001 || abs(H.load_multiplier - base_load*0.7) > 0.001)
		errors += "Necromundan assistance: grip [H.grapple_multiplier("strength")], load [H.load_multiplier]"
	if(H.armour_panel)
		var/obj/item/melee/energy/armour_drill/D = S.weapon_mounts?["Right wrist"]
		if(!istype(D) || D.loc != S || S.loose_weapon || length(S.weapon_mounts) != 1)
			errors += "missing scrap drill"
		else
			var/obj/item/melee/energy/armour_fist/left = new(S)
			var/obj/item/melee/energy/shoulder = new(S)
			shoulder.pa_weapon = TRUE
			shoulder.shoulder_mount = TRUE
			shoulder.active_force = 10
			shoulder.active_icon = shoulder.icon_state
			if(S.fit_weapon(left, "Right wrist") || S.fit_weapon(left, "Shoulder") || !S.fit_weapon(left, "Left wrist"))
				errors += "wrist slot validation"
			if(S.loose_weapon)
				S.secure_weapon()
			if(S.fit_weapon(shoulder, "Left wrist") || !S.fit_weapon(shoulder, "Shoulder"))
				errors += "shoulder fitting"
			if(S.loose_weapon)
				S.secure_weapon()
			H.hand = null
			S.toggle_weapon(H, "Right wrist")
			if(H.get_active_hand() != D)
				errors += "first deployment selected the wrong hand"
			H.hotkey_drop()
			if(H.r_hand || D.loc != S || D.active)
				errors += "first drop left the drill out"
			S.toggle_weapon(H, "Right wrist")
			S.toggle_weapon(H, "Left wrist")
			S.toggle_weapon(H, "Shoulder")
			if(H.r_hand != D || H.l_hand != left || !D.active || !left.active || shoulder.active || H.get_active_hand() != left)
				errors += "dual deployment or blocked shoulder"
			H.armour_panel.last_draw = world.time - 10
			H.armour_panel.Process()
			if(B.energy != B.energy_capacity - 3)
				errors += "dual weapon draw [B.energy]"
			B.energy = B.energy_capacity
			H.hotkey_drop()
			if(H.l_hand || left.loc != S || left.active || H.r_hand != D || !D.active)
				errors += "left drop disturbed drill"
			S.toggle_weapon(H, "Shoulder")
			if(H.l_hand != shoulder || !shoulder.active || H.get_active_hand() != shoulder)
				errors += "shoulder did not use free hand"
			H.hotkey_drop()
			H.activate_hand("right")
			H.hotkey_drop()
			if(!H.HandsEmpty() || D.loc != S || D.active || shoulder.loc != S || shoulder.active || length(S.weapon_mounts) != 3)
				errors += "drop failed to stow weapons"
		S.overclock = "Speed"
		H.update_power_armour()
		H.armour_panel.last_draw = world.time - 10
		H.armour_panel.Process()
		if(B.energy != B.energy_capacity - 1.5 || abs(H.sprint_delay_multiplier - 0.85) > 0.001)
			errors += "speed draw [B.energy], sprint [H.sprint_delay_multiplier]"
		S.overclock = "Strength"
		H.update_power_armour()
		if(H.get_attribute(SKILL_STRENGTH) != base_strength + 2 || H.sprint_delay_multiplier != 1 || abs(H.grapple_multiplier("strength") - base*1.15*1.2) > 0.001)
			errors += "overclocks stacked or grip incorrect"
		H.armour_fault("joint", H.get_organ(BP_L_ARM), 5)
		H.armour_fault("joint", H.get_organ(BP_L_LEG), 5)
		if(H.get_attribute(SKILL_STRENGTH) != base_strength || H.movement_delay_multiplier != 1 || abs(H.sprint_delay_multiplier - 1.15) > 0.001 || abs(H.grapple_multiplier("strength") - base*1.15*1.2*0.85) > 0.001)
			errors += "joint faults: grip [H.grapple_multiplier("strength")], sprint [H.sprint_delay_multiplier]"
		S.arm_fault_until = S.leg_fault_until = world.time - 1
		S.toggle_weapon(H, "Right wrist")
		S.toggle_weapon(H, "Left wrist")
		B.energy = 0
		S.reserve = 1
		H.armour_panel.last_draw = world.time - 10
		H.armour_panel.Process()
		if(H.get_attribute(SKILL_STRENGTH) != base_strength || H.power_armour || !H.armour_panel || H.load_multiplier != base_load || H.grapple_multiplier("strength") != base || H.movement_delay_multiplier != 1)
			errors += "empty supply retained assistance or lost controls"
		if(!H.HandsEmpty() || D?.active || D?.loc != S)
			errors += "empty supply left mounted weapons deployed"
	var/obj/item/organ/external/arm = H.get_organ(BP_L_ARM)
	var/list/normal = H.modify_damage_by_armor(arm, 60, DAMAGE_BRUTE, DAMAGE_FLAG_BULLET, H, 20, TRUE)
	var/list/weak = H.modify_damage_by_armor(arm, 60, DAMAGE_BRUTE, DAMAGE_FLAG_BULLET, H, 20, TRUE, weak_layer = S)
	if(abs(weak[1] - normal[1] - 1) > 0.001)
		errors += "joint transmitted [weak[1]], plate [normal[1]]"
	if(resolve_armour_opening(SKILL_BASIC, FALSE, FALSE, 12) || resolve_armour_opening(SKILL_MASTER, FALSE, FALSE, 12) != "joint" || resolve_armour_opening(SKILL_MASTER, TRUE, FALSE, 6) != "visor" || resolve_armour_opening(SKILL_MASTER, TRUE, FALSE, 7) != "neck" || resolve_armour_opening(SKILL_MASTER, TRUE, TRUE, 13))
		errors += "skill or helmet boundaries"
	var/obj/item/clothing/head/helmet/astartes/ultramarine/helm = new(site)
	var/exposure = helm.powered_helmet_exposure
	if(resolve_armour_opening(SKILL_BASIC, exposure, TRUE, 1.5) != "aimed visor" || resolve_armour_opening(SKILL_BASIC, exposure, FALSE, 2) != "neck" || resolve_armour_opening(SKILL_BASIC, exposure, FALSE, 3) != "neck" || resolve_armour_opening(SKILL_BASIC, exposure, FALSE, 3.5))
		errors += "Astartes helmet exposure [exposure] should split 3% evenly at Basic"
	qdel(helm)
	H.drop_from_inventory(B)
	H.drop_from_inventory(S)
	if(H.armour_panel || H.armour_auspecs)
		errors += "controls retained after removal"
	qdel(B)
	var/obj/item/melee/energy/armour_drill/removed = S.weapon_mounts?["Right wrist"]
	if(removed)
		S.loose_weapon = removed
		S.attack_hand(H)
		if(removed.mount || !removed.canremove || !H.IsHolding(removed) || S.weapon_mounts?["Right wrist"] || length(S.weapon_mounts) != 2)
			errors += "removing the drill failed or disturbed another mount"
		H.drop_from_inventory(removed)
		qdel(removed)
	qdel(S)
	var/obj/item/clothing/suit/armor/astartes/A = new(site)
	var/obj/item/melee/energy/armour_fist/F = new(site)
	var/obj/item/weldingtool/W = new(site)
	W.welding = TRUE
	H.activate_hand("right")
	H.put_in_active_hand(F)
	F.mount_ready_until = world.time - 1
	A.use_tool(F, H)
	if(length(A.weapon_mounts))
		errors += "cold flange attached"
	F.use_tool(W, H)
	A.use_tool(F, H)
	A.attack_hand(H)
	if(F.mount || length(A.weapon_mounts) || F.loc != H)
		errors += "loose mount removal"
	F.use_tool(W, H)
	A.use_tool(F, H)
	A.use_tool(W, H)
	H.equip_to_slot(A, slot_wear_suit)
	A.toggle_weapon(H, F.mount_slot)
	if(H.r_hand != F || !F.active || A.loose_weapon || F.mount != A)
		errors += "deployment: [H.r_hand], active [F.active], slot [F.mount_slot]"
	H.drop_from_inventory(A)
	if(F.loc != A || H.r_hand == F || F.active)
		errors += "deployed weapon escaped suit"
	W.welding = FALSE
	qdel(W)
	qdel(A)
	qdel(H)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Servos and mounts verified.")
	return TRUE

/datum/unit_test/power_armour/proc/check_plate_pair(obj/item/clothing/suit/armor/S, obj/item/clothing/head/helm, melee, ballistic, laser, blast, durability, list/errors)
	if(S.armor["melee"] != melee || S.armor["bullet"] != ballistic || S.armor["laser"] != laser || S.armor["bomb"] != blast)
		errors += "[S.type] ratings [json_encode(S.armor)]"
	if(S.armor_durability() != durability || helm.armor_durability() != durability)
		errors += "[S.type] durability [S.armor_durability()]/[helm.armor_durability()], expected [durability]"
	for(var/key in list("melee", "bullet", "laser", "bomb", "energy", "bio", "rad"))
		if(helm.armor[key] != S.armor[key] - 1)
			errors += "[helm.type] [key] [helm.armor[key]] vs suit [S.armor[key]]"
	var/siege = istype(S, /obj/item/clothing/suit/armor/renegadepowerarmour/militarum/siege)
	var/joints = 0
	var/head_hits = 0
	for(var/i in 1 to 200)
		if(resolve_armour_opening(SKILL_TRAINED, 0, FALSE, i / 2, S.joint_coverage) == "joint")
			joints++
		if(resolve_armour_opening(SKILL_TRAINED, helm.powered_helmet_exposure, FALSE, i / 2, S.joint_coverage))
			head_hits++
	if(joints != (siege ? 12 : 16) || head_hits != 16)
		errors += "[S.type] joint rolls [joints]/200, helmet rolls [head_hits]/200"

/datum/unit_test/power_armour/proc/check_scrap_load(mob/living/carbon/human/H, turf/site, list/errors)
	var/obj/item/clothing/suit/armor/ancientpowerarmor/S = new(site)
	var/obj/item/clothing/head/helmet/pilgrimhelm/poweredhelm/helm = new(site)
	if(S.get_equip_delay(slot_wear_suit) != 5 SECONDS || S.get_equip_delay(slot_l_hand) != S.equip_delay)
		errors += "incorrect scrap donning time"
	check_plate_pair(S, helm, 13, 31, 32, 35, 360, errors)
	qdel(helm)

	var/obj/item/clothing/suit/armor/grim/cadian/flak = new(site)
	var/obj/item/storage/backpack/pack = new(site)
	var/obj/item/storage/ore/bag = new(site)
	var/obj/item/pickaxe/drill/tool = new(site)
	var/obj/item/storage/belt/utility/belt = new(site)
	H.equip_to_slot(pack, slot_back)
	var/bare = H.movement_delay(/singleton/move_intent/walk)
	var/bare_dex = H.get_attribute(SKILL_DEXTERITY)
	H.equip_to_slot(flak, slot_wear_suit)
	var/light = H.movement_delay(/singleton/move_intent/walk)
	var/light_run = H.movement_delay(/singleton/move_intent/run)
	var/count = DEFAULT_BACKPACK_STORAGE / BASE_STORAGE_COST(ITEM_SIZE_SMALL)
	for(var/i in 1 to count)
		var/obj/item/ore/iron/O = new(site)
		if(pack.can_be_inserted(O, H, TRUE))
			pack.handle_item_insertion(O, TRUE, TRUE)
		else
			errors += "pack refused ore [i]"
			qdel(O)
			break
	var/heavy = H.movement_delay(/singleton/move_intent/walk)
	var/heavy_run = H.movement_delay(/singleton/move_intent/run)
	H.set_attribute_modifier("haul_test", list(SKILL_STRENGTH = 2))
	if(H.movement_delay(/singleton/move_intent/walk) >= heavy || H.movement_delay(/singleton/move_intent/run) >= heavy_run)
		errors += "Strength did not reduce pack delay"
	H.remove_attribute_modifier("haul_test")
	if(pack.haul_weight != count || heavy <= light)
		errors += "pack [pack.haul_weight] for [count] ore, delay [light] to [heavy]"
	H.drop_from_inventory(flak)
	H.equip_to_slot(S, slot_wear_suit)
	var/loaded = H.movement_delay(/singleton/move_intent/walk)
	var/loaded_run = H.movement_delay(/singleton/move_intent/run)
	var/scrap_delay = 0.10 + (bare_dex - H.get_attribute(SKILL_DEXTERITY)) * 0.02
	if(abs((loaded - heavy) - (bare + scrap_delay - light)) > 0.001 || loaded_run >= heavy_run || H.power_armour?.recoil_resistance != 20)
		errors += "loaded scrap [loaded]/[loaded_run], flak [heavy]/[heavy_run], recoil [H.power_armour?.recoil_resistance]"
	S.servos_enabled = FALSE
	H.update_power_armour()
	if(H.movement_delay(/singleton/move_intent/walk) <= heavy)
		errors += "unpowered suit still beats flak"
	S.servos_enabled = TRUE
	H.update_power_armour()
	for(var/obj/item/ore/O in pack.contents.Copy())
		O.forceMove(bag)
	var/empty = H.movement_delay(/singleton/move_intent/walk)
	var/empty_run = H.movement_delay(/singleton/move_intent/run)
	if(abs(empty - bare - scrap_delay) > 0.001 || empty_run <= light_run || empty >= loaded || empty_run >= loaded_run)
		errors += "light scrap [empty]/[empty_run], flak [light]/[light_run], loaded [loaded]/[loaded_run]"
	H.equip_to_slot_if_possible(bag, slot_s_store)
	if(H.s_store != bag || abs(H.movement_delay(/singleton/move_intent/walk) - loaded) > 0.001)
		errors += "satchel in suit storage [H.s_store], weight [bag.haul_weight]"
	for(var/grade in list(/singleton/power_armour, /singleton/power_armour/relic, /singleton/power_armour/astartes, /singleton/power_armour/civilian))
		S.power_armour_grade = grade
		for(var/boost in list(null, "Strength", "Speed"))
			S.overclock = boost
			H.update_power_armour()
			var/walk = H.movement_delay(/singleton/move_intent/walk)
			if(H.physical_skill(TRUE) >= H.physical_skill(FALSE))
				errors += "[grade] [boost] failed to separate walking and running loads"
			var/expected = loaded - (grade == /singleton/power_armour/civilian ? 0 : 0.10)
			if(abs(walk - expected) > 0.001)
				errors += "[grade] [boost] walk [walk], expected [expected]"
	S.power_armour_grade = initial(S.power_armour_grade)
	S.overclock = null
	H.update_power_armour()
	H.drop_from_inventory(bag)
	bag.forceMove(pack)
	var/obj/item/ore/lump = locate() in bag
	if(lump)
		qdel(lump)
	if(pack.haul_weight != count - 1 || bag.haul_weight != count - 1)
		errors += "nested ore removal [pack.haul_weight]/[bag.haul_weight]"
	bag.forceMove(site)
	H.equip_to_slot_if_possible(tool, slot_s_store)
	var/with_tool = H.movement_delay(/singleton/move_intent/walk)
	H.equip_to_slot_if_possible(belt, slot_belt)
	var/obj/item/wrench/wrench = new(belt)
	if(H.s_store != tool || H.belt != belt || pack.haul_weight || with_tool <= empty || H.movement_delay(/singleton/move_intent/walk) <= with_tool)
		errors += "mining gear [H.s_store], belt [H.belt] load [belt.haul_weight], empty pack [pack.haul_weight]"
	qdel(wrench)
	if(belt.haul_weight)
		errors += "empty belt retained load [belt.haul_weight]"
	for(var/obj/item/I in list(tool, belt, S, pack))
		H.drop_from_inventory(I)
		qdel(I)
	qdel(flak)
	qdel(bag)

/datum/unit_test/laspack_compatibility
	name = "Standard laspack compatibility"

/datum/unit_test/laspack_compatibility/start_test()
	var/obj/item/cell/device/high/laspack/pack = new(get_safe_turf())
	var/list/errors = list()
	for(var/path in typesof(/obj/item/gun/energy/lasgun) + typesof(/obj/item/gun/energy/longlas))
		var/obj/item/gun/energy/G = new path(get_safe_turf())
		var/standard = !istype(G, /obj/item/gun/energy/lasgun/hotshot/volkite) && !istype(G, /obj/item/gun/energy/longlas/eldar)
		if(G.accepts_cell(pack) != standard || !G.accepts_cell(G.power_supply))
			errors += "[path] standard [G.accepts_cell(pack)], supplied [G.power_supply?.type]"
		qdel(G)
	qdel(pack)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Matched.")
	return TRUE

/datum/unit_test/biomancy_drains
	name = "Biomancy drains, saves and recovery"

/datum/unit_test/biomancy_drains/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/C = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/T = new(site, SPECIES_HUMAN)
	var/mob/living/simple_animal/hostile/daemon/hulk/D = new(site)
	C.mind = new("biomancy_test")
	C.mind.current = C
	C.psi = new(C)
	C.psi.disciplines = list(PSI_BIOMANCY)
	T.skillset.skill_list[SKILL_VIGOR] = SKILL_TRAINED
	T.skillset.skill_list[SKILL_STRENGTH] = SKILL_TRAINED
	var/singleton/psionic_power/focused/drain/life/L = GET_SINGLETON(/singleton/psionic_power/focused/drain/life)
	var/singleton/psionic_power/focused/drain/strength/S = GET_SINGLETON(/singleton/psionic_power/focused/drain/strength)
	var/list/glyphs = icon_states('icons/map_project/port/psyker_glyphs.dmi')
	var/list/penalties = list(2, 2, 3, 3, 4, 4, 4, 4, 4)
	for(var/singleton/psionic_power/focused/drain/spell in list(L, S))
		var/skill = spell == L ? SKILL_VIGOR : SKILL_STRENGTH
		var/other = spell == L ? SKILL_STRENGTH : SKILL_VIGOR
		C.psi.set_grade(PSI_RANK_DELTA)
		C.psi.select_mode(PSI_FETTERED)
		if(!spell.available_to(C.psi) || !(spell.bar_icon in glyphs) || L.bar_icon == S.bar_icon)
			errors += "[spell.name] Fettered access or glyph"
		C.psi.select_mode(PSI_UNFETTERED)
		if(!(spell in C.psi.get_powers_by_faculty(PSI_BIOMANCY)) || C.psi.power_cost(spell.cast_cost(C, T), spell) != 59 || spell.valid_target(C, C) || !spell.valid_target(C, D))
			errors += "[spell.name] registration, cost or targeting"
		T.full_prosthetic = TRUE
		if(spell.valid_target(C, T))
			errors += "[spell.name] accepted a synthetic"
		T.full_prosthetic = FALSE
		for(var/shortfall = 1 to length(penalties))
			spell.apply_effect(C, T, PSI_RANK_DELTA, 0, 13 - shortfall)
			if(T.get_attribute(skill) != 10 - penalties[shortfall] || T.get_attribute(other) != 10 || T.get_skill_value(skill) != SKILL_TRAINED)
				errors += "[spell.name] miss [shortfall] gave [T.get_attribute(skill)]"
			T.remove_attribute_modifier("biomancy_drain")

		for(var/grade = PSI_RANK_DELTA to PSI_RANK_MAX)
			C.psi.set_grade(grade)
			var/list/dcs = list(13, 14, 15, 17, 19)
			var/dc = dcs[grade - PSI_RANK_DELTA + 1]
			spell.apply_effect(C, T, grade, 0, 2)
			if(T.get_attribute(skill) != 6 - max(0, grade - PSI_RANK_BETA))
				errors += "[spell.name] maximum drain at [grade]"
			T.remove_attribute_modifier("biomancy_drain")
			spell.apply_effect(C, T, spell.effect_grade(C), 0, dc + 5)
			if(!spell.valid_target(C, T) || T.get_attribute(skill) != 10)
				errors += "[spell.name] failed a strong save at [grade]"
			spell.apply_effect(C, T, spell.effect_grade(C), 0, dc)
			if(T.get_attribute(skill) != 9)
				errors += "[spell.name] failed a tied save at [grade]"
			T.remove_attribute_modifier("biomancy_drain")
			spell.apply_effect(C, T, spell.effect_grade(C), 0, dc - 1)
			var/list/grant = T.attribute_modifiers?["biomancy_drain"]
			if(T.get_attribute(skill) != 8 || L.valid_target(C, T) || S.valid_target(C, T))
				errors += "[spell.name] drain or stacking at [grade]"
			var/datum/timer/expiry
			for(var/datum/timer/event in SStimer.queue)
				if(event.callback.target == T && event.callback.callable == TYPE_PROC_REF(/mob/living, recover_biomancy_drain) && event.callback.params[1] == grant)
					expiry = event
					break
			if(!expiry || expiry.wait != min(8, 5 + grade - PSI_RANK_DELTA) MINUTES)
				errors += "[spell.name] timer [expiry?.wait] at [grade]"
			if(expiry)
				deltimer(expiry)
				invoke(expiry.callback)
			if(T.get_attribute(skill) != 10 || T.next_biomancy_drain != world.time + 1 MINUTE || S.valid_target(C, T) || L.valid_target(C, T))
				errors += "[spell.name] recovery at [grade]"
			T.next_biomancy_drain = 0

		C.psi.set_grade(PSI_RANK_GAMMA)
		C.psi.select_mode(PSI_FETTERED)
		spell.apply_effect(C, T, spell.effect_grade(C), 0, 18)
		if(T.get_attribute(skill) != 10)
			errors += "[spell.name] Fettered Gamma"
		C.psi.select_mode(PSI_PUSH)
		spell.apply_effect(C, T, spell.effect_grade(C), 0, 13)
		if(T.get_attribute(skill) != 8 || spell.reuse_delay(C.psi) != 45 SECONDS || spell.perils_gain(C.psi) != 8)
			errors += "[spell.name] pushed Gamma"
		T.remove_attribute_modifier("biomancy_drain")
		C.psi.boost_grade = PSI_RANK_ALPHA
		C.psi.update()
		spell.apply_effect(C, T, spell.effect_grade(C), 0, 13)
		if(T.get_attribute(skill) != 7 || spell.effect_grade(C) != PSI_RANK_ALPHA)
			errors += "[spell.name] amplified Push"
		C.psi.reset()
		C.psi.select_mode(PSI_UNFETTERED)
		T.remove_attribute_modifier("biomancy_drain")

	var/singleton/psionic_power/focused/power = GET_SINGLETON(/singleton/psionic_power/focused/unnatural_strength)
	var/singleton/psionic_power/focused/endurance = GET_SINGLETON(/singleton/psionic_power/focused/endurance)
	var/list/strength_grants = list(2, 3, 4, 6, 8)
	for(var/steps = 0 to 4)
		power.apply_effect(C, T, PSI_RANK_DELTA + steps, 0)
		endurance.apply_effect(C, T, PSI_RANK_DELTA + steps, 0)
		if(T.get_attribute(SKILL_STRENGTH) != 10 + strength_grants[steps + 1] || T.get_attribute(SKILL_VIGOR) != 11 + steps)
			errors += "Biomancy grade [steps] gave [T.get_attribute(SKILL_STRENGTH)]/[T.get_attribute(SKILL_VIGOR)]"
	T.set_physiology_modifiers("psi_[power.type]", null)
	T.set_physiology_modifiers("psi_[endurance.type]", null)
	T.set_attribute_modifier("test", list(SKILL_STRENGTH = -8))
	S.apply_effect(C, T, PSI_RANK_ALPHA, 0, 2)
	if(T.get_attribute(SKILL_STRENGTH) != 1)
		errors += "Strength floor [T.get_attribute(SKILL_STRENGTH)]"
	var/list/first = T.attribute_modifiers?["biomancy_drain"]
	T.remove_attribute_modifier("biomancy_drain")
	T.set_attribute_modifier("test", list(SKILL_VIGOR = 2))
	S.apply_effect(C, T, PSI_RANK_DELTA, 0, 17)
	if(T.get_attribute(SKILL_STRENGTH) != 10)
		errors += "Vigor bonus did not save against Strength Drain"
	C.set_physiology_modifiers("test", list("warp_control" = 5))
	S.apply_effect(C, T, PSI_RANK_DELTA, 0, 17)
	C.set_physiology_modifiers("test", null)
	T.recover_biomancy_drain(first, "Strength")
	if(T.get_attribute(SKILL_STRENGTH) != 9 || T.get_attribute(SKILL_VIGOR) != 12 || T.next_biomancy_drain)
		errors += "stale recovery removed current effects"
	T.remove_attribute_modifier("biomancy_drain")
	for(var/path in list(/obj/item/metamagic_rod/empower, /obj/item/metamagic_rod/maximize))
		var/obj/item/metamagic_rod/rod = new path(site)
		C.put_in_active_hand(rod)
		rod.primed = TRUE
		for(var/singleton/psionic_power/focused/drain/spell in list(L, S))
			spell.resolve(C, T, PSI_RANK_DELTA)
			if(C.ready_metamagic_rod() != rod || rod.remaining(C))
				errors += "[spell.name] consumed [path]"
			T.remove_attribute_modifier("biomancy_drain")
		C.drop_from_inventory(rod)
		qdel(rod)
	var/datum/mind/M = C.mind
	C.mind = null
	M.current = null
	for(var/datum/subject in list(M, C, T, D))
		qdel(subject)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Drains matched.")
	return TRUE

/datum/unit_test/blank_casting
	name = "Blank proximity and cast strength"

/datum/unit_test/blank_casting/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/direction = site.x > 6 ? -1 : 1
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/B = new(site, SPECIES_HUMAN)
	var/blank = /singleton/trait/general/blank
	H.RevokeTrait(blank, "birth")
	B.GrantTrait(blank, TRAIT_LEVEL_EXISTS, "test")
	H.psi = new(H)
	H.psi.disciplines |= PSI_PYROMANCY
	H.psi.disciplines |= PSI_ELECTROMANCY
	H.psi.set_grade(PSI_RANK_ALPHA)
	var/singleton/psionic_power/focused/firebolt/bolt = GET_SINGLETON(/singleton/psionic_power/focused/firebolt)
	var/singleton/psionic_power/focused/field/lightning_jaunt/jaunt = GET_SINGLETON(/singleton/psionic_power/focused/field/lightning_jaunt)
	for(var/distance = 1 to 6)
		B.forceMove(locate(site.x + direction * distance, site.y, site.z))
		var/expected = distance <= 5 ? PSI_RANK_ALPHA - 4 : PSI_RANK_ALPHA
		if(H.blank_pressure() != 6 - distance || bolt.casting_grade(H.psi) != expected || H.psi.unlock_grade(PSI_PYROMANCY) != PSI_RANK_ALPHA)
			errors += "distance [distance], pressure [H.blank_pressure()], strength [bolt.casting_grade(H.psi)]"
		if(!jaunt.available_to(H.psi) || jaunt.cast_reach(H.psi) < 5 || jaunt.casting_grade(H.psi) < jaunt.min_rank)
			errors += "lost Lightning Jaunt at [distance]"
	B.forceMove(site)
	if(warp_interference(H, B, TRUE) != 75 || warp_interference(H, B, FALSE, TRUE))
		errors += "daemon or psychic interference"
	if(H.blank_blocks_power(B))
		errors += "Blank blocked a psychic cast"
	var/before = H.getHalLoss()
	H.psi.feel_blank_pressure()
	var/after = H.getHalLoss()
	H.psi.feel_blank_pressure()
	if(after <= before || H.getHalLoss() != after)
		errors += "pain [before] -> [after] -> [H.getHalLoss()]"
	qdel(B)
	qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Strength, access and pain matched.")
	return TRUE

/datum/unit_test/psyker_grades
	name = "PSI - Power, casting modes and amplification"

/datum/unit_test/psyker_grades/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	H.psi = new(H)
	H.psi.disciplines |= PSI_PYROMANCY
	var/base_health = H.maxhealth
	var/list/pools = list(75, 100, 135, 165, 200, 280, 380, 550, 800)
	var/list/rates = list(3, 4, 5, 6, 8, 12, 17, 27, 40)
	var/list/prices = list(100, 98, 95, 93, 90, 85, 80, 75, 70)
	for(var/grade = PSI_RANK_IOTA to PSI_RANK_MAX)
		var/index = grade - PSI_RANK_IOTA + 1
		H.psi.set_grade(grade)
		if(!psyker_grade_name(grade) || !psychic_range(grade) || H.max_warp_power != pools[index] || H.psyker_recovery_rate() != rates[index] || H.psi.power_cost(100) != prices[index])
			errors += "grade [grade] gave [H.max_warp_power], [H.psyker_recovery_rate()] and [H.psi.power_cost(100)]%"
		if(H.psi.select_mode(PSI_PUSH) != (grade >= PSI_RANK_DELTA))
			errors += "mode eligibility [grade]"
		if(grade >= PSI_RANK_DELTA)
			if(H.psi.unlock_grade() != min(PSI_RANK_MAX, grade + 1) || H.psi.cast_grade() != min(PSI_RANK_MAX, grade + 1))
				errors += "Push [grade]"
			H.psi.select_mode(PSI_FETTERED)
			if(H.psi.unlock_grade() != grade - 1 || H.psi.cast_grade() != grade - 1)
				errors += "Fettered [grade]"
			H.psi.select_mode(PSI_UNFETTERED)
	if(H.maxhealth <= base_health || H.incoming_damage_multiplier() >= 1)
		errors += "permanent Alpha Plus resilience"
	H.psi.disciplines |= PSI_TELEKINESIS
	H.psi.update()
	H.psi.suppressed = FALSE
	H.adjust_warp_power(H.max_warp_power)
	var/datum/extension/armor/psionic/ward = get_extension(H.psi, /datum/extension/armor)
	if(ward.get_blocked(DAMAGE_BRUTE, DAMAGE_FLAG_BULLET, 39, 111) != 1 || H.psi.armor_cost)
		errors += "Alpha Plus ward preview at [H.warp_power] Power with [H.psi.get_armour("bullet")] protection, cost [H.psi.armor_cost]"
	H.psi.armor_cost = 1100
	if(ward.get_blocked(DAMAGE_BRUTE, DAMAGE_FLAG_BULLET, 39, 111) >= 1)
		errors += "pending armour cost ignored"
	H.psi.armor_cost = 0
	H.psi.suppressed = TRUE
	if(ward.get_blocked(DAMAGE_BRUTE, DAMAGE_FLAG_BULLET, 39, 111))
		errors += "suppressed ward"
	H.psi.set_grade(PSI_RANK_DELTA)
	if(H.maxhealth != base_health || H.incoming_damage_multiplier() != 1)
		errors += "retained resilience"
	var/list/ceilings = list(
		/obj/item/clothing/head/helmet/space/psi_amp/advanced = PSI_RANK_GAMMA,
		/obj/item/clothing/head/helmet/space/psi_amp/advanced/exceptional = PSI_RANK_BETA,
		/obj/item/clothing/head/helmet/space/psi_amp/advanced/relic = PSI_RANK_ALPHA
	)
	for(var/path in ceilings)
		var/obj/item/clothing/head/helmet/space/psi_amp/helm = new path(site)
		H.equip_to_slot(helm, slot_head)
		for(var/grade = PSI_RANK_IOTA to PSI_RANK_MAX)
			H.psi.set_grade(grade)
			var/expected = grade < ceilings[path] ? grade + 1 : grade
			if(H.psi.cast_grade() != expected || H.psi.unlock_grade() != grade || H.personal_psi_grade() != grade || H.max_warp_power != pools[grade - PSI_RANK_IOTA + 1])
				errors += "[path] at [grade] cast [H.psi.cast_grade()] expected [expected]"
		H.psi.set_grade(PSI_RANK_DELTA)
		var/obj/item/material/twohanded/ritual_staff/plague/staff = new(site)
		H.put_in_active_hand(staff)
		if(H.psi.cast_grade(PSI_NURGLE) != PSI_RANK_GAMMA)
			errors += "stacked staff and helm"
		H.drop_from_inventory(staff)
		qdel(staff)
		H.drop_from_inventory(helm)
		qdel(helm)
		if(H.psi.cast_grade() != PSI_RANK_DELTA)
			errors += "amplification retained"
	H.psi.set_grade(PSI_RANK_GAMMA)
	H.psi.select_mode(PSI_PUSH)
	H.psi.boost_grade = PSI_RANK_ALPHA
	H.psi.update()
	if(H.psi.unlock_grade() != PSI_RANK_ALPHA || H.psi.cast_grade() != PSI_RANK_ALPHA || H.personal_psi_grade() != PSI_RANK_GAMMA)
		errors += "borrowed Alpha unlocked Alpha Plus"
	qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Grades matched.")
	return TRUE

/datum/unit_test/psyker_push
	name = "PSI - Push access and physical cost"

/datum/unit_test/psyker_push/start_test()
	var/list/errors = list()
	var/mob/living/carbon/human/H = new(get_safe_turf(), SPECIES_HUMAN)
	H.psi = new(H)
	H.psi.disciplines |= PSI_TELEPATHY
	H.psi.learning_grades[PSI_TELEPATHY] = PSI_RANK_DELTA
	H.psi.set_grade(PSI_RANK_DELTA)
	H.psi.suppressed = FALSE
	H.psi.ui.expanded = TRUE
	var/singleton/psionic_power/focused/field/mass_hold_person/mass = GET_SINGLETON(/singleton/psionic_power/focused/field/mass_hold_person)
	var/singleton/psionic_power/focused/hold_person/hold = GET_SINGLETON(/singleton/psionic_power/focused/hold_person)
	var/singleton/psionic_power/focused/dominate/dominate = GET_SINGLETON(/singleton/psionic_power/focused/dominate)
	var/blood = H.vessel.get_reagent_amount(/datum/reagent/blood)
	var/strength = H.get_attribute(SKILL_STRENGTH)
	H.adjust_warp_power(H.max_warp_power)
	if(mass.commit_cast(H, H))
		errors += "Delta cast Gamma without Push"
	H.psi.select_mode(PSI_PUSH)
	if(mass.available_to(H.psi) || dominate.available_to(H.psi))
		errors += "Push bypassed Telepathy learning"
	H.psi.boost_disciplines = list(PSI_TZEENTCH)
	H.psi.update()
	if((mass in H.psi.get_powers_by_faculty(PSI_TELEPATHY)) || !(mass in H.psi.get_powers_by_faculty(PSI_TZEENTCH)))
		errors += "Delta Push shared spell list"
	if(!hold.commit_cast(H, H) || H.getBruteLoss() || H.vessel.get_reagent_amount(/datum/reagent/blood) != blood)
		errors += "ordinary spell in Push"
	var/list/previous
	for(var/i = 1 to 2)
		H.adjust_warp_power(H.max_warp_power)
		H.psi.power_ready[mass.type] = 0
		if(!mass.commit_cast(H, H) || mass.commit_cast(H, H))
			errors += "cast or cooldown [i]"
		if(previous)
			mass.expire_attunement(H, "psi_push", previous)
		previous = H.physiology_modifiers?["psi_push"]
		if(H.get_attribute(SKILL_STRENGTH) != strength - 2 || H.movement_delay_multiplier != 1.2)
			errors += "cast [i] Strength [H.get_attribute(SKILL_STRENGTH)], delay [H.movement_delay_multiplier]"
		if(H.vessel.get_reagent_amount(/datum/reagent/blood) != blood - 30*i || !H.getBruteLoss())
			errors += "cast [i] blood [H.vessel.get_reagent_amount(/datum/reagent/blood)], brute [H.getBruteLoss()]"
	H.psi.select_mode(PSI_UNFETTERED)
	if((mass in H.psi.get_powers_by_faculty(PSI_TELEPATHY)) || H.get_attribute(SKILL_STRENGTH) != strength - 2)
		errors += "leaving Push changed weakness or retained access"
	mass.expire_attunement(H, "psi_push", previous)
	if(H.get_attribute(SKILL_STRENGTH) != strength || H.movement_delay_multiplier != 1)
		errors += "weakness persisted after expiry"
	qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Push matched.")
	return TRUE

/datum/unit_test/psyker_ambush
	name = "PSI - Marked attacks and penetrating wounds"

/datum/unit_test/psyker_ambush/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/caster = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/target = new(get_step(site, NORTH), SPECIES_ASTARTES)
	var/obj/item/organ/internal/brain/brain = target.internal_organs_by_name[BP_BRAIN]
	var/singleton/psionic_power/focused/crush/C = GET_SINGLETON(/singleton/psionic_power/focused/crush)
	var/singleton/psionic_power/focused/spontaneous_combustion/B = GET_SINGLETON(/singleton/psionic_power/focused/spontaneous_combustion)
	caster.psi = new(caster)
	caster.psi.disciplines |= list(PSI_TELEKINESIS, PSI_PYROMANCY)
	caster.psi.set_grade(PSI_RANK_ALPHA)
	caster.psi.suppressed = FALSE
	C.resolve_mark(caster, target, site, PSI_RANK_ALPHA, null, caster.psi, null)
	caster.psi.suppressed = TRUE
	B.resolve_mark(caster, target, get_turf(target), PSI_RANK_ALPHA, null, caster.psi, null)
	C.warp_trauma(target, PSI_RANK_DELTA, 100, 0.48)
	B.warp_trauma(target, PSI_RANK_ALPHA, 0, 0.65)
	if(brain.damage || target.getBruteLoss() || target.getFireLoss())
		errors += "evaded, interrupted or blocked hit wounded the target"
	C.warp_trauma(target, PSI_RANK_GAMMA, 20, 0.48)
	if(brain.damage != 9)
		errors += "Gamma trauma [brain.damage]"
	brain.damage = 0
	C.warp_trauma(target, PSI_RANK_ALPHA, 200, 0.48)
	if(abs(brain.damage / brain.max_damage - 0.48) > 0.001)
		errors += "Crush trauma [brain.damage]/[brain.max_damage]"
	B.warp_trauma(target, PSI_RANK_ALPHA, 200, 0.65)
	if(brain.damage != brain.max_damage)
		errors += "combined trauma [brain.damage]/[brain.max_damage]"
	qdel(target)
	qdel(caster)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Wounds matched.")
	return TRUE

/datum/unit_test/psyker_lessons
	name = "PSI - Taught grade milestones"

/datum/unit_test/psyker_lessons/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/teacher = new(site, SPECIES_HUMAN)
	var/datum/mind/master = new
	master.current = teacher
	teacher.mind = master
	teacher.psi = new(teacher)
	teacher.psi.disciplines = GLOB.imperial_disciplines.Copy()
	teacher.psi.set_grade(PSI_RANK_DELTA)
	for(var/start = PSI_RANK_RHO to PSI_RANK_MAX)
		var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
		var/datum/mind/M = new
		H.mind = M
		M.current = H
		H.zone_sel = new /obj/screen/zone_sel(null)
		H.set_psi_rank(PSI_TELEPATHY, start)
		var/list/options = teacher.teachable_disciplines(H)
		if(((PSI_TELEPATHY in options) != (start < PSI_RANK_DELTA)) || !(PSI_PYROMANCY in options) || H.learn_discipline(PSI_TZEENTCH, TRUE))
			errors += "teachable options from [start]"
		if(!H.learn_discipline(PSI_BIOMANCY) || !H.learn_discipline(PSI_PYROMANCY) || !H.learn_discipline(PSI_TELEKINESIS) || H.psi.base_grade != start || M.completed_psi_lessons)
			errors += "untaught schools from [start]"
		if(!H.learn_discipline(PSI_ELECTROMANCY, TRUE) || H.psi.base_grade != (start < PSI_RANK_DELTA ? start + 1 : start))
			errors += "new school from [start] gave [H.psi.base_grade]"
		for(var/grade = start + 2 to PSI_RANK_DELTA)
			if(!H.learn_discipline(PSI_TELEPATHY, TRUE) || H.psi.base_grade != grade)
				errors += "practice from [start] expected [grade], got [H.psi.base_grade]"
		if(length(teacher.teachable_disciplines(H)) || H.learn_discipline(PSI_TELEPATHY, TRUE) || length(M.learned_disciplines) != 4 || M.completed_psi_lessons != max(1, PSI_RANK_DELTA - start))
			errors += "lesson limit from [start]"
		if(start == PSI_RANK_IOTA)
			H.psi.set_grade(PSI_RANK_IOTA)
			teacher.psi.set_grade(PSI_RANK_EPSILON)
			teacher.psi.boost_grade = PSI_RANK_ALPHA
			teacher.psi.update()
			if(length(teacher.teachable_disciplines(H)))
				errors += "borrowed grade allowed teaching"
			teacher.psi.set_grade(PSI_RANK_DELTA)
			var/datum/psi_lesson/lesson = new(teacher, H, PSI_TELEPATHY)
			lesson.check_lesson()
			if(lesson.minutes)
				errors += "offline lesson advanced"
			H.mind = null
			lesson.check_lesson()
			if(teacher.psi_lesson || H.psi_lesson)
				errors += "lesson survived a mind change"
		H.mind = null
		M.current = null
		qdel(H.zone_sel)
		qdel(H)
		qdel(M)
	teacher.mind = null
	master.current = null
	qdel(master)
	qdel(teacher)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Lessons matched.")
	return TRUE

/datum/unit_test/psyker_learning
	name = "PSI - Discipline learning"

/datum/unit_test/psyker_learning/start_test()
	var/list/errors = list()
	var/mob/living/carbon/human/H = new(get_safe_turf(), SPECIES_HUMAN)
	var/datum/mind/M = new
	H.mind = M
	M.current = H
	H.zone_sel = new /obj/screen/zone_sel(null)
	H.grant_starting_disciplines(PSI_RANK_DELTA, 1, list(PSI_TELEPATHY))
	var/datum/psi_complexus/P = H.psi
	if(P.learning_grades[PSI_TELEPATHY] != PSI_RANK_DELTA)
		errors += "Starting Telepathy [P.learning_grades[PSI_TELEPATHY]]"
	P.set_grade(PSI_RANK_ALPHA)
	if(P.unlock_grade(PSI_TELEPATHY) != PSI_RANK_DELTA || P.cast_grade(PSI_TELEPATHY) != PSI_RANK_GAMMA)
		errors += "Telepathy after promotion [P.unlock_grade(PSI_TELEPATHY)]/[P.cast_grade(PSI_TELEPATHY)]"
	if(!H.learn_discipline(PSI_PYROMANCY) || !H.learn_discipline(PSI_ELECTROMANCY, TRUE))
		errors += "Could not learn from rite or lesson"
	if(P.unlock_grade(PSI_PYROMANCY) != PSI_RANK_IOTA || P.cast_grade(PSI_PYROMANCY) != PSI_RANK_EPSILON || P.unlock_grade(PSI_ELECTROMANCY) != PSI_RANK_IOTA)
		errors += "Alpha beginner [P.unlock_grade(PSI_PYROMANCY)]/[P.cast_grade(PSI_PYROMANCY)]"
	P.suppressed = FALSE
	P.select_mode(PSI_PUSH)
	var/singleton/psionic_power/focused/lightning_blast/bolt = GET_SINGLETON(/singleton/psionic_power/focused/lightning_blast)
	var/singleton/psionic_power/electromancy/electrocute/shock = GET_SINGLETON(/singleton/psionic_power/electromancy/electrocute)
	if(bolt.available_to(P) || P.cast_grade(PSI_ELECTROMANCY) != PSI_RANK_DELTA || (bolt in P.get_powers_by_faculty(PSI_ELECTROMANCY)))
		errors += "Push bypassed learning or failed to increase strength"
	P.select_mode(PSI_UNFETTERED)
	H.adjust_warp_power(H.max_warp_power)
	var/before = H.warp_power
	if(!shock.commit_cast(H, H) || shock.commit_cast(H, H) || P.learning_progress[PSI_ELECTROMANCY] != before - H.warp_power || P.learning_progress[PSI_PYROMANCY])
		errors += "Cast spent [before - H.warp_power], credited [P.learning_progress[PSI_ELECTROMANCY]]"
	P.practise_discipline(PSI_ELECTROMANCY, 105 - P.learning_progress[PSI_ELECTROMANCY])
	if(P.learning_progress[PSI_ELECTROMANCY] != 5 || !(bolt in P.get_powers_by_faculty(PSI_ELECTROMANCY)))
		errors += "Theta access or overflow [P.learning_progress[PSI_ELECTROMANCY]]"
	var/singleton/psionic_power/focused/astral_projection/astral = GET_SINGLETON(/singleton/psionic_power/focused/astral_projection)
	var/singleton/psionic_power/pyromancy/spark/spark = GET_SINGLETON(/singleton/psionic_power/pyromancy/spark)
	P.start_projection(astral)
	if(P.cast_grade(PSI_PYROMANCY) != PSI_RANK_IOTA || !spark.commit_cast(H, H) || P.learning_progress[PSI_PYROMANCY] != spark.cost)
		errors += "Astral cast [P.cast_grade(PSI_PYROMANCY)], progress [P.learning_progress[PSI_PYROMANCY]]"
	P.release_focus(astral.type)
	P.practise_discipline(PSI_ELECTROMANCY, 10000)
	P.practise_discipline(PSI_ELECTROMANCY, 100)
	if(P.learning_grades[PSI_ELECTROMANCY] != PSI_RANK_ALPHA || P.learning_progress[PSI_ELECTROMANCY])
		errors += "Failed to cap at Alpha"
	P.set_grade(PSI_RANK_ALPHA_PLUS)
	if(P.unlock_grade(PSI_ELECTROMANCY) != PSI_RANK_ALPHA || P.learning_progress[PSI_ELECTROMANCY])
		errors += "Banked progress while capped"
	P.boost_disciplines = list(PSI_TZEENTCH)
	P.update()
	var/singleton/psionic_power/focused/field/mass_hold_person/mass = GET_SINGLETON(/singleton/psionic_power/focused/field/mass_hold_person)
	if(!mass.commit_cast(H, H) || P.learning_progress[PSI_TELEPATHY] || mass.casting_grade(P) != PSI_RANK_ALPHA_PLUS)
		errors += "Shared power trained locked Telepathy"
	P.practise_discipline(PSI_TELEPATHY, 750)
	H.adjust_warp_power(H.max_warp_power)
	P.power_ready[mass.type] = 0
	before = H.warp_power
	if(!mass.commit_cast(H, H) || P.learning_progress[PSI_TELEPATHY] != before - H.warp_power || mass.casting_grade(P) != PSI_RANK_BETA)
		errors += "Shared power credit [P.learning_progress[PSI_TELEPATHY]], spent [before - H.warp_power]"
	H.mind = null
	M.current = null
	qdel(H.zone_sel)
	qdel(H)
	qdel(M)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Learning matched.")
	return TRUE

/datum/unit_test/psyker_unlocks
	name = "Psionic power unlocks and scaling"

/datum/unit_test/psyker_unlocks/start_test()
	var/list/errors = list()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	H.psi = new(H)
	var/list/disciplines = GLOB.imperial_disciplines.Copy()
	disciplines |= PSI_TZEENTCH
	disciplines |= PSI_NURGLE
	if(!SSpsi.get_faculty(PSI_NURGLE) || (PSI_NURGLE in GLOB.imperial_disciplines))
		errors += "Nurgle must be a separate cult discipline"
	for(var/patron in list("Khornate", "Khorne"))
		if(SSpsi.get_faculty(patron))
			errors += "[patron] has a psychic discipline"
	var/list/specialists = list(/singleton/psionic_power/focused/field/mass_crush, /singleton/psionic_power/focused/field/vortex, /singleton/psionic_power/focused/field/annihilation,
		/singleton/psionic_power/focused/field/lightning_jaunt, /singleton/psionic_power/focused/rune_step, /singleton/psionic_power/focused/field/tempest, /singleton/psionic_power/revive, /singleton/psionic_power/focused/field/overload, /singleton/psionic_power/focused/field/storm, /singleton/psionic_power/focused/dominate, /singleton/psionic_power/focused/field/mass_hold_person, /singleton/psionic_power/focused/suggestion/mass, /singleton/psionic_power/focused/gateway, /singleton/psionic_power/focused/eviscerate, /singleton/psionic_power/focused/field/doom, /singleton/psionic_power/focused/time_stop,
		/singleton/psionic_power/focused/field/decay/greater, /singleton/psionic_power/focused/field/miasma, /singleton/psionic_power/focused/field/miasma/plague_wind, /singleton/psionic_power/focused/summon_daemon, /singleton/psionic_power/focused/boon,
		/singleton/psionic_power/focused/iron_arm, /singleton/psionic_power/focused/iron_arm/tentacle, /singleton/psionic_power/focused/field/blood_boil, /singleton/psionic_power/focused/field/mass_mend, /singleton/psionic_power/focused/iron_shell, /singleton/psionic_power/focused/mutilate,
		/singleton/psionic_power/focused/field/firestorm, /singleton/psionic_power/focused/field/fire_aura, /singleton/psionic_power/focused/field/solar_flare, /singleton/psionic_power/focused/field/sunbeam, /singleton/psionic_power/focused/field/fireball/delayed)
	for(var/id in disciplines)
		var/singleton/psionic_faculty/school = SSpsi.get_faculty(id)
		var/has_starter = FALSE
		H.psi.active_disciplines = list(id)
		for(var/singleton/psionic_power/spell in school.powers)
			if(spell.min_rank > PSI_RANK_DELTA && !(spell.type in specialists))
				errors += "[spell.name] requires grade [spell.min_rank]"
			for(var/grade = PSI_RANK_IOTA to PSI_RANK_MAX)
				H.psi.rating = grade
				H.update_power_capacity(grade)
				if(spell.available_to(H.psi) != (grade >= spell.min_rank))
					errors += "[id] [spell.name] access at [grade]"
				if(grade < spell.min_rank)
					continue
				var/price = spell.cast_cost(H, H)
				if(price > H.max_warp_power)
					errors += "[spell.name] base cost [price] exceeds pool [H.max_warp_power] at [grade]"
				if(grade == PSI_RANK_IOTA)
					has_starter = TRUE
		if(!has_starter)
			errors += "[id] has no Iota power"
	var/singleton/psionic_power/focused/bolt_change/bolt = GET_SINGLETON(/singleton/psionic_power/focused/bolt_change)
	H.psi.rating = PSI_RANK_DELTA
	H.psi.base_grade = PSI_RANK_DELTA
	H.psi.active_disciplines = list(PSI_TZEENTCH)
	var/list/formulas = list(PSI_FETTERED = "4d8 + 22", PSI_UNFETTERED = "5d8 + 24", PSI_PUSH = "8d8 + 36")
	for(var/mode in formulas)
		H.psi.selected_mode = mode
		if(bolt.cast_cost(H, H) != 60 || bolt.damage_formula(H.psi.cast_grade(), H) != formulas[mode])
			errors += "Delta bolt in [mode]"
	var/singleton/psionic_power/focused/field/sudden_jaunt/jaunt = GET_SINGLETON(/singleton/psionic_power/focused/field/sudden_jaunt)
	var/singleton/psionic_power/focused/field/doombolt/doom = GET_SINGLETON(/singleton/psionic_power/focused/field/doombolt)
	var/singleton/psionic_power/focused/field/mass_hold_person/mass = GET_SINGLETON(/singleton/psionic_power/focused/field/mass_hold_person)
	var/singleton/psionic_power/focused/hold_person/hold = GET_SINGLETON(/singleton/psionic_power/focused/hold_person)
	H.psi.selected_mode = PSI_UNFETTERED
	if(jaunt.cast_reach(H.psi) != 4 || doom.damage_formula(H.psi.cast_grade(), H) != "4d8 + 27")
		errors += "Delta jaunt or doombolt"
	H.psi.rating = PSI_RANK_ALPHA
	if(jaunt.cast_reach(H.psi) != 12 || doom.damage_formula(H.psi.cast_grade(), H) != "14d8 + 65")
		errors += "Alpha jaunt or doombolt"
	for(var/id in list(PSI_TELEPATHY, PSI_TZEENTCH))
		var/singleton/psionic_faculty/school = SSpsi.get_faculty(id)
		if(!(hold in school.powers) || !(mass in school.powers) || ((doom in school.powers) != (id == PSI_TZEENTCH)) || ((jaunt in school.powers) != (id == PSI_TZEENTCH)))
			errors += "Incorrect spell list for [id]"
	var/obj/item/metamagic_rod/maximize/rod = new
	if(mass.cast_radius(PSI_RANK_GAMMA, rod) != 4 || mass.cast_radius(PSI_RANK_GAMMA) != 3 || doom.cast_radius(PSI_RANK_GAMMA, rod))
		errors += "Mass Hold Person or Doombolt radius"
	qdel(rod)
	var/dc = 6 + 2 * (min(SKILL_LEGEND, H.get_skill_value(SKILL_WILLPOWER)) - SKILL_UNSKILLED)
	if(H.psi_will_save(1, 2) || !H.psi_will_save(30, 20) || H.psi_will_save(dc, 10) || !H.psi_will_save(dc, 10.5))
		errors += "Hold saving throws at DC [dc]"
	H.psi_hold_dc = 15
	H.psi_hold_until = world.time
	H.try_psychic_hold(19)
	if(H.psi_hold_dc != 15 || !H.incapacitated(INCAPACITATION_STUNNED))
		errors += "Hold stacked or failed to incapacitate"
	H.check_psychic_hold()
	if(H.psi_hold_dc || H.incapacitated(INCAPACITATION_STUNNED))
		errors += "Hold did not expire"
	var/obj/item/item = new
	item.w_class = ITEM_SIZE_SMALL
	if(telekinetic_grip_grade(item) != PSI_RANK_THETA || telekinetic_grip_grade(H) != PSI_RANK_DELTA)
		errors += "Theta grip limits"
	qdel(item)
	qdel(H)
	var/list/powers = GET_SINGLETON_SUBTYPE_MAP(/singleton/psionic_power)
	for(var/path in powers)
		var/singleton/psionic_power/P = powers[path]
		if(is_abstract(P) || !P.faculty)
			continue
		if(P.min_rank > PSI_RANK_MAX)
			errors += "[path] requires grade [P.min_rank]"
		if(P.damage_die)
			var/grades = PSI_RANK_MAX - P.min_rank + 1
			if(length(P.damage_dice) != grades || length(P.damage_bonus) != grades)
				errors += "[path] needs [grades] damage entries"
				continue
			var/previous = 0
			for(var/grade = P.min_rank to PSI_RANK_MAX)
				var/index = grade - P.min_rank + 1
				var/mean = P.damage_dice[index] * (P.damage_die + 1) / 2 + P.damage_bonus[index]
				if(mean <= previous || !P.damage_formula(grade) || P.roll_damage(grade) <= 0)
					errors += "[path] damage [mean] at [grade] after [previous]"
				previous = mean
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Grades verified.")

/datum/unit_test/arcane_armour
	name = "EQUIPMENT - Tzeentch bindings and spell reflection"

/datum/unit_test/arcane_armour/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/obj/item/clothing/suit/armor/grim/cult/tzee/S = new(site)
	var/obj/item/clothing/suit/armor/grim/cult/tzee/other = new(site)
	var/obj/item/clothing/head/helmet/flak/chaos/tzeentch/helm = new(site)
	var/datum/extension/armor/protection = get_extension(S, /datum/extension/armor)
	S.quality = QUALITY_AVERAGE
	other.quality = QUALITY_AVERAGE
	var/datum/extension/armor/untouched = get_extension(other, /datum/extension/armor)
	var/base = S.armor_durability()
	var/rating = protection.get_value("bullet")
	for(var/i = 1 to 3)
		if(!S.bind_armour("bullet") || !S.bind_armour("melee"))
			errors += "binding [i]"
	if(S.bind_armour("bullet") || S.bind_armour("melee") || S.bind_armour("invalid") || S.bindings?.total != 6)
		errors += "binding cap"
	if(protection.get_value("bullet") != rating + 5 || S.armor_durability() != base + 150 || untouched.get_value("bullet") != rating || other.bindings)
		errors += "rating [protection.get_value("bullet")] or durability [S.armor_durability()]"
	S.armor_wear = S.armor_durability()
	if(S.bind_armour("laser") || abs(protection.get_value("bullet") - (rating + 5) * 0.65) > 0.01)
		errors += "destroyed armour"
	var/helm_base = helm.armor_durability()
	if(!helm.bind_armour("laser") || helm.armor_durability() != helm_base + 25)
		errors += "helmet [helm.armor_durability()] from [helm_base]"
	var/list/ranged = list(2, 4, 5)
	for(var/key in list("melee", "bullet", "laser", "energy", "bomb", "bio", "rad"))
		for(var/i = 1 to 3)
			if(!other.bind_armour(key))
				errors += "[key] binding [i]"
			var/expected = key == "melee" ? i : ((key in list("bullet", "laser")) ? ranged[i] : 5 * i)
			if(untouched.get_value(key) != other.armor[key] + expected)
				errors += "[key] binding [i] expected +[expected], got [untouched.get_value(key) - other.armor[key]]"
		if(other.bind_armour(key))
			errors += "[key] rating [untouched.get_value(key)]"
	if(other.bindings?.total != 21 || other.armor_durability() != base + 525)
		errors += "full set [other.bindings?.total] at [other.armor_durability()]"
	log_debug("Coat [base], helmet [helm_base], fully bound coat [other.armor_durability()].")
	var/list/states = icon_states('icons/map_project/port/arcane_bindings.dmi')
	for(var/i = 1 to 5)
		if(!("suit[i]" in states) || !("helm[i]" in states))
			errors += "rune [i]"
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/datum/mind/M = new
	M.current = H
	H.mind = M
	var/datum/chaos_oath/tzeentch/O = new
	M.chaos_oath = O
	var/obj/decal/cleanable/chaos_circle/tzeentch/C = new(site)
	for(var/value in list(39, 40, 125))
		O.favour = value
		if((("Warding Aegis" in O.personal_rites()) != (value >= 40)) || (("Arcane Binding" in C.rite_actions(M)) != (value >= 40)) || ("Arcane Binding" in O.personal_rites()))
			errors += "rite access at [value]"
	if(chaos_rite_power("Warding Aegis") != 15 || chaos_rite_power("Arcane Binding") != 15)
		errors += "costs"
	H.apply_warding_aegis()
	if(!("aegis" in states) || !("aegis_flash" in states) || !H.has_warding_aegis() || abs(H.warding_aegis_expires - REALTIMEOFDAY - 10 MINUTES) > 1 SECOND)
		errors += "aegis activation"
	var/turf/origin = get_step(site, WEST)
	var/singleton/psionic_power/focused/field/lightning_sphere/sphere = GET_SINGLETON(/singleton/psionic_power/focused/field/lightning_sphere)
	if(sphere.damage_die != 6 || sphere.radius(PSI_RANK_ALPHA) != 2 || sphere.faculty != PSI_TZEENTCH)
		errors += "lightning sphere"
	for(var/path in list(/obj/item/projectile/bolt_change, /obj/item/projectile/doombolt, /obj/item/projectile/daemon_fireball, /obj/item/projectile/daemon_fireball/lightning, /obj/item/projectile/spell_projectile, /obj/item/projectile/spell_projectile/fireball, /obj/item/projectile/daemon_fragment, /obj/item/projectile/blood_shard, /obj/item/projectile/bullet))
		var/obj/item/projectile/P = new path(origin)
		P.starting = origin
		var/chance = P.spell_dodge_chance(H)
		if(path in list(/obj/item/projectile/daemon_fireball, /obj/item/projectile/spell_projectile/fireball, /obj/item/projectile/bullet))
			if(chance)
				errors += "unexpected spell dodge [path]"
		else if(chance <= 0 || chance > 20)
			errors += "spell dodge [path] [chance]"
		if(istype(P, /obj/item/projectile/bullet))
			if(P.reflect_from_aegis(H))
				errors += "bullet reflected"
		else if(!P.reflect_from_aegis(H) || P.firer != H || P.original != origin || P.starting != site)
			errors += "reflection [path]"
		qdel(P)
	H.warding_aegis_expires = REALTIMEOFDAY
	if(H.has_warding_aegis())
		errors += "expired ward"
	H.apply_warding_aegis()
	M.leave_chaos_body()
	if(H.warding_aegis_expires)
		errors += "ward after transfer"
	H.mind = null
	M.current = null
	for(var/datum/D in list(C, H, M, O, S, other, helm))
		qdel(D)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Bindings and reflection passed.")
	return TRUE

/datum/unit_test/flock_favour
	name = "Nurgle favour and progression"

/datum/unit_test/flock_favour/start_test()
	var/list/errors = list()
	var/turf/T = get_safe_turf()
	var/obj/decal/cleanable/chaos_circle/nurgle/C = new(T)
	var/mob/living/carbon/human/H = new(T, SPECIES_HUMAN)
	var/mob/living/carbon/human/B = new(T, SPECIES_HUMAN)
	var/mob/living/carbon/human/V = new(T, SPECIES_HUMAN)
	var/list/old_flock = GLOB.nurgle_cult.current_antagonists
	var/old_count = GLOB.serious_infections
	GLOB.nurgle_cult.current_antagonists = list()
	for(var/mob/living/L in list(H, B))
		L.mind = new
		L.mind.current = L
		GLOB.nurgle_cult.grant_oath(L)
	var/datum/chaos_oath/nurgle/N = H.mind.chaos_oath
	var/datum/chaos_oath/nurgle/late = B.mind.chaos_oath
	GLOB.nurgle_cult.current_antagonists += H.mind
	if(H.warp_power != 15 || H.max_warp_power != 15 || !isnull(H.personal_psi_grade()) || !("Blood Offering" in C.rite_actions(H.mind)) || chaos_rite_power("Blood Offering") != 5)
		errors += "starter [H.warp_power]/[H.max_warp_power]"
	H.mind.next_blood_offering = world.time + 1
	if("Blood Offering" in C.rite_actions(H.mind))
		errors += "offering on cooldown"
	H.mind.next_blood_offering = world.time
	V.share_infection_favour("sepsis")
	N.reward_flesh(H, B.mind, 1, FALSE)
	if(N.favour)
		errors += "mindless reward"
	V.mind = new("flock_patient")
	V.mind.current = V
	V.contract_plague(/datum/plague/rot)
	V.clear_plague()
	GLOB.nurgle_cult.current_antagonists += B.mind
	V.contract_plague(/datum/plague/rot)
	if(N.favour != 2 || late.favour || N.blessings != 1 || late.blessings)
		errors += "repeat or retroactive [N.favour], [late.favour]"
	V.share_infection_favour("sepsis")
	V.share_infection_favour("sepsis")
	V.mind.infection_favour_ready[/datum/plague/rot] = world.time
	V.share_infection_favour(/datum/plague/rot, 2)
	if(N.favour != 5 || late.favour != 3 || N.blessings != 3 || late.blessings != 2)
		errors += "infection timers [N.favour], [late.favour]"
	N.reward_flesh(H, V.mind, 1, FALSE)
	N.reward_flesh(H, V.mind, 2, TRUE)
	N.reward_flesh(H, V.mind, 2, TRUE)
	N.reward_flesh(H, H.mind, 1, FALSE)
	if(N.favour != 15 || H.max_warp_power != 30 || !isnull(H.personal_psi_grade()) || H.psi || N.can_offer_blood(H.mind) || N.favour_progress() != "Blooded (15/40)")
		errors += "flesh [N.favour_progress()] Power [H.max_warp_power]"
	var/list/totals = list(
		/obj/structure/nurgle/pool = 4, /obj/structure/nurgle/maw = 2,
		/obj/structure/nurgle/altar = 6, /obj/structure/nurgle/altar/healing = 3,
		/obj/machinery/chemical_dispenser/plague = 3, /datum/plague/rot = 3,
		/datum/plague/blight = 5, /datum/plague/tears = 8
	)
	for(var/path in totals)
		var/before = N.favour
		for(var/i = 1 to 7)
			N.achievement(H, path)
		if(N.favour - before != totals[path])
			errors += "[path] paid [N.favour - before]"
	var/obj/structure/nurgle/altar/A = new(T)
	for(var/path in list(/mob/living/simple_animal/hostile/daemon/plaguebearer/cradle, /mob/living/simple_animal/hostile/daemon/hulk/nurgle))
		var/obj/structure/nurgle/cradle/cradle = new(T)
		cradle.take_root(H.mind, A)
		cradle.daemon_type = path
		cradle.hatch_time = world.time
		cradle.hatch()
		var/mob/living/simple_animal/hostile/daemon/D = locate(path) in T
		qdel(D)
	if(N.favour != 65 || late.favour != 6 || N.blessings != 3 || N.favour_grade != PSI_RANK_IOTA || H.max_warp_power != 75 || N.champion_mark)
		errors += "hatches [N.favour], [late.favour], [N.blessings]"
	N.reward(59, "Test", H)
	if(N.favour != 124 || N.champion_mark || N.favour_grade != PSI_RANK_ZETA || H.max_warp_power != 135)
		errors += "early champion [N.favour]"
	V.share_infection_favour(/datum/plague/blight, 2)
	var/image/mark = N.champion_mark
	N.apply_favour(H)
	if(!mark || mark != N.champion_mark || !(mark.icon_state in list("bone_horns", "tendrils")))
		errors += "missing or unstable champion appearance"
	if(N.favour_progress() != "Champion (125/125)" || N.favour_grade != PSI_RANK_DELTA || H.max_warp_power != 200)
		errors += "cap [N.favour_progress()]"
	if(H.psi.select_mode(PSI_PUSH) || H.psi.unlock_grade() != PSI_RANK_DELTA)
		errors += "favour alone unlocked Push"
	late.reward(39 - late.favour, "Test", B)
	if(late.favour != 39 || B.psi || !isnull(B.personal_psi_grade()) || B.max_warp_power != 30)
		errors += "early psyker [late.favour] [B.max_warp_power]"
	B.mind.leave_chaos_body()
	if(B.max_warp_power)
		errors += "retained grant [B.max_warp_power]"
	GLOB.nurgle_cult.current_antagonists = old_flock
	GLOB.serious_infections = old_count
	for(var/datum/D in list(C, A, V, H, B))
		qdel(D)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Favour passed.")

/datum/unit_test/flock_support
	name = "Nurgle altar replacement and cradle limits"

/datum/unit_test/flock_support/start_test()
	var/turf/T = get_safe_turf()
	var/datum/mind/builder = new
	var/list/errors = list()
	var/obj/structure/nurgle/altar/A = new(T)
	var/obj/structure/nurgle/altar/B = new(T)
	var/obj/structure/nurgle/pool/P = new(T)
	var/obj/structure/nurgle/cradle/first = new(T)
	var/obj/structure/nurgle/cradle/second = new(T)
	A.take_root(builder)
	B.take_root(builder)
	P.take_root(builder, A)
	first.take_root(builder, A)
	second.take_root(builder, B)
	qdel(A)
	if(P.root != B || first.root || B.cradle != second)
		errors += "replacement support or cradle slot"
	qdel(second)
	if(first.root != B || B.cradle != first)
		errors += "freed cradle slot"
	qdel(B)
	if(P.root || first.root || !(weakref(P) in GLOB.wilting_growths))
		errors += "unsupported growths"
	var/obj/structure/nurgle/altar/replacement = new(T)
	replacement.take_root(builder)
	if(P.root != replacement || first.root != replacement || P.wither_group || first.wither_group)
		errors += "support before first wither callback"
	for(var/datum/D in list(P, first, replacement, builder))
		qdel(D)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Support restored.")

/datum/unit_test/chaos_language
	name = "Chaos speech and favour"

/datum/unit_test/chaos_language/start_test()
	var/list/errors = list()
	var/datum/language/tongue = all_languages[LANGUAGE_CULT]
	var/mob/living/carbon/human/H = new(get_safe_turf(), SPECIES_HUMAN)
	H.mind = new
	H.mind.current = H
	if(!tongue || !(tongue.flags & RESTRICTED) || H.can_speak(tongue))
		errors += "unrestricted Chaos speech"
	for(var/path in list(/datum/blood_oath, /datum/chaos_oath/nurgle, /datum/chaos_oath/tzeentch, /datum/chaos_oath/slaanesh))
		var/datum/chaos_oath/O = new path
		H.mind.chaos_oath = O
		O.apply_favour(H)
		O.reward(9, "Test", H)
		if(H.can_speak(tongue))
			errors += "early [path]"
		O.reward(1, "Test", H)
		if(!H.can_speak(tongue))
			errors += "missing at ten [path]"
		H.mind.leave_chaos_body()
		if(H.can_speak(tongue))
			errors += "retained [path]"
		H.mind.chaos_oath = null
		qdel(O)
	GLOB.nurgle_cult.grant_oath(H, 0, TRUE)
	if(!H.can_speak(tongue))
		errors += "zero favour starting cultist"
	H.mind.leave_chaos_body()
	qdel(H)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Speech passed.")

/datum/unit_test/flock_orders
	name = "Nurgle cradle orders"

/datum/unit_test/flock_orders/start_test()
	var/list/errors = list()
	var/datum/ghosttrap/cradle_daemon/offer = get_ghost_trap("daemon of Nurgle")
	var/turf/site = get_safe_turf()
	var/turf/post
	for(var/turf/simulated/floor/T in orange(1, site))
		if(!is_blocked_turf(T))
			post = T
			break
	if(!post)
		fail("No clear guard post near [site].")
		return
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/ally = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/foe = new(site, SPECIES_HUMAN)
	for(var/mob/living/L in list(H, ally))
		L.mind = new
		L.mind.current = L
		L.mind.chaos_oath = new /datum/chaos_oath/nurgle
	var/obj/structure/nurgle/altar/A = new(site)
	for(var/path in list(/mob/living/simple_animal/hostile/daemon/plaguebearer/cradle, /mob/living/simple_animal/hostile/daemon/hulk/nurgle))
		var/obj/structure/nurgle/cradle/C = new(site)
		C.take_root(H.mind, A)
		C.daemon_type = path
		C.hatch_time = world.time
		C.hatch()
		var/mob/living/simple_animal/hostile/daemon/D = locate(path) in site
		var/datum/ai_holder/simple_animal/melee/daemon/flock/F = D?.ai_holder
		if(!istype(F) || F.builder?.resolve() != H.mind)
			errors += "hatching [path]"
			continue
		if(!offer.available(D))
			errors += "missing ghost offer [path]"
		if(D.default_language != all_languages[LANGUAGE_CULT] || !D.can_speak(D.default_language))
			errors += "daemon speech [path]"
		offer.request_timeouts[D] = world.time
		if(offer.available(D))
			errors += "expired ghost offer [path]"
		offer.unregister_target(D)
		if(offer.available(D))
			errors += "closed ghost offer [path]"
		D.hear_say("Follow me!", speaker = foe)
		if(F.leader || F.can_pursue(H))
			errors += "outsider or friendly fire [path]"
		ally.command_brood(ally)
		if(F.leader != ally)
			errors += "shared follow [path]"
		H.command_brood(post)
		D.hear_say("Release.", speaker = ally)
		if(F.home_turf != post || F.destination != post || F.leader || F.wander)
			errors += "guard or priority [path]"
		H.command_brood(foe)
		H.command_brood(ally)
		if(F.target != foe || F.ordered_target != foe)
			errors += "attack [path]"
		F.lose_target()
		if(!F.returns_home || F.home_turf != post || F.target)
			errors += "guard recovery [path]"
		F.priority_until = 0
		D.hear_say("Stay!", speaker = ally)
		if(!F.stand_ground || F.home_turf != site || F.destination)
			errors += "stay [path]"
		D.hear_say("ATTACK!", speaker = H)
		if(F.target != foe || F.stand_ground)
			errors += "spoken attack [path]"
		D.hear_say("Follow me.", speaker = H)
		if(F.leader != H || F.target || F.returns_home || D.do_attack(foe, site))
			errors += "recall [path]"
		D.hear_say("Guard!", speaker = H)
		if(F.leader || F.stand_ground || !F.returns_home || F.home_turf != site)
			errors += "spoken guard [path]"
		H.forceMove(get_space_turf())
		D.hear_say("Follow me!", speaker = ally)
		if(F.leader != ally)
			errors += "absent builder [path]"
		H.forceMove(site)
		D.hear_say("Release", speaker = H)
		if(!F.wander || F.target || F.leader || F.returns_home || F.priority_until)
			errors += "release [path]"
		qdel(D)
	var/mob/living/simple_animal/hostile/daemon/plaguebearer/hornless/wild = new(site)
	var/mob/living/simple_animal/hostile/daemon/warp_beak/bird = new(site)
	if(offer.available(wild) || offer.available(bird))
		errors += "wild daemon or warrior offered to ghosts"
	qdel(bird)
	wild.hear_say("Follow me", speaker = H)
	H.command_brood(H)
	if(wild.ai_holder.leader)
		errors += "unbound daemon"
	for(var/datum/thing in list(wild, A, H, ally, foe))
		qdel(thing)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Orders passed.")

/datum/unit_test/cult_marks
	name = "Private cult marks"

/datum/unit_test/cult_marks/start_test()
	var/list/errors = list()
	var/turf/T = get_safe_turf()
	var/list/members = list()
	var/list/patrons = list(/datum/blood_oath = GLOB.bloodpact, /datum/chaos_oath/nurgle = GLOB.nurgle_cult, /datum/chaos_oath/tzeentch = GLOB.tzeentch_cult)
	for(var/path in patrons)
		var/datum/antagonist/P = patrons[path]
		for(var/i = 1 to 2)
			var/mob/living/carbon/human/H = new(T, SPECIES_HUMAN)
			var/datum/mind/M = new("mark_[length(members)]")
			H.mind = M
			M.current = H
			M.chaos_oath = new path
			M.chaos_oath.patron = P
			P.current_antagonists |= M
			members += M
			M.chaos_oath.apply_favour(H)
			M.chaos_oath.apply_favour(H)
	for(var/datum/mind/M in members)
		var/image/I = M.chaos_oath.cult_mark
		if(!I || I.loc != M.current || !(I.icon_state in icon_states(I.icon)) || I.mouse_opacity)
			errors += "invalid mark [M.chaos_oath.type]"
		for(var/datum/mind/other in members)
			if((I in other.current.client_images) != (other != M && other.chaos_oath.patron == M.chaos_oath.patron))
				errors += "visibility [M.chaos_oath.type] to [other.chaos_oath.type]"
	var/datum/mind/first = members[1]
	var/datum/mind/second = members[2]
	var/mob/old = first.current
	var/mob/living/carbon/human/replacement = new(T, SPECIES_HUMAN)
	first.transfer_to(replacement)
	if((second.chaos_oath.cult_mark in old.client_images) || !(second.chaos_oath.cult_mark in replacement.client_images) || first.chaos_oath.cult_mark?.loc != replacement)
		errors += "body transfer"
	qdel(old)
	for(var/datum/mind/M in members)
		var/image/I = M.chaos_oath.cult_mark
		M.leave_chaos_body()
		M.chaos_oath.patron.current_antagonists -= M
		for(var/datum/mind/other in members)
			if(I && (I in other.current.client_images))
				errors += "retained mark [M.chaos_oath.type]"
	for(var/datum/mind/M in members)
		qdel(M.current)
		qdel(M)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Marks passed.")

/datum/unit_test/plague_forging
	name = "Plague equipment and brews"

/datum/unit_test/plague_forging/start_test()
	var/list/errors = list()
	var/turf/T = get_safe_turf()
	var/mob/living/carbon/human/H = new(T, SPECIES_HUMAN)
	H.mind = new("brewer_test")
	H.mind.current = H
	var/datum/chaos_oath/nurgle/N = new
	N.patron = GLOB.nurgle_cult
	H.mind.chaos_oath = N
	var/obj/decal/cleanable/chaos_circle/nurgle/C = new(T)
	var/list/recipes = N.item_recipes()
	if(!("Create Item" in C.rite_actions(H.mind)) || !recipes[/obj/item/reagent_containers/glass/beaker] || !recipes[/obj/item/stack/flesh_tiles] || length(recipes) != 6)
		errors += "starter recipes [length(recipes)]"
	var/list/tome_cost = recipes[/obj/item/book/manual/nurgle]
	var/obj/item/book/manual/nurgle/tome = new(T)
	if(tome_cost?[/obj/item/stack/material/cloth] != 1 || !length(tome.dat) || !(tome.icon_state in icon_states(tome.icon)))
		errors += "Nurgle tome recipe, text or cover"
	qdel(tome)
	var/obj/item/paper/page = new(T)
	var/obj/item/reagent_containers/glass/rag/rag = new(T)
	var/list/binding = C.craft_materials(tome_cost, TRUE)
	if(length(binding) != 1 || binding[1] != rag || C.craft_materials(recipes[/obj/item/stack/flesh_tiles], FALSE))
		errors += "rag or paper accepted for wrong recipe or in wrong quantity"
	qdel(rag)
	binding = C.craft_materials(tome_cost, TRUE)
	if(length(binding) != 1 || binding[1] != page)
		errors += "paper offering"
	page.holographic = TRUE
	if(C.craft_materials(tome_cost, TRUE))
		errors += "holographic paper"
	qdel(page)
	N.favour = 15
	recipes = N.item_recipes()
	if(length(recipes) != 13 || !recipes[/obj/item/plague_grenade] || recipes[/obj/item/material/twohanded/ritual_staff/plague])
		errors += "Blooded recipes [length(recipes)]"
	var/list/forge = plague_forging_recipes()
	for(var/rank in list(14, 15, 24, 25, 29, 30, 39, 40))
		N.favour = rank
		recipes = N.item_recipes()
		if((/obj/item/clothing/suit/armor/blighted_plate in recipes) != (rank >= 40) || (/obj/item/clothing/head/helmet/plague in recipes) != (rank >= 30) || (/obj/item/clothing/suit/armor/pestilent_mail in recipes) != (rank >= 25))
			errors += "armour unlocks at [rank]"
		for(var/path in forge)
			var/list/pattern = forge[path]
			if((path in recipes) != (rank >= pattern["favour"]) || !pattern["blood"] || !pattern["power"] || !pattern["duration"] || !length(pattern["sheets"]))
				errors += "bad recipe [path] at [rank]"
	for(var/path in list(/obj/item/nurgle_icon, /obj/item/clothing/suit/plague_robes, /obj/item/melee/plague_cleaver, /obj/item/melee/rot/blade, /obj/item/melee/rot/flail, /obj/item/plague_grenade, /obj/item/shield/riot/metal/rusted, /obj/item/clothing/suit/armor/pestilent_mail, /obj/item/clothing/head/helmet/plague, /obj/item/clothing/suit/armor/blighted_plate))
		var/obj/item/I = new path(T)
		if(!recipes[path] || !(I.icon_state in icon_states(I.icon)))
			errors += "missing pattern or sprite [path]"
		if(istype(I, /obj/item/clothing/suit/armor/blighted_plate) || istype(I, /obj/item/clothing/head/helmet/plague))
			if(I.armor_durability() != 360)
				errors += "[path] durability [I.armor_durability()]"
		if(istype(I, /obj/item/clothing/suit/armor/pestilent_mail) && I.armor_durability() != 255)
			errors += "mail durability [I.armor_durability()]"
		for(var/slot in I.item_state_slots)
			if(!(I.get_icon_state(H, slot) in icon_states(I.item_icons[slot])))
				errors += "missing [slot] on [path]"
		qdel(I)
	var/obj/item/reagent_containers/glass/plague_vessel/vial = new(T, /datum/plague/rot)
	var/obj/item/plague_grenade/G = new(T)
	G.fill_from(vial)
	if(G.reagents.total_volume != 10 || vial.reagents.total_volume)
		errors += "grenade [G.reagents.total_volume], [vial.reagents.total_volume] remaining"
	var/mob/living/carbon/human/dummy = new(T, SPECIES_HUMAN)
	var/obj/item/melee/rot/blade/blade = new(T)
	vial.reagents.add_reagent(/datum/reagent/plague_culture/rot, 4)
	blade.use_tool(vial, H)
	if(blade.doses || vial.reagents.total_volume != 4)
		errors += "partial dose accepted"
	vial.reagents.add_reagent(/datum/reagent/plague_culture/rot, 1)
	blade.use_tool(vial, H)
	dummy.status_flags |= GODMODE
	blade.apply_hit_effect(dummy, H, BP_CHEST)
	if(blade.doses != 1)
		errors += "spent a dose on an invulnerable target"
	dummy.status_flags &= ~GODMODE
	blade.apply_hit_effect(dummy, H, BP_CHEST)
	if(blade.doses)
		errors += "blade retained a dose after a hit"
	qdel(blade)
	G.throw_impact(dummy)
	if(!QDELETED(G))
		errors += "grenade survived impact"
	var/obj/effect/smoke/chem/finite/cloud = locate() in T
	if(!cloud || cloud.reagents.total_volume != 10 || cloud.splash_amount)
		errors += "missing or invalid cloud"
	else
		cloud.inhale(dummy)
		if(cloud.reagents.total_volume != 5 || dummy.get_ingested_reagents().get_reagent_amount(/datum/reagent/plague_culture/rot) != 5)
			errors += "first breath"
		cloud.inhale(dummy)
		cloud.inhale(dummy)
		if(cloud.reagents.total_volume || dummy.get_ingested_reagents().get_reagent_amount(/datum/reagent/plague_culture/rot) != 10)
			errors += "cloud duplicated its contents"
		qdel(cloud)
	qdel(dummy)
	qdel(vial)
	N.favour = 40
	N.apply_favour(H)
	var/obj/item/material/twohanded/ritual_staff/plague/S = new(T)
	recipes = N.item_recipes()
	var/obj/item/stack/material/steel/fifty/metal = new(T)
	var/obj/item/stack/material/glass/fifty/glass = new(T)
	var/list/knife_cost = C.ritual_sheets(recipes[/obj/item/material/knife/ritual/plague])
	if(!knife_cost || knife_cost[metal] != 3 || knife_cost[glass] != 1)
		errors += "knife materials [length(knife_cost)]"
	if(C.ritual_sheets(recipes[S.type]))
		errors += "staff without plasteel"
	var/obj/item/stack/material/plasteel/ten/alloy = new(T)
	var/list/cost = C.ritual_sheets(recipes[S.type])
	if(!cost || cost[metal] != 6 || cost[glass] != 2 || cost[alloy] != 3)
		errors += "staff materials [length(cost)]"
	qdel(metal)
	qdel(glass)
	qdel(alloy)
	if(!C.can_forge_plague_item(H, S.type, T))
		errors += "staff unavailable"
	H.mind.next_plague_forging = world.time + 1 MINUTE
	if(C.can_forge_plague_item(H, /obj/item/melee/whip/blight, T))
		errors += "shared cooldown"
	var/obj/machinery/chemical_dispenser/plague/P = new(T)
	var/obj/item/reagent_containers/glass/beaker/B = P.container
	if(!istype(B) || B.loc != P || !B.is_open_container() || B.reagents.total_volume)
		fail("Missing open, empty cauldron bottle.")
		return TRUE
	var/list/plagues = C.plague_recipes()
	var/list/blight = plagues["Death Blight"]
	var/obj/item/reagent_containers/glass/beaker/mix = new(T)
	mix.reagents.add_reagent(/datum/reagent/warp_brew/marrow, 5)
	mix.reagents.add_reagent(/datum/reagent/warp_brew/wax, 5)
	if(C.gather_offering(blight, H))
		errors += "accepted 5 marrow and 5 wax for Blight"
	mix.reagents.add_reagent(/datum/reagent/warp_brew/marrow, 5)
	var/list/offering = C.gather_offering(blight, H)
	if(!offering || offering[mix] != 10)
		errors += "missing marrow offering"
	else
		C.consume_offering(offering, blight)
		if(mix.reagents.total_volume != 5 || !mix.reagents.has_reagent(/datum/reagent/warp_brew/wax, 5))
			errors += "remaining brew [mix.reagents.total_volume], expected 5 wax"
	qdel(mix)
	var/obj/item/organ/internal/heart/heart = new(T)
	if(P.cauldron_fuel(heart) != 100)
		errors += "human heart gave [P.cauldron_fuel(heart)] fuel"
	heart.bioprinted = TRUE
	if(P.cauldron_fuel(heart))
		errors += "accepted printed heart"
	qdel(heart)
	if(P.biofuel || !P.operable() || P.brew_favour(/datum/reagent/warp_brew/amber) != 40 || P.formulae.Find(/datum/reagent/plague_culture/rot))
		errors += "cauldron defaults [P.biofuel] [P.stat]"
	for(var/datum/reagent/R as anything in P.poison_recipes)
		var/threshold = P.brew_favour(R)
		var/option = "[initial(R.name)] ([P.fuel_cost(R)] fuel per unit)"
		if((option in P.brew_options(threshold - 1)) || !(option in P.brew_options(threshold)))
			errors += "unlock [option] at [threshold]"
	P.biofuel = 120
	if(P.synthesise("Lexorin", 5, 74) || P.biofuel != 120 || P.synthesise("Lexorin", 5, 75) != 5 || P.biofuel)
		errors += "Lexorin favour or fuel"
	B.reagents.clear_reagents()
	var/obj/item/reagent_containers/glass/beaker/F = new(T)
	F.reagents.add_reagent(/datum/reagent/blood, 10)
	var/datum/reagent/blood/sample = F.reagents.get_reagent(/datum/reagent/blood)
	sample.rite_fraction = 1
	var/obj/item/reagent_containers/food/snacks/meat/meat = new(T)
	H.put_in_hands(meat)
	P.use_tool(meat, H)
	if(P.biofuel != 60 || !QDELETED(meat))
		errors += "meat alone gave [P.biofuel] fuel"
	H.put_in_hands(F)
	P.biofuel = P.reserve_limit
	P.use_tool(F, H)
	if(P.biofuel != P.reserve_limit || F.reagents.total_volume != 10)
		errors += "full pot took blood"
	P.biofuel = 0
	P.use_tool(F, H)
	if(P.biofuel != 60 || F.reagents.total_volume || F.loc != H || P.container != B)
		errors += "blood alone gave [P.biofuel] fuel, [F.reagents.total_volume] blood left"
	H.unEquip(F)
	qdel(F)
	if(P.synthesise("knotted marrow", 10, 15) != 10 || P.biofuel != 20 || P.synthesise("grave wax", 5, 15) != 5 || P.biofuel)
		errors += "brew fuel [P.biofuel], volume [B.reagents.total_volume]"
	H.put_in_hands(S)
	var/singleton/psionic_power/focused/field/decay/spell = GET_SINGLETON(/singleton/psionic_power/focused/field/decay)
	if(spell.effect_grade(H) != H.psi.cast_grade() + 1 || B.reagents.trans_to(S, 15) != 15 || S.reagents.total_volume != 15)
		errors += "staff grade or reservoir [S.reagents?.total_volume]"
	var/obj/item/melee/whip/blight/L = new(T)
	H.put_in_hands(L)
	L.reagents.add_reagent(/datum/reagent/warp_brew/amber, 5)
	L.attack_self(H)
	if(L.reagents.total_volume || H.physiology_multiplier("warp_recovery") <= 1)
		errors += "censer [L.reagents.total_volume]"
	H.unEquip(L)
	var/obj/item/material/knife/ritual/plague/K = new(T)
	H.put_in_hands(K)
	var/mob/living/carbon/human/V = new(T, SPECIES_HUMAN)
	K.reagents.add_reagent(/datum/reagent/water, 10)
	V.hit_with_weapon(K, H, 0, BP_CHEST)
	if(K.reagents.total_volume != 10)
		errors += "zero force spent contents"
	V.hit_with_weapon(K, H, 20, BP_CHEST)
	if(K.reagents.total_volume != 5 || V.reagents.get_reagent_amount(/datum/reagent/water) != 5)
		errors += "knife [K.reagents.total_volume]"
	for(var/atom/A in list(V, K, L, S, B, P, C, H))
		qdel(A)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Brews passed.")
	return TRUE

/datum/unit_test/biomass
	name = "Biomass recovery and synthesis"

/datum/unit_test/biomass/start_test()
	var/list/errors = list()
	var/turf/T = get_safe_turf()
	var/obj/machinery/chemical_dispenser/full/S = new(T)
	var/obj/machinery/chemical_dispenser/ert/E = new(T)
	var/obj/machinery/chemical_dispenser/bar_soft/full/bar = new(T)
	var/obj/machinery/biomass_reclaimer/R = new(T)
	var/mob/living/carbon/human/H = new(T, SPECIES_HUMAN)
	var/mob/living/carbon/human/K = new(T, SPECIES_KROOT)
	var/mob/living/carbon/human/D = new(T, SPECIES_HUMAN)
	var/obj/item/reagent_containers/glass/beaker/B = new(S)
	S.container = B
	S.set_stat(MACHINE_STAT_NOPOWER, FALSE)
	R.set_stat(MACHINE_STAT_NOPOWER, FALSE)
	if(!S.formulae["Ammonia"] || S.formulae["Sugar"] != /datum/reagent/sugar || !length(E.formulae) || bar.formulae || !length(bar.cartridges))
		errors += "profiles [length(S.formulae)] / [length(E.formulae)] / [length(bar.cartridges)]"
	if(S.print_starch() || R.body_yield(D))
		errors += "missing remains"
	S.biofuel = 25
	if(S.synthesise("Sugar", 10) != 2 || S.biofuel != 1 || S.synthesise("Sugar", 1) || S.synthesise("Imperial Soylent", 1))
		errors += "sugar [S.biofuel]"
	B.reagents.clear_reagents()
	K.death()
	if(!R.render_body(K, H) || R.soylent || R.biofuel != 200)
		errors += "Kroot [R.biofuel] / [R.soylent]"
	D.death()
	R.set_stat(MACHINE_STAT_NOPOWER, TRUE)
	if(R.render_body(D, H) || R.draw_product(B, FALSE))
		errors += "unpowered reclaimer"
	R.set_stat(MACHINE_STAT_NOPOWER, FALSE)
	if(!R.render_body(D, H) || R.biofuel != 400 || R.soylent != 180)
		errors += "human [R.biofuel] / [R.soylent]"
	if(R.draw_product(B, TRUE) != 60 || !S.refill_reserves() || S.soylent != 60 || S.print_starch())
		errors += "soylent transfer [S.soylent]"
	if(R.draw_product(B, FALSE) != 60 || !S.refill_reserves() || S.biofuel != 61)
		errors += "fuel transfer [S.biofuel]"
	S.set_stat(MACHINE_STAT_NOPOWER, TRUE)
	if(S.print_starch() || S.synthesise("Ammonia", 1))
		errors += "unpowered synthesis"
	S.set_stat(MACHINE_STAT_NOPOWER, FALSE)
	var/obj/item/reagent_containers/food/snacks/corpse_starch/ration = S.print_starch()
	if(!istype(ration) || S.biofuel != 59 || S.soylent != 42 || R.fuel_value(ration))
		errors += "ration [S.biofuel] / [S.soylent]"
	var/mob/living/simple_animal/hostile/bear/bear = new(T)
	bear.death()
	var/list/before = T.contents.Copy()
	bear.harvest(H, SKILL_TRAINED)
	var/slabs = 0
	for(var/obj/item/reagent_containers/food/snacks/bearmeat/M in T.contents - before)
		if(R.fuel_value(M) == 15)
			slabs++
		qdel(M)
	if(!QDELETED(bear) || slabs < 2)
		errors += "bear harvest [slabs]"
		if(!QDELETED(bear))
			qdel(bear)
	for(var/path in list(/mob/living/simple_animal/xenoflora, /mob/living/simple_animal/xenoflora/vine, /mob/living/simple_animal/xenoflora/spore,
		/mob/living/simple_animal/xenoflora/lance_reed, /mob/living/simple_animal/xenoflora/spore/sulphur))
		var/mob/living/simple_animal/xenoflora/X = new path(T)
		var/list/old = T.contents.Copy()
		X.death()
		X.strip_plant()
		var/count = 0
		for(var/obj/item/plant_cuttings/P in T.contents - old)
			if(R.fuel_value(P) && (P.icon_state in icon_states(P.icon)))
				count++
			qdel(P)
		if(count != 2)
			errors += "[path] cuttings [count]"
	var/obj/item/organ/internal/heart/heart = new(T)
	var/obj/item/organ/internal/brain/brain = new(T)
	if(R.fuel_value(brain) || R.fuel_value(H.get_organ(BP_L_ARM)))
		errors += "brain or attached limb accepted"
	heart.status |= ORGAN_ROBOTIC
	if(R.fuel_value(heart))
		errors += "robotic heart accepted"
	heart.status &= ~ORGAN_ROBOTIC
	R.biofuel = 0
	R.soylent = 0
	var/obj/item/reagent_containers/food/snacks/organ/offal = new(T)
	var/obj/item/reagent_containers/food/snacks/grown/potato = new(T, "potato")
	for(var/obj/item/feed in list(heart, offal, potato))
		if(!H.put_in_active_hand(feed) || !R.use_tool(feed, H) || !QDELETED(feed))
			errors += "rejected [feed.type]"
	if(R.biofuel != 48 || R.soylent)
		errors += "organs and potato [R.biofuel] / [R.soylent]"
	var/obj/decal/cleanable/blood/gibs/core/guts = new(T)
	var/obj/decal/cleanable/blood/gibs/robot/scrap = new(T)
	R.MouseDrop_T(scrap, H)
	R.MouseDrop_T(guts, H)
	if(QDELETED(scrap) || !QDELETED(guts) || R.biofuel != 63 || R.soylent)
		errors += "remains [R.biofuel] / [R.soylent]"
	var/obj/item/storage/plants/bag = new(T)
	var/obj/item/seeds/potatoseed/seeds = new(bag)
	new /obj/item/reagent_containers/food/snacks/grown(bag, "tomato")
	new /obj/item/reagent_containers/food/snacks/grown(bag, "potato")
	H.put_in_active_hand(bag)
	R.biofuel = R.reserve_limit - 8
	R.use_tool(bag, H)
	if(R.biofuel != R.reserve_limit || length(bag.contents) != 2 || seeds.loc != bag)
		errors += "satchel at capacity [R.biofuel], [length(bag.contents)] remaining"
	R.biofuel = 0
	R.use_tool(bag, H)
	if(R.biofuel != 8 || length(bag.contents) != 1 || seeds.loc != bag || R.soylent)
		errors += "satchel [R.biofuel] / [R.soylent], [length(bag.contents)] remaining"
	for(var/datum/A in list(heart, brain, offal, potato, scrap, guts, bag, ration, S, E, bar, R, H, K, D))
		if(!QDELETED(A))
			qdel(A)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Reclamation passed.")

/datum/unit_test/krak_muster
	name = "EQUIPMENT - Guard missile specialists"

/datum/unit_test/krak_muster/start_test()
	var/list/errors = list()
	var/datum/job/guardsman/job = SSjobs.get_by_path(/datum/job/guardsman)
	var/turf/site = get_safe_turf()
	for(var/role in (list(job.title) + job.alt_titles))
		var/eligible = role == "Cadian Guardsman" || role == "Valhallan Guardsman"
		if(("Missile Specialist" in job.specialities(role)) != eligible)
			errors += "[role] muster options"
		var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
		var/singleton/hierarchy/outfit/O = job.get_outfit(H, role)
		O.equip(H, job.title, role, OUTFIT_ADJUSTMENT_SHIP_ID)
		if(job.equip_guard_kit(H, role, "Missile Specialist") != eligible)
			errors += "[role] kit eligibility"
		if(eligible)
			var/obj/item/gun/launcher/rocket/krak/tube = H.l_hand
			var/obj/item/gun/energy/lasgun/laspistol/militarum/pistol = H.r_hand
			var/obj/item/storage/pack = H.back
			if(!istype(tube) || !istype(pistol) || !istype(pack) || !istype(H.belt, /obj/item/storage/belt/holster/security/guard))
				errors += "[role] received [H.l_hand], [H.r_hand], [H.back], [H.belt]"
			else
				var/count = 0
				for(var/obj/item/ammo_casing/rocket/krak/round in pack)
					if(istype(round.BB, /obj/item/projectile/krak))
						count++
				var/obj/item/cell/device/high/laspack/spare = locate() in pack
				if(!(locate(/obj/item/pen/fancy/quill) in pack) || !(locate(/obj/item/material/twohanded/ravenor/knife) in pack) || !(locate(/obj/item/device/flashlight/flare) in pack))
					errors += "[role] missing standard pack contents"
				if(count != 3 || !spare || !pistol.accepts_cell(spare) || pack.storage_space_used() > pack.max_storage_space)
					errors += "[role] packed [count] missiles, spare [spare], space [pack.storage_space_used()]/[pack.max_storage_space]"
		qdel(H)
	var/obj/item/gun/launcher/rocket/krak/launcher = new(site)
	var/mob/living/carbon/human/user = new(site, SPECIES_HUMAN)
	var/obj/item/ammo_casing/rocket/wrong = new(site)
	user.put_in_active_hand(wrong)
	launcher.use_tool(wrong, user)
	if(length(launcher.rockets) || wrong.loc != user)
		errors += "Launcher accepted a standard rocket"
	user.unEquip(wrong)
	qdel(wrong)
	var/obj/item/ammo_casing/rocket/krak/ammo = new(site)
	user.put_in_active_hand(ammo)
	launcher.use_tool(ammo, user)
	if(ammo.loc != launcher || length(launcher.rockets) != 1)
		errors += "Missile failed to load from [ammo.loc]"
	var/obj/item/ammo_casing/rocket/krak/extra = new(site)
	user.put_in_active_hand(extra)
	launcher.use_tool(extra, user)
	if(length(launcher.rockets) != 1 || extra.loc != user)
		errors += "Loaded a second missile"
	var/obj/item/projectile/krak/shot = launcher.consume_next_projectile()
	if(!istype(shot) || shot.get_structure_damage() <= shot.damage || launcher.consume_next_projectile())
		errors += "Invalid missile or second shot from one round"
	qdel(shot)
	qdel(launcher)
	qdel(user)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Kits checked.")

/datum/unit_test/field_sentry
	name = "EQUIPMENT: Field sentry identification and feed"

/datum/unit_test/field_sentry/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/obj/machinery/field_turret/S = new(site)
	var/obj/item/gun/energy/lasgun/kantrael/las = new(site)
	var/obj/item/cell/original = las.power_supply
	S.install(las)
	S.set_dir(NORTH)
	var/mob/living/carbon/human/H = new(get_step(site, NORTH), SPECIES_HUMAN)
	var/obj/machinery/field_turret/emplacement/reserve/mount = new(site)
	if(mount.armed || !istype(mount.weapon, /obj/item/gun/energy/lasgun/kantrael) || !mount.arm())
		errors += "Reserve mount started armed or failed to arm with [mount.weapon]"
	if(!mount.eligible(H))
		errors += "Armed mount ignored an unmarked target"
	var/obj/item/storage/backpack/bag = new(H)
	var/obj/item/modular_computer/pda/slate = new(bag)
	if(!S.eligible(H) || S.in_arc(get_step(site, SOUTH)) || S.in_arc(get_step(site, WEST)))
		errors += "civilian or arc"
	slate.mark_imperial_issue()
	if(S.eligible(H) || mount.eligible(H))
		errors += "Imperial slate in pack"
	mount.disarm()
	qdel(mount)
	var/obj/item/clothing/under/color/grey/uniform = new(H)
	var/obj/item/clothing/accessory/storage/webbing/webbing = new(uniform)
	slate.forceMove(webbing.container)
	if(S.eligible(H))
		errors += "Imperial slate in webbing"
	slate.forceMove(site)
	if(!S.eligible(H))
		errors += "dropped slate"
	var/mob/living/simple_animal/hostile/bear/intruder = new(get_step(site, NORTH))
	if(intruder.ai_holder.can_pursue(S) || !S.arm() || !intruder.ai_holder.can_pursue(S))
		errors += "Creature failed to distinguish safe and armed field sentries"
	intruder.forceMove(get_step(site, SOUTH))
	if(intruder.ai_holder.can_pursue(S))
		errors += "Creature pursued a sentry outside its firing arc"
	S.disarm()
	qdel(intruder)
	S.setting = "All Targets"
	H.mind = new
	H.mind.current = H
	S.spare_cultists = TRUE
	for(var/path in list(/datum/blood_oath, /datum/chaos_oath/nurgle, /datum/chaos_oath/tzeentch, /datum/chaos_oath/slaanesh))
		H.mind.chaos_oath = new path
		if(S.eligible(H))
			errors += "colony sentry targeted [path]"
		QDEL_NULL(H.mind.chaos_oath)
	if(!S.eligible(H))
		errors += "colony sentry ignored non-cultist"
	S.spare_cultists = FALSE
	QDEL_NULL(H.mind)
	S.free_aim = TRUE
	if(S.arm() || S.eligible(H))
		errors += "unrestricted movement fire"
	S.setting = "Pheromone Detection"
	if(S.arm())
		errors += "unrestricted scent fire"
	S.free_aim = FALSE
	if(S.arm())
		errors += "untrained scent fire"
	S.imprint()
	var/prior = length(S.friendly)
	var/mob/living/carbon/human/other = new(H.loc, SPECIES_HUMAN)
	if(!S.eligible(other) || S.eligible(H) || S.imprint() != 1 || S.imprint() || length(S.friendly) != prior + 1 || S.eligible(H) || S.eligible(other))
		errors += "scent accumulation [prior] to [length(S.friendly)]"
	if(S.pack != original || las.power_supply || !S.arm())
		errors += "pack transfer or arming"
	S.disarm()
	if(S.processing_flags & MACHINERY_PROCESS_SELF)
		errors += "safe sentry still processing"
	S.pack.charge = 0
	S.charge_start = world.time - 3 SECONDS
	if(S.remaining() || S.pack.charge != 15 || S.remaining())
		errors += "Early or repeated las charge [S.pack.charge]"
	S.charge_start -= 1 SECOND
	if(S.remaining() != 1 || !S.arm())
		errors += "Kantrael recharge [S.pack.charge]"
	S.pack.charge = 0
	S.Process()
	if(!S.armed || !S.recharging)
		errors += "Drained las sentry stopped watching"
	S.charge_start -= 31 SECONDS
	S.Process()
	if(!S.recharging || S.remaining() != S.pattern.burst_size - 1)
		errors += "Premature restart [S.pack.charge]"
	S.charge_start -= 1 SECOND
	S.Process()
	if(S.recharging || S.remaining() != S.pattern.burst_size)
		errors += "Burst recharge [S.pack.charge]"
	S.disarm()
	var/obj/item/gun/projectile/automatic/autogun/rifle = new(site, TRUE)
	var/obj/machinery/field_turret/B = mount_field_gun(site, rifle, NORTH)
	B.pack = new(B)
	var/obj/item/ammo_magazine/handful/loose = new(site, /obj/item/ammo_casing/autogun/ap, 10)
	var/obj/item/ammo_casing/first = loose.stored_ammo[1]
	H.put_in_active_hand(loose)
	B.use_tool(loose, H)
	if(!QDELETED(loose) || B.remaining() != 10 || first.loc != B)
		errors += "Loose rounds [B.remaining()]"
	var/obj/item/ammo_magazine/autogun/mag = new(site, TRUE)
	var/obj/item/ammo_magazine/handful/extra = new(site, /obj/item/ammo_casing/autogun/kp, 10)
	extra.transfer_rounds(mag)
	H.put_in_active_hand(mag)
	B.arm()
	B.use_tool(mag, H)
	if(QDELETED(mag) || B.remaining() != 10)
		errors += "Armed reload"
	B.disarm()
	B.use_tool(mag, H)
	if(!QDELETED(mag) || B.remaining() != 21 || B.feed[11]?.type != /obj/item/ammo_casing/autogun || !istype(B.feed[21], /obj/item/ammo_casing/autogun/kp))
		errors += "Magazine bonus or special rounds [B.remaining()]"
	var/obj/item/ammo_magazine/autogunheavy/wrong = new(site)
	H.put_in_active_hand(wrong)
	B.use_tool(wrong, H)
	if(QDELETED(wrong) || B.remaining() != 21)
		errors += "Wrong magazine consumed"
	qdel(wrong)
	qdel(B)
	var/obj/machinery/field_turret/sniper = new(site)
	sniper.install(new /obj/item/gun/energy/longlas/krieg/suppressed(site))
	sniper.set_dir(NORTH)
	var/turf/outer = locate(site.x, site.y + 9, site.z)
	if(sniper.icon_state != "precision" || sniper.pattern.burst_size != 1 || sniper.pattern.accuracy_bonus <= 0 || !sniper.in_arc(outer) || sniper.in_arc(get_step(outer, NORTH)) || S.in_arc(get_step(outer, SOUTH)))
		errors += "Longlas profile or range"
	other.forceMove(outer)
	sniper.setting = "Pheromone Detection"
	sniper.imprint()
	if(!sniper.eligible(other))
		errors += "Longlas imprint extended beyond seven tiles"
	qdel(sniper)
	qdel(slate)
	qdel(H)
	qdel(other)
	qdel(S)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Sentry checks passed.")
	return TRUE

/datum/unit_test/armor_maintenance
	name = "Automatic durability and tape supply"

/datum/unit_test/armor_maintenance/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/obj/item/clothing/suit/armor/astartes/suit = new(site)
	var/obj/item/clothing/head/helmet/astartes/helm = new(site)
	for(var/key in list("melee", "bullet", "laser", "energy", "bomb", "bio", "rad"))
		if(helm.armor[key] != suit.armor[key] - 1)
			errors += "Mark VII [key] [helm.armor[key]] vs [suit.armor[key]]"
	if(suit.armor_durability() != 800 || helm.armor_durability() != 800)
		errors += "Mark VII durability [suit.armor_durability()]/[helm.armor_durability()]"
	var/obj/item/clothing/suit/armor/grim/cadian/conscript/light = new(site)
	var/obj/item/clothing/suit/armor/grim/cadian/regular = new(site)
	var/obj/item/clothing/suit/armor/grim/cadian/heavy/heavy = new(site)
	if(light.armor_durability() >= regular.armor_durability() || regular.armor_durability() >= heavy.armor_durability())
		errors += "Cadian grades [light.armor_durability()]/[regular.armor_durability()]/[heavy.armor_durability()]"
	var/obj/item/tape_roll/roll = new(site)
	roll.strips_left = 2
	roll.handle_post_surgery()
	if(roll.strips_left != 1)
		errors += "surgery [roll.strips_left]"
	var/singleton/crafting_stage/tape/stage = GET_SINGLETON(/singleton/crafting_stage/tape/makeshift_splint)
	if(!stage.consume(null, roll, null) || !QDELETED(roll))
		errors += "last strip"
	for(var/obj/item/I in list(suit, helm, light, regular, heavy, roll))
		if(!QDELETED(I))
			qdel(I)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Maintenance passed.")

/datum/unit_test/armor_repair
	name = "Armour repairs"

/datum/unit_test/armor_repair/start_test()
	var/list/errors = list()
	var/turf/T = get_safe_turf()
	var/mob/living/carbon/human/H = new(T, SPECIES_HUMAN)
	H.skillset.skill_list[SKILL_CONSTRUCTION] = SKILL_LEGEND // Test durability without a failed patch.
	var/obj/item/clothing/suit/armor/grim/cadian/S = new(T)
	var/obj/item/clothing/accessory/armor_plate/flakheavy/P = locate() in S.accessories
	var/obj/item/clothing/head/helmet/flak/carapace/helm = new(T)
	var/obj/item/tape_roll/tape = new(T)
	var/obj/item/screwdriver/driver = new(T)
	var/obj/item/wrench/wrench = new(T)
	var/obj/item/weldingtool/welder = new(T)
	var/obj/item/stack/material/steel/steel = new(T, 3)
	var/obj/item/stack/material/cloth/cloth = new(T, 3)
	var/obj/item/stack/material/plasteel/plasteel = new(T, 3)
	var/obj/item/stack/material/rods/rods = new(T, 3)
	var/obj/item/stack/material/armourplas/laminate = new(T, 2)
	var/maximum = S.armor_durability()
	if(!maximum || !findtext(S.armor_condition(), "100%") || S.armor_repair_step())
		errors += "pristine [S.armor_condition()]"
	S.armor_wear = maximum * 0.51
	if(S.finish_armor_repair(tape, H))
		errors += "tape below 50%"
	S.armor_wear = maximum * 0.5
	if(!S.finish_armor_repair(tape, H) || abs(S.armor_wear - maximum * 0.46) > 0.01)
		errors += "tape wear [S.armor_wear]"
	for(var/i in 1 to 6)
		S.finish_armor_repair(tape, H)
	if(S.armor_wear != maximum * 0.25 || S.finish_armor_repair(tape, H) || tape.strips_left != initial(tape.strips_left) - 7)
		errors += "tape cap [S.armor_wear]"
	S.armor_wear = 65
	if(S.finish_armor_repair(cloth, H) || !S.finish_armor_repair(driver, H) || S.finish_armor_repair(steel, H) || !findtext(S.armor_repair_hint(), "cloth"))
		errors += "flak preparation"
	if(!S.finish_armor_repair(cloth, H) || S.armor_wear != 35 || cloth.amount != 2 || !S.finish_armor_repair(wrench, H))
		errors += "flak first patch"
	if(S.finish_armor_repair(rods, H) || !S.finish_armor_repair(steel, H) || S.armor_wear || steel.amount != 2 || S.armor_repair_index != 1)
		errors += "flak second patch"
	helm.armor_wear = 120
	if(!helm.finish_armor_repair(wrench, H) || !helm.finish_armor_repair(plasteel, H) || helm.armor_wear != 20 || !helm.armor_repair_matches(wrench))
		errors += "helmet [helm.armor_wear] next [helm.armor_repair_step()]"
	if(!helm.finish_armor_repair(wrench, H) || !helm.finish_armor_repair(laminate, H) || helm.armor_wear || laminate.amount != 1)
		errors += "helmet laminate"
	qdel(laminate)
	if(!P)
		errors += "missing Cadian insert"
	else
		P.armor_wear = 80
		if(P.armor_repair_access(H) || P.can_tape_armor())
			errors += "fitted insert"
		S.remove_accessory(null, P)
		P.forceMove(T)
		if(P.finish_armor_repair(welder, H))
			errors += "cold welder"
		welder.welding = TRUE
		var/fuel = welder.get_fuel()
		if(!P.finish_armor_repair(welder, H) || welder.get_fuel() != fuel - 1 || !P.finish_armor_repair(plasteel, H) || P.armor_wear != 30)
			errors += "plate [P.armor_wear], fuel [welder.get_fuel()]"
		P.armor_wear = P.armor_durability()
		if(!P.ruined_insert() || P.armor_repair_step() || P.finish_armor_repair(welder, H) || P.finish_armor_repair(steel, H))
			errors += "ruined plate"
	S.armor_wear = maximum
	H.equip_to_slot_if_possible(S, slot_wear_suit)
	if(H.wear_suit != S || S.finish_armor_repair(driver, H))
		errors += "worn suit"
	for(var/datum/D in list(P, S, helm, tape, driver, wrench, welder, steel, cloth, plasteel, rods, H))
		if(!QDELETED(D))
			qdel(D)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Repairs passed.")

/datum/unit_test/attribute_scores
	name = "SKILLS - Score curves, saves and independent modifiers"

/datum/unit_test/attribute_scores/start_test()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	var/list/errors = list()
	var/list/force = list(1.36, 1.47, 1.56, 1.64, 1.74, 1.90, 2.10, 2.30)
	var/list/reduction = list(0, 0.05, 0.05, 0.08, 0.13, 0.16, 0.21, 0.29)
	var/list/costs = list(0, 2, 2, 4, 6, 8, 12, 16)
	var/singleton/hierarchy/skill/strength = GET_SINGLETON(SKILL_STRENGTH)
	var/singleton/hierarchy/skill/combat = GET_SINGLETON(SKILL_COMBAT)
	for(var/rank = SKILL_UNSKILLED to SKILL_DEMIGOD)
		for(var/path in list(SKILL_COMBAT, SKILL_STRENGTH, SKILL_VIGOR, SKILL_WILLPOWER))
			H.skillset.skill_list[path] = rank
		if(H.get_scaled_skill(SKILL_VIGOR) != rank || H.melee_force_multiplier() != force[rank] || get_combat_skill_reduction(H) != reduction[rank])
			errors += "physical curves at [rank]"
		if(strength.get_cost(rank) + combat.get_cost(rank) != costs[rank])
			errors += "training cost at [rank]"
		var/old_bonus = min(12, 2 * (rank - 1))
		// Hold Person, Mass Hold Person and the five rite costs use rebased DCs.
		for(var/dc = 5 to 19)
			var/wins = 0
			for(var/a = 1 to 10)
				for(var/b = 1 to 10)
					if(H.psi_will_save(dc, contest_roll(a, b)))
						wins++
			var/old_chance = clamp((21 + old_bonus - (dc + 4)) * 5, 5, 95)
			if(abs(wins - old_chance) > 4)
				errors += "rank [rank], DC [dc], [wins]% vs [old_chance]%"
	H.skillset.skill_list[SKILL_WILLPOWER] = SKILL_MASTER
	for(var/score = ATTRIBUTE_MIN to ATTRIBUTE_MAX)
		H.set_attribute_modifier("sample", list(SKILL_WILLPOWER = score - 18))
		if(H.get_attribute(SKILL_WILLPOWER) != score || H.get_skill_value(SKILL_WILLPOWER) != SKILL_MASTER || attribute_roll_modifier(score) != round(score / 2) - 5)
			errors += "score [score], training [H.get_skill_value(SKILL_WILLPOWER)]"
	H.remove_attribute_modifier("sample")
	H.set_attribute_modifier("food", list(SKILL_WILLPOWER = 1))
	var/list/old = H.attribute_modifiers["food"]
	H.set_attribute_modifier("food", list(SKILL_WILLPOWER = 2))
	if(H.remove_attribute_modifier("food", old) || H.get_attribute(SKILL_WILLPOWER) != 20 || H.max_sanity != 113.5)
		errors += "refresh [H.get_attribute(SKILL_WILLPOWER)], sanity [H.max_sanity]"
	H.set_attribute_modifier("gift", list(SKILL_WILLPOWER = 12))
	H.set_attribute_modifier("injury", list(SKILL_WILLPOWER = -3))
	if(H.get_attribute(SKILL_WILLPOWER) != 29)
		errors += "overflow [H.get_attribute(SKILL_WILLPOWER)]"
	H.remove_attribute_modifier("food")
	H.remove_attribute_modifier("gift")
	if(H.get_attribute(SKILL_WILLPOWER) != 15)
		errors += "source removal [H.get_attribute(SKILL_WILLPOWER)]"
	H.skillset.skill_list[SKILL_STRENGTH] = SKILL_TRAINED
	H.skillset.skill_list[SKILL_COMBAT] = SKILL_MASTER
	if(abs(H.melee_force_multiplier() - 1.624) > 0.0001 || H.attribute_check(SKILL_STRENGTH, 11, 10) || !H.attribute_check(SKILL_STRENGTH, 11, 11))
		errors += "split damage [H.melee_force_multiplier()] or Strength DC 11"
	H.set_attribute_modifier("strength", list(SKILL_STRENGTH = 2))
	if(abs(H.melee_force_multiplier() - 1.65) > 0.0001 || H.attribute_check(SKILL_STRENGTH, 16, 14) || !H.attribute_check(SKILL_STRENGTH, 16, 15))
		errors += "fractional damage [H.melee_force_multiplier()] or Strength DC 16"
	var/list/expected = list(94, 99, 100)
	for(var/rank = SKILL_TRAINED to SKILL_MASTER)
		H.skillset.skill_list[SKILL_COMBAT] = rank
		var/attempts = 0
		var/tasks = 0
		var/tied = 0
		for(var/a = 1 to 10)
			for(var/b = 1 to 10)
				attempts += H.skill_attempt(SKILL_COMBAT, SKILL_TRAINED, a + b)
				tasks += !H.skill_fail_prob(SKILL_COMBAT, 60, SKILL_TRAINED, dice = a + b)
				tied += contest_roll(a, b) >= contest_dc(11)
		if(attempts != expected[rank - 2] || attempts != tasks || tied != 50)
			errors += "rank [rank], attempts [attempts], tasks [tasks], tied [tied]"
	H.skillset.skill_list[SKILL_COMPUTER] = SKILL_BASIC
	H.set_attribute_modifier("borrowed", list(SKILL_COMPUTER = 24))
	if(H.skill_attempt(SKILL_COMPUTER, SKILL_MASTER, 20) || H.override_target(DICE_INQUISITION) <= 20 || H.override_target(DICE_MAXIMUM, TRUE) <= 20)
		errors += "borrowed training"
	qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Scores matched.")
	return TRUE

/datum/unit_test/instruction
	name = "SKILLS - Instruction and round limits"

/datum/unit_test/instruction/start_test()
	var/list/errors = list()
	var/singleton/hierarchy/skill/guns = GET_SINGLETON(SKILL_GUNS)
	var/singleton/hierarchy/skill/blade = GET_SINGLETON(SKILL_COMBAT)
	var/list/counts = list(0, 3, 5, 9, 13, 17)
	for(var/rank = SKILL_BASIC to SKILL_LEGEND)
		var/mob/living/carbon/human/T = new(null, SPECIES_HUMAN)
		var/mob/living/carbon/human/P = new(null, SPECIES_HUMAN)
		var/mob/living/carbon/human/A = new(null, SPECIES_HUMAN)
		var/datum/mind/teacher = new
		var/datum/mind/pupil = new
		var/datum/mind/other = new
		T.mind = teacher
		teacher.current = T
		P.mind = pupil
		pupil.current = P
		A.mind = other
		other.current = A
		var/start = RANK_SCORE(rank)
		var/goal = start + ATTRIBUTE_PER_RANK
		P.skillset.skill_list[SKILL_GUNS] = rank
		P.skillset.skill_list[SKILL_COMBAT] = SKILL_BASIC
		A.skillset.skill_list[SKILL_GUNS] = SKILL_BASIC
		A.skillset.skill_list[SKILL_COMBAT] = SKILL_MASTER
		T.skillset.skill_list[SKILL_GUNS] = rank + 1
		T.set_attribute_modifier("equipment", list(SKILL_GUNS = 10))
		T.buff_skill(list(SKILL_GUNS = 1))
		if(teacher.instruction_goal(pupil, guns) || teacher.instruction_goal(teacher, guns))
			errors += "rank [rank] temporary or self training"
		T.skillset.skill_list[SKILL_GUNS] = rank + 2
		pupil.in_lesson = TRUE
		if(teacher.finish_instruction(pupil, guns) || pupil.study || teacher.instruction_pupil)
			errors += "rank [rank] simultaneous instruction"
		teacher.in_lesson = TRUE
		resolve_instruction(T, P, teacher, pupil, guns)
		if(teacher.in_lesson || pupil.in_lesson || teacher.next_instruction || pupil.next_instruction || pupil.study)
			errors += "rank [rank] disconnected lesson committed"
		for(var/session = 1 to counts[rank])
			if(!teacher.finish_instruction(pupil, guns))
				errors += "rank [rank] refused session [session]"
				break
			var/expected = start + (session == 1 ? 0 : (rank == SKILL_BASIC ? 2 * (session - 1) : round((session - 1) / (rank - 2))))
			if(P.skillset.training_score(SKILL_GUNS) != expected || P.skillset.base_score(SKILL_GUNS) != start)
				errors += "rank [rank] session [session] got [P.skillset.training_score(SKILL_GUNS)], expected [expected]"
			if(teacher.next_instruction != world.time + 3 MINUTES || pupil.next_instruction != teacher.next_instruction || teacher.finish_instruction(pupil, guns))
				errors += "rank [rank] cooldown"
			pupil.next_instruction = 0
			teacher.next_instruction = 0
			if(teacher.instruction_goal(other, guns) || other.instruction_goal(pupil, blade))
				errors += "rank [rank] changed pupil or subject"
		if(teacher.finish_instruction(pupil, guns) || P.skillset.training_score(SKILL_GUNS) != goal)
			errors += "rank [rank] exceeded course"
		if(rank == SKILL_TRAINED)
			if(pupil.instruction_goal(other, guns))
				errors += "relayed a lesson"
			P.buff_skill(list(SKILL_GUNS = 0.5), buff_type = /datum/skill_buff/antag)
			if(P.skillset.training_score(SKILL_GUNS) != goal || P.skillset.invested_score(SKILL_GUNS) != start + 2)
				errors += "delayed purchases bypassed training cap"
			var/mob/living/carbon/human/replacement = new(null, SPECIES_HUMAN)
			pupil.transfer_to(replacement)
			if(replacement.skillset.training_score(SKILL_GUNS) != goal || P.skillset.training_score(SKILL_GUNS) != start || other.instruction_goal(pupil, blade))
				errors += "mind transfer lost course or left points behind"
			qdel(replacement)
		qdel(P)
		qdel(T)
		qdel(A)
		qdel(teacher)
		qdel(pupil)
		qdel(other)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Lessons matched.")
	return TRUE

/datum/unit_test/attribute_labels
	name = "SKILLS - Effective rank labels"

/datum/unit_test/attribute_labels/start_test()
	var/list/errors = list()
	var/list/names = list("Unskilled", "Basic", "Trained", "Experienced", "Master", "Legend", "Primaris", "Demigod", "Godlike")
	var/list/starts = list(1, 6, 10, 14, 18, 22, 26, 30, 36)
	var/guide = attribute_rank_guide()
	for(var/i = 1 to length(names))
		var/last = i == length(names) ? 40 : starts[i + 1] - 1
		if(!findtext(guide, "[names[i]] [starts[i]]-[last]"))
			errors += "missing [names[i]] in [guide]"
		for(var/score = starts[i] to last)
			if(attribute_rank_name(score) != names[i] || attribute_rank(score) != min(i, SKILL_DEMIGOD))
				errors += "score [score] labelled [attribute_rank_name(score)] with rank [attribute_rank(score)]"
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	H.skillset.skill_list[SKILL_STRENGTH] = SKILL_MASTER
	H.set_attribute_modifier("test", list(SKILL_STRENGTH = 18))
	var/singleton/hierarchy/skill/S = GET_SINGLETON(SKILL_STRENGTH)
	var/list/live = H.skillset.get_nano_row(S)
	var/list/admin = H.skillset.get_nano_row(S, admin = TRUE)
	if(live["rank"] != "Godlike" || live["training_rank"] != "Master" || live["training"] != 18 || live["number"] != 36 || H.skill_check(SKILL_STRENGTH, SKILL_LEGEND))
		errors += "live [json_encode(live)]"
	if(!findtext(admin["score"], "Godlike 36") || length(S.levels) != SKILL_DEMIGOD || S.point_price(30))
		errors += "admin score [admin["score"]] or training ceiling"
	qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Rank labels matched.")
	return TRUE

/datum/unit_test/attribute_progression
	name = "SKILLS - Oath progression and removal"

/datum/unit_test/attribute_progression/start_test()
	var/list/errors = list()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	var/datum/mind/M = new
	H.mind = M
	M.current = H
	var/list/paths = list(/datum/blood_oath = SKILL_STRENGTH, /datum/chaos_oath/nurgle = SKILL_VIGOR, /datum/chaos_oath/tzeentch = SKILL_WILLPOWER, /datum/chaos_oath/slaanesh = SKILL_COMBAT)
	for(var/path in paths)
		var/datum/chaos_oath/O = new path
		M.chaos_oath = O
		var/skill = paths[path]
		for(var/rank = SKILL_BASIC to SKILL_LEGEND)
			H.skillset.skill_list[skill] = rank
			var/stage = 0
			for(var/favour in list(0, 15, 40, 75, 125))
				stage++
				O.favour = favour
				O.apply_favour(H)
				O.apply_favour(H)
				var/passive = RANK_SCORE(rank) + (favour >= 40)
				if(H.get_attribute(skill) != passive || H.get_skill_value(skill) != rank)
					errors += "[path] passive [rank] at [favour] gave [H.get_attribute(skill)]"
				H.apply_chaos_boon(O)
				H.apply_chaos_boon(O)
				var/paid = O.boon_rite && stage >= 2 ? RANK_SCORE(rank) + stage : passive
				if(H.get_attribute(skill) != paid || H.get_skill_value(skill) != rank)
					errors += "[path] rite [rank] at [favour] gave [H.get_attribute(skill)], expected [paid]"
				H.end_chaos_boon()
				if(H.get_attribute(skill) != passive)
					errors += "[path] after expiry [H.get_attribute(skill)]"
			M.leave_chaos_body()
			if(H.get_attribute(skill) != RANK_SCORE(rank))
				errors += "[path] left [H.get_attribute(skill)] at [rank]"
		if(O.boon_rite)
			H.skillset.skill_list[skill] = SKILL_BASIC
			O.favour = 15
			O.apply_favour(H)
			H.apply_chaos_boon(O)
			O.favour = 125
			O.apply_favour(H)
			if(H.get_attribute(skill) != 8)
				errors += "[path] upgraded without payment"
			H.apply_chaos_boon(O)
			H.skillset.skill_list[skill] = SKILL_LEGEND
			H.skillset.on_levels_change()
			if(H.get_attribute(skill) != 27)
				errors += "[path] spent points during rite, got [H.get_attribute(skill)]"
			M.leave_chaos_body()
			if(H.get_attribute(skill) != 22 || H.chaos_boon_expires)
				errors += "[path] retained blessing on departure"
		M.chaos_oath = null
		qdel(O)
	qdel(H)
	qdel(M)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Oaths matched.")
	return TRUE

/datum/unit_test/attribute_limits
	name = "SKILLS - Training, rites and assisted Strength"

/datum/unit_test/attribute_limits/start_test()
	var/list/errors = list()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	var/datum/mind/M = new
	M.current = H
	H.mind = M
	var/datum/blood_oath/O = new
	M.chaos_oath = O
	O.favour = 125
	H.skillset.skill_list[SKILL_STRENGTH] = SKILL_LEGEND
	O.apply_favour(H)
	H.apply_chaos_boon(O)
	H.GrantTrait(/singleton/trait/general/hard_labour, TRAIT_LEVEL_EXISTS, "work")
	if(H.get_attribute(SKILL_STRENGTH) != 28)
		errors += "mortal [H.get_attribute(SKILL_STRENGTH)]"
	H.set_attribute_modifier("drain", list(SKILL_STRENGTH = -4))
	if(H.get_attribute(SKILL_STRENGTH) != 24)
		errors += "drained [H.get_attribute(SKILL_STRENGTH)]"
	H.remove_attribute_modifier("drain")
	M.leave_chaos_body()
	M.chaos_oath = null
	H.set_species(SPECIES_OGRYN)
	if(H.get_attribute(SKILL_STRENGTH) != 26)
		errors += "Ogryn Guard [H.get_attribute(SKILL_STRENGTH)]"
	M.chaos_oath = O
	O.apply_favour(H)
	H.apply_chaos_boon(O)
	if(H.get_attribute(SKILL_STRENGTH) != 31)
		errors += "Ogryn with rite [H.get_attribute(SKILL_STRENGTH)]"
	M.leave_chaos_body()
	H.RevokeTrait(/singleton/trait/general/hard_labour, "work")
	H.set_species(SPECIES_ASTARTES)
	O.apply_favour(H)
	H.apply_chaos_boon(O)
	if(H.get_attribute(SKILL_STRENGTH) != 31)
		errors += "Astartes with rite [H.get_attribute(SKILL_STRENGTH)]"
	M.leave_chaos_body()
	M.chaos_oath = null
	var/list/grades = list(/singleton/power_armour/civilian = 1, /singleton/power_armour/civilian/paladin = 2, /singleton/power_armour = 2, /singleton/power_armour/militarum = 2, /singleton/power_armour/astartes = 3, /singleton/power_armour/relic = 4)
	for(var/path in grades)
		var/singleton/power_armour/grade = GET_SINGLETON(path)
		H.set_physiology_modifiers("power_armour", grade.modifiers)
		if(H.get_attribute(SKILL_STRENGTH) != 26 + grades[path] || H.get_attribute(SKILL_STRENGTH, TRUE) != 26)
			errors += "[path] assisted [H.get_attribute(SKILL_STRENGTH)]"
		H.set_physiology_modifiers("servo_boost", list("attributes" = list(SKILL_STRENGTH = 1), "sprint_only" = TRUE))
		if(H.get_attribute(SKILL_STRENGTH) != 27 + grades[path])
			errors += "[path] overclocked [H.get_attribute(SKILL_STRENGTH)]"
		H.set_physiology_modifiers("servo_boost", null)
	H.set_physiology_modifiers("power_armour", null)
	M.leave_chaos_body()
	M.chaos_oath = null
	// Use the fixed profile without claiming the round's sole Patriarch.
	H.set_species(SPECIES_PURESTRAIN)
	H.ensure_job_species()
	var/datum/species/patriarch = all_species[SPECIES_PATRIARCH]
	H.species.fixed_skillset = patriarch.fixed_skillset
	H.reset_skillset()
	H.set_attribute_modifier("adaptation", list(SKILL_STRENGTH = 2))
	if(H.get_attribute(SKILL_STRENGTH) != 36)
		errors += "Patriarch [H.get_attribute(SKILL_STRENGTH)]"
	qdel(H)
	qdel(M)
	qdel(O)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Limits matched.")
	return TRUE

/datum/unit_test/equipment_attributes
	name = "EQUIPMENT - Effective scores, handling and resistance"

/datum/unit_test/equipment_attributes/start_test()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/list/errors = list()
	H.skillset.skill_list[SKILL_STRENGTH] = SKILL_EXPERIENCED
	H.skillset.skill_list[SKILL_COMBAT] = SKILL_EXPERIENCED
	H.skillset.skill_list[SKILL_GUNS] = SKILL_TRAINED
	H.skillset.skill_list[SKILL_WILLPOWER] = SKILL_LEGEND
	var/obj/item/gun/projectile/pistol/pistol = new(site)
	var/obj/item/material/twohanded/ravenor/lashoftorment/lash = new(site)
	lash.quality = QUALITY_MASTERWORK
	if(abs(lash.torment_force(H) - 43.4) > 0.01)
		errors += "Masterwork lash [lash.torment_force(H)]"
	lash.quality = QUALITY_AVERAGE
	if(abs(lash.torment_force(H) - 43) > 0.01 || pistol.reload_delay(H, 10) != 10)
		errors += "base lash [lash.torment_force(H)] or reload [pistol.reload_delay(H, 10)]"
	H.skillset.skill_list[SKILL_GUNS] = SKILL_BASIC
	if(pistol.reload_delay(H, 10) <= 10)
		errors += "Basic reload [pistol.reload_delay(H, 10)]"
	H.skillset.skill_list[SKILL_GUNS] = SKILL_TRAINED
	var/hold = H.will_save_target(15)
	if(H.hypnotic_gaze_resistance() != 95)
		errors += "Legend gaze [H.hypnotic_gaze_resistance()]"
	H.set_attribute_modifier("gear", list(SKILL_STRENGTH = 26, SKILL_GUNS = 20, SKILL_WILLPOWER = -12))
	if(abs(H.grip_assistance() - 0.9) > 0.001 || lash.torment_force(H) <= 43 || pistol.reload_delay(H, 10) != 6.5)
		errors += "maximum grip [H.grip_assistance()], lash [lash.torment_force(H)], reload [pistol.reload_delay(H, 10)]"
	if(H.will_save_target(15) <= hold || H.hypnotic_gaze_resistance() != 40)
		errors += "drained Hold [H.will_save_target(15)] or gaze [H.hypnotic_gaze_resistance()]"
	H.set_attribute_modifier("gear", list(SKILL_STRENGTH = -10, SKILL_WILLPOWER = 4))
	H.mob_size = MOB_LARGE
	if(H.grip_assistance() != 0.2 || H.hypnotic_gaze_resistance() != 100)
		errors += "large grip [H.grip_assistance()] or Primaris gaze [H.hypnotic_gaze_resistance()]"
	H.remove_attribute_modifier("gear")
	H.mob_size = MOB_MEDIUM
	var/obj/item/powerfist/fist = new(site)
	var/mob/living/carbon/human/T = new(site, SPECIES_HUMAN)
	T.skillset.skill_list[SKILL_STRENGTH] = SKILL_TRAINED
	T.skillset.skill_list[SKILL_VIGOR] = SKILL_TRAINED
	if(fist.launch_distance(T, H, 0) != 5 || fist.launch_distance(T, H, 1) || fist.launch_distance(T, H, 0.6) != 2)
		errors += "ordinary launch [fist.launch_distance(T, H, 0)]"
	T.status_flags |= GODMODE
	if(fist.apply_hit_effect(T, H, BP_CHEST) || lash.apply_hit_effect(T, H, BP_CHEST))
		errors += "weapon effect on protected target"
	T.status_flags &= ~GODMODE
	T.mob_size = MOB_HUGE
	T.set_attribute_modifier("size", list(SKILL_STRENGTH = 30, SKILL_VIGOR = 30))
	if(fist.launch_distance(T, H, 0))
		errors += "huge launch [fist.launch_distance(T, H, 0)]"
	qdel(T)
	qdel(fist)
	qdel(lash)
	qdel(pistol)
	qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Handling matched.")
	return TRUE

/datum/unit_test/augment_attributes
	name = "AUGMENTS - Paired muscles and head boosters"

/datum/unit_test/augment_attributes/start_test()
	var/list/errors = list()
	for(var/first in list(BP_L_LEG, BP_R_LEG))
		var/mob/living/carbon/human/H = new(get_safe_turf(), SPECIES_HUMAN)
		H.skillset.skill_list[SKILL_STRENGTH] = SKILL_MASTER
		H.skillset.skill_list[SKILL_VIGOR] = SKILL_MASTER
		var/obj/item/organ/internal/augment/boost/muscle/left = new
		var/obj/item/organ/internal/augment/boost/muscle/right = new
		var/obj/item/organ/internal/augment/boost/muscle/extra = new
		var/obj/item/organ/external/L = H.get_organ(BP_L_LEG)
		var/obj/item/organ/external/R = H.get_organ(BP_R_LEG)
		left.surgery_configure(H, H, L)
		if(!left.replaced(H, L, TRUE) || left.get_acrobatics_modifier() || H.get_attribute(SKILL_VIGOR) != 18)
			errors += "single leg [H.get_attribute(SKILL_VIGOR)]"
		right.surgery_configure(H, H, R)
		if(!right.replaced(H, R, TRUE) || extra.can_install_on(H, H) || !right.get_acrobatics_modifier() || H.get_attribute(SKILL_VIGOR) != 20 || H.get_attribute(SKILL_STRENGTH) != 19)
			errors += "pair [H.get_attribute(SKILL_VIGOR)]/[H.get_attribute(SKILL_STRENGTH)]"
		left.status |= ORGAN_BROKEN
		right.sync_boost()
		if(H.get_attribute(SKILL_VIGOR) != 18 || right.get_acrobatics_modifier())
			errors += "broken pair"
		left.status &= ~ORGAN_BROKEN
		left.sync_boost()
		if(H.get_attribute(SKILL_VIGOR) != 20)
			errors += "repaired pair"
		var/obj/item/organ/internal/augment/boost/muscle/removed = first == BP_L_LEG ? left : right
		removed.removed(H)
		if(left.other || right.other || H.get_attribute(SKILL_VIGOR) != 18 || H.get_attribute(SKILL_STRENGTH) != 18)
			errors += "lingering pair after removing [first]"
		var/skill = first == BP_L_LEG ? SKILL_GUNS : SKILL_COMBAT
		H.skillset.skill_list[skill] = SKILL_MASTER
		var/obj/item/organ/internal/augment/boost/head = first == BP_L_LEG ? new /obj/item/organ/internal/augment/boost/shooting : new /obj/item/organ/internal/augment/boost/reflex
		var/obj/item/organ/external/skull = H.get_organ(BP_HEAD)
		head.surgery_configure(H, H, skull)
		if(!head.replaced(H, skull, TRUE) || H.get_attribute(skill) != 20 || H.get_skill_value(skill) != SKILL_MASTER)
			errors += "[skill] boost [H.get_attribute(skill)]"
		head.status |= ORGAN_BROKEN
		head.sync_boost()
		if(H.get_attribute(skill) != 16)
			errors += "[skill] injury [H.get_attribute(skill)]"
		head.status &= ~ORGAN_BROKEN
		head.sync_boost()
		if(H.get_attribute(skill) != 20)
			errors += "[skill] repair [H.get_attribute(skill)]"
		head.removed(H)
		if(H.get_attribute(skill) != 18)
			errors += "[skill] removal [H.get_attribute(skill)]"
		qdel(head)
		qdel(removed)
		qdel(extra)
		qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Boosts matched.")
	return TRUE

/datum/unit_test/creature_projectiles
	name = "Combat - Creature projectile defence"

/datum/unit_test/creature_projectiles/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/mob/living/simple_animal/hostile/daemon/hulk/D = new(site)
	var/obj/item/projectile/bullet/pistol/round = new(site)
	round.damage = 32
	round.agony = 300
	round.armor_penetration = 0
	round.penetrating = 2
	D.dodgey = 100
	if(D.bullet_act(round, BP_CHEST) != PROJECTILE_FORCE_MISS || D.health != D.maxhealth || D.poise != 100 || D.paralysis || round.penetrating != 2)
		errors += "dodge [D.health] hp, [D.poise] poise, paralysis [D.paralysis], penetration [round.penetrating]"
	D.lying = TRUE
	D.bullet_act(round, BP_CHEST)
	var/expected = 100 - impact_poise_loss(32, D.impact_support(), D.impact_resistance(), null, round)
	if(D.health != D.maxhealth || D.paralysis || round.penetrating || abs(D.poise - expected) > 0.01)
		errors += "block [D.health] hp, [D.poise] of [expected] poise, paralysis [D.paralysis], penetration [round.penetrating]"
	D.lying = FALSE
	D.dodgey = 0
	round.agony = 0
	round.armor_penetration = D.natural_armor["bullet"]
	D.bullet_act(round, BP_CHEST)
	var/loss = D.maxhealth - D.health
	if(loss < 11.19 || loss > 20.81 || abs(D.poise - (2 * expected - 100)) > 0.01)
		errors += "penetration [loss] damage, [D.poise] poise"

	var/obj/item/projectile/beam/lasgun/las = new(site)
	las.damage = 32
	las.armor_penetration = 0
	var/before = D.health
	var/poise = D.poise
	D.bullet_act(las)
	if(D.health != before || D.poise != poise)
		errors += "blocked las [before - D.health] damage, [poise - D.poise] poise"
	las.armor_penetration = 12
	D.bullet_act(las)
	loss = before - D.health
	// A mostly stopped laser spreads the burn over a wider area.
	var/partial = (las.damage - (D.natural_armor["laser"] - las.armor_penetration)) * FLUIDLOSS_CONC_BURN / FLUIDLOSS_WIDE_BURN / 1.5
	if(loss < partial * 0.7 - 0.01 || loss > partial * 1.3 + 0.01 || D.poise != poise)
		errors += "partial las [loss] damage, [poise - D.poise] poise"
	las.damage_flags = DAMAGE_FLAG_ENERGY
	las.armor_penetration = 5
	before = D.health
	D.bullet_act(las)
	if(D.health != before)
		errors += "energy block [before - D.health]"

	round.armor_penetration = 10
	round.engraved_rune = /singleton/trait/general/pentagrammatic_knowledge
	before = D.health
	D.bullet_act(round)
	loss = before - D.health
	var/marked = (round.damage * 1.5 - (D.natural_armor["bullet"] - round.armor_penetration * 1.15)) / 2
	if(loss < marked * 0.7 - 0.01 || loss > marked * 1.3 + 0.01)
		errors += "engraved round [loss] damage"

	var/mob/living/simple_animal/hostile/human/heretic/N = new(site)
	N.dodgey = 0
	round.armor_penetration = 0
	N.bullet_act(round)
	loss = N.maxhealth - N.health
	if(loss < 4.19 || loss > 7.81)
		errors += "heretic [loss] damage"
	var/mob/living/simple_animal/animal = new(site)
	animal.maxhealth = 100
	animal.health = 100
	animal.bullet_act(round)
	loss = animal.maxhealth - animal.health
	if(loss < 11.19 || loss > 20.81)
		errors += "unarmoured [loss] damage"
	qdel(animal)
	qdel(N)
	qdel(round)
	qdel(las)
	qdel(D)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Impacts matched.")
	return TRUE

/datum/unit_test/melee_attributes
	name = "SKILLS - Melee force and creature defence"

/datum/unit_test/melee_attributes/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	H.zone_sel = new /obj/screen/zone_sel(null)
	H.zone_sel.selecting = BP_CHEST
	H.a_intent = I_HURT
	H.skillset.skill_list[SKILL_STRENGTH] = SKILL_TRAINED
	H.skillset.skill_list[SKILL_COMBAT] = SKILL_MASTER
	var/obj/item/psychic_power/psiblade/blade = new(H)
	H.put_in_active_hand(blade)
	if(abs(H.melee_force_multiplier(blade) - 1.68) > 0.001 || abs(H.melee_force_multiplier() - 1.624) > 0.001)
		errors += "blade [H.melee_force_multiplier(blade)] weapon [H.melee_force_multiplier()]"
	H.set_physiology_modifiers("first", list("melee_damage" = 1.25))
	H.set_physiology_modifiers("second", list("melee_damage" = 1.20))
	H.set_physiology_modifiers("wound", list("melee_damage" = 0.8))
	if(abs(H.physiology_multiplier("melee_damage") - 1.16) > 0.001)
		errors += "stacking [H.physiology_multiplier("melee_damage")]"
	for(var/source in list("first", "second", "wound"))
		H.set_physiology_modifiers(source, null)
	var/datum/unarmed_attack/punch/punch = new
	var/datum/unarmed_attack/kick/kick = new
	var/datum/unarmed_attack/bite/bite = new
	var/datum/unarmed_attack/light_strike/light = new
	var/base = punch.strike_force(H, 3)
	var/base_kick = kick.strike_force(H, 3)
	var/obj/item/clothing/shoes/boots = new(H)
	boots.force = 2
	H.shoes = boots
	H.skillset.skill_list[SKILL_STRENGTH] = SKILL_DEMIGOD
	if(punch.strike_force(H, 3) != base + 5 || kick.strike_force(H, 3) != base_kick + 7 || bite.strike_force(H, 3) != bite.damage + 3 || light.strike_force(H, 3) != light.damage + 3)
		errors += "unarmed [punch.strike_force(H, 3)]/[kick.strike_force(H, 3)]"
	var/strong = H.melee_force_multiplier()
	H.set_attribute_modifier("gift", list(SKILL_STRENGTH = 10))
	if(H.melee_force_multiplier() <= strong || punch.strike_force(H, 3) != base + 7.5)
		errors += "Strength 40 [H.melee_force_multiplier()]"
	H.remove_attribute_modifier("gift")
	H.skillset.skill_list[SKILL_STRENGTH] = SKILL_EXPERIENCED
	H.skillset.skill_list[SKILL_COMBAT] = SKILL_EXPERIENCED
	var/mob/living/simple_animal/hostile/daemon/D = new(get_step(site, EAST))
	D.set_dir(WEST)
	D.blocky = 30
	D.dodgey = 0
	var/front = D.melee_defence_chance(blade, H)
	H.skillset.skill_list[SKILL_COMBAT] = SKILL_MASTER
	var/master = D.melee_defence_chance(blade, H)
	H.set_attribute_modifier("aim_test", list(SKILL_DEXTERITY = ATTRIBUTE_PER_RANK))
	var/agile = D.melee_defence_chance(blade, H)
	H.remove_attribute_modifier("aim_test")
	if(front <= 3 || abs(front - master - 2.25) > 0.001 || abs(master - agile - 0.75) > 0.001)
		errors += "front [front] master [master] agile [agile]"
	D.set_dir(EAST)
	if(D.melee_defence_chance(blade, H))
		errors += "rear parry"
	D.set_dir(WEST)
	D.a_intent = I_HELP
	if(D.melee_defence_chance(null, H))
		errors += "help parry"
	H.skillset.skill_list[SKILL_COMBAT] = SKILL_EXPERIENCED
	blade.armor_penetration = 0
	var/list/weak = list()
	D.hit_with_weapon(blade, H, 4, BP_CHEST, weak)
	blade.armor_penetration = 100
	var/list/strong_hit = list()
	D.hit_with_weapon(blade, H, 4, BP_CHEST, strong_hit)
	if(!weak["blocked"] || strong_hit["blocked"] || !strong_hit["dealt"] || abs(strong_hit["force"] - 6.56) > 0.001)
		errors += "armour [weak["blocked"]]/[strong_hit["blocked"]] force [strong_hit["force"]]"
	var/before = D.health
	H.next_move = 0
	D.use_weapon(blade, H)
	if(H.next_move <= world.time || D.health >= before)
		errors += "swing [H.next_move - world.time] health [before] to [D.health]"
	H.default_attack = light
	before = D.health
	D.attack_hand(H)
	if(D.health != before)
		errors += "sparring [before] to [D.health]"
	H.default_attack = null
	if(D.bleed_ticks)
		errors += "extra weapon bleed [D.bleed_ticks]"
	var/mob/living/simple_animal/hostile/retaliate/jelly/J = new(D.loc)
	var/obj/item/natural_weapon/tentacles/sting = J.get_natural_weapon()
	H.status_flags |= GODMODE
	H.use_weapon(sting, J)
	if(J.next_discharge)
		errors += "discharge through immunity"
	H.status_flags &= ~GODMODE
	var/list/contact = list()
	sting.apply_hit_effect(H, J, BP_CHEST, contact)
	if(!contact["dealt"] || J.next_discharge <= world.time)
		errors += "sting [contact["dealt"]] discharge [J.next_discharge]"
	qdel(J)
	H.shoes = null
	qdel(boots)
	H.drop_from_inventory(blade)
	qdel(D)
	qdel(H.zone_sel)
	qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Melee matched.")
	return TRUE

/datum/unit_test/attribute_bodies
	name = "SKILLS - Species, traits and creature scores"

/datum/unit_test/attribute_bodies/start_test()
	var/list/errors = list()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	H.skillset.skill_list[SKILL_STRENGTH] = SKILL_TRAINED
	H.GrantTrait(/singleton/trait/general/hard_labour, TRAIT_LEVEL_EXISTS, "first")
	H.GrantTrait(/singleton/trait/general/hard_labour, TRAIT_LEVEL_EXISTS, "second")
	H.RevokeTrait(/singleton/trait/general/hard_labour, "first")
	if(H.get_attribute(SKILL_STRENGTH) != 11 || H.get_skill_value(SKILL_STRENGTH) != SKILL_TRAINED)
		errors += "labour [H.get_attribute(SKILL_STRENGTH)]"
	H.RevokeTrait(/singleton/trait/general/hard_labour, "second")
	H.set_species(SPECIES_TAU)
	if(H.get_attribute(SKILL_STRENGTH) != 8)
		errors += "Tau [H.get_attribute(SKILL_STRENGTH)]"
	H.set_species(SPECIES_OGRYN)
	if(H.get_attribute(SKILL_STRENGTH) != 13)
		errors += "Ogryn [H.get_attribute(SKILL_STRENGTH)]"
	H.set_species(SPECIES_ASTARTES)
	if(H.get_attribute(SKILL_STRENGTH) != 26 || H.get_attribute(SKILL_VIGOR) != 22 || H.get_attribute(SKILL_COMBAT) != 22)
		errors += "Astartes [H.get_attribute(SKILL_STRENGTH)]/[H.get_attribute(SKILL_VIGOR)]/[H.get_attribute(SKILL_COMBAT)]"
	H.set_species(SPECIES_PURESTRAIN)
	if(H.get_attribute(SKILL_STRENGTH) != 22)
		errors += "Purestrain [H.get_attribute(SKILL_STRENGTH)]"
	var/datum/skillset/genestealer/patriarch/P = new(H)
	if(P.base_score(SKILL_STRENGTH) != 34 || P.get_value(SKILL_STRENGTH) != SKILL_MAX)
		errors += "Patriarch [P.base_score(SKILL_STRENGTH)]"
	qdel(P)
	qdel(H)
	var/mob/living/simple_animal/hostile/daemon/hulk/D = new(get_safe_turf())
	if(D.get_attribute(SKILL_STRENGTH) != 32 || D.get_skill_value(SKILL_COMPUTER) != SKILL_UNSKILLED || D.skillset.skills_transferable)
		errors += "hulk [D.get_attribute(SKILL_STRENGTH)]/[D.get_attribute(SKILL_COMPUTER)]"
	var/physical = D.psi_resistance_chance(PSI_RANK_IOTA)
	var/mental = D.psi_resistance_chance(PSI_RANK_IOTA, mental = TRUE)
	if(physical != 39.5 || mental != 30.5)
		errors += "hulk resistance [physical]/[mental]"
	var/base = D.melee_force_multiplier()
	D.set_attribute_modifier("gift", list(SKILL_STRENGTH = 12))
	if(D.get_attribute(SKILL_STRENGTH) != 40)
		errors += "hulk ceiling [D.get_attribute(SKILL_STRENGTH)]"
	D.set_attribute_modifier("wound", list(SKILL_STRENGTH = -3))
	if(D.get_attribute(SKILL_STRENGTH) != 37 || abs(base - 2.12) > 0.001 || abs(D.melee_force_multiplier() - 2.27) > 0.001)
		errors += "hulk [D.get_attribute(SKILL_STRENGTH)] force [D.melee_force_multiplier()]"
	D.remove_attribute_modifier("gift")
	if(D.get_attribute(SKILL_STRENGTH) != 29)
		errors += "wounded hulk [D.get_attribute(SKILL_STRENGTH)]"
	qdel(D)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Body scores matched.")
	return TRUE

/datum/unit_test/creature_attributes
	name = "Creatures - combat profiles and melee scaling"

/datum/unit_test/creature_attributes/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/mob/living/simple_animal/hostile/daemon/hulk/H = new(site)
	var/mob/living/simple_animal/hostile/daemon/champion/C = new(site)
	var/mob/living/simple_animal/hostile/bear/B = new(site)
	var/mob/living/simple_animal/passive/chicken/P = new(site)
	var/obj/item/weapon = H.get_natural_weapon()
	var/power = weapon.melee_force() * H.melee_force_multiplier(weapon) * H.get_melee_size_damage_multiplier()
	if(abs(power - 116.6) > 0.01 || H.health != 550 || C.health != 350)
		errors += "hulk force [power], health [H.health]/[C.health]"
	if(H.attack_skill(SKILL_COMBAT) != 3.5 || C.attack_skill(SKILL_COMBAT) != 6.25)
		errors += "accuracy [H.attack_skill(SKILL_COMBAT)]/[C.attack_skill(SKILL_COMBAT)]"
	var/penalty = C.melee_accuracy_penalty(B, B.get_natural_weapon())
	var/force = B.melee_force_multiplier()
	B.set_attribute_modifier("test", list(SKILL_DEXTERITY = 8))
	if(abs(penalty - C.melee_accuracy_penalty(B, B.get_natural_weapon()) - 3) > 0.001 || force != B.melee_force_multiplier())
		errors += "bear Dexterity [B.get_attribute(SKILL_DEXTERITY)] penalty [penalty]"
	B.set_attribute_modifier("test", list(SKILL_STRENGTH = -8))
	if(B.melee_force_multiplier() >= force || C.melee_accuracy_penalty(B, B.get_natural_weapon()) != penalty)
		errors += "bear Strength [B.get_attribute(SKILL_STRENGTH)] force [B.melee_force_multiplier()]"
	if(P.uses_combat_attributes() || P.melee_force_multiplier() != EXPERIENCED_MELEE_FORCE)
		errors += "chicken force [P.melee_force_multiplier()]"
	var/list/summons = list(
		/mob/living/simple_animal/hostile/daemon/summoned = list(150, 35),
		/mob/living/simple_animal/hostile/daemon/hulk/summoned = list(700, 55),
		/mob/living/simple_animal/hostile/daemon/zygote/worm/summoned = list(255, 35),
		/mob/living/simple_animal/hostile/daemon/hulk/nurgle = list(400, 45),
		/mob/living/simple_animal/hostile/daemon/plaguebearer/cradle = list(150, 35),
		/mob/living/simple_animal/hostile/daemon/plaguebearer/cradle/lesser = list(85, 35),
		/mob/living/simple_animal/hostile/daemon/warp_beak = list(95, 27)
	)
	for(var/path in summons)
		var/mob/living/simple_animal/S = new path(site)
		var/obj/item/W = S.get_natural_weapon()
		if(S.uses_combat_attributes() || S.get_attribute(SKILL_DEXTERITY) != 2 || S.health != summons[path][1] || W.force != summons[path][2])
			errors += "[path] health [S.health], force [W.force], Dexterity [S.get_attribute(SKILL_DEXTERITY)]"
		qdel(S)
	qdel(P)
	qdel(B)
	qdel(C)
	qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Matched.")
	return TRUE

/datum/unit_test/numeric_training
	name = "Skills - numeric training and partial results"

/datum/unit_test/numeric_training/start_test()
	var/list/errors = list()
	var/datum/preferences/P = new
	for(var/singleton/hierarchy/skill/S in GLOB.skills)
		var/limit = S.type == SKILL_BUREAUCRACY ? SKILL_MIN : SKILL_MAX
		if(P.get_max_skill(null, S) != limit || S.point_price(29) <= 0 || S.point_price(30))
			errors += "[S.type] cap or final point price"
	var/datum/job/J = new
	var/singleton/hierarchy/skill/cooking = GET_SINGLETON(SKILL_COOKING)
	J.max_skill = list(SKILL_COOKING = SKILL_EXPERIENCED)
	if(P.get_max_skill(J, cooking) != SKILL_EXPERIENCED)
		errors += "ignored job cap"
	J.min_skill = list(SKILL_COOKING = SKILL_MASTER)
	if(P.get_max_skill(J, cooking) != SKILL_MASTER)
		errors += "lost starting training"
	qdel(J)
	qdel(P)

	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	H.skillset.skill_list[SKILL_FINANCE] = scaled_rank(15)
	H.set_attribute_modifier("test", list(SKILL_FINANCE = 4))
	if(H.get_scaled_training(SKILL_FINANCE) != 4.25 || H.get_scaled_skill(SKILL_FINANCE) != 5.25 || H.get_skill_value(SKILL_FINANCE) != SKILL_EXPERIENCED)
		errors += "training and equipment mixed"
	H.skillset.skill_list[SKILL_COOKING] = scaled_rank(19)
	var/datum/nano_module/skill_ui/antag/A = new(H)
	var/list/row = H.skillset.get_nano_row(cooking, A, 10)
	if(row["cost"] != 2 || !row["can_add"])
		errors += "cooking stopped at 19"
	H.skillset.skill_list[SKILL_COOKING] = SKILL_MAX
	row = H.skillset.get_nano_row(cooking, A, 10)
	if(row["cost"] || row["can_add"] || row["number"] != 30)
		errors += "cooking exceeded 30"
	var/singleton/hierarchy/skill/statecraft = GET_SINGLETON(SKILL_BUREAUCRACY)
	A.purchases[statecraft] = 1
	if(A.next_price(statecraft, 6) || A.remaining_points() >= 0)
		errors += "antagonist Statecraft purchase"
	qdel(A)
	var/obj/item/device/tape/loose/tape = new
	tape.blood_DNA = list("trace")
	var/list/ranges = list(-1, 0, 0, 1, 1, 2, 2, 2, 2, 3)
	for(var/score = 13 to 22)
		H.skillset.skill_list[SKILL_FORENSICS] = scaled_rank(score)
		var/tiles = ranges[score - 12]
		if((tiles >= 0 && !H.ForensicsExamination(tape, tiles)) || H.ForensicsExamination(tape, tiles + 1))
			errors += "wiped blood range at [score]"
	qdel(tape)
	qdel(H)

	if(cooking_nutrition(1) != 0.5 || cooking_nutrition(RANK_SCORE(SKILL_UNSKILLED)) != 0.5 || abs(cooking_nutrition(30) - 1.15) > 0.0001 || cooking_nutrition(40) != cooking_nutrition(30))
		errors += "cooking limits"
	for(var/score = 3 to 30)
		if(cooking_nutrition(score) <= cooking_nutrition(score - 1) || RANK_SCORE(scaled_rank(score)) != score)
			errors += "score [score]"

	var/singleton/random_chem_effect/random_properties/effect = GET_SINGLETON(/singleton/random_chem_effect/random_properties/ce_stable)
	var/list/heating = list(/datum/reagent/water, /datum/reagent/iron, /datum/reagent/sugar)
	var/list/cooling = list(/datum/reagent/toxin, /datum/reagent/nutriment, /datum/reagent/nutriment/protein)
	if(length(effect.temperature_readings(heating, cooling, 9)))
		errors += "readings below 10"
	var/previous = ""
	for(var/score = 10 to 14)
		var/list/readings = effect.temperature_readings(heating, cooling, score)
		var/current = jointext(readings, "")
		if(length(readings) != 2 || !findtext(readings[1], "Heating: Water") || !findtext(readings[2], "Cooling: toxin") || length(current) <= length(previous) || current != jointext(effect.temperature_readings(heating, cooling, score), ""))
			errors += "temperature readings at [score] were [current]"
		previous = current
	if(previous != jointext(effect.temperature_readings(heating, cooling, 40), "") || length(effect.temperature_readings(null, null, 40)))
		errors += "exceptional or empty readings"
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Scores matched.")
	return TRUE

/datum/unit_test/away_legend
	name = "Skills - away Legend"

/datum/unit_test/away_legend/start_test()
	var/list/errors = list()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	for(var/path in list(/datum/job/submap/scavver_noble, /datum/job/submap/noble, /datum/job/submap/scavver_merc, /datum/job/submap/imperial/enginseer))
		var/datum/job/submap/J = new path()
		for(var/roll = 2 to 100)
			if(J.roll_legend(H, roll))
				errors += "[path] succeeded on [roll]"
		if(!J.roll_legend(H, 1) || !H.HasTrait(/singleton/trait/general/legend) || J.roll_legend(H, 1))
			errors += "[path] missed or repeated Legend"
		H.RevokeTrait(/singleton/trait/general/legend, J.type)
		qdel(J)
	for(var/path in list(/datum/job/submap/adventurer_role/kasrkin, /datum/job/submap/bloodpactsoldier/commando, /datum/job/submap/imperial/governor, /datum/job/submap/tauscoutship_leader))
		var/datum/job/submap/J = new path()
		if(J.roll_legend(H, 1))
			errors += "[path] received Legend"
		qdel(J)
	qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Rolls matched.")
	return TRUE

/datum/unit_test/title_training
	name = "Skills - alternate titles and refunds"

/datum/unit_test/title_training/start_test()
	var/list/errors = list()
	var/datum/preferences/P = new
	P.player_setup = new(P)
	P.player_alt_titles = list()
	var/datum/category_item/player_setup_item/occupation/picker = new(P.player_setup.categories_by_name["Occupation"])
	var/datum/job/guard = SSjobs.get_by_path(/datum/job/guardsman)
	var/singleton/hierarchy/skill/guns = GET_SINGLETON(SKILL_GUNS)
	var/singleton/hierarchy/skill/medical = GET_SINGLETON(SKILL_MEDICAL)
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	H.mind_initialize("TitleTraining")
	for(var/datum/job/J in SSjobs.primary_job_datums)
		for(var/variant in J.title_training)
			if(!(variant in J.alt_titles))
				errors += "[J.title] has no title [variant]"
			if(J.species_titles)
				for(var/species_name in J.species_titles)
					if(J.species_titles[species_name] == variant)
						P.species = species_name
						break
				P.sanitize_skills(P.skills_allocated)
			else
				picker.SetPlayerAltTitle(J, variant)
			H.mind.role_alt_title = variant
			H.skillset.obtain_from_job(J)
			for(var/singleton/hierarchy/skill/S in GLOB.skills)
				if(H.skillset.skill_list[S.type] != P.get_min_skill(J, S))
					errors += "[variant] [S.name] spawn and setup differ"
			var/list/pools = J.training_pools(variant)
			for(var/pool in pools)
				if(P.points_by_job[J][pool] != pools[pool])
					errors += "[variant] [pool] budget"
	picker.SetPlayerAltTitle(guard, "Maccabian Guardsman")
	for(var/score = 15 to 18)
		picker.update_skill_value(guard, guns, scaled_rank(score))
	for(var/score = 7 to 14)
		picker.update_skill_value(guard, medical, scaled_rank(score))
	if(P.points_by_job[guard]["Combat"] != 4)
		errors += "Maccabian shooting cost"
	picker.SetPlayerAltTitle(guard, "Catachan Guardsman")
	if(P.get_total_skill_value(guard, guns) != SKILL_MASTER || P.points_by_job[guard]["Combat"] != 2 || P.points_by_job[guard]["Skills"] != 4)
		errors += "Catachan refund or medical spending"
	picker.SetPlayerAltTitle(guard, guard.title)
	if(P.get_min_skill(guard, guns) != SKILL_MASTER || P.points_by_job[guard]["Combat"] != 2 || P.get_total_skill_value(guard, medical) != SKILL_EXPERIENCED)
		errors += "Cadian restore"
	qdel(H)
	qdel(picker)
	qdel(P)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Title training matched.")
	return TRUE

/datum/unit_test/training_profiles
	name = "Skills - starting training, job limits and saved points"

/datum/unit_test/training_profiles/start_test()
	var/list/errors = list()
	var/datum/preferences/P = new
	P.player_setup = new(P)
	var/datum/category_item/player_setup_item/occupation/picker = new(P.player_setup.categories_by_name["Occupation"])
	var/singleton/hierarchy/skill/cooking = GET_SINGLETON(SKILL_COOKING)
	var/singleton/hierarchy/skill/statecraft = GET_SINGLETON(SKILL_BUREAUCRACY)
	var/datum/job/keeper = SSjobs.get_by_path(/datum/job/chamber_magister)
	var/datum/job/crew = SSjobs.get_by_path(/datum/job/deck_scum)
	var/list/profiles = list(SPECIES_HUMAN = crew.type, SPECIES_KROOT = /datum/job/mercenary, SPECIES_TAU = /datum/job/submap/tauscoutship_crew)
	for(var/race in profiles)
		var/datum/job/J = SSjobs.get_by_path(profiles[race])
		var/mob/living/carbon/human/H = new(null, race)
		H.skillset.obtain_from_job(J)
		if(!H.skillset.skills_transferable || H.get_attribute(SKILL_COOKING) != 10 || P.get_min_skill(J, cooking) != SKILL_TRAINED)
			errors += "[race] Cooking [H.get_attribute(SKILL_COOKING)]"
		qdel(H)
	var/list/specialists = list(/datum/job/medicae = SKILL_MEDICAL, /datum/job/tech_priest = SKILL_ENGINES, /datum/job/void_officer = SKILL_PILOT)
	P.sanitize_skills(list())
	var/datum/job/priest = SSjobs.get_by_path(/datum/job/tech_priest)
	var/datum/job/submap/bloodpactsoldier/heretek/heretek = new
	var/list/priests = list(priest, heretek,
		SSjobs.get_by_path(/datum/job/magos_explorator), SSjobs.get_by_path(/datum/job/magos_biologis),
		SSjobs.get_by_path(/datum/job/data_smith), SSjobs.get_by_path(/datum/job/submap/imperial/enginseer),
		SSjobs.get_by_path(/datum/job/submap/scavver_priest))
	for(var/datum/job/J in priests)
		if(J.get_min_skill(GET_SINGLETON(SKILL_WILLPOWER)) != SKILL_EXPERIENCED || J.get_min_skill(GET_SINGLETON(SKILL_STRENGTH)) != SKILL_TRAINED)
			errors += "[J.title] Willpower or Strength training"
		if(J.get_min_skill(cooking) != SKILL_BASIC || P.get_min_skill(J, cooking) != SKILL_BASIC || P.get_level_cost(J, cooking, SKILL_TRAINED) != 4)
			errors += "[J.title] Cooking floor or price"
		if(P.get_max_skill(J, GET_SINGLETON(SKILL_GUNS)) != SKILL_MASTER)
			errors += "[J.title] Gun Lore limit"
	qdel(heretek)
	var/datum/job/scavenger = SSjobs.get_by_path(/datum/job/submap/voxship_vox)
	if(scavenger.training_budget() != 50)
		errors += "Vox Scavenger budget [scavenger.training_budget()]"
	var/datum/job/bondsman = SSjobs.get_by_path(/datum/job/bondsman)
	var/singleton/hierarchy/skill/fabrication = GET_SINGLETON(SKILL_CONSTRUCTION)
	if(P.get_max_skill(crew, fabrication) != SKILL_EXPERIENCED || P.get_max_skill(bondsman, fabrication) != SKILL_MASTER || P.get_max_affordable(priest, fabrication) < SKILL_LEGEND)
		errors += "Fabrication ceilings [P.get_max_skill(crew, fabrication)]/[P.get_max_skill(bondsman, fabrication)]/[P.get_max_affordable(priest, fabrication)]"
	var/datum/job/hunter = SSjobs.get_by_path(/datum/job/submap/scavver_noble)
	P.points_by_job[hunter] = hunter.training_pools()
	var/datum/job/guard = SSjobs.get_by_path(/datum/job/guardsman)
	var/singleton/hierarchy/skill/guns = GET_SINGLETON(SKILL_GUNS)
	if(RANK_SCORE(P.get_min_skill(hunter, guns)) != 14 || P.get_level_cost(hunter, guns, scaled_rank(20)) != hunter.combat_points || P.get_max_skill(hunter, guns) < scaled_rank(20) || RANK_SCORE(P.get_min_skill(guard, guns)) != 18 || RANK_SCORE(P.get_max_affordable(guard, guns)) != 20)
		errors += "Bounty Hunter or Guard shooting investment"
	var/singleton/hierarchy/skill/agility = GET_SINGLETON(SKILL_DEXTERITY)
	var/singleton/hierarchy/skill/resolve = GET_SINGLETON(SKILL_WILLPOWER)
	for(var/stat in list(SKILL_STRENGTH, SKILL_VIGOR, SKILL_DEXTERITY, SKILL_WILLPOWER))
		var/singleton/hierarchy/skill/attribute = GET_SINGLETON(stat)
		if(P.get_min_skill(crew, attribute) != SKILL_TRAINED)
			errors += "Deck Scum [attribute.name] starting rank [P.get_min_skill(crew, attribute)]"
	if(scavenger.get_min_skill(agility) != SKILL_EXPERIENCED || crew.get_min_skill(guns) != SKILL_MIN)
		errors += "Vox Dexterity or Deck Scum shooting floor"
	if(P.get_level_cost(hunter, agility, scaled_rank(20)) != hunter.attribute_points || RANK_SCORE(P.get_max_affordable(hunter, agility)) != 20)
		errors += "Bounty Hunter Dexterity budget [hunter.attribute_points]"
	var/singleton/hierarchy/skill/power = GET_SINGLETON(SKILL_STRENGTH)
	var/singleton/hierarchy/skill/endurance = GET_SINGLETON(SKILL_VIGOR)
	for(var/path in list(/datum/job/rogue_trader, /datum/job/seneschal, /datum/job/chamber_magister, /datum/job/sister_hospitaller, /datum/job/medicae, /datum/job/magos_explorator, /datum/job/submap/imperial/preacher, /datum/job/submap/scavver_bard))
		var/datum/job/J = SSjobs.get_by_path(path)
		if(J.get_min_skill(power) != SKILL_TRAINED || J.get_min_skill(endurance) != SKILL_TRAINED)
			errors += "[J.title] physical starts [J.get_min_skill(power)]/[J.get_min_skill(endurance)]"
	if(SSjobs.get_by_path(/datum/job/medicae).get_min_skill(resolve) != SKILL_EXPERIENCED || SSjobs.get_by_path(/datum/job/sister_hospitaller).get_min_skill(resolve) != SKILL_MASTER)
		errors += "Medical Willpower training"
	if(bondsman.get_min_skill(power) != SKILL_EXPERIENCED || bondsman.get_min_skill(endurance) != SKILL_EXPERIENCED || guard.get_min_skill(endurance) != SKILL_EXPERIENCED || guard.get_min_skill(agility) != SKILL_EXPERIENCED)
		errors += "Bondsman or Guard physical training"
	if(RANK_SCORE(P.get_max_affordable(crew, power)) != 18 || RANK_SCORE(P.get_max_affordable(crew, endurance)) != 18 || RANK_SCORE(P.get_max_affordable(crew, agility)) != 18)
		errors += "Deck Scum attribute investment [crew.attribute_points]"
	if(RANK_SCORE(P.get_max_affordable(priest, resolve)) != 22 || RANK_SCORE(P.get_max_affordable(crew, resolve)) != 19)
		errors += "Willpower limits [RANK_SCORE(P.get_max_affordable(priest, resolve))]/[RANK_SCORE(P.get_max_affordable(crew, resolve))]"
	for(var/path in specialists)
		var/datum/job/J = SSjobs.get_by_path(path)
		var/singleton/hierarchy/skill/S = GET_SINGLETON(specialists[path])
		if(P.get_max_skill(J, S) != SKILL_MAX || P.get_max_affordable(J, S) < P.get_max_affordable(crew, S))
			errors += "[J.title] [S.name] limit"
	if(P.get_max_skill(crew, GET_SINGLETON(SKILL_GUNS)) != SKILL_MASTER || P.get_min_skill(keeper, cooking) != SKILL_MASTER)
		errors += "crew combat cap or keeper minimum"
	for(var/score = 19 to 30)
		picker.update_skill_value(keeper, cooking, scaled_rank(score))
	if(P.get_total_skill_value(keeper, cooking) != SKILL_MAX || P.points_by_job[keeper]["Skills"] != 0)
		errors += "keeper left [P.points_by_job[keeper]["Skills"]]"
	picker.update_skill_value(crew, statecraft, SKILL_BASIC + 0.25)
	var/training_html = picker.generate_skill_content(crew)
	var/section = findtext(training_html, "<h2>Skills</h2>")
	if(!section || findtext(training_html, "<h2>", section + 1) || findtext(training_html, "Astro Engineering") >= findtext(training_html, "Botany") || findtext(training_html, "Chirurgery") >= findtext(training_html, "Fabrication"))
		errors += "Skills section or alphabetical order"
	if(P.get_spent_points(crew, statecraft) || findtext(training_html, "Statecraft"))
		errors += "Statecraft in picker"
	var/retired = "/singleton/hierarchy/skill/general/EVA/mech"
	P.skills_saved = list("score_points" = TRUE, "[crew.type]" = list("[SKILL_EVA]" = 4, retired = 4))
	picker.load_skills()
	P.sanitize_skills(P.skills_allocated)
	picker.save_skills()
	if(P.points_by_job[crew]["Skills"] != crew.skill_points - 4 || P.skills_saved["[crew.type]"]?["[SKILL_EVA]"] != 4 || P.skills_saved["[crew.type]"]?[retired])
		errors += "Retired exosuit training affected Void Maneuvering or the refund"
	P.skills_saved = list("score_points" = TRUE, "[crew.type]" = list("[SKILL_COOKING]" = 6, "[SKILL_BUREAUCRACY]" = 3), "[keeper.type]" = list("[SKILL_COOKING]" = 1), "[priest.type]" = list("[SKILL_COOKING]" = 4))
	for(var/i = 1 to 2)
		picker.load_skills()
		P.sanitize_skills(P.skills_allocated)
		if(P.get_total_skill_value(priest, cooking) != SKILL_TRAINED || P.points_by_job[priest]["Skills"] != priest.skill_points - 4)
			errors += "save pass [i] Enginseer Cooking [P.get_total_skill_value(priest, cooking)], left [P.points_by_job[priest]["Skills"]]"
		if(RANK_SCORE(P.get_total_skill_value(crew, cooking)) != 12 || P.points_by_job[crew]["Skills"] != crew.skill_points - 4 || RANK_SCORE(P.get_total_skill_value(keeper, cooking)) != 19)
			errors += "save pass [i] crew [P.points_by_job[crew]["Skills"]] keeper [P.points_by_job[keeper]["Skills"]]"
		picker.save_skills()
	qdel(picker)
	QDEL_NULL(P.player_setup)
	qdel(P)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Profiles matched.")
	return TRUE

/datum/unit_test/training_checks
	name = "Skills - surgery odds and reagent identification"

/datum/unit_test/training_checks/start_test()
	var/list/errors = list()
	var/mob/living/carbon/human/H = new(get_safe_turf(), SPECIES_HUMAN)
	var/singleton/surgery_step/step = GET_SINGLETON(/singleton/surgery_step/robotics/unscrew_hatch)
	var/obj/item/screwdriver/tool = new(H)
	var/previous = 0
	for(var/score = 9 to 20)
		H.skillset.skill_list[SKILL_DEVICES] = scaled_rank(score)
		var/required = step.operation_target(H, H, tool, BP_L_ARM)
		var/chance = step.success_chance(H, H, tool, BP_L_ARM)
		var/passed = 0
		for(var/a = 1 to 10)
			for(var/b = 1 to 10)
				passed += step.passes_roll(required, a + b, TRUE) + step.passes_roll(required, a + b, FALSE)
		if(chance != passed / 2 || (score == 9 ? chance != 0 : chance <= previous))
			errors += "Devices [score] gave [passed]/200 vs [chance]%"
		previous = chance
	qdel(tool)
	H.skillset.skill_list[SKILL_MEDICAL] = SKILL_BASIC
	for(var/path in list(/obj/item/reagent_containers/glass/beaker, /obj/item/reagent_containers/glass/bottle, /obj/item/reagent_containers/glass/beaker/bowl))
		var/obj/item/reagent_containers/glass/B = new path(H)
		B.reagents.add_reagent(/datum/reagent/iron, 6)
		B.reagents.add_reagent(/datum/reagent/sugar, 14)
		H.skillset.skill_list[SKILL_CHEMISTRY] = scaled_rank(16)
		if(findtext(B.identify_by_sight(H), "Iron (") || findtext(B.reagents.get_reagents(TRUE), "Iron"))
			errors += "[path] early estimate or scanner leak"
		H.skillset.skill_list[SKILL_CHEMISTRY] = scaled_rank(17)
		if(!findtext(B.identify_by_sight(H), "Iron (5)"))
			errors += "[path] missing estimate"
		H.skillset.skill_list[SKILL_CHEMISTRY] = SKILL_MAX
		if(!findtext(B.identify_by_sight(H), "Iron (6)"))
			errors += "[path] missing quantity"
		B.examine(H, 1)
		qdel(B)
	qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Checks matched.")
	return TRUE

/datum/unit_test/attribute_allocations
	name = "SKILLS - Job training and old combat allocations"

/datum/unit_test/attribute_allocations/start_test()
	var/list/errors = list()
	var/datum/preferences/P = new
	P.player_setup = new(P)
	var/datum/category_item/player_setup_item/occupation/picker = new(P.player_setup.categories_by_name["Occupation"])
	var/singleton/hierarchy/skill/strength = GET_SINGLETON(SKILL_STRENGTH)
	var/singleton/hierarchy/skill/combat = GET_SINGLETON(SKILL_COMBAT)
	var/list/eligible = list()
	for(var/job_path in SSjobs.types_to_datums)
		var/datum/job/J = SSjobs.get_by_path(job_path)
		if(!J.total_positions || J.drafted_only)
			continue
		var/minimum = P.get_min_skill(J, combat)
		if(minimum >= P.get_max_skill(J, combat) || P.get_level_cost(J, combat, minimum + 1) > J.combat_points)
			continue
		P.skills_saved["[J.type]"] = list("[SKILL_COMBAT]" = 1)
		if(J in SSjobs.primary_job_datums)
			eligible += J
	picker.load_skills()
	for(var/datum/job/J in SSjobs.archetype_job_datums)
		if(P.skills_allocated[J])
			errors += "[J.title] loaded saved away-site training"
	P.sanitize_skills(P.skills_allocated)
	for(var/datum/job/J in eligible)
		var/expected_cost = P.get_level_cost(J, combat, P.get_min_skill(J, combat) + 1)
		if(P.get_total_skill_value(J, combat) != P.get_min_skill(J, combat) + 1 || P.points_by_job[J]["Combat"] != J.combat_points - expected_cost)
			errors += "[J.title] lost training or overspent [P.points_by_job[J]["Combat"]]"
		if(P.get_level_cost(J, strength, P.get_min_skill(J, strength) + 1) <= J.attribute_points && P.get_min_skill(J, strength) == P.get_min_skill(J, combat) && P.get_total_skill_value(J, strength) != min(P.get_max_skill(J, strength), P.get_total_skill_value(J, combat)))
			errors += "[J.title] missing Strength"
		P.clear_skill(J, strength)
	picker.save_skills()
	picker.load_skills()
	for(var/datum/job/J in eligible)
		if(P.get_spent_points(J, strength) || !P.get_spent_points(J, combat))
			errors += "[J.title] split training changed after reload"
	if(!length(eligible))
		errors += "no eligible jobs"
	var/datum/job/guard = SSjobs.get_by_path(/datum/job/guardsman)
	var/singleton/hierarchy/skill/dexterity = GET_SINGLETON(SKILL_DEXTERITY)
	var/old_key = "/singleton/hierarchy/skill/general/evasion"
	P.skills_saved["[guard.type]"] = list()
	P.skills_saved["[guard.type]"][old_key] = 1
	picker.load_skills()
	if(LAZYACCESS(P.skills_allocated[guard], dexterity) != 1 / ATTRIBUTE_PER_RANK)
		errors += "lost saved Evasion point"
	picker.save_skills()
	var/list/saved = P.skills_saved["[guard.type]"]
	if(!islist(saved) || saved["[SKILL_DEXTERITY]"] != 1 || (old_key in saved))
		errors += "failed to save Dexterity"
	else
		saved[old_key] = 2
		picker.load_skills()
		if(LAZYACCESS(P.skills_allocated[guard], dexterity) != 1 / ATTRIBUTE_PER_RANK)
			errors += "legacy Evasion overrode Dexterity"
	P.sanitize_skills(list())
	var/start = P.get_min_skill(guard, strength)
	picker.update_skill_value(guard, strength, start + 1)
	if(P.get_spent_points(guard, strength))
		errors += "accepted a rank jump"
	for(var/i = 1 to 4)
		picker.update_skill_value(guard, strength, start + i / ATTRIBUTE_PER_RANK)
	if(P.points_by_job[guard]["Attributes"] != guard.attribute_points - 12 || P.get_total_skill_value(guard, strength) != SKILL_MASTER)
		errors += "Guard Master costs [P.get_spent_points(guard, strength)]"
	picker.update_skill_value(guard, strength, SKILL_MASTER + 0.25)
	if(P.points_by_job[guard]["Attributes"] != guard.attribute_points - 16)
		errors += "Legend step cost"
	picker.save_skills()
	picker.load_skills()
	P.sanitize_skills(P.skills_allocated)
	if(P.get_total_skill_value(guard, strength) != SKILL_MASTER + 0.25 || P.points_by_job[guard]["Attributes"] != guard.attribute_points - 16)
		errors += "lost individual purchase on reload"
	picker.update_skill_value(guard, strength, SKILL_MASTER)
	if(P.points_by_job[guard]["Attributes"] != guard.attribute_points - 12 || !findtext(picker.generate_skill_content(guard), "newvalue=19"))
		errors += "refund or numeric selection"
	var/singleton/hierarchy/skill/machine = GET_SINGLETON(SKILL_COMPUTER)
	var/singleton/hierarchy/skill/guns = GET_SINGLETON(SKILL_GUNS)
	var/list/groups = sheet_groups()
	if(combat.training_pool() != "Combat" || guns.training_pool() != "Combat" || length(groups["Attributes"]) != 4 || length(groups["Combat"]) != 2)
		errors += "wrong training groups"
	var/list/old_build = list()
	old_build[guard] = list()
	old_build[guard][strength] = 1
	old_build[guard][machine] = 4
	old_build[guard][combat] = 1
	P.sanitize_skills(old_build)
	if(P.get_spent_points(guard, strength) != 12 || P.points_by_job[guard]["Attributes"] != guard.attribute_points - 12 || P.points_by_job[guard]["Skills"] != 4 || P.points_by_job[guard]["Combat"] != 0 || P.get_spent_points(guard, combat) != 12)
		errors += "Guard save refund [json_encode(P.points_by_job[guard])]"
	var/list/crew_build = list()
	var/datum/job/deck = SSjobs.get_by_path(/datum/job/deck_scum)
	crew_build[deck] = list()
	crew_build[deck][strength] = 4
	crew_build[deck][machine] = 1
	crew_build[deck][guns] = 3
	P.sanitize_skills(crew_build)
	if(P.get_spent_points(deck, machine) != 4 || P.points_by_job[deck]["Skills"] != 24 || P.points_by_job[deck]["Attributes"] != 0 || P.get_spent_points(deck, guns) != 20)
		errors += "Deck Scum save refund [json_encode(P.points_by_job[deck])]"
	picker.update_skill_value(deck, combat, SKILL_BASIC + 0.25)
	if(P.get_spent_points(deck, combat) || P.points_by_job[deck]["Skills"] != 24)
		errors += "Blade Lore used skill points"
	picker.save_skills()
	picker.load_skills()
	P.sanitize_skills(P.skills_allocated)
	P.clear_skill(deck, guns)
	if(P.points_by_job[deck]["Combat"] != 20 || P.points_by_job[deck]["Skills"] != 24 || P.points_by_job[deck]["Attributes"] != 0)
		errors += "weapon refund [json_encode(P.points_by_job[deck])]"
	P.points_by_job[guard] = list("Attributes" = 1, "Combat" = 2, "Skills" = 0)
	if(P.has_training_points(guard))
		errors += "unaffordable Guard training offered"
	P.points_by_job[guard]["Combat"]++
	if(!P.has_training_points(guard) || !P.has_training_points(guard, "Combat") || P.has_training_points(guard, "Attributes"))
		errors += "affordable Blade Lore hidden"
	qdel(picker)
	QDEL_NULL(P.player_setup)
	qdel(P)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Allocations matched.")
	return TRUE

/datum/unit_test/antag_points
	name = "SKILLS - Antagonist point spending"

/datum/unit_test/antag_points/start_test()
	var/list/errors = list()
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	var/datum/mind/M = new
	M.current = H
	H.mind = M
	var/singleton/hierarchy/skill/S = GET_SINGLETON(SKILL_COMPUTER)
	H.skillset.skill_list[S.type] = SKILL_BASIC
	var/datum/nano_module/skill_ui/antag/A = new(H)
	H.skillset.NM = A
	var/list/budgets = list(
		/datum/nano_module/skill_ui/antag/station = 1,
		/datum/nano_module/skill_ui/antag/rene = 1,
		/datum/nano_module/skill_ui/antag/station/offstation = 2
	)
	var/singleton/hierarchy/skill/guns = GET_SINGLETON(SKILL_GUNS)
	var/singleton/hierarchy/skill/strength = GET_SINGLETON(SKILL_STRENGTH)
	for(var/path in budgets)
		var/datum/nano_module/skill_ui/antag/variant = new path(H)
		H.skillset.NM = variant
		var/allowance = budgets[path]
		if(variant.combat_budget != allowance || variant.attribute_budget != allowance || variant.budget != 2)
			errors += "[path] points [variant.attribute_budget]/[variant.combat_budget]/[variant.budget]"
		H.skillset.skill_list[SKILL_GUNS] = SKILL_DEMIGOD
		if(variant.change_point(guns, 1))
			errors += "[path] exceeded training ceiling"
		H.skillset.skill_list[SKILL_GUNS] = SKILL_PRIMARIS
		H.skillset.skill_list[SKILL_STRENGTH] = SKILL_MASTER
		var/list/row = H.skillset.get_nano_row(guns, variant, variant.remaining_points("Combat"))
		if(!row["can_add"] || row["cost"] != allowance || !variant.change_point(guns, 1))
			errors += "[path] failed full-budget offer"
		if(variant.remaining_points("Combat") || variant.change_point(guns, 1) || variant.change_point(strength, 1))
			errors += "[path] overspend or second discount"
		variant.purchases[strength] = 1
		variant.review = TRUE
		if(variant.commit())
			errors += "[path] confirmed two discounts"
		variant.review = FALSE
		variant.purchases -= strength
		if(!variant.change_point(guns, -1) || variant.remaining_points("Combat") != allowance || !variant.change_point(strength, 1) || variant.change_point(guns, 1))
			errors += "[path] discount after refund"
		variant.purchases.Cut()
		H.skillset.skill_list[SKILL_STRENGTH] = SKILL_BASIC
		if(!variant.change_point(S, 1) || !variant.change_point(S, 1) || variant.change_point(S, 1) || !variant.change_point(guns, 1) || !variant.change_point(strength, 1))
			errors += "[path] independent purchases"
		variant.review = TRUE
		if(!variant.commit() || H.get_attribute(SKILL_GUNS) != 27 || H.get_attribute(SKILL_STRENGTH) != 7 || H.get_attribute(S.type) != 8 || variant.commit())
			errors += "[path] mixed confirmation"
		for(var/datum/skill_buff/antag/purchase in H.skillset.skill_buffs)
			purchase.remove()
		qdel(variant)
	H.skillset.NM = A
	if(A.change_point(S, 4) || A.change_point(S, -1) || A.change_point(GET_SINGLETON(SKILL_BUREAUCRACY), 1))
		errors += "jump, unearned refund or fixed skill accepted"
	H.skillset.skill_list[S.type] = scaled_rank(8)
	H.set_attribute_modifier("drain", list(SKILL_COMPUTER = -4))
	for(var/i = 1 to 2)
		if(!A.change_point(S, 1))
			errors += "purchase [i] failed"
	if(A.remaining_points() != 0 || A.change_point(S, 1) || A.commit())
		errors += "overspend or premature commit"
	if(!A.change_point(S, -1) || A.remaining_points() != 1 || !A.change_point(S, 1))
		errors += "refund price"
	A.review = TRUE
	H.skillset.skill_list[S.type] = SKILL_TRAINED
	if(A.commit())
		errors += "stale price accepted"
	H.skillset.skill_list[S.type] = scaled_rank(8)
	H.remove_attribute_modifier("drain")
	var/datum/preferences/P = new
	P.player_setup = new(P)
	var/datum/category_item/player_setup_item/occupation/picker = new(P.player_setup.categories_by_name["Occupation"])
	var/datum/job/J = SSjobs.get_by_path(/datum/job/guardsman)
	picker.spawn_job = J
	picker.spawn_skills = H.skillset
	H.skillset.spawn_picker = picker
	var/datum/preferences/spawn_skills/draft = new
	draft.points_by_job[J] = J.training_pools()
	picker.pref = draft
	picker.refresh_training_costs(FALSE)
	picker.update_skill_value(J, S, scaled_rank(9))
	if(draft.points_by_job[J]["Skills"] != J.skill_points - 1)
		errors += "job draft price [draft.points_by_job[J]["Skills"]]"
	if(!A.commit() || A.commit() || A.change_point(S, 1) || H.get_attribute(S.type) != 10 || !H.skill_check(S.type, SKILL_TRAINED))
		errors += "confirmed training [H.get_attribute(S.type)] or repeated spending"
	if(draft.points_by_job[J]["Skills"] != J.skill_points || draft.get_min_skill(J, S) != SKILL_TRAINED || draft.get_level_cost(J, S, SKILL_TRAINED + 0.25) != 2)
		errors += "both pickers bought the first step"
	for(var/datum/skill_buff/antag/B in H.skillset.skill_buffs)
		B.remove()
	if(draft.get_min_skill(J, S) != scaled_rank(8))
		errors += "reset left the wrong job floor"
	qdel(picker)
	QDEL_NULL(P.player_setup)
	qdel(P)
	if(H.get_attribute(S.type) != 8 || !A.can_choose())
		errors += "reset lost original training"
	H.skillset.skill_list[S.type] = SKILL_UNSKILLED
	for(var/i = 1 to 2)
		A.change_point(S, 1)
	var/list/offer = A.get_data()
	var/list/sheet = H.skillset.get_nano_data(FALSE, A, offer["balances"])
	if(!offer["pending"] || offer["balances"]["Skills"] || offer["balances"]["Attributes"] != 2 || offer["balances"]["Combat"] != 2)
		errors += "antagonist sheet [json_encode(offer["balances"])]"
	if(length(sheet["skills_by_cat"]) != 3 || sheet["skills_by_cat"][3]["name"] != "Skills" || !findtext(json_encode(sheet), "Machine Lore") || !findtext(json_encode(sheet), "Gun Lore"))
		errors += "empty antagonist sheet"
	if(A.remaining_points() || A.change_point(S, 1) || A.purchases[S] != 2)
		errors += "unskilled prices"
	M.current = null
	if(A.change_point(S, -1))
		errors += "previous body accepted changes"
	H.mind = null
	qdel(H)
	qdel(M)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Purchases matched.")
	return TRUE

/datum/unit_test/suit_thrusters
	name = "EVA - propulsion, refill and suit changes"

/datum/unit_test/suit_thrusters/start_test()
	var/turf/site = get_safe_turf()
	var/list/errors = list()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/obj/item/tank/air/tank = new(site)
	H.put_in_active_hand(tank)
	for(var/path in list(/obj/item/clothing/suit/space, /obj/item/clothing/suit/space/void, /obj/item/clothing/suit/armor/ancientpowerarmor, /obj/item/clothing/suit/armor/astartes))
		var/obj/item/clothing/suit/S = new path(site)
		H.equip_to_slot(S, slot_wear_suit)
		var/datum/action/suit_jets/J = H.suit_jets
		if(!J || J.target != S || !(J in H.actions) || J.on || !J.Checks())
			errors += "[path] controls"
			qdel(S)
			continue
		var/full = S.jet_charge
		J.set_thrust(TRUE)
		if(!H.Process_Spacemove(TRUE) || !J.thrust(H, FALSE) || S.jet_charge != full - 1)
			errors += "[path] burn [S.jet_charge]"
		J.stabilization_on = FALSE
		if(J.thrust(H, FALSE))
			errors += "[path] stabilization"
		S.jet_charge = 1
		J.last_burn--
		if(!J.thrust(H, TRUE) || J.on || S.jet_charge || J.thrust(H, TRUE))
			errors += "[path] depletion"
		var/before = tank.air_contents.total_moles
		H.internal = tank
		S.use_tool(tank, H)
		H.internal = null
		if(S.jet_charge || tank.air_contents.total_moles != before)
			errors += "[path] drained internals"
		S.use_tool(tank, H)
		S.use_tool(tank, H)
		if(S.jet_charge != full || abs(before - tank.air_contents.total_moles - full / 100) > 0.001 || H.get_active_hand() != tank)
			errors += "[path] refill [S.jet_charge], draw [before - tank.air_contents.total_moles]"
		J.set_thrust(TRUE)
		S.jet_charge = 42
		H.drop_from_inventory(S)
		if(H.suit_jets || (J in H.actions) || !QDELETED(J))
			errors += "[path] stale controls"
		H.equip_to_slot(S, slot_wear_suit)
		if(S.jet_charge != 42 || H.suit_jets?.on)
			errors += "[path] re-equipped"
		H.drop_from_inventory(S)
		qdel(S)
	var/obj/item/rig/eva/rig = new(site)
	rig.open = FALSE
	rig.chest.jet_charge = 0
	var/rig_before = tank.air_contents.total_moles
	rig.use_tool(tank, H)
	if(rig.chest.jet_charge != initial(rig.chest.jet_charge) || abs(rig_before - tank.air_contents.total_moles - 10) > 0.001)
		errors += "Rig refill [rig.chest.jet_charge]"
	qdel(rig)
	var/obj/item/clothing/suit/space/spare = new(site)
	spare.jet_charge = 0
	qdel(tank.remove_air_ratio(1))
	tank.air_contents.adjust_gas(GAS_OXYGEN, 0.25)
	spare.use_tool(tank, H)
	spare.use_tool(tank, H)
	if(spare.jet_charge != 25 || tank.air_contents.total_moles)
		errors += "Partial refill [spare.jet_charge]"
	tank.air_contents.adjust_gas(GAS_PHORON, 0.5)
	spare.use_tool(tank, H)
	if(spare.jet_charge != 25 || tank.air_contents.total_moles != 0.5)
		errors += "Contaminated tank"
	qdel(spare)
	qdel(tank)
	var/obj/item/clothing/suit/armor/plain = new(site)
	H.equip_to_slot(plain, slot_wear_suit)
	if(H.suit_jets)
		errors += "Unpowered armour"
	qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Suit checks passed.")

/datum/unit_test/noncombat_checks
	name = "Skills - non-combat checks and duration limits"

/datum/unit_test/noncombat_checks/start_test()
	var/list/errors = list()
	var/list/outcomes = list()
	for(var/a = 1 to 10)
		for(var/b = 1 to 10)
			outcomes |= skill_percentile(a, b)
	if(length(outcomes) != 100 || !(1 in outcomes) || !(100 in outcomes))
		errors += "Ordered 2d10 totals [length(outcomes)]"
	var/mob/living/carbon/human/H = new(get_safe_turf(), SPECIES_HUMAN)
	var/list/durations = list(1.6, 1.3, 1, 0.75, 0.55, 0.4, 0.3, 0.22)
	var/list/burns = list(21, 10, 3, 0, 0, 0, 0, 0)
	var/list/footing = list(79, 64, 36, 10, 3, 0, 0, 0)
	for(var/rank = SKILL_UNSKILLED to SKILL_DEMIGOD)
		H.skillset.skill_list[SKILL_VIGOR] = rank
		H.skillset.skill_list[SKILL_DEVICES] = rank
		H.skillset.skill_list[SKILL_PILOT] = rank
		var/missed = 0
		for(var/a = 1 to 10)
			for(var/b = 1 to 10)
				missed += !H.attribute_check(SKILL_PILOT, 4, a + b)
		if(missed != burns[rank])
			errors += "Rank [rank] burns [missed]"
		var/lost = 0
		for(var/i = 1 to 100)
			lost += H.loses_shuttle_footing(i)
		if(lost != footing[rank] || abs(H.skill_delay_mult(SKILL_DEVICES) - durations[rank]) > 0.001 || mech_cable_cost(rank) < 1)
			errors += "Rank [rank] footing [lost], duration [H.skill_delay_mult(SKILL_DEVICES)], cable [mech_cable_cost(rank)]"
	H.set_attribute_modifier("test", list(SKILL_DEVICES = 10))
	if(abs(H.skill_delay_mult(SKILL_DEVICES) - 0.1) > 0.001 || H.skill_delay_mult(SKILL_DEVICES, 0.8) < 0.1 || shuttle_time_factor(0, 9) < 0.25)
		errors += "High skill duration"
	H.skillset.skill_list[SKILL_DEVICES] = SKILL_BASIC
	if(H.technical_check(SKILL_DEVICES, SKILL_MASTER, 10, 20))
		errors += "Temporary qualification"
	var/datum/design/item/imperial/armour/relic/pattern = new
	if(pattern.finish_failure(SKILL_EXPERIENCED) != 60 || pattern.finish_failure(SKILL_MASTER) != 35 || pattern.finish_failure(SKILL_LEGEND) != 30 || pattern.finish_failure(SKILL_EXPERIENCED + 0.5) != 48)
		errors += "Relic finishing [pattern.finish_failure(SKILL_EXPERIENCED + 0.5)]"
	qdel(pattern)
	qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Checks passed.")

/datum/unit_test/tzeentch_powers
	name = "PSI - Tzeentch spells"

/datum/unit_test/tzeentch_powers/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/model = new(site, SPECIES_HUMAN)
	H.mind = new
	H.mind.current = H
	model.mind = new
	model.mind.current = model
	model.real_name = "Rufus"
	model.speech_style = "Neutral"
	var/singleton/psionic_power/focused/glimpse/G = GET_SINGLETON(/singleton/psionic_power/focused/glimpse)
	var/singleton/psionic_power/focused/gateway/gate = GET_SINGLETON(/singleton/psionic_power/focused/gateway)
	var/singleton/psionic_power/focused/eviscerate/E = GET_SINGLETON(/singleton/psionic_power/focused/eviscerate)
	var/singleton/psionic_power/focused/field/doom/D = GET_SINGLETON(/singleton/psionic_power/focused/field/doom)
	var/dex = H.get_attribute(SKILL_DEXTERITY)
	var/evasion = H.get_projectile_evasion()
	for(var/grade in list(PSI_RANK_THETA, PSI_RANK_DELTA, PSI_RANK_ALPHA_PLUS))
		G.apply_effect(H, H, grade)
		if(H.get_attribute(SKILL_DEXTERITY) != dex || abs((H.get_projectile_evasion() - evasion) * 5 - (1 + grade - PSI_RANK_THETA)) > 0.01)
			errors += "Glimpse at [grade] gave [H.get_projectile_evasion()] evasion from [evasion]"
	for(var/grade in list(PSI_RANK_EPSILON, PSI_RANK_DELTA, PSI_RANK_ALPHA_PLUS))
		for(var/aspect in list("Clothing", "Appearance", "Voice"))
			H.copy_warp_aspect(model, aspect, grade)
		H.update_icons()
		if(length(H.warp_disguise) != min(3, grade - PSI_RANK_EPSILON + 1) || H.voice_key() != weakref(model) || H.GetVoice() != model.real_name || H.character_speech_clip(12) != model.character_speech_clip(12))
			errors += "deception at [grade] gave [length(H.warp_disguise)] aspects and voice [H.GetVoice()]"
		var/list/old = H.warp_disguise["Voice"]
		H.copy_warp_aspect(model, "Voice", grade)
		H.clear_warp_disguise("Voice", old)
		if(!H.warp_disguise?["Voice"])
			errors += "stale voice expiry at [grade]"
		H.clear_warp_disguise()
		if(H.voice_key() != weakref(H) || H.face_key() != weakref(H))
			errors += "retained imitation at [grade]"
	for(var/grade = PSI_RANK_BETA to PSI_RANK_ALPHA_PLUS)
		var/obj/item/projectile/eviscerate/bolt = E.prepare_bolt(H, grade)
		if(!bolt.spell_projectile || bolt.large_spell || bolt.displacement != grade - 3 || bolt.armor_penetration != 55 + (grade - PSI_RANK_BETA) * 10 || !bolt.spell_dodge_chance(model))
			errors += "Eviscerate [grade] knockback [bolt.displacement], AP [bolt.armor_penetration], evasion [bolt.spell_dodge_chance(model)]"
		qdel(bolt)
	if(gate.gate_duration(PSI_RANK_BETA) != 100 || gate.gate_duration(PSI_RANK_ALPHA) != 175 || gate.gate_duration(PSI_RANK_ALPHA_PLUS) != 306)
		errors += "gate durations [gate.gate_duration(8)]/[gate.gate_duration(9)]/[gate.gate_duration(10)]"
	var/obj/item/metamagic_rod/empower/emp = new(site)
	H.put_in_active_hand(emp)
	emp.primed = TRUE
	if(E.dice_count(PSI_RANK_BETA, H) != 15 || !emp.primed)
		errors += "Empower preview"
	E.roll_damage(PSI_RANK_BETA, H)
	if(emp.primed || !emp.remaining(H))
		errors += "Empower cost"
	H.drop_from_inventory(emp)
	qdel(emp)
	H.mind = new
	H.mind.current = H
	var/obj/item/metamagic_rod/maximize/maximize = new(site)
	H.put_in_active_hand(maximize)
	maximize.primed = TRUE
	if(D.cast_radius(PSI_RANK_ALPHA, maximize) != 5 || D.cast_radius(PSI_RANK_ALPHA_PLUS, maximize) != 6 || E.dice_count(PSI_RANK_ALPHA_PLUS, H, TRUE) != 20 || !maximize.primed)
		errors += "Maximize eligibility"
	H.drop_from_inventory(maximize)
	qdel(maximize)
	if(D.resists(H, 1, 10) || !D.resists(H, 5, 10))
		errors += "Doom gradient at Strength [H.get_attribute(SKILL_STRENGTH)]"
	if(H.break_warp_time(19) || !H.break_warp_time(20))
		errors += "Time Stop save at Willpower [H.get_attribute(SKILL_WILLPOWER)]"
	H.set_attribute_modifier("time_test", list(SKILL_WILLPOWER = 18))
	if(!H.break_warp_time(19))
		errors += "high Willpower [H.get_attribute(SKILL_WILLPOWER)]"
	model.mind.chaos_oath = new /datum/chaos_oath/tzeentch
	model.stop_warp_time(H)
	H.stop_warp_time(H)
	if(H.warp_time_until || model.warp_time_until)
		errors += "Time Stop caught caster or cultist"
	H.stop_warp_time(model)
	if(!H.incapacitated() || H.can_emote(VISIBLE_MESSAGE) || H.warp_time_until != world.time + 1 MINUTE)
		errors += "Time Stop deadline [H.warp_time_until] at [world.time]"
	H.warp_time_until = world.time
	H.check_warp_time(world.time)
	if(H.warp_time_until)
		errors += "Time Stop did not end"
	qdel(model)
	qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Spells matched.")
	return TRUE

/datum/unit_test/security_weapons
	name = "COMBAT - Security saves and melee equipment"

/datum/unit_test/security_weapons/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	H.skillset.skill_list[SKILL_VIGOR] = SKILL_TRAINED
	H.poise = 100
	if(H.security_impact(11, 20, FALSE, TRUE, 11) != 0 || H.poise != 92)
		errors += "Trained save at DC 11 left [H.poise] poise"
	H.security_impact(11, 20, FALSE, TRUE, 10)
	H.security_impact(11, 20, FALSE, TRUE, 2)
	if(H.weakened || H.poise != 52)
		errors += "Repeat hit left [H.poise] poise and [H.weakened] weakness"
	H.security_recovery = 0
	H.set_attribute_modifier("security_test", list(SKILL_VIGOR = 30))
	var/obj/item/projectile/energy/electrode/E = new(site)
	E.on_hit(H, 0, BP_HEAD)
	if(H.eye_blurry || !H.shock_blur)
		errors += "Electrode left [H.eye_blurry] eye blur and [H.shock_blur] shock blur"
	if(H.poise >= 52 || H.weakened || H.stunned || H.security_recovery)
		errors += "Resisted electrode left [H.poise] poise, [H.weakened] weakness and [H.stunned] stun"
	var/obj/item/clothing/suit/armor/grim/catachan/vest = new(site)
	vest.siemens_coefficient = 0
	H.equip_to_slot_if_possible(vest, slot_wear_suit)
	var/insulated = H.poise
	E.on_hit(H, 0, BP_CHEST)
	if(H.wear_suit != vest || H.poise != insulated)
		errors += "Insulated chest left [H.poise]/[insulated] poise"
	qdel(vest)
	E.on_hit(H, 100, BP_CHEST)
	if(H.poise != insulated)
		errors += "Fully blocked electrode bypassed armour"
	qdel(E)
	var/obj/item/melee/baton/loaded/B = new(site)
	H.zone_sel = new /obj/screen/zone_sel(null)
	H.zone_sel.selecting = BP_CHEST
	H.a_intent = I_DISARM
	H.put_in_active_hand(B)
	B.change_status(TRUE)
	var/charge = B.bcell.charge
	var/before = H.poise
	B.use_before(H, H)
	if(B.bcell.charge >= charge || H.poise >= before || H.getBruteLoss())
		errors += "Prod left [B.bcell.charge]/[charge] charge, [H.poise]/[before] poise and [H.getBruteLoss()] brute"
	if(H.eye_blurry || !H.shock_blur)
		errors += "Baton left [H.eye_blurry] eye blur and [H.shock_blur] shock blur"
	var/datum/reagent/capsaicin/condensed/spray = new(H.reagents)
	var/obj/item/clothing/mask/gas/mask = new(site)
	H.equip_to_slot_if_possible(mask, slot_wear_mask)
	before = H.poise
	var/blur = H.eye_blurry
	spray.affect_touch(H, 1)
	if(H.wear_mask != mask || H.eye_blurry != blur || H.poise != before || H.pepper_exposure_until)
		errors += "Spray penetrated gas mask"
	qdel(mask)
	spray.affect_touch(H, 1)
	if(H.poise >= before || H.eye_blurry <= blur)
		errors += "Unprotected spray left [H.poise]/[before] poise and [H.eye_blurry]/[blur] blur"
	before = H.poise
	spray.affect_touch(H, 1)
	if(!H.eye_blurry || H.poise != before || H.stunned || H.weakened)
		errors += "Repeat spray left [H.eye_blurry] blur and [H.poise]/[before] poise"
	qdel(spray)
	var/obj/item/device/flash/F = new(site)
	F.str_min = 6
	F.str_max = 6
	F.do_flash(H)
	var/obj/item/grenade/flashbang/G = new(site)
	G.bang(site, H)
	if(H.stunned || H.weakened || H.get_active_hand() != B || !H.ear_deaf)
		errors += "Resisted flash or blast disabled holder or skipped sound"
	qdel(G)
	qdel(F)
	qdel(B)
	qdel(H.zone_sel)
	qdel(H)
	var/list/expected = list(/obj/item/material/knife/combat = 30, /obj/item/material/knife/kitchen/cleaver = 31, /obj/item/material/hatchet = 31, /obj/item/material/hatchet/machete = 34, /obj/item/material/minihoe = 16, /obj/item/material/scythe = 34, /obj/item/shovel = 24, /obj/item/melee/baton = 22)
	for(var/path in expected)
		var/obj/item/I = new path(site)
		if(I.force != expected[path])
			errors += "[path] force [I.force], expected [expected[path]]"
		qdel(I)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Security saves matched.")
	return TRUE

/datum/unit_test/shock_vision
	name = "COMBAT - Shock vision"

/datum/unit_test/shock_vision/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/accuracy = H.ranged_accuracy_mods()
	var/grapple = H.grapple_penalty()
	H.stun_effect_act(2, 0, BP_CHEST)
	if(H.eye_blurry || H.shock_blur != 2 || H.ranged_accuracy_mods() != accuracy - 1 || H.grapple_penalty() != grapple + 1)
		errors += "Stun left [H.eye_blurry]/[H.shock_blur] blur, [H.ranged_accuracy_mods()]/[accuracy] accuracy and [H.grapple_penalty()]/[grapple] grapple penalty"
	H.apply_effect(1, EFFECT_EYE_BLUR)
	H.handle_impaired_vision()
	if(H.eye_blurry || H.shock_blur != 1 || !H.has_blurred_vision())
		errors += "Mixed blur recovered to [H.eye_blurry]/[H.shock_blur]"
	H.handle_impaired_vision()
	if(H.has_blurred_vision())
		errors += "Blur persisted at [H.eye_blurry]/[H.shock_blur]"
	for(var/path in list(/obj/item/projectile/energy/electrode/stunshot, /obj/item/projectile/beam/stun, /obj/item/projectile/beam/stun/lightning, /obj/item/projectile/beam/stun/shock))
		var/obj/item/projectile/P = new path(site)
		P.on_hit(H, 100, BP_CHEST)
		if(H.has_blurred_vision())
			errors += "Blocked [path] blurred vision"
		P.on_hit(H, 0, BP_CHEST)
		if(H.eye_blurry || !H.shock_blur)
			errors += "[path] left [H.eye_blurry]/[H.shock_blur] blur"
		H.recover_blur(INFINITY)
		qdel(P)
	H.apply_effect(2, EFFECT_EYE_BLUR)
	H.electrocute_act(8, null, 1, BP_CHEST)
	if(H.eye_blurry != 2 || !H.shock_blur)
		errors += "Electrocution left [H.eye_blurry]/[H.shock_blur] blur"
	H.recover_blur(INFINITY)
	var/obj/item/projectile/bullet/shotgun/rubber/R = new(site)
	R.on_hit(H, 0, BP_CHEST)
	if(!H.eye_blurry || H.shock_blur)
		errors += "Rubber slug left [H.eye_blurry]/[H.shock_blur] blur"
	qdel(R)
	qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Vision matched.")
	return TRUE

/datum/unit_test/nurgle_powers
	name = "PSI - Nurgle spells"

/datum/unit_test/nurgle_powers/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/B = new(site, SPECIES_HUMAN)
	for(var/mob/living/carbon/human/member in list(H, B))
		member.mind = new
		member.mind.current = member
		GLOB.nurgle_cult.grant_oath(member)
	var/singleton/psionic_power/focused/curse/C = GET_SINGLETON(/singleton/psionic_power/focused/curse)
	var/singleton/psionic_power/focused/boon/gift = GET_SINGLETON(/singleton/psionic_power/focused/boon)
	var/singleton/psionic_power/focused/field/miasma/M = GET_SINGLETON(/singleton/psionic_power/focused/field/miasma)
	var/singleton/psionic_power/focused/field/miasma/plague_wind/W = GET_SINGLETON(/singleton/psionic_power/focused/field/miasma/plague_wind)
	var/singleton/psionic_power/focused/summon_daemon/S = GET_SINGLETON(/singleton/psionic_power/focused/summon_daemon)
	var/datum/chaos_oath/nurgle/oath = B.mind.chaos_oath
	gift.apply_effect(H, B, PSI_RANK_BETA)
	if(!oath.champion_mark || oath.favour || gift.valid_target(H, B))
		errors += "early gift or duplicate"
	var/mob/living/carbon/human/outsider = new(site, SPECIES_HUMAN)
	outsider.mind = new
	outsider.mind.current = outsider
	outsider.set_attribute_modifier("test_vigor", list(SKILL_VIGOR = 20 - outsider.get_attribute(SKILL_VIGOR)))
	if(!gift.valid_target(H, outsider))
		errors += "eligible outsider rejected"
	gift.apply_effect(H, outsider, PSI_RANK_BETA, 0, 10)
	if(outsider.sworn_to_nurgle())
		errors += "Beta beat Vigor 20 with save total 15"
	gift.apply_effect(H, outsider, PSI_RANK_ALPHA_PLUS, 0, 10)
	var/datum/chaos_oath/nurgle/converted = outsider.mind.chaos_oath
	if(!istype(converted) || !converted.champion_mark || converted.favour || !(outsider.mind in GLOB.nurgle_cult.current_antagonists))
		errors += "Alpha Plus induction"
	if(outsider.sworn_to_nurgle())
		GLOB.nurgle_cult.remove_antagonist(outsider.mind)
	qdel(outsider)
	var/initial_toxins = B.getToxLoss()
	M.release(H, H, site, null, PSI_RANK_GAMMA, 3, 12)
	if(B.getToxLoss() != initial_toxins)
		errors += "Gamma harmed flock"
	M.release(H, H, site, null, PSI_RANK_ALPHA, 3, 12)
	if(B.getToxLoss() <= initial_toxins || H.getToxLoss())
		errors += "Alpha exposure"
	B.head = new /obj/item/clothing/head/helmet(B)
	W.expose(B, PSI_RANK_ALPHA, 24)
	if(!B.head.armor_wear || !B.physiology_modifiers?["psi_[W.type]"])
		errors += "wind wear [B.head.armor_wear] or weakness"
	for(var/grade = PSI_RANK_BETA to PSI_RANK_ALPHA_PLUS)
		for(var/i = 1 to 6)
			S.apply_effect(H, H, grade)
		if(length(H.mind.summoned_plaguebearers) != 3 + grade - PSI_RANK_BETA)
			errors += "grade [grade] summoned [length(H.mind.summoned_plaguebearers)]"
	for(var/weakref/ref in H.mind.summoned_plaguebearers)
		var/mob/living/D = ref.resolve()
		if(D?.faction != GLOB.nurgle_cult.faction || D.maxhealth != 85)
			errors += "lesser daemon"
		qdel(D)
	if(!S.has_room(H.mind, PSI_RANK_BETA))
		errors += "spent summons"
	if(C.curse_duration(1) != 20 MINUTES || C.curse_duration(5) != 60 MINUTES || C.curse_duration(11) != 180 MINUTES || C.curse_duration(12))
		errors += "curse duration"
	var/list/grant = list("load" = 1.3)
	C.bind_curse(H, B, grant, 20 MINUTES)
	var/list/drain = B.attribute_modifiers?["rot_curse"]
	if(drain?[SKILL_STRENGTH] != -5)
		errors += "missing temporary Strength loss"
	B.remove_attribute_modifier("rot_curse", drain)
	if(B.attribute_modifiers?["rot_curse"] || B.physiology_modifiers?["rot_curse"] != grant)
		errors += "Strength expiry affected the curse"
	C.expire_curse(weakref(H), weakref(B), grant)
	if(B.physiology_modifiers?["rot_curse"])
		errors += "timed curse"
	C.bind_curse(H, B, list("load" = 1.3), 0)
	B.remove_attribute_modifier("rot_curse", drain)
	C.expire_curse(weakref(H), weakref(B), grant)
	if(!B.physiology_modifiers?["rot_curse"] || !B.attribute_modifiers?["rot_curse"])
		errors += "stale timer"
	H.death()
	if(B.physiology_modifiers?["rot_curse"] || B.attribute_modifiers?["rot_curse"])
		errors += "caster death"
	qdel(B)
	qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Nurgle powers matched.")
	return TRUE

/datum/unit_test/biomancy_powers
	name = "PSI - Biomancy powers"

/datum/unit_test/biomancy_powers/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/T = new(site, SPECIES_HUMAN)
	var/singleton/psionic_power/focused/enhanced_vision/V = GET_SINGLETON(/singleton/psionic_power/focused/enhanced_vision)
	var/singleton/psionic_power/focused/enhanced_vision/mind_sight/M = GET_SINGLETON(/singleton/psionic_power/focused/enhanced_vision/mind_sight)
	V.apply_effect(H, H, PSI_RANK_THETA)
	if(H.equipment_darkness_modifier != 2 || (H.equipment_vision_flags & SEE_MOBS))
		errors += "Theta vision [H.equipment_darkness_modifier]"
	M.apply_effect(H, H, PSI_RANK_ZETA)
	if(!(H.equipment_vision_flags & SEE_MOBS))
		errors += "Mind Sight"
	H.set_physiology_modifiers("mind_sight", null)
	V.apply_effect(H, H, PSI_RANK_GAMMA)
	if(!(H.equipment_vision_flags & SEE_MOBS))
		errors += "Gamma thermal vision"
	var/singleton/psionic_power/focused/slow_metabolism/S = GET_SINGLETON(/singleton/psionic_power/focused/slow_metabolism)
	S.apply_effect(H, T, PSI_RANK_ZETA)
	if(T.physiology_multiplier("bleeding") != 0.6 || T.physiology_multiplier("respiration") != 0.6)
		errors += "metabolism"
	var/singleton/psionic_power/focused/iron_shell/shell = GET_SINGLETON(/singleton/psionic_power/focused/iron_shell)
	shell.apply_effect(H, H, PSI_RANK_ALPHA)
	H.apply_damage(40, DAMAGE_BRUTE, BP_CHEST, DAMAGE_FLAG_BULLET)
	if(!H.incapacitated() || H.getBruteLoss() || H.can_emote(VISIBLE_MESSAGE))
		errors += "shell protection or action lock"
	var/obj/item/melee/energy/powersword/sword = new(site)
	sword.active = TRUE
	H.apply_damage(20, DAMAGE_BRUTE, BP_CHEST, DAMAGE_FLAG_MELEE, sword)
	if(!H.getBruteLoss())
		errors += "power sword"
	H.dispel_iron_shell()
	if(H.iron_shell || H.incapacitated())
		errors += "shell release"
	qdel(sword)
	for(var/path in list(/singleton/psionic_power/focused/iron_arm, /singleton/psionic_power/focused/iron_arm/tentacle))
		var/singleton/psionic_power/focused/iron_arm/A = GET_SINGLETON(path)
		var/grip = T.grapple_multiplier("strength")
		A.apply_effect(T, T, PSI_RANK_BETA)
		var/obj/item/biomantic_arm/arm = T.get_active_hand()
		if(!istype(arm) || A.valid_target(T, T) || T.canUnEquip(arm))
			errors += "[path] hand reservation"
		if(istype(arm, /obj/item/biomantic_arm/tentacle) && T.grapple_multiplier("strength") <= grip)
			errors += "tentacle grip"
		if(istype(arm, /obj/item/biomantic_arm/tentacle))
			T.zone_sel = new /obj/screen/zone_sel(null)
			T.zone_sel.selecting = BP_CHEST
			T.a_intent = I_GRAB
			var/mob/living/carbon/human/victim = new(get_step(get_step(site, SOUTH), SOUTH), SPECIES_HUMAN)
			victim.stat = UNCONSCIOUS
			arm.apply_hit_effect(victim, T, BP_CHEST)
			var/obj/item/grab/G = T.get_inactive_hand()
			if(!istype(G) || G.affecting != victim || T.get_active_hand() != arm || !T.Adjacent(victim))
				errors += "tentacle pull [get_dist(T, victim)] tiles, grip [G]"
			if(istype(G))
				qdel(G)
			T.a_intent = I_DISARM
			victim.stat = UNCONSCIOUS
			arm.apply_hit_effect(victim, T, BP_CHEST)
			if(!victim.throwing)
				errors += "tentacle throw"
			qdel(victim)
			qdel(T.zone_sel)
			T.zone_sel = null
		arm?.attack_self(T)
		if(T.get_active_hand() || T.grapple_multiplier("strength") != grip)
			errors += "[path] release"
		T.swap_hand()
	var/singleton/psionic_power/focused/regeneration/R = GET_SINGLETON(/singleton/psionic_power/focused/regeneration)
	var/obj/item/organ/external/hand = T.get_organ(BP_L_HAND)
	hand.status |= ORGAN_BROKEN
	T.nutrition = 200
	R.regenerate(T, PSI_RANK_DELTA, T.regeneration_serial, 1)
	if((hand.status & ORGAN_BROKEN) || T.nutrition != 190)
		errors += "fracture repair"
	hand.removed()
	qdel(hand)
	if(!R.regrow(T, PSI_RANK_ALPHA) || !T.has_organ(BP_L_HAND))
		errors += "hand regrowth"
	var/obj/item/organ/internal/liver = T.internal_organs_by_name[BP_LIVER]
	liver.removed()
	qdel(liver)
	if(R.regrow(T, PSI_RANK_ALPHA) || !R.regrow(T, PSI_RANK_ALPHA_PLUS) || !T.internal_organs_by_name[BP_LIVER])
		errors += "liver regrowth"
	var/singleton/psionic_power/focused/haemorrhage/bleed = GET_SINGLETON(/singleton/psionic_power/focused/haemorrhage)
	var/blood = T.vessel.get_reagent_amount(/datum/reagent/blood)
	bleed.apply_effect(H, T, PSI_RANK_DELTA, 15)
	if(T.vessel.get_reagent_amount(/datum/reagent/blood) >= blood)
		errors += "Haemorrhage blood loss"
	var/singleton/psionic_power/focused/field/mass_mend/heal = GET_SINGLETON(/singleton/psionic_power/focused/field/mass_mend)
	heal.release(H, H, site, list(site), PSI_RANK_BETA)
	if(T.vessel.get_reagent_amount(/datum/reagent/blood) < blood)
		errors += "Mass Mend blood restoration"
	var/singleton/psionic_power/focused/field/blood_boil/boil = GET_SINGLETON(/singleton/psionic_power/focused/field/blood_boil)
	boil.scald(H, T, PSI_RANK_BETA, 30, 1)
	if(!T.getFireLoss())
		errors += "Blood Boil burn damage"
	var/singleton/psionic_power/focused/life_leech/leech = GET_SINGLETON(/singleton/psionic_power/focused/life_leech)
	if(leech.roll_damage(PSI_RANK_EPSILON, H) < 15 || psi_force_penetration(PSI_RANK_EPSILON) != 5)
		errors += "Epsilon leech"
	var/singleton/psionic_power/focused/mutilate/K = GET_SINGLETON(/singleton/psionic_power/focused/mutilate)
	var/mob/living/carbon/human/marine = new(site, SPECIES_ASTARTES)
	shell.apply_effect(H, H, PSI_RANK_ALPHA)
	K.apply_effect(T, H, PSI_RANK_ALPHA, 400)
	if(H.stat == DEAD)
		errors += "Mutilate bypassed Iron Shell"
	H.dispel_iron_shell()
	K.apply_effect(H, marine, PSI_RANK_ALPHA, 400)
	K.apply_effect(H, T, PSI_RANK_ALPHA, 400)
	if(marine.stat == DEAD || !marine.getBruteLoss() || T.stat != DEAD)
		errors += "Mutilate human [T.health], Astartes [marine.health]"
	qdel(marine)
	qdel(H)
	qdel(T)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Biomancy matched.")
	return TRUE

/datum/unit_test/pyromancy_powers
	name = "PSI - Pyromancy powers"

/datum/unit_test/pyromancy_powers/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/turf/mark = get_step(site, NORTH)
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/T = new(mark, SPECIES_HUMAN)
	H.psi = new(H)
	H.psi.disciplines |= PSI_PYROMANCY
	H.psi.set_grade(PSI_RANK_EPSILON)
	H.psi.suppressed = FALSE
	var/singleton/psionic_power/focused/flame_shield/S = GET_SINGLETON(/singleton/psionic_power/focused/flame_shield)
	var/singleton/psionic_power/focused/field/radial/extinguish/E = GET_SINGLETON(/singleton/psionic_power/focused/field/radial/extinguish)
	var/singleton/psionic_power/focused/field/breath/B = GET_SINGLETON(/singleton/psionic_power/focused/field/breath)
	var/singleton/psionic_power/focused/field/fireball/flare/F = GET_SINGLETON(/singleton/psionic_power/focused/field/fireball/flare)
	var/singleton/psionic_power/focused/spontaneous_combustion/C = GET_SINGLETON(/singleton/psionic_power/focused/spontaneous_combustion)
	if(S.min_rank != PSI_RANK_THETA || E.min_rank != PSI_RANK_ZETA || E.radius(PSI_RANK_ZETA) != 2)
		errors += "early fire protection"
	if(B.min_rank != PSI_RANK_EPSILON || F.min_rank != PSI_RANK_EPSILON || C.min_rank != PSI_RANK_EPSILON || B.radius(PSI_RANK_EPSILON) != 3)
		errors += "Epsilon attacks"
	if(F.damage_formula(PSI_RANK_DELTA) != "2d4 + 19" || B.damage_formula(PSI_RANK_DELTA) != "6d4 + 25" || C.damage_formula(PSI_RANK_DELTA) != "4d4 + 25")
		errors += "Delta damage changed"
	var/base_burn = H.physiology_multiplier("burn")
	S.apply_effect(H, H, PSI_RANK_THETA)
	var/shielded = H.physiology_multiplier("burn")
	if(abs(shielded - base_burn * 0.8) > 0.001)
		errors += "Theta shield [base_burn] to [shielded], expected [base_burn * 0.8]"
	var/singleton/psionic_power/focused/field/solar_flare/sun = GET_SINGLETON(/singleton/psionic_power/focused/field/solar_flare)
	sun.release(H, mark, mark, list(mark), PSI_RANK_BETA, 4)
	if(!T.eye_blind || T.getFireLoss())
		errors += "flare blindness [T.eye_blind], damage [T.getFireLoss()]"
	var/singleton/psionic_power/focused/field/fire_aura/A = GET_SINGLETON(/singleton/psionic_power/focused/field/fire_aura)
	A.release(H, H, site, list(site), PSI_RANK_GAMMA, 2, 4)
	if(T.getFireLoss() <= 0 || T.on_fire || H.getFireLoss())
		errors += "aura [T.getFireLoss()] fire [T.on_fire], caster [H.getFireLoss()]"
	H.fire_aura_serial++
	var/singleton/psionic_power/focused/field/sunbeam/ray = GET_SINGLETON(/singleton/psionic_power/focused/field/sunbeam)
	var/before = T.getFireLoss()
	var/list/line = ray.pattern(site, mark, PSI_RANK_BETA, 0)
	if(!(mark in line) || (site in line))
		errors += "beam line"
	ray.release(H, mark, mark, line, PSI_RANK_BETA, 0, 30)
	if(T.getFireLoss() <= before)
		errors += "beam damage"
	var/singleton/psionic_power/focused/field/lava/L = GET_SINGLETON(/singleton/psionic_power/focused/field/lava)
	var/singleton/psionic_power/focused/field/lava/inferno/I = GET_SINGLETON(/singleton/psionic_power/focused/field/lava/inferno)
	var/singleton/psionic_power/focused/field/fire_leap/J = GET_SINGLETON(/singleton/psionic_power/focused/field/fire_leap)
	if(J.valid_target(H, mark))
		errors += "leap to occupied tile"
	L.release(H, mark, mark, list(mark), PSI_RANK_DELTA, 1, 20)
	var/obj/effect/warp_fire/lava/pool = locate() in mark
	before = T.getFireLoss()
	pool?.burn(T)
	if(!pool || T.next_lava_burn <= world.time || T.getFireLoss() != before)
		errors += "lava contact cooldown"
	I.release(H, mark, mark, list(mark), PSI_RANK_DELTA, 2, 12)
	E.release(H, H, site, list(mark), PSI_RANK_ZETA)
	if(QDELETED(pool) || (locate(/obj/effect/warp_fire/inferno) in mark) || T.on_fire)
		errors += "quenching"
	if(pool)
		L.sustain(list(pool), world.time)
		if(!QDELETED(pool) || get_step(site, NORTH) != mark)
			errors += "lava expiry"
	qdel(T)
	if(J.valid_target(H, mark))
		errors += "leap to cold ground"
	I.release(H, mark, mark, list(mark), PSI_RANK_DELTA, 2, 12)
	if(!J.valid_target(H, mark))
		errors += "inferno destination"
	J.release(H, mark, mark)
	if(H.loc != mark)
		errors += "fire leap"
	E.release(H, H, mark, list(mark), PSI_RANK_ZETA)
	var/singleton/psionic_power/focused/field/fireball/delayed/D = GET_SINGLETON(/singleton/psionic_power/focused/field/fireball/delayed)
	D.detonate(site, null, PSI_RANK_ALPHA, D.radius(PSI_RANK_ALPHA), 260)
	var/obj/effect/fireball_fuse/fuse = locate() in site
	if(!fuse || D.radius(PSI_RANK_BETA) >= D.radius(PSI_RANK_ALPHA))
		errors += "delayed fireball"
	if(fuse)
		qdel(fuse)
	H.mind = new
	H.mind.current = H
	var/obj/item/metamagic_rod/maximize/maximize = new(site)
	var/obj/item/metamagic_rod/empower/empower = new(site)
	H.put_in_active_hand(empower)
	empower.primed = TRUE
	if(D.dice_count(PSI_RANK_ALPHA, H) != 25 || D.cast_radius(PSI_RANK_ALPHA, maximize) != 7 || A.cast_radius(PSI_RANK_GAMMA, maximize) != 3 || sun.cast_radius(PSI_RANK_BETA, maximize) != 4)
		errors += "rod scaling"
	D.roll_damage(PSI_RANK_ALPHA, H)
	if(empower.primed)
		errors += "Empower charge"
	H.put_in_inactive_hand(maximize)
	maximize.primed = TRUE
	if(!maximize.discharge(H) || maximize.primed)
		errors += "Maximize charge"
	qdel(maximize)
	qdel(empower)
	qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Pyromancy matched.")
	return TRUE

/datum/unit_test/electromancy_powers
	name = "PSI - Electromancy and rune travel"

/datum/unit_test/electromancy_powers/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/turf/mark = get_step(site, NORTH)
	var/turf/remote = locate(site.x, site.y, site.z == 1 ? 2 : 1)
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/T = new(mark, SPECIES_HUMAN)
	H.mind = new
	H.mind.current = H
	H.psi = new(H)
	H.psi.disciplines |= PSI_ELECTROMANCY
	H.psi.set_grade(PSI_RANK_DELTA)
	H.psi.suppressed = FALSE
	var/singleton/psionic_power/focused/rune_step/S = GET_SINGLETON(/singleton/psionic_power/focused/rune_step)
	var/singleton/psionic_power/focused/gateway/G = GET_SINGLETON(/singleton/psionic_power/focused/gateway)
	var/singleton/psionic_power/focused/field/recharge_cell/C = GET_SINGLETON(/singleton/psionic_power/focused/field/recharge_cell)
	var/singleton/psionic_power/focused/field/chain/L = GET_SINGLETON(/singleton/psionic_power/focused/field/chain)
	var/singleton/psionic_power/focused/lightning_blast/grasp/A = GET_SINGLETON(/singleton/psionic_power/focused/lightning_blast/grasp)
	var/singleton/psionic_power/focused/lightning_blast/bolt/B = GET_SINGLETON(/singleton/psionic_power/focused/lightning_blast/bolt)
	var/singleton/psionic_power/focused/field/tempest/F = GET_SINGLETON(/singleton/psionic_power/focused/field/tempest)
	var/singleton/psionic_power/focused/lightning_shield/D = GET_SINGLETON(/singleton/psionic_power/focused/lightning_shield)
	H.psi.learning_grades[PSI_ELECTROMANCY] = PSI_RANK_DELTA
	if(/mob/living/proc/rune_mark in H.verbs)
		errors += "Delta mark"
	H.psi.select_mode(PSI_PUSH)
	if((/mob/living/proc/rune_mark in H.verbs) || S.available_to(H.psi))
		errors += "Push bypassed Rune Step learning"
	H.psi.select_mode(PSI_UNFETTERED)
	H.psi.set_grade(PSI_RANK_GAMMA)
	H.psi.practise_discipline(PSI_ELECTROMANCY, 750)
	if(!(/mob/living/proc/rune_mark in H.verbs) || !S.in_range(H, remote, PSI_RANK_GAMMA, list(remote.z)) || S.in_range(H, remote, PSI_RANK_GAMMA, list(site.z)) || !S.in_range(H, remote, PSI_RANK_BETA, list(site.z)))
		errors += "Rune range or access"
	if(L.min_rank != PSI_RANK_EPSILON || L.damage_formula(PSI_RANK_EPSILON) != "4d6 + 12" || L.damage_formula(PSI_RANK_DELTA) != "6d6 + 23")
		errors += "Chain Lightning progression"
	for(var/grade = PSI_RANK_ZETA to PSI_RANK_ALPHA_PLUS)
		if(A.dice_count(grade) * 3.5 + A.damage_bonus[grade - A.min_rank + 1] <= B.dice_count(grade) * 3.5 + B.damage_bonus[grade - B.min_rank + 1])
			errors += "Grasp at [grade]"
	var/obj/item/cell/standard/cell = new(site)
	cell.maxcharge = 1000
	for(var/grade in list(PSI_RANK_THETA, PSI_RANK_DELTA, PSI_RANK_ALPHA_PLUS))
		cell.charge = 0
		C.begin_cast(H, cell, grade)
		if(cell.charge != (grade == PSI_RANK_THETA ? 50 : (grade == PSI_RANK_DELTA ? 200 : 600)))
			errors += "Recharge [grade] gave [cell.charge]"
	var/list/before = T.modify_damage_by_armor(BP_CHEST, 100, DAMAGE_BRUTE, DAMAGE_FLAG_BULLET, T, preview = TRUE)
	var/list/melee = T.modify_damage_by_armor(BP_CHEST, 100, DAMAGE_BRUTE, 0, T, preview = TRUE)
	D.apply_effect(T, T, PSI_RANK_EPSILON)
	var/list/after = T.modify_damage_by_armor(BP_CHEST, 100, DAMAGE_BRUTE, DAMAGE_FLAG_BULLET, T, preview = TRUE)
	var/list/strike = T.modify_damage_by_armor(BP_CHEST, 100, DAMAGE_BRUTE, 0, T, preview = TRUE)
	if(after[1] >= before[1] || melee[1] != strike[1])
		errors += "Shield bullets [before[1]]/[after[1]], melee [melee[1]]/[strike[1]]"
	var/obj/item/clothing/suit/armor/vest/V = new(H)
	H.mind.lightning_runes = list()
	if(!H.can_mark_rune(V, "V", H.mind.lightning_runes))
		errors += "Cannot mark carried vest"
	var/obj/decal/cleanable/step_rune/R = new(V)
	R.inscribe(H.mind.lightning_runes, "V")
	V.forceMove(T)
	if(R.site() != mark || R.landing() == mark || !R.landing() || G.valid_target(H, R))
		errors += "Carried rune landing or privacy"
	var/turf/clear = R.landing()
	if(!clear)
		clear = get_step(site, EAST)
	V.forceMove(clear)
	if(!S.valid_target(H, R) || R.site() != V.loc)
		errors += "Dropped armour destination"
	else
		var/singleton/psionic_power/focused/field/lightning_jaunt/J = GET_SINGLETON(/singleton/psionic_power/focused/field/lightning_jaunt)
		if(J.valid_target(H, T) || !J.valid_target(H, clear))
			errors += "Jaunt occupancy"
		else
			J.begin_cast(H, clear, PSI_RANK_GAMMA)
			if(H.loc != clear)
				errors += "Jaunt landing"
			H.forceMove(site)
		S.begin_cast(H, R, PSI_RANK_GAMMA)
		if(H.loc != V.loc)
			errors += "Rune Step arrived at [H.x],[H.y], expected [V.x],[V.y]"
		H.forceMove(site)
	qdel(V)
	if(length(H.mind.lightning_runes))
		errors += "Destroyed vest retained mark"
	var/obj/decal/cleanable/step_rune/shared = new(clear)
	shared.inscribe(GLOB.tzeentch_cult.step_runes, "test-\ref[H]")
	if(!G.valid_target(H, shared) || S.valid_target(H, shared))
		errors += "Shared rune permissions gate [G.valid_target(H, shared)], personal [S.valid_target(H, shared)], landing [shared.landing()]"
	T.forceMove(clear)
	if(shared.landing() || G.valid_target(H, shared))
		errors += "Occupied floor mark"
	T.forceMove(mark)
	qdel(shared)
	var/obj/item/clothing/suit/armor/vest/coat = new(T)
	var/obj/decal/cleanable/step_rune/mobile = new(coat)
	mobile.inscribe(GLOB.tzeentch_cult.step_runes, "test-\ref[H]")
	if(!G.valid_target(H, mobile) || S.valid_target(H, mobile))
		errors += "Shared armour destination"
	else
		G.begin_cast(H, mobile, PSI_RANK_BETA)
		var/obj/portal/warp_gate/entrance = locate() in site
		var/obj/portal/warp_gate/exit_gate = locate() in mark
		coat.forceMove(clear)
		if(!entrance || entrance.target != exit_gate || !exit_gate || exit_gate.loc != mark || mobile.site() != clear)
			errors += "Gateway followed the coat"
		qdel(entrance)
	qdel(coat)
	H.psi.start_lightning(PSI_RANK_DELTA, 10)
	H.forceMove(remote)
	if(H.psi.lightning_until)
		errors += "Changed Z with Call Lightning"
	H.forceMove(site)
	H.set_dir(NORTH)
	var/obj/item/metamagic_rod/maximize/rod = new(site)
	if(F.cast_radius(PSI_RANK_ALPHA, rod) != 17 || F.radius(PSI_RANK_ALPHA_PLUS) != 19)
		errors += "Storm reach"
	F.release(H, H, site, list(), PSI_RANK_ALPHA, 3, 45)
	if(H.getFireLoss() || T.getFireLoss() <= 0)
		errors += "Storm caster [H.getFireLoss()], target [T.getFireLoss()]"
	qdel(rod)
	qdel(cell)
	qdel(T)
	qdel(H.mind)
	qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Electromancy matched.")
	return TRUE

/datum/unit_test/psyker_aura_reading
	name = "PSI - Reading disciplines"

/datum/unit_test/psyker_aura_reading/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/T = new(site, SPECIES_HUMAN)
	for(var/mob/living/carbon/human/P in list(H, T))
		P.psi = new(P)
		P.psi.disciplines = list(PSI_BIOMANCY)
		P.psi.set_grade(PSI_RANK_DELTA)
		P.psi.suppressed = FALSE
	if(!H.can_read_aura(T) || H.can_read_aura(H) || H.aura_read_times)
		errors += "Inspection eligibility or automatic roll"
	if(H.read_aura(T, 11, 2) != PSI_BIOMANCY || H.read_aura(T, 20) || H.aura_read_times?["\ref[T]"] != world.time + 5 MINUTES)
		errors += "Ordinary reading or cooldown"
	H.aura_read_times["\ref[T]"] = world.time
	T.psi.active_disciplines |= PSI_TZEENTCH
	if(H.read_aura(T, 20, 10.5) || H.read_aura(T, 20, 20))
		errors += "Disadvantage or failure cooldown"
	H.aura_read_times = null
	if(H.read_aura(T, 11, 11) != PSI_TZEENTCH)
		errors += "Concealed discipline"
	H.aura_read_times = null
	T.psi.active_disciplines = list(PSI_NURGLE)
	if(H.read_aura(T, 10.5, 20))
		errors += "Ignored lower first roll"
	H.psi.suppressed = TRUE
	if(H.can_read_aura(T))
		errors += "Suppressed reader"
	qdel(T)
	qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Readings matched.")
	return TRUE

/datum/unit_test/psyker_aura_palette
	name = "PSI - Cult aura colours"

/datum/unit_test/psyker_aura_palette/start_test()
	var/list/errors = list()
	var/mob/living/carbon/human/H = new(get_safe_turf(), SPECIES_HUMAN)
	var/datum/mind/M = new
	H.mind = M
	M.current = H
	H.psi = new(H)
	var/list/light = list()
	var/list/dark = list()
	for(var/id in GLOB.imperial_disciplines)
		H.psi.disciplines = list(id)
		H.psi.set_grade(PSI_RANK_DELTA)
		light[id] = H.psi.aura_color
		H.psi.set_grade(PSI_RANK_GAMMA)
		dark[id] = H.psi.aura_color
	H.psi.disciplines = list(PSI_BIOMANCY)
	for(var/path in list(/datum/blood_oath, /datum/chaos_oath/tzeentch, /datum/chaos_oath/nurgle, /datum/chaos_oath/slaanesh))
		M.chaos_oath = new path
		H.set_warp_favour(1)
		H.psi.set_grade(PSI_RANK_DELTA)
		var/chosen = M.chaos_oath.aura_discipline
		if(!(chosen in light) || H.psi.aura_color != light[chosen])
			errors += "[path] chose [chosen] at Delta"
		H.psi.set_grade(PSI_RANK_GAMMA)
		if(M.chaos_oath.aura_discipline != chosen || H.psi.aura_color != dark[chosen])
			errors += "[path] changed hue at Gamma"
		M.chaos_oath.aura_discipline = PSI_PYROMANCY
		H.psi.set_grade(PSI_RANK_DELTA)
		if(H.psi.aura_color != light[PSI_PYROMANCY] || (PSI_PYROMANCY in H.psi.active_disciplines))
			errors += "[path] Pyromancy appearance or access"
		H.set_warp_favour(0)
		if(H.psi.aura_color != light[PSI_BIOMANCY])
			errors += "[path] Biomancy hue did not return"
		QDEL_NULL(M.chaos_oath)
	qdel(H)
	qdel(M)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Aura colours matched.")
	return TRUE

/datum/unit_test/psyker_runes
	name = "PSI - Rune offerings and auras"

/datum/unit_test/psyker_runes/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/T = new(site, SPECIES_HUMAN)
	H.psi = new(H)
	H.psi.disciplines |= PSI_ELECTROMANCY
	H.psi.set_grade(PSI_RANK_GAMMA)
	H.psi.suppressed = FALSE
	T.psi = new(T)
	T.psi.disciplines |= PSI_BIOMANCY
	T.psi.set_grade(PSI_RANK_IOTA)
	var/image/own = H.psi.get_aura_image()
	var/image/other = T.psi.get_aura_image()
	if(H.psi.can_see_aura(own) || !H.psi.can_see_aura(other) || T.psi.can_see_aura(own))
		errors += "Self or suppressed viewer"
	T.psi.suppressed = FALSE
	if(!T.psi.can_see_aura(own) || T.psi.can_see_aura(other))
		errors += "Other viewer"
	var/previous = 0
	for(var/grade = PSI_RANK_IOTA to PSI_RANK_ALPHA_PLUS)
		T.psi.set_grade(grade)
		var/opacity = T.psi.aura_opacity()
		T.psi.suppressed = TRUE
		if(opacity <= previous || T.psi.aura_opacity() >= opacity)
			errors += "Aura [grade] opacity [opacity]"
		previous = opacity
		T.psi.suppressed = FALSE
	var/blood = H.vessel.get_reagent_amount(/datum/reagent/blood)
	var/obj/item/stack/material/silver/ten/sheets = new(site)
	H.put_in_active_hand(sheets)
	if(!H.pay_rune_offering(sheets, site) || sheets.get_amount() != 9 || H.valid_rune_metal(sheets, sheets))
		errors += "Silver stack or surface"
	H.drop_from_inventory(sheets)
	if(H.pay_rune_offering(sheets, site) || sheets.get_amount() != 9)
		errors += "Dropped stack"
	var/obj/item/ore/gold/ore = new(site)
	H.put_in_inactive_hand(ore)
	if(!H.pay_rune_offering(ore, site) || !QDELETED(ore))
		errors += "Gold ore"
	var/obj/item/material/coin/silver/coin = new(site)
	H.put_in_active_hand(coin)
	H.warp_power = 0
	if(H.pay_rune_offering(coin, site, TRUE) || QDELETED(coin))
		errors += "Coin consumed without Power"
	H.warp_power = 20
	if(!H.pay_rune_offering(coin, site, TRUE) || !QDELETED(coin) || H.warp_power != 15)
		errors += "Coin or rite Power [H.warp_power]"
	var/obj/item/ore/diamond/stone = new(site)
	H.put_in_active_hand(stone)
	if(H.pay_rune_offering(stone, site) || H.pay_rune_offering(null, site) || H.vessel.get_reagent_amount(/datum/reagent/blood) != blood)
		errors += "Invalid payment or unexpected blood loss"
	if(!H.pay_rune_offering("blood", site) || H.vessel.get_reagent_amount(/datum/reagent/blood) != blood - 100)
		errors += "Blood cost from [blood]"
	H.vessel.remove_reagent(/datum/reagent/blood, blood - 150)
	if(H.pay_rune_offering("blood", site, TRUE) || H.vessel.get_reagent_amount(/datum/reagent/blood) != 50 || H.warp_power != 15)
		errors += "Insufficient blood"
	qdel(stone)
	qdel(sheets)
	qdel(T)
	qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Checks passed.")
	return TRUE

/datum/unit_test/summon_rune_party
	name = "PSI - Summon Rune Party"

/datum/unit_test/summon_rune_party/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/turf/mark = get_step(site, NORTH)
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/T = new(mark, SPECIES_HUMAN)
	var/mob/living/carbon/human/other = new(mark, SPECIES_HUMAN)
	var/datum/mind/M = new
	H.mind = M
	M.current = H
	H.psi = new(H)
	H.psi.disciplines |= PSI_ELECTROMANCY
	H.psi.learning_grades[PSI_ELECTROMANCY] = PSI_RANK_BETA
	H.psi.set_grade(PSI_RANK_BETA)
	H.psi.suppressed = FALSE
	var/singleton/psionic_power/rune_party/S = GET_SINGLETON(/singleton/psionic_power/rune_party)
	if(S.available_to(H.psi) || (/mob/living/proc/summon_rune_party in H.verbs))
		errors += "Beta access"
	H.psi.select_mode(PSI_PUSH)
	if(S.available_to(H.psi) || (/mob/living/proc/summon_rune_party in H.verbs))
		errors += "Push bypassed Summon Rune Party learning"
	H.psi.select_mode(PSI_UNFETTERED)
	H.psi.set_grade(PSI_RANK_ALPHA)
	H.psi.practise_discipline(PSI_ELECTROMANCY, 1500)
	H.warp_power = 300
	M.lightning_runes = list()
	var/obj/item/clothing/suit/armor/vest/V = new(mark)
	var/obj/decal/cleanable/step_rune/R = new(V)
	R.inscribe(M.lightning_runes, "Squad")
	var/list/levels = list(site.z)
	T.put_in_active_hand(V)
	if(R.summon_wearer(H, levels))
		errors += "Hand counted as worn"
	T.drop_from_inventory(V)
	T.equip_to_slot_if_possible(V, slot_wear_suit)
	if(R.summon_wearer(H, levels) != T || R.summon_wearer(H, list()) || R.summon_wearer(T, levels))
		errors += "Wearer, range or self check"
	if(S.summon(H, R, other) || H.warp_power != 300)
		errors += "Changed wearer spent Power"
	var/list/options = list()
	var/list/wearers = list()
	S.collect(H, M.lightning_runes, "Personal", levels, options, wearers)
	if(length(options) != 1 || wearers[T] != R)
		errors += "Personal choices"
	if(!S.summon(H, R, T) || T.loc == mark || get_dist(H, T) != 1 || other.loc != mark || H.warp_power != 195 || !H.perils)
		errors += "Alpha summon Power [H.warp_power], target [T.x],[T.y], Perils [H.perils]"
	if(S.summon(H, R, T) || H.warp_power != 195)
		errors += "Reuse"
	qdel(R)
	H.psi.disciplines.Cut()
	H.psi.set_grade(PSI_RANK_ALPHA_PLUS)
	var/datum/chaos_oath/tzeentch/oath = new
	M.chaos_oath = oath
	oath.favour = 39
	oath.apply_favour(H)
	if(S.available_to(H.psi))
		errors += "Below Far Step favour"
	oath.favour = 40
	oath.apply_favour(H)
	if(!S.available_to(H.psi) || !(/mob/living/proc/summon_rune_party in H.verbs))
		errors += "Missing cult access"
	T.forceMove(mark)
	R = new(V)
	R.inscribe(GLOB.tzeentch_cult.step_runes, "Party-\ref[H]")
	H.psi.next_power_use = 0
	H.psi.power_ready.Cut()
	H.warp_power = 300
	if(!H.psi.suppressed || S.summon(H, R, T) || H.warp_power != 300)
		errors += "Suppression after changing discipline"
	H.psi.suppressed = FALSE
	if(R.summon_wearer(H, list()) || !S.summon(H, R, T) || T.loc == mark || other.loc != mark || H.warp_power != 202)
		errors += "Cult range or Power [H.warp_power]"
	qdel(R)
	M.chaos_oath = null
	H.set_warp_favour(0, null)
	if(/mob/living/proc/summon_rune_party in H.verbs)
		errors += "Verb after oath removal"
	qdel(oath)
	qdel(M)
	qdel(H)
	qdel(T)
	qdel(other)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Summons matched.")
	return TRUE

/datum/unit_test/psi_sustained_effects
	name = "PSI - Aura replacement and spell interception"

/datum/unit_test/psi_sustained_effects/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/turf/near = get_step(site, EAST)
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/datum/psi_complexus/P = new(H)
	H.psi = P
	P.disciplines = list(PSI_TELEKINESIS, PSI_PYROMANCY, PSI_NURGLE, PSI_TZEENTCH)
	P.set_grade(PSI_RANK_ALPHA)
	P.suppressed = FALSE
	var/singleton/psionic_power/focused/field/miasma/M = GET_SINGLETON(/singleton/psionic_power/focused/field/miasma)
	var/singleton/psionic_power/focused/field/miasma/plague_wind/W = GET_SINGLETON(/singleton/psionic_power/focused/field/miasma/plague_wind)
	var/singleton/psionic_power/focused/field/fire_aura/A = GET_SINGLETON(/singleton/psionic_power/focused/field/fire_aura)
	M.release(H, H, site, null, P.rating, 3, 12)
	var/datum/callback/old = P.concentration[M.type]
	W.release(H, H, site, null, P.rating, 4, 20)
	var/serial = H.rot_generation
	P.release_focus(M.type, old)
	if(length(P.concentration) != 1 || !P.concentration[W.type] || H.rot_generation != serial)
		errors += "old Miasma stopped Plague Wind"
	M.release(H, H, site, null, P.rating, 3, 12)
	P.release_focus(M.type, old)
	if(length(P.concentration) != 1 || !P.concentration[M.type])
		errors += "Miasma replacement"
	A.release(H, H, site, null, P.rating, 2, 5)
	var/obj/structure/closet/C = new(near)
	H.forceMove(C)
	if(length(P.concentration) || GLOB.moved_event.is_listening(H, A) || GLOB.moved_event.is_listening(H, M))
		errors += "aura survived containment"
	H.forceMove(site)
	qdel(C)
	var/singleton/psionic_power/focused/quen/Q = GET_SINGLETON(/singleton/psionic_power/focused/quen)
	var/singleton/psionic_power/focused/glimpse/G = GET_SINGLETON(/singleton/psionic_power/focused/glimpse)
	Q.apply_effect(H, H, P.rating)
	G.apply_effect(H, H, P.rating)
	P.disciplines -= PSI_TZEENTCH
	P.update()
	if(length(P.concentration) != 1 || !P.quen_grade || H.physiology_modifiers?["psi_[G.type]"])
		errors += "lost discipline retained Glimpse or stripped Quen"
	var/mob/living/carbon/human/caster = new(near, SPECIES_HUMAN)
	var/obj/item/psychic_power/telekinesis/grip = new(H)
	grip.set_focus(caster, P.rating)
	var/singleton/psionic_power/focused/shove/push = GET_SINGLETON(/singleton/psionic_power/focused/shove)
	if(intercept_warp_attack(site, near, 30) || !grip.grip_in_reach() || !push.valid_target(H, caster))
		errors += "clear path intercepted"
	var/obj/kine_barrier/barrier = new(near)
	if(!intercept_warp_attack(site, near, 30) || grip.grip_in_reach() || push.valid_target(H, caster))
		errors += "attack crossed Kine Barrier"
	qdel(grip)
	qdel(barrier)
	var/singleton/psionic_power/focused/field/fireball/flare/flash = GET_SINGLETON(/singleton/psionic_power/focused/field/fireball/flare)
	flash.detonate(site, H, P.rating, 0, 25, caster)
	if(P.quen_grade || H.getFireLoss())
		errors += "Sunburst bypassed Quen"
	Q.apply_effect(H, H, P.rating)
	var/singleton/psionic_power/focused/field/fireball/F = GET_SINGLETON(/singleton/psionic_power/focused/field/fireball)
	F.detonate(site, H, P.rating, 1, 30, caster)
	if(P.quen_grade || H.getFireLoss())
		errors += "Fireball bypassed Quen"
	Q.apply_effect(H, H, P.rating)
	var/obj/psi_flame_wall/wall = new(site, P.rating, 25, caster)
	if(wall.cast_grade != P.rating || wall.source?.resolve() != caster || P.quen_grade || H.getFireLoss())
		errors += "flame wall grade [wall.cast_grade], ward [P.quen_grade], burns [H.getFireLoss()]"
	qdel(caster)
	Q.apply_effect(H, H, P.rating)
	H.next_psi_flame_burn = 0
	wall.burn(H)
	if(P.quen_grade || H.getFireLoss())
		errors += "flame wall bypassed Quen after caster deletion"
	qdel(wall)
	qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Matched.")
	return TRUE

/datum/unit_test/telekinesis_powers
	name = "PSI - Telekinesis and concentration"

/datum/unit_test/telekinesis_powers/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/turf/near = get_step(site, EAST)
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/T = new(near, SPECIES_HUMAN)
	H.mind = new("tk_test")
	H.mind.current = H
	H.psi = new(H)
	var/datum/psi_complexus/P = H.psi
	P.disciplines = list(PSI_TELEKINESIS, PSI_BIOMANCY)
	P.set_grade(PSI_RANK_THETA)
	P.suppressed = FALSE
	var/singleton/psionic_power/focused/quen/Q = GET_SINGLETON(/singleton/psionic_power/focused/quen)
	var/singleton/psionic_power/focused/quen/shield/S = GET_SINGLETON(/singleton/psionic_power/focused/quen/shield)
	var/singleton/psionic_power/focused/field/pull/pull = GET_SINGLETON(/singleton/psionic_power/focused/field/pull)
	var/singleton/psionic_power/focused/field/kine_blade/K = GET_SINGLETON(/singleton/psionic_power/focused/field/kine_blade)
	var/singleton/psionic_power/focused/feather_fall/mass/F = GET_SINGLETON(/singleton/psionic_power/focused/feather_fall/mass)
	var/singleton/psionic_power/focused/field/annihilation/A = GET_SINGLETON(/singleton/psionic_power/focused/field/annihilation)
	var/obj/item/projectile/bullet/bolt/B = new(site)
	if(!Q.available_to(P) || !pull.available_to(P) || pull.cast_reach(P) != 4 || S.available_to(P) || (/mob/living/proc/mark_kine_item in H.verbs))
		errors += "Theta unlocks"
	Q.apply_effect(H,H,P.rating)
	if(H.quen_intercepts(1, DAMAGE_FLAG_BYPASS_PSI) || !H.quen_intercepts(12, DAMAGE_FLAG_MELEE) || H.quen_intercepts(12, DAMAGE_FLAG_MELEE))
		errors += "single hit"
	Q.apply_effect(H,H,P.rating)
	if(H.quen_intercepts(B.damage, DAMAGE_FLAG_BULLET, B) || P.quen_grade)
		errors += "bolt bypass"
	P.set_grade(PSI_RANK_ZETA)
	S.apply_effect(H,H,P.rating)
	if(!T.quen_intercepts(12, DAMAGE_FLAG_MELEE) || P.field_hits)
		errors += "adjacent field"
	S.apply_effect(H,H,P.rating)
	P.break_quen_channel(pull)
	if(P.field_hits || length(P.concentration))
		errors += "channel break"
	Q.apply_effect(H,H,P.rating)
	var/singleton/psionic_power/focused/enhanced_vision/V = GET_SINGLETON(/singleton/psionic_power/focused/enhanced_vision)
	V.apply_effect(H,H,P.rating)
	if(P.quen_grade || length(P.concentration) != 1)
		errors += "single concentration"
	P.set_grade(PSI_RANK_DELTA)
	Q.apply_effect(H,H,P.rating)
	if(length(P.concentration) != 2 || !H.quen_intercepts(B.damage, DAMAGE_FLAG_BULLET, B))
		errors += "Delta concentration or bolt"
	S.apply_effect(H,H,P.rating)
	if(!H.quen_intercepts(20, DAMAGE_FLAG_MELEE) || P.field_hits != 2)
		errors += "shared charges"
	P.field_recovery -= 5 SECONDS
	P.refresh_quen_hits()
	if(P.field_hits != 3)
		errors += "charge recovery"
	P.set_grade(PSI_RANK_ALPHA)
	F.apply_effect(H,H,P.rating)
	if(length(P.concentration) != 3 || !length(T.feather_fall) || !length(H.feather_fall))
		errors += "mass fall or Alpha concentration"
	T.handle_fall_effect(near)
	if(T.getBruteLoss())
		errors += "fall damage"
	P.clear_concentration()
	if(length(T.feather_fall) || length(H.feather_fall) || (P in GLOB.quen_fields) || H.physiology_modifiers?[V.bar_icon])
		errors += "cleanup"
	// The safe landmark is beside bulkheads. Check the footprint in open space.
	var/turf/open = locate(12, 12, site.z)
	var/list/footprint = A.pattern(site, open, P.rating, 0)
	if(length(footprint) != 16 || !(open in footprint))
		errors += "Annihilation covered [length(footprint)] tiles at [open]"
	var/list/glyphs = icon_states('icons/map_project/port/psyker_glyphs.dmi')
	for(var/singleton/psionic_power/spell in P.get_powers_by_faculty(PSI_TELEKINESIS))
		if(!(spell.bar_icon in glyphs))
			errors += "[spell.name] lacks [spell.bar_icon]"
	Q.apply_effect(H,H,P.rating)
	H.apply_damage(30, DAMAGE_BRUTE, BP_CHEST, DAMAGE_FLAG_MELEE)
	if(P.quen_grade || H.getBruteLoss())
		errors += "melee interception"
	Q.apply_effect(H,H,P.rating)
	H.bullet_act(B, BP_CHEST)
	if(P.quen_grade || H.getBruteLoss())
		errors += "bolt interception"
	F.apply_effect(H,H,P.rating)
	S.apply_effect(H,H,P.rating)
	Q.apply_effect(H,H,P.rating)
	P.set_grade(PSI_RANK_EPSILON)
	if(length(P.concentration) != 1 || !P.quen_grade || length(T.feather_fall) || (P in GLOB.quen_fields))
		errors += "grade drop"
	P.clear_concentration()
	P.set_grade(PSI_RANK_ALPHA)
	var/obj/item/storage/backpack/bag = new(H)
	H.equip_to_slot_or_del(bag, slot_back)
	var/obj/item/material/knife/table/knife = new(bag)
	var/obj/item/stack/material/rods/rods = new(bag)
	if(!(/mob/living/proc/mark_kine_item in H.verbs) || !H.kine_item_allowed(knife) || H.kine_item_allowed(rods))
		errors += "mark selection"
	P.kine_marks = list(weakref(knife))
	knife.forceMove(site)
	if(P.next_kine_blade())
		errors += "floor blade"
	knife.forceMove(bag)
	P.kine_marks = list(weakref(knife))
	K.begin_cast(H, near, P.rating)
	if(knife.loc != site || !istype(knife.throwing, /datum/thrownthing/telekinetic) || length(P.kine_marks))
		errors += "blade launch"
	if(P.power_cost(Q.cost, Q) <= Q.cost)
		errors += "scaling price"
	qdel(B)
	qdel(knife)
	qdel(H)
	qdel(T)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Matched.")
	return TRUE

/datum/unit_test/creature_strikes
	name = "Combat - Creature sounds and melee effects"

/datum/unit_test/creature_strikes/start_test()
	var/list/styles = icon_states('icons/map_project/port/melee_swipes.dmi')
	var/list/errors = list()
	for(var/mob/living/simple_animal/animal as anything in typesof(/mob/living/simple_animal))
		if(initial(animal.natural_weapon) && initial(animal.attack_sound) == 'sound/effects/rustle2.ogg')
			errors += "[animal] needs a creature sound"
		if(!isfile(get_sfx(initial(animal.attack_sound))) || !isfile(get_sfx(initial(animal.strike_sound))) || !(initial(animal.strike_style) in styles))
			errors += "[animal] lacks a call, swing sound or swipe"
	var/list/daemons = typesof(/mob/living/simple_animal/hostile/daemon, /mob/living/simple_animal/hostile/shadow)
	for(var/mob/living/simple_animal/hostile/D as anything in daemons)
		var/list/states = icon_states(initial(D.icon))
		if(!(initial(D.icon_living) in states) || !(initial(D.icon_dead) in states))
			errors += "[D] missing living or dead state in [initial(D.icon)]"
	var/list/expected = list(
		/obj/item/natural_weapon/claws = "claw",
		/obj/item/natural_weapon/bite = "bite",
		/obj/item/natural_weapon/daemon/plaguesword = "cut",
		/obj/item/natural_weapon/daemon/champion = "cut",
		/obj/item/natural_weapon/daemon/hulk = "blunt",
		/obj/item/natural_weapon/daemon/beast = "claw",
		/obj/item/natural_weapon/daemon/infestor = "bite",
		/obj/item/natural_weapon/daemon/zygote/worm = "bite",
		/obj/item/natural_weapon/beak = "thrust",
		/obj/item/natural_weapon/punch = "blunt"
	)
	for(var/path in subtypesof(/obj/item/natural_weapon))
		var/obj/item/natural_weapon/weapon = new path(null)
		var/style = weapon.melee_swipe_style()
		if(!(style in styles) || (expected[path] && expected[path] != style))
			errors += "[path] has invalid swipe [style], expected [expected[path] || "a valid state"]"
		qdel(weapon)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Covered.")
	return TRUE

/datum/unit_test/creature_encounters
	name = "Combat - Creature attacks and encounters"

/datum/unit_test/creature_encounters/start_test()
	var/turf/site = get_safe_turf()
	var/list/errors = list()
	var/mob/living/simple_animal/passive/mouse/rat/R = new(site)
	var/mob/living/simple_animal/passive/mouse/brown/Tom/K = new(site)
	if(R.ai_holder.hostile || !istype(R.ai_holder, /datum/ai_holder/simple_animal/passive/mouse))
		errors += "rat AI [R.ai_holder.type]"
	if(!K.ai_holder.hostile || K.ai_holder.can_breakthrough || K.ai_holder.violent_breakthrough || K.ai_holder.destructive)
		errors += "Kitten AI [K.ai_holder.type]"
	var/mob/living/simple_animal/hostile/human/heretic/berserker/B = new(site)
	var/obj/item/W = B.get_natural_weapon()
	var/force = W.melee_force() * B.melee_force_multiplier(W) * B.get_melee_size_damage_multiplier()
	if(force < 40 || force > 45 || B.dodgey != 10 || B.blocky != 20)
		errors += "Berserker force [force], dodge [B.dodgey], block [B.blocky]"
	var/mob/living/simple_animal/hostile/hivebot/rapid/bot = new(site)
	if(!bot.projectiletype)
		errors += "rapid hivebot lacks projectile"
	else
		var/obj/item/projectile/P = new bot.projectiletype(site)
		bot.configure_projectile(P)
		if(P.hitchance_mod != initial(P.hitchance_mod) - 3 || P.dispersion != initial(P.dispersion) + 1)
			errors += "rapid accuracy [P.hitchance_mod], dispersion [P.dispersion]"
		qdel(P)
	var/mob/living/carbon/human/H = new(get_step(site, EAST), SPECIES_HUMAN)
	var/mob/living/simple_animal/hostile/mimic/sleeping/M = new(site)
	M.creator = weakref(H)
	if(M.awake || M.ai_holder.list_targets() || M.ai_holder.can_pursue(H))
		errors += "sleeping mimic active"
	M.trigger()
	if(!M.awake || M.ai_holder.can_pursue(H))
		errors += "awake mimic pursued creator"
	M.creator = null
	if(!M.ai_holder.can_pursue(H))
		errors += "awake mimic ignored stranger"
	var/mob/living/simple_animal/hostile/giant_spider/nurse/N = new(site)
	N.poison_chance = 100
	N.egg_inject_chance = 100
	H.equip_to_slot_or_del(new /obj/item/clothing/head/helmet(H), slot_head)
	H.head.item_flags |= ITEM_FLAG_THICKMATERIAL
	var/obj/item/organ/external/arm = H.get_organ(BP_L_ARM)
	var/obj/item/organ/external/skull = H.get_organ(BP_HEAD)
	arm.status |= ORGAN_ROBOTIC
	N.apply_melee_effects(H, BP_HEAD)
	N.apply_melee_effects(H, BP_L_ARM)
	if(H.reagents.has_reagent(N.poison_type) || length(arm.implants) || length(skull.implants))
		errors += "protected bite injected venom or eggs"
	arm.status &= ~ORGAN_ROBOTIC
	N.apply_melee_effects(H, BP_L_ARM)
	if(!H.reagents.has_reagent(N.poison_type) || !length(arm.implants))
		errors += "exposed arm missed venom or eggs"
	for(var/mob/living/subject in list(R, K, B, bot, M, N, H))
		qdel(subject)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Covered.")
	return TRUE

/datum/unit_test/wild_daemon_ai
	name = "Combat - Wild daemon pursuit and host selection"

/datum/unit_test/wild_daemon_ai/start_test()
	var/turf/site = get_safe_turf()
	var/list/errors = list()
	var/mob/living/simple_animal/hostile/daemon/headcrab/infestor/I = new(site)
	var/mob/living/carbon/human/nearby = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/host = new(get_step(site, EAST), SPECIES_HUMAN)
	var/list/candidates = list(nearby, host)
	var/datum/ai_holder/A = I.ai_holder
	nearby.equip_to_slot_or_del(new /obj/item/clothing/head/helmet(nearby), slot_head)
	if(I.viable_host(nearby) || !I.viable_host(host))
		errors += "helmet [nearby.head], exposed host [I.viable_host(host)]"
	if(A.pick_target(candidates) != host)
		errors += "ignored available host"
	host.do_unique_target_user = I
	if(A.pick_target(candidates) != nearby)
		errors += "no nearest fallback"
	host.do_unique_target_user = null
	A.on_attacked(nearby)
	if(A.pick_target(candidates) != nearby)
		errors += "ignored attacker"
	if(A.wander || A.violent_breakthrough || A.aggression_range != I.special_attack_max_range)
		errors += "ambush range [A.aggression_range], wander [A.wander], breach [A.violent_breakthrough]"
	for(var/mob/living/simple_animal/hostile/daemon/D as anything in list(/mob/living/simple_animal/hostile/daemon/summoned, /mob/living/simple_animal/hostile/daemon/hulk/summoned, /mob/living/simple_animal/hostile/daemon/zygote/worm/summoned))
		if(initial(D.ai_holder) != /datum/ai_holder/simple_animal/melee/daemon)
			errors += "[D] uses [initial(D.ai_holder)]"
	qdel(I)
	qdel(nearby)
	qdel(host)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Passed.")
	return TRUE

/datum/unit_test/creature_awareness
	name = "Combat - Creature warnings and retaliation"

/datum/unit_test/creature_awareness/start_test()
	var/turf/site = get_safe_turf()
	var/mob/living/simple_animal/hostile/bear/B = new(site)
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/datum/ai_holder/A = B.ai_holder
	var/list/errors = list()
	A.give_target(H)
	if(A.stance != STANCE_ALERT || isnull(A.last_threaten_time) || !(locate(/obj/temp_visual/combat_alert) in B.vis_contents))
		errors += "missing warning in [A.stance]"
	H.alpha = 0
	A.threaten_target()
	if(A.target || A.stance != STANCE_IDLE)
		errors += "retained hidden target in [A.stance]"
	H.alpha = 255
	A.last_threaten_time = null
	A.give_target(H)
	A.react_to_attack(H)
	if(A.stance != STANCE_FIGHT || !A.check_attacker(H))
		errors += "retaliation in [A.stance]"
	A.remove_target()
	A.last_threaten_time = null
	A.give_target(H)
	if(A.stance != STANCE_FIGHT)
		errors += "warned a known attacker"
	A.remove_target()
	A.attackers[H.name] = world.time - 1
	A.give_target(H)
	if(A.stance != STANCE_ALERT || A.check_attacker(H))
		errors += "retained expired attacker"
	A.last_threaten_time = world.time - A.threaten_delay
	A.threaten_target()
	if(A.stance != STANCE_FIGHT)
		errors += "did not escalate after [A.threaten_delay]"
	A.find_target(list(H), TRUE)
	if(A.target != H)
		errors += "lost current target without a replacement"
	qdel(B)
	qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Passed.")
	return TRUE

/datum/unit_test/hotkey_layout
	name = "CLIENT - Hotkeys and discipline selection"

/datum/unit_test/hotkey_layout/start_test()
	var/list/errors = list()
	var/list/actions = hotkey_actions()
	var/list/legacy = validated_hotkeys(list("drop" = "V", "equip" = "B"))
	if(actions["timed_defence"][2] != "V" || legacy["drop"] != "V" || legacy["equip"] != "B" || !legacy["timed_defence"] || !length(validated_hotkeys(legacy)))
		errors += "timed defence conflicts with saved keys"
	if(length(validated_hotkeys(list("drop" = "V", "timed_defence" = "V"))))
		errors += "accepted duplicate defence key"
	var/list/custom = list("biomancy" = "CTRL+1", "help_alt" = "SHIFT+1")
	var/datum/preferences/settings = new
	settings.player_setup = new(settings)
	settings.hotkey_overrides = custom
	var/datum/pref_record_writer/json_list/W = new(1)
	settings.player_setup.save_preferences(W)
	settings.hotkey_overrides = list()
	var/datum/pref_record_reader/json_list/R = new(json_decode(json_encode(W.data)))
	settings.player_setup.load_preferences(R)
	var/list/restored = settings.hotkey_overrides
	qdel(settings.player_setup)
	qdel(settings)
	if(restored["biomancy"] != "CTRL+1" || restored["help_alt"] != "SHIFT+1")
		errors += "custom keys failed to reload"
	for(var/invalid in list("W", "CTRL+A", "CTRL+Q", "SHIFT+2", "CTRL+1", "B;command=.me", 42))
		if(length(validated_hotkeys(list("biomancy" = invalid))))
			errors += "accepted [invalid]"
	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	H.psi = new(H)
	H.psi.active_disciplines = GLOB.imperial_disciplines + list(PSI_TZEENTCH, PSI_NURGLE)
	var/obj/screen/psi/hub/bar = new(H)
	H.psi.ui = bar
	var/i = 0
	for(var/school in H.psi.active_disciplines)
		i++
		var/list/action = actions[lowertext(school)]
		if(action[2] != "SHIFT+[i]" || action[3] != ".psi-school [school]")
			errors += "wrong binding for [school]"
		bar.choosing = TRUE
		if(!bar.select_discipline(school) || bar.discipline != school || bar.choosing || !bar.expanded)
			errors += "failed to select [school]"
	H.psi.active_disciplines = list(PSI_BIOMANCY, PSI_PYROMANCY)
	bar.select_discipline(PSI_BIOMANCY)
	H.GetClickHandler()
	H.click_handlers.Insert(1, new /datum/click_handler/psi_target(H))
	if(bar.select_discipline(PSI_NURGLE) || !istype(H.GetClickHandler(), /datum/click_handler/psi_target))
		errors += "unavailable school interrupted targeting"
	H.iron_shell = TRUE
	if(bar.select_discipline(PSI_PYROMANCY))
		errors += "changed school inside Iron Shell"
	H.iron_shell = FALSE
	H.warp_time_until = world.time + 10
	if(bar.select_discipline(PSI_PYROMANCY))
		errors += "changed school during Warp Time"
	H.warp_time_until = null
	if(!bar.select_discipline(PSI_PYROMANCY) || istype(H.GetClickHandler(), /datum/click_handler/psi_target))
		errors += "targeting survived a switch"
	qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Bindings matched.")
	return TRUE

/datum/unit_test/mechadendrite_hand
	name = "EQUIPMENT - Mechadendrite grip"

/datum/unit_test/mechadendrite_hand/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/obj/item/organ/internal/augment/mechadendrites/M = new(H)
	M.replaced(H, H.get_organ(BP_CHEST), TRUE)
	if(H.can_use_mech_hand())
		errors += "Grip accepted flesh arms"
	var/obj/item/organ/external/arm = H.get_organ(BP_L_ARM)
	arm.robotize(keep_organs = TRUE)
	H.put_in_l_hand(new /obj/item/crowbar(site))
	H.put_in_r_hand(new /obj/item/crowbar(site))
	var/obj/item/I = new /obj/item/gun/projectile/automatic/autogun(site)
	H.handle_actions()
	M.attack_self(H)
	if(!H.mech_selected || !M.action)
		errors += "Grip unavailable"
	I.w_class = ITEM_SIZE_HUGE
	if(H.put_in_active_hand(I))
		errors += "Accepted huge item"
	I.w_class = ITEM_SIZE_LARGE
	I.haul_weight = 100
	I.slowdown_general = 10
	var/before = H.movement_delay()
	if(!H.put_in_active_hand(I) || H.get_active_hand() != I || length(H.GetAllHeld()) != 3 || !H.IsHolding(I))
		errors += "Failed third pickup"
	if(H.movement_delay() != before)
		errors += "Movement delay [before] to [H.movement_delay()]"
	if(H.unEquip(I) || H.drop_item() || H.drop_from_inventory(I) || H.remove_from_mob(I) || I.loc != H || I.canremove)
		errors += "Conscious release"
	var/obj/item/storage/backpack/bag = new(site)
	bag.handle_item_insertion(I, TRUE)
	I.forceMove(bag)
	if(I.loc != H || I.screen_loc != ui_mech_hand)
		errors += "Storage transfer or missing hand display"
	qdel(bag)
	H.swap_hand()
	if(H.get_active_hand() == I || H.mech_hand != I)
		errors += "Grip lost on swap"
	H.install_dice()
	H.handle_actions()
	if(M.action?.owner != H)
		errors += "Dice hid grip control"
	M.standby = TRUE
	M.update_assistance()
	H.toggle_mech_hand()
	if(H.mech_selected || H.mech_hand != I || H.unEquip(I))
		errors += "Standby unlocked grip or allowed activation"
	M.standby = FALSE
	M.update_assistance()
	H.set_stat(UNCONSCIOUS)
	if(H.mech_hand || !I.canremove || I.loc != site || I.screen_loc)
		errors += "Unconscious release"
	H.set_stat(CONSCIOUS)
	H.toggle_mech_hand()
	if(!H.put_in_active_hand(I))
		errors += "Failed second pickup"
	H.set_stat(DEAD)
	if(H.mech_hand || H.mech_selected || !I.canremove || I.loc != site)
		errors += "Death release"
	qdel(I)
	qdel(H)
	if(length(errors))
		fail(jointext(errors, ", "))
	else
		pass("Grip checked.")
	return TRUE
