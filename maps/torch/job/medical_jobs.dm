/datum/job/magos_biologis
	spawn_species = SPECIES_MAGOS_BIOLOGIS
	title = "Magos Biologis"
	supervisors = "the Rogue Trader and the Machine God"
	starting_money = 2500
	minimal_player_age = 3
	minimum_character_age = list(SPECIES_HUMAN = 25)
	ideal_character_age = 48
	total_positions = 1
	spawn_positions = 1
	department = "Medical"
	department_flag = MED
	outfit_type = /singleton/hierarchy/outfit/job/torch/crew/command/biologis
	allowed_branches = list(
		/datum/mil_branch/civilian
	)
	allowed_ranks = list(
		/datum/mil_rank/civ/civ
	)
	attribute_points = 20
	combat_points = 8
	skill_points = 28
	training_specialties = list(SKILL_DEVICES)
	min_skill = list(
		SKILL_DEXTERITY = SKILL_EXPERIENCED,
		SKILL_WILLPOWER = SKILL_EXPERIENCED,
		SKILL_COOKING = SKILL_BASIC,
		SKILL_STRENGTH = SKILL_TRAINED,
		SKILL_MEDICAL = SKILL_MASTER,
		SKILL_ANATOMY = SKILL_MASTER,
		SKILL_CHEMISTRY = SKILL_MASTER,
		SKILL_GUNS = SKILL_EXPERIENCED,
		SKILL_FORENSICS = SKILL_EXPERIENCED,
		SKILL_DEVICES = SKILL_MASTER,
		SKILL_COMPUTER = SKILL_EXPERIENCED,
		SKILL_CONSTRUCTION = SKILL_EXPERIENCED,
		SKILL_ELECTRICAL = SKILL_EXPERIENCED
	)

	max_skill = list(	SKILL_MEDICAL = SKILL_MAX,
						SKILL_DEVICES = SKILL_MAX,
						SKILL_COMPUTER = SKILL_MASTER,
						SKILL_ELECTRICAL = SKILL_MASTER,
						SKILL_CONSTRUCTION = SKILL_MASTER,
						SKILL_ANATOMY = SKILL_MAX,
						SKILL_GUNS = SKILL_MASTER,
						SKILL_FORENSICS = SKILL_MAX,
						SKILL_CHEMISTRY = SKILL_MAX)

	access = list(
		access_dauntless, access_restricted, access_restricted_command, access_mechanicus, access_mechanicus_command, access_medical,
		access_medical_command, access_magos, access_bridge)

	software_on_spawn = list(/datum/computer_file/program/comm,
							 /datum/computer_file/program/camera_monitor,
							 /datum/computer_file/program/reports)

/datum/job/magos_biologis/get_description_blurb()
	return "You are a Magos Biologis of the Adeptus Mechanicus, specialising in the study of organic life. You have been placed in charge of the infirmary aboard the Dauntless."

/datum/job/magos_biologis/equip(mob/living/carbon/human/H)
	..()
	H.GrantTrait(/singleton/trait/general/triage, TRAIT_LEVEL_EXISTS, type)
	var/current_name = H.real_name
	var/current_title = trimtext(H.mind.role_alt_title)
	H.voice_in_head(pick(GLOB.lone_thoughts))
	if(current_title && (H.mind.role_alt_title in alt_titles))
		current_title = trimtext(H.mind.role_alt_title) // Use alt_title if selected
	else
		current_title = title // use default title
	H.fully_replace_character_name("Magos Biologis [current_name]")
	H.say(":e OMVISS1@H &(47*TECHNICA)B(ADMECH)... transponder signal active.")
	to_chat(H, "<span class='notice'><b><font size=2>[current_title]<br>[get_description_blurb()]</font></b></span>")
	return

