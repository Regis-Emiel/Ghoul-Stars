/*	Note from Carnie:
		The way datum/mind stuff works has been changed a lot.
		Minds now represent IC characters rather than following a client around constantly.

	Guidelines for using minds properly:

	-	Never mind.transfer_to(ghost). The var/current and var/original of a mind must always be of type mob/living!
		ghost.mind is however used as a reference to the ghost's corpse

	-	When creating a new mob for an existing IC character (e.g. cloning a dead guy or borging a brain of a human)
		the existing mind of the old mob should be transfered to the new mob like so:

			mind.transfer_to(new_mob)

	-	You must not assign key= or ckey= after transfer_to() since the transfer_to transfers the client for you.
		By setting key or ckey explicitly after transfering the mind with transfer_to you will cause bugs like DCing
		the player.

	-	IMPORTANT NOTE 2, if you want a player to become a ghost, use mob.ghostize() It does all the hard work for you.

	-	When creating a new mob which will be a new IC character (e.g. putting a shade in a construct or randomly selecting
		a ghost to become a xeno during an event). Simply assign the key or ckey like you've always done.

			new_mob.key = key

		The Login proc will handle making a new mob for that mobtype (including setting up stuff like mind.name). Simple!
		However if you want that mind to have any special properties like being a traitor etc you will have to do that
		yourself.

*/

/datum/mind
	var/key
	var/name				//replaces mob/var/original_name
	var/mob/living/current
	var/mob/living/original	//TODO: remove.not used in any meaningful way ~Carn. First I'll need to tweak the way silicon-mobs handle minds.
	var/active = 0

	var/assigned_role
	var/special_role
	var/antagonist_ambition

	var/role_alt_title

	var/datum/job/assigned_job

	var/list/datum/objective/objectives = list()
	var/list/datum/objective/special_verbs = list()

	var/has_been_rev = 0//Tracks if this mind has been a rev or not

	var/faction 			//associated faction
	var/created_purestrain_as_hybrid = FALSE
	var/datum/genestealer/genestealer

	///String. Last spoken message.
	var/last_words

	var/rev_cooldown = 0

	// the world.time since the mob has been brigged, or -1 if not at all
	var/brigged_since = -1

	//put this here for easier tracking ingame
	var/datum/money_account/initial_account

	var/list/initial_email_login = list("login" = "", "password" = "")

	var/list/known_mobs
	var/list/remembered_covers
	var/list/conflicting_claims
	var/list/introduced_names
	var/list/investigation_rolls
	var/list/known_voices
	var/list/unfamiliar_voices
	var/list/personal_training
	var/seolite_roll

/datum/mind/New(key)
	seolite_roll = rand(1, 100)
	src.key = key
	..()

/datum/mind/Destroy()
	QDEL_NULL(study)
	QDEL_NULL_LIST(memories)
	SSticker.minds -= src
	. = ..()

/datum/mind/proc/transfer_to(mob/living/new_character, possession_transfer = FALSE)
	if(!istype(new_character))
		to_world_log("## DEBUG: transfer_to(): Some idiot has tried to transfer_to() a non mob/living mob. Please inform Carn.")
		return FALSE
	if(!possession_transfer && current != new_character && !prepare_possession_transfer(new_character))
		return FALSE
	if(current)					//remove ourself from our old body's mind variable
		if(genestealer)
			current.leave_brood_body()
		if(current != new_character)
			leave_chaos_body()
		current.mind = null
		if(study?.points)
			current.skillset?.on_levels_change()

		SSnano.user_transferred(current, new_character) // transfer active NanoUI instances to new user
	var/refresh_study = study?.points || new_character.mind?.study?.points
	if(new_character.mind)		//remove any mind currently in our new body's mind variable
		if(new_character.mind.genestealer)
			new_character.leave_brood_body()
		new_character.mind.leave_chaos_body()
		new_character.mind.current = null

	if(!possession_transfer)
		if(!new_character.skillset.skills_transferable)
			remember_training(current?.skillset)
		new_character.skillset.obtain_from_mob(current)
		restore_training(new_character.skillset)

	current = new_character		//link ourself to our new body
	new_character.mind = src	//and link our new body to ourself
	if(refresh_study)
		new_character.skillset?.on_levels_change()

	if(chaos_oath && ishuman(new_character))
		var/mob/living/carbon/human/H = new_character
		H.refresh_chaos_benefits()
		if(chaos_oath.patron && H.faction != chaos_oath.patron.faction)
			H.last_faction = H.faction
			H.faction = chaos_oath.patron.faction
		if(is_bloodpact())
			H.verbs |= /mob/living/carbon/human/proc/bloodpact_rites
		else
			H.verbs |= /mob/living/carbon/human/proc/chaos_rites

	if(learned_spells && length(learned_spells))
		restore_spells(new_character)

	if(genestealer)
		new_character.make_genestealer()

	if(active)
		new_character.key = key		//now transfer the key to link the client to our new body

/datum/mind/proc/admin_conversion_options()
	var/list/options = list()
	var/mob/living/carbon/human/H = current
	if(GAME_STATE != RUNLEVEL_GAME || !check_rights(R_ADMIN, FALSE) || !istype(H) || QDELETED(H) || H.mind != src || H.stat == DEAD || (H.status_flags & NO_ANTAG))
		return options
	if(H.admin_body_locked())
		return options
	var/unaffiliated = !genestealer && !chaos_oath && !has_conversion_conflict()
	if(unaffiliated && GLOB.chimera.can_transform(H, src, admin_override = TRUE))
		options["chimera"] = "Make Chimera"
	if(istype(SSticker.mode, /datum/game_mode/genestealer) && !GLOB.genestealers.can_become_antag_detailed(src, TRUE))
		if(genestealer)
			if(genestealer.purestrain_eligible && GLOB.genestealers.is_antagonist(src) && !H.is_purestrain() && H.has_genestealer_powers())
				options["purestrain"] = "Evolve into Purestrain"
		else if(unaffiliated && H.get_organ(BP_GROIN))
			options["hybrid"] = "Make Hybrid"
	if(unaffiliated && !H.isSynthetic() && GLOB.bloodpact.can_become_antag(src))
		options["bloodpact"] = "Induct into Bloodpact"
	if(unaffiliated && !H.isSynthetic())
		for(var/datum/antagonist/chaos_follower/cult in list(GLOB.tzeentch_cult, GLOB.nurgle_cult, GLOB.slaanesh_cult))
			if(cult.can_become_antag(src))
				options[cult.id] = "Induct as [cult.role_text]"
	return options

/datum/mind/proc/admin_conversion_links(player_panel = FALSE)
	if(!check_rights(R_ADMIN, FALSE))
		return ""
	var/list/options = admin_conversion_options()
	var/list/links = list()
	for(var/action in options)
		links += "<a href='byond://?src=\ref[src];convert_role=[action];player_panel=[player_panel];target=\ref[current]'>[options[action]]</a>"
	if(genestealer && ishuman(current) && !current.is_purestrain())
		links += "Hybrid (Purestrain potential: [genestealer.purestrain_eligible ? "eligible" : "ineligible"])"
	return jointext(links, " | ")

/datum/mind/proc/admin_convert_role(action, mob/living/carbon/human/H)
	var/list/options = admin_conversion_options()
	if(!options[action] || H != current)
		to_chat(usr, SPAN_WARNING("This conversion is unavailable. Check the current round, character and antagonist restrictions."))
		return
	var/prompt = "[options[action]] for [key_name(H)]?"
	if(action == "purestrain")
		prompt += " This replaces the character's species and clears their job."
	else if(action == "chimera")
		prompt += " This permanently replaces their body and job, drops their gear except for their ID and headset, and uses this round's Chimera slot."
	if(alert(usr, prompt, "Confirm conversion", "Convert", "Cancel") != "Convert")
		return
	options = admin_conversion_options()
	if(!options[action] || H != current)
		to_chat(usr, SPAN_WARNING("The target or their eligibility changed."))
		return
	var/success
	switch(action)
		if("hybrid")
			success = GLOB.genestealers.assign_hybrid(src)
		if("purestrain")
			success = H.evolve_into_purestrain()
		if("chimera")
			success = GLOB.chimera.transform(H, src, admin_override = TRUE)
		if("bloodpact")
			success = GLOB.bloodpact.induct(H, "An administrator has inducted you into the Blood Pact.")
		else
			var/datum/antagonist/chaos_follower/cult = GLOB.all_antag_types_[action]
			if(istype(cult))
				success = cult.induct(H)
	if(!success)
		to_chat(usr, SPAN_WARNING("Unable to convert [key_name(H)]."))
		return
	log_and_message_admins("used [options[action]] on [key_name_admin(current)].")

/datum/mind/proc/edit_memory()
	if(GAME_STATE <= RUNLEVEL_SETUP)
		alert("Not before round-start!", "Alert")
		return

	var/out = "<B>[name]</B>[(current&&(current.real_name!=name))?" (as [current.real_name])":""]<br>"
	out += "Mind currently owned by key: [key] [active?"(synced)":"(not synced)"]<br>"
	out += "Assigned role: [assigned_role]."
	if(!current?.admin_body_locked())
		out += " <a href='byond://?src=\ref[src];role_edit=1'>Edit</a>"
	out += "<br>"
	out += "<hr>"
	out += "Factions and special roles:<br>[admin_conversion_links()]<table>"
	var/list/roles = admin_antagonists()
	for(var/id in roles)
		var/datum/antagonist/antag = roles[id]
		out += antag.get_panel_entry(src)
	out += "</table><hr>"
	out += "<b>Objectives</b></br>"

	if(objectives && length(objectives))
		var/num = 1
		for(var/datum/objective/O in objectives)
			out += "<b>Objective #[num]:</b> [O.explanation_text] "
			out += " <a href='byond://?src=\ref[src];obj_delete=\ref[O]'>\[remove\]</a><br>"
			num++
		out += "<br><a href='byond://?src=\ref[src];obj_announce=1'>\[announce objectives\]</a>"

	else
		out += "None."
	out += "<br><a href='byond://?src=\ref[src];obj_add=1'>\[add\]</a><br><br>"

	out += "<b>Ambitions:</b> [antagonist_ambition ? antagonist_ambition : "None"] <a href='byond://?src=\ref[src];amb_edit=\ref[src]'>\[edit\]</a></br>"
	show_browser(usr, out, "window=edit_memory[src]")

/datum/mind/Topic(href, href_list)

	if(href_list["add_note"])
		var/mob/author = usr
		if(!author || author != current || author.mind != src || isghost(author))
			return TRUE
		var/note = input(author, "Write a note.", "Add Note") as null|message
		if(note && author && author.client && author == current && author.mind == src)
			author.AddMemory(note)
			ShowMemory(author)
		return TRUE

	if(href_list["remove_memory"])
		var/memory = locate(href_list["remove_memory"]) in memories
		RemoveMemory(memory, usr)
		return TRUE

	if(!check_rights(R_ADMIN, FALSE)) return

	if(href_list["convert_role"])
		admin_convert_role(href_list["convert_role"], locate(href_list["target"]))
		if(check_rights(R_ADMIN, FALSE) && current)
			if(text2num(href_list["player_panel"]))
				usr.client.holder.show_player_panel(current)
			else
				edit_memory()
		return TRUE

	if(current && isliving(current))
		if(href_list["set_psi_faculty"] || !isnull(href_list["set_psi_grade"]))
			var/id = href_list["set_psi_faculty"]
			if(id)
				if(!current.set_psi_rank(id, current.psi?.base_grade || PSI_RANK_RHO, newly_learned = TRUE))
					return FALSE
				log_and_message_admins("granted [key_name(current)] the [id] discipline.")
			else
				var/grade = text2num(href_list["set_psi_grade"])
				if(!isnum(grade) || grade < PSI_RANK_RHO || grade > PSI_RANK_MAX || grade != round(grade))
					return FALSE
				if(!current.psi)
					current.psi = new(current)
				current.latent_psyker = TRUE
				current.psi.set_grade(grade)
				log_and_message_admins("set [key_name(current)]'s grade to [psyker_grade_name(grade)].")
			var/datum/admins/admin = GLOB.admins[usr.key]
			if(istype(admin)) admin.show_player_panel(current)
			return TRUE

	if(href_list["remove_antagonist"])
		var/list/roles = admin_antagonists()
		var/datum/antagonist/antag = roles[href_list["remove_antagonist"]]
		if(antag?.admin_can_remove(src) && current == locate(href_list["target"]) && antag.remove_antagonist(src))
			log_and_message_admins("removed [key_name_admin(current)] from [antag.role_text].")

	else if (href_list["role_edit"])
		var/new_role = input("Select new role", "Assigned role", assigned_role) as null|anything in SSjobs.titles_to_datums
		if (!new_role || current?.admin_body_locked()) return
		var/datum/job/job = SSjobs.get_by_title(new_role)
		if(job)
			assigned_job = job
			assigned_role = job.title
			role_alt_title = new_role
			if(current)
				current.skillset.obtain_from_client(job, current.client)

	else if (href_list["amb_edit"])
		var/datum/mind/mind = locate(href_list["amb_edit"])
		if(!mind)
			return

		var/new_ambition = input("Enter a new ambition", "Memory", mind.antagonist_ambition ? html_decode(mind.antagonist_ambition) : "") as null|message
		if(isnull(new_ambition))
			return
		new_ambition = sanitize(new_ambition)
		if(mind)
			mind.antagonist_ambition = new_ambition
			if(new_ambition)
				to_chat(mind.current, SPAN_WARNING("Your ambitions have been changed by higher powers, they are now: [new_ambition]"))
				log_and_message_admins("made [key_name(mind.current)]'s ambitions be '[new_ambition]'.")
			else
				to_chat(mind.current, SPAN_WARNING("Your ambitions have been unmade by higher powers."))
				log_and_message_admins("has cleared [key_name(mind.current)]'s ambitions.")
		else
			to_chat(usr, SPAN_WARNING("The mind has ceased to be."))

	else if (href_list["obj_edit"] || href_list["obj_add"])
		var/datum/objective/objective
		var/objective_pos
		var/def_value

		if (href_list["obj_edit"])
			objective = locate(href_list["obj_edit"])
			if (!objective) return
			objective_pos = objectives.Find(objective)

			//Text strings are easy to manipulate. Revised for simplicity.
			var/temp_obj_type = "[objective.type]"//Convert path into a text string.
			def_value = copytext(temp_obj_type, 19)//Convert last part of path into an objective keyword.
			if(!def_value)//If it's a custom objective, it will be an empty string.
				def_value = "custom"

		var/new_obj_type = input("Select objective type:", "Objective type", def_value) as null|anything in list("assassinate", "debrain", "protect", "prevent", "harm", "brig", "hijack", "escape", "survive", "steal", "download", "mercenary", "capture", "custom")
		if (!new_obj_type) return

		var/datum/objective/new_objective = null

		switch (new_obj_type)
			if ("assassinate","protect","debrain", "harm", "brig")
				//To determine what to name the objective in explanation text.
				var/objective_type_capital = uppertext(copytext(new_obj_type, 1,2))//Capitalize first letter.
				var/objective_type_text = copytext(new_obj_type, 2)//Leave the rest of the text.
				var/objective_type = "[objective_type_capital][objective_type_text]"//Add them together into a text string.

				var/list/possible_targets = list("Free objective")
				for(var/datum/mind/possible_target in SSticker.minds)
					if ((possible_target != src) && istype(possible_target.current, /mob/living/carbon/human))
						possible_targets += possible_target.current

				var/mob/def_target = null
				var/objective_list[] = list(/datum/objective/assassinate, /datum/objective/protect, /datum/objective/debrain)
				if (objective&&(objective.type in objective_list) && objective:target)
					def_target = objective.target?.current

				var/new_target = input("Select target:", "Objective target", def_target) as null|anything in possible_targets
				if (!new_target) return

				var/objective_path = text2path("/datum/objective/[new_obj_type]")
				var/mob/living/M = new_target
				if (!istype(M) || !M.mind || new_target == "Free objective")
					new_objective = new objective_path
					new_objective.owner = src
					new_objective:target = null
					new_objective.explanation_text = "Free objective"
				else
					new_objective = new objective_path
					new_objective.owner = src
					new_objective:target = M.mind
					new_objective.explanation_text = "[objective_type] [M.real_name], the [M.mind.special_role ? M.mind:special_role : M.mind:assigned_role]."

			if ("hijack")
				new_objective = new /datum/objective/hijack
				new_objective.owner = src

			if ("escape")
				new_objective = new /datum/objective/escape
				new_objective.owner = src

			if ("survive")
				new_objective = new /datum/objective/survive
				new_objective.owner = src

			if ("mercenary")
				new_objective = new /datum/objective/nuclear
				new_objective.owner = src

			if ("steal")
				if (!istype(objective, /datum/objective/steal))
					new_objective = new /datum/objective/steal
					new_objective.owner = src
				else
					new_objective = objective
				var/datum/objective/steal/steal = new_objective
				if (!steal.select_target())
					return

			if("download","capture")
				var/def_num
				if(objective&&objective.type==text2path("/datum/objective/[new_obj_type]"))
					def_num = objective.target_amount

				var/target_number = input("Input target number:", "Objective", def_num) as num|null
				if (isnull(target_number))//Ordinarily, you wouldn't need isnull. In this case, the value may already exist.
					return

				switch(new_obj_type)
					if("download")
						new_objective = new /datum/objective/download
						new_objective.explanation_text = "Download [target_number] research levels."
					if("capture")
						new_objective = new /datum/objective/capture
						new_objective.explanation_text = "Accumulate [target_number] capture points."
				new_objective.owner = src
				new_objective.target_amount = target_number

			if ("custom")
				var/expl = sanitize(input("Custom objective:", "Objective", objective ? objective.explanation_text : "") as text|null)
				if (!expl) return
				new_objective = new /datum/objective
				new_objective.owner = src
				new_objective.explanation_text = expl

		if (!new_objective) return

		if (objective)
			objectives -= objective
			objectives.Insert(objective_pos, new_objective)
		else
			objectives += new_objective

	else if (href_list["obj_delete"])
		var/datum/objective/objective = locate(href_list["obj_delete"])
		if(!istype(objective))	return
		objectives -= objective

	else if(href_list["implant"])
		var/mob/living/carbon/human/H = current

		SET_BIT(H.hud_updateflag, IMPLOYAL_HUD)   // updates that players HUD images so secHUD's pick up they are implanted or not.

		switch(href_list["implant"])
			if("remove")
				for(var/obj/item/implant/loyalty/I in H.contents)
					for(var/obj/item/organ/external/organs in H.organs)
						if(I in organs.implants)
							qdel(I)
							break
				to_chat(H, SPAN_NOTICE(FONT_LARGE("<B>Your loyalty implant has been deactivated.</B>")))
				log_admin("[key_name_admin(usr)] has de-loyalty implanted [current].")
			if("add")
				to_chat(H, SPAN_DANGER(FONT_LARGE("You somehow have become the recepient of a loyalty transplant, and it just activated!")))
				H.implant_loyalty(H, override = TRUE)
				log_admin("[key_name_admin(usr)] has loyalty implanted [current].")
	else if (href_list["silicon"])
		SET_BIT(current.hud_updateflag, SPECIALROLE_HUD)
		switch(href_list["silicon"])

			if("unemag")
				var/mob/living/silicon/robot/R = current
				if (istype(R))
					R.emagged = FALSE
					log_admin("[key_name_admin(usr)] has unemag'ed [R].")

			if("unemagcyborgs")
				if (istype(current, /mob/living/silicon/ai))
					var/mob/living/silicon/ai/ai = current
					for (var/mob/living/silicon/robot/R in ai.connected_robots)
						R.emagged = FALSE
					log_admin("[key_name_admin(usr)] has unemag'ed [ai]'s Cyborgs.")

	else if (href_list["common"])
		switch(href_list["common"])
			if("undress")
				for(var/obj/item/W in current)
					current.drop_from_inventory(W)
			if("takeuplink")
				take_uplink()
			if("crystals")
				if (usr.client.holder.rights & R_FUN)
					var/obj/item/device/uplink/suplink = find_syndicate_uplink()
					if(!suplink)
						to_chat(usr, SPAN_WARNING("Failed to find an uplink."))
						return
					var/crystals = suplink.uses
					crystals = input("Amount of telecrystals for [key]","Operative uplink", crystals) as null|num
					if (!isnull(crystals) && !QDELETED(suplink))
						suplink.uses = crystals
						log_and_message_admins("set the telecrystals for [key] to [crystals]")

	else if (href_list["obj_announce"])
		var/obj_count = 1
		to_chat(current, SPAN_NOTICE("Your current objectives:"))
		for(var/datum/objective/objective in objectives)
			to_chat(current, "<B>Objective #[obj_count]</B>: [objective.explanation_text]")
			obj_count++

