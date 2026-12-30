
/datum/computer_file/report/recipient/sol
	logo = "\[solcrest\]"
	form_name = "IMP-REP-00"

/datum/computer_file/report/recipient/sol/audit
	form_name = "IMP-REP-12"
	title = "Dauntless Department Audit"
	available_on_ntnet = TRUE

/datum/computer_file/report/recipient/sol/audit/generate_fields()
	add_field(/datum/report_field/date, "Date")
	add_field(/datum/report_field/time, "Time")
	add_field(/datum/report_field/simple_text, "Name of Department")
	add_field(/datum/report_field/pencode_text, "Positive Observations")
	add_field(/datum/report_field/pencode_text, "Negative Observations")
	add_field(/datum/report_field/pencode_text, "Other Notes")
	add_field(/datum/report_field/signature, "Signature")
	add_field(/datum/report_field/options/yes_no, "Approved")
	set_access(access_edit = access_change_ids)

	..()

/datum/computer_file/report/recipient/sol/crewman_incident
	form_name = "IMP-REP-4"
	title = "Crewman Incident Report"
	available_on_ntnet = TRUE

/datum/computer_file/report/recipient/sol/crewman_incident/generate_fields()
	add_field(/datum/report_field/date, "Date")
	add_field(/datum/report_field/time, "Time")
	add_field(/datum/report_field/people/from_manifest, "Crewman Involved in Incident")
	add_field(/datum/report_field/simple_text, "Nature of Incident")
	add_field(/datum/report_field/pencode_text, "Description of incident")
	add_field(/datum/report_field/signature, "Signature")
	add_field(/datum/report_field/options/yes_no, "Approved")
	set_access(access_edit = access_change_ids)
	..()

/datum/computer_file/report/recipient/sol/work_visa
	form_name = "IMP-REP-03b"
	title = "Writ of Employment"
	available_on_ntnet = TRUE

/datum/computer_file/report/recipient/sol/work_visa/generate_fields()
	var/datum/report_field/temp_field
	add_field(/datum/report_field/date, "Date")
	add_field(/datum/report_field/time, "Time")
	add_field(/datum/report_field/people/from_manifest, "Name of recipient")
	add_field(/datum/report_field/simple_text, "Species of Recipient")
	temp_field = add_field(/datum/report_field/signature, "Issuing officer's signature")
	add_field(/datum/report_field/signature, "Recipient's signature")
	var/datum/report_field/approval = add_field(/datum/report_field/options/yes_no, "Approved")
	temp_field.set_access(access_edit = access_change_ids)
	approval.set_access(access_edit = access_change_ids)
	..()
