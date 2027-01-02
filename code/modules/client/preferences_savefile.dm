//This is the lowest supported version, anything below this is completely obsolete and the entire savefile will be wiped.
#define SAVEFILE_VERSION_MIN	18

//This is the current version, anything below this will attempt to update (if it's not obsolete)
//	You do not need to raise this if you are adding new values that have sane defaults.
//	Only raise this value when changing the meaning/format/name/layout of an existing value
//	where you would want the updater procs below to run

//	This also works with decimals.
#define SAVEFILE_VERSION_MAX 40

/// Safely extract a type path from datums or type values. Returns null if unset or invalid
/proc/preferences_typepath_or_null(value)
	if(isnull(value))
		return null
	if(ispath(value))
		return value
	if(istype(value, /datum))
		var/datum/D = value
		return D.type
	return null

// Convert a string path to an actual type path, returns null if invalid
// This is needed for JSON-decoded presets where type paths become strings
/proc/string_to_typepath(value)
	if(isnull(value))
		return null
	if(ispath(value))
		return value
	if(istext(value))
		// Try to convert string to type path
		var/path = text2path(value)
		if(ispath(path))
			return path
	return null

/*
SAVEFILE UPDATING/VERSIONING - 'Simplified', or rather, more coder-friendly ~Carn
	This proc checks if the current directory of the savefile S needs updating
	It is to be used by the load_character and load_preferences procs.
	(S.cd=="/" is preferences, S.cd=="/character[integer]" is a character slot, etc)

	if the current directory's version is below SAVEFILE_VERSION_MIN it will simply wipe everything in that directory
	(if we're at root "/" then it'll just wipe the entire savefile, for instance.)

	if its version is below SAVEFILE_VERSION_MAX but above the minimum, it will load data but later call the
	respective update_preferences() or update_character() proc.
	Those procs allow coders to specify format changes so users do not lose their setups and have to redo them again.

	Failing all that, the standard sanity checks are performed. They simply check the data is suitable, reverting to
	initial() values if necessary.
*/
/datum/preferences/proc/savefile_needs_update(savefile/S)
	var/savefile_version
	S["version"] >> savefile_version

	if(savefile_version < SAVEFILE_VERSION_MIN)
		S.dir.Cut()
		return -2
	if(savefile_version < SAVEFILE_VERSION_MAX)
		return savefile_version
	return -1

//should these procs get fairly long
//just increase SAVEFILE_VERSION_MIN so it's not as far behind
//SAVEFILE_VERSION_MAX and then delete any obsolete if clauses
//from these procs.
//This only really meant to avoid annoying frequent players
//if your savefile is 3 months out of date, then 'tough shit'.

/datum/preferences/proc/update_preferences(current_version, savefile/S)
	if(current_version < 29)
		key_bindings = (hotkeys) ? deepCopyList(GLOB.hotkey_keybinding_list_by_key) : deepCopyList(GLOB.classic_keybinding_list_by_key)
		parent.update_movement_keys()
		to_chat(parent, span_danger("Empty keybindings, setting default to [hotkeys ? "Hotkey" : "Classic"] mode"))
	if(current_version < 31) // RAISE THIS TO SAVEFILE_VERSION_MAX (and make sure to add +1 to the version) EVERY TIME YOU ADD SERVER-CHANGING KEYBINDS LIKE CHANGING HOW SAY WORKS!!
		force_reset_keybindings_direct(TRUE)
		addtimer(CALLBACK(src, PROC_REF(force_reset_keybindings)), 30)
	if(current_version < 35)
		patreon_say_color = "ff7a05"
		patreon_say_color_enabled = FALSE
	if(current_version < 40)
		// Preserve existing assignments, including the usual hand swaps on Q/E.
		key_bindings = sanitize_islist(key_bindings, list())
		key_bindings["Q"] = sanitize_islist(key_bindings["Q"], list()) | list(KEYBIND_PIXEL_ROTATE_LEFT)
		key_bindings["E"] = sanitize_islist(key_bindings["E"], list()) | list(KEYBIND_PIXEL_ROTATE_RIGHT)

/datum/preferences/proc/update_character(current_version, savefile/S)
	if(current_version < 19)
		pda_style = "mono"
	if(current_version < 20)
		pda_color = "#808000"
	if((current_version < 21) && features["ethcolor"] && (features["ethcolor"] == "#9c3030"))
		features["ethcolor"] = "9c3030"
	if(current_version < 22)
		job_preferences = list() //It loaded null from nonexistant savefile field.
		var/job_civilian_high = 0
		var/job_civilian_med = 0
		var/job_civilian_low = 0

		var/job_medsci_high = 0
		var/job_medsci_med = 0
		var/job_medsci_low = 0

		var/job_engsec_high = 0
		var/job_engsec_med = 0
		var/job_engsec_low = 0

		S["job_civilian_high"]	>> job_civilian_high
		S["job_civilian_med"]	>> job_civilian_med
		S["job_civilian_low"]	>> job_civilian_low
		S["job_medsci_high"]	>> job_medsci_high
		S["job_medsci_med"]		>> job_medsci_med
		S["job_medsci_low"]		>> job_medsci_low
		S["job_engsec_high"]	>> job_engsec_high
		S["job_engsec_med"]		>> job_engsec_med
		S["job_engsec_low"]		>> job_engsec_low

		//Can't use SSjob here since this happens right away on login
		for(var/job in subtypesof(/datum/job))
			var/datum/job/J = job
			var/new_value
			var/fval = initial(J.flag)
			switch(initial(J.department_flag))
				if(CIVILIAN)
					if(job_civilian_high & fval)
						new_value = JP_HIGH
					else if(job_civilian_med & fval)
						new_value = JP_MEDIUM
					else if(job_civilian_low & fval)
						new_value = JP_LOW
				if(MEDSCI)
					if(job_medsci_high & fval)
						new_value = JP_HIGH
					else if(job_medsci_med & fval)
						new_value = JP_MEDIUM
					else if(job_medsci_low & fval)
						new_value = JP_LOW
				if(ENGSEC)
					if(job_engsec_high & fval)
						new_value = JP_HIGH
					else if(job_engsec_med & fval)
						new_value = JP_MEDIUM
					else if(job_engsec_low & fval)
						new_value = JP_LOW
			if(new_value)
				job_preferences[initial(J.title)] = new_value
	if(current_version < 23)
		if(all_quirks)
			all_quirks -= "Physically Obstructive"
			all_quirks -= "Neat"
			all_quirks -= "NEET"
	if(current_version < 25)
		randomise = list(RANDOM_UNDERWEAR = TRUE, RANDOM_UNDERWEAR_COLOR = TRUE, RANDOM_UNDERSHIRT = TRUE, RANDOM_SOCKS = TRUE, RANDOM_BACKPACK = TRUE, RANDOM_JUMPSUIT_STYLE = FALSE, RANDOM_SKIN_TONE = TRUE, RANDOM_EYE_COLOR = TRUE)
		if(S["name_is_always_random"] == 1)
			randomise[RANDOM_NAME] = TRUE
		if(S["body_is_always_random"] == 1)
			randomise[RANDOM_BODY] = TRUE
		if(S["species_is_always_random"] == 1)
			randomise[RANDOM_SPECIES] = TRUE
		if(S["backbag"])
			S["backbag"]	>> backpack
		if(S["hair_style_name"])
			S["hair_style_name"]	>> hairstyle
		if(S["facial_style_name"])
			S["facial_style_name"]	>> facial_hairstyle
	if(current_version < 30)
		S["voice_color"]		>> voice_color
	if(current_version < 34) // Update races
		var/species_name
		S["species"] >> species_name
		testing("Save version < 34, updating [species_name].")
		if(species_name)
			var/newtype = GLOB.species_list[species_name]
			if(!newtype)
				switch(species_name)
					if("Sissean")
						testing("Updating to Zardman.")
						species_name = "Zardman"
					if("Vulpkian")
						testing("Your character is now a Venardine.")
						species_name = "Venardine"
		_load_species(S, species_name)
	if(current_version < 36)
		var/species_name
		S["species"] >> species_name
		testing("Save version < 36, updating [species_name].")
		if(species_name)
			var/newtype = GLOB.species_list[species_name]
			if(!newtype)
				switch(species_name)
					if("Zardman")
						testing("Zardman back to Sissean.")
						species_name = "Sissean"
		_load_species(S, species_name)
	if(current_version < 37)
		var/species_name
		S["species"] >> species_name
		testing("Save version < 37, updating [species_name].")
		if(species_name)
			var/newtype = GLOB.species_list[species_name]
			if(!newtype)
				switch(species_name)
					if("Verminvolk")
						testing("Verminvolk  to Critterkin.")
						species_name = "Critterkin"
		_load_species(S, species_name)
/datum/preferences/proc/load_path(ckey,filename="preferences.sav")
	if(!ckey)
		return
	path = "data/player_saves/[copytext(ckey,1,2)]/[ckey]/[filename]"

/datum/preferences/proc/load_preferences()
	if(!path)
		return FALSE
	if(!fexists(path))
		return FALSE

	var/savefile/S = new /savefile(path)
	if(!S)
		return FALSE
	S.cd = "/"

	var/needs_update = savefile_needs_update(S)
	if(needs_update == -2)		//fatal, can't load any data
		return FALSE

	//general preferences
	load_character_sheet_feature_state(S)
	var/list/saved_sections
	S["sheet_sections"] >> saved_sections
	for(var/section in open_categories)
		open_categories[section] = islist(saved_sections) && (saved_sections[section] == TRUE)
	S["content_toggles_intro"] >> content_toggles_intro
	S["vice_onboarding"] >> vice_onboarding
	if(vice_onboarding != "pending" && vice_onboarding != "shown")
		vice_onboarding = null
	S["asaycolor"]			>> asaycolor
	S["ooccolor"]			>> ooccolor
	S["lastchangelog"]		>> lastchangelog
	S["UI_style"]			>> UI_style
	S["hud_colorblind_palette"] >> hud_colorblind_palette
	S["hotkeys"]			>> hotkeys
	var/saved_legacy_byond_dialog
	S["legacy_byond_dialog"] >> saved_legacy_byond_dialog
	legacy_byond_dialog = sanitize_integer(saved_legacy_byond_dialog, 0, 1, initial(legacy_byond_dialog))
	S["chat_on_map"]		>> chat_on_map
	S["showrolls"]			>> showrolls
	S["chatheadshot"]		>> chatheadshot
	S["max_chat_length"]	>> max_chat_length
	var/saved_max_chat_lines
	S["max_chat_lines"] >> saved_max_chat_lines
	max_chat_lines = sanitize_integer(saved_max_chat_lines, 1, CHAT_MESSAGE_MAX_LINES, initial(max_chat_lines))
	S["see_chat_non_mob"] 	>> see_chat_non_mob
	S["tgui_fancy"]			>> tgui_fancy
	S["tgui_lock"]			>> tgui_lock
	S["tgui_theme"]			>> tgui_theme
	S["parchment_skin"]		>> parchment_skin
	S["buttons_locked"]		>> buttons_locked
	S["windowflash"]		>> windowflashing
	S["be_special"] 		>> be_special
	S["disabled_divine_event_gods"] >> disabled_divine_event_gods
	S["triumphs"]			>> triumphs
	S["musicvol"]			>> musicvol
	S["adminmusicvol"]		>> adminmusicvol
	S["streamedmusicvol"]	>> streamedmusicvol
	S["combatmusicvol"]		>> combatmusicvol
	S["lobbymusicvol"]		>> lobbymusicvol
	S["ambiencevol"]		>> ambiencevol
	S["pointambiencevol"]	>> pointambiencevol
	S["pointambience_independent"] >> pointambience_independent
	S["point_ambience_toggles"] >> point_ambience_toggles
	S["overallvol"]		>> overallvol
	S["instrumentvol"]	>> instrumentvol
	S["anonymize"]			>> anonymize
	S["ghost_protection"]	>> ghost_protection
	S["masked_examine"]		>> masked_examine
	S["top_examine"]		>> top_examine
	S["always_show_sapling_badge"] >> always_show_sapling_badge
	S["show_mouseover_role"] >> show_mouseover_role
	S["nsfw_examine_always"]>> nsfw_examine_always
	load_gallery_toggles(S)
	S["wildshape_name"]		>> wildshape_name
	S["mute_animal_emotes"]	>> mute_anthro_noises
	S["autoconsume"]		>> autoconsume
	S["autowoodcut"]		>> autowoodcut
	S["autopicking"]		>> autopicking
	S["no_examine_blocks"]	>> no_examine_blocks
	S["no_autopunctuate"]	>> no_autopunctuate
	S["no_language_fonts"]	>> no_language_fonts
	S["no_accent_fonts"]	>> no_accent_fonts
	no_accent_fonts = sanitize_integer(no_accent_fonts, FALSE, TRUE, initial(no_accent_fonts))
	S["no_language_icon"]	>> no_language_icon
	S["hide_unavailable_emotes"] >> hide_unavailable_emotes
	S["prevent_combat_self_hits"] >> prevent_combat_self_hits
	S["hide_tongue_noise_warnings"] >> hide_tongue_noise_warnings
	S["crt"]				>> crt
	S["grain"]				>> grain
	// Older saves without a grain setting displayed no overlay.
	grain = sanitize_integer(grain, FALSE, TRUE, FALSE)
	S["enable_new_stat_panel"] >> enable_new_stat_panel
	enable_new_stat_panel = sanitize_integer(enable_new_stat_panel, 0, 1, initial(enable_new_stat_panel))
	S["standardize_own_sprite"] >> standardize_own_sprite
	standardize_own_sprite = sanitize_integer(standardize_own_sprite, 0, 1, initial(standardize_own_sprite))
	S["sexable"]			>> sexable
	S["erp_visuals"]		>> erp_visuals
	S["chastenable"]		>> chastenable
	S["chastity_hardmode"]	>> chastity_hardmode
	if("quiet_chastity" in S.dir)
		S["quiet_chastity"] >> quiet_chastity
	else // Preserve the saved setting from the earlier test branch.
		S["private_chastity"] >> quiet_chastity
	S["extreme_erp"]		>> extreme_erp
	// Keep the original key as the saved content preference.
	S["accept_oviposition"] >> oviposition_content
	if("accept_egg_implantation" in S.dir)
		S["accept_egg_implantation"] >> accept_egg_implantation
	else
		// Preserve implantation consent for players who opted in before the split.
		accept_egg_implantation = !!oviposition_content
	set_oviposition_content(oviposition_content)
	S["maneater_encounters"] >> maneater_encounters
	S["edging"]				>> edging
	S["free_use_default"]	>> free_use_default
	S["sensitive_brands"] 	>> sensitive_brands
	S["facial_brands"] 		>> facial_brands
	S["pubes"]				>> pubes
	S["pits"]				>> pits
	S["descriptor_color"]	>> descriptor_color
	S["cursed_collarable"] 	>> cursed_collarable
	S["milkable"]			>> milkable
	S["transform_druggable"] >> transform_druggable
	transform_druggable = sanitize_integer(transform_druggable, 0, 1, FALSE)
	S["body_transform_druggable"]	>> body_transform_druggable
	body_transform_druggable = sanitize_integer(body_transform_druggable, 0, 1, FALSE)
	S["stat_drainable"] >> stat_drainable
	stat_drainable = sanitize_integer(stat_drainable, 0, 1, FALSE)
	S["stat_drain_max_loss"] >> stat_drain_max_loss
	stat_drain_max_loss = sanitize_integer(stat_drain_max_loss, STAT_DRAIN_MIN_LOSS, STAT_DRAIN_MAX_LOSS, STAT_DRAIN_DEFAULT_LOSS)
	S["gnoll_drain_type"] >> gnoll_drain_type
	if(gnoll_drain_type != GNOLL_DRAIN_STAT)
		gnoll_drain_type = GNOLL_DRAIN_ENERGY
	S["manticore_tail_messages"]	>> manticore_tail_messages
	S["rosewall_detection"] >> rosewall_detection
	rosewall_detection = sanitize_integer(rosewall_detection, 0, 1, FALSE)
	S["hypnosis_content"] >> hypnosis_content
	hypnosis_content = sanitize_integer(hypnosis_content, 0, 1, FALSE)
	S["venomous_bites"] >> venomous_bites
	venomous_bites = sanitize_integer(venomous_bites, 0, 1, FALSE)
	S["cumflation_content"] >> cumflation_content
	cumflation_content = sanitize_integer(cumflation_content, 0, 1, FALSE)
	S["aural_interactions"] >> aural_interactions
	aural_interactions = sanitize_integer(aural_interactions, 0, 1, FALSE)
	S["shake"]				>> shake
	S["no_redflash"] 		>> no_redflash
	S["mastervol"]			>> mastervol
	S["lastclass"]			>> lastclass
	S["runmode"]			>> runmode
	S["compliance_notifs"]  >> compliance_notifs
	S["skillcap_notifs"]	>> skillcap_notifs
	S["disabled_guidance"] >> disabled_guidance
	disabled_guidance = sanitize_integer(disabled_guidance, 0, DISABLE_GUIDANCE_ALL, initial(disabled_guidance))


	S["default_slot"]		>> default_slot
	S["chat_toggles"]		>> chat_toggles
	S["toggles"]			>> toggles
	S["floating_text_toggles"]>> floating_text_toggles
	S["admin_chat_toggles"]	>> admin_chat_toggles
	S["ghost_form"]			>> ghost_form
	S["ghost_orbit"]		>> ghost_orbit
	S["ghost_accs"]			>> ghost_accs
	S["ghost_others"]		>> ghost_others
	S["admin_ghost_icon"]	>> admin_ghost_icon
	S["admin_ghost_name"]	>> admin_ghost_name
	S["ignoring"]			>> ignoring
	S["ghost_hud"]			>> ghost_hud
	S["inquisitive_ghost"]	>> inquisitive_ghost
	S["uses_glasses_colour"]>> uses_glasses_colour
	S["clientfps"]			>> clientfps
	load_emote_favourites(S)
	S["parallax"]			>> parallax
	S["ambientocclusion"]	>> ambientocclusion
	S["auto_fit_viewport"]	>> auto_fit_viewport
	S["widescreenpref"]	    >> widescreenpref
	S["menuoptions"]		>> menuoptions
	S["enable_tips"]		>> enable_tips
	S["tip_delay"]			>> tip_delay
	S["pda_style"]			>> pda_style
	S["pda_color"]			>> pda_color

	// Patreon-dependent settings
	S["patreon_say_color"]			>> patreon_say_color
	S["patreon_say_color_enabled"]	>> patreon_say_color_enabled

	// Custom hotkeys
	S["key_bindings"]		>> key_bindings

	//try to fix any outdated data if necessary
	if(needs_update >= 0)
		update_preferences(needs_update, S)		//needs_update = savefile_version if we need an update (positive integer)

	//Sanitize
	asaycolor		= sanitize_ooccolor(sanitize_hexcolor(asaycolor, 6, 1, initial(asaycolor)))
	ooccolor		= sanitize_ooccolor(sanitize_hexcolor(ooccolor, 6, 1, initial(ooccolor)))
	lastchangelog	= sanitize_text(lastchangelog, initial(lastchangelog))
	UI_style		= sanitize_inlist(UI_style, GLOB.available_ui_styles, GLOB.available_ui_styles[1])
	if(!is_hud_colorblind_palette(hud_colorblind_palette))
		hud_colorblind_palette = initial(hud_colorblind_palette)
	hotkeys			= sanitize_integer(hotkeys, 0, 1, initial(hotkeys))
	chat_on_map		= sanitize_integer(chat_on_map, 0, 1, initial(chat_on_map))
	showrolls		= sanitize_integer(showrolls, 0, 1, initial(showrolls))
	chatheadshot	= sanitize_integer(chatheadshot, 0, 1, initial(chatheadshot))
	show_mouseover_role = sanitize_integer(show_mouseover_role, 0, 1, initial(show_mouseover_role))
	chastity_hardmode = sanitize_integer(chastity_hardmode, CHASTITY_HARDMODE_DISABLED, CHASTITY_HARDMODE_ENABLED, initial(chastity_hardmode))
	quiet_chastity = sanitize_integer(quiet_chastity, 0, 1, initial(quiet_chastity)) && chastenable
	max_chat_length = sanitize_integer(max_chat_length, 1, CHAT_MESSAGE_MAX_LENGTH, initial(max_chat_length))
	see_chat_non_mob	= sanitize_integer(see_chat_non_mob, 0, 1, initial(see_chat_non_mob))
	tgui_fancy		= sanitize_integer(tgui_fancy, 0, 1, initial(tgui_fancy))
	tgui_lock		= sanitize_integer(tgui_lock, 0, 1, initial(tgui_lock))
	tgui_theme		= sanitize_text(tgui_theme, initial(tgui_theme))
	parchment_skin	= sanitize_parchment_skin(parchment_skin)
	buttons_locked	= sanitize_integer(buttons_locked, 0, 1, initial(buttons_locked))
	windowflashing	= sanitize_integer(windowflashing, 0, 1, initial(windowflashing))
	default_slot	= sanitize_integer(default_slot, 1, max_save_slots, initial(default_slot))
	toggles			= sanitize_integer(toggles, 0, INFINITY, initial(toggles))
	floating_text_toggles = sanitize_integer(floating_text_toggles, 0, INFINITY, initial(floating_text_toggles))
	admin_chat_toggles = sanitize_integer(admin_chat_toggles, 0, INFINITY, initial(admin_chat_toggles))
	chat_toggles = sanitize_integer(chat_toggles, 0, INFINITY, initial(chat_toggles))
	clientfps		= sanitize_integer(clientfps, 0, 1000, 0)
	parallax		= sanitize_integer(parallax, PARALLAX_INSANE, PARALLAX_DISABLE, null)
	ambientocclusion	= sanitize_integer(ambientocclusion, 0, 1, initial(ambientocclusion))
	auto_fit_viewport	= sanitize_integer(auto_fit_viewport, 0, 1, initial(auto_fit_viewport))
	widescreenpref  = sanitize_integer(widescreenpref, 0, 1, initial(widescreenpref))
	ghost_form		= sanitize_inlist(ghost_form, GLOB.ghost_forms, initial(ghost_form))
	ghost_orbit 	= sanitize_inlist(ghost_orbit, GLOB.ghost_orbits, initial(ghost_orbit))
	ghost_accs		= sanitize_inlist(ghost_accs, GLOB.ghost_accs_options, GHOST_ACCS_DEFAULT_OPTION)
	ghost_others	= sanitize_inlist(ghost_others, GLOB.ghost_others_options, GHOST_OTHERS_DEFAULT_OPTION)
	if(admin_ghost_icon && !isicon(admin_ghost_icon))
		admin_ghost_icon = null
	if(admin_ghost_name && !istext(admin_ghost_name))
		admin_ghost_name = null
	menuoptions		= SANITIZE_LIST(menuoptions)
	be_special		= SANITIZE_LIST(be_special)
	disabled_divine_event_gods = SANITIZE_LIST(disabled_divine_event_gods) & divine_event_god_types()
	pda_style		= sanitize_inlist(pda_style, GLOB.pda_styles, initial(pda_style))
	pda_color		= sanitize_hexcolor(pda_color, 6, 1, initial(pda_color))
	key_bindings 	= sanitize_islist(key_bindings, list())
	musicvol = sanitize_integer(musicvol, 0, 100, initial(musicvol))
	// Initialize the new admin slider from the saved shared music level to preserve the listener's
	// volume
	if(!isnum(adminmusicvol))
		adminmusicvol = musicvol
	adminmusicvol = sanitize_integer(adminmusicvol, 0, 100, initial(adminmusicvol))
	streamedmusicvol = sanitize_integer(streamedmusicvol, 0, 100, initial(streamedmusicvol))
	if(!isnum(combatmusicvol))
		combatmusicvol = musicvol
	combatmusicvol = sanitize_integer(combatmusicvol, 0, 100, initial(combatmusicvol))
	lobbymusicvol = sanitize_integer(lobbymusicvol, 0, 100, initial(lobbymusicvol))
	ambiencevol = sanitize_integer(ambiencevol, 0, 100, initial(ambiencevol))
	pointambiencevol = sanitize_integer(pointambiencevol, 0, 100, initial(pointambiencevol))
	pointambience_independent = sanitize_integer(pointambience_independent, 0, 1, initial(pointambience_independent))
	point_ambience_toggles = sanitize_integer(point_ambience_toggles, 0, SOUND_DISABLE_POINT_AMBIENCE | SOUND_DISABLE_TORCH_AMBIENCE, initial(point_ambience_toggles))
	overallvol = sanitize_integer(overallvol, 0, 100, initial(overallvol))
	instrumentvol = sanitize_integer(instrumentvol, 0, 100, initial(instrumentvol))
	mastervol = sanitize_integer(mastervol, 0, 100, initial(mastervol))
	hide_unavailable_emotes = sanitize_integer(hide_unavailable_emotes, 0, 1, initial(hide_unavailable_emotes))
	prevent_combat_self_hits = sanitize_integer(prevent_combat_self_hits, 0, 1, initial(prevent_combat_self_hits))

	//ROGUETOWN
	parallax = PARALLAX_INSANE

	if(!seen_character_sheet_features["content_toggles"] && has_customized_content_toggles())
		seen_character_sheet_features["content_toggles"] = TRUE
	verify_keybindings_valid()
	// Undo can reload account preferences on an already connected client.
	if(parent?.prefs == src)
		parent.tgui_say?.bind_hotkeys(src)
	return TRUE

/datum/preferences/proc/verify_keybindings_valid()
	// Sanitize the actual keybinds to make sure they exist.
	for(var/key in key_bindings)
		if(!islist(key_bindings[key]))
			key_bindings -= key
		var/list/binds = key_bindings[key]
		for(var/bind in binds)
			if(!GLOB.keybindings_by_name[bind])
				binds -= bind
		if(!length(binds))
			key_bindings -= key
	// End

/client/verb/export_savefile()
	set name = "Export Preferences"
	set desc = "Export your preferences to a file."
	set category = "OOC"
	if(!prefs.path)
		return

	if(alert("Are you sure you want to export your preferences? This will create a file on your computer that contains your preferences.", "Export Preferences", "Yes", "No") == "No")
		return

	if(!fexists(prefs.path))
		to_chat(src, span_warning("No savefile, what?!"))
		return

	var/file_name = "[ckey].sav"
	var/exportable_file = file(prefs.path)

	DIRECT_OUTPUT(src, ftp(exportable_file, file_name))

/datum/preferences/proc/save_preferences(save_sheet_sections = FALSE)
	if(!path)
		return FALSE
	var/savefile/S = new /savefile(path)
	if(!S)
		return FALSE
	S.cd = "/"

	parallax = PARALLAX_INSANE

	WRITE_FILE(S["version"] , SAVEFILE_VERSION_MAX)		//updates (or failing that the sanity checks) will ensure data is not invalid at load. Assume up-to-date

	//general preferences
	if(!seen_character_sheet_features["content_toggles"] && has_customized_content_toggles())
		seen_character_sheet_features["content_toggles"] = TRUE
	S.cd = "/feature_discovery"
	WRITE_FILE(S["seen_features"], seen_character_sheet_features)
	WRITE_FILE(S["digitigrade_big_legs_eligible"], digitigrade_big_legs_notice_eligible)
	WRITE_FILE(S["revenant_customization_eligible"], revenant_customization_eligible)
	S.cd = "/"
	// Only the character sheet Save button commits layout changes.
	if(save_sheet_sections)
		WRITE_FILE(S["sheet_sections"], open_categories)
	WRITE_FILE(S["content_toggles_intro"], content_toggles_intro)
	WRITE_FILE(S["vice_onboarding"], vice_onboarding)
	WRITE_FILE(S["asaycolor"], asaycolor)
	WRITE_FILE(S["triumphs"], triumphs)
	WRITE_FILE(S["musicvol"], musicvol)
	WRITE_FILE(S["adminmusicvol"], adminmusicvol)
	WRITE_FILE(S["streamedmusicvol"], streamedmusicvol)
	WRITE_FILE(S["combatmusicvol"], combatmusicvol)
	WRITE_FILE(S["lobbymusicvol"], lobbymusicvol)
	WRITE_FILE(S["ambiencevol"], ambiencevol)
	WRITE_FILE(S["pointambiencevol"], pointambiencevol)
	WRITE_FILE(S["pointambience_independent"], pointambience_independent)
	WRITE_FILE(S["point_ambience_toggles"], point_ambience_toggles)
	WRITE_FILE(S["overallvol"], overallvol)
	WRITE_FILE(S["instrumentvol"], instrumentvol)
	WRITE_FILE(S["anonymize"], anonymize)
	WRITE_FILE(S["masked_examine"], masked_examine)
	WRITE_FILE(S["top_examine"], top_examine)
	WRITE_FILE(S["always_show_sapling_badge"], always_show_sapling_badge)
	WRITE_FILE(S["show_mouseover_role"], show_mouseover_role)
	WRITE_FILE(S["nsfw_examine_always"], nsfw_examine_always)
	save_gallery_toggles(S)
	WRITE_FILE(S["wildshape_name"], wildshape_name)
	WRITE_FILE(S["mute_animal_emotes"], mute_anthro_noises)
	WRITE_FILE(S["autoconsume"], autoconsume)
	WRITE_FILE(S["autowoodcut"], autowoodcut)
	WRITE_FILE(S["autopicking"], autopicking)
	WRITE_FILE(S["no_examine_blocks"], no_examine_blocks)
	WRITE_FILE(S["no_autopunctuate"], no_autopunctuate)
	WRITE_FILE(S["no_language_fonts"], no_language_fonts)
	WRITE_FILE(S["no_accent_fonts"], no_accent_fonts)
	WRITE_FILE(S["no_language_icon"], no_language_icon)
	WRITE_FILE(S["hide_unavailable_emotes"], hide_unavailable_emotes)
	WRITE_FILE(S["prevent_combat_self_hits"], prevent_combat_self_hits)
	WRITE_FILE(S["hide_tongue_noise_warnings"], hide_tongue_noise_warnings)
	WRITE_FILE(S["crt"], crt)
	WRITE_FILE(S["grain"], grain)
	WRITE_FILE(S["enable_new_stat_panel"], enable_new_stat_panel)
	WRITE_FILE(S["standardize_own_sprite"], standardize_own_sprite)
	WRITE_FILE(S["sexable"], sexable)
	WRITE_FILE(S["erp_visuals"], erp_visuals)
	WRITE_FILE(S["chastenable"], chastenable)
	WRITE_FILE(S["chastity_hardmode"], chastity_hardmode)
	WRITE_FILE(S["quiet_chastity"], quiet_chastity)
	WRITE_FILE(S["extreme_erp"], extreme_erp)
	WRITE_FILE(S["accept_oviposition"], oviposition_content)
	WRITE_FILE(S["accept_egg_implantation"], accept_egg_implantation)
	WRITE_FILE(S["maneater_encounters"], maneater_encounters)
	WRITE_FILE(S["edging"], edging)
	WRITE_FILE(S["free_use_default"], free_use_default)
	WRITE_FILE(S["sensitive_brands"], sensitive_brands)
	WRITE_FILE(S["facial_brands"], facial_brands)
	WRITE_FILE(S["pubes"], pubes)
	WRITE_FILE(S["pits"], pits)
	WRITE_FILE(S["descriptor_color"], descriptor_color)
	WRITE_FILE(S["cursed_collarable"], cursed_collarable)
	WRITE_FILE(S["milkable"], milkable)
	WRITE_FILE(S["transform_druggable"], transform_druggable)
	WRITE_FILE(S["body_transform_druggable"], body_transform_druggable)
	WRITE_FILE(S["stat_drainable"], stat_drainable)
	WRITE_FILE(S["stat_drain_max_loss"], stat_drain_max_loss)
	WRITE_FILE(S["gnoll_drain_type"], gnoll_drain_type)
	WRITE_FILE(S["manticore_tail_messages"], manticore_tail_messages)
	WRITE_FILE(S["rosewall_detection"], rosewall_detection)
	WRITE_FILE(S["hypnosis_content"], hypnosis_content)
	WRITE_FILE(S["venomous_bites"], venomous_bites)
	WRITE_FILE(S["cumflation_content"], cumflation_content)
	WRITE_FILE(S["aural_interactions"], aural_interactions)
	WRITE_FILE(S["shake"], shake)
	WRITE_FILE(S["no_redflash"], no_redflash)
	WRITE_FILE(S["lastclass"], lastclass)
	WRITE_FILE(S["mastervol"], mastervol)
	WRITE_FILE(S["ooccolor"], ooccolor)
	WRITE_FILE(S["lastchangelog"], lastchangelog)
	WRITE_FILE(S["UI_style"], UI_style)
	WRITE_FILE(S["hud_colorblind_palette"], hud_colorblind_palette)
	WRITE_FILE(S["hotkeys"], hotkeys)
	WRITE_FILE(S["legacy_byond_dialog"], legacy_byond_dialog)
	WRITE_FILE(S["chat_on_map"], chat_on_map)
	WRITE_FILE(S["showrolls"], showrolls)
	WRITE_FILE(S["chatheadshot"] , chatheadshot)
	WRITE_FILE(S["max_chat_length"], max_chat_length)
	WRITE_FILE(S["max_chat_lines"], max_chat_lines)
	WRITE_FILE(S["see_chat_non_mob"], see_chat_non_mob)
	WRITE_FILE(S["tgui_fancy"], tgui_fancy)
	WRITE_FILE(S["tgui_lock"], tgui_lock)
	WRITE_FILE(S["tgui_theme"], tgui_theme)
	WRITE_FILE(S["parchment_skin"], parchment_skin)
	WRITE_FILE(S["buttons_locked"], buttons_locked)
	WRITE_FILE(S["windowflash"], windowflashing)
	WRITE_FILE(S["be_special"], be_special)
	WRITE_FILE(S["disabled_divine_event_gods"], disabled_divine_event_gods)
	WRITE_FILE(S["default_slot"], default_slot)
	WRITE_FILE(S["toggles"], toggles)
	WRITE_FILE(S["chat_toggles"], chat_toggles)
	WRITE_FILE(S["floating_text_toggles"], floating_text_toggles)
	WRITE_FILE(S["admin_chat_toggles"], admin_chat_toggles)
	WRITE_FILE(S["ghost_protection"], ghost_protection)
	WRITE_FILE(S["ghost_form"], ghost_form)
	WRITE_FILE(S["ghost_orbit"], ghost_orbit)
	WRITE_FILE(S["ghost_accs"], ghost_accs)
	WRITE_FILE(S["ghost_others"], ghost_others)
	WRITE_FILE(S["admin_ghost_icon"], admin_ghost_icon)
	WRITE_FILE(S["admin_ghost_name"], admin_ghost_name)
	WRITE_FILE(S["ignoring"], ignoring)
	WRITE_FILE(S["ghost_hud"], ghost_hud)
	WRITE_FILE(S["inquisitive_ghost"], inquisitive_ghost)
	WRITE_FILE(S["uses_glasses_colour"], uses_glasses_colour)
	WRITE_FILE(S["clientfps"], clientfps)
	save_emote_favourites(S)
	WRITE_FILE(S["parallax"], parallax)
	WRITE_FILE(S["ambientocclusion"], ambientocclusion)
	WRITE_FILE(S["auto_fit_viewport"], auto_fit_viewport)
	WRITE_FILE(S["widescreenpref"], widescreenpref)
	WRITE_FILE(S["menuoptions"], menuoptions)
	WRITE_FILE(S["enable_tips"], enable_tips)
	WRITE_FILE(S["tip_delay"], tip_delay)
	WRITE_FILE(S["pda_style"], pda_style)
	WRITE_FILE(S["pda_color"], pda_color)
	WRITE_FILE(S["key_bindings"], key_bindings)
	WRITE_FILE(S["runmode"], runmode)
	WRITE_FILE(S["patreon_say_color"], patreon_say_color)
	WRITE_FILE(S["patreon_say_color_enabled"], patreon_say_color_enabled)
	WRITE_FILE(S["compliance_notifs"], compliance_notifs)
	WRITE_FILE(S["skillcap_notifs"], skillcap_notifs)
	WRITE_FILE(S["disabled_guidance"], disabled_guidance)

	return TRUE


/datum/preferences/proc/_load_species(S, species_name = null)
	testing("begin _load_species()")
	if(!species_name)
		S["species"] >> species_name

	if(species_name)
		var/newtype = GLOB.species_list[species_name]
		if(newtype)
			pref_species = new newtype
			if(!spec_check())
				testing("spec_check() failed on type [newtype] and name [species_name], defaulting to [default_species::name].")
				pref_species = new default_species
			else
				testing("spec_check() succeeded on type [newtype] and name [species_name].")
		else
			testing("GLOB.species_list failed on name [species_name], defaulting to [default_species::name].")
			pref_species = new default_species
	else
		pref_species = new default_species
	if(pref_species.custom_selection)
		S["race_bonus"] >> race_bonus

/datum/preferences/proc/_load_flaw(S)
	var/charflaw_type
	S["charflaw"]			>> charflaw_type
	if(charflaw_type && ispath(charflaw_type))
		charflaw = new charflaw_type()
	else
		charflaw = pick(GLOB.character_flaws)
		charflaw = GLOB.character_flaws[charflaw]
		charflaw = new charflaw()

	// Load new vice system
	var/vice1_type, vice2_type, vice3_type, vice4_type, vice5_type, vice6_type
	S["vice1"] >> vice1_type
	S["vice2"] >> vice2_type
	S["vice3"] >> vice3_type
	S["vice4"] >> vice4_type
	S["vice5"] >> vice5_type
	S["vice6"] >> vice6_type

	// Vice1 is required - use charflaw as fallback for old characters, only randomize if both are missing
	if(vice1_type && ispath(vice1_type))
		vice1 = new vice1_type()
	else if(charflaw_type && ispath(charflaw_type))
		// Old character without vice1 saved - use their charflaw
		vice1 = new charflaw_type()
	else
		// Truly new/corrupted save - pick random
		var/random_vice = pick(GLOB.character_flaws)
		var/random_vice_path = GLOB.character_flaws[random_vice]
		vice1 = new random_vice_path()

	// Other vices are optional
	vice2 = (vice2_type && ispath(vice2_type)) ? new vice2_type() : null
	vice3 = (vice3_type && ispath(vice3_type)) ? new vice3_type() : null
	vice4 = (vice4_type && ispath(vice4_type)) ? new vice4_type() : null
	vice5 = (vice5_type && ispath(vice5_type)) ? new vice5_type() : null
	vice6 = (vice6_type && ispath(vice6_type)) ? new vice6_type() : null
	fix_duplicate_vices()
	S["redolent_type"] >> redolent_type
	S["redolent_scent"] >> redolent_scent
	var/redolent_scent_text_version
	S["redolent_scent_text_version"] >> redolent_scent_text_version
	S["sleep_talk_phrase"] >> sleep_talk_phrase
	sleep_talk_phrase = sanitize_sleep_talk_phrase(sleep_talk_phrase)
	S["hypnotic_gaze_text"] >> hypnotic_gaze_text
	S["hypnotic_gaze_style"] >> hypnotic_gaze_style
	var/hypnotic_gaze_text_version
	S["hypnotic_gaze_text_version"] >> hypnotic_gaze_text_version
	if(hypnotic_gaze_text_version != 1 && istext(hypnotic_gaze_text))
		hypnotic_gaze_text = html_decode(hypnotic_gaze_text)
	hypnotic_gaze_text = sanitize_hypnotic_gaze_text(hypnotic_gaze_text)
	hypnotic_gaze_style = sanitize_hypnotic_gaze_style(hypnotic_gaze_style)
	S["hypnotic_presence_text"] >> hypnotic_presence_text
	S["hypnotic_presence_style"] >> hypnotic_presence_style
	var/saved_milk_size
	S["milk_production_size"] >> saved_milk_size
	milk_production_size = sanitize_milk_production_size(saved_milk_size)
	var/saved_bite_venom
	S["bite_venom_choice"] >> saved_bite_venom
	bite_venom_choice = sanitize_bite_venom_choice(saved_bite_venom)
	var/saved_milk_choice
	S["breast_milk_choice"] >> saved_milk_choice
	breast_milk_choice = sanitize_breast_milk_choice(saved_milk_choice)
	hypnotic_presence_text = sanitize_hypnotic_presence_text(hypnotic_presence_text)
	hypnotic_presence_style = sanitize_hypnotic_gaze_style(hypnotic_presence_style)
	if(isnull(redolent_type)) // legacy savefile key from when this was named malodorous
		S["malodorous_type"] >> redolent_type
		S["malodorous_scent"] >> redolent_scent
		redolent_scent_text_version = null
	redolent_scent = load_redolent_scent_text(redolent_scent, redolent_scent_text_version)
	if(redolent_type == "Positive")
		redolent_type = "Pleasant"
	if(!(redolent_type in list("Gross", "Neutral", "Pleasant")))
		redolent_type = "Neutral"

/datum/preferences/proc/_load_culinary_preferences(S)
	var/list/loaded_culinary_preferences
	S["culinary_preferences"] >> loaded_culinary_preferences
	if(loaded_culinary_preferences)
		culinary_preferences = loaded_culinary_preferences
		validate_culinary_preferences()
	else
		reset_culinary_preferences()

/datum/preferences/proc/_load_statpack(S)
	var/statpack_type
	S["statpack"] >> statpack_type
	if (statpack_type && ispath(statpack_type))
		statpack = new statpack_type()
	else
		statpack = new /datum/statpack/wildcard/fated()

/datum/preferences/proc/_load_virtue(S)
	var/virtue_type
	var/virtuetwo_type
	var/background_type
	S["virtue"] >> virtue_type
	S["virtuetwo"] >> virtuetwo_type
	S["virtue_background"] >> background_type

	// Only instantiate if valid type path exists, otherwise use none
	if (virtue_type && ispath(virtue_type))
		virtue = new virtue_type()
	else
		virtue = new /datum/virtue/none

	if(virtuetwo_type && ispath(virtuetwo_type))
		virtuetwo = new virtuetwo_type()
	else
		virtuetwo = new /datum/virtue/none

	// Backgrounds live in their own slot (see modular_azurepeak/virtues/background.dm). Guarded with
	// ispath() against the background subtype so an old save that still points at one of the retired
	// virtue types can't land a non-background datum in this slot.
	if(background_type && ispath(background_type, /datum/virtue/background))
		virtue_background = new background_type
	else
		virtue_background = new /datum/virtue/background/none

	//Retired stubs (retired.dm) resolve and display, but grant nothing - tell the player so the
	//"(Retired)" label on their virtue button doesn't sit there silently forever.
	if(parent)
		if(virtue.retired)
			to_chat(parent, span_boldwarning("This character's Virtue '[virtue.name]' has been retired and no longer grants anything - pick a replacement in character setup. Its old role may now be available as a Background."))
		if(virtuetwo.retired)
			to_chat(parent, span_boldwarning("This character's Second Virtue '[virtuetwo.name]' has been retired and no longer grants anything - pick a replacement in character setup."))
		if(virtue_background.retired)
			to_chat(parent, span_boldwarning("This character's Background '[virtue_background.name]' has been retired and no longer grants anything - pick a replacement in character setup."))

/datum/quirk/deliciousmilk
	parent_type = /datum

/datum/preferences/proc/add_saved_quirk(quirk_type)
	if(quirk_type == /datum/quirk/deliciousmilk)
		quirk_type = /datum/quirk/milk_variety
		breast_milk_choice = "Rich Milk"
	if(ispath(quirk_type, /datum/quirk))
		quirks += new quirk_type()

/datum/preferences/proc/_load_quirks(S)
	virgin_attraction = list("Any")
	assassin_mark_type = ASSASSIN_MARK_DEATH
	S["assassin_mark_type"] >> assassin_mark_type
	assassin_mark_type = sanitize_assassin_mark_type(assassin_mark_type)
	gnoll_tracking_unwarned = FALSE
	werewolf_tracking_unwarned = FALSE
	S["gnoll_tracking_unwarned"] >> gnoll_tracking_unwarned
	S["werewolf_tracking_unwarned"] >> werewolf_tracking_unwarned
	gnoll_tracking_unwarned = gnoll_tracking_unwarned == TRUE
	werewolf_tracking_unwarned = werewolf_tracking_unwarned == TRUE
	S["virgin_attraction"] >> virgin_attraction
	virgin_attraction = sanitize_virgin_attraction(virgin_attraction)
	var/list/quirk_types
	S["quirks"] >> quirk_types

	quirks = list()
	if(!islist(quirk_types))
		return
	for(var/quirk_type in quirk_types)
		add_saved_quirk(quirk_type)
	normalize_selected_quirks()

/datum/preferences/proc/_load_loadout_slots(savefile/S)
	for(var/slot in 1 to LOADOUT_SLOT_COUNT)
		// Slot 1 keeps its original unsuffixed save key.
		var/item_key = slot == 1 ? "loadout" : "loadout[slot]"
		var/item_type = null
		S[item_key] >> item_type
		vars[item_key] = ispath(item_type, /datum/loadout_item) ? new item_type() : null
		for(var/field in list("hex", "name", "desc"))
			var/field_key = "loadout_[slot]_[field]"
			var/saved_value = null
			S[field_key] >> saved_value
			vars[field_key] = saved_value

	var/list/loaded_markdown_fields
	var/list/loaded_detail_colors
	S["loadout_detail_colors"] >> loaded_detail_colors
	loadout_detail_colors = normalize_loadout_detail_colors(loaded_detail_colors)
	S["loadout_markdown_fields"] >> loaded_markdown_fields
	loadout_markdown_fields = normalize_loadout_markdown_fields(loaded_markdown_fields)

/datum/preferences/proc/_save_loadout_slots(savefile/S)
	for(var/slot in 1 to LOADOUT_SLOT_COUNT)
		var/item_key = slot == 1 ? "loadout" : "loadout[slot]"
		WRITE_FILE(S[item_key], preferences_typepath_or_null(vars[item_key]))
		for(var/field in list("hex", "name", "desc"))
			var/field_key = "loadout_[slot]_[field]"
			WRITE_FILE(S[field_key], vars[field_key])

	WRITE_FILE(S["loadout_markdown_fields"], normalize_loadout_markdown_fields(loadout_markdown_fields))
	WRITE_FILE(S["loadout_detail_colors"], loadout_detail_colors)

/datum/preferences/proc/_load_loadout_presets(S)
	var/preset1_json
	var/preset2_json
	var/preset3_json
	S["loadout_preset_1"] >> preset1_json
	S["loadout_preset_2"] >> preset2_json
	S["loadout_preset_3"] >> preset3_json

	// Load and validate preset 1
	if(preset1_json)
		var/decoded = json_decode(preset1_json)
		if(decoded && istype(decoded, /list))
			loadout_preset_1 = decoded
		else
			loadout_preset_1 = null
	else
		loadout_preset_1 = null

	// Load and validate preset 2
	if(preset2_json)
		var/decoded = json_decode(preset2_json)
		if(decoded && istype(decoded, /list))
			loadout_preset_2 = decoded
		else
			loadout_preset_2 = null
	else
		loadout_preset_2 = null

	// Load and validate preset 3
	if(preset3_json)
		var/decoded = json_decode(preset3_json)
		if(decoded && istype(decoded, /list))
			loadout_preset_3 = decoded
		else
			loadout_preset_3 = null
	else
		loadout_preset_3 = null

/datum/preferences/proc/_save_loadout_presets(S)
	// Save loadout presets as JSON
	if(loadout_preset_1)
		WRITE_FILE(S["loadout_preset_1"], json_encode(loadout_preset_1))
	else
		WRITE_FILE(S["loadout_preset_1"], null)

	if(loadout_preset_2)
		WRITE_FILE(S["loadout_preset_2"], json_encode(loadout_preset_2))
	else
		WRITE_FILE(S["loadout_preset_2"], null)

	if(loadout_preset_3)
		WRITE_FILE(S["loadout_preset_3"], json_encode(loadout_preset_3))
	else
		WRITE_FILE(S["loadout_preset_3"], null)


/datum/preferences/proc/_load_height(S)
	var/preview_height
	S["body_height"] >> preview_height
	if (preview_height)
		preview_height = new preview_height()

/datum/preferences/proc/_load_combat_music(S)
	var/combat_music_type
	S["combat_music"] >> combat_music_type
	if (GLOB.cmode_tracks_by_type[combat_music_type])
		combat_music = GLOB.cmode_tracks_by_type[combat_music_type]
	else
		combat_music = GLOB.cmode_tracks_by_type[default_cmusic_type]

/datum/preferences/proc/_load_barks(S)
	S["bark_id"] >> bark_id
	S["bark_speed"] >> bark_speed
	S["bark_pitch"] >> bark_pitch
	S["bark_variance"] >> bark_variance
	S["hear_barks"] >> hear_barks

	if(!(bark_id in GLOB.bark_list))
		bark_id = pick(GLOB.bark_random_list)
	var/datum/bark/B = GLOB.bark_list[bark_id]
	bark_speed = round(clamp(bark_speed, initial(B.minspeed), initial(B.maxspeed)), 1)
	bark_pitch = clamp(bark_pitch, initial(B.minpitch), initial(B.maxpitch))
	bark_variance = clamp(bark_variance, initial(B.minvariance), initial(B.maxvariance))

	var/list/saved_second_voice_bark
	S["second_voice_bark"] >> saved_second_voice_bark
	second_voice_bark = sanitize_second_voice_bark(saved_second_voice_bark)

/datum/preferences/proc/_load_appearence(S)
	S["real_name"]			>> real_name
	S["gender"]				>> gender
	S["domhand"]			>> domhand
//	S["alignment"]			>> alignment
	S["age"]				>> age
	S["hair_color"]			>> hair_color
	S["facial_hair_color"]	>> facial_hair_color
	S["eye_color"]			>> eye_color
	S["gender_choice"] 		>> gender_choice
	S["random_match"]		>> random_match
	S["random_match_on"]	>> random_match_on
	S["take_house_name"]	>> take_house_name
	S["species_filter"]		>> species_filter
	S["species_blacklist"]	>> species_blacklist
	S["extra_language"]		>> extra_language
	S["origin"]				>> origin
	S["selected_title"]		>> selected_title
	S["extra_language_1"]	>> extra_language_1
	S["extra_language_2"]	>> extra_language_2
	var/list/saved_languages
	S["intellectual_languages"] >> saved_languages
	intellectual_languages = sanitize_intellectual_languages(saved_languages)
	S["voice_color"]		>> voice_color
	S["voice_pitch"]		>> voice_pitch
	if (!voice_pitch)
		voice_pitch = 1
	S["skin_tone"]			>> skin_tone
	S["mutant_skin"]		>> mutant_skin
	S["hairstyle_name"]		>> hairstyle
	S["facial_style_name"]	>> facial_hairstyle
	S["accessory"]			>> accessory
	S["detail"]				>> detail
	S["backpack"]			>> backpack
	S["jumpsuit_style"]		>> jumpsuit_style
	S["uplink_loc"]			>> uplink_spawn_loc
	S["randomise"]			>> randomise
	S["feature_mcolor"]		>> features["mcolor"]
	S["feature_mcolor2"]	>> features["mcolor2"]
	S["feature_mcolor3"]	>> features["mcolor3"]
	S["feature_ethcolor"]	>> features["ethcolor"]
	S["pronouns"]			>> pronouns
	S["voice_type"]			>> voice_type
	S["voice_pack"]			>> voice_pack
	S["nickname"]			>> nickname
	S["highlight_color"]	>> highlight_color
	S["taur_type"]			>> taur_type
	S["taur_color"]			>> taur_color
	S["taur_markings"]		>> taur_markings
	S["taur_tertiary"]		>> taur_tertiary


/// Temporary preferences loaded solely to refresh a live form from an inactive slot.
/datum/preferences/form_refresh_snapshot/Destroy()
	QDEL_LIST_ASSOC_VAL(form_customizations)
	QDEL_NULL(familiar_prefs)
	QDEL_NULL(gnoll_prefs)
	QDEL_NULL(migrant)
	parent = null
	return ..()

/// Read another slot for a live form without moving the account's selected slot or writing its save.
/datum/preferences/proc/preferences_for_form_slot(slot)
	RETURN_TYPE(/datum/preferences)
	if(!slot || slot == default_slot)
		return src
	if(!path || !fexists(path) || slot < 1 || slot > max_save_slots || slot != round(slot))
		return null

	var/savefile/source = new(path)
	var/slot_directory = "character[slot]"
	if(!(slot_directory in source.dir))
		return null
	var/savefile/snapshot = new
	snapshot.ImportText("/[slot_directory]", source.ExportText("/[slot_directory]"))
	var/datum/preferences/form_refresh_snapshot/slot_prefs = new
	slot_prefs.max_save_slots = max_save_slots
	if(!slot_prefs.load_character(slot, snapshot))
		qdel(slot_prefs)
		return null
	slot_prefs.parent = parent
	return slot_prefs

/datum/preferences/proc/load_character(slot, savefile/S)
	second_voice_bark = null
	begin_gallery_load()
	antagonist_secrets = null
	antagonist_secret_edit_revision++
	QDEL_LIST_ASSOC_VAL(form_customizations)
	bounty_preset_slot_revision++
	automatic_egg_laying_default = initial(automatic_egg_laying_default)
	// Invalidate queued portraits even if the player switches away and back.
	credits_revision++
	if(!S)
		if(!path || !fexists(path))
			return FALSE
		S = new /savefile(path)
		if(!S)
			return FALSE
	S.cd = "/"
	if(!slot)
		slot = default_slot
	slot = sanitize_integer(slot, 1, max_save_slots, initial(default_slot))
	if(slot != default_slot)
		customization_history = list()
		default_slot = slot
		WRITE_FILE(S["default_slot"] , slot)

	S.cd = "/character[slot]"
	bounty_presets = list()
	var/needs_update = savefile_needs_update(S)
	if(needs_update == -2)		//fatal, can't load any data
		for(var/datum/quirk/werewolf_hunted/mark in quirks)
			quirks -= mark
		werewolf_tracking_unwarned = FALSE
		bite_venom_choice = initial(bite_venom_choice)
		intellectual_languages = list()
		QDEL_NULL(gnoll_prefs)
		gnoll_prefs = new(src)
		return FALSE

	//Species
	_load_species(S)

	// Frame conflicts depend on whether the second virtue is active.
	_load_statpack(S)
	_load_virtue(S)
	var/saved_natural_armor_name
	S["natural_armor_name"] >> saved_natural_armor_name
	natural_armor_name = sanitize_natural_armor_text(saved_natural_armor_name)
	var/saved_natural_armor_desc
	S["natural_armor_desc"] >> saved_natural_armor_desc
	natural_armor_desc = sanitize_natural_armor_text(saved_natural_armor_desc)
	_load_quirks(S)
	_load_flaw(S)
	var/saved_bounty_presets
	S["bounty_presets"] >> saved_bounty_presets
	bounty_presets = sanitize_character_bounty_presets(saved_bounty_presets)

	_load_culinary_preferences(S)

	load_form_customizations(S)

	_load_loadout_slots(S)
	_load_loadout_presets(S)

	_load_combat_music(S)
	_load_barks(S)

	// These are stored under the "feature_*" keys (see save_character + _load_appearence).
	if(!S["feature_mcolor"] || S["feature_mcolor"] == "#000")
		WRITE_FILE(S["feature_mcolor"]	, "#FFF")
	if(!S["feature_mcolor2"] || S["feature_mcolor2"] == "#000")
		WRITE_FILE(S["feature_mcolor2"]	, "#FFF")
	if(!S["feature_mcolor3"] || S["feature_mcolor3"] == "#000")
		WRITE_FILE(S["feature_mcolor3"]	, "#FFF")

	if(!S["feature_ethcolor"] || S["feature_ethcolor"] == "#000")
		WRITE_FILE(S["feature_ethcolor"], "9c3030")

	//Character
	_load_appearence(S)
	_load_height(S)

	// External pref datums have their save/load moved to local procs, to avoid constant reference access

	if(istype(familiar_prefs))
		if(!familiar_prefs.load_familiar_prefs(S))
			to_chat(parent, span_warning("Couldn't load familiar prefs!"))
	else
		to_chat(parent, span_warning("Couldn't load familiar prefs!"))

	var/gnoll_gallery_loaded = FALSE
	if(istype(gnoll_prefs))
		if(!gnoll_prefs.load_gnoll_prefs(S))
			to_chat(parent, span_warning("Couldn't load gnoll prefs!"))
		else
			gnoll_gallery_loaded = TRUE
	else
		to_chat(parent, span_warning("Couldn't load gnoll prefs!"))

	var/patron_typepath
	S["selected_patron"] >> patron_typepath
	if(patron_typepath)
		selected_patron = GLOB.patronlist[patron_typepath]
		if(!selected_patron) //failsafe
			selected_patron = GLOB.patronlist[default_patron]
		if(selected_patron.disabled_patron) //double failsafe
			selected_patron = GLOB.patronlist[default_patron]
	else
		// No patron saved, set default
		selected_patron = GLOB.patronlist[default_patron]

	S["polytheist_patron"] >> patron_typepath
	if(patron_typepath)
		polytheist_patron = GLOB.patronlist[patron_typepath] // Could be null, nobody forced to be polytheist
	else
		polytheist_patron = "NONE"

	//Custom names
	for(var/custom_name_id in GLOB.preferences_custom_names)
		var/savefile_slot_name = custom_name_id + "_name" //TODO remove this
		S[savefile_slot_name] >> custom_names[custom_name_id]

	S["preferred_ai_core_display"] >> preferred_ai_core_display
	S["prefered_security_department"] >> prefered_security_department

	//Jobs
	S["joblessrole"] >> joblessrole
	//Load prefs
	S["job_preferences"] >> job_preferences

	//Quirks
	S["all_quirks"] >> all_quirks

	S["dnr"] >> dnr_pref

	S["update_mutant_colors"]			>> update_mutant_colors
	update_mutant_colors = sanitize_integer(update_mutant_colors, FALSE, TRUE, initial(update_mutant_colors))

	load_gallery_images(S, src, "")
	var/saved_headshot_frame_chat
	S["headshot_frame_chat"] >> saved_headshot_frame_chat
	headshot_frame_chat = sanitize_integer(saved_headshot_frame_chat, FALSE, TRUE, initial(headshot_frame_chat))

	S["flavortext"]			>> flavortext
	S["ooc_notes"]			>> ooc_notes
	roleplay_ad = null // Old savefiles and empty slots must not inherit another slot's ad.
	S["roleplay_ad"] >> roleplay_ad
	if(!istext(roleplay_ad))
		roleplay_ad = null
	else
		roleplay_ad = copytext_char(roleplay_ad, 1, MAX_MESSAGE_LEN + 1)
	roleplay_ad_tags = read_roleplay_tags(S, "roleplay_ad_tags", roleplay_ad)
	S["ooc_extra"]			>> ooc_extra
	S["rumour"]				>> rumour
	S["noble_gossip"]		>> noble_gossip
	var/list/saved_secrets
	S["antagonist_secrets"] >> saved_secrets
	if(islist(saved_secrets))
		for(var/audience in GLOB.antagonist_secret_roles)
			var/secret_text = saved_secrets[audience]
			if(istext(secret_text) && length(trim(secret_text)))
				LAZYSET(antagonist_secrets, audience, copytext_char(secret_text, 1, MAX_ANTAGONIST_SECRET_LENGTH + 1))
	S["song_artist"]		>> song_artist
	S["song_title"]			>> song_title
	S["nsfwflavortext"]	>> nsfwflavortext
	S["automatic_egg_laying_default"] >> automatic_egg_laying_default
	automatic_egg_laying_default = sanitize_integer(automatic_egg_laying_default, FALSE, TRUE, initial(automatic_egg_laying_default))
	S["erpprefs"]			>> erpprefs

	S["char_accent"]		>> char_accent
	if (!char_accent)
		char_accent = "No accent"
	S["char_mannerism"]			>> char_mannerism
	if (!char_mannerism)
		char_mannerism = "No mannerism"

	S["pronouns"] >> pronouns
	S["voice_type"] >> voice_type
	S["voice_pack"] >> voice_pack
	features["body_center_offset"] = FALSE
	S["body_center_offset"] >> features["body_center_offset"]
	features["body_center_offset"] = sanitize_integer(features["body_center_offset"], 0, 4, 0)
	S["body_size"] >> features["body_size"]
	if (!features["body_size"])
		features["body_size"] = BODY_SIZE_NORMAL
	//try to fix any outdated data if necessary
	if(needs_update >= 0)
		update_character(needs_update, S)		//needs_update == savefile_version if we need an update (positive integer)

	//Sanitize

	real_name = reject_bad_name(real_name)
	gender = sanitize_gender(gender)
	if(!real_name)
		real_name = random_unique_name(gender)

	for(var/custom_name_id in GLOB.preferences_custom_names)
		var/namedata = GLOB.preferences_custom_names[custom_name_id]
		custom_names[custom_name_id] = reject_bad_name(custom_names[custom_name_id],namedata["allow_numbers"])
		if(!custom_names[custom_name_id])
			custom_names[custom_name_id] = get_default_name(custom_name_id)

	if(!features["mcolor"] || features["mcolor"] == "#000")
		features["mcolor"] = pick("FFFFFF","7F7F7F", "7FFF7F", "7F7FFF", "FF7F7F", "7FFFFF", "FF7FFF", "FFFF7F")
	if(!features["mcolor2"] || features["mcolor2"] == "#000")
		features["mcolor2"] = pick("FFFFFF","7F7F7F", "7FFF7F", "7F7FFF", "FF7F7F", "7FFFFF", "FF7FFF", "FFFF7F")
	if(!features["mcolor3"] || features["mcolor3"] == "#000")
		features["mcolor3"] = pick("FFFFFF","7F7F7F", "7FFF7F", "7F7FFF", "FF7F7F", "7FFFFF", "FF7FFF", "FFFF7F")

	if(!features["ethcolor"] || features["ethcolor"] == "#000")
		features["ethcolor"] = GLOB.color_list_ethereal[pick(GLOB.color_list_ethereal)]

	randomise = SANITIZE_LIST(randomise)

	age				= sanitize_inlist(age, pref_species.possible_ages)
	eye_color		= sanitize_hexcolor(eye_color, 3, 0)
	gender_choice 	= gender_choice
	random_match 	= SANITIZE_LIST(random_match)
	if(isnull(species_blacklist))
		species_blacklist = TRUE
	species_filter 	= SANITIZE_LIST(species_filter)
	extra_language  = string_to_typepath(extra_language) || "None"
	selected_title  = selected_title
	// Imported saves may include a # on colors stored as bare hex here.
	voice_color = format_hex_color(voice_color, FALSE)
	highlight_color = format_hex_color(highlight_color, FALSE)
	voice_pitch		= voice_pitch
	skin_tone		= skin_tone
	backpack		= sanitize_inlist(backpack, GLOB.backpacklist, initial(backpack))
	jumpsuit_style	= sanitize_inlist(jumpsuit_style, GLOB.jumpsuitlist, initial(jumpsuit_style))
	uplink_spawn_loc = sanitize_inlist(uplink_spawn_loc, GLOB.uplink_spawn_loc_list, initial(uplink_spawn_loc))
	pronouns = sanitize_text(pronouns, THEY_THEM)
	voice_type = sanitize_text(voice_type, VOICE_TYPE_MASC)
	features["mcolor"]	= sanitize_hexcolor(features["mcolor"], 6, 0)
	features["mcolor2"]	= sanitize_hexcolor(features["mcolor2"], 6, 0)
	features["mcolor3"]	= sanitize_hexcolor(features["mcolor3"], 6, 0)
	features["ethcolor"]	= copytext(features["ethcolor"],1,7)
	features["feature_lizard_legs"]	= sanitize_inlist(features["legs"], GLOB.legs_list, "Normal Legs")
	var/list/valid_taur_types = pref_species.get_taur_list()
	if(!(taur_type in valid_taur_types))
		taur_type = null
	taur_color = sanitize_hexcolor(taur_color, 6, 0)
	taur_markings = sanitize_hexcolor(taur_markings, 6, 0)
	taur_tertiary = sanitize_hexcolor(taur_tertiary, 6, 0)

	S["body_markings"] >> body_markings
	body_markings = SANITIZE_LIST(body_markings)
	validate_body_markings()

	S["descriptor_entries"] >> descriptor_entries
	descriptor_entries = SANITIZE_LIST(descriptor_entries)
	S["custom_descriptors"] >> custom_descriptors
	custom_descriptors = SANITIZE_LIST(custom_descriptors)
	validate_descriptors()

	var/list/valid_skin_tones = pref_species.get_skin_list()
	var/list/valid_skin_colors = list()
	for(var/skin_tone in pref_species.get_skin_list())
		valid_skin_colors += valid_skin_tones[skin_tone]
	skin_tone = sanitize_inlist(skin_tone, valid_skin_colors, valid_skin_colors[1])
	mutant_skin = pref_species.mutant_skin_option && sanitize_integer(mutant_skin, FALSE, TRUE, FALSE)

	joblessrole	= sanitize_integer(joblessrole, 1, 3, initial(joblessrole))
	//Validate job prefs
	for(var/j in job_preferences)
		if(job_preferences[j] != JP_LOW && job_preferences[j] != JP_MEDIUM && job_preferences[j] != JP_HIGH)
			job_preferences -= j

	all_quirks = SANITIZE_LIST(all_quirks)

	S["customizer_entries"] >> customizer_entries
	sanitize_customizer_entries()

	// Validation creates missing entries, so record what the slot actually saved first.
	var/legacy_wing_accessory
	if(needs_update > 0 && needs_update < 39 && islist(customizer_entries))
		if(!get_customizer_entry_for_customizer_type(/datum/customizer/organ/neck_feature/anthro))
			for(var/datum/customizer_entry/entry in customizer_entries)
				if(ispath(entry.customizer_type, /datum/customizer/organ/wings) && !entry.disabled)
					legacy_wing_accessory = entry.accessory_type
					break

	if(needs_update > 0 && needs_update < 38)
	// Here's the plan, we save the old type and the old color, then re-apply them after validation. Should be seamless
		var/old_accessory_type
		var/old_selected_color
		testing("Save version < 37, updating wings.")
		var/list/wing_types = subtypesof(/datum/sprite_accessory/wings)
		for(var/datum/customizer_entry/old_entry as anything in customizer_entries)
			if(!(old_entry.accessory_type in wing_types))
				continue
			old_accessory_type = old_entry.accessory_type
			old_selected_color = old_entry.accessory_colors
			validate_customizer_entries() // Here we do validation which rebuilds the customizers
			var/datum/customizer_entry/organ/wings/new_wing_entry = locate(/datum/customizer_entry/organ/wings) in customizer_entries
			if(!istype(new_wing_entry))
				continue
			new_wing_entry.wings_color = old_selected_color
			new_wing_entry.accessory_type = old_accessory_type

	validate_customizer_entries()
	if(legacy_wing_accessory)
		migrate_legacy_wing_fluff(legacy_wing_accessory)
	finish_gallery_load(gnoll_gallery_loaded)

	return TRUE

/datum/preferences/proc/migrate_legacy_wing_fluff(legacy_wing_accessory)
	var/fluff_sprite
	switch(legacy_wing_accessory)
		if(/datum/sprite_accessory/wings/wide/harpywingsalt1, /datum/sprite_accessory/wings/wide/harpywingsalt2)
			fluff_sprite = /datum/sprite_accessory/neck_feature/mammal_fluff/fluff
		if(/datum/sprite_accessory/wings/wide/harpywingsalt1_top, /datum/sprite_accessory/wings/wide/harpywingsalt2_top)
			fluff_sprite = /datum/sprite_accessory/neck_feature/mammal_fluff/fluff_front
		else
			return

	var/datum/customizer_entry/fluff = get_customizer_entry_for_customizer_type(/datum/customizer/organ/neck_feature/anthro)
	var/datum/customizer_entry/organ/wings/wings = locate(/datum/customizer_entry/organ/wings) in customizer_entries
	if(!fluff || !wings || wings.disabled || wings.accessory_type != legacy_wing_accessory)
		return

	fluff.customizer_choice_type = /datum/customizer_choice/organ/neck_feature/anthro_fluff
	fluff.accessory_type = fluff_sprite
	fluff.accessory_colors = wings.wings_color
	fluff.disabled = FALSE

/// Persist the preset without writing unsaved character customization.
/datum/preferences/proc/save_bounty_presets(list/presets, slot)
	if(!path || !fexists(path) || slot != default_slot || slot < 1 || slot > max_save_slots)
		return FALSE
	var/savefile/S = new /savefile(path)
	if(!S)
		return FALSE
	S.cd = "/character[slot]"
	var/version
	S["version"] >> version
	if(!isnum(version) || version < SAVEFILE_VERSION_MIN)
		return FALSE
	WRITE_FILE(S["bounty_presets"], presets)
	return TRUE

/// Open the active character's existing save without writing pending lobby edits.
/datum/preferences/proc/open_crafting_pins_save(slot)
	if(!path || !fexists(path) || !isnum(slot) || slot < 1 || slot > max_save_slots)
		return null
	var/savefile/save = new(path)
	save.cd = "/character[slot]"
	var/version
	save["version"] >> version
	if(!isnum(version) || version < SAVEFILE_VERSION_MIN)
		return null
	return save

/// Open the slot for a targeted save without writing the ordinary character's preferences.
/datum/preferences/proc/open_character_slot_savefile()
	if(!path)
		return null
	var/savefile/file = new /savefile(path)
	if(file)
		var/slot = sanitize_integer(default_slot, 1, max_save_slots, initial(default_slot))
		file.cd = "/character[slot]"
	return file

/datum/preferences/proc/save_form_customization(datum/preferences/form_customization/form)
	if(form?.account_preferences != src || !form.is_current())
		return FALSE
	var/savefile/file = open_character_slot_savefile()
	if(!file)
		return FALSE
	var/version
	file["version"] >> version
	if(version < SAVEFILE_VERSION_MIN)
		return save_character()
	form.write_form_customization(file)
	return TRUE

/// Persist gnoll appearance and profile edits without writing the ordinary character's preferences.
/datum/preferences/proc/save_gnoll_customization()
	if(!gnoll_prefs)
		return FALSE
	var/savefile/file = open_character_slot_savefile()
	if(!file)
		return FALSE
	var/version
	file["version"] >> version
	if(version < SAVEFILE_VERSION_MIN)
		// A new slot needs a complete character record before it can be loaded.
		return save_character()
	if(!gnoll_prefs.save_gnoll_prefs(file))
		return FALSE
	saved_gnoll_gallery = gnoll_gallery_state()
	gallery_changed()
	return TRUE

/// Persist familiar appearance without writing the ordinary character's preferences.
/datum/preferences/proc/save_familiar_customization()
	if(!familiar_prefs)
		return FALSE
	var/savefile/file = open_character_slot_savefile()
	if(!file)
		return FALSE
	var/version
	file["version"] >> version
	if(version < SAVEFILE_VERSION_MIN)
		return save_character()
	return familiar_prefs.save_familiar_prefs(file)

/datum/preferences/proc/save_character()
	if(!path)
		return FALSE
	var/savefile/S = new /savefile(path)
	if(!S)
		return FALSE
	var/slot = sanitize_integer(default_slot, 1, max_save_slots, initial(default_slot))
	default_slot = slot
	S.cd = "/character[slot]"

	WRITE_FILE(S["version"]			, SAVEFILE_VERSION_MAX)	//load_character will sanitize any bad data, so assume up-to-date.)

	//Character
	WRITE_FILE(S["real_name"]			, real_name)
	WRITE_FILE(S["gender"]				, gender)
	WRITE_FILE(S["domhand"]				, domhand)
//	WRITE_FILE(S["alignment"]			, alignment)
	WRITE_FILE(S["age"]					, age)
	WRITE_FILE(S["hair_color"]			, hair_color)
	WRITE_FILE(S["facial_hair_color"]	, facial_hair_color)
	WRITE_FILE(S["eye_color"]			, eye_color)
	WRITE_FILE(S["extra_language"]		, extra_language)
	WRITE_FILE(S["origin"]				, origin)
	WRITE_FILE(S["selected_title"]		, selected_title)
	WRITE_FILE(S["extra_language_1"]	, extra_language_1)
	WRITE_FILE(S["extra_language_2"]	, extra_language_2)
	WRITE_FILE(S["intellectual_languages"], intellectual_languages)
	WRITE_FILE(S["voice_color"]			, voice_color)
	WRITE_FILE(S["voice_pitch"]			, voice_pitch)
	WRITE_FILE(S["skin_tone"]			, skin_tone)
	WRITE_FILE(S["mutant_skin"]			, mutant_skin)
	WRITE_FILE(S["hairstyle_name"]		, hairstyle)
	WRITE_FILE(S["facial_style_name"]	, facial_hairstyle)
	WRITE_FILE(S["accessory"]			, accessory)
	WRITE_FILE(S["detail"]				, detail)
	WRITE_FILE(S["backpack"]			, backpack)
	WRITE_FILE(S["jumpsuit_style"]		, jumpsuit_style)
	WRITE_FILE(S["uplink_loc"]			, uplink_spawn_loc)
	WRITE_FILE(S["randomise"]			, randomise)
	WRITE_FILE(S["species"]				, pref_species?.name)
	WRITE_FILE(S["charflaw"]				, preferences_typepath_or_null(charflaw))
	WRITE_FILE(S["bounty_presets"], bounty_presets)
	WRITE_FILE(S["gender_choice"], gender_choice)
	WRITE_FILE(S["random_match"], random_match)
	WRITE_FILE(S["random_match_on"], random_match_on)
	WRITE_FILE(S["take_house_name"], take_house_name)
	WRITE_FILE(S["species_filter"], species_filter)
	WRITE_FILE(S["species_blacklist"], species_blacklist)
	// Save new vice system
	WRITE_FILE(S["vice1"], preferences_typepath_or_null(vice1))
	WRITE_FILE(S["vice2"], preferences_typepath_or_null(vice2))
	WRITE_FILE(S["vice3"], preferences_typepath_or_null(vice3))
	WRITE_FILE(S["vice4"], preferences_typepath_or_null(vice4))
	WRITE_FILE(S["vice5"], preferences_typepath_or_null(vice5))
	WRITE_FILE(S["vice6"], preferences_typepath_or_null(vice6))
	WRITE_FILE(S["redolent_type"], redolent_type)
	WRITE_FILE(S["redolent_scent"], redolent_scent)
	WRITE_FILE(S["redolent_scent_text_version"], 1)
	WRITE_FILE(S["sleep_talk_phrase"], sanitize_sleep_talk_phrase(sleep_talk_phrase))
	WRITE_FILE(S["hypnotic_gaze_text"], hypnotic_gaze_text)
	WRITE_FILE(S["hypnotic_gaze_style"], hypnotic_gaze_style)
	WRITE_FILE(S["hypnotic_gaze_text_version"], 1)
	WRITE_FILE(S["hypnotic_presence_text"], hypnotic_presence_text)
	WRITE_FILE(S["hypnotic_presence_style"], hypnotic_presence_style)
	WRITE_FILE(S["milk_production_size"], milk_production_size)
	WRITE_FILE(S["bite_venom_choice"], bite_venom_choice)
	WRITE_FILE(S["breast_milk_choice"], breast_milk_choice)
	WRITE_FILE(S["feature_mcolor"]		, features["mcolor"])
	WRITE_FILE(S["feature_mcolor2"]		, features["mcolor2"])
	WRITE_FILE(S["feature_mcolor3"]		, features["mcolor3"])
	WRITE_FILE(S["feature_ethcolor"]	, features["ethcolor"])
	WRITE_FILE(S["nickname"]			, nickname)
	WRITE_FILE(S["highlight_color"]		, highlight_color)
	WRITE_FILE(S["taur_type"]			, taur_type)
	WRITE_FILE(S["taur_color"]			, taur_color)
	WRITE_FILE(S["taur_markings"]		, taur_markings)
	WRITE_FILE(S["taur_tertiary"]		, taur_tertiary)
	WRITE_FILE(S["culinary_preferences"], culinary_preferences)

	//Custom names
	for(var/custom_name_id in GLOB.preferences_custom_names)
		var/savefile_slot_name = custom_name_id + "_name" //TODO remove this
		WRITE_FILE(S[savefile_slot_name],custom_names[custom_name_id])

	WRITE_FILE(S["preferred_ai_core_display"] ,  preferred_ai_core_display)
	WRITE_FILE(S["prefered_security_department"] , prefered_security_department)

	//Jobs
	WRITE_FILE(S["joblessrole"]		, joblessrole)
	//Write prefs
	WRITE_FILE(S["job_preferences"] , job_preferences)

	//Quirks
	WRITE_FILE(S["all_quirks"]			, all_quirks)

	//Patron
	WRITE_FILE(S["selected_patron"], preferences_typepath_or_null(selected_patron))
	WRITE_FILE(S["polytheist_patron"], preferences_typepath_or_null(polytheist_patron))

	// Organs
	var/list/packed_hair = list()
	for(var/datum/customizer_entry/entry as anything in customizer_entries)
		if(!istype(entry, /datum/customizer_entry/hair))
			continue
		var/datum/customizer_entry/hair/hair_entry = entry
		packed_hair += hair_entry
		hair_pack(hair_entry)
	WRITE_FILE(S["customizer_entries"] , customizer_entries)
	for(var/datum/customizer_entry/hair/hair_entry as anything in packed_hair)
		hair_unpack(hair_entry)
	WRITE_FILE(S["body_markings"] , body_markings)
	WRITE_FILE(S["descriptor_entries"] , descriptor_entries)
	WRITE_FILE(S["custom_descriptors"] , custom_descriptors)

	//Barks
	WRITE_FILE(S["bark_id"]					, bark_id)
	WRITE_FILE(S["bark_speed"]				, bark_speed)
	WRITE_FILE(S["bark_pitch"]				, bark_pitch)
	WRITE_FILE(S["bark_variance"]			, bark_variance)
	WRITE_FILE(S["second_voice_bark"]		, second_voice_bark)
	WRITE_FILE(S["hear_barks"]				, hear_barks)

	WRITE_FILE(S["dnr"] , dnr_pref)
	WRITE_FILE(S["update_mutant_colors"] , update_mutant_colors)
	save_gallery_images(S, src, "")
	WRITE_FILE(S["headshot_frame_chat"], headshot_frame_chat)
	WRITE_FILE(S["flavortext"] , html_decode(flavortext))
	WRITE_FILE(S["ooc_notes"] , html_decode(ooc_notes))
	WRITE_FILE(S["roleplay_ad"] , roleplay_ad)
	WRITE_FILE(S["roleplay_ad_tags"], roleplay_ad_tags)
	WRITE_FILE(S["ooc_extra"] ,	ooc_extra)
	WRITE_FILE(S["rumour"] , html_decode(rumour))
	WRITE_FILE(S["noble_gossip"] , html_decode(noble_gossip))
	WRITE_FILE(S["antagonist_secrets"], antagonist_secrets)
	WRITE_FILE(S["song_artist"] , song_artist)
	WRITE_FILE(S["song_title"] , song_title)
	WRITE_FILE(S["char_accent"] , char_accent)
	WRITE_FILE(S["char_mannerism"] , char_mannerism)
	WRITE_FILE(S["voice_type"] , voice_type)
	WRITE_FILE(S["voice_pack"] , voice_pack)
	WRITE_FILE(S["pronouns"] , pronouns)
	WRITE_FILE(S["statpack"] , preferences_typepath_or_null(statpack))
	// Save virtues with explicit null-safety
	var/virtue_typepath = preferences_typepath_or_null(virtue)
	if(!virtue_typepath)
		virtue_typepath = /datum/virtue/none
	WRITE_FILE(S["virtue"] , virtue_typepath)
	var/virtue2_typepath = preferences_typepath_or_null(virtuetwo)
	if(!virtue2_typepath)
		virtue2_typepath = /datum/virtue/none
	WRITE_FILE(S["virtuetwo"], virtue2_typepath)
	var/background_typepath = preferences_typepath_or_null(virtue_background)
	if(!background_typepath)
		background_typepath = /datum/virtue/background/none
	WRITE_FILE(S["virtue_background"], background_typepath)
	WRITE_FILE(S["natural_armor_name"], natural_armor_name)
	WRITE_FILE(S["natural_armor_desc"], natural_armor_desc)
	WRITE_FILE(S["quirks"], get_quirk_typepaths())
	WRITE_FILE(S["virgin_attraction"], sanitize_virgin_attraction(virgin_attraction))
	WRITE_FILE(S["assassin_mark_type"], sanitize_assassin_mark_type(assassin_mark_type))
	WRITE_FILE(S["gnoll_tracking_unwarned"], (gnoll_tracking_unwarned == TRUE))
	WRITE_FILE(S["werewolf_tracking_unwarned"], (werewolf_tracking_unwarned == TRUE))
	WRITE_FILE(S["race_bonus"], race_bonus)
	WRITE_FILE(S["combat_music"], preferences_typepath_or_null(combat_music))
	WRITE_FILE(S["body_center_offset"], features["body_center_offset"])
	WRITE_FILE(S["body_size"] , features["body_size"])
	WRITE_FILE(S["nsfwflavortext"] , html_decode(nsfwflavortext))
	WRITE_FILE(S["erpprefs"] , html_decode(erpprefs))
	WRITE_FILE(S["automatic_egg_laying_default"], automatic_egg_laying_default)
	_save_loadout_slots(S)
	_save_loadout_presets(S)
	save_form_customizations(S)

	// External pref datums have their save/load moved to local procs, to avoid constant reference access

	var/external_prefs_saved = TRUE
	saved_character_gallery = character_gallery_state()
	if(istype(familiar_prefs))
		if(!familiar_prefs.save_familiar_prefs(S))
			external_prefs_saved = FALSE
			to_chat(parent, span_warning("Couldn't save familiar prefs!"))
	else
		external_prefs_saved = FALSE
		to_chat(parent, span_warning("Couldn't save familiar prefs!"))

	if(istype(gnoll_prefs))
		if(!gnoll_prefs.save_gnoll_prefs(S))
			external_prefs_saved = FALSE
			to_chat(parent, span_warning("Couldn't save gnoll prefs!"))
		else
			saved_gnoll_gallery = gnoll_gallery_state()
	else
		external_prefs_saved = FALSE
		to_chat(parent, span_warning("Couldn't save gnoll prefs!"))

	// save_gallery_images() runs sync_gallery_alternates(), which can drop stale sources, so gallery_fingerprints taken
	// before this save no longer match the values. Dropping them here stops the window showing unsaved changes right
	// after a save, even though saved_character_gallery and saved_gnoll_gallery were just set
	gallery_changed()
	log_headshot_framing("saved")
	return external_prefs_saved


#undef SAVEFILE_VERSION_MAX
#undef SAVEFILE_VERSION_MIN

#ifdef TESTING
//DEBUG
//Some crude tools for testing savefiles
//path is the savefile path
/client/verb/savefile_export(path as text)
	set hidden = TRUE
	var/savefile/S = new /savefile(path)
	S.ExportText("/",file("[path].txt"))
//path is the savefile path
/client/verb/savefile_import(path as text)
	set hidden = TRUE
	var/savefile/S = new /savefile(path)
	S.ImportText("/",file("[path].txt"))

#endif

/datum/preferences/proc/load_emote_favourites(savefile/preferences_file)
	var/list/saved
	preferences_file["emote_favourites"] >> saved
	emote_favourites = list()
	if(!islist(saved))
		return
	for(var/name in saved)
		if(istext(name) && length_char(name) && length_char(name) <= MAX_NAME_LEN)
			emote_favourites |= name
			if(length(emote_favourites) >= 200)
				break

/datum/preferences/proc/save_emote_favourites(savefile/preferences_file)
	WRITE_FILE(preferences_file["emote_favourites"], emote_favourites)
