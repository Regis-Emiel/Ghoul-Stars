/mob/living/carbon/human/proc/rise_from_blight(datum/plague/source)
	if(QDELETED(src) || QDELETED(source) || plague != source || gibbing || HasTrait(/singleton/trait/daemon_host))
		return
	if(sworn_to_nurgle() || istype(loc, /mob/living/simple_animal/hostile/infested))
		source.turning = FALSE
		return
	var/tears = istype(source, /datum/plague/tears)
	if(tears ? (stat == DEAD || tear_stage(source.progress_time()) < 4) : (stat != DEAD || !source.rises_on_death))
		source.turning = FALSE
		return
	var/turf/site = get_turf(src)
	if(!site)
		source.turning = FALSE
		return
	var/mob/living/simple_animal/hostile/plague_zombie/Z
	if(tears)
		Z = new /mob/living/simple_animal/hostile/plague_zombie/tears(site)
	else
		Z = new(site)
	if(mind && mind.current == src)
		var/datum/mind/victim = mind
		victim.transfer_to(Z)
		if(victim.current != Z || Z.mind != victim)
			source.turning = FALSE
			qdel(Z)
			return
	else if(client)
		Z.key = key
	for(var/obj/item/I in get_equipped_items(TRUE))
		if(I.loc == src)
			drop_from_inventory(I, site)
	if(tears)
		Z.gender = gender
		Z.icon_living = gender == FEMALE ? "tears_f" : "tears_m"
		Z.icon_state = Z.icon_living
		Z.icon_dead = Z.icon_living
		copy_weeping_appearance(Z)
		Z.drip_tears()
		visible_message(SPAN_DANGER("[src]'s skin turns white. Thick tears run down [src]'s cheeks."))
	else
		visible_message(SPAN_DANGER("[src]'s skin splits. A hunched figure staggers out of the ruined flesh."))
	if(!Z.client)
		Z.ai_holder.resume_unattended()
	qdel(src)
	return Z

/datum/client_color/plague_sight
	client_color = list(0.83, 0.06, 0, 0.05, 1, 0.04, 0, 0.08, 0.75)
	order = 190

/mob/living/simple_animal/hostile/plague_zombie
	name = "plague zombie"
	desc = "Black fluid drips from its claws. Its gut hangs open."
	icon = 'icons/map_project/port/plaguebearers.dmi'
	icon_state = "plaguebearer_nohorn"
	icon_living = "plaguebearer_nohorn"
	icon_dead = "plaguebearer_dead"
	hud_type = /datum/hud/animal/plague
	health = 240
	maxhealth = 240
	faction = "Nurgle"
	natural_weapon = /obj/item/natural_weapon/claws/strong
	bleed_colour = "#17131c"
	min_oxy = 0
	max_co2 = 0
	max_tox = 0
	minbodytemp = 0
	see_in_dark = 6
	movement_cooldown = 3
	meat_amount = 0
	var/torn_open = FALSE
	var/pale = FALSE
	var/next_command = 0
	var/next_shed = 0
	var/recovery_at = 0

/mob/living/simple_animal/hostile/plague_zombie/tears
	name = "weeping dead"
	desc = "The flesh is milky white. Pale worms crawl down its cheeks and between its fingers."
	icon = 'icons/map_project/port/tears.dmi'
	icon_state = "tears_m"
	icon_living = "tears_m"
	icon_dead = "tears_m"
	pale = TRUE
	health = 425
	maxhealth = 425
	movement_cooldown = 5
	natural_weapon = /obj/item/natural_weapon/dead_hands

/obj/item/natural_weapon/dead_hands
	name = "hands"
	attack_verb = list("battered", "pummelled", "struck")
	force = 14

/mob/living/simple_animal/hostile/plague_zombie/Login()
	ai_holder.autopilot = FALSE
	. = ..()
	if(stat == DEAD)
		return
	add_client_color(/datum/client_color/plague_sight)
	to_chat(src, SPAN_DANGER(pale ? "Spread the worms. Tear them apart." : "You rise with the Death Blight. Strike with your claws."))
	refresh_plague_hud()

/mob/living/simple_animal/hostile/plague_zombie/Logout()
	. = ..()
	addtimer(new Callback(ai_holder, TYPE_PROC_REF(/datum/ai_holder, resume_unattended)), 1 SECOND)

/mob/living/simple_animal/hostile/plague_zombie/UnarmedAttack(atom/A, proximity)
	if(!proximity || incapacitated() || isitem(A))
		return
	a_intent = I_HURT
	return ..()

/mob/living/simple_animal/hostile/plague_zombie/can_operate_machine(obj/machinery/machine)
	return FALSE

/mob/living/simple_animal/hostile/plague_zombie/put_in_l_hand(obj/item/W)
	return FALSE

/mob/living/simple_animal/hostile/plague_zombie/put_in_r_hand(obj/item/W)
	return FALSE

/mob/living/simple_animal/hostile/plague_zombie/handle_special()
	. = ..()
	if(stat == DEAD || health <= 0)
		return
	if(client && world.time >= next_command)
		next_command = world.time + rand(35, 60) SECONDS
		to_chat(src, SPAN_DANGER(pale ? pick("Find the living. Give them our tears.", "Tear them apart!", "Spread us.") : "Feed."))
	if(pale)
		if(health < maxhealth && world.time >= recovery_at)
			adjustBruteLoss(-5)
		if(world.time >= next_shed)
			drip_tears()

/mob/living/simple_animal/hostile/plague_zombie/proc/drip_tears()
	if(isturf(loc))
		shed_tear_worm(loc, TRUE)
		next_shed = world.time + 10 SECONDS

/mob/living/simple_animal/hostile/plague_zombie/tears/Move()
	var/old_loc = loc
	. = ..()
	if(. && loc != old_loc && stat != DEAD && health > 0)
		drip_tears()

/mob/living/simple_animal/hostile/plague_zombie/tears/rejuvenate()
	. = ..()
	transform = matrix()

/mob/living/simple_animal/hostile/plague_zombie/adjustBruteLoss(damage)
	if(damage > 0)
		recovery_at = world.time + 5 SECONDS
		if(pale)
			damage *= 0.45
	. = ..()
	refresh_plague_hud()

/mob/living/simple_animal/hostile/plague_zombie/proc/spill_guts(zone, damage)
	if(torn_open || zone != BP_CHEST || damage < 30 || !isturf(loc))
		return
	torn_open = TRUE
	var/obj/decal/cleanable/blood/gibs/core/plague/G = new(loc)
	G.basecolor = bleed_colour
	// The stock intestine overlay is magenta. Shade it from its red channel.
	G.fleshcolor = pale ? list(0.92, 0.88, 0.76, 0, 0, 0, 0, 0, 0) : list(0.55, 0.49, 0.25, 0, 0, 0, 0, 0, 0)
	G.update_icon()
	visible_message(SPAN_DANGER("[src]'s entrails spill onto the floor!"))

/obj/decal/cleanable/blood/gibs/core/plague
	name = "entrails"
	icon_state = "gibmid2"
	random_icon_states = null

/mob/living/simple_animal/hostile/plague_zombie/bullet_act(obj/item/projectile/P, def_zone)
	var/before = health
	. = ..()
	if(health < before)
		spill_guts(def_zone || P.def_zone, P.damage)

/mob/living/simple_animal/hostile/plague_zombie/apply_damage(damage, damagetype, def_zone)
	var/before = health
	. = ..()
	if(health < before && (damagetype == DAMAGE_BRUTE || damagetype == DAMAGE_BURN))
		spill_guts(def_zone, damage)

/mob/living/simple_animal/hostile/plague_zombie/hit_with_weapon(obj/item/O, mob/living/user, effective_force, hit_zone)
	var/before = health
	. = ..()
	if(health < before)
		spill_guts(hit_zone, before - health)

/mob/living/simple_animal/hostile/plague_zombie/attack_hand(mob/living/carbon/human/M)
	var/before = health
	. = ..()
	if(health < before)
		spill_guts(M.zone_sel?.selecting, before - health)

/mob/living/simple_animal/hostile/plague_zombie/death(gibbed, deathmessage = "collapses!", show_dead_message)
	if(stat == DEAD)
		return
	var/turf/T = get_turf(src)
	if(T)
		var/obj/decal/cleanable/blood/sludge = new(T)
		if(!QDELETED(sludge))
			sludge.basecolor = bleed_colour
			sludge.update_icon()
		if(pale)
			shed_tear_worm(T, TRUE)
		else
			new /obj/decal/cleanable/plague_slime(T)
	remove_client_color(/datum/client_color/plague_sight)
	. = ..()
	health = 0
	if(pale)
		transform = matrix().Update(rotation = 90, offset_y = -6)
	refresh_plague_hud()

/obj/decal/cleanable/plague_slime
	name = "putrid discharge"
	desc = "Oily black clots float in a pool of thick yellow mucus."
	icon = 'icons/effects/blood.dmi'
	icon_state = "mfloor4"
	color = "#908442"
	alpha = 200

/datum/hud/animal/plague
	var/obj/screen/vitality

/datum/hud/animal/plague/FinalizeInstantiation(ui_style, ui_color, ui_alpha)
	var/mob/living/simple_animal/hostile/plague_zombie/Z = mymob
	mymob.client.screen = list()
	r_hand_hud_object = new /obj/screen/plague_hand
	l_hand_hud_object = new /obj/screen/plague_hand
	for(var/obj/screen/S in list(l_hand_hud_object, r_hand_hud_object))
		S.icon = Z.pale ? 'icons/mob/screen/white.dmi' : 'icons/map_project/port/plague.dmi'
		S.SetName(Z.pale ? "Strike with your hands" : "Slash with your claws")
		S.screen_loc = S == l_hand_hud_object ? "CENTER-2,SOUTH" : "CENTER+2,SOUTH"
	vitality = new
	vitality.screen_loc = "CENTER-1,SOUTH"
	vitality.maptext_width = 96
	vitality.maptext_y = 8
	adding = list(l_hand_hud_object, r_hand_hud_object, vitality)
	mymob.client.screen += adding
	update_status(Z)

/datum/hud/animal/plague/proc/update_status(mob/living/simple_animal/hostile/plague_zombie/Z)
	l_hand_hud_object.icon_state = Z.hand ? "l_hand_active" : "l_hand_inactive"
	r_hand_hud_object.icon_state = Z.hand ? "r_hand_inactive" : "r_hand_active"
	vitality.maptext = "<center><font color='#bbda84'><b>[round(Z.health)] / [Z.maxhealth]</b></font></center>"

/obj/screen/plague_hand/Click()
	var/mob/living/simple_animal/hostile/plague_zombie/Z = usr
	if(istype(Z) && Z.hud_used && Z.stat != DEAD)
		Z.hand = src == Z.hud_used.l_hand_hud_object
		Z.refresh_plague_hud()

/mob/living/simple_animal/hostile/plague_zombie/proc/refresh_plague_hud()
	var/datum/hud/animal/plague/H = hud_used
	if(!client || !istype(H) || !H.vitality)
		return
	H.update_status(src)

