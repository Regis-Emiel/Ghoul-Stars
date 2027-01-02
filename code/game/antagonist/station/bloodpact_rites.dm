#include "nurgle.dm"

// Bloodpact favour belongs to the mind. A corpse and its severed head share one record.
/datum/mind
	var/datum/chaos_oath/chaos_oath
	var/list/favour_companions
	var/weakref/favour_circle
	var/favour_joined_until = 0
	var/share_favour_ready = 0
	var/khorne_kill_claimed = FALSE
	var/khorne_skull_claimed = FALSE
	var/khorne_shrine_claimed = FALSE

/datum/mind/proc/is_bloodpact()
	return istype(chaos_oath, /datum/blood_oath)

/datum/chaos_oath
	var/mark_state
	var/image/cult_mark
	var/datum/antagonist/patron
	var/aura_discipline
	var/circle_type
	var/boon_rite
	var/boon_hint
	var/favour = 0
	var/favour_attribute
	var/starting_cultist = FALSE
	var/granted_chaos_language = FALSE
	var/favour_grade
	var/power_multiplier = 0
	var/radio_name
	var/next_radio_message = 0
	var/vox_radio_favour = 15
	var/unlimited_radio_favour = 75
	var/create_item_favour = 15
	var/far_speech_favour = 20
	var/far_speech_power

/datum/chaos_oath/nurgle
	mark_state = "oath_nurgle"
	favour_attribute = SKILL_VIGOR
	create_item_favour = 0
	circle_type = /obj/decal/cleanable/chaos_circle/nurgle
	boon_rite = "Rite of Endurance"
	far_speech_favour = 40
	far_speech_power = 12
	boon_hint = "Your pulse slows to a dull thud."

/datum/chaos_oath/tzeentch
	mark_state = "oath_tzeentch"
	favour_attribute = SKILL_WILLPOWER
	vox_radio_favour = 10
	unlimited_radio_favour = 40
	create_item_favour = 10
	power_multiplier = 1.15
	circle_type = /obj/decal/cleanable/chaos_circle/tzeentch
	boon_rite = "Rite of Warding"
	boon_hint = "Blue sparks dance across your knuckles."
	var/list/warriors = list()

/datum/mind
	var/tzeentch_original_grade
	var/tzeentch_sorcerer = FALSE
	var/tzeentch_peak_grade
	var/list/tzeentch_casts
	var/list/tzeentch_studies
	var/psychic_mastery = FALSE

// Keep discoveries on the mind across body changes and renewed oaths.
/datum/mind/proc/tzeentch_discovery(mob/living/member, discipline, spell)
	var/datum/chaos_oath/tzeentch/T = chaos_oath
	if(!istype(T) || member != current || !T.eligible(member))
		return
	if(spell)
		if(!LAZYISIN(tzeentch_casts, spell))
			LAZYADD(tzeentch_casts, spell)
			T.reward(1, "You have cast a new spell.", member)
		return
	if(discipline && !LAZYISIN(tzeentch_studies, discipline))
		LAZYADD(tzeentch_studies, discipline)
		T.reward(5, "You have learnt a new discipline.", member)
	var/grade = member.personal_psi_grade()
	if(!isnull(grade) && grade > tzeentch_peak_grade)
		var/previous = tzeentch_peak_grade
		tzeentch_peak_grade = grade
		if(previous >= PSI_RANK_RHO)
			T.reward(5, "Your command of the warp has grown.", member)

/datum/chaos_oath/proc/owns_oath(mob/living/member)
	return member?.mind?.chaos_oath == src && member.mind.current == member

/datum/chaos_oath/tzeentch/proc/eligible(mob/living/member)
	return owns_oath(member) && !member.isSynthetic() && !member.HasTrait(/singleton/trait/general/blank)

/datum/chaos_oath/tzeentch/proc/oath_grade(datum/mind/M, mastery)
	if(favour_stage() < 2) // Blooded
		return null
	// Resolve Mastery before Champion even when the rite is performed late.
	var/grade = max(PSI_RANK_IOTA, M.tzeentch_original_grade, M.current?.psi?.base_grade)
	if(favour >= 40 && grade < PSI_RANK_DELTA)
		grade++
	if(mastery && grade < PSI_RANK_ALPHA)
		// Mastery covers two of the smaller steps for early initiates.
		grade += grade <= PSI_RANK_ZETA ? 2 : 1
	if(favour >= 125)
		if(mastery && M.tzeentch_original_grade > PSI_RANK_DELTA)
			return PSI_RANK_ALPHA_PLUS
		if(M.tzeentch_sorcerer && mastery)
			return max(grade, PSI_RANK_ALPHA)
		if(grade < PSI_RANK_BETA)
			grade++
	return grade

/datum/chaos_oath/tzeentch/apply_favour(mob/living/member)
	if(!owns_oath(member))
		return
	favour_grade = null
	if(ishuman(member))
		var/static/list/step_verbs = list(/mob/living/carbon/human/proc/make_step_rune, /mob/living/carbon/human/proc/far_step)
		if(knows_far_step(member))
			member.verbs |= step_verbs
		else
			member.verbs -= step_verbs
	if(eligible(member))
		var/datum/mind/M = member.mind
		if(isnull(M.tzeentch_original_grade))
			// Rho is zero. Keep the absence of a grade distinct from an unrecorded one.
			M.tzeentch_original_grade = member.psi?.base_grade || ((member.latent_psyker || length(member.psi?.disciplines)) ? PSI_RANK_RHO : -1)
		if(isnull(M.tzeentch_peak_grade))
			M.tzeentch_peak_grade = M.tzeentch_original_grade
		favour_grade = oath_grade(M, M.psychic_mastery)
		if(!isnull(favour_grade) && !member.psi)
			member.psi = new(member)
	..()

/datum/chaos_oath/tzeentch/advance_favour(mob/living/member, previous_stage)
	if(previous_stage == favour_stage())
		return
	var/old_grade = member.personal_psi_grade()
	apply_favour(member)
	if(!isnull(favour_grade) && favour_grade > old_grade)
		to_chat(member, SPAN_NOTICE("Your psyker grade is now [psyker_grade_name(favour_grade)]."))
		member.mind.tzeentch_discovery(member)

/datum/chaos_oath/tzeentch/proc/can_master(datum/mind/M)
	return favour >= 75 && !M.psychic_mastery && eligible(M.current) && oath_grade(M, TRUE) > oath_grade(M, FALSE)

/datum/chaos_oath/tzeentch/proc/grant_mastery(datum/mind/M)
	if(!can_master(M))
		return FALSE
	M.psychic_mastery = TRUE
	apply_favour(M.current)
	M.tzeentch_discovery(M.current)
	to_chat(M.current, SPAN_NOTICE("Your psyker grade is now [psyker_grade_name(favour_grade)]."))
	return TRUE

/datum/chaos_oath/tzeentch/proc/study_options(datum/mind/M)
	if(favour < 15 || !eligible(M.current))
		return list()
	var/list/options = GLOB.imperial_disciplines.Copy()
	options -= M.current.psi?.disciplines
	options -= M.learned_disciplines
	return options

/datum/chaos_oath/tzeentch/proc/release_warriors(rite)
	for(var/mob/living/simple_animal/hostile/daemon/warp_beak/D in warriors.Copy())
		if(!rite || D.summoning_rite == rite)
			qdel(D)

/datum/antagonist/chaos_follower/tzeentch
	var/list/step_runes = list()

/obj/decal/cleanable/step_rune
	name = "warp rune"
	desc = "A blue sigil traced on the floor."
	icon = 'icons/map_project/port/Zizo_Rite.dmi'
	random_icon_states = list("14", "15", "16", "17", "18")
	pixel_x = -32
	pixel_y = -32
	var/rune_name

/obj/decal/cleanable/step_rune/Destroy()
	if(registry && registry[rune_name] == src)
		registry -= rune_name
	registry = null
	if(on_armour && loc)
		GLOB.destroyed_event.unregister(loc, src)
	return ..()

/datum/chaos_oath/tzeentch/proc/knows_far_step(mob/living/member)
	return favour >= 40 && eligible(member) && member.mind.current == member

/mob/living/carbon/human/proc/make_step_rune()
	set name = "Make Rune"
	set category = "Psyker"
	set desc = "Name a floor or armour for Far Step and Gateway. Shared by Tzeentch followers. Costs 5 Power and held silver or gold, or 5 Power and 100 blood."
	var/datum/chaos_oath/tzeentch/oath = mind?.chaos_oath
	if(!istype(oath) || !oath.knows_far_step(src) || !can_lead_rite(oath) || !has_rite_power(chaos_rite_power("Make Rune")))
		return
	var/turf/site = loc
	var/list/choices = rune_surfaces()
	var/choice = input(src, "Mark the floor or armour. The rune travels with the armour.", "Make Rune") as null|anything in choices
	if(!choice)
		return
	var/atom/surface = choices[choice]
	var/label = sanitize(input(src, "Name this destination.", "Make Rune") as null|text, 32)
	var/list/book = GLOB.tzeentch_cult.step_runes
	if(!label || loc != site || !can_lead_rite(oath) || !oath.knows_far_step(src) || !can_mark_rune(surface, label, book))
		return
	var/offering = rune_offering(surface)
	if(!offering || loc != site || !can_lead_rite(oath) || !oath.knows_far_step(src) || !can_mark_rune(surface, label, book))
		return
	if(!chant_rite(site, 3 SECONDS, oath, null, 0, finish_time = 1 SECOND) || loc != site || !oath.knows_far_step(src) || !can_mark_rune(surface, label, book))
		return
	if(!pay_rune_offering(offering, surface, TRUE))
		return
	var/obj/decal/cleanable/step_rune/R = new(surface)
	R.inscribe(book, label)
	to_chat(src, SPAN_NOTICE("You mark [surface] as [label]."))

/datum/chaos_oath/tzeentch/proc/step_to_rune(mob/living/carbon/human/user, obj/decal/cleanable/step_rune/R)
	if(!knows_far_step(user) || !isturf(user.loc) || isAdminLevel(user.z) || user.anchored || user.buckled || user.controlled_by_grab())
		return FALSE
	if(QDELETED(R) || !R.rune_name || GLOB.tzeentch_cult.step_runes[R.rune_name] != R)
		return FALSE
	var/turf/destination = R.landing()
	if(!destination || destination == user.loc || R.site() == user.loc)
		return FALSE
	// Away sites lie beyond the station teleporter's default Z limit.
	var/singleton/teleport/tele = GET_SINGLETON(/singleton/teleport)
	if(!tele.can_transport(user) || !user.pay_rite_blood(null, 0, destination, "Far Step"))
		return FALSE
	var/singleton/psionic_power/focused/field/sudden_jaunt/jaunt = GET_SINGLETON(/singleton/psionic_power/focused/field/sudden_jaunt)
	jaunt.pulse(user.loc, 8)
	user.release_puller()
	user.stop_pulling()
	user.forceMove(destination)
	jaunt.pulse(destination, 8)
	return TRUE

/mob/living/carbon/human/proc/far_step()
	set name = "Far Step"
	set category = "Psyker"
	set desc = "Step through the warp to a named rune at any distance. Costs 15 Power."
	var/datum/chaos_oath/tzeentch/oath = mind?.chaos_oath
	if(!istype(oath) || !oath.knows_far_step(src) || !can_lead_rite(oath) || !has_rite_power(chaos_rite_power("Far Step")))
		return
	var/list/runes = list()
	for(var/key in GLOB.tzeentch_cult.step_runes)
		var/obj/decal/cleanable/step_rune/R = GLOB.tzeentch_cult.step_runes[key]
		if(R.site() != loc && R.landing())
			runes["[R.on_armour ? "Armour" : "Floor"] - [key]"] = R
	if(!length(runes))
		to_chat(src, SPAN_WARNING("No other rune has a clear landing."))
		return
	var/choice = input(src, "Choose a rune.", "Far Step") as null|anything in runes
	if(!choice || !can_lead_rite(oath) || !oath.knows_far_step(src))
		return
	var/turf/site = loc
	if(chant_rite(site, 3 SECONDS, oath, null, 0, finish_time = 1 SECOND) && loc == site && !oath.step_to_rune(src, runes[choice]))
		to_chat(src, SPAN_WARNING("You cannot reach that rune."))

/datum/chaos_oath/tzeentch/Destroy()
	release_warriors()
	return ..()

/datum/chaos_oath/slaanesh
	favour_attribute = SKILL_COMBAT
	circle_type = /obj/decal/cleanable/chaos_circle/slaanesh

/datum/chaos_oath/proc/reward(amount, reason, mob/living/member)
	if(amount <= 0 || favour >= 125 || !owns_oath(member))
		return
	var/previous_stage = favour_stage()
	var/previous_favour = favour
	favour = min(125, favour + amount)
	if(previous_favour < 10 && favour >= 10)
		grant_chaos_language(member)
	advance_favour(member, previous_stage)
	if(istype(src, /datum/chaos_oath/nurgle))
		to_chat(member, SPAN_NOTICE("[reason] You gain [favour - previous_favour] favour. [favour_progress()]"))
	else if(istype(src, /datum/blood_oath))
		to_chat(member, SPAN_NOTICE("[reason] You gain favor with Khorne."))
	else
		to_chat(member, SPAN_NOTICE("[reason] You gain favor."))

/datum/blood_oath
	parent_type = /datum/chaos_oath
	mark_state = "oath_khorne"
	favour_attribute = SKILL_STRENGTH
	circle_type = /obj/decal/cleanable/chaos_circle/khorne
	boon_rite = "Rite of Strength"
	far_speech_favour = 40
	far_speech_power = 12
	boon_hint = "Your grip tightens."
	power_multiplier = 1

/datum/chaos_oath/proc/favour_stage()
	if(favour >= 125)
		return 5
	if(favour >= 75)
		return 4
	if(favour >= 40)
		return 3
	if(favour >= 15)
		return 2
	return 1

/datum/chaos_oath/proc/favour_rank()
	var/static/list/ranks = list("Unproven", "Blooded", "Favored", "Chosen", "Champion")
	return ranks[favour_stage()]

/datum/chaos_oath/proc/favour_progress()
	return favour_rank()

/datum/chaos_oath/nurgle/favour_progress()
	var/static/list/goals = list(15, 40, 75, 125, 125)
	return "[favour_rank()] ([favour]/[goals[favour_stage()]])"

/datum/chaos_oath/proc/grant_chaos_language(mob/living/member)
	if(member?.mind?.chaos_oath == src && (starting_cultist || favour >= 10) && member.add_language(LANGUAGE_CULT))
		granted_chaos_language = TRUE

/datum/chaos_oath/proc/show_cult_mark(mob/living/carbon/human/member)
	if(!mark_state || cult_mark || !patron || !(member.mind in patron.current_antagonists))
		return
	cult_mark = image('icons/map_project/port/chaos_hud.dmi', member, mark_state, ABOVE_HUMAN_LAYER)
	cult_mark.pixel_x = 9 + member.species.antaghud_offset_x
	cult_mark.pixel_y = 9 + member.species.antaghud_offset_y
	cult_mark.mouse_opacity = 0
	GLOB.destroyed_event.register(member, src, PROC_REF(hide_cult_mark))
	cult_mark.appearance_flags = RESET_COLOR | RESET_TRANSFORM
	for(var/datum/mind/M in patron.current_antagonists)
		var/datum/chaos_oath/O = M.chaos_oath
		if(O == src || O?.patron != patron || !O.cult_mark || O.cult_mark.loc != M.current || !M.current)
			continue
		member.add_client_image(O.cult_mark)
		M.current.add_client_image(cult_mark)

/datum/chaos_oath/proc/hide_cult_mark(mob/member)
	if(!cult_mark)
		return
	GLOB.destroyed_event.unregister(member, src, PROC_REF(hide_cult_mark))
	for(var/datum/mind/M in patron.current_antagonists)
		var/datum/chaos_oath/O = M.chaos_oath
		if(O == src || O?.patron != patron || !O.cult_mark)
			continue
		member.remove_client_image(O.cult_mark)
		M.current?.remove_client_image(cult_mark)
	QDEL_NULL(cult_mark)

/datum/chaos_oath/proc/apply_favour(mob/living/member)
	if(!owns_oath(member))
		return
	grant_chaos_language(member)
	if(ishuman(member) && member.mind?.chaos_oath == src)
		show_cult_mark(member)
		member.verbs |= list(/mob/living/carbon/human/proc/pick_cult_radio_name, /mob/living/carbon/human/proc/cult_radio)
		if(starting_cultist && (patron == GLOB.bloodpact || patron == GLOB.tzeentch_cult))
			var/mob/living/carbon/human/H = member
			if(!(/mob/living/carbon/human/proc/rename_cultist in H.verbs))
				H.update_cult_rename()
	update_favour_attribute(member)
	member.set_warp_favour(favour_stage(), favour_grade, power_multiplier)

/datum/chaos_oath/proc/update_favour_attribute(mob/member)
	if(!favour_attribute || !member?.skillset || member.mind?.current != member || member.mind.chaos_oath != src)
		return
	var/mob/living/carbon/human/H = member
	if(!istype(H) || H.isSynthetic())
		member.remove_attribute_modifier("chaos_favour")
		return
	var/bonus = favour_stage() >= 3 ? 1 : 0
	var/list/boon = H.physiology_modifiers?["chaos_boon"]
	var/stage = boon?["oath_type"] == type ? boon["stage"] : 0
	// Only a paid rite grants the higher bonus. Keep its stage until the blessing ends.
	if(stage >= 2)
		bonus = stage
	if(bonus <= 0)
		member.remove_attribute_modifier("chaos_favour")
		return
	var/list/points = list()
	points[favour_attribute] = bonus
	member.set_attribute_modifier("chaos_favour", points)

// Only crossing a threshold earns a grade. Reapplying the oath must never promote twice.
/datum/chaos_oath/proc/advance_favour(mob/living/member, previous_stage)
	var/stage = favour_stage()
	if(stage == previous_stage)
		return
	var/grade = member.personal_psi_grade()
	if(power_multiplier && !member.isSynthetic() && !member.HasTrait(/singleton/trait/general/blank))
		for(var/step = max(4, previous_stage + 1) to stage)
			var/limit = step == 4 ? PSI_RANK_BETA : PSI_RANK_ALPHA
			if(isnull(grade) || grade < limit)
				grade = isnull(grade) ? PSI_RANK_RHO : next_psi_milestone(grade)
				favour_grade = grade
	apply_favour(member)
	if(!isnull(favour_grade) && favour_grade == grade)
		to_chat(member, SPAN_NOTICE("Your psyker grade is now [psyker_grade_name(grade)]."))

/datum/antagonist/bloodpact
	faction_verb = /mob/living/carbon/human/proc/bloodpact_rites
	var/list/shrines = list()

/datum/antagonist/bloodpact/remove_antagonist(datum/mind/player, show_message, implanted)
	if(istype(player) && player.is_bloodpact())
		player.leave_chaos_body()
		player.chaos_oath = null
	return ..()

/datum/mind/proc/leave_chaos_body()
	var/datum/chaos_oath/tzeentch/covenant = chaos_oath
	if(istype(covenant))
		covenant.release_warriors()
	favour_circle = null
	favour_joined_until = 0
	var/mob/living/carbon/human/H = current
	if(istype(H) && H.pact_shrine)
		H.pact_shrine.dismantle()
	if(istype(H) && H.sacrifice_circle)
		H.end_pact_sacrifice()
	if(!chaos_oath || !current)
		return
	chaos_oath.hide_cult_mark(current)
	if(chaos_oath.granted_chaos_language)
		current.remove_language(LANGUAGE_CULT)
		chaos_oath.granted_chaos_language = FALSE
	if(istype(H))
		H.clear_insects()
		H.end_warding_aegis()
		H.end_chaos_boon()
		H.end_pact_aspect()
		H.end_elemental_weapon()
		H.end_led_sacrifice()
	current.verbs -= list(/mob/living/carbon/human/proc/pick_cult_radio_name, /mob/living/carbon/human/proc/cult_radio)
	current.verbs -= /mob/living/carbon/human/proc/rename_cultist
	current.verbs -= /mob/living/carbon/human/proc/vote_for_sorcerer
	current.verbs -= /mob/living/carbon/human/proc/chaos_rites
	current.verbs -= list(/mob/living/carbon/human/proc/make_step_rune, /mob/living/carbon/human/proc/far_step)
	current.verbs -= /mob/living/carbon/human/proc/bloodpact_rites
	var/datum/chaos_oath/nurgle/flock = chaos_oath
	if(istype(flock))
		current.verbs -= /mob/living/carbon/human/proc/command_thrall
		flock.stop_thralls()
		current.set_warp_power_grant("nurgle_oath", 0)
		if(istype(H))
			H.set_physiology_modifiers("nurgle_oath", null)
			if(flock.champion_mark)
				H.queue_icon_update()
	current.remove_attribute_modifier("chaos_favour")
	current.set_warp_favour(0)
	if(chaos_oath.patron && current.faction == chaos_oath.patron.faction)
		current.faction = current.last_faction == current.faction ? MOB_FACTION_NEUTRAL : current.last_faction

/mob/living/carbon/human/proc/refresh_chaos_benefits()
	mind?.chaos_oath?.apply_favour(src)
	if(warding_aegis_expires && !has_warding_aegis())
		end_warding_aegis()
	if(!mind?.is_bloodpact())
		end_pact_aspect()
		end_elemental_weapon()
	if(!mind?.chaos_oath || isSynthetic())
		end_chaos_boon()
		end_pact_aspect()
		end_elemental_weapon()
		end_led_sacrifice()

/mob/living
	var/weakref/pact_attacker
	var/weakref/pact_attacker_mind
	var/weakref/pact_attacker_oath
	var/pact_hit_time
	var/datum/pact_remains/pact_remains

/datum/pact_remains
	var/player = FALSE
	var/kill_claimed = FALSE
	var/claimed = FALSE
	var/dedicated = FALSE
	var/weakref/original_mind

/mob/living/proc/pact_record()
	if(!pact_remains || (stat != DEAD && mind && pact_remains.original_mind?.resolve() != mind))
		var/datum/pact_remains/previous = pact_remains
		pact_remains = new
		pact_remains.player = !isSynthetic() && !mind?.is_bloodpact() && !!(mind ? mind.key : last_ckey)
		if(mind)
			pact_remains.original_mind = weakref(mind)
		if(previous)
			pact_remains.kill_claimed = previous.kill_claimed
			pact_remains.claimed = previous.claimed
			pact_remains.dedicated = previous.dedicated
	return pact_remains

/mob/living/proc/record_pact_hit(mob/living/attacker)
	if(stat == DEAD || !isliving(attacker) || attacker == src)
		return
	// An intervening hit by someone else breaks the claim.
	pact_attacker = null
	pact_attacker_mind = null
	pact_attacker_oath = null
	var/is_pact = attacker.mind?.is_bloodpact()
	if(!is_pact && (!attacker.mind || !mind?.is_bloodpact()))
		return
	pact_attacker = weakref(attacker)
	pact_attacker_mind = weakref(attacker.mind)
	if(is_pact)
		pact_attacker_oath = weakref(attacker.mind.chaos_oath)
	pact_hit_time = world.time

/mob/living/proc/recent_pact_attacker()
	if(!pact_attacker || world.time - pact_hit_time > 60 SECONDS)
		return
	var/mob/living/attacker = pact_attacker.resolve()
	var/datum/mind/M = pact_attacker_mind?.resolve()
	if(M && M.current == attacker && attacker?.mind == M && (!pact_attacker_oath || pact_attacker_oath.resolve() == M.chaos_oath))
		return attacker

/proc/pact_worthiness(rank)
	if(rank >= SKILL_LEGEND)
		return 2
	if(rank >= SKILL_EXPERIENCED)
		return 1
	return 0

/mob/living/carbon/human
	var/weakref/sacrifice_circle
	var/weakref/sacrifice_leader
	var/weakref/sacrifice_mind
	var/sacrifice_started
	var/obj/temporary/sacrifice_fire
	var/weakref/sacrifice_oath
	var/weakref/led_sacrifice
	var/obj/structure/bloodpact_shrine/pact_shrine

/mob/living/carbon/human/proc/end_led_sacrifice()
	var/mob/living/carbon/human/victim = led_sacrifice?.resolve()
	led_sacrifice = null
	if(victim)
		victim.end_pact_sacrifice()

/mob/living/carbon/human/proc/eligible_pact_sacrifice()
	if(stat == DEAD || !client || !mind || mind.current != src || isSynthetic())
		return FALSE
	if(mind.chaos_oath || displaced_mind || HasTrait(/singleton/trait/daemon_host))
		return FALSE
	return !mind.khorne_kill_claimed && !pact_remains?.kill_claimed

/mob/living/carbon/human/proc/end_pact_sacrifice()
	QDEL_NULL(sacrifice_fire)
	var/datum/mind/leader = sacrifice_leader?.resolve()
	var/mob/living/carbon/human/user = leader?.current
	if(istype(user) && user.led_sacrifice?.resolve() == src)
		user.led_sacrifice = null
	var/obj/decal/cleanable/chaos_circle/C = sacrifice_circle?.resolve()
	if(C)
		GLOB.destroyed_event.unregister(C, src, PROC_REF(end_pact_sacrifice))
	GLOB.logged_out_event.unregister(src, src, PROC_REF(end_pact_sacrifice))
	GLOB.moved_event.unregister(src, src, PROC_REF(end_pact_sacrifice))
	sacrifice_oath = null
	sacrifice_circle = null
	sacrifice_leader = null
	sacrifice_mind = null
	sacrifice_started = null

/mob/living/carbon/human/proc/burn_offering(obj/temporary/fire, remaining)
	if(!fire || fire != sacrifice_fire)
		return
	var/obj/decal/cleanable/chaos_circle/C = sacrifice_circle?.resolve()
	var/datum/mind/leader = sacrifice_leader?.resolve()
	if(QDELETED(fire) || !C || loc != C.loc || !eligible_pact_sacrifice() || mind != sacrifice_mind?.resolve() || !leader || leader.chaos_oath != sacrifice_oath?.resolve() || !C.can_join_favour(leader.current) || (status_flags & GODMODE))
		end_pact_sacrifice()
		return
	scorch_offering(remaining == 1)
	if(fire != sacrifice_fire || QDELETED(src))
		return
	if(remaining <= 1)
		end_pact_sacrifice()
		return
	addtimer(new Callback(src, PROC_REF(burn_offering), fire, remaining - 1), 1 SECOND)

/mob/living/carbon/human/proc/scorch_offering(final_burn)
	if(stat == DEAD || (status_flags & GODMODE))
		return
	apply_damage(50, DAMAGE_BURN, damage_flags = DAMAGE_FLAG_LASER | DAMAGE_FLAG_DISPERSED, armor_pen = 200)
	if(final_burn && !QDELETED(src) && stat != DEAD)
		death()

/proc/pact_sacrifice_favour(elapsed)
	return 6 + clamp(round(elapsed / (10 SECONDS)), 0, 6)

// Human death calls this before the victim loses their client or mind.
/mob/living/carbon/human/award_pact_kill()
	if(led_sacrifice)
		end_led_sacrifice()
	if((mind?.key || last_ckey) && !isSynthetic())
		pact_record()
	if(sacrifice_circle)
		var/obj/decal/cleanable/chaos_circle/C = sacrifice_circle.resolve()
		var/datum/mind/leader = sacrifice_leader.resolve()
		var/mob/living/carbon/human/user = leader?.current
		var/burning = istype(leader?.chaos_oath, /datum/chaos_oath/tzeentch) && !!sacrifice_fire
		var/gain = burning ? 10 : pact_sacrifice_favour(world.time - sacrifice_started)
		var/same_victim = mind && mind == sacrifice_mind.resolve() && leader && leader.chaos_oath == sacrifice_oath?.resolve()
		end_pact_sacrifice()
		if(C && loc == C.loc && same_victim && eligible_pact_sacrifice() && (burning || leader?.is_bloodpact()) && C.can_join_favour(user) && user.mind == leader)
			var/datum/pact_remains/remains = pact_record()
			remains.kill_claimed = TRUE
			mind.khorne_kill_claimed = TRUE
			pact_attacker = null
			if(!burning)
				blood_splatter(loc, src, TRUE)
			leader.chaos_oath.reward(gain, burning ? "Tzeentch accepts the sacrifice." : "Khorne accepts the sacrifice.", user)
			return
	return ..()

/mob/living/proc/award_pact_kill()
	if(!pact_attacker || mind?.is_bloodpact() || mind?.khorne_kill_claimed || world.time - pact_hit_time > 60 SECONDS)
		return
	var/mob/living/carbon/human/killer = recent_pact_attacker()
	pact_attacker = null
	if(!istype(killer) || !pact_attacker_oath || !killer.mind?.is_bloodpact() || killer == src || isSynthetic())
		return
	var/datum/pact_remains/remains = pact_record()
	if(!remains.player || remains.kill_claimed)
		return
	remains.kill_claimed = TRUE
	if(mind)
		mind.khorne_kill_claimed = TRUE
	var/reward = 4 + pact_worthiness(get_skill_value(SKILL_VIGOR)) + pact_worthiness(get_skill_value(SKILL_WILLPOWER))
	if(killer.recent_pact_attacker() == src)
		reward += 2
	if(!killer.getBruteLoss() && !killer.getFireLoss())
		reward *= 0.5
	killer.mind.chaos_oath.reward(reward, "A kill for Khorne.", killer)

/mob/living/simple_animal/proc/worthy_pact_beast()
	return istype(src, /mob/living/simple_animal/hostile) && mob_size >= MOB_MEDIUM && maxhealth >= 60 && meat_type && meat_amount && !isSynthetic() && !mind?.is_bloodpact()

/obj/item/organ/external/head
	var/datum/pact_remains/pact_remains

