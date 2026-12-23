/datum/sex_action/foot_lick
	passive_target_parts = SEX_PART_FEET | SEX_PART_FOOT
	name = "Lick their feet"
	check_same_tile = FALSE
	target_sex_part = SEX_PART_FEET
	user_sex_part = SEX_PART_JAWS

/datum/sex_action/foot_lick/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] starts licking [target]'s feet..."))

/datum/sex_action/foot_lick/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] licks [target]'s feet..."), action_controller = action_controller)
	action_controller.make_sucking_noise()

/datum/sex_action/foot_lick/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] stops licking [target]'s feet ..."))
