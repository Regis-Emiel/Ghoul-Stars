/datum/extension/armor/psionic
	expected_type = /datum/psi_complexus
	full_block_message = "You block the blow with your mind!"
	partial_block_message = "You soften the blow with your mind!"

/datum/extension/armor/psionic/get_value(key)
	var/datum/psi_complexus/psi = holder
	return psi.get_armour(key)

/datum/extension/armor/psionic/get_blocked(damage_type, damage_flags, armor_pen = 0, damage = 5, reinforcement = 0)
	var/datum/psi_complexus/psi = holder
	if(psi.rating != PSI_RANK_ALPHA_PLUS || damage <= 0 || (damage_flags & DAMAGE_FLAG_BYPASS_PSI))
		return ..()
	var/key = get_armor_key(damage_type, damage_flags)
	if(!(key in list("bullet", "laser", "energy")) || !psi.get_armour(key))
		return ..()
	// Reserve Power for earlier hits in the same processing tick.
	var/reserve = max(0, psi.owner.warp_power - psi.power_cost(psi.armor_cost))
	return clamp((reserve - armor_pen) / damage, 0, 1)

/datum/extension/armor/psionic/on_blocking(damage, damage_type, damage_flags, armor_pen, blocked)
	var/datum/psi_complexus/psi = holder
	var/blocked_damage = damage * blocked
	if(blocked_damage)
		psi.spend_power_armor(blocked_damage)
