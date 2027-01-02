/datum/species/chimera
	name = SPECIES_CHIMERA
	name_plural = "Chimeras"
	death_sound = 'sound/voice/cm13/predalien_death.ogg'
	default_emotes = list(/singleton/emote/audible/bug_hiss/chimera, /singleton/emote/audible/growl/chimera, /singleton/emote/audible/roar/chimera)
	description = "A many-limbed ambush predator. Its tentacles work ship controls and its throat can reproduce the voices of its prey."
	spawn_flags = SPECIES_IS_RESTRICTED | SPECIES_NO_FBP_CONSTRUCTION | SPECIES_NO_FBP_CHARGEN
	species_flags = SPECIES_FLAG_NO_SCAN | SPECIES_FLAG_NO_EMBED | SPECIES_FLAG_NO_MINOR_CUT
	appearance_flags = 0
	pixel_offset_x = -12
	icon_width = 56
	icon_height = 52
	hud_type = /datum/hud_data/chimera
	fixed_skillset = /datum/skillset/chimera
	bonus_languages = list(LANGUAGE_LOW_GOTHIC)
	mob_size = MOB_HUGE
	strength = STR_VHIGH
	grapple_rank = 4
	grapple_modifiers = list("strength" = 1.5, "resistance" = 1.4)
	total_health = 340
	trauma_survival = 120 SECONDS
	arrest_survival = 75 SECONDS
	exsanguination_survival = 45 SECONDS
	hunger_factor = DEFAULT_HUNGER_FACTOR * 4
	blood_volume = 1250
	blood_color = "#622733"
	skin_material = MATERIAL_SKIN_CHITIN
	brute_mod = 0.52
	burn_mod = 1
	stun_mod = 0.45
	weaken_mod = 0.45
	toxins_mod = 0.4
	slowdown = -0.8
	darksight_range = 7
	projectile_evasion = 0.7
	unarmed_types = list(/datum/unarmed_attack/claws/strong/chimera)
	natural_armour_values = list(
		melee = ARMOR_MELEE_CARAPACE - 1,
		bullet = ARMOR_BALLISTIC_CARAPACE - 1,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_TEN,
		bio = ARMOR_BIO_SMALL,
		rad = ARMOR_RAD_SMALL
	)
	override_limb_types = list(BP_HEAD = /obj/item/organ/external/head/chimera)
	override_organ_types = list(
		BP_HEART = /obj/item/organ/internal/heart/chimera,
		BP_SECONDARY_HEART = /obj/item/organ/internal/heart/chimera/backup,
		BP_BRAIN = /obj/item/organ/internal/brain/chimera,
		"reserve_brain" = /obj/item/organ/internal/brain/chimera/backup,
		BP_EYES = /obj/item/organ/internal/eyes/chimera,
		"reserve_eyes" = /obj/item/organ/internal/eyes/chimera/backup,
		BP_LUNGS = /obj/item/organ/internal/lungs/chimera,
		"reserve_lungs" = /obj/item/organ/internal/lungs/chimera/backup,
		BP_STOMACH = /obj/item/organ/internal/stomach/chimera,
		"reserve_stomach" = /obj/item/organ/internal/stomach/chimera/backup,
		BP_KIDNEYS = /obj/item/organ/internal/kidneys/chimera,
		"reserve_kidneys" = /obj/item/organ/internal/kidneys/chimera/backup,
		BP_LIVER = /obj/item/organ/internal/liver/chimera,
		"reserve_liver" = /obj/item/organ/internal/liver/chimera/backup,
		BP_APPENDIX = /obj/item/organ/internal/appendix/chimera,
		"reserve_appendix" = /obj/item/organ/internal/appendix/chimera/backup
	)

/datum/skillset/chimera
	skills_transferable = FALSE
	default_value = SKILL_TRAINED
	fixed_scores = list(
		SKILL_STRENGTH = 32,
		SKILL_COMBAT = 26,
		SKILL_VIGOR = 32,
		SKILL_DEXTERITY = 16
	)
	skill_list = list(
		SKILL_GUNS = SKILL_BASIC,
		SKILL_WILLPOWER = SKILL_TRAINED + 0.5
	)

/obj/item/organ/external/head/chimera
	max_damage = 150
	can_intake_reagents = FALSE

