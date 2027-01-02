/datum/job/magos_explorator
	spawn_species = SPECIES_MAGOS_EXPLORATOR
	title = "Magos Explorator"
	receives_vending_income = TRUE
	supervisors = "the Mechanicus and at times the Rogue Trader"
	department = "Mechanicus"
	department_flag = ENG
	starting_money = 3000
	minimum_character_age = list(SPECIES_HUMAN = 31)
	ideal_character_age = 40
	minimal_player_age = 4
	total_positions = 1
	spawn_positions = 1
	outfit_type = /singleton/hierarchy/outfit/job/torch/crew/command/chief_engineer
	allowed_branches = list(
		/datum/mil_branch/civilian
	)
	allowed_ranks = list(
		/datum/mil_rank/civ/civ
	)
	attribute_points = 20
	combat_points = 8
	skill_points = 28
	min_skill = list(
		SKILL_DEXTERITY = SKILL_EXPERIENCED,
		SKILL_WILLPOWER = SKILL_EXPERIENCED,
		SKILL_COOKING = SKILL_BASIC,
		SKILL_STRENGTH = SKILL_TRAINED,
		SKILL_EVA = SKILL_TRAINED,
		SKILL_COMBAT = SKILL_EXPERIENCED,
		SKILL_GUNS = SKILL_EXPERIENCED,
		SKILL_FORENSICS = SKILL_EXPERIENCED,
		SKILL_DEVICES = SKILL_MASTER,
		SKILL_PILOT = SKILL_EXPERIENCED,
		SKILL_COMPUTER = SKILL_MASTER,
		SKILL_CONSTRUCTION = SKILL_MASTER,
		SKILL_ELECTRICAL = SKILL_MASTER,
		SKILL_MEDICAL = SKILL_EXPERIENCED,
		SKILL_CHEMISTRY = SKILL_EXPERIENCED,
		SKILL_ANATOMY = SKILL_EXPERIENCED,
		SKILL_ENGINES = SKILL_MASTER
	)

	max_skill = list(	SKILL_MEDICAL = SKILL_EXPERIENCED,
						SKILL_DEVICES = SKILL_MAX,
						SKILL_COMPUTER = SKILL_MAX,
						SKILL_ELECTRICAL = SKILL_MAX,
						SKILL_CONSTRUCTION = SKILL_MAX,
						SKILL_STRENGTH = SKILL_MASTER,
						SKILL_ANATOMY = SKILL_EXPERIENCED,
						SKILL_GUNS = SKILL_MASTER,
						SKILL_FORENSICS = SKILL_EXPERIENCED,
						SKILL_COMBAT = SKILL_LEGEND,
						SKILL_ENGINES = SKILL_MAX,
						SKILL_PILOT = SKILL_MASTER,
						SKILL_CHEMISTRY = SKILL_MASTER)

	access = list(
		access_dauntless, access_guppy, access_guppy_helm, access_restricted, access_restricted_command, access_mechanicus, access_mechanicus_command, access_medical,
		access_medical_command, access_magos, access_bridge)

	software_on_spawn = list(/datum/computer_file/program/comm,
							 /datum/computer_file/program/ntnetmonitor,
							 /datum/computer_file/program/power_monitor,
							 /datum/computer_file/program/supermatter_monitor,
							 /datum/computer_file/program/alarm_monitor,
							 /datum/computer_file/program/atmos_control,
							 /datum/computer_file/program/rcon_console,
							 /datum/computer_file/program/camera_monitor,
							 /datum/computer_file/program/shields_monitor,
							 /datum/computer_file/program/reports)

/datum/job/magos_explorator/equip(mob/living/carbon/human/H)
	..()
	var/current_name = H.real_name
	var/current_title = trimtext(H.mind.role_alt_title)
	H.voice_in_head(pick(GLOB.lone_thoughts))
	H.verbs += /mob/living/proc/set_ambition
	if(current_title && (H.mind.role_alt_title in alt_titles))
		current_title = trimtext(H.mind.role_alt_title) // Use alt_title if selected
	else
		current_title = title // use default title
	H.fully_replace_character_name("Magos Explorator [current_name]")
	H.say(":e Memory cache integrity at 87%... Motive force appeased. Security apparatis functional. Non organics uncorrupted.")
	to_chat(H, "<span class='notice'><b><font size=2>[current_title]<br>[get_description_blurb()]</font></b></span>")
	return

/datum/job/magos_explorator/get_description_blurb()
	return "You are the Magos Explorator accompanying the Rogue Trader on their expedition into the Ghoul Stars. The prospect of recovering lost technology and fragments of ancient STCs has warranted the considerable investment of the Adeptus Mechanicus in this venture."


/datum/job/data_smith
	spawn_species = SPECIES_DATASMITH
	title = "Data Smith"
	department = "Mechanicus"
	department_flag = ENG
	total_positions = 2
	spawn_positions = 2
	supervisors = "the Magos Explorator"
	selection_color = "#5b4d20"
	starting_money = 2400
	minimal_player_age = 2
	minimum_character_age = list(SPECIES_HUMAN = 27)
	ideal_character_age = 40
	outfit_type = /singleton/hierarchy/outfit/job/torch/crew/engineering/senior_engineer
	alt_titles = list(
		"Lexmechanic",
		"Genetor",
		"Chymist",
	)
	allowed_branches = list(
		/datum/mil_branch/civilian
	)
	allowed_ranks = list(
		/datum/mil_rank/civ/civ
	)
	title_training = list(
		"Lexmechanic" = list("Attributes" = 16, SKILL_WILLPOWER = 16),
		"Genetor" = list("Attributes" = 14, SKILL_DEXTERITY = 16),
		"Chymist" = list("Attributes" = 14, SKILL_DEXTERITY = 16)
	)
	attribute_points = 20
	combat_points = 8
	skill_points = 26
	training_specialties = list(SKILL_DEVICES, SKILL_CONSTRUCTION, SKILL_ELECTRICAL, SKILL_ENGINES)
	min_skill = list(
		SKILL_DEXTERITY = SKILL_EXPERIENCED,
		SKILL_WILLPOWER = SKILL_EXPERIENCED,
		SKILL_COOKING = SKILL_BASIC,
		SKILL_STRENGTH = SKILL_TRAINED,
		SKILL_GUNS = SKILL_EXPERIENCED,
		SKILL_DEVICES = SKILL_MASTER,
		SKILL_COMPUTER = SKILL_MASTER,
		SKILL_CONSTRUCTION = SKILL_EXPERIENCED,
		SKILL_ELECTRICAL = SKILL_EXPERIENCED,
		SKILL_MEDICAL = SKILL_EXPERIENCED,
		SKILL_CHEMISTRY = SKILL_EXPERIENCED,
		SKILL_ANATOMY = SKILL_EXPERIENCED,
		SKILL_ENGINES = SKILL_EXPERIENCED
	)

	max_skill = list(	SKILL_MEDICAL = SKILL_EXPERIENCED,
						SKILL_DEVICES = SKILL_MAX,
						SKILL_COMPUTER = SKILL_MAX,
						SKILL_ELECTRICAL = SKILL_MAX,
						SKILL_CONSTRUCTION = SKILL_MAX,
						SKILL_ANATOMY = SKILL_EXPERIENCED,
						SKILL_GUNS = SKILL_MASTER,
						SKILL_FORENSICS = SKILL_EXPERIENCED,
						SKILL_COMBAT = SKILL_MASTER,
						SKILL_ENGINES = SKILL_MAX,
						SKILL_PILOT = SKILL_MASTER,
						SKILL_CHEMISTRY = SKILL_MASTER)

	access = list(
		access_dauntless, access_guppy, access_guppy_helm, access_restricted, access_restricted_command, access_mechanicus, access_mechanicus_command, access_medical,
		access_medical_command, access_bridge)

	software_on_spawn = list(/datum/computer_file/program/power_monitor,
							 /datum/computer_file/program/supermatter_monitor,
							 /datum/computer_file/program/alarm_monitor,
							 /datum/computer_file/program/atmos_control,
							 /datum/computer_file/program/rcon_console,
							 /datum/computer_file/program/camera_monitor,
							 /datum/computer_file/program/shields_monitor)

/datum/job/data_smith/get_description_blurb()
	return "You are a senior Tech-Priest in the service of the Magos Explorator, typically entrusted with overseeing research aboard the Dauntless."

/datum/job/data_smith/equip(mob/living/carbon/human/H)
	..()
	var/current_name = H.real_name
	var/current_title = trimtext(H.mind.role_alt_title)
	H.voice_in_head(pick(GLOB.lone_thoughts))
	H.verbs += /mob/living/proc/set_ambition
	if(current_title && (H.mind.role_alt_title in alt_titles))
		current_title = trimtext(H.mind.role_alt_title) // Use alt_title if selected
	else
		current_title = title // use default title
	H.fully_replace_character_name("[current_title] [current_name]")
	H.say(":e OMVISS1@H &(47*TECHNICA)B(ADMECH)... transponder signal active.")
	to_chat(H, "<span class='notice'><b><font size=2>[current_title]<br>[get_description_blurb()]</font></b></span>")
	return

/datum/job/tech_priest
	spawn_species = SPECIES_TECHPRIEST
	title = "Enginseer"
	total_positions = 3
	spawn_positions = 3
	department = "Mechanicus"
	department_flag = ENG
	selection_color = "#5b4d20"
	supervisors = "the Magos Explorator"
	starting_money = 1800
	minimal_player_age = 1
	minimum_character_age = list(SPECIES_HUMAN = 19)
	ideal_character_age = 30
	alt_titles = list(
		"Fabricator",
		"Artificer",
		)
	outfit_type = /singleton/hierarchy/outfit/job/torch/crew/engineering/engineer
	allowed_branches = list(
		/datum/mil_branch/civilian
	)
	allowed_ranks = list(
		/datum/mil_rank/civ/civ
	)
	title_training = list(
		"Fabricator" = list("Attributes" = 16, SKILL_STRENGTH = 12),
		"Artificer" = list("Attributes" = 14, SKILL_DEXTERITY = 16)
	)
	attribute_points = 20
	combat_points = 8
	skill_points = 28
	training_specialties = list(SKILL_COMPUTER, SKILL_CONSTRUCTION, SKILL_ENGINES, SKILL_DEVICES)
	min_skill = list(
		SKILL_DEXTERITY = SKILL_EXPERIENCED,
		SKILL_WILLPOWER = SKILL_EXPERIENCED,
		SKILL_COOKING = SKILL_BASIC,
		SKILL_STRENGTH = SKILL_TRAINED,
		SKILL_EVA = SKILL_TRAINED,
		SKILL_GUNS = SKILL_EXPERIENCED,
		SKILL_DEVICES = SKILL_EXPERIENCED,
		SKILL_COMPUTER = SKILL_EXPERIENCED,
		SKILL_CONSTRUCTION = SKILL_EXPERIENCED,
		SKILL_ELECTRICAL = SKILL_MASTER,
		SKILL_MEDICAL = SKILL_TRAINED,
		SKILL_CHEMISTRY = SKILL_TRAINED,
		SKILL_ANATOMY = SKILL_TRAINED,
		SKILL_ENGINES = SKILL_MASTER
	)

	max_skill = list(	SKILL_DEVICES = SKILL_MAX,
						SKILL_COMPUTER = SKILL_MAX,
						SKILL_ELECTRICAL = SKILL_MAX,
						SKILL_CONSTRUCTION = SKILL_MAX,
						SKILL_GUNS = SKILL_MASTER,
						SKILL_COMBAT = SKILL_MASTER,
						SKILL_ENGINES = SKILL_MAX,
						SKILL_PILOT = SKILL_MASTER)

	access = list(
		access_dauntless, access_guppy, access_guppy_helm, access_restricted, access_restricted_command, access_mechanicus, access_mechanicus_command, access_medical,
		access_medical_command)

	software_on_spawn = list(/datum/computer_file/program/power_monitor,
							 /datum/computer_file/program/supermatter_monitor,
							 /datum/computer_file/program/alarm_monitor,
							 /datum/computer_file/program/atmos_control,
							 /datum/computer_file/program/rcon_console,
							 /datum/computer_file/program/camera_monitor,
							 /datum/computer_file/program/shields_monitor)

/datum/job/tech_priest/get_description_blurb()
	return "You are a junior Tech-Priest of the Adeptus Mechanicus serving aboard the Dauntless under the Magos Explorator."

/datum/job/tech_priest/equip(mob/living/carbon/human/H)
	..()
	var/current_name = H.real_name
	var/current_title = trimtext(H.mind.role_alt_title)
	H.voice_in_head(pick(GLOB.lone_thoughts))
	if(current_title && (H.mind.role_alt_title in alt_titles))
		current_title = trimtext(H.mind.role_alt_title) // Use alt_title if selected
	else
		current_title = title // use default title
	H.fully_replace_character_name("[current_title] [current_name]")
	H.say(":e OMVISS1@H &(47*TECHNICA)B(ADMECH)... transponder signal active.")
	to_chat(H, "<span class='notice'><b><font size=2>[current_title]<br>[get_description_blurb()]</font></b></span>")
	return

/datum/job/bondsman
	starting_money = 250
	title = "Bondsman"
	department = "Mechanicus"
	department_flag = ENG
	total_positions = 3
	spawn_positions = 3
	supervisors = "the Mechanicus and Rogue Trader"
	selection_color = "#5b4d20"
	minimum_character_age = list(SPECIES_HUMAN = 18)
	ideal_character_age = 20

	outfit_type = /singleton/hierarchy/outfit/job/torch/crew/engineering/bondsman
	allowed_branches = list(
		/datum/mil_branch/civilian
	)
	allowed_ranks = list(
		/datum/mil_rank/civ/civ
	)

	attribute_points = 20
	combat_points = 12
	skill_points = 16
	min_skill = list(
		SKILL_STRENGTH = SKILL_EXPERIENCED,
		SKILL_EVA = SKILL_TRAINED,
		SKILL_COMBAT = SKILL_TRAINED,
		SKILL_VIGOR = SKILL_EXPERIENCED,
		SKILL_CONSTRUCTION = SKILL_EXPERIENCED,
		SKILL_ELECTRICAL = SKILL_EXPERIENCED,
		SKILL_ENGINES = SKILL_EXPERIENCED
	)

	max_skill = list(	SKILL_CONSTRUCTION = SKILL_MAX,
						SKILL_VIGOR = SKILL_DEMIGOD)

	access = list(
		access_dauntless, access_guppy, access_guppy_helm, access_restricted, access_mechanicus, access_medical)

	software_on_spawn = list(/datum/computer_file/program/power_monitor,
							 /datum/computer_file/program/alarm_monitor,
							 /datum/computer_file/program/camera_monitor)

/datum/job/bondsman/get_description_blurb()
	return "You are lifebonded to the Magos Explorator and thereby in service to the Tech-Priests of the Adeptus Mechanicus."

/datum/job/bondsman/equip(mob/living/carbon/human/H)
	..()
	H.install_dice()
	H.GrantTrait(/singleton/trait/general/pain_tolerance, TRAIT_LEVEL_MINOR, type)
	H.GrantTrait(/singleton/trait/general/hard_labour, TRAIT_LEVEL_EXISTS, type)
	var/current_name = H.real_name
	var/current_title = trimtext(H.mind.role_alt_title)
	H.voice_in_head(pick(GLOB.lone_thoughts))
	if(current_title && (H.mind.role_alt_title in alt_titles))
		current_title = trimtext(H.mind.role_alt_title) // Use alt_title if selected
	else
		current_title = title // use default title
	H.fully_replace_character_name("[current_name]")
	H.say(":e OMVISS1@H &(47*INDENTURED)B(X1HK)... transponder signal active.")
	to_chat(H, "<span class='notice'><b><font size=2>[current_title]<br>[get_description_blurb()]</font></b></span>")
	return

/datum/job/roboticist
	title = "Roboticist"
	department = "Mechanicus"
	department_flag = ENG|ROB

	total_positions = 2
	spawn_positions = 2
	minimal_player_age = 0
	minimum_character_age = list(SPECIES_HUMAN = 25)
	supervisors = "the Chief Engineer."
	selection_color = "#5b4d20"
	starting_money = 1800
	alt_titles = list(
		"Mechsuit Technician")
	outfit_type = /singleton/hierarchy/outfit/job/torch/crew/engineering/roboticist
	allowed_branches = list(
		/datum/mil_branch/civilian
	)
	allowed_ranks = list(
		/datum/mil_rank/civ/civ
	)
	attribute_points = 32
	combat_points = 12
	skill_points = 60
	min_skill = list( // 20 points
		SKILL_COMPUTER = SKILL_TRAINED, // 2 points
		SKILL_DEVICES = SKILL_EXPERIENCED, // 4 points
		SKILL_EVA = SKILL_TRAINED, // 2 points
		SKILL_ANATOMY = SKILL_TRAINED, // 8 points
		SKILL_CONSTRUCTION = SKILL_BASIC, // 2 points
		SKILL_ELECTRICAL = SKILL_BASIC, // 2 points
	)

	max_skill = list(   SKILL_CONSTRUCTION = SKILL_MAX,
	                    SKILL_ELECTRICAL   = SKILL_MAX,
	                    SKILL_ENGINES      = SKILL_EXPERIENCED,
	                    SKILL_DEVICES      = SKILL_MAX,
	                    SKILL_MEDICAL      = SKILL_EXPERIENCED,
	                    SKILL_ANATOMY      = SKILL_EXPERIENCED)

	access = list(
		access_robotics, access_mechanicus, access_solgov_crew, access_network, access_radio_eng
	)

/datum/job/roboticist/get_description_blurb()
	return "You are the Roboticist. You are responsible for repairing, upgrading and handling ship synthetics (like robots). You are also responsible for the production of exosuits(mechs) and bots for various departments. You answer to the Chief Engineer."
