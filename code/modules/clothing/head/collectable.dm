
//Hat Station 13

/obj/item/clothing/head/collectable
	name = "collectable hat"
	desc = "A rare collectable hat."

/obj/item/clothing/head/collectable/petehat
	name = "ultra rare hat"
	desc = "an ultra rare hat. It commands a certain respect."
	icon_state = "petehat"
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/species/vox/onmob_head_vox.dmi'
	)

/obj/item/clothing/head/collectable/xenom
	name = "collectable alien monster helmet!"
	desc = "Hiss hiss hiss!"
	icon_state = "xenom"
	item_state_slots = list(
		slot_l_hand_str = "xenos_helm",
		slot_r_hand_str = "xenos_helm",
		)
	body_parts_covered = HEAD|FACE|EYES

/obj/item/clothing/head/collectable/chef
	name = "collectable chef's hat"
	desc = "A rare Chef's Hat meant for hat collectors!"
	icon_state = "chefhat"
	item_state = "chefhat"

/obj/item/clothing/head/collectable/paper
	name = "collectable paper hat"
	desc = "What looks like an ordinary paper hat, is actually a rare and valuable collector's edition paper hat. Keep away from water, fire and Librarians."
	icon_state = "paper"
	item_state = "paper"
	body_parts_covered = 0

/obj/item/clothing/head/collectable/tophat
	name = "collectable top hat"
	desc = "A top hat worn by only the most prestigious hat collectors."
	icon_state = "tophat"
	item_state = "tophat"
	body_parts_covered = 0

/obj/item/clothing/head/collectable/captain
	name = "collectable captain's hat"
	desc = "A copy of a captain's hat with gilt paper stuck over the braid."
	icon_state = "captain"
	item_state_slots = list(
		slot_l_hand_str = "caphat",
		slot_r_hand_str = "caphat",
		)
	body_parts_covered = 0

/obj/item/clothing/head/collectable/enforcer
	name = "collectable enforcer officer's hat"
	desc = "A toy enforcer's hat. The badge is tin."
	icon_state = "policehelm"
	body_parts_covered = 0

/obj/item/clothing/head/collectable/beret
	name = "collectable beret"
	desc = "A little red beret. It smells faintly of garlic."
	icon_state = "beret"
	body_parts_covered = 0

/obj/item/clothing/head/collectable/welding
	name = "collectable welding helmet"
	desc = "A toy welding helmet with a painted visor. It offers no protection when welding."
	icon_state = "welding"
	item_state = "welding"
	w_class = ITEM_SIZE_NORMAL
	body_parts_covered = HEAD|FACE|EYES

/obj/item/clothing/head/collectable/flatcap
	name = "collectable flat cap"
	desc = "A miniature copy of a field hand's flat cap."
	icon_state = "flat_cap"
	item_state_slots = list(
		slot_l_hand_str = "detective",
		slot_r_hand_str = "detective",
		)

/obj/item/clothing/head/collectable/pirate
	name = "collectable pirate hat"
	desc = "A battered privateer's hat with a false jewel pinned to the brim."
	icon_state = "pirate"
	body_parts_covered = 0

/obj/item/clothing/head/collectable/kitty
	name = "collectable kitty ears"
	desc = "A pair of imitation ears. The fur feels remarkably real."
	icon_state = "kitty"
	body_parts_covered = 0

/obj/item/clothing/head/collectable/rabbitears
	name = "collectable rabbit ears"
	desc = "Not as lucky as the feet!"
	icon_state = "bunny"
	body_parts_covered = 0

/obj/item/clothing/head/collectable/wizard
	name = "collectable wizard's hat"
	desc = "A tall felt hat with stars sewn round the brim."
	icon_state = "wizard"

/obj/item/clothing/head/collectable/hardhat
	name = "collectable hard hat"
	desc = "A brightly painted toy hard hat. The lamp is a dummy and the shell offers no protection."
	icon_state = "hardhat0_yellow"
	w_class = ITEM_SIZE_NORMAL
	body_parts_covered = 0

/obj/item/clothing/head/collectable/HoS
	name = "collectable patrol officer's hat"
	desc = "A replica patrol cap. There's room inside the band for a child's name."
	icon_state = "hoscap"
	body_parts_covered = 0

/obj/item/clothing/head/collectable/thunderdome
	name = "collectable pit fighter's helmet"
	desc = "A cheap replica souvenir from the fighting pits. The crowd colours have been painted over twice."
	icon_state = "thunderdome"

/obj/item/clothing/head/collectable/swat
	name = "collectable breacher helmet"
	desc = "A hollow imitation of a boarding helmet. It offers no protection."
	icon_state = "swathelm"
