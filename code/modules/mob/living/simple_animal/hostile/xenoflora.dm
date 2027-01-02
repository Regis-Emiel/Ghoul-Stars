/mob/living/simple_animal/xenoflora
	name = "maw lily"
	desc = "Paired rows of hooked teeth close on anything within reach. A blade can part the soft stalk."
	icon = 'icons/obj/flora/hydroponics_growing.dmi'
	icon_state = "alien4-6"
	icon_dead = "alien4-dead"
	anchored = TRUE
	density = FALSE
	mob_swap_flags = 0
	can_pry = FALSE
	can_bleed = FALSE
	var/cutting_type = /obj/item/plant_cuttings/maw
	meat_type = null
	meat_amount = 0
	bone_amount = 0
	skin_amount = 0
	min_gas = null
	max_gas = null
	minbodytemp = 0
	maxbodytemp = INFINITY
	health = 65
	maxhealth = 65
	faction = "xenoflora"
	ai_holder = null
	natural_weapon = /obj/item/natural_weapon/bite/strong
	a_intent = I_HURT
	var/strike_range = 1
	var/strike_delay = 0
	var/area_strike = FALSE
	var/strike_interval = 3 SECONDS
	var/next_strike = 0
	var/warning
	var/list/petal_colours = list("#FFE3C6", "#FF9191", "#EDBDFF")
	var/toxin_min = 0
	var/toxin_max = 0
	var/toxin_load = 0

/mob/living/simple_animal/xenoflora/Initialize()
	. = ..()
	color = pick(petal_colours)
	toxin_load = rand(toxin_min, toxin_max)

/mob/living/simple_animal/xenoflora/use_tool(obj/item/tool, mob/user, list/click_params)
	if(stat != DEAD || !tool.edge)
		return ..()
	if(do_after(user, 3 SECONDS, src, DO_PUBLIC_UNIQUE) && !QDELETED(src) && user.use_sanity_check(src, tool))
		strip_plant()
	return TRUE

/mob/living/simple_animal/xenoflora/proc/strip_plant()
	if(stat != DEAD || QDELETED(src))
		return
	for(var/i = 1 to 2)
		var/obj/item/plant_cuttings/P = new cutting_type(get_turf(src))
		P.color = color
		P.SetName("[name] [P.name]")
	qdel(src)

/mob/living/simple_animal/xenoflora/SelfMove()
	return FALSE

/mob/living/simple_animal/xenoflora/hit_with_weapon(obj/item/O, mob/living/user, effective_force, hit_zone, list/impact)
	if(O.edge)
		effective_force *= 2
	return ..(O, user, effective_force, hit_zone, impact)

/mob/living/simple_animal/xenoflora/proc/ready_to_strike()
	return isturf(loc) && health > 0 && !incapacitated() && world.time >= next_strike

/mob/living/simple_animal/xenoflora/proc/can_sense(mob/living/carbon/human/H)
	if(QDELETED(H) || H.stat == DEAD || (H.status_flags & NOTARGET) || !isturf(H.loc) || H.is_invisible_to(src))
		return FALSE
	if(H.Adjacent(src))
		return TRUE
	if(strike_range == 2)
		var/turf/between = get_step_towards(src, H)
		return between && !between.density && between.Adjacent(src) && H.Adjacent(between)
	return FALSE

/mob/living/simple_animal/xenoflora/proc/triggered_by(mob/living/carbon/human/H, just_entered = FALSE)
	return TRUE

/mob/living/simple_animal/xenoflora/proc/time_since_step(mob/living/carbon/human/H, just_entered)
	// Crossed runs before Move records the successful step.
	if(just_entered)
		return 0
	if(isnull(H.last_successful_step))
		return INFINITY
	return world.time - H.last_successful_step

/mob/living/simple_animal/xenoflora/proc/smells_blood(mob/living/carbon/human/H)
	for(var/obj/item/organ/external/O in H.organs)
		if(O.status & ORGAN_BLEEDING)
			return TRUE
	return FALSE

