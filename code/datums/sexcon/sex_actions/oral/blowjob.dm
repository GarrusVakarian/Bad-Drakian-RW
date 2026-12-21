/datum/sex_action/blowjob
	handles_target_climax = TRUE
	name = "Suck them off"
	check_same_tile = FALSE
	category = SEX_CATEGORY_PENETRATE
	user_sex_part = SEX_PART_JAWS
	target_sex_part = SEX_PART_COCK
	knot_on_finish = TRUE

/datum/sex_action/blowjob/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(HAS_TRAIT(user, TRAIT_TINY) && !HAS_TRAIT(target, TRAIT_TINY))
		user.visible_message(span_warning("[user] starts licking [target]'s cock..."), vision_distance = (action_controller.do_subtle_action ? 1 : DEFAULT_MESSAGE_RANGE))
	else
		user.visible_message(span_warning("[user] starts sucking [target]'s cock..."), vision_distance = (action_controller.do_subtle_action ? 1 : DEFAULT_MESSAGE_RANGE))
	action_controller.show_progress = FALSE

/datum/sex_action/blowjob/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	var/do_subtle = action_controller.do_subtle_action
	action_controller.show_progress = !do_subtle
	var/tiny_user_licking = HAS_TRAIT(user, TRAIT_TINY) && !HAS_TRAIT(target, TRAIT_TINY)
	if(tiny_user_licking)
		user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective(is_stealth = do_subtle)] licks [target]'s cock..."), vision_distance = (do_subtle ? 1 : DEFAULT_MESSAGE_RANGE), action_controller = action_controller)
	else if(!action_controller.do_knot_action_as_bottom)
		user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective(is_stealth = do_subtle)] sucks [target]'s cock..."), vision_distance = (do_subtle ? 1 : DEFAULT_MESSAGE_RANGE), action_controller = action_controller)
	else
		user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective(is_stealth = do_subtle)] sucks [target]'s cock, taking the knot into their mouth..."), vision_distance = (do_subtle ? 1 : DEFAULT_MESSAGE_RANGE), action_controller = action_controller)
	if(!do_subtle)
		action_controller.oralcourse_noise(user)
		action_controller.do_thrust_animate(target)

	action_controller.perform_sex_action(target, 2, 0, TRUE)
	if(!target.sexcon.considered_limp())
		action_controller.perform_deepthroat_oxyloss(user, 1.3)
	if(target.sexcon.check_active_ejaculation())
		if(tiny_user_licking)
			target.visible_message(span_lovebold("[target] cums onto [user]'s hair and face!"))
		else
			target.visible_message(span_love("[target] cums into [user]'s mouth!"))
		var/burst_count = target.sexcon.get_load_bursts()
		var/extra_per_burst = target.sexcon.get_oral_intake_extra_volume(!!user.has_status_effect(/datum/status_effect/facial)) / burst_count
		for(var/i = 1; i <= burst_count; i++)
			target.sexcon.cum_into(oral = TRUE, splashed_user = user, knot_action = src, knot_swap_roles = TRUE, knot_btm = user, orifice = tiny_user_licking ? SEX_PART_NULL : SEX_PART_JAWS, consume_charge = i == 1 ? TRUE : FALSE, oral_extra_volume = extra_per_burst, subtle_implantation = do_subtle, driver = action_controller)
			sleep(10)
			if(still_active && !still_active.Invoke())
				break


/datum/sex_action/blowjob/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(HAS_TRAIT(user, TRAIT_TINY) && !HAS_TRAIT(target, TRAIT_TINY))
		user.visible_message(span_warning("[user] stops licking [target]'s cock ..."), vision_distance = (action_controller.do_subtle_action ? 1 : DEFAULT_MESSAGE_RANGE))
	else
		user.visible_message(span_warning("[user] stops sucking [target]'s cock ..."), vision_distance = (action_controller.do_subtle_action ? 1 : DEFAULT_MESSAGE_RANGE))

/datum/sex_action/blowjob/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE
