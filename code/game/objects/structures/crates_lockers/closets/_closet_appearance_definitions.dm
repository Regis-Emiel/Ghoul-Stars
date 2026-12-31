/obj/structure/closet/debug/Initialize(maploading, newappearance)
	closet_appearance = newappearance
	. = ..()

/singleton/closet_appearance
	var/color = "#49443b"
	var/decals = list(
		"upper_vent",
		"lower_vent",
		"scrawl" = COLOR_OFF_WHITE
	)
	var/list/extra_decals
	var/icon/icon
	var/base_icon =  'icons/obj/closets/bases/closet.dmi'
	var/decal_icon = 'icons/obj/closets/decals/closet.dmi'
	var/can_lock = FALSE

/singleton/closet_appearance/New()
	// Build our colour and decal lists.
	if(LAZYLEN(extra_decals))
		if(!decals)
			decals = list()
		for(var/thing in extra_decals)
			decals[thing] = extra_decals[thing]
	for(var/thing in decals)
		if(isnull(decals[thing]))
			decals[thing] = color

	// Create a list of valid icon states for decals
	var/list/icon_states = icon_states(decal_icon)

	// Declare storage vars for icons.
	var/icon/open_icon
	var/icon/closed_emagged_icon
	var/icon/closed_emagged_welded_icon
	var/icon/closed_locked_icon
	var/icon/closed_locked_welded_icon
	var/icon/closed_unlocked_icon
	var/icon/closed_unlocked_welded_icon

	// Create open icon.
	var/icon/new_icon = new
	if(base_icon == 'icons/obj/closets/bases/closet.dmi')
		var/housing = can_lock ? "secure" : "plain"
		open_icon = icon(base_icon, "[housing]_open")
		closed_emagged_icon = icon(base_icon, "[housing]_closed")

	else if(type == /singleton/closet_appearance/crate || type == /singleton/closet_appearance/crate/plastic)
		var/skin = type == /singleton/closet_appearance/crate ? "freight" : "resin"
		open_icon = icon('icons/map_project/port/is12_storage.dmi', "[skin]-open")
		closed_emagged_icon = icon('icons/map_project/port/is12_storage.dmi', skin)
	else
		open_icon = icon(base_icon, "base")
		open_icon.Blend(icon(base_icon, "open"), ICON_OVERLAY)
		open_icon.Blend(color, BLEND_ADD)
		if(decal_icon)
			for(var/thing in decals)
				var/icon/this_decal_icon
				if (icon_states.Find("[thing]_open"))
					this_decal_icon = icon(decal_icon, "[thing]_open")
				else if (icon_states.Find(thing))
					this_decal_icon = icon(decal_icon, thing)
				if(this_decal_icon)
					this_decal_icon.Blend(decals[thing], BLEND_ADD)
					open_icon.Blend(this_decal_icon, ICON_OVERLAY)
		open_icon.Blend(icon(base_icon, "interior"), ICON_OVERLAY)

		closed_emagged_icon = icon(base_icon, "base")
		if(can_lock)
			closed_emagged_icon.Blend(icon(base_icon, "lock"), ICON_OVERLAY)
		closed_emagged_icon.Blend(color, BLEND_ADD)
		if(decal_icon)
			for(var/thing in decals)
				var/icon/this_decal_icon
				if (icon_states.Find("[thing]_closed"))
					this_decal_icon = icon(decal_icon, "[thing]_closed")
				else if (icon_states.Find(thing))
					this_decal_icon = icon(decal_icon, thing)
				if(this_decal_icon)
					this_decal_icon.Blend(decals[thing], BLEND_ADD)
					closed_emagged_icon.Blend(this_decal_icon, ICON_OVERLAY)
	closed_locked_icon =   icon(closed_emagged_icon)
	closed_unlocked_icon = icon(closed_emagged_icon)

	// Add lock lights.
	if(can_lock)
		var/icon/light = icon(base_icon, "light")
		light.Blend(COLOR_RED, BLEND_ADD)
		closed_locked_icon.Blend(light, ICON_OVERLAY)
		light = icon(base_icon, "light")
		light.Blend(COLOR_LIME, BLEND_ADD)
		closed_unlocked_icon.Blend(light, ICON_OVERLAY)

	// Add welded states.
	var/icon/welded = icon(base_icon, "welded")
	closed_locked_welded_icon =   icon(closed_locked_icon)
	closed_unlocked_welded_icon = icon(closed_unlocked_icon)
	closed_emagged_welded_icon =  icon(closed_emagged_icon)
	closed_locked_welded_icon.Blend(welded, ICON_OVERLAY)
	closed_unlocked_welded_icon.Blend(welded, ICON_OVERLAY)
	closed_emagged_welded_icon.Blend(welded, ICON_OVERLAY)

	// Finish up emagged icons.
	var/icon/sparks = icon(base_icon, "sparks")
	closed_emagged_icon.Blend(sparks, ICON_OVERLAY)
	closed_emagged_welded_icon.Blend(sparks, ICON_OVERLAY)

	// Insert our bevy of icons into the final icon file.
	new_icon.Insert(open_icon,                   "open")
	new_icon.Insert(closed_emagged_icon,         "closed_emagged")
	new_icon.Insert(closed_emagged_welded_icon,  "closed_emagged_welded")
	new_icon.Insert(closed_locked_icon,          "closed_locked")
	new_icon.Insert(closed_locked_welded_icon,   "closed_locked_welded")
	new_icon.Insert(closed_unlocked_icon,        "closed_unlocked")
	new_icon.Insert(closed_unlocked_welded_icon, "closed_unlocked_welded")

	// Set icon!
	icon = new_icon

/singleton/closet_appearance/tactical
	color = COLOR_RED_GRAY
	extra_decals = list(
		"inset" = COLOR_GRAY
	)

/singleton/closet_appearance/tactical/alt
	color = COLOR_PALE_BTL_GREEN

/singleton/closet_appearance/wardrobe
	extra_decals = list(
		"stripe_horizontal" = COLOR_PALE_BLUE_GRAY,
		"stripe_w" = COLOR_GRAY
	)

/singleton/closet_appearance/wardrobe/mixed
	extra_decals = list(
		"stripe_horizontal_upper" = COLOR_PURPLE_GRAY,
		"stripe_horizontal_lower" = COLOR_PALE_RED_GRAY,
		"stripe_w" = COLOR_OFF_WHITE
	)

/singleton/closet_appearance/wardrobe/orange
	extra_decals = list(
		"stripe_horizontal" = COLOR_PALE_ORANGE,
		"stripe_w" = COLOR_OFF_WHITE
	)

/singleton/closet_appearance/wardrobe/green
	extra_decals = list(
		"stripe_horizontal" = COLOR_GREEN_GRAY,
		"stripe_w" = COLOR_OFF_WHITE
	)

/singleton/closet_appearance/wardrobe/grey
	color = "#483d36"
	extra_decals = list(
		"stripe_horizontal" = "#997445",
		"stripe_w" = COLOR_OFF_WHITE
	)

/singleton/closet_appearance/wardrobe/pink
	extra_decals = list(
		"stripe_horizontal" = COLOR_PALE_PINK,
		"stripe_w" = COLOR_OFF_WHITE
	)

/singleton/closet_appearance/wardrobe/black
	extra_decals = list(
		"stripe_horizontal" = COLOR_GRAY20,
		"stripe_w" = COLOR_OFF_WHITE
	)

/singleton/closet_appearance/wardrobe/yellow
	extra_decals = list(
		"stripe_horizontal" = COLOR_PALE_YELLOW,
		"stripe_w" = COLOR_OFF_WHITE
	)

/singleton/closet_appearance/wardrobe/red
	extra_decals = list(
		"stripe_horizontal" = COLOR_RED_GRAY,
		"stripe_w" = COLOR_OFF_WHITE
	)

/singleton/closet_appearance/wardrobe/white
	extra_decals = list(
		"stripe_horizontal" = COLOR_GRAY,
		"stripe_w" = COLOR_OFF_WHITE,
	)

/singleton/closet_appearance/bio
	color = COLOR_PALE_ORANGE
	decals = list(
		"l3" = COLOR_OFF_WHITE,
		"stripe_horizontal_narrow" = COLOR_ORANGE
	)
	extra_decals = list(
		"biohazard" = COLOR_OFF_WHITE
	)

/singleton/closet_appearance/bio/command
	extra_decals = list(
		"lower_half_solid" = COLOR_BLUE_GRAY,
		"biohazard" = COLOR_OFF_WHITE
	)

/singleton/closet_appearance/bio/science
	extra_decals = list(
		"lower_half_solid" = COLOR_PALE_YELLOW,
		"biohazard" = COLOR_OFF_WHITE
	)

/singleton/closet_appearance/bio/security
	extra_decals = list(
		"lower_half_solid" = COLOR_RED_GRAY,
		"biohazard" = COLOR_OFF_WHITE
	)

/singleton/closet_appearance/bio/janitor
	color = COLOR_PURPLE
	decals = list(
		"l3" = COLOR_OFF_WHITE,
	)
	extra_decals = list(
		"stripe_horizontal_broad" = COLOR_ORANGE,
		"biohazard" = COLOR_OFF_WHITE
	)

/singleton/closet_appearance/bio/virology
	extra_decals = list(
		"lower_half_solid" = COLOR_GREEN_GRAY,
		"biohazard" = COLOR_OFF_WHITE
	)

/singleton/closet_appearance/secure_closet
	color = "#393937"
	can_lock = TRUE

/singleton/closet_appearance/secure_closet/engineering
	color = "#713c35"
	decals = list(
		"upper_side_vent",
		"lower_side_vent"
	)
	extra_decals = list(
		"stripe_vertical_right_partial" = "#a4895d",
		"stripe_vertical_left_partial" = "#a4895d",
		"eng" = "#a4895d"
	)

/singleton/closet_appearance/secure_closet/engineering/electrical
	decals = list(
		"lower_vent"
	)
	extra_decals = list(
		"electric" = COLOR_BEASTY_BROWN,
		"vertical_stripe_simple" = COLOR_BEASTY_BROWN
	)

/singleton/closet_appearance/secure_closet/engineering/atmos
	color = "#663e38"
	extra_decals = list(
		"stripe_vertical_right_partial" = "#819193",
		"stripe_vertical_mid_partial" = "#819193",
		"atmos" = "#819193"
	)

/singleton/closet_appearance/secure_closet/engineering/welding
	decals = list(
		"lower_vent"
	)
	extra_decals = list(
		"fire" = COLOR_BEASTY_BROWN,
		"vertical_stripe_simple" = COLOR_BEASTY_BROWN
	)

/singleton/closet_appearance/secure_closet/engineering/tools
	can_lock = FALSE
	decals = list(
		"lower_vent"
	)
	extra_decals = list(
		"tool" = COLOR_BEASTY_BROWN,
		"vertical_stripe_simple" = COLOR_BEASTY_BROWN
	)

/singleton/closet_appearance/secure_closet/engineering/tools/radiation
	extra_decals = list(
		"l2" = COLOR_BEASTY_BROWN,
		"rads" = COLOR_BEASTY_BROWN
	)

/singleton/closet_appearance/secure_closet/engineering/ce
	color = COLOR_OFF_WHITE
	extra_decals = list(
		"stripe_vertical_right_partial" = COLOR_CLOSET_GOLD,
		"stripe_vertical_mid_partial" = COLOR_CLOSET_GOLD,
		"eng_narrow" = COLOR_CLOSET_GOLD
	)

/singleton/closet_appearance/secure_closet/mining
	color = "#957449"
	decals = list(
		"upper_side_vent",
		"lower_side_vent"
	)
	extra_decals = list(
		"stripe_vertical_mid_partial" = "#483b2e",
		"stripe_vertical_left_partial" = "#483b2e",
		"mining" = "#483b2e"
	)

/singleton/closet_appearance/secure_closet/mining/sec
	decals = list(
		"stripe_vertical_mid_partial" = COLOR_NT_RED,
		"stripe_vertical_left_partial" = COLOR_NT_RED,
		"mining" = COLOR_NT_RED
	)

/singleton/closet_appearance/secure_closet/command
	color = "#493339"
	decals = list(
		"lower_holes",
		"upper_holes"
	)
	extra_decals = list(
		"stripe_vertical_left_partial" = "#b09562",
		"stripe_vertical_right_partial" = "#b09562",
		"captain" = "#b09562"
	)

/singleton/closet_appearance/secure_closet/command/hop
	color = COLOR_PALE_BLUE_GRAY
	extra_decals = list(
		"stripe_vertical_mid_partial" = COLOR_CLOSET_GOLD,
		"hop" = COLOR_CLOSET_GOLD
	)

