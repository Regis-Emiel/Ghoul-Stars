/datum/map_template/ruin/mountain_cave
	prefix = "maps/random_ruins/exoplanet_ruins/caves/"
	template_flags = TEMPLATE_FLAG_ALLOW_DUPLICATES | TEMPLATE_FLAG_CLEAR_CONTENTS | TEMPLATE_FLAG_NO_RUINS
	var/inhabited = FALSE
	var/swarm_size = 0

/datum/map_template/ruin/mountain_cave/can_place_at(turf/center, allowed_area)
	if(!istype(center, /turf/simulated/floor/exoplanet/pass/cave))
		return FALSE
	return foothill_site_open(center, /area/exoplanet/mountain_caves)

/datum/map_template/ruin/mountain_cave/load(turf/T, centered = FALSE)
	if(!..())
		return FALSE
	join_tunnels(get_affected_turfs(T, centered))
	return TRUE

// No-op tiles keep the surrounding rock. Join each cut tunnel to an open
// edge of the site, crossing existing floor before cutting through stone.
/datum/map_template/ruin/mountain_cave/proc/join_tunnels(list/footprint)
	var/list/open_tiles = list()
	var/list/edge = list()
	var/list/untouched = list()
	var/list/previous = list()
	for(var/turf/T in footprint)
		if(!(T.turf_flags & TURF_FLAG_NORUINS))
			untouched[T] = TRUE
		else if(istype(T, /turf/simulated/floor) && !T.contains_dense_objects())
			open_tiles[T] = TRUE

	// A recess behind a prop or a rockfall can be cut off from the entrance.
	while(length(open_tiles))
		var/turf/start = open_tiles[1]
		var/list/room = list(start)
		open_tiles -= start
		for(var/i = 1, i <= length(room), i++)
			var/turf/current = room[i]
			for(var/direction in GLOB.cardinal)
				var/turf/next = get_step(current, direction)
				if(open_tiles[next])
					open_tiles -= next
					room += next
		if(length(room) > length(edge))
			edge = room

	while(length(edge))
		var/list/rock = list()
		for(var/i = 1, i <= length(edge), i++)
			var/turf/current = edge[i]
			for(var/direction in GLOB.cardinal)
				var/turf/next = get_step(current, direction)
				if(!untouched[next])
					continue
				untouched -= next
				if(istype(next, /turf/simulated/mineral))
					previous[next] = current
					rock += next
				else if(istype(next, /turf/simulated/floor/exoplanet/pass/cave))
					edge.Insert(i + 1, next)
					var/turf/cut = current
					while(previous[cut])
						var/turf/back = previous[cut]
						previous -= cut
						cut = cut.ChangeTurf(/turf/simulated/floor/exoplanet/pass/cave)
						cut.turf_flags |= TURF_FLAG_NORUINS
						cut = back
		edge = rock

/datum/map_template/ruin/mountain_cave/init_atoms(list/atoms)
	..()
	if(!inhabited)
		return
	for(var/mob/living/simple_animal/beast in atoms)
		var/obj/overmap/visitable/sector/exoplanet/planet = planet_for_level(beast.z)
		planet?.adapt_animal(beast, FALSE)
		if(beast.ai_holder)
			beast.ai_holder.shot_hearing = 0
			beast.ai_holder.run_hearing = 0
	if(!swarm_size)
		return

	var/list/sites = list()
	for(var/obj/landmark/cave_swarm/mark in atoms)
		sites += get_turf(mark)
		qdel(mark)
	spawn_swarm(sites, horde_spawn_count(swarm_size))

/datum/map_template/ruin/mountain_cave/proc/spawn_swarm(list/sites, limit)
	var/datum/ai_hordes/hordes = new
	var/list/crew
	for(var/turf/T in shuffle(sites))
		if(T.contains_dense_objects() || (locate(/mob/living) in T))
			continue
		// Pair each faster splicer with a slower haulier. Spare places go to drudges.
		if(!length(crew) && limit >= 3)
			crew = list(
				/mob/living/simple_animal/hostile/meat/strippedhuman/pit,
				/mob/living/simple_animal/hostile/meat/strippedhuman/pit/splicer,
				/mob/living/simple_animal/hostile/meat/strippedhuman/pit/haulier
			)
		var/worker_type = length(crew) ? pick_n_take(crew) : /mob/living/simple_animal/hostile/meat/strippedhuman/pit
		var/mob/living/simple_animal/hostile/meat/strippedhuman/pit/worker = new worker_type(T)
		var/obj/overmap/visitable/sector/exoplanet/planet = planet_for_level(T.z)
		planet?.adapt_animal(worker, FALSE)
		var/datum/ai_holder/brain = worker.ai_holder
		brain.investigate_from_home = TRUE
		brain.run_hearing = 0
		brain.wander = FALSE
		hordes.join(brain, id)
		if(--limit <= 0)
			break

/obj/overmap/visitable/sector/exoplanet/proc/place_cave_sites(quiet = rand(6, 9), inhabited = rand(2, 3))
	var/list/empty_sites = list()
	var/list/lairs = list()
	var/swarm_placed = FALSE
	for(var/datum/map_template/ruin/mountain_cave/kind as anything in subtypesof(/datum/map_template/ruin/mountain_cave))
		var/datum/map_template/ruin/mountain_cave/site = SSmapping.map_templates[initial(kind.name)]
		if(!istype(site))
			continue
		if(site.inhabited)
			lairs += site
		else
			empty_sites += site
	for(var/datum/map_template/ruin/mountain_cave/site in shuffle(empty_sites + lairs))
		if(site.swarm_size && swarm_placed)
			continue
		if(site.inhabited ? inhabited <= 0 : quiet <= 0)
			continue
		if(!length(seedRuins(list(map_z[2]), 1, list(site), /area/exoplanet/mountain_caves, maxx, maxy)))
			continue
		LAZYADD(spawned_features, site)
		if(site.swarm_size)
			swarm_placed = TRUE
		if(site.inhabited)
			inhabited--
		else
			quiet--

/datum/map_template/ruin/mountain_cave/grading
	name = "Ore sorting benches"
	id = "cave_grading"
	suffixes = list("grading.dmm")

/datum/map_template/ruin/mountain_cave/switchyard
	name = "Haulage siding"
	id = "cave_switchyard"
	suffixes = list("switchyard.dmm")

/datum/map_template/ruin/mountain_cave/blast
	name = "Blasting shelter"
	id = "cave_blast"
	suffixes = list("blast.dmm")

/datum/map_template/ruin/mountain_cave/sump
	name = "Drainage sump"
	id = "cave_sump"
	suffixes = list("sump.dmm")

/datum/map_template/ruin/mountain_cave/shoring
	name = "Failed timber shoring"
	id = "cave_shoring"
	suffixes = list("shoring.dmm")

/datum/map_template/ruin/mountain_cave/mess
	name = "Pit canteen"
	id = "cave_mess"
	suffixes = list("mess.dmm")

/datum/map_template/ruin/mountain_cave/smithy
	name = "Pick smithy"
	id = "cave_smithy"
	suffixes = list("smithy.dmm")

/datum/map_template/ruin/mountain_cave/triage
	name = "Underground dressing station"
	id = "cave_triage"
	suffixes = list("triage.dmm")

/datum/map_template/ruin/mountain_cave/survey
	name = "Survey camp"
	id = "cave_survey"
	suffixes = list("survey.dmm")

/datum/map_template/ruin/mountain_cave/charging
	name = "Lamp repair shop"
	id = "cave_charging"
	suffixes = list("charging.dmm")

/datum/map_template/ruin/mountain_cave/wages
	name = "Pay cage"
	id = "cave_wages"
	suffixes = list("wages.dmm")

/datum/map_template/ruin/mountain_cave/vent
	name = "Ventilation gantry"
	id = "cave_vent"
	suffixes = list("vent.dmm")

/datum/map_template/ruin/mountain_cave/toolroom
	name = "Tools issue counter"
	id = "cave_toolroom"
	suffixes = list("toolroom.dmm")

