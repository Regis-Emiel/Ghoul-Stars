/datum/map_template/ruin/exoplanet/zygote_personnel
	name = "Zygote personnel hab"
	id = "zygote_personnel"
	description = "A prefabricated bunk room and mess with a short EVA lock."
	suffixes = list("zygote/personnel.dmm")
	template_flags = TEMPLATE_FLAG_CLEAR_CONTENTS | TEMPLATE_FLAG_NO_RUINS | TEMPLATE_FLAG_RUIN_STARTS_DISALLOWED
	ruin_tags = RUIN_HUMAN | RUIN_HABITAT

/turf/simulated/wall/warhammer/zygote/personnel
	desc = "A ribbed metal panel with a red stripe down the middle."
	icon = 'icons/map_project/port/zygote_personnel.dmi'

/obj/structure/bed/warhammer/zygote
	name = "crew bunk"
	desc = "A narrow steel berth with a recessed reading light above the pillow."
	icon = 'icons/map_project/port/zygote_personnel.dmi'
	icon_state = "bunk"

/obj/structure/closet/crate/warhammer/zygote
	name = "footlocker"
	desc = "A squat steel chest with a red band across the front."
	icon = 'icons/map_project/port/zygote_personnel.dmi'
	icon_state = "locker"
	icon_closed = "locker"
	icon_opened = "locker_open"
	storage_capacity = MOB_MEDIUM

/obj/structure/zygote_fixture/mess
	name = "counter panel"
	icon = 'icons/map_project/port/zygote_personnel.dmi'
	icon_state = "front"
	layer = ABOVE_OBJ_LAYER
	mouse_opacity = 0

/obj/structure/zygote_fixture/mess/shelf
	name = "crockery shelf"
	icon_state = "shelf"
	pixel_y = 32

/obj/structure/zygote_fixture/mess/board
	name = "noticeboard"
	icon_state = "board"
	pixel_y = 32

/obj/structure/zygote_fixture/lamp/personnel
	icon = 'icons/map_project/port/zygote_personnel.dmi'
	icon_state = "warm"
	pixel_y = 14
	light_color = "#FFE6BB"
