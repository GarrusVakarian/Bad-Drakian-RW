/datum/sex_action/chastityplay/cage_grind_pussy_other
	passive_target_parts = SEX_PART_CUNT
	name = "Grind your cage on their pussy"
	user_sex_part = SEX_PART_COCK
	user_needs_chastity = TRUE
	target_sex_part = SEX_PART_CUNT
	target_needs_functional = TRUE

/datum/sex_action/chastityplay/cage_grind_pussy_other/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] rolls [user.p_their()] hips forward until [user.p_their()] [get_chastity_device_name(user)] settles against [target]'s bare pussy."))

/datum/sex_action/chastityplay/cage_grind_pussy_other/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] rolls [user.p_their()] cage against [target]'s pussy in a slow, deliberate grind \u2014 bars pressing warm and unyielding..."), action_controller = action_controller)
	action_controller.outercourse_noise(target, TRUE)
	action_controller.do_thrust_animate(target)

	action_controller.perform_sex_action(user, 1.2, 0, TRUE)
	action_controller.perform_sex_action(target, 1.7, 1, TRUE)
	user.sexcon.handle_passive_ejaculation(subtle = action_controller.do_subtle_action)
	target.sexcon.handle_passive_ejaculation(user, subtle = action_controller.do_subtle_action)

/datum/sex_action/chastityplay/cage_grind_pussy_other/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] eases back, the metal of [user.p_their()] [get_chastity_device_name(user)] pulling away from [target] with a last rasp of contact."))

/datum/sex_action/chastityplay/cage_grind_pussy_other/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE
