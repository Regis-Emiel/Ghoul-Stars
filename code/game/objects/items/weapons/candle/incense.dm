/obj/item/flame/candle/scented/incense
	name = "incense cone"
	desc = "An incense cone. It produces fragrant smoke when burned."
	icon = 'icons/obj/candle.dmi'
	icon_state = "incense1"

	available_colours = null
	icon_set = "incense"
	candle_range = 1

	scent_types = list(/singleton/scent_type/rose,
					   /singleton/scent_type/citrus,
					   /singleton/scent_type/sage,
					   /singleton/scent_type/frankincense,
					   /singleton/scent_type/mint,
					   /singleton/scent_type/champa,
					   /singleton/scent_type/lavender,
					   /singleton/scent_type/sandalwood)

/obj/item/flame/candle/scented/incense/Initialize()
	burn_time = rand(30 MINUTES, 43 MINUTES)
	. = ..()
	consecrate()

/obj/item/storage/candle_box/incense
	name = "incense box"
	desc = "A pack of holy incense cones, in a variety of scents."
	icon_state = "incensebox"
	max_storage_space = 9

	startswith = list(/obj/item/flame/candle/scented/incense = 13)

#include "censer.dm"
#include "relics.dm"
#include "sanctification.dm"
