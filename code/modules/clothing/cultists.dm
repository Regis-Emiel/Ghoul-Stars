/obj/item/clothing/mask/khorne
	name = "horned mask of Khorne"
	desc = "A brass faceplate framed by two curling horns and a dark red cowl."
	icon = 'icons/map_project/port/khorne_cultists.dmi'
	icon_state = "Khornemask_icon"
	item_state = "culthood"
	item_icons = list(slot_wear_mask_str = 'icons/map_project/port/khorne_cultists.dmi')
	item_state_slots = list(slot_wear_mask_str = "Khornemask")
	flags_inv = HIDEEARS|HIDEEYES|HIDEFACE|BLOCKHAIR

/obj/item/clothing/suit/khorne
	name = "Khornate robes"
	desc = "Heavy crimson cloth hangs from a pair of dark metal pauldrons."
	icon = 'icons/map_project/port/khorne_cultists.dmi'
	icon_state = "Khornerobe_icon"
	item_state = "cultrobes"
	item_icons = list(slot_wear_suit_str = 'icons/map_project/port/khorne_cultists.dmi')
	item_state_slots = list(slot_wear_suit_str = "Khornerobe")

/obj/item/clothing/gloves/khorne
	name = "Khornate bracers"
	desc = "A pair of broad brass bands worn around the wrists."
	icon = 'icons/map_project/port/khorne_cultists.dmi'
	icon_state = "Khornebracers"
	item_state = "bgloves"
	item_icons = list(slot_gloves_str = 'icons/map_project/port/khorne_cultists.dmi')
	item_state_slots = list(slot_gloves_str = "Khornebracers")

/obj/item/clothing/khorne_belt
	name = "Khornate belt"
	desc = "A narrow black belt with a heavy brass clasp."
	icon = 'icons/map_project/port/khorne_cultists.dmi'
	icon_state = "Khornebelt"
	item_state = "bgloves"
	item_icons = list(slot_belt_str = 'icons/map_project/port/khorne_cultists.dmi')
	item_state_slots = list(slot_belt_str = "Khornebelt")
	slot_flags = SLOT_BELT

/obj/item/clothing/suit/armor/grim/cult/bloodpact/masterwork/magir
	desc = "A heavy crimson robe hangs from the pauldrons of a Blood Pact harness."
	icon = 'icons/map_project/port/khorne_cultists.dmi'
	icon_state = "Khornerobe_icon"
	item_icons = list(slot_wear_suit_str = 'icons/map_project/port/khorne_cultists.dmi')
	item_state_slots = list(slot_wear_suit_str = "Khornerobe")

/obj/item/clothing/head/helmet/flak/chaos/bloodpact/masterwork/magir
	desc = "Two curled horns frame the brass faceplate of this carapace helm."
	icon = 'icons/map_project/port/khorne_cultists.dmi'
	icon_state = "Khornemask_icon"
	item_icons = list(slot_head_str = 'icons/map_project/port/khorne_cultists.dmi')
	item_state_slots = list(slot_head_str = "Khornemask")
	flags_inv = HIDEEARS|BLOCKHEADHAIR|HIDEMASK

/obj/item/clothing/gloves/thick/swat/combat/bloodpact/magir
	item_icons = list(slot_gloves_str = 'icons/map_project/port/khorne_cultists.dmi')
	item_state_slots = list(slot_gloves_str = "Khornebracers")

/obj/item/storage/belt/holster/security/magir
	item_icons = list(slot_belt_str = 'icons/map_project/port/khorne_cultists.dmi')
	item_state_slots = list(slot_belt_str = "Khornebelt")
	use_alt_layer = TRUE

/obj/item/clothing/head/slaanesh
	name = "crested helm of Slaanesh"
	desc = "A tall blue crest sweeps back from the gilded face of this dark helm."
	icon = 'icons/map_project/port/slaanesh_cultists.dmi'
	icon_state = "slaaneshhelm_icon"
	item_state = "vhelmet"
	item_icons = list(slot_head_str = 'icons/map_project/port/slaanesh_cultists.dmi')
	item_state_slots = list(slot_head_str = "slaaneshhelm")
	flags_inv = HIDEEARS|HIDEEYES|HIDEFACE|BLOCKHAIR
	body_parts_covered = HEAD|FACE|EYES

/obj/item/clothing/suit/slaanesh
	name = "Slaaneshi raiment"
	desc = "Pink and black shoulder plates frame a fitted garment edged in gold."
	icon = 'icons/map_project/port/slaanesh_cultists.dmi'
	icon_state = "slaaneshgarment_icon"
	item_state = "cultrobes"
	item_icons = list(slot_wear_suit_str = 'icons/map_project/port/slaanesh_cultists.dmi')
	item_state_slots = list(slot_wear_suit_str = "slaaneshgarment")

// Monkestation/Vanderlin 65ca6d61, icons/roguetown/clothing/{masks,cloaks}.dmi and onmob equivalents.
// Inventory and worn layers repacked under CC BY-SA 3.0 (https://creativecommons.org/licenses/by-sa/3.0/).
/obj/item/clothing/mask/gas/security/bloodpact/commando
	name = "iron grotesque"
	desc = "Two clusters of sight holes pierce the red iron faceplate. A pair of squat filters flank the chin."
	icon = 'icons/map_project/port/vanderlin_outfits.dmi'
	item_icons = list(slot_wear_mask_str = 'icons/map_project/port/vanderlin_outfits.dmi')
	item_state = "gas_mask"
	icon_state = "brigade_mask"
	item_state_slots = list(slot_wear_mask_str = "brigade_mask_mob")
	body_parts_covered = HEAD|FACE|EYES
	armor = list(melee = 5, bullet = 5, laser = 4, bomb = 3, bio = ARMOR_BIO_STRONG)

/obj/item/clothing/mask/hound
	name = "hound mask"
	desc = "A long iron muzzle with narrow eye slits and a pair of buckled straps."
	icon = 'icons/map_project/port/vanderlin_outfits.dmi'
	item_icons = list(slot_wear_mask_str = 'icons/map_project/port/vanderlin_outfits.dmi')
	item_state = "gas_mask"
	icon_state = "imask_hound"
	item_state_slots = list(slot_wear_mask_str = "imask_hound_mob")
	flags_inv = HIDEEYES|HIDEFACE
	body_parts_covered = HEAD|FACE|EYES
	armor = list(melee = 5, bullet = 4, laser = 2, bomb = 2)

/obj/item/clothing/mask/hound/mortuary
	name = "mortuary mask"
	desc = "A thin metal death mask. The mouth is sewn shut with tarnished wire."
	icon_state = "ancientmask"
	item_state_slots = list(slot_wear_mask_str = "ancientmask_mob")
	armor = list(melee = 3, bullet = 2, laser = 2, bomb = 1)

/obj/item/clothing/accessory/war_cloak
	name = "crimson war cloak"
	desc = "A heavy crimson cloak with padded shoulders and a dark lining. Two iron hooks fasten it to a flak harness."
	icon = 'icons/map_project/port/vanderlin_outfits.dmi'
	icon_override = 'icons/map_project/port/vanderlin_outfits.dmi'
	slot = ACCESSORY_SLOT_CLOAK
	icon_state = "heartfelt_cloak"
	body_parts_covered = FULL_TORSO|ARMS
	armor = list(melee = 3, bullet = 3, laser = 2, bomb = 3)

/obj/item/clothing/suit/fur_coat
	name = "black fur coat"
	desc = "A long coat of black fur with a broad collar and thick rolled cuffs."
	icon = 'icons/map_project/port/vanderlin_outfits.dmi'
	item_icons = list(slot_wear_suit_str = 'icons/map_project/port/vanderlin_outfits.dmi')
	item_state = "cultrobes"
	icon_state = "black_cloak"
	item_state_slots = list(slot_wear_suit_str = "black_cloak_mob")
	body_parts_covered = FULL_TORSO|ARMS|LEGS
	armor = list(melee = 6, bullet = 5, laser = 3, bomb = 2)

/obj/item/clothing/accessory/war_cloak/chasuble
	name = "gilt chasuble"
	desc = "Gold braid crosses a short white vestment cut to fit over flak armour."
	icon_state = "chasuble"
	armor = list(melee = 2, bullet = 1, laser = 2, bomb = 1)

