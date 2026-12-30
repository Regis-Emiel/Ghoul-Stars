#define CHECK_LATHE \
	if(!local_device(linked_lathe)){\
		screen = 1;\
		return};\
	if(!linked_lathe.reagents){\
		crash_with("An rdconsole's linked lathe's reagents holder was deleted.");\
		screen = 1;\
		return}
#define CHECK_IMPRINTER \
	if(!local_device(linked_imprinter)){\
		screen = 1;\
		return}
#define CHECK_DESTROY \
	if(!local_device(linked_destroy)){\
		screen = 1;\
		return}
/*
Research and Development (R&D) Console

This is the main work horse of the R&D system. It contains the menus/controls for the Destructive Analyzer, Protolathe, and Circuit
imprinter. It also contains the /datum/research holder with all the known/possible technology paths and device designs.

Basic use: When it first is created, it will attempt to link up to related devices within 4 squares. It'll only link up if they
aren't already linked to another console. Any consoles it cannot link up with (either because all of a certain type are already
linked or there aren't any in range), you'll just not have access to that menu. In the settings menu, there are menu options that
allow a player to link nearby devices. You can also force it to disconnect from a specific console.

The imprinting and construction menus do NOT require toxins access to access but all the other menus do. However, if you leave it
on a menu, nothing is to stop the person from using the options on that menu (although they won't be able to change to a different
one). You can also lock the console on the settings menu if you're feeling paranoid and you don't want anyone messing with it who
doesn't have toxins access.

Each console keeps its own database. Research is transferred on physical disks.
*/

/obj/machinery/computer/rdconsole
	name = "fabrication control console"
	desc = "Console controlling the various fabrication devices. Uses self-learning matrix to hold and optimize blueprints. Prone to corrupting said matrix, so back up often."
	icon_keyboard = "rd_key"
	icon_screen = "rdcomp"
	light_color = "#a97faa"
	base_type = /obj/machinery/computer/rdconsole/core
	machine_name = "\improper R&D control console"
	machine_desc = "Used to operate an R&D setup, including protolathes, circuit imprinters, and destructive analyzers. Can be configured with a screwdriver."
	var/datum/research/files							//Stores all the collected research data.
	var/obj/item/disk/tech_disk/t_disk = null	//Stores the technology disk.
	var/obj/item/disk/design_disk/d_disk = null	//Stores the design disk.

	var/obj/machinery/r_n_d/destructive_analyzer/linked_destroy = null	//Linked Destructive Analyzer
	var/obj/machinery/r_n_d/protolathe/linked_lathe = null				//Linked Protolathe
	var/obj/machinery/r_n_d/circuit_imprinter/linked_imprinter = null	//Linked Circuit Imprinter

	var/screen = 1.0	//Which screen is currently showing.
	var/id = 0			//ID of the cogitator (for server restrictions).
	var/disk_busy = FALSE
	var/can_analyze = TRUE //If the console is allowed to use destructive analyzers

	var/list/saved_origins = list()
	var/protolathe_show_tech = TRUE
	var/protolathe_search = ""
	var/imprinter_show_tech = TRUE
	var/imprinter_search = ""
	var/quick_deconstruct = FALSE

	req_access = list(access_mechanicus)	//Data and setting manipulation requires researcher access.

/obj/machinery/computer/rdconsole/proc/CallMaterialName(ID)
	var/return_name = capitalize(ID)
	switch(ID)
		if(MATERIAL_STEEL)
			return_name = "Steel"
		if(MATERIAL_ALUMINIUM)
			return_name = "Aluminium"
		if(MATERIAL_GLASS)
			return_name = "Glass"
		if(MATERIAL_PLASTIC)
			return_name = "Plastic"
		if(MATERIAL_GOLD)
			return_name = "Gold"
		if(MATERIAL_SILVER)
			return_name = "Silver"
		if(MATERIAL_PHORON)
			return_name = "Solid Plasma"
		if(MATERIAL_URANIUM)
			return_name = "Uranium"
		if(MATERIAL_DIAMOND)
			return_name = "Diamond"
	return return_name

/obj/machinery/computer/rdconsole/proc/CallReagentName(reagent_type)
	var/datum/reagent/R = reagent_type
	return ispath(reagent_type, /datum/reagent) ? initial(R.name) : "Unknown"

/obj/machinery/computer/rdconsole/proc/local_device(obj/machinery/r_n_d/device)
	return !QDELETED(device) && device.linked_console == src && device.z == z && get_dist(src, device) <= 4

/obj/machinery/computer/rdconsole/proc/SyncRDevices() //Makes sure it is properly sync'ed up with the devices attached to it (if any).
	for(var/obj/machinery/r_n_d/D in range(4, src))
		if(D.linked_console != null || D.panel_open)
			continue
		if(istype(D, /obj/machinery/r_n_d/destructive_analyzer) && can_analyze == TRUE) // Only science R&D consoles can do research
			if(isnull(linked_destroy))
				linked_destroy = D
				D.linked_console = src
		else if(istype(D, /obj/machinery/r_n_d/protolathe))
			if(isnull(linked_lathe))
				linked_lathe = D
				D.linked_console = src
		else if(istype(D, /obj/machinery/r_n_d/circuit_imprinter))
			if(isnull(linked_imprinter))
				linked_imprinter = D
				D.linked_console = src
	return

/obj/machinery/computer/rdconsole/New()
	..()
	files = new
	if(!id)
		for(var/obj/machinery/r_n_d/server/centcom/S in SSmachines.machinery)
			S.update_connections()
			break

/obj/machinery/computer/rdconsole/Initialize()
	SyncRDevices()
	. = ..()

/obj/machinery/computer/rdconsole/use_tool(obj/item/D, mob/living/user, list/click_params)
	if(istype(D, /obj/item/disk))
		if(t_disk || d_disk || disk_busy)
			to_chat(user, "A disk is already loaded into the machine.")
			return TRUE
		if(!allowed(user) || !user.canUnEquip(D))
			return TRUE
		if(istype(D, /obj/item/disk/tech_disk))
			t_disk = D
		else if (istype(D, /obj/item/disk/design_disk))
			d_disk = D
		else
			to_chat(user, SPAN_NOTICE("Machine cannot accept disks in that format."))
			return TRUE
		if(!user.drop_from_inventory(D, src) || D.loc != src)
			t_disk = null
			d_disk = null
			return TRUE
		to_chat(user, SPAN_NOTICE("You add \the [D] to the machine."))
		updateUsrDialog()
		return TRUE

	return ..()

/obj/machinery/computer/rdconsole/emag_act(remaining_charges, mob/user)
	if(!emagged)
		playsound(src.loc, 'sound/effects/sparks4.ogg', 75, 1)
		emagged = TRUE
		req_access.Cut()
		to_chat(user, SPAN_NOTICE("You disable the security protocols."))
		return 1

/obj/machinery/computer/rdconsole/CanUseTopic(mob/user, datum/topic_state/state, href_list)
	if(href_list && href_list["menu"])
		var/temp_screen = text2num(href_list["menu"])
		if(!((temp_screen <= 1.1) || (3 <= temp_screen && 4.9 >= temp_screen) || allowed(user)))
			to_chat(user, "Unauthorized Access.")
			return STATUS_CLOSE
	return ..()

/obj/machinery/computer/rdconsole/OnTopic(user, href_list)
	if(href_list["menu"]) //Switches menu screens. Converts a sent text string into a number. Saves a LOT of code.
		screen = text2num(href_list["menu"])
		. = TOPIC_REFRESH

	else if(href_list["copy_tech"] || href_list["updt_tech"] || href_list["clear_tech"] || href_list["eject_tech"])
		if(!allowed(user) || !t_disk || t_disk.loc != src || disk_busy || inoperable() || screen == 0.2)
			return TOPIC_HANDLED
		if(href_list["eject_tech"])
			t_disk.dropInto(loc)
			t_disk = null
			screen = 1.0
		else if(href_list["clear_tech"])
			t_disk.stored = null
		else if(href_list["updt_tech"])
			if(t_disk.stored)
				begin_disk_transfer()
		else if(!t_disk.stored)
			for(var/datum/tech/T in files.known_tech)
				if(href_list["copy_tech_ID"] == T.id && T.level > 0)
					begin_disk_transfer(T)
					break
		return TOPIC_REFRESH

	else if(href_list["updt_design"] || href_list["clear_design"] || href_list["eject_design"] || href_list["copy_design"])
		if(!allowed(user) || !d_disk || d_disk.loc != src || inoperable() || screen == 0.2)
			return TOPIC_HANDLED
		if(href_list["eject_design"])
			d_disk.dropInto(loc)
			d_disk = null
			screen = 1.0
		else if(href_list["clear_design"])
			d_disk.blueprint = null
		else if(href_list["updt_design"])
			if(d_disk.blueprint && !files.DesignHasReqs(d_disk.blueprint))
				to_chat(user, SPAN_WARNING("This console lacks the research for that design."))
			else if(d_disk.blueprint)
				files.AddDesign2Known(d_disk.blueprint)
		else if(!d_disk.blueprint)
			for(var/datum/design/D in files.known_designs)
				if(href_list["copy_design_ID"] == D.id && D.build_path)
					d_disk.blueprint = D
					break
			screen = 1.4
		return TOPIC_REFRESH

	else if(href_list["eject_item"]) //Eject the item inside the destructive analyzer.
		. = TOPIC_REFRESH
		CHECK_DESTROY
		if(linked_destroy.busy)
			to_chat(usr, SPAN_NOTICE("The destructive analyzer is busy at the moment."))

		else if(linked_destroy.loaded_item)
			linked_destroy.loaded_item.dropInto(linked_destroy.loc)
			linked_destroy.loaded_item = null
			linked_destroy.icon_state = "d_analyzer"
			screen = 2.1

	else if(href_list["deconstruct"]) //Deconstruct the item in the destructive analyzer and update the research holder.
		. = TOPIC_REFRESH
		CHECK_DESTROY
		if(linked_destroy.busy)
			to_chat(usr, SPAN_NOTICE("The destructive analyzer is busy at the moment."))
			return TOPIC_HANDLED
		var/obj/item/sample = linked_destroy.loaded_item
		if(!sample || alert("Proceeding will destroy loaded item. Continue?", "Destructive analyzer confirmation", "Compliance", "No") != "Compliance")
			return TOPIC_HANDLED
		CHECK_DESTROY
		if(!linked_destroy.busy && linked_destroy.loaded_item == sample)
			deconstruct(weakref(usr))

	else if(href_list["lock"]) //Lock the console from use by anyone without tox access.
		if(allowed(usr))
			screen = text2num(href_list["lock"])
		else
			to_chat(usr, "Unauthorized Access.")
		. = TOPIC_REFRESH

	else if(href_list["build"]) //Causes the Protolathe to build something.
		. = TOPIC_REFRESH
		CHECK_LATHE
		var/datum/design/being_built = null
		for(var/datum/design/D in files.known_designs)
			if(D.id == href_list["build"] && D.protolathe_pattern())
				being_built = D
				break
		if(being_built)
			linked_lathe.addToQueue(being_built)
		screen = 3.1

	else if(href_list["imprint"]) //Causes the Circuit Imprinter to build something.
		. = TOPIC_REFRESH
		CHECK_IMPRINTER
		var/datum/design/being_built = null
		for(var/datum/design/D in files.known_designs)
			if(D.id == href_list["imprint"] && (D.build_type & IMPRINTER))
				being_built = D
				break
		if(being_built)
			linked_imprinter.addToQueue(being_built)
		screen = 4.1

	else if(href_list["disposeI"])  //Causes the circuit imprinter to dispose of a single reagent (all of it)
		. = TOPIC_REFRESH
		CHECK_IMPRINTER
		var/datum/reagent/R = locate(href_list["disposeI"]) in linked_imprinter.reagents.reagent_list
		if(R)
			linked_imprinter.reagents.del_reagent(href_list["dispose"])

	else if(href_list["disposeallI"]) //Causes the circuit imprinter to dispose of all it's reagents.
		. = TOPIC_REFRESH
		CHECK_IMPRINTER
		linked_imprinter.reagents.clear_reagents()

	else if(href_list["removeI"])
		. = TOPIC_REFRESH
		CHECK_LATHE
		linked_imprinter.removeFromQueue(text2num(href_list["removeI"]))

	else if(href_list["disposeP"])  //Causes the protolathe to dispose of a single reagent (all of it)
		. = TOPIC_REFRESH
		CHECK_LATHE
		var/datum/reagent/R = locate(href_list["disposeP"]) in linked_lathe.reagents.reagent_list
		if(R)
			linked_lathe.reagents.del_reagent(R.type)

	else if(href_list["disposeallP"]) //Causes the protolathe to dispose of all it's reagents.
		. = TOPIC_REFRESH
		CHECK_LATHE
		linked_lathe.reagents.clear_reagents()

	else if(href_list["removeP"])
		. = TOPIC_REFRESH
		CHECK_LATHE
		var/to_remove = text2num(href_list["removeP"])
		if(sanitize_integer(to_remove, 1, length(linked_lathe.queue), 1) == to_remove)
			linked_lathe.removeFromQueue(to_remove)

	else if(href_list["lathe_ejectsheet"]) //Causes the protolathe to eject a sheet of material
		. = TOPIC_REFRESH
		CHECK_LATHE
		linked_lathe.eject(href_list["lathe_ejectsheet"], text2num(href_list["amount"]))

	else if(href_list["imprinter_ejectsheet"]) //Causes the protolathe to eject a sheet of material
		. = TOPIC_REFRESH
		CHECK_IMPRINTER
		linked_imprinter.eject(href_list["imprinter_ejectsheet"], text2num(href_list["amount"]))

	else if(href_list["find_device"]) //The R&D console looks for devices nearby to link up with.
		screen = 0.0
		. = TOPIC_HANDLED
		spawn(10)
			SyncRDevices()
			screen = 1.7
			interact(user)

	else if(href_list["disconnect"]) //The R&D console disconnects with a specific device.
		. = TOPIC_REFRESH
		switch(href_list["disconnect"])
			if("destroy")
				if(!linked_destroy)
					return TOPIC_HANDLED
				linked_destroy.linked_console = null
				linked_destroy = null
			if("lathe")
				if(!linked_lathe)
					return TOPIC_HANDLED
				linked_lathe.linked_console = null
				linked_lathe = null
			if("imprinter")
				if(!linked_imprinter)
					return TOPIC_HANDLED
				linked_imprinter.linked_console = null
				linked_imprinter = null

	else if(href_list["reset"]) //Reset the R&D console's database.
		if(!allowed(user) || disk_busy)
			return TOPIC_HANDLED
		var/choice = alert("R&D Console Database Reset", "Are you sure you want to reset the R&D console's database? Data lost cannot be recovered.", "Continue", "Cancel")
		. = TOPIC_HANDLED
		if(choice == "Continue" && !disk_busy && allowed(user))
			screen = 0.0
			qdel(files)
			files = new
			spawn(20)
				screen = 1.6
				interact(user)

	else if (href_list["print"]) //Print research information
		screen = 0.5
		. = TOPIC_HANDLED
		spawn(20)
			var/obj/item/paper/PR = new/obj/item/paper
			PR.name = "fabricator report"
			PR.info = "<center><b>[station_name()] Fabricator Laboratory</b>"
			PR.info += "<h2>[ (text2num(href_list["print"]) == 2) ? "Detailed" : null ] Fabricator Status Report</h2>"
			PR.info += "<i>report prepared at [stationtime2text()] local time</i></center><br>"
			if(text2num(href_list["print"]) == 2)
				PR.info += GetResearchListInfo()
			else
				PR.info += GetResearchLevelsInfo()
			PR.info_links = PR.info
			PR.icon_state = "paper_words"
			PR.dropInto(loc)
			spawn(10)
				screen = ((text2num(href_list["print"]) == 2) ? 5.0 : 1.1)
				interact(user)
	else if (href_list["protolathe_search"])
		var/protolathe_search = input("Search for a recipe:", "Search")

		if (!protolathe_search)
			return

		src.protolathe_search = lowertext(protolathe_search)
		interact(user)

	else if (href_list["protolathe_reset_search"])
		protolathe_search = ""
		interact(user)

	else if (href_list["protolathe_show_tech"])
		protolathe_show_tech = !protolathe_show_tech
		interact(user)

	else if (href_list["imprinter_search"])
		var/imprinter_search = input("Search for a recipe:", "Search")

		if (!imprinter_search)
			return

		src.imprinter_search = lowertext(imprinter_search)
		interact(user)

	else if (href_list["imprinter_reset_search"])
		imprinter_search = ""
		interact(user)

	else if (href_list["imprinter_show_tech"])
		imprinter_show_tech = !imprinter_show_tech
		interact(user)
	else if (href_list["decon_mode"])
		quick_deconstruct = !quick_deconstruct
		interact(user)

/obj/machinery/computer/rdconsole/proc/begin_disk_transfer(datum/tech/branch)
	if(disk_busy || !t_disk || t_disk.loc != src || inoperable())
		return FALSE
	if(branch ? (t_disk.stored || !(branch in files.known_tech) || !branch.level) : !t_disk.stored)
		return FALSE
	disk_busy = TRUE
	screen = 1.2
	var/datum/tech/snapshot = branch?.disk_snapshot()
	addtimer(new Callback(src, PROC_REF(finish_disk_transfer), t_disk, files, snapshot), branch ? RESEARCH_DISK_WRITE_TIME : 5 SECONDS)
	return TRUE

/obj/machinery/computer/rdconsole/proc/finish_disk_transfer(obj/item/disk/tech_disk/disk, datum/research/database, datum/tech/snapshot)
	disk_busy = FALSE
	if(!QDELETED(disk) && disk == t_disk && disk.loc == src && files == database && !inoperable())
		if(!snapshot)
			files.import_disk(disk)
		else if(!disk.stored)
			disk.stored = snapshot
	updateUsrDialog()

/obj/machinery/computer/rdconsole/proc/deconstruct(weakref/W)
	if(!local_device(linked_destroy) || !linked_destroy.loaded_item || linked_destroy.busy)
		return
	linked_destroy.busy = TRUE
	if (!quick_deconstruct)
		screen = 0.1
	linked_destroy.icon_state = "d_analyzer_process"
	addtimer(new Callback(src, PROC_REF(finish_deconstruct), W, linked_destroy, linked_destroy.loaded_item), 24)

/obj/machinery/computer/rdconsole/proc/finish_deconstruct(weakref/W, obj/machinery/r_n_d/destructive_analyzer/analyzer, obj/item/sample)
	if(QDELETED(analyzer))
		return
	analyzer.busy = FALSE
	analyzer.icon_state = "d_analyzer"
	analyzer.update_icon()
	if(analyzer != linked_destroy || !local_device(analyzer) || QDELETED(sample) || sample != analyzer.loaded_item)
		screen = 1.0
		return
	var/mob/user = W.resolve()
	if(sample.loc != analyzer || !files.analyze_sample(user, sample))
		screen = 1.0
		return
	if(local_device(linked_lathe) && linked_destroy.loaded_item.matter) // Also sends salvaged materials to a linked protolathe, if any.
		for(var/t in linked_destroy.loaded_item.matter)
			if(t in linked_lathe.materials)
				linked_lathe.materials[t] += min(linked_lathe.max_material_storage - linked_lathe.TotalMaterials(), linked_destroy.loaded_item.matter[t] * linked_destroy.decon_mod)
		for (var/obj/I in linked_destroy.loaded_item.contents)
			for (var/matter in I.matter)
				if (matter in linked_lathe.materials)
					linked_lathe.materials[matter] += min(linked_lathe.max_material_storage - linked_lathe.TotalMaterials(), I.matter[matter] * linked_destroy.decon_mod)

	linked_destroy.loaded_item = null
	for(var/obj/I in linked_destroy.contents)
		for(var/mob/M in I.contents)
			M.death()
			qdel(M)
		if(istype(I,/obj/item/stack/material))//Only deconsturcts one sheet at a time instead of the entire stack
			var/obj/item/stack/material/S = I
			if(S.use(1) && S.amount)
				linked_destroy.loaded_item = S
			else
				qdel(S)
				linked_destroy.icon_state = "d_analyzer"
		else
			if(!(I in linked_destroy.component_parts))
				qdel(I)
				linked_destroy.icon_state = "d_analyzer"

	use_power_oneoff(linked_destroy.active_power_usage)
	if (!quick_deconstruct)
		screen = 1.0
	if(CanInteract(user, DefaultTopicState()))
		interact(user)

/obj/machinery/computer/rdconsole/proc/GetResearchLevelsInfo()
	var/dat
	dat += "<UL>"
	for(var/datum/tech/T in files.known_tech)
		if(T.level < 1)
			continue
		dat += "<LI>"
		dat += "[T.name]"
		dat += "<UL>"
		dat += "<LI>Level: [T.level] / [RESEARCH_MAX_LEVEL]"
		if(ship_research_lab() && T.next_round_level())
			dat += " (next voyage: [T.next_round_level()])"
		dat +=  "<LI>Summary: [T.desc]"
		dat += "</UL>"
	return dat

/obj/machinery/computer/rdconsole/proc/GetResearchListInfo()
	var/dat
	dat += "<UL>"
	for(var/datum/design/D in files.known_designs)
		if(D.build_path)
			dat += "<LI><B>[D.name]</B>: [D.desc]"
	dat += "</UL>"
	return dat

/obj/machinery/computer/rdconsole/interface_interact(mob/user)
	interact(user)
	return TRUE

/obj/machinery/computer/rdconsole/interact(mob/user)
	user.set_machine(src)
	var/dat = list()
	files.RefreshResearch()
	switch(screen) //A quick check to make sure you get the right screen when a device is disconnected.
		if(2 to 2.9)
			if(isnull(linked_destroy))
				screen = 2.0
			else if(isnull(linked_destroy.loaded_item))
				screen = 2.1
			else
				screen = 2.2
		if(3 to 3.9)
			if(isnull(linked_lathe))
				screen = 3.0
		if(4 to 4.9)
			if(isnull(linked_imprinter))
				screen = 4.0

	switch(screen)

		//////////////////////R&D CONSOLE SCREENS//////////////////
		if(0.0)
			dat += "Updating Database..."

		if(0.1)
			dat += "Processing and Updating Database..."

		if(0.2)
			dat += "SYSTEM LOCKED<BR><BR>"
			dat += "<A href='byond://?src=\ref[src];lock=1.6'>Unlock</A>"

		if(0.3)
			dat += "Constructing Prototype. Please Wait..."

		if(0.4)
			dat += "Imprinting Circuit. Please Wait..."

		if(0.5)
			dat += "Printing. Please Wait..."

		if(1.0) //Main Menu
			dat += "Main Menu:<BR><BR>"
			dat += "Loaded disk: "
			dat += (t_disk || d_disk) ? (t_disk ? "technology storage disk" : "design storage disk") : "none"
			dat += "<HR><UL>"
			dat += "<LI><A href='byond://?src=\ref[src];menu=1.1'>Current Fabricator Learning Matrix Status</A>"
			dat += "<LI><A href='byond://?src=\ref[src];menu=5.0'>View Available Designs</A>"
			if(t_disk)
				dat += "<LI><A href='byond://?src=\ref[src];menu=1.2'>Disk Operations</A>"
			else if(d_disk)
				dat += "<LI><A href='byond://?src=\ref[src];menu=1.4'>Disk Operations</A>"
			else
				dat += "<LI>Disk Operations"
			if(linked_destroy)
				dat += "<LI><A href='byond://?src=\ref[src];menu=2.2'>Destructive Analyzer Menu</A>"
			if(linked_lathe)
				dat += "<LI><A href='byond://?src=\ref[src];menu=3.1'>Protolathe Construction Menu</A>"
			if(linked_imprinter)
				dat += "<LI><A href='byond://?src=\ref[src];menu=4.1'>Circuit Construction Menu</A>"
			dat += "<LI><A href='byond://?src=\ref[src];menu=1.6'>Settings</A>"
			dat += "</UL>"

		if(1.1) //Research viewer
			dat += "<A href='byond://?src=\ref[src];menu=1.0'>Main Menu</A> || "
			dat += "<A href='byond://?src=\ref[src];print=1'>Print This Page</A><HR>"
			dat += "Fabricator Learning Matrix Proficiency Levels:<BR><BR>"
			dat += GetResearchLevelsInfo()
			dat += "</UL>"

		if(1.2) //Technology Disk Menu
			if(!t_disk)
				screen = 1
				return
			dat += "<A href='byond://?src=\ref[src];menu=1.0'>Main Menu</A><HR>"
			dat += "Disk Contents: (Technology Data Disk)<BR><BR>"
			if(disk_busy)
				dat += t_disk.stored ? "Reading disk..." : "Recording one discipline (30 seconds)..."
			else if(isnull(t_disk.stored))
				dat += "The disk has no data stored on it.<HR>"
				dat += "Operations: "
				dat += "<A href='byond://?src=\ref[src];menu=1.3'>Load Tech to Disk</A> || "
			else
				dat += "Name: [t_disk.stored.name]<BR>"
				dat += "Level: [t_disk.stored.level]<BR>"
				dat += "Description: [t_disk.stored.desc]<HR>"
				dat += "Operations: "
				dat += "<A href='byond://?src=\ref[src];updt_tech=1'>Upload to Database</A> || "
				dat += "<A href='byond://?src=\ref[src];clear_tech=1'>Clear Disk</A> || "
			if(!disk_busy)
				dat += "<A href='byond://?src=\ref[src];eject_tech=1'>Eject Disk</A>"

		if(1.3) //Technology Disk submenu
			if(!t_disk)
				screen = 1
				return
			dat += "<BR><A href='byond://?src=\ref[src];menu=1.0'>Main Menu</A> || "
			dat += "<A href='byond://?src=\ref[src];menu=1.2'>Return to Disk Operations</A><HR>"
			dat += "Choose one discipline to record (30 seconds).<BR><BR>"
			dat += "<UL>"
			for(var/datum/tech/T in files.known_tech)
				if(!T.level)
					continue
				dat += "<LI>[T.name] (level [T.level]) "
				dat += "\[<A href='byond://?src=\ref[src];copy_tech=1;copy_tech_ID=[T.id]'>copy to disk</A>\]"
			dat += "</UL>"

		if(1.4) //Design Disk menu.
			if(!d_disk)
				screen = 1
				return
			dat += "<A href='byond://?src=\ref[src];menu=1.0'>Main Menu</A><HR>"
			if(isnull(d_disk.blueprint))
				dat += "The disk has no data stored on it.<HR>"
				dat += "Operations: "
				dat += "<A href='byond://?src=\ref[src];menu=1.5'>Load Design to Disk</A> || "
			else
				dat += "Name: [d_disk.blueprint.name]<BR>"
				switch(d_disk.blueprint.build_type)
					if(IMPRINTER) dat += "Lathe Type: Circuit Imprinter<BR>"
					if(PROTOLATHE) dat += "Lathe Type: Proto-lathe<BR>"
				dat += "Required Materials:<BR>"
				for(var/M in d_disk.blueprint.materials)
					if(copytext(M, 1, 2) == "$") dat += "* [copytext(M, 2)] x [d_disk.blueprint.materials[M]]<BR>"
					else dat += "* [M] x [d_disk.blueprint.materials[M]]<BR>"
				dat += "<HR>Operations: "
				dat += "<A href='byond://?src=\ref[src];updt_design=1'>Upload to Database</A> || "
				dat += "<A href='byond://?src=\ref[src];clear_design=1'>Clear Disk</A> || "
			dat += "<A href='byond://?src=\ref[src];eject_design=1'>Eject Disk</A>"

		if(1.5) //Design disk submenu
			if(!d_disk)
				screen = 1
				return
			dat += "<A href='byond://?src=\ref[src];menu=1.0'>Main Menu</A> || "
			dat += "<A href='byond://?src=\ref[src];menu=1.4'>Return to Disk Operations</A><HR>"
			dat += "Load Design to Disk:<BR><BR>"
			dat += "<UL>"
			for(var/datum/design/D in files.known_designs)
				if(D.build_path)
					dat += "<LI>[D.name] "
					dat += "<A href='byond://?src=\ref[src];copy_design=1;copy_design_ID=[D.id]'>\[copy to disk\]</A>"
			dat += "</UL>"

		if(1.6) //R&D console settings
			dat += "<A href='byond://?src=\ref[src];menu=1.0'>Main Menu</A><HR>"
			dat += "R&D Console Setting:<HR>"
			dat += "<UL>"
			dat += "<LI>Transfer research with a fabricator data disk.</LI>"
			dat += "<LI><A href='byond://?src=\ref[src];menu=1.7'>Device Linkage Menu</A><BR>"
			dat += "<LI><A href='byond://?src=\ref[src];lock=0.2'>Lock Console</A><BR>"
			dat += "<LI><A href='byond://?src=\ref[src];reset=1'>Reset R&D Database</A><BR>"
			dat += "<UL>"

		if(1.7) //R&D device linkage
			dat += "<A href='byond://?src=\ref[src];menu=1.0'>Main Menu</A> || "
			dat += "<A href='byond://?src=\ref[src];menu=1.6'>Settings Menu</A><HR>"
			dat += "R&D Console Device Linkage Menu:<BR><BR>"
			dat += "<A href='byond://?src=\ref[src];find_device=1'>Link Nearby Devices</A><HR>"
			dat += "Linked Devices:"
			dat += "<UL>"
			if(linked_destroy)
				dat += "<LI>Destructive Analyzer <A href='byond://?src=\ref[src];disconnect=destroy'>(Disconnect)</A>"
			else
				if (can_analyze == TRUE)
					dat += "<LI>(No Destructive Analyzer Linked)"
			if(linked_lathe)
				dat += "<LI>Protolathe <A href='byond://?src=\ref[src];disconnect=lathe'>(Disconnect)</A>"
			else
				dat += "<LI>(No Protolathe Linked)"
			if(linked_imprinter)
				dat += "<LI>Circuit Imprinter <A href='byond://?src=\ref[src];disconnect=imprinter'>(Disconnect)</A>"
			else
				dat += "<LI>(No Circuit Imprinter Linked)"
			dat += "</UL>"

		////////////////////DESTRUCTIVE ANALYZER SCREENS////////////////////////////

		if(2.0)
			dat += "<A href='byond://?src=\ref[src];menu=1.0'>Main Menu</A><HR>"
			dat += "NO DESTRUCTIVE ANALYZER LINKED TO CONSOLE<BR><BR>"
			dat += "<A href='byond://?src=\ref[src];find_device=1'>Link Nearby Devices</A><HR>"

		if(2.1)
			dat += "<A href='byond://?src=\ref[src];menu=1.0'>Main Menu</A><HR>"
			dat += "<A href='byond://?src=\ref[src];decon_mode=1'>Automatic Deconstruction: [quick_deconstruct ? "ON" : "OFF"]</A><HR>"
			dat += "No Item Loaded. Standing-by...<BR><HR>"

		if(2.2)
			dat += "<A href='byond://?src=\ref[src];menu=1.0'>Main Menu</A><HR>"
			dat += "<A href='byond://?src=\ref[src];decon_mode=1'>Automatic Deconstruction: [quick_deconstruct ? "ON" : "OFF"]</A><HR>"
			dat += "Deconstruction Menu<HR>"
			dat += "Name: [linked_destroy.loaded_item.name]<BR>"

			dat += "Origin Tech (research cap [linked_destroy.loaded_item.analysis_limit]):"
			dat += "<UL>"
			var/bonus = files.analysis_bonus()
			for(var/T in linked_destroy.loaded_item.origin_tech)
				var/rating = linked_destroy.loaded_item.origin_tech[T]
				dat += "<LI>[CallTechName(T)] [rating]"
				for(var/datum/tech/F in files.known_tech)
					if(F.id == T)
						dat += " (on success [F.level] &rarr; [F.analysis_result(rating, linked_destroy.loaded_item, bonus)])"
						break
			dat += "</UL>"
			dat += "<HR><A href='byond://?src=\ref[src];deconstruct=1'>Deconstruct Item</A> || "
			dat += "<A href='byond://?src=\ref[src];eject_item=1'>Eject Item</A> || "

		/////////////////////PROTOLATHE SCREENS/////////////////////////
		if(3.0)
			dat += "<A href='byond://?src=\ref[src];menu=1.0'>Main Menu</A><HR>"
			dat += "NO PROTOLATHE LINKED TO CONSOLE<BR><BR>"
			dat += "<A href='byond://?src=\ref[src];find_device=1'>Link Nearby Devices</A><HR>"

		if(3.1)
			CHECK_LATHE
			dat += "<A href='byond://?src=\ref[src];menu=1.0'>Main Menu</A> || "
			dat += "<A href='byond://?src=\ref[src];menu=3.4'>View Queue</A> || "
			dat += "<A href='byond://?src=\ref[src];menu=3.2'>Material Storage</A> || "
			dat += "<A href='byond://?src=\ref[src];menu=3.3'>Chemical Storage</A><HR>"
			dat += "Protolathe Menu:<BR><BR>"
			dat += "<A href='byond://?src=\ref[src];protolathe_show_tech=1'>Show Recipe Tech Levels: [protolathe_show_tech ? "YES" : "NO"]</A>"
			dat += "<A href='byond://?src=\ref[src];protolathe_search=1'>Search</A>"
			dat += "<A href='byond://?src=\ref[src];protolathe_reset_search=1'>Reset Search</A><BR>"
			dat += "[SPAN_COLOR(COLOR_GREEN, "Green")] = Tech level higher than current<HR>"
			dat += "<B>Material Amount:</B> [linked_lathe.TotalMaterials()] cm<sup>3</sup> (MAX: [linked_lathe.max_material_storage])<BR>"
			dat += "<B>Chemical Volume:</B> [linked_lathe.reagents.total_volume] (MAX: [linked_lathe.reagents.maximum_volume])<HR>"
			dat += "<UL>"

			for(var/datum/design/D in files.known_designs)
				if(!D.protolathe_pattern())
					continue

				if (protolathe_search != "")
					if (!findtext(D.name, protolathe_search))
						continue

				var/temp_dat
				for(var/M in D.materials)
					temp_dat += ", [linked_lathe.material_cost(D, M)] [CallMaterialName(M)]"
				for(var/T in D.chemicals)
					temp_dat += ", [D.chemicals[T]*(linked_imprinter ? linked_imprinter.mat_efficiency : 1)] [CallReagentName(T)]"
				if(temp_dat)
					temp_dat = " \[[copytext(temp_dat, 3)]\]"
				if(D.difficult_print)
					temp_dat += " (double print time)"
				if(D.finish_difficulty)
					temp_dat += " (unfinished, [D.finishing_info()])"
				if(linked_lathe.canBuild(D))
					dat += "<LI><B><A href='byond://?src=\ref[src];build=[D.id]'>[D.name]</A></B>[temp_dat]"
				else
					dat += "<LI><B>[D.name]</B>[temp_dat]"

				if (protolathe_show_tech)
					var/list/origin_tech

					if (saved_origins[D.build_path])
						origin_tech = saved_origins[D.build_path]

					if (!origin_tech)
						var/obj/item/I = new D.build_path
						origin_tech = I.origin_tech
						saved_origins[D.build_path] = origin_tech
						qdel(I)

					var/obj/item/product = D.build_path
					for (var/T in origin_tech)
						for (var/datum/tech/F in files.known_tech)
							if (F.name == CallTechName(T))
								if (F.level <= origin_tech[T] && F.level < initial(product.analysis_limit))
									dat += SPAN_COLOR(COLOR_GREEN, " [F.name] = [origin_tech[T]] ")
								else
									dat += " [F.name] = [origin_tech[T]] "
								break
			dat += "</UL>"

		if(3.2) //Protolathe Material Storage Sub-menu
			CHECK_LATHE
			dat += "<A href='byond://?src=\ref[src];menu=1.0'>Main Menu</A> || "
			dat += "<A href='byond://?src=\ref[src];menu=3.1'>Protolathe Menu</A><HR>"
			dat += "Material Storage<BR><HR>"
			dat += "<UL>"
			for(var/M in linked_lathe.materials)
				var/amount = linked_lathe.materials[M]
				dat += "<LI><B>[capitalize(M)]</B>: [amount] cm<sup>3</sup>"
				if(amount >= SHEET_MATERIAL_AMOUNT)
					dat += " || Eject "
					for (var/C in list(1, 3, 5, 10, 15, 20, 25, 30, 40))
						if(amount < C * SHEET_MATERIAL_AMOUNT)
							break
						dat += "[C > 1 ? ", " : ""]<A href='byond://?src=\ref[src];lathe_ejectsheet=[M];amount=[C]'>[C]</A> "

					dat += " or <A href='byond://?src=\ref[src];lathe_ejectsheet=[M];amount=50'>max</A> sheets"
				dat += ""
			dat += "</UL>"

		if(3.3) //Protolathe Chemical Storage Submenu
			CHECK_LATHE
			dat += "<A href='byond://?src=\ref[src];menu=1.0'>Main Menu</A> || "
			dat += "<A href='byond://?src=\ref[src];menu=3.1'>Protolathe Menu</A><HR>"
			dat += "Chemical Storage<BR><HR>"
			for(var/datum/reagent/R in linked_lathe.reagents.reagent_list)
				dat += "Name: [R.name] | Units: [R.volume] "
				dat += "<A href='byond://?src=\ref[src];disposeP=\ref[R]'>(Purge)</A><BR>"
				dat += "<A href='byond://?src=\ref[src];disposeallP=1'><U>Disposal All Chemicals in Storage</U></A><BR>"

		if(3.4) // Protolathe queue
			CHECK_LATHE
			dat += "<A href='byond://?src=\ref[src];menu=1.0'>Main Menu</A> || "
			dat += "<A href='byond://?src=\ref[src];menu=3.1'>Protolathe Menu</A><HR>"
			dat += "Queue<BR><HR>"
			if(!length(linked_lathe.queue))
				dat += "Empty"
			else
				var/tmp = 1
				for(var/datum/design/D in linked_lathe.queue)
					if(tmp == 1)
						if(linked_lathe.busy)
							dat += "<B>1: [D.name]</B><BR>"
						else
							dat += "<B>1: [D.name]</B> (Awaiting materials) <A href='byond://?src=\ref[src];removeP=[tmp]'>(Remove)</A><BR>"
					else
						dat += "[tmp]: [D.name] <A href='byond://?src=\ref[src];removeP=[tmp]'>(Remove)</A><BR>"
					++tmp

		///////////////////CIRCUIT IMPRINTER SCREENS////////////////////
		if(4.0)
			dat += "<A href='byond://?src=\ref[src];menu=1.0'>Main Menu</A><HR>"
			dat += "NO CIRCUIT IMPRINTER LINKED TO CONSOLE<BR><BR>"
			dat += "<A href='byond://?src=\ref[src];find_device=1'>Link Nearby Devices</A><HR>"

		if(4.1)
			CHECK_IMPRINTER
			dat += "<A href='byond://?src=\ref[src];menu=1.0'>Main Menu</A> || "
			dat += "<A href='byond://?src=\ref[src];menu=4.4'>View Queue</A> || "
			dat += "<A href='byond://?src=\ref[src];menu=4.3'>Material Storage</A> || "
			dat += "<A href='byond://?src=\ref[src];menu=4.2'>Chemical Storage</A><HR>"
			dat += "Circuit Imprinter Menu:<BR><BR>"
			dat += "<A href='byond://?src=\ref[src];imprinter_show_tech=1'>Show Recipe Tech Levels: [imprinter_show_tech ? "YES" : "NO"]</A>"
			dat += "<A href='byond://?src=\ref[src];imprinter_search=1'>Search</A>"
			dat += "<A href='byond://?src=\ref[src];imprinter_reset_search=1'>Reset Search</A><BR>"
			dat += "[SPAN_COLOR(COLOR_GREEN, "Green")] = Tech level higher than current<HR>"
			dat += "Material Amount: [linked_imprinter.TotalMaterials()] cm<sup>3</sup><BR>"
			dat += "Chemical Volume: [linked_imprinter.reagents.total_volume]<HR>"
			dat += "<UL>"
			for(var/datum/design/D in files.known_designs)
				if(!D.build_path || !(D.build_type & IMPRINTER))
					continue

				if (imprinter_search != "" && !findtext(D.name, imprinter_search))
					continue

				var/temp_dat
				for(var/M in D.materials)
					temp_dat += ", [D.materials[M]*linked_imprinter.mat_efficiency] [CallMaterialName(M)]"
				for(var/T in D.chemicals)
					temp_dat += ", [D.chemicals[T]*linked_imprinter.mat_efficiency] [CallReagentName(T)]"
				if(temp_dat)
					temp_dat = " \[[copytext(temp_dat,3)]\]"
				if(linked_imprinter.canBuild(D))
					dat += "<LI><B><A href='byond://?src=\ref[src];imprint=[D.id]'>[D.name]</A></B>[temp_dat]"
				else
					dat += "<LI><B>[D.name]</B>[temp_dat]"

				if (imprinter_show_tech)
					var/list/origin_tech

					if (saved_origins[D.build_path])
						origin_tech = saved_origins[D.build_path]

					if (!origin_tech)
						var/obj/item/I = new D.build_path
						origin_tech = I.origin_tech
						saved_origins[D.build_path] = origin_tech
						qdel(I)

					var/obj/item/product = D.build_path
					for (var/T in origin_tech)
						for (var/datum/tech/F in files.known_tech)
							if (F.name == CallTechName(T))
								if (F.level <= origin_tech[T] && F.level < initial(product.analysis_limit))
									dat += SPAN_COLOR(COLOR_GREEN, " [F.name] = [origin_tech[T]] ")
								else
									dat += " [F.name] = [origin_tech[T]] "
								break
			dat += "</UL>"

		if(4.2)
			CHECK_IMPRINTER
			dat += "<A href='byond://?src=\ref[src];menu=1.0'>Main Menu</A> || "
			dat += "<A href='byond://?src=\ref[src];menu=4.1'>Imprinter Menu</A><HR>"
			dat += "Chemical Storage<BR><HR>"
			for(var/datum/reagent/R in linked_imprinter.reagents.reagent_list)
				dat += "Name: [R.name] | Units: [R.volume] "
				dat += "<A href='byond://?src=\ref[src];disposeI=\ref[R]'>(Purge)</A><BR>"
				dat += "<A href='byond://?src=\ref[src];disposeallI=1'><U>Disposal All Chemicals in Storage</U></A><BR>"

		if(4.3)
			CHECK_IMPRINTER
			dat += "<A href='byond://?src=\ref[src];menu=1.0'>Main Menu</A> || "
			dat += "<A href='byond://?src=\ref[src];menu=4.1'>Circuit Imprinter Menu</A><HR>"
			dat += "Material Storage<BR><HR>"
			dat += "<UL>"
			for(var/M in linked_imprinter.materials)
				var/amount = linked_imprinter.materials[M]
				dat += "<LI><B>[capitalize(M)]</B>: [amount] cm<sup>3</sup>"
				if(amount >= SHEET_MATERIAL_AMOUNT)
					dat += " || Eject: "
					for (var/C in list(1, 3, 5, 10, 15, 20, 25, 30, 40))
						if(amount < C * SHEET_MATERIAL_AMOUNT)
							break
						dat += "[C > 1 ? ", " : ""]<A href='byond://?src=\ref[src];imprinter_ejectsheet=[M];amount=[C]'>[C]</A> "

					dat += " or <A href='byond://?src=\ref[src];imprinter_ejectsheet=[M];amount=50'>max</A> sheets"
				dat += ""
			dat += "</UL>"

		if(4.4)
			CHECK_IMPRINTER
			dat += "<A href='byond://?src=\ref[src];menu=1.0'>Main Menu</A> || "
			dat += "<A href='byond://?src=\ref[src];menu=4.1'>Circuit Imprinter Menu</A><HR>"
			dat += "Queue<BR><HR>"
			if(length(linked_imprinter.queue) == 0)
				dat += "Empty"
			else
				var/tmp = 1
				for(var/datum/design/D in linked_imprinter.queue)
					if(tmp == 1)
						dat += "<B>1: [D.name]</B><BR>"
					else
						dat += "[tmp]: [D.name] <A href='byond://?src=\ref[src];removeI=[tmp]'>(Remove)</A><BR>"
					++tmp

		///////////////////Research Information Browser////////////////////
		if(5.0)
			dat += "<A href='byond://?src=\ref[src];menu=1.0'>Main Menu</A> || "
			dat += "<A href='byond://?src=\ref[src];print=2'>Print This Page</A><HR>"
			dat += "List of Available Designs:"
			dat += GetResearchListInfo()

	var/datum/browser/popup = new(user, "rdconsolenew", "Core Fabricator Console", 850, 600)
	popup.set_content(JOINTEXT(dat))
	popup.open()

/obj/machinery/computer/rdconsole/robotics
	name = "robotics fabrication console"
	id = 2
	req_access = list(access_mechanicus)
	can_analyze = FALSE

/obj/machinery/computer/rdconsole/core
	name = "core fabricator console"
	id = 1


#undef CHECK_LATHE
#undef CHECK_IMPRINTER
#undef CHECK_DESTROY
