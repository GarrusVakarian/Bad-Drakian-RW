/client/var/datum/tgui_say/tgui_say

/datum/tgui_say
	var/client/client
	var/datum/tgui_window/window
	var/available = FALSE
	var/window_open = FALSE
	var/serial = 0
	var/acknowledged = FALSE
	var/retrying = FALSE
	var/list/macros = list()
	var/list/partial_packets

/datum/tgui_say/New(client/owner)
	client = owner
	window = new(owner, "tgui_say")
	window.is_browser = TRUE
	window.subscribe(src, PROC_REF(on_message))

/datum/tgui_say/Destroy()
	window.unsubscribe(src)
	if(client)
		client.tgui_windows -= window.id
	QDEL_NULL(window)
	client = null
	return ..()

/datum/tgui_say/proc/initialize()
	set waitfor = FALSE
	if(!client)
		return
	available = FALSE
	bind_hotkeys(client.prefs)
	client.tgui_windows[window.id] = window
	window.initialize(
		inline_css = file("tgui/public/tgui-say.bundle.css"),
		inline_js = file("tgui/public/tgui-say.bundle.js"),
	)

/datum/tgui_say/proc/bind_hotkeys(datum/preferences/settings)
	for(var/macro_id in macros)
		winset(client, macro_id, "parent=none")
	macros.Cut()
	if(settings?.legacy_byond_dialog)
		if(window_open)
			dismiss()
		return
	if(!available || !settings?.hotkeys)
		return
	var/static/list/commands = list(
		"Say" = "say_indicator",
		"Me" = "me_indicator",
		"admin_say" = ".asay-editor",
		"LOOC" = ".looc-editor",
	)
	var/static/regex/eligible_key = regex(@"^([A-Z]|F[1-9]|F1[0-2])$")
	for(var/key in settings.key_bindings)
		var/list/bindings = settings.key_bindings[key]
		if(length(bindings) != 1 || !(bindings[1] in commands))
			continue
		if(!eligible_key.Find(key))
			continue
		if(bindings[1] == "admin_say" && !client.holder)
			continue
		var/command = commands[bindings[1]]
		var/hotkey_channel = bindings[1] == "admin_say" ? ADMIN_CHANNEL : bindings[1]
		var/macro_id = "speech-[key]"
		macros += macro_id
		winset(client, macro_id, list(
			"parent" = SKIN_MACROSET_HOTKEYS,
			"name" = key,
			"command" = ".output tgui_say:speechHotkey [hotkey_channel]\n.winset \"command=[command] tgui_say.is-visible=true tgui_say.focus=true\"",
		))
		// Avoid BYOND treating a modified key as its unmodified binding.
		for(var/chord in list("Shift+[key]", "Ctrl+[key]", "Alt+[key]", "Ctrl+Shift+[key]", "Alt+Shift+[key]", "Alt+Ctrl+[key]", "Alt+Ctrl+Shift+[key]"))
			var/chord_id = "[macro_id]-[replacetext(chord, "+", "-")]"
			macros += chord_id
			winset(client, chord_id, list("parent" = SKIN_MACROSET_HOTKEYS, "name" = chord, "command" = "KeyDown [key]"))

/client/verb/open_asay_editor()
	set hidden = TRUE
	set name = ".asay-editor"
	get_admin_say()

/client/verb/open_looc_editor()
	set hidden = TRUE
	set name = ".looc-editor"
	get_looc()

/datum/tgui_say/proc/show_editor()
	winset(client, window.id, "is-visible=true;focus=true")
	window.send_message("open", list(
		"id" = serial,
		"channel" = channel,
		"trackFocus" = !!indicator,
		"second" = !!second_voice,
		"limit" = MAX_MESSAGE_LEN - 1,
		"returnFocus" = client.prefs.hotkeys ? "map" : "input",
	))

/datum/tgui_say/proc/check_open(request_id, probed = FALSE)
	if(!client || request_id != serial || !window_open || acknowledged)
		return
	if(!probed && !retrying && window.is_ready() && !window.fatally_errored)
		window.send_message("probe", list("id" = serial))
		addtimer(CALLBACK(src, PROC_REF(check_open), serial, TRUE), 1 SECONDS)
		return
	if(retrying)
		dismiss()
		available = FALSE
		bind_hotkeys(client.prefs)
		to_chat(client, span_warning("The speech editor did not respond. Press the hotkey again for the normal prompt."))
		return
	retrying = TRUE
	initialize()
	addtimer(CALLBACK(src, PROC_REF(check_open), serial), 3 SECONDS)

/datum/tgui_say/proc/dismiss(close_all = FALSE)
	if(!client)
		return
	var/was_open = window_open
	finish()
	if(available)
		window.send_message("dismiss", list("closeAll" = close_all))
	winset(client, window.id, "is-visible=false")
	if(was_open)
		winset(client, client.prefs.hotkeys ? "map" : "input", "focus=true")

/datum/tgui_say/proc/on_message(type, list/payload, list/href_list)
	if(!client)
		return TRUE
	switch(type)
		if("ready")
			available = TRUE
			bind_hotkeys(client.prefs)
			if(window_open && !acknowledged)
				show_editor()
			else
				dismiss()
			return TRUE
		if("close", "suspend")
			dismiss()
			return TRUE
		if("opened", "cancel", "entry", "speech/focus")
			if(!window_open || !islist(payload) || payload["id"] != serial)
				return TRUE
			if(type == "speech/focus")
				if(indicator && !QDELETED(speaker) && client.mob == speaker && speaker.client == client && speaker.typing_indicator_current == indicator)
					speaker.set_typing_indicator_hidden(!payload["focused"])
			else if(type == "opened")
				acknowledged = TRUE
			else
				finish(type == "entry" ? payload["entry"] : null)
			return TRUE
	return FALSE
