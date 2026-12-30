///T2 Enchantments
/datum/magic_item/superior/nightvision
	name = "night vision"
	description = "It has a sigil of Noc's eye."
	parent_type = /datum/magic_item/passive
	trait = TRAIT_DARKVISION
	gain_message = "I can see much better!"

/datum/magic_item/superior/unbreaking
	name = "unbreaking"
	description = "It has been reinforced to withstand more damage."

/datum/magic_item/superior/unbreaking/on_apply(obj/item/i)
	. = ..()
	i.max_integrity += 50
	i.obj_integrity += 50

/datum/magic_item/superior/fireresist
	name = "fire resistance"
	description = "It protects its wearer from catching fire, unless they are weak to silver."
	var/mob/living/active_wearer

/datum/magic_item/superior/fireresist/on_equip(obj/item/i, mob/living/user, slot)
	. = ..()
	if(i.loc != user || active_wearer == user || (slot in list(ITEM_SLOT_HANDS, SLOT_HANDS, SLOT_L_STORE, SLOT_R_STORE, SLOT_S_STORE)))
		return
	if(active_wearer)
		remove_fire_protection(active_wearer)
	if(HAS_TRAIT(user, TRAIT_SILVER_WEAK))
		to_chat(user, span_warning("My silver weakness prevents this enchantment from protecting me against fire."))
		return
	active_wearer = user
	RegisterSignal(user, SIGNAL_ADDTRAIT(TRAIT_SILVER_WEAK), PROC_REF(on_silver_weakness))
	ADD_TRAIT(user, TRAIT_NOFIRE, REF(src))
	to_chat(user, span_notice("I feel fire-resistant!"))

/datum/magic_item/superior/fireresist/on_drop(obj/item/i, mob/living/user)
	if(active_wearer != user)
		return
	remove_fire_protection(user)
	to_chat(user, span_notice("I feel mundane once more"))

/datum/magic_item/superior/fireresist/proc/on_silver_weakness(mob/living/user)
	SIGNAL_HANDLER
	if(active_wearer != user)
		return
	remove_fire_protection(user)
	to_chat(user, span_warning("My silver weakness prevents this enchantment from protecting me against fire."))

/datum/magic_item/superior/fireresist/proc/remove_fire_protection(mob/living/user)
	active_wearer = null
	UnregisterSignal(user, SIGNAL_ADDTRAIT(TRAIT_SILVER_WEAK))
	REMOVE_TRAIT(user, TRAIT_NOFIRE, REF(src))

/datum/magic_item/superior/featherstep
	name = "feather step"
	description = "It feels as light as a feather"
	parent_type = /datum/magic_item/passive
	trait = TRAIT_LIGHT_STEP
	stat_key = STATKEY_SPD
	gain_message = "I feel much more nimble!"

/datum/magic_item/superior/climbing
	name = "spider's movement"
	description = "It bristles with ends like fine hairs."
	parent_type = /datum/magic_item/passive

/datum/magic_item/superior/climbing/grant_bonus(mob/living/user, datum/enchantment_bonus/bonus)
	bonus.boost_skill(user, /datum/skill/misc/climbing, 2)
	to_chat(user, length(bonus.experience_added) ? span_notice("I feel almost spiderlike!") : span_notice("I'm too skilled to use this"))

/datum/magic_item/superior/thievery
	name = "fast fingers"
	description = "It looks like it fits just right"
	parent_type = /datum/magic_item/passive

/datum/magic_item/superior/thievery/grant_bonus(mob/living/user, datum/enchantment_bonus/bonus)
	bonus.boost_skill(user, /datum/skill/misc/stealing, 2)
	bonus.boost_skill(user, /datum/skill/misc/lockpicking, 1)
	to_chat(user, length(bonus.experience_added) ? span_notice("I feel more dexterous!") : span_notice("I'm too skilled to use this"))

/datum/magic_item/superior/trekk
	name = "Longstriding"
	description = "It looks like it can be used to move through rough terrain"
	parent_type = /datum/magic_item/passive
	trait = TRAIT_LONGSTRIDER
	gain_message = "I feel like I can move through rough ground easily!"

/datum/magic_item/superior/smithing
	name = "smithing"
	description = "It's warm with forge flame."

/datum/magic_item/superior/smithing/on_apply(obj/item/i)
	.=..()
	var/obj/item/rogueweapon/hammer/hammer = i
	hammer.quality = hammer.quality *2
