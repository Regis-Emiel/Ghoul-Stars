/datum/unit_test/chimera
	name = "Chimera - anatomy, training, feeding and attacks"

/datum/unit_test/chimera/start_test()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_CHIMERA)
	var/mob/living/carbon/human/V = new(get_step(site, SOUTH), SPECIES_HUMAN)
	H.zone_sel = new /obj/screen/zone_sel(null)
	H.zone_sel.selecting = BP_GROIN
	var/datum/chimera/C = H.chimera
	var/anatomy = length(H.internal_organs_by_name) == 16 && H.get_attribute(SKILL_STRENGTH) == 32 && H.get_attribute(SKILL_COMBAT) == 26 && H.get_attribute(SKILL_VIGOR) == 32
	anatomy = anatomy && H.get_attribute(SKILL_DEXTERITY) == 16 && H.get_attribute(SKILL_WILLPOWER) == 12 && H.get_attribute(SKILL_GUNS) == 6 && H.get_skill_value(SKILL_PILOT) == SKILL_TRAINED
	var/actions = length(C.buttons) == 5
	for(var/datum/action/chimera/A in C.buttons)
		actions = actions && (A in H.actions) && (A.button_icon_state in icon_states(A.button_overlay_icon))
	var/obj/item/organ/internal/heart/heart = H.internal_organs_by_name[BP_HEART]
	heart.damage = 6
	H.set_nutrition(0)
	C.regenerate()
	var/regen = heart.damage == 6
	H.set_nutrition(300)
	C.next_regen = 0
	C.regenerate()
	regen = regen && heart.damage == 4.5
	H.set_physiology_modifiers("chimera_emergence", list("incoming_damage" = 0.75))
	var/defense = H.incoming_damage_multiplier() == 0.75
	C.end_protection()
	defense = defense && H.incoming_damage_multiplier() == 1
	V.skillset.skill_list[SKILL_MEDICAL] = SKILL_MASTER
	V.skillset.skill_list[SKILL_PILOT] = SKILL_MASTER
	V.skillset.skill_list[SKILL_WILLPOWER] = SKILL_MASTER
	V.skillset.skill_list[SKILL_GUNS] = SKILL_MAX
	V.skillset.skill_list[SKILL_DEXTERITY] = SKILL_MAX
	V.skillset.skill_list[SKILL_COMPUTER] = SKILL_MASTER + 0.75
	V.set_attribute_modifier("test", list(SKILL_WILLPOWER = 18, SKILL_PILOT = 8))
	V.buff_skill(list(SKILL_MEDICAL = 1))
	V.buff_skill(list(SKILL_PILOT = 0.75, SKILL_GUNS = 1), buff_type = /datum/skill_buff/antag)
	C.learn_skills(V)
	var/training = H.get_attribute(SKILL_PILOT) == 17 && H.get_attribute(SKILL_WILLPOWER) == 14 && H.get_attribute(SKILL_MEDICAL) == 14
	training = training && H.get_attribute(SKILL_COMPUTER) == 17 && H.get_skill_value(SKILL_GUNS) == SKILL_BASIC && H.get_skill_value(SKILL_DEXTERITY) == SKILL_EXPERIENCED
	C.learn_skills(V)
	V.skillset.skill_list[SKILL_PILOT] = SKILL_BASIC
	V.skillset.skill_list[SKILL_WILLPOWER] = SKILL_LEGEND
	C.learn_skills(V)
	training = training && H.get_attribute(SKILL_PILOT) == 17 && H.get_attribute(SKILL_MEDICAL) == 14 && H.get_attribute(SKILL_WILLPOWER) == 18
	V.set_character_speech("Blurble - Trumpet", -5)
	C.learn_voice(V)
	C.voice = V.real_name
	var/mimic = H.GetVoice() == V.real_name && H.voice_key() == weakref(V) && H.character_speech_clip(20) == V.character_speech_clip(20)
	mimic = mimic && H.character_speech_frequency() == V.character_speech_frequency()
	var/obj/item/card/id/card = new(site)
	var/obj/item/stack/medical/bruise_pack/aid = new(site)
	var/tools = !H.put_in_active_hand(aid) && H.put_in_active_hand(card) && !H.can_eat(aid, FALSE) && !H.can_force_feed(V, aid, FALSE)
	H.drop_from_inventory(card)
	var/food = C.edible(V) && !C.edible(H) && !GLOB.chimera.eligible(H)
	C.select_attack("impale")
	var/datum/unarmed_attack/attack = H.get_unarmed_attack(V)
	attack.apply_effects(H, V, 50, BP_GROIN, 1)
	var/impale = C.attack_mode == "impale" && !H.get_active_hand()
	attack.apply_effects(H, V, 50, BP_CHEST, 0)
	var/obj/item/grab/G = H.get_active_hand()
	impale = impale && C.attack_mode == "slash" && G?.current_grab.state_name == NORM_AGGRESSIVE && G.target_zone == BP_CHEST && H.zone_sel.selecting == BP_GROIN
	qdel(G)
	H.zone_sel.selecting = BP_L_HAND
	var/obj/item/organ/external/hand = V.get_organ(BP_L_HAND)
	hand.removed()
	qdel(hand)
	V.stat = UNCONSCIOUS
	C.tentacle_grab(V)
	G = H.get_active_hand()
	var/grabs = G?.current_grab.state_name == NORM_KILL && G.target_zone == BP_CHEST && H.zone_sel.selecting == BP_L_HAND
	qdel(G)
	V.mob_size = MOB_LARGE
	C.next_grab = 0
	C.tentacle_grab(V)
	G = H.get_active_hand()
	grabs = grabs && G?.current_grab.state_name == NORM_NECK && !C.edible(V)
	qdel(G)
	V.stat = DEAD
	food = food && C.edible(V)
	V.mob_size = MOB_MEDIUM
	food = food && !C.edible(V)
	qdel(card)
	qdel(aid)
	qdel(V)
	qdel(H)
	if(anatomy && actions && regen && defense && training && mimic && tools && food && impale && grabs)
		pass("Chimera checks passed.")
	else
		fail("Anatomy [anatomy], actions [actions], regen [regen], protection [defense], training [training], mimic [mimic], tools [tools], prey [food], impale [impale], holds [grabs].")

/datum/unit_test/chimera_trauma
	name = "Chimera - massive edged trauma"

/datum/unit_test/chimera_trauma/start_test()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/obj/item/organ/internal/stomach/gut = H.internal_organs_by_name[BP_STOMACH]
	var/obj/item/organ/internal/appendix/appendix = H.internal_organs_by_name[BP_APPENDIX]
	var/obj/item/melee/energy/powersword/sword = new(site)
	sword.activate(H)
	var/flags = DAMAGE_FLAG_MELEE | sword.damage_flags()
	H.apply_damage(60, DAMAGE_BRUTE, BP_CHEST, flags, damage_scale = 1)
	H.apply_damage(30, DAMAGE_BRUTE, BP_GROIN, flags, damage_scale = 1)
	H.apply_damage(60, DAMAGE_BRUTE, BP_GROIN, DAMAGE_FLAG_MELEE, damage_scale = 1)
	var/intact = gut.owner == H && !H.corpse_trauma
	H.apply_damage(sword.active_force, sword.damtype, BP_GROIN, flags, sword, sword.armor_penetration, damage_scale = 1)
	qdel(sword)
	var/spilled = !gut.owner && gut.loc == site && !appendix.owner && appendix.loc == site
	H.stat = DEAD
	H.apply_damage(60, DAMAGE_BRUTE, BP_CHEST, DAMAGE_FLAG_MELEE, damage_scale = 1)
	H.apply_damage(15, DAMAGE_BRUTE, BP_CHEST, flags, damage_scale = 1)
	var/corpse = !H.corpse_trauma
	for(var/i = 1 to 3)
		H.apply_damage(60, DAMAGE_BRUTE, BP_CHEST, flags, damage_scale = 1)
	corpse = corpse && H.corpse_trauma >= 150
	qdel(gut)
	qdel(appendix)
	qdel(H)
	if(intact && spilled && corpse)
		pass("Only massive abdominal cuts disembowel. Heavy corpse cuts accumulate.")
	else
		fail("Intact [intact], spilled [spilled], corpse [corpse].")

/datum/unit_test/chimera_controls
	name = "Chimera - machinery restrictions"

