SUBSYSTEM_DEF(lobbymenu)
	name = "Lobbyrefresh"
	wait = 2 SECONDS
	priority = FIRE_PRIORITY_DEFAULT
	ss_flags = SS_NO_INIT
//	runlevels = RUNLEVEL_SETUP | RUNLEVEL_LOBBY | RUNLEVEL_GAME
	runlevels = RUNLEVEL_SETUP | RUNLEVEL_LOBBY
	var/list/currentrun = list()

/datum/controller/subsystem/lobbymenu/fire(resumed = 0)
	if(!resumed)
		currentrun = GLOB.new_player_list.Copy()

	// This info is the same for every player, so CALCULATE. IT. ONCE.
	var/list/actor_list = list()
	var/list/ready_players_by_job = list()
	var/list/wanderer_jobs = list(
		"Adventurer",
		"Wretch",
		"Court Agent"
	)
	actor_list += "<center><b>Classes:</b></center><hr>"
	for (var/mob/dead/new_player/player in GLOB.player_list)
		if (player.ready != PLAYER_READY_TO_PLAY || (player.client?.ckey in GLOB.hiderole))
			continue
		var/datum/preferences/prefs = player.client?.prefs
		var/datum/job/preferred_job = prefs?.get_highest_priority_job()
		if (!preferred_job)
			continue
		var/job_name = preferred_job.title
		if (job_name in wanderer_jobs)
			job_name = "Wanderer"
		if (!ready_players_by_job[job_name])
			ready_players_by_job[job_name] = list()
		ready_players_by_job[job_name] += prefs.get_lobby_character_name(job_name)

	var/list/job_list_by_department = list( // Oorah Key value pair
		"Noblemen" = list(), // High nobility
		"Courtiers" = list(), // Low Nobility
		"Garrison" = list(), // Retinue
		"Church" = list(), // Clergy
		"Dreamers" = list(), // Abyssor's dream cult
		"Inquisition" = list(), // Inq
		"Yeomen" = list(), // Workers
		"Guildsmen" = list(), // Guildsmen
		"Peasants" = list(), // Pheasants (the birb)
		"Sidefolk" = list(), // Side strugglers
		"Wanderers" = list(), // Nobodies.
		"Tribe" = list(), // Nobodies.
	)
	for(var/job_name in ready_players_by_job)
		var/datum/job/J = SSjob.GetJob(job_name)
		var/key
		if(!J)
			key = SSjob.bitflag_to_department(WANDERER, TRUE)
		else
			key = SSjob.bitflag_to_department(J.department_flag)

		var/list/job_players = ready_players_by_job[job_name]
		job_list_by_department[key] += "<B>[job_name]</B> ([job_players.len]) - [job_players.Join(", ")]<br>"

	for(var/department in job_list_by_department)
		var/list/jobs_under_department = job_list_by_department[department]
		if(jobs_under_department.len)
			sortTim(jobs_under_department, cmp = GLOBAL_PROC_REF(cmp_text_asc))
			actor_list += "<h3><center><font color='[JCOLOR_BY_DEPARTMENT[department]]'>----- [department] -----</font></center></h3>"
			actor_list += jobs_under_department

	actor_list = actor_list.Join()
	var/list/early_risers = SSticker.job_change_locked ? SSticker.early_riser_winners : SSticker.collect_early_riser_candidates()

	while(currentrun.len)
		var/mob/dead/new_player/player = currentrun[currentrun.len]
		currentrun.len--
		if(player.client)
			player.lobby_refresh(actor_list, early_risers)
		if (MC_TICK_CHECK)
			return

/// Resolve the name for the role being displayed without changing the normal character slot.
/datum/preferences/proc/get_lobby_character_name(job_name)
	if(job_name == "Gnoll")
		if(gnoll_prefs)
			return gnoll_prefs.ensure_gnoll_name()
		return "Gnoll"
	return real_name
