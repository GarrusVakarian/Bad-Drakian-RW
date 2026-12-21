/datum/sex_action/masturbate_breasts
	reserve_user = PANEL_HAND
	name = "Rub breasts"
	category = SEX_CATEGORY_HANDS
	user_sex_part = SEX_PART_BREASTS
	solo = TRUE

/datum/sex_action/masturbate_breasts/get_display_name(mob/living/carbon/human/user, mob/living/carbon/human/target)
	return "Rub [user.get_chest_word()]"

/datum/sex_action/masturbate_breasts/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	user.visible_message(span_warning("[user] starts rubbing [user.p_their()] [user.get_chest_word()]..."), vision_distance = (action_controller.do_subtle_action ? 1 : DEFAULT_MESSAGE_RANGE))
	action_controller.show_progress = 0

/datum/sex_action/masturbate_breasts/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	var/do_subtle = action_controller.do_subtle_action
	action_controller.show_progress = !do_subtle

	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective(is_stealth = do_subtle)] fondles [user.p_their()] [user.get_chest_word()]..."), vision_distance = (do_subtle ? 1 : DEFAULT_MESSAGE_RANGE), action_controller = action_controller)

	action_controller.perform_sex_action(user, 1, 4, TRUE, apply_sensitivity = FALSE)
	user.sexcon.handle_passive_ejaculation(subtle = action_controller.do_subtle_action)
	user.drip_panel_milk(user, do_subtle ? 1 : DEFAULT_MESSAGE_RANGE)


/datum/sex_action/masturbate_breasts/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	user.visible_message(span_warning("[user] stops fondling [user.p_their()] [user.get_chest_word()]."), vision_distance = (action_controller.do_subtle_action ? 1 : DEFAULT_MESSAGE_RANGE))

/datum/sex_action/masturbate_breasts/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE
