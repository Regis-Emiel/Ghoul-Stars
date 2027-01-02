/datum/build_mode/turret
	name = "Field sentry"
	icon_state = "buildmode15"

/datum/build_mode/turret/Help()
	to_chat(user, SPAN_NOTICE("Left click to place a safe Kantrael sentry. Right click to remove it."))

/datum/build_mode/turret/OnClick(atom/object, list/pa)
	if(istype(object, /obj/machinery/field_turret/emplacement))
		if(pa["right"])
			qdel(object)
		return
	var/turf/site = get_turf(object)
	if(pa["left"] && site && !(locate(/obj/machinery/field_turret/emplacement) in site))
		var/obj/machinery/field_turret/emplacement/S = new(site)
		S.disarm()