/obj/item/fluff_items/skull/bloodpact
	desc = "A skull stripped of flesh."
	var/player_skull = FALSE

/datum/pact_remains/proc/available(shrine)
	var/datum/mind/M = original_mind?.resolve()
	if(M?.is_bloodpact())
		return FALSE
	if(shrine)
		return player && !dedicated && !M?.khorne_shrine_claimed
	return player && !claimed && !M?.khorne_skull_claimed

/datum/pact_remains/proc/claim_skull()
	claimed = TRUE
	var/datum/mind/M = original_mind?.resolve()
	if(M)
		M.khorne_skull_claimed = TRUE

/mob/living/carbon/human/proc/prepare_pact_skull(atom/movable/source, datum/pact_remains/R)
	var/obj/item/tool = get_active_hand()
	if(!tool || !is_sharp(tool))
		to_chat(src, SPAN_WARNING("Hold a sharp tool in your active hand."))
		return
	if(!R?.available(FALSE) || !do_after(src, 8 SECONDS, source, DO_DEFAULT | DO_USER_UNIQUE_ACT))
		return
	if(!can_perform_rite() || QDELETED(tool) || QDELETED(source) || !isturf(source.loc) || !Adjacent(source) || !R.available(FALSE) || get_active_hand() != tool)
		return
	var/obj/item/organ/external/head/head = source
	if(istype(head))
		if(head.owner || head.pact_remains != R)
			return
	else
		var/mob/living/simple_animal/beast = source
		if(!istype(beast) || beast.stat != DEAD || !beast.worthy_pact_beast() || beast.pact_remains != R)
			return
	R.claim_skull()
	var/obj/item/fluff_items/skull/bloodpact/S = new(source.loc)
	S.player_skull = R.player
	if(!istype(head))
		visible_message(SPAN_NOTICE("\The [src] takes a skull from \the [source]."))
		return
	// Leave the brain and implants intact.
	for(var/obj/item/I in head.get_contents_recursive())
		I.forceMove(head.loc)
	head.internal_organs?.Cut()
	head.implants?.Cut()
	qdel(head)
	visible_message(SPAN_NOTICE("\The [src] finishes cleaning a skull."))

// Original Eipharius rune_types.dm variants, centred on the middle tile.
/obj/decal/cleanable/chaos_circle
	name = "ritual circle"
	desc = "A ring of sigils drawn in blood."
	icon = 'icons/map_project/port/Zizo_Rite.dmi'
	pixel_x = -32
	pixel_y = -32
	anchored = TRUE
	var/datum/chaos_invocation/active_rite

/obj/decal/cleanable/chaos_circle/khorne
	random_icon_states = list("1", "2", "3")

/obj/decal/cleanable/chaos_circle/nurgle
	random_icon_states = list("5", "6", "10")

/obj/decal/cleanable/chaos_circle/tzeentch
	random_icon_states = list("14", "15", "16", "17", "18")

/obj/decal/cleanable/chaos_circle/slaanesh
	random_icon_states = list("7", "8", "9")

/obj/structure/bloodpact_shrine
	name = "shrine of Khorne"
	desc = "A corpse laid out beneath a heap of skulls."
	icon = 'icons/map_project/furniture_and_decor.dmi'
	icon_state = "skullpillar"
	anchored = TRUE
	density = FALSE
	health_max = 80
	var/mob/living/carbon/human/body

/obj/structure/bloodpact_shrine/proc/dedicate(mob/living/carbon/human/corpse)
	body = corpse
	body.pact_shrine = src
	GLOB.stat_set_event.register(body, src, PROC_REF(dismantle))
	GLOB.bloodpact.shrines += src
	GLOB.moved_event.register(body, src, PROC_REF(dismantle))
	GLOB.destroyed_event.register(body, src, PROC_REF(dismantle))

/obj/structure/bloodpact_shrine/proc/dismantle()
	qdel(src)

/obj/structure/bloodpact_shrine/Destroy()
	GLOB.bloodpact.shrines -= src
	if(body)
		if(body.pact_shrine == src)
			body.pact_shrine = null
		GLOB.stat_set_event.unregister(body, src)
		GLOB.moved_event.unregister(body, src)
		GLOB.destroyed_event.unregister(body, src)
		body = null
	return ..()

/obj/structure/bloodpact_shrine/on_death()
	qdel(src)

/mob/living/carbon/human/proc/near_pact_shrine()
	var/turf/T = get_turf(src)
	if(!T)
		return FALSE
	for(var/obj/structure/bloodpact_shrine/S in GLOB.bloodpact.shrines)
		if(S.z == T.z && get_dist(T, S) <= 10 && S.body?.stat == DEAD && S.body.loc == S.loc)
			return TRUE
	return FALSE

/mob/living/carbon/human/proc/build_pact_shrine(mob/living/carbon/human/corpse)
	var/datum/pact_remains/R = corpse.pact_record()
	var/obj/item/vessel = rite_blood(5)
	if(!vessel || !R.available(TRUE) || !chant_rite(corpse, 15 SECONDS, mind.chaos_oath, vessel, 5))
		return
	if(!can_perform_rite() || QDELETED(corpse) || corpse.stat != DEAD || corpse.isSynthetic() || corpse.pact_remains != R || !isturf(corpse.loc) || !Adjacent(corpse) || corpse.mind?.is_bloodpact() || !R.available(TRUE) || (locate(/obj/structure/bloodpact_shrine) in corpse.loc))
		return
	if(!pay_rite_blood(vessel, 5, corpse, "Build shrine"))
		return
	R.dedicated = TRUE
	var/datum/mind/M = R.original_mind?.resolve()
	if(M)
		M.khorne_shrine_claimed = TRUE
	var/obj/item/organ/external/head/head = corpse.get_organ(BP_HEAD)
	if(istype(head) && !head.is_stump())
		var/datum/pact_remains/donor = head.pact_remains || R
		donor.claim_skull()
	var/obj/structure/bloodpact_shrine/S = new(corpse.loc)
	S.dedicate(corpse)
	if(R.player)
		mind.chaos_oath.reward(1, "You dedicate the remains.", src)

/datum/chaos_oath/proc/boon_modifiers()
	return null

/datum/chaos_oath/tzeentch/boon_modifiers()
	var/stage = favour_stage()
	var/static/list/energy = list(0.92, 0.88, 0.84, 0.78, 0.70)
	var/static/list/ranged = list(0.95, 0.92, 0.89, 0.85, 0.80)
	var/static/list/melee = list(0.98, 0.97, 0.96, 0.95, 0.92)
	return list("energy_ward" = energy[stage], "ranged_ward" = ranged[stage], "melee_ward" = melee[stage])

/datum/chaos_oath/nurgle/boon_modifiers()
	var/stage = favour_stage()
	var/static/list/resistance = list(0.97, 0.96, 0.95, 0.94, 0.90)
	var/static/list/pain = list(0.80, 0.72, 0.64, 0.55, 0.40)
	var/static/list/stability = list(20, 35, 50, 75, 100)
	var/scale = resistance[stage]
	return list("brute" = scale, "burn" = scale, "toxins" = scale, "radiation" = scale, "pain" = pain[stage], "organ_stability" = stability[stage])

/datum/blood_oath/boon_modifiers()
	var/bonus = 2
	var/pain = 0.92
	switch(favour_rank())
		if("Blooded")
			bonus = 3
			pain = 0.88
		if("Favored")
			bonus = 4
			pain = 0.84
		if("Chosen")
			bonus = 5
			pain = 0.78
		if("Champion")
			bonus = 10
			pain = 0.65
	var/power = 1 + bonus / 100
	var/damage = 1 - bonus / 50
	return list("strength" = power, "melee_damage" = power, "brute" = damage, "burn" = damage, "pain" = pain)

/datum/blood_oath/proc/aspect_modifiers(aspect)
	var/stage = favour_stage()
	switch(aspect)
		if("Overlord")
			var/static/list/precision = list(2, 3, 4, 6, 9)
			return list("accuracy_points" = precision[stage], "evasion_points" = precision[stage])
		if("Berserk")
			var/static/list/speed = list(0.97, 0.96, 0.95, 0.93, 0.90)
			var/static/list/damage = list(1.04, 1.06, 1.08, 1.11, 1.16)
			return list("movement" = speed[stage], "melee_damage" = damage[stage])
		if("Wrath")
			var/static/list/resistance = list(0.97, 0.96, 0.95, 0.93, 0.90)
			var/static/list/pain = list(0.92, 0.88, 0.84, 0.80, 0.75)
			return list("incoming_damage" = resistance[stage], "pain" = pain[stage])

/mob/living/carbon/human
	var/pact_aspect
	var/pact_aspect_expires
	var/elemental_weapon_expires
	var/elemental_weapon_burn = 0

/datum/blood_oath/proc/elemental_weapon_damage()
	if(favour < 100)
		return 0
	return 10 + min(5, round((favour - 100) / 5))

/mob/living/carbon/human/proc/apply_elemental_weapon(datum/blood_oath/oath)
	elemental_weapon_burn = oath.elemental_weapon_damage()
	elemental_weapon_expires = REALTIMEOFDAY + 1 HOUR
	to_chat(src, SPAN_NOTICE("Your hands glow like banked coals. Your blows carry fire for one hour."))

/mob/living/carbon/human/proc/end_elemental_weapon()
	if(!elemental_weapon_expires)
		return
	elemental_weapon_expires = null
	elemental_weapon_burn = 0
	to_chat(src, SPAN_NOTICE("The heat leaves your hands."))

/mob/living/proc/melee_fire_bonus()
	return 0

/mob/living/carbon/human/melee_fire_bonus()
	if(elemental_weapon_burn && REALTIMEOFDAY < elemental_weapon_expires && mind?.is_bloodpact())
		return elemental_weapon_burn
	return 0

/mob/living/carbon/human/proc/apply_pact_aspect(datum/blood_oath/oath, aspect)
	var/list/grant = oath.aspect_modifiers(aspect)
	if(!grant)
		return
	pact_aspect = aspect
	pact_aspect_expires = REALTIMEOFDAY + 1 HOUR
	set_physiology_modifiers("pact_aspect", grant)
	to_chat(src, SPAN_NOTICE("You bear the [aspect] aspect for one hour."))

/mob/living/carbon/human/proc/end_pact_aspect()
	if(!pact_aspect)
		return
	to_chat(src, SPAN_NOTICE("The [pact_aspect] aspect fades."))
	pact_aspect = null
	pact_aspect_expires = null
	set_physiology_modifiers("pact_aspect", null)

/mob/living/carbon/human/var/chaos_boon_expires

/mob/living/carbon/human/proc/apply_chaos_boon(datum/chaos_oath/oath)
	var/list/grant = oath.boon_modifiers()
	if(!grant)
		return
	chaos_boon_expires = REALTIMEOFDAY + 1 HOUR
	grant["oath_type"] = oath.type
	grant["stage"] = oath.favour_stage()
	set_physiology_modifiers("chaos_boon", grant)
	oath.update_favour_attribute(src)

/mob/living/carbon/human/proc/resists_wound_infection()
	return resists_organ_cascade()

/mob/living/carbon/human/proc/organ_stability_chance()
	return max(species?.organ_stability, physiology_modifiers?["chaos_boon"]?["organ_stability"])

/mob/living/carbon/human/proc/resists_organ_cascade()
	var/chance = organ_stability_chance()
	return chance && prob(chance)

/mob/living/carbon/human/proc/end_chaos_boon()
	chaos_boon_expires = null
	if(physiology_modifiers?["chaos_boon"])
		set_physiology_modifiers("chaos_boon", null)
		mind?.chaos_oath?.update_favour_attribute(src)
		to_chat(src, SPAN_NOTICE("The blessing fades."))

/mob/living/carbon/human/proc/can_perform_rite()
	return !isSynthetic() && client && mind?.is_bloodpact() && mind.current == src && !incapacitated() && isturf(loc)

/mob/living/carbon/human/proc/can_lead_rite(datum/chaos_oath/oath)
	return !isSynthetic() && oath && client && mind?.chaos_oath == oath && mind.current == src && !incapacitated() && isturf(loc)

/mob/living/carbon/human/proc/holds_rite_blood(obj/item/vessel, amount)
	if(QDELETED(vessel) || !istype(vessel, /obj/item/reagent_containers) || (vessel != get_active_hand() && vessel != get_inactive_hand()))
		return FALSE
	var/datum/reagent/blood/sample = vessel.reagents?.get_reagent(/datum/reagent/blood)
	return sample && sample.volume >= amount && sample.volume * sample.rite_fraction + 0.0001 >= amount

/proc/chaos_rite_power(choice, datum/chaos_oath/oath)
	switch(choice)
		if("Speech", "Offer skull")
			return 2
		if("Build shrine", "Sacrifice", "Sacrifice Knowledge", "Lead favour rite", "Create Item")
			return 3
		if("Aspect", "Rite of Strength", "Rite of Warding", "Rite of Endurance")
			return 4
		if("Make Rune", "Blood Offering", "Oath of Blood", "Consecrate armour", "Craft Rot", "Craft Flesh", "Craft Plague")
			return 5
		if("Far Speech")
			return oath?.far_speech_power || 6
		if("Share Favour")
			return 12
		if("Far Step", "Hellfire", "Summon Monster VII", "Craft Rod", "Arcane Binding", "Warding Aegis")
			return 15
		if("Elemental Weapon", "Summon Monsters IX")
			return 20
		if("Learn Discipline")
			return 35
		if("Psychic Mastery")
			return 75
	return 0

/mob/living/carbon/human/proc/has_rite_power(cost)
	if(warp_power >= cost)
		return TRUE
	to_chat(src, SPAN_WARNING("You need [cost] Power for this rite."))
	return FALSE

/proc/personal_rite_blood(choice)
	switch(choice)
		if("Rite of Strength")
			return 15
		if("Make Rune", "Far Step", "Speech", "Far Speech", "Aspect", "Hellfire", "Elemental Weapon", "Warding Aegis", "Rite of Warding", "Rite of Endurance")
			return 0
	return null

/mob/living/carbon/human/proc/pay_rite_blood(obj/item/vessel, amount, atom/warp_target, choice, recipe_power = 0)
	var/cost = max(recipe_power, chaos_rite_power(choice, mind?.chaos_oath))
	if(!has_rite_power(cost))
		return FALSE
	var/personal_cost = personal_rite_blood(choice)
	if(isnull(personal_cost) ? amount <= 0 : amount != personal_cost)
		return FALSE
	if(amount)
		if(!holds_rite_blood(vessel, amount))
			to_chat(src, SPAN_WARNING("You no longer hold enough human blood."))
			return FALSE
		var/datum/reagent/blood/sample = vessel.reagents.get_reagent(/datum/reagent/blood)
		var/remaining = sample.volume - amount
		sample.rite_fraction = remaining > 0 ? clamp((sample.volume * sample.rite_fraction - amount) / remaining, 0, 1) : 0
		if(!vessel.reagents.remove_reagent(/datum/reagent/blood, amount))
			return FALSE
	if(cost)
		adjust_warp_power(-cost)
	return !warp_target || !blank_blocks_power(warp_target, psychic_cast = FALSE)

/mob/living/carbon/human/proc/rite_blood(amount)
	for(var/obj/item/vessel in list(get_active_hand(), get_inactive_hand()))
		if(holds_rite_blood(vessel, amount))
			return vessel
	to_chat(src, SPAN_WARNING("Hold a container with at least [amount] units of human blood."))

// Only active invocations watch participants. Leaving and returning still interrupts.
/datum/chaos_invocation
	var/mob/living/carbon/human/leader
	var/obj/decal/cleanable/chaos_circle/circle
	var/datum/chaos_oath/oath
	var/list/participants
	var/mob/living/carbon/human/outsider
	var/mob/living/carbon/human/flesh_patient
	var/client/consenting_player
	var/inducting = FALSE
	var/interruption
	var/summon_damage
	var/summon_action

/datum/chaos_invocation/proc/check_summoning()
	if(!isnull(summon_damage) && leader.next_move != summon_action)
		return FALSE
	var/damage = 0
	for(var/obj/item/organ/external/limb in leader.organs)
		damage += limb.get_damage()
	if(!isnull(summon_damage) && damage > summon_damage)
		return FALSE
	summon_damage = damage
	summon_action = leader.next_move
	return TRUE

/datum/chaos_invocation/proc/watch(mob/living/carbon/human/H)
	LAZYSET(participants, H, H.mind)
	GLOB.moved_event.register(H, src, PROC_REF(interrupt))
	GLOB.destroyed_event.register(H, src, PROC_REF(interrupt))
	GLOB.logged_out_event.register(H, src, PROC_REF(interrupt))

/datum/chaos_invocation/proc/interrupt()
	interruption = "A participant moved or left the rite."

/datum/chaos_invocation/Destroy()
	if(circle?.active_rite == src)
		circle.active_rite = null
	for(var/mob/living/carbon/human/H in participants)
		GLOB.moved_event.unregister(H, src)
		GLOB.destroyed_event.unregister(H, src)
		GLOB.logged_out_event.unregister(H, src)
	participants = null
	circle = null
	leader = null
	outsider = null
	flesh_patient = null
	consenting_player = null
	oath = null
	return ..()

/obj/decal/cleanable/chaos_circle/Destroy()
	QDEL_NULL(active_rite)
	return ..()

/datum/chaos_invocation/proc/valid(atom/target, obj/item/vessel, amount)
	if(QDELETED(src) || interruption || QDELETED(target) || QDELETED(leader))
		return FALSE
	if(!leader.can_lead_rite(oath) || !leader.Adjacent(target))
		interruption = "You can no longer lead this rite."
		return FALSE
	if(!isnull(summon_damage) && !check_summoning())
		interruption = "Your concentration breaks."
		return FALSE
	if(amount && !leader.holds_rite_blood(vessel, amount))
		interruption = "You must keep holding enough human blood."
		return FALSE
	if(!circle)
		return TRUE
	if(circle.active_rite != src || !circle.is_follower(leader.mind))
		return FALSE
	for(var/mob/living/carbon/human/H in participants)
		if(H == leader)
			continue
		var/datum/mind/M = participants[H]
		if(!QDELETED(H) && M && H.mind == M && M.current == H)
			if(H == flesh_patient)
				if(H.loc == circle.loc && H.can_shape_flesh())
					continue
			else if(H == outsider)
				if(consenting_player && H.client == consenting_player && !H.incapacitated() && H.Adjacent(circle) && !H.isSynthetic() && !M.chaos_oath && circle.can_induct(leader.mind))
					continue
				if(!inducting && H.loc == circle.loc && H.eligible_pact_sacrifice() && !H.sacrifice_circle)
					continue
			else if(circle.can_join_favour(H) && M.favour_circle?.resolve() == circle)
				continue
		interruption = "A participant is no longer eligible. The rite ends."
		return FALSE
	return TRUE

/mob/living/carbon/human/proc/chant_rite(atom/target, duration, datum/chaos_oath/oath, obj/item/vessel, amount, list/group, mob/living/carbon/human/outsider, client/consenting_player, finish_time = 3 SECONDS, mob/living/carbon/human/flesh_patient, summoning = FALSE)
	if(QDELETED(target))
		return FALSE
	var/obj/decal/cleanable/chaos_circle/C = target
	if(istype(C) && C.active_rite)
		to_chat(src, SPAN_WARNING("The circle is in use."))
		return FALSE
	var/datum/chaos_invocation/rite = new
	rite.leader = src
	rite.oath = oath
	rite.watch(src)
	if(summoning)
		rite.check_summoning()
	if(istype(C))
		C.active_rite = rite
		rite.circle = C
		for(var/datum/mind/M in group)
			if(M != mind)
				rite.watch(M.current)
		if(flesh_patient && flesh_patient != src)
			rite.flesh_patient = flesh_patient
			rite.watch(flesh_patient)
		if(outsider)
			rite.outsider = outsider
			rite.consenting_player = consenting_player
			rite.inducting = !!consenting_player
			rite.watch(outsider)
	// A deleted caller or an aborted proc must never strand the circle.
	QDEL_IN(rite, duration + 10 SECONDS)
	var/datum/callback/check = new(rite, TYPE_PROC_REF(/datum/chaos_invocation, valid), target, vessel, amount)
	var/success = !do_after_detailed(src, duration, target, DO_DEFAULT | DO_USER_UNIQUE_ACT, continue_check = check)
	if(success && !QDELETED(rite) && invoke(check))
		visible_message(SPAN_WARNING("\The [src] speaks the last words of the rite."))
		success = !do_after_detailed(src, finish_time, target, DO_DEFAULT | DO_USER_UNIQUE_ACT, continue_check = check)
	else
		success = FALSE
	success = success && !QDELETED(rite) && invoke(check)
	if(!success)
		var/reason = rite?.interruption || "The invocation was interrupted."
		for(var/mob/living/carbon/human/H in rite?.participants)
			if(H == src || (H != outsider && H.mind == rite.participants[H]))
				to_chat(H, SPAN_WARNING(reason))
	qdel(check)
	if(!QDELETED(rite))
		qdel(rite)
	return success

/mob/living/carbon/human/proc/bloodpact_rites()
	set name = "Blood Pact Rites"
	set category = "Chaos"
	if(can_perform_rite())
		chaos_rites()

/mob/living/carbon/human/proc/choose_chaos_rite(list/actions)
	var/list/lines = list("Favor: [mind.chaos_oath.favour_progress()]    Power: [warp_power]/[max_warp_power]", "For blood offerings, hold human blood in either hand. The leader pays for the group.")
	var/datum/chaos_oath/nurgle/N = mind.chaos_oath
	if(istype(N))
		lines += "Grandfather's blessings include [N.blessings] infection\s. You resist [10 * N.favour_stage()]% of toxin and radiation damage. You can carry and spread the plagues without falling ill."
		if(N.favour_stage() == 1 && mind.next_blood_offering > world.time)
			lines += "Blood Offering is available in [ceil((mind.next_blood_offering - world.time) / 10)] seconds."
	var/static/list/costs = list("Draw circle" = 5, "Offer skull" = 5, "Build shrine" = 5, "Sacrifice" = 10, "Sacrifice Knowledge" = 10, "Learn Discipline" = 30, "Psychic Mastery" = 50, "Craft Rod" = 20, "Arcane Binding" = 20, "Lead favour rite" = 10, "Share Favour" = 10, "Consecrate armour" = 15, "Oath of Blood" = 20)
	for(var/action in actions)
		if(action == "Blood Offering")
			lines += "Blood Offering (20 human blood, 5 Power). Chant for 15 seconds to gain up to 5 favour. Once every five minutes until Blooded. Failure costs blood and Power."
		else if(action == "Craft Rot" || action == "Craft Flesh" || action == "Craft Plague")
			lines += "[action] requires human blood and Power. Place the listed materials and open bottles of cauldron brew on the circle. Failure costs only blood and Power."
		else if(action == "Create Item")
			lines += "Create Item (from [chaos_rite_power(action)] Power). Choose an item to see its material, blood and Power costs."
		else if(action == "Summon Monster VII" || action == "Summon Monsters IX")
			lines += "[action] ([summon_blood(action)] blood, [chaos_rite_power(action)] Power, [summon_diamonds(action)] diamonds)"
		else if(!isnull(personal_rite_blood(action)))
			var/amount = personal_rite_blood(action)
			var/price = amount ? "[amount] blood, " : ""
			price += "[chaos_rite_power(action, mind.chaos_oath)] Power"
			if(action == "Warding Aegis")
				lines += "[action] ([price], ten minutes). Turns spell projectiles back along their path. The rite risks burns, fire and frost."
			else if(action == mind.chaos_oath.boon_rite || action == "Aspect" || action == "Elemental Weapon")
				lines += "[action] ([price], one hour)"
			else
				lines += "[action] ([price])"
		else if(costs[action])
			lines += "[action] ([costs[action]] blood, [chaos_rite_power(action)] Power)"
	if("Summon Monster VII" in actions)
		lines += "Place the diamonds in one stack on the circle. Both summons take 30 seconds. Moving, fighting or taking a wound breaks the chant. VII calls one warrior, IX calls three. Failure consumes the offering. Success replaces only the warriors of that rite."
	if("Speech" in actions)
		lines += "Speech reaches your faith within Vox range. At [mind.chaos_oath.far_speech_favour] favour, Far Speech replaces it and reaches any distance."
	if("Far Speech" in actions)
		lines += "Far Speech reaches your faith at any distance."
	if("Share Favour" in actions)
		lines += "Share Favour blesses those below Chosen who joined the rite. It takes a heavy toll on your hunger. You can share once an hour."
	if("Sacrifice Knowledge" in actions)
		lines += "Leave one relic, xenos artefact or piece of archeotech on the circle. The offering is destroyed."
	if("Sacrifice" in actions)
		if(mind.is_bloodpact())
			lines += "Place a living player outside Chaos on the circle. Keep them there and stand beside the circle at death. Favor grows for one minute after the chant."
		else
			lines += "Place a living player outside Chaos on the circle. Blue fire will kill them through armour in six seconds. Moving them off the circle breaks the rite."
	if("Elemental Weapon" in actions)
		lines += "For one hour your melee strikes inflict additional burns against las armour. Failure risks burns and warp disturbances."
	if("Hellfire" in actions)
		lines += "Hellfire follows you to the north, south, east and west. It burns allies too. Failure risks burns and warp disturbances."
	if("Learn Discipline" in actions)
		lines += "Learn Discipline takes 30 seconds and [rite_material_names(psyker_rite_materials("Learn Discipline"))]. Failure costs the offering and sanity."
	if("Psychic Mastery" in actions)
		lines += "Psychic Mastery can succeed only once. It takes 45 seconds and [rite_material_names(psyker_rite_materials("Psychic Mastery"))]. Failure costs the offering and raises Perils. Fire or frost may follow even on success."
	if("Arcane Binding" in actions)
		lines += "Arcane Binding requires one suit or helmet and [rite_material_names(arcane_binding_materials())] on the circle. Failure consumes the materials and can burn you."
	if("Consecrate armour" in actions)
		lines += "Place one suit or helmet on the centre tile. The circle consumes it on success."
	if(("Oath of Blood" in actions) || ("Consecrate armour" in actions))
		lines += "Oaths and armour rites can burn you. Oaths and greater armour can bring fire or frost even on success."
	var/choice = input(src, jointext(lines, "\n"), "Chaos Rites") as null|anything in actions
	if(choice && has_rite_power(chaos_rite_power(choice, mind?.chaos_oath)))
		return choice

/datum/chaos_oath/proc/radio_range()
	if(favour >= unlimited_radio_favour)
		return 3
	return favour >= vox_radio_favour ? 2 : 1

/datum/chaos_oath/proc/radio_reaches(datum/chaos_oath/listener, origin, destination, list/levels)
	if(!patron || listener?.patron != patron || !origin || !destination)
		return FALSE
	if(origin == destination)
		return TRUE
	var/reach = min(radio_range(), listener.radio_range())
	return reach == 3 || (reach == 2 && (destination in levels))

/mob/living/carbon/human/proc/can_use_cult_radio(datum/chaos_oath/oath)
	return client && !(client.prefs.muted & MUTE_IC) && !incapacitated() && !isSynthetic() && mind?.current == src && oath?.patron && mind.chaos_oath == oath && (mind in oath.patron.current_antagonists)

/mob/living/carbon/human/proc/can_rename_cultist(datum/chaos_oath/oath)
	if(!oath?.starting_cultist || !oath.owns_oath(src) || round_duration_in_ticks >= 9 MINUTES)
		return FALSE
	if(oath.patron == GLOB.tzeentch_cult)
		return istype(mind.assigned_job, /datum/job/submap/tzeentch)
	if(oath.patron == GLOB.bloodpact)
		return istype(mind.assigned_job, /datum/job/submap/bloodpactmagir) || istype(mind.assigned_job, /datum/job/submap/bloodpactsoldier)
	return FALSE

/mob/living/carbon/human/proc/update_cult_rename()
	if(!can_rename_cultist(mind?.chaos_oath))
		verbs -= /mob/living/carbon/human/proc/rename_cultist
		return
	if(!(/mob/living/carbon/human/proc/rename_cultist in verbs))
		verbs |= /mob/living/carbon/human/proc/rename_cultist
		to_chat(src, SPAN_NOTICE("You may use Rename Character under Chaos during the first nine minutes of the round."))
	// Roundstart characters are equipped before the round clock starts.
	addtimer(new Callback(src, PROC_REF(update_cult_rename)), 9 MINUTES - round_duration_in_ticks)

/mob/living/carbon/human/proc/rename_cultist()
	set name = "Rename Character"
	set category = "Chaos"
	var/datum/chaos_oath/oath = mind?.chaos_oath
	if(stat == DEAD || !can_rename_cultist(oath))
		return
	var/new_name = input(src, "Choose your character's name for this round.", "Rename Character", real_name) as null|text
	if(!isnull(new_name) && !QDELETED(src))
		apply_cult_name(oath, new_name)

/mob/living/carbon/human/proc/apply_cult_name(datum/chaos_oath/oath, new_name)
	if(stat == DEAD || !can_rename_cultist(oath))
		return
	new_name = sanitizeName(new_name)
	if(!new_name)
		to_chat(src, SPAN_WARNING("Invalid name."))
		return
	var/old_name = real_name
	if(fully_replace_character_name(new_name, FALSE))
		SetName(get_visible_name())
		log_game("[key_name(src)] renamed their character from [old_name] to [new_name].")
		to_chat(src, SPAN_NOTICE("Your name is now [real_name]."))

/mob/living/carbon/human/proc/pick_cult_radio_name()
	set name = "Pick Cult Radio Name"
	set category = "Chaos"

	var/datum/chaos_oath/oath = mind?.chaos_oath
	if(!can_use_cult_radio(oath))
		return
	var/alias = sanitize(input(src, "Choose a name of up to 24 characters.", "Cult Radio", oath.radio_name) as null|text, 24)
	if(!alias || QDELETED(src) || !can_use_cult_radio(oath))
		return
	for(var/datum/mind/M in oath.patron.current_antagonists)
		if(M != mind && M.chaos_oath?.radio_name && lowertext(M.chaos_oath.radio_name) == lowertext(alias))
			to_chat(src, SPAN_WARNING("That name is taken."))
			return
	oath.radio_name = alias
	to_chat(src, SPAN_NOTICE("Your cult will hear you as [alias]."))

/mob/living/carbon/human/proc/cult_radio()
	set name = "Cult Radio"
	set category = "Chaos"

	var/datum/chaos_oath/oath = mind?.chaos_oath
	if(!can_use_cult_radio(oath) || world.time < oath.next_radio_message)
		return
	if(!oath.radio_name)
		pick_cult_radio_name()
		if(QDELETED(src) || !can_use_cult_radio(oath) || !oath.radio_name)
			return
	var/reach = oath.radio_range()
	var/distance = reach == 3 ? "unlimited" : (reach == 2 ? "Vox range" : "this level")
	var/message = sanitize(input(src, "Speak as [oath.radio_name] ([distance]). The shorter range applies.", "Cult Radio") as null|text)
	if(!message || QDELETED(src) || !can_use_cult_radio(oath) || !user_acted(client) || world.time < oath.next_radio_message)
		return
	var/turf/site = get_turf(src)
	if(!site)
		return
	oath.next_radio_message = world.time + 1 SECOND
	log_say("[key_name(src)] (Cult Radio, [oath.patron.faction], [oath.radio_name]): [message]")
	var/line = SPAN_DANGER("<b>\[Cult Radio\] [oath.radio_name]</b>: \"[message]\"")
	var/list/levels
	for(var/datum/mind/M in oath.patron.current_antagonists)
		var/mob/living/carbon/human/H = M.current
		if(!istype(H) || !H.client || H.stat == DEAD || H.mind != M || H.isSynthetic())
			continue
		var/turf/T = get_turf(H)
		if(T && T.z != site.z && !levels && min(oath.radio_range(), M.chaos_oath?.radio_range()) == 2)
			levels = GLOB.using_map.vox_broadcast_levels(site.z, HAIL_FREQ, TRUE)
		if(oath.radio_reaches(M.chaos_oath, site.z, T?.z, levels))
			to_chat(H, line)
	for(var/mob/observer/ghost/G in GLOB.player_list)
		to_chat(G, line)

/datum/chaos_oath/proc/speech_rite()
	if(favour >= far_speech_favour)
		return "Far Speech"
	if(favour >= 10)
		return "Speech"

/mob/living/carbon/human/proc/speak_chaos_rite(datum/chaos_oath/oath, choice)
	if(!can_lead_rite(oath) || !oath.patron || choice != oath.speech_rite() || (client.prefs.muted & MUTE_IC))
		return
	var/message = sanitize(input(src, "Whisper to the faithful [choice == "Speech" ? "within Vox range" : "at any distance"].", choice) as null|text)
	if(!message || !can_lead_rite(oath) || choice != oath.speech_rite())
		return
	var/turf/site = loc
	if(!chant_rite(site, 2 SECONDS, oath, null, 0, finish_time = 1 SECOND) || !can_lead_rite(oath) || choice != oath.speech_rite() || loc != site || (client.prefs.muted & MUTE_IC))
		return
	if(!pay_rite_blood(null, 0, src, choice))
		return
	log_say("[key_name(src)] ([choice], [oath.patron.faction]): [message]")
	var/list/levels
	if(choice == "Speech")
		levels = GLOB.using_map.vox_broadcast_levels(site.z, HAIL_FREQ, TRUE)
	var/whisper = SPAN_DANGER("<b>[choice]</b> — A familiar voice whispers, \"[message]\"")
	for(var/datum/mind/M in oath.patron.current_antagonists)
		var/mob/living/carbon/human/listener = M.current
		if(!istype(listener) || !listener.client || listener.stat == DEAD || listener.mind != M || M.chaos_oath?.patron != oath.patron)
			continue
		var/turf/T = get_turf(listener)
		if(T && (!levels || (T.z in levels)))
			to_chat(listener, whisper)
	for(var/obj/item/soul_urn/U as anything in GLOB.soul_urns)
		if(!U.voice?.client)
			continue
		var/turf/T = get_turf(U)
		if(T && (!levels || (T.z in levels)))
			to_chat(U.voice, SPAN_DANGER("Through the wards, [oath.patron.faction]... [whisper]"))

/mob/living/carbon/human/proc/chaos_rites()
	set name = "Chaos Rites"
	set category = "Chaos"
	var/datum/chaos_oath/oath = mind?.chaos_oath
	if(!can_lead_rite(oath) || !oath.circle_type)
		return
	var/list/actions = list("Draw circle")
	var/list/personal = oath.personal_rites()
	actions += personal
	var/speech = oath.speech_rite()
	if(speech)
		actions += speech
	if(mind.is_bloodpact())
		actions += list("Prepare skull", "Build shrine")
	var/obj/decal/cleanable/chaos_circle/C = locate(oath.circle_type) in range(1, src)
	if(C && Adjacent(C))
		actions |= C.rite_actions(mind)
	var/choice = choose_chaos_rite(actions)
	if(!choice || !can_lead_rite(oath))
		return
	if(choice in personal)
		perform_personal_rite(oath, choice)
		return
	switch(choice)
		if("Speech", "Far Speech")
			speak_chaos_rite(oath, choice)
			return
		if("Draw circle")
			var/turf/simulated/floor/T = loc
			if(!istype(T) || (locate(/obj/decal/cleanable/chaos_circle) in range(2, T)))
				to_chat(src, SPAN_WARNING("Find clear flooring at least three tiles from another circle."))
				return
			var/obj/item/vessel = rite_blood(5)
			if(!vessel)
				return
			visible_message(SPAN_NOTICE("\The [src] begins tracing a circle on the floor."))
			if(!chant_rite(T, 10 SECONDS, oath, vessel, 5) || loc != T || (locate(/obj/decal/cleanable/chaos_circle) in range(2, T)))
				return
			if(!pay_rite_blood(vessel, 5))
				return
			new oath.circle_type(T)
			if(prob(50))
				var/hint = "Twenty measures for the oath. The stranger must speak freely."
				if(oath.boon_rite)
					hint = "[oath.boon_rite]. [personal_rite_blood(oath.boon_rite) ? "Fifteen measures of blood. " : ""]Hold still through the last words. The blessing lasts one hour."
				to_chat(src, SPAN_DANGER("<i>You don't recall writing these words inside the circle.<br>[hint]</i>"))
			return
		if("Prepare skull")
			for(var/obj/item/organ/external/head/H in range(1, src))
				if(isturf(H.loc) && Adjacent(H) && !H.owner && H.pact_remains?.available(FALSE))
					prepare_pact_skull(H, H.pact_remains)
					return
			for(var/mob/living/simple_animal/A in range(1, src))
				if(isturf(A.loc) && Adjacent(A) && A.stat == DEAD && A.worthy_pact_beast() && A.pact_record().available(FALSE))
					prepare_pact_skull(A, A.pact_remains)
					return
			to_chat(src, SPAN_WARNING("Lay a severed head or the carcass of a worthy beast at your feet. Only player remains count."))
			return
		if("Build shrine")
			for(var/mob/living/carbon/human/H in range(1, src))
				if(H.stat == DEAD && isturf(H.loc) && Adjacent(H) && !H.isSynthetic() && !H.mind?.is_bloodpact() && H.pact_record().available(TRUE))
					build_pact_shrine(H)
					return
			to_chat(src, SPAN_WARNING("Stand beside an unclaimed corpse. Only player remains count."))
			return
	if(!QDELETED(C))
		C.start_rite(src, choice)

/obj/decal/cleanable/chaos_circle
	var/suit_reward
	var/helmet_reward
	var/patron_id

/obj/decal/cleanable/chaos_circle/khorne
	patron_id = MODE_BLOODPACT
	suit_reward = /obj/item/clothing/suit/armor/grim/cult/bloodpact
	helmet_reward = /obj/item/clothing/head/helmet/flak/chaos/bloodpact

/obj/decal/cleanable/chaos_circle/nurgle
	patron_id = "nurgle"
	suit_reward = /obj/item/clothing/suit/armor/grim/cult/nurgle
	helmet_reward = /obj/item/clothing/head/helmet/flak/chaos/nurgle

/obj/decal/cleanable/chaos_circle/tzeentch
	patron_id = "tzeentch"
	suit_reward = /obj/item/clothing/suit/armor/grim/cult/tzee
	helmet_reward = /obj/item/clothing/head/helmet/flak/chaos/tzeentch

/proc/summon_blood(choice)
	return choice == "Summon Monsters IX" ? 30 : 20

/proc/summon_diamonds(choice)
	return choice == "Summon Monsters IX" ? 22 : 10

/datum/chaos_oath/tzeentch/proc/summon_count(choice)
	if(choice == "Summon Monsters IX" && favour_stage() >= 4)
		return 3
	if(choice == "Summon Monster VII" && favour_stage() >= 3)
		return 1
	return 0

/obj/decal/cleanable/chaos_circle/tzeentch/rite_actions(datum/mind/M)
	. = ..()
	var/datum/chaos_oath/tzeentch/oath = M?.chaos_oath
	if(!istype(oath) || !is_follower(M))
		return
	. += list("Sacrifice", "Sacrifice Knowledge")
	if(length(oath.study_options(M)))
		. += "Learn Discipline"
	if(oath.can_master(M))
		. += "Psychic Mastery"
	if(oath.favour_stage() >= 3)
		. += list("Craft Rod", "Arcane Binding")
	for(var/choice in list("Summon Monster VII", "Summon Monsters IX"))
		if(oath.summon_count(choice))
			. += choice

/proc/rod_materials(rod_type)
	switch(rod_type)
		if(/obj/item/metamagic_rod/empower)
			return list(/obj/item/stack/material/silver = 6, /obj/item/stack/material/gold = 4, /obj/item/stack/material/diamond = 3)
		if(/obj/item/metamagic_rod/maximize)
			return list(/obj/item/stack/material/platinum = 5, /obj/item/stack/material/gold = 5, /obj/item/stack/material/diamond = 4)

/proc/arcane_binding_materials()
	return list(/obj/item/stack/material/silver = 2, /obj/item/stack/material/gold = 2, /obj/item/stack/material/diamond = 1)

/proc/rite_material_names(list/materials)
	var/list/names = list()
	for(var/obj/item/stack/material/path as anything in materials)
		var/material/ingredient = SSmaterials.get_material_by_name(initial(path.default_type))
		var/amount = materials[path]
		names += "[amount] [ingredient.display_name] [amount == 1 ? ingredient.sheet_singular_name : ingredient.sheet_plural_name]"
	return english_list(names)

/obj/decal/cleanable/chaos_circle/proc/valid_ritual_stack(obj/item/stack/material/stack, amount)
	return !QDELETED(stack) && stack.loc == loc && stack.matter_multiplier == 1 && !stack.holographic && !stack.uses_charge && stack.can_use(amount)

/obj/decal/cleanable/chaos_circle/proc/ritual_sheets(list/materials)
	var/list/needed = list()
	for(var/obj/item/stack/material/path as anything in materials)
		needed[initial(path.default_type)] = materials[path]
	var/list/offerings = list()
	for(var/obj/item/stack/material/S in loc)
		if(!valid_ritual_stack(S, 1) || !needed[S.material?.name])
			continue
		var/key = S.material.name
		var/take = min(needed[key], S.get_amount())
		offerings[S] = take
		needed[key] -= take
		if(!needed[key])
			needed -= key
		if(!length(needed))
			return offerings

/obj/decal/cleanable/chaos_circle/tzeentch/proc/craft_rod(mob/living/carbon/human/user)
	var/datum/chaos_oath/tzeentch/oath = user.mind.chaos_oath
	var/list/options = list("Empower Rod" = /obj/item/metamagic_rod/empower, "Maximize Rod" = /obj/item/metamagic_rod/maximize)
	var/list/lines = list("Hold 20 units of human blood. Place the materials on the circle. The rite takes 15 seconds and costs [chaos_rite_power("Craft Rod")] Power. Failure consumes the offering and can burn you.")
	for(var/option in options)
		var/obj/item/metamagic_rod/rod = options[option]
		lines += "\n[option] requires [rite_material_names(rod_materials(rod))].\n[initial(rod.rod_effect)]"
	lines += "\nActivate a rod and keep it in hand. You can use each kind once an hour. Maximize is harder to craft and can bring fire or frost even on success."
	var/choice = input(user, jointext(lines, "\n"), "Craft Rod") as null|anything in options
	if(!choice || QDELETED(src) || !can_join_favour(user) || user.mind.chaos_oath != oath || !("Craft Rod" in rite_actions(user.mind)))
		return
	var/rod_type = options[choice]
	if(craft_offering(user, oath, "Craft Rod", rod_materials(rod_type), rod_type == /obj/item/metamagic_rod/maximize))
		new rod_type(loc)
		visible_message(SPAN_NOTICE("The metal runs together. A rod lies across the circle."))

/obj/decal/cleanable/chaos_circle/tzeentch/proc/arcane_binding(mob/living/carbon/human/user)
	var/datum/chaos_oath/tzeentch/oath = user.mind.chaos_oath
	var/obj/item/clothing/piece = sole_armour()
	if(!piece)
		to_chat(user, SPAN_WARNING("Leave one armoured suit or helmet on the circle."))
		return
	var/list/options = list()
	for(var/key in list("melee", "bullet", "laser", "energy", "bomb", "bio", "rad"))
		if(piece.can_bind_armour(key))
			var/count = piece.bindings?.counts[key] || 0
			var/gain = binding_bonus(key, count + 1) - binding_bonus(key, count)
			options["[capitalize(key)] +[gain] ([count]/3)"] = key
	if(!length(options))
		to_chat(user, SPAN_WARNING("This piece will take no further bindings."))
		return
	var/choice = input(user, "Choose a permanent binding for [piece]. Each adds 25 durability. The rite takes 15 seconds. Failure costs the materials and blood but spares the armour.", "Arcane Binding") as null|anything in options
	var/key = options[choice]
	if(!key || QDELETED(src) || QDELETED(piece) || sole_armour() != piece || !piece.can_bind_armour(key))
		return
	if(!can_join_favour(user) || user.mind.chaos_oath != oath || !("Arcane Binding" in rite_actions(user.mind)))
		return
	if(craft_offering(user, oath, "Arcane Binding", arcane_binding_materials(), FALSE, piece, key))
		if(piece.bind_armour(key))
			visible_message(SPAN_NOTICE("A blue rune burns into \the [piece]."))

/proc/psyker_rite_materials(rite)
	if(rite == "Learn Discipline")
		return arcane_binding_materials()
	if(rite == "Psychic Mastery")
		return list(/obj/item/stack/material/platinum = 5, /obj/item/stack/material/diamond = 4, /obj/item/stack/material/tritium = 1)

/obj/decal/cleanable/chaos_circle/tzeentch/proc/psyker_rite(mob/living/carbon/human/user, rite)
	var/datum/chaos_oath/tzeentch/oath = user.mind.chaos_oath
	var/mastery = rite == "Psychic Mastery"
	var/discipline
	if(!mastery)
		discipline = input(user, "Choose an ordinary discipline to learn.", rite) as null|anything in oath.study_options(user.mind)
		if(!discipline || QDELETED(src) || !can_join_favour(user) || user.mind.chaos_oath != oath || !(discipline in oath.study_options(user.mind)))
			return
	if(!craft_offering(user, oath, rite, psyker_rite_materials(rite), mastery, discipline = discipline))
		return
	if(mastery)
		oath.grant_mastery(user.mind)
	else
		user.learn_discipline(discipline)

/obj/item/reagent_containers/glass/bottle/sacrificial
	name = "sacrificial blood flask"
	desc = "A small glass flask with a narrow neck."
	icon_state = "bottle-3"
	volume = 30
	possible_transfer_amounts = "5;10;15;20;25;30"

/datum/chaos_oath/proc/item_recipes()
	return list(
		/obj/item/reagent_containers/glass/bottle/sacrificial = list(/obj/item/stack/material/glass = 1),
		/obj/item/material/knife/ritual = list(/obj/item/stack/material/steel = 1),
		/obj/item/material/twohanded/ritual_staff = list(/obj/item/stack/material/wood = 2)
	)

/datum/blood_oath/item_recipes()
	. = favour >= create_item_favour ? ..() : list()
	.[/obj/item/book/manual/khorne] = list(/obj/item/stack/material/cloth = 1)

/datum/chaos_oath/tzeentch/item_recipes()
	. = ..()
	.[/obj/item/book/manual/tzeentch] = list(/obj/item/stack/material/cloth = 1)
	.[/obj/item/material/twohanded/ritual_staff/crescent] = list(/obj/item/stack/material/steel = 2, /obj/item/stack/material/gold = 1)
	.[/obj/item/material/twohanded/ritual_staff/lunar] = list(/obj/item/stack/material/wood = 2, /obj/item/stack/material/silver = 1)

/obj/decal/cleanable/chaos_circle/proc/craft_materials(list/materials, tome)
	var/list/offerings = ritual_sheets(materials)
	if(offerings || !tome)
		return offerings
	for(var/obj/item/reagent_containers/glass/rag/R in loc)
		if(!QDELETED(R) && !R.holographic && !R.anchored)
			return list(R)
	for(var/obj/item/paper/P in loc)
		if(!QDELETED(P) && !P.holographic && !P.anchored)
			return list(P)

/obj/decal/cleanable/chaos_circle/proc/create_item(mob/living/carbon/human/user)
	var/datum/chaos_oath/oath = user.mind.chaos_oath
	var/list/recipes = oath.item_recipes()
	var/list/options = list()
	for(var/obj/product as anything in recipes)
		options[initial(product.name)] = product
	var/prompt = "Choose an item to see its cost."
	if(istype(oath, /datum/chaos_oath/nurgle))
		prompt += " More patterns unlock at 15, 25, 30 and 40 favour."
	var/choice = input(user, prompt, "Create Item") as null|anything in options
	var/product_type = options[choice]
	if(!product_type || !can_join_favour(user) || user.mind.chaos_oath != oath)
		return
	var/list/materials = recipes[product_type]
	var/fill = product_type == /obj/item/reagent_containers/glass/bottle/sacrificial ? 30 : 0
	var/list/special = plague_forging_recipes()[product_type]
	var/turf/site = get_turf(src)
	if(special)
		if(product_type == /obj/machinery/chemical_dispenser/plague)
			site = null
			for(var/turf/simulated/floor/T in orange(1, src))
				if(clear_brewing_site(T))
					site = T
					break
		if(!can_forge_plague_item(user, product_type, site))
			return
	var/tome = ispath(product_type, /obj/item/book/manual)
	var/offering = tome ? "one rag, sheet of paper or cloth sheet" : rite_material_names(materials)
	var/price = "Place [offering] on the circle. Hold [(special ? special["blood"] : 5) + fill] units of human blood. The rite costs [special ? special["power"] : chaos_rite_power("Create Item")] Power."
	if(special)
		price += " The chant takes [special["duration"] / 10] seconds. A successful forging puts all plague forging on hold for ten minutes."
	if(ispath(product_type, /obj/item/melee/rot))
		price += " The reservoir comes empty. Fill it with Nurgle's Rot."
	if(product_type == /obj/item/plague_grenade)
		price += " Hold an open glass bottle in your other hand. All its contents go into the grenade."
	if(fill)
		price += " [fill] units go into the flask."
	if(!tome)
		price += istype(oath, /datum/chaos_oath/nurgle) ? " Failure costs only blood and Power." : " Failure consumes the offering."
	if(alert(user, price, "Create [choice]", "Create", "Cancel") != "Create")
		return
	if(!can_join_favour(user) || user.mind.chaos_oath != oath || !("Create Item" in rite_actions(user.mind)))
		return
	var/list/sample = list()
	if(!craft_offering(user, oath, "Create Item", materials, FALSE, flask_fill = fill, bottled = sample, product = product_type, site = site))
		return
	if(special)
		user.mind.next_plague_forging = world.time + 10 MINUTES
	var/obj/reward = new product_type(site)
	if(istype(reward, /obj/item/plague_grenade))
		var/obj/item/plague_grenade/G = reward
		G.fill_from(sample["payload"])
	if(istype(reward, /obj/machinery/chemical_dispenser/plague))
		var/datum/chaos_oath/nurgle/N = oath
		N.achievement(user, product_type)
	if(fill)
		reward.reagents.add_reagent(/datum/reagent/blood, fill, sample)
	to_chat(user, SPAN_NOTICE("You have made \a [reward]."))

/obj/decal/cleanable/chaos_circle/proc/craft_offering(mob/living/carbon/human/user, datum/chaos_oath/oath, rite, list/materials, powerful, obj/item/clothing/piece, key, discipline, flask_fill = 0, list/bottled, product, turf/site)
	var/blood = discipline ? 30 : (rite == "Psychic Mastery" ? 50 : 20)
	var/duration = discipline ? 27 SECONDS : (rite == "Psychic Mastery" ? 42 SECONDS : 12 SECONDS)
	var/price = chaos_rite_power(rite)
	var/list/special = product ? plague_forging_recipes()[product] : null
	if(special)
		blood = special["blood"]
		price = special["power"]
		duration = special["duration"]
	else if(rite == "Create Item")
		blood = 5 + flask_fill
		duration = 5 SECONDS
	var/tome = rite == "Create Item" && ispath(product, /obj/item/book/manual)
	var/list/offerings = materials ? craft_materials(materials, tome) : null
	if(!offerings)
		to_chat(user, SPAN_WARNING("The offering is incomplete."))
		return
	var/obj/item/vessel = user.rite_blood(blood)
	if(!vessel || !user.has_rite_power(price))
		return
	if(product == /obj/item/plague_grenade)
		bottled["payload"] = user.grenade_offering(vessel)
		if(!bottled["payload"])
			return
	if(!user.chant_rite(src, duration, oath, vessel, blood))
		return
	if(QDELETED(src) || !can_join_favour(user) || user.mind.chaos_oath != oath || !(rite in rite_actions(user.mind)))
		return
	if(rite == "Create Item" && istype(oath, /datum/blood_oath) && !(product in oath.item_recipes()))
		return
	if(product == /obj/item/plague_grenade && (!bottled["payload"] || user.grenade_offering(vessel) != bottled["payload"]))
		return
	if(special && !can_forge_plague_item(user, product, site))
		return
	if(discipline)
		var/datum/chaos_oath/tzeentch/student = oath
		if(!istype(student) || !(discipline in student.study_options(user.mind)))
			return
	if(key && (QDELETED(piece) || sole_armour() != piece || !piece.can_bind_armour(key)))
		to_chat(user, SPAN_WARNING("The armour on the circle has changed."))
		return
	var/obj/item/original = tome ? offerings[1] : null
	offerings = craft_materials(materials, tome)
	if(!offerings || (tome && offerings[1] != original))
		to_chat(user, SPAN_WARNING("The offering is incomplete."))
		return
	if(flask_fill)
		if(!user.holds_rite_blood(vessel, blood))
			return
		var/datum/reagent/blood/sample = vessel.reagents.get_reagent(/datum/reagent/blood)
		bottled += sample.get_data()
		bottled["rite_fraction"] = 1
	if(!user.pay_rite_blood(vessel, blood, null, rite, price))
		return
	if(tome)
		if(istype(original, /obj/item/stack/material))
			var/obj/item/stack/material/cloth = original
			return cloth.use(1)
		qdel(original)
		return TRUE
	var/nurgle_item = rite == "Create Item" && istype(oath, /datum/chaos_oath/nurgle)
	if(nurgle_item && (user.blank_blocks_power(src, TRUE) || !oath.rite_check(src, user, powerful)))
		return FALSE
	for(var/obj/item/stack/material/S in offerings)
		if(!S.use(offerings[S]))
			return
	if(nurgle_item)
		return TRUE
	if(user.blank_blocks_power(src, TRUE))
		return FALSE
	if(oath.rite_check(src, user, powerful))
		return TRUE
	if(discipline)
		user.adjust_sanity(-10)
	else if(rite == "Psychic Mastery")
		user.add_perils(15)
	return FALSE

/obj/decal/cleanable/chaos_circle/tzeentch/proc/summon_tiles()
	var/list/tiles = list()
	for(var/turf/simulated/floor/T in orange(1, src))
		if(!psi_step_clear(loc, T) || (locate(/mob/living) in T) || (locate(/obj/psi_flame_wall) in T))
			continue
		if(!is_blocked_turf(T))
			tiles += T
	return tiles

/obj/decal/cleanable/chaos_circle/tzeentch/proc/valid_diamonds(obj/item/stack/material/stack, amount)
	return valid_ritual_stack(stack, amount) && stack.material?.name == MATERIAL_DIAMOND

/obj/decal/cleanable/chaos_circle/tzeentch/proc/summon_warriors(mob/living/carbon/human/user, choice)
	var/datum/chaos_oath/tzeentch/oath = user.mind.chaos_oath
	if(!istype(oath) || !can_join_favour(user))
		return
	var/count = oath.summon_count(choice)
	if(!count || !user.has_rite_power(chaos_rite_power(choice)))
		return
	var/diamonds = summon_diamonds(choice)
	var/obj/item/stack/material/offering
	for(var/obj/item/stack/material/stack in loc)
		if(valid_diamonds(stack, diamonds))
			offering = stack
			break
	if(!offering)
		to_chat(user, SPAN_WARNING("Place at least [diamonds] diamonds in one stack on the circle."))
		return
	if(length(summon_tiles()) < count)
		to_chat(user, SPAN_WARNING("Leave [count] clear floor tile\s around the circle."))
		return
	var/blood = summon_blood(choice)
	var/obj/item/vessel = user.rite_blood(blood)
	var/finish_time = 3 SECONDS
	if(!vessel || !user.chant_rite(src, 30 SECONDS - finish_time, oath, vessel, blood, finish_time = finish_time, summoning = TRUE))
		return
	if(!can_join_favour(user) || user.mind.chaos_oath != oath || oath.summon_count(choice) != count)
		return
	var/list/tiles = summon_tiles()
	if(!valid_diamonds(offering, diamonds) || length(tiles) < count)
		to_chat(user, SPAN_WARNING("The offering has changed or the way is blocked."))
		return
	if(!user.pay_rite_blood(vessel, blood, null, choice) || !offering.use(diamonds))
		return
	if(user.blank_blocks_power(src, TRUE) || !oath.rite_check(src, user, TRUE, FALSE))
		return
	visible_message(SPAN_DANGER("The diamonds crack. Hooked blades part the air above the circle."))
	oath.call_warriors(user, tiles, choice)
	oath.warp_disturbance(src, user, 2)
	to_chat(user, SPAN_NOTICE("Say 'follow' to call them to you or 'stay' to guard their posts. Say 'attack' and point at a target within five seconds, even one sworn to Chaos."))

/datum/chaos_oath/tzeentch/proc/call_warriors(mob/living/carbon/human/user, list/tiles, choice)
	var/count = summon_count(choice)
	if(!count || length(tiles) < count)
		return
	release_warriors(choice)
	for(var/i = 1 to count)
		var/mob/living/simple_animal/hostile/daemon/warp_beak/D = new(pick_n_take(tiles))
		D.bind_warrior(user, src, choice)

/obj/decal/cleanable/chaos_circle/slaanesh
	patron_id = "slaanesh"

/obj/decal/cleanable/chaos_circle/proc/can_induct(datum/mind/M)
	return is_follower(M)

/datum/chaos_oath/proc/personal_rites()
	return boon_rite ? list(boon_rite) : list()

/datum/chaos_oath/tzeentch/personal_rites()
	. = ..()
	if(favour_stage() >= 3)
		. += "Warding Aegis"

/mob/living/carbon/human/var/warding_aegis_expires

/mob/living/carbon/human/proc/has_warding_aegis()
	return warding_aegis_expires && REALTIMEOFDAY < warding_aegis_expires && stat != DEAD && !isSynthetic() && istype(mind?.chaos_oath, /datum/chaos_oath/tzeentch)

/mob/living/carbon/human/proc/flash_warding_aegis()
	if(is_cloaked())
		return
	var/list/witnesses = list()
	for(var/mob/M in viewers(src))
		if(M.client)
			witnesses += M.client
	if(!length(witnesses))
		return
	var/image/flash = image('icons/map_project/port/arcane_bindings.dmi', src, "aegis_flash", ABOVE_HUMAN_LAYER)
	flash.appearance_flags = DEFAULT_APPEARANCE_FLAGS | RESET_COLOR
	flick_overlay(flash, witnesses, 4)
	animate(flash, alpha = 0, time = 4)

/mob/living/carbon/human/proc/apply_warding_aegis()
	warding_aegis_expires = REALTIMEOFDAY + 10 MINUTES
	queue_icon_update()
	to_chat(src, SPAN_NOTICE("A thin blue shell closes around you."))

/mob/living/carbon/human/proc/end_warding_aegis()
	if(warding_aegis_expires)
		warding_aegis_expires = null
		queue_icon_update()
		to_chat(src, SPAN_NOTICE("The blue shell fades."))

/datum/blood_oath/personal_rites()
	. = ..()
	. += "Aspect"
	if(favour_stage() >= 4)
		. += "Hellfire"
	if(favour >= 100)
		. += "Elemental Weapon"

/obj/decal/cleanable/chaos_circle/proc/rite_actions(datum/mind/M)
	var/list/actions = favour_actions(M)
	if(!is_follower(M))
		return actions
	actions += M.chaos_oath.personal_rites()
	if(M.is_bloodpact() || M.chaos_oath.favour >= M.chaos_oath.create_item_favour)
		actions += "Create Item"
	if(M.is_bloodpact())
		actions += list("Offer skull", "Sacrifice")
	if(suit_reward)
		actions += "Consecrate armour"
	if(can_induct(M))
		actions += "Oath of Blood"
	return actions

/obj/decal/cleanable/chaos_circle/proc/start_rite(mob/living/carbon/human/user, choice)
	if(!can_join_favour(user) || !(choice in rite_actions(user.mind)))
		return
	if(choice in user.mind.chaos_oath.personal_rites())
		user.perform_personal_rite(user.mind.chaos_oath, choice)
		return
	if(handle_favour_rite(user, choice))
		return
	if(active_rite)
		to_chat(user, SPAN_WARNING("The circle is in use."))
		return
	if(choice in list("Blood Offering", "Craft Rot", "Craft Flesh", "Craft Plague"))
		var/obj/decal/cleanable/chaos_circle/nurgle/N = src
		if(choice == "Blood Offering")
			N.offer_blood(user)
		else
			N.craft(user, choice)
		return
	if(choice == "Create Item")
		create_item(user)
		return
	if(choice in list("Summon Monster VII", "Summon Monsters IX", "Craft Rod", "Arcane Binding", "Learn Discipline", "Psychic Mastery", "Sacrifice Knowledge"))
		var/obj/decal/cleanable/chaos_circle/tzeentch/C = src
		if(istype(C))
			if(choice == "Sacrifice Knowledge")
				C.sacrifice_knowledge(user)
			else if(choice == "Learn Discipline" || choice == "Psychic Mastery")
				C.psyker_rite(user, choice)
			else if(choice == "Arcane Binding")
				C.arcane_binding(user)
			else if(choice == "Craft Rod")
				C.craft_rod(user)
			else
				C.summon_warriors(user, choice)
		return
	if(choice == "Oath of Blood")
		offer_oath(user)
		return
	if(choice == "Consecrate armour")
		consecrate_armour(user)
	else if(choice == "Sacrifice" || user.mind.is_bloodpact())
		perform_offering(user, choice)

/mob/living/carbon/human/proc/perform_personal_rite(datum/chaos_oath/oath, choice)
	if(!can_lead_rite(oath) || !(choice in oath.personal_rites()))
		return
	var/datum/blood_oath/pact = oath
	var/aspect
	if(choice == "Aspect")
		aspect = input(src, "Overlord improves accuracy and evasion. Berserk grants speed and melee damage. Wrath dulls pain and reduces damage. A new aspect replaces the old one.", "Aspect") as null|anything in list("Overlord", "Berserk", "Wrath")
		if(!aspect || !can_lead_rite(oath) || !istype(pact) || !pact.aspect_modifiers(aspect))
			return
	var/greater = choice == "Hellfire" || choice == "Elemental Weapon" || choice == "Warding Aegis"
	var/amount = personal_rite_blood(choice)
	var/obj/item/vessel = amount ? rite_blood(amount) : null
	var/turf/site = loc
	var/duration = greater ? 6 SECONDS : 3 SECONDS
	if(isnull(amount) || (amount && !vessel) || !chant_rite(site, duration, oath, vessel, amount, finish_time = 1 SECOND) || loc != site || !(choice in oath.personal_rites()))
		return
	var/list/tiles
	if(choice == "Hellfire")
		tiles = pact_hellfire_tiles(site)
		if(!length(tiles))
			to_chat(src, SPAN_WARNING("There is no room for the flames."))
			return
	if(!pay_rite_blood(vessel, amount, src, choice))
		return
	if(greater && !oath.rite_check(src, src, TRUE, choice != "Hellfire"))
		return
	if(choice == "Hellfire")
		visible_message(SPAN_DANGER("Flames erupt around [src]!"))
		playsound(site, 'sound/effects/psi/vanderlin/incendiary (1).ogg', 60, TRUE)
		new /datum/pact_hellfire(src, oath.favour_stage() >= 5 ? PSI_RANK_GAMMA : PSI_RANK_DELTA, tiles)
	else if(choice == "Warding Aegis")
		apply_warding_aegis()
	else if(choice == "Elemental Weapon")
		apply_elemental_weapon(pact)
	else if(aspect)
		apply_pact_aspect(pact, aspect)
	else
		apply_chaos_boon(oath)
		to_chat(src, SPAN_NOTICE("[oath.boon_hint] The blessing lasts one hour from now."))

/obj/decal/cleanable/chaos_circle/tzeentch/proc/knowledge_offering()
	var/obj/item/offering
	for(var/obj/item/I in loc)
		if(QDELETED(I) || I.anchored || I.knowledge_favour <= 0)
			continue
		if(offering)
			return
		offering = I
	return offering

/obj/decal/cleanable/chaos_circle/tzeentch/proc/sacrifice_knowledge(mob/living/carbon/human/user)
	var/datum/chaos_oath/tzeentch/oath = user.mind.chaos_oath
	var/obj/item/I = knowledge_offering()
	if(!I)
		to_chat(user, SPAN_WARNING("Leave one worthy offering on the circle."))
		return
	var/obj/item/vessel = user.rite_blood(10)
	if(!vessel)
		return
	user.visible_message(SPAN_WARNING("[user] begins the rite over [I]."))
	if(!user.chant_rite(src, 7 SECONDS, oath, vessel, 10) || QDELETED(src) || !can_join_favour(user) || user.mind.chaos_oath != oath)
		return
	if(QDELETED(I) || knowledge_offering() != I)
		to_chat(user, SPAN_WARNING("The offering has changed."))
		return
	if(!user.pay_rite_blood(vessel, 10, src, "Sacrifice Knowledge"))
		return
	var/gain = I.knowledge_favour
	log_and_message_admins("[key_name(user)] sacrificed [I] ([I.type]) to Tzeentch.", user)
	visible_message(SPAN_DANGER("Blue flames consume [I]."))
	knowledge_flame(loc, 2 SECONDS)
	qdel(I)
	oath.reward(gain, "The last of the ashes settles.", user)

/proc/knowledge_flame(turf/site, duration)
	var/obj/temporary/fire = new(site, duration, 'icons/effects/fire.dmi', "3")
	fire.layer = FIRE_LAYER
	fire.color = list(0.05,0.4,1, 0.1,0.55,0.2, 0.85,0.05,0, 0,0,0)
	fire.set_light(3, 0.8, "#278cff")
	return fire

/obj/decal/cleanable/chaos_circle/proc/only_sacrifice(mob/living/carbon/human/victim)
	if(QDELETED(victim) || victim.loc != loc || !victim.eligible_pact_sacrifice() || victim.sacrifice_circle?.resolve())
		return FALSE
	for(var/mob/living/carbon/human/H in loc)
		if(H != victim && H.eligible_pact_sacrifice())
			return FALSE
	return TRUE

/obj/decal/cleanable/chaos_circle/proc/perform_offering(mob/living/carbon/human/user, choice)
	var/datum/chaos_oath/oath = user.mind.chaos_oath
	switch(choice)
		if("Sacrifice")
			if(user.led_sacrifice?.resolve())
				to_chat(user, SPAN_WARNING("You already have a marked offering."))
				return
			var/mob/living/carbon/human/victim
			for(var/mob/living/carbon/human/H in loc)
				if(!H.eligible_pact_sacrifice())
					continue
				if(victim || H.sacrifice_circle?.resolve())
					to_chat(user, SPAN_WARNING("The circle takes only one offering at a time."))
					return
				victim = H
			if(!victim)
				to_chat(user, SPAN_WARNING("There is no living outsider to offer here."))
				return
			var/datum/mind/offering = victim.mind
			var/obj/item/vessel = user.rite_blood(10)
			if(!vessel || !user.chant_rite(src, 7 SECONDS, oath, vessel, 10, outsider = victim))
				return
			if(!only_sacrifice(victim) || victim.mind != offering || user.led_sacrifice?.resolve())
				to_chat(user, SPAN_WARNING("The original offering must remain alone on the circle."))
				return
			if(!user.pay_rite_blood(vessel, 10, victim, choice))
				return
			if(victim.sacrifice_circle)
				victim.end_pact_sacrifice()
			victim.sacrifice_circle = weakref(src)
			victim.sacrifice_leader = weakref(user.mind)
			victim.sacrifice_mind = weakref(offering)
			victim.sacrifice_started = world.time
			victim.sacrifice_oath = weakref(oath)
			user.led_sacrifice = weakref(victim)
			GLOB.destroyed_event.register(src, victim, TYPE_PROC_REF(/mob/living/carbon/human, end_pact_sacrifice))
			GLOB.moved_event.register(victim, victim, TYPE_PROC_REF(/mob/living/carbon/human, end_pact_sacrifice))
			GLOB.logged_out_event.register(victim, victim, TYPE_PROC_REF(/mob/living/carbon/human, end_pact_sacrifice))
			if(istype(oath, /datum/chaos_oath/tzeentch))
				victim.visible_message(SPAN_DANGER("Blue flames engulf [victim]!"))
				to_chat(victim, SPAN_DANGER("Get off the circle or the flames will kill you!"))
				victim.sacrifice_fire = knowledge_flame(loc, 8 SECONDS)
				addtimer(new Callback(victim, TYPE_PROC_REF(/mob/living/carbon/human, burn_offering), victim.sacrifice_fire, 6), 1 SECOND)
				return
			blood_splatter(loc, victim, TRUE)
			victim.visible_message(SPAN_DANGER("Blood gathers in the grooves of the circle beneath [victim]."))
			to_chat(user, SPAN_NOTICE("The offering is marked. Moving it off the circle breaks the rite."))
		if("Offer skull")
			var/obj/item/fluff_items/skull/bloodpact/S = user.get_active_hand()
			if(!istype(S) || !S.player_skull)
				to_chat(user, SPAN_WARNING("Hold a prepared player skull in your active hand and blood in the other."))
				return
			var/obj/item/vessel = user.rite_blood(5)
			if(!vessel || !user.chant_rite(src, 5 SECONDS, oath, vessel, 5) || QDELETED(S) || !S.player_skull || user.get_active_hand() != S)
				return
			if(!user.pay_rite_blood(vessel, 5, src, choice) || !user.drop_from_inventory(S))
				return
			qdel(S)
			oath.reward(3, "The skull crumbles to dust.", user)

/proc/pact_hellfire_tiles(turf/centre, list/flames)
	var/list/tiles = list()
	for(var/direction in GLOB.cardinal)
		var/turf/T = get_step(centre, direction)
		if(!istype(T, /turf/simulated/floor) || !psi_step_clear(centre, T))
			continue
		var/obj/psi_flame_wall/fire = locate() in T
		if(!fire || (flames && (fire in flames)))
			tiles += T
	return tiles

/obj/psi_flame_wall/pact
	var/mob/living/carbon/human/caster

/obj/psi_flame_wall/pact/burn(mob/living/L)
	if(L != caster)
		return ..()

/datum/pact_hellfire
	var/mob/living/carbon/human/caster
	var/grade
	var/list/flames = list()
	var/flame_limit = 4

/datum/pact_hellfire/New(mob/living/carbon/human/user, rank, list/tiles)
	..()
	caster = user
	grade = rank
	GLOB.moved_event.register(caster, src, PROC_REF(follow_caster))
	GLOB.death_event.register(caster, src, PROC_REF(qdel_self))
	GLOB.destroyed_event.register(caster, src, PROC_REF(qdel_self))
	QDEL_IN(src, (grade == PSI_RANK_GAMMA ? 10 : 8) SECONDS)
	place_flames(tiles)

/datum/pact_hellfire/proc/follow_caster()
	if(!isturf(caster.loc))
		qdel(src)
		return
	place_flames(pact_hellfire_tiles(caster.loc, flames))

/datum/pact_hellfire/proc/place_flames(list/tiles)
	var/list/spare = list()
	for(var/obj/psi_flame_wall/pact/F in flames.Copy())
		if(QDELETED(F))
			// Quenched flames stay out for the rest of the rite.
			flame_limit--
			flames -= F
		else if(F.loc in tiles)
			tiles -= F.loc
		else
			spare += F
	for(var/turf/T in tiles)
		if(length(spare))
			var/obj/psi_flame_wall/pact/F = spare[length(spare)]
			spare.len--
			F.forceMove(T)
			T.hotspot_expose(1000, 150)
			F.Process()
		else if(length(flames) < flame_limit)
			var/obj/psi_flame_wall/pact/F = new(T, grade)
			F.caster = caster
			flames += F
	flames -= spare
	QDEL_NULL_LIST(spare)

/datum/pact_hellfire/Destroy()
	GLOB.moved_event.unregister(caster, src)
	GLOB.death_event.unregister(caster, src)
	GLOB.destroyed_event.unregister(caster, src)
	caster = null
	QDEL_NULL_LIST(flames)
	return ..()

/datum/chaos_oath/proc/rite_chance(willpower, supported, powerful, bonus = 0)
	var/skill = clamp(willpower, SKILL_UNSKILLED, SKILL_PRIMARIS) - SKILL_UNSKILLED
	return clamp(50 + round(favour * 0.4, 1) + 5 * skill + (supported ? 10 : 0) - (powerful ? 10 : 0) + bonus, 5, 95)

/datum/chaos_oath/proc/in_rite_room(atom/origin, turf/simulated/T)
	var/turf/simulated/centre = get_turf(origin)
	return istype(T) && istype(centre) && get_area(T) == get_area(centre) && T.zone == centre.zone

/datum/chaos_oath/proc/has_support(atom/origin, mob/living/carbon/human/user)
	for(var/mob/living/carbon/human/H in view(7, origin))
		if(H != user && H.client && H.mind?.current == H && !H.isSynthetic() && H.mind.chaos_oath?.circle_type == circle_type && !H.incapacitated() && in_rite_room(origin, H.loc))
			return TRUE
	return FALSE

/datum/chaos_oath/proc/warp_disturbance(atom/origin, mob/living/carbon/human/user, count)
	if(prob(50) && user.warp_chill())
		return
	var/list/tiles = list()
	for(var/turf/simulated/floor/T in view(5, origin))
		if(!in_rite_room(origin, T) || T.density || (locate(/obj/psi_flame_wall) in T) || (locate(/mob/living) in T))
			continue
		tiles += T
	if(!length(tiles))
		if(!user.warp_chill())
			psi_flame(get_turf(origin))
		return
	origin.visible_message(SPAN_DANGER("Warp fire breaks out around [origin]!"))
	count = min(count, length(tiles))
	for(var/i = 1 to count)
		var/turf/T = pick_n_take(tiles)
		var/obj/psi_flame_wall/fire = new(T, PSI_RANK_DELTA)
		fire.burn_damage = 6
		fire.color = "#af75ff"
		QDEL_IN(fire, 4 SECONDS)

/datum/chaos_oath/proc/rite_check(atom/origin, mob/living/carbon/human/user, powerful = FALSE, disturb_on_success = TRUE)
	var/chance = rite_chance(user.get_scaled_skill(SKILL_WILLPOWER), has_support(origin, user), powerful, user.physiology_bonus("rite_success"))
	if(prob(chance))
		if(powerful && disturb_on_success)
			warp_disturbance(origin, user, 2)
		return TRUE
	to_chat(user, SPAN_DANGER(origin == user ? "The rite has failed." : "The blood boils away. The rite has failed."))
	user.Stun(powerful ? 4 : 2)
	user.apply_damage(powerful ? 10 : 5, DAMAGE_BURN, BP_CHEST)
	if(powerful || prob(30))
		warp_disturbance(origin, user, 3)
	return FALSE

/obj/decal/cleanable/chaos_circle/proc/can_convert(mob/living/carbon/human/H)
	var/datum/antagonist/patron = GLOB.all_antag_types_[patron_id]
	return !QDELETED(H) && H.client && !H.incapacitated() && isturf(H.loc) && H.Adjacent(src) && H.can_take_chaos_oath() && patron?.can_become_antag(H.mind)

/obj/decal/cleanable/chaos_circle/proc/offer_oath(mob/living/carbon/human/user)
	var/datum/mind/leader = user.mind
	var/datum/chaos_oath/oath = leader.chaos_oath
	var/obj/item/vessel = user.rite_blood(20)
	if(!vessel || !can_induct(leader))
		return
	var/list/candidates = list()
	for(var/mob/living/carbon/human/H in range(1, src))
		if(can_convert(H))
			candidates += H
	if(!length(candidates))
		to_chat(user, SPAN_WARNING("No eligible initiate stands beside the circle."))
		return
	var/mob/living/carbon/human/recruit = input(user, "Who will swear the oath?") as null|anything in candidates
	if(!recruit || QDELETED(src) || active_rite || !can_convert(recruit) || !can_join_favour(user) || user.mind != leader || !can_induct(leader) || !user.holds_rite_blood(vessel, 20))
		return
	var/datum/mind/initiate = recruit.mind
	var/client/consenting_player = recruit.client
	var/datum/antagonist/patron = GLOB.all_antag_types_[patron_id]
	var/title = patron_id == MODE_BLOODPACT ? "the Blood Pact" : patron.faction
	var/expiry = world.time + 1 MINUTE
	if(alert(recruit, "Swear the Oath of Blood to [title]? You will become an antagonist and keep your job, equipment and skills.", "Oath of Blood", "Refuse", "Swear") != "Swear")
		return
	if(QDELETED(src) || QDELETED(user) || active_rite || world.time > expiry || !can_convert(recruit) || recruit.mind != initiate || !consenting_player || recruit.client != consenting_player || user.mind != leader || !can_join_favour(user) || !can_induct(leader) || !user.holds_rite_blood(vessel, 20))
		return
	var/turf/position = recruit.loc
	var/completed = user.chant_rite(src, 15 SECONDS, oath, vessel, 20, outsider = recruit, consenting_player = consenting_player)
	if(QDELETED(src))
		return
	if(!completed || QDELETED(recruit) || recruit.loc != position || !can_join_favour(user) || user.mind != leader || !can_induct(leader) || !can_convert(recruit) || recruit.mind != initiate || !consenting_player || recruit.client != consenting_player)
		return
	if(!user.pay_rite_blood(vessel, 20, recruit, "Oath of Blood") || !oath.rite_check(src, user, TRUE))
		return
	var/converted
	if(patron == GLOB.bloodpact)
		converted = GLOB.bloodpact.induct(recruit, "You have sworn the Oath of Blood.")
	else if(istype(patron, /datum/antagonist/chaos_follower))
		var/datum/antagonist/chaos_follower/cult = patron
		converted = cult.induct(recruit)
	if(converted)
		oath.reward(4, "A new voice joins the faithful.", user)
		log_and_message_admins("Inducted [key_name(recruit)] as [patron.role_text].", user)

// Use catalogue values before markups. Items in pockets never contribute to the offering.
/obj/decal/cleanable/chaos_circle/proc/armour_result(obj/item/clothing/item)
	if(QDELETED(item) || item.bindings || item.armor_wear >= item.armor_durability() || item.armor?["bullet"] < ARMOR_BALLISTIC_FLAK - 2)
		return
	if(istype(item, /obj/item/clothing/suit/armor/grim/cult) || istype(item, /obj/item/clothing/head/helmet/flak/chaos))
		return
	for(var/obj/item/I in item.contents)
		if(length(I.contents) || !(istype(I, /obj/item/clothing/accessory/armor_plate) || istype(I, /obj/item/storage/internal/pockets)))
			return
	var/worth = get_value(item)
	if(istype(item, /obj/item/clothing/head/helmet))
		if(!helmet_reward || length(item.accessories) || worth < max(get_value(/obj/item/clothing/head/helmet/flak), get_value(helmet_reward)))
			return
		if(worth >= get_value(/obj/item/clothing/head/helmet/flak/carapace))
			if(patron_id == MODE_BLOODPACT)
				return /obj/item/clothing/head/helmet/flak/chaos/bloodpact/masterwork
			if(patron_id == "tzeentch")
				return /obj/item/clothing/head/helmet/flak/chaos/tzeentch/masterwork
		return helmet_reward
	var/obj/item/clothing/suit/armor/suit = item
	if(!istype(suit) || !suit_reward || suit.power_armour_grade || worth < max(get_value(/obj/item/clothing/suit/armor/grim/cadian), get_value(suit_reward)))
		return
	var/obj/item/clothing/accessory/armor_plate/plate = locate() in suit.accessories
	if((ACCESSORY_SLOT_ARMOR_CHEST in suit.valid_accessory_slots) && !plate)
		return
	if(length(suit.accessories) > (plate ? 1 : 0))
		return
	if(plate && (plate.armor_wear >= plate.armor_durability() || get_value(plate) < get_value(/obj/item/clothing/accessory/armor_plate/flak)))
		return
	if(worth >= get_value(/obj/item/clothing/suit/armor/grim/cadian/carapace) && (!plate || get_value(plate) >= get_value(/obj/item/clothing/accessory/armor_plate/carapace)))
		if(patron_id == MODE_BLOODPACT)
			return /obj/item/clothing/suit/armor/grim/cult/bloodpact/masterwork
		if(patron_id == "nurgle")
			return /obj/item/clothing/suit/armor/grim/cult/nurgleheavy
		if(patron_id == "tzeentch")
			return /obj/item/clothing/suit/armor/grim/cult/tzee/masterwork
	return suit_reward

/obj/decal/cleanable/chaos_circle/proc/sole_armour()
	var/obj/item/clothing/offering
	for(var/obj/item/clothing/I in loc)
		if(!istype(I, /obj/item/clothing/suit/armor) && !istype(I, /obj/item/clothing/head/helmet))
			continue
		if(offering)
			return
		offering = I
	return offering

/obj/decal/cleanable/chaos_circle/proc/consecrate_armour(mob/living/carbon/human/user)
	var/obj/item/clothing/offering = sole_armour()
	if(!offering)
		to_chat(user, SPAN_WARNING("Leave exactly one suit or helmet on the centre of the circle."))
		return
	var/obj/item/clothing/accessory/armor_plate/insert = locate() in offering.accessories
	if(offering.bindings)
		to_chat(user, SPAN_WARNING("The runes on this armour cannot be stripped away."))
		return
	var/result = armour_result(offering)
	if(!result)
		to_chat(user, SPAN_WARNING("Place flak or better in the centre, worth at least [get_value(/obj/item/clothing/suit/armor/grim/cadian)] Scrip for a suit or [get_value(/obj/item/clothing/head/helmet/flak)] for a helmet. Use serviceable gear. Empty the pockets and strip off extras. A carrier needs a flak plate or better."))
		return
	var/obj/item/vessel = user.rite_blood(15)
	if(!vessel)
		return
	var/powerful = result != suit_reward && result != helmet_reward
	user.visible_message(SPAN_WARNING("\The [user] traces a bloody mark across \the [offering]."))
	if(!user.chant_rite(src, 15 SECONDS, user.mind.chaos_oath, vessel, 15))
		return
	var/obj/item/clothing/accessory/armor_plate/current_insert = locate() in offering?.accessories
	if(QDELETED(offering) || sole_armour() != offering || current_insert != insert || armour_result(offering) != result)
		to_chat(user, SPAN_WARNING("The offering has changed."))
		return
	if(!user.pay_rite_blood(vessel, 15, offering, "Consecrate armour") || !user.mind.chaos_oath.rite_check(src, user, powerful))
		return
	var/wear = offering.armor_wear / offering.armor_durability()
	if(insert)
		wear = max(wear, insert.armor_wear / insert.armor_durability())
	var/obj/item/clothing/converted = new result(loc)
	converted.armor_wear = wear * converted.armor_durability()
	for(var/obj/item/clothing/accessory/armor_plate/plate in converted.accessories)
		plate.armor_wear = wear * plate.armor_durability()
	visible_message(SPAN_WARNING("The old markings on \the [offering] burn away."))
	qdel(offering)

/obj/decal/cleanable/chaos_circle/attack_hand(mob/living/carbon/human/user)
	if(!can_join_favour(user))
		return ..()
	var/list/actions = rite_actions(user.mind)
	var/choice = user.choose_chaos_rite(actions)
	if(choice && !QDELETED(src))
		start_rite(user, choice)

/obj/decal/cleanable/chaos_circle/proc/is_follower(datum/mind/M)
	return M?.chaos_oath?.circle_type == type

/obj/decal/cleanable/chaos_circle/proc/can_join_favour(mob/living/carbon/human/H)
	return istype(H) && !QDELETED(H) && !H.isSynthetic() && H.client && H.mind && H.mind.current == H && is_follower(H.mind) && !H.incapacitated() && isturf(H.loc) && H.Adjacent(src)

/obj/decal/cleanable/chaos_circle/proc/favour_actions(datum/mind/M)
	if(!is_follower(M))
		return list()
	var/joined = M.favour_circle?.resolve() == src && M.favour_joined_until >= world.time
	var/list/actions = list("Lead favour rite", joined ? "Leave favour rite" : "Join favour rite")
	if(M.chaos_oath.favour_stage() >= 4)
		actions += "Share Favour"
	return actions

/datum/mind/proc/can_share_favour()
	return chaos_oath && chaos_oath.favour_stage() >= 4 && REALTIMEOFDAY >= share_favour_ready

/obj/decal/cleanable/chaos_circle/proc/handle_favour_rite(mob/living/carbon/human/user, choice)
	if(!(choice in list("Join favour rite", "Leave favour rite", "Lead favour rite", "Share Favour")))
		return FALSE
	if(!can_join_favour(user))
		return TRUE
	var/datum/mind/M = user.mind
	if(choice == "Leave favour rite")
		if(M.favour_circle?.resolve() == src)
			M.favour_circle = null
			if(active_rite?.participants?[user] == M)
				active_rite.interrupt()
			to_chat(user, SPAN_NOTICE("You step back from the rite."))
	else if(active_rite)
		to_chat(user, SPAN_WARNING("The circle is in use."))
	else if(choice == "Join favour rite")
		M.favour_circle = weakref(src)
		M.favour_joined_until = world.time + 60 SECONDS
		to_chat(user, SPAN_NOTICE("Stay beside the circle. Another member has one minute to lead the rite."))
	else
		lead_favour_rite(user, choice == "Share Favour")
	return TRUE

#define SHARE_FAVOUR_NUTRITION 250

/obj/decal/cleanable/chaos_circle/proc/lead_favour_rite(mob/living/carbon/human/user, sharing = FALSE)
	var/datum/mind/leader = user.mind
	if(sharing)
		if(!leader.can_share_favour())
			var/remaining = time2text(max(0, leader.share_favour_ready - REALTIMEOFDAY), "hh:mm:ss")
			to_chat(user, SPAN_WARNING("You must wait [remaining] before sharing favour again."))
			return
		if(user.nutrition < SHARE_FAVOUR_NUTRITION)
			to_chat(user, SPAN_WARNING("You need a good meal before you can share favour."))
			return
	var/list/group = list(leader)
	for(var/mob/living/carbon/human/H in range(1, src))
		if(H != user && can_join_favour(H) && H.mind.favour_circle?.resolve() == src && H.mind.favour_joined_until >= world.time)
			if(sharing && H.mind.chaos_oath.favour_stage() >= 4)
				continue
			group += H.mind
	if(length(group) < 2)
		to_chat(user, SPAN_WARNING(sharing ? "Someone below Chosen must join the favour rite first." : "At least one other member must join the favour rite first."))
		return
	var/obj/item/vessel = user.rite_blood(10)
	if(!vessel)
		return
	visible_message(SPAN_NOTICE("\The [user] begins the litany."))
	if(!user.chant_rite(src, 12 SECONDS, leader.chaos_oath, vessel, 10, group) || user.mind != leader)
		return
	for(var/datum/mind/M in group)
		if(QDELETED(M) || !can_join_favour(M.current) || M.current.mind != M || (M != leader && M.favour_circle?.resolve() != src) || (sharing && M != leader && M.chaos_oath.favour_stage() >= 4))
			to_chat(user, SPAN_WARNING("A member of the group can no longer take part."))
			return
	if(sharing && (!leader.can_share_favour() || user.nutrition < SHARE_FAVOUR_NUTRITION))
		to_chat(user, SPAN_WARNING("You can no longer sustain the blessing."))
		return
	if(!user.pay_rite_blood(vessel, 10, src, sharing ? "Share Favour" : "Lead favour rite"))
		return
	if(sharing)
		if(leader.chaos_oath.rite_check(src, user, TRUE))
			complete_shared_favour(user, group)
		return
	for(var/datum/mind/M in group)
		complete_favour_rite(M, group)

/obj/decal/cleanable/chaos_circle/proc/complete_shared_favour(mob/living/carbon/human/user, list/group)
	user.mind.share_favour_ready = REALTIMEOFDAY + 1 HOUR
	user.adjust_nutrition(-SHARE_FAVOUR_NUTRITION)
	to_chat(user, SPAN_NOTICE("Your stomach twists as the blessing passes to the others."))
	for(var/datum/mind/M in group)
		M.favour_circle = null
		if(M != user.mind)
			M.chaos_oath.reward(10, "The blessing settles on you.", M.current)

#undef SHARE_FAVOUR_NUTRITION

/obj/decal/cleanable/chaos_circle/proc/complete_favour_rite(datum/mind/M, list/group)
	M.favour_circle = null
	var/new_partners = 0
	for(var/datum/mind/other in group)
		if(other == M || (weakref(other) in M.favour_companions))
			continue
		LAZYADD(M.favour_companions, weakref(other))
		new_partners++
	var/mob/living/carbon/human/H = M.current
	var/old_sanity = H.sanity
	H.adjust_sanity(5)
	if(H.sanity > old_sanity)
		to_chat(H, SPAN_NOTICE("Your thoughts settle as the voices fall silent."))
	if(new_partners)
		M.chaos_oath.reward(3 * new_partners, "The litany ends.", H)
	else
		to_chat(H, SPAN_NOTICE("You have shared the rite with everyone here before. You gain no favor."))
