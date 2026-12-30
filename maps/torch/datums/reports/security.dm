
#define SECURITY_REPORT_STAFF list(list(/datum/job/guard_captain, /datum/job/enforcer_sergeant, /datum/job/enforcer))

/datum/computer_file/report/recipient/sec
	logo = "\[solcrest\]"

/datum/computer_file/report/recipient/sec/New()
	..()
	set_access(SECURITY_REPORT_STAFF)
	set_access(access_roguetrader, override = 0)

/datum/computer_file/report/recipient/sec/incident
	form_name = "IMP-SEC-01"
	title = "Security Incident Report"
	available_on_ntnet = TRUE

/datum/computer_file/report/recipient/sec/incident/generate_fields()
	..()
	add_field(/datum/report_field/text_label/header, "Dauntless Security Department")
	add_field(/datum/report_field/text_label/instruction, "The attending officer must sign and submit this report before the end of the watch.")
	add_field(/datum/report_field/people/from_manifest, "Reporting Security Personnel")
	add_field(/datum/report_field/simple_text, "Offense/Incident Type")
	add_field(/datum/report_field/date, "Date")
	add_field(/datum/report_field/time, "Time of incident")
	add_field(/datum/report_field/people/list_from_manifest, "Assisting Security Personnel")
	add_field(/datum/report_field/simple_text, "Location")
	add_field(/datum/report_field/text_label/instruction, "(V-Victim, S-Suspect, W-Witness, M-Missing, A-Arrested, RP-Reporting Person, D-Deceased)")
	add_field(/datum/report_field/pencode_text, "Personnel involved in Incident")
	add_field(/datum/report_field/text_label/instruction, "(D-Damaged, E-Evidence, L-Lost, R-Recovered, S-Stolen)")
	add_field(/datum/report_field/pencode_text, "Description of Items/Property")
	add_field(/datum/report_field/pencode_text, "Narrative")
	add_field(/datum/report_field/signature, "Reporting Security Personnel's signature")
	set_access(access_edit = SECURITY_REPORT_STAFF)

/datum/computer_file/report/recipient/sec/investigation
	form_name = "IMP-SEC-02"
	title = "Investigation Report"
	available_on_ntnet = TRUE

/datum/computer_file/report/recipient/sec/investigation/generate_fields()
	..()
	add_field(/datum/report_field/text_label/header, "Dauntless Security Department")
	add_field(/datum/report_field/text_label/instruction, "For internal use only.")
	add_field(/datum/report_field/people/from_manifest, "Name")
	add_field(/datum/report_field/date, "Date")
	add_field(/datum/report_field/time, "Time")
	add_field(/datum/report_field/simple_text, "Case name")
	add_field(/datum/report_field/pencode_text, "Summary")
	add_field(/datum/report_field/pencode_text, "Observations")
	add_field(/datum/report_field/signature, "Signature")
	set_access(access_edit = SECURITY_REPORT_STAFF)

/datum/computer_file/report/recipient/sec/evidence
	form_name = "IMP-SEC-02b"
	title = "Evidence and Property Form"
	available_on_ntnet = TRUE

/datum/computer_file/report/recipient/sec/evidence/generate_fields()
	..()
	var/datum/report_field/temp_field
	add_field(/datum/report_field/text_label/header, "Dauntless Security Department")
	add_field(/datum/report_field/date, "Date")
	add_field(/datum/report_field/time, "Time")
	add_field(/datum/report_field/people/from_manifest, "Confiscated from")
	add_field(/datum/report_field/pencode_text, "List of items in custody/evidence lockup")
	set_access(access_edit = SECURITY_REPORT_STAFF)
	temp_field = add_field(/datum/report_field/signature, "Deck Sergeant's signature")
	temp_field.set_access(access_edit = /datum/job/enforcer_sergeant)
	temp_field = add_field(/datum/report_field/signature, "Investigating officer's signature")
	temp_field.set_access(access_edit = SECURITY_REPORT_STAFF)

/datum/computer_file/report/recipient/sec/statement
	form_name = "IMP-SEC-02c"
	title = "Written Statement"
	available_on_ntnet = TRUE

