/datum/sex_action/masturbate_other_breasts
	passive_target_parts = SEX_PART_BREASTS | SEX_PART_CHEST
	reserve_user = PANEL_HAND
	name = "Rub their breasts"
	check_same_tile = FALSE
	category = SEX_CATEGORY_HANDS
	target_sex_part = SEX_PART_BREASTS

/datum/sex_action/masturbate_other_breasts/get_display_name(mob/living/carbon/human/user, mob/living/carbon/human/target)
	return "Rub their [target.get_chest_word()]"

/datum/sex_action/masturbate_other_breasts/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	user.visible_message(span_warning("[user] starts rubbing [target]'s [target.get_chest_word()]..."), vision_distance = (action_controller.do_subtle_action ? 1 : DEFAULT_MESSAGE_RANGE))
	action_controller.show_progress = 0

/datum/sex_action/masturbate_other_breasts/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	var/do_subtle = action_controller.do_subtle_action
	action_controller.show_progress = !do_subtle

	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective(is_stealth = do_subtle)] fondles [target]'s [target.get_chest_word()]..."), vision_distance = (do_subtle ? 1 : DEFAULT_MESSAGE_RANGE), action_controller = action_controller)

	action_controller.perform_sex_action(target, 1, 4, TRUE)
	target.sexcon.handle_passive_ejaculation(subtle = action_controller.do_subtle_action)
	target.drip_panel_milk(user, do_subtle ? 1 : DEFAULT_MESSAGE_RANGE)


/datum/sex_action/masturbate_other_breasts/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	user.visible_message(span_warning("[user] stops stroking [target]'s [target.get_chest_word()]."), vision_distance = (action_controller.do_subtle_action ? 1 : DEFAULT_MESSAGE_RANGE))

/datum/sex_action/masturbate_other_breasts/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE
