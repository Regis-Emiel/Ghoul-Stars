//A datum that performs antag-related skill selection functions.

/datum/antag_skill_setter
	var/nm_type                        //A nano_module with custom ui, if any.

/datum/antag_skill_setter/proc/initialize_skills(datum/skillset/skillset)
	var/mob/M = skillset.owner
	var/datum/job/job = M?.mind?.assigned_job
	if(!nm_type || !M || !skillset.skills_transferable || job?.drafted_only)
		return
	// Conversions keep their training. Only a fresh body needs its starting profile.
	if(!length(skillset.skill_list))
		if(job && M.client)
			skillset.obtain_from_client(job, M.client, TRUE)
		else if(job)
			skillset.obtain_from_job(job)
		else
			skillset.default_value = SKILL_BASIC
			for(var/singleton/hierarchy/skill/S in GLOB.skills)
				if(S.free_rank > SKILL_BASIC)
					skillset.skill_list[S.type] = S.free_rank
	skillset.nm_type = nm_type
	QDEL_NULL(skillset.NM)
	skillset.on_antag_initialize()
	skillset.open_ui()

/datum/antag_skill_setter/generic
	nm_type = /datum/nano_module/skill_ui/antag

/datum/antag_skill_setter/station
	nm_type = /datum/nano_module/skill_ui/antag/station

/datum/antag_skill_setter/station/renegade
	nm_type = /datum/nano_module/skill_ui/antag/rene

//This will obtain skills from the job selection before giving additional buffs.
/datum/antag_skill_setter/station/offstation
	nm_type = /datum/nano_module/skill_ui/antag/station/offstation

//Placeholder for ai; defaults to experienced in everything like usual.
/datum/antag_skill_setter/ai
