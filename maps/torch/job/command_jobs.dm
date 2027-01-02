/datum/job/rogue_trader
	title = "Rogue Trader"
	alt_titles = list("Suzerain" = /singleton/hierarchy/outfit/job/torch/crew/command/roguetrader/suzerain)
	supervisors = "the God-Emperor"
	minimal_player_age = 4
	starting_money = 15000
	minimum_character_age = list(SPECIES_HUMAN = 30)
	ideal_character_age = 50
	total_positions = 1
	spawn_positions = 1
	outfit_type = /singleton/hierarchy/outfit/job/torch/crew/command/roguetrader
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
		SKILL_DEXTERITY = SKILL_EXPERIENCED,
		SKILL_STRENGTH = SKILL_TRAINED,
		SKILL_EVA = SKILL_TRAINED,
		SKILL_WILLPOWER = SKILL_EXPERIENCED,
		SKILL_BUREAUCRACY = SKILL_EXPERIENCED,
		SKILL_FINANCE = SKILL_EXPERIENCED,
		SKILL_PILOT = SKILL_EXPERIENCED,
		SKILL_DEVICES = SKILL_EXPERIENCED,
		SKILL_COMBAT = SKILL_MASTER,
		SKILL_GUNS = SKILL_MASTER,
	)
	access = list(
		access_dauntless, access_aquila_helm, access_restricted, access_restricted_command, access_mechanicus, access_mechanicus_command, access_medical,
		access_medical_command, access_bridge, access_roguetrader, access_change_ids)

	max_skill = list(	SKILL_BUREAUCRACY = SKILL_MASTER,
						SKILL_FINANCE = SKILL_MAX,
						SKILL_DEVICES = SKILL_MASTER,
						SKILL_VIGOR = SKILL_DEMIGOD,
						SKILL_GUNS = SKILL_PRIMARIS,
						SKILL_COMBAT = SKILL_PRIMARIS,
						SKILL_PILOT = SKILL_MASTER)

	software_on_spawn = list(/datum/computer_file/program/comm,
							 /datum/computer_file/program/card_mod,
							 /datum/computer_file/program/power_monitor,
							 /datum/computer_file/program/supermatter_monitor,
							 /datum/computer_file/program/alarm_monitor,
							 /datum/computer_file/program/camera_monitor,
							 /datum/computer_file/program/shields_monitor,
							 /datum/computer_file/program/reports,
							 /datum/computer_file/program/deck_management)
/datum/job/rogue_trader/get_description_blurb(alt_title)
	if(alt_title == "Suzerain")
		return "You're the Grand Suzerain of one of the Great Houses of Hive Tarsus on Scintilla. Your House made its fortune in the trade that passes through the desert hive. As its head you hold a seat in the Landsraad and an Imperial Warrant of Trade.<br><br>Your family and its creditors have put a great deal of money into the Dauntless. In the Eminent Domain you may trade with xenos, establish colonies and claim whole worlds in the Emperor's name."
	return "You are a Rogue Trader and member of the Landsraad, commanding the heavy corvette Dauntless on an expedition into the Ghoul Stars. Your House and its benefactors have vested considerable wealth in the exploration and exploitation of the Eminent Domain, a region of largely unclaimed space on the fringes of a new Tau colonial conquest. By the authority afforded to you through your Warrant of Trade, you are free to establish colonies, conduct trade with xenos and lay claim to entire worlds in the Emperor's name."

/datum/job/rogue_trader/proc/household_decree(trader_name, alt_title)
	var/suzerain = alt_title == "Suzerain"
	var/style = suzerain ? "Grand Suzerain" : "Lord Trader"
	var/origin = suzerain ? ", of the Great Houses of Hive Tarsus, Scintilla" : ""
	var/message = "Let it be known to all officers, men-at-arms, indentured servants and free subjects aboard the Dauntless that you serve under the dominion of <b>[style] [html_encode(trader_name)]</b>[origin]."
	message += "<br><br>Bearer of the Warrant of Trade, Lord of the Household and member of the Landsraad, the [style] commands this expedition into the Ghoul Stars by the grace of the God-Emperor of Mankind."
	message += "<br><br>All aboard are to observe the privileges afforded to the Household and its sworn retainers."
	message += "<br><br><b>Long live the [style].</b>"
	return priority_announcement.FormMessage(message, "BY DECREE OF THE HOUSEHOLD")

/datum/job/rogue_trader/equip(mob/living/carbon/human/H, alt_title, datum/mil_branch/branch, datum/mil_rank/grade)
	. = ..()
	H.GrantTrait(/singleton/trait/general/steady, TRAIT_LEVEL_MINOR, type)
	H.GrantTrait(/singleton/trait/general/pain_tolerance, TRAIT_LEVEL_MINOR, type)
	H.voice_in_head(pick(GLOB.lone_thoughts))
	H.verbs += /mob/living/proc/set_ambition
	var/style = alt_title == "Suzerain" ? "Grand Suzerain" : title
	var/decree = household_decree(H.real_name, alt_title)
	H.fully_replace_character_name("[style] [H.real_name]")
	for(var/mob/living/crew in GLOB.player_list)
		if(crew.client && (crew.mind?.assigned_job in SSjobs.primary_job_datums))
			to_chat(crew, decree)
	to_chat(H, SPAN_NOTICE("<b>[style]</b><br>[get_description_blurb(alt_title)]"))
	H.show_role_intro("You are a [style], bearer of an Imperial Warrant of Trade.<br><br>Your House has invested a considerable fortune in this expedition. Beyond the borders of the Imperium lie countless worlds, their wealth yet to be claimed.")

/datum/job/seneschal
	title = "Seneschal" // HOP/ Supply and Bridge Crew in one.
	supervisors = "the Rogue Trader"
	department = "Command"
	department_flag = COM
	total_positions = 1
	spawn_positions = 1
	minimal_player_age = 2
	starting_money = 3000
	minimum_character_age = list(SPECIES_HUMAN = 30)
	ideal_character_age = 45
	outfit_type = /singleton/hierarchy/outfit/job/torch/crew/command/seneschal
	allowed_branches = list(
		/datum/mil_branch/civilian
	)
	allowed_ranks = list(
		/datum/mil_rank/civ/civ
	)
	attribute_points = 16
	combat_points = 12
	skill_points = 18
	min_skill = list(
		SKILL_WILLPOWER = SKILL_EXPERIENCED,
		SKILL_STRENGTH = SKILL_TRAINED,
		SKILL_DEXTERITY = SKILL_TRAINED + 0.5,
		SKILL_COMPUTER = SKILL_EXPERIENCED,
		SKILL_BUREAUCRACY = SKILL_MASTER,
		SKILL_FINANCE = SKILL_MASTER,
		SKILL_PILOT = SKILL_EXPERIENCED,
		SKILL_DEVICES = SKILL_EXPERIENCED,
		SKILL_COMBAT = SKILL_EXPERIENCED,
		SKILL_GUNS = SKILL_EXPERIENCED,
	)

	max_skill = list(	SKILL_BUREAUCRACY = SKILL_MASTER,
						SKILL_FINANCE = SKILL_MAX,
						SKILL_DEVICES = SKILL_MASTER,
						SKILL_VIGOR = SKILL_DEMIGOD,
						SKILL_GUNS = SKILL_LEGEND,
						SKILL_COMBAT = SKILL_LEGEND,
						SKILL_PILOT = SKILL_MASTER)

	access = list(
		access_dauntless, access_aquila_helm, access_restricted, access_restricted_command, access_mechanicus, access_mechanicus_command, access_medical,
		access_medical_command, access_bridge, access_roguetrader, access_change_ids)

	software_on_spawn = list(/datum/computer_file/program/comm,
							 /datum/computer_file/program/card_mod,
							 /datum/computer_file/program/power_monitor,
							 /datum/computer_file/program/supermatter_monitor,
							 /datum/computer_file/program/alarm_monitor,
							 /datum/computer_file/program/camera_monitor,
							 /datum/computer_file/program/shields_monitor,
							 /datum/computer_file/program/reports,
							 /datum/computer_file/program/deck_management)

/datum/job/seneschal/get_description_blurb()
	return "You are the Rogue Trader's Seneschal and second-in-command of the Dauntless. In the Trader's absence you speak for the House and command the ship."

/datum/job/seneschal/equip(mob/living/carbon/human/H)
	..()
	H.GrantTrait(/singleton/trait/general/pain_tolerance, TRAIT_LEVEL_MINOR, type)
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

/datum/job/void_officer
	title = "Voidmaster" // HOP/ Supply and Bridge Crew in one.
	department = "Support"
	department_flag = SPT
	total_positions = 2
	spawn_positions = 2
	supervisors = "the Rogue Trader and Seneschal"
	selection_color = "#2f2f7f"
	minimal_player_age = 1
	starting_money = 2250
	minimum_character_age = list(SPECIES_HUMAN = 22)
	ideal_character_age = 24
	outfit_type = /singleton/hierarchy/outfit/job/torch/crew/command/bridgeofficer
	alt_titles = list(
		"Helmsman",
		"Tacticae",
	)
	allowed_branches = list(
		/datum/mil_branch/civilian
	)
	allowed_ranks = list(
		/datum/mil_rank/civ/civ
	)
	title_training = list(
		"Helmsman" = list("Attributes" = 14, SKILL_DEXTERITY = 16),
		"Tacticae" = list("Attributes" = 16, SKILL_WILLPOWER = 16)
	)
	attribute_points = 20
	combat_points = 12
	skill_points = 20
	min_skill = list(
		SKILL_DEXTERITY = SKILL_EXPERIENCED,
		SKILL_WILLPOWER = SKILL_EXPERIENCED,
		SKILL_STRENGTH = SKILL_TRAINED,
		SKILL_EVA = SKILL_EXPERIENCED,
		SKILL_COMPUTER = SKILL_EXPERIENCED,
		SKILL_FINANCE = SKILL_TRAINED,
		SKILL_PILOT = SKILL_MASTER,
		SKILL_COMBAT = SKILL_EXPERIENCED,
		SKILL_GUNS = SKILL_EXPERIENCED,
	)

	max_skill = list(	SKILL_BUREAUCRACY = SKILL_MASTER,
						SKILL_FINANCE = SKILL_MAX,
						SKILL_DEVICES = SKILL_MASTER,
						SKILL_VIGOR = SKILL_DEMIGOD,
						SKILL_GUNS = SKILL_LEGEND,
						SKILL_COMBAT = SKILL_LEGEND,
						SKILL_PILOT = SKILL_MAX)


	access = list(
		access_dauntless, access_aquila_helm, access_restricted, access_restricted_command, access_mechanicus, access_mechanicus_command, access_medical,
		access_medical_command, access_bridge)

	software_on_spawn = list(/datum/computer_file/program/comm,
							 /datum/computer_file/program/power_monitor,
							 /datum/computer_file/program/supermatter_monitor,
							 /datum/computer_file/program/alarm_monitor,
							 /datum/computer_file/program/camera_monitor,
							 /datum/computer_file/program/shields_monitor,
							 /datum/computer_file/program/reports,
							 /datum/computer_file/program/deck_management)

/datum/job/void_officer/get_description_blurb()
	return "You are one of the Rogue Trader's bridge officers. You oversee the work of the ship's departments and carry out the Trader's orders, acting on your own judgement when the ship's interests require it."

/datum/job/void_officer/equip(mob/living/carbon/human/H, alt_title)
	..()
	if(has_alt_title(H, alt_title, "Tacticae"))
		H.equip_to_slot_or_store_or_drop(new /obj/item/device/targeting_device, slot_in_backpack)
	var/current_name = H.real_name
	var/current_title = trimtext(H.mind.role_alt_title)
	H.voice_in_head(pick(GLOB.lone_thoughts))
	if(current_title && (H.mind.role_alt_title in alt_titles))
		current_title = trimtext(H.mind.role_alt_title) // Use alt_title if selected
	else
		current_title = title // use default title
	H.fully_replace_character_name("[current_title] [current_name]")
	H.verbs += /mob/living/proc/set_ambition
	to_chat(H, "<span class='notice'><b><font size=2>[current_title]<br>[get_description_blurb()]</font></b></span>")
	return

/datum/job/mercenary
	attribute_floor = SKILL_MIN
	title = "Kroot Tracker"
	required_trader_title = "Rogue Trader"
	alt_titles = list("Ogryn Guard" = /singleton/hierarchy/outfit/job/torch/crew/ogryn)
	species_titles = list(SPECIES_OGRYN = "Ogryn Guard")
	department = "Command"
	department_flag = COM
	total_positions = 1
	spawn_positions = 1
	supervisors = "the Rogue Trader"
	selection_color = "#2f2f7f"
	starting_money = 2000
	minimal_player_age = 1
	outfit_type = /singleton/hierarchy/outfit/job/torch/crew/krootmerc
	allowed_branches = list(/datum/mil_branch/civilian)
	allowed_ranks = list(/datum/mil_rank/civ/civ)
	title_training = list(
		"Ogryn Guard" = list(SKILL_STRENGTH = 22, SKILL_VIGOR = 18, SKILL_DEXTERITY = 12, SKILL_WILLPOWER = 10, SKILL_COMBAT = 22, SKILL_GUNS = 10)
	)
	attribute_points = 24
	combat_points = 12
	skill_points = 14
	min_skill = list(SKILL_STRENGTH = SKILL_EXPERIENCED + 0.5,
					SKILL_DEXTERITY = SKILL_MASTER,
					SKILL_VIGOR = SKILL_EXPERIENCED,
					SKILL_WILLPOWER = SKILL_TRAINED + 0.5,
					SKILL_COMBAT = SKILL_MASTER,
					SKILL_GUNS = SKILL_EXPERIENCED + 0.5,
				)
	max_skill = list(	SKILL_VIGOR = SKILL_DEMIGOD,
						SKILL_STRENGTH = SKILL_PRIMARIS,
						SKILL_COMBAT = SKILL_PRIMARIS)


	access = list(
		access_dauntless, access_restricted, access_restricted_command, access_mechanicus, access_medical,
		access_medical_command, access_bridge)

	software_on_spawn = list(/datum/computer_file/program/camera_monitor)

/datum/job/mercenary/get_description_blurb(alt_title)
	if(alt_title == "Ogryn Guard")
		return "You're an Ogryn serving as the Rogue Trader's personal bodyguard."
	return "You are a Kroot mercenary employed by the Rogue Trader as a tracker and personal bodyguard."

/datum/job/mercenary/equip(mob/living/carbon/human/H, alt_title, datum/mil_branch/branch, datum/mil_rank/grade)
	alt_title = species_titles[H.species.name] || title
	if(H.mind)
		H.mind.role_alt_title = alt_title
	..(H, alt_title, branch, grade)
	H.GrantTrait(/singleton/trait/general/pain_tolerance, is_ogryn(H) ? TRAIT_LEVEL_MODERATE : TRAIT_LEVEL_MINOR, type)
	if(is_ogryn(H))
		H.GrantTrait(/singleton/trait/general/hard_labour, TRAIT_LEVEL_EXISTS, type)
	else
		H.GrantTrait(/singleton/trait/general/fast, TRAIT_LEVEL_MINOR, type)
		H.fully_replace_character_name("Tracker [H.real_name]")
	H.voice_in_head(pick(GLOB.lone_thoughts))
	to_chat(H, SPAN_NOTICE("<b>[alt_title]<br>[get_description_blurb(alt_title)]</b>"))


/datum/job/household
	department = "Command"
	department_flag = COM
	total_positions = 1
	spawn_positions = 1
	latejoin_at_spawnpoints = TRUE
	required_trader_title = "Suzerain"
	selection_color = "#2f2f7f"
	hud_icon = "hudsecurityguard"
	minimal_player_age = 1
	allowed_branches = list(/datum/mil_branch/civilian)
	allowed_ranks = list(/datum/mil_rank/civ/civ)
	access = list(access_dauntless, access_restricted, access_restricted_command, access_bridge)
	attribute_points = 24
	combat_points = 12
	skill_points = 16
	max_skill = list(SKILL_STRENGTH = SKILL_LEGEND, SKILL_VIGOR = SKILL_LEGEND,
		SKILL_COMBAT = SKILL_PRIMARIS, SKILL_DEXTERITY = SKILL_LEGEND)

/datum/job/household/equip(mob/living/carbon/human/H, alt_title, datum/mil_branch/branch, datum/mil_rank/grade)
	. = ..()
	to_chat(H, SPAN_NOTICE("<b>[title]</b><br>[get_description_blurb()]"))

/datum/job/household/knight
	title = "Household Knight"
	supervisors = "the Grand Suzerain"
	starting_money = 3500
	outfit_type = /singleton/hierarchy/outfit/job/torch/crew/command/knight
	min_skill = list(SKILL_STRENGTH = SKILL_LEGEND, SKILL_VIGOR = SKILL_MASTER,
		SKILL_DEXTERITY = SKILL_MASTER, SKILL_COMBAT = SKILL_LEGEND,
		SKILL_GUNS = SKILL_EXPERIENCED, SKILL_WILLPOWER = SKILL_MASTER)

/datum/job/household/knight/get_description_blurb(alt_title)
	return "You're a Household Knight of Hive Tarsus. Your family holds its lands on Scintilla on the condition that one of its children serve in the Grand Suzerain's Household. Your parents chose you. At court, you studied swordsmanship under the same masters as the heirs of the House.<br><br>You've accompanied the Grand Suzerain into the Ghoul Stars as their personal guard. The Household Retainer serves under you."

/datum/job/household/retainer
	title = "Household Retainer"
	supervisors = "the Grand Suzerain and the Household Knight"
	starting_money = 2000
	outfit_type = /singleton/hierarchy/outfit/job/torch/crew/command/knight/retainer
	min_skill = list(SKILL_STRENGTH = SKILL_MASTER, SKILL_VIGOR = SKILL_MASTER,
		SKILL_DEXTERITY = SKILL_LEGEND, SKILL_COMBAT = SKILL_LEGEND,
		SKILL_GUNS = SKILL_EXPERIENCED, SKILL_WILLPOWER = SKILL_MASTER)

/datum/job/household/retainer/get_description_blurb(alt_title)
	return "You're a professional soldier from Hive Tarsus. Your swordsmanship earned you a place in the Grand Suzerain's personal retinue.<br><br>Aboard the Dauntless you guard the Suzerain's quarters and accompany them at the direction of the Household Knight."

// DONT USE THESE JOBS

/datum/job/rd
	title = "Chief Science Officer"
	supervisors = "the Commanding Officer"
	starting_money = 3000
	minimal_player_age = 14
	minimum_character_age = list(SPECIES_HUMAN = 35)
	ideal_character_age = 60
	total_positions = 0
	spawn_positions = 0
	outfit_type = /singleton/hierarchy/outfit/job/torch/crew/research/cso
	allowed_branches = list(
		/datum/mil_branch/civilian
	)
	allowed_ranks = list(
		/datum/mil_rank/civ/civ
	)

	attribute_points = 48
	combat_points = 16
	skill_points = 80
	min_skill = list( // 16 points
		SKILL_BUREAUCRACY = SKILL_TRAINED, // 2 points
		SKILL_COMPUTER = SKILL_BASIC, // 1 point
		SKILL_FINANCE = SKILL_TRAINED, // 2 points
		SKILL_BOTANY = SKILL_BASIC, // 1 point
		SKILL_ANATOMY = SKILL_BASIC, // 4 points
		SKILL_DEVICES = SKILL_TRAINED // 4 points
	)

	max_skill = list(   SKILL_ANATOMY     = SKILL_MAX,
	                    SKILL_DEVICES     = SKILL_MAX)

	access = list(
		access_tox, access_tox_storage, access_magos, access_teleporter, access_bridge, access_rd,
		access_research, access_mining, access_mining_office, access_mining_station, access_xenobiology, access_aquila,
		access_RC_announce, access_keycard_auth, access_xenoarch, access_nanotrasen, access_sec_guard, access_heads,
		access_expedition_shuttle, access_guppy, access_hangar, access_petrov, access_petrov_helm, access_guppy_helm,
		access_petrov_analysis, access_petrov_phoron, access_petrov_toxins, access_petrov_chemistry, access_petrov_rd,
		access_petrov_control, access_petrov_maint, access_pathfinder, access_explorer, access_eva, access_solgov_crew,
		access_expedition_shuttle, access_expedition_shuttle_helm, access_maint_tunnels, access_torch_fax, access_radio_comm,
		access_radio_sci, access_radio_exp, access_research_storage
	)

	software_on_spawn = list(/datum/computer_file/program/comm,
							 /datum/computer_file/program/aidiag,
							 /datum/computer_file/program/camera_monitor,
							 /datum/computer_file/program/reports)

