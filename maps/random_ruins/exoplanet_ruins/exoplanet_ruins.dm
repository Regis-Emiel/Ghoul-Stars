// Hey! Listen! Update \config\exoplanet_ruin_blacklist.txt with your new ruins!

/datum/map_template/ruin/exoplanet
	prefix = "maps/random_ruins/exoplanet_ruins/"
	var/list/ruin_tags

#include "caves/caves.dm"
#include "fieldworks/fieldworks.dm"
#include "zygote/zygote.dm"

// Loose finds use one roll. Larger stores use the shared frontier caches.
/obj/random/loot/planet_sidearm
	spawn_nothing_percentage = 75
	name = "Frontier sidearm and reload"
	icon_state = "sidearm"

/obj/random/loot/planet_sidearm/spawn_choices()
	return list(
		/obj/spawner/simple/stubpistol = 4,
		/obj/spawner/simple/imperialrevolver = 3,
		/obj/spawner/simple/grimlaspistol = 3
	)

/obj/random/loot/planet_parts
	spawn_nothing_percentage = 55
	name = "Salvaged machine part"
	icon_state = "randomsupply"

/obj/random/loot/planet_parts/spawn_choices()
	return list(
		/obj/item/stock_parts/capacitor = 4,
		/obj/item/stock_parts/manipulator = 4,
		/obj/item/stock_parts/scanning_module = 3,
		/obj/item/cell/device/standard = 3,
		/obj/item/stack/cable_coil = 3,
		/obj/item/stock_parts/matter_bin/adv = 1,
		/obj/item/stack/nanopaste = 1
	)

/obj/random/loot/planet_lab
	spawn_nothing_percentage = 55
	name = "Laboratory supplies"
	icon_state = "randomsupply"

/obj/random/loot/planet_lab/spawn_choices()
	return list(
		/obj/item/reagent_containers/glass/beaker = 4,
		/obj/item/storage/box/syringes = 3,
		/obj/item/reagent_containers/dropper = 2,
		/obj/item/stack/medical/bruise_pack = 3,
		/obj/item/storage/pill_bottle/dylovene = 2,
		/obj/item/device/scanner/reagent = 2,
		/obj/item/device/ano_scanner = 1
	)

/obj/random/loot/planet_scrap
	spawn_nothing_percentage = 70
	name = "Loose wreckage"
	icon_state = "randomsupply"

/obj/random/loot/planet_scrap/spawn_choices()
	return list(
		/obj/decal/cleanable/dirt = 6,
		/obj/item/material/shard/shrapnel/steel = 5,
		/obj/item/stock_parts/circuitboard/broken = 4,
		/obj/item/remains/robot = 3,
		/obj/item/inflatable/torn = 2,
		/obj/item/paper/crumpled = 2,
		/obj/item/stack/material/rods = 1,
		/obj/item/stack/material/steel = 1
	)
