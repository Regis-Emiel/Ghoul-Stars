/mob/living/simple_animal/planetary
	icon = 'icons/map_project/port/planet_wildlife.dmi'
	icon_state = "mite"
	icon_dead = "mite_dead"
	ai_holder = /datum/ai_holder/simple_animal/passive
	meat_type = /obj/item/reagent_containers/food/snacks/xenomeat
	attack_sound = 'sound/voice/creatures/bogbug.ogg'
	a_intent = I_HURT

/mob/living/simple_animal/planetary/Initialize()
	. = ..()
	ai_holder.planet_wildlife = TRUE

/datum/ai_holder/simple_animal/retaliate/wild
	cooperative = FALSE
	threaten_delay = 2 SECONDS

/datum/ai_holder/simple_animal/retaliate/cooperative/herd
	assist_adjacent = TRUE
	threaten_delay = 2 SECONDS
	call_distance = 5

/datum/ai_holder/simple_animal/territorial/wild
	aggression_range = 3
	patrol_radius = 3
	threaten_delay = 3 SECONDS

/datum/ai_holder/simple_animal/melee/hunter
	cooperative = FALSE
	aggression_range = 4

/datum/ai_holder/simple_animal/melee/hunter/pack
	assist_adjacent = TRUE
	cooperative = TRUE
	call_distance = 6

/datum/ai_holder/simple_animal/melee/hunter/ambush
	threaten_delay = 2 SECONDS

/datum/ai_holder/simple_animal/melee/hunter/ambush/can_pursue(atom/movable/candidate)
	if(!..())
		return FALSE
	var/turf/T = get_turf(candidate)
	return check_attacker(candidate) || (T && T.get_lumcount() <= 0.1)

/datum/ai_holder/simple_animal/territorial/wild/wyrm
	aggression_range = 2
	patrol_radius = 1
	run_hearing = 0
	shot_hearing = 0

/datum/ai_holder/simple_animal/territorial/wild/behemoth
	aggression_range = 2
	patrol_radius = 3

/datum/ai_holder/simple_animal/territorial/wild/colossus
	aggression_range = 5
	patrol_radius = 5

/datum/ai_holder/simple_animal/melee/hunter/leviathan
	threaten_delay = 3 SECONDS
	aggression_range = 3

/datum/ai_holder/simple_animal/retaliate/wild/gastropod
	threaten_delay = 3 SECONDS

/datum/ai_holder/simple_animal/melee/hunter/pit_mauler
	threaten_delay = 3 SECONDS
	aggression_range = 6
	pursue_warning = TRUE

/mob/living/simple_animal/planetary/mite
	name = "sand mite"
	desc = "A flat, six-legged mite with a pair of black jaws."
	icon_state = "mite"
	icon_dead = "mite_dead"
	faction = "wild_mite"
	mob_size = MOB_TINY
	density = FALSE
	health = 12
	maxhealth = 12
	movement_cooldown = 3
	meat_amount = 1
	skin_amount = 0
	bone_amount = 0
	skin_material = MATERIAL_SKIN_CHITIN

/mob/living/simple_animal/planetary/shellback
	name = "shellback"
	desc = "Overlapping plates cover its back and the sides of its head."
	icon_state = "shellback"
	icon_dead = "shellback_dead"
	faction = "wild_shellback"
	mob_size = MOB_MEDIUM
	health = 85
	maxhealth = 85
	movement_cooldown = 5
	meat_amount = 2
	skin_amount = 4
	bone_amount = 3
	skin_material = MATERIAL_SKIN_CHITIN
	ai_holder = /datum/ai_holder/simple_animal/retaliate/wild
	skillset = /datum/skillset/combat_animal/crawler
	natural_weapon = /obj/item/natural_weapon/bite
	attack_sound = 'sound/voice/creatures/gator.ogg'

/mob/living/simple_animal/planetary/dunegrazer
	name = "dune grazer"
	desc = "A narrow muzzle hangs between two long, swept horns."
	icon_state = "dunegrazer"
	icon_dead = "dunegrazer_dead"
	faction = "wild_dunegrazer"
	mob_size = MOB_LARGE
	health = 90
	maxhealth = 90
	movement_cooldown = 3
	meat_amount = 4
	skin_amount = 6
	bone_amount = 5
	spawn_in_pairs = TRUE
	ai_holder = /datum/ai_holder/simple_animal/retaliate/cooperative/herd
	skillset = /datum/skillset/combat_animal/horned
	natural_weapon = /obj/item/natural_weapon/hooves
	attack_sound = 'sound/voice/creatures/goat.ogg'

/mob/living/simple_animal/planetary/scorpion
	name = "glass scorpion"
	desc = "Light passes through the pale joints of its claws."
	icon_state = "scorpion"
	icon_dead = "scorpion_dead"
	faction = "wild_scorpion"
	mob_size = MOB_MEDIUM
	health = 70
	maxhealth = 70
	movement_cooldown = 3
	meat_amount = 2
	skin_amount = 4
	bone_amount = 3
	skin_material = MATERIAL_SKIN_CHITIN
	ai_holder = /datum/ai_holder/simple_animal/territorial/wild
	skillset = /datum/skillset/combat_animal/brute
	natural_weapon = /obj/item/natural_weapon/pincers
	attack_sound = 'sound/voice/creatures/spider.ogg'

/mob/living/simple_animal/planetary/stalker
	name = "dune stalker"
	desc = "A lean animal with a low head and a dark stripe along its spine."
	icon_state = "stalker"
	icon_dead = "stalker_dead"
	faction = "wild_stalker"
	mob_size = MOB_MEDIUM
	health = 95
	maxhealth = 95
	movement_cooldown = 2
	meat_amount = 2
	skin_amount = 4
	bone_amount = 3
	ai_holder = /datum/ai_holder/simple_animal/melee/hunter
	skillset = /datum/skillset/combat_animal/predator
	natural_weapon = /obj/item/natural_weapon/claws
	attack_sound = 'sound/voice/creatures/vw.ogg'

/mob/living/simple_animal/planetary/wyrm
	icon = 'icons/map_project/port/planet_megafauna.dmi'
	icon_width = 48
	icon_height = 48
	default_pixel_x = -8
	pixel_x = -8
	name = "great sand wyrm"
	desc = "Rings of teeth line the mouth of this immense worm."
	icon_state = "wyrm"
	icon_dead = "wyrm_dead"
	faction = "wild_wyrm"
	mob_size = MOB_HUGE
	health = 285
	maxhealth = 285
	movement_cooldown = 4
	meat_amount = 7
	skin_amount = 10
	bone_amount = 8
	bone_material = MATERIAL_BONE_CARTILAGE
	ai_holder = /datum/ai_holder/simple_animal/territorial/wild/wyrm
	skillset = /datum/skillset/combat_animal/massive
	natural_weapon = /obj/item/natural_weapon/bite/strong
	attack_sound = 'sound/voice/hiss3.ogg'

/mob/living/simple_animal/planetary/canopy
	name = "canopy crawler"
	desc = "Its hooked feet and leaf-shaped shell are bright green."
	icon_state = "canopy"
	icon_dead = "canopy_dead"
	faction = "wild_canopy"
	mob_size = MOB_TINY
	density = FALSE
	health = 18
	maxhealth = 18
	movement_cooldown = 2
	meat_amount = 1
	skin_amount = 0
	bone_amount = 0
	skin_material = MATERIAL_SKIN_CHITIN

/mob/living/simple_animal/planetary/plumebeak
	name = "plumebeak"
	desc = "A fan of scarlet feathers rises above a heavy bill."
	icon_state = "plumebeak"
	icon_dead = "plumebeak_dead"
	faction = "wild_plumebeak"
	mob_size = MOB_SMALL
	health = 35
	maxhealth = 35
	movement_cooldown = 2
	meat_amount = 1
	skin_amount = 2
	bone_amount = 1
	ai_holder = /datum/ai_holder/simple_animal/retaliate/wild
	skillset = /datum/skillset/combat_animal/crawler
	natural_weapon = /obj/item/natural_weapon/bite/weak
	attack_sound = 'sound/misc/multichirp.ogg'

/mob/living/simple_animal/planetary/moss
	name = "moss ox"
	desc = "Thick mats of green hair hang from its shoulders."
	icon_state = "moss"
	icon_dead = "moss_dead"
	faction = "wild_moss"
	mob_size = MOB_LARGE
	health = 120
	maxhealth = 120
	movement_cooldown = 4
	meat_amount = 4
	skin_amount = 6
	bone_amount = 5
	spawn_in_pairs = TRUE
	ai_holder = /datum/ai_holder/simple_animal/retaliate/cooperative/herd
	skillset = /datum/skillset/combat_animal/horned
	natural_weapon = /obj/item/natural_weapon/hooves
	attack_sound = 'sound/voice/creatures/cow.ogg'

/mob/living/simple_animal/planetary/thorn
	name = "thornback"
	desc = "Long ivory spikes grow from the ridges of its back."
	icon_state = "thorn"
	icon_dead = "thorn_dead"
	faction = "wild_thorn"
	mob_size = MOB_MEDIUM
	health = 110
	maxhealth = 110
	movement_cooldown = 4
	meat_amount = 2
	skin_amount = 4
	bone_amount = 3
	ai_holder = /datum/ai_holder/simple_animal/territorial/wild
	skillset = /datum/skillset/combat_animal/brute
	natural_weapon = /obj/item/natural_weapon/bite
	attack_sound = 'sound/voice/creatures/gator.ogg'

/mob/living/simple_animal/planetary/hookfoot
	name = "hookfoot"
	desc = "A six-legged hunter with hooked forelimbs. It waits in the shade."
	icon_state = "hookfoot"
	icon_dead = "hookfoot_dead"
	faction = "wild_hookfoot"
	mob_size = MOB_MEDIUM
	health = 105
	maxhealth = 105
	movement_cooldown = 2
	meat_amount = 2
	skin_amount = 4
	bone_amount = 3
	skin_material = MATERIAL_SKIN_CHITIN
	see_in_dark = 6
	ai_holder = /datum/ai_holder/simple_animal/melee/hunter/ambush
	skillset = /datum/skillset/combat_animal/stalker
	natural_weapon = /obj/item/natural_weapon/claws
	attack_sound = 'sound/voice/creatures/spider.ogg'

/mob/living/simple_animal/planetary/behemoth
	icon = 'icons/map_project/port/planet_megafauna.dmi'
	icon_width = 48
	icon_height = 48
	default_pixel_x = -8
	pixel_x = -8
	name = "jungle behemoth"
	desc = "Two pairs of heavy tusks flank its broad snout."
	icon_state = "behemoth"
	icon_dead = "behemoth_dead"
	faction = "wild_behemoth"
	mob_size = MOB_HUGE
	health = 320
	maxhealth = 320
	movement_cooldown = 5
	meat_amount = 7
	skin_amount = 10
	bone_amount = 8
	ai_holder = /datum/ai_holder/simple_animal/territorial/wild/behemoth
	skillset = /datum/skillset/combat_animal/massive
	natural_weapon = /obj/item/natural_weapon/bite/strong
	attack_sound = 'sound/voice/LizardBellow.ogg'

/mob/living/simple_animal/planetary/frostmite
	name = "frost mite"
	desc = "A small blue mite with a coat of white bristles."
	icon_state = "frostmite"
	icon_dead = "frostmite_dead"
	faction = "wild_frostmite"
	mob_size = MOB_TINY
	density = FALSE
	health = 12
	maxhealth = 12
	movement_cooldown = 3
	meat_amount = 1
	skin_amount = 0
	bone_amount = 0
	skin_material = MATERIAL_SKIN_CHITIN

/mob/living/simple_animal/planetary/borer
	name = "ice borer"
	desc = "Its wedge-shaped jaws meet in a serrated edge."
	icon_state = "borer"
	icon_dead = "borer_dead"
	faction = "wild_borer"
	mob_size = MOB_SMALL
	health = 50
	maxhealth = 50
	movement_cooldown = 3
	meat_amount = 1
	skin_amount = 2
	bone_amount = 1
	skin_material = MATERIAL_SKIN_CHITIN
	ai_holder = /datum/ai_holder/simple_animal/retaliate/wild
	skillset = /datum/skillset/combat_animal/crawler
	natural_weapon = /obj/item/natural_weapon/bite
	attack_sound = 'sound/voice/hiss2.ogg'

