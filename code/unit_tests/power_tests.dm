/datum/unit_test/roundstart_cable_connectivity
	name = "POWER: Roundstart Cables that are Connected Share Powernets"

/datum/unit_test/roundstart_cable_connectivity/proc/find_connected_neighbours(obj/structure/cable/C)
	. = list()
	if(C.d1 != 0)
		. += get_connected_neighbours(C, C.d1)
	if(C.d2 != 0)
		. += get_connected_neighbours(C, C.d2)

/datum/unit_test/roundstart_cable_connectivity/proc/get_connected_neighbours(obj/structure/cable/self, dir)
	var/turf/T = get_step(get_turf(self), dir)
	var/reverse = GLOB.reverse_dir[dir]

	. = list() //can have multiple connected neighbours for a dir, e.g. Y-junctions
	for(var/obj/structure/cable/other in T)
		if(other.d1 == reverse || other.d2 == reverse)
			. += other

/datum/unit_test/roundstart_cable_connectivity/start_test()
	var/failed = 0
	var/list/found_cables = list()

	//there is a cable list, but for testing purposes we search every cable in the world
	for(var/obj/structure/cable/C in world)
		if(C in found_cables)
			continue
		var/list/to_search = list(C)
		var/list/searched = list()
		while(length(to_search))
			var/obj/structure/cable/next = to_search[length(to_search)]
			LIST_DEC(to_search)
			searched += next
			for(var/obj/structure/cable/other in get_connected_neighbours(next))
				if(other in searched)
					continue
				if(next.powernet != other.powernet)
					fail("Cable at ([next.x], [next.y], [next.z]) did not share powernet with connected neighbour at ([other.x], [other.y], [other.z])")
					failed++
				to_search += other

		found_cables += searched

	if(failed)
		fail("Found [failed] bad cables.")
	else
		pass("All connected roundstart cables have matching powernets.")

	return 1


/datum/unit_test/areas_apc_uniqueness
	name = "POWER: Each area should have at most one APC."

/datum/unit_test/areas_apc_uniqueness/start_test()
	var/failure = ""
	for(var/area/A in world)
		var/obj/machinery/power/apc/found_apc = null
		for(var/obj/machinery/power/apc/APC in A)
			if(!found_apc)
				found_apc = APC
				continue
			if(failure)
				failure = "[failure]\n"
			failure = "[failure]Duplicated APCs in area: [A.name]. #1: [log_info_line(found_apc)]  #2: [log_info_line(APC)]"

	if(failure)
		fail(failure)
	else
		pass("No areas with duplicated APCs have been found.")
	return 1

/datum/unit_test/area_power_tally_accuracy
	name = "POWER: All areas must have accurate power use values."

/datum/unit_test/area_power_tally_accuracy/start_test()
	var/failed = FALSE
	var/list/channel_names = list("equip", "light", "environ")
	for(var/area/A in world)
		var/list/old_values = list(A.used_equip, A.used_light, A.used_environ)
		A.retally_power()
		var/list/new_values = list(A.used_equip, A.used_light, A.used_environ)
		for(var/i in 1 to length(old_values))
			if(abs(old_values[i] - new_values[i]) > 1) // Round because there can in fact be roundoff error here apparently.
				failed = TRUE
				log_bad("The area [A.name] had improper power use values on the [channel_names[i]] channel: was [old_values[i]] but should be [new_values[i]].")

	if(failed)
		fail("At least one area had improper power use values")
	else
		pass("All areas had accurate power use values.")
	return 1


/datum/unit_test/tau_fields
	name = "POWER: Tau drone and gravitic sheath"

/datum/unit_test/tau_fields/start_test()
	var/list/errors = list()
	var/turf/site = get_safe_turf()
	var/obj/machinery/power/shield_generator/ship/tau/projector = new(site)
	if(projector.running != SHIELD_SPINNING_UP)
		errors += "Projector started in state [projector.running]"
	projector.running = SHIELD_RUNNING
	projector.forceMove(get_step(site, NORTH))
	if(projector.running != SHIELD_SPINNING_UP || !projector.spinup_counter)
		errors += "Projector failed to restart after relocation"
	projector.set_idle(TRUE)
	projector.forceMove(site)
	if(projector.running != SHIELD_IDLE)
		errors += "Idle projector restarted"
	qdel(projector)

	var/mob/living/carbon/human/wearer = new(site, SPECIES_TAU)
	var/obj/item/device/personal_shield/mv4/drone = new(site)
	wearer.put_in_active_hand(drone)
	drone.turn_on(wearer)
	var/obj/item/projectile/beam/lasgun/shot = new(site)
	shot.damage = 10
	shot.armor_penetration = 0
	for(var/i = 1 to 3)
		if(!drone.shield || wearer.aura_check(AURA_TYPE_BULLET, shot, BP_CHEST))
			errors += "MV4 missed shot [i]"
	if(drone.shield || drone.power_cell.charge != 750)
		errors += "Unexpected MV4 reserve [drone.power_cell.charge]"
	drone.Process(50)
	shot.damage = 60
	if(!drone.shield || !wearer.aura_check(AURA_TYPE_BULLET, shot, BP_CHEST) || drone.shield)
		errors += "Heavy shot failed to overload MV4"
	var/mob/living/carbon/human/other = new(site, SPECIES_HUMAN)
	other.skillset.skill_list[SKILL_DEVICES] = SKILL_EXPERIENCED
	wearer.drop_from_inventory(drone)
	other.put_in_active_hand(drone)
	drone.Process(50)
	if(drone.shield)
		errors += "MV4 restarted for a new holder"
	other.skillset.skill_list[SKILL_DEVICES] = SKILL_BASIC
	drone.turn_on(other)
	if(drone.shield)
		errors += "Untrained human deployed MV4"
	other.skillset.skill_list[SKILL_DEVICES] = SKILL_EXPERIENCED
	drone.turn_on(other)
	if(!drone.shield)
		errors += "Experienced operator could not restart MV4"
	drone.emp_act(1)
	if(QDELETED(drone) || drone.shield)
		errors += "MV4 failed EMP shutdown"
	qdel(shot)
	qdel(drone)
	qdel(other)
	qdel(wearer)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Fields checked.")
	return TRUE

/datum/unit_test/void_shield
	name = "POWER: Void shield interception and recovery"

/datum/unit_test/void_shield/start_test()
	var/list/errors = list()
	var/turf/T = get_safe_turf()
	var/obj/machinery/power/shield_generator/G = new(T)
	var/datum/powernet/grid = new
	grid.add_machine(G)
	grid.avail = 2 MEGAWATTS
	G.input_cap = 0
	G.running = SHIELD_RUNNING
	G.toggle_flag(MODEFLAG_HYPERKINETIC)
	var/obj/shield/F = new(T, G)
	G.field_segments += F
	G.current_energy = G.max_energy
	var/obj/item/projectile/beam/lasgun/L = new(T)
	if(!F.CanPass(L))
		errors += "kinetic field stopped a beam"
	G.toggle_flag(MODEFLAG_PHOTONIC)
	L.penetrating = 1
	F.bullet_act(L)
	if(F.CanPass(L) || L.penetrating || abs(G.max_energy - G.current_energy - L.damage * ENERGY_PER_HP * 1.25) > 8)
		errors += "lasgun hit left [G.current_energy] J and [L.penetrating] penetration"
	var/after_hit = G.current_energy
	for(var/i in 1 to 2)
		grid.load = 0
		G.Process()
	if(G.current_energy != after_hit || G.power_usage != G.upkeep_power_usage)
		errors += "recharged under fire [G.current_energy - after_hit] J"
	for(var/i in 1 to 2)
		grid.load = 0
		G.Process()
	if(G.shield_stress || G.current_energy != G.max_energy)
		errors += "uncapped draw left [G.shield_stress] stress and [G.current_energy] J"

	var/obj/item/projectile/bolt_change/bolt = new(T)
	bolt.strength = 50
	F.bullet_act(bolt)
	if(G.current_energy >= G.max_energy)
		errors += "Bolt of Change cost no energy"
	qdel(bolt)
	after_hit = G.current_energy
	F.ex_act(EX_ACT_HEAVY)
	if(G.current_energy >= after_hit)
		errors += "heavy blast cost no energy"

	G.toggle_flag(MODEFLAG_MODULATE)
	G.current_energy = G.max_energy
	G.mitigation_max = 80
	for(var/i in 1 to 220)
		grid.load = 0
		G.take_damage(L.damage, SHIELD_DAMTYPE_HEAT, L.armor_penetration)
		if(G.overloaded)
			break
		G.Process()
	if(!G.overloaded)
		errors += "sustained fire left [G.current_energy] J"
	G.toggle_flag(MODEFLAG_MODULATE)
	G.current_energy = G.max_energy
	G.Process()
	G.input_cut = TRUE
	G.current_energy = ENERGY_PER_HP
	G.take_damage(1, SHIELD_DAMTYPE_PHYSICAL)
	for(var/i in 1 to 5)
		G.Process()
	if(!G.overloaded || F.disabled_for != 1 || F.get_explosion_resistance() || !F.CanPass(L))
		errors += "outage left [F.disabled_for] cycles and density [F.density]"
	G.current_energy = G.max_energy * 0.25
	G.Process()
	if(G.overloaded || !F.density || length(G.damaged_segments))
		errors += "field failed to recover at [G.current_energy] J"
	var/obj/machinery/power/shield_generator/ship/dauntless/main = new(T)
	var/obj/machinery/power/shield_generator/ship/raider/raider = new(T)
	if(main.max_energy <= raider.max_energy || raider.max_energy <= G.max_energy || main.charge_limit <= raider.charge_limit)
		errors += "reserves [main.max_energy]/[raider.max_energy]/[G.max_energy] J, coil limits [main.charge_limit]/[raider.charge_limit] W"
	var/obj/shield/hull = new(T, main)
	main.field_segments += hull
	main.current_energy = main.max_energy
	var/obj/item/projectile/heavy_cannon/shell = new(T)
	shell.naval_shot = TRUE
	hull.bullet_act(shell)
	if(main.current_energy >= main.max_energy || main.overloaded || shell.penetrating || main.recharge_delay < 6)
		errors += "cannon left [main.current_energy] J, [shell.penetrating] penetration, [main.recharge_delay] delay"
	qdel(shell)
	qdel(main)
	qdel(raider)
	qdel(L)
	qdel(G)
	if(length(errors))
		fail(english_list(errors))
	else
		pass("Shield restored.")
	return TRUE
