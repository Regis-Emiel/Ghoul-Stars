
/obj/item/organ/internal/eyes
	name = "eyeballs"
	icon_state = "eyes"
	gender = PLURAL
	organ_tag = BP_EYES
	parent_organ = BP_HEAD
	surface_accessible = TRUE
	relative_size = 5
	var/phoron_guard = 0
	var/list/eye_colour = list(0,0,0)
	var/innate_flash_protection = FLASH_PROTECTION_NONE
	max_damage = 45
	var/eye_icon = 'icons/mob/human_races/species/default_eyes.dmi'
	var/apply_eye_colour = TRUE
	var/last_cached_eye_colour
	var/last_eye_cache_key
	var/flash_mod
	var/darksight_range
	var/darksight_tint

/obj/item/organ/internal/eyes/proc/get_eye_cache_key()
	last_cached_eye_colour = rgb(eye_colour[1],eye_colour[2], eye_colour[3])
	last_eye_cache_key = "[type]-[eye_icon]-[last_cached_eye_colour]"
	return last_eye_cache_key

/obj/item/organ/internal/eyes/proc/get_onhead_icon()
	var/cache_key = get_eye_cache_key()
	if(!human_icon_cache[cache_key])
		var/icon/eyes_icon = icon(icon = eye_icon, icon_state = "")
		if(apply_eye_colour)
			eyes_icon.Blend(last_cached_eye_colour, ICON_ADD)
		human_icon_cache[cache_key] = eyes_icon
	return human_icon_cache[cache_key]

/obj/item/organ/internal/eyes/proc/get_special_overlay()
	var/icon/I = get_onhead_icon()
	if(I)
		var/cache_key = "[last_eye_cache_key]-glow"
		if(!human_icon_cache[cache_key])
			var/image/eye_glow = image(I)
			eye_glow.layer = EYE_GLOW_LAYER
			eye_glow.plane = EFFECTS_ABOVE_LIGHTING_PLANE
			human_icon_cache[cache_key] = eye_glow
		return human_icon_cache[cache_key]

/obj/item/organ/internal/eyes/proc/change_eye_color()
	set name = "Change Eye Color"
	set desc = "Changes your robotic eye color."
	set category = "Abilities"
	set src in usr
	if (!owner || owner.incapacitated())
		return
	var/new_eyes = input("Please select eye color.", "Eye Color", owner.eye_color) as color|null
	if(new_eyes)
		var/list/ergb = rgb2num(new_eyes)
		if(do_after(owner, 1 SECOND, do_flags = DO_DEFAULT | DO_USER_UNIQUE_ACT) && owner.change_eye_color(ergb[1], ergb[2], ergb[3]))
			update_colour()
			// Finally, update the eye icon on the mob.
			owner.regenerate_icons()
			owner.visible_message(SPAN_NOTICE("\The [owner] changes their eye color."),SPAN_NOTICE("You change your eye color."),)

/obj/item/organ/internal/eyes/replaced(mob/living/carbon/human/target)

	// Apply our eye colour to the target.
	if(istype(target) && eye_colour)
		target.eye_color = rgb(eye_colour[1], eye_colour[2], eye_colour[3])
		target.update_eyes()
	..()

/obj/item/organ/internal/eyes/proc/update_colour()
	if(!owner)
		return
	eye_colour = rgb2num(owner.eye_color)

/obj/item/organ/internal/eyes/take_internal_damage(amount, silent=0, damage_already_resisted = FALSE)
	var/oldbroken = is_broken()
	. = ..()
	if(!backup_organ && is_broken() && !oldbroken && owner && !owner.stat)
		to_chat(owner, SPAN_DANGER("You go blind!"))

/obj/item/organ/internal/eyes/Process() //Eye damage replaces the old eye_stat var.
	..()
	if(!owner)
		return
	if(is_bruised())
		owner.eye_blurry = 20
	if(is_broken())
		owner.eye_blind = 20

/obj/item/organ/internal/eyes/New()
	..()
	flash_mod = species.flash_mod
	darksight_range = species.darksight_range
	darksight_tint = species.darksight_tint

/obj/item/organ/internal/eyes/proc/get_total_protection(flash_protection = FLASH_PROTECTION_NONE)
	return (flash_protection + innate_flash_protection)

/obj/item/organ/internal/eyes/proc/additional_flash_effects(intensity)
	return -1

/obj/item/organ/internal/eyes/robot
	name = "optical sensor"
	status = ORGAN_ROBOTIC

/obj/item/organ/internal/eyes/robot/New()
	..()
	robotize()

/obj/item/organ/internal/eyes/robot/mechanicus
	name = "priest optics"
	desc = "A pair of augmetic eyes with a survey scanner and a medical readout."
	install_time = 1 MINUTE
	action_button_name = "Toggle Optics"
	default_action_type = /datum/action/item_action/organ/augment
	innate_flash_protection = FLASH_PROTECTION_MINOR
	var/online = TRUE
	var/sight_flags = SEE_TURFS
	var/night_sight = 2
	var/ignore_lighting = FALSE
	var/hud_modes = HUD_SCIENCE|HUD_MEDICAL

/obj/item/organ/internal/eyes/robot/mechanicus/magos
	name = "Magos optics"
	desc = "An array of augmetic lenses with thermal, medical and survey scanners."
	innate_flash_protection = FLASH_PROTECTION_MODERATE
	sight_flags = SEE_TURFS|SEE_MOBS
	night_sight = 13
	ignore_lighting = TRUE

/obj/item/organ/internal/eyes/robot/mechanicus/skitarii
	name = "Skitarii optics"
	desc = "A pair of light-amplifying eyes with armoured shutters."
	innate_flash_protection = FLASH_PROTECTION_MAJOR
	sight_flags = 0
	night_sight = 13
	ignore_lighting = TRUE
	hud_modes = 0

/obj/item/organ/internal/eyes/robot/mechanicus/New()
	..()
	if(!owner)
		action_button_name = null

/obj/item/organ/internal/eyes/robot/mechanicus/robotize()
	if(/obj/item/organ/internal/eyes/proc/change_eye_color in verbs)
		return
	..()
	SetName(initial(name))

/obj/item/organ/internal/eyes/robot/mechanicus/mechassist()
	return

/obj/item/organ/internal/eyes/robot/mechanicus/refresh_action_button()
	. = ..()
	if(action)
		action.button_icon_state = "eye"
		action.button?.UpdateIcon()

/obj/item/organ/internal/eyes/robot/mechanicus/get_total_protection(flash_protection)
	return online ? ..() : flash_protection

/obj/item/organ/internal/eyes/robot/mechanicus/emp_act(severity)
	if(owner && online)
		online = FALSE
		owner.eye_blind = max(owner.eye_blind, 2)
		owner.eye_blurry = max(owner.eye_blurry, 4)
		owner.handle_vision()
	..()

/obj/item/organ/internal/eyes/robot/mechanicus/attack_self(mob/user)
	if(!..() || owner.incapacitated() || !is_usable() || owner.internal_organs_by_name[BP_EYES] != src)
		return
	online = !online
	owner.handle_vision()
	to_chat(owner, SPAN_NOTICE("You switch your optics [online ? "on" : "off"]."))

/mob/living/carbon/human/proc/active_optics()
	var/obj/item/organ/internal/eyes/robot/mechanicus/optics = internal_organs_by_name[BP_EYES]
	if(istype(optics) && optics.owner == src && optics.online && optics.is_usable())
		return optics

/obj/item/organ/internal/eyes/robotize()
	..()
	name = "optical sensor"
	icon = 'icons/obj/robot_component.dmi'
	icon_state = "camera"
	dead_icon = "camera_broken"
	verbs |= /obj/item/organ/internal/eyes/proc/change_eye_color
	update_colour()
	flash_mod = 1
	darksight_range = 3
	darksight_tint = DARKTINT_NONE
	status = ORGAN_ROBOTIC

/obj/item/organ/internal/eyes/get_mechanical_assisted_descriptor()
	return "retinal overlayed [name]"