/mob/living/simple_animal/planetary/shaggy
	name = "shaggy grazer"
	desc = "Long brown wool covers most of its face."
	icon_state = "shaggy"
	icon_dead = "shaggy_dead"
	faction = "wild_shaggy"
	mob_size = MOB_LARGE
	health = 105
	maxhealth = 105
	movement_cooldown = 4
	meat_amount = 4
	skin_amount = 6
	bone_amount = 5
	spawn_in_pairs = TRUE
	ai_holder = /datum/ai_holder/simple_animal/retaliate/cooperative/herd
	skillset = /datum/skillset/combat_animal/horned
	natural_weapon = /obj/item/natural_weapon/hooves
	attack_sound = 'sound/voice/creatures/goat.ogg'

/mob/living/simple_animal/planetary/tundra
	name = "plated tundra beast"
	desc = "A collar of thick grey plates protects its neck."
	icon_state = "tundra"
	icon_dead = "tundra_dead"
	faction = "wild_tundra"
	mob_size = MOB_LARGE
	health = 140
	maxhealth = 140
	movement_cooldown = 4
	meat_amount = 4
	skin_amount = 6
	bone_amount = 5
	ai_holder = /datum/ai_holder/simple_animal/territorial/wild
	skillset = /datum/skillset/combat_animal/brute
	natural_weapon = /obj/item/natural_weapon/claws
	attack_sound = 'sound/voice/creatures/direbear.ogg'

/mob/living/simple_animal/planetary/whitefang
	name = "white pack hunter"
	desc = "A white coat conceals its long limbs. Its muzzle is bare and black."
	icon_state = "whitefang"
	icon_dead = "whitefang_dead"
	faction = "wild_whitefang"
	mob_size = MOB_MEDIUM
	health = 70
	maxhealth = 70
	movement_cooldown = 2
	meat_amount = 2
	skin_amount = 4
	bone_amount = 3
	spawn_in_pairs = TRUE
	ai_holder = /datum/ai_holder/simple_animal/melee/hunter/pack
	skillset = /datum/skillset/combat_animal/skirmisher
	natural_weapon = /obj/item/natural_weapon/bite
	attack_sound = 'sound/voice/creatures/vw.ogg'

/mob/living/simple_animal/planetary/leviathan
	icon = 'icons/map_project/port/planet_megafauna.dmi'
	icon_width = 48
	icon_height = 48
	default_pixel_x = -8
	pixel_x = -8
	name = "glacial leviathan"
	desc = "A great pale beast with a double row of blue dorsal fins."
	icon_state = "leviathan"
	icon_dead = "leviathan_dead"
	faction = "wild_leviathan"
	mob_size = MOB_HUGE
	health = 310
	maxhealth = 310
	movement_cooldown = 5
	meat_amount = 7
	skin_amount = 10
	bone_amount = 8
	ai_holder = /datum/ai_holder/simple_animal/melee/hunter/leviathan
	skillset = /datum/skillset/combat_animal/massive
	natural_weapon = /obj/item/natural_weapon/bite/strong
	attack_sound = 'sound/voice/zygote/growl2.ogg'

/mob/living/simple_animal/planetary/bladder
	name = "gas bladder"
	desc = "A thin membrane encloses several yellow gas sacs."
	icon_state = "bladder"
	icon_dead = "bladder_dead"
	is_floating = TRUE
	faction = "wild_bladder"
	mob_size = MOB_TINY
	density = FALSE
	health = 15
	maxhealth = 15
	movement_cooldown = 4
	meat_amount = 1
	skin_amount = 0
	bone_amount = 0
	bone_material = MATERIAL_BONE_CARTILAGE
	attack_sound = 'sound/voice/creatures/bogbug.ogg'

/mob/living/simple_animal/planetary/filter
	name = "filter crawler"
	desc = "A pair of feathery fans grows on either side of its mouth."
	icon_state = "filter"
	icon_dead = "filter_dead"
	faction = "wild_filter"
	mob_size = MOB_SMALL
	health = 45
	maxhealth = 45
	movement_cooldown = 4
	meat_amount = 1
	skin_amount = 2
	bone_amount = 1
	bone_material = MATERIAL_BONE_CARTILAGE
	ai_holder = /datum/ai_holder/simple_animal/retaliate/wild
	skillset = /datum/skillset/combat_animal/crawler
	natural_weapon = /obj/item/natural_weapon/bite/weak
	attack_sound = 'sound/misc/nymphchirp.ogg'

/mob/living/simple_animal/planetary/sulphur
	name = "sulphur grazer"
	desc = "Yellow folds of skin hang below its long throat."
	icon_state = "sulphur"
	icon_dead = "sulphur_dead"
	faction = "wild_sulphur"
	mob_size = MOB_LARGE
	health = 80
	maxhealth = 80
	movement_cooldown = 3
	meat_amount = 4
	skin_amount = 6
	bone_amount = 5
	spawn_in_pairs = TRUE
	ai_holder = /datum/ai_holder/simple_animal/retaliate/cooperative/herd
	skillset = /datum/skillset/combat_animal/horned
	natural_weapon = /obj/item/natural_weapon/hooves
	attack_sound = 'sound/voice/creatures/goat.ogg'

/mob/living/simple_animal/planetary/caustic
	name = "caustic crab"
	desc = "Green fluid beads along the edges of its claws."
	icon_state = "caustic"
	icon_dead = "caustic_dead"
	faction = "wild_caustic"
	mob_size = MOB_MEDIUM
	health = 85
	maxhealth = 85
	movement_cooldown = 3
	meat_amount = 2
	skin_amount = 4
	bone_amount = 3
	skin_material = MATERIAL_SKIN_CHITIN
	ai_holder = /datum/ai_holder/simple_animal/territorial/wild
	skillset = /datum/skillset/combat_animal/brute
	natural_weapon = /obj/item/natural_weapon/pincers
	attack_sound = 'sound/voice/Bug.ogg'

/mob/living/simple_animal/planetary/veil
	name = "translucent hunter"
	desc = "Dark organs show through the clear skin of its abdomen."
	icon_state = "veil"
	icon_dead = "veil_dead"
	faction = "wild_veil"
	mob_size = MOB_MEDIUM
	health = 85
	maxhealth = 85
	movement_cooldown = 2
	meat_amount = 2
	skin_amount = 4
	bone_amount = 3
	ai_holder = /datum/ai_holder/simple_animal/melee/hunter
	skillset = /datum/skillset/combat_animal/predator
	natural_weapon = /obj/item/natural_weapon/claws
	attack_sound = 'sound/voice/creatures/spider.ogg'

/mob/living/simple_animal/planetary/gastropod
	icon = 'icons/map_project/port/planet_megafauna.dmi'
	icon_width = 48
	icon_height = 48
	default_pixel_x = -8
	pixel_x = -8
	name = "colossal gastropod"
	desc = "A massive coiled shell rests on a broad, muscular foot."
	icon_state = "gastropod"
	icon_dead = "gastropod_dead"
	faction = "wild_gastropod"
	mob_size = MOB_HUGE
	health = 270
	maxhealth = 270
	movement_cooldown = 6
	meat_amount = 7
	skin_amount = 10
	bone_amount = 8
	bone_material = MATERIAL_BONE_CARTILAGE
	ai_holder = /datum/ai_holder/simple_animal/retaliate/wild/gastropod
	skillset = /datum/skillset/combat_animal/massive
	natural_weapon = /obj/item/natural_weapon/bite/strong
	attack_sound = 'sound/voice/zygote/gurgle2.ogg'

/mob/living/simple_animal/planetary/cinder
	name = "cinder beetle"
	desc = "Orange flecks mark its black wing cases."
	icon_state = "cinder"
	icon_dead = "cinder_dead"
	faction = "wild_cinder"
	mob_size = MOB_TINY
	density = FALSE
	health = 20
	maxhealth = 20
	movement_cooldown = 3
	meat_amount = 1
	skin_amount = 0
	bone_amount = 0
	skin_material = MATERIAL_SKIN_CHITIN

/mob/living/simple_animal/planetary/basalt
	name = "basalt crawler"
	desc = "Its angular shell resembles a lump of basalt."
	icon_state = "basalt"
	icon_dead = "basalt_dead"
	faction = "wild_basalt"
	mob_size = MOB_MEDIUM
	health = 75
	maxhealth = 75
	movement_cooldown = 4
	meat_amount = 2
	skin_amount = 4
	bone_amount = 3
	skin_material = MATERIAL_SKIN_CHITIN
	ai_holder = /datum/ai_holder/simple_animal/retaliate/wild
	skillset = /datum/skillset/combat_animal/crawler
	natural_weapon = /obj/item/natural_weapon/pincers
	attack_sound = 'sound/voice/Bug.ogg'

/mob/living/simple_animal/planetary/ash
	name = "ash grazer"
	desc = "A pair of broad nostrils opens above its blunt snout."
	icon_state = "ash"
	icon_dead = "ash_dead"
	faction = "wild_ash"
	mob_size = MOB_LARGE
	health = 95
	maxhealth = 95
	movement_cooldown = 3
	meat_amount = 4
	skin_amount = 6
	bone_amount = 5
	spawn_in_pairs = TRUE
	ai_holder = /datum/ai_holder/simple_animal/retaliate/cooperative/herd
	skillset = /datum/skillset/combat_animal/horned
	natural_weapon = /obj/item/natural_weapon/hooves
	attack_sound = 'sound/voice/creatures/cow.ogg'

/mob/living/simple_animal/planetary/furnace
	name = "furnace tortoise"
	desc = "Red seams divide the plates of its domed shell."
	icon_state = "furnace"
	icon_dead = "furnace_dead"
	faction = "wild_furnace"
	mob_size = MOB_LARGE
	health = 160
	maxhealth = 160
	movement_cooldown = 5
	meat_amount = 4
	skin_amount = 6
	bone_amount = 5
	ai_holder = /datum/ai_holder/simple_animal/territorial/wild
	skillset = /datum/skillset/combat_animal/brute
	natural_weapon = /obj/item/natural_weapon/bite/strong
	attack_sound = 'sound/voice/creatures/gator.ogg'

/mob/living/simple_animal/planetary/hound
	name = "magma hound"
	desc = "Its bare flanks are streaked with red. Its nostrils are rimmed with black scales."
	icon_state = "hound"
	icon_dead = "hound_dead"
	faction = "wild_hound"
	mob_size = MOB_MEDIUM
	health = 105
	maxhealth = 105
	movement_cooldown = 2
	meat_amount = 2
	skin_amount = 4
	bone_amount = 3
	ai_holder = /datum/ai_holder/simple_animal/melee/hunter
	skillset = /datum/skillset/combat_animal/predator
	natural_weapon = /obj/item/natural_weapon/bite
	attack_sound = 'sound/voice/creatures/vw.ogg'

/mob/living/simple_animal/planetary/pit_mauler
	icon = 'icons/map_project/port/planet_megafauna.dmi'
	icon_width = 48
	icon_height = 48
	default_pixel_x = -8
	pixel_x = -8
	name = "pit mauler"
	desc = "Thick plates overlap along its back. Each of its six feet bears three hooked claws."
	icon_state = "pit_mauler"
	icon_dead = "pit_mauler_dead"
	faction = "wild_pit_mauler"
	mob_size = MOB_HUGE
	health = 285
	maxhealth = 285
	movement_cooldown = 3
	meat_amount = 7
	skin_amount = 10
	bone_amount = 8
	ai_holder = /datum/ai_holder/simple_animal/melee/hunter/pit_mauler
	skillset = /datum/skillset/combat_animal/massive
	natural_weapon = /obj/item/natural_weapon/claws/strong
	attack_sound = 'sound/voice/creatures/direbear.ogg'

/mob/living/simple_animal/planetary/blind
	name = "blind crawler"
	desc = "Two long feelers sweep the ground ahead of it."
	icon_state = "blind"
	icon_dead = "blind_dead"
	faction = "wild_blind"
	mob_size = MOB_TINY
	density = FALSE
	health = 18
	maxhealth = 18
	movement_cooldown = 3
	meat_amount = 1
	skin_amount = 0
	bone_amount = 0
	skin_material = MATERIAL_SKIN_CHITIN
	see_in_dark = 6
	attack_sound = 'sound/misc/nymphchirp.ogg'

/mob/living/simple_animal/planetary/floater
	name = "mist floater"
	desc = "Pale filaments trail beneath a violet bell."
	icon_state = "floater"
	icon_dead = "floater_dead"
	is_floating = TRUE
	faction = "wild_floater"
	mob_size = MOB_SMALL
	health = 40
	maxhealth = 40
	movement_cooldown = 4
	meat_amount = 1
	skin_amount = 2
	bone_amount = 1
	bone_material = MATERIAL_BONE_CARTILAGE
	see_in_dark = 6
	ai_holder = /datum/ai_holder/simple_animal/retaliate/wild
	skillset = /datum/skillset/combat_animal/crawler
	natural_weapon = /obj/item/natural_weapon/tentacles
	attack_sound = 'sound/skrell/trill2.ogg'

