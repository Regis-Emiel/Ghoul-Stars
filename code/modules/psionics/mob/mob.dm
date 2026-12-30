/mob/living
	var/datum/psi_complexus/psi
	var/warp_power = 0
	var/max_warp_power = 0
	var/list/warp_power_grants
	var/warp_favour_stage = 0
	var/warp_favour_multiplier = 1
	var/warp_favour_grade

/mob/living/proc/warp_power_fraction()
	return max_warp_power ? warp_power / max_warp_power : 0

/mob/living/proc/adjust_warp_power(amount)
	warp_power = clamp(warp_power + amount, 0, max_warp_power)
	hud_used?.power_bar?.refresh(src)

// Non-psychic abilities can share Power without granting a psychic grade.
/mob/living/proc/set_warp_power_grant(source, amount)
	if(!istext(source) || !length(source) || !isnum(amount) || amount < 0)
		return
	if(amount)
		LAZYSET(warp_power_grants, source, amount)
	else
		LAZYREMOVE(warp_power_grants, source)
	update_power_capacity(psi?.rating)

// A patron can raise a personal grade. Equipment only grants access to its own disciplines.
/mob/living/proc/personal_psi_grade()
	var/grade = warp_favour_grade
	if(latent_psyker || psi?.base_grade || length(psi?.disciplines))
		grade = max(PSI_RANK_RHO, grade, psi?.base_grade)
	return grade

/mob/living/proc/set_warp_favour(stage, grade, multiplier = 1)
	warp_favour_multiplier = multiplier
	warp_favour_stage = stage
	warp_favour_grade = stage && !isSynthetic() && !HasTrait(/singleton/trait/general/blank) ? grade : null
	if(psi)
		psi.update()
	else
		update_power_capacity()

/mob/living/proc/update_power_capacity(grade)
	var/capacity = 0
	for(var/source in warp_power_grants)
		capacity = max(capacity, warp_power_grants[source])
	if(isnull(grade))
		grade = personal_psi_grade()
	if(!isnull(grade))
		var/static/list/capacities = list(10, 25, 75, 100, 135, 165, 200, 280, 380, 550, 800)
		capacity = max(capacity, capacities[clamp(grade, PSI_RANK_RHO, PSI_RANK_MAX) - PSI_RANK_RHO + 1])
	if(warp_favour_stage)
		// Scale the unmodified pool once. Higher grades get a smaller marginal bonus.
		var/bonus = min(capacity, 100) * 0.08 + max(0, capacity - 100) * 0.02
		var/minimum = round(5 * warp_favour_stage * max(1, warp_favour_multiplier), 1)
		capacity = max(minimum, capacity + round(bonus * warp_favour_stage * warp_favour_multiplier, 1))
	if(!isnull(grade))
		var/mob/living/carbon/human/H = src
		if(istype(H) && (grade > PSI_RANK_RHO || !isnull(personal_psi_grade())))
			capacity += H.physiology_bonus("warp_capacity")
	// Preserve the original starting charge without refilling on grade changes.
	if(!max_warp_power)
		warp_power = min(50, capacity)
	max_warp_power = capacity
	adjust_warp_power(0)

/mob/living/proc/psyker_recovery_rate(base_rate)
	var/static/list/rates = list(3, 4, 5, 6, 8, 12, 17, 27, 40)
	if(isnull(base_rate))
		base_rate = rates[clamp(psi.rating, PSI_RANK_IOTA, PSI_RANK_MAX) - PSI_RANK_IOTA + 1]
	var/mob/living/carbon/human/H = src
	if(istype(H) && (psi?.rating > PSI_RANK_RHO || !isnull(personal_psi_grade())))
		base_rate *= H.physiology_multiplier("psyker_recovery")
	return istype(H) ? base_rate * H.physiology_multiplier("warp_recovery") : base_rate

/mob/living/proc/recover_warp_power()
	if(warp_power >= max_warp_power)
		return
	if(psi?.rating >= PSI_RANK_IOTA)
		if(world.time >= psi.recover_after && stat != DEAD)
			var/rate = psyker_recovery_rate()
			adjust_warp_power(stat == CONSCIOUS ? rate : rate / 2)
		return
	if(stat == CONSCIOUS)
		adjust_warp_power(psyker_recovery_rate(rand(3,5)))
	else if(stat == UNCONSCIOUS)
		adjust_warp_power(psyker_recovery_rate(rand(5,8)))

/mob/living/Login()
	. = ..()
	if(psi)
		psi.update(TRUE)
		if(!psi.suppressed)
			psi.show_auras()

/mob/living/Destroy()
	QDEL_NULL(psi_lesson)
	QDEL_NULL(psi)
	. = ..()

// Starting grants and admin assignments. In-round learning goes through learn_discipline().
/mob/living/proc/set_psi_rank(faculty, rank, take_larger, defer_update, temporary, newly_learned = FALSE)
	if(!zone_sel || !SSpsi.get_faculty(faculty) || HasTrait(/singleton/trait/general/blank))
		return FALSE
	if(!favoured_discipline)
		favoured_discipline = pick(GLOB.imperial_disciplines)
	if(!psi)
		psi = new(src)
	rank = clamp(round(rank), PSI_RANK_RHO, PSI_RANK_MAX)
	if(temporary)
		psi.boost_grade = max(psi.boost_grade, min(rank, PSI_RANK_ALPHA))
		if(rank >= PSI_RANK_IOTA)
			LAZYDISTINCTADD(psi.boost_disciplines, faculty)
	else
		if(rank == PSI_RANK_RHO)
			latent_psyker = TRUE
		psi.base_grade = take_larger ? max(psi.base_grade, rank) : rank
		if(!(faculty in psi.disciplines) && (faculty in GLOB.imperial_disciplines))
			psi.learning_grades[faculty] = newly_learned ? PSI_RANK_IOTA : max(PSI_RANK_IOTA, psi.base_grade)
		psi.disciplines |= faculty
	if(!defer_update)
		psi.update()
	return TRUE

/mob/living/proc/warp_mishap_chance(grade, difficulty = 0)
	var/training = max(0, get_scaled_skill(SKILL_WILLPOWER) - SKILL_UNSKILLED)
	var/mob/living/carbon/human/H = src
	if(istype(H))
		difficulty -= H.physiology_bonus("warp_control")
	return clamp(35 + difficulty - 4 * psi_steps(grade) - 5 * training, 3, 95)

// Only displacement and pinning benefit from size.
/mob/living/proc/psi_resistance_chance(grade, physical = FALSE, mental = FALSE)
	var/chance = 20 - 4 * psi_steps(grade)
	var/size_bonus = mob_size >= MOB_HUGE ? 2 : (mob_size >= MOB_LARGE ? 1 : 0)
	var/defence
	if(ishuman(src) || istype(skillset, /datum/skillset/creature))
		defence = physical && !mental ? physical_skill() : get_scaled_skill(mental ? SKILL_WILLPOWER : SKILL_VIGOR)
	if(ishuman(src))
		var/mob/living/carbon/human/H = src
		chance += 6 * max(0, defence - SKILL_UNSKILLED)
		if(mental)
			chance += H.physiology_bonus("mental_resistance") + H.faith_resistance()
		size_bonus = max(size_bonus, H.species.grapple_rank)
	else if(istype(skillset, /datum/skillset/creature))
		// Creatures already have their own defences. Ordinary fauna keep the old chance.
		chance += 3 * max(0, defence - SKILL_UNSKILLED)
	if(physical && !mental)
		chance += 10 * size_bonus
	return clamp(chance, 5, 75)

/mob/living/proc/resist_psi_effect(grade, physical = FALSE, mental = FALSE, save_margin = null, silent = FALSE)
	// A graded save already rolled once. Its margin also determines the penalty.
	if(isnull(save_margin))
		if(stat != CONSCIOUS || !prob(psi_resistance_chance(grade, physical, mental)))
			return FALSE
	else if(save_margin < 0)
		return FALSE
	if(mental && ishuman(src))
		var/mob/living/carbon/human/H = src
		var/obj/item/I = H.worn_rite("Consecration")
		I?.wear_seal()
	if(!silent)
		to_chat(src, SPAN_NOTICE("You resist the Warp's influence."))
	return TRUE

/mob/living/proc/deflect_psionic_attack(attacker)
	if(attacker && attacker != src && divine_miss())
		return TRUE
	var/blocked = 100 * get_blocked_ratio(null, DAMAGE_PSIONIC)
	if(prob(blocked))
		if(attacker)
			to_chat(attacker, SPAN_WARNING("Your mental attack is deflected by \the [src]'s defenses!"))
			to_chat(src, SPAN_DANGER("\The [attacker] strikes out with a mental attack, but you deflect it!"))
		return TRUE
	return FALSE