/obj/item/clothing/accessory/war_cloak/stole
	name = "red stole"
	desc = "Two lengths of red wool hang from a clasp at the collar of a flak vest."
	icon_state = "stole_red"
	body_parts_covered = UPPER_TORSO
	armor = list(melee = 1, bullet = 0, laser = 1, bomb = 0)

/obj/item/clothing/suit/fur_coat/court
	name = "court coat"
	desc = "A black court coat with a high collar and long, silver-grey lapels."
	icon_state = "fancycoat"
	item_state_slots = list(slot_wear_suit_str = "fancycoat_mob")
	armor = list(melee = 3, bullet = 2, laser = 2, bomb = 1)

/obj/item/clothing/suit/fur_coat/penitent
	name = "penitent robe"
	desc = "A scarlet mantle sewn over coarse grey robes. The knees have been patched several times."
	icon_state = "absolutionistrobe"
	item_state_slots = list(slot_wear_suit_str = "absolutionistrobe_mob")
	armor = list(melee = 4, bullet = 3, laser = 3, bomb = 2)

/obj/item/clothing/accessory/war_cloak/pelt
	name = "wolf pelt"
	desc = "A grey wolfskin with the forepaws tied together. The hide is pierced for the shoulder studs of a flak vest."
	icon_state = "volfpelt"
	body_parts_covered = UPPER_TORSO
	armor = list(melee = 4, bullet = 2, laser = 1, bomb = 1)

/obj/item/clothing/accessory/war_cloak/skulls
	name = "skull mantle"
	desc = "A string of yellowed skulls on a thick hide collar. Iron rings hold it to the shoulders of a flak harness."
	icon_state = "graggarcloak_heavy"
	body_parts_covered = UPPER_TORSO
	armor = list(melee = 4, bullet = 3, laser = 1, bomb = 2)

/obj/item/clothing/accessory/war_cloak/gilt
	name = "gilt field cloak"
	desc = "A short black cloak edged in gold. Silver cords run from one shoulder clasp to the other."
	icon_state = "xylixcloak"
	armor = list(melee = 2, bullet = 2, laser = 2, bomb = 1)

// Monkestation/Vanderlin 65ca6d61, icons/roguetown/clothing and onmob (CC BY-SA 3.0).
// Sleeves and limbs are joined to the worn states. Tall helms are cropped to the human canvas.
/obj/item/clothing/head/inspector
	name = "inquisitorial hat"
	desc = "A red feather curls over the brim. The leather has gone soft where a thumb has lifted it."
	icon = 'icons/map_project/port/vanderlin_outfits.dmi'
	item_icons = list(
		slot_head_str = 'icons/map_project/port/vanderlin_outfits.dmi',
		slot_l_hand_str = 'icons/mob/onmob/items/lefthand_hats.dmi',
		slot_r_hand_str = 'icons/mob/onmob/items/righthand_hats.dmi'
	)
	item_state = "det_hat"
	icon_state = "inqhat"
	item_state_slots = list(slot_head_str = "inqhat_mob")
	armor = list(melee = ARMOR_MELEE_FLAK, bullet = ARMOR_BALLISTIC_FLAK-1, laser = ARMOR_LASER_FLAK-1, energy = ARMOR_ENERGY_TEN, bio = ARMOR_BIO_THIRTY, rad = ARMOR_RAD_SMALL, bomb = ARMOR_BOMB_TEN)

/obj/item/clothing/head/inspector/confessor
	name = "confessor's hood"
	desc = "A deep brown hood with a quilted lining. The edge is shiny with wear."
	icon_state = "confessorhood"
	flags_inv = HIDEEARS|BLOCKHAIR
	item_state_slots = list(slot_head_str = "confessorhood_mob")
	armor = list(melee = 3, bullet = 2, laser = 1, bomb = 1)

/obj/item/clothing/head/inspector/ordinator
	name = "ordinator's helm"
	desc = "A close helm of fluted steel. The visor has a single, narrow slit."
	icon_state = "ordinatorhelm"
	item_state = "helmet"
	body_parts_covered = HEAD|FACE|EYES
	flags_inv = HIDEEARS|HIDEEYES|HIDEFACE|BLOCKHAIR
	item_state_slots = list(slot_head_str = "ordinatorhelm_mob")
	armor = list(melee = 11, bullet = 24, laser = 21, bomb = 7)

