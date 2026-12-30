#define PSI_LESSON_MINUTES 15
#define PSI_LESSON_RANGE 5

/datum/mind
	var/list/learned_disciplines
	var/completed_psi_lessons = 0
	var/awakening_rerolled = FALSE
	var/awakened_spontaneously = FALSE

/mob/living
	var/favoured_discipline
	var/latent_psyker = FALSE
	var/awakening_chance = 5
	var/datum/psi_lesson/psi_lesson

/proc/psyker_grade_name(grade)
	return grade ? GLOB.psychic_ranks_to_strings[grade] : "Rho"

/mob/living/proc/choose_discipline(list/options)
	if(!length(options))
		return
	if(!favoured_discipline)
		favoured_discipline = pick(GLOB.imperial_disciplines)
	var/list/weights = list()
	for(var/id in options)
		weights[id] = id == favoured_discipline ? 3 : 1
	return pickweight(weights)

/mob/living/proc/grant_starting_disciplines(grade, count, list/options)
	if(isnull(options))
		options = GLOB.imperial_disciplines.Copy()
	if(psi)
		options -= psi.disciplines
	for(var/i = 1 to min(count, length(options)))
		var/id = choose_discipline(options)
		options -= id
		set_psi_rank(id, grade, take_larger = TRUE, defer_update = TRUE)
	psi?.update()

/mob/living/carbon/human/proc/setup_psychic_potential(favourite)
	favoured_discipline = (favourite in GLOB.imperial_disciplines) ? favourite : pick(GLOB.imperial_disciplines)
	if(isSynthetic() || HasTrait(/singleton/trait/general/blank) || warp_sensitivity < 4)
		return
	mark_psychic_latency()
	awakening_chance = warp_sensitivity >= 5 ? 10 : 5
	if(prob(awakening_chance))
		addtimer(new Callback(src, PROC_REF(awaken_discipline), mind), rand(10 MINUTES, 60 MINUTES))

/mob/living/proc/mark_psychic_latency()
	latent_psyker = TRUE
	update_power_capacity(psi?.rating)

/mob/living/proc/can_awaken_discipline()
	if(!mind || mind.awakened_spontaneously || stat == DEAD || isSynthetic() || HasTrait(/singleton/trait/general/blank))
		return FALSE
	if(!latent_psyker && psi?.base_grade != PSI_RANK_NU)
		return FALSE
	return !(psi?.base_grade >= PSI_RANK_IOTA || length(psi?.disciplines) || length(mind.learned_disciplines))

/datum/psi_complexus/proc/check_nearby_latents()
	if(base_grade < PSI_RANK_IOTA || !length(disciplines) || !owner.client || owner.stat == DEAD || owner.HasTrait(/singleton/trait/general/blank))
		return
	for(var/mob/living/nearby in range(5, owner))
		if(nearby == owner || !nearby.client || nearby.mind?.awakening_rerolled || !nearby.can_awaken_discipline())
			continue
		nearby.mind.awakening_rerolled = TRUE
		if(prob(nearby.awakening_chance))
			addtimer(new Callback(nearby, TYPE_PROC_REF(/mob/living, awaken_discipline), nearby.mind), rand(1 MINUTE, 5 MINUTES))

// The first successful timer wins, even if the original awakening was already close.
/mob/living/proc/awaken_discipline(datum/mind/recipient)
	if((recipient && recipient != mind) || !can_awaken_discipline())
		return FALSE
	var/id = choose_discipline(GLOB.imperial_disciplines)
	var/grade = psi?.base_grade || PSI_RANK_RHO
	if(!set_psi_rank(id, grade, newly_learned = TRUE))
		return FALSE
	mind.awakened_spontaneously = TRUE
	mind.tzeentch_discovery(src, discipline = id)
	to_chat(src, SPAN_NOTICE("You sense an affinity for [capitalize(id)]. Your grade is [psyker_grade_name(grade)]. With time, you may gain control of it on your own."))
	addtimer(new Callback(src, PROC_REF(develop_discipline), mind, id), 15 MINUTES)
	return TRUE

/mob/living/proc/develop_discipline(datum/mind/recipient, id)
	if(!recipient || recipient != mind || !recipient.awakened_spontaneously || !can_study_psionics())
		return
	if(!psi || psi.base_grade >= PSI_RANK_IOTA || length(psi.disciplines) != 1 || !(id in psi.disciplines) || !(id in GLOB.imperial_disciplines))
		return
	if(!prob(75))
		to_chat(src, SPAN_NOTICE("Your affinity for [capitalize(id)] remains dormant. You will need a teacher to gain control of it."))
		return
	psi.set_grade(PSI_RANK_IOTA)
	mind.tzeentch_discovery(src)
	to_chat(src, SPAN_NOTICE("You have reached Iota. You can now use [capitalize(id)]."))

/datum/psi_complexus
	var/list/learning_grades = list()
	var/list/learning_progress = list()

/datum/psi_complexus/proc/learning_cost(grade)
	var/static/list/costs = list(100, 200, 350, 500, 750, 1000, 1500, 2000)
	if(grade >= PSI_RANK_IOTA && grade < PSI_RANK_MAX)
		return costs[grade - PSI_RANK_IOTA + 1]

// Only permanent disciplines train. Excess Power carries over until the caster's own grade.
/datum/psi_complexus/proc/practise_discipline(id, paid)
	var/grade = learning_grades[id]
	if(!grade || grade >= base_grade || paid <= 0)
		return
	var/progress = learning_progress[id] + paid
	while(grade < base_grade && progress >= learning_cost(grade))
		progress -= learning_cost(grade)
		grade++
	learning_progress[id] = grade < base_grade ? progress : 0
	if(grade == learning_grades[id])
		return
	learning_grades[id] = grade
	rebuild_power_cache = TRUE
	refresh_rune_mark()
	ui?.rebuild()
	to_chat(owner, SPAN_NOTICE("Your Learning Grade in [capitalize(id)] has reached [psyker_grade_name(grade)]."))

// Rites teach a new school. Lessons also develop permanent control.
/mob/living/proc/learn_discipline(id, taught = FALSE)
	if(!mind || mind.current != src || isSynthetic() || !(id in GLOB.imperial_disciplines) || !SSpsi.get_faculty(id) || HasTrait(/singleton/trait/general/blank) || stat == DEAD)
		return FALSE
	var/grade = psi?.base_grade || PSI_RANK_RHO
	var/practising = (id in psi?.disciplines)
	if(practising && (!taught || grade >= PSI_RANK_DELTA))
		return FALSE
	if(taught)
		if(!can_study_psionics())
			return FALSE
		if(grade < PSI_RANK_DELTA)
			grade++
	if(!set_psi_rank(id, grade, newly_learned = TRUE))
		return FALSE
	if(!practising)
		LAZYDISTINCTADD(mind.learned_disciplines, id)
	if(taught)
		mind.completed_psi_lessons++
		if(istype(mind.chaos_oath, /datum/chaos_oath/tzeentch))
			mind.chaos_oath.apply_favour(src)
	mind.tzeentch_discovery(src, discipline = practising ? null : id)
	to_chat(src, SPAN_NOTICE("You [practising ? "practise" : "learn"] [capitalize(id)]. Your permanent grade is [psyker_grade_name(grade)]. Your Learning Grade in [capitalize(id)] is [psyker_grade_name(psi.learning_grades[id])]."))
	if(personal_psi_grade() < PSI_RANK_IOTA)
		to_chat(src, SPAN_NOTICE("Your disciplines remain dormant until you reach Iota."))
	return TRUE

/mob/living/proc/can_study_psionics()
	return mind && mind.current == src && stat != DEAD && !isSynthetic() && !HasTrait(/singleton/trait/general/blank) && !isnull(personal_psi_grade())

/mob/living/proc/teachable_disciplines(mob/living/student)
	if(!mind || mind.current != src || stat == DEAD || !psi || psi.base_grade < PSI_RANK_DELTA || HasTrait(/singleton/trait/general/blank) || student == src || !student?.can_study_psionics())
		return
	var/list/options = psi.disciplines & GLOB.imperial_disciplines
	if(student.psi?.base_grade >= PSI_RANK_DELTA)
		options -= student.psi.disciplines
	return options

/mob/living/proc/teach_discipline(mob/living/student as mob in oview(1))
	set name = "Take Disciple"
	set category = "Psyker"
	set src = usr

	if(!istype(student) || student == src || !Adjacent(student) || !student.client || incapacitated() || student.incapacitated())
		return
	var/list/options = teachable_disciplines(student)
	if(psi_lesson || student.psi_lesson || !length(options))
		to_chat(src, SPAN_WARNING("No lesson is available with [student]. Both participants must be free and have a compatible discipline."))
		return
	var/datum/mind/master = mind
	var/datum/mind/pupil = student.mind
	var/id = options[1]
	if(length(options) > 1)
		id = input(src, "Choose a discipline to teach.", "Psychic training") as null|anything in options
	if(!id || QDELETED(src) || QDELETED(student) || mind != master || student.mind != pupil || !Adjacent(student) || !student.client)
		return
	var/lesson = (id in student.psi?.disciplines) ? "practise" : "learn"
	if(alert(student, "[src] offers to help you [lesson] [capitalize(id)]. Stay within [PSI_LESSON_RANGE] tiles for [PSI_LESSON_MINUTES] minutes. Each lesson advances permanent control by one grade up to Delta.", "Psychic training", "Accept", "Decline") != "Accept")
		return
	if(QDELETED(src) || QDELETED(student) || mind != master || student.mind != pupil || psi_lesson || student.psi_lesson || !client || !student.client || !Adjacent(student) || incapacitated() || student.incapacitated() || !(id in teachable_disciplines(student)))
		return
	new /datum/psi_lesson(src, student, id)

/mob/living/proc/end_psi_lesson()
	set name = "End Psychic Training"
	set category = "Psyker"
	set src = usr

	if(psi_lesson)
		qdel(psi_lesson)

/datum/psi_lesson
	var/mob/living/teacher
	var/mob/living/student
	var/datum/mind/teacher_mind
	var/datum/mind/student_mind
	var/discipline
	var/minutes = 0

/datum/psi_lesson/New(mob/living/master, mob/living/disciple, id)
	..()
	teacher_mind = master.mind
	student_mind = disciple.mind
	discipline = id
	teacher = master
	student = disciple
	for(var/mob/living/person in list(teacher, student))
		person.psi_lesson = src
		person.verbs |= /mob/living/proc/end_psi_lesson
		to_chat(person, SPAN_NOTICE("Your lesson in [capitalize(discipline)] has begun."))
	addtimer(new Callback(src, PROC_REF(check_lesson)), 1 MINUTE)

/datum/psi_lesson/Destroy()
	for(var/mob/living/person in list(teacher, student))
		if(person.psi_lesson != src)
			continue
		person.psi_lesson = null
		person.verbs -= /mob/living/proc/end_psi_lesson
		to_chat(person, SPAN_NOTICE("Psychic training has ended."))
	teacher = null
	student = null
	teacher_mind = null
	student_mind = null
	return ..()

/datum/psi_lesson/proc/check_lesson()
	if(QDELETED(teacher) || QDELETED(student) || teacher.mind != teacher_mind || student.mind != student_mind || !(discipline in teacher.teachable_disciplines(student)))
		qdel(src)
		return
	var/turf/a = get_turf(teacher)
	var/turf/b = get_turf(student)
	if(teacher.client && student.client && teacher.stat == CONSCIOUS && student.stat == CONSCIOUS && a && b && a.z == b.z && get_dist(a, b) <= PSI_LESSON_RANGE)
		minutes++
		if(minutes >= PSI_LESSON_MINUTES)
			var/practising = (discipline in student.psi?.disciplines)
			if(student.learn_discipline(discipline, TRUE))
				to_chat(teacher, SPAN_NOTICE("[student] [practising ? "practises" : "learns"] [capitalize(discipline)] with you. Their permanent grade is [psyker_grade_name(student.psi.base_grade)]."))
			qdel(src)
			return
		else if(!(minutes % 5))
			for(var/mob/living/person in list(teacher, student))
				to_chat(person, SPAN_NOTICE("Psychic training has progressed [minutes] of [PSI_LESSON_MINUTES] minutes."))
	addtimer(new Callback(src, PROC_REF(check_lesson)), 1 MINUTE)

#undef PSI_LESSON_MINUTES
#undef PSI_LESSON_RANGE
