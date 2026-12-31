/mob/living/simple_animal/borer
	var/accepted_boons = 0
	var/control = 0
	var/takeover_ready
	var/borrow_ready
	var/borrow_ends
	var/interaction_serial = 0
	var/pending_interaction
	var/client/daemon_client
	var/client/host_client
	var/list/eligible_voters
	var/sanity_armed = TRUE
	var/next_sanity_gain
	var/contest_active = FALSE
	var/contest_voting = FALSE
	var/list/witnesses
	var/list/votes
	var/contest_speech_ready
	var/host_speech_ready

/datum/client_color/daemon_contest
	client_color = list(1, 0, 0, 0, 0.27, 0, 0, 0, 0.27)
	order = 100

/mob/living/simple_animal/borer/proc/begin_interaction()
	if(pending_interaction || controlling || contest_active || host?.exorcism || !valid_pair() || !client || !host.client)
		return
	pending_interaction = ++interaction_serial
	daemon_client = client
	host_client = host.client
	addtimer(new Callback(src, PROC_REF(cancel_interaction), pending_interaction), 45 SECONDS)
	return pending_interaction

/mob/living/simple_animal/borer/proc/cancel_interaction(token)
	if(token && token != pending_interaction)
		return
	pending_interaction = null
	daemon_client = null
	host_client = null

/mob/living/simple_animal/borer/proc/current_interaction(token, finish = TRUE)
	if(!token || token != pending_interaction)
		return FALSE
	. = valid_pair() && !controlling && !contest_active && client && client == daemon_client && host.client && host.client == host_client
	if(finish || !.)
		cancel_interaction(token)

/mob/living/simple_animal/borer/verb/offer_boon()
	set name = "Offer Boon"
	set category = "Psyker"
	var/token = begin_interaction()
	if(!token)
		return
	var/list/available = GLOB.daemon_host_boons - host.daemon_boons
	if(!length(available))
		cancel_interaction(token)
		return
	var/boon = input(src, "Choose a boon to offer.", "Dark Pact") as null|anything in available
	if(QDELETED(src) || !current_interaction(token, !boon) || !boon)
		return
	var/mob/living/carbon/human/recipient = host
	var/warning = accepted_boons < 8 ? " Accepting strengthens the bond." : ""
	var/answer = alert(recipient, "The presence offers you [boon].[warning]", "Dark Pact", "Accept", "Refuse")
	if(QDELETED(src) || !current_interaction(token) || answer != "Accept")
		return
	if(blank_blocks_power(recipient, TRUE) || !grant_boon(boon))
		return
	to_chat(recipient, SPAN_DANGER("You gain [boon]."))
	to_chat(src, SPAN_DANGER("Your host accepts [boon]."))

/mob/living/simple_animal/borer/proc/grant_boon(boon)
	if(!valid_pair() || controlling || contest_active || !host.learn_daemon_boon(boon))
		return FALSE
	// A ninth choice must not make uncontested takeover possible through boons alone.
	if(++accepted_boons <= 8)
		control = min(100, control + 12)
	return TRUE

/mob/living/simple_animal/borer/proc/update_daemon_control()
	if(host.sanity >= 60)
		sanity_armed = TRUE
	if(!controlling && !contest_active && sanity_armed && host.sanity < 50 && world.time >= next_sanity_gain)
		sanity_armed = FALSE
		next_sanity_gain = world.time + 5 MINUTES
		control = min(100, control + 8)
		to_chat(src, SPAN_DANGER("Your host's grip weakens."))

/mob/living/simple_animal/borer/verb/borrow_body()
	set name = "Borrow Body"
	set category = "Psyker"
	if(control <= 0 || world.time < borrow_ready || host?.stat != CONSCIOUS)
		return
	var/token = begin_interaction()
	if(!token)
		return
	var/answer = alert(host, "Let the presence use your body briefly?", "Borrow Body", "Accept", "Refuse")
	if(QDELETED(src) || !current_interaction(token) || answer != "Accept" || host.stat != CONSCIOUS || world.time < borrow_ready)
		return
	if(!blank_blocks_power(host, TRUE))
		start_borrow()

/mob/living/simple_animal/borer/proc/unlock_takeover()
	verbs += /mob/living/simple_animal/borer/proc/take_body
	to_chat(src, SPAN_DANGER("You can now attempt to take this body permanently."))

/mob/living/simple_animal/borer/proc/take_body()
	set name = "TAKE CONTROL"
	set category = "Psyker"
	if(world.time < takeover_ready)
		return
	var/token = begin_interaction()
	if(!token)
		return
	var/warning = control >= 100 ? "Your host cannot resist. Take the body permanently?" : "Your control is [control]/100. Your host can fight back, and you will be banished if you lose. Attempt takeover?"
	var/answer = alert(src, warning, "Take Control", "Proceed", "Cancel")
	if(QDELETED(src) || !current_interaction(token) || answer != "Proceed" || world.time < takeover_ready)
		return
	if(blank_blocks_power(host, TRUE))
		return
	if(control >= 100)
		claim_body()
		return

	contest_active = TRUE
	eligible_voters = list()
	witnesses = list()
	votes = list()
	host.daemon_contest_unconscious = TRUE
	host.set_stat(UNCONSCIOUS)
	host.add_client_color(/datum/client_color/daemon_contest)
	contest_message("You feel another will pressing against yours.")
	for(var/mob/observer/ghost/G in GLOB.player_list)
		to_chat(G, SPAN_DANGER(FONT_LARGE("A daemon is trying to take its host. <a href='byond://?src=\ref[src];witness=[token]'>Watch the struggle</a>.")))
	addtimer(new Callback(src, PROC_REF(open_contest_voting), token), 60 SECONDS)

/mob/living/carbon/human/proc/possession_speech(mob/other, message, daemon_speaking)
	var/clip = speech_clip(daemon_speaking ? "Plural" : speech_style, gender, length_char(message))
	if(clip)
		var/sound/voice = speech_sound_at_pitch(clip, daemon_speaking ? 0 : speech_pitch)
		play_private_speech(voice)
		other?.play_private_speech(voice)
		return voice

/mob/living/simple_animal/borer/proc/contest_message(message, clip)
	var/formatted = SPAN_DANGER(FONT_LARGE(message))
	to_chat(src, formatted)
	to_chat(host, formatted)
	for(var/mob/observer/ghost/G in GLOB.player_list)
		if(is_witness(G))
			to_chat(G, formatted)
			if(clip)
				G.play_private_speech(clip)

/mob/living/simple_animal/borer/proc/contest_say(mob/speaker, message)
	if(!speaker.client || (speaker.client.prefs.muted & MUTE_IC))
		return
	var/next_speech = speaker == src ? contest_speech_ready : host_speech_ready
	if(world.time < next_speech)
		return
	message = sanitize(message)
	if(!message)
		return
	if(speaker == src)
		contest_speech_ready = world.time + 1 SECOND
	else
		host_speech_ready = world.time + 1 SECOND
	var/label = speaker == src ? "Daemon" : host.real_name
	log_say("[key_name(speaker)] (possession contest): [message]")
	contest_message("[label]: [message]", host.possession_speech(src, message, speaker == src))

/mob/living/simple_animal/borer/proc/is_witness(mob/observer/ghost/G)
	return G.client && G.following == host && (G.ckey in witnesses) && G.ckey != host_ckey && G.ckey != daemon_ckey

/mob/living/simple_animal/borer/Topic(href, list/href_list)
	if(!contest_active || !isghost(usr) || !usr.client)
		return ..()
	var/mob/observer/ghost/witness = usr
	if(href_list["witness"] == "[interaction_serial]")
		witnesses |= witness.ckey
		witness.start_following(host)
		to_chat(witness, SPAN_DANGER("The host and daemon cannot hear you."))
		return TRUE
	if(contest_voting && href_list["contest"] == "[interaction_serial]" && is_witness(witness) && (witness.ckey in eligible_voters) && !votes[witness.ckey])
		switch(href_list["favor"])
			if("host")
				votes[witness.ckey] = -1
			if("daemon")
				votes[witness.ckey] = 1
			else
				return ..()
		to_chat(witness, SPAN_NOTICE("Vote recorded."))
		return TRUE
	return ..()