/mob/living/simple_animal/xenoflora/handle_special()
	if(!ready_to_strike())
		return
	for(var/mob/living/carbon/human/H in view(strike_range, src))
		if(can_sense(H) && triggered_by(H))
			start_strike(H)
			return

/mob/living/simple_animal/xenoflora/Crossed(atom/movable/AM)
	. = ..()
	if(ishuman(AM) && ready_to_strike() && can_sense(AM) && triggered_by(AM, TRUE))
		start_strike(AM)

/mob/living/simple_animal/xenoflora/proc/start_strike(mob/living/carbon/human/H)
	set waitfor = FALSE
	next_strike = world.time + strike_interval
	if(strike_delay)
		var/turf/aim = H.loc
		visible_message(SPAN_WARNING("\The [src] [warning]"))
		do_windup_animation(H, strike_delay)
		sleep(strike_delay)
		if(QDELETED(src) || !isturf(loc) || health <= 0 || incapacitated())
			return
		if(!can_sense(H) || (!area_strike && H.loc != aim) || !triggered_by(H))
			visible_message(SPAN_NOTICE("\The [src] settles back down."))
			return
	strike(H)

/mob/living/simple_animal/xenoflora/proc/strike(mob/living/carbon/human/H)
	var/obj/item/natural_weapon/jaws = get_natural_weapon()
	var/before = toxin_load ? H.getBruteLoss() : 0
	if(!istype(jaws, /obj/item/natural_weapon/bite) && H.evade_hazard(src))
		creature_strike(get_turf(H), jaws)
		return
	jaws.resolve_attackby(H, src)
	if(toxin_load && !QDELETED(H) && H.getBruteLoss() > before)
		H.adjustToxLoss(toxin_load)

/mob/living/simple_animal/xenoflora/vine
	cutting_type = /obj/item/plant_cuttings/vine
	name = "gallows creeper"
	desc = "Loops of tendon twitch in time with heavy footfalls. Walking softly leaves them still. The loops can be pulled apart by hand."
	icon_state = "alien2-4"
	icon_dead = "alien2-dead"
	petal_colours = list("#A8EB88", "#ADFFDD", "#E5D172")
	health = 90
	maxhealth = 90
	strike_delay = 1 SECOND
	strike_interval = 9 SECONDS
	warning = "uncoils towards the pounding footsteps!"
	var/obj/stop/tendrils/grip
	var/grip_duration = 5 SECONDS

/mob/living/simple_animal/xenoflora/vine/triggered_by(mob/living/carbon/human/H, just_entered = FALSE)
	return MOVING_QUICKLY(H) && time_since_step(H, just_entered) <= 2 SECONDS

/mob/living/simple_animal/xenoflora/vine/strike(mob/living/carbon/human/H)
	if(!(H in view(1, src)))
		return
	for(var/obj/stop/tendrils/other in H.loc)
		if(other.victim == H)
			return
	if(H.evade_grapple(src))
		creature_strike(get_turf(H), get_natural_weapon())
		return
	grip = new(H.loc)
	grip.victim = H
	grip.color = color
	QDEL_IN(grip, grip_duration)
	visible_message(SPAN_DANGER("\The [src] bites down and binds [H]'s legs!"))
	to_chat(H, SPAN_WARNING("Pull the tendrils apart with an empty hand!"))
	..()

/mob/living/simple_animal/xenoflora/vine/death()
	QDEL_NULL(grip)
	return ..()

/mob/living/simple_animal/xenoflora/vine/Destroy()
	QDEL_NULL(grip)
	return ..()

/obj/stop/tendrils
	name = "coiled tendrils"
	desc = "Taut loops of sinew. Pull them apart to release the captive."
	icon = 'icons/obj/flora/jungleflora.dmi'
	icon_state = "grassb1"
	layer = ABOVE_HUMAN_LAYER
	anchored = TRUE

/obj/stop/tendrils/attack_hand(mob/user)
	if(do_after(user, 2 SECONDS, src, DO_PUBLIC_UNIQUE) && !QDELETED(src))
		user.visible_message(SPAN_NOTICE("[user] tears the tendrils apart!"))
		qdel(src)
	return TRUE

/mob/living/simple_animal/xenoflora/spore
	cutting_type = /obj/item/plant_cuttings/spores
	name = "lungrot cap"
	desc = "The sacs swell in the presence of warm breath. Back away before they burst or switch to internals."
	icon = 'icons/obj/flora/jungleflora.dmi'
	icon_state = "meatshroom1"
	icon_dead = "minishroom"
	petal_colours = list("#FFFFFF", "#FFB2B2", "#D5E2FF")
	toxin_min = 8
	toxin_max = 12
	health = 40
	maxhealth = 40
	strike_range = 2
	area_strike = TRUE
	var/pressure_trigger = FALSE
	strike_delay = 2 SECONDS
	strike_interval = 8 SECONDS
	warning = "swells and hisses through its gills!"

/mob/living/simple_animal/xenoflora/spore/can_sense(mob/living/carbon/human/H)
	return ..() && (pressure_trigger || can_inhale(H))

/mob/living/simple_animal/xenoflora/spore/proc/can_inhale(mob/living/carbon/human/H)
	return H.need_breathe() && !H.internal

/mob/living/simple_animal/xenoflora/spore/strike()
	visible_message(SPAN_DANGER("\The [src] vents a cloud of sickly spores!"))
	for(var/mob/living/carbon/human/H in view(strike_range, src))
		if(can_sense(H) && can_inhale(H))
			H.adjustToxLoss(toxin_load)
			H.emote("cough")

/mob/living/simple_animal/xenoflora/blood
	name = "bloodcup"
	desc = "The petals turn towards open wounds. A bead of venom hangs from each tooth."
	icon_state = "flower2-3"
	icon_dead = "flower2-dead"
	petal_colours = list("#FFE388", "#FF8390", "#F58CB3")
	strike_delay = 1 SECONDS
	strike_interval = 6 SECONDS
	warning = "opens towards the scent of fresh blood!"
	toxin_min = 4
	toxin_max = 8
	natural_weapon = /obj/item/natural_weapon/bite

/mob/living/simple_animal/xenoflora/blood/triggered_by(mob/living/carbon/human/H)
	return smells_blood(H)

/mob/living/simple_animal/xenoflora/heel
	name = "boot trap"
	desc = "A ring of teeth lies flat against the soil. Weight on its centre snaps the ring shut."
	icon_state = "alien4-4"
	icon_dead = "alien4-dead"
	petal_colours = list("#BBF978", "#F8CD57", "#EBADFF")
	strike_delay = 0
	strike_interval = 4 SECONDS
	toxin_min = 2
	toxin_max = 5
	natural_weapon = /obj/item/natural_weapon/bite

/mob/living/simple_animal/xenoflora/heel/triggered_by(mob/living/carbon/human/H)
	return H.loc == loc

/mob/living/simple_animal/xenoflora/dusk
	name = "vesper maw"
	desc = "Its barbs fold shut in the light. In deep shadow they drip venom."
	icon_state = "alien3-4"
	icon_dead = "alien3-dead"
	petal_colours = list("#B2A1FF", "#D584EF", "#719FFF")
	strike_delay = 1.5 SECONDS
	strike_interval = 7 SECONDS
	warning = "spreads its barbs in the dark!"
	toxin_min = 6
	toxin_max = 10
	natural_weapon = /obj/item/natural_weapon/bite

/mob/living/simple_animal/xenoflora/dusk/triggered_by(mob/living/carbon/human/H)
	var/turf/T = get_turf(H)
	return T.get_lumcount() <= 0.1

/mob/living/simple_animal/xenoflora/still
	name = "watchman's lily"
	desc = "The flower slowly angles its jaws towards anyone standing still. Keep moving."
	icon_state = "breather-6"
	icon_dead = "breather-dead"
	petal_colours = list("#FF995C", "#FCDA73", "#BCF2D5")
	strike_delay = 1 SECONDS
	strike_interval = 5 SECONDS
	warning = "draws its jaws back!"

/mob/living/simple_animal/xenoflora/still/triggered_by(mob/living/carbon/human/H, just_entered = FALSE)
	return time_since_step(H, just_entered) >= 3 SECONDS

/mob/living/simple_animal/xenoflora/vine/pressure
	name = "noose mat"
	desc = "Its loops lie flat until stepped on. Pull the knot apart by hand."
	icon_state = "vine2-4"
	icon_dead = "vine2-dead"
	petal_colours = list("#FFC18E", "#C2EE80", "#78EDC5")
	strike_delay = 0
	strike_interval = 8 SECONDS
	grip_duration = 4 SECONDS

/mob/living/simple_animal/xenoflora/vine/pressure/triggered_by(mob/living/carbon/human/H)
	return H.loc == loc

/mob/living/simple_animal/xenoflora/vine/blood
	name = "leech briar"
	desc = "Fine hooks reach towards bleeding wounds. The thorns carry venom."
	icon_state = "bush6-4"
	icon_dead = "bush6-dead"
	petal_colours = list("#FF788F", "#FFB675", "#EC83ED")
	strike_delay = 1.5 SECONDS
	strike_interval = 10 SECONDS
	warning = "lifts its hooks towards the blood!"
	grip_duration = 4 SECONDS
	toxin_min = 3
	toxin_max = 7
	natural_weapon = /obj/item/natural_weapon/bite

/mob/living/simple_animal/xenoflora/vine/blood/triggered_by(mob/living/carbon/human/H)
	return smells_blood(H)

/mob/living/simple_animal/xenoflora/vine/light
	name = "sun snare"
	desc = "The tendrils follow pools of bright light. They slacken in shade."
	icon_state = "flower4-4"
	icon_dead = "flower4-dead"
	petal_colours = list("#FFF17A", "#FFAC5E", "#FFCBDD")
	strike_delay = 2 SECONDS
	strike_interval = 12 SECONDS
	warning = "fans its loops into the light!"
	grip_duration = 7 SECONDS

/mob/living/simple_animal/xenoflora/vine/light/triggered_by(mob/living/carbon/human/H)
	var/turf/T = get_turf(H)
	return T.get_lumcount() >= 0.6

/mob/living/simple_animal/xenoflora/vine/tired
	name = "pilgrim's bane"
	desc = "The coils tighten near anyone panting with exhaustion. Rest before approaching."
	icon_state = "bush7-4"
	icon_dead = "bush7-dead"
	petal_colours = list("#95DDFF", "#A291FF", "#89FFBF")
	strike_delay = 1 SECONDS
	strike_interval = 10 SECONDS
	warning = "lashes towards the faltering steps!"
	grip_duration = 6 SECONDS
	toxin_min = 2
	toxin_max = 4
	natural_weapon = /obj/item/natural_weapon/bite

/mob/living/simple_animal/xenoflora/vine/tired/triggered_by(mob/living/carbon/human/H)
	return H.get_stamina() < 40

/mob/living/simple_animal/xenoflora/spore/rush
	name = "rattle puff"
	desc = "The caps rattle at running feet. Their short bursts leave a stinging haze."
	icon = 'icons/obj/flora/hydroponics_growing.dmi'
	icon_state = "mushroom6-4"
	icon_dead = "mushroom6-dead"
	petal_colours = list("#FFF693", "#FDA470", "#D0FB84")
	strike_delay = 0.7 SECONDS
	strike_interval = 5 SECONDS
	warning = "rattles at the pounding footsteps!"
	toxin_min = 4
	toxin_max = 7

/mob/living/simple_animal/xenoflora/spore/rush/triggered_by(mob/living/carbon/human/H, just_entered = FALSE)
	return MOVING_QUICKLY(H) && time_since_step(H, just_entered) <= 2 SECONDS

/mob/living/simple_animal/xenoflora/spore/still
	name = "grave bell"
	desc = "A heavy dust gathers under the bell when someone lingers nearby. Keep moving."
	icon = 'icons/obj/flora/hydroponics_growing.dmi'
	icon_state = "mushroom8-3"
	icon_dead = "mushroom8-dead"
	petal_colours = list("#BEA6FF", "#87EBDD", "#FFADE8")
	strike_delay = 2 SECONDS
	strike_interval = 12 SECONDS
	warning = "sags under a thick layer of spores!"
	toxin_min = 14
	toxin_max = 20

/mob/living/simple_animal/xenoflora/spore/still/triggered_by(mob/living/carbon/human/H, just_entered = FALSE)
	return time_since_step(H, just_entered) >= 3 SECONDS

/mob/living/simple_animal/xenoflora/spore/light
	name = "flarecap"
	desc = "Bright light makes the sacs swell. The caps stay closed in shade."
	icon = 'icons/obj/flora/hydroponics_growing.dmi'
	icon_state = "mushroom2-3"
	icon_dead = "mushroom2-dead"
	petal_colours = list("#FF916B", "#FFD561", "#B6F783")
	strike_delay = 1.5 SECONDS
	strike_interval = 9 SECONDS
	warning = "swells in the glare!"
	toxin_min = 8
	toxin_max = 14

/mob/living/simple_animal/xenoflora/spore/light/triggered_by(mob/living/carbon/human/H)
	var/turf/T = get_turf(H)
	return T.get_lumcount() >= 0.6

/mob/living/simple_animal/xenoflora/spore/contact
	name = "blister puff"
	pressure_trigger = TRUE
	desc = "Stepping on a cap ruptures it immediately. The thick cloud only reaches the neighbouring tiles."
	icon = 'icons/obj/flora/hydroponics_growing.dmi'
	icon_state = "mushroom10-3"
	icon_dead = "mushroom10-dead"
	petal_colours = list("#F7AD86", "#A1D1FF", "#E8ABFC")
	strike_range = 1
	strike_delay = 0
	strike_interval = 10 SECONDS
	toxin_min = 12
	toxin_max = 17

/mob/living/simple_animal/xenoflora/spore/contact/triggered_by(mob/living/carbon/human/H)
	return H.loc == loc

/mob/living/simple_animal/xenoflora/lance_reed
	name = "lance reed"
	desc = "Each hollow stem conceals a long, venomous barb."
	icon_state = "alien1-4"
	icon_dead = "alien1-dead"
	petal_colours = list("#E4FA92")
	natural_weapon = /obj/item/natural_weapon/reed_barb
	strike_delay = 1 SECOND
	strike_interval = 6 SECONDS
	warning = "bends back, exposing a row of barbs!"
	toxin_min = 5
	toxin_max = 9

/obj/item/natural_weapon/reed_barb
	name = "barb"
	attack_verb = list("stabbed")
	force = 16
	sharp = TRUE

/mob/living/simple_animal/xenoflora/spore/sulphur
	name = "sulphur cap"
	desc = "Yellow dust gathers in the folds under the cap. The gills open at the scent of blood."
	icon = 'icons/obj/flora/hydroponics_growing.dmi'
	icon_state = "mushroom10-3"
	icon_dead = "mushroom10-dead"
	petal_colours = list("#FFBF67")
	strike_delay = 1.5 SECONDS
	warning = "opens its gills, spilling yellow dust!"

/mob/living/simple_animal/xenoflora/spore/sulphur/triggered_by(mob/living/carbon/human/H)
	return smells_blood(H)

/mob/living/simple_animal/xenoflora/poison_bud
	name = "needlewort"
	desc = "A small tuft of grey-green leaves. A hollow spine lies folded against the stalk."
	icon = 'icons/map_project/port/needlewort.dmi'
	icon_state = "bud"
	icon_dead = "spent"
	cutting_type = /obj/item/plant_cuttings
	petal_colours = list("#FFFFFF")
	health = 10
	maxhealth = 10
	var/list/roots

