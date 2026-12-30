/datum/sex_action/footsmother
	reserve_user = SEX_PART_FEET
	reserve_target = SEX_PART_JAWS
	name = "Smother them with feet"
	check_same_tile = FALSE

/datum/sex_action/footsmother/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(user == target)
		return FALSE
	if(!check_location_accessible(target, target, BODY_ZONE_PRECISE_MOUTH))
		return FALSE
	if(user.resting)
		return FALSE
	return TRUE

/datum/sex_action/footsmother/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, list/feedback)
	if(user == target)
		return FALSE
	if(!check_location_accessible(target, target, BODY_ZONE_PRECISE_MOUTH, FALSE, feedback))
		return FALSE

	// Need bare feet ofc
	if(!check_location_accessible(user, user, BODY_ZONE_PRECISE_L_FOOT, FALSE, feedback))
		return FALSE
	if(!check_location_accessible(user, user, BODY_ZONE_PRECISE_R_FOOT, FALSE, feedback))
		return FALSE

	// Need to stand up
	if(user.resting)
		if(feedback)
			feedback["reason"] = "I need to stand up."
		return FALSE

	// Target can't stand up
	if(!target.resting)
		if(feedback)
			feedback["reason"] = "They need to lie down."
		return FALSE
	return TRUE

/datum/sex_action/footsmother/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] puts [user.p_their()] feet on [target]'s face..."))

/datum/sex_action/footsmother/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	var/verbstring = pick(list("smushes", "forces", "presses", "grinds", "rams", "jams"))

	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] [verbstring] [target]'s face with [user.p_their()] feet..."), action_controller = action_controller)
	action_controller.outercourse_noise()
	
	// Target pleasure and oxyloss from strong intent and up
	action_controller.perform_deepthroat_oxyloss(target, 0.5)
	action_controller.perform_sex_action(target, 1, 0, TRUE)
	user.sexcon.handle_passive_ejaculation(target, subtle = action_controller.do_subtle_action)


/datum/sex_action/footsmother/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] pulls [user.p_their()] feet off [target]'s face..."))

/datum/sex_action/footsmother/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE
