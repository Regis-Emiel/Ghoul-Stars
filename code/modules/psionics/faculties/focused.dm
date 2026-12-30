// Deliberate casts share the gesture powers' checks and payment.
/singleton/psionic_power/focused
	abstract_type = /singleton/psionic_power/focused
	cooldown = 2 SECONDS
	var/reach = 5
	var/hostile = FALSE
	var/human_only = TRUE
	var/warning_time = 0
	var/aim_hint = "a living target"
	var/windup = 0

/singleton/psionic_power/focused/proc/cast_reach(datum/psi_complexus/psi)
	return reach

/singleton/psionic_power/focused/proc/range_label(datum/psi_complexus/psi)
	return reach ? "[cast_reach(psi)] tiles" : "Self"

/singleton/psionic_power/focused/proc/ready(mob/living/caster)
	if(!caster?.client || !available_to(caster.psi) || !caster.psi.can_use() || caster.incapacitated() || !isturf(caster.loc))
		to_chat(caster, SPAN_WARNING("You cannot focus [name] right now. Check suppression and recovery."))
		return FALSE
	var/time_left = caster.psi.power_ready[type] - world.time
	if(time_left > 0)
		to_chat(caster, SPAN_WARNING("[name] needs another [ceil(time_left / 10)] seconds."))
		return FALSE
	var/price = caster.psi.power_cost(cast_cost(caster, caster), src)
	if(caster.warp_power < price)
		to_chat(caster, SPAN_WARNING("[name] requires [price] Power."))
		return FALSE
	return TRUE

/singleton/psionic_power/focused/proc/valid_target(mob/living/caster, mob/living/target)
	if(!istype(target) || target.stat == DEAD || (human_only && !ishuman(target)))
		return FALSE
	if(caster == target)
		return !hostile
	var/turf/origin = caster.psi_origin()
	return reach && isturf(target.loc) && origin?.z == target.z && (target in view(cast_reach(caster.psi), origin))

/singleton/psionic_power/focused/proc/effect_grade(mob/living/user)
	return casting_grade(user.psi)

/singleton/psionic_power/focused/invoke(mob/living/user, atom/target, cast_message)
	if(!ready(user))
		return FALSE
	if(!valid_target(user, target))
		to_chat(user, SPAN_WARNING("No valid target in sight for [name]."))
		return FALSE
	if(user.get_poise() <= 25)
		var/break_serial = user.poise_break_serial
		var/datum/psi_complexus/source = user.psi
		var/datum/mind/caster = user.mind
		var/client/controller = user.client
		if(!do_after(user, 0.3 SECONDS, user.loc, DO_DEFAULT | DO_USER_UNIQUE_ACT))
			return FALSE
		if(QDELETED(user) || QDELETED(target) || user.client != controller || !user.psi_channel_intact(caster, source, break_serial) || !ready(user) || !valid_target(user, target))
			return FALSE
	var/grade = effect_grade(user)
	if(!..())
		return FALSE
	handle_post_power(user, target)
	begin_cast(user, target, grade, cast_message)
	return TRUE

/singleton/psionic_power/focused/proc/begin_cast(mob/living/user, mob/living/target, grade, cast_message)
	if(warning_time)
		var/turf/mark = get_turf(target)
		pulse(mark, warning_time, TRUE)
		target.visible_message(SPAN_DANGER("Light gathers beneath [target] as [user] channels [name]!"), SPAN_DANGER("The ground lights up beneath you. Move!"))
		addtimer(new Callback(src, PROC_REF(resolve_mark), user, target, mark, grade, user.mind, user.psi, target.mind, user.poise_break_serial), warning_time)
	else
		resolve(user, target, grade)
	return TRUE

/singleton/psionic_power/focused/proc/resolve_mark(mob/living/caster, mob/living/target, turf/mark, grade, datum/mind/caster_mind, datum/psi_complexus/source, datum/mind/target_mind, break_serial = null)
	if(QDELETED(caster) || QDELETED(target) || target.mind != target_mind || !caster.psi_channel_intact(caster_mind, source, break_serial) || caster.incapacitated() || !isturf(caster.loc))
		return
	if(target.loc != mark || !available_to(caster.psi) || !valid_target(caster, target))
		to_chat(caster, SPAN_NOTICE("[name] dissipates."))
		return
	resolve(caster, target, min(grade, effect_grade(caster)))

/singleton/psionic_power/focused/proc/resolve(mob/living/caster, mob/living/target, grade)
	var/damage = damage_die ? roll_damage(grade, caster) : 0
	if(hostile && damage && intercept_warp_attack(caster.psi_origin(), get_turf(target), damage))
		return
	if(hostile && target.deflect_psionic_attack(caster))
		return
	pulse(get_turf(target), 8)
	target.visible_message(SPAN_NOTICE("[caster] invokes [name] on [target]."), SPAN_NOTICE("[caster] invokes [name] on you."))
	apply_effect(caster, target, grade, damage)

/singleton/psionic_power/focused/proc/apply_effect(mob/living/caster, mob/living/target, grade, damage)
	return

/proc/psi_force_penetration(grade)
	var/static/list/penetration = list(5, 8, 14, 17, 21, 25)
	return penetration[grade - PSI_RANK_EPSILON + 1]

// Only the two marked attacks inflict trauma. Armour and physiology already reduced the wound.
/singleton/psionic_power/focused/proc/warp_trauma(mob/living/carbon/human/target, grade, injury, limit)
	if(grade < PSI_RANK_GAMMA || injury <= 0 || !istype(target) || target.stat == DEAD || target.isSynthetic())
		return
	var/obj/item/organ/internal/brain/brain = target.internal_organs_by_name[BP_BRAIN]
	if(!istype(brain))
		return
	var/static/list/multipliers = list(0.45, 0.85, 1.75, 2)
	brain.take_internal_damage(min(brain.max_damage * limit, injury * multipliers[grade - PSI_RANK_GAMMA + 1]), damage_already_resisted = TRUE)

/singleton/psionic_power/focused/proc/check_warp_burn(mob/living/caster, grade, difficulty)
	if(prob(caster.warp_mishap_chance(grade, difficulty)))
		caster.adjustFireLoss(5)
		to_chat(caster, SPAN_WARNING("Your skin burns as you release [name]."))

/singleton/psionic_power/proc/sustain_buff(mob/living/caster, mob/living/carbon/human/target, list/modifiers, duration, source)
	if(!caster.psi)
		return attune(target, modifiers, duration, source)
	if(!source)
		source = "psi_[type]"
	caster.psi.sustain_spell(src, new Callback(src, PROC_REF(expire_attunement), target, source, modifiers), duration)
	target.set_physiology_modifiers(source, modifiers)

/singleton/psionic_power/proc/attune(mob/living/carbon/human/target, list/modifiers, duration, source)
	if(!source)
		source = "psi_[type]"
	target.set_physiology_modifiers(source, modifiers)
	addtimer(new Callback(src, PROC_REF(expire_attunement), target, source, modifiers), duration)

/singleton/psionic_power/proc/expire_attunement(mob/living/carbon/human/target, source, list/modifiers)
	// A recast replaces the list. Only the current grant can expire.
	if(!QDELETED(target) && target.physiology_modifiers?[source] == modifiers)
		target.set_physiology_modifiers(source, null)

/singleton/psionic_power/proc/pulse(turf/center, duration, warning)
	var/obj/temporary/glow = new(center, duration, 'icons/map_project/port/warp_cast.dmi', "aura")
	glow.blend_mode = BLEND_ADD
	var/static/list/tints = list(PSI_BIOMANCY = "#5affb3", PSI_PYROMANCY = "#ff8020", PSI_ELECTROMANCY = "#88ddff", PSI_TELEKINESIS = "#88afff", PSI_TELEPATHY = "#ed95ff", PSI_TZEENTCH = "#40efff", PSI_NURGLE = "#99bb39")
	glow.color = tints[faculty]
	glow.transform = matrix().Scale(warning ? 1.6 : 0.4)
	animate(glow, transform = matrix().Scale(warning ? 0.8 : 1.4), alpha = warning ? 255 : 0, time = duration)

/datum/click_handler/psi_target
	flags = CLICK_HANDLER_REMOVE_ON_MOB_LOGOUT | CLICK_HANDLER_REMOVE_IF_NOT_TOP
	var/singleton/psionic_power/focused/power

/datum/click_handler/psi_target/OnClick(atom/A, params)
	var/mob/living/caster = user
	var/singleton/psionic_power/focused/selection = power
	caster.RemoveClickHandler(src)
	if(A == caster && istype(selection, /singleton/psionic_power/focused/field))
		to_chat(caster, SPAN_NOTICE("Cast cancelled."))
		return
	if(isliving(A) || istype(selection, /singleton/psionic_power/focused/field))
		selection.invoke(caster, A)
	else
		to_chat(caster, SPAN_NOTICE("Cast cancelled."))

/datum/click_handler/psi_target/proc/expire()
	if(user)
		to_chat(user, SPAN_NOTICE("Cast cancelled."))
		user.RemoveClickHandler(src)
