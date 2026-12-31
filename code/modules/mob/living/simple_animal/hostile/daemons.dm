/datum/skillset/creature
	skills_transferable = FALSE
	default_value = SKILL_UNSKILLED

/datum/skillset/creature/daemon
	fixed_scores = list(SKILL_STRENGTH = 18, SKILL_COMBAT = 16, SKILL_VIGOR = 18, SKILL_WILLPOWER = 16)

/datum/skillset/creature/daemon/plaguebearer
	fixed_scores = list(SKILL_STRENGTH = 20, SKILL_COMBAT = 16, SKILL_VIGOR = 24, SKILL_WILLPOWER = 18)

/datum/skillset/creature/daemon/warp_beak
	fixed_scores = list(SKILL_STRENGTH = 18, SKILL_COMBAT = 20, SKILL_VIGOR = 18, SKILL_WILLPOWER = 22)

/datum/skillset/creature/daemon/zygote
	fixed_scores = list(SKILL_STRENGTH = 16, SKILL_COMBAT = 12, SKILL_VIGOR = 20, SKILL_WILLPOWER = 10)

/datum/skillset/creature/daemon/hulk
	fixed_scores = list(SKILL_STRENGTH = 32, SKILL_COMBAT = 18, SKILL_VIGOR = 28, SKILL_WILLPOWER = 16)

/datum/skillset/creature/daemon/minion
	fixed_scores = list(SKILL_STRENGTH = 12, SKILL_COMBAT = 12, SKILL_VIGOR = 12, SKILL_WILLPOWER = 10)

/datum/skillset/creature/daemon/wild
	fixed_scores = list(SKILL_STRENGTH = 18, SKILL_COMBAT = 16, SKILL_DEXTERITY = 14, SKILL_VIGOR = 18, SKILL_WILLPOWER = 16)

/datum/skillset/creature/daemon/wild/plaguebearer
	fixed_scores = list(SKILL_STRENGTH = 20, SKILL_COMBAT = 16, SKILL_DEXTERITY = 8, SKILL_VIGOR = 24, SKILL_WILLPOWER = 18)

/datum/skillset/creature/daemon/wild/zygote
	fixed_scores = list(SKILL_STRENGTH = 16, SKILL_COMBAT = 12, SKILL_DEXTERITY = 10, SKILL_VIGOR = 20, SKILL_WILLPOWER = 10)

/datum/skillset/creature/daemon/wild/hulk
	fixed_scores = list(SKILL_STRENGTH = 32, SKILL_COMBAT = 18, SKILL_DEXTERITY = 6, SKILL_VIGOR = 28, SKILL_WILLPOWER = 16)

/datum/skillset/creature/daemon/wild/champion
	fixed_scores = list(SKILL_STRENGTH = 26, SKILL_COMBAT = 24, SKILL_DEXTERITY = 22, SKILL_VIGOR = 24, SKILL_WILLPOWER = 22)

/datum/skillset/creature/daemon/wild/zygote/worm
	fixed_scores = list(SKILL_STRENGTH = 16, SKILL_COMBAT = 10, SKILL_DEXTERITY = 6, SKILL_VIGOR = 18, SKILL_WILLPOWER = 10)

/datum/skillset/creature/daemon/wild/large
	fixed_scores = list(SKILL_STRENGTH = 30, SKILL_COMBAT = 18, SKILL_DEXTERITY = 12, SKILL_VIGOR = 26, SKILL_WILLPOWER = 16)

/datum/skillset/creature/daemon/wild/minion
	fixed_scores = list(SKILL_STRENGTH = 12, SKILL_COMBAT = 12, SKILL_DEXTERITY = 18, SKILL_VIGOR = 12, SKILL_WILLPOWER = 10)

/datum/skillset/creature/daemon/wild/headcrab
	fixed_scores = list(SKILL_STRENGTH = 6, SKILL_COMBAT = 10, SKILL_DEXTERITY = 22, SKILL_VIGOR = 6, SKILL_WILLPOWER = 8)

/datum/skillset/creature/daemon/wild/headcrab/infestor
	fixed_scores = list(SKILL_STRENGTH = 12, SKILL_COMBAT = 12, SKILL_DEXTERITY = 14, SKILL_VIGOR = 14, SKILL_WILLPOWER = 12)

/datum/skillset/creature/daemon/wild/shadow
	fixed_scores = list(SKILL_STRENGTH = 16, SKILL_COMBAT = 16, SKILL_DEXTERITY = 20, SKILL_VIGOR = 14, SKILL_WILLPOWER = 16)

/mob/living/simple_animal/hostile/daemon
	skillset = /datum/skillset/creature/daemon/wild
	name = "lesser daemon"
	desc = "A mass of raw, folded flesh on long, knuckled limbs. The folds twitch and draw tight as it moves."
	icon = 'icons/mob/Demon.dmi' // Make sure to set this to the icon of whatever new mob you add.
	icon_state = "demon"
	icon_living = "demon"
	icon_dead = "demon_dead"
	speak_emote = list("growls")
	turns_per_move = 5 // Don't change. Also doesn't seem to do anything unless you set it(like under vagrant)
	see_in_dark = 7 // Not smart.
	response_help = "touches"
	response_disarm = "shoves"
	response_harm = "strikes"
	maxhealth = 150
	health = 150
	movement_cooldown = 2
	natural_weapon = /obj/item/natural_weapon/daemon/claws
	heat_damage_per_tick = 2
	cold_damage_per_tick = 0
	faction = "Demon"
	pass_flags = PASS_FLAG_TABLE // go over table
	move_to_delay = 3
	speed = 2 // Lower is better
	bleed_colour = "#380606"
	break_stuff_probability = 20
	pry_time = 10 SECONDS
	pry_desc = "clawing"
	minbodytemp = 0
	min_gas = null
	max_gas = null
	meat_type = null // need to meat this boy UP. Also make it have poison in it.
	meat_amount = 5
	bone_amount = 10
	skin_amount = 5
	bone_material = MATERIAL_BONE_GENERIC
	skin_material = MATERIAL_SKIN_CHITIN
	minbodytemp = 0
	maxbodytemp = 800
	dodgey = 15
	blocky = 10
	deathsound = null
	natural_armor = list(
		melee = ARMOR_MELEE_FLAK,
		bullet = ARMOR_BALLISTIC_FLAK+2,
		laser = ARMOR_LASER_CARAPACE,
		energy = 35,
		bio = 100,
		rad = 100,
		bomb = 25,
		)

	ai_holder = /datum/ai_holder/simple_animal/melee/daemon/wild
	say_list = /datum/say_list/daemon

/mob/living/simple_animal/borer/is_pentagrammatic_target()
	return TRUE

/mob/living/simple_animal/familiar/horror/is_pentagrammatic_target()
	return TRUE

/mob/living/simple_animal/passive/meatbeast/is_pentagrammatic_target()
	return TRUE

/mob/living/simple_animal/hostile/is_pentagrammatic_target()
	var/static/list/daemonic = typecacheof(list(
		/mob/living/simple_animal/hostile/daemon,
		/mob/living/simple_animal/hostile/shadow,
		/mob/living/simple_animal/hostile/plague_zombie,
		/mob/living/simple_animal/hostile/meat,
		/mob/living/simple_animal/hostile/creature,
		/mob/living/simple_animal/hostile/faithless,
		/mob/living/simple_animal/hostile/skeleton,
		/mob/living/simple_animal/hostile/vagrant,
		/mob/living/simple_animal/hostile/mimic,
		/mob/living/simple_animal/hostile/bluespace,
		/mob/living/simple_animal/hostile/drake,
		/mob/living/simple_animal/hostile/scarybat/cult
	))
	return daemonic[type] || ..()

/mob/living/simple_animal/hostile/proc/warded_hit(damage)
	if(damage > 0 && is_pentagrammatic_target() && daemon_suppressed())
		return damage * 1.25
	return damage

/datum/say_list/daemon
	emote_hear = list("growls", "groans")
	emote_see = list("twitches", "shudders")

/datum/say_list/daemon/minion
	emote_hear = list("snickers")
	emote_see = list("blinks")

/datum/say_list/daemon/headcrab
	emote_hear = list("hisses")
	emote_see = list("draws its limbs in close")

/datum/say_list/daemon/warp_beak
	emote_hear = list("croaks")
	emote_see = list("tilts its head")

/datum/ai_holder/simple_animal/melee/daemon
	aggression_range = 7
	pursue_warning = TRUE
	threaten_delay = 1 SECOND
	violent_breakthrough = TRUE // smashes objects in the way
	speak_chance = 5
	base_wander_delay = 3
	conserve_ammo = TRUE // Set to false for bosses
	// pointblank = FALSE daemons that shoot projectiles maybe?
	returns_home = FALSE // Do they go home
	max_home_distance = 10 // This is the cap for BYOND. 14
	destructive = TRUE
	intelligence_level = AI_NORMAL

/datum/ai_holder/simple_animal/melee/daemon/wild
	violent_breakthrough = FALSE
	destructive = FALSE
	lose_target_timeout = 18 SECONDS

/datum/ai_holder/simple_animal/melee/daemon/wild/plaguebearer
	aggression_range = 6
	threaten_delay = 2 SECONDS
	lose_target_timeout = 20 SECONDS

/datum/ai_holder/simple_animal/melee/daemon/hulk
	threaten_delay = 0.7 SECONDS
	lose_target_timeout = 20 SECONDS

/datum/ai_holder/simple_animal/melee/daemon/beast
	threaten_delay = 0.8 SECONDS
	cooperative = FALSE
	lose_target_timeout = 8 SECONDS

/datum/ai_holder/simple_animal/melee/daemon/wild/brood
	aggression_range = 5
	run_hearing = 12
	shot_hearing = 18
	cooperative = FALSE
	intelligence_level = AI_DUMB
	can_breakthrough = FALSE

/datum/ai_holder/simple_animal/melee/daemon/wild/minion
	aggression_range = 4
	vision_range = 5
	threaten_delay = 1.5 SECONDS
	pursue_warning = FALSE
	lose_target_timeout = 4 SECONDS
	run_hearing = 5
	shot_hearing = 8
	cooperative = FALSE
	can_breakthrough = FALSE

/datum/ai_holder/simple_animal/melee/daemon/wild/ambush
	aggression_range = 4
	vision_range = 5
	threaten_delay = 0.7 SECONDS
	pursue_warning = FALSE
	lose_target_timeout = 3 SECONDS
	wander = FALSE
	run_hearing = 0
	shot_hearing = 0
	cooperative = FALSE
	can_breakthrough = FALSE

/datum/ai_holder/simple_animal/melee/daemon/wild/ambush/heard_noise(list/reports)
	return null

/datum/ai_holder/simple_animal/melee/daemon/wild/ambush/infestor/target_filter_closest(list/targets)
	if(length(targets) < 2 || (preferred_target && retaliate_until > world.time && (preferred_target in targets)))
		return ..()
	var/mob/living/simple_animal/hostile/daemon/headcrab/infestor/I = holder
	var/list/hosts
	for(var/mob/living/carbon/human/H in targets)
		if(!H.do_unique_target_user && isturf(H.loc) && I.viable_host(H))
			LAZYADD(hosts, H)
	return ..(length(hosts) ? hosts : targets)

/datum/ai_holder/simple_animal/melee/daemon/wild/shadow
	aggression_range = 4
	threaten_delay = 0.6 SECONDS
	lose_target_timeout = 6 SECONDS
	run_hearing = 4
	shot_hearing = 8
	cooperative = FALSE
	can_breakthrough = FALSE

/obj/item/natural_weapon/daemon
	force = 35
	armor_penetration = 6
	sharp = TRUE
	edge = TRUE
	attack_cooldown = 2 SECONDS
	attack_verb = list("mauled", "bitten")

/mob/living/simple_animal/hostile/melee_health_damage(amount, damage_type)
	return creature_health_damage(amount, damage_type)

/mob/living/simple_animal/hostile/daemon/warp_beak
	say_list = /datum/say_list/daemon/warp_beak
	speak_emote = list("croaks")
	skillset = /datum/skillset/creature/daemon/warp_beak
	name = "warrior of Tzeentch"
	desc = "A blue, beaked daemon with a curved sword and a small brass shield."
	icon = 'icons/map_project/port/warp_beak.dmi'
	icon_state = "warp_beak"
	icon_living = "warp_beak"
	icon_dead = "warp_beak"
	ai_holder = /datum/ai_holder/simple_animal/melee/daemon/warp_beak
	natural_weapon = /obj/item/natural_weapon/daemon/warp_blade
	maxhealth = 95
	health = 95
	blocky = 15
	dodgey = 10
	var/mob/living/carbon/human/summoner
	var/datum/chaos_oath/tzeentch/bound_oath
	var/summoning_rite
	var/mob/living/ordered_target
	var/weakref/last_point
	var/point_until = 0
	var/attack_until = 0

/obj/item/natural_weapon/daemon/warp_blade
	name = "curved sword"
	force = 27
	attack_verb = list("slashed", "cut")

/mob/living/simple_animal/hostile/daemon/warp_beak/proc/bind_warrior(mob/living/carbon/human/user, datum/chaos_oath/tzeentch/oath, choice)
	summoner = user
	bound_oath = oath
	summoning_rite = choice
	oath.warriors += src
	var/bonus = clamp(oath.favour_stage() - 3, 0, 2)
	maxhealth += 10 * bonus
	health = maxhealth
	var/obj/item/natural_weapon/blade = get_natural_weapon()
	blade.force += 2 * bonus
	GLOB.death_event.register(user, src, TYPE_PROC_REF(/datum, qdel_self))
	GLOB.destroyed_event.register(user, src, TYPE_PROC_REF(/datum, qdel_self))
	ai_holder.set_follow(user)

/mob/living/simple_animal/hostile/daemon/warp_beak/Destroy()
	if(summoner)
		GLOB.death_event.unregister(summoner, src)
		GLOB.destroyed_event.unregister(summoner, src)
	if(bound_oath)
		bound_oath.warriors -= src
	bound_oath = null
	summoner = null
	ordered_target = null
	last_point = null
	return ..()

/mob/living/simple_animal/hostile/daemon/warp_beak/death(gibbed, deathmessage, show_dead_message)
	. = ..(gibbed, "dissolves into blue smoke!", show_dead_message)
	qdel(src)

/mob/living/simple_animal/hostile/daemon/warp_beak/IIsAlly(mob/living/L)
	if(!istype(L))
		return FALSE
	if(L == summoner || L == src)
		return TRUE
	if(L == ordered_target)
		return FALSE
	return L.mind?.chaos_oath || ..()

/mob/living/simple_animal/hostile/daemon/warp_beak/do_attack(atom/A, turf/T)
	if(stat || !ai_holder || A != ai_holder.target || !ai_holder.can_pursue(A))
		return FALSE
	return ..()

/mob/living/simple_animal/hostile/daemon/warp_beak/proc/accepts_orders(mob/user)
	return !stat && summoner && user == summoner && user.mind?.chaos_oath == bound_oath && user.mind.current == user && !user.stat && isturf(loc) && isturf(user.loc) && z == user.z && get_dist(src, user) <= 7

/mob/living/simple_animal/hostile/daemon/warp_beak/hear_say(message, verb, datum/language/language, alt_name, italics, mob/speaker, speech_sound, sound_vol, introduced_as, identity)
	. = ..()
	if(!accepts_orders(speaker))
		return
	var/static/regex/punctuation = regex(@"[.!?]+$")
	var/command = punctuation.Replace(lowertext(trimtext(message)), "")
	switch(command)
		if("kill", "attack", "slay", "strike", "kill him", "kill her", "kill them", "attack him", "attack her", "attack them")
			var/mob/living/victim = last_point?.resolve()
			if(victim && point_until >= world.time)
				order_attack(victim)
			else
				attack_until = world.time + 5 SECONDS
			return
		if("follow", "follow me", "come", "come here", "heel", "to me")
			ai_holder.remove_target()
			ai_holder.returns_home = FALSE
			ai_holder.set_follow(summoner)
		if("stay", "hold", "hold position", "guard", "guard here", "stand guard", "stay here", "defend")
			ai_holder.remove_target()
			ai_holder.lose_follow()
			ai_holder.home_turf = loc
			ai_holder.returns_home = TRUE
		else
			return
	last_point = null
	attack_until = 0

/mob/living/simple_animal/hostile/daemon/warp_beak/proc/receive_point(mob/user, mob/living/victim)
	if(!accepts_orders(user) || !can_see(src, user, 7))
		return
	if(attack_until && attack_until >= world.time)
		order_attack(victim)
	else
		last_point = weakref(victim)
		point_until = world.time + 5 SECONDS

/mob/living/simple_animal/hostile/daemon/warp_beak/proc/order_attack(mob/living/victim)
	last_point = null
	attack_until = 0
	if(QDELETED(victim) || victim == src || victim == summoner || victim.stat || !ai_holder.can_see_target(victim))
		return
	ai_holder.remove_target()
	ordered_target = victim
	if(!ai_holder.can_pursue(victim))
		ordered_target = null
		return
	ai_holder.give_target(victim, TRUE)

/datum/ai_holder/simple_animal/melee/daemon/warp_beak
	idle_reactions = FALSE
	threaten = FALSE
	wander = FALSE
	cooperative = FALSE
	violent_breakthrough = FALSE
	destructive = FALSE
	max_home_distance = 0
	follow_distance = 2

/datum/ai_holder/simple_animal/melee/daemon/warp_beak/can_pursue(atom/movable/candidate)
	var/mob/living/simple_animal/hostile/daemon/warp_beak/D = holder
	if(!isliving(candidate) || candidate == D || candidate.z != D.z || !..())
		return FALSE
	if(D.ordered_target)
		return candidate == D.ordered_target
	var/atom/post = returns_home ? home_turf : leader
	if(!post || post.z != D.z)
		return FALSE
	return get_dist(post, candidate) <= 4 && get_dist(post, D) <= 5

/datum/ai_holder/simple_animal/melee/daemon/warp_beak/react_to_attack(atom/movable/attacker)
	if(can_pursue(attacker))
		return ..()
	return FALSE

/datum/ai_holder/simple_animal/melee/daemon/warp_beak/find_target(list/possible_targets, has_targets_list = FALSE)
	if(target && can_attack(target))
		return target
	if(target)
		remove_target()
	return ..()

/datum/ai_holder/simple_animal/melee/daemon/warp_beak/remove_target()
	var/mob/living/simple_animal/hostile/daemon/warp_beak/D = holder
	if(D)
		D.ordered_target = null
	return ..()

/datum/ai_holder/simple_animal/melee/daemon/warp_beak/lose_target()
	remove_target()
	return TRUE

/mob/living/simple_animal/hostile/daemon/plaguebearer
	ai_holder = /datum/ai_holder/simple_animal/melee/daemon/wild/plaguebearer
	skillset = /datum/skillset/creature/daemon/wild/plaguebearer
	name = "plaguebearer"
	desc = "A single horn juts from the brow of this bloated daemon. Its entrails hang loose."
	icon = 'icons/map_project/port/plaguebearers.dmi'
	icon_state = "plaguebearer_horn"
	icon_living = "plaguebearer_horn"
	icon_dead = "plaguebearer_dead"
	maxhealth = 190
	health = 190
	dodgey = 5
	blocky = 10
	natural_weapon = /obj/item/natural_weapon/daemon/plague_claws
	natural_armor = list(
		melee = ARMOR_MELEE_CARAPACE,
		bullet = ARMOR_BALLISTIC_CARAPACE + 2,
		laser = ARMOR_LASER_CARAPACE + 2,
		energy = 40,
		bio = 100,
		rad = 100,
		bomb = 25,
		)

/mob/living/simple_animal/hostile/daemon/plaguebearer/hornless
	desc = "This bloated daemon has a bare brow and a split belly."
	icon_state = "plaguebearer_nohorn"
	icon_living = "plaguebearer_nohorn"

/mob/living/simple_animal/hostile/daemon/plaguebearer/armed
	desc = "A horned daemon with a split belly and a rusty sword clutched in one hand."
	icon_state = "plaguebearer_armed"
	icon_living = "plaguebearer_armed"
	natural_weapon = /obj/item/natural_weapon/daemon/plaguesword
	blocky = 15

/obj/item/natural_weapon/daemon/plaguesword
	name = "rusty sword"
	attack_verb = list("slashed", "stabbed")
	force = 35
	armor_penetration = 7
	attack_cooldown = 2.5 SECONDS

/mob/living/simple_animal/hostile/daemon/zygote
	ai_holder = /datum/ai_holder/simple_animal/melee/daemon/wild/brood
	skillset = /datum/skillset/creature/daemon/wild/zygote
	name = "daemonic zygote"
	desc = "A knot of red flesh hangs above a tangle of trailing cords. Thin, pale ribs show through its skin."
	icon = 'icons/mob/animal2.dmi'
	icon_state = "floater"
	icon_living = "floater"
	icon_dead = "floater2"
	speak_emote = list("gurgles")
	see_in_dark = 5 // Zygotes aren't too bright.
	response_help = "touches"
	response_disarm = "shoves"
	response_harm = "strikes"
	maxhealth = 175
	health = 175
	movement_cooldown = 4
	natural_weapon = /obj/item/natural_weapon/daemon/zygote
	heat_damage_per_tick = 1
	cold_damage_per_tick = 0
	faction = "Demon"
	pass_flags = PASS_FLAG_TABLE | PASS_FLAG_GRILLE // gelatinous
	move_to_delay = 4
	speed = 1
	bleed_colour = "#3e5c06"
	break_stuff_probability = 15
	pry_time = 8 SECONDS
	pry_desc = "squishing"
	say_list = /datum/say_list/daemon/zygote
	maxbodytemp = 2000 // equiv of a hardsuit alm
	dodgey = 5
	blocky = 5
	natural_armor = list(
		melee = ARMOR_MELEE_FLAK,
		bullet = 25,
		laser = ARMOR_LASER_FLAK,
		energy = 30,
		bio = 100,
		rad = 100,
		bomb = 20,
		)

/obj/item/natural_weapon/daemon/zygote
	force = 30
	armor_penetration = 25
	sharp = TRUE
	edge = TRUE
	attack_cooldown = 3 SECONDS
	damtype = DAMAGE_BURN
	attack_verb = list("melted", "scorched")

/datum/say_list/daemon/zygote
	emote_hear = list("gurgles", "makes a wet sucking sound")
	emote_see = list("contracts sharply", "quivers")

/mob/living/simple_animal/hostile/daemon/hulk
	ai_holder = /datum/ai_holder/simple_animal/melee/daemon/hulk
	special_attack_min_range = 1
	special_attack_max_range = 1
	special_attack_cooldown = 15 SECONDS
	special_attack_delay = 1.8 SECONDS
	special_warning = "raises both fists overhead!"
	skillset = /datum/skillset/creature/daemon/wild/hulk
	name = "daemonic hulk"
	desc = "This great slab of flesh drags itself along on its fists. A purple swelling pulses beneath the hide on its back."
	icon = 'icons/mob/animal2.dmi'
	icon_state = "oormat"
	icon_living = "oormat"
	icon_dead = "oormat2"
	speak_emote = list("rumbles")
	see_in_dark = 7
	response_help = "touches"
	response_disarm = "slams"
	response_harm = "strikes"
	maxhealth = 550
	health = 550
	movement_cooldown = 6 // he fat
	natural_weapon = /obj/item/natural_weapon/daemon/hulk
	heat_damage_per_tick = 2
	cold_damage_per_tick = 0
	faction = "Demon"
	pass_flags = 0
	move_to_delay = 3
	speed = 2
	bleed_colour = "#3f2b06"
	break_stuff_probability = 25
	pry_time = 2 SECONDS
	pry_desc = "tearing"
	say_list = /datum/say_list/daemon/hulk
	maxbodytemp = 1000
	dodgey = 0
	blocky = 5
	natural_armor = list(
		melee = ARMOR_MELEE_CARAPACE + 2,
		bullet = ARMOR_BALLISTIC_POWER_ARMOUR + 1,
		laser = ARMOR_LASER_POWER_ARMOUR,
		energy = 40,
		bio = 100,
		rad = 100,
		bomb = 25,
		)

/obj/item/natural_weapon/daemon/hulk
	swing_sound = "blunt_huge_swing"
	force = 55
	armor_penetration = 8
	sharp = FALSE
	edge = FALSE
	attack_cooldown = 2.5 SECONDS
	attack_verb = list("crushed", "ripped")

/datum/say_list/daemon/hulk
	emote_hear = list("roars", "retches")
	emote_see = list("shifts its weight onto one fist")
	emotesee_sound = 'sound/effects/quotes/cults/demon/demon_spawn_alert.ogg'

/mob/living/simple_animal/hostile/daemon/champion
	special_attack_min_range = 1
	special_attack_max_range = 1
	special_attack_cooldown = 12 SECONDS
	special_attack_delay = 1 SECONDS
	special_warning = "draws its blade back for a wide cut!"
	skillset = /datum/skillset/creature/daemon/wild/champion
	name = "daemonic champion"
	desc = "A horned daemon with a hide the colour of dried blood. The edge of its sword glows orange."
	icon = 'icons/mob/animal2.dmi'
	icon_state = "khorne_daemon"
	icon_living = "khorne_daemon"
	icon_dead = "khorne_daemon_dead_anim"
	speak_emote = list("snarls")
	see_in_dark = 7
	response_help = "touches"
	response_disarm = "slams"
	response_harm = "strikes"
	maxhealth = 350
	health = 350
	movement_cooldown = 2
	natural_weapon = /obj/item/natural_weapon/daemon/champion
	heat_damage_per_tick = 2
	cold_damage_per_tick = 0
	faction = "Demon"
	pass_flags = 0
	move_to_delay = 3
	speed = 4 // Fast as fuk
	bleed_colour = "#3f2b06"
	break_stuff_probability = 10
	pry_time = 2 SECONDS
	pry_desc = "tearing"
	say_list = /datum/say_list/daemon/champion
	maxbodytemp = 1200
	dodgey = 20
	blocky = 20
	natural_armor = list(
		melee = ARMOR_MELEE_CARAPACE,
		bullet = ARMOR_BALLISTIC_CARAPACE+2,
		laser = ARMOR_LASER_CARAPACE+2,
		energy = 40,
		bio = 100,
		rad = 100,
		bomb = 25,
		)
	ai_holder = /datum/ai_holder/simple_animal/melee/champion/daemon

/datum/ai_holder/simple_animal/melee/champion/daemon
	aggression_range = 7
	threaten_delay = 0.6 SECONDS

/datum/ai_holder/simple_animal/melee/champion
	violent_breakthrough = TRUE // smashes objects in the way
	speak_chance = 5
	base_wander_delay = 2
	returns_home = FALSE // Do they go home
	max_home_distance = 10 // This is the cap for BYOND. 14
	destructive = TRUE
	intelligence_level = AI_SMART
	pursue_warning = TRUE

/obj/item/natural_weapon/daemon/champion
	swing_sound = "bladed_large_swing"
	force = 38
	armor_penetration = 7
	sharp = TRUE
	edge = TRUE
	attack_cooldown = 1.5 SECONDS
	attack_verb = list("torn", "slashed")

/datum/say_list/daemon/champion
	emote_hear = list("roars", "bellows")
	emote_see = list("tightens its grip on the sword")

/mob/living/simple_animal/hostile/daemon/zygote/worm
	name = "daemonic worm"
	desc = "A thick, segmented grub. The soft folds beneath its head glisten with a caustic slime."
	icon_state = "loge"
	icon_living = "loge"
	icon_dead = "loge2"
	see_in_dark = 6
	maxhealth = 180
	health = 180
	movement_cooldown = 4
	move_to_delay = 3
	speed = 4
	bleed_colour = "#2f4b4b"
	dodgey = 5
	blocky = 0
	pass_flags = PASS_FLAG_TABLE
	skillset = /datum/skillset/creature/daemon/wild/zygote/worm
	natural_weapon = /obj/item/natural_weapon/daemon/zygote/worm
	natural_armor = list(
		melee = 6,
		bullet = 18,
		laser = 20,
		energy = 25,
		bio = 100,
		rad = 100,
		bomb = 20,
		)

/mob/living/simple_animal/hostile/daemon/large
	ai_holder = /datum/ai_holder/simple_animal/melee/daemon/beast
	special_attack_min_range = 2
	special_attack_max_range = 5
	special_attack_cooldown = 14 SECONDS
	special_attack_delay = 1.2 SECONDS
	special_warning = "crouches low and growls!"
	skillset = /datum/skillset/creature/daemon/wild/large
	name = "daemonic beast"
	desc = "A heavy, four-legged beast with a mane of black spines. Several pairs of eyes glow beneath the spines."
	icon = 'icons/mob/Demon.dmi'
	icon_state = "goliath"
	icon_living = "goliath"
	icon_dead = "goliath_dead"
	see_in_dark = 7
	maxhealth = 280
	health = 280
	movement_cooldown = 4
	move_to_delay = 2
	speed = 3
	bleed_colour = "#4b3c2f"
	dodgey = 10
	blocky = 5
	pass_flags = 0
	natural_weapon = /obj/item/natural_weapon/daemon/beast
	natural_armor = list(
		melee = ARMOR_MELEE_FLAK,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK,
		energy = 30,
		bio = 100,
		rad = 100,
		bomb = 25,
		)

/obj/item/natural_weapon/daemon/beast/pounce
	force = 25
	armor_penetration = 5

/obj/item/natural_weapon/daemon/hulk/smash
	force = 75
	armor_penetration = 10

/obj/item/natural_weapon/daemon/champion/cleave
	force = 55
	armor_penetration = 8

/mob/living/simple_animal/hostile/daemon/should_special_attack(atom/A)
	return isliving(A) && isturf(A.loc) && A.z == z && !IIsAlly(A) && a_intent != I_HELP && !throwing

/mob/living/simple_animal/hostile/daemon/special_aim_valid(atom/A, turf/aim)
	return aim.z == z && can_special_attack(aim) && should_special_attack(A)

/mob/living/simple_animal/hostile/daemon/proc/strike_tile(turf/site, obj/item/weapon, scale = 1, zone = BP_CHEST)
	if(!site || site.density || !site.Adjacent(src))
		return
	for(var/mob/living/victim in site)
		if(victim == src || victim.stat == DEAD || IIsAlly(victim) || !victim.Adjacent(src))
			continue
		var/power = weapon.melee_force() * get_melee_size_damage_multiplier() * scale
		if(ishuman(victim))
			var/mob/living/carbon/human/H = victim
			if(H.check_shields(power, weapon, src, zone))
				return
		if(victim.evade_hazard(src))
			return
		var/list/impact = list()
		victim.hit_with_weapon(weapon, src, power, zone, impact)
		if(impact["dealt"] && !QDELETED(victim) && victim.stat != DEAD)
			return victim
		return

/mob/living/simple_animal/hostile/daemon/hulk/do_special_attack(atom/A, turf/aim)
	var/obj/item/natural_weapon/daemon/hulk/smash/fist = new(src)
	creature_strike(aim, fist, "blunt")
	var/mob/living/victim = strike_tile(aim, fist)
	victim?.lose_poise(20)
	for(var/direction in GLOB.cardinal)
		var/turf/side = get_step(aim, direction)
		if(side && side != loc && side.Adjacent(aim))
			strike_tile(side, fist, 0.4)
	qdel(fist)
	ai_holder?.set_busy_delay(2 SECONDS)
	return TRUE

/mob/living/simple_animal/hostile/daemon/champion/do_special_attack(atom/A, turf/aim)
	var/obj/item/natural_weapon/daemon/champion/cleave/blade = new(src)
	var/direction = get_dir(src, aim)
	creature_strike(aim, blade, "cut")
	strike_tile(aim, blade)
	strike_tile(get_step(src, turn(direction, 45)), blade)
	strike_tile(get_step(src, turn(direction, -45)), blade)
	qdel(blade)
	ai_holder?.set_busy_delay(1 SECOND)
	return TRUE

/mob/living/simple_animal/hostile/daemon/proc/pounce(turf/aim, obj/item/weapon, zone)
	var/serial = poise_break_serial
	playsound(src, 'sound/weapons/spiderlunge.ogg', 60, TRUE)
	animate(src, pixel_z = 12, time = 2, easing = SINE_EASING | EASE_IN)
	animate(pixel_z = default_pixel_z, time = 2, easing = SINE_EASING | EASE_OUT)
	for(var/i in 1 to special_attack_max_range - 1)
		if(get_dist(src, aim) <= 1)
			break
		var/direction = get_dir(src, aim)
		var/turf/next = get_step(src, direction)
		if(!next || next.density || !next.Adjacent(src) || !Move(next, direction))
			break
		sleep(1)
		if(QDELETED(src) || loc != next || stat || throwing || serial != poise_break_serial || incapacitated())
			return
	creature_strike(aim, weapon)
	return strike_tile(aim, weapon, 1, zone)

/mob/living/simple_animal/hostile/daemon/large/do_special_attack(atom/A, turf/aim)
	set_AI_busy(TRUE)
	var/obj/item/natural_weapon/daemon/beast/pounce/claws = new(src)
	var/mob/living/victim = pounce(aim, claws, BP_CHEST)
	qdel(claws)
	if(QDELETED(src))
		return FALSE
	if(victim && !victim.lying && !victim.attribute_check(SKILL_STRENGTH, skill_roll() + attribute_roll_modifier(get_attribute(SKILL_STRENGTH))))
		victim.Weaken(1)
	ai_holder?.set_busy_delay(1.5 SECONDS)
	return TRUE

/mob/living/simple_animal/hostile/daemon/headcrab/do_special_attack(atom/A, turf/aim)
	set_AI_busy(TRUE)
	var/mob/living/victim = pounce(aim, get_natural_weapon(), BP_HEAD)
	if(!QDELETED(src) && ishuman(victim))
		after_pounce(victim)
	if(!QDELETED(src))
		ai_holder?.set_busy_delay(1 SECOND)
	return TRUE

/mob/living/simple_animal/hostile/daemon/headcrab/proc/after_pounce(mob/living/carbon/human/victim)
	return

/mob/living/simple_animal/hostile/daemon/headcrab/infestor/proc/can_feed(mob/living/carbon/human/victim)
	return !QDELETED(victim) && victim.Adjacent(src) && viable_host(victim)

/mob/living/simple_animal/hostile/daemon/headcrab/infestor/proc/viable_host(mob/living/carbon/human/victim)
	return victim.stat != DEAD && !IIsAlly(victim) && !victim.HasTrait(/singleton/trait/daemon_host) && !victim.is_zombie() && !victim.isSynthetic() && !victim.is_species(SPECIES_DIONA) && (victim.species.name in GLOB.zombie_species) && victim.can_inject(null, BP_HEAD) == CAN_INJECT

/obj/temp_visual/infestor_tendrils
	icon = 'icons/map_project/port/infestation.dmi'
	icon_state = "feeding"
	pixel_x = -32
	pixel_y = -32
	duration = 6 SECONDS

/mob/living/simple_animal/hostile/daemon/headcrab/infestor/proc/maintains_grip(mob/living/carbon/human/victim, serial, start_health)
	return !stat && health >= start_health && serial == poise_break_serial && victim.stat != DEAD

/mob/living/simple_animal/hostile/daemon/headcrab/infestor/after_pounce(mob/living/carbon/human/victim)
	if(!can_feed(victim) || victim.do_unique_target_user || !isturf(victim.loc))
		return
	var/obj/temp_visual/infestor_tendrils/grip = new(victim.loc, get_dir(victim, src))
	if(victim.lying)
		grip.icon_state = "prone"
	flick(grip.icon_state, grip)
	visible_message(SPAN_DANGER("\The [src] hooks its tendrils around \the [victim]'s head!"))
	to_chat(victim, SPAN_DANGER("You feel the hooks catch in your scalp. Pull away!"))
	var/datum/callback/check = new(src, PROC_REF(maintains_grip), victim, poise_break_serial, health)
	var/interrupted = do_after_detailed(src, 5 SECONDS, victim, DO_PUBLIC_UNIQUE, continue_check = check)
	qdel(grip)
	if(QDELETED(src) || QDELETED(victim))
		return
	if(interrupted || !can_feed(victim))
		to_chat(victim, SPAN_NOTICE("The tendrils come loose."))
		return
	if(!isturf(victim.loc))
		return
	var/turf/site = victim.loc
	victim.death()
	if(QDELETED(victim) || victim.stat != DEAD || victim.loc != site)
		return
	victim.buckled?.unbuckle_mob()
	victim.stop_pulling()
	victim.release_puller()
	for(var/obj/item/grab/G in victim.grabbed_by)
		qdel(G)
	var/mob/living/simple_animal/hostile/infested/host = new(site)
	host.take_body(victim)
	host.visible_message(SPAN_DANGER("Blood runs down [victim]'s face. The body jerks upright!"))
	playsound(site, 'sound/effects/splat.ogg', 30, TRUE)
	host.creature_call()
	admin_attack_log(src, victim, "Infested their victim.", "Was infested.", "infested")

/mob/living/simple_animal/hostile/infested
	name = "infested body"
	desc = "Blood streams from the scalp into the eyes and mouth. The fingers twitch and clutch at the air."
	icon = 'icons/mob/human.dmi'
	icon_state = "body_m_s"
	faction = "Demon"
	ai_holder = /datum/ai_holder/simple_animal/melee/infested
	skillset = /datum/skillset/combat_animal/undead
	natural_weapon = /obj/item/natural_weapon/claws
	attack_sound = 'sound/voice/creatures/spider.ogg'
	maxhealth = 100
	health = 100
	break_stuff_probability = 0
	destroy_surroundings = FALSE
	var/mob/living/carbon/human/body
	var/obj/stop/infested_grip/grip

/datum/ai_holder/simple_animal/melee/infested
	violent_breakthrough = FALSE
	can_breakthrough = FALSE
	aggression_range = 7
	pursue_warning = TRUE
	mauling = TRUE
	cooperative = FALSE

/datum/ai_holder/simple_animal/melee/infested/can_pursue(atom/movable/target)
	var/mob/living/L = target
	if(!istype(L) || (L.stat == UNCONSCIOUS && holder.IIsAlly(L)))
		return FALSE
	return ..()

/mob/living/simple_animal/hostile/infested/IIsAlly(mob/living/L)
	if(!istype(L))
		return FALSE
	return ..() || istype(L, /mob/living/simple_animal/hostile/daemon) || istype(L, /mob/living/simple_animal/familiar/horror) || istype(L, /mob/living/simple_animal/borer) || (ishuman(L) && L.HasTrait(/singleton/trait/daemon_host))

/mob/living/simple_animal/hostile/infested/proc/take_body(mob/living/carbon/human/H)
	body = H
	H.forceMove(src)
	name = "infested [H.name]"
	dir = H.dir
	icon = H.stand_icon
	icon_state = ""
	icon_living = ""
	var/list/layers = list()
	for(var/entry in H.overlays_standing)
		var/list/parts = islist(entry) ? entry : list(entry)
		for(var/image/I in parts)
			var/image/copy = image(null)
			copy.appearance = I.appearance
			copy.transform = null
			layers += copy
	var/obj/item/organ/external/head/head = H.organs_by_name[BP_HEAD]
	if(istype(head) && !head.is_stump())
		var/image/eyes = head.get_eye_overlay()
		if(eyes)
			layers += eyes
	layers += overlay_image('icons/mob/human_races/species/human/blood_mask.dmi', "maskblood", "#ac1010", RESET_COLOR, layer = FLOAT_LAYER)
	AddOverlays(layers)
	var/list/scale = H.get_scale()
	transform = matrix().Update(scale_x = scale[1], scale_y = scale[2], offset_y = 16 * (scale[2] - 1))

/mob/living/simple_animal/hostile/infested/Life()
	if(QDELETED(body) || body.loc != src || body.stat != DEAD)
		qdel(src)
		return
	return ..()

/mob/living/simple_animal/hostile/infested/death(gibbed, deathmessage, show_dead_message)
	. = ..()
	if(stat == DEAD && !QDELETED(src))
		qdel(src)

/mob/living/simple_animal/hostile/infested/Destroy()
	QDEL_NULL(grip)
	if(!QDELETED(body) && body.loc == src)
		body.forceMove(get_turf(src))
	body = null
	return ..()

/mob/living/simple_animal/hostile/infested/do_attack(atom/A, turf/T)
	if(!isliving(A) || IIsAlly(A))
		return FALSE
	return ..()

/mob/living/simple_animal/hostile/infested/apply_melee_effects(mob/living/prey)
	if(grip || prey.stat == DEAD || prey.anchored || prey.buckled || !isturf(prey.loc) || !Adjacent(prey) || IIsAlly(prey))
		return
	for(var/obj/stop/S in prey.loc)
		if(S.victim == prey)
			return
	if(prey.evade_grapple(src))
		return
	grip = new(prey.loc)
	grip.host = src
	grip.victim = prey
	GLOB.moved_event.register(src, grip, /obj/stop/infested_grip/proc/release_grip)
	GLOB.moved_event.register(prey, grip, /obj/stop/infested_grip/proc/release_grip)
	GLOB.death_event.register(prey, grip, /obj/stop/infested_grip/proc/release_grip)
	GLOB.destroyed_event.register(prey, grip, /obj/stop/infested_grip/proc/release_grip)
	QDEL_IN(grip, 3 SECONDS)
	prey.visible_message(SPAN_DANGER("\The [src] grabs \the [prey]!"), SPAN_WARNING("\The [src] grabs you! Resist to break free."))

/obj/stop/infested_grip
	name = "clutching fingers"
	icon = null
	mouse_opacity = 0
	anchored = TRUE
	var/mob/living/simple_animal/hostile/infested/host

/obj/stop/infested_grip/proc/release_grip()
	qdel(src)

/obj/stop/infested_grip/Destroy()
	GLOB.moved_event.unregister(host, src)
	GLOB.moved_event.unregister(victim, src)
	GLOB.death_event.unregister(victim, src)
	GLOB.destroyed_event.unregister(victim, src)
	host.grip = null
	host = null
	victim = null
	return ..()

/mob/living/simple_animal/hostile/daemon/minion
	ai_holder = /datum/ai_holder/simple_animal/melee/daemon/wild/minion
	say_list = /datum/say_list/daemon/minion
	speak_emote = list("snickers")
	skillset = /datum/skillset/creature/daemon/wild/minion
	name = "daemonic minion"
	desc = "A squat, yellow-skinned daemon with a single staring eye. Its black claws nearly touch the ground."
	icon = 'icons/mob/Demon.dmi'
	icon_state = "minion_1"
	icon_living = "minion_1"
	icon_dead = "minion_dead"
	see_in_dark = 8
	maxhealth = 90
	health = 90
	movement_cooldown = 3
	move_to_delay = 2
	speed = 2.5
	bleed_colour = "#dfe764"
	dodgey = 20
	blocky = 0
	pass_flags = 0
	natural_weapon = /obj/item/natural_weapon/daemon/minion
	natural_armor = list(
		melee = 5,
		bullet = 15,
		laser = 15,
		energy = 20,
		bio = 100,
		rad = 100,
		bomb = 25,
		)

/mob/living/simple_animal/hostile/daemon/headcrab
	ai_holder = /datum/ai_holder/simple_animal/melee/daemon/wild/ambush
	say_list = /datum/say_list/daemon/headcrab
	speak_emote = list("hisses")
	default_pixel_x = -16
	pixel_x = -16
	special_attack_min_range = 2
	special_attack_max_range = 4
	special_attack_cooldown = 10 SECONDS
	special_attack_delay = 0.8 SECONDS
	special_warning = "draws its legs beneath it!"
	skillset = /datum/skillset/creature/daemon/wild/headcrab
	name = "daemonic parasite"
	desc = "A severed head scuttles along on the strands of muscle trailing from its neck."
	icon = 'icons/map_project/port/components_large.dmi'
	icon_state = "head"
	icon_living = "head"
	icon_dead = "head_dead_2"
	see_in_dark = 8
	maxhealth = 45
	health = 45
	movement_cooldown = 3
	move_to_delay = 2
	speed = 2.5
	dodgey = 25
	blocky = 0
	pass_flags = PASS_FLAG_TABLE
	natural_weapon = /obj/item/natural_weapon/daemon/infestor
	natural_armor = list(
		melee = 2,
		bullet = 8,
		laser = 8,
		energy = 10,
		bio = 100,
		rad = 100,
		bomb = 15,
		)

/obj/item/natural_weapon/daemon/infestor
	force = 15
	armor_penetration = 3
	sharp = TRUE
	edge = TRUE
	attack_cooldown = 2 SECONDS
	attack_verb = list("mauled", "bitten")

/mob/living/simple_animal/hostile/daemon/headcrab/infestor
	ai_holder = /datum/ai_holder/simple_animal/melee/daemon/wild/ambush/infestor
	default_pixel_x = -8
	pixel_x = -8
	special_attack_min_range = 2
	special_attack_max_range = 4
	special_attack_cooldown = 15 SECONDS
	special_attack_delay = 1.2 SECONDS
	special_warning = "spreads its tendrils and crouches!"
	skillset = /datum/skillset/creature/daemon/wild/headcrab/infestor
	name = "daemonic infestor"
	desc = "A split ribcage crawls on hooked limbs. A pair of thin red tendrils probe the air above it."
	icon = 'icons/map_project/port/components_large.dmi'
	icon_state = "example"
	icon_living = "example"
	icon_dead = "infestor_dead"
	see_in_dark = 8
	maxhealth = 140
	health = 140
	movement_cooldown = 3
	move_to_delay = 2
	speed = 3
	dodgey = 10
	blocky = 5
	pass_flags = null
	natural_weapon = /obj/item/natural_weapon/daemon/mother
	natural_armor = list(
		melee = 7,
		bullet = 20,
		laser = 20,
		energy = 25,
		bio = 100,
		rad = 100,
		bomb = 15,
		)

/obj/item/natural_weapon/daemon/claws
	force = 32
	armor_penetration = 6

/obj/item/natural_weapon/daemon/plague_claws
	force = 30
	armor_penetration = 5
	attack_cooldown = 2.5 SECONDS

/obj/item/natural_weapon/daemon/zygote/worm
	force = 25
	armor_penetration = 20
	attack_cooldown = 3 SECONDS

/obj/item/natural_weapon/daemon/beast
	swing_sound = "bladed_large_swing"
	force = 36
	armor_penetration = 7

/obj/item/natural_weapon/daemon/minion
	force = 22
	armor_penetration = 4

/obj/item/natural_weapon/daemon/mother
	force = 28
	armor_penetration = 5

/mob/living/simple_animal/hostile/daemon/summoned
	ai_holder = /datum/ai_holder/simple_animal/melee/daemon
	skillset = /datum/skillset/creature/daemon
	natural_weapon = /obj/item/natural_weapon/daemon

/mob/living/simple_animal/hostile/daemon/hulk/summoned
	ai_holder = /datum/ai_holder/simple_animal/melee/daemon
	special_attack_min_range = null
	special_attack_max_range = null
	skillset = /datum/skillset/creature/daemon/hulk
	natural_weapon = /obj/item/natural_weapon/daemon/hulk/summoned
	health = 700
	maxhealth = 700
	dodgey = 2
	natural_armor = list(
		melee = ARMOR_MELEE_CARAPACE,
		bullet = ARMOR_BALLISTIC_CARAPACE + 2,
		laser = ARMOR_LASER_CARAPACE + 2,
		energy = 40,
		bio = 100,
		rad = 100,
		bomb = 25,
		)

/obj/item/natural_weapon/daemon/hulk/summoned
	sharp = TRUE
	edge = TRUE
	attack_cooldown = 2 SECONDS

/mob/living/simple_animal/hostile/daemon/zygote/worm/summoned
	ai_holder = /datum/ai_holder/simple_animal/melee/daemon
	skillset = /datum/skillset/creature/daemon/zygote
	natural_weapon = /obj/item/natural_weapon/daemon/zygote/summoned
	health = 255
	maxhealth = 255
	dodgey = 20
	blocky = 10
	natural_armor = list(
		melee = 13,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_POWER_ARMOUR,
		energy = 40,
		bio = 100,
		rad = 100,
		bomb = 20,
		)

/obj/item/natural_weapon/daemon/zygote/summoned
	force = 35
	armor_penetration = 33

/mob/living/simple_animal/hostile/shadow
	ai_holder = /datum/ai_holder/simple_animal/melee/daemon/wild/shadow
	name = "warping shadow"
	desc = "What used to be human once has been turned into some sort of warping abomination, you cannot even tell if it's looking at you or preparing to attack."
	icon = 'icons/map_project/creatures.dmi'
	icon_state = "shadow"
	icon_living = "shadow"
	icon_dead = "shadow_dead"
	skillset = /datum/skillset/creature/daemon/wild/shadow
	faction = "Demon"
	maxhealth = 130
	health = 130
	see_in_dark = 8
	movement_cooldown = 2
	speed = 1
	dodgey = 25
	blocky = 0
	natural_weapon = /obj/item/natural_weapon/claws
	can_bleed = FALSE
	min_gas = null
	max_gas = null
	minbodytemp = 0
	meat_type = null

/mob/living/simple_animal/hostile/shadow/subject_22
	desc = "Increased use of Obscura alongside other chemicals turned the heretical pilgrim into this, further study required once hostility lowers to an acceptable level."

/*



/mob/living/simple_animal/hostile/flesh/stalker
	name = "Lurker"
	desc = "A young hunter-killer bioform xenos with a carapace-like armor structure over it's body, it seems to be a broodling."
	icon = 'icons/map_project/port/components_large.dmi'
	speak_chance = 0
	icon_state = "liz1"
	icon_living = "liz1"
	icon_dead = "bodylying"
	health = 315
	maxhealth = 315
	melee_damage_lower = 25
	melee_damage_upper = 40
	attacktext = "bites"
	attack_sound = 'sound/weapons/bite.ogg'
	speed = 1.5
	faction = "Demon"

/mob/living/simple_animal/hostile/flesh/stalker2
	name = "Lurker"
	desc = "An old hunter-killer bioform xenos with a carapace-like armor structure over it's body."
	icon = 'icons/map_project/port/components_large.dmi'
	speak_chance = 0
	icon_state = "liz2"
	icon_living = "liz2"
	icon_dead = "torso_lying1"
	health = 365
	maxhealth = 365
	melee_damage_lower = 30
	melee_damage_upper = 45
	attacktext = "bites"
	attack_sound = 'sound/weapons/bite.ogg'
	speed = 1.5
	faction = "Demon"

/mob/living/simple_animal/hostile/flesh/abomination/tzee
	name = "Abomination"
	desc = "A disgusting flesh creature formed out of flesh vines that have occupied a human corpse..."
	icon = 'icons/map_project/port/components_large.dmi'
	speak_chance = 0
	icon_state = "preview"
	icon_living = "preview"
	icon_dead = "torso_lying_2"
	health = 225
	maxhealth = 225
	melee_damage_lower = 19
	melee_damage_upper = 29
	attacktext = "bites"
	attack_sound = 'sound/weapons/bite.ogg'
	speed = 1.7
	faction = "Chaos"

/mob/living/simple_animal/hostile/flesh/abomination/tzee/Initialize()
	. =..()
	if(prob(40))
		explosion(src.loc, -1, 2, 3, 4)
	else
		return


/mob/living/simple_animal/hostile/flesh/abomination
	name = "Abomination"
	desc = "A disgusting flesh creature formed out of flesh vines that have occupied a human corpse..."
	icon = 'icons/map_project/port/components_large.dmi'
	speak_chance = 0
	icon_state = "preview"
	icon_living = "preview"
	icon_dead = "torso_lying_2"
	health = 315
	maxhealth = 315
	melee_damage_lower = 19
	melee_damage_upper = 29
	attacktext = "bites"
	attack_sound = 'sound/weapons/bite.ogg'
	speed = 1.7
	faction = "Demon"

/mob/living/simple_animal/hostile/flesh/advanced
	name = "Guardian"
	desc = "A disgusting flesh creature formed out of many corpses  sewn together with living flesh vines..."
	icon = 'icons/map_project/port/components_large.dmi'
	icon_state = "brute-d"
	icon_living = "brute-d"
	icon_dead = "brute-d-dead"
	maxhealth = 1201
	health = 1201
	universal_speak = 1
	speak_emote = list("harks")
	emote_hear = list("growls")
	response_help  = "gnashes"
	response_disarm = "shoves"
	response_harm   = "mauls"
	melee_damage_lower = 45 // This only effects if controlled by a player.
	melee_damage_upper = 75
	attacktext = "claws"
	maxbodytemp = 1000
	see_in_dark = 8
	wander = 1
	turns_per_move = 25

	speed = 1.6 // Higher number means slower.

	min_gas = null
	max_gas = null
	minbodytemp = 0
	faction = "Demon"



/mob/living/simple_animal/hostile/smalldemon/plague
	name = "Plague Zombie"
	real_name = "Plague Zombie"
	desc = "This shambling cadaver scatters toward you."
	faction = "Chaos"
	icon = 'icons/mob/Demon.dmi'
	icon_state = "plague"
	icon_living = "plague"
	icon_dead = "plague_dead"
	maxhealth = 500
	health = 500
	speak_emote = list("harks")
	emote_hear = list("growls")
	response_help  = "gnashes"
	response_disarm = "shoves"
	response_harm   = "mauls"
	attacktext = "bites"
	faction = "Chaos"
	see_in_dark = 6

	speed = 1.6

/mob/living/simple_animal/hostile/undead
	name = "Reanimated Corpse"
	desc = "A reanimated corpse, despite the major injuries it still seems alive and craving for flesh."
	icon = 'icons/map_project/creatures.dmi'
	icon_state = "zombie"
	icon_living = "zombie"
	icon_dead = "zombie_dead"
	speak_chance = 0
	turns_per_move = 25
	response_help = "passes through"
	response_disarm = "shoves"
	response_harm = "hits"
	speed = 1.5
	maxhealth = 285
	health = 285
	faction = "Demon"

	harm_intent_damage = 30
	melee_damage_lower = 35
	melee_damage_upper = 35
	attacktext = "bites"
	attack_sound = 'sound/hallucinations/growl1.ogg'


/mob/living/simple_animal/hostile/undead/subject_11 // Xeno Research Area
	desc = "Subject was brought to Elipharius for further examination, was afflicted with some pathogen which allowed reanimation even though necrotic decay was set, possible work of heretical bio weapon. Test Subject only craves for flesh."

/mob/living/simple_animal/hostile/mold
	name = "Glowing Humanoid"
	desc = "An strange humanoid that seems entirely made out of some plant organism. One thing is for sure, it does not seem friendly."
	icon = 'icons/map_project/creatures.dmi'
	speak_chance = 0
	icon_state = "spookyxenos"
	icon_living = "spookyxenos"
	icon_dead = "spookyxenos"
	health = 350
	maxhealth = 350
	melee_damage_lower = 35
	melee_damage_upper = 45
	attacktext = "chomped"
	attack_sound = 'sound/weapons/bite.ogg'
	speed = 1.7

/mob/living/simple_animal/hostile/mold/subject_08 // Xeno Research Area
	desc = "Subject was found on the lower levels of Elipharius, possibly an human being before it was assimilated by some plant organism and turned into this, the area it was located contained several organism like the subject here."

/mob/living/simple_animal/hostile/broken_servitor
	name = "Malfunctioning Servitor"
	desc = "An once operational servitor for the Mechanicus, whatever happened to it now turned it hostile to anyone.."
	icon = 'icons/map_project/creatures.dmi'
	speak_chance = 0
	icon_state = "tombs3"
	icon_living = "tombs3"
	icon_dead = "tombs3"
	health = 444
	maxhealth = 500
	melee_damage_lower = 35
	melee_damage_upper = 45
	attacktext = "chomped"
	attack_sound = 'sound/weapons/bladeslice.ogg'
	speed = 1.8

/mob/living/simple_animal/hostile/broken_servitor/death()
	..(null, "blows apart!")
	new /obj/effect/decal/cleanable/blood/gibs/robot(src.loc)
	var/datum/effect/effect/system/spark_spread/s = new /datum/effect/effect/system/spark_spread
	s.set_up(3, 1, src)
	s.start()
	qdel(src)
	return

/mob/living/simple_animal/hostile/broken_servitor/subject_03 // Xeno Research Area, also a hint to Archangel
	desc = "Servitor was brought from the now abandoned and derelict Archangel Outpost, it appears his programming has been damaged during the expedition it was last tasked to do, any attempts to recover the information it has stored of the Archangel Outpost has been halted due increased hostilities."

/mob/living/simple_animal/hostile/eldar
	name = "Eldar"
	desc = "An Eldar that has seemingly been trapped here, seems that it wont be leaving any time soon."
	icon = 'icons/map_project/creatures.dmi'
	speak_chance = 0
	icon_state = "dire_avenger"
	icon_living = "dire_avenger"
	icon_dead = "dire_avenger" // Gotta add it dies horribly by gibbing due the lack of dead icon state
	health = 350
	maxhealth = 350
	melee_damage_lower = 25
	melee_damage_upper = 45
	attacktext = "pierces"
	attack_sound = 'sound/weapons/bladeslice.ogg'
	speed = 1.2


*/
