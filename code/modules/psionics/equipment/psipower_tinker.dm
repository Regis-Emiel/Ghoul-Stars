/obj/item/psychic_power/tinker
	name = "telekinetic crowbar"
	icon_state = "tinker"
	force = 1
	var/emulating = "Crowbar"
	maintain_cost = 2
	var/precision

/obj/item/psychic_power/tinker/New(mob/living/user, grade)
	precision = grade
	toolspeed = grade >= PSI_RANK_ALPHA ? 0.5 : (grade >= PSI_RANK_BETA ? 0.65 : 1 - 0.1 * psi_steps(grade, PSI_RANK_ZETA))
	..(user)

/obj/item/psychic_power/tinker/proc/available_tools()
	var/list/tools = list("Crowbar", "Wrench")
	var/grade = min(precision, owner.psi.cast_grade(PSI_TELEKINESIS))
	if(grade >= PSI_RANK_DELTA)
		tools += "Screwdriver"
	if(grade >= PSI_RANK_GAMMA)
		tools += "Wirecutters"
	return tools

/obj/item/psychic_power/tinker/IsCrowbar()
	return emulating == "Crowbar"

/obj/item/psychic_power/tinker/IsWrench()
	return emulating == "Wrench"

/obj/item/psychic_power/tinker/IsScrewdriver()
	return emulating == "Screwdriver" && owner?.psi?.cast_grade(PSI_TELEKINESIS) >= PSI_RANK_DELTA

/obj/item/psychic_power/tinker/IsWirecutter()
	return emulating == "Wirecutters" && owner?.psi?.cast_grade(PSI_TELEKINESIS) >= PSI_RANK_GAMMA

/obj/item/psychic_power/tinker/attack_self()

	if(!owner || loc != owner)
		return

	var/choice = input("Select a tool to emulate.","Power") as null|anything in (available_tools() + "Dismiss")
	if(!choice)
		return

	if(!owner || loc != owner)
		return

	if(choice == "Dismiss")
		sound_to(owner, 'sound/effects/psi/power_fail.ogg')
		owner.drop_from_inventory(src)
		return

	if(!(choice in available_tools()))
		return
	emulating = choice
	name = "psychokinetic [lowertext(emulating)]"
	to_chat(owner, SPAN_NOTICE("You begin emulating \a [lowertext(emulating)]."))
	sound_to(owner, 'sound/effects/psi/power_fabrication.ogg')
