GLOBAL_LIST_EMPTY(skills)

/proc/sheet_attributes()
	var/static/list/attributes = list(SKILL_STRENGTH, SKILL_VIGOR, SKILL_WILLPOWER, SKILL_COMBAT, SKILL_GUNS, SKILL_DEXTERITY)
	return attributes

/proc/attribute_rank_name(score)
	if(score >= ATTRIBUTE_GODLIKE)
		return "Godlike"
	var/singleton/hierarchy/skill/root = GET_SINGLETON(/singleton/hierarchy/skill)
	return root.levels[attribute_rank(score)]

/proc/attribute_rank_guide()
	var/static/guide
	if(!guide)
		var/list/bands = list()
		for(var/rank = SKILL_UNSKILLED to SKILL_MAX)
			var/low = rank == SKILL_UNSKILLED ? ATTRIBUTE_MIN : RANK_SCORE(rank)
			var/high = (rank == SKILL_MAX ? ATTRIBUTE_GODLIKE : RANK_SCORE(rank + 1)) - 1
			bands += "[attribute_rank_name(low)] [low]-[high]"
		bands += "[attribute_rank_name(ATTRIBUTE_GODLIKE)] [ATTRIBUTE_GODLIKE]-[ATTRIBUTE_MAX]"
		guide = jointext(bands, " | ")
	return guide

/singleton/hierarchy/skill
	var/ID = "none"                        // ID of this skill. Needs to be unique.
	name = "None"                          // Name of the skill. This is what the player sees.
	hierarchy_type = /singleton/hierarchy/skill // Don't mess with this without changing how Initialize works.
	var/desc = "Placeholder skill"         // Generic description of this skill.

   	// Names for different skill values, in order from 1 up.
	var/levels = list( 		"Unskilled"			= "Unskilled Description",
						"Basic"				= "Basic Description",
						"Trained"			= "Trained Description",
						"Experienced"		= "Experienced Description",
						"Master"			= "Professional Description",
						"Legend"			= "Legend Description",
						"Primaris"			= "Primaris Description",
						"Demigod"			= "Demigod Description")

	var/difficulty = SKILL_AVERAGE         //Used to compute how expensive the skill is
	var/free_rank = SKILL_MIN
	var/training_cap = SKILL_MAX // Rank descriptions only cover milestones with specific effects.
	var/trainable = TRUE
	var/prerequisites                      // A list of skill prerequisites, if needed.

// Prices are per score point, based on the rank being approached.
/singleton/hierarchy/skill/proc/get_cost(level)
	var/static/list/easy = list(0, 1, 1, 2, 2, 3, 6, 8)
	var/static/list/average = list(0, 1, 1, 2, 3, 4, 6, 8)
	var/static/list/hard = list(0, 1, 2, 3, 4, 5, 6, 8)
	if(level < SKILL_UNSKILLED || level > SKILL_MAX)
		return 0
	switch(difficulty)
		if(SKILL_EASY)
			return easy[level]
		if(SKILL_HARD)
			return hard[level]
	return average[level]

/singleton/hierarchy/skill/proc/point_price(score)
	return get_cost(attribute_rank(score) + 1)

/singleton/hierarchy/skill/proc/training_cost(start, target)
	. = 0
	for(var/score = start, score < target, score++)
		. += point_price(score)

/datum/job/proc/training_budget()
	return skill_points * ATTRIBUTE_PER_RANK

/singleton/hierarchy/skill/proc/update_special_effects(mob/mob, level)

/singleton/hierarchy/skill/Initialize()
	. = ..()
	if(is_hidden_category())
		if(!length(GLOB.skills))
			for(var/singleton/hierarchy/skill/C in children)
				GLOB.skills += C.get_descendents()
		else
			CRASH("Warning: multiple instances of /singleton/hierarchy/skill have been created!")

/singleton/hierarchy/skill/dd_SortValue()
	return ID

/singleton/hierarchy/skill/organizational
	name = "Organizational"
	ID	 = "1"

/singleton/hierarchy/skill/general
	name = "General"
	ID	 = "2"

/singleton/hierarchy/skill/service
	name = "Service"
	ID	 = "service"

/singleton/hierarchy/skill/security
	name = "Security"
	ID	 = "security"

/singleton/hierarchy/skill/engineering
	name = "Engineering"
	ID	 = "engineering"

/singleton/hierarchy/skill/research
	name = "Research"
	ID	 = "research"

/singleton/hierarchy/skill/medical
	name = "Medical"
	ID	 = "medical"

// ONLY SKILL DEFINITIONS BELOW THIS LINE
// Category: Organizational

/singleton/hierarchy/skill/organizational/bureaucracy
	ID = "bureaucracy" // do not change ID's on any skill ever.
	name = "Statecraft"
	trainable = FALSE // Background only.
	desc = "Imperial law, the forms of the Administratum and the conduct of official business."
	levels = list( "Unskilled"			= "You can enter your particulars on a form and sign for stores.",
						"Basic"				= "You know which office receives a petition and whose seal it needs.",
						"Trained"			= "You can draw up a charter, file a claim and trace a ruling through the archives.",
						"Experienced"		= "You can establish which of two conflicting warrants takes precedence.",
						"Master"		= "A dispute over a planetary tithe may turn on a single clause in a charter several millennia old. You know where to look.")
	difficulty = SKILL_EASY

/singleton/hierarchy/skill/organizational/finance
	ID = "finance"
	name = "Stewardship"
	desc = "Appraisal, trade and the keeping of accounts. Stewardship affects your opening deposit on postings with a personal account. At Basic, merchants charge 2% less and pay 2% more. Each further rank improves these terms by 2%, up to 8% at Master."
	levels = list( "Unskilled"			= "You can count your change in Thrones.<br>- Starting account balance: 90% of the job's base.",
						"Basic"				= "You can keep a household ledger and estimate the value of ordinary goods.<br>- Starting account balance: 100% of the job's base.<br>- Appraise is available under Actions.",
						"Trained"			= "You can balance the books of a trading concern and spot a short delivery.<br>- Starting account balance: 110% of the job's base.",
						"Experienced"		= "You can reckon the profit on a voyage after duties, victuals and the crew's shares.<br>- Merchants charge 6% less and pay 6% more when buying your goods.<br>- Starting account balance: 125% of the job's base.",
						"Master"		= "You can audit the accounts of a dynasty whose estates lie in several star systems.<br>- Merchants charge 8% less and pay 8% more when buying your goods.<br>- Starting account balance: 150% of the job's base.")
	difficulty = SKILL_AVERAGE

// Category: General

/singleton/hierarchy/skill/general/dexterity
	ID = "dexterity"
	name = "Dexterity"
	desc = "Helps you move quickly and quietly, sidestep incoming fire and land attacks. Weapon training has three times the weight of Dexterity on attack rolls."
	levels = list(
		"Unskilled" = "You rely on ordinary movement to avoid incoming shots.",
		"Basic" = "You know to move across the line of fire.",
		"Trained" = "You can keep moving while under fire.",
		"Experienced" = "Your footwork gives you a small bonus while strafing.",
		"Master" = "Your footwork gives you a greater bonus while strafing.",
		"Legend" = "Your footwork gives you the full training bonus while strafing."
	)
	difficulty = SKILL_AVERAGE

/singleton/hierarchy/skill/general/EVA
	ID = "EVA"
	name = "Void Maneuvering"
	desc = "Work in a void suit, both under gravity and in free fall."
	levels = list( "Unskilled"			= "Even a short spell outside the hull is awkward in a pressure suit.<br>- You can lose your footing when gravity returns.",
						"Basic"				= "You can make your way along the hull and carry out routine work in a suit.<br>- Jetpack stabilization keeps you upright when gravity returns.",
						"Trained"			= "You are accustomed to working in a void suit for an entire watch.",
						"Experienced"		= "You can work in free fall with heavy tools and little room to move.<br>- You keep your footing during ordinary movement in free fall.",
						"Master"		= "You move as readily outside the hull as you do on deck.<br>- You no longer get floored when re-entering gravity.<br>- You reach your full speed bonus in zero-G.")
	difficulty = SKILL_EASY

/singleton/hierarchy/skill/general/EVA/mech
	ID = "exosuit"
	name = "Augmetic Armour Proficiency"
	desc = "The operation of powered exosuits used for heavy labour and shipboard service."
	levels = list( "Unskilled"			= "You have no experience with the controls.",
						"Basic"				= "You can operate a labour exosuit, though the controls are unfamiliar.",
						"Trained"			= "You can operate an exosuit without the usual handling penalties.")
	prerequisites = list(SKILL_EVA = SKILL_TRAINED)
	training_cap = SKILL_TRAINED
	difficulty = SKILL_EASY

/singleton/hierarchy/skill/general/pilot
	ID = "pilot"
	name = "Helmsmanship"
	desc = "Piloting shuttles and voidships. The demands of the helm vary with the vessel."
	levels = list( "Unskilled"			= "You recognise the controls.<br>- Training reduces shuttle travel time.",
						"Basic"				= "You can take a lighter from its berth and bring it back alongside.<br>- On vessels requiring more training, a manual burn can send you off course or briefly lock the helm.",
						"Trained"			= "You can stand a bridge watch at the helm of a voidship.<br>- A manual burn at a standard helm has a 3% chance of a course error or control lockout.",
						"Experienced"		= "You can judge a ship's drift in a crowded anchorage.<br>- Small craft have a better chance of avoiding meteors at cruising speed.",
						"Master"		= "You can bring a vessel through a debris field with little room to manoeuvre.<br>- Fewer meteors hit your ship in a meteor field.")
	difficulty = SKILL_AVERAGE

/singleton/hierarchy/skill/general/willpower
	ID = "willpower"
	name = "Willpower"
	desc = "Each rank above Unskilled adds 3 maximum sanity through Legend, improves mental saves by 6 percentage points and cuts the chance of a psychic mishap by 5 points."
	difficulty = SKILL_EASY
	levels = list(
		"Unskilled" = "You have no training against psychic intrusion.",
		"Basic" = "You can hold a single thought through a distraction.",
		"Trained" = "You recognise a thought planted in your mind.",
		"Experienced" = "You can keep your thoughts in order under psychic pressure.",
		"Master" = "You can shut out a sustained assault on your senses.",
		"Legend" = "You are immune to a Genestealer's Hypnotic Gaze.",
		"Primaris" = "Even a powerful telepath struggles to bend your will.",
		"Demigod" = "Your mind can withstand the strongest psychic assaults."
	)

/singleton/hierarchy/skill/general/willpower/update_special_effects(mob/living/carbon/human/H, level)
	if(istype(H))
		H.update_sanity_limit(H.get_scaled_skill(SKILL_WILLPOWER))

/singleton/hierarchy/skill/general/strength
	ID = "strength"
	name = "Strength"
	desc = "Physical force. Strength affects melee damage, throwing, grappling and the weight you can handle. Heavy equipment requires Trained Strength."
	levels = list(
		"Unskilled" = "Even light loads are difficult to lift.",
		"Basic" = "You can haul ordinary cargo.",
		"Trained" = "You can handle heavy weapons and equipment.",
		"Experienced" = "You can put considerable force behind a blow.",
		"Master" = "Few people can break your grip.",
		"Legend" = "Your strength rivals that of a champion weightlifter.",
		"Primaris" = "Your strength exceeds ordinary human limits.",
		"Demigod" = "You can lift loads that would crush most men."
	)


/singleton/hierarchy/skill/general/vigor
	ID = "hauling"
	name = "Vigor"
	desc = "Endurance. Vigor affects sprinting, leaping, carrying loads, resisting injury and controlling bursts of fire."
	levels = list(
		"Unskilled" = "Heavy work leaves you short of breath.<br>- Higher Vigor reduces the chance of falling after a leap.",
		"Basic" = "You can manage a turn on a loading gang.",
		"Trained" = "You can put in a full watch of hard physical labour.",
		"Experienced" = "You can carry a heavy load up several decks and still keep pace with the rest of the detail.",
		"Master" = "You have the build and stamina of a prize fighter in fighting trim.",
		"Legend" = "You can keep up a pace that would exhaust most trained athletes.",
		"Primaris" = "Your strength and endurance are exceptional even by the standards of augmented humans.",
		"Demigod" = "Ordinary measures of human exertion are of little use in describing what you can endure."
	)
	difficulty = SKILL_HARD

/singleton/hierarchy/skill/general/computer
	ID = "computer"
	name = "Machine Lore"
	desc = "The use and upkeep of cogitators, vox equipment and the ship's data networks. Command overrides require Experienced training. Maximum and Inquisitorial security require Master training."
	levels = list( "Unskilled"			= "You can consult the register and send a message by data-slate.",
						"Basic"				= "You know your way around a terminal and can read the network monitor.<br>- Basic access to network monitoring and correspondence administration programs.",
						"Trained"			= "You can maintain a cogitator network and trace a fault between terminals.<br>- Training improves your use of administrative programs.",
						"Experienced"		= "You can interpret system logs and work directly at the command line.<br>- Advanced terminal commands are available.",
						"Master"		= "You can make sense of an unfamiliar system even when its original documentation has been lost.")
	difficulty = SKILL_AVERAGE
