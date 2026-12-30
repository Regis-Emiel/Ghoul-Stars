#define INVOKE_PSI_POWERS(holder, powers, target, return_on_invocation) \
	if(holder && holder.psi && holder.psi.can_use()) { \
		for(var/thing in powers) { \
			var/singleton/psionic_power/power = thing; \
			var/datum/psi_complexus/source = holder.psi; \
			var/datum/mind/caster_mind = holder.mind; \
			var/obj/item/result = power.invoke(holder, target); \
			if(QDELETED(holder) || holder.psi != source || holder.mind != caster_mind) { \
				return return_on_invocation; \
			} \
			if(result) { \
				power.handle_post_power(holder, target); \
				if(istype(result)) { \
					sound_to(holder, sound('sound/effects/psi/power_evoke.ogg')); \
					holder.psi.sustain_manifest(power, result); \
					LAZYADD(holder.psi.manifested_items, result); \
					holder.put_in_hands(result); \
				} \
				return return_on_invocation; \
			} \
		} \
	}

/mob/living/proc/astral_gesture(atom/A)
	var/turf/origin = psi_origin()
	if(!psi?.projection || incapacitated() || !origin || !A || (!isturf(A) && !isturf(A.loc)) || A.z != origin.z || !(A in view(world.view, origin)))
		return
	var/obj/item/psychic_power/telekinesis/grip = get_active_hand()
	if(istype(grip))
		grip.afterattack(A, src, FALSE)
		return
	if(get_dist(origin, A) <= 1 && psi_path_clear(origin, get_turf(A)))
		INVOKE_PSI_POWERS(src, psi.get_melee_powers(SSpsi.faculties_by_intent[a_intent]), A, TRUE)
	INVOKE_PSI_POWERS(src, psi.get_ranged_powers(SSpsi.faculties_by_intent[a_intent]), A, TRUE)

/mob/living/UnarmedAttack(atom/A, proximity)
	. = ..()
	if(. && psi)
		INVOKE_PSI_POWERS(src, psi.get_melee_powers(SSpsi.faculties_by_intent[a_intent]), A, FALSE)

/mob/living/RangedAttack(atom/A, params)
	if(psi)
		INVOKE_PSI_POWERS(src, psi.get_ranged_powers(SSpsi.faculties_by_intent[a_intent]), A, TRUE)
	. = ..()

/mob/living/proc/check_psi_grab(obj/item/grab/grab)
	if(psi && !grab.attacking && ismob(grab.affecting) && get_active_hand() == grab && grab.valid_action(grab.revision, src, grab.affecting))
		INVOKE_PSI_POWERS(src, psi.get_grab_powers(SSpsi.faculties_by_intent[a_intent]), grab.affecting, TRUE)

/mob/living/proc/psi_channel_intact(datum/mind/caster_mind, datum/psi_complexus/source, break_serial = null)
	return !QDELETED(src) && !poise_interrupted() && (isnull(break_serial) || break_serial == poise_break_serial) && mind == caster_mind && !QDELETED(source) && psi == source && source.owner == src && source.can_use_passive()

/mob/living/proc/maintains_psi_grab(obj/item/grab/grip, version, mob/living/target, zone, datum/mind/caster_mind, datum/mind/target_mind, datum/psi_complexus/source, datum/callback/target_check, break_serial = null)
	if(!psi_channel_intact(caster_mind, source, break_serial) || QDELETED(grip) || get_active_hand() != grip || grip.target_zone != zone)
		return FALSE
	return grip.valid_action(version, src, target) && target.mind == target_mind && (!target_check || invoke(target_check))

/mob/living/proc/channel_psi_grab(mob/living/target, zone, duration, datum/callback/target_check)
	var/obj/item/grab/grip = get_active_hand()
	if(!istype(grip) || grip.attacking || grip.target_zone != zone)
		return FALSE
	var/datum/mind/caster_mind = mind
	var/datum/psi_complexus/source = psi
	var/break_serial = poise_break_serial
	var/datum/callback/check = new(src, PROC_REF(maintains_psi_grab), grip, grip.revision, target, zone, caster_mind, target.mind, source, target_check, break_serial)
	if(get_poise() <= 25)
		duration += 0.3 SECONDS
	grip.attacking = TRUE
	var/interrupted = !invoke(check) || do_after_detailed(src, duration, target, DO_DEFAULT | DO_USER_UNIQUE_ACT | DO_USER_SAME_ZONE, continue_check = check)
	if(!QDELETED(grip))
		grip.attacking = FALSE
	if(interrupted)
		if(!QDELETED(src) && mind == caster_mind && psi == source && poise_break_serial == break_serial && !poise_interrupted())
			source?.backblast(rand(10,25))
		return FALSE
	return TRUE

/mob/living/attack_empty_hand(bp_hand)
	if(psi)
		INVOKE_PSI_POWERS(src, psi.get_manifestations(), src, FALSE)
	. = ..()

#undef INVOKE_PSI_POWERS
