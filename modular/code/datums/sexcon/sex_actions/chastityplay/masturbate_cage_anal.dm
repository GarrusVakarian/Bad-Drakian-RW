/datum/sex_action/chastityplay/masturbate_cage_anal
	reserve_user = PANEL_HAND
	name = "Rub your anal shield"
	category = SEX_CATEGORY_HANDS
	user_sex_part = SEX_PART_ANUS
	user_needs_chastity = TRUE
	solo = TRUE

/datum/sex_action/chastityplay/masturbate_cage_anal/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] reaches back to press [user.p_their()] fingers against [user.p_their()] belt's rear shield."))

/datum/sex_action/chastityplay/masturbate_cage_anal/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] works [user.p_their()] fingers against the rear plate of [user.p_their()] belt, pressing where the shield rides closest to skin..."), action_controller = action_controller)
	action_controller.perform_sex_action(user, 1.2, 1, TRUE)
	user.sexcon.handle_passive_ejaculation(subtle = action_controller.do_subtle_action)

/datum/sex_action/chastityplay/masturbate_cage_anal/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] withdraws [user.p_their()] hand from [user.p_their()] belt's rear shield."))

/datum/sex_action/chastityplay/masturbate_cage_anal/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE
