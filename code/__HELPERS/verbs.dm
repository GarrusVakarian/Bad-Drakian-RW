/**
 * handles adding verbs and updating the stat panel browser
 *
 * pass the verb type path to this instead of adding it directly to verbs so the statpanel can update
 * Arguments:
 * * target - Who the verb is being added to, client or mob typepath
 * * verb - typepath to a verb, or a list of verbs, supports lists of lists
 */
/proc/add_verb(client/target, verb_or_list_to_add)
	if(!target)
		return
	if(!target || IsAdminAdvancedProcCall())
		return
	var/mob/mob_target = null

	if(ismob(target))
		mob_target = target
		target = mob_target.client
	else if(!istype(target, /client))
		CRASH("add_verb called on a non-mob and non-client")
	var/list/verbs_list = list()
	if(!islist(verb_or_list_to_add))
		verbs_list += verb_or_list_to_add
	else
		var/list/verb_listref = verb_or_list_to_add
		var/list/elements_to_process = verb_listref.Copy()
		while(length(elements_to_process))
			var/element_or_list = elements_to_process[length(elements_to_process)] //Last element
			elements_to_process.len--
			if(islist(element_or_list))
				elements_to_process += element_or_list //list/a += list/b adds the contents of b into a, not the reference to the list itself
			else
				verbs_list += element_or_list

	if(mob_target)
		mob_target.verbs |= verbs_list
		if(!target)
			return //Our work is done.
	else
		target.verbs |= verbs_list

	if(!target.browser_stat_panel_active || !target.stat_panel?.is_ready())
		return
	var/list/output_list = list()
	for(var/thing in verbs_list)
		var/procpath/verb_to_add = thing
		var/category = get_browser_verb_category(verb_to_add)
		if(!length(category))
			continue
		output_list[++output_list.len] = list(category, verb_to_add.name)

	if(length(output_list))
		target.stat_panel.send_message("add_verb_list", output_list)


/**
 * handles removing verb and sending it to browser to update, use this for removing verbs
 *
 * pass the verb type path to this instead of removing it from verbs so the statpanel can update
 * Arguments:
 * * target - Who the verb is being removed from, client or mob typepath
 * * verb - typepath to a verb, or a list of verbs, supports lists of lists
 */
/proc/remove_verb(client/target, verb_or_list_to_remove)
	if(!target || IsAdminAdvancedProcCall())
		return

	var/mob/mob_target = null
	if(ismob(target))
		mob_target = target
		target = mob_target.client
	else if(!istype(target, /client))
		CRASH("remove_verb called on a non-mob and non-client")

	var/list/verbs_list = list()
	if(!islist(verb_or_list_to_remove))
		verbs_list += verb_or_list_to_remove
	else
		var/list/verb_listref = verb_or_list_to_remove
		var/list/elements_to_process = verb_listref.Copy()
		while(length(elements_to_process))
			var/element_or_list = elements_to_process[length(elements_to_process)] //Last element
			elements_to_process.len--
			if(islist(element_or_list))
				elements_to_process += element_or_list //list/a += list/b adds the contents of b into a, not the reference to the list itself
			else
				verbs_list += element_or_list

	if(mob_target)
		mob_target.verbs -= verbs_list
		if(!target)
			return //Our work is done.
	else
		target.verbs -= verbs_list

	if(!target.browser_stat_panel_active || !target.stat_panel?.is_ready())
		return
	var/list/output_list = list()
	for(var/thing in verbs_list)
		var/procpath/verb_to_remove = thing
		if((thing in target.verbs) || (target.mob && (thing in target.mob.verbs)))
			continue
		var/category = get_browser_verb_category(verb_to_remove)
		if(!length(category))
			continue
		output_list[++output_list.len] = list(category, verb_to_remove.name)

	if(length(output_list))
		target.stat_panel.send_message("remove_verb_list", output_list)

// Native tabs use the verb category declared on the verb. Browser subgroups live here.
GLOBAL_LIST_INIT(browser_stat_category_groups, list(
	"-Admin-" = "Admin.Admin",
	"-GameMaster-" = "Game Master.Misc",
	"-Server-" = "Server",
	"-Special Verbs-" = "Admin.Special",
	"Antipope" = "IC.Role Unique",
	"Arcane Eye" = "IC.Role Unique",
	"Cleric" = "IC.Role Unique",
	"Collar Tab" = "IC.Role Unique",
	"DEBUGTEST" = "Debug.Test",
	"Gnoll" = "IC.Role Unique",
	"Graggar" = "IC.Role Unique",
	"Inspiration" = "IC.Role Unique",
	"Interrogation" = "IC.Role Unique",
	"Japes" = "IC.Role Unique",
	"Mapping" = "Debug.Mapping",
	"Noble" = "IC.Role Unique",
	"Noises" = "Emotes.Noises",
	"PAPER" = "IC.Paper",
	"Prefs - Admin" = "Admin.Preferences",
	"Priest" = "IC.Role Unique",
	"Profile" = "Debug.Profile",
	"RoleUnique.Heretic" = "IC.Role Unique",
	"VAMPIRE" = "IC.Role Unique",
	"Voice of Command" = "IC.Role Unique",
	"Winged Form" = "IC.Role Unique",
))

// Exceptions for verbs that share a native tab but belong in different browser groups.
// An empty category keeps a verb out of the browser list.
GLOBAL_LIST_INIT(browser_stat_category_overrides, list(
	/client/proc/admin_spread_effect = "Game Master.Events",
	/client/proc/change_tip_delay = "Admin.Preferences",
	/client/proc/clear_admin_ghost_image = "Admin.Special",
	/client/proc/cmd_admin_direct_narrate = "Game Master.Narration",
	/client/proc/cmd_admin_local_narrate = "Game Master.Narration",
	/client/proc/cmd_admin_set_ic_date = "Admin.Special",
	/client/proc/cmd_admin_world_narrate = "Game Master.Narration",
	/client/proc/colorooc = "Admin.Preferences",
	/client/proc/debug_statpanel = "Debug",
	/client/proc/forceEvent = "Game Master.Events",
	/client/proc/forceGamemode = "Game Master.Events",
	/client/proc/force_say = "Game Master.Narration",
	/client/proc/object_say = "Game Master.Narration",
	/client/proc/open_ticket_panel = "Admin.Admin",
	/client/proc/pick_ghost_customization = "Admin.Preferences",
	/client/proc/pick_ghost_others = "Admin.Preferences",
	/client/proc/play_local_sound = "Game Master.Narration",
	/client/proc/play_local_sound_variable = "Game Master.Narration",
	/client/proc/play_sound = "Game Master.Narration",
	/client/proc/play_web_sound = "Game Master.Narration",
	/client/proc/recalc_pq_bulk = "Server",
	/client/proc/recalc_pq_single = "Server",
	/client/proc/resetcolorooc = "Admin.Preferences",
	/client/proc/run_custom_particle_weather = "Game Master.Events",
	/client/proc/run_particle_weather = "Game Master.Events",
	/client/proc/select_ignore = "Admin.Preferences",
	/client/proc/set_admin_ghost_image = "Admin.Special",
	/client/proc/set_admin_ghost_name = "Admin.Special",
	/client/proc/set_round_end_sound = "Game Master.Narration",
	/client/proc/stop_sounds = "Game Master.Narration",
	/client/proc/toggle_fast_mc_refresh = "Admin.Preferences",
	/client/proc/toggle_ghost_hud_pref = "Admin.Preferences",
	/client/proc/toggle_ghost_visibility = "Admin.Special",
	/client/proc/toggle_inquisition = "Admin.Preferences",
	/client/proc/toggle_intent_style = "Admin.Preferences",
	/client/proc/toggle_split_admin_tabs = "Admin.Preferences",
	/client/proc/toggle_tips = "Admin.Preferences",
	/client/verb/change_ambience_vol = "Preferences.Audio",
	/client/verb/change_lobby_music_vol = "Preferences.Audio",
	/client/verb/change_master_vol = "Preferences.Audio",
	/client/verb/change_music_vol = "Preferences.Audio",
	/client/verb/changefps = "Preferences.Options",
	/client/verb/close_all_windows = "Preferences.Options",
	/client/verb/combat_music = "Preferences.Options",
	/client/verb/getting_started_guide = "",
	/client/verb/html_chat = "",
	/client/verb/keybindings_menu = "Preferences.Options",
	/client/verb/lore_primer_guide = "",
	/client/verb/map_vote_rotation_status = "",
	/client/verb/ping = "Preferences.Options",
	/client/verb/racial_features_guide = "",
	/client/verb/runm = "Preferences.Options",
	/client/verb/set_fixed = "Preferences.Options",
	/client/verb/set_stretch = "Preferences.Options",
	/client/verb/setup_character = "Preferences.Options",
	/client/verb/stop_sounds_rogue = "Preferences.Audio",
	/client/verb/toggle_Quiet_Chastity = "",
	/client/verb/toggle_accent_fonts = "",
	/client/verb/toggle_body_transform_druggable = "",
	/client/verb/toggle_cumflation_content = "",
	/client/verb/toggle_hypnosis_content = "",
	/client/verb/toggle_options_menu = "Preferences.Options",
	/client/verb/toggle_oviposition_content = "",
	/client/verb/toggle_stat_drainable = "",
	/client/verb/toggle_transform_druggable = "",
	/client/verb/view_realm_economics = "Preferences.Options",
	/client/verb/volume_power_menu = "Preferences.Options",
	/client/verb/who = "OOC",
	/mob/dead/new_player/verb/anonymize = "Preferences.Options",
	/mob/dead/new_player/verb/do_rp_prompt = "IC.Memory",
	/mob/living/carbon/human/proc/adjust_taxes = "IC.Role Unique",
	/mob/living/carbon/human/proc/crier_announcement = "IC.Role Unique",
	/mob/living/carbon/human/proc/guild_announcement = "IC.Role Unique",
	/mob/living/carbon/human/proc/togglecombatawareness = "IC.Role Unique",
	/mob/living/carbon/human/verb/crack = "Emotes.Noises",
	/mob/living/carbon/human/verb/emote_arf = "Emotes.Wildtongue",
	/mob/living/carbon/human/verb/emote_attnwhistle = "Emotes.Noises",
	/mob/living/carbon/human/verb/emote_awuff = "Emotes.Wildtongue",
	/mob/living/carbon/human/verb/emote_bark = "Emotes.Wildtongue",
	/mob/living/carbon/human/verb/emote_bleat = "Emotes.Wildtongue",
	/mob/living/carbon/human/verb/emote_blink = "Emotes.Noises",
	/mob/living/carbon/human/verb/emote_burp = "Emotes.Noises",
	/mob/living/carbon/human/verb/emote_cackle = "Emotes.Wildtongue",
	/mob/living/carbon/human/verb/emote_caw = "Emotes.Wildtongue",
	/mob/living/carbon/human/verb/emote_chirp = "Emotes.Wildtongue",
	/mob/living/carbon/human/verb/emote_chitter = "Emotes.Wildtongue",
	/mob/living/carbon/human/verb/emote_choke = "Emotes.Noises",
	/mob/living/carbon/human/verb/emote_chuckle = "Emotes.Noises",
	/mob/living/carbon/human/verb/emote_clap = "Emotes.Noises",
	/mob/living/carbon/human/verb/emote_clap1 = "Emotes.Noises",
	/mob/living/carbon/human/verb/emote_clearthroat = "Emotes.Noises",
	/mob/living/carbon/human/verb/emote_cough = "Emotes.Noises",
	/mob/living/carbon/human/verb/emote_cry = "Emotes.Noises",
	/mob/living/carbon/human/verb/emote_dcomplain = "Emotes.Wildtongue",
	/mob/living/carbon/human/verb/emote_dgrowl = "Emotes.Wildtongue",
	/mob/living/carbon/human/verb/emote_dove = "Emotes.Wildtongue",
	/mob/living/carbon/human/verb/emote_dwhine = "Emotes.Wildtongue",
	/mob/living/carbon/human/verb/emote_flutter = "Emotes.Wildtongue",
	/mob/living/carbon/human/verb/emote_fwhine = "Emotes.Wildtongue",
	/mob/living/carbon/human/verb/emote_gag = "Emotes.Noises",
	/mob/living/carbon/human/verb/emote_gasp = "Emotes.Noises",
	/mob/living/carbon/human/verb/emote_giggle = "Emotes.Noises",
	/mob/living/carbon/human/verb/emote_groan = "Emotes.Noises",
	/mob/living/carbon/human/verb/emote_growl = "Emotes.Wildtongue",
	/mob/living/carbon/human/verb/emote_grumble = "Emotes.Noises",
	/mob/living/carbon/human/verb/emote_hiss = "Emotes.Wildtongue",
	/mob/living/carbon/human/verb/emote_hmm = "Emotes.Noises",
	/mob/living/carbon/human/verb/emote_hoot = "Emotes.Wildtongue",
	/mob/living/carbon/human/verb/emote_howl = "Emotes.Wildtongue",
	/mob/living/carbon/human/verb/emote_huh = "Emotes.Noises",
	/mob/living/carbon/human/verb/emote_hum = "Emotes.Noises",
	/mob/living/carbon/human/verb/emote_laugh = "Emotes.Noises",
	/mob/living/carbon/human/verb/emote_loudcaw = "Emotes.Wildtongue",
	/mob/living/carbon/human/verb/emote_meow = "Emotes.Wildtongue",
	/mob/living/carbon/human/verb/emote_moan = "Emotes.Noises",
	/mob/living/carbon/human/verb/emote_moo = "Emotes.Wildtongue",
	/mob/living/carbon/human/verb/emote_mreow = "Emotes.Wildtongue",
	/mob/living/carbon/human/verb/emote_msqueak = "Emotes.Wildtongue",
	/mob/living/carbon/human/verb/emote_oink = "Emotes.Wildtongue",
	/mob/living/carbon/human/verb/emote_neigh = "Emotes.Wildtongue",
	/mob/living/carbon/human/verb/emote_pant = "Emotes.Noises",
	/mob/living/carbon/human/verb/emote_peep = "Emotes.Wildtongue",
	/mob/living/carbon/human/verb/emote_phiss = "Emotes.Wildtongue",
	/mob/living/carbon/human/verb/emote_prbt = "Emotes.Wildtongue",
	/mob/living/carbon/human/verb/emote_psnort = "Emotes.Wildtongue",
	/mob/living/carbon/human/verb/emote_psst = "Emotes.Noises",
	/mob/living/carbon/human/verb/emote_purr = "Emotes.Wildtongue",
	/mob/living/carbon/human/verb/emote_rage = "Emotes.Noises",
	/mob/living/carbon/human/verb/emote_raptor = "Emotes.Wildtongue",
	/mob/living/carbon/human/verb/emote_roar = "Emotes.Wildtongue",
	/mob/living/carbon/human/verb/emote_scream = "Emotes.Noises",
	/mob/living/carbon/human/verb/emote_shh = "Emotes.Noises",
	/mob/living/carbon/human/verb/emote_shiver = "Emotes",
	/mob/living/carbon/human/verb/emote_sigh = "Emotes.Noises",
	/mob/living/carbon/human/verb/emote_slowclap = "Emotes.Noises",
	/mob/living/carbon/human/verb/emote_snap = "Emotes.Noises",
	/mob/living/carbon/human/verb/emote_snap2 = "Emotes.Noises",
	/mob/living/carbon/human/verb/emote_snap3 = "Emotes.Noises",
	/mob/living/carbon/human/verb/emote_squeak = "Emotes.Wildtongue",
	/mob/living/carbon/human/verb/emote_stomp = "Emotes.Noises",
	/mob/living/carbon/human/verb/emote_trill = "Emotes.Wildtongue",
	/mob/living/carbon/human/verb/emote_warble = "Emotes.Wildtongue",
	/mob/living/carbon/human/verb/emote_warcry = "Emotes.Noises",
	/mob/living/carbon/human/verb/emote_whimper = "Emotes.Noises",
	/mob/living/carbon/human/verb/emote_whine = "Emotes.Wildtongue",
	/mob/living/carbon/human/verb/emote_whistle = "Emotes.Noises",
	/mob/living/carbon/human/verb/emote_yawn = "Emotes.Noises",
	/mob/living/carbon/human/verb/emote_ycackle = "Emotes.Noises",
	/mob/living/carbon/human/verb/facepalm = "Emotes.Noises",
	/mob/living/carbon/human/verb/gulp = "Emotes.Noises",
	/mob/living/carbon/human/verb/salute = "Emotes.Noises",
	/mob/living/carbon/human/verb/sniff = "Emotes.Noises",
	/mob/living/carbon/human/verb/yap = "Emotes.Noises",
	/mob/living/carbon/human/verb/yip = "Emotes.Noises",
	/mob/proc/haltyell = "Emotes.Noises",
	/mob/proc/haltyell_exhausting = "Emotes.Noises",
	/mob/verb/add_memory = "IC.Memory",
	/mob/verb/me_second_voice_typing_indicator = "",
	/mob/verb/me_typing_indicator = "",
	/mob/verb/memory = "IC.Memory",
	/mob/verb/say_second_voice_typing_indicator = "",
	/mob/verb/say_typing_indicator = "",
	/mob/verb/say_verb = "",
))

/proc/get_browser_verb_category(procpath/entry)
	if(!entry || entry.hidden)
		return null
	var/override = GLOB.browser_stat_category_overrides[entry]
	if(!isnull(override))
		return override
	var/native_category = entry.category
	if(!istext(native_category))
		return null
	var/browser_category = GLOB.browser_stat_category_groups[native_category]
	return browser_category ? browser_category : native_category
