GLOBAL_DATUM_INIT(wizards, /datum/antagonist/wizard, new)

/datum/antagonist/wizard
	id = MODE_WIZARD
	role_text = ANTAG_WIZARD
	role_text_plural = ANTAG_WIZARD + "s"
	landmark_id = "wizard"
	flags = 0
	hard_cap = 0
	hard_cap_round = 0

// Legacy spell checks still refer to GLOB.wizards.
/datum/antagonist/wizard/can_become_antag_detailed(datum/mind/player, ignore_role)
	return "The Wizard role is retired."

//To batch-remove wizard spells. Linked to mind.dm.
/mob/proc/spellremove()
	if(!mind || !mind.learned_spells)
		return
	for(var/spell/spell_to_remove in mind.learned_spells)
		remove_spell(spell_to_remove)

/obj/item/clothing/var/wizard_garb = FALSE

// Does this clothing slot count as wizard garb? (Combines a few checks)
/proc/is_wiz_garb(obj/item/clothing/C)
	return istype(C) && C.wizard_garb

/*Checks if the wizard is wearing the proper attire.
Made a proc so this is not repeated 14 (or more) times.*/
/mob/proc/wearing_wiz_garb()
	to_chat(src, "Silly creature, you're not a human. Only humans can cast this spell.")
	return 0

// Humans can wear clothes.
/mob/living/carbon/human/wearing_wiz_garb()
	if(!is_wiz_garb(src.wear_suit) && (!src.species.hud || (slot_wear_suit in src.species.hud.equip_slots)))
		to_chat(src, SPAN_WARNING("I don't feel strong enough without my robe."))
		return 0
	if(!is_wiz_garb(src.shoes) && (!species.hud || (slot_shoes in src.species.hud.equip_slots)))
		to_chat(src, SPAN_WARNING("I don't feel strong enough without my sandals."))
		return 0
	if(!is_wiz_garb(src.head) && (!species.hud || (slot_head in src.species.hud.equip_slots)))
		to_chat(src, SPAN_WARNING("I don't feel strong enough without my hat."))
		return 0
	return 1
