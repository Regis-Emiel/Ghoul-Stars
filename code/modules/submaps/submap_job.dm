/datum/job/submap/proc/legend_eligible()
	var/static/list/jobs = list(
		/datum/job/submap/scavver_noble, /datum/job/submap/noble, /datum/job/submap/scavver_merc,
		/datum/job/submap/scavver_priest, /datum/job/submap/imperial/enginseer, /datum/job/submap/colony_artificer,
		/datum/job/submap/pdf, /datum/job/submap/imperial/deserter, /datum/job/submap/imperial/militia,
		/datum/job/submap/halifax/cadian
	)
	return !drafted_only && (type in jobs)

/datum/job/submap/proc/roll_legend(mob/living/carbon/human/H, roll = rand(1, 100))
	if(roll != 1 || !legend_eligible() || !istype(H) || H.HasTrait(/singleton/trait/general/legend))
		return FALSE
	return H.GrantTrait(/singleton/trait/general/legend, TRAIT_LEVEL_EXISTS, type)

/datum/job/submap
	title = "Survivor"
	supervisors = "your conscience"
	account_allowed = FALSE
	starting_money = 0
	latejoin_at_spawnpoints = TRUE
	announced = FALSE
	create_record = FALSE
	total_positions = 0
	outfit_type = /singleton/hierarchy/outfit/job/assistant
	hud_icon = "hudblank"
	available_by_default = TRUE
	allowed_ranks = null
	allowed_branches = null
	give_psionic_implant_on_join = FALSE
	max_skill = list(   SKILL_BUREAUCRACY = SKILL_MAX,
	                    SKILL_FINANCE = SKILL_MAX,
	                    SKILL_EVA = SKILL_MAX,
	                    SKILL_PILOT = SKILL_MAX,
	                    SKILL_VIGOR = SKILL_MAX,
	                    SKILL_COMPUTER = SKILL_MAX,
	                    SKILL_BOTANY = SKILL_MAX,
	                    SKILL_COOKING = SKILL_MAX,
	                    SKILL_COMBAT = SKILL_MAX,
	                    SKILL_GUNS = SKILL_MAX,
	                    SKILL_FORENSICS = SKILL_MAX,
	                    SKILL_CONSTRUCTION = SKILL_MAX,
	                    SKILL_ELECTRICAL = SKILL_MAX,
	                    SKILL_ENGINES = SKILL_MAX,
	                    SKILL_DEVICES = SKILL_MAX,
	                    SKILL_MEDICAL = SKILL_MAX,
	                    SKILL_ANATOMY = SKILL_MAX,
	                    SKILL_CHEMISTRY = SKILL_MAX)

	var/info = "You have survived a terrible disaster. Make the best of things that you can."
	var/rank
	var/branch
	var/list/spawnpoints
	var/spawn_chance = 100
	var/datum/submap/owner
	var/list/blacklisted_species = RESTRICTED_SPECIES
	var/list/whitelisted_species = UNRESTRICTED_SPECIES

/datum/job/submap/New(datum/submap/_owner, abstract_job = FALSE)
	..()
	if(!abstract_job)
		spawnpoints = list()
		owner = _owner

/datum/job/submap/is_species_allowed(datum/species/S)
	if(!S || !(S.name in whitelisted_species))
		return FALSE
	if(S.name in blacklisted_species)
		return FALSE
	if(owner && owner.archetype)
		if(!(S.name in owner.archetype.whitelisted_species))
			return FALSE
		if(S.name in owner.archetype.blacklisted_species)
			return FALSE
	return TRUE

/datum/job/submap/is_restricted(datum/preferences/prefs, feedback)
	if(!is_gender_allowed(prefs, feedback))
		return TRUE
	var/datum/species/S = all_species[prefs.species]
	if(!is_species_allowed(S))
		if(feedback && owner?.archetype)
			to_chat(feedback, SPAN_CLASS("boldannounce", "Your current species, [prefs.species], is not permitted as [title] on \a [owner.archetype.descriptor]."))
		return TRUE
	if(LAZYACCESS(minimum_character_age, S.get_bodytype()) && (prefs.age < minimum_character_age[S.get_bodytype()]))
		to_chat(feedback, SPAN_CLASS("boldannounce", "Not old enough. Minimum character age is [minimum_character_age[S.get_bodytype()]]."))
		return TRUE
	return FALSE

/datum/job/submap/check_is_active(mob/M)
	. = (..() && M.mind.assigned_job == src)

/datum/job/submap/proc/issue_away_contraband(mob/living/carbon/human/H, agent_chance = 5, roll = rand(1, 100))
	if(roll <= 5)
		H.install_dice()
		return TRUE
	if(roll <= 5 + agent_chance)
		H.equip_to_slot_or_store_or_drop(new /obj/item/card/id/syndicate, slot_in_backpack)
		return TRUE
	return FALSE
