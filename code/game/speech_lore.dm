#define ASCENDANT_SPEECH_NAME_START "<span class='ascendant-speech-name' style='color:#ff6666'>"

// In-character speech glossary. Use lowercase keys and keep definitions public lore.
GLOBAL_LIST_INIT(speech_lore, list(
	"gorestar" = "Heretical term used when referring to the ascendant god Graggar.",
	"darkstar" = "Common way of referring to the apostate god Graggar.",
	"dark star" = "Common way of referring to the apostate god Graggar.",
	"grinning god" = "Heretical term used when referring to the Thief-God Matthios.",
	"purity afloat" = "Common greeting and departing phrase used by those of Psydonian worship.",
	"by the ten" = "A common oath invoking the ten gods of the Divine Pantheon.",
	"tennite" = "A follower of the Ten, the most widely worshipped gods in the realm.",
	"psydonite" = "A follower of Psydon, the Old God.",
	"psydon endures" = "A Psydonite affirmation that the Old God endures and that His followers should do the same.",
	"paradise awaits" = "A Psydonite expression of hope, often paired with “Purity afloat.”",
	"holy see" = "The Grenzelhoftian church that oversees the worship of the Ten.",
	"ascendants" = "Mortals who took divine power. Zizo rose first. Graggar, Matthios, and Baotha followed at the end of the Age of Light.",
	"gorebound star" = "A title for Graggar, the Ascendant god of conquest and slaughter.",
	"the manyfaced" = "A title for Matthios, the Ascendant god of theft and freedom.",
	"the necromantress" = "A title for Zizo, the Ascendant god of necromancy and ambition.",
	"comet syon" = "A comet central to the stories of Psydon and the rise of the Ascendants.",
	"psycross" = "A devotional cross carried or worn as a sign of faith.",
	"avantyne" = "A metal associated with Zizo and used to forge heretical weapons and armor.",
	"black rot" = "A dangerous plague associated with Pestra.",
	"gnoll" = "A hyena-like hunter associated with Graggar and the Great Hunt.",
	"verevolf" = "A person afflicted by Dendor’s Madness who takes the form of a wolf-beast.",
	"dendor's madness" = "The affliction that turns a person into a Verevolf, said to pass through a Verevolf’s bite.",
	"deadite" = "One of the undead, risen through the rot or raised by foul magic.",
	"dreamwalker" = "Someone caught in Abyssor’s dream realm who can glimpse the waking world and give shape to dreams.",
	"heretic" = "Someone accused of rejecting the teachings of the Holy See or worshipping the Ascendants.",
	"astrata" = "One of the Ten. Goddess of the sun, daylight, and order.",
	"noc" = "One of the Ten. God of the night, knowledge, magic, and secrets.",
	"dendor" = "One of the Ten. God of nature, beasts, and agriculture.",
	"treefather" = "A title for Dendor, the First Druid and god of nature, beasts, and agriculture.",
	"undermaiden" = "A title for Necra, Goddess of death, the afterlife, and rebirth.",
	"allfather" = "A title for Psydon, the Old God of life and creation.",
	"the carriageman" = "The man responsible for bringing the deceased to the afterlife after they pay the toll, associated with Necra the Goddess of death.",
	"abyssor" = "One of the Ten. God of the seas, dreams, and cleansing.",
	"ravox" = "One of the Ten. God of justice, battle, and righteous fury.",
	"necra" = "One of the Ten. Goddess of death, the afterlife, and rebirth.",
	"xylix" = "One of the Ten. Deity of trickery, freedom, inspiration, and fate.",
	"pestra" = "One of the Ten. Goddess of medicine, pestilence, and decay.",
	"malum" = "One of the Ten. God of craft, fire, ingenuity, and destruction.",
	"eora" = "One of the Ten. Goddess of love, family, and beauty.",
	"zizo" = "The first Ascendant, known as the Necromantress and the Archenemy. Her rise brought about the first act of necromancy.",
	"graggar" = "An Ascendant god of conquest, cruelty, and slaughter, known as the Gorebound Star.",
	"matthios" = "An Ascendant god of theft, greed, dragons, and freedom, known as the Manyfaced.",
	"baotha" = "An Ascendant goddess of hedonism, addiction, and heartbreak.",
	"psydon" = "The Old God of life and creation. His followers honor compassion and perseverance.",
	"avar" = "A land of mountains, steppe, and taiga, home to a great Psydonic kingdom.",
	"etrusca" = "A seafaring trade nation known for its island ports, cuisine, duellists, and vaqueros.",
	"ferentia" = "An island kingdom west of Grenzelhoft and Etrusca.",
	"grenzelhoft" = "An empire that houses the Holy See of the Ten and has endured devastating deadite hordes.",
	"gronn" = "A northern steppe where Graggarite warbands vie for dominance.",
	"hammerhold" = "A peninsula and neighboring isles home to the Witan and many jarldoms.",
	"kazengun" = "A distant island divided among three dynasties.",
	"naledi" = "An island homeland scarred by demons and the Ascendants, said to be the birthplace of the first magics.",
	"otava" = "A cold alpine kingdom regarded as the birthplace of the Psydonic faith and home of the Inquisition.",
	"underdark" = "A vast network of caverns beneath Grimoria, home to Dark Elves, Kobolds, and the city-state of Mercuriam.",
	"zybantium" = "A wealthy empire whose lands include many of the deserts of Ferentia.",
	"czwarteki" = "A commonwealth whose lords are served by mounted warriors called hussars.",
	"vakra" = "The land of the Lupianowy, where rival packlords contest territory.",
	"al-ashur" = "A desert realm whose crown and charters invoke Psydon and the Old Faith.",
	"new kingsfield" = "A frontier settlement governed by a Grand Viceroy or Vicereine.",
	"rockhill" = "A duchy of Ferentia known for its orchards, vintners, and herbalists. The wilds beyond its town include ancient woodlands, the Murderwood, the Terrorbog, and the Cursed Mire.",
	"rotwood vale" = "A Ferentian duchy centered on a valley at the edge of the kingdom’s fertile plains.",
	"keeper" = "A devotee of Pestra who tends the sick and studies disease in her name.",
	"inquisition" = "An Otavan order of Psydonites charged with rooting out heresy and warding off the darkness.",
	"inquisitor" = "A Psydonite entrusted with leading a local sect of the Inquisition.",
	"templar" = "A sworn warrior who guards the church and its clergy from heresy and creatures of the nite.",
	"grimoria" = "The world as it is now, born from the ruin of Psydonia.",
	"psydonia" = "The world before it shattered, when Psydon still walked among His creations.",
	"terrorbog" = "A vast, blighted bog where the dead are said to rise. Parts of it can be reached from Rockhill.",
	"murderwood" = "A woodland near Rockhill where travelers risk ambush by beasts and bandits.",
	"cursed mire" = "A sunken stretch of the Terrorbog near Rockhill, haunted by the dead and crawling with mire spiders.",
	"lux" = "The essence of life that Psydon bestowed upon the world.",
	"arcyne" = "The power mages draw on to work spells and enchantments.",
	"age of doubt" = "A name for the present age, when the Ten no longer walk among mortals and many question what lies ahead.",
	"age of light" = "The age when the Ten helped rebuild Grimoria and sometimes appeared in person to guide the faithful.",
	"diecian council of saints" = "The council of Psydon’s saints and demigods who later united as the Ten.",
	"archenemy" = "A name for Zizo, whose ascension brought necromancy into the world.",
	"great writ of ferentia" = "Exempts titled nobles from Crown taxes and fines in return for military service.",
	"golden bull of kingsfield" = "Limits the taxes and fines owed by burghers and residents. The burghers pledge to help fund the realm’s defense.",
	"covenant of noc & pestra" = "Sets minimum pay and limits poll tax for university and apothecary staff.",
	"covenant of noc and pestra" = "Sets minimum pay and limits poll tax for university and apothecary staff.",
	"zenitstadt concordat" = "Grants tax exemptions to Tennite clergy and recognized benefactors. The Church undertakes to shelter the poor and provide Templars for the realm’s defense.",
	"otavan accords" = "Grants the Otavan Inquisition tax exemptions and limited authority to try heresy in exchange for protecting the realm.",
	"indenture of war" = "Guarantees minimum pay for the realm’s soldiers.",
	"guild charter of arms" = "Recognizes the Guild of Arms as self-governing and limits its mercenaries’ poll tax in exchange for tribute.",
	"magna carta" = "Abolishes Crown taxes and levies while leaving fines in place. Subjects may offer tribute of their own accord.",
	"aasimar" = "A person of humen and angelic ancestry, often bearing visible signs of their celestial heritage.",
	"arachnid" = "A spiderlike people known for weaving silk homes in shaded forests and caverns.",
	"axian" = "A sharklike people with a long tradition of seafaring and maritime trade.",
	"critterkin" = "A small-statured people akin to Wild-Kin, with a wide variety of animal features.",
	"dark elf" = "An elven people also known as drow, long associated with the caverns of the Underdark.",
	"doll" = "A living porcelain construct, originally fashioned as a companion or ornament for wealthy households.",
	"drakian" = "A scaled people who trace their heritage to the dragons of old and closely guard their traditions.",
	"dwarf" = "A short, hardy people long associated with mountain fortresses and old traditions of craft and arms.",
	"elf" = "A long-lived, pointed-eared people. The elves most often seen on the surface are also called Wood-Elves.",
	"fluvian" = "A mothlike people often found in small traveling communities across Grimoria.",
	"gnome" = "A small folk of mixed dwarven and magical ancestry, known for their interest in artifice and the arcane.",
	"goblin" = "A small goblinoid people who often live in secluded tribes and are rarely welcomed in humen towns.",
	"half-elf" = "A person of mixed elven and humen ancestry.",
	"half elf" = "A person of mixed elven and humen ancestry.",
	"half-kin" = "A diverse people with animal features, often descended from unions between Beastvolk and humens or elves.",
	"half orc" = "A person of mixed orcish and humen ancestry.",
	"half-orc" = "A person of mixed orcish and humen ancestry.",
	"harpy" = "A feathered people with roots in the cliffs of Etrusca. Their origins are disputed.",
	"humen" = "One of the ancestral peoples of Psydonia, now found in many cultures across Grimoria.",
	"kobold" = "A small reptilian people often found in mountains and caverns, with longstanding ties to dragons and Drakians.",
	"lamia" = "A name for serpentfolk and other deepkin, including nagas and merfolk, often associated with Abyssor.",
	"lupian" = "A wolflike people of the northern lands, traditionally associated with Noc.",
	"metal construct" = "A living work of artifice fashioned from metal and animated by the arcyne.",
	"ooze" = "A living slime. Some can take a personlike shape and live among the other peoples of the realm.",
	"revenant" = "A person who has returned from death and retained their wits. Their origins are poorly understood.",
	"seelie" = "A small, mysterious fae folk with ties to the elements.",
	"sissean" = "A hardy reptilian people found in many lands and known for strong bonds with their kin.",
	"tabaxi" = "A tall, catlike people with long tails, retractable claws, and often spotted or striped fur.",
	"tiefling" = "A person of mixed mortal and demonic ancestry.",
	"venardine" = "A foxlike people, many of whom come from Vulpkheim near Hammerhold.",
	"wild-kin" = "A diverse people with animal features. Many trace their ancestry to early worshippers of Dendor.",
))

/proc/cmp_speech_lore_longest_first(first, second)
	return length(second) - length(first)

/proc/highlight_speech_lore(input)
	var/static/last_input
	var/static/last_output
	if(input == last_input)
		return last_output
	last_input = input
	last_output = render_speech_lore(input)
	return last_output

/// Match the visible text while keeping speech markup in its original order.
/proc/render_speech_lore(input)
	var/static/regex/markup = regex(@"<[^>]*>")
	var/static/regex/phrases
	if(!phrases)
		var/list/patterns = list()
		for(var/phrase in sortTim(GLOB.speech_lore.Copy(), /proc/cmp_speech_lore_longest_first))
			patterns += REGEX_QUOTE(phrase)
			var/encoded_phrase = html_encode(phrase)
			if(encoded_phrase != phrase)
				patterns += REGEX_QUOTE(encoded_phrase)
		// Only permit punctuation and whitespace at word boundaries. BYOND's
		// regex word classes do not recognize accented letters.
		var/ascii_delimiter = @"[\x01-\x2f\x3a-\x40\x5b-\x5e\x60\x7b-\x7f]"
		var/punctuation = "—|–|…|‘|’|“|”|«|»| "
		phrases = regex("(?:^|(?<=[ascii_delimiter])|[punctuation])([patterns.Join("|")])(?=$|[ascii_delimiter]|[punctuation])", "i")

	var/list/runs
	var/list/tags
	var/visible = input
	var/tag_at = markup.Find(input)
	if(tag_at)
		runs = list()
		tags = list()
		var/source_pos = 1
		while(tag_at)
			runs += copytext(input, source_pos, tag_at)
			tags += markup.match
			source_pos = tag_at + length(markup.match)
			tag_at = markup.Find(input, source_pos)
		runs += copytext(input, source_pos)
		visible = runs.Join()

	var/regex_start = phrases.Find(visible)
	if(!regex_start)
		return input
	if(!runs)
		runs = list(input)

	// Split a tooltip at existing tag boundaries so it never crosses a formatting tag.
	var/list/output = list()
	var/position = 1
	var/match_end = regex_start + length(phrases.match)
	var/match_at = match_end - length(phrases.group[1])
	for(var/i in 1 to runs.len)
		var/run_end = position + length(runs[i])
		while(match_at && match_at < run_end && position < run_end)
			var/part_start = max(position, match_at)
			var/part_end = min(run_end, match_end)
			output += copytext(visible, position, part_start)
			var/label = copytext(visible, part_start, part_end)
			var/key = LOWER_TEXT(phrases.group[1])
			var/definition = GLOB.speech_lore[key] || GLOB.speech_lore[html_decode(key)]
			var/label_start = "<span style='color:#e594b7'>"
			switch(key)
				if("zizo", "graggar", "matthios", "baotha")
					label_start = ASCENDANT_SPEECH_NAME_START
			output += SPAN_TOOLTIP(definition, "[label_start][label]</span>")
			position = part_end
			if(position == match_end)
				regex_start = phrases.Find(visible, position)
				match_end = regex_start ? regex_start + length(phrases.match) : 0
				match_at = match_end ? match_end - length(phrases.group[1]) : 0
		output += copytext(visible, position, run_end)
		if(i <= length(tags))
			output += tags[i]
		position = run_end
	return output.Join()

/// The glossary adds this markup only to understood Ascendant names in the rendered utterance.
/proc/has_ascendant_speech_highlight(message)
	return !!findtextEx(message, ASCENDANT_SPEECH_NAME_START)

#undef ASCENDANT_SPEECH_NAME_START
