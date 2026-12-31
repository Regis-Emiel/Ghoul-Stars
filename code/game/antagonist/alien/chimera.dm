GLOBAL_DATUM_INIT(chimera, /datum/antagonist/chimera, new)

/datum/antagonist/chimera
	id = "chimera"
	role_text = "Chimera"
	role_text_plural = "Chimeras"
	flags = ANTAG_OVERRIDE_JOB | ANTAG_IMPLANT_IMMUNE | ANTAG_RANDOM_EXCEPTED
	skill_setter = null
	antaghud_indicator = null
	hard_cap = 1
	hard_cap_round = 1
	suspicion_chance = 0
	welcome_text = "You are the Chimera. Select attacks at the top left and strike on Harm. Use the grab in your hand on Harm after four seconds to seize conscious prey by the neck. You can then devour them. A poise break interrupts feeding. Large or bigger prey must be dead. Feed to regenerate, learn skills and steal voices. Your tentacles can work controls, IDs and radios."
	var/plant_rolled = FALSE
	var/mob/living/carbon/human/infected
	var/spawned = FALSE

/datum/antagonist/chimera/remove_antagonist(datum/mind/player, show_message, implanted)
	// Only the mind's destruction releases its registration.
	if(!QDELETED(player))
		return FALSE
	return ..()

/hook/roundstart/proc/seed_needlewort()
	GLOB.chimera.place_needlewort()
	return TRUE

/datum/antagonist/chimera/proc/available()
	return !spawned && !length(current_antagonists) && GAME_STATE == RUNLEVEL_GAME

/datum/antagonist/chimera/proc/can_transform(mob/living/carbon/human/H, datum/mind/player, admin_override = FALSE)
	if(QDELETED(H) || !player || player.current != H || H.mind != player || !available())
		return FALSE
	if(admin_override)
		return !infected && eligible(H) && check_rights(R_ADMIN, FALSE)
	return H == infected && get_turf(H)

/datum/antagonist/chimera/proc/eligible(mob/living/carbon/human/H)
	if(QDELETED(H) || H.stat == DEAD || !H.client || H.client.is_afk() || !H.mind || H.mind.current != H || !isturf(H.loc))
		return FALSE
	if(H.chimera || H.isSynthetic() || H.inhabiting_daemon || H.is_purestrain() || H.HasTrait(/singleton/trait/daemon_host))
		return FALSE
	return !H.mind.chaos_oath && !H.mind.genestealer && !H.mind.has_conversion_conflict() && can_become_antag(H.mind)

/datum/antagonist/chimera/proc/immune(mob/living/carbon/human/H)
	return istype(H.species, /datum/species/human/astartes) || istype(H.species, /datum/species/kroot)

/datum/antagonist/chimera/proc/infect(mob/living/carbon/human/H)
	if(infected || !available() || H.chimera || H.mind?.current != H)
		return FALSE
	if(immune(H))
		return FALSE
	infected = H
	addtimer(new Callback(src, PROC_REF(begin_coma), H, H.mind), rand(1 MINUTE, 10 MINUTES))
	return TRUE

/datum/antagonist/chimera/proc/begin_coma(mob/living/carbon/human/H, datum/mind/player)
	if(!can_transform(H, player))
		if(infected == H)
			infected = null
		return
	if(!H.chimera_coma)
		H.chimera_coma = new(H, player)
		H.chimera_coma.start()

/mob/living/carbon/human
	var/datum/chimera_coma/chimera_coma

// The body is unconscious, but its occupant can still see and hear.
/mob/living/carbon/human/is_blind()
	return chimera_coma ? FALSE : ..()

/mob/living/carbon/human/is_deaf()
	return chimera_coma ? FALSE : ..()

/mob/living/carbon/human/proc/become_chimera()
	set name = "Become Chimera"
	set category = "Chimera"
	chimera_coma?.burst()

/datum/chimera_coma
	var/mob/living/carbon/human/host
	var/datum/mind/player
	var/damage = 0
	var/ready = FALSE
	var/bursting = FALSE
	var/obj/screen/text/role_intro/intro
	var/list/hidden_verbs = list()
	var/client/viewer
	var/list/hidden_client_verbs

/datum/chimera_coma/New(mob/living/carbon/human/H, datum/mind/M)
	host = H
	player = M

