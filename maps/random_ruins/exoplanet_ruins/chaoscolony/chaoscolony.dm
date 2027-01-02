/datum/map_template/ruin/exoplanet/chaoscolony
	name = "chaos colony"
	id = "chaoscolony"
	playable_archetype = /singleton/submap_archetype/chaoscolony
	description = "a chaos penal world held by a savage warband in service to a powerful chaos magister"
	suffixes = list("chaoscolony/chaoscolony.dmm")
	spawn_cost = 4
	template_flags = TEMPLATE_FLAG_CLEAR_CONTENTS | TEMPLATE_FLAG_NO_RUINS | TEMPLATE_FLAG_NO_RADS | TEMPLATE_FLAG_RUIN_STARTS_DISALLOWED
	ruin_tags = RUIN_HUMAN|RUIN_HABITAT
	apc_test_exempt_areas = list(
		/area/map_template/chaoscolony/mineralprocessing = NO_SCRUBBER|NO_VENT
	)
	spawn_weight = 2

/singleton/submap_archetype/chaoscolony
	descriptor = "chaos colony"
	whitelisted_species = list(SPECIES_HUMAN, SPECIES_SPACER)
	blacklisted_species = list()
	crew_jobs = list(/datum/job/submap/bloodpactmagir, /datum/job/submap/bloodpactsoldier/commando, /datum/job/submap/bloodpactsoldier/heretek, /datum/job/submap/bloodpactsoldier)

/singleton/submap_archetype/chaoscolony/roster_cost(list/local_jobs)
	return min(5, ..())

/singleton/submap_archetype/chaoscolony/draft_crew(datum/submap/site, list/lobby)
	var/datum/job/submap/magir = site.jobs["Bloodpact Magir"]
	var/datum/job/submap/commando = site.jobs["Bloodpact Death Brigade Commando"]
	var/datum/job/submap/heretek = site.jobs["Bloodpact Heretek"]
	var/datum/job/submap/soldier = site.jobs["Bloodpact Soldier"]
	if(!length(magir?.spawnpoints) || !length(commando?.spawnpoints) || !length(heretek?.spawnpoints) || !soldier || length(soldier.spawnpoints) < soldier.total_positions)
		return FALSE

	var/list/leaders = list()
	var/list/veterans = list()
	var/list/commandos = list()
	var/list/hereteks = list()
	var/list/volunteers = list()
	for(var/mob/new_player/player in lobby)
		if(!player.ready || !player.client || !player.mind || player.mind.assigned_role || player.mind.special_role)
			continue
		if(!player.client.wishes_to_be_role(MODE_BLOODPACT) || jobban_isbanned(player, "Offstation Roles") || !GLOB.bloodpact.can_become_antag(player.mind, TRUE))
			continue
		var/datum/species/species = all_species[player.client.prefs.species]
		if(!species || !player.check_species_allowed(species, FALSE))
			continue
		if(magir.can_draft(player, species))
			leaders += player
			if(player.client.prefs.living_playtime >= 5 HOURS)
				veterans += player
		if(commando.can_draft(player, species))
			commandos += player
		if(heretek.can_draft(player, species))
			hereteks += player
		if(soldier.can_draft(player, species))
			volunteers += player

	if(!length(leaders))
		return FALSE
	var/mob/new_player/leader = pick(length(veterans) ? veterans : leaders)
	leader.mind.assigned_job = magir
	leader.mind.assigned_role = magir.title
	volunteers -= leader
	commandos -= leader
	hereteks -= leader
	if(length(commandos))
		var/mob/new_player/specialist = pick(commandos)
		specialist.mind.assigned_job = commando
		specialist.mind.assigned_role = commando.title
		volunteers -= specialist
		hereteks -= specialist
	if(length(hereteks))
		var/mob/new_player/priest = pick(hereteks)
		priest.mind.assigned_job = heretek
		priest.mind.assigned_role = heretek.title
		volunteers -= priest
	var/remaining = soldier.total_positions
	for(var/mob/new_player/player in shuffle(volunteers))
		player.mind.assigned_job = soldier
		player.mind.assigned_role = soldier.title
		remaining--
		if(!remaining)
			break
	return TRUE

/obj/submap_landmark/spawnpoint/chaos2_spawn
	name = "Bloodpact Magir"

/obj/submap_landmark/spawnpoint/chaos3_spawn
	name = "Bloodpact Soldier"

/obj/submap_landmark/spawnpoint/bloodpact_heretek
	name = "Bloodpact Heretek"

/obj/submap_landmark/spawnpoint/death_brigade
	name = "Bloodpact Death Brigade Commando"

/obj/submap_landmark/joinable_submap/ccolony
	name = "Chaos Colony"
	archetype = /singleton/submap_archetype/chaoscolony


/datum/job/submap/bloodpactmagir
	drafted_only = TRUE
	title = "Bloodpact Magir"
	supervisors = "the Magister and the Archon"
	info = "You command the Blood Pact garrison. You decide where the soldiers are posted and speak for the garrison in dealings with outsiders."
	total_positions = 1
	outfit_type = /singleton/hierarchy/outfit/job/ccolony/bloodpact/magir
	whitelisted_species = null
	blacklisted_species = null
	attribute_points = 24
	combat_points = 12
	skill_points = 16
	min_skill = list(
		SKILL_WILLPOWER = SKILL_MASTER,
		SKILL_STRENGTH = SKILL_EXPERIENCED,
		SKILL_VIGOR = SKILL_EXPERIENCED,
		SKILL_PILOT = SKILL_EXPERIENCED,
		SKILL_COMBAT = SKILL_MASTER,
		SKILL_GUNS = SKILL_EXPERIENCED,
		SKILL_DEXTERITY = SKILL_EXPERIENCED
	)

	max_skill = list(	SKILL_CONSTRUCTION = SKILL_MASTER,
						SKILL_COMBAT = SKILL_LEGEND,
						SKILL_GUNS = SKILL_LEGEND,
						SKILL_VIGOR = SKILL_DEMIGOD)

/datum/job/submap/bloodpactmagir/equip(mob/living/carbon/human/H)
	..()
	H.voice_in_head(pick(GLOB.lone_thoughts))
	H.fully_replace_character_name("Magir [H.real_name]")
	H.GrantTrait(/singleton/trait/bloodpact, TRAIT_LEVEL_MAJOR, "bloodpact job")
	return

/datum/job/submap/bloodpactmagir/post_equip_rank(mob/living/carbon/human/H, alt_title)
	..()
	GLOB.bloodpact.add_antagonist(H.mind, ignore_role = TRUE, do_not_equip = TRUE)
	H.show_role_intro("You are a Magir of the Blood Pact.<br><br>By the grace of the Blood God, this Imperial colony has fallen into your hands. You have been entrusted with command of its occupying forces.")

/datum/job/submap/bloodpactsoldier
	drafted_only = TRUE
	title = "Bloodpact Soldier"
	supervisors = "the Magir"
	info = "You are a soldier in the colony garrison. The Magir issues orders and directs operations."
	total_positions = 3
	var/pact_conditioning = TRAIT_LEVEL_MINOR
	var/pact_rank = "Trooper"
	outfit_type = /singleton/hierarchy/outfit/job/ccolony/bloodpact
	whitelisted_species = null
	blacklisted_species = null
	attribute_points = 24
	combat_points = 12
	skill_points = 16
	min_skill = list(
		SKILL_WILLPOWER = SKILL_TRAINED,
		SKILL_STRENGTH = SKILL_EXPERIENCED,
		SKILL_VIGOR = SKILL_EXPERIENCED,
		SKILL_DEXTERITY = SKILL_EXPERIENCED,
		SKILL_CONSTRUCTION = SKILL_TRAINED,
		SKILL_PILOT = SKILL_TRAINED,
		SKILL_COMBAT = SKILL_EXPERIENCED,
		SKILL_GUNS = SKILL_MASTER
	)

	max_skill = list(	SKILL_CONSTRUCTION = SKILL_MASTER,
						SKILL_COMBAT = SKILL_LEGEND,
						SKILL_GUNS = SKILL_LEGEND,
						SKILL_VIGOR = SKILL_DEMIGOD)

/datum/job/submap/bloodpactsoldier/equip(mob/living/carbon/human/H)
	..()
	H.voice_in_head(pick(GLOB.lone_thoughts))
	H.fully_replace_character_name("[pact_rank] [H.real_name]")
	H.GrantTrait(/singleton/trait/bloodpact, pact_conditioning, "bloodpact job")
	return

/datum/job/submap/bloodpactsoldier/post_equip_rank(mob/living/carbon/human/H, alt_title)
	..()
	GLOB.bloodpact.add_antagonist(H.mind, ignore_role = TRUE, do_not_equip = TRUE)

/datum/job/submap/bloodpactsoldier/heretek
	title = "Bloodpact Heretek"
	info = "You are the Heretek of the Blood Pact garrison. You answer to the Magir."
	total_positions = 1
	pact_rank = "Heretek"
	bonus_languages = list(LANGUAGE_MECHANICUS)
	outfit_type = /singleton/hierarchy/outfit/job/ccolony/bloodpact/heretek

