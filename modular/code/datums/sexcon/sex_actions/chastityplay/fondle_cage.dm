/datum/sex_action/chastityplay/fondle_cage
	passive_target_parts = SEX_PART_GROIN
	reserve_user = PANEL_HAND
	name = "Fondle their chastity device"
	user_sex_part = SEX_PART_NULL
	target_sex_part = SEX_PART_GROIN
	target_needs_chastity = TRUE
	category = SEX_CATEGORY_HANDS

/datum/sex_action/chastityplay/fondle_cage/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(HAS_TRAIT(target, TRAIT_CHASTITY_SPIKED))
		user.visible_message(span_warning("[user] traces [user.p_their()] fingers over the inward spikes in [target]'s [get_chastity_device_name(target)]..."))
		return
	user.visible_message(span_warning("[user] wraps [user.p_their()] fingers around [target]'s [get_chastity_device_name(target)], feeling the weight of it."))

/datum/sex_action/chastityplay/fondle_cage/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	if(HAS_TRAIT(target, TRAIT_CHASTITY_SPIKED))
		user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] rubs and presses on [target]'s spiked chastity, making each twitch drive spikes inward..."), action_controller = action_controller)
		action_controller.perform_sex_action(target, 0.2, 3.6, TRUE)
		action_controller.try_do_pain_scream(target, 3.6)
		if(target.sexcon.check_active_ejaculation())
			target.sexcon.ejaculate(subtle = action_controller.do_subtle_action)
		return
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] squeezes and rolls [target]'s [get_chastity_device_name(target)] in [user.p_their()] palms, working the metal deliberately..."), action_controller = action_controller)
	// Chastity device sound is handled internally by perform_sex_action via chastitycourse_noise.
	action_controller.perform_sex_action(target, 0.5, 0, TRUE)
	if(target.sexcon.check_active_ejaculation())
		target.sexcon.ejaculate(subtle = action_controller.do_subtle_action)

/datum/sex_action/chastityplay/fondle_cage/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] releases [target]'s [get_chastity_device_name(target)] and pulls [user.p_their()] hands away."))

/datum/sex_action/chastityplay/fondle_cage/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check(target))
		return TRUE
	return FALSE
