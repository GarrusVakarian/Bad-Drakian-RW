/datum/sex_action/chastityplay/frot_cage
	name = "Frot with their chastity device"
	user_sex_part =	SEX_PART_COCK
	user_needs_functional = TRUE
	target_sex_part = SEX_PART_COCK
	target_needs_chastity = TRUE

/datum/sex_action/chastityplay/frot_cage/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(HAS_TRAIT(target, TRAIT_CHASTITY_SPIKED))
		user.visible_message(span_warning("[user] eases [user.p_their()] cock against the outer face of [target]'s spiked [get_chastity_device_name(target)], finding the edges carefully."))
		return
	user.visible_message(span_warning("[user] presses [user.p_their()] cock flush against the face of [target]'s [get_chastity_device_name(target)]."))

/datum/sex_action/chastityplay/frot_cage/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	if(HAS_TRAIT(user, TRAIT_DEATHBYSNUSNU))
		action_controller.try_pelvis_crush(target)

	if(HAS_TRAIT(target, TRAIT_CHASTITY_SPIKED))
		play_chastity_impact_sound(target, 'sound/combat/hits/bladed/genstab (1).ogg', 40, 45)
		user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] drags [user.p_their()] cock across [target]'s spiked [get_chastity_device_name(target)] — each stroke on the outside forces the inward spikes across [target.p_their()] skin..."), action_controller = action_controller)
		action_controller.outercourse_noise(target, TRUE)
		action_controller.perform_sex_action(user, 0.8, 0.4, TRUE)
		action_controller.perform_sex_action(target, 0.8, 3.2, TRUE)
		action_controller.try_do_pain_scream(target, 3.2)
		user.sexcon.handle_passive_ejaculation(target, subtle = action_controller.do_subtle_action)
		target.sexcon.handle_passive_ejaculation(user, subtle = action_controller.do_subtle_action)

		if(target.sexcon.check_active_ejaculation())
			target.sexcon.ejaculate(subtle = action_controller.do_subtle_action)
		return
	play_chastity_impact_sound(target, list('sound/combat/hits/onmetal/grille (1).ogg', 'sound/combat/hits/onmetal/grille (2).ogg'), 35, 35)
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] slides [user.p_their()] cock along the length of [target]'s [get_chastity_device_name(target)], hips rolling into every pass..."), action_controller = action_controller)
	action_controller.outercourse_noise(target, TRUE)
	action_controller.perform_sex_action(user, 1.2, 0, TRUE)
	action_controller.perform_sex_action(target, 1.4, 1, TRUE)
	user.sexcon.handle_passive_ejaculation(target, subtle = action_controller.do_subtle_action)
	target.sexcon.handle_passive_ejaculation(user, subtle = action_controller.do_subtle_action)

	if(target.sexcon.check_active_ejaculation())
		target.sexcon.ejaculate(subtle = action_controller.do_subtle_action)

/datum/sex_action/chastityplay/frot_cage/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] rolls [user.p_their()] hips back and breaks contact with [target]'s [get_chastity_device_name(target)]."))

/datum/sex_action/chastityplay/frot_cage/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check(target))
		return TRUE
	return FALSE
	
