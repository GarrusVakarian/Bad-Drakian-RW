/datum/sex_action/force_cunnilingus
	passive_user_parts = SEX_PART_CUNT
	name = "Force them to suck"
	require_grab = TRUE
	stamina_cost = 1.0
	user_sex_part = SEX_PART_CUNT
	target_sex_part = SEX_PART_JAWS

/datum/sex_action/force_cunnilingus/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] forces [target]'s head against [user.p_their()] cunt!"))

/datum/sex_action/force_cunnilingus/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] forces [target] to suck [user.p_their()] cunt."), action_controller = action_controller)
	action_controller.oralcourse_noise(target)
	target.sexcon.do_thrust_animate(user)

	if(HAS_TRAIT(user, TRAIT_DEATHBYSNUSNU) || (user.STASTR > 12))
		if(istype(user.rmb_intent, /datum/rmb_intent/strong))
			action_controller.try_jaw_crush(target)

	action_controller.perform_sex_action(user, 2, 4, TRUE)
	user.sexcon.handle_passive_ejaculation(splashed_user = target, subtle = action_controller.do_subtle_action)

	action_controller.perform_sex_action(target, 0, 2, FALSE)
	target.sexcon.handle_passive_ejaculation(subtle = action_controller.do_subtle_action)

/datum/sex_action/force_cunnilingus/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] pulls [target]'s head away."))

/datum/sex_action/force_cunnilingus/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE
