/datum/controller/subsystem/gamemode
	var/level = 0
	var/list/active_modifiers = list()
	var/modifiers_rolled = FALSE

/datum/controller/subsystem/gamemode/proc/get_chaos_level(player_count)
	if(player_count >= 30)
		return 3
	if(player_count >= 15)
		return 2
	return 1

/datum/controller/subsystem/gamemode/proc/get_chaos_budget_cap(chaos_level)
	switch(chaos_level)
		if(1)
			return 5
		if(2)
			return 8
		if(3)
			return 12
	return 0

/// Enumerate eligible triples and record the product of their modifiers' weights.
/datum/controller/subsystem/gamemode/proc/get_eligible_chaos_packages(chaos_level, player_count, list/package_weights)
	var/budget_cap = get_chaos_budget_cap(chaos_level)
	var/list/pool = list()
	for(var/datum/round_modifier/modifier_type as anything in subtypesof(/datum/round_modifier))
		if(chaos_level < initial(modifier_type.min_chaos) || chaos_level > initial(modifier_type.max_chaos))
			continue
		if(player_count < initial(modifier_type.min_players) || initial(modifier_type.hidden) || initial(modifier_type.weight) <= 0)
			continue
		pool += new modifier_type

	var/list/eligible_packages = list()
	var/pool_size = length(pool)
	if(pool_size >= 3)
		for(var/i in 1 to (pool_size - 2))
			var/datum/round_modifier/first = pool[i]
			for(var/j in (i + 1) to (pool_size - 1))
				var/datum/round_modifier/second = pool[j]
				if(!first.is_compatible_with(second))
					continue
				for(var/k in (j + 1) to pool_size)
					var/datum/round_modifier/third = pool[k]
					if(first.cost + second.cost + third.cost > budget_cap)
						continue
					if(!first.is_compatible_with(third) || !second.is_compatible_with(third))
						continue
					var/label = "[first.name], [second.name], [third.name]"
					eligible_packages[label] = list(first.type, second.type, third.type)
					package_weights[label] = first.weight * second.weight * third.weight

	return eligible_packages

/// Draw up to three distinct packages from the available combinations.
/datum/controller/subsystem/gamemode/proc/draw_chaos_packages(chaos_level, player_count = length(GLOB.new_player_list))
	var/list/package_weights = list()
	var/list/eligible_packages = get_eligible_chaos_packages(chaos_level, player_count, package_weights)
	var/list/offered_packages = list()
	while(length(offered_packages) < 3 && length(package_weights))
		var/label = pickweight(package_weights)
		offered_packages[label] = eligible_packages[label]
		package_weights -= label
	return offered_packages

/// Apply the selected package before allocating jobs. An absent ballot still gets baseline slot setup.
/datum/controller/subsystem/gamemode/proc/apply_round_modifiers(list/package, chaos_level = 0)
	if(modifiers_rolled)
		return
	modifiers_rolled = TRUE
	level = chaos_level
	for(var/modifier_type as anything in package)
		active_modifiers += new modifier_type

	// Chaos rounds always have bandits: if none rolled, the smallest band this chaos level allows is added on top of the budget.
	// Adventure (level 0) is skipped, as its vote promises no villains.
	var/static/list/bandit_modifiers = list(/datum/round_modifier/low_bandits, /datum/round_modifier/medium_bandits, /datum/round_modifier/high_bandits)
	var/has_bandits = FALSE
	for(var/datum/round_modifier/M in active_modifiers)
		if(M.type in bandit_modifiers)
			has_bandits = TRUE
			break
	if(!has_bandits && level > 0)
		if(level >= 3)
			active_modifiers += new /datum/round_modifier/medium_bandits
		else
			active_modifiers += new /datum/round_modifier/low_bandits

	var/list/slots = list()
	var/datum/forecast/forecast = SSParticleWeather?.selected_forecast

	for(var/datum/round_modifier/M in active_modifiers)
		GLOB.round_timer += M.round_duration_bonus
		for(var/job_title in M.job_slots)
			slots[job_title] += M.job_slots[job_title]
		for(var/event_type in M.villain_events)
			var/datum/round_event_control/event = locate(event_type) in control
			if(event)
				rolled_villain_events |= event
		if(forecast && length(M.weather_weights))
			for(var/list/weather_list in list(forecast.day_weather, forecast.dawn_weather, forecast.dusk_weather, forecast.night_weather))
				for(var/weather_type in M.weather_weights)
					if(weather_type in weather_list)
						weather_list[weather_type] = round(weather_list[weather_type] * M.weather_weights[weather_type])

	for(var/job_title in slots)
		var/datum/job/J = SSjob.GetJob(job_title)
		if(!J)
			continue
		J.total_positions += slots[job_title]
		J.spawn_positions += slots[job_title]

	// Guarantee the round's Gnoll capacity after modifiers, without adding to larger packs.
	// Apply both limits because round-start allocation and late joining use different fields.
	var/datum/job/gnoll_job = SSjob.GetJob("Gnoll")
	if(gnoll_job)
		gnoll_job.total_positions = max(gnoll_job.total_positions, 2)
		gnoll_job.spawn_positions = max(gnoll_job.spawn_positions, 2)

	announce_round_modifiers()

/// Players hear only what each modifier lets them: vague text for queueable antags, nothing for hidden ones. Admins get the full list.
/datum/controller/subsystem/gamemode/proc/announce_round_modifiers()
	var/list/public_lines = list()
	var/list/admin_lines = list()
	var/list/log_names = list()
	for(var/datum/round_modifier/M in active_modifiers)
		admin_lines += "<b>[M.name]</b>[M.hidden ? " (hidden)" : ""] - [M.desc]"
		log_names += "[M.name][M.hidden ? " (hidden)" : ""]"
		if(M.hidden)
			continue
		public_lines |= M.public_text || "<b>[M.name]</b> - [M.desc]" // |= so two tiers of one antag would still read as one line

	if(length(public_lines))
		to_chat(world, span_boldnotice("Modifiers:"))
		for(var/line in public_lines)
			to_chat(world, span_notice(line))
	else
		to_chat(world, span_notice("<b>Nothing.</b>"))

	log_game("ROUND MODIFIERS: chaos level [level]: [length(log_names) ? log_names.Join(", ") : "none"]")
	if(length(admin_lines))
		message_admins("Round modifiers: [admin_lines.Join("; ")]")
