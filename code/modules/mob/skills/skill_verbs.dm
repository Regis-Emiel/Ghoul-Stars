//Skill-related mob verbs that require skill checks to be satisfied to be added.

GLOBAL_LIST_INIT(skill_verbs, init_subtypes(/datum/skill_verb))

/datum/skillset/proc/fetch_verb_datum(given_type)
	for(var/datum/skill_verb/SV in skill_verbs)
		if(SV.type == given_type)
			return SV

/datum/skillset/proc/update_verbs()
	for(var/datum/skill_verb/SV in skill_verbs)
		SV.update_verb()

/datum/skill_verb
	var/datum/skillset/skillset   //Owner, if any.
	var/the_verb                  //The verb to keep track of. Should be a mob verb.
	var/cooldown                  //How long the verb cools down for after use. null = has no cooldown.
	var/cooling_down = 0          //Whether it's currently cooling down.

/datum/skill_verb/Destroy()
	skillset = null
	. = ..()

//Not whether it can be accessed/used; just whether the mob skillset should have this datum and check it when updating skill verbs.
/datum/skill_verb/proc/should_have_verb(datum/skillset/given_skillset)
	return 1

/datum/skill_verb/proc/give_to_skillset(datum/skillset/given_skillset)
	var/datum/skill_verb/new_verb = new type
	new_verb.skillset = given_skillset
	LAZYADD(given_skillset.skill_verbs, new_verb)

//Updates whether or not the mob has access to this verb.
/datum/skill_verb/proc/update_verb()
	if(!skillset || !skillset.owner)
		return
	. = should_see_verb()
	. ? (skillset.owner.verbs |= the_verb) : (skillset.owner.verbs -= the_verb)

/datum/skill_verb/proc/should_see_verb()
	if(cooling_down)
		return
	return 1

/datum/skill_verb/proc/remove_cooldown()
	cooling_down = 0
	update_verb()

/datum/skill_verb/proc/set_cooldown()
	if(!cooldown)
		return
	cooling_down = 1
	update_verb()
	addtimer(new Callback(src, PROC_REF(remove_cooldown)), cooldown)

/datum/skill_verb/instruct
	the_verb = /mob/proc/instruct

/datum/skill_verb/instruct/should_have_verb(datum/skillset/given_skillset)
	return isliving(given_skillset.owner)

/datum/skill_verb/instruct/should_see_verb()
	for(var/singleton/hierarchy/skill/S in GLOB.skills)
		if(S.trainable && skillset.invested_score(S.type) >= RANK_SCORE(SKILL_EXPERIENCED))
			return TRUE
	return FALSE

/datum/mind
	var/weakref/instruction_pupil
	var/datum/skill_study/study
	var/next_instruction = 0
	var/in_lesson = FALSE
	var/next_lesson_offer = 0

/datum/skill_study
	var/subject
	var/goal
	var/points = 0
	var/practice = 0

// Only actual purchases and starting training qualify someone to teach.
/datum/skillset/proc/invested_score(path)
	. = base_score(path)
	for(var/datum/skill_buff/antag/purchase in skill_buffs)
		. += ATTRIBUTE_PER_RANK * purchase.buffs[path]

/datum/skill_study/proc/earned_points(invested)
	return min(points, max(0, goal - invested))

/datum/mind/proc/instruction_goal(datum/mind/pupil, singleton/hierarchy/skill/S)
	if(!pupil || pupil == src || !current?.skillset || !pupil.current?.skillset || !(S in GLOB.skills) || !S.trainable)
		return 0
	if(current.mind != src || pupil.current.mind != pupil || !ishuman(pupil.current))
		return 0
	if(in_lesson || pupil.in_lesson || world.time < max(next_instruction, pupil.next_instruction))
		return 0
	if(instruction_pupil && instruction_pupil.resolve() != pupil)
		return 0
	var/datum/skill_study/course = pupil.study
	if(course && course.subject != S.type)
		return 0
	var/datum/skillset/student = pupil.current.skillset
	var/start = student.invested_score(S.type)
	if(start < RANK_SCORE(SKILL_BASIC) || !student.check_prerequisites(S.type))
		return 0
	var/goal = course ? course.goal : RANK_SCORE(attribute_rank(start) + 1)
	if(start + (course?.points || 0) >= goal || goal > start + ATTRIBUTE_PER_RANK || goal > RANK_SCORE(S.training_cap))
		return 0
	var/teacher_score = current.skillset.invested_score(S.type)
	if(teacher_score < max(RANK_SCORE(SKILL_EXPERIENCED), goal + ATTRIBUTE_PER_RANK))
		return 0
	return goal

/datum/mind/proc/finish_instruction(datum/mind/pupil, singleton/hierarchy/skill/S)
	var/goal = instruction_goal(pupil, S)
	if(!goal)
		return FALSE
	instruction_pupil = weakref(pupil)
	next_instruction = world.time + 3 MINUTES
	pupil.next_instruction = next_instruction
	var/datum/skill_study/course = pupil.study
	var/progress
	if(!course)
		course = new
		course.subject = S.type
		course.goal = goal
		pupil.study = course
		progress = "First practice complete. Further lessons can improve [S.name]."
	else
		var/datum/skillset/student = pupil.current.skillset
		var/score = student.invested_score(S.type) + course.points
		var/rank = attribute_rank(score)
		var/needed = max(1, rank - SKILL_TRAINED + 1)
		course.practice++
		if(course.practice >= needed)
			course.practice = 0
			var/gain = min(rank == SKILL_BASIC ? 2 : 1, goal - score)
			course.points += gain
			student.on_levels_change()
			progress = "[S.name] rises from [score] to [score + gain]."
			if(score + gain == goal)
				progress += " Training complete."
		else
			progress = "[S.name] practice [course.practice] of [needed] towards the next point."
	to_chat(current, SPAN_NOTICE("[pupil.current] finishes the lesson. [progress]"))
	to_chat(pupil.current, SPAN_NOTICE("[progress]"))
	return TRUE

/mob/living/proc/instruction_intact(mob/living/carbon/human/student, datum/mind/teacher, datum/mind/pupil)
	if(QDELETED(src) || QDELETED(student) || !client || !student.client || mind != teacher || student.mind != pupil || teacher?.current != src || pupil?.current != student)
		return FALSE
	return !incapacitated() && !student.incapacitated() && !client.is_afk() && !student.client.is_afk()

// Neither participant has to stand still. Release both even if one body was deleted.
/proc/resolve_instruction(mob/living/master, mob/living/carbon/human/student, datum/mind/teacher, datum/mind/pupil, singleton/hierarchy/skill/subject)
	if(teacher)
		teacher.in_lesson = FALSE
	if(pupil)
		pupil.in_lesson = FALSE
	if(!QDELETED(master) && master.instruction_intact(student, teacher, pupil) && (student in view(2, master)) && teacher.finish_instruction(pupil, subject))
		return
	if(teacher?.current)
		to_chat(teacher.current, SPAN_WARNING("The lesson ended before you could finish."))
	if(pupil?.current)
		to_chat(pupil.current, SPAN_WARNING("The lesson ended before you could finish."))

/mob/proc/instruct(mob/living/carbon/human/target as mob in oview(1))
	set category = "Actions"
	set name = "Instruct"
	set desc = "Teach one pupil this round. Each lesson takes one minute, with three minutes between lessons."
	set src = usr

	var/mob/living/master = src
	if(!istype(master) || !istype(target) || !mind || !target.mind || !client || !target.client || !Adjacent(target))
		return
	var/datum/mind/teacher = mind
	var/datum/mind/pupil = target.mind
	if(teacher.instruction_pupil && teacher.instruction_pupil.resolve() != pupil)
		to_chat(src, SPAN_WARNING("You have already taken a pupil this round."))
		return
	var/remaining = max(teacher.next_instruction, pupil.next_instruction) - world.time
	if(remaining > 0)
		to_chat(src, SPAN_NOTICE("You can begin another lesson together in [ceil(remaining / 10)] seconds."))
		return
	var/list/options = list()
	for(var/singleton/hierarchy/skill/S in GLOB.skills)
		var/goal = teacher.instruction_goal(pupil, S)
		if(goal)
			options["[S.name] (up to [goal])"] = S
	if(!length(options))
		to_chat(src, SPAN_NOTICE("There is nothing you can teach [target] at present."))
		return
	var/choice = input(src, "Choose a subject for [target]. Your first completed lesson commits you to this pupil for the round. It grants no points.", "Instruct") as null|anything in options
	if(!(choice in options) || QDELETED(src) || QDELETED(target))
		return
	var/singleton/hierarchy/skill/subject = options[choice]
	if(!master.instruction_intact(target, teacher, pupil) || !Adjacent(target) || !teacher.instruction_goal(pupil, subject))
		return
	if(world.time < teacher.next_lesson_offer)
		return
	var/expires = world.time + 30 SECONDS
	teacher.next_lesson_offer = expires
	var/terms = pupil.study ? "Continue your training?" : "Completing the first lesson commits you to this one subject for the round. You earn points from later lessons."
	if(alert(target, "[src] offers to teach you [choice]. Be within two tiles and in sight of each other when the minute ends. Wait three minutes between lessons. [terms]", "Instruct", "Decline", "Accept") != "Accept")
		return
	if(world.time >= expires || QDELETED(master) || !master.instruction_intact(target, teacher, pupil) || !Adjacent(target) || !teacher.instruction_goal(pupil, subject))
		return
	teacher.in_lesson = TRUE
	pupil.in_lesson = TRUE
	addtimer(new Callback(GLOBAL_PROC, GLOBAL_PROC_REF(resolve_instruction), master, target, teacher, pupil, subject), 1 MINUTE)
	visible_message(SPAN_NOTICE("[src] begins teaching [target] [subject.name]."))
	to_chat(src, SPAN_NOTICE("Be within two tiles of [target] and in sight when the minute ends."))

/datum/skill_buff/motivate/can_buff(mob/target)
	if(!..())
		return
	if(!ishuman(target))
		return
	return 1
/*
The Appraise verb. Used on objects to estimate their value.
*/
/datum/skill_verb/appraise
	the_verb = /mob/proc/appraise

/datum/skill_verb/appraise/should_have_verb(datum/skillset/given_skillset)
	if(!..())
		return
	if(!isliving(given_skillset.owner))
		return
	return 1

/datum/skill_verb/appraise/should_see_verb()
	if(!..())
		return
	if(!skillset.owner.skill_check(SKILL_FINANCE, SKILL_BASIC))
		return
	return 1

/mob/proc/appraise(obj/item as obj in get_equipped_items(1))
	set category = "Actions"
	set name = "Appraise"
	set src = usr
	set popup_menu = 0

	if(incapacitated() || !istype(item))
		return
	var/value = get_value(item)
	var/message
	if(!value)
		message = "\The [item] seems worthless."
	else
		var/multiple = round(log(10, value))
		if(multiple < 0)
			message = "\The [item] seems worthless."
		else
			var/level = get_appraise_level(get_scaled_training(SKILL_FINANCE))
			level *= 10 ** (max(multiple - 1, 0))
			var/low = level * round(value/level)  //low and high bracket the value between multiples of level
			var/high = low + level
			if(!low && multiple >= 2)
				low = 10 ** (multiple - 1) //Adjusts the lowball estimate away from 0 if the item has a high upper estimate.
			message = "You appraise the item to be worth between [low] and [high] [GLOB.using_map.local_currency_name]."
	to_chat(src, message)

/proc/get_appraise_level(skill)
	var/static/list/intervals = list(50, 50, 20, 10, 5, 4, 3, 2)
	return skill_curve(intervals, skill)

/datum/skill_verb/noirvision
	the_verb = /mob/proc/noirvision

/datum/skill_verb/noirvision/should_have_verb(datum/skillset/given_skillset)
	if(!..())
		return
	if(!isliving(given_skillset.owner))
		return
	return 1

/datum/skill_verb/noirvision/should_see_verb()
	if(!..())
		return
	if(!skillset.owner.skill_check(SKILL_FORENSICS, SKILL_MASTER))
		return
	return 1

/mob/proc/noirvision()
	set category = "Abilities"
	set name = "Detective instinct"
	set src = usr
	set popup_menu = FALSE
	if (incapacitated())
		return
	if (has_client_color(/datum/client_color/noir))
		remove_client_color(/datum/client_color/noir)
		to_chat(src, "You stop looking for clues.")
	else
		add_client_color(/datum/client_color/noir)
		to_chat(src, "You clear your mind and focus on the scene before you.")
