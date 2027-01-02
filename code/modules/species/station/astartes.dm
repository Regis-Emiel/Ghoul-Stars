/datum/species/human/astartes
	name = SPECIES_ASTARTES
	grapple_rank = 2
	grapple_modifiers = list("strength" = 1.15, "resistance" = 1.15)
	fixed_skillset = /datum/skillset/astartes
	bonus_languages = list(LANGUAGE_LOW_GOTHIC)
	organ_stability = 65
	max_pressure_diff = 140
	projectile_evasion = 0.7
	mob_size = MOB_LARGE
	name_plural = "Astartes"
	icobase = 'icons/mob/human_races/species/astartes/r_astartes.dmi'
	hidden_from_codex = FALSE
	skin_material =   MATERIAL_SKIN_GENERIC

	unarmed_types = list(/datum/unarmed_attack/stomp/astartes, /datum/unarmed_attack/punch/astartes, /datum/unarmed_attack/kick/astartes, /datum/unarmed_attack/bite/sharp/astartes)
	primitive_form = "Human"
	darksight_range = 8
	darksight_tint = DARKTINT_GOOD
	strength = STR_HIGH
	breath_pressure = 12
	slowdown = -1
	total_health = 260
	trauma_survival = 120 SECONDS
	arrest_survival = 75 SECONDS
	exsanguination_survival = 45 SECONDS
	brute_mod = 0.63
	burn_mod = 0.68
	stun_mod = 0.65
	oxy_mod = 0.8
	weaken_mod = 0.6
	flash_mod = 0.5
	toxins_mod = 0.3
	radiation_mod = 0.05 //Melanochrome.
	blood_volume = 1000
	silent_steps = TRUE

	health_hud_intensity = 2
	hunger_factor = DEFAULT_HUNGER_FACTOR * 0.2

	min_age = 25
	max_age = 250

	description = "Much of the work of making a Space Marine falls to the Apothecaries of his Chapter. Beneath the fused ribs of a warrior of the Adeptus Astartes lie two hearts and a multi-lung. Larraman cells seal minor wounds, though a torn artery still requires treatment. With his Sus-an membrane intact, a wounded Marine can enter a brief period of suspended animation."

	cold_level_1 = SYNTH_COLD_LEVEL_1
	cold_level_2 = SYNTH_COLD_LEVEL_2 //Astartes can survive plagues and injuries that would kill most humans five times over. Should survive hostile planets. Still need to breath tho.
	cold_level_3 = SYNTH_COLD_LEVEL_3

	heat_level_1 = 520
	heat_level_2 = 580
	heat_level_3 = 1900

	hazard_high_pressure = HAZARD_HIGH_PRESSURE * 1.4
	warning_high_pressure = WARNING_HIGH_PRESSURE * 1.4
	warning_low_pressure = 50
	hazard_low_pressure = -1
	species_flags = SPECIES_FLAG_NO_SCAN | SPECIES_FLAG_NEED_DIRECT_ABSORB | SPECIES_FLAG_NO_SLIP | SPECIES_FLAG_NO_MINOR_CUT | SPECIES_FLAG_NO_TANGLE
	spawn_flags = SPECIES_NO_FBP_CONSTRUCTION | SPECIES_NO_FBP_CHARGEN | SPECIES_CAN_JOIN
	appearance_flags = SPECIES_APPEARANCE_HAS_HAIR_COLOR | SPECIES_APPEARANCE_HAS_LIPS | SPECIES_APPEARANCE_HAS_UNDERWEAR | SPECIES_APPEARANCE_HAS_SKIN_TONE_NORMAL |SPECIES_APPEARANCE_HAS_SKIN_COLOR | SPECIES_APPEARANCE_HAS_EYE_COLOR
	blood_color = "#dc143c" 

	move_trail = /obj/decal/cleanable/blood/tracks

	heat_discomfort_level = 450
	heat_discomfort_strings = list(
		"You feel too warm.",
		"You feel the heat start to become uncomfortable.",
		"You feel very warm."
		)

	cold_discomfort_level = 50
	cold_discomfort_strings = list(
		"You feel chilly.",
		"You feel cold.",
		"Your skin chills."
		)

	base_auras = list(
		/obj/aura/regenerating/human/astartes
		)

	inherent_verbs = list(
		/mob/living/carbon/human/proc/omophagea,
		/mob/living/carbon/human/proc/sus_an_trance
	)

	override_limb_types = list(
		BP_CHEST = /obj/item/organ/external/chest/astartes,
		BP_GROIN = /obj/item/organ/external/groin/astartes,
		BP_HEAD = /obj/item/organ/external/head/astartes,
		BP_L_ARM = /obj/item/organ/external/arm/astartes,
		BP_R_ARM = /obj/item/organ/external/arm/right/astartes,
		BP_L_HAND = /obj/item/organ/external/hand/astartes,
		BP_R_HAND = /obj/item/organ/external/hand/right/astartes,
		BP_L_LEG = /obj/item/organ/external/leg/astartes,
		BP_R_LEG = /obj/item/organ/external/leg/right/astartes,
		BP_L_FOOT = /obj/item/organ/external/foot/astartes,
		BP_R_FOOT = /obj/item/organ/external/foot/right/astartes
	)

	has_organ = list(
		BP_SECONDARY_HEART = /obj/item/organ/internal/heart/astartes/secondary,
		BP_LARRAMAN = /obj/item/organ/internal/larraman,
		BP_BLACK_CARAPACE = /obj/item/organ/internal/black_carapace,
		BP_HEART =    /obj/item/organ/internal/heart/astartes,
		BP_STOMACH =  /obj/item/organ/internal/stomach,
		BP_LUNGS =    /obj/item/organ/internal/lungs/astartes,
		BP_LIVER =    /obj/item/organ/internal/liver/astartes,
		BP_KIDNEYS =  /obj/item/organ/internal/kidneys/astartes,
		BP_EYES =   /obj/item/organ/internal/eyes/astartes,
		BP_BRAIN =  /obj/item/organ/internal/brain/astartes,
		BP_PROGENOID_LOWER = /obj/item/organ/internal/progenoid,
		BP_PROGENOID_UPPER = /obj/item/organ/internal/progenoid/upper
		)

	descriptors = list(
		/datum/mob_descriptor/height = 2,
		/datum/mob_descriptor/build = 2
		)

	available_cultural_info = list(
		TAG_CULTURE = list(
			CULTURE_HUMAN_IMPERIAL
		)
	)

	traits = list(
		/singleton/trait/general/fast = TRAIT_LEVEL_MAJOR,
		/singleton/trait/general/steady = TRAIT_LEVEL_MODERATE,
		/singleton/trait/general/toughness = TRAIT_LEVEL_MODERATE,
		/singleton/trait/general/pain_tolerance = TRAIT_LEVEL_MODERATE,
		/singleton/trait/boon/filtered_blood = TRAIT_LEVEL_EXISTS,
		/singleton/trait/boon/cast_iron_stomach = TRAIT_LEVEL_EXISTS
	)

/datum/species/human/astartes/New()
	..()
	// The fused rib cage protects the torso without impeding marksmanship.
	injury_modifiers["torso_projectile"] = 0.74
	injury_modifiers["head_projectile"] = 0.84

/datum/skillset/astartes
	skills_transferable = FALSE
	default_value = SKILL_BASIC
	skill_list = list(
		SKILL_STRENGTH = SKILL_PRIMARIS,
		SKILL_COMBAT = SKILL_LEGEND,
		SKILL_GUNS = SKILL_LEGEND,
		SKILL_VIGOR = SKILL_LEGEND,
		SKILL_WILLPOWER = SKILL_MASTER,
		SKILL_DEXTERITY = SKILL_LEGEND,
		SKILL_EVA = SKILL_EXPERIENCED,
		SKILL_MEDICAL = SKILL_TRAINED
	)

/datum/skill_buff/omophagea
	limit = 1
	body_buff_cap = SKILL_EXPERIENCED

/mob/living/carbon/human/proc/omophagea()
	set name = "Omophagea"
	set category = "Abilities"
	set desc = "Consume a limb from a held corpse to recall one practical skill for five minutes."
	var/obj/item/grab/G = get_active_hand()
	var/mob/living/carbon/human/T
	if(istype(G))
		T = G.affecting
	if(!istype(T) || T.stat != DEAD || !zone_sel)
		to_chat(src, SPAN_WARNING("Hold a corpse and select a limb."))
		return
	var/obj/item/organ/external/E = T.get_organ(zone_sel.selecting)
	if(!can_sample_memory(G, T, E))
		to_chat(src, SPAN_WARNING("You need accessible flesh and a clear mind."))
		return
	visible_message(SPAN_WARNING("[src] begins feeding on [T]'s [E.name]."))
	if(!do_after(src, 5 SECONDS, T, DO_PUBLIC_UNIQUE) || !can_sample_memory(G, T, E))
		return
	var/tag = E.organ_tag
	E.droplimb(0, DROPLIMB_BLUNT)
	if(T.get_organ(tag) == E)
		return
	if(recall_practical_skill(T))
		to_chat(src, SPAN_NOTICE("An unfamiliar sequence of practiced movements comes to mind."))
	else
		to_chat(src, SPAN_NOTICE("The impressions fade before you can make sense of them."))