/datum/job/sister_hospitaller
	title = "Sister Hospitaller"
	required_gender = FEMALE
	department = "Medical"
	department_flag = MED
	minimal_player_age = 2
	minimum_character_age = list(SPECIES_HUMAN = 24)
	ideal_character_age = 45
	total_positions = 1
	spawn_positions = 1
	supervisors = "the Magos Biologis, Chaplain Militant and Rogue Trader"
	selection_color = "#013d3b"
	starting_money = 1800
	outfit_type = /singleton/hierarchy/outfit/job/torch/crew/medical/hospitaller
	allowed_branches = list(
		/datum/mil_branch/civilian
	)
	allowed_ranks = list(
		/datum/mil_rank/civ/civ
	)
	attribute_points = 20
	combat_points = 12
	skill_points = 16
	training_specialties = list(SKILL_ANATOMY, SKILL_CHEMISTRY)
	min_skill = list(
		SKILL_DEXTERITY = SKILL_EXPERIENCED,
		SKILL_STRENGTH = SKILL_TRAINED,
		SKILL_WILLPOWER = SKILL_MASTER,
		SKILL_MEDICAL = SKILL_MASTER,
		SKILL_ANATOMY = SKILL_EXPERIENCED,
		SKILL_CHEMISTRY = SKILL_EXPERIENCED,
		SKILL_COMBAT = SKILL_EXPERIENCED,
		SKILL_GUNS = SKILL_EXPERIENCED,
		SKILL_FORENSICS = SKILL_EXPERIENCED,
	)

	max_skill = list(	SKILL_MEDICAL = SKILL_MAX,
						SKILL_VIGOR = SKILL_DEMIGOD,
						SKILL_ANATOMY = SKILL_MAX,
						SKILL_GUNS = SKILL_LEGEND,
						SKILL_COMBAT = SKILL_LEGEND,
						SKILL_CHEMISTRY = SKILL_MAX)

	access = list(
		access_dauntless, access_restricted, access_mechanicus, access_medical,
		access_medical_command, access_bridge)

	software_on_spawn = list(/datum/computer_file/program/suit_sensors,
							 /datum/computer_file/program/camera_monitor)
/datum/job/sister_hospitaller/get_description_blurb()
	return "You are a Sister Hospitaller of the Adepta Sororitas, entrusted with the care of the faithful aboard the Dauntless."

/datum/job/sister_hospitaller/equip(mob/living/carbon/human/H)
	..()
	H.GrantTrait(/singleton/trait/general/chaos_discernment, TRAIT_LEVEL_EXISTS, type)
	H.GrantTrait(/singleton/trait/general/consecration, TRAIT_LEVEL_MINOR, type)
	H.equip_to_slot_or_store_or_drop(new /obj/item/card/id/key/grand/reliquary, slot_in_backpack)
	H.GrantTrait(/singleton/trait/general/triage, TRAIT_LEVEL_EXISTS, type)
	H.GrantTrait(/singleton/trait/general/steady, TRAIT_LEVEL_MINOR, type)
	H.GrantTrait(/singleton/trait/general/pain_tolerance, TRAIT_LEVEL_MINOR, type)
	var/current_name = H.real_name
	var/current_title = trimtext(H.mind.role_alt_title)
	H.voice_in_head(pick(GLOB.lone_thoughts))
	H.GrantTrait(/singleton/trait/general/fast, TRAIT_LEVEL_MINOR, type)
	if(current_title && (H.mind.role_alt_title in alt_titles))
		current_title = trimtext(H.mind.role_alt_title) // Use alt_title if selected
	else
		current_title = title // use default title
	H.fully_replace_character_name("[current_title] [current_name]")
	to_chat(H, "<span class='notice'><b><font size=2>[current_title]<br>[get_description_blurb()]</font></b></span>")
	return

/datum/job/pharmacologis
	title = "Pharmacologis"
	department = "Medical"
	department_flag = MED
	total_positions = 1
	spawn_positions = 1
	supervisors = "the Magos Biologis and Rogue Trader"
	selection_color = "#013d3b"
	starting_money = 1800
	minimum_character_age = list(SPECIES_HUMAN = 25)
	ideal_character_age = 30
	minimal_player_age = 1
	alt_titles = list(
		"Senior Medicae",
		"Chief Chirurgeon"
	)
	outfit_type = /singleton/hierarchy/outfit/job/torch/crew/medical/pharmacologis
	allowed_branches = list(/datum/mil_branch/civilian)
	allowed_ranks = list(/datum/mil_rank/civ/civ)
	title_training = list(
		"Chief Chirurgeon" = list("Attributes" = 14, SKILL_DEXTERITY = 16)
	)
	attribute_points = 20
	combat_points = 12
	skill_points = 20
	training_specialties = list(SKILL_ANATOMY)
	min_skill = list(
		SKILL_DEXTERITY = SKILL_EXPERIENCED,
		SKILL_WILLPOWER = SKILL_EXPERIENCED,
		SKILL_MEDICAL = SKILL_MASTER,
		SKILL_ANATOMY = SKILL_EXPERIENCED,
		SKILL_CHEMISTRY = SKILL_MASTER,
		SKILL_FORENSICS = SKILL_EXPERIENCED,
	)

	max_skill = list(	SKILL_MEDICAL = SKILL_MAX,
						SKILL_FORENSICS = SKILL_MAX,
						SKILL_ANATOMY = SKILL_MAX,
						SKILL_CHEMISTRY = SKILL_MAX)

	access = list(
		access_dauntless, access_restricted, access_mechanicus, access_medical,
		access_medical_command)

/datum/job/pharmacologis/get_description_blurb()
	return "You are an experienced Medicae serving aboard the Dauntless."

/datum/job/pharmacologis/equip(mob/living/carbon/human/H)
	..()
	H.GrantTrait(/singleton/trait/general/triage, TRAIT_LEVEL_EXISTS, type)
	var/current_name = H.real_name
	var/current_title = trimtext(H.mind.role_alt_title)
	H.voice_in_head(pick(GLOB.lone_thoughts))
	if(current_title && (H.mind.role_alt_title in alt_titles))
		current_title = trimtext(H.mind.role_alt_title) // Use alt_title if selected
	else
		current_title = title // use default title
	H.fully_replace_character_name("[current_title] [current_name]")
	to_chat(H, "<span class='notice'><b><font size=2>[current_title]<br>[get_description_blurb()]</font></b></span>")
	return

/datum/job/medicae
	title = "Medicae"
	total_positions = 3
	spawn_positions = 3
	supervisors = "the Sister Hospitaller and Rogue Trader"
	starting_money = 1600
	minimum_character_age = list(SPECIES_HUMAN = 19)
	ideal_character_age = 40
	minimal_player_age = 0
	outfit_type = /singleton/hierarchy/outfit/job/torch/crew/medical/medicae
	alt_titles = list("Chirurgeon")
	allowed_branches = list(
		/datum/mil_branch/civilian
	)
	allowed_ranks = list(
		/datum/mil_rank/civ/civ
	)
	title_training = list(
		"Chirurgeon" = list("Attributes" = 14, SKILL_DEXTERITY = 16)
	)
	attribute_points = 20
	combat_points = 12
	skill_points = 24
	training_specialties = list(SKILL_MEDICAL, SKILL_ANATOMY, SKILL_CHEMISTRY)
	min_skill = list(
		SKILL_DEXTERITY = SKILL_EXPERIENCED,
		SKILL_WILLPOWER = SKILL_EXPERIENCED,
		SKILL_CHEMISTRY = SKILL_TRAINED,
		SKILL_MEDICAL = SKILL_EXPERIENCED,
		SKILL_ANATOMY = SKILL_EXPERIENCED,
		SKILL_FORENSICS = SKILL_TRAINED,
	)

	max_skill = list(	SKILL_MEDICAL = SKILL_MAX,
						SKILL_FORENSICS = SKILL_MAX,
						SKILL_ANATOMY = SKILL_MAX,
						SKILL_CHEMISTRY = SKILL_MAX)

	access = list(
		access_dauntless, access_restricted, access_medical,
		access_medical_command)

	software_on_spawn = list(/datum/computer_file/program/suit_sensors,
							 /datum/computer_file/program/camera_monitor)

/datum/job/medicae/get_description_blurb()
	return "You are one of the Medicae serving aboard the Dauntless under the supervision of the Sister Hospitaller."

/datum/job/medicae/equip(mob/living/carbon/human/H)
	..()
	H.GrantTrait(/singleton/trait/general/triage, TRAIT_LEVEL_EXISTS, type)
	var/current_name = H.real_name
	var/current_title = trimtext(H.mind.role_alt_title)
	H.voice_in_head(pick(GLOB.lone_thoughts))
	if(current_title && (H.mind.role_alt_title in alt_titles))
		current_title = trimtext(H.mind.role_alt_title) // Use alt_title if selected
	else
		current_title = title // use default title
	H.fully_replace_character_name("[current_name]")
	to_chat(H, "<span class='notice'><b><font size=2>[current_title]<br>[get_description_blurb()]</font></b></span>")
	return

/datum/job/novitiate
	starting_money = 600
	title = "Novitiate"
	department = "Medical"
	department_flag = MED
	total_positions = 1
	spawn_positions = 1
	supervisors = "the God Emperor, Sister Hospitaller and Rogue Trader"
	selection_color = "#013d3b"
	minimum_character_age = list(SPECIES_HUMAN = 18)
	ideal_character_age = 20
	alt_titles = list("Progena")

	outfit_type = /singleton/hierarchy/outfit/job/torch/crew/medical/medicae
	allowed_branches = list(
		/datum/mil_branch/civilian
	)
	allowed_ranks = list(
		/datum/mil_rank/civ/civ
	)

	attribute_points = 12
	combat_points = 8
	skill_points = 16
	min_skill = list(
		SKILL_VIGOR = SKILL_EXPERIENCED,
		SKILL_MEDICAL = SKILL_EXPERIENCED,
	) // max skill list is currently wip

	access = list(
		access_dauntless, access_medical)

	software_on_spawn = list(/datum/computer_file/program/suit_sensors,
							 /datum/computer_file/program/camera_monitor)

/datum/job/novitiate/get_description_blurb()
	return "As a Novitiate aboard the vessel, you are in the early stages of rigorous training under the Sister Hospitaller and Chaplain Militant. Your education spans both spiritual teachings and practical disciplines, preparing you for a future role within the Imperium."

/datum/job/novitiate/equip(mob/living/carbon/human/H)
	..()
	var/current_name = H.real_name
	var/current_title = trimtext(H.mind.role_alt_title)
	H.voice_in_head(pick(GLOB.lone_thoughts))
	if(current_title && (H.mind.role_alt_title in alt_titles))
		current_title = trimtext(H.mind.role_alt_title) // Use alt_title if selected
	else
		current_title = title // use default title
	H.fully_replace_character_name("[current_title] [current_name]")
	to_chat(H, "<span class='notice'><b><font size=2>As a [current_title] aboard the vessel, you are in the early stages of rigorous training under the Sister Hospitaller and Chaplain Militant. Your education spans both spiritual teachings and practical disciplines, preparing you for a future role within the Imperium.</font></b></span>")
	return


/datum/job/rogue_guest
	title = "Counselor"
	total_positions = 1
	spawn_positions = 1
	ideal_character_age = 40
	starting_money = 1500
	minimum_character_age = list(SPECIES_HUMAN = 24)
	minimal_player_age = 0
	supervisors = "the Chief Medical Officer"
	outfit_type = /singleton/hierarchy/outfit/job/torch/crew/medical/counselor

	allowed_branches = list(
		/datum/mil_branch/civilian)
	allowed_ranks = list(
		/datum/mil_rank/civ/civ)
	min_skill = list( // 6 points
		SKILL_BUREAUCRACY = SKILL_TRAINED, // 2 points
		SKILL_MEDICAL = SKILL_BASIC // 4 points
	)
	max_skill = list(
		SKILL_MEDICAL = SKILL_TRAINED,
		SKILL_ANATOMY = SKILL_TRAINED
	)
	access = list(
		access_medical, access_psychiatrist,
		access_solgov_crew, access_medical_equip, access_radio_med
	)

	software_on_spawn = list(
		/datum/computer_file/program/suit_sensors,
		/datum/computer_file/program/camera_monitor
	)
	give_psionic_implant_on_join = FALSE

/datum/job/rogue_guest/equip(mob/living/carbon/human/H)
	if (H.mind?.role_alt_title == "Biomancer")
		psi_faculties = list("[PSI_BIOMANCY]" = PSI_RANK_ZETA)
	return ..()


/datum/job/rogue_guest/get_description_blurb()
		return "You are the Counselor. Your main responsibility is the mental health and wellbeing of the crew. You are subordinate to the Chief Medical Officer."

/datum/job/juniormedicae
	title = "Junior Medicae" // Disabled for now -- Hospitaller is acting as Chirugeon unless we really need one later.
	department = "Medical"
	department_flag = MED
	minimal_player_age = 2
	minimum_character_age = list(SPECIES_HUMAN = 29)
	ideal_character_age = 45
	total_positions = 2
	spawn_positions = 2
	supervisors = "the Rogue Trader"
	selection_color = "#013d3b"
	starting_money = 1100
	outfit_type = /singleton/hierarchy/outfit/job/torch/crew/medical/hospitaller
	allowed_branches = list(
		/datum/mil_branch/civilian
	)
	allowed_ranks = list(
		/datum/mil_rank/civ/civ
	)
	attribute_points = 8
	combat_points = 4
	skill_points = 24
	min_skill = list( // 41 points
		SKILL_MEDICAL = SKILL_EXPERIENCED, // 16 points
		SKILL_ANATOMY = SKILL_EXPERIENCED, // 16 points
	)

	access = list(
		access_medical, access_medical_command, access_virology, access_maint_tunnels, access_magos,
		access_crematorium, access_chemistry, access_surgery,
		access_medical_equip, access_solgov_crew, access_senmed, access_radio_med
	)

	software_on_spawn = list(/datum/computer_file/program/suit_sensors,
							 /datum/computer_file/program/camera_monitor)
