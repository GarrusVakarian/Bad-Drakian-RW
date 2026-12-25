/datum/sex_action/holy/masturbate_other_breasts_orison
	name = "Rub their breasts with godhand"
	check_same_tile = FALSE
	ranged_los_action = TRUE
	category = SEX_CATEGORY_HANDS
	target_sex_part = SEX_PART_BREASTS

/datum/sex_action/holy/masturbate_other_breasts_orison/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!user_knows_required_spell(user) || !check_location_accessible(user, target, BODY_ZONE_CHEST, TRUE))
		return FALSE
	return TRUE

/datum/sex_action/holy/masturbate_other_breasts_orison/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	user.visible_message(span_warning("[user] offers a quiet orison, directing the energies toward [target]'s breasts..."), vision_distance = (action_controller.do_subtle_action ? 1 : DEFAULT_MESSAGE_RANGE))
	action_controller.show_progress = 0

/datum/sex_action/holy/masturbate_other_breasts_orison/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	var/do_subtle = action_controller.do_subtle_action
	var/list/data = modular_get_orison_patron_data(user.patron?.type)
	var/message_suffix = data["message"]
	modular_try_show_orison_indulgence_notice(target, user, data)
	action_controller.show_progress = !do_subtle

	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective(is_stealth = do_subtle)] cups [target]'s breasts, fondling them with sanctified disembodied fingers [message_suffix]"), vision_distance = (do_subtle ? 1 : DEFAULT_MESSAGE_RANGE), action_controller = action_controller)
	if(data["jingle"])
		playsound_erp(user, SFX_JINGLE_BELLS, 30, TRUE, -2)

	var/skill_level = max(user.get_skill_level(/datum/skill/magic/holy), 1)
	action_controller.perform_sex_action(target, max(1, (data["arousal_mult"] * skill_level * 0.5)), data["pain"], TRUE)
	target.sexcon.handle_passive_ejaculation(subtle = action_controller.do_subtle_action)


/datum/sex_action/holy/masturbate_other_breasts_orison/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	user.visible_message(span_warning("[user] finishes the prayer and stops touching [target]'s breasts."), vision_distance = (action_controller.do_subtle_action ? 1 : DEFAULT_MESSAGE_RANGE))

/datum/sex_action/holy/masturbate_other_breasts_orison/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check(target))
		return TRUE
	return FALSE
