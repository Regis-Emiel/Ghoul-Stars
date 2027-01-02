/datum/preferences
	var/list/be_special_role
	var/be_adventurer = FALSE
	var/list/known_antag_roles
	var/allow_daemon_possession = TRUE

/datum/category_item/player_setup_item/antagonism/candidacy
	name = "Candidacy"
	sort_order = 1

/datum/category_item/player_setup_item/antagonism/candidacy/load_character(datum/pref_record_reader/R)
	pref.be_special_role = R.read("be_special")
	pref.be_adventurer = !!R.read("be_adventurer")
	pref.known_antag_roles = R.read("known_antag_roles")
	if(isnull(pref.known_antag_roles) && islist(pref.be_special_role))
		// Older slots stored No by leaving the role out of both lists.
		pref.known_antag_roles = list(MODE_GENESTEALER, MODE_DAEMON_HOST)
	var/allow_possession = R.read("allow_daemon_possession")
	pref.allow_daemon_possession = isnull(allow_possession) ? TRUE : !!allow_possession

/datum/category_item/player_setup_item/antagonism/candidacy/save_character(datum/pref_record_writer/W)
	W.write("be_special", pref.be_special_role)
	W.write("be_adventurer", pref.be_adventurer)
	W.write("known_antag_roles", pref.known_antag_roles)
	W.write("allow_daemon_possession", pref.allow_daemon_possession)

/datum/category_item/player_setup_item/antagonism/candidacy/sanitize_character()
	if(!istype(pref.be_special_role))
		pref.be_special_role = list()
	if(!islist(pref.known_antag_roles))
		pref.known_antag_roles = list()
	for(var/role in listed_antagonist_roles())
		if(!(role in pref.known_antag_roles))
			pref.known_antag_roles += role
			if(role != MODE_NURGLE)
				pref.be_special_role |= role

	pref.be_special_role &= valid_special_roles()

/datum/category_item/player_setup_item/antagonism/candidacy/content(mob/user)
	. = list()
	var/possession_label = pref.allow_daemon_possession ? "Yes" : "No"
	. += "Allow this character to be possessed? <a href='byond://?src=\ref[src];toggle_daemon_possession=1'>[possession_label]</a><br>"
	. += "Be Adventurer <a title='Volunteer for a Human adventurer role at round start. Sisters of Battle require a female character aged 24 or older.' href='byond://?src=\ref[src];toggle_adventurer=1'>[pref.be_adventurer ? "Yes" : "No"]</a><br>"
	. += "<b>Special Role Availability:</b><br>"
	. += "<table>"
	var/list/all_antag_types = GLOB.all_antag_types_
	var/list/listed_roles = listed_antagonist_roles()
	for(var/antag_type in all_antag_types)
		if(!(antag_type in listed_roles))
			continue
		var/datum/antagonist/antag = all_antag_types[antag_type]
		var/role_label = antag.role_text
		switch(antag.id)
			if(MODE_DAEMON_HOST)
				role_label = "Daemon (play as a ghost)"
			if(MODE_TZEENTCH)
				role_label = "Tzeentch Cabal"
			if(MODE_NURGLE)
				role_label = "Nurgle Flock"
			if(MODE_BLOODPACT)
				role_label = "Bloodpact (Magir or Soldier)"
			if(MODE_GENESTEALER)
				role_label = "Purestrain Genestealer"
		. += "<tr><td>[role_label]: </td><td>"
		if(jobban_isbanned(preference_mob(), antag.id) || (antag.id == MODE_MALFUNCTION && jobban_isbanned(preference_mob(), "Machine Spirit")))
			. += "[SPAN_DANGER("\[BANNED\]")]<br>"
		else
			var/enabled = (antag.id in pref.be_special_role)
			var/choice = enabled ? "Yes" : "No"
			. += "<a href='byond://?src=\ref[src];toggle_role=[antag.id]'>[choice]</a>"
		. += "</td></tr>"
		if(antag.id == MODE_GENESTEALER)
			. += "<tr><td colspan='2'><small>This setting only affects roundstart Purestrain selection. You may still start as a Hybrid on an infested colony or aboard the Demeter if you select No.</small></td></tr>"

	. += "</table>"
	. = jointext(.,null)

/datum/category_item/player_setup_item/antagonism/candidacy/OnTopic(href,list/href_list, mob/user)
	if(href_list["toggle_adventurer"])
		pref.be_adventurer = !pref.be_adventurer
		return TOPIC_REFRESH
	if(href_list["toggle_daemon_possession"])
		pref.allow_daemon_possession = !pref.allow_daemon_possession
		return TOPIC_REFRESH

	var/role = href_list["toggle_role"]
	if(role && (role in valid_special_roles(FALSE)))
		pref.be_special_role ^= role
		return TOPIC_REFRESH

	return ..()

/datum/category_item/player_setup_item/antagonism/candidacy/proc/listed_antagonist_roles()
	var/list/roles = list(MODE_DAEMON_HOST, MODE_BLOODPACT)
	for(var/tag in SSticker.mode_cache)
		var/datum/game_mode/mode = SSticker.mode_cache[tag]
		if(!mode.round_plan_enabled || (tag in config.disallowed_modes))
			continue
		if(tag == MODE_TZEENTCH || tag == MODE_NURGLE)
			roles |= tag
		roles |= mode.antag_tags
		roles |= mode.latejoin_antag_tags
	return roles

/datum/category_item/player_setup_item/antagonism/candidacy/proc/valid_special_roles(include_bans = TRUE)
	var/list/private_valid_special_roles = list()
	var/list/listed_roles = include_bans ? null : listed_antagonist_roles()

	for(var/antag_type in GLOB.all_antag_types_)
		if(!include_bans)
			if(!(antag_type in listed_roles))
				continue
			if(jobban_isbanned(preference_mob(), antag_type))
				continue
			if(((antag_type  == MODE_MALFUNCTION) && jobban_isbanned(preference_mob(), "Machine Spirit")))
				continue
		private_valid_special_roles += antag_type

	return private_valid_special_roles

/client/proc/wishes_to_be_role(role)
	return prefs && (role in prefs.be_special_role)
