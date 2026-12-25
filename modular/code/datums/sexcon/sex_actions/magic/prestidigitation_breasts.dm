/datum/sex_action/magic/masturbate_other_breasts_prestidigitation
	name = "Rub their breasts with magehand"
	check_same_tile = FALSE
	ranged_los_action = TRUE
	category = SEX_CATEGORY_HANDS
	target_sex_part = SEX_PART_BREASTS

/datum/sex_action/magic/masturbate_other_breasts_prestidigitation/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!user_knows_required_spell(user) || !check_location_accessible(user, target, BODY_ZONE_CHEST, TRUE))
		return FALSE
	return TRUE

/datum/sex_action/magic/masturbate_other_breasts_prestidigitation/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	user.visible_message(span_warning("[user] starts teasing [target]'s breasts with conjured arcyne hands..."), vision_distance = (action_controller.do_subtle_action ? 1 : DEFAULT_MESSAGE_RANGE))
	action_controller.show_progress = 0

/datum/sex_action/magic/masturbate_other_breasts_prestidigitation/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	var/do_subtle = action_controller.do_subtle_action
	action_controller.show_progress = !do_subtle

	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective(is_stealth = do_subtle)] squeezes [target]'s breasts with conjured hands..."), vision_distance = (do_subtle ? 1 : DEFAULT_MESSAGE_RANGE), action_controller = action_controller)

	var/skill_level = max(user.get_skill_level(/datum/skill/magic/arcane), 1)
	action_controller.perform_sex_action(target, max(1, (skill_level * 0.75)), 4, TRUE)
	target.sexcon.handle_passive_ejaculation(subtle = action_controller.do_subtle_action)


/datum/sex_action/magic/masturbate_other_breasts_prestidigitation/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	user.visible_message(span_warning("[user] lowers [user.p_their()] hands as the prestidigitation fades."), vision_distance = (action_controller.do_subtle_action ? 1 : DEFAULT_MESSAGE_RANGE))

/datum/sex_action/magic/masturbate_other_breasts_prestidigitation/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check(target))
		return TRUE
	return FALSE
