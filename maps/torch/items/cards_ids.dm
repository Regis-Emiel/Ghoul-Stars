//Torch ID Cards (they have to be here to make the outfits work, no way around it)

/obj/item/card/id/torch
	name = "identification card"
	desc = "An identification card issued to personnel aboard the Dauntless."
	job_access_type = DEFAULT_JOB_TYPE

/obj/item/card/id/torch/crew/ordinate
	job_access_type = /datum/job/administratum_ordinate

/obj/item/card/id/torch/silver
	desc = "A silver identification card issued to a senior officer of the Dauntless."
	item_state = "silver_id"
	job_access_type = /datum/job/seneschal
	extra_details = list("goldstripe")
	color = "#ccecff"

/obj/item/card/id/torch/silver/seneschal
	name = "Seneschal's key"
	desc = "A long brass key with a pierced bow."
	icon = 'icons/map_project/port/dauntless_credentials.dmi'
	color = null
	icon_state = "seneschal"
	extra_details = null

/obj/item/card/id/torch/silver/bridge
	name = "bridge key"
	desc = "A slender steel key issued to the bridge officers of the Dauntless."
	icon = 'icons/map_project/port/dauntless_credentials.dmi'
	color = null
	icon_state = "bridge"
	extra_details = null
	item_state = "silver_id"
	job_access_type = /datum/job/void_officer

/obj/item/card/id/torch/silver/kroot
	desc = "A silver identification card issued to a senior officer of the Dauntless."
	item_state = "silver_id"
	job_access_type = /datum/job/mercenary
	extra_details = list("goldstripe")
	color = "#ccecff"

/obj/item/card/id/torch/gold
	name = "grand command key"
	desc = "A heavy gilt key bearing the seal of the Rogue Trader."
	icon = 'icons/map_project/port/dauntless_credentials.dmi'
	color = null
	icon_state = "grand"
	item_state = "gold_id"
	job_access_type = /datum/job/rogue_trader

// SolGov Crew and Contractors
/obj/item/card/id/torch/crew
	desc = "An identification card issued to the crew of the Dauntless."
	color = "#d3e3e1"
	job_access_type = /datum/job/deck_scum
	color = "#ccecff"


/obj/item/card/id/torch/contractor
	desc = "An identification card issued to private contractors aboard the Dauntless."
	job_access_type = DEFAULT_JOB_TYPE
	color = COLOR_GRAY80


/obj/item/card/id/torch/silver/medical
	name = "Medicae command key"
	desc = "A brass key with a red cross on a white enamel plate."
	icon = 'icons/map_project/port/dauntless_credentials.dmi'
	color = null
	icon_state = "biologis"
	extra_details = null
	job_access_type = /datum/job/magos_biologis
	detail_color = COLOR_PALE_BLUE_GRAY

/obj/item/card/id/torch/crew/medical
	name = "Medicae pass"
	desc = "A white identification pass with a red stripe and a blue seal."
	icon = 'icons/map_project/port/dauntless_credentials.dmi'
	color = null
	icon_state = "id_medbay"
	job_access_type = /datum/job/medicae
	detail_color = COLOR_PALE_BLUE_GRAY

/obj/item/card/id/torch/crew/medical/senior
	job_access_type = /datum/job/pharmacologis

/obj/item/card/id/torch/crew/medical/senior/hosp
	job_access_type = /datum/job/sister_hospitaller

/obj/item/card/id/torch/contractor/medical
	job_access_type = /datum/job/medicae
	detail_color = COLOR_PALE_BLUE_GRAY

/obj/item/card/id/torch/contractor/medical/senior
	job_access_type = /datum/job/juniormedicae

/obj/item/card/id/torch/contractor/chemist
	job_access_type = /datum/job/pharmacologis
	detail_color = COLOR_PALE_BLUE_GRAY

/obj/item/card/id/torch/crew/medical/counselor
	name = "identification card"
	desc = "An identification card issued to the crew of the Dauntless."
	icon = 'icons/obj/tools/card.dmi'
	icon_state = "base"
	color = "#ccecff"
	job_access_type = /datum/job/rogue_guest

/obj/item/card/id/torch/contractor/medical/counselor
	job_access_type = /datum/job/rogue_guest

/obj/item/card/id/torch/silver/security
	name = "Guard command key"
	desc = "A brass key with a ribbed red grip."
	icon = 'icons/map_project/port/dauntless_credentials.dmi'
	color = null
	icon_state = "guard"
	extra_details = null
	job_access_type = /datum/job/guard_captain
	detail_color = "#e00000"

/obj/item/card/id/torch/crew/security
	name = "Guard identification tags"
	desc = "A pair of stamped metal tags on a short chain."
	icon = 'icons/map_project/port/dauntless_credentials.dmi'
	color = null
	icon_state = "guard_tags"
	job_access_type = /datum/job/guardsman
	detail_color = "#e00000"

/obj/item/card/id/torch/crew/security/enforcer_sgt
	name = "Enforcer identification"
	desc = "A black pass with red contacts and a gold stripe."
	icon_state = "id_sec_senior"
	job_access_type = /datum/job/enforcer_sergeant

/obj/item/card/id/torch/crew/security/forensic
	name = "Enforcer identification"
	desc = "A black pass with a row of red contacts."
	icon_state = "id_sec"
	job_access_type = /datum/job/enforcer


/obj/item/card/id/torch/silver/engineering
	name = "Mechanicus command key"
	desc = "A brass key set into a black and yellow casing."
	icon = 'icons/map_project/port/dauntless_credentials.dmi'
	color = null
	icon_state = "explorator"
	extra_details = null
	job_access_type = /datum/job/magos_explorator
	detail_color = COLOR_SUN

/obj/item/card/id/torch/crew/engineering
	name = "work pass"
	desc = "A metal work pass with three exposed contacts."
	icon = 'icons/map_project/port/dauntless_credentials.dmi'
	color = null
	icon_state = "id_cargo"
	job_access_type = /datum/job/bondsman
	detail_color = COLOR_SUN

/obj/item/card/id/torch/crew/engineering/priest
	name = "Mechanicus pass"
	desc = "A brass-edged pass bearing the mark of the Mechanicus."
	icon_state = "id_tech"
	job_access_type = /datum/job/tech_priest

/obj/item/card/id/torch/crew/engineering/senior
	name = "Mechanicus pass"
	desc = "A gold-striped pass bearing the mark of the Mechanicus."
	icon_state = "id_tech_senior"
	job_access_type = /datum/job/data_smith

/obj/item/card/id/torch/contractor/engineering
	job_access_type = /datum/job/tech_priest
	detail_color = COLOR_SUN

/obj/item/card/id/torch/contractor/engineering/roboticist
	job_access_type = /datum/job/roboticist


/obj/item/card/id/torch/crew/supply/noble_guest
	job_access_type = /datum/job/noble_guest
	detail_color = COLOR_BROWN
	extra_details = list("onegoldstripe")

/obj/item/card/id/torch/crew/supply
	job_access_type = /datum/job/pilgrim
	detail_color = COLOR_BROWN

/obj/item/card/id/torch/contractor/supply
	job_access_type = /datum/job/pilgrim
	detail_color = COLOR_BROWN

/obj/item/card/id/torch/crew/service //unused
	job_access_type = DEFAULT_JOB_TYPE
	detail_color = COLOR_CIVIE_GREEN

/obj/item/card/id/torch/crew/service/chief_steward
	job_access_type = /datum/job/qm
	extra_details = list("onegoldstripe")

/obj/item/card/id/torch/crew/service/janitor
	job_access_type = /datum/job/chamber_assistant

/obj/item/card/id/torch/crew/service/magister
	job_access_type = /datum/job/chamber_magister

/obj/item/card/id/torch/crew/service/chaplain
	job_access_type = /datum/job/chaplain_militant

/obj/item/card/id/torch/contractor/service //unused
	job_access_type = DEFAULT_JOB_TYPE
	detail_color = COLOR_CIVIE_GREEN


/obj/item/card/id/torch/crew/representative
	job_access_type = /datum/job/mercenary
	detail_color = COLOR_COMMAND_BLUE

/obj/item/card/id/torch/crew/sea
	job_access_type = /datum/job/sea
	detail_color = COLOR_COMMAND_BLUE
	extra_details = list("onegoldstripe")

/obj/item/card/id/torch/crew/bridgeofficer
	job_access_type = /datum/job/void_officer
	detail_color = COLOR_COMMAND_BLUE

/obj/item/card/id/torch/crew/pathfinder
	job_access_type = /datum/job/pathfinder
	detail_color = COLOR_PURPLE
	extra_details = list("onegoldstripe")

/obj/item/card/id/torch/crew/explorer
	job_access_type = /datum/job/explorer
	detail_color = COLOR_PURPLE

/obj/item/card/id/torch/crew/pilot
	job_access_type = /datum/job/shuttle_pilot
	detail_color = COLOR_PURPLE

// EC Science
/obj/item/card/id/torch/silver/research
	job_access_type = /datum/job/rd
	detail_color = COLOR_RESEARCH
	color = COLOR_WHITE

/obj/item/card/id/torch/crew/research
	desc = "An identification card for the laboratories aboard the Dauntless."
	job_access_type = /datum/job/scientist_assistant
	detail_color = COLOR_RESEARCH

/obj/item/card/id/torch/crew/research/senior_scientist
	job_access_type = /datum/job/senior_scientist
	extra_details = list("onegoldstripe")

/obj/item/card/id/torch/crew/research/scientist
	job_access_type = /datum/job/scientist

//Necromundan and Passengers

/obj/item/card/id/torch/passenger
	desc = "A card issued to passengers aboard the Dauntless."
	job_access_type = DEFAULT_JOB_TYPE
	detail_color = COLOR_PAKISTAN_GREEN

/obj/item/card/id/torch/passenger/research
	desc = "An identification card issued to Imperial personnel aboard the Dauntless."
	job_access_type = /datum/job/scientist_assistant
	detail_color = COLOR_BOTTLE_GREEN

/obj/item/card/id/torch/passenger/research/senior_scientist
	job_access_type = /datum/job/senior_scientist
	extra_details = list("onegoldstripe")

/obj/item/card/id/torch/passenger/research/nt_pilot
	job_access_type = /datum/job/shuttle_pilot

/obj/item/card/id/torch/passenger/research/scientist
	job_access_type = /datum/job/scientist

/obj/item/card/id/torch/passenger/research/mining
	job_access_type = null
	access = list(access_dauntless, access_mechanicus)

/obj/item/card/id/torch/passenger/corporate
	color = COLOR_BOTTLE_GREEN
	detail_color = COLOR_OFF_WHITE

/obj/item/card/id/torch/passenger/corporate/liaison
	job_access_type = /datum/job/liaison
	extra_details = list("onegoldstripe")

//Merchant
/obj/item/card/id/torch/merchant
	desc = "An identification card recording the bearer's right to trade aboard the Dauntless."
	job_access_type = /datum/job/merchant
	color = COLOR_OFF_WHITE
	detail_color = COLOR_BEIGE

/obj/item/card/id/torch/silver/household
	name = "household key"
	desc = "A silver key bearing the seal of the Grand Suzerain."
	icon = 'icons/map_project/port/dauntless_credentials.dmi'
	icon_state = "bridge"
	item_state = "silver_id"
	extra_details = null
	color = null
	job_access_type = /datum/job/household/knight

/obj/item/card/id/torch/silver/household/retainer
	job_access_type = /datum/job/household/retainer