/singleton/closet_appearance/secure_closet/cmo
	color = COLOR_BABY_BLUE
	decals = list(
		"upper_side_vent",
		"lower_side_vent"
	)
	extra_decals = list(
		"medcircle" = COLOR_CLOSET_GOLD,
		"stripe_vertical_right_partial" = COLOR_CLOSET_GOLD,
		"stripe_vertical_mid_partial" = COLOR_CLOSET_GOLD
	)

/singleton/closet_appearance/secure_closet/medical
	color = "#c0b59d"
	decals = null
	extra_decals = list(
		"circle" = "#874f48",
		"stripes_horizontal" = "#874f48"
	)

/singleton/closet_appearance/secure_closet/medical/virology
	decals = list(
		"upper_side_vent",
		"lower_side_vent"
	)
	extra_decals = list(
		"stripe_vertical_right_partial" = COLOR_BOTTLE_GREEN,
		"stripe_vertical_mid_partial" = COLOR_BOTTLE_GREEN,
		"viro" = COLOR_BOTTLE_GREEN
	)

/singleton/closet_appearance/secure_closet/medical/alt
	extra_decals = list(
		"medcircle" =COLOR_BLUE_GRAY,
		"stripe_vertical_right_partial" = COLOR_BLUE_GRAY,
		"stripe_vertical_mid_partial" = COLOR_BLUE_GRAY
	)

/singleton/closet_appearance/secure_closet/cargo
	color = "#776753"
	decals = list(
		"upper_side_vent",
		"lower_side_vent"
	)
	extra_decals = list(
		"cargo" = "#473c32",
		"stripe_vertical_left_partial" = "#473c32",
		"stripe_vertical_mid_partial" = "#473c32"
	)

/singleton/closet_appearance/secure_closet/cargo/qm
	extra_decals = list(
		"cargo" = COLOR_BEASTY_BROWN,
		"stripe_vertical_left_partial" = COLOR_BEASTY_BROWN,
		"stripe_vertical_mid_partial" = COLOR_BEASTY_BROWN
	)

/singleton/closet_appearance/secure_closet/security
	color = "#494342"
	decals = list(
		"lower_holes"
	)
	extra_decals = list(
		"stripe_vertical_mid_full" = "#9d8358",
		"security" = "#9d8358"
	)

/singleton/closet_appearance/secure_closet/security/warden
	extra_decals = list(
		"stripe_vertical_left_full" = COLOR_WARM_YELLOW,
		"stripe_vertical_right_full" = COLOR_WARM_YELLOW,
		"security" = COLOR_WARM_YELLOW
	)

/singleton/closet_appearance/secure_closet/security/hos
	extra_decals = list(
		"stripe_vertical_left_full" =  COLOR_WARM_YELLOW,
		"stripe_vertical_right_full" = COLOR_WARM_YELLOW,
		"stripe_vertical_mid_full" =  COLOR_CLOSET_GOLD,
		"security" = COLOR_CLOSET_GOLD
	)

/singleton/closet_appearance/bomb
	color = COLOR_DARK_GREEN_GRAY
	decals = list(
		"l4" = COLOR_OFF_WHITE
	)
	extra_decals = list(
		"lower_half_solid" = COLOR_GREEN_GRAY
	)

/singleton/closet_appearance/bomb/security
	extra_decals = list(
		"lower_half_solid" = COLOR_WARM_YELLOW
	)

/singleton/closet_appearance/oxygen
	color = COLOR_LIGHT_CYAN
	decals = list(
		"lower_vent"
	)
	extra_decals = list(
		"oxy" = COLOR_OFF_WHITE
	)

/singleton/closet_appearance/oxygen/fire
	color = "#852422"
	extra_decals = list(
		"scrawl_low" = COLOR_OFF_WHITE,
		"extinguisher" = COLOR_OFF_WHITE,
		"vertical_stripe_simple" = COLOR_OFF_WHITE,
	)

/singleton/closet_appearance/alien
	color = COLOR_PURPLE

/singleton/closet_appearance/secure_closet/expedition
	color = COLOR_BLUE_GRAY
	decals = list(
		"lower_side_vent"
	)
	extra_decals = list(
		"stripe_vertical_mid_full" = COLOR_PURPLE,
		"security" = COLOR_PURPLE
	)

/singleton/closet_appearance/secure_closet/expedition/pathfinder
	extra_decals = list(
		"stripe_vertical_left_full" = COLOR_PURPLE,
		"stripe_vertical_mid_full" = COLOR_CLOSET_GOLD,
		"stripe_vertical_right_full" = COLOR_PURPLE,
		"security" = COLOR_CLOSET_GOLD
	)

/singleton/closet_appearance/secure_closet/expedition/science
	extra_decals = list(
		"stripe_vertical_mid_full" = COLOR_PURPLE,
		"research" = COLOR_PURPLE
	)

/singleton/closet_appearance/secure_closet/rd
	color = "#5c505b"
	decals = list(
		"lower_holes"
	)
	extra_decals = list(
		"stripe_vertical_mid_full" = "#75616b",
		"stripe_vertical_left_full" = "#75616b",
		"stripe_vertical_right_full" = "#75616b",
		"research" = "#a38a62"
	)

/singleton/closet_appearance/secure_closet/corporate
	color = COLOR_GREEN_GRAY
	decals = list(
		"lower_holes"
	)
	extra_decals = list(
		"stripe_vertical_mid_full" = COLOR_GRAY80,
		"research" = COLOR_OFF_WHITE
	)

/singleton/closet_appearance/secure_closet/hydroponics
	color = COLOR_GREEN_GRAY
	decals = list(
		"lower_side_vent",
		"upper_side_vent"
	)
	extra_decals = list(
		"stripe_vertical_right_partial" = COLOR_DARK_GREEN_GRAY,
		"stripe_vertical_mid_partial" = COLOR_DARK_GREEN_GRAY,
		"hydro" = COLOR_DARK_GREEN_GRAY
	)

/singleton/closet_appearance/secure_closet/chaplain
	decals = list(
		"lower_side_vent",
		"upper_side_vent"
	)
	extra_decals = list(
		"stripe_vertical_right_full" = COLOR_GRAY20,
		"stripe_vertical_mid_full" = COLOR_GRAY20
	)

/singleton/closet_appearance/secure_closet/sol
	color = COLOR_BABY_BLUE
	decals = list(
		"lower_side_vent"
	)
	extra_decals = list(
		"stripe_vertical_mid_full" = COLOR_BOTTLE_GREEN,
		"security" = COLOR_BOTTLE_GREEN
	)

/singleton/closet_appearance/secure_closet/sol/two
	extra_decals = list(
		"stripe_vertical_left_full" = COLOR_BOTTLE_GREEN,
		"stripe_vertical_right_full" = COLOR_BOTTLE_GREEN,
		"security" = COLOR_BOTTLE_GREEN
	)

/singleton/closet_appearance/secure_closet/sol/two/dark
	color = COLOR_DARK_BLUE_GRAY

// Crates.
/singleton/closet_appearance/crate
	decals = null
	extra_decals = null
	base_icon =  'icons/obj/closets/bases/crate.dmi'
	decal_icon = 'icons/obj/closets/decals/crate.dmi'
	color = "#534936"

/singleton/closet_appearance/crate/plastic
	color = "#9e9073"

/singleton/closet_appearance/crate/oxygen
	color = "#436379"
	decals = list(
		"crate_stripes" = COLOR_OFF_WHITE,
		"crate_oxy" = COLOR_OFF_WHITE
	)

/singleton/closet_appearance/crate/medical
	color = "#a59878"
	decals = list(
		"crate_stripe" = "#912827",
		"crate_cross" = COLOR_OFF_WHITE
	)

/singleton/closet_appearance/crate/medical/trauma
	decals = list(
		"crate_stripe" = COLOR_NT_RED,
		"crate_cross" = COLOR_OFF_WHITE
	)

/singleton/closet_appearance/crate/medical/oxygen
	decals = list(
		"crate_stripe" = COLOR_BABY_BLUE,
		"crate_cross" = COLOR_OFF_WHITE
	)

/singleton/closet_appearance/crate/medical/toxins
	decals = list(
		"crate_stripe" = COLOR_GREEN_GRAY,
		"crate_cross" = COLOR_OFF_WHITE
	)

/singleton/closet_appearance/crate/hydroponics
	color = "#514d40"
	decals = null

/singleton/closet_appearance/crate/radiation
	color = "#66522e"
	extra_decals = list(
		"crate_radiation_left" = "#d0982f",
		"crate_radiation_right" = "#d0982f",
		"lid_stripes" = "#d0982f"
	)

/singleton/closet_appearance/crate/freezer
	color = "#6c858a"

/singleton/closet_appearance/crate/secure
	color = "#393537"
	can_lock = TRUE

/singleton/closet_appearance/crate/secure/hazard
	color = COLOR_NT_RED
	decals = list(
		"crate_bracing"
	)
	extra_decals = list(
		"crate_stripe_left" = COLOR_OFF_WHITE,
		"crate_stripe_right" = COLOR_OFF_WHITE,
		"toxin" = COLOR_OFF_WHITE
	)

/singleton/closet_appearance/crate/secure/weapon
	color = COLOR_GREEN_GRAY
	decals = list(
		"crate_bracing"
	)
	extra_decals = list(
		"crate_stripe_left" = COLOR_OFF_WHITE,
		"crate_stripe_right" = COLOR_OFF_WHITE,
		"hazard" = COLOR_OFF_WHITE
	)

/singleton/closet_appearance/crate/secure/hydroponics
	extra_decals = list(
		"crate_stripe_left" = COLOR_GREEN_GRAY,
		"crate_stripe_right" = COLOR_GREEN_GRAY
	)

/singleton/closet_appearance/crate/secure/shuttle
	extra_decals = list(
		"crate_stripe_left" = COLOR_YELLOW_GRAY,
		"crate_stripe_right" = COLOR_YELLOW_GRAY
	)

// Large crates.
/singleton/closet_appearance/large_crate
	base_icon =  'icons/obj/closets/bases/large_crate.dmi'
	decal_icon = 'icons/obj/closets/decals/large_crate.dmi'
	decals = null
	extra_decals = null

/singleton/closet_appearance/large_crate/critter
	decals = list(
		"airholes"
	)
	extra_decals = list(
		"oxy" = COLOR_WHITE
	)

/singleton/closet_appearance/large_crate/hydroponics
	extra_decals = list(
		"stripes" = COLOR_GREEN_GRAY,
		"text" = COLOR_GREEN_GRAY
	)

/singleton/closet_appearance/large_crate/secure
	can_lock = TRUE

/singleton/closet_appearance/large_crate/secure/hazard
	color = COLOR_NT_RED
	decals = list(
		"crate_bracing"
	 )
	extra_decals = list(
		"marking" = COLOR_OFF_WHITE,
		"text_upper" = COLOR_OFF_WHITE
	)

// Cabinets.
/singleton/closet_appearance/cabinet
	base_icon =  'icons/obj/closets/bases/cabinet.dmi'
	decal_icon = null
	color = "#51301d"
	decals = null
	extra_decals = null

/singleton/closet_appearance/cabinet/secure
	can_lock = TRUE

// Wall lockers.
/singleton/closet_appearance/wall
	base_icon =  'icons/obj/closets/bases/wall.dmi'
	decal_icon = 'icons/obj/closets/decals/wall.dmi'
	decals = list(
		"vent"
	)
	extra_decals = null

/singleton/closet_appearance/wall/emergency
	decals = null
	extra_decals = list(
		"glass" = COLOR_WHITE
	)

/singleton/closet_appearance/wall/medical
	decals = null
	color = "#b5a888"
	extra_decals = list(
		"stripe_outer" = "#8b2d27",
		"stripe_inner" = COLOR_OFF_WHITE,
		"cross" = "#8b2d27"
	)

/singleton/closet_appearance/wall/shipping
	color = "#805b2e"
	decals = null
	extra_decals = list(
		"stripes" = "#332a26",
		"glass" = COLOR_WHITE
	)

/singleton/closet_appearance/wall/hydrant
	color = "#47423c"
	decals = null
	extra_decals = list(
		"stripes" = "#b59152",
		"glass" = COLOR_WHITE
	)

// Carts
/singleton/closet_appearance/cart
	color = COLOR_GRAY20
	base_icon =  'icons/obj/closets/bases/cart.dmi'
	decal_icon = 'icons/obj/closets/decals/cart.dmi'
	decals = null
	extra_decals = null

/singleton/closet_appearance/cart/trash
	color = COLOR_BOTTLE_GREEN

/singleton/closet_appearance/cart/biohazard
	can_lock = TRUE
	decals = list(
		"biohazard" = COLOR_GRAY80
	)

/singleton/closet_appearance/cart/biohazard/alt
	color = COLOR_SURGERY_BLUE
	decals = list(
		"biohazard" = COLOR_RED_GRAY
	)