/obj/item/clothing/head/inspector/absolver
	name = "absolver's helm"
	desc = "Two small eyeholes have been punched through the front of this tall iron cone."
	icon_state = "absolutionisthelm"
	item_state = "helmet"
	body_parts_covered = HEAD|FACE|EYES
	flags_inv = HIDEEARS|HIDEEYES|HIDEFACE|BLOCKHAIR
	item_state_slots = list(slot_head_str = "absolutionisthelm_mob")
	armor = list(melee = 10, bullet = 20, laser = 17, bomb = 6)

/obj/item/clothing/head/inspector/steward
	name = "steward's top hat"
	desc = "A tall hat of brushed black felt, with a narrow silk band."
	icon_state = "stewardtophat"
	item_state = "tophat"
	item_state_slots = list(slot_head_str = "stewardtophat_mob")
	armor = list(melee = 2, bullet = 1, laser = 1, bomb = 0)

/obj/item/clothing/head/inspector/privateer
	name = "privateer's tricorn"
	desc = "A small white skull pins up one side of the brim."
	icon_state = "tricorn_skull"
	item_state_slots = list(slot_head_str = "tricorn_skull_mob")
	armor = list(melee = 3, bullet = 2, laser = 2, bomb = 1)

/obj/item/clothing/head/inspector/physician
	name = "physician's hat"
	desc = "A flat black hat with a narrow band of scarlet ribbon."
	icon_state = "dochat1"
	item_state_slots = list(slot_head_str = "dochat1_mob")
	armor = list(melee = 2, bullet = 1, laser = 1, bomb = 0)

/obj/item/clothing/head/inspector/chirurgeon
	name = "court chirurgeon's cap"
	desc = "A soft velvet cap edged in gold braid."
	icon_state = "courthat"
	item_state_slots = list(slot_head_str = "courthat_mob")
	armor = list(melee = 1, bullet = 1, laser = 1, bomb = 0)

/obj/item/clothing/mask/hound/confessor
	name = "confessor's mask"
	desc = "Two round lenses sit in a leather facepiece. The iron grille over the mouth smells of old pennies."
	icon_state = "confessormask"
	item_state_slots = list(slot_wear_mask_str = "confessormask_mob")
	armor = list(melee = 5, bullet = 4, laser = 3, bomb = 2)

/obj/item/clothing/mask/hound/physician
	name = "physician's mask"
	desc = "A long white beak with a little gauze tucked into the tip. The leather strap is fastened with a brass stud."
	icon_state = "docmask"
	item_state_slots = list(slot_wear_mask_str = "docmask_mob")
	armor = list(melee = 3, bullet = 2, laser = 1, bomb = 1)

/obj/item/clothing/under/inspector
	name = "inquisitorial leathers"
	desc = "A high-collared tunic and a pair of dark leather breeches. The brass catches fasten down one side."
	icon = 'icons/map_project/port/vanderlin_outfits.dmi'
	item_icons = list(
		slot_w_uniform_str = 'icons/map_project/port/vanderlin_outfits.dmi',
		slot_l_hand_str = 'icons/mob/onmob/items/lefthand_uniforms.dmi',
		slot_r_hand_str = 'icons/mob/onmob/items/righthand_uniforms.dmi'
	)
	item_state = "bl_suit"
	icon_state = "leathertunic"
	armor = list(melee = 4, bullet = 3, laser = 2, bomb = 1)

/obj/item/clothing/under/inspector/get_icon_state(mob/user_mob, slot)
	if(slot == slot_l_hand_str || slot == slot_r_hand_str)
		return item_state
	return ..()

/obj/item/clothing/gloves/inspector
	name = "inquisitorial gloves"
	desc = "A short length of chain joins the cuffs when the gloves are put away."
	icon = 'icons/map_project/port/vanderlin_outfits.dmi'
	item_icons = list(slot_gloves_str = 'icons/map_project/port/vanderlin_outfits.dmi')
	item_state = "lgloves"
	icon_state = "inqgloves"
	item_state_slots = list(slot_gloves_str = "inqgloves_mob")
	armor = list(melee = 4, bullet = 3, laser = 2, bomb = 1)

