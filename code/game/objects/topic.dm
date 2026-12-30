// A dialog can outlive its window, operator or temporary link.
/datum/console_prompt
	var/datum/source
	var/atom/device
	var/mob/user
	var/client/operator_client
	var/datum/mind/operator_mind
	var/datum/topic_state/state
	var/weakref/link
	var/weakref/window

/datum/console_prompt/New(datum/source, mob/user, datum/topic_state/state)
	src.source = source
	device = source.nano_host()
	if(!istype(device) || QDELETED(device))
		return
	src.user = user
	operator_client = user.client
	operator_mind = user.mind
	var/mob/living/carbon/human/H = user
	if(istype(H) && H.dice_link?.linked_machine == device)
		link = weakref(H.dice_link)
	for(var/datum/nanoui/ui in user.open_uis)
		if(ui.src_object == source)
			window = weakref(ui)
			state = state || ui.state
			break
	src.state = state || device.DefaultTopicState() || GLOB.default_state

/datum/console_prompt/proc/valid()
	if(QDELETED(user) || user.client != operator_client || user.mind != operator_mind)
		return FALSE
	if(QDELETED(device) || QDELETED(source) || source.nano_host() != device)
		return FALSE
	if(window)
		var/datum/nanoui/ui = window.resolve()
		if(!ui || ui.status != STATUS_INTERACTIVE || ui != SSnano.get_open_ui(user, source, ui.ui_key))
			return FALSE
	if(link)
		var/datum/dice_link/original = link.resolve()
		if(!original || original.owner != user || !original.controls(device))
			return FALSE
	var/datum/nano_module/module = source
	if(istype(module) && !module.valid_program_session(user))
		return FALSE
	return device.CanUseTopic(user, state) == STATUS_INTERACTIVE

/**
 * The atom's default topic state. Used in various Topic related proc calls and defines to validate interactions.
 *
 * Returns `GLOB.default_state` by default, or a subtype of `/datum/topic_state`.
 */
/atom/proc/DefaultTopicState()
	return GLOB.default_state

/atom/Topic(href, href_list = list(), datum/topic_state/state)
	if((. = ..()))
		return
	state = state || DefaultTopicState() || GLOB.default_state
	if(CanUseTopic(usr, state, href_list) == STATUS_INTERACTIVE)
		CouldUseTopic(usr)
		return OnTopic(usr, href_list, state)
	CouldNotUseTopic(usr)
	return TRUE

/**
 * Called when a user successfully interacts with a topic interaction window.
 *
 * **Parameters**:
 * - `user` - The mob interacting with the atom.
 * - `href_list` - An associative list of parameters passed by the topic call.
 * - `state` - The topic chain's state.
 *
 * Returns int (One of `TOPIC_*`). The return value determines what happens to the topic UI window upon completion of the interaction. See `code\__defines\topic.dm`.
 */
/atom/proc/OnTopic(mob/user, href_list, datum/topic_state/state)
	return TOPIC_NOACTION

// Override prescribes default state argument.
/atom/CanUseTopic(mob/user, datum/topic_state/state = DefaultTopicState() || GLOB.default_state, href_list)
	return ..()

/obj/CanUseTopic(mob/user, datum/topic_state/state = DefaultTopicState() || GLOB.default_state, href_list)
	return min(..(), user.CanUseObjTopic(src, state))

/mob/living/CanUseObjTopic(obj/O, datum/topic_state/state)
	. = ..()
	if(state.check_access && !O.check_access(src))
		. = min(., STATUS_UPDATE)

/mob/proc/CanUseObjTopic()
	return STATUS_INTERACTIVE

/**
 * Called if the `CanUseTopic()` call succeeds in `Topic()`.
 *
 * **Parameters**:
 * - `user` - The Topic chain's user.
 */
/atom/proc/CouldUseTopic(mob/user)
	user.AddTopicPrint(src)

/mob/proc/AddTopicPrint(atom/target)
	if(!istype(target))
		return
	target.add_hiddenprint(src)

/mob/living/AddTopicPrint(atom/target)
	if(!istype(target))
		return
	if(Adjacent(target))
		target.add_fingerprint(src)
	else
		target.add_hiddenprint(src)

/mob/living/silicon/ai/AddTopicPrint(atom/target)
	if(!istype(target))
		return
	target.add_hiddenprint(src)

/**
 * Called if the `CanUseTopic()` call fails in `Topic()`.
 *
 * **Parameters**:
 * - `user` - The Topic chain's user.
 */
/atom/proc/CouldNotUseTopic(mob/user)
