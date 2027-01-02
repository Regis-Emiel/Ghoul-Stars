/hook/roundstart/proc/schedule_combat_slots()
	addtimer(new Callback(GLOBAL_PROC, GLOBAL_PROC_REF(adjust_combat_slots)), 1 MINUTE)
	return TRUE

/proc/adjust_combat_slots()
	if(GAME_STATE != RUNLEVEL_GAME)
		return
	var/population = length(GLOB.clients)
	apply_combat_slots(SSjobs.get_by_path(/datum/job/guardsman), SSjobs.get_by_path(/datum/job/enforcer), population, population >= 30 && prob(50))

/proc/apply_combat_slots(datum/job/guard, datum/job/enforcer, population, favour_enforcers)
	var/guard_limit = max(2, round(population / 10))
	var/enforcer_limit = 2
	if(population >= 30 && favour_enforcers)
		guard_limit--
		enforcer_limit = population >= 40 ? 4 : 3

	if(guard.total_positions == initial(guard.total_positions))
		guard.set_slot_limit(guard_limit, automatic = TRUE)
	if(enforcer.total_positions == initial(enforcer.total_positions))
		enforcer.set_slot_limit(enforcer_limit, automatic = TRUE)

/datum/job/guard_captain
	title = "Cadian Captain"
	spawn_origin = "Cadia"
	alt_origins = list(
		"Krieg Captain" = "Krieg",
		"Valhallan Captain" = "Valhalla",
		"Catachan Sergeant" = "Catachan",
		"Maccabian Sergeant" = "Maccabeus Quintus"
	)
	head_position = 1
	selection_color = "#8e2929"
	req_admin_notify = 1
	supervisors = "the Rogue Trader and Seneschal"
	starting_money = 2000
	minimal_player_age = 4
	department = "Security"
	department_flag = SEC
	minimum_character_age = list(SPECIES_HUMAN = 25)
	ideal_character_age = 35
	outfit_type = /singleton/hierarchy/outfit/job/torch/crew/command/cadian_captain
	total_positions = 1
	spawn_positions = 1
	alt_titles = list(
		"Krieg Captain" = /singleton/hierarchy/outfit/job/torch/crew/command/krieg_captain,
		"Valhallan Captain" = /singleton/hierarchy/outfit/job/torch/crew/command/valhallan_captain,
		"Catachan Sergeant" = /singleton/hierarchy/outfit/job/torch/crew/command/catachan_sergeant, // Catachan's aren't cool if they're officers.
		"Maccabian Sergeant" = /singleton/hierarchy/outfit/job/torch/crew/command/maccabian_captain,
	)
	allowed_branches = list(
		/datum/mil_branch/civilian
	)
	allowed_ranks = list(
		/datum/mil_rank/civ/civ
	)
	title_training = list(
		"Krieg Captain" = list("Attributes" = 16, "Combat" = 14, "Skills" = 20, SKILL_WILLPOWER = 16, SKILL_GUNS = 16, SKILL_COMBAT = 16),
		"Valhallan Captain" = list("Attributes" = 20, "Combat" = 16, "Skills" = 22, SKILL_WILLPOWER = 14, SKILL_GUNS = 17),
		"Catachan Sergeant" = list("Attributes" = 12, "Combat" = 10, "Skills" = 20, SKILL_WILLPOWER = 10, SKILL_GUNS = 16, SKILL_COMBAT = 16),
		"Maccabian Sergeant" = list("Attributes" = 26, "Combat" = 20, "Skills" = 24, SKILL_STRENGTH = 12, SKILL_VIGOR = 12, SKILL_WILLPOWER = 16, SKILL_GUNS = 14)
	)
	attribute_points = 24
	combat_points = 12
	skill_points = 20
	min_skill = list(SKILL_STRENGTH = SKILL_EXPERIENCED,
					SKILL_DEXTERITY = SKILL_EXPERIENCED,
					SKILL_WILLPOWER = SKILL_EXPERIENCED,
					SKILL_VIGOR = SKILL_EXPERIENCED,
					SKILL_COMBAT = SKILL_EXPERIENCED,
					SKILL_GUNS = SKILL_MASTER,
				)

	max_skill = list(	SKILL_PILOT = SKILL_MASTER,
						SKILL_COMBAT = SKILL_PRIMARIS,
						SKILL_GUNS = SKILL_PRIMARIS,
						SKILL_VIGOR = SKILL_DEMIGOD)

	access = list(
		access_dauntless, access_restricted, access_restricted_command, access_mechanicus, access_mechanicus_command, access_medical,
		access_medical_command, access_bridge)

	software_on_spawn = list(/datum/computer_file/program/comm,
							 /datum/computer_file/program/digitalwarrant,
							 /datum/computer_file/program/camera_monitor,
							 /datum/computer_file/program/reports)

/datum/job/guard_captain/get_description_blurb()
	return "You are the commanding officer of the Imperial Guard detachment attached to the Rogue Trader's retinue, comprising soldiers from several regiments of the Astra Militarum."

/datum/job/guard_captain/equip(mob/living/carbon/human/H)
	..()
	H.equip_to_slot_or_store_or_drop(new /obj/item/device/auspecs/tactical, slot_in_backpack)
	H.equip_to_slot_or_store_or_drop(new /obj/item/device/targeting_device, slot_in_backpack)
	var/current_name = H.real_name
	var/current_title = trimtext(H.mind.role_alt_title)
	H.voice_in_head(pick(GLOB.lone_thoughts))
	H.ensure_job_species()
	H.species.unarmed_types = list(
		/datum/unarmed_attack/stomp/strong,
		/datum/unarmed_attack/kick/strong,
		/datum/unarmed_attack/punch/strong,
		/datum/unarmed_attack/bite
	)
	H.species.unarmed_attacks = list()
	for(var/attack_type in H.species.unarmed_types)
		H.species.unarmed_attacks += new attack_type()
	if(current_title && (H.mind.role_alt_title in alt_titles))
		current_title = trimtext(H.mind.role_alt_title) // Use alt_title if selected
	else
		current_title = title // use default title
	var/rank = (current_title == "Catachan Sergeant" || current_title == "Maccabian Sergeant") ? "Sergeant" : "Captain"
	H.fully_replace_character_name("[rank] [current_name]")
	apply_guard_training(H, current_title)
	to_chat(H, "<span class='notice'><b><font size=2>[current_title]<br>[get_description_blurb()]</font></b></span>")
	return

/datum/job/enforcer_sergeant
	title = "Deck Sergeant"
	total_positions = 1
	spawn_positions = 1
	supervisors = "the commander of the Guard detachment, the Seneschal and Rogue Trader"
	starting_money = 1500
	department = "Security"
	department_flag = SEC
	minimal_player_age = 2
	ideal_character_age = 35
	minimum_character_age = list(SPECIES_HUMAN = 27)
	outfit_type = /singleton/hierarchy/outfit/job/torch/crew/security/deck_sergeant
	allowed_branches = list(
		/datum/mil_branch/civilian
	)
	allowed_ranks = list(
		/datum/mil_rank/civ/civ
	)
	attribute_points = 20
	combat_points = 16
	skill_points = 20
	min_skill = list(SKILL_STRENGTH = SKILL_EXPERIENCED,
					SKILL_DEXTERITY = SKILL_EXPERIENCED,
					SKILL_WILLPOWER = SKILL_EXPERIENCED,
					SKILL_VIGOR = SKILL_TRAINED + 0.5,
					SKILL_COMBAT = SKILL_EXPERIENCED,
					SKILL_GUNS = SKILL_EXPERIENCED,
					SKILL_FORENSICS = SKILL_MASTER,
				)
	max_skill = list(	SKILL_VIGOR = SKILL_DEMIGOD,
						SKILL_GUNS = SKILL_MASTER,
						SKILL_COMBAT = SKILL_LEGEND)

	access = list(
		access_dauntless, access_restricted, access_restricted_command, access_mechanicus, access_mechanicus_command, access_medical,
		access_medical_command, access_bridge)

	software_on_spawn = list(/datum/computer_file/program/digitalwarrant,
							 /datum/computer_file/program/camera_monitor,
							 /datum/computer_file/program/reports)

/datum/job/enforcer_sergeant/get_description_blurb()
	return "You command the Deck Enforcers of the Dauntless and are responsible for maintaining order amongst her crew."


/datum/job/enforcer_sergeant/equip(mob/living/carbon/human/H)
	..()
	H.equip_to_slot_or_store_or_drop(new /obj/item/device/auspecs/tactical, slot_in_backpack)
	H.GrantTrait(/singleton/trait/general/steady, TRAIT_LEVEL_MODERATE, type)
	H.GrantTrait(/singleton/trait/general/restraint_training, TRAIT_LEVEL_EXISTS, type)
	H.GrantTrait(/singleton/trait/general/pain_tolerance, TRAIT_LEVEL_MODERATE, type)
	var/current_name = H.real_name
	var/current_title = trimtext(H.mind.role_alt_title)
	H.fully_replace_character_name("Sergeant [current_name]")
	H.voice_in_head(pick(GLOB.lone_thoughts))
	H.ensure_job_species()
	H.species.unarmed_types = list(
		/datum/unarmed_attack/stomp/strong,
		/datum/unarmed_attack/kick/strong,
		/datum/unarmed_attack/punch/strong,
		/datum/unarmed_attack/bite
	)
	H.species.unarmed_attacks = list()
	for(var/attack_type in H.species.unarmed_types)
		H.species.unarmed_attacks += new attack_type()
	if(current_title && (H.mind.role_alt_title in alt_titles))
		current_title = trimtext(H.mind.role_alt_title) // Use alt_title if selected
	else
		current_title = title // use default title
	to_chat(H, "<span class='notice'><b><font size=2>[current_title]<br>[get_description_blurb()]</font></b></span>")
	return


/datum/job/enforcer
	title = "Deck Enforcer"
	selection_color = "#601c1c"
	total_positions = 2
	spawn_positions = 2
	department = "Security"
	department_flag = SEC
	supervisors = "the Deck Sergeant"
	starting_money = 1000
	minimal_player_age = 0
	minimum_character_age = list(SPECIES_HUMAN = 18)
	ideal_character_age = 25
	alt_titles = list() // This is a hack. Overriding a list var with null does not actually override it due to the particulars of dm list init. Do not "clean up" without testing.
	outfit_type = /singleton/hierarchy/outfit/job/torch/crew/security/enforcer
	allowed_branches = list(
		/datum/mil_branch/civilian
	)
	allowed_ranks = list(
		/datum/mil_rank/civ/civ
	)
	attribute_points = 24
	combat_points = 16
	skill_points = 18
	training_specialties = list(SKILL_FORENSICS)
	min_skill = list(SKILL_STRENGTH = SKILL_EXPERIENCED,
					SKILL_DEXTERITY = SKILL_EXPERIENCED,
					SKILL_VIGOR = SKILL_TRAINED + 0.5,
					SKILL_COMBAT = SKILL_EXPERIENCED,
					SKILL_GUNS = SKILL_EXPERIENCED,
					SKILL_FORENSICS = SKILL_EXPERIENCED,
				)
	max_skill = list(	SKILL_VIGOR = SKILL_DEMIGOD,
						SKILL_GUNS = SKILL_MASTER,
						SKILL_COMBAT = SKILL_MASTER)

	access = list(
		access_dauntless, access_restricted, access_restricted_command, access_bridge, access_mechanicus, access_mechanicus_command, access_medical,
		access_medical_command)

	software_on_spawn = list(/datum/computer_file/program/digitalwarrant,
							 /datum/computer_file/program/camera_monitor)

/datum/job/enforcer/get_description_blurb()
	return "You are a Deck Enforcer in the service of the Rogue Trader, charged with enforcing Imperial law aboard the Dauntless."


/datum/job/enforcer/equip(mob/living/carbon/human/H)
	..()
	H.GrantTrait(/singleton/trait/general/steady, TRAIT_LEVEL_MINOR, type)
	H.GrantTrait(/singleton/trait/general/restraint_training, TRAIT_LEVEL_EXISTS, type)
	H.GrantTrait(/singleton/trait/general/pain_tolerance, TRAIT_LEVEL_MINOR, type)
	var/current_name = H.real_name
	var/current_title = trimtext(H.mind.role_alt_title)
	H.voice_in_head(pick(GLOB.lone_thoughts))
	H.fully_replace_character_name("Enforcer [current_name]")
	H.ensure_job_species()
	H.species.unarmed_types = list(
		/datum/unarmed_attack/stomp/strong,
		/datum/unarmed_attack/kick/strong,
		/datum/unarmed_attack/punch/strong,
		/datum/unarmed_attack/bite
	)
	H.species.unarmed_attacks = list()
	for(var/attack_type in H.species.unarmed_types)
		H.species.unarmed_attacks += new attack_type()
	if(current_title && (H.mind.role_alt_title in alt_titles))
		current_title = trimtext(H.mind.role_alt_title) // Use alt_title if selected
	else
		current_title = title // use default title
	to_chat(H, "<span class='notice'><b><font size=2>[current_title]<br>[get_description_blurb()]</font></b></span>")
	return


/datum/job/guardsman
	title = "Cadian Guardsman"
	spawn_origin = "Cadia"
	alt_origins = list(
		"Krieg Guardsman" = "Krieg",
		"Valhallan Guardsman" = "Valhalla",
		"Catachan Guardsman" = "Catachan",
		"Maccabian Guardsman" = "Maccabeus Quintus"
	)
	total_positions = 2
	spawn_positions = 2
	supervisors = "the commander of the Guard detachment, the Rogue Trader or Seneschal"
	starting_money = 1100
	minimal_player_age = 1
	minimum_character_age = list(SPECIES_HUMAN = 25)
	ideal_character_age = 35
	department = "Security"
	department_flag = SEC
	outfit_type = /singleton/hierarchy/outfit/job/torch/crew/security/cadian
	alt_titles = list(
		"Krieg Guardsman" = /singleton/hierarchy/outfit/job/torch/crew/security/krieg,
		"Valhallan Guardsman" = /singleton/hierarchy/outfit/job/torch/crew/security/valhallan,
		"Catachan Guardsman" = /singleton/hierarchy/outfit/job/torch/crew/security/catachan, // Catachan's aren't cool if they're officers.
		"Maccabian Guardsman" = /singleton/hierarchy/outfit/job/torch/crew/security/maccabian,
	)
	allowed_branches = list(
		/datum/mil_branch/civilian
	)
	allowed_ranks = list(
		/datum/mil_rank/civ/civ
	)
	title_training = list(
		"Krieg Guardsman" = list("Attributes" = 16, "Combat" = 14, "Skills" = 16, SKILL_WILLPOWER = 14, SKILL_GUNS = 16, SKILL_COMBAT = 16),
		"Valhallan Guardsman" = list("Attributes" = 20, "Combat" = 16, "Skills" = 18, SKILL_WILLPOWER = 12, SKILL_GUNS = 17),
		"Catachan Guardsman" = list("Attributes" = 12, "Combat" = 10, "Skills" = 16, SKILL_WILLPOWER = 10, SKILL_GUNS = 16, SKILL_COMBAT = 16),
		"Maccabian Guardsman" = list("Attributes" = 26, "Combat" = 20, "Skills" = 20, SKILL_STRENGTH = 12, SKILL_VIGOR = 12, SKILL_WILLPOWER = 14, SKILL_GUNS = 14)
	)
	attribute_points = 24
	combat_points = 12
	skill_points = 16
	min_skill = list(SKILL_STRENGTH = SKILL_EXPERIENCED,
					SKILL_DEXTERITY = SKILL_EXPERIENCED,
					SKILL_WILLPOWER = SKILL_TRAINED,
					SKILL_VIGOR = SKILL_EXPERIENCED,
					SKILL_COMBAT = SKILL_EXPERIENCED,
					SKILL_GUNS = SKILL_MASTER,
				)
	max_skill = list(	SKILL_VIGOR = SKILL_DEMIGOD,
						SKILL_GUNS = SKILL_LEGEND,
						SKILL_COMBAT = SKILL_LEGEND)

	access = list(
		access_dauntless, access_restricted, access_restricted_command, access_bridge, access_mechanicus, access_medical,
		access_medical_command, access_bridge)

	software_on_spawn = list(/datum/computer_file/program/comm,
							 /datum/computer_file/program/digitalwarrant,
							 /datum/computer_file/program/camera_monitor,
							 /datum/computer_file/program/reports)

	var/static/list/cloak_colours = list(
		"Olive" = /obj/item/clothing/accessory/camo_cloak,
		"Sand" = /obj/item/clothing/accessory/camo_cloak/sand,
		"Ash grey" = /obj/item/clothing/accessory/camo_cloak/ash,
		"Snow" = /obj/item/clothing/accessory/camo_cloak/snow
	)

/datum/mind
	var/guard_speciality
	var/weakref/guard_muster
	var/guard_muster_title

/datum/job/guardsman/post_equip_rank(mob/living/carbon/human/H, alt_title)
	..()
	if(!istype(H) || !H.mind || H.mind.guard_speciality)
		return
	if(alt_title != title && !(alt_title in alt_titles))
		return
	H.mind.guard_muster = weakref(H)
	H.mind.guard_muster_title = alt_title
	H.verbs |= /mob/living/carbon/human/proc/choose_guard_speciality
	to_chat(H, SPAN_NOTICE("Choose your Guard speciality to receive your arms and armour. You can reopen the choice under Character."))
	addtimer(new Callback(H, TYPE_PROC_REF(/mob/living/carbon/human, choose_guard_speciality)), 1 SECOND)

/datum/job/guardsman/proc/can_issue_kit(mob/living/carbon/human/H)
	if(QDELETED(H) || H.mind?.current != H || H.mind.assigned_job != src || H.mind.guard_muster?.resolve() != H)
		return FALSE
	return H.mind.guard_muster_title == (H.mind.role_alt_title || title) && !H.mind.guard_speciality && !H.incapacitated()

/datum/job/guardsman/proc/specialities(regiment_title)
	switch(regiment_title)
		if("Cadian Guardsman")
			return list("Assault Trooper", "Sniper", "Heavy Trooper", "Missile Specialist")
		if("Valhallan Guardsman")
			return list("Winter Soldier", "Scout Trooper", "Sniper", "Missile Specialist")
		if("Maccabian Guardsman")
			return list("Jannisary", "Shock Assault")
		if("Catachan Guardsman")
			return list("Jungle Fighter", "Sniper", "Flamer")
		if("Krieg Guardsman")
			return list("Line Infantry", "Sniper", "Grenadier")

/mob/living/carbon/human/proc/choose_guard_speciality()
	set name = "Choose Guard Speciality"
	set category = "Character"
	set waitfor = FALSE
	var/datum/job/guardsman/job = mind?.assigned_job
	if(!client || !istype(job) || !job.can_issue_kit(src))
		return
	var/list/options = job.specialities(mind.guard_muster_title)
	if(!length(options))
		return
	var/choice = input(src, "Choose your speciality.", "[splittext(mind.guard_muster_title, " ")[1]] muster") as null|anything in options
	var/cloak_colour = "Olive"
	if(choice == "Sniper" && client && job.can_issue_kit(src) && (mind.guard_muster_title == job.title || mind.guard_muster_title == "Valhallan Guardsman"))
		var/default_colour = mind.guard_muster_title == "Valhallan Guardsman" ? "Snow" : "Olive"
		cloak_colour = input(src, "Choose a colour.", "Sniper muster", default_colour) as null|anything in job.cloak_colours
	if(choice && client && cloak_colour)
		job.issue_guard_kit(src, choice, cloak_colour)

/datum/job/guardsman/proc/issue_guard_kit(mob/living/carbon/human/H, choice, cloak_colour = "Olive")
	if(!can_issue_kit(H))
		return FALSE
	return equip_guard_kit(H, H.mind.guard_muster_title, choice, cloak_colour, TRUE)

/datum/job/guardsman/proc/equip_guard_kit(mob/living/carbon/human/H, regiment_title, choice, cloak_colour, at_muster = FALSE)
	var/krieg = regiment_title == "Krieg Guardsman"
	var/regiment
	var/suit
	var/helmet
	var/primary
	var/secondary
	var/list/supplies
	var/kit_trait
	var/cloak_type
	var/suit_storage
	var/belt_item
	var/valhallan = regiment_title == "Valhallan Guardsman"
	if(valhallan)
		regiment = "Valhallan Ice Warriors"
		suit = /obj/item/clothing/suit/armor/grim/valhallan
		helmet = /obj/item/clothing/head/helmet/guardcap/valushanka
		belt_item = /obj/item/storage/belt/holster/security/guard/leather
		secondary = /obj/item/gun/energy/lasgun/laspistol/militarum
		switch(choice)
			if("Missile Specialist")
				primary = /obj/item/gun/launcher/rocket/krak
			if("Winter Soldier")
				primary = /obj/item/gun/projectile/automatic/autogun/valhalla
				belt_item = /obj/item/material/twohanded/ravenor/chainsword/guard
				supplies = list(/obj/item/ammo_magazine/autogun/militarum/ap = 3, /obj/item/cell/device/high/laspack = 1, /obj/item/grenade/frag/high_yield/krak = 1)
			if("Scout Trooper")
				primary = /obj/item/gun/energy/lasgun/kantrael
				secondary = /obj/item/gun/energy/lasgun/laspistol/hellpistol
				cloak_type = /obj/item/clothing/accessory/camo_cloak/snow
				supplies = list(/obj/item/cell/device/high/laspack = 2, /obj/item/cell/device/high/laspack/hotshot = 2, /obj/item/grenade/frag/high_yield/krak = 1, /obj/item/grenade/flashbang/triplex = 1)
			if("Sniper")
				primary = /obj/item/gun/energy/longlas/suppressed
			else
				return FALSE
	else if(regiment_title == "Maccabian Guardsman")
		regiment = "Maccabian Janissaries"
		helmet = /obj/item/clothing/head/helmet/flak/maccabian
		primary = /obj/item/gun/projectile/pistol/slug
		switch(choice)
			if("Jannisary")
				suit = /obj/item/clothing/suit/armor/grim/maccabian
				secondary = /obj/item/gun/projectile/automatic/slugrifle
				supplies = list(/obj/item/ammo_magazine/heavy/ap = 3, /obj/item/ammo_magazine/magnum/ap = 2)
			if("Shock Assault")
				suit = /obj/item/clothing/suit/armor/grim/maccabian/shock
				secondary = /obj/item/gun/projectile/automatic/autogun/a80
				supplies = list(/obj/item/clothing/accessory/armor_plate/flakheavy = 1, /obj/item/ammo_magazine/autogun = 3, /obj/item/ammo_magazine/magnum = 2)
			else
				return FALSE
	else if(regiment_title == "Catachan Guardsman")
		regiment = "Catachans"
		suit = /obj/item/clothing/suit/armor/grim/catachan
		helmet = /obj/item/clothing/head/helmet/guardcap/catachan
		switch(choice)
			if("Flamer")
				primary = /obj/item/gun/flamer
				secondary = /obj/item/gun/energy/lasgun/laspistol/militarum
				suit_storage = /obj/item/clothing/suit/promethium_tank
				kit_trait = /singleton/trait/general/flame_veteran
			if("Jungle Fighter")
				primary = /obj/item/gun/projectile/shotgun/doublebarrel/sawn
				secondary = /obj/item/gun/energy/lasgun/catachan
				supplies = list(/obj/item/cell/device/high/laspack/hotshot = 2, /obj/item/ammo_magazine/shotholder/ms = 1)
			if("Sniper")
				primary = /obj/item/gun/energy/longlas/suppressed
				secondary = /obj/item/gun/energy/lasgun/laspistol/militarum
				supplies = list(/obj/item/cell/device/high/laspack/hotshot = 3)
			else
				return FALSE
	else if(krieg)
		regiment = "Death Korps of Krieg"
		suit = /obj/item/clothing/suit/armor/grim/krieger
		helmet = /obj/item/clothing/head/helmet/flak/krieg
		secondary = /obj/item/gun/energy/lasgun/laspistol/lucius
		switch(choice)
			if("Line Infantry")
				primary = /obj/item/gun/energy/lasgun/lucius
				supplies = list(/obj/item/grenade/frag/stick = 2)
			if("Sniper")
				primary = /obj/item/gun/energy/longlas/krieg/suppressed
			if("Grenadier")
				primary = /obj/item/gun/energy/lasgun/hotshot/krieg
				suit = /obj/item/clothing/suit/armor/grim/krieger/grenadier
				helmet = /obj/item/clothing/head/helmet/flak/krieg/grenadier
				kit_trait = /singleton/trait/general/krieg_grenadier
			else
				return FALSE
	else if(regiment_title == title)
		regiment = "Cadians"
		suit = /obj/item/clothing/suit/armor/grim/cadian
		helmet = /obj/item/clothing/head/helmet/flak
		secondary = /obj/item/gun/energy/lasgun/laspistol/militarum
		switch(choice)
			if("Missile Specialist")
				primary = /obj/item/gun/launcher/rocket/krak
			if("Assault Trooper")
				primary = /obj/item/gun/energy/lasgun/kantrael
				secondary = /obj/item/gun/energy/lasgun/laspistol/hellpistol
				supplies = list(/obj/item/cell/device/high/laspack = 2, /obj/item/cell/device/high/laspack/hotshot = 2, /obj/item/grenade/flashbang/triplex = 1)
				kit_trait = /singleton/trait/general/assault_trooper
			if("Sniper")
				primary = /obj/item/gun/energy/longlas/suppressed
			if("Heavy Trooper")
				primary = prob(25) ? /obj/item/gun/projectile/automatic/autocannon/assault/human : /obj/item/gun/projectile/automatic/autogun/stubber
				suit = /obj/item/clothing/suit/armor/grim/cadian/heavy/support
				helmet = /obj/item/clothing/head/helmet/flak/heavy
				supplies = list(/obj/item/ammo_magazine/autogunheavy/ap = 1, /obj/item/ammo_magazine/autogunheavy/ms = 1, /obj/item/grenade/frag/high_yield/krak = 1)
			else
				return FALSE
	else
		return FALSE

	if(choice == "Missile Specialist")
		supplies = list(/obj/item/ammo_casing/rocket/krak = 3, /obj/item/cell/device/high/laspack = 1)
	if(choice == "Sniper" && (valhallan || regiment_title == title))
		if(!(cloak_colour in cloak_colours))
			return FALSE
		cloak_type = cloak_colours[cloak_colour]
		supplies = list(/obj/item/cell/device/high/laspack/hotshot = 3)

	if(at_muster)
		// Commit before equipping. A second open prompt must never issue another kit.
		H.mind.guard_speciality = choice
		H.mind.guard_muster = null
		H.mind.guard_muster_title = null
		H.verbs -= /mob/living/carbon/human/proc/choose_guard_speciality
		if(kit_trait)
			H.GrantTrait(kit_trait, TRAIT_LEVEL_EXISTS, type)
	if(belt_item)
		issue_guard_item(H, belt_item, slot_belt)
	if(krieg)
		var/grenadier = choice == "Grenadier"
		issue_guard_item(H, grenadier ? /obj/item/clothing/mask/gas/krieg/grenadier : /obj/item/clothing/mask/gas/krieg, slot_wear_mask)
		issue_guard_item(H, grenadier ? /obj/item/clothing/gloves/thick/swat/grenadier : /obj/item/clothing/gloves/thick/swat/krieg, slot_gloves)
		issue_guard_item(H, grenadier ? /obj/item/clothing/shoes/jackboots/krieg/grenadier : /obj/item/clothing/shoes/jackboots/krieg, slot_shoes)
	issue_guard_item(H, suit, slot_wear_suit, cloak_type)
	if(suit_storage)
		issue_guard_item(H, suit_storage, slot_s_store)
	issue_guard_item(H, helmet, slot_head)
	issue_guard_item(H, primary, slot_l_hand)
	issue_guard_item(H, secondary, slot_r_hand)
	for(var/path in supplies)
		for(var/i in 1 to supplies[path])
			issue_guard_item(H, path, slot_in_backpack)
	H.update_icons()
	if(at_muster)
		to_chat(H, SPAN_NOTICE("You muster with the [regiment] as [choice]."))
	return TRUE

/datum/job/guardsman/proc/issue_guard_item(mob/living/carbon/human/H, path, slot, accessory_type)
	var/obj/item/I = new path(H)
	if(accessory_type)
		var/obj/item/clothing/S = I
		var/obj/item/clothing/accessory/A = new accessory_type(S)
		apply_fingerprints_to_item(H, A)
		S.attach_accessory(null, A)
	apply_fingerprints_to_item(H, I)
	H.equip_to_slot_or_store_or_drop(I, slot)

/datum/job/proc/apply_guard_training(mob/living/carbon/human/H, current_title)
	var/pain_level = TRAIT_LEVEL_MODERATE
	switch(current_title)
		if("Catachan Guardsman", "Catachan Sergeant")
			if(current_title == "Catachan Sergeant")
				H.GrantTrait(/singleton/trait/general/jungle_veteran, TRAIT_LEVEL_EXISTS, type)
			return apply_catachan_training(H)
		if("Cadian Guardsman", "Cadian Captain")
			H.GrantTrait(/singleton/trait/general/steady, TRAIT_LEVEL_MODERATE, type)
			H.GrantTrait(/singleton/trait/general/shock_trooper, TRAIT_LEVEL_EXISTS, type)
			H.GrantTrait(/singleton/trait/general/fast, TRAIT_LEVEL_MINOR, type)
		if("Maccabian Guardsman", "Maccabian Sergeant")
			H.set_physiology_modifiers("guard_training", list("stun" = 0.80, "weaken" = 0.80, "load" = 0.85, "resistance" = 1.05, "disturbance" = 0.85, "mental_resistance" = 5))
		if("Krieg Guardsman", "Krieg Captain")
			pain_level = TRAIT_LEVEL_MAJOR
			H.GrantTrait(/singleton/trait/general/siege_veteran, TRAIT_LEVEL_EXISTS, type)
		if("Valhallan Guardsman", "Valhallan Captain")
			H.GrantTrait(/singleton/trait/general/steady, TRAIT_LEVEL_MODERATE, type)
			H.GrantTrait(/singleton/trait/general/winter_campaigner, TRAIT_LEVEL_EXISTS, type)
			H.set_physiology_modifiers("guard_training", list("pain" = 0.75 / 0.80))
		else
			return
	H.GrantTrait(/singleton/trait/general/pain_tolerance, pain_level, type)

