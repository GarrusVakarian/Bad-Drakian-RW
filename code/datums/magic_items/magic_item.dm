/datum/magic_item
	var/name = "Name of Magical Item Effect"
	var/description = "A MAGICAL ITEM, WOW!"
	var/confirmed_hits_only = FALSE
	var/offensive_cooldown = 0
	var/offensive_trigger_running = FALSE
	var/activates_on_right_click = FALSE

/datum/magic_item/proc/try_start_cooldown(mob/living/gate_holder, cooldown_time)
	var/status_id = "[type]"
	if(gate_holder.has_status_effect(/datum/status_effect/debuff/enchantmenttriggered, status_id))
		return FALSE
	gate_holder.apply_status_effect(/datum/status_effect/debuff/enchantmenttriggered, cooldown_time, status_id)
	return TRUE

/datum/magic_item/proc/on_apply(obj/item/i)
	if(confirmed_hits_only)
		RegisterSignal(i, COMSIG_PROJECTILE_ENCHANTMENT_HIT, PROC_REF(projectile_hit))
		RegisterSignal(i, COMSIG_ITEM_ENCHANTMENT_HIT, PROC_REF(on_confirmed_hit))
	else
		RegisterSignal(i, COMSIG_PROJECTILE_ON_HIT, PROC_REF(projectile_hit))
		RegisterSignal(i, COMSIG_ITEM_AFTERATTACK, PROC_REF(on_hit))
	RegisterSignal(i, COMSIG_ITEM_ATTACK_OBJ, PROC_REF(on_hit_structure))
	RegisterSignal(i, COMSIG_ITEM_ATTACK_TURF, PROC_REF(on_hit_turf))
	RegisterSignal(i, COMSIG_ITEM_EQUIPPED, PROC_REF(on_equip))
	RegisterSignal(i, COMSIG_ITEM_PICKUP, PROC_REF(on_pickup))
	RegisterSignal(i, COMSIG_ITEM_DROPPED, PROC_REF(on_drop))
	RegisterSignal(i, COMSIG_ITEM_ATTACK_SELF, PROC_REF(on_use))
	RegisterSignal(i, COMSIG_ITEM_HIT_RESPONSE, PROC_REF(on_hit_response))
	if(activates_on_right_click)
		RegisterSignal(i, COMSIG_ATOM_ATTACK_RIGHT, PROC_REF(on_right_click))
	// If the item is already on a mob, fire on_equip immediately so stat effects apply without re-equip
	if(isliving(i.loc))
		var/mob/living/user = i.loc
		if(user.is_holding(i))
			on_equip(i, user, ITEM_SLOT_HANDS)
		else
			for(var/slot_id in ALL_ITEM_SLOTS + list(SLOT_BACK, SLOT_BELT, SLOT_GLASSES))
				if(user.get_item_by_slot(slot_id) == i)
					on_equip(i, user, slot_id)
					break


/datum/magic_item/proc/on_hit(obj/item/source, atom/target, mob/user, proximity_flag, click_parameters)	//when enchanted item hits a mob/living, do effect.

/datum/magic_item/proc/on_confirmed_hit(obj/item/source, mob/living/target, mob/living/user)
	SIGNAL_HANDLER
	if(!valid_offensive_target(user, target))
		return
	trigger_offensive_effect(source, user, target)

/datum/magic_item/proc/valid_offensive_target(mob/living/user, mob/living/target)
	return isliving(user) && isliving(target) && !QDELETED(user) && !QDELETED(target) && user != target && user.stat != DEAD && target.stat != DEAD

// Effect implementations are synchronous. Do not charge failed/immune/no-op applications.
/datum/magic_item/proc/trigger_offensive_effect(obj/item/source, mob/living/user, mob/living/target)
	if(!valid_offensive_target(user, target) || offensive_trigger_running || user.has_status_effect(/datum/status_effect/debuff/enchantmenttriggered, "[type]"))
		return FALSE
	offensive_trigger_running = TRUE
	var/applied = apply_offensive_effect(source, user, target)
	offensive_trigger_running = FALSE
	if(!applied || QDELETED(user))
		return FALSE
	try_start_cooldown(user, offensive_cooldown)
	return TRUE

/datum/magic_item/proc/apply_offensive_effect(obj/item/source, mob/living/user, mob/living/target)
	return FALSE

/datum/magic_item/proc/apply_offensive_fire(mob/living/target, stacks)
	if("lava" in target.weather_immunities)
		return FALSE
	var/old_stacks = target.fire_stacks
	target.adjust_fire_stacks(stacks)
	target.ignite_mob()
	var/datum/status_effect/fire_handler/fire_stacks/fire = target.has_status_effect(/datum/status_effect/fire_handler/fire_stacks)
	if(istype(fire) && !QDELETED(fire) && fire.on_fire && target.fire_stacks > old_stacks)
		return TRUE
	// Failed ignition must not leave the enchantment's extra fuel behind.
	target.set_fire_stacks(old_stacks)
	return FALSE

/datum/magic_item/proc/on_hit_turf(turf/target, obj/item/I, mob/living/user)		//when enchated item hits a turf, do effect

/datum/magic_item/proc/on_hit_structure(obj/target, obj/item/I, mob/living/user)	//when enchanted item hits structure, do effect

/datum/magic_item/proc/on_equip(obj/item/i, mob/living/user, slot)	//when enchanted item is placed into an equipment slot, do effect

/datum/magic_item/proc/on_pickup(obj/item/i, mob/living/user)		//when enchanted item is picked up, do effect

/datum/magic_item/proc/on_use(obj/item/i, mob/living/user)		//when enchanted item is used in hand, do effect

/datum/magic_item/proc/on_drop(obj/item/i, mob/living/user)		//when enchanted item is dropped, do effect
	addtimer(CALLBACK(src, PROC_REF(drop_effects), i, user), 1)

/datum/magic_item/proc/drop_effects(obj/item/i, mob/living/user)

/datum/magic_item/proc/projectile_hit(atom/fired_from, atom/movable/firer, atom/target, Angle)	//effects when shooting a protectile from an enchanted item

/datum/magic_item/proc/on_hit_response(obj/item/I, mob/living/carbon/human/owner, mob/living/carbon/human/attacker)//use for worn items such as armor to have effects on hit.

/datum/magic_item/proc/on_right_click(obj/item/item, mob/living/user)
	SIGNAL_HANDLER
	if(!can_activate_enchantment(item, user))
		return
	INVOKE_ASYNC(src, PROC_REF(activate_enchantment), item, user)

/datum/magic_item/proc/can_activate_enchantment(obj/item/item, mob/living/user)
	return isliving(user) && !QDELETED(user) && !QDELETED(item) && item.loc == user && !user.incapacitated()

/datum/magic_item/proc/activate_enchantment(obj/item/item, mob/living/user)
	return

/mob/living
	/// Keyed by effect type. Only allocated while wearing or holding enchanted gear.
	var/list/enchantment_bonuses

/// The first and last item can be different. Keep the original grant on the wearer.
/datum/enchantment_bonus
	var/copies = 1
	var/list/skill_ranks
	var/spell_type
	var/datum/skill_holder/skills
	var/list/experience_added
	var/datum/mind/granted_mind
	var/obj/effect/proc_holder/spell/granted_spell

/datum/enchantment_bonus/proc/boost_skill(mob/living/user, skill, ranks)
	LAZYSET(skill_ranks, skill, ranks)
	apply_skill(user, skill, ranks)

/datum/enchantment_bonus/proc/apply_skill(mob/living/user, skill, ranks)
	// An abandoned body can still reference the skill holder now owned by another body.
	var/datum/skill_holder/holder = user.ensure_skills()
	if(holder.current != user)
		return
	skills = holder
	var/bonus = min(ranks, SKILL_LEVEL_LEGENDARY - skills.get_skill_level(skill))
	if(bonus <= 0)
		return
	var/datum/skill/skill_ref = GetSkillRef(skill)
	var/before = skills.skill_experience[skill_ref]
	skills.adjust_skillrank(skill, bonus, TRUE)
	LAZYSET(experience_added, skill, skills.skill_experience[skill_ref] - before)

