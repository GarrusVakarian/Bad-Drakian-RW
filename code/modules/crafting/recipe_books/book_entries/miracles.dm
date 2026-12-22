/datum/book_entry/miracles
	abstract_type = /datum/book_entry/miracles
	category = null
	var/patron_type

/datum/book_entry/miracles/overview
	name = "How devotion works"
	chapter_order = 1

/datum/book_entry/miracles/overview/inner_book_html(mob/user)
	return {"
		<p>Choose a god to see the blessings of their followers and the miracles their clergy can learn.</p>
		<h3>Traits and blessings</h3>
		<p>Worship grants passive traits. Some gods also grant languages, recipes or other blessings. Devotional traits require the listed tier.</p>
		<h3>Miracles</h3>
		<p>Orisons come before Tier 0. As your devotion progresses, higher tiers unlock more miracles. Your role can affect your starting tier, progression limit and how you learn miracles.</p>
		<p>Standard progression thresholds are [CLERIC_REQ_1] for Tier 1, [CLERIC_REQ_2] for Tier 2, [CLERIC_REQ_3] for Tier 3 and [CLERIC_REQ_4] for Tier 4.</p>
		<p>Each page shows base casting statistics. Skills, equipment and special effects can change them. Some miracles have extra costs or conditions.</p>
	"}

/datum/book_entry/miracles/proc/trait_line(trait, tier)
	var/description = GLOB.roguetraits[trait]
	if(!description && trait == TRAIT_EXTEROCEPTION)
		description = "I can recognize signs of hunger and thirst in others."
	var/label = html_encode(trait)
	if(!isnull(tier))
		label += " (Tier [tier])"
	if(!description)
		return "<p><strong>[label]</strong></p>"
	return "<p><strong>[label]</strong> — [html_encode(GLOB.html_tags.Replace(description, ""))]</p>"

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
		line += " — [html_encode(GLOB.html_tags.Replace(description, ""))]"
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
	return lines.Join()

/datum/book_entry/miracles/abyssor
	name = "Abyssor"
	chapter_order = 2
	patron_type = /datum/patron/divine/abyssor

/datum/book_entry/miracles/astrata
	name = "Astrata"
	chapter_order = 3
	patron_type = /datum/patron/divine/astrata

/datum/book_entry/miracles/dendor
	name = "Dendor"
	chapter_order = 4
	patron_type = /datum/patron/divine/dendor

/datum/book_entry/miracles/eora
	name = "Eora"
	chapter_order = 5
	patron_type = /datum/patron/divine/eora

/datum/book_entry/miracles/malum
	name = "Malum"
	chapter_order = 6
	patron_type = /datum/patron/divine/malum

/datum/book_entry/miracles/necra
	name = "Necra"
	chapter_order = 7
	patron_type = /datum/patron/divine/necra

/datum/book_entry/miracles/noc
	name = "Noc"
	chapter_order = 8
	patron_type = /datum/patron/divine/noc

/datum/book_entry/miracles/pestra
	name = "Pestra"
	chapter_order = 9
	patron_type = /datum/patron/divine/pestra

/datum/book_entry/miracles/ravox
	name = "Ravox"
	chapter_order = 10
	patron_type = /datum/patron/divine/ravox

/datum/book_entry/miracles/xylix
	name = "Xylix"
	chapter_order = 11
	patron_type = /datum/patron/divine/xylix

/datum/book_entry/miracles/baotha
	name = "Baotha"
	chapter_order = 13
	patron_type = /datum/patron/inhumen/baotha

/datum/book_entry/miracles/graggar
	name = "Graggar"
	chapter_order = 14
	patron_type = /datum/patron/inhumen/graggar

/datum/book_entry/miracles/matthios
	name = "Matthios"
	chapter_order = 15
	patron_type = /datum/patron/inhumen/matthios

/datum/book_entry/miracles/zizo
	name = "Zizo"
	chapter_order = 16
	patron_type = /datum/patron/inhumen/zizo

/datum/book_entry/miracles/psydon
	name = "Psydon"
	chapter_order = 18
	patron_type = /datum/patron/old_god
