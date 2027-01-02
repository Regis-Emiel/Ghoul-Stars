/datum/job/rogue_trader
	voice_authority = TRUE
	personal_permits = list(/obj/item/paper/administratum/level4, /obj/item/paper/administratum/weapon5)
	permit_stamp = /obj/item/stamp/co
	permit_forms = list(
		/obj/item/paper/administratum/level1 = 2,
		/obj/item/paper/administratum/level2 = 2,
		/obj/item/paper/administratum/level3 = 2,
		/obj/item/paper/administratum/level4 = 2,
		/obj/item/paper/administratum/weapon3 = 4,
		/obj/item/paper/administratum/weapon4 = 3,
		/obj/item/paper/administratum/weapon5 = 2,
		/obj/item/paper/administratum = 2,
		/obj/item/paper/administratum/psyker = 2,
		/obj/item/paper/administratum/abhuman = 2
	)

/datum/job/seneschal
	personal_permits = list(/obj/item/paper/administratum/level3, /obj/item/paper/administratum/weapon4)
	permit_stamp = /obj/item/stamp/xo
	permit_forms = list(
		/obj/item/paper/administratum/level1 = 2,
		/obj/item/paper/administratum/level2 = 2,
		/obj/item/paper/administratum/level3 = 2,
		/obj/item/paper/administratum/weapon3 = 4,
		/obj/item/paper/administratum/weapon4 = 3,
		/obj/item/paper/administratum/abhuman = 2
	)

/datum/job/guard_captain
	personal_permits = list(/obj/item/paper/administratum/level3, /obj/item/paper/administratum/weapon4)
	permit_stamp = /obj/item/stamp/cos
	permit_forms = list(
		/obj/item/paper/administratum/level1 = 2,
		/obj/item/paper/administratum/level2 = 2,
		/obj/item/paper/administratum/weapon3 = 4,
		/obj/item/paper/administratum/weapon4 = 3
	)

/datum/job/enforcer_sergeant
	personal_permits = list(/obj/item/paper/administratum/level2, /obj/item/paper/administratum/weapon4)
	permit_stamp = /obj/item/stamp/brig
	permit_forms = list(
		/obj/item/paper/administratum/level1 = 2,
		/obj/item/paper/administratum/weapon3 = 4
	)

/datum/job/administratum_ordinate
	carry_permit_kit = TRUE
	personal_permits = list(/obj/item/paper/administratum/level2)
	permit_stamp = /obj/item/stamp/sea
	permit_forms = list(
		/obj/item/paper/administratum/level1 = 4
	)

/datum/job/magos_explorator
	carry_permit_kit = TRUE
	voice_authority = TRUE
	receives_ship_notices = TRUE
	personal_permits = list(/obj/item/paper/administratum/level3)
	permit_stamp = /obj/item/stamp/ce
	permit_forms = list(
		/obj/item/paper/administratum/level1 = 2,
		/obj/item/paper/administratum/level2 = 2
	)

/datum/job/magos_biologis
	carry_permit_kit = TRUE
	voice_authority = TRUE
	personal_permits = list(/obj/item/paper/administratum/level3)
	permit_stamp = /obj/item/stamp/cmo
	permit_forms = list(
		/obj/item/paper/administratum/level1 = 2,
		/obj/item/paper/administratum/abhuman = 2
	)

/datum/job/data_smith
	receives_ship_notices = TRUE
	personal_permits = list(/obj/item/paper/administratum/level2)

/datum/job/enforcer
	personal_permits = list(/obj/item/paper/administratum/level2, /obj/item/paper/administratum/weapon4)

/datum/job/guardsman
	personal_permits = list(/obj/item/paper/administratum/level1, /obj/item/paper/administratum/weapon4)

/obj/item/folder/nt/bridge_permits
	name = "Blank permits"

/obj/item/folder/nt/bridge_permits/Initialize()
	. = ..()
	var/datum/job/trader = SSjobs.get_by_path(/datum/job/rogue_trader)
	var/datum/job/ordinate = SSjobs.get_by_path(/datum/job/administratum_ordinate)
	for(var/form in trader.permit_forms)
		if(!ordinate.permit_forms[form])
			new form(src)
	create_objects_in_loc(src, ordinate.permit_forms)
	update_icon()
