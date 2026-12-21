/datum/sex_action/toy_anal
	name = "Pleasure butt with toy"
	category = SEX_CATEGORY_PENETRATE
	user_sex_part = SEX_PART_ANUS
	solo = TRUE

/datum/sex_action/toy_anal/get_panel_item(mob/living/carbon/human/user, mob/living/carbon/human/target)
	return get_dildo_in_either_hand(user)

/datum/sex_action/toy_anal/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!(. = ..()))
		return FALSE
	if(!get_dildo_in_either_hand(user))
		return FALSE
	return TRUE

/datum/sex_action/toy_anal/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!(. = ..()))
		return FALSE
	if(!get_dildo_in_either_hand(user))
		return FALSE
	return TRUE

/datum/sex_action/toy_anal/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	var/obj/item/dildo/dildo = get_dildo_in_either_hand(user)
	user.visible_message(span_warning("[user] starts shoves [dildo] in [user.p_their()] butt..."))

/datum/sex_action/toy_anal/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	var/obj/item/dildo/dildo = get_dildo_in_either_hand(user)
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] pleasures [user.p_their()] butt with \the [dildo]."), action_controller = action_controller)
	action_controller.outercourse_noise(user)

	action_controller.perform_sex_action(user, 2, 6, TRUE, apply_sensitivity = FALSE)
	user.sexcon.handle_passive_ejaculation(subtle = action_controller.do_subtle_action)

	if(dildo)
		dildo.do_silver_check(user)

/datum/sex_action/toy_anal/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	var/obj/item/dildo/dildo = get_dildo_in_either_hand(user)
	user.visible_message(span_warning("[user] pulls \the [dildo] from [user.p_their()] butt."))

/datum/sex_action/toy_anal/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE
