/datum/preferences
	var/exploit_record = ""

/datum/category_item/player_setup_item/antagonism/basic
	name = "Setup"
	sort_order = 2

/datum/category_item/player_setup_item/antagonism/basic/load_character(datum/pref_record_reader/R)
	pref.exploit_record = R.read("exploit_record")

/datum/category_item/player_setup_item/antagonism/basic/save_character(datum/pref_record_writer/W)
	W.write("exploit_record", pref.exploit_record)

/datum/category_item/player_setup_item/antagonism/basic/content(mob/user)
	. +="Exploitable information:<br>"
	if(jobban_isbanned(user, "Records"))
		. += "<b>You are banned from using character records.</b><br>"
	else
		. +="<a href='byond://?src=\ref[src];exploitable_record=1'>[TextPreview(pref.exploit_record,40)]</a><br>"

/datum/category_item/player_setup_item/antagonism/basic/OnTopic(href,list/href_list, mob/user)
	if(href_list["exploitable_record"])
		var/exploitmsg = sanitize(input(user,"Set exploitable information about you here.","Exploitable Information", html_decode(pref.exploit_record)) as message|null, MAX_PAPER_MESSAGE_LEN, extra = 0)
		if(!isnull(exploitmsg) && !jobban_isbanned(user, "Records") && CanUseTopic(user))
			pref.exploit_record = exploitmsg
			return TOPIC_REFRESH

	return ..()
