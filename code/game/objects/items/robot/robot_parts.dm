/obj/item/robot_parts
	name = "robot parts"
	icon = 'icons/obj/robot_parts.dmi'
	item_state = "buildpipe"
	icon_state = "blank"
	obj_flags = OBJ_FLAG_CONDUCTIBLE
	slot_flags = SLOT_BELT
	var/list/part = null // Order of args is important for installing robolimbs.
	var/sabotaged = 0 //Emagging limbs can have repercussions when installed as prosthetics.
	var/model_info
	var/bp_tag = null // What part is this?
	dir = SOUTH

/obj/item/robot_parts/examine(mob/user)
	. = ..()
	if(. && (bp_tag in list(BP_L_ARM, BP_R_ARM, BP_L_LEG, BP_R_LEG)))
		var/obj/item/robot_parts/augmetic/kit = src
		var/singleton/prosthesis/P = GET_SINGLETON(istype(kit) ? kit.pattern : /singleton/prosthesis)
		if(P.dex_penalty)
			to_chat(user, SPAN_NOTICE("Fitting this limb reduces Dexterity by [P.dex_penalty]."))
		else
			to_chat(user, SPAN_NOTICE("Fitting this limb leaves Dexterity unchanged."))
		if(bp_tag == BP_L_ARM || bp_tag == BP_R_ARM)
			if(P.arm_strength)
				to_chat(user, SPAN_NOTICE("The arm increases Strength by [P.arm_strength]."))
		else if(P.leg_support)
			to_chat(user, SPAN_NOTICE("The leg reduces the slowdown from carried equipment by [P.leg_support]%."))

/obj/item/robot_parts/set_dir()
	return

/obj/item/robot_parts/New(newloc, model)
	..(newloc)
	if(model_info && model)
		model_info = model
		var/datum/robolimb/R = all_robolimbs[model]
		if(R)
			SetName("[R.company] [initial(name)]")
			desc = "[R.desc]"
			if(icon_state in icon_states(R.icon))
				icon = R.icon
	else
		SetDefaultName()

/obj/item/robot_parts/proc/SetDefaultName()
	SetName("robot [initial(name)]")

/obj/item/robot_parts/proc/can_install(mob/user)
	return TRUE

/obj/item/robot_parts/augmetic
	abstract_type = /obj/item/robot_parts/augmetic
	icon = 'icons/map_project/port/augmetic_parts.dmi'
	var/pattern
	var/obj/item/organ/internal/augment/module_type

/obj/item/robot_parts/augmetic/SetDefaultName()
	return

/obj/item/robot_parts/augmetic/proc/fits_patient(mob/living/user, mob/living/carbon/human/target, zone)
	if(zone != bp_tag || !length(part))
		return FALSE
	for(var/tag in part)
		if(!target.species.has_limbs[tag] || target.get_organ(tag))
			return FALSE
	if(module_type)
		var/slot = initial(module_type.augment_slots) & AUGMENT_HAND ? part[2] : bp_tag
		if(target.internal_organs_by_name["[slot]_aug"] || !can_fit_augment(target, user, module_type))
			return FALSE
	return TRUE

/obj/item/robot_parts/augmetic/proc/install_module(mob/living/user, mob/living/carbon/human/target)
	if(!module_type)
		return
	var/obj/item/organ/internal/augment/A = new module_type(get_turf(target))
	var/obj/item/organ/external/socket = target.get_organ((A.augment_slots & AUGMENT_HAND) ? part[2] : bp_tag)
	if(!socket || A.surgery_configure(user, target, socket) || !A.replaced(target, socket, TRUE))
		A.forceMove(get_turf(target))
		to_chat(user, SPAN_WARNING("The module would not seat. You remove it from the housing."))

/obj/item/robot_parts/augmetic/forge_arm
	abstract_type = /obj/item/robot_parts/augmetic/forge_arm
	pattern = /singleton/prosthesis/forge
	desc = "A blackened iron sleeve houses a set of folding maintenance tools. Ceramic collars insulate the fingers."
	module_type = /obj/item/organ/internal/augment/active/polytool/engineer/standard

/obj/item/robot_parts/augmetic/forge_arm/left
	name = "Foundry left arm"
	icon_state = "forge_l_arm"
	part = list(BP_L_ARM, BP_L_HAND)
	bp_tag = BP_L_ARM

/obj/item/robot_parts/augmetic/forge_arm/right
	name = "Foundry right arm"
	icon_state = "forge_r_arm"
	part = list(BP_R_ARM, BP_R_HAND)
	bp_tag = BP_R_ARM

/obj/item/robot_parts/augmetic/forge_leg
	abstract_type = /obj/item/robot_parts/augmetic/forge_leg
	pattern = /singleton/prosthesis/forge
	desc = "A heat shield covers the knee and ankle. Serrated treads line the sole."

/obj/item/robot_parts/augmetic/forge_leg/left
	name = "Foundry left leg"
	icon_state = "forge_l_leg"
	part = list(BP_L_LEG, BP_L_FOOT)
	bp_tag = BP_L_LEG

/obj/item/robot_parts/augmetic/forge_leg/right
	name = "Foundry right leg"
	icon_state = "forge_r_leg"
	part = list(BP_R_LEG, BP_R_FOOT)
	bp_tag = BP_R_LEG

/obj/item/robot_parts/augmetic/skitarii_foot
	abstract_type = /obj/item/robot_parts/augmetic/skitarii_foot
	pattern = /singleton/prosthesis/mechanicus/skitarii
	icon = 'icons/map_project/port/limb_mechanicus.dmi'
	desc = "An armoured augmetic foot with a jointed ankle and a serrated sole."

/obj/item/robot_parts/augmetic/skitarii_foot/fits_patient(mob/living/user, mob/living/carbon/human/target, zone)
	if(!..())
		return FALSE
	var/obj/item/organ/external/leg = target.get_organ(zone == BP_L_FOOT ? BP_L_LEG : BP_R_LEG)
	return leg && !leg.is_stump()

/obj/item/robot_parts/augmetic/skitarii_foot/left
	name = "Skitarii left foot"
	icon_state = "l_foot"
	part = list(BP_L_FOOT)
	bp_tag = BP_L_FOOT

/obj/item/robot_parts/augmetic/skitarii_foot/right
	name = "Skitarii right foot"
	icon_state = "r_foot"
	part = list(BP_R_FOOT)
	bp_tag = BP_R_FOOT

/obj/item/robot_parts/augmetic/medicae_arm
	abstract_type = /obj/item/robot_parts/augmetic/medicae_arm
	pattern = /singleton/prosthesis/medicae
	desc = "A set of surgical instruments folds into the palm. Fine silver wires run down the porcelain fingers."
	module_type = /obj/item/organ/internal/augment/active/polytool/surgical

/obj/item/robot_parts/augmetic/medicae_arm/left
	name = "Chirurgeon left arm"
	icon_state = "medicae_l_arm"
	part = list(BP_L_ARM, BP_L_HAND)
	bp_tag = BP_L_ARM

/obj/item/robot_parts/augmetic/medicae_arm/right
	name = "Chirurgeon right arm"
	icon_state = "medicae_r_arm"
	part = list(BP_R_ARM, BP_R_HAND)
	bp_tag = BP_R_ARM

/obj/item/robot_parts/augmetic/assassin_arm
	abstract_type = /obj/item/robot_parts/augmetic/assassin_arm
	pattern = /singleton/prosthesis/assassin
	desc = "A narrow power blade retracts into a channel along the forearm. A strip of black enamel covers the seam."
	module_type = /obj/item/organ/internal/augment/active/item/weapon/blade

/obj/item/robot_parts/augmetic/assassin_arm/left
	name = "Stiletto left arm"
	icon_state = "assassin_l_arm"
	part = list(BP_L_ARM, BP_L_HAND)
	bp_tag = BP_L_ARM

/obj/item/robot_parts/augmetic/assassin_arm/right
	name = "Stiletto right arm"
	icon_state = "assassin_r_arm"
	part = list(BP_R_ARM, BP_R_HAND)
	bp_tag = BP_R_ARM

/obj/item/robot_parts/augmetic/bastion_arm
	abstract_type = /obj/item/robot_parts/augmetic/bastion_arm
	pattern = /singleton/prosthesis/bastion
	desc = "Overlapping armour plates cover the joint housings."

