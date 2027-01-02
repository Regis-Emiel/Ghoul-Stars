// These multiply the struck organ's own species modifier.
/singleton/trait/general/toughness
	name = "Toughness"
	description = "You take less brute damage."
	levels = list(TRAIT_LEVEL_MINOR, TRAIT_LEVEL_MODERATE, TRAIT_LEVEL_MAJOR)

/singleton/trait/general/toughness/New()
	..()
	modifiers_by_level = list(
		"[TRAIT_LEVEL_MINOR]" = list("brute" = 0.95),
		"[TRAIT_LEVEL_MODERATE]" = list("brute" = 0.88),
		"[TRAIT_LEVEL_MAJOR]" = list("brute" = 0.80)
	)

/singleton/trait/general/weak
	name = "Weak"
	description = "You lose 2 Strength and take more brute damage."

/singleton/trait/general/weak/New()
	..()
	modifiers_by_level = list("[TRAIT_LEVEL_EXISTS]" = list("attributes" = list(SKILL_STRENGTH = -2), "brute" = 0.80 / 0.75))

/singleton/trait/general/burn_resistance
	name = "Burn Resistance"
	description = "You take less burn damage."
	levels = list(TRAIT_LEVEL_MINOR, TRAIT_LEVEL_MODERATE, TRAIT_LEVEL_MAJOR)

/singleton/trait/general/burn_resistance/New()
	..()
	modifiers_by_level = list(
		"[TRAIT_LEVEL_MINOR]" = list("burn" = 0.70 / 0.75),
		"[TRAIT_LEVEL_MODERATE]" = list("burn" = 0.65 / 0.75),
		"[TRAIT_LEVEL_MAJOR]" = list("burn" = 0.60 / 0.75)
	)

/singleton/trait/general/fast
	name = "Fast"
	description = "You move more quickly."
	levels = list(TRAIT_LEVEL_MINOR, TRAIT_LEVEL_MODERATE, TRAIT_LEVEL_MAJOR)

/singleton/trait/general/fast/New()
	..()
	modifiers_by_level = list(
		"[TRAIT_LEVEL_MINOR]" = list("movement" = 0.96),
		"[TRAIT_LEVEL_MODERATE]" = list("movement" = 0.94),
		"[TRAIT_LEVEL_MAJOR]" = list("movement" = 0.92)
	)

/singleton/trait/general/pain_tolerance
	name = "Pain Tolerance"
	description = "You feel less pain from injuries."
	levels = list(TRAIT_LEVEL_MINOR, TRAIT_LEVEL_MODERATE, TRAIT_LEVEL_MAJOR)

/singleton/trait/general/pain_tolerance/New()
	..()
	modifiers_by_level = list(
		"[TRAIT_LEVEL_MINOR]" = list("pain" = 0.90),
		"[TRAIT_LEVEL_MODERATE]" = list("pain" = 0.80),
		"[TRAIT_LEVEL_MAJOR]" = list("pain" = 0.60)
	)

/singleton/trait/general/shock_trooper
	name = "Shock Trooper"
	description = "You move more easily under load and are harder to hold."

/singleton/trait/general/shock_trooper/New()
	..()
	modifiers_by_level = list("[TRAIT_LEVEL_EXISTS]" = list("load" = 0.80, "resistance" = 1.10))

/singleton/trait/general/assault_trooper
	name = "Assault Trooper"
	description = "You take 5% less brute and burn damage."

/singleton/trait/general/assault_trooper/New()
	..()
	modifiers_by_level = list("[TRAIT_LEVEL_EXISTS]" = list("brute" = 0.95, "burn" = 0.95))

/singleton/trait/general/jungle_fighter
	name = "Jungle Fighter"
	description = "You gain 4 Strength and 4 Dexterity. You slip past grasping vines, hit harder and have a stronger grip. You tolerate toxins and extreme temperatures better, but need more food."

/singleton/trait/general/jungle_fighter/New()
	..()
	modifiers_by_level = list("[TRAIT_LEVEL_EXISTS]" = list(
		"attributes" = list(SKILL_STRENGTH = 4, SKILL_DEXTERITY = 4),
		"melee_damage" = 1.10, "strength" = 1.15, "toxins" = 0.80, "hunger" = 1.15,
		"cold_exposure" = 0.85, "heat_exposure" = 0.75
	))

/singleton/trait/general/jungle_veteran
	name = "Jungle Veteran"
	description = "You gain 2 Willpower and are harder to shake."

