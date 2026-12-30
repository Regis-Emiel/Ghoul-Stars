/obj/item/documents
	name = "secret documents"
	desc = "\"Top Secret\" documents."
	icon = 'icons/obj/bureaucracy.dmi'
	icon_state = "docs_generic"
	item_state = "paper"
	throwforce = 0
	w_class = ITEM_SIZE_TINY
	throw_range = 1
	var/description_antag

/obj/item/documents/examine(mob/user)
	. = ..()
	if(description_antag)
		to_chat(user, description_antag)

/obj/item/documents/nanotrasen
	name = "secret imperial documents"
	desc = "A dispatch from the Ordo Xenos to the Landsraad, filed under Ghoul Stars, 17th packet. Three governors in the Ghoul Stars have returned the same answer to enquiries concerning the awakening of Necron tombs. 'No disturbance of the sort described has come to our attention.'"
	description_antag = "Pinned to the dispatch are six weeks of astropathic traffic from the affected worlds. The intervals between reports have fallen from eleven days to a matter of hours. Each governor has signed for receipt."
	icon_state = "docs_verified"

/obj/item/documents/scg/verified
	name = "secret government documents"
	desc = "The Landsraad offers its condolences on the death of the late Lord Trader and congratulates the successor on taking up the Warrant. The letter requests a full account of the House's first voyage under its new head."
	description_antag = "A clerk has enclosed the minutes of the succession hearing. 'The question of the present holder's whereabouts on the night in question is adjourned until the accounts are laid before the House.'"
	icon_state = "docs_verified"

/obj/item/documents/scg/brains
	name = "secret medical documents"
	desc = "Mortuary returns from three colonies in the Ghoul Stars. The same unidentified illness accounts for forty-seven deaths. A chirurgeon has underlined a curious observation. In seventeen cases the bodies showed no sign of decay when the graves were opened."
	description_antag = "The earliest death on each return is that of a passenger from the same research station. Someone has cut the station's name out of all three embarkation lists."
	icon_state = "docs_verified"

/obj/item/documents/scg/red
	name = "red secret documents"
	desc = "A red folio bearing the seal of the Ordo Xenos. It contains a warning to the Landsraad concerning Genestealer cults in the Ghoul Stars, together with a list of estates where entire households have disappeared from the tithe rolls."
	description_antag = "Several of the missing families turn up in the pay books of a single House. Beside each name the same hand has written 'Exempt from inspection by order of the factor.'"
	icon_state = "docs_red"

/obj/item/documents/scg/blue
	name = "blue secret documents"
	desc = "A private agreement between agents of the Landsraad and the Water Caste. While hostilities continue, the signatories will submit disputes over cargo and mineral rights to arbitration or settle them by duel."
	description_antag = "The Imperial copy ends at Article IX. A tenth article in the Water Caste copy grants prospecting rights on three worlds in the Ghoul Stars. The accompanying receipts show quarterly payments to the signatories."
	icon_state = "docs_blue"

/obj/item/documents/scgr
	name = "incriminating evidence"
	desc = "A packet of auction bills for xenos antiquities, each bearing the same small device in green wax. A key to the seals of the Landsraad identifies the buyers as members of several ostensibly rival Houses."
	description_antag = "The last bill carries the Lord Trader's private seal. The credit for the sale has been entered in the household accounts as chapel repairs. (OOC: Please notify an admin if you recover these papers.)"
	icon_state = "docs_verified"
