/datum/book_entry/glossary
	name = "Glossary"
	category = null

/datum/book_entry/glossary/inner_book_html(mob/user)
	var/list/entries = list("<dl>")
	for(var/term in sortList(GLOB.speech_lore))
		entries += "<dt><strong>[html_encode(capitalize(term))]</strong></dt>"
		entries += "<dd>[html_encode(GLOB.speech_lore[term])]</dd>"
	entries += "</dl>"
	return entries.Join()
