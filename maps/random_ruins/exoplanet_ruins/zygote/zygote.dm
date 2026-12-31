#include "equipment.dm"
#include "x27.dm"
#include "creature.dm"
#include "personnel.dm"
#include "signal_stone.dm"
#include "research.dm"
#include "spawn.dm"

/datum/map_template/ruin/exoplanet/zygote_medical
	name = "Zygote medical hab"
	id = "zygote_medical"
	description = "A prefabricated medical dome with a damaged laboratory."
	suffixes = list("zygote/medical.dmm")
	// The snow camp places all three habs together.
	template_flags = TEMPLATE_FLAG_CLEAR_CONTENTS | TEMPLATE_FLAG_NO_RUINS | TEMPLATE_FLAG_RUIN_STARTS_DISALLOWED
	ruin_tags = RUIN_HUMAN | RUIN_HABITAT

/turf/simulated/wall/warhammer/zygote
	name = "insulated panel"
	desc = "A ribbed metal panel with a blue stripe down the middle."
	icon = 'icons/map_project/port/zygote.dmi'
	icon_state = "panel0"
	walltype = "panel"

/obj/machinery/door/unpowered/shuttle/zygote
	stat_immune = MACHINE_STAT_NOSCREEN | MACHINE_STAT_NOINPUT | MACHINE_STAT_NOPOWER

/singleton/flooring/tiling/zygote
	icon = 'icons/map_project/port/zygote.dmi'
	icon_base = "deck"

/singleton/flooring/tiling/zygote/sterile
	icon_base = "sterile"
	build_type = /obj/item/stack/tile/floor_white

/singleton/flooring/tiling/zygote/tread
	icon_base = "tread"
	build_type = /obj/item/stack/tile/floor_dark

/turf/simulated/floor/zygote
	icon = 'icons/map_project/port/zygote.dmi'
	icon_state = "deck"
	initial_flooring = /singleton/flooring/tiling/zygote

/turf/simulated/floor/zygote/sterile
	icon_state = "sterile"
	initial_flooring = /singleton/flooring/tiling/zygote/sterile

/turf/simulated/floor/zygote/tread
	icon_state = "tread"
	initial_flooring = /singleton/flooring/tiling/zygote/tread

/obj/floor_decal/zygote
	icon = 'icons/map_project/port/zygote.dmi'
	icon_state = "cross"

/obj/structure/curtain/zygote
	name = "strip curtain"
	desc = "Overlapping strips of amber plastic hang from a metal rail."
	icon = 'icons/map_project/port/zygote.dmi'

/obj/structure/zygote_fixture
	name = "door frame"
	icon = 'icons/map_project/port/zygote.dmi'
	icon_state = "jamb"
	anchored = TRUE
	density = FALSE
	layer = ABOVE_HUMAN_LAYER

/obj/structure/zygote_fixture/lamp
	name = "strip light"
	icon_state = "lamp"
	light_range = 4
	light_power = 0.65
	light_color = "#DCEAFF"

/obj/structure/zygote_fixture/lamp/emergency
	name = "emergency light"
	icon_state = "emergency"
	light_range = 3
	light_power = 0.5
	light_color = "#FF5442"

/obj/structure/zygote_fixture/lamp/surgery
	name = "surgical lamp"
	icon_state = "surgery"
	light_range = 4
	light_power = 1
	light_color = "#E1F4FF"

/obj/structure/zygote_trolley
	name = "surgical trolley"
	desc = "A steel trolley with a shallow instrument tray and a red drawer."
	icon = 'icons/map_project/port/zygote.dmi'
	icon_state = "trolley"
	density = TRUE
	anchored = FALSE

/obj/structure/zygote_strip
	name = "guide light"
	desc = "A narrow strip of lights behind a thick glass cover."
	icon = 'icons/map_project/port/zygote.dmi'
	icon_state = "left"
	anchored = TRUE
	density = FALSE
	layer = ABOVE_TILE_LAYER
	light_range = 2
	light_power = 0.55
	light_color = "#C1E4FF"

/obj/structure/hivedecor/zygote_mixer
	name = "ruined chemical mixer"
	desc = "The front panel has been torn off. Copper wiring hangs out of the casing."
	icon = 'icons/map_project/port/zygote.dmi'
	icon_state = "mixer"

/obj/structure/table/steel/zygote
	flipped = TRUE
	atom_flags = ATOM_FLAG_NO_TEMP_CHANGE | ATOM_FLAG_CHECKS_BORDER

/obj/structure/table/steel/zygote/Initialize()
	. = ..()
	verbs -= /obj/structure/table/verb/do_flip
	verbs += /obj/structure/table/proc/do_put
	if(dir != NORTH)
		layer = ABOVE_HUMAN_LAYER

/obj/decal/cleanable/blood/zygote_spill
	icon = 'icons/map_project/port/zygote.dmi'
	icon_state = "spill"
	random_icon_states = null
	basecolor = "#FFFFFF"
	layer = ABOVE_OBJ_LAYER

/obj/decal/cleanable/blood/gibs/zygote
	fleshcolor = "#C47D6D"

/obj/decal/cleanable/blood/gibs/zygote/Initialize()
	. = ..()
	update_icon()

/obj/decal/cleanable/blood/tracks/footprints/zygote/Initialize()
	. = ..()
	AddTracks(list(), dir, dir)

/obj/decal/cleanable/blood/tracks/body/zygote
	dir = NORTH
	var/entry_dir

/obj/decal/cleanable/blood/tracks/body/zygote/Initialize()
	. = ..()
	AddTracks(list(), isnull(entry_dir) ? dir : entry_dir, dir)

/obj/decal/cleanable/zygote_entrails
	name = "entrails"
	desc = "A length of torn intestine."
	icon = 'icons/map_project/port/zygote.dmi'
	icon_state = "entrails"
	cleanable_scent = "viscera"
	layer = ABOVE_OBJ_LAYER

/obj/item/card/id/dog_tag/expedition
	name = "damaged expedition tag"
	desc = "A blackened metal tag with a broken chain. The name has been scraped away."

/mob/living/carbon/human/zygote_patient
	gender = MALE
	var/gut_hits = 0
	var/gut_frame = 0

/mob/living/carbon/human/zygote_patient/drag_weight_multiplier()
	return stat == DEAD ? 2 : ..()

/mob/living/carbon/human/zygote_patient/Initialize(mapload)
	. = ..(mapload, SPECIES_HUMAN)
	faction = MOB_FACTION_NEUTRAL
	var/obj/item/organ/external/abdomen = get_organ(BP_GROIN)
	abdomen.take_external_damage(45, 0, DAMAGE_FLAG_SHARP | DAMAGE_FLAG_EDGE)
	abdomen.disembowel()
	equip_to_slot(new /obj/item/card/id/dog_tag/expedition(src), slot_wear_id)
	// The torn suit is part of the dead pose. Only the brain remains in the body.
	death()
	for(var/obj/item/organ/internal/organ in internal_organs.Copy())
		if(organ == internal_organs_by_name[BP_BRAIN])
			continue
		organ.removed(null, FALSE)
		qdel(organ)
	update_icons()

/mob/living/carbon/human/zygote_patient/examine(mob/user)
	. = ..()
	if(stat == DEAD && !gibbing && get_dist(user, src) <= 2)
		to_chat(user, SPAN_WARNING("The black suit has split from the breastbone to the groin. Strips of the lining are embedded in the wound."))

/mob/living/carbon/human/zygote_patient/take_blood(obj/item/reagent_containers/container, amount)
	if(stat != DEAD)
		return ..()
	// Keep the vessel blood-only. Syringes and IV bags both draw through here.
	amount = min(amount, container.reagents.get_free_space(), vessel.get_reagent_amount(/datum/reagent/blood))
	if(amount <= 0)
		return FALSE
	var/contaminant = amount * 0.1
	if(!..(container, amount - contaminant))
		return FALSE
	vessel.remove_reagent(/datum/reagent/blood, contaminant)
	container.reagents.add_reagent(/datum/reagent/x27, contaminant)
	return TRUE

/mob/living/carbon/human/zygote_patient/update_icons()
	if(stat != DEAD || gibbing)
		if(icon == 'icons/map_project/port/zygote_patient.dmi')
			pixel_w = initial(pixel_w)
			default_pixel_z = initial(pixel_z) + species.pixel_offset_z
			pixel_z = default_pixel_z
		return ..()
	// Keep the pose through injury and inventory updates.
	lying_prev = lying
	update_hud()
	ClearOverlays()
	icon = 'icons/map_project/port/zygote_patient.dmi'
	icon_state = "patient"
	// Grabs animate pixel_x and pixel_y back to zero on release.
	pixel_w = -7
	default_pixel_z = -6
	pixel_z = default_pixel_z
	transform = matrix()
	if(!isnull(gut_frame))
		AddOverlays("gut[gut_frame]")

/mob/living/carbon/human/zygote_patient/apply_damage(damage = 0, damagetype = DAMAGE_BRUTE, def_zone, damage_flags = EMPTY_BITFIELD, obj/used_weapon, armor_pen, silent = FALSE, obj/item/organ/external/given_organ, mob/living/pact_source, damage_scale = roll_damage_scale(), list/hit_result, list/pending_wear, defer_health = FALSE, list/split_impact = null)
	if(stat != DEAD || gibbing || gut_hits >= 3 || defer_health || damage <= 0 || damagetype != DAMAGE_BRUTE || !(damage_flags & (DAMAGE_FLAG_MELEE | DAMAGE_FLAG_BULLET)))
		return ..()
	if(!hit_result)
		hit_result = list()
	. = ..()
	if(hit_result["dealt"] && !gibbing && !QDELETED(src))
		swing_entrails(++gut_hits)

/mob/living/carbon/human/zygote_patient/proc/swing_entrails(hit)
	set waitfor = FALSE
	var/list/frames = hit == 3 ? list(1, 3, 7, 8) : list(1, 2, 3, 4, 5, 6, 0)
	for(var/frame in frames)
		if(QDELETED(src) || gibbing || stat != DEAD || hit != gut_hits)
			return
		gut_frame = frame
		update_icons()
		sleep(1)
	if(hit != 3 || QDELETED(src) || gibbing || stat != DEAD)
		return
	gut_frame = null
	update_icons()
	var/turf/landing = get_turf(src)
	if(landing)
		var/turf/edge = get_step(landing, SOUTH)
		if(!edge || edge.density)
			edge = landing
		var/obj/decal/cleanable/zygote_entrails/spill = new(edge)
		spill.pixel_y = edge == landing ? -16 : 2
