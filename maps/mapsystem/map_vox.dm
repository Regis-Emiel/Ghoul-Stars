/datum/map_vox_group
	var/name
	var/list/levels
	var/external_vox_restricted = FALSE

/datum/map_vox_group/New(group_name, list/group_levels)
	name = group_name
	levels = group_levels.Copy()

/datum/map
	/// The main map's vox group. When unset, use the legacy voice-radio routing.
	var/vox_group
	/// Frequencies that can cross local vox groups in overmap range.
	var/list/vox_orbit_frequencies
	var/list/vox_groups_by_z = list()

/datum/map/proc/register_vox_group(group_name, list/levels)
	if(!vox_group || !group_name || !length(levels))
		return
	var/datum/map_vox_group/group = new(group_name, levels)
	for(var/level in levels)
		var/datum/map_vox_group/previous_group = vox_groups_by_z["[level]"]
		if(previous_group)
			previous_group.levels -= level
		vox_groups_by_z["[level]"] = group

/datum/map/proc/local_vox_levels(source_z)
	var/datum/map_vox_group/group = vox_groups_by_z["[source_z]"]
	if(group)
		return group.levels.Copy()

	var/obj/overmap/visitable/sector = map_sectors["[source_z]"]
	var/list/levels = sector ? sector.map_z.Copy() : GetConnectedZlevels(source_z)
	var/obj/overmap/visitable/sector/exoplanet/planet = sector
	if(istype(planet) && planet.demeter_surface)
		levels |= list(planet.demeter_surface, planet.demeter_surface + 1)
	for(var/level in levels.Copy())
		if(vox_groups_by_z["[level]"])
			levels -= level
	levels |= source_z
	return levels

// Ships crossing either edge move from 1 to overmap_size - 1 or vice versa.
/datum/map/proc/overmap_delta(delta)
	var/span = overmap_size - 2
	if(span <= 0)
		return delta
	return delta - round(delta / span, 1) * span

/datum/map/proc/overmap_distance(dx, dy)
	return max(abs(overmap_delta(dx)), abs(overmap_delta(dy)))

/datum/map/proc/vox_sector(level, list/local_levels)
	var/obj/overmap/visitable/sector = map_sectors["[level]"]
	if(sector)
		return sector
	if(!local_levels)
		var/datum/map_vox_group/group = vox_groups_by_z["[level]"]
		local_levels = group ? group.levels : local_vox_levels(level)
	for(var/other in local_levels)
		sector = map_sectors["[other]"]
		if(sector)
			return sector

/datum/map/proc/external_vox_available(level)
	var/datum/map_vox_group/group = vox_groups_by_z["[level]"]
	return !group?.external_vox_restricted

// Addressed calls do not have a distance limit.
/datum/map/proc/caster_link(source_z, destination_z)
	if(!source_z || !destination_z)
		return FALSE
	if(source_z == destination_z || (destination_z in local_vox_levels(source_z)))
		return TRUE
	if(!external_vox_available(source_z) || !external_vox_available(destination_z))
		return FALSE
	var/obj/overmap/visitable/from_sector = vox_sector(source_z)
	var/obj/overmap/visitable/to_sector = vox_sector(destination_z)
	return (!from_sector || from_sector.vox_overmap_position()) && (!to_sector || to_sector.vox_overmap_position())

/datum/map/proc/vox_broadcast_levels(source_z, frequency, distance_only = FALSE)
	var/list/levels = local_vox_levels(source_z)
	if(!(frequency in vox_orbit_frequencies) || !overmap_z)
		return levels
	if(!distance_only && !external_vox_available(source_z))
		return levels
	var/obj/overmap/visitable/source_sector = vox_sector(source_z, levels)
	var/turf/source_position = source_sector?.vox_overmap_position()
	if(!source_position || source_position.z != overmap_z)
		return levels
	var/source_is_planet = istype(source_sector, /obj/overmap/visitable/sector/exoplanet)
	if(!source_is_planet && !istype(source_sector, /obj/overmap/visitable/ship))
		return levels

	// Receiving groups don't relay the signal.
	var/list/out_of_range = list()
	for(var/level_key in map_sectors)
		var/destination_z = text2num(level_key)
		if(destination_z in levels)
			continue
		var/obj/overmap/visitable/destination = map_sectors[level_key]
		if(!destination || destination == source_sector || out_of_range[destination])
			continue
		if(!distance_only && !external_vox_available(destination_z))
			continue
		if(!vox_reaches(source_position, source_is_planet, destination))
			out_of_range[destination] = TRUE
			continue
		levels |= local_vox_levels(destination_z)
	return levels

/datum/map/proc/vox_reaches(turf/source_position, source_is_planet, obj/overmap/visitable/destination)
	var/destination_is_ship = istype(destination, /obj/overmap/visitable/ship)
	if(!destination_is_ship && (source_is_planet || !istype(destination, /obj/overmap/visitable/sector/exoplanet)))
		return FALSE
	var/turf/target = destination?.vox_overmap_position()
	if(!source_position || source_position.z != overmap_z || !target || target.z != overmap_z)
		return FALSE
	return vox_distance_allowed(source_position.x - target.x, source_position.y - target.y, source_is_planet, !destination_is_ship)

/datum/map/proc/vox_distance_allowed(dx, dy, from_planet, to_planet)
	if(from_planet && to_planet)
		return FALSE
	return overmap_distance(dx, dy) <= ((from_planet || to_planet) ? 1 : 4)

// A slate has one destination. Never build a broadcast list to check a connection.
/datum/map/proc/ship_in_vox_range(source_z)
	if(!source_z || !length(station_levels))
		return FALSE
	if(source_z in station_levels)
		return TRUE
	var/base_z = station_levels[1]
	var/datum/map_vox_group/base = vox_groups_by_z["[base_z]"]
	var/datum/map_vox_group/group = vox_groups_by_z["[source_z]"]
	if(group && group == base)
		return TRUE
	if(!overmap_z || !external_vox_available(base_z) || !external_vox_available(source_z))
		return FALSE
	var/obj/overmap/visitable/sector = vox_sector(source_z)
	var/turf/position = sector?.vox_overmap_position()
	if(!position || position.z != overmap_z)
		return FALSE
	var/is_planet = istype(sector, /obj/overmap/visitable/sector/exoplanet)
	if(!is_planet && !istype(sector, /obj/overmap/visitable/ship))
		return FALSE
	return vox_reaches(position, is_planet, vox_sector(base_z))

/obj/overmap/visitable/proc/vox_overmap_position()
	// A ship in transit keeps its old marker, including any shuttles docked inside it.
	for(var/atom/location = src; istype(location, /obj/overmap/visitable); location = location.loc)
		if(istype(location, /obj/overmap/visitable/ship/landable))
			var/obj/overmap/visitable/ship/landable/shuttle = location
			if(shuttle.status == SHIP_STATUS_TRANSIT)
				return null
	return get_turf(src)
