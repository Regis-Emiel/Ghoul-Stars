/obj/item/card/data/seolite
	name = "Seolite data card"
	icon = 'icons/map_project/port/seolite_security.dmi'
	desc = "A thin wafer of dark glass with a row of silver contacts along one edge."
	slot_flags = SLOT_ID
	var/clearance

/obj/item/card/data/seolite/GetAccess()
	return list(clearance)

/obj/item/card/data/seolite/entry
	name = "Seolite data card (Groomlake entrance)"
	icon_state = "data_1"
	detail_color = COLOR_ASSEMBLY_GOLD
	clearance = access_groomlake_entry

/obj/item/card/data/seolite/lab
	name = "Seolite data card (laboratory)"
	icon_state = "data_2"
	detail_color = COLOR_ASSEMBLY_LBLUE
	clearance = access_groomlake_lab

/obj/item/card/data/seolite/security
	name = "Seolite data card (security wing)"
	icon_state = "data_3"
	detail_color = COLOR_ASSEMBLY_RED
	clearance = access_groomlake_security

/obj/item/card/data/seolite/armoury
	name = "Seolite data card (L2 armoury)"
	icon_state = "data_2"
	detail_color = COLOR_ASSEMBLY_GOLD
	clearance = access_groomlake_armoury

/obj/random/single/seolite_chemrail
	name = "Groomlake ChemRail (25%)"
	spawn_nothing_percentage = 75
	spawn_object = /obj/item/gun/projectile/automatic/gaussrifle

/obj/random/single/seolite_card/armoury
	name = "Groomlake armoury card (15%)"
	spawn_nothing_percentage = 85
	spawn_object = /obj/item/card/data/seolite/armoury

/obj/random/single/seolite_card/entry
	name = "Groomlake entrance card (50%)"
	spawn_object = /obj/item/card/data/seolite/entry

/obj/random/single/seolite_card/lab
	name = "Groomlake laboratory card (50%)"
	spawn_object = /obj/item/card/data/seolite/lab

/obj/random/single/seolite_card/security
	name = "Groomlake security card (50%)"
	spawn_object = /obj/item/card/data/seolite/security

/obj/machinery/door/airlock/warhammer/groomlake
	name = "Groomlake Facility"
	icon = 'icons/obj/doors/Doorcomalt.dmi'
	autoset_access = FALSE
	req_access = list(access_groomlake_lab)

/obj/machinery/door/airlock/warhammer/groomlake/entry
	req_access = list(access_groomlake_entry)

/obj/machinery/door/airlock/warhammer/groomlake/vault
	req_access = list(access_groomlake_vault)

/obj/machinery/door/airlock/warhammer/groomlake/vault/armoury
	name = "Secure Armoury"
	icon = 'icons/map_project/port/seolite_armoury.dmi'
	req_access = list(access_groomlake_armoury)
	health_max = 2700

/obj/machinery/door/airlock/warhammer/groomlake/glass
	icon = 'icons/obj/doors/Doorcomaltglass.dmi'
	glass = TRUE
	opacity = FALSE
	visible = FALSE
	damage_hitsound = 'sound/effects/Glasshit.ogg'

/obj/machinery/door/airlock/warhammer/groomlake/glass/security
	icon = 'icons/map_project/port/seolite_wing.dmi'
	req_access = list(access_groomlake_security)

/obj/machinery/door/airlock/warhammer/groomlake/glass/vault
	req_access = list(access_groomlake_vault)

#define SECURITY_ART 'icons/map_project/port/seolite_security.dmi'

/obj/structure/hivedecor/groomlake/security_terminal
	name = "Seolite security terminal"
	desc = "Two lines of hooked script flicker across a recessed screen. The keys have fused together."
	icon = SECURITY_ART
	icon_state = "oldcomp"

/obj/structure/hivedecor/groomlake/security_terminal/attack_hand(mob/user)
	if(!CanPhysicallyInteract(user))
		return
	if(!user.can_read_seolite())
		to_chat(user, SPAN_NOTICE("You cannot decipher the Seolite script."))
		return TRUE
	show_browser(user, {"<h2>Watch orders</h2>
		<p>Search the archivists before they leave. Open their scroll cases. Two have been found with false bottoms.</p>
		<h3>Goods withheld</h3>
		<p>One blue stone, loose. One seal belonging to the watch. Both lodged in the east office pending inquiry.</p>
		<p>Project SEED has requested an escort to the Webway. Leave the iron lung sealed.</p>"}, "window=seolite_watch")
	return TRUE

/obj/structure/table/rack/seolite
	name = "equipment rack"
	desc = "A row of shallow shelves with raised bronze lips."
	icon = SECURITY_ART

/obj/structure/table/rack/seolite/auto_align(obj/item/W, click_params)
	..()
	if(W)
		return
	var/list/gear = list()
	for(var/obj/item/I in get_turf(src))
		if(!I.anchored)
			gear += I
	if(length(gear) == 2)
		var/obj/item/left = gear[1]
		var/obj/item/right = gear[2]
		left.pixel_x = -6
		right.pixel_x = 6

/obj/structure/table/warhammer/reinf_table/crossroads/security
	icon = SECURITY_ART

/obj/structure/reagent_dispensers/watertank/seolite
	icon = SECURITY_ART

/obj/structure/closet/crate/warhammer/freezer/security
	icon = SECURITY_ART
	icon_state = "freezer"
	icon_closed = "freezer"
	icon_opened = "freezer_open"

/obj/structure/closet/crate/warhammer/freezer/security/WillContain()
	return list(/obj/item/reagent_containers/food/snacks/meat/human/seolite = 3)

/obj/structure/closet/warhammer/iron_c/watch
	name = "watch locker"
	desc = "A pair of hooked characters is stamped into the door."
	color = "#93bca8"

/obj/structure/hivedecor/groomlake/maw
	name = "fleshy growth"
	desc = "Two rows of teeth lie folded into the tissue. The folds contract at the slightest touch."
	icon = SECURITY_ART
	icon_state = "necro2"
	density = FALSE
	layer = BELOW_OBJ_LAYER
	health_max = 65
	can_buckle = TRUE
	var/leg

/obj/structure/hivedecor/groomlake/maw/Crossed(atom/movable/arrival)
	. = ..()
	if(!isliving(arrival) || buckled_mob)
		return
	var/mob/living/victim = arrival
	if(victim.is_floating || victim.stat == DEAD || !can_buckle(victim, null, TRUE) || victim.evade_hazard(src, 14) || !buckle_mob(victim))
		return
	leg = pick(BP_L_LEG, BP_R_LEG)
	victim.visible_message(SPAN_DANGER("Teeth close around \the [victim]'s leg!"), SPAN_DANGER("Teeth close around your leg! Pull the jaws apart to escape!"))
	victim.apply_damage(12, DAMAGE_BRUTE, leg, used_weapon = src)

/obj/structure/hivedecor/groomlake/maw/post_buckle_mob(mob/living/target)
	. = ..()
	if(buckled_mob)
		icon_state = "maw"
		START_PROCESSING(SSobj, src)
	else
		icon_state = initial(icon_state)
		STOP_PROCESSING(SSobj, src)

/obj/structure/hivedecor/groomlake/maw/Process()
	if(!buckled_mob || buckled_mob.stat == DEAD || buckled_mob.loc != loc)
		unbuckle_mob()
		return PROCESS_KILL
	buckled_mob.apply_damage(3, DAMAGE_BRUTE, leg, used_weapon = src)

/obj/structure/hivedecor/groomlake/maw/user_buckle_mob(mob/living/target, mob/user, silent)
	return FALSE

/obj/structure/hivedecor/groomlake/maw/attack_hand(mob/user)
	if(buckled_mob)
		return user_unbuckle_mob(user)
	return ..()

/obj/structure/hivedecor/groomlake/maw/user_unbuckle_mob(mob/user, silent)
	var/mob/living/victim = buckled_mob
	if(!victim || !can_unbuckle(user))
		return FALSE
	user.visible_message(SPAN_WARNING("\The [user] begins prising the jaws apart."))
	if(do_after(user, user == victim ? 6 SECONDS : 3 SECONDS, src, DO_PUBLIC_UNIQUE) && buckled_mob == victim && can_unbuckle(user))
		unbuckle_mob()
		return TRUE
	return FALSE

/obj/structure/hivedecor/groomlake/maw/fire_act(datum/gas_mixture/air, exposed_temperature, exposed_volume)
	if(exposed_temperature >= 100 CELSIUS)
		damage_health(35, DAMAGE_FIRE)

/obj/structure/hivedecor/groomlake/maw/on_death()
	qdel(src)

/obj/structure/hivedecor/groomlake/maw/Destroy()
	STOP_PROCESSING(SSobj, src)
	unbuckle_mob()
	return ..()

/obj/item/exploration_loot/crossroads/watch
	name = "Seolite watch seal"
	desc = "Two green stones flank a hooked bronze character."
	icon = SECURITY_ART
	icon_state = "badge"
	sales_price = 250

/obj/item/exploration_loot/shiny_gem/ruby
	name = "ruby"
	desc = "A deep red stone cut into six narrow facets."
	color = "#ef4963"

/obj/item/exploration_loot/shiny_gem/sapphire
	name = "sapphire"
	desc = "A blue stone with a chip along one edge."
	color = "#447ffe"

/obj/item/storage/box/seolite
	name = "Seolite emergency kit"
	desc = "A bronze clasp holds the waxed lid shut."
	icon = SECURITY_ART
	startswith = list(/obj/item/stack/medical/bruise_pack, /obj/item/device/flashlight/flare/seolite, /obj/item/reagent_containers/food/snacks/safre)

/obj/item/reagent_containers/hypospray/autoinjector/seolite/watch
	name = "mysterious injector"
	desc = "A viscous red liquid clings to the inside of the tube."
	icon = SECURITY_ART
	band_color = "#a01426"
	starts_with = list(/datum/reagent/hyperzine = 4, /datum/reagent/tramadol = 6, /datum/reagent/inaprovaline = 5)

/obj/item/stack/medical/ointment/seolite
	name = "bundle of medicinal leaves"
	singular_name = "medicinal leaf"
	desc = "The broad leaves are coated in a bitter yellow salve."
	color = "#96ba71"

/obj/item/clothing/glasses/scanners/seolite
	name = "Seolite scanning lenses"
	desc = "A pair of dark lenses joined by a fine bronze bridge."
	icon = SECURITY_ART
	item_icons = list(slot_glasses_str = SECURITY_ART)
	item_state_slots = list(slot_glasses_str = "lenses")

/obj/item/shield/riot/seolite
	name = "Seolite riot shield"
	desc = "The bronze rim is folded over the edges of a thick, translucent plate."
	icon = SECURITY_ART
	item_icons = list(slot_l_hand_str = SECURITY_ART, slot_r_hand_str = SECURITY_ART, slot_back_str = SECURITY_ART)
	item_state_slots = list(slot_l_hand_str = "riot_l", slot_r_hand_str = "riot_r", slot_back_str = "riot_back")

/obj/item/material/hatchet/machete/deluxe/seolite
	name = "Seolite cutter"
	default_quality = QUALITY_AVERAGE
	desc = "A small green stone sits in the bronze guard of this curved blade."
	icon = SECURITY_ART
	icon_state = "machetedx"
	applies_material_colour = FALSE
	applies_material_name = FALSE
	item_icons = list(slot_l_hand_str = SECURITY_ART, slot_r_hand_str = SECURITY_ART, slot_belt_str = SECURITY_ART)
	item_state_slots = list(slot_l_hand_str = "cutter_l", slot_r_hand_str = "cutter_r", slot_belt_str = "cutter_belt")
	armor_penetration = 6
	melee_accuracy_bonus = 5
	attack_cooldown_modifier = 0
	force_multiplier = 0.30

#define SEOLITE_BLADE_ART 'icons/map_project/port/seolite_blade.dmi'

/obj/item/material/sword/seolite
	name = "Seolite blade"
	default_quality = QUALITY_AVERAGE
	desc = "Three flecks of gold run along the spine of the pale green blade. A loop of bronze encloses the cord-bound grip."
	icon = SEOLITE_BLADE_ART
	icon_state = "blade"
	item_state = "blade"
	applies_material_colour = FALSE
	applies_material_name = FALSE
	slot_flags = SLOT_BELT | SLOT_BACK
	item_icons = list(slot_l_hand_str = SEOLITE_BLADE_ART, slot_r_hand_str = SEOLITE_BLADE_ART, slot_belt_str = SEOLITE_BLADE_ART, slot_back_str = SEOLITE_BLADE_ART)
	item_state_slots = list(slot_l_hand_str = "blade_l", slot_r_hand_str = "blade_r", slot_belt_str = "blade_belt", slot_back_str = "blade_back")
	force_multiplier = 0.34
	armor_penetration = 7
	base_parry_chance = 35
	attack_cooldown_modifier = 0.8

#undef SEOLITE_BLADE_ART

/obj/item/cell/high/seolite
	name = "Seolite power cell"
	icon = SECURITY_ART

/obj/item/handcuffs/seolite
	name = "Seolite manacles"
	icon = SECURITY_ART

/obj/item/device/flashlight/maglight/seolite
	name = "Seolite hand lamp"
	icon = SECURITY_ART

/obj/item/grenade/smokebomb/seolite
	name = "Seolite smoke grenade"
	icon = SECURITY_ART
	icon_state = "smoke"

/obj/item/stock_parts/scanning_module/adv/seolite
	name = "Seolite scanning module"
	icon = SECURITY_ART

/obj/item/material/knife/utility/seolite
	name = "Seolite utility knife"
	default_quality = QUALITY_AVERAGE
	applies_material_name = FALSE
	icon = SECURITY_ART
	desc = "A short, square-backed blade with a bronze collar."

/obj/item/device/flashlight/flare/seolite
	name = "Seolite flare"
	icon = SECURITY_ART

/obj/item/grenade/flashbang/seolite
	name = "Seolite flash grenade"
	icon = SECURITY_ART

/obj/item/storage/med_pouch/trauma/seolite
	name = "Seolite trauma pouch"
	icon = SECURITY_ART

/obj/item/storage/box/ammo/stunshells/seolite
	name = "box of stun shells"
	icon = SECURITY_ART

/obj/item/material/knife/combat/seolite
	name = "crystal combat knife"
	default_quality = QUALITY_AVERAGE
	applies_material_name = FALSE
	applies_material_colour = FALSE
	icon = SECURITY_ART
	desc = "A green crystal edge runs the length of the blade."

/obj/item/reagent_containers/food/snacks/meat/human/seolite
	name = "human meat"
	icon = SECURITY_ART

/obj/item/material/knife/kitchen/cleaver/seolite
	name = "Seolite cleaver"
	default_quality = QUALITY_AVERAGE
	applies_material_name = FALSE
	icon = SECURITY_ART

/obj/item/storage/fancy/matches/matchbox/seolite
	name = "waxed matchbox"
	icon = SECURITY_ART

/obj/item/ammo_magazine/speedloader/revolver/ap/seolite
	name = "15mm AP speed loader"
	icon = SECURITY_ART

/obj/item/grenade/chem_grenade/teargas/seolite
	name = "Seolite tear gas grenade"
	icon = SECURITY_ART

/obj/item/storage/box/teargas/seolite
	name = "Seolite gas grenades"
	icon = SECURITY_ART
	icon_state = "gasbox"
	startswith = list(/obj/item/grenade/chem_grenade/teargas/seolite = 7)

/obj/item/clothing/accessory/storage/holster/waist/seolite
	name = "Seolite waist holster"
	icon = SECURITY_ART
	item_icons = list(slot_tie_str = SECURITY_ART)
	item_state_slots = list(slot_tie_str = "holster_worn")

/obj/item/reagent_containers/food/snacks/meat/human/seolite/unknown
	name = "unidentified meat"
	desc = "A strip of dark meat streaked with white fat."

/obj/item/exploration_loot/crossroads/target
	name = "Seolite practice target"
	desc = "A ring of small perforations surrounds the painted mark on the chest."
	icon = SECURITY_ART
	icon_state = "target_h"
	sales_price = 5

/obj/item/gun/energy/plasmacutter/seolite
	name = "Seolite plasma cutter"
	default_quality = QUALITY_AVERAGE
	icon = SECURITY_ART
	item_icons = list(slot_l_hand_str = SECURITY_ART, slot_r_hand_str = SECURITY_ART)
	item_state_slots = list(slot_l_hand_str = "arc_l", slot_r_hand_str = "arc_r")

#undef SECURITY_ART
