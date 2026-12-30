/obj/item
	var/quality_profile = 0
	var/default_quality = QUALITY_AVERAGE
	// Set on the type or map for a fixed grade.
	var/quality

/obj/item/proc/roll_equipment_quality()
	if(!quality_profile || !isnull(quality))
		return
	quality = spawn_quality(default_quality, rand(1, 100))

/proc/spawn_quality(ceiling, roll)
	switch(ceiling)
		if(QUALITY_POOR)
			return QUALITY_POOR
		if(QUALITY_AVERAGE)
			return roll <= 20 ? QUALITY_POOR : QUALITY_AVERAGE
		if(QUALITY_GOOD)
			return roll <= 10 ? QUALITY_POOR : (roll <= 40 ? QUALITY_AVERAGE : QUALITY_GOOD)
		if(QUALITY_MASTERWORK)
			if(roll <= 5)
				return QUALITY_POOR
			return roll <= 20 ? QUALITY_AVERAGE : (roll <= 50 ? QUALITY_GOOD : QUALITY_MASTERWORK)
		if(QUALITY_RELIC)
			if(roll <= 5)
				return QUALITY_AVERAGE
			return roll <= 20 ? QUALITY_GOOD : (roll <= 50 ? QUALITY_MASTERWORK : QUALITY_RELIC)

/proc/valid_equipment_quality(grade)
	return isnum(grade) && grade >= QUALITY_POOR && grade <= QUALITY_RELIC && grade == round(grade)

/obj/item/proc/quality_name()
	var/static/list/grades = list("Poor", "Average", "Good", "Masterwork", "Relic")
	return valid_equipment_quality(quality) ? grades[quality] : "Unknown"

/obj/item/proc/quality_steps(effect)
	return (quality && (quality_profile & effect)) ? quality - QUALITY_AVERAGE : 0

/obj/item/proc/melee_force(base_force = force)
	return base_force + quality_damage_bonus(base_force, QUALITY_MELEE)

// Keep even a four-grade difference below one point of base damage.
/obj/item/proc/quality_damage_bonus(base, effect)
	return min(0.2, base * 0.01) * quality_steps(effect)

/obj/item/gun/proc/quality_accuracy()
	return 0.1 * quality_steps(QUALITY_ACCURACY)

/obj/item/gun/proc/quality_handling(effect)
	return 1 - 0.02 * quality_steps(effect)

/obj/item/gun/proc/apply_shot_quality(obj/item/projectile/shot, include_accuracy = FALSE)
	// Handheld fire already includes workmanship in process_accuracy().
	if(include_accuracy)
		shot.hitchance_mod += quality_accuracy() * accuracy_power
	shot.damage += quality_damage_bonus(shot.damage, QUALITY_DAMAGE)
	if(quality_profile & QUALITY_SPREAD)
		var/obj/item/projectile/bullet/pellet/pellet = shot
		if(istype(pellet))
			pellet.spread_step *= quality_handling(QUALITY_SPREAD)
