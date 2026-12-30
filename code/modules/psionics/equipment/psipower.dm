/obj/item/psychic_power
	name = "psychic power"
	icon = 'icons/map_project/port/warp_cast.dmi'
	icon_override = 'icons/map_project/port/warp_cast.dmi'
	atom_flags = 0
	anchored = TRUE
	var/maintain_cost = 3
	var/mob/living/owner
	var/concentration_path

/obj/item/psychic_power/New(mob/living/_owner)
	owner = _owner
	if(!istype(owner))
		qdel(src)
		return
	START_PROCESSING(SSprocessing, src)
	..()

/obj/item/psychic_power/Destroy()
	if(istype(owner) && owner.psi)
		if(concentration_path)
			LAZYREMOVE(owner.psi.concentration, concentration_path)
		LAZYREMOVE(owner.psi.manifested_items, src)
		UNSETEMPTY(owner.psi.manifested_items)
	STOP_PROCESSING(SSprocessing, src)
	. = ..()

/obj/item/psychic_power/get_storage_cost()
	return ITEM_SIZE_NO_CONTAINER

/obj/item/psychic_power/attack_self(mob/user)
	sound_to(owner, 'sound/effects/psi/power_fail.ogg')
	user.drop_from_inventory(src)

/obj/item/psychic_power/use_before(mob/living/M, mob/living/user)
	. = FALSE
	if(M && !istype(src, /obj/item/psychic_power/telekinesis) && user.blank_blocks_power(M))
		return TRUE
	if(M.do_psionics_check(max(force, maintain_cost), user))
		to_chat(user, SPAN_DANGER("\The [src] flickers violently out of phase!"))
		return TRUE

/obj/item/psychic_power/afterattack(atom/target, mob/living/user, proximity)
	if((!proximity || !isliving(target)) && user.blank_blocks_power(target))
		return
	if(target.do_psionics_check(max(force, maintain_cost), user))
		to_chat(user, SPAN_DANGER("\The [src] flickers violently out of phase!"))
		return
	. = ..(target, user, proximity)

/obj/item/psychic_power/dropped()
	..()
	if(!QDELETED(src))
		qdel(src)

/obj/item/psychic_power/Process()
	if(istype(owner))
		owner.psi.spend_power(maintain_cost)
	if(!owner || owner.do_psionics_check(maintain_cost, owner) || !owner.IsHolding(src))
		if(istype(loc,/mob/living))
			var/mob/living/carbon/human/host = loc
			if(istype(host))
				for(var/obj/item/organ/external/organ in host.organs)
					for(var/obj/item/O in organ.implants)
						if(O == src)
							organ.implants -= src
			host.pinned -= src
			host.embedded -= src
			host.drop_from_inventory(src)
		else
			qdel(src)

/datum/psi_complexus/proc/sustain_manifest(singleton/psionic_power/spell, obj/item/psychic_power/item)
	if(!istype(item))
		return
	sustain_spell(spell, new Callback(src, PROC_REF(release_manifest), item))
	item.concentration_path = spell.type

/datum/psi_complexus/proc/release_manifest(obj/item/psychic_power/item)
	if(!QDELETED(item) && item.loc == owner)
		owner.drop_from_inventory(item)