/datum/job/submap/bloodpactsoldier/heretek/New(datum/submap/_owner, abstract_job = FALSE)
	..()
	var/datum/job/magos_explorator/profile = SSjobs.get_by_path(/datum/job/magos_explorator)
	if(!profile)
		profile = new
	attribute_points = profile.attribute_points
	combat_points = profile.combat_points
	skill_points = profile.skill_points
	training_specialties = profile.training_specialties?.Copy()
	var/list/minimums = profile.min_skill
	min_skill = minimums.Copy()
	var/list/maximums = profile.max_skill
	max_skill = maximums.Copy()

/datum/job/submap/bloodpactsoldier/heretek/equip(mob/living/carbon/human/H)
	..()
	var/datum/species/human/techpriest/senior/explorator/pattern = all_species[SPECIES_MAGOS_EXPLORATOR]
	var/list/implants = pattern.limb_augments.Copy()
	implants[BP_R_ARM] = /obj/item/organ/internal/augment/active/item/weapon/rotary
	pattern.handle_limbs_setup(H, implants)
	var/optics = pattern.has_organ[BP_EYES]
	var/obj/item/organ/internal/eyes/eyes = H.internal_organs_by_name[BP_EYES]
	if(ispath(optics, /obj/item/organ/internal/eyes/robot) && eyes && !istype(eyes, optics))
		qdel(eyes)
		H.internal_organs_by_name[BP_EYES] = new optics(H)
	H.install_priest_augments(/obj/item/organ/internal/augment/armor/skin/heretek, pattern.spine_type, pattern.has_mechadendrites)
	pattern.fit_las_emitter(H)

/datum/job/submap/bloodpactsoldier/commando
	title = "Bloodpact Death Brigade Commando"
	info = "You serve in the Death Brigade. When the Magir orders an assault, you go in first."
	total_positions = 1
	pact_conditioning = TRAIT_LEVEL_MODERATE
	pact_rank = "Commando"
	outfit_type = /singleton/hierarchy/outfit/job/ccolony/bloodpact/commando
	min_skill = list(
		SKILL_WILLPOWER = SKILL_EXPERIENCED,
		SKILL_STRENGTH = SKILL_MASTER,
		SKILL_VIGOR = SKILL_MASTER,
		SKILL_DEXTERITY = SKILL_EXPERIENCED,
		SKILL_CONSTRUCTION = SKILL_TRAINED,
		SKILL_PILOT = SKILL_TRAINED,
		SKILL_COMBAT = SKILL_MASTER,
		SKILL_GUNS = SKILL_LEGEND
	)

/obj/machinery/telecomms/hub/map_preset/chaoscolony
	preset_name = "Bloodpact Colony"

/obj/machinery/telecomms/receiver/map_preset/chaoscolony
	preset_name = "Bloodpact Colony"

/obj/machinery/telecomms/bus/map_preset/chaoscolony
	preset_name = "Bloodpact Colony"

/obj/machinery/telecomms/processor/map_preset/chaoscolony
	preset_name = "Bloodpact Colony"

/obj/machinery/telecomms/server/map_preset/chaoscolony
	preset_name = "Bloodpact Colony"
	preset_color = COMMS_COLOR_COLONY

/obj/machinery/telecomms/broadcaster/map_preset/chaoscolony
	preset_name = "Bloodpact Colony"

/obj/item/device/radio/map_preset/chaoscolony
	preset_name = "Bloodpact Colony"

/obj/item/device/radio/intercom/map_preset/chaoscolony
	preset_name = "Bloodpact Colony"

/obj/item/device/encryptionkey/map_preset/chaoscolony
	preset_name = "Bloodpact Colony"

/obj/item/device/radio/headset/map_preset/chaoscolony
	preset_name = "Bloodpact Colony"
	encryption_key = /obj/item/device/encryptionkey/map_preset/chaoscolony

/singleton/hierarchy/outfit/job/ccolony/bloodpact
	name = OUTFIT_JOB_NAME("Bloodpact")
	flags = OUTFIT_USES_ACCOUNT | OUTFIT_USES_EMAIL
	l_ear = /obj/item/device/radio/headset/map_preset/chaoscolony
	r_pocket = /obj/item/device/radio/map_preset/chaoscolony
	l_pocket = /obj/item/device/flashlight/lantern
	belt = /obj/item/storage/belt/holster/security
	uniform = /obj/item/clothing/under/tactical
	suit = /obj/item/clothing/suit/armor/grim/cult/bloodpact/masterwork
	mask = /obj/item/clothing/mask/gas/security/bloodpact
	head = /obj/item/clothing/head/helmet/flak/chaos/bloodpact/masterwork
	shoes = /obj/item/clothing/shoes/jackboots/bloodpact
	gloves = /obj/item/clothing/gloves/thick/swat/combat/bloodpact
	l_hand = /obj/item/gun/energy/lasgun/laspistol/militarum/bloodpact
	back = /obj/item/storage/backpack/satchel/warfare/heavy
	id_types = null
	pda_type = /obj/item/modular_computer/pda
	backpack_contents = list(/obj/item/reagent_containers/food/snacks/pluto = 1, /obj/item/pen/fancy/quill = 1)
	var/knife_type = /obj/item/material/twohanded/ravenor/knife/bowie
	var/cash_type = /obj/item/spacecash/bundle/c500
	var/gauze_lengths = 2
	var/list/field_supplies = list(/obj/item/grenade/frag = 1)

/singleton/hierarchy/outfit/job/ccolony/bloodpact/post_equip(mob/living/carbon/human/H, lasgun)
	..()
	if(knife_type)
		H.equip_to_slot_or_store_or_drop(new knife_type(H), slot_in_backpack)
	H.equip_to_slot_or_store_or_drop(new cash_type(H), slot_in_backpack)
	H.equip_to_slot_or_store_or_drop(new /obj/item/stack/medical/bruise_pack(H, gauze_lengths), slot_in_backpack)
	for(var/path in field_supplies)
		issue_supplies(H, path, field_supplies[path])
	if(!suit_store)
		issue_rifle(H, isnull(lasgun) ? prob(50) : lasgun)

/singleton/hierarchy/outfit/job/ccolony/bloodpact/proc/issue_rifle(mob/living/carbon/human/H, lasgun)
	if(lasgun)
		H.equip_to_slot_or_store_or_drop(new /obj/item/gun/energy/lasgun/kantrael/bloodpact(H), slot_s_store)
		issue_supplies(H, /obj/item/cell/device/high/laspack, 2)
	else
		H.equip_to_slot_or_store_or_drop(new /obj/item/gun/projectile/automatic/autogun/a80/bloodpact(H), slot_s_store)
		issue_supplies(H, /obj/item/ammo_magazine/autogun, rand(3, 4))

/singleton/hierarchy/outfit/job/ccolony/bloodpact/proc/issue_supplies(mob/living/carbon/human/H, path, count)
	var/obj/item/storage/belt/webbing = H.belt
	for(var/i in 1 to count)
		var/obj/item/I = new path(get_turf(H))
		if(istype(webbing) && webbing.can_be_inserted(I, H, TRUE) && webbing.handle_item_insertion(I, TRUE))
			continue
		H.equip_to_slot_or_store_or_drop(I, slot_in_backpack)

/singleton/hierarchy/outfit/job/ccolony/bloodpact/magir
	name = OUTFIT_JOB_NAME("Bloodpact Magir")
	suit = /obj/item/clothing/suit/armor/grim/cult/bloodpact/masterwork/magir
	head = /obj/item/clothing/head/helmet/flak/chaos/bloodpact/masterwork/magir
	gloves = /obj/item/clothing/gloves/thick/swat/combat/bloodpact/magir
	belt = /obj/item/storage/belt/holster/security/magir
	l_hand = /obj/item/gun/energy/lasgun/laspistol/hellpistol
	suit_store = /obj/item/material/twohanded/ravenor/chainsword/guard/bloodpact
	knife_type = null
	cash_type = /obj/item/spacecash/bundle/c1000
	field_supplies = list(
		/obj/item/cell/device/high/laspack/hotshot = 2,
		/obj/item/grenade/frag = 1,
		/obj/item/reagent_containers/pill/tramadol = 1,
		/obj/item/device/binoculars = 1
	)

/singleton/hierarchy/outfit/job/ccolony/bloodpact/magir/post_equip(mob/living/carbon/human/H)
	..()
	var/obj/item/clothing/suit/armor/grim/cult/bloodpact/vest = H.wear_suit
	if(istype(vest))
		var/obj/item/clothing/accessory/war_cloak/cloak = new(vest)
		if(vest.can_attach_accessory(cloak))
			vest.attach_accessory(null, cloak)
		else
			H.equip_to_slot_or_store_or_drop(cloak, slot_in_backpack)

/obj/item/clothing/suit/armor/grim/mechanicus/magos/bloodpact
	name = "Heretek robes"
	desc = "A dark red mantle over layers of heavy cloth."
	color = "#bc8171"

/obj/item/clothing/head/hardhat/techpriest/magos/bloodpact
	name = "Heretek cowl"
	color = "#c38b72"

/singleton/hierarchy/outfit/job/ccolony/bloodpact/heretek
	name = OUTFIT_JOB_NAME("Bloodpact Heretek")
	suit = /obj/item/clothing/suit/armor/grim/mechanicus/magos/bloodpact
	head = /obj/item/clothing/head/hardhat/techpriest/magos/bloodpact
	belt = /obj/item/storage/belt/utility/full
	back = /obj/item/storage/backpack/satchel/warfare/techpriest
	field_supplies = list(/obj/item/stack/cable_coil = 1)

/singleton/hierarchy/outfit/job/ccolony/bloodpact/heretek/issue_rifle(mob/living/carbon/human/H, lasgun)
	return

/singleton/hierarchy/outfit/job/ccolony/bloodpact/commando
	name = OUTFIT_JOB_NAME("Bloodpact Death Brigade Commando")
	head = /obj/item/clothing/head/helmet/flak/chaos/bloodpact/masterwork/commando
	suit = /obj/item/clothing/suit/armor/grim/cult/bloodpact/masterwork/commando
	mask = /obj/item/clothing/mask/gas/security/bloodpact/commando
	suit_store = /obj/item/gun/energy/lasgun/hotshot/bloodpact
	knife_type = /obj/item/material/knife/combat
	gauze_lengths = 3
	field_supplies = list(
		/obj/item/cell/device/high/laspack/hotshot = 2,
		/obj/item/grenade/frag = 2,
		/obj/item/grenade/flashbang/triplex = 1,
		/obj/item/reagent_containers/pill/tramadol = 1
	)

/obj/structure/closet/crate/warhammer/bloodpact
	name = "Blood Pact armoury crate"

/obj/structure/closet/crate/warhammer/bloodpact/WillContain()
	return list(
		/obj/item/gun/projectile/automatic/autogun/stubber = 1,
		/obj/item/gun/projectile/shotgun/pump/combat = 1,
		/obj/item/ammo_magazine/autogun = 6,
		/obj/item/ammo_magazine/autogun/ap = 2,
		/obj/item/cell/device/high/laspack = 2,
		/obj/item/cell/device/high/laspack/hotshot = 2,
		/obj/item/grenade/frag = 3,
		/obj/item/storage/firstaid/regular = 2
	)


// Areas //
/area/map_template/chaoscolony
	name = "\improper Colony Hallways"
	icon_state = "halls"
	icon = 'maps/random_ruins/exoplanet_ruins/playablecolony/colony.dmi'
	area_flags = AREA_FLAG_RAD_SHIELDED | AREA_FLAG_ION_SHIELDED

/area/map_template/chaoscolony/engineering
	name = "\improper Colony Engineering"
	icon_state = "processing"

/area/map_template/chaoscolony/atmospherics
	name = "\improper Colony Atmospherics"
	icon_state = "shipping"

/area/map_template/chaoscolony/bathroom
	name = "\improper Colony Lavatory"
	icon_state = "shower"

/area/map_template/chaoscolony/commons
	name = "\improper Colony Common Area"
	icon_state = "A"

/area/map_template/chaoscolony/messhall
	name = "\improper Colony Mess Hall"
	icon_state = "B"

/area/map_template/chaoscolony/tcomms
	name = "\improper Colony Secure Storage"
	icon_state = "C"

/area/map_template/chaoscolony/jail
	name = "\improper Colony Jail"
	icon_state = "D"

/area/map_template/chaoscolony/armory
	name = "\improper Colony Armory"
	icon_state = "F"

/area/map_template/chaoscolony/hydroponics
	name = "\improper Colony Hydroponics Bay"
	icon_state = "X"

/area/map_template/chaoscolony/airlock
	name = "\improper Colony Primary External Airlock"
	icon_state = "airlock"

/area/map_template/chaoscolony/medbay
	name = "\improper Colony Hospital"
	icon_state = "D"

/area/map_template/chaoscolony/surgery
	name = "\improper Colony Operating Theatre"
	icon_state = "F"

/area/map_template/chaoscolony/mineralprocessing
	name = "\improper Colony Mining Bay"
	icon_state = "A"

/area/map_template/chaoscolony/command
	name = "\improper Colony Operations Center"
	icon_state = "B"

/area/map_template/chaoscolony/dorms
	name = "\improper Colony Dormitories"
	icon_state = "C"
