/datum/sex_action/chastityplay/cage_cunnilingus
	passive_target_parts = SEX_PART_CUNT
	name = "Lick through their belt"
	user_sex_part = SEX_PART_JAWS
	target_sex_part = SEX_PART_CUNT
	target_needs_chastity = TRUE
	category = SEX_CATEGORY_PENETRATE

/datum/sex_action/chastityplay/cage_cunnilingus/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] drops to [user.p_their()] knees and brings [user.p_their()] mouth level with [target]'s chastity belt."))

/datum/sex_action/chastityplay/cage_cunnilingus/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] works [user.p_their()] tongue through the front slits of [target]'s belt, finding what little skin it can reach..."), action_controller = action_controller)
	action_controller.oralcourse_noise(target)

	action_controller.perform_sex_action(target, 1.8, 0, TRUE)
	target.sexcon.handle_passive_ejaculation(user, subtle = action_controller.do_subtle_action)

/datum/sex_action/chastityplay/cage_cunnilingus/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] pulls back from [target]'s belt, lips wet, expression unreadable."))

/datum/sex_action/chastityplay/cage_cunnilingus/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check(target))
		return TRUE
	return FALSE
