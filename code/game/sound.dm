//Sound environment defines. Reverb preset for sounds played in an area, see sound datum reference for more.
#define GENERIC 0
#define PADDED_CELL 1
#define ROOM 2
#define BATHROOM 3
#define LIVINGROOM 4
#define STONEROOM 5
#define AUDITORIUM 6
#define CONCERT_HALL 7
#define CAVE 8
#define ARENA 9
#define HANGAR 10
#define CARPETED_HALLWAY 11
#define HALLWAY 12
#define STONE_CORRIDOR 13
#define ALLEY 14
#define FOREST 15
#define CITY 16
#define MOUNTAINS 17
#define QUARRY 18
#define PLAIN 19
#define PARKING_LOT 20
#define SEWER_PIPE 21
#define UNDERWATER 22
#define DRUGGED 23
#define DIZZY 24
#define PSYCHOTIC 25

#define STANDARD_STATION STONEROOM
#define LARGE_ENCLOSED HANGAR
#define SMALL_ENCLOSED BATHROOM
#define TUNNEL_ENCLOSED CAVE
#define LARGE_SOFTFLOOR CARPETED_HALLWAY
#define MEDIUM_SOFTFLOOR LIVINGROOM
#define SMALL_SOFTFLOOR ROOM
#define ASTEROID CAVE
#define SPACE UNDERWATER

GLOBAL_LIST_INIT(shatter_sound,list('sound/effects/Glassbr1.ogg','sound/effects/Glassbr2.ogg','sound/effects/Glassbr3.ogg'))
GLOBAL_LIST_INIT(explosion_sound,list('sound/effects/Explosion1.ogg','sound/effects/Explosion2.ogg'))
GLOBAL_LIST_INIT(spark_sound,list('sound/effects/sparks1.ogg','sound/effects/sparks2.ogg','sound/effects/sparks3.ogg','sound/effects/sparks4.ogg'))
GLOBAL_LIST_INIT(rustle_sound,list('sound/effects/rustle1.ogg','sound/effects/rustle2.ogg','sound/effects/rustle3.ogg','sound/effects/rustle4.ogg','sound/effects/rustle5.ogg'))
GLOBAL_LIST_INIT(punch_sound,list('sound/weapons/punch1.ogg','sound/weapons/punch2.ogg','sound/weapons/punch3.ogg','sound/weapons/punch4.ogg'))
GLOBAL_LIST_INIT(clown_sound,list('sound/effects/clownstep1.ogg','sound/effects/clownstep2.ogg'))
GLOBAL_LIST_INIT(swing_hit_sound,list('sound/weapons/genhit1.ogg', 'sound/weapons/genhit2.ogg', 'sound/weapons/genhit3.ogg'))
GLOBAL_LIST_INIT(hiss_sound,list('sound/voice/hiss1.ogg','sound/voice/hiss2.ogg','sound/voice/hiss3.ogg','sound/voice/hiss4.ogg'))
GLOBAL_LIST_INIT(page_sound,list('sound/effects/pageturn1.ogg', 'sound/effects/pageturn2.ogg','sound/effects/pageturn3.ogg'))
GLOBAL_LIST_INIT(fracture_sound,list('sound/effects/bonebreak1.ogg','sound/effects/bonebreak2.ogg','sound/effects/bonebreak3.ogg','sound/effects/bonebreak4.ogg'))
GLOBAL_LIST_INIT(lighter_sound,list('sound/items/lighter1.ogg','sound/items/lighter2.ogg','sound/items/lighter3.ogg'))
GLOBAL_LIST_INIT(keyboard_sound,list(
	'sound/machines/terminal_button01.ogg',
	'sound/machines/terminal_button02.ogg',
	'sound/machines/terminal_button03.ogg',
	'sound/machines/terminal_button04.ogg',
	'sound/machines/terminal_button05.ogg',
	'sound/machines/terminal_button06.ogg',
	'sound/machines/terminal_button07.ogg',
	'sound/machines/terminal_button08.ogg'
))
GLOBAL_LIST_INIT(keystroke_sound,list('sound/machines/keyboard/keystroke1.ogg','sound/machines/keyboard/keystroke2.ogg','sound/machines/keyboard/keystroke3.ogg','sound/machines/keyboard/keystroke4.ogg'))
GLOBAL_LIST_INIT(switch_sound,list('sound/machines/switch1.ogg','sound/machines/switch2.ogg','sound/machines/switch3.ogg','sound/machines/switch4.ogg'))
GLOBAL_LIST_INIT(button_sound,list('sound/machines/button1.ogg','sound/machines/button2.ogg','sound/machines/button3.ogg','sound/machines/button4.ogg'))
GLOBAL_LIST_INIT(chop_sound,list('sound/weapons/chop1.ogg','sound/weapons/chop2.ogg','sound/weapons/chop3.ogg'))
GLOBAL_LIST_INIT(glasscrack_sound,list('sound/effects/glass_crack1.ogg','sound/effects/glass_crack2.ogg','sound/effects/glass_crack3.ogg','sound/effects/glass_crack4.ogg'))
GLOBAL_LIST_INIT(tray_hit_sound,list('sound/items/trayhit1.ogg', 'sound/items/trayhit2.ogg'))

/proc/playsound(atom/source, soundin, vol as num, vary, extrarange as num, falloff, is_global, frequency, is_ambiance = 0, channel = 0)
	if (isnull(soundin))
		return
	if(vary && isnull(frequency))
		frequency = get_rand_frequency(soundin)
	soundin = get_sfx(soundin) // same sound for everyone

	if(isarea(source))
		error("[source] is an area and is trying to make the sound: [soundin]")
		return
	var/turf/turf_source = get_turf(source)
	if(turf_source?.psi_silence_until > world.time)
		return

 	// Looping through the player list has the added bonus of working for mobs inside containers
	for (var/mob/M in GLOB.player_list)
		if(!M || !M.client)
			continue
		var/mob/listener = istype(M.eyeobj, /mob/observer/eye/astral) ? M.eyeobj : M
		if(get_dist(listener, turf_source) <= (world.view + extrarange) * 2)
			var/turf/T = get_turf(listener)
			if(T && T.z == turf_source.z && (!is_ambiance || M.get_preference_value(/datum/client_preference/play_ambiance) == GLOB.PREF_YES))
				M.playsound_local(turf_source, soundin, vol, vary, frequency, falloff, is_global, extrarange, channel)

var/global/const/FALLOFF_SOUNDS = 0.5

/mob/proc/playsound_local(turf/turf_source, soundin, vol as num, vary, frequency, falloff, is_global, extrarange, channel = 0)
	if (isnull(soundin))
		return
	if(!src.client || ear_deaf > 0)	return
	var/sound/S = soundin
	if(!istype(S))
		S = sound(get_sfx(soundin))
		S.wait = 0 //No queue
		S.channel = channel
		S.volume = vol
		S.environment = -1
		if(frequency)
			S.frequency = frequency
		else if (vary)
			S.frequency = get_rand_frequency(soundin)

	//sound volume falloff with pressure
	var/pressure_factor = 1.0

	S.volume *= get_sound_volume_multiplier()

	var/turf/T = istype(eyeobj, /mob/observer/eye/astral) ? get_turf(eyeobj) : get_turf(src)
	if(T?.psi_silence_until > world.time || turf_source?.psi_silence_until > world.time)
		return
	// 3D sounds, the technology is here!
	if(isturf(turf_source))
		//sound volume falloff with distance
		var/distance = get_dist(T, turf_source)

		S.volume -= max(distance - (world.view + extrarange), 0) * 2 //multiplicative falloff to add on top of natural audio falloff.

		var/datum/gas_mixture/hearer_env = T.return_air()
		var/datum/gas_mixture/source_env = turf_source.return_air()

		if (hearer_env && source_env)
			var/pressure = min(hearer_env.return_pressure(), source_env.return_pressure())

			if (pressure < ONE_ATMOSPHERE)
				pressure_factor = max((pressure - SOUND_MINIMUM_PRESSURE)/(ONE_ATMOSPHERE - SOUND_MINIMUM_PRESSURE), 0)
		else //in space
			pressure_factor = 0

		if (distance <= 1)
			pressure_factor = max(pressure_factor, 0.15)	//hearing through contact

		S.volume *= pressure_factor

		if (S.volume <= 0)
			return	//no volume means no sound

		var/dx = turf_source.x - T.x // Hearing from the right/left
		S.x = dx
		var/dz = turf_source.y - T.y // Hearing from infront/behind
		S.z = dz
		// The y value is for above your head, but there is no ceiling in 2d spessmens.
		S.y = 1
		S.falloff = (falloff ? falloff : FALLOFF_SOUNDS)

	if(!is_global)

		if(istype(src,/mob/living))
			var/mob/living/carbon/M = src
			if (istype(M) && M.hallucination_power > 50 && M.chem_effects[CE_MIND] < 1)
				S.environment = PSYCHOTIC
			else if (M.druggy)
				S.environment = DRUGGED
			else if (M.drowsyness)
				S.environment = DIZZY
			else if (M.is_confused())
				S.environment = DIZZY
			else if (M.stat == UNCONSCIOUS)
				S.environment = UNDERWATER
			else if (T?.is_flooded(M.lying))
				S.environment = UNDERWATER
			else if (pressure_factor < 0.5)
				S.environment = SPACE
			else
				var/area/A = get_area(src)
				S.environment = A.sound_env

		else if (pressure_factor < 0.5)
			S.environment = SPACE
		else
			var/area/A = get_area(src)
			S.environment = A.sound_env

	sound_to(src, S)

/client/proc/playtitlemusic()
	stop_music_player()
	if (get_preference_value(/datum/client_preference/play_lobby_music) == GLOB.PREF_YES)
		sound_to(src, GLOB.using_map.lobby_track.get_sound())
		to_chat(src, GLOB.using_map.lobby_track.get_info())

/proc/get_rand_frequency(soundin)
	// Keep the 48 kHz reports within four percent of their recorded pitch.
	switch(soundin)
		if ("bolt_pistol", "bolt_rifle", "bolt_astartes", "bolt_heavy", "autocannon")
			return rand(46080, 49920)
	return rand(32000, 55000)

/proc/get_sfx(soundin)
	if(istext(soundin))
		switch(soundin)
			if ("bolt_pistol") soundin = pick('sound/warhammer/gunshot/50_pistol_1.ogg', 'sound/warhammer/gunshot/50_pistol_2.ogg')
			if ("bolt_rifle") soundin = pick('sound/warhammer/gunshot/75_boltgun_1.ogg', 'sound/warhammer/gunshot/75_boltgun_2.ogg', 'sound/warhammer/gunshot/75_boltgun_3.ogg')
			if ("bolt_astartes") soundin = pick('sound/warhammer/gunshot/95_astartes_1.ogg', 'sound/warhammer/gunshot/95_astartes_2.ogg')
			if ("bolt_heavy") soundin = pick('sound/warhammer/gunshot/34_1mm_heavy_1.ogg', 'sound/warhammer/gunshot/34_1mm_heavy_2.ogg')
			if ("autocannon") soundin = pick('sound/warhammer/gunshot/autocannon_1.ogg', 'sound/warhammer/gunshot/autocannon_2.ogg', 'sound/warhammer/gunshot/autocannon_3.ogg')
			if ("shatter") soundin = pick(GLOB.shatter_sound)
			if ("explosion") soundin = pick(GLOB.explosion_sound)
			if ("sparks") soundin = pick(GLOB.spark_sound)
			if ("rustle") soundin = pick(GLOB.rustle_sound)
			if ("punch") soundin = pick(GLOB.punch_sound)
			if ("clownstep") soundin = pick(GLOB.clown_sound)
			if ("xeno_claw") soundin = pick('sound/weapons/cm13/alien_claw_flesh1.ogg', 'sound/weapons/cm13/alien_claw_flesh2.ogg', 'sound/weapons/cm13/alien_claw_flesh3.ogg')
			if ("xeno_bite") soundin = pick('sound/weapons/cm13/alien_bite1.ogg', 'sound/weapons/cm13/alien_bite2.ogg')
			if ("genestealer_death") soundin = pick('sound/voice/cm13/alien_death.ogg', 'sound/voice/cm13/alien_death2.ogg')
			if ("swing_hit") soundin = pick(GLOB.swing_hit_sound)
			if ("airlock_impact") soundin = pick('sound/machines/vanderlin/metalimpact1.ogg', 'sound/machines/vanderlin/metalimpact2.ogg')
			if ("draw_sword") soundin = pick('sound/weapons/melee/draw/small1.ogg', 'sound/weapons/melee/draw/small2.ogg')
			if ("draw_longsword") soundin = pick('sound/weapons/melee/draw/large1.ogg', 'sound/weapons/melee/draw/large2.ogg')
			if ("bladed_med_swing") soundin = pick('sound/weapons/melee/bladed/med1.ogg', 'sound/weapons/melee/bladed/med2.ogg', 'sound/weapons/melee/bladed/med3.ogg')
			if ("bladed_large_swing") soundin = pick('sound/weapons/melee/bladed/large1.ogg', 'sound/weapons/melee/bladed/large2.ogg', 'sound/weapons/melee/bladed/large3.ogg')
			if ("blunt_med_swing") soundin = pick('sound/weapons/melee/blunt/med1.ogg', 'sound/weapons/melee/blunt/med2.ogg', 'sound/weapons/melee/blunt/med3.ogg')
			if ("blunt_huge_swing") soundin = pick('sound/weapons/melee/blunt/huge1.ogg', 'sound/weapons/melee/blunt/huge2.ogg', 'sound/weapons/melee/blunt/huge3.ogg')
			if ("hiss") soundin = pick(GLOB.hiss_sound)
			if ("pageturn") soundin = pick(GLOB.page_sound)
			if ("fracture") soundin = pick(GLOB.fracture_sound)
			if ("light_bic") soundin = pick(GLOB.lighter_sound)
			if ("keyboard") soundin = pick(GLOB.keyboard_sound)
			if ("keystroke") soundin = pick(GLOB.keystroke_sound)
			if ("switch") soundin = pick(GLOB.switch_sound)
			if ("button") soundin = pick(GLOB.button_sound)
			if ("chop") soundin = pick(GLOB.chop_sound)
			if ("glasscrack") soundin = pick(GLOB.glasscrack_sound)
			if ("tray_hit") soundin = pick(GLOB.tray_hit_sound)
	return soundin

/client/verb/stop_sounds()
	set name = "Stop All Sounds"
	set desc = "Stop all sounds that are currently playing on your client."
	set category = null

	stop_music_player()
	sound_to(usr, sound(null))

/client
	// Playback gain by track, matched to -40.5 LUFS before the volume slider.
	var/static/list/music_sets = list(
		"Imperial" = list(
			'sound/newmusic/Hab.ogg' = 0.60744,
			'sound/newmusic/Chapel1.ogg' = 0.94189
		),
		"Saintly" = list(
			'sound/music/monastary.ogg' = 0.11708,
			'sound/newmusic/TUPE-CHURCH1.ogg' = 0.13459,
			'sound/newmusic/Outpost1.ogg' = 1.51182
		),
		"Ambient" = list(
			'sound/newmusic/General_Ambient3.ogg' = 1.00231,
			'sound/newmusic/General_Ambient2.ogg' = 0.75770,
			'sound/newmusic/Lab_Experiment.ogg' = 0.67220
		),
		"Frontier" = list(
			'sound/newmusic/TUPE-WESTERN1.ogg' = 0.12009,
			'sound/newmusic/WILDERNESS.ogg' = 0.36266,
			'sound/ambience/forest.ogg' = 0.09016,
			'sound/music/village.ogg' = 0.06449,
			'sound/newmusic/Inn_Ambient.ogg' = 0.37411,
			'sound/newmusic/TUPE-BUILDIN1.ogg' = 0.13474,
			'sound/music/warfare_ambience.ogg' = 0.26122,
			'sound/music/trench_bgm.ogg' = 0.26152,
			'sound/music/inn.ogg' = 0.05105
		),
		"Dark" = list(
			'sound/newmusic/TUPE-SOMBRE1.ogg' = 0.10752,
			'sound/newmusic/Caves_Dark.ogg' = 0.93541,
			'sound/music/caves.ogg' = 0.11521,
			'sound/newmusic/TAPE-GRIMDARK1.ogg' = 0.35035,
			'sound/newmusic/Caves_Terror.ogg' = 0.98514,
			'sound/newmusic/TUPE-SOMBRE2.ogg' = 0.12023
		),
		"Seolite" = list(
			'sound/newmusic/DUNGEONLOWER.ogg' = 0.34159,
			'sound/newmusic/lovecraft1.ogg' = 0.42658,
			'sound/newmusic/lovecraft2.ogg' = 0.53580
		),
		"Apocalypse" = list(
			'sound/newmusic/apocalypse/main_menu.ogg' = 0.07727,
			'sound/newmusic/apocalypse/ncr15_main.ogg' = 0.07595,
			'sound/newmusic/apocalypse/ncr15_vault.ogg' = 0.07499,
			'sound/newmusic/apocalypse/dayglow_main.ogg' = 0.07647,
			'sound/newmusic/apocalypse/dayglow_ranch.ogg' = 0.08570,
			'sound/newmusic/apocalypse/elko_ruins.ogg' = 0.08610
		)
	)
	var/music_set = "Imperial"
	var/music_volume = 20
	var/music_index = 1
	var/sound/music_track
	var/music_playing = FALSE
	var/music_session = 0

/client/verb/music_player()
	set name = "Music Player"
	set category = null

	if(isnewplayer(mob))
		to_chat(src, SPAN_NOTICE("The music player is available after you join the round."))
		return
	while(mob && !isnewplayer(mob))
		var/list/options = list(music_playing ? "Pause" : "Play", "Next", "Volume") + music_sets
		var/choice = input(src, "[music_set] [music_index]/[length(music_sets[music_set])]  |  [music_playing ? "Playing" : "Paused"]  |  Volume [music_volume]%", "Music Player") as null|anything in options
		if(!choice || !mob || isnewplayer(mob))
			return
		if(choice == "Volume")
			var/volume = input(src, "Volume (0-100)", "Music Player", music_volume) as null|num
			if(isnull(volume))
				continue
			music_volume = clamp(round(volume), 0, 100)
			update_music_track()
		else if(choice == "Pause")
			music_playing = FALSE
			music_session++
			update_music_track()
		else if(choice == "Play")
			if(!music_playing)
				play_music_set()
		else if(choice == "Next")
			select_music_set(music_set, music_playing, next_music_index())
		else if(choice != music_set && (choice in music_sets))
			select_music_set(choice, music_playing)

/client/proc/next_music_index()
	return (music_index % length(music_sets[music_set])) + 1

/client/proc/select_music_set(selection, autoplay, index = 1)
	stop_music_player()
	music_set = selection
	music_index = index
	if(autoplay)
		play_music_set()

/client/proc/enter_seolite_music()
	var/static/list/visited = list()
	if(visited[ckey])
		return
	visited[ckey] = TRUE
	if(music_set != "Seolite" || !music_playing)
		select_music_set("Seolite", TRUE)

/client/proc/stop_music_player()
	music_session++
	music_playing = FALSE
	music_index = 1
	if(music_track)
		sound_to(src, sound(null, channel = GLOB.music_player_channel))
		music_track = null

/client/proc/update_music_track()
	if(music_track)
		music_track.volume = music_track_volume()
		music_track.status = SOUND_UPDATE | (music_playing ? 0 : SOUND_PAUSED)
		sound_to(src, music_track)

/client/proc/music_track_volume()
	var/list/tracks = music_sets[music_set]
	// Reserve headroom for the quietest track without changing the default level.
	var/level = music_volume
	if(level > 50)
		level = 50 + (level - 50) * 0.32
	return min(100, level * tracks[tracks[music_index]])

/client/proc/play_music_set()
	set waitfor = FALSE
	var/session = ++music_session
	music_playing = TRUE
	var/list/tracks = music_sets[music_set]
	if(music_track)
		update_music_track()
	while(session == music_session)
		if(!music_track)
			music_track = sound(tracks[music_index], channel = GLOB.music_player_channel, volume = music_track_volume())
			sound_to(src, music_track)
		// Allow for resource delivery, then sleep until the client's track is due to finish.
		sleep(5 SECONDS)
		while(session == music_session)
			var/list/playing = SoundQuery()
			if(session != music_session)
				return
			var/sound/current
			for(var/sound/S in playing)
				if(S.channel == GLOB.music_player_channel)
					current = S
					break
			if(!current)
				break
			sleep(max(1 SECOND, (current.len - current.offset) SECONDS))
		if(session != music_session)
			return
		music_track = null
		music_index = next_music_index()
