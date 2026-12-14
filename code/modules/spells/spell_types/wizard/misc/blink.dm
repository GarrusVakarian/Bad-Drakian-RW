/obj/effect/proc_holder/spell/invoked/blink
	name = "Blink"
	blocked_while_grabbed = TRUE
	desc = "Teleport to a targeted location within your field of view. Limited to a range of 5 tiles. Only works on the same plane as the caster."
	school = "conjuration"
	cost = 3
	releasedrain = 30
	chargedrain = 1
	chargetime = 3
	recharge_time = 16 SECONDS
	human_req = TRUE
	warnie = "spellwarning"
	no_early_release = TRUE
	movement_interrupt = FALSE
	gesture_required = TRUE // Mobility spell
	spell_tier = 2
	charging_slowdown = 2
	chargedloop = /datum/looping_sound/invokegen
	associated_skill = /datum/skill/magic/arcane
	overlay_state = "rune6"
	xp_gain = TRUE
	invocations = list("Nictare Teleporto!")
	invocation_type = "shout"
	glow_color = GLOW_COLOR_ARCANE
	glow_intensity = GLOW_INTENSITY_LOW
	var/max_range = 5
	var/phase = /obj/effect/temp_visual/blink

/obj/effect/proc_holder/spell/invoked/blink/dreamstep
	name = "Dreamstep"
	desc = "Teleport up to 4 tiles toward a target on the same plane, even while grabbed. Aim farther to step to the nearest reachable tile in that direction."
	blocked_while_grabbed = FALSE
	range = 4
	max_range = 4

/obj/effect/proc_holder/spell/invoked/blink/dreamstep/arcane_speech_error(mob/living/user)
	// Ordinary speech already accounts for mouth protection during a grab.
	if(ishuman(user) && !QDELETED(user) && user.can_speak_vocal() && !HAS_TRAIT(user, TRAIT_GARGLE_SPEECH) && user.getorganslot(ORGAN_SLOT_TONGUE))
		return null
	return ..()

/obj/effect/proc_holder/spell/invoked/blink/dreamstep/InterceptClickOn(mob/living/caller, params, atom/target)
	var/had_charge = caller.client?.charging_spell == src
	. = ..()
	// A refunded release has cleared the charge. Consume it before the middle-click intent can retry.
	if(had_charge && caller.client?.charging_spell != src)
		return TRUE

/// Resolve a distant release before invoked spells check the selected target's range and visibility.
/obj/effect/proc_holder/spell/invoked/blink/dreamstep/perform(list/targets, recharge = TRUE, mob/user = usr)
	var/turf/start = get_turf(user)
	var/turf/target = length(targets) ? get_turf(targets[1]) : null
	if(start && target && start.z != target.z)
		to_chat(user, span_warning("I can only teleport on the same plane!"))
		revert_cast(user)
		return FALSE
	if(start && target && get_dist(start, target) > max_range)
		var/turf/landing = get_dreamstep_landing(start, target)
		if(!landing)
			to_chat(user, span_warning("I can't Dreamstep in that direction!"))
			revert_cast(user)
			return FALSE
		targets = list(landing)
	return ..()

/obj/effect/proc_holder/spell/invoked/blink/dreamstep/proc/get_dreamstep_landing(turf/start, turf/target)
	var/list/path = getline(start, target)
	var/list/visible = view(max_range, start)
	// getline starts on the caster's turf. Try the limit first, then step back toward the caster.
	for(var/index = min(max_range + 1, length(path)); index >= 2; index--)
		var/turf/candidate = path[index]
		if(!(candidate in visible) || get_blink_landing_error(start, candidate))
			continue
		var/area/destination_area = get_area(candidate)
		if(destination_area?.noteleport || candidate.is_transition_turf() || get_blink_path_error(start, candidate))
			continue
		return candidate
	return null

/obj/effect/temp_visual/blink
	icon = 'icons/effects/effects.dmi'
	icon_state = "hierophant_blast"
	name = "teleportation magic"
	desc = "Get out of the way!"
	randomdir = FALSE
	duration = 4 SECONDS
	layer = MASSIVE_OBJ_LAYER
	light_outer_range = 2
	light_color = COLOR_PALE_PURPLE_GRAY

/obj/effect/temp_visual/blink/Initialize(mapload, new_caster)
	. = ..()
	var/turf/src_turf = get_turf(src)
	playsound(src_turf,'sound/magic/blink.ogg', 65, TRUE, -5)

/obj/effect/proc_holder/spell/invoked/blink/cast(list/targets, mob/user = usr)
	if(grab_blocks_cast(user, TRUE))
		if(!QDELETED(user))
			revert_cast(user)
		return FALSE
	var/turf/T = length(targets) ? get_turf(targets[1]) : null
	var/turf/start = get_turf(user)

	if(!T || !start)
		to_chat(user, span_warning("Invalid target location!"))
		revert_cast(user)
		return FALSE

	if(T == start)
		to_chat(user, span_warning("I'm already there!"))
		revert_cast(user)
		return FALSE

	var/landing_error = get_blink_landing_error(start, T)
	if(landing_error)
		to_chat(user, span_warning(landing_error))
		revert_cast(user)
		return FALSE

	// Check range limit
	var/distance = get_dist(start, T)
	if(distance > max_range)
		to_chat(user, span_warning("That location is too far away! I can only blink up to [max_range] tiles."))
		revert_cast(user)
		return FALSE

	// Display a more obvious preparation message
	user.visible_message(span_warning("<b>[user]'s body begins to shimmer with arcane energy as [user.p_they()] prepare[user.p_s()] to blink!</b>"),
						span_notice("<b>I focus my arcane energy, preparing to blink across space!</b>"))

	var/path_error = get_blink_path_error(start, T)
	if(path_error)
		to_chat(user, span_warning(path_error))
		revert_cast(user)
		return FALSE

	// The teleport helper can report success even if the move itself fails.
	if(!do_teleport(user, T, channel = TELEPORT_CHANNEL_MAGIC) || get_turf(user) != T)
		to_chat(user, span_warning("I can't teleport there!"))
		revert_cast(user)
		return FALSE

	if(user.buckled) // don't stay remote-buckled to the guillotine/pillory
		user.buckled.unbuckle_mob(user, TRUE)

	var/obj/spot_one = new phase(start, user.dir)
	var/obj/spot_two = new phase(T, user.dir)

	spot_one.Beam(spot_two, "purple_lightning", time = 1.5 SECONDS)
	playsound(T, 'sound/magic/blink.ogg', 25, TRUE)

	user.visible_message(span_danger("<b>[user] vanishes in a mysterious purple flash!</b>"), span_notice("<b>I blink through space in an instant!</b>"))
	return TRUE

/obj/effect/proc_holder/spell/invoked/blink/proc/get_blink_landing_error(turf/start, turf/T)
	if(T.teleport_restricted == TRUE)
		return "I can't teleport here!"

	if(T.z != start.z)
		return "I can only teleport on the same plane!"

	if(istransparentturf(T))
		return "I cannot teleport to the open air!"

	if(T.density)
		return "I cannot teleport into a wall!"
	return null

/obj/effect/proc_holder/spell/invoked/blink/proc/get_blink_path_error(turf/start, turf/T)
	// Check if there's a wall in the way, but exclude the target turf
	var/list/turf_list = getline(start, T)
	// Remove the last turf (target location) from the check
	if(length(turf_list) > 0)
		turf_list.len--

	for(var/turf/turf in turf_list)
		var/area/turf_area = get_area(turf)
		if(turf_area?.noteleport)
			return "This area won't let me teleport!"
		if(turf.density)
			return "I cannot blink through walls!"

	// Check obstacles on the full path, including the destination.
	turf_list += T
	for(var/turf/traversal_turf in turf_list)
		// Check for mineral doors
		for(var/obj/structure/mineral_door/door in traversal_turf)
			if(door.density)
				return "I cannot blink through doors!"

		// Check for windows
		for(var/obj/structure/roguewindow/window in traversal_turf)
			if(window.density && !window.climbable)
				return "I cannot blink through windows!"

		// Check for bars
		for(var/obj/structure/bars/bars in traversal_turf)
			if(bars.density)
				return "I cannot blink through bars!"

		// Check for gates
		for(var/obj/structure/gate/gate in traversal_turf)
			if(gate.density)
				return "I cannot blink through gates!"
	return null
