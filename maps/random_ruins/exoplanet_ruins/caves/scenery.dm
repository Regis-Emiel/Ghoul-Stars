/obj/structure/mine_support
	name = "pit prop"
	desc = "A timber post with a pair of knee braces and an iron shoe."
	icon = 'icons/map_project/port/mountain_mine.dmi'
	icon_state = "pit_set"
	anchored = TRUE
	density = TRUE

/obj/structure/mine_support/buckled
	name = "buckled pit prop"
	desc = "The post has bowed under the weight of the roof."
	icon_state = "pit_buckled"

/obj/structure/mine_support/snapped
	name = "splintered pit prop"
	desc = "One brace still holds the cap against the rock."
	icon_state = "pit_snapped"

/obj/structure/pit_fixture
	name = "pit lamp"
	desc = "An oil lamp in a wire cage."
	icon = 'icons/map_project/port/mountain_mine.dmi'
	icon_state = "pit_lamp"
	anchored = TRUE
	density = FALSE
	layer = ABOVE_HUMAN_LAYER
	light_range = 4
	light_power = 0.65
	light_color = "#FFDB94"

/obj/structure/pit_fixture/broken
	name = "broken pit lamp"
	desc = "The glass is gone."
	icon_state = "pit_cage"
	light_range = 0

/obj/structure/sign/double/pit
	name = "Imperial claim marker"
	desc = "Two crossed picks above the words 'Lower Gallery'."
	icon = 'icons/map_project/port/mountain_mine.dmi'
	icon_state = "pit_claim"

/obj/structure/sign/double/pit/warning
	name = "subsidence warning"
	desc = "Danger of collapse. No haulage beyond this point."
	icon_state = "pit_danger"

/obj/structure/sign/double/pit/votive
	name = "miners' votive"
	desc = "A brass skull on red enamel. The prayer beneath it asks the Emperor for a safe ascent."
	icon_state = "pit_vigil"

/obj/decal/pit
	name = "narrow gauge track"
	icon = 'icons/map_project/port/mountain_mine.dmi'
	icon_state = "pit_straight"
	anchored = TRUE
	mouse_opacity = 0

/obj/decal/pit/vertical
	icon_state = "pit_rise"

/obj/decal/pit/southwest
	icon_state = "pit_bend"

/obj/decal/pit/southeast
	icon_state = "pit_return"

/obj/decal/pit/turnout
	icon_state = "pit_points"

/obj/decal/pit/stop
	name = "buffer stop"
	icon_state = "pit_stop"

/obj/decal/pit/stop/west
	icon_state = "pit_head"

/obj/decal/pit/wreck
	name = "derailed minecart"
	icon_state = "pit_wreck"

/obj/decal/pit/ore
	name = "heap of ore"
	icon_state = "pit_ore"

/obj/decal/pit/tailings
	name = "tailings"
	icon_state = "pit_tailings"

/obj/decal/pit/spalls
	name = "rock chips"
	icon_state = "pit_spalls"

/obj/decal/pit/cables
	name = "severed cables"
	icon_state = "pit_torn"

/obj/decal/pit/rust
	name = "corrosion"
	icon_state = "pit_etch"

/obj/decal/pit/residue
	name = "chemical residue"
	icon_state = "pit_seep"

/obj/decal/pit/gear
	name = "cracked helmet and respirator"
	icon_state = "pit_hood"

/obj/decal/pit/fungi
	name = "cave mushrooms"
	icon_state = "pit_caps"

/obj/decal/pit/fungi/shelf
	name = "shelf fungus"
	icon_state = "pit_bracket"

/obj/decal/pit/nest
	name = "nesting debris"
	icon_state = "pit_litter"
