
/datum/job/chaplain_militant
	title = "Chaplain Militant" // alt roles; confessor
	department = "Service"
	department_flag = SRV
	total_positions = 1
	spawn_positions = 1
	minimum_character_age = list(SPECIES_HUMAN = 24)
	ideal_character_age = 40
	starting_money = 1800
	minimal_player_age = 0
	supervisors = "the God-Emperor"
	outfit_type = /singleton/hierarchy/outfit/job/torch/crew/service/chaplain
	allowed_branches = list(
		/datum/mil_branch/civilian)
	allowed_ranks = list(
		/datum/mil_rank/civ/civ)
	attribute_points = 20
	combat_points = 12
	skill_points = 16
	min_skill = list(
		SKILL_DEXTERITY = SKILL_EXPERIENCED,
		SKILL_STRENGTH = SKILL_EXPERIENCED,
		SKILL_WILLPOWER = SKILL_MASTER,
		SKILL_BUREAUCRACY = SKILL_EXPERIENCED,
		SKILL_COMBAT = SKILL_EXPERIENCED,
		SKILL_VIGOR = SKILL_TRAINED,
	)

	max_skill = list(	SKILL_VIGOR = SKILL_DEMIGOD,
						SKILL_COMBAT = SKILL_LEGEND)

	access = list(
		access_dauntless, access_restricted, access_medical,
		access_medical_command, access_bridge)

/datum/job/chaplain_militant/get_description_blurb()
	return "You are a priest of the Adeptus Ministorum accompanying the Rogue Trader into the Ghoul Stars, entrusted with the spiritual welfare of the crew and the persecution of heresy aboard the Dauntless."

/datum/job/chaplain_militant/equip(mob/living/carbon/human/H)
	..()
	H.GrantTrait(/singleton/trait/general/pain_tolerance, TRAIT_LEVEL_MODERATE, type)
	H.GrantTrait(/singleton/trait/general/exorcist, TRAIT_LEVEL_EXISTS, type)
	H.GrantTrait(/singleton/trait/general/consecration, TRAIT_LEVEL_MODERATE, type)
	H.issue_exorcist_kit()
	if(!H.HasTrait(/singleton/trait/general/pentagrammatic_knowledge) && !H.HasTrait(/singleton/trait/general/hexagrammatic_knowledge) && prob(50))
		H.GrantTrait(pick(/singleton/trait/general/pentagrammatic_knowledge, /singleton/trait/general/hexagrammatic_knowledge), TRAIT_LEVEL_EXISTS, type)
	H.equip_to_slot_or_store_or_drop(new /obj/item/flame/candle/scented/incense/ecclesiarchy, slot_in_backpack)
	H.equip_to_slot_or_store_or_drop(new /obj/item/flame/candle/scented/incense/ecclesiarchy, slot_in_backpack)
	H.equip_to_slot_or_store_or_drop(new /obj/item/flame/candle/scented/incense/consecrated, slot_in_backpack)
	H.equip_to_slot_or_store_or_drop(new /obj/item/card/id/key/grand/reliquary, slot_in_backpack)
	var/current_name = H.real_name
	var/current_title = trimtext(H.mind.role_alt_title)
	H.voice_in_head(pick(GLOB.lone_thoughts))
	H.fully_replace_character_name("Chaplain [current_name]")
	// Only the six rounds issued here bear wards.
	var/obj/item/gun/projectile/revolver/imperial/sidearm = new
	for(var/i = 1 to min(6, length(sidearm.loaded)))
		var/obj/item/ammo_casing/round = sidearm.loaded[i]
		round.BB.engraved_rune = (i % 2) ? /singleton/trait/general/pentagrammatic_knowledge : /singleton/trait/general/hexagrammatic_knowledge
	H.equip_to_slot_or_store_or_drop(sidearm, slot_belt)
	to_chat(H, SPAN_NOTICE("Your revolver holds three pairs of pentagrammatic and hexagrammatic rounds, followed by three ordinary rounds."))
	if(current_title && (H.mind.role_alt_title in alt_titles))
		current_title = trimtext(H.mind.role_alt_title) // Use alt_title if selected
	else
		current_title = title // use default title
	return


/datum/job/chamber_assistant
	starting_money = 500
	title = "Chamber Assistant"
	department = "Service"
	department_flag = SRV // alt roles; Agri-worker. Servant.
	total_positions = 1
	spawn_positions = 1
	supervisors = "the Chaplain Militant and the Seneschal"
	create_record = FALSE
	minimum_character_age = list(SPECIES_HUMAN = 18)
	ideal_character_age = 20
	outfit_type = /singleton/hierarchy/outfit/job/torch/crew/service/janitor
	allowed_branches = list(
		/datum/mil_branch/civilian
	)
	allowed_ranks = list(
		/datum/mil_rank/civ/civ
	)
	attribute_points = 20
	combat_points = 12
	skill_points = 26
	min_skill = list(SKILL_COOKING = SKILL_TRAINED, SKILL_CONSTRUCTION = SKILL_TRAINED)

	max_skill = list(	SKILL_DEVICES = SKILL_MASTER,
						SKILL_VIGOR = SKILL_DEMIGOD,
						SKILL_GUNS = SKILL_MASTER,
						SKILL_COMBAT = SKILL_MASTER)
	access = list(
		access_dauntless, access_restricted, access_medical)

/datum/job/chamber_assistant/get_description_blurb()
	return "You are a servant of the Rogue Trader's household, attending to the Seneschal and assisting the Chaplain Militant in the performance of religious rites."

/datum/job/chamber_assistant/equip(mob/living/carbon/human/H)
	..()
	H.GrantTrait(/singleton/trait/general/hard_labour, TRAIT_LEVEL_EXISTS, type)
	var/current_name = H.real_name
	var/current_title = trimtext(H.mind.role_alt_title)
	H.voice_in_head(pick(GLOB.lone_thoughts))
	H.fully_replace_character_name("[current_name]")
	if(current_title && (H.mind.role_alt_title in alt_titles))
		current_title = trimtext(H.mind.role_alt_title) // Use alt_title if selected
	else
		current_title = title // use default title
	H.verbs += /mob/living/proc/set_ambition
	return

/datum/job/chamber_magister
	starting_money = 1500
	title = "Tavern Keeper" // alt_titles; innkeeper. gets shotgun. magister has a las pistol.
	department = "Service"
	department_flag = SRV
	total_positions = 1
	spawn_positions = 1
	minimum_character_age = list(SPECIES_HUMAN = 20)
	supervisors = "the Rogue Trader"
	outfit_type = /singleton/hierarchy/outfit/job/torch/crew/service/magister
	allowed_branches = list(
		/datum/mil_branch/civilian
	)
	allowed_ranks = list(
		/datum/mil_rank/civ/civ
	)
	attribute_points = 20
	combat_points = 12
	skill_points = 28
	min_skill = list(
		SKILL_COOKING = SKILL_MASTER,
		SKILL_FINANCE = SKILL_EXPERIENCED,
		SKILL_COMBAT = SKILL_TRAINED,
	)

	max_skill = list(	SKILL_DEVICES = SKILL_MASTER,
						SKILL_VIGOR = SKILL_DEMIGOD,
						SKILL_GUNS = SKILL_MASTER,
						SKILL_COMBAT = SKILL_MASTER)
	access = list(
		access_dauntless, access_tavern, access_tavernback, access_tavern2, access_tavern3, access_tavern4, access_mechanicus, access_medical)

/datum/job/chamber_magister/get_description_blurb()
	return "You run the ship's tavern and trade with the crew."

/datum/job/chamber_magister/equip(mob/living/carbon/human/H)
	..()
	var/current_name = H.real_name
	var/current_title = trimtext(H.mind.role_alt_title)
	H.voice_in_head(pick(GLOB.lone_thoughts))
	H.fully_replace_character_name("[current_name]")
	if(current_title && (H.mind.role_alt_title in alt_titles))
		current_title = trimtext(H.mind.role_alt_title) // Use alt_title if selected
	else
		current_title = title // use default title
	H.verbs += /mob/living/proc/set_ambition
	return

/datum/job/noble_guest
	title = "Noble Heir" // alt titles; noble heir, planetary governor, xenos ambassador(use the tithe to_world stuff for this)
	department = "Supply"
	department_flag = SUP
	create_record = FALSE
	total_positions = 2
	spawn_positions = 2
	supervisors = "the Executive Officer"
	starting_money = 4500
	minimal_player_age = 0
	outfit_type = /singleton/hierarchy/outfit/job/torch/crew/service/guest
	allowed_branches = list(
		/datum/mil_branch/civilian
	)
	allowed_ranks = list(
		/datum/mil_rank/fleet/e6,
		/datum/mil_rank/ec/e7,
		/datum/mil_rank/fleet/e7,
		/datum/mil_rank/fleet/e8
	)
	attribute_points = 12
	combat_points = 4
	skill_points = 24
	min_skill = list(
		SKILL_FINANCE = SKILL_EXPERIENCED,
		SKILL_BUREAUCRACY = SKILL_EXPERIENCED,
	)

	max_skill = list(	SKILL_DEVICES = SKILL_MASTER,
						SKILL_VIGOR = SKILL_DEMIGOD,
						SKILL_GUNS = SKILL_MASTER,
						SKILL_COMBAT = SKILL_MASTER)

	access = list(
		access_dauntless, access_restricted, access_restricted_command, access_mechanicus, access_medical,
		access_medical_command, access_bridge)

	software_on_spawn = list(/datum/computer_file/program/supply,
							 /datum/computer_file/program/deck_management,
							 /datum/computer_file/program/reports)

/datum/job/administratum_ordinate
	title = "Administratum Ordinate"
	department = "Support"
	department_flag = SPT
	total_positions = 1
	spawn_positions = 1
	starting_money = 1500
	supervisors = "the Seneschal"
	outfit_type = /singleton/hierarchy/outfit/job/torch/crew/service/crewman/ordinate
	access = list(access_dauntless, access_bridge, access_change_ids)
	software_on_spawn = list(/datum/computer_file/program/card_mod, /datum/computer_file/program/records)
	attribute_points = 20
	combat_points = 12
	skill_points = 28
	min_skill = list(SKILL_BUREAUCRACY = SKILL_MASTER, SKILL_COMPUTER = SKILL_EXPERIENCED, SKILL_FINANCE = SKILL_TRAINED)
	max_skill = list(SKILL_BUREAUCRACY = SKILL_MASTER, SKILL_COMPUTER = SKILL_MAX, SKILL_FINANCE = SKILL_MAX)

/datum/job/administratum_ordinate/get_description_blurb()
	return "You are an Ordinate of the Adeptus Administratum serving under the Seneschal. You maintain the crew records, amend identification cards and stamp permits."

/datum/job/administratum_ordinate/equip(mob/living/carbon/human/H)
	..()
	H.voice_in_head(pick(GLOB.lone_thoughts))
	to_chat(H,"<span class='danger'><b><font size=4>THE ADMINISTRATUM ORDINATE</font></b></span>")
	to_chat(H, SPAN_NOTICE(get_description_blurb()))
	H.equip_to_slot_or_store_or_drop(new /obj/item/card/id/key/grand/ordinate, slot_in_backpack)
	H.equip_to_slot_or_store_or_drop(new /obj/item/book/manual/law(H), slot_in_backpack)

/datum/job/administratum_ordinate/post_equip_rank(mob/living/carbon/human/H, alt_title)
	..()
	H.equip_to_slot_or_store_or_drop(new /obj/item/modular_computer/laptop/preset/custom_loadout/cheap(H), slot_in_backpack)

/datum/job/deck_scum
	starting_money = 400
	title = "Deck Scum"
	department = "Supply"
	department_flag = SUP
	total_positions = 12
	spawn_positions = 12
	create_record = FALSE
	outfit_type = /singleton/hierarchy/outfit/job/torch/crew/service/crewman
	alt_titles = list(
		"Penitent",
		"Pathfinder",
		"Miner",
		"Ganger"

	)
	allowed_branches = list(
		/datum/mil_branch/civilian
	)
	allowed_ranks = list(
		/datum/mil_rank/civ/civ
	)

	access = list(
		access_dauntless, access_medical, access_mechanicus)

	title_training = list(
		"Penitent" = list("Attributes" = 16, SKILL_WILLPOWER = 12),
		"Pathfinder" = list("Attributes" = 16, "Combat" = 12, SKILL_DEXTERITY = 12, SKILL_GUNS = 10),
		"Miner" = list("Attributes" = 16, SKILL_STRENGTH = 12),
		"Ganger" = list("Combat" = 12, SKILL_GUNS = 10, SKILL_COMBAT = 10)
	)
	attribute_points = 20
	combat_points = 20
	skill_points = 28
	min_skill = list(
		SKILL_CONSTRUCTION = SKILL_TRAINED,
		SKILL_ELECTRICAL = SKILL_TRAINED,
	)

	max_skill = list(	SKILL_CONSTRUCTION = SKILL_MASTER,
						SKILL_DEVICES = SKILL_MASTER,
						SKILL_COMPUTER = SKILL_MASTER,
						SKILL_ELECTRICAL = SKILL_MASTER,
						SKILL_ENGINES = SKILL_MASTER,
						SKILL_PILOT = SKILL_MASTER,
						SKILL_COMBAT = SKILL_MASTER,
						SKILL_GUNS = SKILL_MASTER,
						SKILL_VIGOR = SKILL_DEMIGOD)

/datum/job/deck_scum/get_description_blurb()
	return "You're a member of the crew aboard the Rogue Trader's ship."

/datum/job/deck_scum/equip(mob/living/carbon/human/H)
	var/current_name = H.real_name
	var/current_title = trimtext(H.mind.role_alt_title)
	H.voice_in_head(pick(GLOB.lone_thoughts))
	H.fully_replace_character_name("[current_name]")
	if(current_title && (H.mind.role_alt_title in alt_titles))
		current_title = trimtext(H.mind.role_alt_title) // Use alt_title if selected
	else
		current_title = title // use default title
	// The ID and pockets need the uniform before the base outfit equips them.
	var/uniform_type
	switch(current_title)
		if("Penitent")
			uniform_type = pick(
				85;/obj/item/clothing/under/rank/penitent,
				15;/obj/item/clothing/under/rank/victorian
			)
		if("Pathfinder")
			uniform_type = pick(
				10;/obj/item/clothing/under/rank/victorian,
				9;/obj/item/clothing/under/rank/victorian/grey,
				81;/obj/item/clothing/under/rank/victorian/redbl
			)
		if("Ganger")
			uniform_type = /obj/item/clothing/under/casual_pants/baggy/blackjeans
		else
			uniform_type = pick(
				8;/obj/item/clothing/under/rank/victorian,
				4;/obj/item/clothing/under/rank/victorian/blred,
				2;/obj/item/clothing/under/rank/victorian/grey,
				1;/obj/item/clothing/under/rank/victorian/black,
				1;/obj/item/clothing/under/rank/victorian/redbl
			)
	H.equip_to_slot_or_store_or_drop(new uniform_type(H), slot_w_uniform)
	..()
	if(current_title == "Penitent" || current_title == "Deck Scum" || current_title == "Pathfinder" || current_title == "Miner" || current_title == "Ganger")
		to_chat(H, SPAN_NOTICE(get_description_blurb()))
		H.GrantTrait(/singleton/trait/general/pain_tolerance, current_title == "Penitent" ? TRAIT_LEVEL_MODERATE : TRAIT_LEVEL_MINOR, type)
		if(current_title == "Penitent")
			H.GrantTrait(/singleton/trait/general/rationing, TRAIT_LEVEL_EXISTS, type)
			H.GrantTrait(/singleton/trait/general/steady, TRAIT_LEVEL_MINOR, type)
			if(uniform_type == /obj/item/clothing/under/rank/penitent)
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/grim/pilgrim/penitent, slot_wear_suit)
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/head/helmet/pilgrimcap/pleb, slot_head)
				H.equip_to_slot_or_store_or_drop(new /obj/item/material/twohanded/ravenor/knife/glaive, slot_belt)
			else
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/head/helmet/pilgrimhelm/flak/metal, slot_head)
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/grim/scrapforged/duster, slot_wear_suit)
				H.equip_to_slot_or_store_or_drop(new /obj/item/material/twohanded/ravenor/knife, slot_in_backpack)
				H.equip_to_slot_or_store_or_drop(new /obj/item/gun/projectile/pistol/stub/talon, slot_in_backpack)
				H.equip_to_slot_or_store_or_drop(new /obj/item/ammo_magazine/pistol/small/ap, slot_in_backpack)
		else if(current_title == "Pathfinder")
			H.GrantTrait(/singleton/trait/general/fieldcraft, TRAIT_LEVEL_EXISTS, type)
			H.GrantTrait(/singleton/trait/general/fast, TRAIT_LEVEL_MINOR, type)
			H.equip_to_slot_or_store_or_drop(new /obj/item/material/twohanded/ravenor/knife/trench, slot_in_backpack)
			if(uniform_type == /obj/item/clothing/under/rank/victorian)
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/head/helmet/pilgrimhelm/flak/ranger, slot_head)
				H.equip_to_slot_or_store_or_drop(new /obj/item/book/manual/chef_recipes(get_turf(src)))
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/grim/scrapforged/ranger2, slot_wear_suit)
			else if(uniform_type == /obj/item/clothing/under/rank/victorian/grey)
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/head/helmet/pilgrimhelm/flak/ranger/alt, slot_head)
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/grim/scrapforged/ranger3, slot_wear_suit)
			else
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/head/helmet/pilgrimhelm/flak/metal, slot_head)
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/grim/scrapforged/duster, slot_wear_suit)
		else if(current_title == "Ganger")
			H.GrantTrait(/singleton/trait/general/close_combat, TRAIT_LEVEL_EXISTS, type)
			var/list/ganger_armours = list(
				/obj/item/clothing/suit/armor/grim/scrapforged/heavyplate,
				/obj/item/clothing/suit/armor/grim/scrapforged/heavycuirass,
				/obj/item/clothing/suit/armor/grim/scrapforged/heavyflak
			)
			var/list/ganger_helmets = list(
				/obj/item/clothing/head/helmet/pilgrimhelm/metalvisor,
				/obj/item/clothing/head/helmet/pilgrimhelm/flak,
				/obj/item/clothing/head/helmet/pilgrimhelm/flak/metalheavy
			)
			var/armour_type = pick(ganger_armours)
			H.equip_to_slot_or_store_or_drop(new armour_type, slot_wear_suit)
			var/helmet_type = pick(ganger_helmets)
			H.equip_to_slot_or_store_or_drop(new helmet_type, slot_head)
			H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/gloves/guards, slot_gloves)
			H.equip_to_slot_or_store_or_drop(new /obj/item/material/twohanded/ravenor/sword/chopper, slot_belt)
		else if(current_title == "Deck Scum")
			H.GrantTrait(/singleton/trait/general/rationing, TRAIT_LEVEL_EXISTS, type)
			H.equip_to_slot_or_store_or_drop(new /obj/item/material/twohanded/ravenor/knife, slot_in_backpack)
			if(uniform_type == /obj/item/clothing/under/rank/victorian)
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/grim/hiver/smuggler, slot_wear_suit)
				H.equip_to_slot_or_store_or_drop(new /obj/item/reagent_containers/syringe/steroid, slot_in_backpack)
				H.equip_to_slot_or_store_or_drop(new /obj/item/reagent_containers/syringe/steroid, slot_in_backpack)
				H.equip_to_slot_or_store_or_drop(new /obj/item/reagent_containers/syringe/steroid, slot_in_backpack)
			else if(uniform_type == /obj/item/clothing/under/rank/victorian/blred)
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/grim/hiver/leatherjacket, slot_wear_suit)
				H.equip_to_slot_or_store_or_drop(new /obj/item/reagent_containers/syringe/drugs, slot_in_backpack)
				H.equip_to_slot_or_store_or_drop(new /obj/item/reagent_containers/pill/zoom, slot_in_backpack)
				H.equip_to_slot_or_store_or_drop(new /obj/item/reagent_containers/dropper/peridaxon, slot_in_backpack)
			else if(uniform_type == /obj/item/clothing/under/rank/victorian/grey)
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/grim/hiver/slumcoat, slot_wear_suit)
				H.equip_to_slot_or_store_or_drop(new /obj/item/reagent_containers/hypospray/autoinjector/combatpain, slot_in_backpack)
				H.equip_to_slot_or_store_or_drop(new /obj/item/reagent_containers/hypospray/autoinjector/antirad, slot_in_backpack)
				H.equip_to_slot_or_store_or_drop(new /obj/item/reagent_containers/hypospray/autoinjector/combatstim, slot_in_backpack)
				H.equip_to_slot_or_store_or_drop(new /obj/item/book/manual/chef_recipes(get_turf(src)))
			else if(uniform_type == /obj/item/clothing/under/rank/victorian/black)
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/grim/hiver/scum, slot_wear_suit)
				H.equip_to_slot_or_store_or_drop(new /obj/item/reagent_containers/hypospray/autoinjector/mindbreaker, slot_in_backpack)
				H.equip_to_slot_or_store_or_drop(new /obj/item/reagent_containers/hypospray/autoinjector/detox, slot_in_backpack)
				H.equip_to_slot_or_store_or_drop(new /obj/item/reagent_containers/hypospray/autoinjector/pain, slot_in_backpack)
			else
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/grim/hiver, slot_wear_suit)
				H.equip_to_slot_or_store_or_drop(new /obj/item/reagent_containers/hypospray/autoinjector/mindbreaker, slot_in_backpack)
				H.equip_to_slot_or_store_or_drop(new /obj/item/reagent_containers/hypospray/autoinjector/detox, slot_in_backpack)
				H.equip_to_slot_or_store_or_drop(new /obj/item/reagent_containers/hypospray/autoinjector/pain, slot_in_backpack)
		else if(current_title == "Miner")
			H.GrantTrait(/singleton/trait/general/steady, TRAIT_LEVEL_MINOR, type)
			H.GrantTrait(/singleton/trait/general/hard_labour, TRAIT_LEVEL_EXISTS, type)
			H.equip_to_slot_or_store_or_drop(new /obj/item/material/twohanded/ravenor/knife, slot_in_backpack)
			H.GrantTrait(/singleton/trait/general/void_hardened, TRAIT_LEVEL_EXISTS, type)
			if(uniform_type == /obj/item/clothing/under/rank/victorian)
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/feudal/holyplate, slot_wear_suit)
				H.equip_to_slot_or_store_or_drop(new /obj/item/pickaxe/hand, slot_l_hand)
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/head/helmet/pilgrimhelm/hevhelm/hero, slot_head)
			else if(uniform_type == /obj/item/clothing/under/rank/victorian/blred)
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/feudal/holyplate/brigandine, slot_wear_suit)
				H.equip_to_slot_or_store_or_drop(new /obj/item/pickaxe/hand, slot_l_hand)
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/head/helmet/pilgrimhelm/hauberk, slot_head)
			else if(uniform_type == /obj/item/clothing/under/rank/victorian/grey)
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/feudal/hauberkheavy, slot_wear_suit)
				H.equip_to_slot_or_store_or_drop(new /obj/item/pickaxe, slot_l_hand)
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/head/helmet/pilgrimhelm/hevhelm, slot_head)
			else if(uniform_type == /obj/item/clothing/under/rank/victorian/black)
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/feudal/breastplate, slot_wear_suit)
				H.equip_to_slot_or_store_or_drop(new /obj/item/pickaxe, slot_l_hand)
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/head/helmet/pilgrimhelm/hevhelm/siege, slot_head)
			else
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/feudal/cuirass, slot_wear_suit)
				H.equip_to_slot_or_store_or_drop(new /obj/item/pickaxe/hand, slot_l_hand)
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/head/helmet/pilgrimhelm/hevhelm/feudal, slot_head)
				H.equip_to_slot_or_store_or_drop(new /obj/item/book/manual/chef_recipes(get_turf(src)))
	return

