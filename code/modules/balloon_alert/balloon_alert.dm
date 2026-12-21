#define BALLOON_TEXT_WIDTH 200
#define BALLOON_STACK_SPACING 12
#define BALLOON_STACK_MAX 5
#define BALLOON_TEXT_SPAWN_TIME (0.2 SECONDS)
#define BALLOON_TEXT_FADE_TIME (0.1 SECONDS)
#define BALLOON_TEXT_FULLY_VISIBLE_TIME (0.7 SECONDS)
#define BALLOON_TEXT_TOTAL_LIFETIME(mult) (BALLOON_TEXT_SPAWN_TIME + BALLOON_TEXT_FULLY_VISIBLE_TIME*mult + BALLOON_TEXT_FADE_TIME)
/// The increase in duration per character in seconds
#define BALLOON_TEXT_CHAR_LIFETIME_INCREASE_MULT (0.05)
/// The amount of characters needed before this increase takes into effect
#define BALLOON_TEXT_CHAR_LIFETIME_INCREASE_MIN 10

/**
 * Creates text that will float from the atom upwards to the viewer.
 *
 * Args:
 * * mob/viewer: The mob the text will be shown to. Nullable (But only in the form of it won't runtime).
 * * text: The text to be shown to viewer. Must not be null.
 */
/atom/proc/balloon_alert(mob/viewer, text, x_offset, y_offset, follow_dance = FALSE)
	SHOULD_NOT_SLEEP(TRUE)

	INVOKE_ASYNC(src, PROC_REF(balloon_alert_perform), viewer, text, x_offset, y_offset, follow_dance)

/// Create balloon alerts (text that floats up) to everything within range.
/// Will only display to people who can see.
/atom/proc/balloon_alert_to_viewers(message, self_message, vision_distance = DEFAULT_MESSAGE_RANGE, list/ignored_mobs, x_offset, y_offset)
	SHOULD_NOT_SLEEP(TRUE)

	var/list/hearers = get_hearers_in_view(vision_distance, src, RECURSIVE_CONTENTS_CLIENT_MOBS)
	if(ignored_mobs)
		hearers -= ignored_mobs

	for (var/mob/hearer in hearers)
		if (is_blind(hearer))
			continue

		balloon_alert(hearer, (hearer == src && self_message) || message, x_offset, y_offset)

/// Queue one private combat cue on the defender. Return whether it replaces their observer cue.
/mob/living/proc/show_hit_location_balloon(hit_zone, verb_text = "struck", obj/item/bodypart/impact_part, zone_label)
	if(QDELETED(src) || !(client?.prefs?.floating_text_toggles & FLOATING_TEXT))
		return FALSE
	if(impact_part && (!hit_zone || check_zone(hit_zone) != impact_part.body_zone))
		// A taur's shared limb includes both legs and feet as distinct hit locations.
		if(impact_part.body_zone != BODY_ZONE_TAUR || !(hit_zone in impact_part.subtargets))
			hit_zone = impact_part.body_zone
	var/zone_name = zone_label ? capitalize(zone_label) : bodyzone2readablezone(hit_zone)
	if(!zone_name && hit_zone == BODY_ZONE_TAUR)
		zone_name = capitalize(parse_zone(hit_zone))
	balloon_alert(src, zone_name ? "[zone_name] [verb_text]!" : "[capitalize(verb_text)]!")
	return TRUE

// Do not use.
// MeasureText blocks. I have no idea for how long.
// I would've made the maptext_height update on its own, but I don't know
// if this would look bad on laggy clients.
/atom/proc/balloon_alert_perform(mob/viewer, text, x_offset, y_offset, follow_dance)

	var/client/viewer_client = viewer?.client
	if (isnull(viewer_client))
		return
	
	if(!(viewer_client.prefs.floating_text_toggles & FLOATING_TEXT))
		return

	if(viewer_client.active_balloon_count >= BALLOON_STACK_MAX)
		return
	var/stack_offset = viewer_client.active_balloon_count * BALLOON_STACK_SPACING
	viewer_client.active_balloon_count++

	var/image/balloon_alert = image(loc = isturf(src) ? src : get_atom_on_turf(src), layer = ABOVE_MOB_LAYER)
	balloon_alert.plane = BALLOON_CHAT_PLANE
	balloon_alert.appearance_flags = RESET_ALPHA|RESET_COLOR|RESET_TRANSFORM
	balloon_alert.maptext = MAPTEXT("<span style='text-align: center; -dm-text-outline: 1px #0005'>[text]</span>")
	balloon_alert.maptext_x = (BALLOON_TEXT_WIDTH - ICON_SIZE_X) * -0.5 - base_pixel_x + x_offset
	WXH_TO_HEIGHT(viewer_client?.MeasureText(text, null, BALLOON_TEXT_WIDTH), balloon_alert.maptext_height)
	balloon_alert.maptext_width = BALLOON_TEXT_WIDTH

	// MeasureText can yield across the start or end of a turn.
	var/mob/living/dancer
	if(follow_dance && isliving(src) && !QDELETED(src))
		dancer = src
		LAZYADD(dancer.dance_balloons, balloon_alert)
		if(istype(dancer.overhead_indicator_anchor, /obj/effect/partner_dance_visual))
			balloon_alert.loc = dancer.overhead_indicator_anchor
	viewer_client?.images += balloon_alert

	var/length_mult = 1 + max(0, length(strip_html_simple(text)) - BALLOON_TEXT_CHAR_LIFETIME_INCREASE_MIN) * BALLOON_TEXT_CHAR_LIFETIME_INCREASE_MULT

	if(!y_offset)
		balloon_alert.pixel_y = stack_offset
		animate(
			balloon_alert,
			pixel_y = stack_offset + ICON_SIZE_Y * 1.2,
			time = BALLOON_TEXT_TOTAL_LIFETIME(length_mult),
			easing = SINE_EASING | EASE_OUT,
		)
	else
		balloon_alert.pixel_y = y_offset + stack_offset
		animate(
			balloon_alert,
			pixel_y = y_offset + stack_offset + 5,
			time = BALLOON_TEXT_TOTAL_LIFETIME(length_mult),
			easing = SINE_EASING | EASE_OUT,
		)


	animate(
		alpha = 175,
		time = BALLOON_TEXT_SPAWN_TIME,
		easing = CUBIC_EASING | EASE_OUT,
		flags = ANIMATION_PARALLEL,
	)

	animate(
		alpha = 0,
		time = BALLOON_TEXT_FULLY_VISIBLE_TIME * length_mult,
		easing = CUBIC_EASING | EASE_IN,
	)

	// These two timers are not the same
	// One manages the relation to the atom that spawned us, the other to the client we're displaying to
	// We could lose our loc, and still need to talk to our client, so they are done seperately
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(remove_balloon_from_client), balloon_alert, viewer_client, dancer), BALLOON_TEXT_TOTAL_LIFETIME(length_mult))

//These are "standard" separations for 3 tiers. Should work fine with single words.
#define BALLOON_Y_OFFSET_TIER1 5
#define BALLOON_Y_OFFSET_TIER2 15
#define BALLOON_Y_OFFSET_TIER3 25

///Proc for creating a balloon alert that only someone with a specific trait would see.
/atom/proc/filtered_balloon_alert(trait, text, x_offset, y_offset, show_self = TRUE, mob/excluded_viewer)
	var/list/candidates = get_hearers_in_view(DEFAULT_MESSAGE_RANGE, src, RECURSIVE_CONTENTS_CLIENT_MOBS)
	if(trait)	
		for(var/mob/living/carbon/human/H in candidates)
			if(HAS_TRAIT(H, trait))
				candidates -= H
	else
		CRASH("filtered_balloon_alert called without a trait, either it's an error or use balloon_alert instead.")

	if(!show_self)
		candidates |= src // candidates are ignored recipients, so add the source to exclude it.

	if(excluded_viewer)
		candidates |= excluded_viewer
	balloon_alert_to_viewers(text, null, DEFAULT_MESSAGE_RANGE, candidates, x_offset, y_offset)


/// Alerts medicine-qualified human viewers, optionally also accepting a specific trait.
/atom/proc/skill_filtered_balloon_alert(skill_path, required_level, text, x_offset, y_offset, show_self = TRUE, or_trait)
	if(!skill_path)
		CRASH("skill_filtered_balloon_alert called without a skill path.")
	var/list/ignored_mobs = get_hearers_in_view(DEFAULT_MESSAGE_RANGE, src, RECURSIVE_CONTENTS_CLIENT_MOBS)
	for(var/mob/living/carbon/human/H in ignored_mobs.Copy())
		if(!show_self && H == src)
			continue
		if(H.get_skill_level(skill_path) >= required_level || (or_trait && HAS_TRAIT(H, or_trait)))
			ignored_mobs -= H
	balloon_alert_to_viewers(text, null, DEFAULT_MESSAGE_RANGE, ignored_mobs, x_offset, y_offset)

#undef BALLOON_STACK_SPACING
#undef BALLOON_STACK_MAX
#undef BALLOON_TEXT_CHAR_LIFETIME_INCREASE_MIN
#undef BALLOON_TEXT_CHAR_LIFETIME_INCREASE_MULT
#undef BALLOON_TEXT_FADE_TIME
#undef BALLOON_TEXT_FULLY_VISIBLE_TIME
#undef BALLOON_TEXT_SPAWN_TIME
#undef BALLOON_TEXT_TOTAL_LIFETIME
#undef BALLOON_TEXT_WIDTH
