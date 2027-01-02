/singleton/hierarchy/outfit/job/torch
	name = OUTFIT_JOB_NAME("Dauntless Outfit")
	hierarchy_type = /singleton/hierarchy/outfit/job/torch
	l_ear = /obj/item/device/radio/headset
	pda_type = /obj/item/modular_computer/pda
	pda_slot = slot_l_store

/singleton/hierarchy/outfit/job/torch/crew
	name = OUTFIT_JOB_NAME("Dauntless Crew Outfit")
	pda_slot = slot_r_store
	hierarchy_type = /singleton/hierarchy/outfit/job/torch/crew
	l_pocket = /obj/item/device/flashlight/lantern

/singleton/hierarchy/outfit/job/torch/crew/fleet
	name = OUTFIT_JOB_NAME("Dauntless Imperial Navy Outfit")
	hierarchy_type = /singleton/hierarchy/outfit/job/torch/crew/fleet
	uniform = /obj/item/clothing/under/solgov/utility/fleet
	shoes = /obj/item/clothing/shoes/dutyboots

/singleton/hierarchy/outfit/job/torch/passenger
	name = OUTFIT_JOB_NAME("Dauntless Passenger")
	hierarchy_type = /singleton/hierarchy/outfit/job/torch/passenger
	uniform = /obj/item/clothing/under/solgov/utility

/datum/map/torch/event_loadouts()
	var/list/options = list()
	for(var/path in list(/singleton/hierarchy/outfit/event/scion, /singleton/hierarchy/outfit/event/acolyte,
		/singleton/hierarchy/outfit/event/inquisitor, /singleton/hierarchy/outfit/event/inquisitor/lord))
		var/singleton/hierarchy/outfit/event/gear = GET_SINGLETON(path)
		var/datum/event_loadout/kit = new(gear)
		kit.grants_discernment = istype(gear, /singleton/hierarchy/outfit/event/inquisitor)
		options[gear.name] = kit
	var/singleton/hierarchy/outfit/event/marine = GET_SINGLETON(/singleton/hierarchy/outfit/event/ultramarine)
	options[marine.name] = new /datum/event_loadout/astartes(marine)

	var/datum/job/submap/adventurer_role/kasrkin/kasrkin = new(abstract_job = TRUE)
	options[kasrkin.title] = new /datum/event_loadout(kasrkin.get_outfit(), kasrkin)

	for(var/path in list(/datum/job/submap/captivecatachan, /datum/job/submap/noble,
		/datum/job/sister_hospitaller, /datum/job/chaplain_militant, /datum/job/tech_priest, /datum/job/medicae,
		/datum/job/enforcer_sergeant, /datum/job/enforcer, /datum/job/guard_captain, /datum/job/guardsman))
		var/datum/job/J = SSjobs.get_by_path(path)
		if(!J && path == /datum/job/submap/captivecatachan)
			J = new /datum/job/submap/captivecatachan(abstract_job = TRUE)
		if(!J || !initial(J.total_positions) || (!(path in allowed_jobs) && !istype(J, /datum/job/submap)))
			continue
		var/list/titles = list(J.title)
		for(var/alt in J.alt_titles)
			if(J.alt_titles[alt])
				titles += alt
		for(var/assignment in titles)
			var/singleton/hierarchy/outfit/gear = J.get_outfit(null, assignment)
			if(!gear)
				continue
			var/datum/job/guardsman/guard = J
			if(istype(guard))
				for(var/choice in guard.specialities(assignment))
					options["[assignment] - [choice]"] = new /datum/event_loadout/guard(gear, J, assignment, choice)
			else
				var/datum/event_loadout/kit = new(gear, J, assignment)
				kit.grants_discernment = istype(J, /datum/job/sister_hospitaller) || istype(J, /datum/job/chaplain_militant)
				options[assignment] = kit
	return options

/datum/event_loadout/guard
	var/speciality

/datum/event_loadout/guard/New(gear, source_job, title, choice)
	..(gear, source_job, title)
	speciality = choice

/datum/event_loadout/guard/equip(mob/living/carbon/human/H)
	if(!..())
		return FALSE
	var/datum/job/guardsman/guard = job
	return guard.equip_guard_kit(H, assignment, speciality, assignment == "Valhallan Guardsman" ? "Snow" : "Olive")

/datum/event_loadout/astartes/can_equip(mob/living/carbon/human/H)
	return istype(H.species, /datum/species/human/astartes)

// Keep event gear out of the general outfit and chameleon menus.
/singleton/hierarchy/outfit/event/is_hidden_category()
	return TRUE

/singleton/hierarchy/outfit/event
	flags = OUTFIT_NONE
	id_slot = slot_wear_id
	id_types = list(/obj/item/card/id/visitor)
	pda_slot = slot_r_store
	pda_type = /obj/item/modular_computer/pda
	l_ear = /obj/item/device/radio/headset
	l_pocket = /obj/item/device/flashlight/lantern
	back = /obj/item/storage/backpack/satchel/warfare
	gloves = /obj/item/clothing/gloves/thick/combat

/singleton/hierarchy/outfit/event/scion
	name = "Tempestus Scion"
	uniform = /obj/item/clothing/under/guard/uniform/scion
	suit = /obj/item/clothing/suit/armor/stormtrooper/scion
	head = /obj/item/clothing/head/helmet/flak/tempestus
	glasses = /obj/item/clothing/glasses/scion
	gloves = /obj/item/clothing/gloves/thick/swat/cadian/scion
	shoes = /obj/item/clothing/shoes/scion
	l_hand = /obj/item/gun/energy/lasgun/hotshot
	belt = /obj/item/gun/energy/lasgun/laspistol/hellpistol
	backpack_contents = list(/obj/item/cell/device/high/laspack/hotshot = 4, /obj/item/grenade/frag/high_yield/krak = 1)

/singleton/hierarchy/outfit/event/acolyte
	name = "Inquisitorial Acolyte"
	uniform = /obj/item/clothing/under/rank/victorian/black
	suit = /obj/item/clothing/suit/armor/grim/agent
	head = /obj/item/clothing/head/helmet/inquisition/acolyte
	shoes = /obj/item/clothing/shoes/jackboots/inquisitor/acolyte
	l_hand = /obj/item/gun/energy/lasgun/laspistol/militarum
	r_hand = /obj/item/material/twohanded/ravenor/knife
	backpack_contents = list(/obj/item/cell/device/high/laspack = 3, /obj/item/pen/fancy/quill = 1)

/singleton/hierarchy/outfit/event/inquisitor
	name = "Inquisitor"
	id_types = list(/obj/item/card/id/inquisition)
	uniform = /obj/item/clothing/under/inquisitor
	suit = /obj/item/clothing/suit/armor/grim/agent/inquisitor
	head = /obj/item/clothing/head/helmet/inquisition/ordos
	shoes = /obj/item/clothing/shoes/jackboots/inquisitor
	l_hand = /obj/item/gun/projectile/pistol/bolt_pistol
	r_hand = /obj/item/material/twohanded/ravenor/chainsword
	backpack_contents = list(/obj/item/ammo_magazine/bolt_pistol_magazine = 3, /obj/item/pen/fancy/quill = 1)

/singleton/hierarchy/outfit/event/inquisitor/lord
	name = "Lord Inquisitor"
	suit = /obj/item/clothing/suit/armor/grim/agent/hereticus
	head = /obj/item/clothing/head/helmet/inquisition/ordos/hereticus
	shoes = /obj/item/clothing/shoes/jackboots/inquisitor/noble
	l_hand = /obj/item/gun/projectile/pistol/bolt_pistol/gold
	r_hand = /obj/item/melee/energy/powersword

/singleton/hierarchy/outfit/event/ultramarine
	name = "Astartes - Ultramarine"
	uniform = /obj/item/clothing/under/astartes/bodysuit
	suit = /obj/item/clothing/suit/armor/astartes/ultramarine
	head = /obj/item/clothing/head/helmet/astartes/ultramarine
	glasses = /obj/item/clothing/glasses/astartes/visor
	gloves = /obj/item/clothing/gloves/thick/swat/cadian/astartes
	shoes = /obj/item/clothing/shoes/jackboots/astartes
	back = /obj/item/storage/backpack/satchel/astartes/ultramarine
	l_hand = /obj/item/gun/projectile/automatic/boltrifle
	r_hand = /obj/item/material/twohanded/ravenor/chainsword/astartes
	backpack_contents = list(/obj/item/ammo_magazine/bolt_rifle_magazine_astartes = 3)
