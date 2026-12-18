/**
 * Creates a TGUI input list window and returns the user's response.
 *
 * This proc should be used to create alerts that the caller will wait for a response from.
 * Arguments:
 * * user - The user to show the input box to.
 * * message - The content of the input box, shown in the body of the TGUI window.
 * * title - The title of the input box, shown on the top of the TGUI window.
 * * items - The options that can be chosen by the user, each string is assigned a button on the UI.
 * * default - If an option is already preselected on the UI. Current values, etc.
 * * timeout - The timeout of the input box, after which the menu will close and qdel itself. Set to zero for no timeout.
 * * option_details - Optional label/description/cost records keyed by original option name; enables the expanded layout.
 * * large_window - Expands the window while retaining the ordinary list layout.
 * * window_width - Optional starting width in pixels.
 * * window_height - Optional starting height in pixels.
 * * option_groups - Optional section title and description keyed by option name. Provide each section's options consecutively.
 * * description - Optional help text displayed below the message heading.
 */
/proc/tgui_input_list(mob/user, message, title = "Select", list/items, default, timeout = 0, strict_modern = FALSE, ui_state = GLOB.tgui_always_state, enable_combat_music_preview = FALSE, list/option_details = null, large_window = FALSE, window_width, window_height, list/option_groups, description)
	if (!user)
		user = usr
	if(!length(items))
		return null
	if (!istype(user))
		if (istype(user, /client))
			var/client/client = user
			user = client.mob
		else
			return null

	if(isnull(user.client))
		return null

	/// Client does NOT have tgui_input on: Returns regular input
	if(!user.client.prefs.tgui_pref && !strict_modern)
		return input(user, description ? "[message]\n\n[description]" : message, title, default) as null|anything in items
	var/datum/tgui_list_input/input = new(user, message, title, items, default, timeout, ui_state, enable_combat_music_preview, option_details, large_window, window_width, window_height, option_groups, description)
	if(input.invalid)
		qdel(input)
		return
	input.ui_interact(user)
	input.wait()
	if (input)
		. = input.choice
		qdel(input)

/**
 * # tgui_list_input
 *
 * Datum used for instantiating and using a TGUI-controlled list input that prompts the user with
 * a message and shows a list of selectable options
 */
/datum/tgui_list_input
	/// The title of the TGUI window
	var/title
	/// The textual body of the TGUI window
	var/message
	/// Optional help text shown below the message.
	var/description
	/// The list of items (responses) provided on the TGUI window
	var/list/items
	/// Buttons (strings specifically) mapped to the actual value (e.g. a mob or a verb)
	var/list/items_map
	/// Optional display-only metadata, keyed by the same sanitized names as items.
	var/list/option_details
	/// Section headings for grouped options, keyed by sanitized option name.
	var/list/option_groups
	/// Expands the window without requiring description metadata (e.g. statpacks).
	var/large_window = FALSE
	/// Optional starting width in pixels.
	var/window_width
	/// Optional starting height in pixels.
	var/window_height
	/// The button that the user has pressed, null if no selection has been made
	var/choice
	/// The default button to be selected
	var/default
	/// The time at which the tgui_list_input was created, for displaying timeout progress.
	var/start_time
	/// The lifespan of the tgui_list_input, after which the window will close and delete itself.
	var/timeout
	/// Boolean field describing if the tgui_list_input was closed by the user.
	var/closed
	/// The TGUI UI state that will be returned in ui_state(). Default: always_state
	var/datum/ui_state/state
	/// Whether the tgui list input is invalid or not (i.e. due to all list entries being null)
	var/invalid = FALSE
	/// Enables an extra preview control button for combat music lists.
	var/enable_combat_music_preview = FALSE
	/// Current preview state for the list button label.
	var/previewing = FALSE
	/// The currently previewed key from items_map.
	var/current_preview_entry
	/// Owning client for preview actions.
	var/client/preview_owner

/datum/tgui_list_input/New(mob/user, message, title, list/items, default, timeout, ui_state, enable_preview, list/option_details, large_window = FALSE, window_width, window_height, list/option_groups, description)
	src.title = title
	src.message = message
	src.description = description
	src.items = list()
	src.items_map = list()
	src.option_details = list()
	src.large_window = !!large_window
	src.window_width = window_width
	src.window_height = window_height
	src.default = default
	src.state = ui_state
	src.enable_combat_music_preview = !!enable_preview
	if(src.enable_combat_music_preview)
		src.preview_owner = user?.client
	var/list/repeat_items = list()
	// Gets rid of illegal characters
	var/static/regex/whitelistedWords = regex(@{"([^\u0020-\u8000]+)"})
	for(var/i in items)
		if(!i)
			continue
		var/string_key = whitelistedWords.Replace("[i]", "")
		//avoids duplicated keys E.g: when areas have the same name
		string_key = avoid_assoc_duplicate_keys(string_key, repeat_items)
		src.items += string_key
		src.items_map[string_key] = i
		if(islist(option_details?[i]))
			src.option_details[string_key] = option_details[i]
		if(islist(option_groups?[i]))
			LAZYSET(src.option_groups, string_key, option_groups[i])

	if(length(src.items) == 0)
		invalid = TRUE
	if (timeout)
		src.timeout = timeout
		start_time = world.time
		QDEL_IN(src, timeout)

/datum/tgui_list_input/Destroy(force)
	SStgui.close_uis(src)
	state = null
	items?.Cut()
	items_map?.Cut()
	option_details?.Cut()
	return ..()

/**
 * Waits for a user's response to the tgui_list_input's prompt before returning. Returns early if
 * the window was closed by the user.
 */
/datum/tgui_list_input/proc/wait()
	while (!choice && !closed)
		stoplag(1)

/datum/tgui_list_input/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "ListInputModal")
		if(!ui.open())
			qdel(ui)
			ui_close(user)

/datum/tgui_list_input/ui_close(mob/user)
	. = ..()
	stop_preview()
	closed = TRUE

/datum/tgui_list_input/ui_state(mob/user)
	return state

/datum/tgui_list_input/ui_static_data(mob/user)
	var/list/data = list()
	data["init_value"] = default || items[1]
	data["items"] = items
	data["option_details"] = option_details
	if(length(option_groups))
		data["option_groups"] = option_groups
	data["large_window"] = large_window
	data["window_width"] = window_width
	data["window_height"] = window_height
	data["large_buttons"] = FALSE // user.read_preference(/datum/preference/toggle/tgui_large_buttons)
	data["message"] = message
	if(description)
		data["description"] = description
	data["swapped_buttons"] = FALSE // !user.read_preference(/datum/preference/toggle/tgui_swapped_buttons)
	data["title"] = title
	data["enable_preview"] = enable_combat_music_preview
	return data

/datum/tgui_list_input/ui_data(mob/user)
	var/list/data = list()
	if(timeout)
		data["timeout"] = clamp((timeout - (world.time - start_time) - 1 SECONDS) / (timeout - 1 SECONDS), 0, 1)
	data["previewing"] = previewing
	return data

/datum/tgui_list_input/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if (.)
		return
	switch(action)
		if("submit")
			if (!(params["entry"] in items))
				return
			return submit_choice(items_map[params["entry"]], ui)
		if("cancel")
			stop_preview()
			closed = TRUE
			SStgui.close_uis(src)
			return TRUE
		if("preview_toggle")
			if(!enable_combat_music_preview || !(params["entry"] in items))
				return TRUE
			if(previewing)
				stop_preview()
				SStgui.update_uis(src)
				return TRUE

			var/entry_key = items_map[params["entry"]]
			if(preview_owner?.start_combat_music_preview(entry_key))
				previewing = TRUE
				current_preview_entry = entry_key
			SStgui.update_uis(src)
			return TRUE

/datum/tgui_list_input/proc/set_choice(choice)
	src.choice = choice

/datum/tgui_list_input/proc/submit_choice(entry, datum/tgui/ui)
	stop_preview()
	set_choice(entry)
	closed = TRUE
	SStgui.close_uis(src)
	return TRUE

/datum/tgui_list_input/proc/stop_preview()
	if(!previewing)
		return
	preview_owner?.stop_combat_music_preview()
	previewing = FALSE
	current_preview_entry = null

/client/var/datum/tgui_list_input/stash/active_stash_picker

/datum/tgui_list_input/stash
	var/datum/mind/stash_mind
	var/client/stash_viewer
	var/atom/host_object
	var/list/offered_items
	var/busy = FALSE

/datum/tgui_list_input/stash/Destroy()
	if(stash_viewer?.active_stash_picker == src)
		stash_viewer.active_stash_picker = null
	return ..()

/datum/tgui_list_input/stash/ui_close(mob/user)
	. = ..()
	// Allow TGUI to finish removing the window before deleting its source.
	if(!QDELETED(src))
		QDEL_IN(src, world.tick_lag)

/datum/tgui_list_input/stash/ui_static_data(mob/user)
	. = ..()
	.["stash_picker"] = TRUE
	.["can_equip_stash"] = ishuman(user)

/datum/tgui_list_input/stash/ui_data(mob/user)
	. = ..()
	var/list/remaining = list()
	if(!QDELETED(stash_mind))
		for(var/label in items)
			var/entry = items_map[label]
			if(stash_mind.special_items[entry] == offered_items[entry])
				remaining += label
	.["stash_items"] = remaining
	.["stash_busy"] = busy

/datum/tgui_list_input/stash/proc/can_claim(mob/living/user)
	return !closed && !QDELETED(src) && !QDELETED(stash_mind) && stash_mind.can_retrieve_special_items(user, host_object, stash_viewer)

/datum/tgui_list_input/stash/submit_choice(entry, datum/tgui/ui)
	if(!busy && can_claim(ui.user))
		busy = TRUE
		stash_mind.retrieve_special_item(ui.user, entry, offered_items[entry])
		busy = FALSE
	return TRUE

/datum/tgui_list_input/stash/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(closed)
		return TRUE
	. = ..()
	if(. || busy)
		return
	var/mob/living/user = ui.user
	if(!can_claim(user))
		return
	switch(action)
		if("take_all")
			busy = TRUE
			for(var/entry in offered_items)
				if(!can_claim(user))
					break
				stash_mind.retrieve_special_item(user, entry, offered_items[entry])
			busy = FALSE
			return TRUE
		if("equip_or_store_all")
			if(!ishuman(user))
				return
			busy = TRUE
			INVOKE_ASYNC(src, PROC_REF(equip_or_store_all), user)
			return TRUE

/datum/tgui_list_input/stash/proc/can_place_item(mob/living/carbon/human/user, obj/item/item, atom/origin, obj/item/storage_host, storage_slot)
	if(!can_claim(user) || QDELETED(item) || item.loc != origin || !user.Adjacent(item))
		return FALSE
	if(!storage_host)
		return TRUE
	if(QDELETED(storage_host) || !user.canUseStorage())
		return FALSE
	var/obj/item/equipped_host = storage_slot ? user.get_item_by_slot(storage_slot) : user.skin_armor
	return equipped_host == storage_host

/datum/tgui_list_input/stash/proc/equip_or_store_all(mob/living/carbon/human/user)
	distribute_stash_gear(user)
	if(!QDELETED(src))
		busy = FALSE
		SStgui.update_uis(src)

/datum/tgui_list_input/stash/proc/distribute_stash_gear(mob/living/carbon/human/user)
	var/list/ground_items = list()
	var/list/deferred_hip_slots = list()
	var/static/list/hip_slots = list(SLOT_BELT_L, SLOT_BELT_R)
	for(var/entry in offered_items)
		if(!can_claim(user))
			return
		var/obj/item/item = stash_mind.retrieve_special_item(user, entry, offered_items[entry], put_in_hands = FALSE)
		if(QDELETED(item))
			continue
		var/atom/origin = item.loc
		var/datum/callback/still_available = CALLBACK(src, PROC_REF(can_place_item), user, item, origin)
		if(!still_available.Invoke())
			continue
		var/list/slots = list()
		for(var/priority_slot in user.equipment_slot_priority(item))
			if(priority_slot == SLOT_MOUTH || priority_slot == SLOT_L_STORE || priority_slot == SLOT_R_STORE)
				continue
			// Expand the shared back slot into the real slots, even for custom priority lists.
			if(priority_slot == SLOT_BACK)
				slots |= list(SLOT_BACK_L, SLOT_BACK_R)
			else
				slots |= priority_slot
		// A later stash entry may provide the belt these hip slots need.
		var/list/retry_slots
		if(!user.belt && (item.slot_flags & ITEM_SLOT_HIP))
			retry_slots = slots & hip_slots
		var/equip_result = try_stash_equip(user, item, slots, still_available)
		if(!isnull(equip_result) && !equip_result)
			return
		if(!QDELETED(item) && item.loc == origin)
			ground_items[item] = origin
			if(length(retry_slots))
				deferred_hip_slots[item] = retry_slots

	if(user.belt)
		for(var/obj/item/item as anything in deferred_hip_slots)
			if(!can_claim(user))
				return
			var/atom/origin = ground_items[item]
			var/datum/callback/still_available = CALLBACK(src, PROC_REF(can_place_item), user, item, origin)
			if(!still_available.Invoke())
				continue
			var/equip_result = try_stash_equip(user, item, deferred_hip_slots[item], still_available)
			if(!isnull(equip_result) && !equip_result)
				return

	var/static/list/cosmetic_slots = list(SLOT_HEAD, SLOT_ARMOR, SLOT_SHIRT)
	var/static/list/storage_slots = list(SLOT_BACK, SLOT_BACK_L, SLOT_BACK_R, SLOT_BELT, SLOT_BELT_L, SLOT_BELT_R, SLOT_CLOAK)
	for(var/obj/item/item as anything in ground_items)
		if(!can_claim(user))
			return
		var/atom/origin = ground_items[item]
		if(!can_place_item(user, item, origin))
			continue
		var/cosmetic_result = try_stash_storage(user, item, origin, cosmetic_slots, cosmetic = TRUE)
		if(!isnull(cosmetic_result) && !cosmetic_result)
			return
		if(cosmetic_result)
			continue
		var/obj/item/scales = user.skin_armor
		var/datum/component/storage/talons = scales?.GetComponent(/datum/component/storage/concrete/roguetown/talon_decoration)
		var/talon_result = try_stash_container(user, item, origin, scales, null, talons)
		if(!isnull(talon_result) && !talon_result)
			return
		if(talon_result)
			continue
		if(can_place_item(user, item, origin))
			var/storage_result = try_stash_storage(user, item, origin, storage_slots)
			if(!isnull(storage_result) && !storage_result)
				return

/// TRUE after equipping, FALSE if interrupted, or null if no slot accepted the item.
/datum/tgui_list_input/stash/proc/try_stash_equip(mob/living/carbon/human/user, obj/item/item, list/slots, datum/callback/still_available)
	for(var/slot in slots)
		if(user.get_item_by_slot(slot) || !user.dna?.species?.can_equip(item, slot, TRUE, user, TRUE) || !item.mob_can_equip(user, null, slot, TRUE, TRUE))
			continue
		if(!user.dna.species.can_equip(item, slot, TRUE, user, FALSE, still_available) || !still_available.Invoke())
			return FALSE
		if(!user.belt && (slot == SLOT_BELT_L || slot == SLOT_BELT_R))
			continue
		if(!user.get_item_by_slot(slot) && user.equip_to_slot_if_possible(item, slot, disable_warning = TRUE, bypass_equip_delay_self = TRUE))
			return TRUE
	return null

/datum/tgui_list_input/stash/proc/try_stash_storage(mob/living/carbon/human/user, obj/item/item, atom/origin, list/slots, cosmetic = FALSE)
	if(!user.canUseStorage())
		return null
	for(var/slot in slots)
		var/obj/item/host = user.get_item_by_slot(slot)
		if(QDELETED(host))
			continue
		var/datum/component/storage/storage
		if(cosmetic)
			storage = host.GetComponent(/datum/component/storage/concrete/roguetown/hat)
			if(!storage)
				storage = host.GetComponent(/datum/component/storage/concrete/roguetown/armor)
		else
			storage = host.GetComponent(/datum/component/storage)
		var/result = try_stash_container(user, item, origin, host, slot, storage)
		if(!isnull(result))
			return result
	return null

/datum/tgui_list_input/stash/proc/try_stash_container(mob/living/carbon/human/user, obj/item/item, atom/origin, obj/item/host, slot, datum/component/storage/storage)
	if(QDELETED(storage))
		return null
	var/datum/callback/still_available = CALLBACK(src, PROC_REF(can_place_item), user, item, origin, host, slot)
	if(!still_available.Invoke())
		return FALSE
	if(!storage.can_be_inserted(item, TRUE, user, TRUE))
		return null
	// Tetris storage's insertion signal is immediate. Match its interactive storage delay before inserting.
	if(item.inv_storage_delay && !move_after(user, item.inv_storage_delay, target = item, extra_checks = still_available))
		return FALSE
	if(QDELETED(storage) || !still_available.Invoke())
		return FALSE
	if(SEND_SIGNAL(host, COMSIG_TRY_STORAGE_INSERT, item, user, TRUE, FALSE, TRUE))
		// A stash item goes straight from the turf into storage without being held.
		if(!QDELETED(item) && !isturf(item.loc))
			item.update_transform()
		return TRUE
	if(QDELETED(item))
		return FALSE
	// A failed insertion can hand the item back to the user. Leave overflow on the floor.
	if(user.get_held_index_of_item(item))
		user.dropItemToGround(item)
	// The item is still available, but this container may have filled up during the delay. Try the next one.
	return null
