//Speech verbs.


//Because of how classic keys work, we need to use a custom verb to show the typing indicator. 
//Otherwise when you press enter, it will open up the input box.
/mob/verb/say_typing_indicator()
	set name = "say_indicator"
	set hidden = TRUE
	set category = "IC"
	return open_say_input()

/mob/verb/say_second_voice_typing_indicator()
	set name = "say_second_voice_indicator"
	set hidden = TRUE
	set category = "IC"

	return open_say_input(use_second_voice = TRUE)

/mob/proc/get_second_voice_color()
	var/mob/living/carbon/human/human = src
	if(istype(human) && human.second_voice)
		return human.second_voice
	to_chat(src, span_info("I haven't decided on my second voice yet."))

/mob/proc/open_say_input(use_second_voice = FALSE)
	if(!client)
		return
	var/channel = get_say_hotkey_channel(use_second_voice)
	if(use_second_voice && channel != "say")
		return
	if(use_second_voice)
		var/mob/living/carbon/human/human = src
		if(!istype(human) || (!human.second_voice && !human.second_voice_bark))
			to_chat(src, span_info("I haven't decided on my second voice yet."))
			return
	var/client/input_client = client
	switch(channel)
		if("roundend")
			var/entry = input(src, "", "OOC (* or @ for local emotes)") as text|null
			if(!entry || QDELETED(input_client) || client != input_client || get_say_hotkey_channel() != channel)
				return
			entry = trimtext(entry)
			if(!entry || entry == "*" || entry == "@")
				return
			var/prefix = copytext_char(entry, 1, 2)
			if(prefix == "*" || prefix == "@")
				return send_say_message(entry, FALSE)
			return input_client.ooc(entry)
		if("ooc")
			winset(input_client, null, "command=OOC")
			return
		if("dsay")
			return input_client.get_dead_say()

	display_typing_indicator()
	var/mutable_appearance/indicator = typing_indicator_current
	var/message = input(src, "", use_second_voice ? "Say (Second Voice)" : "say") as text|null
	if(typing_indicator_current == indicator)
		clear_typing_indicator(length(message) ? "sent" : "closed input")
	if(!length(message) || client != input_client || get_say_hotkey_channel(use_second_voice) != channel)
		return
	return send_say_message(message, FALSE, use_second_voice)

/mob/proc/get_say_hotkey_channel(use_second_voice = FALSE)
	if(!use_second_voice && SSticker.current_state >= GAME_STATE_FINISHED && client?.prefs?.roundend_say_ooc && !isscryingeye(src))
		return (isliving(src) && stat != DEAD) ? "roundend" : "ooc"
	if(isnewplayer(src))
		return "ooc"
	if(is_deadchat_participant())
		return "dsay"
	return "say"

/mob/verb/say_verb(message as text)
	set name = "Say"
	set category = "IC"
	set hidden = 1

	return send_say_message(message)

/mob/proc/send_say_message(message, clear_indicator = TRUE, use_second_voice = FALSE)
	if(!length(message))
		return
	if(GLOB.say_disabled)	//This is here to try to identify lag problems
		to_chat(src, "<span class='danger'>Speech is currently admin-disabled.</span>")
		return
	if(clear_indicator)
		clear_typing_indicator("sent")		// clear it immediately!

	// Queue speech under load so the Master Controller can budget its cost.
	if(!QDELETED(src) && !TRY_QUEUE_VERB_FOR(VERB_CALLBACK(src, PROC_REF(deliver_say_message), message, use_second_voice), SSspeech_controller))
		deliver_say_message(message, use_second_voice)

/mob/proc/deliver_say_message(message, use_second_voice)
	if(use_second_voice)
		var/mob/living/carbon/human/human = src
		if(istype(human))
			human.say(message, voice_color = human.second_voice, bark_settings = human.second_voice_bark)
		return
	say(message)

///Whisper verb
/mob/verb/whisper_verb(message as text)
	set name = "Whisper"
	set hidden = 1

	if(GLOB.say_disabled)	//This is here to try to identify lag problems
		to_chat(usr, span_danger("Speech is currently admin-disabled."))
		return
	if(!QDELETED(src) && !TRY_QUEUE_VERB_FOR(VERB_CALLBACK(src, TYPE_PROC_REF(/mob, whisper), message), SSspeech_controller))
		whisper(message)

///whisper a message
/mob/proc/whisper(message, bubble_type, list/spans = list(), sanitize = TRUE, datum/language/language = null, ignore_spam = FALSE, forced = null, count_for_stats = TRUE)
	say(message, language, count_for_stats = count_for_stats) //only living mobs actually whisper, everything else just talks


/mob/verb/me_typing_indicator()
	set name = "me_indicator"
	set hidden = TRUE
	set category = "IC"
	return open_me_input()

/mob/verb/me_second_voice_typing_indicator()
	set name = "me_second_voice_indicator"
	set hidden = TRUE
	set category = "IC"

	var/voice_color = get_second_voice_color()
	if(voice_color)
		return open_me_input(voice_color)

/mob/proc/open_me_input(voice_color)
	var/client/input_client = client
	var/mutable_appearance/indicator = display_emote_typing_indicator()
	var/message = input(src, "", voice_color ? "Me (Second Voice)" : "me") as text|null
	// If they don't type anything just drop the message.
	if(typing_indicator_current == indicator)
		clear_typing_indicator(length(message) ? "sent" : "closed input")		// clear it immediately!
	if(!length(message) || client != input_client)
		return
	return send_me_message(message, FALSE, voice_color)

///The me emote verb
/mob/verb/me_verb(message as text)
	set name = "Me"
	set hidden = 1
	return send_me_message(message)

/mob/proc/send_me_message(message, clear_indicator = TRUE, voice_color)
#ifndef MATURESERVER
	return
#endif
	// If they don't type anything just drop the message.
	if(clear_indicator)
		clear_typing_indicator(length(message) ? "sent" : "closed input")
	if(!length(message))
		return
	if(GLOB.say_disabled)	//This is here to try to identify lag problems
		to_chat(src, span_danger("Speech is currently admin-disabled."))
		return
	message = trim(copytext_char(sanitize(message), 1, MAX_MESSAGE_LEN))
	message = accent_emote_quotes(message, src)
	message = parsemarkdown_basic(message, limited = TRUE, barebones = TRUE)
	if(check_subtler(message, FALSE))
		return
	if(!QDELETED(src) && !TRY_QUEUE_VERB_FOR(VERB_CALLBACK(src, PROC_REF(deliver_me_message), message, voice_color), SSspeech_controller))
		deliver_me_message(message, voice_color)

/mob/proc/deliver_me_message(message, voice_color)
	emote("me", 1, message, TRUE, custom_me = TRUE, voice_color = voice_color)

/mob/verb/me_big_verb_indicator()
	set name = "me_big_indicator"
	set hidden = 1

	var/client/input_client = client
	var/mutable_appearance/indicator = display_emote_typing_indicator()
	var/message = input(src, "", "me") as message|null
	// If they don't type anything just drop the message.
	if(typing_indicator_current == indicator)
		clear_typing_indicator(length(message) ? "sent" : "closed input")
	if(!length(message) || client != input_client)
		return
	return send_long_me_message(message, FALSE)

///The me emote verb
/mob/verb/me_big_verb(message as message)
	set name = "Me(big)"
	set hidden = 1
	return send_long_me_message(message)

/mob/proc/send_long_me_message(message, clear_indicator = TRUE)
#ifndef MATURESERVER
	return
#endif
	// If they don't type anything just drop the message.
	if(clear_indicator)
		clear_typing_indicator(length(message) ? "sent" : "closed input")
	if(!length(message))
		return
	if(GLOB.say_disabled)	//This is here to try to identify lag problems
		to_chat(src, span_danger("Speech is currently admin-disabled."))
		return

	var/static/regex/carriage_return = regex("\\r\\n?", "g")
	message = carriage_return.Replace(message, "\n")
	message = trim(copytext_char(html_encode(message), 1, MAX_MESSAGE_BIGME))
	message = accent_emote_quotes(message, src)
	message = parsemarkdown_basic(message, limited = TRUE, barebones = TRUE)
	if(check_subtler(message, FALSE))
		return
	src.emote("me",1,message,TRUE, custom_me = TRUE)

///The subtle emote verb
/mob/verb/subtle_verb()
	set name = "Subtle"
	set hidden = 1
#ifndef MATURESERVER
	return
#endif
	var/message = input(usr, "", "subtle") as text|null
	// If they don't type anything just drop the message.
	if(!length(message))
		return
	if(GLOB.say_disabled)
		to_chat(usr, span_danger("Speech is currently admin-disabled."))
		return
	message = trim(copytext_char(sanitize(message), 1, MAX_MESSAGE_LEN))
	message = accent_emote_quotes(message, usr)
	message = parsemarkdown_basic(message, limited = TRUE, barebones = TRUE)
	if(check_subtler(message, FALSE))
		return
	usr.emote("subtle", 1, message, TRUE, custom_me = TRUE)

///The subtle emote verb
/mob/verb/subtle_big_verb()
	set name = "Subtle(big)"
	set hidden = 1
#ifndef MATURESERVER
	return
#endif
	var/message = input(usr, "", "subtle") as message|null
	// If they don't type anything just drop the message.
	if(!length(message))
		return
	if(GLOB.say_disabled)
		to_chat(usr, span_danger("Speech is currently admin-disabled."))
		return

	message = trim(copytext_char(html_encode(message), 1, MAX_MESSAGE_LEN))
	message = accent_emote_quotes(message, usr)
	message = parsemarkdown_basic(message, limited = TRUE, barebones = TRUE)
	if(check_subtler(message, FALSE))
		return
	usr.emote("subtle", 1, message, TRUE, custom_me = TRUE)

///Speak as a dead person (ghost etc)
/mob/proc/say_dead(message)

	return // RTCHANGE

///Check if this message is an emote
/mob/proc/check_emote(message, forced)
	if(copytext_char(message, 1, 2) == "*")
		emote(copytext_char(message, 2), intentional = !forced, custom_me = TRUE)
		return 1

///Check if the mob has a hivemind channel
/mob/proc/hivecheck()
	return 0

///Check if the mob has a ling hivemind
/mob/proc/lingcheck()
	return LINGHIVE_NONE

/**
 * Get the mode of a message
 *
 * Result can be
 * * MODE_WHISPER (Quiet speech)
 * * MODE_HEADSET (Common radio channel)
 * * A department radio (lots of values here)
 */
/mob/proc/get_message_mode(message)
	var/key = copytext_char(message, 1, 2)
	if(key == "#")
		return MODE_WHISPER
	else if(key == ";")
		return MODE_HEADSET
	else if(key == "%")
		return MODE_SING
	else if(length(message) > 2 && (key in GLOB.department_radio_prefixes))
		var/key_symbol = LOWER_TEXT(copytext_char(message, 2, 3))
		return GLOB.department_radio_keys[key_symbol]
