/// Listed-turf lag guard: hard-cap total entries shown.
#define STATBROWSER_TURF_HARD_CAP 250
#define STATBROWSER_VIEWPORT_ICON_CAP 32

SUBSYSTEM_DEF(statpanels)
	name = "Stat Panels"
	wait = 4
	priority = FIRE_PRIORITY_STATPANEL
	runlevels = RUNLEVELS_DEFAULT | RUNLEVEL_LOBBY
	ss_flags = SS_NO_INIT
	can_fire = FALSE
	init_stage = INITSTAGE_EARLY
	var/list/viewers = list()
	var/list/currentrun = list()
	var/next_status_update = 0
	var/refresh_status = FALSE
	var/encoded_global_data
	var/calendar_date
	var/calendar_deadline
	var/calendar_label = "Calendar"
	var/list/global_data
	var/list/mc_data

	///how many subsystem fires between most tab updates
	var/default_wait = 10
	///how many subsystem fires between updates of the MC tab
	var/mc_wait = 5
	///how many full runs this subsystem has completed. used for variable rate refreshes.
	var/num_fires = 0

/datum/controller/subsystem/statpanels/Recover()
	viewers = SSstatpanels.viewers
	can_fire = !!length(viewers)

/datum/controller/subsystem/statpanels/proc/add_viewer(client/viewer)
	viewers |= viewer
	can_fire = TRUE

/datum/controller/subsystem/statpanels/proc/remove_viewer(client/viewer)
	viewers -= viewer
	if(!length(viewers))
		can_fire = FALSE

/datum/controller/subsystem/statpanels/fire(resumed = FALSE)
	if (!resumed)
		if(!length(viewers))
			return
		num_fires++
		global_data = null
		encoded_global_data = null
		src.currentrun = viewers.Copy()
		refresh_status = world.time >= next_status_update
		if(refresh_status)
			next_status_update = max(next_status_update + 1 SECONDS, world.time + wait)
		mc_data = null

	var/list/currentrun = src.currentrun
	while(length(currentrun))
		var/client/target = currentrun[length(currentrun)]
		currentrun.len--

		if(QDELETED(target) || !target.browser_stat_panel_active || !target.stat_panel?.is_ready())
			remove_viewer(target)
			continue

		if(target.stat_tab == "Round Info" && refresh_status)
			set_status_tab(target)
			// A viewer can disconnect or close the panel during the refresh.
			if(QDELETED(target) || !target.browser_stat_panel_active || !target.stat_panel?.is_ready())
				remove_viewer(target)
				continue

		if(isliving(target.mob))
			if(!target.statbrowser_stats_shown)
				target.stat_panel.send_message("add_stats_tab")
				target.statbrowser_stats_shown = TRUE
			if(target.stat_tab == "Stats" && refresh_status)
				set_stats_tab(target)
		else if(target.statbrowser_stats_shown)
			target.stat_panel.send_message("remove_stats_tab")
			target.statbrowser_stats_shown = FALSE

		// Share overrides only across this viewer's synchronous row and thumbnail updates.
		var/list/turf_overrides = null
		if((target.mob?.listed_turf || target.watched_browser_turf) && (target.listedturf_dirty || refresh_status))
			turf_overrides = target.update_listed_turf()
		if(target.listedturf_thumbnails_dirty)
			target.update_listed_turf_thumbnails(turf_overrides)

		if(!target.holder)
			if(target.statbrowser_admin_tabs_shown)
				target.stat_panel.send_message("remove_admin_tabs")
				target.statbrowser_admin_tabs_shown = FALSE
		else
			var/split_tabs = !!(target.prefs?.admin_chat_toggles & ADMIN_SPLIT_TABS)
			if(split_tabs != target.statbrowser_split_tabs)
				target.statbrowser_split_tabs = split_tabs
				target.stat_panel.send_message("update_split_admin_tabs", split_tabs)
			var/can_mc = !!check_rights_for(target, R_DEBUG)
			var/can_tickets = !!check_rights_for(target, R_AHELP)
			if(!target.statbrowser_admin_tabs_shown || ("MC" in target.panel_tabs) != can_mc || can_tickets != (!isnull(target.statbrowser_ticket_revision)))
				target.statbrowser_admin_tabs_shown = TRUE
				target.statbrowser_ticket_revision = can_tickets ? GLOB.ahelp_tickets.status_revision : null
				target.stat_panel.send_message("add_admin_tabs", list("href_token" = target.holder.href_token, "mc" = can_mc, "tickets" = can_tickets ? GLOB.ahelp_tickets.stat_entry() : null))

			if(can_mc && target.stat_tab == "MC" && Master.init_stage_completed >= INITSTAGE_MAX && (num_fires % mc_wait == 0 || (target.prefs?.admin_chat_toggles & ADMIN_FAST_MC_REFRESH)))
				set_MC_tab(target)

			if(can_tickets && target.stat_tab == "Admin" && num_fires % default_wait == 0)
				set_tickets_tab(target)

			if((!can_mc || !length(GLOB.sdql2_queries)) && ("SDQL2" in target.panel_tabs))
				target.stat_panel.send_message("remove_sdql2")

			else if(can_mc && length(GLOB.sdql2_queries) && (target.stat_tab == "SDQL2" || !("SDQL2" in target.panel_tabs)) && num_fires % default_wait == 0)
				set_SDQL2_tab(target)

		if(MC_TICK_CHECK)
			return

/datum/controller/subsystem/statpanels/proc/generate_status_data()
	var/datum/map_config/cached = SSmap_vote.next_map_config

	global_data = list()
	if(Master.init_stage_completed < INITSTAGE_MAX)
		var/datum/controller/subsystem/initializing = Master.current_initializing_subsystem
		global_data += "Server starting: [initializing ? "initializing [initializing.name]" : "loading"] (stage [Master.init_stage_completed + 1]/[INITSTAGE_MAX])"
	global_data += "MAP: [SSmapping.current_map?.map_name || "Loading..."]"

	if(cached)
		global_data += "Next Map: [cached.map_name]"

	global_data += "ROUND ID: [GLOB.rogue_round_id ? GLOB.rogue_round_id : "NULL"]"
	var/round_time = "ROUND TIME: [time2text(STATION_TIME_PASSED(), "hh:mm:ss", 0)] [world.time - SSticker.round_start_time]"
	var/vote_status = SSgamemode.get_round_vote_status()
	if(vote_status)
		round_time += " | VOTE: [vote_status]"
	global_data += round_time

	if(SSgamemode.roundvoteend)
		global_data += "ROUND END: [DisplayTimeText(SSgamemode.round_ends_at - world.time)]"

	var/ic_date = get_current_ic_date_as_string()
	var/deadline = SSticker.round_start_time + GLOB.round_timer
	if(SSgamemode.roundvoteend)
		deadline = max(deadline, SSgamemode.round_ends_at)
	if(SSgamemode.reb_end_time && SSmapping.retainer?.head_rebel_decree)
		deadline = min(deadline, SSticker.round_start_time + SSgamemode.reb_end_time)
	if(GLOB.todoverride)
		deadline = 0
	if(ic_date != calendar_date || deadline != calendar_deadline)
		calendar_date = ic_date
		calendar_deadline = deadline
		var/list/calendar_events = get_round_calendar_event_titles(deadline)
		calendar_label = length(calendar_events) ? "Calendar ([jointext(calendar_events, ", ")])" : "Calendar"
	global_data += list(
		list("god", LOWER_TEXT(SSgamemode.storyteller_name), "STORYTELLER: ", SSgamemode.storyteller_name),
		list("tod", tod_class(), "TIMEOFDAY: [weekday_name()] ᛉ [uppertext(GLOB.tod)] ᛉ [station_time_timestamp("hh:mm")]", uppertext(GLOB.tod)),
		"IC Date: [ic_date]",
		list("calendar", calendar_label),
		"IC Time: [station_time_timestamp()] [station_time()]",
		list("load", load_class(world.map_cpu), "TIME DILATION: [round(SStime_track.time_dilation_current,1)]% AVG:([round(SStime_track.time_dilation_avg_fast,1)]%, [round(SStime_track.time_dilation_avg,1)]%, [round(SStime_track.time_dilation_avg_slow,1)]%) | Map Tick: ", "[round(world.map_cpu, 1)]%"),
	)

	if(!CONFIG_GET(flag/disable_memory_stats))
		global_data += "Memory: [SSmemory_stats.last_rss_mb ? "[SSmemory_stats.last_rss_mb] MB/3900 MB" : "sampling..."]"


/datum/controller/subsystem/statpanels/proc/tod_class()
	switch(GLOB.tod)
		if("day")
			return "dae"
		if("night")
			return "nite"
	return GLOB.tod || ""

/datum/controller/subsystem/statpanels/proc/weekday_name()
	return GLOB.dayspassed ? uppertext(get_current_day_of_week_name()) : "TWILIGHT"

/*
 * send_message for the stat panel can be sent 1 of 4 things:
 * 1- A string entry, to show up as plain text.
 * 2- An empty string (""), which will translate to a new line, to for a break between lines.
 * 3- a list, in which the first entry is plain text, the second entry is highlighted text, and the third entry is a link
 * that clicking the second entry will take you to.
 * 4- a list with "same_line" as the first entry, which will automatically put it on the line above it,
 * with the second/third entry matching #3 (text & url), allowing you to have 2 clickable links on one line.
 */
/datum/controller/subsystem/statpanels/proc/set_status_tab(client/target)
	if(isnull(encoded_global_data))
		generate_status_data()
		encoded_global_data = url_encode(json_encode(global_data))
	// Round data is shared by all viewers. Serialize only the private rows per client.
	var/other_data = url_encode(json_encode(target.mob?.get_status_tab_items() || list()))
	target.stat_panel.send_raw_message("%7b%22type%22%3a%22update_stat%22%2c%22payload%22%3a%7b%22global_data%22%3a[encoded_global_data]%2c%22other_str%22%3a[other_data]%7d%7d")

/datum/controller/subsystem/statpanels/proc/set_stats_tab(client/target)
	var/mob/M = target.mob
	if(!M)
		return
	var/list/items = M.get_stats_tab_items()
	if(target.statbrowser_last_stats && compare_list(items, target.statbrowser_last_stats))
		return
	target.statbrowser_last_stats = items
	target.stat_panel.send_message("update_stats", items)

/datum/controller/subsystem/statpanels/proc/load_class(percent)
	if(percent >= 80)
		return "high"
	if(percent >= 50)
		return "mid"
	return "low"

/datum/controller/subsystem/statpanels/proc/set_MC_tab(client/target)
	var/turf/eye_turf = get_turf(target.eye)
	var/coord_entry = COORD(eye_turf)
	if(!mc_data)
		generate_mc_data()
	target.stat_panel.send_message("update_mc", list("mc_data" = mc_data, "coord_entry" = coord_entry))

/datum/controller/subsystem/statpanels/proc/set_tickets_tab(client/target)
	var/revision = GLOB.ahelp_tickets.status_revision
	if(!target.statbrowser_admin_tabs_shown || isnull(target.statbrowser_ticket_revision) || target.statbrowser_ticket_revision == revision)
		return
	target.statbrowser_ticket_revision = revision
	target.stat_panel.send_message("update_tickets", GLOB.ahelp_tickets.stat_entry())

/datum/controller/subsystem/statpanels/proc/set_SDQL2_tab(client/target)
	target.stat_panel.send_message("update_sdql2", collect_SDQL2_rows(GLOB.sdql2_queries))

/datum/controller/subsystem/statpanels/proc/collect_SDQL2_rows(list/queries)
	var/list/rows = list(list("", "Access Global SDQL2 List", REF(GLOB.sdql2_vv_statobj)))
	for(var/datum/SDQL2_query/query as anything in queries)
		var/list/query_stat = query.generate_stat()
		if(length(query_stat))
			rows += query_stat
	return rows

/datum/controller/subsystem/statpanels/proc/generate_mc_data()
	mc_data = list(
		list("", "CPU:", "[world.cpu] ([world.map_cpu] map + [world.cpu - world.map_cpu] process)"),
		list("", "Maptick Percent:", "[world.cpu ? round((world.map_cpu/world.cpu) * 100) : 0]%"),
		list("", "Controller Overview:", "Click to view", "", "Controller-Overview"),
	)
	if(!CONFIG_GET(flag/disable_memory_stats))
		mc_data[++mc_data.len] = list("", "Memory:", SSmemory_stats.last_rss_mb ? "[SSmemory_stats.last_rss_mb] MB/3900 MB" : "sampling...")
	mc_data += list(
		list("", "Instances:", "[num2text(world.contents.len, 10)]"),
		list("", "World Time:", "[world.time]"),
		list("", "Globals:", GLOB.stat_entry(), text_ref(GLOB)),
		list("", "[config]:", config.stat_entry(), text_ref(config)),
		list("", "Byond:", "(FPS:[world.fps]) (TickCount:[world.time/world.tick_lag]) (TickDrift:[round(Master.tickdrift,1)]([round((Master.tickdrift/(world.time/world.tick_lag))*100,0.1)]%))\n  (Internal Tick Usage: [round(MAPTICK_LAST_INTERNAL_TICK_USAGE,0.1)]%)"),
		list("", "Master Controller:", Master.stat_entry(), text_ref(Master)),
		list("", "Failsafe Controller:", Failsafe.stat_entry(), text_ref(Failsafe)),
		list("", "", "")
	)
	for(var/datum/controller/subsystem/sub_system as anything in Master.subsystems)
		mc_data[++mc_data.len] = list("\[[sub_system.state_letter()]]", sub_system.name, sub_system.stat_entry(), text_ref(sub_system))

///immediately update the active statpanel tab of the target client
/datum/controller/subsystem/statpanels/proc/immediate_send_stat_data(client/target)
	if(!target.browser_stat_panel_active || !target.stat_panel?.is_ready())
		return FALSE

	if(target.stat_tab == "Round Info")
		set_status_tab(target)
		return TRUE

	if(target.stat_tab == "Stats")
		set_stats_tab(target)
		return TRUE

	if(target.mob?.listed_turf && target.stat_tab == "Listed Turf")
		target.watch_listed_turf(target.mob.listed_turf)
		return TRUE

	if(!target.holder)
		return FALSE

	var/can_mc = check_rights_for(target, R_DEBUG)

	if(can_mc && target.stat_tab == "MC" && Master.init_stage_completed >= INITSTAGE_MAX)
		set_MC_tab(target)
		return TRUE

	if(target.stat_tab == "Admin" && check_rights_for(target, R_AHELP))
		set_tickets_tab(target)
		return TRUE

	if((!can_mc || !length(GLOB.sdql2_queries)) && ("SDQL2" in target.panel_tabs))
		target.stat_panel.send_message("remove_sdql2")

	else if(can_mc && length(GLOB.sdql2_queries) && target.stat_tab == "SDQL2")
		set_SDQL2_tab(target)

/mob/proc/open_listed_turf(turf/T)
	if(!client || !client.browser_stat_panel_active)
		listed_turf = T
		if(client)
			client.statpanel = T.name
		return
	client.open_browser_listed_turf(T)

/client/proc/open_browser_listed_turf(turf/T)
	if(stat_tab == "Listed Turf" && watched_browser_turf == T)
		listedturf_dirty = TRUE
		update_listed_turf()
		return
	stop_watching_listed_turf()
	mob.listed_turf = T
	stat_tab = "Listed Turf"
	stat_panel.send_message("create_listedturf", "[T]")
	watch_listed_turf(T)

/client/proc/watch_listed_turf(turf/T)
	if(watched_browser_turf != T)
		if(watched_browser_turf)
			stop_watching_listed_turf()
		watched_browser_turf = T
		RegisterSignal(T, list(COMSIG_TURF_ENTERED, COMSIG_TURF_EXITED, COMSIG_TURF_MOB_VISIBILITY_CHANGED), PROC_REF(mark_browser_turf_dirty))
	update_listed_turf(force = TRUE)

/client/proc/mark_browser_turf_dirty()
	SIGNAL_HANDLER
	listedturf_dirty = TRUE

/client/proc/stop_watching_listed_turf()
	if(watched_browser_turf)
		UnregisterSignal(watched_browser_turf, list(COMSIG_TURF_ENTERED, COMSIG_TURF_EXITED, COMSIG_TURF_MOB_VISIBILITY_CHANGED))
		watched_browser_turf = null
	listedturf_dirty = FALSE
	listedturf_thumbnails_dirty = FALSE
	listedturf_epoch++
	listedturf_row_order = null
	listedturf_rows = null
	listedturf_atoms = null
	listedturf_thumbnail_refs = null
	listedturf_thumbnail_urls = null
	listedturf_names = null
	listedturf_has_more = FALSE
	listedturf_items = null
	clear_listedturf_appearances()

/client/proc/clear_browser_listed_turf(notify = TRUE)
	stop_watching_listed_turf()
	if(mob)
		mob.listed_turf = null
	if(notify && stat_panel?.is_ready())
		stat_panel.send_message("remove_listedturf")

/client/proc/update_listed_turf(force = FALSE)
	var/turf/T = mob?.listed_turf
	if(!T || !mob.TurfAdjacent(T))
		clear_browser_listed_turf()
		return
	if(stat_tab != "Listed Turf")
		return
	if(!force && !listedturf_dirty && world.time < next_listedturf_check)
		return
	listedturf_dirty = FALSE
	next_listedturf_check = world.time + 2 SECONDS
	var/list/overrides = listedturf_overrides(T)
	var/list/things = listedturf_things(T, overrides)
	if(force || listedturf_changed(T, things))
		send_listed_turf(T, things)
	if(length(listedturf_thumbnail_refs))
		listedturf_thumbnails_dirty = TRUE
	return overrides

/client/proc/listedturf_overrides(turf/T)
	. = list()
	for(var/image/override_image in images)
		if(override_image.override && override_image.loc?.loc == T)
			. += override_image.loc

/// Perception can reveal ordinary sneaking, but spells can hide the sprite independently.
/mob/proc/hidden_from_turf_panel()
	return !alpha || mob_timers[MT_INVISIBILITY] > world.time

/client/proc/can_list_turf_atom(atom/thing, list/overrides)
	if(QDELETED(thing) || thing.invisibility > mob.see_invisible)
		return FALSE
	if(ismob(thing))
		var/mob/target = thing
		return !target.hidden_from_turf_panel()
	return thing.mouse_opacity && !(thing in overrides)

/client/proc/listedturf_things(turf/T, list/overrides = null)
	if(isnull(overrides))
		overrides = listedturf_overrides(T)
	. = list()
	for(var/atom/thing in T)
		if(length(.) > STATBROWSER_TURF_HARD_CAP)
			break
		if(thing != mob && can_list_turf_atom(thing, overrides))
			. += thing

/client/proc/listedturf_changed(turf/T, list/things)
	if(!listedturf_row_order || ((length(things) > STATBROWSER_TURF_HARD_CAP) != listedturf_has_more))
		return TRUE
	if(length(listedturf_items) != min(length(things), STATBROWSER_TURF_HARD_CAP))
		return TRUE
	if(listedturf_names[1] != T.name)
		return TRUE
	for(var/i in 1 to length(listedturf_items))
		var/atom/thing = things[i]
		if(listedturf_items[i] != thing || thing.name != listedturf_names[i + 1])
			return TRUE
	return FALSE

/client/proc/send_listed_turf(turf/T, list/things)
	listedturf_has_more = (length(things) > STATBROWSER_TURF_HARD_CAP)
	listedturf_items = things.Copy(1, min(length(things), STATBROWSER_TURF_HARD_CAP) + 1)
	listedturf_names = list(T.name)
	var/list/rows = list()
	var/list/atoms = list()
	var/list/order = list()
	var/list/changed = list()
	var/section_changed = FALSE
	var/list/removed = list()

	var/list/objects = list(mob, T) + listedturf_items
	for(var/atom/thing as anything in objects)
		var/ref = REF(thing)
		var/is_self = thing == mob
		var/is_header = is_self || thing == T
		var/list/row = list(is_self ? "You" : statpanel_strip_article("[thing]"), ref, is_self, is_header ? null : thing.statpanel_section)
		order += ref
		rows[ref] = row
		atoms[ref] = thing
		var/list/prior = LAZYACCESS(listedturf_rows, ref)
		if(!compare_list(prior, row))
			changed += list(list(ref, row))
			if(prior && prior[4] != row[4])
				section_changed = TRUE
		if(!is_header)
			listedturf_names += thing.name
	if(listedturf_has_more)
		order += "overflow"
		var/list/overflow = list("...more contents not shown", null, FALSE, "item")
		rows["overflow"] = overflow
		if(!LAZYACCESS(listedturf_rows, "overflow"))
			changed += list(list("overflow", overflow))
	for(var/ref in listedturf_rows)
		if(!rows[ref])
			removed += ref
	var/order_changed = section_changed || !compare_list(listedturf_row_order, order)
	if(order_changed || length(changed) || length(removed))
		stat_panel.send_message("update_listedturf", list(
			"epoch" = listedturf_epoch,
			"changed" = changed,
			"removed" = removed,
			"order" = order_changed ? order : null,
		))
	listedturf_row_order = order
	listedturf_rows = rows
	listedturf_atoms = atoms

/client/proc/request_listed_turf_thumbnails(list/request)
	if(!islist(request) || request["epoch"] != listedturf_epoch || stat_tab != "Listed Turf" || !watched_browser_turf)
		return
	var/list/refs = request["refs"]
	if(!islist(refs) || length(refs) > STATBROWSER_VIEWPORT_ICON_CAP)
		return
	var/list/validated = list()
	for(var/ref as anything in refs)
		if(istext(ref) && LAZYACCESS(listedturf_atoms, ref))
			validated |= ref
	listedturf_thumbnail_refs = validated
	listedturf_thumbnails_dirty = TRUE

/client/proc/update_listed_turf_thumbnails(list/overrides = null)
	listedturf_thumbnails_dirty = FALSE
	var/turf/T = watched_browser_turf
	if(!T || !mob || mob.listed_turf != T || !mob.TurfAdjacent(T) || stat_tab != "Listed Turf")
		clear_listedturf_appearances()
		listedturf_thumbnail_urls = null
		return
	var/list/old_appearances = listedturf_appearances
	listedturf_appearances = null
	var/list/urls = list()
	var/list/changed = list()
	if(isnull(overrides) && length(listedturf_thumbnail_refs))
		overrides = listedturf_overrides(T)
	for(var/ref in listedturf_thumbnail_refs)
		var/atom/thing = LAZYACCESS(listedturf_atoms, ref)
		if(QDELETED(thing))
			continue
		if(thing != mob && thing != T && (thing.loc != T || !can_list_turf_atom(thing, overrides)))
			continue
		var/url = listedturf_icon(thing, old_appearances)
		if(url)
			urls[ref] = url
			if(url != LAZYACCESS(listedturf_thumbnail_urls, ref))
				changed += list(list(ref, url))
	for(var/ref in listedturf_thumbnail_urls)
		if(!urls[ref])
			changed += list(list(ref, null))
	var/datum/hud/our_hud = mob?.hud_used
	if(our_hud?.vis_holder)
		for(var/appearance_key in old_appearances)
			if(!LAZYACCESS(listedturf_appearances, appearance_key))
				our_hud.vis_holder.vis_contents -= old_appearances[appearance_key]
	listedturf_thumbnail_urls = urls
	if(length(changed))
		stat_panel.send_message("update_listedturf_thumbnails", list("epoch" = listedturf_epoch, "changed" = changed))

/client/proc/statpanel_can_drag(atom/thing)
	if(!mob || QDELETED(thing))
		return FALSE
	if(thing == mob)
		return TRUE
	var/turf/T = mob.listed_turf
	if(!T || !mob.TurfAdjacent(T))
		return FALSE
	if(thing == T)
		return TRUE
	if(thing.loc != T || thing.invisibility > mob.see_invisible)
		return FALSE
	return thing in listedturf_things(T)

/client/proc/listedturf_icon(atom/thing, list/old_appearances)
	if(!thing.icon)
		return null
	if(ismob(thing) || length(thing.overlays) > 2 || !isfile(thing.icon))
		var/appearance_key = thing.appearance
		var/atom/movable/screen/container = LAZYACCESS(listedturf_appearances, appearance_key) || LAZYACCESS(old_appearances, appearance_key)
		if(!container)
			var/static/icon_serial = 0
			container = mob?.send_appearance(copy_appearance_filter_overlays(appearance_key), 0)
			container?.name = "[++icon_serial]"
		if(container)
			LAZYSET(listedturf_appearances, appearance_key, container)
			return "\ref[container]?v=[container.name]"
	return "\ref[thing.icon]?state=[thing.icon_state]&dir=[thing.dir]"

/client/proc/clear_listedturf_appearances()
	if(!LAZYLEN(listedturf_appearances))
		return
	var/datum/hud/our_hud = mob?.hud_used
	if(our_hud?.vis_holder)
		for(var/appearance_key in listedturf_appearances)
			our_hud.vis_holder.vis_contents -= listedturf_appearances[appearance_key]
	listedturf_appearances = null

/atom
	var/statpanel_section = "item"

/mob
	statpanel_section = "mob"

/obj/structure
	statpanel_section = "furniture"

/obj/machinery
	statpanel_section = "furniture"

/proc/statpanel_strip_article(name)
	if(findtext(name, "the ") == 1)
		return copytext(name, 5)
	return name

#undef STATBROWSER_TURF_HARD_CAP
#undef STATBROWSER_VIEWPORT_ICON_CAP

/mob/Stat()
	..()
	if(!client || client.browser_stat_panel_active)
		return
	// && check_rights(R_ADMIN,0)
	var/time_left = SSgamemode.round_ends_at - world.time
	var/days = SSstatpanels.weekday_name()

	if(client)
		if(statpanel("RoundInfo"))
			stat(null, "MAP: [SSmapping.current_map?.map_name || "Loading..."]")
			var/datum/map_config/cached = SSmap_vote.next_map_config
			if(cached)
				stat(null, "Next Map: [cached.map_name]")
			stat(null, "ROUND ID: [GLOB.rogue_round_id ? GLOB.rogue_round_id : "NULL"]")
			var/round_time = "ROUND TIME: [time2text(STATION_TIME_PASSED(), "hh:mm:ss", 0)] [world.time - SSticker.round_start_time]"
			var/vote_status = SSgamemode.get_round_vote_status()
			if(vote_status)
				round_time += " | VOTE: [vote_status]"
			stat(null, round_time)

			if(SSgamemode.roundvoteend)
				stat("ROUND END: [DisplayTimeText(time_left)]")
			if(client?.holder)
				stat(null, "ROUND TrueTime: [worldtime2text()] [world.time]")
			stat(null, "STORYTELLER: [SSgamemode.storyteller_name]")
			stat(null, "TIMEOFDAY: [days] ᛉ [uppertext(GLOB.tod)] ᛉ [station_time_timestamp("hh:mm")]")
			stat(null, "IC Time: [station_time_timestamp()] [station_time()]")
			stat(null, "PING: [round(client.lastping, 1)]ms (Average: [round(client.avgping, 1)]ms)")
			stat(null, "TIME DILATION: [round(SStime_track.time_dilation_current,1)]% AVG:([round(SStime_track.time_dilation_avg_fast,1)]%, [round(SStime_track.time_dilation_avg,1)]%, [round(SStime_track.time_dilation_avg_slow,1)]%)")
			if(!CONFIG_GET(flag/disable_memory_stats))
				stat(null, "Memory: [SSmemory_stats.last_rss_mb ? "[SSmemory_stats.last_rss_mb] MB/3900 MB" : "sampling..."]")
			if(check_rights(R_ADMIN,0))
				stat(null, SSmigrants.get_status_line())
				stat(null, "Player count: [GLOB.clients.len]") // If someone deletes this again I will slap your balls

	if(client && client.holder && check_rights(R_DEBUG,0))
		if(statpanel("MC"))
			var/turf/T = get_turf(client.eye)
			stat("Location:", COORD(T))
			stat("CPU:", "[world.cpu] ([world.map_cpu] map + [world.cpu - world.map_cpu] process)")
			stat("Maptick Percent:", "[world.cpu ? round(world.map_cpu / world.cpu * 100) : 0]%")
			if(!CONFIG_GET(flag/disable_memory_stats))
				stat("Memory:", SSmemory_stats.last_rss_mb ? "[SSmemory_stats.last_rss_mb] MB/3900 MB" : "sampling...")
			stat("Instances:", "[num2text(world.contents.len, 10)]")
			stat("World Time:", "[world.time]")
			GLOB.show_legacy_stat_entry("Globals:")
			config.show_legacy_stat_entry("[config.name]:")
			stat(null)
			if(Master)
				stat("Byond:", "(FPS:[world.fps]) (TickCount:[world.time/world.tick_lag]) (TickDrift:[round(Master.tickdrift,1)]([world.time ? round(Master.tickdrift / (world.time / world.tick_lag) * 100, 0.1) : 0]%))")
				Master.show_legacy_stat_entry("Master Controller:")
			else
				stat("Master Controller:", "ERROR")
			if(Failsafe)
				Failsafe.show_legacy_stat_entry("Failsafe Controller:")
			else
				stat("Failsafe Controller:", "ERROR")
			if(Master)
				stat(null)
				for(var/datum/controller/subsystem/SS in Master.subsystems)
					SS.show_legacy_stat_entry(SS.can_fire ? "\[[SS.state_letter()]][SS.name]" : SS.name)
		if(length(GLOB.sdql2_queries))
			if(statpanel("SDQL2"))
				stat("Access Global SDQL2 List", GLOB.sdql2_vv_statobj)
				for(var/i in GLOB.sdql2_queries)
					var/datum/SDQL2_query/Q = i
					Q.generate_stat(native = TRUE)

	if(check_rights(R_AHELP, FALSE))
		if(statpanel("Tickets"))
			GLOB.ahelp_tickets.stat_entry(native = TRUE)

	if(listed_turf && client)
		if(!TurfAdjacent(listed_turf))
			listed_turf = null
		else
			statpanel(listed_turf.name, null, listed_turf)
			var/list/overrides = list()
			for(var/image/I in client.images)
				if(I.loc && I.loc.loc == listed_turf && I.override)
					overrides += I.loc
			for(var/atom/A in listed_turf)
				if(!A.mouse_opacity)
					continue
				if(A.invisibility > see_invisible)
					continue
				if(overrides.len && (A in overrides))
					continue
				if(ismob(A) && A != src)
					var/mob/target = A
					if(target.hidden_from_turf_panel())
						continue
				statpanel(listed_turf.name, null, A)

/datum/controller/proc/show_legacy_stat_entry(title)
	if(!statclick)
		statclick = new /obj/effect/statclick/debug(null, "Initializing...", src)
	stat(title, statclick.update(stat_entry()))
