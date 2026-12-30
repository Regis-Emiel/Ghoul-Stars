/*
General Explination:
The research datum is the "folder" where all the research information is stored in a R&D console. It's also a holder for all the
various procs used to manipulate it. It has four variables and seven procs:

Variables:
- possible_tech is a list of all the /datum/tech that can potentially be researched by the player. The RefreshResearch() proc
(explained later) only goes through those when refreshing what you know. Generally, possible_tech contains ALL of the existing tech
but it is possible to add tech to the game that DON'T start in it (example: Xeno tech). Generally speaking, you don't want to mess
with these since they should be the default version of the datums. They're actually stored in a list rather then using typesof to
refer to them since it makes it a bit easier to search through them for specific information.
- know_tech is the companion list to possible_tech. It's the tech you can actually research and improve. Until it's added to this
list, it can't be improved. All the tech in this list are visible to the player.
- possible_designs is functionally identical to possbile_tech except it's for /datum/design.
- known_designs is functionally identical to known_tech except it's for /datum/design

Procs:
- TechHasReqs: Used by other procs (specifically RefreshResearch) to see whether all of a tech's requirements are currently in
known_tech and at a high enough level.
- DesignHasReqs: Same as TechHasReqs but for /datum/design and known_design.
- AddTech2Known: Adds a /datum/tech to known_tech. It checks to see whether it already has that tech (if so, it just replaces it). If
it doesn't have it, it adds it. Note: It does NOT check possible_tech at all. So if you want to add something strange to it (like
a player made tech?) you can.
- AddDesign2Known: Same as AddTech2Known except for /datum/design and known_designs.
- RefreshResearch: This is the workhorse of the R&D system. It updates the /datum/research holder and adds any unlocked tech paths
and designs you have reached the requirements for. It only checks through possible_tech and possible_designs, however, so it won't
accidentally add "secret" tech to it.
- UpdateTech raises each eligible branch by at most two levels per sample.

The tech datums are the actual "tech trees" that you improve through researching. Each one has five variables:
- Name:		Pretty obvious. This is often viewable to the players.
- Desc:		Pretty obvious. Also player viewable.
- ID:		This is the unique ID of the tech that is used by the various procs to find and/or maniuplate it.
- Level:	This is the current level of the tech. Most branches start at 1 and stop at RESEARCH_MAX_LEVEL. Devices and some techs require a certain
level in specific techs before you can produce them.
- Req_tech:	This is a list of the techs required to unlock this tech path. If left blank, it'll automatically be loaded into the
research holder datum.

*/
/***************************************************************
**						Master Types						  **
**	Includes all the helper procs and basic tech processing.  **
***************************************************************/

/datum/research								//Holder for all the existing, archived, and known tech. Individual to console.
	var/list/known_tech = list()			//List of locally known tech. Datum/tech go here.
	var/list/possible_designs = list()		//List of all designs.
	var/list/known_designs = list()			//List of available designs.

/datum/research/New()		//Insert techs into possible_tech here. Known_tech automatically updated.
	for(var/T in typesof(/datum/tech) - /datum/tech)
		known_tech += new T(src)
	for(var/D in typesof(/datum/design) - /datum/design)
		possible_designs += new D(src)
	RefreshResearch()

/datum/research/techonly

/datum/research/techonly/New()
	for(var/T in typesof(/datum/tech) - /datum/tech)
		known_tech += new T(src)
	RefreshResearch()

//Checks to see if design has all the required pre-reqs.
//Input: datum/design; Output: 0/1 (false/true)
/datum/research/proc/DesignHasReqs(datum/design/D)
	if(length(D.req_tech) == 0)
		return 1

	var/list/k_tech = list()

	for(var/datum/tech/known in known_tech)
		k_tech[known.id] = known.level

	for(var/req in D.req_tech)
		if(isnull(k_tech[req]) || k_tech[req] < D.req_tech[req])
			return 0

	return 1

//Adds a tech to known_tech list. Checks to make sure there aren't duplicates and updates existing tech's levels if needed.
//Input: datum/tech; Output: Null
/datum/research/proc/AddTech2Known(datum/tech/T)
	if(!istype(T) || !isnum(T.level))
		return
	for(var/datum/tech/known in known_tech)
		if(T.id == known.id)
			if(T.level > known.level)
				known.level = min(floor(T.level), RESEARCH_MAX_LEVEL)
			return
	return

/datum/research/proc/AddDesign2Known(datum/design/D, checked = FALSE)
	// Blueprints cannot stand in for research disks.
	if(!D || (!checked && !DesignHasReqs(D)))
		return
	if(!length(known_designs)) // Special case
		known_designs.Add(D)
		return
	for(var/i = 1 to length(known_designs))
		var/datum/design/A = known_designs[i]
		if(A.id == D.id) // We are guaranteed to reach this if the ids are the same, because sort_string will also be the same
			return
		if(A.sort_string > D.sort_string)
			known_designs.Insert(i, D)
			return
	known_designs.Add(D)
	return

//Refreshes known_tech and known_designs list
//Input/Output: n/a
/datum/research/proc/RefreshResearch()
	for(var/datum/tech/T in known_tech)
		T.level = clamp(T.level, 0, RESEARCH_MAX_LEVEL)
	for(var/datum/design/PD in possible_designs)
		if(DesignHasReqs(PD))
			AddDesign2Known(PD, TRUE)
	return

/datum/research/proc/analyze_sample(mob/user, obj/item/sample, dice)
	if(QDELETED(user) || QDELETED(sample) || sample.holographic || !length(sample.origin_tech))
		return FALSE
	var/tier = 0
	for(var/tech in sample.origin_tech)
		tier = max(tier, sample.origin_tech[tech])
	if(tier >= 6)
		if(isnull(dice))
			dice = skill_roll()
		if(!user.technical_check(SKILL_SCIENCE, tier >= 8 ? SKILL_EXPERIENCED : SKILL_TRAINED, tier >= 8 ? 8 : 6, dice))
			return FALSE
	for(var/tech in sample.origin_tech)
		UpdateTech(tech, sample.origin_tech[tech], sample)
	return TRUE

/datum/research/proc/analysis_bonus()
	for(var/datum/event/E in SSevent.active_events)
		if(istype(E, /datum/event/brain_expansion))
			return 1
	return 0

/datum/tech/proc/analysis_result(rating, obj/item/source, bonus = 0)
	var/target = rating + bonus
	if(level > target)
		return level
	// Ordinary salvage can still teach one level at parity. Patterns stop at their rating.
	if(level == target && !istype(source, /obj/item/rnd/archeotech))
		target++
	return max(level, min(level + 2, target, source.analysis_limit, RESEARCH_MAX_LEVEL))

/datum/research/proc/UpdateTech(ID, level, obj/item/source)
	if(!source)
		return
	for(var/datum/tech/KT in known_tech)
		if(KT.id == ID)
			KT.level = KT.analysis_result(level, source, analysis_bonus())
			return

/obj/item/var/analysis_limit = 6
/obj/item/rnd/analysis_limit = 8
/obj/item/rnd/eng10/analysis_limit = 10
/obj/item/rnd/power10/analysis_limit = 10
/obj/item/rnd/biospace10/analysis_limit = 10
/obj/item/rnd/combat10/analysis_limit = 10
/obj/item/rnd/illegal10/analysis_limit = 10
/obj/item/rnd/debugstc/analysis_limit = 10
/obj/item/research/analysis_limit = RESEARCH_MAX_LEVEL

// A simple helper proc to find the name of a tech with a given ID.
/proc/CallTechName(ID)
	for(var/T in subtypesof(/datum/tech))
		var/datum/tech/check_tech = T
		if(initial(check_tech.id) == ID)
			return  initial(check_tech.name)

/***************************************************************
**						Technology Datums					  **
**	Includes all the various technoliges and what they make.  **
***************************************************************/

/datum/tech //Datum of individual technologies.
	var/name = "name"					//Name of the technology.
	var/desc = "description"			//General description of what it does and what it makes.
	var/id = "id"						//An easily referenced ID. Must be alphanumeric, lower-case, and no symbols.
	var/level = 1						//A simple number scale of the research level. Level 0 = Secret tech.

/datum/tech/materials
	name = "Materials"
	desc = "Development of new and improved materials."
	id = TECH_MATERIAL

/datum/tech/engineering
	name = "Engineering"
	desc = "Development of new and improved engineering parts."
	id = TECH_ENGINEERING

/datum/tech/phorontech
	name = "Plasma Technology"
	desc = "The containment and use of plasma in reactors and weapons."
	id = TECH_PHORON

