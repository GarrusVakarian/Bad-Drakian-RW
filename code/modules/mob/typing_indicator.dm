#define LOOC_TYPING_COLOR "#6699cc"
#define EMOTE_TYPING_COLOR "#66cc66"

/// state = overlay/image/object/type/whatever add_overlay will accept
GLOBAL_LIST_EMPTY(typing_indicator_overlays)

/mob
	/// Temporary visual that represents this mob while its real sprite is hidden.
	var/atom/overhead_indicator_anchor
	/// Only shared anchors need to stack different speakers' Runechat lines.
	var/overhead_guest_count = 0
	/// Separate visuals survive cargo icon updates and simultaneous typing in shared containers.
	var/obj/effect/overlay/typing_indicator/container_indicator
	/// An unfocused speech draft keeps its existing typing session and timeout.
	var/typing_indicator_hidden = FALSE

/mob/proc/set_overhead_indicator_anchor(atom/new_anchor)
	var/atom/previous_anchor = overhead_indicator_anchor || src
	overhead_indicator_anchor = new_anchor
	var/atom/current_anchor = new_anchor || src
	if(previous_anchor == current_anchor)
		return
	if(previous_anchor != src && ismob(previous_anchor))
		var/mob/previous_host = previous_anchor
		previous_host.overhead_guest_count--
	if(current_anchor != src && ismob(current_anchor))
		var/mob/current_host = current_anchor
		current_host.overhead_guest_count++
	var/atom/draw_anchor = QDELETED(current_anchor) ? null : current_anchor
	for(var/datum/chatmessage/chat as anything in active_runechat_messages)
		chat.position_chat_image(draw_anchor)
	if(!typing_indicator_current || typing_indicator_hidden)
		return
	detach_typing_indicator(previous_anchor)
	if(draw_anchor)
		attach_typing_indicator(draw_anchor)

/proc/fit_typing_indicator(mutable_appearance/indicator, matrix/pose, check_only = FALSE)
	var/scale_x = 1
	var/scale_y = 1
	var/flags = NONE
	if(pose)
		var/width_squared = pose.a * pose.a + pose.d * pose.d
		var/height_squared = pose.b * pose.b + pose.e * pose.e
		if(round(min(width_squared, height_squared), 0.001) < 1)
			flags = KEEP_APART
			if(width_squared && height_squared)
				scale_x = 1 / sqrt(width_squared)
				scale_y = 1 / sqrt(height_squared)
			else
				flags |= RESET_TRANSFORM

	if(check_only)
		var/matrix/current = indicator.transform
		return (indicator.appearance_flags & (RESET_TRANSFORM | KEEP_APART)) != flags || abs(current.a - scale_x) > 0.001 || abs(current.e - scale_y) > 0.001

	indicator.transform = flags ? matrix().Scale(scale_x, scale_y) : null
	indicator.appearance_flags = (indicator.appearance_flags & ~(RESET_TRANSFORM | KEEP_APART)) | flags

/mob/proc/refresh_typing_indicator_scale()
	if(!typing_indicator_current || typing_indicator_hidden || overhead_indicator_anchor || !fit_typing_indicator(typing_indicator_current, transform, check_only = TRUE))
		return
	detach_typing_indicator(src)
	attach_typing_indicator(src)
	update_vision_cone()

/mob/proc/fit_typing_indicator_copy(image/body_image)
	if(!typing_indicator_current || overhead_indicator_anchor || !(typing_indicator_current in body_image.overlays))
		return
	var/mutable_appearance/indicator_copy = new(typing_indicator_current)
	indicator_copy.plane = typing_indicator_current.plane
	fit_typing_indicator(indicator_copy, body_image.transform)
	body_image.overlays -= typing_indicator_current
	body_image.overlays += indicator_copy

/mob/proc/attach_typing_indicator(atom/anchor)
	var/is_container = istype(anchor, /obj/structure/closet) || istype(anchor, /obj/structure/handcart) || (anchor != src && isliving(anchor))
	fit_typing_indicator(typing_indicator_current, is_container ? null : anchor.transform)

	if(is_container)
		var/atom/movable/container = anchor
		container_indicator = new(null)
		container_indicator.appearance = typing_indicator_current
		// Reserve the center for the carrier's own typing indicator.
		if(isliving(container))
			container_indicator.pixel_x += 12
		var/list/used_offsets = list()
		for(var/obj/effect/overlay/typing_indicator/other in container.vis_contents)
			used_offsets += other.pixel_x
		while(container_indicator.pixel_x in used_offsets)
			container_indicator.pixel_x += 12
		container.vis_contents += container_indicator
	else
		anchor.add_overlay(typing_indicator_current)
		if(anchor == src)
			refresh_linked_typing_copies()
	update_blind_typing_indicator(anchor)

/mob/proc/detach_typing_indicator(atom/anchor)
	anchor.remove_alt_appearance(container_indicator ? "blind_typing_[REF(src)]" : "blind_typing")
	if(container_indicator)
		var/atom/movable/container = anchor
		container.vis_contents -= container_indicator
		QDEL_NULL(container_indicator)
	else
		anchor.cut_overlay(typing_indicator_current)
		if(anchor == src)
			refresh_linked_typing_copies()

/mob/proc/refresh_linked_typing_copies()
	if(!pulledby && !isliving(buckled) && !has_buckled_mobs() && !length(grabbedby))
		return

	var/list/linked_viewers = list(pulledby, buckled) | buckled_mobs
	for(var/obj/item/grabbing/grab in grabbedby)
		if(grab.grabbee?.pulling == src)
			linked_viewers |= grab.grabbee

	for(var/mob/living/viewer in linked_viewers)
		for(var/image/body_image as anything in viewer.client?.hidden_images)
			if(body_image.loc == src)
				viewer.request_overlay_vision_update()
				break

/mob/proc/update_blind_typing_indicator(atom/anchor)
	// Client images can ignore their anchor's invisibility. Keep the ordinary overlay for hidden speakers.
	var/key_name = container_indicator ? "blind_typing_[REF(src)]" : "blind_typing"
	if(max(invisibility, anchor.invisibility) > SEE_INVISIBLE_LIVING)
		anchor.remove_alt_appearance(key_name)
		return
	var/image/blind_indicator = image(loc = anchor)
	blind_indicator.appearance = typing_indicator_current
	if(container_indicator)
		blind_indicator.pixel_x = container_indicator.pixel_x
	blind_indicator.plane = HUD_PLANE
	blind_indicator.appearance_flags |= KEEP_APART
	anchor.add_alt_appearance(/datum/atom_hud/alternate_appearance/basic/blind_typing, key_name, blind_indicator, NONE)

/// Keep the HUD copy in sync with invisibility changes during an active typing session.
/mob/proc/set_mob_invisibility(new_invisibility)
	var/was_hidden = invisibility > SEE_INVISIBLE_LIVING
	if(invisibility == new_invisibility)
		return
	invisibility = new_invisibility
	if(isturf(loc))
		SEND_SIGNAL(loc, COMSIG_TURF_MOB_VISIBILITY_CHANGED)
	if(typing_indicator_current && !typing_indicator_hidden && was_hidden != (invisibility > SEE_INVISIBLE_LIVING))
		update_blind_typing_indicator(QDELETED(overhead_indicator_anchor) ? src : overhead_indicator_anchor)

/// Fetches the typing indicator we'll use from GLOB.typing_indicator_overlays
/mob/proc/get_indicator_overlay(state)
	. = GLOB.typing_indicator_overlays[state]
	if(.)
		return
	// doesn't exist, make it and cache it
	if(ispath(state))
		. = GLOB.typing_indicator_overlays[state] = state
	// We only support paths for now because anything else isn't necessary yet.


/// Gets the state we will use for typing indicators. Defaults to src.typing_indicator_state
/mob/proc/get_typing_indicator_icon_state()
	return typing_indicator_state

/// Generates the mutable appearance for typing indicator. Should prevent stuck overlays.
/mob/proc/generate_typing_indicator()
	var/state = get_typing_indicator_icon_state()
	if(ispath(state))
		var/atom/thing = new state(null)
		var/mutable_appearance/generated = new(thing)
		generated.plane = FULLSCREEN_PLANE
		var/list/indicator_offset = get_mob_indicator_offset(src)
		generated.pixel_x += indicator_offset[1]
		generated.pixel_y += indicator_offset[2]
		qdel(thing)
		return generated
	else
		CRASH("Unsupported typing indicator state: [state]")

/// A native prompt can start before the editor reports losing focus.
/// Give it a separate appearance so late focus changes cannot hide its icon.
/mob/proc/has_editor_typing_indicator()
	return typing_indicator_hidden || (typing_indicator_current && client?.tgui_say?.indicator == typing_indicator_current)

/mob/proc/can_show_typing_indicator()
	return typing_indicator_enabled && (stat == CONSCIOUS || (stat == UNCONSCIOUS && IsSleeping()))

/**
 * Displays typing indicator.
 * @param timeout_override - Sets how long until this will disappear on its own without the user finishing their message or logging out. Defaults to src.typing_indicator_timeout
 * @param state_override - Sets the state that we will fetch. Defaults to src.get_typing_indicator_icon_state()
 * @param force - shows even if src.typing_indcator_enabled is FALSE.
 */
/mob/proc/display_typing_indicator(timeout_override = TYPING_INDICATOR_TIMEOUT, state_override = generate_typing_indicator(), force = FALSE)
	if(has_editor_typing_indicator())
		clear_typing_indicator("changed input")
	if(typing_indicator_current || (!force && !can_show_typing_indicator()))
		return
	typing_indicator_current = state_override
	// panel context only, like its stop below. On disk it would bury the combat an admin is grepping for
	log_message("started typing", LOG_ATTACK, log_globally = FALSE)
	attach_typing_indicator(QDELETED(overhead_indicator_anchor) ? src : overhead_indicator_anchor)
	update_vision_cone()
	typing_indicator_timerid = addtimer(CALLBACK(src, PROC_REF(clear_typing_indicator), "timed out"), timeout_override, TIMER_STOPPABLE)

/mob/proc/set_typing_indicator_hidden(hidden)
	if(!typing_indicator_current || typing_indicator_hidden == hidden)
		return
	if(!hidden && !can_show_typing_indicator())
		clear_typing_indicator("cannot resume typing")
		return
	typing_indicator_hidden = hidden
	if(hidden)
		detach_typing_indicator(overhead_indicator_anchor || src)
	else
		attach_typing_indicator(QDELETED(overhead_indicator_anchor) ? src : overhead_indicator_anchor)
	update_vision_cone()

/**
 * Removes typing indicator. reason, if given, is appended to the stopped typing log entry.
 */
/mob/proc/clear_typing_indicator(reason)
	if(typing_indicator_current)
		if(!typing_indicator_hidden)
			detach_typing_indicator(overhead_indicator_anchor || src)
		typing_indicator_hidden = FALSE
		log_message("stopped typing[reason ? " ([reason])" : ""]", LOG_ATTACK, log_globally = FALSE)
	update_vision_cone()
	typing_indicator_current = null
	if(typing_indicator_timerid)
		deltimer(typing_indicator_timerid)
		typing_indicator_timerid = null

/// Default typing indicator
/obj/effect/overlay/typing_indicator
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	icon = 'icons/mob/typing_indicator.dmi'
	icon_state = "default0"
	appearance_flags = RESET_COLOR | TILE_BOUND | PIXEL_SCALE
	layer = HUD_LAYER
	plane = FULLSCREEN_PLANE
	alpha = 175

/// Show the indicator above the fullscreen restriction for players whose vision is blocked.
/datum/atom_hud/alternate_appearance/basic/blind_typing/New(key, image/I, options = NONE)
	..()
	for(var/mob/viewer in GLOB.player_list)
		onNewMob(viewer)

/datum/atom_hud/alternate_appearance/basic/blind_typing/mobShouldSee(mob/viewer)
	var/mob/living/living_viewer = viewer
	if(!istype(living_viewer) || !living_viewer.client || living_viewer.stat == DEAD)
		return FALSE
	if(target && target.invisibility > living_viewer.see_invisible)
		return FALSE
	if(living_viewer.eyesclosed || living_viewer.stat == UNCONSCIOUS)
		return TRUE
	return ishuman(living_viewer) && !living_viewer.IsSleeping() && HAS_TRAIT_FROM(living_viewer, TRAIT_BLIND_NITE_VISION, "[/datum/charflaw/noeyeall]")

/datum/atom_hud/alternate_appearance/basic/blind_typing/onNewMob(mob/viewer)
	if(mobShouldSee(viewer))
		if(!hudusers[viewer])
			next_time_allowed[viewer] = 0
			add_hud_to(viewer)
		else
			add_to_single_hud(viewer, target)
	else if(hudusers[viewer])
		remove_hud_from(viewer)

/mob/proc/refresh_blind_typing_indicators()
	if(!client)
		return
	for(var/datum/atom_hud/alternate_appearance/basic/blind_typing/indicator in GLOB.active_alternate_appearances)
		indicator.onNewMob(src)

/// Reuse the current blue appearance instead of allocating one on each keystroke.
/mob/proc/display_looc_typing_indicator()
	if(typing_indicator_current?.color == LOOC_TYPING_COLOR && !has_editor_typing_indicator())
		return typing_indicator_current
	clear_typing_indicator("LOOC input")
	var/mutable_appearance/indicator = generate_typing_indicator()
	indicator.color = LOOC_TYPING_COLOR
	display_typing_indicator(state_override = indicator)
	return typing_indicator_current

/mob/proc/clear_looc_typing_indicator(reason)
	if(typing_indicator_current?.color == LOOC_TYPING_COLOR)
		clear_typing_indicator(reason)

/// Only replace the appearance when changing channels; keep the existing timeout otherwise.
/mob/proc/display_emote_typing_indicator()
	if(typing_indicator_current?.color == EMOTE_TYPING_COLOR && !has_editor_typing_indicator())
		return typing_indicator_current
	clear_typing_indicator("emote input")
	var/mutable_appearance/indicator = generate_typing_indicator()
	indicator.color = EMOTE_TYPING_COLOR
	display_typing_indicator(state_override = indicator)
	return typing_indicator_current

/mob/proc/clear_emote_typing_indicator(reason)
	if(typing_indicator_current?.color == EMOTE_TYPING_COLOR)
		clear_typing_indicator(reason)

#undef EMOTE_TYPING_COLOR
#undef LOOC_TYPING_COLOR
