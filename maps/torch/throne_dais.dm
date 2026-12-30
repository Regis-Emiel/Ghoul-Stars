// A turf hit also calls bullet_act on every object standing on it.
/obj/structure/railing/mapped/wood/dais/bullet_act(obj/item/projectile/P, def_zone)
	if(P.spell_projectile)
		return ..()
	return PROJECTILE_CONTINUE

/obj/structure/bed/chair/warhammer/throne/giant/dais/bullet_act(obj/item/projectile/P, def_zone)
	if(P.spell_projectile)
		return ..()
	return PROJECTILE_CONTINUE

/obj/structure/hivedecor/skulls/dais/bullet_act(obj/item/projectile/P, def_zone)
	if(P.spell_projectile)
		return ..()
	return PROJECTILE_CONTINUE

/obj/structure/hivedecor/statue2/dais/bullet_act(obj/item/projectile/P, def_zone)
	if(P.spell_projectile)
		return ..()
	return PROJECTILE_CONTINUE

/obj/structure/sign/banner_count/flag/dais/bullet_act(obj/item/projectile/P, def_zone)
	if(P.spell_projectile)
		return ..()
	return PROJECTILE_CONTINUE

/obj/structure/table/warhammer/big_wood_table/dais/bullet_act(obj/item/projectile/P, def_zone)
	if(P.spell_projectile)
		return ..()
	return PROJECTILE_CONTINUE

/obj/item/pyre/self_lit/church/dais/bullet_act(obj/item/projectile/P, def_zone)
	if(P.spell_projectile)
		return ..()
	return PROJECTILE_CONTINUE

/obj/structure/table/warhammer/big_wood_table/dais/check_cover(obj/item/projectile/P, turf/from)
	return P.spell_projectile ? ..() : TRUE

/obj/structure/sign/banner_count/flag/dais/stair
	name = "Stairway"
	desc = "Steps leading up to the throne."
	icon = 'icons/obj/structures/stairs.dmi'
	icon_state = "above"
	dir = NORTH
	layer = 2
	color = "#4c535b"
	health_max = 1500