/datum/unit_test/chimera_controls/start_test()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_CHIMERA)
	var/mob/living/carbon/human/patient = new(site, SPECIES_HUMAN)
	var/obj/machinery/sleeper/unit = new(site)
	var/obj/machinery/atmospherics/unary/cryo_cell/cell = new(site)
	var/obj/machinery/door/airlock/door = new(site)
	var/controls = H.can_operate_machine(door) && patient.can_operate_machine(unit)
	var/medical = !H.can_operate_machine(unit) && unit.CanUseTopic(H) == STATUS_CLOSE && !cell.CtrlClick(H) && !cell.user_can_move_target_inside(patient, H)
	qdel(door)
	qdel(cell)
	qdel(unit)
	qdel(patient)
	qdel(H)
	if(controls && medical)
		pass("Doors remain available. Treatment controls and cryo insertion are blocked.")
	else
		fail("Controls [controls], medical restrictions [medical].")

/datum/unit_test/chimera_backup
	name = "Chimera - organ failure and removal"

/datum/unit_test/chimera_backup/start_test()
	var/mob/living/carbon/human/H = new(get_safe_turf(), SPECIES_CHIMERA)
	var/valid = TRUE
	for(var/obj/item/organ/internal/I in H.internal_organs)
		valid = valid && findtext(I.name, "Chimera")
	var/obj/item/organ/internal/heart/heart = H.internal_organs_by_name[BP_HEART]
	valid = valid && H.get_circulating_heart() == heart
	heart.die()
	valid = valid && H.get_circulating_heart() == H.internal_organs_by_name[BP_SECONDARY_HEART]
	for(var/tag in list(BP_LIVER, BP_KIDNEYS, BP_EYES, BP_APPENDIX, BP_LUNGS))
		var/obj/item/organ/internal/main = H.internal_organs_by_name[tag]
		var/obj/item/organ/internal/backup = H.internal_organs_by_name["reserve_[tag]"]
		main.damage = 5
		H.chimera.next_regen = 0
		H.chimera.regenerate()
		valid = valid && backup.backup_organ && !backup.damage && H.internal_organs_by_name[tag] == main
		main.die()
		valid = valid && H.internal_organs_by_name[tag] == backup && !backup.backup_organ && backup.is_usable() && main.backup_organ
	// Use a fresh pair after the lethal damage tests above.
	var/mob/living/carbon/human/other = new(get_safe_turf(), SPECIES_CHIMERA)
	var/obj/item/organ/internal/lungs/active = other.internal_organs_by_name[BP_LUNGS]
	var/obj/item/organ/internal/lungs/reserve = other.internal_organs_by_name["reserve_lungs"]
	reserve.damage = reserve.min_broken_damage
	active.removed()
	var/recovered = !other.internal_organs_by_name[BP_LUNGS] && reserve.backup_organ
	other.set_nutrition(300)
	other.chimera.regenerate()
	recovered = recovered && other.internal_organs_by_name[BP_LUNGS] == reserve && !other.internal_organs_by_name["reserve_lungs"] && !reserve.backup_organ && reserve.is_usable()
	qdel(active)
	qdel(other)
	var/obj/item/organ/internal/stomach/stomach = H.internal_organs_by_name[BP_STOMACH]
	stomach.removed()
	valid = valid && istype(H.internal_organs_by_name[BP_STOMACH], /obj/item/organ/internal/stomach) && !H.internal_organs_by_name["reserve_stomach"]
	qdel(stomach)
	var/obj/item/organ/internal/brain/brain = H.internal_organs_by_name[BP_BRAIN]
	var/obj/item/organ/internal/brain/spare = H.internal_organs_by_name["reserve_brain"]
	brain.removed()
	valid = valid && !brain.brainmob && H.stat != DEAD && !H.handle_death_check() && H.internal_organs_by_name[BP_BRAIN] == spare && spare.vital
	spare.die()
	valid = valid && H.stat == DEAD
	qdel(brain)
	qdel(H)
	if(valid && recovered)
		pass("Standby organs took over.")
	else
		fail("Immediate takeover [valid], delayed lung recovery [recovered].")

/datum/unit_test/chimera_admin
	name = "Chimera - permanent roles and admin controls"

/datum/unit_test/chimera_admin/start_test()
	var/list/roles = admin_antagonists()
	var/listed = roles[GLOB.chimera.id] == GLOB.chimera && roles[MODE_GENESTEALER] == GLOB.genestealers && !roles[MODE_WIZARD] && !roles[MODE_NINJA]
	var/mob/living/carbon/human/H = new(get_safe_turf(), SPECIES_CHIMERA)
	var/datum/mind/M = new
	H.mind = M
	M.current = H
	var/registered = GLOB.chimera.add_antagonist_mind(M, TRUE)
	M.special_role = GLOB.chimera.role_text
	var/panel = GLOB.chimera.get_panel_entry(M)
	var/locked = registered && H.admin_body_locked() && !GLOB.chimera.admin_can_remove(M) && !findtext(panel, "remove_antagonist") && !findtext(panel, "equip_antagonist")
	var/datum/skillset/training = H.skillset
	locked = locked && !GLOB.chimera.remove_antagonist(M) && !H.set_species(SPECIES_HUMAN) && H.chimera && GLOB.chimera.is_antagonist(M) && H.skillset == training
	qdel(M)
	var/cleaned = !GLOB.chimera.is_antagonist(M)
	qdel(H)
	var/mob/living/carbon/human/P = new(get_safe_turf(), SPECIES_PURESTRAIN)
	var/datum/mind/brood = new
	P.mind = brood
	brood.current = P
	// Live registration requires a connected player during Infestation.
	brood.genestealer = new
	GLOB.genestealers.current_antagonists |= brood
	var/alien = P.admin_body_locked() && !GLOB.genestealers.admin_can_remove(brood) && !GLOB.genestealers.remove_antagonist(brood) && GLOB.genestealers.is_antagonist(brood)
	GLOB.genestealers.current_antagonists -= brood
	QDEL_NULL(brood.genestealer)
	qdel(brood)
	qdel(P)
	var/mob/living/carbon/human/crew = new(get_safe_turf(), SPECIES_HUMAN)
	var/datum/mind/N = new
	crew.mind = N
	N.current = crew
	training = crew.skillset
	var/datum/job/job = SSjobs.get_by_path(/datum/job/deck_scum)
	N.assigned_job = job
	N.assigned_role = job.title
	N.role_alt_title = "Ganger"
	job.post_equip_rank(crew, N.role_alt_title)
	var/allowed = !N.special_role && !player_is_antag(N) && !N.has_conversion_conflict() && !crew.admin_body_locked() && !GLOB.bloodpact.admin_can_remove(N)
	GLOB.bloodpact.pending_antagonists |= N
	allowed = allowed && N.has_conversion_conflict() && !player_is_antag(N, include_pending = FALSE)
	GLOB.bloodpact.pending_antagonists -= N
	var/inducted = GLOB.bloodpact.induct(crew, "Test")
	var/removable = inducted && N.has_conversion_conflict() && GLOB.bloodpact.admin_can_remove(N) && GLOB.bloodpact.remove_antagonist(N)
	removable = removable && !N.chaos_oath && !N.has_conversion_conflict() && !N.special_role && N.assigned_job == job && N.assigned_role == job.title && N.role_alt_title == "Ganger" && crew.skillset == training
	var/datum/antagonist/chaos_follower/cult = GLOB.tzeentch_cult
	removable = removable && cult.induct(crew) && cult.admin_can_remove(N) && cult.remove_antagonist(N) && !N.chaos_oath && crew.skillset == training
	N.genestealer = new
	GLOB.genestealers.current_antagonists |= N
	removable = removable && GLOB.genestealers.admin_can_remove(N) && GLOB.genestealers.remove_antagonist(N) && !N.genestealer && crew.skillset == training
	GLOB.genestealers.current_antagonists -= N
	qdel(N)
	qdel(crew)
	if(listed && locked && cleaned && alien && allowed && removable)
		pass("Role controls matched.")
	else
		fail("Roles [listed], locked [locked], cleanup [cleaned], Purestrain [alien], crew [allowed], removal [removable].")

/datum/unit_test/chimera_flak
	name = "Chimera - abdominal cuts through flak"

