/obj/item/plushbomb
	name = "kitten plush"
	desc = "A plushie of a cute kitten! Watch as it purrs it's way right into your heart."
	icon = 'icons/obj/toy.dmi'
	icon_state = "kittenplushie"
	var/phrase
	var/last_words = "Meow"

/obj/item/plushbomb/Initialize()
	. = ..()
	GLOB.listening_objects += src

/obj/item/plushbomb/Destroy()
	GLOB.listening_objects -= src
	return ..()

/obj/item/plushbomb/attack_self(mob/user)
	if (user.a_intent == I_HELP)
		user.visible_message(SPAN_NOTICE("\The [user] hugs [src]!"), SPAN_NOTICE("You hug [src]!"))
	else if (user.a_intent == I_GRAB)
		if (!phrase)
			phrase = sanitize_phrase(input("Choose activation phrase:") as text)
			to_chat(user, SPAN_NOTICE("You set the activation phrase to be '[phrase]'."))
		else
			user.visible_message(SPAN_WARNING("\The [user] attempts to strangle [src]!"), SPAN_WARNING("You attempt to strangle [src]!"))
	else if (user.a_intent == I_HURT)
		user.visible_message(SPAN_WARNING("\The [user] punches [src]!"), SPAN_WARNING("You punch [src]!"))
	else
		user.visible_message(SPAN_NOTICE("\The [user] pokes [src]."), SPAN_NOTICE("You poke [src]."))

/obj/item/plushbomb/hear_talk(mob/M, msg)
	if (!phrase)
		return
	if (findtext(sanitize_phrase(msg), phrase))
		addtimer(new Callback(src, PROC_REF(activate)), 5 SECONDS)
		audible_message(SPAN_DANGER("\The [src] begins to beep ominously, letting out a loud '[last_words]'!"))
		playsound(loc, 'sound/weapons/armbomb.ogg', 75, 1, -3)

/obj/item/plushbomb/proc/sanitize_phrase(phrase)
	var/list/replacechars = list("'" = "","\"" = "",">" = "","<" = "","(" = "",")" = "")
	return replace_characters(phrase, replacechars)

/obj/item/plushbomb/proc/activate()
	explosion(src.loc, 3, EX_ACT_HEAVY)
	qdel(src)

/obj/item/plushbomb/get_antag_info()
	. = ..()
	. += "Set an activation phrase by using the plush on grab intent. Upon hearing the trigger phrase, the plush will explode after a 5 second countdown."

/obj/item/plushbomb/nymph
	name = "seedling plush"
	desc = "A little green seedling sewn from felt. Somebody has given it a very solemn face."
	icon_state = "nymphplushie"
	last_words = "Chirp"

/obj/item/plushbomb/spider
	name = "spider plush"
	desc = "A plushie of a fuzzy spider! It has eight legs - all the better to hug you with."
	icon_state = "spiderplushie"
	last_words = "Chitter"

/obj/item/plushbomb/carp
	name = "carp plush"
	desc = "A plush purple space carp. Less threatening than the real thing."
	icon_state = "carp-purple"
	last_words = "Gnash"

/obj/item/plushbomb/carp/gold
	desc = "A plush golden space carp. Less threatening than the real thing."
	icon_state = "carp-gold"

/obj/item/plushbomb/carp/pink
	desc = "A plush pink space carp. Less threatening than the real thing."
	icon_state = "carp-pink"

/obj/item/plushbomb/corgi
	name = "corgi plush"
	desc = "A plush corgi. Being tiny makes it cuter."
	icon_state = "corgi"
	last_words = "Bark"

/obj/item/plushbomb/corgi/bow
	desc = "A plush corgi with a little bow on its head. Being tiny makes it cuter."
	icon_state = "corgi-bow"

/obj/item/plushbomb/deer
	name = "deer plush"
	desc = "A plush deer. Somehow still majestic."
	icon_state = "deer"
	last_words = "Bleat"

/obj/item/plushbomb/squid
	name = "squid plush"
	desc = "A plush blue squid. Tentacular."
	icon_state = "squid-blue"
	last_words = "Squish"

/obj/item/plushbomb/squid/orange
	name = "squid plush"
	desc = "A plush orange squid. Tentacular."
	icon_state = "squid-orange"

/obj/item/plushbomb/thoom
	name = "th'oom plush"
	desc = "A plush Th'oom with big, button eyes. It smells like mushrooms."
	icon_state = "thoomplushie"
	last_words = "Q'moo"
