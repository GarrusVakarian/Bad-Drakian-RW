//T1 Enchantments
/datum/magic_item/mundane/woodcut
	name = "woodcutting"
	description = "It is firm like an tree."

/datum/magic_item/mundane/woodcut/on_hit_structure(obj/item/i, obj/target, mob/living/user)
	if(istype(target, /obj/structure/flora))
		var/obj/structure/flora/tree = target
		tree.obj_integrity -= 100
	. = ..()

/datum/magic_item/mundane/mining
	name = "mining"
	description = "It is coated with rock."
	var/active_item = FALSE
	var/datum/skill_holder/boosted_skills
	var/mining_experience_added = 0

/datum/magic_item/mundane/mining/on_hit_structure(obj/item/i, turf/target, mob/living/user)
	if(istype(target, /obj/item/natural/rock))
		var/obj/item/natural/rock/rocktarget = target
		rocktarget.obj_integrity -= 500 //smashs through boulders with ease
	. = ..()

/datum/magic_item/mundane/mining/on_equip(obj/item/i, mob/living/user, slot)
	. = ..()
	if(slot != ITEM_SLOT_HANDS || active_item)
		return
	active_item = TRUE
	user.change_stat(STATKEY_WIL, 1, REF(src))
	var/datum/skill_holder/skills = user.ensure_skills()
	if(skills.get_skill_level(/datum/skill/labor/mining) < SKILL_LEVEL_LEGENDARY)
		var/datum/skill/mining_skill = GetSkillRef(/datum/skill/labor/mining)
		var/previous_experience = skills.skill_experience[mining_skill]
		skills.adjust_skillrank(/datum/skill/labor/mining, 1, TRUE)
		mining_experience_added = skills.skill_experience[mining_skill] - previous_experience
		boosted_skills = skills
	to_chat(user, span_notice("I feel ready to mine!"))

/datum/magic_item/mundane/mining/on_drop(obj/item/i, mob/living/user)
	. = ..()
	if(!active_item)
		return
	active_item = FALSE
	user.change_stat(STATKEY_WIL, 0, REF(src))
	if(mining_experience_added && !QDELETED(boosted_skills))
		boosted_skills.adjust_experience(/datum/skill/labor/mining, -mining_experience_added, TRUE)
	boosted_skills = null
	mining_experience_added = 0
	to_chat(user, span_notice("I feel mundane once more"))

/datum/magic_item/mundane/xylix
	name = "Xylix's boon"
	description = "It almost seems to give off the faint sound of laughter."
	var/active_item = FALSE

/datum/magic_item/mundane/xylix/on_equip(obj/item/i, mob/living/user, slot)
	. = ..()
	if(slot == ITEM_SLOT_HANDS)
		return
	if(active_item)
		return
	else
		user.change_stat(STATKEY_LCK, 1, REF(src))
		to_chat(user, span_notice("I feel rather lucky"))
		active_item = TRUE

/datum/magic_item/mundane/xylix/on_drop(obj/item/i, mob/living/user)
	if(active_item)
		active_item = FALSE
		user.change_stat(STATKEY_LCK, 0, REF(src))
		to_chat(user, span_notice("I feel mundane once more"))

/datum/magic_item/mundane/unyieldinglight
	name = "unyielding light"
	description = "Its light reaches twice as far when lit."

/datum/magic_item/mundane/unyieldinglight/on_apply(obj/item/i)
	. = ..()
	var/datum/component/overlay_lighting/lighting = i.GetComponent(/datum/component/overlay_lighting)
	var/outer_range = (lighting?.range || i.light_outer_range) * 2
	if(lighting)
		lighting.max_range = max(lighting.max_range, outer_range)
	i.set_light_range(i.light_inner_range * 2, outer_range)

/datum/magic_item/mundane/holding
	name = "storage"
	description = "It seems bigger on the inside."

/datum/magic_item/mundane/holding/on_apply(obj/item/i)
	.=..()
	var/obj/item/storage = i
	var/datum/component/storage/STR = storage.GetComponent(/datum/component/storage)
	if(STR.max_w_class == WEIGHT_CLASS_SMALL)
		STR.max_w_class++
	STR.screen_max_columns = STR.screen_max_columns + 2

/datum/magic_item/mundane/revealing
	name = "revealing light"
	description = "Right-click this item while holding or wearing it to kindle its white light or put it out."
	activates_on_right_click = TRUE
	var/active = FALSE

/datum/magic_item/mundane/revealing/activate_enchantment(obj/item/item, mob/living/user)
	if(!can_activate_enchantment(item, user))
		return
	if(!item.GetComponent(/datum/component/overlay_lighting))
		item.light_system = MOVABLE_LIGHT
		item.AddComponent(/datum/component/overlay_lighting)
	active = !active
	item.set_light_range(2, 10)
	item.set_light_power(1)
	item.set_light_color(LIGHT_COLOR_WHITE)
	item.set_light_on(active)
	item.update_icon()
	var/message = active ? "I kindle a white light in [item]." : "The light in [item] fades."
	to_chat(user, span_notice(message))

/datum/magic_item/mundane/fairseeming
	name = "fair seeming"
	description = "Right-click this item while holding or wearing it to wash away grime."
	activates_on_right_click = TRUE

/datum/magic_item/mundane/fairseeming/activate_enchantment(obj/item/item, mob/living/user)
	if(!can_activate_enchantment(item, user) || user.doing)
		return
	to_chat(user, span_notice("A faint shimmer of glamour gathers around me."))
	if(!do_after(user, 2 SECONDS, needhand = FALSE, target = item) || !can_activate_enchantment(item, user))
		return
	wash_atom(user, CLEAN_STRONG)
	user.remove_stress(/datum/stressevent/sewertouched)
	to_chat(user, span_notice("The glamour settles, and I am spotless once more."))
