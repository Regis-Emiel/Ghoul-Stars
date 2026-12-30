/datum/preferences
	var/public_record = ""
	var/med_record = ""
	var/memory = ""
	var/email_addr = ""
	var/email_pass = ""

/datum/category_item/player_setup_item/background/records
	name = "Records"
	sort_order = 3

/datum/category_item/player_setup_item/background/records/load_character(datum/pref_record_reader/R)
	pref.public_record = R.read("public_record")
	pref.med_record = R.read("med_record")
	pref.memory = R.read("memory")
	pref.email_addr = R.read("email_addr")
	pref.email_pass = R.read("email_pass")

/datum/category_item/player_setup_item/background/records/save_character(datum/pref_record_writer/W)
	W.write("public_record", pref.public_record)
	W.write("med_record", pref.med_record)
	W.write("memory", pref.memory)
	W.write("email_addr", pref.email_addr)
	W.write("email_pass", pref.email_pass)

/datum/category_item/player_setup_item/background/records/content(mob/user)
	. = list()

	. += "<br><b>Ship's Register</b>"
	if (jobban_isbanned(user, "Records"))
		. += "[SPAN_WARNING("You are banned from using character records.")]"
	else
		.+= TBTN("set_public_record", TextPreview(pref.public_record, 40), "Public Entry")
		.+= TBTN("set_medical_records", TextPreview(pref.med_record, 40), "Medicae Record")

	. += "<br><b>Private Notes</b>"
	. += TBTN("set_memory", TextPreview(pref.memory, 40), "Personal Memory")

	. += "<br><b>Shipboard Correspondence</b>"
	. += TBTN("set_email_addr", pref.email_addr ? pref.email_addr : "(default)", "Cogitator Address")

	. += TBTN("set_email_pass", pref.email_pass ? "(set)" : "(random)", "Access Cipher")
	. = jointext(., "<br>")

/datum/category_item/player_setup_item/background/records/OnTopic(href,list/href_list, mob/user)
	if (href_list["set_public_record"])
		var/new_public = sanitize(input(user,"Public entry. Anyone can read your trade, title or former posting.",CHARACTER_PREFERENCE_INPUT_TITLE, html_decode(pref.public_record)) as message|null, MAX_PAPER_MESSAGE_LEN, extra = 0)
		if (!isnull(new_public) && !jobban_isbanned(user, "Records") && CanUseTopic(user))
			pref.public_record = new_public
		return TOPIC_REFRESH

	else if(href_list["set_medical_records"])
		var/new_medical = sanitize(input(user,"For Medicae staff. List any conditions, past injuries or augmetics.",CHARACTER_PREFERENCE_INPUT_TITLE, html_decode(pref.med_record)) as message|null, MAX_PAPER_MESSAGE_LEN, extra = 0)
		if(!isnull(new_medical) && !jobban_isbanned(user, "Records") && CanUseTopic(user))
			pref.med_record = new_medical
		return TOPIC_REFRESH

	else if(href_list["set_memory"])
		var/notes = sanitize(input(user,"Private reminders for Character > Notes.",CHARACTER_PREFERENCE_INPUT_TITLE, html_decode(pref.memory)) as message|null, MAX_PAPER_MESSAGE_LEN, extra = 0)
		if(!isnull(notes) && CanUseTopic(user))
			pref.memory = notes
		return TOPIC_REFRESH

	else if (href_list["set_email_pass"])
		var/value = input(user, "Choose a cipher of 4 to 16 characters. Leave blank for a random cipher.", "Access Cipher", pref.email_pass) as text|null
		if (isnull(value) || !CanUseTopic(user))
			return TOPIC_NOACTION
		if (value != "")
			var/clean = sanitize(value)
			var/chars = length(clean)
			if (chars < 4 || chars > 16)
				to_chat(user, SPAN_WARNING("Use 4 to 16 safe characters."))
				return TOPIC_NOACTION
			value = clean
		pref.email_pass = value
		return TOPIC_REFRESH

	else if (href_list["set_email_addr"])
		var/value = input(user, "Enter the part before @ or leave blank for an automatic address.", "Cogitator Address", pref.email_addr) as text|null
		if (isnull(value) || !CanUseTopic(user))
			return TOPIC_NOACTION
		if (value != "")
			var/clean = sanitize_for_email(value)
			var/chars = length(clean)
			if (chars < 4 || chars > 24)
				to_chat(user, SPAN_WARNING("Use 4 to 24 letters, digits or full stops."))
				return TOPIC_NOACTION
			value = clean
		pref.email_addr = value
		return TOPIC_REFRESH

	. =  ..()
