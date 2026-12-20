/datum/sex_action/toy_vagina
	name = "Pleasure cunt with toy"
	user_sex_part = SEX_PART_CUNT
	category = SEX_CATEGORY_PENETRATE
	solo = TRUE

/datum/sex_action/toy_vagina/get_panel_item(mob/living/carbon/human/user, mob/living/carbon/human/target)
	return get_dildo_in_either_hand(user)

/datum/sex_action/toy_vagina/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!(. = ..()))
		return FALSE
	if(!get_dildo_in_either_hand(user))
		return FALSE
	return TRUE

/datum/sex_action/toy_vagina/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!(. = ..()))
		return FALSE
	if(!get_dildo_in_either_hand(user))
		return FALSE
	return TRUE

/datum/sex_action/toy_vagina/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	var/obj/item/dildo/dildo = get_dildo_in_either_hand(user)
	user.visible_message(span_warning("[user] shoves \the [dildo] in [user.p_their()] cunt..."))

/datum/sex_action/toy_vagina/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	var/obj/item/dildo/dildo = get_dildo_in_either_hand(user)
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] pleasures [user.p_their()] cunt \the [dildo]."), action_controller = action_controller)
	action_controller.outercourse_noise(user, TRUE)

	action_controller.perform_sex_action(user, 2, 4, TRUE, apply_sensitivity = FALSE)

	user.sexcon.handle_passive_ejaculation(subtle = action_controller.do_subtle_action)

	if(dildo)
		dildo.do_silver_check(user)

/datum/sex_action/toy_vagina/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	var/obj/item/dildo/dildo = get_dildo_in_either_hand(user)
	user.visible_message(span_warning("[user] pulls out \the [dildo] from [user.p_their()] cunt."))

/datum/sex_action/toy_vagina/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE
