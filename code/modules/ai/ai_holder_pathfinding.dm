// This handles obtaining a (usually A*) path towards something, such as a target, destination, or leader.
// This interacts heavily with code inside ai_holder_movement.dm

/datum/ai_holder
	// Pathfinding.
	var/turf/path_goal
	var/repath_after = 0
	var/blocked_until = 0
	var/use_astar = FALSE				// Do we use the more expensive A* implementation or stick with BYOND's default step_to()?
	var/list/path = list()				// A list of tiles that A* gave us as a solution to reach the target.
	var/list/obstacles = list()			// Things A* will try to avoid.
	var/astar_adjacent_proc = TYPE_PROC_REF(/turf, CardinalTurfsWithAccess) // Proc to use when A* pathfinding.  Default makes them bound to cardinals.
	var/failed_steps = 0				// If move_once() fails to move the mob onto the correct tile, this increases. When it reaches 3, the path is recalc'd since they're probably stuck.

// This clears the stored A* path.
/datum/ai_holder/proc/forget_path()
	ai_log("forget_path() : Entering.", AI_LOG_DEBUG)
	if (path_display)
		for (var/turf/T in path)
			T.CutOverlays(path_overlay)
	path.Cut()
	path_goal = null
	failed_steps = 0
	ai_log("forget_path() : Exiting.", AI_LOG_DEBUG)

/datum/ai_holder/proc/give_up_movement()
	ai_log("give_up_movement() : Entering.", AI_LOG_DEBUG)
	forget_path()
	destination = null
	search_until = 0
	ai_log("give_up_movement() : Exiting.", AI_LOG_DEBUG)

// A crowd hearing one shot shouldn't run all its searches in one tick.
/datum/controller/subsystem/ai
	var/last_search_tick
	var/searches_this_tick = 0

/datum/controller/subsystem/ai/proc/reserve_search()
	if(last_search_tick != world.time)
		last_search_tick = world.time
		searches_this_tick = 0
	if(searches_this_tick >= 2)
		return FALSE
	searches_this_tick++
	return TRUE

/datum/ai_holder/proc/calculate_path(atom/A, get_to = 1)
	var/turf/goal = get_turf(A)
	if(!goal || !use_astar || world.time < blocked_until)
		return FALSE
	if(length(path) && path_goal && get_dist(holder, path[1]) <= 1 && path_goal.z == goal.z)
		if(path_goal == goal || (world.time < repath_after && get_dist(path_goal, goal) <= 2))
			return TRUE
	if(search_until && !SSai.reserve_search())
		return FALSE
	return get_path(goal, get_to)

/datum/ai_holder/proc/get_path(turf/goal, get_to = 1, max_distance = world.view*6)
	forget_path()
	path_goal = goal
	repath_after = world.time + 1 SECOND
	var/list/new_path = AStar(get_turf(holder), goal, astar_adjacent_proc, TYPE_PROC_REF(/turf, Distance), min_target_dist = get_to, max_node_depth = max_distance, id = holder.IGetID(), exclude = obstacles, expansion_limit = (search_until || (creature_ai && stance == STANCE_APPROACH)) ? 96 : 0)

	if (new_path && length(new_path))
		path = new_path
		if(path[1] == holder.loc)
			path.Cut(1, 2)
		ai_log("get_path() : Made new path.", AI_LOG_DEBUG)
		if (path_display)
			for(var/turf/T in path)
				T.AddOverlays(path_overlay)
	else
		ai_log("get_path() : Failed to make new path. Exiting.", AI_LOG_DEBUG)
		blocked_until = world.time + 3 SECONDS
		if(search_until)
			give_up_movement()
			set_stance(STANCE_IDLE)
		else if(holder.canClick())
			breakthrough(goal)
		return 0

	ai_log("get_path() : Exiting.", AI_LOG_DEBUG)
	return length(path)
