/datum/sex_action/chastityplay/ride_cage_pussy
	name = "Ride their cage"
	stamina_cost = 1.0
	category = SEX_CATEGORY_PENETRATE
	user_sex_part = SEX_PART_CUNT
	user_needs_functional = TRUE
	target_sex_part = SEX_PART_COCK
	target_needs_chastity = TRUE

/datum/sex_action/chastityplay/ride_cage_pussy/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] straddles [target] and settles [user.p_their()] weight down until [user.p_their()] pussy meets the bars of [target.p_their()] [get_chastity_device_name(target)]."))

/datum/sex_action/chastityplay/ride_cage_pussy/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] rolls [user.p_their()] hips along [target]'s [get_chastity_device_name(target)], grinding [user.p_their()] bare pussy against bars that have no give..."), action_controller = action_controller)
	action_controller.outercourse_noise(target, TRUE)
	action_controller.do_thrust_animate(target)

	if(HAS_TRAIT(user, TRAIT_DEATHBYSNUSNU))
		action_controller.try_pelvis_crush(target)

	action_controller.perform_sex_action(user, 2.1, 0, TRUE)
	action_controller.perform_sex_action(target, 1.3, 1, TRUE)
	user.sexcon.handle_passive_ejaculation(target, subtle = action_controller.do_subtle_action)
	target.sexcon.handle_passive_ejaculation(user, subtle = action_controller.do_subtle_action)

/datum/sex_action/chastityplay/ride_cage_pussy/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] lifts [user.p_their()] hips and slides off [target]'s [get_chastity_device_name(target)], the metal cold as [user.p_their()] warmth leaves it."))

/datum/sex_action/chastityplay/ride_cage_pussy/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE
