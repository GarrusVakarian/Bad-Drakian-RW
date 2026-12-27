/datum/sex_action/footjob
	passive_target_parts = SEX_PART_COCK
	name = "Jerk them off with feet"
	check_same_tile = FALSE
	user_sex_part = SEX_PART_FEET
	target_sex_part = SEX_PART_COCK

/datum/sex_action/footjob/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(HAS_TRAIT(user, TRAIT_TINY) && !HAS_TRAIT(target, TRAIT_TINY))
		user.visible_message(span_warning("[user] plants their tiny feet against [target]'s cock..."))
	else
		user.visible_message(span_warning("[user] puts their feet on [target]'s cock..."))

/datum/sex_action/footjob/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	if(HAS_TRAIT(user, TRAIT_TINY) && !HAS_TRAIT(target, TRAIT_TINY))
		user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] rubs their feet along [target]'s cock..."), action_controller = action_controller)
	else
		user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] jerks [target]'s cock with their feet..."), action_controller = action_controller)
	action_controller.generic_sex_noise()

	action_controller.perform_sex_action(target, 2, 4, TRUE)

	target.sexcon.handle_passive_ejaculation(user, subtle = action_controller.do_subtle_action)

/datum/sex_action/footjob/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(HAS_TRAIT(user, TRAIT_TINY) && !HAS_TRAIT(target, TRAIT_TINY))
		user.visible_message(span_warning("[user] stops rubbing their feet along [target]'s cock."))
	else
		user.visible_message(span_warning("[user] pulls [user.p_their()] feet off [target]'s cock..."))

/datum/sex_action/footjob/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE
