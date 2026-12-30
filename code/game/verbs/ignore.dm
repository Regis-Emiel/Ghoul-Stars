/client/verb/ignore_list()
	set name = "Ignore List"
	set category = "OOC"

	if(!prefs || !islist(prefs.ignored_players))
		return
	var/list/options = list("Ignore Player") + prefs.ignored_players
	var/choice = input(src, "Select a player to stop ignoring them, or add someone to the list.", "Ignore List") as null|anything in options
	if(choice == "Ignore Player")
		var/player_key = input(src, "Whose OOC and deadchat messages do you want to hide?", "Ignore Player") as null|text
		if(ckey(player_key))
			ignore(player_key)
	else if(choice && prefs && (choice in prefs.ignored_players))
		unignore(choice)

/client/verb/ignore(key_to_ignore as text)
	set name = "Ignore"
	set category = null
	set desc = "Makes OOC and Deadchat messages from a specific player not appear to you."

	if(!key_to_ignore)
		return
	key_to_ignore = ckey(sanitize(key_to_ignore))
	if(prefs && prefs.ignored_players)
		if((key_to_ignore in prefs.ignored_players) && key_to_ignore != ckey)
			to_chat(usr, SPAN_WARNING("[key_to_ignore] is already being ignored."))
			return
		prefs.ignored_players |= key_to_ignore
		SScharacter_setup.queue_preferences_save(prefs)
		to_chat(usr, SPAN_NOTICE("Now ignoring <b>[key_to_ignore]</b>."))

/client/verb/unignore(key_to_unignore as text)
	set name = "Unignore"
	set category = null
	set desc = "Reverts your ignoring of a specific player."

	if(!key_to_unignore)
		return
	key_to_unignore = ckey(sanitize(key_to_unignore))
	if(prefs && prefs.ignored_players)
		if(!(key_to_unignore in prefs.ignored_players))
			to_chat(usr, SPAN_WARNING("[key_to_unignore] isn't being ignored."))
			return
		prefs.ignored_players -= key_to_unignore
		SScharacter_setup.queue_preferences_save(prefs)
		to_chat(usr, SPAN_NOTICE("Reverted ignore on <b>[key_to_unignore]</b>."))

/mob/proc/is_key_ignored(key_to_check)
	if(client)
		return client.is_key_ignored(key_to_check)
	return 0

/client/proc/is_key_ignored(key_to_check)
	key_to_check = ckey(key_to_check)
	if(key_to_check in prefs.ignored_players)
		if(check_rights(R_MOD|R_ADMIN, 0)) // Admins and moderators are not ignorable
			return 0
		return 1
	return 0
