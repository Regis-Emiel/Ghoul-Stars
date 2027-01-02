/datum/species/genestealer
	name = SPECIES_PURESTRAIN
	grapple_rank = 1
	projectile_evasion = 2
	name_plural = "Purestrain Genestealers"
	death_sound = "genestealer_death"
	default_emotes = list(/singleton/emote/audible/bug_hiss/genestealer, /singleton/emote/audible/growl/genestealer, /singleton/emote/audible/roar/genestealer)
	description = "A Tyranid bioform with a hard carapace and rending claws."
	hidden_from_codex = FALSE
	icobase = 'icons/mob/human_races/species/genestealer/r_tyranid.dmi'
	deform = 'icons/mob/human_races/species/genestealer/r_def_tyranid.dmi'
	preview_icon = null
	base_color = "#ffffff"
	limb_blend = ICON_MULTIPLY
	appearance_flags = 0
	spawn_flags = SPECIES_IS_RESTRICTED | SPECIES_NO_FBP_CONSTRUCTION | SPECIES_NO_FBP_CHARGEN
	species_flags = SPECIES_FLAG_NO_SCAN | SPECIES_FLAG_NO_EMBED
	hud_type = /datum/hud_data/genestealer
	fixed_skillset = /datum/skillset/genestealer
	inherent_verbs = list(/mob/living/proc/ventcrawl)
	has_fine_manipulation = FALSE
	mob_size = MOB_LARGE
	strength = STR_HIGH
	total_health = 220
	trauma_survival = 105 SECONDS
	arrest_survival = 65 SECONDS
	exsanguination_survival = 35 SECONDS
	las_brain_multiplier = 1.25
	override_limb_types = list(BP_HEAD = /obj/item/organ/external/head/purestrain)
	warning_low_pressure = 0
	hazard_low_pressure = 0
	cold_discomfort_level = -1
	cold_level_1 = -1
	cold_level_2 = -1
	cold_level_3 = -1
	brute_mod = 0.75
	burn_mod = 0.85
	stun_mod = 0.8
	weaken_mod = 0.8
	slowdown = -0.15
	darksight_range = 5
	darksight_tint = "#e5d6ffe0"
	skin_material = MATERIAL_SKIN_CHITIN
	unarmed_types = list(/datum/unarmed_attack/claws/strong/genestealer, /datum/unarmed_attack/bite/sharp/genestealer)
	natural_armour_values = list(
		melee = ARMOR_MELEE_FLAK,
		bullet = ARMOR_BALLISTIC_BASIC,
		laser = ARMOR_LASER_BASIC,
		energy = ARMOR_ENERGY_TEN,
		bio = ARMOR_BIO_THIRTY,
		rad = ARMOR_RAD_THIRTY
	)
	blood_color = "#762b93"
	override_organ_types = list(
		BP_HEART = /obj/item/organ/internal/heart/purestrain,
		BP_STOMACH = /obj/item/organ/internal/stomach/purestrain,
		BP_LUNGS = /obj/item/organ/internal/lungs/purestrain,
		BP_LIVER = /obj/item/organ/internal/liver/purestrain,
		BP_KIDNEYS = /obj/item/organ/internal/kidneys/purestrain,
		BP_BRAIN = /obj/item/organ/internal/brain/purestrain,
		BP_APPENDIX = /obj/item/organ/internal/appendix/purestrain,
		BP_EYES = /obj/item/organ/internal/eyes/purestrain,
		BP_GENESTEALER_GLAND = /obj/item/organ/internal/genestealer_gland
	)
	death_message = "lets out a screech and collapses."

/datum/unarmed_attack/claws/strong/genestealer
	attack_name = "rending claws"
	attack_sound = "xeno_claw"
	damage = 34

/datum/unarmed_attack/bite/sharp/genestealer
	attack_sound = "xeno_bite"

/datum/species/genestealer/New()
	..()
	// Keep the lungs without making the brood dependent on atmospheric oxygen.
	breathing_organ = null

/datum/species/genestealer/handle_environment_special(mob/living/carbon/human/H)
	// Organ processing has its own cryogenic cutoff.
	if(H.stat != DEAD)
		H.bodytemperature = max(H.bodytemperature, body_temperature)

/datum/skillset/genestealer
	skills_transferable = FALSE
	default_value = SKILL_BASIC
	skill_list = list(
		SKILL_STRENGTH = SKILL_LEGEND,
		SKILL_COMBAT = SKILL_MASTER,
		SKILL_VIGOR = SKILL_MASTER,
		SKILL_DEXTERITY = SKILL_EXPERIENCED,
		SKILL_WILLPOWER = SKILL_EXPERIENCED
	)

/datum/skillset/genestealer/patriarch
	fixed_scores = list(SKILL_STRENGTH = 34, SKILL_COMBAT = 24, SKILL_VIGOR = 26, SKILL_WILLPOWER = 24)

/datum/species/genestealer/patriarch
	fixed_skillset = /datum/skillset/genestealer/patriarch
	name = SPECIES_PATRIARCH
	death_sound = 'sound/voice/cm13/alien_queen_died.ogg'
	icobase = 'icons/mob/human_races/species/genestealer/r_patriarch.dmi'
	deform = 'icons/mob/human_races/species/genestealer/r_def_patriarch.dmi'
	pixel_offset_x = -16
	icon_width = 64
	icon_height = 56
	grapple_rank = 3
	projectile_evasion = 1.1
	mob_size = MOB_HUGE
	name_plural = "Genestealer Patriarchs"
	description = "A Purestrain that has matured into the leader of its brood."
	total_health = 270
	trauma_survival = 120 SECONDS
	arrest_survival = 75 SECONDS
	exsanguination_survival = 40 SECONDS
	override_limb_types = list(BP_HEAD = /obj/item/organ/external/head/purestrain/patriarch)
	strength = STR_VHIGH
	brute_mod = 0.65
	burn_mod = 0.75
	stun_mod = 0.7
	weaken_mod = 0.7
	slowdown = -0.05
	natural_armour_values = list(
		melee = ARMOR_MELEE_CARAPACE,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_SMALL,
		bio = ARMOR_BIO_SMALL,
		rad = ARMOR_RAD_SMALL
	)

/datum/species/genestealer/patriarch/handle_death(mob/living/carbon/human/H)
	..()
	GLOB.genestealers.patriarch_dead = TRUE
	log_admin("Genestealer: Patriarch [key_name(H)] died.")
	H.verbs -= /mob/proc/genestealer_announce
	H.verbs -= /mob/proc/genestealer_evolve_hybrid

/mob/proc/is_patriarch()
	var/mob/living/carbon/human/H = src
	return istype(H) && istype(H.species, /datum/species/genestealer/patriarch)

/mob/proc/can_evolve_patriarch()
	return GLOB.genestealers?.can_ascend(src)

/datum/hud_data/genestealer
	gear = list()
	has_internals = FALSE

/mob/proc/is_purestrain()
	var/mob/living/carbon/human/H = src
	return istype(H) && istype(H.species, /datum/species/genestealer)

/mob/living/carbon/human/get_melee_size_damage_multiplier()
	. = ..() * physiology_multiplier("melee_damage")
	if(mind?.genestealer?.adaptation == "Strength" && is_purestrain())
		. *= 1.1

/mob/living/carbon/human/proc/genestealer_pain_stun_multiplier()
	if(is_purestrain())
		return 0.5
	return has_genestealer_powers() ? 0.8 : 1

// Stub rifles use the lighter profile despite their penetration.
/datum/species/genestealer/proc/ballistic_multiplier(zone, obj/item/projectile/bullet/P)
	var/heavy = P.heavy_against_carapace()
	switch(zone)
		if(BP_HEAD)
			return heavy ? 1 : 0.7
		if(BP_CHEST, BP_GROIN)
			return heavy ? 0.65 : 0.55
	return 0.25

/mob/living/carbon/human
	var/next_genestealer_regen = 0

/mob/living/carbon/human/proc/brood_damage(amount)
	var/datum/genestealer/G = mind?.genestealer
	if(G)
		if(G.maturation_handle)
			G.maturation_damage += amount
			if(G.maturation_damage >= 5)
				G.cancel_maturation()
				visible_message(SPAN_WARNING("\The [src]'s transformation falters."))
		if(amount >= 1)
			G.reveal()
	if(is_purestrain())
		next_genestealer_regen = world.time + 10 SECONDS

/mob/living/carbon/human/proc/handle_purestrain_regeneration()
	if(world.time < next_genestealer_regen)
		return
	next_genestealer_regen = world.time + 10 SECONDS
	var/healing = is_patriarch() ? 3 : 2
	if(physical_trauma < TRAUMA_CRITICAL && (getBruteLoss() || getFireLoss()))
		var/list/damaged = get_damaged_organs(TRUE, TRUE)
		while(healing > 0 && length(damaged))
			var/obj/item/organ/external/worst
			for(var/obj/item/organ/external/E in damaged)
				if(BP_IS_ROBOTIC(E) || (E.status & (ORGAN_CUT_AWAY | ORGAN_DEAD)))
					continue
				if(!worst || E.brute_dam + E.burn_dam > worst.brute_dam + worst.burn_dam)
					worst = E
			if(!worst)
				break
			damaged -= worst
			healing = heal_brood_limb(worst, healing)
		SET_BIT(hud_updateflag, HEALTH_HUD)

	var/internal_healing = 0.5
	var/list/priority = list(internal_organs_by_name[BP_BRAIN], internal_organs_by_name[BP_HEART])
	for(var/obj/item/organ/internal/I in (priority | internal_organs))
		if(!I.damage || (I.status & (ORGAN_DEAD | ORGAN_CUT_AWAY)) || BP_IS_ROBOTIC(I))
			continue
		var/old_damage = I.damage
		I.heal_damage(min(internal_healing, old_damage))
		internal_healing -= old_damage - I.damage
		if(internal_healing <= 0)
			break

	updatehealth()

/mob/living/carbon/human/proc/heal_brood_limb(obj/item/organ/external/E, budget)
	var/before = E.brute_dam + E.burn_dam
	if(!before || budget <= 0)
		return budget
	var/brute = budget * E.brute_dam / before
	E.heal_damage(brute, budget - brute)
	budget = max(0, budget - (before - E.brute_dam - E.burn_dam))
	// A wound may refuse healing. Give the other type the remainder.
	if(budget > 0 && E.brute_dam && E.burn_dam)
		before = E.brute_dam + E.burn_dam
		E.heal_damage(budget, 0)
		if(before == E.brute_dam + E.burn_dam)
			E.heal_damage(0, budget)
		budget = max(0, budget - (before - E.brute_dam - E.burn_dam))
	return budget

/mob/living/carbon/human/genestealer
	var/first_brood_login = TRUE
	name = "Purestrain Genestealer"
	real_name = "Purestrain Genestealer"
	faction = "tyranids"

/mob/living/carbon/human/genestealer/Initialize(mapload)
	. = ..(mapload, SPECIES_PURESTRAIN)
	fully_replace_character_name("Purestrain Genestealer")

/mob/living/carbon/human/genestealer/mind_initialize()
	..()
	if(!mind || !GLOB.genestealers || !first_brood_login || !is_purestrain())
		return
	first_brood_login = FALSE
	mind.assigned_job = null
	mind.assigned_role = is_patriarch() ? SPECIES_PATRIARCH : SPECIES_PURESTRAIN
	mind.role_alt_title = null
	if(GLOB.genestealers.is_antagonist(mind))
		make_genestealer()
	else
		GLOB.genestealers.add_antagonist(mind, ignore_role = TRUE, do_not_equip = TRUE, do_not_announce = TRUE, preserve_appearance = TRUE)


// Map the red organ sprites to violet while retaining their shading.
#define PURESTRAIN_ORGAN_TINT list(0.65,0.18,0.88, 0.15,0.3,0.12, 0.12,0.08,0.1)

// Head durability also sets the limit for pain localised to the head.
/obj/item/organ/external/head/purestrain
	max_damage = 100

/obj/item/organ/external/head/purestrain/patriarch
	max_damage = 125

/obj/item/organ/internal/heart/purestrain
	name = "Purestrain heart"
	color = PURESTRAIN_ORGAN_TINT

