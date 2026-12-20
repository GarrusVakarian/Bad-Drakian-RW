/datum/sex_action/chastityplay/masturbate_cage_penis
	reserve_user = PANEL_HAND
	name = "Stroke your caged cock"
	category = SEX_CATEGORY_HANDS
	user_sex_part = SEX_PART_COCK
	user_needs_chastity = TRUE
	solo = TRUE

/datum/sex_action/chastityplay/masturbate_cage_penis/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] wraps [user.p_their()] hand around [user.p_their()] [get_chastity_device_name(user)] and starts working it slow, knuckles pressing into the bars."))

/datum/sex_action/chastityplay/masturbate_cage_penis/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] drags [user.p_their()] palm up and down [user.p_their()] [get_chastity_device_name(user)], cock straining into the bars with every pass..."), action_controller = action_controller)
	action_controller.perform_sex_action(user, 1.6, 0.5, TRUE)
	user.sexcon.handle_passive_ejaculation(subtle = action_controller.do_subtle_action)

/datum/sex_action/chastityplay/masturbate_cage_penis/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] drops [user.p_their()] hand from [user.p_their()] [get_chastity_device_name(user)], breathless and no further along."))

/datum/sex_action/chastityplay/masturbate_cage_penis/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE
