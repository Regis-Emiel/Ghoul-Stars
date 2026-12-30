// Reactors feed the worn suit directly. Only battery packs store transferable charge.
/obj/item/storage/backpack
	var/armour_reactor = FALSE

/obj/item/storage/backpack/satchel/astartes
	armour_reactor = TRUE

/obj/item/storage/backpack/satchel/warfare/sisterofbattle
	armour_reactor = TRUE

/obj/item/storage/backpack/satchel/warfare/sisterofbattle/relic
	name = "relic armour reactor"
	desc = "A compact reactor in a case of blackened steel. Two small lockers flank the exhaust grille."
	icon_state = "mlsister"
	item_state = "mlsister"
	max_storage_space = DEFAULT_BACKPACK_STORAGE / 2

/obj/item/storage/backpack/proc/has_armour_power()
	return armour_reactor

/obj/item/storage/backpack/examine(mob/user, distance)
	. = ..()
	if(armour_reactor && distance <= 2)
		to_chat(user, SPAN_NOTICE("The reactor supplies continuous power to matching armour. There is no external charging socket."))

/obj/item/storage/backpack/armour_battery
	name = "industrial power pack"
	desc = "A bank of rechargeable cells in a riveted case. The load rating of a manufactorum hoist is still legible beneath the carrying straps."
	icon_state = "servitor_pack"
	item_state = "servitor_pack"
	max_storage_space = DEFAULT_BACKPACK_STORAGE / 3
	var/energy
	var/energy_capacity = 32 * 60
	var/obj/item/armour_plug/plug

/obj/item/storage/backpack/armour_battery/militarum
	name = "Militarum armour battery"
	desc = "A pair of sealed accumulator banks with an armoured charging socket and a canvas tool pouch."
	icon_state = "ScionBackpack"
	item_state = "ScionBackpack"
	energy_capacity = 45 * 60

/obj/item/storage/backpack/armour_battery/militarum/field
	name = "Militarum Power Suit battery"
	energy_capacity = 30 * 60

/obj/item/storage/backpack/armour_battery/Initialize()
	. = ..()
	if(type == /obj/item/storage/backpack/armour_battery)
		item_icons = item_icons.Copy()
		item_icons[slot_back_str] = 'icons/map_project/port/armour_drill.dmi'
		icon = 'icons/map_project/port/armour_drill.dmi'
		icon_state = "hoist_obj"
		item_state = "hoist"
	if(isnull(energy))
		energy = energy_capacity

/obj/item/storage/backpack/armour_battery/has_armour_power()
	return energy > 0

/obj/item/storage/backpack/armour_battery/examine(mob/user, distance)
	. = ..()
	if(distance <= 2)
		to_chat(user, SPAN_NOTICE("The gauge reads [round(energy)]/[energy_capacity] Wh."))
		to_chat(user, SPAN_NOTICE("Use a power cell to empty it into the battery. Excess charge is lost. Use Remove Plug to connect to a cell charger."))

/obj/item/storage/backpack/armour_battery/use_tool(obj/item/tool, mob/living/user, list/click_params)
	if(!istype(tool, /obj/item/cell))
		return ..()
	var/obj/item/cell/C = tool
	if(!C.charge || energy >= energy_capacity)
		to_chat(user, SPAN_WARNING("The cell is empty or the battery is full."))
		return TRUE
	to_chat(user, SPAN_NOTICE("You start draining the cell into the battery."))
	if(do_after(user, 3 SECONDS, src) && !QDELETED(C) && user.get_active_hand() == C && energy < energy_capacity && C.charge > 0)
		drain_cell(C)
		to_chat(user, SPAN_NOTICE("The gauge reads [round(energy)]/[energy_capacity] Wh."))
	return TRUE

/obj/item/storage/backpack/armour_battery/proc/drain_cell(obj/item/cell/C)
	if(C.charge > 0 && energy < energy_capacity)
		energy = min(energy_capacity, energy + C.use(C.charge))

/obj/item/storage/backpack/armour_battery/verb/remove_plug()
	set name = "Remove Plug"
	set src in usr
	if(!ishuman(usr))
		return
	var/mob/living/carbon/human/H = usr
	if(plug || H.incapacitated() || H.restrained() || H.back != src || H.get_active_hand())
		to_chat(H, SPAN_WARNING("Wear the pack and free your active hand first. Check the lead isn't already out."))
		return
	pull_lead(H)

/obj/item/storage/backpack/armour_battery/proc/pull_lead(mob/living/carbon/human/H, plug_type = /obj/item/armour_plug)
	plug = new plug_type(src)
	plug.pack = src
	plug.operator = H
	if(!H.put_in_active_hand(plug))
		QDEL_NULL(plug)

/obj/item/storage/backpack/armour_battery/dropped(mob/user)
	QDEL_NULL(plug)
	return ..()

/obj/item/storage/backpack/armour_battery/Destroy()
	QDEL_NULL(plug)
	return ..()

/obj/item/armour_plug
	name = "armour charging plug"
	desc = "A brass plug on a short, spring-loaded lead."
	icon = 'icons/map_project/port/armour_fist.dmi'
	icon_state = "plug"
	item_state = "multitool"
	slot_flags = SLOT_DENYPOCKET
	var/obj/item/storage/backpack/armour_battery/pack
	var/obj/machinery/cell_charger/socket
	var/atom/movable/connection
	var/mob/living/carbon/human/operator

/obj/item/armour_plug/use_before(atom/target, mob/living/user, click_parameters)
	if(istype(target, /obj/machinery/cell_charger) && user == operator && pack?.plug == src && lead_anchor() && user.Adjacent(target))
		var/obj/machinery/cell_charger/C = target
		C.connect_lead(src, user)
	return TRUE

/obj/item/armour_plug/get_storage_cost()
	return ITEM_SIZE_NO_CONTAINER

/obj/item/armour_plug/dropInto(atom/destination)
	return forceMove(null)

/obj/item/armour_plug/dropped(mob/user)
	. = ..()
	if(!QDELETED(src) && (!socket || loc != socket))
		qdel(src)

/obj/item/armour_plug/proc/lead_anchor()
	if(operator && pack && operator.back == pack)
		return operator

/obj/item/armour_plug/proc/check_lead()
	var/atom/movable/anchor = lead_anchor()
	if(!socket || !anchor || !isturf(anchor.loc) || anchor.z != socket.z || get_dist(anchor, socket) >= 3)
		qdel(src)

/obj/item/armour_plug/Destroy()
	if(connection)
		GLOB.moved_event.unregister(connection, src, PROC_REF(check_lead))
		connection = null
	if(pack?.plug == src)
		pack.plug = null
	if(socket?.lead == src)
		socket.lead = null
		if(!QDELETED(socket))
			socket.finish_lead()
	socket = null
	pack = null
	operator = null
	return ..()

/datum/action/armour_panel
	name = "Power Armour Interface"
	action_type = AB_INNATE
	button_overlay_icon = 'icons/obj/clothing/obj_suit.dmi'
	button_icon_state = "lightpa2"
	var/list/controls
	var/last_draw

/datum/action/armour_panel/Grant(mob/living/T)
	..()
	last_draw = world.time
	START_PROCESSING(SSobj, src)

/datum/action/armour_panel/Remove(mob/living/T)
	STOP_PROCESSING(SSobj, src)
	close_panel()
	var/obj/item/clothing/suit/armor/S = target
	S?.stow_weapons(T)
	return ..()

/datum/action/armour_panel/proc/supply()
	var/mob/living/carbon/human/H = owner
	var/obj/item/clothing/suit/armor/S = target
	if(!H || !S?.power_armour_grade || H.wear_suit != S)
		return
	var/singleton/power_armour/G = GET_SINGLETON(S.power_armour_grade)
	var/obj/item/storage/backpack/B = H.back
	if(istype(B, G.pack_type) && (!istype(B, /obj/item/storage/backpack/armour_battery) || B.type == G.pack_type))
		return B

/datum/action/armour_panel/Process()
	var/mob/living/carbon/human/H = owner
	var/obj/item/clothing/suit/armor/S = target
	if(!H || !S || H.wear_suit != S)
		qdel(src)
		return
	var/obj/item/storage/backpack/B = supply()
	var/elapsed = (world.time - last_draw) / 10
	last_draw = world.time
	var/refresh_stats = FALSE
	if(S.arm_fault_until && S.arm_fault_until <= world.time)
		S.arm_fault_until = 0
		refresh_stats = TRUE
	if(S.leg_fault_until && S.leg_fault_until <= world.time)
		S.leg_fault_until = 0
		refresh_stats = TRUE
	if(S.servos_enabled)
		var/singleton/power_armour/G = GET_SINGLETON(S.power_armour_grade)
		if(B?.armour_reactor)
			S.reserve = min(G.reserve_capacity, S.reserve + elapsed)
		else
			var/draw = elapsed * (S.overclock ? 1.5 : 1)
			for(var/slot in S.weapon_mounts)
				var/obj/item/melee/energy/E = S.weapon_mounts[slot]
				if(E.active)
					draw += elapsed
			var/obj/item/storage/backpack/armour_battery/battery = B
			if(istype(battery))
				var/used = min(draw, battery.energy)
				battery.energy -= used
				draw -= used
				var/transfer = min(max(0, G.reserve_capacity - S.reserve), battery.energy, elapsed)
				S.reserve += transfer
				battery.energy -= transfer
			S.reserve = max(0, S.reserve - draw)
		if(!S.reserve && !B?.has_armour_power())
			S.servos_enabled = FALSE
			S.overclock = null
			S.play_plate_sound(H, 'sound/warhammer/pa/release.ogg', 'sound/warhammer/pa/click.ogg', 32)
			to_chat(H, SPAN_WARNING("The servos fall silent."))
			refresh_stats = TRUE
	if(refresh_stats)
		H.update_power_armour()
	else if(controls)
		refresh()

/datum/action/armour_panel/Checks()
	var/mob/living/carbon/human/H = owner
	return istype(H) && H.wear_suit == target && !H.incapacitated() && !H.restrained()

/datum/action/armour_panel/Activate()
	if(usr != owner || !Checks())
		return
	if(controls)
		close_panel()
	else
		controls = list()
		refresh()

/datum/action/armour_panel/proc/close_panel()
	if(owner?.client && controls)
		owner.client.screen -= controls
	QDEL_NULL_LIST(controls)

/datum/action/armour_panel/proc/refresh()
	if(!controls || !owner?.client)
		return
	var/obj/item/clothing/suit/armor/S = target
	var/singleton/power_armour/G = GET_SINGLETON(S.power_armour_grade)
	var/obj/item/storage/backpack/B = supply()
	var/list/options = list("Servos")
	if(!S.fixed_systems)
		options += list("Speed", "Strength")
	if(G.auspecs_range)
		options += list("Pulse Auspecs", "Auspecs")
	for(var/slot in S.weapon_mounts)
		if(S.weapon_mounts[slot] != S.loose_weapon)
			options += slot
	for(var/channel in S.defence_plates)
		options += channel
	if(length(controls) != length(options))
		close_panel()
		controls = list()
		for(var/key in options)
			var/obj/screen/dice/armour/C = new
			C.master = S
			C.SetName(key)
			C.screen_loc = "EAST-4,NORTH-[length(controls)+2]"
			var/obj/item/melee/energy/weapon = S.weapon_mounts?[key]
			var/obj/item/display = weapon ? weapon : S.defence_plates?[key]
			if(!display)
				display = S
			var/image/symbol = image(icon = display.icon, icon_state = display.icon_state)
			symbol.color = list(0.14,0.28,0.17, 0.28,0.55,0.32, 0.06,0.11,0.07)
			C.SetOverlays(symbol)
			controls += C
	for(var/obj/screen/dice/armour/C in controls)
		var/selected = S.overclock == C.name
		var/label = "[C.name] boost"
		var/info = selected ? "On   +50% draw" : "Off"
		if(C.name == "Servos")
			selected = S.servos_enabled
			label = "Servos [selected ? "on" : "off"]"
			if(S.arm_fault_until || S.leg_fault_until)
				label += " ![S.arm_fault_until ? " ARM" : ""][S.leg_fault_until ? " LEG" : ""]"
			var/obj/item/storage/backpack/armour_battery/battery = B
			var/source_label = B?.armour_reactor ? "Reactor" : "No pack"
			if(istype(battery))
				source_label = "[round(battery.energy)] Wh"
			info = "[source_label] / [round(S.reserve)] res"
		else if(C.name == "Pulse Auspecs")
			var/mob/living/carbon/human/H = owner
			var/radius = H.auspecs_range(S)
			var/remaining = ceil((H.next_auspecs_pulse - world.time) / 10)
			selected = radius && remaining <= 0
			label = C.name
			info = !radius ? "Offline" : (remaining > 0 ? "Charging [remaining]s" : "Ready  [radius] tiles")
		else if(S.defence_plates?[C.name])
			var/obj/item/seolite_plate/P = S.defence_plates[C.name]
			label = "Defence"
			info = "+5 [P.channel] / +[P.haul_weight] load"
			C.desc = P.name
			selected = TRUE
		else if(S.weapon_mounts?[C.name])
			var/obj/item/melee/energy/weapon = S.weapon_mounts[C.name]
			selected = weapon.loc == owner
			label = C.name
			C.desc = weapon.name
			info = selected ? "Stow" : "Deploy"
		C.icon_state = selected ? "hardpoint_selected" : "hardpoint"
		C.maptext = SPAN_STYLE("font-family: 'Small Fonts'; font-size: 8px; color: [selected ? "#b1d8a7" : "#89ad8c"];", "[uppertext(label)]<br>[uppertext(info)]")
	owner.client.screen |= controls

/obj/screen/dice/armour
	icon = 'icons/map_project/port/armour_panel.dmi'
	maptext_x = 37
	maptext_y = 2
	maptext_width = 114
	maptext_height = 28

/obj/screen/dice/armour/Click()
	var/mob/living/carbon/human/H = usr
	if(!istype(H) || !H.armour_panel?.Checks() || H.wear_suit != master || !(src in H.armour_panel.controls) || !H.canClick())
		return
	var/obj/item/clothing/suit/armor/S = master
	if(S.defence_plates?[name])
		to_chat(H, SPAN_NOTICE("Passive [name] plating. Use a wrench on the unworn suit to remove it."))
		return
	if(name == "Servos")
		if(!S.servos_enabled && !S.reserve && !H.armour_panel.supply()?.has_armour_power())
			to_chat(H, SPAN_WARNING("Connect a charged power pack first."))
			return
		S.servos_enabled = !S.servos_enabled
		S.overclock = null
		if(S.servos_enabled)
			S.play_plate_sound(H, 'sound/warhammer/pa/servo.ogg', 'sound/warhammer/pa/clasp.ogg', 32, 1.5 SECONDS)
		else
			S.play_plate_sound(H, 'sound/warhammer/pa/release.ogg', 'sound/warhammer/pa/click.ogg', 32)
	else if(H.power_armour)
		if(name == "Pulse Auspecs")
			H.ping_auspecs(S)
			H.armour_panel.refresh()
			return
		if(S.weapon_mounts?[name])
			S.toggle_weapon(H, name)
		else if(!S.fixed_systems && (name == "Speed" || name == "Strength" || (name == "Auspecs" && H.power_armour.auspecs_range)))
			S.overclock = S.overclock == name ? null : name
			S.play_plate_sound(H, 'sound/warhammer/pa/catch.ogg', 'sound/warhammer/pa/click.ogg', 21)
	H.update_power_armour()

/obj/item/clothing/head
	var/powered_helmet_exposure = 0

/obj/item/clothing/head/helmet/pilgrimhelm/poweredhelm
	powered_helmet_exposure = 1

/obj/item/clothing/head/helmet/pilgrimhelm/xenos/power
	powered_helmet_exposure = 1

/obj/item/clothing/head/helmet/knight
	powered_helmet_exposure = 1

/obj/item/clothing/head/helmet/astartes
	powered_helmet_exposure = 0.5

/obj/item/clothing/head/helmet/sisterofbattle
	powered_helmet_exposure = 1

/obj/item/clothing/head/helmet/sisterofbattle/repentia
	powered_helmet_exposure = 0

/obj/item/clothing/head/inqhood
	powered_helmet_exposure = 1

// One roll on the struck part. Neck and visor divide the same opening.
/mob/living/carbon/human/proc/armour_opening(obj/item/organ/external/part, flags, obj/weapon, mob/living/attacker, zone)
	var/helmet_exposure = 0
	var/joint_coverage = 0
	if(part.organ_tag == BP_HEAD)
		var/obj/item/clothing/head/helm = head
		if(!istype(helm) || !helm.powered_helmet_exposure || !(helm.body_parts_covered & HEAD))
			return
		helmet_exposure = helm.powered_helmet_exposure
	else
		var/obj/item/clothing/suit/armor/S = wear_suit
		if(!istype(S) || !S.power_armour_grade || !(S.body_parts_covered & part.body_part))
			return
		joint_coverage = S.joint_coverage
	var/skill
	var/eyes = zone == BP_EYES
	if(istype(weapon, /obj/item/projectile))
		var/obj/item/projectile/P = weapon
		if(isnull(P.gun_gunnery_skill) || P.is_fragment)
			return
		skill = P.gun_gunnery_skill
		eyes = eyes || (P.aimed_at_eyes && P.original == src)
	else if((flags & DAMAGE_FLAG_MELEE) && attacker)
		skill = attacker.get_scaled_skill(SKILL_COMBAT)
	else
		return
	// Half-percent steps keep the visor and neck equally likely at odd percentages.
	return resolve_armour_opening(skill, helmet_exposure, eyes, rand(1, 200) / 2, joint_coverage)

/proc/resolve_armour_opening(skill, helmet_exposure, eyes, roll, joint_coverage = 0)
	var/chance = 4 + 2 * (clamp(skill, SKILL_UNSKILLED, SKILL_DEMIGOD) - SKILL_UNSKILLED)
	if(helmet_exposure)
		chance *= helmet_exposure
	else if(joint_coverage)
		chance *= 1 - joint_coverage / 100
	if(roll > chance)
		return
	if(!helmet_exposure)
		return "joint"
	if(roll > chance / 2)
		return "neck"
	return eyes ? "aimed visor" : "visor"

/mob/living/carbon/human/proc/armour_fault(opening, obj/item/organ/external/part, damage)
	if(opening != "joint")
		if(opening == "neck" || !prob(opening == "aimed visor" ? 75 : 35))
			return
		var/obj/item/organ/internal/eyes/E = internal_organs_by_name[BP_EYES]
		if(E)
			E.take_internal_damage(clamp(damage * 0.2, 1, 5))
			to_chat(src, SPAN_DANGER("Fragments of the visor cut into your eyes!"))
		return
	var/obj/item/clothing/suit/armor/S = wear_suit
	if(!istype(S) || !S.power_armour_grade)
		return
	if(part.body_part & (ARMS|HANDS))
		if(S.arm_fault_until <= world.time)
			S.play_plate_sound(src, 'sound/warhammer/pa/slam.ogg', 'sound/warhammer/pa/catch.ogg', 34)
			to_chat(src, SPAN_WARNING("An arm servo catches. Your grip slackens."))
		S.arm_fault_until = world.time + 15 SECONDS
	else if(part.body_part & (LEGS|FEET))
		if(S.leg_fault_until <= world.time)
			S.play_plate_sound(src, 'sound/warhammer/pa/slide.ogg', 'sound/warhammer/pa/clasp.ogg', 34)
			to_chat(src, SPAN_WARNING("A leg actuator grinds against its housing."))
		S.leg_fault_until = world.time + 15 SECONDS
	else
		return
	update_power_armour()

/obj/item/melee/energy
	var/pa_weapon = FALSE
	var/shoulder_mount = FALSE
	var/mount_slot
	var/mount_ready_until = 0
	var/obj/item/clothing/suit/armor/mount

/obj/item/melee/energy/armour_fist
	name = "power fist"
	default_quality = QUALITY_AVERAGE
	desc = "A ceramite gauntlet with a row of field coils sunk into the knuckles. The mounting flange fits over either vambrace."
	icon = 'icons/map_project/port/armour_fist.dmi'
	icon_state = "fist"
	active_icon = "fist_on"
	item_state = "fist"
	icon_override = 'icons/map_project/port/armour_fist.dmi'
	pa_weapon = TRUE
	lighting_color = "#479aff"
	force = 18
	active_force = 55
	active_throwforce = 0
	armor_penetration = 16
	attack_cooldown = SLOW_WEAPON_COOLDOWN
	w_class = ITEM_SIZE_LARGE
	active_attack_verb = list("crushed", "smashed")
	inactive_attack_verb = list("struck", "battered")

/obj/item/melee/energy/armour_fist/activate(mob/living/user)
	..()
	sharp = FALSE
	edge = FALSE
	if(active)
		hitsound = 'sound/warhammer/pa/impact.ogg'

/obj/item/melee/energy/armour_fist/deactivate(mob/living/user)
	..()
	hitsound = initial(hitsound)

/obj/item/melee/energy/get_mob_overlay(mob/user_mob, slot)
	if(mount)
		return image('icons/map_project/port/armour_fist.dmi', icon_state = "empty")
	return ..()

/obj/item/melee/energy/examine(mob/user, distance)
	. = ..()
	if(pa_weapon && !mount && distance <= 2)
		to_chat(user, SPAN_NOTICE("Heat the flange with a lit welder, fit it to a suit on the ground within 30 seconds, then weld the joint. [shoulder_mount ? "This fits the shoulder." : "Hold it in the hand matching the wrist you want."]"))

/obj/item/melee/energy/use_tool(obj/item/tool, mob/living/user, list/click_params)
	if(pa_weapon && !mount && isWelder(tool))
		var/obj/item/weldingtool/W = tool
		if(W.remove_fuel(1, user))
			mount_ready_until = world.time + 30 SECONDS
			to_chat(user, SPAN_NOTICE("The flange will stay hot for thirty seconds."))
		return TRUE
	return ..()

/obj/item/melee/energy/armour_drill
	var/dig_multiplier = 1
	name = "wrist mining drill"
	default_quality = QUALITY_AVERAGE
	desc = "A short auger in a battered yellow casing. A splined shaft at the wrist takes power from the suit."
	icon = 'icons/map_project/port/armour_drill.dmi'
	icon_override = 'icons/map_project/port/armour_drill.dmi'
	icon_state = "drill"
	item_state = "drill"
	active_icon = "drill_on"
	pa_weapon = TRUE
	force = 8
	active_force = 21
	active_throwforce = 0
	armor_penetration = 6
	attack_cooldown = SLOW_WEAPON_COOLDOWN
	w_class = ITEM_SIZE_LARGE
	active_attack_verb = list("bored into", "drilled")
	inactive_attack_verb = list("battered")

/obj/item/melee/energy/armour_drill/IsHeatSource()
	return 0

/obj/item/melee/energy/armour_drill/attack_self(mob/living/user)
	if(!mount)
		to_chat(user, SPAN_NOTICE("The drill needs a powered wrist mount."))
		return
	return ..()

/obj/item/melee/energy/armour_drill/activate(mob/living/user)
	if(!mount || mount.loose_weapon == src || !user || loc != user || active || (damaged && disabled > world.time))
		return
	damaged = FALSE
	active = TRUE
	force = active_force
	attack_verb = active_attack_verb
	sharp = TRUE
	playsound(user, 'sound/mecha/mechdrill.ogg', 35, TRUE)
	update_icon()

/obj/item/clothing/suit/armor/ancientpowerarmor/Initialize()
	. = ..()
	if(type == /obj/item/clothing/suit/armor/ancientpowerarmor)
		allowed = allowed + list(/obj/item/pickaxe, /obj/item/shovel, /obj/item/storage/ore)
		var/obj/item/melee/energy/armour_drill/D = new(src)
		fit_weapon(D, "Right wrist")
		secure_weapon()

/obj/item/clothing/suit/armor/proc/fit_weapon(obj/item/melee/energy/E, slot)
	if(!power_armour_grade || fixed_systems || loose_weapon || weapon_mounts?[slot] || E.loc != src || !E.pa_weapon || E.mount || E.active)
		return FALSE
	if(E.shoulder_mount ? slot != "Shoulder" : (slot != "Left wrist" && slot != "Right wrist"))
		return FALSE
	LAZYSET(weapon_mounts, slot, E)
	E.mount = src
	E.mount_slot = slot
	E.mount_ready_until = 0
	loose_weapon = E
	return TRUE

/obj/item/clothing/suit/armor/proc/secure_weapon()
	loose_weapon.canremove = FALSE
	loose_weapon = null

/obj/item/clothing/suit/armor/proc/release_weapon(obj/item/melee/energy/E)
	if(E.mount != src)
		return
	if(loose_weapon == E)
		loose_weapon = null
	LAZYREMOVE(weapon_mounts, E.mount_slot)
	E.mount = null
	E.mount_slot = null
	E.canremove = initial(E.canremove)

/obj/item/clothing/suit/armor/use_tool(obj/item/tool, mob/living/user, list/click_params)
	if(!power_armour_grade || fixed_systems)
		return ..()
	var/obj/item/melee/energy/E = tool
	if(istype(tool, /obj/item/seolite_plate))
		fit_defence(tool, user)
		return TRUE
	if(isWrench(tool) && length(defence_plates) && isturf(loc) && user.a_intent == I_HELP)
		var/list/slots = list()
		for(var/channel in defence_plates)
			slots += channel
		var/key = input(user, "Release which defence plate?", name) as null|anything in slots
		if(!key)
			return TRUE
		var/obj/item/seolite_plate/P = defence_plates?[key]
		if(P && P.loc == src && isturf(loc) && user.use_sanity_check(src, tool))
			P.forceMove(loc)
		return TRUE
	if(istype(E) && E.pa_weapon && !E.mount)
		var/slot = E.shoulder_mount ? "Shoulder" : (user.l_hand == E ? "Left wrist" : "Right wrist")
		if(weapon_mounts?[slot])
			to_chat(user, SPAN_WARNING("The [lowertext(slot)] mount is occupied."))
			return TRUE
		if(!isturf(loc) || loose_weapon || E.mount_ready_until <= world.time || E.active)
			to_chat(user, SPAN_WARNING("Lay the suit on the ground, secure any loose weapon and heat the inactive weapon's flange."))
			return TRUE
		if(user.get_active_hand() == E && user.unEquip(E, src))
			if(!fit_weapon(E, slot))
				user.put_in_hands(E)
				return TRUE
			to_chat(user, SPAN_NOTICE("You seat \the [E] on the [lowertext(slot)]. Weld the joint or lift it free by hand."))
		return TRUE
	if(isturf(loc) && length(weapon_mounts) && isWelder(tool))
		var/obj/item/weldingtool/W = tool
		if(loose_weapon)
			if(W.remove_fuel(1, user))
				secure_weapon()
				to_chat(user, SPAN_NOTICE("You weld the weapon to the suit."))
			return TRUE
		if(user.a_intent == I_HELP && armor_repair_matches(tool))
			return ..()
		var/list/choices = weapon_mounts.Copy()
		var/choice = input(user, "Which weld do you want to cut?", "Weapon mounts") as null|anything in choices
		if(!choice || !isturf(loc) || loose_weapon || user.get_active_hand() != W || !user.use_sanity_check(src, W) || weapon_mounts?[choice] != choices[choice])
			return TRUE
		if(weapon_mounts?[choice] && W.remove_fuel(1, user))
			loose_weapon = weapon_mounts[choice]
			to_chat(user, SPAN_NOTICE("You cut the weld. Lift the weapon free by hand."))
		return TRUE
	return ..()

/obj/item/clothing/suit/armor/attack_hand(mob/user)
	if(loose_weapon && isturf(loc))
		var/obj/item/melee/energy/E = loose_weapon
		release_weapon(E)
		user.put_in_hands(E)
		return TRUE
	return ..()

/obj/item/clothing/suit/armor/examine(mob/user, distance)
	. = ..()
	if(!power_armour_grade || distance > 2)
		return
	var/singleton/power_armour/G = GET_SINGLETON(power_armour_grade)
	var/obj/item/storage/backpack/B = G.pack_type
	if(fixed_systems)
		var/seconds = isnull(reserve) ? G.reserve_capacity : round(reserve)
		to_chat(user, SPAN_NOTICE("Servo reserve [round(seconds / 60)]m [seconds % 60]s. A worn [initial(B.name)] powers the suit and replenishes its reserve."))
		return
	if(joint_coverage)
		to_chat(user, SPAN_NOTICE("Overlapping plates reduce the chance of a joint hit by [joint_coverage]%."))
	to_chat(user, SPAN_NOTICE("Reserve: [isnull(reserve) ? G.reserve_capacity : round(reserve)]/[G.reserve_capacity] Wh. Supply: [G.pack_type == /obj/item/storage/backpack/satchel/warfare/sisterofbattle ? "relic armour reactor" : initial(B.name)]. Overclocking increases servo draw by 50%."))
	for(var/slot in list("Left wrist", "Right wrist", "Shoulder"))
		var/obj/item/melee/energy/E = weapon_mounts?[slot]
		to_chat(user, SPAN_NOTICE("[slot]: [E ? E.name : "empty"][E && E == loose_weapon ? " (loose)" : ""]."))
	if(length(weapon_mounts))
		to_chat(user, SPAN_NOTICE("Drop a deployed weapon to stow it. Use a lit welder on the suit on the ground to secure a loose weapon or cut a weld."))

/obj/item/clothing/suit/armor/get_mob_overlay(mob/user_mob, slot)
	var/image/I = ..()
	if(slot == slot_wear_suit_str)
		for(var/key in weapon_mounts)
			var/obj/item/melee/energy/E = weapon_mounts[key]
			if(E != loose_weapon)
				E.add_mount_overlay(I)
	return I

/obj/item/melee/energy/proc/add_mount_overlay(image/I)
	return

/obj/item/melee/energy/armour_fist/add_mount_overlay(image/I)
	var/marine = istype(mount, /obj/item/clothing/suit/armor/astartes)
	var/state = marine ? "mounted_[mount.item_state]" : "mounted"
	var/sheet = mount_slot == "Left wrist" ? 'icons/map_project/port/armour_fist_left.dmi' : icon
	I.AddOverlays(overlay_image(sheet, state, flags = RESET_COLOR))
	if(active)
		I.AddOverlays(overlay_image(sheet, marine ? "marine_field" : "field", flags = RESET_COLOR))

/obj/item/melee/energy/armour_drill/add_mount_overlay(image/I)
	var/side = mount_slot == "Left wrist" ? "l" : "r"
	I.AddOverlays(overlay_image(icon, "mounted_[side][active ? "_on" : ""]", flags = RESET_COLOR))

/obj/item/clothing/suit/armor/proc/toggle_weapon(mob/living/carbon/human/H, slot)
	var/obj/item/melee/energy/E = weapon_mounts?[slot]
	if(!E || loose_weapon == E || H.wear_suit != src || !H.power_armour || !servos_enabled)
		return
	if(E.loc == H)
		stow_weapon(H, E)
	else if(E.loc == src)
		var/left = slot == "Left wrist" || (slot == "Shoulder" && (H.r_hand || (!H.l_hand && H.hand)))
		if(!(left ? H.put_in_l_hand(E) : H.put_in_r_hand(E)))
			to_chat(H, SPAN_WARNING("Free [slot == "Shoulder" ? "a" : (left ? "your left" : "your right")] hand first."))
			return
		H.activate_hand(H.l_hand == E)
		E.activate(H)
		if(!E.active)
			stow_weapon(H, E)
		H.update_inv_wear_suit()
		H.armour_panel?.refresh()

/obj/item/clothing/suit/armor/proc/stow_weapon(mob/living/carbon/human/H, obj/item/melee/energy/E)
	if(E.mount == src && E.loc == H)
		H.drop_from_inventory(E, src)

/obj/item/clothing/suit/armor/proc/stow_weapons(mob/living/carbon/human/H)
	for(var/slot in weapon_mounts)
		stow_weapon(H, weapon_mounts[slot])

/obj/item/melee/energy/can_be_dropped_by_client(mob/M)
	if(mount && mount.loose_weapon != src && loc == M)
		return TRUE
	return ..()

/obj/item/melee/energy/dropInto(atom/destination)
	if(mount && mount.loose_weapon != src && !QDELETED(mount))
		return forceMove(mount)
	return ..()

/obj/item/melee/energy/dropped(mob/user)
	. = ..()
	if(mount && mount.loose_weapon != src && !QDELETED(mount))
		deactivate()
		if(loc != mount)
			forceMove(mount)
		if(ishuman(user))
			var/mob/living/carbon/human/H = user
			if(H.wear_suit == mount && H.power_armour)
				mount.play_plate_sound(H, 'sound/warhammer/pa/clasp.ogg', 'sound/warhammer/pa/click.ogg', 25)
			H.update_inv_wear_suit()
			H.armour_panel?.refresh()

/obj/item/melee/energy/Destroy()
	mount?.release_weapon(src)
	return ..()

/obj/item/clothing/suit/armor/Destroy()
	if(length(weapon_mounts) && ishuman(loc))
		stow_weapons(loc)
	for(var/slot in weapon_mounts)
		var/obj/item/melee/energy/E = weapon_mounts[slot]
		E.mount = null
		qdel(E)
	weapon_mounts = null
	loose_weapon = null
	return ..()
