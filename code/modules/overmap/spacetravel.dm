//list used to cache empty zlevels to avoid needless map bloat
var/global/list/cached_space = list()

//Space stragglers go here

/obj/overmap/visitable/sector/temporary
	name = "Deep Space"
	invisibility = INVISIBILITY_ABSTRACT

/obj/overmap/visitable/sector/temporary/Initialize(mapload, nx, ny, nz)
	. = ..()
	map_z = list(nz)
	testing("Temporary sector at zlevel [nz] was created.")
	register(nx, ny)

/obj/overmap/visitable/sector/temporary/Destroy()
	unregister()
	testing("Temporary sector at [x],[y] was deleted. zlevel [map_z[1]] is no longer accessible.")
	return ..()

/obj/overmap/visitable/sector/temporary/proc/register(nx, ny)
	forceMove(locate(nx, ny, GLOB.using_map.overmap_z))
	map_sectors["[map_z[1]]"] = src
	testing("Temporary sector at zlevel [map_z[1]] moved to coordinates [x],[y]")

/obj/overmap/visitable/sector/temporary/proc/unregister()
	// Note that any structures left in the zlevel will remain there, and may later turn up at completely different
	// coordinates if this temporary sector is recycled. Perhaps everything remaining in the zlevel should be destroyed?
	testing("Caching temporary sector for future use, corresponding zlevel is [map_z[1]], previous coordinates were [x],[y]")
	map_sectors.Remove(src)
	src.forceMove(null)
	cached_space += src

/obj/overmap/visitable/sector/temporary/proc/can_die(mob/observer)
	testing("Checking if sector at [map_z[1]] can die.")
	for(var/mob/M in GLOB.player_list)
		if(M != observer && (M.z in map_z))
			testing("There are people on it.")
			return 0
	return 1

/proc/get_deepspace(x,y)
	RETURN_TYPE(/obj/overmap/visitable/sector/temporary)
	var/turf/map = locate(x,y,GLOB.using_map.overmap_z)
	var/obj/overmap/visitable/sector/temporary/res
	for(var/obj/overmap/visitable/sector/temporary/O in map)
		res = O
		break
	if(istype(res))
		return res
	else if(length(cached_space))
		res = cached_space[length(cached_space)]
		cached_space -= res
		res.register(x, y)
		return res
	else
		return new /obj/overmap/visitable/sector/temporary(null, x, y, ++world.maxz)

/atom/movable/proc/lost_in_space()
	for(var/atom/movable/AM in contents)
		if(!AM.lost_in_space())
			return FALSE
	return TRUE

/mob/lost_in_space()
	return isnull(client)

/mob/living/carbon/human/lost_in_space()
	return isnull(client) && (!last_ckey || stat == DEAD)

/mob/living/var/space_floatiness = FALSE
/mob/living/var/tmp/turf/space/space_return

/mob/living/verb/toggle_space_floatiness()
	set name = "Space Floatiness"
	set category = "Actions"
	var/enable = !space_floatiness
	if(alert(src, "[enable ? "Enable" : "Disable"] Space Floatiness? When enabled, crossing a space map's edge can send you to a random nearby location or deep space. You may keep drifting. When disabled, you reappear at a random point along the edge of the same level.", "Space Floatiness", "No", "Yes") == "Yes")
		space_floatiness = enable
		to_chat(src, SPAN_NOTICE("Space Floatiness is [space_floatiness ? "on" : "off"]."))

// A container or a tow must not carry an unwilling passenger across the edge.
/atom/movable/proc/allows_space_transfer()
	for(var/atom/movable/occupant in contents)
		if(!occupant.allows_space_transfer())
			return FALSE
	return TRUE

/mob/living/allows_space_transfer()
	return space_floatiness && ..()

/mob/living/Process_Spacemove(allow_movement)
	// Cancel the old heading at the arrival tile and allow a push back towards the site.
	if(space_return && loc != space_return)
		space_return = null
	var/turf/space/T = loc
	if(!space_floatiness && istype(T) && (T == space_return || T.at_space_edge()) && GLOB.using_map.use_overmap && !(z in GLOB.using_map.sealed_levels))
		return TRUE
	return ..()

