/datum/sex_action/rub_ears
	passive_target_parts = SEX_PART_EARS
	reserve_user = PANEL_HAND
	reserve_target = SEX_PART_EARS
	name = "Rub their ears"
	check_same_tile = FALSE
	category = SEX_CATEGORY_HANDS

/datum/sex_action/rub_ears/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(user == target)
		return FALSE
	return TRUE

/datum/sex_action/rub_ears/can_perform(mob/living/user, mob/living/target, list/feedback)
	if(user == target)
		return FALSE
	if(!user.sexcon.Adjacent_Or_Closet(target)) // Should fix the long range ear gropes...
		if(feedback)
			feedback["reason"] = "I need to be closer."
		return FALSE
	return TRUE

/datum/sex_action/rub_ears/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	user.visible_message(span_warning("[user] places [user.p_their()] hands on [target] ears..."), vision_distance = (action_controller.do_subtle_action ? 1 : DEFAULT_MESSAGE_RANGE))
	action_controller.show_progress = 0

/datum/sex_action/rub_ears/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)

	var/do_subtle = action_controller.do_subtle_action
	var/has_sensitive_ears = target.has_nonhuman_ears()
	action_controller.show_progress = !do_subtle

	if(has_sensitive_ears)
		user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective(is_stealth = do_subtle)] rubs [target]'s ears... [target.p_their()] weakness..."), vision_distance = (do_subtle ? 1 : DEFAULT_MESSAGE_RANGE), action_controller = action_controller)
	else
		user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective(is_stealth = do_subtle)] rubs [target]'s ears..."), vision_distance = (do_subtle ? 1 : DEFAULT_MESSAGE_RANGE), action_controller = action_controller)

	if(!do_subtle)
		target.sexcon.make_sucking_noise()

	if(has_sensitive_ears)
		action_controller.perform_sex_action(target, 5, 0, TRUE)
	else
		action_controller.perform_sex_action(target, 0.5, 0, TRUE)

	user.sexcon.handle_passive_ejaculation(target, subtle = action_controller.do_subtle_action)

/datum/sex_action/rub_ears/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	user.visible_message(span_warning("[user] stops rubbing [target]'s ears ..."), vision_distance = (action_controller.do_subtle_action ? 1 : DEFAULT_MESSAGE_RANGE))

/datum/sex_action/rub_ears/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE
