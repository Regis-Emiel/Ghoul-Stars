/singleton/power_armour
	var/reserve_capacity = 20 * 60 // One Wh per second at normal draw.
	var/auspecs_range = 8
	var/strength_points = 2
	var/strength = 1.12
	var/walk_slowdown = 0
	var/sprint_delay = 0.89
	var/wield_delay = 1.10
	var/aim_penalty = 5
	var/recoil_resistance = 32.5
	var/pack_type = /obj/item/storage/backpack/armour_battery/militarum
	var/list/modifiers

/singleton/power_armour/Initialize()
	. = ..()
	modifiers = list("attributes" = list(SKILL_STRENGTH = strength_points), "strength" = strength, "melee_damage" = strength, "movement" = sprint_delay, "sprint_only" = TRUE, "wield_delay" = wield_delay)

/singleton/power_armour/proc/get_aim_penalty(mob/living/carbon/human/wearer)
	return aim_penalty

/singleton/power_armour/tau
	reserve_capacity = 60 * 60
	pack_type = /obj/item/storage/backpack/tau/reactor
	auspecs_range = 0
	strength_points = 0
	strength = 1
	sprint_delay = 0.90
	wield_delay = 0.90
	aim_penalty = 0
	recoil_resistance = 40

/singleton/power_armour/tau/Initialize()
	. = ..()
	modifiers["sprint_cost"] = 0.85

/singleton/power_armour/militarum
	reserve_capacity = 15 * 60
	pack_type = /obj/item/storage/backpack/armour_battery/militarum/field
	strength = 1.20
	sprint_delay = 0.93
	recoil_resistance = 25

/singleton/power_armour/militarum/Initialize()
	. = ..()
	modifiers["melee_damage"] = 1.12
	modifiers["resistance"] = 1.15
	modifiers["load"] = 0.85
	modifiers["sprint_cost"] = 0.85

/singleton/power_armour/militarum/siege
	strength = 1.15
	sprint_delay = 1.05
	recoil_resistance = 30

/singleton/power_armour/militarum/siege/Initialize()
	. = ..()
	modifiers["melee_damage"] = 1.10
	modifiers["load"] = 0.90
	modifiers["sprint_cost"] = 0.95

/singleton/power_armour/astartes
	strength_points = 3
	reserve_capacity = 30 * 60
	pack_type = /obj/item/storage/backpack/satchel/astartes
	auspecs_range = 11
	strength = 1.15
	sprint_delay = 0.88
	wield_delay = 1
	recoil_resistance = 46

/singleton/power_armour/astartes/get_aim_penalty(mob/living/carbon/human/wearer)
	var/obj/item/organ/internal/black_carapace/C = wearer.internal_organs_by_name[BP_BLACK_CARAPACE]
	if(istype(C) && C.is_usable() && C.native_implant(/obj/item/organ/internal/black_carapace))
		return 0
	return ..()

/singleton/power_armour/relic
	strength_points = 4
	reserve_capacity = 40 * 60
	pack_type = /obj/item/storage/backpack/satchel/warfare/sisterofbattle
	auspecs_range = 11
	strength = 1.20
	sprint_delay = 0.85
	wield_delay = 1.15
	recoil_resistance = 37

/singleton/power_armour/civilian
	strength_points = 1
	reserve_capacity = 10 * 60
	pack_type = /obj/item/storage/backpack/armour_battery
	auspecs_range = 0
	strength = 1.15
	walk_slowdown = 0.10
	sprint_delay = 1
	wield_delay = 1.05
	aim_penalty = 2
	recoil_resistance = 23.5

/singleton/power_armour/civilian/scrap
	recoil_resistance = 20

/singleton/power_armour/civilian/Initialize()
	. = ..()
	modifiers["melee_damage"] = 1.05
	modifiers["resistance"] = 1.10
	modifiers["load"] = 0.70
	modifiers["sprint_cost"] = 0.90

/singleton/power_armour/civilian/paladin
	strength_points = 2
	strength = 1.18
	recoil_resistance = 22

/singleton/power_armour/civilian/paladin/Initialize()
	. = ..()
	modifiers["melee_damage"] = 1.08
	modifiers["resistance"] = 1.15
	modifiers["load"] = 0.80

/obj/item/clothing/suit/armor
	var/reserve
	var/servos_enabled = TRUE
	var/overclock
	var/arm_fault_until = 0
	var/leg_fault_until = 0
	var/list/weapon_mounts
	var/obj/item/melee/energy/loose_weapon
	var/power_armour_grade
	var/fixed_systems = FALSE // Sealed drives have no overclock controls or external mounts.
	var/next_plate_sound = 0
	var/next_plate_step = 0
	var/last_plate_step = 0
	var/joint_coverage = 0 // Percent reduction in joint hits, even without power.
	var/list/worn_modifiers

/obj/item/clothing/suit/armor/proc/play_plate_sound(atom/source, marine_sound, human_sound, volume, delay = 1 SECOND)
	if(!power_armour_grade || world.time < next_plate_sound)
		return FALSE
	var/marine = ispath(power_armour_grade, /singleton/power_armour/astartes)
	next_plate_sound = world.time + delay
	next_plate_step = max(next_plate_step, world.time + 0.4 SECONDS)
	playsound(source, marine ? marine_sound : human_sound, marine ? volume : round(volume * 0.65), FALSE, 3 - world.view, frequency = marine ? rand(44000, 47000) : rand(48000, 51000))
	return TRUE

/obj/item/clothing/suit/armor/tau/play_plate_step(turf/T, walking, step_volume, sound_range)
	if(!servos_enabled || world.time < next_plate_step)
		return FALSE
	var/static/list/steps = list('sound/warhammer/tau/fw_step1.ogg', 'sound/warhammer/tau/fw_step2.ogg', 'sound/warhammer/tau/fw_step3.ogg', 'sound/warhammer/tau/fw_step4.ogg')
	last_plate_step = pick(steps - last_plate_step)
	next_plate_step = world.time + 0.4 SECONDS
	playsound(T, last_plate_step, (walking ? 9 : 18) * step_volume, FALSE, sound_range)
	return TRUE

/obj/item/clothing/suit/armor/proc/play_plate_step(turf/T, walking, step_volume, sound_range)
	if(!power_armour_grade || world.time < next_plate_step)
		return FALSE
	var/marine = ispath(power_armour_grade, /singleton/power_armour/astartes)
	if(walking && !marine && !prob(25))
		return FALSE
	var/static/list/steps = list(
		'sound/warhammer/pa/step01.ogg',
		'sound/warhammer/pa/step02.ogg',
		'sound/warhammer/pa/step03.ogg',
		'sound/warhammer/pa/step04.ogg',
		'sound/warhammer/pa/step05.ogg',
		'sound/warhammer/pa/step06.ogg',
		'sound/warhammer/pa/step07.ogg',
		'sound/warhammer/pa/step08.ogg',
		'sound/warhammer/pa/step09.ogg',
		'sound/warhammer/pa/step10.ogg'
	)
	// Skip the last sample without copying the list on each step.
	var/index = rand(1, length(steps) - (last_plate_step ? 1 : 0))
	if(last_plate_step && index >= last_plate_step)
		index++
	last_plate_step = index
	next_plate_step = world.time + (marine ? 0.35 SECONDS : 0.4 SECONDS)
	var/volume = marine ? (walking ? 23 : 48) : (walking ? 13 : 28)
	playsound(T, steps[index], volume * step_volume, FALSE, sound_range, frequency = marine ? rand(43500, 46500) : rand(48000, 51500))
	return TRUE

/obj/item/clothing/suit/armor/astartes
	power_armour_grade = /singleton/power_armour/astartes

/obj/item/clothing/suit/armor/astartes/scout
	power_armour_grade = null

/obj/item/clothing/suit/armor/grim/storage/hooded/inqparmor
	power_armour_grade = /singleton/power_armour/relic

/obj/item/clothing/suit/armor/greypa
	power_armour_grade = /singleton/power_armour/relic

/obj/item/clothing/suit/armor/sister/sacredrosepower
	power_armour_grade = /singleton/power_armour/relic

/obj/item/clothing/suit/armor/sister/martyredpower
	power_armour_grade = /singleton/power_armour/relic

/obj/item/clothing/suit/armor/sister/bloodyrosepower
	power_armour_grade = /singleton/power_armour/relic

/obj/item/clothing/suit/armor/ancientpowerarmor
	power_armour_grade = /singleton/power_armour/civilian/scrap

/obj/item/clothing/suit/armor/ancientpowerarmor/paladin
	power_armour_grade = /singleton/power_armour/civilian/paladin

/obj/item/clothing/suit/armor/berserkerpowerarmor
	power_armour_grade = /singleton/power_armour

/obj/item/clothing/suit/armor/renegadepowerarmour
	power_armour_grade = /singleton/power_armour

/obj/item/clothing/suit/armor/renegadepowerarmour/militarum
	power_armour_grade = /singleton/power_armour/militarum

/obj/item/clothing/suit/armor/renegadepowerarmour/militarum/siege
	power_armour_grade = /singleton/power_armour/militarum/siege

/mob/living/carbon/human
	var/singleton/power_armour/power_armour
	var/deflect_shots = FALSE
	var/datum/action/armour_auspecs/armour_auspecs
	var/datum/action/armour_panel/armour_panel

/mob/living/carbon/human/proc/play_helmet_latch(fitting)
	var/obj/item/clothing/head/helmet = head
	var/obj/item/clothing/suit/armor/plate = wear_suit
	if(istype(helmet) && helmet.powered_helmet_exposure && istype(plate))
		if(fitting)
			plate.play_plate_sound(src, 'sound/warhammer/pa/clasp.ogg', 'sound/warhammer/pa/catch.ogg', 30)
		else
			plate.play_plate_sound(src, 'sound/warhammer/pa/catch.ogg', 'sound/warhammer/pa/click.ogg', 24)

/mob/living/carbon/human/proc/toggle_shot_deflection()
	set name = "Toggle Shot Deflection"
	set category = "Equipment"
	set desc = "Trade projectile dodges for a chance to halve the damage of incoming shots, even when standing still."
	if(!power_armour || incapacitated(INCAPACITATION_ALL))
		return
	deflect_shots = !deflect_shots
	if(deflect_shots)
		to_chat(src, SPAN_NOTICE("You raise your guard and angle your armour to deflect incoming shots. You stop dodging."))
	else
		to_chat(src, SPAN_NOTICE("You lower your guard and resume dodging incoming shots."))

/mob/living/carbon/human/proc/update_power_armour()
	update_suit_jets()
	var/obj/item/clothing/suit/armor/suit = wear_suit
	set_physiology_modifiers("worn_armour", istype(suit) ? suit.worn_modifiers : null)
	if(!istype(suit) || !suit.power_armour_grade)
		suit = null
	if(armour_panel && armour_panel.target != suit)
		deflect_shots = FALSE
		QDEL_NULL(armour_panel)
	if(suit && !armour_panel)
		if(isnull(suit.reserve))
			var/singleton/power_armour/configured = GET_SINGLETON(suit.power_armour_grade)
			suit.reserve = configured.reserve_capacity
		armour_panel = new(suit)
		armour_panel.Grant(src)
	var/singleton/power_armour/grade
	if(suit?.fixed_systems)
		suit.overclock = null
		if(!suit.reserve && armour_panel.supply()?.has_armour_power())
			suit.servos_enabled = TRUE
	if(suit && suit.servos_enabled && (suit.reserve > 0 || armour_panel.supply()?.has_armour_power()))
		grade = GET_SINGLETON(suit.power_armour_grade)
	power_armour = grade
	if(grade)
		verbs |= /mob/living/carbon/human/proc/toggle_shot_deflection
	else
		verbs -= /mob/living/carbon/human/proc/toggle_shot_deflection
		deflect_shots = FALSE
	if(!grade?.auspecs_range)
		QDEL_NULL(armour_auspecs)
	else if(!armour_auspecs)
		armour_auspecs = new
		armour_auspecs.Grant(src)
	set_physiology_modifiers("power_armour", grade?.modifiers)
	var/list/boost
	if(grade && suit.overclock == "Speed")
		boost = list("movement" = 0.85, "sprint_only" = TRUE)
	else if(grade && suit.overclock == "Strength")
		boost = list("attributes" = list(SKILL_STRENGTH = 1), "strength" = 1.20, "load" = 0.85, "sprint_only" = TRUE)
	set_physiology_modifiers("servo_boost", boost)
	set_physiology_modifiers("servo_arm", (grade && suit.arm_fault_until > world.time) ? list("attributes" = list(SKILL_STRENGTH = -2), "strength" = 0.85) : null)
	set_physiology_modifiers("servo_leg", suit?.leg_fault_until > world.time ? list("movement" = 1.15, "sprint_only" = TRUE) : null)
	if(suit && !grade)
		suit.stow_weapons(src)
	armour_panel?.refresh()