/datum/enchantment_bonus/proc/clear_grants()
	if(!QDELETED(skills))
		for(var/skill in experience_added)
			skills.adjust_experience(skill, -experience_added[skill], TRUE)
	if(!QDELETED(granted_mind) && !QDELETED(granted_spell))
		granted_mind.spell_list -= granted_spell
		qdel(granted_spell)
	skills = null
	experience_added = null
	granted_mind = null
	granted_spell = null

/datum/enchantment_bonus/proc/apply_grants(mob/living/user)
	if(!skills)
		for(var/skill in skill_ranks)
			apply_skill(user, skill, skill_ranks[skill])
	if(spell_type && user.mind && !user.mind.has_spell(spell_type))
		granted_mind = user.mind
		granted_spell = new spell_type
		user.mind.AddSpell(granted_spell)

/// Only skill XP and mind-owned spells move between bodies. Stats and traits stay on the wearer.
/mob/living/proc/set_enchantment_grants(enabled)
	for(var/effect in enchantment_bonuses)
		var/datum/enchantment_bonus/bonus = enchantment_bonuses[effect]
		if(enabled)
			bonus.apply_grants(src)
		else
			bonus.clear_grants()

/datum/magic_item/passive
	var/mob/living/wearer
	var/held_bonus = FALSE
	var/stat_key
	var/stat_bonus = 1
	var/trait
	var/spell_type
	var/gain_message

/datum/magic_item/passive/on_equip(obj/item/i, mob/living/user, slot)
	var/in_hand = slot == ITEM_SLOT_HANDS || slot == SLOT_HANDS
	var/eligible = isliving(user) && i.loc == user && in_hand == held_bonus && !(slot in list(SLOT_L_STORE, SLOT_R_STORE, SLOT_S_STORE))
	if(wearer)
		if(wearer == user && eligible)
			return
		on_drop(i, wearer)
	if(!eligible)
		return
	wearer = user
	var/datum/enchantment_bonus/bonus = LAZYACCESS(user.enchantment_bonuses, type)
	if(bonus)
		bonus.copies++
		return
	bonus = new
	LAZYSET(user.enchantment_bonuses, type, bonus)
	if(stat_key)
		user.change_stat(stat_key, stat_bonus, REF(bonus))
	if(trait)
		ADD_TRAIT(user, trait, REF(bonus))
	bonus.spell_type = spell_type
	bonus.apply_grants(user)
	grant_bonus(user, bonus)
	if(gain_message && (!spell_type || bonus.granted_spell))
		to_chat(user, span_notice(gain_message))

/datum/magic_item/passive/proc/grant_bonus(mob/living/user, datum/enchantment_bonus/bonus)
	return

/datum/magic_item/passive/on_drop(obj/item/i, mob/living/user)
	if(!wearer || wearer != user)
		return
	wearer = null
	var/datum/enchantment_bonus/bonus = LAZYACCESS(user.enchantment_bonuses, type)
	if(!bonus)
		return
	bonus.copies--
	if(bonus.copies)
		return
	user.enchantment_bonuses -= type
	if(!length(user.enchantment_bonuses))
		user.enchantment_bonuses = null
	if(stat_key)
		user.change_stat(stat_key, 0, REF(bonus))
	if(trait)
		REMOVE_TRAIT(user, trait, REF(bonus))
	var/had_bonus = stat_key || trait || bonus.granted_mind || length(bonus.experience_added)
	bonus.clear_grants()
	remove_bonus(user)
	if(had_bonus)
		to_chat(user, span_notice("I feel mundane once more"))
	qdel(bonus)

/datum/magic_item/passive/proc/remove_bonus(mob/living/user)
	return
