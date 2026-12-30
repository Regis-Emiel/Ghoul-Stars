/obj/item/clothing/suit/armor/grim/toggle/labcoat
	name = "medicae labcoat"
	desc = "A standard medicae suit that protects against bacterial and radiological hazards."
	icon_state = "labcoat"
	blood_overlay_type = "coat"
	body_parts_covered = ARMS|LEGS
	allowed = list(/obj/item/device/scanner/gas,/obj/item/stack/medical,/obj/item/reagent_containers/dropper,/obj/item/reagent_containers/syringe,/obj/item/reagent_containers/hypospray,/obj/item/device/scanner/health,/obj/item/device/flashlight/pen,/obj/item/reagent_containers/glass/bottle,/obj/item/reagent_containers/glass/beaker,/obj/item/reagent_containers/pill,/obj/item/storage/pill_bottle,/obj/item/paper)
	accessories = list(/obj/item/clothing/accessory/armor_plate/paddingbio)
	armor = list(
		bio = ARMOR_BIO_FIFTY,
		rad = ARMOR_RAD_THIRTY+20
		)

/obj/item/clothing/suit/armor/grim/toggle/labcoat/cmo
	name = "senior medicae's lab coat"
	desc = "A surgeon's coat dyed a deeper blue than the usual infirmary issue."
	icon_state = "labcoat_cmo"

/obj/item/clothing/suit/armor/grim/toggle/labcoat/cmoalt
	name = "Biologis lab coat"
	desc = "A laboratory coat with blue facings denoting the senior officer of the infirmary."
	icon_state = "labcoat_cmoalt"

/obj/item/clothing/suit/armor/grim/toggle/labcoat/mad
	name = "The Mad's labcoat"
	desc = "It makes you look capable of konking someone on the noggin and shooting them into space."
	icon_state = "labgreen"

/obj/item/clothing/suit/armor/grim/toggle/labcoat/genetics
	name = "geneticist labcoat"
	desc = "A suit that protects against minor chemical spills. Has a blue stripe on the shoulder."
	icon_state = "labcoat_gen"

/obj/item/clothing/suit/armor/grim/toggle/labcoat/chemist
	name = "pharmacist labcoat"
	desc = "A suit that protects against minor chemical spills. Has an orange stripe on the shoulder."
	icon_state = "labcoat_chem"

/obj/item/clothing/suit/armor/grim/toggle/labcoat/virologist
	name = "virologist labcoat"
	desc = "A suit that protects against minor chemical spills. Offers slightly more protection against biohazards than the standard model. Has a green stripe on the shoulder."
	icon_state = "labcoat_vir"

/obj/item/clothing/suit/armor/grim/toggle/labcoat/blue
	name = "blue-edged labcoat"
	desc = "A suit that protects against minor chemical spills. This one has blue trim."
	icon_state = "blue_edge_labcoat"

/obj/item/clothing/suit/armor/grim/toggle/labcoat/coat
	name = "coat"
	desc = "A cozy overcoat."
	color = "#292929"

/obj/item/clothing/suit/armor/grim/toggle/labcoat/xyn_machine
	name = "\improper Sinesias Specimen Service labcoat"
	desc = "A stiff laboratory coat cut for an augmetic frame. The trim is in the blue and purple of the Sinesias Specimen Service."
	icon_state = "labcoat_xy"
	species_restricted = list(SPECIES_IPC)

/obj/item/clothing/suit/armor/grim/toggle/labcoat/foundation
	name = "infirmary lab coat"
	desc = "A white laboratory coat with the infirmary seal stencilled across the back."
	icon_state = "labcoat_foundation"

/obj/item/clothing/suit/armor/grim/toggle/labcoat/science
	name = "Explorator lab coat"
	desc = "A spill-resistant coat with the green edging of an Explorator expedition."
	icon_state = "labcoat_TL"

/obj/item/clothing/suit/armor/grim/toggle/labcoat/science/ec
	name = "shipboard lab coat"
	desc = "A spill-resistant laboratory coat with purple stripes on the shoulders."
	icon_state = "labcoat_tox"

/obj/item/clothing/suit/armor/grim/toggle/labcoat/science/nanotrasen
	name = "\improper Sinesias labcoat"
	desc = "A spill-resistant coat with the red shoulder stripe and cuffs of the Sinesias guild."
	icon_state = "labcoat_nt"

/obj/item/clothing/suit/armor/grim/toggle/labcoat/science/heph
	name = "\improper Vostroyan labcoat"
	desc = "A Vostroyan laboratory coat with cyan edging. The cloth resists minor chemical spills."
	icon_state = "labcoat_heph"

/obj/item/clothing/suit/armor/grim/toggle/labcoat/science/zeng
	name = "\improper Sinesias Medical labcoat"
	desc = "A spill-resistant coat with the cyan trim of Sinesias Medical."
	icon_state = "labcoat_zeng"

/obj/item/clothing/suit/armor/grim/toggle/labcoat/science/morpheus
	name = "Sinesias Rook lab coat"
	desc = "A grey-trimmed coat from the prosthetics workshops of Sinesias Rook. The fabric resists minor chemical spills."
	icon_state = "labcoat_morpheus"

/obj/item/clothing/suit/armor/grim/toggle/labcoat/science/xynergy
	name = "\improper Sinesias Specimen Service labcoat"
	desc = "A spill-resistant coat in the magenta and cyan of the Sinesias Specimen Service."
	icon_state = "labcoat_xynergy"

/obj/item/clothing/suit/armor/grim/toggle/labcoat/science/dais
	name = "\improper Sinesias Data Services labcoat"
	desc = "A blue-trimmed laboratory coat bearing the mark of Sinesias Data Services. The tool pockets are reinforced and \
	a fine insulating thread runs through the weave to guard against static."
	icon_state = "labcoat_dais"
	armor = list(
		melee = ARMOR_MELEE_BASIC
	)//They don't need to protect against the environment very much.
	siemens_coefficient = 0.5 //These guys work with electronics. Sinesias Data Services's labcoats shouldn't conduct very well.


/obj/item/clothing/suit/armor/grim/toggle/labcoat/science/bishop
	name = "\improper Sinesias Rook labcoat"
	desc = "A labcoat themed after the prosthetics provided by Sinesias Rook."
	icon_state = "labcoat_bish"

/obj/item/clothing/suit/armor/grim/toggle/labcoat/rd
	name = "research director's labcoat"
	desc = "A long coat in green and black, issued to the master of a shipboard laboratory."
	icon_state = "labcoat_rd"

/obj/item/clothing/suit/armor/grim/toggle/labcoat/rd/nanotrasen
	name = "Sinesias director's lab coat"
	desc = "A long coat in the red and black of the Sinesias guild's directors."
	icon_state = "labcoat_rd_nt"

/obj/item/clothing/suit/armor/grim/toggle/labcoat/rd/heph
	name = "Vostroyan director's lab coat"
	desc = "A long Vostroyan laboratory coat with cyan and black facings."
	icon_state = "labcoat_rd_heph"

/obj/item/clothing/suit/armor/grim/toggle/labcoat/rd/zeng
	name = "Sinesias Medical director's lab coat"
	desc = "A long laboratory coat with the cyan and black trim of a Sinesias Medical director."
	icon_state = "labcoat_rd_zeng"

/obj/item/clothing/suit/armor/grim/toggle/labcoat/rd/ec
	name = "chief science officer's labcoat"
	desc = "A spill-resistant coat with purple shoulder stripes and a matching border at the cuffs."
	icon_state = "labcoat_cso"
