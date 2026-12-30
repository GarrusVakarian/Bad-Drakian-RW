/datum/sex_action/masturbate_container
	reserve_user = PANEL_HAND
	handles_user_climax = TRUE
	climax_arousal_threshold = PASSIVE_EJAC_THRESHOLD
	name = "Masturbate cock into container"
	category = SEX_CATEGORY_HANDS
	user_sex_part = SEX_PART_COCK
	solo = TRUE

/datum/sex_action/masturbate_container/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, list/feedback)
	if(!(. = ..()))
		return FALSE
	var/holding = user.get_active_held_item()
	if(istype(holding, /obj/item/reagent_containers/glass) != TRUE)
		if(feedback)
			feedback["reason"] = "I need a cup, bottle or similar container in my active hand."
		return FALSE
	return TRUE

/datum/sex_action/masturbate_container/cunt
	name = "Masturbate cunt into container"
	user_sex_part = SEX_PART_CUNT

/datum/sex_action/masturbate_container/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] starts masturbating over [user.get_active_held_item()]..."))

/datum/sex_action/masturbate_container/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	var/container_name = user.get_active_held_item()
	if(!container_name)
		container_name = "container"
	var/chosen_verb = pick(list("pleasures themself over \the [container_name]", "sensually massages themself over \the [container_name]", "masturbates over \the [container_name]"))

	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] [chosen_verb]."), action_controller = action_controller)

	action_controller.generic_sex_noise()

	action_controller.perform_sex_action(user, 2, 0, TRUE, apply_sensitivity = FALSE)

	user.sexcon.handle_container_ejaculation()

/datum/sex_action/masturbate_container/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] stops masturbating into the container."))

/datum/sex_action/masturbate_container/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE
