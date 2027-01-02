// A row spans both surfaces, west first. The first row is the northern edge.
/datum/surface_layout/template
	var/terrain_file

/datum/surface_layout/template/draw(datum/random_map/noise/exoplanet/M)
	var/obj/overmap/visitable/sector/exoplanet/P = planet_for_level(M.origin_z)
	var/list/rows = splittext(replacetext(file2text(terrain_file), ascii2text(13), ""), "\n")
	var/list/key = terrain_key()
	var/start = M.origin_z == P.map_z[2] ? 235 : 0
	for(var/y = 1 to height)
		CHECK_TICK
		var/line = rows[235 - round((y - 0.5) * 235 / height)]
		var/row = offset + (y - 1) * stride
		for(var/x = 1 to width)
			var/col = start + 1 + round((x - 0.5) * 235 / width)
			var/datum/surface_brush/B = key[copytext(line, col, col + 1)]
			if(!B)
				CRASH("Unknown terrain in [terrain_file] at column [col], y [y]")
			paint(row + x, B)

/datum/surface_layout/template/proc/terrain_key()
	return list(
		"." = new /datum/surface_brush/plain,
		"R" = new /datum/surface_brush/rock,
		"s" = new /datum/surface_brush/scree
	)

/datum/surface_brush/plain
	level = 0.5
	plants = 0.18
	animals = 0.12
	grass_chance = 3
	detail_chance = 4

/datum/surface_layout/template/snow/terrain_key()
	var/list/key = ..()
	var/datum/surface_brush/meadow/tundra = new
	tundra.tint = "#dae6df"
	tundra.preferred_plants = list("bearberry", "bistort", "mountain sorrel", "Iceland moss", "gentian")
	tundra.preferred_animals = list(/mob/living/simple_animal/planetary/shaggy, /mob/living/simple_animal/planetary/tundra)
	var/datum/surface_brush/grove/wood = new
	wood.trees = 0.9
	wood.tint = "#c9d9db"
	wood.preferred_plants = list("bilberry", "juniper", "wintergreen", "baneberry")
	var/datum/surface_brush/bank/shore = new
	shore.trees = 0
	shore.tint = "#c6deef"
	shore.preferred_plants = list("bogbean", "angelica", "snowdrop")
	key["i"] = new /datum/surface_brush/ice
	key["m"] = tundra
	key["g"] = wood
	key["b"] = shore
	return key

/datum/surface_layout/template/desert/terrain_key()
	var/list/key = ..()
	var/datum/surface_brush/meadow/scrub = new
	scrub.tint = "#ddd7a7"
	scrub.grass_chance = 22
	scrub.preferred_plants = list("myrrh", "senna", "mastic", "safflower", "tragacanth")
	scrub.preferred_animals = list(/mob/living/simple_animal/planetary/dunegrazer, /mob/living/simple_animal/planetary/shellback)
	var/datum/surface_brush/bank/shore = new
	shore.tint = "#bdd39a"
	shore.preferred_plants = list("samphire", "benne", "psyllium")
	var/datum/surface_brush/slope = new
	slope.level = 0.84
	slope.tint = "#e9b587"
	var/datum/surface_brush/crest = new
	crest.level = 0.7
	var/datum/surface_brush/crust = new
	crust.level = 0.28
	crust.tint = "#e4e1e0"
	var/datum/surface_brush/sink = new
	sink.level = 0.5
	sink.hazard = /obj/quicksand
	sink.hazard_chance = 100
	key["m"] = scrub
	key["b"] = shore
	key["d"] = slope
	key["a"] = crest
	key["c"] = crust
	key["w"] = new /datum/surface_brush/water
	key["Q"] = sink
	return key

/datum/surface_layout/template/lush/terrain_key()
	var/list/key = ..()
	var/datum/surface_brush/plain/glade = key["."]
	glade.grass_chance = 28
	glade.plants = 0.45
	var/datum/surface_brush/meadow/prairie = new
	prairie.tint = "#ebf2bf"
	prairie.preferred_plants = list("cassava", "capsicum", "sabadilla", "manaca")
	prairie.preferred_animals = list(/mob/living/simple_animal/planetary/moss, /mob/living/simple_animal/planetary/thorn)
	var/datum/surface_brush/grove/forest = new
	forest.trees = 1
	forest.tint = "#acd3aa"
	forest.preferred_plants = list("cubeb", "cardamom", "calumba", "betel", "cedron")
	forest.preferred_animals = list(/mob/living/simple_animal/planetary/canopy, /mob/living/simple_animal/planetary/plumebeak, /mob/living/simple_animal/planetary/hookfoot)
	var/datum/surface_brush/bank/bank = new
	bank.trees = 0
	bank.tint = "#b8ead3"
	bank.preferred_plants = list("sarsaparilla", "calabar bean", "croton", "storax", "simaruba")
	key["m"] = prairie
	key["g"] = forest
	key["b"] = bank
	key["w"] = new /datum/surface_brush/water
	return key

/datum/surface_layout/template/shrouded/terrain_key()
	var/list/key = ..()
	var/datum/surface_brush/meadow/moss = new
	moss.grass_chance = 20
	moss.tint = "#b5d4cb"
	moss.preferred_plants = list("cup moss", "club moss", "maidenhair", "mugwort", "cowslip")
	var/datum/surface_brush/grove/thicket = new
	thicket.trees = 1
	thicket.tint = "#c8aad2"
	thicket.preferred_plants = list("scopolia", "birthwort", "belladonna", "bittersweet", "stramonium")
	thicket.preferred_animals = list(/mob/living/simple_animal/planetary/blind, /mob/living/simple_animal/planetary/eyeless)
	var/datum/surface_brush/bank/fungi = new
	fungi.trees = 0
	fungi.grass_chance = 9
	fungi.tint = "#dbbbbc"
	fungi.preferred_plants = list("morel", "blewit", "inkcap", "amanita", "ergot")
	fungi.preferred_animals = list(/mob/living/simple_animal/planetary/tar, /mob/living/simple_animal/planetary/pallid, /mob/living/simple_animal/planetary/floater)
	var/datum/surface_brush/water/pool = new
	pool.ground = /turf/simulated/floor/exoplanet/water/shallow/tar
	key["m"] = moss
	key["g"] = thicket
	key["b"] = fungi
	key["w"] = pool
	// Template cells bypass Shrouded's ordinary leech roll.
	for(var/symbol in list(".", "m", "g", "b", "s"))
		var/datum/surface_brush/B = key[symbol]
		B.hazard = /obj/structure/leech_spawner
		B.hazard_chance = 0.1
	return key

/datum/surface_layout/template/volcanic/terrain_key()
	var/list/key = ..()
	var/datum/surface_brush/rock/ridge = key["R"]
	ridge.ground = /turf/simulated/mineral/volcanic
	var/datum/surface_brush/meadow/lichen = new
	lichen.grass_chance = 14
	lichen.tint = "#d7d8aa"
	lichen.preferred_plants = list("manna lichen", "rock tripe", "stonecrop", "cudweed")
	lichen.preferred_animals = list(/mob/living/simple_animal/planetary/ash, /mob/living/simple_animal/planetary/hound)
	var/datum/surface_brush/meadow/fungi = new
	fungi.grass_chance = 5
	fungi.tint = "#edbc86"
	fungi.preferred_plants = list("puffball", "sulphur tuft", "earthstar")
	fungi.preferred_animals = list(/mob/living/simple_animal/planetary/basalt, /mob/living/simple_animal/planetary/cinder)
	var/datum/surface_brush/bank/clinker = new
	clinker.trees = 0
	clinker.grass_chance = 0
	clinker.detail_chance = 22
	clinker.tint = "#ffa17e"
	clinker.preferred_plants = list("fireweed", "spurge", "southernwood")
	clinker.preferred_animals = list(/mob/living/simple_animal/planetary/furnace)
	var/datum/surface_brush/water/lava = new
	lava.ground = /turf/simulated/floor/exoplanet/lava
	key["m"] = lichen
	key["g"] = fungi
	key["b"] = clinker
	key["w"] = lava
	return key

/datum/surface_layout/template/volcanic/draw(datum/random_map/noise/exoplanet/M)
	..()
	// Keep the old cave generator's ore budget and rich vein ratio on the fixed ridges.
	var/list/rocks = list()
	for(var/cell = 1 to length(patches))
		if(istype(patches[cell], /datum/surface_brush/rock))
			rocks += cell
	var/datum/surface_brush/rock/sparse = new
	sparse.ground = /turf/simulated/mineral/random/volcanic
	var/datum/surface_brush/rock/rich = new
	rich.ground = /turf/simulated/mineral/random/high_chance/volcanic
	var/count = min(length(rocks), round(width * height / 20))
	for(var/i = 1 to count)
		rocks.Swap(i, rand(i, length(rocks)))
		patches[rocks[i]] = prob(75) ? sparse : rich

/datum/surface_layout/template/chlorine/terrain_key()
	var/list/key = ..()
	var/datum/surface_brush/meadow/marsh = new
	marsh.grass_chance = 30
	marsh.tint = "#d4ea99"
	marsh.preferred_plants = list("sedge", "mare's tail", "marshmallow", "brooklime", "blue flag")
	marsh.preferred_animals = list(/mob/living/simple_animal/planetary/bladder, /mob/living/simple_animal/planetary/filter)
	var/datum/surface_brush/grove/wood = new
	wood.tint = "#a9d29d"
	wood.preferred_plants = list("marigold", "smartweed", "sea lavender")
	wood.preferred_animals = list(/mob/living/simple_animal/planetary/veil, /mob/living/simple_animal/planetary/sulphur)
	var/datum/surface_brush/bank/salt = new
	salt.trees = 0
	salt.grass_chance = 8
	salt.tint = "#fff5cb"
	salt.preferred_plants = list("bladderwrack", "sea blite", "sea fennel", "water milfoil")
	salt.preferred_animals = list(/mob/living/simple_animal/planetary/caustic)
	var/datum/surface_brush/water/pool = new
	pool.ground = /turf/simulated/floor/exoplanet/water/acid/chlorine
	key["m"] = marsh
	key["g"] = wood
	key["b"] = salt
	key["w"] = pool
	return key

/proc/is_surface_liquid(turf/T)
	return istype(T, /turf/simulated/floor/exoplanet/water) || istype(T, /turf/simulated/floor/exoplanet/lava)

// Large ruins can straddle a ridge. Require a way out before clearing their immediate perimeter.
/datum/map_template/ruin/proc/open_surface_site(turf/center, allowed_area, prefer_open)
	var/list/site = foothill_bounds(center)
	if(length(site) != (width + 2) * (height + 2))
		return FALSE
	var/turf/low = site[1]
	var/turf/high = site[length(site)]
	var/approach = FALSE
	for(var/turf/T in site)
		if((T.turf_flags & TURF_FLAG_NORUINS) || !istype(get_area(T), allowed_area))
			return FALSE
		if(prefer_open && (T.density || is_surface_liquid(T) || (locate(/obj/quicksand) in T)))
			return FALSE
		if(approach)
			continue
		var/outward
		if(T.x == low.x)
			outward = WEST
		else if(T.x == high.x)
			outward = EAST
		else if(T.y == low.y)
			outward = SOUTH
		else if(T.y == high.y)
			outward = NORTH
		if(outward)
			var/turf/next = get_step(T, outward)
			if(istype(next, /turf/simulated/floor/exoplanet) && !is_surface_liquid(next) && !next.contains_dense_objects() && !(next.turf_flags & TURF_FLAG_NORUINS) && !(locate(/obj/quicksand) in next))
				approach = TRUE
	return approach

/datum/map_template/proc/clear_surface_perimeter(turf/center, area/exoplanet/surface)
	var/list/site = foothill_bounds(center)
	var/turf/low = site[1]
	var/turf/high = site[length(site)]
	for(var/turf/T in site)
		if(T.x != low.x && T.x != high.x && T.y != low.y && T.y != high.y)
			continue
		if(get_area(T) != surface || (T.turf_flags & TURF_FLAG_NORUINS))
			continue
		if(istype(T, /turf/simulated/mineral) || istype(T, /turf/simulated/wall/concrete/city) || is_surface_liquid(T))
			T = T.ChangeTurf(surface.base_turf)
		else if(istype(T, /turf/simulated/floor/exoplanet/concrete/reinforced))
			for(var/obj/structure/rubble/house/debris in T)
				qdel(debris)
		var/obj/quicksand/sink = locate() in T
		if(sink)
			qdel(sink)
		T.turf_flags |= TURF_FLAG_NORUINS
