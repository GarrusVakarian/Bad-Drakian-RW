GLOBAL_DATUM_INIT(temporary_plump_hud, /datum/atom_hud/temporary_plump, new)

/mob/living/carbon/human
	/// Independently removable causes of the temporary, viewer-filtered Plump appearance.
	var/temporary_plump_sources = NONE
	var/tmp/temporary_plump_render_key

/mob/living/carbon/human/proc/set_temporary_plump_source(source_flag, enabled)
	var/new_sources = enabled ? (temporary_plump_sources | source_flag) : (temporary_plump_sources & ~source_flag)
	if(new_sources == temporary_plump_sources)
		return
	var/previous_sources = temporary_plump_sources
	temporary_plump_sources = new_sources
	refresh_temporary_plump(previous_sources)

/mob/living/carbon/human/proc/refresh_temporary_plump(previous_sources, body_redrawn = FALSE)
	if(QDELETED(src))
		return
	var/image/old_image = hud_list?["temporary_plump"]
	var/mutable_appearance/plump
	var/render_key
	if(temporary_plump_sources && !active_partner_dance && !invisibility && !(mob_timers[MT_INVISIBILITY] > world.time) && dna?.species && !(NO_ORGAN_FEATURES in dna.species.species_traits) && !getorganslot(ORGAN_SLOT_BELLY))
		var/obj/item/bodypart/chest = get_bodypart(BODY_ZONE_CHEST)
		if(chest && !chest.skeletonized && is_human_part_visible(src, HIDEBOOB | HIDEJUMPSUIT))
			var/datum/species/species = dna.species
			var/list/offsets = species.offset_features[gender == FEMALE ? OFFSET_BELT_F : OFFSET_BELT]
			var/ooze = isooze(src)
			var/torso_lift = (istype(species, /datum/species/anthromorphsmall) && bodyparts_by_zone[BODY_ZONE_TAUR]) ? CRITTER_TAUR_LIFT : 0
			// Plump uses the same chest marking or skin color as the Corpulent accessory.
			var/chest_color = get_chest_color(chest)
			if(!chest_color)
				var/mutant_color = (MUTCOLORS in species.species_traits) || (species.mutant_skin_option && mutant_skin)
				chest_color = mutant_color ? dna.features["mcolor"] : skin_tone
			render_key = "[chest_color]|[offsets?[1]]|[offsets?[2]]|[ooze]|[torso_lift]"
			if(!old_image || temporary_plump_render_key != render_key)
				var/datum/sprite_accessory/belly/accessory = SPRITE_ACCESSORY(/datum/sprite_accessory/belly/pair)
				var/colors = accessory.get_default_colors(list(KEY_CHEST_COLOR = chest_color))
				var/list/parts = accessory.get_appearance(null, chest, colors)
				if(length(parts))
					plump = parts[1]
					plump.pixel_y += torso_lift
					plump.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
					if(ooze)
						plump.alpha = 180

	var/datum/atom_hud/temporary_plump/hud = GLOB.temporary_plump_hud
	var/unchanged_art = FALSE
	if(plump)
		temporary_plump_render_key = render_key
		if(old_image)
			old_image.appearance = plump
		else
			var/image/belly_image = image(loc = src)
			belly_image.appearance = plump
			hud.add_belly(src, belly_image)
	else if(old_image && render_key && temporary_plump_render_key == render_key)
		unchanged_art = TRUE
		if(isnull(previous_sources))
			if(body_redrawn)
				refresh_linked_plump_copies()
			return
	else if(old_image)
		temporary_plump_render_key = null
		hud.remove_belly(src)
	else
		return

	// A source change can change consent visibility even when the art is the same.
	if(!isnull(previous_sources) && old_image && temporary_plump_render_key)
		hud.refresh_changed_viewers(src, previous_sources)

	if(!unchanged_art || hud.belly_visibility_changed(src, src, previous_sources))
		standardized_sprite?.queue_refresh()
		request_overlay_vision_update()
	refresh_linked_plump_copies(unchanged_art && !body_redrawn ? previous_sources : null)

/// These viewers render a snapshot of the whole body, not just the belly image.
/mob/living/carbon/human/proc/refresh_linked_plump_copies(previous_sources)
	if(!pulledby && !buckled && !has_buckled_mobs())
		return
	for(var/mob/living/viewer in list(pulledby, buckled) | buckled_mobs)
		if(isnull(previous_sources) || GLOB.temporary_plump_hud.belly_visibility_changed(viewer, src, previous_sources))
			viewer.request_overlay_vision_update()

/// Body copies have their own overlay list and never inherit client images.
/mob/living/carbon/human/proc/add_temporary_plump_to_copy(image/body_image, mob/viewer)
	var/image/belly_image = hud_list?["temporary_plump"]
	if(belly_image && !active_partner_dance && !invisibility && !(mob_timers[MT_INVISIBILITY] > world.time) && GLOB.temporary_plump_hud.can_see_belly(viewer, src))
		body_image.overlays += belly_image.appearance

/datum/atom_hud/temporary_plump
	hud_icons = list("temporary_plump")

/datum/atom_hud/temporary_plump/proc/add_belly(mob/living/carbon/human/host, image/belly_image)
	LAZYSET(host.hud_list, "temporary_plump", belly_image)
	RegisterSignal(host, COMSIG_QDELETING, PROC_REF(remove_belly))
	add_to_hud(host)

/datum/atom_hud/temporary_plump/proc/remove_belly(mob/living/carbon/human/host)
	SIGNAL_HANDLER
	UnregisterSignal(host, COMSIG_QDELETING)
	remove_from_hud(host)
	LAZYREMOVE(host.hud_list, "temporary_plump")

/datum/atom_hud/temporary_plump/proc/viewer_source_mask(mob/viewer)
	var/datum/preferences/prefs = viewer?.client?.prefs
	return (prefs?.cumflation_content ? PLUMP_SOURCE_STUFFED : NONE) | (viewer?.can_view_oviposition() ? PLUMP_SOURCE_EGGS : NONE)

/datum/atom_hud/temporary_plump/proc/can_see_belly(mob/viewer, mob/living/carbon/human/host)
	var/datum/preferences/prefs = viewer?.client?.prefs
	return plump_sources_visible(host.temporary_plump_sources, prefs?.cumflation_content, viewer?.can_view_oviposition())

/datum/atom_hud/temporary_plump/proc/belly_visibility_changed(mob/viewer, mob/living/carbon/human/host, previous_sources)
	var/viewer_sources = viewer_source_mask(viewer)
	return !!(viewer_sources & previous_sources) != !!(viewer_sources & host.temporary_plump_sources)

/datum/atom_hud/temporary_plump/proc/refresh_changed_viewers(mob/living/carbon/human/host, previous_sources)
	for(var/mob/viewer as anything in hudusers)
		var/viewer_sources = viewer_source_mask(viewer)
		var/visible = !!(viewer_sources & host.temporary_plump_sources)
		if(visible == !!(viewer_sources & previous_sources))
			continue
		if(!visible)
			remove_from_single_hud(viewer, host)
		else if(!queued_to_see[viewer])
			add_to_single_hud(viewer, host)

/proc/plump_sources_visible(sources, see_stuffed, see_eggs)
	return !!(((sources & PLUMP_SOURCE_STUFFED) && see_stuffed) || ((sources & PLUMP_SOURCE_EGGS) && see_eggs))

/datum/atom_hud/temporary_plump/add_to_single_hud(mob/viewer, atom/target)
	var/mob/living/carbon/human/host = target
	if(can_see_belly(viewer, host))
		return ..()
	remove_from_single_hud(viewer, target)

/datum/atom_hud/temporary_plump/proc/refresh_viewer(mob/viewer)
	var/datum/preferences/prefs = viewer?.client?.prefs
	if(!prefs?.cumflation_content && !viewer?.can_view_oviposition())
		forget_viewer(viewer)
		return
	if(!hudusers[viewer])
		add_hud_to(viewer)
		return
	for(var/mob/living/carbon/human/host as anything in hudatoms)
		add_to_single_hud(viewer, host)

/datum/atom_hud/temporary_plump/proc/forget_viewer(mob/viewer)
	remove_hud_from(viewer)
	next_time_allowed -= viewer

/client/proc/refresh_temporary_plump_preference()
	if(!mob)
		return
	GLOB.temporary_plump_hud.refresh_viewer(mob)
	if(isliving(mob))
		var/mob/living/viewer = mob
		viewer.request_overlay_vision_update()
		if(ishuman(viewer))
			var/mob/living/carbon/human/human_viewer = viewer
			human_viewer.standardized_sprite?.queue_refresh()
