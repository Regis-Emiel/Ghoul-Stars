/mob/living/proc/HasTrait(trait_type)
	SHOULD_NOT_OVERRIDE(TRUE)
	SHOULD_NOT_SLEEP(TRUE)
	return (trait_type in GetBaseTraits()) || (trait_type in trait_sources)

/mob/living/proc/GetTraitLevel(trait_type)
	SHOULD_NOT_OVERRIDE(TRUE)
	SHOULD_NOT_SLEEP(TRUE)
	var/traits = GetTraits()
	if(!traits)
		return null
	return traits[trait_type]

/mob/living
	/// Trait type -> source -> level. Base and species traits are independent of these grants.
	var/list/trait_sources

/mob/living/proc/refresh_trait_effects(trait_type)
	if(trait_type == /singleton/trait/general/pentagrammatic_knowledge || trait_type == /singleton/trait/general/hexagrammatic_knowledge)
		update_rune_knowledge_verbs()

/mob/living/carbon/human
	var/list/physiology_modifiers
	var/physiology_health_bonus = 0

/mob/living/carbon/human/proc/refresh_species_conditioning(list/previous)
	set_attribute_modifier("species", species.attribute_modifiers)
	set_physiology_modifiers("species_resilience", species.injury_modifiers)
	if(!length(previous) && !length(species.traits))
		return
	var/list/affected = species.traits.Copy()
	if(length(previous))
		affected |= previous
	for(var/trait_type in affected)
		var/singleton/trait/trait = GET_SINGLETON(trait_type)
		if(!trait.modifiers_by_level)
			continue
		// SetTrait can leave a private copy of the old species defaults.
		if(traits)
			if((trait_type in previous) && traits[trait_type] == previous[trait_type])
				traits -= trait_type
			if((trait_type in species.traits) && !(trait_type in traits))
				traits[trait_type] = species.traits[trait_type]
		refresh_trait_effects(trait_type)

/mob/living/carbon/human/refresh_trait_effects(trait_type)
	..()
	if(trait_type == /singleton/trait/general/exorcist)
		update_exorcist_verbs()
	if(trait_type == /singleton/trait/general/consecration)
		update_bless_action()
	if(trait_type == /singleton/trait/general/blank)
		refresh_warp_interference()
		if(mind?.is_bloodpact())
			refresh_chaos_benefits()
	var/singleton/trait/trait = GET_SINGLETON(trait_type)
	if(trait?.modifiers_by_level)
		var/level = GetTraitLevel(trait_type)
		set_physiology_modifiers("[trait_type]", trait.modifiers_by_level["[level]"])

/mob/living/carbon/human/proc/set_physiology_modifiers(source, list/modifiers)
	if(!istext(source) || !length(source))
		return
	var/changes_health = modifiers?["max_health"] || physiology_modifiers?[source]?["max_health"]
	var/list/old_modifiers = physiology_modifiers?[source]
	if(length(modifiers))
		LAZYSET(physiology_modifiers, source, modifiers)
	else
		LAZYREMOVE(physiology_modifiers, source)
	if(modifiers?["attributes"] || old_modifiers?["attributes"])
		var/key = "physiology_[source]"
		if(modifiers?["attributes"] && modifiers["sprint_only"])
			LAZYDISTINCTADD(sprint_only_attributes, key)
		else
			LAZYREMOVE(sprint_only_attributes, key)
		if(old_modifiers?["attributes"] != modifiers?["attributes"])
			set_attribute_modifier(key, modifiers?["attributes"])
	if(modifiers?["load"] || old_modifiers?["load"])
		load_multiplier = physiology_multiplier("load")
		walk_load_multiplier = 1
		for(var/key in physiology_modifiers)
			var/list/effect = physiology_modifiers[key]
			if(!effect["sprint_only"])
				walk_load_multiplier *= effect["load"] || 1
	if(modifiers?["sprint_cost"] || old_modifiers?["sprint_cost"])
		sprint_cost_multiplier = physiology_multiplier("sprint_cost")
	if(changes_health)
		var/bonus = round(species.total_health * physiology_multiplier("max_health"), 1) - species.total_health
		maxhealth += bonus - physiology_health_bonus
		physiology_health_bonus = bonus
		var/obj/item/organ/internal/brain/brain = internal_organs_by_name[BP_BRAIN]
		brain?.set_body_health_bonus(bonus + daemon_health_bonus)
		updatehealth()
		SET_BIT(hud_updateflag, HEALTH_HUD)
	if(modifiers?["movement"])
		add_movement_modifier(source, modifiers["movement"])
	else
		remove_movement_modifier(source)
	if(modifiers?["strength"] || modifiers?["resistance"])
		add_grapple_modifier(source = source, strength = modifiers["strength"] || 1, resistance = modifiers["resistance"] || 1)
	else
		remove_grapple_modifier(source)