/mob/living/simple_animal/borer/proc/current_contest(token)
	if(!contest_active || token != interaction_serial)
		return FALSE
	if(!valid_pair() || controlling || !host.client || !client)
		stop_contest()
		return FALSE
	return TRUE

/mob/living/simple_animal/borer/proc/open_contest_voting(token)
	if(!current_contest(token) || contest_voting)
		return
	contest_voting = TRUE
	for(var/mob/observer/ghost/G in GLOB.player_list)
		if(is_witness(G))
			eligible_voters |= G.ckey
			to_chat(G, SPAN_DANGER(FONT_LARGE("Vote for <a href='byond://?src=\ref[src];contest=[token];favor=host'>the host</a> or <a href='byond://?src=\ref[src];contest=[token];favor=daemon'>the daemon</a>.")))
	addtimer(new Callback(src, PROC_REF(resolve_contest), token), 30 SECONDS)

/mob/living/simple_animal/borer/proc/resolve_contest(token)
	if(!current_contest(token) || !contest_voting)
		return
	var/favor = 0
	for(var/mob/observer/ghost/G in GLOB.player_list)
		if(is_witness(G) && (G.ckey in eligible_voters))
			favor += votes[G.ckey]
	control = clamp(control + favor * 5, 0, 100)
	stop_contest()
	if(control > 50 && client)
		claim_body()
		return

	host.exorcise_daemon()

/mob/living/carbon/human/proc/exorcise_daemon(announcement)
	var/mob/living/simple_animal/borer/daemon = get_daemon()
	if(stat == DEAD || QDELETED(daemon) || daemon.host != src)
		return FALSE

	var/turf/location = get_turf(src)
	if(!announcement)
		announcement = "A daemon is torn from [real_name]!"
	var/obj/item/soul_urn/urn = nearest_soul_urn(location)
	if(urn && urn.bind_daemon(daemon))
		visible_message(SPAN_DANGER("A strand of black smoke coils into \the [urn]."))
	else
		daemon.end_possession("Hellfire consumes your soul.")
	to_world(SPAN_DANGER(FONT_HUGE(announcement)))
	if(location)
		new /obj/effect/daemon_banishment(location)
	return TRUE

/mob/living/simple_animal/borer/proc/stop_contest()
	if(!contest_active)
		return
	contest_active = FALSE
	contest_voting = FALSE
	if(host)
		host.daemon_contest_unconscious = FALSE
		host.remove_client_color(/datum/client_color/daemon_contest)
	eligible_voters = null
	witnesses = null
	votes = null

/mob/living/simple_animal/borer/proc/claim_body(forced = FALSE)
	var/mob/living/carbon/human/body = host
	if(!valid_pair() || (!forced && (!client || !body.client)) || controlling || body.displaced_mind || body.HasTrait(/singleton/trait/daemon_host))
		return FALSE
	stop_contest()
	cancel_interaction()
	transferring = TRUE
	var/mob/living/captive_brain/displaced/captive = new(body)
	captive.SetName(body.real_name)
	captive.real_name = body.real_name
	body.displaced_mind = captive
	move_participant(host_mind, captive)
	move_participant(daemon_mind, body)
	ending = TRUE
	detach_from_host(TRUE)
	body.allow_daemon_possession = FALSE
	body.manifest_daemon_host(accepted_boons)
	body.verbs |= /mob/living/carbon/human/proc/speak_to_displaced_mind
	to_chat(body, SPAN_DANGER(FONT_HUGE("The body is yours.")))
	to_chat(captive, SPAN_DANGER("The daemon has your body."))
	qdel(src)
	return TRUE

/obj/effect/daemon_banishment
	name = "banishing hellfire"
	icon = 'icons/effects/fire.dmi'
	icon_state = "3"
	color = "#ff2020"
	layer = FIRE_LAYER
	mouse_opacity = 0

/obj/effect/daemon_banishment/Initialize()
	. = ..()
	QDEL_IN(src, 3 SECONDS)

#include "exorcism.dm"
#include "soul_urn.dm"
