/obj/submap_landmark/spawnpoint/scavver_crew
	name = "Scavver"

/obj/submap_landmark/spawnpoint/scavver_noble
	name = "Bounty Hunter"

/obj/submap_landmark/spawnpoint/scavver_merc
	name = "Mercenary"

/obj/submap_landmark/spawnpoint/scavver_priest
	name = "Scavver Heretek"

/obj/submap_landmark/spawnpoint/scavver_bard
	name = "Scavver Bard"

/obj/submap_landmark/spawnpoint/scavver_engineer
	name = "Salvage Engineer"

/datum/job/submap/scavver_merc
	field_id_type = /obj/item/card/id/visitor
	title = "Mercenary"
	total_positions = 1
	outfit_type = /singleton/hierarchy/outfit/job/scavver
	supervisors = "yourself"
	info = "The Scavv Gantry is a salvage vessel operating beyond the regular trade routes. Her captain is dead and the surviving hands have yet to name a successor."
	attribute_points = 24
	combat_points = 20
	skill_points = 20
	min_skill = list(
		SKILL_DEXTERITY = SKILL_EXPERIENCED,
		SKILL_STRENGTH = SKILL_EXPERIENCED,
		SKILL_VIGOR = SKILL_TRAINED + 0.5,
		SKILL_GUNS = SKILL_EXPERIENCED + 0.5,
		SKILL_COMBAT = SKILL_EXPERIENCED,
		SKILL_WILLPOWER = SKILL_TRAINED
	)

	max_skill = list(	SKILL_CONSTRUCTION = SKILL_MASTER,
						SKILL_COMBAT = SKILL_LEGEND,
						SKILL_GUNS = SKILL_LEGEND,
						SKILL_VIGOR = SKILL_DEMIGOD)

/datum/job/submap/scavver_merc/equip(mob/living/carbon/human/H)
	..()
	H.GrantTrait(/singleton/trait/general/steady, TRAIT_LEVEL_MODERATE, type)
	H.GrantTrait(/singleton/trait/general/pain_tolerance, TRAIT_LEVEL_MODERATE, type)
	var/current_name = H.real_name
	var/current_title = trimtext(H.mind.role_alt_title)
	H.voice_in_head(pick(GLOB.lone_thoughts))
	H.fully_replace_character_name("[current_name]")
	if(current_title && (H.mind.role_alt_title in alt_titles))
		current_title = trimtext(H.mind.role_alt_title) // Use alt_title if selected
	else
		current_title = title // use default title
	to_chat(H,"<span class='danger'><b><font size=4>THE MERCENARY</font></b></span>")
	to_chat(H, "<span class='notice'><b><font size=2>You left military service to guard a salvage crew. Your contract bears the signature of the Gantry's late captain.</font></b></span>")
	H.equip_to_slot_or_store_or_drop(new /obj/item/material/twohanded/ravenor/knife/bowie, slot_in_backpack)
	H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/under/tactical, slot_w_uniform)
	H.equip_to_slot_or_store_or_drop(new /obj/item/storage/backpack/satchel/leather, slot_back)
	H.equip_to_slot_or_store_or_drop(new /obj/item/storage/box/survival, slot_in_backpack)
	if(prob(20))
		if(prob(50))
			H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/grim/scrapforged/flakcuirass, slot_wear_suit)
		else
			H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/grim/scrapforged/heavyflak, slot_wear_suit)
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/head/helmet/pilgrimhelm/flak/ranger, slot_head)
		H.equip_to_slot_or_store_or_drop(new /obj/item/gun/projectile/automatic/autogun/krieg, slot_belt)
		H.equip_to_slot_or_store_or_drop(new /obj/item/ammo_magazine/autogun/ap, slot_in_backpack)
	else if(prob(25))
		if(prob(50))
			H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/grim/scrapforged/carapacecuirass, slot_wear_suit)
		else
			H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/grim/scrapforged/carapace, slot_wear_suit)
		H.equip_to_slot_or_store_or_drop(new /obj/item/gun/projectile/automatic/autogun/stubber, slot_belt)
		H.equip_to_slot_or_store_or_drop(new /obj/item/ammo_magazine/autogunheavy, slot_in_backpack)
	else if(prob(20))
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/head/helmet/pilgrimhelm/flak/ranger/alt, slot_head)
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/grim/scrapforged/carapace3, slot_wear_suit)
		H.equip_to_slot_or_store_or_drop(new /obj/item/gun/projectile/automatic/slugrifle, slot_s_store)
		H.equip_to_slot_or_store_or_drop(new /obj/item/ammo_magazine/heavy/ap, slot_in_backpack)
	else
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/grim/scrapforged/carapace2, slot_wear_suit)
		H.equip_to_slot_or_store_or_drop(new /obj/item/gun/projectile/heavysniper/boltaction/imperial/crucible, slot_s_store)
		H.equip_to_slot_or_store_or_drop(new /obj/item/ammo_magazine/speedloader/clip/stub/ap, slot_in_backpack)
		H.equip_to_slot_or_store_or_drop(new /obj/item/ammo_magazine/speedloader/clip/stub/ms, slot_in_backpack)
	return


/datum/job/submap/scavver_noble
	spawn_chance = 60
	field_id_type = /obj/item/card/id/visitor
	title = "Bounty Hunter"
	total_positions = 1
	outfit_type = /singleton/hierarchy/outfit/job/scavver
	supervisors = "yourself"
	info = "The Scavv Gantry is a salvage vessel operating beyond the regular trade routes. Her captain is dead and the surviving hands have yet to name a successor."
	attribute_points = 20
	combat_points = 26
	skill_points = 16
	min_skill = list(
		SKILL_DEXTERITY = SKILL_EXPERIENCED,
		SKILL_STRENGTH = SKILL_EXPERIENCED,
		SKILL_FORENSICS = SKILL_MASTER,
		SKILL_VIGOR = SKILL_EXPERIENCED,
		SKILL_GUNS = SKILL_EXPERIENCED,
		SKILL_COMBAT = SKILL_EXPERIENCED,
	)

	max_skill = list(	SKILL_CONSTRUCTION = SKILL_MASTER,
						SKILL_STRENGTH = SKILL_LEGEND,
						SKILL_COMBAT = SKILL_MASTER,
						SKILL_GUNS = SKILL_LEGEND,
						SKILL_VIGOR = SKILL_DEMIGOD)

/datum/job/submap/scavver_noble/equip(mob/living/carbon/human/H)
	..()
	H.GrantTrait(/singleton/trait/general/fieldcraft, TRAIT_LEVEL_EXISTS, type)
	H.GrantTrait(/singleton/trait/general/restraint_training, TRAIT_LEVEL_EXISTS, type)
	H.GrantTrait(/singleton/trait/general/steady, TRAIT_LEVEL_MINOR, type)
	H.GrantTrait(/singleton/trait/general/pain_tolerance, TRAIT_LEVEL_MODERATE, type)
	var/current_name = H.real_name
	var/current_title = trimtext(H.mind.role_alt_title)
	H.voice_in_head(pick(GLOB.lone_thoughts))
	H.fully_replace_character_name("[current_name]")
	if(current_title && (H.mind.role_alt_title in alt_titles))
		current_title = trimtext(H.mind.role_alt_title) // Use alt_title if selected
	else
		current_title = title // use default title
	to_chat(H,"<span class='danger'><b><font size=4>THE BOUNTY HUNTER</font></b></span>")
	to_chat(H, "<span class='notice'><b><font size=2>Your last client died aboard the Gantry owing you money.</font></b></span>")
	H.equip_to_slot_or_store_or_drop(new /obj/item/material/twohanded/ravenor/knife, slot_in_backpack)
	H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/grim/bountyhunter, slot_wear_suit)
	H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/head/helmet/pilgrimhelm/bountyhead, slot_head)
	H.equip_to_slot_or_store_or_drop(new /obj/item/storage/backpack/satchel/leather, slot_back)
	H.equip_to_slot_or_store_or_drop(new /obj/item/storage/briefcase/crimekit, slot_r_hand)
	H.equip_to_slot_or_store_or_drop(new /obj/item/storage/box/survival, slot_in_backpack)
	if(prob(50))
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/under/rank/victorian, slot_w_uniform)
		H.equip_to_slot_or_store_or_drop(new /obj/item/gun/projectile/revolver/imperial, slot_belt)
		H.equip_to_slot_or_store_or_drop(new /obj/item/gun/projectile/revolver/imperial/heavy, slot_belt)
		H.equip_to_slot_or_store_or_drop(new /obj/item/ammo_magazine/speedloader/revolver, slot_in_backpack)
		H.equip_to_slot_or_store_or_drop(new /obj/item/ammo_magazine/speedloader, slot_in_backpack)
	else
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/under/rank/victorian/redbl, slot_w_uniform)
		H.equip_to_slot_or_store_or_drop(new /obj/item/gun/projectile/revolver/imperial/heavy/mateba, slot_belt)
		H.equip_to_slot_or_store_or_drop(new /obj/item/ammo_magazine/speedloader/revolver/ms, slot_in_backpack)
		H.equip_to_slot_or_store_or_drop(new /obj/item/ammo_magazine/speedloader/revolver/ms, slot_in_backpack)
	return

/datum/job/submap/scavver_crew
	field_id_type = /obj/item/card/id/visitor
	title = "Scavver"
	supervisors = "yourself"
	total_positions = 1
	outfit_type = /singleton/hierarchy/outfit/scavver/bondsman
	info = "The Scavv Gantry is a salvage vessel operating beyond the regular trade routes. Her captain is dead and the surviving hands have yet to name a successor."
	attribute_points = 20
	combat_points = 16
	skill_points = 20
	min_skill = list(
		SKILL_STRENGTH = SKILL_TRAINED,
		SKILL_DEVICES = SKILL_TRAINED,
		SKILL_EVA = SKILL_EXPERIENCED,
		SKILL_PILOT = SKILL_EXPERIENCED,
		SKILL_GUNS = SKILL_TRAINED,
		SKILL_CONSTRUCTION = SKILL_TRAINED,
		SKILL_ELECTRICAL = SKILL_TRAINED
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

/datum/job/submap/scavver_crew/equip(mob/living/carbon/human/H)
	..()
	H.GrantTrait(/singleton/trait/general/pain_tolerance, TRAIT_LEVEL_MINOR, type)
	H.GrantTrait(/singleton/trait/general/hard_labour, TRAIT_LEVEL_EXISTS, type)
	var/current_name = H.real_name
	var/current_title = trimtext(H.mind.role_alt_title)
	H.voice_in_head(pick(GLOB.lone_thoughts))
	H.fully_replace_character_name("[current_name]")
	if(current_title && (H.mind.role_alt_title in alt_titles))
		current_title = trimtext(H.mind.role_alt_title) // Use alt_title if selected
	else
		current_title = title // use default title
	if(prob(60))
		to_chat(H,"<span class='danger'><b><font size=4>THE SCAVVER</font></b></span>")
		H.ensure_job_species()
		H.species.species_flags |= SPECIES_FLAG_LOW_GRAV_ADAPTED
		H.GrantTrait(/singleton/trait/general/void_hardened, TRAIT_LEVEL_EXISTS, type)
		H.GrantTrait(/singleton/trait/general/rationing, TRAIT_LEVEL_EXISTS, type)
		H.equip_to_slot_or_store_or_drop(new /obj/item/material/twohanded/ravenor/knife, slot_in_backpack)
		H.equip_to_slot_or_store_or_drop(new /obj/item/reagent_containers/hypospray/autoinjector/combatpain, slot_in_backpack)
		H.equip_to_slot_or_store_or_drop(new /obj/item/reagent_containers/hypospray/autoinjector/antirad, slot_in_backpack)
		H.equip_to_slot_or_store_or_drop(new /obj/item/storage/backpack/satchel/explorer, slot_back)
		H.equip_to_slot_or_store_or_drop(new /obj/item/storage/box/survival, slot_in_backpack)
		if(prob(50))
			H.equip_to_slot_or_store_or_drop(new /obj/item/gun/energy/plasma/pistol, slot_r_hand)
		else
			H.equip_to_slot_or_store_or_drop(new /obj/item/gun/projectile/revolver/imperial/heavy/autogun, slot_r_hand)
			H.equip_to_slot_or_store_or_drop(new /obj/item/ammo_magazine/speedloader/militarum/ms, slot_in_backpack)
			H.equip_to_slot_or_store_or_drop(new /obj/item/ammo_magazine/speedloader/militarum/ap, slot_in_backpack)
	else
		to_chat(H,"<span class='danger'><b><font size=4>THE THIEF</font></b></span>")
		H.ensure_job_species()
		H.species.species_flags |= SPECIES_FLAG_LOW_GRAV_ADAPTED
		H.GrantTrait(/singleton/trait/general/fast, TRAIT_LEVEL_MODERATE, type)
		H.equip_to_slot_or_store_or_drop(new /obj/item/material/twohanded/ravenor/knife, slot_in_backpack)
		H.equip_to_slot_or_store_or_drop(new /obj/item/storage/backpack/satchel/warfare/heavy, slot_back)
		issue_away_contraband(H)
		if(prob(10))
			H.equip_to_slot_or_store_or_drop(new /obj/item/storage/backpack/satchel/thief1, slot_r_hand)
		if(prob(20))
			H.equip_to_slot_or_store_or_drop(new /obj/item/storage/backpack/satchel/thief2, slot_r_hand)
		else
			H.equip_to_slot_or_store_or_drop(new /obj/item/storage/backpack/satchel/thief3, slot_r_hand)
		if(prob(50))
			H.equip_to_slot_or_store_or_drop(new /obj/item/gun/energy/lasgun/laspistol/militarum, slot_r_hand)
		else
			H.equip_to_slot_or_store_or_drop(new /obj/item/gun/projectile/pistol/slug, slot_r_hand)
	return


/datum/job/submap/scavver_priest
	field_id_type = /obj/item/card/id/visitor
	intercepts_ship_data = TRUE
	title = "Scavver Heretek"
	bonus_languages = list(LANGUAGE_MECHANICUS)
	supervisors = "yourself"
	total_positions = 1
	outfit_type = /singleton/hierarchy/outfit/job/scavver
	info = "The Scavv Gantry is a salvage vessel operating beyond the regular trade routes. Her captain is dead and the surviving hands have yet to name a successor."
	attribute_points = 20
	combat_points = 8
	skill_points = 24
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

	max_skill = list(	SKILL_DEVICES = SKILL_MAX,
						SKILL_COMPUTER = SKILL_MAX,
						SKILL_ELECTRICAL = SKILL_MAX,
						SKILL_CONSTRUCTION = SKILL_MAX,
						SKILL_GUNS = SKILL_MASTER,
						SKILL_COMBAT = SKILL_MASTER,
						SKILL_ENGINES = SKILL_MAX,
						SKILL_PILOT = SKILL_MASTER)

/datum/job/submap/scavver_priest/equip(mob/living/carbon/human/H)
	..()
	var/current_name = H.real_name
	var/current_title = trimtext(H.mind.role_alt_title)
	H.voice_in_head(pick(GLOB.lone_thoughts))
	H.fully_replace_character_name("[current_name]")
	if(current_title && (H.mind.role_alt_title in alt_titles))
		current_title = trimtext(H.mind.role_alt_title) // Use alt_title if selected
	else
		current_title = title // use default title
	to_chat(H,"<span class='danger'><b><font size=4>THE HERETEK</font></b></span>")
	to_chat(H, "<span class='notice'><b><font size=2>The Mechanicus cast you out for the theories you put before your fellow Magi. The physicians give you a few months to live.</font></b></span>")
	H.install_priest_augments(/obj/item/organ/internal/augment/armor/skin/heretek, /obj/item/organ/internal/augment/spine/heretek)
	H.equip_to_slot_or_store_or_drop(new /obj/item/material/twohanded/ravenor/knife, slot_in_backpack)
	H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/mask/gas/techpriest, slot_wear_mask)
	H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/shoes/techpriest, slot_shoes)
	H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/under/rank/engineer, slot_w_uniform)
	H.fit_mechanicus_extremities()
	H.equip_to_slot_or_store_or_drop(new /obj/item/storage/backpack/satchel/warfare/techpriest, slot_back)
	H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/grim/storage/hooded/techpriest/stygies, slot_wear_suit)
	H.equip_to_slot_or_store_or_drop(new /obj/item/storage/box/survival, slot_in_backpack)
	if(prob(50))
		H.equip_to_slot_or_store_or_drop(new /obj/item/device/augment_implanter/wrist_blade, slot_in_backpack)
		H.equip_to_slot_or_store_or_drop(new /obj/item/organ/internal/augment/active/iatric_monitor, slot_in_backpack)
		H.equip_to_slot_or_store_or_drop(new /obj/item/organ/internal/augment/active/internal_air_system, slot_in_backpack)
	else
		H.equip_to_slot_or_store_or_drop(new /obj/item/device/augment_implanter/popout_shotgun, slot_in_backpack)
		H.equip_to_slot_or_store_or_drop(new /obj/item/organ/internal/augment/active/polytool/engineer, slot_in_backpack)
		H.equip_to_slot_or_store_or_drop(new /obj/item/implant/translator, slot_in_backpack)
	return

