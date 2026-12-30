/obj/item/storage/box/ammo/mortar
	name = "squad mortar ammunition"
	desc = "A steel case with six padded shell compartments."
	w_class = ITEM_SIZE_LARGE
	max_w_class = ITEM_SIZE_NORMAL
	max_storage_space = 6 * BASE_STORAGE_COST(ITEM_SIZE_NORMAL)
	contents_allowed = list(/obj/item/mortar_shell)
	foldable = null
	startswith = list(
		/obj/item/mortar_shell = 2,
		/obj/item/mortar_shell/smoke = 2,
		/obj/item/mortar_shell/flare = 1,
		/obj/item/mortar_shell/flare/blue = 1
	)

/obj/item/mortar_shell
	name = "HE mortar shell"
	desc = "A fin-stabilised fragmentation round for a squad mortar."
	icon = 'icons/obj/items/mortars.dmi'
	icon_state = "he_mortar"
	item_state = "grenade"
	w_class = ITEM_SIZE_NORMAL
	var/payload = /obj/item/grenade/frag
	var/flare_colour

/obj/item/mortar_shell/incendiary
	name = "incendiary mortar shell"
	desc = "An incendiary round with a red band around the nose."
	icon_state = "inc_mortar"
	payload = /obj/item/grenade/chem_grenade/incendiary

/obj/item/mortar_shell/gas
	name = "tear gas mortar shell"
	desc = "A thin-walled shell filled with an irritant."
	icon_state = "gas_mortar"
	payload = /obj/item/grenade/chem_grenade/teargas

/obj/item/mortar_shell/smoke
	name = "smoke mortar shell"
	desc = "A finned shell containing a smoke canister."
	icon_state = "gas_mortar"
	payload = /obj/item/grenade/smokebomb

/obj/item/mortar_shell/flare
	name = "red illumination shell"
	desc = "A small parachute flare sits inside the shell casing."
	icon_state = "r_flare"
	payload = null
	flare_colour = "#FF5345"

/obj/item/mortar_shell/flare/blue
	name = "blue illumination shell"
	icon_state = "b_flare"
	flare_colour = "#66AFFF"

/obj/item/mortar_shell/arty
	name = "132mm Basilisk shell"
	desc = "A heavy fragmentation shell for a Basilisk field gun."
	icon_state = "arty_shell"
	w_class = ITEM_SIZE_LARGE
	payload = /obj/item/grenade/frag/high_yield

/obj/item/mortar_shell/proc/land(turf/site, mob/living/gunner)
	if(site?.orbital_target())
		if(flare_colour)
			var/obj/temporary/flare = new(site, 45 SECONDS, icon, istype(src, /obj/item/mortar_shell/flare/blue) ? "blueFlare" : "redFlare")
			flare.set_light(8, 2, flare_colour)
		else
			var/obj/item/grenade/G = new payload(site)
			G.detonate(gunner)
	qdel(src)

/obj/item/mortar_launcher
	name = "Astra Militarum squad mortar"
	desc = "A short mortar tube with a folding bipod and an optical sight."
	icon = 'icons/obj/items/mortars.dmi'
	icon_state = "mortar_tube"
	item_icons = list(slot_l_hand_str = 'icons/obj/items/mortars.dmi', slot_r_hand_str = 'icons/obj/items/mortars.dmi')
	item_state_slots = list(slot_l_hand_str = "mortar inhand l", slot_r_hand_str = "mortar inhand r")
	w_class = ITEM_SIZE_HUGE
	slot_flags = 0
	zoomdevicename = "mortar sight"
	var/obj/item/mortar_shell/loaded
	var/artillery = FALSE

/obj/item/mortar_launcher/chaos
	name = "Blood Pact squad mortar"
	desc = "A short mortar with dark red paint flaking from the bipod."
	color = "#BD786A"

/obj/item/mortar_launcher/basilisk
	name = "improvised Basilisk launcher"
	desc = "A cut-down artillery tube on a crude mortar mount. It takes a single 132mm shell."
	artillery = TRUE
	w_class = ITEM_SIZE_GARGANTUAN

/obj/item/mortar_launcher/examine(mob/user, distance)
	. = ..()
	if(distance <= 1)
		to_chat(user, SPAN_NOTICE(loaded ? "It holds \a [loaded]." : "The tube is empty."))
		to_chat(user, SPAN_NOTICE("Load a shell, face your target and use the mortar in hand on open planetary ground. Keep your other hand free and click a point 6 to 20 tiles away to fire."))

/obj/item/mortar_launcher/proc/accepts_shell(obj/item/mortar_shell/shell)
	return !loaded && istype(shell) && (artillery == istype(shell, /obj/item/mortar_shell/arty))

/obj/item/mortar_launcher/use_tool(obj/item/tool, mob/living/user, list/click_params)
	if(!istype(tool, /obj/item/mortar_shell))
		return ..()
	if(!accepts_shell(tool))
		to_chat(user, SPAN_WARNING(loaded ? "The tube is already loaded." : "That shell doesn't fit."))
		return TRUE
	if(user.unEquip(tool, src) && tool.loc == src)
		loaded = tool
		playsound(src, 'sound/weapons/mortar_load.ogg', 50, FALSE)
	return TRUE

/obj/item/mortar_launcher/attack_self(mob/living/user)
	if(zoom)
		unzoom(user)
		return
	var/turf/site = user.loc
	if(!istype(site) || !site.orbital_target())
		to_chat(user, SPAN_WARNING("You need open ground under a clear sky."))
		return
	if(!loaded || user.get_inactive_hand())
		to_chat(user, SPAN_WARNING("Load the tube and leave your other hand free."))
		return
	if(user.get_active_hand() == src)
		zoom(user, 12, 8)
		if(zoom)
			playsound(src, 'sound/weapons/mortar_deploy.ogg', 50, FALSE)

/obj/item/mortar_launcher/afterattack(atom/target, mob/living/user, proximity_flag, click_parameters)
	if(proximity_flag || !zoom || !loaded || loaded.loc != src || user.get_active_hand() != src || user.get_inactive_hand())
		return FALSE
	var/turf/origin = user.loc
	var/turf/site = get_turf(target)
	if(!istype(origin) || !site || site.z != origin.z || !origin.orbital_target() || !site.orbital_target() || get_dist(origin, site) < 6 || get_dist(origin, site) > 20)
		to_chat(user, SPAN_WARNING("The target must be on open ground 6 to 20 tiles away."))
		return TRUE
	var/obj/item/mortar_shell/round_fired = loaded
	loaded = null
	round_fired.forceMove(null)
	unzoom(user)
	playsound(origin, 'sound/weapons/mortar_fire.ogg', 100, FALSE)
	playsound(site, 'sound/items/whistle.ogg', 75, FALSE)
	site.visible_message(SPAN_DANGER("An incoming shell whistles overhead!"))
	msg_admin_attack("[key_name(user)] fired [round_fired] from [origin.x],[origin.y],[origin.z] at [site.x],[site.y],[site.z].")
	addtimer(new Callback(round_fired, TYPE_PROC_REF(/obj/item/mortar_shell, land), site, user), 4 SECONDS)
	return TRUE
