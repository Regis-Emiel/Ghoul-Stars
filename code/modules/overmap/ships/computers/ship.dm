/*
While these cogitators can be placed anywhere, they will only function if placed on either a non-space, non-shuttle turf
with an /obj/overmap/visitable/ship present elsewhere on that z level, or else placed in a shuttle area with an /obj/overmap/visitable/ship
somewhere on that shuttle. Subtypes of these can be then used to perform ship overmap movement functions.
*/
/obj/machinery/computer/ship
	var/datum/browser/reconnect_popup
	var/obj/overmap/visitable/ship/linked
	var/list/viewers // Weakrefs to mobs in direct-view mode.
	var/extra_view = 0 // how much the view is increased by when the mob is in overmap mode.

/obj/machinery/computer/ship/damage_health(damage, damage_type, damage_flags, severity, skip_can_damage_check)
	if(damage_flags & (DAMAGE_FLAG_BULLET | DAMAGE_FLAG_LASER))
		damage *= 0.25
	return ..()

// A late init operation called in SSshuttle, used to attach the thing to the right ship.
/obj/machinery/computer/ship/proc/attempt_hook_up(obj/overmap/visitable/ship/sector)
	if(!istype(sector))
		return
	if(sector.check_ownership(src))
		linked = sector
		LAZYADD(linked.consoles, src)
		return 1

/obj/machinery/computer/ship/proc/sync_linked()
	var/obj/overmap/visitable/ship/sector = map_sectors["[z]"]
	if(!sector)
		return
	return attempt_hook_up_recursive(sector)

/obj/machinery/computer/ship/proc/attempt_hook_up_recursive(obj/overmap/visitable/ship/sector)
	if(attempt_hook_up(sector))
		return sector
	for(var/obj/overmap/visitable/ship/candidate in sector)
		if((. = .(candidate)))
			return

/obj/machinery/computer/ship/proc/display_reconnect_dialog(mob/user, flavor)
	if (!reconnect_popup)
		reconnect_popup = new (user, "[src]", "[src]")
		reconnect_popup.set_content("<center><strong>[SPAN_COLOR("red", "Error</strong>")]<br>Unable to connect to [flavor].<br><a href='byond://?src=\ref[src];sync=1'>Reconnect</a></center>")
	reconnect_popup.open()

/obj/machinery/computer/ship/interface_interact(mob/user)
	ui_interact(user)
	return TRUE

/obj/machinery/computer/ship/OnTopic(mob/user, list/href_list)
	if(..())
		return TOPIC_HANDLED
	if(href_list["sync"])
		if (sync_linked() && reconnect_popup)
			reconnect_popup.close()
		return TOPIC_REFRESH
	if(href_list["close"])
		unlook(user)
		user.unset_machine()
		return TOPIC_HANDLED
	return TOPIC_NOACTION

// Management of mob view displacement. look to shift view to the ship on the overmap; unlook to shift back.

/obj/machinery/computer/ship/on_user_login(mob/M)
	unlook(M)

/datum/nanoui/ship_control/Process()
	var/obj/machinery/computer/ship/console = src_object
	if(console && user && console.viewing_overmap(user) && (user.machine != console || !console.linked || user.blinded || console.CanUseTopic(user) != STATUS_INTERACTIVE))
		console.unlook(user)
	return ..()

/datum/nanoui/ship_control/close()
	var/obj/machinery/computer/ship/console = src_object
	if(console && user)
		console.unlook(user)
		if(user.machine == console)
			user.unset_machine()
	use_on_close_logic(FALSE)
	return ..()

/obj/machinery/computer/ship/proc/look(mob/user)
	if(!linked || !user.client || user.blinded || CanUseTopic(user) != STATUS_INTERACTIVE || viewing_overmap(user))
		return FALSE
	for(var/obj/machinery/computer/ship/other in linked.consoles)
		if(other != src && other.viewing_overmap(user))
			other.unlook(user)
	user.set_machine(src)
	user.reset_view(linked)
	if(user.client)
		user.client.view = world.view + extra_view
	if(linked)
		for(var/obj/machinery/shipsensors/sensor in linked.sensors)
			sensor.reveal_contacts(user)
	GLOB.moved_event.register(user, src, TYPE_PROC_REF(/obj/machinery/computer/ship, unlook))
	if (!isghost(user))
		GLOB.stat_set_event.register(user, src, TYPE_PROC_REF(/obj/machinery/computer/ship, unlook))
	LAZYDISTINCTADD(viewers, weakref(user))
	if(linked)
		LAZYDISTINCTADD(linked.navigation_viewers, weakref(user))
	GLOB.logged_out_event.register(user, src, PROC_REF(unlook))
	return TRUE

/obj/machinery/computer/ship/proc/unlook(mob/user)
	if(!viewing_overmap(user))
		return
	if(user.client && (user.client.eye == linked || user.machine == src))
		user.reset_view(null, FALSE)
		user.client.view = world.view
		user.client.pixel_x = 0
		user.client.pixel_y = 0
	if(linked)
		for(var/obj/machinery/shipsensors/sensor in linked.sensors)
			sensor.hide_contacts(user)
	GLOB.logged_out_event.unregister(user, src, PROC_REF(unlook))
	GLOB.moved_event.unregister(user, src, TYPE_PROC_REF(/obj/machinery/computer/ship, unlook))
	GLOB.stat_set_event.unregister(user, src, TYPE_PROC_REF(/obj/machinery/computer/ship, unlook))
	LAZYREMOVE(viewers, weakref(user))
	if(linked)
		LAZYREMOVE(linked.navigation_viewers, weakref(user))

/obj/machinery/computer/ship/proc/viewing_overmap(mob/user)
	return LAZYLEN(viewers) && (weakref(user) in viewers)

/obj/machinery/computer/ship/CouldNotUseTopic(mob/user)
	. = ..()
	unlook(user)

/obj/machinery/computer/ship/check_eye(mob/user)
	if(!viewing_overmap(user))
		return 0
	if(!linked || user.blinded || user.machine != src || CanUseTopic(user) != STATUS_INTERACTIVE)
		unlook(user)
		return -1
	else
		return 0

/obj/machinery/computer/ship/Destroy()
	for(var/weakref/W in viewers)
		var/mob/M = W.resolve()
		if(M)
			unlook(M)
	if(linked)
		LAZYREMOVE(linked.consoles, src)
	. = ..()

/obj/machinery/computer/ship/sensors/Destroy()
	if (sensor_ref)
		var/obj/machinery/shipsensors/sensor = sensor_ref.resolve()
		LAZYREMOVE(sensor.linked_consoles, src)
		sensor_ref = null

	. = ..()
