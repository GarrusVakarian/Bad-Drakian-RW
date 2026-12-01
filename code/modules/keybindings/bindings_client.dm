// Clients aren't datums so we have to define these procs indpendently.
// These verbs are called for all key press and release events
/client/verb/keyDown(_key as text)
	set instant = TRUE
	set hidden = TRUE

	client_keysend_amount += 1

	var/cache = client_keysend_amount

	if(keysend_tripped && next_keysend_trip_reset <= world.time)
		keysend_tripped = FALSE

	if(next_keysend_reset <= world.time)
		client_keysend_amount = 0
		next_keysend_reset = world.time + (1 SECONDS)

	//The "tripped" system is to confirm that flooding is still happening after one spike
	//not entirely sure how byond commands interact in relation to lag
	//don't want to kick people if a lag spike results in a huge flood of commands being sent
	if(cache >= MAX_KEYPRESS_AUTOKICK)
		if(!keysend_tripped)
			keysend_tripped = TRUE
			next_keysend_trip_reset = world.time + (2 SECONDS)
		else
			log_admin("Client [ckey] was just autokicked for flooding keysends; likely abuse but potentially lagspike.")
			message_admins("Client [ckey] was just autokicked for flooding keysends; likely abuse but potentially lagspike.")
			qdel(src)
			return

	///Check if the key is short enough to even be a real key
	if(LAZYLEN(_key) > MAX_KEYPRESS_COMMANDLENGTH)
		to_chat(src, span_danger("Invalid KeyDown detected! You have been disconnected from the server automatically."))
		log_admin("Client [ckey] just attempted to send an invalid keypress. Keymessage was over [MAX_KEYPRESS_COMMANDLENGTH] characters, autokicking due to likely abuse.")
		message_admins("Client [ckey] just attempted to send an invalid keypress. Keymessage was over [MAX_KEYPRESS_COMMANDLENGTH] characters, autokicking due to likely abuse.")
		qdel(src)
		return

	//Focus Chat failsafe. Overrides movement checks to prevent WASD.
	if(!prefs.hotkeys && length(_key) == 1 && _key != "Alt" && _key != "Ctrl" && _key != "Shift")
		winset(src, null, "input.focus=true ; input.text=[url_encode(_key)]")
		return

	if(length(keys_held) > MAX_HELD_KEYS)
		keys_held.Cut(1,2)
		release_inactive_keybindings()

	keys_held[_key] = TRUE
	var/full_key = get_held_key_chord(_key)
	var/list/bindings = prefs.key_bindings[full_key]
	var/posing = mob?.shifting
	// Rotation takes precedence only while posing. A second Pixel Shift chord can still engage.
	if(posing && !("pixel_shift" in bindings) && !isnull(pixel_rotation_key_direction(_key)))
		if(!movement_blocked)
			process_pixel_shift_input()
		return

	// Client-level keybindings are ones anyone should be able to do at any time
	// Things like taking screenshots, hitting tab, and adminhelps.
	var/movement = movement_keys[_key]
	if(movement)
		calculate_move_dir()
		if((posing || !movement_locked) && !(next_move_dir_sub & movement))
			next_move_dir_add |= movement
		else if(movement_locked && mob)
			SEND_SIGNAL(mob, COMSIG_MOB_MOVEMENT_LOCKED_KEY_PRESSED, camera_relative_dir(movement))

	var/list/chord_keys
	var/keycount = 0
	for(var/kb_name in bindings)
		if(kb_name == KEYBIND_PIXEL_ROTATE_LEFT || kb_name == KEYBIND_PIXEL_ROTATE_RIGHT)
			continue
		keycount++
		var/datum/keybinding/kb = GLOB.keybindings_by_name[kb_name]
		if(kb)
			if(kb.hold_binding)
				if(!chord_keys)
					chord_keys = list(_key)
					if(keys_held["Alt"])
						chord_keys |= "Alt"
					if(keys_held["Ctrl"])
						chord_keys |= "Ctrl"
					if(keys_held["Shift"])
						chord_keys |= "Shift"
				var/list/chords = held_keybindings[kb_name]
				if(!chords)
					chords = list()
					held_keybindings[kb_name] = chords
				chords[full_key] = chord_keys
			if(kb.down(src) && keycount >= MAX_COMMANDS_PER_KEY)
				break

	holder?.key_down(_key, src)
	mob?.focus?.key_down(_key, src)
	mob?.update_mouse_pointer()

/client/verb/keyUp(_key as text)
	set instant = TRUE
	set hidden = TRUE

	client_keysend_amount += 1

	var/cache = client_keysend_amount

	if(keysend_tripped && next_keysend_trip_reset <= world.time)
		keysend_tripped = FALSE

	if(next_keysend_reset <= world.time)
		client_keysend_amount = 0
		next_keysend_reset = world.time + (1 SECONDS)
	
	//The "tripped" system is to confirm that flooding is still happening after one spike
	//not entirely sure how byond commands interact in relation to lag
	//don't want to kick people if a lag spike results in a huge flood of commands being sent
	if(cache >= MAX_KEYPRESS_AUTOKICK)
		if(!keysend_tripped)
			keysend_tripped = TRUE
			next_keysend_trip_reset = world.time + (2 SECONDS)
		else
			log_admin("Client [ckey] was just autokicked for flooding keyUps; likely abuse but potentially lagspike.")
			message_admins("Client [ckey] was just autokicked for flooding keyUp; likely abuse but potentially lagspike.")
			qdel(src)
			return

	///Check if the key is short enough to even be a real key
	if(LAZYLEN(_key) > MAX_KEYPRESS_COMMANDLENGTH)
		to_chat(src, "<span class='userdanger'>Invalid KeyUp detected! You have been disconnected from the server automatically.</span>")
		log_admin("Client [ckey] just attempted to send an invalid keyUp - [_key]. Keymessage was over [MAX_KEYPRESS_COMMANDLENGTH] characters, autokicking due to likely abuse.")
		message_admins("Client [ckey] just attempted to send an invalid keyUp - [_key]. Keymessage was over [MAX_KEYPRESS_COMMANDLENGTH] characters, autokicking due to likely abuse.")
		qdel(src)
		return

	var/was_pose_key = mob?.shifting && !isnull(pixel_rotation_key_direction(_key))
	keys_held -= _key
	release_inactive_keybindings()

	var/movement = movement_keys[_key]
	if(movement)
		calculate_move_dir()
		if((mob?.shifting || !movement_locked) && !(next_move_dir_add & movement) && !was_pose_key)
			next_move_dir_sub |= movement

	// Preserve the bare-key release path for bindings that don't track an active chord.
	for (var/kb_name in prefs.key_bindings[_key])
		var/datum/keybinding/kb = GLOB.keybindings_by_name[kb_name]
		if(kb && !kb.hold_binding)
			if(kb.up(src))
				break
	holder?.key_up(_key, src)
	mob?.focus?.key_up(_key, src)
	mob?.update_mouse_pointer()

/client/proc/get_held_key_chord(key, list/ignored_modifiers)
	var/alt = keys_held["Alt"] && !("Alt" in ignored_modifiers) ? "Alt" : ""
	var/ctrl = keys_held["Ctrl"] && !("Ctrl" in ignored_modifiers) ? "Ctrl" : ""
	var/shift = keys_held["Shift"] && !("Shift" in ignored_modifiers) ? "Shift" : ""
	switch(key)
		if("Alt", "Ctrl", "Shift")
			return "[alt][ctrl][shift]"
	return "[alt][ctrl][shift][key]"

/// End a hold action when none of the chords that started it are still held.
/client/proc/release_inactive_keybindings()
	if(!length(held_keybindings))
		return
	for(var/kb_name in held_keybindings.Copy())
		var/list/chords = held_keybindings[kb_name]
		for(var/chord in chords.Copy())
			var/list/chord_keys = chords[chord]
			if(length(chord_keys - keys_held))
				chords -= chord
		if(!length(chords))
			held_keybindings -= kb_name
			var/datum/keybinding/kb = GLOB.keybindings_by_name[kb_name]
			kb?.up(src)

/client/verb/activeInput()
	set hidden = 1
	if(isliving(mob))
		var/mob/living/L = mob
		if(L.stat)
			return
		mob.display_typing_indicator()

/client/verb/disableInput()
	set hidden = 1
