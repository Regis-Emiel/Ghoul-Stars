/proc/admin_antagonists()
	var/list/roles = list()
	for(var/datum/antagonist/A in list(GLOB.chimera, GLOB.genestealers, GLOB.borers, GLOB.bloodpact, GLOB.tzeentch_cult, GLOB.nurgle_cult, GLOB.slaanesh_cult, GLOB.thralls, GLOB.provocateurs))
		roles[A.id] = A
	return roles

/mob/proc/admin_body_locked()
	return is_purestrain() || istype(src, /mob/living/simple_animal/borer) || get_daemon() || (mind && GLOB.chimera.is_antagonist(mind))

/mob/living/carbon/human/admin_body_locked()
	return chimera || ..()

/datum/antagonist/proc/admin_can_remove(datum/mind/player)
	if(QDELETED(player) || !is_antagonist(player) || QDELETED(player.current) || !ishuman(player.current) || player.current.mind != player || player.current.admin_body_locked())
		return FALSE
	if(src == GLOB.genestealers)
		return !!player.genestealer
	if(src == GLOB.bloodpact && (istype(player.assigned_job, /datum/job/submap/bloodpactmagir) || istype(player.assigned_job, /datum/job/submap/bloodpactsoldier)))
		return FALSE
	return player.chaos_oath?.patron == src

/datum/antagonist/proc/get_panel_entry(datum/mind/player)
	if(!is_antagonist(player))
		return ""
	var/dat = "<tr><td><b>[role_text]</b>"
	if(admin_can_remove(player))
		dat += " <a href='byond://?src=\ref[player];remove_antagonist=[id];target=\ref[player.current]'>\[remove\]</a>"
	return "[dat]</td></tr>"

/datum/antagonist/proc/get_check_antag_output(datum/admins/caller)

	if(!current_antagonists || !length(current_antagonists))
		return ""

	var/dat = "<br><table cellspacing=5><tr><td><B>[role_text_plural]</B></td><td></td></tr>"
	for(var/datum/mind/player in current_antagonists)
		var/mob/M = player.current
		dat += "<tr>"
		if(M)
			dat += "<td><a href='?_src_=holder;adminplayeropts=\ref[M]'>[M.real_name]/([player.key])</a>"
			if(!M.client)      dat += " <i>(logged out)</i>"
			if(M.stat == DEAD) dat += " <b>[SPAN_COLOR("red", "(DEAD)")]</b>"
			dat += "</td>"
			dat += "<td>\[<A href='byond://?src=\ref[caller];priv_msg=\ref[M]'>PM</A>\]\[<A href='byond://?src=\ref[caller];traitor=\ref[M]'>Roles</A>\]</td>"
		else
			dat += "<td><i>Mob not found/([player.key])!</i></td>"
		dat += "</tr>"
	dat += "</table>"

	dat += get_additional_check_antag_output(caller)
	dat += "<hr>"
	return dat

//Overridden elsewhere.
/datum/antagonist/proc/get_additional_check_antag_output(datum/admins/caller)
	return ""