/datum/computer_file/report/recipient/sec/statement/generate_fields()
	..()
	add_field(/datum/report_field/text_label/header, "Dauntless Security Department")
	add_field(/datum/report_field/text_label/instruction, "Give your account of the incident in your own words.")
	add_field(/datum/report_field/people/from_manifest, "Submitting Individual")
	add_field(/datum/report_field/simple_text, "Offense/Incident Type")
	add_field(/datum/report_field/date, "Date")
	add_field(/datum/report_field/time, "Time of incident")
	add_field(/datum/report_field/simple_text, "Location")
	add_field(/datum/report_field/text_label/instruction, "(V-Victim, S-Suspect, W-Witness, M-Missing, A-Arrested, RP-Reporting Person, D-Deceased)")
	add_field(/datum/report_field/pencode_text, "Personnel involved in Incident")
	add_field(/datum/report_field/text_label/instruction, "(D-Damaged, E-Evidence, L-Lost, R-Recovered, S-Stolen)")
	add_field(/datum/report_field/pencode_text, "Description of Items/Property")
	add_field(/datum/report_field/pencode_text, "Narrative")
	add_field(/datum/report_field/text_label/instruction, "I swear that I have given this statement freely and that it is true to the best of my knowledge. I understand that false testimony is punishable under shipboard law.")
	add_field(/datum/report_field/signature, "Signature")
	set_access(access_edit = SECURITY_REPORT_STAFF)

/datum/computer_file/report/recipient/sec/arrest
	form_name = "IMP-SEC-03"
	title = "Arrest Report"
	available_on_ntnet = TRUE

/datum/computer_file/report/recipient/sec/arrest/generate_fields()
	..()
	add_field(/datum/report_field/text_label/header, "Dauntless Security Department")
	add_field(/datum/report_field/text_label/instruction, "The arresting officer or Deck Sergeant must sign and submit this report before the end of the watch.")
	add_field(/datum/report_field/people/from_manifest, "Booking Security Personnel")
	add_field(/datum/report_field/people/list_from_manifest, "Arresting Security Personnel")
	add_field(/datum/report_field/date, "Date")
	add_field(/datum/report_field/time, "Time of incident")
	add_field(/datum/report_field/people/from_manifest, "Arrrested Individual")
	add_field(/datum/report_field/simple_text, "Charges")
	add_field(/datum/report_field/simple_text, "Sentence")
	add_field(/datum/report_field/simple_text, "Sentence")
	add_field(/datum/report_field/pencode_text, "Personal Property held for Safekeep")
	add_field(/datum/report_field/text_label/instruction, "The following eight questions are to be answered in YES/NO format")
	add_field(/datum/report_field/simple_text, "Escape Risk?")
	add_field(/datum/report_field/simple_text, "Suicide Risk?")
	add_field(/datum/report_field/simple_text, "Warrant Presented?")
	add_field(/datum/report_field/simple_text, "Advised of Rights?")
	add_field(/datum/report_field/simple_text, "Searched?")
	add_field(/datum/report_field/simple_text, "Provided an Opportunity for Statement?")
	add_field(/datum/report_field/simple_text, "Suit Sensors locked to MAX?")
	add_field(/datum/report_field/simple_text, "If needed, provided timely medical aid?")
	add_field(/datum/report_field/simple_text, "IF YES, what injuries are pre-existing?")
	add_field(/datum/report_field/text_label/instruction, "Submit this report to the Captain or Deck Sergeant for review.")
	add_field(/datum/report_field/signature, "Reporting Security Personnel's signature")
	set_access(access_edit = SECURITY_REPORT_STAFF)

/datum/computer_file/report/recipient/sec/restraining
	form_name = "IMP-SEC-04"
	title = "Restraining Order"
	available_on_ntnet = TRUE

/datum/computer_file/report/recipient/sec/restraining/generate_fields()
	..()
	add_field(/datum/report_field/text_label/header, "Dauntless Security Department")
	add_field(/datum/report_field/text_label/instruction, "The Captain, Seneschal or Rogue Trader must sign and submit this order. Stamp all paper copies.")
	add_field(/datum/report_field/people/from_manifest, "Protected party")
	add_field(/datum/report_field/people/from_manifest, "Subject(s)")
	add_field(/datum/report_field/date, "Date Effective")
	add_field(/datum/report_field/time, "Time Effective")
	add_field(/datum/report_field/text_label/instruction, "The subject shall neither threaten nor harass the protected party, enter their workplace, nor approach within 20 metres. Contact requires leave of the Captain, Seneschal, Rogue Trader or their appointed deputy. Breach of this order is grounds for arrest.")
	add_field(/datum/report_field/signature, "Submitting Officer's signature")
	set_access(access_edit = list(list(/datum/job/guard_captain, /datum/job/seneschal, /datum/job/rogue_trader)))

#undef SECURITY_REPORT_STAFF
