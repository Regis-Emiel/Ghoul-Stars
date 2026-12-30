GLOBAL_DATUM_INIT(thralls, /datum/antagonist/thrall, new)

/datum/antagonist/thrall
	role_text = "Thrall"
	role_text_plural = "Thralls"
	welcome_text = "Your mind is no longer solely your own..."
	id = MODE_THRALL
	flags = ANTAG_IMPLANT_IMMUNE
	skill_setter = null

	var/list/thrall_controllers = list()

/datum/objective/thrall_obedience

/datum/antagonist/thrall/create_objectives(datum/mind/player)
	var/mob/living/controller = thrall_controllers["\ref[player]"]
	if(!controller)
		return // Someone is playing with buttons they shouldn't be.
	var/datum/objective/thrall_obedience/obey = new
	obey.owner = player
	obey.explanation_text = "Obey your master, [controller.real_name], in all things."
	player.objectives |= obey

/datum/antagonist/thrall/add_antagonist(datum/mind/player, ignore_role, do_not_equip, move_to_spawn, do_not_announce, preserve_appearance, mob/new_controller)
	if(!isliving(new_controller) || !isliving(player?.current) || !add_antagonist_mind(player, ignore_role))
		return FALSE
	thrall_controllers["\ref[player]"] = new_controller
	player.special_role = role_text
	create_antagonist(player, move_to_spawn, do_not_announce, preserve_appearance)
	return is_antagonist(player)

/datum/antagonist/thrall/remove_antagonist(datum/mind/player, show_message, implanted)
	. = ..()
	if(.)
		thrall_controllers -= "\ref[player]"
		for(var/datum/objective/thrall_obedience/obey in player.objectives)
			player.objectives -= obey
			qdel(obey)

/datum/antagonist/thrall/greet(datum/mind/player)
	. = ..()
	var/mob/living/controller = thrall_controllers["\ref[player]"]
	if(controller)
		to_chat(player.current, SPAN_DANGER("Your will has been subjugated by that of [controller.real_name]. Obey them in all things."))
