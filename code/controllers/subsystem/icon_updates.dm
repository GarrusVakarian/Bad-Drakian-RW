PROCESSING_SUBSYSTEM_DEF(iconupdates)
	name = "icon_updates"
	wait = 1
	ss_flags = 0
	priority = FIRE_PRIORITY_MOBS
	processing_flag = PROCESSING_ICON_UPDATES

	var/list/image_removal_schedule = list()
	var/list/cleanup_run = list()
	/// Recent blood sprites by resource. Only needed on a horse mask cache miss.
	var/list/blood_mask_sources = list()
	/// Keep a bounded set of original single-frame decals for weapon composition.
	var/list/weapon_blood_sources = list()

	var/workload_count = 0
	var/worst_workload_ms = 0
	var/worst_workload
	var/next_workload_log = 0
	var/crossing_count = 0
	var/next_crossing_log = 0
	var/spike_count = 0
	var/worst_spike_ms = 0
	var/worst_spike
	var/next_spike_log = 0

	// Totals for one fire, including any resumes.
	var/slice_count = 0
	var/total_usage = 0
	var/peak_usage = 0
	var/peak_budget_ms = 0
	var/budget_crossings = 0
	var/crossing_start = 0
	var/crossing_end = 0
	var/active_ms = 0
	var/peak_slice_ms = 0
	var/cleanup_ms = 0
	var/image_count = 0
	var/removals = 0
	var/mob_count = 0
	var/slowest_ms = 0
	var/slowest_flags = NONE
	var/slowest_detail

	// Scratch values for one synchronous character update. Never retain mobs or equipment.
	var/horse_cache_hits = 0
	var/horse_cache_misses = 0
	var/horse_mask_ms = 0
	var/hair_ms = 0
	var/body_ms = 0
	var/datum/body_render_times/body_times = new
	var/datum/body_render_times/active_body_times
	var/gloves_ms = 0
	var/shoes_ms = 0
	var/pants_ms = 0
	var/pants_body_ms = 0
	var/pants_shoes_ms = 0
	var/vision_ms = 0
	var/datum/clothing_render_times/armor_times = new
	var/datum/clothing_render_times/shirt_times = new
	var/armor_ms = 0
	var/shirt_ms = 0
	var/datum/cloak_render_times/cloak_times = new
	var/cloak_ms = 0
	var/back_ms = 0
	var/belt_ms = 0
	var/belt_setup_ms = 0
	var/hip_right_ms = 0
	var/hip_left_ms = 0
	var/belt_item_ms = 0
	var/belt_finish_ms = 0
	var/pants_flags_ms = 0

/// Keep only recent decals. A back render can restore an evicted entry from its exact overlay.
/datum/controller/subsystem/processing/iconupdates/proc/cache_weapon_blood(resource, icon/source)
	weapon_blood_sources[resource] = source
	trim_cache(weapon_blood_sources, 32)

/// Index blood and fitted clothing sprites at startup so the first equip
/// does not have to read every state on a large sheet.
/datum/controller/subsystem/processing/iconupdates/Initialize()
	for(var/sheet in list(
		'icons/roguetown/clothing/onmob/armor.dmi',
		'icons/roguetown/clothing/onmob/helpers/sleeves_armor.dmi',
		'icons/roguetown/clothing/onmob/shirts.dmi',
		'icons/roguetown/clothing/onmob/exotic_silk_bra.dmi',
		'icons/roguetown/clothing/onmob/helpers/sleeves_shirts.dmi',
		'icons/roguetown/clothing/onmob/cloaks.dmi',
		'modular_azurepeak/icons/clothing_port/roguetown/clothing/onmob/cloaks.dmi',
		'modular_azurepeak/icons/clothing_port/roguetown/clothing/onmob/helpers/sleeves_armor.dmi',
		'icons/effects/blood.dmi',
	))
		if(isnull(GLOB.icon_states_cache_lookup[sheet]))
			compile_icon_states_cache(sheet)
		CHECK_TICK
	// Both sheets are large enough for first-use state lookup to stall an equip.
	for(var/sheet in list(
		'modular_azurepeak/icons/clothing_port/roguetown/clothing/onmob/armor.dmi',
		'modular_azurepeak/icons/clothing_port/roguetown/clothing/special/onmob/rosewood.dmi',
	))
		if(isnull(GLOB.icon_states_cache_lookup[sheet]))
			compile_icon_states_cache(sheet)
		CHECK_TICK
		if(length(GLOB.icon_states_cache[sheet]))
			var/icon/first = icon(sheet, GLOB.icon_states_cache[sheet][1])
			first.Width() // Force the first decode before players join.
		CHECK_TICK
	// Decode the common equine outfit before players join. Let startup yield between
	// masks, never in the middle of changing a character's overlays.
	var/obj/item/bodypart/taur/equine/horse = new(null)
	var/list/outfit = list(
		'icons/roguetown/clothing/onmob/armor.dmi' = list("cuirass", "gambesonp"),
		'icons/roguetown/clothing/onmob/helpers/sleeves_armor.dmi' = list("", "l_gambesonp", "r_gambesonp"),
		'icons/roguetown/clothing/onmob/belts.dmi' = list("leather"),
	)
	for(var/sheet in outfit)
		for(var/base_state in outfit[sheet])
			// Default male and female offsets. Other fits use the normal cache miss path.
			for(var/y_offset in 0 to 1)
				var/state = (y_offset || !base_state) ? base_state : "[base_state]_f"
				if(icon_exists(sheet, state))
					horse.masked_clothing_icon(sheet, state, 0, y_offset)
				CHECK_TICK
	qdel(horse)
	return SS_INIT_SUCCESS

/// Aggregate nested body passes for one synchronous icon update. Keep no atom references.
/datum/body_render_times
	var/unchanged = 0
	var/hits = 0
	var/misses = 0
	var/forced = 0
	var/key_ms = 0
	var/load_ms = 0
	var/limbs_ms = 0
	var/slowest_ms = 0
	var/slowest_zone
	var/fitted_ms = 0
	var/trim_ms = 0
	var/damage_ms = 0

/datum/body_render_times/proc/reset()
	unchanged = 0
	hits = 0
	misses = 0
	forced = 0
	key_ms = 0
	load_ms = 0
	limbs_ms = 0
	slowest_ms = 0
	slowest_zone = null
	fitted_ms = 0
	trim_ms = 0
	damage_ms = 0

/datum/body_render_times/proc/describe()
	return "body parts (included): unchanged=[unchanged], hits=[hits], misses=[misses], forced=[forced], key=[key_ms], cache load incl. damage=[load_ms], limbs=[limbs_ms] (slowest [slowest_zone || "none"]=[slowest_ms]), fitted=[fitted_ms], trim=[trim_ms], damage=[damage_ms]"

/// Reused per slot. Only format the breakdown for a slow character.
/datum/clothing_render_times
	var/garment = 0
	var/sleeves = 0
	var/visibility = 0
	var/body = 0
	var/overlays = 0

/datum/clothing_render_times/proc/reset()
	garment = 0
	sleeves = 0
	visibility = 0
	body = 0
	overlays = 0

/datum/clothing_render_times/proc/describe()
	return "(garment=[garment], sleeves=[sleeves], flags=[visibility], body=[body], overlays=[overlays])"

/// The cloak pass can redraw the right back item even with an empty cloak slot.
/datum/cloak_render_times
	var/removal = 0
	var/setup = 0
	var/garment = 0
	var/sleeves = 0
	var/back_item = 0
	var/visibility = 0
	var/application = 0

/datum/cloak_render_times/proc/reset()
	removal = 0
	setup = 0
	garment = 0
	sleeves = 0
	back_item = 0
	visibility = 0
	application = 0

/datum/cloak_render_times/proc/describe()
	return "(remove=[removal], setup+HUD=[setup], garment=[garment], sleeves=[sleeves], backR=[back_item], flags+queue=[visibility], apply=[application])"

/// Retain the generated icon briefly so masking doesn't have to decode the exported resource.
/datum/controller/subsystem/processing/iconupdates/proc/export_blood_icon(icon/generated)
	var/resource = fcopy_rsc(generated)
	// Callers select a single state before composition. Inspecting the result forces decoding.
	if(resource)
		blood_mask_sources[resource] = generated
		trim_cache(blood_mask_sources, 32)
	return resource

/datum/controller/subsystem/processing/iconupdates/fire(resumed = 0)
	if(!resumed && !length(image_removal_schedule) && !length(processing))
		return

	// Measure each MC slice separately so waiting for the next tick never counts as work.
	var/start_usage = TICK_USAGE_REAL
	if(!resumed)
		slice_count = 0
		total_usage = 0
		peak_usage = 0
		budget_crossings = 0
		crossing_end = 0
		active_ms = 0
		peak_slice_ms = 0
		cleanup_ms = 0
		removals = 0
		mob_count = 0
		slowest_ms = 0
		slowest_flags = NONE
		slowest_detail = null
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
			cleanup_ms += finish_slice(start_usage, TICK_USAGE_REAL)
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
				horse_cache_hits = 0
				horse_cache_misses = 0
				horse_mask_ms = 0
				var/mob_start = TICK_USAGE_REAL
				thing.process_pending_icon_updates(src)
				var/mob_ms = TICK_USAGE_TO_MS(mob_start)
				mob_count++
				if(mob_ms > slowest_ms)
					slowest_ms = mob_ms
					slowest_flags = updates
					slowest_detail = null
					if(mob_ms >= 10 && !QDELETED(thing))
						slowest_detail = describe_update(thing, updates)
			if(!thing.pending_icon_updates)
				STOP_PROCESSING(SSiconupdates, thing)

		if(MC_TICK_CHECK)
			finish_slice(start_usage, TICK_USAGE_REAL)
			return

	finish_slice(start_usage, TICK_USAGE_REAL)
	if(total_usage > 100 || budget_crossings)
		record_slow_run()

/// One controller slice, excluding time spent paused. An already overdue tick isn't a new crossing.
/datum/controller/subsystem/processing/iconupdates/proc/finish_slice(start_usage, end_usage)
	var/usage = end_usage - start_usage
	var/slice_ms = TICK_DELTA_TO_MS(usage)
	// Compare each slice against its own tick if the server rate changes between resumes.
	// Prefer the longest overrun, even if a longer slice fit inside a slower tick.
	if((usage > 100 && peak_usage <= 100) || (slice_ms >= peak_slice_ms && (peak_usage <= 100 || usage > 100)))
		peak_usage = usage
		peak_budget_ms = TICK_DELTA_TO_MS(100)
		peak_slice_ms = slice_ms
	total_usage += usage
	slice_count++
	active_ms += slice_ms
	if(start_usage <= 100 && end_usage > 100)
		budget_crossings++
		crossing_count++
		if(end_usage > crossing_end)
			crossing_start = start_usage
			crossing_end = end_usage
	return slice_ms

/// Only format details for a new slowest character taking at least 10 ms.
/datum/controller/subsystem/processing/iconupdates/proc/describe_update(mob/living/carbon/thing, flags)
	var/obj/item/bodypart/taur/tail = thing.get_taur_tail()
	var/list/details = list("species=[thing.dna?.species?.type]", "taur=[tail ? tail.type : "none"]")
	if(flags & PENDING_UPDATE_HAIR)
		details += "hair=[hair_ms]"
	if(flags & PENDING_UPDATE_BODY)
		details += "body=[body_ms]"
	if(flags & PENDING_UPDATE_INV_GLOVES)
		details += "gloves=[gloves_ms]"
	if(flags & PENDING_UPDATE_INV_SHOES)
		details += "shoes=[shoes_ms]"
	if(flags & PENDING_UPDATE_INV_PANTS)
		details += "pants=[pants_ms] (includes flags=[pants_flags_ms], body=[pants_body_ms], shoe redraw=[pants_shoes_ms])"
	details += "deferred vision=[vision_ms]"
	if(flags & PENDING_UPDATE_INV_BELT)
		if(ishuman(thing))
			details += "belt=[belt_ms] (remove+HUD=[belt_setup_ms], hipR=[hip_right_ms], hipL=[hip_left_ms], item=[belt_item_ms], finish=[belt_finish_ms])"
		else
			details += "belt=[belt_ms]"
	if(flags & PENDING_UPDATE_INV_BACK)
		details += "back=[back_ms]"
	if(flags & PENDING_UPDATE_INV_ARMOR)
		details += "armor=[armor_ms] [armor_times.describe()]"
	if(flags & PENDING_UPDATE_INV_SHIRT)
		details += "shirt=[shirt_ms] [shirt_times.describe()]"
	if(flags & PENDING_UPDATE_INV_CLOAK)
		details += "cloak=[cloak_ms] [cloak_times.describe()]"
	if(body_times.unchanged || body_times.hits || body_times.misses || body_times.forced)
		details += body_times.describe()
	if(horse_cache_hits || horse_cache_misses)
		details += "mask=[horse_mask_ms] ms (included), hits=[horse_cache_hits], misses=[horse_cache_misses]"
	if(ishuman(thing))
		var/mob/living/carbon/human/H = thing
		var/list/garments = list("armor" = H.wear_armor, "shirt" = H.wear_shirt, "cloak" = H.cloak, "backR" = H.backr, "backL" = H.backl, "belt" = H.belt)
		if(flags & PENDING_UPDATE_INV_GLOVES)
			garments["gloves"] = H.gloves
		if(flags & PENDING_UPDATE_INV_SHOES)
			garments["shoes"] = H.shoes
		if(flags & PENDING_UPDATE_INV_PANTS)
			garments["pants"] = H.wear_pants
		if(flags & PENDING_UPDATE_INV_BELT)
			garments["hipR"] = H.beltr
			garments["hipL"] = H.beltl
		for(var/slot in garments)
			var/obj/item/item = garments[slot]
			if(!item || QDELETED(item))
				continue
			var/attachments = 0
			if(istype(item, /obj/item/clothing/suit/roguetown/armor))
				var/obj/item/clothing/suit/roguetown/armor/armor = item
				if(armor.attachment_component)
					var/datum/component/storage/concrete/roguetown/storage = armor.GetComponent(armor.attachment_component)
					attachments = length(storage?.item_to_grid_coordinates)
			details += "[slot]=[item.type][HAS_BLOOD_DNA(item) ? " bloody" : ""][attachments ? " +[attachments] attachments" : ""]"
	return details.Join(", ")

/datum/controller/subsystem/processing/iconupdates/proc/record_slow_run()
	var/is_spike = peak_usage > 100
	var/is_workload = !is_spike && total_usage > 100
	if(is_spike)
		spike_count++
	else if(is_workload)
		workload_count++

	var/new_spike = is_spike && peak_slice_ms > worst_spike_ms
	var/new_workload = is_workload && active_ms > worst_workload_ms
	var/log_spike = is_spike && world.time >= next_spike_log
	var/log_workload = is_workload && world.time >= next_workload_log
	var/log_crossing = budget_crossings && world.time >= next_crossing_log
	var/can_log = GLOB.world_icon_updates_log && (log_spike || log_workload || log_crossing)
	if(!new_spike && !new_workload && !can_log)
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
	var/category = is_spike ? "TICK SPIKE" : (is_workload ? "WORKLOAD" : "TICK CROSSING")
	var/summary = "[category] at world [world.time], round [world.time - SSticker?.round_start_time] ds: [active_ms] ms total in [slice_count] slice\s, peak slice [peak_slice_ms] ms ([round(peak_usage, 0.1)]% of [peak_budget_ms] ms tick)."
	if(budget_crossings)
		summary += " Tick crossings: [budget_crossings] (highest [round(crossing_start, 0.1)]% to [round(crossing_end, 0.1)]%)."
	summary += " Cleanup [cleanup_ms] ms ([image_count] images, [removals] removals), mobs [active_ms - cleanup_ms] ms (updates: [mob_count], slowest [slowest_ms] ms, pending [updates.Join(", ")])."
	if(slowest_detail)
		summary += " Slowest update (ms): [slowest_detail]"
	if(new_spike)
		worst_spike_ms = peak_slice_ms
		worst_spike = summary
	if(new_workload)
		worst_workload_ms = active_ms
		worst_workload = summary
	if(can_log)
		if(log_spike)
			next_spike_log = world.time + 10 SECONDS
		if(log_workload)
			next_workload_log = world.time + 10 SECONDS
		if(log_crossing)
			next_crossing_log = world.time + 10 SECONDS
		log_icon_updates(summary)

/datum/controller/subsystem/processing/iconupdates/Shutdown()
	if(GLOB.world_icon_updates_log && (spike_count || workload_count || crossing_count))
		log_icon_updates("Round summary: [workload_count] heavy workloads, [spike_count] runs with tick spikes, [crossing_count] tick crossings.")
		if(worst_workload)
			log_icon_updates("Largest workload: [worst_workload]")
		if(worst_spike)
			log_icon_updates("Longest spike: [worst_spike]")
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
