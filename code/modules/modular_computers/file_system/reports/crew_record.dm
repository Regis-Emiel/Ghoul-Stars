GLOBAL_LIST_EMPTY(all_crew_records)
GLOBAL_LIST_INIT(blood_types, list("A-", "A+", "B-", "B+", "AB-", "AB+", "O-", "O+"))
GLOBAL_LIST_INIT(physical_statuses, list("Active", "Disabled", "SSD", "Deceased", "MIA", "Stored"))
GLOBAL_VAR_INIT(default_physical_status, "Active")
GLOBAL_LIST_INIT(security_statuses, list("None", "Released", "Parolled", "Incarcerated", "Arrest"))
GLOBAL_VAR_INIT(default_security_status, "None")
GLOBAL_VAR_INIT(arrest_security_status, "Arrest")

// Kept as a cogitator file for possible future expansion into servers.
/datum/computer_file/report/crew_record
	filetype = "CDB"
	size = 2
	var/icon/photo_front = null
	var/icon/photo_side = null
	// Only official crew assignments can bind a history. Display fields are editable.
	var/service_name
	var/service_department

/datum/computer_file/report/crew_record/New()
	..()
	load_from_mob(null)

/datum/computer_file/report/crew_record/Destroy()
	. = ..()
	GLOB.all_crew_records.Remove(src)

/datum/computer_file/report/crew_record/proc/load_from_mob(mob/living/carbon/human/H)
	if(istype(H))
		H.ImmediateOverlayUpdate()
		photo_front = getFlatIcon(H, SOUTH, always_use_defdir = 1)
		photo_side = getFlatIcon(H, WEST, always_use_defdir = 1)
	else
		var/mob/living/carbon/human/dummy = new()
		photo_front = getFlatIcon(dummy, SOUTH, always_use_defdir = 1)
		photo_side = getFlatIcon(dummy, WEST, always_use_defdir = 1)
		qdel(dummy)

	// Add honorifics, etc.
	var/formal_name = "Unset"
	if(H)
		formal_name = H.real_name
		if(H.client && H.client.prefs)
			for(var/culturetag in H.client.prefs.cultural_info)
				var/singleton/cultural_info/culture = SSculture.get_culture(H.client.prefs.cultural_info[culturetag])
				formal_name = "[culture.get_formal_name_prefix()][formal_name][culture.get_formal_name_suffix()]"

	// Generic record
	set_name(H ? H.real_name : "Unset")
	set_formal_name(formal_name)
	set_job(H ? GetAssignment(H) : "Unset")
	set_sex(H ? H.get_formal_pronouns() : "Unset")
	set_age(H ? H.age : 30)
	set_status(GLOB.default_physical_status)
	set_species(H ? H.get_species() : SPECIES_HUMAN)
	set_public_record(H && H.public_record && !jobban_isbanned(H, "Records") ? html_decode(H.public_record) : "No record supplied")

	// Medical record
	set_bloodtype(H ? H.b_type : "Unset")
	set_medRecord((H && H.med_record && !jobban_isbanned(H, "Records") ? html_decode(H.med_record) : "No record supplied"))

	if(H)
		if(H.isSynthetic())
			var/organ_data = list("Fully synthetic body")
			for(var/obj/item/organ/internal/augment/A in H.internal_organs)
				organ_data += "installed augment - [A.name]"
			if (LAZYLEN(organ_data))
				set_implants(jointext(organ_data, "\[*\]"))
		else
			var/organ_data = list("\[*\]")
			for(var/obj/item/organ/external/E in H.organs)
				if(BP_IS_ROBOTIC(E))
					organ_data += "[E.model ? "[E.model] " : null][E.name] prosthetic"
			for(var/obj/item/organ/internal/I in H.internal_organs)
				if(BP_IS_ASSISTED(I))
					organ_data += I.get_mechanical_assisted_descriptor()
				else if (BP_IS_ROBOTIC(I))
					if (!istype(I, /obj/item/organ/internal/augment)) // Differentiate between augments and prosthetics
						organ_data += "robotic [I.name] prosthetic"
					else
						organ_data += "installed augment - [I.name]"
			set_implants(jointext(organ_data, "\[*\]"))

	// Security record
	set_criminalStatus(GLOB.default_security_status)
	set_dna(H ? H.dna.unique_enzymes : "")
	set_fingerprint(H ? md5(H.dna.uni_identity) : "")
	// Misc cultural info.
	var/singleton/cultural_info/homeworld = H?.get_cultural_value(TAG_HOMEWORLD)
	set_homeSystem(homeworld?.name || "Unrecorded")

	if(H)
		var/skills = list()
		for(var/singleton/hierarchy/skill/S in GLOB.skills)
			var/level = H.get_skill_value(S.type)
			if(level > SKILL_UNSKILLED)
				skills += "[S.name], [attribute_rank_name(RANK_SCORE(level))]"

		set_skillset(jointext(skills,"\n"))

	// Antag record
	var/singleton/cultural_info/faction/affiliation = H?.get_cultural_value(TAG_FACTION)
	set_faction(affiliation?.name || "Unset")
	set_antagRecord(H && H.exploit_record && !jobban_isbanned(H, "Records") ? html_decode(H.exploit_record) : "")

