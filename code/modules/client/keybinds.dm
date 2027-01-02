/datum/preferences
	var/list/hotkey_overrides = list()

/proc/hotkey_actions()
	var/static/list/actions = list(
		"biomancy" = list("Biomancy", "SHIFT+1", ".psi-school " + PSI_BIOMANCY),
		"electromancy" = list("Electromancy", "SHIFT+2", ".psi-school " + PSI_ELECTROMANCY),
		"pyromancy" = list("Pyromancy", "SHIFT+3", ".psi-school " + PSI_PYROMANCY),
		"telekinesis" = list("Telekinesis", "SHIFT+4", ".psi-school " + PSI_TELEKINESIS),
		"telepathy" = list("Telepathy", "SHIFT+5", ".psi-school " + PSI_TELEPATHY),
		"tzeentch" = list("Tzeentch", "SHIFT+6", ".psi-school " + PSI_TZEENTCH),
		"nurgle" = list("Nurgle", "SHIFT+7", ".psi-school " + PSI_NURGLE),
		"combat" = list("Combat mode", "C", "CombatModeToggle"),
		"equip" = list("Quick equip", "E", "quick-equip"),
		"holster" = list("Holster", "H", "holster"),
		"aim" = list("Gun mode", "J", "toggle-gun-mode"),
		"drop" = list("Drop", "Q", ".northwest"),
		"throw" = list("Throw mode", "R", ".southwest"),
		"swap" = list("Swap hands", "X", ".northeast"),
		"use" = list("Activate held object", "Z", "Activate-Held-Object"),
		"use_alt" = list("Activate held object (alternate)", "Y", "Activate-Held-Object"),
		"say" = list("Say", "T", ".say"),
		"emote" = list("Emote", "5", ".me"),
		"left" = list("Previous intent", "F", "a-intent left"),
		"right" = list("Next intent", "G", "a-intent right"),
		"help" = list("Help", "1", "a-intent help"),
		"disarm" = list("Disarm", "2", "a-intent disarm"),
		"grab" = list("Grab", "3", "a-intent grab"),
		"harm" = list("Harm", "4", "a-intent harm"),
		"help_alt" = list("Help (alternate)", "CTRL+1", "a-intent help"),
		"disarm_alt" = list("Disarm (alternate)", "CTRL+2", "a-intent disarm"),
		"grab_alt" = list("Grab (alternate)", "CTRL+3", "a-intent grab"),
		"harm_alt" = list("Harm (alternate)", "CTRL+4", "a-intent harm"),
		"timed_defence" = list("Timed defence", "V", ".timed-defence")
	)
	return actions

/proc/hotkey_choices()
	var/static/list/choices
	if(!choices)
		choices = list()
		for(var/prefix in list("", "SHIFT+", "CTRL+"))
			var/keys = "1234567890BCEFGHIJKLMNOPQRTUVXYZ"
			for(var/i = 1 to length(keys))
				var/letter = copytext(keys, i, i + 1)
				if(prefix == "CTRL+" && findtext("EFGHJQRXYZ", letter))
					continue
				choices += prefix + letter
	return choices

/proc/validated_hotkeys(list/saved)
	. = list()
	if(!islist(saved))
		return
	var/list/actions = hotkey_actions()
	var/list/used = list()
	for(var/id in actions)
		var/binding = saved[id]
		if(isnull(binding))
			binding = actions[id][2]
			// Older layouts may already use V. Keep their bindings intact.
			if(id == "timed_defence" && (binding in used))
				for(var/key in hotkey_choices())
					if(!(key in used))
						binding = key
						break
		if(!(binding in hotkey_choices()) || (binding in used))
			return list()
		used += binding
		if(binding != actions[id][2])
			.[id] = binding

/client/var/hotkeys_installed = FALSE

/client/proc/install_hotkeys()
	var/list/actions = hotkey_actions()
	for(var/id in actions)
		var/list/action = actions[id]
		var/binding = prefs.hotkey_overrides[id] || action[2]
		if(hotkeys_installed)
			winset(src, "bind-[id]", "name=[binding]")
		else
			winset(src, "bind-[id]", "parent=hotkeymode;name=[binding];command=\"[action[3]]\"")
	hotkeys_installed = TRUE

/client/verb/keybind_manager()
	set name = "Keybind Manager"
	set category = null
	if(!prefs?.player_setup)
		return
	show_hotkeys()

/client/proc/show_hotkeys(selected)
	var/list/actions = hotkey_actions()
	var/list/html = list("These shortcuts apply in hotkey mode. Press Tab to change modes.<br>")
	if(prefs.is_guest || prefs.load_failed)
		html += "<b>Changes will only last for this session.</b><br>"
	if(selected in actions)
		html += "<h3>[actions[selected][1]]</h3>Select a free key. Shift also changes your movement speed.<p>"
		var/list/used = list()
		for(var/id in actions)
			used += (prefs.hotkey_overrides[id] || actions[id][2])
		var/list/choices = hotkey_choices()
		var/column = 0
		for(var/i = 1 to length(choices))
			var/binding = choices[i]
			if(binding in used)
				continue
			html += "<a href='byond://?_src_=keybinds;edit=[selected];pick=[i]'>[binding]</a> "
			if(++column % 5 == 0)
				html += "<br>"
		html += "</p><a href='byond://?_src_=keybinds'>Cancel</a>"
	else
		html += "Select a shortcut to change it. Unknown disciplines have no effect.<p><table width='100%'>"
		for(var/id in actions)
			var/list/action = actions[id]
			var/binding = prefs.hotkey_overrides[id] || action[2]
			html += "<tr><td>[action[1]]</td><td><a href='byond://?_src_=keybinds;edit=[id]'>[binding]</a></td><td>[binding == action[2] ? "" : "Default [action[2]]"]</td></tr>"
		html += "</table></p><a href='byond://?_src_=keybinds;reset=1'>Restore defaults</a>"
	var/datum/browser/popup = new(mob, "keybinds", "Keybind Manager", 550, 620)
	popup.set_content(jointext(html, ""))
	popup.open(FALSE)

/client/proc/edit_hotkeys(list/params)
	if(!prefs?.player_setup)
		return
	var/list/actions = hotkey_actions()
	var/id = params["edit"]
	if(params["reset"])
		if(alert(mob, "Restore all hotkeys to their defaults?", "Keybind Manager", "Cancel", "Restore") != "Restore" || !prefs)
			return
		prefs.hotkey_overrides = list()
		install_hotkeys()
	else if(id in actions)
		if(!params["pick"])
			return show_hotkeys(id)
		var/list/choices = hotkey_choices()
		var/index = text2num(params["pick"])
		if(!isnum(index) || index < 1 || index > length(choices) || index != round(index))
			return
		var/binding = choices[index]
		for(var/other in actions)
			if((prefs.hotkey_overrides[other] || actions[other][2]) == binding)
				return show_hotkeys(id)
		if(binding == actions[id][2])
			prefs.hotkey_overrides -= id
		else
			prefs.hotkey_overrides[id] = binding
		winset(src, "bind-[id]", "name=[binding]")
	else
		return show_hotkeys()
	if(!prefs.is_guest && !prefs.load_failed)
		SScharacter_setup.queue_preferences_save(prefs)
	show_hotkeys()