/mob/living/carbon/human/proc/can_sample_memory(obj/item/grab/G, mob/living/carbon/human/T, obj/item/organ/external/E)
	if(!istype(species, /datum/species/human/astartes) || incapacitated() || QDELETED(G) || get_active_hand() != G)
		return FALSE
	if(QDELETED(T) || T == src || G.affecting != T || T.stat != DEAD || !Adjacent(T) || (MUTATION_HUSK in T.mutations))
		return FALSE
	if(QDELETED(E) || E.owner != T || T.get_organ(E.organ_tag) != E || !E.can_sample_limb())
		return FALSE
	var/obj/item/organ/internal/brain/astartes/B = internal_organs_by_name[BP_BRAIN]
	var/obj/item/organ/internal/stomach/S = internal_organs_by_name[BP_STOMACH]
	return istype(B) && B.is_usable() && S?.is_usable() && can_eat(T) && !too_many_buffs(/datum/skill_buff/omophagea)

/obj/item/organ/external/proc/can_sample_limb()
	if(is_stump() || vital || !(limb_flags & ORGAN_FLAG_CAN_AMPUTATE) || BP_IS_ROBOTIC(src) || BP_IS_CRYSTAL(src))
		return FALSE
	return organ_tag in list(BP_L_ARM, BP_R_ARM, BP_L_HAND, BP_R_HAND, BP_L_LEG, BP_R_LEG, BP_L_FOOT, BP_R_FOOT)

/mob/living/carbon/human/proc/recall_practical_skill(mob/living/carbon/human/T)
	// Only procedural memories. Never copy a mind, identity or role.
	var/list/choices = list()
	for(var/skill in list(SKILL_MEDICAL, SKILL_PILOT, SKILL_CONSTRUCTION, SKILL_ELECTRICAL, SKILL_COMPUTER, SKILL_ENGINES, SKILL_DEVICES))
		if(T.skillset.skill_list[skill] > get_skill_value(skill) && get_skill_value(skill) < SKILL_EXPERIENCED)
			choices += skill
	if(!length(choices))
		return FALSE
	var/list/bonus = list()
	bonus[pick(choices)] = 1
	return buff_skill(bonus, 5 MINUTES, /datum/skill_buff/omophagea)

/mob/living/carbon/human/proc/sus_an_trance()
	set name = "Sus-an Trance"
	set category = "Abilities"
	set desc = "Enter suspended animation for one minute. You cannot act or wake yourself during the trance."
	if(stat != CONSCIOUS || incapacitated() || InStasis())
		return
	var/obj/item/organ/internal/brain/astartes/B = internal_organs_by_name[BP_BRAIN]
	if(!istype(B) || !B.native_implant(/obj/item/organ/internal/brain/astartes) || !B.is_usable() || world.time < B.trance_ready)
		to_chat(src, SPAN_WARNING("Your Sus-an membrane is unresponsive."))
		return
	B.trance_until = world.time + 1 MINUTE
	B.trance_ready = B.trance_until + 4 MINUTES
	visible_message(SPAN_NOTICE("[src] falls still."), SPAN_NOTICE("Your heartbeat slows as you enter suspended animation."))
	SetStasis(10, STASIS_INNATE)
	set_stat(UNCONSCIOUS)

/datum/species/human/astartes/handle_death(mob/living/carbon/human/H)
	var/obj/item/organ/internal/brain/astartes/B = H.internal_organs_by_name[BP_BRAIN]
	if(istype(B))
		B.end_trance()
	return ..()
