GLOBAL_LIST_INIT(vanderlin_weather, list(PARTICLEWEATHER_RAIN, PARTICLEWEATHER_BLOODRAIN, PARTICLEWEATHER_LEAVES))
SUBSYSTEM_DEF(ParticleWeather)
	name = "Particle Weather"
	ss_flags = SS_BACKGROUND
	wait = 10
	runlevels = RUNLEVEL_GAME
	var/list/elligble_weather = list()
	var/datum/particle_weather/runningWeather
	var/datum/weather_effect/weather_special_effect
	var/queued_weather_start_time  //Used by barometers to know when the next storm is coming
	var/datum/particle_weather/queued_weather
	var/particles/weather/particleEffect
	var/obj/weatherEffect

	var/list/turfs_to_process = list()
	var/list/weathered_turfs = list()

	var/datum/forecast/selected_forecast
	// Preserve registration order even when rain deletes decals or a player disconnects.
	var/datum/particle_weather/pass_weather
	var/list/pass_mobs
	var/list/pass_objects
	var/mob_index
	var/object_index
	var/sample_rain = FALSE
	var/next_rain_sample = 0
	var/mob_ms
	var/object_ms
	var/soak_ms
	var/wash_ms
	var/exposed
	var/slices

/datum/controller/subsystem/ParticleWeather/proc/clear_pass()
	pass_weather = null
	pass_mobs = null
	pass_objects = null
	sample_rain = FALSE

/datum/controller/subsystem/ParticleWeather/fire(resumed = FALSE)
	if(!resumed)
		if(!runningWeather?.running)
			return
		pass_weather = runningWeather
		pass_weather.tick()
		if(!pass_weather?.running || pass_weather != runningWeather)
			clear_pass()
			return
		pass_mobs = GLOB.mob_living_list.Copy()
		mob_index = 1
		object_index = 1
		sample_rain = (pass_weather.target_trait == PARTICLEWEATHER_RAIN && world.time >= next_rain_sample && !!GLOB.world_processing_log)
		if(sample_rain)
			mob_ms = 0
			object_ms = 0
			soak_ms = 0
			wash_ms = 0
			exposed = 0
			slices = 0
	else if(!pass_weather?.running || pass_weather != runningWeather)
		clear_pass()
		return

	var/start
	if(sample_rain)
		slices++
		start = TICK_USAGE_REAL
	while(mob_index <= pass_mobs.len)
		var/mob/living/target = pass_mobs[mob_index]
		pass_mobs[mob_index++] = null
		if(!QDELETED(target) && target.mind)
			pass_weather.try_weather_act(target)
		if(MC_TICK_CHECK)
			if(sample_rain)
				mob_ms += TICK_USAGE_TO_MS(start)
			return

	if(pass_weather.target_trait == PARTICLEWEATHER_RAIN)
		if(sample_rain)
			mob_ms += TICK_USAGE_TO_MS(start)
			start = TICK_USAGE_REAL
		if(!pass_objects)
			pass_objects = GLOB.weather_act_upon_list.Copy()
		while(object_index <= pass_objects.len)
			var/obj/target = pass_objects[object_index]
			pass_objects[object_index++] = null
			pass_weather.weather_obj_act(target)
			if(MC_TICK_CHECK)
				if(sample_rain)
					object_ms += TICK_USAGE_TO_MS(start)
				return
		if(sample_rain)
			object_ms += TICK_USAGE_TO_MS(start)
			next_rain_sample = world.time + 1 MINUTES
			log_processing("Particle Weather at world [world.time], [pass_weather.type], [slices] slices. Mobs [pass_mobs.len] scanned in [mob_ms] ms including [exposed] exposed, soaking [soak_ms] ms, washing [wash_ms] ms. Objects [pass_objects.len] scanned in [object_ms] ms.")
	clear_pass()

//This has been mangled - currently only supports 1 weather effect serverwide so I can finish this
/datum/controller/subsystem/ParticleWeather/Initialize()
	for(var/V in subtypesof(/datum/particle_weather))
		var/datum/particle_weather/W = V
		var/probability = initial(W.probability)
		var/target_trait = initial(W.target_trait)

		// any weather with a probability set may occur at random
		if (prob(probability) && (target_trait in GLOB.vanderlin_weather)) //TODO VANDERLIN: Map trait this.
			LAZYINITLIST(elligble_weather)
			elligble_weather[W] = probability
	switch(SSmapping.current_map.map_name)
		if("Rockhill")
			selected_forecast = new /datum/forecast/rockhill()
		if("Dun World")
			selected_forecast = new /datum/forecast/dunworld()
		if("Desert Town")
			selected_forecast = new /datum/forecast/alashur()
		if("Build Your Own Settlement")
			selected_forecast = new /datum/forecast/byos()
		else
			selected_forecast = new /datum/forecast/rockhill()	//Default to rockhill if no configs match so we have some weather
	return SS_INIT_SUCCESS

/datum/controller/subsystem/ParticleWeather/proc/run_weather(datum/particle_weather/weather_datum_type, force = 0, color)

	if(runningWeather || queued_weather)
		if(!force)
			return
		if(runningWeather)
			runningWeather.end()
	if (istext(weather_datum_type))
		for (var/V in subtypesof(/datum/particle_weather))
			var/datum/particle_weather/W = V
			if (initial(W.name) == weather_datum_type)
				weather_datum_type = V
				break
	if (!ispath(weather_datum_type, /datum/particle_weather))
		CRASH("run_weather called with invalid weather_datum_type: [weather_datum_type || "null"]")

	runningWeather = new weather_datum_type()

	if(force)
		runningWeather.start(color)
	else
		var/forecast_delay = initial(runningWeather.forecast_base_delay)
		var/base_delay = isnull(forecast_delay) ? initial(runningWeather.weather_duration_upper) : forecast_delay
		var/randTime = rand(0, 6000) + base_delay

		queued_weather = runningWeather
		queued_weather_start_time = world.time + randTime

		// Early forecast warning
		runningWeather.send_warning()

		// Schedule late warning 30 seconds before start
		if(randTime > 30 SECONDS)
			addtimer(CALLBACK(runningWeather, TYPE_PROC_REF(/datum/particle_weather, send_late_warning)),randTime - (30 SECONDS),TIMER_UNIQUE|TIMER_STOPPABLE)
		// Schedule actual start
		addtimer(CALLBACK(runningWeather, TYPE_PROC_REF(/datum/particle_weather, start)),randTime,TIMER_UNIQUE|TIMER_STOPPABLE)


/datum/controller/subsystem/ParticleWeather/proc/make_eligible(possible_weather)
	elligble_weather = possible_weather
// 	next_hit = null

/// The weather trait that can currently affect gameplay.
/datum/controller/subsystem/ParticleWeather/proc/active_weather_trait()
	if(runningWeather?.running)
		return runningWeather.target_trait
	return null

/datum/controller/subsystem/ParticleWeather/proc/getweatherEffect()
	if(!weatherEffect)
		weatherEffect = new /obj()
		weatherEffect.particles = particleEffect
		weatherEffect.filters += filter(type="alpha", render_source=WEATHER_RENDER_TARGET)
		weatherEffect.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	return weatherEffect

/datum/controller/subsystem/ParticleWeather/proc/SetparticleEffect(particles/P, blend_type, filter_type, color, secondary_filter_type)
	particleEffect = P
	// Weather can start before any client has requested the shared renderer.
	getweatherEffect()
	weatherEffect.particles = particleEffect
	if(color)
		weatherEffect.color = color
	if(!blend_type)
		weatherEffect.blend_mode = BLEND_DEFAULT
	else
		weatherEffect.blend_mode = blend_type
	weatherEffect.filters = list()
	weatherEffect.filters += filter(type="alpha", render_source=WEATHER_RENDER_TARGET)
	if(filter_type)
		weatherEffect.filters += filter_type
	if(secondary_filter_type)
		weatherEffect.filters += secondary_filter_type

/datum/controller/subsystem/ParticleWeather/proc/stopWeather()
	clear_pass()
	for(var/obj/act_on as anything in GLOB.weather_act_upon_list)
		if(!act_on)	//guard against nulls from deletions
			continue
		act_on.weather = FALSE
	if(weatherEffect)
		weatherEffect.particles = null
	QDEL_NULL(runningWeather)
	QDEL_NULL(particleEffect)

/datum/controller/subsystem/ParticleWeather/proc/check_forecast(time_of_day)

	// Do not roll new forecast if weather is active or queued
	if(runningWeather || queued_weather)
		return

	if(!selected_forecast)
		log_game("No selected_forecast set!")
		return

	var/datum/particle_weather/weather_type = selected_forecast.pick_weather(time_of_day)

	if(!weather_type)
		log_game("Forecast roll produced no weather for [time_of_day]")
		return

	GLOB.forecast = initial(weather_type.forecast_tag)

	log_game("Forecast picked [weather_type] for [time_of_day]")

	run_weather(weather_type)
