/obj/item/screwdriver
	floor_pickup_sound = 'sound/items/handle/screwdriver_pickup.ogg'
	floor_drop_sound = 'sound/items/handle/screwdriver_drop.ogg'
	name = "screwdriver"
	desc = "Your archetypal flathead screwdriver, with a nice, heavy polymer handle."
	icon = 'icons/obj/tools/screwdriver.dmi'
	icon_state = "screwdriver_preview"
	item_state = "screwdriver"
	obj_flags = OBJ_FLAG_CONDUCTIBLE
	slot_flags = SLOT_BELT | SLOT_EARS
	force = 9
	w_class = ITEM_SIZE_TINY
	throwforce = 5.0
	throw_speed = 3
	throw_range = 5
	matter = list(MATERIAL_STEEL = 75)
	center_of_mass = "x=16;y=7"
	attack_verb = list("stabbed")
	lock_picking_level = 5
	sharp = TRUE
	item_flags = ITEM_FLAG_CAN_HIDE_IN_SHOES

	var/build_from_parts = TRUE
	var/valid_colours = list("#bf433c", "#557faa", "#764a77", "#92633a", "#457747", "#548c8c", "#b6a23c", "#437359", "#845eaa", COLOR_GRAY80, COLOR_GRAY20)

/obj/item/screwdriver/Initialize()
	if(build_from_parts)
		icon_state = "screwdriver_handle"
		color = pick(valid_colours)
		AddOverlays(overlay_image(icon, "screwdriver_hardware", flags=RESET_COLOR))
	if (!pixel_y && prob(75))
		src.pixel_y = rand(0, 16)
	. = ..()
