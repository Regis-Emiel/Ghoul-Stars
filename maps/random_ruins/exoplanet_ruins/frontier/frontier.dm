// Let the loader clear the entire footprint before placing wide statues.
/obj/spawner/simple/frontier_fountain
	name = "market fountain"
	to_spawn = /obj/structure/statue/fountain/market

/obj/structure/statue/fountain/market
	desc = "Coins glint beneath a skin of mineral deposits. The lower bowl is dry."

/obj/spawner/simple/frontier_aquila
	name = "ossuary altar"
	to_spawn = /obj/structure/statue/aquilla

/datum/map_template/ruin/exoplanet/lazaret
	name = "Ashfall lazaret"
	id = "frontier_lazaret"
	description = "A field hospital with an abandoned isolation ward."
	suffixes = list("frontier/surface/lazaret.dmm")
	spawn_cost = 1
	template_flags = TEMPLATE_FLAG_CLEAR_CONTENTS | TEMPLATE_FLAG_NO_RUINS
	ruin_tags = RUIN_HUMAN | RUIN_HABITAT

/datum/map_template/ruin/exoplanet/relay
	name = "Broken xenovox relay"
	id = "frontier_relay"
	description = "A split transmitter ring surrounds a damaged alien tower."
	suffixes = list("frontier/surface/relay.dmm")
	spawn_cost = 1
	template_flags = TEMPLATE_FLAG_CLEAR_CONTENTS | TEMPLATE_FLAG_NO_RUINS
	ruin_tags = RUIN_ALIEN | RUIN_WRECK

/datum/map_template/ruin/exoplanet/mint
	name = "Clandestine tithe mint"
	id = "frontier_mint"
	description = "A forge and a pair of presses occupy a breached counting house."
	suffixes = list("frontier/surface/mint.dmm")
	spawn_cost = 1
	template_flags = TEMPLATE_FLAG_CLEAR_CONTENTS | TEMPLATE_FLAG_NO_RUINS
	ruin_tags = RUIN_HUMAN | RUIN_HABITAT

/datum/map_template/ruin/exoplanet/assay
	name = "Prospectors' assay camp"
	id = "frontier_assay"
	description = "Sample racks and a torn perimeter mark an abandoned dig."
	suffixes = list("frontier/surface/assay.dmm")
	spawn_cost = 1
	template_flags = TEMPLATE_FLAG_CLEAR_CONTENTS | TEMPLATE_FLAG_NO_RUINS
	ruin_tags = RUIN_HUMAN | RUIN_WRECK

/datum/map_template/ruin/exoplanet/ossuary
	name = "Ossuary of the Twins"
	id = "frontier_ossuary"
	description = "A processional aisle divides a silk-choked crypt from a small vestry."
	suffixes = list("frontier/surface/ossuary.dmm")
	spawn_cost = 1
	template_flags = TEMPLATE_FLAG_CLEAR_CONTENTS | TEMPLATE_FLAG_NO_RUINS
	ruin_tags = RUIN_HUMAN | RUIN_HABITAT

/datum/map_template/ruin/exoplanet/market
	name = "Pilgrims' Exchange"
	id = "frontier_market"
	description = "Shuttered stalls encircle a dry fountain and a pair of cloth counters."
	suffixes = list("frontier/surface/market.dmm")
	spawn_cost = 1
	template_flags = TEMPLATE_FLAG_CLEAR_CONTENTS | TEMPLATE_FLAG_NO_RUINS
	ruin_tags = RUIN_HUMAN | RUIN_HABITAT

/datum/map_template/ruin/exoplanet/waterworks
	name = "Sump Nine"
	id = "frontier_waterworks"
	description = "A cracked intake and a bank of settling tanks straddle a raised service walk."
	suffixes = list("frontier/surface/waterworks.dmm")
	spawn_cost = 1
	template_flags = TEMPLATE_FLAG_CLEAR_CONTENTS | TEMPLATE_FLAG_NO_RUINS
	ruin_tags = RUIN_HUMAN | RUIN_WRECK

/datum/map_template/ruin/exoplanet/toll
	name = "The Last Toll"
	id = "frontier_toll"
	description = "An abandoned customs post flanks a road blocked by ore carts and barricades."
	suffixes = list("frontier/surface/toll.dmm")
	spawn_cost = 1
	template_flags = TEMPLATE_FLAG_CLEAR_CONTENTS | TEMPLATE_FLAG_NO_RUINS
	ruin_tags = RUIN_HUMAN | RUIN_WRECK

#include "groomlake\groomlake.dm"
#include "monasterium\monasterium.dm"
