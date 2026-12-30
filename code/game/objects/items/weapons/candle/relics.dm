GLOBAL_LIST_EMPTY(ecclesiarchy_relics)

/obj/item/sacred_relic
	icon = 'icons/obj/weapons/other.dmi'
	icon_state = "cross"
	w_class = ITEM_SIZE_SMALL
	knowledge_favour = 30
	var/radius = 2
	var/next_use = 0
	var/list/graces
	var/instruction

/obj/item/sacred_relic/Initialize()
	. = ..()
	GLOB.ecclesiarchy_relics |= src

/obj/item/sacred_relic/Destroy()
	GLOB.ecclesiarchy_relics -= src
	return ..()

/obj/item/sacred_relic/examine(mob/user, distance)
	. = ..()
	to_chat(user, SPAN_NOTICE("[instruction] [radius ? "Hold it or place it in a reliquary altar." : "Wear it on your belt."]"))

/obj/item/sacred_relic/proc/reaches(atom/target)
	if(!radius)
		var/mob/living/carbon/human/H = loc
		return istype(H) && H.stat != DEAD && H == target && H.belt == src
	var/obj/structure/table/warhammer/big_wood_table/reliquary/A = loc
	if(!held_for_rite() && (!istype(A) || A.installed != src))
		return FALSE
	return chapel_distance(src, target, radius)

/proc/relic_grace(atom/target, kind, include_personal = TRUE)
	var/strength = 0
	for(var/obj/item/sacred_relic/R as anything in GLOB.ecclesiarchy_relics)
		if((include_personal || R.radius) && R.graces?[kind] > strength && R.reaches(target))
			strength = R.graces[kind]
	return strength

/obj/item/sacred_relic/hand
	name = "Hand of Saint Veyra"
	desc = "The bones of a hand lie beneath a gold filigree cross."
	color = "#ffda85"
	radius = 4
	graces = list("daemon" = 60, "exorcism" = 10)
	instruction = "The hand wards off daemons and aids exorcisms."

/obj/item/sacred_relic/bell
	name = "Bell of Absolution"
	icon = 'icons/map_project/port/inquisition.dmi'
	icon_state = "servantbell"
	radius = 5
	graces = list("resolve" = 10)
	instruction = "The bell steadies the mind. Ring it in hand to disrupt nearby daemons for ten seconds."

/mob/living/var/absolution_until

/obj/item/sacred_relic/bell/attack_self(mob/living/user)
	if(!held_for_rite() || user.incapacitated())
		return
	if(world.time < next_use)
		to_chat(user, SPAN_WARNING("The clapper will not move."))
		return
	next_use = world.time + 3 MINUTES
	user.audible_message(SPAN_NOTICE("A silver bell tolls."))
	for(var/mob/living/L in hearers(radius, user))
		if(L.is_pentagrammatic_target())
			L.absolution_until = world.time + 10 SECONDS
			L.Weaken(2)
		if(ishuman(L))
			var/mob/living/carbon/human/H = L
			var/mob/living/simple_animal/borer/D = H.get_daemon()
			if(D)
				D.absolution_until = world.time + 10 SECONDS
				D.stop_contest()

/obj/item/sacred_relic/skull
	name = "Skull of the Penitent"
	icon = 'icons/map_project/fluff_items.dmi'
	icon_state = "skull"
	radius = 3
	graces = list("psyker" = 40)
	instruction = "The silver wards interfere with all psykers within three paces."

/obj/item/sacred_relic/shroud
	name = "Shroud of the Martyr"
	icon = 'icons/obj/drinks.dmi'
	icon_state = "rag"
	slot_flags = SLOT_BELT
	radius = 0
	graces = list("daemon" = 40, "resolve" = 15)
	instruction = "The shroud protects the wearer against daemons and assaults on the mind."

/obj/item/sacred_relic/chalice
	name = "Chalice of Saint Celestine"
	icon = 'icons/obj/food/drink_glasses/goblet.dmi'
	icon_state = "goblet"
	graces = list("exorcism" = 10, "blessing" = 10)
	instruction = "It strengthens exorcisms and prolongs blessings. An officiant may draw holy water into an empty vessel every ten minutes."

/obj/item/sacred_relic/chalice/use_tool(obj/item/tool, mob/living/user, list/click_params)
	if(!istype(tool, /obj/item/reagent_containers))
		return ..()
	var/mob/living/carbon/human/H = user
	if(!istype(H) || !H.can_bless() || !H.Adjacent(src) || !tool.is_open_container() || !tool.reagents || tool.reagents.total_volume || world.time < next_use)
		to_chat(user, SPAN_WARNING("The chalice yields no water."))
		return TRUE
	tool.reagents.add_reagent(/datum/reagent/water/holywater, 20)
	next_use = world.time + 10 MINUTES
	to_chat(user, SPAN_NOTICE("You pour holy water into \the [tool]."))
	return TRUE

/obj/item/sacred_relic/book
	name = "Book of Binding"
	icon = 'icons/obj/books.dmi'
	icon_state = "bible"
	graces = list("inspection" = 20, "exorcism" = 15)
	instruction = "The litanies aid the search for signs of possession and the expulsion of daemons."

/obj/item/sacred_relic/lantern
	name = "Lantern of the Vigil"
	icon = 'icons/obj/tools/flashlights.dmi'
	icon_state = "lantern"
	radius = 4
	graces = list("inspection" = 25, "resolve" = 15)
	instruction = "Its light helps an exorcist discern the marks of Chaos and steadies those nearby."

/obj/item/sacred_relic/lantern/Initialize()
	. = ..()
	set_light(4, 1, "#ffce83")

/obj/item/melee/whip/censer/drusus
	name = "Censer of Saint Drusus"
	default_quality = QUALITY_AVERAGE
	incense_radius = 5
	long_burn = TRUE

/obj/item/sacred_relic/faithful
	name = "Reliquary of the Faithful"
	graces = list("daemon" = 35)
	instruction = "The reliquary interferes with nearby daemons."

/obj/item/melee/whip/censer/thurible
	name = "Ecclesiarch's thurible"
	default_quality = QUALITY_AVERAGE
	long_burn = TRUE

/obj/item/sacred_relic/seal
	name = "Seal of the Ministorum"
	icon = 'icons/map_project/port/inquisition.dmi'
	icon_state = "slip_sealed"
	graces = list("blessing" = 15)
	instruction = "Blessings laid upon nearby arms and armour endure a further quarter of an hour."

/obj/item/sacred_relic/rosarius
	name = "Martyr's Rosarius"
	icon = 'icons/obj/device.dmi'
	icon_state = "rosarius"
	slot_flags = SLOT_BELT
	radius = 0
	graces = list("psyker" = 30)
	instruction = "The rosarius disrupts psychic powers directed at the wearer."

/obj/item/sacred_relic/bones
	name = "Silvered Bones of the Confessor"
	icon = 'icons/obj/xenoarchaeology.dmi'
	icon_state = "bone"
	graces = list("exorcism" = 10)
	instruction = "The bones aid an exorcist in the rite of banishment."

/obj/structure/table/warhammer/big_wood_table/reliquary
	name = "reliquary altar"
	var/obj/item/sacred_relic/installed

/obj/structure/table/warhammer/big_wood_table/reliquary/use_tool(obj/item/tool, mob/user, list/click_params)
	if(!istype(tool, /obj/item/sacred_relic))
		return ..()
	var/obj/item/sacred_relic/R = tool
	if(!R.radius || installed)
		to_chat(user, SPAN_WARNING("The altar accepts a single relic. Personal wards must be worn."))
	else if(user.unEquip(R, src))
		installed = R
		AddOverlays(image(R.icon, icon_state = R.icon_state, pixel_y = 6))
		to_chat(user, SPAN_NOTICE("You set \the [R] in the altar."))
	return TRUE

/obj/structure/table/warhammer/big_wood_table/reliquary/attack_hand(mob/user)
	if(!installed || !user.Adjacent(src) || user.incapacitated())
		return ..()
	var/obj/item/I = installed
	I.forceMove(get_turf(src))
	user.put_in_hands(I)
	return TRUE

/obj/structure/table/warhammer/big_wood_table/reliquary/Exited(atom/movable/AM, atom/newloc)
	. = ..()
	if(AM == installed)
		installed = null
		ClearOverlays()

/obj/structure/table/warhammer/big_wood_table/reliquary/Destroy()
	installed?.forceMove(get_turf(src))
	return ..()
