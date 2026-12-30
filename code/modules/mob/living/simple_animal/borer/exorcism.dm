#define EXORCISM_SET_SIZE 7
#define EXORCISM_SANCTITY (2 * EXORCISM_SET_SIZE)

/singleton/trait/general/consecration
	name = "Consecration"
	description = "You can bless water, candles, incense, prayers, arms, armour and holy ground."
	levels = list(TRAIT_LEVEL_MINOR, TRAIT_LEVEL_MODERATE)

/singleton/trait/general/chaos_discernment
	name = "Discernment"
	description = "You can look for signs of devotion to Chaos in those close to you."

/singleton/trait/general/exorcist
	name = "Exorcist"
	description = "You can discern signs of Chaos and attempt to drive a daemon from a living host."

/obj/item/paper_bundle/office_of_the_second_voice
	name = "The Office of the Second Voice"
	desc = "Leaves of worn vellum under a brass clasp. A thumb has worn the gilt away at the fourth leaf."
	color = "#f1e3c2"
	w_class = ITEM_SIZE_TINY

/obj/item/paper_bundle/office_of_the_second_voice/Initialize()
	. = ..()
	add_leaf("I", "The Life of Saint Orra", {"<p>Orra was a laundress aboard the troopship <i>Honour of Bellis</i>. The men of the lower decks sent their letters home by her hand, for she had a good round script and charged a button for a letter, however long.</p>
<p>During the long passage through the Warp, seven ratings of the third watch were given up for dead. Orra went down to the mortuary for seven candles. On the back of each man's burial warrant she wrote a prayer for him by name.</p>
<p>At the change of watch the seven came up the companionway carrying her between them. The burns on her hands had gone to the bone. She died as the bell sounded for the ship's return to realspace.</p>
<p>Of the voice that spoke through all seven mouths the men would say very little.</p>
<hr><i>On ships where her feast is kept, the youngest hand sews a spare button inside the confessor's cuff.</i>"})

	add_leaf("II", "The Letters and Sayings", {"<p><i>To her sister, on the loss of the tender</i></p>
<p>You ask if there is room in my prayers for the whole of your dead. Send me their names, Bel. There is paper here enough.</p>
<p><i>To a young confessor, on the keeping of the watch</i></p>
<p>When a man is afraid to sleep, sit where he can see you. You may say your offices there as well as anywhere. Our Lord upon the Throne has kept a longer watch than ours.</p>
<hr>
<p>When the Saint had driven the unclean spirit from the child, the brethren asked her by what name she had known the creature.</p>
<p>&ldquo;I never knew its name,&rdquo; she answered. &ldquo;I knew his.&rdquo;</p>
<i>From the Collected Testimonies of the Third Vigil</i>"})

	add_leaf("III", "Of the Guest", {"<p><i>From the depositions of Fleet Confessor Hest</i></p>
<p>At the burial of Gunner Serlo I heard his little daughter singing in the coffin. I knew the hymn well, for I had taught it her. She was then eleven years dead.</p>
<p>Men have confessed to me that they begged to hear the voice again. To one it promised the use of his ruined hand. A gunner told me how he had tried to open a hatch for his mates and watched his own hands turn the dogs against them.</p>
<p>I have taken the depositions of men from three ships, sworn amongst them to four rival gods. Each had heard the same command. One said it called him by the name his mother used.</p>
<p>Have the armour taken off and the afflicted laid down. Take your time over the examination. Fever alone will make a man say dreadful things.</p>
<p>I have seen an innocent man convulse at the first versicle. God forgive me, I sang the second.</p>"})

	add_leaf("IV", "The Office of the Second Voice", {"<p><i>For the keeping of a soul in peril upon the void</i></p>
<p>Bless clean water in the Emperor's name. Sprinkle the floor in two places close by the bed. Where water is dear, keep Orra's vigil instead. Set seven blessed candles and seven leaves of prayer upon the floor about the bed. Write out a petition in full on each leaf and bless each in turn.</p>
<p>The chamber may be hallowed long before there is need of it. In either observance keep holy water for the living brow.</p>
<p>Take the flask in hand. Stand beside the afflicted, anoint them and speak their name. Set your whole will against the answering voice.</p>
<center><i>By His light I know thee, stranger.<br>By His Throne I bid thee forth.<br>Leave unto this soul its house.</i></center>
<p>If you know the sufferer innocent, break off and step away. If the words turn in your mouth, the next cry may be your own.</p>"})

	add_leaf("V", "In the Margin", {"<p><i>A second hand has written across the foot of the Office. A stain has taken the signature. The seal is that of the ship's medicae.</i></p>
<p>Father, for pity's sake send a boy down to the infirmary before you begin. The last time you sent for me I got there in time to say Amen.</p>
<p>I commend a draught of inaprovaline and such painkillers as the infirmary can spare. Even a strong man may die under this office. Leave me room at the bedside and let me have one of his wrists free to feel the pulse.</p>
<p>Once I felt it cease beneath my fingers. When the man sat up he asked me what had become of the fellow whose bed he occupied.</p>
<hr><p><i>In Hest's hand, below</i></p>
<p>I have had this copied into every book of the squadron.</p>"})

	add_leaf("VI", "Relics, Wards and Forbidden Vessels", {"<p><i>Evidence of Armsman Leth, given under oath</i></p>
<p>At the witch's execution I saw the <b>hexagrammatic</b> shot pass through the wall he had raised across the passage, and through the light about his breast. We dug it out of his breastplate. He held the wall until the second volley.</p>
<p>The daemon wore a man's shape. I saw it cross the mess in a step. We chased it half the length of the deck and found it back at the very spot where it had stood.</p>
<p>Father Hest held up the reliquary and the strength went out of the thing. Where common shot had scored the armour, the <b>pentagrammatic</b> rounds went deep into the flesh beneath.</p>
<hr><p><i>Rubric for the warding of a chamber</i></p>
<p>Sprinkle the ground. Set the reliquary there between two blessed candles and keep both alight. Burn consecrated incense at their feet. Take heed with the hexagrammatic mixture, for even a sanctioned witch may falter in its smoke.</p>
<p>For those who must go abroad, lay a written prayer before you and bless it. Hold the flask in one hand. With the other, let wax from a burning candle fall upon the petition. Press the seal to the blade or armour.</p>
<hr><p><i>From the sealed minutes of the same inquiry</i></p>
<p>By order of the Ordos we kept the urn close by the bed at the banishment. The seal took the thing that hellfire would have consumed. It answered three questions.</p>
<p>All night after, it repeated a prayer, faltering twice at the same word. Months later we received the confession of a heretic aboard another ship. His confessor had marked the two places where he stumbled.</p>"})

	add_leaf("VII", "For the Afflicted and the Dead", {"<p><i>At the bedside, while the afflicted can still answer</i></p>
<p>Give me your name, that I may carry it a little way for you.</p>
<p><i>When they can no longer answer</i></p>
<p>Emperor of Mankind, hear me for this soul. I have heard this voice in laughter. I have heard it in pain. Grant that I may hear it once more in peace.</p>
<p><i>At the closing of the shroud</i></p>
<p>Lord of the Golden Throne, here is one who kept the watch with us. We have struck a name from the ship's books. Let it stand in Thine.</p>
<hr><center><i>Remember the name of the afflicted.<br>Speak it again when the chamber falls quiet.</i></center>"})
	update_icon()

/obj/item/paper_bundle/office_of_the_second_voice/proc/add_leaf(number, heading, body)
	var/obj/item/paper/leaf = new(src)
	leaf.set_content("<center><small>BREVIARY OF THE FLEET CONFESSORS &middot; [number]</small><h2>[heading]</h2></center><hr>[body]", "[number]. [heading]", FALSE)
	pages += leaf

/obj/item/paper_bundle/office_of_the_second_voice/on_update_icon()
	..()
	desc = initial(desc)

/obj/item/imperial_relic
	knowledge_favour = 20
	name = "gilded reliquary"
	desc = "A sliver of a martyr's bone lies behind the gold seal."
	icon = 'icons/obj/weapons/other.dmi'
	icon_state = "cross"
	color = "#ffd771"
	w_class = ITEM_SIZE_SMALL

/obj/item/imperial_relic/examine(mob/user, distance)
	. = ..()
	to_chat(user, SPAN_NOTICE("Hold the reliquary to weaken nearby daemons."))

/mob/living/carbon/human/proc/holds_imperial_relic()
	return istype(l_hand, /obj/item/imperial_relic) || istype(r_hand, /obj/item/imperial_relic)

/mob/living/carbon/human/proc/issue_exorcist_kit()
	var/obj/item/imperial_relic/relic = new
	if(!equip_to_slot_if_possible(relic, slot_in_backpack, TRYEQUIP_SILENT))
		if(!put_in_any_hand_if_possible(relic))
			var/obj/item/item = get_active_hand()
			if(item && drop_from_inventory(item))
				equip_to_storage_or_drop(item)
			put_in_hands(relic)
	equip_to_slot_or_store_or_drop(new /obj/item/reagent_containers/food/drinks/bottle/holywater, slot_in_backpack)
	equip_to_slot_or_store_or_drop(new /obj/item/paper_bundle/office_of_the_second_voice, slot_in_backpack)
	if(prob(20))
		equip_to_slot_or_store_or_drop(new /obj/item/soul_urn, slot_in_backpack)
	to_chat(src, SPAN_NOTICE("The vigil is on leaf IV of <i>The Office of the Second Voice</i>. Use Bless to consecrate water, candles, incense, prayers, arms, armour or the floor. Shift-click incense and open Guide for the recipes.<br>Shift-click someone nearby to look for signs of Chaos. Right-click for Inspect for Chaos or Perform Exorcism."))

/datum/mind
	var/next_chaos_inspection = 0
	var/list/chaos_inspection_times

/mob/living/carbon/human
	var/datum/action/bless/bless_action
	var/next_thorough_inspection = 0
	var/datum/exorcism/exorcism

/mob/living/carbon/human/proc/update_exorcist_verbs()
	if(HasTrait(/singleton/trait/general/exorcist))
		verbs |= /mob/living/carbon/human/proc/inspect_chaos
		verbs |= /mob/living/carbon/human/proc/perform_exorcism
	else
		verbs -= /mob/living/carbon/human/proc/inspect_chaos
		verbs -= /mob/living/carbon/human/proc/perform_exorcism

/mob/living/carbon/human/proc/update_bless_action()
	if(HasTrait(/singleton/trait/general/consecration))
		if(!bless_action)
			bless_action = new
			bless_action.Grant(src)
	else if(bless_action)
		RemoveClickHandler(/datum/click_handler/bless)
		QDEL_NULL(bless_action)

/mob/living/carbon/human/proc/ready_for_rite()
	return !incapacitated() && !blinded && isturf(loc) && mind?.current == src && !get_daemon()?.controlling && !HasTrait(/singleton/trait/daemon_host)

/mob/living/carbon/human/proc/can_officiate()
	return HasTrait(/singleton/trait/general/exorcist) && ready_for_rite()

/mob/living/carbon/human/proc/can_bless()
	return HasTrait(/singleton/trait/general/consecration) && ready_for_rite()

/mob/living/carbon/human/proc/consecration_time(duration)
	return GetTraitLevel(/singleton/trait/general/consecration) == TRAIT_LEVEL_MINOR ? duration * 2 : duration

/datum/action/bless
	name = "Bless"
	action_type = AB_INNATE
	button_overlay_icon = 'icons/obj/weapons/other.dmi'
	button_icon_state = "cross"

/datum/action/bless/Checks()
	var/mob/living/carbon/human/H = owner
	return istype(H) && H.can_bless()

/datum/action/bless/Activate()
	if(usr != owner)
		return
	if(istype(owner.GetClickHandler(), /datum/click_handler/bless))
		owner.RemoveClickHandler(/datum/click_handler/bless)
	else
		owner.PushClickHandler(/datum/click_handler/bless)

/datum/click_handler/bless
	flags = CLICK_HANDLER_REMOVE_ON_MOB_LOGOUT | CLICK_HANDLER_REMOVE_IF_NOT_TOP
	var/datum/action/bless/action

/datum/click_handler/bless/Enter()
	var/mob/living/carbon/human/H = user
	if(istype(H))
		action = H.bless_action
	if(action)
		action.background_icon_state = "bg_spell"
		action.button?.UpdateIcon()
		to_chat(user, SPAN_NOTICE("Click water, a candle, soaked incense, a prayer, melee weapon or armour. Use a lit candle on a blessed prayer to make a seal. Click the floor to sprinkle five units from a flask in hand. Press Bless again to stop."))

/datum/click_handler/bless/Exit()
	if(action)
		action.background_icon_state = "bg_default"
		action.button?.UpdateIcon()
		action = null

/datum/click_handler/bless/OnClick(atom/A, params)
	var/list/modifiers = params2list(params)
	if(A == user || modifiers["right"] || modifiers["middle"] || modifiers["shift"] || modifiers["ctrl"] || modifiers["alt"])
		user.ClickOn(A, params)
		return
	var/mob/living/carbon/human/H = user
	if(!istype(H) || !H.can_bless() || action?.owner != user)
		user.RemoveClickHandler(src)
		return
	if(istype(A, /obj/item) || istype(A, /obj/structure/reagent_dispensers/watertank))
		H.bless_item(A)
	else if(istype(A, /turf/simulated/floor) && H.Adjacent(A))
		var/turf/simulated/floor/T = A
		if(T.consecrated_floor && T.holy)
			to_chat(H, SPAN_NOTICE("This tile has already been sprinkled."))
		else if(H.apply_holy_water(5))
			T.holy = TRUE
			T.consecrated_floor = TRUE
			H.visible_message(SPAN_NOTICE("\The [H] sprinkles holy water over \the [T]."))
			if(sanctity_at(T) >= EXORCISM_SANCTITY)
				to_chat(H, SPAN_NOTICE("This ground is now holy."))
				sanctify_against_tears(get_area(T))

/mob/living/carbon/human/proc/apply_holy_water(amount)
	for(var/obj/item/reagent_containers/I in list(l_hand, r_hand))
		if(I.reagents?.has_reagent(/datum/reagent/water/holywater, amount))
			return I.reagents.remove_reagent(/datum/reagent/water/holywater, amount)
	to_chat(src, SPAN_WARNING("Hold a vessel containing at least [amount] units of holy water."))
	return FALSE

/obj/item/flame/candle/var/blessed = FALSE
/obj/item/paper/var/blessed_text
/turf/var/consecrated_floor = FALSE

/obj/item/paper/proc/has_prayer()
	if(!info)
		return FALSE
	var/static/regex/separators = regex("\[^a-z\]+", "g")
	var/static/list/words = splittext("the our for his her your their this that these with from and only thou thy shall will are who have has not into upon let give keep bring grant protect save watch suffer cleanse banish burn purge cast smite guide guard deliver stand shield bless blessed forgive pray praise hear fear know hold duty serve light soul souls spirit flesh body heart strength emperor throne humanity man god mankind imperial imperium holy sacred glory golden divine grace lord father eternal faith mercy hope death life blood fire sword evil enemy enemies darkness shadow daemon warp chaos unclean witch heretic mutant xenos terra imperator deus sanctus nobis mortis gloria dominus lux pater", " ")
	var/list/known = list()
	var/count = 0
	for(var/word in splittext(separators.Replace(lowertext(strip_html_properly(info)), " "), " "))
		if(length(word) < 2 || length(word) > 24)
			continue
		count++
		if(word in words)
			known |= word
		if(count >= 5 && length(known) >= 3)
			return TRUE
	return FALSE

/mob/living/carbon/human/proc/blessable(obj/I)
	if(QDELETED(I) || (I.loc != src && (!isturf(I.loc) || !Adjacent(I))))
		return FALSE
	if(istype(I, /obj/item/reagent_containers) || istype(I, /obj/structure/reagent_dispensers/watertank))
		return I.reagents?.has_reagent(/datum/reagent/water)
	var/obj/item/equipment = I
	return istype(equipment) && (equipment.accepts_blessing() || istype(I, /obj/item/flame/candle) || istype(I, /obj/item/paper))

/mob/living/carbon/human/proc/water_blessing_time(volume)
	return consecration_time(max(3 SECONDS, ceil(volume * (5 SECONDS) / 100)))

/mob/living/carbon/human/proc/bless_item(obj/I)
	if(!can_bless() || !blessable(I))
		to_chat(src, SPAN_WARNING("Choose water, a candle, incense, a written prayer, a melee weapon or armour within reach."))
		return
	var/obj/item/equipment = I
	if(istype(equipment) && equipment.accepts_blessing())
		return bless_equipment(equipment)
	var/volume = 0
	var/delay = consecration_time(3 SECONDS)
	if(istype(I, /obj/item/reagent_containers) || istype(I, /obj/structure/reagent_dispensers/watertank))
		volume = I.reagents.get_reagent_amount(/datum/reagent/water)
		delay = water_blessing_time(volume)
		if(delay >= 1 MINUTE)
			to_chat(src, SPAN_NOTICE("Blessing [volume] units of water will take about [ceil(delay / (1 MINUTE))] minutes."))
	var/obj/item/paper/P = I
	if(istype(P) && !P.has_prayer())
		to_chat(src, SPAN_WARNING("Write a full petition of at least five words. Include three different words of prayer, such as 'Emperor', 'protect' and 'souls'."))
		return
	if(!do_after(src, delay, I, DO_DEFAULT | DO_USER_UNIQUE_ACT) || !can_bless() || !blessable(I))
		return
	if(istype(P))
		if(!P.has_prayer())
			return
		P.blessed_text = P.info
	else if(istype(I, /obj/item/flame/candle))
		var/obj/item/flame/candle/C = I
		if(istype(C, /obj/item/flame/candle/scented/incense))
			var/obj/item/flame/candle/scented/incense/cone = C
			if(cone.recipe && !cone.prepared)
				if(cone.lit || cone.wax < cone.burn_time)
					to_chat(src, SPAN_WARNING("The cone has already burned."))
					return
				cone.consecrate()
		C.blessed = TRUE
	else
		// A larger vessel may have been refilled during the rite.
		volume = min(volume, I.reagents.get_reagent_amount(/datum/reagent/water))
		I.reagents.remove_reagent(/datum/reagent/water, volume, TRUE)
		I.reagents.add_reagent(/datum/reagent/water/holywater, volume)
	visible_message(SPAN_NOTICE("\The [src] blesses \the [I]."))
	if(isturf(I.loc) && sanctity_at(I.loc) >= EXORCISM_SANCTITY)
		to_chat(src, SPAN_NOTICE("This ground is now holy."))
		sanctify_against_tears(get_area(I))

// Only count preparations on the floor in the same visible room.
/proc/sanctity_at(turf/simulated/floor/centre)
	if(!istype(centre))
		return 0
	var/water = 0
	var/candles = 0
	var/prayers = 0
	for(var/turf/simulated/floor/T in view(5, centre))
		if(T.zone != centre.zone || get_area(T) != get_area(centre))
			continue
		if(T.holy && T.consecrated_floor)
			water += EXORCISM_SET_SIZE
		if(candles < EXORCISM_SET_SIZE)
			for(var/obj/item/flame/candle/C in T)
				if(C.blessed && ++candles == EXORCISM_SET_SIZE)
					break
		if(prayers < EXORCISM_SET_SIZE)
			for(var/obj/item/paper/P in T)
				if(P.blessed_text && P.info == P.blessed_text && ++prayers == EXORCISM_SET_SIZE)
					break
		if(water + candles + prayers >= EXORCISM_SANCTITY)
			return EXORCISM_SANCTITY
	return water + candles + prayers


/mob/living/carbon/human/proc/exorcist_will_chance()
	return clamp(45 + (get_scaled_skill(SKILL_WILLPOWER) - SKILL_TRAINED) * 10, 10, 90)

/mob/living/carbon/human/proc/within_reach_of_rite(mob/living/carbon/human/subject)
	return can_officiate() && within_inspection_range(subject)

/mob/living/carbon/human/proc/within_inspection_range(mob/living/carbon/human/subject)
	return !QDELETED(subject) && subject != src && isturf(subject.loc) && Adjacent(subject) && (subject in view(1, src))

/mob/living/carbon/human/ShiftClick(mob/user)
	. = ..()
	var/mob/living/carbon/human/H = user
	if(. && istype(H))
		H.try_chaos_inspection(src)

/mob/living/carbon/human/proc/try_chaos_inspection(mob/living/carbon/human/subject)
	if(!mind || world.time < mind.next_chaos_inspection)
		return FALSE
	if(!HasTrait(/singleton/trait/general/exorcist) && !HasTrait(/singleton/trait/general/chaos_discernment))
		if(!psi?.can_use_passive() || !length(psi.active_disciplines) || in_blank_field(src, subject))
			return FALSE
	if(!ready_for_rite() || !within_inspection_range(subject))
		return FALSE
	var/weakref/person = weakref(subject.mind || subject)
	if(world.time < mind.chaos_inspection_times?[person])
		return FALSE
	mind.next_chaos_inspection = world.time + 1 MINUTE
	LAZYSET(mind.chaos_inspection_times, person, world.time + 60 MINUTES)
	read_chaos_signs(subject, FALSE)
	return TRUE

/mob/living/carbon/human/proc/chaos_inspection_chance(mob/living/carbon/human/subject, thorough)
	var/advantage = get_scaled_skill(SKILL_WILLPOWER) - subject.get_scaled_skill(SKILL_WILLPOWER)
	var/chance = max(1, 3 + advantage + relic_grace(src, "inspection"))
	return min(95, chance + (thorough ? 5 : 0))

/mob/living/carbon/human/proc/read_chaos_signs(mob/living/carbon/human/subject, thorough)
	var/datum/chaos_oath/oath = subject.mind?.chaos_oath
	var/seen = FALSE
	// A single Willpower point is a quarter of a rank.
	if(rand(1, 100 * ATTRIBUTE_PER_RANK) <= chaos_inspection_chance(subject, thorough) * ATTRIBUTE_PER_RANK)
		if(oath && (thorough || oath.favour >= 40))
			to_chat(src, SPAN_DANGER("There are signs of devotion to the Ruinous Powers."))
			seen = TRUE
		if(thorough && (subject.get_daemon() || subject.HasTrait(/singleton/trait/daemon_host)))
			to_chat(src, SPAN_DANGER("Another presence stirs beneath the flesh."))
			seen = TRUE
	if(!seen)
		to_chat(src, SPAN_NOTICE("You discern no clear sign of Chaos."))

/mob/living/carbon/human/proc/ready_for_inspection(mob/living/carbon/human/subject)
	if(!within_reach_of_rite(subject) || (!subject.buckled && !subject.lying))
		return FALSE
	for(var/obj/item/clothing/gear in list(subject.head, subject.wear_mask, subject.wear_suit, subject.w_uniform, subject.gloves, subject.shoes))
		if(istype(gear, /obj/item/clothing/suit/armor) || istype(gear, /obj/item/clothing/head/helmet) || istype(gear, /obj/item/clothing/accessory/armor_plate) || gear.armor?["bullet"] || gear.armor?["laser"])
			return FALSE
		if(locate(/obj/item/clothing/accessory/armor_plate) in gear.accessories)
			return FALSE
	return TRUE

/mob/living/carbon/human/proc/inspect_chaos(mob/living/carbon/human/subject as mob in oview(1))
	set name = "Inspect for Chaos"
	set category = null
	set src = usr
	if(!ready_for_inspection(subject))
		to_chat(src, SPAN_WARNING("The subject must be within reach, out of armour and either buckled in or lying down."))
		return
	if(world.time < next_thorough_inspection)
		to_chat(src, SPAN_WARNING("You need more time to reflect."))
		return
	visible_message(SPAN_NOTICE("\The [src] begins examining \the [subject] for signs of corruption."))
	var/datum/callback/check = new(src, PROC_REF(ready_for_inspection), subject)
	if(do_after_detailed(src, 30 SECONDS, subject, DO_DEFAULT | DO_PUBLIC_PROGRESS | DO_USER_UNIQUE_ACT, continue_check = check) || !invoke(check))
		return
	next_thorough_inspection = world.time + 1 MINUTE
	read_chaos_signs(subject, TRUE)

/mob/living/carbon/human/proc/perform_exorcism(mob/living/carbon/human/subject as mob in oview(1))
	set name = "Perform Exorcism"
	set category = null
	set src = usr
	if(!within_reach_of_rite(subject))
		return
	var/datum/mind/officiant = mind
	var/datum/mind/patient = subject.mind
	if(alert(src, "Anoint [subject] with 10 units of holy water? Even an innocent can die. Arrange stabilising medicine first. Failure risks your life and can free the daemon.", "Exorcism", "Anoint", "Cancel") != "Anoint")
		return
	if(!within_reach_of_rite(subject) || mind != officiant || subject.mind != patient)
		return
	if(subject.exorcism || subject.stat == DEAD || subject.HasTrait(/singleton/trait/daemon_host) || !subject.should_have_organ(BP_BRAIN) || !subject.internal_organs_by_name[BP_BRAIN])
		to_chat(src, SPAN_WARNING("The rite needs a living subject. You cannot begin once the daemon has manifested or while another rite is underway."))
		return
	if(sanctity_at(subject.loc) < EXORCISM_SANCTITY)
		to_chat(src, SPAN_WARNING("The chamber still needs hallowing. Sprinkle holy water on two floor tiles. Seven blessed candles can replace one sprinkling, seven blessed prayers the other. Extra candles and prayers won't help."))
		return
	var/mob/living/simple_animal/borer/D = subject.get_daemon()
	if((D && !D.valid_pair()) || !apply_holy_water(10))
		return
	var/datum/exorcism/rite = new(src, subject, D)
	rite.invoke_rite()
	if(!QDELETED(rite))
		qdel(rite)

/datum/exorcism
	var/mob/living/carbon/human/leader
	var/mob/living/carbon/human/patient
	var/mob/living/simple_animal/borer/daemon
	var/datum/mind/officiant
	var/datum/mind/recipient
	var/turf/site

/datum/exorcism/New(mob/living/carbon/human/user, mob/living/carbon/human/subject, mob/living/simple_animal/borer/D)
	..()
	leader = user
	officiant = user.mind
	patient = subject
	site = subject.loc
	daemon = D
	subject.exorcism = src
	if(D)
		D.cancel_interaction()
		D.stop_contest()
		D.release_host_control()
	recipient = subject.mind
	QDEL_IN(src, 1 MINUTE)

/datum/exorcism/Destroy()
	if(patient?.exorcism == src)
		patient.exorcism = null
	leader = null
	patient = null
	daemon = null
	officiant = null
	recipient = null
	site = null
	return ..()

/datum/exorcism/proc/valid()
	if(QDELETED(src) || QDELETED(leader) || QDELETED(patient) || patient.exorcism != src || patient.loc != site || patient.stat == DEAD)
		return FALSE
	return leader.mind == officiant && patient.mind == recipient && patient.get_daemon() == daemon && (!daemon || daemon.valid_pair()) && leader.within_reach_of_rite(patient)

// Intercept lethal injury while both minds still belong to the living pair.
/datum/exorcism/proc/claim_on_death()
	if(QDELETED(daemon) || !valid())
		return FALSE
	patient.exorcism = null
	if(!daemon.claim_body(TRUE))
		return FALSE
	patient.rejuvenate(TRUE)
	patient.setBrainLoss(patient.maxhealth * 0.5)
	patient.visible_message(SPAN_DANGER("\The [patient] draws a ragged breath as hellfire closes the wounds!"))
	return TRUE

/mob/living/carbon/human/proc/exorcism_injury()
	var/fraction = clamp(0.30 - (get_scaled_skill(SKILL_VIGOR) - SKILL_EXPERIENCED) * 0.08, 0.12, 0.40)
	if(chem_effects[CE_STABLE] || chem_effects[CE_BRAIN_REGEN])
		fraction *= 0.5
	setBrainLoss(getBrainLoss() + maxhealth * fraction)
	if(health <= 0 || handle_death_check())
		death()

/datum/exorcism/proc/invoke_rite()
	leader.visible_message(SPAN_DANGER("\The [leader] anoints \the [patient] with holy water and begins the litany of exorcism."))
	log_attack("[key_name(leader)] began an exorcism on [key_name(patient)].")
	var/datum/callback/check = new(src, PROC_REF(valid))
	for(var/stage = 1 to 4)
		if(do_after_detailed(leader, 8 SECONDS, patient, DO_DEFAULT | DO_PUBLIC_PROGRESS | DO_USER_UNIQUE_ACT, continue_check = check) || !valid() || sanctity_at(site) < EXORCISM_SANCTITY)
			to_chat(leader, SPAN_WARNING("The litany breaks off."))
			return
		patient.visible_message(SPAN_DANGER("\The [patient] convulses as the litany rises."))
		patient.exorcism_injury()
		if(!valid())
			return
		if(stage == 1 && !daemon && prob(leader.exorcist_will_chance()))
			to_chat(leader, SPAN_WARNING("There is no daemon here! Step away now to spare the subject further injury."))

	patient.exorcism = null
	if(!daemon)
		to_chat(leader, SPAN_NOTICE("The last words fade without a response."))
		return
	// The +5 is for the holy water.
	if(prob(clamp(leader.exorcist_will_chance() + 5 + max(relic_grace(leader, "exorcism"), incense_near(leader, "Absolution") ? 10 : 0) - round(daemon.control * 0.4), 5, 95)))
		patient.exorcise_daemon()
		return
	leader.visible_message(SPAN_DANGER("The litany twists into a shriek. Warp fire lashes \the [leader]!"))
	var/resisted = prob(leader.exorcist_will_chance())
	var/endured = prob(clamp(40 + (leader.get_scaled_skill(SKILL_VIGOR) - SKILL_TRAINED) * 10, 10, 90))
	if(prob(min(100, daemon.control + 7)))
		daemon.claim_body(TRUE)
	else
		patient.exorcise_daemon()
	if(!resisted && !endured)
		leader.death()
	else
		leader.adjustFireLoss(resisted && endured ? 35 : 60)
		leader.setBrainLoss(leader.getBrainLoss() + leader.maxhealth * (resisted && endured ? 0.35 : 0.6))
		leader.Weaken(8)
		if(leader.health <= 0)
			leader.death()

#undef EXORCISM_SANCTITY
#undef EXORCISM_SET_SIZE
