/datum/unit_test/icon_test
	name = "ICON STATE template"
	template = /datum/unit_test/icon_test

/datum/unit_test/icon_test/robots_shall_have_eyes_for_each_state
	name = "ICON STATE - Robot shall have eyes for each icon state"
	var/list/excepted_icon_states_ = list(
		"droid-combat-roll",
		"droid-combat-shield"
	)

/datum/unit_test/icon_test/robots_shall_have_eyes_for_each_state/start_test()
	var/missing_states = 0
	var/list/valid_states = icon_states('icons/mob/robots.dmi') + icon_states('icons/mob/robots_drones.dmi') + icon_states('icons/mob/robots_flying.dmi')

	var/list/original_valid_states = valid_states.Copy()
	for(var/icon_state in valid_states)
		if(icon_state in excepted_icon_states_)
			continue
		if(text_starts_with(icon_state, "eyes-"))
			continue
		if(findtext(icon_state, "openpanel"))
			continue
		var/eye_icon_state = "eyes-[icon_state]"
		if(!(eye_icon_state in valid_states))
			log_unit_test("Eye icon state [eye_icon_state] is missing.")
			missing_states++

	if(missing_states)
		fail("[missing_states] eye icon state\s [missing_states == 1 ? "is" : "are"] missing.")
		var/list/difference = uniquemergelist(original_valid_states, valid_states)
		if(length(difference))
			log_unit_test("[ascii_yellow]---  DEBUG  --- ICON STATES AT START: " + jointext(original_valid_states, ",") + "[ascii_reset]")
			log_unit_test("[ascii_yellow]---  DEBUG  --- ICON STATES AT END: "   + jointext(valid_states, ",") + "[ascii_reset]")
			log_unit_test("[ascii_yellow]---  DEBUG  --- UNIQUE TO EACH LIST: " + jointext(difference, ",") + "[ascii_reset]")
	else
		pass("All related eye icon states exists.")
	return 1

/datum/unit_test/icon_test/sprite_accessories_shall_have_existing_icon_states
	name = "ICON STATE - Sprite accessories shall have existing icon states"

/datum/unit_test/icon_test/sprite_accessories_shall_have_existing_icon_states/start_test()
	var/sprite_accessory_subtypes = list(
		/datum/sprite_accessory/hair,
		/datum/sprite_accessory/facial_hair
	)

	var/list/failed_sprite_accessories = list()
	var/icon_state_cache = list()
	var/duplicates_found = FALSE

	for(var/sprite_accessory_main_type in sprite_accessory_subtypes)
		var/sprite_accessories_by_name = list()
		for(var/sprite_accessory_type in subtypesof(sprite_accessory_main_type))
			var/failed = FALSE
			var/datum/sprite_accessory/sat = sprite_accessory_type
			if (is_abstract(sat))
				continue
			var/sat_name = initial(sat.name)
			if(sat_name)
				group_by(sprite_accessories_by_name, sat_name, sat)
			else
				failed = TRUE
				log_bad("[sat] - Did not have a name set.")

			var/sat_icon = initial(sat.icon)
			if(sat_icon)
				var/sat_icon_states = icon_state_cache[sat_icon]
				if(!sat_icon_states)
					sat_icon_states = icon_states(sat_icon)
					icon_state_cache[sat_icon] = sat_icon_states

				var/sat_icon_state = initial(sat.icon_state)
				if(sat_icon_state)
					sat_icon_state = "[sat_icon_state]_s"
					if(!(sat_icon_state in sat_icon_states))
						failed = TRUE
						log_bad("[sat] - \"[sat_icon_state]\" did not exist in '[sat_icon]'.")
				else
					failed = TRUE
					log_bad("[sat] - Did not have an icon state set.")
			else
				failed = TRUE
				log_bad("[sat] - Did not have an icon set.")

			if(failed)
				failed_sprite_accessories += sat

		if(number_of_issues(sprite_accessories_by_name, "Sprite Accessory Names"))
			duplicates_found = TRUE

	if(length(failed_sprite_accessories) || duplicates_found)
		fail("One or more sprite accessory issues detected.")
	else
		pass("All sprite accessories were valid.")

	return 1

/datum/unit_test/icon_test/posters_shall_have_icon_states
	name = "ICON STATE - Posters Shall Have Icon States"

/datum/unit_test/icon_test/posters_shall_have_icon_states/start_test()
	var/contraband_icons = icon_states('icons/obj/structures/contraband.dmi')
	var/list/invalid_posters = list()

	for(var/poster_type in subtypesof(/singleton/poster))
		if (is_abstract(poster_type))
			continue
		var/singleton/poster/P = GET_SINGLETON(poster_type)
		if(!(P.icon_state in contraband_icons))
			invalid_posters += poster_type

	if(length(invalid_posters))
		fail("/singleton/poster with missing icon states: [english_list(invalid_posters)]")
	else
		pass("All /singleton/poster subtypes have valid icon states.")
	return 1

/datum/unit_test/icon_test/item_modifiers_shall_have_icon_states
	name = "ICON STATE - Item Modifiers Shall Have Icon Sates"
	var/list/icon_states_by_type

/datum/unit_test/icon_test/item_modifiers_shall_have_icon_states/start_test()
	var/list/bad_modifiers = list()
	var/item_modifiers = list_values(Singletons.GetMap(/singleton/item_modifier))

	for(var/im in item_modifiers)
		var/singleton/item_modifier/item_modifier = im
		for(var/type_setup_type in item_modifier.type_setups)
			var/list/type_setup = item_modifier.type_setups[type_setup_type]
			var/list/icon_states = icon_states_by_type[type_setup_type]

			if(!icon_states)
				var/obj/item/I = type_setup_type
				icon_states = icon_states(initial(I.icon))
				LAZYSET(icon_states_by_type, type_setup_type, icon_states)

			if(!(type_setup["icon_state"] in icon_states))
				bad_modifiers += type_setup_type

	if(length(bad_modifiers))
		fail("Item modifiers with missing icon states: [english_list(bad_modifiers)]")
	else
		pass("All item modifiers have valid icon states.")
	return 1

/datum/unit_test/icon_test/random_spawners_shall_have_icon_states
	name = "ICON STATE - Random Spawners Shall Have Icon States"

/datum/unit_test/icon_test/random_spawners_shall_have_icon_states/start_test()
	var/states_per_icon = list()
	var/list/invalid_spawners = list()
	for(var/random_type in typesof(/obj/random))
		var/obj/random/R = random_type
		var/icon = initial(R.icon)
		var/icon_state = initial(R.icon_state) || ""

		var/icon_states = states_per_icon[icon]
		if(!icon_states)
			icon_states = icon_states(icon)
			states_per_icon[icon] = icon_states

		if(!(icon_state in icon_states))
			invalid_spawners += random_type

	if(length(invalid_spawners))
		fail("[length(invalid_spawners)] /obj/random type\s with missing icon states: [json_encode(invalid_spawners)]")
	else
		pass("All /obj/random types have valid icon states.")
	return 1

/datum/unit_test/icon_test/cogitators
	name = "ICON STATE - Cogitator housings and screens"

/datum/unit_test/icon_test/cogitators/start_test()
	var/housing = 'icons/map_project/port/is12_cogitators.dmi'
	var/list/states = icon_states(housing)
	var/list/missing = list()
	for(var/state in list("computer", "computer_broken", "wired", "comp_screen", "keyboard", "shuttle_error", "error", "alert:1", "alert:2", "solar_screen", "solcon-o"))
		if(!(state in states))
			missing += state
	for(var/obj/machinery/computer/C as anything in typesof(/obj/machinery/computer))
		if(initial(C.icon) != housing)
			if(initial(C.icon_state) == "computer" && initial(C.icon) == 'icons/obj/machines/computer.dmi' && !ispath(C, /obj/machinery/computer/modular))
				missing += "[C] uses the old housing"
			continue
		if(initial(C.icon_state) != "computer" || !(initial(C.icon_screen) in states))
			missing += "[C] ([initial(C.icon_state)], [initial(C.icon_screen)])"
	if(length(missing))
		fail(jointext(missing, ", "))
	else
		pass("Cogitator sprites verified.")
	return TRUE

/datum/unit_test/icon_test/field_equipment
	name = "ICON STATE - Field equipment"
	var/list/sheets = list()
	var/list/missing = list()

