// The synthesiser and the guide use the same formulae.
GLOBAL_LIST_INIT(incense_recipes, list(
	"Ecclesiarchy" = list(/datum/reagent/carbon = 5, /datum/reagent/sugar = 5),
	"Consecrated" = list(/datum/reagent/carbon = 5, /datum/reagent/iron = 5),
	"Absolution" = list(/datum/reagent/carbon = 5, /datum/reagent/sugar = 5, /datum/reagent/tungsten = 5),
	"Hexagrammatic" = list(/datum/reagent/carbon = 5, /datum/reagent/copper = 10, /datum/reagent/tungsten = 5),
	"Martyr" = list(/datum/reagent/carbon = 5, /datum/reagent/iron = 5, /datum/reagent/sugar = 5),
	"Banishment" = list(/datum/reagent/carbon = 5, /datum/reagent/iron = 10, /datum/reagent/copper = 10, /datum/reagent/tungsten = 5)
))
GLOBAL_LIST_INIT(incense_minutes, list("Ecclesiarchy" = 20, "Consecrated" = 15, "Absolution" = 15, "Hexagrammatic" = 10, "Martyr" = 10, "Banishment" = 5))

/obj/item/flame/candle/scented/incense
	var/recipe
	var/prepared
	var/extended = FALSE

/obj/item/flame/candle/scented/incense/ecclesiarchy
	recipe = "Ecclesiarchy"

/obj/item/flame/candle/scented/incense/consecrated
	recipe = "Consecrated"

/obj/item/flame/candle/scented/incense/absolution
	recipe = "Absolution"

/obj/item/flame/candle/scented/incense/hexagrammatic
	recipe = "Hexagrammatic"

/obj/item/flame/candle/scented/incense/martyr
	recipe = "Martyr"

/obj/item/flame/candle/scented/incense/banishment
	recipe = "Banishment"

/obj/item/flame/candle/scented/incense/proc/consecrate()
	if(!recipe || prepared || lit || wax < burn_time)
		return
	prepared = TRUE
	blessed = TRUE
	name = "incense of [recipe]"
	burn_time = GLOB.incense_minutes[recipe] * 1 MINUTE
	wax = burn_time

/obj/item/flame/candle/scented/incense/proc/infuse(datum/reagents/mix, mob/user)
	if(recipe || lit || wax < burn_time || !mix)
		to_chat(user, SPAN_WARNING("Use a fresh cone and a loaded beaker."))
		return
	for(var/kind in GLOB.incense_recipes)
		var/list/formula = GLOB.incense_recipes[kind]
		if(length(mix.reagent_list) != length(formula))
			continue
		var/matches = TRUE
		for(var/reagent in formula)
			if(mix.get_reagent_amount(reagent) != formula[reagent])
				matches = FALSE
				break
		if(!matches)
			continue
		mix.clear_reagents()
		recipe = kind
		blessed = FALSE
		name = "unblessed incense of [kind]"
		to_chat(user, SPAN_NOTICE("The mixture soaks into the cone. It still needs a blessing."))
		return TRUE
	to_chat(user, SPAN_WARNING("The mixture is unsuitable for incense."))

/obj/item/flame/candle/scented/incense/examine(mob/user, distance)
	. = ..()
	var/mob/living/carbon/human/H = user
	if(recipe && !prepared)
		to_chat(user, SPAN_NOTICE("The cone needs a blessing before it can be used in a censer."))
	if(istype(H) && H.can_bless())
		to_chat(H, SPAN_NOTICE("<a href='?src=\ref[src];incense_guide=1'>Guide</a>"))

/obj/item/flame/candle/scented/incense/Topic(href, list/href_list)
	if(!href_list["incense_guide"])
		return ..()
	var/mob/living/carbon/human/H = usr
	if(!istype(H) || !H.can_bless() || (loc != H && !(src in view(H))))
		return
	var/list/lines = list("<h2>Ecclesiarchy incense</h2>Mix one measure in a clean beaker at an alchemical synthesiser. Leave the beaker in place and use a fresh incense cone on the machine. Select Bless and touch the soaked cone before lighting it.<p>Put the cone in a censer and light the censer with a flame. Hold it or set it down. Use it in hand to extinguish it, then again to remove the cone.</p>")
	lines += "Ecclesiarchy incense steadies the mind. The Martyr also dulls pain. Consecrated incense hampers daemons, and Banishment weakens their flesh. Absolution assists an exorcist. Hexagrammatic smoke disrupts every psyker in reach, including allies."
	lines += "For a sanctuary, sprinkle the floor with holy water. On the same tile place a gilded reliquary, two lit blessed candles and a burning censer of sanctified incense."
	for(var/kind in GLOB.incense_recipes)
		var/list/formula = GLOB.incense_recipes[kind]
		var/list/ingredients = list()
		for(var/datum/reagent/R as anything in formula)
			ingredients += "[formula[R]] units of [initial(R.name)]"
		lines += "<b>[kind]</b> ([GLOB.incense_minutes[kind]] minutes)<br>[english_list(ingredients)]"
	show_browser(H, jointext(lines, "<p>"), "window=incense_guide;size=490x520")

/obj/item/storage/candle_box/incense/ecclesiarchy
	name = "box of Ecclesiarchy incense"
	startswith = list(/obj/item/flame/candle/scented/incense/ecclesiarchy = 6)

/obj/item/storage/candle_box/incense/consecrated
	name = "box of consecrated incense"
	startswith = list(/obj/item/flame/candle/scented/incense/consecrated = 4)

/obj/item/melee/whip/censer
	var/obj/item/flame/candle/scented/incense/cone
	var/incense_radius = 3
	var/long_burn = FALSE

/obj/item/melee/whip/censer/use_tool(obj/item/tool, mob/living/user, list/click_params)
	if(istype(tool, /obj/item/flame/candle/scented/incense))
		var/obj/item/flame/candle/scented/incense/I = tool
		if(cone || I.lit || (I.recipe && !I.prepared))
			to_chat(user, SPAN_WARNING("The censer must be empty and the cone unlit. Soaked cones need a blessing first."))
		else if(user.unEquip(I, src))
			cone = I
			to_chat(user, SPAN_NOTICE("You load \the [I] into \the [src]."))
		return TRUE
	if(isFlameOrHeatSource(tool))
		if(!cone)
			to_chat(user, SPAN_WARNING("The censer is empty."))
		else if(!cone.lit)
			ignite_cone()
		return TRUE
	return ..()

/obj/item/melee/whip/censer/proc/ignite_cone()
	if(!cone || cone.lit)
		return
	if(long_burn && !cone.extended)
		cone.extended = TRUE
		cone.wax *= 2
		cone.burn_time *= 2
	cone.light()
	icon_state = "psycenser-on"
	GLOB.burning_censers |= src
	set_light(2)

/obj/item/melee/whip/censer/proc/stop_burning()
	GLOB.burning_censers -= src
	icon_state = initial(icon_state)
	set_light(0)

/obj/item/melee/whip/censer/attack_self(mob/user)
	if(!cone)
		to_chat(user, SPAN_NOTICE("Fit an incense cone and light it with a flame."))
	else if(cone.lit)
		cone.extinguish(user)
	else
		var/obj/item/I = cone
		I.forceMove(get_turf(user))
		user.put_in_hands(I)

/obj/item/melee/whip/censer/examine(mob/user, distance)
	. = ..()
	if(long_burn)
		to_chat(user, SPAN_NOTICE("A cone burns twice as long in this censer. Its smoke reaches [incense_radius] paces."))
	if(cone)
		to_chat(user, SPAN_NOTICE("It holds \a [cone]. [cone.lit ? "Smoke rises from the bowl." : "The coals are cold."]"))

/obj/item/melee/whip/censer/Exited(atom/movable/AM, atom/newloc)
	. = ..()
	if(AM == cone)
		stop_burning()
		cone = null

/obj/item/melee/whip/censer/Destroy()
	GLOB.burning_censers -= src
	QDEL_NULL(cone)
	return ..()

/obj/item/flame/candle/scented/incense/extinguish(mob/user, no_message)
	var/obj/item/melee/whip/censer/C = loc
	if(istype(C))
		C.stop_burning()
	return ..()

/obj/item/flame/candle/scented/incense/Destroy()
	var/obj/item/melee/whip/censer/C = loc
	if(istype(C))
		C.stop_burning()
		C.cone = null
	return ..()

GLOBAL_LIST_EMPTY(burning_censers)

/proc/chapel_distance(atom/A, atom/B, radius)
	if(!A || !B)
		return FALSE
	var/turf/T = get_turf(A)
	var/turf/U = get_turf(B)
	return T && U && T.z == U.z && get_dist(T, U) <= radius

/obj/item/proc/held_for_rite()
	var/mob/living/H = loc
	return istype(H) && H.stat != DEAD && (H.l_hand == src || H.r_hand == src)

/proc/incense_near(atom/target, kind)
	for(var/obj/item/melee/whip/censer/C as anything in GLOB.burning_censers)
		if(C.cone?.prepared && C.cone.recipe == kind && C.cone.lit && (isturf(C.loc) || C.held_for_rite()) && chapel_distance(C, target, C.incense_radius))
			return TRUE
	return FALSE
