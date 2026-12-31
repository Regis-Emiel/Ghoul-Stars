/datum/skillset/combat_animal
	skills_transferable = FALSE

/datum/skillset/combat_animal/fighter
	fixed_scores = list(SKILL_STRENGTH = 14, SKILL_COMBAT = 14, SKILL_DEXTERITY = 14)

/datum/skillset/combat_animal/veteran
	fixed_scores = list(SKILL_STRENGTH = 16, SKILL_COMBAT = 18, SKILL_DEXTERITY = 16)

/datum/skillset/combat_animal/berserker
	fixed_scores = list(SKILL_STRENGTH = 22, SKILL_COMBAT = 18, SKILL_DEXTERITY = 12)

/datum/skillset/combat_animal/stalker
	fixed_scores = list(SKILL_STRENGTH = 16, SKILL_COMBAT = 14, SKILL_DEXTERITY = 18)

/datum/skillset/combat_animal/predator
	fixed_scores = list(SKILL_STRENGTH = 20, SKILL_COMBAT = 16, SKILL_DEXTERITY = 14)

/datum/skillset/combat_animal/brute
	fixed_scores = list(SKILL_STRENGTH = 24, SKILL_COMBAT = 14, SKILL_DEXTERITY = 10)

/datum/skillset/combat_animal/massive
	fixed_scores = list(SKILL_STRENGTH = 28, SKILL_COMBAT = 16, SKILL_DEXTERITY = 10)

/datum/skillset/combat_animal/crawler
	fixed_scores = list(SKILL_STRENGTH = 12, SKILL_COMBAT = 12, SKILL_DEXTERITY = 16)

/datum/skillset/combat_animal/brood
	fixed_scores = list(SKILL_STRENGTH = 18, SKILL_COMBAT = 12, SKILL_DEXTERITY = 10)

/datum/skillset/combat_animal/skirmisher
	fixed_scores = list(SKILL_STRENGTH = 10, SKILL_COMBAT = 12, SKILL_DEXTERITY = 20)

/datum/skillset/combat_animal/undead
	fixed_scores = list(SKILL_STRENGTH = 16, SKILL_COMBAT = 12, SKILL_DEXTERITY = 8)

/datum/skillset/combat_animal/shambler
	fixed_scores = list(SKILL_STRENGTH = 12, SKILL_COMBAT = 10, SKILL_DEXTERITY = 8)

/datum/skillset/combat_animal/automaton
	fixed_scores = list(SKILL_STRENGTH = 16, SKILL_COMBAT = 14, SKILL_DEXTERITY = 12)

/datum/skillset/combat_animal/slicer
	fixed_scores = list(SKILL_STRENGTH = 12, SKILL_COMBAT = 16, SKILL_DEXTERITY = 20)

/datum/skillset/combat_animal/heavy_machine
	fixed_scores = list(SKILL_STRENGTH = 22, SKILL_COMBAT = 14, SKILL_DEXTERITY = 8)

/datum/skillset/combat_animal/horned
	fixed_scores = list(SKILL_STRENGTH = 24, SKILL_COMBAT = 16, SKILL_DEXTERITY = 12)

/mob/living/simple_animal/hostile/aquatic/shark
	skillset = /datum/skillset/combat_animal/predator

/mob/living/simple_animal/hostile/aquatic/shark/huge
	skillset = /datum/skillset/combat_animal/massive

/mob/living/simple_animal/hostile/bear
	skillset = /datum/skillset/combat_animal/brute

/mob/living/simple_animal/hostile/bluespace
	skillset = /datum/skillset/combat_animal/fighter

/mob/living/simple_animal/hostile/drake
	skillset = /datum/skillset/combat_animal/massive

/mob/living/simple_animal/hostile/giant_spider
	skillset = /datum/skillset/combat_animal/crawler

/mob/living/simple_animal/hostile/giant_spider/carrier
	skillset = /datum/skillset/combat_animal/brood

/mob/living/simple_animal/hostile/giant_spider/guard
	skillset = /datum/skillset/combat_animal/predator

/mob/living/simple_animal/hostile/giant_spider/hunter
	skillset = /datum/skillset/combat_animal/stalker

/mob/living/simple_animal/hostile/giant_spider/lurker
	skillset = /datum/skillset/combat_animal/stalker

/mob/living/simple_animal/hostile/giant_spider/nurse
	skillset = /datum/skillset/combat_animal/brood

/mob/living/simple_animal/hostile/giant_spider/phorogenic
	skillset = /datum/skillset/combat_animal/brute

/mob/living/simple_animal/hostile/giant_spider/spitter
	skillset = /datum/skillset/combat_animal/skirmisher

/mob/living/simple_animal/hostile/giant_spider/webslinger
	skillset = /datum/skillset/combat_animal/skirmisher

/mob/living/simple_animal/hostile/hivebot
	skillset = /datum/skillset/combat_animal/automaton

/mob/living/simple_animal/hostile/hivebot/strong
	skillset = /datum/skillset/combat_animal/heavy_machine

/mob/living/simple_animal/hostile/hivebot/tank
	skillset = /datum/skillset/combat_animal/heavy_machine

/mob/living/simple_animal/hostile/human
	skillset = /datum/skillset/combat_animal/fighter

/mob/living/simple_animal/hostile/human/heretic/berserker
	skillset = /datum/skillset/combat_animal/berserker

/mob/living/simple_animal/hostile/human/heretic/bloodpact
	skillset = /datum/skillset/combat_animal/veteran

/mob/living/simple_animal/hostile/human/pirate
	skillset = /datum/skillset/combat_animal/veteran

/mob/living/simple_animal/hostile/kamerr
	skillset = /datum/skillset/combat_animal/stalker

/mob/living/simple_animal/hostile/leech
	skillset = /datum/skillset/combat_animal/skirmisher

/mob/living/simple_animal/hostile/meat
	skillset = /datum/skillset/combat_animal/undead

/mob/living/simple_animal/hostile/meat/abomination
	skillset = /datum/skillset/combat_animal/brute

/mob/living/simple_animal/hostile/meat/horrorsmall
	skillset = /datum/skillset/combat_animal/shambler

/mob/living/simple_animal/hostile/meat/strippedhuman
	skillset = /datum/skillset/combat_animal/shambler

/mob/living/simple_animal/hostile/mimic
	skillset = /datum/skillset/combat_animal/stalker

/mob/living/simple_animal/hostile/retaliate/beast/antlion
	skillset = /datum/skillset/combat_animal/predator

/mob/living/simple_animal/hostile/retaliate/beast/antlion/mega
	skillset = /datum/skillset/combat_animal/massive

/mob/living/simple_animal/hostile/retaliate/beast/charbaby
	skillset = /datum/skillset/combat_animal/skirmisher

/mob/living/simple_animal/hostile/retaliate/beast/diyaab
	skillset = /datum/skillset/combat_animal/stalker

/mob/living/simple_animal/hostile/retaliate/beast/samak
	skillset = /datum/skillset/combat_animal/brute

/mob/living/simple_animal/hostile/retaliate/beast/shantak
	skillset = /datum/skillset/combat_animal/predator

/mob/living/simple_animal/hostile/retaliate/giant_crab
	skillset = /datum/skillset/combat_animal/brute

/mob/living/simple_animal/hostile/retaliate/clown
	skillset = /datum/skillset/combat_animal/fighter

/mob/living/simple_animal/hostile/retaliate/goat/guard
	skillset = /datum/skillset/combat_animal/predator

/mob/living/simple_animal/hostile/retaliate/goat/king
	skillset = /datum/skillset/combat_animal/horned

/mob/living/simple_animal/hostile/retaliate/jelly
	skillset = /datum/skillset/combat_animal/crawler

/mob/living/simple_animal/hostile/retaliate/jelly/mega
	skillset = /datum/skillset/combat_animal/brood

/mob/living/simple_animal/hostile/retaliate/jelly/mega/eighth
	skillset = /datum/skillset/combat_animal/shambler

/mob/living/simple_animal/hostile/retaliate/parrot/space
	skillset = /datum/skillset/combat_animal/predator

/mob/living/simple_animal/hostile/retaliate/royalcrab
	skillset = /datum/skillset/combat_animal/brute

/mob/living/simple_animal/hostile/retaliate/space_whale
	skillset = /datum/skillset/combat_animal/massive

/mob/living/simple_animal/hostile/rogue_drone
	skillset = /datum/skillset/combat_animal/automaton

/mob/living/simple_animal/hostile/rogue_drone/big
	skillset = /datum/skillset/combat_animal/automaton

/mob/living/simple_animal/hostile/russian
	skillset = /datum/skillset/combat_animal/fighter

/mob/living/simple_animal/hostile/skeleton
	skillset = /datum/skillset/combat_animal/undead

/mob/living/simple_animal/hostile/tree
	skillset = /datum/skillset/combat_animal/undead

/mob/living/simple_animal/hostile/tree/rime
	skillset = /datum/skillset/combat_animal/brute

/mob/living/simple_animal/hostile/vagrant
	skillset = /datum/skillset/combat_animal/skirmisher

/mob/living/simple_animal/hostile/viscerator
	skillset = /datum/skillset/combat_animal/slicer

/mob/living/simple_animal/hostile/voxslug
	skillset = /datum/skillset/combat_animal/skirmisher

/mob/living/simple_animal/hostile/creature
	skillset = /datum/skillset/combat_animal/predator

/mob/living/simple_animal/hostile/faithless
	skillset = /datum/skillset/combat_animal/stalker

/mob/living/simple_animal/hostile/faithless/strong
	skillset = /datum/skillset/combat_animal/predator

/mob/living/simple_animal/hostile/scarybat
	skillset = /datum/skillset/combat_animal/skirmisher

/mob/living/simple_animal/hostile/creature/cult
	skillset = /datum/skillset

/mob/living/simple_animal/hostile/creature/summoned
	skillset = /datum/skillset

/mob/living/simple_animal/hostile/faithless/cult
	skillset = /datum/skillset

/mob/living/simple_animal/hostile/faithless/shifted
	skillset = /datum/skillset

/mob/living/simple_animal/hostile/scarybat/cult
	skillset = /datum/skillset

/mob/living/simple_animal/hostile/scarybat/summoned
	skillset = /datum/skillset

/mob/living/simple_animal/hostile/bear/familiar
	skillset = /datum/skillset

/mob/living/simple_animal/hostile/retaliate/parrot/space/lesser
	skillset = /datum/skillset
