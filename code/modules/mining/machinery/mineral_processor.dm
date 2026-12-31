#define ORE_DISABLED 0
#define ORE_SMELT    1
#define ORE_COMPRESS 2
#define ORE_ALLOY    3

/obj/machinery/mineral/processing_unit
	name = "mineral processor"
	icon = 'icons/obj/machines/mining/mining_machines.dmi'
	icon_state = "furnace_0"
	console = /obj/machinery/computer/mining
	input_turf =  NORTH
	output_turf = SOUTH

	machine_name = "ore processor"
	machine_desc = "Essentially a glorified furnace, ore processors can smelt, compress, or alloy raw minerals into new forms. Improper processing will result in useless slag!"

	var/sheets_per_tick = 10
	var/list/ores_processing
	var/list/ores_stored
	var/report_all_ores
	var/active = FALSE

/obj/machinery/mineral/processing_unit/Initialize()
	ores_processing = list()
	ores_stored = list()
	for(var/orename in SSmaterials.processable_ores)
		ores_processing[orename] = 0
		ores_stored[orename] = 0
	. = ..()

/obj/machinery/mineral/processing_unit/Process()
	if(!active)
		return

	//Grab some more ore to process this tick.
	if(input_turf)
		for(var/obj/item/I in recursive_content_check(input_turf, sight_check = FALSE, include_mobs = FALSE))
			if(QDELETED(I) || !I.simulated || I.anchored)
				continue
			if(LAZYLEN(I.matter))
				for(var/o_material in I.matter)
					if(!isnull(ores_stored[o_material]))
						ores_stored[o_material] += I.matter[o_material]
						qdel(I)

	//Process our stored ores and spit out sheets.
	if(output_turf)
		var/sheets = 0
		var/list/attempt_to_alloy = list()
		for(var/metal in ores_stored)

			if(sheets >= sheets_per_tick)
				break

			if(ores_stored[metal] <= 0 || ores_processing[metal] == ORE_DISABLED)
				continue

			var/material/M = SSmaterials.get_material_by_name(metal)
			var/result = 0 // For reference: a positive result indicates sheets were produced,
			               // and a negative result indicates slag was produced.
			var/ore_mode = ores_processing[metal]
			if(ore_mode == ORE_ALLOY)
				if(SSmaterials.alloy_components[metal])
					attempt_to_alloy[metal] = TRUE
				else
					result = min(sheets_per_tick - sheets, floor(ores_processing[metal] / M.units_per_sheet))
					ores_processing[metal] -= result * M.units_per_sheet
					result = -(result)
			else if(ore_mode == ORE_COMPRESS)
				result = attempt_compression(M, sheets_per_tick - sheets)
			else if(ore_mode == ORE_SMELT)
				result = attempt_smelt(M, sheets_per_tick - sheets)

			sheets += abs(result)
			while(result < 0)
				new /obj/item/ore(output_turf, MATERIAL_WASTE)
				result++

		// Try to make any available alloys.
		if(LAZYLEN(attempt_to_alloy))

			var/list/making_alloys = list()
			for(var/thing in SSmaterials.alloy_products)
				var/material/M = thing
				var/failed = FALSE
				for(var/otherthing in M.alloy_materials)
					if(!attempt_to_alloy[otherthing] || ores_stored[otherthing] < M.alloy_materials[otherthing])
						failed = TRUE
						break
				if(!failed) making_alloys += M

			for(var/thing in making_alloys)
				if(sheets >= sheets_per_tick) break
				var/material/M = thing
				var/making
				for(var/otherthing in M.alloy_materials)
					var/_make = floor(ores_stored[otherthing] / M.alloy_materials[otherthing])
					if(isnull(making) || making > _make)
						making = _make
				making = min(sheets_per_tick-sheets, making)
				for(var/otherthing in M.alloy_materials)
					ores_stored[otherthing] -= making * M.alloy_materials[otherthing]
				if(making > 0)
					M.place_sheet(output_turf, making)
					break

/obj/machinery/mineral/processing_unit/proc/attempt_smelt(material/metal, max_result)
	. = clamp(floor(ores_stored[metal.name]/metal.units_per_sheet),1,max_result)
	ores_stored[metal.name] -= . * metal.units_per_sheet
	var/material/M = SSmaterials.get_material_by_name(metal.ore_smelts_to)
	if(istype(M))
		M.place_sheet(output_turf, .)
	else
		. = -(.)

/obj/machinery/mineral/processing_unit/proc/attempt_compression(material/metal, max_result)
	var/making = clamp(floor(ores_stored[metal.name]/metal.units_per_sheet),1,max_result)
	if(making >= 2)
		ores_stored[metal.name] -= making * metal.units_per_sheet
		. = floor(making * 0.5)
		var/material/M = SSmaterials.get_material_by_name(metal.ore_compresses_to)
		if(istype(M))
			M.place_sheet(output_turf, .)
		else
			. = -(.)
	else
		. = 0

/obj/machinery/mineral/processing_unit/get_console_data()
	. = ..() + "<h1>Mineral Processing</h1>"
	var/result = ""
	for(var/ore in ores_processing)
		if(!ores_stored[ore] && !report_all_ores) continue
		var/material/M = SSmaterials.get_material_by_name(ore)
		var/line = "[capitalize(M.display_name)]</td><td>[floor(ores_stored[ore] / M.units_per_sheet)] ([ores_stored[ore]]u)"
		var/status_string
		if(ores_processing[ore])
			switch(ores_processing[ore])
				if(ORE_DISABLED)
					status_string = SPAN_COLOR("red", "not processing")
				if(ORE_SMELT)
					status_string = SPAN_COLOR("orange", "smelting")
				if(ORE_COMPRESS)
					status_string = SPAN_COLOR("blue", "compressing")
				if(ORE_ALLOY)
					status_string = SPAN_COLOR("gray", "alloying")
		else
			status_string = SPAN_COLOR("red", "not processing")
		result += "<tr><td>[line]</td><td><a href='byond://?src=\ref[src];toggle_smelting=[ore]'>[status_string]</a></td></tr>"
	. += "<table>[result]</table>"
	. += "Currently displaying [report_all_ores ? "all ore types" : "only available ore types"]. <A href='byond://?src=\ref[src];toggle_ores=1'>[report_all_ores ? "Show less" : "Show more"]</a>"
	. += "The ore processor is currently <A href='byond://?src=\ref[src];toggle_power=1'>[(active ? "enabled" : "disabled")].</a>"

/obj/machinery/mineral/processing_unit/Topic(href, href_list)
	if((. = ..()))
		return
	if(href_list["toggle_smelting"])
		var/choice = input("What setting do you wish to use for processing [href_list["toggle_smelting"]]?") as null|anything in list("Smelting","Compressing","Alloying","Nothing")
		if(!choice) return
		switch(choice)
			if("Nothing")     choice = ORE_DISABLED
			if("Smelting")    choice = ORE_SMELT
			if("Compressing") choice = ORE_COMPRESS
			if("Alloying")    choice = ORE_ALLOY
		ores_processing[href_list["toggle_smelting"]] = choice
		. = TRUE
	else if(href_list["toggle_power"])
		active = !active
		update_icon()
		. = TRUE
	else if(href_list["toggle_ores"])
		report_all_ores = !report_all_ores
		. = TRUE
	if(. && console)
		console.updateUsrDialog()

/obj/machinery/mineral/processing_unit/on_update_icon()
	ClearOverlays()
	if(active)
		icon_state = "furnace_1"
	else
		icon_state = "furnace_0"

#undef ORE_DISABLED
#undef ORE_SMELT
#undef ORE_COMPRESS
#undef ORE_ALLOY

/obj/machinery/field_refiner
	name = "field ore refiner"
	desc = "A cell-powered furnace with a folding casting tray."
	icon = 'icons/map_project/port/field_refiner.dmi'
	icon_state = "kiln"
	density = TRUE
	anchored = FALSE
	interact_offline = TRUE
	init_flags = 0
	use_power = POWER_USE_OFF
	construct_state = null
	uncreated_component_parts = null
	var/obj/item/cell/battery
	var/obj/structure/refiner_tray/tray
	var/running = FALSE
	var/const/charge_per_batch = 10
	var/const/hopper_limit = 50
	var/list/hopper = list()

/obj/structure/refiner_tray
	name = "refiner output tray"
	desc = "A ribbed steel cooling bed for newly cast sheets."
	icon = 'icons/map_project/port/field_refiner.dmi'
	icon_state = "tray"
	anchored = TRUE
	density = TRUE
	layer = TABLE_LAYER
	var/obj/machinery/field_refiner/furnace

/obj/structure/refiner_tray/Destroy()
	if(furnace && furnace.tray == src)
		furnace.tray = null
		furnace.anchored = FALSE
		furnace.set_running(FALSE)
	furnace = null
	return ..()

/obj/machinery/field_refiner/Initialize()
	. = ..()
	battery = new /obj/item/cell/standard(src)
	if(anchored)
		deploy(get_step(src, EAST))

/obj/machinery/field_refiner/Destroy()
	QDEL_NULL(tray)
	QDEL_NULL(battery)
	hopper.Cut()
	return ..()

/obj/machinery/field_refiner/get_cell()
	return battery

/obj/machinery/field_refiner/proc/deploy(turf/T)
	if(!T || T.density || isspace(T) || tray)
		anchored = FALSE
		return FALSE
	for(var/atom/movable/A in T)
		if(A.density)
			anchored = FALSE
			return FALSE
	tray = new(T)
	tray.furnace = src
	anchored = TRUE
	return TRUE

/obj/machinery/field_refiner/examine(mob/user)
	. = ..()
	if(!tray)
		to_chat(user, SPAN_NOTICE("Use a wrench with a clear tile to the east to unfold the tray."))
		return
	to_chat(user, SPAN_NOTICE("Charge: [battery ? "[round(battery.percent())]%" : "no cell"]. Ore: [length(hopper)]/[hopper_limit]."))
	to_chat(user, SPAN_NOTICE("Feed ore or drag an ore box onto the furnace, then click to start or stop it. Pair hematite with graphite for steel. Plasma and diamonds need two lumps per sheet."))
	to_chat(user, SPAN_NOTICE("Use a screwdriver to release the cell, a crowbar to empty the hopper or a wrench to fold the tray."))

/obj/machinery/field_refiner/proc/accepts(obj/item/ore/O)
	var/material/M = O.material
	return M && (M.ore_smelts_to || M.ore_compresses_to) && O.matter[M.name] >= M.units_per_sheet

/obj/machinery/field_refiner/MouseDrop_T(atom/movable/target, mob/user)
	if(!istype(target, /obj/structure/ore_box))
		return ..()
	var/obj/structure/ore_box/B = target
	if(!CanMouseDrop(B, user) || !Adjacent(B) || !tray || running || !user.IsAdvancedToolUser())
		return
	var/count = 0
	for(var/obj/item/ore/O in B)
		if(length(hopper) >= hopper_limit)
			break
		if(!accepts(O))
			continue
		O.forceMove(src)
		hopper += O
		count++
	B.update_ore_count()
	to_chat(user, SPAN_NOTICE("You load [count] piece\s of ore."))

/obj/machinery/field_refiner/use_tool(obj/item/tool, mob/living/user, list/click_params)
	if(running)
		to_chat(user, SPAN_WARNING("Stop the refiner first."))
		return TRUE
	if(isWrench(tool))
		if(tray)
			QDEL_NULL(tray)
			anchored = FALSE
			to_chat(user, SPAN_NOTICE("You fold the tray for transport."))
		else if(!isturf(loc) || isspace(loc) || !deploy(get_step(src, EAST)))
			to_chat(user, SPAN_WARNING("Leave a clear floor tile to the east."))
		else
			to_chat(user, SPAN_NOTICE("You secure the refiner and unfold its tray."))
		return TRUE
	if(isScrewdriver(tool))
		if(battery)
			battery.dropInto(loc)
			battery = null
		return TRUE
	if(istype(tool, /obj/item/cell))
		if(battery)
			to_chat(user, SPAN_WARNING("Use a screwdriver to remove the old cell."))
		else if(user.unEquip(tool, src))
			battery = tool
		return TRUE
	if(isCrowbar(tool))
		for(var/obj/item/ore/O in hopper)
			O.dropInto(loc)
		hopper.Cut()
		return TRUE
	if(istype(tool, /obj/item/ore))
		if(!tray || length(hopper) >= hopper_limit || !accepts(tool))
			to_chat(user, SPAN_WARNING("Check the ore, hopper space and tray before loading."))
		else if(user.unEquip(tool, src))
			hopper += tool
			to_chat(user, SPAN_NOTICE("You load \the [tool]. Click the furnace to start it."))
		return TRUE
	return ..()

/obj/machinery/field_refiner/physical_attack_hand(mob/user)
	if(running)
		set_running(FALSE)
	else if(!tray || get_dist(src, tray) != 1 || z != tray.z)
		to_chat(user, SPAN_WARNING("Use a wrench to set up the tray on a clear tile to the east."))
	else if(!battery || !battery.check_charge(charge_per_batch))
		to_chat(user, SPAN_WARNING("Fit a charged power cell. A screwdriver releases the old one."))
	else if(!length(hopper))
		to_chat(user, SPAN_NOTICE("Load loose ore or drag an ore box onto the furnace."))
	else
		set_running(TRUE)
	return TRUE

/obj/machinery/field_refiner/proc/set_running(state)
	running = state
	if(running)
		START_PROCESSING_MACHINE(src, MACHINERY_PROCESS_SELF)
	else
		STOP_PROCESSING_MACHINE(src, MACHINERY_PROCESS_SELF)
	icon_state = running ? "kiln_on" : "kiln"
	if(tray)
		tray.icon_state = running ? "tray_on" : "tray"

/obj/machinery/field_refiner/Process()
	if(!running || !anchored || !tray || tray.z != z || get_dist(src, tray) != 1 || reason_broken || !battery || !battery.check_charge(charge_per_batch))
		set_running(FALSE)
		return
	if(!length(hopper))
		set_running(FALSE)
		return
	var/obj/item/ore/first
	var/obj/item/ore/second
	var/material/product
	var/obj/item/ore/iron/iron = locate() in hopper
	var/obj/item/ore/coal/carbon = locate() in hopper
	if(iron && carbon)
		first = iron
		second = carbon
		product = SSmaterials.get_material_by_name(MATERIAL_STEEL)
	else
		for(var/obj/item/ore/O in hopper)
			var/material/M = O.material
			if(M.ore_smelts_to)
				product = SSmaterials.get_material_by_name(M.ore_smelts_to)
			else
				for(var/obj/item/ore/other in hopper)
					if(other != O && other.material == M)
						second = other
						break
				if(!second)
					continue
				product = SSmaterials.get_material_by_name(M.ore_compresses_to)
			first = O
			break
	if(!product?.stack_type || first.loc != src || (second && second.loc != src))
		visible_message(SPAN_NOTICE("\The [src] stops with unpaired ore in its hopper."))
		set_running(FALSE)
		return
	var/turf/output = get_turf(tray)
	var/stacked = FALSE
	for(var/obj/item/stack/material/S in output)
		if(S.material == product && S.add(1))
			stacked = TRUE
			break
	if(!stacked && !product.place_sheet(output))
		set_running(FALSE)
		return
	battery.use(charge_per_batch)
	hopper -= first
	qdel(first)
	if(second)
		hopper -= second
		qdel(second)
	if(!length(hopper))
		set_running(FALSE)
