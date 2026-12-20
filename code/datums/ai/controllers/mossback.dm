//Appears to be a simple mob
/datum/ai_controller/mossback
	movement_delay = MOSSBACK_MOVEMENT_SPEED

	ai_movement = /datum/ai_movement/hybrid_pathing

	blackboard = list(
		BB_TARGETTING_DATUM = new /datum/targetting_datum/basic()
	)

	planning_subtrees = list(
		/datum/ai_planning_subtree/being_a_minion,
		/datum/ai_planning_subtree/target_retaliate,
		/datum/ai_planning_subtree/simple_find_target,
		/datum/ai_planning_subtree/attack_obstacle_in_path,
		/datum/ai_planning_subtree/basic_melee_attack_subtree,
		/datum/ai_planning_subtree/find_food,
		/datum/ai_planning_subtree/eat_food,

	)

	idle_behavior = /datum/idle_behavior/idle_random_walk

/// Only summoned Mossbacks get this higher-priority plan. Passive orders bypass hunting and retaliation.
/datum/ai_planning_subtree/being_a_minion/summoned_mossback/SelectBehaviors(datum/ai_controller/controller, seconds_per_tick)
	if(!controller.blackboard[BB_BASIC_MOB_TAMED])
		return
	var/mob/living/target = controller.blackboard[BB_ATTACK_TARGET]
	if(target)
		var/datum/targetting_datum/targeting = controller.blackboard[BB_TARGETTING_DATUM]
		if(QDELETED(target) || !targeting.can_attack(controller.pawn, target))
			controller.clear_blackboard_key(BB_ATTACK_TARGET)
			return SUBTREE_RETURN_FINISH_PLANNING
		controller.queue_behavior(/datum/ai_behavior/basic_melee_attack, BB_ATTACK_TARGET, BB_TARGETTING_DATUM, BB_BASIC_MOB_CURRENT_TARGET_HIDING_LOCATION)
	else
		..()
	return SUBTREE_RETURN_FINISH_PLANNING

/// A direct order may target a neutral stranger. Always protect the owner and marked allies.
/datum/targetting_datum/basic/summoned_mossback/faction_check(mob/living/simple_animal/living_mob, mob/living/the_target)
	if(the_target == living_mob.owner || (living_mob.owner && ("[living_mob.owner.real_name]_faction" in the_target.faction)))
		return TRUE
	if(the_target == living_mob.ai_controller.blackboard[BB_ATTACK_TARGET])
		return ("[living_mob.summoner]_faction" in the_target.faction)
	return ..()
