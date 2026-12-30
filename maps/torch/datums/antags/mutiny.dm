/datum/antagonist/revolutionary
	role_text = "Head Mutineer"
	role_text_plural = "Mutineers"

	faction_welcome = "That's it; you're done taking this crap. Obey all instructions from the leaders of the mutiny, and ensure the mutiny succeeds."
	welcome_text = "You've been out here for what feels like an eternity. The time spent in space has worn away at your conscience, and \
					you won't let yourself be canned up like a sardine for even one more jump. Take control of your situation and use The Dauntless for your own ends, or \
					even just to return home."

	victory_text = "The Dauntless has fallen to the mutiny, and its future is now in question."
	loss_text = "The attempted mutiny has failed, but the crew questions what happens now."

	//Inround revs.
	faction_role_text = "Mutineer"
	faction_descriptor = "Mutiny"

	faction = "mutiny"


/datum/antagonist/loyalists


	victory_text = "The Dauntless is free of the mutineers, although the cost has yet to be discovered in full."
	loss_text = "The mutineers have won; The Dauntless will never be the same."


/datum/antagonist/loyalists/Initialize()
	..()
	welcome_text = "The Dauntless has been on this mission for some time, and there is still much to accomplish. \
					However, whispers abound about malcontents, saboteurs and mutineers - the very ship faces threats from within!\
					To protect your way of life, those who would change it must be pacified or eliminated, and those that remain \
					must know not to intrude on your status."
	faction_welcome = "Defend your own authority and that of your leaders; eliminate any threats."
	faction_descriptor = "[GLOB.using_map.company_name]"
