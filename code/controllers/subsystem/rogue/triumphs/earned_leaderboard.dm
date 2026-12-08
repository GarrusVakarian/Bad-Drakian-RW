/datum/earned_triumph_leaderboard
	var/directory = "data/triumph_leaderboards/earned/"
	var/loaded = FALSE
	var/list/records = list()
	var/list/unranked_character_names = list()
	var/list/dirty_accounts = list()
	var/save_timer
	var/monthly_cache_month
	var/list/monthly_ranks
	var/list/all_time_ranks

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
		if(!record || record["total"] <= 0)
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
		if(islist(record) && isnum(record["total"]) && record["total"] >= 0 && isnum(record["private"]))
			var/list/months = record["months"]
			if(!islist(months))
				if(("months" in record) || !isnum(record["monthly"]) || record["monthly"] < 0 || record["monthly"] > record["total"])
					return null
				// Read the single-month record from the original draft.
				months = list()
				var/old_month = record["month"]
				if(istext(old_month) && record["monthly"] > 0)
					months[old_month] = record["monthly"]
				record["months"] = months
				record -= list("month", "monthly")
			var/monthly_total = 0
			for(var/month in months)
				var/score = months[month]
				if(!istext(month) || !isnum(score) || score <= 0)
					return null
				monthly_total += score
			if(length(months) <= 2 && monthly_total <= record["total"])
				return record
		log_world("Invalid earned Triumphs record in [path].")
	catch(var/exception/error)
		log_world("Could not load earned Triumphs record in [path]: [error]")
	return null

/datum/earned_triumph_leaderboard/proc/get_or_create_record(account)
	load()
	var/list/record = records[account]
	if(!record)
		record = list("total" = 0, "months" = list(), "private" = (account in GLOB.anonymize))
		if(account in unranked_character_names)
			record["character"] = unranked_character_names[account]
			unranked_character_names -= account
		records[account] = record
	return record

/datum/earned_triumph_leaderboard/proc/record_award(account, amount)
	if(!account || account != ckey(account) || !isnum(amount) || amount <= 0)
		return
	var/list/record = get_or_create_record(account)
	var/month = current_month()
	var/list/months = record["months"]
	months[month] += amount
	// A clock correction around midnight may briefly put an award back in the previous month.
	if(length(months) > 2)
		var/list/month_keys = sortTim(months.Copy(), GLOBAL_PROC_REF(cmp_text_asc))
		months -= month_keys[1]
	record["total"] += amount
	monthly_ranks = null
	all_time_ranks = null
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
	record["character"] = character_name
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
	if(!save_timer && length(dirty_accounts))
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

/datum/earned_triumph_leaderboard/proc/save_record(account)
	var/path = "[directory]acct_[account].json"
	var/staged_path = "[path].tmp"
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

/// A calendar rollover only invalidates the monthly cache. The next viewer rebuilds it on demand.
/datum/earned_triumph_leaderboard/proc/get_ranks(monthly = TRUE)
	load()
	var/month = monthly ? current_month() : null
	if(monthly && monthly_ranks && monthly_cache_month == month)
		return monthly_ranks
	if(!monthly && all_time_ranks)
		return all_time_ranks

	var/list/entries = list()
	for(var/account in records)
		var/list/record = records[account]
		var/list/months = record["months"]
		var/amount = monthly ? months[month] : record["total"]
		if(amount > 0)
			entries += list(list(account, amount))
	sortTim(entries, GLOBAL_PROC_REF(cmp_earned_triumph_entry))
	var/list/ranked_scores = list()
	for(var/list/entry as anything in entries)
		ranked_scores[entry[1]] = entry[2]
	if(monthly)
		monthly_cache_month = month
		monthly_ranks = ranked_scores
	else
		all_time_ranks = ranked_scores
	return ranked_scores

/proc/cmp_earned_triumph_entry(list/a, list/b)
	var/score_order = cmp_numeric_dsc(a[2], b[2])
	return score_order || cmp_text_asc(a[1], b[1])

/datum/earned_triumph_leaderboard/proc/render(monthly, source_ref)
	var/list/ranks = get_ranks(monthly)
	var/month_link = monthly ? "<strong aria-current='page'>Monthly</strong>" : "<a href='?src=[source_ref];triumph_rankings=monthly'>Monthly</a>"
	var/all_time_link = monthly ? "<a href='?src=[source_ref];triumph_rankings=all_time'>All-time</a>" : "<strong aria-current='page'>All-time</strong>"
	var/period = monthly ? "[monthly_cache_month] (UTC)" : "Since earned Triumphs tracking began"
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
			th:last-child, td:last-child { text-align: right; }
		</style></head><body>
		<h1>Champions of the Vale</h1>
		<nav aria-label="Leaderboard period">[month_link] [all_time_link]</nav>
		<details>
			<summary>What counts and who can see me?</summary>
			<p>Eligible awards include the Early Riser and Ready bonuses, daily survival, ERP panel actions, blockades, God's Chosen objectives, divine interventions, and surviving notorious contracts.</p>
			<p>Refunds, admin grants, and Triumphs from unspent quirk points go to your wallet only.</p>
			<p>OOC Anonymize hides your entry from both tabs. Eligible Triumphs keep counting while you're hidden.</p>
		</details>
		<p>[period]</p>
		<table><thead><tr><th>Rank</th><th>Latest character</th><th>Earned Triumphs</th></tr></thead><tbody>
	"})
	var/position = 0
	for(var/account in ranks)
		var/list/record = records[account]
		if(record["private"] || (account in GLOB.anonymize))
			continue
		var/character_name = istext(record["character"]) ? html_encode(html_decode(record["character"])) : "Unknown"
		html += "<tr><td>[++position]</td><td>[character_name]</td><td>[num2text(ranks[account], 24)]</td></tr>"
		if(position == 21)
			break
	if(!position)
		html += "<tr><td colspan='3'>No earned Triumphs recorded for this period.</td></tr>"
	html += "</tbody></table></body></html>"
	return html.Join()

/datum/controller/subsystem/triumphs/proc/show_triumph_leaderboard(client/viewer, monthly = TRUE)
	if(viewer)
		viewer << browse(earned_leaderboard.render(monthly, REF(src)), "window=triumph_leaderboard;size=560x560")

/datum/controller/subsystem/triumphs/Topic(href, list/href_list)
	. = ..()
	if(.)
		return
	switch(href_list["triumph_rankings"])
		if("monthly")
			show_triumph_leaderboard(usr?.client)
		if("all_time")
			show_triumph_leaderboard(usr?.client, monthly = FALSE)
