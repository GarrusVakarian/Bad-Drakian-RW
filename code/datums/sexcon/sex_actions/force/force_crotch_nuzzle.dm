/datum/sex_action/force_crotch_nuzzle
	passive_user_parts = SEX_PART_COCK | SEX_PART_CUNT
	name = "Force them to nuzzle"
	require_grab = TRUE
	stamina_cost = 1.0
	user_sex_part = SEX_PART_COCK|SEX_PART_CUNT
	user_needs_functional = FALSE
	target_sex_part = SEX_PART_JAWS

/datum/sex_action/force_crotch_nuzzle/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] forces [target]'s head against [user.p_their()] crotch!"))

/datum/sex_action/force_crotch_nuzzle/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] forces [target] to nuzzle [user.p_their()] crotch."), action_controller = action_controller)
	target.sexcon.make_sucking_noise()

	action_controller.perform_sex_action(user, 0.5, 0, TRUE)
	user.sexcon.handle_passive_ejaculation(target, subtle = action_controller.do_subtle_action)

/datum/sex_action/force_crotch_nuzzle/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] pulls [target]'s head away from [user.p_their()] crotch."))

/datum/sex_action/force_crotch_nuzzle/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE
