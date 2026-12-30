var/global/create_mob_html = null
/datum/admins/proc/create_mob(mob/user)
	if (!create_mob_html)
		var/mobjs = null
		mobjs = jointext(typesof(/mob), ";")
		create_mob_html = file2text('html/create_object.html')
		create_mob_html = replacetext(create_mob_html, "null /* object types */", "\"[mobjs]\"")

	show_browser(user, replacetext(create_mob_html, "/* ref src */", "\ref[src]"), "window=create_mob;size=425x530")

/proc/admin_spawn_atom(path, atom/location)
	var/atom/created = new path(location)
	if(ishuman(created) && !QDELETED(created))
		var/mob/living/carbon/human/H = created
		H.apply_admin_spawn_skills()
	return created

/mob/living/carbon/human/proc/apply_admin_spawn_skills()
	skillset.admin_spawn = TRUE
	// Protect admin-created Astartes without excluding a player whose species changes.
	if(istype(species, /datum/species/human/astartes))
		status_flags |= NO_ANTAG
	// Fixed skillsets already supply their own combat training.
	if(species.fixed_skillset)
		for(var/skill in list(SKILL_WILLPOWER, SKILL_DEXTERITY, SKILL_VIGOR))
			if(!skillset.skill_list[skill])
				skillset.skill_list[skill] = SKILL_TRAINED
	else
		var/list/ranks = species.admin_spawn_skills()
		for(var/skill in ranks)
			skillset.skill_list[skill] = ranks[skill]
	skillset.on_levels_change()

/datum/species/proc/admin_spawn_skills()
	var/list/ranks = list(
		SKILL_WILLPOWER = SKILL_TRAINED,
		SKILL_DEXTERITY = SKILL_TRAINED,
		SKILL_VIGOR = SKILL_TRAINED,
		SKILL_COMBAT = SKILL_TRAINED,
		SKILL_GUNS = SKILL_TRAINED
	)
	switch(name)
		if(SPECIES_SPACER)
			ranks[SKILL_DEXTERITY] = SKILL_EXPERIENCED
		if(SPECIES_PSYKER)
			ranks[SKILL_WILLPOWER] = SKILL_MASTER
		if(SPECIES_TECHPRIEST, SPECIES_DATASMITH, SPECIES_MAGOS_EXPLORATOR, SPECIES_MAGOS_BIOLOGIS)
			ranks[SKILL_WILLPOWER] = name == SPECIES_TECHPRIEST ? SKILL_TRAINED : SKILL_EXPERIENCED
			ranks[SKILL_VIGOR] = SKILL_EXPERIENCED
		if(SPECIES_OGRYN)
			ranks[SKILL_STRENGTH] = SKILL_LEGEND
			ranks[SKILL_VIGOR] = SKILL_LEGEND
			ranks[SKILL_COMBAT] = SKILL_EXPERIENCED
		if(SPECIES_KROOT, SPECIES_KROOT_AQUATIC)
			ranks[SKILL_STRENGTH] = SKILL_MASTER
			ranks[SKILL_WILLPOWER] = SKILL_EXPERIENCED
			ranks[SKILL_DEXTERITY] = SKILL_MASTER
			ranks[SKILL_VIGOR] = SKILL_EXPERIENCED
			ranks[SKILL_COMBAT] = SKILL_EXPERIENCED
		if(SPECIES_TAU)
			ranks[SKILL_WILLPOWER] = SKILL_EXPERIENCED
			ranks[SKILL_GUNS] = SKILL_EXPERIENCED
		if(SPECIES_VOX)
			ranks[SKILL_DEXTERITY] = SKILL_EXPERIENCED
			ranks[SKILL_COMBAT] = SKILL_EXPERIENCED
		if(SPECIES_DIONA, SPECIES_GOLEM, SPECIES_IPC, SPECIES_PROMETHEAN)
			ranks[SKILL_WILLPOWER] = SKILL_EXPERIENCED
			ranks[SKILL_VIGOR] = SKILL_EXPERIENCED
		if(SPECIES_MONKEY, SPECIES_FARWA, SPECIES_NEAERA, SPECIES_STOK)
			ranks[SKILL_DEXTERITY] = SKILL_EXPERIENCED
			ranks[SKILL_GUNS] = SKILL_UNSKILLED
		else
			if(istype(src, /datum/species/zombie))
				ranks[SKILL_WILLPOWER] = SKILL_EXPERIENCED
				ranks[SKILL_VIGOR] = SKILL_EXPERIENCED
				ranks[SKILL_COMBAT] = SKILL_EXPERIENCED
				ranks[SKILL_GUNS] = SKILL_UNSKILLED
			else if(istype(src, /datum/species/starlight))
				ranks[SKILL_WILLPOWER] = SKILL_MASTER
	if(!ranks[SKILL_STRENGTH])
		ranks[SKILL_STRENGTH] = ranks[SKILL_COMBAT]
	return ranks
