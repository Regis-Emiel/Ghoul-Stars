
/datum/computer_file/report/recipient/crew_transfer
	form_name = "CTA-IMP-01"
	title = "Application for Reassignment"
	logo = "\[solcrest\]\[logo\]"
	available_on_ntnet = TRUE

/datum/computer_file/report/recipient/crew_transfer/generate_fields()
	..()
	var/list/command_fields = list()
	add_field(/datum/report_field/text_label/header, "Dauntless - Office of the Seneschal")
	add_field(/datum/report_field/people/from_manifest, "Name of Seneschal")
	add_field(/datum/report_field/people/from_manifest, "Name (applicant)", required = 1)
	add_field(/datum/report_field/date, "Date filed")
	add_field(/datum/report_field/time, "Time filed")
	add_field(/datum/report_field/simple_text, "Present position")
	add_field(/datum/report_field/simple_text, "Requested position")
	add_field(/datum/report_field/pencode_text, "Reason stated")
	add_field(/datum/report_field/text_label/instruction, "Both signatures must be legible.")
	add_field(/datum/report_field/signature, "Applicant signature")
	command_fields += add_field(/datum/report_field/signature, "Seneschal's signature")
	command_fields += add_field(/datum/report_field/number, "Number of personnel in present/previous position")
	command_fields += add_field(/datum/report_field/number, "Number of personnel in requested position")
	command_fields += add_field(/datum/report_field/options/yes_no, "Approved")
	for(var/datum/report_field/field in command_fields)
		field.set_access(access_edit = list(list(/datum/job/seneschal, /datum/job/rogue_trader)))

/datum/computer_file/report/recipient/access_modification
	form_name = "AMA-IMP-02"
	title = "Application for Security Clearance"
	logo = "\[solcrest\]\[logo\]"
	available_on_ntnet = TRUE

/datum/computer_file/report/recipient/access_modification/generate_fields()
	..()
	var/list/command_fields = list()
	add_field(/datum/report_field/text_label/header, "Dauntless - Office of the Seneschal")
	add_field(/datum/report_field/people/from_manifest, "Name of Seneschal")
	add_field(/datum/report_field/people/from_manifest, "Name (applicant)", required = 1)
	add_field(/datum/report_field/date, "Date filed")
	add_field(/datum/report_field/time, "Time filed")
	add_field(/datum/report_field/simple_text, "Present position")
	add_field(/datum/report_field/simple_text, "Requested access")
	add_field(/datum/report_field/pencode_text, "Reason stated")
	add_field(/datum/report_field/simple_text, "Duration of expanded access")
	add_field(/datum/report_field/text_label/instruction, "Both signatures must be legible.")
	add_field(/datum/report_field/signature, "Applicant signature")
	command_fields += add_field(/datum/report_field/signature, "Seneschal's signature")
	command_fields += add_field(/datum/report_field/number, "Number of personnel in relevant position")
	command_fields += add_field(/datum/report_field/options/yes_no, "Approved")
	for(var/datum/report_field/field in command_fields)
		field.set_access(access_edit = list(list(/datum/job/seneschal, /datum/job/rogue_trader)))
