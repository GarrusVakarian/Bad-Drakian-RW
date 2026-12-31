#define LINKIFY_READY(string, value) "<a href='byond://?src=[REF(src)];ready=[value]'>[string]</a>"

/mob/dead/new_player
	var/ready = 0
	var/spawning = 0//Referenced when you want to delete the new_player later on in the code.
	var/tmp/latejoin_in_progress = FALSE
	var/familiar_spawn_at_carriage = FALSE
	var/topjob = "Hero!"
	flags_1 = NONE

	invisibility = INVISIBILITY_ABSTRACT

//	hud_type = /datum/hud/new_player

	density = FALSE
	stat = DEAD
	hud_possible = list()

	var/mob/living/new_character	//for instant transfer once the round is set up

	//Used to make sure someone doesn't get spammed with messages if they're ineligible for roles
	var/ineligible_for_roles = FALSE

/mob/dead/new_player/Initialize(mapload)
//	if(client && SSticker.state == GAME_STATE_STARTUP)
//		var/atom/movable/screen/splash/S = new(client, TRUE, TRUE)
//		S.Fade(TRUE)

	if(length(GLOB.newplayer_start))
		forceMove(pick(GLOB.newplayer_start))
	else
		forceMove(locate(1,1,1))

	ComponentInitialize()

	. = ..()

	GLOB.new_player_list += src

/mob/dead/new_player/Destroy()
	release_unspawned_wild_familiar_slot()
	set_lobby_ready(PLAYER_NOT_READY)
	GLOB.new_player_list -= src
	return ..()


///Say verb
/mob/dead/new_player/say_verb(message as text)
	set name = "Say"
	set category = null
	set hidden = 1

#ifdef MATURESERVER

	if(message)
		client?.ooc(message)

#endif

/mob/dead/new_player/prepare_huds()
	return

/mob/dead/new_player/proc/new_player_panel()
/*
	var/output = "<center>"
	if(SSticker.current_state <= GAME_STATE_PREGAME)
		switch(ready)
			if(PLAYER_NOT_READY)
				output += "<p>[LINKIFY_READY("READY", PLAYER_READY_TO_PLAY)] | <b>UNREADY</b></p>"
			if(PLAYER_READY_TO_PLAY)
				output += "<p><b>READY</b> | [LINKIFY_READY("UNREADY", PLAYER_NOT_READY)]</p>"
			if(PLAYER_READY_TO_OBSERVE)
				output += "<p>[LINKIFY_READY("READY", PLAYER_READY_TO_PLAY)]</p>"
				output += "<p>[LINKIFY_READY("UNREADY", PLAYER_NOT_READY)]</p>"
	else
//		output += "<p><a href='byond://?src=[REF(src)];manifest=1'>View the Crew Manifest</a></p>"
//		output += "<p><a href='byond://?src=[REF(src)];manifest=1'>FOLK</a></p>"
		output += "<p><a href='byond://?src=[REF(src)];late_join=1'>LATEJOIN</a></p>"
	output += "<p><a href='byond://?src=[REF(src)];show_preferences=1'>CHARACTER</a></p>"

//	output += "<p><a href='byond://?src=[REF(src)];show_options=1'>OPTIONS</a></p>"

	output += "<p><a href='byond://?src=[REF(src)];show_keybinds=1'>KEYBINDS</a></p>"

	if(!IsGuestKey(src.key))
		if (SSdbcore.Connect())
			var/isadmin = 0
			if(src.client && src.client.holder)
				isadmin = 1
			var/datum/db_query/query_get_new_polls = SSdbcore.NewQuery("SELECT id FROM [format_table_name("poll_question")] WHERE [(isadmin ? "" : "adminonly = false AND")] Now() BETWEEN starttime AND endtime AND id NOT IN (SELECT pollid FROM [format_table_name("poll_vote")] WHERE ckey = \"[sanitizeSQL(ckey)]\") AND id NOT IN (SELECT pollid FROM [format_table_name("poll_textreply")] WHERE ckey = \"[sanitizeSQL(ckey)]\")")
			var/rs = REF(src)
			if(query_get_new_polls.Execute())
				var/newpoll = 0
				if(query_get_new_polls.NextRow())
					newpoll = 1

				if(newpoll)
					output += "<p><b><a href='byond://?src=[rs];showpoll=1'>Show Player Polls</A> (NEW!)</b></p>"
				else
					output += "<p><a href='byond://?src=[rs];showpoll=1'>Show Player Polls</A></p>"
			qdel(query_get_new_polls)
			if(QDELETED(src))
				return

	output += "</center>"

	//src << browse(output,"window=playersetup;size=210x240;can_close=0")
	var/datum/browser/popup = new(src, "playersetup", "<div align='center'>LOBBY MENU</div>", 250, 200)
	popup.set_window_options("can_close=0")
	popup.set_content(output)
	popup.open(FALSE)*/
	if(client)
		if(client.prefs)
			client.prefs.ShowChoices(src, 4)

/mob/dead/new_player/proc/can_earn_early_riser_bonus()
	return ready == PLAYER_READY_TO_PLAY && client?.ckey && mind && has_roundstart_job_preferences()

/mob/dead/new_player/proc/has_roundstart_job_preferences()
	var/datum/preferences/prefs = client?.prefs
	return prefs && (prefs.joblessrole != RETURNTOLOBBY || length(prefs.job_preferences))

/mob/dead/new_player/proc/set_lobby_ready(new_ready)
	ready = new_ready
	if(!SSticker)
		return
	if(new_ready == PLAYER_READY_TO_PLAY)
		SSticker.early_riser_ready_queue |= src
	else
		SSticker.early_riser_ready_queue -= src