/datum/job/rd/get_description_blurb()
	return "You are the Chief Science Officer. You are responsible for the research department. You handle the science aspects of the project and liase with the imperial interests of the Explorator Organisation. Make sure science gets done, do some yourself, and get your scientists on away missions to find things to benefit the project. Advise the CO on science matters."


/datum/job/sea
	title = "Senior Enlisted Advisor"
	department = "Support"
	department_flag = SPT
	total_positions = 1
	spawn_positions = 1
	supervisors = "the Commanding Officer and the Executive Officer"
	selection_color = "#2f2f7f"
	minimal_player_age = 14
	starting_money = 2000
	minimum_character_age = list(SPECIES_HUMAN = 35)
	ideal_character_age = 45
	outfit_type = /singleton/hierarchy/outfit/job/torch/crew/command/sea/fleet
	allowed_branches = list(
		/datum/mil_branch/civilian
	)
	allowed_ranks = list(
		/datum/mil_rank/civ/civ
	)
	attribute_points = 60
	combat_points = 16
	skill_points = 60
	min_skill = list( // 5 points
		SKILL_EVA = SKILL_BASIC, // 1 point
		SKILL_COMBAT = SKILL_BASIC, // 2 points
		SKILL_GUNS = SKILL_BASIC // 2 points
	)

	max_skill = list(	SKILL_PILOT        = SKILL_TRAINED,
	                    SKILL_COMBAT       = SKILL_EXPERIENCED,
	                    SKILL_GUNS      = SKILL_EXPERIENCED,
	                    SKILL_CONSTRUCTION = SKILL_MAX,
	                    SKILL_ELECTRICAL   = SKILL_MAX,
	                    SKILL_ENGINES      = SKILL_MAX)


	access = list(
		access_restricted, access_medical, access_mechanicus, access_maint_tunnels, access_external_airlocks, access_magos,
		access_teleporter, access_eva, access_bridge, access_all_personal_lockers, access_janitor,
		access_kitchen, access_cargo, access_RC_announce, access_keycard_auth, access_aquila, access_guppy_helm,
		access_solgov_crew, access_gun, access_expedition_shuttle, access_guppy, access_senadv, access_hangar, access_torch_fax,
		access_radio_comm, access_radio_eng, access_radio_med, access_radio_sec, access_radio_serv, access_radio_sup, access_radio_exp
		)

	software_on_spawn = list(/datum/computer_file/program/camera_monitor,
							 /datum/computer_file/program/reports)

/datum/job/sea/get_description_blurb()
	return "You are the Senior Enlisted Advisor. You are the highest enlisted person on the ship. You are directly subordinate to the CO. You advise them on enlisted concerns and provide expertise and advice to officers. You are responsible for ensuring discipline and good conduct among enlisted, as well as notifying officers of any issues and \"advising\" them on mistakes they make. You also handle various duties on behalf of the CO and XO. You are an experienced enlisted person, very likely equal only in experience to the CO and XO. You know the regulations better than anyone."
