/datum/map/torch
	// Select exact types so new Bay gear and subtypes stay out of the catalogue.
	loadout_whitelist = list(
		/datum/gear/cane,
		/datum/gear/dice,
		/datum/gear/cards,
		/datum/gear/tarot,
		/datum/gear/holder,
		/datum/gear/flask,
		/datum/gear/vacflask,
		/datum/gear/coffeecup,
		/datum/gear/mirror,
		/datum/gear/lipstick,
		/datum/gear/comb,
		/datum/gear/towel,
		/datum/gear/smokingpipe,
		/datum/gear/cornpipe,
		/datum/gear/matchbox,
		/datum/gear/matchbook,
		/datum/gear/lighter,
		/datum/gear/zippo,
		/datum/gear/cigscase,
		/datum/gear/cigars,
		/datum/gear/cigar,
		/datum/gear/earrings,
		/datum/gear/ring,
		/datum/gear/accessory/bracelet,
		/datum/gear/accessory/locket,
		/datum/gear/accessory/necklace,
		/datum/gear/accessory/neckerchief,
		/datum/gear/accessory/tie,
		/datum/gear/accessory/tie_color,
		/datum/gear/accessory/bowtie/color,
		/datum/gear/accessory/wallet,
		/datum/gear/eyes/glasses,
		/datum/gear/eyes/eyepatch,
		/datum/gear/eyes/monocle,
		/datum/gear/clothing/scarf,
		/datum/gear/clothing/suspenders,
		/datum/gear/clothing/sweater,
		/datum/gear/clothing/vest,
		/datum/gear/clothing/wcoat,
		/datum/gear/head/beret,
		/datum/gear/head/beanie,
		/datum/gear/head/bow,
		/datum/gear/head/flat_cap,
		/datum/gear/head/hairflower,
		/datum/gear/head/hijab,
		/datum/gear/head/turban,
		/datum/gear/gloves/colored,
		/datum/gear/gloves/evening,
		/datum/gear/shoes/color,
		/datum/gear/shoes/dress,
		/datum/gear/shoes/flats,
		/datum/gear/shoes/heels,
		/datum/gear/shoes/sandal,
		/datum/gear/uniform/jumpsuit,
		/datum/gear/uniform/dress,
		/datum/gear/uniform/abaya,
		/datum/gear/uniform/cheongsam,
		/datum/gear/uniform/skirt_c,
		/datum/gear/uniform/skirt_c/dress,
		/datum/gear/uniform/formal_pants/custom,
		/datum/gear/uniform/formal_pants/baggycustom,
		/datum/gear/uniform/kimono,
		/datum/gear/utility/briefcase,
		/datum/gear/utility/clipboard,
		/datum/gear/utility/folder,
		/datum/gear/utility/camera,
		/datum/gear/utility/film_roll,
		/datum/gear/utility/photo_album,
		/datum/gear/utility/pen,
		/datum/gear/utility/fancy,
		/datum/gear/utility/pencilcase,
		/datum/gear/suit/unathi/mantle,
		/datum/gear/suit/unathi/robe,
		/datum/gear/suit/unathi/savage_hunter,
		/datum/gear/suit/unathi/savage_hunter/female,
		/datum/gear/accessory/skrell_badge,
		/datum/gear/gloves/dress/modified,
		/datum/gear/trinket/photograph,
		/datum/gear/trinket/aquila,
		/datum/gear/trinket/beads,
		/datum/gear/trinket/rosary,
		/datum/gear/trinket/primer,
		/datum/gear/trinket/candle,
		/datum/gear/trinket/reliquary,
		/datum/gear/trinket/seal,
		/datum/gear/trinket/regiment,
		/datum/gear/trinket/letter,
		/datum/gear/trinket/scrimshaw,
		/datum/gear/trinket/amasec
	)

/datum/gear/trinket/photograph
	display_name = "photo"
	description = "A personal photograph. Describe the scene or the people in it."
	path = /obj/item/phototrinket

/datum/gear/trinket/aquila
	display_name = "Aquila pendant"
	path = /obj/item/clothing/accessory/necklace/aquila
	slot = slot_tie

/obj/item/clothing/accessory/necklace/aquila
	name = "Aquila pendant"
	desc = "A little brass Aquila on a fine chain. One wing bears the tiny stamp of a shrine foundry."

/datum/gear/trinket/beads
	display_name = "prayer beads"
	path = /obj/item/clothing/accessory/necklace/prayer_beads
	slot = slot_tie

/obj/item/clothing/accessory/necklace/prayer_beads
	name = "prayer beads"
	desc = "A string of wooden beads, worn smooth. Every tenth bead is brass."

/datum/gear/trinket/rosary
	display_name = "rosary"
	path = /obj/item/clothing/accessory/necklace/rosary
	slot = slot_tie

/obj/item/clothing/accessory/necklace/rosary
	name = "rosary"
	desc = "A loop of black glass beads ending in a silver skull. A short length of copper wire holds the broken chain together."

/datum/gear/trinket/primer
	display_name = "Imperial Infantryman's Uplifting Primer"
	path = /obj/item/book/manual/guard
	cost = 2