/singleton/trait/general/jungle_veteran/New()
	..()
	modifiers_by_level = list("[TRAIT_LEVEL_EXISTS]" = list("attributes" = list(SKILL_WILLPOWER = 2), "disturbance" = 0.85))

/singleton/trait/general/bush_fighting
	name = "Bush Fighting"
	description = "You gain 2 Blade Lore and a stronger grip."

/singleton/trait/general/bush_fighting/New()
	..()
	modifiers_by_level = list("[TRAIT_LEVEL_EXISTS]" = list("attributes" = list(SKILL_COMBAT = 2), "strength" = 1.10))

/singleton/trait/general/devil
	name = "Devil"
	description = "You can take 12% more brute and burn damage before suffering the same injuries."

/singleton/trait/general/devil/New()
	..()
	modifiers_by_level = list("[TRAIT_LEVEL_EXISTS]" = list("brute" = 1 / 1.12, "burn" = 1 / 1.12))

/singleton/trait/general/siege_veteran
	name = "Siege Veteran"
	description = "You recover quickly from stuns and knockdowns, tolerate toxins and radiation better, and need less food."

/singleton/trait/general/siege_veteran/New()
	..()
	modifiers_by_level = list("[TRAIT_LEVEL_EXISTS]" = list("stun" = 0.80, "weaken" = 0.80, "toxins" = 0.85, "radiation" = 0.80, "hunger" = 0.85))

/singleton/trait/general/flame_veteran
	name = "Flame Veteran"
	description = "You take 5% less damage from las strikes and burning."

/singleton/trait/general/flame_veteran/New()
	..()
	modifiers_by_level = list("[TRAIT_LEVEL_EXISTS]" = list("las_fire" = 0.95))

/singleton/trait/general/krieg_grenadier
	name = "Grenadier's Scars"
	description = "Old wounds have cost you a finger. You lose 3 points of shooting accuracy and take 4% longer to move."

/singleton/trait/general/krieg_grenadier/New()
	..()
	modifiers_by_level = list("[TRAIT_LEVEL_EXISTS]" = list("ranged_accuracy_points" = -3, "movement" = 1.04))

/singleton/trait/general/winter_campaigner
	name = "Winter Campaigner"
	description = "You carry loads more easily, sprint further and need less food. You lose heat more slowly in the cold but overheat faster in hot air."

/singleton/trait/general/winter_campaigner/New()
	..()
	modifiers_by_level = list("[TRAIT_LEVEL_EXISTS]" = list("hunger" = 0.75, "load" = 0.75, "sprint_cost" = 0.90, "cold_exposure" = 0.70, "heat_exposure" = 1.10))

/singleton/trait/general/heavy_build
	name = "Heavy Build"
	description = "You hit harder in melee and take less projectile damage to your torso. Your shots spread further and you struggle to place them precisely."
	levels = list(TRAIT_LEVEL_MODERATE, TRAIT_LEVEL_MAJOR)

/singleton/trait/general/heavy_build/New()
	..()
	modifiers_by_level = list(
		"[TRAIT_LEVEL_MODERATE]" = list("attributes" = list(SKILL_STRENGTH = 1), "melee_damage" = 1.06, "gun_scatter" = 1.4, "torso_projectile" = 0.8),
		"[TRAIT_LEVEL_MAJOR]" = list("attributes" = list(SKILL_STRENGTH = 3), "melee_damage" = 1.12, "gun_scatter" = 1.6, "torso_projectile" = 0.75)
	)

/singleton/trait/general/fast_healing
	name = "Fast Healing"
	description = "Wounds and minor organ injuries that can heal naturally recover faster."

/singleton/trait/general/fast_healing/New()
	..()
	modifiers_by_level = list("[TRAIT_LEVEL_EXISTS]" = list("natural_healing" = 2.5))

/singleton/trait/general/hard_labour
	name = "Hard Labour"
	description = "Years of hauling heavy loads have strengthened your grip and steadied your pace."

/singleton/trait/general/hard_labour/New()
	..()
	modifiers_by_level = list("[TRAIT_LEVEL_EXISTS]" = list("attributes" = list(SKILL_STRENGTH = 1), "load" = 0.85, "strength" = 1.08))

/singleton/trait/general/steady
	name = "Steady"
	description = "You recover more quickly from stuns and knockdowns."
	levels = list(TRAIT_LEVEL_MINOR, TRAIT_LEVEL_MODERATE, TRAIT_LEVEL_MAJOR)