/obj/item/organ/internal/stomach/purestrain
	name = "Purestrain digestive sac"
	color = PURESTRAIN_ORGAN_TINT

/obj/item/organ/internal/lungs/purestrain
	name = "Purestrain respiratory sacs"
	color = PURESTRAIN_ORGAN_TINT

/obj/item/organ/internal/liver/purestrain
	name = "Purestrain liver"
	blood_regeneration = 0.2
	color = PURESTRAIN_ORGAN_TINT

/obj/item/organ/internal/kidneys/purestrain
	name = "Purestrain filtration organs"
	color = PURESTRAIN_ORGAN_TINT

/obj/item/organ/internal/brain/purestrain
	name = "Purestrain brain"
	color = PURESTRAIN_ORGAN_TINT

/obj/item/organ/internal/appendix/purestrain
	name = "Purestrain caecum"
	color = PURESTRAIN_ORGAN_TINT

/obj/item/organ/internal/eyes/purestrain
	name = "Purestrain eyes"
	color = PURESTRAIN_ORGAN_TINT

/obj/item/organ/internal/genestealer_gland
	name = "Genestealer gland"
	desc = "A lobed violet gland threaded with fine, pale fibres."
	organ_tag = BP_GENESTEALER_GLAND
	parent_organ = BP_GROIN
	icon_state = "liver"
	color = PURESTRAIN_ORGAN_TINT
	w_class = ITEM_SIZE_SMALL
	max_damage = 70

#undef PURESTRAIN_ORGAN_TINT

/obj/item/organ/internal/genestealer_gland/set_dna(datum/dna/new_dna)
	..()
	icon = initial(icon)

/obj/item/organ/internal/genestealer_gland/removed(mob/living/user, drop_organ = 1, detach = 1)
	var/mob/living/carbon/human/H = owner
	. = ..()
	if(!H?.mind?.genestealer || H.is_purestrain())
		return
	H.remove_genestealer_powers()
	var/obj/item/organ/external/site = H.get_organ(parent_organ)
	H.custom_pain("A searing pain tears through your abdomen!", 150, affecting = site)

/obj/item/organ/internal/genestealer_gland/replaced(mob/living/carbon/human/target, obj/item/organ/external/affected)
	. = ..()
	if(. && target.mind?.genestealer && !target.is_purestrain())
		target.make_genestealer()

/mob/living/carbon/human
	// Null until the body becomes a Hybrid. Rebuilding verbs must not regrow an excised gland.
	var/hybrid_scan_positive

/mob/living/carbon/human/proc/initialize_hybrid()
	if(!isnull(hybrid_scan_positive))
		return
	hybrid_scan_positive = mind.genestealer.scan_positive
	if(!internal_organs_by_name[BP_GENESTEALER_GLAND] && get_organ(BP_GROIN))
		internal_organs_by_name[BP_GENESTEALER_GLAND] = new /obj/item/organ/internal/genestealer_gland(src)
	refresh_hybrid_blood()

/mob/living/carbon/human/proc/refresh_hybrid_blood()
	if(!vessel)
		return
	for(var/datum/reagent/blood/B in vessel.reagent_list)
		if(B.data["donor"] == weakref(src))
			B.color = species.get_blood_colour(src)
			B.data["blood_colour"] = B.color

/mob/living/carbon/human/proc/working_brood_gland()
	var/obj/item/organ/internal/genestealer_gland/gland = internal_organs_by_name[BP_GENESTEALER_GLAND]
	return istype(gland) && gland.owner == src && gland.is_usable()

/mob/proc/has_genestealer_powers()
	var/mob/living/carbon/human/H = src
	return istype(H) && mind?.genestealer && mind.current == src && (is_purestrain() || H.working_brood_gland())

/mob/living/carbon/human/proc/genestealer_scan_result(full_scan = FALSE)
	if(is_purestrain())
		return is_patriarch() ? "Genestealer Patriarch" : "Genestealer Purestrain"
	if(!isnull(hybrid_scan_positive) && (full_scan || hybrid_scan_positive))
		return "Genestealer Hybrid"
