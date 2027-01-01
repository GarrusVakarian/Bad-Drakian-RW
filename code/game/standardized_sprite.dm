// Adapted from Ochre Valley's owner-only Standardize sprite verb (AGPL-3.0).
/mob/living/carbon/human
	/// Belongs to the current body, independent of saved slots and other forms.
	var/tmp/small_frame_applied = FALSE
	var/tmp/datum/atom_hud/alternate_appearance/basic/standardized_sprite/standardized_sprite

/client/proc/standardizes_own_sprite()
	var/round_override = player_details?.standardize_own_sprite_override
	return isnull(round_override) ? !!prefs?.standardize_own_sprite : round_override

/mob/living/carbon/human/verb/toggle_round_sprite_standardization()
	set name = "Toggle Own Sprite Size"
	set category = "IC"
	set desc = "Toggle sprite standardization for this round."
	if(!client?.player_details)
		return
	var/enabled = !client.standardizes_own_sprite()
	client.player_details.standardize_own_sprite_override = enabled
	sync_standardized_sprite()
	if(enabled && standardized_sprite?.skipping_small_body)
		return
	var/message = enabled ? "My sprite is standardized for this round." : "My sprite uses its normal size for this round."
	to_chat(src, span_notice(message))

/mob/living/carbon/human/proc/sync_standardized_sprite()
	if(!client?.standardizes_own_sprite())
		QDEL_NULL(standardized_sprite)
		return
	if(!standardized_sprite)
		var/image/owner_image = image(loc = src)
		owner_image.alpha = 0
		owner_image.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
		add_alt_appearance(/datum/atom_hud/alternate_appearance/basic/standardized_sprite, "standardized_own_sprite", owner_image, AA_TARGET_SEE_APPEARANCE | AA_MATCH_TARGET_OVERLAYS)

/mob/living/carbon/human/update_sneak_invis(reset = FALSE)
	if(!standardized_sprite && !temporary_plump_sources)
		return ..()
	var/was_faded = sneak_faded
	var/previous_invisibility = invisibility
	. = ..()
	if(reset || sneak_faded != was_faded || invisibility != previous_invisibility)
		standardized_sprite?.queue_refresh()
	if(temporary_plump_sources && invisibility != previous_invisibility)
		refresh_temporary_plump()

/mob/living/carbon/human/set_invisibility_expiry(expiry)
	if(!standardized_sprite && !temporary_plump_sources)
		return ..()
	var/was_invisible = mob_timers[MT_INVISIBILITY] > world.time
	. = ..()
	if(was_invisible != (expiry > world.time))
		standardized_sprite?.queue_refresh()
		if(temporary_plump_sources)
			refresh_temporary_plump()

/mob/living/carbon/human/refresh_partner_dance_rendering()
	if(temporary_plump_sources)
		refresh_temporary_plump()
	standardized_sprite?.refresh()
	return ..()

/mob/living/carbon/human/on_pixel_pose_changed()
	standardized_sprite?.queue_refresh()

/// Oversized icons draw from the tile corner and scale around their own centre.
/proc/standardized_sprite_offset(pixel_offset, frame_size, tile_size, scale, anchor_at_edge = FALSE)
	var/centre = (frame_size - tile_size) / 2
	if(anchor_at_edge)
		centre += tile_size / 2
	return round(pixel_offset * scale - centre * (1 - scale), 1)

/// Dream Seeker positions the scaled canvas before accounting for the artwork's padding.
/proc/standardized_beast_sprite_anchor(gnoll, lying, facing)
	if(gnoll)
		if(lying)
			return list(0, 7)
		switch(facing)
			if(EAST)
				return list(2, -4)
			if(WEST)
				return list(-1, -4)
		return list(0, -3)

	// Werewolves use a rotated standing sprite when prone. Both turn angles are used in play.
	if(lying)
		if(lying == 270)
			return list(-8, facing == WEST ? -4 : 0)
		switch(facing)
			if(EAST)
				return list(-8, -4)
			if(WEST)
				return list(-8, 0)
		return list(-8, -3)
	return list(facing == WEST ? -10 : -6, -8)

/datum/atom_hud/alternate_appearance/basic/standardized_sprite
	var/refresh_pending = TRUE
	var/cone_suppressed = FALSE
	var/skipping_small_body = FALSE

/datum/atom_hud/alternate_appearance/basic/standardized_sprite/New(key, image/I, options)
	..()
	var/mob/living/carbon/human/body = target
	body.standardized_sprite = src
	RegisterSignal(target, list(COMSIG_ATOM_DIR_CHANGE, COMSIG_SPECIES_GAIN, COMSIG_SPECIES_LOSS), PROC_REF(queue_refresh))
	RegisterSignal(target, COMSIG_MOB_LOGOUT, PROC_REF(on_target_logout))
	refresh()

/datum/atom_hud/alternate_appearance/basic/standardized_sprite/Destroy()
	var/mob/living/carbon/human/body = target
	if(body)
		UnregisterSignal(body, list(COMSIG_ATOM_DIR_CHANGE, COMSIG_SPECIES_GAIN, COMSIG_SPECIES_LOSS, COMSIG_MOB_LOGOUT))
		if(body.standardized_sprite == src)
			body.standardized_sprite = null
			if(body.client?.mob == body && (theImage.override || cone_suppressed))
				body.update_vision_cone()
	return ..()

/datum/atom_hud/alternate_appearance/basic/standardized_sprite/proc/on_target_logout()
	SIGNAL_HANDLER
	qdel(src)

/datum/atom_hud/alternate_appearance/basic/standardized_sprite/copy_overlays(atom/other, cut_old)
	queue_refresh()

/datum/atom_hud/alternate_appearance/basic/standardized_sprite/proc/queue_refresh()
	SIGNAL_HANDLER
	if(refresh_pending)
		return
	refresh_pending = TRUE
	addtimer(CALLBACK(src, PROC_REF(refresh)), 0)

/datum/atom_hud/alternate_appearance/basic/standardized_sprite/proc/refresh()
	refresh_pending = FALSE
	var/mob/living/carbon/human/body = target
	if(QDELETED(body) || !body.client?.standardizes_own_sprite())
		return

	var/was_suppressed = cone_suppressed
	cone_suppressed = !!body.active_partner_dance || body.invisibility || body.mob_timers[MT_INVISIBILITY] > world.time
	var/matrix/pose = matrix(body.transform)
	// Use the unrotated body scale, before adding canvas padding or a taur lower body.
	// Allow for floating point error when a normal-size character turns.
	var/scale_x = sqrt(pose.a * pose.a + pose.d * pose.d)
	var/scale_y = sqrt(pose.b * pose.b + pose.e * pose.e)
	var/too_small = body.small_frame_applied || max(scale_x, scale_y) < 0.99999
	if(too_small && !skipping_small_body)
		if(body.small_frame_applied)
			to_chat(body, span_notice("Sprite standardization is enabled, but it skips characters with Small Frame."))
		else
			to_chat(body, span_notice("Sprite standardization is enabled, but it skips characters below 100% size."))
	skipping_small_body = too_small
	if(body.icon && !cone_suppressed && !too_small)
		var/list/frame = get_icon_dimensions(body.icon)
		var/width = frame["width"]
		var/height = frame["height"]
		var/obj/item/bodypart/taur/taur = body.bodyparts_by_zone[BODY_ZONE_TAUR]
		if(istype(taur) && taur.icon)
			var/list/taur_frame = get_icon_dimensions(taur.icon)
			// Measure the lower body's offset canvas, but keep the base sprite as the placement anchor.
			width = max(width, taur.offset_x + taur_frame["width"]) - min(0, taur.offset_x)
			height = max(height, taur_frame["height"])
		var/span = max(width * scale_x, height * scale_y)
		var/shrink = span > world.icon_size ? world.icon_size / span : 1
		var/is_gnoll = istype(body.dna?.species, /datum/species/gnoll)
		if(is_gnoll && !body.lying)
			// The 48-pixel canvas has 44 pixels of standing artwork.
			shrink = min(1, shrink * (48 / 44))
		if(shrink < 0.999)
			theImage.appearance = body.appearance
			body.add_temporary_plump_to_copy(theImage, body)
			theImage.loc = body
			theImage.dir = body.dir
			theImage.override = TRUE
			theImage.mouse_opacity = body.mouse_opacity ? MOUSE_OPACITY_ICON : MOUSE_OPACITY_TRANSPARENT
			var/use_beast_anchor = is_gnoll || istype(body.dna?.species, /datum/species/werewolf)
			if(use_beast_anchor)
				// The measured anchor replaces the growth offset, which can rotate sideways when prone.
				// Keep the player's centering preference and the pose's rotation. Pixel shifts are applied below.
				pose.c = body.dna.current_body_center_offset
				pose.f = body.dna.current_body_center_offset_y
			pose.Scale(shrink, shrink)
			theImage.transform = pose
			body.fit_typing_indicator_copy(theImage)
			if(use_beast_anchor || istype(body.dna?.species, /datum/species/dragon))
				// Keep cosmetic adjustments relative to the standard placement of the scaled sprite.
				var/list/shoulder_pose = body.mob_offsets["shoulder_pose"]
				var/custom_x = body.pixel_x - body.get_standard_pixel_x_offset(body.lying) + (shoulder_pose ? shoulder_pose["x"] : 0)
				var/custom_y = body.pixel_y - body.get_standard_pixel_y_offset(body.lying) + (shoulder_pose ? shoulder_pose["y"] : 0)
				if(istype(body.dna?.species, /datum/species/dragon))
					// Dream Seeker already anchors the scaled canvas. Compensate for the artwork's vertical padding.
					theImage.pixel_x = round(custom_x * shrink, 1)
					theImage.pixel_y = (body.lying ? -5 : -11) + round(custom_y * shrink, 1)
				else
					var/list/anchor = standardized_beast_sprite_anchor(is_gnoll, body.lying, body.dir)
					theImage.pixel_x = anchor[1] + round(custom_x * shrink, 1)
					theImage.pixel_y = anchor[2] + round(custom_y * shrink, 1)
			else
				theImage.pixel_x = standardized_sprite_offset(body.pixel_x, frame["width"], world.icon_size, shrink)
				theImage.pixel_y = standardized_sprite_offset(body.pixel_y, frame["height"], world.icon_size, shrink, !body.lying)
			body.update_vision_cone()
			return

	// Let the real appearance handle unscaled bodies and visibility transitions.
	var/had_override = theImage.override
	theImage.alpha = 0
	theImage.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	if(had_override)
		theImage.override = FALSE
		theImage.icon = null
		theImage.overlays = null
		theImage.underlays = null
	if(had_override || was_suppressed != cone_suppressed)
		body.update_vision_cone()

/// Keep BD's upper-plane copy on the same footprint as the owner's normal view.
/datum/atom_hud/alternate_appearance/basic/standardized_sprite/proc/apply_to_cone(image/cone_image)
	var/mob/living/carbon/human/body = target
	if(body.invisibility || body.mob_timers[MT_INVISIBILITY] > world.time)
		cone_image.alpha = 0
		cone_image.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
		return
	if(!theImage.override)
		return
	cone_image.transform = theImage.transform
	body.fit_typing_indicator_copy(cone_image)
	cone_image.pixel_x = theImage.pixel_x
	cone_image.pixel_y = theImage.pixel_y
	cone_image.mouse_opacity = theImage.mouse_opacity
