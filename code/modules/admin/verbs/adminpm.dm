#define IRCREPLYCOUNT 2


//allows right clicking mobs to send an admin PM to their client, forwards the selected mob's client to cmd_admin_pm
/client/proc/cmd_admin_pm_context(mob/M in GLOB.mob_list)
	set category = null
	set name = "Admin PM Mob"
	if(!holder)
		to_chat(src, span_danger("Error: Admin-PM-Context: Only administrators may use this command."))
		return
	if( !ismob(M) || !M.client )
		return
	cmd_admin_pm(M.client,null)
	SSblackbox.record_feedback("tally", "admin_verb", 1, "Admin PM Mob") //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!

//shows a list of clients we could send PMs to, then forwards our choice to cmd_admin_pm
/client/proc/cmd_admin_pm_panel()
	set category = "-Admin-"
	set name = "Admin PM"
	if(!holder)
		to_chat(src, span_danger("Error: Admin-PM-Panel: Only administrators may use this command."))
		return
	var/list/client/targets[0]
	for(var/client/T)
		if(T.mob)
			if(isnewplayer(T.mob))
				targets["(New Player) - [T]"] = T
			else if(isobserver(T.mob))
				targets["[T.mob.name](Ghost) - [T]"] = T
			else
				targets["[T.mob.real_name](as [T.mob.name]) - [T]"] = T
		else
			targets["(No Mob) - [T]"] = T
	var/target = input(src,"To whom shall we send a message?","Admin PM",null) as null|anything in sortList(targets)
	cmd_admin_pm(targets[target],null)
	SSblackbox.record_feedback("tally", "admin_verb", 1, "Admin PM") //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!

/client/proc/cmd_ahelp_reply(whom, datum/admin_help/AH)
	if(prefs.muted & MUTE_ADMINHELP)
		to_chat(src, span_danger("Error: Admin-PM: You are unable to use admin PM-s (muted)."))
		return
	var/client/C
	if(istext(whom))
		if(cmptext(copytext(whom,1,2),"@"))
			whom = findStealthKey(whom)
		C = GLOB.directory[whom]
	else if(istype(whom, /client))
		C = whom
	if(!C)
		if(holder)
			to_chat(src, span_danger("Error: Admin-PM: Client not found."))
		return

	if(!AH || C.current_ticket != AH || AH.state != AHELP_ACTIVE)
		to_chat(src, span_notice("That ticket is no longer active."))
		return
	message_admins("[key_name_admin(src)] has started replying to [key_name_admin(C, 0, 0)]'s admin help.")
	var/msg = input(src,"Message:", "Private message to [C.holder?.fakekey ? "an Administrator" : key_name(C, 0, 0)].") as message|null
	if (!msg)
		message_admins("[key_name_admin(src)] has cancelled their reply to [key_name_admin(C, 0, 0)]'s admin help.")
		return
	if(!src || !check_rights_for(src, R_AHELP))
		return
	if(!C || !AH || C.current_ticket != AH || AH.state != AHELP_ACTIVE)
		to_chat(src, span_notice("That ticket is no longer active. Message: [sanitize_preserve_newlines(msg)]"))
		return
	cmd_admin_pm(C, msg, AH)

/datum/browser/modal/admin_pm
	no_close_movement = TRUE
	var/client/sender

/datum/browser/modal/admin_pm/New(client/admin, recipient_name)
	var/static/next_id = 0
	..(admin.mob, "adminpm[++next_id]", "Private message to [recipient_name].", Timeout = 0)
	sender = admin

/datum/browser/modal/admin_pm/proc/compose()
	winclone(sender, "admin_pm_editor", window_id)
	winset(sender, "[window_id].pm_ok", "command=\".admin-pm-choice 1 [window_id]\"")
	winset(sender, "[window_id].pm_silent", "command=\".admin-pm-choice 2 [window_id]\"")
	winset(sender, "[window_id].pm_cancel", "command=\".admin-pm-choice 0 [window_id]\"")
	winset(sender, window_id, list("title" = title, "on-close" = ".admin-pm-choice 0 [window_id]", "is-visible" = "true"))
	winset(sender, "[window_id].pm_message", "focus=true")
	opentime = world.time
	wait()
	if(sender?.holder && selectedbutton)
		. = winget(sender, "[window_id].pm_message", "text")
	close()

/datum/browser/modal/admin_pm/close()
	opentime = 0
	if(sender)
		winset(sender, window_id, "parent=none")
		sender = null

/client/verb/admin_pm_choice(choice as num, editor_id as text)
	set hidden = TRUE
	set name = ".admin-pm-choice"

	for(var/datum/browser/modal/admin_pm/editor in waiting_browser_modals)
		if(editor.window_id != editor_id || !editor.opentime || editor.selectedbutton)
			continue
		if(holder && (choice == 1 || choice == 2))
			editor.selectedbutton = choice
		else
			editor.close()
		return

//takes input from cmd_admin_pm_context, cmd_admin_pm_panel or /client/Topic and sends them a PM.
//Fetching a message if needed. src is the sender and C is the target client
/client/proc/cmd_admin_pm(whom, msg, datum/admin_help/target_ticket = null)
	if(prefs.muted & MUTE_ADMINHELP)
		to_chat(src, span_danger("Error: Admin-PM: You are unable to use admin PM-s (muted)."))
		return

	if(!holder && !current_ticket)	//no ticket? https://www.youtube.com/watch?v=iHSPf6x1Fdo
		to_chat(src, span_danger("I can no longer reply to this ticket, please open another one by using the Adminhelp verb if need be."))
		to_chat(src, span_notice("Message: [sanitize_preserve_newlines(msg)]"))
		return

	var/datum/admin_help/reply_ticket = current_ticket
	var/client/recipient
	var/silent_pm = FALSE
	var/irc = 0
	if(istext(whom))
		if(cmptext(copytext(whom,1,2),"@"))
			whom = findStealthKey(whom)
		if(whom == "IRCKEY")
			irc = 1
		else
			recipient = GLOB.directory[whom]
	else if(istype(whom, /client))
		recipient = whom


	if(irc)
		if(!ircreplyamount)	//to prevent people from spamming irc
			return
		if(!msg)
			msg = input(src,"Message:", "Private message to Administrator") as message|null

		if(!src || !msg || !ircreplyamount || (prefs.muted & MUTE_ADMINHELP))
			return
		if(!reply_ticket || current_ticket != reply_ticket || reply_ticket.state != AHELP_ACTIVE)
			to_chat(src, span_notice("That ticket is no longer active. Message: [sanitize_preserve_newlines(msg)]"))
			return
		if(holder)
			to_chat(src, span_danger("Error: Use the admin IRC channel, nerd."))
			return


	else
		if(!recipient)
			if(holder)
				to_chat(src, span_danger("Error: Admin-PM: Client not found."))
				if(msg)
					to_chat(src, msg)
				return
			else
				if(msg)
					send_ticket_reply(reply_ticket, msg)
				else
					to_chat(src, span_notice("That administrator is offline. Reply through View Ticket."))
				return

		if(!msg)
			var/datum/admin_help/original_ticket = recipient.current_ticket
			var/staff_pm = holder && recipient.holder
			if(holder && !recipient.holder)
				var/datum/browser/modal/admin_pm/editor = new(src, key_name(recipient, 0, 0))
				msg = editor.compose()
				silent_pm = editor.selectedbutton == 2
				qdel(editor)
				if(!src || !holder)
					return
			else
				msg = input(src,"Message:", "Private message to [recipient.holder?.fakekey ? "an Administrator" : key_name(recipient, 0, 0)].") as message|null
			msg = trim(msg)
			if(!msg)
				return

			if(prefs.muted & MUTE_ADMINHELP)
				to_chat(src, span_danger("Error: Admin-PM: You are unable to use admin PM-s (muted)."))
				return

			if(staff_pm && (!holder || !recipient?.holder))
				return
			if(holder && !staff_pm && original_ticket && (!recipient || recipient.current_ticket != original_ticket || original_ticket.state != AHELP_ACTIVE))
				to_chat(src, span_notice("That ticket is no longer active. Message: [sanitize_preserve_newlines(msg)]"))
				return
			if(!holder && (!reply_ticket || current_ticket != reply_ticket || reply_ticket.state != AHELP_ACTIVE))
				to_chat(src, span_notice("That ticket is no longer active."))
				to_chat(src, span_notice("Message: [sanitize_preserve_newlines(msg)]"))
				return
			if(!recipient)
				if(holder)
					to_chat(src, span_danger("Error: Admin-PM: Client not found."))
				else
					send_ticket_reply(reply_ticket, msg)
				return

	if (src.handle_spam_prevention(msg,MUTE_ADMINHELP))
		return

	//clean the message if it's not sent by a high-rank admin
	var/allow_html = check_rights_for(src, R_SERVER|R_DEBUG) && !irc
	if(!allow_html)
		msg = trim(sanitize_preserve_newlines(copytext(msg,1,MAX_MESSAGE_LEN)))
		if(!msg)
			return

	var/ticket_message = allow_html ? sanitize_preserve_newlines(msg) : msg
	var/rawmsg = msg

	//if(holder)
		//msg = emoji_parse(msg)

	var/keywordparsedmsg = keywords_lookup(msg)

	if(irc)
		to_chat(src, type = MESSAGE_TYPE_ADMINPM, html = span_notice("PM to-<b>Admins</b>: <span class='linkify'>[rawmsg]</span>"))
		var/datum/admin_help/AH = admin_ticket_log(src, "<font color='red'>Reply PM from-<b>[key_name(src, TRUE, TRUE)]</b> to <i>IRC</i>: [keywordparsedmsg]</font>")
		AH?.add_pm(src, msg)
		ircreplyamount--
		send2irc("[AH ? "#[AH.id] " : ""]Reply: [ckey]", rawmsg)
	else
		if(recipient.holder)
			if(holder)	//both are admins
				to_chat(recipient, type = MESSAGE_TYPE_ADMINPM, html = span_danger("Admin PM from-<b>[key_name(src, recipient, 1)]</b>: <span class='linkify'>[keywordparsedmsg]</span>"))
				to_chat(src, type = MESSAGE_TYPE_ADMINPM, html = span_notice("Admin PM to-<b>[key_name(recipient, src, 1)]</b>: <span class='linkify'>[keywordparsedmsg]</span>"))

				// Keep ordinary staff PMs in the private logs. Only a ticket reply belongs in chat.
				var/interaction_message = "<font color='purple'>PM from-<b>[key_name(src, recipient, 1)]</b> to-<b>[key_name(recipient, src, 1)]</b>: [keywordparsedmsg]</font>"
				admin_ticket_log(src, interaction_message)
				if(recipient != src)
					admin_ticket_log(recipient, interaction_message)
				if(target_ticket && target_ticket == recipient.current_ticket && target_ticket.state == AHELP_ACTIVE)
					target_ticket.add_pm(src, ticket_message)

			else		//recipient is an admin but sender is not
				var/replymsg = "Reply PM from-<b>[key_name(src, recipient, 1)]</b>: <span class='linkify'>[keywordparsedmsg]</span>"
				// Store the player text without the admin-only links from keywords_lookup.
				reply_ticket.AddInteraction("<font color='red'>[reply_ticket.initiator_key_name]: [msg]</font>")
				admin_ticket_log(src, "<font color='red'>[replymsg]</font>")
				to_chat(recipient, type = MESSAGE_TYPE_ADMINPM, html = span_danger("[replymsg]"))
				to_chat(src, type = MESSAGE_TYPE_ADMINPM, html = span_notice("PM to-<b>Admins</b>: <span class='linkify'>[msg]</span>"))

			//play the receiving admin the adminhelp sound (if they have them enabled)
			if(recipient.prefs.toggles & SOUND_ADMINHELP)
				SEND_SOUND(recipient, sound('sound/blank.ogg'))

		else if(holder)	//sender is an admin but recipient is not. Do BIG RED TEXT
			var/datum/admin_help/created_ticket
			if(!recipient.current_ticket)
				created_ticket = new /datum/admin_help(ticket_message, recipient, TRUE, src)
			else
				created_ticket = recipient.current_ticket
				created_ticket.add_pm(src, ticket_message)

			to_chat(recipient, type = MESSAGE_TYPE_ADMINPM, html = "<font color='red' size='4'><b>-- Administrator private message --</b></font>")
			to_chat(recipient, type = MESSAGE_TYPE_ADMINPM, html = span_adminsay("Admin PM from-<b>[key_name(src, recipient, 0)]</b>: <span class='linkify'>[msg]</span>"))
			// Provide explicit ticket controls for the new ticket system
			if(!QDELETED(created_ticket))
				to_chat(recipient, type = MESSAGE_TYPE_ADMINPM, html = span_adminsay("<i><a href='?viewticket=1'>View ticket</a> | <a href='?replyticket=1;ticket_id=[created_ticket.id]'>Quick reply</a></i>"))
			to_chat(src, type = MESSAGE_TYPE_ADMINPM, html = span_notice("Admin PM to-<b>[key_name(recipient, src, 1)]</b>: <span class='linkify'>[msg]</span>"))

			admin_ticket_log(recipient, "<font color='purple'>PM From [key_name_admin(src)]: [keywordparsedmsg]</font>")

			if(!silent_pm)
				SEND_SOUND(recipient, sound('sound/adminhelp.ogg'))

			//AdminPM popup for ApocStation and anybody else who wants to use it. Set it with POPUP_ADMIN_PM in config.txt ~Carn
			if(!QDELETED(created_ticket) && CONFIG_GET(flag/popup_admin_pm))
				INVOKE_ASYNC(recipient, PROC_REF(popup_admin_pm), src, msg, created_ticket)

			// Open the admin ticket panel with this ticket pre-selected for the sender,
			// so admins always see their own (admin-facing) view and not the player's chat.
			if(!QDELETED(created_ticket) && usr)
				GLOB.ahelp_tickets.selected_tickets[usr.ckey] = created_ticket.id
				GLOB.ahelp_tickets.ui_interact(usr)

		else		//neither are admins
			to_chat(src, span_danger("Error: Admin-PM: Non-admin to non-admin PM communication is forbidden."))
			return

	if(irc)
		log_admin_private("PM: [key_name(src)]->IRC: [rawmsg]")
		for(var/client/X in GLOB.admins)
			to_chat(X, type = MESSAGE_TYPE_ADMINPM, html = span_notice("<B>PM: [key_name(src, X, 0)]-&gt;IRC:</B> [keywordparsedmsg]"))
	else
		window_flash(recipient, ignorepref = TRUE)
		log_admin_private("PM: [key_name(src)]->[key_name(recipient)]: [rawmsg]")
		//we don't use message_admins here because the sender/receiver might get it too
		for(var/client/X in GLOB.admins)
			if(X.key!=key && X.key!=recipient.key)	//check client/X is an admin and isn't the sender or recipient
				to_chat(X, type = MESSAGE_TYPE_ADMINPM, html = span_notice("<B>PM: [key_name(src, X, 0)]-&gt;[key_name(recipient, X, 0)]:</B> [keywordparsedmsg]") )

/client/proc/send_ticket_reply(datum/admin_help/reply_ticket, msg)
	if(!reply_ticket || current_ticket != reply_ticket || reply_ticket.state != AHELP_ACTIVE)
		to_chat(src, span_notice("That ticket is no longer active."))
		return
	if(GLOB.say_disabled || (prefs.muted & MUTE_ADMINHELP))
		to_chat(src, span_danger("You cannot send adminhelps right now."))
		return
	if(handle_spam_prevention(msg, MUTE_ADMINHELP))
		return
	msg = sanitize_preserve_newlines(trim(msg))
	if(msg)
		reply_ticket.MessageNoRecipient(msg, FALSE)
		reply_ticket.TimeoutVerb()

/client/proc/popup_admin_pm(client/sender, msg, datum/admin_help/reply_ticket)
	if(!sender || !reply_ticket || current_ticket != reply_ticket)
		return
	var/reply = input(src, msg, "Admin PM from-[key_name_ahelp(sender)]", "") as message|null
	if(!src || !reply)
		return
	if(!reply_ticket || current_ticket != reply_ticket || reply_ticket.state != AHELP_ACTIVE)
		to_chat(src, span_notice("That ticket is no longer active."))
		return
	// The popup was opened by staff. Attribute the reply to the player in AddInteraction.
	usr = mob
	if(sender?.holder)
		cmd_admin_pm(sender, reply)
	else
		send_ticket_reply(reply_ticket, reply)

#define IRC_AHELP_USAGE "Usage: ticket <close|resolve|icissue|reject|reopen \[ticket #\]|list>"
/proc/IrcPm(target,msg,sender)
	target = ckey(target)
	var/client/C = GLOB.directory[target]

	var/datum/admin_help/ticket = C ? C.current_ticket : GLOB.ahelp_tickets.CKey2ActiveTicket(target)
	var/compliant_msg = trim(LOWER_TEXT(msg))
	var/irc_tagged = "[sender](IRC)"
	var/list/splits = splittext(compliant_msg, " ")
	if(splits.len && splits[1] == "ticket")
		if(splits.len < 2)
			return IRC_AHELP_USAGE
		switch(splits[2])
			if("close")
				if(ticket)
					ticket.Close(irc_tagged)
					return "Ticket #[ticket.id] successfully closed"
			if("resolve")
				if(ticket)
					ticket.Resolve(irc_tagged)
					return "Ticket #[ticket.id] successfully resolved"
			if("icissue")
				if(ticket)
					ticket.ICIssue(irc_tagged)
					return "Ticket #[ticket.id] successfully marked as IC issue"
			if("reject")
				if(ticket)
					ticket.Reject(irc_tagged)
					return "Ticket #[ticket.id] successfully rejected"
			if("reopen")
				if(ticket)
					return "Error: [target] already has ticket #[ticket.id] open"
				var/fail = splits.len < 3 ? null : -1
				if(!isnull(fail))
					fail = text2num(splits[3])
				if(isnull(fail))
					return "Error: No/Invalid ticket id specified. [IRC_AHELP_USAGE]"
				var/datum/admin_help/AH = GLOB.ahelp_tickets.TicketByID(fail)
				if(!AH)
					return "Error: Ticket #[fail] not found"
				if(AH.initiator_ckey != target)
					return "Error: Ticket #[fail] belongs to [AH.initiator_ckey]"
				AH.Reopen()
				return "Ticket #[ticket.id] successfully reopened"
			if("list")
				var/list/tickets = GLOB.ahelp_tickets.TicketsByCKey(target)
				if(!tickets.len)
					return "None"
				. = ""
				for(var/I in tickets)
					var/datum/admin_help/AH = I
					if(.)
						. += ", "
					if(AH == ticket)
						. += "Active: "
					. += "#[AH.id]"
				return
			else
				return IRC_AHELP_USAGE
		return "Error: Ticket could not be found"

	var/static/stealthkey
	var/adminname = CONFIG_GET(flag/show_irc_name) ? irc_tagged : "Administrator"

	if(!C)
		return "Error: No client"

	if(!stealthkey)
		stealthkey = GenIrcStealthKey()

	msg = sanitize_preserve_newlines(copytext(msg,1,MAX_MESSAGE_LEN))
	if(!msg)
		return "Error: No message"

	message_admins("IRC message from [sender] to [key_name_admin(C)] : [msg]")
	log_admin_private("IRC PM: [sender] -> [key_name(C)] : [msg]")
	//msg = emoji_parse(msg)

	to_chat(C, "<font color='red' size='4'><b>-- Administrator private message --</b></font>")
	to_chat(C, span_adminsay("Admin PM from-<b><a href='?priv_msg=[stealthkey]'>[adminname]</A></b>: [msg]"))
	to_chat(C, span_adminsay("<i>Click on the administrator's name to reply.</i>"))

	admin_ticket_log(C, "<font color='purple'>PM From [irc_tagged]: [msg]</font>")
	ticket?.add_admin_message(adminname, msg)

	window_flash(C, ignorepref = TRUE)
	//always play non-admin recipients the adminhelp sound
	SEND_SOUND(C, 'sound/blank.ogg')

	C.ircreplyamount = IRCREPLYCOUNT

	return "Message Successful"

/proc/GenIrcStealthKey()
	var/num = (rand(0,1000))
	var/i = 0
	while(i == 0)
		i = 1
		for(var/P in GLOB.stealthminID)
			if(num == GLOB.stealthminID[P])
				num++
				i = 0
	var/stealth = "@[num2text(num)]"
	GLOB.stealthminID["IRCKEY"] = stealth
	return	stealth

#undef IRCREPLYCOUNT
