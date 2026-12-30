// 40k melee

/*
// A breakdown for how force works. The default material steel -- 1000 is the multiplier.
Your force divisor(unwielded) or force multiplier(wielded) is * against 100. Which gives you total force damage. E.G. Hardness 100 and unwielded divisor of .5 would mean force 50.
To find relevant hardness use VSC Search[hardness = ] to find material values.
Steel = 1000 / Ceramite = 120 / Ceramite Plasteel = 140

All weapons should use twohanded/warhammer -- otherwise it will break.
	*/


/obj/item/material/hatchet
	swing_sound = "bladed_med_swing"
	name = "hatchet"
	quality_profile = QUALITY_MELEE
	default_quality = QUALITY_AVERAGE
	desc = "A sharp axe head on a short fibremetal haft. The back of the head is flat for driving stakes."
	icon = 'icons/obj/weapons/melee_physical.dmi'
	icon_state = "hatchet"
	max_force = 40
	force_multiplier = 0.31
	thrown_force_multiplier = 0.20 // 15 with weight 20 (steel)
	sharp = TRUE
	edge = TRUE
	default_material = MATERIAL_STEEL
	origin_tech = list(TECH_MATERIAL = 2, TECH_COMBAT = 1)
	attack_verb = list("chopped", "torn", "cut")
	applies_material_colour = 0
	hitsound = "chop"
	attack_cooldown_modifier = 0.5
	base_parry_chance = 35
	armor_penetration = 4

/obj/item/material/hatchet/unbreakable
	unbreakable = TRUE

/obj/item/material/hatchet/machete
	draw_sound = "draw_sword"
	name = "machete"
	default_quality = QUALITY_AVERAGE
	desc = "A long clearing blade with a thick grip. The edge has been dressed with a file."
	icon = 'icons/obj/weapons/melee_physical.dmi'
	item_state = "machete"
	w_class = ITEM_SIZE_NORMAL
	slot_flags = SLOT_BELT
	base_parry_chance = 30
	max_force = 43
	force_multiplier = 0.34
	armor_penetration = 3 // Hits for more damage but worse AP. Like a shitty cutro.
	attack_cooldown_modifier = 0.6

/obj/item/material/hatchet/machete/unbreakable
	unbreakable = TRUE

/obj/item/material/hatchet/machete/steel
	name = "fabricated machete"
	default_quality = QUALITY_AVERAGE
	desc = "A long, machine-stamped blade with a somewhat ungainly handle."
	armor_penetration = 4

/obj/item/material/hatchet/machete/Initialize()
	icon_state = "machete[pick("","_red","_blue", "_black", "_olive")]"
	. = ..()

/obj/item/material/hatchet/machete/deluxe
	name = "adamantine machete"
	default_quality = QUALITY_AVERAGE
	desc = "A fine example of a machete, with a polished blade, wooden handle and a leather cord loop."

/obj/item/material/hatchet/machete/deluxe/Initialize()
	. = ..()
	icon_state = "machetedx"

/obj/item/material/twohanded/ravenor
	name = "close combat weapon"
	default_quality = QUALITY_AVERAGE
	icon = 'icons/obj/weapons/melee/misc.dmi'
	icon_state = "mekmace"
	item_state = "club"
	max_force = 60
	applies_material_name = FALSE
	default_material = MATERIAL_STEEL
	var/wielded_item_state // For two handed icon. Only add if it has it.
	applies_material_colour = 0
	sharp = TRUE // For decap chance.
	edge = TRUE // If blunt set to FALSE. Otherwise TRUE.

/obj/item/material/twohanded/ravenor/Initialize()
	. = ..()
	set_field_storage(initial(icon_state), TRUE)
	if(initial(icon_state) == "gchain")
		item_state_slots[slot_belt_str] = "gchainsword"

/obj/item/material/twohanded/ravenor/on_update_icon()
	..()
	var/held_state = (wielded && wielded_item_state) ? wielded_item_state : item_state
	item_state_slots[slot_l_hand_str] = held_state
	item_state_slots[slot_r_hand_str] = held_state

/obj/item/material/twohanded/ravenor/sword
	draw_sound = "draw_sword"
	swing_sound = "bladed_med_swing"
	name = "iron sabre"
	default_quality = QUALITY_AVERAGE
	desc = "A dress sabre of the sort still issued to planetary defence forces and some of the older Guard regiments."
	icon_state = "sabre"
	item_state = "sabre"
	attack_verb = list("stabbed", "chopped", "cut", "sliced")
	hitsound = 'sound/weapons/bladeslice.ogg'
	obj_flags = OBJ_FLAG_CONDUCTIBLE
	slot_flags = SLOT_BELT|SLOT_BACK|SLOT_HOLSTER
	w_class = ITEM_SIZE_HUGE
	max_force = 60
	force_multiplier = 0.34 // 0.34 = 34 Force damage wielded.
	unwielded_force_divisor = 0.31
	thrown_force_multiplier = 0.27
	armor_penetration = 4
	throw_speed = 2
	edge = TRUE
	sharp = TRUE
	does_spin = FALSE // Does it spin when thrown?
	base_parry_chance = 25
	wielded_parry_bonus = 5
	attack_cooldown_modifier = 0.8
	melee_accuracy_bonus = 5

/obj/item/material/twohanded/ravenor/sword/cutro
	name = "cutro blade"
	default_quality = QUALITY_AVERAGE
	desc = "A light iron blade balanced for a quick thrust. A popular choice amongst merchants and the men paid to kill them."
	icon_state = "spatha"
	item_state = "spatha"
	w_class = ITEM_SIZE_LARGE
	attack_cooldown_modifier = 0.7
	max_force = 55
	force_multiplier = 0.33
	unwielded_force_divisor = 0.33
	thrown_force_multiplier = 0.28
	armor_penetration = 5 // 40k equiv of an arming sword or long dagger.
	base_parry_chance = 30
	melee_accuracy_bonus = 5

/obj/item/material/twohanded/ravenor/sword/cutro/adamantine
	name = "adamantine cutro"
	default_quality = QUALITY_AVERAGE
	desc = "The narrow blade of this Cutro is forged from adamantium. It balances just ahead of the guard."
	color = "#848484"
	armor_penetration = 6
	max_force = 60
	force_multiplier = 0.35
	unwielded_force_divisor = 0.35
	thrown_force_multiplier = 0.1

/obj/item/material/twohanded/ravenor/sword/broadsword
	draw_sound = "draw_longsword"
	swing_sound = "bladed_large_swing"
	name = "heavy broadsword"
	default_quality = QUALITY_AVERAGE
	desc = "A broad iron blade with a thick spine. There's a good deal of weight towards the point."
	icon_state = "claymore"
	item_state = "claymore"
	attack_cooldown_modifier = 1
	w_class = ITEM_SIZE_HUGE
	max_force = 70
	force_multiplier = 0.41 // Dedicated two hander gets good stats. Balanced by being bad at one-handed fighting.
	unwielded_force_divisor = 0.36
	thrown_force_multiplier = 0.30
	armor_penetration = 5
	base_parry_chance = 25
	wielded_parry_bonus = 10
	melee_accuracy_bonus = 10

/obj/item/material/twohanded/ravenor/sword/broadsword/adamantine
	name = "adamantine broadsword"
	default_quality = QUALITY_AVERAGE
	desc = "A heavy broadsword forged from a single billet of adamantium."
	color = "#848484"
	max_force = 80
	force_multiplier = 0.44 // Dedicated two hander gets good stats. Balanced by being bad at one-handed fighting.
	unwielded_force_divisor = 0.38
	thrown_force_multiplier = 0.32
	armor_penetration = 6

/obj/item/material/twohanded/ravenor/sword/chopper
	name = "iron chopper"
	default_quality = QUALITY_AVERAGE
	desc = "A short underhive blade ground out of scrap iron."
	icon_state = "machete_imp"
	item_state = "salvagedmachete"
	w_class = ITEM_SIZE_LARGE
	slot_flags = SLOT_BELT|SLOT_BACK|SLOT_HOLSTER
	attack_cooldown_modifier = 1
	max_force = 65
	force_multiplier = 0.39
	unwielded_force_divisor = 0.37
	thrown_force_multiplier = 0.3
	armor_penetration = 3
	base_parry_chance = 20
	melee_accuracy_bonus = 5

/obj/item/material/twohanded/ravenor/sword/chopper/heavy
	draw_sound = "draw_longsword"
	swing_sound = "bladed_large_swing"
	name = "heavy iron chopper"
	default_quality = QUALITY_AVERAGE
	desc = "A length of scrap iron with one edge ground sharp. The old rivet holes run along its back."
	icon_state = "scrapsabre"
	item_state = "salvagedmachete"
	w_class = ITEM_SIZE_HUGE
	attack_cooldown_modifier = 1.2
	max_force = 75
	force_multiplier = 0.44
	unwielded_force_divisor = 0.39
	thrown_force_multiplier = 0.33
	armor_penetration = 4
	base_parry_chance = 25
	melee_accuracy_bonus = 5

/obj/item/material/twohanded/ravenor/sword/chopper/heavy/adamantine
	name = "heavy adamantine chopper"
	default_quality = QUALITY_AVERAGE
	desc = "Someone in the underhive got hold of a slab of adamantium and ground a chopping edge on it."
	color = "#848484"
	armor_penetration = 5
	max_force = 80
	force_multiplier = 0.46
	unwielded_force_divisor = 0.41
	thrown_force_multiplier = 0.34

/obj/item/material/twohanded/ravenor/sword/commisword
	name = "masterwork Imperial blade"
	quality = QUALITY_MASTERWORK
	desc = "The blade sits true in the guard. A fine line of High Gothic lettering follows the fuller almost to the point."
	icon_state = "commissword"
	item_state = "commissword"
	w_class = ITEM_SIZE_HUGE
	max_force = 75
	force_multiplier = 0.39
	unwielded_force_divisor = 0.35
	thrown_force_multiplier = 0.29
	armor_penetration = 6 // Adamantine Masterwork Commisword.
	throw_speed = 2.3
	base_parry_chance = 30 // Good parry.
	wielded_parry_bonus = 5
	attack_cooldown_modifier = 1
	melee_accuracy_bonus = 7 // Accurate.

/obj/item/material/twohanded/ravenor/sword/commisword/sabre
	name = "sabre"
	quality = null
	default_quality = QUALITY_AVERAGE
	desc = "A duellist's sabre with a finely chequered grip and a guard worked to fit the knuckles."
	icon_state = "sabre"
	item_state = "sabre"
	melee_accuracy_bonus = 10
	base_parry_chance = 27

// CHAOS WEAPONS
/obj/item/material/twohanded/ravenor/sword/demon
	name = "chaos sword"
	default_quality = QUALITY_AVERAGE
	desc = "The very sight of this blade makes you sick to your stomach."
	icon_state = "Scorpion_CS"
	item_state = "powersword"
	wielded_item_state = "powersword-w"
	w_class = ITEM_SIZE_HUGE
	max_force = 100
	force_multiplier = 0.42
	unwielded_force_divisor = 0.38
	thrown_force_multiplier = 0.30
	armor_penetration = 7
	throw_speed = 3
	base_parry_chance = 35
	wielded_parry_bonus = 5
	attack_cooldown_modifier = 1.4
	melee_accuracy_bonus = 10


/obj/item/material/twohanded/ravenor/axe
	swing_sound = "bladed_med_swing"
	name = "trench axe"
	default_quality = QUALITY_AVERAGE
	desc = "A short axe for cutting timber and fighting in confined quarters. The Munitorum pattern follows the axes carried in the trenches of Krieg."
	icon_state = "trenchaxe"
	item_state = "trenchaxe"
	wielded_item_state = "trenchaxe-w" // ALL AXE SUBWEAPONS REQUIRE WIELDED ITEM STATE SET
	hitsound = list('sound/weapons/slash1.ogg','sound/weapons/slash2.ogg','sound/weapons/slash3.ogg')
	attack_verb = list("bashed", "chopped", "slashed")
	obj_flags = null // no shock
	slot_flags = SLOT_BELT|SLOT_BACK|SLOT_HOLSTER
	w_class = ITEM_SIZE_HUGE
	max_force = 80
	force_multiplier = 0.46 // Bad one handed. Stronger than sword two handed.
	unwielded_force_divisor = 0.32
	thrown_force_multiplier = 0.30
	armor_penetration = 5 // Hits heavy. Crushes/Cuts Armor.
	throw_speed = 2.5
	edge = TRUE
	sharp = TRUE
	does_spin = TRUE
	base_parry_chance = 15 // Really bad one handed. Equal to a sword when two handed.
	wielded_parry_bonus = 15
	attack_cooldown_modifier = 1.4
	melee_accuracy_bonus = 5


/obj/item/material/twohanded/ravenor/axe/spear
	name = "hunting spear"
	default_quality = QUALITY_AVERAGE
	desc = "A light hunting spear with a long haft to keep big game at a distance."
	hitsound = list('sound/weapons/stab1.ogg', 'sound/weapons/stab2.ogg', 'sound/weapons/stab3.ogg')
	icon_state = "bone_spear"
	item_state = "bone_spear"
	wielded_item_state = "bone_spear-w"
	attack_verb = list("pierced", "stabbed", "slashed")
	obj_flags = null // no shock
	slot_flags = SLOT_BELT|SLOT_BACK|SLOT_HOLSTER
	w_class = ITEM_SIZE_HUGE
	max_force = 60
	force_multiplier = 0.42
	unwielded_force_divisor = 0.30
	thrown_force_multiplier = 0.30
	armor_penetration = 6 // Pens armor.
	throw_speed = 4
	edge = TRUE
	sharp = FALSE // no decap
	does_spin = FALSE
	base_parry_chance = 10
	wielded_parry_bonus = 20 // Defending eezi
	attack_cooldown_modifier = 1.2
	melee_accuracy_bonus = 7 // Primitive easy to use weapon.

/obj/item/material/twohanded/ravenor/axe/spear/adamantine
	name = "adamantine spear"
	default_quality = QUALITY_AVERAGE
	color = "#848484"
	armor_penetration = 7
	force_multiplier = 0.44
	max_force = 70
	edge = TRUE
	thrown_force_multiplier = 0.32
	unwielded_force_divisor = 0.32

/obj/item/material/twohanded/ravenor/axe/spear/fuscina
	name = "fuscina war spear"
	default_quality = QUALITY_AVERAGE
	desc = "A war spear of ancient Terran design. The reach is considerable, though it takes a very strong arm to bring the point up quickly."
	icon_state = "lance"
	item_state = "lance"
	wielded_item_state = "lance-w"
	w_class = ITEM_SIZE_GARGANTUAN
	max_force = 70
	slot_flags = SLOT_BACK|SLOT_HOLSTER
	force_multiplier = 0.46 // Heavier, slower version of a spear.
	unwielded_force_divisor = 0.32
	thrown_force_multiplier = 0.32
	armor_penetration = 7
	throw_speed = 3
	edge = TRUE // Decaps. Big boy.
	sharp = TRUE
	base_parry_chance = 5
	wielded_parry_bonus = 30 // Long reach good defense.
	attack_cooldown_modifier = 1.6
	melee_accuracy_bonus = 7

/obj/item/material/twohanded/ravenor/axe/spear/fuscina/adamantine
	name = "adamantine fuscina"
	default_quality = QUALITY_AVERAGE
	color = "#848484"
	armor_penetration = 8
	force_multiplier = 0.48
	max_force = 80
	edge = TRUE
	thrown_force_multiplier = 0.34
	unwielded_force_divisor = 0.34

/obj/item/material/twohanded/ravenor/axe/saintie
	name = "steel saintie"
	default_quality = QUALITY_AVERAGE
	desc = "A hammer and a spear share the same heavy shaft. A blow from the hammer face carries enough weight to buckle armour."
	icon_state = "glaive"
	item_state = "spear"
	wielded_item_state = "spear-w"
	w_class = ITEM_SIZE_GARGANTUAN
	obj_flags = OBJ_FLAG_CONDUCTIBLE // Steel Staff
	slot_flags = SLOT_BACK|SLOT_HOLSTER
	max_force = 90
	force_multiplier = 0.50
	unwielded_force_divisor = 0.36
	thrown_force_multiplier = 0.34
	armor_penetration = 6
	throw_speed = 2
	base_parry_chance = 10
	wielded_parry_bonus = 25
	attack_cooldown_modifier = 1.8
	melee_accuracy_bonus = 10
	does_spin = FALSE // Spear.

/obj/item/material/twohanded/ravenor/axe/saintie/adamantine
	name = "adamantine saintie"
	default_quality = QUALITY_AVERAGE
	color = "#848484"
	armor_penetration = 7
	force_multiplier = 0.53
	max_force = 110
	thrown_force_multiplier = 0.36
	unwielded_force_divisor = 0.39

/obj/item/material/twohanded/ravenor/axe/bardiche
	name = "bardiche"
	default_quality = QUALITY_AVERAGE
	desc = "A long axe blade fixed to the haft at the socket and the heel. Its weight makes for a heavy blow and a slow recovery."
	icon_state = "bardiche"
	item_state = "bardiche"
	item_icons = list(
		slot_l_hand_str = 'icons/map_project/port/field_hand_left.dmi',
		slot_r_hand_str = 'icons/map_project/port/field_hand_right.dmi'
	)
	wielded_item_state = null
	w_class = ITEM_SIZE_GARGANTUAN
	slot_flags = SLOT_BACK|SLOT_HOLSTER
	max_force = 95
	force_multiplier = 0.53 // Heavy chopping weapon.
	unwielded_force_divisor = 0.36
	thrown_force_multiplier = 0.36
	armor_penetration = 6
	throw_speed = 1
	base_parry_chance = 10 // Not as fancy as a saintie. But simple can be effective.
	wielded_parry_bonus = 15
	attack_cooldown_modifier = 1.6
	melee_accuracy_bonus = 5

/obj/item/material/twohanded/ravenor/axe/bardiche/adamantine
	name = "adamantine bardiche"
	default_quality = QUALITY_AVERAGE
	color = "#848484"
	armor_penetration = 7
	force_multiplier = 0.56
	max_force = 105
	thrown_force_multiplier = 0.38
	unwielded_force_divisor = 0.41

// CHAINSWORDS
/obj/item/material/twohanded/ravenor/chainsword
	name = "Locke-pattern chainsword"
	default_quality = QUALITY_AVERAGE
	desc = "A service chainsword from the manufactorums of the forge world Mercy."
	icon_state = "mercychainsword"
	item_state = "mercychainsword"
	attack_verb = list("gored", "chopped", "smashed", "battered")
	hitsound = 'sound/weapons/chainsword.ogg'
	obj_flags = OBJ_FLAG_CONDUCTIBLE
	slot_flags = SLOT_BELT|SLOT_BACK|SLOT_HOLSTER
	w_class = ITEM_SIZE_HUGE
	max_force = 100
	force_multiplier = 0.65
	unwielded_force_divisor = 0.62
	thrown_force_multiplier = 0.45
	armor_penetration = 7 // Ceramite Teeth.
	throw_speed = 1
	edge = TRUE
	sharp = TRUE
	does_spin = TRUE
	base_parry_chance = 25
	wielded_parry_bonus = 5
	attack_cooldown_modifier = 1.6 // Chainblade.
	melee_accuracy_bonus = 10 // Chainblades don't miss.

/obj/item/material/twohanded/ravenor/chainsword/update_twohanding()
	var/was_wielded = wielded
	. = ..()
	if(wielded && !was_wielded)
		playsound(src, hitsound, 50)

/obj/item/material/twohanded/ravenor/chainsword/guard
	name = "Imperial Guard chainsword"
	default_quality = QUALITY_AVERAGE
	desc = "A light Guard issue chainsword. The shorter chain is quick to bring round for another cut, though it bites less deeply."
	icon_state = "gchain"
	item_state = "inqchainsword"
	force_multiplier = 0.60
	armor_penetration = 6
	unwielded_force_divisor = 0.57
	thrown_force_multiplier = 0.43
	throw_speed = 2
	max_force = 90
	base_parry_chance = 30
	wielded_parry_bonus = 5
	attack_cooldown_modifier = 1.4 // Lighter one-handed variant of the Mercy, faster attack, higher accuracy and defense in exchange for damage.
	melee_accuracy_bonus = 15

/obj/item/material/twohanded/ravenor/chainsword/guard/bloodpact
	name = "Blood Pact chainsword"
	default_quality = QUALITY_AVERAGE
	desc = "A short Guard chainsword with the Imperial markings filed away."
	item_icons = list(slot_s_store_str = 'icons/mob/onmob/onmob_back.dmi')
	item_state_slots = list(slot_s_store_str = "gchain")

/obj/item/material/twohanded/ravenor/chainsword/relic
	knowledge_favour = 15
	name = "relic chainsword"
	default_quality = QUALITY_RELIC
	desc = "Centuries of handling have worn the gilt thin on the grip. The goldwork on the motor housing is in the old Sancor style."
	icon_state = "ggchain"
	item_state = "inqchainsword"
	max_force = 110
	armor_penetration = 7
	force_multiplier = 0.66
	unwielded_force_divisor = 0.64
	melee_accuracy_bonus = 15

/obj/item/material/twohanded/ravenor/chainsword/eviscerator
	name = "eviscerator"
	default_quality = QUALITY_AVERAGE
	desc = "A great chainblade favoured by zealots of the Ecclesiarchy and agents of the Ordo Hereticus. Almost unmanageable in one hand."
	icon_state = "eviscerator"
	item_state = "eviscerator"
	wielded_item_state = "eviscerator"
	w_class = ITEM_SIZE_GARGANTUAN
	max_force = 110
	armor_penetration = 8
	force_multiplier = 0.71 // Super OP fast astartes chainsword.
	unwielded_force_divisor = 0.6
	melee_accuracy_bonus = 15
	attack_cooldown_modifier = 2
	base_parry_chance = 35

/obj/item/material/twohanded/ravenor/chainsword/drusian
	name = "Drusian-pattern chainsword"
	default_quality = QUALITY_AVERAGE
	desc = "Inquisitorial agents in the Koronus Expanse know this pattern as the Crusader. A small cross is cut into the chain guard."
	icon_state = "inqchainsword"
	item_state = "inqchainsword"
	wielded_item_state = "inqchainsword"
	force_multiplier = 0.62
	unwielded_force_divisor = 0.59
	thrown_force_multiplier = 0.5
	throw_speed = 1
	base_parry_chance = 32
	wielded_parry_bonus = 5
	attack_cooldown_modifier = 1.4 // Same design as guard, just higher quality.
	melee_accuracy_bonus = 17

/obj/item/material/twohanded/ravenor/chainsword/astartes
	name = "Mark I Astartes chainsword"
	default_quality = QUALITY_AVERAGE
	desc = "A Mark I chainsword of the Adeptus Astartes. The motor housing alone is about the size of a man's head."
	icon_state = "pcsword"
	item_state = "pcsword"
	wielded_item_state = "pcsword"
	w_class = ITEM_SIZE_GARGANTUAN
	armor_penetration = 8
	force_multiplier = 0.74 // Super OP fast astartes chainsword.
	unwielded_force_divisor = 0.72
	thrown_force_multiplier = 0.62
	throw_speed = 2
	melee_accuracy_bonus = 20
	attack_cooldown_modifier = 1.4
	base_parry_chance = 25 // Astartes melee skill is crazy high.
	wielded_parry_bonus = 5
	str_requirement = 1

/obj/item/material/twohanded/ravenor/axe/thunderhammer
	swing_sound = "blunt_huge_swing"
	name = "thunder hammer"
	default_quality = QUALITY_AVERAGE
	desc = "A thunder hammer carried by the militant servants of the Inquisition and the Adeptus Astartes. The field in the head discharges on impact."
	icon = 'icons/obj/weapons/melee/misc.dmi'
	icon_state = "thunder_hammer"
	item_state = "thunder_hammer"
	wielded_item_state = "thunder_hammer-w"
	obj_flags = null // Power weapons don't get shocked.
	slot_flags = null
	w_class = ITEM_SIZE_GARGANTUAN
	attack_verb = list("smited", "thrashed", "struck")
	max_force = 100
	force_multiplier = 0.75
	unwielded_force_divisor = 0.71
	thrown_force_multiplier = 0.55
	armor_penetration = 8 // THUNDER
	throw_speed = 0.5
	edge = TRUE // Blows you apart.
	sharp = TRUE
	does_spin = FALSE
	base_parry_chance = 15
	wielded_parry_bonus = 20
	attack_cooldown_modifier = 1.8
	melee_accuracy_bonus = 10

/obj/item/material/twohanded/ravenor/axe/thunderhammer/omnissiah
	swing_sound = "bladed_med_swing"
	name = "Omnissian axe"
	default_quality = QUALITY_AVERAGE
	desc = "A cog-toothed axe of office. The Litany of the Omnissiah is engraved round the socket in minute binary script."
	icon = 'icons/obj/items/oma.dmi'
	icon_state = "Whistle"
	item_state = "Whistle_InHand"
	slot_flags = SLOT_BACK|SLOT_HOLSTER
	wielded_item_state = "Whistle_InHand_W"
	max_force = 90
	armor_penetration = 7
	force_multiplier = 0.70
	unwielded_force_divisor = 0.68
	thrown_force_multiplier = 0.48
	throw_speed = 0.6
	attack_cooldown_modifier = 1.7

/obj/item/material/twohanded/ravenor/axe/thunderhammer/astartes
	name = "Astartes thunder hammer"
	default_quality = QUALITY_AVERAGE
	max_force = 110
	armor_penetration = 9
	force_multiplier = 0.78 // Main benefit is you swing faster compared to human version.
	unwielded_force_divisor = 0.74
	thrown_force_multiplier = 0.58
	throw_speed = 0.5
	base_parry_chance = 10 // Astartes melee covers this.
	wielded_parry_bonus = 20
	attack_cooldown_modifier = 1.4
	melee_accuracy_bonus = 10
	str_requirement = 1

// XENOS / HERETIC WEAPONS

/obj/item/material/twohanded/ravenor/ogryn_club
	name = "Ogryn war club"
	default_quality = QUALITY_AVERAGE
	desc = "A steel cudgel with a thick grip and a broad, riveted striking face."
	icon_state = "club"
	item_state = "club"
	slot_flags = SLOT_BELT
	w_class = ITEM_SIZE_HUGE
	str_requirement = STR_HIGH
	force_multiplier = 2.8
	unwielded_force_divisor = 0.65
	armor_penetration = 11
	sharp = FALSE
	edge = FALSE
	hitsound = 'sound/weapons/genhit1.ogg'
	attack_verb = list("battered", "clubbed", "crushed")
	attack_cooldown_modifier = 1.35
	melee_accuracy_bonus = -5

/obj/item/material/twohanded/ravenor/orkmace
	swing_sound = "blunt_med_swing"
	name = "Ork mace"
	default_quality = QUALITY_AVERAGE
	desc = "An Ork Mek has welded a great lump of scrap to a length of pipe. The welds have held up rather better than the pipe."
	icon_state = "mekmace"
	item_state = "club"
	hitsound = 'sound/weapons/bladeslice.ogg'
	attack_verb = list("grunked", "krumped", "kronked", "bonked", "gonked")
	w_class = ITEM_SIZE_GARGANTUAN
	slot_flags = SLOT_BELT
	max_force = 100
	force_multiplier = 0.51
	unwielded_force_divisor = 0.47
	thrown_force_multiplier = 0.43
	armor_penetration = 8 // Ork Magic.
	throw_speed = 2
	edge = TRUE
	sharp = TRUE // Ork mace so big it make head go bye bye.
	does_spin = FALSE // Ork throwing is like shooting a bullet.
	base_parry_chance = 30
	wielded_parry_bonus = 0 // Orks don't two hand melee.
	attack_cooldown_modifier = 1.4
	melee_accuracy_bonus = -4
	str_requirement = 1

/obj/item/material/twohanded/ravenor/orkmace/choppa
	swing_sound = "bladed_med_swing"
	name = "Ork choppa"
	default_quality = QUALITY_AVERAGE
	desc = "A slab of rusted plate with a chopping edge. There's enough room on the grip for an Ork's fist."
	icon_state = "choppa"
	item_state = "choppa"
	item_icons = list(
		slot_l_hand_str = 'icons/cadia-sprites/migrated2/items_lefthand.dmi',
		slot_r_hand_str = 'icons/cadia-sprites/migrated2/items_righthand.dmi'
	)
	attack_verb = list("ganked", "smushed", "grotted", "smacked")
	armor_penetration = 7
	force_multiplier = 0.54 // Hit harder. Worse AP. Deflect worse. Swing faster.
	unwielded_force_divisor =  0.50
	thrown_force_multiplier = 0.45
	throw_speed = 3
	melee_accuracy_bonus = -2
	attack_cooldown_modifier = 1.2
	base_parry_chance = 25