/datum/mind/proc/find_syndicate_uplink()
	var/list/L = current.get_contents()
	for (var/obj/item/I in L)
		if (I.hidden_uplink)
			return I.hidden_uplink
	return null

/datum/mind/proc/take_uplink()
	var/obj/item/device/uplink/H = find_syndicate_uplink()
	if(H)
		qdel(H)


// check whether this mind's mob has been brigged for the given duration
// have to call this periodically for the duration to work properly
/datum/mind/proc/is_brigged(duration)
	var/turf/T = current.loc
	if(!istype(T))
		brigged_since = -1
		return 0
	var/is_currently_brigged = 0
	if(istype(T.loc,/area/security/brig))
		is_currently_brigged = 1
		if(current.GetIdCard())
			is_currently_brigged = 0

	if(!is_currently_brigged)
		brigged_since = -1
		return 0

	if(brigged_since == -1)
		brigged_since = world.time

	return (duration <= world.time - brigged_since)

/datum/mind/proc/reset()
	if(current?.mind == src && current.psi)
		current.psi.familiar_minds = null
	known_mobs = null
	remembered_covers = null
	introduced_names = null
	conflicting_claims = null
	investigation_rolls = null
	known_voices = null
	unfamiliar_voices = null
	if(genestealer && !GLOB.genestealers.remove_antagonist(src))
		if(current?.mind == src)
			current.leave_brood_body()
		QDEL_NULL(genestealer)
	assigned_role =   null
	special_role =    null
	role_alt_title =  null
	assigned_job =    null
	faction =		  MOB_FACTION_NEUTRAL
	genestealer =      null
	created_purestrain_as_hybrid = FALSE
	initial_account = null
	objectives =      list()
	special_verbs =   list()
	has_been_rev =    0
	rev_cooldown =    0
	brigged_since =   -1

/datum/mind/proc/remember_face(mob/living/carbon/human/H, label, cover = FALSE)
	if(!label || !H.face_visible())
		return
	var/face = H.face_key()
	if(cover)
		LAZYSET(remembered_covers, face, label)
	else
		LAZYSET(known_mobs, face, label)
	if(current?.psi?.familiar_minds && H.mind && current.psi.familiar_minds[weakref(H.mind)])
		current.psi.familiar_minds[weakref(H.mind)] = known_mobs?[face] || (current.shipmate(H) && !H.fake_name ? H.real_name : label)

/datum/mind/proc/remember_claim(face, label)
	var/first = introduced_names?[face]
	if(!first)
		LAZYSET(introduced_names, face, label)
	else if(!cmptext(first, label))
		LAZYSET(conflicting_claims, face, TRUE)

//Antagonist role check
/mob/living/proc/check_special_role(role)
	if(mind)
		if(!role)
			return mind.special_role
		else
			return (mind.special_role == role) ? 1 : 0
	else
		return 0

//Initialisation procs
/mob/living/proc/mind_initialize()
	if(mind)
		mind.key = key
	else
		mind = new /datum/mind(key)
		mind.original = src
		SSticker.minds += mind
	if(!mind.name)	mind.name = real_name
	mind.current = src
	if(player_is_antag(mind))
		src.client.verbs += /client/proc/aooc

//HUMAN
/mob/living/carbon/human/mind_initialize()
	..()
	if(!mind.assigned_role)
		mind.assigned_role = GLOB.using_map.default_assistant_title

//AI
/mob/living/silicon/ai/mind_initialize()
	..()
	mind.assigned_role = "Machine Spirit"

//BORG
/mob/living/silicon/robot/mind_initialize()
	..()
	mind.assigned_role = "Robot"

//Animals
/mob/living/simple_animal/mind_initialize()
	..()
	mind.assigned_role = "Animal"

/mob/living/simple_animal/passive/corgi/mind_initialize()
	..()
	mind.assigned_role = "Corgi"

/mob/living/simple_animal/shade/mind_initialize()
	..()
	mind.assigned_role = "Shade"

/mob/living/simple_animal/construct/builder/mind_initialize()
	..()
	mind.assigned_role = "Artificer"
	mind.special_role = "Cultist"

/mob/living/simple_animal/construct/wraith/mind_initialize()
	..()
	mind.assigned_role = "Wraith"
	mind.special_role = "Cultist"

/mob/living/simple_animal/construct/armoured/mind_initialize()
	..()
	mind.assigned_role = "Juggernaut"
	mind.special_role = "Cultist"
