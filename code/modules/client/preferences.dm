GLOBAL_LIST_EMPTY(preferences_datums)

GLOBAL_LIST_EMPTY(chosen_names)

#define MAX_SONG_TITLE_LENGTH 60

/datum/preferences
	var/displayed_gallery_headshot
	var/tmp/list/open_categories = list("identity" = FALSE, "subcharacters" = FALSE, "body" = FALSE, "flavor" = FALSE)
	var/skip_preview = FALSE
	var/client/parent
	//doohickeys for savefiles
	var/path
	var/default_slot = 1				//Holder so it doesn't default to slot 1, rather the last one used
	var/max_save_slots = 100

	//non-preference stuff
	var/muted = 0
	var/last_ip
	var/last_id

	//game-preferences
	var/lastchangelog = ""				// Hash of the latest changelog opened by this player.
	var/ooccolor = "#c43b23"
	var/asaycolor = "#ff4500"			//This won't change the color for current admins, only incoming ones.
	var/triumphs = 0
	var/enable_tips = TRUE
	var/tip_delay = 500 //tip delay in milliseconds
	// Commend variable on prefs instead of client to prevent reconnect abuse (is persistant on prefs, opposed to not on client)
	var/commendedsomeone = FALSE
	// History tracking for character customization undo
	var/list/customization_history = list()
	// Loadout preset storage - 3 slots for saving/loading character customization
	var/list/loadout_preset_1
	var/list/loadout_preset_2
	var/list/loadout_preset_3
	// Temporary storage for loadout item selection (per-user to prevent race conditions)
	var/list/temp_loadout_selection

	//Antag preferences
	var/list/be_special = list()		//Special role selection
	var/list/disabled_divine_event_gods = list()
	var/tmp/old_be_special = 0			//Bitflag version of be_special, used to update old savefiles and nothing more
										//If it's 0, that's good, if it's anything but 0, the owner of this prefs file's antag choices were,
										//autocorrected this round, not that you'd need to check that.

	var/UI_style = null
	var/hud_colorblind_palette = HUD_COLORBLIND_NONE
	var/buttons_locked = TRUE
	var/hotkeys = TRUE

	var/chat_on_map = TRUE
	var/showrolls = TRUE
	var/max_chat_length = CHAT_MESSAGE_MAX_LENGTH
	var/see_chat_non_mob = TRUE

	// Custom Keybindings
	var/list/key_bindings = list()
	/// Whether closing keybind setup should return to character preferences.
	var/keybinds_return_to_prefs = TRUE

	var/tgui_fancy = TRUE
	var/tgui_lock = TRUE
	var/tgui_theme = "azure_default"
	var/parchment_skin = "leatherbound"
	var/windowflashing = TRUE
	var/toggles = TOGGLES_DEFAULT
	var/floating_text_toggles = TOGGLES_TEXT_DEFAULT
	var/admin_chat_toggles = TOGGLES_DEFAULT_CHAT_ADMIN
	var/db_flags
	var/chat_toggles = TOGGLES_DEFAULT_CHAT
	var/ghost_form = "ghost"
	var/ghost_orbit = GHOST_ORBIT_CIRCLE
	var/ghost_accs = GHOST_ACCS_DEFAULT_OPTION
	var/ghost_others = GHOST_OTHERS_DEFAULT_OPTION
	var/icon/admin_ghost_icon
	/// The name an admin's admin ghost takes instead of the name of the mob they left.
	var/admin_ghost_name
	var/ghost_hud = 1
	var/inquisitive_ghost = 1
	var/allow_midround_antag = 1
	var/pda_style = MONO
	var/pda_color = "#808000"

	var/uses_glasses_colour = 0

	//character preferences
	var/slot_randomized					//keeps track of round-to-round randomization of the character slot, prevents overwriting
	var/real_name						//our character's name
	var/gender = MALE					//gender of character (well duh) (LETHALSTONE EDIT: this no longer references anything but whether the masculine or feminine model is used)
	var/pronouns = HE_HIM				// LETHALSTONE EDIT: character's pronouns (well duh)
	var/voice_pack = "Default"
	var/voice_type = VOICE_TYPE_MASC	// LETHALSTONE EDIT: the type of soundpack the mob should use
	var/datum/statpack/statpack	= new /datum/statpack/wildcard/fated // LETHALSTONE EDIT: the statpack we're giving our char instead of racial bonuses
	var/datum/virtue/virtue = new /datum/virtue/none // LETHALSTONE EDIT: the virtue we get for not picking a statpack
	var/datum/virtue/virtuetwo = new /datum/virtue/none
	var/natural_armor_name = ""
	var/natural_armor_desc = ""
	// Backgrounds: a virtue-like pick (skills + a starting equipment kit) in its own free slot
	// alongside virtue/virtuetwo, so nobody has to burn a virtue on "some skills and a kit".
	// See modular_azurepeak/virtues/background.dm.
	var/datum/virtue/background/virtue_background = new /datum/virtue/background/none
	var/list/quirks = list()
	var/virgin_attraction = list("Any")
	var/assassin_mark_type = ASSASSIN_MARK_DEATH
	var/gnoll_tracking_unwarned = FALSE
	var/werewolf_tracking_unwarned = FALSE
	var/selected_title = "None"
	var/age = AGE_ADULT						//age of character
	var/datum/origin/origin
	var/accessory = "Nothing"
	var/detail = "Nothing"
	var/backpack = DBACKPACK				//backpack type
	var/jumpsuit_style = PREF_SUIT		//suit/skirt
	var/hairstyle = "Bald"				//Hair type
	var/hair_color = "000"				//Hair color
	var/facial_hairstyle = "Shaved"	//Face hair type
	var/facial_hair_color = "000"		//Facial hair color
	var/skin_tone = "caucasian1"		//Skin color
	var/mutant_skin = FALSE			//Use mutant color as skin color instead of skin_tone
	var/eye_color = "000"				//Eye color
	var/extra_language = "None" // Extra language
	var/extra_language_1 = "None" // Additional triumph language slot 1
	var/extra_language_2 = "None" // Additional triumph language slot 2
	var/list/intellectual_languages = list() // Names from intellectual_language_options()
	var/voice_color = "a0a0a0"
	var/voice_pitch = 1
	var/detail_color = "000"
	var/datum/species/pref_species = new /datum/species/human/northern()	//Mutant race
	var/const/datum/species/default_species = /datum/species/human/northern
	var/datum/patron/selected_patron
	var/static/datum/patron/default_patron = /datum/patron/divine/astrata
	// 2nd patron that your character may worship, provides no mechanics benefit other than being able to do/see 2 faith salutes
	var/datum/patron/polytheist_patron
	var/list/features = MANDATORY_FEATURE_LIST
	var/list/randomise = list(RANDOM_UNDERWEAR = TRUE, RANDOM_UNDERWEAR_COLOR = TRUE, RANDOM_UNDERSHIRT = TRUE, RANDOM_SOCKS = TRUE, RANDOM_BACKPACK = TRUE, RANDOM_JUMPSUIT_STYLE = FALSE, RANDOM_SKIN_TONE = TRUE, RANDOM_EYE_COLOR = TRUE)
	var/list/friendlyGenders = list("male" = "masculine", "female" = "feminine")
	var/phobia = "spiders"
	var/shake = TRUE
	var/no_redflash = FALSE
	var/sexable = FALSE
	var/aural_interactions = FALSE
	var/erp_visuals = TRUE
	var/chastenable = FALSE
	var/chastity_hardmode = CHASTITY_HARDMODE_DISABLED
	/// Mute automatic device sounds and notifications without hiding exposed devices.
	var/quiet_chastity = FALSE
	var/extreme_erp = FALSE
	var/oviposition_content = FALSE
	var/accept_egg_implantation = FALSE
	var/maneater_encounters = FALSE
	var/edging = FALSE
	var/free_use_default = FALSE
	var/sensitive_brands = FALSE
	var/facial_brands = FALSE
	var/pubes = FALSE
	var/pits = FALSE
	var/descriptor_color = FALSE
	/// If a cursed collar can be equipped to them at all
	var/cursed_collarable = FALSE
	/// Allow container milking by others and lactation from the two hand-panel breast-rubbing actions.
	var/milkable = FALSE
	// Allows users to have their body changed through reagents.
	var/transform_druggable = FALSE
	// Allows users to have their body type and pronouns changed through reagents.
	var/body_transform_druggable = FALSE
	/// If we are participating in stat draining, requires both parties to have it enabled for it to work
	var/stat_drainable = FALSE
	var/stat_drain_max_loss = STAT_DRAIN_DEFAULT_LOSS
	var/gnoll_drain_type = GNOLL_DRAIN_ENERGY
	/// If manticore tail flavor messages are on by default
	var/manticore_tail_messages = FALSE
	var/rosewall_detection = FALSE
	var/hypnosis_content = FALSE
	var/venomous_bites = FALSE
	var/cumflation_content = FALSE
	var/voting_popup = TRUE
	var/compliance_notifs = TRUE
	var/skillcap_notifs = TRUE
	/// Account-wide opt-outs; unset flags leave guidance enabled.
	var/disabled_guidance = 0
	var/list/species_filter = list()
	var/species_blacklist = TRUE
	var/wildshape_name = TRUE

	var/list/custom_names = list()
	var/preferred_ai_core_display = "Blue"
	var/prefered_security_department = SEC_DEPT_RANDOM

	//Quirk list
	var/list/all_quirks = list()

	//Job preferences 2.0 - indexed by job title , no key or value implies never
	var/list/job_preferences = list()

		// Want randomjob if preferences already filled - Donkie
	var/joblessrole = RETURNTOLOBBY  //defaults to 1 for fewer assistants

	// 0 = character settings, 1 = game preferences
	var/current_tab = 0

// Point-buy system helpers
// Base points available to every character
/datum/preferences/proc/get_base_points()
	return 10

/// Older editors stored HTML-escaped input. Decode one layer only for unversioned data.
/proc/load_redolent_scent_text(scent, text_version)
	if(!istext(scent))
		return ""
	return text_version == 1 ? scent : html_decode(scent)

/datum/preferences/proc/get_default_redolent_scent(scent_type)
	switch(scent_type)
		if("Gross")
			return "rotting meat and sour sweat"
		if("Pleasant")
			return "wildflowers and clean rain"
	return "earth and sweat"

/// The leading text shown on examine before the custom scent, matching redolent_examine_text().
/datum/preferences/proc/redolent_scent_leadin(scent_type)
	return scent_type == "Gross" ? "They reek of" : "They smell of"

// Points gained from additional selected vices (+1 per vice after slot one)
/datum/preferences/proc/get_vice_points()
	var/points = 0
	for(var/i = 1 to customization_vice_slots)
		if(vars["vice[i]"])
			points++
	return points

// Quirk points gained from selected vices. Your first vice doesn't give any at all.
/datum/preferences/proc/get_quirk_points_earned()
	var/points = 0
	for(var/i in (customization_requires_first_vice ? 2 : 1) to customization_vice_slots)
		var/datum/charflaw/vice = vars["vice[i]"]
		if(vice && vice.fits_prosthetic_preferences(src))
			points += vice.point_value
	return points

/datum/preferences/proc/get_quirk_points_spent()
	var/points = 0
	for(var/datum/quirk/Q in quirks)
		if(Q && Q.prosthetics_fit_preferences(src))
			points += Q.get_point_cost(src)
	return points

/datum/preferences/proc/get_quirk_points_remaining()
	return get_quirk_points_earned() - get_quirk_points_spent()

// For when you don't have enough quirk points, you can pay the collateral with triumphs
/datum/preferences/proc/get_triumph_collateral()
	var/remaining = get_quirk_points_remaining()
	if(remaining >= 0)
		return 0
	return -remaining * 2

/datum/preferences/proc/pick_vocal_bark(mob/user, title)
	var/list/bark_options = list()
	for(var/id in GLOB.bark_list)
		var/datum/bark/bark_definition = GLOB.bark_list[id]
		if(initial(bark_definition.ignore))
			continue
		var/list/allowed = initial(bark_definition.ckeys_allowed)
		if(allowed && !(user.client.ckey in allowed))
			continue
		bark_options[initial(bark_definition.name)] = id
	var/choice = input(user, "Choose your desired vocal bark", title) as null|anything in bark_options
	return choice ? bark_options[choice] : null

/datum/preferences/proc/preview_vocal_bark(mob/user, id, speed, pitch, variance)
	if(SSticker.current_state == GAME_STATE_STARTUP)
		to_chat(user, span_warning("Bark previews can't play during initialization!"))
		return
	if(!COOLDOWN_FINISHED(src, bark_previewing) || !parent?.mob)
		return
	var/atom/movable/barkbox = new(get_turf(parent.mob))
	if(!barkbox.set_bark(id))
		qdel(barkbox)
		return
	COOLDOWN_START(src, bark_previewing, 5 SECONDS)
	var/total_delay = 0
	for(var/i in 1 to (round((32 / speed)) + 1))
		addtimer(CALLBACK(barkbox, TYPE_PROC_REF(/atom/movable, bark), list(parent.mob), 7, 70, BARK_DO_VARY(pitch, variance)), total_delay)
		total_delay += rand(DS2TICKS(speed/4), DS2TICKS(speed/4) + DS2TICKS(speed/4)) TICKS
	QDEL_IN(barkbox, total_delay)

/datum/preferences/proc/sanitize_second_voice_bark(list/settings)
	if(!islist(settings) || !istext(settings["id"]))
		return null
	var/datum/bark/bark_definition = GLOB.bark_list[settings["id"]]
	if(!bark_definition)
		return null
	return list(
		"id" = settings["id"],
		"speed" = round(clamp(isnum(settings["speed"]) ? settings["speed"] : bark_speed, initial(bark_definition.minspeed), initial(bark_definition.maxspeed)), 1),
		"pitch" = clamp(isnum(settings["pitch"]) ? settings["pitch"] : bark_pitch, initial(bark_definition.minpitch), initial(bark_definition.maxpitch)),
		"variance" = clamp(isnum(settings["variance"]) ? settings["variance"] : bark_variance, initial(bark_definition.minvariance), initial(bark_definition.maxvariance)),
	)

/datum/preferences/proc/get_quirk_typepaths()
	var/list/types = list()
	for(var/datum/quirk/Q in quirks)
		if(Q)
			types += Q.type
	return types

/datum/preferences/proc/has_quirk(quirk_typepath)
	for(var/datum/quirk/Q in quirks)
		if(Q && Q.type == quirk_typepath)
			return TRUE
	return FALSE

// Points spent on selected loadout items (uses triumph_cost as point cost)
/datum/preferences/proc/get_loadout_points_spent()
	var/spent = 0
	for(var/i = 1 to LOADOUT_SLOT_COUNT)
		var/datum/loadout_item/L = vars[i == 1 ? "loadout" : "loadout[i]"]
		if(L && L.triumph_cost)
			spent += L.triumph_cost
	return spent

// DEPRECATED - Languages now use actual triumph pool, not vice points
// Kept for backwards compatibility but no longer used in calculations
/datum/preferences/proc/get_language_points_spent()
	var/spent = 0
	if(extra_language_1 && extra_language_1 != "None")
		spent += 2
	if(extra_language_2 && extra_language_2 != "None")
		spent += 4
	return spent

// Total points available = base + points from vices
/datum/preferences/proc/get_total_points()
	return get_base_points() + get_vice_points()

// Legacy proc - remaining points after accounting for both loadouts and languages
// NOTE: Languages now use ACTUAL triumphs (player.get_triumphs()), not vice points
// This proc only calculates loadout point usage now
/datum/preferences/proc/get_remaining_points()
	var/total = get_total_points()
	var/spent = get_loadout_points_spent() // Languages no longer count toward this
	return total - spent


/datum/preferences
	var/unlock_content = 0

	var/list/ignoring = list()

	var/clientfps = 100//0 is sync

	var/list/emote_favourites = list()

	var/parallax

	var/ambientocclusion = TRUE
	var/auto_fit_viewport = FALSE
	var/widescreenpref = TRUE

	var/musicvol = 50
	/// Volume of admin-played files on CHANNEL_ADMIN, independent of world music
	var/adminmusicvol = 50
	/// Volume of streamed browser music. Sent to the panel after Master scaling because the browser
	/// stores its own level
	var/streamedmusicvol = 50
	var/combatmusicvol = 50
	var/lobbymusicvol = 50
	var/ambiencevol = 50
	/// Point ambience only, optionally scaled by overallvol and never by mastervol
	var/pointambiencevol = 100
	/// Keeps point ambience on its own slider instead of scaling it by overallvol
	var/pointambience_independent = TRUE
	/// SOUND_DISABLE_POINT_AMBIENCE and SOUND_DISABLE_TORCH_AMBIENCE, inverted so that unset is on
	var/point_ambience_toggles = 0
	/// Instruments, the music box and the wax music device, which play at this in place of Sound Effects
	var/instrumentvol = 50
	/// The Sound Effects slider: everything sent through playsound_local but instruments, which read
	/// instrumentvol. Named mastervol for its savefile key
	var/mastervol = 50
	/// The Master slider, which scales every other one, point ambience only while
	/// pointambience_independent is off. 100 plays each at its own value
	var/overallvol = 100

	var/anonymize = FALSE
	var/masked_examine = FALSE
	var/top_examine = FALSE
	var/always_show_sapling_badge = FALSE
	var/show_mouseover_role = FALSE
	var/nsfw_examine_always = FALSE
	var/gallery_plain = FALSE
	var/gallery_backdrop = TRUE
	var/gallery_card_deal = TRUE
	var/gallery_image_sounds = TRUE
	var/gallery_image_tilt = TRUE
	var/gallery_candle_flicker = TRUE
	var/gallery_easter_eggs = TRUE
	var/gallery_artwork_preview_layout = "popup"
	var/mute_anthro_noises = FALSE
	var/autoconsume = FALSE
	var/autowoodcut = TRUE
	var/autopicking = TRUE
	var/prevent_combat_self_hits = FALSE
	var/runmode = FALSE
	var/no_examine_blocks = FALSE
	var/no_autopunctuate = FALSE
	var/no_language_fonts = FALSE
	var/no_accent_fonts = FALSE
	var/no_language_icon = FALSE
	var/hide_unavailable_emotes = FALSE
	var/hide_tongue_noise_warnings = FALSE
	var/ghost_protection = FALSE
	var/lastclass

	var/uplink_spawn_loc = UPLINK_PDA

	var/list/exp = list()
	var/list/menuoptions

	var/datum/loadout_menu/loadout_menu

	var/datum/migrant_pref/migrant
	var/next_special_trait = null

	var/action_buttons_screen_locs = list()

	var/domhand = 2
	var/nickname = "Please Change Me"
	var/highlight_color = "FF0000"
	var/datum/charflaw/charflaw
	var/list/bounty_presets = list()
	/// Invalidates preset dialogs when switching away from a character slot.
	var/bounty_preset_slot_revision = 0
	// Multiple vice selection (up to 6, slot 1 falls back to No Flaw if cleared)
	var/datum/charflaw/vice1
	var/datum/charflaw/vice2
	var/datum/charflaw/vice3
	var/datum/charflaw/vice4
	var/datum/charflaw/vice5
	var/datum/charflaw/vice6
	var/redolent_type = "Neutral"
	var/redolent_scent = ""
	var/sleep_talk_phrase = ""
	var/hypnotic_gaze_text = "Their eyes are enticing to gaze into."
	var/hypnotic_gaze_style = "Hypnotext"
	var/hypnotic_presence_text = "There is something strangely compelling about their presence."
	var/hypnotic_presence_style = "Hypnotext"
	var/milk_production_size = LARGE_BREASTS_SIZE
	var/bite_venom_choice = "Lamia Venom"
	var/breast_milk_choice = "Regular Milk"

	var/list/random_match = list()
	var/random_match_on = FALSE
	var/take_house_name = FALSE
	var/datum/family_board_menu/family_menu
	var/gender_choice = ANY_GENDER

	var/static/default_cmusic_type = /datum/combat_music/default
	var/datum/combat_music/combat_music
	var/combat_music_helptext_shown = FALSE

	var/crt = FALSE
	var/grain = TRUE
	var/enable_new_stat_panel = TRUE
	var/standardize_own_sprite = FALSE
	var/dnr_pref = FALSE

	var/list/customizer_entries = list()
	var/list/list/body_markings = list()
	var/update_mutant_colors = TRUE

	var/headshot_link
	var/list/gallery_alternates = list()
	var/list/blocked_links = list()
	var/headshot_zoom = HEADSHOT_ZOOM_MIN
	var/headshot_x = HEADSHOT_X_DEFAULT
	var/headshot_y = HEADSHOT_Y_DEFAULT
	var/headshot_framed = FALSE
	var/headshot_frame_chat = FALSE
	var/image_backdrop = GALLERY_BACKDROP_TAVERN
	var/list/card_backgrounds = list()
	var/list/art_view_settings = list()
	var/list/artwork_defaults
	var/chatheadshot = FALSE
	var/ooc_extra
	var/ooc_extra_img
	var/ooc_extra_img_link
	var/ooc_extra_img_size = OOC_EXTRA_SIZE_MAX
	var/song_artist
	var/song_title
	var/list/descriptor_entries = list()
	var/list/custom_descriptors = list()

	var/char_accent = "No accent"
	var/char_mannerism = "No mannerism"

	// Vocal bark prefs
	var/bark_id = "mutedc3"
	var/bark_speed = 4
	var/bark_pitch = 1
	var/bark_variance = 0.2
	var/list/second_voice_bark
	COOLDOWN_DECLARE(bark_previewing)
	COOLDOWN_DECLARE(voice_pack_preview)
	COOLDOWN_DECLARE(descriptor_preview)
	/// Saves and Undo each open the whole savefile, which stalls the server for longer the more slots it holds
	COOLDOWN_DECLARE(savefile_cooldown)
	/// As savefile_cooldown for Change Character, apart from it so a save can be followed straight away by a change
	COOLDOWN_DECLARE(slot_choice_cooldown)
	var/hear_barks = TRUE

	// PATREON
	// Vrell - I fucking hate how inconsistent the variable style is for this shit. underscores? all lowercase? camelcase?
	var/patreon_say_color = "ff7a05"
	var/patreon_say_color_enabled = FALSE
	// END PATREON


	var/datum/loadout_item/loadout
	var/datum/loadout_item/loadout2
	var/datum/loadout_item/loadout3
	var/datum/loadout_item/loadout4
	var/datum/loadout_item/loadout5
	var/datum/loadout_item/loadout6
	var/datum/loadout_item/loadout7
	var/datum/loadout_item/loadout8
	var/datum/loadout_item/loadout9
	var/datum/loadout_item/loadout10
	var/datum/loadout_item/loadout11
	var/datum/loadout_item/loadout12

	var/loadout_1_hex
	var/loadout_2_hex
	var/loadout_3_hex
	var/loadout_4_hex
	var/loadout_5_hex
	var/loadout_6_hex
	var/loadout_7_hex
	var/loadout_8_hex
	var/loadout_9_hex
	var/loadout_10_hex
	var/loadout_11_hex
	var/loadout_12_hex

	// Custom names for loadout items
	var/list/loadout_markdown_fields = list()
	var/list/loadout_detail_colors = list()
	var/loadout_1_name
	var/loadout_2_name
	var/loadout_3_name
	var/loadout_4_name
	var/loadout_5_name
	var/loadout_6_name
	var/loadout_7_name
	var/loadout_8_name
	var/loadout_9_name
	var/loadout_10_name
	var/loadout_11_name
	var/loadout_12_name

	// Custom descriptions for loadout items
	var/loadout_1_desc
	var/loadout_2_desc
	var/loadout_3_desc
	var/loadout_4_desc
	var/loadout_5_desc
	var/loadout_6_desc
	var/loadout_7_desc
	var/loadout_8_desc
	var/loadout_9_desc
	var/loadout_10_desc
	var/loadout_11_desc
	var/loadout_12_desc

	var/flavortext
	var/flavortext_display

	var/ooc_notes
	var/roleplay_ad
	var/roleplay_ad_tags = 0
	/// Account-wide discovery state; separate from each character's saved ad.
	var/list/seen_character_sheet_features = list()
	/// Cached account-wide discovery eligibility, persisted after the first saved-character scan.
	var/digitigrade_big_legs_notice_eligible = null

	/// Tracks first-time Content Toggles discovery independently of the login reminder.
	var/content_toggles_intro
	/// Account-level onboarding. Null means ineligible or finished.
	var/vice_onboarding
	var/tmp/character_sheet_notice_generation = 0
	var/revenant_customization_eligible

	var/rumour

	var/noble_gossip
	var/list/antagonist_secrets
	var/antagonist_secret_edit_revision = 0

	var/nsfwflavortext

	var/nsfw_ooc_extra_img
	var/nsfw_ooc_extra_img_link
	var/nsfw_ooc_extra_img_size = OOC_EXTRA_SIZE_MAX

	var/erpprefs
	var/automatic_egg_laying_default = TRUE

	var/list/img_gallery = list()

	var/list/nsfw_img_gallery = list()

	var/datum/familiar_prefs/familiar_prefs
	var/datum/gnoll_prefs/gnoll_prefs

	var/taur_type = null
	var/taur_color = "ffffff"
	var/taur_markings = "ffffff"
	var/taur_tertiary = "ffffff"

	/// Assoc list of culinary preferences, where the key is the type of the culinary preference, and value is food/drink typepath
	var/list/culinary_preferences = list()

	var/datum/advclass/preview_subclass

	var/preview_erect_state = ERECT_STATE_NONE//toggle pintle floppy, half-chubbed, or full mast on preview dummy.
	/// Session-only zoom for the character sheet; does not change body size.
	var/tmp/preview_enlarged = FALSE

	var/tgui_pref = TRUE

	var/race_bonus

/datum/preferences
	var/customization_title = "Character Customization"
	var/customization_window = "character_custom"
	var/customization_has_virtues = TRUE
	var/customization_traits_only = FALSE
	var/customization_vice_slots = 6
	var/customization_requires_first_vice = TRUE
	var/customization_has_worn_preview = TRUE
	var/customization_allows_empty_statpack = FALSE

/datum/preferences/New(client/C)
	parent = C
	migrant  = new /datum/migrant_pref(src)
	familiar_prefs = new /datum/familiar_prefs(src)
	gnoll_prefs = new /datum/gnoll_prefs(src)

	for(var/custom_name_id in GLOB.preferences_custom_names)
		custom_names[custom_name_id] = get_default_name(custom_name_id)

	UI_style = GLOB.available_ui_styles[1]
	if(istype(C))
		if(!IsGuestKey(C.key))
			load_path(C.ckey)
			unlock_content = C.IsByondMember()
			if(unlock_content)
				max_save_slots = 100
	// Detect a fresh account before loading/migrating can replace a rejected save.
	// An existing file without discovery metadata is still an existing account.
	var/is_new_preferences_account = istype(C) && (!path || !fexists(path))
	var/loaded_preferences_successfully = load_preferences()
	if(is_new_preferences_account && !loaded_preferences_successfully)
		if(path)
			masked_examine = TRUE
			content_toggles_intro = "pending"
			vice_onboarding = "pending"
		acknowledge_current_character_sheet_features()
	if(loaded_preferences_successfully)
		if(load_character())
			if(check_nameban(C.ckey) || (C.blacklisted() == 1))
				real_name = pref_species.random_name(gender,1)
			return
	//Set the race to properly run race setter logic
	set_new_race(pref_species, null)
	if(!charflaw)
		charflaw = pick(GLOB.character_flaws)
		charflaw = GLOB.character_flaws[charflaw]
		charflaw = new charflaw()
	if(!selected_patron)
		selected_patron = GLOB.patronlist[default_patron]
	if(!combat_music)
		combat_music = GLOB.cmode_tracks_by_type[default_cmusic_type]
	key_bindings = deepCopyList(GLOB.hotkey_keybinding_list_by_key) // give them default keybinds and update their movement keys
	C?.update_movement_keys()
	if(!loaded_preferences_successfully)
		save_preferences()
	save_character()		//let's save this new random character so it doesn't keep generating new ones.
	menuoptions = list()
	return

/datum/preferences/proc/get_roguehud_icon()
	return roguehud_icon_for_palette(hud_colorblind_palette)

/datum/preferences/proc/get_rogueheat_icon()
	return rogueheat_icon_for_palette(hud_colorblind_palette)

/datum/preferences/proc/set_hud_colorblind_palette(new_palette)
	if(!is_hud_colorblind_palette(new_palette))
		return FALSE
	hud_colorblind_palette = new_palette
	return TRUE

/datum/preferences/proc/set_new_race(datum/species/new_race, user)
	pref_species = new_race
	fix_duplicate_vices()
	real_name = pref_species.random_name(gender,1)
	ResetJobs()
	if(user)
		var/race_info = pref_species.desc ? pref_species.desc : ""
		// The card legend already names the race; remove its old standalone heading.
		var/static/regex/race_heading = regex("^<b>.*?</b>\\s*</?br>\\s*", "i")
		race_info = race_heading.Replace(race_info, "")
		if(pref_species.expanded_desc)
			race_info += "<br><a href='?src=[REF(user)];view_species_info=[url_encode(pref_species.expanded_desc)]'>Read More</a>"
		if(race_info)
			to_chat(user, fieldset_block("Race: [pref_species.name]", race_info, "racedesc_block"))
		to_chat(user, "<font color='red'>Classes reset.</font>")
	random_character(gender, FALSE, FALSE)
	accessory = "Nothing"

	if((pref_species.forced_taur || pref_species.default_taur) && pref_species.allowed_taur_types.len)
		taur_type = pick(pref_species.allowed_taur_types)
	else
		taur_type = null

	selected_title = "None"

	customizer_entries = list()
	validate_customizer_entries()
	reset_all_customizer_accessory_colors()
	randomize_all_customizer_accessories()
	reset_descriptors()


#define APPEARANCE_CATEGORY_COLUMN "<td valign='top' width='14%'>"
#define MAX_MUTANT_ROWS 4

/datum/preferences/proc/set_oviposition_content(enabled)
	oviposition_content = !!enabled

/datum/preferences/proc/allows_egg_implantation()
	return !!(oviposition_content && accept_egg_implantation)

/datum/preferences/proc/has_customized_content_toggles()
	// Accounts with onboarding track dismissal explicitly. Only infer it for legacy saves.
	if(content_toggles_intro)
		return FALSE
	// Match the account preferences exposed by the toggles menu, ignoring unrelated character choices.
	var/static/list/boolean_settings = list(
		"oviposition_content",
		"accept_egg_implantation",
		"always_show_sapling_badge",
		"maneater_encounters",
		"autoconsume",
		"autopicking",
		"prevent_combat_self_hits",
		"autowoodcut",
		"chastenable",
		"chatheadshot",
		"compliance_notifs",
		"crt",
		"cursed_collarable",
		"descriptor_color",
		"edging",
		"erp_visuals",
		"extreme_erp",
		"facial_brands",
		"free_use_default",
		"grain",
		"standardize_own_sprite",
		"hear_barks",
		"hide_unavailable_emotes",
		"hypnosis_content",
		"venomous_bites",
		"cumflation_content",
		"masked_examine",
		"mute_anthro_noises",
		"no_accent_fonts",
		"no_autopunctuate",
		"no_examine_blocks",
		"no_language_fonts",
		"no_language_icon",
		"no_redflash",
		"nsfw_examine_always",
		"pits",
		"pubes",
		"quiet_chastity",
		"rosewall_detection",
		"sensitive_brands",
		"sexable",
		"aural_interactions",
		"shake",
		"show_mouseover_role",
		"showrolls",
		"skillcap_notifs",
		"top_examine",
		"voting_popup",
		"wildshape_name",
	)
	for(var/setting as anything in boolean_settings)
		if(!!vars[setting] != !!initial(vars[setting]))
			return TRUE
	if(toggles != initial(toggles) || chat_toggles != initial(chat_toggles) || floating_text_toggles != initial(floating_text_toggles))
		return TRUE
	if(hud_colorblind_palette != initial(hud_colorblind_palette) || chastity_hardmode != initial(chastity_hardmode))
		return TRUE
	if(parent && parent.legacycraft != initial(parent.legacycraft))
		return TRUE
	if(parent?.mob && parent.mob.tgui_multiline != initial(parent.mob.tgui_multiline))
		return TRUE
	return FALSE

/// Feature definitions are shared and immutable; per-account state belongs to preferences.
/datum/character_sheet_feature
	var/id
	/// The saved acknowledgement uses this existing entry's revision, not a new flag.
	var/revision = 1
	var/label
	var/explanation
	var/location

/datum/character_sheet_feature/proc/is_eligible(datum/preferences/preferences)
	return TRUE

/datum/character_sheet_feature/content_toggles
	id = "content_toggles"
	label = "Content Toggles"
	explanation = "It contains gameplay, display, sound and content preferences."
	location = "in the character sheet's upper-right corner, below Keybinds"

/datum/character_sheet_feature/content_toggles/is_eligible(datum/preferences/preferences)
	return !preferences.has_customized_content_toggles()

/datum/character_sheet_feature/hypnosis_consent
	id = "hypnosis_consent"
	// Shared NEW reminder for additions to Content Toggles.
	revision = 10
	label = "Content Toggles"

/datum/character_sheet_feature/roleplay_ad
	id = "roleplay_ad"
	revision = 2
	label = "Roleplay Board"
	explanation = "Save an advertisement for this character to post automatically when you spawn."
	location = "in the character sheet's upper-right corner, below Content Toggles"

/datum/character_sheet_feature/lore_primer
	id = "lore_primer"
	label = "Lore Primer"
	revision = 2

/datum/character_sheet_feature/antagonist_secrets
	id = "antagonist_secrets"
	label = "Set Secrets"

/datum/character_sheet_feature/sprite_offset
	id = "sprite_offset"
	label = "Sprite Offset"
	explanation = "Cycle Default, Down, Up, Right and Left to adjust your sprite's pixel alignment."
	location = "beside Sprite Scale in the character sheet's Body section"

/datum/character_sheet_feature/sprite_offset/is_eligible(datum/preferences/preferences)
	return !preferences.features["body_center_offset"]

/datum/character_sheet_feature/digitigrade_big_legs
	id = "digitigrade_big_legs"
	label = "Taur Body Type"
	explanation = "You have a character that can now choose Digitigrade Big Legs or Digitigrade Big Legs, Stanced. Select a compatible character to view the options."
	location = "below Body Type in character setup for compatible races"

/datum/character_sheet_feature/digitigrade_big_legs/is_eligible(datum/preferences/preferences)
	return preferences.has_saved_digitigrade_big_legs_character()

/// Evaluate the account's existing characters once, without loading or changing the active slot.
/datum/preferences/proc/has_saved_digitigrade_big_legs_character()
	if(!isnull(digitigrade_big_legs_notice_eligible))
		return digitigrade_big_legs_notice_eligible
	var/static/list/affected_species = list("Axian", "Drakian", "Harpy", "Sissean", "Lupian", "Fluvian", "Tabaxi", "Venardine", "Aasimar", "Tiefling")
	digitigrade_big_legs_notice_eligible = FALSE
	if(path && fexists(path))
		var/savefile/S = new /savefile(path)
		S.cd = "/"
		var/list/directories = S.dir.Copy()
		for(var/directory in directories)
			if(copytext(directory, 1, 10) != "character" || text2num(copytext(directory, 10)) < 1)
				continue
			S.cd = "/[directory]"
			var/character_name
			var/species_name
			S["real_name"] >> character_name
			S["species"] >> species_name
			if(istext(character_name) && length(trim(character_name)) && istext(species_name) && (species_name in affected_species))
				digitigrade_big_legs_notice_eligible = TRUE
				break
	save_preferences()
	return digitigrade_big_legs_notice_eligible

/datum/character_sheet_feature/revenant_customization
	id = "revenant_customization"
	label = "Revenant Customization"
	explanation = "Revenants now have additional Wild-Kin features. Select your revenant to customize them; taur bodies are in the Body section and additional markings are under Markings."
	location = "under Features -> Change, with a shared reminder on Taur Body Type when available"

/datum/character_sheet_feature/revenant_customization/is_eligible(datum/preferences/preferences)
	return preferences.has_revenant_customization_character()

/// Persist the first eligibility result account-wide, including before the reminder is dismissed.
/datum/preferences/proc/has_revenant_customization_character()
	if(!isnull(revenant_customization_eligible))
		return revenant_customization_eligible
	revenant_customization_eligible = istype(pref_species, /datum/species/dullahan)
	if(!revenant_customization_eligible && parent && ishuman(parent.mob))
		var/mob/living/carbon/human/H = parent.mob
		revenant_customization_eligible = H.dna && istype(H.dna.species, /datum/species/dullahan)
	if(!revenant_customization_eligible && path && fexists(path))
		var/savefile/S = new(path)
		S.cd = "/"
		var/list/slots = S.dir.Copy()
		for(var/slot in slots)
			if(!istext(slot) || findtext(slot, "character") != 1 || text2num(copytext(slot, 10)) <= 0)
				continue
			S.cd = "/[slot]"
			var/saved_species
			S["species"] >> saved_species
			if(saved_species == /datum/species/dullahan::name)
				revenant_customization_eligible = TRUE
				break
	save_preferences()
	return revenant_customization_eligible

/proc/get_character_sheet_features()
	var/static/list/features
	if(isnull(features))
		features = list()
		for(var/feature_type in subtypesof(/datum/character_sheet_feature))
			var/datum/character_sheet_feature/feature = new feature_type()
			if(!istext(feature.id) || !length(feature.id))
				qdel(feature)
				continue
			if(features[feature.id])
				CRASH("Duplicate character-sheet feature ID: [feature.id]")
			features[feature.id] = feature
	return features

/// First-time setup only: snapshot today's registered IDs, not future additions.
/// The constructor's existing save_preferences() call persists this in one write.
/datum/preferences/proc/acknowledge_current_character_sheet_features()
	var/list/features = get_character_sheet_features()
	for(var/feature_id in features)
		if(feature_id == "content_toggles" && content_toggles_intro == "pending")
			continue
		var/datum/character_sheet_feature/feature = features[feature_id]
		seen_character_sheet_features[feature_id] = feature.revision

/datum/preferences/proc/show_login_guidance()
	if(!parent?.eligible_for_onboarding)
		return
	if(!(disabled_guidance & DISABLE_GUIDANCE_INTRO) && character_sheet_feature_is_new("content_toggles"))
		to_chat(parent, span_notice("Open <a href='byond://winset?command=Toggles'><b>Content Toggles</b></a> below Keybinds in the upper-right corner of the character sheet to adjust your gameplay, display, sound, and content/consent preferences. · <a href='?_src_=prefs;preference=dismiss_toggles_intro'>Dismiss</a>"))
	if(should_remind_getting_started())
		to_chat(parent, span_notice("New to the game? The <a href='byond://winset?command=Getting-Started'><b>Getting Started</b></a> guide in the Encyclopedia covers choosing your first role, essential controls, some basic lore, and more! · <a href='?_src_=prefs;preference=dismiss_getting_started'>Dismiss</a>"))

/datum/preferences/proc/should_remind_getting_started()
	return parent?.eligible_for_onboarding && !(disabled_guidance & DISABLE_GUIDANCE_GETTING_STARTED) && !seen_character_sheet_features["getting_started_guide"]

/datum/preferences/proc/dismiss_getting_started()
	if(seen_character_sheet_features["getting_started_guide"])
		return
	seen_character_sheet_features["getting_started_guide"] = TRUE
	save_preferences()

/datum/preferences/proc/show_vice_onboarding(mob/dead/new_player/user)
	if(!vice_onboarding || !istype(user) || !parent || user.client != parent || parent.mob != user || parent.prefs != src)
		return
	if(!parent.eligible_for_onboarding || parent.vice_reminded || (disabled_guidance & DISABLE_GUIDANCE_VICE))
		return
	parent.vice_reminded = TRUE
	to_chat(user, span_notice("Your character hasn't chosen a vice yet. Pick one under Vice Selection in Traits &amp; Virtues. <a href='?_src_=prefs;preference=vices_menu;task=input'><b>Choose a vice</b></a> · <a href='?_src_=prefs;preference=dismiss_vice_onboarding'>Dismiss</a>"))

/datum/preferences/proc/finish_vice_onboarding(mob/user)
	if(!vice_onboarding || !parent || user?.client != parent || parent.mob != user || parent.prefs != src)
		return
	vice_onboarding = null
	save_preferences()
	refresh_character_sheet_if_open(user)

/datum/preferences/proc/character_sheet_feature_is_new(feature_id)
	if(!istext(feature_id))
		return FALSE
	var/list/features = get_character_sheet_features()
	var/datum/character_sheet_feature/feature = features[feature_id]
	if(!istype(feature) || seen_character_sheet_features[feature_id] >= feature.revision)
		return FALSE
	if(!feature.is_eligible(src))
		mark_character_sheet_feature_seen(feature_id)
		return FALSE
	return TRUE

/datum/preferences/proc/content_toggles_are_new()
	return !(disabled_guidance & DISABLE_GUIDANCE_NEW_BADGES) && (character_sheet_feature_is_new("hypnosis_consent") || character_sheet_feature_is_new("content_toggles"))

/datum/preferences/proc/content_toggles_feature_id()
	return character_sheet_feature_is_new("hypnosis_consent") ? "hypnosis_consent" : "content_toggles"

/datum/preferences/proc/roleplay_ad_is_new()
	return !(disabled_guidance & DISABLE_GUIDANCE_NEW_BADGES) && character_sheet_feature_is_new("roleplay_ad")

/datum/preferences/proc/character_sheet_feature_link(feature_id, href, tooltip, label_override, element_id)
	var/list/features = get_character_sheet_features()
	var/datum/character_sheet_feature/feature = features[feature_id]
	if(!istype(feature))
		return ""
	var/is_new = !(disabled_guidance & DISABLE_GUIDANCE_NEW_BADGES) && character_sheet_feature_is_new(feature_id)
	var/badge = is_new ? " <small style='margin-left:6px;border:1px solid currentColor;padding:0 3px;'>NEW</small>" : ""
	var/label = isnull(label_override) ? feature.label : label_override
	var/id_attribute = isnull(element_id) ? "" : " id='[html_encode(element_id)]'"
	return "<a[id_attribute] style='white-space:nowrap;[is_new ? "color:#f1d669;font-weight:bold;" : "font-weight:normal;"]' title='[html_encode(tooltip)]' href='[html_encode(href)]'>[html_encode(label)][badge]</a>"

/datum/preferences/proc/sprite_offset_feature_link()
	return character_sheet_feature_link("sprite_offset", "?_src_=prefs;preference=body_center_offset;task=input", "Cycle Default, Down, Up, Right and Left pixel alignment", "Offset: [sprite_center_mode_name(features["body_center_offset"])]", "body-center-offset")

/// Keep unknown IDs as tombstones: removing and later reintroducing a feature must not restore NEW.
/datum/preferences/proc/load_character_sheet_feature_state(savefile/S)
	var/previous_directory = S.cd
	S.cd = "/"
	var/saved_state
	var/saved_digitigrade_eligibility
	var/saved_revenant_eligibility
	if("feature_discovery" in S.dir)
		S.cd = "/feature_discovery"
		S["seen_features"] >> saved_state
		S["digitigrade_big_legs_eligible"] >> saved_digitigrade_eligibility
		S["revenant_customization_eligible"] >> saved_revenant_eligibility
	S.cd = previous_directory
	digitigrade_big_legs_notice_eligible = isnum(saved_digitigrade_eligibility) && (saved_digitigrade_eligibility == TRUE || saved_digitigrade_eligibility == FALSE) ? saved_digitigrade_eligibility : null
	revenant_customization_eligible = isnum(saved_revenant_eligibility) ? !!saved_revenant_eligibility : null
	seen_character_sheet_features = list()
	if(islist(saved_state))
		for(var/feature_id in saved_state)
			var/seen_revision = saved_state[feature_id]
			// Legacy TRUE is revision 1. Keep higher revisions and retired IDs intact.
			if(istext(feature_id) && isnum(seen_revision) && seen_revision >= 1 && seen_revision == round(seen_revision))
				seen_character_sheet_features[feature_id] = seen_revision

/datum/preferences/proc/dismiss_character_sheet_feature(mob/user, feature)
	if(!parent || user?.client != parent)
		return FALSE
	if(feature == "content_toggles" && character_sheet_feature_is_new("hypnosis_consent"))
		feature = "hypnosis_consent"
	if(!mark_character_sheet_feature_seen(feature))
		return FALSE
	refresh_character_sheet_if_open(user)
	return TRUE

/datum/preferences/proc/mark_character_sheet_feature_seen(feature)
	if(!istext(feature))
		return FALSE
	var/list/features = get_character_sheet_features()
	var/datum/character_sheet_feature/definition = features[feature]
	if(!istype(definition) || seen_character_sheet_features[feature] >= definition.revision)
		return FALSE
	seen_character_sheet_features[feature] = definition.revision
	if(feature == "hypnosis_consent")
		var/datum/character_sheet_feature/content_definition = features["content_toggles"]
		seen_character_sheet_features["content_toggles"] = max(seen_character_sheet_features["content_toggles"], content_definition.revision)
	save_preferences()
	return TRUE

/datum/preferences/proc/notify_character_sheet_updates(mob/user, sheet_was_visible)
	if(disabled_guidance & DISABLE_GUIDANCE_NEW_FEATURE_CHAT)
		return
	if(sheet_was_visible || current_tab != 0 || !parent || user?.client != parent || parent.is_new_player())
		return
	// Coalesce reopenings and let the normal login notices finish first.
	var/generation = ++character_sheet_notice_generation
	spawn(3 SECONDS)
		if(character_sheet_notice_generation == generation)
			send_character_sheet_updates(user, FALSE)

/datum/preferences/proc/send_character_sheet_updates(mob/user, sheet_was_visible)
	// Recheck after the delay in case the player disabled reminders while one was queued.
	if(disabled_guidance & DISABLE_GUIDANCE_NEW_FEATURE_CHAT)
		return
	if(sheet_was_visible || current_tab != 0 || !parent || user?.client != parent || parent.is_new_player())
		return
	var/list/features = get_character_sheet_features()
	for(var/feature_id in features)
		// Avoid a second Toggles prompt on the character sheet while the login tip is active.
		if(feature_id == "content_toggles" && (parent.eligible_for_onboarding || content_toggles_intro || character_sheet_feature_is_new("hypnosis_consent")))
			continue
		if(!character_sheet_feature_is_new(feature_id))
			continue
		var/dismiss_href = "?_src_=prefs;preference=dismiss_sheet_feature;feature=[url_encode(feature_id)]"
		if(feature_id == "hypnosis_consent")
			if(parent.eligible_for_onboarding && !(disabled_guidance & DISABLE_GUIDANCE_INTRO) && character_sheet_feature_is_new("content_toggles"))
				continue
			to_chat(user, span_notice("New content toggles are available. Open Content Toggles to clear the NEW badge, or <a href='[dismiss_href]'><b>dismiss this reminder</b></a>."))
			continue
		if(feature_id == "roleplay_ad")
			// Show the announcement once, independently of the dismissible badge.
			var/datum/character_sheet_feature/board = features[feature_id]
			if(seen_character_sheet_features["roleplay_board_notice"] >= board.revision)
				continue
			seen_character_sheet_features["roleplay_board_notice"] = board.revision
			save_preferences()
			to_chat(user, span_notice("New! Open <a href='?_src_=roleplay_board;action=refresh'><b>OOC &gt; Roleplay Board</b></a> to find other players or post an ad for this round. Open the board to clear the NEW badge, or <a href='[dismiss_href]'>dismiss this reminder</a>."))
			continue
		if(feature_id == "lore_primer")
			to_chat(user, span_notice("<b>Lore Primer</b> is now available. Read about the world of Grimoria and its history. Open the button to dismiss its NEW badge, or <a href='[dismiss_href]'>dismiss this reminder</a>."))
			continue
		if(feature_id == "antagonist_secrets")
			to_chat(user, span_notice("<b>Set Secrets</b> is below Rumours &amp; Noble Gossip on the character sheet. Use it to write secrets that certain antagonists can discover about your character. Open Set Secrets to clear the <b>NEW</b> badge, or <a href='[dismiss_href]'><b>dismiss this reminder</b></a>."))
			continue
		var/datum/character_sheet_feature/feature = features[feature_id]
		to_chat(user, span_notice("<b>[html_encode(feature.label)]</b> is [html_encode(feature.location)]. [html_encode(feature.explanation)] Open the button to dismiss its NEW badge, or <a href='[dismiss_href]'>dismiss this reminder</a>."))

/datum/preferences/proc/refresh_character_sheet_if_open(mob/user)
	if(parent && user?.client == parent && current_tab == 0 && winget(user, "preferencess_window", "is-visible") == "true")
		ShowChoices(user)

/// Keep the controls in the DOM so gallery and label updates also reach closed sections.
/datum/preferences/proc/sheet_section_start(key, title)
	var/expanded = open_categories[key]
	return "<details class='sheet-section' data-key='[key]' data-open='[expanded]' [expanded ? "open" : ""] ontoggle='rememberSheetSection(this)'><summary><h2>[title]</h2></summary>"

/datum/preferences/proc/ShowChoices(mob/user, tabchoice, refresh_only = FALSE)
	var/client/viewer = user?.client
	if(!viewer)
		return
	var/sheet_was_visible = winget(viewer, "preferencess_window", "is-visible") == "true"
	if(!viewer || user?.client != viewer)
		return
	if(slot_randomized)
		load_character(default_slot) // Reloads the character slot. Prevents random features from overwriting the slot if saved.
		slot_randomized = FALSE
	var/list/dat = list("<center>")
	if(tabchoice)
		current_tab = tabchoice
	if(tabchoice == 4)
		current_tab = 0

//	dat += "<a href='?_src_=prefs;preference=tab;tab=0' [current_tab == 0 ? "class='linkOn'" : ""]>Character Sheet</a>"
//	dat += "<a href='?_src_=prefs;preference=tab;tab=1' [current_tab == 1 ? "class='linkOn'" : ""]>Game Preferences</a>"
//	dat += "<a href='?_src_=prefs;preference=tab;tab=2' [current_tab == 2 ? "class='linkOn'" : ""]>OOC Preferences</a>"
//	dat += "<a href='?_src_=prefs;preference=tab;tab=3' [current_tab == 3 ? "class='linkOn'" : ""]>Keybinds</a>"

	dat += "</center>"

	var/used_title
	switch(current_tab)
		if (0) // Character Settings#
			used_title = "Character Sheet"

			// Top-level menu table
			dat += "<table style='width: 100%; line-height: 20px;'>"
			// NEXT ROW
			dat += "<tr>"
			dat += "<td style='width:33%;text-align:left;vertical-align:baseline'>"
			dat += "<a style='white-space:nowrap;' href='?_src_=prefs;preference=changeslot;'>Change Character</a>"
			dat += "</td>"

			dat += "<td style='width:33%;text-align:center;vertical-align:baseline'>"
			dat += "<a href='?_src_=prefs;preference=job;task=menu'>Class Selection</a>"
			dat += "</td>"

			dat += "<td style='width:33%;text-align:right;vertical-align:baseline'>"
			dat += "<a href='?_src_=prefs;preference=keybinds;task=menu'>Keybinds</a>"
			dat += "</td>"
			dat += "</tr>"

			// ANOTHA ROW
			dat += "<tr style='padding-top: 0px;padding-bottom:0px'>"
			dat += "<td style='width:33%;text-align:left'>"
			dat += "<a href='?_src_=prefs;preference=tgui_ui_prefs;task=menu'>[tgui_pref ? "TGUI" : "Legacy"]</a>"
			dat += "<br>"
			dat += "<a href='?_src_=prefs;preference=tgui_theme'>Theme: [get_tgui_theme_display_name()]</a>"
			dat += "<br>"
			dat += "<a href='?_src_=prefs;preference=parchment_skin'>Parchment: [get_parchment_skin_display_name()]</a>"
			dat += "</td>"

			dat += "<td style='width:33%;text-align:center;vertical-align:top'>"
			dat += "<a href='?_src_=prefs;preference=storyteller_selection;task=menu'>Storyteller Selection</a>"
			dat += "<br>"
			dat += "<a href='?_src_=prefs;preference=antag;task=menu'>Villain Selection</a>"
			dat += "</td>"

			dat += "<td style='width:33%;text-align:right;vertical-align:top'>"
			dat += character_sheet_feature_link(content_toggles_feature_id(), "?_src_=prefs;preference=toggles", "Gameplay, display, sound and content preferences.")
			dat += "<br>"
			dat += character_sheet_feature_link("roleplay_ad", "?_src_=roleplay_board;action=refresh", "Browse ads, post a temporary ad or save a permanent ad.")
			dat += "<br>"
			dat += character_sheet_feature_link("lore_primer", "byond://winset?command=Open-Encyclopedia-Lore-Primer", "Read about the world of Grimoria and its history.")
			dat += "</td>"
			dat += "</tr>"

			// ANOTHER ROW HOLY SHIT WE FINALLY A GOD DAMN GRID NOW! WHOA!
			dat += "<tr style='padding-top: 0px;padding-bottom:0px'>"
			dat += "<td style='width:33%; text-align:left'>"
			dat += "<a href='?_src_=prefs;preference=playerquality;task=menu'><b>PQ:</b></a> [get_playerquality(user.ckey, text = TRUE)]"
			dat += "</td>"

			dat += "<td style='width:33%;text-align:center'>"
			var/triumph_count = user.get_triumphs() || 0
			dat += "<a href='?_src_=prefs;preference=triumphs;task=menu'><b>TRIUMPHS:</b></a> [triumph_count ? "\Roman [triumph_count]" : "None"] ([triumph_count])"
			if(SStriumphs.triumph_buys_enabled)
				dat += "<a style='white-space:nowrap;' href='?_src_=prefs;preference=triumph_buy_menu'>Triumph Buy</a>"
			dat += "</td>"

			if(CONFIG_GET(flag/roundstart_traits))
				dat += "<center><h2>Quirk Setup</h2>"
				dat += "<a href='?_src_=prefs;preference=trait;task=menu'>Configure Quirks</a><br></center>"
				dat += "<center><b>Current Quirks:</b> [all_quirks.len ? all_quirks.Join(", ") : "None"]</center>"

			// Reserve the native map's width plus room for browser padding and
			// its scrollbar. Percentage columns can put text beneath the map.
			var/preview_column_width = preview_enlarged ? 544 : 204
			dat += "<table style='width:100%;table-layout:fixed'>"
			dat += "<colgroup><col><col id='character-preview-column' style='width:[preview_column_width]px'><col></colgroup>"
			dat += {"<script>
				[js_byjax]
				function rememberSheetSection(section) {
					var state = section.open ? '1' : '0';
					// Restoring an open details element also fires toggle.
					if (section.dataset.open === state) return;
					section.dataset.open = state;
					window.location.href = 'byond://?_src_=prefs;preference=sheet_section;section=' + section.dataset.key + ';expanded=' + state;
				}
				// A preferences dialog can block individual toggle messages. Save what is visible now.
				document.addEventListener('DOMContentLoaded', function () {
					var save = document.querySelector('a.sheet-save');
					if (!save) return;
					var href = save.getAttribute('href');
					save.addEventListener('click', function () {
						var url = href;
						document.querySelectorAll('details.sheet-section').forEach(function (section) {
							url += ';sheet_' + section.dataset.key + '=' + (section.open ? '1' : '0');
						});
						save.setAttribute('href', url);
					});
				});
				var previewSizeEnlarged = [preview_enlarged ? "true" : "false"];
				function updatePreviewSize(value) {
					previewSizeEnlarged = value === '1';
					var column = document.getElementById('character-preview-column');
					var spacer = document.getElementById('character-preview-space');
					var button = document.getElementById('character-preview-size');
					// Match set_character_preview_layout's native map bounds in browser pixels.
					var scale = window.devicePixelRatio || 1;
					var frame = document.getElementById('sheet-preview-frame');
					var mapWidth = (previewSizeEnlarged ? 512 : 172) / scale;
					var mapHeight = (previewSizeEnlarged ? 512 : 192) / scale;
					if (frame) {
						frame.style.top = (230 / scale - 5) + 'px';
						frame.style.width = (mapWidth + 10) + 'px';
						frame.style.height = (mapHeight + 10) + 'px';
					}
					if (column) column.style.width = Math.max(204, mapWidth + 32) + 'px';
					if (spacer) {
						var extra = scale < 1 ? (230 / scale + mapHeight) * (1 - scale) : 0;
						spacer.style.height = ((previewSizeEnlarged ? 580 : 260) + extra) + 'px';
					}
					if (button) {
						button.innerHTML = previewSizeEnlarged ? '3x' : 'Default';
						button.href = '?_src_=prefs;preference=preview_size;enlarged=' + (previewSizeEnlarged ? '0' : '1');
					}
				}
				window.addEventListener('load', function () { updatePreviewSize(previewSizeEnlarged ? '1' : '0'); });
				window.addEventListener('resize', function () { updatePreviewSize(previewSizeEnlarged ? '1' : '0'); });
			</script>"}
			// Only one Row
			dat += "<tr>"
			// The identity and body columns share the remaining width.
			dat += "<td valign='top'>"

// 			-----------START OF IDENT TABLE-----------
			dat += sheet_section_start("identity", "Identity")
			dat += "<table width='100%'><tr><td width='75%' valign='top'>"
			if(is_banned_from(user.ckey, "Appearance"))
				dat += "<b>Thou are banned from using custom names and appearances. Thou can continue to adjust thy characters, but thee will be randomised once thee joins the game.</b><br>"
//			dat += "<a href='?_src_=prefs;preference=toggle_random;random_type=[RANDOM_NAME]'>Always Random Name: [(randomise[RANDOM_NAME]) ? "Yes" : "No"]</a>"
//			dat += "<a href='?_src_=prefs;preference=toggle_random;random_type=[RANDOM_NAME_ANTAG]'>When Antagonist: [(randomise[RANDOM_NAME_ANTAG]) ? "Yes" : "No"]</a>"
			dat += "<b>Name:</b> "
			var/name_banned = check_nameban(user.ckey)
			if(name_banned)
				dat += "<a href='?_src_=prefs;preference=name;task=input'>NAMEBANNED</a><BR>"
			else
				dat += "<a href='?_src_=prefs;preference=name;task=input'>[real_name]</a> <a href='?_src_=prefs;preference=name;task=random'>\[R\]</a>"
			dat += "<BR>"
			dat += "<b>Nickname:</b> "
			dat += "<a href='?_src_=prefs;preference=nickname;task=input'>[nickname]</a><BR>"
			// LETHALSTONE EDIT BEGIN: add pronoun prefs
			dat += "<b>Pronouns:</b> <a href='?_src_=prefs;preference=pronouns;task=input'>[pronouns]</a><BR>"
			// LETHALSTONE EDIT END
			if(!voice_pack)
				voice_pack = "Default"
			// LETHALSTONE EDIT BEGIN: add voice type prefs
			dat += "<b>Voice Identity</b>: <a href='?_src_=prefs;preference=voicetype;task=input'>[voice_type]</a><BR>"
			// LETHALSTONE EDIT END
			dat += {"
				<b>Voice Pack</b>: <a href='?_src_=prefs;preference=voicepack;task=input'>[voice_pack]</a>
				<a href='?_src_=prefs;preference=voicepack_preview' title='Preview Voice Pack' aria-label='Preview Voice Pack'>
					<svg width='13' height='13' viewBox='0 0 16 16' style='vertical-align:middle' aria-hidden='true' focusable='false'>
						<path fill='currentColor' d='M1 6h3l4-3v10l-4-3H1z'/>
						<path fill='none' stroke='currentColor' stroke-linecap='round' d='M10 6a3 3 0 0 1 0 4m2-6a6 6 0 0 1 0 8'/>
					</svg></a><BR>
			"}

			dat += "<BR>"
			dat += "<b>Race:</b> <a href='?_src_=prefs;preference=species;task=input'>[pref_species.name]</a>[spec_check(user) ? "" : " (!)"]<BR>"
			if(pref_species.use_titles)
				var/display_title = selected_title ? selected_title : "None"
				dat += "<b>Race Title:</b> <a href='?_src_=prefs;preference=race_title;task=input'>[display_title]</a><BR>"
			dat += "<b>Relationships:</b> <a href='?_src_=prefs;preference=family_board'>Open Relationship Board</a><BR>"
			if(length(pref_species.custom_selection))
				var/race_bonus_display
				if(race_bonus)
					for(var/bonus in pref_species.custom_selection)
						if(pref_species.custom_selection[bonus] == race_bonus)
							race_bonus_display = bonus
							break
				dat += "<b>Race Bonus:</b> <a href='?_src_=prefs;preference=race_bonus_select;task=input'>[race_bonus_display ? "[race_bonus_display]" : "None"]</a><BR><BR>"
			else
				race_bonus = null
				dat += "<BR>"

//			dat += "<a href='?_src_=prefs;preference=species;task=random'>Random Species</A> "
//			dat += "<a href='?_src_=prefs;preference=toggle_random;random_type=[RANDOM_SPECIES]'>Always Random Species: [(randomise[RANDOM_SPECIES]) ? "Yes" : "No"]</A><br>"

			if(!(AGENDER in pref_species.species_traits))
				var/dispGender
				if(gender == MALE)
					dispGender = "Masculine" // LETHALSTONE EDIT: repurpose gender as bodytype, display accordingly
				else if(gender == FEMALE)
					dispGender = "Feminine" // LETHALSTONE EDIT: repurpose gender as bodytype, display accordingly
				else
					dispGender = "Other"
				dat += "<b>Body Type:</b> <a href='?_src_=prefs;preference=gender'>[dispGender]</a><BR>"
				if(randomise[RANDOM_BODY] || randomise[RANDOM_BODY_ANTAG]) //doesn't work unless random body
					dat += "<a href='?_src_=prefs;preference=toggle_random;random_type=[RANDOM_GENDER]'>Always Random Bodytype: [(randomise[RANDOM_GENDER]) ? "Yes" : "No"]</A>"
					dat += "<a href='?_src_=prefs;preference=toggle_random;random_type=[RANDOM_GENDER_ANTAG]'>When Antagonist: [(randomise[RANDOM_GENDER_ANTAG]) ? "Yes" : "No"]</A>"

			if(LAZYLEN(pref_species.allowed_taur_types))
				var/obj/item/bodypart/taur/T = taur_type
				var/name = ispath(T) ? T::name : "None"
				var/taur_feature_id = character_sheet_feature_is_new("digitigrade_big_legs") ? "digitigrade_big_legs" : "revenant_customization"
				dat += "<b>Taur Body Type:</b> [character_sheet_feature_link(taur_feature_id, "?_src_=prefs;preference=taur_type;task=input", "Choose a lower-body appearance", name)]<BR>"
				dat += "<b>[taur_type == /obj/item/bodypart/taur/equine ? "Horse Coat" : "Taur Color"]:</b> <span style='border: 1px solid #161616; background-color: #[taur_color];'>&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;</span> <a href='?_src_=prefs;preference=taur_color;task=input'>Change</a><BR>"
				dat += "<b>[taur_type == /obj/item/bodypart/taur/equine ? "Horse Underbelly" : "Taur Markings"]:</b> <span style='border: 1px solid #161616; background-color: #[taur_markings];'>&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;</span> <a href='?_src_=prefs;preference=taur_markings;task=input'>Change</a><BR>"
				if(ispath(T) && T::taur_tertiary_state)
					dat += "<b>[taur_type == /obj/item/bodypart/taur/equine ? "Horse Tail" : "Taur Tertiary"]:</b> <span style='border: 1px solid #161616; background-color: #[taur_tertiary];'>&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;</span> <a href='?_src_=prefs;preference=taur_tertiary;task=input'>Change</a><BR>"

			dat += "<b>Age:</b> <a href='?_src_=prefs;preference=age;task=input'>[age]</a><BR>"
			if(origin)
				dat += "<b>Origin:</b> <a href='?_src_=prefs;preference=origin;task=input' oncontextmenu='window.location.href=\"?_src_=prefs;preference=origin_reset\";return false;' title='Right-click to reset to None'>[origin.name]</a><BR>"
			else
				dat += "<b>Origin:</b> <a href='?_src_=prefs;preference=origin;task=input'>None</a><BR>"

//			dat += "<br><b>Age:</b> <a href='?_src_=prefs;preference=age;task=input'>[age]</a>"
//			if(randomise[RANDOM_BODY] || randomise[RANDOM_BODY_ANTAG]) //doesn't work unless random body
//				dat += "<a href='?_src_=prefs;preference=toggle_random;random_type=[RANDOM_AGE]'>Always Random Age: [(randomise[RANDOM_AGE]) ? "Yes" : "No"]</A>"
//				dat += "<a href='?_src_=prefs;preference=toggle_random;random_type=[RANDOM_AGE_ANTAG]'>When Antagonist: [(randomise[RANDOM_AGE_ANTAG]) ? "Yes" : "No"]</A>"

//			dat += "<b><a href='?_src_=prefs;preference=name;task=random'>Random Name</A></b><BR>"
			if(length(pref_species.restricted_virtues))
				if(virtue.type in pref_species.restricted_virtues)
					virtue = GLOB.virtues[/datum/virtue/none]
				if(virtuetwo.type in pref_species.restricted_virtues)
					virtuetwo = GLOB.virtues[/datum/virtue/none]
				if(virtue_background?.type in pref_species.restricted_virtues)
					virtue_background = GLOB.virtues[/datum/virtue/background/none]
			if(length(pref_species.restricted_quirks))
				for(var/datum/quirk/Q in quirks)
					if(Q.type in pref_species.restricted_quirks)
						quirks -= Q
			if(statpack.name != "Virtuous")
				virtuetwo = GLOB.virtues[/datum/virtue/none]
			var/datum/faith/selected_faith = GLOB.faithlist[selected_patron?.associated_faith]
			dat += "<b>Faith:</b> <a href='?_src_=prefs;preference=faith;task=input'>[selected_faith?.name || "FUCK!"]</a><BR>"
			dat += "<b>Patron:</b> <a href='?_src_=prefs;preference=patron;task=input'>[selected_patron?.name || "FUCK!"]</a><BR>"
			if(polytheist_patron == "NONE" || isnull(polytheist_patron))
				dat += "<b>Polytheism:</b><a href='?_src_=prefs;preference=polytheism;task=input'>["None"]</a><BR>"
			else
				dat += "<b>Polytheism:</b><a href='?_src_=prefs;preference=polytheism;task=input'>[polytheist_patron.name]</a><BR>"
			dat += "<b>Dominance:</b> <a href='?_src_=prefs;preference=domhand'>[domhand == 1 ? "Left-handed" : "Right-handed"]</a><BR>"
			dat += "<b>Food Preferences:</b> <a href='?_src_=prefs;preference=culinary;task=menu'>Change</a><BR>"

			var/musicname = (combat_music.shortname ? combat_music.shortname : combat_music.name)
			dat += "<b>Combat Music:</b> <a href='?_src_=prefs;preference=combat_music;task=input'>[musicname || "FUCK!"]</a><BR>"

			dat += "<b>Unrevivable:</b> <a href='?_src_=prefs;preference=dnr;task=input'>[dnr_pref ? "Yes" : "No"]</a><BR>"

/*
			dat += "<br><br><b>Special Names:</b><BR>"
			var/old_group
			for(var/custom_name_id in GLOB.preferences_custom_names)
				var/namedata = GLOB.preferences_custom_names[custom_name_id]
				if(!old_group)
					old_group = namedata["group"]
				else if(old_group != namedata["group"])
					old_group = namedata["group"]
					dat += "<br>"
				dat += "<a href ='?_src_=prefs;preference=[custom_name_id];task=input'><b>[namedata["pref_name"]]:</b> [custom_names[custom_name_id]]</a> "
			dat += "<br><br>"

			dat += "<b>Custom Job Preferences:</b><BR>"
			dat += "<a href='?_src_=prefs;preference=ai_core_icon;task=input'><b>Preferred AI Core Display:</b> [preferred_ai_core_display]</a><br>"
			dat += "<a href='?_src_=prefs;preference=sec_dept;task=input'><b>Preferred Security Department:</b> [prefered_security_department]</a><BR></td>"
*/
			var/datum/bark/B = GLOB.bark_list[bark_id]
			dat += "<br>"
			dat += "<b>Vocal Bark Sound:</b><br>"
			dat += "<a href='?_src_=prefs;preference=barksound;task=input'>[B ? initial(B.name) : "INVALID"]</a><br>"
			dat += "<b>Vocal Bark Speed:</b> <a href='?_src_=prefs;preference=barkspeed;task=input'>[bark_speed]</a><br>"
			dat += "<b>Vocal Bark Pitch:</b> <a href='?_src_=prefs;preference=barkpitch;task=input'>[bark_pitch]</a><br>"
			dat += "<b>Vocal Bark Variance:</b> <a href='?_src_=prefs;preference=barkvary;task=input'>[bark_variance]</a><br>"
			dat += "<b><a href='?_src_=prefs;preference=barkpreview;task=input'>Preview Bark</a></b><br>"
			dat += "</td>"
			dat += "</tr></table>"
			dat += "</details>"
			dat += sheet_section_start("subcharacters", "Traits and Equipment")
			var/customization_link_text = vice_onboarding ? "<small style='border:1px solid currentColor;padding:0 3px;color:#f1d669;font-weight:bold;white-space:nowrap;'>Configure All</small>" : "Configure All"
			dat += "<b style='color:#9b3131'>Character Loadout:</b> <a href='?_src_=prefs;preference=vices_menu;task=input'>[customization_link_text]</a><BR>"
			dat += "<a href='?_src_=prefs;preference=gnoll_prefs;task=input'>Gnoll Preferences</a><br>"
			dat += "<a href='?_src_=prefs;preference=dragon_customization;task=input'>Dragon Preferences</a><br>"
			dat += "<a href='?_src_=prefs;preference=familiar_prefs;task=input'>Familiar Preferences</a><br>"
			dat += "<a href='?_src_=prefs;preference=werewolf_customization;task=input'>Werewolf Preferences</a><br>"
			dat += "</details>"
// 			-----------END OF IDENT TABLE-----------


			// Middle preview column grows with the enlarged preview.
			dat += "</td>"
			dat += "<td valign='top'>"
			// The native map overlays this browser; reserve space for it above
			// the preview controls so those links remain visible and clickable.
			var/preview_space = preview_enlarged ? 580 : 260
			var/preview_name = name_banned ? "NAMEBANNED" : html_encode(real_name)
			dat += "<div id='character-preview-space' style='height:[preview_space]px'><div class='sheet-name' title='[preview_name]'>[preview_name]</div></div>"
			dat += "<div id='sheet-preview-frame' aria-hidden='true'><i></i><i></i><i></i><i></i></div>"
			var/datum/job/highest_pref
			for(var/job in job_preferences)
				if(job_preferences[job] > highest_pref)
					highest_pref = SSjob.GetJob(job)
			if(!isnull(highest_pref) && !istype(highest_pref, /datum/job/roguetown/jester))
				dat += "<div style='text-align: center'><br>Subclass Preview:<br> <a href='?_src_=prefs;preference=subclassoutfit;task=input'>[preview_subclass ? "[preview_subclass.name]" : "None"]</a></div>"
			else
				preview_subclass = null
			var/arousal_preview_label
			switch(preview_erect_state)
				if(ERECT_STATE_PARTIAL)
					arousal_preview_label = "Partial"
				if(ERECT_STATE_HARD)
					arousal_preview_label = "Hard"
				else
					arousal_preview_label = "None"
			dat += "<div style='text-align: center'><br>Arousal Preview:<br><a href='?_src_=prefs;preference=preview_erect_state'>[arousal_preview_label]</a><br><br>Preview Size:<br><a id='character-preview-size' href='?_src_=prefs;preference=preview_size;enlarged=[preview_enlarged ? "0" : "1"]'>[preview_enlarged ? "3x" : "Default"]</a></div>"
			// Rightmost body column.
			dat += "</td><td valign='top'>"
			dat += sheet_section_start("body", "Body")

//			-----------START OF BODY TABLE-----------
			dat += "<table width='100%'><tr><td width='1%' valign='top'>"
			dat += "<b>Update feature colors with change:</b> <a href='?_src_=prefs;preference=update_mutant_colors;task=input'>[update_mutant_colors ? "Yes" : "No"]</a><BR>"
			var/use_skintones = pref_species.use_skintones
			if(use_skintones)

				var/skin_tone_wording = pref_species.skin_tone_wording // Both the skintone names and the word swap here is useless fluff

				dat += "<b>[skin_tone_wording]: </b><a href='?_src_=prefs;preference=s_tone;task=input'>Change </a><br>"
				if(pref_species.mutant_skin_option)
					dat += "<b>Mutant Skintone:</b> <a href='?_src_=prefs;preference=mutant_skin;task=input'>[mutant_skin ? "Yes" : "No"]</a><br>"

			if((MUTCOLORS in pref_species.species_traits) || (MUTCOLORS_PARTSONLY in pref_species.species_traits))

				dat += "<b>Mutant Color #1:</b> <span style='border: 1px solid #161616; background-color: #[features["mcolor"]];'>&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;</span> <a href='?_src_=prefs;preference=mutant_color;task=input'>Change</a><BR>"
				dat += "<b>Mutant Color #2:</b> <span style='border: 1px solid #161616; background-color: #[features["mcolor2"]];'>&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;</span> <a href='?_src_=prefs;preference=mutant_color2;task=input'>Change</a><BR>"
				dat += "<b>Mutant Color #3:</b> <span style='border: 1px solid #161616; background-color: #[features["mcolor3"]];'>&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;</span> <a href='?_src_=prefs;preference=mutant_color3;task=input'>Change</a><BR>"

			dat += "<br><b>Voice Color: </b><a href='?_src_=prefs;preference=voice;task=input'>Change</a>"
			dat += "<br><b>Nickname Color: </b> </b><a href='?_src_=prefs;preference=highlight_color;task=input'>Change</a>"
			dat += "<br><b>Voice Pitch: </b><a href='?_src_=prefs;preference=voice_pitch;task=input'>[voice_pitch]</a>"
			dat += "<br><b>Accent:</b> <a href='?_src_=prefs;preference=char_accent;task=input'>[char_accent]</a>"
			dat += "<br><b>Speech Mannerism:</b> <a href='?_src_=prefs;preference=char_mannerism;task=input'>[char_mannerism]</a>"
			dat += "<br><b>Features:</b> " + character_sheet_feature_link("revenant_customization", "?_src_=prefs;preference=customizers;task=menu", "Customize your features. Revenants now have additional Wild-Kin options.", "Change")
			dat += "<br><b>Sprite Scale:</b><a href='?_src_=prefs;preference=body_size;task=input'>[(features["body_size"] * 100)]%</a> "
			dat += sprite_offset_feature_link()
			dat += {"<script>
				function updateBodyCenterOffset(label) {
					var button = document.getElementById('body-center-offset');
					if (button) {
						button.innerHTML = 'Offset: ' + label;
						button.style.color = '';
						button.style.fontWeight = 'normal';
					}
				}
			</script>"}
			dat += "<br><b>Markings:</b> <a href='?_src_=prefs;preference=markings;task=menu'>Change</a>"
			dat += "<br><b>Descriptors:</b> <a href='?_src_=prefs;preference=descriptors;task=menu'>Change</a>"

			dat += "</td></tr></table></details>"

			dat += sheet_section_start("flavor", "Flavor and Notes")
			dat += "<b>Character Gallery:</b> <a href='?_src_=prefs;preference=character_gallery;task=input'>Change</a>"
			displayed_gallery_headshot = character_gallery_headshot_thumbnail()
			dat += "<div id='preferences_gallery_headshot'>[displayed_gallery_headshot]</div>"

			dat += "<br><b id='preferences_flavortext_label'>[flavor_text_label()]</b><a href='?_src_=prefs;preference=formathelp;task=input'>(?)</a><a href='?_src_=prefs;preference=flavortext;task=input'>Change</a>"
			dat += "<br><b>NSFW Flavortext:</b><a href='?_src_=prefs;preference=formathelp;task=input'>(?)</a><a href='?_src_=prefs;preference=nsfwflavortext;task=input'>Change</a>"
			dat += "<br><b>[(length(ooc_notes) < MINIMUM_OOC_NOTES) ? "<font color = '#802929'>" : ""]OOC Notes:[(length(ooc_notes) < MINIMUM_OOC_NOTES) ? "</font>" : ""]</b><a href='?_src_=prefs;preference=formathelp;task=input'>(?)</a><a href='?_src_=prefs;preference=ooc_notes;task=input'>Change</a>"

			// Rumours / Gossip
			dat += "<br><b>Rumours & Noble Gossip:</b><a href='?_src_=prefs;preference=formathelp;task=input'>(?)</a><br><a href='?_src_=prefs;preference=rumour;task=input'>Set Rumours</a><a href='?_src_=prefs;preference=gossip;task=input'>Set Gossip</a><a href='?_src_=prefs;preference=rumour_preview;task=input'><i>Preview</i></a>"
			dat += "<br><b>Secrets:</b> [character_sheet_feature_link("antagonist_secrets", "?_src_=prefs;preference=antagonist_secret;task=input", "Set optional secrets for certain antagonists.")] <a href='?_src_=prefs;preference=antagonist_secret_preview;task=input'><i>Preview</i></a>"

			dat += "<br><b>ERP Preferences:</b><a href='?_src_=prefs;preference=formathelp;task=input'>(?)</a><a href='?_src_=prefs;preference=erpprefs;task=input'>Change</a>"
			dat += "<br><b>Song:</b> <a href='?_src_=prefs;preference=ooc_extra;task=input'>Change URL</a>"
			dat += "<a href='?_src_=prefs;preference=change_title;task=input'>Change Title</a>"
			dat += "<a href='?_src_=prefs;preference=change_artist;task=input'>Change Artist</a>"
			dat += "<br><a href='?_src_=prefs;preference=ooc_preview;task=input'><b>Preview Examine</b></a>"

			dat += "</details>"
//			-----------END OF BODY TABLE-----------
			dat += "</td>"
			dat += "</tr>"
			dat += "</table>"

		if (1) // Game Preferences
			used_title = "Options"
			dat += "<table><tr><td width='340px' height='300px' valign='top'>"
			dat += "<h2>General Settings</h2>"
//			dat += "<b>UI Style:</b> <a href='?_src_=prefs;task=input;preference=ui'>[UI_style]</a><br>"
			dat += "<b>tgui Monitors:</b> <a href='?_src_=prefs;preference=tgui_lock'>[(tgui_lock) ? "Primary" : "All"]</a><br>"
//			dat += "<b>tgui Style:</b> <a href='?_src_=prefs;preference=tgui_fancy'>[(tgui_fancy) ? "Fancy" : "No Frills"]</a><br>"
//			dat += "<b>Show Runechat Chat Bubbles:</b> <a href='?_src_=prefs;preference=chat_on_map'>[chat_on_map ? "Enabled" : "Disabled"]</a><br>"
//			dat += "<b>Runechat message char limit:</b> <a href='?_src_=prefs;preference=max_chat_length;task=input'>[max_chat_length]</a><br>"
//			dat += "<b>See Runechat for non-mobs:</b> <a href='?_src_=prefs;preference=see_chat_non_mob'>[see_chat_non_mob ? "Enabled" : "Disabled"]</a><br>"
//			dat += "<br>"
//			dat += "<b>Action Buttons:</b> <a href='?_src_=prefs;preference=action_buttons'>[(buttons_locked) ? "Locked In Place" : "Unlocked"]</a><br>"
//			dat += "<b>Hotkey mode:</b> <a href='?_src_=prefs;preference=hotkeys'>[(hotkeys) ? "Hotkeys" : "Default"]</a><br>"
//			dat += "<br>"
//			dat += "<b>PDA Color:</b> <span style='border:1px solid #161616; background-color: [pda_color];'>&nbsp;&nbsp;&nbsp;</span> <a href='?_src_=prefs;preference=pda_color;task=input'>Change</a><BR>"
//			dat += "<b>PDA Style:</b> <a href='?_src_=prefs;task=input;preference=pda_style'>[pda_style]</a><br>"
//			dat += "<br>"
//			dat += "<b>Ghost Ears:</b> <a href='?_src_=prefs;preference=ghost_ears'>[(chat_toggles & CHAT_GHOSTEARS) ? "All Speech" : "Nearest Creatures"]</a><br>"
//			dat += "<b>Ghost Radio:</b> <a href='?_src_=prefs;preference=ghost_radio'>[(chat_toggles & CHAT_GHOSTRADIO) ? "All Messages":"No Messages"]</a><br>"
//			dat += "<b>Ghost Sight:</b> <a href='?_src_=prefs;preference=ghost_sight'>[(chat_toggles & CHAT_GHOSTSIGHT) ? "All Emotes" : "Nearest Creatures"]</a><br>"
//			dat += "<b>Ghost Whispers:</b> <a href='?_src_=prefs;preference=ghost_whispers'>[(chat_toggles & CHAT_GHOSTWHISPER) ? "All Speech" : "Nearest Creatures"]</a><br>"
//			dat += "<b>Ghost PDA:</b> <a href='?_src_=prefs;preference=ghost_pda'>[(chat_toggles & CHAT_GHOSTPDA) ? "All Messages" : "Nearest Creatures"]</a><br>"

/*			if(unlock_content)
				dat += "<b>Ghost Form:</b> <a href='?_src_=prefs;task=input;preference=ghostform'>[ghost_form]</a><br>"
				dat += "<B>Ghost Orbit: </B> <a href='?_src_=prefs;task=input;preference=ghostorbit'>[ghost_orbit]</a><br>"

			var/button_name = "If you see this something went wrong."
			switch(ghost_accs)
				if(GHOST_ACCS_FULL)
					button_name = GHOST_ACCS_FULL_NAME
				if(GHOST_ACCS_DIR)
					button_name = GHOST_ACCS_DIR_NAME
				if(GHOST_ACCS_NONE)
					button_name = GHOST_ACCS_NONE_NAME

			dat += "<b>Ghost Accessories:</b> <a href='?_src_=prefs;task=input;preference=ghostaccs'>[button_name]</a><br>"

			switch(ghost_others)
				if(GHOST_OTHERS_THEIR_SETTING)
					button_name = GHOST_OTHERS_THEIR_SETTING_NAME
				if(GHOST_OTHERS_DEFAULT_SPRITE)
					button_name = GHOST_OTHERS_DEFAULT_SPRITE_NAME
				if(GHOST_OTHERS_SIMPLE)
					button_name = GHOST_OTHERS_SIMPLE_NAME

			dat += "<b>Ghosts of Others:</b> <a href='?_src_=prefs;task=input;preference=ghostothers'>[button_name]</a><br>"
			dat += "<br>"

			dat += "<b>Income Updates:</b> <a href='?_src_=prefs;preference=income_pings'>[(chat_toggles & CHAT_BANKCARD) ? "Allowed" : "Muted"]</a><br>"
			dat += "<br>"
*/
			dat += "<b>FPS:</b> <a href='?_src_=prefs;preference=clientfps;task=input'>[clientfps]</a><br>"
/*
			dat += "<b>Parallax (Fancy Space):</b> <a href='?_src_=prefs;preference=parallaxdown' oncontextmenu='window.location.href=\"?_src_=prefs;preference=parallaxup\";return false;'>"
			switch (parallax)
				if (PARALLAX_LOW)
					dat += "Low"
				if (PARALLAX_MED)
					dat += "Medium"
				if (PARALLAX_INSANE)
					dat += "Insane"
				if (PARALLAX_DISABLE)
					dat += "Disabled"
				else
					dat += "High"
			dat += "</a><br>"
*/
//			dat += "<b>Fit Viewport:</b> <a href='?_src_=prefs;preference=auto_fit_viewport'>[auto_fit_viewport ? "Auto" : "Manual"]</a><br>"
//			if (CONFIG_GET(string/default_view) != CONFIG_GET(string/default_view_square))
//				dat += "<b>Widescreen:</b> <a href='?_src_=prefs;preference=widescreenpref'>[widescreenpref ? "Enabled ([CONFIG_GET(string/default_view)])" : "Disabled ([CONFIG_GET(string/default_view_square)])"]</a><br>"

//			dat += "<b>Play Lobby Music:</b> <a href='?_src_=prefs;preference=lobby_music'>[(toggles & SOUND_LOBBY) ? "Enabled":"Disabled"]</a><br>"

			dat += "</td><td width='300px' height='300px' valign='top'>"

			dat += "<h2>Special Role Settings</h2>"

			if(is_banned_from(user.ckey, ROLE_SYNDICATE))
				dat += "<font color=red><b>I am banned from antagonist roles.</b></font><br>"
				src.be_special = list()


			for (var/i in GLOB.special_roles_rogue)
				if(is_banned_from(user.ckey, i))
					dat += "<b>[capitalize(i)]:</b> <a href='?_src_=prefs;bancheck=[i]'>BANNED</a><br>"
				else
					var/days_remaining = null
					if(ispath(GLOB.special_roles_rogue[i]) && CONFIG_GET(flag/use_age_restriction_for_jobs)) //If it's a game mode antag, check if the player meets the minimum age
						days_remaining = get_remaining_days(user.client)

					if(days_remaining)
						dat += "<b>[capitalize(i)]:</b> <font color=red> \[IN [days_remaining] DAYS]</font><br>"
					else
						dat += "<b>[capitalize(i)]:</b> <a href='?_src_=prefs;preference=be_special;be_special_type=[i]'>[(i in be_special) ? "Enabled" : "Disabled"]</a><br>"
//			dat += "<br>"
//			dat += "<b>Midround Antagonist:</b> <a href='?_src_=prefs;preference=allow_midround_antag'>[(toggles & MIDROUND_ANTAG) ? "Enabled" : "Disabled"]</a><br>"
			dat += "</td></tr></table>"

		if(2) //OOC Preferences
			used_title = "ooc"
			dat += "<table><tr><td width='340px' height='300px' valign='top'>"
			dat += "<h2>OOC Settings</h2>"
			dat += "<b>Window Flashing:</b> <a href='?_src_=prefs;preference=winflash'>[(windowflashing) ? "Enabled":"Disabled"]</a><br>"
			dat += "<br>"
			dat += "<b>Play Admin MIDIs:</b> <a href='?_src_=prefs;preference=hear_midis'>[(toggles & SOUND_MIDI) ? "Enabled":"Disabled"]</a><br>"
			dat += "<b>Play Lobby Music:</b> <a href='?_src_=prefs;preference=lobby_music'>[(toggles & SOUND_LOBBY) ? "Enabled":"Disabled"]</a><br>"
			dat += "<b>See Pull Requests:</b> <a href='?_src_=prefs;preference=pull_requests'>[(chat_toggles & CHAT_PULLR) ? "Enabled":"Disabled"]</a><br>"
			dat += "<br>"


			if(user.client)
				if(unlock_content)
					dat += "<b>BYOND Membership Publicity:</b> <a href='?_src_=prefs;preference=publicity'>[(toggles & MEMBER_PUBLIC) ? "Public" : "Hidden"]</a><br>"

				if(unlock_content || check_rights_for(user.client, R_ADMIN))
					dat += "<b>OOC Color:</b> <span style='border: 1px solid #161616; background-color: [ooccolor ? ooccolor : GLOB.normal_ooc_colour];'>&nbsp;&nbsp;&nbsp;</span> <a href='?_src_=prefs;preference=ooccolor;task=input'>Change</a><br>"

			dat += "</td>"

			if(user.client.holder)
				dat +="<td width='300px' height='300px' valign='top'>"

				dat += "<h2>Admin Settings</h2>"

				dat += "<b>Adminhelp Sounds:</b> <a href='?_src_=prefs;preference=hear_adminhelps'>[(toggles & SOUND_ADMINHELP)?"Enabled":"Disabled"]</a><br>"
				dat += "<b>Prayer Sounds:</b> <a href = '?_src_=prefs;preference=hear_prayers'>[(toggles & SOUND_PRAYERS)?"Enabled":"Disabled"]</a><br>"
				dat += "<b>Announce Login:</b> <a href='?_src_=prefs;preference=announce_login'>[(toggles & ANNOUNCE_LOGIN)?"Enabled":"Disabled"]</a><br>"
				dat += "<br>"
				dat += "<b>Combo HUD Lighting:</b> <a href = '?_src_=prefs;preference=combohud_lighting'>[(toggles & COMBOHUD_LIGHTING)?"Full-bright":"No Change"]</a><br>"
				dat += "<br>"
				dat += "<b>Hide Dead Chat:</b> <a href = '?_src_=prefs;preference=toggle_dead_chat'>[(chat_toggles & CHAT_DSAY)?"Shown":"Hidden"]</a><br>"
				dat += "<b>Hide Radio Messages:</b> <a href = '?_src_=prefs;preference=toggle_radio_chatter'>[(chat_toggles & CHAT_RADIO)?"Shown":"Hidden"]</a><br>"
				dat += "<b>Hide Prayers:</b> <a href = '?_src_=prefs;preference=toggle_prayers'>[(chat_toggles & CHAT_PRAYER)?"Shown":"Hidden"]</a><br>"
				if(CONFIG_GET(flag/allow_admin_asaycolor))
					dat += "<br>"
					dat += "<b>ASAY Color:</b> <span style='border: 1px solid #161616; background-color: [asaycolor ? asaycolor : "#FF4500"];'>&nbsp;&nbsp;&nbsp;</span> <a href='?_src_=prefs;preference=asaycolor;task=input'>Change</a><br>"

				//deadmin
				dat += "<h2>Deadmin While Playing</h2>"
				if(CONFIG_GET(flag/auto_deadmin_players))
					dat += "<b>Always Deadmin:</b> FORCED</a><br>"
				else
					dat += "<b>Always Deadmin:</b> <a href = '?_src_=prefs;preference=toggle_deadmin_always'>[(toggles & DEADMIN_ALWAYS)?"Enabled":"Disabled"]</a><br>"
					if(!(toggles & DEADMIN_ALWAYS))
						dat += "<br>"
						if(!CONFIG_GET(flag/auto_deadmin_antagonists))
							dat += "<b>As Antag:</b> <a href = '?_src_=prefs;preference=toggle_deadmin_antag'>[(toggles & DEADMIN_ANTAGONIST)?"Deadmin":"Keep Admin"]</a><br>"
						else
							dat += "<b>As Antag:</b> FORCED<br>"

						if(!CONFIG_GET(flag/auto_deadmin_heads))
							dat += "<b>As Command:</b> <a href = '?_src_=prefs;preference=toggle_deadmin_head'>[(toggles & DEADMIN_POSITION_HEAD)?"Deadmin":"Keep Admin"]</a><br>"
						else
							dat += "<b>As Command:</b> FORCED<br>"

				dat += "</td>"
			dat += "</tr></table>"

		if(3) // Custom keybindings
			used_title = "Keybinds"
			// Create an inverted list of keybindings -> key
			var/list/user_binds = list()
			for (var/key in key_bindings)
				for(var/kb_name in key_bindings[key])
					user_binds[kb_name] += list(key)

			var/list/kb_categories = list()
			// Group keybinds by category
			for (var/name in GLOB.keybindings_by_name)
				var/datum/keybinding/kb = GLOB.keybindings_by_name[name]
				kb_categories[kb.category] += list(kb)

			dat += "<style>label { display: inline-block; width: 200px; }</style><body>"

			for (var/category in kb_categories)
				for (var/i in kb_categories[category])
					var/datum/keybinding/kb = i
					if(!length(user_binds[kb.name]))
						dat += "<label>[kb.full_name]</label> <a href ='?_src_=prefs;preference=keybindings_capture;keybinding=[kb.name];old_key=["Unbound"]'>Unbound</a>"
//						var/list/default_keys = hotkeys ? kb.hotkey_keys : kb.classic_keys
//						if(LAZYLEN(default_keys))
//							dat += "| Default: [default_keys.Join(", ")]"
						dat += "<br>"
					else
						var/bound_key = user_binds[kb.name][1]
						dat += "<label>[kb.full_name]</label> <a href ='?_src_=prefs;preference=keybindings_capture;keybinding=[kb.name];old_key=[bound_key]'>[bound_key]</a>"
						for(var/bound_key_index in 2 to length(user_binds[kb.name]))
							bound_key = user_binds[kb.name][bound_key_index]
							dat += " | <a href ='?_src_=prefs;preference=keybindings_capture;keybinding=[kb.name];old_key=[bound_key]'>[bound_key]</a>"
						if(length(user_binds[kb.name]) < MAX_KEYS_PER_KEYBIND)
							dat += "| <a href ='?_src_=prefs;preference=keybindings_capture;keybinding=[kb.name]'>Add Secondary</a>"
						var/list/default_keys = hotkeys ? kb.classic_keys : kb.hotkey_keys
						if(LAZYLEN(default_keys))
							dat += "| Default: [default_keys.Join(", ")]"
						dat += "<br>"

			dat += "<br><br>"
			dat += "<a href ='?_src_=prefs;preference=keybinds;task=keybindings_set'>\[Reset to default\]</a>"
			dat += "</body>"


	var/character_sheet = current_tab == 0
	var/mob/dead/new_player/N = user
	var/villains_link
	if(istype(N))
		villains_link = "<a href='byond://?src=[REF(N)];villains=1'><b><font color='red'>VILLAINS</font></b></a>"
	var/close_link = "<a href='?_src_=prefs;preference=close_prefs'><b>CLOSE</b></a>"
	if(character_sheet)
		dat += {"<div class="sheet-divider" aria-hidden="true"><i></i><svg viewBox="0 0 32 32"><path d="M1 18L8 13 9 10 13 10 10 5 17 9Q23 8 30 2L26 9 21 12 31 9 27 14 23 15 31 17 26 20 30 25 24 23 26 30Q19 26 10 29Q19 24 17 18L13 19 12 22 10 20 5 21 3 23Z"/><path d="M4 24L16 21 12 24 6 26Z"/><path fill="#210707" d="M9 15L17 12 13 16ZM3 18L6 17 5 19ZM19 14Q25 17 23 24L21 22Q22 18 19 14Z"/></svg><i></i></div>"}
	var/undo_link
	if(!IsGuestKey(user.key))
		dat += "<a href='?_src_=prefs;preference=save' class='sheet-save'>Save</a><br>"
		undo_link = "<a href='?_src_=prefs;preference=load' class='sheet-undo'>Undo</a>"
	if(character_sheet && villains_link)
		dat += "<div style='display:flex;align-items:baseline'>"
		dat += "<div style='width:33.333%'>[undo_link]</div>"
		dat += "<div style='width:33.334%;text-align:center'>[villains_link]</div>"
		dat += "</div>"
	else if(undo_link)
		dat += "[undo_link]<br>"

	dat += "<table width='100%'>"
	dat += "<tr>"
	dat += "<td width='33%' align='left'[character_sheet ? " style='vertical-align:bottom'" : ""]>"
	dat += "<b>Ambient Occlusion:</b> <a href='?_src_=prefs;preference=ambientocclusion'>[ambientocclusion ? "Enabled" : "Disabled"]</a><br>"
	dat += "</td>"
	dat += "<td width='33%' align='center'>"
	if(istype(N))
		//dat += "<a href='?_src_=prefs;preference=bespecial'><b>[next_special_trait ? "<font color='red'>SPECIAL</font>" : "Be Special"]</b></a><BR>"
		if(SSticker.current_state <= GAME_STATE_PREGAME)
			switch(N.ready)
				if(PLAYER_NOT_READY)
					dat += "<b>UNREADY</b> <a href='byond://?src=[REF(N)];ready=[PLAYER_READY_TO_PLAY]'>READY</a>"
				if(PLAYER_READY_TO_PLAY)
					dat += "<a href='byond://?src=[REF(N)];ready=[PLAYER_NOT_READY]'>UNREADY</a> <b>READY</b>"
					log_game("([user || "NO KEY"]) readied as ([real_name])")
		else
			if(!is_active_migrant())
				dat += "<a href='byond://?src=[REF(N)];late_join=1'>JOINLATE</a>"
			else
				dat += "<a class='linkOff' href='byond://?src=[REF(N)];late_join=1'>JOINLATE</a>"
			dat += " - <a href='?_src_=prefs;preference=migrants'>MIGRATION</a>"
			dat += "<br><a href='?_src_=prefs;preference=manifest'>ACTORS</a>"
			dat += " - <a href='?_src_=prefs;preference=observe'>SPECTATE</a>"
		if(!character_sheet)
			dat += "<br>[villains_link]"
	else
		dat += "<a href='?_src_=prefs;preference=finished'>DONE</a>"

	dat += "</td>"
	dat += "<td width='33%' align='right'>"
	dat += "<b>Be voice:</b> <a href='?_src_=prefs;preference=schizo_voice'>[(toggles & SCHIZO_VOICE) ? "Enabled":"Disabled"]</a>"
	dat += "<br><b>Toggle Admin Sounds:</b> <a href='?_src_=prefs;preference=hear_midis'>[(toggles & SOUND_MIDI) ? "Enabled":"Disabled"]</a>"
	if(!character_sheet)
		dat += "<br>[close_link]"
	dat += "</td>"
	dat += "</tr>"
	dat += "</table>"
//	dat += "<a href='?_src_=prefs;preference=reset_all'>Reset Setup</a>"


	var/show_registration = user.client?.is_new_player()
	if(show_registration)
		dat = list("<center>REGISTER!</center>")

	winshow(user, "preferencess_window", TRUE)
	// Lower the minimum before shrinking back to the original sheet size.
	winset(user, "preferencess_window", preview_enlarged ? "min-size=1560x850" : "min-size=820x650")
	winset(user, "preferencess_window", preview_enlarged ? "size=1560x1000" : "size=820x850")
	winset(user, "preferencess_window", "pos=280,80")
	var/sheet_title = "<div align='center'>[used_title]</div>"
	if(character_sheet && !show_registration)
		// The menu table adds 2px border spacing and 1px cell padding to the shared browser inset.
		sheet_title = "<div align='center' style='position:relative'>[used_title]<span style='position:absolute;right:3px;top:50%;transform:translateY(-50%);font-size:14px'>[close_link]</span></div>"
	var/datum/browser/noclose/popup = new(user, "preferences_browser", sheet_title)
	if(character_sheet && !show_registration)
		popup.add_stylesheet("character_sheet", 'html/browser/character_sheet.css')
	popup.set_window_options("can_close=0")
	popup.set_content(dat.Join())
	popup.open(FALSE)
	if(character_sheet && !show_registration)
		show_vice_onboarding(user)
	notify_character_sheet_updates(user, sheet_was_visible)
	update_preview_icon()
//	onclose(user, "preferencess_window", src)

#undef APPEARANCE_CATEGORY_COLUMN
#undef MAX_MUTANT_ROWS

/datum/preferences/proc/CaptureKeybinding(mob/user, datum/keybinding/kb, old_key)
	var/HTML = {"
	<div id='focus' style="outline: 0;" tabindex=0>Keybinding: [kb.full_name]<br>[kb.description]<br><br><b>Press any key to change<br>Press ESC to clear</b></div>
	<script>
	var deedDone = false;
	document.onkeyup = function(e) {
		if(deedDone){ return; }
		var alt = e.altKey ? 1 : 0;
		var ctrl = e.ctrlKey ? 1 : 0;
		var shift = e.shiftKey ? 1 : 0;
		var numpad = (95 < e.keyCode && e.keyCode < 112) ? 1 : 0;
		var main_key = e.key;
		switch (main_key){
			case '#':main_key = '%23';
			break;
			case '&':main_key = '%26';
			break;
			case '=':main_key = '%3D';
			break;
		};
		var escPressed = e.keyCode == 27 ? 1 : 0;
		var url = 'byond://?_src_=prefs;preference=keybinds;task=keybindings_set;keybinding=[kb.name];old_key=[old_key];clear_key='+escPressed+';key='+main_key+';alt='+alt+';ctrl='+ctrl+';shift='+shift+';numpad='+numpad+';key_code='+e.keyCode;
		window.location=url;
		deedDone = true;
	}
	document.getElementById('focus').focus();
	</script>
	"}
	winshow(user, "capturekeypress", TRUE)
	var/datum/browser/noclose/popup = new(user, "capturekeypress", "<div align='center'>Keybindings</div>", 350, 300)
	popup.set_content(HTML)
	popup.open(FALSE)
	onclose(user, "capturekeypress", src)

/datum/preferences/ui_status(mob/user, datum/ui_state/state)
	if(user?.client && user.client == parent && parent.prefs == src && parent.mob == user)
		return UI_INTERACTIVE
	return UI_CLOSE

/datum/preferences/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "ClassSelection", "Class Selection")
		ui.set_autoupdate(FALSE)
		ui.open()

/datum/preferences/ui_data(mob/user)
	var/list/groups = list()
	var/list/data = list(
		"groups" = groups,
		"loading" = !length(SSjob?.occupations),
		"locked" = SSticker.job_change_locked,
		"jobless_role" = joblessrole,
		"last_class" = lastclass,
	)
	if(data["loading"])
		return data
	if(joblessrole != RETURNTOLOBBY && joblessrole != BERANDOMJOB)
		joblessrole = RETURNTOLOBBY
		data["jobless_role"] = joblessrole

	var/list/departments = list()
	for(var/datum/job/job in sortList(SSjob.occupations, GLOBAL_PROC_REF(cmp_job_display_asc)))
		if(!job.spawn_positions || (job.title in GLOB.villain_positions))
			continue
		var/department = SSjob.bitflag_to_department(job.department_flag, job.obsfuscated_job)
		if(!departments[department])
			departments[department] = list()
		var/list/jobs = departments[department]
		jobs += list(class_selection_row(user, job))
	for(var/department in departments)
		groups += list(list("name" = department, "jobs" = departments[department]))
	return data

/datum/preferences/proc/class_selection_row(mob/user, datum/job/job)
	var/rank = job.title
	var/used_name = job.display_title || rank
	if((pronouns == SHE_HER || pronouns == THEY_THEM_F) && job.f_title)
		used_name = job.f_title
	var/requirement = job_preference_requirement(user, job)
	var/list/row = list("id" = rank, "name" = used_name, "requirement" = requirement)
	if(rank == ROLE_WILD_FAMILIAR)
		row["opens_familiar_setup"] = TRUE
	if(requirement)
		return row

	var/priority = "Never"
	var/upper_level = 3
	var/lower_level = 1
	switch(job_preferences[rank])
		if(JP_HIGH)
			priority = "High"
			upper_level = 4
			lower_level = 2
			var/mob/dead/new_player/player = user
			if(istype(player))
				player.topjob = rank
		if(JP_MEDIUM)
			priority = "Medium"
			upper_level = 1
			lower_level = 3
		if(JP_LOW)
			priority = "Low"
			upper_level = 2
			lower_level = 4
	row["priority"] = priority
	row["raise"] = upper_level
	row["lower"] = lower_level
	row["description"] = job.tutorial
	row["slots"] = job.spawn_positions
	row["round_contrib_points"] = job.round_contrib_points
	row["has_details"] = job.class_setup_examine
	return row

/datum/preferences/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	var/mob/user = ui.user
	if(ui_status(user, state) != UI_INTERACTIVE)
		return FALSE
	switch(action)
		if("done")
			ui.close()
			ShowChoices(user, 4)
			return TRUE
		if("reset")
			ResetJobs()
			return TRUE
		if("jobless_role")
			joblessrole = joblessrole == RETURNTOLOBBY ? BERANDOMJOB : RETURNTOLOBBY
			return TRUE
		if("replay")
			ResetLastClass(user)
			return TRUE
		if("familiar_setup")
			if(isnewplayer(user))
				familiar_prefs?.fam_show_ui(user)
			return FALSE
		if("priority", "details", "ban_details")
			if(!istext(params["job"]) || !SSjob)
				return FALSE
			var/datum/job/job = SSjob.GetJob(params["job"])
			if(!job?.spawn_positions || (job.title in GLOB.villain_positions))
				return FALSE
			var/requirement = job_preference_requirement(user, job)
			if(action == "ban_details")
				if(requirement == "Banned")
					process_link(user, list("bancheck" = job.title))
				return FALSE
			if(requirement)
				return FALSE
			if(action == "details")
				if(job.class_setup_examine)
					job.open_class_preview(user)
				return FALSE
			if(SSticker.job_change_locked || !(params["level"] in list(1, 2, 3, 4)))
				return FALSE
			return UpdateJobPreference(user, job, params["level"])
	return FALSE

/datum/preferences/proc/job_preference_requirement(mob/user, datum/job/job)
	if(is_banned_from(user.ckey, job.title))
		return "Banned"
	var/remaining = job.required_playtime_remaining(user.client)
	if(remaining)
		return "Requires [get_exp_format(remaining)] more as [job.get_exp_req_type()]"
	if(!job.player_old_enough(user.client))
		return "Available in [job.available_in_days(user.client)] days"
	#ifdef USES_PQ
	if(!job.required && !isnull(job.min_pq) && get_playerquality(user.ckey) < job.min_pq)
		return "Min PQ: [job.min_pq]"
	#endif
	if(!job.required && !isnull(job.max_pq) && get_playerquality(user.ckey) > job.max_pq)
		return "Max PQ: [job.max_pq]"

	var/list/restrictions = list()
	if(length(job.virtue_restrictions))
		for(var/datum/virtue/chosen_virtue in list(virtue, virtuetwo, virtue_background))
			if(chosen_virtue.type in job.virtue_restrictions)
				restrictions |= chosen_virtue.name
	if(length(job.vice_restrictions))
		for(var/datum/charflaw/vice in list(vice1, vice2, vice3, vice4, vice5, vice6, charflaw))
			if(vice.type in job.vice_restrictions)
				restrictions |= vice.name
	if(length(restrictions))
		return "Restricted by [restrictions.Join(", ")]"

	var/mob/dead/new_player/player = parent?.mob
	if(istype(player))
		switch(player.IsJobUnavailable(job.title, latejoin = FALSE))
			if(JOB_AVAILABLE, JOB_UNAVAILABLE_SLOTFULL)
				return null
			if(JOB_UNAVAILABLE_RACE)
				return "Species restriction"
			if(JOB_UNAVAILABLE_PATRON)
				var/list/patron_names = list()
				for(var/patron_type in job.allowed_patrons)
					var/datum/patron/patron = GLOB.patronlist[patron_type]
					if(patron)
						patron_names |= patron.name
				if(length(patron_names))
					return "Patron restriction: [english_list(patron_names, and_text = " or ")]"
				return "Patron restriction"
			if(JOB_UNAVAILABLE_SEX)
				return "Sex restriction"
			if(JOB_UNAVAILABLE_AGE)
				return "Character age restriction"
			if(JOB_UNAVAILABLE_LASTCLASS)
				return "Played last round"
			else
				return "Unavailable"
	return null

/datum/preferences/proc/SetJobPreferenceLevel(datum/job/job, level)
	if (!job)
		return FALSE

	if (level == JP_HIGH) // to high
		//Set all other high to medium
		for(var/j in job_preferences)
			if(job_preferences[j] == JP_HIGH)
				job_preferences[j] = JP_MEDIUM
				//technically break here

	job_preferences[job.title] = level
	return TRUE

/datum/preferences/proc/UpdateJobPreference(mob/user, datum/job/job, desiredLvl)
	var/jpval = null
	switch(desiredLvl)
		if(3)
			jpval = JP_LOW
		if(2)
			jpval = JP_MEDIUM
		if(1)
			jpval = JP_HIGH

	#ifdef USES_PQ
	if(job.required && !isnull(job.min_pq) && (get_playerquality(user.ckey) < job.min_pq))
		if(job_preferences[job.title] == JP_LOW)
			jpval = null
		else
			var/used_name = job.display_title || job.title
			if((pronouns == SHE_HER || pronouns == THEY_THEM_F) && job.f_title)
				used_name = "[job.f_title]"
			to_chat(user, "<font color='red'>You have too low PQ for [used_name] (Min PQ: [job.min_pq]), you may only set it to low.</font>")
			jpval = JP_LOW
	#endif

	return SetJobPreferenceLevel(job, jpval)


/datum/preferences/proc/ResetJobs()
	job_preferences = list()

/datum/preferences/proc/ResetLastClass(mob/user)
	if(user.client?.prefs)
		if(!user.client.prefs.lastclass)
			return
	var/choice = tgalert(user, "Use 2 Triumphs to play as this class again?", "Reset LastPlayed", "Do It", "Cancel")
	if(choice == "Cancel")
		return
	if(!choice)
		return
	if(user.client?.prefs)
		if(user.client.prefs.lastclass)
			if(user.get_triumphs() < 2)
				to_chat(user, span_warning("I haven't TRIUMPHED enough."))
				return
			user.adjust_triumphs(-2)
			user.client.prefs.lastclass = null
			user.client.prefs.save_preferences()

/datum/preferences/proc/SetKeybinds(mob/user, return_to_prefs = null)
	if(!isnull(return_to_prefs))
		keybinds_return_to_prefs = !!return_to_prefs
	var/return_flag = keybinds_return_to_prefs ? 1 : 0
	var/list/dat = list()
	// Create an inverted list of keybindings -> key
	var/list/user_binds = list()
	for (var/key in key_bindings)
		for(var/kb_name in key_bindings[key])
			user_binds[kb_name] += list(key)

	var/list/kb_categories = list()
	// Group keybinds by category
	for (var/name in GLOB.keybindings_by_name)
		var/datum/keybinding/kb = GLOB.keybindings_by_name[name]
		kb_categories[kb.category] += list(kb)

	dat += "<style>label { display: inline-block; width: 200px; }</style><body>"

	dat += "<center><a href='?_src_=prefs;preference=keybinds;task=close;return_to_prefs=[return_flag]'>Done</a></center><br>"
	for (var/category in kb_categories)
		for (var/i in kb_categories[category])
			var/datum/keybinding/kb = i
			if(!length(user_binds[kb.name]))
				dat += "<label>[kb.full_name]</label> <a href ='?_src_=prefs;preference=keybinds;task=keybindings_capture;keybinding=[kb.name];old_key=["Unbound"]'>Unbound</a>"
//						var/list/default_keys = hotkeys ? kb.hotkey_keys : kb.classic_keys
//						if(LAZYLEN(default_keys))
//							dat += "| Default: [default_keys.Join(", ")]"
				dat += "<br>"
			else
				var/bound_key = user_binds[kb.name][1]
				dat += "<label>[kb.full_name]</label> <a href ='?_src_=prefs;preference=keybinds;task=keybindings_capture;keybinding=[kb.name];old_key=[bound_key]'>[bound_key]</a>"
				for(var/bound_key_index in 2 to length(user_binds[kb.name]))
					bound_key = user_binds[kb.name][bound_key_index]
					dat += " | <a href ='?_src_=prefs;preference=keybinds;task=keybindings_capture;keybinding=[kb.name];old_key=[bound_key]'>[bound_key]</a>"
				if(length(user_binds[kb.name]) < MAX_KEYS_PER_KEYBIND)
					dat += "| <a href ='?_src_=prefs;preference=keybinds;task=keybindings_capture;keybinding=[kb.name]'>Add Secondary</a>"
				dat += "<br>"

	dat += "<br><br>"
	dat += "<a href ='?_src_=prefs;preference=keybinds;task=keybindings_reset'>\[Reset to default\]</a>"
	dat += "</body>"

	var/datum/browser/noclose/popup = new(user, "keybind_setup", "<div align='center'>Keybinds</div>", 600, 600) //no reason not to reuse the occupation window, as it's cleaner that way
	popup.set_window_options("can_close=0")
	popup.set_content(dat.Join())
	popup.open(FALSE)

/datum/preferences/proc/SetAntag(mob/user)
	var/list/dat = list(
		"<p>Opt in for round-start picks or mid-round lotteries. Gnoll and Dragon toggles opt you into replacement polls. Sign up for regular slots in the lobby's <b>Villains</b> menu.</p>",
		"<p>Click a role name to see what it plays like and which subroles it offers.</p>",
		"<center><a href='?_src_=prefs;preference=antag;task=close'>Done</a></center>",
	)
	var/antag_banned = is_banned_from(user.ckey, ROLE_SYNDICATE)
	var/days_remaining = !antag_banned && CONFIG_GET(flag/use_age_restriction_for_jobs) ? get_remaining_days(user.client) : 0
	if(antag_banned)
		dat += "<font color=red><b>I am banned from antagonist roles.</b></font><br>"
		be_special = list()

	dat += "<table style='width:100%'>"
	for(var/role in GLOB.special_roles_rogue)
		var/role_href = url_encode(role)
		dat += "<tr><td style='vertical-align:top'><details><summary style='cursor:pointer'><b>[html_encode(capitalize(role))]</b></summary>[villain_selection_details(role)]</details></td>"
		dat += "<td style='width:1%; white-space:nowrap; text-align:right; vertical-align:top'>"
		if(antag_banned || is_banned_from(user.ckey, role))
			var/ban_role = antag_banned ? url_encode(ROLE_SYNDICATE) : role_href
			dat += "<a href='?_src_=prefs;bancheck=[ban_role]'>BANNED</a>"
		else if(days_remaining && ispath(GLOB.special_roles_rogue[role]))
			dat += "<font color=red>\[IN [days_remaining] DAYS]</font>"
		else
			dat += "<a href='?_src_=prefs;preference=antag;task=be_special;be_special_type=[role_href]'>[(role in be_special) ? "Enabled" : "Disabled"]</a>"
		dat += "</td></tr>"
	dat += "</table>"

	var/datum/browser/noclose/popup = new(user, "antag_setup", "<div align='center'>Villain Selection</div>", 450, 510)
	popup.set_window_options("can_close=0")
	popup.set_content(dat.Join())
	popup.open(FALSE)

/proc/divine_event_god_types()
	var/static/list/gods = subtypesof(/datum/patron/divine) + subtypesof(/datum/patron/inhumen) + list(/datum/patron/old_god)
	return gods

/datum/preferences/proc/show_storyteller_selection(mob/user)
	var/list/dat = list("<p>Choose which gods can select you for God's Chosen quests and Divine Interventions.</p>")
	dat += "<table style='width:100%'>"
	for(var/god_type in divine_event_god_types())
		var/datum/patron/god = GLOB.patronlist[god_type]
		if(!god)
			continue
		var/god_href = url_encode("[god_type]")
		dat += "<tr><td>[god.name]</td><td style='text-align:right'><a href='?_src_=prefs;preference=storyteller_selection;task=toggle;god=[god_href]'>[(god_type in disabled_divine_event_gods) ? "Disabled" : "Enabled"]</a></td></tr>"
	dat += "</table><br><center><a href='?_src_=prefs;preference=storyteller_selection;task=close'>Done</a></center>"

	var/datum/browser/noclose/popup = new(user, "storyteller_selection", "<div align='center'>Storyteller Selection</div>", 380, 680)
	popup.set_window_options("can_close=0")
	popup.set_content(dat.Join())
	popup.open(FALSE)

/datum/preferences/proc/toggle_villain_selection(mob/user, role)
	var/antagonist_type = GLOB.special_roles_rogue[role]
	if(!antagonist_type || is_banned_from(user.ckey, list(ROLE_SYNDICATE, role)))
		return
	if(ispath(antagonist_type) && CONFIG_GET(flag/use_age_restriction_for_jobs) && get_remaining_days(user.client))
		return
	if(role in be_special)
		be_special -= role
	else
		be_special += role

/datum/preferences/proc/villain_selection_details(role)
	var/static/list/roles_with_job_details = list(ROLE_GNOLL, ROLE_DRAGON, ROLE_ASSASSIN)
	var/static/list/variants = list(
		ROLE_ASPIRANT = list(/datum/antagonist/aspirant/supporter, /datum/antagonist/aspirant/loyalist),
		ROLE_WEREWOLF = list(/datum/antagonist/werewolf/lesser),
	)
	var/datum/antagonist/antagonist = GLOB.special_roles_rogue[role]
	var/datum/job/job
	if(role in roles_with_job_details)
		job = SSjob.GetJob(role)
	var/description = initial(antagonist.role_selection_intro)
	if(!description && job)
		description = job.tutorial
	var/list/info = list()
	if(description)
		info += "<p>[description]</p>"
	if(job)
		var/list/subclass_names = list()
		for(var/class_type in job.get_all_subclass_types())
			var/datum/advclass/subclass = SSrole_class_handler.classes_by_type[class_type]
			if(subclass)
				subclass_names += html_encode(subclass.name)
		if(length(subclass_names))
			info += "<p><b>Subclasses</b><br>[subclass_names.Join(", ")]<br><a href='?src=[REF(job)];explainjob=1'>View subclass details</a></p>"
	var/list/variant_names = list()
	for(var/variant_type in variants[role])
		var/datum/antagonist/variant = variant_type
		variant_names += html_encode(initial(variant.name))
	if(length(variant_names))
		info += "<p><b>Subroles</b><br>[variant_names.Join(", ")]</p>"
	return info.Join()


/datum/preferences/Topic(href, href_list, hsrc)			//yeah, gotta do this I guess..
	. = ..()
	if(usr?.client != parent)
		return
	if(href_list["close"])
		var/client/C = usr.client
		if(C)
			C.clear_character_previews()
	switch(href_list["preference"])
		if("origin_cancel")
			usr << browse(null, "window=origin_info")
		if("origin_view", "origin_select")
			if(href_list["slot"] != "[default_slot]")
				usr << browse(null, "window=origin_info")
				usr << browse(null, "window=origin_map")
				return
			select_origin(usr, href_list["type"], href_list["preference"] == "origin_view")

/// Both the origin map's direct links and preference links use the same checked selection path.
/datum/preferences/proc/select_origin(mob/user, type_text, preview_only = FALSE)
	if(!ismob(user) || QDELETED(user) || !user.client || user.client != parent || parent.prefs != src || parent.mob != user)
		return FALSE
	if(!istext(type_text))
		return FALSE
	var/chosen_type = text2path(type_text)
	if(!ispath(chosen_type, /datum/origin) || !(chosen_type in GLOB.origins))
		return FALSE
	var/datum/origin/chosen_origin = GLOB.origins[chosen_type]
	if(!istype(chosen_origin))
		return FALSE
	if(preview_only)
		open_origin_info(user, chosen_origin)
		return TRUE
	user << browse(null, "window=origin_info")
	origin = chosen_origin
	save_character()
	to_chat(user, "<b>Origin: [html_encode(chosen_origin.name)]</b><br><b>Region Traits</b>[chosen_origin.get_traits_html()]", type = MESSAGE_TYPE_INFO)
	user << browse(null, "window=origin_map")
	ShowChoices(user)
	return TRUE

/datum/preferences/proc/edit_roleplay_ad(mob/user)
	if(!ismob(user) || !user.client || user.client != parent)
		return FALSE
	if(mark_character_sheet_feature_seen("roleplay_ad"))
		refresh_character_sheet_if_open(user)
	var/client/ad_client = user.client
	to_chat(user, span_notice("For a temporary ad, open OOC > Roleplay Board and choose Set temporary ad."))
	var/ad_slot = default_slot
	var/generation = character_gallery_generation
	var/list/ad = prompt_roleplay_ad(user, "Your ad posts whenever this character spawns. Saving updates your current listing too. Leave blank to clear both. Click a name or View Examine on the board to inspect a character.", "Permanent roleplay ad", roleplay_ad, roleplay_ad_tags)
	if(!ad)
		return FALSE
	if(!ad_client || QDELETED(user) || user.client != ad_client || ad_client.mob != user || ad_client.prefs != src)
		return FALSE
	if(default_slot != ad_slot || generation != character_gallery_generation)
		to_chat(user, span_warning("Your character slot changed. Reopen the roleplay ad editor for the character you want to edit."))
		return FALSE
	var/previous_ad = roleplay_ad
	var/previous_tags = roleplay_ad_tags
	roleplay_ad = ad["text"]
	roleplay_ad_tags = ad["tags"]
	if(!save_character())
		roleplay_ad = previous_ad
		roleplay_ad_tags = previous_tags
		to_chat(user, span_warning("Could not confirm that your roleplay ad was saved."))
		return FALSE
	if(ishuman(user))
		var/mob/living/carbon/human/actor = user
		var/mob/living/carbon/human/H = actor.get_shapeshift_owner()
		if(H && H.roleplay_ad_form == GALLERY_FORM_CHARACTER && H.roleplay_ad_slot == ad_slot && H.roleplay_ad_owner == parent?.ckey)
			H.roleplay_ad = roleplay_ad
			H.roleplay_ad_tags = roleplay_ad_tags
			H.publish_roleplay_ad()
	to_chat(user, span_notice(roleplay_ad ? "Roleplay ad saved." : "Saved roleplay ad cleared."))
	return TRUE

/datum/preferences/proc/edit_antagonist_secret(mob/user)
	var/client/editor = user?.client
	if(!editor || editor != parent || editor.prefs != src)
		return
	if(mark_character_sheet_feature_seen("antagonist_secrets"))
		refresh_character_sheet_if_open(user)
	var/edit_revision = ++antagonist_secret_edit_revision
	var/audience = tgui_input_list(user, "Who should know this secret?", "Secrets", GLOB.antagonist_secret_roles.Copy(), window_height = 420)
	if(!(audience in GLOB.antagonist_secret_roles) || QDELETED(user) || user.client != editor || editor.prefs != src || edit_revision != antagonist_secret_edit_revision)
		return

	var/instructions = "Only [audience] characters can recall this secret when they examine you."
	switch(audience)
		if("Assassin")
			instructions = "Assassins can recall this secret when you are on their hit list."
		if("Dreamwalker")
			instructions = "A Dreamwalker can recall this secret while they have you marked."
		if("Gnoll")
			instructions = "Gnolls can recall this secret when you are marked as hunted quarry."
	var/new_secret = tgui_input_text(user, "[instructions] Give them a short roleplay hook. You can write this as an out-of-character (OOC) note. Leave this blank to clear it.", "[audience] Secret", antagonist_secrets?[audience], max_length = MAX_ANTAGONIST_SECRET_LENGTH, multiline = TRUE, encode = FALSE, bigmodal = TRUE, count_unicode_characters = TRUE)
	if(!istext(new_secret) || QDELETED(user) || user.client != editor || editor.prefs != src || edit_revision != antagonist_secret_edit_revision)
		return
	new_secret = trim(new_secret)
	if(length_char(new_secret) > MAX_ANTAGONIST_SECRET_LENGTH)
		to_chat(user, span_warning("Secrets can be up to [MAX_ANTAGONIST_SECRET_LENGTH] characters."))
		return
	if(length(new_secret))
		LAZYSET(antagonist_secrets, audience, new_secret)
	else
		LAZYREMOVE(antagonist_secrets, audience)
	to_chat(user, span_notice("Secret updated. Save your character to keep the change."))

/datum/preferences/proc/get_voice_pack_preview_clip()
	var/datum/voicepack/pack
	var/pack_type = GLOB.voice_packs_list[voice_pack]
	if(ispath(pack_type, /datum/voicepack))
		pack = new pack_type()
	else
		var/use_feminine_voice = voice_type ? voice_type != VOICE_TYPE_MASC : gender == FEMALE
		var/default_pack = pref_species?.soundpack_m
		if(use_feminine_voice && pref_species?.soundpack_f)
			default_pack = pref_species.soundpack_f
		if(istype(default_pack, /datum/voicepack))
			pack = default_pack
		else if(ispath(default_pack, /datum/voicepack))
			pack = new default_pack()
		else
			pack = use_feminine_voice ? new /datum/voicepack/female : new /datum/voicepack/male

	var/static/list/common_samples = list("laugh", "chuckle", "sigh", "grumble", "gasp", "groan", "pain", "moan", "painmoan", "whimper")
	var/static/list/signature_samples = list(
		/datum/voicepack/female/elf = "hmm",
		/datum/voicepack/female/harpy = "trill",
		/datum/voicepack/male/harpy = "trill",
		/datum/voicepack/female/tabaxi = "meow",
		/datum/voicepack/male/tabaxi = "meow",
		/datum/voicepack/female/rotman = "idle",
		/datum/voicepack/male/rotman = "idle",
		/datum/voicepack/werewolf = "idle",
	)
	var/list/samples = common_samples.Copy()
	var/signature_sample = signature_samples[pack.type]
	if(signature_sample && !(signature_sample in samples))
		samples += signature_sample
	shuffle_inplace(samples)
	var/modifier = age == AGE_OLD ? "old" : null
	for(var/emote in samples)
		var/clip = pack.get_sound(emote, modifier)
		if(islist(clip))
			clip = length(clip) ? pick(clip) : null
		if(isfile(clip))
			return clip
	return null

/datum/preferences/proc/preview_voice_pack(mob/user)
	if(!user?.client || user.client != parent || !COOLDOWN_FINISHED(src, voice_pack_preview))
		return
	COOLDOWN_START(src, voice_pack_preview, 0.5 SECONDS)
	var/clip = get_voice_pack_preview_clip()
	if(!isfile(clip))
		return
	var/sound/sample = sound(clip, wait = 0, channel = CHANNEL_VOICE_PACK_PREVIEW, volume = at_overall(mastervol) * 0.7)
	sample.frequency = clamp(isnum(voice_pitch) && voice_pitch ? voice_pitch : 1, MIN_VOICE_PITCH, MAX_VOICE_PITCH)
	SEND_SOUND(parent, sample)

/datum/preferences/proc/process_link(mob/user, list/href_list)
	if(href_list["preference"] == "voicepack_preview")
		preview_voice_pack(user)
		return
	if(href_list["preference"] == "dismiss_toggles_intro")
		if(user?.client == parent && mark_character_sheet_feature_seen("content_toggles"))
			refresh_character_sheet_if_open(user)
		return
	if(href_list["preference"] == "dismiss_getting_started")
		if(user?.client == parent)
			dismiss_getting_started()
		return
	if(href_list["preference"] == "dismiss_vice_onboarding")
		finish_vice_onboarding(user)
		return
	if(href_list["preference"] == "dismiss_sheet_feature")
		dismiss_character_sheet_feature(user, href_list["feature"])
		return
	if(href_list["preference"] == "sheet_section")
		if(!user?.client || user.client != parent)
			return
		var/section = href_list["section"]
		var/expanded = href_list["expanded"]
		if(istext(section) && (section in open_categories) && (expanded == "1" || expanded == "0"))
			open_categories[section] = (expanded == "1")
		return
	if(href_list["preference"] == "preview_size")
		if(!user?.client || user.client != parent || !(href_list["enlarged"] in list("0", "1")))
			return
		preview_enlarged = href_list["enlarged"] == "1"
		if(!parent.resize_character_previews(preview_enlarged))
			update_preview_icon()
		user << output(preview_enlarged ? "1" : "0", "preferences_browser:updatePreviewSize")
		return
	if(href_list["bancheck"])
		var/list/ban_details = is_banned_from_with_details(user.ckey, user.client.address, user.client.computer_id, href_list["bancheck"])
		var/admin = FALSE
		if(GLOB.admin_datums[user.ckey] || GLOB.deadmins[user.ckey])
			admin = TRUE
		for(var/i in ban_details)
			if(admin && !text2num(i["applies_to_admins"]))
				continue
			ban_details = i
			break //we only want to get the most recent ban's details
		if(ban_details && ban_details.len)
			var/expires = "This is a permanent ban."
			if(ban_details["expiration_time"])
				expires = " The ban is for [DisplayTimeText(text2num(ban_details["duration"]) MINUTES)] and expires on [ban_details["expiration_time"]] (server time)."
			to_chat(user, span_danger("You, or another user of this computer or connection ([ban_details["key"]]) is banned from playing [href_list["bancheck"]].<br>The ban reason is: [ban_details["reason"]]<br>This ban (BanID #[ban_details["id"]]) was applied by [ban_details["admin_key"]] on [ban_details["bantime"]] during round ID [ban_details["round_id"]].<br>[expires]"))
			return
	if(href_list["preference"] == "job")
		ui_interact(user)
		return TRUE

	else if(href_list["preference"] == "antag")
		switch(href_list["task"])
			if("close")
				user << browse(null, "window=antag_setup")
				ShowChoices(user)
			if("be_special")
				toggle_villain_selection(user, href_list["be_special_type"])
				SetAntag(user)
			if("update")
				SetAntag(user)
			else
				SetAntag(user)
	else if(href_list["preference"] == "storyteller_selection")
		if(!user?.client || user.client != parent || parent.prefs != src)
			return
		switch(href_list["task"])
			if("close")
				user << browse(null, "window=storyteller_selection")
			if("toggle")
				var/god_type = text2path(href_list["god"])
				if(!(god_type in divine_event_god_types()))
					return
				if(god_type in disabled_divine_event_gods)
					disabled_divine_event_gods -= god_type
				else
					disabled_divine_event_gods += god_type
				save_preferences()
				show_storyteller_selection(user)
			if("menu")
				show_storyteller_selection(user)
		return TRUE
	else if(href_list["preference"] == "tgui_ui_prefs")
		tgui_pref = !tgui_pref
	else if(href_list["preference"] == "triumphs")
		user.show_triumphs_list()

	else if(href_list["preference"] == "playerquality")
		check_pq_menu(user.ckey)

	else if(href_list["preference"] == "agevet")
		if(!user.check_agevet())
			to_chat(usr, span_info("- You are a whitelisted player with full access to the server's features. If you'd also like to show others that you've been <b>AGE-VERIFIED</b> with a censored ID, you can open a ticket in Azure Peak's <b>#vet-here</b> channel. Note that this is a purely optional process, and - besides awarding a special header for your flavortext - doesn't affect you in any other way."))
		else
			to_chat(usr, span_love("- You have been successfully <b>AGE-VERIFIED!</b>"))

	else if(href_list["preference"] == "family_board")
		if(!family_menu)
			family_menu = new(src)
		family_menu.handle_topic(user, href_list)
		family_menu.show(user)
		return
	else if(href_list["preference"] == "culinary")
		show_culinary_ui(user)
		return
	else if(href_list["preference"] == "markings")
		ShowMarkings(user)
		return
	else if(href_list["preference"] == "descriptors")
		show_descriptors_ui(user)
		return

	else if(href_list["preference"] == "customizers")
		if(mark_character_sheet_feature_seen("revenant_customization"))
			refresh_character_sheet_if_open(user)
		ShowCustomizers(user)
		return
	else if(href_list["preference"] == "origin_reset")
		if(origin)
			origin = null
			save_character()
			user << browse(null, "window=origin_info")
			user << browse(null, "window=origin_map")
			ShowChoices(user)
		return
	else if(href_list["preference"] == "origin_select")
		select_origin(user, href_list["type"])
		return
	else if(href_list["preference"] == "triumph_buy_menu")
		SStriumphs.startup_triumphs_menu(user.client)

	else if(href_list["preference"] == "toggles")
		user.client?.toggle_options_menu()
		return

	else if(href_list["preference"] == "keybinds")
		switch(href_list["task"])
			if("close")
				user << browse(null, "window=keybind_setup")
				if(text2num(href_list["return_to_prefs"]) || keybinds_return_to_prefs)
					ShowChoices(user)
			if("menu")
				SetKeybinds(user, TRUE)
			if("update")
				SetKeybinds(user)
			if("keybindings_capture")
				var/datum/keybinding/kb = GLOB.keybindings_by_name[href_list["keybinding"]]
				var/old_key = href_list["old_key"]
				CaptureKeybinding(user, kb, old_key)
				return

			if("keybindings_set")
				var/kb_name = href_list["keybinding"]
				if(!kb_name)
					user << browse(null, "window=capturekeypress")
					SetKeybinds(user)
					return

				var/clear_key = text2num(href_list["clear_key"])
				var/old_key = href_list["old_key"]
				if(clear_key)
					if(key_bindings[old_key])
						key_bindings[old_key] -= kb_name
						if(!length(key_bindings[old_key]))
							key_bindings -= old_key
					user << browse(null, "window=capturekeypress")
					save_preferences()
					SetKeybinds(user)
					return

				var/new_key = uppertext(href_list["key"])
				var/AltMod = text2num(href_list["alt"]) ? "Alt" : ""
				var/CtrlMod = text2num(href_list["ctrl"]) ? "Ctrl" : ""
				var/ShiftMod = text2num(href_list["shift"]) ? "Shift" : ""
				var/numpad = text2num(href_list["numpad"]) ? "Numpad" : ""
				// var/key_code = text2num(href_list["key_code"])

				if(GLOB._kbMap[new_key])
					new_key = GLOB._kbMap[new_key]

				var/full_key
				switch(new_key)
					if("Alt")
						full_key = "[new_key][CtrlMod][ShiftMod]"
					if("Ctrl")
						full_key = "[AltMod][new_key][ShiftMod]"
					if("Shift")
						full_key = "[AltMod][CtrlMod][new_key]"
					else
						full_key = "[AltMod][CtrlMod][ShiftMod][numpad][new_key]"
				if(key_bindings[old_key])
					key_bindings[old_key] -= kb_name
					if(!length(key_bindings[old_key]))
						key_bindings -= old_key
				key_bindings[full_key] += list(kb_name)
				key_bindings[full_key] = sortList(key_bindings[full_key])

				user << browse(null, "window=capturekeypress")
				user.client.update_movement_keys()
				save_preferences()
				SetKeybinds(user)

			if("keybindings_reset")
				var/choice = tgalert(user, "Do you really want to reset your keybindings?", "Setup keybindings", "Do It", "Cancel")
				if(choice == "Cancel")
					SetKeybinds(user)
					return
				hotkeys = (choice == "Do It")
				key_bindings = (hotkeys) ? deepCopyList(GLOB.hotkey_keybinding_list_by_key) : deepCopyList(GLOB.classic_keybinding_list_by_key)
				user.client.update_movement_keys()
				SetKeybinds(user)
			else
				SetKeybinds(user)
		return TRUE

	switch(href_list["task"])
		if("change_customizer")
			handle_customizer_topic(user, href_list)
			ShowChoices(user)
			ShowCustomizers(user)
			return
		if("change_marking")
			handle_body_markings_topic(user, href_list)
			ShowChoices(user)
			ShowMarkings(user)
			return
		if("change_descriptor")
			handle_descriptors_topic(user, href_list)
			show_descriptors_ui(user)
			return
		if("change_culinary_preferences")
			handle_culinary_topic(user, href_list)
			show_culinary_ui(user)
			return
		if("random")
			switch(href_list["preference"])
				if("name")
					real_name = pref_species.random_name(gender,1)
				if("age")
					age = pick(pref_species.possible_ages)
				if("eyes")
					eye_color = random_eye_color()
				if("s_tone")
					var/list/skins = pref_species.get_skin_list()
					skin_tone = skins[pick(skins)]
				if("species")
					random_species()
				if("bag")
					backpack = pick(GLOB.backpacklist)
				if("suit")
					jumpsuit_style = PREF_SUIT
				if("all")
					random_character(gender, FALSE, FALSE)

		if("input")

			if(href_list["preference"] in GLOB.preferences_custom_names)
				ask_for_custom_name(user,href_list["preference"])

			switch(href_list["preference"])
				if("ghostform")
					if(unlock_content)
						var/new_form = input(user, "Thanks for supporting BYOND - Choose your ghostly form:","Thanks for supporting BYOND",null) as null|anything in GLOB.ghost_forms
						if(new_form)
							ghost_form = new_form
				if("ghostorbit")
					if(unlock_content)
						var/new_orbit = input(user, "Thanks for supporting BYOND - Choose your ghostly orbit:","Thanks for supporting BYOND", null) as null|anything in GLOB.ghost_orbits
						if(new_orbit)
							ghost_orbit = new_orbit

				if("ghostaccs")
					var/new_ghost_accs = alert("Do you want your ghost to show full accessories where possible, hide accessories but still use the directional sprites where possible, or also ignore the directions and stick to the default sprites?",,GHOST_ACCS_FULL_NAME, GHOST_ACCS_DIR_NAME, GHOST_ACCS_NONE_NAME)
					switch(new_ghost_accs)
						if(GHOST_ACCS_FULL_NAME)
							ghost_accs = GHOST_ACCS_FULL
						if(GHOST_ACCS_DIR_NAME)
							ghost_accs = GHOST_ACCS_DIR
						if(GHOST_ACCS_NONE_NAME)
							ghost_accs = GHOST_ACCS_NONE

				if("ghostothers")
					var/new_ghost_others = alert("Do you want the ghosts of others to show up as their own setting, as their default sprites or always as the default white ghost?",,GHOST_OTHERS_THEIR_SETTING_NAME, GHOST_OTHERS_DEFAULT_SPRITE_NAME, GHOST_OTHERS_SIMPLE_NAME)
					switch(new_ghost_others)
						if(GHOST_OTHERS_THEIR_SETTING_NAME)
							ghost_others = GHOST_OTHERS_THEIR_SETTING
						if(GHOST_OTHERS_DEFAULT_SPRITE_NAME)
							ghost_others = GHOST_OTHERS_DEFAULT_SPRITE
						if(GHOST_OTHERS_SIMPLE_NAME)
							ghost_others = GHOST_OTHERS_SIMPLE

				if("name")
					var/new_name = tgui_input_text(user, "The name of this vessel?", "IDENTITY", real_name, encode = FALSE)
					if(new_name)
						new_name = reject_bad_name(new_name)
						if(new_name)
							real_name = new_name
						else
							to_chat(user, "<font color='red'>Invalid name. Your name should be at least 2 and at most [MAX_NAME_LEN] characters long. It may only contain the characters A-Z, a-z, -, ', . and ,.</font>")

				if("nickname")
					var/new_name = tgui_input_text(user, "Choose your character's nickname (For Highlighting):", "NICKNAME", nickname, encode = FALSE)
					if(new_name)
						new_name = reject_bad_name(new_name)
						if(new_name)
							nickname = new_name
						else
							to_chat(user, "<font color='red'>Invalid name. Your name should be at least 2 and at most [MAX_NAME_LEN] characters long. It may only contain the characters A-Z, a-z, -, ', . and ,.</font>")

				if("subclassoutfit")
					var/list/choices = list("None")
					var/datum/job/highest_pref = get_highest_priority_job()
					if(isnull(highest_pref))
						to_chat(user, "<b>I don't have a Class set to High!</b>")
					if(length(highest_pref?.job_subclasses))
						for(var/adv in highest_pref.job_subclasses)
							var/datum/advclass/advref = SSrole_class_handler.classes_by_type[adv]
							if(advref)
								choices[advref.name] = advref
					if(length(choices))
						var/new_choice = input(user, "Choose an outfit preview:", "Outfit Preview")  as anything in choices|null
						if(new_choice && new_choice != "None")
							preview_subclass = choices[new_choice]
							update_preview_icon()
						else
							preview_subclass = null
							update_preview_icon(jobOnly = TRUE)

//				if("age")
//					var/new_age = input(user, "Choose your character's age:\n([AGE_MIN]-[AGE_MAX])", "Years Dead") as num|null
//					if(new_age)
//						age = max(min( round(text2num(new_age)), AGE_MAX),AGE_MIN)

				if("age")
					var/new_age = tgui_input_list(user, "Choose your character's age (18-[pref_species.max_age])", "YILS LIVED", pref_species.possible_ages)
					if(new_age)
						age = new_age
						var/list/hairs
						if((age == AGE_OLD) && (OLDGREY in pref_species.species_traits))
							hairs = pref_species.get_oldhc_list()
						else
							hairs = pref_species.get_hairc_list()
						hair_color = hairs[pick(hairs)]
						facial_hair_color = hair_color
						// LETHALSTONE EDIT: let players know what this shit does stats-wise
						switch (age)
							if (AGE_ADULT)
								to_chat(user, "You preside in your 'prime', whatever this may be, and gain no bonus nor endure any penalty for your time spent alive.")
							if (AGE_MIDDLEAGED)
								to_chat(user, "Muscles ache and joints begin to slow as Aeon's grasp begins to settle upon your shoulders. (-1 SPD, +1 WIL, +1 FOR)")
							if (AGE_OLD)
								to_chat(user, "In a place as lethal as PSYDONIA, the elderly are all but marvels... or beneficiaries of the habitually privileged. (-1 STR, -2 SPE, -1 PER, -2 CON, +3 INT, +1 FOR)")
						// LETHALSTONE EDIT END
						ResetJobs()
						to_chat(user, "<font color='red'>Classes reset.</font>")

				// LETHALSTONE EDIT: add pronouns
				if ("pronouns")
					var pronouns_input = tgui_input_list(user, "Choose your character's pronouns", "PRONOUNS", GLOB.pronouns_list)
					if(pronouns_input)
						pronouns = pronouns_input
						ResetJobs()
						to_chat(user, "<font color='red'>Your character's pronouns are now [pronouns].</font>")
						to_chat(user, "<font color='red'><b>Your classes have been reset.</b></font>")

				// LETHALSTONE EDIT: add voice type selection
				if ("voicetype")
					var voicetype_input = tgui_input_list(user, "Choose your character's voice type", "VOICE TYPE", GLOB.voice_types_list)
					if(voicetype_input)
						voice_type = voicetype_input
						to_chat(user, "<font color='red'>Your character will now vocalize with a [LOWER_TEXT(voice_type)] affect.</font>")

				if ("voicepack")
					var/voicepack_input = tgui_input_list(user, "Choose your character's emote voice pack", "VOICE PACK", GLOB.voice_packs_list)
					if(voicepack_input)
						voice_pack = voicepack_input
						if(voicepack_input != "Default")
							to_chat(user, span_red("<font color='red'>Your character will now audibly emote with a [LOWER_TEXT(voicepack_input)] affect.") + span_notice("<br>This will override your Voice Identity and Class-specific voice packs.</font>"))
						else
							to_chat(user, "<font color='red'>Your character will now audibly emote in accordance to their Voice Identity and any Racial / Class-specific voice packs.</font>")

				if("taur_type")
					var/list/species_taur_list = pref_species.get_taur_list()
					if(!LAZYLEN(species_taur_list))
						taur_type = null
						to_chat(user, span_bad("There are no available taur bodies for this species."))
						return

					var/taur_notice_dismissed = FALSE
					if(character_sheet_feature_is_new("digitigrade_big_legs"))
						taur_notice_dismissed = mark_character_sheet_feature_seen("digitigrade_big_legs")
					if(mark_character_sheet_feature_seen("revenant_customization"))
						taur_notice_dismissed = TRUE
					if(taur_notice_dismissed)
						refresh_character_sheet_if_open(user)

					var/list/taur_selection
					if(pref_species.forced_taur)
						taur_selection = list()
					else
						taur_selection = list("None")

					for(var/obj/item/bodypart/taur/tt as anything in pref_species.get_taur_list())
						taur_selection[tt::name] = tt

					var/datum/species/editing_species = pref_species
					var/editing_slot = default_slot
					var/help_text = "A taur's legs and feet share one limb with [/obj/item/bodypart/taur::max_damage] base health. If it is disabled, both legs stop working."
					var/new_taur_type = tgui_input_list(user, "Choose your character's taur body.", "TAUR BODY", taur_selection, description = help_text)
					if(!user?.client || user.client != parent || pref_species != editing_species || default_slot != editing_slot)
						return
					if(!new_taur_type)
						return

					if(new_taur_type == "None")
						taur_type = null
					else
						taur_type = taur_selection[new_taur_type]
					validate_customizer_entries()

					var/obj/item/bodypart/taur/tt = taur_type
					to_chat(user, span_red("Your character now has [tt ? tt::name : "no taurtype."]."))

				if("origin")
					open_origin_map(user)
					return

				// Backgrounds are their own free pick: same list as GLOB.virtues, filtered down to the
				// background subtypes that are actually pickable for this character.
				if("background")
					var/list/background_choices = list()
					for(var/path as anything in GLOB.virtues)
						var/datum/virtue/B = GLOB.virtues[path]
						if(!istype(B, /datum/virtue/background) || istype(B, /datum/virtue/background/none))
							continue
						if(!B.name || B.unlisted || B.retired)
							continue
						if(length(pref_species.restricted_virtues) && (B.type in pref_species.restricted_virtues))
							continue
						background_choices[B.name] = B
					var/background_choice = tgui_input_list(user, "What was my lyfe before?", "BACKGROUND (LOADOUTS PLACED WITHIN THY STASH)", background_choices, option_details = get_customization_picker_details(background_choices))
					if(background_choice)
						virtue_background = background_choices[background_choice]
						to_chat(user, process_virtue_text(virtue_background))
					return

				if("faith")
					var/list/faiths_named = list()
					for(var/path as anything in GLOB.preference_faiths)
						var/datum/faith/faith = GLOB.faithlist[path]
						if(!faith.name)
							continue
						faiths_named[faith.name] = faith
					var/faith_input = tgui_input_list(user, "The world rots. Which truth you bear?", "FAITH", faiths_named)
					if(faith_input)
						var/datum/faith/faith = faiths_named[faith_input]
						var/faith_info = "Background: [faith.desc]<br><br>"
						faith_info += "<font color='#c58cff'>Likely Worshippers: [faith.worshippers]</font>"
						to_chat(user, fieldset_block("Faith: [faith.name]", faith_info, "faithdesc_block"))
						selected_patron = GLOB.patronlist[faith.godhead] || GLOB.patronlist[pick(GLOB.patrons_by_faith[faith_input])]

				if("patron")
					var/list/patrons_named = list()
					for(var/path as anything in GLOB.patrons_by_faith[selected_patron?.associated_faith || initial(default_patron.associated_faith)])
						var/datum/patron/patron = GLOB.patronlist[path]
						if(!patron.name)
							continue
						if(patron.disabled_patron)
							continue
						patrons_named[patron.name] = patron
					var/god_input = tgui_input_list(user, "The first amongst many.", "PATRON", patrons_named)
					if(god_input)
						selected_patron = patrons_named[god_input]
						var/patron_info = "<font color='#FFA500'>Domain: [selected_patron.domain]</font><br><br>"
						patron_info += "Background: [selected_patron.desc]<br><br>"
						patron_info += "<font color='#c58cff'>Likely Worshippers: [selected_patron.worshippers]</font><br>"
						patron_info += "<font color='white'>Considers these to be VIRTUES: [selected_patron.virtues]</font><br>"
						patron_info += "<font color='red'>Considers these to be SINS: [selected_patron.sins]</font>"
						to_chat(user, fieldset_block("Patron: [selected_patron.name]", patron_info, "patrondesc_block"))

				if("polytheism")
					var/list/polytheism_deities = list("NONE")
					for(var/datum/patron/patron as anything in GLOB.patronlist)
						if(!patron.name)
							continue
						if(patron.disabled_patron)
							continue
						if(patron.type == /datum/patron/godless) // lol
							continue
						polytheism_deities[patron.name] = patron
					var/polytheist = tgui_input_list(user, "Some will worship more than one. Will you?", "FAITH", polytheism_deities)
					if(polytheist == "NONE")
						polytheist_patron = null
					else if(polytheist)
						polytheist_patron = polytheism_deities[polytheist]

				if("combat_music") // if u change shit here look at /client/verb/combat_music() too
					if(!combat_music_helptext_shown)
						to_chat(user, span_notice("<span class='bold'>Combat Music Override</span>\n") + \
						"Options other than \"Default\" override whatever the game dynamically sets for you, \
						which is influenced by your job class, villain status, or certain events.\n\
						You can change this later through \"Combat Mode Music\" in the Options tab.\"</span>")
						combat_music_helptext_shown = TRUE
					var/client/C = user?.client
					if(!C)
						return
					var/datum/combat_music/selected_track = C.pick_combat_music_with_listen(
						"To you, the Signal sounds like:",
						"COMBAT MUSIC",
						combat_music?.name,
					)
					if(selected_track)
						combat_music = selected_track
						to_chat(user, span_notice("Selected track: <b>[selected_track.name]</b>."))
						if(combat_music.desc)
							to_chat(user, "<i>[combat_music.desc]</i>")
						if(combat_music.credits)
							to_chat(user, span_info("Song name: <b>[combat_music.credits]</b>"))

				if("bdetail")
					var/list/loly = list("Not yet.","Work in progress.","Don't click me.","Stop clicking this.","Nope.","Be patient.","Sooner or later.")
					to_chat(user, "<font color='red'>[pick(loly)]</font>")
					return

				if("voice")
					var/new_voice = input(user, "Choose your character's voice color:", "Character Preference", format_hex_color(voice_color)) as color|null
					if(new_voice)
						if(color_hex2num(new_voice) < 230)
							to_chat(user, "<font color='red'>This voice color is too dark for mortals.</font>")
							return
						voice_color = sanitize_hexcolor(new_voice)

				if("extra_language")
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
						/datum/language/merar
					)
					var/list/choices = list("None")
					var/list/reserved = get_intellectual_language_paths()
					for(var/language in selectable_languages)
						if((language in pref_species.languages) || (language in reserved))
							continue
						var/datum/language/a_language = new language()
						choices[a_language.name] = language

					var/chosen_language = tgui_input_list(user, "Choose your character's extra language:", "EXTRA LANGUAGE", choices)
					if(chosen_language)
						if(chosen_language == "None")
							extra_language = "None"
						else
							extra_language = choices[chosen_language]


				if("race_title")
					var/list/titles = pref_species.race_titles
					var/list/choices = list("None")
					for(var/A in titles)
						if(A == pref_species.languages)
							continue
						choices += list(A)
					if(user?.client)
						var/result = tgui_input_list(user, "What do they call your kind?", "RACE TITLE", choices)

						if(result)
							if(result == "None")
								selected_title = "None"
							else
								selected_title = result

				if("voice_pitch")
					var/new_voice_pitch = tgui_input_number(user, "Choose your character's voice pitch ([MIN_VOICE_PITCH] to [MAX_VOICE_PITCH], lower is deeper):", "Voice Pitch", 1, 1.35, 0.8, round_value = FALSE)
					if(new_voice_pitch)
						if(new_voice_pitch < MIN_VOICE_PITCH || new_voice_pitch > MAX_VOICE_PITCH)
							to_chat(user, "<font color='red'>Value must be between [MIN_VOICE_PITCH] and [MAX_VOICE_PITCH].</font>")
							return
						voice_pitch = new_voice_pitch

				if("barksound")
					var/new_bark = pick_vocal_bark(user, "Character Preference")
					if(new_bark)
						bark_id = new_bark
						var/datum/bark/B = GLOB.bark_list[bark_id] //Now we need sanitization to take into account bark-specific min/max values
						bark_speed = round(clamp(bark_speed, initial(B.minspeed), initial(B.maxspeed)), 1)
						bark_pitch = clamp(bark_pitch, initial(B.minpitch), initial(B.maxpitch))
						bark_variance = clamp(bark_variance, initial(B.minvariance), initial(B.maxvariance))

				if("barkspeed")
					var/datum/bark/B = GLOB.bark_list[bark_id]
					var/borkset = input(user, "Choose your desired bark speed (Higher is slower, lower is faster). Min: [initial(B.minspeed)]. Max: [initial(B.maxspeed)]", "Character Preference") as null|num
					if(!isnull(borkset))
						bark_speed = round(clamp(borkset, initial(B.minspeed), initial(B.maxspeed)), 1)

				if("barkpitch")
					var/datum/bark/B = GLOB.bark_list[bark_id]
					var/borkset = input(user, "Choose your desired baseline bark pitch. Min: [initial(B.minpitch)]. Max: [initial(B.maxpitch)]", "Character Preference") as null|num
					if(!isnull(borkset))
						bark_pitch = clamp(borkset, initial(B.minpitch), initial(B.maxpitch))

				if("barkvary")
					var/datum/bark/B = GLOB.bark_list[bark_id]
					var/borkset = input(user, "Choose your desired baseline bark pitch. Min: [initial(B.minvariance)]. Max: [initial(B.maxvariance)]", "Character Preference") as null|num
					if(!isnull(borkset))
						bark_variance = clamp(borkset, initial(B.minvariance), initial(B.maxvariance))

				if("barkpreview")
					preview_vocal_bark(user, bark_id, bark_speed, bark_pitch, bark_variance)

				if("highlight_color")
					var/new_color = color_pick_sanitized(user, "Choose your character's nickname highlight color:", "Character Preference", format_hex_color(highlight_color || initial(highlight_color)))
					if(new_color)
						highlight_color = sanitize_hexcolor(new_color)

				if("legacyhelp")
					var/list/dat = list()
					dat += "This slot was around since before major Flavortext / OOC changes.<br>"
					dat += "Due to this, it's been grandfathered in to keep its old profile layout and formatting, including html.<br>"
					dat += "If you wish to keep it as it is, <b>you cannot edit it anymore.</b><br><br>"
					dat += "ANY edit (Even pressing OK on an unchanged Flavortext / OOC notes) will <font color ='red'><b>irreversibly</b></font> override all html, and remove the legacy status of the slot.<br>"
					dat += "There are no exceptions. Have fun!"
					dat += "(You can still add an OOC Extra)"
					var/datum/browser/popup = new(user, "Legacy Help", nwidth = 450, nheight = 250)
					popup.set_content(dat.Join())
					popup.open(FALSE)
				if("formathelp")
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
					dat += "Minimum Flavortext: <b>[MINIMUM_FLAVOR_TEXT]</b> characters.<br>"
					dat += "Minimum OOC Notes: <b>[MINIMUM_OOC_NOTES]</b> characters."
					var/datum/browser/popup = new(user, "Formatting Help", nwidth = 400, nheight = 350)
					popup.set_content(dat.Join())
					popup.open(FALSE)
				if("skin_color_ref_list")
					var/list/dat = list()
					dat +="Skin color codes reference list<br>"
					dat += "<br>"
					for(var/tone in pref_species.get_skin_list_tooltip())
						dat += "[tone]<br>"
					var/datum/browser/popup = new(user, "Formatting Help", nwidth = 400, nheight = 450)
					popup.set_content(dat.Join())
					popup.open(FALSE)
				if("flavortext")
					skip_preview = FALSE
					to_chat(user, "<span class='notice'>["<span class='bold'>Flavortext should not include nonphysical nonsensory attributes such as backstory or the character's internal thoughts.</span>"]</span>")
					var/new_flavortext = tgui_input_text(user, "Input your character description:", "Flavortext", flavortext, multiline = TRUE,  encode = FALSE, bigmodal = TRUE)
					if(isnull(new_flavortext))
						return
					var/previous_flavor_label = flavor_text_label()
					if(new_flavortext == "")
						flavortext = null
					else
						flavortext = new_flavortext
						to_chat(user, "<span class='notice'>Successfully updated flavortext</span>")
						log_game("[user] has set their flavortext'.")
					if(slot_randomized)
						skip_preview = TRUE
						ShowChoices(user)
						return 1
					var/current_flavor_label = flavor_text_label()
					if(current_flavor_label != previous_flavor_label && current_tab == 0)
						send_byjax(user, "preferences_browser", "preferences_flavortext_label", current_flavor_label)
					return 1
				if("ooc_notes")
					to_chat(user, "<span class='notice'>["<span class='bold'>OOC notes should be used for roleplay hooks and general information about your character.</span>"]</span>")
					var/new_ooc_notes = tgui_input_text(user, "Input your OOC preferences:", "OOC notes", ooc_notes, multiline = TRUE,  encode = FALSE, bigmodal = TRUE)
					if(new_ooc_notes == null)
						return
					if(new_ooc_notes == "")
						ooc_notes = null
						ShowChoices(user)
						return
					ooc_notes = new_ooc_notes
					to_chat(user, "<span class='notice'>Successfully updated OOC notes.</span>")
					log_game("[user] has set their OOC notes'.")

				if("rumour")
					to_chat(user, span_notice("Rumours are things others might know, or think they know about you, they don't necessarily have to be precise, or even true. But remember that they can provide a hint to another player on how to interact with, or even think about your character.\n<b>Avoid explicit bodily descriptions, though rumors like \"sleeps around a lot\" are fine.</b>"))
					var/new_rumour = tgui_input_text(user, "Input rumours about your character: (400 Character Limit)", "Rumours", rumour, multiline = TRUE, encode = FALSE, bigmodal = TRUE)
					if(new_rumour == null)
						return
					if(new_rumour == "")
						rumour = null
						ShowChoices(user)
						return
					if(length(new_rumour) > 750)
						to_chat(user, span_warning("Rumours cannot exceed 750 characters."))
						ShowChoices(user)
						return
					rumour = new_rumour
					to_chat(user, span_notice("Successfully updated Rumours"))
					log_game("[user] has set their rumour'.")

				if("gossip")
					to_chat(user, span_notice("Gossip is rumours spread around, and known only in Noble circles, only other well-born individuals are aware of it. Gossip, similarly to standard rumours does not need to be precise or true, but remember that it can provide hints and avenues for other Nobles to interact with, and judge your Character.\n<b>Avoid explicit bodily descriptions, though rumors like \"sleeps around a lot\" are fine.</b>"))
					var/new_gossip = tgui_input_text(user, "Input noble gossip about your character: (400 Character Limit)", "Noble Gossip", noble_gossip, multiline = TRUE, encode = FALSE, bigmodal = TRUE)
					if(new_gossip == null)
						return
					if(new_gossip == "")
						noble_gossip = null
						ShowChoices(user)
						return
					if(length(new_gossip) > 750)
						to_chat(user, span_notice("Noble gossip cannot exceed 750 characters."))
						ShowChoices(user)
						return
					noble_gossip = new_gossip
					to_chat(user, span_notice("Successfully updated Noble Gossip"))
					log_game("[user] has set their noble gossip'.")

				if("antagonist_secret")
					edit_antagonist_secret(user)

				if("antagonist_secret_preview")
					var/secret_preview = format_antagonist_secrets(antagonist_secrets)
					var/datum/browser/noclose/popup = new(user, "antagonist_secrets_preview", "Secrets Preview", 480, 300)
					popup.set_content(length(secret_preview) ? secret_preview : "You have no secrets set.")
					popup.open(FALSE)
					return

				if("nsfwflavortext")
					skip_preview = FALSE
					to_chat(user, "<span class='notice'>["<span class='bold'>NSFW Flavortext can be used for setting things like body descriptions and other physical details that may be conisdered explicit.</span>"]</span>")
					to_chat(user, "<font color = '#d6d6d6'>Leave blank to clear.</font>")
					var/new_nsfwflavortext = tgui_input_text(user, "Input your character description:", "NSFW Flavortext", nsfwflavortext, multiline = TRUE,  encode = FALSE, bigmodal = TRUE)
					if(new_nsfwflavortext == null)
						return
					if(new_nsfwflavortext == "")
						nsfwflavortext = null
						to_chat(user, "<span class='notice'>Successfully deleted NSFW Flavor Text.</span>")
					else
						nsfwflavortext = new_nsfwflavortext
						to_chat(user, "<span class='notice'>Successfully updated NSFW flavortext</span>")
						log_game("[user] has set their NSFW flavortext'.")
					if(slot_randomized)
						skip_preview = TRUE
						ShowChoices(user)
					return 1
				if("erpprefs")
					to_chat(user, "<span class='notice'>["<span class='bold'>Erotic Roleplay preferences. If you put 'anything goes' or 'no limits' here, do not be surprised if people take you up on it.</span>"]</span>")
					to_chat(user, "<font color = '#d6d6d6'>Leave blank to clear.</font>")
					var/new_erpprefs = tgui_input_text(user, "Input your preferences:", "ERP Preferences", erpprefs, multiline = TRUE,  encode = FALSE, bigmodal = TRUE)
					if(new_erpprefs == null)
						return
					if(new_erpprefs == "")
						new_erpprefs = null
						erpprefs = null
						to_chat(user, "<span class='notice'>Successfully deleted ERP preferences.</span>")
						ShowChoices(user)
						return
					erpprefs = new_erpprefs
					to_chat(user, "<span class='notice'>Successfully updated ERP Preferences.</span>")
					log_game("[user] has set their ERP preferences'.")

				if("ooc_preview")
					open_examine_preview(user, GALLERY_FORM_CHARACTER)
					return

				if("character_gallery")
					skip_preview = FALSE
					open_character_gallery(user, GALLERY_FORM_CHARACTER)
					return

				if("rumour_preview")
					var/msg = ""
					if(rumour && length(rumour))
						var/rumour_display = rumour
						rumour_display = html_encode(rumour_display)
						rumour_display = parsemarkdown_basic(rumour_display, hyperlink = TRUE)
						msg += "<b>You recall what you heard around Town about [real_name]...</b><br>[rumour_display]"
					if(length(noble_gossip))
						if(msg)
							msg += "<br><br>"
						var/gossip_display = noble_gossip
						gossip_display = html_encode(gossip_display)
						gossip_display = parsemarkdown_basic(gossip_display, hyperlink = TRUE)
						msg += "<b>You recall what the other Blue-bloods hushed about [real_name]...</b><br>[gossip_display]"
					if(msg)
						to_chat(user, "<span class='info'>[msg]</span>")

				if("ooc_extra")
					to_chat(user, "<span class='notice'>Add a link from a suitable host (catbox, etc) to an mp3 to embed in your flavor text.</span>")
					to_chat(user, "<span class='notice'>If the song doesn't  play properly, ensure that it's a direct link that opens properly in a browser.</span>")
					to_chat(user, "<font color = '#d6d6d6'>Leave blank to clear your current song.</font>")
					to_chat(user, "<font color ='red'>Abuse of this will get you banned.</font>")
					var/new_extra_link = tgui_input_text(user, "Input the accessory link (https, hosts: catbox):", "Song URL", ooc_extra, encode = FALSE)
					if(new_extra_link == null)
						return
					if(new_extra_link == "")
						new_extra_link = null
						ooc_extra = null
						to_chat(user, "<span class='notice'>Successfully deleted OOC Extra.</span>")
						ShowChoices(user)
						return
					var/static/list/valid_extensions = list("mp3")
					if(!valid_headshot_link(user, new_extra_link, FALSE, valid_extensions))
						new_extra_link = null
						ShowChoices(user)
						return

					var/list/value_split = splittext(new_extra_link, ".")

					// extension will always be the last entry
					var/extension = value_split[length(value_split)]
					if((extension in valid_extensions))
						ooc_extra = new_extra_link
						to_chat(user, "<span class='notice'>Successfully updated Song URL.</span>")
						log_game("[user] has set their Song URL to '[ooc_extra]'.")

				if("change_artist")
					var/new_artist = tgui_input_text(user, "Input your song's artist:", "Song Artist", song_artist,  encode = FALSE)
					if(new_artist == null)
						return
					if(new_artist == "")
						ShowChoices(user)
						return
					song_artist = new_artist
					to_chat(user, "<span class='notice'>Successfully updated song artist.</span>")
					log_game("[user] has set their song artist.")

				if("change_title")
					var/new_title = tgui_input_text(user, "Input your song's title (Character limit is [MAX_SONG_TITLE_LENGTH]):", "Song title", song_title,  encode = FALSE, max_length = MAX_SONG_TITLE_LENGTH)
					if(new_title== null)
						return
					if(new_title == "")
						ShowChoices(user)
						return
					song_title = new_title
					to_chat(user, "<span class='notice'>Successfully updated song title.</span>")
					log_game("[user] has set their song title.")

				if("familiar_prefs")
					familiar_prefs.fam_show_ui(user)

				if("gnoll_prefs")
					gnoll_prefs.gnoll_show_ui(user)

				if("dragon_customization")
					var/datum/preferences/form_customization/dragon/form = get_form_customization(/datum/preferences/form_customization/dragon)
					form.show_champion_form(user)
				if("werewolf_customization")
					var/datum/preferences/form_customization/werewolf/form = get_form_customization(/datum/preferences/form_customization/werewolf)
					form.show_champion_form(user)

				if("species")
					var/list/species = list()
					for(var/A in GLOB.roundstart_races)
						var/datum/species/race = GLOB.species_list[A]
						race = new race()
						if(user.client)
							if(race.patreon_req > user.client.patreonlevel())
								continue
						else
							continue
						species += race

					species = sortNames(species)

					var/result = tgui_input_list(user, "By what shape are you bound?", "RACE", species)

					if(result)
						set_new_race(result, user)

				if("update_mutant_colors")
					update_mutant_colors = !update_mutant_colors

				if("mutant_skin")
					if(pref_species.mutant_skin_option)
						mutant_skin = !mutant_skin
						try_update_mutant_colors()

				if("dnr")
					dnr_pref = !dnr_pref

				if("charflaw")
					var/list/coom = GLOB.character_flaws.Copy()
					for(var/choice in coom.Copy())
						if(vice_conflicts_with_species(coom[choice], pref_species))
							coom -= choice
					var/result = tgui_input_list(user, "What burden will you bear?", "FLAWS",coom)
					if(result)
						result = coom[result]
						if(vice_conflicts_with_species(result, pref_species))
							return
						var/datum/charflaw/C = new result()
						charflaw = C
						if(charflaw.desc)
							to_chat(user, "<span class='info'>[charflaw.desc]</span>")

				if("vices_menu")
					open_vices_menu(user)
					return

				if("race_bonus_select")
					if(length(pref_species.custom_selection))
						var/choice = tgui_input_list(user, "What has fate blessed your race with?", "BONUS", pref_species.custom_selection)
						if(choice)
							race_bonus = pref_species.custom_selection[choice]

				if("body_center_offset")
					if(!user?.client || user.client != parent)
						return
					mark_character_sheet_feature_seen("sprite_offset")
					features["body_center_offset"] = next_sprite_center_mode(features["body_center_offset"])
					if(!parent.update_character_preview_center(features["body_center_offset"]))
						update_preview_icon()
					user << output(sprite_center_mode_name(features["body_center_offset"]), "preferences_browser:updateBodyCenterOffset")
					return

				if("body_size")
					var/new_body_size = tgui_input_number(user, "Choose your desired sprite size:\n([BODY_SIZE_MIN*100]%-[BODY_SIZE_MAX*100]%), Warning: May make your character look distorted", "Character Preference", features["body_size"]*100)
					if(new_body_size)
						new_body_size = clamp(new_body_size * 0.01, BODY_SIZE_MIN, BODY_SIZE_MAX)
						features["body_size"] = new_body_size

				if("taur_color")
					var/new_taur_color = color_pick_sanitized(user, "Choose your character's taur color:", "Character Preference", "#"+taur_color)
					if(new_taur_color)
						taur_color = sanitize_hexcolor(new_taur_color)

				if("taur_markings")
					var/new_taur_markings = color_pick_sanitized(user, "Choose your character's taur markings color:", "Character Preference", "#"+taur_markings)
					if(new_taur_markings)
						taur_markings = sanitize_hexcolor(new_taur_markings)

				if("taur_tertiary")
					var/new_taur_tertiary = color_pick_sanitized(user, "Choose your character's taur tertiary markings color:", "Character Preference", "#"+taur_tertiary)
					if(new_taur_tertiary)
						taur_tertiary = sanitize_hexcolor(new_taur_tertiary)

				if("mutant_color")
					var/new_mutantcolor = color_pick_sanitized(user, "Choose your character's mutant #1 color:", "Character Preference","#"+features["mcolor"])
					if(new_mutantcolor)

						features["mcolor"] = sanitize_hexcolor(new_mutantcolor)
						try_update_mutant_colors()

				if("mutant_color2")
					var/new_mutantcolor = color_pick_sanitized(user, "Choose your character's mutant #2 color:", "Character Preference","#"+features["mcolor2"])
					if(new_mutantcolor)
						features["mcolor2"] = sanitize_hexcolor(new_mutantcolor)
						try_update_mutant_colors()

				if("mutant_color3")
					var/new_mutantcolor = color_pick_sanitized(user, "Choose your character's mutant #3 color:", "Character Preference","#"+features["mcolor3"])
					if(new_mutantcolor)
						features["mcolor3"] = sanitize_hexcolor(new_mutantcolor)
						try_update_mutant_colors()

				if("skin_choice_pick")
					var/prompt = alert(user, "Choose skin/scales color",, "Custom", "Predefined")
					if(prompt == "Custom")
						var/new_mutantcolor = color_pick_sanitized(user, "Choose your character's skin/scale color:", "Character Preference","#"+features["mcolor"])
						if(new_mutantcolor)
							features["mcolor"] = sanitize_hexcolor(new_mutantcolor)
							try_update_mutant_colors()
					if(prompt == "Predefined")
						var/listy = pref_species.get_skin_list()
						var/new_mutantcolor = input(user, "Choose your character's skin tone:", "Sun")  as null|anything in listy
						if(new_mutantcolor)
							features["mcolor"] = listy[new_mutantcolor]
							try_update_mutant_colors()

/*
				if("color_ethereal")
					var/new_etherealcolor = input(user, "Choose your ethereal color", "Character Preference") as null|anything in GLOB.color_list_ethereal
					if(new_etherealcolor)
						features["ethcolor"] = GLOB.color_list_ethereal[new_etherealcolor]

				if("legs")
					var/new_legs
					new_legs = input(user, "Choose your character's legs:", "Character Preference") as null|anything in GLOB.legs_list
					if(new_legs)
						features["legs"] = new_legs
*/
				if("s_tone")
					var/listy = pref_species.get_skin_list()
					var/new_s_tone = tgui_input_list(user, "Choose your character's skin tone:", "SKINTONE", listy)
					if(new_s_tone)
						skin_tone = listy[new_s_tone]
						try_update_mutant_colors()

				if("charflaw")
					var/selectedflaw
					var/list/available_flaws = GLOB.character_flaws.Copy()
					for(var/choice in available_flaws.Copy())
						if(vice_conflicts_with_species(available_flaws[choice], pref_species))
							available_flaws -= choice
					selectedflaw = tgui_input_list(user, "Choose your character's flaw:", "FLAWS", available_flaws)
					if(selectedflaw)
						if(vice_conflicts_with_species(GLOB.character_flaws[selectedflaw], pref_species))
							return
						charflaw = GLOB.character_flaws[selectedflaw]
						charflaw = new charflaw()
						if(charflaw.desc)
							to_chat(user, span_info("[charflaw.desc]"))

				if("char_accent")
					var/selectedaccent = tgui_input_list(user, "Choose your character's accent:", "Character Preference", GLOB.character_accents)
					if(selectedaccent)
						char_accent = selectedaccent
						var/test_message = "Hello friend, yes this is good. My Lord rides through the Duchy with servants and soldiers; the captain and sergeant guard the church while archers and cavalry hold the north road. My sword and shield are sharp, the water flows refreshingly, and we thank the Duke before saying goodbye."
						var/preview = apply_accent_preview(selectedaccent, test_message)
						var/preview_text
						if(preview)
							preview_text = "[preview]"
						else
							preview_text = "[test_message] (this accent uses no text replacements)"

						var/list/accent_preview_spans = GLOB.accent_spans?[selectedaccent]
						if(accent_preview_spans?.len)
							var/accent_preview_span = accent_preview_spans[1]
							if(accent_preview_span)
								preview_text = "<span class='[accent_preview_span]'>[preview_text]</span>"

						to_chat(user, span_info("<b>[selectedaccent] Preview:</b> [preview_text]"))

				if("char_mannerism")
					var/selected_mannerism = tgui_input_list(user, "Choose your character's speech mannerism:", "Character Preference", GLOB.character_mannerisms)
					if(selected_mannerism)
						char_mannerism = selected_mannerism
						var/test_message = "Hello friend, yes this is good. My Lord rides through the Duchy with servants and soldiers; the captain and sergeant guard the church while archers and cavalry hold the north road. My sword and shield are sharp, the water flows refreshingly, and we thank the Duke before saying goodbye."
						var/accent_preview = apply_accent_preview(char_accent, test_message)
						var/preview_message = accent_preview ? "[accent_preview]" : test_message
						var/preview_text = apply_mannerism_preview(selected_mannerism, preview_message)

						var/list/accent_preview_spans = GLOB.accent_spans?[char_accent]
						if(accent_preview_spans?.len)
							var/accent_preview_span = accent_preview_spans[1]
							if(accent_preview_span)
								preview_text = "<span class='[accent_preview_span]'>[preview_text]</span>"

						to_chat(user, span_info("<b>[selected_mannerism] Preview:</b> [preview_text]"))

				if("ooccolor")
					var/new_ooccolor = color_pick_sanitized(user, "Choose your OOC colour:", "Game Preference",ooccolor)
					if(new_ooccolor)
						ooccolor = new_ooccolor

				if("asaycolor")
					var/new_asaycolor = color_pick_sanitized(user, "Choose your ASAY color:", "Game Preference",asaycolor)
					if(new_asaycolor)
						asaycolor = new_asaycolor

				if("bag")
					var/new_backpack = input(user, "Choose your character's style of bag:", "Character Preference")  as null|anything in GLOB.backpacklist
					if(new_backpack)
						backpack = new_backpack

				if("suit")
					if(jumpsuit_style == PREF_SUIT)
						jumpsuit_style = PREF_SUIT
					else
						jumpsuit_style = PREF_SUIT

				if("uplink_loc")
					var/new_loc = input(user, "Choose your character's traitor uplink spawn location:", "Character Preference") as null|anything in GLOB.uplink_spawn_loc_list
					if(new_loc)
						uplink_spawn_loc = new_loc

				if("ai_core_icon")
					var/ai_core_icon = input(user, "Choose your preferred AI core display screen:", "AI Core Display Screen Selection") as null|anything in GLOB.ai_core_display_screens
					if(ai_core_icon)
						preferred_ai_core_display = ai_core_icon

				if("sec_dept")
					var/department = input(user, "Choose your preferred security department:", "Security Departments") as null|anything in GLOB.security_depts_prefs
					if(department)
						prefered_security_department = department

				if ("clientfps")
					var/desiredfps = input(user, "Choose your desired fps. (0 = synced with server tick rate (currently:[world.fps]))", "Character Preference", clientfps)  as null|num
					if (!isnull(desiredfps))
						clientfps = desiredfps
						parent.fps = desiredfps
				if("ui")
					var/pickedui = input(user, "Choose your UI style.", "Character Preference", UI_style)  as null|anything in sortList(GLOB.available_ui_styles)
					if(pickedui)
						UI_style = "Rogue"
						if (parent && parent.mob && parent.mob.hud_used)
							parent.mob.hud_used.update_ui_style(ui_style2icon(UI_style, src))
				if("pda_style")
					var/pickedPDAStyle = input(user, "Choose your PDA style.", "Character Preference", pda_style)  as null|anything in GLOB.pda_styles
					if(pickedPDAStyle)
						pda_style = pickedPDAStyle
				if("pda_color")
					var/pickedPDAColor = input(user, "Choose your PDA Interface color.", "Character Preference", pda_color) as color|null
					if(pickedPDAColor)
						pda_color = pickedPDAColor

				if("phobia")
					var/phobiaType = input(user, "What are you scared of?", "Character Preference", phobia) as null|anything in SStraumas.phobia_types
					if(phobiaType)
						phobia = phobiaType

		else
			switch(href_list["preference"])
				if("publicity")
					if(unlock_content)
						toggles ^= MEMBER_PUBLIC
				if ("max_chat_length")
					var/desiredlength = input(user, "Choose the max character length of shown Runechat messages. Valid range is 1 to [CHAT_MESSAGE_MAX_LENGTH] (default: [initial(max_chat_length)]))", "Character Preference", max_chat_length)  as null|num
					if (!isnull(desiredlength))
						max_chat_length = clamp(desiredlength, 1, CHAT_MESSAGE_MAX_LENGTH)
				if("gender")
					var/pickedGender = "male"
					if(gender == "male")
						pickedGender = "female"
					if(pickedGender && pickedGender != gender)
						gender = pickedGender
						to_chat(user, "<font color='red'>Your character will now use a [friendlyGenders[pickedGender]] sprite.</font>")
						//random_character(gender)
					genderize_customizer_entries()
				if("domhand")
					if(domhand == 1)
						domhand = 2
					else
						domhand = 1
				//Setspouse is part of the family subsystem. It will check existing families for this character and attempt to place you in this family.
				//Gender_choice is part of the family subsytem. It will check existing families members with the same preference of this character and attempt to place you in this family.
				if("gender_choice")
					// If pronouns are neutral, lock to ANY_GENDER
					if(pronouns == THEY_THEM || pronouns == IT_ITS)
						to_chat(user, span_warning("With neutral pronouns, you may only choose [ANY_GENDER]."))
						gender_choice = ANY_GENDER
					else
						var/list/gender_choice_option_list = list(ANY_GENDER, SAME_GENDER, DIFFERENT_GENDER)
						var/new_gender_choice  = tgui_input_list(user, "SELECT YOUR HERO'S PREFERENCE", "TO LOVE AND TO CHERISH", gender_choice_option_list, gender_choice)
						if(new_gender_choice)
							gender_choice = new_gender_choice
				if("hotkeys")
					hotkeys = !hotkeys
					if(hotkeys)
						winset(user, null, "input.focus=true command=activeInput input.background-color=[COLOR_INPUT_ENABLED]  input.text-color = #EEEEEE")
					else
						winset(user, null, "input.focus=true command=activeInput input.background-color=[COLOR_INPUT_DISABLED]  input.text-color = #ad9eb4")

				if("keybindings_capture")
					var/datum/keybinding/kb = GLOB.keybindings_by_name[href_list["keybinding"]]
					var/old_key = href_list["old_key"]
					CaptureKeybinding(user, kb, old_key)
					return

				if("keybindings_set")
					var/kb_name = href_list["keybinding"]
					if(!kb_name)
						user << browse(null, "window=capturekeypress")
						ShowChoices(user, 3)
						return

					var/clear_key = text2num(href_list["clear_key"])
					var/old_key = href_list["old_key"]
					if(clear_key)
						if(key_bindings[old_key])
							key_bindings[old_key] -= kb_name
							if(!length(key_bindings[old_key]))
								key_bindings -= old_key
						user << browse(null, "window=capturekeypress")
						save_preferences()
						ShowChoices(user, 3)
						return

					var/new_key = uppertext(href_list["key"])
					var/AltMod = text2num(href_list["alt"]) ? "Alt" : ""
					var/CtrlMod = text2num(href_list["ctrl"]) ? "Ctrl" : ""
					var/ShiftMod = text2num(href_list["shift"]) ? "Shift" : ""
					var/numpad = text2num(href_list["numpad"]) ? "Numpad" : ""
					// var/key_code = text2num(href_list["key_code"])

					if(GLOB._kbMap[new_key])
						new_key = GLOB._kbMap[new_key]

					var/full_key
					switch(new_key)
						if("Alt")
							full_key = "[new_key][CtrlMod][ShiftMod]"
						if("Ctrl")
							full_key = "[AltMod][new_key][ShiftMod]"
						if("Shift")
							full_key = "[AltMod][CtrlMod][new_key]"
						else
							full_key = "[AltMod][CtrlMod][ShiftMod][numpad][new_key]"
					if(key_bindings[old_key])
						key_bindings[old_key] -= kb_name
						if(!length(key_bindings[old_key]))
							key_bindings -= old_key
					key_bindings[full_key] += list(kb_name)
					key_bindings[full_key] = sortList(key_bindings[full_key])

					user << browse(null, "window=capturekeypress")
					user.client.update_movement_keys()
					save_preferences()

				if("keybindings_reset")
					var/choice = tgalert(user, "Would you prefer 'hotkey' or 'classic' defaults?", "Setup keybindings", "Hotkey", "Classic", "Cancel")
					if(choice == "Cancel")
						ShowChoices(user)
						return
					hotkeys = (choice == "Hotkey")
					key_bindings = (hotkeys) ? deepCopyList(GLOB.hotkey_keybinding_list_by_key) : deepCopyList(GLOB.classic_keybinding_list_by_key)
					user.client.update_movement_keys()
				if("chat_on_map")
					chat_on_map = !chat_on_map
				if("see_chat_non_mob")
					see_chat_non_mob = !see_chat_non_mob
				if("action_buttons")
					buttons_locked = !buttons_locked
				if("tgui_fancy")
					tgui_fancy = !tgui_fancy
				if("tgui_lock")
					tgui_lock = !tgui_lock
				if("tgui_theme")
					setTguiStyle(user)
				if("parchment_skin")
					cycle_parchment_skin()
				if("winflash")
					windowflashing = !windowflashing

				//here lies the badmins
				if("hear_adminhelps")
					user.client.toggleadminhelpsound()
				if("hear_prayers")
					user.client.toggle_prayer_sound()
				if("announce_login")
					user.client.toggleannouncelogin()
				if("combohud_lighting")
					toggles ^= COMBOHUD_LIGHTING
				if("toggle_radio_chatter")
					user.client.toggle_hear_radio()
				if("toggle_prayers")
					user.client.toggleprayers()
				if("toggle_deadmin_always")
					toggles ^= DEADMIN_ALWAYS
				if("toggle_deadmin_antag")
					toggles ^= DEADMIN_ANTAGONIST
				if("toggle_deadmin_head")
					toggles ^= DEADMIN_POSITION_HEAD


				if("be_special")
					var/be_special_type = href_list["be_special_type"]
					if(be_special_type in be_special)
						be_special -= be_special_type
					else
						be_special += be_special_type

				if("toggle_random")
					var/random_type = href_list["random_type"]
					if(randomise[random_type])
						randomise -= random_type
					else
						randomise[random_type] = TRUE

				if("hear_midis")
					toggles ^= SOUND_MIDI

				if("lobby_music")
					toggles ^= SOUND_LOBBY
					if((toggles & SOUND_LOBBY) && user.client && isnewplayer(user))
						user.client.playtitlemusic()
					else
						user.stop_sound_channel(CHANNEL_LOBBYMUSIC)

/* 				if("ghost_ears")
					chat_toggles ^= CHAT_GHOSTEARS

				if("ghost_sight")
					chat_toggles ^= CHAT_GHOSTSIGHT

				if("ghost_whispers")
					chat_toggles ^= CHAT_GHOSTWHISPER

				if("ghost_radio")
					chat_toggles ^= CHAT_GHOSTRADIO

				if("ghost_pda")
					chat_toggles ^= CHAT_GHOSTPDA */

				if("income_pings")
					chat_toggles ^= CHAT_BANKCARD

				if("pull_requests")
					chat_toggles ^= CHAT_PULLR

				if("allow_midround_antag")
					toggles ^= MIDROUND_ANTAG

				if("parallaxup")
					parallax = WRAP(parallax + 1, PARALLAX_INSANE, PARALLAX_DISABLE + 1)
					if (parent && parent.mob && parent.mob.hud_used)
						parent.mob.hud_used.update_parallax_pref(parent.mob)

				if("parallaxdown")
					parallax = WRAP(parallax - 1, PARALLAX_INSANE, PARALLAX_DISABLE + 1)
					if (parent && parent.mob && parent.mob.hud_used)
						parent.mob.hud_used.update_parallax_pref(parent.mob)

				if("ambientocclusion")
					ambientocclusion = !ambientocclusion
					parent?.mob?.refresh_world_planes()

				if("auto_fit_viewport")
					auto_fit_viewport = !auto_fit_viewport
					if(auto_fit_viewport && parent)
						parent.fit_viewport()

				if("widescreenpref")
					widescreenpref = !widescreenpref
					user.client.change_view(CONFIG_GET(string/default_view))

				if("schizo_voice")
					toggles ^= SCHIZO_VOICE
					if(toggles & SCHIZO_VOICE)
						to_chat(user, "<span class='warning'>You are now a voice.\n\
										As a voice, you will receive meditations from players asking about game mechanics!\n\
										Good voices will be rewarded with PQ for answering meditations, while bad ones are punished at the discretion of The Management.</span>")
					else
						to_chat(user, span_warning("You are no longer a voice."))

				if("close_prefs")
					winshow(user, "preferencess_window", FALSE)
					user << browse(null, "window=preferences_browser")
					return

				if("migrants")
					migrant.show_ui()
					return

				if("manifest")
					parent.view_actors_manifest()
					return

				if("observe")
					if(is_banned_from(user.ckey, "Observer"))
						to_chat(user, span_danger("You are banned from observing."))
						return
					var/mob/dead/new_player/P = user
					P.make_me_an_observer()
					return

				if("finished")
					user << browse(null, "window=latechoices") //closes late choices window
					user << browse(null, "window=playersetup") //closes the player setup window
					user << browse(null, "window=preferences") //closes job selection
					SStgui.close_user_uis(user, src)
					user << browse(null, "window=latechoices") //closes late job selection
					migrant.hide_ui() // Closes migrant menu

					SStriumphs.remove_triumph_buy_menu(user.client)

					winshow(user, "preferencess_window", FALSE)
					user << browse(null, "window=preferences_browser")
					user << browse(null, "window=lobby_window")
					return

				if("preview_erect_state")
					switch(preview_erect_state)
						if(ERECT_STATE_NONE)
							preview_erect_state = ERECT_STATE_PARTIAL
						if(ERECT_STATE_PARTIAL)
							preview_erect_state = ERECT_STATE_HARD
						else
							preview_erect_state = ERECT_STATE_NONE

				if("save")
					if(savefile_ready(user, "saving"))
						COOLDOWN_START(src, savefile_cooldown, SAVEFILE_COOLDOWN_TIME)
						if(current_tab == 0)
							// Only replace the layout when all four known sections have valid states.
							var/list/visible_sections = list()
							for(var/key in open_categories)
								var/state = href_list["sheet_[key]"]
								if(state == "0" || state == "1")
									visible_sections[key] = (state == "1")
							if(visible_sections.len == open_categories.len)
								open_categories = visible_sections
						save_preferences(save_sheet_sections = TRUE)
						save_character()
						to_chat(user, span_notice("CHARACTER SAVED."))

				if("load")
					if(savefile_ready(user, "undoing"))
						COOLDOWN_START(src, savefile_cooldown, SAVEFILE_COOLDOWN_TIME)
						load_preferences()
						load_character()

				if("changeslot")
					if(!COOLDOWN_FINISHED(src, slot_choice_cooldown))
						to_chat(user, span_warning("Wait a moment before changing character again."))
						ShowChoices(user)
						return 1
					COOLDOWN_START(src, slot_choice_cooldown, SAVEFILE_COOLDOWN_TIME)
					var/list/choices = list()
					if(path)
						var/savefile/S = new /savefile(path)
						if(S)
							for(var/i=1, i<=max_save_slots, i++)
								var/name
								S.cd = "/character[i]"
								S["real_name"] >> name
								if(!name)
									name = "Slot[i]"
								choices[name] = i
					var/choice = tgui_input_list(user, "CHOOSE A HERO","ROGUETOWN", choices)
					if(choice)
						choice = choices[choice]
						if(!load_character(choice))
							random_character(null, FALSE, FALSE)
							save_character()
						SSfamilytree.RestoreAd(src)

				if("tab")
					if (href_list["tab"])
						current_tab = text2num(href_list["tab"])

	ShowChoices(user)
	return 1

/**
 * Whether Save and Undo may open the savefile, warning the user while savefile_cooldown runs
 *
 * It never starts the cooldown, so each caller starts it once it goes ahead
 */
/datum/preferences/proc/savefile_ready(mob/user, action_text)
	if(COOLDOWN_FINISHED(src, savefile_cooldown))
		return TRUE
	to_chat(user, span_warning("Wait a moment before [action_text] again."))
	return FALSE

/datum/preferences/proc/resolve_loadout_to_color(item_path)
	for(var/i = 1 to LOADOUT_SLOT_COUNT)
		var/datum/loadout_item/item = vars[i == 1 ? "loadout" : "loadout[i]"]
		var/color = vars["loadout_[i]_hex"]
		if(istype(item) && item.path == item_path && length(color))
			return color
	return FALSE

/datum/preferences/proc/resolve_loadout_to_name(item_path)
	for(var/i = 1 to LOADOUT_SLOT_COUNT)
		var/datum/loadout_item/item = vars[i == 1 ? "loadout" : "loadout[i]"]
		if(istype(item) && item.path == item_path && vars["loadout_[i]_name"])
			return get_loadout_text(i, TRUE)
	return FALSE

/datum/preferences/proc/resolve_loadout_to_desc(item_path)
	for(var/i = 1 to LOADOUT_SLOT_COUNT)
		var/datum/loadout_item/item = vars[i == 1 ? "loadout" : "loadout[i]"]
		if(istype(item) && item.path == item_path && vars["loadout_[i]_desc"])
			return get_loadout_text(i)
	return FALSE


/datum/preferences/proc/apply_saved_free_use(mob/living/carbon/human/character)
	if(character.sexcon && free_use_default)
		character.sexcon.freeuse = TRUE

/datum/preferences/proc/copy_to(mob/living/carbon/human/character, icon_updates = 1, roundstart_checks = TRUE, character_setup = FALSE, antagonist = FALSE, skip_normal_prefs = FALSE, dragon_special_race = FALSE, keep_name = FALSE, apply_free_use_default = TRUE)
	if(apply_free_use_default)
		apply_saved_free_use(character)

	if(skip_normal_prefs)
		// Gnoll ads use the separate gnoll preferences, never the normal slot's ad.
		character.roleplay_ad = gnoll_prefs?.roleplay_ad
		character.roleplay_ad_tags = gnoll_prefs?.roleplay_ad_tags || 0
		character.roleplay_ad_slot = default_slot
		character.roleplay_ad_owner = parent?.ckey
		character.roleplay_ad_form = GALLERY_FORM_GNOLL
		// For gnolls spawning from a non-gnoll base slot, we must not apply any base-slot state.
		// Set species to gnoll immediately so advclass check_requirements can read dna.species.type.
		character.set_species(/datum/species/gnoll, icon_update = FALSE)
		var/datum/species/gnoll/gnoll_species = character.dna.species
		gnoll_species.set_villain_drain_type(character, gnoll_drain_type)
		// Set gender to MALE as a neutral default. Gnoll pronouns override the displayed pronoun
		character.gender = MALE
		if(gnoll_prefs?.gnoll_pronouns)
			character.pronouns = gnoll_prefs.gnoll_pronouns
		var/gnoll_name = gnoll_prefs?.ensure_gnoll_name() || "Gnoll"
		character.real_name = gnoll_name
		character.name = gnoll_name
		character.dna.real_name = gnoll_name
		character.pref_base_name = gnoll_name
		return

	if(randomise[RANDOM_SPECIES] && !character_setup)
		random_species()

	if((randomise[RANDOM_BODY] || randomise[RANDOM_BODY_ANTAG] && antagonist) && !character_setup)
		slot_randomized = TRUE
		random_character(gender, antagonist)

	fix_duplicate_vices()

	// A freshly allocated preview has no prosthesis left over from another character.
	if(charflaw && !istype(character, /mob/living/carbon/human/dummy/loadout_preview))
		var/obj/item/bodypart/O = character.get_bodypart(BODY_ZONE_R_ARM)
		if(O)
			O.drop_limb(TRUE)
			qdel(O)
		O = character.get_bodypart(BODY_ZONE_L_ARM)
		if(O)
			O.drop_limb(TRUE)
			qdel(O)
		character.regenerate_limb(BODY_ZONE_R_ARM)
		character.regenerate_limb(BODY_ZONE_L_ARM)

	var/datum/species/chosen_species
	chosen_species = pref_species.type
	if(!(pref_species.name in GLOB.roundstart_races))
		set_new_race(new /datum/species/human/northern)

		random_character(gender, FALSE, FALSE)
	if(parent)
		if(pref_species.patreon_req > parent.patreonlevel())
			set_new_race(new /datum/species/human/northern)
			random_character(gender, FALSE, FALSE)

	character.age = age
	character.dna.features = features.Copy()
	character.gender = gender
	var/datum/preferences/form_customization/dragon/dragon_form
	if(dragon_special_race)
		dragon_form = get_form_customization(/datum/preferences/form_customization/dragon)
		character.gender = dragon_form.form_body_type || gender
		character.set_species(/datum/species/dragon, icon_update = FALSE, pref_load = src)
	else
		character.set_species(chosen_species, icon_update = FALSE, pref_load = src)
	character.dna.update_body_size()

	// keep_name is a live refresh of a character already in the round, whose own name is always in GLOB.chosen_names.
	// /mob/living/carbon/human/proc/reapply_preferences() renames them itself
	if(!keep_name)
		if((randomise[RANDOM_NAME] || randomise[RANDOM_NAME_ANTAG] && antagonist) && !character_setup)
			slot_randomized = TRUE
			real_name = pref_species.random_name(gender)

		if(roundstart_checks)
			if(CONFIG_GET(flag/humans_need_surnames) && ((pref_species.id == "human") || (pref_species.id == "humen")))
				var/firstspace = findtext(real_name, " ")
				var/name_length = length(real_name)
				if(!firstspace)	//we need a surname
					real_name += " [pick(GLOB.last_names)]"
				else if(firstspace == name_length)
					real_name += "[pick(GLOB.last_names)]"

		var/chosen_name = real_name
		if(dragon_form?.form_name && !CONFIG_GET(flag/force_random_names) && (!parent || (!is_banned_from(parent.ckey, "Appearance") && !check_nameban(parent.ckey) && parent.blacklisted() != 1)))
			chosen_name = dragon_form.form_name
		if(chosen_name in GLOB.chosen_names)
			character.real_name = dragon_form ? character.dna.species.random_name(character.gender) : pref_species.random_name(gender)
		else
			character.real_name = chosen_name
		character.name = character.real_name
		character.pref_base_name = character.real_name
	if(!character_setup)
		if(!keep_name && HAS_TRAIT_FROM(character, TRAIT_VENOMOUS, SPECIES_TRAIT))
			character.bite_venom = get_bite_venom()
		character.automatic_egg_laying = automatic_egg_laying_default
		character.set_background_stat_identity(parent?.ckey, real_name)

	if((selected_title != "None" && pref_species.use_titles) && selected_title != null)
		character.dna.species.name = selected_title

	character.domhand = domhand
	character.cmode_music_override = combat_music.musicpath
	character.cmode_music_override_name = combat_music.name
	character.highlight_color = highlight_color
	character.nickname = nickname

	character.eye_color = eye_color
	if(!dragon_special_race)
		if(!origin?.origin_language && extra_language && extra_language != "None")
			character.grant_language(extra_language)
		if(extra_language_1 && extra_language_1 != "None")
			character.grant_language(extra_language_1)
		if(extra_language_2 && extra_language_2 != "None")
			character.grant_language(extra_language_2)
	character.voice_color = dragon_form?.form_voice_color || voice_color
	character.voice_pitch = voice_pitch
	var/obj/item/organ/eyes/organ_eyes = character.getorgan(/obj/item/organ/eyes)
	if(organ_eyes)
		if(!initial(organ_eyes.eye_color))
			organ_eyes.eye_color = eye_color
	character.hair_color = hair_color
	character.facial_hair_color = facial_hair_color
	character.skin_tone = skin_tone
	character.mutant_skin = mutant_skin
	character.hairstyle = hairstyle
	character.facial_hairstyle = facial_hairstyle
	character.detail = detail
	character.set_patron(selected_patron)
	character.backpack = backpack

	if(parent)
		character.family_id = "[parent.ckey]/[default_slot]"
	character.family_profile_name = real_name
	character.random_match = random_match_on ? random_match.Copy() : list()
	character.gender_choice_pref = gender_choice
	character.species_filter = species_filter.Copy()
	character.species_blacklist = species_blacklist
	character.take_house_name = take_house_name

	character.jumpsuit_style = jumpsuit_style
	if(!character_setup)
		character.bounty_presets = length(bounty_presets) ? sanitize_character_bounty_presets(bounty_presets) : null

	// Apply multiple vices system
	character.vices = list()
	var/datum/species/vice_species = character.dna ? character.dna.species : null
	for(var/i = 1 to 6)
		var/datum/charflaw/vice = vars["vice[i]"]
		if(vice && vice.fits_prosthetic_preferences(src) && !vice_conflicts_with_species(vice.type, vice_species))
			var/datum/charflaw/new_vice = new vice.type()
			character.vices += new_vice
			new_vice.on_mob_creation(character)
			// Set first vice as the legacy charflaw for compatibility
			if(i == 1)
				character.charflaw = new_vice

	// Legacy single vice support (if new system not used)
	if(!length(character.vices) && charflaw && charflaw.fits_prosthetic_preferences(src) && !vice_conflicts_with_species(charflaw.type, vice_species))
		character.charflaw = new charflaw.type()
		character.charflaw.on_mob_creation(character)
		character.vices += character.charflaw

	var/datum/charflaw/heavy_eyelids/sleepy_vice = character.get_flaw(/datum/charflaw/heavy_eyelids)
	if(sleepy_vice)
		sleepy_vice.sleep_talk_phrase = sanitize_sleep_talk_phrase(sleep_talk_phrase)

	character.dna.real_name = character.real_name

	character.headshot_link = headshot_link
	COPY_GALLERY_PRESENTATION(character, src)
	character.headshot_frame_chat = headshot_frame_chat

	character.origin = origin ? origin.name : "Unknown"
	for(var/trait in origin?.origin_traits)
		ADD_TRAIT(character, trait, ORIGIN_TRAIT)

	character.statpack = dragon_form ? dragon_form.statpack : statpack

	character.flavortext = flavortext

	character.ooc_notes = ooc_notes
	character.roleplay_ad_form = GALLERY_FORM_CHARACTER
	character.roleplay_ad = roleplay_ad
	character.roleplay_ad_tags = roleplay_ad_tags
	character.roleplay_ad_slot = default_slot
	character.roleplay_ad_owner = parent?.ckey

	// Rumours / Noble gossip
	character.rumour = rumour
	character.noble_gossip = noble_gossip
	character.antagonist_secrets = antagonist_secrets?.Copy()

	character.nsfwflavortext = nsfwflavortext

	character.nsfw_ooc_extra_img = nsfw_ooc_extra_img

	character.nsfw_ooc_extra_img_link = nsfw_ooc_extra_img_link

	character.erpprefs = erpprefs

	character.img_gallery = img_gallery

	character.nsfw_img_gallery = nsfw_img_gallery

	character.ooc_extra = ooc_extra

	character.ooc_extra_img = ooc_extra_img

	character.ooc_extra_img_link = ooc_extra_img_link

	character.song_title = song_title

	character.song_artist = song_artist
	if(dragon_form)
		dragon_form.apply_champion_profile(character)
		character.apply_form_anatomy(src, dragon_form.form_anatomy)
	// LETHALSTONE ADDITION BEGIN: additional customizations

	character.pronouns = dragon_form?.form_pronouns || pronouns
	character.voice_type = voice_type

	// LETHALSTONE ADDITION END

	character.set_bark(bark_id)
	character.vocal_speed = bark_speed
	character.vocal_pitch = bark_pitch
	character.vocal_pitch_range = bark_variance
	character.apply_dragon_bark()

	//if(parent)
	//	var/list/L = get_player_curses(parent.ckey)
	//	if(L)
	//		for(var/X in L)
	//			ADD_TRAIT(character, curse2trait(X), TRAIT_GENERIC)

	if(taur_type)
		character.Taurize(taur_type, "#[taur_color]", "#[taur_markings]", "#[taur_tertiary]")
		var/obj/item/bodypart/taur/horse_body = character.get_taur_tail()
		if(istype(horse_body, /obj/item/bodypart/taur/equine))
			horse_body.markings = body_markings[BODY_ZONE_L_LEG] ? body_markings[BODY_ZONE_L_LEG].Copy() : null
	else if(character_setup)
		// This should only ever ~do~ anything for previews
		character.ensure_not_taur()

	if(icon_updates)
		character.update_body()
		character.update_hair()
		character.update_body_parts(redraw = TRUE)

	if (character.char_accent in GLOB.character_accents)
		character.char_accent = char_accent
	else
		char_accent = "No accent"
		character.char_accent = char_accent

	if (char_mannerism in GLOB.character_mannerisms)
		character.char_mannerism = char_mannerism
	else
		char_mannerism = "No mannerism"
		character.char_mannerism = char_mannerism

	if(culinary_preferences)
		apply_culinary_preferences(character)

/datum/preferences/proc/get_default_name(name_id)
	switch(name_id)
		if("human")
			return random_unique_name()
		if("ai")
			return pick(GLOB.ai_names)
		if("cyborg")
			return DEFAULT_CYBORG_NAME
		if("clown")
			return pick(GLOB.clown_names)
		if("mime")
			return pick(GLOB.mime_names)
		if("religion")
			return DEFAULT_RELIGION
		if("deity")
			return DEFAULT_DEITY
	return random_unique_name()

/datum/preferences/proc/ask_for_custom_name(mob/user,name_id)
	var/namedata = GLOB.preferences_custom_names[name_id]
	if(!namedata)
		return

	var/raw_name = input(user, "Choose your character's [namedata["qdesc"]]:","Character Preference") as text|null
	if(!raw_name)
		if(namedata["allow_null"])
			custom_names[name_id] = get_default_name(name_id)
		else
			return
	else
		var/sanitized_name = reject_bad_name(raw_name,namedata["allow_numbers"])
		if(!sanitized_name)
			to_chat(user, "<font color='red'>Invalid name. Your name should be at least 2 and at most [MAX_NAME_LEN] characters long. It may only contain the characters A-Z, a-z,[namedata["allow_numbers"] ? ",0-9," : ""] -, ' and .</font>")
			return
		else
			custom_names[name_id] = sanitized_name

/// Resets the client's keybindings. Asks them for which
/datum/preferences/proc/force_reset_keybindings()
	var/choice = tgalert(parent.mob, "Your basic keybindings need to be reset, the custom keybinds you've set will remain. Would you prefer 'hotkey' or 'classic TG' mode? DO NOT CLICK CLASSIC UNLESS YOU KNOW WHAT YOU'RE DOING.", "Reset keybindings", "Hotkey", "Classic")
	hotkeys = (choice != "Classic")
	force_reset_keybindings_direct(hotkeys)

/// Does the actual reset
/datum/preferences/proc/force_reset_keybindings_direct(hotkeys = TRUE)
	var/list/oldkeys = key_bindings
	key_bindings = (hotkeys) ? deepCopyList(GLOB.hotkey_keybinding_list_by_key) : deepCopyList(GLOB.classic_keybinding_list_by_key)

	for(var/key in oldkeys)
		if(!key_bindings[key])
			key_bindings[key] = oldkeys[key]
	parent?.ensure_keys_set(src)

/datum/preferences/proc/try_update_mutant_colors()
	if(update_mutant_colors)
		reset_body_marking_colors()
		reset_all_customizer_accessory_colors()

/proc/valid_headshot_link(mob/user, value, silent = FALSE, list/valid_extensions = list("jpg", "png", "jpeg"))
	// IMAGE_LINK_HOSTS_TEXT must name the same hosts
	var/static/link_regex = regex(@"i\.gyazo\.com/|.\.l3n\.co/|(images2|thumbs2)\.imgbox\.com/|files\.catbox\.moe/|i\.ibb\.co/|file\.garden/") //gyazo, lensdump, imgbox, catbox, imgbb, filegarden

	if(!length(value))
		return FALSE

	var/find_index = findtext(value, "https://")
	if(find_index != 1)
		if(!silent)
			to_chat(user, "<span class='warning'>Your link must be https!</span>")
		return FALSE

	if(!findtext(value, ".") || findtext(value, "<") || findtext(value, ">") || findtext(value, "]") || findtext(value, "\[") || findtext(value, "'") || findtext(value, "\""))	//there is no link in the world that would ever need < or >
		if(!silent)
			to_chat(user, "<span class='warning'>Invalid link!</span>")
		return FALSE

	// Text after a ? or # would let the link end in an allowed extension that is not the file's own
	if(findtext(value, "?") || findtext(value, "#"))
		if(!silent)
			to_chat(user, "<span class='warning'>The link must be a direct link to the file, without '?' or '#'!</span>")
		return FALSE
	var/list/value_split = splittext(value, ".")

	// extension will always be the last entry
	var/extension = value_split[length(value_split)]
	if(!(extension in valid_extensions))
		if(!silent)
			to_chat(usr, "<span class='warning'>The link must be one of the following extensions: '[english_list(valid_extensions)]'</span>")
		return FALSE

	find_index = findtext(value, link_regex)
	if(find_index != 9)
		if(!silent)
			to_chat(usr, "<span class='warning'>The link must be hosted on one of the following sites: 'Gyazo, Lensdump, Imgbox, Catbox, ImgBB, File Garden'</span>")
		return FALSE
	return TRUE

/datum/preferences/proc/is_active_migrant()
	if(!migrant)
		return FALSE
	if(!migrant.queued_wave)
		return FALSE
	return TRUE

/datum/preferences/proc/process_virtue_text(datum/virtue/V)
	var/dat
	var/is_background = istype(V, /datum/virtue/background)
	if(V.desc)
		dat += "<font size = 3>[span_purple(V.desc)]</font><br>"
	if(V.background_desc)
		dat += "<font size = 3>[span_purple(V.background_desc)]</font><br>"
	if(length(V.added_skills))
		dat += "<font color = '#a3e2ff'><font size = 3>This [is_background ? "Background" : "Virtue"] adds the following skills: <br>"
		for(var/list/L in V.added_skills)
			var/name
			if(ispath(L[1],/datum/skill))
				var/datum/skill/S = L[1]
				name = initial(S.name)
			dat += "["\Roman[L[2]]"] level[L[2] > 1 ? "s" : ""] of <b>[name]</b>[L[3] ? ", up to <b>[SSskills.level_names_plain[L[3]]]</b>" : ""] <br>"
		dat += "</font>"
	if(length(V.added_traits))
		dat += "<font color = '#a3ffe0'><font size = 3>This [is_background ? "Background" : "Virtue"] grants the following traits: <br>"
		for(var/TR in V.added_traits)
			dat += "[TR] — <font size = 2>[GLOB.roguetraits[TR]]</font><br>"
		dat += "</font>"
	if(length(V.added_stashed_items))
		dat += "<font color = '#eeffa3'><font size = 3>This [is_background ? "Background" : "Virtue"] adds the following items to your stash: <br>"
		for(var/I in V.added_stashed_items)
			dat += "<i>[I]</i> <br>"
		dat += "</font>"
	if(V.custom_text)
		dat += "<font color = '#ffffff'><font size = 3>This [is_background ? "Background" : "Virtue"] has this special behaviour: <br>"
		dat += "[V.custom_text]"
		dat += "</font>"
	return dat

#undef MAX_SONG_TITLE_LENGTH

/datum/preferences/proc/flavor_text_label()
	if(length(flavortext) < MINIMUM_FLAVOR_TEXT)
		return "<font color='#802929'>Flavortext:</font>"
	return "Flavortext:"
