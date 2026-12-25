/datum/sex_action/chastityplay/rimming_shield
	passive_target_parts = SEX_PART_ANUS
	name = "Rim them behind their chastity shield"
	user_sex_part = SEX_PART_JAWS
	target_sex_part = SEX_PART_ANUS
	target_needs_chastity = TRUE

/datum/sex_action/chastityplay/rimming_shield/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] ducks low and presses [user.p_their()] face to the lower edge of [target]'s anal shield, searching for an angle."))

/datum/sex_action/chastityplay/rimming_shield/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] drives [user.p_their()] tongue beneath [target]'s anal shield, working it into whatever gap the metal allows..."), action_controller = action_controller)
	action_controller.oralcourse_noise(target)
	action_controller.do_thrust_animate(target)

	action_controller.perform_sex_action(target, 2, 0, TRUE)
	if(target.sexcon.check_active_ejaculation())
		target.sexcon.ejaculate(subtle = action_controller.do_subtle_action)

/datum/sex_action/chastityplay/rimming_shield/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] pulls back from [target]'s shield, jaw aching, and straightens up."))

/datum/sex_action/chastityplay/rimming_shield/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check(target))
		return TRUE	
	return FALSE
