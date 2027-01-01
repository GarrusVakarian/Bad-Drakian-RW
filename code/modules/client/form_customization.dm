/// Render the front pages of the form editors in the same browser style.
/proc/show_form_preferences_window(mob/user, window_id, title, list/page, width = 620, height = 760)
	var/datum/browser/popup = new(user, window_id, title, width, height)
	popup.add_head_content("<style>.uiTitleWrapper .uiTitle { text-align: center; }</style>")
	popup.set_content(page.Join())
	popup.open()

/proc/form_preferences_color_swatch(color)
	var/hex = sanitize_hexcolor(color, 6, FALSE, "a0a0a0")
	return "<span style='display:inline-block; border:1px solid #161616; background-color:#[hex];'>&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;</span>"

/proc/form_anatomy_options()
	var/static/list/options = list("Use Character Anatomy" = "inherit", "Present" = TRUE, "Absent" = FALSE)
	return options

/proc/sanitize_form_anatomy(value, fallback = FALSE)
	if(value == "inherit" || value == TRUE || value == FALSE)
		return value
	return fallback

/proc/form_anatomy_rows(list/anatomy, href, list/choices)
	var/static/list/labels = list("penis" = "Penis", "vagina" = "Vagina", "breasts" = "Breasts")
	var/list/options = choices || form_anatomy_options()
	var/list/rows = list("<b>Genitals:</b><br>")
	for(var/part in labels)
		var/label = find_key_by_value(options, anatomy[part]) || "Absent"
		rows += "&nbsp;[labels[part]]: <a href='[href];part=[part]'>[label]</a><br>"
	return rows.Join()

/datum/preferences
	/// The active character slot's editors, keyed by form type.
	var/list/form_customizations = list()

/datum/preferences/proc/get_form_customization(form_type)
	var/datum/preferences/form_customization/form = form_customizations[form_type]
	if(!form)
		form = new form_type(src)
		form_customizations[form_type] = form
	return form

/datum/preferences/proc/load_form_customizations(savefile/file)
	for(var/datum/preferences/form_customization/form_type as anything in subtypesof(/datum/preferences/form_customization))
		var/key = initial(form_type.save_key)
		if(key && ((key in file.dir) || (form_type == /datum/preferences/form_customization/gnoll && ("gnoll_statpack" in file.dir))))
			var/datum/preferences/form_customization/form = get_form_customization(form_type)
			form.load_form_customization(file)

/datum/preferences/proc/save_form_customizations(savefile/file)
	for(var/form_type in form_customizations)
		var/datum/preferences/form_customization/form = form_customizations[form_type]
		form.write_form_customization(file)

/// Isolated preferences for the shared Character Customization editor.
/datum/preferences/form_customization
	customization_has_virtues = FALSE
	customization_vice_slots = 2
	customization_requires_first_vice = FALSE
	customization_has_worn_preview = FALSE
	var/datum/preferences/account_preferences
	var/save_key
	var/species_type
	var/gallery_form
	var/datum/champion_profile/champion_profile

/datum/preferences/form_customization/New(datum/preferences/account_preferences)
	// This form owns editor fields only. The account owns the save path and character sheet.
	src.account_preferences = account_preferences
	parent = account_preferences?.parent
	default_slot = account_preferences?.default_slot
	if(species_type)
		QDEL_NULL(pref_species)
		pref_species = new species_type()

/datum/preferences/form_customization/Destroy()
	QDEL_NULL(loadout_menu)
	QDEL_NULL(pref_species)
	QDEL_NULL(champion_profile)
	account_preferences = null
	parent = null
	return ..()

/datum/preferences/form_customization/proc/is_current()
	return account_preferences?.form_customizations[type] == src

/datum/preferences/form_customization/get_quirk_points_earned()
	return 2 + ..()

/datum/preferences/form_customization/get_vice_picker_options()
	var/static/list/allowed_vices = list(
		"Asundered Mind" = /datum/charflaw/mind_broken,
		"Clingy" = /datum/charflaw/clingy,
		"Colorblind" = /datum/charflaw/colorblind,
		"Cyclops (Left)" = /datum/charflaw/noeyel,
		"Cyclops (Right)" = /datum/charflaw/noeyer,
		"Disfigured" = /datum/charflaw/disfigured,
		"Feeble-bodied" = /datum/charflaw/weak,
		"Frail" = /datum/charflaw/frail,
		"Greedy" = /datum/charflaw/greedy,
		"Hemophage" = /datum/charflaw/hemophage,
		"Isolationist" = /datum/charflaw/isolationist,
		"Junkie" = /datum/charflaw/addiction/junkie,
		"Lawless" = /datum/charflaw/lawless,
		"Leper" = /datum/charflaw/leprosy,
		"Masochist" = /datum/charflaw/addiction/masochist,
		"Missing Nose" = /datum/charflaw/missing_nose,
		"Mute" = /datum/charflaw/mute,
		"Narcoleptic" = /datum/charflaw/narcoleptic,
		"Nimrodded" = /datum/charflaw/dull,
		"Nymphomaniac" = /datum/charflaw/addiction/lovefiend,
		"Sadist" = /datum/charflaw/addiction/sadist,
		"Sleepless" = /datum/charflaw/sleepless,
		"Unintelligible" = /datum/charflaw/unintelligible,
		"Unlucky" = /datum/charflaw/unlucky,
	)
	return allowed_vices

/datum/preferences/form_customization/check_vice_pick_conflict(vice_type, show_message = FALSE, mob/user = null)
	return !find_key_by_value(get_vice_picker_options(), vice_type) || ..()

/datum/preferences/form_customization/apply_customization_preset(list/preset)
	. = ..()
	var/list/selected_vices = list()
	for(var/slot in 1 to 6)
		var/field = "vice[slot]"
		var/datum/charflaw/vice = vars[field]
		if(!vice)
			continue
		if(slot > customization_vice_slots || (vice.type in selected_vices) || check_vice_pick_conflict(vice.type) || check_vice_vice_conflict(vice.type, selected_vices))
			vars[field] = null
			qdel(vice)
			continue
		selected_vices += vice.type

/datum/preferences/form_customization/save_character()
	if(!is_current())
		return FALSE
	return account_preferences.save_form_customization(src)

/datum/preferences/form_customization/owns_customization(mob/user)
	return !QDELETED(src) && user?.client && user.client == parent && parent.prefs == account_preferences && default_slot == account_preferences.default_slot && is_current()

/datum/preferences/form_customization/Topic(href, href_list)
	if(!owns_customization(usr))
		return
	if(href_list["profile_action"])
		edit_champion_profile(usr, href_list["profile_action"])
		return
	// Optional sections are disabled at the action boundary too.
	if(!customization_has_virtues && (href_list["virtue_action"] || href_list["edit_natural_armor"]))
		return
	if(customization_traits_only && (href_list["statpack_action"] || href_list["loadout_action"] || href_list["language_action"] || href_list["vice_action"]))
		return
	if((!customization_has_worn_preview && href_list["loadout_action"] == "preview") || href_list["select_loadout_item"])
		return
	return ..()

/datum/preferences/form_customization/customization_allows_statpack(statpack_type)
	return ..() && statpack_type != /datum/statpack/wildcard/virtuous

/datum/preferences/form_customization/customization_changed(mob/user, focus_vice = FALSE)
	if(!owns_customization(user))
		return
	if(!save_character())
		to_chat(user, span_warning("Could not save [customization_title]."))
	return ..()

/datum/preferences/form_customization/proc/load_form_customization(savefile/file)
	var/root = file.cd
	file.cd = "[root]/[save_key]"
	var/list/current
	file["current"] >> current
	if(islist(current))
		apply_customization_preset(current)
	_load_loadout_presets(file)
	load_form_profile(file)
	if(gallery_form && ("champion_profile_version" in file.dir))
		champion_profile = new
		champion_profile.read_profile(file)
	file.cd = root
	return islist(current)

/datum/preferences/form_customization/proc/write_form_customization(savefile/file)
	var/root = file.cd
	file.cd = "[root]/[save_key]"
	WRITE_FILE(file["current"], capture_customization())
	_save_loadout_presets(file)
	save_form_profile(file)
	if(champion_profile)
		champion_profile.write_profile(file)
		account_preferences.saved_champion_gallery[gallery_form] = json_encode(gallery_form_state(champion_profile))
		account_preferences.gallery_changed()
	file.cd = root

/datum/preferences/form_customization/proc/load_form_profile(savefile/file)
	return

/datum/preferences/form_customization/proc/save_form_profile(savefile/file)
	return

/datum/preferences/form_customization/gnoll
	customization_title = "Gnoll Character Customization"
	customization_window = "gnoll_character_custom"
	save_key = "gnoll_customization"
	species_type = /datum/species/gnoll

/datum/preferences/form_customization/gnoll/load_form_customization(savefile/file)
	if(..())
		return TRUE
	// Original Gnoll saves only stored a statpack in the character directory.
	var/legacy_statpack
	file["gnoll_statpack"] >> legacy_statpack
	if(customization_allows_statpack(legacy_statpack))
		statpack = new legacy_statpack()
	return FALSE

/datum/preferences/form_customization/gnoll/write_form_customization(savefile/file)
	..()
	WRITE_FILE(file["gnoll_statpack"], preferences_typepath_or_null(statpack))

/// Shared editor for forms with an independent appearance.
/datum/preferences/form_customization/appearance
	customization_allows_empty_statpack = TRUE
	statpack = null
	var/form_label
	var/default_name_hint = "your Character Sheet name"
	var/form_name
	var/form_voice_color
	var/form_pronouns
	var/form_body_type
	var/anatomy_default = "inherit"
	var/list/form_anatomy

/datum/preferences/form_customization/appearance/New(datum/preferences/account_preferences)
	..()
	form_anatomy = list("penis" = anatomy_default, "vagina" = anatomy_default, "breasts" = anatomy_default)

/datum/preferences/form_customization/appearance/proc/get_anatomy_options()
	var/list/options = form_anatomy_options()
	if(anatomy_default == "default")
		options = options.Copy()
		options["Use [form_label] Anatomy"] = "default"
	return options

/datum/preferences/form_customization/appearance/proc/display_form_name()
	return form_name || account_preferences.real_name || "Set name"

/datum/preferences/form_customization/appearance/proc/render_appearance_preview(mob/user)
	return ""

/datum/preferences/form_customization/appearance/load_form_profile(savefile/file)
	file["name"] >> form_name
	file["voice_color"] >> form_voice_color
	file["pronouns"] >> form_pronouns
	file["body_type"] >> form_body_type
	var/list/anatomy
	file["anatomy"] >> anatomy
	if(islist(anatomy))
		for(var/part in form_anatomy)
			form_anatomy[part] = (anatomy[part] == "default" && anatomy_default == "default") ? "default" : sanitize_form_anatomy(anatomy[part], anatomy_default)
	form_name = istext(form_name) ? reject_bad_name(form_name) : null
	form_voice_color = istext(form_voice_color) && length(form_voice_color) ? sanitize_hexcolor(form_voice_color) : null
	if(!(form_pronouns in list(HE_HIM, SHE_HER, THEY_THEM, IT_ITS)))
		form_pronouns = null
	if(!(form_body_type in list(MALE, FEMALE)))
		form_body_type = null

/datum/preferences/form_customization/appearance/save_form_profile(savefile/file)
	WRITE_FILE(file["name"], form_name)
	WRITE_FILE(file["voice_color"], form_voice_color)
	WRITE_FILE(file["pronouns"], form_pronouns)
	WRITE_FILE(file["body_type"], form_body_type)
	WRITE_FILE(file["anatomy"], form_anatomy)

/datum/preferences/form_customization/appearance/show_champion_form(mob/user)
	if(!owns_customization(user))
		return

	var/link = "byond://?src=[REF(src)]"
	var/name_label = html_encode(display_form_name())
	var/voice_color_label = form_voice_color || account_preferences.voice_color
	var/pronoun_label = form_pronouns || account_preferences.pronouns
	var/body_type_label = (form_body_type || account_preferences.gender) == FEMALE ? "Female" : "Male"
	var/list/page = list(
		"<p>These choices are saved in the current slot and apply when you take [form_label] form.</p>",
		"<b>Name:</b> <a href='[link];appearance_option=name'>[name_label]</a><br>",
		"<b>Voice color:</b> <a href='[link];appearance_option=voice_color' title='Voice color'>[form_preferences_color_swatch(voice_color_label)]</a><br>",
		"<b>Pronouns:</b> <a href='[link];appearance_option=pronouns'>[html_encode(pronoun_label)]</a><br>",
		"<b>Body type:</b> <a href='[link];appearance_option=body_type'>[body_type_label]</a><br>",
		form_anatomy_rows(form_anatomy, "[link];appearance_option=anatomy", get_anatomy_options()),
		"<br><a href='[link];appearance_option=traits'>[customization_traits_only ? "Traits" : "Traits &amp; Loadout"]</a><br>",
		render_appearance_preview(user) + champion_profile_links(link, title = "[form_label] Profile"),
		"<p>Changes save automatically.</p>",
	)
	show_form_preferences_window(user, "[gallery_form]_prefs", customization_title, page)

/datum/preferences/form_customization/appearance/Topic(href, href_list)
	var/option = href_list["appearance_option"]
	if(!option)
		return ..()
	var/mob/user = usr
	if(!owns_customization(user))
		return
	if(option == "traits")
		open_vices_menu(user)
		return

	if(option == "anatomy")
		var/part = href_list["part"]
		if(!(part in form_anatomy))
			return
		var/list/options = get_anatomy_options()
		var/choice = tgui_input_list(user, "Choose your [form_label]'s anatomy.", customization_title, options, default = find_key_by_value(options, form_anatomy[part]))
		if(!(choice in options) || !owns_customization(user))
			return
		form_anatomy[part] = options[choice]
		if(!save_character())
			to_chat(user, span_warning("Could not save [form_label] preferences."))
		show_champion_form(user)
		return

	var/field
	var/value
	var/static/list/pronoun_options = list("Use Character Sheet" = "", "He/Him" = HE_HIM, "She/Her" = SHE_HER, "They/Them" = THEY_THEM, "It/Its" = IT_ITS)
	var/static/list/body_type_options = list("Use Character Sheet" = "", "Male" = MALE, "Female" = FEMALE)
	switch(option)
		if("name")
			field = NAMEOF(src, form_name)
			value = tgui_input_text(user, "Enter a name, or leave it blank to use [default_name_hint].", customization_title, form_name, MAX_NAME_LEN, encode = FALSE)
			if(isnull(value))
				return
			value = trim(value)
			if(length(value))
				value = reject_bad_name(value)
				if(!value)
					to_chat(user, span_warning("That [form_label] name is invalid."))
					return
		if("voice_color")
			field = NAMEOF(src, form_voice_color)
			var/list/color_options = list("Change Color", "Use Character Sheet")
			var/choice = tgui_input_list(user, "Set your [form_label]'s voice color.", customization_title, color_options)
			if(!choice || !owns_customization(user))
				return
			if(choice == "Change Color")
				value = color_pick_sanitized(user, "Choose your [form_label]'s voice color.", customization_title, sanitize_hexcolor(form_voice_color || account_preferences.voice_color, 6, TRUE, "a0a0a0"))
				if(!value)
					return
				value = sanitize_hexcolor(value)
		if("pronouns", "body_type")
			field = option == "pronouns" ? NAMEOF(src, form_pronouns) : NAMEOF(src, form_body_type)
			var/list/options = option == "pronouns" ? pronoun_options : body_type_options
			var/choice = tgui_input_list(user, option == "pronouns" ? "Choose pronouns." : "Choose a body type.", customization_title, options, default = find_key_by_value(options, vars[field] || ""))
			if(!(choice in options))
				return
			value = options[choice]
		else
			return

	if(!owns_customization(user))
		return
	vars[field] = value || null
	if(!save_character())
		to_chat(user, span_warning("Could not save [form_label] preferences."))
	show_champion_form(user)

/datum/preferences/form_customization/dragon
	parent_type = /datum/preferences/form_customization/appearance
	customization_title = "Dragon Character Customization"
	customization_window = "dragon_character_custom"
	save_key = "dragon_customization"
	species_type = /datum/species/dragon
	gallery_form = GALLERY_FORM_DRAGON
	form_label = "Dragon"
	var/dragon_flavortext
	var/dragon_ooc_notes

/datum/preferences/form_customization/dragon/New(datum/preferences/account_preferences)
	..()
	dragon_colors = default_dragon_colors()
	// Older Dragon characters used the ordinary slot's statpack. Use it as the initial pick.
	var/legacy_statpack = account_preferences?.statpack?.type
	if(customization_allows_statpack(legacy_statpack))
		statpack = new legacy_statpack()

/datum/preferences/form_customization/dragon/load_form_profile(savefile/file)
	..()
	var/list/saved_colors
	file["dragon_colors"] >> saved_colors
	dragon_colors = normalize_dragon_colors(saved_colors)
	pending_colors = null
	file["flavortext"] >> dragon_flavortext
	file["ooc_notes"] >> dragon_ooc_notes
	if(!istext(dragon_flavortext))
		dragon_flavortext = null
	if(!istext(dragon_ooc_notes))
		dragon_ooc_notes = null

/datum/preferences/form_customization/dragon/save_form_profile(savefile/file)
	..()
	WRITE_FILE(file["dragon_colors"], dragon_colors)
	if(!champion_profile)
		WRITE_FILE(file["flavortext"], dragon_flavortext)
		WRITE_FILE(file["ooc_notes"], dragon_ooc_notes)

/datum/preferences/form_customization/werewolf
	parent_type = /datum/preferences/form_customization/appearance
	customization_title = "Werewolf Character Customization"
	customization_window = "werewolf_character_custom"
	customization_traits_only = TRUE
	customization_vice_slots = 0
	save_key = "werewolf_customization"
	species_type = /datum/species/werewolf
	gallery_form = GALLERY_FORM_WEREWOLF
	form_label = "Werewolf"
	default_name_hint = "a generated Werewolf name"
	anatomy_default = "default"

/// Drop retired Werewolf choices from both active settings and all three saved presets.
/datum/preferences/form_customization/werewolf/proc/strip_retired_choices(list/preset)
	if(!islist(preset))
		return null
	var/list/filtered = preset.Copy()
	filtered -= list("statpack", "extra_language", "extra_language_1", "extra_language_2")
	var/list/saved_quirks = filtered["quirks"]
	if(islist(saved_quirks))
		filtered["quirks"] = saved_quirks - list(
			/datum/quirk/assassintarget, "[/datum/quirk/assassintarget]",
			/datum/quirk/werewolf_hunted, "[/datum/quirk/werewolf_hunted]",
		)
	for(var/field in preset)
		if(copytext(field, 1, 8) == "loadout" || copytext(field, 1, 5) == "vice")
			filtered -= field
	return filtered

/datum/preferences/form_customization/werewolf/capture_customization()
	return strip_retired_choices(..())

/datum/preferences/form_customization/werewolf/apply_customization_preset(list/preset)
	return ..(strip_retired_choices(preset))

/datum/preferences/form_customization/werewolf/load_form_customization(savefile/file)
	. = ..()
	for(var/slot in 1 to 3)
		var/field = "loadout_preset_[slot]"
		vars[field] = strip_retired_choices(vars[field])

/datum/preferences/form_customization/werewolf/display_form_name()
	return form_name || "Generated Werewolf name"

/datum/preferences/form_customization/werewolf/render_appearance_preview(mob/user)
	var/icon/wolf = icon('icons/roguetown/mob/monster/werewolf.dmi', (form_body_type || account_preferences.gender) == FEMALE ? "wwolf_f" : "wwolf_m", SOUTH)
	return "<h3>Werewolf preview</h3>[icon2html(wolf, user.client)]"

/datum/preferences/form_customization/familiar
	customization_title = "Familiar Character Customization"
	customization_window = "familiar_character_custom"
	customization_allows_empty_statpack = TRUE
	save_key = "familiar_customization"
	species_type = /datum/species/familiar
	gallery_form = GALLERY_FORM_FAMILIAR
	statpack = null

/// Which sub-character editor describes this body's species?
/mob/living/carbon/human/proc/character_form_type()
	if(!dna?.species)
		return null
	for(var/datum/preferences/form_customization/form_type as anything in subtypesof(/datum/preferences/form_customization))
		var/species_type = initial(form_type.species_type)
		if(species_type && istype(dna.species, species_type))
			return form_type
	return null

/// Which character customization supplies gameplay settings for this body?
/mob/living/carbon/human/proc/get_character_customization()
	RETURN_TYPE(/datum/preferences)
	var/datum/preferences/prefs = client?.prefs
	if(!prefs)
		return null
	var/form_type = character_form_type()
	return form_type ? prefs.get_form_customization(form_type) : prefs

/datum/preferences/form_customization/proc/get_form_vice_types()
	. = list()
	for(var/slot in 1 to customization_vice_slots)
		var/datum/charflaw/vice = vars["vice[slot]"]
		if(vice && !check_vice_pick_conflict(vice.type))
			. += vice.type

/datum/preferences/form_customization/proc/apply_form_vices(mob/living/carbon/human/character, spawning = FALSE)
	var/list/selected_vices = get_form_vice_types()
	var/is_gnoll = istype(character.dna?.species, /datum/species/gnoll)
	for(var/vice_type in character.form_preference_vices?.Copy())
		var/datum/charflaw/old_vice = character.form_preference_vices[vice_type]
		var/is_applied = !QDELETED(old_vice) && ((old_vice in character.vices) || character.charflaw == old_vice)
		if(is_applied && (vice_type in selected_vices))
			continue
		character.form_preference_vices -= vice_type
		if(!is_applied)
			continue
		character.vices -= old_vice
		if(character.charflaw == old_vice)
			character.charflaw = length(character.vices) ? character.vices[1] : null
		old_vice.on_removal(character)
		qdel(old_vice)

	for(var/vice_type in selected_vices)
		if(is_gnoll && vice_type == /datum/charflaw/addiction/sadist)
			character.remove_gnoll_sadism()
		if(character.has_flaw(vice_type))
			continue
		var/datum/charflaw/new_vice = new vice_type()
		LAZYSET(character.form_preference_vices, vice_type, new_vice)
		character.vices += new_vice
		character.charflaw ||= new_vice
		new_vice.on_mob_creation(character, !spawning)
		new_vice.apply_post_equipment(character)

	if(is_gnoll)
		character.ensure_gnoll_sadism()

/// Apply form-only choices once, after class equipment and traits are in place.
/datum/preferences/form_customization/proc/apply_to_spawn(mob/living/carbon/human/character)
	if(character.form_customization_applied)
		return
	character.form_customization_applied = TRUE
	apply_form_vices(character, spawning = TRUE)
	apply_prefs_quirks(character, customization = src)
	apply_prefs_loadout(character, src)
	apply_form_languages(character, purchase = TRUE)

/// Restore languages previously purchased on this body. New purchases happen during spawn setup.
/datum/preferences/form_customization/proc/apply_form_languages(mob/living/carbon/human/character, purchase = FALSE)
	var/static/list/language_costs = list("extra_language" = 0, "extra_language_1" = 2, "extra_language_2" = 4)
	for(var/language_slot in language_costs)
		var/language = vars[language_slot]
		if(!ispath(language, /datum/language) || character.has_language(language))
			continue
		var/cost = language_costs[language_slot]
		if(cost && !character.form_purchased_languages?[language])
			if(!purchase || character.get_triumphs() < cost || character.spend_spawn_triumphs(cost) != cost)
				continue
			LAZYSET(character.form_purchased_languages, language, TRUE)
		character.grant_language(language)

/// A transformation creates a fresh body, but purchases belong to the original body for the round.
/datum/preferences/form_customization/werewolf/proc/apply_to_transformation(mob/living/carbon/human/species/werewolf/wolf, mob/living/carbon/human/original)
	if(isnull(original.werewolf_purchased_quirks))
		original.werewolf_purchased_quirks = list()
		apply_prefs_quirks(wolf, customization = src, applied_quirks = original.werewolf_purchased_quirks)
	else
		for(var/quirk_type in original.werewolf_purchased_quirks)
			var/datum/quirk/quirk = new quirk_type()
			apply_customization_quirk(wolf, quirk, src)
	// The temporary body carries the character's existing round-end rebate.
	wolf.unspent_quirk_points = original.unspent_quirk_points

/mob/living/carbon/human/proc/apply_form_customization_to_spawn()
	var/datum/preferences/form_customization/form = get_character_customization()
	if(istype(form))
		form.apply_to_spawn(src)

/mob/living/carbon/human
	var/form_customization_applied = FALSE

/mob/living/carbon/human/proc/apply_form_anatomy(datum/preferences/character_prefs, list/anatomy, load_character_anatomy = TRUE, live_refresh = FALSE, pintle_type = /obj/item/organ/penis/knotted/big)
	if(character_prefs && load_character_anatomy)
		var/list/inherited_slots = list()
		if(anatomy["penis"] == "inherit")
			inherited_slots += list(ORGAN_SLOT_PENIS, ORGAN_SLOT_TESTICLES)
		if(anatomy["vagina"] == "inherit")
			inherited_slots += ORGAN_SLOT_VAGINA
		if(anatomy["breasts"] == "inherit")
			inherited_slots += ORGAN_SLOT_BREASTS
		if(length(inherited_slots))
			apply_saved_form_anatomy(character_prefs, inherited_slots, live_refresh)

	if(!(anatomy["penis"] in list("inherit", "default")))
		var/obj/item/organ/penis/penis = getorganslot(ORGAN_SLOT_PENIS)
		var/obj/item/organ/testicles/testicles = getorganslot(ORGAN_SLOT_TESTICLES)
		if(anatomy["penis"])
			// The Gnoll species trait grants the gameplay effects to a Large pintle.
			// A carried-over pintle of any other kind is swapped out.
			if(penis && penis.type != pintle_type)
				penis.Remove(src)
				qdel(penis)
				penis = null
			if(!penis)
				penis = new pintle_type()
				penis.Insert(src, TRUE, FALSE)
			if(!testicles)
				testicles = new()
				testicles.ball_size = MAX_TESTICLES_SIZE
				testicles.Insert(src, TRUE, FALSE)
		else
			if(penis)
				penis.Remove(src)
				qdel(penis)
			if(testicles)
				testicles.Remove(src)
				qdel(testicles)

	if(!(anatomy["vagina"] in list("inherit", "default")))
		var/obj/item/organ/vagina/vagina = getorganslot(ORGAN_SLOT_VAGINA)
		if(anatomy["vagina"])
			if(!vagina)
				vagina = new /obj/item/organ/vagina()
				vagina.accessory_type = /datum/sprite_accessory/vagina/furred
				vagina.Insert(src, TRUE, FALSE)
		else if(vagina)
			vagina.Remove(src)
			qdel(vagina)

	if(!(anatomy["breasts"] in list("inherit", "default")))
		var/obj/item/organ/breasts/breasts = getorganslot(ORGAN_SLOT_BREASTS)
		if(anatomy["breasts"])
			if(!breasts)
				breasts = new()
				breasts.Insert(src, TRUE, FALSE)
		else if(breasts)
			breasts.Remove(src)
			qdel(breasts)

	for(var/slot in list(ORGAN_SLOT_PENIS, ORGAN_SLOT_TESTICLES, ORGAN_SLOT_VAGINA, ORGAN_SLOT_BREASTS))
		var/obj/item/organ/organ = getorganslot(slot)
		if(organ)
			dna.organ_dna[slot] = organ.create_organ_dna()
		else
			dna.organ_dna -= slot

	update_body()

/// Build the inherited slots from the current character's customizers, including absent organs.
/mob/living/carbon/human/proc/apply_saved_form_anatomy(datum/preferences/character_prefs, list/inherited_slots, live_refresh = FALSE)
	var/list/organ_dna = character_prefs.get_organ_dna_list(inherited_slots)
	for(var/slot in inherited_slots)
		var/datum/organ_dna/saved_organ = organ_dna[slot]
		var/obj/item/organ/old_organ = getorganslot(slot)
		if(saved_organ?.can_create_organ())
			if(live_refresh && old_organ?.type == saved_organ.organ_type)
				saved_organ.imprint_organ(old_organ)
				character_prefs.customize_organ(old_organ)
			else
				var/obj/item/organ/new_organ = saved_organ.create_organ()
				character_prefs.customize_organ(new_organ)
				new_organ.Insert(src, TRUE, FALSE)
		else if(old_organ)
			old_organ.Remove(src, TRUE)
			qdel(old_organ)
	QDEL_LIST_ASSOC_VAL(organ_dna)
