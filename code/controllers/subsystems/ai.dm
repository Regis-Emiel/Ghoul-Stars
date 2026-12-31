SUBSYSTEM_DEF(ai)
	name = "Machine Spirit"
	init_order = SS_INIT_AI
	priority = SS_PRIORITY_AI
	wait = 2 SECONDS
#ifdef UNIT_TEST
	flags = SS_NO_INIT | SS_NO_FIRE
#else
	flags = SS_NO_INIT
#endif

	/// The set of all ai_holders currently being updated
	var/static/list/datum/ai_holder/ai_holders = list()

	var/datum/ai_queue/work = new
	var/list/help_levels = list()


/datum/controller/subsystem/ai/UpdateStat(time)
	if (PreventUpdateStat(time))
		return ..()
	..({"\
		Active AI: [length(ai_holders)] \
		Run Empty Levels: [config.run_empty_levels ? "Y" : "N"]\
	"})


/datum/controller/subsystem/ai/fire(resumed, no_mc_tick)
	process_ai_queue(work, ai_holders, resumed, no_mc_tick, tactical = FALSE)
	help_levels.Cut()

/datum/ai_queue
	var/list/holders
	var/saved_index
	var/next_pass
	var/slice_tick
	var/used = 0

/datum/controller/subsystem/proc/process_ai_queue(datum/ai_queue/work, list/active, resumed, no_mc_tick, tactical)
	var/start = world.tick_usage
	if(work.slice_tick != world.time)
		work.slice_tick = world.time
		work.used = 0
	var/limit = start + 35 - work.used
	if(!resumed && !work.holders)
		work.next_pass = (queued_time || world.time) + initial(wait)
		work.holders = active.Copy()
		work.saved_index = 1
		if(!tactical)
			SSai.snapshot_awareness()
	var/list/queue = work.holders
	var/queue_length = length(queue)
	for(var/i = work.saved_index to queue_length)
		var/datum/ai_holder/ai = queue[i]
		if(!QDELETED(ai) && !ai.busy && ai.holder && ai.validate_level())
			if(tactical)
				var/old_z = ai.holder.z
				ai.handle_tactics()
				if(ai.holder && ai.holder.z != old_z)
					ai.validate_level()
			else if(ai.stance != STANCE_IDLE || !ai.creature_ai || SSai.process_idle(ai))
				ai.handle_strategicals()
		if(no_mc_tick)
			CHECK_TICK
		else if(i < queue_length && world.tick_usage >= limit)
			work.saved_index = i + 1
			wait = world.tick_lag
			return
		else if(MC_TICK_CHECK)
			work.used += world.tick_usage - start
			work.saved_index = i + 1
			return
	work.holders = null
	wait = max(world.tick_lag, work.next_pass - (queued_time || world.time))
