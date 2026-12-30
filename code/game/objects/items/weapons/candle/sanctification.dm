/obj/item
	var/rite_mark
	var/rite_expires = 0
	var/seal_charges = 0

/obj/item/proc/accepts_blessing()
	if(rite_expires == -1)
		return FALSE
	if(istype(src, /obj/item/material/sword))
		return !istype(src, /obj/item/material/sword/makeshift) && !istype(src, /obj/item/material/sword/replica) && !istype(src, /obj/item/material/sword/katana/replica) && !istype(src, /obj/item/material/sword/plaguebearer)
	var/static/list/eligible = typecacheof(list(
		/obj/item/material/twohanded/ravenor,
		/obj/item/melee,
		/obj/item/powerfist,
		/obj/item/material/knife/combat,
		/obj/item/material/knife/unathi,
		/obj/item/material/knife/ritual,
		/obj/item/material/hatchet/machete,
		/obj/item/clothing/suit/armor,
		/obj/item/clothing/head/helmet,
		/obj/item/clothing/under/guard/uniform/sisterofbattle/repentia
	))
	return !!eligible[type]

/obj/item/proc/active_blessing()
	if(rite_expires == -1 || rite_expires > world.time || seal_charges > 0)
		return rite_mark

/mob/living/proc/recognises_rite(kind)
	switch(kind)
		if("Consecration")
			return HasTrait(/singleton/trait/general/consecration) || HasTrait(/singleton/trait/general/pentagrammatic_knowledge) || HasTrait(/singleton/trait/general/hexagrammatic_knowledge)
		if("Pentagrammatic")
			return HasTrait(/singleton/trait/general/pentagrammatic_knowledge)
		if("Hexagrammatic")
			return HasTrait(/singleton/trait/general/hexagrammatic_knowledge)
	return FALSE

/obj/item/proc/confirm_rite_replacement(mob/living/user)
	var/kind = active_blessing()
	if(!kind)
		return TRUE
	var/message = user.recognises_rite(kind) ? "Replace the existing blessing ([kind]) on \the [src]?" : "This will disturb the runes on \the [src]. Continue?"
	return alert(user, message, "Replace runes", "Cancel", "Continue") == "Continue"

/obj/item/proc/examine_rite(mob/user, kind)
	var/mob/living/L = user
	if(!istype(L) || !L.recognises_rite(kind))
		to_chat(user, SPAN_NOTICE("You see a few runes on \the [src]."))
		return
	var/effect
	var/armor = istype(src, /obj/item/clothing)
	var/seal = istype(src, /obj/item/purity_seal)
	switch(kind)
		if("Consecration")
			if(seal)
				effect = "It strengthens blows against daemons or steadies the wearer's mind."
			else
				effect = armor ? "It adds 15 to the wearer's mental resistance." : "It deals 15% more damage to daemons."
		if("Pentagrammatic")
			if(seal)
				effect = "It strengthens blows against daemons or wards the wearer against them."
			else
				effect = armor ? "It gives a 25% chance to disrupt daemonic powers directed at the wearer." : "It deals 35% more damage to daemons."
		if("Hexagrammatic")
			if(seal)
				effect = "It pierces psychic shields or wards the wearer against psychic powers."
			else
				effect = armor ? "It gives a 25% chance to disrupt psychic powers directed at the wearer." : "Its blows pass through psychic shields."
	var/duration = "The blessing is permanent."
	if(seal)
		duration = "The seal holds [seal_charges] uses."
	else if(seal_charges)
		duration = seal_charges == 1 ? "One use remains." : "[seal_charges] uses remain."
	else if(rite_expires > 0)
		var/minutes = ceil((rite_expires - world.time) / (1 MINUTE))
		duration = minutes == 1 ? "One minute remains." : "[minutes] minutes remain."
	to_chat(user, SPAN_NOTICE("[kind]. [effect] [duration]"))

/obj/item/purity_seal/examine(mob/user, distance, is_adjacent)
	. = ..()
	if(inscription)
		examine_rite(user, inscription)

/obj/item/proc/wear_seal()
	if(!seal_charges)
		return
	seal_charges--
	if(!seal_charges)
		rite_mark = null
		visible_message(SPAN_NOTICE("The wax seal on \the [src] crumbles."))

/obj/item/proc/daemon_strike()
	switch(active_blessing())
		if("Consecration")
			wear_seal()
			return 1.15
		if("Pentagrammatic")
			wear_seal()
			return 1.35
	return 1

/obj/item/melee/whip/censer/daemon_strike()
	. = ..()
	if(cone?.prepared && cone.lit && (cone.recipe == "Consecrated" || cone.recipe == "Banishment"))
		. = max(., 1.15)

/mob/living/carbon/human/proc/rite_choices()
	var/list/choices = list("Consecration")
	if(HasTrait(/singleton/trait/general/pentagrammatic_knowledge))
		choices += "Pentagrammatic"
	if(HasTrait(/singleton/trait/general/hexagrammatic_knowledge))
		choices += "Hexagrammatic"
	return choices

/mob/living/carbon/human/proc/bless_equipment(obj/item/I)
	if(I.seal_charges)
		to_chat(src, SPAN_WARNING("A purity seal already protects it."))
		return
	var/previous_expiry = I.rite_expires
	if(!I.confirm_rite_replacement(src) || !can_bless() || !blessable(I))
		return
	var/list/choices = rite_choices()
	var/kind = length(choices) == 1 ? "Consecration" : input(src, "Choose a blessing. Each rite requires five units of holy water.", "Bless") as null|anything in choices
	if(!kind || !can_bless() || !blessable(I) || !do_after(src, consecration_time(5 SECONDS), I, DO_DEFAULT | DO_USER_UNIQUE_ACT))
		return
	if(!can_bless() || !blessable(I) || !I.accepts_blessing() || !(kind in rite_choices()) || I.seal_charges || I.rite_expires != previous_expiry)
		return
	if(!apply_holy_water(5))
		to_chat(src, SPAN_WARNING("You need five units of holy water."))
		return
	I.rite_mark = kind
	I.rite_expires = world.time + (90 + relic_grace(src, "blessing")) MINUTES
	visible_message(SPAN_NOTICE("\The [src] anoints \the [I] with holy water."))

/obj/item/purity_seal
	name = "purity seal"
	icon = 'icons/map_project/port/inquisition.dmi'
	icon_state = "slip_sealed"
	w_class = ITEM_SIZE_TINY
	var/inscription

/obj/item/purity_seal/Initialize()
	. = ..()
	// 5.6 uses on average. Roll once so the inscription and applied seal agree.
	seal_charges = prob(60) ? 6 : 5

/obj/item/purity_seal/use_before(atom/target, mob/living/user, click_parameters)
	var/obj/item/I = target
	if(!istype(I) || !I.accepts_blessing())
		return ..()
	if(!inscription || I.seal_charges || !user.Adjacent(I) || (I.loc != user && !isturf(I.loc)))
		return TRUE
	var/previous_expiry = I.rite_expires
	if(!I.confirm_rite_replacement(user) || QDELETED(src) || QDELETED(I) || QDELETED(user) || user.incapacitated() || loc != user)
		return TRUE
	if(!I.accepts_blessing() || I.seal_charges || I.rite_expires != previous_expiry || !user.Adjacent(I) || (I.loc != user && !isturf(I.loc)))
		return TRUE
	if(!user.unEquip(src))
		return TRUE
	I.rite_mark = inscription
	I.rite_expires = 0
	I.seal_charges = seal_charges
	to_chat(user, SPAN_NOTICE("You press \the [src] onto \the [I]."))
	qdel(src)
	return TRUE

/obj/item/paper/proc/seal_prayer(mob/living/carbon/human/H, obj/item/flame/candle/C)
	if(!C.lit || C.loc != H)
		to_chat(H, SPAN_WARNING("Hold a burning candle to seal the prayer."))
		return
	var/list/options = H.rite_choices()
	var/kind = input(H, "Choose a purity seal. The rite consumes a prayer, candle wax and five units of holy water.", "Purity seal") as null|anything in options
	if(!kind || QDELETED(src) || !H.can_bless() || !H.blessable(src) || QDELETED(C) || C.loc != H || !C.lit || !blessed_text || blessed_text != info || !(kind in H.rite_choices()))
		return
	if(!C.consume_wax() || C.wax <= 1 MINUTE || !H.apply_holy_water(5))
		to_chat(H, SPAN_WARNING("You need wax and five units of holy water."))
		return
	C.wax -= 1 MINUTE
	var/obj/item/purity_seal/S = new(get_turf(H))
	S.inscription = kind
	qdel(src)
	H.put_in_hands(S)

/mob/living/carbon/human/proc/worn_ward(against_daemon)
	return worn_rite(against_daemon ? "Pentagrammatic" : "Hexagrammatic")

/mob/living/carbon/human/proc/worn_rite(kind)
	for(var/obj/item/I in list(wear_suit, head, w_uniform))
		if(I.active_blessing() == kind)
			return I

/proc/chapel_interference(atom/target, against_daemon, recipient = TRUE)
	if(!target)
		return 0
	var/mob/living/carbon/human/H = target
	var/strength = relic_grace(target, against_daemon ? "daemon" : "psyker", recipient)
	if(recipient && istype(H) && H.worn_ward(against_daemon))
		strength = max(strength, 25)
	if(!against_daemon)
		return incense_near(target, "Hexagrammatic") ? max(strength, 25) : strength
	for(var/obj/item/melee/whip/censer/C as anything in GLOB.burning_censers)
		if(!C.cone?.prepared || !C.cone.lit || (!isturf(C.loc) && !C.held_for_rite()) || !chapel_distance(C, target, C.incense_radius))
			continue
		switch(C.cone.recipe)
			if("Consecrated")
				strength = max(strength, 20)
			if("Absolution")
				strength = max(strength, 15)
			if("Banishment")
				strength = max(strength, 45)
		if(strength < 60 && C.is_sanctuary())
			strength = 60
	return strength

/obj/item/melee/whip/censer/proc/is_sanctuary()
	var/turf/T = loc
	if(!istype(T) || !T.holy || !T.consecrated_floor || !(locate(/obj/item/imperial_relic) in T))
		return FALSE
	var/count = 0
	for(var/obj/item/flame/candle/C in T)
		if(C.blessed && C.lit && !istype(C, /obj/item/flame/candle/scented/incense) && ++count >= 2)
			return TRUE
	return FALSE

/mob/living/carbon/human/proc/faith_resistance()
	var/bonus = relic_grace(src, "resolve")
	if(incense_near(src, "Ecclesiarchy") || incense_near(src, "Martyr"))
		bonus = max(bonus, 10)
	if(worn_rite("Consecration"))
		bonus = max(bonus, 15)
	return bonus

/obj/item/material/twohanded/ravenor/chainsword/consecrated
	name = "runed chainsword"
	default_quality = QUALITY_AVERAGE
	rite_mark = "Pentagrammatic"
	rite_expires = -1

/obj/item/material/twohanded/ravenor/powermaul/ecclesiarchy
	name = "Ecclesiarchy warhammer"
	default_quality = QUALITY_AVERAGE
	rite_mark = "Pentagrammatic"
	rite_expires = -1

/obj/item/material/twohanded/ravenor/sword/broadsword/adamantine/martyr
	name = "martyr's blade"
	default_quality = QUALITY_AVERAGE
	rite_mark = "Pentagrammatic"
	rite_expires = -1

/obj/item/material/twohanded/ravenor/sword/broadsword/adamantine/warded
	name = "runed blade"
	default_quality = QUALITY_AVERAGE
	rite_mark = "Hexagrammatic"
	rite_expires = -1

/obj/item/material/twohanded/ravenor/chainsword/eviscerator/consecrated
	name = "relic eviscerator"
	default_quality = QUALITY_RELIC
	rite_mark = "Pentagrammatic"
	rite_expires = -1

/obj/item/ammo_casing/pistol/consecrated/Initialize()
	. = ..()
	if(BB)
		BB.engraved_rune = pick(/singleton/trait/general/pentagrammatic_knowledge, /singleton/trait/general/hexagrammatic_knowledge)

/obj/item/storage/box/consecrated
	name = "box of engraved revolver rounds"
	startswith = list(/obj/item/ammo_casing/pistol/consecrated = 6)

/obj/item/ammo_casing/shotgun/consecrated/Initialize()
	. = ..()
	if(BB)
		BB.engraved_rune = /singleton/trait/general/pentagrammatic_knowledge

/obj/item/storage/box/consecrated/shotgun
	name = "box of pentagrammatic slugs"
	startswith = list(/obj/item/ammo_casing/shotgun/consecrated = 4)

/obj/item/ammo_magazine/bolt_pistol_magazine/warded
	name = "hexagrammatic bolt pistol magazine"

/obj/item/ammo_magazine/bolt_pistol_magazine/warded/Initialize(mapload, spawn_empty = FALSE)
	. = ..()
	for(var/obj/item/ammo_casing/round in stored_ammo)
		if(round.BB)
			round.BB.engraved_rune = /singleton/trait/general/hexagrammatic_knowledge
