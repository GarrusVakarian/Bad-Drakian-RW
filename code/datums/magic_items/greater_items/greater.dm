#define PHOENIX_GUARD_COOLDOWN 60 SECONDS
#define FROSTVEIL_COOLDOWN 20 SECONDS
#define LIGHTNING_COOLDOWN 40 SECONDS
#define LIFESTEAL_COOLDOWN 10 SECONDS
#define VOIDTOUCHED_COOLDOWN 10 SECONDS
///T3 Enchantmentsdatum
/datum/magic_item/greater/lifesteal
	confirmed_hits_only = TRUE
	offensive_cooldown = LIFESTEAL_COOLDOWN
	name = "life steal"
	description = "It seems bloodthirsty."
	var/flat_heal = 25
	var/static/list/damage_heal_order = list(BRUTE, BURN, OXY)
	var/warned = FALSE

/datum/magic_item/greater/lifesteal/projectile_hit(atom/fired_from, atom/movable/firer, atom/target, Angle)
	return trigger_offensive_effect(fired_from, firer, target)

/datum/magic_item/greater/lightning
	confirmed_hits_only = TRUE
	offensive_cooldown = LIGHTNING_COOLDOWN
	name = "lightning"
	description = "It has small arcs of electricity dance across it"

/datum/magic_item/greater/frostveil
	confirmed_hits_only = TRUE
	offensive_cooldown = FROSTVEIL_COOLDOWN
	name = "frostveil"
	description = "It feels rather cold."

/datum/magic_item/greater/frostveil/on_hit_response(obj/item/I, mob/living/carbon/human/owner, mob/living/carbon/human/attacker)
	if(!try_start_cooldown(owner, FROSTVEIL_COOLDOWN))
		return
	if(isliving(attacker) && attacker != owner)
		attacker.apply_status_effect(/datum/status_effect/debuff/cold)
		attacker.visible_message(span_danger("[I] chills [attacker]!"))

/datum/magic_item/greater/phoenixguard
	name = "phoenixguard"
	description = "It gives off radiant heat."
	var/last_used

/datum/magic_item/greater/phoenixguard/on_hit_response(obj/item/I, mob/living/carbon/human/owner, mob/living/carbon/human/attacker)
	if(!valid_offensive_target(owner, attacker) || owner.has_status_effect(/datum/status_effect/debuff/enchantmenttriggered, "[type]"))
		return
	if(apply_offensive_fire(attacker, 5))
		try_start_cooldown(owner, PHOENIX_GUARD_COOLDOWN)
		attacker.visible_message(span_danger("[I] sets [attacker] on fire!"))

/datum/magic_item/greater/woundclosing
	name = "wound closing"
	description = "It pulses with healing magick."
	var/active_item = FALSE

/datum/magic_item/greater/woundclosing/on_equip(obj/item/i, mob/living/user, slot)
	if(slot == ITEM_SLOT_HANDS)
		return
	if(active_item)
		return
	else
		user.mind.AddSpell(new /obj/effect/proc_holder/spell/invoked/wound_closure)
		to_chat(user, span_notice("[i] feels warm against fingers."))
		active_item = TRUE

/datum/magic_item/greater/woundclosing/on_drop(obj/item/i, mob/living/user)
	if(active_item)
		active_item = FALSE
		user.mind.RemoveSpell(/obj/effect/proc_holder/spell/invoked/wound_closure)
		to_chat(user, span_notice("The warmth of [i] fades away."))

/datum/magic_item/greater/returningweapon
	name = "returning weapon"
	description = "It glows with arcane sigils."
	var/active_item = FALSE

/datum/magic_item/greater/returningweapon/on_equip(obj/item/i, mob/living/user, slot)
	if(slot == ITEM_SLOT_HANDS)
		return
	if(active_item)
		return
	else
		active_item = TRUE
		user.mind.AddSpell(new /obj/effect/proc_holder/spell/targeted/summonweapon)
		to_chat(user, span_notice("I feel the magick within [i] resonate with my own."))

/datum/magic_item/greater/returningweapon/on_drop(obj/item/i, mob/living/user)
	if(active_item)
		user.mind.RemoveSpell(/obj/effect/proc_holder/spell/targeted/summonweapon)
		to_chat(user, span_notice("the warmth of [i] fades away."))
		active_item = FALSE

/datum/magic_item/greater/sharpshooter
	name = "sharpshooting"
	description = "It has the imprint of a bowstring."
	var/active_item = FALSE
	var/datum/skill_holder/boosted_skills
	var/list/experience_added = list()

/datum/magic_item/greater/sharpshooter/on_equip(obj/item/i, mob/living/user, slot)
	if(slot == ITEM_SLOT_HANDS || active_item)
		return
	active_item = TRUE
	user.change_stat(STATKEY_PER, 2, REF(src))
	boosted_skills = user.ensure_skills()
	LAZYADD(boosted_skills.sharpshooting_sources, src)
	apply_skill_bonus()
	to_chat(user, span_notice("I feel more dexterious!"))

/datum/magic_item/greater/sharpshooter/proc/apply_skill_bonus()
	var/static/list/ranged_skills = list(/datum/skill/combat/bows, /datum/skill/combat/crossbows, /datum/skill/combat/slings)
	for(var/skill in ranged_skills)
		var/bonus = min(2, SKILL_LEVEL_LEGENDARY - boosted_skills.get_skill_level(skill))
		if(bonus <= 0)
			continue
		var/datum/skill/skill_ref = GetSkillRef(skill)
		var/old_experience = boosted_skills.skill_experience[skill_ref]
		boosted_skills.adjust_skillrank(skill, bonus, TRUE)
		experience_added[skill] = boosted_skills.skill_experience[skill_ref] - old_experience

/datum/magic_item/greater/sharpshooter/on_drop(obj/item/i, mob/living/user)
	if(!active_item)
		return
	active_item = FALSE
	user.change_stat(STATKEY_PER, 0, REF(src))
	if(!QDELETED(boosted_skills))
		LAZYREMOVE(boosted_skills.sharpshooting_sources, src)
		if(length(experience_added))
			remove_skill_bonus()
			// Redistribute the available ranks after removing a piece that reached the cap.
			for(var/datum/magic_item/greater/sharpshooter/enchantment as anything in boosted_skills.sharpshooting_sources)
				enchantment.remove_skill_bonus()
			for(var/datum/magic_item/greater/sharpshooter/enchantment as anything in boosted_skills.sharpshooting_sources)
				enchantment.apply_skill_bonus()
	boosted_skills = null
	experience_added.Cut()
	to_chat(user, span_notice("I feel mundane once more"))

/datum/magic_item/greater/sharpshooter/proc/remove_skill_bonus()
	for(var/skill in experience_added)
		boosted_skills.adjust_experience(skill, -experience_added[skill], TRUE)
	experience_added.Cut()

/datum/magic_item/greater/lifesteal/apply_offensive_effect(obj/item/source, mob/living/user, mob/living/target)
	var/damage_before = user.getBruteLoss() + user.getFireLoss() + user.getOxyLoss()
	user.heal_ordered_damage(flat_heal, damage_heal_order)
	if(user.getBruteLoss() + user.getFireLoss() + user.getOxyLoss() >= damage_before)
		return FALSE
	user.visible_message(span_danger("[source] drains life from [target]!"))
	return TRUE

/datum/magic_item/greater/lightning/proc/shock_target(mob/living/target)
	var/health_before = target.health
	if(!target.electrocute_act(1, src, 1, SHOCK_NOSTUN) || target.health >= health_before)
		return FALSE
	target.Immobilize(0.5 SECONDS)
	target.apply_status_effect(/datum/status_effect/debuff/clickcd, 6 SECONDS)
	target.apply_status_effect(/datum/status_effect/buff/lightningstruck, 6 SECONDS)
	return TRUE

/datum/magic_item/greater/lightning/apply_offensive_effect(obj/item/source, mob/living/user, mob/living/target)
	if(!shock_target(target))
		return FALSE
	for(var/mob/living/nearby in range(2, target))
		if(nearby == target || nearby == user || nearby.stat == DEAD)
			continue
		if(prob(30) && shock_target(nearby))
			new /obj/effect/temp_visual/lightning(get_turf(target), get_turf(nearby))
	return TRUE

/datum/magic_item/greater/frostveil/apply_offensive_effect(obj/item/source, mob/living/user, mob/living/target)
	var/datum/status_effect/debuff/cold/applied = target.apply_status_effect(/datum/status_effect/debuff/cold)
	if(!istype(applied) || QDELETED(applied))
		return FALSE
	target.visible_message(span_danger("[source] chills [target]!"))
	return TRUE

#undef PHOENIX_GUARD_COOLDOWN
#undef FROSTVEIL_COOLDOWN
#undef LIGHTNING_COOLDOWN
#undef LIFESTEAL_COOLDOWN
#undef VOIDTOUCHED_COOLDOWN
