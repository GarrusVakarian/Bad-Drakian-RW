/datum/sex_action/masturbate_penis
	reserve_user = PANEL_HAND
	name = "Jerk off"
	category = SEX_CATEGORY_HANDS
	user_sex_part = SEX_PART_COCK // only user part to avoid self-targeting restrictions
	solo = TRUE

/datum/sex_action/masturbate_penis/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	user.visible_message(span_warning("[user] starts jerking off..."), vision_distance = (action_controller.do_subtle_action ? 1 : DEFAULT_MESSAGE_RANGE))
	action_controller.show_progress = 0

/datum/sex_action/masturbate_penis/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	var/do_subtle = action_controller.do_subtle_action
	action_controller.show_progress = !do_subtle

	var/chosen_verb = pick(list("jerks [user.p_their()] cock", "strokes [user.p_their()] cock", "masturbates", "jerks off"))
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective(is_stealth = do_subtle)] [chosen_verb]..."), vision_distance = (do_subtle ? 1 : DEFAULT_MESSAGE_RANGE), action_controller = action_controller)
	if(!do_subtle)
		action_controller.generic_sex_noise()

	action_controller.perform_sex_action(user, 2, 0, TRUE, apply_sensitivity = FALSE)

	user.sexcon.handle_passive_ejaculation(subtle = action_controller.do_subtle_action)


/datum/sex_action/masturbate_penis/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	user.visible_message(span_warning("[user] stops jerking off."), vision_distance = (action_controller.do_subtle_action ? 1 : DEFAULT_MESSAGE_RANGE))

/datum/sex_action/masturbate_penis/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE
