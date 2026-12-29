/datum/sex_action/grind_body
	passive_target_parts = SEX_PART_CHEST | SEX_PART_GROIN | PANEL_BUTT | SEX_PART_JAWS
	reserve_user = SEX_PART_GROIN
	name = "Grind against them"
	check_same_tile = FALSE

/datum/sex_action/grind_body/can_perform(mob/living/user, mob/living/target, list/feedback)
	if(!(. = ..()))
		return FALSE
	if(!user.sexcon.Adjacent_Or_Closet(target))
		if(feedback)
			feedback["reason"] = "I need to be closer."
		return FALSE
	if(!target.get_bodypart(check_zone(user.zone_selected)))
		if(feedback)
			feedback["reason"] = "I need to select a different body part."
		return FALSE
	return TRUE

/datum/sex_action/grind_body/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	user.visible_message(span_warning("[user] pulls themselves onto [target]..."), vision_distance = (action_controller.do_subtle_action ? 1 : DEFAULT_MESSAGE_RANGE))
	action_controller.show_progress = 0

/datum/sex_action/grind_body/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	var/do_subtle = action_controller.do_subtle_action
	var/pleasure_target
	var/zone_text
	switch(user.zone_selected)
		if(BODY_ZONE_PRECISE_GROIN)
			zone_text = user.dir == target.dir ? "ass" : "crotch"
			pleasure_target = 1
		if(BODY_ZONE_CHEST)
			var/obj/item/organ/breasts/chest_organ = target.getorganslot(ORGAN_SLOT_BREASTS)
			zone_text = "chest"
			if(chest_organ)
				zone_text = "tits"
				if(chest_organ.is_pecs())
					zone_text = "pecs"
			pleasure_target = 1
		else
			zone_text = LOWER_TEXT(parse_zone(user.zone_selected))
			pleasure_target = 0
	action_controller.show_progress = !do_subtle

	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective(is_stealth = do_subtle)] grinds over [target]'s [zone_text]..."), vision_distance = (do_subtle ? 1 : DEFAULT_MESSAGE_RANGE), action_controller = action_controller)
	if(!do_subtle)
		if(action_controller.force > SEX_FORCE_HIGH)
			action_controller.outercourse_noise(target)
		else
			action_controller.make_sucking_noise()
		action_controller.do_thrust_animate(target)

	action_controller.perform_sex_action(user, 1, 0.5, TRUE)
	user.sexcon.handle_passive_ejaculation(subtle = action_controller.do_subtle_action)

	if(pleasure_target)
		action_controller.perform_sex_action(target, 1, 0.5, TRUE)
	target.sexcon.handle_passive_ejaculation(subtle = action_controller.do_subtle_action)


/datum/sex_action/grind_body/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	user.visible_message(span_warning("[user] stops grinding against [target] ..."), vision_distance = (action_controller.do_subtle_action ? 1 : DEFAULT_MESSAGE_RANGE))

/datum/sex_action/grind_body/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE
