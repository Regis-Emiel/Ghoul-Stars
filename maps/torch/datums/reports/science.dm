/datum/computer_file/report/recipient/sci/anomaly
	form_name = "IMP-SCI-1546"
	title = "Anomalous Artefact Report"
	logo = "\[eclogo\]\[logo\]"
	available_on_ntnet = TRUE

/datum/computer_file/report/recipient/sci/anomaly/New()
	..()
	set_access(access_mechanicus, access_mechanicus)

/datum/computer_file/report/recipient/sci/anomaly/generate_fields()
	..()
	add_field(/datum/report_field/simple_text, "Vessel", GLOB.using_map.station_name)
	add_field(/datum/report_field/date, "Date")
	add_field(/datum/report_field/time, "Time")
	add_field(/datum/report_field/simple_text, "Index")
	add_field(/datum/report_field/simple_text, "Artefact designation")
	add_field(/datum/report_field/people/from_manifest, "Reporting investigator")
	add_field(/datum/report_field/people/from_manifest, "Supervising Magos Explorator")
	add_field(/datum/report_field/pencode_text, "Containment Procedures")
	add_field(/datum/report_field/pencode_text, "Description")
	add_field(/datum/report_field/simple_text, "Estimated age")
	add_field(/datum/report_field/simple_text, "Threat level")

