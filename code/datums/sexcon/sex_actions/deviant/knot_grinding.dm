/datum/sex_action/knot_grinding
	name = "Grind knot"
	check_same_tile = FALSE
	category = SEX_CATEGORY_PENETRATE

/datum/sex_action/knot_grinding/requires_aural_consent(mob/living/carbon/human/user, mob/living/carbon/human/target)
	var/datum/sex_controller/tie = user?.sexcon?.get_outgoing_knot(target) || user?.sexcon?.get_received_knot(target)
	return !!(tie?.knotted_part_partner & SEX_PART_EARS)

/datum/sex_action/knot_grinding/proc/can_grind(mob/living/carbon/human/user, mob/living/carbon/human/target)
	var/datum/sex_controller/tie = user.sexcon.get_outgoing_knot(target) || user.sexcon.get_received_knot(target)
	return (tie?.knotted_part_partner & ALL_KNOTTABLE_SEX_PARTS) && (tie.knotted_owner == user || tie.knotted_forced_by_bottom)

/datum/sex_action/knot_grinding/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	return ..() && can_grind(user, target)

/datum/sex_action/knot_grinding/can_perform(mob/living/user, mob/living/target)
	return ..() && can_grind(user, target)

/datum/sex_action/knot_grinding/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	var/do_subtle = action_controller.do_subtle_action
	if(user.sexcon.knotted_status == KNOTTED_AS_BTM)
		user.visible_message(span_warning("[user] starts grinding [target]'s knot deeper inside [user.p_them()]self..."), vision_distance = (do_subtle ? 1 : DEFAULT_MESSAGE_RANGE))
	else
		user.visible_message(span_warning("[user] massages [user.p_their()] knot inside [target]..."), vision_distance = (do_subtle ? 1 : DEFAULT_MESSAGE_RANGE))
	action_controller.show_progress = 0

/datum/sex_action/knot_grinding/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	var/do_subtle = action_controller.do_subtle_action
	var/is_bottom_grinding = user.sexcon.knotted_status == KNOTTED_AS_BTM
	var/mob/living/carbon/human/recipient = is_bottom_grinding ? user : target
	var/zone_text
	var/pleasure_target
	var/datum/sex_controller/tie = recipient.sexcon.get_received_knot(is_bottom_grinding ? target : user)
	if(!tie)
		return
	switch(tie.knotted_part_partner)
		if(SEX_PART_CUNT)
			pleasure_target = 2
			zone_text = "cunt"
		if(SEX_PART_ANUS)
			var/has_prostate = recipient.getorganslot(ORGAN_SLOT_PENIS)
			pleasure_target = has_prostate ? 4 : 1
			zone_text = "butt"
		if(SEX_PART_JAWS)
			pleasure_target = 0
			zone_text = "mouth"
			// Original direct damage call retained for rollback; use panel resistance instead.
			// recipient.adjustOxyLoss(3) // we're choking the orally knotted recipient
			recipient.adjust_panel_oxygen_loss(3, notice_controller = user.sexcon)
		if(SEX_PART_SLIT_SHEATH)
			pleasure_target = 2
			zone_text = "sheath"
		if(SEX_PART_EARS)
			pleasure_target = 2
			zone_text = "ear"
		else
			pleasure_target = 2
			zone_text = "holes"
	action_controller.show_progress = !do_subtle
	if(is_bottom_grinding)
		user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective(is_stealth = do_subtle)] grinds [target]'s knot in [user.p_their()] [zone_text]..."), vision_distance = (do_subtle ? 1 : DEFAULT_MESSAGE_RANGE), action_controller = action_controller)
	else
		user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective(is_stealth = do_subtle)] grinds [user.p_their()] knot inside [target]'s [zone_text]..."), vision_distance = (do_subtle ? 1 : DEFAULT_MESSAGE_RANGE), action_controller = action_controller)
	if(!do_subtle)
		action_controller.make_sucking_noise()
		action_controller.do_thrust_animate(target, pixels = 2, time = 1.5)

	action_controller.perform_sex_action(user, 2, 0.5, TRUE)
	if(is_bottom_grinding)
		action_controller.perform_sex_action(target, 2, 0, TRUE)
	user.sexcon.handle_passive_ejaculation(subtle = action_controller.do_subtle_action, knot_partner = target)

	if(pleasure_target)
		action_controller.perform_sex_action(recipient, pleasure_target, 0, TRUE)
	target.sexcon.handle_passive_ejaculation(subtle = action_controller.do_subtle_action, knot_partner = user)


/datum/sex_action/knot_grinding/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	var/do_subtle = action_controller.do_subtle_action
	if(user.sexcon.knotted_status == KNOTTED_AS_BTM)
		user.visible_message(span_warning("[user] stops grinding [target]'s knot..."), vision_distance = (do_subtle ? 1 : DEFAULT_MESSAGE_RANGE))
	else
		user.visible_message(span_warning("[user] stops grinding [user.p_their()] knot inside [target] ..."), vision_distance = (do_subtle ? 1 : DEFAULT_MESSAGE_RANGE))

/datum/sex_action/knot_grinding/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE
