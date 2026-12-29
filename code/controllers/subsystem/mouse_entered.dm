/// Defers MouseEntered inputs to only apply to the most recently hovered over atom in the tick
SUBSYSTEM_DEF(mouse_entered)
	name = "MouseEntered"
	wait = 1
	ss_flags = SS_NO_INIT | SS_TICKER
	can_fire = FALSE
	priority = FIRE_PRIORITY_MOUSE_ENTERED
	runlevels = RUNLEVELS_DEFAULT | RUNLEVEL_LOBBY

	var/list/pending_hovers = list()

/datum/controller/subsystem/mouse_entered/Recover()
	pending_hovers = SSmouse_entered.pending_hovers
	can_fire = !!length(pending_hovers)

/datum/controller/subsystem/mouse_entered/proc/queue_hover(client/hovering_client, atom/target, location, control, params)
	pending_hovers[hovering_client] = list(target, location, control, params, hovering_client.mob, hovering_client.eye)
	can_fire = TRUE

/datum/controller/subsystem/mouse_entered/proc/cancel_hover(client/hovering_client, atom/target)
	var/list/hover = pending_hovers[hovering_client]
	if(!hover || (target && hover[1] != target))
		return
	pending_hovers -= hovering_client
	if(!length(pending_hovers))
		can_fire = FALSE

/datum/controller/subsystem/mouse_entered/fire()
	can_fire = FALSE
	if(!length(pending_hovers))
		return
	var/list/batch = pending_hovers
	pending_hovers = list()
	for(var/client/hovering_client as anything in batch)
		var/list/hover = batch[hovering_client]
		var/atom/hovering_atom = hover[1]
		var/mob/viewer = hover[5]
		var/atom/original_eye = hover[6]
		if(QDELETED(hovering_client) || QDELETED(hovering_atom) || QDELETED(viewer))
			continue
		if(viewer.client != hovering_client || !matches_hover_viewpoint(viewer, original_eye, hovering_client.mob, hovering_client.eye))
			continue
		if(hovering_atom.nomouseover || !hovering_atom.name)
			continue
		if(HAS_TRAIT(viewer, TRAIT_BLIND_SENSES) && (SEND_SIGNAL(viewer, COMSIG_MOB_HOVER_NAME_CHECK, hovering_atom) & COMPONENT_HIDE_HOVER_NAME))
			continue
		hovering_atom.handle_mouseover(viewer, hover[2], hover[3], hover[4])

/// The pointer event belongs to the body and eye that saw it.
/datum/controller/subsystem/mouse_entered/proc/matches_hover_viewpoint(mob/original_viewer, atom/original_eye, mob/current_viewer, atom/current_eye)
	return original_viewer == current_viewer && original_eye == current_eye && !!get_turf(original_eye)
