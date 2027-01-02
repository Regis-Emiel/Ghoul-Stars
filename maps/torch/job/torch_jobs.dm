/datum/map/torch
	species_to_job_whitelist = list()
	job_to_species_whitelist = list(
		/datum/job/merchant = list(), // No crew posting.
		/datum/job/mercenary = list(/datum/species/kroot, /datum/species/human/ogryn)
	)

	allowed_jobs = list(
		/datum/job/rogue_trader, /datum/job/seneschal, /datum/job/administratum_ordinate, /datum/job/void_officer, /datum/job/mercenary,
		/datum/job/household/knight, /datum/job/household/retainer,
		/datum/job/magos_explorator, /datum/job/data_smith, /datum/job/tech_priest, /datum/job/bondsman,
		/datum/job/guard_captain, /datum/job/guardsman, /datum/job/enforcer_sergeant, /datum/job/enforcer,
		/datum/job/magos_biologis, /datum/job/sister_hospitaller, /datum/job/pharmacologis, /datum/job/medicae, // Add juniormedicae later
		/datum/job/deck_scum, // Add noble guest later when governor/heir and commerce is ready.
		/datum/job/chaplain_militant, /datum/job/chamber_magister, /datum/job/chamber_assistant,
		/datum/job/merchant
	)

	access_modify_region = alist(
		ACCESS_REGION_SECURITY = list(access_change_ids),
		ACCESS_REGION_MEDBAY = list(access_change_ids),
		ACCESS_REGION_RESEARCH = list(access_change_ids),
		ACCESS_REGION_ENGINEERING = list(access_change_ids),
		ACCESS_REGION_COMMAND = list(access_change_ids),
		ACCESS_REGION_GENERAL = list(access_change_ids),
		ACCESS_REGION_SUPPLY = list(access_change_ids),
		ACCESS_REGION_SERVICE = list(access_change_ids)
	)

/datum/map/torch/setup_job_lists()
	for(var/datum/job/crew_job in SSjobs.primary_job_datums)
		if(crew_job.type in allowed_jobs)
			crew_job.loadout_allowed = TRUE

/datum/map/torch/is_species_job_restricted(datum/species/S, datum/job/J)
	if(!istype(S) || !istype(J) || !(J.type in allowed_jobs))
		return TRUE
	// Human subtypes need their own posting too.
	var/list/eligible = job_to_species_whitelist[J.type]
	if(isnull(eligible))
		return S.type != /datum/species/human
	return !(S.type in eligible)

/datum/job
	attribute_floor = SKILL_TRAINED
	allowed_branches = list(
		/datum/mil_branch/civilian
	)
	allowed_ranks = list(
		/datum/mil_rank/civ/civ
	)
	required_language = LANGUAGE_LOW_GOTHIC

/datum/job/rogue_trader/service_history_access = ~0
/datum/job/guard_captain/service_history_access = SEC
/datum/job/magos_explorator/service_history_access = ENG
/datum/job/magos_biologis/service_history_access = MED
/datum/job/enforcer_sergeant/service_history_access = 0
/datum/job/enforcer/service_history_access = 0

/datum/job/data_smith/replace_on_disconnect = TRUE
/datum/job/tech_priest/replace_on_disconnect = TRUE
/datum/job/bondsman/replace_on_disconnect = TRUE
/datum/job/guardsman/replace_on_disconnect = TRUE
/datum/job/enforcer/replace_on_disconnect = TRUE
/datum/job/medicae/replace_on_disconnect = TRUE
/datum/job/chamber_assistant/replace_on_disconnect = TRUE
/datum/job/deck_scum/replace_on_disconnect = TRUE

/datum/map/torch
	default_assistant_title = "Passenger"
