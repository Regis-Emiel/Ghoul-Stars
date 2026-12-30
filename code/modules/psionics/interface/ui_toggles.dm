/obj/screen/psi/button
	var/action
	var/row
	var/choice
	var/singleton/psionic_power/spell
	var/price
	var/last_count
	var/last_dim
	var/last_listening
	var/last_price

/obj/screen/psi/button/proc/set_width(width)
	maptext_width = width
	if(width == 32)
		return
	var/static/list/frames = list()
	var/icon/frame = frames["[width]"]
	if(!frame)
		frame = icon('icons/screen/psi.dmi', "base")
		frame.Scale(width, 32)
		frames["[width]"] = frame
	icon = frame
	icon_state = ""

/obj/screen/psi/button/proc/set_symbol(symbol)
	if(icon_state == "")
		return
	var/static/list/faces = list()
	var/icon/face = faces[symbol]
	if(!face)
		face = icon('icons/screen/psi.dmi', "base")
		var/icon/glyph = icon(symbol == "master_open" ? 'icons/mob/screen_spells.dmi' : 'icons/map_project/port/psyker_glyphs.dmi', symbol)
		face.Blend(glyph, ICON_OVERLAY)
		faces[symbol] = face
	icon = face
	icon_state = ""

/obj/screen/psi/button/proc/show_grade(datum/psi_complexus/P)
	var/static/list/grades = list("&#921;", "&#920;", "&#918;", "&#917;", "&#916;", "&#915;", "&#914;", "&#913;", "&#913;+")
	var/image/marker = image(null)
	marker.maptext_width = spell.min_rank == PSI_RANK_ALPHA_PLUS ? 14 : 10
	marker.maptext_y = 21
	marker.maptext_x = 1
	marker.maptext = label(grades[spell.min_rank - PSI_RANK_IOTA + 1], spell.requires_push(P) ? "#ffb347" : "#c7cbd1", 9)
	overlays = list(marker)

/obj/screen/psi/button/proc/refresh_spell(datum/psi_complexus/P, recovery)
	var/stop = (P.listening_grade && istype(spell, /singleton/psionic_power/focused/interception)) || (owner.iron_shell && istype(spell, /singleton/psionic_power/focused/iron_shell))
	var/remaining = P.power_ready[spell.type] - world.time
	var/count = stop ? 0 : max(recovery, ceil(remaining / 10))
	if(remaining > 0 && !stop)
		var/next = world.time + ((remaining - 1) % 10) + 1
		if(!bar.next_refresh || bar.next_refresh > next)
			bar.next_refresh = next
	var/dim = !stop && (P.suppressed || count > 0 || owner.warp_power < price)
	if(last_price == price && last_count == count && last_dim == dim && last_listening == stop && !isnull(last_count))
		return
	last_price = price
	last_count = count
	last_dim = dim
	last_listening = stop
	alpha = dim ? 150 : 255
	maptext_y = count ? 9 : 1
	if(count)
		maptext = label("[count]s", "#ffffff", 11)
	else
		maptext = label(stop ? "Stop" : "[price]", "#b4f3ff", 9)

/obj/screen/psi/button/activate(list/modifiers)
	if(owner.iron_shell && !istype(spell, /singleton/psionic_power/focused/iron_shell))
		return
	if(spell)
		bar.use_power(spell)
		return
	if(choice)
		if(!(choice in owner.psi.active_disciplines))
			return
		bar.discipline = choice
		bar.choosing = FALSE
		bar.rebuild()
		return
	switch(action)
		if("school", "empty")
			owner.RemoveClickHandler(/datum/click_handler/psi_target)
			bar.choosing = !bar.choosing
			bar.rebuild()
		if("mode")
			var/datum/psi_complexus/P = owner.psi
			if(P.base_grade < PSI_RANK_DELTA)
				to_chat(owner, SPAN_NOTICE("You need a permanent grade of Delta to change casting intensity."))
				return
			var/list/modes = list(PSI_FETTERED, PSI_UNFETTERED, PSI_PUSH)
			var/index = modes.Find(P.casting_mode())
			P.select_mode(modes[1 + (index % length(modes))])
		if("suppression")
			bar.toggle_suppression()
		if("armour")
			owner.psi.use_psi_armour = !owner.psi.use_psi_armour
			bar.refresh(TRUE)
		if("book")
			owner.show_psi_assay(owner)

/obj/screen/psi/button/hint()
	var/datum/psi_complexus/P = owner.psi
	if(spell)
		if(owner.iron_shell && istype(spell, /singleton/psionic_power/focused/iron_shell))
			return "Dispel Iron Shell at no cost."
		if(!spell.available_to(P))
			return "Unavailable."
		var/base_cost = spell.cast_cost(owner, owner)
		var/text = "[psyker_grade_name(spell.min_rank)] / [P.power_cost(base_cost, spell)] Power, +[spell.perils_gain(P, base_cost)] Perils"
		if(spell.requires_push(P))
			text += "<br><b>Push required.</b> [P.push_warning()]"
		var/singleton/psionic_power/focused/F = spell
		if(istype(F))
			text += " / [F.range_label(P)]"
		if(spell.damage_die)
			text += "<br>[spell.damage_formula(spell.casting_grade(P), owner)]"
		text += "<br>[spell.use_description]<br>"
		if(!istype(F))
			text += "Click to set intent. "
		else if(istype(F, /singleton/psionic_power/focused/interception) && P.listening_grade)
			text += "Click to stop listening for free. "
		else
			text += F.reach ? "Click to aim. Click again to cancel. " : "Click to cast. "
		return text
	switch(action)
		if("mode")
			return "[P.casting_mode()]. Fettered lowers strength and access by one grade. Push raises strength by one grade and doubles Perils. It cannot teach you a spell. [P.push_warning()] Click to cycle."
		if("armour")
			return "Psychic armour is [P.use_psi_armour ? "on" : "off"]. It spends Power to deflect attacks."
		if("suppression")
			return P.suppressed ? "Click to release your psychic powers." : "Click to suppress your psychic powers."
		if("book")
			return "View grades, Perils and the full list of powers."
	return ..()
