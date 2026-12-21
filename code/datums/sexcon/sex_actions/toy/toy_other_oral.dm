/datum/sex_action/toy_other_oral
	name = "Use toy on their mouth"
	category = SEX_CATEGORY_PENETRATE
	target_sex_part = SEX_PART_JAWS
	var/pegging = FALSE
	var/oxy_damage = FALSE

/datum/sex_action/toy_other_oral/get_panel_item(mob/living/carbon/human/user, mob/living/carbon/human/target)
	return pegging ? get_dildo_on_belt(user) : get_dildo_in_either_hand(user)

/datum/sex_action/toy_other_oral/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!(. = ..()))
		return FALSE
	if(pegging)
		return get_dildo_on_belt(user)
	else
		return get_dildo_in_either_hand(user)

/datum/sex_action/toy_other_oral/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!(. = ..()))
		return FALSE
	if(pegging)
		return get_dildo_on_belt(user)
	else
		return get_dildo_in_either_hand(user)

/datum/sex_action/toy_other_oral/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	var/obj/item/dildo/dildo = !pegging ? get_dildo_in_either_hand(user) : get_dildo_on_belt(user)
	user.visible_message(span_warning("[user] forces [target]'s to gobble on \the [dildo]..."))

/datum/sex_action/toy_other_oral/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] forces [target] to suck on the dildo..."), action_controller = action_controller)
	action_controller.oralcourse_noise(target)

	var/obj/item/dildo/dildo = get_dildo_in_either_hand(user)
	if(dildo)
		dildo.do_silver_check(target)

/datum/sex_action/toy_other_oral/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	var/obj/item/dildo/dildo = pegging ? get_dildo_in_either_hand(user) : get_dildo_on_belt(user)
	user.visible_message(span_warning("[user] pulls \the [dildo] from [target]'s mouth."))

/datum/sex_action/toy_other_oral/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE

/datum/sex_action/toy_other_oral/pegging
	name = "Peg their mouth"
	pegging = TRUE

/datum/sex_action/toy_other_oral/pegging/throat
	name = "Peg their throat"
	oxy_damage = TRUE

/datum/sex_action/toy_other_oral/pegging/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	if(!oxy_damage)
		user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] pegs [target]'s mouth."), action_controller = action_controller)
	else
		user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] pegs [target]'s throat."), action_controller = action_controller)
		action_controller.intercourse_noise(target, TRUE)
	action_controller.oralcourse_noise(target)
	action_controller.do_thrust_animate(target)

	action_controller.perform_sex_action(target, 0, 7, FALSE)
	if(oxy_damage)
		action_controller.perform_deepthroat_oxyloss(target, 2.6)
	target.sexcon.handle_passive_ejaculation(subtle = action_controller.do_subtle_action)

	var/obj/item/dildo/dildo = get_dildo_on_belt(user)
	if(dildo)
		dildo.do_silver_check(target)
