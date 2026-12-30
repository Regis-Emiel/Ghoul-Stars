/mob/living/death()
	warp_time_until = null
	fire_aura_serial++
	psi?.release_focus(/singleton/psionic_power/focused/astral_projection)
	psi?.clear_concentration()
	psi?.end_lightning()
	if(hiding)
		hiding = FALSE
	. = ..()
