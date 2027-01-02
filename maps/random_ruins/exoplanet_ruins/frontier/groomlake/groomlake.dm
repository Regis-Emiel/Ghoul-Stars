// A separate roll per planet, outside the weighted ruin pool.
/datum/map_template/ruin/groomlake_entrance
	name = "Groomlake entrance"
	id = "frontier_groomlake"
	handcrafted_dungeon = "Groomlake - The Crossroads"
	description = "Stone steps descend into a cave."
	mappaths = list("maps/random_ruins/exoplanet_ruins/frontier/groomlake/groomlake_entrance.dmm")
	template_flags = TEMPLATE_FLAG_ALLOW_DUPLICATES | TEMPLATE_FLAG_CLEAR_CONTENTS | TEMPLATE_FLAG_NO_RUINS

/datum/map_template/ruin/groomlake_entrance/load(turf/T, centered = FALSE)
	if(!..())
		return FALSE
	for(var/turf/site in get_affected_turfs(T, centered))
		var/obj/effect/map_effect/portal/cave_stairs/stairs = locate() in site
		if(stairs?.counterpart && stairs.counterpart.counterpart == stairs)
			return TRUE
	return FALSE

/datum/map_template/ruin/groomlake_entrance/init_atoms(list/atoms)
	..()
	var/obj/effect/map_effect/portal/cave_stairs/entrance = locate() in atoms
	entrance?.open_dungeon(/datum/map_template/groomlake)

/obj/effect/map_effect/portal/cave_stairs/proc/open_dungeon(dungeon_type)
	if(QDELETED(src) || counterpart || loading_dungeon)
		return
	var/datum/map_template/groomlake/dungeon = new dungeon_type
	dungeon.entrance = src
	if(!dungeon.load_new_z() || !counterpart)
		log_debug("Failed to link [dungeon.name] stairs on z=[z].")
		qdel(src)

/datum/map_template/groomlake
	name = "Groomlake"
	mappaths = list("maps/random_ruins/exoplanet_ruins/frontier/groomlake/groomlake.dmm")
	base_turf_for_zs = /turf/unsimulated/floor/groomlake
	var/obj/effect/map_effect/portal/cave_stairs/entrance

/datum/map_template/groomlake/load_new_z(no_changeturf = TRUE)
	// The parent loader expands world.maxz before it initialises the return stairs.
	if(QDELETED(entrance) || entrance.type != /obj/effect/map_effect/portal/cave_stairs || entrance.counterpart || entrance.loading_dungeon)
		return FALSE
	if(!istype(get_area(entrance), /area/exoplanet) || !entrance.clear_landing() || !width || !height || tallness != 1)
		return FALSE
	entrance.loading_dungeon = TRUE
	. = ..()
	entrance.loading_dungeon = FALSE

/datum/map_template/groomlake/init_atoms(list/atoms)
	..()
	var/obj/effect/map_effect/portal/cave_stairs/up/exit_stairs = locate() in atoms
	if(entrance && exit_stairs)
		entrance.counterpart = exit_stairs
		exit_stairs.counterpart = entrance
		if(type == /datum/map_template/groomlake)
			place_escapees(atoms)
			new /datum/groomlake_watch(atoms)
			// East and west seating in Safre Tavern.
			party_spawns(exit_stairs, list(
				list(list(2,6), list(3,7), list(4,6), list(5,7), list(6,6)),
				list(list(-5,7), list(-4,8), list(-3,7), list(-5,9), list(-3,9))
			))
		for(var/obj/landmark/needlewort/site in atoms)
			site.entrance = entrance

/datum/map_template/groomlake/proc/party_spawns(obj/effect/map_effect/portal/cave_stairs/up/stairs, list/groups)
	var/label = SSticker.adventurer_sites[name] ? "[name] (Z[stairs.z])" : name
	var/list/areas = list()
	for(var/list/offsets in groups)
		var/list/sites = list()
		for(var/list/offset in offsets)
			var/turf/T = locate(stairs.x + offset[1], stairs.y + offset[2], stairs.z)
			if(T && get_dist(T, stairs) >= 6)
				sites[T] = stairs
		if(length(sites) == 5)
			areas += list(sites)
	if(length(areas) >= 2 && length(areas) <= 3)
		SSticker.adventurer_sites[label] = areas

/area/groomlake
	name = "Underground cavern"
	requires_power = FALSE
	dynamic_lighting = FALSE

/obj/effect/map_effect/portal/cave_stairs
	name = "stairs down"
	icon = 'icons/obj/structures/stairs.dmi'
	icon_state = "groomlake_down"
	dir = SOUTH
	opacity = FALSE
	layer = RUNE_LAYER
	var/loading_dungeon = FALSE

/obj/effect/map_effect/portal/cave_stairs/up
	name = "stairs up"
	icon_state = "groomlake_up"
	pixel_y = -32
	dir = NORTH

/obj/effect/map_effect/portal/cave_stairs/proc/clear_landing()
	var/turf/landing = get_focused_turf()
	if(!landing || landing.density)
		return FALSE
	for(var/obj/obstacle in landing)
		if(obstacle.density)
			return FALSE
	return TRUE

/obj/effect/map_effect/portal/cave_stairs/go_through_portal(atom/movable/traveller)
	var/obj/effect/map_effect/portal/cave_stairs/destination = counterpart
	if(!isliving(traveller) || traveller.loc != loc || !istype(destination) || !destination.clear_landing())
		return
	var/mob/living/L = traveller
	var/atom/movable/pulled = L.pulling
	var/turf/landing = destination.get_focused_turf()
	. = ..()
	if(!istype(destination, /obj/effect/map_effect/portal/cave_stairs/up) || !istype(get_area(landing), /area/groomlake))
		return
	if(L.loc == landing)
		L.client?.enter_seolite_music()
	if(isliving(pulled) && pulled.loc == landing)
		var/mob/living/passenger = pulled
		passenger.client?.enter_seolite_music()

/turf/unsimulated/mineral/groomlake
	name = "dense rock"
	color = "#453f46"
	explosion_resistance = 4

// Only allocate a mineral turf and geology when the rock is disturbed.
/turf/unsimulated/mineral/groomlake/proc/expose_rock()
	var/stone_color = color
	var/turf/simulated/mineral/random/groomlake/rock = ChangeTurf(/turf/simulated/mineral/random/groomlake/bedrock)
	rock.color = stone_color
	return rock

/turf/unsimulated/mineral/groomlake/Bumped(AM)
	. = ..()
	try_mining_tool(AM)

/turf/unsimulated/mineral/groomlake/use_tool(obj/item/tool, mob/living/user, list/click_params)
	if(istype(tool, /obj/item/pickaxe) || istype(tool, /obj/item/melee/energy/armour_drill) || istype(tool, /obj/item/device/core_sampler) || istype(tool, /obj/item/device/depth_scanner))
		var/turf/rock = expose_rock()
		return rock.use_tool(tool, user, click_params)
	return ..()

/turf/unsimulated/mineral/groomlake/ex_act(severity)
	var/turf/rock = expose_rock()
	rock.ex_act(severity)

/turf/unsimulated/mineral/groomlake/face
	color = "#837578"

/turf/unsimulated/floor/groomlake
	name = "floor"
	explosion_resistance = 1
	icon = 'icons/turf/flooring/plating.dmi'
	icon_state = "cluster"

/turf/unsimulated/wall/groomlake
	name = "ancient wall"
	icon = 'icons/turf/wall.dmi'
	icon_state = "rrwall0"
	color = "#ad9e96"
	blocks_air = TRUE

/turf/unsimulated/wall/groomlake/seolite
	name = "Seolite wall"
	icon = 'icons/turf/seolitewall.dmi'
	icon_state = "rwall0"
	color = null

/turf/unsimulated/wall/groomlake/rust
	icon_state = "rust0"

/obj/structure/hivedecor/groomlake
	name = "ancient machinery"
	desc = null
	icon = 'icons/map_project/port/is12_terminals.dmi'
	icon_state = "console"

/obj/structure/hivedecor/groomlake/sign
	name = "alien sign"
	desc = "Pairs of hooked characters are cut into the stone."
	icon = 'icons/map_project/port/crossroads.dmi'
	icon_state = "curfew"
	var/inscription

/obj/structure/hivedecor/groomlake/sign/examine(mob/user)
	. = ..()
	if(user.can_read_seolite())
		to_chat(user, SPAN_NOTICE(inscription))
	else
		to_chat(user, SPAN_NOTICE("You cannot decipher the Seolite script."))

/obj/structure/hivedecor/groomlake/sign/tavern
	icon_state = "safre"
	inscription = "Safre Tavern"

/obj/structure/hivedecor/groomlake/sign/row
	icon_state = "row"
	inscription = "Rozenkrantz Row"

/obj/structure/hivedecor/groomlake/sign/curfew
	inscription = "<b>The Crossroads</b><br>Planar city linking the Seol worlds<br><br>By order of the High Chancellor, all citizens except members of the Guild must remain indoors during the nightly curfew."

/obj/effect/groomlake
	name = "debris"
	icon = 'icons/effects/blood.dmi'
	icon_state = "remains"
	layer = DECAL_LAYER
	anchored = TRUE

/obj/effect/groomlake/seolite_remains
	name = "Seolite skeleton"
	desc = "The bones have yellowed with age. Two rows of fine teeth line the long, narrow jaw."
	icon = 'icons/map_project/port/seolite_remains.dmi'
	icon_state = "sprawled"

/obj/effect/groomlake/seolite_remains/on_bed
	icon_state = "supine"
	layer = STRUCTURE_LAYER + 0.01
	pixel_x = 6
	pixel_y = -3

// The old airlock sheets use different states from Bay's manual doors.
/obj/machinery/door/unpowered/groomlake
	name = "airlock"
	icon = 'icons/obj/doors/Doorcomalt.dmi'
	icon_state = "door_closed"
	use_power = POWER_USE_OFF

/obj/machinery/door/unpowered/groomlake/glass
	icon = 'icons/obj/doors/Doorcomaltglass.dmi'
	glass = TRUE
	opacity = FALSE
	visible = FALSE

/obj/machinery/door/unpowered/groomlake/double
	icon = 'icons/obj/doors/double/door.dmi'
	width = 2
	dir = SOUTH

/obj/machinery/door/unpowered/groomlake/on_update_icon()
	..()
	icon_state = density ? "door_closed" : "door_open"

/obj/machinery/door/unpowered/groomlake/do_animate(animation)
	if(animation == "opening" || animation == "closing")
		flick("door_[animation]", src)
	else
		..()

#include "scrolls.dm"
#include "clinic.dm"
#include "loot.dm"
#include "security.dm"
#include "laboratories.dm"
#define SEOLITE_TECH 'icons/map_project/port/seolite_tech.dmi'
#include "workshop.dm"
#include "systems.dm"
#undef SEOLITE_TECH

/turf/unsimulated/floor/groomlake/paving
	name = "worn paving"
	icon = 'icons/map_project/port/crossroads.dmi'
	icon_state = "paving1"

/turf/unsimulated/floor/groomlake/paving/inlay
	name = "inlaid paving"
	desc = "Thin strips of green bronze and brass join four lozenges about a central disc."
	icon_state = "inlay1"

/turf/unsimulated/floor/groomlake/safre
	name = "worn floorboards"
	icon = 'icons/map_project/roguefloor.dmi'
	icon_state = "wooden_floor"
	color = "#cfb9ad"

/turf/unsimulated/floor/groomlake/safre/runner
	name = "faded runner"
	icon_state = "carpet_inn"
	color = "#c5b77d"

/turf/unsimulated/floor/groomlake/safre/scorched
	name = "scorched floorboards"
	icon_state = "wooden_floor2"
	color = "#968e88"

/obj/structure/table/warhammer/safre/stall
	name = "market stall"
	desc = "A row of little pots stands under a frayed awning."
	icon_state = "stall"

/obj/item/dice/safre
	desc = "A yellowed six-sided die with pits cut into the faces."
	color = "#c5a571"

/obj/structure/table/warhammer/reinf_table/crossroads
	material = MATERIAL_STEEL
	reinforced = MATERIAL_STEEL
	desc = "Hammer marks cover the steel worktop."

/obj/structure/table/warhammer/safre
	name = "inlaid table"
	desc = "A band of green bronze runs down the middle of the table."
	material = MATERIAL_WOOD
	icon = 'icons/map_project/port/crossroads.dmi'
	icon_state = "board"

