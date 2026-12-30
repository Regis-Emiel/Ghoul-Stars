#include "nurgle_flock.dm"

/datum/game_mode/extended
	round_plan_enabled = TRUE
	name = "Exploration Gamemode"
	config_tag = "extended"
	required_players = 0
	round_description = "Just have fun and roleplay!"
	extended_round_description = "Explore the sector and roleplay with the crew."
	addantag_allowed = ADDANTAG_ADMIN // Only admins can call an add-antagonist vote.

// The mode is only settled after the round planner has finished its retries.
/hook/roundstart/proc/exploration_round_length()
	if(istype(SSticker.mode, /datum/game_mode/extended) && SSroundend.transfer_at)
		if(SSroundend.vote_check)
			SSroundend.schedule_transfer(config.vote_autotransfer_initial + 30)
		else
			SSroundend.transfer_at += 30
	return TRUE
