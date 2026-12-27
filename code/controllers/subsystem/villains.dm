/datum/controller/subsystem/gamemode
	var/list/rolled_villain_events = list()
	var/list/queued_villains = list()
	var/list/latejoin_villain_slots = list()

/datum/controller/subsystem/gamemode/proc/count_queued_villains(job_title)
	. = 0
	for(var/ckey in queued_villains)
		if(queued_villains[ckey] == job_title)
			.++

/datum/controller/subsystem/gamemode/proc/open_villain_signups()
	if(current_storyteller)
		current_storyteller.guarantees_roundstart_roleset = FALSE
		current_storyteller.roundstart_prob = 0
	for(var/datum/round_event_control/event as anything in rolled_villain_events)
		TriggerEvent(event, TRUE)
	rolled_villain_events = list()
	for(var/datum/round_modifier/M in active_modifiers)
		for(var/event_type in M.trigger_events)
			var/datum/round_event_control/event = locate(event_type) in control
			if(event)
				TriggerEvent(event, TRUE)
	for(var/mob/dead/new_player/player as anything in GLOB.new_player_list)
		var/job_title = queued_villains[player.ckey]
		if(!job_title || !player.client || player.spawning)
			continue
		to_chat(player, span_boldwarning("You have been chosen for villainy as a [job_title]!"))
		player.AttemptLateSpawn(job_title, award_early_riser = TRUE)
	queued_villains = list()

/datum/controller/subsystem/gamemode/proc/offer_werewolf_latejoin(datum/round_event/antagonist/solo/werewolf/event)
	if(!(event.control in rolled_villain_events) || length(event.setup_minds))
		return
	offer_latejoin_villain_slots(ROLE_WEREWOLF, event.antag_count)

/datum/controller/subsystem/gamemode/proc/offer_latejoin_villain_slots(role, slots)
	latejoin_villain_slots[role] = max(latejoin_villain_slots[role], slots)

/datum/controller/subsystem/gamemode/proc/latejoin_villain_open(role)
	if(!(role in list(ROLE_WEREWOLF, ROLE_DREAMWALKER)) || latejoin_villain_slots[role] <= 0)
		return FALSE
	if(!SSticker.IsRoundInProgress() || SSticker.late_join_disabled || !GLOB.enter_allowed)
		return FALSE
	return !has_world_trait(/datum/world_trait/skeleton_siege) && !has_world_trait(/datum/world_trait/goblin_siege)

/mob/dead/new_player/proc/VillainChoices()
	if(!client)
		return
	var/list/dat = list()

	// Greater villains are hidden from players like their round modifiers; queueable (lesser) villains show their slots
	if(!SSgamemode.modifiers_rolled)
		dat += "Wait."
	else
		var/player_pq = get_playerquality(client.ckey)
		dat += "<b>Greater Villains:</b><br>"
		var/list/open_villains = list()
		for(var/role in SSgamemode.latejoin_villain_slots)
			if(SSgamemode.latejoin_villain_open(role))
				var/slots = SSgamemode.latejoin_villain_slots[role]
				var/minimum_pq = get_antagonist_min_pq(role)
				var/below_minimum = minimum_pq > 0 && player_pq < minimum_pq
				var/pq_class = below_minimum ? " class='job-unavailable'" : ""
				open_villains += "<a[pq_class] href='byond://?src=[REF(src)];villain_latejoin=[role]'>Join as a [role]</a> ([slots] open)[villain_pq_requirement(below_minimum, minimum_pq)]<br>"
		for(var/track in SSmigrants.track_forming)
			var/datum/migrant_wave/wave = MIGRANT_WAVE(SSmigrants.track_forming[track])
			if(!wave || wave.hidden)
				continue
			for(var/role_type in wave.required_roles + wave.optional_roles)
				var/datum/migrant_role/migrant_role = MIGRANT_ROLE(role_type)
				if(migrant_role?.antag_datum)
					open_villains += "<a href='?src=[REF(SSmigrants)];open_panel=1'>Sign up for [html_encode(wave.name)]</a><br>"
					break
		if(!length(SSgamemode.rolled_villain_events) && !length(open_villains))
			dat += "None.<br>"
		dat += open_villains
		for(var/datum/round_event_control/antagonist/event in SSgamemode.rolled_villain_events)
			var/slots = 1
			if(istype(event, /datum/round_event_control/antagonist/solo))
				var/datum/round_event_control/antagonist/solo/solo_event = event
				slots = solo_event.get_antag_amount()
			dat += "<b>[event.name]</b> ([slots] slots)<br>"
			if(istype(event, /datum/round_event_control/antagonist/solo/dreamwalker))
				dat += client.prefs.villain_selection_details(ROLE_DREAMWALKER)
		if(length(SSgamemode.rolled_villain_events))
			dat += "<i>These roll at roundstart from your antag preferences.</i><br>"

		dat += "<br><b>Lesser Villains:</b><br>"
		var/found = FALSE
		for(var/job_title in GLOB.villain_positions)
			var/datum/job/J = SSjob.GetJob(job_title)
			if(!J || !J.total_positions)
				continue
			found = TRUE
			var/minimum_pq = get_antagonist_min_pq(J.title)
			#ifdef USES_PQ
			minimum_pq = max(minimum_pq, J.min_pq || 0)
			#endif
			var/below_minimum = minimum_pq > 0 && player_pq < minimum_pq
			var/pq_class = below_minimum ? " class='job-unavailable'" : ""
			var/pq_requirement = villain_pq_requirement(below_minimum, minimum_pq)
			if(SSticker.current_state <= GAME_STATE_PREGAME)
				var/pref_label = "NEVER"
				var/pref_color = "red"
				var/next_level = 3
				switch(client.prefs.job_preferences[J.title])
					if(JP_HIGH)
						pref_label = "High"
						pref_color = "slateblue"
						next_level = 4
					if(JP_MEDIUM)
						pref_label = "Medium"
						pref_color = "green"
						next_level = 1
					if(JP_LOW)
						pref_label = "Low"
						pref_color = "orange"
						next_level = 2
				dat += "<a[pq_class] href='?src=[REF(J)];explainjob=1'><font>[J.title]</font></a>([J.total_positions] slots) - <a href='byond://?src=[REF(src)];villain_pref=[J.title];level=[next_level]'><font color=[pref_color]>[pref_label]</font></a>[pq_requirement]<br>"
			else
				dat += "<a[pq_class] href='?src=[REF(J)];explainjob=1'><font>[J.title]</font></a><a[pq_class] href='byond://?src=[REF(src)];SelectedJob=[J.title]'>([J.current_positions]/[J.total_positions])</a><a href='?src=[REF(J)];jobsubclassinfo=1'><b><font color = '#6b6743'>(!)</font></b></a>[pq_requirement]<br>"

		if(!found)
			dat += "No villain roles this round."

	if(can_edit_bounty_presets())
		dat += bounty_preset_menu()

	var/datum/browser/popup = new(src, "villainchoices", "Villains", 340, 400)
	popup.add_stylesheet("playeroptions", 'html/browser/playeroptions.css')
	popup.set_content(jointext(dat, ""))
	popup.open(FALSE)

/proc/villain_pq_requirement(below_minimum, minimum_pq)
	return below_minimum ? " <span class='job-unavailable'>Requires [minimum_pq] PQ</span>" : ""

/mob/dead/new_player/var/editing_bounty_preset = FALSE

/mob/dead/new_player/proc/can_edit_bounty_presets()
	return !QDELETED(src) && client?.prefs && !spawning && SSticker.current_state < GAME_STATE_FINISHED

/mob/dead/new_player/proc/bounty_preset_menu()
	var/list/html = list("<br><b>Bounty Presets:</b><br>")
	var/list/presets = client.prefs.bounty_presets
	for(var/profile in GLOB.bounty_preset_labels)
		var/label = GLOB.bounty_preset_labels[profile]
		var/list/preset = presets[profile]
		html += "<div style='margin-bottom:0.5em; word-wrap:break-word; overflow-wrap:anywhere'><a href='byond://?src=[REF(src)];bounty_presets=[url_encode(profile)]'><b>[label]</b></a>"
		if(!preset)
			html += " &nbsp; Ask at spawn</div>"
			continue
		if(preset["declined"])
			html += " &nbsp; No bounty</div>"
			continue
		var/issuer = html_encode(character_bounty_issuer(preset["issuer"]))
		html += " &nbsp; [html_encode(preset["tier"])]<br>[issuer]"
		var/visibility = bounty_preset_visibility(profile, preset["visibility"])
		if(visibility)
			html += "<br>[visibility]"
		switch(preset["recognition"])
			if(BOUNTY_RECOGNITION_FACE)
				html += "<br>Recognized only with face exposed"
			if(BOUNTY_RECOGNITION_ALWAYS)
				html += "<br>Recognized even while masked"
		var/crime = preset["crime"]
		var/reason = crime ? html_encode(crime) : "Default reason"
		html += "<br>Reason: [reason]</div>"
	return jointext(html, "")

/mob/dead/new_player/proc/open_bounty_presets(profile)
	if(editing_bounty_preset || !can_edit_bounty_presets() || !GLOB.bounty_preset_labels[profile])
		return
	var/datum/preferences/prefs = client.prefs
	var/slot = prefs.default_slot
	var/revision = prefs.bounty_preset_slot_revision
	editing_bounty_preset = TRUE
	edit_bounty_preset(prefs, slot, revision, profile)
	editing_bounty_preset = FALSE
	if(can_edit_bounty_presets())
		VillainChoices()

/mob/dead/new_player/proc/edit_bounty_preset(datum/preferences/prefs, slot, revision, profile)
	var/label = GLOB.bounty_preset_labels[profile]
	var/mode = tgui_input_list(src, "How should [prefs.real_name]'s [label] bounty be set?", "[label] Bounty Preset", list("Set preset", "Ask at spawn"))
	if(!mode || !can_save_bounty_preset(prefs, slot, revision))
		return

	var/list/updated = prefs.bounty_presets.Copy()
	if(mode == "Ask at spawn")
		updated -= profile
	else
		var/list/preset = prompt_bounty_preset(src, profile, updated[profile])
		if(!preset || !can_save_bounty_preset(prefs, slot, revision))
			return
		updated[profile] = preset
		updated = sanitize_character_bounty_presets(updated)
		if(!updated[profile])
			return

	if(!prefs.save_bounty_presets(updated, slot))
		to_chat(src, span_warning("Your bounty preset could not be saved."))
		return
	prefs.bounty_presets = updated
	to_chat(src, span_notice(mode == "Ask at spawn" ? "[profile] bounty choices will be asked at spawn." : "[profile] bounty preset saved."))

/mob/dead/new_player/proc/can_save_bounty_preset(datum/preferences/prefs, slot, revision)
	return can_edit_bounty_presets() && client.prefs == prefs && prefs.default_slot == slot && prefs.bounty_preset_slot_revision == revision

// this menu allows players 2 boost their stats to wretch tier (+12 weight) & choose between DE / Heavy Armor
/mob/living/carbon/human/var/datum/antag_setup/antag_setup

/datum/antag_setup
	var/mob/living/carbon/human/user
	var/list/stats = list()
	var/list/defaults = list()
	var/chosen_trait
	var/budget = 12
	var/static/list/stat_keys = list(STATKEY_STR, STATKEY_PER, STATKEY_INT, STATKEY_CON, STATKEY_WIL, STATKEY_SPD)

/datum/antag_setup/New(mob/living/carbon/human/H)
	user = H
	H.antag_setup = src
	RegisterSignal(H, COMSIG_MOB_LOGIN, PROC_REF(queue_open_menu))
	RegisterSignal(H, COMSIG_QDELETING, PROC_REF(on_user_deleted))
	queue_open_menu()

/datum/antag_setup/Destroy()
	if(user)
		UnregisterSignal(user, list(COMSIG_MOB_LOGIN, COMSIG_QDELETING))
		if(user.antag_setup == src)
			user.antag_setup = null
			if(length(defaults) && !QDELETED(user))
				user << browse(null, "window=antagsetup")
	user = null
	return ..()

/datum/antag_setup/proc/on_user_deleted(datum/source)
	SIGNAL_HANDLER
	qdel(src)

/datum/antag_setup/proc/queue_open_menu(datum/source)
	SIGNAL_HANDLER
	addtimer(CALLBACK(src, PROC_REF(try_open_menu)), 0, TIMER_UNIQUE)

/datum/antag_setup/proc/try_open_menu()
	var/client/player = user?.client
	if(!player || player.mob != user || SSrole_class_handler.class_select_handlers[player.ckey])
		return
	// Selecting a subclass can close its browser before the outfit prompts finish.
	if(!user.credits_equipment_ready)
		return
	// Sample stats after the subclass and its outfit have been applied.
	if(!length(defaults))
		for(var/key in stat_keys)
			stats[key] = user.get_stat_level(key)
			defaults[key] = stats[key]
	open_menu()

/datum/antag_setup/proc/statweight(key)
	if(key == STATKEY_STR || key == STATKEY_SPD)
		return 2
	return 1

/datum/antag_setup/proc/statspent()
	. = 0
	for(var/key in stat_keys)
		. += (stats[key] - defaults[key]) * statweight(key)

/datum/antag_setup/proc/open_menu()
	var/contents = "Points remaining: [budget - statspent()]</center><BR>"
	contents += "--------------<BR>"
	for(var/key in stat_keys)
		contents += "<b>[capitalize(key)]</b> ([statweight(key)]x): [stats[key]] "
		contents += "<a href='?src=[REF(src)];raise=[key]'>\[+\]</a> "
		contents += "<a href='?src=[REF(src)];lower=[key]'>\[-\]</a><BR>"
	contents += "--------------<BR>"
	contents += "<b>Choose a trait:</b><BR>"
	contents += "<a href='?src=[REF(src)];trait=dodge'>Dodge Expert</a><BR>"
	contents += "<a href='?src=[REF(src)];trait=heavy'>Heavy Armor</a><BR>"
	contents += "Chosen: [chosen_trait]<BR>"
	contents += "--------------<BR>"
	contents += "<center><a href='?src=[REF(src)];confirm=1'>\[CONFIRM\]</a></center>"
	var/datum/browser/noclose/popup = new(user, "antagsetup", "Take Up Arms", 300, 420)
	popup.set_content(contents)
	popup.open(FALSE)

/datum/antag_setup/Topic(href, href_list)
	if(usr != user || user?.antag_setup != src || !length(defaults))
		return
	if(href_list["raise"])
		var/key = href_list["raise"]
		if(stats[key] < 20 && (budget - statspent()) >= statweight(key))
			stats[key] += 1
		open_menu()
	if(href_list["lower"])
		var/key = href_list["lower"]
		if(stats[key] > defaults[key])
			stats[key] -= 1
		open_menu()
	if(href_list["trait"])
		if(href_list["trait"] == "dodge")
			chosen_trait = TRAIT_DODGEEXPERT
		if(href_list["trait"] == "heavy")
			chosen_trait = TRAIT_HEAVYARMOR
		open_menu()
	if(href_list["confirm"])
		if(!chosen_trait)
			to_chat(user, span_warning("Choose a trait."))
			return
		for(var/key in stat_keys)
			var/diff = stats[key] - defaults[key]
			if(diff)
				user.change_stat(key, diff)
		ADD_TRAIT(user, chosen_trait, TRAIT_GENERIC)
		qdel(src)

