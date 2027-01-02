/obj/machinery/computer/shuttle_control/explore/tauscoutship
	name = "Tau control console"
	req_access = list(access_tauscoutship)
	shuttle_tag = "Tau Scout"

/obj/machinery/computer/shuttle_control/explore/tauscoutshuttle
	name = "Dawnray control console"
	req_access = list(access_tauscoutship)
	shuttle_tag = "Dawnray"

/obj/machinery/computer/shuttle_control/explore/tauscoutshuttle2
	name = "Tidefall control console"
	req_access = list(access_tauscoutship)
	shuttle_tag = "Tidefall"

/obj/overmap/visitable/ship/landable/tauscoutship
	name = "light Tau vessel"
	shuttle = "Tau Scout"
	multiz = 1
	icon_state = "ship"
	moving_state = "ship_moving"
	fore_dir = WEST
	color = "#ff00ff"
	vessel_mass = 1500
	vessel_size = SHIP_SIZE_SMALL
	initial_restricted_waypoints = list(
		"Dawnray" = list("nav_tauscoutsh_dock"),
		"Tidefall" = list("nav_tauscoutsh_dockX")
	)


/obj/overmap/visitable/ship/landable/tauscoutship/New()
	name = "Tau Scout Ship"
	..()

/obj/overmap/visitable/ship/landable/tauscoutshuttle
	name = "Dawnray"
	shuttle = "Dawnray"
	fore_dir = WEST
	color = "#880088"
	vessel_mass = 450
	vessel_size = SHIP_SIZE_TINY

/obj/overmap/visitable/ship/landable/tauscoutshuttle2
	name = "Tidefall"
	shuttle = "Tidefall"
	fore_dir = WEST
	color = "#880088"
	vessel_mass = 450
	vessel_size = SHIP_SIZE_TINY

/datum/shuttle/autodock/overmap/tauscoutship
	name = "Tau Scout"
	warmup_time = 5
	range = 1
	current_location = "nav_tauscout_start"
	shuttle_area = list(
		/area/ship/tauscoutship/command/bridge, /area/ship/tauscoutship/wings/port, /area/ship/tauscoutship/wings/starboard,
		/area/ship/tauscoutship/brig, /area/ship/tauscoutship/portcheckpoint, /area/ship/tauscoutship/forestorage,
		/area/ship/tauscoutship/externalwing/port, /area/ship/tauscoutship/externalwing/starboard, /area/ship/tauscoutship/corridor,
		/area/ship/tauscoutship/crew/quarters, /area/ship/tauscoutship/crew/medbay, /area/ship/tauscoutship/crew/labs,
		/area/ship/tauscoutship/maintenance/power, /area/ship/tauscoutship/hangar, /area/ship/tauscoutship/command/armory,
		/area/ship/tauscoutship/dock, /area/ship/tauscoutship/maintenance/atmos, /area/ship/tauscoutship/robotics,
		/area/ship/tauscoutship/crew/rec
	)
	defer_initialisation = TRUE
	knockdown = FALSE
	flags = SHUTTLE_FLAGS_PROCESS
	skill_needed = SKILL_TRAINED
	ceiling_type = /turf/simulated/floor/shuttle_ceiling/skrell

/obj/shuttle_landmark/tauscoutship/start
	name = "Uncharted Space"
	landmark_tag = "nav_tauscout_start"

/datum/shuttle/autodock/overmap/tauscoutshuttle
	name = "Dawnray"
	warmup_time = 5
	current_location = "nav_tauscoutsh_dock"
	range = 1
	shuttle_area = /area/ship/tauscoutshuttle
	defer_initialisation = TRUE
	flags = SHUTTLE_FLAGS_PROCESS
	skill_needed = SKILL_BASIC
	ceiling_type = /turf/simulated/floor/shuttle_ceiling/skrell
	mothershuttle = "Tau Scout"

/obj/shuttle_landmark/tauscoutshuttle/start
	name = "Dock"
	landmark_tag = "nav_tauscoutsh_dock"
	base_area = /area/ship/tauscoutship/hangar
	base_turf = /turf/simulated/floor/shuttle/black/scout
	movable_flags = MOVABLE_FLAG_EFFECTMOVE

/obj/shuttle_landmark/tauscout/dock
	parent_type = /obj/shuttle_landmark/dauntless_exterior
	name = "Tau Scout Docking Port"
	landmark_tag = "nav_tauscout_dock"

/obj/shuttle_landmark/tauscout/dock/clear_tile(turf/T)
	// The macrocannon deck forms part of the roof over the port airlock.
	if(T && T.z == z + 1 && istype(T.loc, /area/command/disperser))
		return (istype(T, /turf/simulated/wall) || istype(T, /turf/simulated/floor)) && !istype(T, get_base_turf_by_area(T)) && !istype(T, /turf/simulated/floor/shuttle_ceiling)
	return ..()

/obj/shuttle_landmark/tauscoutshuttle/altdock
	parent_type = /obj/shuttle_landmark/dauntless_exterior
	name = "Docking Port"
	landmark_tag = "nav_tauscoutsh_altdock"



/datum/shuttle/autodock/overmap/tauscoutshuttle2
	name = "Tidefall"
	warmup_time = 5
	current_location = "nav_tauscoutsh_dockX"
	range = 1
	shuttle_area = /area/ship/tauscoutshuttle2
	defer_initialisation = TRUE
	flags = SHUTTLE_FLAGS_PROCESS
	skill_needed = SKILL_BASIC
	ceiling_type = /turf/simulated/floor/shuttle_ceiling/skrell
	mothershuttle = "Tau Scout"

/obj/shuttle_landmark/tauscoutshuttle2/start
	name = "Dock"
	landmark_tag = "nav_tauscoutsh_dockX"
	base_area = /area/ship/tauscoutship/hangar
	base_turf = /turf/simulated/floor/shuttle/black/scout
	movable_flags = MOVABLE_FLAG_EFFECTMOVE

/turf/simulated/floor/shuttle_ceiling/skrell
	color = COLOR_SOL

/turf/simulated/floor/shuttle_ceiling/skrell/air
	initial_gas = list(GAS_OXYGEN = MOLES_O2STANDARD, GAS_NITROGEN = MOLES_N2STANDARD)
