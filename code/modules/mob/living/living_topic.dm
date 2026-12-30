/mob/living/Topic(href, href_list)
	var/observer_privilege = isobserver(usr)
	if(href_list["check_hb"] && (observer_privilege || usr.canUseTopic(src, BE_CLOSE, NO_DEXTERITY)))
		if(!observer_privilege)
			usr.visible_message(span_info("[usr] tries to hear [src]'s heartbeat."))
			if(!do_after(usr, 30, needhand = TRUE, target = src))
				return
		var/list/following_my_heart = check_heartbeat(usr)
		if(following_my_heart)
			to_chat(usr, span_info("[following_my_heart.Join("\n")]"))

	return ..()

/mob/living/proc/check_heartbeat(mob/user)
	var/list/message = list()
	if(stat >= DEAD || HAS_TRAIT(src, TRAIT_FAKEDEATH) || HAS_TRAIT(src, TRAIT_ROTMAN))
		message += "<B>No heartbeat...</B>"
	else
		message += "<B>The heart is still beating.</B>"
	var/list/soul_message = soul_examine(user)
	if(length(soul_message))
		message += soul_message
	return message

/mob/living/proc/soul_examine(mob/user)
	var/list/message = list()
	if(stat >= DEAD || HAS_TRAIT(src, TRAIT_FAKEDEATH) || HAS_TRAIT(src, TRAIT_ROTMAN))
		if(suiciding)
			message += "<span class='deadsay'>[p_they(TRUE)] commited suicide... Nothing can be done..."
		if(HAS_TRAIT(src, TRAIT_DNR))
			message += "<span class='deadsay'>[p_their(TRUE)] heart will never beat again...</span>"
		if(looks_dead() || isobserver(user) || HAS_TRAIT(user, TRAIT_SOUL_EXAMINE) || user.get_skill_level(/datum/skill/misc/medicine) >= SKILL_LEVEL_EXPERT)
			message += soul_status_text()
	return message

/// Soul presence is independent of DNR. Look up the connected player without scanning ghosts or spirits.
/mob/living/proc/soul_status_text()
	// A missing line would give away feigned death. Never inspect the living player's actual soul.
	if((stat != DEAD && HAS_TRAIT(src, TRAIT_FAKEDEATH)) || has_earthbound_soul())
		return span_deadsay("[p_they(TRUE)] [p_are()] still earthbound.")
	return span_deadsay("[p_their(TRUE)] soul has departed...")

/mob/living/proc/has_earthbound_soul()
	if(key)
		return TRUE
	var/owner_ckey
	if(stat == DEAD && iscarbon(src))
		var/mob/living/carbon/body = src
		owner_ckey = body.corpse_player_ckey
		// A later character on the same account cannot be this corpse's spirit.
		if(owner_ckey && body.corpse_player_spawn_generation != GLOB.character_spawn_generations[owner_ckey])
			return FALSE
	if(!owner_ckey)
		owner_ckey = ckey(mind?.key)
	if(!owner_ckey)
		return FALSE
	var/client/player = GLOB.directory[owner_ckey]
	var/mob/current = player?.mob
	if(isobserver(current))
		var/mob/dead/observer/ghost = current
		return mind && ghost.mind == mind && mind.current == src && ghost.can_reenter_corpse
	return istype(current, /mob/living/carbon/spirit)

//Vrell - Moved this here
/mob/living/proc/has_penis()
	return gender == MALE

/mob/living/proc/has_testicles()
	return gender == MALE

/mob/living/proc/has_vagina()
	return gender == FEMALE

/mob/living/proc/has_breasts()
	return gender == FEMALE
