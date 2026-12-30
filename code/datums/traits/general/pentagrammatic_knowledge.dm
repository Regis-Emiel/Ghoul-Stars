/singleton/trait/general/pentagrammatic_knowledge
	name = "Pentagrammatic Knowledge"
	description = "You can engrave bullets with human blood to make them more effective against daemons."

/singleton/trait/general/hexagrammatic_knowledge
	name = "Hexagrammatic Knowledge"
	description = "You can engrave bullets with human blood to bypass psychic deflection, Psi-Armour and kine barriers."

/mob/living/proc/update_rune_knowledge_verbs()
	if(HasTrait(/singleton/trait/general/hexagrammatic_knowledge))
		verbs |= /mob/living/proc/teach_hexagrammatic_knowledge
	else
		verbs -= /mob/living/proc/teach_hexagrammatic_knowledge
	if(HasTrait(/singleton/trait/general/pentagrammatic_knowledge))
		verbs |= /mob/living/proc/teach_pentagrammatic_knowledge
	else
		verbs -= /mob/living/proc/teach_pentagrammatic_knowledge

/mob/living/proc/teach_pentagrammatic_knowledge(mob/living/student as mob in oview(1))
	set name = "Teach Pentagrammatic Knowledge"
	set category = "Character"
	set src = usr

	teach_rune_knowledge(student, /singleton/trait/general/pentagrammatic_knowledge, "pentagrammatic")

/mob/living/proc/teach_hexagrammatic_knowledge(mob/living/student as mob in oview(1))
	set name = "Teach Hexagrammatic Knowledge"
	set category = "Character"
	set src = usr

	teach_rune_knowledge(student, /singleton/trait/general/hexagrammatic_knowledge, "hexagrammatic")

/mob/living/proc/teach_rune_knowledge(mob/living/student, knowledge, rune)
	if(!HasTrait(knowledge) || incapacitated())
		return
	if(!istype(student) || student == src || !student.client || student.incapacitated() || !Adjacent(student))
		return
	if(student.HasTrait(knowledge))
		to_chat(src, SPAN_NOTICE("\The [student] already knows how to engrave [rune] runes."))
		return

	to_chat(src, SPAN_NOTICE("You begin teaching \the [student] how to engrave the rune."))
	to_chat(student, SPAN_NOTICE("\The [src] begins teaching you how to engrave the rune."))
	if(!do_after(src, 30 SECONDS, student, DO_PUBLIC_UNIQUE))
		to_chat(student, SPAN_NOTICE("The lesson was interrupted."))
		return
	if(QDELETED(student) || !HasTrait(knowledge) || !student.client || student.incapacitated() || !Adjacent(student))
		return
	if(!student.HasTrait(knowledge) && student.GrantTrait(knowledge, TRAIT_LEVEL_EXISTS, "[rune] lesson"))
		to_chat(src, SPAN_NOTICE("You teach \the [student] how to engrave [rune] runes."))
		to_chat(student, SPAN_NOTICE("You learn how to engrave [rune] runes."))

