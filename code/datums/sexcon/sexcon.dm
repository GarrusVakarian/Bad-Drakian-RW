#define SEX_ZONE_NULL				0
#define SEX_ZONE_GROIN				(1<<0)
#define SEX_ZONE_GROIN_GRAB			(1<<1)
#define SEX_ZONE_L_FOOT				(1<<2)
#define SEX_ZONE_R_FOOT				(1<<3)
#define SEX_ZONE_MOUTH				(1<<4)
#define SEX_ZONE_CHEST				(1<<5)
#define SEX_ZONE_CHEST_GRAB			(1<<6)
#define SEX_ZONE_EARS				(1<<7)
#define SEX_ZONE_EARS_GRAB			(1<<8)
#define SEX_SUBTLE_MESSAGE_REPEAT_INTERVAL	3

//Used to prevent sexcon messages repeating unless in subtle or through changes in intensity, speed, knot status or subtle usage. Also used for filtering sexcon messages that might be prefbreaking (i.e. chastity, gore stuff, etc.)
/mob/living/carbon/human/proc/sexcon_action_message(message, self_message = null, blind_message = null, vision_distance, list/ignored_mobs, datum/sex_controller/action_controller)
	action_controller = action_controller || sexcon
	if(!action_controller || action_controller.suppress_action_messages || !message)
		return
	vision_distance = action_controller.do_subtle_action ? 1 : DEFAULT_MESSAGE_RANGE
	visible_message(message, self_message, blind_message, vision_distance, ignored_mobs = ignored_mobs)

/datum/sex_controller
	/// The user and the owner of the controller
	var/mob/living/carbon/human/user
	/// Target of our actions, can be ourself
	var/mob/living/carbon/human/target
	/// Who is targeting us
	// Disabled as it'd require properly stopping actions when the popup is closed.
	// Different behavior which might be invasive.
	//var/receiving = list()
	/// Whether the user desires to stop his current action
	var/desire_stop = FALSE
	/// What is the current performed action
	var/current_action = null
	/// Additional simultaneous actions share the character's arousal and preferences.
	var/list/extra_panel_actions
	var/panel_user_parts = SEX_PART_NULL
	var/panel_target_parts = SEX_PART_NULL
	var/obj/item/panel_item
	/// Keep the last item description for the stop message if changing hands interrupts the action.
	var/action_item_suffix
	/// Only additional action controllers have an owner.
	var/datum/sex_controller/panel_owner
	/// Open browser panels indexed by partner. Only the character controller owns this list.
	var/list/partner_panels
	/// Number of panel action delays sharing the character's normal action lock.
	var/panel_delays = 0
	/// Partner captured when our action starts, separate from the selected UI target.
	var/mob/living/carbon/human/panel_triumph_target
	/// Other controllers currently performing partnered actions on us.
	var/list/panel_triumph_actions
	/// Identity and progress deadline of the current action loop.
	var/panel_action_session = 0
	var/panel_action_deadline = 0
	/// Whether the active player has seen the Breathplay Safety cue for this action.
	var/breathplay_safety_notice_shown = FALSE
	/// Oxygen-dealing controllers and their active sessions, for a recipient already in oxygen crit.
	var/list/panel_oxygen_crit_sessions
	var/obj/item/grabbing/panel_tackle_pin
	var/panel_tackle_pin_id
	var/mob/living/carbon/human/panel_pinned_target
	var/next_pinned_action
	/// Invalidates oxygen-healing callbacks when a make-out action stops or restarts.
	var/kissing_oxygen_session = 0
	/// Recipient-side cooldown shared by every initiator; base recovery cannot stack.
	var/kissing_oxygen_next_heal = 0
	/// Enum of desired speed
	var/speed = SEX_SPEED_MID
	/// Enum of desired force
	var/force = SEX_FORCE_MID
	/// Our arousal
	var/arousal = 0
	///Makes genital arousal automatic by default
	var/manual_arousal = SEX_MANUAL_AROUSAL_DEFAULT
	/// Our charge gauge
	var/charge = SEX_MAX_CHARGE
	/// Whether we want to screw until finished, or non stop
	var/do_until_finished = TRUE
	/// Quirk-only panel option; consent is checked on the affected partner at each attempt.
	var/deny_partner_climax = FALSE
	/// The bed (if) we're occupying, update on starting an action
	var/obj/structure/bed/rogue/bed = null
	var/target_on_bed = FALSE
	/// The table/pillory (if) target is lying/latching on, update on starting an action
	var/obj/structure/table_or_pillory = null
	/// The bush (if) we're on top of, update on starting an action
	var/obj/structure/flora/roguegrass/grassy_knoll = null
	/// If this person has a collar that rings on
	var/collar_bell_user = FALSE
	var/collar_bell_target = FALSE
	var/list/collar_sounds = SFX_COLLARJINGLE
	/// Arousal won't change if active.
	var/arousal_frozen = FALSE
	var/last_arousal_increase_time = 0
	var/last_ejaculation_time = 0
	var/last_oral_drip_consume_time = 0
	var/last_moan = 0
	var/last_pain = 0
	var/aphrodisiac = 1 //1 by default, acts as a multiplier on arousal gain. If this is different than 1, set/freeze arousal is disabled.
	/// Which zones we are using in the current action.
	var/using_zones = list()
	/// Cache body parts used for accessibility check
	var/access_zone_bitfield = SEX_ZONE_NULL
	/// Show progress bar
	var/show_progress = 1
	/// Allow players to decide if they want to subtly do this action or not (only for actions that can be done subtly)
	var/do_subtle_action = FALSE
	/// Suppress repeated action messages unless key action state changes.
	var/suppress_action_messages = FALSE
	/// Tracks whether the one-time orison indulgence notice has been shown for the current action.
	var/orison_indulgence_notice_shown = FALSE
	/// Knot based variables
	var/do_knot_action = FALSE
	var/do_knot_action_as_bottom = FALSE
	var/knotted_status = KNOTTED_NULL // knotted state and used to prevent multiple knottings when we do not handle that case
	var/knotted_part = SEX_PART_NULL // which orifice was knotted (bitflag)
	var/knotted_part_partner = SEX_PART_NULL // which orifice was knotted on partner (bitflag)
	var/knotted_forced_by_bottom = FALSE
	/// A tie can outlast its window and action controller.
	var/knot_force = SEX_FORCE_MID
	var/knot_subtle = FALSE
	var/tugging_knot = FALSE
	var/knot_movement_restoring = FALSE /// Suppresses movement callbacks while restoring a blocked large attachment
	var/mob/living/carbon/knotted_owner = null // whom has the knot
	var/mob/living/carbon/knotted_recipient = null // whom took the knot
	var/datum/sex_controller/second_ear_knot
	/// Second single-slot tie to a different partner. Independent of running actions and windows.
	var/datum/sex_controller/second_outgoing_knot
	var/knot_uses_both = FALSE
	var/knot_session = 0
	/// Allow crotch to be exposed and bypass clothes check
	var/bottom_exposed = FALSE
	/// If TRUE, hide genital visuals only. The organs still function but are now a True/False toggle
	var/hide_pintle_visuals = FALSE
	/// Bypasses positioning and exposure checks entirely
	var/freeuse = FALSE
	// If FALSE, the warning when in danger of belly-popping someone will display
	var/popwarning = FALSE
	// Moved here from proc/get_generic_force_adjective to reduce list initialization/destruction
	var/static/list/stealth_force_adjectives 	= list("subtly", "sneakily", "covertly", "stealthily", "quietly")
	var/static/list/low_force_adjectives 		= list("gently", "carefully", "tenderly", "gingerly", "delicately", "lazily")
	var/static/list/mid_force_adjectives 		= list("firmly", "vigorously", "eagerly", "steadily", "intently")
	var/static/list/high_force_adjectives 		= list("roughly", "carelessly", "forcefully", "fervently", "fiercely")
	var/static/list/extreme_force_adjectives 	= list("brutally", "violently", "relentlessly", "savagely", "mercilessly")
	var/static/list/ludicrous_force_adjectives 	= list("madly", "uncontrollably", "desperately", "deliriously", "freekishly")

/datum/sex_controller/New(mob/living/carbon/human/owner)
	user = owner
	charge = get_max_charge()

/datum/sex_controller/Destroy()
	QDEL_LIST(extra_panel_actions)
	panel_item = null
	var/list/windows = partner_panels
	partner_panels = null
	QDEL_LIST_ASSOC_VAL(windows)
	panel_owner = null
	next_panel_switch = null
	panel_switch_target = null
	clear_panel_triumph_action()
	for(var/datum/sex_controller/action_controller in panel_triumph_actions?.Copy())
		action_controller.clear_panel_triumph_action()
	panel_triumph_actions = null
	//remove_from_target_receiving()
	second_outgoing_knot?.knot_exit()
	second_ear_knot?.knot_exit()
	if(knotted_status)
		knot_exit()
	user = null
	target = null
	bed = null
	table_or_pillory = null
	grassy_knoll = null
	collar_bell_user = FALSE
	collar_bell_target = FALSE
	//receiving = list()
	. = ..()

/datum/sex_controller/proc/do_visual_effects(atom/movable/effect_target, datum/sex_action/action)
	if(do_subtle_action)
		return
	if(!action || !(action.category & SEX_CATEGORY_PENETRATE))
		return
	var/list/seers = list()
	if(user?.client?.prefs && user.client.prefs.erp_visuals)
		seers += user
	var/mob/living/carbon/human/H = effect_target
	if(istype(H) && H.client?.prefs && H.client.prefs.erp_visuals && H != user)
		seers += H
	if(!length(seers))
		return
	var/icon_state_name = (user?.cmode || (istype(H) && H.cmode)) ? "anger" : "redheart"
	var/atom/movable/spawn_target = effect_target || user
	for(var/i in 1 to rand(1, 3))
		new /obj/effect/temp_visual/heart/sex_effects/invisible(get_turf(spawn_target), seers, icon_state_name)
	for(var/mob/seer in seers)
		spawn_target.balloon_alert(seer, "plap!", rand(-15, 15), rand(0, 25))

/datum/sex_controller/proc/do_thrust_animate(atom/movable/target, pixels = 4, time = 2.7)
	var/obj/item/organ/breasts/target_breasts
	if(ishuman(target))
		var/mob/living/carbon/human/H = target
		target_breasts = H.getorganslot(ORGAN_SLOT_BREASTS)
	var/oldx = user.pixel_x
	var/oldy = user.pixel_y
	var/target_x = oldx
	var/target_y = oldy
	var/dir = get_dir(user, target)
	if(user.loc == target.loc)
		dir = user.dir
	if(speed > SEX_SPEED_MID && time > 1)
		time -= 0.25
	if(force < SEX_FORCE_MID && pixels > 2)
		pixels -= 1
	switch(dir)
		if(NORTH)
			target_y += pixels
		if(SOUTH)
			target_y -= pixels
		if(WEST)
			target_x -= pixels
		if(EAST)
			target_x += pixels

	if(target_breasts && force >= SEX_FORCE_HIGH)
		target_breasts.thrust_jiggle_on()
		addtimer(CALLBACK(target_breasts, TYPE_PROC_REF(/obj/item/organ/breasts, thrust_jiggle_off)), 0.8 SECONDS)

	var/t_oldx = target.pixel_x
	var/t_oldy = target.pixel_y
	var/t_target_x = t_oldx
	var/t_target_y = t_oldy
	var/t_pixels = pixels * 0.25
	if(force >= SEX_FORCE_HIGH)
		t_pixels = pixels * 0.5
	switch(dir)
		if(NORTH)
			t_target_y += t_pixels
		if(SOUTH)
			t_target_y -= t_pixels
		if(WEST)
			t_target_x -= t_pixels
		if(EAST)
			t_target_x += t_pixels
	animate(target, pixel_x = t_target_x, pixel_y = t_target_y, time = time)
	animate(pixel_x = t_oldx, pixel_y = t_oldy, time = time)

	animate(user, pixel_x = target_x, pixel_y = target_y, time = time)
	animate(pixel_x = oldx, pixel_y = oldy, time = time)
	if(bed && force > SEX_FORCE_MID)
		if(!istype(bed) || QDELETED(bed))
			bed = null
			target_on_bed = FALSE
			return
		oldy = bed.pixel_y
		target_y = oldy-1
		time /= 2
		animate(bed, pixel_y = target_y, time = time)
		animate(pixel_y = oldy, time = time)
		if(target_on_bed && target)
			oldy = target.pixel_y
			target_y = oldy-1
			animate(target, pixel_y = target_y, time = time)
			animate(pixel_y = oldy, time = time)
		bed.damage_bed(force > SEX_FORCE_HIGH ? 1.0 : 0.5)
	else if(table_or_pillory && target && force > SEX_FORCE_MID)
		if(!istype(table_or_pillory) || QDELETED(table_or_pillory))
			table_or_pillory = null
			return
		oldy = table_or_pillory.pixel_y
		target_y = oldy-1
		time /= 2
		animate(table_or_pillory, pixel_y = target_y, time = time)
		animate(pixel_y = oldy, time = time)
		oldy = target.pixel_y
		target_y = oldy-1
		animate(target, pixel_y = target_y, time = time)
		animate(pixel_y = oldy, time = time)
		playsound_erp(table_or_pillory, pick(list('sound/misc/mat/table (1).ogg','sound/misc/mat/table (2).ogg','sound/misc/mat/table (3).ogg','sound/misc/mat/table (4).ogg')), 30, TRUE, extrarange = 0, travel = SOUND_TRAVEL_LEAKING)
	else if(grassy_knoll)
		if(!istype(grassy_knoll) || QDELETED(grassy_knoll))
			grassy_knoll = null
			return
		SEND_SIGNAL(grassy_knoll, COMSIG_MOVABLE_CROSSED, user)

	if((collar_bell_user || collar_bell_target) && (force > SEX_FORCE_MID))
		playsound_erp(collar_bell_target && target ? target : user, collar_sounds, 50, TRUE, extrarange = 0)

/datum/sex_controller/proc/is_spent()
	if(charge < CHARGE_FOR_CLIMAX)
		return TRUE
	return FALSE

// any new sex commands that target new locations, will need to be added here, and given a unique bitflag define
/datum/sex_controller/proc/update_all_accessible_body_zones()
	access_zone_bitfield = SEX_ZONE_NULL
	if(bottom_exposed || get_location_accessible(user, BODY_ZONE_PRECISE_GROIN, grabs = FALSE, skipundies = TRUE))
		access_zone_bitfield |= SEX_ZONE_GROIN
	if(bottom_exposed || get_location_accessible(user, BODY_ZONE_PRECISE_GROIN, grabs = TRUE, skipundies = TRUE))
		access_zone_bitfield |= SEX_ZONE_GROIN_GRAB
	if(get_location_accessible(user, BODY_ZONE_PRECISE_L_FOOT, grabs = FALSE, skipundies = TRUE))
		access_zone_bitfield |= SEX_ZONE_L_FOOT
	if(get_location_accessible(user, BODY_ZONE_PRECISE_R_FOOT, grabs = FALSE, skipundies = TRUE))
		access_zone_bitfield |= SEX_ZONE_R_FOOT
	if(get_location_accessible(user, BODY_ZONE_PRECISE_MOUTH, grabs = FALSE, skipundies = TRUE))
		access_zone_bitfield |= SEX_ZONE_MOUTH
	if(get_location_accessible(user, BODY_ZONE_CHEST, grabs = FALSE, skipundies = TRUE))
		access_zone_bitfield |= SEX_ZONE_CHEST
	if(get_location_accessible(user, BODY_ZONE_CHEST, grabs = TRUE, skipundies = TRUE))
		access_zone_bitfield |= SEX_ZONE_CHEST_GRAB
	if(get_location_accessible(user, BODY_ZONE_PRECISE_EARS, grabs = FALSE, skipundies = TRUE))
		access_zone_bitfield |= SEX_ZONE_EARS
	if(get_location_accessible(user, BODY_ZONE_PRECISE_EARS, grabs = TRUE, skipundies = TRUE))
		access_zone_bitfield |= SEX_ZONE_EARS_GRAB

// only check active accessible body zones
/datum/sex_controller/proc/update_current_accessible_body_zones(body_zone, grabs)
	switch(body_zone)
		if(BODY_ZONE_PRECISE_GROIN)
			if(grabs)
				if((access_zone_bitfield&SEX_ZONE_GROIN_GRAB) && !bottom_exposed && !get_location_accessible(user, BODY_ZONE_PRECISE_GROIN, grabs = TRUE, skipundies = TRUE))
					access_zone_bitfield &= ~SEX_ZONE_GROIN_GRAB
			else if((access_zone_bitfield&SEX_ZONE_GROIN) && !bottom_exposed && !get_location_accessible(user, BODY_ZONE_PRECISE_GROIN, grabs = FALSE, skipundies = TRUE))
				access_zone_bitfield &= ~SEX_ZONE_GROIN
		if(BODY_ZONE_PRECISE_L_FOOT)
			if((access_zone_bitfield&SEX_ZONE_L_FOOT) && !get_location_accessible(user, BODY_ZONE_PRECISE_L_FOOT, grabs = FALSE, skipundies = TRUE))
				access_zone_bitfield &= ~SEX_ZONE_L_FOOT
		if(BODY_ZONE_PRECISE_R_FOOT)
			if((access_zone_bitfield&SEX_ZONE_R_FOOT) && !get_location_accessible(user, BODY_ZONE_PRECISE_R_FOOT, grabs = FALSE, skipundies = TRUE))
				access_zone_bitfield &= ~SEX_ZONE_R_FOOT
		if(BODY_ZONE_PRECISE_MOUTH)
			if((access_zone_bitfield&SEX_ZONE_MOUTH) && !get_location_accessible(user, BODY_ZONE_PRECISE_MOUTH, grabs = FALSE, skipundies = TRUE))
				access_zone_bitfield &= ~SEX_ZONE_MOUTH
		if(BODY_ZONE_CHEST)
			if(grabs)
				if((access_zone_bitfield&SEX_ZONE_CHEST_GRAB) && !get_location_accessible(user, BODY_ZONE_CHEST, grabs = TRUE, skipundies = TRUE))
					access_zone_bitfield &= ~SEX_ZONE_CHEST_GRAB
			else if((access_zone_bitfield&SEX_ZONE_CHEST) && !get_location_accessible(user, BODY_ZONE_CHEST, grabs = FALSE, skipundies = TRUE))
				access_zone_bitfield &= ~SEX_ZONE_CHEST
		if(BODY_ZONE_PRECISE_EARS)
			var/ear_zone_flag = grabs ? SEX_ZONE_EARS_GRAB : SEX_ZONE_EARS
			if((access_zone_bitfield & ear_zone_flag) && !get_location_accessible(user, BODY_ZONE_PRECISE_EARS, grabs = grabs, skipundies = TRUE))
				access_zone_bitfield &= ~ear_zone_flag
		else
			// hey YOU, add the new targeted zone to SEX_ZONE bitfield, and update update_all_accessible_body_zones()/get_accessible_body_zone()
			CRASH("sex_action: attempt to access non-existent bitfield for var body_zone_bitfield [body_zone]")

/datum/sex_controller/proc/get_accessible_body_zone(body_zone_bitfield, body_zone, grabs)
	switch(body_zone)
		if(BODY_ZONE_PRECISE_GROIN)
			if(grabs)
				return (body_zone_bitfield&SEX_ZONE_GROIN_GRAB) != SEX_ZONE_NULL
			return (body_zone_bitfield&SEX_ZONE_GROIN) != SEX_ZONE_NULL
		if(BODY_ZONE_PRECISE_L_FOOT)
			return (body_zone_bitfield&SEX_ZONE_L_FOOT) != SEX_ZONE_NULL
		if(BODY_ZONE_PRECISE_R_FOOT)
			return (body_zone_bitfield&SEX_ZONE_R_FOOT) != SEX_ZONE_NULL
		if(BODY_ZONE_PRECISE_MOUTH)
			return (body_zone_bitfield&SEX_ZONE_MOUTH) != SEX_ZONE_NULL
		if(BODY_ZONE_CHEST)
			if(grabs)
				return (body_zone_bitfield&SEX_ZONE_CHEST_GRAB) != SEX_ZONE_NULL
			return (body_zone_bitfield&SEX_ZONE_CHEST) != SEX_ZONE_NULL
		if(BODY_ZONE_PRECISE_EARS)
			var/ear_zone_flag = grabs ? SEX_ZONE_EARS_GRAB : SEX_ZONE_EARS
			return (body_zone_bitfield & ear_zone_flag) != SEX_ZONE_NULL
	// hey YOU, add the new targeted zone to SEX_ZONE bitfield, and update update_all_accessible_body_zones()/update_current_accessible_body_zones()
	CRASH("sex_action: attempt to access non-existent bitfield for var body_zone_bitfield [body_zone]")

/datum/sex_action/proc/check_location_accessible(mob/living/carbon/human/user, mob/living/carbon/human/target, location = BODY_ZONE_CHEST, grabs = FALSE, list/feedback)
	var/obj/item/bodypart/bodypart = target.get_bodypart(location)
	var/atom/reach_target = target
	if(!bodypart && location == BODY_ZONE_PRECISE_MOUTH && isdullahan(target))
		var/datum/species/dullahan/revenant = target.dna.species
		var/obj/item/bodypart/head/dullahan/head = revenant.my_head
		if(revenant.headless && !QDELETED(head) && get_turf(head))
			bodypart = head
			reach_target = ismob(head.loc) ? head.loc : head
	if(!bodypart)
		if(feedback)
			feedback["reason"] = "I can't reach that part of the body."
		return FALSE

	var/self_target = src.solo
	var/datum/sex_controller/user_controller = user.sexcon.get_action_panel_for(user == target ? null : target, type) || user.sexcon

	// Freeuse: target has opted to skip positioning/exposure checks entirely.
	// Adjacency is still enforced so people can't reach across the map.
	if(target.sexcon.freeuse)
		if(src.ranged_los_action)
			if(!(reach_target in view(src.ranged_los_distance, user)))
				if(feedback)
					feedback["reason"] = "I need a clear view of them within range."
				return FALSE
		else if(!user.sexcon.Adjacent_Or_Closet(reach_target))
			if(feedback)
				feedback["reason"] = "I need to be closer."
			return FALSE

		if(!isnull(user_controller.current_action) && user_controller.current_action == src.type)
			target.sexcon.update_current_accessible_body_zones(location, grabs)

		if(user == target && !(location in user_controller.using_zones) && user_controller.current_action == type)
			user_controller.using_zones += location

		return TRUE

	var/signalargs = list(src, bodypart, self_target, user, target, location, grabs)

	var/sigbitflags = SEND_SIGNAL(target, COMSIG_ERP_LOCATION_ACCESSIBLE, signalargs)
	bodypart = signalargs[ERP_BODYPART]

	if(sigbitflags & SIG_CHECK_FAIL)
		if(feedback)
			feedback["reason"] = "I can't reach that part of the body."
		return FALSE

	if(!bodypart)
		if(feedback)
			feedback["reason"] = "I can't reach that part of the body."
		return FALSE

	if(!(sigbitflags & SKIP_ADJACENCY_CHECK))
		if(src.ranged_los_action)
			if(!(reach_target in view(src.ranged_los_distance, user)))
				if(feedback)
					feedback["reason"] = "I need a clear view of them within range."
				return FALSE
		else if(!user.sexcon.Adjacent_Or_Closet(reach_target))
			if(feedback)
				feedback["reason"] = "I need to be closer."
			return FALSE

	if(!self_target && !isnull(target.buckled) && istype(target.buckled, /obj/structure/bondage/gloryhole)) // gloryhole buckled mobs ignore tile/grab checks
		sigbitflags |= (SKIP_GRAB_CHECK|SKIP_TILE_CHECK)
		grabs = FALSE

	if(src.check_same_tile && (user != target || self_target) && !(sigbitflags & SKIP_TILE_CHECK))
		var/same_tile = (get_turf(user) == get_turf(reach_target))
		var/grab_bypass = (src.aggro_grab_instead_same_tile && user.get_highest_grab_state_on(target) == GRAB_AGGRESSIVE)
		if(!same_tile && !grab_bypass)
			if(feedback)
				feedback["reason"] = aggro_grab_instead_same_tile ? "We need to share a tile, or I need a tight grab on them." : "We need to share a tile."
			return FALSE

	if(src.require_grab && (user != target || self_target) && !(sigbitflags & SKIP_GRAB_CHECK))
		var/grabstate = user.get_highest_grab_state_on(target)
		if((grabstate == null || grabstate < src.required_grab_state))
			if(feedback)
				feedback["reason"] = isnull(grabstate) ? "I need to be grabbing them." : "I need a tighter grip on them."
			return FALSE

	if(!isnull(user_controller.current_action) && user_controller.current_action == src.type) // action is active, update the currently accessible body zones
		target.sexcon.update_current_accessible_body_zones(location, grabs)
	var/result = user_controller.get_accessible_body_zone(target.sexcon.access_zone_bitfield, location, grabs)
	if(result && user == target && !(location in user_controller.using_zones) && user_controller.current_action == type)
		user_controller.using_zones += location

	if(!result && feedback)
		var/own = target == feedback["viewer"]
		switch(location)
			if(BODY_ZONE_PRECISE_MOUTH)
				feedback["reason"] = own ? "My mouth is obstructed." : "Their mouth is obstructed."
			if(BODY_ZONE_PRECISE_EARS)
				feedback["reason"] = own ? "My ears are covered." : "Their ears are covered."
				if(grabs)
					feedback["reason"] += " Even a soft grab on the ears bypasses this coverage."
			if(BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT)
				feedback["reason"] = own ? "My foot is covered." : "Their foot is covered."
			if(BODY_ZONE_CHEST)
				feedback["reason"] = own ? "My chest is covered." : "Their chest is covered."
				if(grabs)
					feedback["reason"] += " Even a soft grab on the chest bypasses this coverage."
			else
				feedback["reason"] = own ? "My clothing is in the way." : "Their clothing is in the way."
				if(grabs && location == BODY_ZONE_PRECISE_GROIN)
					feedback["reason"] += " Even a soft grab on the crotch bypasses this coverage."
	return result

/datum/sex_controller/proc/finished_check(mob/living/carbon/human/participant = user)
	if(!do_until_finished)
		return FALSE
	if(!participant.sexcon.just_ejaculated())
		return FALSE
	return TRUE

/datum/sex_partner_panel/proc/adjust_speed(amt)
	var/mob/living/carbon/human/user = owner.user
	var/max_setting = (HAS_TRAIT(user, TRAIT_DEATHBYSNUSNU) || HAS_TRAIT(user, TRAIT_DEPRAVED) || user.has_status_effect(/datum/status_effect/debuff/emberwine)) ? SEX_SPEED_MAX : SEX_SPEED_MAX - 1
	speed = clamp(speed + amt, SEX_SPEED_MIN, max_setting)

/datum/sex_partner_panel/proc/adjust_force(amt)
	var/mob/living/carbon/human/user = owner.user
	var/max_setting = (HAS_TRAIT(user, TRAIT_DEATHBYSNUSNU) || HAS_TRAIT(user, TRAIT_DEPRAVED) || user.has_status_effect(/datum/status_effect/debuff/emberwine)) ? SEX_FORCE_MAX : SEX_FORCE_MAX - 1
	force = clamp(force + amt, SEX_FORCE_MIN, max_setting)

/datum/sex_controller/proc/adjust_arousal_manual(amt)
	manual_arousal = clamp(manual_arousal + amt, SEX_MANUAL_AROUSAL_MIN, SEX_MANUAL_AROUSAL_MAX)
	update_erect_state()

/datum/sex_controller/proc/update_pink_screen()
	if(!user?.client?.prefs?.erp_visuals)
		user?.clear_fullscreen("horny")
		return
	var/severity = 0
	switch(arousal)
		if(1 to 10)
			severity = 1
		if(10 to 20)
			severity = 2
		if(20 to 30)
			severity = 3
		if(30 to 40)
			severity = 4
		if(40 to 50)
			severity = 5
		if(50 to 60)
			severity = 6
		if(60 to 70)
			severity = 7
		if(70 to 80)
			severity = 8
		if(80 to 90)
			severity = 9
		if(90 to INFINITY)
			severity = 10
	if(severity > 0)
		user.overlay_fullscreen("horny", /atom/movable/screen/fullscreen/love, severity)
	else
		user.clear_fullscreen("horny")

/datum/sex_controller/proc/start(mob/living/carbon/human/new_target)
	if(!ishuman(new_target) || QDELETED(new_target) || !user?.client)
		return
	var/datum/sex_partner_panel/panel = get_partner_panel(new_target)
	panel.show()

/datum/sex_controller/proc/get_partner_panel(mob/living/carbon/human/partner)
	var/datum/sex_partner_panel/panel = LAZYACCESS(partner_panels, partner)
	if(!panel)
		panel = new(src, partner)
		LAZYSET(partner_panels, partner, panel)
	return panel

// Try to resist orgasm, returns TRUE if we resisted, FALSE if we didn't. ENDVRE. EDGE. WEEP.
/datum/sex_controller/proc/try_resist_orgasm(subtle = FALSE)
	if(try_deny_panel_climax())
		return TRUE
	if(!HAS_TRAIT(user, TRAIT_PSYDONIAN_GRIT) || !prob(40))
		return FALSE
	if(user.client.prefs.edging == FALSE)
		return FALSE
	set_arousal(60)
	if(user.IsSleeping())
		return TRUE
	var/resist_msg = pick(
		"[user] trembles and hisses, \"With every broken bone, I swore I lyved... HE hath gifted me the strength to ENDURE!\"",
		"[user] bows [user.p_their()] head and forces the urge back, clinging to faith as the night closes in.",
		"[user] gasps, \"PSYDON yet LYVES and PSYDON yet ENDURES,\" and denies [user.p_them()]self release.",
		"[user] clenches hard and steadies [user.p_their()] breathing, choosing the Saints' discipline over indulgence.",
		"[user] shudders and whispers a penitent prayer, meeting suffering with patience instead of surrender.",
	)
	user.visible_message(span_boldwarning(resist_msg), vision_distance = (subtle ? 1 : DEFAULT_MESSAGE_RANGE))
	to_chat(user, span_notice("PSYDON, grant me silence and endurance; I will not yield."))
	user.emote_erp("groan")
	return TRUE

/datum/sex_controller/proc/cum_onto(mob/living/carbon/human/splashed_user = null, cum_on_face = TRUE, subtle = FALSE)
	if(try_resist_orgasm(subtle))
		return
	var/mob/living/carbon/human/effective_target = splashed_user || target
	log_combat(user, effective_target, "Came onto the target")
	if(effective_target)
		playsound_erp(effective_target, 'sound/misc/mat/endout.ogg', subtle ? 12 : 50, TRUE, extrarange = 0)
	add_cum_floor(get_turf(effective_target || user), do_big_puddle = get_production_testicle_size() > DEFAULT_TESTICLES_SIZE, load_color = get_testicle_load_color())
	if(splashed_user)
		if(cum_on_face)
			var/datum/status_effect/facial/facial = splashed_user.has_status_effect(/datum/status_effect/facial)
			if(!facial)
				splashed_user.apply_status_effect(/datum/status_effect/facial)
				if(splashed_user != user) // don't announce self-ejaculation (e.g. chastity overflow)
					splashed_user.visible_message(span_love("[splashed_user] takes a load on their face!"), span_love("I take a load on my face!"))
			else
				facial.refresh_cum()
		else
			var/datum/status_effect/facial/external/external = splashed_user.has_status_effect(/datum/status_effect/facial/external)
			if(!external)
				splashed_user.apply_status_effect(/datum/status_effect/facial/external)
				if(splashed_user != user) // don't announce self-ejaculation (e.g. chastity overflow)
					splashed_user.visible_message(span_love("[splashed_user] takes a load on their body!"), span_love("I take a load on my body!"))
			else
				external.refresh_cum()
		if(HAS_TRAIT(user, TRAIT_REDOLENT) && !HAS_TRAIT(splashed_user, TRAIT_REDOLENT))
			user.redolent_apply_contact_stink(splashed_user)
		modular_record_collar_receive_event(splashed_user, user)
	if(effective_target?.has_flaw(/datum/charflaw/addiction/lovefiend))
		effective_target.sate_addiction(/datum/charflaw/addiction/lovefiend)
	if(effective_target?.has_flaw(/datum/charflaw/addiction/baothamarked))
		effective_target.sate_addiction(/datum/charflaw/addiction/baothamarked)
	after_ejaculation()

/datum/sex_controller/proc/cum_into(oral = FALSE, mob/living/carbon/human/splashed_user = null, datum/sex_action/knot_action = null, knot_swap_roles = FALSE, mob/living/carbon/human/knot_btm = null, orifice = SEX_PART_NULL, skip_knot_try = FALSE, consume_charge = TRUE, source_part = SEX_PART_NULL, oral_extra_volume = null, subtle_implantation = FALSE, datum/sex_controller/driver = src)
	// splashed_user is the bottom receiving; for top-initiated actions it matches target, for riding/blowjob it is the rider/sucker while target may be null
	var/mob/living/carbon/human/effective_target = splashed_user || target
	if((orifice & SEX_PART_EARS) && !both_allow_aural_interactions(user, effective_target))
		return
	// Later bursts belong to an already completed climax.
	if(consume_charge && try_deny_panel_climax())
		return
	if((orifice & SEX_PART_TAIL_MAW) && !get_manticore_tail(effective_target))
		return
	if((source_part & SEX_PART_TAIL_MAW) && !get_manticore_tail(user))
		return
	if(oral)
		playsound_erp(user, pick(list('sound/misc/mat/mouthend (1).ogg','sound/misc/mat/mouthend (2).ogg')), 100, FALSE, extrarange = 0)
	else
		playsound_erp(user, 'sound/misc/mat/endin.ogg', 100, TRUE, extrarange = 0)
	if(!skip_knot_try && consume_charge && (knot_btm || (user != effective_target && !isnull(effective_target) && istype(effective_target))))
		knot_try(knot_action = knot_action, knot_swap_roles = knot_swap_roles, knot_btm = knot_btm || effective_target, driver = driver)
		if(knot_action?.knot_on_finish && !knot_action.uses_both_cocks)
			try_other_panel_knot(driver, knot_btm || effective_target)
	deliver_panel_climax(splashed_user, orifice, oral, driver, consume_charge, source_part, oral_extra_volume, subtle_implantation)
	after_ejaculation(consume_charge)
	if(consume_charge)
		after_intimate_climax(oral, splashed_user, driver)

/// Apply effects to this recipient without repeating the owner's climax for a second tie.
/datum/sex_controller/proc/deliver_panel_climax(mob/living/carbon/human/splashed_user, orifice, oral, datum/sex_controller/driver, consume_charge, source_part = SEX_PART_NULL, oral_extra_volume = null, subtle_implantation = FALSE)
	var/mob/living/carbon/human/effective_target = splashed_user || target
	log_combat(user, effective_target, "Came inside the target")
	deadite_sex_infect_attempt(user, effective_target)
	var/datum/sex_controller/receiver_sexcon = splashed_user?.sexcon
	var/ear_delivery = !oral && orifice == SEX_PART_EARS
	var/unoccupied_ear = ear_delivery && !receiver_sexcon?.second_ear_knot
	var/datum/sex_controller/received_knot = receiver_sexcon?.get_received_knot(user)
	var/is_receiver_actively_knotted_to_user = !!received_knot
	var/defer_leak = received_knot && (!ear_delivery || (received_knot.knotted_part_partner & SEX_PART_EARS))
	if(receiver_sexcon && (oral || (orifice & SEX_PART_TAIL_MAW) || !receiver_sexcon.knotted_status || is_receiver_actively_knotted_to_user || unoccupied_ear))
		var/status_type = !oral ? /datum/status_effect/facial/internal : /datum/status_effect/facial
		if(!oral && (orifice & SEX_PART_TAIL_MAW))
			status_type = /datum/status_effect/facial/internal/tailmaw
		else if(ear_delivery)
			status_type = /datum/status_effect/facial/internal/ears
		var/datum/status_effect/facial/splashed_type = splashed_user.has_status_effect(status_type)
		if(!splashed_type)
			splashed_user.apply_status_effect(status_type)
			if(oral)
				splashed_user.visible_message(span_love("[splashed_user] takes a load down their throat!"), span_love("I take a load down my throat!"))
			else
				var/message_range = (orifice & SEX_PART_EARS) && driver.do_subtle_action ? 1 : DEFAULT_MESSAGE_RANGE
				splashed_user.visible_message(span_love("[splashed_user] takes a load inside them!"), span_love("I take a load inside me!"), vision_distance = message_range)
		else
			splashed_type.refresh_cum()
			if(oral)
				to_chat(splashed_user, span_love("I take another load down my throat..."))
		if(oral && splashed_user.reagents) //cum fills hunger if taking it orally
			if(user.getorganslot(ORGAN_SLOT_PENIS) && !(source_part & SEX_PART_TAIL_MAW))
				add_oral_intake_reagent(splashed_user, /datum/reagent/erpjuice/cum, get_semen_volume(), repeat_intake = !!splashed_type, extra_volume = oral_extra_volume)
			else
				add_oral_intake_reagent(splashed_user, (source_part & SEX_PART_TAIL_MAW) ? get_tailmaw_fluid() : /datum/reagent/erpjuice/femcum, 2)
			apply_cum_consumed_buff(splashed_user)
		if(!oral)
			splashed_user.apply_beast_scent(user)
		var/user_redolent = HAS_TRAIT(user, TRAIT_REDOLENT)
		var/target_redolent = HAS_TRAIT(splashed_user, TRAIT_REDOLENT)
		if(user_redolent && !target_redolent)
			user.redolent_apply_contact_stink(splashed_user)
		else if(target_redolent && !user_redolent)
			splashed_user.redolent_apply_contact_stink(user)
		modular_record_collar_receive_event(splashed_user, user)
		if(!oral)
			if(consume_charge && ((orifice & SEX_PART_TAIL_MAW) || !defer_leak))
				apply_creampie_drip(splashed_user, orifice, use_long = get_production_testicle_size() > DEFAULT_TESTICLES_SIZE, added_duration = get_leakage_duration(), load_color = (source_part & SEX_PART_TAIL_MAW) ? null : get_testicle_load_color())
	if(consume_charge)
		modular_try_oviposit(splashed_user, orifice, subtle_implantation)
	if(effective_target?.has_flaw(/datum/charflaw/addiction/lovefiend))
		effective_target.sate_addiction(/datum/charflaw/addiction/lovefiend)
	if(effective_target?.has_flaw(/datum/charflaw/addiction/baothamarked))
		effective_target.sate_addiction(/datum/charflaw/addiction/baothamarked)
	if(!oral && (orifice & SEX_PART_TAIL_MAW) && !(source_part & SEX_PART_TAIL_MAW))
		user.try_impregnate(effective_target, SEX_PART_TAIL_MAW)

/mob/living/carbon/human/proc/apply_beast_scent(mob/living/carbon/human/source)
	switch(source?.dna?.species?.id)
		if("gnoll")
			has_gnoll_scent_this_round = TRUE
		if("werewolf")
			has_werewolf_scent_this_round = TRUE

/proc/apply_creampie_drip(mob/living/carbon/human/target, orifice, use_long = FALSE, added_duration = 60 SECONDS, load_color, silent = FALSE)
	if(!ishuman(target) || QDELETED(target) || !isnum(added_duration) || added_duration <= 0)
		return FALSE
	if((orifice & SEX_PART_EARS) && orifice != SEX_PART_EARS)
		apply_creampie_drip(target, SEX_PART_EARS, use_long, added_duration, load_color, silent)
		orifice &= ~SEX_PART_EARS
	var/ear_leak = orifice == SEX_PART_EARS
	var/normal_type = ear_leak ? /datum/status_effect/creampie_leak/ears : /datum/status_effect/creampie_leak
	var/long_type = ear_leak ? /datum/status_effect/creampie_leak/ears/long : /datum/status_effect/creampie_leak/long
	var/datum/status_effect/creampie_leak/existing = target.has_status_effect(long_type) || target.has_status_effect(normal_type)
	if(istype(existing))
		existing.sync_leak_clock()
		existing.orifice |= orifice
		existing.next_clothing_check = 0
		existing.load_color = load_color
		if(!silent)
			to_chat(target, span_love("I feel another warmth beginning to leak out of me."))
		existing.duration = world.time + min(max(existing.duration - world.time, 0) + added_duration, 60 MINUTES)
		if(!ear_leak)
			target.check_stuffed_input(TRUE)
		return existing
	var/datum/status_effect/creampie_leak/created = target.apply_status_effect(use_long ? long_type : normal_type, orifice, min(added_duration, 60 MINUTES), load_color, silent)
	if(istype(created) && !ear_leak)
		target.check_stuffed_input(TRUE)
	return created

/mob/living/carbon/human/proc/get_ear_leak()
	RETURN_TYPE(/datum/status_effect/creampie_leak/ears)
	return has_status_effect(/datum/status_effect/creampie_leak/ears/long) || has_status_effect(/datum/status_effect/creampie_leak/ears)

/// Announce the incoming flavor directly so every successful intake has feedback.
/datum/sex_controller/proc/add_oral_intake_reagent(mob/living/carbon/human/consumer, reagent_type, amount, repeat_intake = FALSE, extra_volume = null)
	if(!ishuman(consumer) || QDELETED(consumer) || !consumer.reagents)
		return FALSE
	if(!ispath(reagent_type, /datum/reagent/erpjuice) && !find_key_by_value(GLOB.tailmaw_fluid_options, reagent_type))
		return FALSE
	if(!isnum(amount) || amount <= 0)
		return FALSE
	var/load_color
	if(reagent_type == /datum/reagent/erpjuice/cum)
		load_color = get_testicle_load_color()
		// Burst callers divide one climax's allowance before the first delivery.
		if(isnull(extra_volume))
			extra_volume = get_oral_intake_extra_volume(repeat_intake)
		if(!isnum(extra_volume) || extra_volume < 0)
			return FALSE
		amount += extra_volume
	if(!consumer.reagents.add_reagent(reagent_type, amount, load_color ? list("load_color" = load_color) : null))
		return FALSE
	if(consumer.get_taste_sensitivity() <= 100)
		var/datum/reagent/fluid = reagent_type
		to_chat(consumer, span_info("I can taste [initial(fluid.taste_description)]."))
	return TRUE

/// Match the container bonus at one unit per twelve seconds, with a one-minute minimum.
/datum/sex_controller/proc/get_leakage_duration()
	return max(60 SECONDS, floor(get_oral_intake_extra_volume()) * (12 SECONDS))

/datum/sex_controller/proc/get_testicle_load_color()
	if(!ishuman(user) || QDELETED(user))
		return null
	var/obj/item/organ/testicles/testes = user.getorganslot(ORGAN_SLOT_TESTICLES)
	if(istype(testes))
		return GLOB.testicle_load_colors[testes.load_color]
	return null

/// Calculation-only size override; visible anatomy remains untouched.
/datum/sex_controller/proc/get_production_testicle_size()
	if(!ishuman(user) || QDELETED(user))
		return null
	if(is_species(user, /datum/species/dragon) || is_species(user, /datum/species/werewolf))
		return MAX_TESTICLES_SIZE
	var/obj/item/organ/testicles/testes = user.getorganslot(ORGAN_SLOT_TESTICLES)
	if(!istype(testes) || !isnum(testes.ball_size))
		return null
	return HAS_TRAIT(user, TRAIT_HIGH_SEED_PRODUCTION) ? MAX_TESTICLES_SIZE : testes.ball_size

/// Size-based bonus shared with container collection; oral repeats grant half the amount.
/datum/sex_controller/proc/get_oral_intake_extra_volume(repeat_intake = FALSE)
	var/production_size = get_production_testicle_size()
	if(!isnum(production_size))
		return 0
	var/extra_volume = 10
	switch(clamp(production_size, MIN_TESTICLES_SIZE, MAX_TESTICLES_SIZE))
		if(MIN_TESTICLES_SIZE)
			extra_volume = 5
		if(MAX_TESTICLES_SIZE)
			extra_volume = 30
	var/obj/item/bodypart/taur/taur_parts = user.get_taur_tail()
	if(istype(taur_parts) || is_species(user, /datum/species/dragon))
		extra_volume *= 1.5
	if(repeat_intake)
		extra_volume *= 0.5
	return extra_volume

/datum/sex_controller/proc/apply_cum_consumed_buff(mob/living/carbon/human/consumer)
	if(!consumer)
		return FALSE
	consumer.apply_status_effect(/datum/status_effect/buff/cum_consumed)
	return TRUE

/datum/sex_controller/proc/consume_oral_drips(mob/living/carbon/human/source, target_part)
	if(!source || !user || !source.sexcon)
		return FALSE

	var/datum/status_effect/creampie_leak/drip = source.has_status_effect(/datum/status_effect/creampie_leak/long)
	if(!drip)
		drip = source.has_status_effect(/datum/status_effect/creampie_leak)
	if(!drip || !(drip.orifice & target_part))
		return FALSE

	drip.sync_leak_clock()
	if(last_oral_drip_consume_time + 3 SECONDS > world.time)
		return FALSE
	last_oral_drip_consume_time = world.time

	var/datum/status_effect/facial/facial = user.has_status_effect(/datum/status_effect/facial)
	if(!facial)
		user.apply_status_effect(/datum/status_effect/facial)
	else
		facial.refresh_cum()

	if(user.reagents)
		var/drip_type = drip.contents_to_drip || /datum/reagent/erpjuice/cum
		user.reagents.add_reagent(drip_type, 1, drip.load_color ? list("load_color" = drip.load_color) : null)
	apply_cum_consumed_buff(user)

	user.visible_message(span_love("[user] laps up the fluids leaking from [source]!"), span_love("I lap up the fluids leaking from [source]!"))

	if(drip.duration <= world.time + 6 SECONDS)
		if(istype(drip, /datum/status_effect/creampie_leak/long))
			source.remove_status_effect(/datum/status_effect/creampie_leak/long)
		else
			source.remove_status_effect(/datum/status_effect/creampie_leak)
	else
		drip.duration -= 6 SECONDS
	return TRUE

/datum/status_effect/facial
	id = "facial"
	alert_type = null // don't show an alert on screen
	tick_interval = 12 MINUTES // use this time as our dry count down
	var/has_dried_up = FALSE // used as our dry status

/datum/status_effect/facial/internal
	id = "creampie"
	alert_type = null // don't show an alert on screen
	tick_interval = 7 MINUTES // use this time as our dry count down

/datum/status_effect/facial/internal/tailmaw
	id = "tailmaw_internal"

/datum/status_effect/facial/internal/ears
	id = "ear_internal"

/datum/status_effect/facial/external
	id = "cumshot"
	alert_type = null // don't show an alert on screen
	tick_interval = 10 MINUTES // use this time as our dry count down

/datum/status_effect/creampie_leak
	id = "creampie_leak"
	alert_type = null // don't show an alert on screen
	tick_interval = 12 SECONDS
	duration = 60 SECONDS
	var/contents_to_drip = /datum/reagent/erpjuice/cum
	var/load_color
	var/silent_on_apply = FALSE
	var/orifice = SEX_PART_NULL
	var/last_leak_clock
	var/coverage_zone = BODY_ZONE_PRECISE_GROIN
	var/next_clothing_check = 0
	var/clothing_allows_dripping = FALSE

/datum/status_effect/creampie_leak/on_creation(mob/living/new_owner, orifice_in = SEX_PART_NULL, added_duration = null, new_load_color, silent = FALSE)
	orifice = orifice_in
	load_color = new_load_color
	silent_on_apply = silent
	if(isnum(added_duration))
		duration = clamp(added_duration, 1, 60 MINUTES)
	last_leak_clock = world.time
	return ..(new_owner)

/// Advance the absolute expiry and next-drip clocks only while actual leakage is blocked.
/datum/status_effect/creampie_leak/proc/sync_leak_clock()
	var/elapsed = max(world.time - last_leak_clock, 0)
	last_leak_clock = world.time
	if(elapsed && !can_drip())
		duration += elapsed
		tick_interval += elapsed

/datum/status_effect/creampie_leak/process(wait)
	if(QDELETED(owner))
		qdel(src)
		return
	sync_leak_clock()
	return ..()

/datum/status_effect/creampie_leak/proc/can_drip(force_clothing_check = FALSE)
	if(QDELETED(owner) || !isturf(get_turf(owner)))
		return FALSE
	var/tailmaw_leaking = (orifice & SEX_PART_TAIL_MAW) && get_manticore_tail(owner)
	if(tailmaw_leaking || (coverage_zone == BODY_ZONE_PRECISE_GROIN && owner.sexcon?.bottom_exposed))
		return TRUE
	// Limit routine equipment scans; a real drip always requests a fresh check.
	if(force_clothing_check || world.time >= next_clothing_check)
		clothing_allows_dripping = get_location_accessible(owner, coverage_zone, skipundies = TRUE)
		next_clothing_check = world.time + 1 SECONDS
	return !!clothing_allows_dripping

/datum/status_effect/creampie_leak/long
	id = "creampie_leak_long"
	alert_type = null // don't show an alert on screen
	tick_interval = 12 SECONDS
	duration = 120 SECONDS

/datum/status_effect/creampie_leak/ears
	id = "creampie_leak_ears"
	coverage_zone = BODY_ZONE_PRECISE_EARS

/datum/status_effect/creampie_leak/ears/long
	id = "creampie_leak_ears_long"
	duration = 120 SECONDS

/datum/status_effect/facial/on_apply()
	RegisterSignal(owner, list(COMSIG_COMPONENT_CLEAN_ACT, COMSIG_COMPONENT_CLEAN_FACE_ACT),PROC_REF(clean_up))
	has_dried_up = FALSE
	return ..()

/datum/status_effect/facial/on_remove()
	UnregisterSignal(owner, list(COMSIG_COMPONENT_CLEAN_ACT, COMSIG_COMPONENT_CLEAN_FACE_ACT))
	return ..()

/datum/status_effect/facial/tick()
	has_dried_up = TRUE

/datum/status_effect/facial/proc/refresh_cum()
	has_dried_up = FALSE
	tick_interval = world.time + initial(tick_interval)

///Callback to remove pearl necklace
/datum/status_effect/facial/proc/clean_up(datum/source, strength)
	if(strength >= CLEAN_WEAK && !QDELETED(owner))
		if(!owner.has_stress_event(/datum/stressevent/bathcleaned))
			to_chat(owner, span_notice("I feel much cleaner now!"))
			owner.add_stress(/datum/stressevent/bathcleaned)
		owner.remove_status_effect(src)

/datum/status_effect/creampie_leak/on_apply()
	RegisterSignal(owner, COMSIG_COMPONENT_CLEAN_ACT, PROC_REF(clean_up))
	if(!silent_on_apply)
		to_chat(owner, span_love("I feel a warmth beginning to leak out of me."))
	return ..()

/datum/status_effect/creampie_leak/on_remove()
	UnregisterSignal(owner, COMSIG_COMPONENT_CLEAN_ACT)
	return ..()

/datum/status_effect/creampie_leak/proc/clean_up(datum/source, strength)
	if(strength >= CLEAN_WEAK && !QDELETED(owner))
		to_chat(owner, span_notice("I feel much cleaner now."))
		owner.remove_status_effect(src)

/datum/status_effect/creampie_leak/tick()
	if(!can_drip(TRUE))
		return
	var/cur_loc = get_turf(owner)
	if(!cur_loc || !isturf(cur_loc))
		return
	playsound(owner, pick('sound/misc/bleed (1).ogg', 'sound/misc/bleed (2).ogg', 'sound/misc/bleed (3).ogg'), 20, TRUE, -2, ignore_walls = FALSE)
	spill_floor_fluid(cur_loc, contents_to_drip, 1, load_color = load_color)

/datum/sex_controller/proc/ejaculate(climax_part = SEX_PART_NULL, subtle = FALSE, mob/living/carbon/human/knot_partner = null)
	var/from_tailmaw = get_manticore_tail(user) && ((climax_part & SEX_PART_TAIL_MAW) || (!user.getorganslot(ORGAN_SLOT_TESTICLES) && !user.getorganslot(ORGAN_SLOT_VAGINA)))
	var/datum/sex_controller/tie = get_outgoing_knot(knot_partner) || src
	var/mob/living/carbon/human/recipient = tie.knotted_recipient
	if(tie.knotted_status == KNOTTED_AS_TOP && recipient)
		var/datum/sex_partner_panel/tied_panel = LAZYACCESS(partner_panels, recipient)
		subtle = subtle || (tied_panel ? tied_panel.do_subtle_action : tie.knot_subtle)
	if(try_resist_orgasm(subtle))
		return
	SEND_SIGNAL(user, COMSIG_MOB_EJACULATED)
	log_combat(user, user, "Ejaculated")
	if(!from_tailmaw && modular_try_handle_chastity_ejaculation(subtle))
		return
	if((tie.knotted_part_partner & SEX_PART_EARS) && !both_allow_aural_interactions(tie.knotted_owner, recipient))
		tie.knot_exit()
		recipient = null
	if(!from_tailmaw && user.getorganslot(ORGAN_SLOT_PENIS) && tie.knotted_status == KNOTTED_AS_TOP && tie.knotted_owner == user && ishuman(recipient) && !QDELETED(recipient) && recipient?.sexcon)
		var/orifice = tie.knotted_part_partner
		var/is_oral_knot = (orifice & SEX_PART_JAWS) != SEX_PART_NULL
		var/knotted_climax_msg = is_oral_knot ? "[user] climaxes down [recipient]'s throat!" : "[user] climaxes deep inside [recipient]!"
		user.visible_message(span_love(knotted_climax_msg), vision_distance = (subtle ? 1 : DEFAULT_MESSAGE_RANGE))
		//Rolls impreg on deep climax in relevant scenarios
		if(!is_oral_knot)
			if(orifice & SEX_PART_CUNT)
				user.try_impregnate(recipient)
			else if((orifice & SEX_PART_ANUS) && HAS_TRAIT(recipient, TRAIT_BAOTHA_FERTILITY_BOON) && !recipient.getorganslot(ORGAN_SLOT_VAGINA))
				user.try_impregnate(recipient)
			else if((orifice & SEX_PART_ANUS) && HAS_TRAIT(recipient, TRAIT_OVERLY_FERTILE) && !recipient.getorganslot(ORGAN_SLOT_VAGINA))
				user.try_impregnate(recipient)
		cum_into(oral = is_oral_knot, splashed_user = recipient, orifice = orifice, skip_knot_try = TRUE, subtle_implantation = is_oral_knot && subtle)
		return
	var/climax_msg = "[user] makes a mess!"
	var/modular_climax_msg = from_tailmaw ? null : modular_get_chastity_climax_message(climax_msg)
	if(istext(modular_climax_msg) && modular_climax_msg != climax_msg)
		user.chastity_visible_message(span_love(modular_climax_msg), vision_distance = (subtle ? 1 : DEFAULT_MESSAGE_RANGE))
	else
		user.visible_message(span_love(climax_msg), vision_distance = (subtle ? 1 : DEFAULT_MESSAGE_RANGE))
	playsound(user, 'sound/misc/mat/endout.ogg', subtle ? 12 : 50, TRUE, ignore_walls = FALSE)
	var/semen_vol = get_semen_volume()
	var/do_big_puddle = get_production_testicle_size() > DEFAULT_TESTICLES_SIZE
	modular_lay_eggs_on_climax()
	after_ejaculation()

	var/cur_loc = get_turf(user)
	if(!cur_loc || !isturf(cur_loc))
		return
	if(from_tailmaw || (!user.getorganslot(ORGAN_SLOT_PENIS) && user.getorganslot(ORGAN_SLOT_VAGINA)))
		spill_floor_fluid(cur_loc, from_tailmaw ? get_tailmaw_fluid() : /datum/reagent/erpjuice/femcum, 1, do_big_puddle)
	else
		spill_floor_fluid(cur_loc, /datum/reagent/erpjuice/cum, semen_vol + floor(get_oral_intake_extra_volume()), do_big_puddle, get_testicle_load_color())

/datum/sex_controller/proc/ejaculate_container(obj/item/reagent_containers/glass/C)
	if(try_resist_orgasm())
		return
	if(C && istype(C))
		log_combat(user, user, "Ejaculated into a container")
		user.visible_message(span_love("[user] spills into [C]!"))
		playsound_erp(user, 'sound/misc/mat/endout.ogg', 50, TRUE, extrarange = 0)
		if(user.getorganslot(ORGAN_SLOT_PENIS))
			var/load_color = get_testicle_load_color()
			C.reagents.add_reagent(/datum/reagent/erpjuice/cum, get_semen_volume() + floor(get_oral_intake_extra_volume()), load_color ? list("load_color" = load_color) : null)
		else
			C.reagents.add_reagent(/datum/reagent/erpjuice/femcum, 2)
	after_ejaculation()

/datum/sex_controller/proc/get_semen_volume()
	var/production_size = get_production_testicle_size()
	if(!isnum(production_size))
		return 0
	var/volume
	switch(production_size)
		if(MIN_TESTICLES_SIZE)
			volume = 2
		if(MAX_TESTICLES_SIZE)
			volume = 4
		else
			volume = 3

	var/obj/item/organ/penis/shaft = user.getorganslot(ORGAN_SLOT_PENIS)
	if(shaft?.penis_type in list(PENIS_TYPE_KNOTTED, PENIS_TYPE_EQUINE, PENIS_TYPE_EQUINE_KNOTTED, PENIS_TYPE_TAPERED_KNOTTED, PENIS_TYPE_TAPERED_DOUBLE_KNOTTED, PENIS_TYPE_BARBED_KNOTTED))
		volume += 1

	if(HAS_TRAIT(user, TRAIT_GOODLOVER))
		volume *= 1.5
	if(HAS_TRAIT(user, TRAIT_BIGGUY))
		volume *= 1.5
	if(is_species(user, /datum/species/gnoll))
		volume *= 1.5
	return floor(volume)

/datum/sex_controller/proc/get_load_bursts()
	switch(get_semen_volume())
		if(3, 4)
			. = 2
		if(5, 6)
			. = 3
		if(7, 8)
			. = 4
		if(9 to INFINITY)
			. = 5
		else
			. = 1
	var/obj/item/organ/penis/pintle = user.getorganslot(ORGAN_SLOT_PENIS)
	if(pintle?.is_massive())
		. += MASSIVE_PENIS_EXTRA_LOAD_BURSTS

/datum/sex_controller/proc/get_max_loads()
	if(!ishuman(user) || QDELETED(user))
		return 0
	var/con = user.STACON
	var/minimum_loads = 3
	var/production_size = get_production_testicle_size()
	if(isnum(production_size))
		switch(production_size)
			if(MIN_TESTICLES_SIZE)
				minimum_loads = 2
			if(MAX_TESTICLES_SIZE)
				minimum_loads = 4
	var/loads = minimum_loads + floor(clamp((con - 10) * 2, 0, 99) / 2)
	if(HAS_TRAIT(user, TRAIT_GOODLOVER))
		loads *= 1.5
	if(HAS_TRAIT(user, TRAIT_BIGGUY))
		loads *= 1.5
	if(is_species(user, /datum/species/gnoll))
		loads *= 1.5
	return floor(loads)

/// Returns the max charge based on dynamic load count
/datum/sex_controller/proc/get_max_charge()
	return get_max_loads() * CHARGE_FOR_CLIMAX

/// Account pairings are kept in memory for this round only; nothing is saved to disk.
GLOBAL_LIST_EMPTY(panel_triumph_pairs)
GLOBAL_LIST_EMPTY(panel_triumph_received)

/// Shared reward for each eligible pairing, independently capped for each player.
/datum/sex_controller/proc/reward_panel_climax(mob/living/carbon/human/partner)
	if(QDELETED(user) || QDELETED(partner) || user == partner)
		return
	if(!user.client || !partner.client || !user.ckey || !partner.ckey || user.ckey == partner.ckey)
		return
	var/pair_key = sorttext(user.ckey, partner.ckey) > 0 ? "[user.ckey]:[partner.ckey]" : "[partner.ckey]:[user.ckey]"
	if(GLOB.panel_triumph_pairs[pair_key])
		return
	// Claim the pair before awarding either player, including when both climax together.
	GLOB.panel_triumph_pairs[pair_key] = TRUE
	// Each player has their own cap; a capped partner does not block the other's reward.
	for(var/mob/living/carbon/human/recipient in list(user, partner))
		var/received = GLOB.panel_triumph_received[recipient.ckey]
		if(isnull(received))
			received = 0
		if(received >= 3)
			continue
		GLOB.panel_triumph_received[recipient.ckey] = received + 1
		recipient.adjust_triumphs(1, earned = TRUE)

/// Stop tracking immediately on cancellation, completion or controller deletion.
/datum/sex_controller/proc/get_participating_panel_actions()
	var/list/active_actions = panel_triumph_actions ? panel_triumph_actions.Copy() : list()
	active_actions |= get_outgoing_panel_actions()
	return active_actions

/datum/sex_controller/proc/clear_panel_triumph_action()
	if(ishuman(panel_triumph_target) && !QDELETED(panel_triumph_target) && panel_triumph_target.sexcon)
		LAZYREMOVE(panel_triumph_target.sexcon.panel_triumph_actions, src)
	panel_triumph_target = null

/// A selected target alone does not qualify; require a live partnered action.
/datum/sex_controller/proc/has_partnered_vice_action()
	if(!ishuman(user) || QDELETED(user))
		return FALSE
	if(current_action && length(get_outgoing_panel_actions()) == 1)
		var/datum/sex_action/own_action = SEX_ACTION(current_action)
		if(istype(own_action) && own_action.solo)
			return FALSE
	var/list/active_actions = get_participating_panel_actions()
	for(var/datum/sex_controller/action_controller in active_actions)
		if(QDELETED(action_controller))
			continue
		action_controller.expire_panel_action()
		if(!action_controller.current_action || action_controller.desire_stop)
			continue
		var/mob/living/carbon/human/actor = action_controller.user
		var/mob/living/carbon/human/recipient = action_controller.panel_triumph_target
		if(!ishuman(actor) || QDELETED(actor) || !ishuman(recipient) || QDELETED(recipient) || actor == recipient || !action_controller.is_owned_panel_action() || action_controller.target != recipient)
			continue
		if(user != actor && user != recipient)
			continue
		var/mob/living/carbon/human/partner = user == actor ? recipient : actor
		if(!partner.client)
			continue
		var/datum/sex_action/action = SEX_ACTION(action_controller.current_action)
		if(!istype(action) || action.solo)
			continue
		if(action_controller.can_perform_action(action_controller.current_action, actor.erp_panel_incapacitated()))
			return TRUE
	return FALSE

/// A climax qualifies while participating in a valid partnered panel action, regardless of its cause.
/datum/sex_controller/proc/reward_active_panel_climax()
	var/list/active_actions = get_participating_panel_actions()
	for(var/datum/sex_controller/action_controller in active_actions)
		if(QDELETED(action_controller) || !action_controller.current_action || action_controller.desire_stop)
			continue
		var/mob/living/carbon/human/actor = action_controller.user
		var/mob/living/carbon/human/recipient = action_controller.panel_triumph_target
		if(QDELETED(actor) || QDELETED(recipient) || action_controller.target != recipient)
			continue
		if(user != actor && user != recipient)
			continue
		if(!action_controller.can_perform_action(action_controller.current_action, actor.erp_panel_incapacitated()))
			continue
		reward_panel_climax(user == actor ? recipient : actor)

/datum/sex_controller/proc/after_ejaculation(consume_charge = TRUE)
	user.remove_stress(/datum/stressevent/denied_release)
	set_arousal(40)
	if(consume_charge)
		adjust_charge(-CHARGE_FOR_CLIMAX)
	else
		to_chat(user, span_love("<i>Spurt!</i>"))
	if(user.has_status_effect(/datum/status_effect/debuff/false_sensation))
		to_chat(user, span_warning("Not enough..."))
	else
		if(user.has_flaw(/datum/charflaw/addiction/lovefiend))
			user.sate_addiction(/datum/charflaw/addiction/lovefiend)
		if(user.has_flaw(/datum/charflaw/addiction/baothamarked))
			user.sate_addiction(/datum/charflaw/addiction/baothamarked)
	user.add_stress(/datum/stressevent/cumok)
	user.emote_erp("sexmoanhvy")
	user.playsound_local(user, 'sound/misc/mat/end.ogg', 100)
	var/datum/charflaw/weak_heart/heart_flaw = user.get_flaw(/datum/charflaw/weak_heart)
	heart_flaw?.climax_strain(user)
	try_xylix_confetti_climax()
	last_ejaculation_time = world.time
	if(consume_charge)
		reward_active_panel_climax()
	record_round_statistic(STATS_PLEASURES)

/datum/sex_controller/proc/try_xylix_confetti_climax()
	if(user?.patron?.type != /datum/patron/divine/xylix)
		return
	if(user.get_skill_level(/datum/skill/magic/holy) < SKILL_LEVEL_NOVICE)
		return
	var/trigger_chance = user.has_status_effect(/datum/status_effect/debuff/emberwine) ? 10 : 5
	if(!prob(trigger_chance))
		return
	var/turf/center = get_turf(user)
	if(!center)
		return
	playsound_erp(user, 'sound/misc/xylixconfetti.ogg', 50, TRUE, extrarange = 0)
	if(user.has_status_effect(/datum/status_effect/debuff/emberwine))
		for(var/turf/T in RANGE_TURFS(1, center))
			new /obj/effect/decal/cleanable/confetti/xylix(T)
		return

	var/turf/front = get_step(center, user.dir)
	if(!front)
		front = center
	var/left_dir = turn(user.dir, 90)
	var/right_dir = turn(user.dir, -90)
	var/turf/left = get_step(front, left_dir)
	var/turf/right = get_step(front, right_dir)
	new /obj/effect/decal/cleanable/confetti/xylix(front)
	if(left)
		new /obj/effect/decal/cleanable/confetti/xylix(left)
	if(right)
		new /obj/effect/decal/cleanable/confetti/xylix(right)

/datum/sex_controller/proc/after_intimate_climax(oral, mob/living/carbon/human/climax_target = null, datum/sex_controller/driver = src)
	var/mob/living/carbon/human/effective_target = climax_target || target
	if(user == effective_target || isnull(effective_target) || !istype(effective_target) || QDELETED(effective_target))
		return
	var/user_goodlover = HAS_TRAIT(user, TRAIT_GOODLOVER)
	var/target_goodlover = HAS_TRAIT(effective_target, TRAIT_GOODLOVER)
	if(!oral)
		if(target_goodlover)
			if(!user.mob_timers["cumtri"])
				user.mob_timers["cumtri"] = world.time
				user.adjust_triumphs(1, earned = TRUE)
				to_chat(user, span_love("Our loving is a true TRIUMPH!"))
		if(user_goodlover)
			if(!effective_target.mob_timers["cumtri"])
				effective_target.mob_timers["cumtri"] = world.time
				effective_target.adjust_triumphs(1, earned = TRUE)
				to_chat(effective_target, span_love("Our loving is a true TRIUMPH!"))
	var/user_beautiful = HAS_TRAIT(user, TRAIT_BEAUTIFUL)
	var/user_ugly = HAS_TRAIT(user, TRAIT_UNSEEMLY) || HAS_TRAIT(user, TRAIT_DISFIGURED)
	var/target_beautiful = HAS_TRAIT(effective_target, TRAIT_BEAUTIFUL)
	var/target_ugly = HAS_TRAIT(effective_target, TRAIT_UNSEEMLY) || HAS_TRAIT(effective_target, TRAIT_DISFIGURED)
	if(user_ugly && target_ugly || user_beautiful && target_beautiful) // both are ugly/beautiful, add made love buff
		user.add_stress(/datum/stressevent/cummax)
		effective_target.add_stress(/datum/stressevent/cummax)
	else // one of them is ugly, add debuff to non-ugly character
		if(target_ugly && !user_ugly && !user_goodlover) // good lover are immune to ugly characters
			if(user_beautiful) // stress event last longer
				user.add_stress(/datum/stressevent/unseemly_made_love/beautiful)
			else
				user.add_stress(/datum/stressevent/unseemly_made_love)
			effective_target.add_stress(/datum/stressevent/cummax)
		if(user_ugly && !target_ugly && !target_goodlover) // good lover are immune to ugly characters
			if(target_beautiful) // stress event last longer
				effective_target.add_stress(/datum/stressevent/unseemly_made_love/beautiful)
			else
				effective_target.add_stress(/datum/stressevent/unseemly_made_love)
			user.add_stress(/datum/stressevent/cummax)
	if(!oral && driver.force >= SEX_FORCE_HIGH && (user.has_flaw(/datum/charflaw/addiction/sadist) || effective_target.has_flaw(/datum/charflaw/addiction/masochist)))
		// Original call retained for rollback; use a softer critical pain sound for quirk holders while retaining vice satisfaction.
		// effective_target.emote("paincrit", forced = TRUE) // this satiates the sadomasochists in range
		effective_target.panel_pain_emote("paincrit", forced = TRUE)
	if(ishuman(user) && ishuman(effective_target) && user.client && effective_target.client)
		eora_register_consensual_pair(user, effective_target)

/datum/sex_controller/proc/just_ejaculated()
	return (last_ejaculation_time + 2 SECONDS >= world.time)

/datum/sex_controller/proc/set_charge(amount)
	var/empty = (charge < CHARGE_FOR_CLIMAX)
	charge = clamp(amount, 0, get_max_charge())
	var/after_empty = (charge < CHARGE_FOR_CLIMAX)
	if(empty && !after_empty)
		to_chat(user, span_notice("I feel like I'm not so spent anymore"))
	if(!empty && after_empty)
		to_chat(user, span_notice("I'm spent!"))

/datum/sex_controller/proc/adjust_charge(amount)
	set_charge(charge + amount)

/datum/sex_controller/proc/handle_charge(dt)
	var/has_lovefiend = user.has_flaw(/datum/charflaw/addiction/lovefiend)
	var/recharge_multiplier = has_lovefiend ? 2 : 1
	if(HAS_TRAIT(user, TRAIT_QUICK_SEED_RECOVERY))
		recharge_multiplier = 4
	adjust_charge(dt * CHARGE_RECHARGE_RATE * recharge_multiplier)
	if(is_spent())
		if(arousal > 60)
			to_chat(user, span_warning("I'm too spent!"))
			adjust_arousal(-20)
		adjust_arousal(-dt * SPENT_AROUSAL_RATE * (has_lovefiend ? 2 : 1))

/datum/sex_controller/proc/set_arousal(amount)
	if(amount > arousal)
		last_arousal_increase_time = world.time
	arousal = clamp(amount, 0, MAX_AROUSAL)
	update_panel_arousal()
	update_pink_screen()
	update_erect_state()

/datum/sex_controller/proc/try_apply_false_sensation()
	if(!user.has_flaw(/datum/charflaw/addiction/lovefiend) && !user.has_flaw(/datum/charflaw/addiction/baothamarked))
		return
	if(!user.has_status_effect(/datum/status_effect/debuff/false_sensation)) // So chat isn't spammed
		to_chat(user, span_warning("My arousal is hollow and false. It won't sate my urges."))
	user.apply_status_effect(/datum/status_effect/debuff/false_sensation)

/datum/sex_controller/proc/update_erect_state()
	var/obj/item/organ/penis/penis = user.getorganslot(ORGAN_SLOT_PENIS)

	if(user.mind)
		var/datum/antagonist/werewolf/W = user.mind.has_antag_datum(/datum/antagonist/werewolf/)
		if(W && W.transformed == TRUE)
			user.regenerate_icons()

	if(penis && hascall(penis, "update_erect_state"))
		penis.update_erect_state()
	user.update_gnoll_pintle_overlay()
	var/obj/item/organ/tail/manticore/tail = get_manticore_tail(user)
	tail?.update_maw_state()
	// The oviduct reads arousal directly; the body cache detects sprite changes.
	var/obj/item/organ/vagina/vagina = user.getorganslot(ORGAN_SLOT_VAGINA)
	if(vagina?.accessory_type == /datum/sprite_accessory/vagina/bee_tail)
		user.update_body_parts()

/datum/sex_controller/proc/should_show_species_pintle()
	if(hide_pintle_visuals || has_chastity_penis() || !user.getorganslot(ORGAN_SLOT_PENIS))
		return FALSE
	return manual_arousal == SEX_MANUAL_AROUSAL_PARTIAL || manual_arousal == SEX_MANUAL_AROUSAL_FULL || (manual_arousal == SEX_MANUAL_AROUSAL_DEFAULT && arousal >= 10)

/datum/sex_controller/proc/update_exposure()
	user.regenerate_icons()

/datum/sex_controller/proc/adjust_arousal(amount, apply_sensitivity = TRUE)
	if(amount > 0 && apply_sensitivity)
		if(HAS_TRAIT(user, TRAIT_HEIGHTENED_SENSITIVITY))
			amount *= 4
		else if(HAS_TRAIT(user, TRAIT_DULLED_SENSITIVITY))
			amount *= 0.5
	if(aphrodisiac > 1 && amount > 0)
		set_arousal(arousal + (amount * aphrodisiac))
	else set_arousal(arousal + amount)

/datum/sex_controller/proc/perform_deepthroat_oxyloss(mob/living/carbon/human/action_target, oxyloss_amt)
	var/oxyloss_multiplier = 0
	switch(force)
		if(SEX_FORCE_LOW)
			oxyloss_multiplier = 0
		if(SEX_FORCE_MID)
			oxyloss_multiplier = 0
		if(SEX_FORCE_HIGH)
			oxyloss_multiplier = 1.0
		if(SEX_FORCE_EXTREME)
			oxyloss_multiplier = 2.0
		if(SEX_FORCE_LUDICROUS)
			oxyloss_multiplier = 3.0
	oxyloss_amt *= oxyloss_multiplier
	if(oxyloss_amt <= 0)
		return
	action_target.adjust_panel_oxygen_loss(oxyloss_amt, src)

/datum/sex_controller/proc/notify_breathplay_safety(mob/living/carbon/human/recipient)
	if(breathplay_safety_notice_shown || !current_action || desire_stop || target != recipient || user == recipient || QDELETED(user))
		return
	breathplay_safety_notice_shown = TRUE
	to_chat(user, span_love("<i>They can survive the lack of air even if they pass out. Once I let them breathe again, they should come round.</i>"))

/// Apply panel resistance and cap before the ordinary oxygen health update.
/mob/living/carbon/human/proc/adjust_panel_oxygen_loss(amount, datum/sex_controller/action_controller, use_damage_event = FALSE, datum/sex_controller/notice_controller = action_controller)
	if(amount > 0 && HAS_TRAIT(src, TRAIT_RESILIENT_LOVER))
		amount /= 3
	var/oxygen_before
	if(amount > 0 && HAS_TRAIT(src, TRAIT_PANEL_OXYGEN_SAFETY))
		// These bodies skip the normal passive oxygen recovery used when the action ends.
		var/list/species_traits = dna?.species?.species_traits
		if((species_traits && (NOBLOOD in species_traits)) || HAS_TRAIT(src, TRAIT_BLOODLOSS_IMMUNE) || HAS_TRAIT(src, TRAIT_NO_BLOODLOSS_EFFECTS))
			return FALSE
		oxygen_before = getOxyLoss()
		var/oxygen_cap = maxHealth + 50
		var/damage_multiplier = CONFIG_GET(number/damage_multiplier)
		if(use_damage_event && dna?.species)
			// Match the additional scaling in the species' OXY damage event.
			damage_multiplier *= max(0, 1 - dna.species.armor / 100)
			damage_multiplier *= max(0, 1 - physiology.damage_resistance / 100) * physiology.oxy_mod
		if(damage_multiplier > 0)
			// The health calculation uses maxHealth - oxygen loss when oxygen is the worst damage.
			amount = min(amount, max(0, oxygen_cap - oxygen_before) / damage_multiplier)
		if(amount <= 0)
			// A second active action can maintain an existing hold even at the damage cap.
			if(!QDELETED(action_controller) && round(oxygen_before - oxygen_cap, DAMAGE_PRECISION) == 0 && holds_panel_oxygen_crit())
				record_panel_oxygen_session(action_controller, use_damage_event)
			return FALSE
		if(damage_multiplier > 0 && stat != DEAD && !(status_flags & GODMODE) && !QDELETED(notice_controller))
			notice_controller.notify_breathplay_safety(src)
	var/result = use_damage_event ? apply_damage(amount, OXY) : adjustOxyLoss(amount)
	if(!isnull(oxygen_before) && getOxyLoss() > oxygen_before && panel_oxygen_at_critical_level())
		record_panel_oxygen_session(action_controller, use_damage_event)
	return result

/mob/living/carbon/human/proc/record_panel_oxygen_session(datum/sex_controller/controller, extreme_hit)
	if(QDELETED(controller) || QDELETED(sexcon) || stat == DEAD)
		return
	LAZYINITLIST(sexcon.panel_oxygen_crit_sessions)
	var/datum/weakref/source = WEAKREF(controller)
	var/list/session = sexcon.panel_oxygen_crit_sessions[source]
	var/required_force = extreme_hit ? SEX_FORCE_LUDICROUS : SEX_FORCE_HIGH
	if(session && session["id"] == controller.panel_action_session)
		session["force"] = min(session["force"], required_force)
		return
	sexcon.panel_oxygen_crit_sessions[source] = list("id" = controller.panel_action_session, "force" = required_force)

/mob/living/carbon/human/proc/panel_oxygen_at_critical_level()
	return round(maxHealth - getOxyLoss(), DAMAGE_PRECISION) <= HEALTH_THRESHOLD_FULLCRIT

/// Healing can clear the hold even when the caller defers the health update.
/mob/living/carbon/human/proc/clear_ended_panel_oxygen_crit()
	if(length(sexcon?.panel_oxygen_crit_sessions) && (stat == DEAD || !panel_oxygen_at_critical_level()))
		sexcon.panel_oxygen_crit_sessions = null

/// Pause passive oxygen recovery and crit deterioration while the damaging session is active.
/mob/living/carbon/human/proc/holds_panel_oxygen_crit()
	var/list/sessions = sexcon?.panel_oxygen_crit_sessions
	if(!length(sessions))
		return FALSE
	if(stat == DEAD || !panel_oxygen_at_critical_level() || !HAS_TRAIT(src, TRAIT_PANEL_OXYGEN_SAFETY))
		sexcon.panel_oxygen_crit_sessions = null
		return FALSE
	for(var/index = length(sessions), index >= 1, index--)
		var/datum/weakref/source = sessions[index]
		var/datum/sex_controller/controller = source.resolve()
		var/list/session = sessions[source]
		if(!QDELETED(controller) && (controller.target == src || controller.user == src) && controller.force >= session["force"] \
			&& world.time < controller.panel_action_deadline && controller.panel_action_still_active(session["id"]) \
			&& controller.user.stat == CONSCIOUS && controller.panel_switch_pair_available() \
			&& (session["force"] < SEX_FORCE_LUDICROUS || controller.can_deal_extreme_panel_oxygen(src)))
			return TRUE
		sessions.Cut(index, index + 1)
	sexcon.panel_oxygen_crit_sessions = null
	return FALSE

/// Apply magical protection and any Resilient Lover reduction before panel brute damage.
/mob/living/carbon/human/proc/apply_panel_brute_damage(amount, zone, apply_resilient_lover = TRUE)
	if(amount <= 0)
		return apply_damage(amount, BRUTE, zone)
	if(apply_resilient_lover && HAS_TRAIT(src, TRAIT_RESILIENT_LOVER))
		amount /= 3
	if(check_mage_armor())
		to_chat(src, span_boldwarning("My mage armor absorbs the hit and dissipates!"))
		return FALSE

	var/obj/item/clothing/ring/fate_weaver/weaver = wear_ring
	if(!istype(weaver))
		weaver = gloves
	if(istype(weaver) && !QDELETED(weaver) && weaver.loc == src && !weaver.obj_broken && weaver.obj_integrity > 0)
		var/covered_zone = zone
		if(isbodypart(zone))
			var/obj/item/bodypart/part = zone
			covered_zone = part.body_zone
		if(!covered_zone || zone2covered(covered_zone, weaver.body_parts_covered_dynamic))
			var/blunt_rating = clamp(weaver.armor.getRating("blunt"), 0, 100)
			if(blunt_rating)
				// Use combat's blunt integrity wear without triggering unrelated combat effects.
				weaver.take_damage(amount * (1 - blunt_rating / 200), damage_flag = "blunt", sound_effect = FALSE, armor_penetration = 100)
				amount *= 1 - blunt_rating / 100
	return apply_damage(amount, BRUTE, zone)

/// Suppress panel pain text without changing combat messages or damage flashes.
/mob/living/carbon/human/proc/show_panel_pain_message(message, visible = FALSE, respect_quirk = TRUE)
	if(respect_quirk && HAS_TRAIT(src, TRAIT_RESILIENT_LOVER))
		return
	if(visible)
		return visible_message(message)
	return to_chat(src, message)

/// Keep ordinary panel emotes; substitute only the quirk holder's critical pain sound.
/mob/living/carbon/human/proc/panel_pain_emote(emote_name, forced = FALSE)
	if(emote_name == "paincrit" && HAS_TRAIT(src, TRAIT_RESILIENT_LOVER))
		return emote("resilientlovergroan", forced = forced)
	return emote(emote_name, forced = forced)

/// Inherit paincrit's successful-emote vice satisfaction, audience and eligibility unchanged.
/// Its original audio-only presentation also avoids adding another chat message.
/datum/emote/living/paincrit/resilientlover
	key = "resilientlovergroan"
	key_third_person = ""

/datum/emote/living/paincrit/resilientlover/can_run_emote(mob/user, status_check = TRUE, intentional = FALSE)
	if(intentional || !HAS_TRAIT(user, TRAIT_RESILIENT_LOVER))
		return FALSE
	return ..()

/datum/emote/living/paincrit/resilientlover/get_sound(mob/user)
	// Use the normal groan lookup, including the character's voice and muffling rules.
	for(var/datum/emote/living/groan/groan_emote in GLOB.emote_list["groan"])
		return groan_emote.get_sound(user)

/// Used by tiny penises to halve target arousal gain while doubling the users
/datum/sex_controller/proc/get_penis_size_arousal_multiplier(mob/living/carbon/human/action_target)
	if(!current_action || (action_target != user && action_target != target))
		return 1
	var/datum/sex_action/action = SEX_ACTION(current_action)
	if(!action)
		return 1
	var/multiplier = 1
	if((action.user_sex_part & SEX_PART_COCK) || (user == target && (action.target_sex_part & SEX_PART_COCK)))
		var/obj/item/organ/penis/user_penis = user.getorganslot(ORGAN_SLOT_PENIS)
		if(user_penis)
			multiplier *= user_penis.get_size_arousal_multiplier(action_target)
	if(target != user && (action.target_sex_part & SEX_PART_COCK))
		var/obj/item/organ/penis/target_penis = target?.getorganslot(ORGAN_SLOT_PENIS)
		if(target_penis)
			multiplier *= target_penis.get_size_arousal_multiplier(action_target)
	return multiplier

/datum/sex_controller/proc/perform_sex_action(mob/living/carbon/human/action_target, arousal_amt, pain_amt, giving, obj/item/organ/penis/involved_penis = null, apply_sensitivity = TRUE, datum/sex_controller/driver = src)
	if(HAS_TRAIT(user, TRAIT_GOODLOVER))
		arousal_amt *= 1.5
		if(prob(10))
			var/list/lover_list = list("This feels so good!","I am in heaven!","This is too good to be possible!","I can't stop, too good!")
			switch(action_target.patron?.type)
				if(/datum/patron/old_god)
					lover_list += "By PSYDON!"
				if(/datum/patron/inhumen/zizo)
					lover_list += "By ZIZO!"
				if(/datum/patron/inhumen/graggar)
					lover_list += "By GRAGGAR!"
				if(/datum/patron/inhumen/matthios)
					lover_list += "By MATTHIOS!"
				if(/datum/patron/inhumen/baotha)
					lover_list += "By BAOTHA!"
				else
					lover_list += "By the ten!"
			to_chat(action_target, span_love(pick(lover_list)))
	if(HAS_TRAIT(user, TRAIT_DEATHBYSNUSNU) || (user.STASTR > 12))
		if(istype(user.rmb_intent, /datum/rmb_intent/strong))
			pain_amt *= 2
	var/obj/item/organ/penis/pintle = involved_penis || get_penetrating_pintle(action_target)
	if(pintle?.is_massive())
		pain_amt *= MASSIVE_PENIS_PAIN_MULTIPLIER
		if(driver.force >= SEX_FORCE_HIGH)
			pain_amt *= MASSIVE_PENIS_PAIN_MULTIPLIER
	var/list/modular_adjustments = modular_adjust_action_for_target_chastity(action_target, arousal_amt, pain_amt)
	if(islist(modular_adjustments) && modular_adjustments.len >= 2)
		arousal_amt = modular_adjustments[1]
		pain_amt = modular_adjustments[2]
	if(arousal_amt > 0 && !(apply_sensitivity && (HAS_TRAIT(action_target, TRAIT_HEIGHTENED_SENSITIVITY) || HAS_TRAIT(action_target, TRAIT_DULLED_SENSITIVITY))))
		if(involved_penis)
			arousal_amt *= involved_penis.get_size_arousal_multiplier(action_target)
		else
			arousal_amt *= get_penis_size_arousal_multiplier(action_target)
	action_target.sexcon.receive_sex_action(arousal_amt, pain_amt, giving, driver.force, driver.speed, apply_sensitivity, driver.do_subtle_action)
	/// modular signal to let other systems know about the sex action, currently used for chastity course to track arousal and apply pain, but can be used for other things in the future
	driver.modular_emit_received_sex_action_signal(action_target, arousal_amt, pain_amt, giving)
	if(driver.modular_should_play_chastitycourse_noise(action_target))
		driver.chastitycourse_noise(action_target)

/// Our current sex action if it targets partner, otherwise null.
/datum/sex_controller/proc/get_action_towards(mob/living/carbon/human/partner)
	var/datum/sex_controller/action_panel = get_action_panel_for(partner)
	return action_panel ? SEX_ACTION(action_panel.current_action) : null

/datum/sex_controller/proc/get_action_panel_for(mob/living/carbon/human/partner, action_type)
	if(current_action && (!partner || target == partner) && (!action_type || current_action == action_type))
		return src
	for(var/datum/sex_controller/slot in extra_panel_actions)
		if(slot.current_action && (!partner || slot.target == partner) && (!action_type || slot.current_action == action_type))
			return slot
	return null

/// Only the current action can apply its size modifier. Inverted actions supply the organ explicitly.
/datum/sex_controller/proc/get_penetrating_pintle(mob/living/carbon/human/partner)
	if(!partner || partner == user)
		return null
	var/obj/item/organ/penis/pintle = user.getorganslot(ORGAN_SLOT_PENIS)
	if(!pintle)
		return null
	var/datum/sex_action/own_act = current_action ? SEX_ACTION(current_action) : null
	if(target == partner && own_act?.is_cock_penetration())
		return pintle
	return null

/datum/sex_controller/proc/receive_sex_action(arousal_amt, pain_amt, giving, applied_force, applied_speed, apply_sensitivity = TRUE, subtle = FALSE)
	arousal_amt *= get_force_pleasure_multiplier(applied_force, giving)
	pain_amt *= get_force_pain_multiplier(applied_force)
	pain_amt *= get_speed_pain_multiplier(applied_speed)

	if(user.stat == DEAD)
		arousal_amt = 0
		pain_amt = 0

	if(!arousal_frozen)
		adjust_arousal(arousal_amt, apply_sensitivity)

	damage_from_pain(pain_amt)
	if(!subtle)
		try_do_moan(arousal_amt, pain_amt, applied_force, giving)
	try_do_pain_effect(pain_amt, giving, TRUE)

// Original signature retained; the passive restraint call opts out of panel resistance.
// /datum/sex_controller/proc/damage_from_pain(pain_amt)
/datum/sex_controller/proc/damage_from_pain(pain_amt, panel_action = TRUE)
	if(pain_amt < PAIN_MINIMUM_FOR_DAMAGE)
		return
	var/damage = (pain_amt / PAIN_DAMAGE_DIVISOR)
	var/obj/item/bodypart/part = user.get_bodypart(BODY_ZONE_CHEST)
	if(!part)
		return
	// Original call retained for rollback; reduce panel damage once, including pain-derived damage.
	// user.apply_damage(damage, BRUTE, part)
	if(panel_action)
		user.apply_panel_brute_damage(damage, part)
	else
		user.apply_damage(damage, BRUTE, part)

/datum/sex_controller/proc/try_do_moan(arousal_amt, pain_amt, applied_force, giving)
	if(arousal_amt < 1.5)
		return
	if(user.stat != CONSCIOUS)
		return
	if(last_moan + MOAN_COOLDOWN >= world.time)
		return
	if(prob(50))
		return
	var/chosen_emote
	switch(arousal_amt)
		if(0 to 5)
			chosen_emote = "sexmoanlight"
		if(5 to INFINITY)
			chosen_emote = "sexmoanhvy"

	if(pain_amt >= PAIN_MILD_EFFECT)
		if(giving)
			if(prob(30))
				chosen_emote = "groan"
		else
			if(prob(40))
				chosen_emote = "painmoan"
	if(pain_amt >= PAIN_MED_EFFECT)
		if(giving)
			if(prob(50))
				chosen_emote = "groan"
		else
			if(prob(60))
				chosen_emote = "painmoan"

	last_moan = world.time
	user.emote_erp(chosen_emote)

/datum/sex_controller/proc/is_masochist_in_spiked_chastity()
	var/modular_result = modular_is_masochist_in_spiked_chastity()
	if(!isnull(modular_result))
		return modular_result

	return FALSE

// Original signature retained; passive restraint complaints are not panel actions.
// /datum/sex_controller/proc/try_do_pain_effect(pain_amt, giving, allow_intimate_item_reaction = FALSE)
/datum/sex_controller/proc/try_do_pain_effect(pain_amt, giving, allow_intimate_item_reaction = FALSE, panel_action = TRUE)
	if(pain_amt < PAIN_MILD_EFFECT)
		return
	if(last_pain + PAIN_COOLDOWN >= world.time)
		return
	if(prob(50))
		return
	last_pain = world.time
	if(allow_intimate_item_reaction && user?.chastity_device && HAS_TRAIT(user, TRAIT_CHASTITY_SPIKED))
		return
	if(pain_amt >= PAIN_HIGH_EFFECT)
		var/pain_msg = pick(list("IT HURTS!!!", "IT NEEDS TO STOP!!!", "I CAN'T TAKE IT ANYMORE!!!"))
		// Original call retained for rollback; suppress automatic pain text for this quirk.
		// to_chat(user, span_boldwarning(pain_msg))
		user.show_panel_pain_message(span_boldwarning(pain_msg), respect_quirk = panel_action)
		user.fullscreen_redflash("redflash2")
		if(prob(70) && user.stat == CONSCIOUS)
			// Original call retained for rollback; suppress automatic pain text for this quirk.
			// user.visible_message(span_warning("[user] shudders in pain!"))
			user.show_panel_pain_message(span_warning("[user] shudders in pain!"), visible = TRUE, respect_quirk = panel_action)
	else if(pain_amt >= PAIN_MED_EFFECT)
		var/pain_msg = pick(list("It hurts!", "It pains me!"))
		// Original call retained for rollback; suppress automatic pain text for this quirk.
		// to_chat(user, span_boldwarning(pain_msg))
		user.show_panel_pain_message(span_boldwarning(pain_msg), respect_quirk = panel_action)
		user.fullscreen_redflash("redflash1")
		if(prob(40) && user.stat == CONSCIOUS)
			// Original call retained for rollback; suppress automatic pain text for this quirk.
			// user.visible_message(span_warning("[user] shudders in pain!"))
			user.show_panel_pain_message(span_warning("[user] shudders in pain!"), visible = TRUE, respect_quirk = panel_action)
	else if(pain_amt >= PAIN_MILD_EFFECT)
		var/pain_msg = pick(list("It hurts a little...", "It stings...", "I'm aching..."))
		// Original call retained for rollback; suppress automatic pain text for this quirk.
		// to_chat(user, span_warning(pain_msg))
		user.show_panel_pain_message(span_warning(pain_msg), respect_quirk = panel_action)

/datum/sex_controller/proc/check_active_ejaculation()
	if(arousal < ACTIVE_EJAC_THRESHOLD)
		return FALSE
	if(is_spent())
		return FALSE
	if(!can_ejaculate())
		return FALSE
	if(try_deny_panel_climax())
		return FALSE
	return TRUE

/// Reuse paired-action tracking; only examine participants when a climax is attempted.
/datum/sex_controller/proc/try_deny_panel_climax()
	if(!user?.client?.prefs?.edging || !user.client.prefs.sexable || user.stat == DEAD)
		return FALSE
	var/list/active_actions = get_participating_panel_actions()
	for(var/datum/sex_controller/action_controller in active_actions)
		if(QDELETED(action_controller) || !action_controller.current_action || action_controller.desire_stop)
			continue
		var/mob/living/carbon/human/actor = action_controller.user
		var/mob/living/carbon/human/recipient = action_controller.panel_triumph_target
		if(QDELETED(actor) || QDELETED(recipient) || actor == recipient || action_controller.target != recipient)
			continue
		if(user != actor && user != recipient)
			continue
		var/mob/living/carbon/human/partner = user == actor ? recipient : actor
		if(!partner.client?.prefs?.sexable || partner.stat == DEAD || !partner.sexcon?.deny_partner_climax || !HAS_TRAIT(partner, TRAIT_ORGASM_DENIER))
			continue
		if(!action_controller.can_perform_action(action_controller.current_action, actor.erp_panel_incapacitated()))
			continue
		set_arousal(30)
		user.add_stress(/datum/stressevent/denied_release)
		to_chat(user, span_info(span_italics("Just as release draws near, [partner] holds me back. The feeling fades, leaving me frustrated.")))
		to_chat(partner, span_info(span_italics("I hold [user] back from release, leaving them frustrated.")))
		return TRUE
	return FALSE

/datum/sex_controller/proc/can_ejaculate()
	if(!user.getorganslot(ORGAN_SLOT_TESTICLES) && !user.getorganslot(ORGAN_SLOT_VAGINA) && !get_manticore_tail(user))
		return FALSE
	if(HAS_TRAIT(user, TRAIT_LIMPDICK))
		return FALSE
	return TRUE

/datum/sex_controller/proc/handle_passive_ejaculation(mob/living/carbon/human/splashed_user = null, climax_part = SEX_PART_NULL, subtle = FALSE, mob/living/carbon/human/knot_partner = null)
	var/mob/living/carbon/human/M = user
	if(aphrodisiac > 1.5)
		if(M.check_handholding())
			if(!subtle && prob(5)) //Yeah.
				try_do_moan(3, 0, 1, 0)
			if(arousal < 70)
				adjust_arousal(0.2)
		if(M.handcuffed)
			if(prob(8))
				var/chaffepain = pick(10,10,10,10,20,20,30)
				if(!subtle)
					try_do_moan(3, chaffepain, 1, 0)
				// Original call retained; passive restraint pain is outside panel-action protection.
				// damage_from_pain(chaffepain)
				damage_from_pain(chaffepain, panel_action = FALSE)
				// Original call retained; passive restraint pain is outside panel-action protection.
				// try_do_pain_effect(chaffepain)
				try_do_pain_effect(chaffepain, panel_action = FALSE)
				last_moan = 0
				M.visible_message(("<span class='love_mid'>[M] squirms uncomfortably in [M.p_their()] restraints.</span>"), \
					("<span class='love_extreme'>I feel [M.handcuffed] rub uncomfortably against my skin.</span>"))
			if(arousal < ACTIVE_EJAC_THRESHOLD)
				adjust_arousal(0.25)
			else
				if(prob(3))
					if(try_deny_panel_climax())
						return
					if(has_pending_panel_climax())
						return
					ejaculate(climax_part, subtle, knot_partner)
					if(splashed_user)
						var/datum/status_effect/facial/facial = splashed_user.has_status_effect(/datum/status_effect/facial)
						if(!facial)
							splashed_user.apply_status_effect(/datum/status_effect/facial)
						else
							facial.refresh_cum()
						modular_record_collar_receive_event(splashed_user, user)
	if(arousal < PASSIVE_EJAC_THRESHOLD)
		return
	if(is_spent())
		return
	if(!can_ejaculate())
		return FALSE
	if(try_deny_panel_climax())
		return
	if(has_pending_panel_climax())
		return
	ejaculate(climax_part, subtle, knot_partner)
	if(splashed_user)
		var/datum/status_effect/facial/facial = splashed_user.has_status_effect(/datum/status_effect/facial)
		if(!facial)
			splashed_user.apply_status_effect(/datum/status_effect/facial)
		else
			facial.refresh_cum()
		modular_record_collar_receive_event(splashed_user, user)

/// Let the scheduled action perform its own completion without replaying an
/// action tick here. The donor may be receiving an action, not initiating one.
/datum/sex_controller/proc/has_pending_panel_climax()
	if(!ishuman(user) || QDELETED(user) || is_spent() || !can_ejaculate())
		return FALSE
	var/list/active_actions = get_participating_panel_actions()
	for(var/datum/sex_controller/action_controller in active_actions)
		if(QDELETED(action_controller))
			continue
		action_controller.expire_panel_action()
		if(!action_controller.current_action || action_controller.desire_stop)
			continue
		var/mob/living/carbon/human/actor = action_controller.user
		var/mob/living/carbon/human/recipient = action_controller.target
		if(!ishuman(actor) || QDELETED(actor) || !ishuman(recipient) || QDELETED(recipient) || !action_controller.is_owned_panel_action())
			continue
		if(!actor.erp_panel_enabled() || !recipient.erp_panel_enabled())
			continue
		var/datum/sex_action/action = SEX_ACTION(action_controller.current_action)
		if(!istype(action) || arousal < action.climax_arousal_threshold)
			continue
		if(!((user == actor && action.handles_user_climax) || (user == recipient && action.handles_target_climax)))
			continue
		// Retargeting clears this captured partner before the old loop exits.
		if(!action.solo && action_controller.panel_triumph_target != recipient)
			continue
		if(!action_controller.can_perform_action(action_controller.current_action, actor.erp_panel_incapacitated()))
			continue
		// on_perform may still be delivering another participant's bursts even
		// after is_finished becomes true. Let loop cleanup release this priority.
		return TRUE
	return FALSE

/datum/sex_controller/proc/handle_container_ejaculation()
	if(arousal < PASSIVE_EJAC_THRESHOLD)
		return
	if(is_spent())
		return
	if(!can_ejaculate())
		return FALSE
	ejaculate_container(user.get_active_held_item())

/datum/sex_controller/proc/handle_cock_milking(mob/living/carbon/human/milker)
	if(arousal < ACTIVE_EJAC_THRESHOLD)
		return
	if(is_spent())
		return
	if(!can_ejaculate())
		return FALSE
	ejaculate_container(milker.get_active_held_item())

/datum/sex_controller/proc/can_use_penis()
	var/modular_result = modular_can_use_penis()
	if(!isnull(modular_result))
		return modular_result

	if(HAS_TRAIT(user, TRAIT_LIMPDICK))
		return FALSE
	if(has_chastity_penis())
		return FALSE
	var/obj/item/organ/penis/penor = user.getorganslot(ORGAN_SLOT_PENIS)
	if(!penor)
		return FALSE
	if(!penor.functional)
		return FALSE
	return TRUE

/datum/sex_controller/proc/can_use_vagina()
	var/modular_result = modular_can_use_vagina()
	if(!isnull(modular_result))
		return modular_result

	if(has_chastity_vagina())
		return FALSE
	if(!user.getorganslot(ORGAN_SLOT_VAGINA))
		return FALSE
	return TRUE

/// Returns TRUE if the user's penis is currently blocked by a chastity device.
/// Base implementation checks TRAIT_CHASTITY_CAGE, TRAIT_CHASTITY_FULL, and TRAIT_CHASTITY_PENIS_BLOCKED.
/// Overridden in chastity_helpers.dm to handle cursed device modes before falling through to ..().
/datum/sex_controller/proc/has_chastity_penis()
	return HAS_TRAIT(user, TRAIT_CHASTITY_FULL) || HAS_TRAIT(user, TRAIT_CHASTITY_CAGE) || HAS_TRAIT(user, TRAIT_CHASTITY_PENIS_BLOCKED)

/// Returns TRUE if the user's vagina is currently blocked by a chastity device.
/// Base implementation checks TRAIT_CHASTITY_FULL and TRAIT_CHASTITY_VAGINA_BLOCKED.
/// Overridden in chastity_helpers.dm to handle cursed device modes before falling through to ..().
/datum/sex_controller/proc/has_chastity_vagina()
	return HAS_TRAIT(user, TRAIT_CHASTITY_FULL) || HAS_TRAIT(user, TRAIT_CHASTITY_VAGINA_BLOCKED)

/// Returns TRUE if any front anatomy (penis OR vagina) is blocked by chastity.
/// Delegates to has_chastity_penis() and has_chastity_vagina() so cursed device overrides apply automatically.
/datum/sex_controller/proc/has_chastity_cage()
	return has_chastity_penis() || has_chastity_vagina()

/// Returns TRUE if the user's chastity device is a flat-style cage (/obj/item/chastity/chastity_cage/flat).
/// Base always returns FALSE â€” flat detection requires device access; overridden in chastity_helpers.dm.
/datum/sex_controller/proc/has_chastity_flat()
	return FALSE

/// Returns TRUE if the user's anal access is currently blocked by a chastity device.
/// Base implementation checks TRAIT_CHASTITY_ANAL and TRAIT_CHASTITY_FULL.
/// Overridden in chastity_helpers.dm to handle cursed device modes before falling through to ..().
/datum/sex_controller/proc/has_chastity_anal()
	return HAS_TRAIT(user, TRAIT_CHASTITY_ANAL) || HAS_TRAIT(user, TRAIT_CHASTITY_FULL)

/datum/sex_controller/proc/considered_limp()
	if(arousal >= AROUSAL_HARD_ON_THRESHOLD)
		return FALSE
	return TRUE

/datum/sex_controller/proc/process_sexcon(dt)
	expire_panel_action()
	for(var/datum/sex_controller/slot in extra_panel_actions)
		slot.expire_panel_action()
	handle_arousal_unhorny(dt)
	handle_charge(dt)
	handle_passive_ejaculation()
	update_panel_activity()

/datum/sex_controller/proc/handle_arousal_unhorny(dt)
	if(arousal_frozen)
		return
	if(!can_ejaculate())
		adjust_arousal(-dt * IMPOTENT_AROUSAL_LOSS_RATE)
	if(last_arousal_increase_time + AROUSAL_TIME_TO_UNHORNY >= world.time)
		return
	var/rate
	switch(arousal)
		if(-INFINITY to 25)
			rate = AROUSAL_LOW_UNHORNY_RATE
		if(25 to 40)
			rate = AROUSAL_MID_UNHORNY_RATE
		if(40 to INFINITY)
			rate = AROUSAL_HIGH_UNHORNY_RATE
	adjust_arousal(-dt * rate)

/// Fixed cells keep changing labels and conditional controls from moving adjacent links.
/datum/sex_controller/proc/get_controls_html(datum/sex_partner_panel/panel)
	var/list/dat = list()
	var/force_name = panel.get_force_string()
	var/speed_name = panel.get_speed_string()
	var/manual_arousal_name = get_manual_arousal_string()
	var/obj/item/organ/penis/got_cock = user.getorganslot(ORGAN_SLOT_PENIS)
	var/obj/item/organ/vagina/got_pussy = user.getorganslot(ORGAN_SLOT_VAGINA)
	dat += {"<style>
		.sexcon-settings { width: 100%; table-layout: fixed; border-spacing: 4px; margin: 0; }
		.sexcon-settings td { padding: 0; text-align: center; vertical-align: middle; }
		.sexcon-settings .sexcon-control { height: 26px; }
		.sexcon-settings .sexcon-label { display: block; background: none; border: none; margin: 0; padding: 0; font-size: 11px; line-height: 16px; }
		.sexcon-settings .sexcon-toggle { display: block; box-sizing: border-box; height: 26px; margin: 0; padding: 2px 3px; font-size: 13px; line-height: 20px; white-space: nowrap; }
		.sexcon-settings .sexcon-placeholder { background: #00000066; border: 1px solid #000000; }
		.sexcon-stepper { display: table; width: 100%; height: 30px; table-layout: fixed; }
		.sexcon-stepper a { display: table-cell; width: 20px; margin: 0; padding: 0; font-size: 16px; line-height: 28px; }
		.sexcon-stepper .sexcon-value { display: table-cell; width: auto; font-size: 12px; line-height: 13px; vertical-align: middle; word-wrap: normal; }
	</style>"}
	dat += "<table class='sexcon-settings'><colgroup><col style='width: 37%'><col style='width: 26%'><col style='width: 37%'></colgroup><tr>"
	dat += "<td><a class='sexcon-label' href='?src=[REF(panel)];task=speed_up' oncontextmenu='window.location.href=\"?src=[REF(panel)];task=speed_down\";return false;' title='Left-click to increase; right-click to decrease'>SPEED</a><div class='sexcon-stepper'><a href='?src=[REF(panel)];task=speed_down'>&lt;</a><a class='sexcon-value' href='?src=[REF(panel)];task=speed_up' oncontextmenu='window.location.href=\"?src=[REF(panel)];task=speed_down\";return false;' title='Left-click to increase; right-click to decrease'>[speed_name]</a><a href='?src=[REF(panel)];task=speed_up'>&gt;</a></div></td>"
	dat += "<td><a class='sexcon-label' href='?src=[REF(panel)];task=force_up' oncontextmenu='window.location.href=\"?src=[REF(panel)];task=force_down\";return false;' title='Left-click to increase; right-click to decrease'>FORCE</a><div class='sexcon-stepper'><a href='?src=[REF(panel)];task=force_down'>&lt;</a><a class='sexcon-value' href='?src=[REF(panel)];task=force_up' oncontextmenu='window.location.href=\"?src=[REF(panel)];task=force_down\";return false;' title='Left-click to increase; right-click to decrease'>[force_name]</a><a href='?src=[REF(panel)];task=force_up'>&gt;</a></div></td>"
	dat += "<td>"
	if(got_cock)
		dat += "<a class='sexcon-label' href='?src=[REF(panel)];task=manual_arousal_up' oncontextmenu='window.location.href=\"?src=[REF(panel)];task=manual_arousal_down\";return false;' title='Left-click to increase; right-click to decrease'>AROUSAL</a><div class='sexcon-stepper'><a href='?src=[REF(panel)];task=manual_arousal_down'>&lt;</a><a class='sexcon-value' href='?src=[REF(panel)];task=manual_arousal_up' oncontextmenu='window.location.href=\"?src=[REF(panel)];task=manual_arousal_down\";return false;' title='Left-click to increase; right-click to decrease'>[manual_arousal_name]</a><a href='?src=[REF(panel)];task=manual_arousal_up'>&gt;</a></div>"
	dat += "</td></tr></table>"
	dat += "<table class='sexcon-settings'><tr>"
	dat += "<td class='sexcon-control'><a class='sexcon-toggle' href='?src=[REF(panel)];task=toggle_freeuse'>[freeuse ? "FREEUSE ON" : "FREEUSE OFF"]</a></td>"
	dat += "<td class='sexcon-control'><a class='sexcon-toggle' href='?src=[REF(panel)];task=toggle_subtle'>[panel.do_subtle_action ? "DOING SUBTLY" : "DOING VISIBLY"]</a></td>"
	dat += "<td class='sexcon-control'>"
	if(got_cock || got_pussy || user.getorganslot(ORGAN_SLOT_TESTICLES))
		dat += "<a class='sexcon-toggle' href='?src=[REF(panel)];task=toggle_hide_pintle_visuals' title='Show or hide genital sprites. This does not change physical access or examine descriptions.'>GENITALS [hide_pintle_visuals ? "HIDDEN" : "VISIBLE"]</a>"
	dat += "</td></tr></table>"
	dat += "<table class='sexcon-settings'><tr>"
	dat += "<td class='sexcon-control'><a class='sexcon-toggle' href='?src=[REF(panel)];task=toggle_finished'>[panel.do_until_finished ? "UNTIL IM FINISHED" : "UNTIL I STOP"]</a></td>"
	dat += "<td class='sexcon-control'><a class='sexcon-toggle' href='?src=[REF(panel)];task=set_arousal'>SET AROUSAL</a></td></tr><tr>"
	dat += "<td class='sexcon-control'><a class='sexcon-toggle' href='?src=[REF(panel)];task=toggle_bottom_exposed' title='Expose the crotch through clothing for access, examine descriptions, and permitted sprites.'>CROTCH [bottom_exposed ? "EXPOSED" : "CONCEALED"]</a></td>"
	dat += "<td class='sexcon-control'><a class='sexcon-toggle' href='?src=[REF(panel)];task=freeze_arousal'>[arousal_frozen ? "UNFREEZE AROUSAL" : "FREEZE AROUSAL"]</a></td></tr></table>"
	var/list/knot_controls = list()
	for(var/datum/sex_controller/panel_view in get_outgoing_panel_actions())
		if(panel_view.target != panel.partner || panel_view.desire_stop)
			continue
		var/datum/sex_action/action = SEX_ACTION(panel_view.current_action)
		if(action.knot_on_finish)
			if((action.user_sex_part & SEX_PART_COCK) && knot_penis_type())
				knot_controls |= "<a class='sexcon-toggle' href='?src=[REF(panel)];task=toggle_knot'><font color='[panel.do_knot_action ? "#d146f5" : "#eac8de"]'>[panel.do_knot_action ? "USING KNOT" : "NOT USING KNOT"]</font></a>"
			else if((action.target_sex_part & SEX_PART_COCK) && panel_view.target?.sexcon?.knot_penis_type())
				knot_controls |= "<a class='sexcon-toggle' href='?src=[REF(panel)];task=toggle_knot_bottom'><font color='[panel.do_knot_action_as_bottom ? "#d146f5" : "#eac8de"]'>[panel.do_knot_action_as_bottom ? "FORCING KNOT" : "NOT FORCING KNOT"]</font></a>"
	var/knot_control = length(knot_controls) ? knot_controls.Join() : "<span class='sexcon-toggle sexcon-placeholder'></span>"
	dat += "<table class='sexcon-settings'><tr><td class='sexcon-control'>"
	if(HAS_TRAIT(user, TRAIT_ORGASM_DENIER))
		dat += "<a class='sexcon-toggle' href='?src=[REF(panel)];task=toggle_partner_denial'>ORGASM DENIAL: [deny_partner_climax ? "ON" : "OFF"]</a>"
	else
		dat += "<span class='sexcon-toggle sexcon-placeholder'></span>"
	dat += "</td><td class='sexcon-control'>[knot_control]</td></tr></table>"
	return dat.Join()

/// Follow only active, visible links. Rebuild from the viewer each time so a broken link splits the group.
/datum/sex_controller/proc/get_linked_participants()
	var/list/members = list(user)
	if(!user.can_open_erp_panel() || (!length(panel_triumph_actions) && !length(get_outgoing_panel_actions())))
		return members
	var/list/visible_targets = view(1, user)
	for(var/i = 1, i <= length(members), i++)
		var/mob/living/carbon/human/member = members[i]
		for(var/datum/sex_controller/slot in member.sexcon.get_participating_panel_actions())
			if(!slot.panel_triumph_target || slot.target != slot.panel_triumph_target || !slot.panel_action_still_active(slot.panel_action_session))
				continue
			var/mob/living/carbon/human/other = slot.user == member ? slot.target : slot.user
			if(other in members)
				continue
			if(!user.is_erp_panel_target(other, visible_targets))
				continue
			var/datum/sex_action/action = SEX_ACTION(slot.current_action)
			if(!action.aural_consent_valid(slot.user, slot.target))
				continue
			if(istype(action, /datum/sex_action/chastityplay) && !slot.chastity_content_enabled_for_pair())
				continue
			members += other
	return members

/datum/sex_controller/proc/panel_activity_html(datum/sex_partner_panel/panel, list/members)
	var/list/dat = list()
	if(length(members) > 1)
		var/list/links = list()
		for(var/mob/living/carbon/human/member in members)
			if(member == user)
				continue
			var/label = html_encode(member.get_visible_name())
			links += member == panel.partner ? "<b>[label]</b>" : "<a href='?src=[REF(panel)];task=partner;participant=[REF(member)]'>[label]</a>"
		dat += "<div class='sexcon-row'>Linked with [links.Join(" &middot; ")]</div>"
	for(var/datum/sex_controller/slot in get_outgoing_panel_actions())
		if(QDELETED(slot.target) || (slot.desire_stop && !slot.next_panel_switch))
			continue
		var/datum/sex_action/action = SEX_ACTION(slot.current_action)
		var/label = slot.target == user ? "Myself" : html_encode(slot.target.get_visible_name())
		var/stop_link = "?src=[REF(panel)];task=stop;controller=[REF(slot)];session=[slot.panel_action_session];action_type=[slot.current_action]"
		dat += "<div class='sexcon-row'>[label] &middot; <a href='[stop_link]'>Stop [html_encode(action.get_display_name(user, slot.target))]</a></div>"
	for(var/datum/sex_controller/incoming in panel_triumph_actions)
		if(!incoming.current_action || incoming.desire_stop || incoming.target != user || !(incoming.user in members))
			continue
		var/datum/sex_action/action = SEX_ACTION(incoming.current_action)
		if(!action.aural_consent_valid(incoming.user, user))
			continue
		if(istype(action, /datum/sex_action/chastityplay) && !incoming.chastity_content_enabled_for_pair())
			continue
		dat += "<div class='sexcon-row'>From [html_encode(incoming.user.get_visible_name())] &middot; [html_encode(action.get_display_name(incoming.user, user))]</div>"
	return dat.Join()

/datum/sex_controller/proc/update_panel_activity(datum/sex_partner_panel/exclude)
	if(!length(partner_panels) || !user.client)
		return
	var/list/members = get_linked_participants()
	for(var/mob/living/carbon/human/partner as anything in partner_panels)
		var/datum/sex_partner_panel/panel = partner_panels[partner]
		if(panel == exclude || !panel.popup || QDELETED(partner) || !partner.erp_panel_enabled())
			continue
		var/activity = panel_activity_html(panel, members)
		if(activity != panel.last_activity)
			panel.last_activity = activity
			panel.refresh_content()

/datum/sex_controller/proc/update_panel_arousal()
	if(!length(partner_panels) || !user.client)
		return
	var/percent = clamp(round(arousal * 100 / ACTIVE_EJAC_THRESHOLD), 0, 100)
	for(var/mob/living/carbon/human/partner as anything in partner_panels)
		var/datum/sex_partner_panel/panel = partner_panels[partner]
		if(panel.popup && panel.last_percent != percent)
			panel.last_percent = percent
			user << output("[percent]", "[panel.window_id].browser:updateArousal")

/datum/sex_controller/proc/get_partner_panel_html(datum/sex_partner_panel/panel)
	var/mob/living/carbon/human/partner = panel.partner
	var/list/dat = list(get_controls_html(panel))
	if(partner == user)
		dat += "<center>Doing unto yourself</center>"
	else
		dat += "<center>Doing unto [html_encode(partner.get_visible_name())]'s</center>"
	panel.last_activity = panel_activity_html(panel, get_linked_participants())
	dat += panel.last_activity
	dat += "<center><a href='?src=[REF(panel)];task=category_misc'>[panel.action_category == SEX_CATEGORY_MISC ? "<font color='#eac8de'>OTHER</font>" : "OTHER"]</a> | "
	dat += "<a href='?src=[REF(panel)];task=category_hands'>[panel.action_category == SEX_CATEGORY_HANDS ? "<font color='#eac8de'>HANDS</font>" : "HANDS"]</a> | "
	dat += "<a href='?src=[REF(panel)];task=category_penetrate'>[panel.action_category == SEX_CATEGORY_PENETRATE ? "<font color='#eac8de'>PENETRATE</font>" : "PENETRATE"]</a> | "
	dat += "<a href='?src=[REF(panel)];task=refresh'>Refresh</a></center>"
	dat += "<div class='sexcon-row'><input type='text' id='sexcon-search' placeholder='Search all actions' oninput='filterActions()' onkeyup='filterActions()'></div><div id='sexcon-actions' class='sexcon-row'>"
	var/user_is_incapacitated = user.erp_panel_incapacitated()
	// One scratch list per render. Actions are shared across players, so never store a reason on the action.
	var/list/feedback = list("viewer" = user)
	update_partner_panel_access(partner)
	for(var/action_type in GLOB.sex_actions)
		var/datum/sex_action/action = SEX_ACTION(action_type)
		if(istype(action, /datum/sex_action/chastityplay) && !chastity_content_enabled_for_pair(partner))
			continue
		if(!action.aural_consent_valid(user, partner) || !action.shows_on_menu(user, partner))
			continue
		var/link = ""
		var/tooltip = ""
		var/datum/sex_controller/running = get_action_panel_for(partner, action_type)
		if(running && !running.desire_stop)
			link = "linkOn"
		else
			feedback["reason"] = null
			if(!can_perform_action(action_type, user_is_incapacitated, partner, feedback))
				link = "linkOff"
				var/reason = feedback["reason"] || "I can't do this right now."
				tooltip = " title=\"[html_encode(reason)]\""
		var/in_category = (panel.action_category & action.category) ? 1 : 0
		dat += "<div class='sexcon-choice' data-current='[in_category]'><a class='[link]'[tooltip] href='?src=[REF(panel)];task=action;action_type=[action_type]'>[html_encode(action.get_display_name(user, partner))]</a></div>"
	dat += "</div><div class='sexcon-row' id='sexcon-empty'>No matching actions.</div>"
	return dat.Join()

/datum/sex_controller/proc/apply_panel_setting(task)
	switch(task)
		if("manual_arousal_up")
			adjust_arousal_manual(1)
		if("manual_arousal_down")
			adjust_arousal_manual(-1)
		if("toggle_partner_denial")
			if(HAS_TRAIT(user, TRAIT_ORGASM_DENIER))
				deny_partner_climax = !deny_partner_climax
		if("toggle_bottom_exposed")
			if(user.incapacitated(ignore_restraints = TRUE))
				to_chat(user, span_warning("I can't do that right now!"))
			else
				bottom_exposed = !bottom_exposed
				update_exposure()
		if("toggle_hide_pintle_visuals")
			hide_pintle_visuals = !hide_pintle_visuals
			update_exposure()
		if("toggle_freeuse")
			freeuse = !freeuse
			to_chat(user, span_notice("Positioning and exposure checks are now [freeuse ? "disabled" : "enabled"]."))
		if("set_arousal")
			var/amount = input(user, "Value above 120 will immediately cause orgasm!", "Set Arousal", arousal) as num
			if(!isnull(amount) && amount > arousal)
				try_apply_false_sensation()
			if(aphrodisiac > 1 && amount > 0)
				set_arousal(amount * aphrodisiac)
			else
				set_arousal(amount)
		if("freeze_arousal")
			if(aphrodisiac == 1)
				arousal_frozen = !arousal_frozen
				if(arousal > 60)
					try_apply_false_sensation()

/datum/sex_partner_panel/proc/change_setting(task)
	switch(task)
		if("speed_up")
			adjust_speed(1)
		if("speed_down")
			adjust_speed(-1)
		if("force_up")
			adjust_force(1)
		if("force_down")
			adjust_force(-1)
		if("toggle_finished")
			do_until_finished = !do_until_finished
		if("toggle_subtle")
			do_subtle_action = !do_subtle_action
		if("toggle_knot")
			do_knot_action = !do_knot_action
		if("toggle_knot_bottom")
			do_knot_action_as_bottom = !do_knot_action_as_bottom
		else
			owner.apply_panel_setting(task)
			return
	for(var/datum/sex_controller/slot in owner.get_outgoing_panel_actions())
		if(slot.target == partner)
			apply_controls(slot)

/datum/sex_partner_panel/proc/apply_controls(datum/sex_controller/slot)
	slot.speed = speed
	slot.force = force
	slot.do_until_finished = do_until_finished
	slot.do_subtle_action = do_subtle_action
	slot.do_knot_action = do_knot_action
	slot.do_knot_action_as_bottom = do_knot_action_as_bottom

/datum/sex_controller/proc/try_stop_current_action()
	next_panel_switch = null
	clear_panel_triumph_action()
	next_pinned_action = null
	if(!current_action)
		return
	desire_stop = TRUE

/datum/sex_controller/proc/try_stop_aural_action()
	var/datum/sex_action/action = current_action ? SEX_ACTION(current_action) : null
	if(action?.requires_aural_consent(user, target))
		try_stop_current_action()

/datum/sex_controller/proc/revoke_aural_interactions()
	try_stop_aural_action()
	for(var/datum/sex_controller/slot in extra_panel_actions)
		slot.try_stop_aural_action()
	for(var/datum/sex_controller/action_controller in panel_triumph_actions?.Copy())
		if(!QDELETED(action_controller))
			action_controller.try_stop_aural_action()
	if(second_outgoing_knot?.knotted_part_partner & SEX_PART_EARS)
		second_outgoing_knot.knot_exit()
	second_ear_knot?.knot_exit()
	if(knotted_part_partner & SEX_PART_EARS)
		knot_exit()

/datum/sex_controller/proc/find_panel_tackle_pin()
	if(QDELETED(user) || QDELETED(target) || user == target)
		return null
	var/obj/item/grabbing/pin = target.active_tackle_pin
	if(!QDELETED(pin) && pin.is_active_chest_pin(user, target))
		return pin
	return null

/datum/sex_controller/proc/panel_action_still_active(session)
	if(QDELETED(src) || QDELETED(user) || QDELETED(target) || !is_owned_panel_action() || session != panel_action_session || !current_action || desire_stop)
		return FALSE
	if(!panel_tackle_pin)
		return TRUE
	return !QDELETED(panel_tackle_pin) && target == panel_pinned_target && panel_tackle_pin.tackle_pin_id == panel_tackle_pin_id && panel_tackle_pin.can_use_panel_while_pinned(user, target)

/// Recover abandoned loops even when no completion is currently pending.
/datum/sex_controller/proc/expire_panel_action()
	if(current_action && world.time >= panel_action_deadline)
		next_panel_switch = null
		stop_current_action()

/datum/sex_controller/proc/stop_current_action(session = null)
	if(!isnull(session) && session != panel_action_session)
		return
	clear_panel_triumph_action()
	if(!current_action)
		return
	var/datum/sex_action/action = SEX_ACTION(current_action)
	var/obj/item/grabbing/finished_pin = panel_tackle_pin
	var/finished_pin_id = panel_tackle_pin_id
	var/mob/living/carbon/human/finish_target = finished_pin ? panel_pinned_target : target
	var/followup_action = next_pinned_action
	panel_action_session++
	panel_action_deadline = 0
	panel_tackle_pin = null
	panel_tackle_pin_id = null
	panel_pinned_target = null
	next_pinned_action = null
	suppress_action_messages = FALSE
	desire_stop = FALSE
	orison_indulgence_notice_shown = FALSE
	breathplay_safety_notice_shown = FALSE
	current_action = null
	panel_user_parts = panel_target_parts = SEX_PART_NULL
	panel_item = null
	bed = null
	target_on_bed = FALSE
	table_or_pillory = null
	grassy_knoll = null
	collar_bell_user = FALSE
	collar_bell_target = FALSE
	popwarning = FALSE
	using_zones = list()
	if(!finished_pin && panel_switch_target)
		finish_target = panel_switch_target
	panel_switch_target = null
	// Clear state first: a failed finish callback must not strand this session.
	if(istype(action) && ishuman(user) && !QDELETED(user) && is_owned_panel_action() && ishuman(finish_target) && !QDELETED(finish_target) && !user.sexcon.get_outgoing_knot(finish_target) && !user.sexcon.get_received_knot(finish_target))
		action.on_finish(user, finish_target, src)
	if(followup_action && !current_action && !QDELETED(finished_pin) && target == finish_target && finished_pin.tackle_pin_id == finished_pin_id && finished_pin.can_use_panel_while_pinned(user, target))
		try_start_action(followup_action)

/datum/sex_controller/proc/try_start_action(action_type)
	if(action_type == current_action)
		try_stop_current_action()
		return
	if(current_action != null)
		var/can_switch = panel_tackle_pin && (!desire_stop || next_pinned_action)
		try_stop_current_action()
		if(can_switch && action_type)
			next_pinned_action = action_type
		return
	if(!action_type)
		return
	if(!can_perform_action(action_type, user.erp_panel_incapacitated()))
		return
	var/datum/sex_action/action = SEX_ACTION(action_type)
	var/obj/item/grabbing/pin = find_panel_tackle_pin()
	var/datum/sex_controller/owner = user.sexcon
	if(user.doing && !pin && !owner.panel_delays)
		return
	if(pin && (!pin.can_use_panel_while_pinned(user, target) || length(owner.get_outgoing_panel_actions())))
		return
	if(!owner.can_reserve_action(action, target))
		return
	var/datum/sex_partner_panel/window = LAZYACCESS(owner.partner_panels, target)
	window?.apply_controls(src)
	if(try_massive_insertion_fail(action))
		return
	knot_check_remove(action_type)
	// Set vars
	desire_stop = FALSE
	orison_indulgence_notice_shown = FALSE
	current_action = action_type
	action_item_suffix = null
	panel_user_parts = action.panel_parts(user, target, TRUE)
	panel_target_parts = action.panel_parts(user, target, FALSE)
	if(user == target)
		panel_user_parts |= panel_target_parts
	panel_item = action.get_panel_item(user, target)
	panel_tackle_pin = pin
	panel_tackle_pin_id = pin?.tackle_pin_id
	panel_pinned_target = pin ? target : null
	bed = null
	target_on_bed = FALSE
	table_or_pillory = null
	grassy_knoll = null
	collar_bell_user = FALSE
	collar_bell_target = FALSE
	if(!action.solo && target != user && target?.sexcon)
		panel_triumph_target = target
		LAZYOR(target.sexcon.panel_triumph_actions, src)
	log_combat(user, target, "Started sex action: [action.name]")
	panel_switch_target = panel_tackle_pin ? null : target
	panel_action_deadline = world.time + SEX_ACTION_PROGRESS_GRACE
	INVOKE_ASYNC(src, PROC_REF(sex_action_loop), ++panel_action_session)

/datum/sex_controller/proc/sex_action_loop(session)
	if(session != panel_action_session)
		return
	if(!panel_action_still_active(session))
		stop_current_action(session)
		return
	// Do action loop
	if(!panel_tackle_pin && !panel_switch_still_active(session))
		finish_panel_switch(session)
		return
	var/performed_action_type = current_action
	var/datum/sex_action/action = SEX_ACTION(current_action)
	var/base_speed = -1
	var/base_force = -1
	var/base_knot_mode = FALSE
	var/subtle_message_tick_counter = 0
	var/was_subtle_mode = do_subtle_action // By default, we set it to the same value as the panel toggle
	var/virgin_reaction_checked = FALSE
	var/energy_drain_start_pending = !action.solo
	show_progress = 1
	var/datum/callback/action_checks = CALLBACK(src, PROC_REF(panel_action_still_active), session)
	var/datum/callback/pinned_action_checks = panel_tackle_pin ? action_checks : null
	var/mob/living/carbon/human/mounted_rider
	if(!panel_tackle_pin)
		mounted_rider = get_panel_mounted_rider()
	action.on_start(user, target, src)
	if(!panel_tackle_pin)
		action_checks = CALLBACK(src, PROC_REF(panel_switch_still_active), session, mounted_rider)
		pinned_action_checks = action_checks
	find_occupying_furniture()
	find_occupying_grass()
	while(panel_action_still_active(session))
		if(!user?.erp_panel_enabled() || !target?.erp_panel_enabled())
			break
		var/athletics_xp = 0
		// Pin upkeep pays separately. Even stamina_add(0) would restart the recovery delay.
		if(!panel_tackle_pin && action.stamina_cost > 0)
			var/stamina_cost = action.stamina_cost * get_stamina_cost_multiplier()
			// Supply normal Athletics XP when the shared stamina system won't award it.
			if(user.mind && !HAS_TRAIT(user, TRAIT_INFINITE_STAMINA) && !HAS_TRAIT(user, TRAIT_INFINITE_ENERGY))
				if(!(user.m_intent == MOVE_INTENT_RUN && (user.mobility_flags & MOBILITY_STAND) && isnull(user.buckled)))
					athletics_xp = user.STAINT * 0.02
			// Bad Drakian adjustment: halve panel stamina costs.
			if(!user.stamina_add(stamina_cost * 0.5, show_xp_popup = FALSE))
				break
		if(energy_drain_start_pending)
			energy_drain_start_pending = FALSE
			notify_energy_drain_start(target)
		var/action_delay = action.do_time / get_speed_multiplier()
		panel_action_deadline = world.time + action_delay * user.do_after_coefficent() + SEX_ACTION_PROGRESS_GRACE
		var/mob/living/carbon/human/cycle_target = target
		var/completed_wait = wait_for_panel_action(action_delay, cycle_target, action_checks, mounted_rider)
		if(!completed_wait || (mounted_rider && !action_checks.Invoke()))
			break
		if(session != panel_action_session)
			return
		if(!panel_action_still_active(session))
			break
		if(current_action == null || performed_action_type != current_action)
			break
		if(!can_perform_action(current_action, user.erp_panel_incapacitated()) || !reservation_still_valid(action))
			break
		if(action.is_finished(user, target, src))
			break
		if(desire_stop)
			break
		var/current_knot_mode = FALSE
		if(action.knot_on_finish)
			if((action.user_sex_part & SEX_PART_COCK) && knot_penis_type())
				current_knot_mode = do_knot_action
			else if((action.target_sex_part & SEX_PART_COCK) && target?.sexcon?.knot_penis_type())
				current_knot_mode = do_knot_action_as_bottom
		var/show_action_message = (speed != base_speed || force != base_force)
		if(current_knot_mode != base_knot_mode)
			show_action_message = TRUE
		if(!do_subtle_action && was_subtle_mode)
			show_action_message = TRUE
		if(!show_action_message && do_subtle_action)
			subtle_message_tick_counter++
			if(subtle_message_tick_counter >= SEX_SUBTLE_MESSAGE_REPEAT_INTERVAL)
				show_action_message = TRUE
				subtle_message_tick_counter = 0
		else if(show_action_message)
			subtle_message_tick_counter = 0
		was_subtle_mode = do_subtle_action
		base_speed = speed
		base_force = force
		base_knot_mode = current_knot_mode
		suppress_action_messages = !show_action_message
		find_ringing_collar()
		if(athletics_xp > 0 && user.mind)
			user.mind.add_sleep_experience(/datum/skill/misc/athletics, athletics_xp, show_xp_popup = FALSE)
		// Shared body warmth stops just above the cold threshold.
		if(!action.solo && target != user)
			user.adjust_bodytemperature(3, max_temp = BODYTEMP_NORMAL_MIN + 5)
			target.adjust_bodytemperature(3, max_temp = BODYTEMP_NORMAL_MIN + 5)
			if(!virgin_reaction_checked)
				virgin_reaction_checked = TRUE
				user.react_to_virgin_affection(target)
				target.react_to_virgin_affection(user)
		// Existing delivery routines can sleep for up to ten one-second bursts.
		panel_action_deadline = world.time + SEX_ACTION_PROGRESS_GRACE
		action.on_perform(user, target, pinned_action_checks, src)
		if(session != panel_action_session)
			return
		if(!panel_action_still_active(session))
			break
		if(!panel_tackle_pin && !action_checks.Invoke())
			break
		refresh_completed_panel_effects(action)
		massive_pintle_receiver_line(action)
		do_visual_effects(target, action)
		suppress_action_messages = FALSE

		if(!action.solo && cycle_target == target)
			apply_completed_cycle_drain(cycle_target)

		// It could want to finish afterwards the performed action
		if(action.is_finished(user, target, src))
			break
		if(!action.continous)
			break
	finish_panel_switch(session)

/datum/sex_controller/proc/can_drain_partner(mob/living/carbon/human/partner)
	if(QDELETED(user) || QDELETED(partner) || user == partner)
		return FALSE
	return user.client?.prefs?.stat_drainable && partner.client?.prefs?.stat_drainable

/datum/sex_controller/proc/notify_energy_drain_start(mob/living/carbon/human/partner)
	if(!can_drain_partner(partner))
		return
	var/net_gain = get_net_cycle_energy_drain(partner)
	if(!net_gain)
		return
	var/mob/living/carbon/human/drainer = net_gain > 0 ? user : partner
	var/mob/living/carbon/human/drained = net_gain > 0 ? partner : user
	to_chat(drained, span_love("I feel my body getting tired..."))
	to_chat(drainer, span_love("My draining ability weakens them and restores my energy."))

/datum/sex_controller/proc/apply_completed_cycle_drain(mob/living/carbon/human/partner)
	if(!can_drain_partner(partner))
		return
	if(user.cmode && HAS_TRAIT(user, TRAIT_EVIL_DRAINER) && !HAS_TRAIT_FROM(user, TRAIT_EROTIC_ENERGY_DRAINER, VILLAIN_DRAIN_TRAIT))
		partner.advance_panel_stat_drain(user, partner.client.prefs.stat_drain_max_loss)
	if(partner.cmode && HAS_TRAIT(partner, TRAIT_EVIL_DRAINER) && !HAS_TRAIT_FROM(partner, TRAIT_EROTIC_ENERGY_DRAINER, VILLAIN_DRAIN_TRAIT))
		user.advance_panel_stat_drain(partner, user.client.prefs.stat_drain_max_loss)

	var/net_gain = get_net_cycle_energy_drain(partner)
	if(net_gain > 0)
		transfer_cycle_energy(partner, user, net_gain)
	else if(net_gain < 0)
		transfer_cycle_energy(user, partner, -net_gain)

/datum/sex_controller/proc/get_net_cycle_energy_drain(mob/living/carbon/human/partner)
	// Measure both offers before transferring either so the cycle initiator doesn't affect the result.
	return get_cycle_energy_amount(partner, user) - get_cycle_energy_amount(user, partner)

/datum/sex_controller/proc/get_cycle_energy_amount(mob/living/carbon/human/donor, mob/living/carbon/human/recipient)
	if(!recipient.cmode || !HAS_TRAIT(recipient, TRAIT_EROTIC_ENERGY_DRAINER))
		return 0
	// The active species grant takes precedence over a personal quirk from a prior form.
	if(HAS_TRAIT(recipient, TRAIT_EVIL_DRAINER) && !HAS_TRAIT_FROM(recipient, TRAIT_EROTIC_ENERGY_DRAINER, VILLAIN_DRAIN_TRAIT))
		return 0
	if(HAS_TRAIT(donor, TRAIT_INFINITE_ENERGY) || HAS_TRAIT(donor, TRAIT_INFINITE_STAMINA) || HAS_TRAIT(recipient, TRAIT_INFINITE_ENERGY))
		return 0
	if(HAS_TRAIT(recipient, TRAIT_INFINITE_STAMINA) && !(istype(recipient.dna?.species, /datum/species/werewolf) && HAS_TRAIT_FROM(recipient, TRAIT_EROTIC_ENERGY_DRAINER, VILLAIN_DRAIN_TRAIT)))
		return 0
	// A change in max energy can temporarily leave the pool above its new maximum.
	// Let the normal energy code settle it before measuring a transfer.
	if(donor.energy > donor.max_energy)
		return 0
	return max(0, min(donor.max_energy * 0.01, donor.energy, recipient.max_energy - recipient.energy))

/datum/sex_controller/proc/transfer_cycle_energy(mob/living/carbon/human/donor, mob/living/carbon/human/recipient, amount)
	var/energy_before = donor.energy
	donor.energy_add(-amount, award_athletics_xp = FALSE)
	var/energy_lost = energy_before - donor.energy
	if(energy_lost > 0)
		recipient.energy_add(energy_lost, award_athletics_xp = FALSE, ignore_infinite_stamina = TRUE)

/datum/sex_controller/proc/can_perform_action(action_type, incapacitated, mob/living/carbon/human/action_target = target, list/feedback)
	if(!action_type || QDELETED(action_target))
		return FALSE
	var/datum/sex_action/action = SEX_ACTION(action_type)
	if(istype(action, /datum/sex_action/chastityplay) && !chastity_content_enabled_for_pair(action_target))
		return FALSE
	if(!action.aural_consent_valid(user, action_target))
		return FALSE
	if(!inherent_perform_check(action_type, incapacitated))
		if(feedback)
			feedback["reason"] = "I can't do this in my current condition."
		return FALSE
	if(!action.can_perform(user, action_target, feedback))
		return FALSE
	return TRUE

/datum/sex_controller/proc/chastity_content_enabled_for(mob/living/carbon/human/H)
	if(!H)
		return FALSE
	if(!H.client?.prefs)
		return TRUE
	return !!H.client.prefs.chastenable

/datum/sex_controller/proc/chastity_content_enabled_for_pair(mob/living/carbon/human/action_target = target)
	if(!chastity_content_enabled_for(user))
		return FALSE
	if(action_target && action_target != user && !chastity_content_enabled_for(action_target))
		return FALSE
	return TRUE

/datum/sex_controller/proc/find_occupying_furniture()
	if(bed || table_or_pillory)
		return
	if(istype(user.loc, /obj/structure/closet) || istype(user.loc, /obj/structure/handcart)) // tom cruise, come out of the closet
		table_or_pillory = user.loc
		return
	if(target && isturf(target.loc)) // find target's bed/table
		if(!(target.mobility_flags & MOBILITY_STAND)) // if target is lying down
			bed = locate() in target.loc
			target_on_bed = TRUE
			if(!bed) // bed not found, try finding a table
				var/obj/structure/table/wood/table = locate() in target.loc
				table_or_pillory = table
		else // target standing up, check for pillory
			var/obj/structure/pillory/pillory = locate() in target.loc
			table_or_pillory = pillory
	if(!bed && !(user.mobility_flags & MOBILITY_STAND) && isturf(user.loc)) // find our bed
		bed = locate() in user.loc

/datum/sex_controller/proc/find_occupying_grass()
	if(grassy_knoll)
		return
	if(isturf(user.loc)) // find our grass
		grassy_knoll = locate() in user.loc

/datum/sex_controller/proc/find_ringing_collar()
	// A collar can be lost between cycles, including during another panel action.
	collar_bell_user = FALSE
	collar_bell_target = FALSE
	var/obj/item/clothing/neck/roguetown/collar
	collar = user.get_item_by_slot(SLOT_NECK)
	if(collar && istype(collar) && collar.bellsound)
		collar_bell_user = TRUE
		var/datum/component/squeak/bell = collar.GetComponent(/datum/component/squeak)
		if(bell && LAZYLEN(bell.override_squeak_sounds))
			collar_sounds = bell.override_squeak_sounds
		else
			collar_sounds = SFX_COLLARJINGLE
	if(!target)
		return
	collar = target.get_item_by_slot(SLOT_NECK)
	if(collar && istype(collar) && collar.bellsound)
		collar_bell_target = TRUE
		var/datum/component/squeak/bell = collar.GetComponent(/datum/component/squeak)
		if(bell && LAZYLEN(bell.override_squeak_sounds))
			collar_sounds = bell.override_squeak_sounds
		else
			collar_sounds = SFX_COLLARJINGLE

/datum/sex_controller/proc/inherent_perform_check(action_type, incapacitated)
	var/datum/sex_action/action = SEX_ACTION(action_type)
	if(user.stat != CONSCIOUS)
		return FALSE
	if(action.check_incapacitated && incapacitated)
		return FALSE
	return TRUE

/*
/datum/sex_controller/proc/remove_from_target_receiving()
	if(!target)
		return
	var/datum/sex_controller/target_con = target.sexcon
	if (user in target_con.receiving)
		target_con.receiving -= user
*/

/datum/sex_controller/proc/set_target(mob/living/carbon/human/new_target)
	if(new_target == target)
		return
	if(panel_tackle_pin)
		try_stop_current_action()
	clear_panel_triumph_action()
	next_panel_switch = null
	if(current_action && !panel_tackle_pin)
		try_stop_current_action()
	if(target)
		UnregisterSignal(target, COMSIG_QDELETING)
	target = QDELETED(new_target) ? null : new_target
	if(target)
		RegisterSignal(target, COMSIG_QDELETING, PROC_REF(clear_target))

/datum/sex_controller/proc/clear_target(datum/source)
	SIGNAL_HANDLER
	set_target(null)

/datum/sex_controller/proc/get_speed_multiplier()
	switch(speed)
		if(SEX_SPEED_SLUGGISH)
			return 0.6
		if(SEX_SPEED_LOW)
			return 1.0
		if(SEX_SPEED_MID)
			return 1.5
		if(SEX_SPEED_HIGH)
			return 2.0
		if(SEX_SPEED_EXTREME)
			return 2.5
		if(SEX_SPEED_LUDICROUS)
			return 3

/datum/sex_controller/proc/get_stamina_cost_multiplier()
	var/multiplier = 1.0
	switch(force)
		if(SEX_FORCE_LOW)
			multiplier = 1.0
		if(SEX_FORCE_MID)
			multiplier = 1.2
		if(SEX_FORCE_HIGH)
			multiplier = 1.4
		if(SEX_FORCE_EXTREME)
			multiplier = 1.6
		if(SEX_FORCE_LUDICROUS)
			multiplier = 1.8
	// A weak heart can't keep up with a rough pace
	if(force >= SEX_FORCE_HIGH && HAS_TRAIT(user, TRAIT_WEAK_HEART))
		multiplier *= 1.5
	return multiplier

/datum/sex_controller/proc/get_force_pleasure_multiplier(passed_force, giving)
	switch(passed_force)
		if(SEX_FORCE_LOW)
			if(giving)
				return 0.8
			else
				return 0.8
		if(SEX_FORCE_MID)
			if(giving)
				return 1.2
			else
				return 1.2
		if(SEX_FORCE_HIGH)
			if(giving)
				return 1.6
			else
				return 1.2
		if(SEX_FORCE_EXTREME)
			if(giving)
				return 2.0
			else
				return 0.8
		if(SEX_FORCE_LUDICROUS)
			if(giving)
				return 2.0
			else
				return 0.8

/datum/sex_controller/proc/get_force_pain_multiplier(passed_force)
	switch(passed_force)
		if(SEX_FORCE_LOW)
			return 0.5
		if(SEX_FORCE_MID)
			return 1.0
		if(SEX_FORCE_HIGH)
			return 2.0
		if(SEX_FORCE_EXTREME)
			return 3.0
		if(SEX_FORCE_LUDICROUS)
			return 4.0

/datum/sex_controller/proc/get_speed_pain_multiplier(passed_speed)
	switch(passed_speed)
		if(SEX_SPEED_SLUGGISH)
			return 0.4
		if(SEX_SPEED_LOW)
			return 0.8
		if(SEX_SPEED_MID)
			return 1.0
		if(SEX_SPEED_HIGH)
			return 1.2
		if(SEX_SPEED_EXTREME)
			return 1.4
		if(SEX_SPEED_LUDICROUS)
			return 1.6

/datum/sex_partner_panel/proc/get_force_string()
	switch(force)
		if(SEX_FORCE_LOW)
			return "<font color='#eac8de'>GENTLE</font>"
		if(SEX_FORCE_MID)
			return "<font color='#e9a8d1'>FIRM</font>"
		if(SEX_FORCE_HIGH)
			return "<font color='#f05ee1'>ROUGH</font>"
		if(SEX_FORCE_EXTREME)
			return "<font color='#d146f5'>BRUTAL</font>"
		if(SEX_FORCE_LUDICROUS)
			return "<font color='#d61a43'>FERAL</font>"

/datum/sex_partner_panel/proc/get_speed_string()
	switch(speed)
		if(SEX_SPEED_SLUGGISH)
			return "<font color='#ece2e9'>TANTRIC</font>"
		if(SEX_SPEED_LOW)
			return "<font color='#eac8de'>SLOW</font>"
		if(SEX_SPEED_MID)
			return "<font color='#e9a8d1'>STEADY</font>"
		if(SEX_SPEED_HIGH)
			return "<font color='#f05ee1'>QUICK</font>"
		if(SEX_SPEED_EXTREME)
			return "<font color='#d146f5'>UNRELENTING</font>"
		if(SEX_SPEED_LUDICROUS)
			return "<font color='#d61a43'>FURIOUS</font>"

/datum/sex_controller/proc/get_manual_arousal_string()
	switch(manual_arousal)
		if(SEX_MANUAL_AROUSAL_DEFAULT)
			return "<font color='#eac8de'>NATURAL</font>"
		if(SEX_MANUAL_AROUSAL_UNAROUSED)
			return "<font color='#e9a8d1'>UNAROUSED</font>"
		if(SEX_MANUAL_AROUSAL_PARTIAL)
			return "<font color='#f05ee1'>PARTIALLY ERECT</font>"
		if(SEX_MANUAL_AROUSAL_FULL)
			return "<font color='#d146f5'>FULLY ERECT</font>"

/datum/sex_controller/proc/get_knot_synonym()
	return pick(list("knot", "knot", "bulb", "plug"))

/datum/sex_controller/proc/get_generic_force_adjective(is_stealth = FALSE)
	if(is_stealth)
		return pick(stealth_force_adjectives)
	switch(force)
		if(SEX_FORCE_LOW)
			return pick(low_force_adjectives)
		if(SEX_FORCE_MID)
			return pick(mid_force_adjectives)
		if(SEX_FORCE_HIGH)
			return pick(high_force_adjectives)
		if(SEX_FORCE_EXTREME)
			return pick(extreme_force_adjectives)
		if(SEX_FORCE_LUDICROUS)
			return pick(ludicrous_force_adjectives)

/datum/sex_controller/proc/spanify_force(string)
	switch(force)
		if(SEX_FORCE_LOW)
			return "<span class='love_low'>[string]</span>"
		if(SEX_FORCE_MID)
			return "<span class='love_mid'>[string]</span>"
		if(SEX_FORCE_HIGH)
			return "<span class='love_high'>[string]</span>"
		if(SEX_FORCE_EXTREME)
			return "<span class='love_extreme'>[string]</span>"
		if(SEX_FORCE_LUDICROUS)
			return "<span class='love_ludicrous'>[string]</span>"

/// These callbacks run from completed on_perform steps, never from button/start events.
/// Extend existing effects without reapplying penalties, traits or notification messages.
/datum/sex_controller/proc/refresh_existing_panel_effect(mob/living/recipient, effect_type, refresh_duration = null)
	if(!istype(recipient) || QDELETED(recipient) || !ispath(effect_type, /datum/status_effect) || ispath(effect_type, /datum/status_effect/debuff/stuffed))
		return FALSE
	if(!istype(user) || QDELETED(user) || !user.client?.prefs?.sexable || !recipient.client?.prefs?.sexable)
		return FALSE
	var/datum/status_effect/existing = recipient.has_status_effect(effect_type)
	if(!istype(existing) || QDELETED(existing) || existing.duration <= world.time)
		return FALSE
	if(isnull(refresh_duration))
		refresh_duration = initial(existing.duration)
	if(!isnum(refresh_duration) || refresh_duration <= 0)
		return FALSE
	existing.duration = max(existing.duration, world.time + refresh_duration)
	return TRUE

/datum/sex_controller/proc/refresh_completed_panel_effects(datum/sex_action/action)
	if(!panel_tackle_pin && !panel_switch_still_active(panel_action_session))
		return
	if(!istype(action) || QDELETED(user) || QDELETED(target))
		return
	var/neck_contact = force >= SEX_FORCE_HIGH && (istype(action, /datum/sex_action/throat_sex) || istype(action, /datum/sex_action/blowjob) || istype(action, /datum/sex_action/force_blowjob))
	if(!action.knot_on_finish && !neck_contact)
		return
	// Delivery callbacks can sleep; do not sustain an effect after the pair separates.
	if(!Adjacent_Or_Closet(target))
		return
	var/mob/living/carbon/human/donor
	var/mob/living/carbon/human/recipient
	var/receiving_parts = SEX_PART_ANUS | SEX_PART_CUNT | SEX_PART_JAWS
	if((action.user_sex_part & SEX_PART_COCK) && (action.target_sex_part & receiving_parts))
		donor = user
		recipient = target
	else if((action.target_sex_part & SEX_PART_COCK) && (action.user_sex_part & receiving_parts))
		donor = target
		recipient = user
	if(!istype(recipient) || !istype(donor) || donor == recipient)
		return
	if(neck_contact)
		apply_panel_neck_wear(donor, recipient)
	if(!action.knot_on_finish)
		return
	refresh_existing_panel_effect(recipient, /datum/status_effect/knot_gaped)
	var/datum/sex_controller/recipient_controller = recipient.sexcon
	if(recipient_controller?.get_received_knot(donor))
		refresh_existing_panel_effect(recipient, /datum/status_effect/knot_fucked_stupid)

/// Once per completed cycle, regardless of how many organs or contact effects are involved.
/datum/sex_controller/proc/apply_panel_neck_wear(mob/living/carbon/human/donor, mob/living/carbon/human/recipient)
	var/obj/item/clothing/gear = recipient.wear_neck
	if(!istype(gear) || QDELETED(gear) || gear.loc != recipient || gear.obj_broken || !gear.max_integrity || !gear.integrity_failure)
		return
	if((gear.resistance_flags & INDESTRUCTIBLE) || HAS_TRAIT(gear, TRAIT_NODROP) || HAS_TRAIT(gear, TRAIT_NO_SELF_UNEQUIP))
		return
	if(istype(gear, /obj/item/clothing/neck/roguetown/cursed_collar) || istype(gear, /obj/item/clothing/neck/roguetown/gorget/cursed_collar))
		return
	// A detached Dullahan head can participate without putting any strain on the neck.
	if(!recipient.get_bodypart(BODY_ZONE_HEAD))
		return
	// Tiny participants only make external contact in this direction.
	if(recipient == user && HAS_TRAIT(recipient, TRAIT_TINY) && !HAS_TRAIT(donor, TRAIT_TINY))
		return
	var/obj/item/organ/penis/pintle = donor.getorganslot(ORGAN_SLOT_PENIS)
	// Endowed by Baotha uses the Large size plus a trait.
	if(!pintle || pintle.penis_size != MAX_PENIS_SIZE || !donor.sexcon || donor.sexcon.considered_limp())
		return

	// Drop before breaking to preserve repairability and prevent a second fling from Loose Straps.
	recipient.damage_armor_for_removal(gear, 6 * (force - SEX_FORCE_MID), null, allow_container_drop = TRUE)
	if(QDELETED(gear) || !gear.obj_broken || QDELETED(recipient))
		return
	recipient.update_fov_angles()
	find_ringing_collar()
	// Use the normal drop location inside containers.
	if(!isturf(recipient.loc) || gear.loc != recipient.loc)
		return
	var/list/choices = list()
	for(var/direction in GLOB.alldirs)
		var/turf/open/destination = get_step(gear, direction)
		if(!istype(destination) || isgroundlessturf(destination))
			continue
		if(!destination.is_blocked_turf() && gear.Adjacent(destination))
			choices += destination
	if(!length(choices))
		return
	// A thrower would add movement and Throwing Arm bonuses to the one-tile toss.
	if(gear.throw_at(pick(choices), 1, 6, spin = FALSE))
		recipient.visible_message(span_warning("[gear] snaps loose and flies off [recipient]!"), span_warning("My [gear] snaps loose and flies off!"))
		playsound(recipient, 'sound/misc/obj_toss.ogg', 100, TRUE)

/datum/sex_controller/proc/try_pelvis_crush(mob/living/carbon/human/target)
	if(istype(user.rmb_intent, /datum/rmb_intent/strong) && force > SEX_FORCE_MID)
		var/refreshed = refresh_existing_panel_effect(target, /datum/status_effect/quivering)
		if(refreshed)
			refresh_existing_panel_effect(target, STATUS_EFFECT_OFFBALANCED, 30 SECONDS)
		if(!refreshed && prob(10) && !target.has_status_effect(/datum/status_effect/quivering))
			target.apply_status_effect(/datum/status_effect/quivering)
			target.confused += 25
			target.OffBalance(30 SECONDS)
		if(user?.client?.prefs?.extreme_erp && target?.client?.prefs?.extreme_erp)
			// Original fracture check retained for rollback.
			// if(!target.has_wound(/datum/wound/fracture/groin))
			// Protect only the fracture; the other effects of this action still apply.
			if(!HAS_TRAIT(target, TRAIT_RESILIENT_LOVER) && !target.has_wound(/datum/wound/fracture/groin))
				var/obj/item/organ/penis/pintle = get_penetrating_pintle(target)
				if(prob(pintle?.is_massive() ? PELVIS_CRUSH_CHANCE_MASSIVE : PELVIS_CRUSH_CHANCE))
					var/obj/item/bodypart/groin = target.get_bodypart(check_zone(BODY_ZONE_PRECISE_GROIN))
					groin.add_wound(/datum/wound/fracture)

/datum/sex_controller/proc/try_belly_pop(mob/living/carbon/human/target)
	var/list/excluded = get_extreme_content_excluded_mobs(user)
	if(istype(user.rmb_intent, /datum/rmb_intent/strong) && force == SEX_FORCE_LUDICROUS)
		if(user?.client?.prefs?.extreme_erp && target?.client?.prefs?.extreme_erp)
			var/refreshed = refresh_existing_panel_effect(target, /datum/status_effect/quivering)
			if(refreshed)
				refresh_existing_panel_effect(target, STATUS_EFFECT_OFFBALANCED, 30 SECONDS)
			if(!refreshed && prob(10) && !target.has_status_effect(/datum/status_effect/quivering))
				target.apply_status_effect(/datum/status_effect/quivering)
				target.confused += 25
				target.OffBalance(30 SECONDS)
			if(!HAS_TRAIT(target, TRAIT_RESILIENT_LOVER) && !target.has_wound(/datum/wound/slash/disembowel))
				if(popwarning == FALSE)
					to_chat(user, span_danger("[target]'s body is straining around my shaft; I may <b><i>BREAK</i></b> them if I keep going."))
					to_chat(target, span_danger("[user] is being too rough... my skin can't take much more!"))
					popwarning = TRUE
				if(prob(5))
					var/obj/item/bodypart/belly = target.get_bodypart(check_zone(BODY_ZONE_PRECISE_STOMACH))
					user.visible_message(span_userdanger("[user]'s tip tears open [target]'s belly, their organs spilling out in a bloody burst!"), ignored_mobs = excluded)
					belly.add_wound(/datum/wound/slash/disembowel)
					popwarning = FALSE

/datum/sex_controller/proc/try_skull_crack(mob/living/carbon/human/target)
	if(istype(user.rmb_intent, /datum/rmb_intent/strong) && force > SEX_FORCE_MID)
		if(prob(10) && !target.has_status_effect(/datum/status_effect/quivering))
			target.apply_status_effect(/datum/status_effect/quivering)
			target.confused += 25
			target.OffBalance(30 SECONDS)
		if(user?.client?.prefs?.extreme_erp && target?.client?.prefs?.extreme_erp)
			if(!HAS_TRAIT(target, TRAIT_RESILIENT_LOVER) && !target.has_wound(/datum/wound/fracture/head))
				if(prob(10))
					var/obj/item/bodypart/skull = target.get_bodypart(check_zone(BODY_ZONE_HEAD))
					skull.add_panel_wound(/datum/wound/fracture/head)

/datum/sex_controller/proc/can_deal_extreme_panel_oxygen(mob/living/carbon/human/recipient)
	return istype(user?.rmb_intent, /datum/rmb_intent/strong) && force == SEX_FORCE_LUDICROUS \
		&& user.erp_panel_extreme_enabled() && recipient?.erp_panel_extreme_enabled()

/datum/sex_controller/proc/try_brain_crush(mob/living/carbon/human/target)
	if(can_deal_extreme_panel_oxygen(target))
		if(prob(10) && !target.has_status_effect(/datum/status_effect/quivering))
			target.apply_status_effect(/datum/status_effect/quivering)
			target.confused += 25
			target.OffBalance(30 SECONDS)
		if(!HAS_TRAIT(target, TRAIT_RESILIENT_LOVER))
			var/has_breathplay_safety = HAS_TRAIT(target, TRAIT_PANEL_OXYGEN_SAFETY)
			if(popwarning == FALSE)
				if(!has_breathplay_safety)
					to_chat(user, span_danger("I can feel [target]'s brain squishing around my shaft; I may <b><i>END</i></b> them if I keep going."))
				to_chat(target, span_danger("My... mind feels... fuzzy... [user] needs to... stop..."))
				popwarning = TRUE
			if(prob(1))
				var/list/excluded = get_extreme_content_excluded_mobs(user)
				user.visible_message(span_userdanger("[user]'s shaft delves too deep into [target]'s ear; a horrible <i>SQLCH</i> is heard as [target] goes limp!"), vision_distance = (do_subtle_action ? 1 : DEFAULT_MESSAGE_RANGE), ignored_mobs = excluded)
				if(has_breathplay_safety)
					target.adjust_panel_oxygen_loss(300, src, use_damage_event = TRUE)
				else
					target.apply_damage(300, OXY)
				popwarning = FALSE

/datum/sex_controller/proc/try_jaw_crush(mob/living/carbon/human/target)
	if(istype(user.rmb_intent, /datum/rmb_intent/strong) && force > SEX_FORCE_MID)
		if(user?.client?.prefs?.extreme_erp && target?.client?.prefs?.extreme_erp)
			// Original fracture check retained; only the panel jaw fracture is blocked by the quirk.
			// if(!target.has_wound(/datum/wound/fracture/mouth))
			if(!HAS_TRAIT(target, TRAIT_RESILIENT_LOVER) && !target.has_wound(/datum/wound/fracture/mouth))
				if(prob(10))
					var/obj/item/bodypart/mouth = target.get_bodypart(check_zone(BODY_ZONE_PRECISE_MOUTH))
					mouth.add_wound(/datum/wound/fracture)
		var/refreshed = FALSE
		if(!target.has_wound(/datum/wound/fracture/mouth))
			refreshed = refresh_existing_panel_effect(target, /datum/status_effect/jaw_gaped)
			if(refreshed)
				refresh_existing_panel_effect(target, /datum/status_effect/debuff/dazed)
		if(!refreshed && prob(10) && !target.has_status_effect(/datum/status_effect/jaw_gaped) && !target.has_wound(/datum/wound/fracture/mouth))
			target.apply_status_effect(/datum/status_effect/jaw_gaped)
			target.apply_status_effect(/datum/status_effect/debuff/dazed)

/datum/status_effect/quivering
	id = "quivering"
	duration = 15 MINUTES
	status_type = STATUS_EFFECT_UNIQUE
	alert_type = /atom/movable/screen/alert/status_effect/quivering
	effectedstats = list("speed" = -2)

/atom/movable/screen/alert/status_effect/quivering
	name = "Quivering"
	desc = "I can barely walk..."
	icon_state = "quivering"

/datum/proc/deadite_sex_infect_attempt(mob/living/carbon/human/top, mob/living/carbon/human/bottom)

	if(!top || !bottom || !top.mind || !bottom.mind)
		return
	var/datum/antagonist/zombie/ZMtop
	var/datum/antagonist/zombie/ZMbottom
	var/infection_probability = 40
	if(top.mind.has_antag_datum(/datum/antagonist/zombie))
		ZMtop = top.mind.has_antag_datum(/datum/antagonist/zombie/)

	if(bottom.mind.has_antag_datum(/datum/antagonist/zombie))
		ZMbottom = bottom.mind.has_antag_datum(/datum/antagonist/zombie/)

	if(ZMtop && ZMbottom)
		return

	if(ZMtop && ZMtop.has_turned && !ZMbottom)
		if(prob(infection_probability))
			var/answer = tgui_alert(top, "Spread HER gift?", "Please answer in [DisplayTimeText(200)]!", list("Yae","Nae"),200)
			if(!answer || answer == "Nae")
				return
			if(answer == "Yae")
				bottom.zaids_check()
		return

	if(ZMbottom && ZMbottom.has_turned && !ZMtop)
		if(prob(infection_probability))
			var/answer = tgui_alert(bottom, "Spread HER gift?", "Please answer in [DisplayTimeText(200)]!", list("Yae","Nae"),200)
			if(!answer || answer == "Nae")
				return
			if(answer == "Yae")
				top.zaids_check()
		return
///Making sure there're not any other antag or immune, then applies zombie infection
/mob/living/carbon/human/proc/zaids_check()
	if(!mind)
		return
	if(mind.has_antag_datum(/datum/antagonist/vampire))
		return
	if(mind.has_antag_datum(/datum/antagonist/werewolf))
		return
	if(mind.has_antag_datum(/datum/antagonist/zombie))
		return
	if(mind.has_antag_datum(/datum/antagonist/skeleton))
		return
	if(HAS_TRAIT(src, TRAIT_ZOMBIE_IMMUNE))
		return
	return apply_status_effect(/datum/status_effect/zombie_infection)

#undef SEX_ZONE_NULL
#undef SEX_ZONE_GROIN
#undef SEX_ZONE_GROIN_GRAB
#undef SEX_ZONE_L_FOOT
#undef SEX_ZONE_R_FOOT
#undef SEX_ZONE_MOUTH
#undef SEX_ZONE_CHEST
#undef SEX_ZONE_CHEST_GRAB
#undef SEX_ZONE_EARS
#undef SEX_ZONE_EARS_GRAB

/datum/sex_controller/proc/get_tailmaw_fluid()
	var/obj/item/organ/tail/manticore/tail = get_manticore_tail(user)
	return istype(tail) ? tail.get_fluid_reagent() : /datum/reagent/erpjuice/femcum

/datum/sex_controller
	var/list/next_panel_switch
	var/mob/living/carbon/human/panel_switch_target
	var/panel_switch_finishing = FALSE

/datum/sex_controller/proc/is_owned_panel_action()
	if(QDELETED(src) || QDELETED(user))
		return FALSE
	return panel_owner ? user.sexcon == panel_owner && (src in panel_owner.extra_panel_actions) : user.sexcon == src

/datum/sex_controller/proc/get_outgoing_panel_actions()
	var/list/actions = list()
	if(current_action)
		actions += src
	for(var/datum/sex_controller/other in extra_panel_actions)
		if(other.current_action)
			actions += other
	return actions

/// Reuse idle controllers. A finishing loop still owns its slot until its callback returns.
/datum/sex_controller/proc/free_panel_action()
	if(!current_action && !panel_switch_finishing)
		return src
	for(var/datum/sex_controller/other in extra_panel_actions)
		if(!other.current_action && !other.panel_switch_finishing)
			return other
	var/datum/sex_controller/slot = new(user)
	slot.panel_owner = src
	LAZYADD(extra_panel_actions, slot)
	return slot

/// Count reservations from both directions, including actions started by other partners.
/datum/sex_controller/proc/panel_parts_available(parts, obj/item/required_item, datum/sex_controller/ignore, mob/living/carbon/human/partner, revalidating = FALSE, action_type)
	if(!parts && !required_item)
		return TRUE
	var/occupied = SEX_PART_NULL
	var/pintles = 0
	var/ears = 0
	// A toy needs a free ear even when a retained knot has no running action.
	var/ear_toy = (parts & SEX_PART_EARS) && istype(required_item, /obj/item/dildo)
	var/count_ear_knot = (parts & SEX_PART_EARS) && knotted_status == KNOTTED_AS_BTM && knotted_part_partner == SEX_PART_EARS
	if(count_ear_knot && partner == knotted_owner && (action_type == /datum/sex_action/aural || action_type == /datum/sex_action/knot_grinding))
		count_ear_knot = FALSE
	var/hands_needed = 1 // Include the requested hand action.
	// A running action and its retained tie share a slot. A new action with
	// the same partner replaces that tie, and a double action replaces both.
	var/list/tied_partners
	if((parts & SEX_PART_COCK) && !(parts & PANEL_BOTH_PINTLES) && knotted_status == KNOTTED_AS_TOP && !knot_uses_both && double_penis_type())
		tied_partners = list(knotted_recipient)
		if(second_outgoing_knot)
			tied_partners += second_outgoing_knot.knotted_recipient
		tied_partners -= partner
	// Read the main slot, incoming actions and extra slots in place. Solo actions
	// are outgoing only, so no slot appears in both lists.
	var/incoming_count = length(panel_triumph_actions)
	for(var/i in 0 to incoming_count + length(extra_panel_actions))
		var/datum/sex_controller/slot = src
		if(i)
			slot = i <= incoming_count ? panel_triumph_actions[i] : extra_panel_actions[i - incoming_count]
		if(slot == ignore || QDELETED(slot) || !slot.current_action)
			continue
		if(slot.desire_stop)
			// A new action must not take a queued switch's hand. Running actions have priority.
			if(!revalidating && (parts & PANEL_HAND) && slot.user == user && slot.next_panel_switch)
				var/datum/sex_action/queued = SEX_ACTION(slot.next_panel_switch["type"])
				if(queued?.reserve_user & PANEL_HAND)
					hands_needed++
			continue
		if(required_item && slot.panel_item == required_item)
			return FALSE
		var/used = slot.user == user ? slot.panel_user_parts : slot.panel_target_parts
		if(!(parts & used))
			continue
		var/datum/sex_action/running = SEX_ACTION(slot.current_action)
		used &= ~(slot.user == user ? running.passive_user_parts : running.passive_target_parts)
		if(used & SEX_PART_COCK)
			pintles += (used & PANEL_BOTH_PINTLES) ? 2 : 1
			if(tied_partners)
				tied_partners -= (slot.user == user ? slot.target : slot.user)
		if(used & SEX_PART_EARS)
			ears++
			if(istype(slot.panel_item, /obj/item/dildo))
				ear_toy = TRUE
			else if(slot.current_action == /datum/sex_action/knot_grinding || (slot.user == knotted_owner && slot.current_action == /datum/sex_action/aural))
				count_ear_knot = FALSE
		if(used & PANEL_HAND)
			hands_needed++
		occupied |= used
	if(parts & occupied & ~(SEX_PART_COCK | SEX_PART_EARS | PANEL_HAND))
		return FALSE
	if((parts & SEX_PART_COCK) && (pintles + length(tied_partners) + ((parts & PANEL_BOTH_PINTLES) ? 2 : 1) > (double_penis_type() ? 2 : 1)))
		return FALSE
	if((parts & SEX_PART_EARS) && ears + (ear_toy && count_ear_knot) >= 2)
		return FALSE
	if(parts & PANEL_HAND)
		// A grab counts as one usable hand only for panel actions.
		for(var/index in 1 to length(user.held_items))
			var/obj/item/grabbing/grip = user.held_items[index]
			if(grip)
				if(!istype(grip) || QDELETED(grip) || grip.grabbee != user)
					continue
				var/atom/movable/held_target = grip.grabbed
				if(QDELETED(held_target))
					continue
			if(!user.has_hand_for_held_index(index, TRUE) || user.check_arm_grabbed(index))
				continue
			hands_needed--
			if(!hands_needed)
				return TRUE
		return FALSE
	return TRUE

/datum/sex_controller/proc/can_reserve_action(datum/sex_action/action, mob/living/carbon/human/partner, datum/sex_controller/ignore, revalidating = FALSE)
	var/obj/item/required_item = action.get_panel_item(user, partner)
	if(revalidating && (!ignore || ignore.panel_item != required_item || (required_item && QDELETED(required_item))))
		return FALSE
	var/actor_parts = action.panel_parts(user, partner, TRUE)
	var/partner_parts = action.panel_parts(user, partner, FALSE)
	if(user == partner)
		actor_parts |= partner_parts
	if(revalidating && (actor_parts != ignore.panel_user_parts || partner_parts != ignore.panel_target_parts))
		return FALSE
	if(user == partner)
		return panel_parts_available(actor_parts, required_item, ignore, partner, revalidating, action.type)
	return panel_parts_available(actor_parts & ~action.passive_user_parts, required_item, ignore, partner, revalidating, action.type) && partner.sexcon.panel_parts_available(partner_parts & ~action.passive_target_parts, required_item, ignore, user, action_type = action.type)

/datum/sex_controller/proc/reservation_still_valid(datum/sex_action/action)
	return user.sexcon.can_reserve_action(action, target, src, revalidating = TRUE)

/datum/sex_controller/proc/wait_for_panel_action(delay, mob/living/carbon/human/partner, datum/callback/action_checks, mob/living/carbon/human/mounted_rider)
	if(panel_tackle_pin)
		return do_after(user, delay, target = partner, progress = show_progress, extra_checks = action_checks, use_action_lock = FALSE)

	var/datum/sex_controller/owner = panel_owner || src
	var/mob/living/carbon/human/actor = user
	if(actor.doing && !owner.panel_delays)
		return FALSE
	actor.doing = TRUE
	owner.panel_delays++
	var/datum/callback/checks = CALLBACK(src, PROC_REF(panel_delay_active), action_checks)
	var/completed
	if(mounted_rider)
		completed = move_after(actor, delay, target = partner, progress = show_progress, extra_checks = checks, use_action_lock = FALSE)
	else
		completed = do_after(actor, delay, target = partner, progress = show_progress, extra_checks = checks, use_action_lock = FALSE)
	owner.panel_delays--
	if(!owner.panel_delays && !QDELETED(actor))
		actor.doing = FALSE
	return completed

/datum/sex_controller/proc/panel_delay_active(datum/callback/action_checks)
	return user?.doing && action_checks.Invoke()

/datum/sex_controller/proc/panel_switch_pair_available()
	return is_owned_panel_action() && !QDELETED(target) && !QDELETED(target.sexcon) && user.erp_panel_enabled() && target.erp_panel_enabled()

/datum/sex_controller/proc/get_panel_mounted_rider()
	if(user == target || !isturf(user.loc) || user.loc != target.loc)
		return null
	var/mob/living/carbon/human/mounted_rider
	if(user.buckled == target)
		mounted_rider = user
	else if(target.buckled == user)
		mounted_rider = target
	else
		return null

	var/mob/living/carbon/human/carrier = mounted_rider.buckled
	if(!carrier.buckle_lying)
		return mounted_rider
	var/datum/component/taur_mount/taur_mount = carrier.GetComponent(/datum/component/taur_mount)
	if(taur_mount?.underbelly_captive == mounted_rider)
		return mounted_rider
	return null

/datum/sex_controller/proc/panel_switch_still_active(session, mob/living/carbon/human/mounted_rider = null)
	if(session != panel_action_session || !current_action || desire_stop || target != panel_switch_target || !panel_switch_pair_available())
		return FALSE
	return !mounted_rider || get_panel_mounted_rider() == mounted_rider

/datum/sex_controller/proc/update_partner_panel_access(mob/living/carbon/human/partner)
	update_all_accessible_body_zones()
	if(partner != user)
		partner.sexcon.update_all_accessible_body_zones()

/datum/sex_controller/proc/select_partner_action(mob/living/carbon/human/partner, action_type)
	var/datum/sex_action/action = SEX_ACTION(action_type)
	if(!action || QDELETED(partner) || QDELETED(partner.sexcon))
		return
	var/datum/sex_controller/active = get_action_panel_for(partner, action_type)
	if(active)
		active.try_stop_current_action()
		return
	update_partner_panel_access(partner)
	if(!can_perform_action(action_type, user.erp_panel_incapacitated(), partner))
		return
	for(var/datum/sex_controller/slot in get_outgoing_panel_actions())
		if(slot.target == partner && slot.next_panel_switch)
			slot.next_panel_switch = null
		if(slot.panel_tackle_pin)
			if(slot.target == partner)
				slot.try_start_action(action_type)
			return
	if(!can_reserve_action(action, partner))
		// Keep the existing same-partner switch when a single action can be replaced.
		for(var/datum/sex_controller/slot in get_outgoing_panel_actions())
			if(slot.target != partner || slot.desire_stop || slot.panel_switch_finishing)
				continue
			if((slot.panel_user_parts & PANEL_BOTH_PINTLES) || action.uses_both_cocks)
				continue
			if(can_reserve_action(action, partner, slot))
				slot.try_stop_current_action()
				slot.next_panel_switch = list("type" = action_type, "user_location" = user.loc, "target_location" = partner.loc)
				return
		to_chat(user, span_notice("I don't have the free body parts or item needed for that action."))
		return
	var/datum/sex_controller/available = free_panel_action()
	available.set_target(partner)
	available.try_start_action(action_type)

/datum/sex_controller/proc/finish_panel_switch(session)
	if(session != panel_action_session || !current_action)
		return
	if(panel_tackle_pin)
		stop_current_action(session)
		return
	var/mob/living/carbon/human/previous_target = panel_switch_target
	panel_switch_finishing = TRUE
	try
		stop_current_action(session)
	catch(var/exception/error)
		panel_switch_finishing = FALSE
		panel_switch_target = null
		next_panel_switch = null
		throw error
	panel_switch_finishing = FALSE
	panel_switch_target = null
	var/list/followup = next_panel_switch
	next_panel_switch = null
	if(!followup || target != previous_target || !panel_switch_pair_available() || (user.doing && !user.sexcon.panel_delays) || user.loc != followup["user_location"] || target.loc != followup["target_location"])
		return
	var/datum/sex_action/next_action = SEX_ACTION(followup["type"])
	if(next_action && !user.sexcon.get_action_panel_for(target, next_action.type) && user.sexcon.can_reserve_action(next_action, target))
		try_start_action(next_action.type)

/// A browser window belongs to one ordered player-partner pair. Opening it does not assign an action slot.
/datum/sex_partner_panel
	var/datum/sex_controller/owner
	var/mob/living/carbon/human/partner
	var/window_id
	var/datum/browser/popup
	var/action_category = SEX_CATEGORY_MISC
	var/static/next_window_id = 0
	var/last_percent
	var/last_activity
	var/speed = SEX_SPEED_MID
	var/force = SEX_FORCE_MID
	var/do_until_finished = TRUE
	var/do_subtle_action = FALSE
	var/do_knot_action = FALSE
	var/do_knot_action_as_bottom = FALSE

/datum/sex_partner_panel/New(datum/sex_controller/panel_owner, mob/living/carbon/human/panel_partner)
	owner = panel_owner
	partner = panel_partner
	var/datum/sex_controller/running = owner.get_action_panel_for(partner)
	if(running)
		speed = running.speed
		force = running.force
		do_until_finished = running.do_until_finished
		do_subtle_action = running.do_subtle_action
		do_knot_action = running.do_knot_action
		do_knot_action_as_bottom = running.do_knot_action_as_bottom
	window_id = "sexcon_[++next_window_id]"
	RegisterSignal(partner, COMSIG_QDELETING, PROC_REF(on_panel_closed))
	RegisterSignal(owner.user, COMSIG_MOB_LOGOUT, PROC_REF(on_panel_closed))

/datum/sex_partner_panel/Destroy()
	if(!QDELETED(owner))
		LAZYREMOVE(owner.partner_panels, partner)
	var/client/client = owner?.user?.client
	if(client)
		client.open_popups -= window_id
		if(popup?.user)
			popup.close()
	QDEL_NULL(popup)
	UnregisterSignal(partner, COMSIG_QDELETING)
	UnregisterSignal(owner?.user, COMSIG_MOB_LOGOUT)
	owner = null
	partner = null
	return ..()

/datum/sex_partner_panel/proc/on_panel_closed()
	SIGNAL_HANDLER
	qdel(src)

/datum/sex_partner_panel/proc/get_page()
	return {"
	<style>
		.sexcon-row { text-align: center; margin: 5px 0; }
		.sexcon-meter { height: 17px; position: relative; margin: 4px; background: #30262e; border: 1px solid #67455c; }
		#sexcon-fill { height: 100%; background: #9a4479; }
		#sexcon-percent { position: absolute; top: 0; width: 100%; text-align: center; line-height: 17px; color: white; }
		#sexcon-search {
			box-sizing: border-box;
			width: calc(100% - 8px);
			margin: 4px 0;
			padding: 4px 8px;
			border: 1px solid #7b5353;
			border-radius: 0;
			background: rgba(0, 0, 0, 0.4);
			color: #eac0b9;
			font: 14px/18px Pterra, Georgia, serif;
		}
		#sexcon-search::placeholder { color: #aa8f8f; opacity: 1; }
		#sexcon-search:hover { background: #000; }
		#sexcon-search:focus { background: #000; border-color: #eac0b9; outline: none; }
		#sexcon-actions { margin: 5px 1%; text-align: left; }
		.sexcon-choice { display: inline-block; width: 50%; text-align: center; vertical-align: middle; margin: 2px 0; }
	</style>
	<div class='sexcon-meter'><div id='sexcon-fill' style='width:[last_percent]%'></div><div id='sexcon-percent'>Arousal [last_percent]%</div></div>
	<div id='sexcon-content'>[owner.get_partner_panel_html(src)]</div>
	<script>
	function updateArousal(percent) {
		document.getElementById('sexcon-fill').style.width = percent + '%';
		document.getElementById('sexcon-percent').innerText = 'Arousal ' + percent + '%';
	}
	function filterActions() {
		var query = document.getElementById('sexcon-search').value.toLowerCase();
		var entries = document.getElementById('sexcon-actions').getElementsByTagName('div');
		var count = 0;
		for (var i = 0; i < entries.length; i++) {
			var entry = entries.item(i);
			var match = query ? (entry.textContent || entry.innerText).toLowerCase().indexOf(query) >= 0 : entry.getAttribute('data-current') == '1';
			entry.style.display = match ? 'inline-block' : 'none';
			if (match) count++;
		}
		document.getElementById('sexcon-empty').style.display = count ? 'none' : 'block';
	}
	function refreshPanel(content, clearSearch) {
		var field = document.getElementById('sexcon-search');
		var focused = field === document.activeElement;
		var query = field.value;
		document.getElementById('sexcon-content').innerHTML = content;
		field = document.getElementById('sexcon-search');
		if (clearSearch != '1') field.value = query;
		if (focused) field.focus();
		filterActions();
	}
	filterActions();
	</script>
	"}

/datum/sex_partner_panel/proc/refresh_content(clear_search = FALSE)
	if(!popup || !owner?.user?.client || QDELETED(partner))
		return
	owner.user << output(list2params(list(owner.get_partner_panel_html(src), "[clear_search]")), "[window_id].browser:refreshPanel")

/datum/sex_partner_panel/proc/show()
	var/mob/living/carbon/human/user = owner?.user
	if(!user?.client || !owner.is_owned_panel_action() || QDELETED(partner) || QDELETED(partner.sexcon))
		return
	var/first_open = !popup
	if(first_open)
		popup = new(user, window_id, "Sate Desire - [html_encode(partner.get_visible_name())]", 560, 640)
	last_percent = clamp(round(owner.arousal * 100 / ACTIVE_EJAC_THRESHOLD), 0, 100)
	popup.set_content(get_page())
	popup.open(FALSE)
	if(first_open)
		register_window_close()

/datum/sex_partner_panel/proc/register_window_close()
	set waitfor = FALSE
	for(var/i in 1 to 10)
		var/mob/living/carbon/human/user = owner?.user
		if(QDELETED(src) || !user?.client)
			return
		if(winexists(user, window_id))
			if(!QDELETED(src) && user.client)
				winset(user, window_id, "on-close=\".windowclose [REF(src)]\"")
			return

/datum/sex_partner_panel/Topic(href, href_list)
	var/mob/living/carbon/human/user = owner?.user
	if(QDELETED(src) || !user || usr != user || !owner.is_owned_panel_action())
		return
	if(href_list["close"])
		QDEL_NULL(popup)
		qdel(src)
		return
	if(QDELETED(partner) || !user.erp_panel_enabled() || !partner.erp_panel_enabled())
		return
	var/task = href_list["task"]
	switch(task)
		if("action")
			owner.select_partner_action(partner, text2path(href_list["action_type"]))
		if("stop")
			var/action_type = text2path(href_list["action_type"])
			if(!action_type)
				return
			for(var/datum/sex_controller/slot in owner.get_outgoing_panel_actions())
				if(slot.current_action != action_type)
					continue
				if(href_list["controller"])
					if(href_list["controller"] != REF(slot) || href_list["session"] != "[slot.panel_action_session]")
						continue
				else if(slot.target != partner)
					continue
				slot.try_stop_current_action()
				break
		if("partner")
			for(var/mob/living/carbon/human/member in owner.get_linked_participants())
				if(member != user && REF(member) == href_list["participant"])
					user.open_erp_panel_on_target(member)
					break
			return
		if("category_misc")
			action_category = SEX_CATEGORY_MISC
		if("category_hands")
			action_category = SEX_CATEGORY_HANDS
		if("category_penetrate")
			action_category = SEX_CATEGORY_PENETRATE
		if("refresh")
			show()
			return
		else
			change_setting(task)
	if(!QDELETED(src))
		if(task == "action" || task == "stop")
			owner.update_panel_activity(src)
		refresh_content(task in list("category_misc", "category_hands", "category_penetrate"))
