/obj/random/loot/seolite
	abstract_type = /obj/random/loot/seolite
	icon_state = "lootdrop"

/obj/random/loot/seolite/medical
	name = "Seolite clinic supplies"
	spawn_nothing_percentage = 25

/obj/random/loot/seolite/medical/spawn_choices()
	return list(
		/obj/item/stack/medical/bruise_pack = 16,
		/obj/item/stack/medical/ointment = 12,
		/obj/item/stack/medical/splint = 8,
		/obj/item/stack/medical/advanced/bruise_pack = 10,
		/obj/item/stack/medical/advanced/ointment = 10,
		/obj/item/reagent_containers/hypospray/autoinjector/inaprovaline = 10,
		/obj/item/reagent_containers/hypospray/autoinjector/coagulant = 8,
		/obj/item/reagent_containers/hypospray/autoinjector/seolite = 6,
		/obj/item/storage/med_pouch/trauma = 8,
		/obj/item/storage/med_pouch/burn = 6,
		/obj/item/storage/med_pouch/toxin = 6
	)

/obj/random/loot/seolite/equipment
	name = "Seolite medical equipment"

/obj/random/loot/seolite/equipment/spawn_choices()
	return list(
		/obj/item/storage/backpack/dufflebag/med/seolite = 12,
		/obj/item/reagent_containers/hypospray/autoinjector/seolite = 18,
		/obj/item/scalpel/laser/seolite = 10,
		/obj/item/device/scanner/health = 12,
		/obj/item/storage/box/autoinjectors = 12,
		/obj/item/storage/box/syringes = 10,
		/obj/item/gun/launcher/syringe = 6,
		/obj/item/hemostat = 10,
		/obj/item/retractor = 10
	)

/obj/random/loot/seolite/laboratory
	name = "Seolite laboratory supplies"

/obj/random/loot/seolite/laboratory/spawn_choices()
	return list(
		/obj/item/reagent_containers/glass/bottle/seolite_radium = 15,
		/obj/item/reagent_containers/glass/bottle/seolite_spice = 10,
		/obj/item/reagent_containers/glass/bottle/chloralhydrate = 10,
		/obj/item/reagent_containers/glass/bottle/ammonia = 15,
		/obj/item/reagent_containers/glass/bottle/antitoxin = 10,
		/obj/item/reagent_containers/glass/beaker/cryoxadone = 20,
		/obj/item/reagent_containers/glass/beaker/large = 10,
		/obj/item/storage/box/beakers = 10
	)

/obj/random/loot/seolite/specimen
	name = "Seolite tissue and research samples"

/obj/random/loot/seolite/specimen/spawn_choices()
	return list(
		/obj/item/rnd/biospacesample1 = 30,
		/obj/item/rnd/biospacesample2 = 15,
		/obj/item/rnd/biospacesample3 = 5,
		/obj/item/rnd/biospace5 = 25,
		/obj/item/rnd/power3 = 15,
		/obj/item/rnd/illegal5 = 10
	)

/obj/random/loot/seolite/salvage
	name = "Seolite technical salvage"

/obj/random/loot/seolite/salvage/spawn_choices()
	return list(
		/obj/item/stock_parts/scanning_module/adv = 15,
		/obj/item/stock_parts/scanning_module/phasic = 5,
		/obj/item/stock_parts/capacitor/adv = 15,
		/obj/item/stock_parts/micro_laser/high = 15,
		/obj/item/cell/high = 10,
		/obj/item/screwdriver/crystal = 10,
		/obj/item/wirecutters/crystal = 10,
		/obj/item/rnd/power3 = 12,
		/obj/item/rnd/power5 = 8
	)

/obj/random/loot/seolite/study
	name = "Seolite physician's research"

// One roll in the concealed study. Only this clinic pool can yield an STC fragment.
/obj/random/loot/seolite/study/spawn_choices()
	return list(
		/obj/item/rnd/illegal5 = 30,
		/obj/item/rnd/biospace8 = 25,
		/obj/item/rnd/biospacesample3 = 15,
		/obj/item/rnd/power5 = 15,
		/obj/item/rnd/biospace10 = 5,
		/obj/item/rnd/power10 = 5,
		/obj/item/rnd/illegal10 = 5
	)

