// Both surface levels and attached landing grounds share the same weather.
/obj/overmap/visitable/sector/exoplanet
	var/datum/surface_weather/weather

/obj/overmap/visitable/sector/exoplanet/volcanic
	weather = /datum/surface_weather/heatwave

/obj/overmap/visitable/sector/exoplanet/snow
	weather = /datum/surface_weather/blizzard

/obj/overmap/visitable/sector/exoplanet/desert
	weather = /datum/surface_weather/sandstorm

/datum/surface_weather
	var/starts_at
	var/strength = 0
	var/peak_temperature
	var/tint
	var/overlay = "gust"
	var/opacity = 200
	var/warning
	var/warning_sound

/datum/surface_weather/New()
	starts_at = world.time + rand(5, 10) MINUTES

/datum/surface_weather/heatwave
	peak_temperature = T0C + 125
	tint = "#ff3920"
	overlay = "heat"
	opacity = 150
	warning = "The ground trembles. Waves of heat rise off the rock."
	warning_sound = 'sound/effects/explosionfar.ogg'

/datum/surface_weather/blizzard
	peak_temperature = T0C - 80
	tint = "#d3ecff"
	warning = "The wind picks up, whipping loose snow into the air."
	warning_sound = 'sound/effects/wind/tundra0.ogg'

/datum/surface_weather/sandstorm
	tint = "#edb269"
	warning = "Sand rattles against the ground as the wind rises."
	warning_sound = 'sound/effects/wind/desert0.ogg'

/datum/surface_weather/proc/update(now)
	var/elapsed = now - starts_at
	if(elapsed < 0)
		return
	if(elapsed >= 150 SECONDS)
		strength = 0
		starts_at = now + rand(8, 14) MINUTES
		return
	strength = min(1, elapsed / (60 SECONDS), (150 SECONDS - elapsed) / (30 SECONDS))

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

/mob/living/carbon/human/proc/update_surface_exposure()
	var/turf/T = loc
	var/obj/overmap/visitable/sector/exoplanet/planet
	if(stat != DEAD && istype(T, /turf/simulated) && T.weather_exposed())
		planet = planet_for_level(T.z)
	var/datum/surface_weather/W = planet?.weather
	if(!istype(W))
		if(!isnull(weather_offset))
			weather_offset = null
			remove_attribute_modifier("surface_weather")
		if(screens["surface_weather"])
			clear_fullscreen("surface_weather")
		return
	var/base = planet.atmosphere.temperature
	weather_offset = W.peak_temperature ? (W.peak_temperature - base) * W.strength : 0
	update_weather_comfort(W, base + weather_offset)
	if(client)
		show_surface_weather(W)

/mob/living/carbon/human/proc/show_surface_weather(datum/surface_weather/W)
	var/obj/screen/fullscreen/surface_weather/shade = screens["surface_weather"]
	if(!W.strength || stat != CONSCIOUS)
		if(shade)
			clear_fullscreen("surface_weather")
		return
	if(last_weather_warning != W.starts_at && world.time - W.starts_at < 6 SECONDS)
		last_weather_warning = W.starts_at
		to_chat(src, SPAN_WARNING(W.warning))
		playsound_local(get_turf(src), W.warning_sound, 55)
		if(istype(W, /datum/surface_weather/heatwave))
			shake_camera(src, 2 SECONDS, 1)
	if(!shade)
		shade = overlay_fullscreen("surface_weather", /obj/screen/fullscreen/surface_weather)
	if(shade.color != W.tint || shade.icon_state != W.overlay)
		shade.icon_state = W.overlay
		shade.color = W.tint
	var/target = round(W.opacity * W.strength)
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
