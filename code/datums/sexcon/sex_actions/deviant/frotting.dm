/datum/sex_action/frotting
	name = "Frot them"
	user_sex_part = SEX_PART_COCK
	target_sex_part = SEX_PART_COCK

/datum/sex_action/frotting/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] shoves [user.p_their()] cock against [target]'s own!"))

/datum/sex_action/frotting/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] frots cocks together with [target]."), action_controller = action_controller)
	action_controller.outercourse_noise(target, TRUE)

	action_controller.perform_sex_action(user, 1, 4, TRUE)
	user.sexcon.handle_passive_ejaculation(target, subtle = action_controller.do_subtle_action)

	action_controller.perform_sex_action(target, 1, 4, TRUE)
	target.sexcon.handle_passive_ejaculation(user, subtle = action_controller.do_subtle_action)

/datum/sex_action/frotting/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] lets go of both their cocks."))
