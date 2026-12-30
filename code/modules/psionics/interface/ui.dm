/obj/screen/psi
	icon = 'icons/screen/psi.dmi'
	icon_state = "base"
	mouse_opacity = MOUSE_OPACITY_PRIORITY
	maptext_width = 32
	layer = HUD_BASE_LAYER + 0.2
	var/mob/living/owner
	var/obj/screen/psi/hub/bar
	var/offset_x = 0
	var/offset_y = 0

/obj/screen/psi/Initialize(mapload, obj/screen/psi/hub/controller)
	. = ..()
	owner = loc
	loc = null
	bar = controller

/obj/screen/psi/Destroy()
	if(owner?.client)
		owner.client.screen -= src
	owner = null
	bar = null
	return ..()

/obj/screen/psi/proc/usable()
	return owner && !owner.warp_time_until && usr == owner && bar && owner.psi?.ui == bar && (src == bar || (src in bar.components))

/obj/screen/psi/MouseDrop(over_object, src_location, over_location, src_control, over_control, params)
	if(!usable() || over_control != src_control)
		return
	var/list/modifiers = params2list(params)
	closeToolTip(owner)
	bar.move_from(src, modifiers["screen-loc"])

/obj/screen/psi/MouseEntered(location, control, params)
	if(usable())
		openToolTip(owner, src, params, name, hint())

/obj/screen/psi/MouseExited(location, control, params)
	if(usr == owner)
		closeToolTip(owner)

/obj/screen/psi/proc/hint()
	return desc

/obj/screen/psi/Click(location, control, params)
	if(!usable())
		return
	var/list/modifiers = params2list(params)
	if(modifiers["drag"] || modifiers["right"])
		return
	closeToolTip(owner)
	activate(modifiers)

/obj/screen/psi/proc/activate(list/modifiers)
	return

/obj/screen/psi/proc/place(left, bottom)
	var/xpos = left + offset_x
	var/ypos = bottom + offset_y
	screen_loc = "[1 + round(xpos / 32)]:[xpos % 32],[1 + round(ypos / 32)]:[ypos % 32]"

/obj/screen/psi/proc/label(text, tint = "#ffe3a2", size = 10)
	return "<span style='font-family:Arial;font-size:[size]px;text-align:center;color:[tint];-dm-text-outline:1px black'><b>[text]</b></span>"
