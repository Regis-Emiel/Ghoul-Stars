/obj/item/projectile/bullet/nullglass
	name = "nullglass bullet"
	damage = 36
	armor_penetration = 25
	distance_falloff = 2
	damage_flags = DAMAGE_FLAG_BULLET | DAMAGE_FLAG_SHARP | DAMAGE_FLAG_BYPASS_PSI
	shrapnel_type = /obj/item/material/shard/nullglass

/obj/item/projectile/bullet/nullglass/disrupts_psionics()
	return src

/obj/item/ammo_casing/magnum/nullglass
	desc = "A revolver bullet casing with a nullglass coating."
	projectile_type = /obj/item/projectile/bullet/nullglass

/obj/item/ammo_casing/magnum/nullglass/disrupts_psionics()
	return src

/obj/item/ammo_magazine/speedloader/revolver/nullglass
	ammo_type = /obj/item/ammo_casing/magnum/nullglass
