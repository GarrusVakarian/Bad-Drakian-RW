/// Shared examine, gallery and roleplay-ad fields for a sub-character.
/datum/champion_profile
	var/list/gallery_alternates = list()
	var/list/blocked_links = list()
	var/headshot_zoom = HEADSHOT_ZOOM_MIN
	var/headshot_x = HEADSHOT_X_DEFAULT
	var/headshot_y = HEADSHOT_Y_DEFAULT
	var/headshot_framed = FALSE
	var/image_backdrop = GALLERY_BACKDROP_TAVERN
	var/list/card_backgrounds = list()
	var/list/art_view_settings = list()
	var/list/artwork_defaults
	var/ooc_extra_img_size = OOC_EXTRA_SIZE_MAX
	var/headshot_link
	var/flavortext
	var/ooc_notes
	var/roleplay_ad
	var/roleplay_ad_tags = 0
	var/ooc_extra
	var/ooc_extra_img
	var/ooc_extra_img_link
	var/song_artist
	var/song_title
	var/rumour
	var/noble_gossip
	var/nsfwflavortext
	var/nsfw_ooc_extra_img
	var/nsfw_ooc_extra_img_link
	var/nsfw_ooc_extra_img_size = OOC_EXTRA_SIZE_MAX
	var/erpprefs
	var/list/img_gallery = list()
	var/list/nsfw_img_gallery = list()

/proc/champion_profile_links(href, action_key = "profile_action", title = "Champion Profile")
	var/link = "[href];[action_key]="
	var/list/page = list(
		"<h3>[title] <a href='[link]formathelp' title='Formatting help'>(?)</a></h3>",
		"<a href='[link]flavortext'>Flavortext</a> &middot; <a href='[link]nsfwflavortext'>NSFW flavortext</a><br>",
		"<a href='[link]ooc_notes'>OOC notes</a> &middot; <a href='[link]erpprefs'>ERP preferences</a><br>",
		"<a href='[link]character_gallery'>Headshots and image galleries</a><br>",
		"<a href='[link]ooc_extra'>Song URL</a> &middot; <a href='[link]change_title'>Song title</a> &middot; <a href='[link]change_artist'>Song artist</a><br>",
		"<a href='[link]rumour'>Rumours</a> &middot; <a href='[link]gossip'>Noble gossip</a> &middot; <a href='[link]rumour_preview'>Preview rumours and gossip</a><br>",
		"<a href='[link]roleplay_ad'>Roleplay ad</a> &middot; <a href='[link]ooc_preview'>Preview examine</a><br>",
	)
	return page.Join()

/proc/show_champion_formatting_help(mob/user)
	var/list/dat = list()
	dat +="You can use backslash (\\) to escape special characters.<br>"
	dat += "<br>"
	dat += "# text : Defines a header.<br>"
	dat += "|text| : Centers the text.<br>"
	dat += "**text** : Makes the text <b>bold</b>.<br>"
	dat += "*text* : Makes the text <i>italic</i>.<br>"
	dat += "^text^ : Increases the <font size = \"4\">size</font> of the text.<br>"
	dat += "((text)) : Decreases the <font size = \"1\">size</font> of the text.<br>"
	dat += "* item : An unordered list item.<br>"
	dat += "--- : Adds a horizontal rule.<br>"
	dat += "-=FFFFFFtext=- : Adds a specific <font color = '#FFFFFF'>colour</font> to text.<br><br>"
	var/datum/browser/popup = new(user, "Formatting Help", nwidth = 400, nheight = 350)
	popup.set_content(dat.Join())
	popup.open(FALSE)

/datum/champion_profile/proc/text_fields()
	var/static/list/fields = list("flavortext", "nsfwflavortext", "ooc_notes", "erpprefs", "rumour", "noble_gossip", "ooc_extra", "song_title", "song_artist", "roleplay_ad")
	return fields

/datum/champion_profile/proc/read_profile(savefile/file)
	load_gallery_images(file, src, "")
	for(var/field in text_fields())
		var/value
		file[field] >> value
		vars[field] = istext(value) ? value : null
	roleplay_ad_tags = read_roleplay_tags(file, "roleplay_ad_tags", roleplay_ad)

