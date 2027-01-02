// One layout type per planet. Each surface draws its own features on the smoothed noise map.
/datum/surface_layout
	var/width
	var/height
	var/stride
	var/offset
	var/list/patches
	var/list/noise
	var/list/elevation
	var/scale

/datum/surface_layout/proc/build(datum/random_map/noise/exoplanet/M, max_x, max_y)
	stride = M.limit_x
	// The noise grid is padded to a square. Neither that padding nor the transition edges are playable.
	var/skip_x = max(0, TRANSITIONEDGE + 1 - M.origin_x)
	var/skip_y = max(0, TRANSITIONEDGE + 1 - M.origin_y)
	offset = skip_y * stride + skip_x
	width = min(stride, max_x - TRANSITIONEDGE - M.origin_x) - skip_x
	height = min(M.limit_y, max_y - TRANSITIONEDGE - M.origin_y) - skip_y
	patches = new /list(length(M.map))
	if(width < 1 || height < 1)
		return
	scale = M.cell_range
	elevation = M.map
	// Repeated strokes must see the same coastline noise.
	noise = elevation.Copy()
	draw(M)
	noise = null
	elevation = null

/datum/surface_layout/proc/draw(datum/random_map/noise/exoplanet/M)
	return

/datum/surface_layout/proc/paint(cell, datum/surface_brush/B)
	var/datum/surface_brush/old = patches[cell]
	if(old?.keep_clear)
		return
	patches[cell] = B
	if(!isnull(B.level))
		elevation[cell] = round(scale * clamp(B.level, 0, 1))

// Follow the original relief even if earlier passes have cut away part of it.
/datum/surface_layout/proc/contour(datum/surface_brush/B, low, high)
	for(var/y = 1 to height)
		CHECK_TICK
		var/row = offset + (y - 1) * stride
		for(var/cell = row + 1 to row + width)
			if(noise[cell] >= low * scale && noise[cell] <= high * scale)
				paint(cell, B)

// Use nested patches for a basin and its banks, a caldera or a clearing.
/datum/surface_layout/proc/patch(datum/surface_brush/B, cx, cy, rx, ry, roughness = 0.35)
	if(rx <= 0 || ry <= 0)
		return
	roughness = clamp(roughness, 0, 0.8)
	var/left = max(1, round(cx - rx * 1.5))
	var/right = min(width, round(cx + rx * 1.5))
	var/bottom = max(1, round(cy - ry * 1.5))
	var/top = min(height, round(cy + ry * 1.5))
	for(var/y = bottom to top)
		if(y % 16 == 0)
			CHECK_TICK
		var/dy = (y - cy) / ry
		var/row = offset + (y - 1) * stride
		for(var/x = left to right)
			var/dx = (x - cx) / rx
			var/cell = row + x
			var/edge = clamp(2 * noise[cell] / scale - 1, -1, 1)
			if(dx * dx + dy * dy <= 1 + roughness * edge)
				paint(cell, B)

// Displace midpoints across the course. Keep both ends fixed for joining branches.
/datum/surface_layout/proc/meander(x1, y1, x2, y2, bends = 4, drift = 0.25)
	var/list/points = list(list(x1, y1), list(x2, y2))
	for(var/pass = 1 to clamp(bends, 0, 7))
		for(var/i in length(points) to 2 step -1)
			var/list/a = points[i-1]
			var/list/b = points[i]
			var/offset = drift * (rand() * 2 - 1)
			var/x = (a[1] + b[1]) / 2 - (b[2] - a[2]) * offset
			var/y = (a[2] + b[2]) / 2 + (b[1] - a[1]) * offset
			points.Insert(i, list(list(clamp(round(x), 1, width), clamp(round(y), 1, height))))
	return points

// Paint the same course at several widths for banks, riverbeds and seams.
/datum/surface_layout/proc/stroke(datum/surface_brush/B, list/points, radius, roughness = 0.25)
	if(radius < 1)
		return
	if(radius == 1)
		roughness = 0
	for(var/i = 2 to length(points))
		var/list/a = points[i-1]
		var/list/b = points[i]
		var/dx = b[1] - a[1]
		var/dy = b[2] - a[2]
		var/steps = max(1, ceil(max(abs(dx), abs(dy)) / max(1, radius / 2)))
		for(var/j = 0 to steps)
			patch(B, round(a[1] + dx * j / steps), round(a[2] + dy * j / steps), radius, radius, roughness)

// North is the first row. Unlisted symbols leave the underlying terrain alone.
/datum/surface_layout/proc/stamp(left, bottom, list/rows, list/palette, size = 1, mirror = FALSE)
	if(size < 1)
		return
	for(var/i = 1 to length(rows))
		CHECK_TICK
		var/line = rows[i]
		var/y0 = bottom + (length(rows) - i) * size
		for(var/j = 1 to length(line))
			var/datum/surface_brush/B = palette[copytext(line, j, j + 1)]
			if(!B)
				continue
			var/x0 = left + (mirror ? length(line) - j : j - 1) * size
			for(var/y = max(1, y0) to min(height, y0 + size - 1))
				for(var/x = max(1, x0) to min(width, x0 + size - 1))
					paint(offset + (y - 1) * stride + x, B)

/datum/surface_brush
	// A null ground uses dry local terrain. Levels run from zero to one.
	var/ground
	var/level
	var/tint
	var/keep_clear = FALSE
	var/ore_chance = 0
	var/detail_chance = 0
	var/grass_chance = 0
	// Multipliers of the local, map-size-adjusted rates.
	var/plants = 0
	var/trees = 0
	var/animals = 0
	var/list/preferred_plants
	var/list/preferred_animals
	var/hazard
	var/hazard_chance = 0

/datum/surface_brush/clearing
	keep_clear = TRUE
	level = 0.45

/datum/surface_brush/rock
	ground = /turf/simulated/mineral
	level = 0.9

/datum/surface_brush/rock/seam
	ore_chance = 15

/datum/surface_brush/scree
	level = 0.8
	detail_chance = 38
	plants = 0.25

/datum/surface_brush/meadow
	level = 0.65
	grass_chance = 55
	plants = 1.5
	animals = 1

/datum/surface_brush/grove
	level = 0.75
	grass_chance = 30
	plants = 0.8
	trees = 1.8
	animals = 0.5

/datum/surface_brush/bank
	level = 0.42
	grass_chance = 35
	plants = 1.5
	trees = 0.4
	animals = 2

/datum/surface_brush/water
	ground = /turf/simulated/floor/exoplanet/water/shallow
	level = 0.1

/datum/surface_brush/ice
	ground = /turf/simulated/floor/exoplanet/ice
	level = 0.15

/turf/simulated/floor/exoplanet
	var/datum/surface_brush/habitat

/datum/random_map/noise/exoplanet/proc/populate_patch(turf/simulated/floor/exoplanet/T, datum/surface_brush/B)
	T.habitat = B
	if(B.tint)
		T.color = B.tint
	if(B.keep_clear || T.type != land_type)
		return
	if(B.hazard && prob(B.hazard_chance))
		new B.hazard(T)
		return
	if(B.grass_chance && prob(B.grass_chance))
		spawn_grass(T)
	if(B.plants && prob(flora_prob * B.plants))
		spawn_flora(T)
	else if(B.trees && prob(large_flora_prob * B.trees))
		spawn_flora(T, TRUE)
	if(B.animals && prob(fauna_prob * B.animals))
		fauna_sites += T
	if(B.detail_chance && !LAZYLEN(T.decals) && prob(B.detail_chance))
		var/image/detail = image_repository.overlay_image('icons/map_project/port/planet_decor.dmi', "scree[rand(1,12)]")
		LAZYADD(T.decals, detail)
		T.AddOverlays(detail)
