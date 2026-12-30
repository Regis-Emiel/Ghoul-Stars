/obj/item/device/scanner/xenobio
	name = "xenolife scanner"
	desc = "Multipurpose organic life scanner. With spectral breath analyzer you can find out what snacks Ian had! Or what gasses alien life breathes."
	icon = 'icons/obj/tools/xenolife_scanner.dmi'
	icon_state = "xenobio"
	item_state = "analyzer"
	scan_sound = 'sound/effects/scanbeep.ogg'
	printout_color = "#f3e6ff"
	origin_tech = list(TECH_MAGNET = 1, TECH_BIO = 1)

	var/list/valid_targets = list(
		/mob/living/carbon/human,
		/mob/living/simple_animal,
	)

/obj/item/device/scanner/xenobio/is_valid_scan_target(atom/O)
	if(is_type_in_list(O, valid_targets))
		return TRUE
	if(istype(O, /obj/machinery/stasis_cage))
		var/obj/machinery/stasis_cage/cagie = O
		return !!cagie.contained
	return FALSE

/obj/item/device/scanner/xenobio/scan(mob/O, mob/user)
	scan_title = O.name
	scan_data = xenobio_scan_results(O)
	user.show_message(SPAN_NOTICE(scan_data))

/proc/list_gases(gases)
	RETURN_TYPE(/list)
	. = list()
	for(var/g in gases)
		. += "[gas_data.name[g]] ([gases[g]]%)"
	return english_list(.)

/proc/xenobio_scan_results(mob/target)
	. = list()
	if(istype(target, /obj/machinery/stasis_cage))
		var/obj/machinery/stasis_cage/cagie = target
		target = cagie.contained
	if(istype(target, /mob/living/carbon/human))
		var/mob/living/carbon/human/H = target
		. += "Data for [H]:"
		. += "Species:\t[H.species]"
		if(H.species.breath_type)
			. += "Breathes:\t[gas_data.name[H.species.breath_type]]"
		if(H.species.exhale_type)
			. += "Exhales:\t[gas_data.name[H.species.exhale_type]]"
		. += "Known toxins:\t[english_list(H.species.poison_types)]"
		. += "Temperature comfort zone:\t[H.species.cold_discomfort_level] K to [H.species.heat_discomfort_level] K"
		. += "Pressure comfort zone:\t[H.species.warning_low_pressure] kPa to [H.species.warning_high_pressure] kPa"
	else if(istype(target, /mob/living/simple_animal))
		var/mob/living/simple_animal/A = target
		. += "Data for [A]:"
		. += "Species:\t[initial(A.name)]"
		if(A.min_gas)
			. += "Breathes:\t[list_gases(A.min_gas)]"
		if(A.max_gas)
			. += "Known toxins:\t[list_gases(A.max_gas)]"
		if(A.minbodytemp && A.maxbodytemp)
			. += "Temperature comfort zone:\t[A.minbodytemp] K to [A.maxbodytemp] K"
		var/area/map = locate(/area/overmap)
		for(var/obj/overmap/visitable/sector/exoplanet/P in map)
			if((A in P.animals) || is_type_in_list(A, P.repopulate_types))
				. += "New xenofauna species discovered!"
				break
	else
		. += "Incompatible life form, analysis failed."

	. = jointext(., "<br>")
