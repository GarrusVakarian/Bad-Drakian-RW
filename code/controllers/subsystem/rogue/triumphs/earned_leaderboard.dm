/datum/earned_triumph_leaderboard
	var/directory = "data/triumph_leaderboards/earned/"
	var/loaded = FALSE
	var/list/records = list()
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
	for(var/filename in flist(directory))
		var/extension_start = length(filename) - 4
		if(extension_start <= 6 || copytext(filename, 1, 6) != "acct_" || copytext(filename, extension_start) != ".json")
			continue
		var/account = copytext(filename, 6, extension_start)
		if(!account || account != ckey(account))
			continue
		try
			var/list/record = json_decode(file2text("[directory][filename]"))
			if(islist(record) && isnum(record["total"]) && record["total"] >= 0 && isnum(record["monthly"]) && record["monthly"] >= 0 && record["monthly"] <= record["total"])
				records[account] = record
			else
				log_world("Invalid earned Triumphs record in [filename].")
		catch(var/exception/error)
			log_world("Could not load earned Triumphs record in [filename]: [error]")

/datum/earned_triumph_leaderboard/proc/get_or_create_record(account)
	load()
	var/list/record = records[account]
	if(!record)
		record = list("total" = 0, "monthly" = 0, "private" = (account in GLOB.anonymize))
		records[account] = record
	return record

/datum/earned_triumph_leaderboard/proc/record_award(account, amount)
	if(!account || account != ckey(account) || !isnum(amount) || amount <= 0)
		return
	var/list/record = get_or_create_record(account)
	var/month = current_month()
	if(record["month"] != month)
		record["month"] = month
		record["monthly"] = 0
	record["monthly"] += amount
	record["total"] += amount
	monthly_ranks = null
	all_time_ranks = null
	queue_save(account)

/datum/earned_triumph_leaderboard/proc/record_character(account, character_name)
	if(!account || account != ckey(account) || !istext(character_name) || !length(character_name))
		return
	var/list/record = get_or_create_record(account)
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
	if(!save_timer)
		save_timer = addtimer(CALLBACK(src, PROC_REF(flush_pending)), 15 SECONDS, TIMER_STOPPABLE)

/datum/earned_triumph_leaderboard/proc/flush_pending()
	save_timer = null
	flush()

/datum/earned_triumph_leaderboard/proc/flush()
	if(save_timer)
		deltimer(save_timer)
		save_timer = null
	for(var/account in dirty_accounts.Copy())
		save_record(account)

/datum/earned_triumph_leaderboard/proc/save_record(account)
	var/path = "[directory]acct_[account].json"
	var/staged_path = "[path].tmp"
	fdel(staged_path)
	if(!text2file(json_encode(records[account]), staged_path) || !fcopy(staged_path, path))
		log_world("Could not save earned Triumphs record for [account].")
		return FALSE
	fdel(staged_path)
	dirty_accounts -= account
	return TRUE

/// A calendar rollover only invalidates the monthly cache. The next viewer rebuilds it on demand.
/datum/earned_triumph_leaderboard/proc/get_ranks(monthly = TRUE)
	load()
	var/month = monthly ? current_month() : null
	if(monthly && monthly_ranks && monthly_cache_month == month)
		return monthly_ranks
	if(!monthly && all_time_ranks)
		return all_time_ranks

	var/list/accounts = list()
	var/list/scores = list()
	for(var/account in records)
		var/list/record = records[account]
		if(monthly && record["month"] != month)
			continue
		var/amount = record[monthly ? "monthly" : "total"]
		if(amount > 0)
			accounts += account
			scores[account] = amount
	// TimSort is stable, so tied scores retain ckey order.
	accounts = sortTim(accounts, GLOBAL_PROC_REF(cmp_text_asc))
	var/list/ranked_scores = list()
	for(var/account in accounts)
		ranked_scores[account] = scores[account]
	ranked_scores = sortTim(ranked_scores, GLOBAL_PROC_REF(cmp_numeric_dsc), associative = TRUE)
	if(monthly)
		monthly_cache_month = month
		monthly_ranks = ranked_scores
	else
		all_time_ranks = ranked_scores
	return ranked_scores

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
			a { color: #e5b986; }
			table { width: 100%; border-collapse: collapse; }
			th, td { padding: 7px 5px; border-bottom: 1px solid #483232; text-align: left; }
			th:last-child, td:last-child { text-align: right; }
		</style></head><body>
		<h1>Champions of the Vale</h1>
		<nav aria-label="Leaderboard period">[month_link] [all_time_link]</nav>
		<p>[period]</p>
		<table><thead><tr><th>Rank</th><th>CKEY</th><th>Latest character</th><th>Earned Triumphs</th></tr></thead><tbody>
	"})
	var/position = 0
	for(var/account in ranks)
		var/list/record = records[account]
		if(record["private"] || (account in GLOB.anonymize))
			continue
		var/character_name = istext(record["character"]) ? html_encode(html_decode(record["character"])) : "Unknown"
		html += "<tr><td>[++position]</td><td>[html_encode(account)]</td><td>[character_name]</td><td>[num2text(ranks[account], 24)]</td></tr>"
		if(position == 21)
			break
	if(!position)
		html += "<tr><td colspan='4'>No earned Triumphs recorded for this period.</td></tr>"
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
