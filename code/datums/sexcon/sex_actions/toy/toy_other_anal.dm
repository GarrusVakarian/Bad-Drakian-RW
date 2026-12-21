/datum/sex_action/toy_other_anal
	name = "Use toy on their butt"
	category = SEX_CATEGORY_PENETRATE
	target_sex_part = SEX_PART_ANUS
	var/pegging = FALSE

/datum/sex_action/toy_other_anal/get_panel_item(mob/living/carbon/human/user, mob/living/carbon/human/target)
	return pegging ? get_dildo_on_belt(user) : get_dildo_in_either_hand(user)

/datum/sex_action/toy_other_anal/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!(. = ..()))
		return FALSE
	if(pegging)
		return get_dildo_on_belt(user)
	else
		return get_dildo_in_either_hand(user)

/datum/sex_action/toy_other_anal/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!(. = ..()))
		return FALSE
	if(pegging)
		return get_dildo_on_belt(user)
	else
		return get_dildo_in_either_hand(user)

/datum/sex_action/toy_other_anal/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	var/obj/item/dildo/dildo = !pegging ? get_dildo_in_either_hand(user) : get_dildo_on_belt(user)
	if(can_apply_tiny_injury(user, target))
		user.visible_message(span_warning("[user] forces \the [dildo] in [target]'s tiny butt!"), ignored_mobs = get_extreme_content_excluded_mobs(user))
		apply_tiny_start_injury(user, target, action_controller)
	else
		user.visible_message(span_warning("[user] shoves \the [dildo] in [target]'s butt..."))

/datum/sex_action/toy_other_anal/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	if(HAS_TRAIT(target, TRAIT_TINY) && !HAS_TRAIT(user, TRAIT_TINY))
		user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] stuffs [target]'s tiny butt..."), action_controller = action_controller)
	else
		user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] pleasures [target]'s butt..."), action_controller = action_controller)
	target.lose_anal_virginity(user)
	action_controller.outercourse_noise(target)

	action_controller.perform_sex_action(target, 2, 6, TRUE)
	target.sexcon.handle_passive_ejaculation(subtle = action_controller.do_subtle_action)

	var/obj/item/dildo/dildo = get_dildo_in_either_hand(user)
	if(dildo)
		dildo.do_silver_check(target)

/datum/sex_action/toy_other_anal/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	var/obj/item/dildo/dildo = !pegging ? get_dildo_in_either_hand(user) : get_dildo_on_belt(user)
	user.visible_message(span_warning("[user] pulls \the [dildo] from [target]'s butt."))

/datum/sex_action/toy_other_anal/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE

/datum/sex_action/toy_other_anal/pegging
	name = "Peg their butt"
	pegging = TRUE

/datum/sex_action/toy_other_anal/pegging/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	target.lose_anal_virginity(user)
	if(HAS_TRAIT(target, TRAIT_TINY) && !HAS_TRAIT(user, TRAIT_TINY))
		user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] stuffs [target]'s tiny butt..."), action_controller = action_controller)
	else
		user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] pegs [target]'s ass."), action_controller = action_controller)
	action_controller.intercourse_noise(target)
	action_controller.do_thrust_animate(target)

	if(HAS_TRAIT(user, TRAIT_DEATHBYSNUSNU) || (user.STASTR > 12))
		if(istype(user.rmb_intent, /datum/rmb_intent/strong))
			action_controller.try_pelvis_crush(target)

	action_controller.perform_sex_action(target, 2, 6, TRUE)
	target.sexcon.handle_passive_ejaculation(subtle = action_controller.do_subtle_action)

	var/obj/item/dildo/dildo = get_dildo_on_belt(user)
	if(dildo)
		dildo.do_silver_check(target)
