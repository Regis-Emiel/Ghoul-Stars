GLOBAL_LIST_INIT(mimic_protected, list(
	/obj/machinery,
	/obj/structure/table,
	/obj/structure/cable,
	/obj/structure/window,
	/obj/structure/wall_frame,
	/obj/structure/grille,
	/obj/structure/catwalk,
	/obj/structure/ladder,
	/obj/structure/stairs,
	/obj/structure/sign,
	/obj/structure/railing,
	/obj/item/modular_computer
))

/mob/living/simple_animal/hostile/mimic
	ai_holder = /datum/ai_holder/simple_animal/melee/mimic
	name = "crate"
	desc = "A rectangular steel crate."
	icon = 'icons/obj/closets/bases/crate.dmi'
	icon_state = "base"
	icon_living = "base"

	meat_type = /obj/item/reagent_containers/food/snacks/fish/unknown
	response_help = "touches"
	response_disarm = "pushes"
	response_harm = "hits"
	speed = 4
	maxhealth = 100
	health = 100

	harm_intent_damage = 5
	natural_weapon = /obj/item/natural_weapon/bite

	min_gas = null
	max_gas = null
	minbodytemp = 0

	faction = "mimic"
	move_to_delay = 8

	var/weakref/copy_of
	var/weakref/creator // the creator
	var/destroy_objects = 0
	var/knockdown_people = 0
	pass_flags = PASS_FLAG_TABLE

/datum/ai_holder/simple_animal/melee/mimic
	idle_reactions = FALSE
	threaten = FALSE

/datum/ai_holder/simple_animal/melee/mimic/find_target(list/possible_targets, has_targets_list)
	. = ..()

	if(.)
		var/mob/living/simple_animal/hostile/mimic/M = holder
		M.audible_emote("growls at [.]")

/datum/ai_holder/simple_animal/melee/mimic/can_pursue(atom/movable/candidate)
	var/mob/living/simple_animal/hostile/mimic/M = holder
	if(M.creator && M.creator.resolve() == candidate)
		return FALSE
	return ..()


/mob/living/simple_animal/hostile/mimic/Initialize(mapload, obj/o, mob/living/creator)
	. = ..()
	if(o)
		if(ispath(o))
			o = new o(loc)
		CopyObject(o,creator)


/mob/living/simple_animal/hostile/mimic/proc/CopyObject(obj/O, mob/living/creator)

	if((istype(O, /obj/item) || istype(O, /obj/structure)) && !is_type_in_list(O, GLOB.mimic_protected))
		O.forceMove(src)
		copy_of = weakref(O)
		appearance = O
		icon_living = icon_state

		var/obj/item/W = get_natural_weapon()
		if(istype(O, /obj/structure))
			health = (anchored * 50) + 50
			destroy_objects = 1
			if(O.density && O.anchored)
				knockdown_people = 1
				W.force = 2 * initial(W.force)
		else if(istype(O, /obj/item))
			var/obj/item/I = O
			health = 15 * I.w_class
			W.force = 2 + initial(I.force)
			move_to_delay = 2 * I.w_class

		maxhealth = health
		if(creator)
			src.creator = weakref(creator)
			faction = "\ref[creator]" // very unique
		return 1
	return

/mob/living/simple_animal/hostile/mimic/death()
	if(!copy_of)
		return
	var/atom/movable/C = copy_of.resolve()
	..(null, "dies!")
	if(C)
		C.forceMove(src.loc)

		if(istype(C,/obj/structure/closet))
			for(var/atom/movable/M in src)
				M.forceMove(C)

		if(istype(C,/obj/item/storage))
			var/obj/item/storage/S = C
			for(var/atom/movable/M in src)
				if(S.can_be_inserted(M,null,1))
					S.handle_item_insertion(M)
				else
					M.forceMove(src.loc)

		for(var/atom/movable/M in src)
			M.dropInto(loc)
		qdel(src)

/datum/ai_holder/simple_animal/melee/mimic/destroy_surroundings(direction, violent)
	var/mob/living/simple_animal/hostile/mimic/M = holder
	if(M.destroy_objects)
		return ..()
	return FALSE

/mob/living/simple_animal/hostile/mimic/apply_melee_effects(atom/A)
	. = ..()
	if(knockdown_people && isliving(A) && prob(15))
		var/mob/living/L = A
		L.Weaken(1)
		L.visible_message(SPAN_DANGER("\the [src] knocks down \the [L]!"))

/mob/living/simple_animal/hostile/mimic/Destroy()
	copy_of = null
	creator = null
	..()

/mob/living/simple_animal/hostile/mimic/sleeping
	ai_holder = /datum/ai_holder/simple_animal/melee/mimic/sleeping
	var/awake = 0

/mob/living/simple_animal/hostile/mimic/sleeping/Initialize()
	. = ..()
	set_AI_busy(TRUE)

/datum/ai_holder/simple_animal/melee/mimic/sleeping/list_targets()
	var/mob/living/simple_animal/hostile/mimic/sleeping/M = holder
	if(!M.awake)
		return null
	return ..()

/mob/living/simple_animal/hostile/mimic/sleeping/proc/trigger()
	if(!awake)
		src.visible_message("<b>\The [src]</b> starts to move!")
		set_AI_busy(FALSE)
		awake = 1

/mob/living/simple_animal/hostile/mimic/sleeping/adjustBruteLoss(damage)
	if(damage > 0)
		trigger()
	..(damage)

/mob/living/simple_animal/hostile/mimic/sleeping/attack_hand()
	trigger()
	..()

/datum/ai_holder/simple_animal/melee/mimic/sleeping/destroy_surroundings(direction, violent)
	var/mob/living/simple_animal/hostile/mimic/sleeping/M = holder
	if(M.awake)
		return ..()
