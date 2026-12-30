/mob/proc/cultify()
	return

/mob/observer/ghost/cultify()
	if(invisibility || icon_state != "ghost")
		icon = 'icons/mob/mob.dmi'
		icon_state = "ghost"
		ClearOverlays()
		set_invisibility(0)
		to_chat(src, SPAN_CLASS("sinister", "Even as a non-corporal being, you can feel the Sovereign's presence altering you. You are now visible to everyone."))

/mob/living/cultify()
	if(iscultist(src) && client)
		var/mob/living/simple_animal/construct/harvester/C = new(get_turf(src))
		mind.transfer_to(C)
		to_chat(C, SPAN_CLASS("sinister", "Your tendrils can draw runes without a tome. You can see through walls and open doors."))
		dust()
	else if(client)
		var/mob/observer/ghost/G = (ghostize())
		G.icon = 'icons/mob/mob.dmi'
		G.icon_state = "ghost"
		G.ClearOverlays()
		G.set_invisibility(0)
		to_chat(G, SPAN_CLASS("sinister", "You feel relieved as what's left of your soul finally escapes its prison of flesh."))
	else
		dust()
