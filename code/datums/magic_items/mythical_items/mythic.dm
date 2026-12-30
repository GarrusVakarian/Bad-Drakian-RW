#define INFERNAL_FLAME_COOLDOWN 20 SECONDS
#define INFERNAL_FLAME_ARMOR_COOLDOWN 1 MINUTES
#define FREEZING_COOLDOWN 20 SECONDS
#define REWIND_COOLDOWN 20 SECONDS
#define CHAOS_COOLDOWN 10 SECONDS
//T4 Enchantments
/datum/magic_item/mythic/armor_retaliation
	var/obj/item/retaliating_armor
	var/mob/living/carbon/human/armor_wearer
	var/armor_ready_at = 0

/datum/magic_item/mythic/armor_retaliation/on_equip(obj/item/i, mob/living/user, slot)
	if(!ishuman(user) || !isclothing(i) || i.loc != user || (slot in list(ITEM_SLOT_HANDS, SLOT_HANDS, SLOT_L_STORE, SLOT_R_STORE, SLOT_S_STORE)))
		return
	if(armor_wearer == user)
		return
	if(armor_wearer)
		UnregisterSignal(armor_wearer, COMSIG_MOB_INCOMING_MELEE_ATTACK)
	retaliating_armor = i
	armor_wearer = user
	RegisterSignal(user, COMSIG_MOB_INCOMING_MELEE_ATTACK, PROC_REF(on_incoming_melee_attack))

/datum/magic_item/mythic/armor_retaliation/on_drop(obj/item/i, mob/living/user)
	if(armor_wearer != user)
		return
	UnregisterSignal(user, COMSIG_MOB_INCOMING_MELEE_ATTACK)
	retaliating_armor = null
	armor_wearer = null

/datum/magic_item/mythic/armor_retaliation/proc/on_incoming_melee_attack(mob/living/carbon/human/wearer, mob/living/attacker)
	SIGNAL_HANDLER
	var/obj/item/armor = retaliating_armor
	if(world.time < armor_ready_at || world.time < wearer.mob_timers[type] || !valid_offensive_target(wearer, attacker) || QDELETED(armor) || armor.loc != wearer)
		return
	if(wearer.is_holding(armor) || armor == wearer.l_store || armor == wearer.r_store || armor == wearer.s_store)
		return
	retaliate(armor, attacker)
	// Only a successful retaliation spends the cooldown, shared by copies on this wearer.
	if(armor_ready_at > world.time)
		wearer.mob_timers[type] = armor_ready_at

/datum/magic_item/mythic/armor_retaliation/proc/retaliate(obj/item/item, mob/living/attacker)
	return

/datum/magic_item/mythic/infernalflame
	parent_type = /datum/magic_item/mythic/armor_retaliation
	confirmed_hits_only = TRUE
	offensive_cooldown = INFERNAL_FLAME_COOLDOWN
	name = "infernal flame"
	description = "It glows with white hot heat."

/datum/magic_item/mythic/infernalflame/projectile_hit(atom/fired_from, atom/movable/firer, atom/target, Angle)
	return trigger_offensive_effect(fired_from, firer, target)

/datum/magic_item/mythic/infernalflame/retaliate(obj/item/item, mob/living/attacker)
	if(!apply_offensive_fire(attacker, 10))
		return
	armor_ready_at = world.time + INFERNAL_FLAME_ARMOR_COOLDOWN
	attacker.visible_message(span_danger("[item] sets [attacker] on fire!"))

/datum/magic_item/mythic/freezing
	parent_type = /datum/magic_item/mythic/armor_retaliation
	confirmed_hits_only = TRUE
	offensive_cooldown = FREEZING_COOLDOWN
	name = "freezing"
	description = "It feels ice cold."

/datum/magic_item/mythic/freezing/projectile_hit(atom/fired_from, atom/movable/firer, atom/target, Angle)
	return trigger_offensive_effect(fired_from, firer, target)

/datum/magic_item/mythic/freezing/retaliate(obj/item/item, mob/living/attacker)
	var/datum/status_effect/debuff/cold/greater/active_chill = attacker.has_status_effect(/datum/status_effect/debuff/cold/greater)
	var/datum/status_effect/debuff/cold/greater/applied = attacker.apply_status_effect(/datum/status_effect/debuff/cold/greater)
	if(!istype(applied) || QDELETED(applied))
		// Refreshing this status updates the existing datum and returns no new effect.
		if(!istype(active_chill) || QDELETED(active_chill))
			return
	armor_ready_at = world.time + FREEZING_COOLDOWN
	attacker.visible_message(span_danger("[item] chills [attacker] to the bone!"))

/datum/magic_item/mythic/briarcurse
	name = "Briar's curse"
	description = "Its grip seems thorny. Must hurt to use."
	var/last_used

/datum/magic_item/mythic/briarcurse/on_apply(obj/item/i)
	.=..()
	i.force = i.force + 10
	i.force_wielded = i.force_wielded + 10

/datum/magic_item/mythic/briarcurse/on_hit(obj/item/source, atom/target, mob/living/user, proximity_flag, click_parameters)
	.=..()
	if(isliving(target))
		var/mob/living/carbon/H = user
		H.adjustBruteLoss(10)
		to_chat(user, span_notice("[source] gouges you with it's sharp edges!"))

/datum/magic_item/mythic/rewind
	name = "Temporal Rewind"
	description = "Its seems both old and new at the same time."
	var/last_used
	var/active_item = FALSE
	var/warned = FALSE

/datum/magic_item/mythic/rewind/on_hit(obj/item/source, atom/target, mob/user, proximity_flag, click_parameters)
	.=..()
	if(!try_start_cooldown(user, REWIND_COOLDOWN))
		return
	else
		var/turf/target_turf = get_turf(user)
		active_item = TRUE
		last_used = world.time
		sleep(5 SECONDS)
		to_chat(user, span_notice("[source] rewinds you back in time!"))
		do_teleport(user, target_turf, channel = TELEPORT_CHANNEL_QUANTUM)

/datum/magic_item/mythic/rewind/on_hit_response(obj/item/I, mob/living/carbon/human/owner, mob/living/carbon/human/attacker)
	if(!try_start_cooldown(owner, REWIND_COOLDOWN))
		return
	if(!active_item)
		var/turf/target_turf = get_turf(owner)
		active_item = TRUE
		last_used = world.time
		sleep(5 SECONDS)
		to_chat(owner, span_notice("[I] rewinds you back in time!"))
		do_teleport(owner, target_turf, channel = TELEPORT_CHANNEL_QUANTUM)
		active_item = FALSE

/datum/magic_item/mythic/chaos_storm
	confirmed_hits_only = TRUE
	offensive_cooldown = CHAOS_COOLDOWN
	name = "chaos storm"
	description = "It crackles with unpredictable energy."

/datum/magic_item/mythic/chaos_storm/apply_offensive_effect(obj/item/source, mob/living/user, mob/living/target)
	var/health_before = target.health
	switch(rand(1, 5))
		if(1)
			if(!apply_offensive_fire(target, 5))
				return FALSE
			target.apply_damage(15, BURN)
			to_chat(target, span_warning("Chaotic flames engulf you!"))
		if(2)
			if(target.buckled || !(target.mobility_flags & MOBILITY_STAND))
				return FALSE
			if(!(target.status_flags & CANKNOCKDOWN) || HAS_TRAIT(target, TRAIT_STUNIMMUNE))
				return FALSE
			if(target.absorb_stun(0, FALSE))
				return FALSE
			target.set_resting(TRUE, TRUE)
			if(!target.resting)
				return FALSE
			to_chat(target, span_warning("Chaotic force knocks you down!"))
		if(3)
			if(!target.electrocute_act(12, source, 1) || target.health >= health_before)
				return FALSE
			to_chat(target, span_warning("Chaotic lightning courses through you!"))
		if(4)
			var/datum/status_effect/existing_offbalance = target.IsOffBalanced()
			var/previous_duration = existing_offbalance?.duration
			var/datum/status_effect/offbalance = target.OffBalance(2.5 SECONDS)
			if(!istype(offbalance) || QDELETED(offbalance) || (offbalance == existing_offbalance && offbalance.duration <= previous_duration))
				return FALSE
			to_chat(target, span_warning("Chaotic energy disrupts your coordination!"))
		if(5)
			target.confused += 2 SECONDS
			to_chat(target, span_warning("Chaotic energy scrambles your thoughts!"))
	return TRUE


/datum/magic_item/mythic/infernalflame/apply_offensive_effect(obj/item/source, mob/living/user, mob/living/target)
	if(!apply_offensive_fire(target, 10))
		return FALSE
	target.visible_message(span_danger("[source] sets [target] on fire!"))
	return TRUE

/datum/magic_item/mythic/freezing/apply_offensive_effect(obj/item/source, mob/living/user, mob/living/target)
	var/datum/status_effect/freon/freezing/applied = target.apply_status_effect(/datum/status_effect/freon/freezing)
	if(!istype(applied) || QDELETED(applied))
		return FALSE
	target.visible_message(span_danger("[source] freezes [target] solid!"))
	return TRUE

#undef INFERNAL_FLAME_COOLDOWN
#undef INFERNAL_FLAME_ARMOR_COOLDOWN
#undef FREEZING_COOLDOWN
#undef REWIND_COOLDOWN
#undef CHAOS_COOLDOWN
