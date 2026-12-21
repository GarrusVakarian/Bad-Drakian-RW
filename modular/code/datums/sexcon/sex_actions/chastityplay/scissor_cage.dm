/datum/sex_action/chastityplay/scissor_cage
	name = "Scissor against their belt"
	user_sex_part = SEX_PART_CUNT
	user_needs_functional = TRUE
	target_sex_part = SEX_PART_CUNT
	target_needs_chastity = TRUE

/datum/sex_action/chastityplay/scissor_cage/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] maneuvers close and presses [user.p_their()] bare cunt flush against the face of [target]'s chastity belt."))

/datum/sex_action/chastityplay/scissor_cage/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] works [user.p_their()] bare cunt against the hard plate of [target]'s belt in a slow, grinding roll, chasing friction the metal refuses to give..."), action_controller = action_controller)
	action_controller.outercourse_noise(target, TRUE)
	action_controller.do_thrust_animate(target)
	action_controller.perform_sex_action(user, 1.8, 0, TRUE)
	action_controller.perform_sex_action(target, 1.5, 1, TRUE)
	user.sexcon.handle_passive_ejaculation(target, subtle = action_controller.do_subtle_action)
	target.sexcon.handle_passive_ejaculation(user, subtle = action_controller.do_subtle_action)

/datum/sex_action/chastityplay/scissor_cage/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] rocks back and lifts away from [target]'s belt, flushed and unsatisfied."))

/datum/sex_action/chastityplay/scissor_cage/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE
