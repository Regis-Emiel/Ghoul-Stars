/obj/item/paper/groomlake/seolite
	name = "ancient Seolite scroll"
	desc = "Two slender rods of green bronze hold a sheet of yellowed vellum. The hooked characters of the Seolite script hang in pairs from fine red lines."
	icon = 'icons/map_project/roguetown/items/misc.dmi'
	icon_state = "scrollwrite"
	randpixel = 2
	// Scanners and paper copies must never receive a reader's translation.
	info = "<i>Paired rows of hooked Seolite characters cover the vellum.</i>"
	var/translation

/obj/item/paper/groomlake/seolite/on_update_icon()
	return

// The bronze rollers keep the scroll from being crumpled like loose paper.
/obj/item/paper/groomlake/seolite/attack_self(mob/living/user)
	examinate(user, src)

/obj/item/paper/groomlake/seolite/show_content(mob/user, force, editable, obj/item/stamp_tool)
	if(isclient(user))
		var/client/C = user
		user = C.mob
	if(!user)
		return
	if(!force && !isghost(user))
		if(isAI(user))
			var/mob/living/silicon/ai/AI = user
			if(get_dist(src, AI.camera) > 1)
				return
		else if(loc != user && !user.Adjacent(src))
			return
		if(!user.can_read_seolite())
			to_chat(user, SPAN_NOTICE("You cannot decipher the Seolite script."))
			return
	show_printed_page(user, page_html(translated_page(), stamp_tool), "window=[name]", color)
	onclose(user, "[name]")

/obj/item/paper/groomlake/seolite/show_info(mob/user)
	return user?.can_read_seolite() ? translated_page() : info

/obj/item/paper/groomlake/seolite/proc/translated_page()
	return {"<div style='background:#e3d1a4;color:#332419;padding:12px;border:4px double #776038'>
	<div style='border-left:2px solid #9f543d;padding:0 16px;line-height:1.45'>
	<div style='text-align:center;color:#30554c;letter-spacing:2px;border-bottom:1px solid #997949;padding:6px'>
	&#9671; &nbsp; Translated from Seolite &nbsp; &#9671;</div>
	[translation]
	<div style='text-align:center;color:#30554c'>&#9671; &#9670; &#9671;</div>
	</div></div>"}

/obj/item/paper/groomlake/seolite/spies
	name = "Seolite scroll with a broken seal"
	translation = {"<p>I have been informed that the acolytes have spies amongst us. Despite our differences I cannot imagine that they're looking to harm us, or even impede our mission here.</p>
		<p>I cannot in truth see much reason to prevent them from knowing of our progress. I am inclined to just let them get their information rather than waste resources and encourage doubt and suspicion amongst us.</p>"}

/obj/item/paper/groomlake/seolite/vats
	name = "watermarked Seolite scroll"
	translation = {"<p>I never anticipated that the project would be of such incredible scale. The creatures will be created in mass quantities, utilising several mega-vats fitted with special equipment and enrichment liquid to accelerate the growth process.</p>
		<p>The chancellery have insisted that the vats be put into use immediately, despite the fact that our facility is far from complete. The sensors and monitoring equipment within the vats have stopped functioning. The walkways above the creep are still only temporary.</p>
		<p>Elodin fell over the guardrail and into a vat yesterday. Had we not just recycled the bodies from Product Storage we would've lost them.</p>"}

/obj/item/paper/groomlake/seolite/vials
	name = "spotted Seolite scroll"
	translation = {"<p>I discovered a truly miraculous substance in the vials recovered by the scouts. It gives off a faint light and a pungent odour. I had a wound on my hand from my cuttings. When I injected the substance the wound healed rapidly. It was astounding.</p>
		<p>I have experimented with it but so far it has proven ineffective against my illness.</p>"}

/obj/item/paper/groomlake/seolite/report
	icon_state = "scroll_closed"

/obj/item/paper/groomlake/seolite/report/incident
	name = "Seolite maintenance scroll"
	translation = {"<p><b>Product Storage 2</b></p>
		<p>After the unfortunate incident that ended in the pacification of subjects within Product Storage 2, we will be undergoing regular upgrades and maintenance.</p>
		<p>Operations on the main floor will be terminated while clean-up crews evaluate the malfunction in our security system.</p>"}

/obj/item/paper/groomlake/seolite/report/approval
	name = "Seolite operations scroll"
	translation = {"<p><b>Product Storage</b></p>
		<p>As cloning facilities have been deemed too costly, we are happy to note that Product Storage has been approved for operations.</p>
		<p>We will become the main supplier of living specimens to the entire facility!</p>"}

/obj/item/paper/groomlake/seolite/trapped
	name = "torn Seolite scroll"
	translation = {"<p>I can hear screams of terror outside. Each reverberation is a reminder that I'm damn fortunate to be trapped in here and not out there.</p>
		<p>Although... my supplies are running out.</p>"}

/obj/item/paper/groomlake/seolite/nurse
	name = "creased Seolite scroll"
	translation = {"<p>That silly nurse touching everything! She accidentally opened my secret study. All I could think to do was send her away in a hurry.</p>
		<p>I think she may have gotten entirely the wrong idea.</p>"}

/obj/item/paper/groomlake/seolite/physician
	name = "faded Seolite scroll"
	translation = {"<p>I have no more time, and find I cannot leave without knowing. I will give my life. Nothing else matters to me now.</p>
		<p>I was not able to acquire a stronger focusing crystal, so I must be quick.</p>
		<p>Should I disappear forever behind this wall, then perhaps at least I will be remembered as the good physician, and not the madman.</p>"}

/obj/item/paper/groomlake/seolite/thaven
	name = "bloodstained Seolite scroll"
	translation = {"<p><i>Rows of unfamiliar organs are drawn in fine ink. Beside each is a list of reagents tested on the tissue. Most of the names are illegible. Cramped script fills the last stretch of vellum.</i></p>
		<p>I think I will die here. I can hear them at the door, clawing. I cannot escape.</p>
		<p>Thaven, know that your concoction was entirely ineffective in deterring the creatures. I think we've got it all wrong. Something else is driving them.</p>
		<p>I do not blame you. It was an honour to work with you, and I knew the risk I was taking.</p>"}

/obj/item/paper/groomlake/seolite/seed
	name = "Seolite transfer scroll"
	translation = {"<p>Specimen received from Project SEED for transportation to the Webway. It is currently contained within an iron lung.</p>
		<p>Transportation needs to be arranged quickly. The specimen is scraping against the inside of the containment unit.</p>"}

/obj/item/paper/groomlake/seolite/archivists
	name = "Seolite scroll addressed to the acolytes"
	translation = {"<p>Acolytes, keep a watchful eye over the scribes and the archivists, <i>especially</i> the archivists.</p>
		<p>There have been many reports of things being taken and hidden away. We must be thorough.</p>"}

/obj/item/paper/groomlake/lectitio
	name = "leaf from the Lectitio Divinitatus"
	desc = "Small holes run down the inner margin where the binding thread has pulled through."
	info = {"<h1>Lectitio Divinitatus</h1>\
		<p>The Emperor once walked among men, but He is, and always has been, a god. The Emperor is the one true god, regardless of what past faiths any human may have worshipped.</p>\
		<p>To purge the heretic, beware the psyker and mutant, and abhor the alien.</p>\
		<p>Every human being has a place within the Emperor's divine order.</p>\
		<p>To unquestionably obey the authority of the Imperial government and one's superiors.</p>"}

/obj/item/paper/groomlake/tome
	name = "bloodied pages from an Imperial tome"
	desc = "Dried blood binds the edges of these pages together."
	info = {"<p>We are raised to believe that the God-Emperor watches over us all. And so we are charged to cleanse the Mutant, the Heretic, the Alien.</p>\
		<p><i>A morte perpetua, Domine, libera nos.</i></p>\
		<p>That thou wouldst bring them only death, that thou shouldst spare none, we beseech thee, destroy them.</p>\
		<hr><i>The most recent entry</i>\
		<p>When I took this oath I told myself my life no longer mattered. Now that courage, that sense of purpose, is fading fast. I look to the others for strength, but I find the same doubt in their eyes and now I see the truth of it.</p>\
		<p>This is senseless.</p>"}
