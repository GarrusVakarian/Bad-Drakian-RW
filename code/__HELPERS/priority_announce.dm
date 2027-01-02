/// Render one plain-text passage with the same limited emphasis as spoken messages.
/proc/format_announcement_speech(text)
	// The parser restores dollar-prefixed placeholders even in speech mode.
	var/encoded_text = replacetext(html_encode(text), "$", "&#36;")
	var/formatted_text = parsemarkdown_basic(encoded_text, limited = TRUE, barebones = TRUE)
	return "<span style='font-weight: normal'>[formatted_text]</span>"

/proc/priority_announce(text, title = "", sound, type , mob/living/sender = null, mob/living/receiver = null, strip_html = TRUE, text_color = null, sound_volume = 100, speech_markdown = FALSE)
	if(!text)
		return

	var/announcement
	var/color_style = text_color ? " style='color:[text_color]'" : ""

	if (title && length(title) > 0)
		announcement += "<h1 class='alert'[color_style]>[title]</h1>"
	// strip_html defaults TRUE (legacy behavior). Charter broadcasts that carry long,
	// intentionally-formatted bodies pass FALSE so they aren't truncated at MAX_MESSAGE_LEN.
	if(speech_markdown)
		var/speech_text = strip_html ? STRIP_HTML_SIMPLE(text, MAX_MESSAGE_LEN) : copytext(text, 1, MAX_MESSAGE_LEN)
		var/formatted_text = format_announcement_speech(speech_text)
		announcement += "<br><span class='alert'[color_style]>[formatted_text]</span>"
	else if(strip_html)
		announcement += "<br><span class='alert'[color_style]>[STRIP_HTML_SIMPLE(text, MAX_MESSAGE_LEN)]</span>"
	else
		announcement += "<br><span class='alert'[color_style]>[text]</span>"

	if (sender)
		sender.log_talk(text, LOG_SAY, tag="priority announcement")
		message_admins("[ADMIN_LOOKUPFLW(sender)] has made a priority announcement.")

	var/s = sound(sound)
	for(var/mob/M in GLOB.player_list)
		if(!M.client || !M.can_hear())
			continue
		if(receiver && !(istype(M, receiver) || (sender && M == sender)))
			continue

		to_chat(M, announcement)
		if(sound && (M.client.prefs.toggles & SOUND_ANNOUNCEMENTS))
			M.playsound_local(M, s, sound_volume)

/proc/minor_announce(message, title = "", alert, speech_markdown = FALSE)
	if(!message)
		return

	var/body = speech_markdown ? format_announcement_speech(message) : html_encode(message)
	var/announcement = "<span class='big bold'><font color = purple>[html_encode(title)]</font color><BR>[body]</span><BR>"
	for(var/mob/M in GLOB.player_list)
		if(M.can_hear())
			to_chat(M, announcement)
			if(M.client.prefs.toggles & SOUND_ANNOUNCEMENTS)
				if(alert)
					M.playsound_local(M, 'sound/misc/alert.ogg', 100)
				else
					M.playsound_local(M, 'sound/misc/alert.ogg', 100)
