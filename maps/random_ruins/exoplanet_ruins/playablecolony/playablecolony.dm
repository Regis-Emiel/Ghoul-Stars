#include "playablecolony_radio.dm"
#include "colony_imperial.dm"

/datum/map_template/ruin/exoplanet/playablecolony
	name = "Colony Tribal"
	id = "playablecolony"
	playable_archetype = /singleton/submap_archetype/playablecolony
	description = "a settlement built into the remains of an old Imperial colony"
	suffixes = list("playablecolony/colony.dmm")
	spawn_cost = 5
	template_flags = TEMPLATE_FLAG_CLEAR_CONTENTS | TEMPLATE_FLAG_NO_RUINS | TEMPLATE_FLAG_NO_RADS
	ruin_tags = RUIN_HUMAN|RUIN_HABITAT
	ban_ruins = list(/datum/map_template/ruin/exoplanet/colony_imperial)
	apc_test_exempt_areas = list(
		/area/map_template/colony/mineralprocessing = NO_SCRUBBER|NO_VENT
	)
	spawn_weight = 3

// Loot bundles unpack during atom initialization, including inside lockers.
/datum/map_template/ruin/exoplanet/playablecolony/init_atoms(list/atoms)
	. = ..()
	for(var/turf/T in atoms)
		if(!istype(get_area(T), /area/map_template/colony))
			continue
		for(var/obj/O in T)
			if(istype(O, /obj/item/gun))
				bind_tribal_gun(O)
			else if(length(O.contents))
				for(var/obj/item/gun/G in O.GetAllContents())
					bind_tribal_gun(G)

/datum/map_template/ruin/exoplanet/playablecolony/proc/bind_tribal_gun(obj/item/gun/G)
	if(QDELETED(G) || !G.icon || istype(G, /obj/item/gun/launcher/syringe))
		return
	G.name = "tribal [G.name]"
	G.desc += " Strips of hide bind the casing. The knots are stained with red ochre."

	// Work on a copy of the whole sheet so reloads and charge indicators still change.
	var/static/list/skins = list()
	var/key = "[G.icon]"
	if(!skins[key])
		var/icon/skin = icon(G.icon)
		var/icon/shade = icon('icons/effects/effects.dmi', "nothing", SOUTH, 1)
		var/icon/dye = icon(shade)
		shade.Crop(1, 1, skin.Width(), skin.Height())
		dye.Crop(1, 1, skin.Width(), skin.Height())
		shade.DrawBox("#fce4cc", 1, 1, skin.Width(), skin.Height())
		dye.DrawBox("#070301", 1, 1, skin.Width(), skin.Height())
		for(var/y = 11 to 22)
			var/x = 10 + round((y - 11) / 4)
			shade.DrawBox("#604434", x, y, x + 2, y)
			dye.DrawBox("#4e2114", x, y, x + 2, y)
			dye.DrawBox(y % 3 ? "#a77a4d" : "#64391e", x + 1, y)
			shade.DrawBox("#735244", 21, y, 23, y)
			dye.DrawBox("#421c11", 21, y, 23, y)
			dye.DrawBox(y % 3 ? "#943626" : "#cd995c", 22, y)
		skin.Blend(shade, ICON_MULTIPLY)
		skin.Blend(dye, ICON_ADD)
		skins[key] = skin
	G.icon = skins[key]

/singleton/submap_archetype/playablecolony
	colony_population_bonus = TRUE
	descriptor = "Colony Tribal"
	slot_budget = 4
	crew_jobs = list(
		/datum/job/submap/colonist,
		/datum/job/submap/colonist_noble,
		/datum/job/submap/colonistpathfinder,
		/datum/job/submap/colony_chirurgeon,
		/datum/job/submap/colony_artificer,
		/datum/job/submap/colony_gang_boss,
		/datum/job/submap/colony_ganger
	)

/obj/submap_landmark/spawnpoint/colonist_spawn
	name = "Landed Tribal"

/obj/submap_landmark/spawnpoint/colonist_spawn_noble
	name = "Landed Paladin"

/obj/submap_landmark/spawnpoint/colonist_spawn_pathfinder
	name = "Pathfinder"

/obj/submap_landmark/spawnpoint/colony_chirurgeon
	name = "Colony Chirurgeon"

/obj/submap_landmark/spawnpoint/colony_artificer
	name = "Colony Artificer"

/obj/submap_landmark/spawnpoint/colony_gang_boss
	name = "Gang Boss"

/obj/submap_landmark/spawnpoint/colony_ganger
	name = "Colony Ganger"

/obj/submap_landmark/joinable_submap/colony
	submap_datum_type = /datum/submap/colony_tribal
	name = "Colony Tribal"
	archetype = /singleton/submap_archetype/playablecolony

/datum/submap/colony_tribal/roll_budgeted_slots()
	..()
	var/datum/job/submap/boss = jobs["Gang Boss"]
	var/datum/job/submap/tribal = jobs["Landed Tribal"]
	var/datum/job/submap/ganger = jobs["Colony Ganger"]
	if(boss.total_positions && tribal.total_positions && length(ganger.spawnpoints))
		ganger.total_positions = tribal.total_positions
		tribal.total_positions = 0

/datum/job/submap/colony_gang_boss
	field_id_type = /obj/item/card/id/visitor
	imperial_issue = TRUE
	title = "Gang Boss"
	total_positions = 1
	spawn_chance = 30
	supervisors = "the colony"
	info = "You lead a small gang in the settlement. Two of your people are here with you."
	outfit_type = /singleton/hierarchy/outfit/job/colonist/gang_boss
	attribute_points = 20
	combat_points = 12
	skill_points = 16
	min_skill = list(
		SKILL_STRENGTH = SKILL_EXPERIENCED,
		SKILL_DEXTERITY = SKILL_EXPERIENCED,
		SKILL_COMBAT = SKILL_MASTER,
		SKILL_GUNS = SKILL_EXPERIENCED,
		SKILL_VIGOR = SKILL_TRAINED,
	)

	max_skill = list(	SKILL_DEVICES = SKILL_MASTER,
						SKILL_COMPUTER = SKILL_MASTER,
						SKILL_ELECTRICAL = SKILL_MASTER,
						SKILL_CONSTRUCTION = SKILL_MASTER,
						SKILL_ENGINES = SKILL_MASTER,
						SKILL_VIGOR = SKILL_DEMIGOD,
						SKILL_GUNS = SKILL_LEGEND,
						SKILL_COMBAT = SKILL_LEGEND,
						SKILL_PILOT = SKILL_MASTER)

/datum/job/submap/colony_gang_boss/equip(mob/living/carbon/human/H)
	..()
	H.GrantTrait(/singleton/trait/general/pain_tolerance, TRAIT_LEVEL_MODERATE, type)
	H.GrantTrait(/singleton/trait/general/steady, TRAIT_LEVEL_MINOR, type)
	H.GrantTrait(/singleton/trait/general/close_combat, TRAIT_LEVEL_EXISTS, type)
	H.equip_to_slot_or_store_or_drop(new /obj/item/storage/backpack/dufflebag/gangerloot, slot_l_hand)

/datum/job/submap/colony_ganger
	title = "Colony Ganger"
	total_positions = 0
	replace_on_disconnect = TRUE
	supervisors = "the Gang Boss"
	info = "You belong to a small gang in the settlement."
	outfit_type = /singleton/hierarchy/outfit/job/colonist/ganger
	attribute_points = 20
	combat_points = 16
	skill_points = 16
	min_skill = list(
		SKILL_DEXTERITY = SKILL_EXPERIENCED,
		SKILL_STRENGTH = SKILL_EXPERIENCED,
		SKILL_VIGOR = SKILL_TRAINED,
		SKILL_CONSTRUCTION = SKILL_TRAINED,
		SKILL_GUNS = SKILL_TRAINED,
		SKILL_COMBAT = SKILL_EXPERIENCED
	)

/datum/job/submap/colony_ganger/equip(mob/living/carbon/human/H)
	..()
	H.GrantTrait(/singleton/trait/general/pain_tolerance, TRAIT_LEVEL_MINOR, type)
	H.GrantTrait(/singleton/trait/general/close_combat, TRAIT_LEVEL_EXISTS, type)

/datum/job/submap/colonist_noble
	field_id_type = /obj/item/card/id/visitor
	imperial_issue = TRUE
	spawn_chance = 60
	title = "Landed Paladin"
	supervisors = "the colony"
	info = "The first settlers came to the fringe of the Ghoul Stars generations ago. Few here can still read the books they left behind. Passing ships sometimes stop to trade."
	total_positions = 1
	outfit_type = /singleton/hierarchy/outfit/job/colonist
	attribute_points = 24
	combat_points = 12
	skill_points = 16
	min_skill = list(
		SKILL_DEXTERITY = SKILL_EXPERIENCED,
		SKILL_STRENGTH = SKILL_EXPERIENCED,
		SKILL_WILLPOWER = SKILL_EXPERIENCED,
		SKILL_VIGOR = SKILL_EXPERIENCED,
		SKILL_COMBAT = SKILL_MASTER,
	)

	max_skill = list(	SKILL_CONSTRUCTION = SKILL_MASTER,
						SKILL_COMBAT = SKILL_LEGEND,
						SKILL_GUNS = SKILL_LEGEND,
						SKILL_VIGOR = SKILL_DEMIGOD)

/datum/job/submap/colonist_noble/equip(mob/living/carbon/human/H)
	..()
	H.GrantTrait(/singleton/trait/general/steady, TRAIT_LEVEL_MODERATE, type)
	H.GrantTrait(/singleton/trait/general/close_combat, TRAIT_LEVEL_EXISTS, type)
	H.GrantTrait(/singleton/trait/general/pain_tolerance, TRAIT_LEVEL_MODERATE, type)
	var/current_name = H.real_name
	var/current_title = trimtext(H.mind.role_alt_title)
	H.voice_in_head(pick(GLOB.lone_thoughts))
	H.fully_replace_character_name("[current_name]")
	if(current_title && (H.mind.role_alt_title in alt_titles))
		current_title = trimtext(H.mind.role_alt_title) // Use alt_title if selected
	else
		current_title = title // use default title
	to_chat(H,"<span class='danger'><b><font size=4>THE PALADIN</font></b></span>")
	to_chat(H, "<span class='notice'><b><font size=2>Once you bore arms for the Ecclesiarchy. Since your disgrace you've made a living selling your sword to the people of this colony. Some still come to you with questions of faith.</font></b></span>")
	H.GrantTrait(/singleton/trait/general/shock_trooper, TRAIT_LEVEL_EXISTS, type)
	H.equip_to_slot_or_store_or_drop(new /obj/item/material/twohanded/ravenor/knife/glaive, slot_belt)
	if(prob(50))
		H.equip_to_slot_or_store_or_drop(new /obj/item/shield/riot/metal, slot_r_hand)
	else
		H.equip_to_slot_or_store_or_drop(new /obj/item/shield/buckler, slot_r_hand)
	if(prob(50))
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/under/rank/victorian, slot_w_uniform)
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/feudal/holyplate, slot_wear_suit)
		H.equip_to_slot_or_store_or_drop(new /obj/item/material/twohanded/ravenor/sword/broadsword/adamantine, slot_belt)
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/head/helmet/pilgrimhelm/hevhelm/hero, slot_head)
	else if(prob(50))
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/under/rank/victorian/blred, slot_w_uniform)
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/feudal/holyplate/brigandine, slot_wear_suit)
		H.equip_to_slot_or_store_or_drop(new /obj/item/material/twohanded/ravenor/sword/cutro/adamantine, slot_belt)
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/head/helmet/pilgrimhelm/hauberk, slot_head)
	else if(prob(50))
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/under/rank/victorian/grey, slot_w_uniform)
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/feudal/hauberkheavy, slot_wear_suit)
		H.equip_to_slot_or_store_or_drop(new /obj/item/material/twohanded/ravenor/axe/bardiche/adamantine, slot_belt)
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/head/helmet/pilgrimhelm/hevhelm, slot_head)
	else if(prob(50))
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/under/rank/victorian/black, slot_w_uniform)
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/feudal/breastplate, slot_wear_suit)
		H.equip_to_slot_or_store_or_drop(new /obj/item/material/twohanded/ravenor/axe/spear/fuscina/adamantine, slot_belt)
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/head/helmet/pilgrimhelm/hevhelm/siege, slot_head)
	else
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/under/rank/victorian/redbl, slot_w_uniform)
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/feudal/cuirass, slot_wear_suit)
		H.equip_to_slot_or_store_or_drop(new /obj/item/material/twohanded/ravenor/axe/saintie/adamantine, slot_belt)
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/head/helmet/pilgrimhelm/hevhelm/feudal, slot_head)
	return

/datum/job/submap/colonistpathfinder
	spawn_chance = 50
	title = "Pathfinder"
	supervisors = "the colony"
	info = "The first settlers came to the fringe of the Ghoul Stars generations ago. Few here can still read the books they left behind. Passing ships sometimes stop to trade."
	total_positions = 1
	outfit_type = /singleton/hierarchy/outfit/job/colonist
	attribute_points = 20
	combat_points = 16
	skill_points = 16
	min_skill = list(
		SKILL_VIGOR = SKILL_EXPERIENCED,
		SKILL_DEXTERITY = SKILL_EXPERIENCED,
		SKILL_GUNS = SKILL_EXPERIENCED,
		SKILL_BOTANY = SKILL_TRAINED,
		SKILL_MEDICAL = SKILL_TRAINED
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

/datum/job/submap/colonistpathfinder/equip(mob/living/carbon/human/H)
	..()
	H.GrantTrait(/singleton/trait/general/fieldcraft, TRAIT_LEVEL_EXISTS, type)
	H.equip_to_slot_or_store_or_drop(new /obj/item/device/binoculars, slot_in_backpack)
	var/current_name = H.real_name
	var/current_title = trimtext(H.mind.role_alt_title)
	H.voice_in_head(pick(GLOB.lone_thoughts))
	H.fully_replace_character_name("[current_name]")
	if(current_title && (H.mind.role_alt_title in alt_titles))
		current_title = trimtext(H.mind.role_alt_title) // Use alt_title if selected
	else
		current_title = title // use default title
	to_chat(H,"<span class='danger'><b><font size=4>THE PATHFINDER</font></b></span>")
	to_chat(H, "<span class='notice'><b><font size=2>Your work takes you beyond the settlement to survey the ground and mark routes for the other colonists.</font></b></span>")
	H.equip_to_slot_or_store_or_drop(new /obj/item/material/twohanded/ravenor/knife/bowie, slot_in_backpack)
	if(prob(10))
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/head/helmet/pilgrimhelm/flak/ranger, slot_head)
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/under/rank/victorian, slot_w_uniform)
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/grim/scrapforged/ranger2/pathfinder, slot_wear_suit)
	else if(prob(10))
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/head/helmet/pilgrimhelm/flak/ranger/alt, slot_head)
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/under/rank/victorian/grey, slot_w_uniform)
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/grim/scrapforged/ranger3/pathfinder, slot_wear_suit)
	else
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/under/rank/victorian/redbl, slot_w_uniform)
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/head/helmet/pilgrimhelm/flak/metal, slot_head)
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/grim/scrapforged/duster/pathfinder, slot_wear_suit)
	return


/datum/job/submap/colony_chirurgeon
	field_id_type = /obj/item/card/id/visitor
	imperial_issue = TRUE
	title = "Colony Chirurgeon"
	supervisors = "the colony"
	info = "You tend to the sick and wounded of the settlement and perform surgery in the colony infirmary."
	total_positions = 1
	spawn_chance = 40
	outfit_type = /singleton/hierarchy/outfit/job/colonist/chirurgeon
	attribute_points = 20
	combat_points = 12
	skill_points = 16
	training_specialties = list(SKILL_ANATOMY)
	min_skill = list(
		SKILL_DEXTERITY = SKILL_EXPERIENCED,
		SKILL_WILLPOWER = SKILL_EXPERIENCED,
		SKILL_MEDICAL = SKILL_MASTER,
		SKILL_ANATOMY = SKILL_EXPERIENCED,
		SKILL_CHEMISTRY = SKILL_TRAINED,
		SKILL_BOTANY = SKILL_TRAINED
	)

/datum/job/submap/colony_chirurgeon/equip(mob/living/carbon/human/H)
	..()
	H.GrantTrait(/singleton/trait/general/triage, TRAIT_LEVEL_EXISTS, type)

/datum/job/submap/colony_artificer
	field_id_type = /obj/item/card/id/visitor
	imperial_issue = TRUE
	title = "Colony Artificer"
	supervisors = "the colony"
	info = "You keep the settlement's machinery in repair, from the air pumps to the ore processors."
	total_positions = 1
	spawn_chance = 40
	outfit_type = /singleton/hierarchy/outfit/job/colonist/artificer
	attribute_points = 20
	combat_points = 12
	skill_points = 16
	training_specialties = list(SKILL_ELECTRICAL, SKILL_CONSTRUCTION, SKILL_DEVICES)
	min_skill = list(
		SKILL_DEXTERITY = SKILL_EXPERIENCED,
		SKILL_WILLPOWER = SKILL_EXPERIENCED,
		SKILL_CONSTRUCTION = SKILL_MASTER,
		SKILL_ELECTRICAL = SKILL_EXPERIENCED,
		SKILL_ENGINES = SKILL_TRAINED,
		SKILL_DEVICES = SKILL_TRAINED
	)

/datum/job/submap/colonist
	replace_on_disconnect = TRUE
	title = "Landed Tribal"
	supervisors = "the colony"
	info = "The first settlers came to the fringe of the Ghoul Stars generations ago. Few here can still read the books they left behind. Passing ships sometimes stop to trade."
	total_positions = 2
	outfit_type = /singleton/hierarchy/outfit/job/colonist
	attribute_points = 20
	combat_points = 20
	skill_points = 28
	min_skill = list(
		SKILL_MEDICAL = SKILL_TRAINED,
		SKILL_COOKING = SKILL_TRAINED,
		SKILL_BOTANY = SKILL_EXPERIENCED,
		SKILL_CONSTRUCTION = SKILL_TRAINED,
		SKILL_VIGOR = SKILL_TRAINED,
		SKILL_COMBAT = SKILL_TRAINED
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

/datum/job/submap/colonist/equip(mob/living/carbon/human/H)
	..()
	H.GrantTrait(/singleton/trait/general/fieldcraft, TRAIT_LEVEL_EXISTS, type)
	H.GrantTrait(/singleton/trait/general/rationing, TRAIT_LEVEL_EXISTS, type)
	H.GrantTrait(/singleton/trait/general/pain_tolerance, TRAIT_LEVEL_MINOR, type)
	var/current_name = H.real_name
	var/current_title = trimtext(H.mind.role_alt_title)
	H.voice_in_head(pick(GLOB.lone_thoughts))
	H.fully_replace_character_name("[current_name]")
	if(current_title && (H.mind.role_alt_title in alt_titles))
		current_title = trimtext(H.mind.role_alt_title) // Use alt_title if selected
	else
		current_title = title // use default title
	to_chat(H,"<span class='danger'><b><font size=4>THE TRIBAL</font></b></span>")
	to_chat(H, "<span class='notice'><b><font size=2>Your people have made a home here on the edge of the Ghoul Stars. You know where to find food and good ground for shelter. It may be years before another supply ship calls here.</font></b></span>")
	H.equip_to_slot_or_store_or_drop(new /obj/item/material/twohanded/ravenor/knife/glaive, slot_belt)
	H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/under/abaya, slot_w_uniform)
	if(prob(40))
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/head/helmet/pilgrimhelm/reconhood, slot_head)
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/grim/tribal, slot_wear_suit)
		H.equip_to_slot_or_store_or_drop(new /obj/item/material/twohanded/ravenor/axe/spear/adamantine, slot_belt)
	else
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/head/helmet/pilgrimhelm/hevhelm/bone, slot_head)
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/grim/tribal/plate, slot_wear_suit)
		if(prob(30))
			H.equip_to_slot_or_store_or_drop(new /obj/item/material/twohanded/ravenor/axe/saintie/adamantine, slot_belt)
		else
			H.equip_to_slot_or_store_or_drop(new /obj/item/material/twohanded/ravenor/sword/chopper/heavy/adamantine, slot_belt)
	return
/*
		else if(current_title == "Miner")
			to_chat(H,"<span class='danger'><b><font size=4>THE MINER</font></b></span>")
			to_chat(H, "<span class='notice'><b><font size=2>As a Miner in the Ghoul Stars, you’re among the first to dig into hostile ground, pulling out the resources to keep the settlement going. It’s unforgiving work, where survival means knowing your tools and keeping your wits about you.</font></b></span>")
			H.equip_to_slot_or_store_or_drop(new /obj/item/material/twohanded/ravenor/knife, slot_in_backpack)
			H.ensure_job_species()
			H.species.brute_mod = 0.71
			H.species.weaken_mod = 0.73
			H.species.stun_mod = 0.73
			if(prob(50))
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/under/rank/victorian, slot_w_uniform)
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/feudal/holyplate, slot_wear_suit)
				H.equip_to_slot_or_store_or_drop(new /obj/item/pickaxe/hand/diamond, slot_l_hand)
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/head/helmet/pilgrimhelm/hevhelm/hero, slot_head)
			else if(prob(50))
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/under/rank/victorian/blred, slot_w_uniform)
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/feudal/holyplate/brigandine, slot_wear_suit)
				H.equip_to_slot_or_store_or_drop(new /obj/item/pickaxe/hand/diamond, slot_l_hand)
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/head/helmet/pilgrimhelm/hauberk, slot_head)
			else if(prob(50))
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/under/rank/victorian/grey, slot_w_uniform)
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/feudal/hauberkheavy, slot_wear_suit)
				H.equip_to_slot_or_store_or_drop(new /obj/item/pickaxe/hand/diamond, slot_l_hand)
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/head/helmet/pilgrimhelm/hevhelm, slot_head)
			else if(prob(50))
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/under/rank/victorian/black, slot_w_uniform)
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/feudal/breastplate, slot_wear_suit)
				H.equip_to_slot_or_store_or_drop(new /obj/item/pickaxe/hand/diamond, slot_l_hand)
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/head/helmet/pilgrimhelm/hevhelm/siege, slot_head)
			else
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/under/rank/victorian/redbl, slot_w_uniform)
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/feudal/cuirass, slot_wear_suit)
				H.equip_to_slot_or_store_or_drop(new /obj/item/pickaxe/hand/diamond, slot_l_hand)
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/head/helmet/pilgrimhelm/hevhelm/feudal, slot_head)
				H.equip_to_slot_or_store_or_drop(new /obj/item/book/manual/chef_recipes(get_turf(src)))
				*/

/singleton/hierarchy/outfit/job/colonist
	name = OUTFIT_JOB_NAME("Landed Tribal")
	flags = OUTFIT_FLAGS_JOB_DEFAULT & ~OUTFIT_HAS_BACKPACK
	id_types = null
	pda_type = null
	l_ear = /obj/item/device/radio/headset/map_preset/playablecolony
	uniform = null
	r_pocket = /obj/item/device/radio/map_preset/playablecolony
	l_pocket = /obj/item/device/flashlight/lantern
	shoes = /obj/item/clothing/shoes/jackboots/pilgrim_boots
	gloves = /obj/item/clothing/gloves/thick/leather
	belt = null
	back = /obj/item/storage/backpack/satchel/leather
	backpack_contents = list(/obj/item/device/flashlight/lantern = 1, /obj/item/pen/fancy/quill = 1, /obj/item/spacecash/bundle/c500 = 1)

/singleton/hierarchy/outfit/job/colonist/gang_boss
	name = OUTFIT_JOB_NAME("Gang Boss")
	uniform = /obj/item/clothing/under/rank/victorian
	belt = /obj/item/material/twohanded/ravenor/sword/chopper

/singleton/hierarchy/outfit/job/colonist/ganger
	name = OUTFIT_JOB_NAME("Colony Ganger")
	uniform = /obj/item/clothing/under/casual_pants/blackjeans
	gloves = /obj/item/clothing/gloves/guards
	belt = /obj/item/material/twohanded/ravenor/sword/chopper

/singleton/hierarchy/outfit/job/colonist/chirurgeon
	name = OUTFIT_JOB_NAME("Colony Chirurgeon")
	uniform = /obj/item/clothing/under/rank/victorian/grey
	suit = /obj/item/clothing/suit/apron
	gloves = /obj/item/clothing/gloves/latex
	belt = /obj/item/storage/belt/medical
	l_hand = /obj/item/storage/firstaid/regular
	r_hand = /obj/item/device/scanner/health

/singleton/hierarchy/outfit/job/colonist/artificer
	name = OUTFIT_JOB_NAME("Colony Artificer")
	uniform = /obj/item/clothing/under/rank/victorian/black
	suit = /obj/item/clothing/suit/apron/overalls
	belt = /obj/item/storage/belt/utility/full

// Areas //
/area/map_template/colony
	name = "\improper Colony Hallways"
	icon_state = "halls"
	icon = 'maps/random_ruins/exoplanet_ruins/playablecolony/colony.dmi'
	area_flags = AREA_FLAG_RAD_SHIELDED | AREA_FLAG_ION_SHIELDED

/area/map_template/colony/engineering
	name = "\improper Colony Engineering"
	icon_state = "processing"

/area/map_template/colony/atmospherics
	name = "\improper Colony Atmospherics"
	icon_state = "shipping"

/area/map_template/colony/bathroom
	name = "\improper Colony Lavatory"
	icon_state = "shower"

/area/map_template/colony/commons
	name = "\improper Colony Common Area"
	icon_state = "A"

/area/map_template/colony/messhall
	name = "\improper Colony Mess Hall"
	icon_state = "B"

/area/map_template/colony/tcomms
	name = "\improper Colony Secure Storage"
	icon_state = "C"

/area/map_template/colony/jail
	name = "\improper Colony Jail"
	icon_state = "D"

/area/map_template/colony/armory
	name = "\improper Colony Armory"
	icon_state = "F"

/area/map_template/colony/hydroponics
	name = "\improper Colony Hydroponics Bay"
	icon_state = "X"

/area/map_template/colony/airlock
	name = "\improper Colony Primary External Airlock"
	icon_state = "airlock"

/area/map_template/colony/medbay
	name = "\improper Colony Hospital"
	icon_state = "D"

/area/map_template/colony/surgery
	name = "\improper Colony Operating Theatre"
	icon_state = "F"

/area/map_template/colony/mineralprocessing
	name = "\improper Colony Mining Bay"
	icon_state = "A"

/area/map_template/colony/command
	name = "\improper Colony Operations Center"
	icon_state = "B"

/area/map_template/colony/dorms
	name = "\improper Colony Dormitories"
	icon_state = "C"
