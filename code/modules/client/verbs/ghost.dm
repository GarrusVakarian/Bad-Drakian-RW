GLOBAL_LIST_INIT(ghost_verbs, list(
	/client/proc/ghost_up,
	/client/proc/ghost_down,
	/client/proc/descend,
	/client/proc/reenter_corpse
	))

/client/proc/ghost_up()
	set category = "Spirit"
	set name = "GhostUp"
	if(isobserver(mob))
		mob.ghost_up()

/client/proc/ghost_down()
	set category = "Spirit"
	set name = "GhostDown"
	if(isobserver(mob))
		mob.ghost_down()

/mob/proc/get_dnr_body()
	if(!client || QDELETED(mind) || ckey(mind.key) != ckey)
		return
	var/mob/living/carbon/human/body = mind.current
	if(!istype(body) || QDELETED(body) || body.stat != DEAD || body.mind != mind || body.corpse_player_ckey != ckey)
		return
	if(HAS_TRAIT_FROM(body, TRAIT_DNR, TRAIT_SOURCE_POST_DEATH_DNR))
		return
	if(src == body)
		return body
	var/mob/dead/observer/ghost = src
	if(istype(ghost) && !isscryingeye(ghost) && !ghost.started_as_observer && ghost.can_reenter_corpse && !body.client)
		return body

/mob/proc/set_dnr()
	set category = "Spirit"
	set name = "Set DNR"
	set desc = "Decline normal revival for this death only."

	var/mob/living/carbon/human/body = get_dnr_body()
	if(!body)
		to_chat(src, span_warning("You can only set DNR for your own dead body."))
		return
	var/client/original_client = client
	var/datum/mind/original_mind = mind
	var/death_time = body.timeofdeath
	if(tgui_alert(src, "Decline normal revival for this death? This cannot be undone. Exceptions include deadite rises and The Toll. Your saved preference will stay the same.", "Do Not Revive", list("Cancel", "Set DNR")) != "Set DNR")
		return
	if(QDELETED(src) || QDELETED(body) || client != original_client || mind != original_mind || body.timeofdeath != death_time || get_dnr_body() != body)
		return

	ADD_TRAIT(body, TRAIT_DNR, TRAIT_SOURCE_POST_DEATH_DNR)
	remove_verb(body, /mob/proc/set_dnr)
	if(src != body)
		remove_verb(src, /mob/proc/set_dnr)
	to_chat(src, span_notice("DNR set. You have declined normal revival for this death."))

/client/proc/descend()
	set name = "Journey to the Underworld"
	set category = "Spirit"

	switch(alert("Descend to the Underworld?",,"Yes","No"))
		if("Yes")
			if(istype(mob, /mob/living/carbon/spirit))
				return

			if(istype(mob, /mob/living/carbon/human))
				var/mob/living/carbon/human/D = mob
				if(D.buried && D.funeral)
					D.returntolobby()
					return

				var/datum/job/target_job = SSjob.GetJob(D.mind.assigned_role)
				if(target_job)
					if(target_job.job_reopens_slots_on_death)
						target_job.current_positions = max(0, target_job.current_positions - 1)
					if(target_job.same_job_respawn_delay)
						// Store the current time for the player
						GLOB.job_respawn_delays[src.ckey] = world.time + target_job.same_job_respawn_delay
			remove_verb(src, GLOB.ghost_verbs)
			mob.returntolobby()
		if("No")
			usr << "You have second thoughts."

/client/proc/reenter_corpse()
	set category = "Spirit"
	set name = "Reenter Corpse"
	if(isobserver(mob))
		var/mob/dead/observer/O = mob
		O.reenter_corpse()

/mob/verb/returntolobby()
	set name = "{RETURN TO LOBBY}"
	set hidden = 1

	if(key)
		GLOB.respawntimes[key] = world.time

	log_game("[key_name(usr)] respawned from underworld")

	to_chat(src, span_info("Returned to lobby successfully."))

	if(!client)
		log_game("[key_name(usr)] AM failed due to disconnect.")
		return
	client.screen.Cut()
	client.screen += client.void
//	stop_all_loops()
	SSdroning.kill_rain(src.client)
	SSdroning.kill_loop(src.client)
	SSdroning.kill_droning(src.client)
	remove_client_colour(/datum/client_colour/monochrome)
	if(!client)
		log_game("[key_name(usr)] AM failed due to disconnect.")
		return

	var/mob/dead/new_player/M = new /mob/dead/new_player()
	if(!client)
		log_game("[key_name(usr)] AM failed due to disconnect.")
		qdel(M)
		return

	if(client)
		remove_verb(client, GLOB.ghost_verbs)
	M.key = key
	if(istype(src, /mob/dead/observer)) //Be rid of clogging ghost shades
		qdel(src)
	return
