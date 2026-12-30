/obj/item/book/manual/engineering_guide
	icon = 'icons/map_project/port/temperance.dmi'
	name = "Engineering Textbook"
	icon_state ="bookEngineering2"
	author = "Engineering Encyclopedia"
	title = "Engineering Textbook"
	url = "Engineering"

/obj/item/book/manual/engineering_guide/New()
	..()
	dat = replacetext(dat, "<body>", "<body>[forge_reference()]")

// Both manuals use the same pattern list and the lathe's unmodified costs.
/obj/item/book/manual/proc/forge_reference()
	var/static/reference
	if(reference)
		return reference
	var/list/parts = list({"
		<h2>Forge reference &mdash; Dauntless</h2>
		<p>One sheet supplies 2,000 units. At the mineral processor, select Alloy for each ingredient in a batch. Keep other alloy ingredients disabled until you collect the output.</p>
		<table border='1' cellpadding='4'>
		<tr><th>Stock</th><th>Processor input per sheet</th><th>Use</th></tr>
		<tr><td>Plasteel</td><td>2,500 steel and 1,250 platinum</td><td>Load-bearing frames and plate backing</td></tr>
		<tr><td>Ceramite</td><td>Compress platinum</td><td>Heat-resistant plates and powered suits</td></tr>
		<tr><td>Ceramite plasteel</td><td>7,500 plasteel and 3,750 ceramite</td><td>Heavy augmetics and relic armour</td></tr>
		<tr><td>Armourplas</td><td>2,000 plasteel and 2,000 plastic</td><td>Lightweight carapace, limb guards and liners</td></tr>
		<tr><td>Adamantium</td><td>4,000 titanium, 2,000 ceramite and 2,000 diamond</td><td>Power armour frames, archeotech and melee inlays. Smelt rutile for titanium.</td></tr>
		<tr><td>Blackstone</td><td>Salvage only. Recover intact shards from high-tech caches.</td><td>Melee inlays or a noctilith power sword. Even an upgraded lathe needs one whole shard.</td></tr>
		</table>
		<h3>Finishing a pattern</h3>
		<p>Put the unfinished slab on a table. Hold holy oils in one hand and use the auto-chisel with the other. Only Tech-Priests with at least Experienced skill can finish a blank. Examine it for progress. Start each pass by hand. A slip means repeating that pass. Three slips across the entire blank ruin it, even if you change operators. Interruptions cost time but do not count as slips.</p>
		<p>Use Fabrication for armour, fittings and Imperial melee patterns. Use Tech Devices for guns, augmetics and other advanced patterns. The lathe lists the number and length of passes and the risk per pass. Power armour takes five successful passes of 90 seconds each. Relic armour takes six.</p>
		<h3>Workmanship</h3>
		<p>Examine a weapon or suit of armour to see its grade. A well-finished weapon may strike harder, shoot straighter or kick less. Better armour gives a little more protection. Plates and guards keep their own ratings.</p>
		<p>The Tech-Priest who finishes the last pass determines the best grade possible. Experienced hands can produce Good work, a Master can produce Masterwork and a Legend can produce a Relic. Each slip lowers the chance of fine work. Only a Legend working on a flawless blank can produce a Relic.</p>
		<h3>Arming the watch</h3>
		<p>Account for the magazines and the rounds separately. The forge issues empty magazines, including those fitted to new guns. A single blank holds the whole batch of Kraken Penetrators or Metal Storm rounds. Anoint it and finish the work before dividing the issue.</p>
		<p>Apply a stack of rounds to the magazine. Any surplus stays in your hand. Combine rounds of the same pattern, or use the stack in your hand to divide it. Keep the .50 pistol bolts apart from the boltgun rounds.</p>
		<p>The Locke takes .75 and the Godwyn .95. The Crusade rifle takes the same .95 bolts in a belt box. Reserve 34 mm for the Legion rifle. Both belt rifles fire single shots.</p>
		<h3>Linking the presses</h3>
		<p>With Mechanicus access, use a multitool on a protolathe with a working, unlocked console. Touch the same tool to an autolathe on the ship and choose a Forge category. Repeat the operation to break the link. Each press draws on its own stores. If the console goes dark the work will wait.</p>
		<p>Allow three times as long at the autolathe with equivalent parts. Guns, munitions and armour occupy either press for twice the usual time.</p>
		<h3>Fitting an inlay</h3>
		<p>With Experienced Fabrication, click a suitable melee weapon with one sheet of adamantium or a blackstone shard. Confirm the binding. Click with an empty hand to recover the loose inlay, or use a lit welder for 30 seconds to seal it permanently. A failed weld costs the metal. Failure is 50% at Experienced and 15% at Master or higher. Legendary weapons and sealed inlays cannot be reworked.</p>
		<p>Adamantium adds one penetration point, reduces handling weight by 20% and improves existing evasion and parry by 20%. A held blackstone weapon disrupts Warp powers within two tiles at a 50% chance and weakens Daemon Hosts. Stowing the weapon ends the field.</p>
		<h3>Protolathe patterns</h3>
		<p>Ordinary analysis stops at level 6. Recover specialised research parts for levels 7 and 8, and STC fragments for 9 and 10. Each fragment covers two disciplines. Recovered components and partial patterns cover levels 8 to 15. Each sample advances each discipline by at most two levels. A master pattern can take a discipline from 14 to 16. At level 1 the same pattern only takes it to 3. The ship's laboratories retain a quarter of each discipline at level 8 or higher for the next voyage, rounded down.</p>
		<p>Use Disk Operations to record one discipline on a fabricator data disk. Writing takes 30 seconds. Carry the disk to the other console and upload it, or use it on an exosuit fabricator. Erase it before recording another discipline. A design disk still requires local research.</p>
		<p>Costs below are in units before lathe upgrades.</p>
		<table border='1' cellpadding='4'><tr><th>Pattern</th><th>Research</th><th>Stock</th><th>Finishing</th></tr>
	"})
	for(var/path in subtypesof(/datum/design/item/imperial) + list(/datum/design/item/powercell/archeotech))
		var/datum/design/D = new path
		if(!D.build_path)
			continue
		var/list/tech = list()
		var/list/stock = list()
		for(var/key in D.req_tech)
			tech += "[CallTechName(key)] [D.req_tech[key]]"
		for(var/key in D.materials)
			stock += "[D.materials[key]] [key]"
		parts += "<tr><td>[D.name]</td><td>[jointext(tech, ", ")]</td><td>[jointext(stock, ", ")]</td><td>[D.finish_difficulty ? D.finishing_info() : "Ready"]</td></tr>"
	parts += "</table><hr>"
	reference = jointext(parts, "")
	return reference

/obj/item/book/manual/robotics_cyborgs
	name = "Servitors for Dummies"
	icon_state = "borgbook"
	author = "XISC"
	title = "Servitors for Dummies"

	dat = {"<html>
				<head>
				<style>
				h1 {font-size: 21px; margin: 15px 0px 5px;}
				h2 {font-size: 18px; margin: 15px 0px 5px;}
				h3 {font-size: 13px; margin: 15px 0px 5px;}
				li {margin: 2px 0px 2px 15px;}
				ul {margin: 5px; padding: 0px;}
				ol {margin: 5px; padding: 0px 15px;}
				body {font-size: 13px;}
				</style>
				</head>
				<body>

				<h1>Servitors for Dummies</h1>

				<h2>Chapters</h2>

				<ol>
					<li><a href="#Equipment">Servitor Related Equipment</a></li>
					<li><a href="#Modules">Servitor Modules</a></li>
					<li><a href="#Construction">Servitor Construction</a></li>
					<li><a href="#Maintenance">Servitor Maintenance</a></li>
					<li><a href="#Repairs">Servitor Repairs</a></li>
					<li><a href="#Emergency">In Case of Emergency</a></li>
				</ol>


				<h2><a name="Equipment">Servitor Related Equipment</h2>

				<h3>Exosuit Fabricator</h3>
				The Exosuit Fabricator is the most important piece of equipment related to cyborgs. It allows the construction of the core cyborg parts. Without these machines, cyborgs cannot be built. It seems that they may also benefit from advanced research techniques.

				<h3>Servitor Recharging Station</h3>
				This useful piece of equipment will suck power out of the power systems to charge a cyborg's power cell back up to full charge.

				<h3>Robotics Control Console</h3>
				This useful piece of equipment can be used to immobilize or destroy a cyborg. A word of warning: Servitors are expensive pieces of equipment, do not destroy them without good reason, or the Company may see to it that it never happens again.


				<h2><a name="Modules">Servitor Modules</h2>
				When a cyborg is created it picks out of an array of modules to designate its purpose. There are 11 different cyborg modules.<br>
				All cyborg modules carry a flash.

				<h3>Standard Servitor</h3>
				The standard cyborg module is a multi-purpose cyborg. It is equipped with various modules, allowing it to do basic tasks.<br>A Standard Servitor comes with:
				<ul>
				  <li>Crowbar</li>
				  <li>Wrench</li>
				  <li>Stun Baton</li>
				  <li>Health Analyzer</li>
				  <li>Fire Extinguisher</li>
				</ul>

				<h3>Research Servitor</h3>
				The research cyborg module is an effective researching machine. It is equipped with tools to effectively run RnD.<be>A Research Servitor comes with:
				<ul>
				  <li>Portable Destructive Analyzer</li>
				  <li>Research Gripper</li>
				  <li>Sheet Loader</li>
				  <li>Robot Analyzer</li>
				  <li>Robot Card</li>
				  <li>Set of Engineering Tools</li>
				  <li>Laser Scalpel</li>
				  <li>Circular Saw</li>
				  <li>Fire Extinguisher</li>
				  <li>Syringe</li>
				  <li>Chemistry Gripper</li>
				  <li>Nanopaste</li>
				</ul>

				<h3>Engineering Servitor</h3>
				The Engineering cyborg module comes equipped with various engineering-related tools to help with engineering-related tasks.<br>An Engineering Servitor comes with:
				<ul>
				  <li>A basic set of engineering tools</li>
				  <li>Metal Synthesizer</li>
				  <li>Plasteel Synthesizer</li>
				  <li>Reinforced Glass Synthesizer</li>
				  <li>Wire Synthesizer</li>
				  <li>Fire Extinguisher</li>
				  <li>Roll of Tape</li>
				  <li>Built-in Optical Meson Scanners</li>
				</ul>

				<h3>Mining Servitor</h3>
				The Mining Servitor module comes equipped with the latest in mining equipment. They are efficient at mining due to no need for oxygen, but their power cells limit their time in the mines.<br>A Mining Servitor comes with:
				<ul>
				  <li>Wrench</li>
				  <li>Scredriver</li>
				  <li>Crowbar</li>
				  <li>Ore Satchel</li>
				  <li>Borg Drill</li>
				  <li>Mining Gripper</li>
				  <li>Ore Scanner</li>
				</ul>

				<h3>Security Servitor</h3>
				The Security Servitor module is equipped with effective security measures used to apprehend and arrest criminals.<br>A Security Servitor comes with:
				<ul>
				  <li>Stun Baton</li>
				  <li>Handcuffs</li>
				  <li>Energy Weapon</li>
				  <li>Megaphone</li>
				  <li>Roll of Tape</li>
				</ul>

				<h3>Janitor Servitor</h3>
				The Janitor Servitor module is equipped with various cleaning-facilitating devices.<br>A Janitor Servitor comes with:
				<ul>
				  <li>Mop</li>
				  <li>Hand Bucket</li>
				  <li>Cleaning Spray Synthesizer and Spray Nozzle</li>
				  <li>Light Replacer</li>
				  <li>Trash Bag</li>
				</ul>

				<h3>Service Servitor</h3>
				The service cyborg module comes ready to serve your human needs. It includes various entertainment and refreshment devices. Occasionally some service cyborgs may have been referred to as "Bros."<br>A Service Servitor comes with:
				<ul>
				  <li>Service Gripper</li>
				  <li>Bucket</li>
				  <li>Hoe</li>
				  <li>Hatchet</li>
				  <li>Zippo Lighter</li>
				  <li>Rapid-Service-Fabricator (Produces various entertainment and refreshment objects)</li>
				  <li>Plant Analyzer</li>
				  <li>Robot Harvester</li>
				  <li>Rolling Pin</li>
				  <li>Knife</li>
				</ul>

				<h3>Clerical Servitor</h3>
				The clerical cyborg module is prepared to run the supply department, including a vareity of stamps.<br>A clerical cyborg comes with:
				<ul>
				  <li>Pen</li>
				  <li>Paper Dispenser</li>
				  <li>Clerical Gripper</li>
				  <li>Hand Labeler</li>
				  <li>Generic Stamp</li>
				  <li>Denied Stamp</li>
				  <li>Package Wrapper</li>
				  <li>Destination Tagger</li>
				</ul>

				<h3>Crisis Servitor</h3>
				The crisis cyborg module is prepared to handle a variety of non-surgical medical emergencies.<br>A medical cyborg comes with:
				<ul>
				  <li>Crowbar</li>
				  <li>Health Analyzer</li>
				  <li>Reagent Scanner</li>
				  <li>Roller Bed Rack</li>
				  <li>Body Bag Rack</li>
				  <li>Hypospray</li>
				  <li>Automatic Defibrillator</li>
				  <li>Industrial Dropper</li>
				  <li>Syringe</li>
				  <li>Chemistry Gripper</li>
				  <li>Fire Extinguisher</li>
				  <li>Inflatables Dispenser</li>
				  <li>Roll of Tape</li>
				</ul>

				<h3>Surgeon Servitor</h3>
				The surgeon cyborg modules is prepared to handle a variety of surgical medical emergencies.<br>A medical cyborg comes with:
				<ul>
				  <li>Set of Surgery Tools</li>
				  <li>Health Analyzer</li>
				  <li>Roller Bed Rack</li>
				  <li>Body Bag Rack</li>
				  <li>Hypospray</li>
				  <li>Automatic Defibrillator</li>
				  <li>Industrial Dropper</li>
				  <li>Syringe</li>
				  <li>Chemistry Gripper</li>
				  <li>Fire Extinguisher</li>
				  <li>Inflatables Dispenser</li>
				  <li>Roll of Tape</li>
				</ul>

				<h2><a name="Construction">Servitor Construction</h2>
				Servitor construction is a rather easy process, requiring a decent amount of metal and a few other supplies.<br>The required materials to make a cyborg are:
				<ul>
				  <li>Metal</li>
				  <li>Two Flashes</li>
				  <li>One Power Cell (Preferably rated to 15000w)</li>
				  <li>Some electrical wires</li>
				  <li>One Human Brain</li>
				  <li>One Man-Machine Interface</li>
				</ul>
				Once you have acquired the materials, you can start on construction of your cyborg.<br>To construct a cyborg, follow the steps below:
				<ol>
				  <li>Start the Exosuit Fabricators constructing all of the cyborg parts</li>
				  <li>While the parts are being constructed, take your human brain, and place it inside the Man-Machine Interface</li>
				  <li>Once you have a Robot Head, place your two flashes inside the eye sockets</li>
				  <li>Once you have your Robot Chest, wire the Robot chest, then insert the power cell</li>
				  <li>Attach all of the Robot parts to the Robot frame</li>
				  <li>Insert the Man-Machine Interface (With the Brain inside) into the Robot Body</li>
				  <li>Congratulations! You have a new cyborg!</li>
				</ol>

				<h2><a name="Maintenance">Servitor Maintenance</h2>
				Occasionally Servitors may require maintenance of a couple types, this could include replacing a power cell with a charged one, or possibly maintaining the cyborg's internal wiring.

				<h3>Replacing a Power Cell</h3>
				Replacing a Power cell is a common type of maintenance for cyborgs. It usually involves replacing the cell with a fully charged one, or upgrading the cell with a larger capacity cell.<br>The steps to replace a cell are as follows:
				<ol>
				  <li>Unlock the Servitor's Interface by swiping your ID on it</li>
				  <li>Open the Servitor's outer panel using a crowbar</li>
				  <li>Remove the old power cell</li>
				  <li>Insert the new power cell</li>
				  <li>Close the Servitor's outer panel using a crowbar</li>
				  <li>Lock the Servitor's Interface by swiping your ID on it, this will prevent non-qualified personnel from attempting to remove the power cell</li>
				</ol>

				<h3>Exposing the Internal Wiring</h3>
				Exposing the internal wiring of a cyborg is fairly easy to do, and is mainly used for cyborg repairs.<br>You can easily expose the internal wiring by following the steps below:
				<ol>
					<li>Follow Steps 1 - 3 of "Replacing a Servitor's Power Cell"</li>
					<li>Open the cyborg's internal wiring panel by using a screwdriver to unsecure the panel</li>
				</ol>
				To re-seal the cyborg's internal wiring:
				<ol>
					<li>Use a screwdriver to secure the cyborg's internal panel</li>
					<li>Follow steps 4 - 6 of "Replacing a Servitor's Power Cell" to close up the cyborg</li>
				</ol>

				<h2><a name="Repairs">Servitor Repairs</h2>
				Occasionally a Servitor may become damaged. This could be in the form of impact damage from a heavy or fast-travelling object, or it could be heat damage from high temperatures, or even lasers or Electromagnetic Pulses (EMPs).

				<h3>Dents</h3>
				If a cyborg becomes damaged due to impact from heavy or fast-moving objects, it will become dented. Sure, a dent may not seem like much, but it can compromise the structural integrity of the cyborg, possibly causing a critical failure.
				Dents in a cyborg's frame are rather easy to repair, all you need is to apply a welding tool to the dented area, and the high-tech cyborg frame will repair the dent under the heat of the welder.

				<h3>Excessive Heat Damage</h3>
				If a cyborg becomes damaged due to excessive heat, it is likely that the internal wires will have been damaged. You must replace those wires to ensure that the cyborg remains functioning properly.<br>To replace the internal wiring follow the steps below:
				<ol>
					<li>Unlock the Servitor's Interface by swiping your ID</li>
					<li>Open the Servitor's External Panel using a crowbar</li>
					<li>Remove the Servitor's Power Cell</li>
					<li>Using a screwdriver, expose the internal wiring of the Servitor</li>
					<li>Replace the damaged wires inside the cyborg</li>
					<li>Secure the internal wiring cover using a screwdriver</li>
					<li>Insert the Servitor's Power Cell</li>
					<li>Close the Servitor's External Panel using a crowbar</li>
					<li>Lock the Servitor's Interface by swiping your ID</li>
				</ol>
				These repair tasks may seem difficult, but are essential to keep your cyborgs running at peak efficiency.

				<h2><a name="Emergency">In Case of Emergency</h2>
				In case of emergency, there are a few steps you can take.

				<h3>"Rogue" Servitors</h3>
				If the cyborgs seem to become "rogue", they may have non-standard laws. In this case, use extreme caution.
				To repair the situation, follow these steps:
				<ol>
					<li>Locate the nearest robotics console</li>
					<li>Determine which cyborgs are "Rogue"</li>
					<li>Press the lockdown button to immobilize the cyborg</li>
					<li>Locate the cyborg</li>
					<li>Expose the cyborg's internal wiring</li>
					<li>Check to make sure the LawSync and AI Sync lights are lit</li>
					<li>If they are not lit, pulse the LawSync wire using a multitool to enable the cyborg's LawSync</li>
					<li>Proceed to a cyborg upload console. The Company usually places these in the same location as AI upload consoles.</li>
					<li>Use a "Reset" upload moduleto reset the cyborg's laws</li>
					<li>Proceed to a Robotics Control console</li>
					<li>Remove the lockdown on the cyborg</li>
				</ol>

				<h3>As a last resort</h3>
				If all else fails in a case of cyborg-related emergency, there may be only one option. Using a Robotics Control console, you may have to remotely detonate the cyborg.
				<h3>WARNING:</h3> Do not detonate a borg without an explicit reason for doing so. Servitors are expensive pieces of company equipment, and you may be punished for detonating them without reason.

				</body>
			</html>
		"}

/obj/item/book/manual/engineering_construction
	icon = 'icons/map_project/port/temperance.dmi'
	name = "Repairs and Construction"
	icon_state ="bookEngineering"
	author = "Engineering Encyclopedia"		 // Who wrote the thing, can be changed by pen or PC. It is not automatically assigned
	title = "Repairs and Construction"
	url = "Guide_to_Construction"

/obj/item/book/manual/engineering_particle_accelerator
	name = "Particle Accelerator User's Guide"
	icon_state ="bookParticleAccelerator"
	author = "Engineering Encyclopedia"		 // Who wrote the thing, can be changed by pen or PC. It is not automatically assigned
	title = "Particle Accelerator User's Guide"

/obj/item/book/manual/engineering_particle_accelerator/New()
	..()
	dat = {"<html>
				<head>
				<style>
				h1 {font-size: 18px; margin: 15px 0px 5px;}
				h2 {font-size: 15px; margin: 15px 0px 5px;}
				h3 {font-size: 13px; margin: 15px 0px 5px;}
				li {margin: 2px 0px 2px 15px;}
				ul {margin: 5px; padding: 0px;}
				ol {margin: 5px; padding: 0px 15px;}
				body {font-size: 13px;}
				</style>
				</head>
				<body>

				<h1>Experienced User's Guide</h1>

				<h2>Setting up the accelerator</h2>

				<ol>
					<li><b>Wrench</b> all pieces to the floor</li>
					<li>Add <b>wires</b> to all the pieces</li>
					<li>Close all the panels with your <b>screwdriver</b></li>
				</ol>

				<h2>Using the accelerator</h2>

				<ol>
					<li>Open the control panel</li>
					<li>Set the speed to 2</li>
					<li>Start firing at the singularity generator</li>
					<li><span style='color: red'><b>When the singularity reaches a large enough size so it starts moving on it's own set the speed down to 0, but don't shut it off</b></span></li>
					<li>Remember to wear a radiation suit when working with this machine... we did tell you that at the start, right?</li>
				</ol>

				</body>
			</html>
			"}


/obj/item/book/manual/supermatter_engine
	name = "Volkite Engine Operating Manual"
	icon_state = "bookSupermatter"
	author = "Central Engineering Division"
	title = "Volkite Engine Operating Manual"
	url = "Supermatter_Engine"

/obj/item/book/manual/rust_engine
	name = "R-UST Operating Manual"
	icon_state = "bookMagazine"
	author = "Cindy Crawfish"
	title = "R-UST Operating Manual"
	url = "R-UST"

/obj/item/book/manual/engineering_hacking
	name = "Hacking"
	icon_state ="bookHacking"
	author = "Engineering Encyclopedia"		 // Who wrote the thing, can be changed by pen or PC. It is not automatically assigned
	title = "Hacking"
	url = "Hacking"

/obj/item/book/manual/engineering_singularity_safety
	name = "Singularity Safety in Special Circumstances"
	icon_state ="bookEngineeringSingularitySafety"
	author = "Engineering Encyclopedia"		 // Who wrote the thing, can be changed by pen or PC. It is not automatically assigned
	title = "Singularity Safety in Special Circumstances"

	dat = {"<html>
				<head>
				<style>
				h1 {font-size: 18px; margin: 15px 0px 5px;}
				h2 {font-size: 15px; margin: 15px 0px 5px;}
				li {margin: 2px 0px 2px 15px;}
				ul {margin: 5px; padding: 0px;}
				ol {margin: 5px; padding: 0px 15px;}
				body {font-size: 13px;}
				</style>
				</head>
				<body>
				<h1>Singularity Safety in Special Circumstances</h1>

				<h2>Power outage</h2>

				A power problem has made you lose power? Could be wiring problems or heretic power sinks. In any case follow these steps:

				<ol>
					<li><b><span style='color: red'>PANIC!</span></b></li>
					<li>Get your ass over to engineering! <b>QUICKLY!!!</b></li>
					<li>Get to the <b>Area Power Controller</b> which controls the power to the emitters.</li>
					<li>Swipe it with your <b>ID card</b> - if it doesn't unlock, continue with step 15.</li>
					<li>Open the console and disengage the cover lock.</li>
					<li>Pry open the APC with a <b>Crowbar.</b></li>
					<li>Take out the empty <b>power cell.</b></li>
					<li>Put in the new, <b>full power cell</b> - if you don't have one, continue with step 15.</li>
					<li>Quickly put on a <b>Radiation suit.</b></li>
					<li>Check if the <b>singularity field generators</b> withstood the down-time - if they didn't, continue with step 15.</li>
					<li>Since disaster was averted you now have to ensure it doesn't repeat. If it was a powersink which caused it and if the engineering APC is wired to the same powernet, which the powersink is on, you have to remove the piece of wire which links the APC to the powernet. If it wasn't a powersink which caused it, then skip to step 14.</li>
					<li>Grab your crowbar and pry away the tile closest to the APC.</li>
					<li>Use the wirecutters to cut the wire which is connecting the grid to the terminal. </li>
					<li>Go to the bar and tell the guys how you saved them all. Stop reading this guide here.</li>
					<li><b>GET THE FUCK OUT OF THERE!!!</b></li>
				</ol>

				<h2>Shields get damaged</h2>

				<ol>
					<li><b>GET THE FUCK OUT OF THERE!!! FORGET THE WOMEN AND CHILDREN, SAVE YOURSELF!!!</b></li>
				</ol>
				</body>
			</html>
			"}

/obj/item/book/manual/ripley_build_and_repair
	name = "APLU \"Ripley\" Construction and Operation Manual"
	icon_state ="book"
	author = "Randall Varn, Einstein Engines Senior Mechanic"		 // Who wrote the thing, can be changed by pen or PC. It is not automatically assigned
	title = "APLU \"Ripley\" Construction and Operation Manual"

	dat = {"<html>
				<head>
				<style>
				h1 {font-size: 18px; margin: 15px 0px 5px;}
				h2 {font-size: 15px; margin: 15px 0px 5px;}
				li {margin: 2px 0px 2px 15px;}
				ul {margin: 5px; padding: 0px;}
				ul.a {list-style-type: none; margin: 5px; padding: 0px;}
				ol {margin: 5px; padding: 0px 15px;}
				body {font-size: 13px;}
				</style>
				</head>
				<body>
				<center>
				<br>
				<span style='font-size: 12px;'><b>Weyland-Yutani - Building Better Worlds</b></span>
				<h1>Autonomous Power Loader Unit \"Ripley\"</h1>
				</center>
				<h2>Specifications:</h2>
				<ul class="a">
				<li><b>Class:</b> Autonomous Power Loader</li>
				<li><b>Scope:</b> Logistics and Construction</li>
				<li><b>Weight:</b> 820kg (without operator and with empty cargo compartment)</li>
				<li><b>Height:</b> 2.5m</li>
				<li><b>Width:</b> 1.8m</li>
				<li><b>Top speed:</b> 5km/hour</li>
				<li><b>Operation in vacuum/hostile environment: Possible</b>
				<li><b>Airtank volume:</b> 500 liters</li>
				<li><b>Devices:</b>
					<ul class="a">
					<li>Hydraulic clamp</li>
					<li>High-speed drill</li>
					</ul>
				</li>
				<li><b>Propulsion device:</b> Powercell-powered electro-hydraulic system</li>
				<li><b>Powercell capacity:</b> Varies</li>
				</ul>

				<h2>Construction:</h2>
				<ol>
					<li>Connect all exosuit parts to the chassis frame.</li>
					<li>Connect all hydraulic fittings and tighten them up with a wrench.</li>
					<li>Adjust the servohydraulics with a screwdriver.</li>
					<li>Wire the chassis (Cable is not included).</li>
					<li>Use the wirecutters to remove the excess cable if needed.</li>
					<li>Install the central control module (Not included. Use supplied datadisk to create one).</li>
					<li>Secure the mainboard with a screwdriver.</li>
					<li>Install the peripherals control module (Not included. Use supplied datadisk to create one).</li>
					<li>Secure the peripherals control module with a screwdriver.</li>
					<li>Install the internal armor plating (Not included due to imperial regulations. Can be made using 5 metal sheets).</li>
					<li>Secure the internal armor plating with a wrench.</li>
					<li>Weld the internal armor plating to the chassis.</li>
					<li>Install the external reinforced armor plating (Not included due to imperial regulations. Can be made using 5 reinforced metal sheets).</li>
					<li>Secure the external reinforced armor plating with a wrench.</li>
					<li>Weld the external reinforced armor plating to the chassis.</li>
				</ol>

				<h2>Additional Information:</h2>
				<ul>
					<li>The firefighting variation is made in a similar fashion.</li>
					<li>A firesuit must be connected to the firefighter chassis for heat shielding.</li>
					<li>Internal armor is plasteel for additional strength.</li>
					<li>External armor must be installed in 2 parts, totalling 10 sheets.</li>
					<li>Completed exosuit is more resilient against fire, and is a bit more durable overall.</li>
					<li>The Company is determined to ensure the safety of its <s>investments</s> employees.</li>
				</ul>
				</body>
			</html>
			"}

/obj/item/book/manual/atmospipes
	name = "Pipes and You: Getting To Know Your Scary Tools"
	icon_state = "pipingbook"
	author = "Maria Crash, Senior Atmospherics Technician"
	title = "Pipes and You: Getting To Know Your Scary Tools"
	dat = {"<html>
				<head>
				<style>
				h1 {font-size: 18px; margin: 15px 0px 5px;}
				h2 {font-size: 15px; margin: 15px 0px 5px;}
				li {margin: 2px 0px 2px 15px;}
				ul {margin: 5px; padding: 0px;}
				ol {margin: 5px; padding: 0px 15px;}
				body {font-size: 13px;}
				</style>
				</head>
				<body>

				<h1><a name="Contents">Contents</a></h1>
				<ol>
					<li><a href="#Foreword">Author's Foreword</a></li>
					<li><a href="#Basic">Basic Piping</a></li>
					<li><a href="#Insulated">Insulated Pipes</a></li>
					<li><a href="#Devices">Atmospherics Devices</a></li>
					<li><a href="#HES">Heat Exchange Systems</a></li>
					<li><a href="#Final">Final Checks</a></li>
				</ol><br>

				<h1><a name="Foreword"><U><B>HOW TO NOT SUCK QUITE SO HARD AT ATMOSPHERICS</B></U></a></h1><BR>
				<I>Or: What the fuck does a "pressure regulator" do?</I><BR><BR>

				Alright. It has come to my attention that a variety of people are unsure of what a "pipe" is and what it does.
				Apparently, there is an unnatural fear of these arcane devices and their "gases." Spooky, spooky. So,
				this will tell you what every device constructable by an ordinary pipe dispenser within atmospherics actually does.
				You are not going to learn what to do with them to be the super best person ever, or how to play guitar with passive gates,
				or something like that. Just what stuff does.<BR><BR>


				<h1><a name="Basic"><B>Basic Pipes</B></a></h1>
				<I>The boring ones.</I><BR>
				Most ordinary pipes are pretty straightforward. They hold gas. If gas is moving in a direction for some reason, gas will flow in that direction.
				That's about it. Even so, here's all of your wonderful pipe options.<BR>

				<ul>
				<li><b>Straight pipes:</b> They're pipes. One-meter sections. Straight line. Pretty simple. Just about every pipe and device is based around this
				standard one-meter size, so most things will take up as much space as one of these.</li>
				<li><b>Bent pipes:</b> Pipes with a 90 degree bend at the half-meter mark. My goodness.</li>
				<li><b>Pipe manifolds:</b> Pipes that are essentially a "T" shape, allowing you to connect three things at one point.</li>
				<li><b>4-way manifold:</b> A four-way junction.</li>
				<li><b>Pipe cap:</b> Caps off the end of a pipe. Open ends don't actually vent air, because of the way the pipes are assembled, so, uh, use them to decorate your house or something.</li>
				<li><b>Manual valve:</b> A valve that will block off airflow when turned. Can't be used by the AI or cyborgs, because they don't have hands.</li>
				<li><b>Manual T-valve:</b> Like a manual valve, but at the center of a manifold instead of a straight pipe.</li><BR><BR>
				</ul>

				An important note here is that pipes are now done in three distinct lines - general, supply, and scrubber. You can move gases between these with a universal adapter. Use the correct position for the correct location.
				Connecting scrubbers to a supply position pipe makes you an idiot who gives everyone a difficult job. Insulated and HE pipes don't go through these positions.

				<h1><a name="Insulated"><B>Insulated Pipes</B></a></h1>
				<li><I>Bent pipes:</I> Pipes with a 90 degree bend at the half-meter mark. My goodness.</li>
				<li><I>Pipe manifolds:</I> Pipes that are essentially a "T" shape, allowing you to connect three things at one point.</li>
				<li><I>4-way manifold:</I> A four-way junction.</li>
				<li><I>Pipe cap:</I> Caps off the end of a pipe. Open ends don't actually vent air, because of the way the pipes are assembled, so, uh. Use them to decorate your house or something.</li>
				<li><I>Manual Valve:</I> A valve that will block off airflow when turned. Can't be used by the AI or cyborgs, because they don't have hands.</li>
				<li><I>Manual T-Valve:</I> Like a manual valve, but at the center of a manifold instead of a straight pipe.</li><BR><BR>

				<h1><a name="Insulated"><B>Insulated Pipes</B></a></h1><BR>
				<I>Special Public Service Announcement.</I><BR>
				Our regular pipes are already insulated. These are completely worthless. Punch anyone who uses them.<BR><BR>

				<h1><a name="Devices"><B>Devices: </B></a></h1>
				<I>They actually do something.</I><BR>
				This is usually where people get frightened, afraid, and start calling on their gods and/or cowering in fear. Yes, I can see you doing that right now.
				Stop it. It's unbecoming. Most of these are fairly straightforward.<BR>

				<ul>
				<li><b>Gas pump:</b> Take a wild guess. It moves gas in the direction it's pointing (marked by the red line on one end). It moves it based on pressure, the maximum output being 15000 kPa (kilopascals).
				Ordinary atmospheric pressure, for comparison, is 101.3 kPa, and the minimum pressure of room-temperature pure oxygen needed to not suffocate in a matter of minutes is 16 kPa
				(though 18 kPa is preferred when using internals with pure oxygen, for various reasons). A high-powered variant will move gas more quickly at the expense of consuming more power. Do not turn the distribution loop up to 15000 kPa.
				You will make engiborgs cry and the Chief Engineer will beat you.</li>
				<li><b>Pressure regulator:</b> These replaced the old passive gates. You can choose to regulate pressure by input or output, and regulate flow rate. Regulating by input means that when input pressure is above the limit, gas will flow.
				Regulating by output means that when pressure is below the limit, gas will flow. Flow rate can be controlled.</li>
				<li><b>Unary vent:</b> The basic vent used in rooms. It pumps gas into the room, but can't suck it back out. Controlled by the room's air alarm system.</li>
				<li><b>Scrubber:</b> The other half of room equipment. Filters air, and can suck it in entirely in what's called a "panic siphon." Activating a panic siphon without very good reason will kill someone. Don't do it.</li>
				<li><b>Meter:</b> A little box with some gauges and numbers. Fasten it to any pipe or manifold and it'll read you the pressure in it. Very useful.</li>
				<li><b>Gas mixer:</b> Two sides are input, one side is output. Mixes the gases pumped into it at the ratio defined. The side perpendicular to the other two is "node 2," for reference, on non-mirrored mixers..
				Output is controlled by flow rate. There is also an "omni" variant that allows you to set input and output sections freely..</li>
				<li><b>Gas filter:</b> Essentially the opposite of a gas mixer. One side is input. The other two sides are output. One gas type will be filtered into the perpendicular output pipe,
				the rest will continue out the other side. Can also output from 0-4500 kPa. The "omni" vairant allows you to set input and output sections freely.</li>
				</ul>

				<h1><a name="HES"><B>Heat Exchange Systems</B></a></h1>
				<I>Will not set you on fire.</I><BR>
				These systems are used to only transfer heat between two pipes. They will not move gases or any other element, but will equalize the temperature (eventually). Note that because of how gases work (remember: pv=nRt),
				a higher temperature will raise pressure, and a lower one will lower temperature.<BR>

				<li><I>Pipe:</I> This is a pipe that will exchange heat with the surrounding atmosphere. Place in fire for superheating. Place in space for supercooling.</li>
				<li><I>Bent pipe:</I> Take a wild guess.</li>
				<li><I>Junction:</I> The point where you connect your normal pipes to heat exchange pipes. Not necessary for heat exchangers, but necessary for H/E pipes/bent pipes.</li>
				<li><I>Heat exchanger:</I> These funky-looking bits attach to an open pipe end. Put another heat exchanger directly across from it, and you can transfer heat across two pipes without having to have the gases touch.
				This normally shouldn't exchange with the ambient air, despite being totally exposed. Just don't ask questions.</li><BR>

				That's about it for pipes. Go forth, armed with this knowledge, and try not to break, burn down, or kill anything. Please.


				</body>
			</html>
			"}

/obj/item/book/manual/evaguide
	name = "EVA Gear and You: Surviving the Void"
	icon_state = "evabook"
	author = "Maria Crash, Senior Void-Tec Specialist"
	title = "EVA Gear and You: Surviving the Void"
	dat = {"<html>
				<head>
				<style>
				h1 {font-size: 18px; margin: 15px 0px 5px;}
				h2 {font-size: 15px; margin: 15px 0px 5px;}
				li {margin: 2px 0px 2px 15px;}
				ul {margin: 5px; padding: 0px;}
				ol {margin: 5px; padding: 0px 15px;}
				body {font-size: 13px;}
				</style>
				</head>
				<body>

				<h1><a name="Foreword">EVA Gear and You: Surviving the Void</a></h1>
				<I>Or: How to Not Expire in the Void because of a Malfunctioning Boot</I><BR>

				<h2><a name="Contents">Contents</a></h2>
				<ol>
					<li><a href="#Foreword">A Foreword on EVA Gear Usage</a></li>
					<li><a href="#Civilian">Donning a Standard Void Suit</a></li>
					<li><a href="#Hardsuit">Donning a Hardsuit</a></li>
					<li><a href="#Equipment">Cyclers and Modifications</a></li>
					<li><a href="#Final">Final Integrity Checks</a></li>
				</ol>
				<br>

				EVA gear. Essential for survival. It's invaluable for void operations, maintenance, and of course, to stay alive when the worst occurs. Most members of the crew have basic EVA training,
				but unfortunately, not everyone knows how to operate in space. This guide aims to teach you the basics of EVA gear, starting with the simpler void suits and progressing to the more protective hardsuits.<BR><BR>

				<h2><a name="Civilian">Void Suits</a></h2>
				<I>The Bulkiest Wares Outside the Forge Worlds</I><BR>
				These are the standard-issue grey suits you’ll find in EVA storage. While less cumbersome than a hardsuit, these suits provide limited protection against hazards like cosmic radiation and hostile environments.
				They’re primarily used by unskilled crew members but are essential nonetheless.<BR><BR>

				First, retrieve the suit from its storage compartment. The standard void suit is made of three components: the lower body section, the upper body section, and the helmet. Begin by stepping into the lower body section, securing it over your boots. If you are using mag-boots, be sure to place them over the suit’s foot coverings. After securing the lower section, fit the upper body piece on, as you would don a tunic. Once the suit is properly adjusted, fasten the seals around the waist. These should turn from red to green once secured.

				Attach your respirator or other internals, ensuring the oxygen tube is properly connected to the suit's internal system. Once fitted, place the helmet over your head and ensure it seals properly, ensuring the lights turn from red to off when the seal is complete. There’s also a slot near the back of the suit for an emergency air tank, but a full-sized pack is recommended for EVA tasks.<BR><BR>

				These suits are adaptable and can be worn by most species, though some may find them uncomfortable due to their design.<BR><BR>

				<h2><a name="Hardsuit">Hardsuits</a></h2>
				<I>Heavy, Difficult to Wear, but the Best Option for Void Operations</I><BR>
				Hardsuits are stored in the Engineering and Mining Departments, and occasionally in the Armory. These suits offer far superior protection in void environments compared to standard suits.<BR><BR>

				Like the void suits, hardsuits come in three parts. However, these are heavier and provide better protection. The helmet, unlike the standard void suit, requires precise placement. Attach it with a twist of the head, ensuring the air line feeds into the suit. Once the helmet is in place, twist the collar counter-clockwise to secure it properly. There’s a light on the helmet to confirm it's securely fastened.<BR><BR>

				Hardsuits tend to be designed for human physiology. However, specialized modifications can be made to accommodate non-human crew members.<BR><BR>

				<h2><a name="Equipment">Modifying the Suit for Specialization</a></h2>
				<I>How to Fit a Suit for Species-Specific Requirements</I><BR>
				There are machines designed for altering the hardsuit to suit a variety of species. These devices, known as cyclers, can adjust the suit's structure to accommodate different body types. It’s important to note, these cyclers can be dangerous if mishandled, so avoid using them unless necessary.<BR><BR>

				Modification kits are also available for manual adjustments, but they are extremely complex and not recommended unless no other options are available.<BR><BR>

				<h2><a name="Final">Final Integrity Checks</a></h2>
				<ul>
					<li>Have you confirmed all seals are secured properly?</li>
					<li>If you made any manual modifications, have you ensured they are flawless?</li>
					<li>Do you have magnetic boots or other footwear?</li>
					<li>Have you attached your internals to the suit?</li>
					<li>Is your communication device operational?</li>
					<li>If conducting training, is there a fellow crew member present for oversight?</li><BR>
				</ul>

				If all checks are complete and without issue, proceed with your mission and remember to avoid unnecessary risks in the void.<BR><BR>

				</body>
			</html>
			"}
