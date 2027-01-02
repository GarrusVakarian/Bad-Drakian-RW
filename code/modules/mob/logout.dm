/mob/Logout()
	active_storage?.close(src)
	if(client)
		client.tgui_say?.dismiss()
		if(client.browser_stat_panel_active && (listed_turf || client.watched_browser_turf))
			client.clear_browser_listed_turf()
		if(client.pending_map_click)
			SSinput.verb_queue -= client.pending_map_click
			client.pending_map_click = null
	listed_turf = null
	shifting = FALSE
	log_message("[key_name(src)] is no longer owning mob [src]([src.type])", LOG_OWNERSHIP)
	SStgui.on_logout(src)
	unset_machine()
	clear_typing_indicator("disconnected")
	GLOB.player_list -= src
	GLOB.temporary_plump_hud.forget_viewer(src)

	SEND_SIGNAL(src, COMSIG_MOB_LOGOUT)
	SEND_GLOBAL_SIGNAL(COMSIG_GLOB_PLAYER_LOGOUT, src)
	..()

	if(loc)
		loc.on_log(FALSE)

	if(client)
		for(var/foo in client.player_details.post_logout_callbacks)
			var/datum/callback/CB = foo
			CB.Invoke()

	become_uncliented()
	return TRUE
