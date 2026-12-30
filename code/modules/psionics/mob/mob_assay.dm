/mob/living/proc/show_psi_assay(mob/viewer, obj/machinery/psi_meter/machine)

	if(!viewer) viewer = usr

	var/use_He_is =  "You are"
	var/use_He_has = "You have"
	if(istype(machine) || viewer != src)
		var/datum/gender/G = GLOB.gender_datums[gender]
		use_He_is =  "[G.He] [G.is]"
		use_He_has = "[G.He] [G.has]"

	var/list/dat = list()

	dat += "<h2>Summary</h2>"
	dat += "<hr>"

	if(psi)

		var/effective_rating = psi.rating
		if((machine || viewer != src) && effective_rating > 1 && psi.suppressed)
			effective_rating = max(0, psi.rating-2)
		var/use_rating
		var/rating_descriptor
		if(mind && !psi.suppressed)
			if(viewer != src && GLOB.thralls.is_antagonist(mind) && ishuman(viewer))
				var/mob/living/H = viewer
				if(H.psi && H.psi.get_rank(PSI_BIOMANCY) >= PSI_RANK_DELTA)
					dat += SPAN_COLOR("#ff0000", "<b>Their mind has been cored like an apple, and enslaved by another operant psychic.</b>")

		use_rating = psyker_grade_name(effective_rating)
		rating_descriptor = effective_rating >= PSI_RANK_IOTA ? "Psychic activity detected." : "No active psychic powers detected."

		dat += "[use_He_has] a measured psyker grade of [use_rating].<br><i>[rating_descriptor]</i><hr>"

		if(!istype(machine))

			dat += "[use_He_is] currently <b>[psi.suppressed ? "suppressing" : "not suppressing"]</b> psychic abilities.<br>"
			dat += "[use_He_has] <b>[warp_power]/[max_warp_power]</b> Power remaining.<br>"
			dat += "<hr>"

			if(viewer == src)
				dat += "Permanent grade [psyker_grade_name(psi.base_grade)]<br>"
				if(psi.base_grade >= PSI_RANK_GAMMA && !isSynthetic())
					dat += "Natural resilience improves your health and reduces incoming damage, even while suppressed.<br>"
				if(psi.rating == PSI_RANK_ALPHA_PLUS)
					dat += "Active psychic armour can absorb gunfire and energy attacks covered by your disciplines until your Power runs low.<br>"
				dat += "Favoured discipline [favoured_discipline ? capitalize(favoured_discipline) : "Random"]<br>"
				dat += "Lessons completed [mind?.completed_psi_lessons || 0] &middot; Additional disciplines [length(mind?.learned_disciplines)]<br>"
			if(personal_psi_grade() < PSI_RANK_IOTA)
				for(var/id in psi.disciplines)
					dat += "<b>[capitalize(id)]</b> (dormant until Iota)<br>"
			for(var/id in psi.active_disciplines)
				dat += "<b>[capitalize(id)]</b>[(id in psi.disciplines) ? "" : " (temporary)"]"
				if(viewer == src && psi.learning_grades[id])
					var/learned = psi.learning_grades[id]
					dat += " &middot; Learning Grade [psyker_grade_name(learned)] &middot; Casting [psyker_grade_name(psi.cast_grade(id))]"
					if(learned < psi.base_grade)
						dat += " &middot; [psi.learning_progress[id] || 0]/[psi.learning_cost(learned)] Power to [psyker_grade_name(learned + 1)]"
					else
						dat += " &middot; At cap"
				dat += "<br>"
			dat += "<hr>"

			if(viewer == src)
				if(psi.ui)
					var/list/commands = list()
					if(/mob/living/proc/rune_mark in verbs)
						commands += "Rune Mark"
					if(/mob/living/carbon/human/proc/make_step_rune in verbs)
						commands += "Make Rune"
					if(/mob/living/carbon/human/proc/far_step in verbs)
						commands += "Far Step"
					if(/mob/living/proc/summon_rune_party in verbs)
						commands += "Summon Rune Party"
					if(/mob/living/proc/teach_discipline in verbs)
						commands += "Take Disciple"
					if(/mob/living/proc/end_psi_lesson in verbs)
						commands += "End Psychic Training"
					if(/mob/living/carbon/human/proc/dispel_iron_shell in verbs)
						commands += "Dispel Iron Shell"
					for(var/obj/item/clothing/head/helmet/space/psi_amp/lesser/A in src)
						if(/obj/item/clothing/head/helmet/space/psi_amp/lesser/proc/integrate in A.verbs)
							commands |= "Integrate Psionic Amplifier"
						if(/obj/item/clothing/head/helmet/space/psi_amp/lesser/proc/deintegrate in A.verbs)
							commands |= "Remove Psi-Amp"
					if(length(commands))
						dat += "Open the <b>Psyker</b> tab for [english_list(commands)].<br>"
					dat += psi.casting_controls()
					dat += "Recover [psyker_recovery_rate()] Power per second while awake, starting 2 seconds after a cast. <a href='?src=\ref[psi.ui];refresh=1'>Refresh</a><br>"
					for(var/id in psi.active_disciplines)
						var/singleton/psionic_faculty/school = SSpsi.get_faculty(id)
						dat += "<h3>[capitalize(school.name)]</h3><table width='100%' cellpadding='4'>"
						for(var/grade = PSI_RANK_IOTA to PSI_RANK_MAX)
							for(var/singleton/psionic_power/power in school.powers)
								if(!power.name || power.min_rank != grade)
									continue
								var/locked = grade > psi.unlock_grade(id) || !power.available_to(psi)
								var/base_cost = locked ? power.cost : power.cast_cost(psi.owner, psi.owner)
								var/price = locked ? "[base_cost] base" : "[psi.power_cost(base_cost, power)]"
								dat += "<tr><td width='30%'><b>[power.name]</b><br>[psyker_grade_name(grade)][locked ? " (locked)" : (power.requires_push(psi) ? " (Push required)" : "")]<br>[price] Power[locked ? "" : "<br>+[power.perils_gain(psi, base_cost)] Perils"]</td><td>"
								if(!locked && psi.power_ready[power.type] > world.time)
									dat += "<b>[ceil((psi.power_ready[power.type] - world.time) / 10)]s remaining at refresh</b><br>"
								if(istype(power, /singleton/psionic_power/focused))
									var/singleton/psionic_power/focused/spell = power
									if(!locked)
										dat += "<a href='?src=\ref[psi.ui];cast=\ref[spell]'>[istype(spell, /singleton/psionic_power/focused/interception) && psi.listening_grade ? "Stop listening" : (spell.reach ? "Aim" : "Cast")]</a> "
									dat += "[locked ? "Locked" : spell.range_label(psi)][spell.human_only ? ", human" : ""][spell.reach && !spell.human_only ? ", [spell.aim_hint]" : ""][spell.windup ? ", [spell.windup / 10]s windup" : ""][spell.warning_time ? ", [spell.warning_time / 10]s to evade" : ""]<br>"
								if(!locked && power.damage_die)
									dat += "<b>Roll [power.damage_formula(power.casting_grade(psi), src)]</b><br>"
								if(!locked && istype(power, /singleton/psionic_power/focused/field))
									var/singleton/psionic_power/focused/field/field = power
									if(field.cast_radius(field.casting_grade(psi), ready_metamagic_rod()) > field.radius(field.casting_grade(psi)))
										dat += "Maximize adds one tile to the area.<br>"
								dat += "[power.use_description]<br><i>[power.cooldown / 10]s shared recovery[power.recharge ? ", [power.reuse_delay(psi) / 10]s reuse" : ""]</i></td></tr>"
						dat += "</table>"

	else
		var/grade = personal_psi_grade()
		dat += isnull(grade) ? "[use_He_has] no notable Psyker sensitivity." : "[use_He_has] a [psyker_grade_name(grade)] grade with dormant potential and [warp_power]/[max_warp_power] Power."

	if(istype(machine))
		dat += "<a href='byond://?src=\ref[machine];print=1'>Print</a> <a href='byond://?src=\ref[machine];clear=1'>Clear Buffer</a>"
		machine.last_assay = dat
		return

	var/datum/browser/popup = new(viewer, "psi_assay_\ref[src]", "Psi-Assay", 670, 620)
	popup.set_content(jointext(dat,null))
	popup.open()
