/datum/sex_action/masturbate_penis_other
	passive_target_parts = SEX_PART_COCK
	reserve_user = PANEL_HAND
	name = "Jerk them off"
	check_same_tile = FALSE
	category = SEX_CATEGORY_HANDS
	target_sex_part = SEX_PART_COCK

/datum/sex_action/masturbate_penis_other/proc/get_item_suffix(mob/living/carbon/human/user)
	var/obj/item/held_item = user.get_active_held_item()
	if(!held_item || (held_item.item_flags & ABSTRACT))
		return ""
	return " with \the [held_item]"

/datum/sex_action/masturbate_penis_other/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	var/item_suffix = get_item_suffix(user)
	action_controller.action_item_suffix = item_suffix
	var/start_message
	if(HAS_TRAIT(user, TRAIT_TINY) && !HAS_TRAIT(target, TRAIT_TINY))
		start_message = item_suffix ? "[user] starts rubbing [target]'s cock[item_suffix]..." : "[user] starts rubbing both hands against [target]'s cock..."
	else if(!HAS_TRAIT(user, TRAIT_TINY) && HAS_TRAIT(target, TRAIT_TINY))
		start_message = "[user] starts jerking off [target]'s tiny cock[item_suffix || " between their thumb and finger"]..."
	else
		start_message = "[user] starts jerking [target]'s cock[item_suffix]..."
	user.visible_message(span_warning(start_message), vision_distance = (action_controller.do_subtle_action ? 1 : DEFAULT_MESSAGE_RANGE))
	action_controller.show_progress = 0

/datum/sex_action/masturbate_penis_other/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	var/do_subtle = action_controller.do_subtle_action
	action_controller.show_progress = !do_subtle

	action_controller.action_item_suffix = get_item_suffix(user)
	var/chosen_verb = pick(list("jerks [target]'s cock", "strokes [target]'s cock", "masturbates [target]", "jerks off [target]"))
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective(is_stealth = do_subtle)] [chosen_verb][action_controller.action_item_suffix]..."), vision_distance = (do_subtle ? 1 : DEFAULT_MESSAGE_RANGE), action_controller = action_controller)
	if(!do_subtle)
		action_controller.generic_sex_noise()

	action_controller.perform_sex_action(target, 2, 0, TRUE)

	target.sexcon.handle_passive_ejaculation(user, subtle = action_controller.do_subtle_action)


/datum/sex_action/masturbate_penis_other/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	user.visible_message(span_warning("[user] stops jerking [target]'s cock[action_controller.action_item_suffix]."), vision_distance = (action_controller.do_subtle_action ? 1 : DEFAULT_MESSAGE_RANGE))

/datum/sex_action/masturbate_penis_other/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE
