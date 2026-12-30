/datum/unit_test/daemon
	template = /datum/unit_test/daemon

/datum/unit_test/daemon/proc/bind_host(mob/living/carbon/human/body)
	body.mind = new("host_test")
	body.mind.current = body
	var/mob/living/simple_animal/borer/daemon = new(body)
	daemon.mind = new("daemon_test")
	daemon.mind.current = daemon
	daemon.daemon_mind = daemon.mind
	daemon.control = 12
	return daemon

/datum/unit_test/daemon/manifest
	name = "Daemon - manifestation and equipment"

/datum/unit_test/daemon/manifest/start_test()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/list/installed = H.internal_organs.Copy() + H.organs
	var/obj/item/storage/backpack/bag = new(site)
	var/obj/item/nested = new(bag)
	H.put_in_l_hand(bag)
	var/held = H.l_hand == bag
	H.manifest_daemon_host()
	var/strength = H.get_attribute(SKILL_STRENGTH)
	var/equipment = held && QDELETED(bag) && QDELETED(nested) && istype(H.w_uniform, /obj/item/clothing/under/color/red/daemon_skin) && istype(H.belt, /obj/item/storage/belt/daemon_host)
	if(!equipment)
		log_debug("Held [held], burned bag [QDELETED(bag)] and contents [QDELETED(nested)], skin [H.w_uniform], belt [H.belt].")
	var/intact = H.internal_organs_by_name[BP_BRAIN] && !H.handle_death_check() && !length(installed - H.internal_organs - H.organs)
	var/mob/living/carbon/human/daemon_host/admin = new(site)
	var/created = admin.internal_organs_by_name[BP_BRAIN] && length(admin.internal_organs) == length(H.internal_organs) && !admin.handle_death_check()
	var/obj/item/gun/gun = new(site)
	var/obj/item/material/knife/knife = new(site)
	var/restrictions = H.IsAdvancedToolUser(TRUE) && !gun.special_check(H) && H.daemon_restricts_weapons() && !H.daemon_can_equip(knife, slot_wear_suit) && H.put_in_r_hand(knife)
	var/obj/item/clothing/accessory/storage/holster/holster = new(site)
	var/datum/extension/holster/slot = get_extension(holster, /datum/extension/holster)
	slot.can_holster = list(/obj/item/material/knife)
	slot.holster(knife, H)
	restrictions = restrictions && !slot.holstered && H.r_hand == knife && !H.daemon_can_equip(holster, slot_w_uniform)
	qdel(holster)
	H.drop_from_inventory(knife)
	var/obj/item/grenade/fake/grenade = new(site)
	grenade.active = TRUE
	H.put_in_r_hand(grenade)
	H.drop_from_inventory(grenade)
	H.ignite_daemon_pickup(grenade)
	var/ignition = grenade.active && grenade.last_daemon_ignition == -1
	H.put_in_l_hand(grenade)
	H.ignite_daemon_pickup(grenade)
	ignition = ignition && !grenade.active && grenade.last_daemon_ignition == world.time
	H.burn_daemon_inventory()
	intact = intact && !length(installed - H.internal_organs - H.organs)
	qdel(knife)
	qdel(gun)
	qdel(H)
	qdel(admin)
	if(!intact || !created || !equipment || !restrictions || !ignition || strength != 26)
		fail("Strength [strength], organs [intact], admin [created], equipment [equipment], restrictions [restrictions], ignition [ignition].")
	else
		pass("Checked both manifestations.")
	return TRUE

/datum/unit_test/daemon/borrow
	name = "Daemon - borrowed control, restoration and exorcism"

/datum/unit_test/daemon/borrow/start_test()
	var/mob/living/carbon/human/H = new(get_safe_turf(), SPECIES_HUMAN)
	var/mob/living/simple_animal/borer/D = bind_host(H)
	var/datum/mind/original = H.mind
	var/datum/mind/visitor = D.mind
	var/obj/item/organ/internal/brain/brain = H.internal_organs_by_name[BP_BRAIN]
	var/hp = H.maxhealth
	var/capacity = brain.max_damage
	var/warp = H.warp_sensitivity
	var/combat = H.get_skill_value(SKILL_COMBAT)
	var/valid = H.get_daemon() == D && !H.learn_daemon_boon("unknown")
	D.control = 0
	for(var/boon in GLOB.daemon_host_boons)
		valid = valid && D.grant_boon(boon) && !D.grant_boon(boon)
	valid = valid && D.accepted_boons == 9 && D.control == 96
	H.sanity = 49
	D.update_daemon_control()
	valid = valid && D.control == 100
	var/boosted = H.daemon_skin && H.maxhealth > hp && brain.max_damage == capacity + H.daemon_health_bonus && H.get_skill_value(SKILL_COMBAT) == combat + 1
	var/borrowed = D.start_borrow() && D.valid_pair() && H.mind == visitor && original.current == D.host_brain && !D.host_brain.skillset.skills_transferable && H.get_skill_value(SKILL_COMBAT) == combat + 1
	D.release_host_control()
	var/restored = D.valid_pair() && D.mind == visitor && H.mind == original && !D.host_brain && !D.start_borrow()
	D.borrow_ready = 0
	borrowed = borrowed && D.start_borrow()
	var/exorcised = H.exorcise_daemon()
	var/clean = exorcised && H.mind == original && original.current == H && !H.get_daemon() && !H.daemon_skin && H.maxhealth == hp && brain.max_damage == capacity && H.get_skill_value(SKILL_COMBAT) == combat
	clean = clean && H.warp_sensitivity == warp + 2 * length(GLOB.daemon_host_boons) && length(H.daemon_boons) == 1 && ("Heal" in H.daemon_boons)
	qdel(H)
	qdel(original)
	qdel(visitor)
	if(!valid || !boosted || !borrowed || !restored || !clean)
		fail("Bargain [valid], bonuses [boosted], loan [borrowed], return [restored], cleanup [clean].")
	else
		pass("Host regained control.")
	return TRUE

/datum/unit_test/daemon/transfer
	name = "Daemon - unrelated mind transfers and skill ownership"

/datum/unit_test/daemon/transfer/start_test()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/other = new(site, SPECIES_HUMAN)
	var/mob/living/simple_animal/borer/D = bind_host(H)
	var/datum/mind/original = H.mind
	var/datum/mind/visitor = D.mind
	H.allow_daemon_possession = TRUE
	H.learn_daemon_boon("Strength")
	D.contest_active = TRUE
	H.daemon_contest_unconscious = TRUE
	D.contest_voting = TRUE
	D.pending_interaction = 2
	D.cancel_interaction(1)
	var/guarded = D.pending_interaction == 2 && !D.current_contest(0) && !H.daemon_contest_unconscious && !D.contest_active
	D.cancel_interaction(2)
	var/datum/skill_buff/training = H.buff_skill(list(SKILL_VIGOR = 1))
	original.transfer_to(other)
	var/ended = !H.get_daemon() && !H.allow_daemon_possession && !H.daemon_strength_buff && other.mind == original
	var/independent = H.skillset.skill_list != other.skillset.skill_list && !length(H.skillset.skill_buffs) && training?.skillset == other.skillset
	qdel(H)
	independent = independent && !QDELETED(training) && (training in other.skillset.skill_buffs)
	qdel(other)
	qdel(original)
	qdel(visitor)
	if(!guarded || !ended || !independent)
		fail("Stale prompt and contest [guarded], transfer [ended], skill ownership [independent].")
	else
		pass("Transfer ended the contest.")
	return TRUE

/datum/unit_test/daemon/fields
	name = "Daemon - Blank and Blackstone fields"

/datum/unit_test/daemon/fields/start_test()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/daemon_host/H = new(site)
	var/mob/living/carbon/human/source = new(site, SPECIES_HUMAN)
	var/obj/item/melee/energy/powersword/blackstone/blade = new(site)
	var/blank = /singleton/trait/general/blank
	source.RevokeTrait(blank, "birth")
	var/normal = H.daemon_host_damage_multiplier() == 0.30
	source.equip_to_slot(blade, slot_l_hand)
	var/weapon = warp_interference(H) == 50 && H.daemon_host_damage_multiplier() == 1 && H.daemon_skin
	source.GrantTrait(blank, TRAIT_LEVEL_EXISTS, "first")
	source.GrantTrait(blank, TRAIT_LEVEL_EXISTS, "second")
	source.RevokeTrait(blank, "first")
	var/innate = warp_interference(null, H) == 75 && H.daemon_host_damage_multiplier() == 1 && H.daemon_skin
	source.RevokeTrait(blank, "second")
	weapon = weapon && warp_interference(H) == 50
	source.drop_from_inventory(blade)
	var/clear = !(source in GLOB.warp_interference_sources) && H.daemon_host_damage_multiplier() == 0.30
	qdel(blade)
	qdel(source)
	qdel(H)
	if(!normal || !weapon || !innate || !clear)
		fail("Normal [normal], Blackstone [weapon], Blank [innate], cleared [clear].")
	else
		pass("Strongest field applied once.")
	return TRUE

/datum/unit_test/daemon/hellfire
	name = "Daemon - direct hits, dodges and fragment targeting"

/datum/unit_test/daemon/hellfire/start_test()
	var/turf/site = get_safe_turf()
	var/mob/living/simple_animal/victim = new(site)
	var/mob/living/simple_animal/hostile/foe = new(site)
	foe.maxhealth = 200
	foe.health = 200
	victim.maxhealth = 200
	victim.health = 200
	var/obj/item/projectile/daemon_fireball/fire = new(site)
	var/obj/item/projectile/daemon_fireball/lightning/bolt = new(site)
	var/obj/item/projectile/daemon_fragment/shard = new(site)
	shard.hit = list()
	var/rejected = !shard.on_hit(site) && !length(shard.hit)
	victim.status_flags |= GODMODE
	victim.bullet_act(fire)
	foe.dodgey = 100
	var/dodged = foe.bullet_act(shard) == PROJECTILE_FORCE_MISS
	var/protected = victim.health == 200 && foe.health == 200 && dodged && !length(shard.hit)
	victim.status_flags &= ~GODMODE
	victim.bullet_act(bolt)
	// Large spells cannot be dodged.
	foe.bullet_act(fire)
	foe.dodgey = 0
	// Simple animals convert burns to half damage after the normal 70-130% roll.
	var/direct = victim.health >= 167.5 && victim.health <= 182.5 && foe.health >= 167.5 && foe.health <= 182.5
	var/before = victim.health
	var/foe_before = foe.health
	victim.bullet_act(shard)
	var/after = victim.health
	victim.bullet_act(shard)
	foe.bullet_act(shard)
	var/shared = after < before && victim.health == after && foe.health < foe_before && length(shard.hit) == 2
	if(!direct || !shared)
		log_debug("Fireball [foe_before], lightning [before], fragments [after] / [victim.health] and [foe.health].")
	qdel(shard)
	qdel(bolt)
	qdel(fire)
	qdel(foe)
	qdel(victim)
	if(!rejected || !protected || !direct || !shared)
		fail("Nonliving [rejected], protected [protected], direct [direct], shared hits [shared].")
	else
		pass("One hit per target.")
	return TRUE

/datum/unit_test/daemon/eligibility
	name = "Daemon - recruitment limits, Perils, scans and Telepathy"

/datum/unit_test/daemon/eligibility/start_test()
	var/mob/living/carbon/human/H = new(get_safe_turf(), SPECIES_HUMAN)
	var/datum/antagonist/borer/roles = GLOB.borers
	var/valid = !roles.eligible_host(H) && !roles.eligible_volunteer(null) && !roles.possession_available(roles.possessions_spawned)
	valid = valid && roles.has_possession_slot(1, 39, 0) && !roles.has_possession_slot(1, 40, 1)
	valid = valid && !roles.has_possession_slot(2, 39, 1) && roles.has_possession_slot(2, 40, 1) && !roles.has_possession_slot(2, 40, 2)
	valid = valid && !roles.perils_chance(3, DAEMON_LOW_SANITY) && roles.perils_chance(3, 0) == DAEMON_POSSESSION_CHANCE && roles.perils_chance(4, 0) == DAEMON_POSSESSION_CHANCE + 10
	var/mob/living/simple_animal/borer/D = bind_host(H)
	var/datum/mind/host = H.mind
	var/datum/mind/visitor = D.mind
	D.scan_detectable = TRUE
	var/scanned = H.get_raw_medical_data()["daemon_signal"]
	D.scan_detectable = FALSE
	scanned = scanned && !H.get_raw_medical_data()["daemon_signal"]
	H.psi = new(H)
	H.psi.suppressed = FALSE
	H.psi.rating = PSI_RANK_DELTA
	var/sense = !H.can_sense_daemon()
	H.psi.active_disciplines |= PSI_TELEPATHY
	for(var/grade = PSI_RANK_IOTA, grade <= PSI_RANK_MAX, grade++)
		H.psi.rating = grade
		if(H.can_sense_daemon() != (grade == PSI_RANK_DELTA || grade == PSI_RANK_GAMMA))
			sense = FALSE
	H.psi.rating = PSI_RANK_GAMMA
	H.psi.suppressed = TRUE
	sense = sense && !H.can_sense_daemon()
	D.check_participants()
	var/released = !H.get_daemon()
	qdel(H)
	qdel(host)
	qdel(visitor)
	if(!valid || !scanned || !sense || !released)
		fail("Recruitment [valid], scans [scanned], Telepathy [sense], abandonment [released].")
	else
		pass("Recruitment and detection verified.")
	return TRUE

/datum/unit_test/daemon/death
	name = "Daemon - permanent death and administrative revival"

/datum/unit_test/daemon/death/start_test()
	var/mob/living/carbon/human/daemon_host/H = new(null)
	var/manifested_size = H.mob_size
	H.displaced_mind = new(H)
	H.displaced_mind.check_voice()
	var/abandoned = !H.displaced_mind && H.stat == CONSCIOUS
	H.displaced_mind = new(H)
	H.death()
	var/dead = abandoned && H.stat == DEAD && !H.displaced_mind && !H.belt && !H.w_uniform && H.internal_organs_by_name[BP_BRAIN]
	H.rejuvenate()
	H.basic_revival()
	H.revive()
	var/final_death = H.stat == DEAD
	H.revive(TRUE)
	var/override = H.stat == CONSCIOUS && H.mob_size == manifested_size && H.belt && H.w_uniform && H.internal_organs_by_name[BP_BRAIN] && !H.handle_death_check()
	qdel(H)
	if(!dead || !final_death || !override)
		fail("Death [dead], resurrection blocked [final_death], admin restore [override].")
	else
		pass("Only admin revival succeeded.")
	return TRUE

/datum/unit_test/daemon/replacement
	name = "Daemon - replacement of an occupied body and its brain"

/datum/unit_test/daemon/replacement/start_test()
	var/mob/living/carbon/human/H = new(get_safe_turf(), SPECIES_HUMAN)
	var/mob/living/simple_animal/borer/D = bind_host(H)
	var/datum/mind/original = H.mind
	var/datum/mind/visitor = D.mind
	var/datum/mind/arrival = new("new_occupant")
	H.allow_daemon_possession = TRUE
	H.set_physiology_modifiers("independent", list("max_health" = 1.1))
	var/hp = H.maxhealth
	H.learn_daemon_boon("Greater Health")
	H.species.create_organs(H)
	var/obj/item/organ/internal/brain/brain = H.internal_organs_by_name[BP_BRAIN]
	var/boosted = H.physiology_health_bonus && brain.max_damage == hp + H.daemon_health_bonus
	brain.set_max_damage(brain.max_damage - 10)
	brain.damage = 4
	var/borrowed = D.start_borrow()
	arrival.transfer_to(H)
	var/replaced = H.mind == arrival && arrival.current == H && !original.current && !H.get_daemon() && !H.allow_daemon_possession
	var/preserved = H.maxhealth == hp && brain.max_damage == hp - 10 && brain.damage == 4 && !H.daemon_health_bonus
	qdel(H)
	qdel(original)
	qdel(visitor)
	qdel(arrival)
	if(!boosted || !borrowed || !replaced || !preserved)
		fail("Rebuilt brain [boosted], borrowed [borrowed], new occupant [replaced], scarring and physiology [preserved].")
	else
		pass("No bargain carried over.")
	return TRUE

/datum/unit_test/daemon/exorcist
	name = "Exorcist - blessing, wards and communication tiers"

/datum/unit_test/daemon/exorcist/start_test()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	H.mind = new("test_exorcist")
	H.mind.current = H
	H.RevokeTrait(/singleton/trait/general/blank, "birth")
	H.GrantTrait(/singleton/trait/general/exorcist, TRAIT_LEVEL_EXISTS, "test")
	var/limited = !H.can_bless() && !H.bless_action && H.can_officiate()
	H.RevokeTrait(/singleton/trait/general/exorcist, "test")
	H.GrantTrait(/singleton/trait/general/consecration, TRAIT_LEVEL_MINOR, /datum/job/sister_hospitaller)
	var/allowed = H.can_bless() && !H.can_officiate() && H.bless_action && (H.bless_action in H.actions)
	allowed = allowed && H.consecration_time(5 SECONDS) == 10 SECONDS && H.water_blessing_time(100) == 10 SECONDS
	H.GrantTrait(/singleton/trait/general/consecration, TRAIT_LEVEL_MODERATE, /datum/job/chaplain_militant)
	allowed = allowed && H.consecration_time(5 SECONDS) == 5 SECONDS && H.water_blessing_time(50000) == 2500 SECONDS
	H.RevokeTrait(/singleton/trait/general/consecration, /datum/job/chaplain_militant)
	allowed = allowed && H.consecration_time(3 SECONDS) == 6 SECONDS
	var/obj/item/paper/P = new(site)
	P.info = "hoianwionadonawidn"
	var/prayer = !P.has_prayer()
	P.info = "Emperor protect our souls from darkness."
	prayer = prayer && P.has_prayer()
	var/obj/item/imperial_relic/relic = new(site)
	var/mob/living/simple_animal/hostile/daemon/beast = new(site)
	H.equip_to_slot(relic, slot_l_hand)
	var/ward = !warp_interference(H) && warp_interference(H, null, TRUE) == 50 && beast.warded_hit(20) == 25
	H.drop_from_inventory(relic)
	ward = ward && beast.warded_hit(20) == 20
	H.RevokeTrait(/singleton/trait/general/consecration, /datum/job/sister_hospitaller)
	limited = limited && !H.bless_action && !H.can_bless()
	var/datum/chaos_oath/oath = new
	oath.favour = 9
	var/tiers = !oath.speech_rite()
	oath.favour = 10
	tiers = tiers && oath.speech_rite() == "Speech"
	oath.favour = 20
	tiers = tiers && oath.speech_rite() == "Far Speech"
	qdel(oath)
	qdel(beast)
	qdel(relic)
	qdel(P)
	qdel(H.mind)
	qdel(H)
	if(!limited || !allowed || !prayer || !ward || !tiers)
		fail("Limited [limited], allowed [allowed], prayer [prayer], ward [ward], tiers [tiers].")
	else
		pass("Rites checked.")
	return TRUE

/datum/unit_test/daemon/inspection
	name = "Exorcist - quick inspection limits and Willpower"

/datum/unit_test/daemon/inspection/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/reader = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/first = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/second = new(site, SPECIES_HUMAN)
	for(var/mob/living/carbon/human/H in list(reader, first, second))
		H.mind = new
		H.mind.current = H
		H.RevokeTrait(/singleton/trait/general/blank, "birth")
		H.skillset.skill_list[SKILL_WILLPOWER] = SKILL_TRAINED
	if(reader.try_chaos_inspection(first))
		errors += "untrained reader"
	reader.GrantTrait(/singleton/trait/general/chaos_discernment, TRAIT_LEVEL_EXISTS, "test")
	if(reader.can_officiate() || reader.try_chaos_inspection(reader) || !reader.try_chaos_inspection(first))
		errors += "quick inspection permissions"
	var/weakref/person = weakref(first.mind)
	if(reader.mind.next_chaos_inspection != world.time + 1 MINUTE || reader.mind.chaos_inspection_times?[person] != world.time + 60 MINUTES || reader.next_thorough_inspection)
		errors += "incorrect deadlines"
	if(reader.try_chaos_inspection(second))
		errors += "second person inside one minute"
	reader.mind.next_chaos_inspection = world.time
	if(reader.try_chaos_inspection(first) || !reader.try_chaos_inspection(second))
		errors += "repeat or new person at one minute"
	reader.mind.next_chaos_inspection = world.time
	LAZYSET(reader.mind.chaos_inspection_times, person, world.time)
	if(!reader.try_chaos_inspection(first))
		errors += "repeat at expiry"
	reader.skillset.skill_list[SKILL_WILLPOWER] = SKILL_MASTER
	var/list/expected = list(7, 6, 5, 4, 3, 2, 1, 1)
	for(var/rank = SKILL_UNSKILLED, rank <= SKILL_DEMIGOD, rank++)
		first.skillset.skill_list[SKILL_WILLPOWER] = rank
		var/chance = reader.chaos_inspection_chance(first, FALSE)
		if(chance != expected[rank])
			errors += "rank [rank] quick chance [chance], expected [expected[rank]]"
		var/thorough = reader.chaos_inspection_chance(first, TRUE)
		if(thorough != expected[rank] + 5)
			errors += "rank [rank] thorough chance [thorough], expected [expected[rank] + 5]"
	first.skillset.skill_list[SKILL_WILLPOWER] = SKILL_MASTER + 1 / ATTRIBUTE_PER_RANK
	var/partial = reader.chaos_inspection_chance(first, FALSE)
	if(partial != 2.75)
		errors += "one point stronger [partial], expected 2.75"
	reader.GrantTrait(/singleton/trait/general/exorcist, TRAIT_LEVEL_EXISTS, "test")
	second.lying = TRUE
	if(!reader.ready_for_inspection(second))
		errors += "prone subject rejected"
	second.lying = FALSE
	var/obj/structure/bed/chair/seat = new(site)
	if(!seat.buckle_mob(second) || second.lying || !reader.ready_for_inspection(second))
		errors += "seated subject rejected"
	seat.unbuckle_mob()
	if(reader.ready_for_inspection(second))
		errors += "standing subject accepted"
	qdel(seat)
	first.psi = new(first)
	first.psi.disciplines = list(PSI_BIOMANCY)
	first.psi.set_grade(PSI_RANK_DELTA)
	first.psi.suppressed = TRUE
	if(first.try_chaos_inspection(second))
		errors += "suppressed Psyker"
	first.psi.suppressed = FALSE
	if(!first.try_chaos_inspection(second) || first.can_officiate())
		errors += "independent Psyker inspection"
	for(var/mob/living/carbon/human/H in list(reader, first, second))
		qdel(H.mind)
		qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Inspections matched.")
	return TRUE

/datum/unit_test/daemon/exorcism
	name = "Exorcist - capture and death during the rite"

/datum/unit_test/daemon/exorcism/start_test()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/leader = new(site, SPECIES_HUMAN)
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/mob/living/simple_animal/borer/D = bind_host(H)
	var/datum/mind/original = H.mind
	var/datum/mind/visitor = D.mind
	var/obj/item/soul_urn/U = new(leader)
	var/capture = D.start_borrow() && H.exorcise_daemon() && H.mind == original && !H.get_daemon() && U.voice && visitor.current == U.voice && nearest_soul_urn(site) != U
	qdel(U)
	qdel(H)
	qdel(original)
	qdel(visitor)
	H = new(site, SPECIES_HUMAN)
	D = bind_host(H)
	original = H.mind
	visitor = D.mind
	leader.mind = new("officiant_test")
	leader.mind.current = leader
	leader.GrantTrait(/singleton/trait/general/exorcist, TRAIT_LEVEL_EXISTS, "test")
	var/datum/exorcism/rite = new(leader, H, D)
	H.death()
	var/claimed = !H.exorcism && H.stat == CONSCIOUS && H.mind == visitor && H.displaced_mind && original.current == H.displaced_mind && H.HasTrait(/singleton/trait/daemon_host) && H.health == H.maxhealth * 0.5
	qdel(rite)
	qdel(H)
	qdel(original)
	qdel(visitor)
	qdel(leader.mind)
	qdel(leader)
	if(!capture || !claimed)
		fail("Captured [capture], manifested at half health [claimed].")
	else
		pass("Capture and lethal injury verified.")
	return TRUE

/datum/unit_test/daemon/sanctity
	name = "Exorcist - room preparation and medical support"

/datum/unit_test/daemon/sanctity/start_test()
	var/turf/site = get_safe_turf()
	var/list/preparations = list()
	for(var/i = 1 to 8)
		var/obj/item/paper/P = new(site)
		P.info = "Holy Emperor, guard our souls."
		P.blessed_text = P.info
		preparations += P
	var/capped = sanctity_at(site) == 7
	for(var/i = 1 to 6)
		var/obj/item/flame/candle/C = new(site)
		C.blessed = TRUE
		preparations += C
	capped = capped && sanctity_at(site) == 13
	var/obj/item/paper/extra = preparations[8]
	extra.info = ""
	var/obj/item/flame/candle/seventh = new(site)
	seventh.blessed = TRUE
	preparations += seventh
	capped = capped && sanctity_at(site) == 14
	for(var/obj/item/paper/P in preparations)
		P.info = ""
	var/obj/item/flame/candle/eighth = new(site)
	eighth.blessed = TRUE
	preparations += eighth
	capped = capped && sanctity_at(site) == 7
	var/was_holy = site.holy
	var/was_sprinkled = site.consecrated_floor
	site.holy = TRUE
	site.consecrated_floor = TRUE
	capped = capped && sanctity_at(site) == 14
	site.holy = was_holy
	site.consecrated_floor = was_sprinkled
	for(var/obj/item/I in preparations)
		qdel(I)
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	H.skillset.skill_list[SKILL_VIGOR] = SKILL_EXPERIENCED
	H.chem_effects[CE_STABLE] = 1
	for(var/i = 1 to 4)
		H.exorcism_injury()
	var/treated = H.stat != DEAD && H.health > 0 && H.health < H.maxhealth * 0.5
	H.chem_effects.Cut()
	H.setBrainLoss(0)
	for(var/i = 1 to 4)
		H.exorcism_injury()
	var/lethal = H.stat == DEAD
	qdel(H)
	if(!capped || !treated || !lethal)
		fail("Room [capped], stabilised [treated], untreated [lethal].")
	else
		pass("Edited prayers lost their blessing.")
	return TRUE

/datum/unit_test/daemon/breviary
	name = "Exorcist - fleet breviary"

/datum/unit_test/daemon/breviary/start_test()
	var/mob/living/carbon/human/H = new(get_safe_turf(), SPECIES_HUMAN)
	H.equip_to_slot(new /obj/item/storage/backpack(H), slot_back)
	H.issue_exorcist_kit()
	var/obj/item/paper_bundle/office_of_the_second_voice/book = locate() in H.back
	var/intact = length(book?.pages) == 7 && book.page == 1
	if(intact)
		var/obj/item/paper/office = book.pages[4]
		intact = findtext(office.info, "seven blessed candles") && findtext(office.info, "holy water")
		for(var/obj/item/paper/leaf in book.pages)
			if(leaf.loc != book || !leaf.readable || !leaf.show_info(H) || leaf.language != global.all_languages[LANGUAGE_LOW_GOTHIC] || leaf.blessed_text)
				intact = FALSE
	qdel(H)
	if(!intact)
		fail("The exorcist kit did not contain the seven readable leaves with the vigil on leaf IV.")
	else
		pass("Seven unblessed leaves in order.")
	return TRUE

/datum/unit_test/daemon/telepathy
	name = "Daemon - telepathy, possession and captivity"

/datum/unit_test/daemon/telepathy/start_test()
	var/turf/site = get_safe_turf()
	var/mob/living/carbon/human/H = new(site, SPECIES_HUMAN)
	var/mob/living/simple_animal/borer/D = bind_host(H)
	var/datum/mind/original = H.mind
	var/datum/mind/visitor = D.mind
	var/list/faithful = list()
	for(var/datum/antagonist/patron in list(GLOB.bloodpact, GLOB.tzeentch_cult, GLOB.nurgle_cult, GLOB.slaanesh_cult))
		var/mob/living/carbon/human/member = new(site, SPECIES_HUMAN)
		member.mind = new("faithful_test")
		member.mind.current = member
		member.mind.chaos_oath = new
		member.mind.chaos_oath.patron = patron
		patron.current_antagonists += member.mind
		faithful += member
	var/list/audience = daemon_cult_listeners()
	var/broadcast = length(faithful) == 4 && !length(faithful - audience) && !(H in audience)
	var/mob/living/carbon/human/target = faithful[1]
	var/datum/chaos_oath/oath = target.mind.chaos_oath
	target.mind.chaos_oath = null
	broadcast = broadcast && !(target in daemon_cult_listeners())
	var/private_speech = D.can_send_daemon_thought(H, target) && !D.can_send_daemon_thought(H, H) && !H.daemon_voice_body()
	target.mind.chaos_oath = oath
	D.contest_active = TRUE
	private_speech = private_speech && !D.can_send_daemon_thought(H, target)
	D.contest_active = FALSE
	var/loan = D.start_borrow() && H.can_send_daemon_thought(H, target) && !D.daemon_voice_body() && !H.can_enter_warp()
	D.release_host_control()
	loan = loan && !H.daemon_voice_body() && !(/mob/living/proc/daemon_telepathy in H.verbs) && D.daemon_voice_body() == H
	var/obj/item/soul_urn/U = new(site)
	var/captive = U.bind_daemon(D) && !U.voice.daemon_voice_body() && !U.voice.can_send_daemon_thought(H, target) && !(/mob/living/proc/daemon_telepathy in U.voice.verbs)
	for(var/mob/living/carbon/human/member in faithful)
		member.mind.chaos_oath.patron.current_antagonists -= member.mind
		qdel(member.mind.chaos_oath)
		qdel(member.mind)
		qdel(member)
	qdel(U)
	qdel(H)
	qdel(original)
	qdel(visitor)
	if(!broadcast || !private_speech || !loan || !captive)
		fail("Cults [broadcast], private [private_speech], loan [loan], captivity [captive].")
	else
		pass("Checked all four cults.")
	return TRUE

/datum/unit_test/daemon/warp_travel
	name = "Daemon - Warp Step and Warp Return"

/datum/unit_test/daemon/warp_travel/start_test()
	var/turf/start = get_safe_turf()
	var/mob/living/carbon/human/H = new(start, SPECIES_HUMAN)
	H.RevokeTrait(/singleton/trait/general/blank, "birth")
	var/turf/destination
	for(var/turf/simulated/floor/T in oview(2, H))
		if(!T.holy && !is_blocked_turf(T) && !(locate(/mob/living) in T))
			destination = T
			break
	if(!destination)
		qdel(H)
		fail("No adjacent floor available for Warp Step.")
		return TRUE
	var/limited = !H.travel_warp(destination, FALSE) && H.manifest_daemon_host() && H.daemon_voice_body() == H
	destination.holy = TRUE
	limited = limited && !H.travel_warp(destination, FALSE)
	destination.holy = FALSE
	var/obj/structure/closet/blocker = new(destination)
	limited = limited && !H.travel_warp(destination, FALSE)
	qdel(blocker)
	H.daemon_warp_mark = start
	var/stepped = H.travel_warp(destination, FALSE) && H.loc == destination && !H.travel_warp(start, FALSE)
	for(var/turf/simulated/floor/T in range(12, start))
		if(get_dist(start, T) > 7 && !T.holy && !is_blocked_turf(T) && !(locate(/mob/living) in T))
			H.forceMove(T)
			break
	H.daemon_step_ready = 0
	limited = limited && get_dist(H, start) > 7 && !H.travel_warp(start, FALSE) && !H.travel_warp(destination, TRUE)
	var/returned = H.travel_warp(start, TRUE) && H.loc == start && H.daemon_return_ready > world.time
	qdel(H)
	if(!limited || !stepped || !returned)
		fail("Restricted [limited], step [stepped], return [returned].")
	else
		pass("Warp cooldowns stayed separate.")
	return TRUE

/datum/unit_test/daemon/purity_seal
	name = "Ecclesiarchy purity seals"

/datum/unit_test/daemon/purity_seal/start_test()
	var/turf/T = get_safe_turf()
	var/mob/living/carbon/human/H = new(T, SPECIES_HUMAN)
	var/obj/item/purity_seal/S = new(T)
	var/obj/item/material/knife/combat/K = new(T)
	var/obj/item/material/knife/table/J = new(T)
	var/obj/item/clothing/under/guard/uniform/sisterofbattle/repentia/U = new(T)
	var/list/errors = list()
	if(!K.accepts_blessing() || J.accepts_blessing() || !U.accepts_blessing())
		errors += "Eligibility combat [K.accepts_blessing()], table [J.accepts_blessing()], wrappings [U.accepts_blessing()]"
	S.inscription = "Consecration"
	var/charges = S.seal_charges
	H.put_in_active_hand(S)
	S.use_before(K, H)
	if(!(charges in list(5, 6)) || K.seal_charges != charges || K.active_blessing() != "Consecration")
		errors += "Seal had [charges] uses, blade had [K.seal_charges] and [K.active_blessing()]"
	if(!QDELETED(S))
		qdel(S)
	qdel(K)
	qdel(J)
	qdel(U)
	qdel(H)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Checked.")
	return TRUE

/datum/unit_test/daemon/holy_water
	name = "Ecclesiarchy holy water"

/datum/unit_test/daemon/holy_water/start_test()
	var/turf/T = get_safe_turf()
	var/list/errors = list()
	var/mob/living/simple_animal/hostile/plague_zombie/Z = new(T)
	var/mob/living/carbon/human/daemon_host/H = new(T)
	var/mob/living/carbon/human/A = new(T, SPECIES_HUMAN)
	var/datum/reagents/R = new(100, GLOB.temp_reagents_holder)
	R.add_reagent(/datum/reagent/water/holywater, 50)
	var/before = Z.health
	R.trans_to(Z, 1)
	if(Z.health != before || Z.next_holy_water)
		errors += "One unit triggered a burn"
	R.trans_to(Z, 5)
	R.trans_to(Z, 5)
	if(before - Z.health != 15)
		errors += "Zombie lost [before - Z.health] health during cooldown"
	R.trans_to(H, 6)
	if(!H.getFireLoss())
		errors += "Host took no burn"
	R.trans_to(A, 6)
	if(A.getFireLoss() || A.next_holy_water)
		errors += "Unpossessed human reacted"
	var/mob/living/simple_animal/borer/D = bind_host(A)
	R.trans_to(A, 6)
	if(A.getFireLoss() || D.absolution_until <= world.time)
		errors += "Possessed human took [A.getFireLoss()] burn with [D.absolution_until - world.time] ticks of disruption"
	qdel(R)
	qdel(D)
	qdel(A)
	qdel(H)
	qdel(Z)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Checked.")
	return TRUE

/datum/unit_test/daemon/incense
	name = "Ecclesiarchy incense and wards"

/datum/unit_test/daemon/incense/start_test()
	var/turf/T = get_safe_turf()
	var/list/errors = list()
	var/mob/living/carbon/human/H = new(T, SPECIES_HUMAN)
	H.RevokeTrait(/singleton/trait/general/blank, "birth")
	var/obj/machinery/chemical_dispenser/full/M = new(T)
	var/obj/item/reagent_containers/glass/beaker/B = new(M)
	M.container = B
	M.biofuel = 1000
	var/obj/item/melee/whip/censer/C = new(T)
	for(var/kind in GLOB.incense_recipes)
		var/obj/item/flame/candle/scented/incense/I = new(T)
		H.put_in_active_hand(I)
		var/list/recipe = GLOB.incense_recipes[kind]
		B.reagents.clear_reagents()
		M.set_stat(MACHINE_STAT_NOPOWER, FALSE)
		for(var/datum/reagent/R as anything in recipe)
			M.synthesise(initial(R.name), recipe[R])
		M.use_tool(I, H)
		if(I.recipe != kind || I.prepared || B.reagents.total_volume)
			errors += "[kind] infusion left [B.reagents.total_volume] units"
		I.consecrate()
		C.use_tool(I, H)
		C.ignite_cone()
		if(!incense_near(H, kind) || I.wax != GLOB.incense_minutes[kind] * 1 MINUTE)
			errors += "[kind] failed to burn"
		var/bonus = (kind == "Consecrated" || kind == "Banishment") ? 1.15 : 1
		if(C.daemon_strike() != bonus)
			errors += "[kind] gave [C.daemon_strike()] melee multiplier"
		C.rite_mark = "Pentagrammatic"
		C.seal_charges = 1
		if(C.daemon_strike() != 1.35 || C.seal_charges)
			errors += "[kind] stacked with or ignored the seal"
		C.attack_self(H)
		if(C.daemon_strike() != 1)
			errors += "[kind] retained its bonus after extinguishing"
		C.attack_self(H)
		if(C.cone || (C in GLOB.burning_censers))
			errors += "[kind] remained active"
		qdel(I)
	var/obj/item/clothing/head/helmet/sisterofbattle/repentia/hood = new(T)
	H.equip_to_slot(hood, slot_head)
	hood.rite_mark = "Hexagrammatic"
	hood.seal_charges = 1
	if(warp_interference(null, H) != 25 || warp_interference(H, null) || warp_interference(null, H, TRUE))
		errors += "Personal ward affected the wrong power"
	hood.wear_seal()
	if(warp_interference(null, H))
		errors += "Spent seal remained active"
	qdel(hood)
	qdel(H)
	qdel(C)
	qdel(B)
	qdel(M)
	if(length(errors))
		fail(jointext(errors, "; "))
	else
		pass("Incense and wards checked.")
	return TRUE
