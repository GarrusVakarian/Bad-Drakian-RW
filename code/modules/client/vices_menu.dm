/proc/sanitize_natural_armor_text(value)
	return trim(copytext_char(sanitize_text(value), 1, 201))

/datum/preferences/proc/has_natural_armor_virtue()
	return istype(virtue, /datum/virtue/combat/tough_hide) || (statpack?.name == "Virtuous" && istype(virtuetwo, /datum/virtue/combat/tough_hide))

/// Keep the first hypnosis variant and prefer existing size bonuses over an invalid Small Frame pick.
/datum/preferences/proc/normalize_selected_quirks()
	if(!length(quirks))
		return
	var/found = FALSE
	var/small_frame = FALSE
	var/list/normalized = list()
	for(var/datum/quirk/quirk in quirks)
		if(istype(quirk, /datum/quirk/hypnotic_gaze))
			if(found)
				continue
			found = TRUE
		else if(istype(quirk, /datum/quirk/smallframe))
			if(small_frame || istype(pref_species, /datum/species/seelie) || has_quirk(/datum/quirk/largeframe) || check_quirk_virtue_conflict(quirk.type))
				continue
			small_frame = TRUE
		normalized += quirk
	quirks = normalized

/datum/preferences/proc/get_customization_pick(typepath)
	if(!typepath)
		return null
	return GLOB.virtues[typepath] || GLOB.quirks[typepath]

// Virtue packs should count for every virtue they contain when considering incompatibilities.
/datum/preferences/proc/get_virtue_effective_types(virtue_typepath)
	var/list/types = list()
	if(!virtue_typepath)
		return types
	types += virtue_typepath
	if(ispath(virtue_typepath, /datum/virtue/pack))
		var/datum/virtue/pack/P = GLOB.virtues[virtue_typepath]
		if(P)
			types += P.granted_virtues
	return types

/datum/preferences/proc/has_intellectual_background()
	if(!customization_has_virtues)
		return FALSE
	if(istype(virtue_background, /datum/virtue/background/linguist))
		return TRUE
	if(/datum/virtue/background/linguist in get_virtue_effective_types(virtue?.type))
		return TRUE
	return statpack?.name == "Virtuous" && (/datum/virtue/background/linguist in get_virtue_effective_types(virtuetwo?.type))

/datum/preferences/proc/sanitize_intellectual_languages(list/saved)
	var/list/result = list()
	if(!islist(saved))
		return result
	var/list/options = intellectual_language_options()
	for(var/lang in saved)
		if(istext(lang) && options[lang])
			result |= lang
			if(length(result) == 3)
				break
	return result

/datum/preferences/proc/available_intellectual_languages()
	var/list/options = intellectual_language_options()
	var/list/available = list()
	var/free_language = origin?.origin_language || extra_language
	for(var/lang in options)
		var/path = options[lang]
		if((path in pref_species.languages) || path == free_language || path == extra_language_1 || path == extra_language_2)
			continue
		available += lang
	return available

/datum/preferences/proc/get_intellectual_languages()
	if(!has_intellectual_background())
		return list()
	return intellectual_languages & available_intellectual_languages()

/datum/preferences/proc/get_intellectual_language_paths()
	var/list/paths = list()
	var/list/options = intellectual_language_options()
	for(var/lang in get_intellectual_languages())
		paths += options[lang]
	return paths

/datum/preferences/proc/check_pick_virtue_conflict(pick_type, existing_type, show_message = FALSE, mob/user = null)
	if(!pick_type || !existing_type)
		return FALSE
	var/datum/customization_trait/pick = get_customization_pick(pick_type)
	var/datum/customization_trait/existing = get_customization_pick(existing_type)
	if(!pick || !existing)
		return FALSE
	if(pick.shares_prosthetic_zone(existing))
		if(show_message && user)
			to_chat(user, span_warning("[pick.name] and [existing.name] replace the same limb."))
		return TRUE
	var/list/pick_effective = get_virtue_effective_types(pick_type)
	var/list/existing_effective = get_virtue_effective_types(existing_type)
	if(length(pick.incompatible_virtues))
		for(var/t in existing_effective)
			if(t in pick.incompatible_virtues)
				if(show_message && user)
					to_chat(user, span_warning("[pick.name] conflicts with [existing.name]!"))
				return TRUE
	if(length(existing.incompatible_virtues))
		for(var/t in pick_effective)
			if(t in existing.incompatible_virtues)
				if(show_message && user)
					to_chat(user, span_warning("[pick.name] conflicts with [existing.name]!"))
				return TRUE
	return FALSE

/datum/preferences/proc/check_pick_vice_conflict(pick_type, show_message = FALSE, mob/user = null)
	var/datum/customization_trait/pick = get_customization_pick(pick_type)
	if(!pick || (!length(pick.incompatible_vices) && !length(pick.get_fitted_prosthetics())))
		return FALSE
	for(var/i = 1 to 6)
		var/datum/charflaw/vice = vars["vice[i]"]
		if(vice && ((vice.type in pick.incompatible_vices) || pick.fitted_prosthetic_conflicts_with_vice(vice.type)))
			if(show_message && user)
				to_chat(user, span_warning("[pick.name] conflicts with [vice.name] vice!"))
			return TRUE
	return FALSE

/datum/preferences/proc/check_pick_quirk_conflict(pick_type, show_message = FALSE, mob/user = null)
	var/datum/customization_trait/pick = get_customization_pick(pick_type)
	if(!pick)
		return FALSE
	for(var/datum/quirk/Q in quirks)
		if(!Q || Q.type == pick_type)
			continue
		if(pick.shares_prosthetic_zone(Q))
			if(show_message && user)
				to_chat(user, span_warning("[pick.name] and [Q.name] replace the same limb."))
			return TRUE
		if(length(pick.incompatible_quirks) && (Q.type in pick.incompatible_quirks))
			if(show_message && user)
				to_chat(user, span_warning("[pick.name] conflicts with [Q.name]!"))
			return TRUE
		if(length(Q.incompatible_quirks) && (pick_type in Q.incompatible_quirks))
			if(show_message && user)
				to_chat(user, span_warning("[pick.name] conflicts with [Q.name]!"))
			return TRUE
	return FALSE

/// The vice choices shown in this editor. Form preferences supply their own list.
/datum/preferences/proc/get_vice_picker_options()
	return GLOB.character_flaws

/datum/preferences/proc/check_vice_pick_conflict(vice_type, show_message = FALSE, mob/user = null)
	if(!vice_type)
		return FALSE
	if(vice_conflicts_with_species(vice_type, pref_species))
		return TRUE
	var/datum/charflaw/candidate_vice = GLOB.charflaw_singletons[vice_type]
	if(candidate_vice && !candidate_vice.fits_prosthetic_preferences(src))
		return TRUE
	var/list/held = list()
	if(virtue)
		held += virtue
	if(virtuetwo)
		held += virtuetwo
	if(virtue_background)
		held += virtue_background
	held += quirks
	for(var/datum/customization_trait/pick in held)
		if((vice_type in pick.incompatible_vices) || pick.fitted_prosthetic_conflicts_with_vice(vice_type))
			if(show_message && user)
				var/datum/charflaw/vice = GLOB.charflaw_singletons[vice_type]
				to_chat(user, span_warning("[vice?.name || "This vice"] conflicts with [pick.name]!"))
			return TRUE
	return FALSE

/datum/preferences/proc/check_quirk_virtue_conflict(quirk_type, show_message = FALSE, mob/user = null)
	if(quirk_type == /datum/quirk/resident && has_resident_virtue())
		if(show_message && user)
			to_chat(user, span_warning("Your selected virtues already grant Resident."))
		return TRUE
	for(var/datum/virtue/virt in list(virtue, statpack?.name == "Virtuous" ? virtuetwo : null, virtue_background))
		if(virt && quirk_type != /datum/quirk/resident && check_pick_virtue_conflict(quirk_type, virt.type, show_message, user))
			return TRUE
	return FALSE

/datum/preferences/proc/check_virtue_quirk_conflict(virtue_type, show_message = FALSE, mob/user = null)
	for(var/datum/quirk/Q in quirks)
		if(Q && check_pick_virtue_conflict(virtue_type, Q.type, show_message, user))
			return TRUE
	return FALSE

/datum/preferences/proc/check_vice_vice_conflict(vice_type, list/selected_vices, show_message = FALSE, mob/user = null)
	// Check for vice conflicts

	// === EYE-RELATED CONFLICTS ===
	// Bad Sight conflicts with: Cyclops (R), Cyclops (L), Blindness
	if(vice_type == /datum/charflaw/badsight)
		if(/datum/charflaw/noeyer in selected_vices)
			if(show_message && user)
				to_chat(user, span_warning("Bad Sight vice conflicts with Cyclops (R) vice!"))
			return TRUE
		if(/datum/charflaw/noeyel in selected_vices)
			if(show_message && user)
				to_chat(user, span_warning("Bad Sight vice conflicts with Cyclops (L) vice!"))
			return TRUE
		if(/datum/charflaw/noeyeall in selected_vices)
			if(show_message && user)
				to_chat(user, span_warning("Bad Sight vice conflicts with Blindness vice!"))
			return TRUE
		if(/datum/charflaw/colorblind in selected_vices)
			if(show_message && user)
				to_chat(user, span_warning("Bad Sight vice conflicts with Colorblind vice!"))
			return TRUE

	// Cyclops (R) conflicts with: Bad Sight, Cyclops (L), Blindness, Colorblind
	if(vice_type == /datum/charflaw/noeyer)
		if(/datum/charflaw/badsight in selected_vices)
			if(show_message && user)
				to_chat(user, span_warning("Cyclops (R) vice conflicts with Bad Sight vice!"))
			return TRUE
		if(/datum/charflaw/noeyel in selected_vices)
			if(show_message && user)
				to_chat(user, span_warning("Cyclops (R) vice conflicts with Cyclops (L) vice!"))
			return TRUE
		if(/datum/charflaw/noeyeall in selected_vices)
			if(show_message && user)
				to_chat(user, span_warning("Cyclops (R) vice conflicts with Blindness vice!"))
			return TRUE
		if(/datum/charflaw/colorblind in selected_vices)
			if(show_message && user)
				to_chat(user, span_warning("Cyclops (R) vice conflicts with Colorblind vice!"))
			return TRUE

	// Cyclops (L) conflicts with: Bad Sight, Cyclops (R), Blindness, Colorblind
	if(vice_type == /datum/charflaw/noeyel)
		if(/datum/charflaw/badsight in selected_vices)
			if(show_message && user)
				to_chat(user, span_warning("Cyclops (L) vice conflicts with Bad Sight vice!"))
			return TRUE
		if(/datum/charflaw/noeyer in selected_vices)
			if(show_message && user)
				to_chat(user, span_warning("Cyclops (L) vice conflicts with Cyclops (R) vice!"))
			return TRUE
		if(/datum/charflaw/noeyeall in selected_vices)
			if(show_message && user)
				to_chat(user, span_warning("Cyclops (L) vice conflicts with Blindness vice!"))
			return TRUE
		if(/datum/charflaw/colorblind in selected_vices)
			if(show_message && user)
				to_chat(user, span_warning("Cyclops (L) vice conflicts with Colorblind vice!"))
			return TRUE

	// Blindness conflicts with: Bad Sight, Cyclops (R), Cyclops (L), Colorblind
	if(vice_type == /datum/charflaw/noeyeall)
		if(/datum/charflaw/badsight in selected_vices)
			if(show_message && user)
				to_chat(user, span_warning("Blindness vice conflicts with Bad Sight vice!"))
			return TRUE
		if(/datum/charflaw/noeyer in selected_vices)
			if(show_message && user)
				to_chat(user, span_warning("Blindness vice conflicts with Cyclops (R) vice!"))
			return TRUE
		if(/datum/charflaw/noeyel in selected_vices)
			if(show_message && user)
				to_chat(user, span_warning("Blindness vice conflicts with Cyclops (L) vice!"))
			return TRUE
		if(/datum/charflaw/colorblind in selected_vices)
			if(show_message && user)
				to_chat(user, span_warning("Blindness vice conflicts with Colorblind vice!"))
			return TRUE

	// Colorblind conflicts with: Bad Sight, Cyclops (R), Cyclops (L), Blindness
	if(vice_type == /datum/charflaw/colorblind)
		if(/datum/charflaw/badsight in selected_vices)
			if(show_message && user)
				to_chat(user, span_warning("Colorblind vice conflicts with Bad Sight vice!"))
			return TRUE
		if(/datum/charflaw/noeyer in selected_vices)
			if(show_message && user)
				to_chat(user, span_warning("Colorblind vice conflicts with Cyclops (R) vice!"))
			return TRUE
		if(/datum/charflaw/noeyel in selected_vices)
			if(show_message && user)
				to_chat(user, span_warning("Colorblind vice conflicts with Cyclops (L) vice!"))
			return TRUE
		if(/datum/charflaw/noeyeall in selected_vices)
			if(show_message && user)
				to_chat(user, span_warning("Colorblind vice conflicts with Blindness vice!"))
			return TRUE

	// === SLEEP-RELATED CONFLICTS ===
	if(vice_type == /datum/charflaw/heavy_eyelids)
		if((/datum/charflaw/narcoleptic in selected_vices) || (/datum/charflaw/sleepless in selected_vices))
			if(show_message && user)
				to_chat(user, span_warning("Heavy Eyelids conflicts with Narcoleptic and Sleepless."))
			return TRUE
	else if(vice_type == /datum/charflaw/narcoleptic || vice_type == /datum/charflaw/sleepless)
		if(/datum/charflaw/heavy_eyelids in selected_vices)
			if(show_message && user)
				to_chat(user, span_warning("Heavy Eyelids conflicts with Narcoleptic and Sleepless."))
			return TRUE

	// Narcoleptic conflicts with: Insomnia (can't have both sleep disorders)
	if(vice_type == /datum/charflaw/narcoleptic)
		if(/datum/charflaw/sleepless in selected_vices)
			if(show_message && user)
				to_chat(user, span_warning("Narcoleptic vice conflicts with Sleepless vice - you can't have both sleep disorders!"))
			return TRUE

	// Insomnia conflicts with: Narcoleptic
	if(vice_type == /datum/charflaw/sleepless)
		if(/datum/charflaw/narcoleptic in selected_vices)
			if(show_message && user)
				to_chat(user, span_warning("Sleepless vice conflicts with Narcoleptic vice - you can't have both sleep disorders!"))
			return TRUE

	// === SPEECH-RELATED CONFLICTS ===
	// Mute conflicts with: Unintelligible (can't have both speech impediments)
	if(vice_type == /datum/charflaw/mute)
		if(/datum/charflaw/unintelligible in selected_vices)
			if(show_message && user)
				to_chat(user, span_warning("Mute vice conflicts with Unintelligible vice - you can't have both speech impediments!"))
			return TRUE

	// Unintelligible conflicts with: Mute
	if(vice_type == /datum/charflaw/unintelligible)
		if(/datum/charflaw/mute in selected_vices)
			if(show_message && user)
				to_chat(user, span_warning("Unintelligible vice conflicts with Mute vice - you can't have both speech impediments!"))
			return TRUE

	return FALSE

// Global cache for loadout item icons to prevent memory leaks
GLOBAL_LIST_EMPTY(cached_loadout_icons)

/datum/preferences/proc/save_to_history()
	// Initialize history list if null
	if(!customization_history)
		customization_history = list()

	// Save current state to history (max 10 entries)
	var/list/snapshot = list(
		"statpack" = statpack,
		"virtue" = virtue,
		"virtuetwo" = virtuetwo,
		"virtue_background" = virtue_background,
		"natural_armor_name" = natural_armor_name,
		"natural_armor_desc" = natural_armor_desc,
		"quirks" = quirks.Copy(),
		"second_voice_bark" = second_voice_bark?.Copy(),
		"virgin_attraction" = sanitize_virgin_attraction(virgin_attraction),
		"assassin_mark_type" = sanitize_assassin_mark_type(assassin_mark_type),
		"gnoll_tracking_unwarned" = gnoll_tracking_unwarned == TRUE,
		"werewolf_tracking_unwarned" = werewolf_tracking_unwarned == TRUE,
		"vice1" = vice1,
		"vice2" = vice2,
		"vice3" = vice3,
		"vice4" = vice4,
		"vice5" = vice5,
		"vice6" = vice6,
		"redolent_type" = redolent_type,
		"redolent_scent" = redolent_scent,
		"sleep_talk_phrase" = sleep_talk_phrase,
		"hypnotic_gaze_text" = hypnotic_gaze_text,
		"hypnotic_gaze_text_version" = 1,
		"hypnotic_gaze_style" = hypnotic_gaze_style,
		"hypnotic_presence_text" = hypnotic_presence_text,
		"hypnotic_presence_style" = hypnotic_presence_style,
		"milk_production_size" = milk_production_size,
		"bite_venom_choice" = bite_venom_choice,
		"breast_milk_choice" = breast_milk_choice,
		"loadout" = loadout,
		"loadout2" = loadout2,
		"loadout3" = loadout3,
		"loadout4" = loadout4,
		"loadout5" = loadout5,
		"loadout6" = loadout6,
		"loadout7" = loadout7,
		"loadout8" = loadout8,
		"loadout9" = loadout9,
		"loadout10" = loadout10,
		"loadout11" = loadout11,
		"loadout12" = loadout12,
		"loadout_markdown_fields" = normalize_loadout_markdown_fields(loadout_markdown_fields),
		"loadout_detail_colors" = loadout_detail_colors.Copy(),
		"loadout_1_name" = loadout_1_name,
		"loadout_2_name" = loadout_2_name,
		"loadout_3_name" = loadout_3_name,
		"loadout_4_name" = loadout_4_name,
		"loadout_5_name" = loadout_5_name,
		"loadout_6_name" = loadout_6_name,
		"loadout_7_name" = loadout_7_name,
		"loadout_8_name" = loadout_8_name,
		"loadout_9_name" = loadout_9_name,
		"loadout_10_name" = loadout_10_name,
		"loadout_11_name" = loadout_11_name,
		"loadout_12_name" = loadout_12_name,
		"loadout_1_desc" = loadout_1_desc,
		"loadout_2_desc" = loadout_2_desc,
		"loadout_3_desc" = loadout_3_desc,
		"loadout_4_desc" = loadout_4_desc,
		"loadout_5_desc" = loadout_5_desc,
		"loadout_6_desc" = loadout_6_desc,
		"loadout_7_desc" = loadout_7_desc,
		"loadout_8_desc" = loadout_8_desc,
		"loadout_9_desc" = loadout_9_desc,
		"loadout_10_desc" = loadout_10_desc,
		"loadout_11_desc" = loadout_11_desc,
		"loadout_12_desc" = loadout_12_desc,
		"loadout_1_hex" = loadout_1_hex,
		"loadout_2_hex" = loadout_2_hex,
		"loadout_3_hex" = loadout_3_hex,
		"loadout_4_hex" = loadout_4_hex,
		"loadout_5_hex" = loadout_5_hex,
		"loadout_6_hex" = loadout_6_hex,
		"loadout_7_hex" = loadout_7_hex,
		"loadout_8_hex" = loadout_8_hex,
		"loadout_9_hex" = loadout_9_hex,
		"loadout_10_hex" = loadout_10_hex,
		"loadout_11_hex" = loadout_11_hex,
		"loadout_12_hex" = loadout_12_hex,
		"extra_language" = extra_language,
		"extra_language_1" = extra_language_1,
		"extra_language_2" = extra_language_2,
		"intellectual_languages" = intellectual_languages.Copy()
	)

	// Add to history
	customization_history.Insert(1, list(snapshot))

	// Keep only last 10 entries
	if(customization_history.len > 10)
		customization_history.Cut(11)

/datum/preferences/proc/undo_last_change()
	if(!customization_history || !customization_history.len)
		return FALSE

	// Get the last snapshot
	var/list/snapshot = customization_history[1]

	// Restore all values
	statpack = snapshot["statpack"]
	virtue = snapshot["virtue"]
	virtuetwo = snapshot["virtuetwo"]
	virtue_background = snapshot["virtue_background"]
	natural_armor_name = snapshot["natural_armor_name"]
	natural_armor_desc = snapshot["natural_armor_desc"]
	var/list/quirks_snapshot = snapshot["quirks"]
	quirks = quirks_snapshot ? quirks_snapshot.Copy() : list()
	second_voice_bark = sanitize_second_voice_bark(snapshot["second_voice_bark"])
	normalize_selected_quirks()
	virgin_attraction = sanitize_virgin_attraction(snapshot["virgin_attraction"])
	assassin_mark_type = sanitize_assassin_mark_type(snapshot["assassin_mark_type"])
	gnoll_tracking_unwarned = snapshot["gnoll_tracking_unwarned"] == TRUE
	werewolf_tracking_unwarned = snapshot["werewolf_tracking_unwarned"] == TRUE
	vice1 = snapshot["vice1"]
	vice2 = snapshot["vice2"]
	vice3 = snapshot["vice3"]
	vice4 = snapshot["vice4"]
	vice5 = snapshot["vice5"]
	vice6 = snapshot["vice6"]
	fix_duplicate_vices()
	redolent_type = snapshot["redolent_type"]
	redolent_scent = snapshot["redolent_scent"]
	sleep_talk_phrase = sanitize_sleep_talk_phrase(snapshot["sleep_talk_phrase"])
	hypnotic_gaze_text = sanitize_hypnotic_gaze_text(snapshot["hypnotic_gaze_text"])
	hypnotic_gaze_style = sanitize_hypnotic_gaze_style(snapshot["hypnotic_gaze_style"])
	hypnotic_presence_text = sanitize_hypnotic_presence_text(snapshot["hypnotic_presence_text"])
	hypnotic_presence_style = sanitize_hypnotic_gaze_style(snapshot["hypnotic_presence_style"])
	milk_production_size = sanitize_milk_production_size(snapshot["milk_production_size"])
	bite_venom_choice = sanitize_bite_venom_choice(snapshot["bite_venom_choice"])
	breast_milk_choice = sanitize_breast_milk_choice(snapshot["breast_milk_choice"])
	loadout = snapshot["loadout"]
	loadout2 = snapshot["loadout2"]
	loadout3 = snapshot["loadout3"]
	loadout4 = snapshot["loadout4"]
	loadout5 = snapshot["loadout5"]
	loadout6 = snapshot["loadout6"]
	loadout7 = snapshot["loadout7"]
	loadout8 = snapshot["loadout8"]
	loadout9 = snapshot["loadout9"]
	loadout10 = snapshot["loadout10"]
	loadout11 = snapshot["loadout11"]
	loadout12 = snapshot["loadout12"]
	loadout_markdown_fields = normalize_loadout_markdown_fields(snapshot["loadout_markdown_fields"])
	loadout_detail_colors = normalize_loadout_detail_colors(snapshot["loadout_detail_colors"])
	loadout_1_name = snapshot["loadout_1_name"]
	loadout_2_name = snapshot["loadout_2_name"]
	loadout_3_name = snapshot["loadout_3_name"]
	loadout_4_name = snapshot["loadout_4_name"]
	loadout_5_name = snapshot["loadout_5_name"]
	loadout_6_name = snapshot["loadout_6_name"]
	loadout_7_name = snapshot["loadout_7_name"]
	loadout_8_name = snapshot["loadout_8_name"]
	loadout_9_name = snapshot["loadout_9_name"]
	loadout_10_name = snapshot["loadout_10_name"]
	loadout_11_name = snapshot["loadout_11_name"]
	loadout_12_name = snapshot["loadout_12_name"]
	loadout_1_desc = snapshot["loadout_1_desc"]
	loadout_2_desc = snapshot["loadout_2_desc"]
	loadout_3_desc = snapshot["loadout_3_desc"]
	loadout_4_desc = snapshot["loadout_4_desc"]
	loadout_5_desc = snapshot["loadout_5_desc"]
	loadout_6_desc = snapshot["loadout_6_desc"]
	loadout_7_desc = snapshot["loadout_7_desc"]
	loadout_8_desc = snapshot["loadout_8_desc"]
	loadout_9_desc = snapshot["loadout_9_desc"]
	loadout_10_desc = snapshot["loadout_10_desc"]
	loadout_11_desc = snapshot["loadout_11_desc"]
	loadout_12_desc = snapshot["loadout_12_desc"]
	loadout_1_hex = snapshot["loadout_1_hex"]
	loadout_2_hex = snapshot["loadout_2_hex"]
	loadout_3_hex = snapshot["loadout_3_hex"]
	loadout_4_hex = snapshot["loadout_4_hex"]
	loadout_5_hex = snapshot["loadout_5_hex"]
	loadout_6_hex = snapshot["loadout_6_hex"]
	loadout_7_hex = snapshot["loadout_7_hex"]
	loadout_8_hex = snapshot["loadout_8_hex"]
	loadout_9_hex = snapshot["loadout_9_hex"]
	loadout_10_hex = snapshot["loadout_10_hex"]
	loadout_11_hex = snapshot["loadout_11_hex"]
	loadout_12_hex = snapshot["loadout_12_hex"]
	extra_language = snapshot["extra_language"]
	extra_language_1 = snapshot["extra_language_1"]
	extra_language_2 = snapshot["extra_language_2"]
	intellectual_languages = sanitize_intellectual_languages(snapshot["intellectual_languages"])

	// Remove this snapshot from history
	customization_history.Cut(1, 2)

	return TRUE

/datum/preferences/proc/save_preset(preset_slot)
	if(preset_slot < 1 || preset_slot > 3)
		return FALSE

	vars["loadout_preset_[preset_slot]"] = capture_customization()
	return TRUE

/datum/preferences/proc/capture_customization()
	return list(
		"statpack" = statpack?.type,
		"virtue" = virtue?.type,
		"virtuetwo" = virtuetwo?.type,
		"virtue_background" = virtue_background?.type,
		"natural_armor_name" = natural_armor_name,
		"natural_armor_desc" = natural_armor_desc,
		"quirks" = get_quirk_typepaths(),
		"second_voice_bark" = second_voice_bark?.Copy(),
		"virgin_attraction" = sanitize_virgin_attraction(virgin_attraction),
		"assassin_mark_type" = sanitize_assassin_mark_type(assassin_mark_type),
		"gnoll_tracking_unwarned" = gnoll_tracking_unwarned == TRUE,
		"werewolf_tracking_unwarned" = werewolf_tracking_unwarned == TRUE,
		"vice1" = vice1?.type,
		"vice2" = vice2?.type,
		"vice3" = vice3?.type,
		"vice4" = vice4?.type,
		"vice5" = vice5?.type,
		"vice6" = vice6?.type,
		"redolent_type" = redolent_type,
		"redolent_scent" = redolent_scent,
		"redolent_scent_text_version" = 1,
		"sleep_talk_phrase" = sleep_talk_phrase,
		"hypnotic_gaze_text" = hypnotic_gaze_text,
		"hypnotic_gaze_text_version" = 1,
		"hypnotic_gaze_style" = hypnotic_gaze_style,
		"hypnotic_presence_text" = hypnotic_presence_text,
		"hypnotic_presence_style" = hypnotic_presence_style,
		"milk_production_size" = milk_production_size,
		"bite_venom_choice" = bite_venom_choice,
		"breast_milk_choice" = breast_milk_choice,
		"loadout" = loadout?.type,
		"loadout2" = loadout2?.type,
		"loadout3" = loadout3?.type,
		"loadout4" = loadout4?.type,
		"loadout5" = loadout5?.type,
		"loadout6" = loadout6?.type,
		"loadout7" = loadout7?.type,
		"loadout8" = loadout8?.type,
		"loadout9" = loadout9?.type,
		"loadout10" = loadout10?.type,
		"loadout11" = loadout11?.type,
		"loadout12" = loadout12?.type,
		"loadout_markdown_fields" = normalize_loadout_markdown_fields(loadout_markdown_fields),
		"loadout_detail_colors" = loadout_detail_colors.Copy(),
		"loadout_1_name" = loadout_1_name,
		"loadout_2_name" = loadout_2_name,
		"loadout_3_name" = loadout_3_name,
		"loadout_4_name" = loadout_4_name,
		"loadout_5_name" = loadout_5_name,
		"loadout_6_name" = loadout_6_name,
		"loadout_7_name" = loadout_7_name,
		"loadout_8_name" = loadout_8_name,
		"loadout_9_name" = loadout_9_name,
		"loadout_10_name" = loadout_10_name,
		"loadout_11_name" = loadout_11_name,
		"loadout_12_name" = loadout_12_name,
		"loadout_1_desc" = loadout_1_desc,
		"loadout_2_desc" = loadout_2_desc,
		"loadout_3_desc" = loadout_3_desc,
		"loadout_4_desc" = loadout_4_desc,
		"loadout_5_desc" = loadout_5_desc,
		"loadout_6_desc" = loadout_6_desc,
		"loadout_7_desc" = loadout_7_desc,
		"loadout_8_desc" = loadout_8_desc,
		"loadout_9_desc" = loadout_9_desc,
		"loadout_10_desc" = loadout_10_desc,
		"loadout_11_desc" = loadout_11_desc,
		"loadout_12_desc" = loadout_12_desc,
		"loadout_1_hex" = loadout_1_hex,
		"loadout_2_hex" = loadout_2_hex,
		"loadout_3_hex" = loadout_3_hex,
		"loadout_4_hex" = loadout_4_hex,
		"loadout_5_hex" = loadout_5_hex,
		"loadout_6_hex" = loadout_6_hex,
		"loadout_7_hex" = loadout_7_hex,
		"loadout_8_hex" = loadout_8_hex,
		"loadout_9_hex" = loadout_9_hex,
		"loadout_10_hex" = loadout_10_hex,
		"loadout_11_hex" = loadout_11_hex,
		"loadout_12_hex" = loadout_12_hex,
		"extra_language" = extra_language,
		"extra_language_1" = extra_language_1,
		"extra_language_2" = extra_language_2,
		"intellectual_languages" = intellectual_languages.Copy()
	)

/datum/preferences/proc/load_preset(preset_slot)
	if(preset_slot < 1 || preset_slot > 3)
		return FALSE

	var/list/preset = vars["loadout_preset_[preset_slot]"]
	if(!preset || !istype(preset, /list) || !preset.len)
		return FALSE

	// Save current state to history before loading preset
	save_to_history()
	return apply_customization_preset(preset)

/datum/preferences/proc/apply_customization_preset(list/preset)
	// Restore all values from preset with validation
	// Use string_to_typepath() to handle both type paths and JSON-decoded strings
	var/statpack_type = string_to_typepath(preset["statpack"])
	if(customization_allows_statpack(statpack_type))
		statpack = new statpack_type()
	else
		statpack = customization_allows_empty_statpack ? null : new /datum/statpack/wildcard/fated()

	var/virtue_type = string_to_typepath(preset["virtue"])
	if(virtue_type && ispath(virtue_type, /datum/virtue))
		virtue = new virtue_type()
	else
		virtue = new /datum/virtue/none()

	var/virtuetwo_type = string_to_typepath(preset["virtuetwo"])
	if(virtuetwo_type && ispath(virtuetwo_type, /datum/virtue))
		virtuetwo = new virtuetwo_type()
	else
		virtuetwo = new /datum/virtue/none()

	// Backgrounds are their own slot, so presets carry their own entry for them. Guarded against the
	// background subtype so a preset saved before the slot existed can't land elsewhere.
	var/background_type = string_to_typepath(preset["virtue_background"])
	if(background_type && ispath(background_type, /datum/virtue/background))
		virtue_background = new background_type()
	else
		virtue_background = new /datum/virtue/background/none()
	natural_armor_name = sanitize_natural_armor_text(preset["natural_armor_name"])
	natural_armor_desc = sanitize_natural_armor_text(preset["natural_armor_desc"])

	quirks = list()
	bite_venom_choice = sanitize_bite_venom_choice(preset["bite_venom_choice"])
	breast_milk_choice = sanitize_breast_milk_choice(preset["breast_milk_choice"])
	virgin_attraction = sanitize_virgin_attraction(preset["virgin_attraction"])
	assassin_mark_type = sanitize_assassin_mark_type(preset["assassin_mark_type"])
	gnoll_tracking_unwarned = preset["gnoll_tracking_unwarned"] == TRUE
	werewolf_tracking_unwarned = preset["werewolf_tracking_unwarned"] == TRUE
	var/quirks_preset = preset["quirks"]
	if(islist(quirks_preset))
		for(var/quirk_type in quirks_preset)
			add_saved_quirk(string_to_typepath(quirk_type))
	normalize_selected_quirks()

	var/vice1_type = string_to_typepath(preset["vice1"])
	if(vice1_type && ispath(vice1_type, /datum/charflaw))
		vice1 = new vice1_type()
	else
		vice1 = null

	var/vice2_type = string_to_typepath(preset["vice2"])
	if(vice2_type && ispath(vice2_type, /datum/charflaw))
		vice2 = new vice2_type()
	else
		vice2 = null

	var/vice3_type = string_to_typepath(preset["vice3"])
	if(vice3_type && ispath(vice3_type, /datum/charflaw))
		vice3 = new vice3_type()
	else
		vice3 = null

	var/vice4_type = string_to_typepath(preset["vice4"])
	if(vice4_type && ispath(vice4_type, /datum/charflaw))
		vice4 = new vice4_type()
	else
		vice4 = null

	var/vice5_type = string_to_typepath(preset["vice5"])
	if(vice5_type && ispath(vice5_type, /datum/charflaw))
		vice5 = new vice5_type()
	else
		vice5 = null
	var/vice6_type = string_to_typepath(preset["vice6"])
	if(vice6_type && ispath(vice6_type, /datum/charflaw))
		vice6 = new vice6_type()
	else
		vice6 = null
	fix_duplicate_vices()
	second_voice_bark = sanitize_second_voice_bark(preset["second_voice_bark"])
	redolent_type = preset["redolent_type"] || "Neutral"
	redolent_scent = load_redolent_scent_text(preset["redolent_scent"], preset["redolent_scent_text_version"])
	sleep_talk_phrase = sanitize_sleep_talk_phrase(preset["sleep_talk_phrase"])
	var/gaze_text = preset["hypnotic_gaze_text"]
	if(preset["hypnotic_gaze_text_version"] != 1 && istext(gaze_text))
		gaze_text = html_decode(gaze_text)
	hypnotic_gaze_text = sanitize_hypnotic_gaze_text(gaze_text)
	hypnotic_gaze_style = sanitize_hypnotic_gaze_style(preset["hypnotic_gaze_style"])
	hypnotic_presence_text = sanitize_hypnotic_presence_text(preset["hypnotic_presence_text"])
	hypnotic_presence_style = sanitize_hypnotic_gaze_style(preset["hypnotic_presence_style"])
	milk_production_size = sanitize_milk_production_size(preset["milk_production_size"])

	// Load loadout types and instantiate them if valid
	var/loadout_type = string_to_typepath(preset["loadout"])
	if(loadout_type && ispath(loadout_type, /datum/loadout_item))
		loadout = new loadout_type()
	else
		loadout = null

	var/loadout_type2 = string_to_typepath(preset["loadout2"])
	if(loadout_type2 && ispath(loadout_type2, /datum/loadout_item))
		loadout2 = new loadout_type2()
	else
		loadout2 = null

	var/loadout_type3 = string_to_typepath(preset["loadout3"])
	if(loadout_type3 && ispath(loadout_type3, /datum/loadout_item))
		loadout3 = new loadout_type3()
	else
		loadout3 = null

	var/loadout_type4 = string_to_typepath(preset["loadout4"])
	if(loadout_type4 && ispath(loadout_type4, /datum/loadout_item))
		loadout4 = new loadout_type4()
	else
		loadout4 = null

	var/loadout_type5 = string_to_typepath(preset["loadout5"])
	if(loadout_type5 && ispath(loadout_type5, /datum/loadout_item))
		loadout5 = new loadout_type5()
	else
		loadout5 = null

	var/loadout_type6 = string_to_typepath(preset["loadout6"])
	if(loadout_type6 && ispath(loadout_type6, /datum/loadout_item))
		loadout6 = new loadout_type6()
	else
		loadout6 = null

	var/loadout_type7 = string_to_typepath(preset["loadout7"])
	if(loadout_type7 && ispath(loadout_type7, /datum/loadout_item))
		loadout7 = new loadout_type7()
	else
		loadout7 = null

	var/loadout_type8 = string_to_typepath(preset["loadout8"])
	if(loadout_type8 && ispath(loadout_type8, /datum/loadout_item))
		loadout8 = new loadout_type8()
	else
		loadout8 = null

	var/loadout_type9 = string_to_typepath(preset["loadout9"])
	if(loadout_type9 && ispath(loadout_type9, /datum/loadout_item))
		loadout9 = new loadout_type9()
	else
		loadout9 = null

	var/loadout_type10 = string_to_typepath(preset["loadout10"])
	loadout10 = ispath(loadout_type10, /datum/loadout_item) ? new loadout_type10() : null

	var/loadout_type11 = string_to_typepath(preset["loadout11"])
	loadout11 = ispath(loadout_type11, /datum/loadout_item) ? new loadout_type11() : null

	var/loadout_type12 = string_to_typepath(preset["loadout12"])
	loadout12 = ispath(loadout_type12, /datum/loadout_item) ? new loadout_type12() : null

	// Always restore all string values from preset (including null/empty values)
	loadout_markdown_fields = normalize_loadout_markdown_fields(preset["loadout_markdown_fields"])
	loadout_detail_colors = normalize_loadout_detail_colors(preset["loadout_detail_colors"])
	loadout_1_name = preset["loadout_1_name"]
	loadout_2_name = preset["loadout_2_name"]
	loadout_3_name = preset["loadout_3_name"]
	loadout_4_name = preset["loadout_4_name"]
	loadout_5_name = preset["loadout_5_name"]
	loadout_6_name = preset["loadout_6_name"]
	loadout_7_name = preset["loadout_7_name"]
	loadout_8_name = preset["loadout_8_name"]
	loadout_9_name = preset["loadout_9_name"]
	loadout_10_name = preset["loadout_10_name"]
	loadout_11_name = preset["loadout_11_name"]
	loadout_12_name = preset["loadout_12_name"]

	loadout_1_desc = preset["loadout_1_desc"]
	loadout_2_desc = preset["loadout_2_desc"]
	loadout_3_desc = preset["loadout_3_desc"]
	loadout_4_desc = preset["loadout_4_desc"]
	loadout_5_desc = preset["loadout_5_desc"]
	loadout_6_desc = preset["loadout_6_desc"]
	loadout_7_desc = preset["loadout_7_desc"]
	loadout_8_desc = preset["loadout_8_desc"]
	loadout_9_desc = preset["loadout_9_desc"]
	loadout_10_desc = preset["loadout_10_desc"]
	loadout_11_desc = preset["loadout_11_desc"]
	loadout_12_desc = preset["loadout_12_desc"]

	loadout_1_hex = preset["loadout_1_hex"]
	loadout_2_hex = preset["loadout_2_hex"]
	loadout_3_hex = preset["loadout_3_hex"]
	loadout_4_hex = preset["loadout_4_hex"]
	loadout_5_hex = preset["loadout_5_hex"]
	loadout_6_hex = preset["loadout_6_hex"]
	loadout_7_hex = preset["loadout_7_hex"]
	loadout_8_hex = preset["loadout_8_hex"]
	loadout_9_hex = preset["loadout_9_hex"]
	loadout_10_hex = preset["loadout_10_hex"]
	loadout_11_hex = preset["loadout_11_hex"]
	loadout_12_hex = preset["loadout_12_hex"]

	intellectual_languages = sanitize_intellectual_languages(preset["intellectual_languages"])
	// JSON turns type paths into strings; restore and validate every language slot.
	for(var/language_slot in list("extra_language", "extra_language_1", "extra_language_2"))
		var/language_path = string_to_typepath(preset[language_slot])
		vars[language_slot] = ispath(language_path, /datum/language) ? language_path : "None"

	return TRUE

/datum/preferences/proc/clear_preset(preset_slot)
	if(preset_slot < 1 || preset_slot > 3)
		return FALSE

	vars["loadout_preset_[preset_slot]"] = null
	return TRUE

/datum/preferences/proc/get_preset_summary(preset_slot)
	if(preset_slot < 1 || preset_slot > 3)
		return "Invalid Slot"

	var/list/preset = vars["loadout_preset_[preset_slot]"]
	if(!preset || !preset.len)
		return "Empty"

	// Build summary string
	var/summary = ""

	// Statpack - use string_to_typepath for JSON-decoded strings
	var/statpack_path = string_to_typepath(preset["statpack"])
	if(ispath(statpack_path, /datum/statpack))
		var/datum/statpack/sp_temp = new statpack_path()
		summary += "[sp_temp.name]"

	// Virtue - use string_to_typepath for JSON-decoded strings
	var/virtue_path = string_to_typepath(preset["virtue"])
	if(ispath(virtue_path, /datum/virtue))
		var/datum/virtue/v_temp = new virtue_path()
		if(v_temp.name != "None")
			summary += " | [v_temp.name]"

	// Background
	var/background_path = string_to_typepath(preset["virtue_background"])
	if(ispath(background_path, /datum/virtue/background))
		var/datum/virtue/b_temp = new background_path()
		if(b_temp.name != "None")
			summary += " | [b_temp.name]"

	// Quirks
	var/quirk_count = 0
	var/quirks_preset = preset["quirks"]
	if(islist(quirks_preset))
		for(var/quirk_type in quirks_preset)
			var/quirk_path = string_to_typepath(quirk_type)
			if(ispath(quirk_path, /datum/quirk))
				quirk_count++
	if(quirk_count > 0)
		summary += "[summary ? " | " : ""][quirk_count] quirk[quirk_count > 1 ? "s" : ""]"

	// Count vices
	var/vice_count = 0
	for(var/i = 1 to 6)
		var/vice_path = string_to_typepath(preset["vice[i]"])
		if(ispath(vice_path, /datum/charflaw))
			vice_count++
	if(vice_count > 0)
		summary += " | [vice_count] vice[vice_count > 1 ? "s" : ""]"

	// Count loadout items
	var/loadout_count = 0
	for(var/i = 1 to LOADOUT_SLOT_COUNT)
		var/loadout_var = i == 1 ? "loadout" : "loadout[i]"
		var/loadout_path = string_to_typepath(preset[loadout_var])
		if(ispath(loadout_path, /datum/loadout_item))
			loadout_count++
	if(loadout_count > 0)
		summary += " | [loadout_count] item[loadout_count > 1 ? "s" : ""]"

	return summary || (customization_traits_only ? "No quirks" : "")

/datum/preferences/proc/owns_customization(mob/user)
	return user?.client && user.client.prefs == src

/datum/preferences/proc/has_innate_venom()
	return TRAIT_VENOMOUS in pref_species.inherent_traits

/datum/preferences/proc/can_configure_bite_venom()
	return has_innate_venom() || has_quirk(/datum/quirk/venomous_bite)

/datum/preferences/proc/customization_allows_statpack(statpack_type)
	return !customization_traits_only && ispath(statpack_type, /datum/statpack)

/datum/preferences/proc/customization_changed(mob/user, focus_vice = FALSE)
	open_vices_menu(user, focus_vice)

/datum/preferences/proc/open_vices_menu(mob/user, focus_vice = FALSE)
	if(!owns_customization(user))
		return

	// Normalize saved vices before displaying their points.
	if(customization_window == "character_custom")
		fix_duplicate_vices()
		refresh_customization_size_preview()

	var/html_content = generate_vices_html(user, focus_vice)
	user << browse(html_content, "window=[customization_window];size=750x500")

/datum/preferences/proc/fix_duplicate_vices()
	// Clear redundant racial flaws as well as duplicate vice slots.
	if(charflaw && vice_conflicts_with_species(charflaw.type, pref_species))
		charflaw = null
	var/list/seen_vices = list()
	for(var/i = 1 to 6)
		var/datum/charflaw/vice = vars["vice[i]"]
		if(vice)
			if(vice && vice_conflicts_with_species(vice.type, pref_species))
				vars["vice[i]"] = (i == 1) ? new /datum/charflaw/eznoflaw() : null
				continue
			if(vice.type in seen_vices)
				// Duplicate found, clear this slot
				vars["vice[i]"] = null
			else
				seen_vices += vice.type

/datum/preferences/proc/generate_vices_html(mob/user, focus_vice = FALSE)
	// Use same colors as main character creation menu
	var/tab_cookie = customization_window == "character_custom" ? "vices_menu" : customization_window
	var/list/theme = list(
		"bg" = "#100000",
		"text" = "#aa8f8f",
		"label" = "#aa8f8f",
		"border" = "#7b5353",
		"panel" = "#00000066",
		"panel_dark" = "#00000044",
		"button_hover" = "rgba(123, 83, 83, 0.3)"
	)

	var/html = {"
		<!DOCTYPE html>
		<html lang="en">
		<meta charset='UTF-8'>
		<meta http-equiv='X-UA-Compatible' content='IE=edge,chrome=1'/>
		<style>
			body {
				font-family: Verdana, Arial, sans-serif;
				background: #100000 url('flowers.png') repeat;
				color: [theme["text"]];
				margin: 0;
				padding: 0;
			}
			.header {
				text-align: center;
				padding: 5px;
				background: [theme["panel_dark"]];
				border-bottom: 2px solid [theme["border"]];
			}
			.header h1 {
				margin: 0;
				color: [theme["text"]];
				font-size: 1.0em;
			}
			.header p {
				margin: 2px 0;
				font-size: 0.65em;
				color: [theme["label"]];
			}
			.tabs {
				display: flex;
				background: [theme["panel"]];
				border-bottom: 1px solid [theme["border"]];
				padding: 0;
				margin: 0;
			}
			.tab {
				flex: 1;
				padding: 6px 10px;
				text-align: center;
				background: [theme["panel_dark"]];
				border-right: 1px solid [theme["border"]];
				color: [theme["label"]];
				cursor: pointer;
				text-decoration: none;
				display: block;
				font-size: 0.7em;
			}
			.tab:hover {
				background: [theme["button_hover"]];
				color: [theme["text"]];
			}
			.tab.active {
				background: [theme["button_hover"]];
				color: [theme["text"]];
			}
			.tab-content {
				padding: 8px;
				display: none;
			}
			.tab-content.active {
				display: block;
			}
			.vices-grid {
				display: grid;
				grid-template-columns: repeat(2, 1fr);
				gap: 5px;
			}
			.vice-slot {
				background: [theme["panel_dark"]];
				border: 1px solid [theme["border"]];
				padding: 6px;
			}
			.vice-slot:hover {
				border-color: [theme["border"]];
			}
			.slot-header {
				display: flex;
				justify-content: space-between;
				align-items: center;
				margin-bottom: 4px;
				padding-bottom: 3px;
				border-bottom: 1px solid [theme["border"]];
			}
			.slot-number {
				font-weight: bold;
				color: [theme["text"]];
				font-size: 0.7em;
			}
			.slot-required {
				background: [theme["border"]];
				color: [theme["bg"]];
				padding: 1px 5px;
				font-size: 0.6em;
				font-weight: bold;
			}
			.slot-cost {
				background: #4CAF50;
				color: #1C0000;
				padding: 1px 5px;
				font-size: 0.65em;
				font-weight: bold;
			}
			.vice-display {
				display: flex;
				align-items: flex-start;
				margin-bottom: 4px;
			}
			.vice-info {
				flex: 1;
			}
			.vice-name {
				font-weight: bold;
				color: [theme["text"]];
				margin-bottom: 2px;
				font-size: 0.75em;
			}
			.vice-desc {
				font-size: 0.65em;
				color: [theme["label"]];
				line-height: 1.2;
			}
			.btn {
				padding: 3px 6px;
				border: 1px solid [theme["border"]];
				background: [theme["panel_dark"]];
				color: [theme["text"]];
				cursor: pointer;
				font-family: Verdana, Arial, sans-serif;
				font-size: 0.6em;
				text-decoration: none;
				display: inline-block;
				margin: 1px;
			}
			.btn:hover {
				background: [theme["button_hover"]];
				border-color: [theme["border"]];
			}
			.btn-select {
				background: rgba(76, 175, 80, 0.3);
				border-color: #4CAF50;
				color: #4CAF50;
			}
			.btn-select:hover {
				background: rgba(76, 175, 80, 0.5);
			}
			.btn-clear {
				background: rgba(244, 67, 54, 0.3);
				border-color: #f44336;
				color: #f44336;
			}
			.btn-clear:hover {
				background: rgba(244, 67, 54, 0.5);
			}
			.btn-customize {
				background: rgba(33, 150, 243, 0.3);
				border-color: #2196F3;
				color: #2196F3;
			}
			.btn-customize:hover {
				background: rgba(33, 150, 243, 0.5);
			}
			.btn-color {
				background: rgba(156, 39, 176, 0.3);
				border-color: #9C27B0;
				color: #9C27B0;
			}
			.btn-color:hover {
				background: rgba(156, 39, 176, 0.5);
			}
			.empty-slot {
				text-align: center;
				padding: 8px;
				color: [theme["label"]];
				font-style: italic;
				font-size: 0.7em;
			}
			.actions {
				margin-top: 4px;
				display: flex;
				flex-wrap: wrap;
				gap: 3px;
			}
			.loadout-actions .btn {
				padding: 3px 4px;
				margin: 0;
				white-space: nowrap;
			}
			.statpack-section {
				background: [theme["button_hover"]];
				border: 2px solid [theme["border"]];
				padding: 10px;
				margin-bottom: 10px;
			}
			.statpack-section h2 {
				margin: 0 0 6px 0;
				color: [theme["text"]];
				font-size: 1.05em;
				border-bottom: 1px solid [theme["border"]];
				padding-bottom: 6px;
			}
			.statpack-current {
				background: [theme["panel_dark"]];
				padding: 8px;
				margin: 6px 0;
				border: 1px solid [theme["border"]];
			}
			.statpack-name {
				font-weight: bold;
				color: [theme["text"]];
				font-size: 0.95em;
				margin-bottom: 4px;
			}
			.statpack-desc {
				color: [theme["label"]];
				line-height: 1.3;
				margin-bottom: 5px;
				font-size: 0.8em;
			}
			.statpack-stats {
				color: #4CAF50;
				font-style: italic;
				font-size: 0.75em;
			}
			.quirk-warning {
				color: #f44336;
				font-style: normal;
				font-size: 0.75em;
			}
		</style>
		<script>
			function showTab(tabName) {
				// Hide all tab contents
				var contents = document.getElementsByClassName('tab-content');
				for(var i = 0; i < contents.length; i++) {
					contents\[i\].classList.remove('active');
				}

				// Remove active from all tabs
				var tabs = document.getElementsByClassName('tab');
				for(var i = 0; i < tabs.length; i++) {
					tabs\[i\].classList.remove('active');
				}

				// Show selected tab content
				document.getElementById(tabName).classList.add('active');
				event.target.classList.add('active');

				// Save current tab to cookie
				document.cookie = '[tab_cookie]_tab=' + tabName + '; path=/';
			}

			// Restore active tab on load
			window.onload = function() {
				var focusVice = [focus_vice ? "true" : "false"];
				var cookies = document.cookie.split(';');
				var activeTab = 'traits';
				for(var i = 0; !focusVice && i < cookies.length; i++) {
					var cookie = cookies\[i\].trim();
					if(cookie.indexOf('[tab_cookie]_tab=') == 0) {
						activeTab = cookie.substring('[tab_cookie]_tab='.length);
						break;
					}
				}

				// Activate the saved tab
				if(activeTab && document.getElementById(activeTab)) {
					var contents = document.getElementsByClassName('tab-content');
					for(var i = 0; i < contents.length; i++) {
						contents\[i\].classList.remove('active');
					}

					var tabs = document.getElementsByClassName('tab');
					for(var i = 0; i < tabs.length; i++) {
						tabs\[i\].classList.remove('active');
						if(tabs\[i\].getAttribute('onclick') && tabs\[i\].getAttribute('onclick').indexOf(activeTab) >= 0) {
							tabs\[i\].classList.add('active');
						}
					}

					document.getElementById(activeTab).classList.add('active');
				}
				var viceSelection = document.getElementById('vice-selection');
				if(focusVice && viceSelection)
					viceSelection.scrollIntoView();
			};
		</script>
		<body>
			<div class="header">
				<h1>[customization_title]</h1>
				<p>Configure all your character features</p>
				<div style="margin-top: 10px;">
					<a class='btn' href='byond://?src=\ref[src];undo_action=undo' style='font-size: 0.85em;'>⟲ Undo Last Change ([customization_history.len] available)</a>
				</div>
			</div>

			<div class="tabs">
				<a class="tab active" onclick="showTab('traits')">[customization_has_virtues ? "Traits &amp; Virtues" : "Traits"]</a>
"}
	if(!customization_traits_only)
		html += {"
				<a class="tab" onclick="showTab('loadout')">Loadout Items</a>
				<a class="tab" onclick="showTab('languages')">Languages</a>
		"}
	html += {"
			</div>
			<div id="traits" class="tab-content active">
	"}
	if(!customization_traits_only)
		html += {"
		<div class="statpack-section">
			<h2>Statpack Selection</h2>
			<div class="statpack-current">"}

		// Build statpack name with stats inline
		if(statpack)
			var/stats_string = statpack.generate_modifier_string()
			if(stats_string)
				html += "<div class='statpack-name'>[statpack.name] <span class='statpack-stats'>" + stats_string + "</span></div>"
			else
				html += "<div class='statpack-name'>[statpack.name]</div>"
			html += {"<div class="statpack-desc">[statpack.desc]</div>"}
		else
			html += "<div class='statpack-name'>[customization_allows_empty_statpack ? "Use Form's Base Stats" : "None Selected"]</div>"

		html += {"		</div>
				<div class="actions">
					<a class='btn btn-select' href='byond://?src=\ref[src];statpack_action=change'>Change Statpack</a>"}
		if(customization_allows_empty_statpack && statpack)
			html += "<a class='btn btn-clear' href='byond://?src=\ref[src];statpack_action=clear'>Use Base Stats</a>"
		html += {"		</div>
		</div>"}
	if(customization_has_virtues)
		html += {"
		<div class="statpack-section">
			<h2>Virtue Selection</h2>
			<div class="statpack-current">"}

		var/virtue_name = virtue ? virtue.name : "None"
		var/virtue_desc = virtue ? virtue.desc : ""
		html += "<div class=\"statpack-name\">Primary Virtue: [virtue_name]</div>"
		html += "<div class=\"statpack-desc\">[virtue_desc]</div>"

		if(virtue && virtue.custom_text)
			html += "<div class='statpack-stats' style='margin-top: 4px;'>" + virtue.custom_text + "</div>"

		// Display traits granted
		if(virtue && LAZYLEN(virtue.added_traits))
			html += "<div class='statpack-stats' style='margin-top: 8px;'><strong>Traits granted:</strong><br>"
			for(var/trait in virtue.added_traits)
				html += "• [trait]<br>"
			html += "</div>"

		// Display skills granted
		if(virtue && LAZYLEN(virtue.added_skills))
			html += "<div class='statpack-stats' style='margin-top: 8px;'><strong>Skills granted:</strong><br>"
			for(var/skill in virtue.added_skills)
				if(!islist(skill))
					var/datum/skill/S = skill
					var/skill_name = initial(S.name)
					html += "• [skill_name]: +[virtue.added_skills[skill]]<br>"
				else
					var/list/skill_block = skill
					var/datum/skill/S = skill_block[1]
					var/skill_name = initial(S.name)
					html += "• [skill_name]: +[skill_block[2]] (max [skill_block[3]])<br>"
			html += "</div>"

		// Display stashed items
		if(virtue && LAZYLEN(virtue.added_stashed_items))
			html += "<div class='statpack-stats' style='margin-top: 8px;'><strong>Stashed items:</strong><br>"
			for(var/item_name in virtue.added_stashed_items)
				html += "• [item_name]<br>"
			html += "</div>"

		html += "</div>"

		if(statpack && statpack.name == "Virtuous" && virtuetwo)
			html += {"
			<div class=\"statpack-current\" style='margin-top: 10px;'>
				<div class=\"statpack-name\">Second Virtue: [virtuetwo.name]</div>
				<div class=\"statpack-desc\">[virtuetwo.desc]</div>
			</div>"}

			if(virtuetwo.custom_text)
				html += "<div class='statpack-stats' style='margin-top: 4px;'>" + virtuetwo.custom_text + "</div>"

			// Display traits granted for second virtue
			if(LAZYLEN(virtuetwo.added_traits))
				html += "<div class='statpack-stats' style='margin-top: 8px;'><strong>Traits granted:</strong><br>"
				for(var/trait in virtuetwo.added_traits)
					html += "• [trait]<br>"
				html += "</div>"

			// Display skills granted for second virtue
			if(LAZYLEN(virtuetwo.added_skills))
				html += "<div class='statpack-stats' style='margin-top: 8px;'><strong>Skills granted:</strong><br>"
				for(var/skill in virtuetwo.added_skills)
					if(!islist(skill))
						var/datum/skill/S = skill
						var/skill_name = initial(S.name)
						html += "• [skill_name]: +[virtuetwo.added_skills[skill]]<br>"
					else
						var/list/skill_block = skill
						var/datum/skill/S = skill_block[1]
						var/skill_name = initial(S.name)
						html += "• [skill_name]: +[skill_block[2]] (max [skill_block[3]])<br>"
				html += "</div>"

			// Display stashed items for second virtue
			if(LAZYLEN(virtuetwo.added_stashed_items))
				html += "<div class='statpack-stats' style='margin-top: 8px;'><strong>Stashed items:</strong><br>"
				for(var/item_name in virtuetwo.added_stashed_items)
					html += "• [item_name]<br>"
				html += "</div>"

		html += {"
				<div class="actions">
					<a class='btn btn-select' href='byond://?src=\ref[src];virtue_action=change_primary'>Change Primary Virtue</a>"}

		if(!istype(virtue, /datum/virtue/none))
			html += "<a class='btn btn-clear' href='byond://?src=\ref[src];virtue_action=clear_primary'>Clear Primary Virtue</a>"

		if(statpack.name == "Virtuous")
			html += "<a class='btn btn-select' href='byond://?src=\ref[src];virtue_action=change_secondary'>Change Second Virtue</a>"
			if(!istype(virtuetwo, /datum/virtue/none))
				html += "<a class='btn btn-clear' href='byond://?src=\ref[src];virtue_action=clear_secondary'>Clear Second Virtue</a>"

		var/show_natural_armor = has_natural_armor_virtue()
		if(show_natural_armor)
			html += "<a class='btn btn-customize' href='byond://?src=\ref[src];edit_natural_armor=name'>Edit Natural Armor Name</a>"
			html += "<a class='btn btn-customize' href='byond://?src=\ref[src];edit_natural_armor=description'>Edit Natural Armor Description</a>"
		html += "</div>"
		if(show_natural_armor && natural_armor_name)
			html += "<div class='statpack-desc'><b>Natural Armor Name:</b> [html_encode(natural_armor_name)]</div>"
		if(show_natural_armor && natural_armor_desc)
			html += "<div class='statpack-desc'><b>Natural Armor Description:</b> [html_encode(natural_armor_desc)]</div>"

		html += {"
			</div>
			<div class="statpack-section">
				<h2>Background Selection</h2>
				<div class="statpack-current">"}

		// Background: its own free slot, separate from the two virtue picks.
		if(virtue_background && !istype(virtue_background, /datum/virtue/background/none))
			html += "<div class='statpack-name'>[virtue_background.name]</div>"
			html += "<div class='statpack-desc'>[virtue_background.desc]</div>"
			if(virtue_background.background_desc)
				html += "<div class='statpack-stats' style='margin-top: 4px;'>[virtue_background.background_desc]</div>"
			if(LAZYLEN(virtue_background.added_traits))
				html += "<div class='statpack-stats' style='margin-top: 8px;'><strong>Traits granted:</strong><br>"
				for(var/background_trait in virtue_background.added_traits)
					html += "• [background_trait]<br>"
				html += "</div>"
			if(LAZYLEN(virtue_background.added_skills))
				html += "<div class='statpack-stats' style='margin-top: 8px;'><strong>Skills granted:</strong><br>"
				for(var/background_skill in virtue_background.added_skills)
					var/list/background_skill_block = background_skill
					var/datum/skill/background_skill_type = background_skill_block[1]
					html += "• [initial(background_skill_type.name)]: +[background_skill_block[2]] (max [background_skill_block[3]])<br>"
				html += "</div>"
		else
			html += "<div class='statpack-name'>None Selected</div>"

		html += {"		</div>
				<div class="actions">
					<a class='btn btn-select' href='byond://?src=\ref[src];virtue_action=change_background'>Change Background</a>"}
		if(virtue_background && !istype(virtue_background, /datum/virtue/background/none))
			html += "<a class='btn btn-clear' href='byond://?src=\ref[src];virtue_action=clear_background'>Clear Background</a>"

		html += {"
				</div>
			</div>"}

	if(has_innate_venom())
		html += {"
			<div class="statpack-section">
				<h2>Racial Abilities</h2>
				<div class="statpack-current">
					<div class="statpack-name">Venomous Bite (Inherent)</div>
					<div class="statpack-stats"><b>Venom:</b> [html_encode(bite_venom_choice)]</div>
					<div class="statpack-desc">Choose your venom for free. The Venomous Bite quirk shares this choice and carries it into Beast Form and Lesser Shapeshift.</div>
					<div class="statpack-stats">Other players must enable Venomous Bites for any venom except Lamia Venom. With the quirk, all venoms require permission.</div>
					<div class="actions">
						<a class="btn btn-customize" href="byond://?src=\ref[src];bite_venom_action=configure">Configure Venom</a>
					</div>
				</div>
			</div>"}

	html += {"
		<div class="statpack-section">
			<h2>Quirk Selection</h2>
	"}

	var/quirk_points_earned = get_quirk_points_earned()
	var/quirk_points_spent = get_quirk_points_spent()
	var/quirk_points_remaining = get_quirk_points_remaining()
	var/triumph_collateral = get_triumph_collateral()

	html += {"
			<div style='font-size: 0.85em; margin-bottom: 8px;'>
				<span style='color: [quirk_points_remaining < 0 ? "#f44336" : "#4CAF50"];'>Points Available: [quirk_points_remaining][triumph_collateral ? " ([triumph_collateral] TRIUMPHS)" : ""]</span> |
				<span style='color: [theme["text"]];'>Spent: [quirk_points_spent]</span> |
				<span>[customization_has_virtues ? "Earned from vices" : (customization_vice_slots ? "Starting and earned Q-points" : "Starting Q-points")]: [quirk_points_earned]</span>
			</div>
			<div style='color: [theme["label"]]; font-size: 0.8em; margin-bottom: 8px;'>[customization_has_virtues ? "Quirk points (Q-Points) are granted by taking vices and can be spent on quirks.<br>Anything points can't afford will be purchased with TRIUMPH at 2 TRI per 1 point." : (customization_vice_slots ? "Starting Q-points and Q-points earned from vices cover quirks first. Each additional Q-point costs 2 Triumphs." : "Starting Q-points cover quirks first. Each additional Q-point costs 2 Triumphs.")]<br>Leftover quirk points will be converted 1-to-1 into TRIUMPH at the end of a round so long as you survived.</div>
	"}

	if(!length(quirks))
		html += "<div class='statpack-current'><div class='empty-slot'>No quirks selected.</div></div>"

	for(var/i = 1 to length(quirks))
		var/datum/quirk/current_quirk = quirks[i]

		html += i == 1 ? "<div class=\"statpack-current\">" : "<div class=\"statpack-current\" style='margin-top: 10px;'>"
		var/quirk_name = current_quirk.name
		var/quirk_desc = current_quirk.desc
		var/quirk_custom_text = current_quirk.custom_text
		if(istype(current_quirk, /datum/quirk/milk_variety))
			var/datum/quirk/milk_variety/milk_quirk = current_quirk
			quirk_name = "Milk Variety ([milk_quirk.get_point_cost_label(src)])"
			if(breast_milk_choice == "Rich Milk")
				quirk_desc = milk_quirk.rich_desc
				quirk_custom_text = "<i>[milk_quirk.rich_custom_text]</i>"
		html += "<div class='statpack-name'>[quirk_name]</div>"
		html += "<div class='statpack-desc'>[quirk_desc]</div>"

		if(istype(current_quirk, /datum/quirk/redolent))
			var/scent_display = redolent_scent || get_default_redolent_scent(redolent_type)
			html += "<div class='statpack-stats' style='margin-top: 4px;'><b>[redolent_type]</b>: [html_encode(scent_display)]</div>"

		if(istype(current_quirk, /datum/quirk/hypnotic_gaze))
			var/datum/quirk/hypnotic_gaze/hypnosis_quirk = current_quirk
			var/examine_text = hypnosis_quirk.is_presence ? sanitize_hypnotic_presence_text(hypnotic_presence_text) : sanitize_hypnotic_gaze_text(hypnotic_gaze_text)
			var/examine_style = hypnosis_quirk.is_presence ? hypnotic_presence_style : hypnotic_gaze_style
			html += "<div class='statpack-stats'>[hypnotic_gaze_format(examine_text, examine_style)]</div>"

		if(istype(current_quirk, /datum/quirk/secondvoice))
			var/list/settings = second_voice_bark
			var/datum/bark/bark_definition = GLOB.bark_list[settings ? settings["id"] : bark_id]
			var/bark_name = settings ? initial(bark_definition.name) : "Use primary bark"
			html += "<div class='statpack-stats'><b>Second Vocal Bark</b></div>"
			html += "<div class='actions'>"
			html += "<a class='btn btn-customize' href='byond://?src=\ref[src];second_bark_action=sound'>Sound ([bark_name])</a>"
			html += "<a class='btn btn-customize' href='byond://?src=\ref[src];second_bark_action=speed'>Speed ([settings ? settings["speed"] : bark_speed])</a>"
			html += "<a class='btn btn-customize' href='byond://?src=\ref[src];second_bark_action=pitch'>Pitch ([settings ? settings["pitch"] : bark_pitch])</a>"
			html += "<a class='btn btn-customize' href='byond://?src=\ref[src];second_bark_action=variance'>Variance ([settings ? settings["variance"] : bark_variance])</a>"
			html += "<a class='btn btn-customize' href='byond://?src=\ref[src];second_bark_action=preview'>Preview Bark</a>"
			if(settings)
				html += "<a class='btn btn-clear' href='byond://?src=\ref[src];second_bark_action=reset'>Use Primary Bark</a>"
			html += "</div>"

		if(istype(current_quirk, /datum/quirk/virgin))
			html += "<div class='statpack-stats'><b>Attracted to pronouns:</b> [english_list(sanitize_virgin_attraction(virgin_attraction))]</div>"

		if(istype(current_quirk, /datum/quirk/assassintarget))
			var/mark_type = sanitize_assassin_mark_type(assassin_mark_type)
			html += "<div class='statpack-stats'><b>Target type:</b> [mark_type]<br>[assassin_mark_description(mark_type)]</div>"
		if(istype(current_quirk, /datum/quirk/hunted))
			html += "<div class='statpack-stats' style='margin-top: 4px;'><b>Tracking warnings:</b> [gnoll_tracking_unwarned ? "Unwarned" : "Warned"]</div>"
		if(istype(current_quirk, /datum/quirk/werewolf_hunted))
			html += "<div class='statpack-stats' style='margin-top: 4px;'><b>Tracking warnings:</b> [werewolf_tracking_unwarned ? "Unwarned" : "Warned"]</div>"

		if(istype(current_quirk, /datum/quirk/milk_variety))
			html += "<div class='statpack-stats' style='margin-top: 4px;'><b>Milk Type:</b> [html_encode(breast_milk_choice)]</div>"

		if(istype(current_quirk, /datum/quirk/high_milk_production))
			var/milk_size_name = find_key_by_value(GLOB.named_breast_sizes, milk_production_size) || "Size [milk_production_size]"
			html += "<div class='statpack-stats' style='margin-top: 4px;'><b>Milk Size:</b> [html_encode(milk_size_name)]</div>"

		if(istype(current_quirk, /datum/quirk/venomous_bite))
			html += "<div class='statpack-stats' style='margin-top: 4px;'><b>Venom:</b> [html_encode(bite_venom_choice)]</div>"
		if(quirk_custom_text)
			html += "<div class='statpack-stats' style='margin-top: 4px;'>[quirk_custom_text]</div>"

		if(current_quirk.warning_text)
			html += "<div class='quirk-warning' style='margin-top: 4px;'>" + current_quirk.warning_text + "</div>"

		if(LAZYLEN(current_quirk.added_traits))
			html += "<div class='statpack-stats' style='margin-top: 8px;'><strong>Traits granted:</strong><br>"
			for(var/trait in current_quirk.added_traits)
				html += "• [trait == TRAIT_ORGASM_DENIER ? "Orgasm Denier" : trait == TRAIT_RESILIENT_LOVER ? "Resilient Lover" : trait == TRAIT_PANEL_OXYGEN_SAFETY ? "Breathplay Safety" : trait == TRAIT_HEIGHTENED_SENSITIVITY ? "Heightened Sensitivity" : trait == TRAIT_DULLED_SENSITIVITY ? "Dulled Sensitivity" : trait == TRAIT_ASSASSIN_TARGET ? "Marked for Reckoning" : trait == TRAIT_MASSIVE_PINTLE ? "Massive Pintle" : trait]<br>"
			html += "</div>"

		if(LAZYLEN(current_quirk.added_skills))
			html += "<div class='statpack-stats' style='margin-top: 8px;'><strong>Skills granted:</strong><br>"
			for(var/skill in current_quirk.added_skills)
				if(!islist(skill))
					var/datum/skill/S = skill
					var/skill_name = initial(S.name)
					html += "• [skill_name]: +[current_quirk.added_skills[skill]]<br>"
				else
					var/list/skill_block = skill
					var/datum/skill/S = skill_block[1]
					var/skill_name = initial(S.name)
					html += "• [skill_name]: +[skill_block[2]] (max [skill_block[3]])<br>"
			html += "</div>"

		if(LAZYLEN(current_quirk.added_stashed_items))
			html += "<div class='statpack-stats' style='margin-top: 8px;'><strong>Stashed items:</strong><br>"
			for(var/item_name in current_quirk.added_stashed_items)
				html += "• [item_name]<br>"
			html += "</div>"

		html += "<div class='actions'>"
		if(istype(current_quirk, /datum/quirk/assassintarget))
			html += "<a class='btn btn-customize' href='byond://?src=\ref[src];assassin_mark_action=configure'>Configure Target Type</a>"
		if(istype(current_quirk, /datum/quirk/redolent))
			html += "<a class='btn btn-customize' href='byond://?src=\ref[src];redolent_action=configure'>Configure Scent</a>"
		if(istype(current_quirk, /datum/quirk/hypnotic_gaze))
			var/presence = istype(current_quirk, /datum/quirk/hypnotic_presence)
			html += "<a class='btn btn-customize' href='byond://?src=\ref[src];hypnotic_gaze_action=configure;presence=[presence]'>Configure [presence ? "Presence" : "Gaze"]</a>"
		if(istype(current_quirk, /datum/quirk/milk_variety))
			html += "<a class='btn btn-customize' href='byond://?src=\ref[src];milk_variety_action=configure'>Configure Milk Type</a>"
		if(istype(current_quirk, /datum/quirk/venomous_bite))
			html += "<a class='btn btn-customize' href='byond://?src=\ref[src];bite_venom_action=configure'>Configure Venom</a>"
		if(istype(current_quirk, /datum/quirk/high_milk_production))
			html += "<a class='btn btn-customize' href='byond://?src=\ref[src];milk_production_action=configure'>Configure Milk Size</a>"
		if(istype(current_quirk, /datum/quirk/virgin))
			html += "<a class='btn btn-customize' href='byond://?src=\ref[src];virgin_action=configure'>Configure Attraction</a>"
		if(istype(current_quirk, /datum/quirk/hunted))
			html += "<a class='btn btn-customize' href='byond://?src=\ref[src];gnoll_tracking_action=configure'>Configure Tracking Warnings</a>"
		if(istype(current_quirk, /datum/quirk/werewolf_hunted))
			html += "<a class='btn btn-customize' href='byond://?src=\ref[src];werewolf_tracking_action=configure'>Configure Tracking Warnings</a>"
		html += "<a class='btn btn-clear' href='byond://?src=\ref[src];quirk_action=remove;index=[i]'>Remove</a>"
		html += "</div>"
		html += "</div>"

	html += {"
			<div class="actions">
				<a class='btn btn-select' href='byond://?src=\ref[src];quirk_action=add'>Add a Quirk</a>
			</div>
		</div>"}

	if(customization_vice_slots)
		html += {"
		<h2 id='vice-selection' style='color: [theme["text"]]; padding: 0 20px; margin: 20px 0 10px 0; border-bottom: 1px solid [theme["border"]]; padding-bottom: 10px;'>Vices</h2>
		<p style='color: [theme["label"]]; padding: 0 20px; margin: 0 0 15px 0; font-size: 0.9em;'>Select up to [customization_vice_slots] vices. Each selected vice grants +1 loadout point <span style='color: #4CAF50;'>(you have [get_total_points()] total)</span>.<br>[customization_requires_first_vice ? "Your <b>first</b> vice is required and grants no Q-Points.<br>Additional vices can grant Q-Points." : "Both slots are optional. Either vice can grant Q-Points."]</p>			<div class="vices-grid">
	"}

		var/no_flaw_active = customization_requires_first_vice && istype(vice1, /datum/charflaw/noflaw)
		var/other_vices_populated = (vice2 || vice3 || vice4 || vice5 || vice6)
		for(var/i in 1 to customization_vice_slots)
			var/slot_var = "vice[i]"
			var/datum/charflaw/current_vice = vars[slot_var]
			var/vice_fits_body = !current_vice || current_vice.fits_prosthetic_preferences(src)
			var/is_first_vice = (i == 1 && customization_requires_first_vice)
			var/slot_locked = no_flaw_active && !is_first_vice

			html += "<div class='vice-slot'>"
			html += "<div class='slot-header'>"
			html += "<span class='slot-number'>Vice Slot [i]</span>"

			if(slot_locked)
				html += "<span class='slot-required'>LOCKED</span>"
			else if(is_first_vice)
				html += "<span class='slot-required'>REQUIRED (0 Q-Pts)</span>"
			else if(current_vice)
				var/quirk_points_from_slot = vice_fits_body ? current_vice.point_value : 0
				html += "<span class='slot-cost'>+[quirk_points_from_slot] Q-Point[quirk_points_from_slot == 1 ? "" : "s"]</span>"

			html += "</div>"

			if(slot_locked && !current_vice)
				html += "<div class='empty-slot'>Select a vice before adding more.</div>"
			else if(current_vice)
				// Vice is selected
				html += "<div class='vice-display'>"
				html += "<div class='vice-info'>"
				html += "<div class='vice-name'>[current_vice.name]</div>"
				html += "<div class='vice-desc'>[current_vice.desc]</div>"
				if(!vice_fits_body)
					html += "<div class='vice-desc'>This vice cannot be applied to your current body.</div>"
				if(istype(current_vice, /datum/charflaw/heavy_eyelids))
					var/phrase_display = length(sleep_talk_phrase) ? html_encode(sleep_talk_phrase) : "None"
					html += "<div class='statpack-stats'>Sleep talk: [phrase_display]</div>"
				html += "</div>"
				html += "</div>"

				html += "<div class='actions'>"
				if(!slot_locked)
					html += "<a class='btn btn-select' href='byond://?src=\ref[src];vice_action=change;slot=[i]'>Change Vice</a>"
					if(istype(current_vice, /datum/charflaw/heavy_eyelids))
						html += "<a class='btn btn-customize' href='byond://?src=\ref[src];sleep_talk_action=configure;slot=[i]'>Configure Sleep Talk</a>"
				if(is_first_vice && !no_flaw_active && other_vices_populated)
					html += "<span class='btn' style='opacity: 0.5; cursor: default;'>Clear other vices first</span>"
				else
					// If you somehow have a vice in a locked slot, we show the clear button anyways
					html += "<a class='btn btn-clear' href='byond://?src=\ref[src];vice_action=clear;slot=[i]'>Clear</a>"
				html += "</div>"
			else
				// Empty slot
				html += "<div class='empty-slot'>"
				html += "Empty Slot<br><br>"
				html += "<a class='btn btn-select' href='byond://?src=\ref[src];vice_action=select;slot=[i]'>Select Vice</a>"
				html += "</div>"

			html += "</div>"
		html += "</div>"

	html += "</div>"
	if(customization_traits_only)
		return html + customization_preset_footer(theme)

	html += {"
		<div id="loadout" class="tab-content">
			<h2 style='color: [theme["text"]]; margin: 0 0 10px 0; font-size: 1.1em;'>Loadout Selection</h2>
	"}

	// Calculate point costs for loadout
	var/total_points = get_total_points()
	var/loadout_spent = 0
	for(var/i = 1 to LOADOUT_SLOT_COUNT)
		var/datum/loadout_item/loadout_slot = vars[i == 1 ? "loadout" : "loadout[i]"]
		if(loadout_slot && loadout_slot.triumph_cost)
			loadout_spent += loadout_slot.triumph_cost

	// Loadout uses its own point pool (not shared with languages)
	var/loadout_remaining = total_points - loadout_spent

	html += {"
			<div class='statpack-section'>
				<div style='font-size: 0.85em; margin-bottom: 5px;'>
					<span style='color: #4CAF50;'>Available Points: [loadout_remaining]</span> |
					<span style='color: [theme["text"]];'>Spent (Loadout): [loadout_spent]</span> /
					<span>Total Points: [total_points]</span>
				</div>
				<div style='background: rgba(123, 83, 83, 0.2); border: 1px solid [theme["border"]]; padding: 8px; margin-top: 8px; font-size: 0.7em;'>
					<div style='font-weight: bold; color: [theme["text"]]; margin-bottom: 4px;'>⚠ Loadout Item Modifications:</div>
					<div style='color: [theme["label"]]; line-height: 1.4;'>
						<b>ARMOR:</b> Loadout armor has 25 blunt, 25 slash, 15 stab and 5 pierce resistance before slight random variation. Armor with a class becomes Light. It costs 1 point with neither cut nor blunt crit protection, 2 with either one, or 3 with both. Reproductions only keep those crit protections if the original had them.<br>
						<b>WEAPONS:</b> Dedicated weapons keep their normal damage and defense.<br>
						<b>ALL ITEMS:</b> Sell price set to 0.
					</div>
				</div>
			</div>
			<div style='display: grid; grid-template-columns: repeat(2, 1fr); gap: 8px;'>
	"}

	// Generate loadout slots with original styling
	for(var/i = 1 to LOADOUT_SLOT_COUNT)
		var/slot_var = i == 1 ? "loadout" : "loadout[i]"
		var/datum/loadout_item/current_item = vars[slot_var]
		var/custom_name = vars["loadout_[i]_name"]
		var/custom_desc = vars["loadout_[i]_desc"]
		var/item_color = vars["loadout_[i]_hex"]

		html += "<div class='vice-slot'>"
		html += "<div class='slot-header'>"
		html += "<span class='slot-number'>Slot [i]</span>"

		if(current_item && current_item.triumph_cost)
			html += "<span class='slot-cost'>[current_item.triumph_cost] Points</span>"

		html += "</div>"

		if(current_item)
			// Item is selected - show with icon
			var/obj/item/sample = current_item.path
			var/icon_file = initial(sample.icon)
			var/icon_state = initial(sample.icon_state)
			var/item_desc = initial(sample.desc)

			html += "<div style='display: flex; align-items: center; margin-bottom: 6px;'>"
			html += "<div style='width: 48px; height: 48px; background: rgba(0,0,0,0.6); border: 1px solid #444; margin-right: 8px; display: flex; align-items: center; justify-content: center;'>"

			// Use the item's icon with caching
			if(icon_file && icon_state)
				var/cache_key = "[icon_file]_[icon_state]"
				if(!(cache_key in GLOB.cached_loadout_icons))
					// Prevent cache from growing too large
					if(GLOB.cached_loadout_icons.len >= MAX_ICON_CACHE_SIZE)
						GLOB.cached_loadout_icons.Cut(1, 50) // Remove oldest 50 entries
					GLOB.cached_loadout_icons[cache_key] = icon(icon_file, icon_state)
				user << browse_rsc(GLOB.cached_loadout_icons[cache_key], "loadout_icon_[i].png")
				html += "<img src='loadout_icon_[i].png' style='max-width: 46px; max-height: 46px;' />"

			html += "</div>"
			html += "<div style='flex: 1;'>"
			html += "<div class='vice-name'>[custom_name ? get_loadout_text(i, TRUE, TRUE) : current_item.name]</div>"
			html += "<div class='vice-desc'>[custom_desc ? get_loadout_text(i, FALSE, TRUE) : (item_desc ? item_desc : current_item.desc)]</div>"

			if(custom_name || custom_desc)
				html += "<div style='margin-top: 3px; font-size: 0.7em; color: [theme["label"]];'>✎ Customized</div>"

			if(item_color)
				var/color_hex = clothing_color2hex(item_color)
				html += "<div style='margin-top: 3px; font-size: 0.7em; display: flex; align-items: center;'><span style='color: [color_hex];'>●</span> <span style='color: [theme["label"]]; margin-left: 3px;'>Color: [item_color]</span></div>"

			html += "</div>"
			html += "</div>"

			html += "<div class='actions loadout-actions'>"
			html += "<a class='btn btn-select' href='byond://?src=\ref[src];loadout_action=item;slot=[i]'>Change Item</a>"
			html += "<a class='btn btn-customize' href='byond://?src=\ref[src];loadout_action=rename;slot=[i]'>Rename</a>"
			html += "<a class='btn btn-customize' href='byond://?src=\ref[src];loadout_action=describe;slot=[i]'>Description</a>"
			html += "<a class='btn btn-color' href='byond://?src=\ref[src];loadout_action=color;slot=[i]'>Color</a>"
			if(customization_has_worn_preview && get_loadout_preview_wear_slots(initial(sample.slot_flags)))
				html += "<a class='btn btn-customize' href='byond://?src=\ref[src];loadout_action=preview;slot=[i]'>Preview</a>"
			html += "<a class='btn btn-clear' href='byond://?src=\ref[src];loadout_action=clear;slot=[i]'>Clear</a>"
			html += "</div>"
		else
			html += "<div class='empty-slot'>"
			html += "Empty Slot<br><br>"
			html += "<a class='btn btn-select' href='byond://?src=\ref[src];loadout_action=item;slot=[i]'>Select Item</a>"
			html += "</div>"

		html += "</div>"

	html += {"
			</div>
		</div>

		<div id="languages" class="tab-content">
			<h2 style='color: [theme["text"]]; margin: 0 0 20px 0;'>📜 Additional Language Selection 📜</h2>
	"}

	// Calculate language costs using actual player TRIUMPHS (slot 1 = 2 triumphs, slot 2 = 4 triumphs)
	var/lang_spent = 0
	if(extra_language_1 && extra_language_1 != "None")
		lang_spent += 2
	if(extra_language_2 && extra_language_2 != "None")
		lang_spent += 4

	// Languages use ACTUAL triumph pool from player, NOT the vice/point pool
	var/total_triumphs = user.get_triumphs()
	var/lang_remaining = total_triumphs - lang_spent

	html += {"
			<div class='statpack-section' style='background: rgba(76, 175, 80, 0.1); border: 1px solid #4CAF50; padding: 15px; margin-bottom: 20px;'>
				<p style='margin: 0 0 10px 0;'>ℹ You get <b>one free language</b>[customization_has_virtues ? " from background" : ""], plus up to 2 additional languages. Slot 1 costs 2 Triumphs, Slot 2 costs 4 Triumphs. Your race may grant languages by default.</p>
				<div style='font-size: 1em;'>
					<span style='color: #4CAF50;'>Available Triumphs: [lang_remaining]</span> |
					<span style='color: [theme["text"]];'>Spent (Languages): [lang_spent]</span> /
					<span>Total Triumphs: [total_triumphs]</span>
				</div>
			</div>
			<div style='display: grid; grid-template-columns: repeat(2, 1fr); gap: 15px;'>
	"}

	if(has_intellectual_background())
		var/list/selected = get_intellectual_languages()
		html += "<div class='vice-slot' style='grid-column: 1 / -1;'>"
		html += "<div class='slot-header'><span class='slot-number'>Intellectual ([length(selected)]/3)</span><span class='slot-cost'>FREE</span></div>"
		html += "<div class='vice-desc'>Choose up to three bonus languages. Click a selected language to remove it. You can choose any remaining languages on spawn.</div>"
		html += "<div class='actions'>"
		for(var/lang_name in available_intellectual_languages())
			if(lang_name in selected)
				html += "<a class='btn btn-select' href='byond://?src=\ref[src];language_action=intellectual_remove;lang=[lang_name]'>[lang_name] &times;</a>"
			else if(length(selected) < 3)
				html += "<a class='btn' href='byond://?src=\ref[src];language_action=intellectual_add;lang=[lang_name]'>+ [lang_name]</a>"
		html += "</div></div>"

	// FREE LANGUAGE SLOT
	var/origin_lang = origin?.origin_language

	var/datum/language/free_lang
	if(!origin_lang && ispath(extra_language, /datum/language))
		free_lang = new extra_language()

	if(origin_lang)
		html += "<div class='vice-slot' style='border-color: #7b5353;'>"
		html += "<div class='slot-header'>"
		html += "<span class='slot-number'>Free Language</span>"
		html += "<span class='slot-cost' style='background: #7b5353; color: #ffcccc;'>LOCKED BY ORIGIN</span>"
		html += "</div>"
		html += "<div class='vice-display'>"
		html += "<div class='vice-info'>"
		html += "<div class='vice-name'>LOCKED</div>"
		html += "<div class='vice-desc'>Granted by your origin ([origin.name]). Cannot be changed.</div>"
		html += "</div></div></div>"
	else
		html += "<div class='vice-slot' style='border-color: #4CAF50;'>"
		html += "<div class='slot-header'>"
		html += "<span class='slot-number'>Free Language</span>"
		html += "<span class='slot-cost' style='background: #4CAF50; color: [theme["bg"]];'>FREE</span>"
		html += "</div>"
		if(free_lang)
			html += "<div class='vice-display'>"
			html += "<div class='vice-info'>"
			html += "<div class='vice-name'>[free_lang.name]</div>"
			html += "<div class='vice-desc'>[free_lang.desc]</div>"
			html += "</div></div>"
			html += "<div class='actions'>"
			html += "<a class='btn btn-select' href='byond://?src=\ref[src];language_action=free_change'>Change Language</a>"
			html += "</div>"
			qdel(free_lang)
		else
			html += "<div class='empty-slot'>"
			html += "No Language Selected<br><br>"
			html += "<a class='btn btn-select' href='byond://?src=\ref[src];language_action=free_select'>Select Language</a>"
			html += "</div>"
		html += "</div>"

	// Generate 2 paid language slots (slot 1 = 2 points, slot 2 = 4 points)
	for(var/i = 1 to 2)
		var/slot_var = i == 1 ? "extra_language_1" : "extra_language_2"
		var/current_lang_path = vars[slot_var]
		var/slot_cost = i == 1 ? 2 : 4

		html += "<div class='vice-slot'>"
		html += "<div class='slot-header'>"
		html += "<span class='slot-number'>Language Slot [i]</span>"
		if(current_lang_path && current_lang_path != "None")
			html += "<span class='slot-cost'>[slot_cost] Triumphs</span>"
		html += "</div>"

		if(current_lang_path && current_lang_path != "None")
			// Language is selected
			var/datum/language/lang = new current_lang_path()

			html += "<div class='vice-display'>"
			html += "<div class='vice-info'>"
			html += "<div class='vice-name'>[lang.name]</div>"
			html += "<div class='vice-desc'>[lang.desc]</div>"
			html += "</div>"
			html += "</div>"

			html += "<div class='actions'>"
			html += "<a class='btn btn-select' href='byond://?src=\ref[src];language_action=change;slot=[i]'>Change Language</a>"
			html += "<a class='btn btn-clear' href='byond://?src=\ref[src];language_action=clear;slot=[i]'>Clear</a>"
			html += "</div>"

			qdel(lang)
		else
			html += "<div class='empty-slot'>"
			html += "No Language Selected<br><br>"
			html += "<a class='btn btn-select' href='byond://?src=\ref[src];language_action=select;slot=[i]'>Select Language</a>"
			html += "</div>"
		html += "</div>"

	html += "</div>"

	return html + "</div>" + customization_preset_footer(theme)

/datum/preferences/proc/customization_preset_footer(list/theme)
	return {"
		<div style='margin-top: 20px; padding: 10px; background: [theme["panel"]]; border: 1px solid [theme["border"]];'>
			<div style='font-weight: bold; margin-bottom: 8px; color: [theme["text"]];'>📋 [customization_traits_only ? "TRAIT PRESETS" : "LOADOUT PRESETS"]</div>
			<div style='display: grid; grid-template-columns: repeat(3, 1fr); gap: 8px;'>
				<div style='padding: 8px; background: [theme["panel_dark"]]; border: 1px solid [theme["border"]];'>
					<div style='font-weight: bold; margin-bottom: 3px;'>Preset 1</div>
					<div style='font-size: 0.75em; color: [theme["label"]]; margin-bottom: 5px; min-height: 30px;'>[get_preset_summary(1)]</div>
					<a class='btn' href='byond://?src=\ref[src];preset_action=save;slot=1' style='font-size: 0.7em; padding: 3px 6px; margin: 2px;'>💾 Save</a>
					<a class='btn' href='byond://?src=\ref[src];preset_action=load;slot=1' style='font-size: 0.7em; padding: 3px 6px; margin: 2px;'>📂 Load</a>
					<a class='btn' href='byond://?src=\ref[src];preset_action=clear;slot=1' style='font-size: 0.7em; padding: 3px 6px; margin: 2px;'>🗑️ Clear</a>
				</div>
				<div style='padding: 8px; background: [theme["panel_dark"]]; border: 1px solid [theme["border"]];'>
					<div style='font-weight: bold; margin-bottom: 3px;'>Preset 2</div>
					<div style='font-size: 0.75em; color: [theme["label"]]; margin-bottom: 5px; min-height: 30px;'>[get_preset_summary(2)]</div>
					<a class='btn' href='byond://?src=\ref[src];preset_action=save;slot=2' style='font-size: 0.7em; padding: 3px 6px; margin: 2px;'>💾 Save</a>
					<a class='btn' href='byond://?src=\ref[src];preset_action=load;slot=2' style='font-size: 0.7em; padding: 3px 6px; margin: 2px;'>📂 Load</a>
					<a class='btn' href='byond://?src=\ref[src];preset_action=clear;slot=2' style='font-size: 0.7em; padding: 3px 6px; margin: 2px;'>🗑️ Clear</a>
				</div>
				<div style='padding: 8px; background: [theme["panel_dark"]]; border: 1px solid [theme["border"]];'>
					<div style='font-weight: bold; margin-bottom: 3px;'>Preset 3</div>
					<div style='font-size: 0.75em; color: [theme["label"]]; margin-bottom: 5px; min-height: 30px;'>[get_preset_summary(3)]</div>
					<a class='btn' href='byond://?src=\ref[src];preset_action=save;slot=3' style='font-size: 0.7em; padding: 3px 6px; margin: 2px;'>💾 Save</a>
					<a class='btn' href='byond://?src=\ref[src];preset_action=load;slot=3' style='font-size: 0.7em; padding: 3px 6px; margin: 2px;'>📂 Load</a>
					<a class='btn' href='byond://?src=\ref[src];preset_action=clear;slot=3' style='font-size: 0.7em; padding: 3px 6px; margin: 2px;'>🗑️ Clear</a>
				</div>
			</div>
		</div>

	</body>
	</html>
	"}

/datum/preferences/proc/edit_second_voice_bark(mob/editor, action)
	var/quirk_type = /datum/quirk/secondvoice
	if(!owns_customization(editor) || !has_quirk(quirk_type))
		return

	var/list/old_settings = second_voice_bark
	var/list/settings = old_settings ? old_settings.Copy() : list(
		"id" = bark_id,
		"speed" = bark_speed,
		"pitch" = bark_pitch,
		"variance" = bark_variance,
	)
	var/editing_slot = default_slot
	switch(action)
		if("preview")
			preview_vocal_bark(editor, settings["id"], settings["speed"], settings["pitch"], settings["variance"])
			return
		if("reset")
			if(!old_settings)
				return
			settings = null
		if("sound")
			var/id = pick_vocal_bark(editor, "Second Voice")
			if(!id)
				return
			settings["id"] = id
		if("speed", "pitch", "variance")
			var/datum/bark/bark_definition = GLOB.bark_list[settings["id"]]
			if(!bark_definition)
				return
			var/minimum
			var/maximum
			switch(action)
				if("speed")
					minimum = initial(bark_definition.minspeed)
					maximum = initial(bark_definition.maxspeed)
				if("pitch")
					minimum = initial(bark_definition.minpitch)
					maximum = initial(bark_definition.maxpitch)
				if("variance")
					minimum = initial(bark_definition.minvariance)
					maximum = initial(bark_definition.maxvariance)
			var/speed_hint = action == "speed" ? " Higher is slower." : ""
			var/value = input(editor, "Choose a bark [action] between [minimum] and [maximum].[speed_hint]", "Second Voice", settings[action]) as null|num
			if(isnull(value))
				return
			settings[action] = value
		else
			return

	if(QDELETED(editor) || !owns_customization(editor) || default_slot != editing_slot || !has_quirk(quirk_type) || second_voice_bark != old_settings)
		return
	save_to_history()
	second_voice_bark = sanitize_second_voice_bark(settings)
	save_character()
	open_vices_menu(editor)

/datum/preferences/Topic(href, href_list)
	. = ..()
	if(!owns_customization(usr))
		return

	// Handle loadout item selection from icon menu
	if(href_list["select_loadout_item"])
		if(!temp_loadout_selection)
			return

		var/item_id = href_list["select_loadout_item"]
		var/slot = text2num(href_list["slot"])
		var/list/selection_data = temp_loadout_selection

		var/list/items = selection_data["items"]
		var/datum/loadout_item/selected = items[item_id]

		if(!selected || slot < 1 || slot > LOADOUT_SLOT_COUNT || slot != round(slot))
			temp_loadout_selection = null
			usr << browse(null, "window=loadout_select")
			return

		// Check if this item is already selected in another slot
		for(var/i = 1 to LOADOUT_SLOT_COUNT)
			if(i == slot)
				continue
			var/datum/loadout_item/other_item = vars[i == 1 ? "loadout" : "loadout[i]"]
			if(other_item && other_item.type == selected.type)
				to_chat(usr, span_warning("This item is already selected in slot [i]! Each item can only be selected once."))
				temp_loadout_selection = null
				usr << browse(null, "window=loadout_select")
				return

		// Check point cost against loadout pool (not shared with languages)
		if(selected.triumph_cost)
			var/total_points = get_total_points()
			var/spent_points = 0

			// Calculate current loadout spent (excluding this slot if changing)
			for(var/i = 1 to LOADOUT_SLOT_COUNT)
				if(i == slot)
					continue
				var/datum/loadout_item/other_slot = vars[i == 1 ? "loadout" : "loadout[i]"]
				if(other_slot && other_slot.triumph_cost)
					spent_points += other_slot.triumph_cost

			if(spent_points + selected.triumph_cost > total_points)
				to_chat(usr, span_warning("Not enough points! Need [selected.triumph_cost], but only have [total_points - spent_points] remaining."))
				temp_loadout_selection = null
				usr << browse(null, "window=loadout_select")
				return

		set_loadout_item(slot, selected)
		to_chat(usr, span_notice("Selected [selected.name] for slot [slot]."))

		temp_loadout_selection = null
		usr << browse(null, "window=loadout_select")
		customization_changed(usr)
		return

	// Handle preset actions
	if(href_list["preset_action"])
		var/action = href_list["preset_action"]
		var/slot = text2num(href_list["slot"])

		if(!(slot in 1 to 3))
			return

		switch(action)
			if("save")
				if(save_preset(slot))
					save_character() // Persist preset to disk
					to_chat(usr, span_notice("Saved current setup to Preset [slot]!"))
					open_vices_menu(usr)
				else
					to_chat(usr, span_warning("Failed to save preset."))
			if("load")
				if(load_preset(slot))
					save_character() // Persist loaded state to disk
					to_chat(usr, span_notice("Loaded Preset [slot]!"))
					open_vices_menu(usr)
				else
					to_chat(usr, span_warning("Preset [slot] is empty or invalid."))
			if("clear")
				if(clear_preset(slot))
					save_character() // Persist cleared preset to disk
					to_chat(usr, span_notice("Cleared Preset [slot]."))
					open_vices_menu(usr)
				else
					to_chat(usr, span_warning("Failed to clear preset."))
		return

	// Handle undo action
	if(href_list["undo_action"])
		if(href_list["undo_action"] == "undo")
			if(undo_last_change())
				to_chat(usr, span_notice("Undid last change."))
				customization_changed(usr)
			else
				to_chat(usr, span_warning("No more changes to undo!"))
		return

	if(href_list["virtue_action"])
		var/action = href_list["virtue_action"]

		if(action == "change_primary")
			// Save state before change
			save_to_history()
			// Build virtue list
			var/list/virtues_available = list()
			for(var/path as anything in GLOB.virtues)
				var/datum/virtue/V = GLOB.virtues[path]
				if(!V.name)
					continue
				// Retired stubs resolve for old saves but never show up as a pick, and backgrounds
				// have their own list (see the change_background action below).
				if(V.unlisted || V.retired || istype(V, /datum/virtue/background))
					continue
				if(!V.prosthetics_fit_preferences(src))
					continue
				// Skip if already selected as secondary virtue
				if(virtuetwo && V.type == virtuetwo.type)
					continue
				if(virtuetwo && check_pick_virtue_conflict(V.type, virtuetwo.type))
					continue
				// Check for conflicting quirks
				if(check_virtue_quirk_conflict(V.type, TRUE, usr))
					continue
				if(length(V.get_fitted_prosthetics()) && (check_pick_vice_conflict(V.type, TRUE, usr) || (virtuetwo && check_pick_virtue_conflict(V.type, virtuetwo.type, TRUE, usr))))
					continue
				virtues_available[V.name] = V

			virtues_available = sort_list(virtues_available)
			var/current_choice = get_customization_picker_default(virtues_available, virtue)
			var/choice = tgui_input_list(usr, "Choose your primary virtue:", "Virtue Selection", virtues_available, default = current_choice, option_details = get_customization_picker_details(virtues_available))

			if(choice)
				var/datum/virtue/selected = virtues_available[choice]
				if(istype(selected, /datum/virtue/size/giant) && check_virtue_quirk_conflict(selected.type, TRUE, usr))
					return
				if(virtuetwo && check_pick_virtue_conflict(selected.type, virtuetwo.type, TRUE, usr))
					return
				if(length(selected.get_fitted_prosthetics()) && (!selected.prosthetics_fit_preferences(src) || check_pick_vice_conflict(selected.type) || check_virtue_quirk_conflict(selected.type) || (virtuetwo && check_pick_virtue_conflict(selected.type, virtuetwo.type))))
					return
				if(virtue_grants_residency(selected) && has_quirk(/datum/quirk/resident) && check_virtue_quirk_conflict(selected.type, TRUE, usr))
					return
				virtue = selected
				to_chat(usr, span_notice("Selected [choice] as primary virtue."))
				to_chat(usr, "<span class='info'>[selected.desc]</span>")
				open_vices_menu(usr)
			return

		if(action == "change_secondary")
			if(statpack.name != "Virtuous")
				to_chat(usr, span_warning("Second virtue is only available with the Virtuous statpack!"))
				return

			// Save state before change
			save_to_history()

			// Build virtue list
			var/list/virtues_available = list()
			for(var/path as anything in GLOB.virtues)
				var/datum/virtue/V = GLOB.virtues[path]
				if(!V.name)
					continue
				// Retired stubs resolve for old saves but never show up as a pick, and backgrounds
				// have their own list (see the change_background action below).
				if(V.unlisted || V.retired || istype(V, /datum/virtue/background))
					continue
				if(!V.prosthetics_fit_preferences(src))
					continue
				// Check if restricted by species
				if(length(pref_species.restricted_virtues))
					if(V.type in pref_species.restricted_virtues)
						continue
				// Skip if already selected as primary virtue
				if(virtue && V.type == virtue.type)
					continue
				// Check for conflicting vices
				if(check_pick_vice_conflict(V.type, TRUE, usr))
					continue
				// Check for conflicting virtues (with primary virtue)
				if(virtue && check_pick_virtue_conflict(V.type, virtue.type))
					continue
				// Check for conflicting quirks
				if(check_virtue_quirk_conflict(V.type, TRUE, usr))
					continue
				virtues_available[V.name] = V

			virtues_available = sort_list(virtues_available)
			var/current_choice = get_customization_picker_default(virtues_available, virtuetwo)
			var/choice = tgui_input_list(usr, "Choose your second virtue:", "Second Virtue Selection", virtues_available, default = current_choice, option_details = get_customization_picker_details(virtues_available))

			if(choice)
				var/datum/virtue/selected = virtues_available[choice]
				if(istype(selected, /datum/virtue/size/giant) && check_virtue_quirk_conflict(selected.type, TRUE, usr))
					return
				if(virtue && check_pick_virtue_conflict(selected.type, virtue.type, TRUE, usr))
					return
				if(length(selected.get_fitted_prosthetics()) && (statpack.name != "Virtuous" || !selected.prosthetics_fit_preferences(src) || check_pick_vice_conflict(selected.type) || check_virtue_quirk_conflict(selected.type) || (virtue && check_pick_virtue_conflict(selected.type, virtue.type))))
					return
				if(virtue_grants_residency(selected) && has_quirk(/datum/quirk/resident) && check_virtue_quirk_conflict(selected.type, TRUE, usr))
					return
				virtuetwo = selected
				to_chat(usr, span_notice("Selected [choice] as second virtue."))
				to_chat(usr, "<span class='info'>[selected.desc]</span>")
				open_vices_menu(usr)
			return

		if(action == "clear_primary")
			save_to_history()
			virtue = GLOB.virtues[/datum/virtue/none]
			to_chat(usr, span_notice("Cleared your primary virtue."))
			open_vices_menu(usr)
			return

		if(action == "clear_secondary")
			save_to_history()
			virtuetwo = GLOB.virtues[/datum/virtue/none]
			to_chat(usr, span_notice("Cleared your second virtue."))
			open_vices_menu(usr)
			return

		if(action == "change_background")
			save_to_history()
			var/list/backgrounds_available = list()
			for(var/path as anything in GLOB.virtues)
				var/datum/virtue/B = GLOB.virtues[path]
				if(!istype(B, /datum/virtue/background) || istype(B, /datum/virtue/background/none))
					continue
				// Retired stubs resolve for old saves but are never pickable again.
				if(!B.name || B.unlisted || B.retired)
					continue
				if(length(pref_species.restricted_virtues) && (B.type in pref_species.restricted_virtues))
					continue
				if(virtue && check_pick_virtue_conflict(B.type, virtue.type, TRUE, usr))
					continue
				if(virtuetwo && check_pick_virtue_conflict(B.type, virtuetwo.type, TRUE, usr))
					continue
				if(check_quirk_virtue_conflict(B.type, TRUE, usr))
					continue
				backgrounds_available[B.name] = B

			if(!length(backgrounds_available))
				to_chat(usr, span_warning("No backgrounds available to you - everything on offer conflicts with what you already have."))
				return

			backgrounds_available = sort_list(backgrounds_available)
			var/current_choice = get_customization_picker_default(backgrounds_available, virtue_background)
			var/choice = tgui_input_list(usr, "What was my lyfe before?", "Background Selection (loadouts are placed within thy stash)", backgrounds_available, default = current_choice, option_details = get_customization_picker_details(backgrounds_available))

			if(choice)
				var/datum/virtue/background/selected = backgrounds_available[choice]
				virtue_background = selected
				to_chat(usr, span_notice("Selected [choice] as background."))
				to_chat(usr, process_virtue_text(selected))
				open_vices_menu(usr)
			return

		if(action == "clear_background")
			save_to_history()
			virtue_background = GLOB.virtues[/datum/virtue/background/none]
			to_chat(usr, span_notice("Cleared your background."))
			open_vices_menu(usr)
			return

	if(href_list["quirk_action"])
		var/action = href_list["quirk_action"]

		if(action == "add")
			save_to_history()

			var/points_remaining = get_quirk_points_remaining()

			var/list/already_selected = list()
			for(var/datum/quirk/existing in quirks)
				already_selected += existing.type

			var/list/quirks_available = list()
			for(var/path as anything in GLOB.quirks)
				var/datum/quirk/Q = GLOB.quirks[path]
				if(!Q.name || istype(Q, /datum/quirk/none) || !Q.prosthetics_fit_preferences(src))
					continue
				// Skip if already taken
				if(Q.type in already_selected)
					continue
				// Check if restricted by species
				if(length(pref_species.restricted_quirks))
					if(Q.type in pref_species.restricted_quirks)
						continue
				// Check for conflicting virtues
				if(check_quirk_virtue_conflict(Q.type, Q.type != /datum/quirk/resident, usr))
					continue
				// Check for conflicting vices
				if(check_pick_vice_conflict(Q.type, TRUE, usr))
					continue
				// Check for conflicting quirks
				if(check_pick_quirk_conflict(Q.type, TRUE, usr))
					continue
				quirks_available[Q.name] = Q

			if(!length(quirks_available))
				to_chat(usr, span_warning("No quirks available to add - you already have everything that doesn't conflict with your virtues or vices."))
				return

			quirks_available = sort_list(quirks_available)
			var/list/quirk_details = get_customization_picker_details(quirks_available, tint_scene_quirks = TRUE)
			var/list/ordered_names = list()
			var/list/scene_names = list()
			for(var/quirk_name in quirks_available)
				var/list/detail = quirk_details[quirk_name]
				if(detail?["scene_quirk"])
					scene_names += quirk_name
				else
					ordered_names += quirk_name
			ordered_names += scene_names
			var/prompt_text = "Choose a quirk to add. Erotic quirks are in pink. ([points_remaining] point[points_remaining == 1 ? "" : "s"] available)"
			var/triumph_collateral = get_triumph_collateral()
			if(triumph_collateral)
				prompt_text += "\n(Costs [triumph_collateral] TRIUMPHS)"
			var/mob/quirk_editor = usr
			var/quirk_editing_slot = default_slot
			var/choice = tgui_input_list(quirk_editor, prompt_text, "Quirk Selection", ordered_names, option_details = quirk_details)

			if(choice in quirks_available)
				if(!owns_customization(quirk_editor) || default_slot != quirk_editing_slot)
					return
				var/datum/quirk/selected = quirks_available[choice]
				if(istype(selected, /datum/quirk/smallframe) || istype(selected, /datum/quirk/largeframe))
					if(has_quirk(selected.type) || (selected.type in pref_species.restricted_quirks) || check_quirk_virtue_conflict(selected.type, TRUE, usr) || check_pick_quirk_conflict(selected.type, TRUE, usr))
						return
				if(length(selected.fitted_prosthetics))
					if(QDELETED(quirk_editor) || !parent || quirk_editor.client != parent || default_slot != quirk_editing_slot || has_quirk(selected.type))
						return
					if(!selected.prosthetics_fit_preferences(src) || check_quirk_virtue_conflict(selected.type) || check_pick_vice_conflict(selected.type) || check_pick_quirk_conflict(selected.type))
						return
				if(istype(selected, /datum/quirk/high_milk_production))
					if(QDELETED(quirk_editor) || !parent || quirk_editor.client != parent || default_slot != quirk_editing_slot || has_quirk(selected.type))
						return
					milk_production_size = LARGE_BREASTS_SIZE
				if(istype(selected, /datum/quirk/assassintarget))
					var/mark_choice = choose_assassin_mark_type(quirk_editor)
					if(!mark_choice || QDELETED(quirk_editor) || !owns_customization(quirk_editor) || default_slot != quirk_editing_slot || has_quirk(selected.type))
						return
					assassin_mark_type = mark_choice
				if(istype(selected, /datum/quirk/milk_variety))
					var/milk_choice = pick_breast_milk_type(quirk_editor, breast_milk_choice)
					if(!(milk_choice in GLOB.breast_milk_types) || QDELETED(quirk_editor) || !parent || quirk_editor.client != parent || default_slot != quirk_editing_slot || has_quirk(selected.type))
						return
					if(check_pick_quirk_conflict(selected.type, TRUE, quirk_editor) || (selected.type in pref_species.restricted_quirks))
						return
					breast_milk_choice = milk_choice
				quirks += new selected.type()
				if(istype(selected, /datum/quirk/virgin))
					configure_virgin_attraction(usr)
				to_chat(usr, span_notice("Added [choice] as a quirk."))
				if(selected.desc)
					to_chat(usr, "<span class='info'>[selected.desc]</span>")
				customization_changed(usr)
			return

		if(action == "remove")
			var/index = text2num(href_list["index"])
			if(!index || index < 1 || index > length(quirks))
				return
			save_to_history()
			quirks.Cut(index, index + 1)
			customization_changed(usr)
			return

	if(href_list["statpack_action"])
		if(href_list["statpack_action"] == "clear" && customization_allows_empty_statpack)
			save_to_history()
			statpack = null
			customization_changed(usr)
			return
		if(href_list["statpack_action"] == "change")
			// Save state before change
			save_to_history()

			// Build statpack list
			var/list/statpacks_available = list()
			for (var/path as anything in GLOB.statpacks)
				if(!customization_allows_statpack(path))
					continue
				var/datum/statpack/SP = GLOB.statpacks[path]
				if (!SP.name)
					continue
				// Add stats to the name in the selection list
				var/display_name = SP.name
				var/stats = SP.generate_modifier_string()
				if(stats)
					display_name = "[SP.name] [stats]"
				statpacks_available[display_name] = SP

			statpacks_available = sort_list(statpacks_available)
			var/current_choice = get_customization_picker_default(statpacks_available, statpack)
			var/choice = tgui_input_list(usr, "Choose your statpack:", "Statpack Selection", statpacks_available, default = current_choice, large_window = TRUE)

			if(choice)
				if(!owns_customization(usr))
					return
				var/datum/statpack/selected = statpacks_available[choice]
				statpack = selected
				to_chat(usr, span_notice("Selected [choice] statpack."))
				to_chat(usr, "<span class='info'>[selected.description_string()]</span>")

				// Handle virtuetwo based on statpack
				if(statpack.name == "Virtuous")
					// Keep virtuetwo if we have it
				else
					virtuetwo = GLOB.virtues[/datum/virtue/none]

				customization_changed(usr)
			return

	if(href_list["assassin_mark_action"] == "configure")
		if(!has_quirk(/datum/quirk/assassintarget))
			return
		var/mob/mark_editor = usr
		var/editing_slot = default_slot
		var/mark_choice = choose_assassin_mark_type(mark_editor, sanitize_assassin_mark_type(assassin_mark_type))
		if(!mark_choice || QDELETED(mark_editor) || !owns_customization(mark_editor) || default_slot != editing_slot || !has_quirk(/datum/quirk/assassintarget))
			return
		save_to_history()
		assassin_mark_type = mark_choice
		customization_changed(mark_editor)
		return

	if(href_list["bite_venom_action"] == "configure")
		var/mob/editor = usr
		if(!owns_customization(editor) || !can_configure_bite_venom())
			return
		var/editing_slot = default_slot
		var/previous_choice = bite_venom_choice
		var/static/list/details = list(
			"Lamia Venom" = list("description" = "Drains stamina when the target has at least half left. It can blur their senses and make them feel a burning sensation. Lamias are immune."),
			"Emberwine" = list("description" = "After a delay, raises arousal and lowers Strength by 1, Willpower and Speed by 2, and Intelligence by 3. Targets in medium or heavy armor can briefly be immobilized. Repeated doses can cause intoxication, overdose, or addiction. Requires the target's erotic content preference."),
			"Paralytic Venom" = list("description" = "Aragn spider venom causes repeated five-second bouts of paralysis. Constitution, Willpower, Strength, and Fortune help the target resist and clear it."),
			"Sleep Venom" = list("description" = "Zizo's Bane makes the target drowsy before putting them to sleep for 20 seconds. If they are in combat mode when first dosed, it only slows them."),
		)
		var/choice = tgui_input_list(editor, "Choose the venom your bite delivers.", "Venomous Bite", GLOB.bite_venom_types, previous_choice, strict_modern = TRUE, option_details = details, window_width = 800, window_height = 480)
		if(!(choice in GLOB.bite_venom_types) || QDELETED(editor) || !owns_customization(editor) || default_slot != editing_slot || !can_configure_bite_venom() || bite_venom_choice != previous_choice || choice == previous_choice)
			return
		save_to_history()
		bite_venom_choice = choice
		customization_changed(editor)
		return

	if(href_list["gnoll_tracking_action"] == "configure" || href_list["werewolf_tracking_action"] == "configure")
		var/werewolf_mark = href_list["werewolf_tracking_action"] == "configure"
		var/datum/quirk/quirk_type = werewolf_mark ? /datum/quirk/werewolf_hunted : /datum/quirk/hunted
		if(!has_quirk(quirk_type))
			return
		var/mob/editor = usr
		var/editing_slot = default_slot
		var/list/options = list("Warned", "Unwarned")
		var/unwarned = werewolf_mark ? werewolf_tracking_unwarned : gnoll_tracking_unwarned
		var/hunter = werewolf_mark ? "werewolf" : "gnoll"
		var/choice = tgui_input_list(editor, "Choose whether you sense a [hunter] picking up your trail:", initial(quirk_type.name), options, unwarned ? "Unwarned" : "Warned")
		if(!(choice in options) || QDELETED(editor) || !owns_customization(editor) || default_slot != editing_slot || !has_quirk(quirk_type))
			return
		save_to_history()
		if(werewolf_mark)
			werewolf_tracking_unwarned = choice == "Unwarned"
		else
			gnoll_tracking_unwarned = choice == "Unwarned"
		customization_changed(editor)
		return

	if(href_list["virgin_action"])
		if(href_list["virgin_action"] == "configure")
			configure_virgin_attraction(usr)
			customization_changed(usr)
		return

	if(href_list["hypnotic_gaze_action"])
		var/presence = text2num(href_list["presence"]) == TRUE
		var/quirk_type = presence ? /datum/quirk/hypnotic_presence : /datum/quirk/hypnotic_gaze
		if(href_list["hypnotic_gaze_action"] != "configure" || !has_quirk(quirk_type))
			return
		var/mob/editor = usr
		if(!editor || editor.client != parent)
			return
		var/title = presence ? "Hypnotic Presence" : "Hypnotic Gaze"
		var/editing_slot = default_slot
		var/style = presence ? hypnotic_presence_style : hypnotic_gaze_style
		var/text = presence ? hypnotic_presence_text : hypnotic_gaze_text
		var/new_style = tgui_input_list(editor, "Choose your examine text's style:", title, hypnotic_gaze_styles(), style)
		if(!new_style || !editor || editor.client != parent || default_slot != editing_slot || !has_quirk(quirk_type))
			return
		var/prompt = presence ? "Text shown when others examine your presence:" : "Text shown when others can see your eyes:"
		var/new_text = tgui_input_text(editor, prompt, title, text, max_length = 100, multiline = TRUE, encode = FALSE)
		if(isnull(new_text) || !editor || editor.client != parent || default_slot != editing_slot || !has_quirk(quirk_type))
			return
		save_to_history()
		if(presence)
			hypnotic_presence_text = sanitize_hypnotic_presence_text(new_text)
			hypnotic_presence_style = sanitize_hypnotic_gaze_style(new_style)
		else
			hypnotic_gaze_text = sanitize_hypnotic_gaze_text(new_text)
			hypnotic_gaze_style = sanitize_hypnotic_gaze_style(new_style)
		customization_changed(editor)
		return

	if(href_list["second_bark_action"])
		edit_second_voice_bark(usr, href_list["second_bark_action"])
		return

	if(href_list["milk_variety_action"] == "configure")
		var/quirk_type = /datum/quirk/milk_variety
		var/mob/editor = usr
		if(!has_quirk(quirk_type) || !editor || !parent || editor.client != parent)
			return
		var/editing_slot = default_slot
		var/previous_choice = breast_milk_choice
		var/choice = pick_breast_milk_type(editor, previous_choice)
		if(!(choice in GLOB.breast_milk_types) || QDELETED(editor) || !owns_customization(editor) || editing_slot != default_slot || !has_quirk(quirk_type) || breast_milk_choice != previous_choice || choice == previous_choice)
			return
		save_to_history()
		breast_milk_choice = choice
		save_character()
		open_vices_menu(editor)
		return

	if(href_list["milk_production_action"])
		var/quirk_type = /datum/quirk/high_milk_production
		if(href_list["milk_production_action"] != "configure" || !has_quirk(quirk_type))
			return
		var/mob/editor = usr
		if(!editor || !parent || editor.client != parent)
			return
		var/editing_slot = default_slot
		var/previous_size = milk_production_size
		var/size_name = find_key_by_value(GLOB.named_breast_sizes, previous_size)
		var/choice = tgui_input_list(editor, "Choose the size used for milk storage and release.", "High Milk Production", GLOB.named_breast_sizes, size_name)
		if(!(choice in GLOB.named_breast_sizes) || QDELETED(editor) || !parent || editor.client != parent || editing_slot != default_slot || !has_quirk(quirk_type) || milk_production_size != previous_size)
			return
		var/new_size = GLOB.named_breast_sizes[choice]
		if(new_size == previous_size)
			return
		save_to_history()
		milk_production_size = new_size
		save_character()
		customization_changed(editor)
		return

	if(href_list["sleep_talk_action"])
		var/slot = text2num(href_list["slot"])
		if(href_list["sleep_talk_action"] != "configure" || !(slot in 1 to 6))
			return
		var/datum/charflaw/selected_vice = vars["vice[slot]"]
		var/mob/editor = usr
		if(!istype(selected_vice, /datum/charflaw/heavy_eyelids) || !editor || editor.client != parent)
			return
		var/editing_slot = default_slot
		var/new_phrase = tgui_input_text(editor, "What might you mutter in your sleep? Each sleep has a 15% chance of saying this once. Leave blank to disable.", "Sleep Talk", sleep_talk_phrase, max_length = 160, encode = FALSE)
		if(isnull(new_phrase) || !editor || editor.client != parent || default_slot != editing_slot || vars["vice[slot]"] != selected_vice)
			return
		new_phrase = sanitize_sleep_talk_phrase(new_phrase)
		if(CHAT_FILTER_CHECK(new_phrase))
			to_chat(editor, span_warning("That phrase contains a word prohibited in IC chat."))
			return
		save_to_history()
		sleep_talk_phrase = new_phrase
		open_vices_menu(editor)
		return

	if(href_list["redolent_action"])
		if(href_list["redolent_action"] != "configure")
			return
		if(!has_quirk(/datum/quirk/redolent))
			return

		var/list/scent_types = list(
			"Gross" = "Gross",
			"Neutral" = "Neutral",
			"Pleasant" = "Pleasant"
		)
		var/type_choice = tgui_input_list(usr, "Choose how others perceive your scent:", "Redolent", scent_types)
		if(!type_choice)
			return
		var/new_scent_type = scent_types[type_choice]
		var/list/scent_actions = list("Describe scent", "Use default")
		var/scent_action = tgui_input_list(usr, "Describe the scent:", "Redolent", scent_actions)
		if(!scent_action)
			return
		var/new_scent
		if(scent_action == "Use default")
			new_scent = get_default_redolent_scent(new_scent_type)
		else
			var/scent_leadin = redolent_scent_leadin(new_scent_type)
			var/scent_prompt = "Describe the scent - a preview of the output in game is shown below:"
			new_scent = tgui_input_text(usr, scent_prompt, "Redolent", redolent_scent, max_length = 100, multiline = TRUE, encode = FALSE, preview_leadin = scent_leadin)
			if(isnull(new_scent))
				return
			// Native input does not enforce the TGUI length limit.
			new_scent = trim(copytext_char(trim(new_scent), 1, 101))
			if(!length(new_scent))
				new_scent = get_default_redolent_scent(new_scent_type)

		save_to_history()
		redolent_type = new_scent_type
		redolent_scent = new_scent
		to_chat(usr, span_notice("Set my Redolent scent to [redolent_type]."))
		customization_changed(usr)
		return

	if(href_list["vice_action"])
		var/action = href_list["vice_action"]
		var/slot = text2num(href_list["slot"])

		if(!slot || slot < 1 || slot > customization_vice_slots || slot != round(slot))
			return

		var/slot_var = "vice[slot]"

		switch(action)
			if("select", "change")
				if(customization_requires_first_vice && slot > 1 && istype(vice1, /datum/charflaw/noflaw))
					to_chat(usr, span_warning("Clear Vice Slot 1's No Flaw pick before selecting other vices."))
					return

				// Show vice selection menu
				var/list/vices_available = list()

				// Get all currently selected vices to prevent duplicates
				var/list/selected_vices = list()
				for(var/i in 1 to customization_vice_slots)
					var/datum/charflaw/existing_vice = vars["vice[i]"]
					if(existing_vice)
						selected_vices += existing_vice.type

				var/list/vice_options = get_vice_picker_options()
				for(var/vice_name in vice_options)
					var/vice_type = vice_options[vice_name]

					// Skip if already selected in another slot
					var/datum/charflaw/current_vice = vars[slot_var]
					if((vice_type in selected_vices) && current_vice?.type != vice_type)
						continue

					if(check_vice_pick_conflict(vice_type, TRUE, usr))
						continue

					// Check for conflicting vices (eye-related)
					if(check_vice_vice_conflict(vice_type, selected_vices, TRUE, usr))
						continue

					vices_available[vice_name] = vice_type

				vices_available = sort_list(vices_available)
				var/mob/editor = usr
				var/client/editing_client = editor?.client
				var/editing_slot = default_slot
				var/editing_revision = bounty_preset_slot_revision
				var/datum/charflaw/previous_vice = vars[slot_var]
				var/choice = tgui_input_list(editor, "Select a vice for slot [slot]:", "Vice Selection", vices_available, option_details = get_customization_picker_details(vices_available, slot))

				if(choice)
					if(QDELETED(editor) || !editing_client || editor.client != editing_client || parent != editing_client || !owns_customization(editor) || editing_client.mob != editor)
						return
					if(default_slot != editing_slot || bounty_preset_slot_revision != editing_revision || vars[slot_var] != previous_vice)
						return
					var/datum/charflaw/selected = vices_available[choice]
					if(!ispath(selected, /datum/charflaw) || check_vice_pick_conflict(selected))
						return
					if(customization_requires_first_vice && slot > 1 && istype(vice1, /datum/charflaw/noflaw))
						return
					var/list/other_vices = list()
					for(var/i in 1 to 6)
						if(i == slot)
							continue
						var/datum/charflaw/other_vice = vars["vice[i]"]
						if(other_vice)
							other_vices += other_vice.type
					if((selected in other_vices) || check_vice_vice_conflict(selected, other_vices))
						return
					// Create new vice and set in preferences
					save_to_history()
					vars[slot_var] = new selected()
					var/datum/charflaw/new_vice = vars[slot_var]

					// Clear legacy charflaw when using new vice system
					charflaw = null
					if(customization_requires_first_vice)
						finish_vice_onboarding(editor)

					// Vices are intentionally not hot-applied to a living in-round character.
					// They are saved to preferences and applied on the next spawn.
					if(ishuman(editor))
						var/mob/living/carbon/human/H = editor
						if(H.real_name == real_name)
							to_chat(editor, span_notice("Vice changes saved. They will apply next time you spawn."))

					to_chat(editor, span_notice("Selected [choice] for vice slot [slot]."))
					if(new_vice.desc)
						to_chat(editor, "<span class='info'>[new_vice.desc]</span>")
					customization_changed(editor, focus_vice = TRUE)

			if("clear")
				// Clearing slot 1 falls back to No Flaw rather than leaving it empty.
				// Slots 2-6 must be cleared first, or you'd have No Flaw and other vices at once.
				if(customization_requires_first_vice && slot == 1 && (vice2 || vice3 || vice4 || vice5 || vice6))
					to_chat(usr, span_warning("Clear other vices first."))
					return
				if(!customization_requires_first_vice)
					save_to_history()
				vars[slot_var] = (customization_requires_first_vice && slot == 1) ? new /datum/charflaw/noflaw() : null

				// Vices are intentionally not hot-applied to a living in-round character.
				// They are saved to preferences and applied on the next spawn.
				if(usr && ishuman(usr))
					var/mob/living/carbon/human/H = usr
					if(H.real_name == real_name)
						to_chat(usr, span_notice("Vice changes saved. They will apply next time you spawn."))

				customization_changed(usr, focus_vice = TRUE)

	var/armor_field = href_list["edit_natural_armor"]
	if(armor_field == "name" || armor_field == "description")
		var/mob/editor = usr
		if(!editor || editor.client != parent || !has_natural_armor_virtue())
			return
		var/editing_slot = default_slot
		var/field_var = armor_field == "name" ? NAMEOF(src, natural_armor_name) : NAMEOF(src, natural_armor_desc)
		var/previous_value = vars[field_var]
		var/title = armor_field == "name" ? "Natural Armor Name" : "Natural Armor Description"
		var/new_value = tgui_input_text(editor, "Enter a [armor_field] for your Natural Armor. Leave blank to choose one at spawn.", title, previous_value, max_length = 200, encode = FALSE)
		if(isnull(new_value) || editor.client != parent || default_slot != editing_slot || vars[field_var] != previous_value || !has_natural_armor_virtue())
			return
		save_to_history()
		vars[field_var] = sanitize_natural_armor_text(new_value)
		open_vices_menu(editor)
		return

	if(href_list["loadout_action"])
		if(usr?.client != parent)
			return

		var/action = href_list["loadout_action"]
		var/slot = text2num(href_list["slot"])

		if(!slot || slot < 1 || slot > LOADOUT_SLOT_COUNT || slot != round(slot))
			return

		var/slot_var = (slot == 1) ? "loadout" : "loadout[slot]"

		if(action == "preview")
			show_loadout_equipped_preview(usr, slot, slot_var)
			return

		// Pickers record their own undo entry when an edit is confirmed.
		if(action == "clear")
			save_to_history()

		switch(action)
			if("item")
				open_loadout_menu(usr, slot)
				return

			if("clear")
				vars[slot_var] = null
				vars["loadout_[slot]_name"] = null
				vars["loadout_[slot]_desc"] = null
				vars["loadout_[slot]_hex"] = null
				clear_loadout_detail_colors(slot)
				loadout_markdown_fields -= "loadout_[slot]_name"
				loadout_markdown_fields -= "loadout_[slot]_desc"
				customization_changed(usr)
				return

			if("rename", "describe")
				var/datum/loadout_item/current = vars[slot_var]
				if(!istype(current))
					return
				var/mob/editor = usr
				var/editing_slot = default_slot
				var/is_name = action == "rename"
				var/field = "loadout_[slot]_[is_name ? "name" : "desc"]"
				var/original_text = vars[field]
				var/prompt = is_name ? "Enter a custom name (Markdown supported: *italics*, **bold**, -=ffcc00colored text=-. Start a name with \\improper to enable articles. leave blank for default):" : "Enter a custom description (Markdown supported: *italics*, **bold**, -=ffcc00colored text=-):"
				var/new_text = tgui_input_text(editor, prompt, is_name ? "Rename Item" : "Describe Item", html_decode(original_text), max_length = is_name ? MAX_NAME_LEN : 500, multiline = !is_name, encode = FALSE)
				// Dialogs can outlive their character, selected item, editor or original field.
				if(!editor || editor.client != parent || default_slot != editing_slot || vars[slot_var] != current || vars[field] != original_text)
					return
				if(set_loadout_custom_text(slot, is_name, new_text))
					customization_changed(editor)
				return

			if("color")
				var/datum/loadout_item/current = vars[slot_var]
				if(!istype(current))
					return
				var/mob/editor = usr
				var/editing_slot = default_slot
				var/list/channels = loadout_color_channels(current.path)
				var/channel = "Primary"
				if(length(channels) > 1)
					channel = tgui_input_list(editor, "Choose which part to color:", "Item Color", channels)
					if(!(channel in channels) || QDELETED(editor) || !parent || editor.client != parent || !owns_customization(editor) || default_slot != editing_slot || vars[slot_var] != current)
						return

				var/primary = channel == "Primary"
				var/field = primary ? "loadout_[slot]_hex" : "[slot]:[channel]"
				var/original_color = primary ? vars[field] : loadout_detail_colors[field]
				var/current_color = original_color
				if(!current_color && !primary)
					var/obj/item/item_type = current.path
					current_color = channel == "Secondary" ? initial(item_type.detail_color) : initial(item_type.altdetail_color)

				var/choice = tgui_input_list(editor, "Choose how to color this part:", "[channel] Color", list("Custom Color", "Preset Color", "Default"))
				if(!choice || QDELETED(editor) || !parent || editor.client != parent || !owns_customization(editor) || default_slot != editing_slot || vars[slot_var] != current)
					return
				var/new_color
				if(choice == "Custom Color")
					new_color = color_pick_sanitized(editor, "Choose your item color:", "[channel] Color", current_color || "#ffffff")
					if(!new_color)
						return
					new_color = sanitize_hexcolor(new_color, 6, TRUE)
				else if(choice == "Preset Color")
					var/preset = tgui_input_list(editor, "Choose a color for this part:", "[channel] Color", GLOB.colorlist)
					if(!preset)
						return
					new_color = GLOB.colorlist[preset]

				if(QDELETED(editor) || !parent || editor.client != parent || !owns_customization(editor) || default_slot != editing_slot || vars[slot_var] != current)
					return
				if((primary ? vars[field] : loadout_detail_colors[field]) != original_color || new_color == original_color)
					return
				save_to_history()
				if(primary)
					vars[field] = new_color
				else if(new_color)
					loadout_detail_colors[field] = new_color
				else
					loadout_detail_colors -= field
				customization_changed(editor)
				return

	if(href_list["language_action"])
		var/action = href_list["language_action"]
		if(action == "intellectual_add" || action == "intellectual_remove")
			var/lang = href_list["lang"]
			if(!has_intellectual_background() || !(lang in available_intellectual_languages()))
				return
			var/list/selected = get_intellectual_languages()
			if(action == "intellectual_add")
				if(length(selected) >= 3 || (lang in selected))
					return
				selected += lang
			else
				if(!(lang in selected))
					return
				selected -= lang
			save_to_history()
			intellectual_languages = selected
			customization_changed(usr)
			return

		save_to_history()
		var/list/reserved = get_intellectual_language_paths()

		// Handle free language
		if(action == "free_select" || action == "free_change")
			var/static/list/selectable_languages = list(
				/datum/language/elvish,
				/datum/language/dwarvish,
				/datum/language/orcish,
				/datum/language/hellspeak,
				/datum/language/draconic,
				/datum/language/celestial,
				/datum/language/canilunzt,
				/datum/language/grenzelhoftian,
				/datum/language/kazengunese,
				/datum/language/etruscan,
				/datum/language/gronnic,
				/datum/language/hammerholdian,
				/datum/language/otavan,
				/datum/language/aavnic,
				/datum/language/merar,
				/datum/language/thievescant/signlanguage,
				/datum/language/abyssal,
			)
			var/list/choices = list("None")
			for(var/language in selectable_languages)
				if((language in pref_species.languages) || (language in reserved) || language == extra_language_1 || language == extra_language_2)
					continue
				var/datum/language/a_language = new language()
				choices[a_language.name] = language
				qdel(a_language)

			var/chosen_language = input(usr, "Choose your character's extra language:", "EXTRA LANGUAGE") as null|anything in choices
			if(chosen_language)
				if(!owns_customization(usr))
					return
				if(chosen_language == "None")
					extra_language = "None"
				else
					extra_language = choices[chosen_language]
			customization_changed(usr)
			return

		// Handle triumph languages
		var/slot = text2num(href_list["slot"])

		if(!(slot in 1 to 2))
			return

		var/slot_var = slot == 1 ? "extra_language_1" : "extra_language_2"

		switch(action)
			if("clear")
				vars[slot_var] = "None"
				to_chat(usr, span_notice("Cleared language slot [slot]."))
				customization_changed(usr)
			if("select", "change")
				// Show language selection menu
				var/static/list/selectable_languages = list(
					/datum/language/elvish,
					/datum/language/dwarvish,
					/datum/language/orcish,
					/datum/language/hellspeak,
					/datum/language/draconic,
					/datum/language/celestial,
					/datum/language/canilunzt,
					/datum/language/grenzelhoftian,
					/datum/language/kazengunese,
					/datum/language/etruscan,
					/datum/language/gronnic,
					/datum/language/hammerholdian,
					/datum/language/otavan,
					/datum/language/aavnic,
					/datum/language/merar,
					/datum/language/thievescant/signlanguage,
					/datum/language/abyssal,
				)

				var/list/choices = list("None")
				for(var/language in selectable_languages)
					if((language in pref_species.languages) || (language in reserved))
						continue

					// Check if already selected in other slot
					var/other_slot_var = slot == 1 ? "extra_language_2" : "extra_language_1"
					if(vars[other_slot_var] == language)
						continue

					// Check if already selected as free language
					if(extra_language == language)
						continue

					var/datum/language/a_language = new language()
					choices[a_language.name] = language
					qdel(a_language)

				var/chosen_language = input(usr, "Choose a language (Slot 1: 2 Triumphs, Slot 2: 4 Triumphs):", "Language Selection") as null|anything in choices

				if(chosen_language)
					if(!owns_customization(usr))
						return
					if(chosen_language == "None")
						vars[slot_var] = "None"
					else
						var/language_path = choices[chosen_language]

						// Check triumph cost against ACTUAL player triumph pool (not vice points)
						var/slot_cost = slot == 1 ? 2 : 4
						var/total_triumphs = usr.get_triumphs()
						var/spent_points = 0
						// Count current language purchases (excluding this slot)
						var/other_slot = slot == 1 ? 2 : 1
						var/other_slot_var = slot == 1 ? "extra_language_2" : "extra_language_1"
						if(vars[other_slot_var] && vars[other_slot_var] != "None")
							spent_points += (other_slot == 1 ? 2 : 4)
						if(spent_points + slot_cost > total_triumphs)
							to_chat(usr, span_warning("Not enough triumphs! Need [slot_cost], but only have [total_triumphs - spent_points] remaining."))
							return
						vars[slot_var] = language_path
						to_chat(usr, span_notice("Selected [chosen_language] for language slot [slot] ([slot_cost] Triumphs)."))
				customization_changed(usr)

/datum/preferences/proc/configure_virgin_attraction(mob/user)
	if(!has_quirk(/datum/quirk/virgin))
		return
	var/slot = default_slot
	var/list/choice = tgui_input_checkboxes(user, "Select one or more pronoun groups. Any includes everyone and overrides individual choices. Clothing variants count under the same pronouns.", "Virgin: Attraction", virgin_attraction_options(), min_checked = 1, max_checked = 5, default_checked = sanitize_virgin_attraction(virgin_attraction), strict_modern = TRUE)
	if(!islist(choice) || !length(choice) || QDELETED(user) || user.client != parent || slot != default_slot || !has_quirk(/datum/quirk/virgin))
		return
	save_to_history()
	virgin_attraction = sanitize_virgin_attraction(choice)

/// Find the option label for the saved pick, which may be a separate instance.
/datum/preferences/proc/get_customization_picker_default(list/options, datum/current_pick)
	if(!current_pick)
		return null
	for(var/option in options)
		var/datum/pick = options[option]
		if(pick.type == current_pick.type)
			return option
	return null

/datum/preferences/proc/pick_breast_milk_type(mob/editor, previous_choice)
	var/datum/quirk/milk_variety/milk_quirk = GLOB.quirks[/datum/quirk/milk_variety]
	var/list/details = list()
	for(var/flavor in GLOB.breast_milk_types)
		var/cost = milk_quirk.get_flavor_cost(flavor)
		var/description = "Your breasts produce regular milk."
		if(flavor == "Rich Milk")
			description = "[milk_quirk.rich_desc] [milk_quirk.rich_custom_text]"
		details[flavor] = list("description" = description, "cost" = "[cost] Q-Point[cost == 1 ? "" : "s"]")
	return tgui_input_list(editor, "Choose the type of milk your character produces.", "Milk Variety", GLOB.breast_milk_types, previous_choice, option_details = details)

/// Display metadata only; original names remain the authoritative return values.
/datum/preferences/proc/get_customization_picker_details(list/options, vice_slot = 0, tint_scene_quirks = FALSE)
	var/static/list/scene_quirk_types = list(
		/datum/quirk/accursedtastes,
		/datum/quirk/acquiredtastes,
		/datum/quirk/bodyshaper,
		/datum/quirk/bodytransformer,
		/datum/quirk/hormoneexpert,
		/datum/quirk/clicker_trained,
		/datum/quirk/dream_dust,
		/datum/quirk/dulled_sensitivity,
		/datum/quirk/endowed_by_baotha,
		/datum/quirk/erotic_drainer,
		/datum/quirk/erotic_energy_drainer,
		/datum/quirk/fabledlover,
		/datum/quirk/fat_knot,
		/datum/quirk/heightened_sensitivity,
		/datum/quirk/high_milk_production,
		/datum/quirk/high_production,
		/datum/quirk/hypnotic_gaze,
		/datum/quirk/hypnotic_presence,
		/datum/quirk/instant_transform,
		/datum/quirk/milk_variety,
		/datum/quirk/orgasmdenier,
		/datum/quirk/overly_fertile,
		/datum/quirk/panel_oxygen_safety,
		/datum/quirk/poppable,
		/datum/quirk/quick_egg_production,
		/datum/quirk/quick_load_recovery,
		/datum/quirk/resilientlover,
		/datum/quirk/roughlover,
		/datum/quirk/saccharine_keepsake,
		/datum/quirk/venomous_bite,
		/datum/quirk/virgin,
	)
	var/list/details = list()
	for(var/option in options)
		var/value = options[option]
		var/label = option
		var/description = ""
		var/cost = ""
		if(ispath(value, /datum/charflaw))
			var/datum/charflaw/vice = GLOB.charflaw_singletons[value]
			if(!istype(vice))
				continue
			description = vice.desc
			label = replacetext(label, " (+[vice.point_value] Q-Points)", "")
			var/is_required_vice = customization_requires_first_vice && vice_slot == 1
			var/points = is_required_vice ? 0 : vice.point_value
			cost = is_required_vice ? "0 Q-Points (first vice)" : "+[points] Q-Point[points == 1 ? "" : "s"]"
		else if(istype(value, /datum/customization_trait))
			var/datum/customization_trait/pick = value
			description = pick.desc
			if(istype(pick, /datum/quirk))
				var/datum/quirk/quirk = pick
				cost = quirk.get_point_cost_label()
				var/suffix = " ([cost])"
				if(copytext(label, -length(suffix)) == suffix)
					label = copytext(label, 1, -length(suffix))
				if(!pick.triumph_cost && cost == "0 Q-Points")
					cost = ""
			if(pick.triumph_cost)
				var/static/regex/triumph_suffix = regex(@"\s*\(-[0-9]+(?:\.[0-9]+)?\s*(?:TRI|TRIUMPHS?)\)\s*$", "i")
				label = triumph_suffix.Replace(label, "")
				cost += "[cost ? "; " : ""][pick.triumph_cost] TRIUMPHS"
				// New() already appends this sentence to desc; show it once in the cost column.
				description = replacetext(description, "Costs [pick.triumph_cost] TRIUMPHS.", "")
		else
			continue
		var/list/detail = list("label" = label, "description" = customization_picker_plain_text(description), "cost" = cost)
		if(tint_scene_quirks && istype(value, /datum/quirk))
			var/datum/quirk/quirk = value
			if(quirk.type in scene_quirk_types)
				detail["scene_quirk"] = TRUE
		details[option] = detail
	return details

/// Render existing description formatting as plain text, never executable HTML.
/proc/customization_picker_plain_text(text)
	if(!istext(text))
		return ""
	var/static/regex/breaks = regex(@"<br\s*/?>|</p>|</li>", "gi")
	var/static/regex/tags = regex(@"<[^>]*>", "g")
	return trim(html_decode(tags.Replace(breaks.Replace(text, "\n"), "")))
