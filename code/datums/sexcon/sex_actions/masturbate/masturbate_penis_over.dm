/datum/sex_action/masturbate_penis_over
	reserve_user = PANEL_HAND
	handles_user_climax = TRUE
	name = "Jerk over them"
	check_same_tile = FALSE
	category = SEX_CATEGORY_HANDS
	user_sex_part = SEX_PART_COCK

/datum/sex_action/masturbate_penis_over/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, list/feedback)
	if(!(. = ..()))
		return FALSE
	if(!user.Adjacent(target))
		if(feedback)
			feedback["reason"] = "I need to be closer."
		return FALSE
	if(!user.sexcon.Adjacent_Or_Closet(target))
		if(feedback)
			feedback["reason"] = "I need to be closer."
		return FALSE
	return TRUE

/datum/sex_action/masturbate_penis_over/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] starts jerking over [target]..."))

/datum/sex_action/masturbate_penis_over/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	var/chosen_verb = pick(list("jerks [user.p_their()] cock", "strokes [user.p_their()] cock", "masturbates", "jerks off"))
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] [chosen_verb] over [target]"), action_controller = action_controller)
	action_controller.generic_sex_noise()

	action_controller.perform_sex_action(user, 2, 4, TRUE)

	if(user.sexcon.check_active_ejaculation())
		var/cum_on_face = check_zone(user.zone_selected) == BODY_ZONE_HEAD
		if(cum_on_face)
			user.visible_message(span_love("[user] cums over [target]'s face!"))
		else
			user.visible_message(span_love("[user] cums over [target]'s body!"))
		user.sexcon.cum_onto(target, cum_on_face = cum_on_face, subtle = action_controller.do_subtle_action)

/datum/sex_action/masturbate_penis_over/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] stops jerking off."))

/datum/sex_action/masturbate_penis_over/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE
