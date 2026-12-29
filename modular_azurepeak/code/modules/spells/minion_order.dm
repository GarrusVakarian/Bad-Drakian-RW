/obj/effect/proc_holder/spell/invoked/minion_order
	name = "Order Minions"
	desc = "Command visible minions within 12 tiles. Middle-click yourself to have them follow you, a tile to send them there, or an enemy to focus their attacks.<br>\
	Middle-click one of your minions to toggle its aggression."
	overlay_icon = 'icons/mob/actions/zizomiracles.dmi'
	action_icon = 'icons/mob/actions/zizomiracles.dmi'
	overlay_state = "ZIZO"
	range = 12
	associated_skill = /datum/skill/misc/athletics
	chargedrain = 1
	chargetime = 0 SECONDS
	releasedrain = 0
	recharge_time = 1 SECONDS
	var/order_range = 12
	var/familiar_only = FALSE
	var/companion_count = 0
	var/faction_ordering = FALSE ///this sets whether it orders mobs the user is aligned with in range or just mobs who are the character's 'friends' (ie, their summons)

/obj/effect/proc_holder/spell/invoked/minion_order/lich //as an example, this should allow the lich to command the entire undead faction
	faction_ordering = TRUE

/obj/effect/proc_holder/spell/invoked/minion_order/cast(list/targets, mob/user)
	if(!user?.mind?.current || !length(targets))
		return FALSE
	var/atom/target = targets[1]
	var/faction_tag = "[user.mind.current.real_name]_faction"
	if(isturf(target))
		return process_minions("goto", target, faction_tag = faction_tag, caster = user)
	if(!isliving(target))
		revert_cast(user)
		return FALSE

	var/mob/living/recipient = target
	var/order_type = "attack"
	if(recipient == user)
		order_type = "follow"
	else if(type == /obj/effect/proc_holder/spell/invoked/minion_order && istype(recipient, /mob/living/simple_animal/pet/familiar) && get_familiar_summoner(recipient) == user)
		order_type = "toggle_stance"
	else if(istype(recipient, /mob/living/simple_animal/hostile/retaliate/rogue/mossback) && recipient.summoner)
		var/mob/living/simple_animal/crab = recipient
		if(crab.owner == user)
			order_type = "toggle_stance"
		else if(faction_tag in recipient.faction)
			revert_cast(user)
			return FALSE
	else if(faction_tag in recipient.faction)
		order_type = istype(recipient, /mob/living/simple_animal) ? "toggle_stance" : "aggressive"
	return process_minions(order_type, target = recipient, faction_tag = faction_tag, caster = user)

/obj/effect/proc_holder/spell/invoked/minion_order/proc/process_minions(order_type, turf/target_location, mob/living/target, faction_tag, mob/caster)
	var/count = 0
	var/msg
	for(var/mob/living/simple_animal/minion in view(order_range, caster))
		if(minion.client || (order_type == "toggle_stance" && minion != target))
			continue
		if(istype(minion, /mob/living/simple_animal/pet/familiar))
			var/mob/living/simple_animal/pet/familiar/pet = minion
			if(type != /obj/effect/proc_holder/spell/invoked/minion_order || pet.familiar_summoner != caster || !pet.give_companion_order(order_type, target_location, target))
				continue
			count++
			switch(order_type)
				if("toggle_stance")
					msg = pet.passive_companion ? "stay peaceful." : "defend you."
				if("follow")
					msg = "follow you."
				if("goto")
					msg = "go to [target_location]."
				if("attack")
					msg = "attack [target.name]."
			continue
		if(familiar_only || minion.loc == caster.loc || !minion.ai_controller)
			continue
		var/is_mossback = istype(minion, /mob/living/simple_animal/hostile/retaliate/rogue/mossback) && minion.summoner
		if(is_mossback)
			// A name change or Primordial Mark can change the faction tag. The summoner owns the crab.
			if(minion.owner != caster || order_type == "aggressive")
				continue
		else if(faction_ordering ? !caster.faction_check_mob(minion) : !(faction_tag in minion.faction))
			continue

		var/datum/ai_controller/controller = minion.ai_controller
		if(controller.ai_status == AI_STATUS_IDLE)
			controller.reset_ai_status()
		controller.CancelActions()
		controller.set_minion_leader(null)
		controller.clear_blackboard_key(BB_BASIC_MOB_CURRENT_TARGET)
		controller.clear_blackboard_key(BB_TRAVEL_DESTINATION)
		controller.clear_blackboard_key(BB_BASIC_MOB_RETALIATE_LIST)
		if(is_mossback)
			controller.clear_blackboard_key(BB_ATTACK_TARGET)
			controller.clear_blackboard_key(BB_BASIC_MOB_CURRENT_TARGET_HIDING_LOCATION)
			if(order_type != "toggle_stance")
				controller.set_blackboard_key(BB_BASIC_MOB_TAMED, TRUE)
				minion.faction |= "neutral"

		count++
		switch(order_type)
			if("goto")
				controller.set_blackboard_key(BB_TRAVEL_DESTINATION, target_location)
				msg = "go to [target_location]."
			if("follow")
				controller.set_minion_leader(target)
				msg = "follow you."
			if("aggressive")
				msg = "roam free."
			if("attack")
				controller.set_blackboard_key(is_mossback ? BB_ATTACK_TARGET : BB_BASIC_MOB_CURRENT_TARGET, target)
				msg = "attack [target.name]."
			if("toggle_stance")
				var/peaceful = is_mossback ? !controller.blackboard[BB_BASIC_MOB_TAMED] : !("neutral" in minion.faction)
				if(is_mossback)
					controller.set_blackboard_key(BB_BASIC_MOB_TAMED, peaceful)
				if(peaceful)
					minion.faction |= "neutral"
					msg = "calm down."
				else
					minion.faction -= "neutral"
					msg = "attack nearby strangers."
	if(!count)
		to_chat(caster, "We weren't able to order anyone.")
		revert_cast(caster)
		return FALSE
	to_chat(caster, "Ordered [count] minion[count == 1 ? "" : "s"] to [msg]")
	return TRUE
