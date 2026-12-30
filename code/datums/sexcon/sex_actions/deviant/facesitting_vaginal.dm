/datum/sex_action/facesitting_vaginal
	reserve_user = SEX_PART_CUNT
	reserve_target = SEX_PART_JAWS
	name = "Sit on their face with cunt"

/datum/sex_action/facesitting_vaginal/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(user == target)
		return FALSE
	if(!user.getorganslot(ORGAN_SLOT_VAGINA))
		return FALSE
	return TRUE

/datum/sex_action/facesitting_vaginal/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, list/feedback)
	if(user == target)
		return FALSE
	// Need to stand up
	if(user.resting)
		if(feedback)
			feedback["reason"] = "I need to stand up."
		return FALSE
	// Target can't stand up
	if(!target.resting)
		if(feedback)
			feedback["reason"] = "They need to lie down."
		return FALSE
	if(!check_location_accessible(user, user, BODY_ZONE_PRECISE_GROIN, TRUE, feedback))
		return FALSE
	if(!check_location_accessible(user, target, BODY_ZONE_PRECISE_MOUTH, FALSE, feedback))
		return FALSE
	return TRUE

/datum/sex_action/facesitting_vaginal/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] lowers [user.p_their()] ass onto [target]'s face!"))

/datum/sex_action/facesitting_vaginal/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	var/verbstring = pick(list("smushes", "forces", "presses", "grinds", "rams", "jams"))
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] [verbstring] [user.p_their()] cunt against [target] face."), action_controller = action_controller)
	
	target.sexcon.make_sucking_noise()
	action_controller.do_thrust_animate(target)

	// Fat pussy smash
	if(HAS_TRAIT(user, TRAIT_DEATHBYSNUSNU) || (user.STASTR > 12))
		if(istype(user.rmb_intent, /datum/rmb_intent/strong))
			action_controller.try_jaw_crush(target)

	// User pleasure
	action_controller.perform_sex_action(user, 1, 1, TRUE)
	user.sexcon.handle_passive_ejaculation(target, subtle = action_controller.do_subtle_action)

	// Target pleasure and oxyloss from strong intent and up
	action_controller.perform_deepthroat_oxyloss(target, 1)
	action_controller.perform_sex_action(target, 1, 3, FALSE)
	target.sexcon.handle_passive_ejaculation(target, subtle = action_controller.do_subtle_action)

/datum/sex_action/facesitting_vaginal/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] gets off [target]'s face."))

/datum/sex_action/facesitting_vaginal/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE

