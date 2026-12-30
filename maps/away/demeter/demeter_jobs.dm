/obj/submap_landmark/spawnpoint/noble
	name = "Witch Hunter"

/obj/submap_landmark/spawnpoint/crewman
	name = "Crewman"

/obj/submap_landmark/spawnpoint/kasrkin
	name = "Kasrkin"

/obj/submap_landmark/spawnpoint/merchant
	name = "Merchant"

/obj/submap_landmark/spawnpoint/pdf
	name = "Demeter Deserter"

/obj/submap_landmark/spawnpoint/detective
	name = "Detective"
/*
else if(current_title == "Bounty Hunter")
			to_chat(H,"<span class='danger'><b><font size=4>THE BOUNTY HUNTER</font></b></span>")
			to_chat(H, "<span class='notice'><b><font size=2>As the Bounty Hunter, you are adrift after your last client met an untimely demise on the ship. With your skills underutilized, you now navigate the dangerous Ghoul Stars, seeking new contracts and opportunities to reclaim your place in the hunt.</font></b></span>")
			H.ensure_job_species()
			H.species.brute_mod = 0.7
			H.species.weaken_mod = 0.71
			H.species.stun_mod = 0.71
			H.species.hunger_factor = DEFAULT_HUNGER_FACTOR * 0.75
			H.equip_to_slot_or_store_or_drop(new /obj/item/material/twohanded/ravenor/knife, slot_in_backpack)
			H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/grim/bountyhunter, slot_wear_suit)
			H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/head/helmet/pilgrimhelm/bountyhead, slot_head)
			H.replace_job_backpack(new /obj/item/storage/backpack/satchel/leather)
			H.equip_to_slot_or_store_or_drop(new /obj/item/storage/briefcase/crimekit, slot_r_hand)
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
			*/

/datum/job/submap/kasrkin
	spawn_origin = "Cadia"
	spawn_chance = 50
	imperial_issue = TRUE
	field_id_type = /obj/item/card/id/demeter
	title = "Kasrkin"
	info = "The Demeter is adrift in the Ghoul Stars. The captain is missing and too few hands remain to stand a full watch."
	outfit_type = /singleton/hierarchy/outfit/job/survivor/kasrkin/demeter
	total_positions = 1
	skill_points = 2
	min_skill = list(
		SKILL_STRENGTH = SKILL_EXPERIENCED,
		SKILL_EVA = SKILL_TRAINED,
		SKILL_WILLPOWER = SKILL_EXPERIENCED,
		SKILL_COMBAT = SKILL_MASTER,
		SKILL_GUNS = SKILL_MASTER,
		SKILL_VIGOR = SKILL_MASTER,
	)

	max_skill = list(	SKILL_PILOT = SKILL_MASTER,
						SKILL_COMBAT = SKILL_PRIMARIS,
						SKILL_GUNS = SKILL_PRIMARIS,
						SKILL_VIGOR = SKILL_DEMIGOD)

/datum/job/submap/kasrkin/equip(mob/living/carbon/human/H)
	..()
	H.GrantTrait(/singleton/trait/general/steady, TRAIT_LEVEL_MAJOR, type)
	H.GrantTrait(/singleton/trait/general/pain_tolerance, TRAIT_LEVEL_MODERATE, type)
	H.GrantTrait(/singleton/trait/general/fieldcraft, TRAIT_LEVEL_EXISTS, type)
	H.GrantTrait(/singleton/trait/general/shock_trooper, TRAIT_LEVEL_EXISTS, type)
	var/current_name = H.real_name
	var/current_title = trimtext(H.mind.role_alt_title)
	H.voice_in_head(pick(GLOB.lone_thoughts))
	if(current_title && (H.mind.role_alt_title in alt_titles))
		current_title = trimtext(H.mind.role_alt_title) // Use alt_title if selected
	else
		current_title = title // use default title
	to_chat(H,"<span class='danger'><b><font size=4>THE KASRKIN</font></b></span>")
	to_chat(H, "<span class='notice'><b><font size=2>You served in the Kasrkin, Cadia's elite storm troops. With the Demeter adrift and her captain missing, it might be worth finding out who else aboard has ever stood a sentry's watch.</font></b></span>")
	H.fully_replace_character_name("Lieutenant [current_name]")
	H.GrantTrait(/singleton/trait/general/toughness, TRAIT_LEVEL_MINOR, type)
	H.GrantTrait(/singleton/trait/general/fast, TRAIT_LEVEL_MAJOR, type)
	return

/datum/job/submap/pdf
	field_id_type = /obj/item/card/id/demeter
	title = "Demeter Deserter"
	supervisors = "yourself"
	info = "The Demeter is adrift in the Ghoul Stars. The captain is missing and too few hands remain to stand a full watch."
	total_positions = 1
	outfit_type = /singleton/hierarchy/outfit/job/demeter_deserter
	skill_points = 4
	min_skill = list(
		SKILL_STRENGTH = SKILL_EXPERIENCED,
		SKILL_VIGOR = SKILL_EXPERIENCED,
		SKILL_GUNS = SKILL_EXPERIENCED,
		SKILL_COMBAT = SKILL_EXPERIENCED,
		SKILL_WILLPOWER = SKILL_TRAINED
	)

	max_skill = list(	SKILL_CONSTRUCTION = SKILL_MASTER,
						SKILL_COMBAT = SKILL_LEGEND,
						SKILL_GUNS = SKILL_LEGEND,
						SKILL_VIGOR = SKILL_DEMIGOD)

/datum/job/submap/pdf/equip(mob/living/carbon/human/H)
	..()
	H.voice_in_head(pick(GLOB.lone_thoughts))
	to_chat(H,"<span class='danger'><b><font size=4>THE DESERTER</font></b></span>")
	to_chat(H, SPAN_NOTICE("You deserted the Planetary Defence Force. There are few enough hands left aboard the Demeter that someone may yet ask who taught you your drill."))
	issue_pdf_kit(H)

/datum/job/submap/proc/roll_pdf_kit()
	if(prob(10))
		return "Rifleman"
	if(prob(25))
		return "Medic"
	if(prob(15))
		return "Heavy"
	return "Captain"

/datum/job/submap/proc/issue_pdf_kit(mob/living/carbon/human/H, kit = roll_pdf_kit(), detpack_roll = rand(1, 100))
	H.GrantTrait(/singleton/trait/general/pain_tolerance, TRAIT_LEVEL_MINOR, type)
	H.GrantTrait(/singleton/trait/general/steady, kit == "Heavy" ? TRAIT_LEVEL_MODERATE : TRAIT_LEVEL_MINOR, type)
	if(kit == "Rifleman" || kit == "Heavy")
		H.GrantTrait(/singleton/trait/general/toughness, TRAIT_LEVEL_MINOR, type)
		if(detpack_roll <= 50)
			H.equip_to_slot_or_store_or_drop(new /obj/item/grenade/frag/high_yield/krak/detpack, slot_in_backpack)

	if(!issue_away_contraband(H, 10) && prob(30))
		H.equip_to_slot_or_store_or_drop(new /obj/item/device/radio_jammer, slot_in_backpack)

	var/list/training
	if(kit == "Rifleman")
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/head/helmet/flak/conscript/pdf, slot_head)
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/grim/cadian/conscript/pdf, slot_wear_suit)
		H.equip_to_slot_or_store_or_drop(new /obj/item/gun/energy/lasgun/kantrael, slot_belt)
	else if(kit == "Medic")
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/head/helmet/flak/conscript/pdf/medic, slot_head)
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/grim/cadian/conscript/medic, slot_wear_suit)
		H.equip_to_slot_or_store_or_drop(new /obj/item/gun/projectile/automatic/assault_rifle, slot_r_hand)
		H.equip_to_slot_or_store_or_drop(new /obj/item/storage/firstaid/adv, slot_in_backpack)
		training = list(SKILL_MEDICAL = SKILL_EXPERIENCED, SKILL_ANATOMY = SKILL_TRAINED, SKILL_CHEMISTRY = SKILL_BASIC)
	else if(kit == "Heavy")
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/head/helmet/flak/conscript/pdf/heavy, slot_head)
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/grim/cadian/conscript/heavy, slot_wear_suit)
		H.equip_to_slot_or_store_or_drop(new /obj/item/gun/projectile/automatic/autogun/stubber, slot_r_hand)
	else if(kit == "Captain")
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/head/helmet/flak/conscript/pdf/capt, slot_head)
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/grim/cadian/conscript/captain, slot_wear_suit)
		H.equip_to_slot_or_store_or_drop(new /obj/item/gun/energy/lasgun/laspistol/hellpistol, slot_belt)
		H.equip_to_slot_or_store_or_drop(new /obj/item/gun/energy/lasgun/laspistol/lucius, slot_in_backpack)
		H.equip_to_slot_or_store_or_drop(new /obj/item/cell/device/high/laspack, slot_in_backpack)
		training = list(SKILL_WILLPOWER = SKILL_EXPERIENCED, SKILL_BUREAUCRACY = SKILL_TRAINED, SKILL_PILOT = SKILL_TRAINED)

	// The spawn picker takes its starting ranks after equip().
	if(training && H.skillset.skills_transferable)
		for(var/skill in training)
			H.skillset.skill_list[skill] = max(H.skillset.skill_list[skill] || H.skillset.default_value, training[skill])
		H.skillset.on_levels_change()

/datum/job/submap/merchant
	field_id_type = /obj/item/card/id/demeter
	title = "Merchant" // The only semi-free roles left to assign to Demeter is Witch Hunter and Deserter. Also something else somewhere maybe?
	total_positions = 1
	outfit_type = /singleton/hierarchy/outfit/job/demeter/crew
	supervisors = "yourself"
	info = "The Demeter is adrift in the Ghoul Stars. The captain is missing and too few hands remain to stand a full watch."
	skill_points = 7
	min_skill = list(
		SKILL_FINANCE = SKILL_MASTER,
		SKILL_BUREAUCRACY = SKILL_EXPERIENCED,
		SKILL_COMPUTER = SKILL_TRAINED,
		SKILL_PILOT = SKILL_TRAINED
	)

	max_skill = list(	SKILL_CONSTRUCTION = SKILL_MASTER,
						SKILL_DEVICES = SKILL_MASTER,
						SKILL_COMPUTER = SKILL_MASTER,
						SKILL_ELECTRICAL = SKILL_MASTER,
						SKILL_ENGINES = SKILL_MASTER,
						SKILL_ATMOS = SKILL_MASTER,
						SKILL_PILOT = SKILL_MASTER,
						SKILL_COMBAT = SKILL_MASTER,
						SKILL_GUNS = SKILL_MASTER,
						SKILL_VIGOR = SKILL_DEMIGOD)

/datum/job/submap/merchant/equip(mob/living/carbon/human/H)
	..()
	var/current_name = H.real_name
	var/current_title = trimtext(H.mind.role_alt_title)
	H.voice_in_head(pick(GLOB.lone_thoughts))
	H.fully_replace_character_name("[current_name]")
	if(current_title && (H.mind.role_alt_title in alt_titles))
		current_title = trimtext(H.mind.role_alt_title) // Use alt_title if selected
	else
		current_title = title // use default title
	to_chat(H,"<span class='danger'><b><font size=4>THE MERCHANT</font></b></span>")
	to_chat(H, "<span class='notice'><b><font size=2>You paid for passage on the Demeter to trade in the Ghoul Stars. With the ship adrift, the first customer you're likely to see is the captain of the first ship to come alongside.</font></b></span>")
	H.equip_to_slot_or_store_or_drop(new /obj/item/material/twohanded/ravenor/knife, slot_in_backpack)
	H.replace_job_backpack(new /obj/item/storage/backpack/satchel/warfare/heavy)
	H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/grim/pilgrim/merchant, slot_wear_suit)
	H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/head/bowlerhat/razor, slot_head)
	H.equip_to_slot_or_store_or_drop(new /obj/item/storage/backpack/satchel/contraband/clerical, slot_in_backpack)
	H.equip_to_slot_or_store_or_drop(new /obj/item/storage/secure/briefcase/money, slot_r_hand)
	H.equip_to_slot_or_store_or_drop(new /obj/item/gun/projectile/shotgun/cane, slot_l_hand)
	if(prob(50))
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/under/rank/victorian/black, slot_w_uniform)
		H.equip_to_slot_or_store_or_drop(new /obj/item/storage/box/contraband/cigarette, slot_in_backpack)
	else
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/under/rank/victorian/black, slot_w_uniform)
		H.equip_to_slot_or_store_or_drop(new /obj/item/storage/box/contraband/imp_explosive, slot_in_backpack)
		H.equip_to_slot_or_store_or_drop(new /obj/item/book/manual/chef_recipes(get_turf(src)))
	return

/datum/job/submap/noble
	spawn_chance = 60
	imperial_issue = TRUE
	field_id_type = /obj/item/card/id/demeter
	title = "Witch Hunter" // The only semi-free roles left to assign to Demeter is Witch Hunter and Deserter. Also something else somewhere maybe?
	total_positions = 1
	outfit_type = /singleton/hierarchy/outfit/job/demeter/crew/witch_hunter
	supervisors = "yourself"
	info = "The Demeter is adrift in the Ghoul Stars. The captain is missing and too few hands remain to stand a full watch."
	skill_points = 3
	min_skill = list(
		SKILL_STRENGTH = SKILL_EXPERIENCED,
		SKILL_WILLPOWER = SKILL_MASTER,
		SKILL_FORENSICS = SKILL_MASTER,
		SKILL_GUNS = SKILL_EXPERIENCED,
		SKILL_VIGOR = SKILL_EXPERIENCED,
		SKILL_COMBAT = SKILL_MASTER,
	)

	max_skill = list(	SKILL_CONSTRUCTION = SKILL_MASTER,
						SKILL_COMBAT = SKILL_LEGEND,
						SKILL_GUNS = SKILL_LEGEND,
						SKILL_VIGOR = SKILL_DEMIGOD)

/datum/job/submap/noble/equip(mob/living/carbon/human/H)
	..()
	H.GrantTrait(/singleton/trait/general/steady, TRAIT_LEVEL_MODERATE, type)
	H.GrantTrait(/singleton/trait/general/pain_tolerance, TRAIT_LEVEL_MODERATE, type)
	H.voice_in_head(pick(GLOB.lone_thoughts))
	to_chat(H,"<span class='danger'><b><font size=4>THE WITCH HUNTER</font></b></span>")
	to_chat(H, "<span class='notice'><b><font size=2>You hunted witches for the Ecclesiarchy once. These days you name your own fee. You still bear the marks of your last encounter with the powers of the Warp.</font></b></span>")

/singleton/hierarchy/outfit/job/demeter/crew/witch_hunter
	name = OUTFIT_JOB_NAME("Demeter Witch Hunter")
	flags = OUTFIT_USES_ACCOUNT | OUTFIT_USES_EMAIL
	uniform = /obj/item/clothing/under/rank/victorian
	suit = /obj/item/clothing/suit/inspector
	head = /obj/item/clothing/head/inspector
	gloves = /obj/item/clothing/gloves/inspector
	shoes = /obj/item/clothing/shoes/inspector
	r_pocket = null
	backpack_contents = list(
		/obj/item/device/radio/map_preset/demeter = 1,
		/obj/item/pen/fancy/quill = 1,
		/obj/item/spacecash/bundle/c500 = 1,
		/obj/item/handcuffs = 1,
		/obj/item/evidencebag = 2
	)

/datum/mind
	var/weakref/witch_hunter_muster
	var/witch_hunter_weapon

/datum/job/submap/noble/post_equip_rank(mob/living/carbon/human/H, alt_title)
	..()
	if(!istype(H) || !H.mind || H.mind.witch_hunter_weapon || H.mind.witch_hunter_muster)
		return
	H.mind.witch_hunter_muster = weakref(H)
	H.verbs |= /mob/living/carbon/human/proc/choose_witch_hunter_weapons
	addtimer(new Callback(H, TYPE_PROC_REF(/mob/living/carbon/human, choose_witch_hunter_weapons)), 1 SECOND)

/datum/job/submap/noble/proc/can_issue_hunter_kit(mob/living/carbon/human/H)
	if(QDELETED(H) || H.mind?.current != H || H.mind.assigned_job != src || H.mind.witch_hunter_muster?.resolve() != H)
		return FALSE
	return !H.mind.witch_hunter_weapon && H.mind.assigned_role == title && !H.incapacitated()

/mob/living/carbon/human/proc/choose_witch_hunter_weapons()
	set name = "Choose Witch Hunter Weapons"
	set category = "Character"
	set waitfor = FALSE
	var/datum/job/submap/noble/job = mind?.assigned_job
	if(!client || !istype(job) || !job.can_issue_hunter_kit(src))
		return
	var/choice = alert(src, "Sword or shotgun?", "Witch Hunter", "Sword", "Shotgun")
	if(client && !QDELETED(job))
		job.issue_hunter_kit(src, choice)

/datum/job/submap/noble/proc/issue_hunter_kit(mob/living/carbon/human/H, choice)
	if(!can_issue_hunter_kit(H) || (choice != "Sword" && choice != "Shotgun"))
		return FALSE
	H.mind.witch_hunter_weapon = choice
	H.mind.witch_hunter_muster = null
	H.verbs -= /mob/living/carbon/human/proc/choose_witch_hunter_weapons

	var/obj/item/gun/projectile/gun
	var/obj/item/ammo_magazine/spare
	var/obj/item/blade
	if(choice == "Sword")
		blade = new /obj/item/material/twohanded/ravenor/sword/broadsword
		gun = new /obj/item/gun/projectile/pistol/slug/old(null, TRUE)
		var/obj/item/ammo_magazine/magazine = gun.ammo_magazine
		for(var/i = 1 to magazine.max_ammo)
			magazine.stored_ammo += new /obj/item/ammo_casing/magnum/ms(magazine)
		magazine.update_icon()
		spare = new /obj/item/ammo_magazine/magnum/ms
	else
		blade = new /obj/item/material/twohanded/ravenor/knife/bowie
		gun = new /obj/item/gun/projectile/shotgun/pump/combat(null, TRUE)
		for(var/i = 1 to gun.max_shells)
			gun.loaded += new /obj/item/ammo_casing/shotgun/ms(gun)
		spare = new /obj/item/ammo_magazine/shotholder/ms

	// Detachable magazines feed from the end. The pump feeds from the front.
	var/list/rounds = gun.ammo_magazine ? gun.ammo_magazine.stored_ammo : gun.loaded
	for(var/i = 1 to 3)
		var/obj/item/ammo_casing/round = rounds[gun.ammo_magazine ? length(rounds) - i + 1 : i]
		round.BB.engraved_rune = /singleton/trait/general/pentagrammatic_knowledge
	gun.update_icon()
	H.equip_to_slot_or_store_or_drop(blade, slot_belt)
	H.equip_to_slot_or_store_or_drop(gun, slot_r_hand)
	H.equip_to_slot_or_store_or_drop(spare, slot_in_backpack)
	to_chat(H, SPAN_NOTICE("The first three manstoppers in your [gun.name] bear pentagrammatic wards. The rest are unmarked."))
	return TRUE

/datum/job/submap/demeter_crew
	field_id_type = /obj/item/card/id/demeter
	title = "Crewman"
	supervisors = "yourself"
	total_positions = 1
	outfit_type = /singleton/hierarchy/outfit/job/demeter/bondsman
	info = "The Demeter is adrift in the Ghoul Stars. The captain is missing and too few hands remain to stand a full watch."
	skill_points = 9
	min_skill = list(
		SKILL_STRENGTH = SKILL_TRAINED,
		SKILL_EVA = SKILL_EXPERIENCED,
		SKILL_PILOT = SKILL_EXPERIENCED,
		SKILL_CONSTRUCTION = SKILL_TRAINED,
		SKILL_ELECTRICAL = SKILL_TRAINED,
		SKILL_ATMOS = SKILL_TRAINED
	)

	max_skill = list(	SKILL_CONSTRUCTION = SKILL_MASTER,
						SKILL_DEVICES = SKILL_MASTER,
						SKILL_COMPUTER = SKILL_MASTER,
						SKILL_ELECTRICAL = SKILL_MASTER,
						SKILL_ENGINES = SKILL_MASTER,
						SKILL_ATMOS = SKILL_MASTER,
						SKILL_PILOT = SKILL_MASTER,
						SKILL_COMBAT = SKILL_MASTER,
						SKILL_GUNS = SKILL_MASTER,
						SKILL_VIGOR = SKILL_DEMIGOD)

/datum/job/submap/demeter_crew/equip(mob/living/carbon/human/H)
	..()
	H.GrantTrait(/singleton/trait/general/pain_tolerance, TRAIT_LEVEL_MINOR, type)
	var/current_name = H.real_name
	var/current_title = trimtext(H.mind.role_alt_title)
	H.voice_in_head(pick(GLOB.lone_thoughts))
	H.fully_replace_character_name("[current_name]")
	if(current_title && (H.mind.role_alt_title in alt_titles))
		current_title = trimtext(H.mind.role_alt_title) // Use alt_title if selected
	else
		current_title = title // use default title
	if(prob(70))
		to_chat(H,"<span class='danger'><b><font size=4>THE CREWMAN</font></b></span>")
		to_chat(H, "<span class='notice'><b><font size=2>You knew the Demeter under her missing captain. You could find your way from the bridge to the engine room in the dark. Few of the hands left aboard can say as much.</font></b></span>")
		H.ensure_job_species()
		H.species.species_flags |= SPECIES_FLAG_LOW_GRAV_ADAPTED
		H.GrantTrait(/singleton/trait/general/void_hardened, TRAIT_LEVEL_EXISTS, type)
		H.GrantTrait(/singleton/trait/general/rationing, TRAIT_LEVEL_EXISTS, type)
		H.equip_to_slot_or_store_or_drop(new /obj/item/material/twohanded/ravenor/knife, slot_in_backpack)
		H.equip_to_slot_or_store_or_drop(new /obj/item/reagent_containers/hypospray/autoinjector/combatpain, slot_in_backpack)
		H.equip_to_slot_or_store_or_drop(new /obj/item/reagent_containers/hypospray/autoinjector/antirad, slot_in_backpack)
		H.replace_job_backpack(new /obj/item/storage/backpack/satchel/explorer)
		if(prob(50))
			H.equip_to_slot_or_store_or_drop(new /obj/item/gun/energy/lasgun/laspistol/militarum, slot_r_hand)
		else
			H.equip_to_slot_or_store_or_drop(new /obj/item/gun/projectile/pistol/slug, slot_r_hand)
	else
		to_chat(H,"<span class='danger'><b><font size=4>THE THIEF</font></b></span>")
		to_chat(H, "<span class='notice'><b><font size=2>Your patron paid your passage on the Demeter and offered good money for a thief willing to go as far as the Ghoul Stars. Getting there has proved rather more difficult than you were led to believe.</font></b></span>")
		H.ensure_job_species()
		H.species.species_flags |= SPECIES_FLAG_LOW_GRAV_ADAPTED
		H.GrantTrait(/singleton/trait/general/fast, TRAIT_LEVEL_MODERATE, type)
		H.equip_to_slot_or_store_or_drop(new /obj/item/material/twohanded/ravenor/knife, slot_in_backpack)
		H.replace_job_backpack(new /obj/item/storage/backpack/satchel/warfare/heavy)
		issue_away_contraband(H)
		if(prob(10))
			H.equip_to_slot_or_store_or_drop(new /obj/item/storage/backpack/satchel/thief1, slot_r_hand)
		else if(prob(20))
			H.equip_to_slot_or_store_or_drop(new /obj/item/storage/backpack/satchel/thief2, slot_r_hand)
		else
			H.equip_to_slot_or_store_or_drop(new /obj/item/storage/backpack/satchel/thief3, slot_r_hand)
	return

