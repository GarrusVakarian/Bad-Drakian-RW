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
	"ascendants" = "The gods opposed to the Ten, including Zizo, Graggar, Matthios, and Baotha.",
	"gorebound star" = "A title for Graggar, the Ascendant god of conquest and slaughter.",
	"the manyfaced" = "A title for Matthios, the Ascendant god of theft and freedom.",
	"the necromantress" = "A title for Zizo, the Ascendant god of necromancy and ambition.",
	"comet syon" = "A comet central to the stories of Psydon and the rise of the Ascendants.",
	"psycross" = "A devotional cross carried or worn as a sign of faith.",
	"avantyne" = "A metal associated with Zizo and used to forge heretical weapons and armor.",
	"black rot" = "A dangerous plague associated with Pestra.",
	"gnoll" = "A hyena-like hunter associated with Graggar and the Great Hunt.",
	"verevolf" = "A person afflicted by Dendor’s Madness who takes the form of a wolf-beast.",
	"deadite" = "One of the undead, risen through the rot or raised by foul magic.",
	"heretic" = "Someone accused of rejecting the teachings of the Holy See or worshipping the Ascendants.",
	"noble" = "A person of recognized standing, by birth or by grant from a ruler.",
	"steward" = "A court officer who oversees the ruler’s treasury and manages the realm’s finances.",
	"duke" = "A high-ranking noble who rules a duchy.",
	"duchess" = "A woman who rules a duchy or holds the corresponding noble title.",
	"baron" = "A noble who governs a barony and owes fealty to a higher lord.",
	"baroness" = "A woman who governs a barony or holds the corresponding noble title.",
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
			var/definition = GLOB.speech_lore[lowertext(phrases.group[1])]
			output += SPAN_TOOLTIP(definition, "<span style='color:#e594b7'>[label]</span>")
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
