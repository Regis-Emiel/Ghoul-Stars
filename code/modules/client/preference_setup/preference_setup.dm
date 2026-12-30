#define TOPIC_UPDATE_PREVIEW 4
#define TOPIC_HARD_REFRESH   8 // use to force a browse() call, unblocking some rsc operations
#define TOPIC_REFRESH_UPDATE_PREVIEW (TOPIC_HARD_REFRESH|TOPIC_UPDATE_PREVIEW)

var/global/const/CHARACTER_PREFERENCE_INPUT_TITLE = "Character Preference"

/client/var/datum/browser/character_choice/active_character_choice

/proc/character_choice(mob/user, list/choices, message, title = CHARACTER_PREFERENCE_INPUT_TITLE, current)
	var/client/owner = user?.client
	if(!owner || !length(choices))
		return
	var/datum/browser/character_choice/menu = new(user, "character_choice", html_encode(title || CHARACTER_PREFERENCE_INPUT_TITLE), 460, 170 + min(9, length(choices)) * 32)
	owner.active_character_choice = menu
	var/slot = owner.prefs?.default_slot
	menu.show_choices(choices, message, current)
	var/deadline = world.time + 5 MINUTES
	while(!menu.finished && owner && owner.mob == user && owner.active_character_choice == menu && owner.prefs?.default_slot == slot && world.time < deadline)
		sleep(1)
	if(owner && owner.active_character_choice == menu)
		owner.active_character_choice = null
		close_browser(owner, "window=character_choice")
		if(user && owner.mob == user && owner.prefs?.default_slot == slot)
			. = menu.selection
	menu.user = null
	qdel(menu)

/datum/browser/character_choice
	var/list/options
	var/selection
	var/finished = FALSE

/datum/browser/character_choice/proc/show_choices(list/choices, message, current)
	// Keep the original values, including datums and associative keys, on the server.
	options = choices.Copy()
	var/selected = options.Find(current) || 1
	var/list/rows = list()
	for(var/i = 1 to length(options))
		rows += "<label><input type='radio' name='choice' value='[i]'[i == selected ? " checked" : ""]><span>[html_encode("[options[i]]")]</span></label>"
	use_character_window()
	window_options = replacetext(window_options, "focus=0", "focus=1")
	ref = src
	set_content({"
		<form class='character-section character-choice' data-source='\ref[src]'>
			<div id='choice-question'>[html_encode(message)]</div>
			<div class='choice-options' role='radiogroup' aria-labelledby='choice-question'>[jointext(rows, "")]</div>
			<div class='character-actions'>
				<button type='submit' class='character-primary'>OK</button>
				<a class='choice-cancel' href='byond://?src=\ref[src];close=1'>Cancel</a>
			</div>
		</form>
	"})
	open()

/datum/browser/character_choice/Topic(href, list/href_list)
	if(finished || !user || usr != user || user.client?.active_character_choice != src)
		return
	if(!href_list["close"])
		var/index = text2num(href_list["choice"])
		if(!isnum(index) || index != round(index) || index < 1 || index > length(options))
			return
		selection = options[index]
	finished = TRUE

/datum/category_group/player_setup_category/physical_preferences
	name = "Physical"
	sort_order = 1
	category_item_type = /datum/category_item/player_setup_item/physical

/datum/category_group/player_setup_category/physical_preferences/content(mob/user)
	var/preview = ""
	. = "<div class='character-layout'><div class='character-fields'>"
	for (var/datum/category_item/player_setup_item/physical/item in items)
		if (istype(item, /datum/category_item/player_setup_item/physical/preview))
			preview = item.content(user)
			continue
		. += "<section class='character-section'>"
		if (istype(item, /datum/category_item/player_setup_item/physical/basic))
			. += "<h2>Identity</h2>"
		. += "[item.content(user)]</section>"
	. += "</div><aside class='character-section character-preview'>[preview]</aside></div>"

/datum/category_group/player_setup_category/background_preferences
	name = "Background"
	sort_order = 2
	category_item_type = /datum/category_item/player_setup_item/background

/datum/category_group/player_setup_category/background_preferences/content(mob/user)
	. = ""
	for(var/datum/category_item/player_setup_item/player_setup_item in items)
		. += "[player_setup_item.content(user)]<br>"

/datum/category_group/player_setup_category/occupation_preferences
	name = "Occupation"
	sort_order = 3
	category_item_type = /datum/category_item/player_setup_item/occupation

/datum/category_group/player_setup_category/appearance_preferences
	name = "Roles"
	sort_order = 4
	category_item_type = /datum/category_item/player_setup_item/antagonism

/datum/category_group/player_setup_category/loadout_preferences
	name = "Loadout"
	sort_order = 6
	category_item_type = /datum/category_item/player_setup_item/loadout

/datum/category_group/player_setup_category/global_preferences
	name = "Global"
	sort_order = 7
	category_item_type = /datum/category_item/player_setup_item/player_global

/datum/category_group/player_setup_category/law_pref
	name = "Laws"
	sort_order = 8
	category_item_type = /datum/category_item/player_setup_item/law_pref

/datum/category_group/player_setup_category/proc/available_for(datum/preferences/pref)
	return TRUE

/datum/category_group/player_setup_category/law_pref/available_for(datum/preferences/pref)
	var/datum/species/species = all_species[pref.species]
	return species && species.has_organ[BP_POSIBRAIN]


/****************************
* Category Collection Setup *
****************************/
/datum/category_collection/player_setup_collection
	category_group_type = /datum/category_group/player_setup_category
	var/datum/preferences/preferences
	var/datum/category_group/player_setup_category/selected_category = null

/datum/category_collection/player_setup_collection/New(datum/preferences/preferences)
	src.preferences = preferences
	..()
	selected_category = categories[1]

/datum/category_collection/player_setup_collection/Destroy()
	preferences = null
	selected_category = null
	return ..()

/datum/category_collection/player_setup_collection/proc/sanitize_setup()
	for(var/datum/category_group/player_setup_category/PS in categories)
		PS.sanitize_setup()

/datum/category_collection/player_setup_collection/proc/load_character(datum/pref_record_reader/R)
	for(var/datum/category_group/player_setup_category/PS in categories)
		PS.load_character(R)

/datum/category_collection/player_setup_collection/proc/save_character(datum/pref_record_writer/W)
	for(var/datum/category_group/player_setup_category/PS in categories)
		PS.save_character(W)

/datum/category_collection/player_setup_collection/proc/load_preferences(datum/pref_record_reader/R)
	for(var/datum/category_group/player_setup_category/PS in categories)
		PS.load_preferences(R)

/datum/category_collection/player_setup_collection/proc/save_preferences(datum/pref_record_writer/W)
	for(var/datum/category_group/player_setup_category/PS in categories)
		PS.save_preferences(W)

/datum/category_collection/player_setup_collection/proc/header()
	var/dat = ""
	if(selected_category && !selected_category.available_for(preferences))
		selected_category = categories[1]
	for(var/datum/category_group/player_setup_category/PS in categories)
		if(!PS.available_for(preferences))
			continue
		if(PS == selected_category)
			dat += "<span class='character-active-tab' aria-current='page'>[PS.name]</span> "
		else
			dat += "<a href='byond://?src=\ref[src];category=\ref[PS]'>[PS.name]</a> "
	return dat

/datum/category_collection/player_setup_collection/proc/content(mob/user)
	if(selected_category)
		return selected_category.content(user)

/datum/category_collection/player_setup_collection/Topic(href,list/href_list)
	if(..())
		return 1
	var/mob/user = usr
	if(!user.client)
		return 1

	if(href_list["category"])
		var/datum/category_group/player_setup_category/category = locate(href_list["category"])
		if(category && (category in categories) && category.available_for(preferences))
			selected_category = category
		. = 1

	if(.)
		user.client.prefs.update_setup_window(user)

/**************************
* Category Category Setup *
**************************/
/datum/category_group/player_setup_category
	var/sort_order = 0
	var/item_wrap_index

/datum/category_group/player_setup_category/dd_SortValue()
	return sort_order

/datum/category_group/player_setup_category/proc/sanitize_setup()
	for(var/datum/category_item/player_setup_item/player_setup_item in items)
		player_setup_item.sanitize_preferences()
	for(var/datum/category_item/player_setup_item/player_setup_item in items)
		player_setup_item.sanitize_character()

/datum/category_group/player_setup_category/proc/load_character(savefile/S)
	for(var/datum/category_item/player_setup_item/player_setup_item in items)
		player_setup_item.load_character(S)

/datum/category_group/player_setup_category/proc/save_character(savefile/S)
	// Sanitize all data, then save it
	for(var/datum/category_item/player_setup_item/player_setup_item in items)
		player_setup_item.sanitize_character()
	for(var/datum/category_item/player_setup_item/player_setup_item in items)
		player_setup_item.save_character(S)

/datum/category_group/player_setup_category/proc/load_preferences(savefile/S)
	for(var/datum/category_item/player_setup_item/player_setup_item in items)
		player_setup_item.load_preferences(S)

/datum/category_group/player_setup_category/proc/save_preferences(savefile/S)
	for(var/datum/category_item/player_setup_item/player_setup_item in items)
		player_setup_item.sanitize_preferences()
	for(var/datum/category_item/player_setup_item/player_setup_item in items)
		player_setup_item.save_preferences(S)

/datum/category_group/player_setup_category/proc/content(mob/user)
	. = "<table style='width:100%'><tr style='vertical-align:top'><td style='width:50%'>"
	var/current = 0
	var/wrap_index = item_wrap_index || length(items) / 2
	for(var/datum/category_item/player_setup_item/player_setup_item in items)
		if(wrap_index && current++ >= wrap_index)
			wrap_index = 0
			. += "</td><td></td><td style='width:50%'>"
		. += "[player_setup_item.content(user)]<br>"
	. += "</td></tr></table>"

/datum/category_group/player_setup_category/occupation_preferences/content(mob/user)
	for(var/datum/category_item/player_setup_item/player_setup_item in items)
		. += "[player_setup_item.content(user)]<br>"

/**********************
* Category Item Setup *
**********************/
/datum/category_item/player_setup_item
	var/sort_order = 0
	var/datum/preferences/pref

/datum/category_item/player_setup_item/New()
	..()
	var/datum/category_collection/player_setup_collection/psc = category.collection
	pref = psc.preferences

/datum/category_item/player_setup_item/Destroy()
	pref = null
	return ..()

/datum/category_item/player_setup_item/dd_SortValue()
	return sort_order

/*
* Called when the item is asked to load per character settings
*/
/datum/category_item/player_setup_item/proc/load_character(datum/pref_record_reader/R)
	return

/*
* Called when the item is asked to save per character settings
*/
/datum/category_item/player_setup_item/proc/save_character(datum/pref_record_writer/W)
	return

/*
* Called when the item is asked to load user/global settings
*/
/datum/category_item/player_setup_item/proc/load_preferences(datum/pref_record_reader/R)
	return

/*
* Called when the item is asked to save user/global settings
*/
/datum/category_item/player_setup_item/proc/save_preferences(datum/pref_record_writer/W)
	return

/datum/category_item/player_setup_item/proc/content()
	return

/datum/category_item/player_setup_item/proc/sanitize_character()
	return

/datum/category_item/player_setup_item/proc/sanitize_preferences()
	return

/datum/category_item/player_setup_item/Topic(href,list/href_list)
	if(..())
		return 1
	var/mob/pref_mob = preference_mob()
	if(!pref_mob || !pref_mob.client)
		return 1
	// If the usr isn't trying to alter their own mob then they must instead be an admin
	if(usr != pref_mob && !check_rights(R_ADMIN, 0, usr))
		return 1

	. = OnTopic(href, href_list, usr)

	// The user might have joined the game or otherwise had a change of mob while tweaking their preferences.
	pref_mob = preference_mob()
	if(!pref_mob || !pref_mob.client)
		return 1

	if (. & TOPIC_UPDATE_PREVIEW)
		pref_mob.client.prefs.preview_icon = null
	if (. & TOPIC_HARD_REFRESH)
		pref_mob.client.prefs.open_setup_window(usr)
	else if (. & TOPIC_REFRESH)
		pref_mob.client.prefs.update_setup_window(usr)

/datum/category_item/player_setup_item/CanUseTopic(mob/user)
	return 1

/datum/category_item/player_setup_item/proc/OnTopic(href,list/href_list, mob/user)
	return TOPIC_NOACTION

/datum/category_item/player_setup_item/proc/preference_mob()
	if(!pref.client)
		for(var/client/C)
			if(C.ckey == pref.client_ckey)
				pref.client = C
				break

	if(pref.client)
		return pref.client.mob

/datum/category_item/player_setup_item/proc/preference_species()
	return all_species[pref.species] || all_species[SPECIES_HUMAN]
