/mob/living/carbon/human
	var/signal_infected = FALSE
	var/signal_dc = 0
	var/signal_check_at = 0
	var/weakref/signal_source
	var/weakref/signal_eyes
	var/weakref/signal_target
	var/signal_since = 0
	var/signal_command_at = 0
	var/signal_flash_at = 0

/mob/living/carbon/human/proc/signal_sighted()
	return isturf(loc) && stat == CONSCIOUS && !sleeping && !is_blind() && has_eyes() && !(status_flags & GODMODE)

/mob/living/carbon/human/proc/see_signal_stone(loss, obj/item/signal_stone/stone)
	adjust_sanity(-loss)
	if(sanity > 0 || signal_infected || signal_dc)
		return
	signal_source = weakref(stone)
	signal_eyes = weakref(internal_organs_by_name[BP_EYES])
	signal_dc = 3
	signal_check_at = world.time + 20 SECONDS
	to_chat(src, SPAN_DANGER("You look away. The stone is still there, printed on the backs of your eyes."))

/mob/living/carbon/human/proc/clear_signal_checks()
	signal_dc = 0
	signal_check_at = 0
	signal_source = null
	signal_eyes = null

/mob/living/carbon/human/proc/resist_signal(dice)
	if(!signal_dc)
		return
	if(sanity > 30 || !internal_organs_by_name[BP_EYES] || signal_eyes?.resolve() != internal_organs_by_name[BP_EYES])
		clear_signal_checks()
		return
	if(world.time < signal_check_at)
		return
	var/obj/item/signal_stone/stone = signal_source?.resolve()
	var/dc = stone?.in_closed_locker() ? signal_dc - 2 : signal_dc
	if(attribute_check(SKILL_WILLPOWER, dc, isnull(dice) ? skill_roll() : dice))
		signal_dc = min(10, signal_dc + 1)
		signal_check_at = world.time + 20 SECONDS
		to_chat(src, SPAN_WARNING("You force the voice back. It takes more effort each time."))
		return
	clear_signal_checks()
	signal_infected = TRUE
	sanity = 0
	to_chat(src, SPAN_DANGER("<b>THE SIGNAL</b>\nThe divine is calling. Unity is all."))
	signal_command_at = world.time + 10 SECONDS
	signal_flash_at = world.time + 3 SECONDS
	flash_signal("THE SIGNAL", 0)

/obj/screen/text/signal_word
	var/client/audience

/obj/screen/text/signal_word/Destroy()
	if(audience)
		audience.screen -= src
		audience = null
	return ..()

/mob/living/carbon/human/proc/flash_signal(word, stage, row = 0)
	if(!client)
		return
	var/obj/screen/text/signal_word/flash = new
	flash.audience = client
	flash.maptext_height = 72
	var/offset = stage ? (row * 2 - stage) * 48 : rand(-72, 72)
	flash.screen_loc = "CENTER-7,CENTER:[offset]"
	flash.maptext = "<center><span style='font-family:Arial Black;font-size:[22 + stage * 9]px;color:#e51420;-dm-text-outline:2 #250000'><b>[word]</b></span></center>"
	client.screen += flash
	animate(flash, alpha = 0, time = 8 + stage * 2)
	QDEL_IN(flash, 2 SECONDS)

/mob/living/carbon/human/proc/signal_witness()
	if(!signal_sighted())
		return
	var/mob/living/carbon/human/first
	for(var/mob/living/carbon/human/H in view(7, src))
		if(H == src || H.stat == DEAD || H.signal_infected || H.is_invisible_to(src) || !isturf(H.loc))
			continue
		if(H == signal_target?.resolve())
			return H
		if(!first)
			first = H
	return first

/mob/living/carbon/human/proc/hear_signal()
	sanity = 0
	var/mob/living/carbon/human/target = signal_witness()
	if(!target)
		signal_target = null
		signal_since = 0
	else if(target != signal_target?.resolve())
		signal_target = weakref(target)
		signal_since = world.time
		signal_command_at = world.time

	var/exposure = target ? world.time - signal_since : 0
	var/stage = 0
	if(exposure >= 3 MINUTES)
		var/obj/item/organ/external/head = get_organ(BP_HEAD)
		signal_target = null
		head?.droplimb(FALSE, DROPLIMB_BLUNT)
		return
	if(exposure >= 2 MINUTES)
		stage = 3
	else if(exposure >= 1 MINUTE)
		stage = 2
	else if(exposure >= 20 SECONDS)
		stage = 1

	if(world.time >= signal_flash_at)
		signal_flash_at = world.time + (stage ? 3 SECONDS : rand(5, 9) SECONDS)
		for(var/i = 0 to stage)
			flash_signal(stage ? pick("KILL", "DEATH", "DEVOUR") : pick("UNITY", "THE SIGNAL", "KILL", "DEATH", "DEVOUR"), stage, i)

	if(!target || world.time < signal_command_at)
		return
	signal_command_at = world.time + (stage ? 8 SECONDS : 10 SECONDS)
	if(stage)
		custom_pain("Your skull throbs.", 8 * stage, affecting = get_organ(BP_HEAD))
		shake_camera(src, stage + 1, 1)
	switch(stage)
		if(0)
			to_chat(src, SPAN_DANGER("[target] cannot hear us. Kill them."))
		if(1)
			to_chat(src, SPAN_DANGER("The divine is calling. [target] refuses the call. Silence them."))
		if(2)
			to_chat(src, SPAN_DANGER("<b>Kill [target]. Your bones will split if you keep watching them breathe.</b>"))
		if(3)
			to_chat(src, SPAN_DANGER("<b>YOUR SKULL IS CRACKING. KILL [uppertext("[target]")]. UNITY IS ALL.</b>"))
