#define ICON_SPIKE_MS 50

PROCESSING_SUBSYSTEM_DEF(iconupdates)
	name = "icon_updates"
	wait = 1
	ss_flags = SS_NO_INIT
	priority = FIRE_PRIORITY_MOBS
	processing_flag = PROCESSING_ICON_UPDATES

	var/list/image_removal_schedule = list()
	var/list/cleanup_run = list()

	var/spike_count = 0
	var/worst_spike_ms = 0
	var/worst_spike
	var/next_spike_log = 0

	// Totals for one fire, including any resumes.
	var/active_ms = 0
	var/peak_slice_ms = 0
	var/cleanup_ms = 0
	var/image_count = 0
	var/removals = 0
	var/mob_count = 0
	var/slowest_ms = 0
	var/slowest_flags = NONE

/datum/controller/subsystem/processing/iconupdates/fire(resumed = 0)
	if(!resumed && !length(image_removal_schedule) && !length(processing))
		return

	// Measure each MC slice separately so waiting for the next tick never counts as work.
	var/start_usage = TICK_USAGE_REAL
	if(!resumed)
		active_ms = 0
		peak_slice_ms = 0
		cleanup_ms = 0
		removals = 0
		mob_count = 0
		slowest_ms = 0
		slowest_flags = NONE
		if(length(image_removal_schedule) || length(src.cleanup_run))
			src.cleanup_run = image_removal_schedule.Copy()
		if(length(processing) || length(src.currentrun))
			src.currentrun = processing.Copy()
		image_count = length(src.cleanup_run)

	var/list/cleanup_run = src.cleanup_run
	while(length(cleanup_run))
		var/image/I = cleanup_run[length(cleanup_run)]
		cleanup_run.len--
		removals += process_image(I)
		if(MC_TICK_CHECK)
			var/slice_ms = TICK_USAGE_TO_MS(start_usage)
			active_ms += slice_ms
			cleanup_ms += slice_ms
			peak_slice_ms = max(peak_slice_ms, slice_ms)
			return

	cleanup_ms += TICK_USAGE_TO_MS(start_usage)
	var/list/currentrun = src.currentrun
	while(length(currentrun))
		var/mob/living/carbon/thing = currentrun[length(currentrun)]
		currentrun.len--
		if(!thing || QDELETED(thing))
			processing -= thing
		else
			var/updates = thing.pending_icon_updates
			if(updates)
				var/mob_start = TICK_USAGE_REAL
				thing.process_pending_icon_updates()
				var/mob_ms = TICK_USAGE_TO_MS(mob_start)
				mob_count++
				if(mob_ms > slowest_ms)
					slowest_ms = mob_ms
					slowest_flags = updates
			if(!thing.pending_icon_updates)
				STOP_PROCESSING(SSiconupdates, thing)

		if(MC_TICK_CHECK)
			var/slice_ms = TICK_USAGE_TO_MS(start_usage)
			active_ms += slice_ms
			peak_slice_ms = max(peak_slice_ms, slice_ms)
			return

	var/slice_ms = TICK_USAGE_TO_MS(start_usage)
	active_ms += slice_ms
	peak_slice_ms = max(peak_slice_ms, slice_ms)
	if(active_ms > ICON_SPIKE_MS)
		record_spike()

/datum/controller/subsystem/processing/iconupdates/proc/record_spike()
	spike_count++
	var/new_peak = active_ms > worst_spike_ms
	var/can_log = GLOB.world_icon_updates_log && world.time >= next_spike_log
	if(!new_peak && !can_log)
		return

	var/static/list/update_flags = list(
		"body" = PENDING_UPDATE_BODY,
		"hair" = PENDING_UPDATE_HAIR,
		"damage" = PENDING_UPDATE_DAMAGE,
		"hands" = PENDING_UPDATE_INV_HANDS,
		"gloves" = PENDING_UPDATE_INV_GLOVES,
		"shoes" = PENDING_UPDATE_INV_SHOES,
		"head" = PENDING_UPDATE_INV_HEAD,
		"belt" = PENDING_UPDATE_INV_BELT,
		"back" = PENDING_UPDATE_INV_BACK,
		"armor" = PENDING_UPDATE_INV_ARMOR,
		"shirt" = PENDING_UPDATE_INV_SHIRT,
		"pants" = PENDING_UPDATE_INV_PANTS,
		"cloak" = PENDING_UPDATE_INV_CLOAK,
	)
	var/list/updates = list()
	for(var/part in update_flags)
		if(slowest_flags & update_flags[part])
			updates += part
	if(!length(updates))
		updates += "none"
	var/summary = "Spike #[spike_count] at world [world.time], round [world.time - SSticker?.round_start_time] ds: [active_ms] ms ([active_ms / world.tick_lag]% tick, peak slice [peak_slice_ms] ms), cleanup [cleanup_ms] ms ([image_count] images, [removals] removals), mobs [active_ms - cleanup_ms] ms (updates: [mob_count], slowest [slowest_ms] ms, pending [updates.Join(", ")])."
	if(new_peak)
		worst_spike_ms = active_ms
		worst_spike = summary
	if(can_log)
		next_spike_log = world.time + 10 SECONDS
		log_icon_updates(summary)

// Preserve the worst run even when its individual entry was rate limited.
/datum/controller/subsystem/processing/iconupdates/Shutdown()
	if(worst_spike && GLOB.world_icon_updates_log)
		log_icon_updates("Round summary: [spike_count] slow runs. Worst: [worst_spike]")
	return ..()

/// Returns the number of client image removals attempted.
/datum/controller/subsystem/processing/iconupdates/proc/process_image(image/I)
	var/list/client_schedule = image_removal_schedule[I]
	if(!client_schedule)
		return 0

	var/removed = 0
	var/current_time = world.time
	var/expired = !I || QDELETED(I)
	var/list/finished
	for(var/client/C as anything in client_schedule)
		if(C && !QDELETED(C))
			if(!expired && current_time < client_schedule[C])
				continue
			C.images -= I
			removed++
		if(!finished)
			finished = list()
		finished += C

	// Most images expire for everyone together. Drop the whole schedule in that case.
	if(length(finished) == length(client_schedule))
		image_removal_schedule -= I
	else if(finished)
		client_schedule -= finished
	return removed

#undef ICON_SPIKE_MS
