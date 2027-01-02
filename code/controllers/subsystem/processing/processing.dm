//Used to process objects. Fires once every second.

SUBSYSTEM_DEF(processing)
	name = "Processing"
	priority = FIRE_PRIORITY_PROCESS
	ss_flags = SS_BACKGROUND|SS_POST_FIRE_TIMING|SS_NO_INIT
	wait = 10

	var/stat_tag = "P" //Used for logging
	var/list/processing = list()
	var/list/currentrun = list()
	var/datum/processing_sample/workload

/datum/controller/subsystem/processing/stat_entry(msg)
	return ..("[stat_tag]:[processing.len]")

/datum/controller/subsystem/processing/fire(resumed = 0)
	var/datum/processing_sample/sample = workload?.begin(resumed, src.times_fired)
	if (!resumed)
		currentrun = processing.Copy()
	//cache for sanic speed (lists are references anyways)
	var/list/current_run = currentrun

	while(current_run.len)
		var/datum/thing = current_run[current_run.len]
		current_run.len--
		if(QDELETED(thing))
			processing -= thing
		else
			if(sample)
				sample.entry_type = thing.type
				sample.start_time = world.time
				sample.started = TICK_USAGE_REAL
			var/result = thing.process(wait)
			if(sample)
				sample.record(TICK_USAGE_REAL)
			if(result == PROCESS_KILL)
				// fully stop so that a future START_PROCESSING will work
				STOP_PROCESSING(src, thing)
		if (MC_TICK_CHECK)
			return
	if(sample)
		sample.finish(name)

/datum/proc/process()
	set waitfor = 0
	return PROCESS_KILL

// Time one complete pass occasionally, including all resumed slices. Store paths only.
/datum/processing_sample
	var/sample_offset = 0
	var/sample_fire
	var/start_time
	var/skipped = 0
	var/active = FALSE
	var/list/costs = list()
	var/list/counts = list()
	var/entry_type
	var/started
	var/total = 0
	var/entries = 0
	var/peak = 0
	var/peak_type
	var/weather_type

/datum/processing_sample/objects
	sample_offset = 16

/datum/processing_sample/proc/begin(resumed, fire_index)
	if(!resumed)
		// Stagger Mobs and Objects. A stride of 32 rotates through all three Life phases.
		active = (fire_index % 32 == sample_offset) && !!GLOB.world_processing_log
		if(active)
			sample_fire = fire_index
			skipped = 0
			costs.Cut()
			counts.Cut()
			total = 0
			entries = 0
			peak = 0
			peak_type = null
			var/datum/particle_weather/weather = SSParticleWeather.runningWeather
			weather_type = weather?.running ? weather.type : null
	if(active)
		return src

/datum/processing_sample/proc/record(finished)
	if(world.time != start_time)
		skipped++
		return
	var/elapsed = TICK_DELTA_TO_MS(finished - started)
	costs[entry_type] += elapsed
	counts[entry_type]++
	entries++
	total += elapsed
	if(!peak_type || elapsed > peak)
		peak = elapsed
		peak_type = entry_type

/datum/processing_sample/proc/finish(subsystem_name)
	active = FALSE
	if(!entries)
		return
	var/list/top = list()
	for(var/i in 1 to min(3, costs.len))
		var/highest
		for(var/path in costs)
			if(!highest || costs[path] > costs[highest])
				highest = path
		top += "[highest] ([counts[highest]] calls, [round(costs[highest], 0.001)] ms)"
		costs -= highest
	log_processing("[subsystem_name] at world [world.time], fire [sample_fire], weather [weather_type || "clear"], [entries] timed calls in [round(total, 0.001)] ms ([skipped] skipped). Slowest call [peak_type] [round(peak, 0.001)] ms. Highest totals [jointext(top, ", ")].")
