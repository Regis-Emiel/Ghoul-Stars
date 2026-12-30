// large amount of fields creates a heavy load on the server, see updateinfolinks() and addtofield()
#define MAX_FIELDS 50

#define PAPER_CAMERA_DISTANCE 2
#define PAPER_EYEBALL_DISTANCE 3

#define PAPER_META(message) "<p><i>[message]</i></p>"
#define PAPER_META_BAD(message) "<p style='color:red'><i>[message]</i></p>"

/*
 * Paper
 * also scraps of paper
 */

/obj/item/paper
	floor_pickup_sound = 'sound/items/handle/paper_pickup.ogg'
	floor_drop_sound = 'sound/items/handle/paper_drop.ogg'
	name = "sheet of paper"
	gender = NEUTER
	icon = 'icons/obj/bureaucracy.dmi'
	icon_state = "paper"
	item_state = "paper"
	randpixel = 8
	throwforce = 0
	w_class = ITEM_SIZE_TINY
	throw_range = 1
	throw_speed = 1
	layer = ABOVE_OBJ_LAYER
	slot_flags = SLOT_HEAD
	body_parts_covered = HEAD
	attack_verb = list("bapped")

	var/info		//What's actually written on the paper.
	var/info_links	//A different version of the paper which includes html links at fields and EOF
	var/stamps		//The (text for the) stamps on the paper.
	var/fields		//Amount of user created fields
	var/free_space = MAX_PAPER_MESSAGE_LEN
	var/list/stamped
	var/stamp_marks
	var/list/ico[0]      //Icons and
	var/list/offset_x[0] //offsets stored for later
	var/list/offset_y[0] //usage by the photocopier
	var/spam_flag = 0
	var/last_modified_ckey
	var/age = 0
	var/list/metadata
	var/readable = TRUE  //Paper will not be able to be written on and will not bring up a window upon examine if FALSE
	var/is_memo = FALSE  //If TRUE, paper will act the same as readable = FALSE, but will also be unrenameable.
	var/datum/language/language = LANGUAGE_LOW_GOTHIC // Language the paper was written in. Editable by users up until something's actually written

	var/const/deffont = "inherit"
	var/const/signfont = "Brush Script MT"
	var/const/crayonfont = "Comic Sans MS"
	var/const/fancyfont = "Garamond"

	var/scan_file_type = /datum/computer_file/data/text
	var/is_copy = TRUE

/obj/item/paper/New(loc, text, title, list/md = null, datum/language/L = null)
	..(loc)
	set_content(text ? text : info, title)
	metadata = md

	if (L)
		language = L
	var/old_language = language
	if (!set_language(language, TRUE))
		log_debug("[src] ([type]) initialized with invalid or missing language `[old_language]` defined.")
		set_language(LANGUAGE_LOW_GOTHIC, TRUE)

/obj/item/paper/proc/set_content(text, title, parse_pencode = TRUE)
	if(title)
		SetName(title)
	info = parse_pencode ? parsepencode(text) : text
	update_icon()
	update_space(info)
	updateinfolinks()

/obj/item/paper/proc/set_language(datum/language/new_language, force = FALSE)
	if (!new_language || (info && !force))
		return FALSE

	if (!istype(new_language))
		new_language = global.all_languages[new_language]
	if (!istype(new_language))
		return FALSE

	language = new_language
	return TRUE

/obj/item/paper/on_update_icon()
	if(icon_state == "paper_talisman" || is_memo)
		return
	icon = 'icons/map_project/port/is12_stationery.dmi'
	if(info)
		icon_state = "paper_words"
	else
		icon_state = "paper"

/obj/item/paper/proc/update_space(new_text)
	if(new_text)
		free_space -= length(strip_html_properly(new_text))

/obj/item/paper/examine(mob/user, distance)
	. = ..()
	if(!is_memo && name != "sheet of paper")
		to_chat(user, "It's titled '[name]'.")
	if(distance <= 1)
		show_content(usr)
	else
		to_chat(user, SPAN_NOTICE("You have to go closer if you want to read it."))

/obj/item/paper/verb/user_set_language()
	set name = "Set writing language"
	set category = "Actions"
	set src in usr

	choose_language(usr)

/obj/item/paper/proc/choose_language(mob/user, admin_force = FALSE)
	if (info)
		to_chat(user, SPAN_WARNING("\The [src] already has writing on it and cannot have its language changed."))
		return
	if (!admin_force && !length(user.languages))
		to_chat(user, SPAN_WARNING("You don't know any languages to choose from."))
		return

	var/list/selectable_languages = list()
	if (admin_force)
		for (var/key in global.all_languages)
			var/datum/language/L = global.all_languages[key]
			if (L.has_written_form)
				selectable_languages += L
	else
		for (var/datum/language/L in user.languages)
			if (L.has_written_form)
				selectable_languages += L

	var/new_language = input(user, "What language do you want to write in?", "Change language", language) as null|anything in selectable_languages
	if (!new_language || new_language == language)
		to_chat(user, SPAN_NOTICE("You decide to leave the language as [language.name]."))
		return
	if (!admin_force && !Adjacent(user) && !CanInteract(user, GLOB.deep_inventory_state))
		to_chat(user, SPAN_WARNING("You must remain next to or continue holding \the [src] to do that."))
		return
	set_language(new_language)


/obj/item/paper/proc/show_content(mob/user, force, editable, obj/item/stamp_tool)
	if (!readable || is_memo)
		return
	if (isclient(user))
		var/client/C = user
		user = C.mob
	if (!user)
		return
	var/can_read = force || isghost(user)
	if (!can_read)
		can_read = isAI(user)
		if (can_read)
			var/mob/living/silicon/ai/AI = user
			can_read = get_dist(src, AI.camera) < PAPER_CAMERA_DISTANCE
		else
			can_read = ishuman(user) || issilicon(user)
			if (can_read)
				can_read = get_dist(src, user) < PAPER_EYEBALL_DISTANCE
	var/html = "<html><head><title>[name]</title></head><body>"
	if (!can_read)
		html += PAPER_META_BAD("The paper is too far away or you can't read.")
		html += "<hr/></body></html>"
	var/page_text
	var/has_content = length(info)
	var/has_language = force || (language in user.languages)
	if (has_content && !has_language && !isghost(user))
		html += PAPER_META_BAD("The paper is written in a language you don't understand.")
		html += "<hr/>"
		page_text = language.scramble(info)
	else if (editable)
		if (has_content)
			html += PAPER_META("The paper is written in [language.name].")
			html += "<hr/>"
			page_text = info_links
		else if (force || length(user.languages))
			if (!has_language)
				language = user.languages[1]
			html += PAPER_META("You are writing in <a href='byond://?src=\ref[src];change_language=1'>[language.name]</a>.")
			html += "<hr/>"
			page_text = info_links
		else
			html += PAPER_META_BAD("You can't write without knowing a language.")
	else if (has_content)
		html += PAPER_META("The paper is written in [language.name].")
		html += "<hr/>"
		page_text = info
	html += "[page_html(page_text, stamp_tool)]</body></html>"
	show_printed_page(user, html, "window=[name]", color)
	onclose(user, "[name]")


/obj/item/paper/verb/rename()
	set name = "Rename paper"
	set category = "Actions"
	set src in usr

	if((MUTATION_CLUMSY in usr.mutations) && prob(50))
		to_chat(usr, SPAN_WARNING("You cut yourself on the paper."))
		return
	else if(is_memo)
		to_chat(usr, SPAN_NOTICE("You decide not to alter the name of \the [src]."))
		return
	var/n_name = sanitizeSafe(input(usr, "What would you like to label the paper?", "Paper Labelling", null)  as text, MAX_NAME_LEN)

	// We check loc one level up, so we can rename in clipboards and such. See also: /obj/item/photo/rename()
	if(!n_name || !CanInteract(usr, GLOB.deep_inventory_state))
		return
	SetName(n_name)
	add_fingerprint(usr)

/obj/item/paper/attack_self(mob/living/user as mob)
	if(user.a_intent == I_HURT)
		if(icon_state == "scrap")
			user.show_message(SPAN_WARNING("\The [src] is already crumpled."))
			return
		//crumple dat paper
		info = stars(info,85)
		user.visible_message("\The [user] crumples \the [src] into a ball!")
		icon = initial(icon)
		icon_state = "scrap"
		return
	examinate(user, src)

/obj/item/paper/attack_ai(mob/living/silicon/ai/user)
	show_content(user)


/obj/item/paper/use_before(atom/target, mob/living/user)
	if (!isliving(target))
		return FALSE
	var/mob/living/carbon/human/human = target
	var/zone = user.zone_sel.selecting
	if (zone == BP_EYES)
		var/action = "looks at \a [initial(name)]"
		var/action_self = "look at \the [src]"
		if (user != target)
			action = "shows \a [initial(name)] to \the [target]"
			action_self = "show \a [initial(name)] to \the [target]"
		user.visible_message(
			SPAN_ITALIC("\The [user] [action]."),
			SPAN_ITALIC("You [action_self].")
		)
		if (human.client)
			examinate(target, src)
		return TRUE
	if (!istype(human))
		return FALSE
	if (zone != BP_MOUTH && zone != BP_HEAD)
		return FALSE
	var/obj/item/organ/external/head/head = human.organs_by_name[BP_HEAD]
	if (!istype(head))
		to_chat(user, SPAN_WARNING("\The [target] has no head!"))
		return TRUE
	var/target_name = "their"
	var/target_name_self = "your"
	if (user != target)
		target_name = "[target]'s"
		target_name_self = target_name
	var/part_name = "head"
	if (zone == BP_MOUTH)
		part_name = "mouth"
	user.visible_message(
		SPAN_ITALIC("\The [user] starts wiping [target_name] [part_name] with \a [initial(name)]."),
		SPAN_ITALIC("You start to wipe [target_name_self] [part_name] with \the [src].")
	)
	if (!do_after(user, 2 SECONDS, target, DO_EQUIP & ~DO_BOTH_CAN_TURN))
		return TRUE
	user.visible_message(
		SPAN_NOTICE("\The [user] finishes cleaning [target_name] [part_name]."),
		SPAN_NOTICE("You finish cleaning [target_name_self] [part_name]."),
	)
	if (zone == BP_MOUTH)
		human.makeup_style = null
		human.update_body()
	else
		head.forehead_graffiti = null
	return TRUE


/obj/item/paper/proc/addtofield(id, text, links = 0)
	var/locid = 0
	var/laststart = 1
	var/textindex = 1
	while(locid < MAX_FIELDS)
		var/istart = 0
		if(links)
			istart = findtext(info_links, "<span class=\"paper_field\">", laststart)
		else
			istart = findtext(info, "<span class=\"paper_field\">", laststart)

		if(istart==0)
			return // No field found with matching id

		laststart = istart+1
		locid++
		if(locid == id)
			var/iend = 1
			if(links)
				iend = findtext(info_links, "</span>", istart)
			else
				iend = findtext(info, "</span>", istart)

			textindex = iend
			break

	if(links)
		var/before = copytext(info_links, 1, textindex)
		var/after = copytext(info_links, textindex)
		info_links = before + text + after
	else
		var/before = copytext(info, 1, textindex)
		var/after = copytext(info, textindex)
		info = before + text + after
		updateinfolinks()

/obj/item/paper/proc/updateinfolinks()
	info_links = info
	var/i = 0
	for(i=1,i<=fields,i++)
		addtofield(i, "<span style='font-family: [deffont]'><A href='byond://?src=\ref[src];write=[i]'>write</A></span>", 1)
	info_links = info_links + "<span style='font-family: [deffont]'><A href='byond://?src=\ref[src];write=end'>write</A></span>"


/obj/item/paper/proc/clearpaper()
	verbs -= /obj/item/paper/proc/make_purity_seal
	info = null
	stamps = null
	stamp_marks = null
	ico = list()
	offset_x = list()
	offset_y = list()
	free_space = MAX_PAPER_MESSAGE_LEN
	stamped = list()
	ClearOverlays()
	updateinfolinks()
	update_icon()

/obj/item/paper/proc/get_signature(obj/item/pen/P, mob/user as mob)
	if(P && istype(P, /obj/item/pen))
		return P.get_signature(user)
	return (user && user.real_name) ? user.real_name : "Anonymous"

/obj/item/paper/proc/parsepencode(t, obj/item/pen/P, mob/user, iscrayon, isfancy, isadmin)
	if(length(t) == 0)
		return ""

	if (isadmin) //TODO: let admins sign things again
		t = replacetext(t, "\[sign\]", "")

	if (findtext(t, "\[sign\]"))
		t = replacetext(t, "\[sign\]", "<span style='font-family: [signfont]; font-size: 1.5em'><i>[get_signature(P, user)]</i></span>")

	if(iscrayon) // If it is a crayon, and he still tries to use these, make them empty!
		t = replacetext(t, "\[*\]", "")
		t = replacetext(t, "\[hr\]", "")
		t = replacetext(t, "\[small\]", "")
		t = replacetext(t, "\[/small\]", "")
		t = replacetext(t, "\[list\]", "")
		t = replacetext(t, "\[/list\]", "")
		t = replacetext(t, "\[table\]", "")
		t = replacetext(t, "\[/table\]", "")
		t = replacetext(t, "\[row\]", "")
		t = replacetext(t, "\[cell\]", "")
		t = replacetext(t, "\[logo\]", "")

	if(iscrayon)
		t = "<span style='font-family: [crayonfont]; color: [P ? P.colour : "black"]'><b>[t]</b></span>"
	else if(isfancy)
		t = "<span style='font-family: [fancyfont]; color: [P ? P.colour : "black"]'>[t]</span>"
	else
		t = "<span style='font-family: [deffont]; color: [P ? P.colour : "black"]'>[t]</span>"

	t = pencode2html(t)

	//Count the fields
	var/laststart = 1
	while(fields < MAX_FIELDS)
		var/i = findtext(t, "<span class=\"paper_field\">", laststart)	//</span>
		if(i==0)
			break
		laststart = i+1
		fields++

	return t


/obj/item/paper/proc/burnpaper(obj/item/flame/P, mob/user)
	var/class = "warning"

	if(P.lit && !user.restrained())
		if(istype(P, /obj/item/flame/lighter/zippo))
			class = "rose"

		user.visible_message(SPAN_CLASS("[class]", "[user] holds \the [P] up to \the [src], trying to burn it!"), \
		SPAN_CLASS("[class]", "You hold \the [P] up to \the [src], burning it slowly."))

		spawn(20)
			if(get_dist(src, user) < 2 && user.get_active_hand() == P && P.lit)
				user.visible_message(SPAN_CLASS("[class]", "[user] burns right through \the [src], turning it to ash. It flutters through the air before settling on the floor in a heap."), \
				SPAN_CLASS("[class]", "You burn right through \the [src], turning it to ash. It flutters through the air before settling on the floor in a heap."))

				new /obj/decal/cleanable/ash(get_turf(src))
				qdel(src)

			else
				to_chat(user, SPAN_WARNING("You must hold \the [P] steady to burn \the [src]."))


/obj/item/paper/proc/append_handwriting(text, written)
	if(type == /obj/item/paper && !length(info) && written)
		verbs |= /obj/item/paper/proc/make_purity_seal
	info += text
	updateinfolinks()

/obj/item/paper/proc/make_purity_seal()
	set name = "Make Purity Seal"
	set category = "Actions"
	set src in view(1)

	seal_handwriting(usr)

/obj/item/paper/proc/seal_handwriting(mob/living/user)
	if(!isliving(user) || user.incapacitated() || user.restrained() || !length(info) || !(/obj/item/paper/proc/make_purity_seal in verbs))
		return
	var/obj/item/pen/P = user.get_active_hand()
	if(!istype(P) || P.iscrayon)
		to_chat(user, SPAN_WARNING("Hold a pen in your active hand."))
		return
	if(loc != user && !(isturf(loc) && user.Adjacent(src) && CanPhysicallyInteractWith(user, src)))
		return
	if(loc == user && (!user.IsHolding(src) || !user.unEquip(src)))
		return
	var/obj/item/clothing/accessory/medal/purity_seal/S = new(get_turf(src))
	S.desc = "A disc of red wax holds a strip of handwritten parchment."
	verbs -= /obj/item/paper/proc/make_purity_seal
	forceMove(S)
	user.put_in_hands(S)
	return S

/obj/item/paper/Topic(href, href_list)
	if(istype(loc, /obj/item/clothing/accessory/medal/purity_seal))
		return
	..()
	if(!usr || (usr.stat || usr.restrained()))
		return

	if(href_list["stamp"])
		var/obj/item/tool = usr.get_active_hand()
		if(tool && href_list["stamp"] == "\ref[tool]")
			place_stamp(usr, tool, text2num(href_list["x"]), text2num(href_list["y"]))
		return

	if (href_list["change_language"])
		choose_language(usr)
		show_content(usr, editable = TRUE)
		return

	if(href_list["write"])
		var/id = href_list["write"]
		//var/t = strip_html_simple(input(usr, "What text do you wish to add to " + (id=="end" ? "the end of the paper" : "field "+id) + "?", "[name]", null),8192) as message

		if(free_space <= 0)
			to_chat(usr, SPAN_INFO("There isn't enough space left on \the [src] to write anything."))
			return

		var/obj/item/I = usr.get_active_hand() // Check to see if he still got that darn pen, also check what type of pen
		var/iscrayon = 0
		var/isfancy = 0
		if(!istype(I, /obj/item/pen))
			if(usr.back && istype(usr.back,/obj/item/rig))
				var/obj/item/rig/r = usr.back
				var/obj/item/rig_module/device/pen/m = locate(/obj/item/rig_module/device/pen) in r.installed_modules
				if(!r.offline && m)
					I = m.device
				else
					return
			else
				return

		var/obj/item/pen/P = I
		if(!P.active)
			P.toggle()

		if(P.iscrayon)
			iscrayon = TRUE

		if(P.isfancy)
			isfancy = TRUE

		var/t =  sanitize(input("Enter what you want to write:", "Write", null, null) as message, free_space, extra = 0, trim = 0)

		if(!t)
			return

		// if paper is not in usr, then it must be near them, or in a clipboard or folder, which must be in or near usr
		if(src.loc != usr && !src.Adjacent(usr) && !((istype(src.loc, /obj/item/material/clipboard) || istype(src.loc, /obj/item/folder)) && (src.loc.loc == usr || src.loc.Adjacent(usr)) ) )
			return

		if(istype(loc, /obj/item/clothing/accessory/medal/purity_seal))
			return
		var/written = !iscrayon && findtext(t, regex("\\S"))
		var/last_fields_value = fields

		t = parsepencode(t, I, usr, iscrayon, isfancy) // Encode everything from pencode to html


		if(fields > MAX_FIELDS)
			to_chat(usr, SPAN_WARNING("Too many fields. Sorry, you can't do this."))
			fields = last_fields_value
			return

		if(id!="end")
			addtofield(text2num(id), t) // He wants to edit a field, let him.
		else
			append_handwriting(t, written)

		last_modified_ckey = usr.ckey

		update_space(t)

		show_content(usr, editable = TRUE)

		playsound(src, pick('sound/effects/pen1.ogg','sound/effects/pen2.ogg'), 10)
		update_icon()


/obj/item/paper/use_tool(obj/item/P, mob/living/user, list/click_params)
	if(blessed_text && blessed_text == info && istype(P, /obj/item/flame/candle) && !istype(P, /obj/item/flame/candle/scented/incense))
		var/mob/living/carbon/human/officiant = user
		if(istype(officiant) && officiant.can_bless())
			seal_prayer(officiant, P)
			return TRUE
	if(istype(P, /obj/item/tape_roll))
		var/obj/item/tape_roll/tape = P
		tape.stick(src, user)
		return TRUE

	if(istype(P, /obj/item/paper) || istype(P, /obj/item/photo))
		if(!can_bundle())
			USE_FEEDBACK_FAILURE("You cannot bundle these together!")
			return TRUE
		var/obj/item/paper/other = P
		if(istype(other) && !other.can_bundle())
			USE_FEEDBACK_FAILURE("You cannot bundle these together!")
			return TRUE
		if (istype(P, /obj/item/paper/carbon))
			var/obj/item/paper/carbon/C = P
			if (!C.iscopy && !C.copied)
				to_chat(user, SPAN_NOTICE("Take off the carbon copy first."))
				return TRUE
		var/obj/item/paper_bundle/B = new(src.loc)
		if (name != "paper")
			B.SetName(name)
		else if (P.name != "paper" && P.name != "photo")
			B.SetName(P.name)

		if(!user.unEquip(P, B) || !user.unEquip(src, B))
			return TRUE
		user.put_in_hands(B)

		to_chat(user, SPAN_NOTICE("You clip the [P.name] to [(src.name == "paper") ? "the paper" : src.name]."))

		B.pages.Add(src)
		B.pages.Add(P)
		B.update_icon()
		return TRUE

	if (istype(P, /obj/item/pen))
		if(icon_state == "scrap")
			to_chat(usr, SPAN_WARNING("\The [src] is too crumpled to write on."))
			return TRUE

		var/obj/item/pen/robopen/RP = P
		if ( istype(RP) && RP.mode == 2 )
			RP.RenamePaper(user,src)
		else
			show_content(user, editable = TRUE)
		return TRUE

	if(istype(P, /obj/item/stamp) || istype(P, /obj/item/clothing/ring/seal))
		if(!can_stamp(user, P))
			return TRUE
		if(!readable || is_memo)
			apply_stamp(user, P, 50, 50)
		else
			to_chat(user, SPAN_NOTICE("Click the page where you want to leave the imprint."))
			show_content(user, stamp_tool = P)
		return TRUE

	else if(istype(P, /obj/item/flame))
		burnpaper(P, user)
		return TRUE

	if (istype(P, /obj/item/paper_bundle))
		if(!can_bundle())
			USE_FEEDBACK_FAILURE("You cannot bundle these together!")
			return TRUE
		var/obj/item/paper_bundle/attacking_bundle = P
		attacking_bundle.insert_sheet_at(user, (length(attacking_bundle.pages))+1, src)
		attacking_bundle.update_icon()
		return TRUE
	return ..()


/obj/item/paper/proc/page_html(page_text, obj/item/stamp_tool)
	if(!stamp_tool && !stamp_marks)
		return "[page_text][stamps]"
	var/html = "<div class='paper-sheet'>[stamp_marks]"
	if(stamp_tool)
		html += {"
			<div class="stamp-target" id="stamp-target">
				[stamp_html(stamp_tool, 50, 50)]
			</div>
			<script>
				(function () {
					var target = document.getElementById('stamp-target');
					var mark = target.getElementsByTagName('span').item(0);
					function coordinate(value, size) {
						return Math.max(0, Math.min(100, Math.round(1000 * value / size) / 10));
					}
					function position(event) {
						var bounds = target.getBoundingClientRect();
						var x = coordinate(event.clientX - bounds.left, bounds.right - bounds.left);
						var y = coordinate(event.clientY - bounds.top, bounds.bottom - bounds.top);
						mark.style.left = x + '%';
						mark.style.top = y + '%';
						mark.style.msTransform = mark.style.transform = 'translate(-' + x + '%, -' + y + '%) rotate(-6deg)';
						if (event.type === 'click') {
							window.location.href = 'byond://?src=\ref[src];stamp=\ref[stamp_tool];x=' + x + ';y=' + y;
						}
					}
					target.onmousemove = target.onclick = position;
				})();
			</script>
		"}
	html += "[page_text]</div>[stamps]"
	return html

/obj/item/paper/proc/stamp_html(obj/item/tool, x, y)
	var/label = replacetext(tool.name, "'s rubber stamp", "")
	label = replacetext(label, " rubber stamp", "")
	var/ink = (istype(tool, /obj/item/clothing/ring/seal) || tool.icon_state == "stamp-deny") ? "vermillion" : "indigo"
	var/angle = "translate(-[x]%, -[y]%) rotate(-6deg)"
	return "<span class='paper-imprint [ink]' style='left:[x]%;top:[y]%;-ms-transform:[angle];transform:[angle]'>[html_encode(label)]</span>"

/obj/item/paper/proc/can_stamp(mob/living/user, obj/item/tool)
	if(QDELETED(src) || QDELETED(user) || QDELETED(tool) || !isliving(user) || user.incapacitated() || user.restrained() || user.get_active_hand() != tool)
		return FALSE
	if(!istype(tool, /obj/item/stamp) && !istype(tool, /obj/item/clothing/ring/seal))
		return FALSE
	if(istype(tool, /obj/item/stamp/clown) && user.mind?.assigned_role != "Clown")
		to_chat(user, SPAN_NOTICE("You are totally unable to use the stamp. HONK!"))
		return FALSE
	var/obj/item/target = src
	if(istype(loc, /obj/item/material/clipboard))
		var/obj/item/material/clipboard/board = loc
		if(board.toppaper != src)
			return FALSE
		target = board
	else if(istype(loc, /obj/item/paper_bundle))
		var/obj/item/paper_bundle/bundle = loc
		if(bundle.page < 1 || bundle.page > length(bundle.pages) || bundle.pages[bundle.page] != src)
			return FALSE
		target = bundle
	return target.loc == user || (isturf(target.loc) && user.Adjacent(target) && CanPhysicallyInteractWith(user, target))

/obj/item/paper/proc/place_stamp(mob/living/user, obj/item/tool, x, y)
	if(!isfinite(x) || !isfinite(y) || x < 0 || y < 0 || x > 100 || y > 100 || !can_stamp(user, tool))
		return
	var/window_name = name
	if(!apply_stamp(user, tool, round(x * 10) / 10, round(y * 10) / 10))
		return
	if(window_name != name)
		show_browser(user, "", "window=[window_name]")
	show_content(user)

/obj/item/paper/proc/apply_stamp(mob/living/user, obj/item/tool, x, y)
	stamp_marks += stamp_html(tool, x, y)
	LAZYADD(stamped, tool.type)
	var/state = "paper_[tool.icon_state]"
	// Keep the small world overlay on the parchment.
	var/dx = round(x * 0.04) - 2
	var/dy = 2 - round(y * 0.05)
	ico += state
	offset_x += dx
	offset_y += dy
	var/image/imprint = image('icons/obj/bureaucracy.dmi', state)
	imprint.pixel_x = dx
	imprint.pixel_y = dy
	AddOverlays(imprint)
	if(istype(loc, /obj/item/material/clipboard) || istype(loc, /obj/item/paper_bundle))
		loc.update_icon()
	playsound(src, 'sound/effects/stamp.ogg', 50, 1)
	to_chat(user, SPAN_NOTICE("You stamp the paper with your [tool.name]."))
	return TRUE

/obj/item/paper/proc/can_bundle()
	return TRUE

/obj/item/paper/proc/show_info(mob/user)
	return info


//For supply.
/obj/item/paper/manifest
	name = "supply manifest"


//For anomalies.
/obj/item/paper/anomaly_scan
	name = "anomaly scan result"

/*
 * Premade paper
 */
/obj/item/paper/spacer
	language = LANGUAGE_LOW_GOTHIC

/obj/item/paper/Court
	name = "Judgement"
	info = "For crimes as specified, the offender is sentenced to:<BR>\n<BR>\n"

/obj/item/paper/crumpled
	name = "paper scrap"
	icon_state = "scrap"

/obj/item/paper/crumpled/on_update_icon()
	return

/obj/item/paper/crumpled/bloody
	icon_state = "scrap_bloodied"

/obj/item/paper/exodus_armory
	name = "armory inventory"
	info = "<center>\[logo]<BR><b><large>NSS Exodus</large></b><BR><i><date></i><BR><i>Armoury Inventory - Revision <field></i></center><hr><center>Armoury</center><list>\[*]<b>Deployable barriers</b>: 4\[*]<b>Biohazard suit(s)</b>: 1\[*]<b>Biohazard hood(s)</b>: 1\[*]<b>Face Mask(s)</b>: 1\[*]<b>Extended-capacity emergency oxygen tank(s)</b>: 1\[*]<b>Bomb suit(s)</b>: 1\[*]<b>Bomb hood(s)</b>: 1\[*]<b>Security officer's jumpsuit(s)</b>: 1\[*]<b>Brown shoes</b>: 1\[*]<b>Handcuff(s)</b>: 14\[*]<b>R.O.B.U.S.T. cartridges</b>: 7\[*]<b>Flash(s)</b>: 4\[*]<b>Can(s) of pepperspray</b>: 4\[*]<b>Gas mask(s)</b>: 6<field></list><hr><center>Secure Armoury</center><list>\[*]<b>LAEP90 Perun energy guns</b>: 4\[*]<b>Stun Revolver(s)</b>: 1\[*]<b>Electrolaser(s)</b>: 4\[*]<b>Stun baton(s)</b>: 4\[*]<b>Airlock Brace</b>: 3\[*]<b>Maintenance Jack</b>: 1\[*]<b>Stab Vest(s)</b>: 3\[*]<b>Riot helmet(s)</b>: 3\[*]<b>Riot shield(s)</b>: 3\[*]<b>Corporate security heavy armoured vest(s)</b>: 4\[*]<b>Sinesias helmet(s)</b>: 4\[*]<b>Portable flasher(s)</b>: 3\[*]<b>Tracking implant(s)</b>: 4\[*]<b>Chemical implant(s)</b>: 5\[*]<b>Implanter(s)</b>: 2\[*]<b>Implant pad(s)</b>: 2\[*]<b>Locator(s)</b>: 1<field></list><hr><center>Tactical Equipment</center><list>\[*]<b>Implanter</b>: 1\[*]<b>Death Alarm implant(s)</b>: 7\[*]<b>Security radio headset(s)</b>: 4\[*]<b>Ablative vest(s)</b>: 2\[*]<b>Ablative helmet(s)</b>: 2\[*]<b>Ballistic vest(s)</b>: 2\[*]<b>Ballistic helmet(s)</b>: 2\[*]<b>Tear Gas Grenade(s)</b>: 7\[*]<b>Flashbang(s)</b>: 7\[*]<b>Beanbag Shell(s)</b>: 7\[*]<b>Stun Shell(s)</b>: 7\[*]<b>Illumination Shell(s)</b>: 7\[*]<b>W-T Remmington 29x shotgun(s)</b>: 2\[*]<b>NT Mk60 EW Halicon ion rifle(s)</b>: 2\[*]<b>Sinesias Industrial G40E laser carbine(s)</b>: 4\[*]<b>Flare(s)</b>: 4<field></list><hr><b>Warden (print)</b>:<field><b>Signature</b>:<br>"

/obj/item/paper/exodus_cmo
	name = "infirmary handover notes"
	info = "<center><i>For the relief on the morning watch</i></center><br>There are six men on the ward and seven names on the slate. The fellow from the winch room gave us his own name when he came round. Strike out the one we took from his coat.<br><br>The Sister has the key to the dispensary. Send for her if the man by the door wakes again. His wife is somewhere down in the holds and he has been asking for her all night.<br><br>I've left a little recaf in the pot. You may want to put it back on the stove."

/obj/item/paper/exodus_bartender
	name = "shotgun permit"
	info = "By leave of the House, the Tavern Keeper may keep this shotgun on the premises of the tavern. Carrying it beyond those premises renders the weapon liable to confiscation and the bearer to arrest."

/obj/item/paper/exodus_holodeck
	name = "holodeck disclaimer"
	info = "Bruises sustained in the holodeck can be healed simply by sleeping."

/obj/item/paper/workvisa
	name = "Imperial work permit"
	info = "<center><b><large>Warrant of Labour</large></b><br><i>By seal of the Adeptus Administratum</i></center><hr>The bearer is granted passage through Imperial ports for the term of the indenture. Upon arrival the master of works shall enter the bearer's particulars in the local register."
	desc = "A laminated labour permit bearing the stamp of the Administratum."

/obj/item/paper/workvisa/New()
	..()
	icon_state = "workvisa" //Has to be here or it'll assume default paper sprites.

/obj/item/paper/travelvisa
	name = "Imperial travel permit"
	info = "<center><b><large>Warrant of Passage</large></b><br><i>By seal of the Adeptus Administratum</i></center><hr>Let the bearer pass between the ports named in the margin on payment of the customary dues. The clerk at the port of disembarkation shall record the date of arrival below."
	desc = "A laminated travel document bearing the stamp of the Administratum."

/obj/item/paper/travelvisa/New()
	..()
	icon_state = "travelvisa"

/obj/item/paper/aromatherapy_disclaimer
	name = "aromatherapy disclaimer"
	info = "<I>The manufacturer and the retailer make no claims of the contained products' effacy.</I> <BR><BR><B>Use at your own risk.</B>"


#undef PAPER_CAMERA_DISTANCE
#undef PAPER_EYEBALL_DISTANCE

#undef PAPER_META
#undef PAPER_META_BAD
