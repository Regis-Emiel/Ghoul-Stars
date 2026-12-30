/datum/psi_complexus/proc/rebuild_power_cache()
	if(rebuild_power_cache)

		melee_powers =         list()
		grab_powers =          list()
		ranged_powers =        list()
		manifestation_powers = list()
		powers_by_faculty =    list()

		for(var/discipline in active_disciplines)
			var/singleton/psionic_faculty/school = SSpsi.get_faculty(discipline)
			for(var/singleton/psionic_power/power in school.powers)
				if(power.min_rank > unlock_grade(discipline) || !power.available_to(src))
					continue
				LAZYDISTINCTADD(powers_by_faculty[discipline], power)
				// Shared powers keep their original intent and fire only once.
				var/control = power.faculty
				if(control == PSI_ELECTROMANCY)
					control = PSI_PYROMANCY
				if(power.use_ranged)
					LAZYDISTINCTADD(ranged_powers[control], power)
				if(power.use_melee)
					LAZYDISTINCTADD(melee_powers[control], power)
				if(power.use_manifest)
					manifestation_powers |= power
				if(power.use_grab)
					LAZYDISTINCTADD(grab_powers[control], power)
		rebuild_power_cache = FALSE

/datum/psi_complexus/proc/get_powers_by_faculty(faculty)
	rebuild_power_cache()
	return powers_by_faculty[faculty]

/datum/psi_complexus/proc/get_melee_powers(faculty)
	rebuild_power_cache()
	return melee_powers[faculty]

/datum/psi_complexus/proc/get_ranged_powers(faculty)
	rebuild_power_cache()
	return ranged_powers[faculty]

/datum/psi_complexus/proc/get_grab_powers(faculty)
	rebuild_power_cache()
	return grab_powers[faculty]

/datum/psi_complexus/proc/get_manifestations()
	rebuild_power_cache()
	return manifestation_powers