/datum/chimera_coma/proc/start()
	host.set_physiology_modifiers("chimera_coma", list("brute" = 0.15, "burn" = 0.30))
	host.set_stat(UNCONSCIOUS)
	host.UpdateLyingBuckledAndVerbStatus()
	host.updatehealth()
	SET_BIT(host.hud_updateflag, LIFE_HUD)
	SET_BIT(host.hud_updateflag, STATUS_HUD)
	SSnano.close_user_uis(host)
	host.visible_message(SPAN_WARNING("\The [host] collapses!"), exclude_mobs = list(host))
	to_chat(host, SPAN_NOTICE("You feel quite well."))
	intro = new
	intro.add_blackout()
	intro.maptext = {"<span style='font-family:Consolas;font-size:12px;color:#ffffff;text-align:left'><b>The Chimera has infected you. It has taken over your mind and rewritten your DNA.<br><br>You are the Chimera. For millennia you have hunted as an apex predator, dying and being reborn in one body after another.<br><br>The Entity created you to gather biological data on every creature in the Ghoul Stars. Seek out and consume each distinct form of life.<br><br>Secrecy is absolute. None who know you for what you are may live.</b></span>"}
	focus_client()

/obj/screen/text/role_intro
	layer = HUD_ABOVE_HUD_LAYER + 2
	screen_loc = "CENTER-6:8,CENTER-7"
	maptext_width = 400
	maptext_height = 480
	var/list/display
	// Maptext is bottom-aligned. Start just below the viewport and clear the last line.
	var/start_y = -320
	var/end_y = 512
	var/duration = 30 SECONDS
	var/elapsed = 0
	var/started_at
	var/obj/screen/fullscreen/blackout/background

/mob/proc/show_role_intro(message, blackout = FALSE)
	if(!client)
		return
	var/obj/screen/text/role_intro/intro = new
	intro.play_short(client.screen, client, message, blackout)

/obj/screen/text/role_intro/proc/play_short(list/screen_items, client/viewer, message, blackout)
	if(blackout)
		add_blackout()
	maptext = "<span style='font-family:Consolas;font-size:12px;color:#ffffff;text-align:left;text-shadow:1px 1px #000'><b>[message]</b></span>"
	start_y = -240
	duration = 20 SECONDS
	attach(screen_items, viewer)
	QDEL_IN(src, duration)

/obj/screen/text/role_intro/proc/add_blackout()
	background = new
	background.plane = HUD_PLANE
	background.layer = layer - 1
	background.screen_loc = "CENTER,CENTER"
	background.transform = matrix() * 50

/obj/screen/text/role_intro/proc/attach(list/new_display, client/viewer)
	detach()
	display = new_display
	started_at = world.time
	maptext_y = start_y + round((end_y - start_y) * elapsed / duration)
	if(background)
		display |= background
	display |= src
	if(viewer && !elapsed)
		// CM-SS13 development team, CC BY-SA 3.0, https://github.com/cmss13-devs/cmss13/blob/df8180b/sound/effects/radiostatic.ogg
		sound_to(viewer, sound('sound/effects/radiostatic.ogg', volume = 25))
	animate(src, maptext_y = end_y, time = duration - elapsed, easing = LINEAR_EASING)

/obj/screen/text/role_intro/proc/detach()
	if(display)
		elapsed = min(duration, elapsed + world.time - started_at)
		animate(src)
		if(background)
			display -= background
		display -= src
		display = null

/obj/screen/text/role_intro/Destroy()
	detach()
	QDEL_NULL(background)
	return ..()

/datum/chimera_coma/proc/finish_intro()
	if(ready || !intro.display || world.time < intro.started_at + intro.duration - intro.elapsed)
		return
	if(host.mind != player || player?.current != host)
		qdel(src)
		return
	QDEL_NULL(intro)
	ready = TRUE
	hide_commands(host, host)
	for(var/obj/item/I in host)
		hide_commands(host, I)
	GLOB.entered_event.register(host, src, PROC_REF(hide_commands))
	GLOB.exited_event.register(host, src, PROC_REF(restore_commands))
	host.verbs |= /mob/living/carbon/human/proc/become_chimera
	focus_client()
	to_chat(host, SPAN_NOTICE("Choose Become Chimera in the Chimera tab when you are ready to emerge."))

// Carried equipment supplies its own commands. Return them as soon as it leaves.
/datum/chimera_coma/proc/hide_commands(atom/container, atom/movable/A)
	if((A == host || isitem(A)) && length(A.verbs) && !hidden_verbs[A])
		hidden_verbs[A] = A.verbs.Copy()
		A.verbs.Cut()

/datum/chimera_coma/proc/restore_commands(atom/container, atom/movable/A)
	if(hidden_verbs[A])
		A.verbs |= hidden_verbs[A]
		hidden_verbs -= A

/datum/chimera_coma/proc/focus_client()
	if(!host.client)
		return
	host.hide_fullscreens()
	if(!ready)
		if(intro.display)
			return
		intro.attach(host.client.screen, host.client)
		addtimer(new Callback(src, PROC_REF(finish_intro)), intro.duration - intro.elapsed)
		return
	if(viewer != host.client)
		release_client()
		viewer = host.client
		hidden_client_verbs = viewer.verbs & list(
			/client/verb/codex, /client/verb/music_player, /client/verb/stop_sounds,
			/client/verb/toggle_fullscreen, /client/verb/fit_viewport, /client/verb/toggle_preference_verb
		)
		viewer.verbs -= hidden_client_verbs
	host.client.statpanel = "Chimera"

/datum/chimera_coma/proc/release_client()
	intro?.detach()
	if(viewer && (viewer in GLOB.clients))
		for(var/command in hidden_client_verbs)
			viewer.verbs |= command
	viewer = null
	hidden_client_verbs = null

/datum/chimera_coma/Destroy()
	QDEL_NULL(intro)
	release_client()
	if(ready)
		GLOB.entered_event.unregister(host, src, PROC_REF(hide_commands))
		GLOB.exited_event.unregister(host, src, PROC_REF(restore_commands))
		host.verbs -= /mob/living/carbon/human/proc/become_chimera
		for(var/atom/movable/A in hidden_verbs)
			if(!QDELETED(A))
				A.verbs |= hidden_verbs[A]
	hidden_verbs = null
	if(GLOB.chimera.infected == host)
		GLOB.chimera.infected = null
	host.chimera_coma = null
	host.set_physiology_modifiers("chimera_coma", null)
	if(!QDELETED(host))
		host.updatehealth()
		host.reload_fullscreen()
	host = null
	player = null
	return ..()

/datum/chimera_coma/proc/burst()
	if(!ready || bursting || !GLOB.chimera.can_transform(host, player))
		return FALSE
	bursting = TRUE
	host.verbs -= /mob/living/carbon/human/proc/become_chimera
	host.visible_message(SPAN_DANGER("\The [host]'s body convulses violently!"))
	var/rest_x = host.pixel_x
	animate(host, pixel_x = rest_x - 3, time = 1, loop = 20)
	animate(pixel_x = rest_x + 3, time = 2)
	animate(pixel_x = rest_x, time = 1)
	addtimer(new Callback(src, PROC_REF(emerge)), 8 SECONDS)
	return TRUE

/datum/chimera_coma/proc/emerge()
	if(!GLOB.chimera.can_transform(host, player))
		qdel(src)
		return
	if(!GLOB.chimera.transform(host, player))
		bursting = FALSE
		host.verbs |= /mob/living/carbon/human/proc/become_chimera

/datum/chimera_coma/proc/rupture(mob/living/carbon/human/beast)
	var/turf/T = get_turf(beast)
	beast.chimera.inherit_damage(damage)
	gibs(T, host.dna, null, host.species.get_flesh_colour(host), host.species.get_blood_colour(host))
	playsound(T, 'sound/voice/cm13/predalien_roar.ogg', 100, frequency = 0.76)
	for(var/mob/living/L in range(5, T))
		if(L != beast && L != host && L.skillset && L.get_attribute(SKILL_WILLPOWER) < RANK_SCORE(SKILL_TRAINED))
			shake_camera(L, 25, 3)

/datum/antagonist/chimera/proc/transform(mob/living/carbon/human/old, datum/mind/player, admin_override = FALSE)
	if(!can_transform(old, player, admin_override) || (!admin_override && !old.chimera_coma?.bursting))
		return FALSE
	var/mob/living/carbon/human/beast = new(get_turf(old), SPECIES_CHIMERA)
	if(!beast.chimera || !can_transform(old, player, admin_override))
		qdel(beast)
		return FALSE
	beast.fully_replace_character_name(SPECIES_CHIMERA)
	beast.enable_recognition()
	SSnano.close_user_uis(old)
	player.transfer_to(beast)
	if(beast.mind != player || !add_antagonist(player, do_not_equip = TRUE, do_not_announce = TRUE, preserve_appearance = TRUE))
		if(beast.mind == player)
			player.transfer_to(old)
		qdel(beast)
		return FALSE
	spawned = TRUE
	old.chimera_coma?.rupture(beast)
	old.visible_message(SPAN_DANGER("[old]'s body splits open in a mass of twisting limbs and hooked claws!"))
	for(var/slot in list(slot_wear_id, slot_l_ear, slot_r_ear))
		var/obj/item/I = old.get_equipped_item(slot)
		if(I && beast.chimera.can_equip(I, slot))
			old.drop_from_inventory(I)
			if(!QDELETED(I))
				beast.equip_to_slot(I, slot)
	for(var/obj/item/I in old.get_equipped_items(TRUE))
		if(!QDELETED(I) && I.loc == old)
			old.drop_from_inventory(I)
	qdel(old)
	beast.set_physiology_modifiers("chimera_emergence", list("incoming_damage" = 0.75))
	addtimer(new Callback(beast.chimera, TYPE_PROC_REF(/datum/chimera, end_protection)), 1 MINUTE)
	to_chat(beast, SPAN_NOTICE("Your new hide absorbs an extra quarter of incoming damage for one minute."))
	log_admin("[key_name(beast)] transformed into the Chimera.")
	return TRUE
