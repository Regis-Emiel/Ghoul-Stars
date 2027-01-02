#define LAB_ART 'icons/map_project/port/seolite_lab.dmi'

/obj/structure/hygiene/shower/seolite
	name = "decontamination shower"
	desc = "A perforated green disc hangs over a narrow drain."
	icon = LAB_ART

/obj/structure/closet/warhammer/decontamination
	name = "Seolite decontamination locker"
	desc = "Flakes of green enamel have come away around the latch."
	icon = LAB_ART
	icon_state = "radsuitcloset"
	icon_closed = "radsuitcloset"
	icon_opened = "radsuitclosetopen"

/obj/structure/closet/warhammer/decontamination/WillContain()
	return list(/obj/item/clothing/head/radiation/seolite, /obj/item/clothing/suit/radiation/seolite, /obj/random/loot/seolite/decontamination)

/obj/item/clothing/head/radiation/seolite
	name = "Seolite radiation hood"
	desc = "The rubber lining is cracked along the rim of the heavy visor."
	icon = LAB_ART
	item_icons = list(slot_head_str = LAB_ART, slot_l_hand_str = LAB_ART, slot_r_hand_str = LAB_ART)
	item_state_slots = list(slot_head_str = "rad_hood_w", slot_l_hand_str = "rad_hood_l", slot_r_hand_str = "rad_hood_r")

/obj/item/clothing/suit/radiation/seolite
	name = "Seolite radiation suit"
	desc = "The outer fabric has worn through at the elbows, exposing a fine metal mesh."
	icon = LAB_ART
	item_icons = list(slot_wear_suit_str = LAB_ART, slot_l_hand_str = LAB_ART, slot_r_hand_str = LAB_ART)
	item_state_slots = list(slot_wear_suit_str = "rad_suit_w", slot_l_hand_str = "rad_suit_l", slot_r_hand_str = "rad_suit_r")

/obj/structure/hivedecor/groomlake/storage_terminal
	name = "specimen terminal"
	desc = "A column of green characters flickers behind the glass."
	icon = LAB_ART
	icon_state = "cargo_machine"
	var/record = "Product Storage 1<br>Three cells in service.<br>Deliver all requests for live specimens to the attendant."

/obj/structure/hivedecor/groomlake/storage_terminal/east
	record = "Product Storage 2<br>Deliveries suspended. Leave the east passage clear until the sentry has been disconnected."

/obj/structure/hivedecor/groomlake/storage_terminal/attack_hand(mob/user)
	if(!CanPhysicallyInteract(user))
		return
	if(!user.can_read_seolite())
		to_chat(user, SPAN_NOTICE("You cannot decipher the Seolite script."))
	else
		show_browser(user, "<h2>Groomlake</h2><p>[record]</p>", "window=seolite_storage")
	return TRUE

/obj/structure/hivedecor/groomlake/specimen_cell
	name = "specimen cell"
	desc = "A pair of bronze bands holds the cylinder in its cradle. The glass is clouded on the inside."
	icon = 'icons/map_project/port/seolite_cells.dmi'
	icon_state = "pod_preview"

/obj/structure/hivedecor/groomlake/cracked_cell/storage
	icon = 'icons/map_project/port/seolite_cells.dmi'
	icon_state = "cracked"
	color = null

/turf/unsimulated/floor/groomlake/surgery/storage
	icon = 'icons/turf/flooring/plating.dmi'
	icon_state = "cluster"

// The east aisle's floor contacts wake the sentry. It never scans while idle.
/turf/unsimulated/floor/groomlake/contact
	icon = LAB_ART
	desc = "Thin copper strips run the length of the passage."

/turf/unsimulated/floor/groomlake/contact/Entered(atom/movable/arrival, atom/old_loc)
	. = ..()
	if(!ishuman(arrival))
		return
	var/obj/structure/hivedecor/groomlake/sentry/gun = locate() in view(6, src)
	if(gun)
		gun.track(arrival)

/obj/structure/hivedecor/groomlake/sentry
	name = "Seolite flamer turret"
	desc = "A pilot flame burns beneath a nozzle facing south along the passage. Copper strips run from its base into the floor."
	icon = 'icons/map_project/port/objects.dmi'
	icon_state = "uac_sentry2"
	health_max = 260
	health_min_damage = 5
	var/obj/item/gun/flamer/burner
	var/tracking = FALSE

/obj/structure/hivedecor/groomlake/sentry/Initialize()
	. = ..()
	burner = new(src)

/obj/structure/hivedecor/groomlake/sentry/Destroy()
	QDEL_NULL(burner)
	return ..()

/obj/structure/hivedecor/groomlake/sentry/proc/in_lane(mob/living/carbon/human/mark)
	return !QDELETED(mark) && mark.stat != DEAD && !mark.is_floating && istype(mark.loc, /turf/unsimulated/floor/groomlake/contact) && mark.y < y && (mark in view(6, src))

/obj/structure/hivedecor/groomlake/sentry/proc/track(mob/living/carbon/human/mark)
	if(tracking || !burner?.fuel || !in_lane(mark))
		return
	tracking = TRUE
	icon_state = "uac_flamer_on"
	visible_message(SPAN_DANGER("\The [src] aims its burner at [mark]!"))
	playsound(src, 'sound/warhammer/machinery/sentry_start.ogg', 35, FALSE)
	addtimer(new Callback(src, PROC_REF(discharge), mark), 1.5 SECONDS)

/obj/structure/hivedecor/groomlake/sentry/proc/discharge(mob/living/carbon/human/mark)
	tracking = FALSE
	icon_state = initial(icon_state)
	if(!burner?.fuel || !in_lane(mark))
		return
	var/obj/item/projectile/promethium/jet = burner.consume_next_projectile(null)
	if(!jet)
		return
	jet.shot_from = name
	burner.play_fire_sound(null, jet)
	jet.launch_jet(get_turf(src), get_turf(mark), burner)
	if(!burner.fuel)
		visible_message(SPAN_NOTICE("\The [src]'s pilot flame goes out."))

/obj/structure/hivedecor/groomlake/sentry/on_death()
	qdel(src)

/obj/structure/bed/chair/wheelchair/seolite
	name = "Seolite wheelchair"
	desc = "The padded arms have slots for wrist straps."
	icon = LAB_ART

/obj/structure/bed/chair/wheelchair/seolite/set_dir()
	. = ..()
	ClearOverlays()
	var/image/rim = image(icon = LAB_ART, icon_state = "w_overlay", dir = dir)
	rim.layer = ABOVE_HUMAN_LAYER
	AddOverlays(rim)

/obj/item/clothing/mask/breath/anesthetic/seolite
	name = "Seolite anaesthetic mask"
	desc = "A clear green mask with a short inlet pipe."
	icon = LAB_ART
	item_icons = list(slot_wear_mask_str = LAB_ART)
	item_state_slots = list(slot_wear_mask_str = "medical_w")

/obj/item/clothing/mask/muzzle/seolite
	name = "Seolite muzzle"
	desc = "Two narrow straps hold a bronze plate over the mouth."
	icon = LAB_ART
	item_icons = list(slot_wear_mask_str = LAB_ART, slot_l_hand_str = LAB_ART, slot_r_hand_str = LAB_ART)
	item_state_slots = list(slot_wear_mask_str = "muzzle_w", slot_l_hand_str = "muzzle_l", slot_r_hand_str = "muzzle_r")

/obj/item/clothing/glasses/blindfold/seolite
	name = "Seolite blindfold"
	desc = "Several layers of dark cloth stitched together with fine brown thread."
	icon = LAB_ART
	item_icons = list(slot_glasses_str = LAB_ART, slot_l_hand_str = LAB_ART, slot_r_hand_str = LAB_ART)
	item_state_slots = list(slot_l_hand_str = "blindfold_l", slot_r_hand_str = "blindfold_r")

/obj/item/clothing/glasses/blindfold/seolite/get_icon_state(mob/user_mob, slot)
	if(slot == slot_glasses_str)
		return "[icon_state]_w"
	return ..()

/obj/item/device/binoculars/seolite
	name = "Seolite field glasses"
	desc = "The eyepieces slide apart on a toothed rail."
	icon = LAB_ART

/obj/item/gun/launcher/syringe/seolite
	name = "Seolite injector rifle"
	default_quality = QUALITY_AVERAGE
	desc = "A bronze spring runs beneath a translucent green bolt."
	icon = LAB_ART
	item_icons = list(slot_l_hand_str = LAB_ART, slot_r_hand_str = LAB_ART)
	item_state_slots = list(slot_l_hand_str = "syringegun_l", slot_r_hand_str = "syringegun_r")

/obj/item/syringe_cartridge/seolite
	icon = LAB_ART

/obj/item/reagent_containers/syringe/drugs/seolite
	name = "Seolite specimen syringe"
	desc = "The graduation marks are etched in pairs."
	icon = LAB_ART

/obj/item/reagent_containers/syringe/ld50_syringe/choral/seolite
	name = "large Seolite syringe"
	desc = "A heavy syringe with a broad plunger."
	icon = LAB_ART

/obj/item/reagent_containers/glass/bottle/seolite_acid/New()
	..()
	reagents.add_reagent(/datum/reagent/acid/hydrochloric, 20)

/obj/item/reagent_containers/glass/bottle/seolite_lithium/New()
	..()
	reagents.add_reagent(/datum/reagent/lithium, 20)

/obj/structure/table/warhammer/viewing
	desc = "A low wooden table."
	material = MATERIAL_WOOD
	icon = LAB_ART
	icon_state = "woodentable"

/obj/item/toy/therapy_blue/seolite
	name = "child's doll"
	desc = "A little cloth doll with a row of stitches across its belly."
	icon = LAB_ART

/obj/item/toy/figure/assistant/seolite
	name = "painted figurine"
	desc = "A small figure in a green coat. The paint has rubbed off its feet."
	icon = LAB_ART

/obj/item/storage/fancy/crayons/seolite
	name = "Seolite crayon case"
	desc = "A little wooden case stained with coloured wax."
	icon = LAB_ART

/obj/item/storage/fancy/crayons/seolite/on_update_icon()
	icon_state = "[initial(icon_state)][opened ? "open" : ""]"
	ClearOverlays()
	for(var/obj/item/pen/crayon/stick in contents)
		AddOverlays(image('icons/obj/crayons.dmi', stick.colourName))

/obj/structure/hivedecor/groomlake/game_terminal
	name = "damaged game terminal"
	desc = "A row of coloured counters sits behind the cracked screen. Two of the keys are missing."
	icon = LAB_ART
	icon_state = "oldcomp"

/area/groomlake/containment
	dynamic_lighting = TRUE

// A permanent part of the wall. The glass still admits light from the corridor.
/turf/unsimulated/wall/fakeglass/groomlake
	name = "sealed BIOHAZARD airlock"
	desc = "The bolts are down. A weld runs the full length of the seam."
	icon = 'icons/obj/doors/Doorextglass.dmi'
	icon_state = "door_closed"
	blocks_air = TRUE

/obj/effect/groomlake/human_remains
	name = "human remains"
	desc = "A human skull and a few scattered bones."
	gender = PLURAL
	color = "#d6c6ae"

/obj/effect/groomlake/human_remains/child
	name = "tiny bones"
	desc = "The skull is small enough to fit in one hand. These are the bones of a human child."

/obj/effect/groomlake/human_remains/child/Initialize()
	. = ..()
	transform = matrix().Scale(0.65)

#undef LAB_ART

/turf/unsimulated/floor/groomlake/vat_walkway
	icon = 'icons/map_project/port/vat_basin.dmi'
	icon_state = "deck"

/turf/unsimulated/wall/groomlake/vat
	name = "vat housing"
	icon = 'icons/map_project/port/vat_basin.dmi'
	icon_state = "wall"
	color = null

/obj/structure/railing/mapped/vat
	icon = 'icons/map_project/port/vat_rails.dmi'
	icon_state = "upright"
	init_color = "#ffffff"

// The bars and their posts fit on the collision edge, including double-sided catwalks.
/obj/structure/railing/mapped/vat/on_update_icon(update_neighbors = TRUE)
	ClearOverlays()
	icon_state = density ? "upright" : "lowered"
	layer = density && dir == SOUTH ? ABOVE_HUMAN_LAYER : OBJ_LAYER

/obj/effect/groomlake/vat_trim
	name = "vat fittings"
	icon = 'icons/map_project/port/vat_basin.dmi'
	icon_state = "rim_n"
	mouse_opacity = MOUSE_OPACITY_UNCLICKABLE
	layer = TURF_DETAIL_LAYER + 0.01

/obj/structure/closet/warhammer/decontamination/vat
	name = "vat attendant's locker"
	desc = "A short length of hose still hangs from the broken coupling in the door."

/obj/structure/closet/warhammer/decontamination/vat/WillContain()
	return list(/obj/random/loot/seolite/vat_attendant)

/obj/structure/hivedecor/groomlake/storage_terminal/vat
	name = "ancient pylon"
	desc = "Small characters move across the glass at the base of the pylon."
	icon = 'icons/map_project/port/vat_basin.dmi'
	icon_state = "pylon"
	record = {"<b>Culture register</b>
		<p>All six beds were seeded from the same strip of daemonic flesh. The cuttings in the shallow trays have taken root. Two have flowered.</p>
		<p>The keepers have counted eleven young in the deep vat. Separate them before the next feeding. We lost three to the largest yesterday.</p>"}

/obj/structure/hivedecor/groomlake/storage_terminal/vat/east
	record = {"<b>Night watch</b>
		<p>We drained the west vat to replace the lower gauge. There was a hole in the lining behind it. The roots have followed the waste pipe as far as the kitchens.</p>
		<p>Neither keeper has come back. I can hear the young calling to one another under the floor.</p>"}

/obj/item/exploration_loot/crossroads/vat_badge
	name = "split Seolite data card"
	desc = "Three bars are cut into the glass. The split runs through every contact."
	icon = 'icons/map_project/port/seolite_security.dmi'
	icon_state = "data_3"
	sales_price = 75

#define SOUTHERN_LAB_ART 'icons/map_project/port/seolite_southern.dmi'

/obj/machinery/optable/seolite
	name = "Seolite operating table"
	desc = "A narrow channel runs round the edge of the slab to a drain at the foot."
	icon = SOUTHERN_LAB_ART
	init_flags = 0

/obj/machinery/optable/seolite/Crossed(atom/movable/arrival)
	. = ..()
	if(ishuman(arrival))
		START_PROCESSING_MACHINE(src, MACHINERY_PROCESS_SELF)

/obj/machinery/optable/seolite/Process()
	check_victim()
	// A standing patient can lie down without crossing the table again.
	if(!(locate(/mob/living/carbon/human) in loc))
		return PROCESS_KILL

/obj/item/organ/internal/eyes/robot/seolite/robotize()
	. = ..()
	name = "Seolite optical sensor"
	icon = SOUTHERN_LAB_ART

/obj/item/reagent_containers/hypospray/autoinjector/coagulant/seolite
	name = "Seolite clotting injector"
	icon = 'icons/map_project/port/seolite_security.dmi'

/obj/item/storage/firstaid/surgery/seolite
	name = "Seolite surgical case"
	desc = "The instruments sit in a bed of moulded green resin."
	icon = SOUTHERN_LAB_ART

/obj/item/stack/animalhide/human/groomlake
	desc = "A thin sheet of human skin. Pinholes run along the edges."
	icon = SOUTHERN_LAB_ART

/obj/structure/closet/crate/warhammer/freezer/security/grafts
	name = "graft freezer"
	desc = "A rack of shallow trays fills the inside of the cabinet."

/obj/structure/closet/crate/warhammer/freezer/security/grafts/WillContain()
	return list(/obj/item/stack/animalhide/human/groomlake = 2)

/obj/structure/closet/warhammer/iron_c/theatre
	name = "surgical cabinet"
	desc = "A row of narrow drawers beneath a pair of iron doors."

/obj/structure/closet/warhammer/iron_c/theatre/WillContain()
	return list(/obj/random/loot/seolite/theatre, /obj/item/storage/med_pouch/trauma/seolite)

/obj/structure/hivedecor/groomlake/storage_terminal/theatre
	name = "transfer terminal"
	desc = "The glass displays two rows of figures. A thick cable hangs loose beneath the keys."
	icon_state = "oldcomp"
	record = {"<b>Transfer register</b>
		<p>Two human subjects received from Product Storage. The graft on the first has taken. The second tore his stitches out during the night.</p>
		<p>Keep the dressings from both tables. The last lot put out fine white roots in the wash basin.</p>"}

/obj/structure/hivedecor/groomlake/storage_terminal/fabricator
	name = "tissue fabricator"
	desc = "A cloudy film coats the inside of the cylinder. The glass is warm."
	icon = SOUTHERN_LAB_ART
	icon_state = "borgcharger0(old)"
	record = {"<b>Attendant's entry</b>
		<p>I drew off three vials before they sent the rest down to the vats. A drop closed the cut on my thumb before I could wipe it off.</p>
		<p>I have asked for the skin from the first table. I want to see what grows under it.</p>"}

/obj/item/storage/fancy/smokable/cigar/seolite
	name = "lacquered cigar case"
	desc = "The dark lacquer has worn away at the corners."
	icon = SOUTHERN_LAB_ART

/obj/item/flame/lighter/zippo/seolite
	name = "brass lighter"
	desc = "Three hooked characters are stamped into the lid."
	icon = SOUTHERN_LAB_ART

/obj/structure/hivedecor/groomlake/research_shelf
	name = "research shelf"
	desc = "Several rows of scroll cases lie on their sides."
	icon = SOUTHERN_LAB_ART
	icon_state = "bookcase_small"

/obj/structure/hivedecor/groomlake/research_shelf/cache
	desc = "Several rows of scroll cases lie on their sides. A strip of brass protrudes beneath the bottom shelf."
	var/searched = FALSE

/obj/structure/hivedecor/groomlake/research_shelf/cache/attack_hand(mob/user)
	if(!CanPhysicallyInteract(user))
		return
	if(searched)
		to_chat(user, SPAN_NOTICE("The drawer is empty."))
		return TRUE
	searched = TRUE
	desc = "A shallow drawer hangs open beneath the scroll cases."
	user.visible_message(SPAN_NOTICE("\The [user] pulls a shallow drawer out from under the shelf."))
	new /obj/random/loot/seolite/private_research(get_turf(user))
	return TRUE

#undef SOUTHERN_LAB_ART

#define CRUCIBLE_ART 'icons/map_project/port/seolite_crucible.dmi'

/obj/structure/table/warhammer/seolite/crucible
	name = "engraved workbench"
	desc = "Three hooked characters are inlaid in the stone with fine strips of brass."
	icon = CRUCIBLE_ART
	icon_state = "talismanaltar"

/obj/structure/table/warhammer/seolite/crucible/update_desc()
	return

/obj/item/device/depth_scanner/seolite
	name = "Seolite depth scanner"
	icon = CRUCIBLE_ART

/obj/structure/hivedecor/groomlake/press
	name = "Seolite press"
	desc = "A brass lever projects from the housing. The jaws are clamped shut around a metal case."
	icon = CRUCIBLE_ART
	icon_state = "coinpress0"
	var/spent = FALSE

/obj/structure/hivedecor/groomlake/press/attack_hand(mob/user)
	if(!CanPhysicallyInteract(user))
		return
	if(spent)
		to_chat(user, SPAN_NOTICE("The lever is jammed."))
		return TRUE
	spent = TRUE
	icon_state = "coinpress1"
	visible_message(SPAN_NOTICE("The press groans as its jaws draw apart."))
	addtimer(new Callback(src, PROC_REF(release_case)), 3 SECONDS)
	return TRUE

/obj/structure/hivedecor/groomlake/press/proc/release_case()
	icon_state = initial(icon_state)
	desc = "The jaws stand apart. The brass lever has snapped off at the base."
	visible_message(SPAN_NOTICE("The case splits open and its contents drop onto the floor."))
	// The chute faces the open space north of the two machines.
	var/turf/drop = get_step(src, NORTH)
	if(prob(25))
		new /obj/random/loot/dungeon_relic(drop)
	else
		new /obj/random/loot/seolite/forge_salvage(drop)

/obj/structure/hivedecor/groomlake/bronze_cache
	name = "bronze statue"
	desc = "A shallow drawer sits in the plinth beneath a row of metal samples."
	icon = 'icons/cadia-sprites/migrated/clockwork.dmi'
	icon_state = "tinkerscache"
	var/emptied = FALSE

/obj/structure/hivedecor/groomlake/bronze_cache/attack_hand(mob/user)
	if(!CanPhysicallyInteract(user))
		return
	if(emptied)
		to_chat(user, SPAN_NOTICE("The drawer is empty."))
		return TRUE
	emptied = TRUE
	user.visible_message(SPAN_NOTICE("\The [user] tips the contents of the drawer onto the floor."))
	new /obj/random/loot/seolite/crucible_metals(get_turf(user))
	return TRUE

#undef CRUCIBLE_ART

/obj/structure/hivedecor/groomlake/growing_tray
	name = "Seolite growing tray"
	desc = "Pale roots run through the clear stone of the trough. Fine brass teeth line the rim."
	icon = 'icons/map_project/port/seolite_botany.dmi'
	icon_state = "roots"
	var/datum/seed/crop

/obj/structure/hivedecor/groomlake/growing_tray/Initialize()
	. = ..()
	// Both take two mutations from the ship's stock. Roll once per rootstock.
	crop = SSplants.seeds[pick("deathberries", "bluespacetomato")]
	name = "[initial(name)] ([crop.seed_name])"
	regrow()

/obj/structure/hivedecor/groomlake/growing_tray/attack_hand(mob/user)
	if(!CanPhysicallyInteract(user))
		return
	if(icon_state == "roots")
		to_chat(user, SPAN_NOTICE("Only the roots and a few tender shoots remain."))
		return TRUE
	icon_state = "roots"
	addtimer(new Callback(src, PROC_REF(regrow)), 5 MINUTES)
	crop.harvest(user, force_amount = 1)
	return TRUE

/obj/structure/hivedecor/groomlake/growing_tray/proc/regrow()
	icon_state = crop.name

/obj/structure/hivedecor/groomlake/root_feeder
	name = "mineral reservoir"
	desc = "A hard white crust has formed around the mouths of the pipes."
	icon = 'icons/map_project/port/seolite_botany.dmi'
	icon_state = "reservoir"

/obj/structure/hivedecor/groomlake/seed_archive
	name = "seed archive"
	desc = "Each little brass drawer holds the husk of a single seed."
	icon = 'icons/map_project/port/seolite_botany.dmi'
	icon_state = "archive"

/obj/structure/closet/warhammer/iron_c/botany
	name = "specimen cabinet"
	desc = "A spray of hooked leaves is engraved on the iron doors."

/obj/structure/closet/warhammer/iron_c/botany/WillContain()
	return list(/obj/random/loot/seolite/botany)
