/datum/sex_action/chastityplay/masturbate_cage_anal_other
	passive_target_parts = SEX_PART_ANUS
	reserve_user = PANEL_HAND
	name = "Tease their anal shield"
	category = SEX_CATEGORY_HANDS
	target_sex_part = SEX_PART_ANUS
	target_needs_chastity = TRUE

/datum/sex_action/chastityplay/masturbate_cage_anal_other/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] slides [user.p_their()] hand behind [target] to find the edge of [target.p_their()] belt's rear shield."))

/datum/sex_action/chastityplay/masturbate_cage_anal_other/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] works [user.p_their()] fingers along the seam of [target]'s rear shield, pressing inward where the plate meets skin..."), action_controller = action_controller)
	action_controller.perform_sex_action(target, 1.5, 1, TRUE)
	target.sexcon.handle_passive_ejaculation(user, subtle = action_controller.do_subtle_action)

/datum/sex_action/chastityplay/masturbate_cage_anal_other/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] draws [user.p_their()] hand back from [target]'s rear shield."))

/datum/sex_action/chastityplay/masturbate_cage_anal_other/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check(target))
		return TRUE
	return FALSE
