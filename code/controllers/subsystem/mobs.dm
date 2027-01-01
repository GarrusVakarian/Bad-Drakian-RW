SUBSYSTEM_DEF(mobs)
	name = "Mobs"
	priority = FIRE_PRIORITY_MOBS
	ss_flags = SS_KEEP_TIMING | SS_NO_INIT
	runlevels = RUNLEVEL_GAME | RUNLEVEL_POSTGAME
	var/list/currentrun = list()
	var/static/list/clients_by_zlevel[][]
	var/static/list/dead_players_by_zlevel[][] = list(list())
	var/static/list/cubemonkeys = list()
	var/alive_mobs = 0
	var/datum/processing_sample/workload = new

/datum/controller/subsystem/mobs/stat_entry(msg)
	return ..("P:[GLOB.mob_living_list.len]")

/datum/controller/subsystem/mobs/proc/MaxZChanged()
	if (!islist(clients_by_zlevel))
		clients_by_zlevel = new /list(world.maxz,0)
		dead_players_by_zlevel = new /list(world.maxz,0)
	while (clients_by_zlevel.len < world.maxz)
		clients_by_zlevel.len++
		clients_by_zlevel[clients_by_zlevel.len] = list()
		dead_players_by_zlevel.len++
		dead_players_by_zlevel[dead_players_by_zlevel.len] = list()

/datum/controller/subsystem/mobs/proc/MaxZDec()
	if (!islist(clients_by_zlevel))
		clients_by_zlevel = new /list(world.maxz,0)
		dead_players_by_zlevel = new /list(world.maxz,0)
	while (clients_by_zlevel.len > world.maxz)
		clients_by_zlevel.len--
		dead_players_by_zlevel.len--

/datum/controller/subsystem/mobs/fire(resumed = 0)
	var/datum/processing_sample/sample = workload.begin(resumed, src.times_fired)
	var/seconds = wait * 0.1

	if (!resumed)
		src.currentrun = GLOB.mob_living_list.Copy()
		alive_mobs = 0
	var/list/currentrun = src.currentrun
	var/times_fired = src.times_fired

	while(currentrun.len)
		var/mob/living/L = currentrun[currentrun.len]
		currentrun.len--

		if(!L || QDELETED(L))
			GLOB.mob_living_list.Remove(L)
			continue

		if(sample)
			sample.entry_type = L.type
			sample.start_time = world.time
			sample.started = TICK_USAGE_REAL
		if(L.stat == DEAD)
			L.DeadLife()
		else
			L.Life(seconds, times_fired)
			alive_mobs++

		if(sample)
			sample.record(TICK_USAGE_REAL)
		if (MC_TICK_CHECK)
			return
	if(sample)
		sample.finish(name)
