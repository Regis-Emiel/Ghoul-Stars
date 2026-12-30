/mob/living/carbon/human/Login()
	QDEL_NULL(disconnected_slot)
	enable_recognition()
	..()
	update_hud()
	chimera_coma?.focus_client()
	if(species) species.handle_login_special(src)
	return