/datum/job/guardsman/get_description_blurb()
	return "You are a Guardsman of the Astra Militarum, one of a number of soldiers drawn from various regiments to accompany the Rogue Trader on their expedition into the Ghoul Stars."

/datum/job/guardsman/equip(mob/living/carbon/human/H)
	..()
	var/current_name = H.real_name
	var/current_title = trimtext(H.mind.role_alt_title)
	H.voice_in_head(pick(GLOB.lone_thoughts))
	H.ensure_job_species()
	H.species.unarmed_types = list(
		/datum/unarmed_attack/stomp/strong,
		/datum/unarmed_attack/kick/strong,
		/datum/unarmed_attack/punch/strong,
		/datum/unarmed_attack/bite
	)
	H.species.unarmed_attacks = list()
	for(var/attack_type in H.species.unarmed_types)
		H.species.unarmed_attacks += new attack_type()
	if(current_title && (H.mind.role_alt_title in alt_titles))
		current_title = trimtext(H.mind.role_alt_title) // Use alt_title if selected
	else
		current_title = title // use default title
	H.fully_replace_character_name("[current_name]")
	apply_guard_training(H, current_title)
	to_chat(H, "<span class='notice'><b><font size=2>[current_title]<br>[get_description_blurb()]</font></b></span>")
	return
