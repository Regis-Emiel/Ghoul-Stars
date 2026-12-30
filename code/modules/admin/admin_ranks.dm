var/global/list/admin_ranks = list()								//list of all ranks with associated rights

// A holder grants staff access even with no flags. Retired admins only get Aghost.
var/global/list/retired_admins = list()

//load our rank - > rights associations
/proc/load_admin_ranks()
	admin_ranks.Cut()

	var/previous_rights = 0

	//load text from file
	var/list/Lines = file2list("config/admin_ranks.txt")

	//process each line seperately
	for(var/line in Lines)
		if(!length(line))				continue
		if(copytext(line,1,2) == "#")	continue

		var/list/List = splittext(line,"+")
		if(!length(List))					continue

		var/rank = ckeyEx(List[1])
		switch(rank)
			if(null,"")		continue
			if("Removed")	continue				//Reserved

		var/rights = 0
		for(var/i=2, i<=length(List), i++)
			switch(ckey(List[i]))
				if("@","prev")					rights |= previous_rights
				if("buildmode","build")			rights |= R_BUILDMODE
				if("admin")						rights |= R_ADMIN
				if("ban")						rights |= R_BAN
				if("fun")						rights |= R_FUN
				if("server")					rights |= R_SERVER
				if("debug")						rights |= R_DEBUG
				if("permissions","rights")		rights |= R_PERMISSIONS
				if("possess")					rights |= R_POSSESS
				if("stealth")					rights |= R_STEALTH
				if("rejuv","rejuvinate")		rights |= R_REJUVINATE
				if("varedit")					rights |= R_VAREDIT
				if("everything","host","all")	rights |= (R_HOST | R_BUILDMODE | R_ADMIN | R_BAN | R_FUN | R_SERVER | R_DEBUG | R_PERMISSIONS | R_POSSESS | R_STEALTH | R_REJUVINATE | R_VAREDIT | R_SOUNDS | R_SPAWN | R_MOD)
				if("sound","sounds")			rights |= R_SOUNDS
				if("spawn","create")			rights |= R_SPAWN
				if("mod")						rights |= R_MOD

		if(ckey(rank) == "retiredadmin")
			rights = 0
		admin_ranks[rank] = rights
		previous_rights = rights


/hook/startup/proc/loadAdmins()
	load_admins()
	return 1

/proc/set_admin_rank(admin_key, rank, rights = 0)
	admin_key = ckey(admin_key)
	if(!admin_key)
		return
	var/client/C = GLOB.ckey_directory[admin_key]
	var/datum/admins/previous = admin_datums[admin_key]
	if(previous)
		admin_datums -= admin_key
		previous.owner = null
		world.SetConfig("APP/admin", admin_key, null)
		if(C)
			GLOB.admins -= C
			C.remove_admin_verbs()
			C.verbs.Remove(/client/proc/readmin_self, /client/proc/show_verbs)
			C.deadmin_holder = null
			C.holder = null
	if(retired_admins[admin_key])
		retired_admins -= admin_key
		if(C)
			C.verbs -= /client/proc/admin_ghost

	if(!rank || rank == "Removed")
		return
	if(ckey(rank) == "retiredadmin")
		retired_admins[admin_key] = TRUE
		if(C)
			C.verbs |= /client/proc/admin_ghost
		return

	var/datum/admins/D = new(rank, rights, admin_key)
	D.associate(C)

/proc/load_admins()
	// Include staff who temporarily de-admined before the reload.
	for(var/admin_key in (admin_datums | retired_admins))
		set_admin_rank(admin_key, null)

	// Flush profiler access.
	for (var/admin in world.GetConfig("admin"))
		world.SetConfig("APP/admin", admin, null)

	if(config.admin_legacy_system)
		load_admin_ranks()

		//load text from file
		var/list/Lines = file2list("config/admins.txt")

		//process each line seperately
		for(var/line in Lines)
			if(!length(line))				continue
			if(copytext(line,1,2) == "#")	continue

			//Split the line at every "-"
			var/list/List = splittext(line, "-")
			if(!length(List))					continue

			//ckey is before the first "-"
			var/ckey = ckey(List[1])
			if(!ckey)						continue

			//rank follows the first "-"
			var/rank = ""
			if(length(List) >= 2)
				rank = ckeyEx(List[2])

			if(!(rank in admin_ranks))
				log_misc("Ignoring unknown admin rank '[rank]' in config/admins.txt.")
				continue
			set_admin_rank(ckey, rank, admin_ranks[rank])

	else
		//The current admin system uses SQL

		establish_db_connection()
		if(!dbcon.IsConnected())
			error("Failed to connect to database in load_admins(). Reverting to legacy system.")
			log_misc("Failed to connect to database in load_admins(). Reverting to legacy system.")
			config.admin_legacy_system = 1
			load_admins()
			return

		var/DBQuery/query = dbcon.NewQuery("SELECT ckey, rank, level, flags FROM erro_admin")
		query.Execute()
		while(query.NextRow())
			var/ckey = query.item[1]
			var/rank = query.item[2]
			if(rank == "Removed")	continue	//This person was de-adminned. They are only in the admin list for archive purposes.

			var/rights = query.item[4]
			if(istext(rights))	rights = text2num(rights)
			set_admin_rank(ckey, rank, rights)
		if(!admin_datums)
			error("The database query in load_admins() resulted in no admins being added to the list. Reverting to legacy system.")
			log_misc("The database query in load_admins() resulted in no admins being added to the list. Reverting to legacy system.")
			config.admin_legacy_system = 1
			load_admins()
			return
