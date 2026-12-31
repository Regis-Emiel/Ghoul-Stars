#include "nurgle_equipment.dm"

GLOBAL_VAR_INIT(serious_infections, 0)

/datum/mind
	var/list/infection_favour_ready
	var/list/nurgle_achievements
	var/list/rewarded_gifts
	var/rewarded_thrall = FALSE
	var/next_blood_offering = 0

/datum/chaos_oath/nurgle
	var/blessings = 0
	var/image/champion_mark
	var/list/flesh_thralls

/proc/reward_flock(amount, reason, infection = FALSE)
	for(var/datum/mind/M in GLOB.nurgle_cult.current_antagonists)
		var/datum/chaos_oath/nurgle/N = M.chaos_oath
		if(!istype(N) || M.current?.mind != M)
			continue
		if(infection)
			N.blessings++
		N.reward(amount, reason, M.current)

/mob/living/carbon/human/proc/share_infection_favour(kind, amount = 1)
	if(!mind?.key || mind.current != src || !kind || amount <= 0)
		return
	GLOB.serious_infections++
	if(sworn_to_nurgle() || mind.infection_favour_ready?[kind] > world.time)
		return
	LAZYSET(mind.infection_favour_ready, kind, world.time + 30 MINUTES)
	reward_flock(amount, "Grandfather shares his blessings.", TRUE)

/datum/chaos_oath/nurgle/proc/achievement(mob/living/user, kind)
	// Each entry pays once per mind, in order.
	var/static/list/rewards = list(
		/obj/structure/nurgle/pool = list(1, 1, 1, 1),
		/obj/structure/nurgle/maw = list(1, 1),
		/obj/structure/nurgle/altar = list(4, 2),
		/obj/structure/nurgle/altar/healing = list(3),
		/obj/machinery/chemical_dispenser/plague = list(3),
		/datum/plague/rot = list(3),
		/datum/plague/blight = list(5),
		/datum/plague/tears = list(8)
	)
	var/list/prizes = rewards[kind]
	var/datum/mind/M = user.mind
	if(!prizes || M?.chaos_oath != src || M.current != user)
		return
	var/next = (M.nurgle_achievements?[kind] || 0) + 1
	if(next > length(prizes))
		return
	LAZYSET(M.nurgle_achievements, kind, next)
	reward(prizes[next], "Your work pleases Grandfather.", user)

/datum/chaos_oath/nurgle/proc/reward_flesh(mob/living/user, datum/mind/patient, gift, thrall)
	if(patient != user.mind && !patient?.key)
		return
	var/amount = 0
	if(!(gift in patient.rewarded_gifts))
		amount = (patient == user.mind || length(patient.rewarded_gifts)) ? 1 : 3
		LAZYADD(patient.rewarded_gifts, gift)
	if(thrall && !patient.rewarded_thrall && patient != user.mind)
		patient.rewarded_thrall = TRUE
		amount += 5
	reward(amount, "You have shaped living flesh.", user)

/datum/chaos_oath/nurgle/proc/can_offer_blood(datum/mind/M)
	return M?.chaos_oath == src && favour_stage() == 1 && world.time >= M.next_blood_offering

/obj/decal/cleanable/chaos_circle/nurgle/proc/offer_blood(mob/living/carbon/human/user)
	var/datum/chaos_oath/nurgle/N = user.mind?.chaos_oath
	if(!istype(N) || !N.can_offer_blood(user.mind))
		return
	var/obj/item/vessel = user.rite_blood(20)
	if(!vessel || !user.chant_rite(src, 12 SECONDS, N, vessel, 20))
		return
	if(!can_join_favour(user) || !N.can_offer_blood(user.mind) || !user.pay_rite_blood(vessel, 20, null, "Blood Offering"))
		return
	if(user.blank_blocks_power(src, TRUE) || !N.rite_check(src, user))
		return
	user.mind.next_blood_offering = world.time + 5 MINUTES
	N.reward(min(5, 15 - N.favour), "Grandfather accepts the blood.", user)

/datum/chaos_oath/nurgle/proc/champion_appearance(horns)
	return overlay_image('icons/map_project/port/nurgle_marks.dmi', horns ? "bone_horns" : "tendrils", flags = RESET_COLOR)

/datum/chaos_oath/nurgle/apply_favour(mob/living/member)
	if(!owns_oath(member))
		return
	var/stage = favour_stage()
	if(member.mind?.chaos_oath == src && stage < 3)
		member.set_warp_power_grant("nurgle_oath", stage == 1 ? 15 : 30)
	favour_grade = null
	if(member.mind?.chaos_oath == src && stage >= 3 && !member.isSynthetic() && !member.HasTrait(/singleton/trait/general/blank))
		var/static/list/grades = list(PSI_RANK_IOTA, PSI_RANK_ZETA, PSI_RANK_DELTA)
		favour_grade = grades[stage - 2]
		if(!member.psi)
			member.psi = new(member)
	..()
	if(member.mind?.chaos_oath == src && ishuman(member))
		var/mob/living/carbon/human/H = member
		if(length(flesh_thralls))
			H.verbs |= /mob/living/carbon/human/proc/command_thrall
		var/resistance = 1 - 0.1 * stage
		H.set_physiology_modifiers("nurgle_oath", list("toxins" = resistance, "radiation" = resistance))
		if(istype(H.plague, /datum/plague/tears))
			var/datum/plague/tears/tears = H.plague
			tears.last_stage = 0
			H.remove_movement_modifier("plague")
		if(stage == 5)
			if((H.species?.name in HUMAN_SPECIES) && !H.isSynthetic() && !champion_mark)
				champion_mark = champion_appearance(prob(50))
			H.queue_icon_update()
	if(stage >= 3 && member.warp_power_grants?["nurgle_oath"])
		member.set_warp_power_grant("nurgle_oath", 0)

/mob/living/proc/sworn_to_nurgle()
	return istype(mind?.chaos_oath, /datum/chaos_oath/nurgle)

/obj/decal/cleanable/chaos_circle/nurgle/rite_actions(datum/mind/M)
	. = ..()
	if(is_follower(M))
		. += list("Craft Rot", "Craft Flesh", "Craft Plague")
		var/datum/chaos_oath/nurgle/N = M.chaos_oath
		if(istype(N) && N.can_offer_blood(M))
			. += "Blood Offering"

/obj/decal/cleanable/chaos_circle/nurgle/proc/free_ground(turf/T)
	return istype(T, /turf/simulated/floor) && Adjacent(T) && !is_blocked_turf(T) && !(locate(/obj/structure/nurgle) in T)

/obj/item/reagent_containers/food/snacks/proc/whole_rite_meat()
	var/static/list/meats = list(
		/obj/item/reagent_containers/food/snacks/meat,
		/obj/item/reagent_containers/food/snacks/fish,
		/obj/item/reagent_containers/food/snacks/shellfish,
		/obj/item/reagent_containers/food/snacks/xenomeat,
		/obj/item/reagent_containers/food/snacks/bearmeat,
		/obj/item/reagent_containers/food/snacks/spider
	)
	return !bitecount && !QDELETED(src) && is_type_in_list(src, meats) && !istype(src, /obj/item/reagent_containers/food/snacks/meat/syntiflesh)

/obj/decal/cleanable/chaos_circle/nurgle/proc/offering_text(list/cost)
	var/list/parts = list()
	if(cost["meat"])
		parts += "[cost["meat"]] meat"
	if(cost["sheets"])
		parts += rite_material_names(cost["sheets"])
	var/datum/reagent/brew = cost["brew"]
	if(brew)
		parts += "[cost["units"]] units of [initial(brew.name)]"
	return english_list(parts, "")

/obj/decal/cleanable/chaos_circle/nurgle/proc/gather_offering(list/cost, mob/living/user)
	var/list/items = list()
	var/remaining = cost["meat"]
	if(remaining)
		for(var/obj/item/reagent_containers/food/snacks/F in loc)
			if(F.whole_rite_meat())
				items[F] = 1
				if(!--remaining)
					break
		if(remaining)
			to_chat(user, SPAN_WARNING("Place [remaining] more whole cut\s of meat or fish on the circle."))
			return
	if(cost["sheets"])
		var/list/sheets = ritual_sheets(cost["sheets"])
		if(!sheets)
			to_chat(user, SPAN_WARNING("The circle needs [rite_material_names(cost["sheets"])]."))
			return
		for(var/stack in sheets)
			items[stack] = sheets[stack]
	var/datum/reagent/brew = cost["brew"]
	if(brew)
		for(var/obj/item/reagent_containers/glass/B in loc)
			if(!QDELETED(B) && B.is_open_container() && B.reagents?.has_reagent(brew, cost["units"]))
				items[B] = cost["units"]
				return items
		to_chat(user, SPAN_WARNING("Place an open bottle of [initial(brew.name)] on the circle. Draw [cost["units"]] units from the plague cauldron."))
		return
	return items

/obj/decal/cleanable/chaos_circle/nurgle/proc/consume_offering(list/items, list/cost)
	for(var/obj/item/I in items)
		if(istype(I, /obj/item/stack/material))
			var/obj/item/stack/material/S = I
			S.use(items[I])
		else if(istype(I, /obj/item/reagent_containers/glass))
			I.reagents.remove_reagent(cost["brew"], items[I])
		else
			qdel(I)

/obj/decal/cleanable/chaos_circle/nurgle/proc/resolve_offering(mob/living/carbon/human/user, datum/chaos_oath/nurgle/oath, obj/item/vessel, choice, list/cost)
	var/list/items = gather_offering(cost, user)
	if(!items || !user.pay_rite_blood(vessel, cost["blood"], null, choice, cost["power"]))
		return FALSE
	if(user.blank_blocks_power(src, TRUE) || !oath.rite_check(src, user))
		return FALSE
	consume_offering(items, cost)
	return TRUE

/obj/decal/cleanable/chaos_circle/nurgle/proc/rot_recipes()
	var/static/list/recipes = list(
		/obj/structure/nurgle/pool = list("meat" = 1, "blood" = 20, "power" = 5, "favour" = 0),
		/obj/structure/nurgle/maw = list("meat" = 1, "sheets" = list(/obj/item/stack/material/steel = 2), "blood" = 20, "power" = 10, "favour" = 0),
		/obj/structure/nurgle/altar = list("meat" = 3, "sheets" = list(/obj/item/stack/material/steel = 5, /obj/item/stack/material/glass = 2), "blood" = 40, "power" = 20, "favour" = 15),
		/obj/structure/nurgle/altar/healing = list("meat" = 3, "sheets" = list(/obj/item/stack/material/cloth = 3), "brew" = /datum/reagent/warp_brew/wax, "units" = 5, "blood" = 50, "power" = 30, "favour" = 15),
		/obj/structure/nurgle/cradle = list("meat" = 5, "sheets" = list(/obj/item/stack/material/steel = 5), "brew" = /datum/reagent/warp_brew/marrow, "units" = 10, "blood" = 75, "power" = 40, "favour" = 40)
	)
	return recipes

/obj/decal/cleanable/chaos_circle/nurgle/proc/plague_recipes()
	var/static/list/recipes = list(
		"Nurgle's Rot" = list("kind" = /datum/plague/rot, "meat" = 2, "brew" = /datum/reagent/warp_brew/wax, "units" = 5, "blood" = 15, "power" = 5, "favour" = 15, "altars" = 0, "pools" = 0, "duration" = 10 SECONDS),
		"Death Blight" = list("kind" = /datum/plague/blight, "brew" = /datum/reagent/warp_brew/marrow, "units" = 10, "exhaustion" = 20 MINUTES, "blood" = 60, "power" = 35, "favour" = 40, "altars" = 1, "pools" = 4, "duration" = 30 SECONDS),
		"Tears" = list("kind" = /datum/plague/tears, "brew" = /datum/reagent/warp_brew/amber, "units" = 15, "exhaustion" = 30 MINUTES, "blood" = 100, "power" = 60, "favour" = 75, "altars" = 2, "pools" = 8, "duration" = 60 SECONDS)
	)
	return recipes

/obj/decal/cleanable/chaos_circle/nurgle/proc/plague_requirements(list/cost, favour, list/ready)
	var/list/missing = list()
	if(cost["altars"])
		var/altars = 0
		var/pools = 0
		var/unsupported = 0
		var/young = 0
		var/spent = 0
		for(var/obj/structure/nurgle/G in GLOB.nurgle_growths)
			if(QDELETED(G))
				continue
			if(G.type == /obj/structure/nurgle/altar)
				altars++
				continue
			var/obj/structure/nurgle/pool/P = G
			if(!istype(P))
				continue
			pools++
			if(QDELETED(P.root))
				unsupported++
			else if(P.matures_at > world.time)
				young++
			else if(P.exhausted_until > world.time)
				spent++
			else
				ready += P
		var/need_altars = max(0, cost["altars"] - altars)
		var/need_pools = max(0, cost["pools"] - pools)
		var/list/build = list()
		if(need_altars)
			build += "[need_altars] more Power Altar\s"
		if(need_pools)
			build += "[need_pools] more maggot pool\s"
		if(length(build))
			missing += "You must still construct [english_list(build)]."
		if(length(ready) < cost["pools"] && (young || spent || unsupported))
			missing += "Maggot pools ready [length(ready)]/[cost["pools"]]."
			if(unsupported)
				missing += "Restore Power Altar support to [unsupported] maggot pool\s."
			if(young)
				missing += "[young] maggot pool\s still need[young == 1 ? "s" : ""] time to mature."
			if(spent)
				missing += "[spent] maggot pool\s [spent == 1 ? "is" : "are"] exhausted."
	if(favour < cost["favour"])
		missing += "You need [cost["favour"] - favour] more favour."
	return jointext(missing, " ")

/obj/decal/cleanable/chaos_circle/nurgle/proc/finish_plague(list/cost, list/ready)
	for(var/i = 1 to cost["pools"] / 2)
		var/obj/structure/nurgle/pool/P = ready[i]
		P.exhausted_until = world.time + cost["exhaustion"]
	return new /obj/item/reagent_containers/glass/plague_vessel(loc, cost["kind"])

/mob/living/carbon/human/proc/flesh_price()
	var/static/list/prices = list(
		list("meat" = 0, "blood" = 20, "power" = 10, "dc" = 6),
		list("meat" = 1, "blood" = 30, "power" = 15, "dc" = 9),
		list("meat" = 2, "blood" = 40, "power" = 20, "dc" = 12),
		list("meat" = 3, "brew" = /datum/reagent/warp_brew/marrow, "units" = 5, "blood" = 50, "power" = 25, "dc" = 15),
		list("meat" = 4, "brew" = /datum/reagent/warp_brew/marrow, "units" = 10, "blood" = 60, "power" = 30, "dc" = 18)
	)
	if(length(flesh_gifts) < length(prices))
		return prices[length(flesh_gifts) + 1]

/obj/decal/cleanable/chaos_circle/nurgle/proc/craft(mob/living/carbon/human/user, choice)
	var/datum/chaos_oath/nurgle/oath = user.mind.chaos_oath
	var/mob/living/carbon/human/patient
	var/datum/mind/patient_mind
	var/turf/site
	var/design
	var/list/cost
	var/list/ready
	var/duration = 10 SECONDS
	if(choice == "Craft Plague")
		var/list/recipes = plague_recipes()
		var/list/designs = list()
		for(var/key in recipes)
			var/list/price = recipes[key]
			designs["[key] ([offering_text(price)], [price["blood"]] blood, [price["power"]] Power, [price["favour"]] favour)"] = key
		design = designs[input(user, "Place an open bottle of cauldron brew on the circle. Pools mature in ten minutes. Death Blight needs 1 Power Altar and 4 mature pools across the cult, exhausting 2 for 20 minutes. Tears needs 2 altars and 8 pools, exhausting 4 for 30 minutes. Each bottle holds two doses.", choice) as null|anything in designs]
		if(!design || !can_join_favour(user) || user.mind.chaos_oath != oath)
			return
		cost = recipes[design]
		var/missing = plague_requirements(cost, oath.favour, list())
		if(missing)
			to_chat(user, SPAN_WARNING(missing))
			return
		duration = cost["duration"]
	else if(choice == "Craft Rot")
		var/list/recipes = rot_recipes()
		var/list/designs = list()
		for(var/obj/structure/nurgle/path as anything in recipes)
			var/list/price = recipes[path]
			designs["[initial(path.name)] ([offering_text(price)], [price["blood"]] blood, [price["power"]] Power, [price["favour"]] favour)"] = path
		var/rank = oath.favour_stage()
		design = designs[input(user, "Place materials and open bottles of cauldron brew on the circle. A Power Altar sustains growths within 25 tiles and one cradle. You can sustain [rank] altar\s and [rank] trap\s.", choice) as null|anything in designs]
		if(!design)
			return
		cost = recipes[design]
		if(oath.favour < cost["favour"] || !oath.has_build_slot(user.mind, design))
			to_chat(user, SPAN_WARNING("You lack the favour for another growth of this kind."))
			return
		var/list/places = list()
		for(var/turf/T in orange(1, src))
			if(free_ground(T) && (design == /obj/structure/nurgle/altar || supporting_altar(T, design)))
				places[dir2text(get_dir(src, T))] = T
		if(!length(places))
			to_chat(user, SPAN_WARNING("You need a clear tile beside the circle. Only a Power Altar can grow outside another altar's reach. Each can sustain one cradle."))
			return
		site = places[input(user, "Choose a direction from the circle.", choice) as null|anything in places]
		if(!site)
			return
	else
		var/list/patients = list()
		for(var/mob/living/carbon/human/H in loc)
			if(H.can_shape_flesh() && (H != user || H.flesh_failures < 2))
				patients += H
		if(!length(patients))
			to_chat(user, SPAN_WARNING("You need a living subject on the circle. Allow five minutes between gifts. You cannot risk surrendering your own mind."))
			return
		patient = input(user, "Whose flesh will you shape?", choice) as null|anything in patients
		if(!patient || !patient.can_shape_flesh())
			return
		patient_mind = patient.mind
		cost = patient.flesh_price()
		var/static/list/gifts = list("Sinew (+25% grip, +15% melee damage, +15% delay)", "Hide (-20% brute and burn damage, +20% delay)", "Fleet limbs (-10% delay, +5% brute damage taken)", "Blubber (-30% pain, +15% delay, +25% hunger)", "Marrow (+50% natural healing, +15% delay, +25% hunger)")
		var/list/options = list()
		for(var/i = 1 to length(gifts))
			if(patient.can_shape_flesh(i))
				options[gifts[i]] = i
		var/materials = offering_text(cost)
		var/instructions = materials ? "Place [materials] on the circle. " : ""
		design = options[input(user, "[instructions]Hold [cost["blood"]] blood. Costs [cost["power"]] Power. Willpower DC [cost["dc"]]. Failed saves cost a language, then the use of complex tools, then control of the body.", choice) as null|anything in options]
		if(!design || QDELETED(patient) || patient.loc != loc || patient.mind != patient_mind || !patient.can_shape_flesh(design) || patient.flesh_price() != cost)
			return
	if(!can_join_favour(user) || user.mind.chaos_oath != oath || !user.has_rite_power(cost["power"]))
		return
	if(!gather_offering(cost, user))
		return
	var/obj/item/vessel = user.rite_blood(cost["blood"])
	if(!vessel)
		return
	if(patient)
		to_chat(patient, SPAN_DANGER("[user] begins reshaping your flesh. A failed save may cost you a language, your wits or control of your body. Leave the circle to interrupt the rite!"))
	if(!user.chant_rite(src, duration, oath, vessel, cost["blood"], flesh_patient = patient))
		return
	if(!can_join_favour(user) || user.mind.chaos_oath != oath)
		return
	var/obj/structure/nurgle/altar/support
	if(choice == "Craft Plague")
		ready = list()
		var/missing = plague_requirements(cost, oath.favour, ready)
		if(missing)
			to_chat(user, SPAN_WARNING(missing))
			return
	else if(choice == "Craft Flesh")
		if(QDELETED(patient) || patient.loc != loc || patient.mind != patient_mind || !patient.can_shape_flesh(design) || patient.flesh_price() != cost)
			return
	else
		if(!free_ground(site) || oath.favour < cost["favour"] || !oath.has_build_slot(user.mind, design))
			return
		if(design != /obj/structure/nurgle/altar)
			support = supporting_altar(site, design)
			if(!support)
				to_chat(user, SPAN_WARNING("No Power Altar can sustain this growth."))
				return
	if(!resolve_offering(user, oath, vessel, choice, cost))
		return
	if(choice == "Craft Plague")
		if(finish_plague(cost, ready))
			oath.achievement(user, cost["kind"])
	else if(patient)
		patient.shape_flesh(user, design)
		oath.reward_flesh(user, patient_mind, design, patient.flesh_failures == 3)
	else
		var/obj/structure/nurgle/growth = new design(site)
		growth.take_root(user.mind, support)
		oath.achievement(user, design)

/mob/living/carbon/human
	var/flesh_failures = 0
	var/list/flesh_gifts
	var/next_flesh_gift = 0

/mob/living/carbon/human/proc/can_shape_flesh(gift)
	return stat != DEAD && mind && !isSynthetic() && world.time >= next_flesh_gift && flesh_failures < 3 && length(flesh_gifts) < 5 && !LAZYISIN(flesh_gifts, gift)

/mob/living/carbon/human/proc/shape_flesh(mob/living/carbon/human/caster, gift)
	if(!can_shape_flesh(gift))
		return
	var/list/price = flesh_price()
	next_flesh_gift = world.time + 5 MINUTES
	LAZYADD(flesh_gifts, gift)
	var/source = "nurgle_flesh_[gift]"
	switch(gift)
		if(1)
			set_physiology_modifiers(source, list("strength" = 1.25, "melee_damage" = 1.15))
		if(2)
			set_physiology_modifiers(source, list("brute" = 0.8, "burn" = 0.8))
		if(3)
			set_physiology_modifiers(source, list("brute" = 1.05))
		if(4)
			set_physiology_modifiers(source, list("pain" = 0.7, "hunger" = 1.25))
		if(5)
			set_physiology_modifiers(source, list("natural_healing" = 1.5, "hunger" = 1.25))
	add_movement_modifier(source, gift == 3 ? 0.9 : (gift == 2 ? 1.2 : 1.15))
	visible_message(SPAN_DANGER("The flesh beneath [src]'s skin shifts and swells."))
	custom_pain("Your flesh tears and knits itself together.", 20)
	if(psi_will_save(price["dc"]))
		to_chat(src, SPAN_NOTICE("Your thoughts are still your own."))
		return
	flesh_failures++
	switch(flesh_failures)
		if(1)
			var/list/known = list()
			for(var/datum/language/L in languages)
				if(L.name != LANGUAGE_LOW_GOTHIC && L.name != LANGUAGE_CULT && !(L.flags & INNATE))
					known += L.name
			if(length(known))
				var/lost = pick(known)
				remove_language(lost)
				to_chat(src, SPAN_DANGER("You can no longer recall a word of [lost]."))
			else
				to_chat(src, SPAN_DANGER("Your thoughts grow sluggish."))
		if(2)
			to_chat(src, SPAN_DANGER("You have forgotten how to work guns and machinery."))
		if(3)
			to_chat(src, SPAN_DANGER("The last of your thoughts slip away."))
			ghostize(FALSE)
			a_intent = I_HURT
			faction = caster.faction
			QDEL_NULL(ai_holder)
			var/datum/ai_holder/human/thrall/A = new(src)
			ai_holder = A
			A.resume_unattended()
			var/datum/chaos_oath/nurgle/oath = caster.mind?.chaos_oath
			if(caster != src && istype(oath))
				oath.bind_thrall(caster, A)
				to_chat(caster, SPAN_NOTICE("Use Command Thrall to give orders to [src]."))

/datum/ai_holder/human/thrall
	wander = FALSE
	cooperative = FALSE
	speak_chance = 0
	max_home_distance = 0
	follow_distance = 2

/datum/chaos_oath/nurgle/proc/bind_thrall(mob/living/carbon/human/caster, datum/ai_holder/human/thrall/A)
	LAZYADD(flesh_thralls, weakref(A))
	A.set_follow(caster)
	caster.verbs |= /mob/living/carbon/human/proc/command_thrall

/datum/chaos_oath/nurgle/proc/stop_thralls()
	for(var/weakref/W in flesh_thralls)
		var/datum/ai_holder/human/thrall/A = W.resolve()
		if(!A)
			flesh_thralls -= W
			continue
		A.remove_target()
		A.lose_follow()

/mob/living/carbon/human/proc/command_thrall()
	set name = "Command Thrall"
	set category = "Chaos"
	var/datum/chaos_oath/nurgle/oath = mind?.chaos_oath
	if(!istype(oath) || mind.current != src || incapacitated())
		return
	var/list/servants = list()
	for(var/mob/living/carbon/human/H in view(7, src))
		var/datum/ai_holder/human/thrall/A = H.ai_holder
		if(istype(A) && (weakref(A) in oath.flesh_thralls) && !H.stat)
			servants += H
	if(!length(servants))
		to_chat(src, SPAN_WARNING("None of your thralls are in sight."))
		return
	var/mob/living/carbon/human/H = input(src, "Choose a thrall.") as null|anything in servants
	if(!H)
		return
	var/order = input(src, "Give an order.") as null|anything in list("Follow", "Stay", "Attack")
	var/mob/living/victim
	if(order == "Attack")
		victim = input(src, "Attack whom?") as null|mob in view(7, src)
		if(!isliving(victim) || victim == src || victim == H)
			return
	var/datum/ai_holder/human/thrall/A = H?.ai_holder
	if(!order || mind?.chaos_oath != oath || mind.current != src || !istype(A) || !(weakref(A) in oath.flesh_thralls) || incapacitated() || H.stat || !(H in view(7, src)))
		return
	A.remove_target()
	A.lose_follow()
	if(order == "Follow")
		A.set_follow(src)
	else if(order == "Attack" && victim && A.can_see_target(victim))
		A.give_target(victim, TRUE)

/obj/structure/nurgle
	name = "flesh growth"
	anchored = TRUE
	density = FALSE
	health_max = 80
	icon = 'icons/effects/blood.dmi'
	icon_state = "gibmid2"

// Only growths made by the rite count towards territory and personal limits.
GLOBAL_LIST_EMPTY(nurgle_growths)
GLOBAL_LIST_EMPTY(nurgle_power_altars)
GLOBAL_LIST_EMPTY(wilting_growths)

/datum/chaos_oath/nurgle/proc/has_build_slot(datum/mind/builder, design)
	var/category
	var/limit = favour_stage()
	if(ispath(design, /obj/structure/nurgle/altar))
		category = /obj/structure/nurgle/altar
	else if(design == /obj/structure/nurgle/maw)
		category = design
	else
		return TRUE
	for(var/obj/structure/nurgle/G in GLOB.nurgle_growths)
		if(istype(G, category) && G.grower?.resolve() == builder)
			if(--limit <= 0)
				return FALSE
	return TRUE

/proc/supporting_altar(turf/site, design)
	for(var/obj/structure/nurgle/altar/A in GLOB.nurgle_power_altars)
		if(A.z != site.z || get_dist(A, site) > 25 || QDELETED(A))
			continue
		if(design == /obj/structure/nurgle/cradle && A.cradle)
			continue
		return A

/obj/structure/nurgle
	var/weakref/grower
	var/obj/structure/nurgle/altar/root
	var/list/wither_group

/obj/structure/nurgle/altar
	var/obj/structure/nurgle/cradle/cradle

/obj/structure/nurgle/Initialize()
	. = ..()
	set_damage_resistance(DAMAGE_FIRE, 2)

/obj/structure/nurgle/proc/take_root(datum/mind/builder, obj/structure/nurgle/altar/support)
	grower = weakref(builder)
	GLOB.nurgle_growths += src
	if(type == /obj/structure/nurgle/altar)
		GLOB.nurgle_power_altars += src
		restore_growths()
	else
		bind_altar(support)

/obj/structure/nurgle/proc/bind_altar(obj/structure/nurgle/altar/support)
	root = support
	if(root)
		if(istype(src, /obj/structure/nurgle/cradle))
			root.cradle = src
		stop_withering()
	else
		if(!length(GLOB.wilting_growths))
			addtimer(new Callback(GLOBAL_PROC, GLOBAL_PROC_REF(start_wilting), list()), world.tick_lag)
		GLOB.wilting_growths[weakref(src)] = TRUE

// Support changes immediately. Stagger the warnings and subsequent damage ticks.
/proc/start_wilting(list/warned)
	var/list/group = list()
	var/count = 0
	var/limit = min(8, length(GLOB.wilting_growths))
	while(count < limit)
		var/weakref/W = GLOB.wilting_growths[++count]
		var/obj/structure/nurgle/G = W.resolve()
		if(!G || G.root || G.wither_group)
			continue
		group += G
		G.wither_group = group
		for(var/mob/M in viewers(G))
			if(M.client && !(M in warned))
				M.show_message(SPAN_WARNING("The flesh of [G] begins to shrivel."), VISIBLE_MESSAGE)
				warned += M
		if(TICK_CHECK)
			break
	if(length(group))
		addtimer(new Callback(GLOBAL_PROC, GLOBAL_PROC_REF(wither_growths), group), 1 MINUTE)
	GLOB.wilting_growths.Cut(1, count + 1)
	if(length(GLOB.wilting_growths))
		addtimer(new Callback(GLOBAL_PROC, GLOBAL_PROC_REF(start_wilting), warned), world.tick_lag)

/obj/structure/nurgle/proc/restore_growths()
	for(var/obj/structure/nurgle/G in GLOB.nurgle_growths)
		if(!G.root && G.type != /obj/structure/nurgle/altar)
			var/obj/structure/nurgle/altar/A = supporting_altar(G.loc, G.type)
			if(A)
				G.bind_altar(A)

/obj/structure/nurgle/proc/stop_withering()
	if(wither_group)
		wither_group -= src
		wither_group = null

/proc/wither_growths(list/group)
	// Damage can destroy a growth and remove it from the batch.
	for(var/obj/structure/nurgle/G in group.Copy())
		if(!QDELETED(G) && !G.root && G.wither_group == group)
			G.damage_health(ceil(G.get_max_health() / 5), DAMAGE_BRUTE)
	if(length(group))
		addtimer(new Callback(GLOBAL_PROC, GLOBAL_PROC_REF(wither_growths), group), 1 MINUTE)

/obj/structure/nurgle/Destroy()
	GLOB.nurgle_growths -= src
	stop_withering()
	if(type == /obj/structure/nurgle/altar)
		GLOB.nurgle_power_altars -= src
		for(var/obj/structure/nurgle/G in GLOB.nurgle_growths)
			if(G.root == src)
				G.bind_altar(supporting_altar(G.loc, G.type))
	else if(root && root.cradle == src)
		root.cradle = null
		restore_growths()
	root = null
	grower = null
	return ..()

/obj/structure/nurgle/on_death()
	qdel(src)

/obj/structure/nurgle/pool
	name = "maggot pool"
	desc = "Pale grubs writhe in a puddle of yellow pus."
	icon_state = "mfloor4"
	color = "#989348"
	var/matures_at
	var/exhausted_until = 0

/obj/structure/nurgle/pool/Initialize()
	. = ..()
	matures_at = world.time + 10 MINUTES

/datum/mind
	var/next_maggot_feast = 0

/obj/structure/nurgle/pool/attack_hand(mob/living/user)
	if(!istype(user) || !user.sworn_to_nurgle() || user.incapacitated() || !user.Adjacent(src))
		return
	if(exhausted_until > world.time)
		to_chat(user, SPAN_WARNING("This pool is exhausted. It will recover in [ceil((exhausted_until - world.time) / 600)] minutes."))
		return
	if(user.mind.next_maggot_feast > world.time)
		to_chat(user, SPAN_WARNING("You cannot stomach another feast for [ceil((user.mind.next_maggot_feast - world.time) / 600)] minutes."))
		return
	if(user.warp_power >= user.max_warp_power)
		to_chat(user, SPAN_NOTICE("Your Power is full."))
		return
	user.mind.next_maggot_feast = world.time + 20 MINUTES
	user.adjust_warp_power(user.max_warp_power)
	user.visible_message(SPAN_DANGER("[user] scoops up a handful of maggots and swallows them."))

/obj/structure/nurgle/pool/Crossed(mob/living/L)
	..()
	if(!istype(L) || L.stat == DEAD || L.sworn_to_nurgle())
		return
	if(L.evade_hazard(src, 14))
		return
	L.adjustBruteLoss(6)
	if(!L.nurgle_worms)
		L.nurgle_worms = addtimer(new Callback(L, TYPE_PROC_REF(/mob/living, worm_bite)), 5 SECONDS, TIMER_STOPPABLE)
		L.verbs |= /mob/living/proc/remove_nurgle_worms
		to_chat(L, SPAN_DANGER("Worms burrow into your flesh! Use Remove Worms to pull them out."))

/mob/living
	var/nurgle_worms = FALSE

/mob/living/proc/worm_bite()
	if(stat == DEAD)
		nurgle_worms = FALSE
		verbs -= /mob/living/proc/remove_nurgle_worms
		return
	adjustBruteLoss(2)
	nurgle_worms = addtimer(new Callback(src, PROC_REF(worm_bite)), 5 SECONDS, TIMER_STOPPABLE)

/mob/living/proc/remove_nurgle_worms()
	set name = "Remove Worms"
	set category = "Chaos"
	if(!incapacitated() && do_after(src, 4 SECONDS, src, DO_DEFAULT | DO_USER_UNIQUE_ACT) && nurgle_worms)
		deltimer(nurgle_worms)
		nurgle_worms = FALSE
		verbs -= /mob/living/proc/remove_nurgle_worms
		visible_message(SPAN_NOTICE("[src] pulls the last worm free."))

/obj/structure/nurgle/maw
	name = "flesh trap"
	desc = "A ring of crooked teeth protrudes from the raw flesh."
	color = "#bd7166"
	can_buckle = TRUE
	buckle_sound = 'sound/weapons/bite.ogg'
	var/leg
	var/next_struggle = 0
	var/chew_timer

/obj/structure/nurgle/maw/Crossed(mob/living/L)
	..()
	if(!istype(L) || L.stat == DEAD || buckled_mob || L.sworn_to_nurgle() || L.is_pentagrammatic_target())
		return
	if(L.evade_hazard(src, 14))
		return
	leg = pick(BP_L_LEG, BP_R_LEG)
	L.apply_damage(15, DAMAGE_BRUTE, leg, used_weapon = src)
	if(can_buckle(L, null, TRUE) && buckle_mob(L))
		L.visible_message(SPAN_DANGER("Teeth close around [L]'s leg!"), SPAN_DANGER("The teeth sink into your leg! Resist to pull free or damage the mouth. Struggling may tear your leg."))
		chew_timer = addtimer(new Callback(src, PROC_REF(chew), L), 5 SECONDS, TIMER_STOPPABLE)

/obj/structure/nurgle/maw/proc/chew(mob/living/L)
	if(!L || L != buckled_mob)
		return
	if(L.stat == DEAD)
		unbuckle_mob()
		return
	L.apply_damage(4, DAMAGE_BRUTE, leg, used_weapon = src)
	chew_timer = addtimer(new Callback(src, PROC_REF(chew), L), 5 SECONDS, TIMER_STOPPABLE)

/obj/structure/nurgle/maw/user_buckle_mob(mob/living/M, mob/user, silent)
	return FALSE

/obj/structure/nurgle/maw/user_unbuckle_mob(mob/living/user, silent)
	if(!buckled_mob || !istype(user) || user.stat || !user.Adjacent(src) || world.time < next_struggle)
		return
	next_struggle = world.time + 3 SECONDS
	var/chance = 20
	var/mob/living/carbon/human/H = user
	if(istype(H))
		chance += 100 * (H.grapple_multiplier("strength") - 1) + H.vigor_control_bonus()
	if(prob(clamp(chance, 5, 95)))
		visible_message(SPAN_NOTICE("[user] wrenches the jaws apart!"))
		return unbuckle_mob()
	visible_message(SPAN_DANGER("The teeth tear deeper into [buckled_mob]'s leg!"))
	buckled_mob.apply_damage(8, DAMAGE_BRUTE, leg, used_weapon = src)

/obj/structure/nurgle/maw/post_health_change(health_mod, prior_health, damage_type)
	..()
	if(health_mod < 0 && buckled_mob && prob(40))
		visible_message(SPAN_NOTICE("The jaws spring open!"))
		unbuckle_mob()

/obj/structure/nurgle/maw/unbuckle_mob()
	if(chew_timer)
		deltimer(chew_timer)
		chew_timer = null
	return ..()

/obj/structure/nurgle/maw/Destroy()
	unbuckle_mob()
	return ..()

/obj/structure/nurgle/altar
	name = "flesh altar of power"
	desc = "A swollen mass of soft tissue, threaded with green veins."
	icon = 'icons/obj/flora/ausflora2.dmi'
	icon_state = "meatshroom1"
	color = "#95cc72"
	density = TRUE

/obj/structure/nurgle/altar/healing
	name = "flesh altar of healing"
	desc = "A sheet of fresh skin covers the pulsating mass."
	icon_state = "meatshroom2"
	color = "#ffac99"

/obj/structure/nurgle/altar/Initialize()
	. = ..()
	addtimer(new Callback(src, PROC_REF(bless)), 5 SECONDS)

/mob/living
	var/next_flesh_healing = 0
	var/next_flesh_power = 0

/obj/structure/nurgle/altar/proc/bless()
	for(var/mob/living/L in view(3, src))
		if(L.stat == DEAD || !L.sworn_to_nurgle())
			continue
		if(istype(src, /obj/structure/nurgle/altar/healing))
			if(world.time >= L.next_flesh_healing)
				L.next_flesh_healing = world.time + 5 SECONDS
				L.heal_overall_damage(2, 2)
		else if(world.time >= L.next_flesh_power && world.time >= L.psi?.recover_after)
			L.next_flesh_power = world.time + 5 SECONDS
			L.adjust_warp_power(3)
	addtimer(new Callback(src, PROC_REF(bless)), 5 SECONDS)

/obj/structure/nurgle/cradle
	name = "daemon cradle"
	desc = "A hollow sac of flesh. A narrow slit runs down its side."
	icon = 'icons/obj/flora/ausflora2.dmi'
	icon_state = "meatshroom3"
	density = TRUE
	var/daemon_type
	var/needed
	var/incubation
	var/hatch_time

/obj/structure/nurgle/cradle/examine(mob/user)
	. = ..()
	if(hatch_time)
		to_chat(user, SPAN_NOTICE("The sac pulses. It will split in about [max(0, ceil((hatch_time - world.time) / 10))] seconds."))
	else if(daemon_type)
		to_chat(user, SPAN_NOTICE("The sac needs [needed] more organ\s."))
	else
		to_chat(user, SPAN_NOTICE("Feed it internal organs taken from living humans. Artificial organs will not take."))

/obj/structure/nurgle/cradle/use_tool(obj/item/W, mob/living/user, list/click_params)
	var/obj/item/organ/internal/O = W
	if(!istype(O) || !user.sworn_to_nurgle())
		return ..()
	if(hatch_time || !root)
		to_chat(user, SPAN_WARNING("The sac will take no more flesh for now."))
		return TRUE
	var/static/list/brood = list(
		"Plaguebearer (4 organs, 7 minutes)" = list(/mob/living/simple_animal/hostile/daemon/plaguebearer/cradle, 4, 7 MINUTES),
		"Daemonic hulk (6 organs, 10 minutes)" = list(/mob/living/simple_animal/hostile/daemon/hulk/nurgle, 6, 10 MINUTES)
	)
	var/list/recipe
	if(!daemon_type)
		recipe = brood[input(user, "What will the cradle bear?") as null|anything in brood]
		if(!recipe || daemon_type)
			return TRUE
	if(QDELETED(O) || QDELETED(src) || !root || hatch_time || !user.Adjacent(src) || user.incapacitated() || !user.sworn_to_nurgle() || O.loc != user)
		return TRUE
	if(!O.living_offering || O.owner || BP_IS_ROBOTIC(O))
		to_chat(user, SPAN_WARNING("The sac recoils from [O]."))
		return TRUE
	if(!user.unEquip(O))
		return TRUE
	if(recipe)
		daemon_type = recipe[1]
		needed = recipe[2]
		incubation = recipe[3]
	qdel(O)
	if(--needed)
		to_chat(user, SPAN_NOTICE("The sac needs [needed] more organ\s."))
	else
		hatch_time = world.time + incubation
		visible_message(SPAN_DANGER("Something stirs inside [src]."))
		addtimer(new Callback(src, PROC_REF(hatch)), incubation)
	return TRUE

/obj/structure/nurgle/cradle/proc/hatch()
	if(!hatch_time || world.time < hatch_time)
		return
	if(!root)
		addtimer(new Callback(src, PROC_REF(hatch)), 10 SECONDS)
		return
	var/mob/living/simple_animal/hostile/daemon/D = new daemon_type(loc)
	D.faction = GLOB.nurgle_cult.faction
	var/datum/ai_holder/simple_animal/melee/daemon/flock/F = D.ai_holder
	if(istype(F))
		F.builder = grower
		D.add_language(LANGUAGE_CULT)
		D.default_language = all_languages[LANGUAGE_CULT]
		var/datum/mind/builder = grower?.resolve()
		var/datum/chaos_oath/nurgle/N = builder?.chaos_oath
		var/hulk = istype(D, /mob/living/simple_animal/hostile/daemon/hulk/nurgle)
		if(istype(N) && builder.current?.mind == builder && (builder in GLOB.nurgle_cult.current_antagonists))
			N.reward(hulk ? 8 : 5, "Your cradle has borne a daemon.", builder.current)
		reward_flock(hulk ? 2 : 1, "A daemon has joined the flock.")
	visible_message(SPAN_DANGER("[D] tears its way out of [src]!"))
	if(istype(F))
		var/datum/ghosttrap/cradle_daemon/offer = get_ghost_trap("daemon of Nurgle")
		offer.request_player(D, "A Nurgle cult has hatched a [D.name]. Will you serve the flock?", 1 MINUTE)
	qdel(src)

/datum/ghosttrap/cradle_daemon
	object = "daemon of Nurgle"
	ghost_trap_role = "Daemon of Nurgle"
	ghost_trap_message = "They have joined the flock."
	ban_checks = list(MODE_NURGLE)
	can_set_own_name = FALSE

/datum/ghosttrap/cradle_daemon/proc/available(mob/living/simple_animal/hostile/daemon/D)
	if(!istype(D) || QDELETED(D) || D.stat || D.key || D.client || !isturf(D.loc))
		return FALSE
	return istype(D.ai_holder, /datum/ai_holder/simple_animal/melee/daemon/flock) && request_timeouts[D] > world.time

/datum/ghosttrap/cradle_daemon/assess_candidate(mob/observer/ghost/candidate, mob/target, feedback = TRUE)
	if(!available(target))
		if(feedback)
			to_chat(candidate, SPAN_WARNING("That daemon is no longer available."))
		return FALSE
	if(!istype(candidate) || !GLOB.borers.eligible_volunteer(candidate) || candidate.client.get_preference_value(/datum/client_preference/notify_ghost_trap) == GLOB.PREF_NO)
		return FALSE
	return ..()

/datum/ghosttrap/cradle_daemon/welcome_candidate(mob/target)
	unregister_target(target)
	to_chat(target, SPAN_NOTICE("You are a [target.name] of Nurgle. Protect the flock. Its cultists can give you orders by voice or by pointing."))

/mob/living/simple_animal/hostile/daemon/Login()
	if(istype(ai_holder, /datum/ai_holder/simple_animal/melee/daemon/flock))
		ai_holder.autopilot = FALSE
	return ..()

/mob/living/simple_animal/hostile/daemon/Logout()
	. = ..()
	if(istype(ai_holder, /datum/ai_holder/simple_animal/melee/daemon/flock))
		addtimer(new Callback(ai_holder, TYPE_PROC_REF(/datum/ai_holder, resume_unattended)), 1 SECOND)

/mob/living/simple_animal/hostile/daemon/hulk/nurgle
	parent_type = /mob/living/simple_animal/hostile/daemon/hulk/summoned
	speak_emote = list("growls")
	ai_holder = /datum/ai_holder/simple_animal/melee/daemon/flock
	maxhealth = 400
	health = 400
	natural_weapon = /obj/item/natural_weapon/daemon/hulk/nurgle

/obj/item/natural_weapon/daemon/hulk/nurgle
	parent_type = /obj/item/natural_weapon/daemon/hulk/summoned
	force = 45

/mob/living/simple_animal/hostile/daemon/plaguebearer/cradle
	skillset = /datum/skillset/creature/daemon/plaguebearer
	maxhealth = 150
	health = 150
	natural_weapon = /obj/item/natural_weapon/daemon
	dodgey = 15
	natural_armor = list(
		melee = ARMOR_MELEE_FLAK,
		bullet = ARMOR_BALLISTIC_FLAK + 2,
		laser = ARMOR_LASER_CARAPACE,
		energy = 35,
		bio = 100,
		rad = 100,
		bomb = 25,
		)
	speak_emote = list("intones")
	ai_holder = /datum/ai_holder/simple_animal/melee/daemon/flock

/mob/living/simple_animal/hostile/daemon/do_attack(atom/A, turf/T)
	// An order can change during the swing.
	if(isliving(A) && istype(ai_holder, /datum/ai_holder/simple_animal/melee/daemon/flock) && !client)
		if(stat || ai_holder.target != A || !ai_holder.can_pursue(A))
			return FALSE
	return ..()

/mob/living/simple_animal/hostile/daemon/hear_say(message, verb, datum/language/language, alt_name, italics, mob/speaker, speech_sound, sound_vol, introduced_as, identity)
	. = ..()
	var/datum/ai_holder/simple_animal/melee/daemon/flock/F = ai_holder
	if(istype(F) && isliving(speaker))
		F.voice_order(speaker, message)

/mob/living/simple_animal/hostile/daemon/examine(mob/user, distance)
	. = ..()
	var/mob/living/L = user
	if(!stat && istype(ai_holder, /datum/ai_holder/simple_animal/melee/daemon/flock) && istype(L) && L.sworn_to_nurgle())
		to_chat(user, SPAN_NOTICE("Point at yourself to lead it, an enemy to attack or a floor to guard. Say 'Follow me', 'Attack', 'Guard', 'Stay' or 'Release'. The cradle builder's orders take priority for ten seconds."))

/mob/living/proc/command_brood(atom/A)
	if(!sworn_to_nurgle() || (!isliving(A) && !isturf(A)))
		return
	for(var/mob/living/simple_animal/hostile/daemon/D in view(7, src))
		var/datum/ai_holder/simple_animal/melee/daemon/flock/F = D.ai_holder
		if(istype(F))
			F.order(src, A)

/datum/ai_holder/simple_animal/melee/daemon/flock
	idle_reactions = FALSE
	threaten = FALSE
	cooperative = FALSE
	max_home_distance = 0
	var/mob/living/ordered_target
	var/weakref/builder
	var/priority_until = 0

/datum/ai_holder/simple_animal/melee/daemon/flock/proc/in_command_range(mob/living/user)
	return istype(user) && user.sworn_to_nurgle() && user.mind.current == user && !user.incapacitated() && isturf(user.loc) && user.z == holder.z && get_dist(holder, user) <= 7 && can_see(holder, user, 7)

/datum/ai_holder/simple_animal/melee/daemon/flock/proc/voice_order(mob/living/user, message)
	if(!user.sworn_to_nurgle())
		return
	var/static/regex/punctuation = regex(@"[.!?]+$")
	switch(punctuation.Replace(lowertext(trimtext(message)), ""))
		if("follow", "follow me", "heel", "come", "to me")
			order(user, user)
		if("stay", "stay here", "hold", "hold position")
			order(user, "stay")
		if("guard here")
			order(user, holder.loc)
		if("guard", "stand guard", "defend")
			order(user, "guard")
		if("release", "stand down")
			order(user, "release")
		if("attack", "kill", "slay", "strike", "kill them", "attack them")
			order(user, "attack")

/datum/ai_holder/simple_animal/melee/daemon/flock/proc/order(mob/living/user, instruction)
	if(holder.stat || !isturf(holder.loc) || !in_command_range(user))
		return
	var/datum/mind/creator = builder?.resolve()
	if(world.time < priority_until && creator && creator != user.mind && in_command_range(creator.current))
		return
	if(instruction == "attack")
		var/mob/living/choice
		if(isliving(ordered_target) && can_attack(ordered_target))
			choice = ordered_target
		else
			for(var/mob/living/L in view(vision_range, holder))
				if(can_pursue(L, TRUE) && can_see_target(L) && (!choice || get_dist(holder, L) < get_dist(holder, choice)))
					choice = L
		instruction = choice
	if(instruction == "guard")
		instruction = returns_home && !stand_ground ? home_turf : holder.loc
	var/attack = isliving(instruction) && instruction != user
	if(attack)
		if(!can_pursue(instruction, TRUE) || !can_see_target(instruction))
			return
	else if(isturf(instruction))
		var/turf/post = instruction
		if(!istype(post, /turf/simulated/floor) || post.z != holder.z || get_dist(holder, post) > 7 || !can_see(holder, post, 7) || (post != holder.loc && is_blocked_turf(post)))
			return
	else if(instruction != user && instruction != "stay" && instruction != "release")
		return

	priority_until = creator == user.mind && instruction != "release" ? world.time + 10 SECONDS : 0
	if(holder.client)
		var/command = "stand down"
		if(attack)
			command = "attack [instruction]"
		else if(instruction == user)
			command = "follow"
		else if(isturf(instruction))
			command = instruction == holder.loc ? "guard this spot" : "guard the spot [get_dist(holder, instruction)] paces [dir2text(get_dir(holder, instruction))]"
		else if(instruction == "stay")
			command = "stay here"
		to_chat(holder, SPAN_NOTICE("[user] orders you to [command]."))
		return
	remove_target()
	if(attack)
		stand_ground = FALSE
		ordered_target = instruction
		give_target(instruction, TRUE)
		return

	lose_follow()
	stand_ground = instruction == "stay"
	returns_home = stand_ground || isturf(instruction)
	wander = instruction == "release"
	violent_breakthrough = wander
	destructive = wander
	home_turf = null
	if(instruction == user)
		set_follow(user)
	else if(returns_home)
		home_turf = stand_ground ? holder.loc : instruction
		if(holder.loc != home_turf)
			go_home()

/datum/ai_holder/simple_animal/melee/daemon/flock/can_pursue(atom/movable/candidate, direct = FALSE)
	if(!candidate || candidate == holder || candidate.z != holder.z || !..(candidate))
		return FALSE
	if(isliving(candidate))
		var/mob/living/L = candidate
		if(L.sworn_to_nurgle())
			return FALSE
	if(direct)
		return TRUE
	if(ordered_target)
		return candidate == ordered_target
	if(stand_ground)
		return holder.Adjacent(candidate)
	var/atom/post = returns_home ? home_turf : leader
	return !post || (post.z == holder.z && get_dist(post, candidate) <= 4 && get_dist(post, holder) <= 5)

/datum/ai_holder/simple_animal/melee/daemon/flock/react_to_attack(atom/movable/attacker)
	if(can_pursue(attacker))
		return ..()
	return FALSE

/datum/ai_holder/simple_animal/melee/daemon/flock/find_target(list/possible_targets, has_targets_list = FALSE)
	if(ordered_target)
		if(can_attack(ordered_target))
			return ordered_target
		remove_target()
	return ..()

/datum/ai_holder/simple_animal/melee/daemon/flock/remove_target()
	ordered_target = null
	return ..()

/datum/ai_holder/simple_animal/melee/daemon/flock/lose_target()
	if(ordered_target || leader || returns_home)
		remove_target()
		return TRUE
	return ..()

/datum/ai_holder/simple_animal/melee/daemon/flock/handle_stance_strategical()
	if(!wander && !returns_home)
		var/mob/living/L = leader
		if(!istype(L) || L.stat == DEAD || !L.sworn_to_nurgle() || L.z != holder.z)
			lose_follow()
			wander = TRUE
			violent_breakthrough = TRUE
			destructive = TRUE
	return ..()


