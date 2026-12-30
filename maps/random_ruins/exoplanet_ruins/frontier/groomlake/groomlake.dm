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
		for(var/obj/landmark/needlewort/site in atoms)
			site.entrance = entrance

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
