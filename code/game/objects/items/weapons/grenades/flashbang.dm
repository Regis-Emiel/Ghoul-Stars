/obj/item/grenade/flashbang
	name = "flashbang"
	desc = "A grenade designed to blind, stun and disorient by means of an extremely bright flash and loud explosion."
	icon_state = "flashbang"
	item_state = "flashbang"
	origin_tech = list(TECH_MATERIAL = 2, TECH_COMBAT = 1)
	var/banglet = 0

/obj/item/grenade/flashbang/triplex
	name = "Militarum triplex stun grenade"
	desc = "A brass-banded assault grenade. Three charges fire in quick succession."
	icon = 'icons/map_project/port/cadian.dmi'
	icon_state = "triplex"
	var/pulses = 0

/obj/screen/fullscreen/flash/triplex
	alpha = 165

/obj/item/grenade/flashbang/triplex/detonate(mob/living/user)
	if(!pulses)
		active = TRUE
		pulse()

/obj/item/grenade/flashbang/triplex/proc/pulse()
	var/turf/T = get_turf(src)
	if(!T)
		qdel(src)
		return
	pulses++
	playsound(T, 'sound/effects/bang.ogg', 25, 1)
	new /obj/effect/smoke/illumination(T, 2, range=5, power=0.6, color="#ffffff")
	for(var/mob/living/carbon/M in view(5, T))
		if(M.eyecheck() < FLASH_PROTECTION_MINOR && !(M.disabilities & BLINDED))
			M.overlay_fullscreen("triplex", /obj/screen/fullscreen/flash/triplex)
			M.clear_fullscreen("triplex", 5)
			M.mod_confused(1)
		if(get_dist(M, T) <= 2 && M.get_sound_volume_multiplier() >= 0.2)
			M.ear_deaf = max(M.ear_deaf, 2)
			if(pulses == 1)
				if(ishuman(M))
					var/mob/living/carbon/human/H = M
					if(istype(H.head, /obj/item/clothing/head/helmet))
						continue
				M.security_impact(12, 12, FALSE, FALSE)
	if(pulses < 3)
		addtimer(new Callback(src, PROC_REF(pulse)), 7)
	else
		qdel(src)

/obj/item/grenade/flashbang/detonate(mob/living/user)
	..()
	var/list/victims = list()
	var/list/objs = list()
	var/turf/T = get_turf(src)
	get_mobs_and_objs_in_view_fast(T, 7, victims, objs)
	for(var/mob/living/carbon/M in victims)
		bang(T, M)

	for(var/obj/blob/B in objs)       		//Blob damage here
		var/damage = round(30/(get_dist(B,T)+1))
		B.damage_health(damage, DAMAGE_SHOCK)

	new/obj/sparks(src.loc)
	new/obj/effect/smoke/illumination(src.loc, 5, range=30, power=1, color="#ffffff")
	qdel(src)

/obj/item/grenade/flashbang/proc/bang(turf/T , mob/living/carbon/M)					// Added a new proc called 'bang' that takes a location and a person to be banged.
	to_chat(M, SPAN_DANGER("BANG"))// Called during the loop that bangs people in lockers/containers and when banging
	playsound(src.loc, 'sound/effects/bang.ogg', 50, 1, 30)		// people in normal view.  Could theroetically be called during other explosions.
																// -- Polymorph

	//Checking for protections
	var/eye_safety = 0
	var/ear_safety = 0
	if(iscarbon(M))
		eye_safety = M.eyecheck()
		if(ishuman(M))
			if(M.get_sound_volume_multiplier() < 0.2)
				ear_safety += 2
			var/mob/living/carbon/human/H = M
			if(istype(H.head, /obj/item/clothing/head/helmet))
				ear_safety += 1

	var/distance = get_dist(M, T)
	var/exposed_eyes = eye_safety < FLASH_PROTECTION_MODERATE && !(M.disabilities & BLINDED)
	var/exposed_ears = !ear_safety || (ear_safety < 2 && distance <= 2)
	if(!exposed_eyes && !exposed_ears)
		return
	if(exposed_eyes)
		M.flash_eyes(FLASH_PROTECTION_MODERATE - eye_safety)
	var/dc = 12 - max(0, distance - 2) - min(2, ear_safety)
	dc -= exposed_eyes ? max(0, eye_safety) : 2
	var/margin = M.security_impact(dc, max(8, 28 - 3 * distance), TRUE)
	M.set_confused(max(M.confused, margin > 0 ? 4 : 1))
	if(!ear_safety)
		var/severity = distance <= 2 ? 3 : (distance <= 5 ? 2 : 1)
		M.ear_damage += rand(0, severity * 2 - 1)
		M.ear_deaf = max(M.ear_deaf, severity * 5)

	//This really should be in mob not every check
	if (M.ear_damage >= 15)
		to_chat(M, SPAN_DANGER("Your ears start to ring badly!"))
	else
		if (M.ear_damage >= 5)
			to_chat(M, SPAN_DANGER("Your ears start to ring!"))


/obj/item/grenade/flashbang/instant/Initialize()
	. = ..()
	name = "arcane energy"
	icon_state = null
	item_state = null
	detonate()

/obj/item/grenade/flashbang/clusterbang//Created by Polymorph, fixed by Sieve
	desc = "Use of this weapon may constiute a war crime in your area, consult your local captain."
	name = "clusterbang"
	icon = 'icons/obj/weapons/grenade.dmi'
	icon_state = "clusterbang"

/obj/item/grenade/flashbang/clusterbang/detonate(mob/living/user)
	var/numspawned = rand(4,8)
	var/again = 0
	for(var/more = numspawned,more > 0,more--)
		if(prob(35))
			again++
			numspawned --

	for(,numspawned > 0, numspawned--)
		new /obj/item/grenade/flashbang/cluster(src.loc)//Launches flashbangs
		playsound(src.loc, 'sound/weapons/armbomb.ogg', 75, 1, -3)

	for(,again > 0, again--)
		new /obj/item/grenade/flashbang/clusterbang/segment(src.loc)//Creates a 'segment' that launches a few more flashbangs
		playsound(src.loc, 'sound/weapons/armbomb.ogg', 75, 1, -3)
	qdel(src)
	return

/obj/item/grenade/flashbang/clusterbang/segment
	desc = "A smaller segment of a clusterbang. Better run."
	name = "clusterbang segment"
	icon = 'icons/obj/weapons/grenade.dmi'
	icon_state = "clusterbang_segment"

/obj/item/grenade/flashbang/clusterbang/segment/New()//Segments should never exist except part of the clusterbang, since these immediately 'do their thing' and asplode
	icon_state = "clusterbang_segment_active"
	active = 1
	banglet = 1
	var/stepdist = rand(1,4)//How far to step
	var/temploc = src.loc//Saves the current location to know where to step away from
	walk_away(src,temploc,stepdist)//I must go, my people need me
	var/dettime = rand(15,60)
	spawn(dettime)
		detonate()
	..()

/obj/item/grenade/flashbang/clusterbang/segment/detonate(mob/living/user)
	var/numspawned = rand(4,8)
	for(var/more = numspawned,more > 0,more--)
		if(prob(35))
			numspawned --

	for(,numspawned > 0, numspawned--)
		new /obj/item/grenade/flashbang/cluster(src.loc)
		playsound(src.loc, 'sound/weapons/armbomb.ogg', 75, 1, -3)
	qdel(src)
	return

/obj/item/grenade/flashbang/cluster/New()//Same concept as the segments, so that all of the parts don't become reliant on the clusterbang
	icon_state = "flashbang_active"
	active = 1
	banglet = 1
	var/stepdist = rand(1,3)
	var/temploc = src.loc
	walk_away(src,temploc,stepdist)
	var/dettime = rand(15,60)
	spawn(dettime)
		detonate()
	..()