/datum/unit_test/chimera_flak/start_test()
	var/turf/site = get_safe_turf()
	var/obj/item/material/twohanded/ravenor/axe/bardiche/axe = new(site)
	var/obj/item/material/twohanded/ravenor/chainsword/chain = new(site)
	var/obj/item/melee/energy/powersword/sword = new(site)
	var/valid = TRUE
	for(var/obj/item/blade in list(axe, chain, sword))
		var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
		var/obj/item/clothing/suit/armor/grim/medium/flak = new(H)
		H.equip_to_slot(flak, slot_wear_suit)
		if(blade == sword)
			H.apply_damage(sword.force, DAMAGE_BRUTE, BP_GROIN, DAMAGE_FLAG_MELEE | sword.damage_flags(), sword, sword.armor_penetration, damage_scale = 1)
			valid = valid && H.internal_organs_by_name[BP_STOMACH]
			sword.activate(H)
		var/force = blade == sword ? sword.force : (blade == chain ? chain.force_wielded : axe.force_wielded)
		var/obj/item/organ/internal/gut = H.internal_organs_by_name[BP_STOMACH]
		var/obj/item/organ/internal/appendix = H.internal_organs_by_name[BP_APPENDIX]
		H.apply_damage(force, DAMAGE_BRUTE, BP_GROIN, DAMAGE_FLAG_MELEE | blade.damage_flags(), blade, blade.armor_penetration, damage_scale = 1)
		if(H.wear_suit != flak || (gut.owner == H) != (blade == axe))
			valid = FALSE
			log_bad("[blade] force [force], active field [sword.active], stomach retained [gut.owner == H].")
		qdel(gut)
		qdel(appendix)
		qdel(H)
		qdel(blade)
	if(valid)
		pass("Flak tests passed for a bardiche, chainsword and energized power sword.")
	else
		fail("Flak trauma thresholds failed.")

/datum/unit_test/chimera_armour
	name = "Chimera - claws against Astartes plate"

/datum/unit_test/chimera_armour/start_test()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/beast = new(site, SPECIES_CHIMERA)
	var/mob/living/carbon/human/marine = new(get_step(site, SOUTH), SPECIES_ASTARTES)
	var/obj/item/material/twohanded/ravenor/chainsword/sword = new(site)
	var/datum/unarmed_attack/claw = beast.get_unarmed_attack(marine, BP_CHEST)
	var/force = (claw.get_unarmed_damage(beast) + 3) * beast.get_melee_size_damage_multiplier()
	var/blade = sword.force_wielded * marine.get_melee_size_damage_multiplier()
	var/flags = claw.damage_flags() | DAMAGE_FLAG_MELEE
	var/list/bare = marine.modify_damage_by_armor(BP_CHEST, force, DAMAGE_BRUTE, flags, marine, silent = TRUE, preview = TRUE)
	var/obj/item/clothing/suit/armor/astartes/plate = new(marine)
	marine.equip_to_slot(plate, slot_wear_suit)
	var/list/protected = marine.modify_damage_by_armor(BP_CHEST, force, DAMAGE_BRUTE, flags, marine, silent = TRUE, preview = TRUE)
	var/obj/item/organ/external/head/head = marine.get_organ(BP_HEAD)
	head.removed()
	var/detached = !head.owner && length(head.get_icon_key())
	qdel(head)
	qdel(sword)
	qdel(marine)
	qdel(beast)
	if(force > blade && bare[1] == force && protected[1] > 0 && protected[1] < 0.65 * force && detached)
		pass("Claws exceed wielded chainsword force. Plate resists the rake and a severed head renders safely.")
	else
		fail("Claws [force], chainsword [blade], bare [bare[1]], armoured [protected[1]], detached [detached].")

/datum/unit_test/chimera_grapple
	name = "Chimera - tentacle defence, restraint and feeding"

