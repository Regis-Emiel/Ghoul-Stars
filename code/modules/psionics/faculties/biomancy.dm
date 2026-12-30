/singleton/psionic_faculty/biomancy
	id = PSI_BIOMANCY
	name = "biomancy"
	associated_intent = I_HELP
	armour_types = list("bio", "rad")

/singleton/psionic_power/biomancy
	faculty = PSI_BIOMANCY
	abstract_type = /singleton/psionic_power/biomancy
	admin_log = FALSE

/singleton/psionic_power/biomancy/proc/check_dead(mob/living/target)
	if(!istype(target))
		return FALSE
	if(target.stat == DEAD || (target.status_flags & FAKEDEATH))
		return TRUE
	return FALSE

/singleton/psionic_power/biomancy/invoke(mob/living/user, mob/living/target)
	if(check_dead(target))
		return FALSE
	. = ..()

/singleton/psionic_power/biomancy/mend
	name =            "Mend"
	bar_icon = "mend"
	cost =            14
	cooldown =        20
	recharge = 6 SECONDS
	use_melee =       TRUE
	min_rank =        PSI_RANK_IOTA
	use_description = "On help, touch the injured limb. Iota stops minor bleeding. Zeta repairs arteries, tendons and fractures, and can extract fragments with Telekinesis. Delta heals internal organs. Each cast treats one injury. A failed Willpower check also inflicts 8 toxin damage on the patient."

/singleton/psionic_power/biomancy/mend/invoke(mob/living/user, mob/living/carbon/human/target)
	if(!istype(user) || !istype(target))
		return FALSE
	var/obj/item/organ/external/E = target.get_organ(user.zone_sel.selecting)
	if(!E || E.is_stump() || BP_IS_ROBOTIC(E))
		return FALSE
	// Pick one treatment before charging. Cleanse shares this gesture.
	var/rank = user.psi.cast_grade(PSI_BIOMANCY)
	var/list/embedded = list()
	if(rank >= PSI_RANK_ZETA && user.psi.get_rank(PSI_TELEKINESIS) >= PSI_RANK_IOTA)
		for(var/obj/item/imp in E.implants)
			if(imp.w_class >= max(0, 3 - psi_steps(rank)) && !istype(imp, /obj/item/implant))
				embedded += imp

	var/repair = rank >= PSI_RANK_ZETA ? (E.status & (ORGAN_ARTERY_CUT | ORGAN_TENDON_CUT | ORGAN_BROKEN)) : 0
	var/datum/wound/bleed
	for(var/datum/wound/W in E.wounds)
		if(W.bleeding() && (rank >= PSI_RANK_ZETA || W.wound_damage() < 30))
			bleed = W
			break
	var/obj/item/organ/internal/injury
	if(rank >= PSI_RANK_DELTA)
		for(var/obj/item/organ/internal/I in E.internal_organs)
			if(!BP_IS_ROBOTIC(I) && !BP_IS_CRYSTAL(I) && I.damage > 0)
				injury = I
				break
	if(!length(embedded) && !repair && !bleed && !injury)
		return FALSE
	if(!..())
		return FALSE
	user.visible_message(SPAN_NOTICE("<i>\The [user] rests a hand on \the [target]'s [E.name]...</i>"))
	to_chat(target, SPAN_NOTICE("Your [E.name] feels warm."))
	if(length(embedded))
		var/removing = pick(embedded)
		target.remove_implant(removing, TRUE)
		to_chat(user, SPAN_NOTICE("You carefully tease \the [removing] free of \the [E]."))
	else if(repair & ORGAN_ARTERY_CUT)
		E.status &= ~ORGAN_ARTERY_CUT
		to_chat(user, SPAN_NOTICE("You mend the torn artery in \the [E]."))
	else if(repair & ORGAN_TENDON_CUT)
		E.status &= ~ORGAN_TENDON_CUT
		to_chat(user, SPAN_NOTICE("You repair the severed tendon in \the [E]."))
	else if(repair & ORGAN_BROKEN)
		E.status &= ~ORGAN_BROKEN
		E.stage = 0
		to_chat(user, SPAN_NOTICE("You coax the shattered bone together."))
	else if(bleed)
		bleed.bleed_timer = 0
		bleed.clamped = TRUE
		E.status &= ~ORGAN_BLEEDING
		to_chat(user, SPAN_NOTICE("You stem the bleeding."))
	else if(injury)
		injury.damage = max(0, injury.damage - rand((psi_steps(rank) + 2) * 2, (psi_steps(rank) + 2) * 4))
		to_chat(user, SPAN_NOTICE("You repair damaged tissue in \the [injury]."))
	if(prob(user.warp_mishap_chance(rank)))
		target.adjustToxLoss(8)
		to_chat(user, SPAN_WARNING("You lose control as the tissue knits. The treatment has poisoned the patient."))
		to_chat(target, SPAN_WARNING("A bitter taste fills your mouth."))
	return TRUE

/singleton/psionic_power/biomancy/cleanse
	name =            "Cleanse"
	bar_icon = "cleanse"
	cost =            30
	cooldown =        20
	recharge = 10 SECONDS
	use_melee =       TRUE
	min_rank =        PSI_RANK_EPSILON
	use_description = "On help, touch the patient to remove 15-20 radiation or genetic damage, plus 5 per grade above Epsilon. Mend takes priority."

/singleton/psionic_power/biomancy/cleanse/invoke(mob/living/user, mob/living/carbon/human/target)
	if(!istype(user) || !istype(target) || (!target.radiation && !target.getCloneLoss()))
		return FALSE
	. = ..()
	if(.)
		to_chat(target, SPAN_NOTICE("A healing warmth suffuses you."))
		var/removing = rand(15,20) + 5 * (user.psi.cast_grade(PSI_BIOMANCY) - min_rank)
		if(target.radiation)
			to_chat(user, SPAN_NOTICE("You repair some of the radiation-damaged tissue within \the [target]..."))
			if(target.radiation > removing)
				target.radiation -= removing
			else
				target.radiation = 0
			return TRUE
		if(target.getCloneLoss())
			to_chat(user, SPAN_NOTICE("You stitch together some of the mangled DNA within \the [target]..."))
			if(target.getCloneLoss() >= removing)
				target.adjustCloneLoss(-removing)
			else
				target.adjustCloneLoss(-(target.getCloneLoss()))
			return TRUE
		to_chat(user, SPAN_NOTICE("You can find no genetic damage or radiation to heal within \the [target]."))
		return TRUE

/singleton/psionic_power/revive
	name =            "Revive"
	bar_icon = "revive"
	cost =            150
	cooldown =        40
	recharge = 120 SECONDS
	use_grab =        TRUE
	min_rank =        PSI_RANK_GAMMA
	faculty =         PSI_BIOMANCY
	use_description = "Grab the body and use help on the head for ten seconds. Interruption risks backlash. A failed Willpower check causes backlash and the body stays dead. The time limit since death is one minute at Gamma, ten at Beta and unlimited at Alpha. Relieves 40/60/80/100 oxygen loss and attempts to restart the heart."
	admin_log = FALSE

/singleton/psionic_power/revive/proc/can_revive(mob/living/target)
	if(QDELETED(target) || target.HasTrait(/singleton/trait/daemon_host) || (target.stat != DEAD && !(target.status_flags & FAKEDEATH)))
		return FALSE
	if(iscarbon(target))
		var/mob/living/carbon/C = target
		if(C.should_have_organ(BP_BRAIN) && !C.internal_organs_by_name[BP_BRAIN])
			return FALSE
	return TRUE

/singleton/psionic_power/revive/invoke(mob/living/user, mob/living/target)
	var/biomancy_rank = user.psi.cast_grade(PSI_BIOMANCY)
	if(!isliving(target) || !istype(target) || user.zone_sel.selecting != BP_HEAD)
		return FALSE
	if(!can_revive(target))
		return FALSE
	if((biomancy_rank == PSI_RANK_GAMMA && world.time - target.timeofdeath > 1 MINUTE) || (biomancy_rank == PSI_RANK_BETA && world.time - target.timeofdeath > 10 MINUTES))
		to_chat(user, SPAN_WARNING("They have been dead for too long for you to revive."))
		return FALSE
	. = ..()
	if(.)
		user.visible_message(SPAN_NOTICE("<i>\The [user] splays out their hands over \the [target]'s body...</i>"))
		if(!user.channel_psi_grab(target, BP_HEAD, 10 SECONDS))
			return TRUE
		if(!available_to(user.psi) || !user.psi.can_use_passive() || user.psi.cast_grade(PSI_BIOMANCY) < biomancy_rank || !can_revive(target))
			return TRUE

		if(prob(user.warp_mishap_chance(biomancy_rank, 20)))
			to_chat(user, SPAN_WARNING("You lose your hold on the departing mind."))
			user.psi.backblast(rand(10,25))
			return TRUE

		for(var/mob/observer/G in GLOB.dead_mobs)
			if(G.mind && G.mind.current == target && G.client)
				to_chat(G, SPAN_NOTICE(FONT_LARGE("<b>Your body has been revived, <b>Re-Enter Corpse</b> to return to it.</b>")))
				break
		to_chat(target, SPAN_NOTICE(FONT_LARGE("<b>Life floods back into your body!</b>")))
		target.visible_message(SPAN_NOTICE("\The [target] shudders violently!"))
		target.basic_revival()
		target.adjustOxyLoss(-(40 + 20 * (biomancy_rank - PSI_RANK_GAMMA)))
		if(ishuman(target))
			var/mob/living/carbon/human/H = target
			H.resuscitate()
		return TRUE

#include "biomancy_powers.dm"
