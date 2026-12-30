/obj/item
	var/Legendary_Item = FALSE
	var/weapon_inlay

// Handling weight is independent of inventory size.
/obj/item/proc/handling_weight_multiplier()
	return weapon_inlay == MATERIAL_ADAMANTIUM ? 0.8 : 1

/obj/item/melee/energy
	Legendary_Item = TRUE

/obj/item/melee/energy/powersword/blackstone
	name = "noctilith power sword"
	default_quality = QUALITY_MASTERWORK
	desc = "A dark seam runs the length of this blade. Its smaller power field leaves room for a blackstone core that disrupts the Warp within two tiles while held."
	weapon_inlay = MATERIAL_BLACKSTONE
	force = 32
	active_force = 37
	armor_penetration = 8
	base_parry_chance = 25
	held_evasion = 3

/obj/item/material
	var/accepts_inlay = FALSE
	var/pending_inlay
	var/welding_inlay = FALSE

/obj/item/material/hatchet/accepts_inlay = TRUE
/obj/item/material/twohanded/ravenor/accepts_inlay = TRUE
/obj/item/material/hatchet/machete/deluxe/Legendary_Item = TRUE
/obj/item/material/twohanded/ravenor/sword/cutro/adamantine/Legendary_Item = TRUE
/obj/item/material/twohanded/ravenor/sword/broadsword/adamantine/Legendary_Item = TRUE
/obj/item/material/twohanded/ravenor/sword/chopper/heavy/adamantine/Legendary_Item = TRUE
/obj/item/material/twohanded/ravenor/sword/commisword/Legendary_Item = TRUE
/obj/item/material/twohanded/ravenor/sword/commisword/sabre/Legendary_Item = FALSE
/obj/item/material/twohanded/ravenor/sword/demon/Legendary_Item = TRUE
/obj/item/material/twohanded/ravenor/axe/spear/adamantine/Legendary_Item = TRUE
/obj/item/material/twohanded/ravenor/axe/spear/fuscina/Legendary_Item = TRUE
/obj/item/material/twohanded/ravenor/axe/saintie/adamantine/Legendary_Item = TRUE
/obj/item/material/twohanded/ravenor/axe/bardiche/adamantine/Legendary_Item = TRUE
/obj/item/material/twohanded/ravenor/axe/thunderhammer/Legendary_Item = TRUE
/obj/item/material/twohanded/ravenor/powermaul/Legendary_Item = TRUE
/obj/item/material/twohanded/ravenor/chainsword/relic/Legendary_Item = TRUE
/obj/item/material/twohanded/ravenor/chainsword/astartes/Legendary_Item = TRUE
/obj/item/material/twohanded/ravenor/lashoftorment/Legendary_Item = TRUE

/obj/item/material/examine(mob/user, distance, is_adjacent)
	. = ..()
	if(!accepts_inlay || Legendary_Item)
		return
	if(pending_inlay)
		to_chat(user, SPAN_NOTICE("A loose [pending_inlay] inlay is fitted. Click with an empty hand to remove it or weld to seal it."))
	else if(weapon_inlay)
		to_chat(user, SPAN_NOTICE("A [weapon_inlay] inlay is permanently sealed into \the [src]."))
	else if(user.skill_check(SKILL_CONSTRUCTION, SKILL_EXPERIENCED))
		to_chat(user, SPAN_NOTICE("You could fit a single adamantium or blackstone inlay."))

/obj/item/material/proc/can_fit_inlay(mob/user)
	return accepts_inlay && !Legendary_Item && !weapon_inlay && !welding_inlay && !QDELETED(src) && user.Adjacent(src) && (isturf(loc) || user.get_inactive_hand() == src)

/obj/item/material/proc/remove_inlay(mob/user)
	var/material/M = SSmaterials.get_material_by_name(pending_inlay)
	pending_inlay = null
	M.place_sheet(get_turf(src), 1)
	to_chat(user, SPAN_NOTICE("You release the loose [M.display_name] from \the [src]."))

/obj/item/material/attack_hand(mob/user)
	if(pending_inlay && !user.get_active_hand() && can_fit_inlay(user))
		remove_inlay(user)
		return TRUE
	return ..()

/obj/item/material/use_tool(obj/item/tool, mob/living/user, list/click_params)
	if(!accepts_inlay)
		return ..()
	if(istype(tool, /obj/item/stack/material))
		var/obj/item/stack/material/sheet = tool
		var/metal = sheet.material?.name
		if(metal != MATERIAL_ADAMANTIUM && metal != MATERIAL_BLACKSTONE)
			return ..()
		if(!can_fit_inlay(user))
			to_chat(user, SPAN_WARNING("You cannot fit an inlay to \the [src]."))
			return TRUE
		if(pending_inlay)
			remove_inlay(user)
			return TRUE
		if(!user.skill_check(SKILL_CONSTRUCTION, SKILL_EXPERIENCED))
			to_chat(user, SPAN_WARNING("You need Experienced Fabrication to fit an inlay."))
			return TRUE
		if(alert(user, "Bind one unit of [metal] to [src]? You can remove it until welded. A failed weld destroys the inlay.", "Fit inlay", "Bind", "Cancel") != "Bind")
			return TRUE
		if(!can_fit_inlay(user) || pending_inlay || QDELETED(sheet) || user.get_active_hand() != sheet || sheet.material?.name != metal || user.incapacitated() || !user.skill_check(SKILL_CONSTRUCTION, SKILL_EXPERIENCED))
			return TRUE
		if(sheet.use(1))
			pending_inlay = metal
			to_chat(user, SPAN_NOTICE("You fit the [metal]. Weld to seal it or click with an empty hand to remove it."))
		return TRUE
	if(!pending_inlay || !istype(tool, /obj/item/weldingtool))
		return ..()
	var/obj/item/weldingtool/welder = tool
	if(!can_fit_inlay(user) || !welder.can_use(1, user))
		return TRUE
	if(!user.skill_check(SKILL_CONSTRUCTION, SKILL_EXPERIENCED))
		to_chat(user, SPAN_WARNING("You need Experienced Fabrication to seal this inlay."))
		return TRUE
	welding_inlay = TRUE
	var/atom/start = loc
	var/completed = do_after(user, 30 SECONDS, src, DO_PUBLIC_UNIQUE)
	if(QDELETED(src))
		return TRUE
	welding_inlay = FALSE
	if(!completed || !pending_inlay || loc != start || !can_fit_inlay(user) || QDELETED(welder) || user.get_active_hand() != welder)
		return TRUE
	if(!user.skill_check(SKILL_CONSTRUCTION, SKILL_EXPERIENCED) || !welder.remove_fuel(1, user))
		return TRUE
	var/progress = CLAMP01(user.get_scaled_skill(SKILL_CONSTRUCTION) - SKILL_EXPERIENCED)
	if(skill_percentile() <= round(50 - 35 * progress, 1))
		to_chat(user, SPAN_WARNING("The [pending_inlay] inlay cracks and is lost. The weapon is intact."))
		pending_inlay = null
		return TRUE
	seal_inlay()
	to_chat(user, SPAN_NOTICE("You permanently seal the [weapon_inlay] inlay into \the [src]."))
	return TRUE

/obj/item/material/proc/seal_inlay()
	if(!accepts_inlay || Legendary_Item || weapon_inlay || !pending_inlay)
		return
	weapon_inlay = pending_inlay
	if(weapon_inlay == MATERIAL_BLACKSTONE && ishuman(loc))
		var/mob/living/carbon/human/holder = loc
		holder.refresh_warp_interference()
	pending_inlay = null
	if(weapon_inlay == MATERIAL_ADAMANTIUM)
		armor_penetration++
		held_evasion += abs(held_evasion) / 5
		base_parry_chance += base_parry_chance / 5
		if(istype(src, /obj/item/material/twohanded))
			var/obj/item/material/twohanded/weapon = src
			weapon.wielded_parry_bonus += weapon.wielded_parry_bonus / 5
