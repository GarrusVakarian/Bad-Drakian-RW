/datum/earned_triumph_leaderboard/proc/valid_archive_month(month)
	var/static/regex/format = regex(@"^[0-9]{4}-(0[1-9]|1[0-2])$")
	return istext(month) && length(month) == 7 && format.Find(month)

/datum/earned_triumph_leaderboard/proc/archive_path(month)
	return "[directory]archive/[month].json"

/// Called after subsystem initialization, or sooner if a player needs the leaderboard.
/datum/earned_triumph_leaderboard/proc/prepare_archives()
	if(active_month)
		return
	load()
	load_archive_index()
	schedule_save()

/datum/earned_triumph_leaderboard/proc/load_archive_index()
	active_month = current_month()
	var/list/closed_months = list()
	for(var/filename in flist("[directory]archive/"))
		var/month = copytext(filename, 1, 8)
		var/extension = copytext(filename, 8)
		if(!valid_archive_month(month) || (extension != ".json" && extension != ".json.tmp"))
			continue
		closed_months[month] = closed_months[month] || extension == ".json.tmp"
	for(var/month in sortTim(closed_months, GLOBAL_PROC_REF(cmp_text_asc)))
		if(closed_months[month])
			pending_archive_months += month
		else
			archived_months[month] = TRUE
		// A backwards clock adjustment must never reopen a completed month.
		if(cmp_text_asc(month, active_month) >= 0)
			var/month_number = text2num(copytext(month, 6))
			if(month_number == 12)
				active_month = "[text2num(copytext(month, 1, 5)) + 1]-01"
			else
				month_number++
				active_month = "[copytext(month, 1, 5)]-[month_number < 10 ? "0" : ""][month_number]"

	var/list/observed_months = list()
	for(var/account in records)
		var/list/record = records[account]
		prune_archived_scores(record)
		var/list/months = record["months"]
		for(var/month in months)
			observed_months |= month
			if(cmp_text_asc(month, active_month) > 0)
				active_month = month
	active_month_has_scores = (active_month in observed_months)
	for(var/month in observed_months)
		if(month != active_month)
			pending_archive_months |= month

/datum/earned_triumph_leaderboard/proc/update_archive_month()
	if(!active_month)
		prepare_archives()
		return
	var/month = current_month()
	if(cmp_text_asc(month, active_month) <= 0)
		return
	if(active_month_has_scores)
		pending_archive_months |= active_month
	active_month = month
	active_month_has_scores = FALSE
	// Publish in the regular save batch so a viewer or award never has to write an archive inline.
	schedule_save()

/datum/earned_triumph_leaderboard/proc/prune_archived_scores(list/record)
	var/list/months = record["months"]
	var/list/month_characters = record["month_characters"]
	for(var/index = length(months), index >= 1, index--)
		var/month = months[index]
		if(archived_months[month])
			months -= month
			month_characters -= month

/datum/earned_triumph_leaderboard/proc/save_archives()
	var/list/closing_months = sortTim(pending_archive_months.Copy(), GLOBAL_PROC_REF(cmp_text_asc))
	for(var/month in closing_months)
		if(!save_archive(month))
			log_world("Could not save earned Triumphs archive for [month].")
			return
		pending_archive_months -= month

/datum/earned_triumph_leaderboard/proc/save_archive(month)
	var/path = archive_path(month)
	var/staged_path = "[path].tmp"
	// A complete staging file is the frozen result, including after a restart.
	if(fexists(staged_path) && !read_archive(month, staged_path) && !fdel(staged_path))
		return FALSE
	if(!fexists(staged_path))
		var/list/entries = ranked_entries(month)
		if(!length(entries))
			return TRUE
		for(var/list/entry as anything in entries)
			var/list/record = records[entry[1]]
			var/list/month_characters = record["month_characters"]
			entry.len = 3
			var/character_name = month_characters[month]
			entry[3] = istext(character_name) ? character_name : null
		if(!write_snapshot(list("month" = month, "entries" = entries), staged_path))
			return FALSE
	if(!commit_snapshot(staged_path, path) || !fdel(staged_path))
		return FALSE
	archived_months[month] = TRUE
	sortTim(archived_months, GLOBAL_PROC_REF(cmp_text_asc))
	return TRUE

/datum/earned_triumph_leaderboard/proc/read_archive(month, path)
	var/content = file2text(path)
	if(!content)
		return null
	try
		var/list/snapshot = json_decode(content)
		if(!islist(snapshot) || snapshot["month"] != month || !islist(snapshot["entries"]))
			return null
		var/list/rows = list()
		var/list/entries = snapshot["entries"]
		for(var/entry in entries)
			if(!islist(entry))
				return null
			var/list/row = entry
			if(length(row) != 3)
				return null
			var/account = row[1]
			var/amount = row[2]
			var/character_name = row[3]
			if(!istext(account) || !account || ckey(account) != account || rows[account] || !isnum(amount) || amount <= 0 || (!isnull(character_name) && !istext(character_name)))
				return null
			rows[account] = row
		return rows
	catch(var/exception/error)
		log_world("Could not read earned Triumphs archive for [month]: [error]")
	return null

/datum/earned_triumph_leaderboard/proc/get_archive(month)
	if(!month || !archived_months[month])
		return null
	if(archive_cache_month != month)
		archive_cache_rows = read_archive(month, archive_path(month))
		archive_cache_month = archive_cache_rows ? month : null
	return archive_cache_rows

/datum/earned_triumph_leaderboard/proc/render_month_picker(selected_month, source_ref)
	var/list/links = list("<details><summary>Choose a month</summary><ul>")
	for(var/index = length(archived_months), index >= 1, index--)
		var/month = archived_months[index]
		if(month == selected_month)
			links += "<li><strong aria-current='date'>[month]</strong></li>"
		else
			links += "<li><a href='?src=[source_ref];triumph_rankings=archive;month=[month]'>[month]</a></li>"
	links += "</ul></details>"
	return links.Join()
