/datum/gnoll_prefs
	parent_type = /datum/champion_profile
	var/gnoll_name = ""
	var/gnoll_pronouns = HE_HIM
	var/pelt_type = "firepelt"
	var/gnoll_body_type
	var/pintle_style = "warhammer"
	var/pintle_color = "default"
	var/list/genitals = list(
		"penis" = FALSE,
		"vagina" = FALSE,
		"breasts" = FALSE
	)
	var/descriptor_height     = /datum/mob_descriptor/height/moderate
	var/descriptor_body       = /datum/mob_descriptor/body/muscular
	var/descriptor_fur        = /datum/mob_descriptor/fur/coarse
	var/descriptor_voice      = /datum/mob_descriptor/voice/growly
	var/descriptor_muzzle     = /datum/mob_descriptor/face/gnoll/long_muzzle
	var/descriptor_expression = /datum/mob_descriptor/face_exp/gnoll/alert

	var/gnoll_voice_color = "a0a0a0"
	var/datum/preferences/account_preferences

/datum/gnoll_prefs/New(datum/preferences/account_preferences)
	. = ..()
	src.account_preferences = account_preferences
	ensure_gnoll_name()

/datum/gnoll_prefs/Destroy()
	account_preferences = null
	return ..()

/datum/gnoll_prefs/proc/generate_random_gnoll_name()
	return "[pick(GLOB.wolf_prefixes)] [pick(GLOB.wolf_suffixes)]"

/datum/gnoll_prefs/proc/ensure_gnoll_name()
	if(!gnoll_name)
		gnoll_name = generate_random_gnoll_name()
	return gnoll_name

/datum/gnoll_prefs/proc/get_pronoun_options()
	var/static/list/pronoun_options = list(
		"He/Him" = HE_HIM,
		"She/Her" = SHE_HER,
		"They/Them" = THEY_THEM,
		"It/Its" = IT_ITS
	)
	return pronoun_options

/datum/gnoll_prefs/proc/get_pelt_options()
	var/static/list/pelt_options = list(
		"Firepelt" = "firepelt",
		"Rotpelt" = "rotpelt",
		"Whitepelt" = "whitepelt",
		"Bloodpelt" = "bloodpelt",
		"Nightpelt" = "nightpelt",
		"Darkpelt" = "darkpelt"
	)
	return pelt_options

/datum/gnoll_prefs/proc/get_pintle_options()
	var/static/list/pintle_options = list(
		"Warhammer (Knotted)" = "warhammer",
		"Sledge (Unknotted)" = "sledge"
	)
	return pintle_options

/datum/gnoll_prefs/proc/get_pintle_color_options()
	var/static/list/pintle_color_options = list(
		"Default" = "default",
		"Black" = "black",
		"Bright Red" = "bred",
		"Filthy" = "filthy",
		"Fleshy" = "fleshy",
		"Grey" = "grey",
		"Muted" = "muted",
		"Pink" = "pink",
		"Red" = "red",
		"Sickly" = "sickly",
		"White" = "white"
	)
	return pintle_color_options

/datum/gnoll_prefs/proc/get_pintle_file()
	var/static/list/pintle_color_to_file = list(
		"default" = 'modular_drakian/icons/mob/monster/gnoll_dick_default.dmi',
		"black" = 'modular_drakian/icons/mob/monster/gnoll_dick_black.dmi',
		"bred" = 'modular_drakian/icons/mob/monster/gnoll_dick_bred.dmi',
		"filthy" = 'modular_drakian/icons/mob/monster/gnoll_dick_filthy.dmi',
		"fleshy" = 'modular_drakian/icons/mob/monster/gnoll_dick_fleshy.dmi',
		"grey" = 'modular_drakian/icons/mob/monster/gnoll_dick_grey.dmi',
		"muted" = 'modular_drakian/icons/mob/monster/gnoll_dick_muted.dmi',
		"pink" = 'modular_drakian/icons/mob/monster/gnoll_dick_pink.dmi',
		"red" = 'modular_drakian/icons/mob/monster/gnoll_dick_red.dmi',
		"sickly" = 'modular_drakian/icons/mob/monster/gnoll_dick_sickly.dmi',
		"white" = 'modular_drakian/icons/mob/monster/gnoll_dick_white.dmi'
	)
	return pintle_color_to_file[pintle_color] || pintle_color_to_file["default"]

/datum/gnoll_prefs/proc/get_descriptor_options(slot)
	var/static/list/descriptor_options_by_slot = list(
		"height" = list(
				"Moderate" = /datum/mob_descriptor/height/moderate,
				"Middling" = /datum/mob_descriptor/height/middling,
				"Short" = /datum/mob_descriptor/height/short,
				"Tall" = /datum/mob_descriptor/height/tall,
				"Towering" = /datum/mob_descriptor/height/towering,
				"Giant" = /datum/mob_descriptor/height/giant,
				"Tiny" = /datum/mob_descriptor/height/tiny
		),
		"body" = list(
				"Average" = /datum/mob_descriptor/body/average,
				"Athletic" = /datum/mob_descriptor/body/athletic,
				"Muscular" = /datum/mob_descriptor/body/muscular,
				"Herculean" = /datum/mob_descriptor/body/herculean,
				"Toned" = /datum/mob_descriptor/body/toned,
				"Heavy" = /datum/mob_descriptor/body/heavy,
				"Lean" = /datum/mob_descriptor/body/lean,
				"Burly" = /datum/mob_descriptor/body/burly,
				"Gaunt" = /datum/mob_descriptor/body/gaunt,
				"Lanky" = /datum/mob_descriptor/body/lanky
		),
		"fur" = list(
				"Plain" = /datum/mob_descriptor/fur/plain,
				"Short" = /datum/mob_descriptor/fur/short,
				"Coarse" = /datum/mob_descriptor/fur/coarse,
				"Bristly" = /datum/mob_descriptor/fur/bristly,
				"Fluffy" = /datum/mob_descriptor/fur/fluffy,
				"Shaggy" = /datum/mob_descriptor/fur/shaggy,
				"Silky" = /datum/mob_descriptor/fur/silky,
				"Lank" = /datum/mob_descriptor/fur/lank,
				"Mangy" = /datum/mob_descriptor/fur/mangy,
				"Velvety" = /datum/mob_descriptor/fur/velvety,
				"Dense" = /datum/mob_descriptor/fur/dense,
				"Matted" = /datum/mob_descriptor/fur/matted
		),
		"voice" = list(
				"Growly" = /datum/mob_descriptor/voice/growly,
				"Deep" = /datum/mob_descriptor/voice/deep,
				"Booming" = /datum/mob_descriptor/voice/booming,
				"Gravelly" = /datum/mob_descriptor/voice/gravelly,
				"Commanding" = /datum/mob_descriptor/voice/commanding,
				"Monotone" = /datum/mob_descriptor/voice/monotone,
				"Ordinary" = /datum/mob_descriptor/voice/ordinary,
				"Soft" = /datum/mob_descriptor/voice/soft,
				"Grave" = /datum/mob_descriptor/voice/grave,
				"Venomous" = /datum/mob_descriptor/voice/venomous,
				"Dispassionate" = /datum/mob_descriptor/voice/dispassionate,
				"Whiny" = /datum/mob_descriptor/voice/whiny,
				"Drawling" = /datum/mob_descriptor/voice/drawling,
				"Shrill" = /datum/mob_descriptor/voice/shrill,
				"Stilted" = /datum/mob_descriptor/voice/stilted
		),
		"muzzle" = list(
				"Long" = /datum/mob_descriptor/face/gnoll/long_muzzle,
				"Short" = /datum/mob_descriptor/face/gnoll/short_muzzle,
				"Broad" = /datum/mob_descriptor/face/gnoll/broad_muzzle,
				"Narrow" = /datum/mob_descriptor/face/gnoll/narrow_muzzle,
				"Scarred" = /datum/mob_descriptor/face/gnoll/scarred_muzzle,
				"Sharp" = /datum/mob_descriptor/face/gnoll/sharp_muzzle,
				"Worn" = /datum/mob_descriptor/face/gnoll/worn_muzzle,
				"Disfigured" = /datum/mob_descriptor/face/gnoll/disfigured_muzzle
		),
		"expression" = list(
				"Alert" = /datum/mob_descriptor/face_exp/gnoll/alert,
				"Snarling" = /datum/mob_descriptor/face_exp/gnoll/snarling,
				"Predatory" = /datum/mob_descriptor/face_exp/gnoll/predatory,
				"Hollow" = /datum/mob_descriptor/face_exp/gnoll/hollow,
				"Fierce" = /datum/mob_descriptor/face_exp/gnoll/fierce,
				"Vacant" = /datum/mob_descriptor/face_exp/gnoll/vacant,
				"Groveling" = /datum/mob_descriptor/face_exp/gnoll/groveling,
				"Leering" = /datum/mob_descriptor/face_exp/gnoll/leering
		)
	)

	return descriptor_options_by_slot[slot]

/datum/gnoll_prefs/proc/get_selected_label(list/options, value)
	for(var/label in options)
		if(options[label] == value)
			return "[label]"
	return null

/datum/gnoll_prefs/proc/list_has_value(list/options, value)
	for(var/label in options)
		if(options[label] == value)
			return TRUE
	return FALSE

/datum/gnoll_prefs/proc/get_descriptor_value(slot)
	switch(slot)
		if("height")
			return descriptor_height
		if("body")
			return descriptor_body
		if("fur")
			return descriptor_fur
		if("voice")
			return descriptor_voice
		if("muzzle")
			return descriptor_muzzle
		if("expression")
			return descriptor_expression

	return null

/datum/gnoll_prefs/proc/set_descriptor_value(slot, value)
	var/list/options = get_descriptor_options(slot)
	if(!options || !list_has_value(options, value))
		return FALSE

	switch(slot)
		if("height")
			descriptor_height = value
		if("body")
			descriptor_body = value
		if("fur")
			descriptor_fur = value
		if("voice")
			descriptor_voice = value
		if("muzzle")
			descriptor_muzzle = value
		if("expression")
			descriptor_expression = value
		else
			return FALSE

	return TRUE

/datum/gnoll_prefs/vv_edit_var(var_name, var_value)
	. = ..()
	for(var/client/client as anything in GLOB.clients)
		if(client?.prefs?.gnoll_prefs == src)
			client.prefs.refresh_character_gallery()
			return

/datum/gnoll_prefs/proc/get_body_type_options()
	var/static/list/options = list("Keep existing body type" = "", "Male" = MALE, "Female" = FEMALE)
	return options

/datum/gnoll_prefs/proc/gnoll_show_ui(mob/user)
	if(user?.client?.prefs?.gnoll_prefs != src)
		return
	user.client.prefs.refresh_character_gallery(values_changed = FALSE)
	var/gnoll_link = "?_src_=gnoll_prefs;generation=[user.client.prefs.character_gallery_generation]"

	var/static/list/descriptor_labels = list("height" = "Height", "body" = "Build", "fur" = "Coat", "voice" = "Voice", "muzzle" = "Muzzle", "expression" = "Expression")
	var/list/pelts = get_pelt_options()
	var/pelt_label = get_selected_label(pelts, pelt_type) || "Firepelt"
	var/pronoun_label = get_selected_label(get_pronoun_options(), gnoll_pronouns) || "He/Him"
	var/body_type_label = get_selected_label(get_body_type_options(), gnoll_body_type || "")
	var/list/page = list(
		"<p>These choices are saved in the current slot and apply when you become a gnoll.</p>",
		"<b>Name:</b> <a href='[gnoll_link];action=set_name'>[html_encode(gnoll_name)]</a> &middot; <a href='[gnoll_link];action=random_name'>Randomize</a><br>",
		"<b>Voice color:</b> <a href='[gnoll_link];action=voice_color' title='Change voice color (#[sanitize_hexcolor(gnoll_voice_color)])'>[form_preferences_color_swatch(gnoll_voice_color)]</a><br>",
		"<b>Pronouns:</b> <a href='[gnoll_link];action=choose_pronouns'>[pronoun_label]</a><br>",
		"<b>Body type:</b> <a href='[gnoll_link];action=choose_body_type'>[body_type_label]</a><br>",
		"<b>Pelt:</b> <a href='[gnoll_link];action=choose_pelt'>[pelt_label]</a><br>",
	)
	for(var/slot in descriptor_labels)
		var/label = get_selected_label(get_descriptor_options(slot), get_descriptor_value(slot))
		page += "<b>[descriptor_labels[slot]]:</b> <a href='[gnoll_link];action=choose_descriptor;slot=[slot]'>[label || "Change"]</a><br>"
	page += form_anatomy_rows(genitals, "[gnoll_link];action=choose_anatomy")

	if(genitals["penis"] == TRUE)
		var/pintle_label = get_selected_label(get_pintle_options(), pintle_style)
		page += "&nbsp;Pintle Style: <a href='[gnoll_link];action=choose_pintle'>[pintle_label]</a><br>"
		var/pintle_color_label = get_selected_label(get_pintle_color_options(), pintle_color)
		page += "&nbsp;Pintle Color: <a href='[gnoll_link];action=choose_pintle_color'>[pintle_color_label]</a><br>"

	page += "<br><a href='[gnoll_link];action=character_customization'>Traits &amp; Loadout</a><br>"

	page += "<h3>Pelt previews</h3><table><tr>"
	for(var/label in pelts)
		var/pelt = pelts[label]
		var/icon/pelt_icon = icon('icons/roguetown/mob/monster/gnoll.dmi', pelt, SOUTH)
		var/current = label == pelt_label ? " aria-current='true' style='font-weight:bold'" : ""
		page += "<td align='center'><a href='[gnoll_link];action=set_pelt;pelt=[pelt]'[current]>[icon2html(pelt_icon, user.client)]<br>[label]</a></td>"
	page += "</tr></table>"

	page += champion_profile_links(gnoll_link, "action")

	page += "<p>Changes save automatically.</p>"

	show_form_preferences_window(user, "gnoll_prefs", "Gnoll Character Customization", page)

/datum/gnoll_prefs/proc/edit_roleplay_ad(mob/user)
	if(!ismob(user) || !user.client)
		return FALSE
	var/client/ad_client = user.client
	var/datum/preferences/P = ad_client.prefs
	if(!P || P.gnoll_prefs != src)
		return FALSE
	to_chat(user, span_notice("For a temporary ad, open OOC > Roleplay Board and choose Set temporary ad."))
	var/ad_slot = P.default_slot
	var/generation = P.character_gallery_generation
	var/list/ad = prompt_roleplay_ad(user, "Your ad posts whenever you spawn as this gnoll. Saving updates your current listing too. Leave blank to clear both. Click a name or View Examine on the board to inspect a character.", "Gnoll Roleplay Ad", roleplay_ad, roleplay_ad_tags)
	if(!ad)
		return FALSE
	if(!ad_client || QDELETED(user) || user.client != ad_client || ad_client.mob != user || ad_client.prefs != P)
		return FALSE
	if(P.character_gallery_generation != generation || P.default_slot != ad_slot || P.gnoll_prefs != src)
		to_chat(user, span_warning("Your character slot changed. Reopen Gnoll Customization to edit its ad."))
		return FALSE
	var/previous_ad = roleplay_ad
	var/previous_tags = roleplay_ad_tags
	roleplay_ad = ad["text"]
	roleplay_ad_tags = ad["tags"]
	if(!P.save_gnoll_customization())
		roleplay_ad = previous_ad
		roleplay_ad_tags = previous_tags
		to_chat(user, span_warning("Could not save the gnoll roleplay ad."))
		return FALSE
	if(ishuman(user))
		var/mob/living/carbon/human/actor = user
		var/mob/living/carbon/human/H = actor.get_shapeshift_owner()
		if(H && H.roleplay_ad_form == GALLERY_FORM_GNOLL && H.roleplay_ad_slot == ad_slot && H.roleplay_ad_owner == P.parent?.ckey)
			H.roleplay_ad = roleplay_ad
			H.roleplay_ad_tags = roleplay_ad_tags
			H.publish_roleplay_ad()
	to_chat(user, span_notice(roleplay_ad ? "Gnoll roleplay ad saved." : "Saved gnoll roleplay ad cleared."))
	return TRUE

/datum/gnoll_prefs/proc/gnoll_process_link(mob/user, list/href_list)
	var/client/editor = user?.client
	var/datum/preferences/prefs = editor?.prefs
	if(prefs?.gnoll_prefs != src)
		return
	var/generation = text2num(href_list["generation"])
	if(isnull(generation) || generation != prefs.character_gallery_generation)
		gnoll_show_ui(user)
		return

	var/action = href_list["action"]
	switch(action)
		if("set_name")
			var/new_name = input(user, "Enter a custom name for your gnoll:", "Gnoll Name", gnoll_name) as text|null
			if(!new_name)
				return
			if(!can_edit_slot(user, editor, prefs, generation))
				return
			gnoll_name = sanitize_name(new_name)
			ensure_gnoll_name()

		if("random_name")
			gnoll_name = generate_random_gnoll_name()

		if("choose_pronouns")
			var/list/pronoun_options = get_pronoun_options()
			var/current_pronoun = get_selected_label(pronoun_options, gnoll_pronouns)
			var/selected_pronoun = input(user, "Choose pronouns", "Gnoll Customization", current_pronoun) as null|anything in pronoun_options
			if(!selected_pronoun)
				return
			if(!can_edit_slot(user, editor, prefs, generation))
				return
			gnoll_pronouns = pronoun_options[selected_pronoun]

		if("choose_pelt")
			var/list/pelt_options = get_pelt_options()
			var/current_pelt = get_selected_label(pelt_options, pelt_type)
			var/selected_pelt = input(user, "Choose pelt pattern", "Gnoll Customization", current_pelt) as null|anything in pelt_options
			if(!selected_pelt)
				return
			if(!can_edit_slot(user, editor, prefs, generation))
				return
			pelt_type = pelt_options[selected_pelt]

		if("choose_pintle")
			if(genitals["penis"] != TRUE)
				return
			var/list/pintle_options = get_pintle_options()
			var/current_style = get_selected_label(pintle_options, pintle_style)
			var/selected_style = input(user, "Choose pintle style", "Gnoll Customization", current_style) as null|anything in pintle_options
			if(!selected_style || !can_edit_slot(user, editor, prefs, generation) || genitals["penis"] != TRUE)
				return
			pintle_style = pintle_options[selected_style]

		if("choose_pintle_color")
			if(genitals["penis"] != TRUE)
				return
			var/list/pintle_color_options = get_pintle_color_options()
			var/current_color = get_selected_label(pintle_color_options, pintle_color)
			var/selected_color = input(user, "Choose pintle color", "Gnoll Customization", current_color) as null|anything in pintle_color_options
			if(!selected_color || !can_edit_slot(user, editor, prefs, generation) || genitals["penis"] != TRUE)
				return
			pintle_color = pintle_color_options[selected_color]

		if("choose_descriptor")
			var/slot = href_list["slot"]
			var/list/descriptor_options = get_descriptor_options(slot)
			if(!descriptor_options)
				return
			var/current_descriptor = get_selected_label(descriptor_options, get_descriptor_value(slot))
			var/selected_descriptor = input(user, "Describe my [slot]", "Gnoll Customization", current_descriptor) as null|anything in descriptor_options
			if(!selected_descriptor)
				return
			if(!can_edit_slot(user, editor, prefs, generation))
				return
			if(!set_descriptor_value(slot, descriptor_options[selected_descriptor]))
				return

		if("choose_body_type")
			var/list/options = get_body_type_options()
			var/current = get_selected_label(options, gnoll_body_type || "")
			var/selected = tgui_input_list(user, "Choose a body type for your gnoll.", "Gnoll Customization", options, default = current)
			if(!(selected in options))
				return
			if(!can_edit_slot(user, editor, prefs, generation))
				return
			gnoll_body_type = options[selected] || null

		if("choose_anatomy")
			var/part = href_list["part"]
			if(!(part in genitals))
				return
			var/list/options = form_anatomy_options()
			var/current = get_selected_label(options, genitals[part]) || "Absent"
			var/selected = tgui_input_list(user, "Choose your gnoll's anatomy.", "Gnoll Customization", options, default = current)
			if(!(selected in options))
				return
			if(!can_edit_slot(user, editor, prefs, generation))
				return
			genitals[part] = options[selected]

		if("set_pelt")
			var/new_pelt = href_list["pelt"]
			if(!list_has_value(get_pelt_options(), new_pelt))
				return
			pelt_type = new_pelt

		if("formathelp")
			show_champion_formatting_help(user)
			return
		if("roleplay_ad")
			if(edit_roleplay_ad(user))
				gnoll_show_ui(user)
			return
		if("flavortext")
			to_chat(user, "<span class='notice'>["<span class='bold'>Flavortext should not include nonphysical nonsensory attributes such as backstory or the character's internal thoughts.</span>"]</span>")
			var/new_flavortext = tgui_input_text(user, "Input your gnoll character description:", "Flavortext", flavortext, multiline = TRUE,  encode = FALSE, bigmodal = TRUE)
			if(new_flavortext == null)
				return
			if(!can_edit_slot(user, editor, prefs, generation))
				return
			flavortext = length(new_flavortext) ? new_flavortext : null
			to_chat(user, "<span class='notice'>Successfully updated gnoll flavortext</span>")
			log_game("[user] has set their gnoll flavortext'.")
		if("ooc_notes")
			to_chat(user, "<span class='notice'>["<span class='bold'>OOC notes should be used for roleplay hooks and general information about your character.</span>"]</span>")
			var/new_ooc_notes = tgui_input_text(user, "Input your OOC preferences:", "OOC notes", ooc_notes, multiline = TRUE,  encode = FALSE, bigmodal = TRUE)
			if(new_ooc_notes == null)
				return
			if(!can_edit_slot(user, editor, prefs, generation))
				return
			ooc_notes = length(new_ooc_notes) ? new_ooc_notes : null
			to_chat(user, "<span class='notice'>Successfully updated gnoll OOC notes.</span>")
			log_game("[user] has set their gnoll OOC notes'.")
		if("rumour")
			to_chat(user, span_notice("Rumours are things others might know, or think they know about you, they don't necessarily have to be precise, or even true. But remember that they can provide a hint to another player on how to interact with, or even think about your character.\n<b>Avoid explicit bodily descriptions, though rumors like \"sleeps around a lot\" are fine.</b>"))
			var/new_rumour = tgui_input_text(user, "Input rumours about your character: (400 Character Limit)", "Rumours", rumour, multiline = TRUE, encode = FALSE, bigmodal = TRUE)
			if(new_rumour == null)
				return
			if(length(new_rumour) > 400)
				to_chat(user, span_warning("Rumours cannot exceed 400 characters."))
				return
			if(!can_edit_slot(user, editor, prefs, generation))
				return
			rumour = length(new_rumour) ? new_rumour : null
			to_chat(user, span_notice("Successfully updated gnoll rumours"))
			log_game("[user] has set their gnoll's rumour'.")
		if("gossip")
			to_chat(user, span_notice("Gossip is rumours spread around, and known only in Noble circles, only other well-born individuals are aware of it. Gossip, similarly to standard rumours does not need to be precise or true, but remember that it can provide hints and avenues for other Nobles to interact with, and judge your Character.\n<b>Avoid explicit bodily descriptions, though rumors like \"sleeps around a lot\" are fine.</b>"))
			var/new_gossip = tgui_input_text(user, "Input noble gossip about your gnoll character: (400 Character Limit)", "Noble Gossip", noble_gossip, multiline = TRUE, encode = FALSE, bigmodal = TRUE)
			if(new_gossip == null)
				return
			if(length(new_gossip) > 400)
				to_chat(user, span_notice("Gnoble gossip cannot exceed 400 characters."))
				return
			if(!can_edit_slot(user, editor, prefs, generation))
				return
			noble_gossip = length(new_gossip) ? new_gossip : null
			to_chat(user, span_notice("Successfully updated gnoll noble gossip"))
			log_game("[user] has set their gnoll's noble gossip'.")

		if("nsfwflavortext")
			to_chat(user, "<span class='notice'>["<span class='bold'>NSFW Flavortext can be used for setting things like body descriptions and other physical details that may be conisdered explicit.</span>"]</span>")
			to_chat(user, "<font color = '#d6d6d6'>Leave blank to clear.</font>")
			var/new_nsfwflavortext = tgui_input_text(user, "Input your gnoll character description:", "NSFW Flavortext", nsfwflavortext, multiline = TRUE,  encode = FALSE, bigmodal = TRUE)
			if(new_nsfwflavortext == null)
				return
			if(!can_edit_slot(user, editor, prefs, generation))
				return
			nsfwflavortext = length(new_nsfwflavortext) ? new_nsfwflavortext : null
			to_chat(user, "<span class='notice'>Successfully updated gnoll NSFW flavortext</span>")
			log_game("[user] has set their gnoll NSFW flavortext'.")
		if("erpprefs")
			to_chat(user, "<span class='notice'>["<span class='bold'>Erotic Roleplay preferences. If you put 'anything goes' or 'no limits' here, do not be surprised if people take you up on it.</span>"]</span>")
			to_chat(user, "<font color = '#d6d6d6'>Leave blank to clear.</font>")
			var/new_erpprefs = tgui_input_text(user, "Input your preferences:", "ERP Preferences", erpprefs, multiline = TRUE,  encode = FALSE, bigmodal = TRUE)
			if(new_erpprefs == null)
				return
			if(!can_edit_slot(user, editor, prefs, generation))
				return
			erpprefs = length(new_erpprefs) ? new_erpprefs : null
			to_chat(user, "<span class='notice'>Successfully updated ERP Preferences.</span>")
			log_game("[user] has set their ERP preferences'.")

		if("ooc_preview")
			prefs.open_examine_preview(user, GALLERY_FORM_GNOLL)
			return

		if("character_gallery")
			prefs.open_character_gallery(user, GALLERY_FORM_GNOLL)
			return

		if("rumour_preview")
			var/msg = ""
			if(rumour && length(rumour))
				var/rumour_display = rumour
				rumour_display = html_encode(rumour_display)
				rumour_display = parsemarkdown_basic(rumour_display, hyperlink = TRUE)
				msg += "<b>You recall what you heard around Town about [gnoll_name]...</b><br>[rumour_display]"
			if(length(noble_gossip))
				if(msg)
					msg += "<br><br>"
				var/gossip_display = noble_gossip
				gossip_display = html_encode(gossip_display)
				gossip_display = parsemarkdown_basic(gossip_display, hyperlink = TRUE)
				msg += "<b>You recall what the other Blue-bloods hushed about [gnoll_name]...</b><br>[gossip_display]"
			if(msg)
				to_chat(user, "<span class='info'>[msg]</span>")
			return

		if("ooc_extra")
			to_chat(user, "<span class='notice'>Add a link from a suitable host (catbox, etc) to an mp3 to embed in your flavor text.</span>")
			to_chat(user, "<span class='notice'>If the song doesn't  play properly, ensure that it's a direct link that opens properly in a browser.</span>")
			to_chat(user, "<font color = '#d6d6d6'>Leave blank to clear your current song.</font>")
			to_chat(user, "<font color ='red'>Abuse of this will get you banned.</font>")
			var/new_extra_link = tgui_input_text(user, "Input the accessory link (https, hosts: catbox):", "Song URL", ooc_extra, encode = FALSE)
			if(new_extra_link == null)
				return
			var/static/list/valid_extensions = list("mp3")
			if(length(new_extra_link) && !valid_headshot_link(user, new_extra_link, FALSE, valid_extensions))
				return
			if(!can_edit_slot(user, editor, prefs, generation))
				return
			ooc_extra = length(new_extra_link) ? new_extra_link : null
			to_chat(user, span_notice(ooc_extra ? "Updated gnoll song URL." : "Cleared gnoll song URL."))
			log_game("[user] changed their gnoll song URL.")

		if("change_artist")
			var/new_artist = tgui_input_text(user, "Input your song's artist:", "Song Artist", song_artist,  encode = FALSE)
			if(isnull(new_artist))
				return
			if(!can_edit_slot(user, editor, prefs, generation))
				return
			song_artist = length(new_artist) ? new_artist : null
			to_chat(user, "<span class='notice'>Successfully updated gnoll song artist.</span>")
			log_game("[user] has set their gnoll song artist.")

		if("change_title")
			var/new_title = tgui_input_text(user, "Input your song's title:", "Song title", song_title,  encode = FALSE)
			if(isnull(new_title))
				return
			if(!can_edit_slot(user, editor, prefs, generation))
				return
			song_title = length(new_title) ? new_title : null
			to_chat(user, "<span class='notice'>Successfully updated gnoll song title.</span>")
			log_game("[user] has set their gnoll song title.")

		if("character_customization")
			var/datum/preferences/form_customization/form = account_preferences.get_form_customization(/datum/preferences/form_customization/gnoll)
			form.open_vices_menu(user)
			return

		if("voice_color")
			var/new_voice = input(user, "Choose your gnoll's voice color:", "Character Preference", format_hex_color(gnoll_voice_color)) as color|null
			if(isnull(new_voice))
				return
			if(color_hex2num(new_voice) < 230)
				to_chat(user, "<font color='red'>This voice color is too dark for mortals.</font>")
				return
			if(!can_edit_slot(user, editor, prefs, generation))
				return
			gnoll_voice_color = sanitize_hexcolor(new_voice)

		if("close")
			user << browse(null, "window=gnoll_prefs")
			return
		else
			return

	if(!can_edit_slot(user, editor, prefs, generation))
		return
	if(!prefs.save_gnoll_customization())
		to_chat(user, span_warning("Could not save gnoll customization."))
	prefs.gallery_changed()
	gnoll_show_ui(user)
	return TRUE

/datum/gnoll_prefs/proc/can_edit_slot(mob/user, client/editor, datum/preferences/prefs, generation)
	return !QDELETED(user) && editor && user.client == editor && editor.prefs == prefs && prefs.gnoll_prefs == src && prefs.character_gallery_generation == generation

/datum/gnoll_prefs/proc/load_gnoll_prefs(savefile/S)
	if(istype(S))
		S["gnoll_name"]						>> gnoll_name
		S["gnoll_pronouns"]					>> gnoll_pronouns
		S["gnoll_pelt_type"]				>> pelt_type
		if(!pelt_type)
			pelt_type = "firepelt"
		var/saved_body_type
		S["gnoll_body_type"] >> saved_body_type
		gnoll_body_type = (saved_body_type in list(MALE, FEMALE)) ? saved_body_type : null
		var/saved_pintle_style
		S["gnoll_pintle_style"]				>> saved_pintle_style
		pintle_style = list_has_value(get_pintle_options(), saved_pintle_style) ? saved_pintle_style : initial(pintle_style)
		var/saved_pintle_color
		S["gnoll_pintle_color"]				>> saved_pintle_color
		pintle_color = list_has_value(get_pintle_color_options(), saved_pintle_color) ? saved_pintle_color : initial(pintle_color)
		S["gnoll_genitals_penis"]			>> genitals["penis"]
		S["gnoll_genitals_vagina"]			>> genitals["vagina"]
		S["gnoll_genitals_breasts"]			>> genitals["breasts"]
		S["gnoll_descriptor_height"]		>> descriptor_height
		if(!ispath(descriptor_height, /datum/mob_descriptor/height))
			descriptor_height = /datum/mob_descriptor/height/moderate
		S["gnoll_descriptor_body"]			>> descriptor_body
		if(!ispath(descriptor_body, /datum/mob_descriptor/body))
			descriptor_body = /datum/mob_descriptor/body/muscular
		S["gnoll_descriptor_fur"]			>> descriptor_fur
		if(!ispath(descriptor_fur, /datum/mob_descriptor/fur))
			descriptor_fur = /datum/mob_descriptor/fur/coarse
		S["gnoll_descriptor_voice"]			>> descriptor_voice
		if(!ispath(descriptor_voice, /datum/mob_descriptor/voice))
			descriptor_voice = /datum/mob_descriptor/voice/growly
		S["gnoll_descriptor_muzzle"]		>> descriptor_muzzle
		if(!ispath(descriptor_muzzle, /datum/mob_descriptor/face/gnoll))
			descriptor_muzzle = /datum/mob_descriptor/face/gnoll/long_muzzle
		S["gnoll_descriptor_expression"]	>> descriptor_expression
		if(!ispath(descriptor_expression, /datum/mob_descriptor/face_exp/gnoll))
			descriptor_expression = /datum/mob_descriptor/face_exp/gnoll/alert


	S["gnoll_voice_color"]			>> gnoll_voice_color
	gnoll_voice_color = sanitize_hexcolor(gnoll_voice_color)
	if(color_hex2num(format_hex_color(gnoll_voice_color)) < 230)
		gnoll_voice_color = initial(gnoll_voice_color)

	load_gallery_images(S, src, "gnoll_")

	roleplay_ad = null // Older savefiles must not inherit another slot's gnoll ad.
	S["gnoll_roleplay_ad"] >> roleplay_ad
	if(!istext(roleplay_ad))
		roleplay_ad = null
	else
		roleplay_ad = copytext_char(roleplay_ad, 1, MAX_MESSAGE_LEN + 1)
	roleplay_ad_tags = read_roleplay_tags(S, "gnoll_roleplay_ad_tags", roleplay_ad)
	S["gnoll_flavortext"]			>> flavortext
	S["gnoll_ooc_notes"]			>> ooc_notes
	S["gnoll_ooc_extra"]			>> ooc_extra

	S["gnoll_song_artist"] 			>> song_artist
	S["gnoll_song_title"] 			>> song_title
	S["gnoll_rumour"]				>> rumour
	S["gnoll_noble_gossip"]			>> noble_gossip
	S["gnoll_nsfwflavortext"]		>> nsfwflavortext
	S["gnoll_erpprefs"]			>> erpprefs

	return TRUE

// To be called by preferences savefile code ONLY
/datum/gnoll_prefs/proc/save_gnoll_prefs(savefile/S)
	if(istype(S))
		WRITE_FILE(S["gnoll_name"] , gnoll_name)
		WRITE_FILE(S["gnoll_pronouns"] , gnoll_pronouns)
		WRITE_FILE(S["gnoll_pelt_type"] , pelt_type)
		WRITE_FILE(S["gnoll_body_type"], gnoll_body_type)
		WRITE_FILE(S["gnoll_pintle_style"] , pintle_style)
		WRITE_FILE(S["gnoll_pintle_color"] , pintle_color)
		WRITE_FILE(S["gnoll_genitals_penis"] , genitals["penis"])
		WRITE_FILE(S["gnoll_genitals_vagina"] , genitals["vagina"])
		WRITE_FILE(S["gnoll_genitals_breasts"] , genitals["breasts"])
		WRITE_FILE(S["gnoll_descriptor_height"] , descriptor_height)
		WRITE_FILE(S["gnoll_descriptor_body"] , descriptor_body)
		WRITE_FILE(S["gnoll_descriptor_fur"] , descriptor_fur)
		WRITE_FILE(S["gnoll_descriptor_voice"] , descriptor_voice)
		WRITE_FILE(S["gnoll_descriptor_muzzle"] , descriptor_muzzle)
		WRITE_FILE(S["gnoll_descriptor_expression"] , descriptor_expression)

		WRITE_FILE(S["gnoll_voice_color"] , gnoll_voice_color)

		save_gallery_images(S, src, "gnoll_")
		WRITE_FILE(S["gnoll_roleplay_ad"], roleplay_ad)
		WRITE_FILE(S["gnoll_roleplay_ad_tags"], roleplay_ad_tags)
		WRITE_FILE(S["gnoll_flavortext"] , html_decode(flavortext))
		WRITE_FILE(S["gnoll_ooc_notes"] , html_decode(ooc_notes))
		WRITE_FILE(S["gnoll_ooc_extra"] ,	ooc_extra)
		WRITE_FILE(S["gnoll_song_artist"] , song_artist)
		WRITE_FILE(S["gnoll_song_title"] , song_title)
		WRITE_FILE(S["gnoll_rumour"] , html_decode(rumour))
		WRITE_FILE(S["gnoll_noble_gossip"] , html_decode(noble_gossip))
		WRITE_FILE(S["gnoll_nsfwflavortext"] , html_decode(nsfwflavortext))
		WRITE_FILE(S["gnoll_erpprefs"] , html_decode(erpprefs))

	return TRUE
