/obj/screen/psi/hub
	name = "Psychic powers"
	desc = "Click to open or close the bar. Drag to move it. Shift-click for the spellbook. Ctrl-click to toggle suppression."
	icon_state = "psi_suppressed"
	screen_loc = "EAST-1:28,CENTER-3:11"
	var/list/components = list()
	var/list/buttons = list()
	var/expanded = FALSE
	var/choosing = FALSE
	var/discipline
	var/anchor_x
	var/anchor_y
	var/last_view
	var/last_power
	var/last_max
	var/last_suppressed
	var/last_armour
	var/last_listening
	var/last_recovery
	var/next_refresh = 0

/obj/screen/psi/hub/Initialize(mapload)
	. = ..(mapload, src)
	START_PROCESSING(SSprocessing, src)

/obj/screen/psi/hub/Destroy()
	STOP_PROCESSING(SSprocessing, src)
	for(var/key in buttons)
		qdel(buttons[key])
	buttons.Cut()
	components.Cut()
	return ..()

/obj/screen/psi/hub/proc/move_from(obj/screen/psi/part, position)
	if(!istext(position))
		return
	var/list/coords = splittext(position, ",")
	if(length(coords) != 2)
		return
	var/list/horizontal = splittext(coords[1], ":")
	var/list/vertical = splittext(coords[2], ":")
	if(length(horizontal) != 2 || length(vertical) != 2)
		return
	var/column = text2num(horizontal[1])
	var/row = text2num(vertical[1])
	if(!column || !row)
		return
	anchor_x = (column - 1) * 32 + text2num(horizontal[2]) - part.offset_x - part.maptext_width / 2
	anchor_y = (row - 1) * 32 + text2num(vertical[2]) - part.offset_y - 16
	layout()

/obj/screen/psi/hub/proc/layout()
	last_view = owner.client?.view || world.view
	var/list/dimensions = getviewsize(last_view)
	var/width = dimensions[1] * 32
	var/height = dimensions[2] * 32
	if(isnull(anchor_x))
		anchor_x = width - 36
		anchor_y = round(height / 2) - 101
	var/rows = 0
	for(var/obj/screen/psi/button/B in components)
		rows = max(rows, B.row)
	var/left = clamp(anchor_x, 0, max(0, width - (expanded ? 256 : 32)))
	var/bottom = clamp(anchor_y, 0, height - 32)
	// Unroll towards the centre when the header is near an edge.
	var/direction = bottom < rows * 32 ? 1 : -1
	place(left, bottom)
	for(var/obj/screen/psi/button/B in components)
		B.offset_y = direction * B.row * 32
		B.place(left, bottom)

/obj/screen/psi/hub/proc/button(key, caption, column, row, width = 32)
	var/obj/screen/psi/button/B = buttons[key]
	if(!B)
		B = new(owner, src)
		buttons[key] = B
		B.name = caption
		B.action = key
		B.set_width(width)
	B.offset_x = column * 32
	B.row = row
	components += B
	return B

/obj/screen/psi/hub/proc/rebuild()
	if(!owner?.psi)
		return
	if(owner.client)
		owner.client.screen -= components
	components.Cut()
	var/datum/psi_complexus/P = owner.psi
	if(!(discipline in P.active_disciplines))
		discipline = P.active_disciplines[1]
	if(expanded)
		var/obj/screen/psi/button/B = button("school", "Choose discipline", 1, 0, 96)
		B.desc = "Click to change discipline. Drag any part of the bar to move it."
		B = button("mode", "Casting intensity", 4, 0)
		B.maptext_y = 10
		B.maptext = B.label(P.casting_mode() == PSI_PUSH ? "PUSH" : uppertext(copytext(P.casting_mode(), 1, 4)), P.casting_mode() == PSI_PUSH ? "#ff947b" : "#ffe3a2", 9)
		B = button("suppression", "Toggle suppression", 5, 0)
		B = button("armour", "Toggle psychic armour", 6, 0)
		B = button("book", "Spellbook", 7, 0)
		B.set_symbol("master_open")
		if(choosing)
			var/i = 0
			for(var/id in P.active_disciplines)
				B = button("pick_[id]", capitalize(id), (i % 2) * 4, 1 + round(i / 2), 128)
				B.choice = id
				B.maptext_y = 10
				B.maptext = B.label(capitalize(id), id == discipline ? "#73e7ff" : "#ffe3a2", 12)
				i++
		else
			// Keep earlier powers in their slots when another grade opens.
			var/list/available = P.get_powers_by_faculty(discipline)
			var/i = 0
			for(var/grade = PSI_RANK_IOTA to P.unlock_grade(discipline))
				for(var/singleton/psionic_power/spell in available)
					if(!spell.name || spell.min_rank != grade)
						continue
					B = button(spell.type, spell.name, i % 8, 1 + round(i / 8))
					B.spell = spell
					B.set_symbol(spell.bar_icon)
					B.show_grade(P)
					i++
			if(!i)
				B = button("empty", "No powers available", 0, 1, 128)
				B.maptext_y = 10
				B.maptext = B.label("No unlocked powers")
	layout()
	refresh(TRUE)
	if(owner.client)
		owner.client.screen |= components

/obj/screen/psi/hub/Process()
	if(!owner?.psi)
		qdel(src)
		return
	if(!owner.client)
		return
	if(owner.client.view != last_view)
		layout()
	refresh()

/obj/screen/psi/hub/on_update_icon()
	if(owner?.psi && bar)
		refresh()

/obj/screen/psi/hub/proc/refresh(force = FALSE)
	var/datum/psi_complexus/P = owner.psi
	var/recovery = max(0, ceil((P.next_power_use - world.time) / 10))
	if(!force && owner.warp_power == last_power && owner.max_warp_power == last_max && P.suppressed == last_suppressed && P.use_psi_armour == last_armour && P.listening_grade == last_listening && recovery == last_recovery && (!next_refresh || world.time < next_refresh))
		return
	last_power = owner.warp_power
	last_max = owner.max_warp_power
	last_suppressed = P.suppressed
	last_armour = P.use_psi_armour
	last_listening = P.listening_grade
	last_recovery = recovery
	next_refresh = 0
	icon_state = expanded ? "base" : (P.suppressed ? "psi_suppressed" : "psi_active")
	maptext_y = expanded ? 10 : 1
	maptext = expanded ? label("&lt;&lt;") : label(recovery ? "[recovery]s" : "[round(owner.warp_power_fraction() * 100)]%", "#ffffff", 9)
	if(!expanded)
		return
	var/obj/screen/psi/button/B = buttons["school"]
	B.maptext_y = 4
	B.maptext = "[label("[capitalize(discipline)] &#9662;", "#ffe3a2", 11)]<br>[label("[round(last_power)] / [round(last_max)]", "#8ae6ff")]"
	B = buttons["suppression"]
	B.icon_state = P.suppressed ? "psi_suppressed" : "psi_active"
	B = buttons["armour"]
	B.icon_state = P.use_psi_armour ? "psiarmour_on" : "psiarmour_off"
	for(var/obj/screen/psi/button/slot in components)
		if(slot.spell)
			slot.price = P.power_cost(slot.spell.cast_cost(owner, owner), slot.spell)
			slot.refresh_spell(P, recovery)

/obj/screen/psi/hub/activate(list/modifiers)
	if(modifiers["shift"])
		owner.show_psi_assay(owner)
	else if(modifiers["ctrl"])
		toggle_suppression()
	else
		owner.RemoveClickHandler(/datum/click_handler/psi_target)
		expanded = !expanded
		choosing = FALSE
		rebuild()

/obj/screen/psi/hub/proc/toggle_suppression()
	var/datum/psi_complexus/P = owner.psi
	if(P.suppressed && P.stun)
		to_chat(owner, SPAN_WARNING("You are too dazed to concentrate."))
		return
	P.suppressed = !P.suppressed
	to_chat(owner, SPAN_NOTICE("You [P.suppressed ? "suppress" : "release"] your psychic powers."))
	if(P.suppressed)
		P.cancel()
		P.hide_auras()
	else
		sound_to(owner, sound('sound/effects/psi/power_unlock.ogg'))
		P.show_auras()
	refresh(TRUE)

/obj/screen/psi/hub/proc/use_power(singleton/psionic_power/spell)
	if(owner.iron_shell && !istype(spell, /singleton/psionic_power/focused/iron_shell))
		return
	if(!spell?.available_to(owner.psi))
		return
	var/datum/click_handler/psi_target/pending = owner.GetClickHandler()
	var/cancelling = istype(pending) && pending.power == spell
	owner.RemoveClickHandler(/datum/click_handler/psi_target)
	if(cancelling)
		to_chat(owner, SPAN_NOTICE("Cast cancelled."))
		return
	var/singleton/psionic_power/focused/power = spell
	if(!istype(power))
		// Gestures still require the usual touch, grab or empty hand.
		var/singleton/psionic_faculty/school = SSpsi.get_faculty(spell.faculty)
		var/intent = (spell.use_manifest || spell.faculty == PSI_ELECTROMANCY) ? I_HURT : school.associated_intent
		if(intent)
			owner.a_intent_change(intent)
		to_chat(owner, SPAN_NOTICE("[spell.name]. [spell.use_description]"))
		return
	if(!power.reach)
		power.invoke(owner, owner)
	else if(power.ready(owner) && owner.PushClickHandler(/datum/click_handler/psi_target))
		var/datum/click_handler/psi_target/handler = owner.GetClickHandler()
		handler.power = power
		addtimer(new Callback(handler, TYPE_PROC_REF(/datum/click_handler/psi_target, expire)), 10 SECONDS)
		to_chat(owner, SPAN_NOTICE("You focus on [power.name]."))
	if(owner?.psi?.ui == src)
		refresh(TRUE)

/obj/screen/psi/hub/Topic(href, list/href_list)
	if(!usable())
		return
	if(href_list["mode"])
		if(owner.psi.select_mode(href_list["mode"]))
			owner.show_psi_assay(owner)
		return
	if(href_list["refresh"])
		owner.show_psi_assay(owner)
		return
	if(!href_list["cast"])
		return
	for(var/id in owner.psi.active_disciplines)
		for(var/singleton/psionic_power/focused/power in owner.psi.get_powers_by_faculty(id))
			if(href_list["cast"] == "\ref[power]")
				use_power(power)
				return

/client/verb/psi_school(school as text)
	set name = ".psi-school"
	set hidden = TRUE
	if(!isliving(mob))
		return
	var/mob/living/L = mob
	var/obj/screen/psi/hub/hub = L.psi?.ui
	if(hub?.usable())
		hub.select_discipline(school)

/obj/screen/psi/hub/proc/select_discipline(school)
	if(!owner?.psi || owner.psi.ui != src || owner.warp_time_until || owner.iron_shell || !(school in owner.psi.active_disciplines))
		return FALSE
	owner.RemoveClickHandler(/datum/click_handler/psi_target)
	discipline = school
	expanded = TRUE
	choosing = FALSE
	rebuild()
	return TRUE
