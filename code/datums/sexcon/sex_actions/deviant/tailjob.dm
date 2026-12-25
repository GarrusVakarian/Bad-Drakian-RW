/datum/sex_action/tailjob
	passive_target_parts = SEX_PART_COCK
	name = "Jerk them off with tail"
	check_same_tile = FALSE
	user_sex_part = SEX_PART_TAIL
	target_sex_part = SEX_PART_COCK

/datum/sex_action/tailjob/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] slides their tail around [target]'s cock..."))

/datum/sex_action/tailjob/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] strokes [target]'s cock with their tail."), action_controller = action_controller)
	action_controller.make_sucking_noise()

	action_controller.perform_sex_action(target, 2, 0, TRUE)

	target.sexcon.handle_passive_ejaculation(user, subtle = action_controller.do_subtle_action)

/datum/sex_action/tailjob/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] stops jerking [target]'s cock."))

/datum/sex_action/tailjob/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE
