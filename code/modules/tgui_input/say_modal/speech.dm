/datum/tgui_say
	var/mob/speaker
	var/channel
	var/second_voice
	var/mutable_appearance/indicator

/datum/tgui_say/proc/begin(requested_channel, voice)
	if(!client || client.prefs.legacy_byond_dialog)
		return FALSE
	if(!available)
		if(window_open)
			dismiss()
		if(window.status != TGUI_WINDOW_LOADING)
			initialize()
		return FALSE
	if(window_open)
		if(speaker == client.mob && channel == requested_channel && second_voice == voice)
			if(acknowledged)
				acknowledged = FALSE
				show_editor()
				addtimer(CALLBACK(src, PROC_REF(check_open), serial), 1 SECONDS)
			return TRUE
		// Switching channels keeps the previous draft inside the same browser.
		if(speaker == client.mob)
			finish()
		else
			dismiss()
	speaker = client.mob
	channel = requested_channel
	second_voice = voice
	serial++
	window_open = TRUE
	acknowledged = FALSE
	retrying = FALSE
	var/mutable_appearance/previous_indicator = speaker.typing_indicator_current
	if(channel == SAY_CHANNEL)
		speaker.display_typing_indicator()
	else if(channel == ME_CHANNEL)
		speaker.display_emote_typing_indicator()
	else if(channel == LOOC_CHANNEL || channel == LOOC_WP_CHANNEL || channel == SLOOC_CHANNEL)
		speaker.display_looc_typing_indicator()
	// Leave any reused command bar or native prompt indicator under its original owner.
	if(speaker.typing_indicator_current != previous_indicator)
		indicator = speaker.typing_indicator_current
	if(!window.is_ready() || window.fatally_errored || client.tgui_windows[window.id] != window)
		check_open(serial)
	else
		show_editor()
		addtimer(CALLBACK(src, PROC_REF(check_open), serial), 1 SECONDS)
	return TRUE

/datum/tgui_say/proc/finish(entry)
	if(!window_open)
		return
	window_open = FALSE
	var/mob/sender = speaker
	speaker = null
	if(!QDELETED(sender) && indicator && sender.typing_indicator_current == indicator)
		sender.clear_typing_indicator(length(entry) ? "sent" : "closed input")
	indicator = null
	if(!istext(entry) || !length(trim(entry)) || length_char(entry) >= MAX_MESSAGE_LEN)
		return
	if(QDELETED(sender) || sender.client != client || client.mob != sender)
		return
	switch(channel)
		if(SAY_CHANNEL)
			if(sender.get_say_hotkey_channel() == "say")
				sender.send_say_message(entry, FALSE, second_voice)
		if(ME_CHANNEL)
			sender.send_me_message(entry, FALSE, second_voice)
		if(LOOC_CHANNEL, LOOC_WP_CHANNEL)
			client.do_looc(entry, channel == LOOC_WP_CHANNEL)
		if(SLOOC_CHANNEL)
			client.do_subtlelooc(entry)
		if(ADMIN_CHANNEL)
			if(client.holder)
				client.admin_say(entry)
