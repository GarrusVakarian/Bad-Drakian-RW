/// Obey your summoner (or equivalent)
/datum/ai_planning_subtree/being_a_minion
	/// Blackboard key where we travel a place
	var/location_key = BB_TRAVEL_DESTINATION
	/// Who we're following
	var/follow_target = BB_FOLLOW_TARGET
	/// What do we do in order to travel
	var/travel_behavior = /datum/ai_behavior/travel_towards/stop_on_arrival
/datum/ai_planning_subtree/being_a_minion/SelectBehaviors(datum/ai_controller/controller, seconds_per_tick)
	. = ..()
	var/turf/travel = controller.blackboard[location_key]
	var/mob/following = controller.blackboard[follow_target]
	var/mob/living/pawn = controller.pawn
	
	if(travel)
		controller.queue_behavior(travel_behavior, location_key)
		return SUBTREE_RETURN_FINISH_PLANNING //end here
	else if(following)
		if(istype(pawn, /mob/living/simple_animal))
			var/mob/living/simple_animal/minion = pawn
			if(minion.following_stairs)
				return SUBTREE_RETURN_FINISH_PLANNING
		if(get_dist(pawn, following) > 12) //If further than 12 then you've lost that friendly target
			controller.set_minion_leader(null)
		else
			controller.queue_behavior(/datum/ai_behavior/follow_friend, follow_target)
		return SUBTREE_RETURN_FINISH_PLANNING //end here
	return //no travel target and no one to follow. being a minion in other ways
/// Follow the target
/datum/ai_behavior/follow_friend
	behavior_flags = AI_BEHAVIOR_REQUIRE_MOVEMENT | AI_BEHAVIOR_MOVE_AND_PERFORM
/datum/ai_behavior/follow_friend/setup(datum/ai_controller/controller, target_key)
	. = ..()
	var/atom/target = controller.blackboard[target_key]

	if (QDELETED(target))
		return FALSE
	set_movement_target(controller, target)
/datum/ai_behavior/follow_friend/perform(seconds_per_tick, datum/ai_controller/controller, target_key)
	var/mob/target = controller.blackboard[target_key]

	if (QDELETED(target))
		return

	return

/// Follow the actual stair even when the last player leaving puts the old floor's AI to sleep.
/datum/ai_controller/proc/set_minion_leader(mob/living/leader)
	var/mob/living/simple_animal/minion = pawn
	var/mob/living/previous = blackboard[BB_FOLLOW_TARGET]
	if(previous && istype(minion))
		minion.UnregisterSignal(previous, COMSIG_MOVABLE_USED_STAIRS)
		minion.following_stairs = null
	clear_blackboard_key(BB_FOLLOW_TARGET)
	if(leader)
		set_blackboard_key(BB_FOLLOW_TARGET, leader)
		if(istype(minion) && (GLOB.ai_subtrees[/datum/ai_planning_subtree/being_a_minion] in planning_subtrees))
			minion.RegisterSignal(leader, COMSIG_MOVABLE_USED_STAIRS, TYPE_PROC_REF(/mob/living/simple_animal, on_leader_stairs), override = TRUE)

/mob/living/simple_animal
	/// The current route also identifies this crossing if a new order interrupts it.
	var/tmp/list/following_stairs

/mob/living/simple_animal/proc/stair_follow_delay()
	return ai_controller.movement_delay

/mob/living/simple_animal/hostile/retaliate/rogue/fae/dryad/lesser/stair_follow_delay()
	return move_to_delay

/mob/living/simple_animal/proc/is_following_leader(mob/living/leader)
	return ai_controller && ai_controller.blackboard[BB_FOLLOW_TARGET] == leader && ai_controller.can_move()

/mob/living/simple_animal/hostile/retaliate/rogue/fae/dryad/lesser/is_following_leader(mob/living/leader)
	return follow_target == leader && !target && !incapacitated() && (mobility_flags & MOBILITY_MOVE)

/mob/living/simple_animal/proc/on_leader_stairs(mob/living/leader, obj/structure/stairs/stairs, direction, turf/landing)
	SIGNAL_HANDLER
	if(client || stat || pulledby || !isturf(loc) || z != stairs.z || get_dist(src, stairs) > 12 || !is_following_leader(leader))
		return
	following_stairs = list()
	if(ai_controller)
		ai_controller.CancelActions()
		ai_controller.movement_path = null
		ai_controller.clear_blackboard_key(BB_FUTURE_MOVEMENT_PATH)
	walk(src, 0)
	INVOKE_ASYNC(src, PROC_REF(follow_leader_stairs), leader, stairs, direction, landing)

/// One bounded path to the departure tile. Wait briefly for other followers to clear the landing.
/mob/living/simple_animal/proc/follow_leader_stairs(mob/living/leader, obj/structure/stairs/stairs, direction, turf/landing)
	var/turf/entry = get_turf(stairs)
	var/list/route = following_stairs
	var/delay = stair_follow_delay()
	var/deadline = world.time + 12 SECONDS
	while(world.time < deadline)
		sleep(min(max(world.tick_lag, delay), deadline - world.time))
		if(world.time >= deadline)
			break
		if(QDELETED(src) || following_stairs != route)
			return
		if(QDELETED(leader) || QDELETED(stairs) || client || stat || pulledby || !isturf(loc) || !is_following_leader(leader))
			break
		if(z != entry.z || leader.z != landing.z || get_dist(src, leader) > 12)
			break
		if(stairs.loc != entry || stairs.get_target_loc(direction) != landing)
			break
		if(loc == entry)
			if(!entry.reachableTurftest3d(src, landing, null) || entry.LinkBlockedWithAccess(landing, src, null))
				continue
			step(src, direction)
			if(loc == landing && ai_controller && following_stairs == route)
				// Resume Follow immediately, before idle movement can take us back down.
				following_stairs = null
				ai_controller.reset_ai_status()
				if(ai_controller.ai_status == AI_STATUS_ON)
					COOLDOWN_RESET(ai_controller, failed_planning_cooldown)
					ai_controller.SelectBehaviors(0)
				return
			break
		var/turf/next_tile = entry
		if(get_dist(src, entry) > 1)
			if(!length(route))
				var/list/path = get_path_to(src, entry, TYPE_PROC_REF(/turf, Heuristic_cardinal_3d), 24, 24, 1, adjacent = TYPE_PROC_REF(/turf, reachableTurftest3d))
				if(length(path) < 2)
					break
				path.Cut(1, 2) // A* includes the starting turf.
				route += path
				continue
			next_tile = route[1]
		if(next_tile.z != z || get_dist(src, next_tile) != 1 || !next_tile.can_traverse_safely(src))
			break
		var/step_dir = get_dir(src, next_tile)
		var/obj/structure/stairs/other = locate() in loc
		if(other?.get_target_loc(step_dir))
			break
		step(src, step_dir)
		if(loc == next_tile && length(route))
			route.Cut(1, 2)
	if(following_stairs == route)
		following_stairs = null
