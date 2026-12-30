/singleton/psionic_faculty/telepathy
	id = PSI_TELEPATHY
	name = "telepathy"
	associated_intent = I_DISARM
	armour_types = list(DAMAGE_PSIONIC)

/singleton/psionic_power/telepathy
	faculty = PSI_TELEPATHY
	abstract_type = /singleton/psionic_power/telepathy
	var/area_attack = FALSE

/singleton/psionic_power/telepathy/invoke(mob/living/user, mob/living/target)
	if (!istype(target))
		to_chat(user, SPAN_WARNING("You cannot mentally attack \the [target]."))
		return FALSE

	. = ..()
	if(. && !area_attack && target.deflect_psionic_attack(user))
		return FALSE

/datum/psi_complexus
	var/list/familiar_minds
	var/listening_grade = 0

/proc/psychic_whisper_distance(grade)
	var/static/list/distances = list(7, 10, 15, 22, 30)
	return distances[grade - PSI_RANK_IOTA + 1]

/proc/psychic_range(grade)
	switch(grade)
		if(PSI_RANK_IOTA to PSI_RANK_DELTA)
			return "[psychic_whisper_distance(grade)] tiles"
		if(PSI_RANK_GAMMA)
			return "same deck"
		if(PSI_RANK_BETA)
			return "same ship or planet"
		if(PSI_RANK_ALPHA, PSI_RANK_ALPHA_PLUS)
			return "unlimited"

/proc/psychic_reach(mob/living/source, mob/living/target, grade)
	var/turf/A = source.psi_origin()
	var/turf/B = get_turf(target)
	if(!A || !B)
		return FALSE
	if(grade >= PSI_RANK_ALPHA)
		return TRUE
	if(A.z != B.z)
		return grade >= PSI_RANK_BETA && (B.z in GLOB.using_map.local_vox_levels(A.z))
	if(grade >= PSI_RANK_GAMMA)
		return TRUE
	return get_dist(A, B) <= psychic_whisper_distance(grade)

/datum/psi_complexus/proc/remember_minds()
	if(!owner.client || owner.is_blind() || owner.stat != CONSCIOUS || !(PSI_TELEPATHY in active_disciplines) || !isturf(owner.loc))
		return
	for(var/mob/living/carbon/human/H in view(7, owner.psi_origin()))
		if(H == owner || H.stat == DEAD || !H.client || !H.mind || H.is_invisible_to(owner) || !isturf(H.loc))
			continue
		LAZYINITLIST(familiar_minds)
		var/weakref/contact = weakref(H.mind)
		if(!familiar_minds[contact])
			owner.observe_worn_id(H, TRUE)
			familiar_minds[contact] = owner.recognised_face(H) || H.get_visible_name()

/singleton/psionic_power/focused/whisper
	name = "Psychic Whisper"
	bar_icon = "whisper"
	faculty = PSI_TELEPATHY
	min_rank = PSI_RANK_IOTA
	cost = 8
	recharge = 10 SECONDS
	reach = 0
	use_sound = null
	use_description = "Send a thought to a familiar mind. Iota and Theta require sight. Zeta penetrates walls. From Delta you may conceal your voice. Gamma permits one reply within 30s. Cross-level whispers cost 24 base Power."

/singleton/psionic_power/focused/whisper/cast_cost(mob/living/user, atom/target)
	var/turf/source = user.psi_origin()
	var/turf/destination = get_turf(target)
	return source?.z == destination?.z ? cost : 24

/singleton/psionic_power/focused/whisper/range_label(datum/psi_complexus/psi)
	return psychic_range(psi.cast_grade(PSI_TELEPATHY))

/singleton/psionic_power/focused/whisper/valid_target(mob/living/caster, mob/living/carbon/human/target)
	if(!istype(target) || caster == target || target.stat != CONSCIOUS || !target.client || !target.mind || !caster.psi?.familiar_minds?[weakref(target.mind)])
		return FALSE
	var/grade = caster.psi.cast_grade(PSI_TELEPATHY)
	if(grade < PSI_RANK_ZETA)
		var/distance = psychic_whisper_distance(grade)
		if(caster.psi.projection)
			if(caster.is_blind() || target.is_invisible_to(caster) || !(target in view(distance, caster.psi_origin())))
				return FALSE
		else if(!caster.can_see_person(target, distance))
			return FALSE
	return psychic_reach(caster, target, grade)

/singleton/psionic_power/focused/whisper/invoke(mob/living/user, atom/target)
	if(!ready(user))
		return FALSE
	var/client/sender = user.client
	if(sender.prefs.muted & MUTE_IC)
		to_chat(user, SPAN_WARNING("You cannot speak in IC (Muted)."))
		return FALSE
	var/datum/psi_complexus/psi = user.psi
	psi.remember_minds()
	var/list/contacts = list()
	for(var/weakref/contact in psi.familiar_minds)
		var/datum/mind/M = contact.resolve()
		if(!valid_target(user, M?.current))
			continue
		var/label = psi.familiar_minds[contact]
		if(contacts[label])
			label = "[label] ([length(contacts) + 1])"
		contacts[label] = contact
	if(!length(contacts))
		to_chat(user, SPAN_NOTICE("No familiar minds are within reach."))
		return FALSE
	var/choice = input(user, "Whose mind will you reach?", name) as null|anything in contacts
	if(!choice)
		return FALSE
	var/weakref/chosen = contacts[choice]
	var/datum/mind/recipient = chosen?.resolve()
	var/mob/living/person = recipient?.current
	if(QDELETED(user) || !sender || user.client != sender || user.psi != psi || !valid_target(user, person))
		return FALSE
	var/client/listener = person.client
	var/anonymous = FALSE
	if(psi.cast_grade(PSI_TELEPATHY) >= PSI_RANK_DELTA)
		var/voice = alert(user, "Reveal your voice?", name, "Conceal", "Reveal", "Cancel")
		if(!voice || voice == "Cancel")
			return FALSE
		anonymous = voice == "Conceal"
	if(QDELETED(user) || !sender || user.client != sender || user.psi != psi || !valid_target(user, person))
		return FALSE
	var/price = psi.power_cost(cast_cost(user, person), src)
	var/message = sanitize(input(user, "What thought do you wish to send? ([price] Power)", name) as null|text)
	if(!message || QDELETED(user) || QDELETED(person) || !sender || user.client != sender || user.psi != psi || !listener || person.client != listener || person.mind != recipient || (sender.prefs.muted & MUTE_IC))
		return FALSE
	if(price != psi.power_cost(cast_cost(user, person), src))
		to_chat(user, SPAN_WARNING("The cost of reaching that mind has changed. Cast again."))
		return FALSE
	if(anonymous && psi.cast_grade(PSI_TELEPATHY) < PSI_RANK_DELTA)
		to_chat(user, SPAN_WARNING("You can no longer conceal your voice."))
		return FALSE
	return ..(user, person, list("message" = message, "anonymous" = anonymous))

/singleton/psionic_power/focused/whisper/begin_cast(mob/living/user, mob/living/target, grade, list/cast_message)
	var/message = cast_message["message"]
	var/voice = cast_message["anonymous"] ? "An unfamiliar voice" : target.perceived_voice(user)
	log_say("Psychic Whisper [key_name(user)] to [key_name(target)]: [message]")
	target.playsound_local(get_turf(target), 'sound/effects/psi/vanderlin/PSY.ogg', 35)
	to_chat(target, SPAN_NOTICE("[voice] whispers in your mind... <i>[message]</i>"))
	to_chat(user, SPAN_NOTICE("You send a thought... <i>[message]</i>"))
	if(!cast_message["anonymous"] && user.mind && target.psi)
		LAZYINITLIST(target.psi.familiar_minds)
		target.psi.familiar_minds[weakref(user.mind)] = voice
	if(grade >= PSI_RANK_GAMMA)
		new /datum/psychic_reply(user, target, grade)
	relay_whisper(user, target, grade, message)

/proc/relay_whisper(mob/living/sender, mob/living/recipient, grade, message)
	for(var/datum/psi_complexus/P in SSpsi.processing)
		if(P.listening_grade)
			P.intercept_whisper(sender, recipient, grade, message)

/datum/psychic_reply
	var/mob/living/caster
	var/mob/living/listener
	var/datum/mind/caster_mind
	var/datum/mind/listener_mind
	var/grade
	var/expires

/datum/psychic_reply/New(mob/living/source, mob/living/target, strength)
	caster = source
	listener = target
	caster_mind = source.mind
	listener_mind = target.mind
	grade = strength
	expires = world.time + 30 SECONDS
	QDEL_IN(src, 30 SECONDS)
	to_chat(target, SPAN_NOTICE("<a href='?src=\ref[src];reply=1'>Reply once</a> within 30 seconds."))

/datum/psychic_reply/proc/connected()
	if(QDELETED(src) || world.time >= expires || !listener?.client || usr != listener || listener.stat != CONSCIOUS || listener.mind != listener_mind || (listener.client.prefs.muted & MUTE_IC))
		return FALSE
	if(!caster?.client || caster.mind != caster_mind || !caster.psi?.can_use_passive() || !(PSI_TELEPATHY in caster.psi.active_disciplines))
		return FALSE
	return caster.psi.cast_grade(PSI_TELEPATHY) >= grade && psychic_reach(caster, listener, grade)

/datum/psychic_reply/Topic(href, list/href_list)
	if(!href_list["reply"] || !connected())
		return
	var/message = sanitize(input(listener, "What thought do you send back?", "Psychic Reply") as null|text)
	if(!message || !connected())
		return
	expires = 0
	if(!listener.blank_blocks_power(caster))
		log_say("Psychic reply [key_name(listener)] to [key_name(caster)]: [message]")
		to_chat(listener, SPAN_NOTICE("You reply... <i>[message]</i>"))
		to_chat(caster, SPAN_NOTICE("[caster.perceived_voice(listener)] replies in your mind... <i>[message]</i>"))
		relay_whisper(listener, caster, grade, message)
	qdel(src)

/datum/psychic_reply/Destroy()
	caster = null
	listener = null
	caster_mind = null
	listener_mind = null
	return ..()

/singleton/psionic_power/focused/interception
	name = "Psychic Interception"
	bar_icon = "intercept"
	faculty = PSI_TELEPATHY
	min_rank = PSI_RANK_IOTA
	cost = 10
	recharge = 12 SECONDS
	reach = 0
	use_description = "Listen for psychic whispers near either participant. Cast again to stop for free. Weaker listeners may be detected."

/singleton/psionic_power/focused/interception/range_label(datum/psi_complexus/psi)
	return "[psychic_range(psi.cast_grade(PSI_TELEPATHY))], [max(1, ceil(psi_steps(psi.cast_grade(PSI_TELEPATHY))))] Power/s[psi.listening_grade ? " (listening)" : ""]"

/singleton/psionic_power/focused/interception/invoke(mob/living/user, atom/target)
	if(user.psi?.listening_grade)
		user.psi.stop_listening()
		return TRUE
	return ..(user, user)

/singleton/psionic_power/focused/interception/begin_cast(mob/living/user, mob/living/target, grade)
	user.psi.sustain_spell(src, new Callback(user.psi, TYPE_PROC_REF(/datum/psi_complexus, stop_listening)))
	user.psi.listening_grade = grade
	to_chat(user, SPAN_NOTICE("You listen for psychic whispers within reach ([psychic_range(grade)])."))

/datum/psi_complexus/proc/stop_listening()
	if(listening_grade)
		listening_grade = 0
		LAZYREMOVE(concentration, /singleton/psionic_power/focused/interception)
		to_chat(owner, SPAN_NOTICE("You stop listening for psychic whispers."))

/datum/psi_complexus/proc/can_listen()
	return owner?.client && can_use_passive() && (PSI_TELEPATHY in active_disciplines) && cast_grade(PSI_TELEPATHY) == listening_grade

/datum/psi_complexus/proc/maintain_interception()
	var/upkeep = max(1, ceil(psi_steps(listening_grade)))
	if(!can_listen() || owner.warp_power < upkeep)
		stop_listening()
		return
	owner.adjust_warp_power(-upkeep)

/datum/psi_complexus/proc/intercept_whisper(mob/living/sender, mob/living/recipient, grade, message)
	if(owner == sender || owner == recipient || !can_listen())
		return
	var/difference = psi_steps(listening_grade, grade)
	if(difference < -2 || (!psychic_reach(owner, sender, listening_grade) && !psychic_reach(owner, recipient, listening_grade)))
		return
	if(owner.blank_blocks_power(owner))
		return
	if(difference < 0 && prob(10))
		to_chat(sender, SPAN_WARNING("You sense another mind listening."))
	if(difference < -1)
		to_chat(owner, SPAN_NOTICE("You sense a psychic whisper at the edge of your thoughts."))
		return
	if(difference < 0)
		var/list/words = splittext(message, " ")
		for(var/i = 1; i <= length(words); i += 2)
			words[i] = "..."
		message = jointext(words, " ")
	var/from_name = difference >= 1 ? owner.perceived_voice(sender) : "An unknown mind"
	var/to_name = difference >= 2 ? owner.perceived_voice(recipient) : "another"
	to_chat(owner, SPAN_NOTICE("[from_name] whispers to [to_name]... <i>[message]</i>"))

/singleton/psionic_power/focused/field/mind_spike
	name = "Mind Spike"
	bar_icon = "mind_spike"
	damage_die = 3
	damage_dice = list(1, 2, 3, 4, 5)
	damage_bonus = list(5, 12, 16, 22, 30)
	faculty = PSI_TELEPATHY
	min_rank = PSI_RANK_DELTA
	cost = 58
	recharge = 20 SECONDS
	reach = 6
	windup = 2 SECONDS
	preview = FALSE
	use_sound = 'sound/effects/psi/vanderlin/whiteflame.ogg'
	use_description = "After two seconds, anyone left on the mark with a human brain risks confusion and internal damage averaging 7/16/22/30/40% of maximum brain health. Allies can be hit."

/singleton/psionic_power/focused/field/mind_spike/begin_cast(mob/living/user, atom/target, grade)
	var/turf/mark = get_turf(target)
	new /obj/temporary(mark, windup, 'icons/map_project/port/psi_effects.dmi', "bluestream_fade")
	playsound(mark, 'sound/effects/psi/vanderlin/charged.ogg', 55)
	for(var/mob/living/L in mark)
		to_chat(L, SPAN_DANGER("Pressure builds behind your eyes. Move off the marked tile!"))
	return ..()

/singleton/psionic_power/focused/field/mind_spike/release(mob/living/caster, atom/target, turf/mark, list/tiles, grade, area_radius, damage_percent)
	new /obj/temporary(mark, 1 SECOND, 'icons/map_project/port/psi_effects.dmi', "rift")
	for(var/mob/living/astral_form/form in mark)
		form.transfer_hit(damage_percent, FALSE, TRUE, caster)
	for(var/mob/living/carbon/human/H in mark)
		var/obj/item/organ/internal/brain/brain = H.internal_organs_by_name[BP_BRAIN]
		if(H.stat == DEAD || !istype(brain) || H.deflect_psionic_attack(caster) || H.resist_psi_effect(grade, mental = TRUE))
			continue
		brain.take_internal_damage(brain.max_damage * damage_percent / 100)
		H.set_confused(3)
		to_chat(H, SPAN_DANGER("A sharp pain shoots through your head!"))

/singleton/psionic_power/telepathy/blindstrike
	name =           "Blindstrike"
	bar_icon = "blindstrike"
	area_attack = TRUE
	cost =           55
	cooldown =       30
	recharge = 24 SECONDS
	use_ranged =     TRUE
	use_melee =      TRUE
	min_rank =       PSI_RANK_DELTA
	use_description = "On disarm, aim for the eyes or mouth to blind, deafen and disorient those around you."

/singleton/psionic_power/telepathy/blindstrike/invoke(mob/living/user, mob/living/target)
	if(user.zone_sel.selecting != BP_MOUTH && user.zone_sel.selecting != BP_EYES)
		return FALSE
	. = ..()
	if(.)
		user.visible_message(SPAN_DANGER("\The [user] suddenly throws back their head, as though screaming silently!"))
		to_chat(user, SPAN_DANGER("You let out a psychic scream!"))
		for(var/mob/living/M in oview(2 + psi_steps(user.psi.cast_grade(PSI_TELEPATHY)), user.psi_origin()))
			if(M == user || M.stat == DEAD)
				continue
			if(M.deflect_psionic_attack(null) || M.resist_psi_effect(user.psi.cast_grade(PSI_TELEPATHY), mental = TRUE))
				continue
			if(prob(60) && iscarbon(M))
				var/mob/living/carbon/C = M
				if(C.can_feel_pain())
					M.emote("scream")
			to_chat(M, SPAN_DANGER("Your vision goes black. A scream drowns out every other sound."))
			M.flash_eyes()
			M.eye_blind = max(M.eye_blind,3)
			M.ear_deaf = max(M.ear_deaf,6)
			M.set_confused(rand(3, 8))
		return TRUE

/singleton/psionic_power/telepathy/agony
	name =          "Agony"
	bar_icon = "agony"
	cost =          24
	cooldown =      20
	recharge = 8 SECONDS
	use_melee =     TRUE
	min_rank =      PSI_RANK_ZETA
	use_description = "On disarm, touch the chest or groin to inflict pain like a stun baton."

/singleton/psionic_power/telepathy/agony/invoke(mob/living/user, mob/living/target)
	if(!istype(target))
		return FALSE
	if(user.zone_sel.selecting != BP_CHEST && user.zone_sel.selecting != BP_GROIN)
		return FALSE
	. = ..()
	if(.)
		if(target.resist_psi_effect(casting_grade(user.psi), mental = TRUE))
			return TRUE
		user.visible_message(SPAN_DANGER("\The [target] has been struck by \the [user]!"))
		playsound(user.psi_origin(), 'sound/weapons/Egloves.ogg', 50, 1, -1)
		target.stun_effect_act(0, 55 + 5 * psi_steps(user.psi.cast_grade(PSI_TELEPATHY)), user.zone_sel.selecting)
		return TRUE

/singleton/psionic_power/telepathy/memory_wipe
	name = "Memory Wipe"
	bar_icon = "memory_wipe"
	cost = 100
	cooldown = 5 SECONDS
	recharge = 90 SECONDS
	use_grab = TRUE
	min_rank = PSI_RANK_DELTA
	use_description = "Grab the head and use Disarm. Describe the memory to implant. Only the victim receives it. Willpower can resist. Interruption risks backlash."

/singleton/psionic_power/telepathy/memory_wipe/invoke(mob/living/user, mob/living/target)
	if(!istype(target) || user == target || user.zone_sel.selecting != BP_HEAD || target.stat == DEAD || !target.mind || !target.client)
		return FALSE
	var/obj/item/grab/grip = user.get_active_hand()
	var/client/sender = user.client
	if(!istype(grip) || grip.target_zone != BP_HEAD || !sender || (sender.prefs.muted & MUTE_IC))
		return FALSE
	var/version = grip.revision
	var/datum/mind/caster = user.mind
	var/datum/mind/recipient = target.mind
	var/client/listener = target.client
	var/datum/psi_complexus/source = user.psi
	var/memory = sanitize(input(user, "What memory will you implant?", name) as null|message, max_length = 500, extra = FALSE)
	if(!memory || QDELETED(user) || QDELETED(target) || !sender || user.client != sender || !listener || target.client != listener || (sender.prefs.muted & MUTE_IC))
		return FALSE
	if(target.stat == DEAD || user.a_intent != I_DISARM || user.zone_sel.selecting != BP_HEAD || !user.maintains_psi_grab(grip, version, target, BP_HEAD, caster, recipient, source) || grip.attacking || !source.can_use())
		return FALSE
	. = ..()
	if(!.)
		return
	var/grade = source.cast_grade(PSI_TELEPATHY)
	if(target.resist_psi_effect(grade, mental = TRUE))
		return TRUE
	if(!user.channel_psi_grab(target, BP_HEAD, (11 - psi_steps(grade)) SECONDS))
		return TRUE
	if(!sender || user.client != sender || (sender.prefs.muted & MUTE_IC) || QDELETED(target) || !listener || target.client != listener || target.mind != recipient || target.stat == DEAD || !available_to(source) || !source.can_use_passive())
		return TRUE
	to_chat(target, SPAN_DANGER("Your memory has been transplanted.") + "<br>[memory]")

/singleton/psionic_power/telepathy/mindslave
	name =          "Mindslave"
	bar_icon = "mindslave"
	alternate_disciplines = list(PSI_TZEENTCH)
	cost =          190
	cooldown =      50
	recharge = 180 SECONDS
	use_grab =      TRUE
	min_rank =      PSI_RANK_DELTA
	use_description = "Grab the eyes and use Disarm. The victim must have less than Trained Willpower and stay prone or buckled. You can hold one thrall through Beta and two at Alpha or higher. Interruption risks backlash."

/singleton/psionic_power/telepathy/mindslave/proc/vulnerable(mob/living/target)
	return !QDELETED(target) && (target.lying || target.buckled) && target.skillset && target.get_attribute(SKILL_WILLPOWER) < RANK_SCORE(SKILL_TRAINED)

/singleton/psionic_power/telepathy/mindslave/proc/has_capacity(mob/living/user)
	var/limit = casting_grade(user.psi) >= PSI_RANK_ALPHA ? 2 : 1
	for(var/datum/mind/M in GLOB.thralls.current_antagonists)
		if(GLOB.thralls.thrall_controllers["\ref[M]"] != user)
			continue
		limit--
		if(limit <= 0)
			to_chat(user, SPAN_WARNING("You cannot bind another mind at this grade."))
			return FALSE
	return TRUE

/singleton/psionic_power/telepathy/mindslave/invoke(mob/living/user, mob/living/target)
	if(!istype(target) || user.zone_sel.selecting != BP_EYES || !vulnerable(target))
		return FALSE
	if(target.stat == DEAD || (target.status_flags & FAKEDEATH) || !target.mind || !target.key || GLOB.thralls.is_antagonist(target.mind) || !has_capacity(user))
		return FALSE
	. = ..()
	if(.)
		if(target.resist_psi_effect(casting_grade(user.psi), mental = TRUE))
			return TRUE
		user.visible_message(SPAN_DANGER("<i>\The [user] seizes the head of \the [target] in both hands...</i>"))
		to_chat(user, SPAN_WARNING("You reach into \the [target]'s mind."))
		to_chat(target, SPAN_DANGER("\The [user] is trying to take control of your mind!"))
		var/datum/callback/check = new(src, PROC_REF(vulnerable), target)
		var/duration = 8 + 2 * max(0, PSI_RANK_BETA - casting_grade(user.psi))
		if(!user.channel_psi_grab(target, BP_EYES, (target.stat == CONSCIOUS ? duration : duration / 2) SECONDS, check))
			return TRUE
		if(!available_to(user.psi) || !user.psi.can_use_passive() || !vulnerable(target) || target.stat == DEAD || (target.status_flags & FAKEDEATH) || !target.key || !target.mind || target.mind.current != target || GLOB.thralls.is_antagonist(target.mind) || !has_capacity(user))
			return TRUE
		if(GLOB.thralls.add_antagonist(target.mind, new_controller = user))
			to_chat(user, SPAN_DANGER("You bind \the [target] to your will."))
		return TRUE

/singleton/psionic_power/focused/comprehend_language
	name = "Comprehend Language"
	bar_icon = "comprehend_language"
	faculty = PSI_TELEPATHY
	min_rank = PSI_RANK_THETA
	cost = 12
	recharge = 10 SECONDS
	reach = 1
	aim_hint = "yourself or someone adjacent"
	use_description = "Let yourself or someone beside you understand unfamiliar speech for five minutes, plus one per grade above Theta. This does not teach you to speak it."

/singleton/psionic_power/focused/comprehend_language/apply_effect(mob/living/caster, mob/living/carbon/human/target, grade)
	attune(target, list("comprehend_language" = 1), (5 + grade - PSI_RANK_THETA) MINUTES)
	to_chat(target, SPAN_NOTICE("You can understand unfamiliar tongues."))

/obj/temporary/zone_of_truth
	name = "rune of truth"
	color = "#ed95ff"
	alpha = 65
	layer = OBJ_LAYER

/singleton/psionic_power/focused/field/zone_of_truth
	name = "Zone of Truth"
	bar_icon = "zone_of_truth"
	faculty = PSI_TELEPATHY
	min_rank = PSI_RANK_EPSILON
	cost = 35
	recharge = 30 SECONDS
	reach = 5
	windup = 1 SECOND
	expand_without_damage = TRUE
	use_description = "For one minute, everyone speaking within two tiles of the mark feels compelled to tell the truth. There is no save. Players choose how to respond."

/singleton/psionic_power/focused/field/zone_of_truth/radius(grade)
	return 2

/singleton/psionic_power/focused/field/zone_of_truth/release(mob/living/caster, atom/target, turf/mark, list/tiles, grade, area_radius, damage)
	for(var/turf/T in tiles)
		new /obj/temporary/zone_of_truth(T, 1 MINUTE, 'icons/map_project/port/psi_effects.dmi', "trap")
		for(var/mob/living/carbon/human/H in T)
			if(H.stat == CONSCIOUS)
				to_chat(H, SPAN_WARNING("You feel compelled to tell the truth."))

/singleton/psionic_power/focused/field/silence
	name = "Silence"
	bar_icon = "silence"
	faculty = PSI_TELEPATHY
	min_rank = PSI_RANK_THETA
	cost = 15
	recharge = 45 SECONDS
	reach = 5
	windup = 1 SECOND
	expand_without_damage = TRUE
	use_description = "Silence speech, vox and local sounds within two tiles of the mark for thirty seconds. Signs and mental communication still work."

/singleton/psionic_power/focused/field/silence/radius(grade)
	return 2

/turf/var/tmp/psi_silence_until = 0

/mob/proc/in_psychic_silence()
	var/turf/T = get_turf(src)
	return T?.psi_silence_until > world.time

/singleton/psionic_power/focused/field/silence/release(mob/living/caster, atom/target, turf/mark, list/tiles, grade, area_radius, damage)
	var/duration = 30 SECONDS
	for(var/turf/T in tiles)
		T.psi_silence_until = world.time + duration
		var/obj/temporary/rune = new(T, duration, 'icons/map_project/port/psi_effects.dmi', "trap")
		rune.color = "#b899ff"
		rune.alpha = 55
		rune.layer = OBJ_LAYER

/singleton/psionic_power/focused/divine
	name = "Divine"
	bar_icon = "divine"
	faculty = PSI_TELEPATHY
	min_rank = PSI_RANK_ZETA
	cost = 25
	reach = 0
	recharge = 1 MINUTE
	use_description = "Foresee a blow against you. The vision comes in one to thirty minutes. For thirty minutes after that, the next direct attack against you misses."

/mob/living/var/tmp/divine_ready_at = 0

/singleton/psionic_power/focused/divine/valid_target(mob/living/caster, mob/living/target)
	return ..() && (!caster.divine_ready_at || world.time >= caster.divine_ready_at + 30 MINUTES)

/singleton/psionic_power/focused/divine/apply_effect(mob/living/caster, mob/living/target, grade)
	var/delay = rand(1 MINUTE, 30 MINUTES)
	target.divine_ready_at = world.time + delay
	addtimer(new Callback(src, PROC_REF(vision), target, target.divine_ready_at), delay)

/singleton/psionic_power/focused/divine/proc/vision(mob/living/target, ready_at)
	if(QDELETED(target) || target.divine_ready_at != ready_at || target.stat == DEAD)
		return
	pulse(get_turf(target), 8)
	to_chat(target, SPAN_NOTICE("You see the blow before it comes. Your vision will hold for thirty minutes."))

/mob/living/proc/divine_miss()
	if(!divine_ready_at || world.time < divine_ready_at || world.time >= divine_ready_at + 30 MINUTES || stat == DEAD)
		return FALSE
	divine_ready_at = 0
	var/singleton/psionic_power/focused/divine/spell = GET_SINGLETON(/singleton/psionic_power/focused/divine)
	spell.pulse(get_turf(src), 8)
	visible_message(SPAN_NOTICE("The attack misses [src] by a hair."), SPAN_NOTICE("Just as you foresaw, the attack misses you."))
	return TRUE

/singleton/psionic_power/focused/suggestion
	name = "Suggestion"
	bar_icon = "suggestion"
	faculty = PSI_TELEPATHY
	min_rank = PSI_RANK_ZETA
	cost = 30
	recharge = 2 MINUTES
	reach = 6
	hostile = TRUE
	use_description = "Force a suggestion into one mind. On a failed Willpower save the victim falls unconscious and hears your words over and over."

/singleton/psionic_power/focused/suggestion/invoke(mob/living/user, mob/living/target)
	if(!ready(user) || !valid_target(user, target) || !target.client || (user.client.prefs.muted & MUTE_IC))
		return FALSE
	var/client/sender = user.client
	var/client/listener = target.client
	var/datum/psi_complexus/source = user.psi
	var/words = sanitize(input(user, "What thought will you implant?", name) as null|text, max_length = 160)
	if(!words || QDELETED(user) || QDELETED(target) || !sender || !listener || user.client != sender || target.client != listener || user.psi != source || (sender.prefs.muted & MUTE_IC))
		return FALSE
	return ..(user, target, words)

/singleton/psionic_power/focused/suggestion/begin_cast(mob/living/user, mob/living/carbon/human/target, grade, cast_message)
	pulse(get_turf(target), 10)
	if(target.deflect_psionic_attack(user) || target.resist_psi_effect(grade, mental = TRUE))
		return
	log_say("[name] [key_name(user)] to [key_name(target)]: [cast_message]")
	target.Paralyse(5)
	echo_words(target, target.client, cast_message, 4)

/singleton/psionic_power/focused/suggestion/mass
	name = "Mass Suggestion"
	bar_icon = "mass_suggestion"
	min_rank = PSI_RANK_BETA
	cost = 75
	reach = 0
	hostile = FALSE
	use_description = "Implant the same suggestion in everyone else within five tiles, including allies. Each victim who fails a Willpower save falls unconscious and hears your words over and over."

/singleton/psionic_power/focused/suggestion/mass/range_label(datum/psi_complexus/psi)
	return "5 tiles around you"

/singleton/psionic_power/focused/suggestion/mass/begin_cast(mob/living/user, mob/living/target, grade, cast_message)
	var/turf/origin = get_turf(user)
	pulse(origin, 10)
	for(var/mob/living/carbon/human/H in range(5, origin))
		if(H == user || H.stat == DEAD || !isturf(H.loc) || !psi_path_clear(origin, H.loc))
			continue
		..(user, H, grade, cast_message)

/singleton/psionic_power/focused/suggestion/proc/echo_words(mob/living/target, client/listener, words, remaining)
	if(QDELETED(target) || !listener || target.client != listener || target.stat == DEAD)
		return
	var/list/lines = list()
	for(var/i = 1 to 8)
		lines += words
	to_chat(target, SPAN_DANGER("<b>[jointext(lines, "<br>")]</b>"))
	if(remaining > 1)
		addtimer(new Callback(src, PROC_REF(echo_words), target, listener, words, remaining - 1), 2 SECONDS)

/singleton/psionic_power/focused/hold_person
	name = "Hold Person"
	bar_icon = "hold"
	faculty = PSI_TELEPATHY
	alternate_disciplines = list(PSI_TZEENTCH)
	min_rank = PSI_RANK_ZETA
	cost = 45
	recharge = 25 SECONDS
	hostile = TRUE
	use_description = "Hold someone still for up to a minute. They can resist with Willpower at once, every four seconds and whenever hurt."

/singleton/psionic_power/focused/hold_person/valid_target(mob/living/caster, mob/living/carbon/human/target)
	return ..() && target.can_be_held_psychically()

/singleton/psionic_power/focused/hold_person/apply_effect(mob/living/caster, mob/living/carbon/human/target, grade)
	target.try_psychic_hold(7 + 2 * psi_steps(grade))

/singleton/psionic_power/focused/field/mass_hold_person
	name = "Mass Hold Person"
	bar_icon = "mass_hold"
	faculty = PSI_TELEPATHY
	alternate_disciplines = list(PSI_TZEENTCH)
	min_rank = PSI_RANK_GAMMA
	cost = 140
	recharge = 60 SECONDS
	reach = 6
	hostile = TRUE
	expand_without_damage = TRUE
	use_description = "Hold everyone else within three tiles of the mark, including allies. Each gets the same chances to escape as Hold Person, at two less difficulty."

/singleton/psionic_power/focused/field/mass_hold_person/radius(grade)
	return 3

/singleton/psionic_power/focused/field/mass_hold_person/release(mob/living/caster, atom/target, turf/mark, list/tiles, grade, area_radius, damage)
	for(var/turf/T in tiles)
		for(var/mob/living/carbon/human/H in T)
			if(H != caster && H.can_be_held_psychically() && !H.deflect_psionic_attack(caster))
				H.try_psychic_hold(5 + 2 * psi_steps(grade))

/mob/var/psi_hold_dc = 0

/mob/living/carbon/human
	var/psi_hold_timer
	var/psi_hold_until
	var/psi_hold_damage_tick

/mob/living/carbon/human/proc/can_be_held_psychically()
	return !psi_hold_dc && stat != DEAD && !(status_flags & GODMODE) && !isSynthetic() && !in_blank_field(src)

/mob/living/carbon/human/proc/will_save_target(dc)
	var/bonus = min(8, attribute_roll_modifier(get_attribute(SKILL_WILLPOWER)))
	return contest_dc(clamp(dc - bonus, 2, 20))

/mob/living/carbon/human/proc/psi_will_save(dc, dice = contest_roll())
	return dice >= will_save_target(dc)

/mob/living/carbon/human/proc/try_psychic_hold(dc)
	if(psi_hold_dc || psi_will_save(dc))
		return
	psi_hold_dc = dc
	psi_hold_until = world.time + 60 SECONDS
	psi_hold_timer = addtimer(new Callback(src, PROC_REF(check_psychic_hold)), 4 SECONDS, TIMER_STOPPABLE)
	to_chat(src, SPAN_DANGER("Your limbs lock in place!"))

/mob/living/carbon/human/proc/check_psychic_hold()
	psi_hold_timer = null
	if(!psi_hold_dc)
		return
	if(world.time >= psi_hold_until || stat == DEAD || in_blank_field(src) || psi_will_save(psi_hold_dc))
		end_psychic_hold()
		return
	psi_hold_timer = addtimer(new Callback(src, PROC_REF(check_psychic_hold)), min(4 SECONDS, psi_hold_until - world.time), TIMER_STOPPABLE)

/mob/living/carbon/human/proc/psychic_hold_damage()
	// Split hits can damage several organs in the same tick.
	if(psi_hold_damage_tick == world.time)
		return
	psi_hold_damage_tick = world.time
	if(psi_will_save(psi_hold_dc))
		end_psychic_hold()

/mob/living/carbon/human/proc/end_psychic_hold(silent = FALSE)
	if(psi_hold_timer)
		deltimer(psi_hold_timer)
	psi_hold_timer = null
	psi_hold_dc = 0
	psi_hold_until = null
	psi_hold_damage_tick = null
	if(!silent && stat != DEAD)
		to_chat(src, SPAN_NOTICE("You regain control of your limbs."))