/datum/tech/powerstorage
	name = "Power Manipulation Technology"
	desc = "The various technologies behind the storage and generation of electicity."
	id = TECH_POWER

/datum/tech/bluespace
	name = "Warp Technology"
	desc = "The study of the Warp and the devices used to traverse it."
	id = TECH_BLUESPACE

/datum/tech/biotech
	name = "Biological Technology"
	desc = "Deeper mysteries of life and organic substances."
	id = TECH_BIO

/datum/tech/combat
	name = "Combat Systems"
	desc = "Offensive and defensive systems."
	id = TECH_COMBAT

/datum/tech/magnets
	name = "Electromagnetic Spectrum Technology"
	desc = "Electromagnetic spectrum and magnetic devices. No clue how they actually work, though."
	id = TECH_MAGNET

/datum/tech/programming
	name = "Data Theory"
	desc = "Computer and artificial intelligence and data storage systems."
	id = TECH_DATA

/datum/tech/esoteric
	name = "Forbidden Lore"
	desc = "Restricted knowledge recovered from xenos machinery and forbidden designs."
	id = TECH_ESOTERIC
	level = 0

// Only the ship's research labs inherit the previous voyage's work.
/obj/machinery/computer/rdconsole/proc/ship_research_lab()
	return can_analyze && isStationLevel(z) && !(get_area(src) in SSshuttle.shuttle_areas)

/datum/tech/proc/next_round_level()
	if(level >= 8)
		return min(4, floor(level / 4))
	return 0

/datum/research/proc/record_research(list/levels)
	for(var/datum/tech/T in known_tech)
		var/retained = T.next_round_level()
		if(retained)
			levels[T.id] = max(levels[T.id], retained)

/datum/research/proc/restore_research(list/levels)
	if(!islist(levels) || !length(levels))
		return
	for(var/datum/tech/T in known_tech)
		var/value = levels[T.id]
		if(isnum(value) && value >= 2)
			T.level = max(T.level, min(4, floor(value)))
	RefreshResearch()

/datum/controller/subsystem/ticker/proc/ship_research_path()
	return "data/research_[GLOB.using_map.path].sav"

/datum/controller/subsystem/ticker/proc/save_ship_research()
	var/list/levels = list()
	for(var/obj/machinery/computer/rdconsole/C in SSmachines.machinery)
		if(C.ship_research_lab())
			C.files.record_research(levels)
	var/savefile/archive = new(ship_research_path())
	archive["levels"] << levels

/datum/controller/subsystem/ticker/proc/load_ship_research()
	var/path = ship_research_path()
	if(!fexists(path))
		return
	var/savefile/archive = new(path)
	var/list/levels
	archive["levels"] >> levels
	for(var/obj/machinery/computer/rdconsole/C in SSmachines.machinery)
		if(C.ship_research_lab())
			C.files.restore_research(levels)
	// A failed lobby start must not consume the archive.
	archive["levels"] << null

/datum/tech/proc/disk_snapshot()
	var/datum/tech/copy = new type
	copy.level = clamp(floor(level), 0, RESEARCH_MAX_LEVEL)
	return copy

/datum/research/proc/import_disk(obj/item/disk/tech_disk/disk)
	if(!istype(disk?.stored, /datum/tech))
		return FALSE
	AddTech2Known(disk.stored)
	RefreshResearch()
	return TRUE

/obj/item/disk/tech_disk
	name = "fabricator data disk"
	desc = "A disk for a single branch of research."
	icon = 'icons/obj/datadisks.dmi'
	icon_state = "datadisk2"
	item_state = "card-id"
	w_class = ITEM_SIZE_SMALL
	matter = list(MATERIAL_PLASTIC = 30, MATERIAL_STEEL = 30, MATERIAL_GLASS = 10)
	var/datum/tech/stored

/obj/item/disk/tech_disk/examine(mob/user)
	. = ..()
	if(stored)
		to_chat(user, SPAN_NOTICE("It holds [stored.name], level [stored.level]."))


/obj/item/disk/design_disk
	name = "component design disk"
	desc = "A disk for storing device design data for construction in lathes."
	icon = 'icons/obj/datadisks.dmi'
	icon_state = "datadisk2"
	item_state = "card-id"
	w_class = ITEM_SIZE_SMALL
	matter = list(MATERIAL_PLASTIC = 30, MATERIAL_STEEL = 30, MATERIAL_GLASS = 10)
	var/datum/design/blueprint