/obj/item/clothing/gloves/inspector/mail
	name = "mail gauntlets"
	desc = "Fine links of steel run from the cuffs to the knuckles. The palms are soft kid."
	icon_state = "psydongloveschain"
	item_state_slots = list(slot_gloves_str = "psydongloveschain_mob")
	armor = list(melee = 7, bullet = 5, laser = 3, bomb = 2)

/obj/item/clothing/shoes/inspector
	name = "inquisitorial jackboots"
	desc = "Tall black boots with steel toecaps and buckles up the outside of each calf."
	icon = 'icons/map_project/port/vanderlin_outfits.dmi'
	item_icons = list(slot_shoes_str = 'icons/map_project/port/vanderlin_outfits.dmi')
	item_state = "jackboots"
	icon_state = "inqboots"
	item_state_slots = list(slot_shoes_str = "inqboots_mob")
	armor = list(melee = 6, bullet = 5, laser = 3, bomb = 2)

/obj/item/clothing/shoes/inspector/pilgrim
	name = "pilgrim's boots"
	desc = "The soles have been pegged and replaced more than once. The uppers are still good."
	icon_state = "psydonboots"
	item_state_slots = list(slot_shoes_str = "psydonboots_mob")
	armor = list(melee = 4, bullet = 2, laser = 2, bomb = 1)

/obj/item/clothing/shoes/inspector/court
	name = "court boots"
	desc = "Black riding boots with a high instep. The leather takes a fine polish."
	icon_state = "nobleboots"
	item_state_slots = list(slot_shoes_str = "nobleboots_mob")
	armor = list(melee = 4, bullet = 3, laser = 2, bomb = 1)

/obj/item/clothing/suit/inspector
	name = "witch hunter's duster"
	desc = "Dark hide, double stitched across the shoulders. Beneath it lie sheets of flak cloth and a lining of fireproof felt."
	icon = 'icons/map_project/port/vanderlin_outfits.dmi'
	item_icons = list(slot_wear_suit_str = 'icons/map_project/port/vanderlin_outfits.dmi')
	item_state = "cultrobes"
	valid_accessory_slots = list(ACCESSORY_SLOT_CLOAK)
	restricted_accessory_slots = list(ACCESSORY_SLOT_CLOAK)
	icon_state = "inqcoat"
	item_state_slots = list(slot_wear_suit_str = "inqcoat_mob")
	armor = list(melee = ARMOR_MELEE_CARAPACE, bullet = ARMOR_BALLISTIC_FLAK, laser = ARMOR_LASER_FLAK, energy = ARMOR_ENERGY_TEN, bio = ARMOR_BIO_THIRTY, rad = ARMOR_RAD_THIRTY, bomb = ARMOR_BOMB_TEN)

/obj/item/clothing/suit/inspector/Initialize()
	. = ..()
	// The other coats and robes share the sprite sheet, not the fireproof lining.
	if(type == /obj/item/clothing/suit/inspector || type == /obj/item/clothing/suit/inspector/armoured)
		heat_protection = body_parts_covered
		max_heat_protection_temperature = type == /obj/item/clothing/suit/inspector ? 1200 : 1500

/obj/item/clothing/suit/inspector/armoured
	name = "armoured inquisitorial duster"
	desc = "A silver cross runs down the breast of this heavy carapace coat. The lining is scorched along the cuffs."
	icon_state = "inqcoata"
	item_state_slots = list(slot_wear_suit_str = "inqcoata_mob")
	item_flags = ITEM_FLAG_THICKMATERIAL
	slowdown_general = 0.04
	w_class = ITEM_SIZE_HUGE
	armor = list(melee = ARMOR_MELEE_CARAPACE+1, bullet = ARMOR_BALLISTIC_CARAPACE, laser = ARMOR_LASER_CARAPACE, energy = ARMOR_ENERGY_SMALL, bio = ARMOR_BIO_SMALL, rad = ARMOR_RAD_SMALL, bomb = ARMOR_BOMB_TEN)

/obj/item/clothing/suit/inspector/confessor
	name = "confessor's coat"
	desc = "A black leather coat with a stiff collar and a broad belt. The lining reeks of incense."
	icon_state = "confessorcoat"
	item_state_slots = list(slot_wear_suit_str = "confessorcoat_mob")
	armor = list(melee = 7, bullet = 11, laser = 8, bomb = 4)

