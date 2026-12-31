/datum/species/human/spacer
	name = SPECIES_SPACER
	name_plural = "Space-Adapted Humans"
	description = "Generations in the lower decks of voidships have left Spacers tall and lightly built. They are quick to sidestep incoming fire. They see well in dim light and tolerate thin air, toxins and radiation, but their bones break more easily."
	icobase =     'icons/mob/human_races/species/human/subspecies/spacer_body.dmi'
	preview_icon= 'icons/mob/human_races/species/human/subspecies/spacer_preview.dmi'

	oxy_mod =   0.35
	toxins_mod =   0.7
	total_health = 185
	brute_mod = 0.88
	projectile_evasion = 0.4
	radiation_mod = 0.5
	darksight_range = 4
	darksight_tint = DARKTINT_MODERATE

	descriptors = list(
		/datum/mob_descriptor/height,
		/datum/mob_descriptor/build = -1
		)

	appearance_flags = SPECIES_APPEARANCE_HAS_HAIR_COLOR | SPECIES_APPEARANCE_HAS_SKIN_TONE_SPCR | SPECIES_APPEARANCE_HAS_LIPS | SPECIES_APPEARANCE_HAS_UNDERWEAR | SPECIES_APPEARANCE_HAS_EYE_COLOR
	species_flags = SPECIES_FLAG_LOW_GRAV_ADAPTED

	hazard_high_pressure = HAZARD_HIGH_PRESSURE * 0.9            // Dangerously high pressure.
	warning_high_pressure = WARNING_HIGH_PRESSURE * 0.9          // High pressure warning.
	warning_low_pressure = WARNING_LOW_PRESSURE * 0.9            // Low pressure warning.
	hazard_low_pressure = HAZARD_LOW_PRESSURE * 0.9              // Dangerously low pressure.

/datum/species/human/vatgrown
	name = SPECIES_VATGROWN
	name_plural = "Vat-Grown Humans"
	description = "With cloning technology having become commercially viable in the late 21st century, \
	vat-grown humans have become commonplace throughout human space. Some vat-grown humans trace their \
	origins to colonization projects - prior to the advent of mainstream Warp travel, cloning was \
	often used alongside sleeper ships to populate distant new colonies and installations. While modern \
	spaceflight has made these colonization practices less necessary, they still persist in some parts of \
	human space. Most vat-grown humans today come from families who could not or chose not to have children \
	naturally, however. This is an expensive process, and most families that can afford it are well-off. \
	<br/><br/>Vat-grown humans tend to be paler than baseline, though those with darker skin better display \
	the dull, greenish hue resulting from their artificial growth. Vat-grown humans have no appendix and \
	fewer inherited genetic disabilities but have a weakened metabolism."
	icobase =     'icons/mob/human_races/species/human/subspecies/vatgrown_body.dmi'
	preview_icon= 'icons/mob/human_races/species/human/subspecies/vatgrown_preview.dmi'

	toxins_mod =   0.95
	radiation_mod = 0.45
	has_organ = list(
		BP_HEART =    /obj/item/organ/internal/heart,
		BP_STOMACH =  /obj/item/organ/internal/stomach,
		BP_LUNGS =    /obj/item/organ/internal/lungs,
		BP_LIVER =    /obj/item/organ/internal/liver,
		BP_KIDNEYS =  /obj/item/organ/internal/kidneys,
		BP_BRAIN =    /obj/item/organ/internal/brain,
		BP_EYES =     /obj/item/organ/internal/eyes
		)

	additional_available_cultural_info = list(
		TAG_CULTURE = list(CULTURE_HUMAN_IMPERIAL)
	)
	default_cultural_info = list(
		TAG_CULTURE = CULTURE_HUMAN_IMPERIAL
	)

/datum/species/human/mule
	name = SPECIES_PSYKER
	name_plural = "Psykers"
	description = "Psionics are a relatively new phenomenon, theorized to be linked to long-term exposure to deep, \
	uninhabited space. Sometimes, rarely, spacers and frontier colonists inhabiting the very fringes of civilization \
	develop a strange affinity for psionic operancy. Derogatorily known as \"mules\", these individuals are often \
	frail and prone to physical illness. Their physiology rejects prosthetics and synthetic organs, and their lifespans \
	are short, but their raw psionic potential is unmatched."
	preview_icon= 'icons/mob/human_races/species/human/subspecies/mule_preview.dmi'
	toxins_mod =    0.85
	brute_mod = 0.9
	burn_mod = 0.7
	flash_mod =     1.1
	weaken_mod = 0.85
	stun_mod = 0.95
	min_age =       18
	max_age =       500

/datum/species/human/mule/handle_post_spawn(mob/living/carbon/human/H)
	H.mark_psychic_latency()
	var/obj/item/organ/external/E = pick(H.organs)
	if(!BP_IS_ROBOTIC(E))
		E.mutate()
		E.limb_flags |= ORGAN_FLAG_DEFORMED
		E.status |= ORGAN_DISFIGURED
		E.status |= ORGAN_MUTATED

/datum/species/human/techpriest
	override_organ_types = list(BP_EYES = /obj/item/organ/internal/eyes/robot/mechanicus)
	name = SPECIES_TECHPRIEST
	bonus_languages = list(LANGUAGE_MECHANICUS)
	name_plural = "Tech-Priests"
	siemens_coefficient = 1.1
	spawn_flags = SPECIES_IS_RESTRICTED
	hidden_from_codex = TRUE
	var/skin_type = /obj/item/organ/internal/augment/armor/skin
	var/spine_type = /obj/item/organ/internal/augment/spine
	var/has_mechadendrites = FALSE
	base_auras = list(/obj/aura/techpriest)
	traits = list(/singleton/trait/general/vox_key_duplication = TRAIT_LEVEL_EXISTS)

/datum/species/human/techpriest/handle_limbs_setup(mob/living/carbon/human/H)
	..()
	H.fit_mechanicus_extremities()

/datum/species/human/techpriest/handle_post_spawn(mob/living/carbon/human/H)
	..()
	H.install_priest_augments(skin_type, spine_type, has_mechadendrites)

/datum/species/human/techpriest/senior
	var/list/limb_augments
	name = SPECIES_DATASMITH
	name_plural = "Data Smiths"
	total_health = 215
	siemens_coefficient = 1.2

/datum/species/human/techpriest/senior/explorator
	override_organ_types = list(BP_EYES = /obj/item/organ/internal/eyes/robot/mechanicus/magos)
	limb_augments = list(
		BP_L_HAND = /obj/item/organ/internal/augment/active/polytool/engineer/standard,
		BP_L_ARM = /obj/item/organ/internal/augment/active/item/weapon/blade,
		BP_R_ARM = /obj/item/organ/internal/augment/active/item/auspex
	)
	name = SPECIES_MAGOS_EXPLORATOR
	name_plural = "Magos Explorators"
	total_health = 235
	siemens_coefficient = 1.35
	slowdown = 0.25
	skin_type = /obj/item/organ/internal/augment/armor/skin/explorator
	spine_type = /obj/item/organ/internal/augment/spine/explorator
	has_mechadendrites = TRUE

/datum/species/human/techpriest/senior/biologis
	override_organ_types = list(BP_EYES = /obj/item/organ/internal/eyes/robot/mechanicus/magos)
	limb_augments = list(
		BP_L_HAND = /obj/item/organ/internal/augment/active/polytool/surgical,
		BP_R_HAND = /obj/item/organ/internal/augment/active/polytool/engineer/standard,
		BP_L_ARM = /obj/item/organ/internal/augment/active/item/injector,
		BP_R_ARM = /obj/item/organ/internal/augment/active/item/diagnostic
	)
	name = SPECIES_MAGOS_BIOLOGIS
	name_plural = "Magos Biologis"
	total_health = 225
	oxy_mod = 0.4
	spine_type = /obj/item/organ/internal/augment/spine/biologis
	has_mechadendrites = TRUE

/datum/species/human/techpriest/senior/handle_limbs_setup(mob/living/carbon/human/H, list/implants = limb_augments)
	..()
	if(!implants)
		return
	// Character preferences can reset prosthetics after species creation.
	for(var/tag in list(BP_L_ARM, BP_R_ARM, BP_L_LEG, BP_R_LEG))
		var/obj/item/organ/external/limb = H.get_organ(tag)
		if(limb && !limb.is_stump())
			limb.robotize(keep_organs = TRUE)
			limb.fit_prosthesis(/singleton/prosthesis/mechanicus)
	for(var/tag in implants)
		var/obj/item/organ/external/limb = H.get_organ(tag)
		if(!limb || H.internal_organs_by_name["[tag]_aug"])
			continue
		var/path = implants[tag]
		var/obj/item/organ/internal/augment/A = new path(H)
		if(A.surgery_configure(H, H, limb) || !A.replaced(H, limb, TRUE))
			qdel(A)

/datum/species/human/techpriest/senior/handle_post_spawn(mob/living/carbon/human/H)
	..()
	fit_las_emitter(H)

/datum/species/human/techpriest/senior/proc/fit_las_emitter(mob/living/carbon/human/H)
	var/obj/item/organ/external/head = H.get_organ(BP_HEAD)
	if(!head)
		return
	var/obj/item/organ/internal/augment/active/las_emitter/emitter
	if(name == SPECIES_DATASMITH)
		emitter = new /obj/item/organ/internal/augment/active/las_emitter/datasmith(H)
	else
		emitter = new /obj/item/organ/internal/augment/active/las_emitter(H)
	emitter.replaced(H, head, TRUE)

/obj/aura/techpriest
	name = "Motive Force"
	var/techpriest_energy = 100
