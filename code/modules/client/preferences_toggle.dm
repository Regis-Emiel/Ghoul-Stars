var/global/list/client_preference_stats_

/proc/client_preference_stats_for_usr(mob/user = usr)
	RETURN_TYPE(/list)
	. = list()
	if(!user)
		return
	if(!SScharacter_setup.initialized)
		return
	if(!client_preference_stats_)
		client_preference_stats_ = list()
		for(var/datum/client_preference/client_pref in get_client_preferences())
			client_preference_stats_[client_pref.description] = new /stat_client_preference(null, client_pref)

	for(var/client_pref_description in client_preference_stats_)
		var/stat_client_preference/scp = client_preference_stats_[client_pref_description]
		if(scp.client_preference.may_set(user))
			scp.update_name(user)
			.[client_pref_description] = scp

/client/verb/toggle_preference_verb(client_pref_name in client_preference_stats_for_usr())
	set name = "Toggle Preference"
	set desc = "Toggles the selected preference."
	set category = null

	var/list/client_stats = client_preference_stats_for_usr()
	var/stat_client_preference/scp = client_stats[client_pref_name]
	if(istype(scp))
		scp.Click()

/mob/Stat()
	. = ..()
	if(!client || !statpanel("Preferences"))
		return
	// BYOND gives verb categories a separate tab even when the statpanel has the same name.
	var/static/list/commands = list(
		new /stat_preference_command(null, "Display", "Fit Viewport", /client/verb/fit_viewport),
		new /stat_preference_command(null, "Display", "Toggle Fullscreen", /client/verb/toggle_fullscreen),
		new /stat_preference_command(null, "HUD", "Toggle hotkey buttons", /mob/living/carbon/human/verb/toggle_hotkey_verbs),
		new /stat_preference_command(null, "Audio", "Music Player", /client/verb/music_player),
		new /stat_preference_command(null, "Audio", "Stop All Sounds", /client/verb/stop_sounds),
		new /stat_preference_command(null, "Controls", "Keybind Manager", /client/verb/keybind_manager),
		new /stat_preference_command(null, "Settings", "Toggle Preference", /client/verb/toggle_preference_verb)
	)
	for(var/stat_preference_command/command in commands)
		if(command.available(src))
			stat(command.section, command)

	var/list/preferences = client_preference_stats_for_usr(src)
	for(var/client_preference_description in preferences)
		var/stat_client_preference/scp = client_preference_stats_[client_preference_description]
		stat(scp.client_preference.description, scp)

/stat_preference_command
	parent_type = /atom/movable
	simulated = FALSE
	var/section
	var/command_verb

/stat_preference_command/New(loc, group, label, path)
	section = group
	name = label
	command_verb = path
	..()

/stat_preference_command/proc/available(mob/user)
	return user?.client && ((command_verb in user.client.verbs) || (command_verb in user.verbs))

/stat_preference_command/Click()
	if(available(usr))
		winset(usr, null, "command=[replacetext(name, " ", "-")]")

/stat_client_preference
	parent_type = /atom/movable
	simulated = FALSE
	var/datum/client_preference/client_preference

/stat_client_preference/New(loc, preference)
	client_preference = preference
	update_name(usr)
	..()

/stat_client_preference/Destroy()
	client_preference = null
	. = ..()

/stat_client_preference/Click()
	if(!usr.client)
		return

	if(!usr.cycle_preference(client_preference))
		return

	SScharacter_setup.queue_preferences_save(usr.client.prefs)
	to_chat(usr, "[client_preference.description]: [usr.get_preference_value(client_preference)]")

/stat_client_preference/proc/update_name(mob/user)
	name = user.get_preference_value(client_preference)