/obj/item/clothing/suit/inspector/ordinator
	name = "ordinator's plate"
	desc = "A suit of fluted plate, dark at the joints and polished bright along the ribs. The pauldrons bear the marks of a hammer."
	icon_state = "ordinatorplate"
	item_state_slots = list(slot_wear_suit_str = "ordinatorplate_mob")
	body_parts_covered = FULL_TORSO|ARMS
	item_flags = ITEM_FLAG_THICKMATERIAL
	slowdown_general = 0.08
	armor = list(melee = 12, bullet = 24, laser = 21, bomb = 8)

/obj/item/clothing/suit/inspector/archivist
	name = "archivist's robes"
	desc = "The blue wool is spotted with ink at the cuffs. A length of grey silk holds the skirts clear of the floor."
	icon_state = "archivist"
	item_state_slots = list(slot_wear_suit_str = "archivist_mob")
	armor = list(melee = 3, bullet = 2, laser = 2, bomb = 1)

/obj/item/clothing/suit/inspector/guilder
	name = "guilder's jacket"
	desc = "A fitted blue jacket with slashed sleeves and close rows of silver braid."
	icon_state = "merrobe"
	item_state_slots = list(slot_wear_suit_str = "merrobe_mob")
	body_parts_covered = FULL_TORSO|ARMS
	armor = list(melee = 4, bullet = 3, laser = 2, bomb = 1)

/obj/item/clothing/suit/inspector/vestments
	name = "gilt vestments"
	desc = "A broad collar of gold cloth rests on the shoulders. The lower folds are stiff with candle wax."
	icon_state = "priestrobe"
	item_state_slots = list(slot_wear_suit_str = "priestrobe_mob")
	armor = list(melee = 3, bullet = 2, laser = 2, bomb = 1)

/obj/item/clothing/suit/inspector/physician
	name = "physician's coat"
	desc = "A long coat of black leather with scarlet facings. Dried blood has settled into the seams."
	icon_state = "doccoat"
	item_state_slots = list(slot_wear_suit_str = "doccoat_mob")
	body_parts_covered = FULL_TORSO|ARMS
	armor = list(melee = 6, bullet = 5, laser = 3, bomb = 2)

/obj/item/clothing/suit/inspector/chirurgeon
	name = "court chirurgeon's robes"
	desc = "Wine-coloured robes with wide sleeves and gold piping down the front."
	icon_state = "courtrobe"
	item_state_slots = list(slot_wear_suit_str = "courtrobe_mob")
	armor = list(melee = 3, bullet = 2, laser = 2, bomb = 1)

/obj/item/clothing/accessory/war_cloak/order
	name = "gold order cloak"
	desc = "Gold thread picks out a long forked device on the back of the black wool."
	icon_state = "inquisitor_cloak"
	armor = list(melee = 3, bullet = 2, laser = 2, bomb = 1)

/obj/item/clothing/accessory/war_cloak/order_silver
	name = "silver order cloak"
	desc = "The silver embroidery has tarnished almost black at the hem."
	icon_state = "sinquisitor_cloak"
	armor = list(melee = 3, bullet = 2, laser = 2, bomb = 1)

/obj/item/clothing/accessory/war_cloak/ordinator
	name = "ordinator's half-cape"
	desc = "A fall of scarlet cloth hangs from a steel guard over the right shoulder."
	icon_state = "ordinatorcape"
	body_parts_covered = UPPER_TORSO
	armor = list(melee = 4, bullet = 3, laser = 2, bomb = 2)

/obj/item/clothing/accessory/war_cloak/tribunal
	name = "tribunal tabard"
	desc = "A long, dark tabard with a pale device sewn to the breast."
	icon_state = "psydontabard"
	body_parts_covered = FULL_TORSO
	armor = list(melee = 2, bullet = 1, laser = 1, bomb = 1)

/obj/item/clothing/accessory/war_cloak/ermine
	name = "ermine mantle"
	desc = "A long scarlet mantle faced with white fur. Black tails are sewn into the collar at even intervals."
	icon_state = "lord_cloak"
	armor = list(melee = 4, bullet = 3, laser = 2, bomb = 2)