/mob/living/simple_animal/xenoflora/poison_bud/Initialize()
	. = ..()
	if(isturf(loc))
		roots = RANGE_TURFS(src, 1) - loc
		for(var/turf/T in roots)
			GLOB.entered_event.register(T, src, PROC_REF(footfall))

/mob/living/simple_animal/xenoflora/poison_bud/proc/uproot()
	for(var/turf/T in roots)
		GLOB.entered_event.unregister(T, src, PROC_REF(footfall))
	roots = null

/mob/living/simple_animal/xenoflora/poison_bud/Destroy()
	uproot()
	return ..()

/mob/living/simple_animal/xenoflora/poison_bud/death(gibbed, deathmessage = "collapses!", show_dead_message)
	uproot()
	return ..()

// Crossed handles the plant's own tile. Never reroll against someone standing still.
/mob/living/simple_animal/xenoflora/poison_bud/handle_special()
	return

/mob/living/simple_animal/xenoflora/poison_bud/proc/footfall(turf/T, atom/movable/AM)
	if(ishuman(AM) && ready_to_strike() && can_sense(AM) && triggered_by(AM, TRUE))
		start_strike(AM)

/mob/living/simple_animal/xenoflora/poison_bud/can_sense(mob/living/carbon/human/H)
	return roots && ..()

/mob/living/simple_animal/xenoflora/poison_bud/triggered_by(mob/living/carbon/human/H, just_entered = FALSE, dice = null)
	if(!just_entered)
		return FALSE
	var/dc = MOVING_QUICKLY(H) ? 15 : (MOVING_DELIBERATELY(H) ? 6 : 10)
	return !H.attribute_check(SKILL_DEXTERITY, dc, isnull(dice) ? skill_roll() : dice)

/mob/living/simple_animal/xenoflora/poison_bud/strike(mob/living/carbon/human/H, dice = null)
	if(!H.evade_hazard(null, 14, dice))
		H.plant_prick()
		deliver_sting(H)
		death(FALSE, "no message")
	flick("sting", src)

/mob/living/simple_animal/xenoflora/poison_bud/proc/deliver_sting(mob/living/carbon/human/H)
	if(H.immune_to_poison())
		return
	var/venom = pick(55;/datum/reagent/toxin, 30;/datum/reagent/toxin/needlewort, 15;/datum/reagent/toxin/needlewort/virulent)
	// The bud is spent immediately. Incubation stays with the body.
	addtimer(new Callback(H, TYPE_PROC_REF(/mob/living/carbon/human, needlewort_onset), venom), rand(3 MINUTES, 10 MINUTES))

/mob/living/carbon/human/proc/needlewort_onset(venom)
	if(stat == DEAD || immune_to_poison() || !reagents)
		return
	var/amount = 3
	if(venom == /datum/reagent/toxin/needlewort/virulent)
		amount = 12
	reagents.add_reagent(venom, amount)

/mob/living/simple_animal/xenoflora/needlewort
	parent_type = /mob/living/simple_animal/xenoflora/poison_bud

/mob/living/simple_animal/xenoflora/needlewort/can_sense(mob/living/carbon/human/H)
	if(!..() || H.chimera || H.mind?.current != H || GLOB.chimera.infected || !GLOB.chimera.available())
		return FALSE
	// Check the player's ban and age. The old body's role flags don't carry over.
	if(H.client && config.use_age_restriction_for_jobs && isnum(H.client.player_age) && H.client.player_age < GLOB.chimera.min_player_age)
		return FALSE
	return GLOB.chimera.can_become_antag(H.mind, ignore_role = TRUE)

/mob/living/simple_animal/xenoflora/needlewort/deliver_sting(mob/living/carbon/human/H)
	GLOB.chimera.infect(H)
