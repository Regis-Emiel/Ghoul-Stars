/hook/roundstart/proc/schedule_maid()
	addtimer(new Callback(SSticker.mode, TYPE_PROC_REF(/datum/game_mode, maid_crash)), 45 MINUTES)
	return TRUE

/datum/purestrain_recruitment/maid
	window_id = "maid_offer"

/datum/purestrain_recruitment/maid/invite(mob/M)
	pending[M.client] = M
	var/content = "<p>Would you like to be a robot maid?</p>"
	content += "<a href='byond://?src=\ref[src];volunteer=yes'>Yes</a> &nbsp; <a href='byond://?src=\ref[src];volunteer=no'>No</a>"
	show_browser(M, content, "window=[window_id];size=320x115;focus=0")

/datum/game_mode/proc/maid_candidate(mob/observer/ghost/G)
	if(QDELETED(G) || !G.client || G.client.mob != G || G.admin_ghosted)
		return FALSE
	if(jobban_isbanned(G, "Syndicate") || jobban_isbanned(G, "Animal"))
		return FALSE
	return (!G.mind?.current || G.mind.current.stat == DEAD) && G.MayRespawn(FALSE, config.respawn_delay)

/datum/game_mode/proc/maid_landing(level)
	var/obj/overmap/visitable/sector/exoplanet/P = planet_for_level(level)
	if(!P || !(level in P.map_z))
		return
	for(var/i in 1 to 256)
		var/turf/T = locate(rand(TRANSITIONEDGE + 1, P.maxx - TRANSITIONEDGE), rand(TRANSITIONEDGE + 1, P.maxy - TRANSITIONEDGE), level)
		if(T?.pod_landing_site() && !T.turf_fire && !T.hotspot)
			return T

/datum/game_mode/proc/maid_crash()
	set waitfor = FALSE
	if(SSticker.mode != src || GAME_STATE != RUNLEVEL_GAME || explosion_in_progress || !prob(30))
		return
	var/list/levels = list()
	for(var/level in 1 to world.maxz)
		var/obj/overmap/visitable/sector/exoplanet/P = planet_for_level(level)
		if(P && (level in P.map_z))
			levels += level
	var/turf/site
	while(length(levels) && !site)
		site = maid_landing(pick_n_take(levels))
	if(!site)
		return
	var/datum/purestrain_recruitment/maid/poll = new
	for(var/mob/observer/ghost/G in GLOB.player_list)
		if(maid_candidate(G))
			poll.invite(G)
	sleep(poll.time_left())
	var/list/volunteers = poll.volunteers.Copy()
	qdel(poll)
	while(length(volunteers) && SSticker.mode == src && GAME_STATE == RUNLEVEL_GAME && !explosion_in_progress)
		var/mob/observer/ghost/G = pick(volunteers)
		var/client/C = volunteers[G]
		volunteers -= G
		if(!C || G?.client != C || !maid_candidate(G))
			continue
		if(!site)
			return
		var/level = site.z
		var/obj/overmap/visitable/sector/exoplanet/planet = planet_for_level(level)
		if(!planet)
			return
		for(var/mob/living/M in GLOB.player_list)
			var/turf/location = get_turf(M)
			if(location && planet_for_level(location.z) == planet)
				sound_to(M, sound('sound/items/whistle.ogg', volume = 75))
		sleep(3 SECONDS)
		if(!C || G?.client != C || !maid_candidate(G) || SSticker.mode != src || GAME_STATE != RUNLEVEL_GAME || explosion_in_progress)
			return
		if(!site?.pod_landing_site() || site.turf_fire || site.hotspot)
			site = maid_landing(level)
		if(!site)
			return
		playsound(site, 'sound/effects/meteorimpact.ogg', 100, FALSE)
		new /obj/structure/maid_pod(site)
		var/mob/living/carbon/human/maid/body = new(site)
		body.key = G.key
		log_admin("[key_name(body)] landed as a robot maid at [site.x],[site.y],[site.z].")
		return

/obj/structure/maid_pod
	name = "crashed pod"
	desc = "A single seat hangs from the buckled hull."
	icon = 'icons/map_project/port/droppod_32x64.dmi'
	icon_state = "techpod_open"
	anchored = TRUE
	density = FALSE

/obj/item/clothing/under/color/grey/maid
	name = "grey bodysuit"
	desc = "A skintight grey jumpsuit."

/obj/item/organ/internal/heart/necromancer
	name = "necromancer heart"
	vital = TRUE

/obj/item/organ/internal/heart/necromancer/handle_pulse()
	pulse = PULSE_NORM

/obj/item/organ/internal/brain/maid
	status = ORGAN_ROBOTIC
	icon_state = "brain-prosthetic"

/obj/item/organ/internal/liver/maid
	blood_regeneration = 0

/obj/item/organ/internal/brain/maid/die()
	var/mob/living/carbon/human/maid/M = owner
	if(istype(M) && M.has_core())
		damage = max_damage - 1
		M.Paralyse(5)
		return
	return ..()

/datum/species/human/handle_pre_spawn(mob/living/carbon/human/H)
	..()
	if(!istype(H, /mob/living/carbon/human/maid) || type != /datum/species/human)
		return
	H.ensure_job_species()
	H.species.has_organ = has_organ.Copy()
	H.species.has_organ[BP_HEART] = /obj/item/organ/internal/heart/necromancer
	H.species.has_organ[BP_BRAIN] = /obj/item/organ/internal/brain/maid
	H.species.has_organ[BP_LIVER] = /obj/item/organ/internal/liver/maid
	H.species.blood_color = "#FFFFFF"
	H.species.breathing_organ = null
	H.species.hazard_low_pressure = -1
	H.species.cold_level_1 = SYNTH_COLD_LEVEL_1
	H.species.cold_level_2 = SYNTH_COLD_LEVEL_2
	H.species.cold_level_3 = SYNTH_COLD_LEVEL_3

/datum/species/human/post_organ_rejuvenate(obj/item/organ/org, mob/living/carbon/human/H)
	..()
	if(!istype(H, /mob/living/carbon/human/maid) || !istype(org, /obj/item/organ/internal) || org.organ_tag == BP_HEART || BP_IS_ROBOTIC(org))
		return
	org.robotize()

/mob/living/carbon/human/maid
	gender = FEMALE
	pronouns = PRONOUNS_SHE_HER
	var/stage = 1
	var/energy = 20
	var/next_charge
	var/flight_started
	var/flight_time = 0
	var/next_scream = 0
	var/scream_aiming = FALSE

/mob/living/carbon/human/maid/Initialize(mapload)
	. = ..(mapload, SPECIES_HUMAN)
	gender = FEMALE
	head_hair_style = "Bald"
	facial_hair_style = "Shaved"
	fully_replace_character_name(random_name(FEMALE))
	randomize_skin_tone()
	dna.ready_dna(src)
	sync_organ_dna()
	fixblood()
	equip_to_slot_or_del(new /obj/item/clothing/under/color/grey/maid(src), slot_w_uniform)
	regenerate_icons()
	skillset.skills_transferable = FALSE
	for(var/singleton/hierarchy/skill/S in GLOB.skills)
		skillset.skill_list[S.type] = S.type == SKILL_WILLPOWER ? SKILL_MASTER : SKILL_EXPERIENCED
	skillset.on_levels_change()

/mob/living/carbon/human/maid/sync_organ_dna()
	..()
	for(var/obj/item/organ/external/E in organs)
		E.species = species

/mob/living/carbon/human/maid/proc/has_core()
	var/obj/item/organ/internal/heart/necromancer/core = internal_organs_by_name[BP_HEART]
	return istype(core) && core.owner == src && core.is_usable() && core.damage < core.max_damage

/mob/living/carbon/human/maid/handle_death_check()
	return !has_core() || ..()

/mob/living/carbon/human/maid/Life()
	var/online = stat != DEAD && has_core()
	var/volume = get_blood_volume()
	if(online && !InStasis())
		if(stage < 3)
			var/injury = getBruteLoss() + getFireLoss()
			for(var/obj/item/organ/internal/I in internal_organs)
				injury += I.damage
			awaken(injury)
		if(volume <= BLOOD_VOLUME_SURVIVE)
			Paralyse(5)
		else if(nutrition >= 2)
			recycle(volume)
		if(stage == 3)
			update_power()
	if(stat != CONSCIOUS || !online || volume <= BLOOD_VOLUME_SURVIVE)
		stop_flight()
		scream_aiming = FALSE
	return ..()

/mob/living/carbon/human/maid/proc/recycle(volume)
	var/repaired = FALSE
	for(var/obj/item/organ/internal/I in internal_organs)
		if(I.damage)
			if(I.status & ORGAN_DEAD)
				I.status &= ~ORGAN_DEAD
				I.death_time = 0
			I.heal_damage(2)
			repaired = TRUE
			break
	for(var/obj/item/organ/external/E in organs)
		if(E.brute_dam || E.burn_dam)
			E.heal_damage(2, 2, TRUE, TRUE)
			repaired = TRUE
			break
	if(volume < 100)
		regenerate_blood(2)
		repaired = TRUE
	if(repaired)
		adjust_nutrition(-2)

/mob/living/carbon/human/maid/proc/awaken(injury)
	if(stage < 2 && (injury >= 30 || sanity <= 60))
		stage = 2
		species.strength = STR_HIGH
		var/bonus = RANK_SCORE(SKILL_LEGEND) - RANK_SCORE(SKILL_EXPERIENCED)
		set_attribute_modifier("maid", list(SKILL_STRENGTH = bonus, SKILL_DEXTERITY = bonus))
	if(stage < 3 && (injury >= 70 || sanity <= 25))
		stage = 3
		verbs |= /mob/living/carbon/human/maid/proc/toggle_flight
		verbs |= /mob/living/carbon/human/maid/proc/ready_scream

/mob/living/carbon/human/maid/proc/powered()
	return stage == 3 && !incapacitated() && has_core() && get_blood_volume() > BLOOD_VOLUME_SURVIVE

/mob/living/carbon/human/maid/proc/spend_energy(amount)
	if(energy == 20)
		next_charge = world.time + 30 SECONDS
	energy = max(0, energy - amount)
	if(!energy)
		stop_flight()

/mob/living/carbon/human/maid/proc/update_power()
	if(energy < 20 && world.time >= next_charge)
		var/gained = 1 + floor((world.time - next_charge) / (30 SECONDS))
		energy = min(20, energy + gained)
		next_charge += gained * (30 SECONDS)
	if(!isnull(flight_started))
		flight_time += world.time - flight_started
		flight_started = world.time
		if(flight_time >= 1 MINUTE)
			flight_time -= 1 MINUTE
			spend_energy(1)

/mob/living/carbon/human/maid/proc/toggle_flight()
	set name = "Fly"
	set category = "Abilities"
	if(!isnull(flight_started))
		stop_flight()
	else if(powered() && energy)
		flight_started = world.time
		add_movement_modifier("maid_flight", 0.35)

/mob/living/carbon/human/maid/proc/stop_flight()
	if(isnull(flight_started))
		return
	flight_time += world.time - flight_started
	flight_started = null
	remove_movement_modifier("maid_flight")

/mob/living/carbon/human/maid/Process_Spacemove(allow_movement)
	return !isnull(flight_started) || ..()

/mob/living/carbon/human/maid/can_overcome_gravity()
	return !isnull(flight_started) || ..()

/mob/living/carbon/human/maid/can_fall(anchor_bypass = FALSE, turf/location_override = loc)
	return isnull(flight_started) && ..()

/mob/living/carbon/human/maid/Stat()
	..()
	if(stage == 3 && stat != DEAD && statpanel("Status"))
		stat("Energy", "[copytext("||||||||||||||||||||", 1, energy + 1)][copytext("....................", 1, 21 - energy)] [energy]/20")
		stat("Flight", isnull(flight_started) ? "Off" : "On")
		stat("Scream", scream_aiming ? "Aiming" : "[max(0, ceil((next_scream - world.time) / 10))]s")

/mob/living/carbon/human/maid/proc/ready_scream()
	set name = "Scream"
	set category = "Abilities"
	scream_aiming = !scream_aiming && powered() && energy >= 2 && world.time >= next_scream

/mob/living/carbon/human/maid/ClickOn(atom/A, params)
	if(scream_aiming && isliving(A))
		scream_aiming = FALSE
		scream_at(A)
		return
	return ..()

/mob/living/carbon/human/maid/proc/scream_at(mob/living/target)
	if(!powered() || energy < 2 || world.time < next_scream || target == src || target.stat == DEAD || (target.status_flags & GODMODE))
		return
	if(!isturf(loc) || !isturf(target.loc) || !(target in view(7, src)))
		return
	next_scream = world.time + 5 SECONDS
	spend_energy(2)
	visible_message(SPAN_DANGER("[src] screams at [target]!"))
	admin_attack_log(src, target, "Screamed at [target]", "Hit by [src]'s scream", "screamed at")
	var/mob/living/carbon/human/H = target
	if(!istype(H))
		target.adjustBruteLoss(250)
		return
	var/resisted = istype(H.species, /datum/species/human/astartes) || H.get_attribute(SKILL_VIGOR) >= RANK_SCORE(SKILL_LEGEND)
	H.adjustBruteLoss(resisted ? 60 : 150)
	if(!resisted && H.stat != DEAD)
		H.death()
	if(H.stat == DEAD)
		var/obj/item/organ/external/head = H.get_organ(BP_HEAD)
		head?.droplimb(FALSE, DROPLIMB_BLUNT)
