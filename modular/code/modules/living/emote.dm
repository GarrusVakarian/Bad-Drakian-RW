/datum/emote/living/subtle
	key = "subtle"
	key_third_person = "subtleemote"
#ifdef MATURESERVER
	message_param = "%t"
#endif

/datum/emote/living/subtle/can_run_emote(mob/user, status_check, intentional)
	. = ..() && intentional

/datum/emote/living/subtle/run_emote(mob/user, params, type_override = null, intentional = FALSE)
	if(!can_run_emote(user, TRUE, intentional))
		return FALSE
	if(is_banned_from(user.ckey, "Emote"))
		to_chat(user, "<span class='boldwarning'>I cannot send custom emotes (banned).</span>")
		return FALSE
	else if(QDELETED(user))
		return FALSE
	else if(user.client && user.client.prefs.muted & MUTE_IC)
		to_chat(user, "<span class='boldwarning'>I cannot send IC messages (muted).</span>")
		return FALSE
	// Emote datums are shared. Never retain another sender's private text.
	if(!params)
		var/client/writer = user.client
		params = copytext(sanitize(input(user, "What does your character subtly do?") as text|null), 1, MAX_MESSAGE_LEN)
		if(!params || QDELETED(user) || !writer || user.client != writer)
			return FALSE

	user.log_message("SUBTLE - " + params, LOG_EMOTE)
	user.do_subtle_emote(params)
	return TRUE

/// Use the same names as the Blindness hover text, both in the picker and on receipt.
/mob/proc/emote_display_name(mob/person, list/choices)
	var/display_name = "[person]"
	if(src != person && HAS_TRAIT(src, TRAIT_BLIND_SENSES))
		SEND_SIGNAL(src, COMSIG_MOB_PERCEIVE_NAME, person, &display_name)
	if(choices)
		// Distinguish identical descriptions without sending mob names to the picker.
		display_name = "[length(choices) + 1]. [display_name]"
		choices[display_name] = person
	return display_name

/mob/proc/do_subtle_emote(message)
	message = replacetext(message, regex("(?:\\r\\n?|\\n)", "g"), "<br>")
	var/distance = 4
	var/list/ghostless = get_hearers_in_view(distance, src)
	var/list/mobsinview = list()
	var/list/anonymous_choices = HAS_TRAIT(src, TRAIT_BLIND_SENSES) ? list() : null
	var/list/mobspickable = list("1-Tile Range", "Same Tile")
	for(var/mob/living/L in ghostless)
		if(L.stat < DEAD && L != src)
			mobsinview += L
			if(!L.rogue_sneaking && L.name != "Unknown") // do not let hidden/unknown targets be added to list
				mobspickable += anonymous_choices ? emote_display_name(L, anonymous_choices) : L
	var/client/chooser = client
	var/choice = input(src, "Pick a target?", "Subtle Emote") in mobspickable
	if(QDELETED(src) || !chooser || client != chooser || isnull(choice))
		return
	to_chat(src, "<i><b>[src]</b> [message]</i>")

	var/turf/user_loc = get_turf(src)
	var/user_chat_z = get_chat_z()
	if(choice == "1-Tile Range")
		distance = 1
	else if(choice == "Same Tile")
		distance = 0
	else // we picked a target
		var/mob/living/target = anonymous_choices ? anonymous_choices[choice] : choice
		if(!isliving(target) || QDELETED(target)) // mob has since been deleted/destroyed, skip
			to_chat(src, span_boldwarning("The subtle emote target no longer exists, try again."))
			return
		if(!target.rogue_sneaking && target.name != "Unknown" && target.can_receive_subtle_emote(user_loc, user_chat_z, distance) && (target in get_hearers_in_view(distance, src)))
			to_chat(target, "<i><b>[target.emote_display_name(src)]</b> [message]</i>")
			target.playsound_local(target, 'sound/misc/subtle_emote.ogg', 100)
		else
			to_chat(src, span_boldwarning("The subtle emote target moved out of view, try again."))
		return

	if(!mobsinview.len) // nobody to target, don't test distance
		return
	mobsinview &= get_hearers_in_view(distance, src)
	for(var/mob/living/L in mobsinview)
		if(L.can_receive_subtle_emote(user_loc, user_chat_z, distance))
			to_chat(L, "<i><b>[L.emote_display_name(src)]</b> [message]</i>")
			L.playsound_local(L, 'sound/misc/subtle_emote.ogg', 100)

/// Recheck a recipient's location after the target picker closes.
/mob/living/proc/can_receive_subtle_emote(turf/sender_turf, sender_chat_z, distance)
	if(QDELETED(src) || stat >= DEAD || !sender_turf || get_chat_z() != sender_chat_z)
		return FALSE
	var/turf/recipient_turf = get_turf(src)
	return recipient_turf && get_dist(recipient_turf, sender_turf) <= distance