/obj/item/robot_parts/augmetic/bastion_arm/left
	name = "Bastion left arm"
	icon_state = "bastion_l_arm"
	part = list(BP_L_ARM, BP_L_HAND)
	bp_tag = BP_L_ARM

/obj/item/robot_parts/augmetic/bastion_arm/right
	name = "Bastion right arm"
	icon_state = "bastion_r_arm"
	part = list(BP_R_ARM, BP_R_HAND)
	bp_tag = BP_R_ARM

/obj/item/robot_parts/augmetic/bastion_leg
	abstract_type = /obj/item/robot_parts/augmetic/bastion_leg
	pattern = /singleton/prosthesis/bastion
	desc = "Overlapping armour plates cover the joint housings. The heel and toe have toothed grips."

/obj/item/robot_parts/augmetic/bastion_leg/left
	name = "Bastion left leg"
	icon_state = "bastion_l_leg"
	part = list(BP_L_LEG, BP_L_FOOT)
	bp_tag = BP_L_LEG

/obj/item/robot_parts/augmetic/bastion_leg/right
	name = "Bastion right leg"
	icon_state = "bastion_r_leg"
	part = list(BP_R_LEG, BP_R_FOOT)
	bp_tag = BP_R_LEG

/obj/item/robot_parts/l_arm
	name = "left arm"
	desc = "A skeletal limb wrapped in pseudomuscles, with a low-conductivity case."
	icon_state = "l_arm"
	part = list(BP_L_ARM, BP_L_HAND)
	model_info = 1
	bp_tag = BP_L_ARM

/obj/item/robot_parts/r_arm
	name = "right arm"
	desc = "A skeletal limb wrapped in pseudomuscles, with a low-conductivity case."
	icon_state = "r_arm"
	part = list(BP_R_ARM, BP_R_HAND)
	model_info = 1
	bp_tag = BP_R_ARM

/obj/item/robot_parts/l_leg
	name = "left leg"
	desc = "A skeletal limb wrapped in pseudomuscles, with a low-conductivity case."
	icon_state = "l_leg"
	part = list(BP_L_LEG, BP_L_FOOT)
	model_info = 1
	bp_tag = BP_L_LEG

/obj/item/robot_parts/r_leg
	name = "right leg"
	desc = "A skeletal limb wrapped in pseudomuscles, with a low-conductivity case."
	icon_state = "r_leg"
	part = list(BP_R_LEG, BP_R_FOOT)
	model_info = 1
	bp_tag = BP_R_LEG

/obj/item/robot_parts/head
	name = "head"
	desc = "A standard reinforced braincase, with spine-plugged neural socket and sensor gimbals."
	icon_state = "head"
	part = list(BP_HEAD)
	model_info = 1
	bp_tag = BP_HEAD
	var/obj/item/device/flash/flash1 = null
	var/obj/item/device/flash/flash2 = null

/obj/item/robot_parts/head/can_install(mob/user)
	var/success = TRUE
	if(!flash1 || !flash2)
		to_chat(user, SPAN_WARNING("You need to attach a flash to it first!"))
		success = FALSE
	return success && ..()

/obj/item/robot_parts/chest
	name = "torso"
	desc = "A heavily reinforced case containing cyborg logic boards, with space for a standard power cell."
	icon_state = "chest"
	part = list(BP_GROIN,BP_CHEST)
	model_info = 1
	bp_tag = BP_CHEST
	var/wires = 0.0
	var/obj/item/cell/cell = null

/obj/item/robot_parts/chest/can_install(mob/user)
	var/success = TRUE
	if(!wires)
		to_chat(user, SPAN_WARNING("You need to attach wires to it first!"))
		success = FALSE
	if(!cell)
		to_chat(user, SPAN_WARNING("You need to attach a cell to it first!"))
		success = FALSE
	return success && ..()

/obj/item/robot_parts/chest/use_tool(obj/item/W, mob/living/user, list/click_params)
	if(istype(W, /obj/item/cell))
		if(cell)
			to_chat(user, SPAN_WARNING("You have already inserted a cell!"))
			return TRUE
		else
			if(!user.unEquip(W, src))
				FEEDBACK_UNEQUIP_FAILURE(user, W)
				return TRUE
			cell = W
			to_chat(user, SPAN_NOTICE("You insert the cell!"))
			return TRUE

	if(isCoil(W))
		if(wires)
			to_chat(user, SPAN_WARNING("You have already inserted wires!"))
			return TRUE
		else
			var/obj/item/stack/cable_coil/coil = W
			if(coil.use(1))
				wires = 1.0
				to_chat(user, SPAN_NOTICE("You insert the wire!"))
			return TRUE

	if(istype(W, /obj/item/robot_parts/head))
		var/obj/item/robot_parts/head/head_part = W
		// Attempt to create full-body prosthesis.
		var/success = TRUE
		success &= can_install(user)
		success &= head_part.can_install(user)
		if (success)

			// Species selection.
			var/species = input(user, "Select a species for the prosthetic.") as null|anything in GetCyborgSpecies()
			if(!species)
				return TRUE
			var/name = sanitizeSafe(input(user,"Set a name for the new prosthetic."), MAX_NAME_LEN)
			if(!name)
				SetName("prosthetic ([random_id("prosthetic_id", 1, 999)])")

			// Create a new, nonliving human.
			var/mob/living/carbon/human/H = new /mob/living/carbon/human(get_turf(loc))
			H.death(0, "no message")
			H.set_species(species)
			H.fully_replace_character_name(name)

			// Remove all external organs other than chest and head..
			for (var/O in list(BP_L_ARM, BP_R_ARM, BP_L_LEG, BP_R_LEG))
				var/obj/item/organ/external/organ = H.organs_by_name[O]
				H.organs -= organ
				H.organs_by_name[organ.organ_tag] = null
				qdel(organ)

			// Remove brain (we want to put one in).
			var/obj/item/organ/internal/brain = H.internal_organs_by_name[BP_BRAIN]
			H.organs -= brain
			H.organs_by_name[brain.organ_tag] = null
			qdel(brain)

			// Robotize remaining organs: Eyes, head, and chest.
			// Respect brand used.
			var/obj/item/organ/internal/eyes = H.internal_organs_by_name[BP_EYES]
			eyes.robotize()

			var/obj/item/organ/external/head = H.organs_by_name[BP_HEAD]
			var/head_company = head_part.model_info
			head.robotize(head_company)

			var/obj/item/organ/external/chest = H.organs_by_name[BP_CHEST]
			var/chest_company = model_info
			chest.robotize(chest_company)

			// Cleanup
			qdel(W)
			qdel(src)
			return TRUE

	return ..()

/obj/item/robot_parts/chest/proc/GetCyborgSpecies()
	. = list()
	for(var/N in playable_species)
		var/datum/species/S = all_species[N]
		if(S.spawn_flags & SPECIES_NO_FBP_CONSTRUCTION)
			continue
		. += N

/obj/item/robot_parts/head/use_tool(obj/item/W, mob/living/user, list/click_params)
	if(istype(W, /obj/item/device/flash))
		if(istype(user,/mob/living/silicon/robot))
			var/current_module = user.get_active_hand()
			if(current_module == W)
				to_chat(user, SPAN_WARNING("How do you propose to do that?"))
				return TRUE
			else
				add_flashes(W,user)
				return TRUE
		else
			add_flashes(W,user)
			return TRUE
	return ..()

/obj/item/robot_parts/head/proc/add_flashes(obj/item/W as obj, mob/user as mob) //Made into a seperate proc to avoid copypasta
	if(src.flash1 && src.flash2)
		to_chat(user, SPAN_NOTICE("You have already inserted the eyes!"))
		return
	else if(src.flash1)
		if(!user.unEquip(W, src))
			return
		src.flash2 = W
		to_chat(user, SPAN_NOTICE("You insert the flash into the eye socket!"))
	else
		if(!user.unEquip(W, src))
			return
		src.flash1 = W
		to_chat(user, SPAN_NOTICE("You insert the flash into the eye socket!"))


/obj/item/robot_parts/emag_act(remaining_charges, mob/user)
	if(sabotaged)
		to_chat(user, SPAN_WARNING("[src] is already sabotaged!"))
	else
		to_chat(user, SPAN_WARNING("You short out the safeties."))
		sabotaged = 1
		return 1
