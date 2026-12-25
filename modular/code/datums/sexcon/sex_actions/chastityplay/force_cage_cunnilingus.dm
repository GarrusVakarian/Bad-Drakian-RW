/datum/sex_action/chastityplay/force_cage_cunnilingus
	passive_user_parts = SEX_PART_CUNT
	name = "Force them to lick your belt"
	require_grab = TRUE
	stamina_cost = 1.0
	category = SEX_CATEGORY_PENETRATE
	target_sex_part = SEX_PART_JAWS
	user_sex_part = SEX_PART_CUNT
	user_needs_chastity = TRUE

/datum/sex_action/chastityplay/force_cage_cunnilingus/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] seizes [target] and drags [target.p_their()] face firmly against [user.p_their()] chastity belt!"))

/datum/sex_action/chastityplay/force_cage_cunnilingus/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] grinds [target]'s mouth against the front of [user.p_their()] belt, using [target.p_their()] tongue as [user.p_their()] own..."), action_controller = action_controller)
	action_controller.oralcourse_noise(target)
	action_controller.perform_sex_action(user, 1.8, 0, TRUE)
	action_controller.perform_sex_action(target, 0, 2, FALSE)
	user.sexcon.handle_passive_ejaculation(target, subtle = action_controller.do_subtle_action)
	target.sexcon.handle_passive_ejaculation(subtle = action_controller.do_subtle_action)

/datum/sex_action/chastityplay/force_cage_cunnilingus/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] releases [target] with a firm shove backward, [target.p_their()] face marked with the imprint of the belt's front panel."))

/datum/sex_action/chastityplay/force_cage_cunnilingus/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE
