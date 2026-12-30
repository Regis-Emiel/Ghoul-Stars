/obj/item/device/autochisel
	name = "auto-chisel"
	desc = "A silver Mechanicus auto-chisel. Hold holy oils in the other hand and use it on a protolathe blank on a table."
	icon = 'icons/map_project/port/auto_chisel.dmi'
	icon_state = "auto_chisel"
	w_class = ITEM_SIZE_SMALL
	slot_flags = SLOT_BELT
	origin_tech = list(TECH_ENGINEERING = 3, TECH_POWER = 2)

/obj/item/device/holyoils
	name = "holy oils"
	desc = "A stoppered flask with a metering wick for anointing the work of an auto-chisel."
	icon = 'icons/map_project/port/holy_oils.dmi'
	icon_state = "holyoils"
	w_class = ITEM_SIZE_SMALL
	slot_flags = SLOT_BELT
	origin_tech = list(TECH_MATERIAL = 1)

/obj/item/storage/box/finishing_kit
	name = "Mechanicus finishing kit"
	desc = "An auto-chisel and holy oils for finishing protolathe blanks."
	startswith = list(/obj/item/device/autochisel = 1, /obj/item/device/holyoils = 1)

/datum/design
	// Explicit ratings take precedence over research requirements.
	var/difficult_print = FALSE
	var/finish_difficulty = 0
	// Keep bench work independent of the level needed to unlock a pattern.
	var/finish_tier
	var/finish_skill = SKILL_CONSTRUCTION
	var/finish_passes = 1
	var/finish_time = 30 SECONDS

/datum/design/item/AssembleDesignInfo()
	..()
	if(!(build_type & PROTOLATHE) || !build_path)
		return
	if(istype(src, /datum/design/item/weapon/ammunition) || istype(src, /datum/design/item/imperial/plate) || istype(src, /datum/design/item/imperial/armour) || ispath(build_path, /obj/item/gun) || ispath(build_path, /obj/item/clothing/suit/armor) || ispath(build_path, /obj/item/clothing/head/helmet))
		difficult_print = TRUE
	if(!finish_difficulty)
		var/tier = finish_tier
		if(!tier)
			for(var/tech in req_tech)
				tier = max(tier, req_tech[tech])
		if(istype(src, /datum/design/item/imperial/plate) || istype(src, /datum/design/item/imperial/armour))
			if(tier < 3)
				return
		else
			if(tier < 4 && !ispath(build_path, /obj/item/gun))
				return
			finish_skill = SKILL_DEVICES
		finish_difficulty = clamp(tier * 10 - 10, 20, 70)

	if(finish_difficulty >= 75)
		finish_passes = finish_difficulty >= 80 ? 6 : 5
		finish_time = 90 SECONDS
	else if(finish_difficulty >= 50)
		finish_passes = finish_difficulty >= 70 ? 3 : 2
		finish_time = 60 SECONDS
	else if(finish_difficulty >= 40)
		finish_time = 45 SECONDS

/datum/design/proc/finishing_info()
	var/singleton/hierarchy/skill/skill = finish_skill
	return "[initial(skill.name)], [finish_passes] x [finish_time / (1 SECOND)]s, failure per pass [finish_failure(SKILL_EXPERIENCED)]% at Experienced or [finish_failure(SKILL_MASTER)]% at Master"

/datum/design/proc/finish_failure(skill_level)
	if(skill_level < SKILL_EXPERIENCED)
		return 100
	// Several passes share three strikes. Keep the hardest patterns possible at Experienced.
	if(skill_level < SKILL_MASTER)
		var/experienced = min(60, finish_difficulty)
		var/master = max(5, finish_difficulty - 45)
		return round(experienced + (master - experienced) * (skill_level - SKILL_EXPERIENCED), 1)
	return round(max(5, finish_difficulty - 45 - 5 * (skill_level - SKILL_MASTER)), 1)

/datum/design/proc/finished_quality(skill, slips, roll)
	// Only a natural roll on a flawless blank can yield a Relic.
	if(skill >= SKILL_LEGEND && !slips && roll > 95)
		return QUALITY_RELIC
	roll -= 10 * slips
	if(skill >= SKILL_LEGEND)
		return roll > 50 ? QUALITY_MASTERWORK : (roll > 10 ? QUALITY_GOOD : QUALITY_AVERAGE)
	if(skill >= SKILL_MASTER)
		return roll > 75 ? QUALITY_MASTERWORK : (roll > 20 ? QUALITY_GOOD : QUALITY_AVERAGE)
	return roll > 65 ? QUALITY_GOOD : (roll > 10 ? QUALITY_AVERAGE : QUALITY_POOR)

/datum/design/proc/print_time()
	return time * (difficult_print ? 2 : 1)

/datum/design/proc/print_pattern(atom/destination, fabricator, efficiency)
	if(!protolathe_pattern())
		return
	if(finish_difficulty)
		return new /obj/item/lathe_blank(destination, src, efficiency)
	return finish_product(destination, fabricator, efficiency)

/datum/design/item/Fabricate(newloc, fabricator)
	if((build_type & PROTOLATHE) && (ispath(build_path, /obj/item/ammo_magazine) || ispath(build_path, /obj/item/gun/projectile)))
		return new build_path(newloc, TRUE)
	return ..()

/datum/design/proc/finish_product(atom/destination, fabricator, efficiency, finishing_skill, slips = 0, grade_roll)
	var/obj/product = Fabricate(destination, fabricator)
	var/obj/item/finished = product
	if(finishing_skill && istype(finished) && finished.quality_profile && isnull(initial(finished.quality)))
		finished.quality = finished_quality(finishing_skill, slips, grade_roll || skill_percentile())
	if(istype(product, /obj/item/ammo_magazine/handful))
		var/obj/item/ammo_magazine/handful/stack = product
		for(var/obj/item/ammo_casing/C in stack.stored_ammo)
			if(!length(C.matter))
				continue
			C.matter = C.matter.Copy()
			for(var/key in C.matter)
				C.matter[key] = min(C.matter[key], floor(materials[key] * efficiency / length(stack.stored_ammo)))
	else if(istype(product, /obj/item/ammo_magazine))
		// Empty housings cannot yield more steel than the press spent.
		var/obj/item/ammo_magazine/magazine = product
		magazine.matter = list(MATERIAL_STEEL = materials[MATERIAL_STEEL])
		magazine.sales_price = round(magazine.sales_price / 4)
	// Keep the original lathe's recycling yield even when finished elsewhere.
	if(efficiency != 1 && length(product?.matter))
		for(var/material in product.matter)
			product.matter[material] *= efficiency
	return product

/obj/item/lathe_blank
	name = "unfinished protolathe blank"
	desc = "Machining marks cross a solid slab. The pattern is still visible beneath the sprues."
	icon = 'icons/map_project/port/lathe_blanks.dmi'
	icon_state = "frame"
	w_class = ITEM_SIZE_LARGE
	matter = null
	var/datum/design/pattern
	var/efficiency
	var/passes = 0
	var/failures = 0
	var/working = FALSE

/obj/item/lathe_blank/Initialize(mapload, datum/design/design, original_efficiency)
	. = ..()
	if(!design?.finish_difficulty || !design.build_path)
		return INITIALIZE_HINT_QDEL
	pattern = design
	efficiency = original_efficiency
	name = "unfinished [pattern.item_name]"
	var/obj/item/product = pattern.build_path
	w_class = initial(product.w_class)
	if(ispath(product, /obj/item/clothing))
		icon_state = "plate"
	else if(ispath(product, /obj/item/organ) || ispath(product, /obj/item/cell))
		icon_state = "core"

/obj/item/lathe_blank/examine(mob/user, distance, is_adjacent)
	. = ..()
	to_chat(user, SPAN_NOTICE("Tech-Priest finishing requires [pattern.finishing_info()]. Passes complete: [passes]/[pattern.finish_passes]. Failed attempts: [failures]/3. Place on a table and use an auto-chisel with holy oils in your other hand."))
	var/obj/item/product = pattern.build_path
	if(initial(product.quality_profile) && isnull(initial(product.quality)))
		to_chat(user, SPAN_NOTICE("Skill on the last pass sets the highest grade. Experienced hands can reach Good, a Master can reach Masterwork and a Legend can reach Relic. [failures ? "The chisel has slipped. This blank can no longer yield a Relic." : "Each slip lowers the chance of fine work."]"))

/obj/item/lathe_blank/proc/ready(mob/living/user, obj/item/chisel, obj/item/oils)
	if(QDELETED(chisel) || QDELETED(oils))
		return FALSE
	return isturf(loc) && (locate(/obj/structure/table) in loc) && user.Adjacent(src) && user.get_active_hand() == chisel && user.get_inactive_hand() == oils

/obj/item/lathe_blank/use_tool(obj/item/tool, mob/living/user, list/click_params)
	if(!istype(tool, /obj/item/device/autochisel) && !istype(tool, /obj/item/device/holyoils))
		return ..()
	var/mob/living/carbon/human/priest = user
	if(!istype(priest) || !istype(priest.species, /datum/species/human/techpriest))
		to_chat(user, SPAN_WARNING("Only a Tech-Priest can finish this pattern."))
		return TRUE
	if(working)
		to_chat(user, SPAN_WARNING("Someone is already working on \the [src]."))
		return TRUE
	var/obj/item/oils = user.get_inactive_hand()
	if(!istype(tool, /obj/item/device/autochisel) || !istype(oils, /obj/item/device/holyoils) || !ready(user, tool, oils))
		to_chat(user, SPAN_NOTICE("Set the blank on a table. Use the auto-chisel with holy oils in your other hand."))
		return TRUE
	var/skill = user.get_scaled_skill(pattern.finish_skill)
	if(!user.skill_check(pattern.finish_skill, SKILL_EXPERIENCED))
		to_chat(user, SPAN_WARNING("You need at least Experienced skill. This pattern requires [pattern.finishing_info()]."))
		return TRUE
	working = TRUE
	var/turf/bench = loc
	user.visible_message(SPAN_NOTICE("\The [user] anoints \the [src] and starts the auto-chisel."), SPAN_NOTICE("You begin pass [passes + 1] of [pattern.finish_passes] on \the [src]. Risk of failure: [pattern.finish_failure(skill)]%."))
	var/completed = do_after(user, pattern.finish_time, src, DO_PUBLIC_UNIQUE)
	if(QDELETED(src))
		return TRUE
	working = FALSE
	if(!completed || loc != bench || !ready(user, tool, oils) || !istype(priest.species, /datum/species/human/techpriest))
		return TRUE
	skill = user.get_scaled_skill(pattern.finish_skill)
	if(!user.skill_check(pattern.finish_skill, SKILL_EXPERIENCED))
		return TRUE
	if(skill_percentile() <= pattern.finish_failure(skill))
		failures++
		if(failures < 3)
			to_chat(user, SPAN_WARNING("The chisel slips. Repeat this pass. [3 - failures] more failure\s will ruin the blank."))
			return TRUE
		visible_message(SPAN_WARNING("\The [src] fractures beyond repair."))
	else
		passes++
		if(passes < pattern.finish_passes)
			to_chat(user, SPAN_NOTICE("Pass [passes] of [pattern.finish_passes] complete. Anoint and chisel \the [src] again."))
			return TRUE
		var/obj/product = pattern.finish_product(bench, null, efficiency, skill, failures)
		visible_message(SPAN_NOTICE("\The [user] finishes \the [product]."))
	qdel(src)
	return TRUE
