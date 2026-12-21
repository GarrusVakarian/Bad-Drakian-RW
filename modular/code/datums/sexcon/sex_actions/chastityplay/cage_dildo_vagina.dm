/datum/sex_action/chastityplay/cage_dildo_vagina
	reserve_user = PANEL_HAND
	name = "Work their inverted dildo"
	category = SEX_CATEGORY_HANDS
	target_sex_part = SEX_PART_CUNT
	target_needs_chastity = TRUE

/datum/sex_action/chastityplay/cage_dildo_vagina/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(HAS_TRAIT(target, TRAIT_CHASTITY_SPIKED))
		user.visible_message(span_warning("[user] grips the outer housing of [target]'s spiked belt with both hands, steadying it before beginning to work it."))
		return
	user.visible_message(span_warning("[user] takes hold of [target]'s belt with both hands and begins rocking it in a slow, deliberate motion."))

/datum/sex_action/chastityplay/cage_dildo_vagina/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	if(HAS_TRAIT(user, TRAIT_DEATHBYSNUSNU))
		action_controller.try_pelvis_crush(target)

	if(HAS_TRAIT(target, TRAIT_CHASTITY_SPIKED))
		user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] drives [target]'s spiked belt in a grinding roll, every shift of the housing dragging the inverted spikes through soft flesh..."), action_controller = action_controller)
		action_controller.outercourse_noise(target, TRUE)
		action_controller.perform_sex_action(target, 1.3, 4.8, TRUE)
		action_controller.try_do_pain_scream(target, 4.8)
		target.sexcon.handle_passive_ejaculation(user, subtle = action_controller.do_subtle_action)
		return
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] rocks [target]'s belt in a rhythmic grind, working the internal dildo deeper with each push..."), action_controller = action_controller)
	action_controller.outercourse_noise(target, TRUE)
	action_controller.perform_sex_action(target, 2.3, 1.5, TRUE)
	target.sexcon.handle_passive_ejaculation(user, subtle = action_controller.do_subtle_action)

/datum/sex_action/chastityplay/cage_dildo_vagina/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] steadies [target]'s belt and releases it, hands withdrawing."))

/datum/sex_action/chastityplay/cage_dildo_vagina/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check(target))
		return TRUE
	return FALSE