/mob/living/carbon/human/proc/physiology_bonus(stat_name)
	. = 0
	for(var/source in physiology_modifiers)
		. += physiology_modifiers[source][stat_name]

/mob/living/carbon/human/proc/physiology_multiplier(stat_name)
	. = 1
	var/bonus = 0
	for(var/source in physiology_modifiers)
		var/list/modifiers = physiology_modifiers[source]
		var/value = modifiers[stat_name] || 1
		if(stat_name == "melee_damage" && value > 1)
			bonus += value - 1
		else
			. *= value
	if(bonus)
		. *= 1 + bonus

/mob/living/proc/GetBaseTraits()
	return traits

/mob/living/carbon/human/GetBaseTraits()
	return traits || species?.traits

/mob/living/proc/GetTraits()
	SHOULD_NOT_SLEEP(TRUE)
	RETURN_TYPE(/list)
	var/list/base_traits = GetBaseTraits()
	if(!length(trait_sources))
		return base_traits

	. = base_traits ? base_traits.Copy() : list()
	for(var/trait_type in trait_sources)
		var/list/sources = trait_sources[trait_type]
		for(var/source in sources)
			var/level = sources[source]
			if(!(trait_type in .) || level > .[trait_type])
				.[trait_type] = level

/mob/living/proc/GrantTrait(trait_type, trait_level, source)
	if(!istext(source) && !ispath(source) && !istype(source, /datum))
		return FALSE
	var/singleton/trait/trait = GET_SINGLETON(trait_type)
	if(!trait.Validate(trait_level))
		return FALSE
	for(var/existing_type in GetTraits())
		var/singleton/trait/existing = GET_SINGLETON(existing_type)
		if(trait_type in existing.incompatible_traits)
			return FALSE

	var/list/sources = LAZYACCESS(trait_sources, trait_type)
	if(!sources)
		sources = list()
		LAZYSET(trait_sources, trait_type, sources)
	sources[source] = trait_level
	refresh_trait_effects(trait_type)
	return TRUE

/mob/living/proc/RevokeTrait(trait_type, source)
	var/list/sources = LAZYACCESS(trait_sources, trait_type)
	if(!sources)
		return
	sources -= source
	if(!length(sources))
		LAZYREMOVE(trait_sources, trait_type)
	refresh_trait_effects(trait_type)

/mob/living/proc/SetTrait(trait_type, trait_level)
	SHOULD_NOT_SLEEP(TRUE)
	var/singleton/trait/T = GET_SINGLETON(trait_type)
	if(!T.Validate(trait_level))
		return FALSE

	if (!LAZYISIN(traits, trait_type))
		for (var/existing_trait_types in GetTraits())
			var/singleton/trait/ET = GET_SINGLETON(existing_trait_types)
			if (trait_type in ET.incompatible_traits)
				return FALSE

	LAZYSET(traits, trait_type, trait_level)
	refresh_trait_effects(trait_type)
	return TRUE

/mob/living/carbon/human/SetTrait(trait_type, trait_level)
	var/singleton/trait/T = GET_SINGLETON(trait_type)
	if(!T.Validate(trait_level))
		return FALSE

	if(!traits) // If traits haven't been setup before, check if we need to do so now
		var/species_level = species.traits[trait_type]
		if(species_level == trait_level) // Matched the default species trait level, ignore
			return TRUE
		traits = species.traits.Copy() // The setup is to simply copy the species list of traits

	return ..(trait_type, trait_level)

/mob/living/proc/RemoveTrait(trait_type)
	LAZYREMOVE(traits, trait_type)
	refresh_trait_effects(trait_type)

/mob/living/carbon/human/RemoveTrait(trait_type)
	// If traits haven't been setup, but we're trying to remove a trait that exists on the species then setup traits
	if(!traits && (trait_type in species.traits))
		traits = species.traits.Copy()

	..(trait_type) // Could go through the trouble of nulling the traits list if it's again equal to the species list but eh
	traits = traits || list() // But we do ensure that humans don't null their traits list, to avoid copying from species again

/singleton/trait
	var/name
	var/description
	/// Should either only contain TRAIT_LEVEL_EXISTS or a set of the other TRAIT_LEVEL_* levels
	var/list/levels = list(TRAIT_LEVEL_EXISTS)
	/// These trait types may not co-exist on the same mob/species
	var/list/incompatible_traits
	var/list/grapple_modifiers
	var/list/modifiers_by_level
	abstract_type = /singleton/trait

/singleton/trait/New()
	if(type == abstract_type)
		CRASH("Invalid initialization")

/singleton/trait/proc/Validate(level)
	SHOULD_NOT_OVERRIDE(TRUE)
	SHOULD_NOT_SLEEP(TRUE)
	SHOULD_BE_PURE(TRUE)

	return (level in levels)
