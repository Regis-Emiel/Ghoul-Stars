GLOBAL_LIST_INIT(imperial_disciplines, list(PSI_BIOMANCY, PSI_ELECTROMANCY, PSI_PYROMANCY, PSI_TELEKINESIS, PSI_TELEPATHY))

/singleton/psionic_faculty
	var/id
	var/name
	var/associated_intent
	var/list/armour_types = list()
	var/list/powers = list()

/singleton/psionic_faculty/nurgle
	id = PSI_NURGLE
	name = PSI_NURGLE

/singleton/psionic_faculty/tzeentch
	id = PSI_TZEENTCH
	name = PSI_TZEENTCH

/singleton/psionic_faculty/New()
	..()
	for(var/atype in armour_types)
		SSpsi.armour_faculty_by_type[atype] = id
