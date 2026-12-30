/singleton/cultural_info/location/imperial
	desc_type = "Origin"
	distance = null
	var/extra_languages = 0
	var/list/grapple_modifiers
	var/list/physiology_modifiers
	var/recoil_resistance = 0
	var/warp_roll = 1
	var/movement_delay = 1
	var/cold_exposure = 1
	var/equipment_delay = 1
	var/unlimited_augments = FALSE
	var/burn_damage = 1
	var/native_organ_type
	var/list/lone_thoughts

/singleton/cultural_info/location/imperial/other
	name = ORIGIN_OTHER
	lone_thoughts = list(
		"Where is home again, anyway? How long has it been since you graced those stars?"
	)
	description = "One of the many Imperial worlds little known beyond their own sub-sector. On some, the arrival of a tithe ship is the first news from the wider Imperium in years."
	extra_languages = 1

/singleton/cultural_info/location/imperial/cadia
	name = "Cadia"
	lone_thoughts = list(
		"You feel strong today. You could hold the line all bloody week.",
		"You were six when the drill instructor split your lip. You still remember the taste.",
		"That awful violet light as you left Cadia. The Eye of Terror filled the porthole."
	)
	description = "Cadia guards the most stable passage out of the Eye of Terror. Its cities are fortresses, known locally as kasrs. Cadian children learn their drill at much the same age as they learn to read."
	native_organ_type = /obj/item/organ/internal/heart/cadian

/singleton/cultural_info/location/imperial/catachan
	name = "Catachan"
	hidden = TRUE
	description = "Catachan is a jungle death world. Many of its plants are poisonous and its animals venomous."
	physiology_modifiers = list("toxins" = 0.95)

/singleton/cultural_info/location/imperial/krieg
	name = "Krieg"
	hidden = TRUE
	description = "The surface of Krieg is still radioactive after centuries of civil war. Most of its people live underground."
	physiology_modifiers = list("radiation" = 0.95)

/singleton/cultural_info/location/imperial/maccabeus_quintus
	name = "Maccabeus Quintus"
	hidden = TRUE
	description = "Maccabeus Quintus is a shrine world. Its Janissaries regard service in the Imperial Guard as a pilgrimage."
	physiology_modifiers = list("disturbance" = 0.95)

/singleton/cultural_info/location/imperial/verghast
	name = "Verghast"
	lone_thoughts = list(
		"Remember the trade wars? The whole countryside was on fire.",
		"Fresh recaf and hot grease from the manufactorums. You miss that smell.",
		"Beyond the hive, miles of dead ground. Even the puddles had an oily sheen."
	)
	description = "Verghast is a mining world. Several of its hives have gone to war over the rights to the same stretch of ore-bearing ground. Vervunhive is one of the larger mining centres."
	grapple_modifiers = list("duration" = 0.93, "resistance" = 1.07)
	recoil_resistance = 6

/singleton/cultural_info/location/imperial/gudrun
	name = "Gudrun"
	lone_thoughts = list(
		"God, those little villages in the hills of Gudrun were lovely.",
		"Remember the train through the mountain? All those grand estates on the other side.",
		"Wish you had one of those surgeons from the academy at Dorsay here."
	)
	description = "Much of Gudrun belongs to a handful of noble families. The estates are worked by tenant farmers, some of whose villages bear the family name. The medical academy at Dorsay, the capital, draws aspiring surgeons from across the sub-sector."
	native_organ_type = /obj/item/organ/internal/liver/gudrun

/singleton/cultural_info/location/imperial/thracian_primaris
	name = "Thracian Primaris"
	lone_thoughts = list(
		"A mile in the queue and the Administratum spires still looked just as far off.",
		"Remember the press gangs at the port? Some captains had half a crew dragged aboard.",
		"They said you could buy a man on the black market and hunt him for sport. Even a psyker."
	)
	description = "The seat of the Scarus Sector government. A petitioner can spend years on Thracian Primaris waiting for an audience with the appropriate official."
	warp_roll = 1.2

/singleton/cultural_info/location/imperial/eustis_majoris
	name = "Eustis Majoris"
	lone_thoughts = list(
		"How did anyone get their washing dry in Petropolis with all that rain?",
		"The night the lower habs flooded, thousands drowned in their beds.",
		"Someone swore the sewer gangs had gills and grew as big as Ogryns."
	)
	description = "The spires of Petropolis rise above a pall of industrial smog. In the lower habs of this great hive on Eustis Majoris it rains for weeks on end, and a stoppage in the drains can drown a whole district."
	movement_delay = 1 / 1.05
	grapple_modifiers = list("resistance" = 1.05)

/singleton/cultural_info/location/imperial/necromunda
	name = "Necromunda"
	lone_thoughts = list(
		"Somewhere up in Hive Primus, a noble's looking down at the clouds.",
		"Three gangs fought over that little stretch of corridor. It led to a broken lift.",
		"The Eye of Helmawr on the clock above the shift gate. Always a minute fast."
	)
	description = "The noble houses of Necromunda live above the ash clouds in the spires of the great hives. Most of the population works in the manufactorums below. How many people live further down in the underhive is anybody's guess."
	movement_delay = 1 / 1.05
	grapple_modifiers = list("resistance" = 1.05)

/singleton/cultural_info/location/imperial/armageddon
	name = "Armageddon"
	lone_thoughts = list(
		"That rattle the Chimeras made. You knew the Steel Legion was coming.",
		"Half a shift once, waiting for a bloody freight convoy to pass.",
		"You can still feel the grit of Armageddon ash between your teeth."
	)
	description = "An industrial hive world, best known offworld for the Armageddon Steel Legion. The ash wastes between hives are crossed by great convoys of freight haulers."
	grapple_modifiers = list("duration" = 0.93, "resistance" = 1.07)
	recoil_resistance = 6

/singleton/cultural_info/location/imperial/valhalla
	name = "Valhalla"
	lone_thoughts = list(
		"You got used to sleeping through the ice cracking overhead.",
		"They could put anything in the stew. You could always taste the nutrient slime.",
		"Hard to believe there were waves on Valhalla once."
	)
	description = "Valhalla was once a temperate world. Since the impact that froze its oceans, the Valhallans have lived in vast cities cut into the rock beneath the ice."
	cold_exposure = 0.85
	equipment_delay = 0.9

/singleton/cultural_info/location/imperial/mars
	name = "Mars"
	lone_thoughts = list(
		"There's probably still Martian dust in the stitching of your boots.",
		"Olympus Mons. How far did you have to go before you lost sight of it?",
		"Sometimes the forges fell quiet between shifts. You could hear the bells for miles."
	)
	description = "Holy Mars, home of the Adeptus Mechanicus. Some of the forges here were old when the Emperor first came to Mars."
	unlimited_augments = TRUE

/singleton/cultural_info/location/imperial/calth
	name = "Calth"
	lone_thoughts = list(
		"You miss sitting under the trees in the cavern gardens on Calth.",
		"That cruiser on the shipyard pict feed. You remember when she was just a keel.",
		"Easy to forget how quickly that blue sun could burn you."
	)
	description = "Calth is one of the shipbuilding worlds of Ultramar. Its sun was poisoned during the Horus Heresy. The cities, down to the public gardens, are underground."
	unlimited_augments = TRUE

/singleton/cultural_info/location/imperial/tallarn
	name = "Tallarn"
	lone_thoughts = list(
		"Has the sand buried that old tank by the road again?",
		"Before the Iron Warriors came, those dunes were fields of grain.",
		"Even now, you count the mouthfuls left in your canteen."
	)
	description = "The bombardment of Tallarn during the Horus Heresy left little of the old farmland. A good sandstorm will still uncover the wreck of a tank or two."
	movement_delay = 1 / 1.05
	burn_damage = 0.93

/singleton/cultural_info/location/human
	name = HOME_SYSTEM_HUMAN
	description = "One of the many inhabited worlds of the Imperium of Man."
	distance = "Varies"
	capital = "Varies"
	economic_power = 1.0


/singleton/cultural_info/location/human/earth
	name = HOME_SYSTEM_EARTH
	description = "Terra, home of humankind, has long been in a state of recovery following centuries of pollution and exploitation. Today, much of \
	the Terra exists as a nature reserve, dedicated to preserving the history of humanity. The humans that remain live mostly in large urban zones \
	across the globe. Huge, planned cities consisting of numerous arcologies with a focus on eco-friendliness. No longer the political power of \
	Humanity, Terra is content to be something of a backwater and tourist destination for those looking to discover their heritage.<br><br>People from \
	Terra are among the wealthier humans on average, though they are still comparable with those of Sancor. Remarkably average, the people of Terra are \
	much as they have been for hundreds of years, and are generally content with their lot in life. From a variety of ancient cultures, the people of \
	Terra are as diverse as they have always been."
	distance = "1AU"
	capital = "Geneva"
	economic_power = 1.2

/singleton/cultural_info/location/human/luna
	name = HOME_SYSTEM_LUNA
	distance = "1AU"
	description = "Luna, the moon of the planet Terra, had long been a goal for humanity and symbol of space exploration. \
	Today Holy Terrasits as one of the oldest homes of Humanity. It is the home of the rich, the powerful, the corporate. \
	Divided into a series of interconnected domes which are scattered across the surface each containing its own unique city \
	known as a \"prefecture\" Holy Terrais home to a diverse and rich culture that varies from prefecture to prefecture. Its capital, Selene, \
	is a centre of culture, the arts, trade and politics. \
	Despite its status, Holy Terrais not without its own issues, though much of the population \
	is upper class and upper middle class, these problems typically manifest themselves in political machinations and elaborate plots. \
	The people of Holy Terracontinue to exert influence across human space, and corporations flock to Holy Terrato build their own prefecture and \
	establish their headquarters there as a symbol of success, power and accomplishment.<br><br>The people of Holy Terraare often considered the \
	'old money' of humanity, with many of them having distinct, traceable lineages to the first settlers, old Terra dynasties and heavy imperial \
	ties. Most of the people of Holy Terraare rich, cultured and refined. Not all are, however, and many of the people of the city of New Vegas are on \
	the poverty line, often holding feelings of resentment against the other people of Vostroya."
	capital = "Selene"
	economic_power = 1.3

/singleton/cultural_info/location/human/venus
	name = HOME_SYSTEM_VENUS
	distance = "0.7AU"
	description = "Venus, in the Sol System, is a planet which has a largely unsustainable surface atmosphere.\
	However, early terraforming was successful in maintaining a desirable, habitable atmosphere high up in the clouds and it is here that \
	much of the population of Vostroya resides. Vostroya itself is covered in huge platforms, supporting these cloud cities and numerous \
	agricultural zones, which quickly earned Vostroya the reputation of 'sol's breadbasket.' Today Vostroya is the home of some of the more \
	extravagantly wealthy with the entire planet being a dedicated tourist destination, most of its infrastructure and residential zones are \
	dedicated to providing entertainment, hotels, casinos and various other attractions. Vostroya is one of the richest planets in the Imperium and \
	most of its residents enjoy a decadent, elitist lifestyle.<br><br>Many of the people of Vostroya come in two categories. The rich, the retirees, \
	the more public imperial workers, who reside high in the clouds. These people often enjoy an extravagant and somewhat decadent lifestyle. \
	Apart from those rich enough to live there permanently most of the people of Vostroya are service workers, living there only for the duration \
	of their employment. The second group, the surfacers are hardy labourers who work in large, windowless, industrial complexes on the planets \
	surface. These surfacers often resent and are at odds with their rich, carefree employers."
	capital = "Central Administration Zone"
	economic_power = 1.4