/datum/unit_test/chimera_grapple/start_test()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_CHIMERA)
	var/mob/living/carbon/human/V = new(get_step(site, SOUTH), SPECIES_HUMAN)
	H.zone_sel = new /obj/screen/zone_sel(null)
	H.zone_sel.selecting = BP_CHEST
	var/datum/chimera/C = H.chimera
	V.skillset.skill_list[SKILL_VIGOR] = SKILL_TRAINED
	var/list/expected = list(5, 8, 12, 17, 23, 30, 38, 45)
	for(var/rank = SKILL_UNSKILLED to SKILL_DEMIGOD)
		V.skillset.skill_list[SKILL_COMBAT] = rank
		V.skillset.skill_list[SKILL_DEXTERITY] = rank
		var/chance = C.escape_chance(V)
		if(abs(chance - expected[rank]) > 0.01)
			fail("Rank [rank] avoided [chance]%, expected [expected[rank]]%.")
			qdel(V)
			qdel(H)
			return
	V.skillset.skill_list[SKILL_COMBAT] = SKILL_TRAINED
	V.skillset.skill_list[SKILL_DEXTERITY] = SKILL_TRAINED
	C.tentacle_grab(V, 1200)
	var/avoided = !H.get_active_hand() && C.next_grab > world.time
	C.next_grab = 0
	C.tentacle_grab(V, 1201)
	var/obj/item/grab/G = H.get_active_hand()
	if(!istype(G))
		fail("No grab on the first roll above 12%.")
		qdel(V)
		qdel(H)
		return
	H.a_intent = I_HURT
	G.attack_self(H)
	var/opening = !G.restrains() && G.current_grab.state_name == NORM_AGGRESSIVE
	G.last_upgrade = world.time - 4 SECONDS
	G.attack_self(H)
	var/neck = G.restrains() && G.current_grab.state_name == NORM_NECK
	var/timing = C.devour_time(V) == 10 SECONDS
	var/mob/living/simple_animal/animal = new(site)
	animal.mob_size = MOB_SMALL
	timing = timing && C.devour_time(animal) == 3 SECONDS
	animal.mob_size = MOB_MEDIUM
	timing = timing && C.devour_time(animal) == 6 SECONDS
	qdel(animal)
	V.stat = UNCONSCIOUS
	timing = timing && C.devour_time(V) == 6 SECONDS && !G.current_grab.get_break_chance(V, H, G)
	V.stat = DEAD
	V.mob_size = MOB_HUGE
	timing = timing && C.devour_time(V) == 16 SECONDS
	V.mob_size = MOB_LARGE
	timing = timing && C.devour_time(V) == 12 SECONDS
	V.stat = CONSCIOUS
	var/large = G.current_grab.get_break_chance(V, H, G)
	V.mob_size = MOB_MEDIUM
	var/list/chances = list()
	for(var/rank in list(SKILL_MASTER, SKILL_TRAINED, SKILL_BASIC))
		V.skillset.skill_list[SKILL_COMBAT] = rank
		V.skillset.skill_list[SKILL_STRENGTH] = rank
		chances += G.current_grab.get_break_chance(V, H, G)
	var/serial = H.poise_break_serial
	var/revision = G.revision
	H.lose_poise(5)
	var/interruption = C.feeding_intact(V, G, revision, H.mind, FALSE, serial)
	interruption = interruption && !C.feeding_intact(V, G, revision + 1, H.mind, FALSE, serial)
	H.lose_poise(100)
	H.poise_break_until = world.time
	interruption = interruption && !C.feeding_intact(V, G, revision, H.mind, FALSE, serial)
	G.current_grab.handle_resist(G, 401)
	var/escaped = !QDELETED(G)
	if(escaped)
		G.current_grab.handle_resist(G, 400)
		escaped = QDELETED(G) && !H.get_active_hand()
	qdel(V)
	qdel(H)
	if(avoided && opening && neck && timing && large >= 18 && chances[1] == 10 && chances[2] == 6 && chances[3] == 4 && interruption && escaped)
		pass("Tentacle checks passed.")
	else
		fail("Avoided [avoided], opening [opening], neck [neck], timing [timing], large [large], resistance [english_list(chances)], interrupted [interruption], escaped [escaped].")

/datum/unit_test/chimera_coma
	name = "Chimera - coma, decapitation and inherited damage"

/datum/unit_test/chimera_coma/start_test()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/datum/mind/M = new
	H.mind = M
	M.current = H
	var/datum/chimera_coma/C = new(H, M)
	H.chimera_coma = C
	var/list/errors = list()
	var/base_brute = H.physiology_multiplier("brute") * H.incoming_damage_multiplier()
	var/base_burn = H.physiology_multiplier("burn") * H.incoming_damage_multiplier()
	C.start()
	H.set_stat(CONSCIOUS)
	if(H.stat != UNCONSCIOUS || !H.lying || H.is_blind() || H.is_deaf() || C.burst())
		errors += "coma [H.stat], lying [H.lying], ready [C.ready]"
	var/list/scan = H.get_raw_medical_data()
	if(scan["toxin"] < 100 || !findtext(display_medical_data_health(scan), "Severe toxin") || !findtext(jointext(medical_scan_results(H), ""), "Severe toxin"))
		errors += "toxin reading [scan["toxin"]]"
	var/obj/item/organ/external/leg = H.get_organ(BP_L_LEG)
	var/expected = round(15 * base_brute * leg.get_brute_mod(0), 0.1) + round(30 * base_burn * leg.get_burn_mod(0), 0.1)
	leg.take_external_damage(100, 100, 0, damage_scale = 1)
	if(abs(C.damage - expected) > 0.01)
		errors += "received [C.damage], expected [expected]"
	var/obj/item/organ/external/head/head = H.get_organ(BP_HEAD)
	var/before_removal = C.damage
	head.removed()
	H.handle_regular_status_updates()
	if(head.owner || H.get_organ(BP_HEAD) == head || H.stat != UNCONSCIOUS || H.mind != M || C.damage != before_removal)
		errors += "head [head.owner], state [H.stat], damage [C.damage]"
	var/obj/item/device/scanner/health/scanner = new(H)
	var/command_count = length(scanner.verbs)
	var/list/display = list(scanner)
	C.intro.attach(display)
	if(!findtext(C.intro.maptext, "Secrecy is absolute") || findtext(C.intro.maptext, "<center>"))
		errors += "intro text"
	C.intro.started_at -= 10 SECONDS
	C.finish_intro()
	if(C.ready || length(display) != 3 || (/mob/living/carbon/human/proc/become_chimera in H.verbs))
		errors += "early unlock or missing crawl"
	C.release_client()
	if(length(display) != 1 || display[1] != scanner || C.intro.elapsed != 10 SECONDS)
		errors += "intro left on logout or lost progress"
	C.intro.attach(display)
	C.finish_intro()
	if(C.ready || length(display) != 3)
		errors += "reconnected display [length(display)]"
	C.intro.started_at -= 20 SECONDS
	C.finish_intro()
	if(length(display) != 1 || display[1] != scanner)
		errors += "intro left after completion"
	if(length(H.verbs) != 1 || !(/mob/living/carbon/human/proc/become_chimera in H.verbs) || length(scanner.verbs))
		errors += "commands [length(H.verbs)] + [length(scanner.verbs)]"
	scanner.forceMove(site)
	if(!command_count || length(scanner.verbs) != command_count)
		errors += "scanner commands [length(scanner.verbs)] of [command_count]"
	var/mob/living/carbon/human/B = new(site, SPECIES_CHIMERA)
	B.chimera.inherit_damage(C.damage)
	if(abs(B.maxhealth - B.health - expected) > 0.01)
		errors += "inherited [B.maxhealth - B.health] of [expected]"
	B.chimera.inherit_damage(B.maxhealth)
	if(abs(B.health - B.maxhealth / 3) > 0.01 || B.getBrainLoss() || B.getBruteLoss() || B.getFireLoss())
		errors += "capped health [B.health] of [B.maxhealth]"
	B.set_nutrition(300)
	B.chimera.regenerate()
	if(B.health <= B.maxhealth / 3)
		errors += "regeneration [B.health]"
	qdel(scanner)
	qdel(head)
	qdel(B)
	qdel(H)
	qdel(M)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Coma checks passed.")
	return TRUE

/datum/unit_test/needlewort
	name = "Chimera - needlewort footfalls and immunity"

/datum/unit_test/needlewort/start_test()
	var/turf/site = get_safe_turf()
	var/mob/living/simple_animal/xenoflora/needlewort/N = new(site)
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/list/errors = list()
	for(var/state in list(N.icon_living, N.icon_dead, "sting"))
		if(!(state in icon_states(N.icon)))
			errors += "missing [state]"
	H.skillset.skill_list[SKILL_DEXTERITY] = SKILL_TRAINED
	H.move_intent = GET_SINGLETON(/singleton/move_intent/creep)
	if(N.triggered_by(H, TRUE, 8) || N.triggered_by(H, FALSE, 2))
		errors += "creeping or stationary"
	H.move_intent = GET_SINGLETON(/singleton/move_intent/walk)
	if(!N.triggered_by(H, TRUE, 8) || N.triggered_by(H, TRUE, 12))
		errors += "walk at [H.get_attribute(SKILL_DEXTERITY)] Dexterity"
	H.move_intent = GET_SINGLETON(/singleton/move_intent/run)
	if(!N.triggered_by(H, TRUE, 12))
		errors += "run"
	H.set_attribute_modifier("test", list(SKILL_DEXTERITY = 8))
	if(N.triggered_by(H, TRUE, 12))
		errors += "run at [H.get_attribute(SKILL_DEXTERITY)] Dexterity"
	var/turf/nearby = get_step(site, SOUTH)
	if(!GLOB.entered_event.is_listening(nearby, N) || GLOB.entered_event.is_listening(site, N))
		errors += "incorrect root coverage"
	N.strike(H, 20)
	if(!N.ready_to_strike())
		errors += "spent on a dodge"
	N.adjustBruteLoss(N.maxhealth)
	N.death()
	if(N.ready_to_strike() || GLOB.entered_event.is_listening(nearby, N))
		errors += "destroyed bud still armed"
	qdel(N)
	qdel(H)
	var/list/immune_species = list(SPECIES_ASTARTES, SPECIES_KROOT, SPECIES_KROOT_AQUATIC)
	for(var/race in immune_species + list(SPECIES_HUMAN, SPECIES_TAU, SPECIES_OGRYN, SPECIES_ORK))
		H = new(site, race)
		if(GLOB.chimera.immune(H) != (race in immune_species))
			errors += "immunity for [race]"
		qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Triggers and immunity matched.")
	return TRUE

/datum/unit_test/needlewort_sites
	name = "Chimera - needlewort placement"

/datum/unit_test/needlewort_sites/start_test()
	var/list/errors = list()
	var/exploration = 0
	var/other = 0
	for(var/roll = 1 to 100)
		if(GLOB.chimera.roll_needlewort(/datum/game_mode/extended, roll))
			exploration++
		if(GLOB.chimera.roll_needlewort(/datum/game_mode/genestealer, roll))
			other++
	if(exploration != 100 || other != 36)
		errors += "Exploration [exploration], other [other]"
	var/turf/T = get_safe_turf()
	var/obj/landmark/needlewort/site = new(T)
	if(site.usable())
		errors += "accepted a non-planet marker"
	var/obj/structure/closet/obstacle = new(T)
	if(site.clear_floor(T))
		errors += "accepted a blocked tile"
	qdel(obstacle)
	qdel(site)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Rolls and exclusions matched.")
	return TRUE

/datum/unit_test/needlewort_venom
	name = "Needlewort - dormant sting and delayed collapse"

/datum/unit_test/needlewort_venom/start_test()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/mob/living/simple_animal/xenoflora/poison_bud/P = new(site)
	var/mob/living/simple_animal/xenoflora/needlewort/N = new(site)
	var/list/errors = list()
	if(P.name != N.name || P.desc != N.desc || P.icon != N.icon || P.icon_state != N.icon_state || P.icon_dead != N.icon_dead)
		errors += "visible difference between buds"
	var/before = H.reagents.total_volume
	P.strike(H, 1)
	if(P.stat != DEAD || H.reagents.total_volume != before || H.paralysis || GLOB.chimera.infected == H)
		errors += "sting spent=[P.stat] volume=[H.reagents.total_volume] paralysis=[H.paralysis]"
	qdel(P)
	qdel(N)

	H.needlewort_onset(/datum/reagent/toxin/needlewort/virulent)
	var/datum/reagent/toxin/needlewort/virulent/V = H.reagents.get_reagent(/datum/reagent/toxin/needlewort/virulent)
	if(!V)
		errors += "missing venom"
	else
		H.set_stat(CONSCIOUS)
		V.affect_blood(H, V.metabolism)
		if(!H.paralysis || V.arrest_at || H.chem_effects[CE_NOPULSE])
			errors += "first effect paralysis=[H.paralysis] deadline=[V.arrest_at]"
		H.set_stat(UNCONSCIOUS)
		V.affect_blood(H, V.metabolism)
		if(V.arrest_at != world.time + 3 MINUTES || H.chem_effects[CE_NOPULSE])
			errors += "early arrest, deadline=[V.arrest_at]"
		V.arrest_at = world.time
		V.affect_blood(H, V.metabolism)
		var/obj/item/organ/internal/heart/heart = H.get_circulating_heart()
		heart.handle_pulse()
		if(H.crit_indicator() != "hardcrit")
			errors += "late stage [H.crit_indicator()]"
		H.chem_effects.Cut()
		V.affect_blood(H, V.metabolism)
		if(!V.spent || H.chem_effects[CE_NOPULSE])
			errors += "arrest repeated"
	qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Delayed collapse verified.")
	return TRUE
