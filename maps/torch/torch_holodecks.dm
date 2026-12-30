
/datum/map/torch

	holodeck_programs = list(
		"emptycourt"       = new/datum/holodeck_program(/area/holodeck/source_emptycourt),
		"boxingcourt"      = new/datum/holodeck_program(/area/holodeck/source_boxingcourt),
		"basketball"       = new/datum/holodeck_program(/area/holodeck/source_basketball),
		"thunderdomecourt" = new/datum/holodeck_program(/area/holodeck/source_thunderdomecourt),
		"beach"            = new/datum/holodeck_program(/area/holodeck/source_beach),
		"desert"           = new/datum/holodeck_program(/area/holodeck/source_desert,
														list(
															'sound/effects/wind/wind_2_1.ogg',
											 				'sound/effects/wind/wind_2_2.ogg',
											 				'sound/effects/wind/wind_3_1.ogg',
											 				'sound/effects/wind/wind_4_1.ogg',
											 				'sound/effects/wind/wind_4_2.ogg',
											 				'sound/effects/wind/wind_5_1.ogg'
												 			)
		 												),
		"snowfield"        = new/datum/holodeck_program(/area/holodeck/source_snowfield,
														list(
															'sound/effects/wind/wind_2_1.ogg',
											 				'sound/effects/wind/wind_2_2.ogg',
											 				'sound/effects/wind/wind_3_1.ogg',
											 				'sound/effects/wind/wind_4_1.ogg',
											 				'sound/effects/wind/wind_4_2.ogg',
											 				'sound/effects/wind/wind_5_1.ogg'
												 			)
		 												),
		"space"            = new/datum/holodeck_program(/area/holodeck/source_space),
		"picnicarea"       = new/datum/holodeck_program(/area/holodeck/source_picnicarea),
		"theatre"          = new/datum/holodeck_program(/area/holodeck/source_theatre),
		"meetinghall"      = new/datum/holodeck_program(/area/holodeck/source_meetinghall),
		"courtroom"        = new/datum/holodeck_program(/area/holodeck/source_courtroom),
		"volleyball"        = new/datum/holodeck_program(/area/holodeck/source_volleyball),
		"cafe"             = new/datum/holodeck_program(/area/holodeck/source_cafe),
		"temple"           = new/datum/holodeck_program(/area/holodeck/source_temple),
		"plaza"            = new/datum/holodeck_program(/area/holodeck/source_plaza),
		"turnoff"          = new/datum/holodeck_program(/area/holodeck/source_plating, list())
	)

	holodeck_supported_programs = list(

		"TorchMainPrograms" = list(
			"Basketball Court"  = "basketball",
			"Beach"             = "beach",
			"Boxing Ring"       = "boxingcourt",
			"Cafe"              = "cafe",
			"Courtroom"         = "courtroom",
			"Desert"            = "desert",
			"Empty Court"       = "emptycourt",
			"Meeting Hall"      = "meetinghall",
			"Picnic Area"       = "picnicarea",
			"Snow Field"        = "snowfield",
			"Space"             = "space",
			"Theatre"           = "theatre",
			"Thunderdome Court" = "thunderdomecourt",
			"Volleyball Court"   = "volleyball",
			"Bathhouse"         = "temple",
			"Plaza"             = "plaza"
		)

	)