/mob/dead/new_player/Topic(href, href_list[])
	if(src != usr)
		return 0

	if(!client)
		return 0

	//Determines Relevent Population Cap
	var/relevant_cap
	var/hpc = CONFIG_GET(number/hard_popcap)
	var/epc = CONFIG_GET(number/extreme_popcap)
	if(hpc && epc)
		relevant_cap = min(hpc, epc)
	else
		relevant_cap = max(hpc, epc)

	if(href_list["show_preferences"])
		client.prefs.ShowChoices(src, 4)
		return 1

	if(href_list["show_options"])
		client.prefs.ShowChoices(src, 1)
		return 1

	if(href_list["show_keybinds"])
		client.prefs.ShowChoices(src, 3)
		return 1

	if(href_list["join_server"])
		var/target_server
		switch(href_list["join_server"])
			if("primary")
				target_server = "byond://ratwood.rip:22096"
			if("secondary")
				target_server = "byond://ratwood.rip:22099"

		if(!target_server)
			return 1

		if(alert(src, "Switch to [target_server]? This will close my current connection.", "Switch Server", "Yes", "No") != "Yes")
			return 1

		src << browse({"<a id='link' href='[target_server]'>[target_server]</a><script type='text/javascript'>document.getElementById('link').click();window.location='byond://winset?command=.quit'</script>"}, "border=0;titlebar=0;size=1x1;window=server_switch")
		to_chat(src, "<a href='[target_server]' style='color:#638500;text-decoration:underline;'><b>If I was not switched automatically, click here.</b></a>")
		return 1

	if(href_list["open_changelog"])
		client.changelog()
		return 1

	if(href_list["ready"])
		var/tready = text2num(href_list["ready"])
		//Avoid updating ready if we're after PREGAME (they should use latejoin instead)
		//This is likely not an actual issue but I don't have time to prove that this
		//no longer is required
		if(tready == PLAYER_NOT_READY)
			if(SSticker.job_change_locked)
				return
		if(SSticker.current_state <= GAME_STATE_PREGAME)
			if(tready == PLAYER_READY_TO_PLAY)
				if(length(client.prefs.flavortext) < MINIMUM_FLAVOR_TEXT)
					to_chat(src, span_boldwarning("You need a minimum of [MINIMUM_FLAVOR_TEXT] characters in your flavor text in order to play."))
					return
				if(length(client.prefs.ooc_notes) < MINIMUM_OOC_NOTES)
					to_chat(src, span_boldwarning("You need at least a few words in your OOC notes in order to play."))
					return

			if(ready != tready)
				if(tready == PLAYER_READY_TO_PLAY)
					warn_triumph_shortfall()
				set_lobby_ready(tready)
		//if it's post initialisation and they're trying to observe we do the needful

		if(!SSticker.current_state < GAME_STATE_PREGAME && tready == PLAYER_READY_TO_OBSERVE)
			set_lobby_ready(tready)
			make_me_an_observer()
			return

	if(href_list["refresh"])
		winshow(src, "preferencess_window", FALSE)
		src << browse(null, "window=preferences_browser")
//		src << browse(null, "window=playersetup") //closes the player setup window
		new_player_panel()

//	if(href_list["rpprompt"])
//		do_rp_prompt()
//		return

	if(href_list["late_join"])
		if(!SSticker?.IsRoundInProgress())
			to_chat(usr, span_boldwarning("The game is starting. You cannot join yet."))
			return

		if(client && client.prefs.is_active_migrant())
			to_chat(usr, span_boldwarning("You are in the migrant queue."))
			return

		if(href_list["late_join"] == "override")
			LateChoices()
			return
/*#ifdef MATURESERVER
		if(key && (world.time < GLOB.respawntimes[key] + RESPAWNTIME))
			to_chat(usr, span_warning("I can return in [GLOB.respawntimes[key] + RESPAWNTIME - world.time]."))
			return
#else*/


		var/timetojoin = 5 MINUTES
#ifdef ALLOWPLAY
		timetojoin = 1 SECONDS
#endif
#ifdef TESTSERVER
		timetojoin = 0
#endif
		if(SSticker.round_start_time)
			if(world.time < SSticker.round_start_time + timetojoin)
				var/ttime = round((SSticker.round_start_time + timetojoin - world.time) / 10)
				var/list/choicez = list("Not yet.", "You cannot join yet.", "It won't work yet.", "Please be patient.", "Try again later.", "Late-joining is not yet possible.")
				to_chat(usr, span_warning("[pick(choicez)] ([ttime])."))
				return

		var/plevel = 0
		if(ismob(usr))
			var/mob/user = usr
			if(user.client)
				plevel = user.client.patreonlevel()
		if(!IsPatreon(ckey))
			if(SSticker.queued_players.len || (relevant_cap && living_player_count() >= relevant_cap && !(ckey(key) in GLOB.admin_datums) && plevel < 1))
				to_chat(usr, span_danger("[CONFIG_GET(string/hard_popcap_message)]"))

				var/queue_position = SSticker.queued_players.Find(usr)
				if(queue_position == 1)
					to_chat(usr, span_notice("Thou art next in line to join the game. You will be notified when a slot opens up."))
				else if(queue_position)
					to_chat(usr, span_notice("Thou art [queue_position-1] players in front of you in the queue to join the game."))
				else
					SSticker.queued_players += usr
					to_chat(usr, span_notice("Thou have been added to the queue to join the game. Your position in queue is [SSticker.queued_players.len]."))
				return
		LateChoices()

	if(href_list["villains"])
		VillainChoices()
		return

	if(href_list["villain_latejoin"])
		var/role = href_list["villain_latejoin"]
		if(!SSgamemode.latejoin_villain_open(role))
			to_chat(src, span_warning("That villain slot is no longer available."))
		else if(!meets_antagonist_min_pq(client.ckey, role))
			to_chat(src, span_warning("You need [get_antagonist_min_pq(role)] Player Quality to join as [role]."))
		else
			LateChoices(latejoin_villain = role)
		return

	if(href_list["bounty_presets"] && usr == src)
		open_bounty_presets(href_list["bounty_presets"])
		return

	if(href_list["villain_pref"])
		if(SSticker.current_state > GAME_STATE_PREGAME)
			return
		var/datum/job/J = SSjob.GetJob(href_list["villain_pref"])
		if(!J || !(J.title in GLOB.villain_positions))
			return
		var/jpval = null
		switch(text2num(href_list["level"]))
			if(1)
				jpval = JP_HIGH
			if(2)
				jpval = JP_MEDIUM
			if(3)
				jpval = JP_LOW
		client.prefs.SetJobPreferenceLevel(J, jpval)
		VillainChoices()
		return

	if(href_list["manifest"])
		ViewManifest()

	if(href_list["wild_familiar_setup"])
		if(SSticker?.IsRoundInProgress() && !spawning && !latejoin_in_progress)
			client.prefs?.familiar_prefs?.fam_show_ui(src)
		return

	if(href_list["SelectedJob"])
		if(!SSticker?.IsRoundInProgress())
			to_chat(usr, span_danger("The round is either not ready, or has already finished..."))
			return

		if(!GLOB.enter_allowed)
			to_chat(usr, span_notice("There is a lock on entering the game!"))
			return

		if(SSticker.queued_players.len && !(ckey(key) in GLOB.admin_datums))
			if((living_player_count() >= relevant_cap) || (src != SSticker.queued_players[1]))
				to_chat(usr, span_warning("Server is full."))
				return

		if(client && client.prefs.is_active_migrant())
			to_chat(usr, span_boldwarning("You are in the migrant queue."))
			return

		if(length(client.prefs.flavortext) < MINIMUM_FLAVOR_TEXT)
			to_chat(usr, span_boldwarning("You need a minimum of [MINIMUM_FLAVOR_TEXT] characters in your flavor text in order to play."))
			return

		if(length(client.prefs.ooc_notes) < MINIMUM_OOC_NOTES)
			to_chat(src, span_boldwarning("You need at least a few words in your OOC notes in order to play."))
			return

		AttemptLateSpawn(href_list["SelectedJob"], latejoin_villain = href_list["latejoin_villain"])
		return

	if(!ready && href_list["preference"])
		if(client)
			client.prefs.process_link(src, href_list)
	else if(!href_list["late_join"])
		new_player_panel()

	if(href_list["showpoll"])
		handle_player_polling()
		return

	if(href_list["viewpoll"])
		var/datum/poll_question/poll = locate(href_list["viewpoll"]) in GLOB.polls
		poll_player(poll)

	if(href_list["votepollref"])
		var/datum/poll_question/poll = locate(href_list["votepollref"]) in GLOB.polls
		vote_on_poll_handler(poll, href_list)

/mob/dead/new_player/verb/do_rp_prompt()
	set name = "Lore Primer"
	set category = "IC"
	client?.lore_primer_guide()

//When you cop out of the round (NB: this HAS A SLEEP FOR PLAYER INPUT IN IT)
/mob/dead/new_player/proc/make_me_an_observer()
	if(QDELETED(src) || !src.client)
		set_lobby_ready(PLAYER_NOT_READY)
		return FALSE

	var/this_is_like_playing_right = alert(src,"Are you sure you wish to observe? Playing is a lot more fun.","SPECTATE","Yes","No")

	if(latejoin_in_progress || spawning)
		return FALSE
	if(QDELETED(src) || !src.client || this_is_like_playing_right != "Yes")
		set_lobby_ready(PLAYER_NOT_READY)
		src << browse(null, "window=playersetup") //closes the player setup window
		new_player_panel()
		return FALSE

	var/mob/dead/observer/observer	// Transfer safety to observer spawning proc.
	if(check_rights(R_WATCH, FALSE))
		observer = new /mob/dead/observer/admin(src)
	else
		observer = new /mob/dead/observer/rogue/nodraw(src)
	spawning = TRUE

	observer.started_as_observer = TRUE
	close_spawn_windows()
	var/obj/effect/landmark/observer_start/O = locate(/obj/effect/landmark/observer_start) in GLOB.landmarks_list
	to_chat(src, span_notice("Now teleporting."))
	if (O)
		observer.forceMove(O.loc)
	else
		to_chat(src, span_notice("Teleporting failed. Ahelp an admin please"))
		stack_trace("There's no freaking observer landmark available on this map or you're making observers before the map is initialised")
	observer.key = key
	observer.client = client
	observer.set_ghost_appearance()
	if(observer.client)
		observer.client.update_ooc_verb_visibility()
	if(observer.client && observer.client.prefs)
		observer.real_name = observer.client.prefs.real_name
		observer.name = observer.real_name
	var/mob/dead/observer/admin/admin_observer = observer
	if(istype(admin_observer))
		admin_observer.apply_admin_ghost_name()
	observer.update_icon()
	observer.stop_sound_channel(CHANNEL_LOBBYMUSIC)
	// A lobby observer has no body to return to. Release only the mind we're discarding.
	if(mind && observer.mind == mind)
		observer.mind = null
	QDEL_NULL(mind)
	qdel(src)
	return TRUE

/proc/get_job_unavailable_error_message(retval, jobtitle, mob/player)
	switch(retval)
		if(JOB_AVAILABLE)
			return "[jobtitle] is available."
		if(JOB_UNAVAILABLE_GENERIC)
			return "[jobtitle] is unavailable."
		if(JOB_UNAVAILABLE_BANNED)
			return "You are currently banned from [jobtitle]."
		if(JOB_UNAVAILABLE_PLAYTIME)
			return "You do not have enough relevant playtime for [jobtitle]."
		if(JOB_UNAVAILABLE_ACCOUNTAGE)
			return "Your account is not old enough for [jobtitle]."
		if(JOB_UNAVAILABLE_SLOTFULL)
			return "[jobtitle] is already filled to capacity."
		if(JOB_UNAVAILABLE_RACE)
			return "[jobtitle] is not meant for your kind."
		if(JOB_UNAVAILABLE_SEX)
			return "[jobtitle] is not meant for your lesser sex."
		if(JOB_UNAVAILABLE_AGE)
			return "[jobtitle] is not meant for your age."
		if(JOB_UNAVAILABLE_PATRON)
			return "[jobtitle] requires more faith."
		if(JOB_UNAVAILABLE_LASTCLASS)
			return "You have played [jobtitle] recently."
		if(JOB_UNAVAILABLE_JOB_COOLDOWN)
			if(player?.ckey in GLOB.job_respawn_delays)
				var/remaining_time = round((GLOB.job_respawn_delays[player.ckey] - world.time) / 10)
				return "You must wait [remaining_time] seconds before playing as an [jobtitle] again."
		if(JOB_UNAVAILABLE_VIRTUESVICE)
			return "[jobtitle] is restricted by your Virtues or Vices."
		if(JOB_UNAVAILABLE_PQ)
			var/datum/job/job = SSjob.GetJob(jobtitle)
			var/player_pq = get_playerquality(player?.ckey)
			var/pq_help = "You can earn PQ by playing roles that award round contribution points or by being commended by other players."
			if(job && !isnull(job.min_pq) && isnum(player_pq) && player_pq < job.min_pq)
				var/message = "You do not meet the Player Quality requirement for [jobtitle]. (Required: [job.min_pq], Your PQ: [player_pq]) [pq_help]"
				if(player_pq == 0)
					message += " Try the Towner role to get started."
				return message
			if(job && !isnull(job.max_pq) && isnum(player_pq) && player_pq > job.max_pq)
				return "You exceed the Player Quality requirement for [jobtitle]. (Maximum: [job.max_pq], Your PQ: [player_pq])"
			return "You do not meet the Player Quality requirement for [jobtitle]. [pq_help]"
	return "Error: Unknown job availability."

//used for latejoining
/mob/dead/new_player/proc/IsJobUnavailable(rank, latejoin = FALSE)
	if(QDELETED(src))
		return JOB_UNAVAILABLE_GENERIC
	if(has_world_trait(/datum/world_trait/skeleton_siege))
		if(rank != "Skeleton")
			return JOB_UNAVAILABLE_GENERIC
		else
			return JOB_AVAILABLE
	else
		if(rank == "Skeleton")
			return JOB_UNAVAILABLE_GENERIC

	if(has_world_trait(/datum/world_trait/goblin_siege))
		if(rank != "Goblin")
			return JOB_UNAVAILABLE_GENERIC
		else
			return JOB_AVAILABLE
	else
		if(rank == "Goblin")
			return JOB_UNAVAILABLE_GENERIC

	var/datum/job/job = SSjob.GetJob(rank)
	if(!job)
		return JOB_UNAVAILABLE_GENERIC
	if(CONFIG_GET(flag/usewhitelist))
		if(job.whitelist_req && !client.whitelisted())
			return JOB_UNAVAILABLE_GENERIC
	if(!job.bypass_jobban)
		var/ban_roles = latejoin && rank == ROLE_ASSASSIN ? list(ROLE_ASSASSIN, ROLE_SYNDICATE) : rank
		if(is_banned_from(ckey, ban_roles))
			return JOB_UNAVAILABLE_BANNED
		if(client.blacklisted())
			return JOB_UNAVAILABLE_BANNED
	if(!job.player_old_enough(client))
		return JOB_UNAVAILABLE_ACCOUNTAGE
	if(job.required_playtime_remaining(client))
		return JOB_UNAVAILABLE_PLAYTIME
	if(job.plevel_req > client.patreonlevel())
		testing("PATREONLEVEL [client.patreonlevel()] req [job.plevel_req]")
		return JOB_UNAVAILABLE_GENERIC
	#ifdef USES_PQ
	if(!job.required || latejoin)
		if(!isnull(job.min_pq) && (get_playerquality(ckey) < job.min_pq))
			return JOB_UNAVAILABLE_PQ
		if(!isnull(job.max_pq) && (get_playerquality(ckey) > job.max_pq))
			return JOB_UNAVAILABLE_PQ
	#endif
	var/datum/species/pref_species = client.prefs.pref_species
	if(!job.is_species_allowed(pref_species.type))
		return JOB_UNAVAILABLE_RACE
	var/list/allowed_sexes = list()
	if(length(job.allowed_sexes))
		allowed_sexes |= job.allowed_sexes
	if(!job.immune_to_genderswap && pref_species?.gender_swapping)
		if(MALE in job.allowed_sexes)
			allowed_sexes -= MALE
			allowed_sexes += FEMALE
		if(FEMALE in job.allowed_sexes)
			allowed_sexes -= FEMALE
			allowed_sexes += MALE
	if(length(allowed_sexes) && !(client.prefs.gender in allowed_sexes))
		return JOB_UNAVAILABLE_SEX
	if(length(job.allowed_ages) && !(client.prefs.age in job.allowed_ages))
		return JOB_UNAVAILABLE_AGE
	if(length(job.allowed_patrons) && !(client.prefs.selected_patron.type in job.allowed_patrons))
		return JOB_UNAVAILABLE_PATRON
	if((client.prefs.lastclass == job.title) && !job.bypass_lastclass)
		return JOB_UNAVAILABLE_LASTCLASS
	// Check if the player is on cooldown for the hiv+ role
	if((job.same_job_respawn_delay) && (ckey in GLOB.job_respawn_delays))
		if(world.time < GLOB.job_respawn_delays[ckey])
			return JOB_UNAVAILABLE_JOB_COOLDOWN
	if((job.current_positions >= job.total_positions) && job.total_positions != -1)
		if(job.title == "Assistant")
			if(isnum(client.player_age) && client.player_age <= 14) //Newbies can always be assistants
				return JOB_AVAILABLE
			for(var/datum/job/J in SSjob.occupations)
				if(J && J.current_positions < J.total_positions && J.title != job.title)
					return JOB_UNAVAILABLE_SLOTFULL
		else
			return JOB_UNAVAILABLE_SLOTFULL
	if(length(job.vice_restrictions) || length(job.virtue_restrictions))
		if((client.prefs.virtue?.type in job.virtue_restrictions) || (client.prefs.virtuetwo?.type in job.virtue_restrictions))
			return JOB_UNAVAILABLE_VIRTUESVICE
		if(SSjob.has_restricted_vice(client.prefs, job))
			return JOB_UNAVAILABLE_VIRTUESVICE
//	if(job.title == "Adventurer" && latejoin)
//		for(var/datum/job/J in SSjob.occupations)
//			if(J && J.total_positions && J.current_positions < 1 && J.title != job.title && (IsJobUnavailable(J.title))
//				return JOB_UNAVAILABLE_GENERIC //we can't play adventurer if there isn't 1 of every other job that we can play
	if(latejoin && !job.special_check_latejoin(client))
		return JOB_UNAVAILABLE_GENERIC
	return JOB_AVAILABLE

/mob/dead/new_player/proc/AttemptLateSpawn(rank, latejoin_villain = null, award_early_riser = FALSE)
	if(rank == ROLE_WILD_FAMILIAR)
		return FALSE
	if(spawning || latejoin_in_progress || !client || !mind)
		return FALSE
	var/client/join_client = client
	var/datum/mind/join_mind = mind
	if(rank == "Enslaved Adventurer" && istype(SSmapping?.map_adjustment, /datum/map_adjustment/template/rockhill))
		to_chat(src, span_warning("Enslaved Adventurer is roundstart-only on Rockhill."))
		return FALSE

	var/error = IsJobUnavailable(rank, TRUE)
	if(error != JOB_AVAILABLE)
		to_chat(src, span_warning("[get_job_unavailable_error_message(error, rank, src)]"))
		return FALSE

	if(SSticker.late_join_disabled)
		alert(src, "Something went bad.")
		return FALSE

	var/datum/job/job = SSjob.GetJob(rank)
	if(latejoin_villain)
		if(!SSgamemode.latejoin_villain_open(latejoin_villain))
			to_chat(src, span_warning("That villain slot is no longer available."))
			return FALSE
		if(!SSgamemode.is_latejoin_villain_job(job))
			to_chat(src, span_warning("You cannot join as [latejoin_villain] with this job."))
			return FALSE
		if(QDELETED(join_client) || client != join_client)
			return FALSE
		if(!meets_antagonist_min_pq(join_client.ckey, latejoin_villain))
			to_chat(src, span_warning("You need [get_antagonist_min_pq(latejoin_villain)] Player Quality to join as [latejoin_villain]."))
			return FALSE
		if(is_banned_from(join_client.ckey, list(ROLE_SYNDICATE, latejoin_villain)))
			to_chat(src, span_warning("You are banned from joining as [latejoin_villain]."))
			return FALSE

	// Eligibility lookups can yield while another player joins or this client leaves the lobby.
	if(QDELETED(src) || spawning || latejoin_in_progress || client != join_client || mind != join_mind || join_client.mob != src)
		return FALSE
	if(latejoin_villain)
		if(!SSgamemode.latejoin_villain_open(latejoin_villain))
			to_chat(src, span_warning("That villain slot is no longer available."))
			return FALSE
		SSgamemode.latejoin_villain_slots[latejoin_villain]--
	latejoin_in_progress = TRUE
/*
	var/arrivals_docked = TRUE
	if(SSshuttle.arrivals)
		close_spawn_windows()	//In case we get held up
		if(SSshuttle.arrivals.damaged && CONFIG_GET(flag/arrivals_shuttle_require_safe_latejoin))
			src << alert("WEIRD!")
			return FALSE

		if(CONFIG_GET(flag/arrivals_shuttle_require_undocked))
			SSshuttle.arrivals.RequireUndocked(src)
		arrivals_docked = SSshuttle.arrivals.mode != SHUTTLE_CALL
*/

	//Remove the player from the join queue if he was in one and reset the timer
	SSticker.queued_players -= src
	SSticker.queue_delay = 4

	testing("basedtest 1")

	var/previous_rank = join_mind.assigned_role
	if(!SSjob.AssignRole(src, rank, TRUE))
		if(latejoin_villain)
			SSgamemode.latejoin_villain_slots[latejoin_villain]++
		latejoin_in_progress = FALSE
		return FALSE
	if(QDELETED(src) || client != join_client || mind != join_mind)
		if(latejoin_villain)
			SSgamemode.latejoin_villain_slots[latejoin_villain]++
		reset_failed_latejoin(rank, previous_rank)
		return FALSE
	testing("basedtest 2")
	var/mob/living/character = create_character(TRUE)	//creates the human and transfers vars and mind
	if(QDELETED(character))
		if(latejoin_villain)
			SSgamemode.latejoin_villain_slots[latejoin_villain]++
		reset_failed_latejoin(rank, previous_rank)
		return FALSE
	testing("basedtest 3")
	character.islatejoin = TRUE
	var/equip = SSjob.EquipRank(character, rank, TRUE)
	testing("basedtest 4")

	if(isliving(equip))	//Borgs get borged in the equip, so we need to make sure we handle the new mob.
		character = equip

	testing("basedtest 5")

	if(job && !job.override_latejoin_spawn(character))
		testing("basedtest 6")
		SSjob.SendToLateJoin(character)
		testing("basedtest 7")
//		if(!arrivals_docked)
		var/atom/movable/screen/splash/Spl = new(character.client, TRUE)
		Spl.Fade(TRUE)
//			character.playsound_local(get_turf(character), 'sound/blank.ogg', 25)


	SSticker.minds += character.mind

	var/mob/living/carbon/human/humanc
	if(ishuman(character))
		humanc = character	//Let's retypecast the var to be human,
	if(latejoin_villain == ROLE_WEREWOLF && !SSgamemode.assign_latejoin_werewolf(humanc, job, join_client, join_mind))
		SSgamemode.latejoin_villain_slots[latejoin_villain]++
		to_chat(character, span_warning("Your Werewolf assignment failed. You joined as your chosen job."))
	if(latejoin_villain == ROLE_DREAMWALKER)
		if(humanc && humanc.client == join_client && humanc.mind == join_mind)
			humanc.queue_latejoin_dreamwalker()
		else
			SSgamemode.latejoin_villain_slots[latejoin_villain]++
/*
	if(humanc)	//These procs all expect humans
		GLOB.data_core.manifest_inject(humanc)
		if(SSshuttle.arrivals)
			SSshuttle.arrivals.QueueAnnounce(humanc, rank)
		else
			AnnounceArrival(humanc, rank)
		AddEmploymentContract(humanc)
		if(GLOB.highlander)
			to_chat(humanc, span_danger("<i>THERE CAN BE ONLY ONE!!!</i>"))
			humanc.make_scottish()

		if(GLOB.summon_guns_triggered)
			give_guns(humanc)
		if(GLOB.summon_magic_triggered)
			give_magic(humanc)
		if(GLOB.curse_of_madness_triggered)
			give_madness(humanc, GLOB.curse_of_madness_triggered)
*/
	GLOB.joined_player_list += character.ckey
/*
	if(CONFIG_GET(flag/allow_latejoin_antagonists) && humanc)	//Borgs aren't allowed to be antags. Will need to be tweaked if we get true latejoin ais.
		if(SSshuttle.emergency)
			switch(SSshuttle.emergency.mode)
				if(SHUTTLE_RECALL, SHUTTLE_IDLE)
					SSticker.mode.make_antag_chance(humanc)
				if(SHUTTLE_CALL)
					if(SSshuttle.emergency.timeLeft(1) > initial(SSshuttle.emergencyCallTime)*0.5)
						SSticker.mode.make_antag_chance(humanc)

	if(humanc && CONFIG_GET(flag/roundstart_traits))
		SSquirks.AssignQuirks(humanc, humanc.client, TRUE)*/
	if(humanc)
		var/fakekey = character.ckey
		if(character.ckey in GLOB.anonymize)
			fakekey = get_fake_key(character.ckey)
		GLOB.character_list[character.mobid] = "[fakekey] was [character.real_name] ([rank])<BR>"
		GLOB.character_ckey_list[character.real_name] = character.ckey
		log_character("[character.ckey] ([fakekey]) - [character.real_name] - [rank]")
	if(GLOB.respawncounts[character.ckey])
		var/AN = GLOB.respawncounts[character.ckey]
		AN++
		GLOB.respawncounts[character.ckey] = AN
	else
		GLOB.respawncounts[character.ckey] = 1
//	add_roundplayed(character.ckey)
	if(award_early_riser && character.client == join_client && character.mind == join_mind)
		SSticker.award_early_riser_bonus(character)
	if(humanc)
		SSrole_class_handler.setup_class_handler(humanc, at_spawn = TRUE)
		try_apply_character_post_equipment(humanc)
		if(humanc.latejoin_dreamwalker_pending && !SSrole_class_handler.class_select_handlers[humanc.ckey])
			humanc.finish_latejoin_dreamwalker()
	character.update_energy(refill = TRUE)
	SStriumphs.earned_leaderboard.record_character(character.ckey, character.real_name)
	log_manifest(character.mind.key,character.mind,character,latejoin = TRUE)
	if(character.client)
		character.client.update_ooc_verb_visibility()

/mob/dead/new_player/proc/warn_triumph_shortfall()
	var/datum/preferences/prefs = client?.prefs
	if(!prefs)
		return

	// Estimate the cost of the saved build before role and trait restrictions are applied.
	var/required_triumphs = prefs.get_triumph_collateral()
	var/heretic = istype(prefs.selected_patron, /datum/patron/inhumen)
	if(virtue_check(prefs.virtue, heretic))
		required_triumphs += prefs.virtue.triumph_cost
	if(prefs.statpack?.name == "Virtuous" && virtue_check(prefs.virtuetwo, heretic) && !prefs.check_pick_virtue_conflict(prefs.virtuetwo.type, prefs.virtue?.type))
		required_triumphs += prefs.virtuetwo.triumph_cost
	if(background_check(prefs.virtue_background))
		required_triumphs += prefs.virtue_background.triumph_cost

	var/list/vices = list()
	for(var/i = 1 to 6)
		var/datum/charflaw/vice = prefs.vars["vice[i]"]
		if(vice)
			vices += vice
	if(!length(vices) && prefs.charflaw)
		vices += prefs.charflaw
	for(var/datum/charflaw/noflaw/no_flaw in vices)
		required_triumphs += NO_FLAW_TRIUMPH_COST

	if(required_triumphs <= 0)
		return
	var/available_triumphs = get_triumphs()
	if(available_triumphs < required_triumphs)
		to_chat(src, span_boldwarning("Your character setup costs [required_triumphs] Triumphs, and you have [available_triumphs]. You can still play, but some paid choices may be skipped. You can change them in Character Setup."))

/mob/dead/new_player/proc/LateChoices(latejoin_villain = null)
	if(!client)
		return
	warn_triumph_shortfall()
	var/list/dat = list("<div class='notice' style='font-style: normal; font-size: 14px; margin-bottom: 2px; padding-bottom: 0px'>Round Duration: [DisplayTimeText(world.time - SSticker.round_start_time, 1)]</div>")
	var/job_link_suffix = latejoin_villain ? ";latejoin_villain=[latejoin_villain]" : ""
	if(latejoin_villain)
		dat += "<div class='notice'>Choose the job you want to play as a [latejoin_villain].</div>"
	for(var/datum/job/prioritized_job in SSjob.prioritized_jobs)
		if(prioritized_job.current_positions >= prioritized_job.total_positions)
			SSjob.prioritized_jobs -= prioritized_job
	dat += "<table><tr><td valign='top'>"
	var/column_counter = 0

	var/list/omegalist = list()
	omegalist += list(GLOB.noble_positions)
	omegalist += list(GLOB.courtier_positions)
	omegalist += list(GLOB.garrison_positions)
	omegalist += list(GLOB.church_positions)
	omegalist += list(GLOB.dreamer_positions)
	omegalist += list(GLOB.inquisition_positions)
	omegalist += list(GLOB.yeoman_positions)
	omegalist += list(GLOB.peasant_positions)
	omegalist += list(GLOB.wanderer_positions)
	omegalist += list(GLOB.youngfolk_positions)
	omegalist += list(GLOB.tribal_positions)

	for(var/list/category in omegalist)
		if(!SSjob.name_occupations[category[1]])
			testing("HELP NO THING FOUND FOR [category[1]]")
			continue

		var/list/listed_jobs = list()
		for(var/job in category)
			var/datum/job/job_datum = SSjob.name_occupations[job]
			if(!job_datum || job_datum.total_positions == 0)
				continue
			if(latejoin_villain && !SSgamemode.is_latejoin_villain_job(job_datum))
				continue
			var/availability = IsJobUnavailable(job_datum.title, TRUE)
			if(availability == JOB_AVAILABLE || availability == JOB_UNAVAILABLE_PQ)
				listed_jobs[job] = availability

		var/show_wild_familiar = category == GLOB.wanderer_positions && !latejoin_villain
		var/datum/job/familiar_job = show_wild_familiar ? SSjob.GetJob(ROLE_WILD_FAMILIAR) : null
		if(length(listed_jobs) || familiar_job)
			var/cat_color = SSjob.name_occupations[category[1]].selection_color //use the color of the first job in the category (the department head) as the category color
			var/cat_name = ""
			switch (SSjob.name_occupations[category[1]].department_flag)
				if (NOBLEMEN)
					cat_name = "Nobles"
				if (COURTIERS)
					cat_name = "Courtiers"
				if (GARRISON)
					cat_name = "Garrison"
				if (CHURCHMEN)
					cat_name = "Churchmen"
				if (YEOMEN)
					cat_name = "Yeomen"
				if (PEASANTS)
					cat_name = "Peasants"
				if (YOUNGFOLK)
					cat_name = "Sidefolk"
				if (WANDERERS)
					cat_name = "Wanderers"
				if (INQUISITION)
					cat_name = "Inquisition"
				if (DREAMERS)
					cat_name = "Dreamers"
				if (TRIBAL)
					cat_name = "Tribe"

			dat += "<fieldset style='width: 185px; border: 2px solid [cat_color]; display: inline'>"
			dat += "<legend align='center' style='font-weight: bold; color: [cat_color]'>[cat_name]</legend>"

			if(has_world_trait(/datum/world_trait/skeleton_siege))
				dat += "<a class='job command' href='byond://?src=[REF(src)];SelectedJob=Skeleton'>BECOME AN EVIL SKELETON</a>"
				dat += "</fieldset><br>"
				column_counter++
				if(column_counter > 0 && (column_counter % 3 == 0))
					dat += "</td><td valign='top'>"
			if(has_world_trait(/datum/world_trait/goblin_siege))
				dat += "<a class='job command' href='byond://?src=[REF(src)];SelectedJob=Goblin'>BECOME A GOBLIN</a>"
				dat += "</fieldset><br>"
				column_counter++
				if(column_counter > 0 && (column_counter % 3 == 0))
					dat += "</td><td valign='top'>"

			if(has_world_trait(/datum/world_trait/skeleton_siege)|| has_world_trait(/datum/world_trait/goblin_siege))
				break

			for(var/job in listed_jobs)
				var/datum/job/job_datum = SSjob.name_occupations[job]
				var/availability_class = listed_jobs[job] == JOB_UNAVAILABLE_PQ ? " job-unavailable" : ""
				var/do_elaborate = job_datum.has_limited_subclasses()
				var/incompatible_href = length(job_datum.get_blocked_subclasses(client)) ? "<a href='?src=[REF(job_datum)];jobadvincomp=1'><b><font color = '#df1919'>(!!)</font></b></a>" : ""
				if(job_datum)
					var/command_bold = FALSE
					if(job in GLOB.noble_positions)
						command_bold = TRUE
					var/used_name = job_datum.display_title || job_datum.title
					if(client.prefs.pronouns == SHE_HER && job_datum.f_title)
						used_name = job_datum.f_title
					if(job_datum in SSjob.prioritized_jobs)
						dat += "<a class='job[command_bold][availability_class]' href='byond://?src=[REF(src)];SelectedJob=[job_datum.title][job_link_suffix]'><span class='priority'>[used_name] ([job_datum.current_positions])</span></a>"
					else
						dat += "<font size = 3>[incompatible_href][do_elaborate ? "<a href='?src=[REF(job_datum)];jobsubclassinfo=1'><b><font color = '#6b6743'>(!)</font></b></a>" : ""]<a class='[availability_class]' href='byond://?src=[REF(src)];SelectedJob=[job_datum.title][job_link_suffix]'>[command_bold ? "<b>" : ""][used_name] ([job_datum.current_positions]/[job_datum.total_positions])[command_bold ? "</b>" : ""]</a></font>"
						dat += "<br>"

			if(familiar_job)
				dat += "<font size=3><a href='byond://?src=[REF(src)];wild_familiar_setup=1'>[ROLE_WILD_FAMILIAR] ([familiar_job.current_positions]/[familiar_job.total_positions])</a></font><br>"

			dat += "</fieldset><br>"
			column_counter++
			if(column_counter > 0 && (column_counter % 4 == 0))
				dat += "</td><td valign='top'>"
	dat += "</td></tr></table></center>"
	dat += "</div></div>"
	var/datum/browser/popup = new(src, "latechoices", latejoin_villain ? "Choose Class as a [latejoin_villain]" : "Choose Class", 720, 580)
	popup.add_stylesheet("playeroptions", 'html/browser/playeroptions.css')
	popup.set_content(jointext(dat, ""))
	popup.open(FALSE) // 0 is passed to open so that it doesn't use the onclose() proc

/mob/dead/new_player/proc/reset_failed_latejoin(rank, previous_rank)
	if(rank != previous_rank)
		var/datum/job/job = SSjob.GetJob(rank)
		job.current_positions = max(job.current_positions - 1, 0)
		var/datum/job/previous_job = previous_rank ? SSjob.GetJob(previous_rank) : null
		if(previous_job)
			previous_job.current_positions++
		if(mind?.assigned_role == rank)
			mind.assigned_role = previous_rank
	if(QDELETED(src))
		return
	spawning = FALSE
	latejoin_in_progress = FALSE
	if(!client)
		key = null
		qdel(src)

/mob/dead/new_player/proc/create_character(transfer_after, gnoll_migrant = FALSE)
	spawning = 1
	close_spawn_windows()

	var/client/spawn_client = client
	var/frn = CONFIG_GET(flag/force_random_names)
	if(!frn)
		frn = is_banned_from(ckey, "Appearance")
	if(QDELETED(src) || !spawn_client || client != spawn_client)
		return
	var/mob/living/carbon/human/H = new(loc)
	if(frn)
		client.prefs.random_character()

	var/is_antag
	if(mind in GLOB.pre_setup_antags)
		is_antag = TRUE
	var/is_gnoll = gnoll_migrant || (mind?.assigned_role == "Gnoll")
	var/is_dragon = (mind?.assigned_role == "Dragon")

	client.prefs.copy_to(H, antagonist = is_antag, skip_normal_prefs = is_gnoll, dragon_special_race = is_dragon)
	if(!is_gnoll && H.craftingthing)
		H.craftingthing.pin_profile_owner = H.roleplay_ad_owner
		H.craftingthing.pin_profile_slot = H.roleplay_ad_slot
	H.dna.update_dna_identity()
	if(mind)
		if(transfer_after)
			mind.late_joiner = TRUE
		mind.active = 0					//we wish to transfer the key manually
		mind.transfer_to(H)					//won't transfer key since the mind is not active

	if(is_gnoll)
		var/gnoll_name = client?.prefs?.gnoll_prefs?.ensure_gnoll_name() || H.real_name
		H.real_name = gnoll_name
		H.name = gnoll_name
		H.dna.real_name = gnoll_name
	else if(!is_dragon)
		H.name = real_name

	. = H
	new_character = .

	H.after_creation()
	H.set_nutrition(rand(850, NUTRITION_LEVEL_FULL))
	H.set_hydration(rand(850, HYDRATION_LEVEL_FULL))

	if(transfer_after)
		transfer_character()
	H.set_spawn_name_reservation(H.real_name)


/// Clear a round-start assignment that never produced a body. The cleared role prevents double release.
/mob/dead/new_player/proc/release_unspawned_wild_familiar_slot()
	if(new_character || mind?.assigned_role != ROLE_WILD_FAMILIAR)
		return
	mind.assigned_role = null
	var/datum/job/familiar_job = SSjob.GetJob(ROLE_WILD_FAMILIAR)
	if(familiar_job)
		familiar_job.current_positions = max(0, familiar_job.current_positions - 1)

/mob/dead/new_player/proc/create_roundstart_familiar(list/fountains)
	var/datum/familiar_prefs/familiar_prefs = client?.prefs?.familiar_prefs
	if(!familiar_prefs?.has_valid_spawn_profile())
		to_chat(src, span_warning("I couldn't enter as a Wild Familiar. I need a complete familiar profile."))
		return FALSE
	var/turf/spawn_turf = familiar_spawn_at_carriage ? get_familiar_carriage_spawn_turf() : get_familiar_fountain_spawn_turf(fountains)
	if(!spawn_turf)
		to_chat(src, span_warning(familiar_spawn_at_carriage ? "The adventurer carriage spawn is unavailable." : "There is no open space beside a mana fountain."))
		return FALSE
	var/client/spawn_client = client
	spawning = TRUE
	var/mob/living/carbon/human/species/familiar/familiar = awaken_familiar(src, spawn_turf, defer_client = TRUE)
	if(!familiar)
		spawning = FALSE
		return FALSE
	new_character = familiar
	GLOB.familiar_queue -= spawn_client
	familiar.set_spawn_name_reservation(familiar.real_name)
	return TRUE


/mob/proc/after_creation()
	return

/mob/living/carbon/human/after_creation()
	if(dna?.species)
		dna.species.after_creation(src)
	roll_stats()

/mob/dead/new_player/proc/transfer_character()
	. = new_character
	if(.)
		new_character.key = key		//Manually transfer the key to log them in
		record_character_spawn(new_character.ckey)
		new_character.stop_sound_channel(CHANNEL_LOBBYMUSIC)
		var/area/joined_area = get_area(new_character.loc)
		if(joined_area)
			joined_area.on_joining_game(new_character)
		new_character.update_fov_angles()
		if(ishuman(new_character))
			var/mob/living/carbon/human/H = new_character
			H.publish_roleplay_ad(FALSE)
			// Automatic posting is silent; the character-creation editor already explains the feature.
			// if(H.roleplay_ad)
			//	to_chat(H, span_notice("Your saved roleplay ad has been posted. Open OOC > Roleplay Ad (View) to browse ads, or Roleplay Ad (Set) to edit or remove yours."))
		new_character = null
		qdel(src)

/mob/dead/new_player/proc/ViewManifest()
	src << browse(GLOB.data_core.get_manifest(OOC = 1), "window=manifest;size=387x420;can_close=1")

/mob/dead/new_player/Move()
	return 0


/mob/dead/new_player/proc/close_spawn_windows()

	src << browse(null, "window=latechoices") //closes late choices window
	src << browse(null, "window=villainchoices") //closes villain selection
	src << browse(null, "window=playersetup") //closes the player setup window
	src << browse(null, "window=preferences") //closes job selection
	if(client?.prefs)
		SStgui.close_user_uis(src, client.prefs)
	src << browse(null, "window=latechoices") //closes late job selection
	if(client?.prefs?.migrant)
		client.prefs.migrant.hide_ui() // Closes migrant menu
	src << browse(null, "window=familiar_prefs") // Closes familiar prefs menu

	SStriumphs.remove_triumph_buy_menu(client)

	winshow(src, "preferencess_window", FALSE)
	src << browse(null, "window=preferences_browser")
	src << browse(null, "window=lobby_window")
// Used to make sure that a player has a valid job preference setup, used to knock players out of eligibility for anything if their prefs don't make sense.
// A "valid job preference setup" in this situation means at least having one job set to low, or not having "return to lobby" enabled
// Prevents "antag rolling" by setting antag prefs on, all jobs to never, and "return to lobby if preferences not availible"
// Doing so would previously allow you to roll for antag, then send you back to lobby if you didn't get an antag role
// This also does some admin notification and logging as well, as well as some extra logic to make sure things don't go wrong
/mob/dead/new_player/proc/check_preferences()
	if(!client?.prefs)
		return FALSE
	if(has_roundstart_job_preferences())
		return TRUE
	// A player returning to lobby without any jobs can still have antagonist preferences set.
	if(!ineligible_for_roles)
		to_chat(src, span_danger("I need to pick a class to join as."))
	ineligible_for_roles = TRUE
	set_lobby_ready(PLAYER_NOT_READY)
	if(length(client.prefs.be_special))
		log_admin("[src.ckey] just got booted back to lobby with no jobs, but antags enabled.")
		message_admins("[src.ckey] just got booted back to lobby with no jobs enabled, but antag rolling enabled. Likely antag rolling abuse.")
	return FALSE