/obj/random/loot/seolite/expedition
	name = "Abandoned Imperial expedition gear"

/obj/random/loot/seolite/expedition/spawn_choices()
	return list(
		/obj/item/exploration_loot/imperial_book = 15,
		/obj/item/device/flashlight/flare = 15,
		/obj/item/device/flashlight/maglight = 10,
		/obj/item/device/binoculars = 5,
		/obj/item/material/knife/combat = 10,
		/obj/item/flame/lighter/zippo = 10,
		/obj/item/storage/box/survival = 5,
		/obj/item/storage/med_pouch/trauma = 10,
		/obj/item/reagent_containers/food/snacks/soylentgreen = 10,
		/obj/item/reagent_containers/food/drinks/cans/tonic = 10
	)

/obj/random/loot/seolite/tools
	name = "Abandoned Imperial tools"

/obj/random/loot/seolite/tools/spawn_choices()
	return list(
		/obj/item/device/holyoils = 20,
		/obj/item/device/autochisel = 15,
		/obj/item/pickaxe/hammer = 15,
		/obj/item/crowbar = 20,
		/obj/item/storage/belt/utility/atmostech = 5,
		/obj/item/wrench = 15,
		/obj/item/wirecutters = 10
	)

/obj/item/reagent_containers/glass/bottle/seolite_radium
	name = "Seolite radium bottle"
	icon_state = "bottle-4"

/obj/item/reagent_containers/glass/bottle/seolite_radium/New()
	..()
	reagents.add_reagent(/datum/reagent/radium, rand(15, 30))

/obj/item/reagent_containers/glass/bottle/seolite_spice
	name = "Seolite spice bottle"
	icon_state = "bottle-3"

/obj/item/reagent_containers/glass/bottle/seolite_spice/New()
	..()
	reagents.add_reagent(/datum/reagent/drugs/spicemelange, 10)

/obj/random/loot/seolite/tavern
	name = "Safre Tavern supplies"
	spawn_nothing_percentage = 20

/obj/random/loot/seolite/tavern/spawn_choices()
	return list(
		/obj/item/reagent_containers/food/drinks/bottle/small/ale/safre = 25,
		/obj/item/reagent_containers/food/drinks/bottle/pwine/safre = 10,
		/obj/item/reagent_containers/food/snacks/safre = 15,
		/obj/item/exploration_loot/crossroads/bowl = 15,
		/obj/item/exploration_loot/crossroads/plate = 15,
		/obj/item/dice/safre = 10,
		/obj/item/flame/lighter/zippo = 10
	)

/obj/random/loot/seolite/residential
	name = "Crossroads household belongings"
	spawn_nothing_percentage = 20

/obj/random/loot/seolite/residential/spawn_choices()
	return list(
		/obj/item/exploration_loot/crossroads = 15,
		/obj/item/exploration_loot/crossroads/linen = 25,
		/obj/item/exploration_loot/crossroads/jar = 20,
		/obj/item/exploration_loot/crossroads/lamp = 15,
		/obj/item/exploration_loot/cloth_roll = 10,
		/obj/item/reagent_containers/pill/tramadol = 10,
		/obj/item/exploration_loot/shiny_gem/seolite = 5
	)

/obj/random/loot/seolite/commercial
	name = "Crossroads trade goods"
	spawn_nothing_percentage = 15

/obj/random/loot/seolite/commercial/spawn_choices()
	return list(
		/obj/item/exploration_loot/crossroads/dyes = 20,
		/obj/item/exploration_loot/crossroads/balance = 10,
		/obj/item/exploration_loot/crossroads/jar = 20,
		/obj/item/exploration_loot/cloth_roll = 20,
		/obj/item/exploration_loot/spicecase = 5,
		/obj/item/wrench/crystal = 10,
		/obj/item/wirecutters/crystal = 10,
		/obj/item/exploration_loot/shiny_gem/seolite = 5
	)

/obj/random/loot/seolite/barricades
	name = "Crossroads barricade supplies"
	spawn_nothing_percentage = 20

/obj/random/loot/seolite/barricades/spawn_choices()
	return list(
		/obj/item/storage/med_pouch/trauma = 25,
		/obj/item/device/flashlight/flare = 20,
		/obj/item/ammo_magazine/shotholder = 15,
		/obj/item/grenade/smokebomb = 15,
		/obj/item/stack/barbwire = 15,
		/obj/item/device/binoculars = 10
	)

/obj/random/loot/seolite/haulage
	name = "Seolite ore haulage supplies"

/obj/random/loot/seolite/haulage/spawn_choices()
	return list(
		/obj/item/storage/ore = 25,
		/obj/item/device/flashlight/lantern = 20,
		/obj/item/pickaxe/hammer = 15,
		/obj/item/crowbar = 15,
		/obj/item/cell/high = 15,
		/obj/item/pickaxe/drill = 10
	)

/obj/random/loot/seolite/west_tunnel
	name = "Seolite west tunnel finds"
	spawn_nothing_percentage = 15

/obj/random/loot/seolite/west_tunnel/spawn_choices()
	return list(
		/obj/item/stack/material/silver = 25,
		/obj/item/device/core_sampler = 20,
		/obj/item/pickaxe/xeno/three_pick = 15,
		/obj/item/device/depth_scanner = 15,
		/obj/item/exploration_loot/shiny_gem/seolite = 15,
		/obj/item/stack/material/gold = 10
	)

/obj/random/loot/seolite/drill_site
	name = "Seolite drill site equipment"

/obj/random/loot/seolite/drill_site/spawn_choices()
	return list(
		/obj/item/cell/high = 25,
		/obj/item/stock_parts/micro_laser/high = 20,
		/obj/item/stock_parts/capacitor/adv = 20,
		/obj/item/wrench/crystal = 15,
		/obj/item/pickaxe/drill = 15,
		/obj/item/gun/energy/plasmacutter/seolite = 5
	)

/obj/random/loot/seolite/guard_post
	name = "Seolite mine guard post stores"

/obj/random/loot/seolite/guard_post/spawn_choices()
	return list(
		/obj/item/grenade/flashbang = 25,
		/obj/item/grenade/smokebomb = 20,
		/obj/item/stock_parts/scanning_module/adv = 15,
		/obj/item/storage/box/ammo/stunshells = 15,
		/obj/item/material/knife/combat = 15,
		/obj/item/grenade/frag = 10
	)

/obj/random/loot/seolite/checkpoint
	name = "Seolite checkpoint supplies"
	spawn_nothing_percentage = 25

/obj/random/loot/seolite/checkpoint/spawn_choices()
	return list(
		/obj/item/cell/high/seolite = 25,
		/obj/item/handcuffs/seolite = 20,
		/obj/item/device/flashlight/maglight/seolite = 15,
		/obj/item/grenade/smokebomb/seolite = 15,
		/obj/item/stock_parts/scanning_module/adv/seolite = 15,
		/obj/item/exploration_loot/shiny_gem/seolite = 10
	)

/obj/random/loot/seolite/barracks
	name = "Seolite barracks supplies"
	spawn_nothing_percentage = 20

/obj/random/loot/seolite/barracks/spawn_choices()
	return list(
		/obj/item/reagent_containers/food/snacks/safre = 20,
		/obj/item/stack/medical/bruise_pack = 20,
		/obj/item/exploration_loot/shiny_gem/seolite = 15,
		/obj/item/material/knife/utility/seolite = 15,
		/obj/item/cell/high/seolite = 15,
		/obj/item/exploration_loot/imperial_book = 10,
		/obj/item/exploration_loot/crossroads/balance = 5
	)

/obj/random/loot/seolite/watch
	name = "Seolite watch supplies"

/obj/random/loot/seolite/watch/spawn_choices()
	return list(
		/obj/item/clothing/glasses/scanners/seolite = 25,
		/obj/item/grenade/flashbang/seolite = 20,
		/obj/item/storage/med_pouch/trauma/seolite = 20,
		/obj/item/storage/box/ammo/stunshells/seolite = 15,
		/obj/item/material/knife/combat/seolite = 10,
		/obj/item/clothing/head/helmet/pilgrimhelm/xenos = 10
	)

/obj/random/loot/seolite/kitchen
	name = "Seolite kitchen supplies"

/obj/random/loot/seolite/kitchen/spawn_choices()
	return list(
		/obj/item/reagent_containers/food/snacks/safre = 30,
		/obj/item/reagent_containers/food/snacks/meat/human/seolite/unknown = 20,
		/obj/item/reagent_containers/food/drinks/bottle/small/ale/safre = 20,
		/obj/item/material/kitchen/rollingpin = 15,
		/obj/item/stack/medical/ointment/seolite = 10,
		/obj/item/exploration_loot/spicecase = 5
	)

/obj/random/loot/seolite/armoury_research
	name = "Seolite armoury research supplies"

/obj/random/loot/seolite/armoury_research/spawn_choices()
	return list(
		/obj/item/rnd/combat5 = 30,
		/obj/item/rnd/power5 = 25,
		/obj/item/rnd/eng5 = 20,
		/obj/item/stock_parts/scanning_module/adv/seolite = 15,
		/obj/item/rnd/combat10 = 10
	)

/obj/random/loot/seolite/armoury
	name = "Seolite armoury supplies"

/obj/random/loot/seolite/armoury/spawn_choices()
	return list(
		/obj/item/cell/high/seolite = 20,
		/obj/item/shield/riot/seolite = 15,
		/obj/item/clothing/head/helmet/pilgrimhelm/xenos = 15,
		/obj/item/ammo_magazine/speedloader/revolver/ap/seolite = 15,
		/obj/item/storage/box/teargas/seolite = 10,
		/obj/item/material/knife/combat/seolite = 10,
		/obj/item/clothing/glasses/scanners/seolite = 10,
		/obj/item/gun/energy/plasmacutter/seolite = 5
	)

/obj/random/loot/seolite/decontamination
	name = "Groomlake decontamination supplies"
	spawn_nothing_percentage = 25

/obj/random/loot/seolite/decontamination/spawn_choices()
	return list(
		/obj/item/clothing/mask/breath/anesthetic/seolite = 35,
		/obj/item/stack/medical/ointment/seolite = 35,
		/obj/item/reagent_containers/hypospray/autoinjector/seolite = 30
	)

/obj/random/loot/seolite/lab_salvage
	name = "Groomlake laboratory salvage"
	spawn_nothing_percentage = 20

/obj/random/loot/seolite/lab_salvage/spawn_choices()
	return list(
		/obj/item/stock_parts/scanning_module/adv/seolite = 35,
		/obj/item/cell/high/seolite = 30,
		/obj/item/rnd/power3 = 20,
		/obj/item/rnd/biospacesample2 = 15
	)

/obj/random/loot/seolite/treatment
	name = "Groomlake specimen treatment"
	spawn_nothing_percentage = 30

/obj/random/loot/seolite/treatment/spawn_choices()
	return list(
		/obj/item/reagent_containers/syringe/drugs/seolite = 40,
		/obj/item/reagent_containers/hypospray/autoinjector/seolite = 30,
		/obj/item/reagent_containers/glass/bottle/seolite_spice = 15,
		/obj/item/scalpel/laser/seolite = 15
	)

/obj/random/loot/seolite/chemicals
	name = "Groomlake specimen chemicals"
	spawn_nothing_percentage = 15

/obj/random/loot/seolite/chemicals/spawn_choices()
	return list(
		/obj/item/reagent_containers/glass/bottle/ammonia = 35,
		/obj/item/reagent_containers/glass/bottle/seolite_acid = 30,
		/obj/item/reagent_containers/glass/bottle/seolite_lithium = 35
	)

/obj/random/loot/seolite/restraints
	name = "Groomlake specimen restraints"

/obj/random/loot/seolite/restraints/spawn_choices()
	return list(
		/obj/item/clothing/mask/muzzle/seolite = 40,
		/obj/item/clothing/glasses/blindfold/seolite = 40,
		/obj/item/handcuffs/seolite = 20
	)

/obj/random/loot/seolite/injector_rifle
	name = "Groomlake injector rifle"
	spawn_nothing_percentage = 75

/obj/random/loot/seolite/injector_rifle/spawn_choices()
	return list(
		/obj/item/gun/launcher/syringe/seolite = 1
	)

/obj/random/loot/seolite/lab_expedition
	name = "Groomlake laboratory expedition supplies"
	spawn_nothing_percentage = 20

/obj/random/loot/seolite/lab_expedition/spawn_choices()
	return list(
		/obj/item/storage/box/survival = 50,
		/obj/item/storage/med_pouch/trauma = 30,
		/obj/item/reagent_containers/food/snacks/soylentgreen = 20
	)

/obj/random/loot/seolite/observation
	name = "Groomlake observation equipment"
	spawn_nothing_percentage = 25

/obj/random/loot/seolite/observation/spawn_choices()
	return list(
		/obj/item/device/binoculars/seolite = 35,
		/obj/item/clothing/glasses/scanners/seolite = 25,
		/obj/item/storage/med_pouch/trauma/seolite = 25,
		/obj/item/stock_parts/scanning_module/adv/seolite = 15
	)

/obj/random/loot/seolite/vat_attendant
	name = "Groomlake vat attendant's equipment"

/obj/random/loot/seolite/vat_attendant/spawn_choices()
	return list(
		/obj/item/clothing/head/helmet/space/void/engineering/salvage/seolite = 15,
		/obj/item/clothing/suit/space/void/engineering/salvage/seolite = 10,
		/obj/item/clothing/mask/breath/anesthetic/seolite = 25,
		/obj/item/material/knife/utility/seolite = 25,
		/obj/item/device/flashlight/maglight/seolite = 25
	)

/obj/random/loot/seolite/vat_research
	name = "Groomlake vat research"
	spawn_nothing_percentage = 20

/obj/random/loot/seolite/vat_research/spawn_choices()
	return list(
		/obj/item/stock_parts/scanning_module/adv/seolite = 35,
		/obj/item/cell/high/seolite = 30,
		/obj/item/rnd/biospacesample1 = 25,
		/obj/item/rnd/biospacesample2 = 10
	)

/obj/random/loot/seolite/vat_sample
	name = "Groomlake vat specimen"
	spawn_nothing_percentage = 40

/obj/random/loot/seolite/vat_sample/spawn_choices()
	return list(
		/obj/item/rnd/biospacesample1 = 70,
		/obj/item/rnd/biospacesample2 = 25,
		/obj/item/rnd/biospacesample3 = 5
	)

/obj/random/loot/seolite/vat_marksman
	name = "Groomlake marksman's gear"

/obj/random/loot/seolite/vat_marksman/spawn_choices()
	return list(
		/obj/item/clothing/suit/armor/grim/cadian = 30,
		/obj/item/clothing/accessory/camo_cloak/ash = 45,
		/obj/item/storage/med_pouch/trauma/seolite = 25
	)

/obj/random/loot/seolite/theatre
	name = "Groomlake surgical supplies"

/obj/random/loot/seolite/theatre/spawn_choices()
	return list(
		/obj/item/scalpel/laser/seolite = 20,
		/obj/item/storage/med_pouch/trauma/seolite = 25,
		/obj/item/reagent_containers/hypospray/autoinjector/seolite = 35,
		/obj/item/stack/medical/ointment/seolite = 20
	)

/obj/random/loot/seolite/transfer
	name = "Groomlake transfer apparatus salvage"
	spawn_nothing_percentage = 20

/obj/random/loot/seolite/transfer/spawn_choices()
	return list(
		/obj/item/rnd/eng5 = 25,
		/obj/item/rnd/power5 = 20,
		/obj/item/cell/high/seolite = 25,
		/obj/item/stock_parts/scanning_module/adv/seolite = 30
	)

/obj/random/loot/seolite/private_research
	name = "Groomlake private research"

/obj/random/loot/seolite/private_research/spawn_choices()
	return list(
		/obj/item/rnd/illegal5 = 40,
		/obj/item/rnd/biospace8 = 25,
		/obj/item/rnd/biospacesample2 = 25,
		/obj/item/rnd/biospacesample3 = 10
	)

/obj/random/loot/seolite/quarters
	name = "Groomlake researcher's effects"
	spawn_nothing_percentage = 20

/obj/random/loot/seolite/quarters/spawn_choices()
	return list(
		/obj/item/exploration_loot/crossroads = 30,
		/obj/item/reagent_containers/food/drinks/bottle/pwine/safre = 20,
		/obj/item/clothing/glasses/scanners/seolite = 20,
		/obj/item/material/knife/utility/seolite = 30
	)

/obj/random/loot/seolite/sidearm
	name = "Groomlake researcher weapon"

/obj/random/loot/seolite/sidearm/spawn_choices()
	return list(
		/obj/item/gun/energy/plasma/pistol/xenos = 20,
		/obj/item/cell/high/seolite = 45,
		/obj/item/material/knife/combat/seolite = 35
	)

/obj/random/loot/seolite/mess
	name = "Groomlake laboratory mess stores"
	spawn_nothing_percentage = 20

/obj/random/loot/seolite/mess/spawn_choices()
	return list(
		/obj/item/reagent_containers/food/drinks/bottle/small/ale/safre = 30,
		/obj/item/reagent_containers/food/drinks/bottle/pwine/safre = 15,
		/obj/item/reagent_containers/food/snacks/safre = 35,
		/obj/item/reagent_containers/food/snacks/meat/human/seolite/unknown = 20
	)

/obj/random/loot/seolite/crucible_metals
	name = "Seolite Crucible metal samples"

/obj/random/loot/seolite/crucible_metals/spawn_choices()
	return list(
		/obj/item/stack/material/gold = 35,
		/obj/item/stack/material/silver = 45,
		/obj/item/stack/material/steel = 20
	)

/obj/random/loot/seolite/forge_salvage
	name = "Seolite Crucible press salvage"

/obj/random/loot/seolite/forge_salvage/spawn_choices()
	return list(
		/obj/item/stack/material/adamantium = 25,
		/obj/item/exploration_loot/shiny_gem/seolite = 30,
		/obj/item/rnd/power5 = 25,
		/obj/item/rnd/eng5 = 20
	)

/obj/random/loot/seolite/forge_tools
	name = "Seolite Crucible tools"

/obj/random/loot/seolite/forge_tools/spawn_choices()
	return list(
		/obj/item/wrench/crystal = 35,
		/obj/item/wirecutters/crystal = 30,
		/obj/item/screwdriver/crystal = 20,
		/obj/item/material/knife/utility/seolite = 15
	)

/obj/random/loot/seolite/vault_parts
	name = "Seolite Secure Storage components"

/obj/random/loot/seolite/vault_parts/spawn_choices()
	return list(
		/obj/item/cell/high/seolite = 35,
		/obj/item/stock_parts/scanning_module/adv/seolite = 35,
		/obj/item/rnd/power5 = 15,
		/obj/item/rnd/eng5 = 15
	)

/obj/random/loot/seolite/vault_medical
	name = "Seolite Secure Storage medical supplies"

/obj/random/loot/seolite/vault_medical/spawn_choices()
	return list(
		/obj/item/storage/med_pouch/trauma/seolite = 30,
		/obj/item/reagent_containers/hypospray/autoinjector/seolite = 30,
		/obj/item/stack/medical/ointment/seolite = 20,
		/obj/item/reagent_containers/hypospray/autoinjector/coagulant/seolite = 20
	)

/obj/random/loot/seolite/vault_provisions
	name = "Seolite Secure Storage provisions"

/obj/random/loot/seolite/vault_provisions/spawn_choices()
	return list(
		/obj/item/reagent_containers/food/snacks/safre = 50,
		/obj/item/reagent_containers/food/drinks/bottle/small/ale/safre = 35,
		/obj/item/reagent_containers/food/drinks/bottle/pwine/safre = 15
	)

/obj/random/loot/seolite/botany
	name = "Seolite specimen tools"

/obj/random/loot/seolite/botany/spawn_choices()
	return list(
		/obj/item/scalpel/laser/seolite = 15,
		/obj/item/material/knife/utility/seolite = 35,
		/obj/item/wirecutters/crystal = 25,
		/obj/item/reagent_containers/hypospray/autoinjector/seolite = 25
	)