// Category: Service

/singleton/hierarchy/skill/service/botany
	ID = "botany"
	name = "Botany"
	desc = "The cultivation of food crops, medicinal plants and xenoflora in the ship's hydroponics bays."
	levels = list( "Unskilled"			= "You can tell when a tray has run dry. The cause of a failed crop is another matter.",
						"Basic"				= "You can tend a plot of common vegetables.<br>- You can safely plant and weed common plants.<br>- You can identify pests and weeds.",
						"Trained"			= "You can raise unfamiliar species under glass.<br>- You can safely plant and weed xenoflora.<br>- You can operate xenoflora machines. Sample degradation decreases with skill.",
						"Experienced"		= "You can recognise a failing crop before the damage is visible at harvest.",
						"Master"		= "You can keep a collection of demanding off-world plants in cultivation alongside the galley's staples.")
	difficulty = SKILL_EASY

/singleton/hierarchy/skill/service/cooking
	ID = "cooking"
	name = "Cooking"
	free_rank = SKILL_TRAINED
	desc = "Meals give 50% nutrition at Cooking 2 or below. Each point above 2 improves nutrition up to 115% at 30. Microwaves always give 66.25%."
	levels = list( "Unskilled"			= "Most of your meals come with instructions on the packet.",
						"Basic"				= "You can make a decent meal from galley staples.<br>- You can safely use the blender.",
						"Trained"			= "You can follow a cookery book and keep a small mess fed.<br>- You can operate drink dispensers efficiently.",
						"Experienced"		= "You can have a hot meal ready for an entire watch as it comes off duty.",
						"Master"		= "You can cater for the high table with whatever the purser has seen fit to issue.")
	difficulty = SKILL_EASY

// A Tavern Keeper can finish training without spending the whole allowance.
/singleton/hierarchy/skill/service/cooking/get_cost(level)
	switch(level)
		if(SKILL_LEGEND, SKILL_PRIMARIS)
			return 2
		if(SKILL_DEMIGOD)
			return 3
	return ..()

// Category: Security

/singleton/hierarchy/skill/security/combat
	ID = "combat"
	name = "Blade Lore"
	desc = "Skill in close combat, including unarmed bouts, parries and grappling."
	levels = list( "Unskilled"			= "You have little practice fighting at close quarters.<br>- You can disarm, grab, and hit, but success depends on the skill gap.<br>- Your chance of falling over when tackled reduces with higher skill.",
						"Basic"				= "You can hold your own in a common brawl.",
						"Trained"			= "You have a sound grounding in the disciplines of close combat.<br>- You can parry with weapons, with success increasing at higher levels.<br>- You can execute grappling techniques like pinning and dislocating.<br>- You can leap into grabs without falling over, if your species allows.",
						"Experienced"		= "You can keep your footing in a crowded melee.",
						"Master"			= "You are a match for a professional duellist.",
						"Legend"			= "Few opponents are your equal in the duelling cage.",
						"Primaris"			= "Your speed and coordination exceed those of most human combatants.",
						"Demigod"			= "This degree of skill is seldom recorded outside accounts of the Imperium's greatest champions.")
	difficulty = SKILL_AVERAGE
/singleton/hierarchy/skill/security/guns
	ID = "weapons"
	name = "Gun Lore"
	desc = "Marksmanship in the field and on the range. Gun Lore affects accuracy, handling and reload time."
	levels = list( "Unskilled"			= "You have little experience on the range.<br>- You might fire your weapon randomly.",
						"Basic"				= "You meet the standard expected of a new levy.<br>- You can use firearms, but their accuracy and spread are tied to your skill.",
						"Trained"			= "Your marksmanship is consistent with regular military training.<br>- You have a chance to automatically unsafety your weapon in combat.<br>- On compatible guns, swap magazines with Grab to keep the old one or Harm to drop it.",
						"Experienced"		= "You retain your accuracy under the strain of a prolonged engagement.<br>- You will automatically unsafety weapons when firing.",
						"Master"		= "Your scores would qualify you for a regimental shooting team.<br>- You gain additional accuracy with sniper rifles.<br>- You can automatically eject shells from bolt-action weapons.",
						"Legend"			= "Even amongst regimental marksmen, your consistency is unusual.",
						"Primaris"			= "Your precision approaches the limits of unaided human sight.",
						"Demigod"			= "The finest competition targets show little difference between one shot and the next.")
	difficulty = SKILL_HARD

/singleton/hierarchy/skill/security/forensics
	ID = "forensics"
	name = "Forensics"
	desc = "The collection and examination of physical evidence, including prints, fibres and blood traces. After an introduction, Shift-click the person nearby and select Investigate to look for signs of a false name."
	levels = list( "Unskilled"			= "You can give an account of what you saw, but have little experience handling exhibits.",
						"Basic"				= "You can catalogue exhibits and collect samples, though you may miss a trace or misread a slide.",
						"Trained"			= "You can compare prints and fibres from several sources.<br>- You can easily detect fingerprints.<br>- You no longer risk contaminating evidence.",
						"Experienced"		= "You can reconstruct the likely sequence of events from the traces left at a scene.",
						"Master"		= "You can distinguish a significant discrepancy from the ordinary contamination of a busy compartment.")
	difficulty = SKILL_AVERAGE
// Category: Engineering

/singleton/hierarchy/skill/engineering/construction
	ID = "construction"
	name = "Fabrication"
	desc = "Construction and repair of decks, bulkheads, fittings and machinery."
	levels = list( "Unskilled"			= "You can improvise a patch with materials to hand.",
						"Basic"				= "You can lay decking and fit a partition.<br>- You can work with basic building materials and identify the parts required by simple circuit boards.",
						"Trained"			= "You can work from a pattern and dismantle a structure for salvage.<br>- You can work with advanced materials and identify the parts required by complex circuit boards.",
						"Experienced"		= "You can undertake extensive repairs to the hull and its supporting structure.<br>- You can fabricate intricate mechanical assemblies.",
						"Master"		= "You can plan the refit of a compartment from the bare frames up.")
	difficulty = SKILL_AVERAGE

/singleton/hierarchy/skill/engineering/electrical
	ID = "electrical"
	name = "Electro Arcana"
	desc = "The electrical fittings of the ship, from a lamp circuit to the main distribution boards."
	levels = list( "Unskilled"			= "You find it difficult to follow the wiring inside a panel.<br>- Wires shift unpredictably when accessing machine panels.",
						"Basic"				= "You can carry out routine work on a lighting circuit.<br>- Some wires may be duplicated in hacking panels.",
						"Trained"			= "You can trace faults through a distribution board.<br>- You can hack machines safely.",
						"Experienced"		= "You are familiar with the control circuits of heavy machinery.<br>- You can place remote signaling devices.",
						"Master"		= "You can read a panel that has undergone centuries of alterations.<br>- You can examine most wires in hacking panels.")
	difficulty = SKILL_AVERAGE
/singleton/hierarchy/skill/engineering/atmos
	ID = "atmos"
	name = "Atmospheric Systems"
	desc = "Air supply, pressure control and the network of pipes that serves the hab decks."
	levels = list( "Unskilled"			= "You can read a pressure gauge but have little experience laying pipe.<br>- A rapid piping device (RPD) can dispense the wrong fitting.",
						"Basic"				= "You can carry out routine work on the air lines.<br>- You can recompress pipes with the RPD, though you may dispense the wrong fitting.",
						"Trained"			= "You can maintain the air supply to an occupied compartment.<br>- You can use the RPD safely.",
						"Experienced"		= "You can trace a pressure loss through several adjoining decks.<br>- You can dispense a larger selection of pipes from the RPD.",
						"Master"		= "You can plan the air supply for a new section of the ship.")
	difficulty = SKILL_EASY
/singleton/hierarchy/skill/engineering/engines
	ID = "engines"
	name = "Astro Engineering"
	desc = "The operation of the ship's power plant and the interpretation of its instruments."
	levels = list( "Unskilled"			= "The enginarium gauges are difficult to read.<br>- Supermatter monitor readings can be off by up to 40%.",
						"Basic"				= "You can follow the readings on a routine engine watch.<br>- Supermatter monitor readings can be off by up to 20%.",
						"Trained"			= "You can supervise the running of a power plant.<br>- Supermatter monitor readings are accurate.",
						"Experienced"		= "You can recognise a developing fault from changes in the instrument readings.<br>- You can judge a supermatter crystal's condition and estimate its power by eye.",
						"Master"		= "You can judge the condition of an engine whose instruments disagree.<br>- Your power estimates become more accurate with further training.")
	difficulty = SKILL_AVERAGE

// Category: Research

/singleton/hierarchy/skill/research/devices
	ID = "devices"
	name = "Tech Devices"
	desc = "The assembly and repair of precision machinery, augmetics and cogitator components."
	levels = list( "Unskilled"			= "You can recognise a defective component more readily than you can repair it.",
						"Basic"				= "You can assemble simple devices from a workshop pattern.",
						"Trained"			= "You can service an exosuit or a mechanical limb.<br>- Robotic work calls for Trained Tech Devices. Fitting augmetics to living tissue calls for Basic Tech Devices and Trained Chirurgery.",
						"Experienced"		= "You can examine an unfamiliar device and reproduce parts in the workshop.",
						"Master"		= "You can reconstruct the workings of a machine from an incomplete pattern and a handful of surviving parts.")
	difficulty = SKILL_EASY
/singleton/hierarchy/skill/research/science
	ID = "science"
	name = "Data Scrutiny"
	desc = "The interpretation of survey data, laboratory reports and the records of earlier expeditions."
	levels = list( "Unskilled"			= "You can copy a survey return into the appropriate ledger.",
						"Basic"				= "You can read the broad features of a planetary survey.<br>- You can detect flora, fauna, and atmosphere when scanning exoplanets.",
						"Trained"			= "You can interpret the returns of an orbital survey in detail.<br>- You can determine atmospheric composition, detect artificial structures and analyse tier 6 and 7 samples.",
						"Experienced"		= "You can compare conflicting reports and identify what a second survey needs to establish.<br>- You can analyse samples of tier 8 and above. You have a 20% chance of knowing Seolite script.",
						"Master"		= "You can reconstruct the findings of an expedition from fragmentary records.<br>- Your chance of knowing Seolite script rises to 35%, plus 15 percentage points per rank above Master.")
	difficulty = SKILL_AVERAGE
// Category: Medical

/singleton/hierarchy/skill/medical/medical
	ID = "medical"
	name = "Medicae"
	desc = "The care of the sick and injured. Surgery also draws on Chirurgery."
	levels = list( "Unskilled"			= "You know the contents of a shipboard first aid kit.<br>- You can use basic first aid supplies, including autoinjectors.",
						"Basic"				= "You can give first aid, administer injections and use the ordinary instruments of the infirmary.<br>- You may need a second attempt to attach a handheld IV bag or fit a splint.",
						"Trained"			= "You can attach a handheld IV bag reliably and interpret the infirmary's scanner reports.<br>- You can operate sleepers and body scanners.",
						"Experienced"		= "You can take charge of a casualty ward.<br>- Standard surgery calls for Trained Chirurgery. Delicate work calls for Experienced Chirurgery.",
						"Master"		= "You can assess difficult cases referred by other Medicae.")
	difficulty = SKILL_AVERAGE
/singleton/hierarchy/skill/medical/anatomy
	ID = "anatomy"
	name = "Chirurgery"
	desc = "Human and xenos anatomy, surgical practice and post-mortem examination."
	levels = list( "Unskilled"			= "You have a general idea of the arrangement of bones and organs.",
						"Basic"				= "You can make an incision, clamp bleeders and close a wound.",
						"Trained"			= "You can identify internal injuries and recognise the work of an earlier surgeon.<br>- With Trained Medicae you can repair an artery or a damaged organ.",
						"Experienced"		= "You can undertake delicate operations.<br>- Delicate surgery also calls for Experienced Medicae.",
						"Master"		= "You are accustomed to operating far from a fully equipped theatre.<br>- You can transplant a brain with Experienced Medicae.")
	difficulty = SKILL_AVERAGE
/singleton/hierarchy/skill/medical/chemistry
	ID = "chemistry"
	name = "Chymistry"
	desc = "The work of the dispensary and the identification of its contents. The clinical use of medicines falls under Medicae."
	levels = list( "Unskilled"			= "You recognise the common labels on the dispensary shelves.",
						"Basic"				= "You can assist with routine work in the dispensary.<br>- You can safely use the industrial grinder but lose some ingredients.",
						"Trained"			= "You can fill the ordinary requisitions of a ship's infirmary.<br>- You can fully operate the chem dispenser.<br>- Scans identify more heating and cooling reactions with each point from 10 to 14.",
						"Experienced"		= "You can identify the contents of a poorly labelled container.<br>- With further training you can pick out smaller traces of unfamiliar reagents.",
						"Master"		= "You can give a detailed account of an unfamiliar preparation.<br>- Further training improves your estimates of the quantities present.")
	difficulty = SKILL_AVERAGE
