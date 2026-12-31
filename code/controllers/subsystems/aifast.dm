SUBSYSTEM_DEF(aifast)
	name = "AI (Fast)"
	init_order = SS_INIT_AIFAST
	priority = SS_PRIORITY_AI
	wait = 0.5 SECONDS
#ifdef UNIT_TEST
	flags = SS_NO_INIT | SS_NO_FIRE
#else
	flags = SS_NO_INIT
#endif

	/// The set of all ai_holders currently being updated
	var/static/list/datum/ai_holder/ai_holders = list()

	var/datum/ai_queue/work = new


/datum/controller/subsystem/aifast/UpdateStat(time)
	if (PreventUpdateStat(time))
		return ..()
	..({"\
		Active AI: [length(ai_holders)] \
		Run Empty Levels: [config.run_empty_levels ? "Y" : "N"]\
	"})


/datum/controller/subsystem/aifast/fire(resumed, no_mc_tick)
	process_ai_queue(work, ai_holders, resumed, no_mc_tick, tactical = TRUE)
