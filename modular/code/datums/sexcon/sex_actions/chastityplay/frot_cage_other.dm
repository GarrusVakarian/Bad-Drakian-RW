/datum/sex_action/chastityplay/frot_cage_other
	name = "Let them frot on your cage"
	user_sex_part = SEX_PART_COCK
	user_needs_chastity = TRUE
	target_sex_part = SEX_PART_COCK
	target_needs_functional = TRUE

/datum/sex_action/chastityplay/frot_cage_other/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(HAS_TRAIT(user, TRAIT_CHASTITY_SPIKED))
		user.visible_message(span_warning("[user] takes [target.p_their()] cock and presses it to the outer face of [user.p_their()] spiked [get_chastity_device_name(user)], watching."))
		return
	user.visible_message(span_warning("[user] reaches for [target] and presses [target.p_their()] cock against the face of [user.p_their()] [get_chastity_device_name(user)]."))

/datum/sex_action/chastityplay/frot_cage_other/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	if(HAS_TRAIT(user, TRAIT_DEATHBYSNUSNU))
		action_controller.try_pelvis_crush(target)

	if(HAS_TRAIT(user, TRAIT_CHASTITY_SPIKED))
		user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] draws [target.p_their()] cock across the spiked outer surface of [user.p_their()] [get_chastity_device_name(user)], each drag leaving a new sting..."), action_controller = action_controller)
		action_controller.outercourse_noise(target, TRUE)

		action_controller.perform_sex_action(user, 0.8, 2.0, TRUE)
		action_controller.perform_sex_action(target, 0.8, 2.4, TRUE)
		action_controller.try_do_pain_scream(user, 2.0)
		action_controller.try_do_pain_scream(target, 2.4)
		user.sexcon.handle_passive_ejaculation(target, subtle = action_controller.do_subtle_action)
		target.sexcon.handle_passive_ejaculation(user, subtle = action_controller.do_subtle_action)
		return
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] works [target.p_their()] cock along the bars of [user.p_their()] [get_chastity_device_name(user)], each pass earning a faint rasp of metal..."), action_controller = action_controller)
	action_controller.outercourse_noise(target, TRUE)

	action_controller.perform_sex_action(user, 1.1, 1, TRUE)
	action_controller.perform_sex_action(target, 1.5, 0, TRUE)
	user.sexcon.handle_passive_ejaculation(target, subtle = action_controller.do_subtle_action)
	target.sexcon.handle_passive_ejaculation(user, subtle = action_controller.do_subtle_action)

/datum/sex_action/chastityplay/frot_cage_other/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] releases [target] and lets [target.p_their()] cock slip away from [user.p_their()] [get_chastity_device_name(user)]."))

/datum/sex_action/chastityplay/frot_cage_other/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check(target))
		return TRUE
	return FALSE