/mob/living/simple_animal/planetary/pallid
	name = "pallid grazer"
	desc = "A thin white hide stretches over its ribs."
	icon_state = "pallid"
	icon_dead = "pallid_dead"
	faction = "wild_pallid"
	mob_size = MOB_LARGE
	health = 90
	maxhealth = 90
	movement_cooldown = 3
	meat_amount = 4
	skin_amount = 6
	bone_amount = 5
	see_in_dark = 6
	spawn_in_pairs = TRUE
	ai_holder = /datum/ai_holder/simple_animal/retaliate/cooperative/herd
	skillset = /datum/skillset/combat_animal/horned
	natural_weapon = /obj/item/natural_weapon/hooves
	attack_sound = 'sound/voice/creatures/goat.ogg'

/mob/living/simple_animal/planetary/tar
	name = "tar crab"
	desc = "A dark, oily film coats its shell and claws."
	icon_state = "tar"
	icon_dead = "tar_dead"
	faction = "wild_tar"
	mob_size = MOB_MEDIUM
	health = 100
	maxhealth = 100
	movement_cooldown = 4
	meat_amount = 2
	skin_amount = 4
	bone_amount = 3
	skin_material = MATERIAL_SKIN_CHITIN
	see_in_dark = 6
	ai_holder = /datum/ai_holder/simple_animal/territorial/wild
	skillset = /datum/skillset/combat_animal/brute
	natural_weapon = /obj/item/natural_weapon/pincers
	attack_sound = 'sound/voice/Bug.ogg'

/mob/living/simple_animal/planetary/eyeless
	name = "eyeless stalker"
	desc = "Its head is smooth and eyeless, with a long slit for a mouth."
	icon_state = "eyeless"
	icon_dead = "eyeless_dead"
	faction = "wild_eyeless"
	mob_size = MOB_MEDIUM
	health = 110
	maxhealth = 110
	movement_cooldown = 2
	meat_amount = 2
	skin_amount = 4
	bone_amount = 3
	see_in_dark = 6
	ai_holder = /datum/ai_holder/simple_animal/melee/hunter
	skillset = /datum/skillset/combat_animal/predator
	natural_weapon = /obj/item/natural_weapon/claws
	attack_sound = 'sound/voice/creatures/spider.ogg'

/mob/living/simple_animal/planetary/colossus
	icon = 'icons/map_project/port/planet_megafauna.dmi'
	icon_width = 48
	icon_height = 48
	default_pixel_x = -8
	pixel_x = -8
	name = "mire colossus"
	desc = "Long forelimbs support a humped body draped in black tendrils."
	icon_state = "colossus"
	icon_dead = "colossus_dead"
	faction = "wild_colossus"
	mob_size = MOB_HUGE
	health = 330
	maxhealth = 330
	movement_cooldown = 5
	meat_amount = 7
	skin_amount = 10
	bone_amount = 8
	see_in_dark = 6
	ai_holder = /datum/ai_holder/simple_animal/territorial/wild/colossus
	skillset = /datum/skillset/combat_animal/massive
	natural_weapon = /obj/item/natural_weapon/claws/strong
	attack_sound = 'sound/voice/cm13/alien_growl1.ogg'

/datum/ai_holder/simple_animal/melee/hunter/pack/vault_mauler
	aggression_range = 6
	threaten_delay = 2 SECONDS
	pursue_warning = TRUE
	shot_hearing = 12
	run_hearing = 6

/mob/living/simple_animal/planetary/vault_mauler
	name = "vault mauler"
	desc = "A heavy, blunt muzzle hangs between its shoulders. It runs on the knuckles of its long forelimbs."
	icon_state = "eyeless"
	icon_dead = "eyeless_dead"
	faction = "wild_vault_mauler"
	mob_size = MOB_MEDIUM
	health = 95
	maxhealth = 95
	movement_cooldown = 2
	meat_amount = 2
	skin_amount = 4
	bone_amount = 3
	see_in_dark = 7
	spawn_in_pairs = TRUE
	ai_holder = /datum/ai_holder/simple_animal/melee/hunter/pack/vault_mauler
	skillset = /datum/skillset/combat_animal/predator
	natural_weapon = /obj/item/natural_weapon/claws
	attack_sound = 'sound/voice/creatures/direbear.ogg'