/datum/job/submap/scavver_bard
	field_id_type = /obj/item/card/id/visitor
	title = "Scavver Bard"
	supervisors = "yourself"
	total_positions = 1
	outfit_type = /singleton/hierarchy/outfit/job/scavver
	info = "The Scavv Gantry is a salvage vessel operating beyond the regular trade routes. Her captain is dead and the surviving hands have yet to name a successor."
	attribute_points = 20
	combat_points = 12
	skill_points = 18
	min_skill = list(
		SKILL_STRENGTH = SKILL_TRAINED,
		SKILL_COOKING = SKILL_TRAINED,
		SKILL_FINANCE = SKILL_TRAINED,
		SKILL_COMBAT = SKILL_EXPERIENCED,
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

/datum/job/submap/scavver_bard/equip(mob/living/carbon/human/H)
	..()
	var/current_name = H.real_name
	var/current_title = trimtext(H.mind.role_alt_title)
	H.voice_in_head(pick(GLOB.lone_thoughts))
	H.fully_replace_character_name("[current_name]")
	if(current_title && (H.mind.role_alt_title in alt_titles))
		current_title = trimtext(H.mind.role_alt_title) // Use alt_title if selected
	else
		current_title = title // use default title
	to_chat(H,"<span class='danger'><b><font size=4>THE BARD</font></b></span>")
	to_chat(H, "<span class='notice'><b><font size=2>The hands aboard the Gantry know all the choruses to your songs. A few have heard about your time as a mercenary. Before that, you made a living as a swindler.</font></b></span>")
	H.equip_to_slot_or_store_or_drop(new /obj/item/material/twohanded/ravenor/knife, slot_in_backpack)
	H.equip_to_slot_or_store_or_drop(new /obj/item/storage/backpack/satchel/warfare/heavy, slot_back)
	H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/grim/pilgrim/musician, slot_wear_suit)
	H.equip_to_slot_or_store_or_drop(new /obj/item/storage/backpack/satchel/thief3, slot_r_hand)
	H.equip_to_slot_or_store_or_drop(new /obj/item/storage/secure/briefcase/money2, slot_r_hand)
	H.equip_to_slot_or_store_or_drop(new /obj/item/storage/box/survival, slot_in_backpack)
	if(prob(50))
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/under/rank/victorian/black, slot_w_uniform)
		H.equip_to_slot_or_store_or_drop(new /obj/item/device/synthesized_instrument/violin, slot_wear_suit)
	else
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/under/rank/victorian/black, slot_w_uniform)
		H.equip_to_slot_or_store_or_drop(new /obj/item/device/synthesized_instrument/guitar, slot_wear_suit)
	return

/datum/job/submap/scavver_engineer
	title = "Salvage Engineer"
	total_positions = 0
	outfit_type = /singleton/hierarchy/outfit/job/scavver/engineer
	supervisors = "The trust of your fellow crew."
	info = "You are an Engineer aboard your meagre Salvage team. Keep your rig in functional order, upgrade what systems you can, and don't space yourself. \
	Your weapons are limited; trade, salvage, but avoid conflict as a matter of course."
	min_skill = list( // 16 points
		SKILL_VIGOR = SKILL_BASIC, // 1 point
		SKILL_COMPUTER = SKILL_BASIC, // 1 point
		SKILL_EVA = SKILL_EXPERIENCED, // 4 points
		SKILL_CONSTRUCTION = SKILL_TRAINED, // 2 points
		SKILL_ELECTRICAL = SKILL_BASIC, // 2 points
		SKILL_ENGINES = SKILL_BASIC // 4 points
	)

	max_skill = list(
		SKILL_BUREAUCRACY = SKILL_MAX,
		SKILL_FINANCE = SKILL_MAX,
		SKILL_EVA = SKILL_MAX,
		SKILL_PILOT = SKILL_MAX,
		SKILL_VIGOR = SKILL_MAX,
		SKILL_COMPUTER = SKILL_MAX,
		SKILL_BOTANY = SKILL_MAX,
		SKILL_COOKING = SKILL_MAX,
		SKILL_COMBAT = SKILL_MAX,
		SKILL_GUNS = SKILL_MAX,
		SKILL_FORENSICS = SKILL_MAX,
		SKILL_CONSTRUCTION = SKILL_MAX,
		SKILL_ELECTRICAL = SKILL_MAX,
		SKILL_ENGINES = SKILL_MAX,
		SKILL_DEVICES = SKILL_MAX,
		SKILL_MEDICAL = SKILL_TRAINED,
		SKILL_ANATOMY = SKILL_TRAINED,
		SKILL_CHEMISTRY = SKILL_TRAINED
	)

/singleton/hierarchy/outfit/job/scavver
	name = ("Scavver")
	l_ear = /obj/item/device/radio/headset/map_preset/scavver
	r_ear = null
	uniform = null
	r_pocket = /obj/item/device/radio/map_preset/scavver
	l_pocket = /obj/item/device/flashlight/lantern
	shoes = /obj/item/clothing/shoes/workboots
	gloves = /obj/item/clothing/gloves/thick
	belt = null
	id_types = null
	back = /obj/item/storage/backpack/satchel/warfare
	pda_type = /obj/item/modular_computer/pda
	backpack_contents = list(/obj/item/device/flashlight/lantern = 1, /obj/item/pen/fancy/quill = 1, /obj/item/spacecash/bundle/c500 = 1)

/singleton/hierarchy/outfit/scavver/bondsman
	name = ("Scavver Bondsman")
	l_ear = /obj/item/device/radio/headset/map_preset/scavver
	head = null
	mask = /obj/item/clothing/mask/gas/explorer
	glasses = /obj/item/clothing/glasses/night
	belt = /obj/item/storage/belt/utility/full
	suit = /obj/item/clothing/suit/armor/grim/storage/hooded/mechanicus/bondsman
	shoes = /obj/item/clothing/shoes/jackboots/pilgrim_boots
	uniform = /obj/item/clothing/under/rank/victorian/black
	gloves = /obj/item/clothing/gloves/thick/duty
	back = /obj/item/storage/backpack/satchel/warfare/heavy
	backpack_contents = list(/obj/item/device/flashlight/lantern = 1, /obj/item/pen/fancy/quill = 1, /obj/item/material/twohanded/ravenor/knife/trench = 1)

/singleton/hierarchy/outfit/job/scavver/engineer
	name = "Salvage Engineer"
	uniform = /obj/item/clothing/under/hazard
	r_pocket = /obj/item/device/radio/map_preset/scavver
	l_pocket = /obj/item/crowbar/prybar
	shoes = /obj/item/clothing/shoes/workboots
	gloves = /obj/item/clothing/gloves/thick/duty
	glasses = /obj/item/clothing/glasses/meson
	belt = null

/singleton/hierarchy/outfit/job/scavver/pilot
	name = "Salvage Pilot"
	uniform = /obj/item/clothing/under/rank/dispatch
	suit = /obj/item/clothing/suit/armor/grim/light
	r_pocket = /obj/item/device/radio/map_preset/scavver
	l_pocket = /obj/item/crowbar/prybar
	shoes = /obj/item/clothing/shoes/jackboots
	belt = null

/singleton/hierarchy/outfit/job/scavver/doctor
	name = "Salvage Doctor"
	uniform = /obj/item/clothing/under/caretaker
	r_pocket = /obj/item/device/radio/map_preset/scavver
	l_pocket = /obj/item/crowbar/prybar
	suit = /obj/item/clothing/suit/armor/grim/toggle/labcoat
	shoes = /obj/item/clothing/shoes/white
	gloves = /obj/item/clothing/gloves/latex
	belt = null