/datum/job/qm
	title = "Chief Steward"
	department = "Service"
	department_flag = SRV
	total_positions = 1
	spawn_positions = 1
	minimum_character_age = list(SPECIES_HUMAN = 28)
	ideal_character_age = 35
	starting_money = 2000
	minimal_player_age = 7
	supervisors = "the Executive Officer"
	outfit_type = /singleton/hierarchy/outfit/job/torch/crew/service/chief_steward
	allowed_branches = list(
		/datum/mil_branch/civilian
	)
	allowed_ranks = list(
		/datum/mil_rank/civ/civ
	)
	min_skill = list( // 9 points
		SKILL_BUREAUCRACY = SKILL_TRAINED, // 2 points
		SKILL_COOKING = SKILL_TRAINED, // 2 points
		SKILL_BOTANY = SKILL_BASIC, // 1 point
		SKILL_CHEMISTRY = SKILL_BASIC // 4 points
	)
	access = list(
		access_bridge,
		access_torch_fax,
		access_chief_steward,
		access_solgov_crew,
		access_radio_comm,
		access_radio_serv,
		access_magos,
		access_janitor,
		access_commissary,
		access_hydroponics,
		access_kitchen,
		access_o_mess
	)

/datum/job/battle_sister
	title = "Sister of Battle"
	required_gender = FEMALE
	department = "Service"
	department_flag = SRV
	total_positions = 0
	spawn_positions = 0
	latejoin_at_spawnpoints = TRUE
	minimum_character_age = list(SPECIES_HUMAN = 24)
	ideal_character_age = 35
	starting_money = 500
	supervisors = "the Chaplain Militant"
	allowed_branches = list(/datum/mil_branch/civilian)
	allowed_ranks = list(/datum/mil_rank/civ/civ)
	access = list(access_dauntless, access_restricted)
	attribute_points = 20
	combat_points = 12
	skill_points = 16
	min_skill = list(
		SKILL_STRENGTH = SKILL_EXPERIENCED,
		SKILL_WILLPOWER = SKILL_MASTER,
		SKILL_COMBAT = SKILL_MASTER,
		SKILL_GUNS = SKILL_MASTER,
		SKILL_VIGOR = SKILL_MASTER
	)
	outfit_type = /singleton/hierarchy/outfit/job/torch/crew/battle_sister
	alt_titles = list(
		"Order of the Sacred Rose" = /singleton/hierarchy/outfit/job/torch/crew/battle_sister,
		"Order of Our Martyred Lady" = /singleton/hierarchy/outfit/job/torch/crew/battle_sister/martyr,
		"Order of the Bloody Rose" = /singleton/hierarchy/outfit/job/torch/crew/battle_sister/bloody,
		"Sister Repentia" = /singleton/hierarchy/outfit/job/torch/crew/battle_sister/repentia
	)

/datum/job/battle_sister/get_description_blurb()
	return "You are a Sister of Battle serving aboard the Dauntless under the Chaplain Militant."

/datum/job/battle_sister/equip(mob/living/carbon/human/H)
	..()
	H.GrantTrait(/singleton/trait/general/chaos_discernment, TRAIT_LEVEL_EXISTS, type)
	H.fully_replace_character_name("Sister [H.real_name]")

/obj/item/card/id/torch/crew/service/battle_sister
	job_access_type = /datum/job/battle_sister

/singleton/hierarchy/outfit/job/torch/crew/battle_sister
	name = OUTFIT_JOB_NAME("Order of the Sacred Rose")
	flags = OUTFIT_USES_ACCOUNT | OUTFIT_USES_EMAIL
	id_types = list(/obj/item/card/id/torch/crew/service/battle_sister)
	uniform = /obj/item/clothing/under/guard/uniform/sisterofbattle
	suit = /obj/item/clothing/suit/armor/sister/sacredrosepower
	head = /obj/item/clothing/head/helmet/sisterofbattle
	shoes = /obj/item/clothing/shoes/jackboots/sisterofbattle
	gloves = /obj/item/clothing/gloves/thick/swat/sister
	back = /obj/item/storage/backpack/satchel/warfare/sisterofbattle
	belt = /obj/item/material/twohanded/ravenor/chainsword
	l_hand = /obj/item/gun/projectile/automatic/boltrifle/lockebolter/sister
	r_hand = /obj/item/gun/projectile/pistol/bolt_pistol/sob
	backpack_contents = list(/obj/item/ammo_magazine/bolt_rifle_magazine/sister = 2, /obj/item/ammo_magazine/bolt_pistol_magazine = 1)

