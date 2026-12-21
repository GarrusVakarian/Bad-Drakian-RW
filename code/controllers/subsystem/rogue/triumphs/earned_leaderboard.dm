/datum/earned_triumph_leaderboard
	var/directory = "data/triumph_leaderboards/earned/"
	var/loaded = FALSE
	var/list/records = list()
	var/list/unranked_character_names = list()
	var/list/dirty_accounts = list()
	var/save_timer
	var/monthly_cache_month
	var/list/monthly_ranks
	var/active_month
	var/active_month_has_scores = FALSE
	var/list/archived_months = list()
	var/list/pending_archive_months = list()
	var/archive_cache_month
	var/list/archive_cache_rows

/datum/earned_triumph_leaderboard/proc/current_month()
	return time2text(world.realtime, "YYYY-MM", 0)

/datum/earned_triumph_leaderboard/proc/load()
	if(loaded)
		return
	loaded = TRUE
	var/list/accounts = list()
	for(var/filename in flist(directory))
		var/has_staged_file = copytext(filename, -4) == ".tmp"
		if(has_staged_file)
			filename = copytext(filename, 1, -4)
		var/extension_start = length(filename) - 4
		if(extension_start <= 6 || copytext(filename, 1, 6) != "acct_" || copytext(filename, extension_start) != ".json")
			continue
		var/account = copytext(filename, 6, extension_start)
		if(!account || account != ckey(account))
			continue
		accounts[account] = accounts[account] || has_staged_file
	for(var/account in accounts)
		var/path = "[directory]acct_[account].json"
		var/staged_path = "[path].tmp"
		// A staged record is a full newer snapshot, so replay cannot count a reward twice.
		var/list/staged_record = accounts[account] ? read_record(staged_path) : null
		var/list/record = staged_record ? staged_record : read_record(path)
		if(!record)
			continue
		records[account] = record
		if(staged_record)
			if(commit_snapshot(staged_path, path))
				fdel(staged_path)
			else
				queue_save(account)

/datum/earned_triumph_leaderboard/proc/read_record(path)
	if(!fexists(path))
		return null
	try
		var/list/record = json_decode(file2text(path))
		if(islist(record) && isnum(record["private"]))
			var/legacy_total = record["total"]
			if(("total" in record) && (!isnum(legacy_total) || legacy_total <= 0))
				return null
			var/list/months = record["months"]
			if(!islist(months))
				if(("months" in record) || !isnum(legacy_total) || !isnum(record["monthly"]) || record["monthly"] < 0 || record["monthly"] > legacy_total)
					return null
				// Read the single-month record from the original draft.
				months = list()
				var/old_month = record["month"]
				if(istext(old_month) && record["monthly"] > 0)
					months[old_month] = record["monthly"]
				record["months"] = months
				record -= list("month", "monthly")
			var/list/month_characters = record["month_characters"]
			if(!islist(month_characters))
				month_characters = list()
				record["month_characters"] = month_characters
			var/monthly_total = 0
			for(var/month in months)
				var/score = months[month]
				if(!valid_archive_month(month) || !isnum(score) || score <= 0)
					return null
				monthly_total += score
				if(!(month in month_characters))
					month_characters[month] = record["character"]
			if(isnull(legacy_total) || monthly_total <= legacy_total)
				record -= "total"
				return record
		log_world("Invalid earned Triumphs record in [path].")
	catch(var/exception/error)
		log_world("Could not load earned Triumphs record in [path]: [error]")
	return null

/datum/earned_triumph_leaderboard/proc/get_or_create_record(account)
	load()
	var/list/record = records[account]
	if(!record)
		record = list("months" = list(), "month_characters" = list(), "private" = (account in GLOB.anonymize))
		if(account in unranked_character_names)
			record["character"] = unranked_character_names[account]
			unranked_character_names -= account
		records[account] = record
	return record

/datum/earned_triumph_leaderboard/proc/record_award(account, amount)
	if(!account || account != ckey(account) || !isnum(amount) || amount <= 0)
		return
	var/list/record = get_or_create_record(account)
	update_archive_month()
	var/list/months = record["months"]
	var/list/month_characters = record["month_characters"]
	months[active_month] += amount
	month_characters[active_month] = record["character"]
	active_month_has_scores = TRUE
	monthly_ranks = null
	queue_save(account)

/datum/earned_triumph_leaderboard/proc/record_character(account, character_name)
	if(!account || account != ckey(account) || !istext(character_name) || !length(character_name))
		return
	load()
	var/list/record = records[account]
	if(!record)
		unranked_character_names[account] = character_name
		return
	if(record["character"] == character_name)
		return
	update_archive_month()
	record["character"] = character_name
	var/list/months = record["months"]
	if(months[active_month])
		var/list/month_characters = record["month_characters"]
		month_characters[active_month] = character_name
	queue_save(account)

/datum/earned_triumph_leaderboard/proc/set_private(account, hide_entry)
	load()
	var/list/record = records[account]
	if(!record || record["private"] == !!hide_entry)
		return
	record["private"] = !!hide_entry
	// Persist privacy changes immediately so an offline account stays hidden after a restart.
	if(!save_record(account))
		queue_save(account)

/datum/earned_triumph_leaderboard/proc/queue_save(account)
	dirty_accounts[account] = TRUE
	schedule_save()

/datum/earned_triumph_leaderboard/proc/schedule_save()
	if(!save_timer && (length(dirty_accounts) || length(pending_archive_months)))
		save_timer = addtimer(CALLBACK(src, PROC_REF(flush_pending)), 15 SECONDS, TIMER_STOPPABLE)

/datum/earned_triumph_leaderboard/proc/flush_pending()
	save_timer = null
	flush()
	schedule_save()

/datum/earned_triumph_leaderboard/proc/flush()
	if(save_timer)
		deltimer(save_timer)
		save_timer = null
	for(var/account in dirty_accounts.Copy())
		save_record(account)
	// Keep the source scores durable before publishing a snapshot for the month.
	if(!length(dirty_accounts) && length(pending_archive_months))
		save_archives()

/datum/earned_triumph_leaderboard/proc/save_record(account)
	var/path = "[directory]acct_[account].json"
	var/staged_path = "[path].tmp"
	prune_archived_scores(records[account])
	// Promote a recoverable snapshot before writing another one.
	if(!recover_staged_record(path, staged_path) || !write_snapshot(records[account], staged_path) || !commit_snapshot(staged_path, path))
		log_world("Could not save earned Triumphs record for [account].")
		return FALSE
	fdel(staged_path)
	dirty_accounts -= account
	return TRUE

/datum/earned_triumph_leaderboard/proc/recover_staged_record(path, staged_path)
	if(!fexists(staged_path))
		return TRUE
	if(read_record(staged_path) && !commit_snapshot(staged_path, path))
		return FALSE
	return fdel(staged_path)

/datum/earned_triumph_leaderboard/proc/write_snapshot(list/record, staged_path)
	return text2file(json_encode(record), staged_path)

/datum/earned_triumph_leaderboard/proc/commit_snapshot(staged_path, path)
	return fcopy(staged_path, path)

/datum/earned_triumph_leaderboard/proc/get_ranks()
	load()
	update_archive_month()
	if(monthly_ranks && monthly_cache_month == active_month)
		return monthly_ranks

	var/list/ranked_scores = list()
	for(var/list/entry as anything in ranked_entries(active_month))
		ranked_scores[entry[1]] = entry[2]
	monthly_cache_month = active_month
	monthly_ranks = ranked_scores
	return ranked_scores

/datum/earned_triumph_leaderboard/proc/ranked_entries(month)
	var/list/entries = list()
	for(var/account in records)
		var/list/record = records[account]
		var/list/months = record["months"]
		var/amount = months[month]
		if(amount > 0)
			entries += list(list(account, amount))
	sortTim(entries, GLOBAL_PROC_REF(cmp_earned_triumph_entry))
	return entries

/proc/cmp_earned_triumph_entry(list/a, list/b)
	var/score_order = cmp_numeric_dsc(a[2], b[2])
	return score_order || cmp_text_asc(a[1], b[1])

/datum/earned_triumph_leaderboard/proc/render(source_ref, past_month = null, viewer_account = null)
	var/show_archive = !isnull(past_month)
	if(show_archive)
		load()
		update_archive_month()
		if(!past_month || !archived_months[past_month])
			past_month = length(archived_months) ? archived_months[length(archived_months)] : null
	var/list/archive_rows = show_archive ? get_archive(past_month) : null
	var/list/ranks = show_archive ? archive_rows : get_ranks()
	var/month_link = !show_archive ? "<strong aria-current='page'>Monthly</strong>" : "<a href='?src=[source_ref];triumph_rankings=monthly'>Monthly</a>"
	var/archive_link = show_archive ? "<strong aria-current='page'>Past Months</strong>" : "<a href='?src=[source_ref];triumph_rankings=archive'>Past Months</a>"
	var/period = "[monthly_cache_month] (UTC)"
	var/name_heading = "Latest character"
	if(show_archive)
		period = past_month ? "[past_month] (UTC)" : "No completed months yet."
		if(length(pending_archive_months))
			period = past_month ? "[period] &middot; A newer month is being saved." : "The latest month is being saved."
		name_heading = "Character at month end"
	var/month_picker = show_archive && past_month ? render_month_picker(past_month, source_ref) : ""
	var/list/html = list({"
		<!doctype html><html lang="en"><head><meta charset="UTF-8"><title>Champions of the Vale</title>
		<style>
			body { margin: 18px; background: #1b1416; color: #e7d7c7; font: 14px Georgia, serif; }
			h1 { margin: 0 0 16px; font-size: 22px; }
			nav { padding-bottom: 8px; border-bottom: 1px solid #62403d; }
			nav strong, nav a { display: inline-block; padding: 5px 11px; }
			nav strong { background: #59332f; color: #ffe8bd; }
			a, summary { color: #e5b986; }
			details { margin-top: 12px; }
			summary { cursor: pointer; }
			details p { margin: 8px 0; }
			table { width: 100%; border-collapse: collapse; }
			th, td { padding: 7px 5px; border-bottom: 1px solid #483232; text-align: left; }
			tr.personal td { border-top: 2px solid #e5b986; }
			th:last-child, td:last-child { text-align: right; }
		</style></head><body>
		<h1>Champions of the Vale</h1>
		<nav aria-label="Leaderboard period">[month_link] [archive_link]</nav>
		<details>
			<summary>What counts and who can see me?</summary>
			<p>The top 20 are public. Your name is underlined. If you rank lower, only you see your row below the top 20.</p>
			<p>Eligible awards include the Early Riser and Ready bonuses, daily survival, ERP panel actions, blockades, God's Chosen objectives, divine interventions, and surviving notorious contracts.</p>
			<p>Refunds, admin grants, and Triumphs from unspent quirk points go to your wallet only.</p>
			<p>OOC Anonymize hides your entry from all leaderboard views.</p>
		</details>
		[month_picker]
		<p>[period]</p>
		<table><thead><tr><th>Rank</th><th>[name_heading]</th><th>Earned Triumphs</th></tr></thead><tbody>
	"})
	var/list/viewer_record = viewer_account ? records[viewer_account] : null
	var/viewer_hidden = viewer_account && (viewer_record?["private"] || (viewer_account in GLOB.anonymize))
	var/looking_for_viewer = viewer_account && !viewer_hidden && viewer_record && ranks?[viewer_account]
	var/position = 0
	for(var/account in ranks)
		var/list/record = records[account]
		if(!record || record["private"] || (account in GLOB.anonymize))
			continue
		position++
		// Count visible places beyond the cutoff without rendering other players' rows.
		if(position > 20 && account != viewer_account)
			continue
		var/list/archive_row = archive_rows?[account]
		var/name = show_archive ? archive_row[3] : record["character"]
		var/amount = show_archive ? archive_row[2] : ranks[account]
		var/character_name = istext(name) ? html_encode(html_decode(name)) : "Unknown"
		if(account == viewer_account)
			character_name = "<u>[character_name]</u>"
			looking_for_viewer = FALSE
		var/row_tag = position > 20 ? "<tr class='personal'>" : "<tr>"
		html += "[row_tag]<td>[position]</td><td>[character_name]</td><td>[num2text(amount, 24)]</td></tr>"
		if(position >= 20 && !looking_for_viewer)
			break
	if(!position)
		html += "<tr><td colspan='3'>No earned Triumphs recorded for this period.</td></tr>"
	html += "</tbody></table>"
	if(viewer_hidden)
		html += "<p>Your ranking is hidden by OOC Anonymize.</p>"
	else if(viewer_account && ranks && !ranks[viewer_account] && position)
		html += "<p>You have no earned Triumphs for this period.</p>"
	html += "</body></html>"
	return html.Join()

/datum/controller/subsystem/triumphs/proc/show_triumph_leaderboard(client/viewer, past_month = null)
	if(viewer)
		viewer << browse(earned_leaderboard.render(REF(src), past_month, viewer.ckey), "window=triumph_leaderboard;size=560x560")

/datum/controller/subsystem/triumphs/Topic(href, list/href_list)
	. = ..()
	if(.)
		return
	switch(href_list["triumph_rankings"])
		if("monthly")
			show_triumph_leaderboard(usr?.client)
		if("archive")
			show_triumph_leaderboard(usr?.client, past_month = href_list["month"] || "")
