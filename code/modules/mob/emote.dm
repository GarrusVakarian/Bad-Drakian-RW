/// Map each enclosed listener to the object visible on the map, including chests in handcarts.
GLOBAL_LIST_EMPTY(container_chat_anchors)

/mob/living/proc/set_chat_container(obj/container, atom/visual_anchor = container)
	// Login and logout update player_list before their signals, even during a body transfer.
	if(container && stat != DEAD && (src in GLOB.player_list))
		GLOB.container_chat_anchors[src] = container
	else
		GLOB.container_chat_anchors -= src
	set_overhead_indicator_anchor(visual_anchor)

/// Track living listeners only. A buried body can come back to life while enclosed.
/obj/structure/proc/update_stored_chat(atom/movable/cargo, leaving = FALSE)
	if(isliving(cargo))
		var/mob/living/passenger = cargo
		if(leaving)
			UnregisterSignal(passenger, list(COMSIG_LIVING_DEATH, COMSIG_LIVING_BECAME_ALIVE, COMSIG_MOB_LOGIN, COMSIG_MOB_LOGOUT))
			GLOB.container_chat_anchors -= passenger
			if(istype(passenger.overhead_indicator_anchor, /obj/structure/closet) || istype(passenger.overhead_indicator_anchor, /obj/structure/handcart))
				passenger.set_overhead_indicator_anchor(null)
		else if(passenger.loc == src)
			RegisterSignal(passenger, list(COMSIG_LIVING_DEATH, COMSIG_LIVING_BECAME_ALIVE, COMSIG_MOB_LOGIN, COMSIG_MOB_LOGOUT), PROC_REF(refresh_chat_passenger))
			refresh_chat_passenger(passenger)
	else if(istype(cargo, /obj/structure/closet))
		// A full chest can be loaded onto a cart, and a coffin can be buried.
		var/obj/structure/closet/storage = cargo
		storage.move_chat_occupants(leaving ? storage : outer_chat_container())

/obj/structure/closet/proc/move_chat_occupants(obj/structure/anchor)
	for(var/mob/living/occupant in src)
		occupant.set_chat_container(anchor)
	for(var/obj/structure/closet/nested in src)
		nested.move_chat_occupants(anchor)

/obj/structure/proc/refresh_chat_passenger(mob/living/passenger)
	SIGNAL_HANDLER
	if(passenger.loc != src)
		return
	passenger.set_chat_container(outer_chat_container())

/obj/structure/proc/outer_chat_container()
	var/obj/structure/outer = src
	while(istype(outer.loc, /obj/structure/closet) || istype(outer.loc, /obj/structure/handcart))
		outer = outer.loc
	return outer

/// Scripted messages can come from an enclosed body without a connected player.
/atom/proc/local_chat_origin()
	if(!z && isliving(src))
		if(istype(loc, /obj/item/capture_sack))
			return get_turf(loc) || src
		if(istype(loc, /obj/structure/closet) || istype(loc, /obj/structure/handcart) || istype(loc, /obj/structure/spider/rescue_cocoon))
			var/obj/structure/container = loc
			return container.outer_chat_container()
	return src

/atom/proc/get_chat_z()
	if(z)
		return z
	var/atom/origin = local_chat_origin()
	return origin.z

/// Keep native listeners and only query the spatial grid if a container is within reach.
/atom/proc/get_local_message_hearers(message_distance)
	var/atom/origin = local_chat_origin()
	var/list/listeners = hearers(message_distance, origin)
	if(!length(GLOB.container_chat_anchors))
		return listeners
	var/turf/origin_turf = get_turf(origin)
	if(!origin_turf)
		return listeners
	for(var/mob/living/occupant as anything in GLOB.container_chat_anchors)
		var/atom/container = GLOB.container_chat_anchors[occupant]
		// Carried forms have no coordinates of their own. Follow the current holder.
		if(!container.z)
			container = get_turf(container)
			if(!container)
				continue
		if(container.z != origin_turf.z || get_dist(origin_turf, container) > message_distance)
			continue
		for(var/mob/listener in get_hearers_in_view(message_distance, origin))
			if(GLOB.container_chat_anchors[listener])
				listeners |= listener
		break
	return listeners

//The code execution of the emote datum is located at code/datums/emotes.dm
/mob/proc/emote(act, m_type = null, message = null, intentional = FALSE, forced = FALSE, targetted = FALSE, custom_me = FALSE, animal = FALSE, suppress_chat = FALSE, anthro_noise = FALSE, travel = null, erp = FALSE, voice_color)
	if(targetted && emote_target_picker_open)
		return
	var/oldact = act
	act = LOWER_TEXT(act)
	var/param = message
	var/custom_param = findchar(act, " ")
//	if(custom_param)
//		param = copytext(act, custom_param + 1, length(act) + 1)
//		act = copytext(act, 1, custom_param)

	if(intentional || !forced)
		if(custom_me)
			if(world.time < next_me_emote)
				return
		else
			if(world.time < next_emote)
				return

	var/list/key_emotes = GLOB.emote_list[act]
	var/mute_time = 0
	if(!length(key_emotes) || custom_param)
		if(intentional)
			var/list/custom_emote = GLOB.emote_list["me"]
			for(var/datum/emote/P in custom_emote)
				mute_time = P.mute_time
				P.run_emote(src, oldact, m_type, intentional, targetted, (animal || anthro_noise || P.anthro_noise || P.is_animal), suppress_chat, travel, erp)
				break
	else
		for(var/datum/emote/P in key_emotes)
			mute_time = P.mute_time
			if(P.run_emote(src, param, m_type, intentional, targetted, (animal || anthro_noise || P.anthro_noise || P.is_animal), suppress_chat, travel, erp, voice_color))
				break

	if(custom_me)
		next_me_emote = max(next_me_emote, world.time + mute_time)
	else
		next_emote = world.time + mute_time

/**
 * Runs an emote with ERP containment rules for this call.
 *
 * CONTAINED blocks walls and closed openings. LEAKING permits muffled sound one tile beyond a
 * single closed opening. Soundproof areas also block open openings.
 *
 * The policy belongs to the call because these emotes are also used by combat, surgery and wounds.
 */
/mob/proc/emote_erp(act, bypass_cooldown = TRUE, travel = SOUND_TRAVEL_CONTAINED)
	return emote(act, forced = bypass_cooldown, travel = travel, erp = TRUE)

/atom/movable/proc/send_speech_emote(message, range = 7, obj/source = src, bubble_type, list/spans, datum/language/message_language = null, message_mode, original_message)
	var/rendered = compose_message(src, message_language, message, , spans, message_mode)
	for(var/_AM in get_hearers_in_view(range, source))
		var/atom/movable/AM = _AM
		AM.Hear(rendered, src, message_language, message, , spans, message_mode)
//	if(intentional)
//		to_chat(src, span_notice("Unusable emote '[act]'. Say *help for a list."))
/*
/datum/emote/spin
	key = "spin"
	key_third_person = "spins"
	restraint_check = TRUE
	mob_type_allowed_typecache = list(/mob/living, /mob/dead/observer)
	mob_type_ignore_stat_typecache = list(/mob/dead/observer)

/datum/emote/living/carbon/human/spin/can_run_emote(mob/user, status_check = TRUE , intentional)
	return FALSE


/datum/emote/spin/run_emote(mob/user, params ,  type_override, intentional)
	. = ..()
	if(.)
		user.spin(20, 1)

		if(iscyborg(user) && user.has_buckled_mobs())
			var/mob/living/silicon/robot/R = user
			var/datum/component/riding/riding_datum = R.GetComponent(/datum/component/riding)
			if(riding_datum)
				for(var/mob/M in R.buckled_mobs)
					riding_datum.force_dismount(M)
			else
				R.unbuckle_all_mobs()
*/