/obj/structure/table/warhammer/safre/update_desc()
	return

/obj/structure/table/warhammer/safre/counter
	name = "wooden counter"
	desc = "The wood is worn smooth above a row of brass studs."
	icon_state = "counter"

/obj/structure/bed/warhammer/crossroads
	name = "Seolite cot"
	desc = "A heavy green coverlet is tucked under the narrow mattress."
	icon = 'icons/map_project/port/crossroads.dmi'
	icon_state = "cot"

/obj/structure/bed/warhammer/crossroads/mat
	name = "sleeping mat"
	desc = "Two sheets of cloth stitched around a thin layer of straw."
	icon = 'icons/obj/furniture.dmi'
	icon_state = "bed_padding1"

/obj/structure/hivedecor/groomlake/crossroads
	name = "handcart"
	desc = "One wheel has sunk into a split in the paving."
	icon = 'icons/map_project/port/crossroads.dmi'
	icon_state = "cart"

/obj/structure/hivedecor/groomlake/crossroads/cask
	name = "ale cask"
	desc = "A sour smell hangs about the bung."
	icon_state = "cask"

/obj/structure/hivedecor/groomlake/crossroads/dresser
	name = "crockery cupboard"
	desc = "Small glazed pots sit in grooves cut into the shelves."
	icon_state = "dresser"

/obj/effect/groomlake/wreck
	name = "broken handcart"
	desc = "A split wheel, an axle and a few lengths of splintered wood."
	icon = 'icons/map_project/port/crossroads.dmi'
	icon_state = "wreck"

/obj/item/reagent_containers/food/drinks/bottle/pwine/safre
	name = "Seolite fancy wine"
	desc = "A narrow green bottle sealed with dark red wax. There is a thick layer of sediment at the bottom."
	icon = 'icons/map_project/port/crossroads.dmi'
	icon_state = "wine"

/obj/item/reagent_containers/food/drinks/bottle/small/ale/safre
	name = "Safre ale"
	desc = "A short brown bottle with a strip of green foil around the neck."
	icon = 'icons/map_project/port/crossroads.dmi'
	icon_state = "ale"

/obj/item/reagent_containers/food/snacks/safre
	name = "dried stew"
	desc = "A spoon stands upright in the crust of beans and grain."
	icon = 'icons/map_project/port/crossroads.dmi'
	icon_state = "supper"
	nutriment_amt = 4
	nutriment_desc = list("salted beans" = 2, "burnt grain" = 1)
	bitesize = 2
	trash = /obj/item/exploration_loot/crossroads/bowl

/obj/item/exploration_loot/crossroads
	name = "Seolite household seal"
	desc = "A small bronze stamp. A pair of hooked characters is cut into its face."
	icon = 'icons/map_project/port/crossroads.dmi'
	icon_state = "seal"
	item_state = null
	sales_price = 120

/obj/item/exploration_loot/crossroads/bowl
	name = "glazed bowl"
	desc = "The glaze has worn away along the rim."
	icon_state = "bowl"
	sales_price = 12

/obj/item/exploration_loot/crossroads/plate
	name = "chipped plate"
	desc = "A shallow green plate with a chip missing from the edge."
	icon_state = "plate"
	sales_price = 8

/obj/item/exploration_loot/crossroads/dyes
	name = "case of Seolite dyes"
	desc = "Three cakes of hard pigment sit in a fitted wooden case."
	icon_state = "dyes"
	sales_price = 250

/obj/item/exploration_loot/crossroads/balance
	name = "merchant's scales"
	desc = "Two little pans hang from a bronze beam. The left pan is dented."
	icon_state = "balance"
	sales_price = 180

/obj/item/exploration_loot/crossroads/jar
	name = "glazed storage jar"
	desc = "A band of gilt runs around the shoulder of the jar."
	icon_state = "jar"
	sales_price = 65

/obj/item/exploration_loot/crossroads/linen
	name = "basket of linen"
	desc = "The linen has gone brown at the folds."
	icon_state = "linen"
	sales_price = 40

/obj/item/exploration_loot/crossroads/lamp
	name = "bronze candlestick"
	desc = "Three short candles sit in a heavy bronze fitting."
	icon_state = "lamp"
	sales_price = 70

/turf/unsimulated/floor/groomlake/mine
	name = "mine floor"
	icon = 'icons/turf/stonefloor.dmi'
	icon_state = "stonefloor"

/turf/simulated/mineral/random/groomlake
	name = "dense rock"
	explosion_resistance = 4
	var/blast_damage = 0
	mined_turf = /turf/unsimulated/floor/groomlake/mine
	color = "#837578"

/turf/simulated/mineral/random/groomlake/Initialize()
	. = ..()
	// Runtime maps miss the roundstart geology pass.
	if(!geologic_data)
		geologic_data = new(src)

/turf/simulated/mineral/random/groomlake/mining_delay(delay)
	return max(20 SECONDS, delay * 10)

/turf/simulated/mineral/random/groomlake/ex_act(severity)
	switch(severity)
		if(EX_ACT_DEVASTATING)
			blast_damage += 4
		if(EX_ACT_HEAVY)
			blast_damage += 2
		if(EX_ACT_LIGHT)
			blast_damage++
		else
			return
	if(blast_damage >= 4)
		mined_ore = max(mined_ore, 2)
		GetDrilled()
	else
		SetName("fractured rock")

/turf/simulated/mineral/random/groomlake/bedrock
	has_resources = FALSE

/turf/simulated/mineral/random/groomlake/bedrock/New(newloc)
	..(newloc, null, null)

/turf/simulated/mineral/random/groomlake/deep
	resources = list(MATERIAL_IRON = 8, MATERIAL_SILVER = 3, MATERIAL_GOLD = 1)

/obj/item/clothing/head/helmet/space/void/engineering/salvage/seolite
	name = "Seolite protective helmet"
	default_quality = QUALITY_AVERAGE
	desc = "A bronze ridge divides the narrow green visor down the middle."
	icon = 'icons/map_project/port/seolite_mining.dmi'
	icon_state = "seolite_helm"
	item_state = "seolite_helm_worn"
	item_icons = list(slot_head_str = 'icons/map_project/port/seolite_mining.dmi', slot_l_hand_str = 'icons/map_project/port/seolite_mining.dmi', slot_r_hand_str = 'icons/map_project/port/seolite_mining.dmi')
	item_state_slots = list(slot_l_hand_str = "seolite_helm_worn_l", slot_r_hand_str = "seolite_helm_worn_r")

/obj/item/clothing/suit/space/void/engineering/salvage/seolite
	name = "Seolite protective suit"
	desc = "Overlapping bronze plates cover a heavy pressure suit. A green crystal sits in the breastplate."
	icon = 'icons/map_project/port/seolite_mining.dmi'
	icon_state = "seolite_suit"
	item_state = "seolite_suit_worn"
	item_icons = list(slot_wear_suit_str = 'icons/map_project/port/seolite_mining.dmi', slot_l_hand_str = 'icons/map_project/port/seolite_mining.dmi', slot_r_hand_str = 'icons/map_project/port/seolite_mining.dmi')
	item_state_slots = list(slot_l_hand_str = "seolite_suit_worn_l", slot_r_hand_str = "seolite_suit_worn_r")

/obj/structure/closet/crate/warhammer/mining/groomlake
	name = "ore cart"
	desc = "The flanges on its wheels have worn down to thin ridges."

/obj/landmark/groomlake_escapee
	name = "Groomlake broodling"
	icon = 'icons/effects/crayondecal.dmi'
	icon_state = "b"
	var/spawn_type = /mob/living/simple_animal/hostile/daemon/zygote

/obj/landmark/groomlake_escapee/worm
	name = "Groomlake worm"
	icon_state = "w"
	spawn_type = /mob/living/simple_animal/hostile/daemon/zygote/worm

/datum/map_template/groomlake/proc/place_escapees(list/atoms)
	var/list/sites = list()
	for(var/obj/landmark/groomlake_escapee/marker in atoms)
		var/turf/T = get_turf(marker)
		if(T && !T.contains_dense_objects() && !(locate(/mob/living) in T))
			sites[T] = marker.spawn_type
		qdel(marker)

	var/list/occupied = list()
	var/limit = rand(4, 6)
	for(var/turf/site in shuffle(sites))
		var/clear = TRUE
		for(var/turf/other in occupied)
			if(get_dist(site, other) < 18)
				clear = FALSE
				break
		if(!clear)
			continue
		var/path = sites[site]
		var/mob/living/simple_animal/hostile/daemon/D = new path(site)
		D.ai_holder.wander = FALSE
		D.ai_holder.shot_hearing = 0
		D.ai_holder.run_hearing = 0
		occupied += site
		if(length(occupied) >= limit)
			break

/obj/structure/hivedecor/groomlake/watch_statue
	name = "old statue"
	desc = "A hooded figure with folded wings. A fine seam runs down the middle of the plinth."
	icon = 'icons/obj/64x64.dmi'
	icon_state = "statue"
	color = "#b7b2ab"
	pixel_x = -15

/datum/groomlake_watch
	var/list/pods = list()
	var/triggered = FALSE

/datum/groomlake_watch/New(list/atoms)
	..()
	// The machines are below street level. Breaking the stone cover leaves the pod intact.
	for(var/obj/structure/hivedecor/groomlake/watch_statue/statue in atoms)
		pods += get_turf(statue)
	for(var/obj/structure/living_flesh/vat/V in atoms)
		if(V.basin && !V.basin.first_attack)
			V.basin.first_attack = new Callback(src, PROC_REF(alert_watch))

/datum/groomlake_watch/proc/alert_watch()
	if(triggered || !length(pods))
		return
	triggered = TRUE
	addtimer(new Callback(src, PROC_REF(quake)), rand(60, 180) SECONDS)

/datum/groomlake_watch/proc/quake()
	var/turf/origin = pods[1]
	for(var/mob/living/L as anything in GLOB.living_players)
		var/turf/T = get_turf(L)
		if(!T || T.z != origin.z || !L.client)
			continue
		L.playsound_local(T, 'sound/effects/explosionfar.ogg', 65, FALSE, 29000)
		to_chat(L, SPAN_WARNING("A deep rumble rises from beneath the floor. The ground heaves."))
		shake_camera(L, 18, 1)
	addtimer(new Callback(src, PROC_REF(deploy)), 2 SECONDS)

/datum/groomlake_watch/proc/deploy()
	var/datum/ai_hordes/hordes = new
	var/remaining = horde_spawn_count(3)
	for(var/turf/site in shuffle(pods))
		var/obj/structure/hivedecor/groomlake/watch_statue/S = locate() in site
		if(S)
			S.visible_message(SPAN_DANGER("The plinth splits and \the [S] sinks into the street!"))
			qdel(S)
		var/turf/exit = site
		if(exit.contains_dense_objects() || (locate(/mob/living) in exit))
			exit = null
			for(var/d in GLOB.cardinal)
				var/turf/T = get_step(site, d)
				if(T && !T.contains_dense_objects() && !(locate(/mob/living) in T))
					exit = T
					break
		if(!exit)
			continue
		var/mob/living/simple_animal/hostile/hivebot/range/groomlake/M = new(exit)
		hordes.join(M.ai_holder, "Groomlake")
		M.creature_call()
		if(--remaining <= 0)
			break
	pods.Cut()

/mob/living/simple_animal/hostile/hivebot/range/groomlake
	name = "machine horror"
	desc = "A blunt iron head sits low between the shoulders. Thick cables feed a plasma gun in place of its right hand."
	icon = 'icons/map_project/port/groomlake_watch.dmi'
	icon_state = "watch"
	icon_living = "watch"
	icon_dead = "watch_dead"
	faction = "Groomlake"
	health = 475
	maxhealth = 475
	skillset = /datum/skillset/combat_animal/heavy_machine
	can_bleed = FALSE
	melee_attack_delay = 6
	natural_weapon = /obj/item/natural_weapon/groomlake_fist
	attack_sound = 'sound/voice/critters/borg_spot1.ogg'
	var/next_footfall = 0
	natural_armor = list(melee = ARMOR_MELEE_CARAPACE, bullet = ARMOR_BALLISTIC_CARAPACE, laser = ARMOR_LASER_CARAPACE)
	projectiletype = /obj/item/projectile/energy/ion/plasma
	base_attack_cooldown = 4 SECONDS
	say_list_type = /datum/say_list
	ai_holder = /datum/ai_holder/simple_animal/ranged/groomlake

/mob/living/simple_animal/hostile/hivebot/range/groomlake/configure_projectile(obj/item/projectile/P)
	..()
	P.fire_sound = 'sound/warhammer/gunshot/imperial_plasma.ogg'

/datum/ai_holder/simple_animal/ranged/groomlake
	aggression_range = 7
	wander = FALSE
	cooperative = TRUE
	intelligence_level = AI_SMART
	lose_target_timeout = 30 SECONDS
	conserve_ammo = TRUE
	violent_breakthrough = TRUE
	shot_hearing = 14
	run_hearing = 0
	pursue_warning = TRUE
	threaten_delay = 2 SECONDS

/obj/item/natural_weapon/groomlake_fist
	name = "iron fist"
	force = 42
	armor_penetration = 18
	attack_cooldown = 2 SECONDS
	attack_verb = list("crushed", "hammered")

/mob/living/simple_animal/hostile/hivebot/range/groomlake/Move()
	var/turf/from = loc
	. = ..()
	if(. && from != loc && !stat && world.time >= next_footfall)
		next_footfall = world.time + 5
		playsound(src, 'sound/mecha/mechstep01.ogg', 48, TRUE)

/mob/living/simple_animal/hostile/hivebot/range/groomlake/creature_call()
	if(world.time < next_creature_call)
		return
	next_creature_call = world.time + 7 SECONDS
	playsound(src, pick(attack_sound, 'sound/voice/critters/borg_spot2.ogg'), 50, FALSE, frequency = 32000)

/mob/living/simple_animal/hostile/hivebot/range/groomlake/death()
	if(stat == DEAD || QDELETED(src))
		return
	var/turf/site = get_turf(src)
	if(site)
		new /obj/item/rnd/illegal8(site)
		new /obj/structure/hivedecor/groomlake/derelict/bank/watch_wreck(site)
	return ..()

/obj/structure/hivedecor/groomlake/derelict/bank/watch_wreck
	name = "machine horror wreck"
	desc = "The chest plating has split along the seam. A bundle of silver wires hangs from the opening."
	icon = 'icons/map_project/port/groomlake_watch.dmi'
	icon_state = "watch_dead"
	density = FALSE

/datum/ai_holder/simple_animal/ranged/groomlake/try_sidestep(atom/A)
	if(!hordes || target != A || !isliving(A) || busy || world.time < next_sidestep || get_dist(holder, A) <= 1)
		return ..()
	// Split firing lanes when two machines are pressing the same target.
	for(var/datum/ai_holder/ally as anything in hordes.members)
		if(ally == src || ally.target != A || !ally.holder || ally.holder.z != holder.z)
			continue
		var/direction = get_dir(holder, A)
		var/angle = (direction in GLOB.cornerdirs) ? 45 : 90
		var/turf/best
		var/gap = get_dist(holder, ally.holder)
		for(var/side in list(angle, -angle))
			var/turf/T = get_step(holder, turn(direction, side))
			if(!T || get_dist(T, ally.holder) <= gap || get_dist(T, A) > get_dist(holder, A) || is_blocked_turf(T) || (locate(/mob/living) in T))
				continue
			best = T
			gap = get_dist(T, ally.holder)
		if(best && holder.IMove(best) == MOVEMENT_SUCCESSFUL)
			next_sidestep = world.time + 3 SECONDS
			holder.face_atom(A)
			return TRUE
	return ..()

/datum/ai_holder/simple_animal/ranged/groomlake/destroy_surroundings(direction, violent = FALSE)
	var/turf/T = direction ? get_step(holder, direction) : get_turf(holder)
	if(!T || !holder.Adjacent(T))
		return FALSE
	for(var/obj/machinery/door/D in T)
		if(!D.density)
			continue
		if(!istype(D, /obj/machinery/door/unpowered) && D.type != /obj/machinery/door/airlock/warhammer/groomlake && D.type != /obj/machinery/door/airlock/warhammer/groomlake/entry && D.type != /obj/machinery/door/airlock/warhammer/groomlake/glass)
			return FALSE
		if(!violent && !D.operating && D.can_open(TRUE))
			D.open(TRUE)
			return TRUE
		return FALSE
	return ..()
