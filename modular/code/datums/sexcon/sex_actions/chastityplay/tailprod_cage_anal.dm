/datum/sex_action/chastityplay/tailprod_cage_anal
	passive_target_parts = SEX_PART_ANUS
	name = "Tailprod their anal shield"
	category = SEX_CATEGORY_HANDS
	user_sex_part = SEX_PART_TAIL
	target_sex_part = SEX_PART_ANUS
	target_needs_chastity = TRUE

/datum/sex_action/chastityplay/tailprod_cage_anal/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] works [user.p_their()] tail tip under the lower edge of [target]'s rear shield, finding the gap between plate and skin."))

/datum/sex_action/chastityplay/tailprod_cage_anal/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] works [user.p_their()] tail beneath [target]'s rear shield, the tip pressing and curling against whatever the metal hasn't sealed away..."), action_controller = action_controller)
	action_controller.perform_sex_action(target, 1.1, 3, TRUE)
	target.sexcon.handle_passive_ejaculation(user, subtle = action_controller.do_subtle_action)

/datum/sex_action/chastityplay/tailprod_cage_anal/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] withdraws [user.p_their()] tail from beneath [target]'s rear shield."))

/datum/sex_action/chastityplay/tailprod_cage_anal/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check(target))
		return TRUE
	return FALSE
