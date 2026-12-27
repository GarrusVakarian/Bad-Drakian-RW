/datum/book_entry/miracles
	abstract_type = /datum/book_entry/miracles
	category = null
	var/patron_type
	/// Ritual circle types mapped to the rites in their chalk menus and their effects.
	var/list/rituals

/datum/book_entry/miracles/overview
	name = "How devotion works"
	chapter_order = 1

/datum/book_entry/miracles/overview/inner_book_html(mob/user)
	return {"
		<p>Choose a god to see the blessings of their followers and the miracles and rituals their clergy can perform.</p>
		<h3>Traits and blessings</h3>
		<p>Worship grants passive traits. Some gods also grant languages, recipes or other blessings. Devotional traits require the listed tier.</p>
		<h3>Miracles</h3>
		<p>Orisons come before Tier 0. As your devotion progresses, higher tiers unlock more miracles. Your role can affect your starting tier, progression limit and how you learn miracles.</p>
		<p>Standard progression thresholds are [CLERIC_REQ_1] for Tier 1, [CLERIC_REQ_2] for Tier 2, [CLERIC_REQ_3] for Tier 3 and [CLERIC_REQ_4] for Tier 4.</p>
		<p>Each page shows base casting statistics. Skills, equipment and special effects can change them. Some miracles have extra costs or conditions.</p>
		<h3>Rituals</h3>
		<p>With the Ritualist trait, use ritual chalk to draw a rune in front of you. Click the rune with an empty hand to choose a ritual.</p>
	"}

/datum/book_entry/miracles/proc/description_text(description)
	// Keep words separated when flattening a tooltip into a paragraph.
	description = replacetext(description, "<br>", " ")
	return html_encode(GLOB.html_tags.Replace(description, ""))

/datum/book_entry/miracles/proc/trait_line(trait, tier)
	var/description = GLOB.roguetraits[trait]
	if(!description && trait == TRAIT_EXTEROCEPTION)
		description = "I can recognize signs of hunger and thirst in others."
	var/label = html_encode(trait)
	if(!isnull(tier))
		label += " (Tier [tier])"
	if(!description)
		return "<p><strong>[label]</strong></p>"
	return "<p><strong>[label]</strong> — [description_text(description)]</p>"

/// Read type defaults only. Opening a guide must never create or grant a spell.
/datum/book_entry/miracles/proc/miracle_line(obj/effect/proc_holder/spell/spell_type)
	var/list/stats = list()
	var/cost = initial(spell_type.devotion_cost)
	if(ispath(spell_type, /obj/effect/proc_holder/spell/targeted/touch/orison))
		stats += "[cost] devotion required to begin"
		stats += "Cost varies by intent"
	else
		stats += cost < 0 ? "Gain [abs(cost)] devotion" : "[cost] devotion"
	var/charge = initial(spell_type.chargetime)
	// Massage checks adjacency and times its action inside cast().
	var/is_massage = spell_type == /obj/effect/proc_holder/spell/invoked/massage
	if(is_massage)
		stats += "20–40s massage"
	else
		stats += charge ? "[charge / 10]s cast" : "No cast time"
	if(initial(spell_type.charge_type) == "recharge")
		var/cooldown = initial(spell_type.recharge_time)
		stats += cooldown ? "[cooldown / 10]s cooldown" : "No cooldown"
	else if(spell_type == /obj/effect/proc_holder/spell/targeted/blesscrop)
		stats += "1 charge per 10s (30s refill when empty)"
	else if(spell_type == /obj/effect/proc_holder/spell/targeted/beasttame)
		stats += "1 charge per 10s (60s refill when empty)"
	var/distance = initial(spell_type.range)
	if(is_massage)
		stats += "1 pace"
	else if(distance == -1 || ispath(spell_type, /obj/effect/proc_holder/spell/targeted/touch))
		stats += "Touch"
	else if(!distance || ispath(spell_type, /obj/effect/proc_holder/spell/self))
		stats += "Self"
	else if(distance > 0)
		stats += "[distance] [distance == 1 ? "pace" : "paces"]"
	var/description = initial(spell_type.desc)
	var/line = "<strong>[html_encode(initial(spell_type.name))]</strong>"
	if(description)
		line += " — [description_text(description)]"
	var/entry = "<p>[line]<br><em>[stats.Join(" · ")]</em></p>"
	// Use the same static hand descriptions as the spell button.
	if(ispath(spell_type, /obj/effect/proc_holder/spell/targeted/touch))
		var/obj/effect/proc_holder/spell/targeted/touch/touch_type = spell_type
		if(initial(touch_type.show_hand_intent_descriptions))
			var/obj/item/melee/touch_attack/hand_type = initial(touch_type.hand_path)
			entry += "<p>[replacetext(initial(hand_type.desc), "\n", "<br>")]</p>"
	return entry

/datum/book_entry/miracles/inner_book_html(mob/user)
	var/datum/patron/patron = GLOB.patronlist[patron_type]
	if(!patron)
		return "<p>This patron's information is unavailable.</p>"
	var/list/lines = list()
	if(length(patron.mob_traits))
		lines += "<h3>Passive Traits</h3>"
		for(var/trait in patron.mob_traits)
			lines += trait_line(trait)
	if(length(patron.traits_tier))
		lines += "<h3>Devotional Traits</h3>"
		for(var/trait in patron.traits_tier)
			lines += trait_line(trait, patron.traits_tier[trait])

	// Extra gifts from patron.on_gain() and devotion.try_add_spells().
	var/list/blessings = list()
	if(istype(patron, /datum/patron/inhumen))
		blessings += "You learn to craft a wooden inverse cross."
	if(istype(patron, /datum/patron/divine/xylix) || istype(patron, /datum/patron/inhumen/matthios))
		blessings += "You learn Thieves' Cant."
	if(istype(patron, /datum/patron/divine/xylix))
		blessings += "You can use Fake Faith Salute. Mute followers can cast Xylix's granted miracles without speaking."
	if(istype(patron, /datum/patron/inhumen/graggar))
		blessings += "Drinking blood from a limb quenches your thirst."
	if(length(blessings))
		lines += "<h3>Additional Blessings</h3><p>[blessings.Join(" ")]</p>"

	lines += "<h3>Miracles</h3><p><em>Base casting statistics before modifiers.</em></p>"
	var/list/spells = sortNames(patron.miracles.Copy())
	for(var/tier in CLERIC_ORI to CLERIC_T4)
		var/show_heading = TRUE
		for(var/spell_type in spells)
			if(patron.miracles[spell_type] != tier)
				continue
			if(show_heading)
				lines += "<h4>[tier == CLERIC_ORI ? "Orisons" : "Tier [tier]"]</h4>"
				show_heading = FALSE
			lines += miracle_line(spell_type)

	if(length(rituals))
		lines += "<h3>Rituals</h3>"
		for(var/obj/structure/ritualcircle/rune as anything in rituals)
			var/heading = html_encode(initial(rune.name))
			// These three chalk choices use different names from the inscribed runes.
			switch(rune)
				if(/obj/structure/ritualcircle/astrata)
					heading += " (chalk: Rune of Sun)"
				if(/obj/structure/ritualcircle/noc)
					heading += " (chalk: Rune of Moon)"
				if(/obj/structure/ritualcircle/zizo)
					heading += " (chalk: Rune of ZIZO)"
			lines += "<h4>[heading]</h4>"
			var/list/rites = rituals[rune]
			for(var/rite in rites)
				lines += "<p><strong>[html_encode(rite)]</strong> — [html_encode(rites[rite])]</p>"
	return lines.Join()

/datum/book_entry/miracles/abyssor
	name = "Abyssor"
	chapter_order = 2
	patron_type = /datum/patron/divine/abyssor
	rituals = list(
		/obj/structure/ritualcircle/abyssor = list(
			"Rite of the Tides" = "Creates a tidal abyssal marker. Use it to mark a spot, then activate it to raise a spire that spreads salt water.",
		),
		/obj/structure/ritualcircle/abyssor_alt_inactive = list(
			"Rite of the Crystal Spire" = "After the first 30 minutes of the round, Abyssor's followers can create a marker that raises a spire spreading dark ice.",
			"Rite of Dreamcraft" = "Dreamwalkers only. Grants dream armour, a chosen weapon and training in its use and in Athletics.",
		),
	)

/datum/book_entry/miracles/astrata
	name = "Astrata"
	chapter_order = 3
	patron_type = /datum/patron/divine/astrata
	rituals = list(
		/obj/structure/ritualcircle/astrata = list(
			"Guiding Light" = "People within sight of the rune up to 7 paces away shine brightly and gain +2 Perception for 30 minutes. The ritualist catches fire unless they are Astrata's Chosen.",
		),
	)

/datum/book_entry/miracles/dendor
	name = "Dendor"
	chapter_order = 4
	patron_type = /datum/patron/divine/dendor
	rituals = list(
		/obj/structure/ritualcircle/dendor = list(
			"Rite of the Lesser Wolf" = "Grants Longstrider and a stronger bite to those within 1 pace for 30 minutes.",
			"Borrowed Madness" = "Knocks nearby followers of Dendor unconscious. Those with Beast Form can take the shape of a Moss Crawler for 30 minutes.",
			"Spider Kinship" = "Knocks nearby followers of Dendor unconscious. Those with Beast Form can take the shape of a Mire Crawler for 30 minutes.",
		),
	)

/datum/book_entry/miracles/eora
	name = "Eora"
	chapter_order = 5
	patron_type = /datum/patron/divine/eora
	rituals = list(
		/obj/structure/ritualcircle/eora = list(
			"Rite of Pacification" = "Makes those standing on the rune unable to harm others for 30 minutes.",
			"Rite of the Open Hearth" = "Binds an Eoran to pacifism and surrounds them with a lasting aura that calms and invigorates others within 2 paces.",
		),
	)

/datum/book_entry/miracles/malum
	name = "Malum"
	chapter_order = 6
	patron_type = /datum/patron/divine/malum
	rituals = list(
		/obj/structure/ritualcircle/malum = list(
			"Ritual of Blessed Reforgance" = "Turns silver and steel ingots on the rune into blessed silver and holy steel respectively.",
		),
	)

/datum/book_entry/miracles/necra
	name = "Necra"
	chapter_order = 7
	patron_type = /datum/patron/divine/necra
	rituals = list(
		/obj/structure/ritualcircle/necra = list(
			"Undermaiden's Bargain" = "For 30 minutes, those within sight of the rune up to 7 paces away can escape near death once. The bargain restores blood and heals wounds.",
			"Vow to the Undermaiden" = "Grants a living follower of Necra +2 Constitution, healing and protection against rising as a deadite.",
			"The Toll" = "Break a toll coin over the rune to attempt to revive a nearby corpse. The rite destroys undead bodies instead.",
		),
	)

/datum/book_entry/miracles/noc
	name = "Noc"
	chapter_order = 8
	patron_type = /datum/patron/divine/noc
	rituals = list(
		/obj/structure/ritualcircle/noc = list(
			"Moonlight Dance" = "Grants darkvision and +2 Intelligence for 25 minutes to those within sight of the rune up to 7 paces away.",
		),
	)

/datum/book_entry/miracles/pestra
	name = "Pestra"
	chapter_order = 9
	patron_type = /datum/patron/divine/pestra
	rituals = list(
		/obj/structure/ritualcircle/pestra = list(
			"Flylord's Triage" = "Stuns those on the rune for 20 seconds while rapidly healing wounds, burns, poisoning and other injuries.",
		),
	)

/datum/book_entry/miracles/ravox
	name = "Ravox"
	chapter_order = 10
	patron_type = /datum/patron/divine/ravox
	rituals = list(
		/obj/structure/ritualcircle/ravox = list(
			"Vow to Ravox" = "Grants the ritualist +1 Willpower and gradual wound healing for 30 minutes.",
		),
	)

/datum/book_entry/miracles/xylix
	name = "Xylix"
	chapter_order = 11
	patron_type = /datum/patron/divine/xylix
	rituals = list(
		/obj/structure/ritualcircle/xylix = list(
			"Rite of the Pratfall" = "For 20 minutes, those blessed near the rune trip people crossing their path. Followers of Xylix are immune to the trip.",
			"Stagehand's Silence" = "For 20 minutes, those within 1 pace move quietly and sneak faster. Those below 12 Speed also gain +1 Speed.",
		),
	)

/datum/book_entry/miracles/baotha
	name = "Baotha"
	chapter_order = 13
	patron_type = /datum/patron/inhumen/baotha
	rituals = list(
		/obj/structure/ritualcircle/baotha = list(
			"Conversion" = "Converts a supplicant to Baotha and improves Athletics, Music and Riding.",
			"Unholy Boon of Fertility" = "Marks a willing recipient with Baotha's sigil and grants her fertility blessing.",
			"Rite of Armaments" = "Replaces a follower's equipment with Baotha's armour and marks them as an open heretic.",
			"A Mote of Vice" = "Conjures five random bottles of alcohol and five random smokes or powders.",
		),
	)

/datum/book_entry/miracles/graggar
	name = "Graggar"
	chapter_order = 14
	patron_type = /datum/patron/inhumen/graggar
	rituals = list(
		/obj/structure/ritualcircle/graggar = list(
			"Rite of Armaments" = "Equips a follower with Graggar's arms and armour and marks them as an open heretic.",
			"War Ritual" = "Defiles a noble, an Inquisitor or a member of the Ten's clergy on the rune and calls forth a goblin invasion.",
			"Conversion" = "Converts a supplicant to Graggar and improves Athletics and Butchering.",
		),
	)

/datum/book_entry/miracles/matthios
	name = "Matthios"
	chapter_order = 15
	patron_type = /datum/patron/inhumen/matthios
	rituals = list(
		/obj/structure/ritualcircle/matthios = list(
			"Rite of Armaments" = "Equips a follower with gilded armour and a weapon of their choice and marks them as an open heretic.",
			"Defenestration" = "Strips a noble of their status in exchange for coins. Targeting the ruler, regent or an heir can plunge the land into darkness and bring hauntings.",
			"Conversion" = "Converts a supplicant to Matthios and improves Climbing, Lockpicking and Stealing.",
		),
	)

/datum/book_entry/miracles/zizo
	name = "Zizo"
	chapter_order = 16
	patron_type = /datum/patron/inhumen/zizo
	rituals = list(
		/obj/structure/ritualcircle/zizo = list(
			"Rite of Armaments" = "Equips a follower with darksteel arms and armour, grants lesser mending and marks them as an open heretic.",
			"Rite of the Dark Crystal" = "Creates a dark crystal for summoning skeletons and assigning them tasks.",
			"Conversion" = "Converts a supplicant to Zizo and improves Reading, Alchemy and Medicine.",
		),
	)

/datum/book_entry/miracles/psydon
	name = "Psydon"
	chapter_order = 18
	patron_type = /datum/patron/old_god
	rituals = list(
		/obj/structure/ritualcircle/psydon = list(
			"Conversion" = "Converts a supplicant to Psydon and lifts apostasy and excommunication.",
			"Admonishment" = "Transfers divine curses to the ritualist unless they belong to the Inquisition, in which case the curses are lifted. Can also cure lycanthropy or vampirism.",
			"Freedom" = "Strips the target of worn and held items, releases chastity devices and removes the mark of open heresy granted by ritual armour.",
		),
	)
