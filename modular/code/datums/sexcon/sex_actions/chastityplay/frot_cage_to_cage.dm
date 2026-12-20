/datum/sex_action/chastityplay/frot_cage_to_cage
	name = "Grind cage to cage"
	user_sex_part = SEX_PART_COCK
	user_needs_chastity = TRUE
	target_sex_part = SEX_PART_COCK
	target_needs_chastity = TRUE

/datum/sex_action/chastityplay/frot_cage_to_cage/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	var/user_device = get_chastity_device_name(user)
	var/target_device = get_chastity_device_name(target)
	if(HAS_TRAIT(user, TRAIT_CHASTITY_SPIKED) || HAS_TRAIT(target, TRAIT_CHASTITY_SPIKED))
		user.visible_message(span_warning("[user] brings [user.p_their()] [user_device] against [target]'s [target_device], metal catching on spikes with the first contact."))
		return
	user.visible_message(span_warning("[user] closes the distance until [user.p_their()] [user_device] knocks against [target]'s [target_device]."))

/datum/sex_action/chastityplay/frot_cage_to_cage/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	var/user_device = get_chastity_device_name(user)
	var/target_device = get_chastity_device_name(target)
	if(HAS_TRAIT(user, TRAIT_DEATHBYSNUSNU))
		action_controller.try_pelvis_crush(target)

	// Chastity device sound is handled internally by perform_sex_action via chastitycourse_noise — no outercourse noise here, it's purely metal-on-metal.
	if(HAS_TRAIT(user, TRAIT_CHASTITY_SPIKED) || HAS_TRAIT(target, TRAIT_CHASTITY_SPIKED))
		user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] works [user_device] against [target]'s [target_device], spikes dragging and snagging across both sides with every pass."), action_controller = action_controller)
		action_controller.perform_sex_action(user, 0.6, 2.2, TRUE)
		action_controller.perform_sex_action(target, 0.6, 2.2, TRUE)
		action_controller.try_do_pain_scream(user, 2.2)
		action_controller.try_do_pain_scream(target, 2.2)
		user.sexcon.handle_passive_ejaculation(target, subtle = action_controller.do_subtle_action)
		target.sexcon.handle_passive_ejaculation(user, subtle = action_controller.do_subtle_action)
		return
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] grinds [user_device] against [target]'s [target_device], the steel on steel loud and graceless..."), action_controller = action_controller)
	action_controller.perform_sex_action(user, 1, 1, TRUE)
	action_controller.perform_sex_action(target, 1, 1, TRUE)
	user.sexcon.handle_passive_ejaculation(target, subtle = action_controller.do_subtle_action)
	target.sexcon.handle_passive_ejaculation(user, subtle = action_controller.do_subtle_action)

/datum/sex_action/chastityplay/frot_cage_to_cage/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] steps back and the two devices separate with a last scrape of metal."))

/datum/sex_action/chastityplay/frot_cage_to_cage/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check(target))
		return TRUE
	return FALSE