// The first row inside the transition band won't trigger another crossing.
/turf/space/proc/random_space_return()
	RETURN_TYPE(/turf/space)
	var/low = TRANSITIONEDGE + 1
	var/high_x = world.maxx - TRANSITIONEDGE
	var/high_y = world.maxy - TRANSITIONEDGE
	var/list/perimeter = block(locate(low, low, z), locate(high_x, low, z))
	perimeter += block(locate(low, high_y, z), locate(high_x, high_y, z))
	perimeter += block(locate(low, low + 1, z), locate(low, high_y - 1, z))
	perimeter += block(locate(high_x, low + 1, z), locate(high_x, high_y - 1, z))
	while(length(perimeter))
		var/turf/T = pick_n_take(perimeter)
		if(T.type == /turf/space && isspace(T.loc) && !T.below && !T.density && !length(T.contents) && get_dist(src, T) > 1)
			return T

/proc/overmap_spacetravel(turf/space/T, atom/movable/A)
	if (!T || !A)
		return

	var/obj/overmap/visitable/M = map_sectors["[T.z]"]
	if (!M)
		return

	if(!A.allows_space_transfer())
		A.inertia_dir = 0
		var/turf/space/arrival = T.random_space_return()
		if(!arrival)
			return
		var/mob/living/drifter = A
		if(istype(drifter))
			drifter.stop_pulling()
			drifter.release_puller()
			drifter.space_return = arrival
		else if(ismob(A.pulledby) && A.pulledby.pulling == A)
			A.pulledby.stop_pulling()
		A.forceMove(arrival)
		return

	if(A.lost_in_space())
		if(!QDELETED(A))
			qdel(A)
		return

	var/nx = 1
	var/ny = 1
	var/nz = 1

	if(T.x <= TRANSITIONEDGE)
		nx = world.maxx - TRANSITIONEDGE - 2
		ny = rand(TRANSITIONEDGE + 2, world.maxy - TRANSITIONEDGE - 2)

	else if (A.x >= (world.maxx - TRANSITIONEDGE - 1))
		nx = TRANSITIONEDGE + 2
		ny = rand(TRANSITIONEDGE + 2, world.maxy - TRANSITIONEDGE - 2)

	else if (T.y <= TRANSITIONEDGE)
		ny = world.maxy - TRANSITIONEDGE -2
		nx = rand(TRANSITIONEDGE + 2, world.maxx - TRANSITIONEDGE - 2)

	else if (A.y >= (world.maxy - TRANSITIONEDGE - 1))
		ny = TRANSITIONEDGE + 2
		nx = rand(TRANSITIONEDGE + 2, world.maxx - TRANSITIONEDGE - 2)

	testing("[A] spacemoving from [M] ([M.x], [M.y]).")

	var/turf/map = locate(M.x,M.y,GLOB.using_map.overmap_z)
	var/obj/overmap/visitable/TM
	for(var/obj/overmap/visitable/O in map)
		if(O != M && HAS_FLAGS(O.sector_flags, OVERMAP_SECTOR_IN_SPACE) && prob(50))
			TM = O
			break
	if(!TM)
		TM = get_deepspace(M.x,M.y)
	nz = pick(TM.map_z)

	var/turf/dest = locate(nx,ny,nz)
	if(dest)
		var/mob/traveller = A
		if(istype(traveller) && traveller.pulling && !traveller.pulling.allows_space_transfer())
			traveller.stop_pulling()
		A.forceMove(dest)
		if(ismob(A))
			var/mob/D = A
			if(D.pulling)
				D.pulling.forceMove(dest)

	if(istype(M, /obj/overmap/visitable/sector/temporary))
		var/obj/overmap/visitable/sector/temporary/source = M
		if (source != TM && source.can_die())
			source.unregister()