/singleton/hierarchy/outfit/job/torch/crew/battle_sister/martyr
	name = OUTFIT_JOB_NAME("Order of Our Martyred Lady")
	suit = /obj/item/clothing/suit/armor/sister/martyredpower
	head = /obj/item/clothing/head/helmet/sisterofbattle/mlsister
	shoes = /obj/item/clothing/shoes/jackboots/sisterofbattle/mlsister
	back = /obj/item/storage/backpack/satchel/warfare/sisterofbattle/mlsister

/singleton/hierarchy/outfit/job/torch/crew/battle_sister/bloody
	name = OUTFIT_JOB_NAME("Order of the Bloody Rose")
	suit = /obj/item/clothing/suit/armor/sister/bloodyrosepower
	head = /obj/item/clothing/head/helmet/sisterofbattle/brsister
	shoes = /obj/item/clothing/shoes/jackboots/sisterofbattle/brsister
	back = /obj/item/storage/backpack/satchel/warfare/sisterofbattle/brsister

/singleton/hierarchy/outfit/job/torch/crew/battle_sister/repentia
	name = OUTFIT_JOB_NAME("Sister Repentia")
	uniform = /obj/item/clothing/under/guard/uniform/sisterofbattle/repentia
	suit = /obj/item/clothing/suit/armor/sister/repentia
	head = /obj/item/clothing/head/helmet/sisterofbattle/repentia
	shoes = /obj/item/clothing/shoes/jackboots/sisterofbattle/repentia
	gloves = null
	back = /obj/item/storage/backpack/satchel/leather/black
	belt = null
	l_hand = /obj/item/material/twohanded/ravenor/chainsword/eviscerator
	r_hand = null
	backpack_contents = null