/singleton/trait/general/steady/New()
	..()
	modifiers_by_level = list(
		"[TRAIT_LEVEL_MINOR]" = list("stun" = 0.90, "weaken" = 0.90),
		"[TRAIT_LEVEL_MODERATE]" = list("stun" = 0.85, "weaken" = 0.85),
		"[TRAIT_LEVEL_MAJOR]" = list("stun" = 0.75, "weaken" = 0.75)
	)

/singleton/trait/general/restraint_training
	name = "Restraint Training"
	description = "You can secure a hold more quickly and keep a struggling prisoner in your grip."
	grapple_modifiers = list("duration" = 0.90, "strength" = 1.10)

/singleton/trait/general/arbites_suppression
	name = "Arbites Suppression"
	description = "You can tighten a hold quickly. Prisoners have a harder time breaking your grip."
	grapple_modifiers = list("duration" = 0.85, "strength" = 1.15, "resistance" = 1.10)

/singleton/trait/general/ordo_training
	name = "Inquisitorial Conditioning"
	description = "You resist mental intrusion and are less likely to suffer disturbances."

/singleton/trait/general/ordo_training/New()
	..()
	modifiers_by_level = list("[TRAIT_LEVEL_EXISTS]" = list("mental_resistance" = 5, "disturbance" = 0.85))

/singleton/trait/general/commissariat_drill
	name = "Commissariat Discipline"
	description = "You are less likely to suffer disturbances."

/singleton/trait/general/commissariat_drill/New()
	..()
	modifiers_by_level = list("[TRAIT_LEVEL_EXISTS]" = list("disturbance" = 0.80))

/singleton/trait/general/mordian_drill
	name = "Mordian Volley Drill"
	description = "You shoot more accurately."

/singleton/trait/general/mordian_drill/New()
	..()
	modifiers_by_level = list("[TRAIT_LEVEL_EXISTS]" = list("ranged_accuracy_points" = 2))

/singleton/trait/general/kasrkin_endurance
	name = "Kasrkin Endurance"
	description = "You spend less stamina sprinting."

/singleton/trait/general/kasrkin_endurance/New()
	..()
	modifiers_by_level = list("[TRAIT_LEVEL_EXISTS]" = list("sprint_cost" = 0.85))

/singleton/trait/general/penitent_fury
	name = "Penitent Fury"
	description = "You gain 2 Blade Lore and spend less stamina sprinting."

/singleton/trait/general/penitent_fury/New()
	..()
	modifiers_by_level = list("[TRAIT_LEVEL_EXISTS]" = list("attributes" = list(SKILL_COMBAT = 2), "sprint_cost" = 0.90))

/singleton/trait/general/sacred_rose_drill
	name = "Sacred Rose Composure"
	description = "You resist mental intrusion and shoot more accurately."

/singleton/trait/general/sacred_rose_drill/New()
	..()
	modifiers_by_level = list("[TRAIT_LEVEL_EXISTS]" = list("mental_resistance" = 5, "ranged_accuracy_points" = 1))

/singleton/trait/general/tempestus_drill
	name = "Tempestus Weapons Drill"
	description = "You steady a newly drawn gun more quickly."

/singleton/trait/general/tempestus_drill/New()
	..()
	modifiers_by_level = list("[TRAIT_LEVEL_EXISTS]" = list("wield_delay" = 0.80))

/singleton/trait/general/rationing
	name = "Rationing"
	description = "You can go longer between meals."

/singleton/trait/general/rationing/New()
	..()
	modifiers_by_level = list("[TRAIT_LEVEL_EXISTS]" = list("hunger" = 0.85))

/singleton/trait/general/void_hardened
	name = "Void Hardened"
	description = "Years aboard poorly shielded ships have left you more tolerant of radiation and toxins."

/singleton/trait/general/void_hardened/New()
	..()
	modifiers_by_level = list("[TRAIT_LEVEL_EXISTS]" = list("radiation" = 0.85, "toxins" = 0.90))

/singleton/trait/general/close_combat
	name = "Close Combat Training"
	description = "Your blows carry more force in close quarters."

/singleton/trait/general/close_combat/New()
	..()
	modifiers_by_level = list("[TRAIT_LEVEL_EXISTS]" = list("attributes" = list(SKILL_COMBAT = 2), "melee_damage" = 1.08))

/singleton/trait/general/legend
	name = "Legend"
	description = "You received 8 extra attribute points and 10 extra combat points when you joined."

/singleton/trait/general/fieldcraft
	name = "Fieldcraft"
	description = "Examine nearby tracks to judge their age and the direction of travel."

/singleton/trait/general/triage
	name = "Triage"
	description = "Examine exposed wounds at arm's length to spot bleeding and see where dressings or burn salve are needed."
