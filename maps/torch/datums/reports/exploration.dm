/datum/computer_file/report/recipient/exp
	logo = "\[eclogo\]"

/datum/computer_file/report/recipient/exp/fauna
	form_name = "IMP-EXP-19f"
	title = "Xenofauna Report"
	available_on_ntnet = TRUE

/datum/computer_file/report/recipient/exp/fauna/generate_fields()
	..()
	add_field(/datum/report_field/text_label/header, "Dauntless Expeditions")
	add_field(/datum/report_field/text_label/instruction, "Record the following observations for each species encountered.")

	add_field(/datum/report_field/date, "Date")
	add_field(/datum/report_field/people/list_from_manifest, "Personnel Involved")
	add_field(/datum/report_field/pencode_text, "Anatomy/Appearance")
	add_field(/datum/report_field/pencode_text, "Locomotion")
	add_field(/datum/report_field/pencode_text, "Diet")
	add_field(/datum/report_field/pencode_text, "Habitat")
	add_field(/datum/report_field/simple_text, "Homeworld")
	add_field(/datum/report_field/pencode_text, "Behavior")
	add_field(/datum/report_field/pencode_text, "Defense/Offense")
	add_field(/datum/report_field/pencode_text, "Special Characteristic(s)")
	add_field(/datum/report_field/pencode_text, "Classification")

	add_field(/datum/report_field/text_label/instruction, "The Magos Biologis shall fax the approved report to the Seneschal and Rogue Trader. Retain a copy in the expedition records.")

/datum/computer_file/report/recipient/exp/planet
	form_name = "IMP-EXP-17"
	title = "Planetary Survey Report"
	available_on_ntnet = TRUE

/datum/computer_file/report/recipient/exp/planet/generate_fields()
	..()
	add_field(/datum/report_field/text_label/header, "Dauntless Expeditions")
	add_field(/datum/report_field/text_label/instruction, "Complete this survey on return from an uncharted world.")

	add_field(/datum/report_field/date, "Date")
	add_field(/datum/report_field/simple_text, "Planet Name")
	add_field(/datum/report_field/people/list_from_manifest, "Personnel Involved")
	add_field(/datum/report_field/pencode_text, "Terrain Information")
	add_field(/datum/report_field/simple_text, "Habitability")
	add_field(/datum/report_field/pencode_text, "Summary on Fauna")
	add_field(/datum/report_field/pencode_text, "Summary on Flora")
	add_field(/datum/report_field/pencode_text, "Points of Interest")
	add_field(/datum/report_field/pencode_text, "Observations")

	add_field(/datum/report_field/text_label/instruction, "The Magos Explorator shall fax the approved survey to the Seneschal and Rogue Trader. Retain a copy in the expedition records.")

/datum/computer_file/report/recipient/shuttle/post_flight
	logo = "\[eclogo\]"
	form_name = "IMP-EXP-3"
