/datum/mind
	var/list/lightning_runes

/datum/psi_complexus/proc/refresh_rune_mark()
	var/singleton/psionic_power/focused/field/kine_blade/blades = GET_SINGLETON(/singleton/psionic_power/focused/field/kine_blade)
	if(blades.available_to(src))
		owner.verbs |= /mob/living/proc/mark_kine_item
	else
		owner.verbs -= /mob/living/proc/mark_kine_item
	if((PSI_ELECTROMANCY in active_disciplines) && unlock_grade(PSI_ELECTROMANCY) >= PSI_RANK_GAMMA)
		owner.verbs |= /mob/living/proc/rune_mark
	else
		owner.verbs -= /mob/living/proc/rune_mark
	var/singleton/psionic_power/rune_party/summon = GET_SINGLETON(/singleton/psionic_power/rune_party)
	if(summon.available_to(src))
		owner.verbs |= /mob/living/proc/summon_rune_party
	else
		owner.verbs -= /mob/living/proc/summon_rune_party

/obj/item/clothing/proc/accepts_step_rune()
	return armor_repair_type || istype(src, /obj/item/clothing/suit/armor) || istype(src, /obj/item/clothing/head/helmet)

/mob/living/proc/rune_surfaces()
	var/list/choices = list("Floor beneath you" = loc)
	for(var/obj/item/clothing/C in src)
		if(C.accepts_step_rune())
			choices["Armour [length(choices)] - [C.name]"] = C
	return choices

/mob/living/proc/can_mark_rune(atom/surface, label, list/registry)
	if(!label || !istype(loc, /turf/simulated/floor) || isAdminLevel(z) || QDELETED(surface))
		to_chat(src, SPAN_WARNING("Stand on a floor and choose a name for the rune."))
		return FALSE
	var/obj/item/clothing/C = surface
	if(surface != loc && (!istype(C) || C.loc != src || !C.accepts_step_rune()))
		return FALSE
	if(locate(/obj/decal/cleanable/step_rune) in surface)
		to_chat(src, SPAN_WARNING("There is already a rune here."))
		return FALSE
	for(var/other in registry)
		if(lowertext(other) == lowertext(label))
			to_chat(src, SPAN_WARNING("A rune already bears that name."))
			return FALSE
	return TRUE

/obj/decal/cleanable/step_rune
	var/list/registry
	var/on_armour = FALSE

/obj/decal/cleanable/step_rune/proc/inscribe(list/book, label)
	registry = book
	rune_name = label
	book[label] = src
	on_armour = istype(loc, /obj/item/clothing)
	if(on_armour)
		GLOB.destroyed_event.register(loc, src, TYPE_PROC_REF(/datum, qdel_self))

/obj/decal/cleanable/step_rune/proc/site()
	if(QDELETED(src) || !registry || registry[rune_name] != src)
		return
	if(on_armour)
		if(!istype(loc, /obj/item/clothing) || QDELETED(loc))
			return
		if(!isturf(loc.loc) && !(isliving(loc.loc) && isturf(loc.loc.loc)))
			return
	else if(!isturf(loc))
		return
	var/turf/T = get_turf(src)
	if(istype(T, /turf/simulated/floor) && !isAdminLevel(T.z))
		return T

/obj/decal/cleanable/step_rune/proc/landing()
	var/turf/T = site()
	if(!T || (locate(/obj/portal) in T))
		return
	if(!is_blocked_turf(T) && !(locate(/mob/living) in T))
		return T
	if(on_armour)
		return adjacent_rune_landing(T)

/proc/adjacent_rune_landing(turf/T)
	for(var/turf/simulated/floor/F in orange(1, T))
		if(!is_blocked_turf(F) && !(locate(/mob/living) in F) && !(locate(/obj/portal) in F) && psi_step_clear(T, F))
			return F

/mob/living/proc/valid_rune_metal(obj/item/I, atom/surface)
	if(QDELETED(I) || I == surface || (I != get_active_hand() && I != get_inactive_hand()) || !canUnEquip(I))
		return FALSE
	if(!(I.get_material_name() in list(MATERIAL_SILVER, MATERIAL_GOLD)))
		return FALSE
	var/obj/item/stack/S = I
	return !istype(S) || (!S.uses_charge && S.can_use(1))

/mob/living/proc/rune_offering(atom/surface)
	var/list/options = list()
	for(var/obj/item/I in list(get_active_hand(), get_inactive_hand()))
		if(valid_rune_metal(I, surface))
			options["[I == get_active_hand() ? "Active" : "Other"] hand - [I.name]"] = I
	if(length(options))
		var/choice = input(src, "Choose an offering. This consumes the whole item or one unit from a stack.", "Rune offering") as null|anything in options
		return choice ? options[choice] : null
	var/mob/living/carbon/human/H = src
	if(!istype(H) || !H.vessel || H.vessel.get_reagent_amount(/datum/reagent/blood) < 100)
		to_chat(src, SPAN_WARNING("Hold silver or gold to trace the rune. You lack the blood to draw it yourself."))
		return
	if(alert(src, "You hold no usable silver or gold. Draw the rune with 100 units of your own blood?", "Rune offering", "Cancel", "Give blood") == "Give blood")
		return "blood"

/mob/living/proc/pay_rune_offering(offering, atom/surface, cult = FALSE)
	var/mob/living/carbon/human/H = src
	if(offering == "blood")
		if(!istype(H) || !H.vessel || H.vessel.get_reagent_amount(/datum/reagent/blood) < 100)
			to_chat(src, SPAN_WARNING("You no longer have enough blood."))
			return FALSE
	else if(!istype(offering, /obj/item) || !valid_rune_metal(offering, surface))
		to_chat(src, SPAN_WARNING("You no longer hold the offering."))
		return FALSE
	if(cult && (!istype(H) || !H.pay_rite_blood(null, 0, H.loc, "Make Rune")))
		return FALSE
	if(offering == "blood")
		return H.vessel.remove_reagent(/datum/reagent/blood, 100)
	var/obj/item/stack/S = offering
	if(istype(S))
		return S.use(1)
	qdel(offering)
	return TRUE

/mob/living/proc/rune_mark()
	set name = "Rune Mark"
	set category = "Psyker"
	set desc = "Name a floor or a piece of armour you carry or wear for your own Rune Step. Hold silver or gold, or spend 100 of your own blood."
	var/singleton/psionic_power/focused/rune_step/S = GET_SINGLETON(/singleton/psionic_power/focused/rune_step)
	if(!mind || !S.available_to(psi) || !psi.can_use_passive() || incapacitated() || !isturf(loc))
		to_chat(src, SPAN_WARNING("Release your psychic powers and stand on a floor to mark a rune."))
		return
	var/datum/mind/original = mind
	var/turf/start = loc
	var/list/choices = rune_surfaces()
	var/choice = input(src, "Mark the floor or armour. The rune travels with the armour.", "Rune Mark") as null|anything in choices
	if(!choice)
		return
	var/atom/surface = choices[choice]
	var/label = sanitize(input(src, "Name your destination.", "Rune Mark") as null|text, 32)
	if(!label || mind != original || loc != start || !S.available_to(psi) || !psi.can_use_passive() || incapacitated() || !can_mark_rune(surface, label, mind.lightning_runes))
		return
	var/offering = rune_offering(surface)
	if(!offering || mind != original || loc != start || !S.available_to(psi) || !psi.can_use_passive() || incapacitated() || !can_mark_rune(surface, label, mind.lightning_runes))
		return
	if(!pay_rune_offering(offering, surface))
		return
	LAZYINITLIST(mind.lightning_runes)
	var/obj/decal/cleanable/step_rune/R = new(surface)
	R.inscribe(mind.lightning_runes, label)
	S.pulse(start, 7)
	to_chat(src, SPAN_NOTICE("You trace [label] on \the [surface]. Use Rune Step to return."))

/singleton/psionic_power/focused/rune_step
	name = "Rune Step"
	bar_icon = "rune_step"
	faculty = PSI_ELECTROMANCY
	min_rank = PSI_RANK_GAMMA
	cost = 95
	recharge = 40 SECONDS
	reach = 0
	use_description = "Use Psyker > Rune Mark on a floor or armour. Hold silver or gold, or spend 100 blood. Step to one of your marks within vox range at Gamma, or at any distance from Beta."

