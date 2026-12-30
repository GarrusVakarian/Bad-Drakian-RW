/datum/sex_action/titsmother
	reserve_user = SEX_PART_BREASTS
	reserve_target = SEX_PART_JAWS
	name = "Smother them with boobs"

/datum/sex_action/titsmother/get_display_name(mob/living/carbon/human/user, mob/living/carbon/human/target)
	var/obj/item/organ/breasts/breasts = user.getorganslot(ORGAN_SLOT_BREASTS)
	var/word = "boobs"
	if(breasts && breasts.is_pecs())
		word = "pecs"
	return "Smother them with [word]"

/datum/sex_action/titsmother/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(user == target)
		return FALSE
	if(!check_location_accessible(user, user, BODY_ZONE_CHEST))
		return FALSE
	if(!user.getorganslot(ORGAN_SLOT_BREASTS))
		return FALSE
	return TRUE

/datum/sex_action/titsmother/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, list/feedback)
	var/obj/item/organ/breasts/breasts = user.getorganslot(ORGAN_SLOT_BREASTS)
	if(user == target)
		return FALSE
	if(!user.sexcon.Adjacent_Or_Closet(target))
		if(feedback)
			feedback["reason"] = "I need to be closer."
		return FALSE
	if(!check_location_accessible(user, user, BODY_ZONE_CHEST, FALSE, feedback))
		return FALSE
	if(!breasts)
		return FALSE
	return TRUE

/datum/sex_action/titsmother/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	var/obj/item/organ/breasts/breasts = user.getorganslot(ORGAN_SLOT_BREASTS)
	if(breasts && breasts.breast_size < 3)
		var/word = "chest"
		if(breasts.is_pecs())
			word = "pecs"
		user.visible_message(span_warning("[user] presses [target]'s face against [user.p_their()] [word]!"), vision_distance = (action_controller.do_subtle_action ? 1 : DEFAULT_MESSAGE_RANGE))
		action_controller.show_progress = 0
		return
	var/word = "tits"
	if(breasts.is_pecs())
		word = "pecs"
	user.visible_message(span_warning("[user] smothers [target]'s head under [user.p_their()] [word]!"), vision_distance = (action_controller.do_subtle_action ? 1 : DEFAULT_MESSAGE_RANGE))
	action_controller.show_progress = 0

/datum/sex_action/titsmother/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	var/do_subtle = action_controller.do_subtle_action
	var/obj/item/organ/breasts/breasts = user.getorganslot(ORGAN_SLOT_BREASTS)
	if(!breasts)
		return
	var/breast_size = breasts.breast_size
	var/is_small_chest = breast_size < 3
	action_controller.show_progress = !do_subtle

	if(is_small_chest)
		var/word = "chest"
		if(breasts.is_pecs())
			word = "pecs"
		user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective(is_stealth = do_subtle)] presses [target]'s face into [user.p_their()] [word]..."), vision_distance = (do_subtle ? 1 : DEFAULT_MESSAGE_RANGE), action_controller = action_controller)
	else
		var/word = "tits"
		if(breasts.is_pecs())
			word = "pecs"
		user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective(is_stealth = do_subtle)] smothers [target]'s face with [user.p_their()] [word]..."), vision_distance = (do_subtle ? 1 : DEFAULT_MESSAGE_RANGE), action_controller = action_controller)
	if(!do_subtle)
		action_controller.outercourse_noise(user)

	// Fat titty smash (only possible with massive/heaping/obscene size breasts)
	if(HAS_TRAIT(user, TRAIT_DEATHBYSNUSNU) || (user.STASTR > 12))
		if(breast_size > 6)
			if(istype(user.rmb_intent, /datum/rmb_intent/strong))
				action_controller.try_jaw_crush(target)

	// User pleasure
	if(is_small_chest)
		action_controller.perform_sex_action(user, 0.6, 0, TRUE)
	else
		action_controller.perform_sex_action(user, 1, 0, TRUE)
	user.sexcon.handle_passive_ejaculation(user, subtle = action_controller.do_subtle_action)

	// Target pleasure
	if(is_small_chest)
		action_controller.perform_sex_action(target, 0.6, 0.1, FALSE)
	else
		action_controller.perform_sex_action(target, 1, 0.2, FALSE)
	target.sexcon.handle_passive_ejaculation(target, subtle = action_controller.do_subtle_action)

	// Oxyloss from sex intensity rough and up, scaled by chest size.
	if(!is_small_chest)
		action_controller.perform_deepthroat_oxyloss(target, 1.3)
	user.sexcon.handle_passive_ejaculation(user, subtle = action_controller.do_subtle_action)


/datum/sex_action/titsmother/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	var/obj/item/organ/breasts/breasts = user.getorganslot(ORGAN_SLOT_BREASTS)
	if(breasts && breasts.breast_size < 3)
		var/word = "chest"
		if(breasts.is_pecs())
			word = "pecs"
		user.visible_message(span_warning("[user] eases [target]'s face away from [user.p_their()] [word]."), vision_distance = (action_controller.do_subtle_action ? 1 : DEFAULT_MESSAGE_RANGE))
		return
	var/word = "tits"
	if(breasts.is_pecs())
		word = "pecs"
	user.visible_message(span_warning("[user] pulls [target]'s head out from under [user.p_their()] [word]."), vision_distance = (action_controller.do_subtle_action ? 1 : DEFAULT_MESSAGE_RANGE))

/datum/sex_action/titsmother/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE
