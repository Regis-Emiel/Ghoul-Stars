
/*
 *
 *  Mob Unit Tests.
 *
 *  Human suffocation in Space.
 *  Mob damage Template
 *  Species sprite options
 *
 */

#define SUCCESS 1
#define FAILURE 0

//
// Tests Life() and mob breathing in space.
//

/datum/unit_test/human_breath
	name = "MOB: Breathing Species Suffocate in Space"
	var/list/test_subjects = list()
	async = 1

/datum/unit_test/human_breath/start_test()
	var/turf/T = get_space_turf()

	if(!istype(T, /turf/space))	//If the above isn't a space turf then we force it to find one will most likely pick 1,1,1
		T = locate(/turf/space)
	for(var/species_name in all_species)
		var/datum/species/S = all_species[species_name]
		var/mob/living/carbon/human/H = new(T, S.name)
		if(H.need_breathe())
			var/species_organ = H.species.breathing_organ
			var/obj/item/organ/internal/lungs/L
			H.apply_effect(20, EFFECT_STUN, 0)
			L = H.internal_organs_by_name[species_organ]
			L.last_successful_breath = -INFINITY
			test_subjects[S.name] = list(H, damage_check(H, DAMAGE_OXY))
	return 1

/datum/unit_test/human_breath/check_result()
	for(var/i in test_subjects)
		var/mob/living/carbon/human/H = test_subjects[i][1]
		if(H.life_tick < 10) 	// Finish Condition
			return 0	// Return 0 to try again later.

	var/failcount = 0
	for(var/i in test_subjects)
		var/mob/living/carbon/human/H = test_subjects[i][1]
		var/ending_oxyloss = damage_check(H, DAMAGE_OXY)
		var/starting_oxyloss = test_subjects[i][2]
		if(starting_oxyloss >= ending_oxyloss)
			failcount++
			log_debug("[H.species.name] is not taking oxygen damage, started with [starting_oxyloss] and ended with [ending_oxyloss] at place [log_info_line(H.loc)].")

	if(failcount)
		fail("[failcount] breathing species mobs didn't suffocate in space.")
	else
		pass("All breathing species mobs suffocated in space.")

	return 1	// return 1 to show we're done and don't want to recheck the result.

// ============================================================================

var/global/default_mobloc = null

/proc/create_test_mob_with_mind(turf/mobloc = null, mobtype = /mob/living/carbon/human)
	RETURN_TYPE(/list)
	var/list/test_result = list("result" = FAILURE, "msg"    = "", "mobref" = null)

	if(isnull(mobloc))
		if(!default_mobloc)
			for(var/turf/simulated/floor/tiled/T in world)
				var/pressure = T.zone?.air.return_pressure()
				if (isnull(pressure))
					continue

				if(90 < pressure && pressure < 120) // Find a turf between 90 and 120
					default_mobloc = T
					break
		mobloc = default_mobloc
	if(!mobloc)
		test_result["msg"] = "Unable to find a location to create test mob"
		return test_result

	var/mob/living/carbon/human/H = new mobtype(mobloc)

	H.mind_initialize("TestKey[rand(0,10000)]")

	test_result["result"] = SUCCESS
	test_result["msg"] = "Mob created"
	test_result["mobref"] = "\ref[H]"

	return test_result

//Generic Check
// TODO: Need to make sure I didn't just recreate the wheel here.

/proc/damage_check(mob/living/M, damage_type)
	var/loss = null

	switch(damage_type)
		if (DAMAGE_BRUTE)
			loss = M.getBruteLoss()
		if (DAMAGE_BURN)
			loss = M.getFireLoss()
		if (DAMAGE_TOXIN)
			loss = M.getToxLoss()
		if (DAMAGE_OXY)
			loss = M.getOxyLoss()
			if(istype(M,/mob/living/carbon/human))
				var/mob/living/carbon/human/H = M
				var/obj/item/organ/internal/lungs/L = H.internal_organs_by_name["lungs"]
				if(L)
					loss = L.oxygen_deprivation
		if (DAMAGE_GENETIC)
			loss = M.getCloneLoss()
		if (DAMAGE_PAIN)
			loss = M.getHalLoss()

	if(!loss && istype(M, /mob/living/carbon/human))
		var/mob/living/carbon/human/H = M            // Synthetics have robot limbs which don't report damage to getXXXLoss()
		if(H.isSynthetic())                          // So we have to hard code this check or create a different one for them.
			return H.species.total_health - H.health
	return loss

// ==============================================================================================================

//
//DAMAGE EXPECTATIONS
// used with expectected_vunerability

#define STANDARD 0            // Will take standard damage (damage_ratio of 1)
#define ARMORED 1             // Will take less damage than applied
#define EXTRA_VULNERABLE 2    // Will take more dmage than applied
#define IMMUNE 3              // Will take no damage

//==============================================================================================================


/datum/unit_test/damage_variance
	name = "MOB: Damage variance and shared hit rolls"

/datum/unit_test/damage_variance/start_test()
	if(vary_damage(0) != 0 || vary_damage(-10) != -10)
		fail("Blocked hits and healing should not vary.")
		return TRUE
	var/low = 1
	var/high = 1
	var/total = 0
	var/central = 0
	for(var/i in 1 to 10000)
		var/scale = roll_damage_scale()
		low = min(low, scale)
		high = max(high, scale)
		total += scale
		if(scale >= 0.9 && scale <= 1.1)
			central++
	if(low < 0.7 || low > 0.75 || high < 1.25 || high > 1.3 || abs(total - 10000) > 100 || central < 5100 || central > 6100)
		fail("Damage scale [low] to [high], mean [total / 10000], [central] within 10%.")
		return TRUE

	var/mob/living/carbon/human/H = new(null, SPECIES_HUMAN)
	H.skillset.skill_list[SKILL_VIGOR] = SKILL_UNSKILLED
	H.apply_damage(10, DAMAGE_BURN, BP_HEAD, damage_scale = 1.3)
	H.apply_damage(10, DAMAGE_BURN, BP_CHEST, damage_scale = 0.7)
	var/obj/item/organ/external/head = H.get_organ(BP_HEAD)
	var/obj/item/organ/external/chest = H.get_organ(BP_CHEST)
	var/head_burn = round(13 * head.get_burn_mod(0) * H.physiology_multiplier("burn"), 0.1)
	var/chest_burn = round(7 * chest.get_burn_mod(0) * H.physiology_multiplier("burn"), 0.1)
	var/single = abs(head.burn_dam - head_burn) < 0.01 && abs(chest.burn_dam - chest_burn) < 0.01
	H.take_overall_damage(0, 3 * length(H.organs))
	var/share = head.burn_dam - head_burn
	var/expected = 3 * head.get_burn_mod(0) * H.physiology_multiplier("burn")
	var/shared = abs(share - expected) <= 0.3 * expected + 0.051
	for(var/obj/item/organ/external/E in H.organs)
		var/prior = E == head ? head_burn : (E == chest ? chest_burn : 0)
		if(abs(E.burn_dam - prior - share) > 0.01)
			shared = FALSE
	qdel(H)

	H = new(null, SPECIES_HUMAN)
	H.skillset.skill_list[SKILL_VIGOR] = SKILL_UNSKILLED
	var/weight = 0
	for(var/zone in organ_rel_size)
		weight += organ_rel_size[zone]
	H.apply_damage(22, DAMAGE_BURN, null, DAMAGE_FLAG_DISPERSED, damage_scale = 1.3)
	var/dispersed = TRUE
	for(var/zone in organ_rel_size)
		var/obj/item/organ/external/E = H.get_organ(zone)
		var/portion = 22 * organ_rel_size[zone] / weight
		if(abs(E.burn_dam - portion * 1.3 * E.get_burn_mod(0) * H.physiology_multiplier("burn")) > 0.051)
			dispersed = FALSE
	qdel(H)
	if(single && shared && dispersed)
		pass("Damage rolls stay centred and apply once per hit.")
	else
		fail("Fixed damage scales [single], shared overall damage [shared], dispersed damage [dispersed].")
	return TRUE


/datum/unit_test/mob_damage
	name = "MOB: Template for mob damage"
	template = /datum/unit_test/mob_damage
	var/mob/living/carbon/human/testmob = null
	var/damagetype = DAMAGE_BRUTE
	var/mob_type = /mob/living/carbon/human
	var/expected_vulnerability = STANDARD
	var/check_health = 0
	var/damage_location = BP_CHEST

/datum/unit_test/mob_damage/start_test()
	var/list/test = create_test_mob_with_mind(null, mob_type)
	var/damage_amount = 4	// Do not raise, if damage >= 5 there is a % chance to reduce damage by half in /obj/item/organ/external/take_damage()
							// Which makes checks impossible.

	if(isnull(test))
		fail("Check Runtimed in Mob creation")

	if(test["result"] == FAILURE)
		fail(test["msg"])
		return 0

	var/mob/living/carbon/human/H = locate(test["mobref"])

	if(isnull(H))
		fail("Test unable to set test mob from reference")
		return 0

	if(H.stat)

		fail("Test needs to be re-written, mob has a stat = [H.stat]")
		return 0

	if(H.sleeping)
		fail("Test needs to be re-written, mob is sleeping for some unknown reason")
		return 0

	// Damage the mob

	var/initial_health = H.health

	if (damagetype == DAMAGE_OXY && H.need_breathe())
		var/species_organ = H.species.breathing_organ
		var/obj/item/organ/internal/lungs/L
		if(species_organ)
			L = H.internal_organs_by_name[species_organ]
		if(L)
			L.last_successful_breath = -INFINITY

	H.apply_damage(damage_amount, damagetype, damage_location, damage_scale = 1)

	var/ending_damage = damage_check(H, damagetype)

	var/ending_health = H.health

	// Now test this stuff.

	var/failure = 0

	var/damage_ratio = STANDARD

	if (ending_damage == 0)
		damage_ratio = IMMUNE

	else if (ending_damage < damage_amount)
		damage_ratio = ARMORED

	else if (ending_damage > damage_amount)
		damage_ratio = EXTRA_VULNERABLE

	if(damage_ratio != expected_vulnerability)
		failure = 1

	// Now generate the message for this test.

	var/expected_msg = null

	switch(expected_vulnerability)
		if(STANDARD)
			expected_msg = "to take standard damage"
		if(ARMORED)
			expected_msg = "To take less damage"
		if(EXTRA_VULNERABLE)
			expected_msg = "To take extra damage"
		if(IMMUNE)
			expected_msg = "To take no damage"


	var/msg = "Damage taken: [ending_damage] out of [damage_amount] || expected: [expected_msg] \[Overall Health:[ending_health] (Initial: [initial_health]\]"

	if(failure)
		fail(msg)
	else
		pass(msg)

	return 1

// =================================================================
// Human damage check.
// =================================================================

/datum/unit_test/mob_damage/brute
	name = "MOB: Human Brute damage check"
	damagetype = DAMAGE_BRUTE

/datum/unit_test/mob_damage/burn
	name = "MOB: Human Burn damage check"
	damagetype = DAMAGE_BURN

/datum/unit_test/mob_damage/tox
	name = "MOB: Human Toxin damage check"
	damagetype = DAMAGE_TOXIN

/datum/unit_test/mob_damage/oxy
	name = "MOB: Human Oxygen damage check"
	damagetype = DAMAGE_OXY

/datum/unit_test/mob_damage/genetic
	name = "MOB: Human Genetic damage check"
	damagetype = DAMAGE_GENETIC

/datum/unit_test/mob_damage/pain
	name = "MOB: Human Pain damage check"
	damagetype = DAMAGE_PAIN

// =================================================================
// Kroot
// =================================================================

/datum/unit_test/mob_damage/unathi
	name = "MOB: Kroot damage check template"
	template = /datum/unit_test/mob_damage/unathi
	mob_type = /mob/living/carbon/human/unathi

/datum/unit_test/mob_damage/unathi/brute
	name = "MOB: Kroot Brute Damage Check"
	damagetype = DAMAGE_BRUTE
	expected_vulnerability = ARMORED

/datum/unit_test/mob_damage/unathi/fire
	name = "MOB: Kroot Fire Damage Check"
	damagetype = DAMAGE_BURN

/datum/unit_test/mob_damage/unathi/tox
	name = "MOB: Kroot Toxins Damage Check"
	damagetype = DAMAGE_TOXIN

/datum/unit_test/mob_damage/unathi/oxy
	name = "MOB: Kroot Oxygen Damage Check"
	damagetype = DAMAGE_OXY

/datum/unit_test/mob_damage/unathi/genetic
	name = "MOB: Kroot Genetic Damage Check"
	damagetype = DAMAGE_GENETIC

/datum/unit_test/mob_damage/unathi/pain
	name = "MOB: Kroot Pain Damage Check"
	damagetype = DAMAGE_PAIN

// =================================================================
// Skrell
// =================================================================

/datum/unit_test/mob_damage/skrell
	name = "MOB: Skrell damage check template"
	template = /datum/unit_test/mob_damage/skrell
	mob_type = /mob/living/carbon/human/skrell

/datum/unit_test/mob_damage/skrell/brute
	name = "MOB: Skrell Brute Damage Check"
	damagetype = DAMAGE_BRUTE

/datum/unit_test/mob_damage/skrell/fire
	name = "MOB: Skrell Fire Damage Check"
	damagetype = DAMAGE_BURN
	expected_vulnerability = ARMORED

/datum/unit_test/mob_damage/skrell/tox
	name = "MOB: Skrell Toxins Damage Check"
	damagetype = DAMAGE_TOXIN
	expected_vulnerability = ARMORED

/datum/unit_test/mob_damage/skrell/oxy
	name = "MOB: Skrell Oxygen Damage Check"
	damagetype = DAMAGE_OXY
	expected_vulnerability = EXTRA_VULNERABLE

/datum/unit_test/mob_damage/skrell/genetic
	name = "MOB: Skrell Genetic Damage Check"
	damagetype = DAMAGE_GENETIC

/datum/unit_test/mob_damage/skrell/pain
	name = "MOB: Skrell Pain Damage Check"
	damagetype = DAMAGE_PAIN

// =================================================================
// Vox
// =================================================================

/datum/unit_test/mob_damage/vox
	name = "MOB: Xenos damage check template"
	template = /datum/unit_test/mob_damage/vox
	mob_type = /mob/living/carbon/human/vox

/datum/unit_test/mob_damage/vox/brute
	name = "MOB: Xenos Brute Damage Check"
	damagetype = DAMAGE_BRUTE

/datum/unit_test/mob_damage/vox/fire
	name = "MOB: Xenos Fire Damage Check"
	damagetype = DAMAGE_BURN

/datum/unit_test/mob_damage/vox/tox
	name = "MOB: Xenos Toxins Damage Check"
	damagetype = DAMAGE_TOXIN

/datum/unit_test/mob_damage/vox/oxy
	name = "MOB: Xenos Oxygen Damage Check"
	damagetype = DAMAGE_OXY

/datum/unit_test/mob_damage/vox/genetic
	name = "MOB: Xenos Genetic Damage Check"
	damagetype = DAMAGE_GENETIC
	expected_vulnerability = IMMUNE


/datum/unit_test/mob_damage/vox/pain
	name = "MOB: Xenos Pain Damage Check"
	damagetype = DAMAGE_PAIN

// =================================================================
// Diona
// =================================================================

/datum/unit_test/mob_damage/diona
	name = "MOB: Diona damage check template"
	template = /datum/unit_test/mob_damage/diona
	mob_type = /mob/living/carbon/human/diona

/datum/unit_test/mob_damage/diona/brute
	name = "MOB: Diona Brute Damage Check"
	damagetype = DAMAGE_BRUTE

/datum/unit_test/mob_damage/diona/fire
	name = "MOB: Diona Fire Damage Check"
	damagetype = DAMAGE_BURN

/datum/unit_test/mob_damage/diona/tox
	name = "MOB: Diona Toxins Damage Check"
	damagetype = DAMAGE_TOXIN

/datum/unit_test/mob_damage/diona/oxy
	name = "MOB: Diona Oxygen Damage Check"
	damagetype = DAMAGE_OXY
	expected_vulnerability = IMMUNE

/datum/unit_test/mob_damage/diona/genetic
	name = "MOB: Diona Genetic Damage Check"
	damagetype = DAMAGE_GENETIC
	expected_vulnerability = IMMUNE

/datum/unit_test/mob_damage/diona/pain
	name = "MOB: Diona Pain Damage Check"
	damagetype = DAMAGE_PAIN
	expected_vulnerability = IMMUNE

// =================================================================
// SPECIAL WHITTLE SNOWFLAKES aka IPC
// =================================================================

/datum/unit_test/mob_damage/machine
	name = "MOB: IPC damage check template"
	template = /datum/unit_test/mob_damage/machine
	mob_type = /mob/living/carbon/human/machine

/datum/unit_test/mob_damage/machine/brute
	name = "MOB: IPC Brute Damage Check"
	damagetype = DAMAGE_BRUTE

/datum/unit_test/mob_damage/machine/fire
	name = "MOB: IPC Fire Damage Check"
	damagetype = DAMAGE_BURN

/datum/unit_test/mob_damage/machine/tox
	name = "MOB: IPC Toxins Damage Check"
	damagetype = DAMAGE_TOXIN
	expected_vulnerability = IMMUNE

/datum/unit_test/mob_damage/machine/oxy
	name = "MOB: IPC Oxygen Damage Check"
	damagetype = DAMAGE_OXY
	expected_vulnerability = IMMUNE

/datum/unit_test/mob_damage/machine/genetic
	name = "MOB: IPC Genetic Damage Check"
	damagetype = DAMAGE_GENETIC
	expected_vulnerability = IMMUNE

/datum/unit_test/mob_damage/machine/pain
	name = "MOB: IPC Pain Damage Check"
	damagetype = DAMAGE_PAIN
	expected_vulnerability = IMMUNE


// ==============================================================================


/datum/unit_test/robot_module_icons
	name = "MOB: Robot module icon check"
	var/icon_file = 'icons/mob/screen1_robot.dmi'

/datum/unit_test/robot_module_icons/start_test()
	var/failed = 0
	if(!isicon(icon_file))
		fail("[icon_file] is not a valid icon file.")
		return 1

	var/list/valid_states = icon_states(icon_file)

	if(!length(valid_states))
		return 1

	for(var/i = 1 to length(SSrobots.all_module_names))
		var/modname = lowertext(SSrobots.all_module_names[i])
		var/bad_msg = "[ascii_red]--------------- [modname]"
		if(!(modname in valid_states))
			log_unit_test("[bad_msg] does not contain a valid icon state in [icon_file][ascii_reset]")
			failed=1

	if(failed)
		fail("Some icon states did not exist")
	else
		pass("All modules had valid icon states")

	return 1

#undef IMMUNE
#undef SUCCESS
#undef FAILURE

/datum/unit_test/species_base_skin
	name = "MOB: Species base skin presence"
//	async = 1
	var/failcount = 0

/datum/unit_test/species_base_skin/start_test()
	for(var/species_name in all_species)
		var/datum/species/S = all_species[species_name]
		if(S.base_skin_colours)
			if(!(S.appearance_flags & SPECIES_APPEARANCE_HAS_BASE_SKIN_COLOURS))
				log_unit_test("[S.name] has a skin colour list but no SPECIES_APPEARANCE_HAS_BASE_SKIN_COLOURS flag.")
				failcount++
				continue
			if(!(length(S.base_skin_colours) >= 2))
				log_unit_test("[S.name] needs at least two items in the base_skin_colour list.")
				failcount++
				continue
			var/to_fail = FALSE
			for(var/tag in S.has_limbs)
				var/list/paths = S.has_limbs[tag]
				var/obj/item/organ/external/E = paths["path"]
				var/list/gender_test = list("")
				if(initial(E.limb_flags) & ORGAN_FLAG_GENDERED_ICON)
					gender_test = list("_m", "_f")
				var/icon_name = initial(E.icon_name)

				for(var/base in S.base_skin_colours)
					for(var/gen in gender_test)
						if(!("[icon_name][gen][S.base_skin_colours[base]]" in icon_states(S.icobase)))
							to_fail = TRUE
							log_debug("[S.name] has missing icon: [icon_name][gen][S.base_skin_colours[base]] for base [base] and limb tag [tag].")
			if(to_fail)
				log_unit_test("[S.name] is missing one or more base icons.")
				failcount++
				continue

		else if(S.appearance_flags & SPECIES_APPEARANCE_HAS_BASE_SKIN_COLOURS)
			log_unit_test("[S.name] has a SPECIES_APPEARANCE_HAS_BASE_SKIN_COLOURS flag but no skin colour list.")
			failcount++
			continue

	if(failcount)
		fail("[failcount] species had bad base skin colour.")
	else
		pass("All species had correct skin colour setups.")

	return 1	// return 1 to show we're done and don't want to recheck the result.


/datum/unit_test/mob_nullspace
	name = "MOB: Mob in nullspace shall not cause runtimes"
	var/list/test_subjects = list()
	async = 1

/datum/unit_test/mob_nullspace/start_test()
	// Simply create one of each species type in nullspace
	for(var/species_name in all_species)
		var/test_subject = new/mob/living/carbon/human(null, species_name)
		test_subjects += test_subject
	return TRUE

/datum/unit_test/mob_nullspace/check_result()
	for(var/ts in test_subjects)
		var/mob/living/carbon/human/H = ts
		if(H.life_tick < 10)
			return FALSE

	QDEL_NULL_LIST(test_subjects)

	// No failure state, we just rely on the general runtime check to fail the entire build for us
	pass("Mob nullspace test concluded.")
	return TRUE
/datum/unit_test/mob_organ_size
	name = "MOB: Internal organs fit inside external organs."

/datum/unit_test/mob_organ_size/start_test()
	var/failed = FALSE
	for(var/species_name in all_species)
		var/mob/living/carbon/human/H = new(null, species_name)
		for(var/obj/item/organ/external/E in H.organs)
			for(var/obj/item/organ/internal/I in E.internal_organs)
				if(I.w_class > E.cavity_max_w_class)
					failed = TRUE
					log_bad("Internal organ [I] inside external organ [E] on species [species_name] was too large to fit.")
	if(failed)
		fail("A mob had an internal organ too large for its external organ.")
	else
		pass("All mob organs fit.")
	return TRUE

// ============================================================================

//
// Tests butchery products.
//

/datum/unit_test/mob_butchery
	name = "MOB: All Living Mobs Shall Have Valid Products When Butchery Values Are Set"
	async = 1
	var/list/failed =      list()
	var/list/check_meat =  list()
	var/list/check_skin =  list()
	var/list/check_bones = list()

/datum/unit_test/mob_butchery/start_test()

	for(var/mobtype in subtypesof(/mob/living))

		// Humans use species for their products and are
		// difficult to properly unit test because of this.
		if(ispath(mobtype, /mob/living/carbon/human))
			continue

		var/mob/living/animal = mobtype

		var/mtype = ispath(initial(animal.meat_type))
		var/mcount = initial(animal.meat_amount) > 0
		if(mtype && mcount)
			check_meat += mobtype
		else if(mtype && !mcount)
			failed[mobtype] = "valid meat_type but meat_amount ([mcount]) is below or equal to zero"
		else if(!mtype && mcount)
			failed[mobtype] = "invalid meat_type ([mtype]) but meat_amount above zero"

		var/smat =   initial(animal.skin_material)
		var/stype =  (smat && istype(SSmaterials.get_material_by_name(smat), /material))
		var/scount = initial(animal.skin_amount) > 0
		if(stype && scount)
			check_skin += mobtype
		else if(stype && !scount)
			failed[mobtype] = "valid skin_material but skin_amount is below or equal to zero"
		else if(!stype && scount)
			failed[mobtype] = "invalid skin_material ([smat]) but skin_amount above zero"

		var/bmat =   initial(animal.bone_material)
		var/btype =  (bmat && istype(SSmaterials.get_material_by_name(bmat), /material))
		var/bcount = initial(animal.bone_amount) > 0
		if(btype && bcount)
			check_bones += mobtype
		else if(btype && !bcount)
			failed += "[mobtype] - valid bone_material but bone_amount is below or equal to zero"
		else if(!btype && bcount)
			failed += "[mobtype] - invalid bone_material ([bmat]) but bone_amount above zero"

	var/list/spawned_mobs = list()
	for(var/mobtype in check_skin)
		var/mob/living/M = spawned_mobs[mobtype] || new mobtype
		spawned_mobs[mobtype] = M
		if(!length(M.harvest_skin()))
			failed += "[mobtype] - invalid skin products"
	for(var/mobtype in check_bones)
		var/mob/living/M = spawned_mobs[mobtype] || new mobtype
		spawned_mobs[mobtype] = M
		if(!length(M.harvest_bones()))
			failed += "[mobtype] - invalid bone products"
	for(var/mobtype in check_meat)
		var/mob/living/M = spawned_mobs[mobtype] || new mobtype
		spawned_mobs[mobtype] = M
		if(!length(M.harvest_meat()))
			failed += "[mobtype] - invalid meat products"
	for(var/thing in spawned_mobs)
		var/mob/living/M = spawned_mobs[thing]
		if(!QDELETED(M))
			qdel(M)
	spawned_mobs.Cut()

	return TRUE

/datum/unit_test/mob_butchery/check_result()
	if(length(failed))
		fail("Some living mobs with butchery values have invalid values or do not produce valid products:\n[jointext(failed, "\n")]")
	else
		pass("All living mobs with butchery values produce valid products.")
	return TRUE

// ============================================================================
