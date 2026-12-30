/datum/computer_file/report/recipient/borging
	form_name = "IMP-MECH-09"
	title = "Writ of Servitorisation"
	logo = "\[solcrest\]"
	available_on_ntnet = TRUE

/datum/computer_file/report/recipient/borging/generate_fields()
	..()
	var/list/issuers = list(list(/datum/job/rogue_trader, /datum/job/seneschal))
	var/list/priesthood = list(list(/datum/job/magos_explorator, /datum/job/magos_biologis, /datum/job/tech_priest, /datum/job/data_smith))
	add_field(/datum/report_field/text_label/header, "Dauntless - Office of the Seneschal")
	add_field(/datum/report_field/people/from_manifest, "Subject", required = TRUE)
	add_field(/datum/report_field/date, "Date issued")
	add_field(/datum/report_field/time, "Time issued")
	add_field(/datum/report_field/pencode_text, "Grounds for servitorisation", required = TRUE)
	add_field(/datum/report_field/text_label/instruction, "By authority of the Rogue Trader, the named subject is remanded to the Adeptus Mechanicus for servitorisation.")
	add_field(/datum/report_field/signature, "Issuing authority", required = TRUE)
	set_access(issuers, issuers)
	set_access(priesthood, priesthood, recursive = FALSE, override = FALSE)

	for(var/datum/report_field/field in fields)
		field.set_access(priesthood, override = FALSE)
	var/datum/report_field/attending = add_field(/datum/report_field/signature, "Attending Tech-Priest", required = TRUE)
	attending.set_access(priesthood, priesthood)
	attending.set_access(issuers, override = FALSE)
