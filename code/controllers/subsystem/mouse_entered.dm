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
	pending_hovers[hovering_client] = list(target, location, control, params)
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
		var/mob/viewer = hovering_client?.mob
		if(QDELETED(hovering_atom) || QDELETED(viewer))
			continue
		hovering_atom.handle_mouseover(viewer, hover[2], hover[3], hover[4])
