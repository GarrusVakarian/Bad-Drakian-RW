// Emote battle verb
/client/verb/emotebattle()
	set name = "Emote Battle"
	set desc = "Ask another player to engage in an emoted fight."
	set category = "OOC"
	do_emotebattle()

// Asks another player to do an emoted-out battle.
/client/proc/do_emotebattle()
	if(!mob)
		return

	if(!holder && istype(mob, /mob/dead/new_player))
		to_chat(src, span_danger("I cannot ask someone while in the lobby. Join the round first."))
		return

	var/mob/S = mob
	var/s_name = S.name
	var/s_ckey = ckey
	var/distance = 4
	var/list/hearers = get_hearers_in_view(distance, S)
	var/list/recipient_choices = list()
	var/recipient_admin_label

	// L.client, so NPCs and disconnected bodies stay out of the picker
	for(var/mob/living/L in hearers)
		if(L.client && L.stat < DEAD && L != S)
			if(!L.rogue_sneaking && L.name != "Unknown")
				recipient_choices += L

	var/recipient_choice = input(src, "Pick a target.", "Emote Battle") in recipient_choices
	if(!recipient_choice || QDELETED(S) || mob != S)
		return

	// mob.log_talk(msg, LOG_LOOC)	// Maybe add some logging here at some point.

	var/mob/living/target = recipient_choice
	if(!istype(target) || QDELETED(target) || target.stat == DEAD || !target.client)
		to_chat(src, span_boldwarning("The emote battle target is no longer available, try again."))
		return

	if(target.ckey)
		recipient_admin_label = "[target.name] ([target.ckey])"
	else
		recipient_admin_label = target.name

	var/list/seen = list()
	var/client/target_client = target?.client
	if(target.z != S.z || get_dist(get_turf(target), get_turf(S)) > distance)
		to_chat(src, span_boldwarning("The emote battle target moved out of view, try again."))
		return

	if(!target_client)
		return

	var/accepted = tgui_alert(target, "[S.name] wants to fight using emotes. Do you agree?", "Emote Battle", list("No", "Yes!"), 10 SECONDS)

	if(!accepted || accepted == "No")
		to_chat(target_client, span_warning("You have declined an emote battle from [S.name]."))
		to_chat(src, span_warning("[target.name] has declined your emote battle."))
		for(var/client/C in GLOB.admins)
			if(seen[C] || !(C.prefs.admin_chat_toggles & CHAT_ADMINLOOC) || !(C.prefs.chat_toggles & CHAT_OOC))
				continue
			to_chat(C, "<font color='#2F74A8'>[recipient_admin_label] declined an emote battle from [s_name] ([s_ckey]).</font>")

		return

	to_chat(target_client, span_notice("You have accepted an emote battle from [S.name]!"))
	to_chat(src, span_notice("[target.name] has accepted your emote battle!"))

	for(var/client/C in GLOB.admins)
		if(seen[C] || !(C.prefs.admin_chat_toggles & CHAT_ADMINLOOC) || !(C.prefs.chat_toggles & CHAT_OOC))
			continue
		to_chat(C, "<font color='#2F74A8'>[recipient_admin_label] accepted an emote battle from [s_name] ([s_ckey]).</font>")

