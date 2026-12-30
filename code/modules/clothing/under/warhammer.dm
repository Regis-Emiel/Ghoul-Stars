
// ASTRA MILITARUM STUFF

/obj/item/clothing/under/rank/maccabian
	name = "Maccabian Battle Uniform"
	desc = "The heavy cloth of this Janissary's uniform smells of holy oil and incense."
	icon_state = "maccabian"
	item_state = "maccabian"
	worn_state = "maccabian"
	min_cold_protection_temperature = T0C - 10
	cold_protection = UPPER_TORSO | LOWER_TORSO | LEGS | ARMS

/obj/item/clothing/under/rank/maccabian/medic
	desc = "A Maccabian uniform with medicae markings. The smell of incense clings to the cloth."
	icon_state = "maccabianm"
	item_state = "maccabianm"
	worn_state = "maccabianm"

/obj/item/clothing/under/rank/maccabian/sergeant
	desc = "A Janissary's uniform bearing the stripes of a sergeant. The cuffs are dark with anointing oil."
	icon_state = "maccabians"
	item_state = "maccabians"
	worn_state = "maccabians"

/obj/item/clothing/under/rank/krieg_uniform
	name = "Krieg battle uniform"
	desc = "Thick, hard-wearing fatigues issued to the Death Korps of Krieg."
	icon_state = "krieg"
	item_state = "krieg"
	worn_state = "krieg"
	min_cold_protection_temperature = T0C - 15
	cold_protection = UPPER_TORSO | LOWER_TORSO | LEGS | ARMS

/obj/item/clothing/under/cadian_uniform
	name = "guard uniform"
	desc = "Standard fatigues of the Cadian Shock Troops."
	icon_state = "guard"
	item_state = "guard"
	min_cold_protection_temperature = T0C
	cold_protection = FULL_TORSO | LEGS | ARMS

/obj/item/clothing/under/rank/valhallan_uniform
	name = "Valhallan uniform"
	min_cold_protection_temperature = T0C - 40
	desc = "A Valhallan winter uniform lined with the fur of a native predator."
	icon_state = "krieg"
	item_state = "krieg"
	worn_state = "krieg"
	cold_protection = UPPER_TORSO | LOWER_TORSO | LEGS | ARMS

/obj/item/clothing/under/rank/catachan
	name = "Catachan shorts"
	desc = "A pair of Catachan fatigue trousers cut off well above the knee."
	icon_state = "camopants"
	min_cold_protection_temperature = T0C + 15
	item_state = "camopants"
	worn_state = "camopants"
	cold_protection = LOWER_TORSO

/obj/item/clothing/under/rank/krieg_uniform/commissar
	name = "commissar's Dress Uniform"
	desc = "The dress uniform of the Officio Prefectus, tailored in the Krieg fashion."
	icon_state = "kriegissar"
	item_state = "kriegissar"
	worn_state = "kriegissar"

// Astartes

/obj/item/clothing/under/astartes/bodysuit
	name = "Astartes Bodysuit"
	desc = "A close-fitting suit worn beneath Astartes power armour. Openings in the fabric leave the Black Carapace sockets clear."
	icon_state = "swatunder"
	worn_state = "swatunder"
	siemens_coefficient = 0.9

// Adepta Sororitas

/obj/item/clothing/under/guard/uniform/sisterofbattle
	name = "Adepta Sororitas Bodysuit"
	desc = "A padded body suit worn beneath the power armour of the Adepta Sororitas."
	siemens_coefficient = 0.9

/obj/item/clothing/under/guard/uniform/sisterofbattle/repentia
	name = "Faith of the Repentia"
	desc = "Penitential wrappings of a Sister Repentia. The Emperor protects."
	icon_state = "repentia_nude"
	worn_state = "repentia_nude"
	siemens_coefficient = 0.9

/obj/item/clothing/under/guard/uniform/sisterofbattle/zealot
	name = "Robes of the Faithful"
	desc = "The plain robes of a penitent. A short prayer is sewn inside the collar."
	icon_state = "zealot"
	worn_state = "zealot"
	siemens_coefficient = 0.9

/obj/item/clothing/under/voidofficer
	name = "officer's underlayers"
	desc = "Voluminous underclothes of the sort worn by a void officer."
	icon_state = "combat"
	item_state = "bl_suit"
	worn_state = "combat"

/obj/item/clothing/under/necron
	name = "Necrodermis Skin"
	desc = "A thin layer of Necrodermis making up the skin of a Necron."
	icon_state = "golem"
	worn_state = "golem"
	siemens_coefficient = 0.1
	cold_protection = UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS|HANDS|FEET
	unacidable = 1
	canremove = 0


//pilgrim stuff
/obj/item/clothing/under/rank/penitent
	desc = "A plain work suit of the cheapest cloth the hive mills produce."
	name = "simple jumpsuit"
	icon_state = "jumpsuitdown"
	item_state = "jumpsuitdown"
	worn_state = "jumpsuitdown"

/obj/item/clothing/under/rank/kroot
	desc = "The cloth has been torn and knotted back together in several places."
	name = "Kroot robes"
	icon_state = "scoutoutfit"
	item_state = "scoutoutfit"
	worn_state = "scoutoutfit"
	cold_protection = UPPER_TORSO | LOWER_TORSO | LEGS | FEET | ARMS | HANDS

/obj/item/clothing/under/rank/skitarii
	desc = "An extensively augmented body fitted for service in the legions of the Mechanicus."
	name = "Skitarii body"
	icon_state = "skit"
	item_state = "skit"
	worn_state = "skit"
	canremove = 0
	unacidable = 1
	cold_protection = UPPER_TORSO | LOWER_TORSO | LEGS | FEET | ARMS | HANDS

/obj/item/clothing/under/rank/ork // only using this one atm
	species_restricted = list(SPECIES_ORK)
	desc = "A patchwork of rags, stiff with dirt and old blood."
	name = "Ork rags"
	icon_state = "ork_clothes"
	item_state = "ork_clothes"
	worn_state = "ork_clothes"

	cold_protection = UPPER_TORSO | LOWER_TORSO | LEGS | FEET | ARMS | HANDS

/obj/item/clothing/under/rank/ork/two
	icon_state = "orkpants"
	item_state = "orkpants"
	worn_state = "orkpants"

/obj/item/clothing/under/rank/ork/three
	icon_state = "squighide"
	item_state = "squighide"
	worn_state = "squighide"

/obj/item/clothing/under/rank/victorian
	name = "casual uniform"
	desc = "Plain clothes for a watch off duty."
//	has_sensor = SUIT_NO_SENSORS
	icon_state = "vest"
	item_state = "vest"
	worn_state = "vest"
	cold_protection = UPPER_TORSO | LOWER_TORSO | LEGS | FEET | ARMS | HANDS

/obj/item/clothing/under/rank/victorian/blred
	icon_state = "vestblred"
	item_state = "vestblred"
	worn_state = "vestblred"

/obj/item/clothing/under/rank/victorian/redbl
	icon_state = "vestredbl"
	item_state = "vestredbl"
	worn_state = "vestredbl"

/obj/item/clothing/under/rank/victorian/grey
	icon_state = "vestg"
	item_state = "vestg"
	worn_state = "vestg"

/obj/item/clothing/under/rank/victorian/black
	icon_state = "vestb"
	item_state = "vestb"
	worn_state = "vestb"

/obj/item/clothing/under/rank/victorian/blackdress
	icon_state = "blackdress"
	name = "fancy dress"
	desc = "A well-cut dress with a neatly finished hem."
	item_state = "blackdress"
	worn_state = "blackdress"

/obj/item/clothing/under/rank/victorian/reddress
	icon_state = "reddress"
	name = "fancy dress"
	desc = "A dress of fine cloth, carefully taken in at the waist."
	item_state = "reddress"
	worn_state = "reddress"

/obj/item/clothing/under/rank/chief_engineer
	desc = "A high-visibility work suit of the Mechanicus. A thin layer of shielding gives some protection from radiation."
	name = "Magos's jumpsuit"
	icon_state = "chiefengineer"
	item_state = "g_suit"
	worn_state = "chief"
	unacidable = 1
	armor = list(melee = 0, bullet = 0, laser = 0,energy = 0, bomb = 0, bio = 0, rad = 10) // need to code in tech priests underuniforms since they arent in 40k

/obj/item/clothing/under/rank/atmospheric_technician
	gender_icons = 1
	desc = "A Tech-Priest's work suit for tending the ship's air supply."
	name = "Tech-Priest's jumpsuit"
	icon_state = "atmos"
	item_state = "atmos_suit"
	worn_state = "atmos"

/obj/item/clothing/under/rank/engineer
	gender_icons = 1
	desc = "An orange Mechanicus work suit with a thin radiation-resistant lining."
	name = "Tech-Priest's jumpsuit"
	icon_state = "engine"
	item_state = "engi_suit"
	worn_state = "engine"
	armor = list(melee = 0, bullet = 0, laser = 0,energy = 0, bomb = 0, bio = 0, rad = 7)

/obj/item/clothing/under/ogryn/jumpsuit
	name = "Ogryn-Sized Fatigues"
	desc = "A vast set of fatigues. The cloth is stained and reeks of stale sweat."
	icon = 'icons/mob/32x40/uniforms.dmi'
	item_icons = list(slot_w_uniform_str = 'icons/mob/32x40/uniforms.dmi')
	icon_state = "ogryn_full_s"
	worn_state = "ogryn_full_s"
	species_restricted = list(SPECIES_OGRYN)
	siemens_coefficient = 0.9


//Putting all the 40k stuff down below here.
/obj/item/clothing/under/inquisitor
	name = "inquisitor's suit"
	desc = "A finely tailored suit with the marks of the Inquisition worked into the cloth."
	icon_state = "uni-church"
	worn_state = "uni-church"
	item_state = "uni-church"

/obj/item/clothing/under/rt
	name = "trader's garb"
	desc = "A voidfarer's clothes cut from expensive cloth. The stitching is as fine on the inside as it is on the outside."
	icon_state = "rtc"
	item_state = "rtc"
	worn_state = "rtc"

/obj/item/clothing/under/guard/uniform
	name = "trooper uniform"
	desc = "Guard issue fatigues of hard-wearing cloth."
	icon_state = "guard"
	item_state = "guard"
	worn_state = "guard"
	siemens_coefficient = 0.9

/obj/item/clothing/under/guard/renegadeuniform
	name = "renegade militia uniform"
	desc = "A Munitorum uniform with the Imperial insignia carefully unpicked."
	icon_state = "rm_uniform"
	item_state = "rm_uniform"

/obj/item/clothing/under/guard/uniform/scion
	name = "Tempestus Scion Undersuit"
	desc = "An armoured undersuit issued to Tempestus Scions."
	icon_state = "ScionUndersuit"
	item_state = "scionundersuit"
	cold_protection = UPPER_TORSO | LOWER_TORSO | LEGS | ARMS


/obj/item/clothing/under/grot
	name = "Small rags"
	desc = "A handful of rags stitched together to fit a Grot."
	icon_state = "Grotrags"
	item_state = "Grotrags"

/obj/item/clothing/under/grot/grc
	name = "Expensive revolutionary suit"
	desc = "A very fine suit by Grot standards. Somebody else must have paid for it."
	icon_state = "GRCrags"
	item_state = "GRCrags"
