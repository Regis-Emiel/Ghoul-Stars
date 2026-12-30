// Pulse capacity in joules, separate from long-term SMES storage.
/obj/item/stock_parts/smes_coil
	var/shield_capacity = 45000000

/obj/item/stock_parts/smes_coil/weak
	shield_capacity = 30000000

/obj/item/stock_parts/smes_coil/super_io
	shield_capacity = 60000000

/obj/item/stock_parts/smes_coil/super_capacity
	shield_capacity = 90000000

/obj/item/stock_parts/smes_coil/advanced
	shield_capacity = 120000000

/obj/machinery/power/shield_generator
	name = "void shield generator"
	desc = "A heavy-duty shield generator and capacitor, capable of generating energy shields at large distances."
	icon = 'icons/map_project/port/props/stationobjs.dmi'
	icon_state = "relay"
	density = TRUE
	base_type = /obj/machinery/power/shield_generator
	construct_state = /singleton/machine_construction/default/panel_closed
	wires = /datum/wires/shield_generator
	uncreated_component_parts = null
	stat_immune = 0
	machine_name = "void shield generator"
	machine_desc = "A powerful energy projector that uses huge amounts of power to form a large sheath of shielding force around an area."
	var/list/field_segments = list()    // List of all shield segments owned by this generator.
	var/list/damaged_segments = list()  // List of shield segments that have failed and are currently regenerating.
	var/shield_stress = 0        // Tracks the accumulated stress of the shield.
	var/shield_stress_max = 100  // Maximum stress before stuttering or shutdown.
	var/shield_stress_decay = 5  // Stress reduction per process tick during normal operation.
	var/shield_modes = 0                // Enabled shield mode flags
	var/mitigation_em = 0               // Current EM mitigation
	var/mitigation_physical = 0         // Current Physical mitigation
	var/mitigation_heat = 0             // Current Burn mitigation
	var/mitigation_max = 0              // Maximal mitigation reachable with this generator. Set by RefreshParts()
	var/max_energy = 0                  // Maximal stored energy. In joules. Depends on the type of used SMES coil when constructing this generator.
	var/current_energy = 0              // Current stored energy.
	var/field_radius = 1                // Current field radius.
	var/target_radius = 1               // Desired field radius.
	var/running = SHIELD_OFF            // Whether the generator is enabled or not.
	var/input_cap = 1.5 MEGAWATTS // Zero removes the operator limit. Coils still limit charging.
	var/upkeep_power_usage = 0          // Upkeep power usage last tick.
	var/upkeep_multiplier = 1           // Multiplier of upkeep values.
	var/power_usage = 0                 // Total power usage last tick.
	var/overloaded = 0                  // Whether the field has overloaded and shut down to regenerate.
	var/hacked = 0                      // Whether the generator has been hacked by cutting the safety wire.
	var/offline_for = 0                 // The generator will be inoperable for this duration in ticks.
	var/input_cut = 0                   // Whether the input wire is cut.
	var/mode_changes_locked = 0         // Whether the control wire is cut, locking out changes.
	var/ai_control_disabled = 0         // Whether the AI control is disabled.
	var/list/mode_list = null           // A list of shield_mode datums.
	var/recharge_delay = 0
	var/field_revision = 0
	var/reserve_multiplier = 1
	var/charge_multiplier = 1
	var/charge_limit = 0 // Coil throughput in watts, after field upkeep.
	var/vessel_reverse_dir	= EAST		// Reverse dir of our vessel

	var/idle_multiplier   = 1           // Trades off cost vs. spin-up time from idle to running
	var/idle_valid_values = list(1, 2, 5, 10)
	var/spinup_delay      = 20
	var/spinup_counter    = 0

// The ship's capacitor banks stay with the installation, not the removable coils.
/obj/machinery/power/shield_generator/ship
	name = "shipboard void shield generator"
	reserve_multiplier = 2
	input_cap = 1 MEGAWATTS
	field_radius = 50
	target_radius = 50
	shield_modes = MODEFLAG_HULL | MODEFLAG_HYPERKINETIC | MODEFLAG_PHOTONIC

/obj/machinery/power/shield_generator/ship/demeter
	shield_modes = MODEFLAG_HULL | MODEFLAG_MULTIZ | MODEFLAG_HYPERKINETIC | MODEFLAG_PHOTONIC

/obj/machinery/power/shield_generator/ship/raider
	reserve_multiplier = 1.5
	input_cap = 300 KILOWATTS

/obj/machinery/power/shield_generator/ship/dauntless
	name = "Dauntless void shield generator"
	reserve_multiplier = 4
	charge_multiplier = 2
	input_cap = 2 MEGAWATTS
	field_radius = 90
	target_radius = 90
	shield_modes = MODEFLAG_HULL | MODEFLAG_MULTIZ | MODEFLAG_HYPERKINETIC | MODEFLAG_PHOTONIC

/obj/machinery/power/shield_generator/on_update_icon()
	if(running)
		icon_state = "relay"
	else
		icon_state = "relay_off"


/obj/machinery/power/shield_generator/New()
	..()
	connect_to_network()

	mode_list = list()
	for(var/st in subtypesof(/datum/shield_mode))
		var/datum/shield_mode/SM = new st()
		mode_list.Add(SM)
	update_upkeep_multiplier()


// A landing transfers the machinery, but the projected field belongs to the old deck.
/obj/machinery/power/shield_generator/forceMove(atom/destination)
	var/old_loc = loc
	. = ..()
	if(. && old_loc != loc && (running == SHIELD_RUNNING || running == SHIELD_SPINNING_UP))
		set_idle(TRUE)

/obj/machinery/power/shield_generator/Destroy()
	shutdown_field()
	field_segments = null
	damaged_segments = null
	mode_list = null
	. = ..()


/obj/machinery/power/shield_generator/RefreshParts()
	max_energy = 0
	charge_limit = 0
	for(var/obj/item/stock_parts/smes_coil/S in component_parts)
		max_energy += S.shield_capacity * reserve_multiplier
		charge_limit += S.IOCapacity * charge_multiplier
	current_energy = clamp(current_energy, 0, max_energy)

	mitigation_max = min(80, MAX_MITIGATION_BASE + MAX_MITIGATION_RESEARCH * total_component_rating_of_type(/obj/item/stock_parts/capacitor))
	mitigation_em = clamp(mitigation_em, 0, mitigation_max)
	mitigation_physical = clamp(mitigation_physical, 0, mitigation_max)
	mitigation_heat = clamp(mitigation_heat, 0, mitigation_max)
	..()


// Shuts down the shield, removing all shield segments and unlocking generator settings.
/obj/machinery/power/shield_generator/proc/shutdown_field()
	for(var/obj/shield/S in field_segments)
		qdel(S)

	running = SHIELD_OFF
	current_energy = 0
	overloaded = FALSE
	shield_stress = 0
	recharge_delay = 0
	mitigation_em = 0
	mitigation_physical = 0
	mitigation_heat = 0
	update_icon()


// Generates the field objects. Deletes existing field, if applicable.
/obj/machinery/power/shield_generator/proc/regenerate_field()
	var/revision = ++field_revision
	if(length(field_segments))
		for(var/obj/shield/S in field_segments)
			qdel(S)

	// The generator is not turned on, so don't generate any new tiles.
	if(!running)
		return

	var/list/shielded_turfs

	if(check_flag(MODEFLAG_HULL))
		shielded_turfs = fieldtype_hull()
	else
		shielded_turfs = fieldtype_square()

	// The background hull scan can outlast a landing or a mode change.
	if(running != SHIELD_RUNNING || revision != field_revision || QDELETED(src))
		return

	// Rotate shield's animation relative to located ship
	if(GLOB.using_map.use_overmap)
		var/obj/overmap/visitable/ship/sector = map_sectors["[src.z]"]
		if(sector && istype(sector))
			if(!sector.check_ownership(src))
				for(var/obj/overmap/visitable/ship/candidate in sector)
					if(candidate.check_ownership(src))
						sector = candidate
			vessel_reverse_dir = GLOB.reverse_dir[sector.fore_dir]

	for(var/turf/T in shielded_turfs)
		var/obj/shield/S = new(T, src)
		if(overloaded)
			S.fail(1)
		else
			S.flags_updated()
		field_segments += S
		S.set_dir(vessel_reverse_dir)
	update_icon()


// Recalculates and updates the upkeep multiplier
/obj/machinery/power/shield_generator/proc/update_upkeep_multiplier()
	var/new_upkeep = 1.0
	for(var/datum/shield_mode/SM in mode_list)
		if(check_flag(SM.mode_flag))
			new_upkeep *= SM.multiplier

	upkeep_multiplier = new_upkeep


/obj/machinery/power/shield_generator/Process()
	upkeep_power_usage = 0
	power_usage = 0

	if(offline_for)
		offline_for = max(0, offline_for - 1)
	// We're turned off.
	if(running == SHIELD_OFF)
		return

	if(running == SHIELD_DISCHARGING)
		current_energy -= SHIELD_SHUTDOWN_DISPERSION_RATE
		if(current_energy <= 0)
			shutdown_field()
		return

	if(target_radius != field_radius && running >= SHIELD_IDLE)
		field_radius += (target_radius > field_radius) ? 1 : -1
	else if(running == SHIELD_SPINNING_UP)
		spinup_counter--
		if(spinup_counter <= 0)
			running = SHIELD_RUNNING
			regenerate_field()

	mitigation_em = clamp(mitigation_em - MITIGATION_LOSS_PASSIVE, 0, mitigation_max)
	mitigation_heat = clamp(mitigation_heat - MITIGATION_LOSS_PASSIVE, 0, mitigation_max)
	mitigation_physical = clamp(mitigation_physical - MITIGATION_LOSS_PASSIVE, 0, mitigation_max)

	if(running == SHIELD_RUNNING)
		upkeep_power_usage = round((length(field_segments) - length(damaged_segments)) * ENERGY_UPKEEP_PER_TILE * upkeep_multiplier)
	else
		upkeep_power_usage = round(ENERGY_UPKEEP_IDLE * idle_multiplier * field_radius * 8 * upkeep_multiplier)

	// The grid supplies watts. Only the surplus after upkeep can charge the coils.
	if(powernet && !input_cut)
		var/demand = upkeep_power_usage
		if(!recharge_delay)
			demand += min(charge_limit, (max_energy - current_energy) / MACHINERY_TICKRATE)
		power_usage = draw_power(input_cap ? min(input_cap, demand) : demand)
	if(recharge_delay)
		recharge_delay--
	current_energy = clamp(current_energy + (power_usage - upkeep_power_usage) * MACHINERY_TICKRATE, 0, max_energy)

	shield_stress = max(shield_stress - shield_stress_decay, 0)
	if(running == SHIELD_RUNNING && power_usage < upkeep_power_usage)
		shield_stress += 10 * (1 - power_usage / upkeep_power_usage)
	if(shield_stress >= shield_stress_max)
		offline_for = SHIELD_OVERLOAD_TIME
		shutdown_field()
		return
	if(!current_energy)
		energy_failure()
		return
	if(overloaded)
		if(current_energy < max_energy * 0.25)
			return
		overloaded = FALSE

	for(var/obj/shield/S in damaged_segments)
		S.regenerate()
	if(running == SHIELD_RUNNING && shield_stress >= shield_stress_max * 0.75 && prob(10))
		// Stutter without destroying and rebuilding a ship-sized field.
		for(var/obj/shield/S in field_segments)
			S.fail(1)

/obj/machinery/power/shield_generator/components_are_accessible(path)
	return !running && ..()

/obj/machinery/power/shield_generator/cannot_transition_to(state_path)
	if(running)
		return SPAN_NOTICE("Turn off \the [src] first!")
	if(offline_for)
		return SPAN_NOTICE("Wait until \the [src] cools down from emergency shutdown first!")
	return ..()

/obj/machinery/power/shield_generator/use_tool(obj/item/O, mob/living/user, list/click_params)
	if(panel_open && (isMultitool(O) || isWirecutter(O)))
		attack_hand(user)
		return TRUE
	return ..()

/obj/machinery/power/shield_generator/proc/energy_failure()
	current_energy = 0
	if(overloaded)
		return
	overloaded = TRUE
	recharge_delay = 0
	for(var/obj/shield/S in field_segments)
		S.fail(1)

/obj/machinery/power/shield_generator/proc/set_idle(new_state)
	if(new_state)
		if(running == SHIELD_IDLE)
			return
		running = SHIELD_IDLE
		for(var/obj/shield/S in field_segments)
			qdel(S)
	else
		if(running != SHIELD_IDLE)
			return
		running = SHIELD_SPINNING_UP
		spinup_counter = round(spinup_delay / idle_multiplier)

/obj/machinery/power/shield_generator/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null, force_open = 1)
	var/data[0]

	data["running"] = running
	data["modes"] = get_flag_descriptions()
	data["overloaded"] = overloaded
	data["mitigation_max"] = mitigation_max
	data["mitigation_physical"] = round(mitigation_physical, 0.1)
	data["mitigation_em"] = round(mitigation_em, 0.1)
	data["mitigation_heat"] = round(mitigation_heat, 0.1)
	data["field_integrity"] = field_integrity()
	data["stress"] = round(shield_stress * 100 / shield_stress_max)
	data["max_energy"] = round(max_energy / 1000000, 0.1)
	data["current_energy"] = round(current_energy / 1000000, 0.1)
	data["percentage_energy"] = max_energy ? round(data["current_energy"] / data["max_energy"] * 100) : 0
	data["total_segments"] = field_segments ? length(field_segments) : 0
	data["functional_segments"] = damaged_segments ? data["total_segments"] - length(damaged_segments) : data["total_segments"]
	data["field_radius"] = field_radius
	data["target_radius"] = target_radius
	data["input_cap_kw"] = round(input_cap / 1000)
	data["upkeep_power_usage"] = round(upkeep_power_usage / 1000, 0.1)
	data["power_usage"] = round(power_usage / 1000)
	data["hacked"] = hacked
	data["offline_for"] = offline_for * MACHINERY_TICKRATE
	data["idle_multiplier"] = idle_multiplier
	data["idle_valid_values"] = idle_valid_values

	ui = SSnano.try_update_ui(user, src, ui_key, ui, data, force_open)
	if (!ui)
		ui = new(user, src, ui_key, "shieldgen.tmpl", src.name, 500, 800)
		ui.set_initial_data(data)
		ui.open()
		ui.set_auto_update(1)


/obj/machinery/power/shield_generator/interface_interact(mob/user)
	ui_interact(user)
	return TRUE

/obj/machinery/power/shield_generator/CanUseTopic(mob/user)
	if (panel_open)
		return STATUS_CLOSE
	if(issilicon(user) && !Adjacent(user) && ai_control_disabled)
		return STATUS_UPDATE
	return ..()

/obj/machinery/power/shield_generator/OnTopic(user, href_list, datum/topic_state/state)
	if(href_list["begin_shutdown"])
		if(running < SHIELD_RUNNING)
			return
		var/alert = alert(user, "Are you sure you wish to do this? It will drain the power inside the internal storage rapidly.", "Are you sure?", "Compliance", "No")
		if(!CanInteract(user, state))
			return
		if(running < SHIELD_RUNNING)
			return
		if(alert == "Compliance")
			set_idle(TRUE) // do this first to clear the field
			running = SHIELD_DISCHARGING
		return TOPIC_REFRESH

	if(href_list["start_generator"])
		if(offline_for || running != SHIELD_OFF || !max_energy)
			return
		set_idle(TRUE)
		return TOPIC_REFRESH

	if(href_list["toggle_idle"])
		if(running < SHIELD_RUNNING)
			return TOPIC_HANDLED
		set_idle(text2num(href_list["toggle_idle"]))
		return TOPIC_REFRESH

	// Instantly drops the shield, but causes a cooldown before it may be started again. Also carries a risk of EMP at high charge.
	if(href_list["emergency_shutdown"])
		if(!running)
			return TOPIC_HANDLED

		var/choice = input(user, "Are you sure that you want to initiate an emergency shield shutdown? This will instantly drop the shield, and may result in unstable release of stored electromagnetic energy. Proceed at your own risk.") in list("Compliance", "No")
		if((choice != "Compliance") || !running)
			return TOPIC_HANDLED

		// If the shield would take 5 minutes to disperse and shut down using regular methods, it will take x1.5 (7 minutes and 30 seconds) of this time to cool down after emergency shutdown
		offline_for = round(current_energy / (SHIELD_SHUTDOWN_DISPERSION_RATE / 1.5))
		var/old_energy = current_energy
		shutdown_field()
		log_and_message_admins("has triggered \the [src]'s emergency shutdown!", user)
		spawn()
			empulse(src, old_energy / 60000000, old_energy / 32000000, 1) // If shields are charged at 450 MJ, the EMP will be 7.5, 14.0625. 90 MJ, 1.5, 2.8125
		old_energy = 0

		return TOPIC_REFRESH

	if(mode_changes_locked)
		return TOPIC_REFRESH

	if(href_list["set_range"])
		var/new_range = input(user, "Enter new field range (1-[world.maxx]). Leave blank to cancel.", "Field Radius Control", field_radius) as num
		if(!new_range)
			return TOPIC_HANDLED
		target_radius = clamp(round(new_range), 1, world.maxx)
		return TOPIC_REFRESH

	if(href_list["set_input_cap"])
		var/new_cap = round(input(user, "Enter new input cap (in kW). Enter 0 or nothing to disable input cap.", "Generator Power Control", round(input_cap / 1000)) as num)
		input_cap = max(0, new_cap) * 1000
		return TOPIC_REFRESH

	if(href_list["toggle_mode"])
		// Toggling hacked-only modes requires the hacked var to be set to 1
		if((text2num(href_list["toggle_mode"]) & (MODEFLAG_BYPASS | MODEFLAG_OVERCHARGE)) && !hacked)
			return TOPIC_HANDLED

		toggle_flag(text2num(href_list["toggle_mode"]))
		return TOPIC_REFRESH

	if(href_list["switch_idle"])
		if(running == SHIELD_SPINNING_UP)
			return TOPIC_REFRESH
		var/new_idle = text2num(href_list["switch_idle"])
		if(new_idle in idle_valid_values)
			idle_multiplier = new_idle
		return TOPIC_REFRESH

/obj/machinery/power/shield_generator/proc/field_integrity()
	if(max_energy && !overloaded)
		return round(CLAMP01(current_energy / (max_energy * 0.5)) * 100)
	return 0


// Takes specific amount of damage
/obj/machinery/power/shield_generator/proc/take_damage(damage, shield_damtype, penetration = 0)
	if(overloaded || damage <= 0 || !max_energy)
		return SHIELD_ABSORBED
	recharge_delay = max(recharge_delay, 2)
	var/energy_to_use = damage * ENERGY_PER_HP * shield_ap_multiplier(penetration)
	if(check_flag(MODEFLAG_MODULATE))
		mitigation_em -= MITIGATION_HIT_LOSS
		mitigation_heat -= MITIGATION_HIT_LOSS
		mitigation_physical -= MITIGATION_HIT_LOSS

		switch(shield_damtype)
			if(SHIELD_DAMTYPE_PHYSICAL)
				mitigation_physical = min(mitigation_max, mitigation_physical + MITIGATION_HIT_LOSS + MITIGATION_HIT_GAIN)
				energy_to_use *= 1 - (mitigation_physical / 100)
			if(SHIELD_DAMTYPE_EM)
				mitigation_em = min(mitigation_max, mitigation_em + MITIGATION_HIT_LOSS + MITIGATION_HIT_GAIN)
				energy_to_use *= 1 - (mitigation_em / 100)
			if(SHIELD_DAMTYPE_HEAT)
				mitigation_heat = min(mitigation_max, mitigation_heat + MITIGATION_HIT_LOSS + MITIGATION_HIT_GAIN)
				energy_to_use *= 1 - (mitigation_heat / 100)

		mitigation_em = clamp(mitigation_em, 0, mitigation_max)
		mitigation_heat = clamp(mitigation_heat, 0, mitigation_max)
		mitigation_physical = clamp(mitigation_physical, 0, mitigation_max)

	shield_stress += shield_stress_max * 0.75 * min(current_energy, energy_to_use) / max_energy
	current_energy -= energy_to_use
	if(current_energy <= 0)
		energy_failure()
		return SHIELD_BREACHED_FAILURE

	var/breachChance = field_integrity() + rand(0, 100)
	if(breachChance <= CRITICAL_BREACH_THRESHOLD)
		return SHIELD_BREACHED_CRITICAL
	else if(breachChance <= MAJOR_BREACH_THRESHOLD)
		return SHIELD_BREACHED_MAJOR
	else if(breachChance <= MINOR_BREACH_THRESHOLD)
		return SHIELD_BREACHED_MINOR
	return SHIELD_ABSORBED


// Checks whether specific flags are enabled
/obj/machinery/power/shield_generator/proc/check_flag(flag)
	return (shield_modes & flag)


/obj/machinery/power/shield_generator/proc/toggle_flag(flag)
	shield_modes ^= flag
	update_upkeep_multiplier()
	for(var/obj/shield/S in field_segments)
		S.flags_updated()

	if((flag & (MODEFLAG_HULL|MODEFLAG_MULTIZ)) && (running == SHIELD_RUNNING))
		regenerate_field()

	if(flag & MODEFLAG_MODULATE)
		mitigation_em = 0
		mitigation_physical = 0
		mitigation_heat = 0


/obj/machinery/power/shield_generator/proc/get_flag_descriptions()
	var/list/all_flags = list()
	for(var/datum/shield_mode/SM in mode_list)
		if(SM.hacked_only && !hacked)
			continue
		all_flags.Add(list(list(
			"name" = SM.mode_name,
			"desc" = SM.mode_desc,
			"flag" = SM.mode_flag,
			"status" = check_flag(SM.mode_flag),
			"hacked" = SM.hacked_only,
			"multiplier" = SM.multiplier
		)))
	return all_flags


// These two procs determine tiles that should be shielded given the field range. They are quite CPU intensive and may trigger BYOND infinite loop checks, therefore they are set
// as background procs to prevent locking up the server. They are only called when the field is generated, or when hull mode is toggled on/off.
/obj/machinery/power/shield_generator/proc/fieldtype_square()
	set background = 1
	var/list/out = list()
	var/list/base_turfs = get_base_turfs()

	for(var/turf/gen_turf in base_turfs)
		var/turf/T
		for (var/x_offset = -field_radius; x_offset <= field_radius; x_offset++)
			T = locate(gen_turf.x + x_offset, gen_turf.y - field_radius, gen_turf.z)
			if(T)
				out += T
			T = locate(gen_turf.x + x_offset, gen_turf.y + field_radius, gen_turf.z)
			if(T)
				out += T

		for (var/y_offset = -field_radius+1; y_offset < field_radius; y_offset++)
			T = locate(gen_turf.x - field_radius, gen_turf.y + y_offset, gen_turf.z)
			if(T)
				out += T
			T = locate(gen_turf.x + field_radius, gen_turf.y + y_offset, gen_turf.z)
			if(T)
				out += T
	return out


/obj/machinery/power/shield_generator/proc/hull_areas()
	return null

/obj/machinery/power/shield_generator/ship/hull_areas()
	var/area/home = get_area(src)
	if(!(home in SSshuttle.shuttle_areas))
		return
	for(var/id in SSshuttle.shuttles)
		var/datum/shuttle/vessel = SSshuttle.shuttles[id]
		if(home in vessel.shuttle_area)
			var/list/areas = vessel.find_childfree_areas()
			if(home in areas)
				return areas

/obj/machinery/power/shield_generator/proc/fieldtype_hull()
	set background = 1
	. = list()
	var/list/base_turfs = get_base_turfs()
	var/list/areas = hull_areas()

	for(var/turf/gen_turf in base_turfs)
		var/area/TA = null // Variable for area checking. Defining it here so memory does not have to be allocated repeatedly.
		for(var/turf/T in trange(field_radius, gen_turf))
			if(areas && !(T.loc in areas))
				continue
			if(istype(T, /turf/space) || istype(T, /turf/simulated/open))
				continue

			// Find adjacent space/shuttle tiles and cover them. Shuttles won't be blocked if shield diffuser is mapped in and turned on.
			for(var/turf/TN in orange(1, T))
				TA = get_area(TN)
				if ((istype(TN, /turf/space) || (istype(TN, /turf/simulated/open) && (istype(TA, /area/space) || TA.area_flags & AREA_FLAG_EXTERNAL))))
					. |= TN
					continue

// Returns a list of turfs from which a field will propagate. If multi-Z mode is enabled, this will return a "column" of turfs above and below the generator.
/obj/machinery/power/shield_generator/proc/get_base_turfs()
	var/list/turfs = list()
	var/turf/T = get_turf(src)

	if(!istype(T))
		return

	turfs.Add(T)

	// Multi-Z mode is disabled
	if(!check_flag(MODEFLAG_MULTIZ))
		return turfs

	while(HasAbove(T.z))
		T = GetAbove(T)
		if(istype(T))
			turfs.Add(T)

	T = get_turf(src)

	while(HasBelow(T.z))
		T = GetBelow(T)
		if(istype(T))
			turfs.Add(T)

	return turfs
