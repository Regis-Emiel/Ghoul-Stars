/obj/item/passport
	name = "passport"
	icon = 'icons/obj/passport.dmi'
	icon_state = "passport"
	force = 3
	w_class = ITEM_SIZE_SMALL
	attack_verb = list("whipped")
	hitsound = 'sound/weapons/towelwhip.ogg'
	desc = "A passport. Its origin seems unknown."
	var/info
	var/fingerprint

/obj/item/passport/proc/set_info(mob/living/carbon/human/H)
	if(!istype(H))
		return
	var/singleton/cultural_info/culture = H.get_cultural_value(TAG_HOMEWORLD)
	var/pob = culture ? culture.name : "Unset"
	if(H.dna)
		fingerprint = md5(H.dna.uni_identity)
	else
		fingerprint = "N/A"
	info = "\icon[src] [src]:\nName: [H.real_name]\nSpecies: [H.get_species()]\nPronouns: [H.pronouns]\nAge: [H.age]\nPlace of Birth: [pob]\nFingerprint: [fingerprint]"

/obj/item/passport/attack_self(mob/user as mob)
	user.visible_message(
		SPAN_ITALIC("[user] opens and checks [src]."),
		SPAN_ITALIC("You open [src] and check for some main information."),
		SPAN_ITALIC("You hear the faint rustle of pages."),
		5
	)
	to_chat(user, info || SPAN_WARNING("[src] is completely blank!"))

/obj/item/passport/scg
	name = "\improper Imperial passport"
	icon_state = "passport_scg"
	desc = "A passport issued by the Administratum."

/obj/item/passport/earth
	name = "Imperial transit papers"
	icon_state = "passport_scg2"
	desc = "A sheaf of travel papers bearing the seals of several Imperial ports."

/obj/item/passport/venus
	name = "\improper Vostroyan passport"
	icon_state = "passport_scg2"
	desc = "A Vostroyan passport with a stiff cover and an embossed double-headed eagle."

/obj/item/passport/luna
	name = "\improper Holy Terra passport"
	icon_state = "passport_scg2"
	desc = "A passport bearing the seal of an Administratum office on Holy Terra."

/obj/item/passport/mars
	name = "\improper Sancor passport"
	icon_state = "passport_scg2"
	desc = "A passport issued on Sancor. The hive of origin is recorded below the bearer's particulars."

/obj/item/passport/phobos
	name = "\improper Phobos passport"
	icon_state = "passport_scg2"
	desc = "A transit document from Phobos, bearing the cog of Mars."

/obj/item/passport/ceres
	name = "\improper Ceres passport"
	icon_state = "passport_scg2"
	desc = "A Ceres travel document. The port stamps leave little room for the bearer's mark."

/obj/item/passport/pluto
	name = "\improper Pluto passport"
	icon_state = "passport_scg2"
	desc = "A passport issued at the outer limits of the Sol System, on Pluto."

/obj/item/passport/tiamat
	name = "\improper Thracian Primaris passport"
	icon_state = "passport_scg2"
	desc = "An Administratum passport from Thracian Primaris. Several pages are set aside for countersignatures."

/obj/item/passport/eos
	name = "\improper Gudrun passport"
	icon_state = "passport_scg2"
	desc = "A Gudrun passport with a view of Dorsay engraved inside the cover."

/obj/item/passport/ceti_epsilon
	name = "\improper Verghast passport"
	icon_state = "passport_scg2"
	desc = "A Verghast passport. The issuing hive has stamped its own seal beside the Imperial eagle."

/obj/item/passport/iolaus
	name = "\improper Eustis Majoris passport"
	icon_state = "passport_scg2"
	desc = "A passport issued in Petropolis. The paper has puckered under its waterproof cover."

/obj/item/passport/pirx
	name = "\improper Armageddon passport"
	icon_state = "passport_scg2"
	desc = "A travel document from Armageddon, with space for a convoy number and hive of destination."

/obj/item/passport/tadmor
	name = "\improper Tallarn passport"
	icon_state = "passport_scg2"
	desc = "A Tallarn passport. Fine sand has worked into the stitching along the spine."

/obj/item/passport/brahe
	name = "\improper Necromundan passport"
	icon_state = "passport_scg2"
	desc = "A Necromundan passport recording the bearer's hive and house of origin."

/obj/item/passport/saffar
	name = "\improper Valhallan passport"
	icon_state = "passport_scg2"
	desc = "A travel document from Valhalla. The stiff cover has cracked along the fold."

/obj/item/passport/south_gaia
	name = "\improper Ultramar transit warrant"
	icon_state = "passport_scg2"
	desc = "An Ultramar transit warrant with a separate leaf for the seals of the military authorities."

/obj/item/passport/iccg
	name = "\improper Tau passport"
	icon_state = "passport_iccg"
	desc = "A travel document issued by the Water Caste. The bearer's particulars are repeated in Low Gothic."

/obj/item/passport/north_gaia
	name = "\improper Calth passport"
	icon_state = "passport_iccg2"
	desc = "A passport from Calth bearing the stamp of the orbital docks."

/obj/item/passport/old_gaia
	name = "old Ultramar passport"
	icon_state = "passport"
	desc = "An old passport from Ultramar with several fresh endorsements sewn into the binding."

/obj/item/passport/terra
	name = "\improper Tau frontier pass"
	icon_state = "passport_iccg2"
	desc = "A Water Caste transit pass issued to a human travelling between Tau settlements."

/obj/item/passport/novayazemlya
	name = "colonial travel permit"
	icon_state = "passport_iccg2"
	desc = "A travel permit issued to a human settler under Tau rule."

/obj/item/passport/saveel
	name = "\improper Saveel passport"
	icon_state = "passport"
	desc = "A passport from Saveel, an isolationist frontier colony."

/obj/item/passport/magnitka
	name = "\improper Magnitka passport"
	icon_state = "passport"
	desc = "A passport issued by the independent colony of Magnitka."

/obj/item/passport/empiremohranda
	name = "\improper Mohranda passport"
	icon_state = "passport"
	desc = "A passport from the Empire of Mohranda, a frontier empire established on Lohrene and Mohranda, in the Luggust system."