/obj/item/organ/internal/heart/chimera
	name = "Chimera heart"
	can_be_printed = FALSE

/obj/item/organ/internal/heart/chimera/backup
	name = "backup Chimera heart"
	organ_tag = BP_SECONDARY_HEART
	max_damage = 75

/obj/item/organ/internal/brain/chimera
	name = "Chimera brain"
	can_be_printed = FALSE

/obj/item/organ/internal/brain/chimera/backup
	name = "backup Chimera brain"
	organ_tag = "reserve_brain"
	backup_organ = TRUE
	vital = FALSE
	relative_size = 25

/obj/item/organ/internal/eyes/chimera
	name = "Chimera eyes"
	can_be_printed = FALSE

/obj/item/organ/internal/eyes/chimera/backup
	name = "backup Chimera eyes"
	organ_tag = "reserve_eyes"
	backup_organ = TRUE

/obj/item/organ/internal/lungs/chimera
	name = "Chimera lungs"
	can_be_printed = FALSE

/obj/item/organ/internal/lungs/chimera/backup
	name = "backup Chimera lungs"
	organ_tag = "reserve_lungs"
	backup_organ = TRUE

/obj/item/organ/internal/stomach/chimera
	name = "Chimera stomach"
	can_be_printed = FALSE

/obj/item/organ/internal/stomach/chimera/backup
	name = "backup Chimera stomach"
	organ_tag = "reserve_stomach"
	backup_organ = TRUE

/obj/item/organ/internal/kidneys/chimera
	name = "Chimera kidneys"
	can_be_printed = FALSE

/obj/item/organ/internal/kidneys/chimera/backup
	name = "backup Chimera kidneys"
	organ_tag = "reserve_kidneys"
	backup_organ = TRUE

/obj/item/organ/internal/liver/chimera
	name = "Chimera liver"
	can_be_printed = FALSE
	blood_regeneration = 0.35

/obj/item/organ/internal/liver/chimera/backup
	name = "backup Chimera liver"
	organ_tag = "reserve_liver"
	backup_organ = TRUE

/obj/item/organ/internal/appendix/chimera
	name = "Chimera appendix"
	can_be_printed = FALSE

/obj/item/organ/internal/appendix/chimera/backup
	name = "backup Chimera appendix"
	organ_tag = "reserve_appendix"
	backup_organ = TRUE

// Keep the working organ in Bay's normal slot. The failed organ keeps its own injuries.
/datum/chimera/proc/activate_backup(obj/item/organ/internal/main, slot)
	if(body.stat == DEAD)
		return FALSE
	if(main)
		if(main.backup_organ || main.owner != body || body.internal_organs_by_name[main.organ_tag] != main)
			return FALSE
		slot = main.organ_tag
	else if(!slot || body.internal_organs_by_name[slot])
		return FALSE
	var/obj/item/organ/internal/path = body.species.has_organ[slot]
	var/reserve_slot = "reserve_[slot]"
	var/obj/item/organ/internal/backup = body.internal_organs_by_name[reserve_slot]
	if(!path || !backup?.backup_organ || backup.owner != body || backup.loc != body || !backup.is_usable() || backup.parent_organ != initial(path.parent_organ))
		return FALSE
	body.internal_organs_by_name[slot] = backup
	backup.organ_tag = slot
	backup.backup_organ = FALSE
	backup.vital = main ? main.vital : initial(path.vital)
	backup.SetName("Chimera [slot]")
	if(main)
		body.internal_organs_by_name[reserve_slot] = main
		main.organ_tag = reserve_slot
		main.backup_organ = TRUE
		main.vital = FALSE
		main.SetName("backup Chimera [slot]")
	else
		body.internal_organs_by_name -= reserve_slot
	if(slot == BP_BRAIN)
		body.updatehealth()
	return TRUE

/mob/living/carbon/human
	var/datum/chimera/chimera

/datum/species/chimera/handle_post_spawn(mob/living/carbon/human/H)
	..()
	H.chimera = new(H)

/datum/species/chimera/remove_inherent_verbs(mob/living/carbon/human/H)
	QDEL_NULL(H.chimera)
	..()

/datum/chimera
	var/mob/living/carbon/human/body
	var/next_regen = 0
	var/next_grab = 0
	var/list/buttons = list()
	var/list/voices = list()
	var/list/voice_styles = list()
	var/list/learned_languages = list()
	var/voice
	var/attack_mode = "slash"
	var/emergence_damage = 0

/datum/chimera/New(mob/living/carbon/human/H)
	body = H
	for(var/path in subtypesof(/datum/action/chimera))
		var/datum/action/chimera/A = new path
		buttons += A
		A.Grant(H)

/datum/chimera/Destroy()
	QDEL_NULL_LIST(buttons)
	body.set_physiology_modifiers("chimera_emergence", null)
	body = null
	return ..()

/datum/chimera/proc/end_protection()
	body.set_physiology_modifiers("chimera_emergence", null)
	to_chat(body, SPAN_WARNING("Your hide has finished hardening. The initial protection has faded."))

// The old body contributes only a health deficit. Leave the new organs intact.
/datum/chimera/proc/inherit_damage(amount)
	emergence_damage = clamp(amount, 0, body.maxhealth * 2 / 3)
	body.updatehealth()

/datum/chimera/proc/regenerate()
	if(world.time < next_regen || body.stat == DEAD)
		return
	next_regen = world.time + 5 SECONDS
	var/rate = clamp(body.nutrition / 300, 0, 1)
	if(body.physical_trauma >= TRAUMA_CRITICAL)
		rate *= 0.25
	var/budget = 8 * rate
	var/recovered = min(budget, emergence_damage)
	emergence_damage -= recovered
	budget -= recovered
	for(var/obj/item/organ/external/E in body.get_damaged_organs(TRUE, TRUE))
		if(budget <= 0)
			break
		if(!BP_IS_ROBOTIC(E) && !(E.status & (ORGAN_CUT_AWAY | ORGAN_DEAD)))
			budget = body.heal_brood_limb(E, budget)
	for(var/obj/item/organ/internal/I in body.internal_organs)
		if(BP_IS_ROBOTIC(I) || (I.status & (ORGAN_CUT_AWAY | ORGAN_DEAD)))
			continue
		if(I.damage && rate)
			I.heal_damage(min(I.damage, 1.5 * rate))
		// The primary may have been removed while the reserve was broken.
		if(I.backup_organ && I.is_usable())
			activate_backup(null, copytext(I.organ_tag, length("reserve_") + 1))
	body.updatehealth()
	SET_BIT(body.hud_updateflag, HEALTH_HUD)

/datum/action/chimera
	action_type = AB_INNATE
	button_icon = 'icons/map_project/port/monster_hud.dmi'
	button_overlay_icon = 'icons/map_project/port/chimera_actions.dmi'

/datum/action/chimera/slash
	name = "Slash"
	button_icon_state = "slash"
	background_icon_state = "bg_spell"

/datum/action/chimera/impale
	name = "Impale"
	button_icon_state = "impale"

/datum/action/chimera/tentacle
	name = "Tentacle Grab"
	button_icon_state = "tentacle"

/datum/action/chimera/feed
	name = "Devour"
	button_icon_state = "feed"

/datum/action/chimera/mimic
	name = "Mimic Voice"
	button_icon_state = "mimic"

/datum/action/chimera/Checks()
	var/mob/living/carbon/human/H = owner
	return istype(H) && H.chimera && !H.incapacitated()

/datum/action/chimera/Activate()
	var/mob/living/carbon/human/H = owner
	if(usr != H || !Checks())
		return
	switch(button_icon_state)
		if("feed")
			H.chimera.devour()
		if("mimic")
			H.chimera.choose_voice()
		else
			H.chimera.select_attack(button_icon_state)
			to_chat(H, SPAN_NOTICE("[name] selected. Strike with an empty hand on Harm."))

/datum/chimera/proc/select_attack(mode)
	attack_mode = mode
	for(var/datum/action/chimera/A in buttons)
		A.background_icon_state = A.button_icon_state == mode ? "bg_spell" : "bg_default"
		A.button?.UpdateIcon()

/datum/unarmed_attack/claws/strong/chimera
	attack_name = "scything claws"
	attack_sound = "xeno_claw"
	damage = 58
	delay = 8
	sparring_variant_type = null

/datum/unarmed_attack/claws/strong/chimera/damage_flags()
	return ..() | DAMAGE_FLAG_RAKE

/datum/unarmed_attack/claws/strong/chimera/impale
	attack_name = "impaling talon"
	attack_verb = list("impaled")
	damage = 65
	edge = FALSE
	delay = 14

/datum/unarmed_attack/claws/strong/chimera/impale/show_attack(mob/living/carbon/human/user, mob/living/carbon/human/target, zone, attack_damage)
	var/obj/item/organ/external/site = target.get_organ(zone)
	user.visible_message(SPAN_DANGER("\The [user] drives a barbed talon into \the [target]'s [site.name]!"))

/datum/unarmed_attack/claws/strong/chimera/apply_effects(mob/living/carbon/human/user, mob/living/carbon/human/target, attack_damage, zone, armour = 0)
	// The ordinary chest knockback would break the new grip.
	if(armour >= 1 || !user.chimera || !istype(src, /datum/unarmed_attack/claws/strong/chimera/impale))
		return
	user.chimera.select_attack("slash")
	if(target.stat != DEAD)
		user.chimera.hold(target, NORM_AGGRESSIVE, zone)

/datum/chimera/proc/hold(mob/living/carbon/human/victim, stage, zone = BP_CHEST)
	if(body == victim || body.incapacitated() || body.get_active_hand() || !body.Adjacent(victim))
		return FALSE
	var/obj/item/grab/normal/G = new(body, victim, zone)
	if(QDELETED(G))
		return FALSE
	G.change_stage(all_grabstates[stage])
	if(QDELETED(G))
		return FALSE
	G.last_upgrade = world.time
	admin_attack_log(body, victim, "Caught their victim in a [stage] grip.", "Was caught in a [stage] grip.", "grappled")
	return TRUE

/datum/chimera/proc/escape_chance(mob/living/carbon/human/victim)
	if(victim.incapacitated(INCAPACITATION_UNRESISTING))
		return 0
	var/static/list/avoidance = list(5, 8, 12, 17, 23, 30, 38, 45)
	var/skill = (3 * victim.get_scaled_skill(SKILL_COMBAT) + 2 * victim.get_scaled_skill(SKILL_DEXTERITY)) / 5
	var/chance = skill_curve(avoidance, skill)
	chance += 2 * (SKILL_PRIMARIS - body.get_scaled_skill(SKILL_COMBAT))
	chance += 2 * (body.grapple_penalty() - victim.grapple_penalty())
	// The table already accounts for the Chimera's natural grip.
	chance *= victim.grapple_multiplier("resistance") * body.species.grapple_modifiers["strength"] / body.grapple_multiplier("strength")
	return clamp(chance, 3, 50)

/datum/chimera/proc/escape_floor(mob/living/carbon/human/victim)
	if(victim.mob_size >= MOB_LARGE)
		return 18
	var/training = victim.melee_training()
	if(training >= SKILL_MASTER)
		return 10
	return training >= SKILL_TRAINED ? 6 : 4

/datum/chimera/proc/tentacle_grab(mob/living/carbon/human/victim, roll = rand(1, 10000))
	if(victim == body || victim.stat == DEAD || body.incapacitated() || !body.Adjacent(victim))
		return
	if(world.time < next_grab)
		to_chat(body, SPAN_WARNING("Your tentacles are still recoiling."))
		return
	next_grab = world.time + 4 SECONDS
	body.do_attack_animation(victim)
	if(victim.check_shields(0, null, body, BP_CHEST, "the tentacles") || roll <= escape_chance(victim) * 100)
		victim.visible_message(SPAN_NOTICE("\The [victim] slips past \the [body]'s tentacles!"))
		return
	var/stage = NORM_AGGRESSIVE
	if(victim.incapacitated(INCAPACITATION_UNRESISTING))
		stage = victim.mob_size >= MOB_LARGE ? NORM_NECK : NORM_KILL
	if(hold(victim, stage))
		if(stage == NORM_AGGRESSIVE)
			body.visible_message(SPAN_DANGER("\The [body]'s tentacles coil around \the [victim]!"))
			to_chat(body, SPAN_NOTICE("Wait four seconds, then use the grab in your hand on Harm to seize [victim] by the throat."))
		else
			body.visible_message(SPAN_DANGER("\The [body]'s tendrils coil around \the [victim]'s throat!"))
		select_attack("slash")

/datum/hud_data/chimera
	has_internals = FALSE
	left_hand_loc = "WEST+2,SOUTH"
	right_hand_loc = "WEST,SOUTH"

/datum/hud_data/chimera/New()
	gear = list("l_ear" = gear["l_ear"], "r_ear" = gear["r_ear"], "id" = gear["id"])
	gear["id"]["loc"] = "WEST,SOUTH+1"
	gear["r_ear"]["loc"] = "WEST+1,SOUTH+1"
	gear["l_ear"]["loc"] = "WEST+2,SOUTH+1"
	..()

/datum/chimera/proc/can_equip(obj/item/I, slot)
	switch(slot)
		if(slot_l_hand, slot_r_hand)
			return istype(I, /obj/item/grab) || istype(I, /obj/item/card/id) || istype(I, /obj/item/device/radio)
		if(slot_l_ear, slot_r_ear)
			return istype(I, /obj/item/device/radio/headset)
		if(slot_wear_id)
			return istype(I, /obj/item/card/id)
		if(slot_handcuffed, slot_legcuffed)
			return TRUE
	return FALSE

/mob/living/carbon/human/can_operate_machine(obj/machinery/machine)
	return flesh_failures < 2 && (!chimera || chimera.can_touch(machine))

/datum/chimera/proc/can_touch(atom/A)
	if(isliving(A))
		return A != body && body.a_intent != I_HELP
	if(istype(A, /obj/item))
		return can_equip(A, slot_l_hand)
	var/static/list/controls = list(
		/obj/machinery/computer, /obj/machinery/door, /obj/machinery/button, /obj/machinery/access_button,
		/obj/machinery/embedded_controller, /obj/machinery/light_switch, /obj/machinery/alarm, /obj/machinery/firealarm,
		/obj/machinery/field_turret/emplacement, /obj/machinery/servo_turret,
		/obj/machinery/hologram/holopad, /obj/machinery/requests_console, /obj/structure/ladder
	)
	if(body.a_intent == I_HURT && (istype(A, /obj/structure/window) || istype(A, /obj/structure/grille)))
		return TRUE
	return is_type_in_list(A, controls)

/datum/chimera/proc/learn_skills(mob/living/carbon/human/prey)
	if(!istype(prey.skillset) || !istype(body.skillset, /datum/skillset/chimera))
		return
	var/changed = FALSE
	for(var/singleton/hierarchy/skill/S in GLOB.skills)
		if(S.type == SKILL_STRENGTH || S.type == SKILL_COMBAT || S.type == SKILL_GUNS || S.type == SKILL_VIGOR || S.type == SKILL_DEXTERITY)
			continue
		// Keep partial training, one full rank behind the prey. Repeated meals never stack.
		var/learned = min(ATTRIBUTE_TRAINING_MAX, prey.skillset.invested_score(S.type)) - ATTRIBUTE_PER_RANK
		if(learned > body.skillset.base_score(S.type))
			body.skillset.skill_list[S.type] = SKILL_UNSKILLED + (learned - RANK_SCORE(SKILL_UNSKILLED)) / ATTRIBUTE_PER_RANK
			changed = TRUE
	if(changed)
		body.skillset.on_levels_change()
		to_chat(body, SPAN_NOTICE("Fragments of your prey's training settle into your mind."))

/datum/chimera/proc/learn_voice(mob/living/carbon/human/prey)
	for(var/datum/language/L in prey.languages)
		if(!(L.flags & (HIVEMIND | INNATE | NONVERBAL | SIGNLANG)) && prey.can_speak(L))
			learned_languages |= L
			body.add_language(L.name)
	var/weakref/identity = weakref(prey)
	// The original body will no longer resolve for its shipmates.
	for(var/mob/living/carbon/human/listener in GLOB.player_list)
		if(listener.shipmate(prey))
			LAZYSET(listener.mind.known_voices, identity, prey.real_name)
	voices[prey.real_name] = identity
	voice_styles[identity] = list("style" = prey.speech_style, "gender" = prey.gender, "pitch" = prey.speech_pitch)
	to_chat(body, SPAN_NOTICE("You can now mimic [prey.real_name]. Use Mimic Voice to change your voice."))

/datum/chimera/proc/choose_voice()
	if(!length(voices))
		to_chat(body, SPAN_WARNING("Devour someone to learn their voice."))
		return
	var/datum/mind/operator = body.mind
	var/choice = input(body, "Choose a voice for speech and vox.", "Mimic Voice") as null|anything in (list("Your own voice") + voices)
	if(!choice || QDELETED(body) || body.mind != operator || body.incapacitated())
		return
	voice = voices[choice] ? choice : null
	to_chat(body, SPAN_NOTICE("You are using [voice || "your own voice"]."))

/datum/chimera/proc/edible(mob/living/prey)
	if(QDELETED(prey) || prey == body || (prey.status_flags & GODMODE) || !isturf(prey.loc) || !body.Adjacent(prey))
		return FALSE
	if(prey.mob_size > MOB_MEDIUM ? prey.stat != DEAD : prey.stat == DEAD)
		return FALSE
	var/obj/item/organ/internal/stomach = body.internal_organs_by_name[BP_STOMACH]
	var/obj/item/organ/internal/reserve = body.internal_organs_by_name["reserve_stomach"]
	if(!stomach?.is_usable() && !reserve?.is_usable())
		return FALSE
	if(prey.isSynthetic() || prey.is_mechanical())
		return FALSE
	if(ishuman(prey))
		return TRUE
	var/mob/living/simple_animal/animal = prey
	return istype(animal) && animal.meat_type && animal.meat_amount > 0 && animal.mob_size <= body.mob_size

/datum/chimera/proc/devour_time(mob/living/prey)
	if(prey.mob_size >= MOB_HUGE)
		return 16 SECONDS
	if(prey.mob_size > MOB_MEDIUM)
		return 12 SECONDS
	if(ishuman(prey))
		return prey.stat == CONSCIOUS ? 10 SECONDS : 6 SECONDS
	return prey.mob_size <= MOB_SMALL ? 3 SECONDS : 6 SECONDS

/datum/chimera/proc/feeding_intact(mob/living/prey, obj/item/grab/grip, revision, datum/mind/hunter, was_dead, break_serial)
	if(QDELETED(body) || QDELETED(prey) || body.mind != hunter || body.poise_break_serial != break_serial || was_dead != (prey.stat == DEAD))
		return FALSE
	return was_dead || !ishuman(prey) || (!QDELETED(grip) && grip.restrains() && grip.valid_action(revision, body, prey))

/datum/chimera/proc/devour()
	if(QDELETED(body) || body.incapacitated() || body.poise_interrupted())
		return
	var/mob/living/prey
	var/obj/item/grab/grip
	for(var/obj/item/grab/G in body.GetAllHeld(/obj/item/grab))
		if(G.restrains() && edible(G.affecting))
			grip = G
			prey = G.affecting
			break
	if(!prey)
		for(var/mob/living/A in range(1, body))
			if((A.stat == DEAD || !ishuman(A)) && edible(A))
				prey = A
				break
	if(!prey)
		to_chat(body, SPAN_WARNING("Hold living prey by the neck or stand beside a living animal. Prey larger than Medium must be dead."))
		return
	var/was_dead = prey.stat == DEAD
	var/revision = grip?.revision
	var/datum/mind/hunter = body.mind
	body.visible_message(SPAN_DANGER("\The [body]'s jaws unfold around \the [prey]!"))
	var/datum/callback/check = new(src, PROC_REF(feeding_intact), prey, grip, revision, hunter, was_dead, body.poise_break_serial)
	if(do_after_detailed(body, devour_time(prey), prey, DO_PUBLIC_UNIQUE, continue_check = check))
		return
	if(QDELETED(src) || !invoke(check) || body.incapacitated() || !edible(prey))
		return
	playsound(body, "xeno_bite", 35, TRUE, -1)
	admin_attack_log(body, prey, "Devoured their victim.", "Was devoured.", "devoured")
	body.visible_message(SPAN_DANGER("\The [body] swallows \the [prey] whole!"))
	var/meal = clamp(prey.mob_size * 10, 40, 350)
	if(!was_dead)
		prey.death(TRUE)
	if(ishuman(prey))
		learn_skills(prey)
		learn_voice(prey)
		for(var/obj/item/I in prey.get_equipped_items(TRUE))
			if(!QDELETED(I) && I.loc == prey)
				prey.drop_from_inventory(I)
	body.adjust_nutrition(meal)
	body.adjust_hydration(meal)
	qdel(prey)