/datum/computer_file/report/crew_record/proc/permits_history(datum/job/actor, actor_name, edit)
	var/scope = actor?.service_history_access
	if(!service_name || isnull(scope))
		return FALSE
	if(!edit || scope == ~0)
		return TRUE
	return (scope & service_department) && actor_name && lowertext(trimtext(actor_name)) != lowertext(trimtext(service_name))

/datum/computer_file/report/crew_record/proc/read_history()
	var/savefile/archive = new("data/service_history.sav")
	var/entry
	archive[md5(lowertext(trimtext(service_name)))] >> entry
	return entry || ""

/datum/computer_file/report/crew_record/proc/save_history(previous, entry)
	if(read_history() != previous)
		return FALSE
	var/savefile/archive = new("data/service_history.sav")
	archive[md5(lowertext(trimtext(service_name)))] << entry
	archive.Flush()
	return TRUE

// Global methods
// Used by character creation to create a record for new arrivals.
/proc/CreateModularRecord(mob/living/carbon/human/H, datum/job/crew_job)
	var/datum/computer_file/report/crew_record/CR = new/datum/computer_file/report/crew_record()
	CR.load_from_mob(H)
	if(crew_job)
		CR.service_name = H.service_name
		CR.service_department = crew_job.department_flag

	//ensure we don't get duplicated records
	for (var/datum/computer_file/report/crew_record/record as anything in GLOB.all_crew_records)
		if ((crew_job || !record.service_name) && CR.get_name() == record.get_name())
			qdel(record)

	GLOB.all_crew_records.Add(CR)
	return CR

// Gets crew records filtered by set of positions
/proc/department_crew_manifest(list/filter_positions, blacklist = FALSE)
	RETURN_TYPE(/list)
	var/list/matches = list()
	for(var/datum/computer_file/report/crew_record/CR in GLOB.all_crew_records)
		var/rank = CR.get_job()
		if(blacklist)
			if(!(rank in filter_positions))
				matches.Add(CR)
		else
			if(rank in filter_positions)
				matches.Add(CR)
	return matches

// Simple record to HTML (for paper purposes) conversion.
// Not visually that nice, but it gets the work done, feel free to tweak it visually
/proc/record_to_html(datum/computer_file/report/crew_record/CR, access)
	var/dat = "<tt><H2>RECORD DATABASE DATA DUMP</H2><i>Generated on: [stationdate2text()] [stationtime2text()]</i><br>******************************<br>"
	dat += "<table>"
	for(var/datum/report_field/F in CR.fields)
		if(F.verify_access(access))
			dat += "<tr><td><b>[F.display_name()]</b>"
			if(F.needs_big_box)
				dat += "<tr>"
			dat += "<td>[F.get_value()]"
	dat += "</tt>"
	return dat


/proc/get_crewmember_record(name)
	RETURN_TYPE(/datum/computer_file/report/crew_record)
	for (var/datum/computer_file/report/crew_record/record as anything in GLOB.all_crew_records)
		var/record_name = record?.get_name()
		if (record_name && html_decode(record_name) == name)
			return record


/proc/GetAssignment(mob/living/carbon/human/H)
	if(!H)
		return "Unassigned"
	if(!H.mind)
		return H.job
	if(H.mind.role_alt_title)
		return H.mind.role_alt_title
	return H.mind.assigned_role

#define GETTER_SETTER(PATH, KEY) /datum/computer_file/report/crew_record/proc/get_##KEY(){var/datum/report_field/F = locate(/datum/report_field/##PATH/##KEY) in fields; if(F) return F.get_value()} \
/datum/computer_file/report/crew_record/proc/set_##KEY(given_value){var/datum/report_field/F = locate(/datum/report_field/##PATH/##KEY) in fields; if(F) F.set_value(given_value)}
#define SETUP_FIELD(NAME, KEY, PATH, ACCESS, ACCESS_EDIT) GETTER_SETTER(PATH, KEY); /datum/report_field/##PATH/##KEY;\
/datum/computer_file/report/crew_record/generate_fields(){..(); var/datum/report_field/##KEY = add_field(/datum/report_field/##PATH/##KEY, ##NAME);\
KEY.set_access(ACCESS, ACCESS_EDIT || ACCESS || access_bridge)}

// Fear not the preprocessor, for it is a friend. To add a field, use one of these, depending on value type and if you need special access to see it.
// It will also create getter/setter procs for record datum, named like /get_[key here]() /set_[key_here](value) e.g. get_name() set_name(value)
// Use getter setters to avoid errors caused by typoing the string key.
#define FIELD_SHORT(NAME, KEY, ACCESS, ACCESS_EDIT) SETUP_FIELD(NAME, KEY, simple_text/crew_record, ACCESS, ACCESS_EDIT)
#define FIELD_LONG(NAME, KEY, ACCESS, ACCESS_EDIT) SETUP_FIELD(NAME, KEY, pencode_text/crew_record, ACCESS, ACCESS_EDIT)
#define FIELD_NUM(NAME, KEY, ACCESS, ACCESS_EDIT) SETUP_FIELD(NAME, KEY, number/crew_record, ACCESS, ACCESS_EDIT)
#define FIELD_LIST(NAME, KEY, OPTIONS, ACCESS, ACCESS_EDIT) FIELD_LIST_EDIT(NAME, KEY, OPTIONS, ACCESS, ACCESS_EDIT)
#define FIELD_LIST_EDIT(NAME, KEY, OPTIONS, ACCESS, ACCESS_EDIT) SETUP_FIELD(NAME, KEY, options/crew_record, ACCESS, ACCESS_EDIT);\
/datum/report_field/options/crew_record/##KEY/get_options(){return OPTIONS}

// GENERIC RECORDS
FIELD_SHORT("Name", name, null, access_change_ids)
FIELD_SHORT("Formal Name", formal_name, null, access_change_ids)
FIELD_SHORT("Job", job, null, access_change_ids)
FIELD_LIST("Pronouns", sex, record_pronouns(), null, access_change_ids)
FIELD_NUM("Age", age, null, access_change_ids)
FIELD_LIST_EDIT("Status", status, GLOB.physical_statuses, null, access_medical)

FIELD_SHORT("Species",species, null, access_change_ids)

FIELD_LONG("Public Entry", public_record, null, access_bridge)

// MEDICAL RECORDS
FIELD_LIST("Blood Type", bloodtype, GLOB.blood_types, access_medical, access_medical)
FIELD_LONG("Medicae Record", medRecord, access_medical, access_medical)
FIELD_LONG("Known Implants", implants, access_medical, access_medical)

// SECURITY RECORDS
FIELD_LIST("Criminal Status", criminalStatus, GLOB.security_statuses, access_restricted, access_restricted)
FIELD_SHORT("DNA", dna, access_restricted, access_restricted)
FIELD_SHORT("Fingerprint", fingerprint, access_restricted, access_restricted)

// EMPLOYMENT RECORDS
FIELD_SHORT("Origin", homeSystem, access_bridge, access_change_ids)
FIELD_LONG("Qualifications", skillset, access_bridge, access_bridge)

// ANTAG RECORDS
FIELD_SHORT("Faction", faction, access_syndicate, access_syndicate)
FIELD_LONG("Exploitable Information", antagRecord, access_syndicate, access_syndicate)

/datum/report_field/options/crew_record/sex/proc/record_pronouns()
	. = list()
	. |= "Unset"
	for(var/entry in GLOB.pronouns.by_key)
		var/datum/pronouns/P = GLOB.pronouns.by_key[entry]
		. |= P.formal_term

#undef GETTER_SETTER
#undef SETUP_FIELD
#undef FIELD_SHORT
#undef FIELD_LONG
#undef FIELD_NUM
#undef FIELD_LIST
#undef FIELD_LIST_EDIT
