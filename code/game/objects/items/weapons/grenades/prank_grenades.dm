/obj/item/grenade/fake
	icon_state = "frggrenade"


/obj/item/grenade/fake/detonate(mob/living/user)
	playsound(loc, get_sfx("explosion"), 50, 1, 30)
	active = FALSE
