/datum/map_template/ruin/exoplanet/monasterium
	name = "Ruined Monasterium"
	id = "frontier_monasterium"
	description = "Part of the west aisle has fallen in. A flight of stairs leads down beneath the chapel."
	suffixes = list("frontier/monasterium/monasterium.dmm")
	spawn_cost = 3
	template_flags = TEMPLATE_FLAG_CLEAR_CONTENTS | TEMPLATE_FLAG_NO_RUINS
	ruin_tags = RUIN_HUMAN | RUIN_WRECK

/datum/map_template/ruin/exoplanet/monasterium/init_atoms(list/atoms)
	..()
	var/obj/effect/map_effect/portal/cave_stairs/entrance = locate() in atoms
	entrance?.open_dungeon(/datum/map_template/groomlake/monasterium)

/datum/map_template/groomlake/monasterium
	name = "Monasterium catacombs"
	mappaths = list("maps/random_ruins/exoplanet_ruins/frontier/monasterium/monasterium_crypt.dmm")
	base_turf_for_zs = /turf/unsimulated/wall/groomlake/monasterium

/area/monasterium_crypt
	name = "Catacombs"
	requires_power = FALSE
	dynamic_lighting = TRUE

// The mining temple sets stone floors airless. The catacombs are sealed.
/turf/simulated/floor/warhammer/stone/crypt
	map_airless = FALSE

/turf/simulated/floor/warhammer/stone/crafted_floor/crypt
	map_airless = FALSE

/turf/simulated/floor/warhammer/stone/ancient/crypt
	map_airless = FALSE

/turf/simulated/floor/warhammer/stone/ancient3/crypt
	map_airless = FALSE

// Outdoor dirt chills the room and can be dug out.
/turf/simulated/floor/monasterium
	name = "packed earth"
	icon = 'icons/turf/dirt.dmi'
	icon_state = "dirt1"
	initial_flooring = /singleton/flooring/warhammer/monasterium
	dirty = 0

/singleton/flooring/warhammer/monasterium
	name = "packed earth"
	icon = 'icons/turf/dirt.dmi'
	icon_base = "dirt1"
	color = null
	build_type = null

/turf/simulated/wall/warhammer/monasterium
	name = "stone brick wall"
	icon = 'icons/turf/brickstone.dmi'
	icon_state = "brickstone0"
	walltype = "brickstone"

/turf/simulated/wall/warhammer/monasterium/on_update_icon()
	..()
	// The last two junctions use the original sheet's coordinate names.
	if(icon_state == "brickstone14")
		icon_state = "2,2"
	else if(icon_state == "brickstone15")
		icon_state = "2,1"

/turf/unsimulated/wall/groomlake/monasterium
	name = "rock"
	icon = 'icons/map_project/port/turf/cave.dmi'
	icon_state = "cavewall"
	color = "#605956"

/obj/structure/rubble/monasterium
	name = "fallen masonry"
	icon = 'icons/map_project/furniture_and_decor.dmi'
	icon_state = "cavein"
	desc = "Chunks of dressed stone and plaster."
	emptyprob = 70
	loot = list(
		/obj/item/flame/candle = 5,
		/obj/item/flame/candle/scented/incense = 4,
		/obj/item/fluff_items/skull = 3,
		/obj/item/book/manual/ministorum/prayers = 2,
		/obj/item/reagent_containers/food/drinks/bottle/holywater = 1
	)

/obj/structure/rubble/monasterium/on_update_icon()
	ClearOverlays()
	if(lootleft)
		AddOverlays(image('icons/obj/structures/rubble.dmi', "twinkle[rand(1,3)]"))

/obj/random/loot/monasterium
	name = "Ecclesiarchy effects"
	icon_state = "randomsupply"
	spawn_nothing_percentage = 30

/obj/random/loot/monasterium/spawn_choices()
	return list(
		/obj/item/storage/candle_box/incense = 4,
		/obj/item/book/manual/ministorum/celestine = 3,
		/obj/item/book/manual/ministorum/orders = 2,
		/obj/item/reagent_containers/food/drinks/bottle/holywater = 3,
		/obj/item/melee/whip/censer = 2,
		/obj/item/imperial_relic = 1,
		/obj/item/flame/candle/scented/incense/ecclesiarchy = 2,
		/obj/item/exploration_loot/imperial_book = 1
	)

/obj/spawner/simple/monasterium_saint
	name = "broken statue"
	to_spawn = /obj/structure/statue/verina/broken

/obj/spawner/simple/monasterium_altar
	name = "chapel altar"
	to_spawn = /obj/structure/statue/aquilla/monasterium

/obj/structure/statue/aquilla/monasterium
	pixel_x = -20

/obj/structure/sign/double/monasterium_votive
	name = "votive candles"
	desc = "Pale wax pools around the feet of the candles."
	icon = 'icons/map_project/port/monasterium_votives.dmi'
	icon_state = "trio"
	pixel_x = -16
	pixel_y = -16
	light_range = 3
	light_power = 1
	light_color = "#e09d37"

/obj/structure/sign/double/monasterium_plaque
	name = "stone plaque"
	icon = 'icons/turf/flooring/decals.dmi'
	icon_state = "plaque"
	layer = DECAL_LAYER

/obj/structure/closet/crate/warhammer/is12/monasterium
	anchored = TRUE

/obj/structure/closet/crate/warhammer/is12/monasterium/WillContain()
	if(prob(35))
		return
	var/list/supplies = list(
		/obj/item/book/manual/ministorum/prayers,
		/obj/item/book/manual/ministorum/mass,
		/obj/item/storage/candle_box/incense,
		/obj/item/reagent_containers/food/drinks/bottle/holywater
	)
	return list(pick(supplies))

/obj/structure/closet/crate/warhammer/is12/monasterium/armoury/WillContain()
	if(prob(55))
		return
	var/list/supplies = list(
		/obj/item/ammo_magazine/bolt_pistol_magazine,
		/obj/item/clothing/head/helmet/pilgrimcap/hospitallerhelm,
		/obj/item/flame/candle/scented/incense/hexagrammatic
	)
	return list(pick(supplies))

// The old sheet skips gib4.
/obj/decal/cleanable/blood/gibs/down/monasterium
	random_icon_states = list("gib1", "gib2", "gib3", "gib5", "gib6", "gibdown1")

/obj/random/loot/monasterium/relic
	name = "Monasterium relic"
	spawn_nothing_percentage = 0

/obj/random/loot/monasterium/relic/spawn_choices()
	return list(
		/obj/item/sacred_relic/hand = 1,
		/obj/item/sacred_relic/bell = 1,
		/obj/item/melee/whip/censer/drusus = 1,
		/obj/item/sacred_relic/skull = 1,
		/obj/item/sacred_relic/shroud = 1,
		/obj/item/sacred_relic/chalice = 1,
		/obj/item/sacred_relic/book = 1,
		/obj/item/sacred_relic/lantern = 1
	)

/obj/random/loot/dauntless_relic/spawn_choices()
	return list(
		/obj/item/sacred_relic/faithful = 1,
		/obj/item/melee/whip/censer/thurible = 1,
		/obj/item/sacred_relic/seal = 1,
		/obj/item/sacred_relic/rosarius = 1,
		/obj/item/sacred_relic/bones = 1
	)

// One roll across all categories, including the individual Bloody Rose components.
/obj/random/loot/monasterium/vault
	name = "Sacred Reliquary cache"
	spawn_nothing_percentage = 0

/obj/random/loot/monasterium/vault/spawn_choices()
	return list(
		/obj/random/loot/augmetic/weapon = 4,
		/obj/item/material/twohanded/ravenor/chainsword/consecrated = 6,
		/obj/item/material/twohanded/ravenor/powermaul/ecclesiarchy = 3,
		/obj/item/material/twohanded/ravenor/sword/broadsword/adamantine/martyr = 5,
		/obj/item/material/twohanded/ravenor/sword/broadsword/adamantine/warded = 5,
		/obj/item/material/twohanded/ravenor/chainsword/eviscerator/consecrated = 1,
		/obj/item/clothing/head/helmet/sisterofbattle/brsister = 7,
		/obj/item/clothing/shoes/jackboots/sisterofbattle/brsister = 5,
		/obj/item/clothing/gloves/thick/swat/sister = 4,
		/obj/item/storage/backpack/satchel/warfare/sisterofbattle/brsister = 3,
		/obj/item/clothing/suit/armor/sister/bloodyrosepower = 1,
		/obj/item/gun/projectile/pistol/bolt_pistol/sob = 4,
		/obj/item/gun/projectile/revolver/imperial = 6,
		/obj/item/storage/box/consecrated = 7,
		/obj/item/storage/box/consecrated/shotgun = 5,
		/obj/item/ammo_magazine/bolt_pistol_magazine/warded = 3,
		/obj/item/exploration_loot/shiny_gem/ruby = 10,
		/obj/item/flame/candle/scented/incense/banishment = 10,
		/obj/item/flame/candle/scented/incense/hexagrammatic = 10,
		/obj/item/flame/candle/scented/incense/absolution = 5
	)

/obj/structure/hivedecor/sarcofagus/monasterium
	name = "stone sarcophagus"
	desc = "A narrow seam runs beneath the lid."
	var/offering
	var/searched = FALSE

/obj/structure/hivedecor/sarcofagus/monasterium/noble
	icon_state = "scustom"

/obj/structure/hivedecor/sarcofagus/monasterium/Initialize()
	. = ..()
	if(prob(18))
		offering = pickweight(list(
			/obj/item/fluff_items/skull = 10,
			/obj/item/flame/candle/scented/incense/martyr = 4,
			/obj/item/flame/candle/scented/incense/consecrated = 4,
			/obj/item/reagent_containers/food/drinks/glass2/goblet = 3,
			/obj/item/book/manual/ministorum/prayers = 3,
			/obj/item/material/twohanded/ravenor/knife = 2,
			/obj/item/ammo_casing/pistol/consecrated = 2,
			/obj/item/exploration_loot/shiny_gem/ruby = 1
		))

/obj/structure/hivedecor/sarcofagus/monasterium/attack_hand(mob/user)
	if(!ishuman(user) || !user.Adjacent(src) || user.incapacitated())
		return
	if(searched)
		to_chat(user, SPAN_NOTICE("The grave has already been disturbed."))
		return
	user.visible_message(SPAN_WARNING("\The [user] begins prising open \the [src]."))
	if(!do_after(user, 8 SECONDS, src, DO_DEFAULT | DO_USER_UNIQUE_ACT) || searched || !user.Adjacent(src))
		return
	searched = TRUE
	if(offering)
		var/obj/item/I = new offering(get_turf(user))
		to_chat(user, SPAN_NOTICE("You recover \a [I] from among the bones."))
	else
		to_chat(user, SPAN_NOTICE("Only bones and dust remain."))

// Roll once on first entry.

/obj/landmark/monasterium_hostile
	name = "Monasterium isolated zombie"
	icon = 'icons/effects/crayondecal.dmi'
	icon_state = "x"
	var/horde

/obj/landmark/monasterium_hostile/a
	name = "Monasterium horde A"
	icon_state = "a"
	horde = "A"

/obj/landmark/monasterium_hostile/b
	name = "Monasterium horde B (dormant)"
	icon_state = "b"
	horde = "B"

/obj/landmark/monasterium_hostile/c
	name = "Monasterium horde C"
	icon_state = "c"
	horde = "C"

/obj/landmark/monasterium_hostile/d
	name = "Monasterium horde D"
	icon_state = "d"
	horde = "D"

/obj/landmark/monasterium_hostile/e
	name = "Monasterium horde E"
	icon_state = "e"
	horde = "E"

/obj/landmark/monasterium_hostile/f
	name = "Monasterium horde F"
	icon_state = "f"
	horde = "F"

/obj/landmark/monasterium_hostile/g
	name = "Monasterium horde G"
	icon_state = "g"
	horde = "G"

/obj/landmark/monasterium_hostile/h
	name = "Monasterium horde H"
	icon_state = "h"
	horde = "H"

/obj/landmark/monasterium_hostile/i
	name = "Monasterium horde I"
	icon_state = "i"
	horde = "I"

/obj/landmark/monasterium_hostile/Initialize()
	..()
	var/area/monasterium_crypt/crypt = get_area(src)
	if(istype(crypt))
		var/datum/monasterium_encounter/encounter = crypt.dormant["[z]"]
		if(!encounter)
			encounter = new
			crypt.dormant["[z]"] = encounter
		encounter.graves[get_turf(src)] = horde
	return INITIALIZE_HINT_QDEL

/area/monasterium_crypt
	var/list/dormant = list()

/area/monasterium_crypt/Entered(atom/movable/arrival, atom/oldloc)
	. = ..()
	if(!length(dormant) || !isliving(arrival))
		return
	var/mob/living/L = arrival
	if(L.client && L.stat != DEAD && isturf(L.loc))
		awaken(L.z)

/area/monasterium_crypt/proc/awaken(level)
	var/datum/monasterium_encounter/encounter = dormant["[level]"]
	if(!encounter)
		return
	dormant -= "[level]"
	encounter.spawn_encounter()
	qdel(encounter)

/datum/monasterium_encounter
	var/list/graves = list()

/datum/monasterium_encounter/proc/spawn_encounter()
	if(prob(30))
		raise_dead(horde_spawn_count(16))

/datum/monasterium_encounter/proc/raise_dead(limit)
	var/datum/ai_hordes/hordes = new
	var/spawned = 0
	for(var/turf/T in shuffle(graves))
		if(T.density || (locate(/mob/living) in T))
			continue
		var/mob/living/simple_animal/hostile/plague_zombie/monasterium/Z = new(T)
		var/group = graves[T]
		if(group && group != "B")
			hordes.join(Z.ai_holder, group)
		else
			Z.ai_holder.shot_hearing = 0
			Z.ai_holder.run_hearing = 0
		if(++spawned >= limit)
			break

/mob/living/simple_animal/hostile/plague_zombie/monasterium
	dodgey = 0
	blocky = 0
	skillset = /datum/skillset/combat_animal/undead
	ai_holder = /datum/ai_holder/simple_animal/melee/monasterium

/datum/ai_holder/simple_animal/melee/monasterium
	wander = FALSE
	use_astar = TRUE
	astar_adjacent_proc = TYPE_PROC_REF(/turf, monasterium_routes)
	shot_hearing = 14
	aggression_range = 5
	pursue_warning = TRUE
	var/datum/monasterium_trail/trail

/datum/ai_noise
	var/datum/monasterium_trail/crypt_trail

/datum/ai_holder/simple_animal/melee/monasterium/investigate(turf/site, datum/ai_noise/report)
	..()
	if(!report)
		return
	if(!report.crypt_trail)
		report.crypt_trail = new(site)
	trail = report.crypt_trail
	search_until = world.time + 30 SECONDS

/datum/ai_holder/simple_animal/melee/monasterium/give_up_movement()
	trail = null
	return ..()

/datum/ai_holder/simple_animal/melee/monasterium/calculate_path(atom/A, get_to = 1)
	if(!trail)
		return ..()
	var/turf/step_to_sound = trail.next_step(holder.loc)
	if(!step_to_sound)
		if(trail.finished)
			give_up_movement()
			set_stance(STANCE_IDLE)
		return FALSE
	if(!length(path) || path[1] != step_to_sound)
		path.Cut()
		path += step_to_sound
	return TRUE

// All the dead following one noise share a reverse breadth-first search.
// The keys double as the queue. Each value points one step nearer the sound.
/datum/monasterium_trail
	var/list/steps = list()
	var/index = 1
	var/finished = FALSE
	var/last_slice
	var/static/budget_tick
	var/static/list/pending = list()

/datum/monasterium_trail/New(turf/site)
	steps[site] = site

/datum/monasterium_trail/proc/next_step(turf/from)
	if(finished || steps[from] || last_slice == world.time || (src in pending))
		return steps[from]
	if(!length(pending) && budget_tick != world.time)
		expand()
		return steps[from]

	pending += src
	if(length(pending) == 1)
		addtimer(new Callback(src, PROC_REF(advance_queue)), world.tick_lag)

/datum/monasterium_trail/proc/advance_queue()
	pending.Cut(1, 2)
	var/turf/site = steps[1]
	if(site && (config.run_empty_levels || SSpresence.population(site.z)))
		expand()
	if(length(pending))
		var/datum/monasterium_trail/next = pending[1]
		addtimer(new Callback(next, PROC_REF(advance_queue)), world.tick_lag)

/datum/monasterium_trail/proc/expand()
	budget_tick = world.time
	last_slice = world.time
	var/limit = index + 48
	while(index < limit && index <= length(steps))
		var/turf/T = steps[index++]
		for(var/turf/neighbor in T.monasterium_routes(null))
			if(!steps[neighbor])
				steps[neighbor] = T
	if(index > length(steps))
		finished = TRUE

/turf/proc/monasterium_routes(obj/item/card/id/ID)
	. = CardinalTurfsWithAccess(ID)
	for(var/turf/T in .)
		var/obj/machinery/door/unpowered/jail_door/monasterium/D = locate() in T
		if(D?.density && (D.locked || D.reliquary))
			. -= T

/obj/machinery/door/unpowered/jail_door/monasterium
	var/reliquary = FALSE

/obj/machinery/door/unpowered/jail_door/monasterium/Bumped(atom/AM)
	if(istype(AM, /mob/living/simple_animal))
		if(!reliquary && !locked && !operating && density && !p_open)
			open()
		return
	return ..()

/obj/machinery/door/unpowered/jail_door/monasterium/reliquary
	reliquary = TRUE

/obj/item/monasterium_key
	name = "Sacred Reliquary key"
	desc = "A long iron key with a brass Ecclesiarchy seal."
	icon = 'icons/obj/keys.dmi'
	icon_state = "keys"
	w_class = ITEM_SIZE_TINY
	var/crypt_z

/obj/structure/table/warhammer/rusty_table/monasterium_key

/datum/map_template/groomlake/monasterium/init_atoms(list/atoms)
	..()
	var/obj/effect/map_effect/portal/cave_stairs/up/stairs = entrance?.counterpart
	if(stairs)
		// North and south aisles, outside the reliquary doors.
		party_spawns(stairs, list(
			list(list(-12,4), list(-11,5), list(-10,4), list(-9,5), list(-8,4)),
			list(list(-10,-5), list(-9,-5), list(-8,-6), list(-7,-6), list(-6,-5))
		))
	var/obj/effect/monasterium_glass/entrance/echo = locate() in atoms
	for(var/obj/machinery/door/unpowered/jail_door/monasterium/reliquary/inner/G in atoms)
		G.echo_site = get_turf(echo)
	var/list/sites = list()
	for(var/obj/structure/table/warhammer/rusty_table/monasterium_key/T in atoms)
		sites += get_turf(T)
	if(length(sites))
		var/obj/item/monasterium_key/K = new(pick(sites))
		K.crypt_z = K.z

/obj/machinery/door/unpowered/jail_door/monasterium/reliquary/inner
	name = "Sacred Reliquary gate"
	desc = "An iron gate with a brass Ecclesiarchy seal over the lock."
	locked = TRUE
	var/turf/echo_site

/obj/machinery/door/unpowered/jail_door/monasterium/reliquary/inner/can_open()
	return !locked && ..()

/obj/machinery/door/unpowered/jail_door/monasterium/reliquary/inner/proc/can_unseal(mob/living/carbon/human/H)
	return H.can_officiate() && istype(H.mind.assigned_job, /datum/job/chaplain_militant)

/obj/machinery/door/unpowered/jail_door/monasterium/reliquary/inner/examine(mob/user)
	. = ..()
	if(locked)
		to_chat(user, SPAN_NOTICE("The gate is locked. A plasma cutter could sever the bolt."))
		var/mob/living/carbon/human/H = user
		if(istype(H) && can_unseal(H))
			to_chat(user, SPAN_NOTICE("Touch the seal with an empty hand to begin the rite of unsealing."))

/obj/machinery/door/unpowered/jail_door/monasterium/reliquary/inner/attack_hand(mob/user)
	if(!locked)
		return ..()
	var/mob/living/carbon/human/H = user
	if(!istype(H) || !H.Adjacent(src) || !can_unseal(H))
		to_chat(user, SPAN_WARNING("The gate is locked."))
		return TRUE
	H.visible_message(SPAN_NOTICE("\The [H] lays a hand on the seal and begins to pray."))
	if(do_after(H, 15 SECONDS, src, DO_DEFAULT | DO_USER_UNIQUE_ACT) && !QDELETED(src) && locked && H.Adjacent(src) && can_unseal(H))
		unseal()
	return TRUE

/obj/machinery/door/unpowered/jail_door/monasterium/reliquary/inner/use_tool(obj/item/I, mob/living/user, list/click_params)
	if(!locked)
		return ..()
	if(!user.Adjacent(src) || user.incapacitated())
		return TRUE
	if(istype(I, /obj/item/monasterium_key))
		var/obj/item/monasterium_key/K = I
		if(K.crypt_z == z)
			unseal()
		else
			to_chat(user, SPAN_WARNING("The key will not turn."))
	else if(istype(I, /obj/item/gun/energy/plasmacutter))
		var/obj/item/gun/energy/plasmacutter/C = I
		if(C.slice(user))
			unseal(TRUE)
	else
		to_chat(user, SPAN_WARNING("The gate is locked."))
	return TRUE

/obj/machinery/door/unpowered/jail_door/monasterium/reliquary/inner/on_death()
	if(locked)
		unseal(TRUE)
	qdel(src)

/obj/machinery/door/unpowered/jail_door/monasterium/reliquary/inner/proc/unseal(breached = FALSE)
	if(!locked)
		return
	// All three leaves share a bolt.
	for(var/obj/machinery/door/unpowered/jail_door/monasterium/reliquary/inner/G in range(2, src))
		G.locked = FALSE
		if(G.get_current_health() > 0)
			G.open()
	if(!breached)
		return
	playsound(src, 'sound/weapons/smash.ogg', 100, TRUE)
	var/area/monasterium_crypt/crypt = get_area(src)
	if(!istype(crypt))
		return
	SSai.record_noise(get_turf(src), null, TRUE)
	// The outer gates block the route. Investigate the echo at the eastern passage.
	if(echo_site)
		SSai.record_noise(echo_site, null, TRUE)

/obj/effect/monasterium_glass/entrance

/obj/machinery/door/unpowered/jail_door/monasterium/creaking
	name = "rusted iron gate"
	desc = "The lower hinge is thick with rust."

/obj/machinery/door/unpowered/jail_door/monasterium/creaking/bumpopen(mob/user)
	var/shut = density && !operating
	. = ..()
	if(shut && operating)
		rattle(user)

/obj/machinery/door/unpowered/jail_door/monasterium/creaking/attack_hand(mob/user)
	var/shut = density && !operating
	. = ..()
	if(shut && operating)
		rattle(user)

/obj/machinery/door/unpowered/jail_door/monasterium/creaking/use_tool(obj/item/I, mob/living/user, list/click_params)
	var/shut = density && !operating
	. = ..()
	if(shut && operating)
		rattle(user)

/obj/machinery/door/unpowered/jail_door/monasterium/creaking/proc/rattle(mob/user)
	var/area/monasterium_crypt/crypt = get_area(src)
	if(istype(crypt))
		crypt.disturb(user, get_turf(src), 'sound/effects/doorcreaky.ogg', "The hinges shriek.")

/obj/effect/monasterium_glass
	name = "broken glass"
	desc = "Splinters of stained glass lie across the flagstones."
	icon = 'icons/obj/materials/shards.dmi'
	icon_state = "shards"
	color = "#94c9d8"
	anchored = TRUE
	layer = BELOW_OBJ_LAYER

/obj/effect/monasterium_glass/Crossed(atom/movable/AM)
	. = ..()
	var/area/monasterium_crypt/crypt = get_area(src)
	if(istype(crypt))
		crypt.disturb(AM, get_turf(src), 'sound/effects/glass_step.ogg', "Glass crunches underfoot.")

/area/monasterium_crypt/proc/disturb(mob/living/L, turf/site, noise, message)
	if(!istype(L) || !L.client || L.stat == DEAD || L.attribute_check(SKILL_DEXTERITY, 10))
		return
	playsound(site, noise, 60, TRUE)
	L.audible_message(SPAN_WARNING(message))