/datum/champion_profile/proc/write_profile(savefile/file)
	WRITE_FILE(file["champion_profile_version"], 1)
	save_gallery_images(file, src, "")
	for(var/field in text_fields())
		WRITE_FILE(file[field], vars[field])
	WRITE_FILE(file["roleplay_ad_tags"], roleplay_ad_tags)

/datum/champion_profile/proc/seed_from_character(datum/preferences/prefs)
	roleplay_ad_tags = prefs.roleplay_ad_tags
	for(var/field in text_fields() + gallery_value_fields() + list("gallery_alternates", "card_backgrounds", "art_view_settings", "artwork_defaults", "ooc_extra_img", "nsfw_ooc_extra_img"))
		var/value = prefs.vars[field]
		vars[field] = islist(value) ? deepCopyList(value) : value

/datum/champion_profile/proc/apply_to_form(mob/living/carbon/human/character)
	character.headshot_link = headshot_link
	COPY_GALLERY_PRESENTATION(character, src)
	character.flavortext = flavortext
	character.nsfwflavortext = nsfwflavortext
	character.ooc_notes = ooc_notes
	character.erpprefs = erpprefs
	character.rumour = rumour
	character.noble_gossip = noble_gossip
	character.ooc_extra = ooc_extra
	character.song_title = song_title
	character.song_artist = song_artist
	character.ooc_extra_img = ooc_extra_img
	character.ooc_extra_img_link = ooc_extra_img_link
	character.nsfw_ooc_extra_img = nsfw_ooc_extra_img
	character.nsfw_ooc_extra_img_link = nsfw_ooc_extra_img_link
	character.img_gallery = img_gallery.Copy()
	character.nsfw_img_gallery = nsfw_img_gallery.Copy()
	character.roleplay_ad = roleplay_ad
	character.roleplay_ad_tags = roleplay_ad_tags

/datum/preferences/form_customization/proc/get_champion_profile()
	if(!champion_profile)
		champion_profile = new
		seed_champion_profile()
	if(isnull(account_preferences.saved_champion_gallery[gallery_form]))
		account_preferences.saved_champion_gallery[gallery_form] = json_encode(gallery_form_state(champion_profile))
	return champion_profile

/datum/preferences/form_customization/proc/seed_champion_profile()
	return

/datum/preferences/form_customization/dragon/seed_champion_profile()
	champion_profile.seed_from_character(account_preferences)
	champion_profile.flavortext = dragon_flavortext || champion_profile.flavortext
	champion_profile.ooc_notes = dragon_ooc_notes || champion_profile.ooc_notes

/datum/preferences/form_customization/familiar/seed_champion_profile()
	var/datum/familiar_prefs/old = account_preferences.familiar_prefs
	champion_profile.flavortext = old.familiar_flavortext
	champion_profile.nsfwflavortext = old.nsfwflavortext
	champion_profile.ooc_notes = old.familiar_ooc_notes
	champion_profile.erpprefs = old.erpprefs
	champion_profile.rumour = old.rumour
	champion_profile.noble_gossip = old.noble_gossip
	champion_profile.headshot_link = old.familiar_headshot_link
	champion_profile.ooc_extra_img = old.familiar_ooc_extra
	champion_profile.ooc_extra_img_link = old.familiar_ooc_extra_link

/datum/preferences/form_customization/proc/show_champion_form(mob/user)
	return

/datum/preferences/form_customization/familiar/show_champion_form(mob/user)
	account_preferences.familiar_prefs.fam_show_ui(user)

/datum/preferences/form_customization/proc/apply_champion_profile(mob/living/carbon/human/character)
	var/datum/champion_profile/profile = get_champion_profile()
	profile.apply_to_form(character)
	character.roleplay_ad_form = gallery_form
	character.roleplay_ad_slot = default_slot
	character.roleplay_ad_owner = account_preferences.parent?.ckey

/datum/preferences/form_customization/proc/edit_champion_profile(mob/user, action, reopen_form = TRUE)
	if(!gallery_form || !owns_customization(user))
		return
	var/datum/champion_profile/profile = get_champion_profile()
	switch(action)
		if("formathelp")
			show_champion_formatting_help(user)
			return
		if("character_gallery")
			account_preferences.open_character_gallery(user, gallery_form)
			return
		if("ooc_preview")
			account_preferences.open_examine_preview(user, gallery_form)
			return
		if("rumour_preview")
			var/name = html_encode(account_preferences.gallery_form_name(gallery_form))
			var/message = ""
			if(length(profile.rumour))
				message += "<b>You recall what you heard around Town about [name]...</b><br>[parsemarkdown_basic(html_encode(profile.rumour), hyperlink = TRUE)]"
			if(length(profile.noble_gossip))
				if(length(message))
					message += "<br><br>"
				message += "<b>You recall what the other Blue-bloods hushed about [name]...</b><br>[parsemarkdown_basic(html_encode(profile.noble_gossip), hyperlink = TRUE)]"
			if(message)
				to_chat(user, span_info(message))
			return

	var/static/list/labels = list(
		"flavortext" = "Flavortext", "nsfwflavortext" = "NSFW flavortext", "ooc_notes" = "OOC notes",
		"erpprefs" = "ERP preferences", "rumour" = "Rumours", "gossip" = "Noble gossip", "ooc_extra" = "Song URL",
		"change_title" = "Song title", "change_artist" = "Song artist", "roleplay_ad" = "Roleplay ad",
	)
	if(!(action in labels))
		return
	var/field = action
	switch(action)
		if("gossip")
			field = "noble_gossip"
		if("change_title")
			field = "song_title"
		if("change_artist")
			field = "song_artist"
	var/label = labels[action]
	var/limit = (action in list("rumour", "gossip")) ? 400 : MAX_MESSAGE_LEN
	var/multiline = !(action in list("ooc_extra", "change_title", "change_artist"))
	var/prompt = "Edit [label]. Leave it blank to clear."
	if(action == "ooc_extra")
		prompt = "Enter a direct HTTPS link to an MP3. Leave it blank to remove the song."
	var/list/ad
	var/value
	if(action == "roleplay_ad")
		prompt = "Your ad posts whenever you take this form. Saving updates your current listing too. Leave blank to clear both. Click a name or View Examine on the board to inspect a character."
		ad = prompt_roleplay_ad(user, prompt, label, profile.roleplay_ad, profile.roleplay_ad_tags)
		if(!ad)
			return
		value = ad["text"]
	else
		value = tgui_input_text(user, prompt, label, profile.vars[field], max_length = limit, multiline = multiline, encode = FALSE, bigmodal = multiline)
		if(isnull(value))
			return
		value = length(trim(value)) ? copytext_char(value, 1, limit + 1) : null
	if(!owns_customization(user) || profile != champion_profile)
		return
	var/static/list/song_extensions = list("mp3")
	if(action == "ooc_extra" && value && !valid_headshot_link(user, value, FALSE, song_extensions))
		return
	var/previous_value = profile.vars[field]
	var/previous_tags = profile.roleplay_ad_tags
	profile.vars[field] = value
	if(ad)
		profile.roleplay_ad_tags = ad["tags"]
	if(!save_character())
		profile.vars[field] = previous_value
		if(ad)
			profile.roleplay_ad_tags = previous_tags
		to_chat(user, span_warning("Could not save [label]."))
		return
	if(action == "roleplay_ad" && ishuman(user))
		var/mob/living/carbon/human/actor = user
		var/mob/living/carbon/human/owner = gallery_form == GALLERY_FORM_WEREWOLF ? actor : actor.get_shapeshift_owner()
		if(owner && owner.roleplay_ad_form == gallery_form && owner.roleplay_ad_slot == default_slot && owner.roleplay_ad_owner == user.ckey)
			owner.roleplay_ad = profile.roleplay_ad
			owner.roleplay_ad_tags = profile.roleplay_ad_tags
			owner.publish_roleplay_ad()
	log_game("[user] changed [gallery_form] profile field [field].")
	account_preferences.refresh_character_gallery(values_changed = FALSE)
	if(reopen_form)
		show_champion_form(user)
	return TRUE
