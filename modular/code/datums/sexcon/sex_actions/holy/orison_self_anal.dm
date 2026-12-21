/datum/sex_action/holy/masturbate_anus_orison
	name = "Finger butt with godhand"
	category = SEX_CATEGORY_HANDS
	user_sex_part = SEX_PART_ANUS
	solo = TRUE

/datum/sex_action/holy/masturbate_anus_orison/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	user.visible_message(span_warning("[user] offers a quiet orison and starts fingering [user.p_their()] butt..."), vision_distance = (action_controller.do_subtle_action ? 1 : DEFAULT_MESSAGE_RANGE))
	action_controller.show_progress = 0

/datum/sex_action/holy/masturbate_anus_orison/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	var/do_subtle = action_controller.do_subtle_action
	var/list/data = modular_get_orison_patron_data(user.patron?.type)
	var/message_suffix = data["message"]
	modular_try_show_orison_indulgence_notice(user, user, data)
	action_controller.show_progress = !do_subtle

	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective(is_stealth = do_subtle)] presses sanctified fingers into [user.p_their()] asshole... [message_suffix]"), vision_distance = (do_subtle ? 1 : DEFAULT_MESSAGE_RANGE), action_controller = action_controller)
	if(!do_subtle)
		action_controller.generic_sex_noise()
	if(data["jingle"])
		playsound_erp(user, SFX_JINGLE_BELLS, 30, TRUE, -2)

	var/skill_level = max(user.get_skill_level(/datum/skill/magic/holy), 1)
	action_controller.perform_sex_action(user, (data["arousal_mult"] * skill_level), data["pain"], TRUE)
	user.sexcon.handle_passive_ejaculation(subtle = action_controller.do_subtle_action)


/datum/sex_action/holy/masturbate_anus_orison/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	user.visible_message(span_warning("[user] finishes the prayer and stops fingering [user.p_their()] butt."), vision_distance = (action_controller.do_subtle_action ? 1 : DEFAULT_MESSAGE_RANGE))

/datum/sex_action/holy/masturbate_anus_orison/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE
