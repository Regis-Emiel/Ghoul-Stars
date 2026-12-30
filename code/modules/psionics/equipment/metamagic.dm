/datum/mind
	var/empower_ready = 0
	var/maximize_ready = 0

/obj/item/metamagic_rod
	abstract_type = /obj/item/metamagic_rod
	icon = 'icons/obj/weapons/melee_physical.dmi'
	icon_state = "nullrod"
	item_state = "nullrod"
	slot_flags = SLOT_BELT
	w_class = ITEM_SIZE_NORMAL
	force = 8
	var/expands_area = FALSE
	var/rod_effect
	var/primed = FALSE
	var/ready_at = 0

/obj/item/metamagic_rod/empower
	name = "Empower Rod"
	rod_effect = "Your next damaging spell rolls 25% more dice, rounded up. The flat bonus stays the same."
	desc = "A silver rod wound with gold wire. A small diamond sits in the tip."

/obj/item/metamagic_rod/maximize
	name = "Maximize Rod"
	rod_effect = "Your next area attack extends one tile farther, including blast radius. Damage per target stays the same."
	desc = "A heavy platinum rod. Concentric circles are cut into the diamond at its head."
	expands_area = TRUE

/obj/item/metamagic_rod/proc/remaining(mob/user)
	var/personal = expands_area ? user.mind?.maximize_ready : user.mind?.empower_ready
	return max(0, max(ready_at, personal) - REALTIMEOFDAY)

/obj/item/metamagic_rod/examine(mob/user)
	. = ..()
	if(!.)
		return
	to_chat(user, SPAN_NOTICE("Activate the rod and keep it in either hand. [rod_effect] Each rod and its bearer must wait an hour between uses of the same kind."))
	if(remaining(user))
		to_chat(user, SPAN_NOTICE("Time remaining: [time2text(remaining(user), "hh:mm:ss")]."))
	else if(primed)
		to_chat(user, SPAN_NOTICE("The rod is primed."))

/obj/item/metamagic_rod/attack_self(mob/living/user)
	if(!istype(user) || !user.mind || user.incapacitated() || user.get_active_hand() != src)
		return
	if(remaining(user))
		to_chat(user, SPAN_WARNING("Wait [time2text(remaining(user), "hh:mm:ss")] before using this rod again."))
		return
	var/obj/item/metamagic_rod/other = user.get_inactive_hand()
	if(istype(other))
		other.primed = FALSE
	primed = !primed
	to_chat(user, SPAN_NOTICE("You [primed ? "prime" : "disarm"] the [name]."))

/obj/item/metamagic_rod/dropped(mob/user)
	primed = FALSE
	return ..()

/mob/living/proc/ready_metamagic_rod()
	if(!mind)
		return
	var/obj/item/metamagic_rod/rod = get_active_hand()
	if(!istype(rod) || !rod.primed)
		rod = get_inactive_hand()
	if(istype(rod) && rod.primed && !rod.remaining(src))
		return rod

/obj/item/metamagic_rod/proc/discharge(mob/living/user)
	if(user.ready_metamagic_rod() != src)
		return FALSE
	primed = FALSE
	ready_at = REALTIMEOFDAY + 1 HOUR
	if(expands_area)
		user.mind.maximize_ready = ready_at
	else
		user.mind.empower_ready = ready_at
	to_chat(user, SPAN_NOTICE("The [name] goes cold in your hand."))
	return TRUE
