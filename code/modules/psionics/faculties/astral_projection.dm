/singleton/psionic_power/focused/astral_projection
	name = "Astral Projection"
	bar_icon = "astral_projection"
	faculty = PSI_TELEPATHY
	min_rank = PSI_RANK_DELTA
	cost = 65
	recharge = 1 MINUTE
	reach = 0
	use_description = "Travel within the same region. Doors let you through. Walls and active void shields stop you. Your other spells drop three grades. Projection uses one concentration slot. Use Return to Body under Psyker. Taking damage or casting another spell delays your return for one minute. Psykers and daemons see your form. Your body suffers 40% of melee, psychic, energy and daemon hits and 10% of other damage."

/singleton/psionic_power/focused/astral_projection/valid_target(mob/living/caster, mob/living/target)
	return ..() && !caster.eyeobj && !caster.machine && !caster.iron_shell && !caster.psi?.projection

/singleton/psionic_power/focused/astral_projection/apply_effect(mob/living/caster, mob/living/target, grade)
	caster.psi.start_projection(src)

GLOBAL_LIST_EMPTY(astral_eyes)

/datum/psi_complexus
	var/mob/observer/eye/astral/projection

/mob/living/proc/psi_origin()
	return psi?.projection ? get_turf(psi.projection) : get_turf(src)

/mob/living/proc/return_to_body()
	set name = "Return to Body"
	set category = "Psyker"
	var/mob/observer/eye/astral/eye = psi?.projection
	if(!eye)
		return
	if(world.time < eye.return_after)
		to_chat(src, SPAN_WARNING("You must wait [ceil((eye.return_after - world.time) / 10)] seconds before returning to your body."))
		return
	psi.release_focus(/singleton/psionic_power/focused/astral_projection)

/datum/psi_complexus/proc/start_projection(singleton/psionic_power/spell)
	if(projection || owner.eyeobj || !isturf(owner.loc))
		return
	projection = new(owner.loc)
	projection.owner = owner
	projection.form = new(owner.loc)
	projection.form.body = owner
	projection.form.refresh_viewers()
	projection.planet = planet_for_level(owner.z)
	if(!projection.planet)
		projection.levels = GLOB.using_map.local_vox_levels(owner.z)
	GLOB.astral_eyes += projection
	owner.eyeobj = projection
	owner.verbs |= /mob/living/proc/return_to_body
	owner.reset_view(projection)
	owner.update_sight()
	sustain_spell(spell, new Callback(src, PROC_REF(end_projection)))
	stop_listening()
	end_lightning()
	refresh_projection()
	to_chat(owner, SPAN_NOTICE("Your body falls still. Use Return to Body under Psyker to wake."))

/datum/psi_complexus/proc/refresh_projection()
	owner.RemoveClickHandler(/datum/click_handler/psi_target)
	rebuild_power_cache = TRUE
	refresh_rune_mark()
	ui?.rebuild()

/datum/psi_complexus/proc/check_projection()
	if(!projection)
		return
	if(owner.stat == DEAD || QDELETED(projection) || QDELETED(projection.form))
		release_focus(/singleton/psionic_power/focused/astral_projection)
		return
	if(projection.form.loc != projection.loc)
		projection.form.forceMove(projection.loc)
	if(owner.client && owner.eyeobj == projection && owner.client.eye != projection)
		owner.reset_view(projection)
	if(world.time >= projection.form.next_refresh)
		projection.form.refresh_viewers()

/datum/psi_complexus/proc/end_projection()
	var/mob/observer/eye/astral/eye = projection
	if(!eye)
		return
	projection = null
	GLOB.astral_eyes -= eye
	end_lightning()
	stop_listening()
	owner.verbs -= /mob/living/proc/return_to_body
	if(owner.eyeobj == eye)
		owner.eyeobj = null
		owner.reset_view()
		owner.update_sight()
	QDEL_NULL(eye.form)
	eye.owner = null
	if(!QDELETED(eye))
		qdel(eye)
	if(!QDELETED(owner) && !QDELETED(src))
		refresh_projection()
		to_chat(owner, SPAN_NOTICE("You return to your body."))

/mob/observer/eye/astral
	name = "astral projection"
	icon = null
	ghost_image_flag = 0
	var/mob/living/astral_form/form
	mouse_opacity = 0
	var/obj/overmap/visitable/sector/exoplanet/planet
	var/list/levels
	var/return_after = 0

/mob/observer/eye/astral/proc/delay_return()
	return_after = world.time + 1 MINUTE

/mob/observer/eye/astral/proc/in_region(turf/T)
	if(!istype(T))
		return FALSE
	if(planet)
		return !QDELETED(planet) && planet_for_level(T.z) == planet
	return (T.z in levels) && !planet_for_level(T.z)

/mob/observer/eye/astral/possess(mob/user)
	if(user == owner)
		user.reset_view(src)

/mob/observer/eye/astral/EyeMove(direct)
	var/mob/living/body = owner
	if(!body || body.psi?.projection != src)
		return FALSE
	body.psi.check_projection()
	if(QDELETED(src) || !owner)
		return FALSE
	return travel(direct)

/mob/observer/eye/astral/proc/travel(direct)
	var/turf/T
	switch(direct)
		if(UP)
			T = GetAbove(src)
		if(DOWN)
			T = GetBelow(src)
		else
			T = get_step(src, direct)
	if(planet && istype(T, /turf/simulated/planet_edge))
		var/turf/simulated/planet_edge/edge = T
		return move_form(edge.crossing_destination(planet, src), TRUE)
	return move_form(T, direct == UP || direct == DOWN)

/mob/observer/eye/astral/proc/open_tile(turf/T)
	if(!T || T.density)
		return FALSE
	// Closed doors are deliberately ignored, even when opaque.
	for(var/obj/shield/S in T)
		if(S.density)
			return FALSE
	for(var/obj/machinery/shieldwall/W in T)
		if(W.density)
			return FALSE
	return TRUE

/mob/observer/eye/astral/proc/clear_route(turf/T, crossing = FALSE)
	if(!in_region(T) || T == loc || !open_tile(T))
		return FALSE
	if(crossing)
		return TRUE
	if(T.z != z)
		return FALSE
	var/turf/last = loc
	for(var/turf/step_tile in getline(last, T))
		if(step_tile == last)
			continue
		if(step_tile != T && !open_tile(step_tile))
			return FALSE
		if(step_tile.x != last.x && step_tile.y != last.y)
			if(!open_tile(locate(last.x, step_tile.y, z)) && !open_tile(locate(step_tile.x, last.y, z)))
				return FALSE
		last = step_tile
	return TRUE

/mob/observer/eye/astral/proc/move_form(turf/T, crossing = FALSE)
	if(QDELETED(form) || !clear_route(T, crossing))
		return FALSE
	var/mob/living/body = owner
	if(T.z != z)
		body.psi.end_lightning()
	var/turf/previous = loc
	if(!forceMove(T))
		return FALSE
	if(!form.forceMove(T))
		forceMove(previous)
		return FALSE
	return TRUE

/mob/observer/eye/astral/release(mob/user)
	if(owner && QDELETED(src))
		var/mob/living/body = owner
		body.psi?.release_focus(/singleton/psionic_power/focused/astral_projection)

/mob/living/astral_form
	name = "astral form"
	icon = null
	density = FALSE
	anchored = TRUE
	var/mob/living/body
	var/image/likeness
	var/list/viewers = list()
	var/next_refresh

/mob/living/astral_form/proc/daemonic(mob/M)
	if(istype(M, /mob/living/simple_animal/hostile/daemon) || istype(M, /mob/living/simple_animal/hostile/nurgling) || istype(M, /mob/living/simple_animal/familiar/horror) || istype(M, /mob/living/simple_animal/borer))
		return TRUE
	var/mob/living/simple_animal/borer/D = M?.get_daemon()
	return D?.controlling

/mob/living/astral_form/is_invisible_to(mob/viewer)
	var/mob/living/L = viewer
	return !istype(L) || !(viewer == body || L.psi?.rating >= PSI_RANK_IOTA || daemonic(viewer))

/mob/living/astral_form/proc/refresh_viewers()
	next_refresh = world.time + 2 SECONDS
	if(!likeness)
		likeness = image(body.icon, src)
		likeness.appearance = body.appearance
		likeness.plane = DEFAULT_PLANE
		likeness.layer = ABOVE_HUMAN_LAYER
		likeness.alpha = 155
		likeness.color = "#ed95ff"
		likeness.mouse_opacity = 1
	var/list/current = list()
	for(var/mob/living/L in GLOB.player_list)
		if(L.client && L.stat != DEAD && !is_invisible_to(L))
			current += L.client
			if(!(L.client in viewers))
				L.client.images |= likeness
	for(var/client/C in viewers - current)
		C.images -= likeness
	viewers = current

/mob/living/astral_form/Destroy()
	for(var/client/C in viewers)
		C.images -= likeness
	viewers = null
	QDEL_NULL(likeness)
	body = null
	return ..()

/mob/living/astral_form/Life()
	return

/mob/living/astral_form/proc/transfer_hit(amount, burn, strong, mob/attacker)
	if(amount <= 0 || QDELETED(body) || body.stat == DEAD || (body.status_flags & GODMODE))
		return FALSE
	body.psi?.projection?.delay_return()
	// The hit was already resolved against the form. Don't roll its force a second time.
	amount *= (strong || daemonic(attacker)) ? 0.4 : 0.1
	body.apply_damage(amount, burn ? DAMAGE_BURN : DAMAGE_BRUTE, BP_CHEST, DAMAGE_FLAG_BYPASS_PSI, armor_pen = 100, silent = TRUE, damage_scale = 1)
	return TRUE

/mob/living/astral_form/adjustBruteLoss(amount)
	return transfer_hit(amount, FALSE)

/mob/living/astral_form/adjustFireLoss(amount)
	return transfer_hit(amount, TRUE)

/mob/living/astral_form/ex_act(severity, turf_breaker, blast_scale = 1)
	switch(severity)
		if(EX_ACT_DEVASTATING)
			adjustBruteLoss(500 * blast_scale)
		if(EX_ACT_HEAVY)
			adjustBruteLoss(120 * blast_scale)
		if(EX_ACT_LIGHT)
			adjustBruteLoss(30 * blast_scale)

/mob/living/astral_form/fire_act(datum/gas_mixture/air, exposed_temperature, exposed_volume)
	adjustFireLoss(clamp((exposed_temperature - T0C) / 100, 0, 20))

/mob/living/astral_form/attack_generic(mob/user, damage, attack_message)
	return transfer_hit(damage, FALSE, TRUE, user)

/mob/living/astral_form/attack_hand(mob/living/carbon/human/user)
	if(istype(user) && user.a_intent == I_HURT && !is_invisible_to(user))
		user.do_attack_animation(src)
		return transfer_hit(3 * user.get_melee_size_damage_multiplier(), FALSE, TRUE, user)

/mob/living/astral_form/psi_shock(mob/living/caster, strength, grade, zone)
	return transfer_hit(strength, TRUE, TRUE, caster)

/mob/living/astral_form/apply_damage(damage, damagetype, def_zone, damage_flags, used_weapon, armor_pen, silent, given_organ, mob/living/pact_source, damage_scale, list/hit_result, list/pending_wear)
	var/obj/item/projectile/P = used_weapon
	var/strong = (damage_flags & (DAMAGE_FLAG_MELEE | DAMAGE_FLAG_ENERGY | DAMAGE_FLAG_LASER)) || damagetype == DAMAGE_PSIONIC || damagetype == DAMAGE_SHOCK
	if(istype(P))
		pact_source = P.firer
		strong = strong || P.spell_projectile
	else if(pact_source?.psi && !used_weapon && !(damage_flags & DAMAGE_FLAG_EXPLODE))
		strong = TRUE
	return transfer_hit(damage, damagetype == DAMAGE_BURN || damagetype == DAMAGE_SHOCK, strong, pact_source)
