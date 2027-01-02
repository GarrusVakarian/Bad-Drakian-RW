#define EMOTE_VISIBLE 1
#define EMOTE_AUDIBLE 2

/datum/emote
	var/key = "" //What calls the emote
	var/key_third_person = "" //This will also call the emote
	var/message = "" //Message displayed when emote is used
	var/message_mime = "" //Message displayed if the user is a mime
	var/message_simple = "" //Message to display if the user is a simple_animal
	var/message_param = "" //Message to display if a param was given
	var/message_muffled = null //Message to display if the user is muffled
	var/emote_type = EMOTE_VISIBLE //Whether the emote is visible or audible
	var/picker_untargeted_option // Optional label for performing the emote without a recipient.
	var/picker_uses_zone = FALSE // Include the HUD zone only for an explicit picker selection.
	var/requires_picker_target = FALSE // Skip the untargeted message when there is nobody to pick.
	var/restraint_check = FALSE //Checks if the mob is restrained before performing the emote
	var/muzzle_ignore = FALSE //Will only work if the emote is EMOTE_AUDIBLE
	var/list/mob_type_allowed_typecache = /mob //Types that are allowed to use that emote
	var/list/mob_type_blacklist_typecache //Types that are NOT allowed to use that emote
	var/list/mob_type_ignore_stat_typecache
	var/stat_allowed = CONSCIOUS
	var/sound //Sound to play when emote is called
	/// Plays locally for recipients of the visible emote.
	var/visual_notification
	/// Use the yellow notice style for the chat line.
	var/use_notice_style = FALSE
	var/vary = FALSE	//used for the honk borg emote
	var/only_forced_audio = FALSE //can only code call this event instead of the player.
	var/nomsg = FALSE
	var/soundping = TRUE
	var/ignore_silent = FALSE
	/// Whether this emote reaches adjacent floors when the caller supplies no travel class
	var/cross_z_audible = TRUE
	/// Default SOUND_TRAVEL_* barrier policy, used when the caller supplies no travel class
	var/snd_travel = SOUND_TRAVEL_UNRESTRICTED
	var/snd_vol = 100
	var/snd_range = -1
	var/mute_time = 30//time after where someone can't do another emote
	// Whether this should show on runechat
	var/show_runechat = TRUE
	// Explicitly defined runechat message, if it's not defined and `show_runechat` is TRUE then it will use `message` instaed
	var/runechat_msg = null
	// If this is true, we skip setting the base runechat message and instead use whatever our at-emote-runtime message is. Useful for things like kiss/lick which change message based on conditions.
	var/use_params_for_runechat = FALSE
	/// Whether the Anthro Noise Emotes preference controls this sound
	var/anthro_noise = FALSE
	var/is_animal = FALSE
	var/needs_emotion = FALSE //If true, emote will check for detached trait and not run if the user has it and the emote wasn't intentional. Used for emotes that require emotional investment to make sense, like crying or laughing.

/datum/emote/New()
	if(!runechat_msg && !use_params_for_runechat)
		//strip punctuation
		runechat_msg = GLOB.regex_punctuation.Replace(message, "")
		runechat_msg = trim(runechat_msg, MAX_MESSAGE_LEN)

	if (ispath(mob_type_allowed_typecache))
		switch (mob_type_allowed_typecache)
			if (/mob)
				mob_type_allowed_typecache = GLOB.typecache_mob
			if (/mob/living)
				mob_type_allowed_typecache = GLOB.typecache_living
			else
				mob_type_allowed_typecache = typecacheof(mob_type_allowed_typecache)
	else
		mob_type_allowed_typecache = typecacheof(mob_type_allowed_typecache)
	mob_type_blacklist_typecache = typecacheof(mob_type_blacklist_typecache)
	mob_type_ignore_stat_typecache = typecacheof(mob_type_ignore_stat_typecache)

/datum/emote/proc/can_pick_target(mob/user, mob/living/target)
	if(QDELETED(target) || target == user || target.invisibility > user.see_invisible || !target.alpha)
		return FALSE
	// Adjacent can resolve a target inside a container to the turf underneath it.
	if(picker_uses_zone && user.loc != target.loc && (!isturf(user.loc) || !isturf(target.loc)))
		return FALSE
	return user.Adjacent(target)

/datum/emote/proc/adjacentaction(mob/user, mob/target)
	return

/datum/emote/proc/run_emote(mob/user, params, type_override, intentional = FALSE, targetted = FALSE, anthro_noise = FALSE, suppress_chat = FALSE, travel = null, erp = FALSE, voice_color)
	. = TRUE
	if(!can_run_emote(user, TRUE, intentional))
		return FALSE
	if(only_forced_audio && intentional)
		return FALSE
	var/mob/living/emote_target
	if(targetted)
		var/client/chooser = user.client
		if(!chooser)
			return FALSE
		var/list/adjacent_mobs = list()
		var/list/anonymous_choices = HAS_TRAIT(user, TRAIT_BLIND_SENSES) ? list() : null
		for(var/mob/living/candidate in range(user, 2))
			if(can_pick_target(user, candidate))
				adjacent_mobs += anonymous_choices ? user.emote_display_name(candidate, anonymous_choices) : candidate
		if(length(adjacent_mobs))
			if(picker_untargeted_option)
				adjacent_mobs.Insert(1, picker_untargeted_option)
			user.emote_target_picker_open = TRUE
			var/choice = tgui_input_list(user, "[key] who?", "XYLIX", adjacent_mobs)
			if(QDELETED(user))
				return FALSE
			user.emote_target_picker_open = FALSE
			if(isnull(choice) || !chooser || user.client != chooser)
				return FALSE
			if(user.next_emote > world.time || !can_run_emote(user, TRUE, intentional))
				return FALSE
			if(choice == picker_untargeted_option)
				params = null
			else
				var/mob/living/target = anonymous_choices ? anonymous_choices[choice] : choice
				if(!can_pick_target(user, target))
					return FALSE
				emote_target = target
				params = target.name
				if(picker_uses_zone)
					var/part = emote_target_part(user, target)
					if(part)
						params = "[params]'s [part]"
				adjacentaction(user, target)
		else if(requires_picker_target)
			return FALSE
	var/named_action = picker_uses_zone && targetted && params
	var/msg = select_message_type(user, intentional)
	if(emote_target && message_param)
		// Resolve pronouns before inserting the name so "Themis" never becomes "himis".
		msg = replacetext(replace_pronoun(user, message_param), "%t", params)
	else
		if(params && message_param)
			msg = select_param(user, params)
		msg = replace_pronoun(user, msg)

	if(!msg && nomsg == FALSE)
		return

	// A COMSIG here would be nice, in my attempts it sadly didn't work out well for the relay.
	var/atom/movable/emotelocation = user
	var/mob/living/carbon/human/human
	if(ishuman(user))
		human = user

	var/obj/item/organ/dullahan_vision/vision
	var/datum/species/dullahan/dullahan
	if(isdullahan(user))
		dullahan = human.dna.species
		vision = human.getorganslot(ORGAN_SLOT_HUD)
		if(dullahan.headless && vision.viewing_head)
			emotelocation = dullahan.my_head

	var/pitch = 1 //bespoke vary system so deep voice/high voiced humans
	if(isliving(user))
		var/mob/living/L = user
		pitch = L.get_emote_pitch()

	var/sound/tmp_sound = get_sound(user)
	if(!istype(tmp_sound))
		tmp_sound = sound(get_sfx(tmp_sound))
	tmp_sound.frequency = pitch
	if(tmp_sound && tmp_sound.file && (!only_forced_audio || !intentional))
		// Specifying what bodyparts are needed to run an emote is a desireable replacement.
		// Band-aid so emotes with sound aren't misplaced. You can still point with your head, for example.
		var/soundfile = tmp_sound.file
		if(dullahan && dullahan.headless)
			if(findtext("[soundfile]", @"sound/vo"))
				emotelocation = dullahan.my_head
			else// if(!vision.viewing_head)
				emotelocation = user

		// An explicit travel class supplies both barrier handling and the floor cap
		var/sound_travel = isnull(travel) ? snd_travel : travel
		var/floor_volume = isnull(travel) ? (cross_z_audible ? null : SOUND_FLOOR_NEVER) : SOUND_TRAVEL_FLOOR(travel)
		playsound(emotelocation, tmp_sound, snd_vol, FALSE, snd_range, soundping = soundping, anthro_noise = anthro_noise, travel = sound_travel, floor_volume = floor_volume, erp = erp)
	if(!nomsg)
		user.log_message(msg, LOG_EMOTE)
		if(suppress_chat)
			return
		var/pre_color_msg = msg
		if(use_params_for_runechat)
			pre_color_msg = strip_emote_punctuation(pre_color_msg)
		// captured before the wrap below. Not pre_color_msg, that one is runechat text with its punctuation stripped
		var/seen_log_msg = "[emotelocation] [msg]"
		if(istype(src, /datum/emote/living/custom))
			var/static/regex/line_break = regex("(?:\\r\\n?|\\n)", "g")
			msg = line_break.Replace(msg, "<br>")
		// Checks to see if we're emoting on the body while we have a head, or if we're emoting on the head.
		voice_color = voice_color || human?.voice_color
		if(voice_color)
			msg = "<span style='color:#[voice_color];text-shadow:-1px -1px 0 #000,1px -1px 0 #000,-1px 1px 0 #000,1px 1px 0 #000;'><b>[emotelocation]</b></span> " + msg
		else
			msg = "<b>[emotelocation]</b> " + msg
		if(use_notice_style)
			msg = span_notice(msg)
		var/sound/notification = visual_notification ? sound(visual_notification, volume = snd_vol) : null
		var/list/hidden_ghosts = get_hidden_ghosts_for_target(user)
		for(var/mob/M in GLOB.dead_mob_list)
			if(!M.client || isnewplayer(M))
				continue
			if(M in hidden_ghosts)
				continue
			var/T = get_turf(emotelocation)
			if(M.stat == DEAD && M.client && (M.client.prefs?.chat_toggles & CHAT_GHOSTSIGHT) && !(M in viewers(T, null)))
				M.show_message(msg, notification = notification)
		var/runechat_msg_to_use = null
		if(show_runechat)
			runechat_msg_to_use = runechat_msg ? runechat_msg : pre_color_msg
		// The sound can travel farther than the visible interaction.
		if(emote_type == EMOTE_AUDIBLE && !named_action)
			emotelocation.audible_message(msg, runechat_message = runechat_msg_to_use, log_seen = SEEN_LOG_EMOTE, log_seen_msg = seen_log_msg, ignored_mobs = hidden_ghosts, allow_unconscious = TRUE, emote_actor = user, emote_target = emote_target)
		else
			emotelocation.visible_message(msg, runechat_message = runechat_msg_to_use, log_seen = SEEN_LOG_EMOTE, log_seen_msg = seen_log_msg, ignored_mobs = hidden_ghosts, notification = notification, emote_actor = user, emote_target = emote_target)

/proc/strip_emote_punctuation(text)
	var/static/regex/punctuation = regex(@"[,.!?]", "g")
	return trim(punctuation.Replace(text, ""), MAX_MESSAGE_LEN)

/mob/living/proc/get_emote_pitch()
	return clamp(voice_pitch, 0.5, 2)

/mob/living/carbon/human/get_emote_pitch()
	var/final_pitch = ..()
	var/pitch_modifier = 0
	if(STASTR > 10)
		pitch_modifier -= (STASTR - 10) * 0.03
	else if(STASTR < 10)
		pitch_modifier += (10 - STASTR) * 0.03
	return clamp(final_pitch + pitch_modifier, 0.5, 2)

/datum/emote/proc/get_env(mob/living/user)
	return


/datum/emote/living/get_env(mob/living/user)
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		if(H.head)
			var/obj/item/clothing/I = H.head
			if(I.emote_environment)
				return I.emote_environment

/datum/emote/proc/get_sound(mob/living/user)
	if(sound)
		return sound

/datum/emote/living/get_sound(mob/living/user)
	if(sound)
		return sound
	else
		if(ishuman(user))
			var/mob/living/carbon/human/H = user
			var/mob/living/carbon/human/species/familiar/familiar = H
			var/is_clap = key == "clap" || key == "clap1" || key == "slowclap"
			var/familiar_sound
			if(istype(familiar) && !is_clap)
				familiar_sound = familiar.get_form_emote_sound(key)
				if(!familiar_sound)
					return familiar.get_sound(key)
			var/used_sound
			var/possible_sounds
			var/modifier
			if(H.age == AGE_OLD)
				modifier = "old"
			if(!ignore_silent && (H.silent || !is_emote_muffled(H) || HAS_TRAIT(H, TRAIT_MUTE) || HAS_TRAIT(H, TRAIT_BAGGED)))
				modifier = "silenced"
			if(familiar_sound)
				if(modifier == "silenced")
					return
				return familiar_sound
			if(is_clap && (istype(familiar) || istype(H.dna.species, /datum/species/werewolf) || istype(H.dna.species, /datum/species/gnoll) || istype(H.dna.species, /datum/species/dragon)))
				if(modifier == "silenced" || (istype(familiar) && !familiar.has_clapping_form()) || !H.has_hand_for_held_index(1, TRUE) || !H.has_hand_for_held_index(2, TRUE))
					return
				switch(key)
					if("clap")
						return pick('sound/body/clap (1).ogg', 'sound/body/clap (2).ogg', 'sound/body/clap (3).ogg', 'sound/body/clap (4).ogg')
					if("clap1")
						return 'sound/body/claponce.ogg'
					if("slowclap")
						return 'sound/body/slowclap.ogg'
			if(user.gender == FEMALE && H.dna.species.soundpack_f)
				possible_sounds = H.dna.species.soundpack_f.get_sound(key,modifier)
			else if(H.dna.species.soundpack_m)
				possible_sounds = H.dna.species.soundpack_m.get_sound(key,modifier)
			// LETHALSTONE ADDITION BEGIN: use preference-set voice types where possible
			if(H.voice_type)
				switch (H.voice_type)
					if (VOICE_TYPE_MASC)
						possible_sounds = H.dna.species.soundpack_m.get_sound(key, modifier)
					else
						if (H.dna.species.soundpack_f)
							possible_sounds = H.dna.species.soundpack_f.get_sound(key, modifier)
						else
							possible_sounds = H.dna.species.soundpack_m.get_sound(key, modifier)
			// LETHALSTONE ADDITION END
			// Narrow only the generic pool; preserve custom and muffled voicepack sounds.
			if(H.voice_type == VOICE_TYPE_ANDR && key == "warcry" && islist(possible_sounds) && ('sound/vo/female/gen/warcry_female2.ogg' in possible_sounds))
				possible_sounds = 'sound/vo/female/gen/warcry_female2.ogg'
			if(possible_sounds)
				if(islist(possible_sounds))
					var/list/PS = possible_sounds
					if(PS.len > 1)
						used_sound = pick_n_take(possible_sounds)
						if(used_sound == H.last_sound)
							used_sound = pick(possible_sounds)
					else
						used_sound = pick(possible_sounds)
				else //direct file
					used_sound = possible_sounds
				H.last_sound = used_sound
				return used_sound
		else
			return user.get_sound(key)

/mob/living/proc/get_sound(input)
	return

/datum/emote/proc/replace_pronoun(mob/user, msg)
	if(findtext(msg, "their"))
		msg = replacetext(msg, "their", user.p_their())
	if(findtext(msg, "them"))
		msg = replacetext(msg, "them", user.p_them())
	if(findtext(msg, "%s"))
		msg = replacetext(msg, "%s", user.p_s())
	return msg

/datum/emote/proc/select_message_type(mob/user, intentional)
	. = message
	if(message_muffled && iscarbon(user))
		var/mob/living/carbon/C = user
		if(C.silent)
			. = message_muffled
		if(!muzzle_ignore && HAS_TRAIT(C, TRAIT_MUTE) && emote_type == EMOTE_AUDIBLE)
			. = message_muffled
		if(!muzzle_ignore && C.mouth?.muteinmouth && emote_type == EMOTE_AUDIBLE)
			. = message_muffled
		if(!muzzle_ignore && emote_type == EMOTE_AUDIBLE && HAS_TRAIT(C, TRAIT_BAGGED))
			. = message_muffled
	if(user.mind && user.mind.miming && message_mime)
		. = message_mime
	else if(isanimal(user) && message_simple)
		. = message_simple

/datum/emote/proc/select_param(mob/user, params)
	return replacetext(message_param, "%t", params)

/datum/emote/proc/can_run_emote(mob/user, status_check = TRUE, intentional = FALSE)
	. = TRUE
	if(!is_type_in_typecache(user, mob_type_allowed_typecache))
		return FALSE
	if(is_type_in_typecache(user, mob_type_blacklist_typecache))
		return FALSE
	if(status_check && !is_type_in_typecache(user, mob_type_ignore_stat_typecache))
		// Let sleeping players emote intentionally without enabling unconscious automatic emotes.
		var/sleeping_player_emote = intentional && user.stat == UNCONSCIOUS && user.IsSleeping()
		if(user.stat > stat_allowed && !sleeping_player_emote)
			if(!intentional)
				return FALSE
/*			switch(user.stat)
				if(SOFT_CRIT)
					to_chat(user, span_warning("I cannot [key] while dying!"))
				if(UNCONSCIOUS)
					to_chat(user, span_warning("I cannot [key] while unconscious!"))
				if(DEAD)
					to_chat(user, span_warning("I cannot [key] while dead!"))*/
			return FALSE
		if(restraint_check)
			if(isliving(user))
				var/mob/living/L = user
				if(L.IsParalyzed() || L.IsStun())
					if(!intentional)
						return FALSE
//					to_chat(user, span_warning("I cannot [key] while stunned!"))
					return FALSE
		if(restraint_check && user.restrained())
			if(!intentional)
				return FALSE
//			to_chat(user, span_warning("I cannot [key] while restrained!"))
			return FALSE
	if(needs_emotion && HAS_TRAIT(user, TRAIT_DETACHED) && !intentional)
		return FALSE
	if(intentional && HAS_TRAIT(user, TRAIT_EMOTEMUTE))
		return FALSE

/datum/emote/proc/get_target(mob/user, list/params)
	if(!params.len)
		return null

	var/target_name = params[1]
	var/mob/target = null

	for(var/mob/M in view(user))
		if(M.name == target_name)
			target = M
			break
	return target

/datum/emote/proc/is_emote_muffled(mob/living/carbon/H) //ONLY for audible emote use
	if(H.mouth?.muteinmouth)
		return FALSE
	for(var/obj/item/grabbing/grab in H.grabbedby)
		if(grab.sublimb_grabbed == BODY_ZONE_PRECISE_MOUTH)
			return FALSE
	if(istype(H.loc, /turf/open/water) && !(H.mobility_flags & MOBILITY_STAND))
		return FALSE
	return TRUE
