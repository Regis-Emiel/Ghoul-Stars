/obj/item/melee/baton/shockmaul
	name = "Arbites shock maul"
	default_quality = QUALITY_AVERAGE
	desc = "A short, heavy maul with a ribbed grip and a pair of discharge rails running the length of the head."
	icon = 'icons/obj/weapons/melee/misc.dmi'
	icon_state = "shockmaul_nocell"
	item_state = "shockmaul_off"
	slot_flags = SLOT_BELT|SLOT_BACK
	force = 25
	armor_penetration = 4
	base_parry_chance = 30
	agonyforce = 50
	hitcost = 20
	shock_dc = 11
	attack_verb = list("struck", "clubbed")

/obj/item/melee/baton/shockmaul/loaded
	bcell = /obj/item/cell/device/high

/obj/item/melee/baton/shockmaul/on_update_icon()
	icon_state = status ? "shockmaul_active" : (bcell ? "shockmaul" : "shockmaul_nocell")
	item_state = status ? "shockmaul_on" : "shockmaul_off"
	set_light(status ? 2 : 0, 2, "#D9E9FF")
	update_held_icon()

/obj/item/melee/baton/shockmaul/examine(mob/user, distance)
	. = ..()
	if(distance <= 1)
		to_chat(user, SPAN_NOTICE("Use it in hand to switch the charge on or off. Harm intent delivers a full blow with a weaker shock."))

/obj/item/melee/classic_baton/trench_club
	name = "trench club"
	default_quality = QUALITY_AVERAGE
	desc = "A short wooden club with an iron head."
	icon = 'icons/obj/weapons/melee/misc.dmi'
	icon_state = "trench_club1"
	item_state = "trench_club"
	force = 25
	armor_penetration = 2

/obj/item/melee/classic_baton/trench_club/Initialize()
	. = ..()
	icon_state = "trench_club[rand(1, 3)]"

/obj/item/melee/baton/overseer
	name = "overseer's shock club"
	default_quality = QUALITY_AVERAGE
	desc = "A pair of contact studs protrude from the steel cap of this short club."
	icon = 'icons/obj/weapons/melee/misc.dmi'
	icon_state = "trench_club2"
	item_state = "trench_club"
	bcell = /obj/item/cell/device/high
	force = 23
	armor_penetration = 2
	agonyforce = 35
	hitcost = 12

/obj/item/melee/baton/overseer/on_update_icon()
	icon_state = status ? "trench_club3" : "trench_club2"
	set_light(status ? 1 : 0, 1, "#D9E9FF")

/obj/item/melee/crozius
	name = "crozius arcanum"
	default_quality = QUALITY_AVERAGE
	desc = "A winged mace with a disruption field generator set below the head."
	icon = 'icons/obj/weapons/melee/misc.dmi'
	icon_state = "crozius"
	item_state = "crozius"
	slot_flags = SLOT_BACK|SLOT_BELT
	w_class = ITEM_SIZE_LARGE
	force = 36
	armor_penetration = 10
	base_parry_chance = 25
	attack_verb = list("struck", "smashed")

/obj/item/material/twohanded/ravenor/axe/thunderhammer/daemonhammer
	name = "Ordo Malleus daemonhammer"
	default_quality = QUALITY_AVERAGE
	desc = "Runes cover the faces of this massive thunder hammer."
	rite_mark = "Pentagrammatic"
	rite_expires = -1
	sharp = FALSE
	edge = FALSE

/obj/item/material/twohanded/ravenor/knife/catachan/giant
	name = "Bull Butcher Mk III cleaver"
	default_quality = QUALITY_AVERAGE
	desc = "A broad, single-edged cleaver with a grip big enough for an Ogryn's hand."
	w_class = ITEM_SIZE_HUGE
	slot_flags = SLOT_BACK
	max_force = 75
	force_multiplier = 0.46
	unwielded_force_divisor = 0.35
	armor_penetration = 5
	attack_cooldown_modifier = 1.3

/obj/item/material/twohanded/ravenor/knife/glaive/ritual
	name = "ritual dagger"
	default_quality = QUALITY_AVERAGE
	desc = "An oversized ceremonial dagger with a dark green blade."
	color = "#818954"
	base_parry_chance = 15
	w_class = ITEM_SIZE_LARGE
	force_multiplier = 0.32
	unwielded_force_divisor = 0.28

/obj/item/material/twohanded/ravenor/axe/bardiche/beast
	name = "beastly axe"
	default_quality = QUALITY_AVERAGE
	desc = "An oversized bardiche with a thick iron blade and a long, rough haft."
	force_multiplier = 0.57
	unwielded_force_divisor = 0.31
	attack_cooldown_modifier = 1.8
	max_force = 100

/obj/item/material/twohanded/ravenor/sword/chopper/skinless
	name = "diseased chopper"
	default_quality = QUALITY_AVERAGE
	desc = "A layer of greasy green filth clings to the pitted iron."
	color = "#A3AB79"
	force_multiplier = 0.41
	w_class = ITEM_SIZE_HUGE

/obj/item/material/twohanded/ravenor/sword/chopper/heavy/slayer
	name = "masterwork chopper"
	quality = QUALITY_MASTERWORK
	desc = "Lines of tiny runes run along the spine of this heavy chopper."
	rite_mark = "Pentagrammatic"
	rite_expires = -1
	attack_cooldown_modifier = 1.6

/obj/item/material/twohanded/ravenor/sword/longsword
	name = "longsword"
	default_quality = QUALITY_AVERAGE
	desc = "A straight, double-edged sword with a long grip and a plain crossguard."
	icon_state = "longsword"
	item_state = "commissword"
	force_multiplier = 0.39
	unwielded_force_divisor = 0.29
	attack_cooldown_modifier = 1.1

/obj/item/material/twohanded/ravenor/chainsword/messina
	name = "Messina-pattern chainsword"
	default_quality = QUALITY_AVERAGE
	desc = "A cheaply cast chainsword with a loose motor cover."
	force_multiplier = 0.51
	unwielded_force_divisor = 0.46
	armor_penetration = 4

/obj/item/melee/energy/powersword/mounted
	name = "mounted power blade"
	default_quality = QUALITY_MASTERWORK
	desc = "A power sword with a mounting socket at the base of the hilt."
	slot_flags = 0

/obj/item/melee/digital_blade
	name = "digital power blade"
	default_quality = QUALITY_AVERAGE
	desc = "A short blade of green light projects from the bezel of a heavy ring."
	icon = 'icons/obj/weapons/melee/energy.dmi'
	icon_state = "blade"
	item_state = "blade"
	w_class = ITEM_SIZE_SMALL
	slot_flags = 0
	force = 27
	armor_penetration = 7
	sharp = TRUE
	attack_verb = list("slashed", "stabbed")

/obj/item/melee/mindshatter
	name = "Tome of the Mindshatter"
	default_quality = QUALITY_AVERAGE
	desc = "A heavy, brass-bound tome. The letters on the cover shift beneath your gaze."
	icon = 'icons/obj/weapons/melee/misc.dmi'
	icon_state = "tzbook"
	item_state = "tzbook"
	slot_flags = SLOT_BELT
	w_class = ITEM_SIZE_NORMAL
	force = 24
	throwforce = 15
	armor_penetration = 3
	attack_verb = list("struck", "bashed")

/obj/item/melee/tyranid
	name = "Tyranid bonesword"
	default_quality = QUALITY_AVERAGE
	desc = "A long blade of living bone with a translucent cutting edge."
	icon = 'icons/obj/weapons/melee/misc.dmi'
	icon_state = "artknife"
	item_state = "catachanfang"
	w_class = ITEM_SIZE_LARGE
	slot_flags = 0
	sharp = TRUE
	edge = TRUE
	force = 35
	armor_penetration = 6
	attack_verb = list("slashed", "cut")

/obj/item/melee/tyranid/stinger
	name = "Tyranid stinger"
	default_quality = QUALITY_AVERAGE
	desc = "A flexible length of chitin ending in a barbed spike."
	icon_state = "lash"
	item_state = "lash"
	edge = FALSE
	force = 24
	armor_penetration = 7
	attack_verb = list("pierced", "stabbed")

/obj/item/melee/tyranid/talons
	name = "Tyranid scything talons"
	default_quality = QUALITY_AVERAGE
	desc = "A pair of curved, serrated talons."
	icon_state = "clawspear0"
	item_state = "clawspear"
	force = 42
	attack_cooldown = 8

/obj/item/melee/tyranid/crushing
	name = "Tyranid crushing claws"
	default_quality = QUALITY_AVERAGE
	desc = "Thick plates of chitin enclose the knuckles of these crushing claws."
	icon_state = "club"
	item_state = "club"
	sharp = FALSE
	edge = FALSE
	force = 39
	armor_penetration = 8
	attack_cooldown = 9
	attack_verb = list("crushed", "smashed")

/obj/item/melee/tyranid/venomous
	name = "venomous talon"
	default_quality = QUALITY_AVERAGE
	desc = "A hooked talon with a wet channel running along the inner edge."
	icon_state = "catachanfang"
	edge = FALSE
	force = 22
	armor_penetration = 4
	attack_verb = list("pierced", "stabbed")

/obj/item/melee/tyranid/venomous/apply_hit_effect(mob/living/target, mob/living/user, hit_zone, list/impact)
	if(!impact)
		impact = list()
	. = ..(target, user, hit_zone, impact)
	if(. && !QDELETED(target) && ishuman(target) && isnum(impact["blocked"]) && impact["blocked"] < 0.5)
		var/mob/living/carbon/human/H = target
		if(!H.immune_to_poison() && !IS_METABOLICALLY_INERT(H))
			var/dose = (1 - impact["blocked"]) / (1 + 0.25 * H.oolitic_filtration())
			H.security_impact(round(10 * dose, 1), 25 * dose, TRUE)

/obj/item/material/twohanded/ravenor/chainsword/terra
	name = "Terra-pattern chainsword"
	default_quality = QUALITY_AVERAGE
	desc = "Ornamental gold plates weigh down the motor housing of this ceremonial chainsword."
	icon_state = "ggchain"
	item_state = "inqchainsword"
	force_multiplier = 0.53
	unwielded_force_divisor = 0.45
	attack_cooldown_modifier = 1.8

/obj/item/material/twohanded/ravenor/sword/mysterious
	name = "mysterious blade"
	default_quality = QUALITY_AVERAGE
	desc = "A blue glow runs along the edge of this curved xenos blade."
	icon = 'icons/obj/weapons/melee/energy.dmi'
	icon_state = "tau0"
	item_state = "swordblue"
	armor_penetration = 7
	max_force = 75
	force_multiplier = 0.44
	unwielded_force_divisor = 0.36
