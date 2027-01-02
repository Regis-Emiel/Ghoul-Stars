// The maker chosen in character setup only changes the casing.
/singleton/prosthesis
	var/pattern = "civilian"
	var/sheet
	var/brute = 0.95
	var/burn = 0.95
	var/dex_penalty = 0.5
	var/arm_strength = 0
	var/leg_support = 0
	var/insulated = FALSE
	var/max_heat
	var/min_cold
	var/max_pressure
	var/traction = FALSE
	var/list/plating = list(melee = 3, bullet = 8, laser = 6, energy = 3, bio = 10, rad = 5, bomb = 3)

/singleton/prosthesis/forge
	pattern = "Foundry"
	sheet = 'icons/map_project/port/limb_forge.dmi'
	brute = 0.85
	burn = 0.75
	dex_penalty = 1
	arm_strength = 2
	leg_support = 6
	insulated = TRUE
	traction = TRUE
	plating = list(melee = ARMOR_MELEE_BASIC, bullet = 14, laser = 17, energy = 15, bio = 25, rad = 25, bomb = 12)

/singleton/prosthesis/medicae
	pattern = "Chirurgeon"
	sheet = 'icons/map_project/port/limb_medicae.dmi'
	dex_penalty = 0
	burn = 0.9
	plating = list(melee = 4, bullet = 10, laser = 12, energy = 8, bio = 60, rad = 15, bomb = 5)

/singleton/prosthesis/assassin
	pattern = "Stiletto"
	sheet = 'icons/map_project/port/limb_assassin.dmi'
	dex_penalty = 0
	arm_strength = 1
	brute = 0.85
	burn = 0.9
	plating = list(melee = ARMOR_MELEE_PRIMAL, bullet = 17, laser = 15, energy = 12, bio = 25, rad = 15, bomb = 8)

/singleton/prosthesis/bastion
	pattern = "Bastion"
	sheet = 'icons/map_project/port/limb_bastion.dmi'
	dex_penalty = 0.5
	arm_strength = 2
	leg_support = 8
	brute = 0.75
	burn = 0.85
	traction = TRUE
	plating = list(melee = ARMOR_MELEE_CARAPACE, bullet = 24, laser = 22, energy = 20, bio = 25, rad = 30, bomb = 35)

/singleton/prosthesis/mechanicus
	pattern = "Mechanicus"
	sheet = 'icons/map_project/port/limb_mechanicus.dmi'
	brute = 0.8
	burn = 0.8
	dex_penalty = 0
	arm_strength = 2
	leg_support = 8
	insulated = TRUE
	traction = TRUE
	plating = list(melee = ARMOR_MELEE_FLAK-1, bullet = 21, laser = 21, energy = 10, bio = ARMOR_BIO_THIRTY+5, rad = ARMOR_RAD_THIRTY+55, bomb = 20)

/singleton/prosthesis/mechanicus/skitarii
	max_heat = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE + 1000
	min_cold = HELMET_MIN_COLD_PROTECTION_TEMPERATURE
	max_pressure = LIGHT_RIG_MAX_PRESSURE
	pattern = "Skitarii"
	plating = list(melee = ARMOR_MELEE_FLAK-1, bullet = ARMOR_BALLISTIC_FLAK-1, laser = ARMOR_LASER_FLAK-1, energy = ARMOR_ENERGY_TEN, bio = ARMOR_BIO_THIRTY+5, rad = ARMOR_RAD_THIRTY+55, bomb = ARMOR_BOMB_TEN+10)

/obj/item/organ/external
	var/singleton/prosthesis/prosthesis

/obj/item/organ/external/proc/fit_prosthesis(path = /singleton/prosthesis)
	if(!BP_IS_ROBOTIC(src) || !(body_part & (FULL_ARMS | FULL_LEGS)) || is_stump())
		return
	var/singleton/prosthesis/P = GET_SINGLETON(path)
	if(!P || P == prosthesis)
		return
	max_pressure_protection = P.max_pressure
	min_pressure_protection = P.max_pressure ? 0 : null
	prosthesis = P
	armor = P.plating.Copy()
	if(istype(P, /singleton/prosthesis/mechanicus) && (body_part & HANDS))
		armor = list(melee = ARMOR_MELEE_FLAK-2, bullet = 21, laser = 21, energy = 20, bio = ARMOR_BIO_THIRTY+15, rad = ARMOR_RAD_THIRTY+35, bomb = 15)
	set_extension(src, /datum/extension/armor, armor)
	unacidable = istype(P, /singleton/prosthesis/mechanicus)
	siemens_coefficient = P.insulated && (body_part & HANDS) ? 0 : 0.7
	permeability_coefficient = P.insulated || istype(P, /singleton/prosthesis/medicae) ? 0.05 : 0.5
	if(P.sheet)
		force_icon = P.sheet
		SetName("[P.pattern] [initial(name)]")
		update_icon(1)
	owner?.refresh_prosthetic_modifiers()

/obj/item/organ/external/proc/clear_prosthesis()
	if(!prosthesis)
		return
	max_pressure_protection = initial(max_pressure_protection)
	min_pressure_protection = initial(min_pressure_protection)
	prosthesis = null
	remove_extension(src, /datum/extension/armor)
	armor = initial(armor)
	unacidable = initial(unacidable)
	siemens_coefficient = initial(siemens_coefficient)
	permeability_coefficient = initial(permeability_coefficient)
	force_icon = initial(force_icon)
	SetName(initial(name))
	owner?.refresh_prosthetic_modifiers()

/mob/living/carbon/human/proc/refresh_prosthetic_modifiers()
	if(QDELETED(src))
		return
	// One penalty per side, even when the distal segment was fitted separately.
	var/static/list/pairs = list(BP_L_ARM = BP_L_HAND, BP_R_ARM = BP_R_HAND, BP_L_LEG = BP_L_FOOT, BP_R_LEG = BP_R_FOOT)
	var/penalty = 0
	var/strength = 0
	var/support = 0
	for(var/tag in pairs)
		var/obj/item/organ/external/upper = organs_by_name?[tag]
		var/obj/item/organ/external/lower = organs_by_name?[pairs[tag]]
		penalty += max(upper?.prosthesis?.dex_penalty || 0, lower?.prosthesis?.dex_penalty || 0)
		// The actuator sits above the wrist or ankle.
		if(upper?.prosthesis)
			if(tag == BP_L_ARM || tag == BP_R_ARM)
				strength += upper.prosthesis.arm_strength
			else
				support += upper.prosthesis.leg_support
	var/list/effects = list()
	if(penalty || strength)
		effects["attributes"] = list(SKILL_DEXTERITY = -penalty, SKILL_STRENGTH = strength)
	if(support)
		effects["load"] = 1 - support / 100
	set_physiology_modifiers("prostheses", effects)

/mob/living/carbon/human/proc/fit_mechanicus_extremities()
	for(var/tag in list(BP_L_HAND, BP_R_HAND, BP_L_FOOT, BP_R_FOOT))
		var/obj/item/organ/external/limb = get_organ(tag)
		if(!limb || limb.is_stump())
			continue
		limb.robotize(keep_organs = TRUE)
		limb.fit_prosthesis(/singleton/prosthesis/mechanicus)

/mob/living/carbon/human/proc/has_mechanicus_limb(tag)
	var/obj/item/organ/external/limb = organs_by_name?[tag]
	if(!limb?.prosthesis || !BP_IS_ROBOTIC(limb) || limb.is_stump())
		return FALSE
	if(limb.body_part & HANDS)
		return limb.prosthesis.insulated
	if(limb.body_part & FEET)
		return limb.prosthesis.traction
	return istype(limb.prosthesis, /singleton/prosthesis/mechanicus)

/mob/living/carbon/human/proc/has_mechanicus_grip()
	return has_mechanicus_limb(BP_L_FOOT) && has_mechanicus_limb(BP_R_FOOT)

/obj/item/organ/internal/augment/armor
	armor_repair_type = /singleton/armor_repair/metal
	name = "subdermal armour"
	augment_slots = AUGMENT_ARMOR
	icon_state = "armor-chest"
	desc = "A flexible composite mesh designed to prevent tearing and puncturing of underlying tissue."
	augment_flags = AUGMENT_MECHANICAL | AUGMENT_BIOLOGICAL | AUGMENT_SCANNABLE | AUGMENT_INSPECTABLE
	var/brute_mult = 0.8
	var/burn_mult = 1

/obj/item/organ/internal/augment/armor/skin
	name = "Mechanicus iron flesh"
	var/plating_icon = 'icons/map_project/port/iron_flesh.dmi'
	desc = "Articulated plates of sanctified steel replace the skin. Fine metallic fibres carry sensation from the plates to the remaining nerves. The seals hold in vacuum but supply no air."
	organ_tag = BP_CHEST + "_aug_armor"
	install_time = 90 SECONDS
	min_pressure_protection = 0
	max_pressure_protection = LIGHT_RIG_MAX_PRESSURE
	min_cold_protection_temperature = ARMOR_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = ARMOR_MAX_HEAT_PROTECTION_TEMPERATURE + 600
	brute_mult = 0.7 / 0.75
	burn_mult = 0.7 / 0.75
	armor = list(
		melee = ARMOR_MELEE_FLAK,
		bullet = ARMOR_BALLISTIC_BASIC,
		laser = ARMOR_LASER_CARAPACE - 1,
		energy = ARMOR_ENERGY_TEN + 30,
		rad = 100,
		bio = 100,
		bomb = ARMOR_BOMB_TEN + 20
	)

/obj/item/organ/internal/augment/armor/skin/skitarii
	name = "Skitarii iron flesh"
	desc = "Articulated steel plates replace the skin. Flexible seals cover the joints of the limbs."

/obj/item/organ/internal/augment/armor/skin/explorator
	name = "Explorator iron flesh"
	plating_icon = 'icons/map_project/port/iron_flesh_reinforced.dmi'
	desc = "Heavy plates of polished steel replace the skin of a Magos Explorator. Overlapping scales slide across the joints, keeping the body sealed against the void."
	brute_mult = 0.65 / 0.75
	burn_mult = 0.65 / 0.75
	armor = list(
		melee = ARMOR_MELEE_CARAPACE,
		bullet = ARMOR_BALLISTIC_FLAK + 1,
		laser = ARMOR_LASER_CARAPACE + 1,
		energy = ARMOR_ENERGY_TEN + 40,
		rad = 100,
		bio = 100,
		bomb = ARMOR_BOMB_TEN + 35
	)

/obj/item/organ/internal/augment/armor/skin/heretek
	parent_type = /obj/item/organ/internal/augment/armor/skin/explorator
	name = "heretek iron flesh"
	desc = "Mismatched plates of salvaged steel replace the skin. A mirror finish and reinforced seams protect against las fire and blasts. The maker's marks have been filed away."

/obj/item/organ/internal/augment/armor/skin/artificer
	name = "artificer iron flesh"
	desc = "Interlocking adamantium scales cover a fine mesh of gold nerve contacts. Fitting the mesh requires deep incisions across the chest."
	plating_icon = 'icons/map_project/port/iron_flesh_artificer.dmi'
	install_time = 2 MINUTES
	brute_mult = 0.65 / 0.75
	burn_mult = 0.65 / 0.75
	armor = list(
		melee = ARMOR_MELEE_CARAPACE + 1,
		bullet = ARMOR_BALLISTIC_CARAPACE + 1,
		laser = ARMOR_LASER_CARAPACE + 3,
		energy = ARMOR_ENERGY_STRONG,
		rad = 100,
		bio = 100,
		bomb = ARMOR_BOMB_THIRTY + 10
	)

/obj/item/organ/internal/augment/armor/skin/artificer/graft_damage()
	return 50

/obj/item/organ/internal/augment/spine
	armor_repair_type = /singleton/armor_repair/metal
	name = "vitae supplacement spine"
	desc = "An armoured spinal replacement housing blood filters, nutrient recyclers and balance servos calibrated for low gravity."
	icon_state = "skeletal_bracing"
	organ_tag = BP_CHEST + "_aug_spine"
	augment_slots = AUGMENT_SPINE
	install_time = 60 SECONDS
	// The bracing replaces the old robe insert when coupled to iron flesh.
	var/torso_bonus = 2
	var/energy_bonus = 8
	var/toxin_mult = 0.7 / 0.8
	var/radiation_mult = 0.4 / 0.6
	var/hunger_mult = 0.5

/obj/item/organ/internal/augment/spine/explorator
	name = "Explorator vitae supplacement spine"
	desc = "A reinforced spine with redundant filters and a closed nutrient circuit for prolonged expeditions."
	torso_bonus = 3
	energy_bonus = 10
	toxin_mult = 0.55 / 0.8
	radiation_mult = 0.3 / 0.6
	hunger_mult = 0.35

/obj/item/organ/internal/augment/spine/biologis
	name = "Biologis vitae supplacement spine"
	desc = "Cultured filtration tissue lines the vertebral housings. A bank of tiny pumps circulates recovered nutrients."
	toxin_mult = 0.45 / 0.8
	radiation_mult = 0.3 / 0.6
	hunger_mult = 0.3

/obj/item/organ/internal/augment/spine/heretek
	name = "heretek vitae supplacement spine"
	desc = "A salvaged spinal column with balance servos and nutrient recyclers. Mismatched blood filters sit in hand-welded housings."

/obj/item/organ/internal/augment/armor/skin/onInstall()
	..()
	owner.refresh_iron_flesh()

/obj/item/organ/internal/augment/armor/skin/removed(mob/living/user, drop_organ = TRUE)
	var/mob/living/carbon/human/previous = owner
	. = ..()
	if(!QDELETED(previous))
		previous.refresh_iron_flesh()

/obj/item/organ/internal/augment/armor/skin/Destroy()
	var/mob/living/carbon/human/previous = owner
	. = ..()
	if(!QDELETED(previous))
		previous.refresh_iron_flesh()

/mob/living/carbon/human/proc/refresh_iron_flesh()
	update_inv_w_uniform(FALSE)
	update_skin()

// Damaged plating stays visible until the graft is removed.
/mob/living/carbon/human/proc/get_iron_flesh(include_damaged = FALSE)
	var/obj/item/organ/internal/augment/armor/skin/S = internal_organs_by_name?[BP_CHEST + "_aug_armor"]
	if(istype(S) && (include_damaged || S.is_usable()))
		return S

/mob/living/carbon/human/proc/get_vitae_spine()
	var/obj/item/organ/internal/augment/spine/S = internal_organs_by_name?[BP_CHEST + "_aug_spine"]
	if(istype(S) && S.is_usable())
		return S

/obj/item/organ/internal/augment/mechadendrites
	dice_controlled = TRUE
	var/standby = FALSE
	name = "mechadendrite array"
	action_button_name = "Select mechadendrite"
	desc = "A dorsal mount for articulated manipulators. The servos steady held items and support heavy loads, but the array slows its bearer."
	icon = 'icons/map_project/port/mechadendrites.dmi'
	icon_state = "array"
	organ_tag = BP_CHEST + "_aug_mechadendrites"
	augment_slots = AUGMENT_MECHADENDRITES
	install_time = 60 SECONDS
	var/assisting

/obj/item/organ/internal/augment/mechadendrites/onInstall()
	..()
	update_assistance()
	owner.hud_used?.show_mech_hand(FALSE)
	owner.update_inv_wear_suit()

/obj/item/organ/internal/augment/mechadendrites/Process()
	..()
	if(owner && assisting != servos_online())
		update_assistance()

/obj/item/organ/internal/augment/mechadendrites/proc/servos_online()
	var/obj/item/organ/internal/augment/active/dice/D = owner.get_dice()
	return is_usable() && (!D || (!standby && !D.offline()))

/obj/item/organ/internal/augment/mechadendrites/proc/update_assistance()
	assisting = servos_online()
	var/mob/living/carbon/human/H = owner
	if(istype(H) && H.mech_selected && !assisting)
		H.swap_hand()
	var/list/modifiers = list("movement" = 1.2, "minimum_step_delay" = 3)
	if(assisting)
		modifiers["load"] = 0.8
		modifiers["wield_delay"] = 0.9
	owner.set_physiology_modifiers(organ_tag, modifiers)

/obj/item/organ/internal/augment/mechadendrites/removed(mob/living/user, drop_organ = TRUE)
	var/mob/living/carbon/human/previous = owner
	if(!QDELETED(previous))
		previous.release_mech_hand()
		previous.hud_used?.hide_mech_hand()
	. = ..()
	if(!QDELETED(previous))
		previous.set_physiology_modifiers(organ_tag, null)
		previous.update_inv_wear_suit()

/obj/item/organ/internal/augment/mechadendrites/Destroy()
	var/mob/living/carbon/human/previous = owner
	if(!QDELETED(previous))
		previous.release_mech_hand()
		previous.hud_used?.hide_mech_hand()
	. = ..()
	if(!QDELETED(previous))
		previous.set_physiology_modifiers(organ_tag, null)
		previous.update_inv_wear_suit()

/mob/living/carbon/human/proc/install_priest_augments(skin_type, spine_type, has_mechadendrites = FALSE)
	install_dice()
	var/obj/item/organ/external/chest = get_organ(BP_CHEST)
	if(!chest)
		return
	var/list/implants = list(skin_type, spine_type)
	if(has_mechadendrites)
		implants += /obj/item/organ/internal/augment/mechadendrites
	for(var/obj/item/organ/internal/augment/path as anything in implants)
		if(!internal_organs_by_name[initial(path.organ_tag)])
			var/obj/item/organ/internal/augment/A = new path(src)
			A.replaced(src, chest, TRUE)

/obj/item/organ/internal/augment/mechadendrites/attack_self(mob/user)
	if(..() && ishuman(user))
		var/mob/living/carbon/human/H = user
		H.toggle_mech_hand()

/obj/item/organ/internal/augment/mechadendrites/refresh_action_button()
	. = ..()
	var/mob/living/carbon/human/H = owner
	if(!action || !istype(H))
		return
	action.button_overlay_icon = icon
	action.button_icon_state = icon_state
	action.name = H.mech_selected ? "Return to hands" : initial(action_button_name)
	if(action.button)
		action.button.SetName(action.name)
		action.button.UpdateIcon()
