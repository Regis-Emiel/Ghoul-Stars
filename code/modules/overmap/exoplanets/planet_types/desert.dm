/obj/overmap/visitable/sector/exoplanet/desert
	name = "desert exoplanet"
	desc = "An arid exoplanet with sparse biological resources but rich mineral deposits underground."
	color = "#a08444"
	planetary_area = /area/exoplanet/desert
	rock_colors = list(COLOR_BEIGE, COLOR_PALE_YELLOW, COLOR_GRAY80, COLOR_BROWN)
	plant_colors = list("#efdd6f","#7b4a12","#e49135","#ba6222","#5c755e","#420d22")
	surface_layouts = list(
		/datum/surface_layout/template/desert/crescent_dunes,
		/datum/surface_layout/template/desert/dry_wash,
		/datum/surface_layout/template/desert/salt_pans,
		/datum/surface_layout/template/desert/oasis_chain,
		/datum/surface_layout/template/desert/tablelands,
		/datum/surface_layout/template/desert/rift,
		/datum/surface_layout/template/desert/caldera,
		/datum/surface_layout/template/desert/alluvial_fans
	)
	map_generators = list(/datum/random_map/noise/exoplanet/desert, /datum/random_map/noise/ore/rich)
	surface_color = "#d6cca4"
	water_color = null
	has_trees = FALSE
	habitability_weight = HABITABILITY_LOCKED
	fauna_types = list(
		/mob/living/simple_animal/planetary/mite,
		/mob/living/simple_animal/planetary/shellback,
		/mob/living/simple_animal/planetary/dunegrazer,
		/mob/living/simple_animal/planetary/scorpion,
		/mob/living/simple_animal/planetary/stalker,
		/mob/living/simple_animal/hostile/retaliate/beast/antlion
	)
	megafauna_types = list(
		/mob/living/simple_animal/planetary/wyrm,
		/mob/living/simple_animal/hostile/retaliate/beast/antlion/mega
	)

/obj/overmap/visitable/sector/exoplanet/desert/generate_map()
	if(prob(70))
		sun_brightness_modifier = rand(4,8)/10	//deserts are usually :lit:
	..()

/obj/overmap/visitable/sector/exoplanet/desert/generate_atmosphere()
	..()
	atmosphere.temperature = T0C + rand(42, 45)
	atmosphere.update_values()

/obj/overmap/visitable/sector/exoplanet/desert/adapt_seed(datum/seed/S)
	..()
	if(prob(90))
		S.set_trait(TRAIT_REQUIRES_WATER,0)
	else
		S.set_trait(TRAIT_REQUIRES_WATER,1)
		S.set_trait(TRAIT_WATER_CONSUMPTION,1)
	if(prob(75))
		S.set_trait(TRAIT_STINGS,1)
	if(prob(75))
		S.set_trait(TRAIT_CARNIVOROUS,2)
	S.set_trait(TRAIT_SPREAD,0)

/obj/overmap/visitable/sector/exoplanet/desert/plant_catalogue()
	return list(
		wild_plant("colocynth", "vine", "treefruit", "#ddd071", list(/datum/reagent/toxin = list(6), /datum/reagent/nutriment = list(1))),
		wild_plant("benne", "stalk", "nuts", "#dec090", list(/datum/reagent/nutriment = list(5)), growth = "grain"),
		wild_plant("safflower", "flower3", "flower3", "#f79539", list(/datum/reagent/nutriment = list(1), /datum/reagent/kelotane = list(1))),
		wild_plant("senna", "bush5", "ambrosia", "#adc35e", list(/datum/reagent/nutriment/tea = list(1))),
		wild_plant("squill", "flower2", "bulb", "#bc6260", list(/datum/reagent/toxin = list(8)), growth = "root"),
		wild_plant("myrrh", "bush6", "resin", "#c07442", list(/datum/reagent/resinpulp = list(3)), growth = "shrub"),
		wild_plant("mastic", "bush3", "resin", "#f3d394", list(/datum/reagent/resinpulp = list(5)), growth = "shrub"),
		wild_plant("mandrake", "carrot2", "carrot2", "#b48a5c", list(/datum/reagent/drugs/psilocybin = list(2), /datum/reagent/soporific = list(2)), 1, growth = "root"),
		wild_plant("cumin", "stalk2", "rice", "#b69556", list(/datum/reagent/nutriment = list(2), /datum/reagent/blackpepper = list(1))),
		wild_plant("savine", "bush4", "nettles", "#608265", list(/datum/reagent/toxin = list(3), /datum/reagent/toxin/irritanttoxin = list(2)), growth = "shrub"),
		wild_plant("rue", "flower", "ambrosia", "#95a77b", list(/datum/reagent/dylovene = list(1))),
		wild_plant("balsam of Gilead", "bush2", "resin", "#d3a258", list(/datum/reagent/resinpulp = list(3)), growth = "shrub"),
		wild_plant("saffron", "flower4", "flower4", "#df6346", list(/datum/reagent/cinnamon = list(1)), 1),
		wild_plant("samphire", "grass", "stalk", "#92b060", list(/datum/reagent/water = list(5), /datum/reagent/sodiumchloride = list(1), /datum/reagent/nutriment = list(2))),
		wild_plant("burra gookeroo", "vine2", "berry", "#bdab50", list(/datum/reagent/tramadol = list(1))),
		wild_plant("sumbul", "carrot", "carrot", "#ae885f", list(/datum/reagent/soporific = list(2)), growth = "root"),
		wild_plant("tragacanth", "bush7", "resin", "#eee5bd", list(/datum/reagent/resinpulp = list(4)), growth = "shrub"),
		wild_plant("psyllium", "stalk3", "rice", "#99674c", list(/datum/reagent/nutriment = list(4)), growth = "grain")
	)

/obj/overmap/visitable/sector/exoplanet/desert/select_predators()
	var/maw_count = rand(1, 2)
	add_predators(/mob/living/simple_animal/xenoflora/vine, 60, rand(2, 3), list(
		/mob/living/simple_animal/xenoflora/vine/light = list("cuscuta", 20),
		/mob/living/simple_animal/xenoflora/vine/pressure = list("bryonia", 15),
		/mob/living/simple_animal/xenoflora/vine/tired = list("convolvulus", 15),
		/mob/living/simple_animal/xenoflora/vine/blood = list("smilax", 10)
	))
	add_predators(/mob/living/simple_animal/xenoflora, 25, maw_count, list(
		/mob/living/simple_animal/xenoflora/heel = list("dionaea", 10),
		/mob/living/simple_animal/xenoflora/blood = list("drosera", 8),
		/mob/living/simple_animal/xenoflora/still = list("aldrovanda", 7)
	))
	add_predators(/mob/living/simple_animal/xenoflora/spore, 15, rand(1, 3 - maw_count), list(
		/mob/living/simple_animal/xenoflora/spore/light = list("lycoperdon", 7),
		/mob/living/simple_animal/xenoflora/spore/contact = list("geastrum", 5),
		/mob/living/simple_animal/xenoflora/spore/rush = list("battarrea", 3)
	))

/datum/random_map/noise/exoplanet/desert
	descriptor = "desert exoplanet"
	land_type = /turf/simulated/floor/exoplanet/desert

	flora_prob = 5
	large_flora_prob = 0
	ground_detail_prob = 25

/datum/random_map/noise/exoplanet/desert/get_additional_spawns(value, turf/T)
	if(..())
		return
	var/v = noise2value(value)
	if(v > 6 && prob(2))
		new/obj/quicksand(T)

/area/exoplanet/desert
	ambience = list('sound/effects/wind/desert0.ogg','sound/effects/wind/desert1.ogg','sound/effects/wind/desert2.ogg','sound/effects/wind/desert3.ogg','sound/effects/wind/desert4.ogg','sound/effects/wind/desert5.ogg')
	base_turf = /turf/simulated/floor/exoplanet/desert

/obj/quicksand
	name = "quicksand"
	desc = "There is no candy at the bottom."
	icon = 'icons/obj/structures/quicksand.dmi'
	icon_state = "intact0"
	density = FALSE
	anchored = TRUE
	can_buckle = TRUE
	buckle_dir = SOUTH
	var/exposed = FALSE
	var/busy

/obj/quicksand/Initialize()
	. = ..()
	var/turf/T = get_turf(src)
	appearance = T.appearance

/obj/quicksand/user_unbuckle_mob(mob/user)
	if (!can_unbuckle(user))
		return
	if (!user.stat && !user.restrained())
		if(busy)
			to_chat(user, SPAN_NOTICE("\The [buckled_mob] is already getting out, be patient."))
			return
		var/delay = 6 SECONDS
		if(user == buckled_mob)
			delay *=2
			user.visible_message(
				SPAN_NOTICE("\The [user] tries to climb out of \the [src]."),
				SPAN_NOTICE("You begin to pull yourself out of \the [src]."),
				SPAN_NOTICE("You hear water sloshing.")
				)
		else
			user.visible_message(
				SPAN_NOTICE("\The [user] begins pulling \the [buckled_mob] out of \the [src]."),
				SPAN_NOTICE("You begin to pull \the [buckled_mob] out of \the [src]."),
				SPAN_NOTICE("You hear water sloshing.")
				)
		busy = TRUE
		if(do_after(user, delay, src, DO_PUBLIC_UNIQUE) && can_unbuckle(user))
			busy = FALSE
			if(user == buckled_mob)
				if(prob(80))
					to_chat(user, SPAN_WARNING("You slip and fail to get out!"))
					return
				user.visible_message(SPAN_NOTICE("\The [buckled_mob] pulls themselves out of \the [src]."))
			else
				user.visible_message(SPAN_NOTICE("\The [buckled_mob] has been freed from \the [src] by \the [user]."))
			unbuckle_mob()
		else
			busy = FALSE
			to_chat(user, SPAN_WARNING("You slip and fail to get out!"))
			return

/obj/quicksand/unbuckle_mob()
	..()
	update_icon()

/obj/quicksand/buckle_mob(mob/L)
	..()
	update_icon()

/obj/quicksand/on_update_icon()
	if(!exposed)
		return
	icon_state = "open"
	ClearOverlays()
	if(buckled_mob)
		AddOverlays(image(icon,icon_state="overlay",layer=ABOVE_HUMAN_LAYER))

/obj/quicksand/proc/expose()
	if(exposed)
		return
	visible_message(SPAN_WARNING("The upper crust breaks, exposing the treacherous quicksand underneath!"))
	SetName(initial(name))
	desc = initial(desc)
	icon = initial(icon)
	exposed = 1
	update_icon()


/obj/quicksand/use_tool(obj/item/tool, mob/user, list/click_params)
	// Any object - Expose the quicksand
	if (!exposed && tool.force)
		expose()
		return TRUE

	return ..()


/obj/quicksand/Crossed(atom/movable/AM)
	if(isliving(AM))
		var/mob/living/L = AM
		if(L.throwing || L.can_overcome_gravity() || !can_buckle(L) || L.evade_hazard(src, 14))
			return
		buckle_mob(L)
		if(!exposed)
			expose()
		to_chat(L, SPAN_DANGER("You fall into \the [src]!"))

/datum/surface_layout/template/desert/crescent_dunes
	terrain_file = 'maps/planets/desert/crescent_dunes.txt'

/datum/surface_layout/template/desert/dry_wash
	terrain_file = 'maps/planets/desert/dry_wash.txt'

/datum/surface_layout/template/desert/salt_pans
	terrain_file = 'maps/planets/desert/salt_pans.txt'

/datum/surface_layout/template/desert/oasis_chain
	terrain_file = 'maps/planets/desert/oasis_chain.txt'

/datum/surface_layout/template/desert/tablelands
	terrain_file = 'maps/planets/desert/tablelands.txt'

/datum/surface_layout/template/desert/rift
	terrain_file = 'maps/planets/desert/rift.txt'

/datum/surface_layout/template/desert/caldera
	terrain_file = 'maps/planets/desert/caldera.txt'

/datum/surface_layout/template/desert/alluvial_fans
	terrain_file = 'maps/planets/desert/alluvial_fans.txt'
