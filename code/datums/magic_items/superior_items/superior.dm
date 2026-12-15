///T2 Enchantments
/datum/magic_item/superior/nightvision
	name = "night vision"
	description = "It has a sigil of Noc's eye."
	var/active_item = FALSE

/datum/magic_item/superior/nightvision/on_equip(obj/item/i, mob/living/user, slot)
	. = ..()
	if(slot == ITEM_SLOT_HANDS)
		return
	if(active_item)
		return
	else
		ADD_TRAIT(user, TRAIT_DARKVISION, "[type]")
		active_item = TRUE
		to_chat(user, span_notice("I can see much better!"))


/datum/magic_item/superior/nightvision/on_drop(obj/item/i, mob/living/user)
	if(active_item)
		REMOVE_TRAIT(user, TRAIT_DARKVISION, "[type]")
		active_item = FALSE
		to_chat(user, span_notice("I feel mundane once more"))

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
	var/active_item = FALSE

/datum/magic_item/superior/featherstep/on_equip(obj/item/i, mob/living/user, slot)
	. = ..()
	if(slot == ITEM_SLOT_HANDS)
		return
	if(active_item)
		return
	else
		active_item = TRUE
		ADD_TRAIT(user, TRAIT_LIGHT_STEP, REF(src))
		user.change_stat(STATKEY_SPD, 1, REF(src))
		to_chat(user, span_notice("I feel much more nimble!"))


/datum/magic_item/superior/featherstep/on_drop(obj/item/i, mob/living/user)
	if(active_item)
		active_item = FALSE
		REMOVE_TRAIT(user, TRAIT_LIGHT_STEP, REF(src))
		user.change_stat(STATKEY_SPD, 0, REF(src))
		to_chat(user, span_notice("I feel mundane once more"))

/datum/magic_item/superior/climbing
	name = "spider's movement"
	description = "It bristles with ends like fine hairs."
	var/active_item = FALSE
	var/masterclimber = FALSE
	var/legendaryclimber = FALSE

/datum/magic_item/superior/climbing/on_equip(obj/item/i, mob/living/user, slot)
	. = ..()
	if(user.get_skill_level(/datum/skill/misc/climbing)== 6)
		to_chat(user, span_notice("I'm too skilled to use this"))
		return
	if(slot == ITEM_SLOT_HANDS)
		return
	if(active_item)
		return
	else
		active_item = TRUE
		if(user.get_skill_level(/datum/skill/misc/climbing)== 5)
			masterclimber = TRUE
			user.adjust_skillrank(/datum/skill/misc/climbing, 1, TRUE)
		else
			user.adjust_skillrank(/datum/skill/misc/climbing, 2, TRUE)
		to_chat(user, span_notice("I feel almost spiderlike!"))

/datum/magic_item/superior/climbing/on_drop(obj/item/i, mob/living/user)
	. = ..()
	if(active_item)
		active_item = FALSE
		if(masterclimber)
			user.adjust_skillrank(/datum/skill/misc/climbing, -1, TRUE)
		else
			user.adjust_skillrank(/datum/skill/misc/climbing, -2, TRUE)
		to_chat(user, span_notice("I feel mundane once more"))

/datum/magic_item/superior/thievery
	name = "fast fingers"
	description = "It looks like it fits just right"
	var/active_item = FALSE
	var/masterstealer = FALSE
	var/legendstealer = FALSE
	var/legendlockpick = FALSE

/datum/magic_item/superior/thievery/on_equip(obj/item/i, mob/living/user, slot)
	. = ..()
	if((user.get_skill_level(/datum/skill/misc/stealing)== 6) && (user.get_skill_level(/datum/skill/misc/lockpicking)== 6))
		to_chat(user, span_notice("I'm too skilled to use this"))
		return
	if(slot == ITEM_SLOT_HANDS)
		return
	if(active_item)
		return
	else
		active_item = TRUE
		legendstealer = FALSE
		masterstealer = FALSE
		legendlockpick = FALSE
		if (user.get_skill_level(/datum/skill/misc/stealing) == 6)
			legendstealer = TRUE
		else if (user.get_skill_level(/datum/skill/misc/stealing)== 5)
			user.adjust_skillrank(/datum/skill/misc/stealing, 1, TRUE)
			masterstealer = TRUE
		else
			user.adjust_skillrank(/datum/skill/misc/stealing, 2, TRUE)

		if (user.get_skill_level(/datum/skill/misc/lockpicking)== 6)
			legendlockpick = TRUE
		else
			user.adjust_skillrank(/datum/skill/misc/lockpicking, 1, TRUE)

		to_chat(user, span_notice("I feel more dexterious!"))

/datum/magic_item/superior/thievery/on_drop(obj/item/i, mob/living/user)
	. = ..()
	if(active_item)
		active_item = FALSE
		if (!legendstealer)
			if (masterstealer)
				user.adjust_skillrank(/datum/skill/misc/stealing, -1, TRUE)
			else
				user.adjust_skillrank(/datum/skill/misc/stealing, -2, TRUE)
		if(!legendlockpick)
			user.adjust_skillrank(/datum/skill/misc/lockpicking, -1, TRUE)
		to_chat(user, span_notice("I feel mundane once more"))

/datum/magic_item/superior/trekk
	name = "Longstriding"
	description = "It looks like it can be used to move through rough terrain"
	var/active_item = FALSE

/datum/magic_item/superior/trekk/on_equip(obj/item/i, mob/living/user, slot)
	. = ..()
	if(slot == ITEM_SLOT_HANDS)
		return
	if(active_item)
		return
	else
		active_item = TRUE
		ADD_TRAIT(user, TRAIT_LONGSTRIDER, REF(src))
		to_chat(user, span_notice("I feel like I can move through rough ground easily!"))

/datum/magic_item/superior/trekk/on_drop(obj/item/i, mob/living/user)
	if(active_item)
		active_item = FALSE
		REMOVE_TRAIT(user, TRAIT_LONGSTRIDER, REF(src))
		to_chat(user, span_notice("I feel mundane once more"))

/datum/magic_item/superior/smithing
	name = "smithing"
	description = "It's warm with forge flame."

/datum/magic_item/superior/smithing/on_apply(obj/item/i)
	.=..()
	var/obj/item/rogueweapon/hammer/hammer = i
	hammer.quality = hammer.quality *2