/datum/unit_test/icon_test/field_equipment/proc/check_state(obj/item/I, sheet, state)
	if(!sheets[sheet])
		sheets[sheet] = icon_states(sheet)
	if(!(state in sheets[sheet]))
		missing |= "[I.type] [sheet] ([state])"

/datum/unit_test/icon_test/field_equipment/proc/check_gun(obj/item/gun/G)
	check_state(G, G.icon, G.icon_state)
	for(var/slot in list(slot_l_hand_str, slot_r_hand_str))
		check_state(G, G.item_icons[slot], G.get_icon_state(null, slot))
		if(G.wielded_item_state)
			check_state(G, G.item_icons[slot], G.wielded_item_state)

/datum/unit_test/icon_test/field_equipment/start_test()
	var/turf/site = get_safe_turf()
	var/list/hand_models = list(
		/obj/item/spacecash/bundle/c500 = "throne20",
		/obj/item/device/flashlight/pen = "penlight",
		/obj/item/reagent_containers/food/snacks/pluto = "pluto",
		/obj/item/gun/energy/pulse_rifle/pistol = "pulse_pistol",
		/obj/item/melee/chain/pcsword/narthecium/apot = "hypogauntlet_on",
		/obj/item/melee/energy/powersword/claw/integrated/terminator = "lightclaw",
		/obj/item/melee/energy/powersword/fist/integrated/terminator = "powerfist",
		/obj/item/material/twohanded/ravenor/axe/bardiche = "bardiche",
		/obj/item/gun/energy/lasgun/laspistol/militarum/bloodpact = "sidearm_bloodlaspistol",
		/obj/item/gun/projectile/pistol/bolt_pistol/gold = "sidearm_gpistol",
		/obj/item/material/twohanded/ravenor/knife/catachan = "catachanfang",
		/obj/item/storage/backpack/satchel/krieger = "kriegpack",
		/obj/item/storage/backpack/satchel/warfare/techpriest/techmarine = "techpack",
		/obj/item/cell/device/high/laspack = "lgpp_small",
		/obj/item/cell/device/high/laspack/hotshot = "lgpp",
		/obj/item/ammo_magazine/autogun = "5556"
	)
	for(var/path in hand_models)
		var/obj/item/gear = new path(site)
		gear.update_icon()
		for(var/hand in list(slot_l_hand_str, slot_r_hand_str))
			var/image/held_model = gear.get_mob_overlay(null, hand)
			check_state(gear, held_model.icon, held_model.icon_state)
			if(held_model.icon_state != hand_models[path])
				missing |= "[path] [hand] shows [held_model.icon_state], expected [hand_models[path]]"
		qdel(gear)

	var/obj/item/material/twohanded/ravenor/axe/axe = new(site)
	for(var/grip in list(FALSE, TRUE))
		axe.wielded = grip
		axe.update_icon()
		for(var/hand in list(slot_l_hand_str, slot_r_hand_str))
			var/image/grip_view = axe.get_mob_overlay(null, hand)
			check_state(axe, grip_view.icon, grip_view.icon_state)
			if(grip_view.icon_state != (grip ? "trenchaxe-w" : "trenchaxe"))
				missing |= "Axe wielded=[grip] [hand] shows [grip_view.icon_state]"
	qdel(axe)

	var/list/weapons = list(
		/obj/item/gun/projectile/automatic/autogun/valhalla,
		/obj/item/gun/projectile/automatic/autogun/a80/bloodpact,
		/obj/item/gun/projectile/automatic/autogun/krieg,
		/obj/item/gun/projectile/automatic/slugrifle/agri,
		/obj/item/gun/projectile/automatic/gaussrifle,
		/obj/item/gun/projectile/slugga
	)
	weapons += typesof(/obj/item/gun/projectile/automatic/autocannon/assault)
	weapons += typesof(/obj/item/gun/projectile/automatic/boltrifle)
	weapons += typesof(/obj/item/gun/projectile/pistol/bolt_pistol)
	weapons += typesof(/obj/item/gun/projectile/shoota)
	weapons += list(
		/obj/item/gun/projectile/automatic/autogun/stubber,
		/obj/item/gun/projectile/sniper/galvanic,
		/obj/item/gun/projectile/sniper/railrifle,
		/obj/item/gun/projectile/sniper/lp338,
		/obj/item/gun/projectile/sniper/lp338/needler,
		/obj/item/gun/projectile/sniper/exitus
	)
	for(var/path in weapons)
		var/obj/item/gun/projectile/G = new path(site)
		check_gun(G)
		var/obj/item/ammo_magazine/mag = G.ammo_magazine
		if(!mag)
			missing |= "[path] has no magazine to test"
			qdel(G)
			continue
		if(istype(mag, /obj/item/ammo_magazine/bolt_belt))
			check_state(mag, mag.icon, mag.icon_state)
		if(istype(G, /obj/item/gun/projectile/automatic/autocannon/assault))
			check_state(G, G.item_icons[slot_back_str], G.get_icon_state(null, slot_back_str))
		var/loaded_state = G.icon_state
		var/list/rounds = mag.stored_ammo
		mag.stored_ammo = list()
		G.update_icon()
		check_gun(G)
		var/empty_state = G.icon_state
		G.ammo_magazine = null
		G.update_icon()
		check_gun(G)
		if(istype(G, /obj/item/gun/projectile/automatic/autocannon/assault))
			check_state(G, G.item_icons[slot_back_str], G.get_icon_state(null, slot_back_str))
			if(G.item_state != "[initial(G.item_state)]-e" || G.wielded_item_state != "[initial(G.wielded_item_state)]-e")
				missing |= "[path] still shows a belt box"
		if(istype(G, /obj/item/gun/projectile/automatic/boltrifle) && !istype(G, /obj/item/gun/projectile/automatic/boltrifle/lockebolter/sister))
			var/base = initial(G.icon_state)
			if(loaded_state != "[base]-30" || empty_state != "[base]-30-e" || G.icon_state != "[base]-e")
				missing |= "[path] lost its chapter or magazine appearance"
		if(istype(mag, /obj/item/ammo_magazine/bolt_belt))
			mag.update_icon()
			check_state(mag, mag.icon, mag.icon_state)
			if(mag.icon_state != "[initial(mag.icon_state)]-0")
				missing |= "[mag.type] has no empty belt state"
		mag.stored_ammo = rounds
		G.ammo_magazine = mag
		qdel(G)

	weapons = list(
		/obj/item/gun/energy/plasma/pistol/archeotech,
		/obj/item/gun/energy/plasma/pistol/chaos,
		/obj/item/gun/energy/meltagun/multi,
		/obj/item/gun/energy/lasgun/catachan,
		/obj/item/gun/energy/lasgun/kantrael/bloodpact,
		/obj/item/gun/energy/lasgun/triplex
	)
	weapons += typesof(/obj/item/gun/energy/longlas)
	weapons += typesof(/obj/item/gun/energy/lasgun/hotshot)
	for(var/path in weapons)
		var/obj/item/gun/energy/G = new path(site)
		check_gun(G)
		if(!G.charge_meter)
			qdel(G)
			continue
		var/obj/item/cell/pack = G.power_supply
		var/full = G.icon_state
		for(var/percent in list(75, 50, 25, 0))
			pack.charge = pack.maxcharge * percent / 100
			G.update_icon()
			check_state(G, G.icon, G.icon_state)
		var/spent = G.icon_state
		G.power_supply = null
		G.icon_state = full
		G.update_icon()
		if(full == spent || G.icon_state != spent)
			missing |= "[G.type] charge meter failed to show an empty or missing cell"
		G.power_supply = pack
		qdel(G)

	var/list/gear = typesof(/obj/item/clothing/suit/armor/astartes)
	gear += typesof(/obj/item/clothing/head/helmet/astartes)
	gear += typesof(/obj/item/clothing/suit/armor/ancientpowerarmor)
	gear += typesof(/obj/item/clothing/suit/armor/renegadepowerarmour/militarum)
	gear += typesof(/obj/item/clothing/suit/armor/grim/storage/hooded/inqparmor)
	gear += typesof(/obj/item/clothing/head/helmet/pilgrimhelm/poweredhelm)
	gear += typesof(/obj/item/clothing/head/inqhood/ordo)
	gear += /obj/item/clothing/suit/armor/grim/cult/bloodpact/masterwork
	gear += /obj/item/clothing/suit/armor/grim/cult/bloodpact/masterwork/commando
	gear += /obj/item/clothing/mask/gas/security/bloodpact/commando
	gear += /obj/item/clothing/head/helmet/flak/chaos/bloodpact/masterwork/commando
	gear += typesof(/obj/item/clothing/mask/hound)
	gear += typesof(/obj/item/clothing/suit/fur_coat)
	gear += typesof(/obj/item/clothing/head/inspector)
	gear += typesof(/obj/item/clothing/suit/inspector)
	gear += typesof(/obj/item/clothing/under/inspector)
	gear += typesof(/obj/item/clothing/gloves/inspector)
	gear += typesof(/obj/item/clothing/shoes/inspector)
	gear += /obj/item/clothing/mask/gas/krieg/medicae
	gear += /obj/item/clothing/suit/armor/grim/cadian
	gear += /obj/item/clothing/suit/armor/grim/cadian/heavy/support
	gear += /obj/item/clothing/head/helmet/flak/heavy
	gear += /obj/item/clothing/head/helmet/flak/kasrkin
	gear += /obj/item/clothing/head/helmet/flak/conscript/pdf
	gear += /obj/item/clothing/head/helmet/flak/conscript/pdf/medic
	gear += /obj/item/clothing/head/helmet/flak/conscript/pdf/heavy
	gear += /obj/item/clothing/head/helmet/flak/conscript/pdf/capt
	gear += /obj/item/clothing/suit/armor/grim/cadian/conscript/pdf
	gear += /obj/item/clothing/suit/armor/grim/cadian/conscript/medic
	gear += /obj/item/clothing/suit/armor/grim/cadian/conscript/heavy
	gear += /obj/item/clothing/suit/armor/grim/cadian/conscript/captain
	gear += /obj/item/clothing/suit/armor/grim/krieger
	gear += /obj/item/clothing/suit/armor/grim/krieger/grenadier
	gear += /obj/item/clothing/head/helmet/flak/krieg/grenadier
	gear += /obj/item/clothing/mask/gas/krieg/grenadier
	gear += /obj/item/clothing/gloves/thick/swat/grenadier
	gear += /obj/item/clothing/shoes/jackboots/krieg/grenadier
	gear += list(
		/obj/item/clothing/suit/armor/knight,
		/obj/item/clothing/suit/armor/grim/retainer,
		/obj/item/clothing/head/helmet/knight,
		/obj/item/clothing/head/helmet/retainer,
		/obj/item/clothing/gloves/knight,
		/obj/item/clothing/gloves/retainer,
		/obj/item/clothing/shoes/knight,
		/obj/item/clothing/shoes/retainer,
		/obj/item/clothing/under/household
	)
	for(var/path in gear)
		var/obj/item/clothing/C = new path(site)
		check_state(C, C.icon, C.icon_state)
		var/slot = istype(C, /obj/item/clothing/mask) ? slot_wear_mask_str : slot_wear_suit_str
		if(istype(C, /obj/item/clothing/head))
			slot = slot_head_str
		else if(istype(C, /obj/item/clothing/gloves))
			slot = slot_gloves_str
		else if(istype(C, /obj/item/clothing/shoes))
			slot = slot_shoes_str
		else if(istype(C, /obj/item/clothing/under))
			slot = slot_w_uniform_str
		var/image/worn = C.get_mob_overlay(null, slot)
		check_state(C, worn.icon, worn.icon_state)
		if(istype(C, /obj/item/clothing/head/helmet/flak/kasrkin) && worn.icon_state != "kasrkinhelmet")
			missing |= "[C.type] expected kasrkinhelmet, got [worn.icon_state]"
		if(istype(C, /obj/item/clothing/under/inspector))
			if(worn.icon != C.icon || worn.icon_state != "leathertunic_s")
				missing |= "[C.type] unexpected worn state [worn.icon] [worn.icon_state]"
			for(var/hand in list(slot_l_hand_str, slot_r_hand_str))
				var/image/held = C.get_mob_overlay(null, hand)
				check_state(C, held.icon, held.icon_state)
				if(held.icon_state != C.item_state)
					missing |= "[C.type] unexpected [hand] state [held.icon_state]"
		if(C.icon == 'icons/map_project/port/human_power_armour.dmi')
			if(worn.icon != C.icon || worn.icon_state != C.item_state)
				missing |= "[C.type] unexpected worn state [worn.icon] [worn.icon_state]"
			for(var/hand in list(slot_l_hand_str, slot_r_hand_str))
				var/image/held = C.get_mob_overlay(null, hand)
				check_state(C, held.icon, held.icon_state)
				if(held.icon_state != "[C.item_state]_[hand == slot_l_hand_str ? "l" : "r"]")
					missing |= "[C.type] unexpected hand state [held.icon_state]"
		if(istype(C, /obj/item/clothing/suit/armor/grim/storage/hooded/inqparmor))
			var/obj/item/clothing/suit/armor/grim/storage/hooded/inqparmor/relic = C
			if(relic.hood?.item_state != "[C.item_state]_helm")
				missing |= "[C.type] mismatched hood [relic.hood?.item_state]"
			check_state(C, C.icon, "[C.icon_state]_t")
		if(istype(C, /obj/item/clothing/suit/armor/astartes))
			var/obj/item/clothing/suit/armor/A = C
			if(A.power_armour_grade)
				check_state(C, 'icons/map_project/port/armour_fist.dmi', "mounted_[C.item_state]")
				check_state(C, 'icons/map_project/port/armour_fist_left.dmi', "mounted_[C.item_state]")
		qdel(C)

	var/obj/item/melee/energy/armour_fist/fist = new(site)
	for(var/state in list("hardpoint", "hardpoint_selected"))
		check_state(fist, 'icons/map_project/port/armour_panel.dmi', state)
	for(var/state in list(fist.icon_state, fist.active_icon, "mounted", "field", "marine_field", "fist_l", "fist_r", "plug"))
		check_state(fist, fist.icon, state)
	qdel(fist)
	var/obj/item/melee/energy/armour_drill/drill = new(site)
	for(var/state in list("drill", "drill_on", "drill_l", "drill_r", "mounted_l", "mounted_r", "mounted_l_on", "mounted_r_on", "hoist"))
		check_state(drill, drill.icon, state)
	qdel(drill)
	for(var/path in list(/obj/item/storage/backpack/armour_battery, /obj/item/storage/backpack/armour_battery/militarum, /obj/item/storage/backpack/satchel/warfare/sisterofbattle/relic))
		var/obj/item/storage/backpack/pack = new path(site)
		var/image/back_sprite = pack.get_mob_overlay(null, slot_back_str)
		if(path == /obj/item/storage/backpack/armour_battery && (back_sprite.icon != 'icons/map_project/port/armour_drill.dmi' || back_sprite.icon_state != "hoist"))
			missing |= "industrial power pack [back_sprite.icon] [back_sprite.icon_state]"
		check_state(pack, pack.icon, pack.icon_state)
		check_state(pack, back_sprite.icon, back_sprite.icon_state)
		qdel(pack)

	var/obj/item/clothing/accessory/armor_plate/flakheavy/household/breastplate = new(site)
	check_state(breastplate, breastplate.icon, breastplate.icon_state)
	check_state(breastplate, breastplate.icon_override, "[breastplate.icon_state]_tie")
	check_state(breastplate, breastplate.icon_override, "[breastplate.icon_state]_mob")
	qdel(breastplate)

	for(var/path in list(
		/obj/item/material/twohanded/ravenor/sword/broadsword/adamantine/household,
		/obj/item/material/sword/household,
		/obj/item/material/knife/household
	))
		var/obj/item/material/blade = new path(site)
		check_state(blade, blade.icon, blade.icon_state)
		for(var/slot in list(slot_l_hand_str, slot_r_hand_str, (blade.slot_flags & SLOT_BACK) ? slot_back_str : slot_belt_str))
			var/image/view = blade.get_mob_overlay(null, slot)
			check_state(blade, view.icon, view.icon_state)
		qdel(blade)

	var/mob/living/carbon/human/wearer = new(site, SPECIES_HUMAN)
	wearer.skillset.skill_list[SKILL_COMBAT] = SKILL_TRAINED
	var/list/grips = list(
		/obj/item/gun/projectile/automatic/autocannon/assault = list("assault_cannon", "assault_cannon-wielded"),
		/obj/item/gun/projectile/automatic/autocannon/assault/human = list("rotor_cannon", "rotor_cannon-wielded"),
		/obj/item/gun/projectile/automatic/slugrifle/scipio = list("battlerifle", "battlerifle-wielded"),
		/obj/item/gun/projectile/shotgun/doublebarrel/sawn = list("sawnshotgun", "sawnshotgun-wielded"),
		/obj/item/gun/energy/lasgun/laspistol/hellpistol = list("sidearm_hellpistol", "sidearm_hellpistol"),
		/obj/item/melee/energy/powersword = list("powersword", "powersword-w")
	)
	for(var/path in list(/obj/item/device/radio, /obj/item/grenade/frag/stick, /obj/item/grenade/frag/high_yield/krak, /obj/item/device/flashlight/lantern, /obj/item/gun/energy/tau/pulsepistol))
		var/obj/item/belt_item = new path(site)
		var/image/belt_view = belt_item.get_mob_overlay(wearer, slot_belt_str)
		check_state(belt_item, belt_view.icon, belt_view.icon_state)
		qdel(belt_item)
	var/obj/item/pen/offhand = new(site)
	for(var/path in grips)
		var/obj/item/weapon = new path(site)
		var/list/models = grips[path]
		for(var/hand in list(slot_l_hand_str, slot_r_hand_str))
			var/left = hand == slot_l_hand_str
			if(!(left ? wearer.put_in_l_hand(weapon) : wearer.put_in_r_hand(weapon)))
				missing |= "Could not equip [path] in [hand]"
				continue
			for(var/grip in list(2, 1, 2))
				if(grip == 1)
					wearer.put_in_hands(offhand)
				var/image/held_weapon = weapon.get_mob_overlay(wearer, hand)
				check_state(weapon, held_weapon.icon, held_weapon.icon_state)
				if(held_weapon.icon_state != models[grip])
					missing |= "[path] [hand] grip [grip] shows [held_weapon.icon_state], expected [models[grip]]"
				if(grip == 1)
					wearer.drop_from_inventory(offhand)
			wearer.drop_from_inventory(weapon)
		qdel(weapon)
	qdel(offhand)

	for(var/path in typesof(/obj/item/gun/flamer))
		var/obj/item/gun/flamer/burner = new path(site)
		check_gun(burner)
		qdel(burner)
	var/obj/item/clothing/suit/promethium_tank/tank = new(site)
	check_state(tank, tank.icon, tank.icon_state)
	for(var/slot in list(slot_l_hand_str, slot_r_hand_str, slot_belt_str, slot_wear_suit_str, slot_s_store_str))
		var/image/tank_overlay = tank.get_mob_overlay(wearer, slot)
		check_state(tank, tank_overlay.icon, tank_overlay.icon_state)
	qdel(tank)
	var/obj/item/clothing/suit/armor/grim/cadian/flak = new(site)
	for(var/path in (typesof(/obj/item/clothing/accessory/camo_cloak) + typesof(/obj/item/clothing/accessory/war_cloak)))
		var/obj/item/clothing/accessory/cloak = new path(site)
		check_state(cloak, cloak.icon, cloak.icon_state)
		if(!flak.can_attach_accessory(cloak))
			missing |= "[path] cannot attach to Cadian flak"
		flak.attach_accessory(null, cloak)
		var/image/attached = cloak.get_inv_overlay()
		var/image/worn_cloak = cloak.get_mob_overlay(wearer, slot_wear_suit_str)
		check_state(cloak, attached.icon, attached.icon_state)
		check_state(cloak, worn_cloak.icon, worn_cloak.icon_state)
		flak.remove_accessory(null, cloak)
		if(cloak.parent || (cloak in flak.accessories))
			missing |= "[path] failed to detach"
		qdel(cloak)
	qdel(flak)
	qdel(wearer)

	var/obj/item/grenade/frag/stick/stick = new(site)
	check_state(stick, stick.icon, stick.icon_state)
	check_state(stick, stick.icon, "[stick.icon_state]_active")
	for(var/slot in list(slot_l_hand_str, slot_r_hand_str))
		var/image/held = stick.get_mob_overlay(null, slot)
		check_state(stick, held.icon, held.icon_state)
	qdel(stick)

	if(length(missing))
		fail(jointext(missing, ", "))
	else
		pass("Equipment sprites verified.")
	return TRUE
