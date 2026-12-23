/datum/sex_action/force_rimming
	passive_user_parts = SEX_PART_ANUS
	name = "Force them to rim you"
	require_grab = TRUE
	stamina_cost = 1.0
	user_sex_part = SEX_PART_ANUS
	target_sex_part = SEX_PART_JAWS

/datum/sex_action/force_rimming/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] shoves [target]'s head against [user.p_their()] butt!"))

/datum/sex_action/force_rimming/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] forces [target] to rim [user.p_their()] butt."), action_controller = action_controller)
	action_controller.oralcourse_noise(target)
	target.sexcon.do_thrust_animate(user)

	if(HAS_TRAIT(user, TRAIT_DEATHBYSNUSNU) || (user.STASTR > 12))
		if(istype(user.rmb_intent, /datum/rmb_intent/strong))
			action_controller.try_jaw_crush(target)

	action_controller.perform_sex_action(user, 2, 4, TRUE)
	user.sexcon.handle_passive_ejaculation(subtle = action_controller.do_subtle_action)

	action_controller.perform_sex_action(target, 0, 2, FALSE)
	target.sexcon.handle_passive_ejaculation(subtle = action_controller.do_subtle_action)

/datum/sex_action/force_rimming/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] pulls [target]'s head away from [user.p_their()] butt."))

/datum/sex_action/force_rimming/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE
