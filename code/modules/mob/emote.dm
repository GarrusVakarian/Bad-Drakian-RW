/// A rescue cocoon represents its occupant for nearby chat, including while the mob has a raw z of zero.
/atom/proc/get_chat_rescue_cocoon()
	var/obj/structure/spider/rescue_cocoon/cocoon = loc
	if(istype(cocoon) && !cocoon.opened && cocoon.occupant == src)
		return cocoon

/atom/proc/get_chat_z()
	var/obj/structure/spider/rescue_cocoon/cocoon = get_chat_rescue_cocoon()
	if(cocoon)
		var/turf/cocoon_turf = get_turf(cocoon)
		return cocoon_turf?.z
	return z

/// Keep native hearers and add the occupants of visible rescue cocoons within range.
/atom/proc/get_local_message_hearers(message_distance)
	var/obj/structure/spider/rescue_cocoon/source_cocoon = get_chat_rescue_cocoon()
	var/atom/origin = source_cocoon || src
	var/list/listeners = hearers(message_distance, origin)
	if(!length(GLOB.occupied_rescue_cocoons))
		return listeners

	var/turf/origin_turf = get_turf(origin)
	if(!origin_turf)
		return listeners
	for(var/obj/structure/spider/rescue_cocoon/cocoon as anything in GLOB.occupied_rescue_cocoons)
		var/turf/cocoon_turf = get_turf(cocoon)
		if(!cocoon_turf || cocoon_turf.z != origin_turf.z || get_dist(origin_turf, cocoon_turf) > message_distance)
			continue
		for(var/mob/listener in get_hearers_in_view(message_distance, origin))
			if(listener.get_chat_rescue_cocoon())
				listeners |= listener
		break
	return listeners

//The code execution of the emote datum is located at code/datums/emotes.dm
/mob/proc/emote(act, m_type = null, message = null, intentional = FALSE, forced = FALSE, targetted = FALSE, custom_me = FALSE, animal = FALSE, suppress_chat = FALSE, anthro_noise = FALSE, travel = null, erp = FALSE, voice_color)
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