/obj/item/material/twohanded/ravenor/lashoftorment
	name = "lash of torment"
	default_quality = QUALITY_AVERAGE
	desc = "The barbed coils shift against one another even when the lash is lying still."
	icon = 'icons/obj/weapons/melee/misc.dmi'
	icon_state = "lash"
	item_state = "lash"
	hitsound = 'sound/weapons/whip.ogg'
	obj_flags = OBJ_FLAG_CONDUCTIBLE
	slot_flags = SLOT_BELT|SLOT_BACK|SLOT_HOLSTER
	w_class = ITEM_SIZE_LARGE
	origin_tech = list(TECH_COMBAT = 5)
	attack_verb = list("flicked", "whipped", "lashed")
	max_force = 48
	force_multiplier = 0.40
	unwielded_force_divisor = 0.38
	thrown_force_multiplier = 0.31
	armor_penetration = 7 // Chaos Magic.
	throw_speed = 1
	edge = TRUE
	sharp = TRUE
	does_spin = TRUE
	base_parry_chance = 25
	wielded_parry_bonus = 10
	attack_cooldown_modifier = 1.2
	melee_accuracy_bonus = 15 // Tis a whip.

/obj/item/material/twohanded/ravenor/lashoftorment/New() // Magic
	..()
	slowdown_per_slot[slot_r_hand] = -0.1
	slowdown_per_slot[slot_l_hand] = -0.1

/obj/item/material/twohanded/ravenor/lashoftorment/proc/torment_force(mob/living/user)
	var/swing = user.melee_force_multiplier(src) * user.get_melee_size_damage_multiplier()
	return melee_force(43 * (0.75 + 0.25 * swing / EXPERIENCED_MELEE_FORCE))

/obj/item/material/twohanded/ravenor/lashoftorment/apply_hit_effect(mob/living/target, mob/living/user, hit_zone, list/impact)
	if(target.status_flags & GODMODE)
		return FALSE
	if(!prob(50))
		return ..()
	LAZYINITLIST(impact)
	target.apply_melee_hit(user, torment_force(user), DAMAGE_BURN, hit_zone, EMPTY_BITFIELD, src, impact)
	if(!impact["dealt"] || QDELETED(target))
		return FALSE
	user.visible_message(SPAN_DANGER("The lash sears [target]!"))
	if(prob(100 * target.get_melee_knockdown_chance_multiplier() / 3))
		target.Weaken(6 * (1 - impact["blocked"]))
	return TRUE

// COMBAT KNIVES

/obj/item/material/twohanded/ravenor/knife
	draw_sound = 'sound/weapons/melee/draw/small2.ogg'
	swing_sound = "bladed_med_swing"
	name = "utility knife"
	default_quality = QUALITY_AVERAGE
	desc = "A short work knife with a plain grip. The heel of the blade is nicked from cutting wire."
	icon_state = "combatknife"
	item_state = "EB-knife"
	attack_verb = list("slashed")
	hitsound = 'sound/weapons/bladeslice.ogg'
	obj_flags = OBJ_FLAG_CONDUCTIBLE
	slot_flags = SLOT_BELT|SLOT_BACK|SLOT_HOLSTER|SLOT_POCKET
	w_class = ITEM_SIZE_NORMAL
	max_force = 40
	force_multiplier = 0.22
	unwielded_force_divisor = 0.21
	thrown_force_multiplier = 0.20
	armor_penetration = 4 // Knife go in gap of armor.
	throw_speed = 4.5
	edge = TRUE
	sharp = TRUE
	does_spin = FALSE
	base_parry_chance = 20
	wielded_parry_bonus = 5
	attack_cooldown_modifier = 0.5
	melee_accuracy_bonus = 0 // Difficult to use.
	lock_picking_level = 4


/obj/item/material/twohanded/ravenor/knife/use_after(mob/living/carbon/C as mob, mob/user as mob)
	. = FALSE
	if (istype(C) && (C.handcuffed) && (istype(C.handcuffed, /obj/item/handcuffs/cable)))
		usr.visible_message("\The [usr] cuts \the [C]'s restraints with \the [src]!",\
		"You cut \the [C]'s restraints with \the [src]!",\
		"You hear cable being cut.")
		C.handcuffed = null
		if (C.buckled && C.buckled.buckle_require_restraints)
			C.buckled.unbuckle_mob()
		C.update_inv_handcuffed()
		return TRUE


/obj/item/material/twohanded/ravenor/knife/trench
	name = "trench knife"
	default_quality = QUALITY_AVERAGE
	desc = "A short stabbing blade with a broad guard to keep a wet hand from slipping onto the edge."
	icon_state = "knife_trench"
	max_force = 45
	force_multiplier = 0.26
	unwielded_force_divisor = 0.25
	thrown_force_multiplier = 0.18 // Not good at throwing.
	base_parry_chance = 23
	wielded_parry_bonus = 5
	attack_cooldown_modifier = 0.6
	melee_accuracy_bonus = 3
	armor_penetration = 5
	lock_picking_level = 2

/obj/item/material/twohanded/ravenor/knife/tau
	name = "Tau blade"
	default_quality = QUALITY_AVERAGE
	desc = "A narrow blade with a grip shaped to fit a Tau hand."
	icon = 'icons/obj/weapons/knife.dmi'
	icon_state = "tacknife"
	max_force = 45
	force_multiplier = 0.26
	unwielded_force_divisor = 0.25 // same stats as trench knife until someone decides how tau knives differ from normal ones...
	thrown_force_multiplier = 0.18
	base_parry_chance = 23
	wielded_parry_bonus = 5
	attack_cooldown_modifier = 0.5
	melee_accuracy_bonus = 3
	armor_penetration = 5
	lock_picking_level = 2


/obj/item/material/twohanded/ravenor/knife/bowie
	name = "combat knife"
	default_quality = QUALITY_AVERAGE
	desc = "A heavy service knife. The tang runs the full length of the grip."
	icon_state = "knife_bowie"
	max_force = 45
	force_multiplier = 0.25 // A more balanced knife compared to the trench.
	unwielded_force_divisor = 0.24
	thrown_force_multiplier = 0.23 // Now thats a knoife
	base_parry_chance = 20
	wielded_parry_bonus = 5
	attack_cooldown_modifier = 0.5
	melee_accuracy_bonus = 5
	armor_penetration = 5
	throw_speed = 4
	lock_picking_level = 3

/obj/item/material/twohanded/ravenor/knife/glaive
	draw_sound = "draw_longsword"
	swing_sound = "bladed_large_swing"
	name = "glaive chopper"
	default_quality = QUALITY_AVERAGE
	desc = "The head of a glaive, cut down and bound to a short handle."
	icon_state = "glaive-dagger"
	item_state = "salvagedmachete"
	w_class = ITEM_SIZE_LARGE
	max_force = 50
	force_multiplier = 0.28
	unwielded_force_divisor = 0.27
	thrown_force_multiplier = 0.21
	base_parry_chance = 25
	wielded_parry_bonus = 5
	attack_cooldown_modifier = 0.7
	melee_accuracy_bonus = 3
	armor_penetration = 4
	throw_speed = 3
	lock_picking_level = 0

/obj/item/material/twohanded/ravenor/knife/catachan
	name = "strange knife"
	default_quality = QUALITY_AVERAGE
	desc = "A long Catachan fighting knife, broad enough to clear a path through the undergrowth."
	icon_state = "catachanfang"
	item_state = "catachanfang"
	max_force = 55
	slot_flags = SLOT_BELT|SLOT_BACK|SLOT_HOLSTER
	w_class = ITEM_SIZE_LARGE
	force_multiplier = 0.32
	unwielded_force_divisor = 0.3
	thrown_force_multiplier = 0.3
	base_parry_chance = 25 // Excellent parry.
	wielded_parry_bonus = 5
	attack_cooldown_modifier = 0.8
	melee_accuracy_bonus = 0 // Difficult to use.
	armor_penetration = 6
	throw_speed = 3
	lock_picking_level = 0


// EXOTIC

/obj/item/material/twohanded/ravenor/powermaul
	swing_sound = "blunt_med_swing"
	name = "shock maul"
	default_quality = QUALITY_AVERAGE
	desc = "An Arbites maul with a shock head for subduing prisoners."
	icon = 'icons/obj/weapons/melee/misc.dmi'
	icon_state = "thunder_hammer_old"
	item_state = "thunder_hammer_old"
	wielded_item_state = "thunder_hammer-w_old"
	color = "#292929"
	max_force = 55
	slot_flags = SLOT_BELT|SLOT_BACK|SLOT_HOLSTER
	w_class = ITEM_SIZE_GARGANTUAN
	force_multiplier = 0.22
	unwielded_force_divisor = 0.19
	thrown_force_multiplier = 0.22
	base_parry_chance = 25
	wielded_parry_bonus = 5
	attack_cooldown_modifier = 1
	melee_accuracy_bonus = 5
	throw_speed = 0.5
	w_class = ITEM_SIZE_HUGE
	atom_flags = ATOM_FLAG_NO_BLOOD
	attack_verb = list("beaten", "smashed")
	armor_penetration = 5 // Non Lethal Shock
	var/stunforce = 0
	var/agonyforce = 50

/obj/item/material/twohanded/ravenor/powermaul/apply_hit_effect(mob/living/target, mob/living/user, hit_zone)
	var/agony = agonyforce
	var/stun = stunforce
	var/obj/item/organ/external/affecting = null
	if(ishuman(target))
		var/mob/living/carbon/human/H = target
		affecting = H.get_organ(hit_zone)
		if(!affecting)
			return FALSE

	if(user.a_intent == I_HURT)
		var/list/impact = list()
		. = ..(target, user, hit_zone, impact)
		if(!. || QDELETED(target) || impact["blocked"] >= 1)
			return .
		var/through = 1 - impact["blocked"]
		stun *= 0.5 * through
		agony = 20 * through
	else
		if(affecting)
			target.visible_message("<span class='danger'>[target] has been shocked in the [affecting.name] with [src] by [user]!</span>")
		else
			target.visible_message("<span class='danger'>[target] has been shocked with [src] by [user]!</span>")

	//stun effects
	target.stun_effect_act(stun, agony, hit_zone, src)

	if(ishuman(target))
		var/mob/living/carbon/human/H = target
		H.forcesay(GLOB.hit_appends)
	return TRUE


/*
#define EFFECT_STUN     "stun"
#define EFFECT_WEAKEN   "weaken"
#define EFFECT_PARALYZE "paralize"
#define EFFECT_STUTTER  "stutter"
#define EFFECT_EYE_BLUR "eye_blur"
#define EFFECT_DROWSY   "drowsy"
#define EFFECT_PAIN     "pain" // These are ur melee effects
	*/

/*
/obj/item/melee/energy/powersword //basis for other power weapons
	name = "Power Sword"
	desc = "A adamantium sword with a void shield generator inside of it, the void shield will cut through almost anything that it touches when its on, so make sure you don't cut yourself."
	item_state = "powersword"
	icon_state = "powersword"
	wielded_icon = "powersword-w"
	active_force = 47 //should be enough to cut off most limbs
	active_throwforce = 18
	icon = 'icons/obj/guardpower_gear_32xOBJ.dmi'
	force = 42
	armor_penetration = 8
	throwforce = 15
	throw_speed = 1
	throw_range = 4
	block_chance = 30
	sales_price = 0
	weapon_speed_delay = 9 //2 seconds
	edge = 1
	sharp = 1
	w_class = ITEM_SIZE_HUGE
	slot_flags = SLOT_BELT|SLOT_BACK|SLOT_HOLSTER|SLOT_S_STORE
	atom_flags = 0
	obj_flags = OBJ_FLAG_CONDUCTIBLE
	origin_tech = list(TECH_MAGNET = 6, TECH_COMBAT = 6)
	attack_verb = list("attacked", "chopped", "cleaved", "torn", "cut", "slashed", "sliced")
	hitsound = "slash_sound"
	parry_sounds = list('sound/weapons/bladeparry1.ogg', 'sound/weapons/bladeparry2.ogg', 'sound/weapons/bladeparry3.ogg', 'sound/weapons/bladeparry4.ogg')
	drop_sound = 'sound/items/drop_sword.ogg'
	grab_sound = 'sound/items/unholster_sword02.ogg'
	equipsound = 'sound/items/holster_sword1.ogg'
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS|HEAD
	armor = list(melee = 1, bullet = 3, laser = 3, energy = 3, bomb = 3, bio = 0, rad = 0)

/obj/item/melee/energy/powersword/activate(mob/living/user)
	..()
	icon_state = "powersword_on"
	to_chat(user, "<span class='notice'>\The [src] is now energised.</span>")

/obj/item/melee/energy/powersword/deactivate(mob/living/user)
	..()
	icon_state = initial(icon_state)
	to_chat(user, "<span class='notice'>\The [src] is de-energised. It's just a regular adamantium sword now.</span>")

/obj/item/melee/energy/powersword/astartes/ingelldina
	name = "Ingelldina Pattern Power Sword"
	desc = "A adamantium sword with a void shield generator inside of it, this one is very long and heavy, clearly having been made for one of the sons of the emperor."
	item_state = "powersword" // There is no on-mob for powersword we must use this. It looks alright.
	icon_state = "powersword"
	wielded_icon = "powersword-w"
	active_force = 47 //should be enough to cut off most limbs
	active_throwforce = 20
	force = 42 //its just a adamantium sword when offline
	throwforce = 15
	throw_speed = 1
	throw_range = 4
	sharp = TRUE
	slot_flags = SLOT_BELT|SLOT_BACK|SLOT_HOLSTER|SLOT_S_STORE //we have a power sword belt sprite, but im not going to code it in just yet, alright? enough codin' today
	block_chance = 33
	sales_price = 0
	w_class = ITEM_SIZE_HUGE
	atom_flags = 0
	obj_flags = OBJ_FLAG_CONDUCTIBLE
	origin_tech = list(TECH_MAGNET = 7, TECH_COMBAT = 7)
	attack_verb = list("attacked", "chopped", "cleaved", "torn", "cut")
	armor_penetration = 10



/obj/item/melee/energy/powersword/claw/integrated
	name = "Power Claws"
	desc = "A gauntlet with 4 clawed fingers with a void shield generator inside of it, the voidshield makes a concentrated power field around each of the 4 claws, making them able to cut through almost anything, this one was integrated to the user's armor and would need a series of ajustments to be safely removed."
	icon_state = "powerclaw-alt_mag"
	item_state = "none"
	wielded_icon = "none"
	active_force = 46
	active_throwforce = 0
	force = 41
	throwforce = 1
	throw_speed = 1
	throw_range = 1
	weapon_speed_delay = 8
	armor_penetration = 7
	edge = 1
	sharp = 1
	block_chance = 15
	sales_price = 0
	obj_flags = OBJ_FLAG_CONDUCTIBLE
	w_class = ITEM_SIZE_LARGE
	atom_flags = 0
	origin_tech = list(TECH_MAGNET = 1, TECH_COMBAT = 1)
	attack_verb = list("mauled", "clawed", "cleaved", "torn", "cut")

/obj/item/melee/energy/powersword/claw/integrated/activate(mob/living/user)
	..()
	icon_state = "powerclaw-alt_on_mag"
	to_chat(user, "<span class='notice'>\The [src] is now energised.</span>")

/obj/item/melee/energy/powersword/claw/integrated/deactivate(mob/living/user)
	..()
	icon_state = initial(icon_state)
	to_chat(user, "<span class='notice'>\The [src] is de-energised. It's just some adamantium claws now now.</span>")


/obj/item/melee/energy/powersword/claw/integrated/dropped()
	..()
	spawn(1) if(src) qdel(src)

/obj/item/melee/energy/powersword/claw/integrated/terminator
	name = "Terminator Lightning Claws"
	desc = "A gauntlet with 4 clawed fingers with a void shield generator inside of it, the voidshield makes a concentrated power field around each of the 4 claws, making them able to cut through almost anything, this one was integrated to the user's armor and would need a series of ajustments to be safely removed."
	icon_state = "powerclaw-alt_mag"
	item_state = "none"
	wielded_icon = "none"
	active_force = 58
	active_throwforce = 0
	force = 35
	throwforce = 1
	throw_speed = 1
	throw_range = 1
	weapon_speed_delay = 8
	armor_penetration = 22
	edge = 1
	sharp = 1
	block_chance = 66
	obj_flags = OBJ_FLAG_CONDUCTIBLE
	w_class = ITEM_SIZE_LARGE
	atom_flags = 0
	attack_verb = list("mauled", "clawed", "cleaved", "torn", "cut")
	can_door_force = 1

/obj/item/melee/energy/powersword/fist/integrated/terminator //Make other sub-groups for this when other power fists get added.
	name = "Terminator Power Fist"
	desc = "A powerful ceramite gauntlet, coated in a crackling power field, this one was integrated to the user's armor and would need a series of ajustments to be safely removed."
	icon_state = "powerclaw-alt_mag"
	item_state = "none"
	wielded_icon = "none"
	active_force = 55
	active_throwforce = 0
	force = 38
	throwforce = 1
	throw_speed = 1
	throw_range = 1
	weapon_speed_delay = 8
	armor_penetration = 18
	edge = 1
	sharp = 1
	block_chance = 45
	obj_flags = OBJ_FLAG_CONDUCTIBLE
	w_class = ITEM_SIZE_LARGE
	atom_flags = 0
	attack_verb = list("crushed", "slammed", "bludgeoned", "smashed", "slammed")
	can_door_force = 1
//	wall_breaker = 1

/obj/item/melee/energy/powersword/fist/integrated/terminator/activate(mob/living/user)
	..()
	icon_state = "powerclaw-alt_on_mag"
	to_chat(user, "<span class='notice'>\The [src] is now energised.</span>")

/obj/item/melee/energy/powersword/fist/integrated/terminator/deactivate(mob/living/user)
	..()
	icon_state = initial(icon_state)
	to_chat(user, "<span class='notice'>\The [src] is de-energised. It's just a ceramite fist now.</span>")

/obj/item/melee/energy/powersword/fist/integrated/terminator/dropped()
	..()
	spawn(1) if(src) qdel(src)
*/
