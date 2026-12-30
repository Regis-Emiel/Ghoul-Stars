/obj/item/folder/nt/rd

/obj/item/folder/envelope/captain
	desc = "A thick envelope bearing the Imperial eagle and a seal marked 'UMBRA'. For the Rogue Trader's eyes alone."

/obj/item/folder/envelope/captain/Initialize()
	..()
	return INITIALIZE_HINT_LATELOAD

/obj/item/folder/envelope/captain/LateInitialize(mapload)
	var/obj/overmap/visitable/torch = map_sectors["[z]"]
	var/memo = {"
	<tt><center><b>[SPAN_COLOR("red", "SECRET - DAUNTLESS")]</b>
	<h3>ADEPTUS ADMINISTRATUM</h3>
	<small>Office of the Sector Governor</small>
	</center>
	<b>FROM:</b> Admiral William Lau<br>
	<b>TO:</b> The Rogue Trader aboard the Dauntless<br>
	<b>SUBJECT:</b> Standing Orders<br>
	<hr>
	My Lord Captain,<br>
	In consideration of the stores advanced to your House, you are to survey the following systems. The victuals allowed for this voyage will oblige you to divide your time amongst them with some care.
	<li>[generate_system_name()]</li>
	<li>[generate_system_name()]</li>
	<li>[generate_system_name()]</li>
	<li>[generate_system_name()]</li>
	<li>[generate_system_name()]</li>
	<li>[GLOB.using_map.system_name]</li>
	<li>[generate_system_name()]</li>
	<li>[generate_system_name()]</li>
	<li>[generate_system_name()]</li>
	<br>
	Give particular attention to artefacts of peoples hitherto unknown to the Imperium and to signals whose origin you cannot establish.<br>
	This office recognises no prior claim to the derelicts in these systems. The right of salvage is yours. You may find that the Tau take a different view.<br>
	Have your surveyors mark any world fit for settlement.<br>
	The outposts on this frontier are few and remote from one another. Answer all calls of distress. A vessel in difficulty may have no other prospect of relief.<br>
	The current docking code is [torch.docking_codes]<br>
	Forward copies of your charts and returns whenever the opportunity presents itself. Retain the originals aboard.<br>

	<i>By my hand and seal, Admiral Lau.</i></tt>
	<i>The seal of the Adeptus Administratum is impressed in the paper.</i>
	"}
	new/obj/item/paper(src, memo, "Standing Orders")
	new/obj/item/paper/umbra(src)

/obj/item/folder/envelope/rep
	desc = "A thick envelope sealed under the Imperial eagle. The outer flap is marked 'UMBRA' in black ink."

/obj/item/folder/envelope/rep/Initialize()
	. = ..()
	new/obj/item/paper/umbra(src)

/obj/item/paper/umbra
	name = "UMBRA Protocol"
	info = {"
	<tt><center><b><span style='color: red'>SECRET - DAUNTLESS - UMBRA</span></b>
	<h3>OFFICE OF THE SECTOR GOVERNOR</h3>
	<small>For the attention of the bearer of the Warrant</small>
	</center>
	<b>FROM:</b> Johnathan Smitherson, private secretary to the Sector Governor<br>
	<b>TO:</b> The Rogue Trader aboard the Dauntless<br>
	<b>COPY:</b> The Governor's representative aboard the Dauntless<br>
	<b>SUBJECT:</b> UMBRA protocol<br>
	<hr>
	My Lord Captain, your Warrant leaves the conduct of this voyage very largely to your discretion. In the matter set down below the Governor requires strict observance of the undertaking given by your House.<br>
	These instructions take effect only upon receipt of the appointed phrase over a secure channel from Imperial Expeditionary Command. Satisfy yourself of the origin of the transmission even if the speaker withholds his name.<br>
	The phrase is 'GOOD NIGHT WORLD', spoken in full and in that order. Send no acknowledgement.
	<li>Place all records of the expedition under the seal UMBRA. Disclose their contents only to authorised Imperial officials and representatives of our allies aboard the Dauntless whose duties require it.</li>
	<li>This order extends to those who have already seen the records. Persons without leave to read them shall be held for examination by the authorities at the home port.</li>
	<li>Take into custody all privately held instruments capable of sending or receiving messages between star systems.</li>
	<li>Strike the remaining ports of call from the sailing orders and make for the orbit of Neptune in the Sol System. Put in elsewhere only in dire necessity. Further orders will reach you on arrival.</li>
	<br>
	Until you receive that transmission the Admiral's orders stand. I pray you will have no occasion to act upon mine.
	<i>Your obedient servant, Johnathan Smitherson.</i></tt>
	<i>The seal of the Sector Governor is set below the signature.</i>
	"}

/obj/item/paper/newrust
	name = "note - RUST Wiring Updates (Mandatory Reading)"
	info = {"
	<div style="text-align: center;">
<h1>RUST Wiring Updates</h1>
</div>
<h2></h2>
<p>The attendants of the observatory have altered the wiring in the fusion engine room. The following amendments apply to the standing instructions.</p>
<ul>
<li>You do NOT need to bypass the SMES in this antechamber. It is no longer irrelevant, it is the only thing separating RUST output from the main power grid.</li>
<li>If you are running a standard setup, you SHOULD NOT run the gyrotron after the Hydrogen to Helium reaction starts. This was always a bad idea, as it isn't necessary and the gyrotron will eat 1.25 MW of power at the highest settings, but now it is on a subgrid that will struggle if that much power is being drained constantly.</li>
</ul>
<p><i>Chief Petty Officer Meng Jiao</i></p>
"}