/datum/gear/trinket/candle
	display_name = "devotional candle"
	path = /obj/item/flame/candle/devotional

/obj/item/flame/candle/devotional
	name = "devotional candle"
	desc = "A short votive candle with a saint's likeness pressed into the wax."

/datum/gear/trinket/reliquary
	display_name = "pocket reliquary"
	path = /obj/item/clothing/accessory/locket/reliquary
	slot = slot_tie

/obj/item/clothing/accessory/locket/reliquary
	name = "pocket reliquary"
	desc = "A hinged silver case for a scrap of scripture or a small portrait. The lid bears the arms of the Ecclesiarchy."

/datum/gear/trinket/seal
	display_name = "purity seal"
	path = /obj/item/clothing/accessory/medal/purity_seal
	slot = slot_tie

/obj/item/clothing/accessory/medal/purity_seal
	name = "purity seal"
	desc = "A strip of parchment fastened beneath a disc of red wax. The close Gothic script records a litany against corruption."
	icon = 'icons/map_project/port/purity_seal.dmi'
	icon_override = 'icons/map_project/port/purity_seal.dmi'
	icon_state = "purity_seal"
	w_class = ITEM_SIZE_TINY

/obj/item/clothing/accessory/medal/purity_seal/examine(mob/user, distance, is_adjacent)
	. = ..()
	if(distance <= 1)
		var/obj/item/paper/P = locate() in contents
		P?.show_content(user)

/datum/gear/trinket/regiment
	display_name = "regimental keepsake"
	path = /obj/item/clothing/accessory/medal/iron/regimental_token
	slot = slot_tie

/obj/item/clothing/accessory/medal/iron/regimental_token
	name = "regimental keepsake"
	desc = "A battered tunic button soldered to a pin. The regimental number is still legible around the rim."

/datum/gear/trinket/letter
	display_name = "letter from home"
	path = /obj/item/paper/from_home

/obj/item/paper/from_home
	name = "letter from home"
	desc = "A sheet of thin paper folded into quarters. Several forwarding stamps overlap the address."
	info = "Your last letter came on the feast of Saint Drusus. They charged us twice for it, once at the docks and once at the parish office.<br><br>We read it aloud after supper. Write again when you can. We have paid the return postage."

/datum/gear/trinket/scrimshaw
	display_name = "scrimshaw"
	path = /obj/item/scrimshaw

/obj/item/scrimshaw
	name = "scrimshaw"
	desc = "A sliver of polished bone. Someone has cut a voidship into the surface and rubbed lampblack into the lines."
	icon = 'icons/obj/xenoarchaeology_finds.dmi'
	icon_state = "bone"
	w_class = ITEM_SIZE_TINY

/datum/gear/trinket/amasec
	display_name = "amasec flask"
	path = /obj/item/reagent_containers/food/drinks/flask/amasec
	cost = 2

/obj/item/reagent_containers/food/drinks/flask/amasec
	name = "amasec flask"
	desc = "A pocket flask with a captive screw cap. The neck smells faintly of malt."

/obj/item/reagent_containers/food/drinks/flask/amasec/Initialize()
	. = ..()
	reagents.add_reagent(/datum/reagent/ethanol/whiskey, 15)

/datum/gear/trinket/scg_challenge_coin
	display_name = "Imperial challenge coin selection"
	description = "A selection of challenge coins for identification, collection or simply bragging rights."
	path = /obj/item/material/coin/challenge
	cost = 1


/datum/gear/trinket/scg_challenge_coin/New()
	..()
	var/list/options = list()
	options["fleet"] = /obj/item/material/coin/challenge/sol/fleet
	options["army"] = /obj/item/material/coin/challenge/scga/army
	options["armsmen"] = /obj/item/material/coin/challenge/sol/armsmen
	options["Ultramar campaign"] = /obj/item/material/coin/challenge/sol/gaia
	options["observatory"] = /obj/item/material/coin/challenge/sol/observatory
	options["field operations"] = /obj/item/material/coin/challenge/sol/field_ops
	options["Dauntless"] = /obj/item/material/coin/challenge/sol/torch
	gear_tweaks += new /datum/gear_tweak/path (options)


/datum/gear/trinket/misc_challenge_coin
	display_name = "misc challenge coin selection"
	description = "A selection of challenge coins for identification, collection or simply bragging rights."
	path = /obj/item/material/coin/challenge/misc
	cost = 1


/datum/gear/trinket/misc_challenge_coin/New()
	..()
	var/list/options = list()
	options["Sinesias Security"] = /obj/item/material/coin/challenge/misc/pcrc
	options["Vessorine"] = /obj/item/material/coin/challenge/misc/saare
	gear_tweaks += new /datum/gear_tweak/path (options)


/datum/gear/trinket/gcc_challenge_coin/allowed_branches = list(
	/datum/mil_branch/civilian,
	/datum/mil_branch/iccgn
)

/datum/gear/union_card/allowed_branches = list(
	/datum/mil_branch/civilian
)
