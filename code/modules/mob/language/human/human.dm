//base human language
/datum/language/human
	speech_verb = "says"
	whisper_verb = "whispers"
	colour = "solcom"
	flags = WHITELISTED
	shorthand = "???"
	space_chance = 40
	category = /datum/language/human

/datum/language/human/get_spoken_verb(msg_end)
	switch(msg_end)
		if("!")
			return pick("exclaims","shouts","yells")
		if("?")
			return ask_verb
	return speech_verb

/datum/language/human/get_random_name(gender)
	if (prob(80))
		if(gender==FEMALE)
			return capitalize(pick(GLOB.first_names_female)) + " " + capitalize(pick(GLOB.last_names))
		else
			return capitalize(pick(GLOB.first_names_male)) + " " + capitalize(pick(GLOB.last_names))
	else
		return ..()

/datum/language/proc/gothic_speech(message)
	if(!(name in list(LANGUAGE_LOW_GOTHIC, LANGUAGE_HIGH_GOTHIC, LANGUAGE_PROTO_GOTHIC, LANGUAGE_UNDERHIVE)))
		return message

	var/static/list/words = list(
		"jesus" = "Emperor", "christ" = "God-Emperor",
		"coffee" = "recaf", "coffees" = "recafs",
		"brandy" = "amasec", "brandies" = "amasecs",
		"cognac" = "amasec", "cognacs" = "amasecs",
		"cigarette" = "lho-stick", "cigarettes" = "lho-sticks",
		"radio" = "vox", "radios" = "vox sets",
		"pda" = "data-slate", "pdas" = "data-slates",
		"photo" = "pict", "photos" = "picts"
	)
	// Match the full invocation first, and leave links intact.
	var/static/regex/terms = regex(@"(?:https?://|www\.)\S+|\b(?:jesus\s+christ|" + jointext(words, "|") + @")\b", "gi")
	var/list/parts
	var/start = 1
	while(terms.Find(message))
		var/word = terms.match
		var/key = lowertext(word)
		var/replacement = words[key]
		if(!replacement)
			if(copytext(key, 1, 6) != "jesus")
				continue
			replacement = "God-Emperor"
		if(key != "pda" && key != "pdas")
			if(word == uppertext(word))
				replacement = uppertext(replacement)
			else if(word == capitalize(word))
				replacement = capitalize(replacement)
		if(!parts)
			parts = list()
		parts += copytext(message, start, terms.index)
		parts += replacement
		start = terms.index + length(word)
	if(!parts)
		return message
	parts += copytext(message, start)
	return jointext(parts, "")
