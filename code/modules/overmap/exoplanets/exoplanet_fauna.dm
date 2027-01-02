/mob/living/simple_animal
	var/spawn_in_pairs = FALSE

/mob/living/simple_animal/hostile/retaliate/beast/diyaab
	spawn_in_pairs = TRUE

/obj/overmap/visitable/sector/exoplanet/proc/adapt_animal(mob/living/simple_animal/A, setname = TRUE)
	if(istype(A.ai_holder))
		A.ai_holder.planet_wildlife = TRUE
		A.ai_holder.threaten_delay = max(A.ai_holder.threaten_delay, (A.type in megafauna_types) ? 3 SECONDS : 1.5 SECONDS)
	if (setname)
		if (species[A.type])
			A.SetName(species[A.type])
			A.real_name = species[A.type]
		else
			A.verbs |= /mob/living/simple_animal/proc/name_species

		A.minbodytemp = atmosphere.temperature - 20
		A.maxbodytemp = atmosphere.temperature + 30
		A.bodytemperature = (A.maxbodytemp+A.minbodytemp)/2
		if (A.min_gas)
			A.min_gas = breathgas.Copy()
		if (A.max_gas)
			A.max_gas = list()
			A.max_gas[badgas] = 5
	else
		A.min_gas = null
		A.max_gas = null

/obj/overmap/visitable/sector/exoplanet/proc/remove_animal(mob/M)
	if (!(M in animals))
		return
	animals -= M
	GLOB.death_event.unregister(M, src)
	GLOB.destroyed_event.unregister(M, src)
	repopulate_types |= M.type
	var/species = M.type
	if (istype(M, /mob/living/simple_animal/hostile/retaliate/jelly/mega))
		var/mob/living/simple_animal/hostile/retaliate/jelly/mega/J = M
		var/datum/zeq_brood/brood = J.brood
		J.brood = null
		brood.living--
		if (brood.living)
			return
		species = brood.founder_type
	missing_animals[species]++

/obj/overmap/visitable/sector/exoplanet/proc/handle_repopulation()
	if (GLOB.planet_repopulation_disabled || !length(missing_animals))
		return
	// A split queen still occupies just one population slot.
	var/vacancies = 0
	for (var/kind in missing_animals)
		vacancies += missing_animals[kind]
	if (!repopulating && vacancies * 2 <= max_animal_count)
		return
	repopulating = TRUE

	// Sample the surface instead of filtering every turf for each replacement.
	for (var/i = 1 to vacancies)
		if (!prob(10))
			continue
		var/turf/T = replacement_turf()
		if(!T)
			continue
		var/mob/living/simple_animal/species = pick(missing_animals)
		var/paired = initial(species.spawn_in_pairs) && missing_animals[species] >= 2
		var/spawned = spawn_animals(species, T, paired, TRUE)
		if (!spawned)
			continue
		missing_animals[species] -= spawned
		if (!missing_animals[species])
			missing_animals -= species
		if (!length(missing_animals))
			repopulating = FALSE
			break

/obj/overmap/visitable/sector/exoplanet/proc/replacement_turf()
	if(length(planetary_area?.contents))
		return pick(planetary_area.contents)

/obj/overmap/visitable/sector/exoplanet/proc/valid_animal_turf(turf/T)
	if (!istype(T, /turf/simulated/floor) || istype(T, /turf/simulated/floor/exoplanet/lava) || istype(T, /turf/simulated/floor/exoplanet/water))
		return FALSE
	if(istype(T, /turf/simulated/floor/exoplanet))
		var/turf/simulated/floor/exoplanet/ground = T
		if(ground.habitat?.keep_clear)
			return FALSE
	return get_area(T) == planetary_area && !(T.turf_flags & TURF_FLAG_NORUINS) && !T.contains_dense_objects() && !(locate(/obj/quicksand) in T)

/obj/overmap/visitable/sector/exoplanet/proc/spawn_animals(species, turf/site, paired, replacing = FALSE)
	if (!valid_animal_turf(site))
		return 0
	var/list/sites = list(site)
	if (paired)
		for (var/turf/T in orange(1, site))
			if (valid_animal_turf(T) && T.Adjacent(site))
				sites += T
				break
		if (replacing && length(sites) < 2)
			return 0
	for (var/turf/T in sites)
		var/mob/living/simple_animal/M = new species(T)
		adapt_animal(M)
		track_animal(M)
	if (!replacing)
		max_animal_count += length(sites)
	return length(sites)

/obj/overmap/visitable/sector/exoplanet/proc/track_animal(mob/A)
	if (istype(A, /mob/living/simple_animal/hostile/retaliate/jelly/mega))
		if (A in animals)
			return
		var/mob/living/simple_animal/hostile/retaliate/jelly/mega/J = A
		if (!J.brood)
			J.brood = new
			J.brood.planet = weakref(src)
			J.brood.founder_type = J.type
		J.brood.living++
	animals += A
	GLOB.death_event.register(A, src, TYPE_PROC_REF(/obj/overmap/visitable/sector/exoplanet, remove_animal))
	GLOB.destroyed_event.register(A, src, TYPE_PROC_REF(/obj/overmap/visitable/sector/exoplanet, remove_animal))

/obj/overmap/visitable/sector/exoplanet/proc/get_random_species_name()
	return pick("nol","shan","can","fel","xor")+pick("a","e","o","t","ar")+pick("ian","oid","ac","ese","inian","rd")

/obj/overmap/visitable/sector/exoplanet/proc/rename_species(species_type, newname, force = FALSE)
	if (species[species_type] && !force)
		return FALSE

	species[species_type] = newname
	log_and_message_admins("renamed [species_type] to [newname]")
	for (var/mob/living/simple_animal/A in animals)
		if (istype(A,species_type))
			A.SetName(newname)
			A.real_name = newname
			A.verbs -= /mob/living/simple_animal/proc/name_species
	return TRUE

/obj/landmark/exoplanet_spawn
	name = "spawn exoplanet animal"

/obj/landmark/exoplanet_spawn/proc/do_spawn(obj/overmap/visitable/sector/exoplanet/planet)
	if (LAZYLEN(planet.fauna_types))
		var/turf/simulated/floor/exoplanet/site = get_turf(src)
		var/list/local_species
		if(istype(site) && site.habitat?.preferred_animals)
			local_species = planet.fauna_types & site.habitat.preferred_animals
		var/mob/living/simple_animal/species = pick(length(local_species) ? local_species : planet.fauna_types)
		planet.spawn_animals(species, site, initial(species.spawn_in_pairs))

/obj/landmark/exoplanet_spawn/megafauna
	name = "spawn exoplanet megafauna"

/obj/landmark/exoplanet_spawn/megafauna/do_spawn(obj/overmap/visitable/sector/exoplanet/planet)
	if (LAZYLEN(planet.megafauna_types))
		planet.spawn_animals(pick(planet.megafauna_types), get_turf(src), FALSE)
