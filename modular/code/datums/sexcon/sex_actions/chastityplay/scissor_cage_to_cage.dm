/datum/sex_action/chastityplay/scissor_cage_to_cage
	name = "Scissor belt to belt"
	user_sex_part = SEX_PART_CUNT
	user_needs_chastity = TRUE
	target_sex_part = SEX_PART_CUNT
	target_needs_chastity = TRUE

/datum/sex_action/chastityplay/scissor_cage_to_cage/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] maneuvers close until [user.p_their()] belt meets [target]'s belt \u2014 the contact announcing itself with a dull clunk of steel."))

/datum/sex_action/chastityplay/scissor_cage_to_cage/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] works [user.p_their()] hips against [target]'s in a grinding scissor, metal dragging over metal with an ugly rasp..."), action_controller = action_controller)
	// Chastity device sound is handled internally by perform_sex_action via chastitycourse_noise — no outercourse noise here, it's purely metal-on-metal.
	action_controller.perform_sex_action(user, 1.3, 1, TRUE)
	action_controller.perform_sex_action(target, 1.3, 1, TRUE)
	user.sexcon.handle_passive_ejaculation(target, subtle = action_controller.do_subtle_action)
	target.sexcon.handle_passive_ejaculation(user, subtle = action_controller.do_subtle_action)

/datum/sex_action/chastityplay/scissor_cage_to_cage/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] untangles [user.p_their()] legs from [target]'s and the two belts scrape apart."))

/datum/sex_action/chastityplay/scissor_cage_to_cage/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check(target))
		return TRUE
	return FALSE
