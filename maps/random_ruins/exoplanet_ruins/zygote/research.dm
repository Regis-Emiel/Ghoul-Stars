/datum/map_template/ruin/exoplanet/zygote_research
	name = "Zygote research hab"
	id = "zygote_research"
	description = "A field laboratory with a screened specimen room."
	suffixes = list("zygote/research.dmm")
	template_flags = TEMPLATE_FLAG_CLEAR_CONTENTS | TEMPLATE_FLAG_NO_RUINS | TEMPLATE_FLAG_RUIN_STARTS_DISALLOWED
	ruin_tags = RUIN_HUMAN | RUIN_HABITAT

/datum/map_template/ruin/exoplanet/zygote_site
	name = "Zygote snow camp"
	id = "zygote_site"
	description = "Three prefabricated survey domes stand in the snow."
	suffixes = list("zygote/site.dmm")
	template_flags = TEMPLATE_FLAG_NO_RUINS
	ruin_tags = RUIN_HUMAN | RUIN_HABITAT
	spawn_cost = 3

/datum/map_template/ruin/exoplanet/zygote_site/can_place_at(turf/center, allowed_area)
	return istype(get_area(center), /area/exoplanet/snow) && ..()

/area/map_template/zygote_lab
	name = "Survey laboratory"
	icon_state = "research"

/obj/machinery/computer/rdconsole/zygote
	req_access = list()

/obj/machinery/computer/rdconsole/zygote/Initialize()
	. = ..()
	for(var/datum/tech/T in files.known_tech)
		switch(T.id)
			if(TECH_BIO)
				T.level = 3
			if(TECH_MATERIAL)
				T.level = 5
			if(TECH_DATA)
				T.level = 6
	files.RefreshResearch()

/obj/machinery/chemical_dispenser/zygote/New()
	..()
	biofuel = 240

/obj/structure/curtain/medical/zygote
	name = "isolation flaps"
	desc = "Heavy plastic flaps hang in overlapping folds from the ceiling rail."
	anchored = TRUE
	alpha = 255
