/datum/job/proc/issue_papers(mob/living/carbon/human/H)
	if(!carry_permit_kit && !length(personal_permits))
		return
	var/obj/item/folder/nt/file = new(H)
	file.SetName("[H.real_name]'s permits")
	for(var/form in personal_permits)
		var/obj/item/paper/administratum/paper = new form(file)
		paper.issue(H.real_name, "Ship's Register")
	if(carry_permit_kit)
		H.equip_to_slot_or_store_or_drop(new permit_stamp(H), slot_in_backpack)
		create_objects_in_loc(file, permit_forms)
	file.update_icon()
	H.equip_to_slot_or_store_or_drop(file, slot_in_backpack)

/datum/atom_creator/permit_kit
	var/job_type

/datum/atom_creator/permit_kit/New(job_type)
	src.job_type = job_type

/datum/atom_creator/permit_kit/create(loc)
	var/datum/job/job = SSjobs.get_by_path(job_type)
	var/stamp_type = job.permit_stamp
	new stamp_type(loc)
	var/obj/item/folder/nt/file = new(loc)
	file.SetName("Blank permits")
	create_objects_in_loc(file, job.permit_forms)
	file.update_icon()

/obj/item/paper/administratum/level5
	name = "Inquisitorial Security Permit"
	info = "<center><b>ORDOS OF THE HOLY INQUISITION</b><hr>INQUISITORIAL CLEARANCE</center><hr>By authority of the Holy Orders of the Emperor's Inquisition, the bearer may inspect all records sealed Lambda and below, including those of the Warrant holder, and requisition the sealed records of the Ordos. Valid only under an Inquisitorial seal."

/obj/item/paper/administratum
	is_copy = FALSE
	var/issued_to
	var/issued_by

/obj/item/paper/administratum/proc/issue(bearer, issuer)
	issued_to = html_encode(bearer)
	update_icon()
	issued_by = html_encode(issuer)
	SetName("[initial(name)] ([issued_to])")
	stamps += "<hr><b>Bearer</b> [issued_to]<br><b>Seal</b> [issued_by], [stationtime2text()]"

/obj/item/paper/administratum/on_update_icon()
	..()
	if(issued_to && !is_copy)
		icon_state = "permit_sealed"

/obj/item/paper/administratum/examine(mob/user, distance)
	. = ..()
	if(distance <= 1)
		if(is_copy)
			to_chat(user, SPAN_WARNING("A facsimile. It carries no valid seal."))
		else if(issued_to)
			to_chat(user, SPAN_NOTICE("Issued to [issued_to] under the seal of [issued_by]."))
		else
			to_chat(user, SPAN_WARNING("This permit has yet to be sealed."))

/obj/item/paper/administratum/proc/can_seal(datum/job/job, obj/item/stamp/seal)
	return !is_copy && !issued_to && job && seal && job.permit_stamp == seal.type && job.permit_forms[type]

/datum/job/proc/permit_issuer(issuer_name, alt_title)
	var/issuer_title = (alt_title in alt_titles) ? alt_title : title
	return "[issuer_name], [issuer_title]"

/obj/item/paper/administratum/can_stamp(mob/living/user, obj/item/tool)
	if(!..())
		return FALSE
	if(!can_seal(user.mind?.assigned_job, tool))
		to_chat(user, SPAN_WARNING("You cannot issue this permit with that seal."))
		return FALSE
	return TRUE

/obj/item/paper/administratum/apply_stamp(mob/living/user, obj/item/tool, x, y)
	var/bearer = sanitizeName(input(user, "Enter the bearer's full name.", name) as null|text, allow_numbers = TRUE)
	if(!bearer || !can_stamp(user, tool))
		return FALSE
	issue(bearer, user.mind.assigned_job.permit_issuer(user.real_name, user.mind.role_alt_title))
	return ..()
