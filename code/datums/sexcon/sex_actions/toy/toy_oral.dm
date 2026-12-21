/datum/sex_action/toy_oral
	name = "Swallow toy"
	category = SEX_CATEGORY_PENETRATE
	user_sex_part = SEX_PART_JAWS
	solo = TRUE

/datum/sex_action/toy_oral/get_panel_item(mob/living/carbon/human/user, mob/living/carbon/human/target)
	return get_dildo_in_either_hand(user)

/datum/sex_action/toy_oral/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!(. = ..()))
		return FALSE
	if(!get_dildo_in_either_hand(user))
		return FALSE
	return TRUE

/datum/sex_action/toy_oral/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!(. = ..()))
		return FALSE
	if(!get_dildo_in_either_hand(user))
		return FALSE
	return TRUE

/datum/sex_action/toy_oral/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	var/obj/item/dildo/dildo = get_dildo_in_either_hand(user)
	user.visible_message(span_warning("[user] starts swallowing on \the [dildo]..."))

/datum/sex_action/toy_oral/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	var/obj/item/dildo/dildo = get_dildo_in_either_hand(user)
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] blows \the [dildo]..."), action_controller = action_controller)
	action_controller.oralcourse_noise(user)

	if(dildo)
		dildo.do_silver_check(user)

/datum/sex_action/toy_oral/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	var/obj/item/dildo/dildo = get_dildo_in_either_hand(user)
	user.visible_message(span_warning("[user] stops blowing \the [dildo]."))

/datum/sex_action/toy_oral/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE
