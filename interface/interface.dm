//Please use mob or src (not usr) in these procs. This way they can be called in the same fashion as procs.
/client/verb/wiki(query as text)
	set name = "wiki"
	set desc = ""
	set category = "OOC"
	set hidden = 1
	var/wikiurl = CONFIG_GET(string/wikiurl)
	if(wikiurl)
		if(query)
			var/output = wikiurl + "/index.php?title=Special%3ASearch&profile=default&search=" + query
			src << link(output)
		else if (query != null)
			src << link(wikiurl)
	else
		to_chat(src, span_danger("The wiki URL is not set in the server configuration."))
	return

/client/verb/discord()
	set name = "discord"
	set desc = ""
	set category = "OOC"
	set hidden = 1
	var/discordurl = CONFIG_GET(string/discordurl)
	if(discordurl)
		if(alert("This will open the discord. Are you sure?",,"Yes","No")!="Yes")
			return
		src << link(discordurl)
	else
		to_chat(src, span_danger("The forum URL is not set in the server configuration."))
	return

/client/verb/rules()
	set name = "rules"
	set desc = ""
	set category = "OOC"
	set hidden = 1
	var/rulesurl = CONFIG_GET(string/rulesurl)
	if(rulesurl)
		if(alert("This will open the rules in your browser. Are you sure?",,"Yes","No")!="Yes")
			return
		src << link(rulesurl)
	else
		to_chat(src, span_danger("The rules URL is not set in the server configuration."))
	return

/client/verb/github()
	set name = "github"
	set desc = ""
	set category = "OOC"
	set hidden = 1
	var/githuburl = CONFIG_GET(string/githuburl)
	if(githuburl)
		if(alert("This will open the Github repository in your browser. Are you sure?",,"Yes","No")!="Yes")
			return
		src << link(githuburl)
	else
		to_chat(src, span_danger("The Github URL is not set in the server configuration."))
	return

/client/verb/mentorhelp()
	set name = "Mentorhelp"
	set desc = ""
	set category = "-Admin-"
	if(mob)
		var/msg = input("Submit your question to the Voices:", "Mentorhelp Input") as text|null
		if(msg)
			mob.schizohelp(msg)
	else
		to_chat(src, span_danger("You can't currently use Mentorhelp in the main menu."))

/client/verb/reportissue()
	set name = "Report Issue"
	set desc = ""
	set category = "-Admin-"
	var/message = "This will open Bad Drakian's feedback channel in Discord. Are you sure?"
	if(GLOB.revdata.testmerge.len)
		message += "<br>The following experimental changes are active and are probably the cause of any new or sudden issues you may experience. Please check for an existing thread about your issue before posting a new report:<br>"
		message += GLOB.revdata.GetTestMergeInfo(FALSE)
	if(tgalert(src, message, "Report Issue","Yes","No")!="Yes")
		return
	DIRECT_OUTPUT(src, link("https://discord.com/channels/1529941878127198269/1530558717316038788"))
	return

/client/verb/recent_changelog()
	set name = "Recent Changes"
	set category = "OOC"
	to_chat(src, "<a href='byond://?command=open-changelog' style='display:inline-block;padding:4px 10px;border:1px solid #6f8f5f;border-radius:4px;background:#22331d;color:#d8f0c8;text-decoration:none;'><b>Open Changelog</b></a>")
	if(GLOB.changelog.len)
		to_chat(src, "Recent Changes:")
		for(var/change in GLOB.changelog)
			to_chat(src, span_info("- [change]"))

/client/verb/open_changelog()
	set name = "open-changelog"
	set category = "OOC"
	set hidden = 1
	if(mob)
		GLOB.changelog_tgui.ui_interact(mob)

/client/verb/hotkeys_help()
	set name = "_Help-Controls"
	set category = "OOC"
	mob?.hotkey_help()


/mob/proc/hotkey_help()
	var/hotkey_mode = {"<font color='purple'>
Hotkey-Mode: (hotkey-mode must be on)
\tTAB = toggle hotkey-mode
\tw = north
\ta = west
\ts = south
\td = east
\tq = left hand
\te = right hand
\tr = throw
\tf = fixed eye (strafing mode)
\tSHIFT + f = look up
\tz = drop
\tx = cancel / resist grab
\tc = parry/dodge
\tv = stand up / lay down
\t1 thru 4 = change intent (current hand)
\tmouse wheel = change aim height
\tg = give
\t<B></B>h = bite
\tj = jump
\tk = kick
\tl = steal
\tt = say something
\tALT = sprint
\tCTRL + ALT = sneak
\tLMB = Use intent/Interact (Hold to channel)
\tRMB = Special Interaction
\tMMB = give/kick/jump/steal/spell
\tMMB (no intent) = Special Interaction
\tSHIFT + LMB = Examine something
\tSHIFT + RMB = Focus
\tALT + RMB = TileAtomList
\tCTRL + RMB = Point at something
</font>"}

	to_chat(src, hotkey_mode)

/client/verb/set_fixed()
	set name = "IconSize"
	set category = "Options"

	if(winget(src, "mapwindow.map", "icon-size") == "64")
		to_chat(src, "Stretch-to-fit... OK")
		winset(src, "mapwindow.map", "icon-size=0")
	else
		to_chat(src, "64x... OK")
		winset(src, "mapwindow.map", "icon-size=64")

/client/verb/set_stretch()
	set name = "IconScaling"
	set category = "Options"
	if(prefs)
		if(prefs.crt == TRUE)
			to_chat(src, "CRT mode is on.")
			winset(src, "mapwindow.map", "zoom-mode=blur")
			sync_character_preview_sampling()
			return
	if(winget(src, "mapwindow.map", "zoom-mode") == "normal")
		to_chat(src, "Pixel-perfect... OK")
		winset(src, "mapwindow.map", "zoom-mode=distort")
		sync_character_preview_sampling()
	else
		to_chat(src, "Anti-aliased... OK")
		winset(src, "mapwindow.map", "zoom-mode=normal")
		sync_character_preview_sampling()

/client/verb/crtmode()
	set name = "ToggleCRT"
	set hidden = 1
	if(!prefs)
		return
	if(prefs.crt == TRUE)
		winset(src, "mapwindow.map", "zoom-mode=normal")
		sync_character_preview_sampling()
		prefs.crt = FALSE
		prefs.save_preferences()
		to_chat(src, "CRT... OFF")
		for(var/atom/movable/screen/scannies/S in screen)
			S.alpha = 0
	else
		winset(src, "mapwindow.map", "zoom-mode=blur")
		sync_character_preview_sampling()
		prefs.crt = TRUE
		prefs.save_preferences()
		to_chat(src, "CRT... ON")
		for(var/atom/movable/screen/scannies/S in screen)
			S.alpha = 70

/client/verb/grainfilter()
	set name = "ToggleGrain"
	set hidden = 1
	if(!prefs)
		return
	if(prefs.grain == TRUE)
		prefs.grain = FALSE
		prefs.save_preferences()
		to_chat(src, "Grain is <font color='gray'>OFF.</font>")
		for(var/atom/movable/screen/grain/S in screen)
			S.alpha = 0
	else
		prefs.grain = TRUE
		prefs.save_preferences()
		to_chat(src, "Grain is <font color='#007fff'>ON.</font>")
		for(var/atom/movable/screen/grain/S in screen)
			S.alpha = 55

/client/verb/triggercommend()
	set category = "OOC"
	set name = "Commend Someone"
	commendsomeone()

/client/verb/roleplay_board()
	set category = "OOC"
	set name = "Roleplay Board"
	view_roleplay_ads()

/// Shared by the Roleplay Board and Rosewall. Never save a live ad to a different slot.
/client/proc/roleplay_ad_save()
	if(!prefs)
		return FALSE
	if(isnewplayer(mob))
		return prefs.edit_roleplay_ad(mob)
	if(!ishuman(mob))
		return FALSE
	var/mob/living/carbon/human/actor = mob
	var/mob/living/carbon/human/owner = actor.roleplay_board_owner()
	if(!owner || owner.roleplay_ad_owner != actor.ckey || owner.roleplay_ad_slot != prefs.default_slot)
		to_chat(actor, span_warning("Select this character's slot in Character Setup before changing its permanent ad."))
		return FALSE
	switch(owner.roleplay_ad_form)
		if(GALLERY_FORM_CHARACTER)
			return prefs.edit_roleplay_ad(actor)
		if(GALLERY_FORM_GNOLL)
			return prefs.gnoll_prefs?.edit_roleplay_ad(actor)
		if(GALLERY_FORM_DRAGON, GALLERY_FORM_FAMILIAR, GALLERY_FORM_WEREWOLF)
			var/datum/preferences/form_customization/form = prefs.get_gallery_customization(owner.roleplay_ad_form)
			return form?.edit_champion_profile(actor, "roleplay_ad", FALSE)
	return FALSE

/client/proc/roleplay_ad_set()
	if(!ishuman(mob))
		return
	var/mob/living/carbon/human/C = mob
	var/mob/living/carbon/human/owner = C.roleplay_board_owner()
	if(!owner)
		return
	var/ad_duration = istype(owner, /mob/living/carbon/human/species/werewolf) ? "until you revert" : "for this round"
	var/msg = tgui_input_text(C, "Where can people find you? What are you doing, or what kind of roleplay would you like to find?\n\nLeave empty to remove your ad [ad_duration]. Use Set permanent ad to post automatically in future rounds.", "Temporary roleplay ad", owner.roleplay_ad, max_length = MAX_MESSAGE_LEN, multiline = TRUE, encode = FALSE, bigmodal = TRUE)
	if(isnull(msg) || mob != C || QDELETED(C) || C.client != src || QDELETED(owner) || C.roleplay_board_owner() != owner)
		return
	msg = copytext_char(msg, 1, MAX_MESSAGE_LEN + 1)
	owner.roleplay_ad = length(trim(msg)) ? msg : null
	owner.publish_roleplay_ad()
	to_chat(C, span_info("Roleplay ad [owner.roleplay_ad ? "set" : "removed"] [ad_duration]."))
	log_game("[C] has set their Roleplay Ad to '[owner.roleplay_ad]'.")
	return TRUE

/client/verb/changefps()
	set category = "Options"
	set name = "ChangeFPS"
	if(!prefs)
		return
	var/newfps = input(usr, "Enter new FPS", "New FPS", 100) as null|num
	if (!isnull(newfps))
		prefs.clientfps = clamp(newfps, 1, 1000)
		fps = prefs.clientfps
		prefs.save_preferences()

/client/verb/set_picinchat()
	set name = "Headshot in Chat"
	set hidden = 1

	if(prefs)
		prefs.chatheadshot = !prefs.chatheadshot
		prefs.save_preferences()
		if(prefs.chatheadshot)
			to_chat(src, "Headshot in chat Enabled")
		else
			to_chat(src, "Headshot in chat Disabled")

/client/proc/has_unread_changelog()
	return GLOB.changelog_hash && prefs && prefs.lastchangelog != GLOB.changelog_hash

/client/verb/changelog()
	set name = "Changelog"
	set category = "OOC"

	if(!GLOB.changelog_tgui)
		GLOB.changelog_tgui = new /datum/changelog()

	if(GLOB.changelog_tgui.ui_interact(mob) && has_unread_changelog())
		prefs.lastchangelog = GLOB.changelog_hash
		prefs.save_preferences()
		stat_panel?.send_message("read_changelog")

/*
/client/verb/set_blur()
	set name = "AAOn"
	set category = "Preferences.Options"

	winset(src, "mapwindow.map", "zoom-mode=blur")

/client/verb/set_normal()
	set name = "AAOff"
	set category = "Preferences.Options"

	winset(src, "mapwindow.map", "zoom-mode=normal")*/