/singleton/psionic_power/focused/rune_step/proc/in_range(mob/living/user, turf/site, grade, list/levels)
	if(user.psi?.projection && !user.psi.projection.in_region(site))
		return FALSE
	if(!site || site == user.psi_origin() || isAdminLevel(site.z) || isAdminLevel(user.z))
		return FALSE
	if(grade >= PSI_RANK_BETA || site.z == user.z)
		return TRUE
	if(!levels)
		levels = GLOB.using_map.vox_broadcast_levels(user.z, HAIL_FREQ, TRUE)
	return (site.z in levels)

/singleton/psionic_power/focused/rune_step/valid_target(mob/living/caster, obj/decal/cleanable/step_rune/R)
	if(!istype(R) || QDELETED(R) || !caster.mind || caster.mind.lightning_runes?[R.rune_name] != R || !isturf(caster.loc) || caster.anchored || caster.buckled || caster.controlled_by_grab())
		return FALSE
	var/singleton/teleport/tele = GET_SINGLETON(/singleton/teleport)
	var/turf/T = R.landing()
	return T && T != caster.loc && (!caster.psi.projection || caster.psi.projection.clear_route(T)) && in_range(caster, R.site(), effect_grade(caster)) && tele.can_transport(caster)

/singleton/psionic_power/focused/rune_step/invoke(mob/living/user, atom/target)
	if(!ready(user) || !user.mind)
		return FALSE
	var/datum/mind/original = user.mind
	var/grade = effect_grade(user)
	var/list/levels = grade < PSI_RANK_BETA ? GLOB.using_map.vox_broadcast_levels(user.z, HAIL_FREQ, TRUE) : null
	var/list/options = list()
	for(var/key in original.lightning_runes)
		var/obj/decal/cleanable/step_rune/R = original.lightning_runes[key]
		var/turf/landing = R.landing()
		if(landing && landing != user.loc && (!user.psi.projection || user.psi.projection.clear_route(landing)) && in_range(user, R.site(), grade, levels))
			options["[R.on_armour ? "Armour" : "Floor"] - [key]"] = R
	if(!length(options))
		to_chat(user, SPAN_WARNING("No clear rune in range. Use Psyker > Rune Mark on a floor or armour."))
		return FALSE
	var/choice = input(user, "Choose your destination.", name) as null|anything in options
	if(!choice || QDELETED(user) || user.mind != original || QDELETED(options[choice]))
		return FALSE
	return ..(user, options[choice])

/singleton/psionic_power/focused/rune_step/begin_cast(mob/living/user, obj/decal/cleanable/step_rune/R, grade)
	var/turf/T = R.landing()
	if(!T)
		return
	if(user.psi.projection)
		if(user.psi.projection.move_form(T))
			pulse(T, 8)
		return
	user.release_puller()
	user.stop_pulling()
	user.forceMove(T)
	pulse(T, 8)

// Verb only. Both rune traditions share one payment and cooldown.
/singleton/psionic_power/rune_party
	name = "Summon Rune Party"
	min_rank = PSI_RANK_ALPHA
	cost = 140
	cooldown = 2 SECONDS
	recharge = 45 SECONDS
	use_sound = 'sound/effects/psi/vanderlin/charging_lightning.ogg'

/singleton/psionic_power/rune_party/proc/cult_access(datum/psi_complexus/psi)
	var/datum/chaos_oath/tzeentch/oath = psi.owner.mind?.chaos_oath
	return (PSI_TZEENTCH in psi.active_disciplines) && istype(oath) && oath.knows_far_step(psi.owner)

/singleton/psionic_power/rune_party/proc/personal_access(datum/psi_complexus/psi)
	return (PSI_ELECTROMANCY in psi.active_disciplines) && psi.unlock_grade(PSI_ELECTROMANCY) >= min_rank

/singleton/psionic_power/rune_party/available_to(datum/psi_complexus/psi)
	return psi && psi.unlock_grade() >= min_rank && (personal_access(psi) || cult_access(psi))

/singleton/psionic_power/rune_party/proc/ready(mob/living/user)
	if(!user.mind || user.mind.current != user || !available_to(user.psi) || !user.psi.can_use() || user.incapacitated() || user.iron_shell || !isturf(user.loc) || isAdminLevel(user.z))
		to_chat(user, SPAN_WARNING("You cannot focus the summons here. Check suppression and recovery."))
		return FALSE
	var/remaining = user.psi.power_ready[type] - world.time
	if(remaining > 0)
		to_chat(user, SPAN_WARNING("The summons needs another [ceil(remaining / 10)] seconds."))
		return FALSE
	var/price = user.psi.power_cost(cost)
	if(user.warp_power < price)
		to_chat(user, SPAN_WARNING("You need [price] Power for the summons."))
		return FALSE
	return TRUE

/obj/decal/cleanable/step_rune/proc/summon_wearer(mob/living/caster, list/levels)
	if(!on_armour || !site())
		return
	var/mob/living/carbon/human/H = loc.loc
	if(!istype(H) || H == caster || H.stat == DEAD || !(H.z in levels) || H.anchored || H.buckled || H.controlled_by_grab())
		return
	if(!(loc in list(H.wear_suit, H.w_uniform, H.head, H.wear_mask, H.gloves, H.shoes, H.glasses)))
		return
	var/singleton/teleport/tele = GET_SINGLETON(/singleton/teleport)
	if(tele.can_transport(H))
		return H

/singleton/psionic_power/rune_party/proc/collect(mob/living/user, list/book, prefix, list/levels, list/options, list/wearers)
	for(var/key in book)
		var/obj/decal/cleanable/step_rune/R = book[key]
		var/mob/living/H = R.summon_wearer(user, levels)
		if(H && !(H in wearers))
			options["[prefix] - [key] ([H.name])"] = R
			wearers[H] = R

/mob/living/proc/summon_rune_party()
	set name = "Summon Rune Party"
	set category = "Psyker"
	set desc = "Bring one living wearer of marked armour to your side. Vox range applies at every grade."
	var/singleton/psionic_power/rune_party/S = GET_SINGLETON(/singleton/psionic_power/rune_party)
	if(!S.ready(src))
		return
	var/datum/mind/original = mind
	var/list/levels = GLOB.using_map.vox_broadcast_levels(z, HAIL_FREQ, TRUE)
	var/list/options = list()
	var/list/wearers = list()
	if(S.personal_access(psi))
		S.collect(src, original.lightning_runes, "Personal", levels, options, wearers)
	if(S.cult_access(psi))
		S.collect(src, GLOB.tzeentch_cult.step_runes, "Tzeentch", levels, options, wearers)
	if(!length(options))
		to_chat(src, SPAN_WARNING("No one within vox range is wearing eligible runed armour."))
		return
	var/choice = input(src, "Summon one wearer for [psi.power_cost(S.cost)] Power. The wearer will be pulled to your side.", "Summon Rune Party") as null|anything in options
	if(!choice || QDELETED(src) || mind != original || QDELETED(options[choice]))
		return
	for(var/mob/living/H in wearers)
		if(wearers[H] == options[choice])
			S.summon(src, options[choice], H)
			return

/singleton/psionic_power/rune_party/proc/summon(mob/living/user, obj/decal/cleanable/step_rune/R, mob/living/wearer)
	if(!ready(user) || QDELETED(R) || QDELETED(wearer))
		return FALSE
	var/personal = personal_access(user.psi) && user.mind.lightning_runes?[R.rune_name] == R
	var/shared = cult_access(user.psi) && GLOB.tzeentch_cult.step_runes[R.rune_name] == R
	var/list/levels = GLOB.using_map.vox_broadcast_levels(user.z, HAIL_FREQ, TRUE)
	if((!personal && !shared) || R.summon_wearer(user, levels) != wearer)
		to_chat(user, SPAN_WARNING("The wearer is no longer within reach."))
		return FALSE
	var/turf/arrival = adjacent_rune_landing(user.loc)
	if(!arrival)
		to_chat(user, SPAN_WARNING("There is no clear floor beside you."))
		return FALSE
	if(!commit_cast(user, wearer))
		return FALSE
	if(personal && !shared)
		user.psi.practise_discipline(PSI_ELECTROMANCY, user.psi.power_cost(cost))
	handle_post_power(user, wearer)
	var/singleton/psionic_power/effect = shared ? GET_SINGLETON(/singleton/psionic_power/focused/gateway) : GET_SINGLETON(/singleton/psionic_power/focused/rune_step)
	effect.pulse(wearer.loc, 8)
	wearer.release_puller()
	wearer.stop_pulling()
	wearer.forceMove(arrival)
	effect.pulse(arrival, 8)
	to_chat(wearer, SPAN_WARNING("The rune on your armour flares. [user] draws you through the warp!"))
	return TRUE
