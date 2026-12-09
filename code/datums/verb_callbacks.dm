///like normal callbacks but they also record their creation time for measurement purposes
///they also require the same usr/user that made the callback to both still exist and to still have a client in order to execute
/datum/callback/verb_callback
	///the tick this callback datum was created in. used for testing latency
	var/creation_time = 0
	var/client/original_client
	var/queued = FALSE

/datum/callback/verb_callback/New(thingtocall, proctocall, ...)
	creation_time = world.time
	original_client = usr?.client
	. = ..()

/datum/callback/verb_callback/proc/can_execute()
	if(!queued)
		return TRUE
	var/mob/actor = user?.resolve()
#ifdef UNIT_TESTS
	if(!original_client)
		return !QDELETED(actor)
#endif
	return !QDELETED(actor) && original_client && actor.client == original_client && original_client.mob == actor

/datum/callback/verb_callback/Invoke(...)
	if(!can_execute())
		return
	return ..()

/datum/callback/verb_callback/InvokeAsync(...)
	if(!can_execute() || (!istext(object) && QDELETED(object)))
		return
	return ..()
