//The base type is suitable for generic buffs not needing special treatment.
/datum/skill_buff
	var/list/buffs              //Format: list(skill_path = amount)
	var/limit                   //How many buffs of this type a skillset can have. null = no limit
	var/datum/skillset/skillset //The skillset to which this buff belongs.

	/// Set a rank cap for a physical bonus that stays on the body.
	var/body_buff_cap

/datum/skill_buff/New(list/buff)
	buffs = buff?.Copy()
	..()

/datum/skill_buff/Destroy()
	if(skillset)
		if(body_buff_cap)
			LAZYREMOVE(skillset.body_buffs, src)
		else
			LAZYREMOVE(skillset.skill_buffs, src)
		skillset = null
	. = ..()

/datum/skill_buff/proc/can_buff(mob/target)
	if(!length(buffs) || !istype(target))
		return //what are we even buffing?
	if(target.too_many_buffs(type))
		return
	return 1

/datum/skill_buff/proc/remove()
	var/datum/skillset/my_skillset = skillset
	qdel(src)
	if(my_skillset)
		my_skillset.on_levels_change()

/datum/skill_buff/proc/recalculate(list/to_buff)
	if(!length(to_buff))
		return
	buffs = to_buff.Copy()
	skillset?.on_levels_change()

//returns a list of buffs of the given type.
/mob/proc/fetch_buffs_of_type(buff_type, subtypes = 1)
	. = list()
	var/list/candidates = skillset.skill_buffs
	if(length(skillset.body_buffs))
		candidates = skillset.body_buffs + (candidates || list())
	for(var/datum/skill_buff/buff in candidates)
		if(subtypes && istype(buff, buff_type))
			. += buff
		else if(!subtypes && (buff.type == buff_type))
			. += buff

/mob/proc/buff_skill(to_buff, duration, buff_type = /datum/skill_buff)
	var/datum/skill_buff/buff = new buff_type(to_buff)
	if(!buff.can_buff(src))
		qdel(buff)
		return
	if(buff.body_buff_cap)
		LAZYADD(skillset.body_buffs, buff)
	else
		LAZYADD(skillset.skill_buffs, buff)
	buff.skillset = skillset
	skillset.on_levels_change()
	if(duration)
		addtimer(new Callback(buff, TYPE_PROC_REF(/datum/skill_buff, remove)), duration)
	return buff

//Takes a buff type or datum; typing is false here.
/mob/proc/too_many_buffs(datum/skill_buff/buff_type)
	var/limit = initial(buff_type.limit)
	if(limit && (length(fetch_buffs_of_type(buff_type, 0)) >= limit))
		return 1