/datum/map_template/ruin/mountain_cave/chapel
	name = "Chapel of the pithead"
	id = "cave_chapel"
	suffixes = list("chapel.dmm")

/datum/map_template/ruin/mountain_cave/bunks
	name = "Night shift bunks"
	id = "cave_bunks"
	suffixes = list("bunks.dmm")

/datum/map_template/ruin/mountain_cave/contraband
	name = "Hidden freight"
	id = "cave_contraband"
	suffixes = list("contraband.dmm")

/datum/map_template/ruin/mountain_cave/waste
	name = "Condemned dump"
	id = "cave_waste"
	suffixes = list("waste.dmm")

/datum/map_template/ruin/mountain_cave/records
	name = "Claim archives"
	id = "cave_records"
	suffixes = list("records.dmm")

/datum/map_template/ruin/mountain_cave/barricade
	name = "Abandoned checkpoint"
	id = "cave_barricade"
	suffixes = list("barricade.dmm")

/datum/map_template/ruin/mountain_cave/salvage
	name = "Scrappers pit"
	id = "cave_salvage"
	suffixes = list("salvage.dmm")

/datum/map_template/ruin/mountain_cave/hearth
	name = "Pilgrims rest"
	id = "cave_hearth"
	suffixes = list("hearth.dmm")

/datum/map_template/ruin/mountain_cave/drift
	name = "Deep ore face"
	id = "cave_drift"
	suffixes = list("drift.dmm")

/datum/map_template/ruin/mountain_cave/roost
	name = "Split rock roost"
	id = "cave_roost"
	suffixes = list("roost.dmm")
	inhabited = TRUE

/datum/map_template/ruin/mountain_cave/silk
	name = "Derailed ore train"
	id = "cave_silk"
	suffixes = list("silk.dmm")
	inhabited = TRUE

/datum/map_template/ruin/mountain_cave/morgue
	name = "Mortuary annex"
	id = "cave_morgue"
	suffixes = list("morgue.dmm")
	inhabited = TRUE

/datum/map_template/ruin/mountain_cave/ossuary
	name = "Broken ossuary"
	id = "cave_ossuary"
	suffixes = list("ossuary.dmm")
	inhabited = TRUE

/datum/map_template/ruin/mountain_cave/siphon
	name = "Xenos extraction shaft"
	id = "cave_siphon"
	suffixes = list("siphon.dmm")
	inhabited = TRUE

/datum/map_template/ruin/mountain_cave/nest
	name = "First aid dugout"
	id = "cave_nest"
	suffixes = list("nest.dmm")
	inhabited = TRUE

/datum/map_template/ruin/mountain_cave/idol
	name = "Defaced altar"
	id = "cave_idol"
	suffixes = list("idol.dmm")
	inhabited = TRUE

/datum/map_template/ruin/mountain_cave/shadows
	name = "Darkened relay"
	id = "cave_shadows"
	suffixes = list("shadows.dmm")
	inhabited = TRUE

/obj/landmark/cave_swarm
	name = "Turned workers - seam"
	icon = 'icons/effects/crayondecal.dmi'
	icon_state = "w"

/obj/landmark/cave_swarm/widow
	name = "Turned workers - larder"
	icon_state = "l"

/obj/landmark/cave_swarm/windlass
	name = "Turned workers - winch"
	icon_state = "s"

/datum/map_template/ruin/mountain_cave/warren
	name = "The red seam"
	id = "cave_warren"
	suffixes = list("warren.dmm")
	inhabited = TRUE
	swarm_size = 4

/datum/map_template/ruin/mountain_cave/widow
	name = "The larder"
	id = "cave_widow"
	suffixes = list("widow.dmm")
	inhabited = TRUE
	swarm_size = 3

/datum/map_template/ruin/mountain_cave/windlass
	name = "Infested winch house"
	id = "cave_windlass"
	suffixes = list("windlass.dmm")
	inhabited = TRUE
	swarm_size = 3

#include "scenery.dm"
#include "turned_crew.dm"
