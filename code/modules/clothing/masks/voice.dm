/obj/item/voice_changer
	name = "voice changer"
	desc = "A voice scrambling module. If you can see this, report it as a bug on the tracker."
	var/voice //If set and item is present in mask/suit, this name will be used for the wearer's speech.
	var/active
	var/weakref/imitated_voice

/obj/item/voice_changer/proc/configure_voice(label)
	voice = label
	imitated_voice = imitated_person(label)

/obj/item/clothing/mask/chameleon/voice
	name = "gas mask"
	flags_inv = HIDEFACE
	desc = "A face-covering mask that can be connected to an air supply. It seems to house some odd electronics."
	var/obj/item/voice_changer/changer
	origin_tech = list(TECH_ESOTERIC = 4)

/obj/item/clothing/mask/chameleon/voice/verb/Toggle_Voice_Changer()
	set category = "Actions"
	set src in usr

	changer.active = !changer.active
	to_chat(usr, SPAN_NOTICE("You [changer.active ? "enable" : "disable"] the voice-changing module in \the [src]."))

/obj/item/clothing/mask/chameleon/voice/verb/Set_Voice(name as text)
	set category = "Actions"
	set src in usr

	var/voice = sanitize(name, MAX_NAME_LEN)
	if(!voice || !length(voice)) return
	changer.configure_voice(voice)
	to_chat(usr, SPAN_NOTICE("You are now mimicking <B>[changer.voice]</B>."))

/obj/item/clothing/mask/chameleon/voice/New()
	..()
	changer = new(src)
