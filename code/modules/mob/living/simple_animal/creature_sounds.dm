/mob/living/simple_animal
	var/next_creature_call = 0
	var/strike_style = "blunt"
	var/strike_sound = "blunt_med_swing"

/mob/living/simple_animal/proc/creature_call()
	if(world.time < next_creature_call)
		return
	next_creature_call = world.time + 7 SECONDS
	playsound(src, attack_sound, 38, FALSE, -1)

/mob/living/simple_animal/proc/creature_strike(turf/site, obj/item/weapon, style)
	style = style || weapon?.melee_swipe_style() || strike_style
	var/sound_to_play = weapon?.swing_sound
	if(!sound_to_play)
		switch(style)
			if("bite")
				sound_to_play = 'sound/weapons/punchmiss.ogg'
			if("claw", "cut", "thrust")
				sound_to_play = "bladed_med_swing"
			else
				sound_to_play = strike_sound
	playsound(src, sound_to_play, 35, TRUE, -1)
	creature_call()
	return melee_swipe(site, style)

/obj/item/natural_weapon/melee_swipe_style()
	if(istype(src, /obj/item/natural_weapon/bite) || istype(src, /obj/item/natural_weapon/fly_bites) || istype(src, /obj/item/natural_weapon/daemon/infestor) || istype(src, /obj/item/natural_weapon/daemon/zygote/worm))
		return "bite"
	if(istype(src, /obj/item/natural_weapon/daemon/plaguesword) || istype(src, /obj/item/natural_weapon/daemon/warp_blade) || istype(src, /obj/item/natural_weapon/daemon/champion))
		return "cut"
	if(istype(src, /obj/item/natural_weapon/daemon/hulk))
		return "blunt"
	if(istype(src, /obj/item/natural_weapon/claws) || istype(src, /obj/item/natural_weapon/crow_claws) || istype(src, /obj/item/natural_weapon/daemon) || istype(src, /obj/item/natural_weapon/meatbits))
		return "claw"
	if(istype(src, /obj/item/natural_weapon/beak) || istype(src, /obj/item/natural_weapon/goathorns) || istype(src, /obj/item/natural_weapon/reed_barb))
		return "thrust"
	if(istype(src, /obj/item/natural_weapon/pincers))
		return "bite"
	return ..()

/mob/living/simple_animal/hostile/bear
	attack_sound = 'sound/voice/creatures/direbear.ogg'

/mob/living/simple_animal/faithful_hound
	attack_sound = 'sound/voice/creatures/vw.ogg'

/mob/living/simple_animal/passive/corgi
	attack_sound = 'sound/voice/creatures/vw.ogg'

/mob/living/simple_animal/hostile/retaliate/beast/diyaab
	attack_sound = 'sound/voice/creatures/vw.ogg'

/mob/living/simple_animal/hostile/giant_spider
	attack_sound = 'sound/voice/creatures/spider.ogg'

/mob/living/simple_animal/hostile/retaliate/giant_crab
	attack_sound = 'sound/voice/creatures/bogbug.ogg'

/mob/living/simple_animal/hostile/retaliate/royalcrab
	attack_sound = 'sound/voice/creatures/bogbug.ogg'

/mob/living/simple_animal/passive/crab
	attack_sound = 'sound/voice/creatures/bogbug.ogg'

/mob/living/simple_animal/thinbug
	attack_sound = 'sound/voice/creatures/bogbug.ogg'

/mob/living/simple_animal/borer
	attack_sound = 'sound/voice/creatures/bogbug.ogg'

/mob/living/simple_animal/hostile/retaliate/beast
	attack_sound = 'sound/voice/creatures/gator.ogg'

/mob/living/simple_animal/hostile/retaliate/beast/shantak
	attack_sound = 'sound/voice/zygote/growl3.ogg'

/mob/living/simple_animal/passive/lizard
	attack_sound = 'sound/voice/creatures/gator.ogg'

/mob/living/simple_animal/hostile/mimic
	attack_sound = 'sound/voice/creatures/mimic.ogg'

/mob/living/simple_animal/xenoflora
	attack_sound = 'sound/voice/creatures/plant.ogg'

/mob/living/simple_animal/hostile/tree
	attack_sound = 'sound/voice/creatures/plant.ogg'

/mob/living/simple_animal/passive/tomato
	attack_sound = 'sound/voice/creatures/plant.ogg'

/mob/living/simple_animal/passive/mushroom
	attack_sound = 'sound/voice/creatures/plant.ogg'

/mob/living/simple_animal/passive/mouse
	attack_sound = 'sound/voice/creatures/rat.ogg'

/mob/living/simple_animal/hostile/retaliate/goat
	attack_sound = 'sound/voice/creatures/goat.ogg'

/mob/living/simple_animal/passive/thoom
	attack_sound = 'sound/voice/creatures/cow.ogg'

/mob/living/simple_animal/hostile/skeleton
	attack_sound = 'sound/voice/creatures/skel.ogg'

/mob/living/simple_animal/hostile/plague_zombie
	attack_sound = 'sound/voice/creatures/zombie.ogg'

/mob/living/simple_animal/hostile/daemon/plaguebearer
	attack_sound = 'sound/voice/creatures/zombie.ogg'

/mob/living/simple_animal/shade
	attack_sound = 'sound/voice/creatures/ghost.ogg'

/mob/living/simple_animal/hostile/bluespace
	attack_sound = 'sound/voice/creatures/ghost.ogg'

/mob/living/simple_animal/hostile/meat
	attack_sound = 'sound/voice/creatures/rousabomination.ogg'

/mob/living/simple_animal/hostile/creature
	attack_sound = 'sound/voice/creatures/rousabomination.ogg'

/mob/living/simple_animal/hostile/daemon
	attack_sound = 'sound/voice/creatures/rousabomination.ogg'

/mob/living/simple_animal/passive/meatbeast
	attack_sound = 'sound/voice/creatures/rousabomination.ogg'

/mob/living/simple_animal/hostile/drake
	attack_sound = 'sound/voice/creatures/dragon.ogg'

/mob/living/simple_animal/hostile/daemon/warp_beak
	attack_sound = 'sound/voice/shriek1.ogg'

/mob/living/simple_animal/hostile/daemon/large
	attack_sound = 'sound/voice/creatures/gator.ogg'

/mob/living/simple_animal/hostile/daemon/minion
	attack_sound = 'sound/voice/creatures/mimic.ogg'

/mob/living/simple_animal/hostile/daemon/champion
	attack_sound = 'sound/effects/quotes/cults/demon/demon_spawn3.ogg'

/mob/living/simple_animal/hostile/daemon/headcrab/infestor
	attack_sound = 'sound/voice/creatures/spider.ogg'

/mob/living/simple_animal/hostile/daemon/zygote/worm
	attack_sound = 'sound/voice/zygote/gurgle2.ogg'

/mob/living/simple_animal/hostile/daemon/hulk
	attack_sound = 'sound/voice/creatures/dragon.ogg'

/mob/living/simple_animal/hostile/hivebot
	attack_sound = 'sound/warhammer/machinery/servoskull_whir.ogg'

/mob/living/simple_animal/hostile/rogue_drone
	attack_sound = 'sound/warhammer/machinery/servoskull_whir.ogg'

/mob/living/simple_animal/hostile/retaliate/malf_drone
	attack_sound = 'sound/warhammer/machinery/servoskull_whir.ogg'

/mob/living/simple_animal/hostile/fleet_heavy
	attack_sound = 'sound/warhammer/machinery/servoskull_whir.ogg'

/mob/living/simple_animal/hostile/viscerator
	attack_sound = 'sound/warhammer/machinery/servoskull_whir.ogg'

/mob/living/simple_animal/hostile/retaliate/grox
	attack_sound = 'sound/effects/grox_grunt.ogg'

/mob/living/simple_animal/hostile/retaliate/snake
	attack_sound = 'sound/voice/hiss1.ogg'

/mob/living/simple_animal/passive/cat
	attack_sound = 'sound/voice/creatures/cat.ogg'

/mob/living/simple_animal/hostile/leech
	attack_sound = 'sound/voice/BugHiss.ogg'

/mob/living/simple_animal/hostile/voxslug
	attack_sound = 'sound/voice/BugHiss.ogg'

/mob/living/simple_animal/hostile/daemon/headcrab
	attack_sound = 'sound/voice/BugHiss.ogg'

/mob/living/simple_animal/aquatic
	attack_sound = 'sound/effects/slosh.ogg'

/mob/living/simple_animal/hostile/aquatic
	attack_sound = 'sound/effects/slosh.ogg'

/mob/living/simple_animal/hostile/retaliate/aquatic
	attack_sound = 'sound/effects/slosh.ogg'

/mob/living/simple_animal/hostile/retaliate/jelly
	attack_sound = 'sound/skrell/warble2.ogg'

/mob/living/simple_animal/hostile/retaliate/space_whale
	attack_sound = 'sound/effects/slosh.ogg'

/mob/living/simple_animal/construct
	attack_sound = 'sound/effects/metalhit.ogg'

/mob/living/simple_animal/crow
	attack_sound = 'sound/voice/creatures/bird.ogg'

/mob/living/simple_animal/hostile/retaliate/goose
	attack_sound = 'sound/voice/creatures/wings.ogg'

/mob/living/simple_animal/hostile/retaliate/parrot
	attack_sound = 'sound/voice/creatures/wings.ogg'

/mob/living/simple_animal/hostile/retaliate/parrot/space/megafauna
	attack_sound = 'sound/skrell/trill1.ogg'

/mob/living/simple_animal/hostile/scarybat
	attack_sound = 'sound/voice/creatures/wings.ogg'

/mob/living/simple_animal/passive/opossum
	attack_sound = 'sound/voice/creatures/rabbit.ogg'

/mob/living/simple_animal/passive/chick
	attack_sound = 'sound/voice/creatures/chikn.ogg'

/mob/living/simple_animal/passive/chicken
	attack_sound = 'sound/voice/creatures/chikn.ogg'

/mob/living/simple_animal/hostile/retaliate/beast/antlion
	attack_sound = 'sound/voice/hiss2.ogg'

/mob/living/simple_animal/hostile/retaliate/beast/antlion/mega
	attack_sound = 'sound/voice/zygote/breath2.ogg'

/mob/living/simple_animal/hostile/vagrant
	attack_sound = 'sound/voice/creatures/ghost.ogg'

/mob/living/simple_animal/hostile/daemon/zygote
	attack_sound = 'sound/voice/zygote/rasp2.ogg'

/mob/living/simple_animal/passive/snake
	attack_sound = 'sound/voice/hiss1.ogg'

/mob/living/simple_animal/hostile/retaliate/clown
	attack_sound = 'sound/effects/clownstep1.ogg'

/mob/living/simple_animal/familiar/horror
	attack_sound = 'sound/voice/creatures/rousabomination.ogg'

/mob/living/simple_animal/tindalos
	attack_sound = 'sound/voice/LizardSqueal.ogg'

/mob/living/simple_animal/familiar/pet/mouse
	attack_sound = 'sound/voice/creatures/rat.ogg'

/mob/living/simple_animal/familiar/pet/cat
	attack_sound = 'sound/voice/creatures/cat.ogg'

/mob/living/simple_animal/familiar/carcinus
	attack_sound = 'sound/voice/creatures/bogbug.ogg'

/mob/living/simple_animal/hostile/kamerr
	attack_sound = 'sound/voice/creatures/gator.ogg'

/mob/living/simple_animal/familiar
	attack_sound = 'sound/voice/creatures/ghost.ogg'

/mob/living/simple_animal/yithian
	attack_sound = 'sound/voice/creatures/ghost.ogg'

/mob/living/simple_animal/insect_swarm
	attack_sound = 'sound/voice/BugBuzz.ogg'

/mob/living/simple_animal/familiar/pike
	attack_sound = 'sound/effects/slosh.ogg'

/mob/living/simple_animal/passive/juvenile_space_whale
	attack_sound = 'sound/effects/slosh.ogg'

/mob/living/simple_animal/hostile/human
	attack_sound = 'sound/effects/clothingskit.ogg'

/mob/living/simple_animal/hostile/russian
	attack_sound = 'sound/effects/clothingskit.ogg'

/mob/living/simple_animal/hostile/shadow
	attack_sound = 'sound/hallucinations/growl1.ogg'
