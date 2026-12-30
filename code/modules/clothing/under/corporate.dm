//TORCH CORPORATE UNIFORMS - DO NOT ADD NEW UNIFORMS TO UNIFORM.DMI - TORCH CORPORATE UNIFORMS GO IN CORPORATE.DMI

//EXO
/obj/item/clothing/under/rank/guard
	name = "green household guard uniform"
	desc = "A heavy green uniform worn by guards in household service."
	icon_state = "guard"
	item_state = "w_suit"
	worn_state = "guard"
	armor = list(
		melee = ARMOR_MELEE_PRIMAL
		)
	siemens_coefficient = 0.9
	item_icons = list(slot_w_uniform_str = 'icons/mob/onmob/onmob_under_corporate.dmi')
	gender_icons = 1

/obj/item/clothing/under/rank/scientist
	name = "household shirt and trousers"
	desc = "A shirt and trousers of treated cloth. The weave offers some protection from contamination."
	icon_state = "smock"
	item_state = "w_suit"
	worn_state = "smock"
	permeability_coefficient = 0.50
	armor = list(
		bio = ARMOR_BIO_THIRTY
		)
	item_icons = list(slot_w_uniform_str = 'icons/mob/onmob/onmob_under_corporate.dmi')
	gender_icons = 1
	accessories = list(/obj/item/clothing/accessory/tunic)

/obj/item/clothing/under/rank/scientist/executive
	name = "household dress shirt and trousers"
	desc = "A fine set of household livery made from cloth treated against contamination."
	icon_state = "smockexec"
	worn_state = "smockexec"
	accessories = list(/obj/item/clothing/accessory/tunic/exec)

/obj/item/clothing/under/rank/ntwork
	name = "beige and green coveralls"
	desc = "A pair of beige coveralls made of a strong, canvas-like fabric."
	icon_state = "work"
	item_state = "lb_suit"
	worn_state = "work"
	armor = list(
		melee = ARMOR_MELEE_BASIC,
		bio = ARMOR_BIO_THIRTY
		)
	item_icons = list(slot_w_uniform_str = 'icons/mob/onmob/onmob_under_corporate.dmi')
	gender_icons = 1

/obj/item/clothing/under/rank/ntpilot
	name = "green flight suit"
	desc = "A green flight suit with three household badges sewn to the sleeves."
	icon_state = "pilot"
	item_state = "g_suit"
	worn_state = "pilot"
	item_icons = list(slot_w_uniform_str = 'icons/mob/onmob/onmob_under_corporate.dmi')
	gender_icons = 1

/obj/item/clothing/under/suit_jacket/corp
	name = "household officer's suit"
	desc = "A tailored shirt and trousers in the colours of the House."
	icon_state = "suit"
	item_state = "bl_suit"
	worn_state = "suit"
	accessories = list(/obj/item/clothing/accessory/toggleable/corpjacket, /obj/item/clothing/accessory/corptie)
	item_icons = list(slot_w_uniform_str = 'icons/mob/onmob/onmob_under_corporate.dmi')
	gender_icons = 1

//Necromundan
/obj/item/clothing/under/rank/guard/nanotrasen
	name = "red guild guard uniform"
	desc = "A tough red uniform issued to guards under contract to Sinesias."
	icon_state = "guard_nt"
	worn_state = "guard_nt"

/obj/item/clothing/under/rank/scientist/nanotrasen
	name = "\improper Sinesias polo and pants"
	desc = "A polo and trousers issued to Guild Sinesias staff."
	icon_state = "smock_nt"
	worn_state = "smock_nt"
	accessories = list(/obj/item/clothing/accessory/tunic/nanotrasen)

/obj/item/clothing/under/rank/scientist/executive/nanotrasen
	name = "\improper Sinesias polo and pants"
	desc = "A dress shirt and trousers in treated cloth, cut in the colours of the Sinesias guild."
	icon_state = "smockexec_nt"
	worn_state = "smockexec_nt"
	accessories = list(/obj/item/clothing/accessory/tunic/exec/nanotrasen)

/obj/item/clothing/under/rank/ntwork/nanotrasen
	name = "beige and red coveralls"
	icon_state = "work_nt"
	worn_state = "work_nt"

/obj/item/clothing/under/rank/ntpilot/nanotrasen
	name = "red flight suit"
	desc = "A red flight suit with the marks of the Sinesias guild sewn to the sleeves."
	icon_state = "pilot_nt"
	item_state = "r_suit"
	worn_state = "pilot_nt"
	item_icons = list(slot_w_uniform_str = 'icons/mob/onmob/onmob_under_corporate.dmi')

/obj/item/clothing/under/suit_jacket/corp/nanotrasen
	name = "\improper Sinesias executive suit"
	desc = "A shirt and trousers cut to the measure of a senior guild factor."
	icon_state = "suit_nt"
	worn_state = "suit_nt"
	accessories = list(/obj/item/clothing/accessory/toggleable/corpjacket/nanotrasen, /obj/item/clothing/accessory/corptie/nanotrasen)

//Heph. Industries
/obj/item/clothing/under/rank/guard/heph
	name = "cyan guild guard uniform"
	desc = "A durable cyan uniform issued to the guards of Sinesias Industrial."
	icon_state = "guard_heph"
	worn_state = "guard_heph"

/obj/item/clothing/under/rank/scientist/heph
	name = "\improper Sinesias Industrial polo and pants"
	desc = "A shirt and trousers bearing the stamp of the guild's industrial workshops."
	icon_state = "smock_heph"
	worn_state = "smock_heph"
	accessories = list(/obj/item/clothing/accessory/tunic/heph)

/obj/item/clothing/under/rank/scientist/executive/heph
	name = "\improper Sinesias Industrial polo and pants"
	desc = "A finely woven set of Sinesias Industrial livery treated against contamination."
	icon_state = "smockexec_heph"
	worn_state = "smockexec_heph"
	accessories = list(/obj/item/clothing/accessory/tunic/exec/heph)

/obj/item/clothing/under/rank/ntwork/heph
	name = "grey and cyan coveralls"
	icon_state = "work_heph"
	worn_state = "work_heph"

/obj/item/clothing/under/rank/ntpilot/heph
	name = "cyan flight suit"
	desc = "A cyan flight suit with the marks of Sinesias Industrial stitched on the sleeves."
	icon_state = "pilot_heph"
	worn_state = "pilot_heph"
	item_icons = list(slot_w_uniform_str = 'icons/mob/onmob/onmob_under_corporate.dmi')

/obj/item/clothing/under/suit_jacket/corp/heph
	name = "\improper Sinesias Industrial executive suit"
	desc = "A tailored suit issued to senior factors of Sinesias Industrial."
	icon_state = "suit_heph"
	worn_state = "suit_heph"
	accessories = list(/obj/item/clothing/accessory/toggleable/corpjacket/heph, /obj/item/clothing/accessory/corptie/heph)

//Zeng-Hu
/obj/item/clothing/under/rank/scientist/zeng
	name = "\improper Sinesias Medical polo and pants"
	desc = "A polo and trousers issued to the guild's medical supply staff."
	icon_state = "smock_zeng"
	worn_state = "smock_zeng"
	accessories = list(/obj/item/clothing/accessory/tunic/zeng)

/obj/item/clothing/under/rank/scientist/executive/zeng
	name = "\improper Sinesias Medical polo and pants"
	desc = "A fine shirt and trousers treated against contamination and marked for Sinesias Medical."
	icon_state = "smockexec_zeng"
	worn_state = "smockexec_zeng"
	accessories = list(/obj/item/clothing/accessory/tunic/exec/zeng)

/obj/item/clothing/under/rank/ntwork/zeng
	name = "beige and gold coveralls"
	icon_state = "work_zeng"
	worn_state = "work_zeng"

/obj/item/clothing/under/suit_jacket/corp/zeng
	name = "\improper Sinesias Medical executive suit"
	desc = "A tailored suit cut in the colours of Sinesias Medical."
	icon_state = "suit_zeng"
	worn_state = "suit_zeng"
	accessories = list(/obj/item/clothing/accessory/toggleable/corpjacket/zeng, /obj/item/clothing/accessory/corptie/zeng)

//Bishop
/obj/item/clothing/under/rank/roboticist/bishop
	name = "\improper Sinesias Rook robotics jumpsuit"
	desc = "A jumpsuit themed to match the prosthetics provided by Sinesias Rook."
	icon_state = "jump_bish"
	worn_state = "jump_bish"
	item_icons = list(slot_w_uniform_str = 'icons/mob/onmob/onmob_under_corporate.dmi')

	gender_icons = 1