/datum/job/submap/demeter_detective
	title = "Detective"
	supervisors = "yourself"
	total_positions = 0
	outfit_type = /singleton/hierarchy/outfit/job/demeter/crew
	info = "The Demeter is adrift in the Ghoul Stars. The captain is missing and too few hands remain to stand a full watch."
	skill_points = 7
	min_skill = list(
		SKILL_GUNS = SKILL_EXPERIENCED,
		SKILL_MEDICAL = SKILL_EXPERIENCED,
		SKILL_FORENSICS = SKILL_MASTER,
	)

	max_skill = list(	SKILL_CONSTRUCTION = SKILL_MASTER,
						SKILL_DEVICES = SKILL_MASTER,
						SKILL_COMPUTER = SKILL_MASTER,
						SKILL_ELECTRICAL = SKILL_MASTER,
						SKILL_ENGINES = SKILL_MASTER,
						SKILL_ATMOS = SKILL_MASTER,
						SKILL_PILOT = SKILL_MASTER,
						SKILL_COMBAT = SKILL_MASTER,
						SKILL_GUNS = SKILL_MASTER,
						SKILL_VIGOR = SKILL_DEMIGOD)

/datum/job/submap/demeter_detective/equip(mob/living/carbon/human/H)
	..()
	var/current_name = H.real_name
	var/current_title = trimtext(H.mind.role_alt_title)
	H.voice_in_head(pick(GLOB.lone_thoughts))
	H.fully_replace_character_name("[current_name]")
	if(current_title && (H.mind.role_alt_title in alt_titles))
		current_title = trimtext(H.mind.role_alt_title) // Use alt_title if selected
	else
		current_title = title // use default title
	to_chat(H,"<span class='danger'><b><font size=4>THE DETECTIVE</font></b></span>")
	to_chat(H, "<span class='notice'><b><font size=2>Your patron paid for passage on the Demeter. The case concerns a disaster on an old hive world in the Ghoul Stars.</font></b></span>")
	H.equip_to_slot_or_store_or_drop(new /obj/item/material/twohanded/ravenor/knife, slot_in_backpack)
	H.equip_to_slot_or_store_or_drop(new /obj/item/storage/briefcase/crimekit, slot_l_hand)
	H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/grim/hiver/carapace, slot_wear_suit)
	H.replace_job_backpack(new /obj/item/storage/backpack/satchel/warfare/heavy)
	H.equip_to_slot_or_store_or_drop(new /obj/item/storage/box/contraband/spy, slot_in_backpack) // Kind of like a shittier Thief class but more respectable and with a big revolver.
	if(prob(50))
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/under/rank/victorian/black, slot_w_uniform)
		H.equip_to_slot_or_store_or_drop(new /obj/item/gun/projectile/revolver/imperial/heavy/autogun, slot_r_hand)
		H.equip_to_slot_or_store_or_drop(new /obj/item/ammo_magazine/speedloader/militarum/ap, slot_in_backpack)
		H.equip_to_slot_or_store_or_drop(new /obj/item/ammo_magazine/speedloader/militarum/ms, slot_in_backpack)
	else
		H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/under/rank/victorian/black, slot_w_uniform)
		H.equip_to_slot_or_store_or_drop(new /obj/item/gun/projectile/revolver/imperial/heavy/bounty, slot_r_hand)
		H.equip_to_slot_or_store_or_drop(new /obj/item/ammo_magazine/speedloader/revolver/kp, slot_in_backpack)
		H.equip_to_slot_or_store_or_drop(new /obj/item/device/multitool/hacktool, slot_in_backpack)
	return

/*
			to_chat(H,"<span class='danger'><b><font size=4>THE DETECTIVE</font></b></span>")
			to_chat(H, "<span class='notice'><b><font size=2>Your patron paid for passage on the Demeter. The case concerns a disaster on an old hive world in the Ghoul Stars.</font></b></span>")
			H.equip_to_slot_or_store_or_drop(new /obj/item/material/twohanded/ravenor/knife, slot_in_backpack)
			H.equip_to_slot_or_store_or_drop(new /obj/item/storage/briefcase/crimekit, slot_l_hand)
			H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/grim/hiver/carapace, slot_wear_suit)
			H.replace_job_backpack(new /obj/item/storage/backpack/satchel/warfare/heavy)
			H.equip_to_slot_or_store_or_drop(new /obj/item/storage/box/contraband/spy, slot_in_backpack) // Kind of like a shittier Thief class but more respectable and with a big revolver.
			if(prob(50))
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/under/rank/victorian/black, slot_w_uniform)
				H.equip_to_slot_or_store_or_drop(new /obj/item/gun/projectile/revolver/imperial/heavy/autogun, slot_r_hand)
				H.equip_to_slot_or_store_or_drop(new /obj/item/ammo_magazine/speedloader/militarum/ap, slot_in_backpack)
				H.equip_to_slot_or_store_or_drop(new /obj/item/ammo_magazine/speedloader/militarum/ms, slot_in_backpack)
			else
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/under/rank/victorian/black, slot_w_uniform)
				H.equip_to_slot_or_store_or_drop(new /obj/item/gun/projectile/revolver/imperial/heavy/bounty, slot_r_hand)
				H.equip_to_slot_or_store_or_drop(new /obj/item/ammo_magazine/speedloader/revolver/kp, slot_in_backpack)
				H.equip_to_slot_or_store_or_drop(new /obj/item/device/multitool/hacktool, slot_in_backpack)
		else if(current_title == "Merchant")
			to_chat(H,"<span class='danger'><b><font size=4>THE MERCHANT</font></b></span>")
			to_chat(H, "<span class='notice'><b><font size=2>As the Merchant aboard the Demeter, you are a passenger seeking new opportunities in the Ghoul Stars. With your keen eye for profit and trade, you aim to expand your business, hoping to capitalize on the chaos and scarcity of resources in this grim sector.</font></b></span>")
			H.equip_to_slot_or_store_or_drop(new /obj/item/material/twohanded/ravenor/knife, slot_in_backpack)
			H.replace_job_backpack(new /obj/item/storage/backpack/satchel/warfare/heavy)
			H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/grim/pilgrim/merchant, slot_wear_suit)
			H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/head/bowlerhat/razor, slot_head)
			H.equip_to_slot_or_store_or_drop(new /obj/item/storage/backpack/satchel/contraband/clerical, slot_in_backpack)
			H.equip_to_slot_or_store_or_drop(new /obj/item/storage/secure/briefcase/money, slot_r_hand)
			H.equip_to_slot_or_store_or_drop(new /obj/item/gun/projectile/shotgun/cane, slot_l_hand)
			if(prob(50))
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/under/rank/victorian/black, slot_w_uniform)
				H.equip_to_slot_or_store_or_drop(new /obj/item/storage/box/contraband/cigarette, slot_in_backpack)
			else
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/under/rank/victorian/black, slot_w_uniform)
				H.equip_to_slot_or_store_or_drop(new /obj/item/storage/box/contraband/imp_explosive, slot_in_backpack)
				H.equip_to_slot_or_store_or_drop(new /obj/item/book/manual/chef_recipes(get_turf(src)))
		else if(current_title == "Bard")
			to_chat(H,"<span class='danger'><b><font size=4>THE BARD</font></b></span>")
			to_chat(H, "<span class='notice'><b><font size=2>As the Bard aboard the Demeter, you're a passenger peddling your talents in song and charm. Using your wit and cunning, you spin tales to manipulate and con, seeking to charm your way into opportunities and gain favors from the crew.</font></b></span>")
			H.ensure_job_species()
			H.species.silent_steps = TRUE
			H.equip_to_slot_or_store_or_drop(new /obj/item/material/twohanded/ravenor/knife, slot_in_backpack)
			H.replace_job_backpack(new /obj/item/storage/backpack/satchel/warfare/heavy)
			H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/suit/armor/grim/pilgrim/musician, slot_wear_suit)
			H.equip_to_slot_or_store_or_drop(new /obj/item/storage/backpack/satchel/thief3, slot_r_hand)
			H.equip_to_slot_or_store_or_drop(new /obj/item/storage/secure/briefcase/money2, slot_r_hand)
			if(prob(50))
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/under/rank/victorian/black, slot_w_uniform)
				H.equip_to_slot_or_store_or_drop(new /obj/item/device/synthesized_instrument/violin, slot_wear_suit)
			else
				H.equip_to_slot_or_store_or_drop(new /obj/item/clothing/under/rank/victorian/black, slot_w_uniform)
				H.equip_to_slot_or_store_or_drop(new /obj/item/device/synthesized_instrument/guitar, slot_wear_suit)
	return ..()
*/

#define DEMETER_OUTFIT_JOB_NAME(job_name) ("The Demeter" + job_name)

/singleton/hierarchy/outfit/job/survivor/kasrkin/demeter
	l_ear = /obj/item/device/radio/headset/map_preset/demeter/militarum
	r_pocket = /obj/item/device/radio/map_preset/demeter

/singleton/hierarchy/outfit/job/demeter_deserter
	name = OUTFIT_JOB_NAME("PDF Deserter")
	flags = OUTFIT_USES_ACCOUNT | OUTFIT_USES_EMAIL
	uniform = /obj/item/clothing/under/guard/uniform
	back = /obj/item/storage/backpack/satchel/warfare/heavy
	l_hand = /obj/item/storage/backpack/satchel/deserter
	l_pocket = /obj/item/device/flashlight/lantern
	shoes = /obj/item/clothing/shoes/jackboots/pilgrim_boots
	gloves = /obj/item/clothing/gloves/thick/leather
	id_types = null
	pda_type = /obj/item/modular_computer/pda
	backpack_contents = list(
		/obj/item/material/twohanded/ravenor/knife = 1,
		/obj/item/pen/fancy/quill = 1,
		/obj/item/spacecash/bundle/c500 = 1
	)
	l_ear = /obj/item/device/radio/headset/map_preset/demeter
	r_pocket = /obj/item/device/radio/map_preset/demeter

/singleton/hierarchy/outfit/job/demeter
	hierarchy_type = /singleton/hierarchy/outfit/job/demeter
	pda_type = /obj/item/modular_computer/pda
	pda_slot = slot_l_store
	r_pocket = /obj/item/device/radio/map_preset/demeter
	l_ear = /obj/item/device/radio/headset/map_preset/demeter
	r_ear = null
	l_pocket = /obj/item/device/flashlight/lantern
	backpack_contents = list(/obj/item/spacecash/bundle/c1000 = 1, /obj/item/device/flashlight/lantern = 1)

/singleton/hierarchy/outfit/job/demeter/bondsman
	name = ("Demeter Bondsman")
	head = null
	mask = /obj/item/clothing/mask/gas/explorer
	glasses = /obj/item/clothing/glasses/night
	belt = /obj/item/storage/belt/utility/full
	suit = /obj/item/clothing/suit/armor/grim/storage/hooded/mechanicus/bondsman
	shoes = /obj/item/clothing/shoes/jackboots/pilgrim_boots
	uniform = /obj/item/clothing/under/rank/victorian/black
	r_pocket = null
	l_ear = /obj/item/device/radio/headset/map_preset/demeter
	l_hand = null
	gloves = /obj/item/clothing/gloves/thick/duty
	id_types = list(/obj/item/card/id/demeter)
	pda_type = /obj/item/modular_computer/pda
	pda_slot = slot_l_store
	l_pocket = /obj/item/device/flashlight/lantern
	back = /obj/item/storage/backpack/satchel/warfare/heavy
	backpack_contents = list(/obj/item/device/flashlight/lantern = 1, /obj/item/pen/fancy/quill = 1, /obj/item/material/twohanded/ravenor/knife/trench = 1)

/singleton/hierarchy/outfit/job/demeter/crew
	name = ("Demeter Crew")
	id_types = list(/obj/item/card/id/demeter)
	l_ear = /obj/item/device/radio/headset/map_preset/demeter
	shoes = /obj/item/clothing/shoes/jackboots/pilgrim_boots
	pda_type = /obj/item/modular_computer/pda
	back = /obj/item/storage/backpack/satchel/leather
	l_pocket = /obj/item/device/flashlight/lantern
	backpack_contents = list(/obj/item/device/flashlight/lantern = 1, /obj/item/pen/fancy/quill = 1, /obj/item/device/radio/map_preset/demeter = 1, /obj/item/spacecash/bundle/c500 = 1)

/singleton/hierarchy/outfit/job/demeter/captain
	name = ("Demeter Captain")
	uniform = /obj/item/clothing/under/casual_pants/classicjeans
	shoes = /obj/item/clothing/shoes/black
	pda_type = /obj/item/modular_computer/pda/captain
	id_types = list(/obj/item/card/id/demeter_captain)

/singleton/hierarchy/outfit/job/demeter/captain/post_equip(mob/living/carbon/human/H)
	..()
	var/obj/item/clothing/uniform = H.w_uniform
	if(uniform)
		var/obj/item/clothing/accessory/toggleable/hawaii/random/eyegore = new()
		if(uniform.can_attach_accessory(eyegore))
			uniform.attach_accessory(null, eyegore)
		else
			qdel(eyegore)

#undef DEMETER_OUTFIT_JOB_NAME
