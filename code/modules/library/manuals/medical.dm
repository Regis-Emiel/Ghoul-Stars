/obj/item/book/manual/medical_cloning
	name = "Replicae and the Ship's Register"
	desc = "A thin volume of the ship's medical journal. Someone has marked a passage concerning arrears of pay."
	icon_state = "bookCloning"
	author = "Office of the Magos Biologis"
	title = "Replicae and the Ship's Register"
	dat = {"<html>
		<body>
			<h2>Replicae and the Ship's Register</h2>
			<i>Dauntless Medical Journal, vol. III. Extract from a reply to the Office of the Seneschal.</i>
			<p>Sir,</p>
			<p>You ask whether a man returned to the ship in the circumstances described in your letter is entitled to draw the arrears of pay due to the late Able Voidsman Hest.</p>
			<p>The Genetors use the term <i>replicae</i> for those artificial beings more commonly called clones. I draw your attention to the plural. The manifest you sent me lists six.</p>
			<p>That all six bear a close resemblance to Hest I readily concede. The very considerable likeness of their ears, upon which the purser lays such stress, is particularly evident in the accompanying plates.</p>
			<p>Hest served for nineteen years. Of the six men examined, only one could name his messmates. He had been quartered with them for a fortnight before the examination.</p>
			<p>I can find no grounds for amending the entry in the mortuary book. I return the pay warrants herewith.</p>
			<hr>
			<p><i>In a different hand, below the seal</i></p>
			<p>Six mouths to victual as of second watch. Arrears disallowed.</p>
		</body>
	</html>"}


/obj/item/book/manual/medical_diagnostics_manual
	icon = 'icons/map_project/port/temperance.dmi'
	name = "Medical Diagnostics Manual"
	desc = "First, do no harm. A detailed medical practitioner's guide."
	icon_state = "bookMedical"
	author = "Medical Department"
	title = "Medical Diagnostics Manual"
	url = "Guide_to_Medicine"

/obj/item/book/manual/medical_diagnostics_manual/New()
	..()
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
				<br>
				<h1>The Oath of the Medicae</h1>
				<i>From the flyleaf of the ward book, Dauntless</i>
				<p>Before the Emperor and in the hearing of my fellows, I take charge of this ward.</p>
				<p>I shall receive the sick by name and give account of each at the changing of the watch. Where a name is wanting I shall enter the place and hour of finding.</p>
				<p>What passes between a patient and myself I shall keep in confidence. Where my art fails me I shall send for another, and conceal no error of mine from the hand that follows.</p>
				<p>I shall hear the last requests of the dying and see their effects delivered under seal. For those who die without kin I shall stand witness.</p>
				<p>By my hand and on my honour, before Him on Terra.</p>

				<HR COLOR="steelblue" WIDTH="60%" ALIGN="LEFT">

				<iframe width='100%' height='100%' src='[url]&printable=yes&removelinks=1' frameborder='0' id='main_frame'></iframe>
				</body>
			</html>
		"}


/obj/item/book/manual/chemistry_recipes
	name = "Chembook"
	desc = "A copy of the dispensary formulary. Several pages are stuck together."
	icon_state = "bookChemistry"
	author = "Sinesias Medical"
	title = "Chembook"

/obj/item/book/manual/chemistry_recipes/attack_self(mob/user)
	// Map books exist before the chemistry subsystem is ready.
	var/static/pages
	if(!carved && !pages)
		pages = build_chembook()
	dat = pages
	return ..()

/obj/item/book/manual/chemistry_recipes/proc/ingredients(list/amounts)
	var/list/parts = list()
	for(var/datum/reagent/R as anything in amounts)
		parts += "[amounts[R]]u [html_encode(initial(R.name))]"
	return english_list(parts)

/obj/item/book/manual/chemistry_recipes/proc/conditions(singleton/reaction/R)
	var/list/notes = list()
	if(R.minimum_temperature > 0)
		notes += "Minimum temperature [round(KELVIN_TO_CELSIUS(R.minimum_temperature), 0.1)]&deg;C."
	if(R.maximum_temperature < INFINITY)
		notes += "Maximum temperature [round(KELVIN_TO_CELSIUS(R.maximum_temperature), 0.1)]&deg;C."
	if(length(R.catalysts))
		notes += "Use [ingredients(R.catalysts)] as a catalyst."
	for(var/datum/reagent/I as anything in R.inhibitors)
		notes += "The reaction stops if the mixture contains [R.inhibitors[I]]u or more of [html_encode(initial(I.name))]."
	if(istype(R, /singleton/reaction/soap_key))
		notes += "Mix in a bar of soap bearing a key impression."
	if(istype(R, /singleton/reaction/nullglass))
		notes += "Requires blood from a psychic donor. Ordinary blood produces shards."
	return length(notes) ? "<br>[jointext(notes, " ")]" : ""

/obj/item/book/manual/chemistry_recipes/proc/add_conversion(list/entries, datum/reagent/source, list/products, temperature, heating)
	if(isnull(temperature) || !length(products))
		return
	var/list/names = list()
	for(var/datum/reagent/product as anything in products)
		if(ispath(product, /datum/reagent))
			names += initial(product.name)
	if(!length(names))
		return
	var/heading = jointext(names, " + ")
	var/limit = round(KELVIN_TO_CELSIUS(temperature), 0.1)
	var/yield_text = length(names) == 1 ? "The volume stays the same." : "The mixture separates into equal parts."
	entries[heading] += "<p>[heating ? "Heat" : "Cool"] [html_encode(source.name)] to [limit]&deg;C or [heating ? "above" : "below"]. [yield_text]</p>"

/obj/item/book/manual/chemistry_recipes/proc/build_chembook()
	var/list/entries = list()
	entries["Aequitas-X"] = "<p>Issued in emergency autoinjectors for pain relief. No formula is listed.</p>"
	entries["Coagulant"] = "<p>Issued in autoinjectors for bleeding. Each contains 1u of coagulant and 4u of nanoblood. No formula is listed.</p>"

	// Temperature conversions are stored on the reagent instance, outside the reaction registry.
	var/datum/reagents/holder = new(1, src)
	for(var/datum/reagent/path as anything in subtypesof(/datum/reagent))
		if(isnull(initial(path.heating_point)) && isnull(initial(path.chilling_point)))
			continue
		var/datum/reagent/sample = new path(holder)
		add_conversion(entries, sample, sample.heating_products, sample.heating_point, TRUE)
		add_conversion(entries, sample, sample.chilling_products, sample.chilling_point, FALSE)
		qdel(sample)
	qdel(holder)

	var/static/list/solid_products = list(
		/singleton/reaction/phoronsolidification, /singleton/reaction/plastication, /singleton/reaction/deuterium,
		/singleton/reaction/tofu, /singleton/reaction/chocolate_bar, /singleton/reaction/chocolate_bar2,
		/singleton/reaction/cheesewheel, /singleton/reaction/rawmeatball, /singleton/reaction/dough,
		/singleton/reaction/soydough, /singleton/reaction/syntiflesh, /singleton/reaction/resin_pack
	)
	for(var/singleton/reaction/R as anything in GET_SINGLETON_SUBTYPE_LIST(/singleton/reaction))
		if(!length(R.required_reagents))
			continue
		var/datum/reagent/product = R.result
		var/heading = R.name
		var/output = "Takes effect on mixing."
		if(product)
			var/product_name = initial(product.name)
			if(!heading)
				heading = product_name
			output = "Yields [R.result_amount]u of [html_encode(product_name)]."
			if(initial(product.bypass_oral_healing_cap))
				output += " <i>Exempt from the oral healing limit.</i>"
		else if(istype(R, /singleton/reaction/nullglass))
			output = "Yields one soulstone or two shards."
		else if(istype(R, /singleton/reaction/soap_key))
			output = "Yields one key."
		else if(R.type in solid_products)
			output = "Yields [R.result_amount] &times; [html_encode(heading)]."
		// Several recipes share a name, including alternative preparations.
		entries[heading] += "<p>[length(R.required_reagents) == 1 ? "Use" : "Mix"] [ingredients(R.required_reagents)]. [output][conditions(R)]</p>"

	var/list/index_links = list()
	var/list/sections = list()
	var/last_letter
	for(var/heading in sortList(entries))
		var/letter = uppertext(copytext(heading, 1, 2))
		if(letter != last_letter)
			last_letter = letter
			var/section_id = "part[length(index_links) + 1]"
			index_links += "<a href='#[section_id]'>[html_encode(letter)]</a>"
			sections += "<h2 id='[section_id]'>[html_encode(letter)] &nbsp; <a href='#index'>Index</a></h2>"
		sections += "<div><h3>[html_encode(heading)]</h3>[entries[heading]]</div>"

	return {"<html>
				<head>
				<style>
				h1 {font-size: 18px; margin: 15px 0px 5px;}
				h2 {font-size: 15px; margin: 15px 0px 5px;}
				h3 {font-size: 13px; margin: 15px 0px 5px;}
				li {margin: 2px 0px 2px 15px;}
				ol {margin: 5px; padding: 0px 15px;}
				body {font-size: 13px;}
				p {margin: 0px 0px 5px;}
				h2 a {font-size: 13px; font-weight: normal;}
				</style>
				</head>
				<body>
				<h1 id='index'>Chembook</h1>
				<i>Sinesias Medical. Dispensary copy.</i>

				<h2>Preparing a prescription</h2>
				<ol>
					<li>Make up each ingredient separately. If a formula calls for a catalyst, leave it in the beaker until the reaction is over. You can recover it afterwards.</li>
					<li>Check the temperature before you start. If the mixture sits there doing nothing, check it again.</li>
					<li>Transfer the finished preparation to the ChemMaster buffer. Select pills, a bottle or autoinjectors. One sheet each of steel and glass makes five injectors. Each holds 1 to 5 units.</li>
				</ol>
				<h3>A note on tablets</h3>
				The quantity given under each formula is the yield of a whole batch. Mind how much you put in a single pill.<br>
				By mouth, the first medicine to treat an injury heals up to one point every five seconds. A second medicine works at half strength, up to half a point every five seconds.
				Only two different remedies can heal at once. Further doses still metabolise.<br>
				Regeneris-X and Peridaxon-X are exceptions. Both work at half their injected strength when swallowed.<br>
				Morphia relieves up to 50 points of pain, Aequitas-X 65 and Aequitas-D 110. Combined pain relief is limited to 120 points.
				Painkillers cannot prevent circulatory collapse. Vitae Stim slows bleeding. Dexalin and Dexalin Plus require circulation and cannot replace breathing.<br>
				Adrenaline may restart a stopped heart once blood loss and severe trauma have been treated.
				Alkysine aids recovery below half the brain's damage limit. At three quarters the injury is irreversible.

				<h2>Index of preparations</h2>
				<div id='letters'>[jointext(index_links, " &nbsp; ")]</div>
				<p><label>Find <input id='query' size='22' oninput='filterBook()' onkeyup='filterBook()'></label>
				<label><input type='checkbox' id='all' checked onclick='filterBook()'>Include ingredients and notes</label>
				<button onclick='document.getElementById("query").value="";filterBook()'>Clear</button></p>
				<hr>
				<i id='empty' style='display:none'>No matching entry.</i>
				<div id='recipes'>[jointext(sections, "")]</div>
				<script>
				function filterBook() {
					var query = document.getElementById('query').value.toLowerCase();
					var all = document.getElementById('all').checked;
					var pages = document.getElementById('recipes').children;
					var found = false;
					document.getElementById('letters').style.display = query ? 'none' : '';
					for (var i = 0; i < pages.length; i++) {
						var page = pages.item(i);
						if (page.tagName === 'H2') {
							page.style.display = query ? 'none' : '';
							continue;
						}
						var field = all ? page : page.children.item(0);
						var match = (field.textContent || field.innerText).toLowerCase().indexOf(query) >= 0;
						page.style.display = match ? '' : 'none';
						if (match) found = true;
					}
					document.getElementById('empty').style.display = found ? 'none' : '';
				}
				</script>
				</body>
			</html>
		"}
