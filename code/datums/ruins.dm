/datum/map_template/ruin
	//name = "A Chest of Doubloons"
	name = null
	var/description = "In the middle of a clearing in the rockface, there's a chest filled with gold coins with Spanish engravings. \
	How is there a wooden container filled with 18th century coinage in the middle of a lavawracked hellscape? \
	It is clearly a mystery."

	var/spawn_weight = 2
	/// Event dungeons opt in by labelling their surface entrance.
	var/handcrafted_dungeon
	var/spawn_cost = 1
	/// Joinable archetype whose job slots are budgeted when this template is enabled.
	var/playable_archetype

	var/prefix = null
	var/suffixes = null
	template_flags = 0 // No duplicates by default

	// Only away sites support forcing or unlocking additional ruins.
	var/list/force_ruins // Listed ruins are always spawned unless disallowed by flags.
	var/list/allow_ruins // Listed ruins are added to the set of available spawns.
	var/list/ban_ruins   // Listed ruins are removed from the set of available spawns. Beats allowed.

/datum/map_template/ruin/proc/conflicts_with_sites(list/site_types)
	for(var/banned_type in ban_ruins)
		if(banned_type in site_types)
			return TRUE
	return FALSE

/datum/map_template/ruin/New()
	if (suffixes)
		mappaths = list()
		for (var/suffix in suffixes)
			mappaths += (prefix + suffix)

	..()
