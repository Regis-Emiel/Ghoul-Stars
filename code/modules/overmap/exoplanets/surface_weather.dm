// Both surface levels and attached landing grounds share the same weather.
/obj/overmap/visitable/sector/exoplanet
	var/datum/surface_weather/weather
	var/list/weather_types
	var/night_cooling = 3
	var/daylight_share = 0.5
	var/noon_colour = "#ffffff"

/obj/overmap/visitable/sector/exoplanet/proc/roll_weather(delay)
	if(!length(weather_types))
		return
	var/event_type = pickweight(weather_types)
	weather = new event_type()
	weather.starts_at = world.time + delay

/obj/overmap/visitable/sector/exoplanet/proc/set_snow_weather()
	daycycle_range = list(35 MINUTES, 45 MINUTES)
	daylight_share = 0.36
	night_cooling = 6
	noon_colour = "#d3eaff"
	weather_types = list(
		/datum/surface_weather/clear = 35,
		/datum/surface_weather/snowfall = 40,
		/datum/surface_weather/blizzard = 20,
		/datum/surface_weather/whiteout = 5
	)

/obj/overmap/visitable/sector/exoplanet/desert
	daycycle_range = list(30 MINUTES, 40 MINUTES)
	daylight_share = 0.65
	night_cooling = 16
	noon_colour = "#fff1cf"
	weather_types = list(
		/datum/surface_weather/clear = 35,
		/datum/surface_weather/dust = 40,
		/datum/surface_weather/sandstorm = 20,
		/datum/surface_weather/heatwave = 5
	)

/obj/overmap/visitable/sector/exoplanet/grass
	daycycle_range = list(30 MINUTES, 40 MINUTES)
	daylight_share = 0.5
	night_cooling = 5
	noon_colour = "#ffffff"
	weather_types = list(
		/datum/surface_weather/clear = 35,
		/datum/surface_weather/rain = 40,
		/datum/surface_weather/rain/thunder = 20,
		/datum/surface_weather/fog = 5
	)

/obj/overmap/visitable/sector/exoplanet/shrouded
	daycycle_range = list(40 MINUTES, 50 MINUTES)
	daylight_share = 0.28
	night_cooling = 2
	noon_colour = "#d2c4ec"
	weather_types = list(
		/datum/surface_weather/clear = 35,
		/datum/surface_weather/mist = 40,
		/datum/surface_weather/fog/dense = 20,
		/datum/surface_weather/blackout = 5
	)

/obj/overmap/visitable/sector/exoplanet/chlorine
	daycycle_range = list(30 MINUTES, 45 MINUTES)
	daylight_share = 0.45
	night_cooling = 4
	noon_colour = "#e5f2bd"
	weather_types = list(
		/datum/surface_weather/clear = 35,
		/datum/surface_weather/drizzle = 40,
		/datum/surface_weather/corrosive = 20,
		/datum/surface_weather/chemical_fog = 5
	)

/obj/overmap/visitable/sector/exoplanet/volcanic
	daycycle_range = list(25 MINUTES, 35 MINUTES)
	daylight_share = 0.45
	night_cooling = 5
	noon_colour = "#ffb18f"
	weather_types = list(
		/datum/surface_weather/clear = 35,
		/datum/surface_weather/ash = 40,
		/datum/surface_weather/heatwave = 20,
		/datum/surface_weather/ash_storm = 5
	)

/datum/surface_weather
	var/starts_at
	var/strength = 0
	var/peak_temperature
	var/tint
	var/overlay = "gust"
	var/opacity = 200
	var/warning
	var/warning_sound = 'sound/effects/wind/wind_2_1.ogg'
	var/description
	var/shade = 0.25
	var/rainfall = FALSE
	var/irritant = FALSE

/datum/surface_weather/New()
	starts_at = world.time + rand(5, 10) MINUTES

/datum/surface_weather/clear
	shade = 0

/datum/surface_weather/snowfall
	description = "Light snow drifts in the wind."
	warning = "A few flakes of snow drift past."
	tint = "#f0f8ff"
	opacity = 85
	warning_sound = 'sound/effects/wind/tundra1.ogg'

/datum/surface_weather/blizzard
	description = "A blizzard is blowing across the ground."
	peak_temperature = T0C - 34
	tint = "#d3ecff"
	shade = 0.55
	warning = "The wind is picking up. A blizzard is coming."
	warning_sound = 'sound/effects/wind/tundra0.ogg'

/datum/surface_weather/whiteout
	description = "Blowing snow obscures the horizon."
	peak_temperature = T0C - 38
	tint = "#ffffff"
	opacity = 245
	shade = 0.65
	warning = "Walls of snow are closing in. Find shelter before the whiteout."
	warning_sound = 'sound/effects/wind/tundra0.ogg'

/datum/surface_weather/dust
	description = "Dust blows across the ground."
	tint = "#cb9d68"
	opacity = 85
	shade = 0.12
	warning = "The wind stirs up loose dust."
	warning_sound = 'sound/effects/wind/desert1.ogg'

/datum/surface_weather/sandstorm
	description = "The air is thick with blowing sand."
	tint = "#edb269"
	shade = 0.6
	warning = "Sand rattles against the ground. A sandstorm is coming."
	warning_sound = 'sound/effects/wind/desert0.ogg'

/datum/surface_weather/heatwave
	description = "Heat shimmers on the horizon."
	peak_temperature = T0C + 65
	tint = "#ff5920"
	overlay = "heat"
	opacity = 135
	shade = 0
	warning = "The air is getting hotter. A heatwave is building."
	warning_sound = 'sound/effects/wind/desert3.ogg'

/datum/surface_weather/rain
	description = "Steady rain falls from low clouds."
	warning = "The first drops of rain begin to fall."
	tint = "#a8cbdd"
	opacity = 95
	rainfall = TRUE

/datum/surface_weather/rain/thunder
	description = "Heavy rain falls beneath a thunderstorm."
	warning = "Thunder rolls overhead. Heavy rain is coming."
	warning_sound = 'sound/effects/psi/vanderlin/thunder_1.ogg'
	tint = "#879cc0"
	opacity = 160
	shade = 0.65

/datum/surface_weather/mist
	description = "Pale mist drifts over the ground."
	warning = "A thin mist is rising."
	tint = "#bcb2cb"
	overlay = "heat"
	opacity = 95

/datum/surface_weather/fog
	description = "Thick ground fog obscures the horizon."
	warning = "Banks of fog are rolling in."
	tint = "#c2ced4"
	overlay = "heat"
	opacity = 205
	shade = 0.45

/datum/surface_weather/fog/dense
	description = "Dense grey fog hangs over the ground."
	opacity = 235
	shade = 0.65

/datum/surface_weather/blackout
	description = "A mass of black particles blots out the sky."
	warning = "Black clouds are swallowing the last of the light."
	tint = "#190f2d"
	opacity = 115
	shade = 1

/datum/surface_weather/drizzle
	description = "Fine yellow droplets hang in the air."
	warning = "A yellow drizzle begins to fall."
	tint = "#cfd678"
	opacity = 90

/datum/surface_weather/corrosive
	description = "Corrosive rain falls in heavy sheets."
	warning = "An acrid smell carries on the wind. Corrosive rain is coming. Cover up or get indoors."
	tint = "#bace52"
	opacity = 170
	shade = 0.5

/datum/surface_weather/chemical_fog
	description = "A bank of yellow fumes hangs over the marshes."
	warning = "Yellow fumes are gathering. Put on a gas mask or seek shelter."
	tint = "#c9d96c"
	overlay = "heat"
	opacity = 210
	shade = 0.55
	irritant = TRUE

/datum/surface_weather/ash
	description = "Fine ash drifts down from the sky."
	warning = "Flakes of ash begin to fall."
	tint = "#a19894"
	opacity = 105

/datum/surface_weather/ash_storm
	description = "Dark clouds of ash sweep across the ground."
	warning = "A cloud of ash is approaching. Put on a gas mask or seek shelter."
	tint = "#625959"
	opacity = 220
	shade = 0.75
	irritant = TRUE
	warning_sound = 'sound/effects/explosionfar.ogg'

/datum/surface_weather/proc/update(now)
	var/elapsed = now - starts_at
	if(elapsed < 0)
		return
	if(elapsed >= 150 SECONDS)
		strength = 0
		starts_at = now + rand(8, 14) MINUTES
		return TRUE
	if(istype(src, /datum/surface_weather/clear))
		return FALSE
	strength = min(1, elapsed / (60 SECONDS), (150 SECONDS - elapsed) / (30 SECONDS))

/datum/surface_weather/proc/temperature_offset(base, cooling, sun)
	var/night = -cooling * max(0, 1 - 2 * sun)
	if(peak_temperature)
		return night + (peak_temperature - base - night) * strength
	return night

// Most surface ruins keep the planet's area. Use their floors as shelter, leaving roads exposed.
/turf/proc/weather_exposed()
	if(!istype(loc, /area/exoplanet) || !is_outside() || (loc in SSshuttle.shuttle_areas))
		return FALSE
	if(istype(src, /turf/simulated/floor/exoplanet/concrete))
		return istype(src, /turf/simulated/floor/exoplanet/concrete/reinforced/road)
	return istype(src, /turf/simulated/floor/exoplanet) || istype(src, /turf/simulated/open/planetary)

/obj/screen/fullscreen/surface_weather
	icon = 'icons/map_project/port/surface_weather.dmi'
	icon_state = "heat"
	alpha = 0
	var/target_alpha

/mob/living/carbon/human
	var/last_weather_warning = -1
	var/weather_offset
	var/next_weather_effect = 0
	var/weather_entry
	var/last_thunder = -1

/mob/living/carbon/human/proc/update_surface_exposure()
	var/turf/T = loc
	var/obj/overmap/visitable/sector/exoplanet/planet
	if(stat != DEAD && istype(T, /turf/simulated) && T.weather_exposed())
		planet = planet_for_level(T.z)
	var/datum/surface_weather/W = planet?.weather
	if(!istype(W))
		if(!isnull(weather_offset))
			weather_offset = null
			weather_entry = null
			remove_attribute_modifier("surface_weather")
		if(screens["surface_weather"])
			clear_fullscreen("surface_weather")
		return
	if(isnull(weather_entry))
		weather_entry = world.time
	var/base = planet.atmosphere.temperature
	weather_offset = W.temperature_offset(base, planet.night_cooling, planet.sun_position)
	if(W.strength == 1 && world.time >= weather_entry + 15 SECONDS)
		apply_weather_effect(W, world.time)
	update_weather_comfort(W, base + weather_offset)
	if(client)
		show_surface_weather(W)

// Only the minute at peak strength can hurt. Never catch up missed doses.
/mob/living/carbon/human/proc/apply_weather_effect(datum/surface_weather/W, now)
	if(W.strength < 1 || now < next_weather_effect || stat != CONSCIOUS || (MUTATION_SPACERES in mutations))
		return
	if(W.irritant)
		if(!need_breathe() || internal || (wear_mask?.item_flags & ITEM_FLAG_BLOCK_GAS_SMOKE_EFFECT) || (head?.item_flags & ITEM_FLAG_BLOCK_GAS_SMOKE_EFFECT))
			return
		next_weather_effect = now + 35 SECONDS
		adjustOxyLoss(6)
		emote("cough")
	else if(istype(W, /datum/surface_weather/corrosive))
		if((wear_suit?.item_flags & (ITEM_FLAG_THICKMATERIAL | ITEM_FLAG_AIRTIGHT)) && (head?.item_flags & (ITEM_FLAG_THICKMATERIAL | ITEM_FLAG_AIRTIGHT)))
			return
		next_weather_effect = now + 35 SECONDS
		adjustFireLoss(1)
		to_chat(src, SPAN_WARNING("The rain stings your exposed skin."))

/mob/living/carbon/human/proc/show_surface_weather(datum/surface_weather/W)
	var/obj/screen/fullscreen/surface_weather/shade = screens["surface_weather"]
	if(stat == CONSCIOUS && W.warning && last_weather_warning != W.starts_at && world.time >= W.starts_at - 30 SECONDS)
		last_weather_warning = W.starts_at
		to_chat(src, SPAN_WARNING(W.strength ? W.description : W.warning))
		if(!W.strength || !istype(W, /datum/surface_weather/rain/thunder))
			playsound_local(get_turf(src), W.warning_sound, 55)
	if(!W.strength || stat != CONSCIOUS)
		if(shade)
			clear_fullscreen("surface_weather")
		return
	if(!shade)
		shade = overlay_fullscreen("surface_weather", /obj/screen/fullscreen/surface_weather)
	if(shade.color != W.tint || shade.icon_state != W.overlay)
		shade.icon_state = W.overlay
		shade.color = W.tint
	var/target = round(W.opacity * W.strength)
	if(istype(W, /datum/surface_weather/rain/thunder))
		var/bolt = W.starts_at + round((world.time - W.starts_at) / (35 SECONDS)) * (35 SECONDS)
		if(last_thunder != bolt && world.time - bolt < 4 SECONDS)
			last_thunder = bolt
			playsound_local(get_turf(src), W.warning_sound, 45)
			animate(shade, color = "#ffffff", alpha = 190, time = 2)
			animate(color = W.tint, alpha = target, time = 5)
			shade.target_alpha = target
			return
	if(shade.target_alpha != target)
		shade.target_alpha = target
		animate(shade, alpha = target, time = 2 SECONDS)

/mob/living/carbon/human/proc/update_weather_comfort(datum/surface_weather/W, temperature)
	var/heat = 0
	var/cold = 0
	var/dust = 0
	if(!isSynthetic() && species.body_temperature && !(MUTATION_SPACERES in mutations))
		if(temperature >= species.heat_discomfort_level)
			var/protection = get_heat_protection(temperature)
			if(protection < 0.9)
				heat = 1 + (temperature >= species.heat_level_1)
				if(wear_suit && (wear_suit.flags_inv & CLOTHING_BULKY))
					heat++
		else if(temperature <= species.cold_discomfort_level)
			var/protection = get_cold_protection(temperature)
			if(protection < 0.7)
				cold = 1 + (temperature <= species.cold_level_1)
	if(istype(W, /datum/surface_weather/sandstorm) && W.strength >= 0.5)
		dust = 2
	var/list/current = attribute_modifiers?["surface_weather"]
	if(!heat && !cold && !dust)
		if(current)
			remove_attribute_modifier("surface_weather")
		return
	if(current && current[SKILL_VIGOR] == -heat && current[SKILL_DEXTERITY] == -cold && current[SKILL_GUNS] == -dust)
		return
	set_attribute_modifier("surface_weather", list(SKILL_VIGOR = -heat, SKILL_DEXTERITY = -cold, SKILL_GUNS = -dust))
