//random memo spawners

/obj/random/memo_scgr
	name = "random Administratum memo"
	desc = "This may spawn one of the ImperiumR Memos."
	icon = 'icons/obj/bureaucracy.dmi'
	icon_state = "docs_generic"
	spawn_nothing_percentage = 15

/obj/random/memo_scgr/spawn_choices()
	return subtypesof(/obj/item/paper/memo/scgr) + subtypesof(/obj/item/paper/memo/generic)

/obj/random/memo_command
	name = "random command memo"
	desc = "This may spawn one of the Command Memos."
	icon = 'icons/obj/bureaucracy.dmi'
	icon_state = "docs_generic"
	spawn_nothing_percentage = 15

/obj/random/memo_command/spawn_choices()
	return subtypesof(/obj/item/paper/memo/command) + subtypesof(/obj/item/paper/memo/generic)

/obj/random/memo_supply
	name = "random supply memo"
	desc = "This may spawn one of the Supply Memos."
	icon = 'icons/obj/bureaucracy.dmi'
	icon_state = "docs_generic"
	spawn_nothing_percentage = 15

/obj/random/memo_supply/spawn_choices()
	return subtypesof(/obj/item/paper/memo/supply) + subtypesof(/obj/item/paper/memo/generic)

/obj/random/memo_engineering
	name = "random engineering memo"
	desc = "This may spawn one of the Engineering Memos."
	icon = 'icons/obj/bureaucracy.dmi'
	icon_state = "docs_generic"
	spawn_nothing_percentage = 15

/obj/random/memo_engineering/spawn_choices()
	return subtypesof(/obj/item/paper/memo/engineering) + subtypesof(/obj/item/paper/memo/generic)

/obj/random/memo_medical
	name = "random medical memo"
	desc = "This may spawn one of the Medical Memos."
	icon = 'icons/obj/bureaucracy.dmi'
	icon_state = "docs_generic"
	spawn_nothing_percentage = 15

/obj/random/memo_medical/spawn_choices()
	return subtypesof(/obj/item/paper/memo/medical) + subtypesof(/obj/item/paper/memo/generic)

/obj/random/memo_exploration
	name = "random exploration memo"
	desc = "This may spawn one of the Exploration Memos."
	icon = 'icons/obj/bureaucracy.dmi'
	icon_state = "docs_generic"
	spawn_nothing_percentage = 15

/obj/random/memo_exploration/spawn_choices()
	return subtypesof(/obj/item/paper/memo/exploration) + subtypesof(/obj/item/paper/memo/generic)

/obj/random/memo_research
	name = "random research memo"
	desc = "This may spawn one of the Research Memos."
	icon = 'icons/obj/bureaucracy.dmi'
	icon_state = "docs_generic"
	spawn_nothing_percentage = 15

/obj/random/memo_research/spawn_choices()
	return subtypesof(/obj/item/paper/memo/research) + subtypesof(/obj/item/paper/memo/generic)

/obj/random/memo_corporate
	name = "random imperial memo"
	desc = "This may spawn one of the Corporate Memos."
	icon = 'icons/obj/bureaucracy.dmi'
	icon_state = "docs_generic"
	spawn_nothing_percentage = 15

/obj/random/memo_corporate/spawn_choices()
	return subtypesof(/obj/item/paper/memo/corporate) + subtypesof(/obj/item/paper/memo/generic)

/obj/random/memo_security
	name = "random security memo"
	desc = "This may spawn one of the Security Memos."
	icon = 'icons/obj/bureaucracy.dmi'
	icon_state = "docs_generic"
	spawn_nothing_percentage = 15

/obj/random/memo_security/spawn_choices()
	return subtypesof(/obj/item/paper/memo/security) + subtypesof(/obj/item/paper/memo/generic)



/obj/random_multi/single_item/memo_scgr
	name = "Multi Point - ImperiumR Memos"
	id = "ImperiumR Memos"
	item_path = /obj/random/memo_scgr

/obj/random_multi/single_item/memo_command
	name = "Multi Point - Command Memos"
	id = "Command Memos"
	item_path = /obj/random/memo_command

/obj/random_multi/single_item/memo_supply
	name = "Multi Point - Supply Memos"
	id = "Supply Memos"
	item_path = /obj/random/memo_supply

/obj/random_multi/single_item/memo_engineering
	name = "Multi Point - Engineering Memos"
	id = "Engineering Memos"
	item_path = /obj/random/memo_engineering

/obj/random_multi/single_item/memo_medical
	name = "Multi Point - Medical Memos"
	id = "Medical Memos"
	item_path = /obj/random/memo_medical

/obj/random_multi/single_item/memo_exploration
	name = "Multi Point - Exploration Memos"
	id = "Exploration Memos"
	item_path = /obj/random/memo_exploration

/obj/random_multi/single_item/memo_research
	name = "Multi Point - Research Memos"
	id = "Research Memos"
	item_path = /obj/random/memo_research

/obj/random_multi/single_item/memo_corporate
	name = "Multi Point - Corporate Memos"
	id = "Corporate Memos"
	item_path = /obj/random/memo_corporate

/obj/random_multi/single_item/memo_security
	name = "Multi Point - Security Memos"
	id = "Security Memos"
	item_path = /obj/random/memo_security



// base memo behavior

/obj/item/paper/memo
	name = "base memo"
	icon_state = "docs_part"
	readable = FALSE
	is_memo = TRUE

/obj/item/paper/memo/Initialize()
	. = ..()
	if (type == /obj/item/paper/memo)
		. = INITIALIZE_HINT_QDEL
		crash_with("base [type] instantiated erroneously")

/obj/item/paper/memo/set_content(text, title, parse_pencode)
	return

/obj/item/paper/memo/examine(mob/user, distance)
	. = ..()
	if (distance < 2)
		to_chat(user, SPAN_NOTICE(info))



// generic memos

/obj/item/paper/memo/generic/notoffical
	name = "standing orders"
	info = {"Orders require the seal of the House or the signature of the officer who gave them."}

/obj/item/paper/memo/generic/sexplorer
	name = "landing party abbreviations"
	info = {"The muster clerk has asked for the names of the officers in charge of each landing party. The crews are listed under their shuttles by callsign."}

/obj/item/paper/memo/generic/sublt
	name = "Guard rank abbreviations"
	info = {"Give the full name, rank and regiment of each man buried ashore. Send a copy to his commanding officer."}


// scgr memos

/obj/item/paper/memo/scgr/skrelljokes
	name = "internal conversation record"
	info = {"A transcript of a private audience with a Water Caste envoy. The interpreter has left a gap in the passage concerning mineral rights."}

/obj/item/paper/memo/scgr/spicypolitics
	name = "internal conversation record"
	info = {"Two factors of the House discuss the price of grain in a newly settled Tau port. One would gladly sell to the xenos. The other wants to know what the settlers will pay in a month."}

/obj/item/paper/memo/scgr/deskfires
	name = "important notice"
	info = {"The petition office will remain closed until the fire damage has been assessed. Enquiries about outstanding petitions should go to the senior clerk."}

/obj/item/paper/memo/scgr/boringreports
	name = "frontier news digest"
	info = {"The frontier dispatches are three weeks overdue. The last packet arrived aboard a grain transport."}

/obj/item/paper/memo/scgr/documentdamage
	name = "important notice"
	info = {"The Seneschal requests the names of those attending the audience and the languages spoken by each."}

/obj/item/paper/memo/scgr/documentdisposal
	name = "proper document disposal"
	info = {"Burn confidential papers under supervision. Fragments of the household accounts have turned up in the packing material from the hold."}

/obj/item/paper/memo/scgr/yourjob
	name = "instructions to household representatives"
	info = {"Instructions for a representative of the House. Hear the petition in full before naming a price. Refer any question of territorial rights to the bearer of the Warrant."}

/obj/item/paper/memo/scgr/perdiemdeny
	name = "per diem denials"
	info = {"The meal allowance excludes meals taken at the Rogue Trader's table."}

/obj/item/paper/memo/scgr/execution
	name = "formal complaint"
	info = {"A naval officer protests the execution of one of his lieutenants aboard a private vessel. His last two letters on the matter are enclosed, both unopened."}

/obj/item/paper/memo/scgr/floritstatement
	name = "statement for the port authorities"
	info = {"A statement prepared for the next port of call. It gives the Navy every assurance of the House's good faith and makes no mention of the lieutenant."}

/obj/item/paper/memo/scgr/senateminutes
	name = "minutes of a jurisdiction hearing"
	info = {"Minutes of a hearing on the authority of the Imperial Navy aboard a vessel sailing under Warrant of Trade. The clerk has recorded three separate occasions on which both parties demanded the room be cleared."}


// command memos

/obj/item/paper/memo/command/saluting
	name = "saluting etiquette"
	info = {"A sentry on duty is excused from saluting if doing so would give away his position."}

/obj/item/paper/memo/command/unathiwork
	name = "notes on receiving Kroot"
	info = {"The Shaper has asked to speak with the officer responsible for the burial of the Kroot who died on passage."}

/obj/item/paper/memo/command/blastpain
	name = "incident report"
	info = {"The outer blast door crushed a man's hand as the watch changed. The man operating the door could see the other side only in a polished brass fitting."}

/obj/item/paper/memo/command/concurrentmissions
	name = "risk assessment and officer's report"
	info = {"A shuttle returned with two more passengers than appeared on the roll. Send a copy of the embarkation list to the bridge before casting off. The officer taking the boat out is to account for the difference."}

/obj/item/paper/memo/command/consecutivemissions
	name = "risk assessment and officer's report"
	info = {"A tally of losses on successive landings. In the worst cases the same boat went out again before the wounded from the first trip had reached the infirmary."}

/obj/item/paper/memo/command/annoyingtheft
	name = "missing key notice"
	info = {"The key to the bonded stores has been missing since the death of the last storekeeper. The Seneschal has ordered a count of the stock."}

/obj/item/paper/memo/command/fraternizationissues
	name = "discharge arrangements"
	info = {"Please send me the names of the men you discharged this morning. I still have them down as drawing rations in the infirmary."}

/obj/item/paper/memo/command/bunnybirdissues
	name = "bridge officer hallucination issues"
	info = {"The Magos Biologis requests that the second officer of the watch be relieved until the voices he hears on the bridge can be accounted for."}

/obj/item/paper/memo/command/bunnytraining
	name = "bridge officer qualification status"
	info = {"The attached list names the officers qualified to take the helm. Two names have been struck off pending examination."}

/obj/item/paper/memo/command/comm
	name = "Low Gothic orders"
	info = {"A damp sheet of instructions for officers of the watch. Only the last line is legible. "Give the order in the Low Gothic of the men who must carry it out.""}

/obj/item/paper/memo/command/punishments
	name = "disciplinary return"
	info = {"Six statements concerning a fight below decks. The officer of the watch has marked the passages that identify the assailant."}

/obj/item/paper/memo/command/realitybreak
	name = "\improper Warp drive apparitions"
	info = {"Should you encounter your own likeness on passage through the Warp, make no attempt to touch it. Of the men examined after the last such occurrence, two have yet to speak."}

/obj/item/paper/memo/command/njprules
	name = "non-judicial punishments"
	info = {"A list of punishments an officer of the watch may impose for minor offences aboard ship."}

/obj/item/paper/memo/command/recall
	name = "order of recall"
	info = {"A naval recall order bearing a second seal over the first. The addendum advises particular caution in answering vessels which conceal their identity, whatever colours they fly."}

/obj/item/paper/memo/command/roguefleeties
	name = "movements of the mutineers"
	info = {"The last reported positions of several ships in mutiny. A pencilled line joins two of the sightings. Beside it the navigator has written, "Impossible in the time.""}

/obj/item/paper/memo/command/outpostreport1
	name = "\improper E-14b outpost report"
	info = {"Work at E-14b has stopped. The Enginseers need the wiring diagram for the generator fitted at the settlement."}

/obj/item/paper/memo/command/outpostreport2
	name = "\improper E-14b outpost report"
	info = {"The survey party at E-14b reports a colony of mobile fungi inside the perimeter. A specimen has been sent to the Magos Biologis."}

/obj/item/paper/memo/command/evasiveflight
	name = "evasive manoeuvres"
	info = {"A hurried sketch of the approach to an anchorage. A dotted line runs behind a moon and emerges well clear of the batteries."}



// supply memos

/obj/item/paper/memo/supply/skrellcookery
	name = "provisioning the Tau delegation"
	info = {"The interpreter has sent the galley a list of provisions requested by the Tau delegation."}

/obj/item/paper/memo/supply/gasprovisioning
	name = "galley account for the Kroot"
	info = {"An account for fresh meat supplied to the Kroot during the voyage. The Shaper has signed for each delivery."}

/obj/item/paper/memo/supply/shotgunblues
	name = "tavern requisition"
	info = {"The Tavern Keeper has requested a replacement tap and a length of copper pipe. A sketch gives the diameter of the fittings."}

/obj/item/paper/memo/supply/officelocation
	name = "directions to the receiving office"
	info = {"The receiving office has moved to the cargo lift. Please send all outstanding petitions there."}

/obj/item/paper/memo/supply/shipping
	name = "shipping report"
	info = {"A consignment of chemical cartridges has been held at the dock. The consignee disputes the quantity on the manifest."}

/obj/item/paper/memo/supply/shipping2
	name = "shipping report"
	info = {"The infirmary has requested the batch numbers of the blood substitutes issued to each vessel."}

/obj/item/paper/memo/supply/wrongchute
	name = "research complaint"
	info = {"Two cases of specimens for the laboratories were delivered to the galley in error. One was opened before the labels were checked."}

/obj/item/paper/memo/supply/smoking
	name = "fuel safety report"
	info = {"A notice from the hangar. Extinguish all naked flames before transferring fuel. This includes votive candles."}

/obj/item/paper/memo/supply/floorlogs
	name = "tavern cleaning schedule"
	info = {"A cleaning rota for the tavern kitchen. The entry for the ovens has been moved to the end of the watch."}

/obj/item/paper/memo/supply/tempchecks
	name = "cold-store readings"
	info = {"The temperature in the cold store rose during the night. The duty Enginseer has signed for the repair."}

/obj/item/paper/memo/supply/personaldrinks
	name = "off-menu drinks"
	info = {"A handwritten list of drinks with the measures for each. A dark stain covers most of the first recipe."}



// engineering memos

/obj/item/paper/memo/engineering/repairs
	name = "maintenance reports"
	info = {"A survey of the Dauntless made shortly before her last refit. The cost of replacing the worst of the pipework has been struck out and a much smaller sum allowed for clamps."}

/obj/item/paper/memo/engineering/shieldsoff
	name = "petition to open the shutters"
	info = {"A petition to leave the containment shutters open during the transfer of stores. Four carters give evidence as to the delays."}

/obj/item/paper/memo/engineering/shieldson
	name = "petition to close the shutters"
	info = {"The hands working below the cargo lift have petitioned to keep the containment shutters closed during loading."}

/obj/item/paper/memo/engineering/ladder
	name = "ladder pamphlet"
	info = {"A diagram of a man descending a ladder with both hands on the rungs. His tool bag is being lowered to him on a line."}

/obj/item/paper/memo/engineering/engineersbad
	name = "engineering safety notice"
	info = {"The Enginseer has withdrawn three pairs of insulated gauntlets from use. The lining has split at the thumb on each pair."}

/obj/item/paper/memo/engineering/coilguns
	name = "return of stores"
	info = {"Return unused sheet stock to the stores after repairs. Enter the weight against the original requisition."}

/obj/item/paper/memo/engineering/ealradio
	name = "vox interference report"
	info = {"Bridge to Enginarium. We keep losing the start of your transmissions. How long will the engines be down?"}

/obj/item/paper/memo/engineering/hulldamage
	name = "damage control report"
	info = {"A sketch of the outer hull showing where temporary plates were welded over the breaches sustained in the last engagement."}

/obj/item/paper/memo/engineering/tcommssabotage
	name = "damage control report"
	info = {"An inventory of damage after an attempt to disable the engines. The seals on the access hatches were intact. The lock on the tool chest had been forced."}

/obj/item/paper/memo/engineering/bsddamage
	name = "\improper Warp drive safety notice"
	info = {"A warning from the Magos Explorator. Leave the shielding on the Warp drive in place. Any priest who requires a section removed shall attend in person and set his seal to the work."}


// medical memos

/obj/item/paper/memo/medical/donuts
	name = "medical cleanliness standards"
	info = {"Wash your hands on entering the ward and between patients."}

/obj/item/paper/memo/medical/jackets
	name = "inquiry into a death in the ward"
	info = {"Statements taken after the death of a patient under restraint. The last sheet, bearing the attending surgeon's name, has been cut away."}

/obj/item/paper/memo/medical/ipccpr
	name = "infirmary equipment notice"
	info = {"A notice to the infirmary staff. Report any cracked breathing mask to the Sister before the watch changes. Two were found in the emergency chest with the packing still on them."}

/obj/item/paper/memo/medical/chemlab
	name = "health and safety in the laboratory reminder"
	info = {"A scorched strip of paper from the dispensary. "Take your pipe outside. There is enough spirit in this room to burn the ward out.""}

/obj/item/paper/memo/medical/scrubswithranks
	name = "uniform guide reminder"
	info = {"The Sister requests that the orderlies wear clean sleeves in theatre. A list of names and sleeve lengths is pinned to the back."}

/obj/item/paper/memo/medical/washyourdamnhands
	name = "sanitation reminder"
	info = {"The linen from the isolation ward is to go down in sealed sacks. The laundry has refused two open baskets this week."}

/obj/item/paper/memo/medical/greytidevirus
	name = "power notice"
	info = {"The Enginseer gives notice of an interruption to the infirmary supply. The surgeon has written the hours of three operations across the proposed time."}

/obj/item/paper/memo/medical/traineebeards
	name = "grooming standards"
	info = {"A joint notice from the infirmary and the deck watch. Have long hair bound up before reporting for work at the lathes."}

/obj/item/paper/memo/medical/spacies
	name = "treatment of voidborn casualties"
	info = {"Notes on treating patients born and raised in the void. Particular care is to be taken in moving a casualty with a suspected fracture."}

/obj/item/paper/memo/medical/madaboutfrat
	name = "sub-acute ward notice"
	info = {"A request for a quieter bed in the convalescent ward. The writer has kept a tally of the screams from the other side of the partition."}

/obj/item/paper/memo/medical/bandages
	name = "helpful trainee reminder"
	info = {"A theatre list in the Sister's hand. Beside each operation she has named the surgeon and an assistant."}

/obj/item/paper/memo/medical/organfab
	name = "specimen labels"
	info = {"A notice above the organ vats. Record the donor, the organ and the date on the jar itself. Lids get changed."}



// exploration memos

/obj/item/paper/memo/exploration/incident
	name = "incident report"
	info = {"Do not fire a launcher in a flammable atmosphere. A sketch attached to the report shows the landing party's original position and the extent of the resulting fire."}

/obj/item/paper/memo/exploration/incident2
	name = "incident report"
	info = {"Last month's return of injuries at the airlocks. The same hatch number occurs on every sheet."}

/obj/item/paper/memo/exploration/incident3
	name = "incident report"
	info = {"A finding of negligence against an officer who ordered the boat away whilst one of his own men was still outside securing the cargo."}

/obj/item/paper/memo/exploration/confuseexplo
	name = "incident report"
	info = {"Several hands newly roused from cold sleep failed to recognise their own equipment. The surgeon has asked to see the men before they go ashore."}

/obj/item/paper/memo/exploration/colddeadhands
	name = "incident report"
	info = {"The House will cover freight on specimens accepted by the Magos Biologis. Attach the signed receipt to your claim."}

/obj/item/paper/memo/exploration/pathfinderproblems
	name = "pathfinder protocol reminder"
	info = {"Leave a copy of the survey route with the shuttle pilot. Mark the intended landing site and the point of extraction."}

/obj/item/paper/memo/exploration/hangarproc
	name = "don't force the fucking airlock"
	info = {"Do not force a hatch against a difference in pressure. The last man to do so took the wheel through his chest."}

/obj/item/paper/memo/exploration/oldshuttle
	name = "shuttle replacement issues"
	info = {"The pilot's account of the loss of a shuttle at sea accompanies a petition for a replacement. The crew are still ashore."}

/obj/item/paper/memo/exploration/charonsafety
	name = "fuel safety report"
	info = {"A hangar notice. Keep pipes and lighters clear of the gas tanks. The smoking area has been moved beyond the second bulkhead."}

/obj/item/paper/memo/exploration/survivors
	name = "interactions with survivors"
	info = {"A standing order concerning survivors found ashore. Take down their names and the name of their vessel. Ask each separately how many were aboard when she went down."}

/obj/item/paper/memo/exploration/cigarettes
	name = "cigarettes with helmets"
	info = {"The infirmary has returned a void helmet with the remains of a cigarette inside. The burns to the wearer's face are described overleaf."}

/obj/item/paper/memo/exploration/documentplease
	name = "on documentation of sites"
	info = {"A surveyor has marked the site of a settlement on a chart supplied by the House. The chart is older than the settlement by nearly two centuries."}

/obj/item/paper/memo/exploration/pioneers
	name = "dealings with Imperial settlers"
	info = {"Instructions for dealing with isolated Imperial settlers. Ask to see their charter before making any promises on behalf of the House."}


// research memos

/obj/item/paper/memo/research/annoyingtheft
	name = "survey equipment returns"
	info = {"Dry the survey instruments and wrap the lenses separately before returning them to the stores."}

/obj/item/paper/memo/research/toxinsfire
	name = "toxin development memo"
	info = {"Some of this memo has been burnt, but you can still read what's left. It reads: "THE GLASS IS NOT UNBREAKABLE.""}

/obj/item/paper/memo/research/progressbad
	name = "work recording reminder"
	info = {"Mark each specimen jar with the name of the planet and the coordinates of the collection site."}

/obj/item/paper/memo/research/chat
	name = "laboratory transcript"
	info = {"Two laboratory hands give conflicting accounts of who last handled the specimen."}

/obj/item/paper/memo/research/petrov
	name = "plan of the sample stores"
	info = {"A folded plan of the sample stores. Somebody has marked a passage through the adjoining wall and written "Where does this go?""}

/obj/item/paper/memo/research/fuckingdoors
	name = "specimen pen door diagram"
	info = {"A drawing of the paired doors to a specimen pen. The keeper has circled the inner latch in red ink."}



// imperial memos

/obj/item/paper/memo/corporate/stipendcut
	name = "household expenses"
	info = {"A confidential return of advances made to factors of the House. At least one of the men has drawn passage money twice."}

/obj/item/paper/memo/corporate/uniondues
	name = "guild dues reminder"
	info = {"Guild dues fall on the first pay day after embarkation. Receipts may be collected from the factor's clerk."}

/obj/item/paper/memo/corporate/glueandtape
	name = "proper document disposal"
	info = {"Burn spoiled copies of the accounts in the presence of a second clerk. Enter the names of both clerks in the book kept for that purpose."}

/obj/item/paper/memo/corporate/exointerest
	name = "instructions to a guild factor"
	info = {"Instructions to a Sinesias factor. Establish the price offered by the House before disclosing what the cargo cost us at the port of origin."}

/obj/item/paper/memo/corporate/thequarterly
	name = "quarterly budget report"
	info = {"A quarterly statement from the guild. Dockage, victuals and the cost of burying six hands have been charged against the voyage."}

/obj/item/paper/memo/corporate/kiareport
	name = "deceased and missing staff reports"
	info = {"The guild requires separate returns for confirmed deaths and hands missing on passage."}

/obj/item/paper/memo/corporate/spellchecker
	name = "checking bills of sale"
	info = {"The buyer disputes the sum on the bill of sale. The factor has sent for the clerk who witnessed the signing."}

/obj/item/paper/memo/corporate/safetyfirst
	name = "contractor safety and you"
	info = {"Take statements from injured hands and any witnesses while the vessel is still in port."}



// security memos

/obj/item/paper/memo/security/carrieroverkill
	name = "security medical report"
	info = {"A surgeon's report on sores under the arms of the deck patrol. Several men have been wearing their plate carriers against bare skin."}

/obj/item/paper/memo/security/pepperoveruse
	name = "inter-department complaint"
	info = {"The Tavern Keeper has lodged a complaint against two Deck Enforcers over damage to the bar during an arrest."}

/obj/item/paper/memo/security/pepperoveruse2
	name = "inter-department complaint"
	info = {"The purser requests new seals for eleven cases opened during a search of the hold."}

/obj/item/paper/memo/security/mre
	name = "counterfeit ration warning"
	info = {"Counterfeit ration packs have been found below decks. Look for a second seam beneath the Munitorum stamp."}

/obj/item/paper/memo/security/laepuse
	name = "Perun LAEP90 instruction sheet"
	info = {"A worn instruction sheet for the Perun LAEP90. The illustration of the selector has been traced over in ink. The lethal setting is marked twice."}

/obj/item/paper/memo/security/batoncqc
	name = "baton drill"
	info = {"A diagram of the approved holds for a shock baton in close quarters. The wrist loop is shown fitted in every figure."}

/obj/item/paper/memo/security/goddamnhelmets
	name = "Deck Sergeant's helmet order"
	info = {"A note from the Deck Sergeant. "I have six helmets on the rack and two men on the injury roll with split scalps. Wear the bloody things.""}

/obj/item/paper/memo/security/burntout
	name = "proper flash usage"
	info = {"Keep the flash pointed away from the prisoner detail when testing it. The escort must be able to see the man in its charge."}

/obj/item/paper/memo/security/lolly
	name = "infirmary complaint"
	info = {"The infirmary reports a tin of medicated lozenges missing from the dispensary. The Sister has requested a search of the ward."}

/obj/item/paper/memo/security/chaplain
	name = "inter-department complaint"
	info = {"The Chaplain Militant requests time to hear the confession of each condemned prisoner before execution."}

/obj/item/paper/memo/security/extremism
	name = "tract on heretical assemblies"
	info = {"A folded tract on recognising heretical congregations below decks. A reader has added the hours of three meetings and the number of a disused hold."}
