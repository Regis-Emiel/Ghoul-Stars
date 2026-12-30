/datum/map_template/ruin/exoplanet/oasis
	name = "oasis 1"
	id = "oasis1"
	description = "A tiny patch of life in a vast desert."
	suffixes = list("oasis/oasis.dmm")
	spawn_cost = 1
	template_flags = TEMPLATE_FLAG_NO_RUINS
	ruin_tags = RUIN_NATURAL|RUIN_WATER

/datum/map_template/ruin/exoplanet/oasis/oasis2
	name = "oasis 2"
	id = "oasis2"
	suffixes = list("oasis/oasis2.dmm")

/datum/map_template/ruin/exoplanet/oasis/oasis3
	name = "oasis 3"
	id = "oasis3"
	suffixes = list("oasis/oasis3.dmm")

/datum/map_template/ruin/exoplanet/oasis/shrine
	name = "battle shrine"
	id = "battleshrine"
	description = "A field shrine stands behind a broken ring of sandbags."
	template_flags = TEMPLATE_FLAG_CLEAR_CONTENTS | TEMPLATE_FLAG_NO_RUINS
	ruin_tags = RUIN_HUMAN | RUIN_WRECK
	suffixes = list("oasis/shrine.dmm")

// Wait until the template has cleared both tiles of the statue.
/obj/spawner/simple/battle_shrine
	name = "battle shrine"
	to_spawn = /obj/structure/statue/guardshrine/battle

/obj/structure/statue/guardshrine/battle
	name = "\improper Shrine of the Emperor's Mercy"
	desc = "The names of the fallen are cut into the plinth. The last line is unfinished."
