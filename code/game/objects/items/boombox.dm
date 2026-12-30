GLOBAL_LIST_EMPTY(playing_cassettes)

#define CASSETTE_RANGE 4
#define MAX_PLAYING_CASSETTES 3

/obj/item/modular_computer
	var/cassette_slot = FALSE
	var/obj/item/device/cassette/current_tape
	var/datum/sound_token/tape_sound
	var/next_cassette_start = 0

/obj/item/modular_computer/pda
	cassette_slot = TRUE

/obj/item/modular_computer/tablet
	cassette_slot = TRUE

/obj/item/modular_computer/proc/insert_cassette(obj/item/device/cassette/tape, mob/living/user)
	if(!cassette_slot || !istype(tape) || !user.IsHolding(tape) || !can_reach_cassette(user))
		return FALSE
	if(current_tape)
		to_chat(user, SPAN_WARNING("Eject \the [current_tape] first."))
		return FALSE
	if(!user.unEquip(tape, src))
		FEEDBACK_UNEQUIP_FAILURE(user, tape)
		return FALSE
	current_tape = tape
	verbs |= /obj/item/modular_computer/proc/play_stop_cassette
	verbs |= /obj/item/modular_computer/proc/eject_cassette
	playsound(src, 'sound/machines/bomclick.ogg', 30, TRUE)
	to_chat(user, SPAN_NOTICE("You insert \the [tape]. Right-click \the [src] to play or eject it."))
	return TRUE

/obj/item/modular_computer/proc/can_reach_cassette(mob/user)
	return isliving(user) && !user.incapacitated() && (loc == user || isturf(loc)) && Adjacent(user) && CanPhysicallyInteract(user)

/obj/item/modular_computer/proc/play_stop_cassette()
	set name = "Play/Stop Cassette"
	set category = "Equipment"
	set src in view(1)

	toggle_cassette(usr)

/obj/item/modular_computer/proc/toggle_cassette(mob/user)
	if(!current_tape || !can_reach_cassette(user))
		return FALSE
	if(tape_sound)
		stop_cassette()
		to_chat(user, SPAN_NOTICE("You stop \the [current_tape]."))
		return TRUE
	if(world.time < next_cassette_start)
		return FALSE
	if(length(GLOB.playing_cassettes) >= MAX_PLAYING_CASSETTES || (GLOB.sound_channels.channel_ceiling <= 0 && GLOB.sound_channels.available_channels.is_empty()))
		to_chat(user, SPAN_WARNING("Too many data-slates are playing cassettes."))
		return FALSE
	if(cassette_overlap())
		to_chat(user, SPAN_WARNING("Another cassette is playing nearby."))
		return FALSE
	if(!enabled || bsod || get_damage_value() > broken_damage || !processor_unit?.check_functionality() || !computer_use_power())
		to_chat(user, SPAN_WARNING("The data-slate needs to be working and switched on."))
		return FALSE
	if(!current_tape.sound_file)
		to_chat(user, SPAN_WARNING("This side is blank."))
		return FALSE
	tape_sound = GLOB.sound_player.PlayLoopingSound(src, "cassette_\ref[src]", current_tape.sound_file, volume = current_tape.playback_volume(), range = CASSETTE_RANGE)
	next_cassette_start = world.time + 2 SECONDS
	GLOB.playing_cassettes |= src
	GLOB.moved_event.register(src, src, PROC_REF(check_cassette_range))
	to_chat(user, SPAN_NOTICE("You start \the [current_tape]."))
	return TRUE

/obj/item/modular_computer/proc/cassette_overlap()
	var/turf/here = get_turf(src)
	if(!here)
		return TRUE
	for(var/obj/item/modular_computer/other in GLOB.playing_cassettes)
		if(other == src)
			continue
		var/turf/there = get_turf(other)
		// Allow for a listener halfway between the two speakers.
		if(there && here.z == there.z && get_dist(here, there) <= 2 * CASSETTE_RANGE)
			return TRUE
	return FALSE

/obj/item/modular_computer/proc/check_cassette_range()
	if(tape_sound && cassette_overlap())
		stop_cassette()

/obj/item/modular_computer/proc/stop_cassette()
	GLOB.playing_cassettes -= src
	GLOB.moved_event.unregister(src, src, PROC_REF(check_cassette_range))
	QDEL_NULL(tape_sound)

#undef CASSETTE_RANGE
#undef MAX_PLAYING_CASSETTES

/obj/item/modular_computer/proc/eject_cassette()
	set name = "Eject Cassette"
	set category = "Equipment"
	set src in view(1)

	if(current_tape && can_reach_cassette(usr))
		release_cassette(usr)

/obj/item/modular_computer/proc/release_cassette(mob/user)
	var/obj/item/device/cassette/tape = current_tape
	if(!tape)
		return
	tape.forceMove(get_turf(src))
	if(user)
		user.put_in_hands(tape)
		playsound(src, 'sound/machines/bomclick.ogg', 30, TRUE)

/obj/item/modular_computer/Exited(atom/movable/leaving, atom/new_loc)
	. = ..()
	if(leaving == current_tape)
		stop_cassette()
		current_tape = null
		verbs -= /obj/item/modular_computer/proc/play_stop_cassette
		verbs -= /obj/item/modular_computer/proc/eject_cassette

/obj/item/device/cassette
	name = "Audioslate Tape"
	desc = "A two-sided cassette for a data-slate."
	icon = 'icons/obj/cassette.dmi'
	icon_state = "cassette_0"
	w_class = ITEM_SIZE_TINY

	var/side_b = FALSE
	var/aside
	var/bside
	var/sound_file

/obj/item/device/cassette/proc/playback_volume()
	// Match the dealer's quietest recording (-34.5 LUFS). Some ambient tapes reach the volume limit.
	var/static/list/levels = list(
		'sound/newmusic/fart.ogg' = 16.463,
		'sound/newmusic/General_Ambient2.ogg' = 100.000,
		'sound/newmusic/General_Ambient3.ogg' = 100.000,
		'sound/newmusic/Hab.ogg' = 100.000,
		'sound/newmusic/Outpost1.ogg' = 100.000,
		'sound/newmusic/Chapel1.ogg' = 100.000,
		'sound/newmusic/TAPE-DUEL.ogg' = 55.017,
		'sound/newmusic/TUPE-ORKS1.ogg' = 49.659,
		'sound/newmusic/TUPE-SOMBRE1.ogg' = 21.454,
		'sound/newmusic/TUPE-SOMBRE2.ogg' = 23.988,
		'sound/newmusic/TUPE-WESTERN1.ogg' = 23.961,
		'sound/newmusic/TUPE-BUILDIN1.ogg' = 26.884,
		'sound/newmusic/TAPE-forbidden.ogg' = 99.770,
		'sound/newmusic/TAPE-unknownsoldier.ogg' = 20.869,
		'sound/music/boombox1.ogg' = 9.183,
		'sound/music/boombox2.ogg' = 12.345,
		'sound/music/boombox3.ogg' = 17.179,
		'sound/music/boombox4.ogg' = 16.943,
		'sound/music/boombox5.ogg' = 13.092,
		'sound/music/boombox6.ogg' = 23.308,
		'sound/music/boombox7.ogg' = 10.257,
		'sound/music/boombox8.ogg' = 14.256,
		'sound/music/boombox9.ogg' = 18.493,
		'sound/music/boombox10.ogg' = 18.750,
		'sound/music/boombox11.ogg' = 26.303,
		'sound/music/boombox12.ogg' = 16.596,
		'sound/music/boombox15.ogg' = 19.815,
		'sound/music/boombox13.ogg' = 10.174,
		'sound/music/boombox14.ogg' = 7.980,
		'sound/newmusic/TAPE-TITANSBANE.ogg' = 35.318,
		'sound/newmusic/TAPE-DABOSS1.ogg' = 19.165,
		'sound/newmusic/TAPE-INQLOG1.ogg' = 21.232,
		'sound/newmusic/TAPE-BROKENSAINT.ogg' = 18.535,
		'sound/newmusic/TAPE-INNMED.ogg' = 43.702,
		'sound/newmusic/TAPE-INNLOUD.ogg' = 99.885,
		'sound/newmusic/TAPE-INNCALM.ogg' = 59.979,
		'sound/newmusic/TAPE-DEMON.ogg' = 50.816,
		'icons/map_project/sounds/bold_brathas.ogg' = 7.120,
		'icons/map_project/sounds/dow_commander_theme.ogg' = 38.860,
		'icons/map_project/sounds/dow_spessmarine.ogg' = 29.614,
		'icons/map_project/sounds/cassette_forest1.ogg' = 10.351,
		'icons/map_project/sounds/cassette_forest6.ogg' = 11.169,
		'icons/map_project/sounds/starcraft_terran1.ogg' = 16.387,
		'sound/music/Astra_Militarum_Theme.ogg' = 13.351,
		'sound/music/Bomber.ogg' = 20.488,
		'sound/music/Cryptek.ogg' = 11.912,
		'sound/music/Necrons_Theme.ogg' = 11.749,
		'sound/music/Commissar.ogg' = 22.961,
		'sound/music/Guardsman.ogg' = 13.062,
		'sound/music/Inquisitor_Song1.ogg' = 11.220,
		'sound/music/Inquisitor_Song2.ogg' = 18.155,
		'sound/music/Space_Marine_Standing.ogg' = 21.878,
		'sound/music/Space_Marine_Dynamite.ogg' = 22.131,
		'sound/music/Space_Marine_Meme1.ogg' = 35.727,
		'sound/music/Space_Marine_Meme2.ogg' = 26.032,
		'sound/music/Mechanicus_War_Cant.ogg' = 7.943,
		'sound/music/Mechanicus_Tune.ogg' = 12.345,
		'sound/music/Mechanicus_Meme1.ogg' = 18.408,
		'sound/music/Mechanicus_Meme2.ogg' = 16.425,
		'sound/music/Sororitas1.ogg' = 10.447,
		'sound/music/Sororitas2.ogg' = 13.243,
		'sound/music/Imperial_Guard_Meme1.ogg' = 48.250,
		'sound/music/Imperial_Guard_Meme2.ogg' = 13.137,
		'sound/newmusic/TUPE-CLOCKWORK1.ogg' = 72.194,
		'sound/newmusic/slaanesh_cultist.ogg' = 20.725,
		'sound/newmusic/on_my_way.ogg' = 12.677,
		'sound/newmusic/make_a_man.ogg' = 15.940
	)
	return levels[sound_file] || 40

/obj/item/device/cassette/attack_self(mob/user)
	if(!user.IsHolding(src))
		return FALSE
	side_b = !side_b
	sound_file = side_b ? bside : aside
	to_chat(user, SPAN_NOTICE("You turn the cassette over to side [side_b ? "B" : "A"]."))
	playsound(src, 'sound/machines/bomclick.ogg', 40, TRUE)
	return TRUE

/obj/item/device/cassette/New()
	..()
	icon_state = "cassette_[rand(0,12)]"
	if(islist(aside))
		aside = pick(aside)
	if(islist(bside))
		bside = pick(bside)
	if(!bside)
		bside = aside
	sound_file = aside

/obj/item/device/cassette/fart
	name = "The Great Gatsby"
	aside = 'sound/newmusic/fart.ogg'
	bside = 'sound/newmusic/fart.ogg'

/obj/item/device/cassette/ambient
	name = "Imperial Ambiance #1"
	aside = 'sound/newmusic/General_Ambient2.ogg'

/obj/item/device/cassette/ambient2
	name = "Imperial Ambiance #2"
	aside = 'sound/newmusic/General_Ambient3.ogg'
	bside = 'sound/newmusic/Hab.ogg'

/obj/item/device/cassette/ambient3
	name = "Imperial Ambiance #3"
	aside = 'sound/newmusic/Outpost1.ogg'
	bside = 'sound/newmusic/Chapel1.ogg'

/obj/item/device/cassette/combat1
	name = "Rockin Death Tunes"
	aside = 'sound/newmusic/TAPE-DUEL.ogg'
	bside = 'sound/newmusic/TUPE-ORKS1.ogg'

/obj/item/device/cassette/sombre
	name = "Sombre Tunes"
	aside = 'sound/newmusic/TUPE-SOMBRE1.ogg'
	bside = 'sound/newmusic/TUPE-SOMBRE2.ogg'

/obj/item/device/cassette/western1
	name = "Wild West Tunes"
	aside = 'sound/newmusic/TUPE-WESTERN1.ogg'
	bside = 'sound/newmusic/TUPE-BUILDIN1.ogg'

/obj/item/device/cassette/forbidden1
	name = "Forbidden Tunes"
	aside = 'sound/newmusic/TAPE-forbidden.ogg'
	bside = 'sound/newmusic/TAPE-unknownsoldier.ogg'

/obj/item/device/cassette/tape1
	name = "\"The Outside World's Greatest Hits Vol.1\" magn-o-tape"
	aside = list('sound/music/boombox1.ogg', 'sound/music/boombox2.ogg')
	bside = 'sound/music/boombox3.ogg'

/obj/item/device/cassette/tape2
	name = "\"The Outside World's Greatest Hits Vol.2\" magn-o-tape"
	aside = list('sound/music/boombox4.ogg', 'sound/music/boombox5.ogg')
	bside = 'sound/music/boombox6.ogg'

/obj/item/device/cassette/tape3
	name = "\"The Outside World's Greatest Hits Vol.3\" magn-o-tape"
	aside = list('sound/music/boombox7.ogg', 'sound/music/boombox8.ogg')
	bside = list('sound/music/boombox9.ogg', 'sound/music/boombox10.ogg')

/obj/item/device/cassette/tape4
	name = "\"The Outside World's Greatest Hits - Santa Monica Edition\" magn-o-tape"
	aside = 'sound/music/boombox9.ogg'
	bside = 'sound/music/boombox10.ogg'

/obj/item/device/cassette/tape5
	name = "\"The Officio Prefectus-Approved Morale Boosting Chants\" magn-o-tape"
	aside = list('sound/music/boombox11.ogg', 'sound/music/boombox12.ogg')
	bside = list('sound/music/boombox2.ogg', 'sound/music/boombox15.ogg')

/obj/item/device/cassette/tape6
	name = "\"The General Fabricator-Approved Chants\" magn-o-tape"
	aside = 'sound/music/boombox13.ogg'
	bside = 'sound/music/boombox14.ogg'

/obj/item/device/cassette/titansbane
	name = "Titansbane - Cadia Stands"
	aside = 'sound/newmusic/TAPE-TITANSBANE.ogg'

/obj/item/device/cassette/unknownsoldier
	name = "The Unknown Soldier"
	aside = 'sound/newmusic/TAPE-unknownsoldier.ogg'

/obj/item/device/cassette/daboss
	name = "Da Boss"
	aside = 'sound/newmusic/TAPE-DABOSS1.ogg'

/obj/item/device/cassette/inqlog1
	name = "Inquisition Log 1"
	aside = 'sound/newmusic/TAPE-INQLOG1.ogg'

/obj/item/device/cassette/brokensaint
	name = "Broken Saint"
	aside = 'sound/newmusic/TAPE-BROKENSAINT.ogg'

/obj/item/device/cassette/orks1
	name = "Ork Jamma's"
	aside = 'sound/newmusic/TUPE-ORKS1.ogg'

/obj/item/device/cassette/inn2
	name = "Strange Music"
	aside = 'sound/newmusic/TAPE-INNMED.ogg'

/obj/item/device/cassette/heresy1
	name = "Heretical Tape"
	aside = 'sound/newmusic/TAPE-forbidden.ogg'

/obj/item/device/cassette/inn3
	name = "Totally Transcendent"
	aside = 'sound/newmusic/TAPE-INNLOUD.ogg'

/obj/item/device/cassette/inn4
	name = "Whirling In Rags"
	aside = 'sound/newmusic/TAPE-INNCALM.ogg'

/obj/item/device/cassette/duel
	name = "Dueling Music"
	aside = 'sound/newmusic/TAPE-DUEL.ogg'

/obj/item/device/cassette/demon
	name = "Rip & Tear"
	aside = 'sound/newmusic/TAPE-DEMON.ogg'

/obj/item/device/cassette/bold_brathas
	name = "Boreale & Diomedes - Bold Brathas"
	aside = 'icons/map_project/sounds/bold_brathas.ogg'

/obj/item/device/cassette/dow_cmd_theme
	name = "Jeremy Soule - Force Commander Theme"
	aside = 'icons/map_project/sounds/dow_commander_theme.ogg'

/obj/item/device/cassette/dow_spessmuhreen_theme
	name = "Inon Zur - Space Marines Theme"
	aside = 'icons/map_project/sounds/dow_spessmarine.ogg'

/obj/item/device/cassette/the_forest_1
	name = "Gabe Castro - Cassette 1"
	aside = 'icons/map_project/sounds/cassette_forest1.ogg'

/obj/item/device/cassette/the_forest2
	name = "Gabe Castro - Cassette 6"
	aside = 'icons/map_project/sounds/cassette_forest6.ogg'

/obj/item/device/cassette/starcraft_1
	name = "Glenn Stafford - Terran Theme 1"
	aside = 'icons/map_project/sounds/starcraft_terran1.ogg'

/obj/item/device/cassette/astra_militarum
	name = "\"The Officio Prefectus-Approved Morale Boosting Chants\" volume two magn-o-tape"
	aside = 'sound/music/Astra_Militarum_Theme.ogg'
	bside = 'sound/music/Bomber.ogg'

/obj/item/device/cassette/necron
	name = "Strange Tape"
	aside = 'sound/music/Cryptek.ogg'
	bside = 'sound/music/Necrons_Theme.ogg'

/obj/item/device/cassette/commissar
	name = "Damaged Astra Militarum Tape."
	aside = 'sound/music/Commissar.ogg'
	bside = 'sound/music/Guardsman.ogg'

/obj/item/device/cassette/inquisitor
	name = "Inquisitorial Morale Tapes."
	aside = 'sound/music/Inquisitor_Song1.ogg'
	bside = 'sound/music/Inquisitor_Song2.ogg'

/obj/item/device/cassette/space_marine
	name = "Adeptus Astartes Audioslates"
	aside = 'sound/music/Space_Marine_Standing.ogg'
	bside = 'sound/music/Space_Marine_Dynamite.ogg'

/obj/item/device/cassette/space_marine_alt
	name = "Odd Adeptus Astartes Audioslates"
	aside = 'sound/music/Space_Marine_Meme1.ogg'
	bside = 'sound/music/Space_Marine_Meme2.ogg'

/obj/item/device/cassette/mechanicus_warchant
	name = "Adeptus Mechanicus War-Chants"
	aside = 'sound/music/Mechanicus_War_Cant.ogg'
	bside = 'sound/music/Mechanicus_Tune.ogg'

/obj/item/device/cassette/mechanicus_warchant_alt
	name = "Damaged Adeptus Mechanicus War-Chants"
	aside = 'sound/music/Mechanicus_Meme1.ogg'
	bside = 'sound/music/Mechanicus_Meme2.ogg'

/obj/item/device/cassette/adepta_sororitas
	name = "Adepta Sororitas Morale Tapes"
	aside = 'sound/music/Sororitas1.ogg'
	bside = 'sound/music/Sororitas2.ogg'

/obj/item/device/cassette/astra_militarum_alt
	name = "Astra Militarum Relaxation Tape."
	aside = 'sound/music/Imperial_Guard_Meme1.ogg'
	bside = 'sound/music/Imperial_Guard_Meme2.ogg'

/obj/item/device/cassette/clockwork
	name = "Clockwork"
	aside = 'sound/newmusic/TUPE-CLOCKWORK1.ogg'

/obj/item/device/cassette/slaanesh_cultist
	name = "Average Slaanesh Cultist"
	aside = 'sound/newmusic/slaanesh_cultist.ogg'

/obj/item/device/cassette/on_my_way
	name = "Send Me On My Way"
	aside = 'sound/newmusic/on_my_way.ogg'

/obj/item/device/cassette/make_a_man
	name = "I'll Make a Man Out of You"
	aside = 'sound/newmusic/make_a_man.ogg'
